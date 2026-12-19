--!strict
--[[
	================================================================================
	GardenServer.luau — Coordinateur Serveur Modulaire (Brainrot Garden)
	================================================================================
	Suite à la refactorisation modulaire (Étape 15 bis), ce script reste le point
	d'entrée et le chef d'orchestre léger du serveur :
	  - Construit le monde de base de façon idempotente via `WorldBuilder.BuildAll()`.
	  - Crée et sécurise l'ensemble des RemoteEvents (`RATE_LIMITS`, propriété,
	    distance physique et validation stricte des entiers).
	  - Initialise dans l'ordre les 4 sous-modules spécialisés sans dépendance
	    circulaire :
	      1. `ProfileStore`    (DataStore RTBF, sanitisation, sérialisation, Codex base)
	      2. `QuestService`    (Codex avancé, quêtes journalières UTC & succès)
	      3. `GeneticsService` (Machine ADN, hybridation, File de Loot & Favoris)
	      4. `CombatEngine`    (Parcelles 5x9, outils, Mode Inspecter, vagues & Heartbeat)
	  - Gère la Boutique à stock tournant (cycle 180 s), les déblocages permanents,
	    la téléportation et le cycle de vie des joueurs (`PlayerAdded`/`PlayerRemoving`).
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = (require :: any)(Shared:WaitForChild("GameConfig"))
local GeneticsSystem = (require :: any)(Shared:WaitForChild("GeneticsSystem"))
local AssetRegistry = (require :: any)(Shared:WaitForChild("AssetRegistry"))

local Modules = ServerScriptService:WaitForChild("Modules")
local PlotManager = (require :: any)(Modules:WaitForChild("PlotManager"))
local WeedFarmService = (require :: any)(Modules:WaitForChild("WeedFarmService"))
local ZombieMutationEngine = (require :: any)(Modules:WaitForChild("ZombieMutationEngine"))

local ProfileStore = (require :: any)(Modules:WaitForChild("ProfileStore"))
local QuestService = (require :: any)(Modules:WaitForChild("QuestService"))
local GeneticsService = (require :: any)(Modules:WaitForChild("GeneticsService"))
local LootCapsuleService = (require :: any)(Modules:WaitForChild("LootCapsuleService"))
local BossService = (require :: any)(Modules:WaitForChild("BossService"))
local LeaderboardService = (require :: any)(Modules:WaitForChild("LeaderboardService"))
local WeatherEventService = (require :: any)(Modules:WaitForChild("WeatherEventService"))
local StealSeedService = (require :: any)(Modules:WaitForChild("StealSeedService"))
local PlaytestTelemetryService = (require :: any)(Modules:WaitForChild("PlaytestTelemetryService"))
local CombatEngine = (require :: any)(Modules:WaitForChild("CombatEngine"))

local ShopService = (require :: any)(Modules:WaitForChild("ShopService"))
local RetentionService = (require :: any)(Modules:WaitForChild("RetentionService"))
local TutorialService = (require :: any)(Modules:WaitForChild("TutorialService"))
local WeedRewardHandler = (require :: any)(Modules:WaitForChild("WeedRewardHandler"))
local StudioTestHooks = (require :: any)(Modules:WaitForChild("StudioTestHooks"))

-- ============================================================================
-- CONSTANTES SERVEUR & ANTI-EXPLOIT
-- ============================================================================

local TELEPORT_COOLDOWN = 0.5
local MAX_PLOT_INTERACTION_DISTANCE = 130

local RATE_LIMITS: { [string]: number } = {
	PlantSeed = 0.12,
	UprootPlant = 0.12,
	MovePlant = 0.25,
	HarvestPlot = 0.12,
	BuyParcelTier = 0.35,
	UnlockPlant = 0.30,
	BuyShopOffer = 0.30,
	UseGardenTool = 0.20,
	ClaimQuestReward = 0.25,
	MutateGene = 0.22,
	ExtractGene = 0.22,
	HybridizeSeeds = 0.35,
	GraftOrgan = 0.25,
	ManageCustomSeed = 0.25,
	InspectPlant = 0.15,
	UpgradePlacedPlant = 0.20,
	StartWave = 0.45,
	RestartPlot = 0.60,
	TriggerJuiceBoost = 0.35,
	ClaimBossChest = 0.35,
	ToggleAutoWave = 0.35,
	RequestLeaderboard = 0.80,
	StealArenaAction = 0.45,
	TeleportRequest = TELEPORT_COOLDOWN,
	ClaimDailyLogin = 0.50,
	TriggerRebirth = 1.00,
	ClaimOfflineHarvest = 0.50,
	TutorialAction = 0.45,
	UpdateSettings = 0.15,
	SetMenuOpen = 0.05,
}

-- ============================================================================
-- CONSTRUCTION IDEMPOTENTE DU MONDE & DÉCLARATION DES REMOTES
-- ============================================================================

if not Workspace:FindFirstChild("GameWorld") then
	local wbModule = Modules:FindFirstChild("WorldBuilder")
	if wbModule then
		local ok, wb = pcall(function()
			return (require :: any)(wbModule)
		end)
		if ok and type(wb) == "table" and type((wb :: any).BuildAll) == "function" then
			(wb :: any).BuildAll()
		end
	end
else
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	if not assetsFolder or not assetsFolder:FindFirstChild("PlantParts") then
		local wbModule = Modules:FindFirstChild("WorldBuilder")
		if wbModule then
			local ok, wb = pcall(function()
				return (require :: any)(wbModule)
			end)
			if ok and type(wb) == "table" and type((wb :: any).EnsurePlantParts) == "function" then
				(wb :: any).EnsurePlantParts()
			end
		end
	end
end

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes") :: Folder?
if not remotesFolder then
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	folder.Parent = ReplicatedStorage
	remotesFolder = folder
end

local function ensureRemoteEvent(name: string): RemoteEvent
	local existing = (remotesFolder :: Folder):FindFirstChild(name)
	if existing then
		if existing:IsA("RemoteEvent") then
			return existing
		end
		existing:Destroy()
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotesFolder
	return remote
end

local function ensureUnreliableRemoteEvent(name: string): UnreliableRemoteEvent
	local existing = (remotesFolder :: Folder):FindFirstChild(name)
	if existing then
		if existing:IsA("UnreliableRemoteEvent") then
			return existing
		end
		existing:Destroy()
	end
	local remote = Instance.new("UnreliableRemoteEvent")
	remote.Name = name
	remote.Parent = remotesFolder
	return remote
end

-- Client -> Server Remotes
local PlantSeedRemote = ensureRemoteEvent("PlantSeed")
local UprootPlantRemote = ensureRemoteEvent("UprootPlant")
local MovePlantRemote = ensureRemoteEvent("MovePlant")
local HarvestPlotRemote = ensureRemoteEvent("HarvestPlot")
local BuyParcelTierRemote = ensureRemoteEvent("BuyParcelTier")
local UnlockPlantRemote = ensureRemoteEvent("UnlockPlant")
local BuyShopOfferRemote = ensureRemoteEvent("BuyShopOffer")
local UseGardenToolRemote = ensureRemoteEvent("UseGardenTool")
local ClaimQuestRewardRemote = ensureRemoteEvent("ClaimQuestReward")
local MutateGeneRemote = ensureRemoteEvent("MutateGene")
local ExtractGeneRemote = ensureRemoteEvent("ExtractGene")
local HybridizeSeedsRemote = ensureRemoteEvent("HybridizeSeeds")
local GraftOrganRemote = ensureRemoteEvent("GraftOrgan")
local ManageCustomSeedRemote = ensureRemoteEvent("ManageCustomSeed")
local InspectPlantRemote = ensureRemoteEvent("InspectPlant")
local UpgradePlacedPlantRemote = ensureRemoteEvent("UpgradePlacedPlant")
local StartWaveRemote = ensureRemoteEvent("StartWave")
local RestartPlotRemote = ensureRemoteEvent("RestartPlot")
local TriggerJuiceBoostRemote = ensureRemoteEvent("TriggerJuiceBoost")
local ClaimBossChestRemote = ensureRemoteEvent("ClaimBossChest")
local ToggleAutoWaveRemote = ensureRemoteEvent("ToggleAutoWave")
local RequestLeaderboardRemote = ensureRemoteEvent("RequestLeaderboard")
local StealArenaActionRemote = ensureRemoteEvent("StealArenaAction")
local TeleportRequestRemote = ensureRemoteEvent("TeleportRequest")
local ClaimDailyLoginRemote = ensureRemoteEvent("ClaimDailyLogin")
local TriggerRebirthRemote = ensureRemoteEvent("TriggerRebirth")
local ClaimOfflineHarvestRemote = ensureRemoteEvent("ClaimOfflineHarvest")
local TutorialActionRemote = ensureRemoteEvent("TutorialAction")
local UpdateSettingsRemote = ensureRemoteEvent("UpdateSettings")
-- Signale au serveur qu'un menu/modale est ouvert côté client afin de bloquer l'auto-vague
local SetMenuOpenRemote = ensureRemoteEvent("SetMenuOpen")

-- Server -> Client Remotes
local GameStateUpdateRemote = ensureRemoteEvent("GameStateUpdate")
local VisualFXRemote = ensureRemoteEvent("VisualFX")
local LeaderboardUpdateRemote = ensureRemoteEvent("LeaderboardUpdate")
local _PlantAnimActionRemote = ensureUnreliableRemoteEvent("PlantAnimAction")
local _CombatVFXBatchRemote = ensureUnreliableRemoteEvent("CombatVFXBatch")

-- ============================================================================
-- ÉTAT PARTAGÉ DU COORDINATEUR (PARCELLES, RATE-LIMIT & BOUTIQUE)
-- ============================================================================

local playerPlots: { [Player]: { [string]: any } } = {}
local actionTimestamps: { [Player]: { [string]: number } } = {}

-- Références déclarées en avant pour éviter toute dépendance circulaire entre services
local questService: any = nil
local geneticsService: any = nil
local combatEngine: any = nil

local function isFiniteInt(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge and math.floor(value) == value
end

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function checkRateLimit(player: Player, action: string): boolean
	local minInterval = RATE_LIMITS[action] or 0.15
	local now = os.clock()
	local perPlayer = actionTimestamps[player]
	if not perPlayer then
		perPlayer = {}
		actionTimestamps[player] = perPlayer
	end
	local lastTime = perPlayer[action]
	if lastTime and (now - lastTime) < minInterval then
		return false
	end
	perPlayer[action] = now
	return true
end

local function isPlayerNearPlot(player: Player, plot: { [string]: any }): boolean
	local char = player.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if not root then
		return false
	end
	return (root.Position - plot.originCFrame.Position).Magnitude <= MAX_PLOT_INTERACTION_DISTANCE
end

local function getToolConfig(toolId: string): { [string]: any }?
	if type(GameConfig.GARDEN_TOOLS) == "table" then
		return GameConfig.GARDEN_TOOLS[toolId]
	end
	return nil
end

local function updatePlayerPlotSign(player: Player)
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot or not questService then
		return
	end
	local maxTier = if type(GameConfig.PARCEL_TIERS) == "table" then #GameConfig.PARCEL_TIERS else 5
	local codexSummary = questService.ComputeCodexSummary(profile)
	local titleLine = if type(codexSummary.activeTitle) == "string" and codexSummary.activeTitle ~= ""
		then ("\n" .. codexSummary.activeTitle)
		else ""
	local rebirthCount = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
	local rebirthSuffix = if rebirthCount > 0 then string.format("  •  ⭐ Rebirth %d", rebirthCount) else ""
	local signText = string.format(
		"🏡 Parcelle #%d — %s\n⭐ Palier %d/%d  •  🏆 Record : Vague %d%s%s",
		plot.id,
		player.DisplayName,
		profile.unlockedParcelTier,
		maxTier,
		profile.bestWave,
		rebirthSuffix,
		titleLine
	)
	PlotManager.UpdatePlotSign(plot, signText)
end

local function pushGameState(player: Player, mode: ("full" | "fast")?)
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot then
		return
	end

	local state = if combatEngine then combatEngine.GetPlotState(plot.id) else nil
	ProfileStore.SyncLeaderstats(player, if state then state.wave else nil)

	-- État serveur du gros bouton vert « Vague suivante (+10 % de pièces d'or) » (exige wave >= 1, bloque post-Rebirth)
	local canClaimNextWaveBonus = state ~= nil
		and (state.wave or 0) >= 1
		and state.waveReadyForNextBonus == true
		and not state.waveActive
		and not state.gameOver
	local waveGoldBonusMult = if state ~= nil and state.waveActive then (state.waveGoldBonusMult or 1.0) else 1.0

	local freeMovesRemaining = if state
			and not state.waveActive
			and not state.gameOver
		then math.max(0, 1 - (state.freeMovesUsedThisInterwave or 0))
		else 0
	local seedCooldowns = if state
			and combatEngine
			and type(combatEngine.GetSeedCooldownsPayload) == "function"
		then combatEngine.GetSeedCooldownsPayload(state)
		else {}
	local juiceGauge = if state then math.clamp(math.round(tonumber(state.juiceGauge) or 0), 0, 100) else 0
	if state then
		state.lastSyncedJuiceGauge = juiceGauge
		state.lastJuiceGaugeSyncClock = os.clock()
	end
	local wp = if type(profile.weedProgress) == "table" then profile.weedProgress else nil
	local weedProgressPayload = {
		dew = if wp then math.max(0, math.floor(tonumber(wp.dew) or 0)) else 0,
		compost = if wp then math.max(0, math.floor(tonumber(wp.compost) or 0)) else 0,
		dnaFragments = if wp then math.max(0, math.floor(tonumber(wp.dnaFragments) or 0)) else 0,
		capsuleFragments = if wp then math.max(0, math.floor(tonumber(wp.capsuleFragments) or 0)) else 0,
		labDiscountVouchers = if wp then math.max(0, math.floor(tonumber(wp.labDiscountVouchers) or 0)) else 0,
		ronceRageReady = wp ~= nil and wp.ronceRageReady == true,
		unlockedPorchDecos = if wp and type(wp.unlockedPorchDecos) == "table" then wp.unlockedPorchDecos else {},
		organ15mCount = if wp then math.max(0, math.floor(tonumber(wp.organ15mCount) or 0)) else 0,
		fert15mCount = if wp then math.max(0, math.floor(tonumber(wp.fert15mCount) or 0)) else 0,
	}

	if mode == "fast" then
		local dirtyQuests, dirtyRetention = questService.ConsumeDirty(player)
		local fastPayload: { [string]: any } = {
			_partial = true,
			plotId = plot.id,
			cash = profile.cash,
			organParts = profile.organParts or 0,
			rebirthCount = profile.rebirthCount or 0,
			rebirthMultiplier = GameConfig.GetRebirthCashMultiplier(profile.rebirthCount or 0),
			maxCustomSeeds = ProfileStore.GetMaxCustomSeeds(profile),
			houseHp = if state then state.houseHp else (tonumber(GameConfig.MAX_HOUSE_HP) or 5),
			maxHouseHp = if state then state.maxHouseHp else (tonumber(GameConfig.MAX_HOUSE_HP) or 5),
			bestWave = profile.bestWave,
			autoWaveEnabled = profile.autoWaveEnabled == true,
			autoWaveUnlocked = (profile.bestWave >= 3),
			wave = if state then state.wave else 0,
			currentWave = if state then state.wave else 0,
			waveActive = if state then state.waveActive else false,
			canClaimNextWaveBonus = canClaimNextWaveBonus,
			waveGoldBonusMult = waveGoldBonusMult,
			freeMovesRemaining = freeMovesRemaining,
			seedCooldowns = seedCooldowns,
			juiceGauge = juiceGauge,
			weedProgress = weedProgressPayload,
			gameOver = if state then state.gameOver else false,
			defeatInfo = if state and state.gameOver then (state.lastDefeatInfo or false) else false,
			tutorial = TutorialService.BuildPayload(profile),
			settings = table.clone(profile.settings),
			bossBar = BossService.BuildBossBarPayload(state) or false,
			bossChest = BossService.GetPendingChestPayload(player) or false,
			localWeather = WeatherEventService.GetPlotWeatherPayload(state) or false,
			globalWeather = WeatherEventService.GetGlobalWeatherPayload() or false,
			nextWavePreview = if state
					and not state.waveActive
					and not state.gameOver
				then (combatEngine.BuildNextWavePreview(state) or false)
				else false,
		}
		if dirtyQuests then
			fastPayload.quests = questService.BuildQuestsPayload(profile)
		end
		if dirtyRetention then
			fastPayload.retention = questService.BuildRetentionPayload(profile)
		end
		GameStateUpdateRemote:FireClient(player, fastPayload)
		return
	end

	questService.ClearDirty(player)

	GameStateUpdateRemote:FireClient(player, {
		plotId = plot.id,
		cash = profile.cash,
		organParts = profile.organParts or 0,
		rebirthCount = profile.rebirthCount or 0,
		rebirthMultiplier = GameConfig.GetRebirthCashMultiplier(profile.rebirthCount or 0),
		organInventory = profile.organInventory or {},
		zombieDna = profile.zombieDna or 0,
		houseHp = if state then state.houseHp else (tonumber(GameConfig.MAX_HOUSE_HP) or 5),
		maxHouseHp = if state then state.maxHouseHp else (tonumber(GameConfig.MAX_HOUSE_HP) or 5),
		unlockedPlants = profile.unlockedPlants,
		parcelTier = profile.unlockedParcelTier,
		unlockedParcelTier = profile.unlockedParcelTier,
		unlockedTier = profile.unlockedParcelTier,
		customSeeds = geneticsService.BuildCustomSeedsPayload(profile),
		pendingSeedLoot = geneticsService.BuildPendingLootPayload(profile),
		discoveredRecipes = profile.discoveredRecipes,
		maxCustomSeeds = ProfileStore.GetMaxCustomSeeds(profile),
		maxPendingLoot = ProfileStore.MAX_PENDING_LOOT,
		geneBank = profile.geneBank,
		inventory = {
			fertilizer = profile.inventory.fertilizer or 0,
		},
		tools = profile.tools,
		quests = questService.BuildQuestsPayload(profile),
		retention = questService.BuildRetentionPayload(profile),
		tutorial = TutorialService.BuildPayload(profile),
		settings = table.clone(profile.settings),
		codex = questService.ComputeCodexSummary(profile),
		shopCycleId = ShopService.GetCycleId(),
		shopNextRestockTime = ShopService.GetNextRestockTime(),
		shopRestockRemaining = math.max(0, ShopService.GetNextRestockTime() - os.time()),
		shopOffers = ShopService.BuildOffersForPlayer(player),
		bestWave = profile.bestWave,
		autoWaveEnabled = profile.autoWaveEnabled == true,
		autoWaveUnlocked = (profile.bestWave >= 3),
		wave = if state then state.wave else 0,
		currentWave = if state then state.wave else 0,
		waveActive = if state then state.waveActive else false,
		canClaimNextWaveBonus = canClaimNextWaveBonus,
		waveGoldBonusMult = waveGoldBonusMult,
		freeMovesRemaining = freeMovesRemaining,
		seedCooldowns = seedCooldowns,
		juiceGauge = juiceGauge,
		weedProgress = weedProgressPayload,
		gameOver = if state then state.gameOver else false,
		defeatInfo = if state and state.gameOver then (state.lastDefeatInfo or false) else false,
		activeMutation = if state then state.mutationSummary else "",
		activeMutations = if state then state.activeMutations else {},
		bossBar = BossService.BuildBossBarPayload(state),
		bossChest = BossService.GetPendingChestPayload(player),
		localWeather = WeatherEventService.GetPlotWeatherPayload(state),
		globalWeather = WeatherEventService.GetGlobalWeatherPayload(),
		cosmeticInventory = profile.cosmeticInventory,
		equippedCosmetics = profile.equippedCosmetics,
		comfortSettings = profile.comfortSettings,
		seasonPassProgress = profile.seasonPassProgress,
		nextWavePreview = if state
				and not state.waveActive
				and not state.gameOver
			then combatEngine.BuildNextWavePreview(state)
			else nil,
	})
end

-- ============================================================================
-- INITIALISATION ORDONNÉE DES 4 MODULES SERVEUR
-- ============================================================================

ProfileStore.Init({
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	getCurrentWaveFn = function(player: Player): number?
		local plot = playerPlots[player]
		local state = if plot and combatEngine then combatEngine.GetPlotState(plot.id) else nil
		return if state then state.wave else nil
	end,
})

questService = QuestService
QuestService.Init({
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	ProfileStore = ProfileStore,
	Remotes = {
		ClaimQuestReward = ClaimQuestRewardRemote,
		VisualFX = VisualFXRemote,
	},
	CheckRateLimit = checkRateLimit,
	PushGameState = pushGameState,
	UpdatePlayerPlotSign = updatePlayerPlotSign,
	GetPlayerPlot = function(player: Player)
		return playerPlots[player]
	end,
})

geneticsService = GeneticsService
GeneticsService.Init({
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	ProfileStore = ProfileStore,
	QuestService = QuestService,
	Remotes = {
		MutateGene = MutateGeneRemote,
		ExtractGene = ExtractGeneRemote,
		HybridizeSeeds = HybridizeSeedsRemote,
		GraftOrgan = GraftOrganRemote,
		ManageCustomSeed = ManageCustomSeedRemote,
		VisualFX = VisualFXRemote,
	},
	CheckRateLimit = checkRateLimit,
	PushGameState = pushGameState,
	UpdatePlayerPlotSign = updatePlayerPlotSign,
	OnTutorialEvent = TutorialService.OnEvent,
})

BossService.Init({
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	GeneticsService = GeneticsService,
	VisualFXRemote = VisualFXRemote,
	PushGameState = pushGameState,
	GetPlotTileInstance = function(plot: any, row: number, col: number): BasePart?
		return PlotManager.GetTile(plot, row, col)
	end,
})

combatEngine = CombatEngine
CombatEngine.Init({
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	AssetRegistry = AssetRegistry,
	PlotManager = PlotManager,
	ZombieMutationEngine = ZombieMutationEngine,
	ProfileStore = ProfileStore,
	QuestService = QuestService,
	GeneticsService = GeneticsService,
	LootCapsuleService = LootCapsuleService,
	BossService = BossService,
	LeaderboardService = LeaderboardService,
	WeatherEventService = WeatherEventService,
	Remotes = {
		PlantSeed = PlantSeedRemote,
		UprootPlant = UprootPlantRemote,
		HarvestPlot = HarvestPlotRemote,
		UseGardenTool = UseGardenToolRemote,
		InspectPlant = InspectPlantRemote,
		UpgradePlacedPlant = UpgradePlacedPlantRemote,
		StartWave = StartWaveRemote,
		RestartPlot = RestartPlotRemote,
		TriggerJuiceBoost = TriggerJuiceBoostRemote,
		ClaimBossChest = ClaimBossChestRemote,
		ToggleAutoWave = ToggleAutoWaveRemote,
		VisualFX = VisualFXRemote,
		SetMenuOpen = SetMenuOpenRemote,
	},
	CheckRateLimit = checkRateLimit,
	IsFiniteInt = isFiniteInt,
	IsPlayerNearPlot = isPlayerNearPlot,
	GetPlayerPlot = function(player: Player)
		return playerPlots[player]
	end,
	PushGameState = pushGameState,
	UpdatePlayerPlotSign = updatePlayerPlotSign,
	OnTutorialEvent = TutorialService.OnEvent,
	OnPlotArmyChanged = function(player: Player, armyList: { any })
		ProfileStore.UpdatePlotArmySnapshot(player, armyList)
	end,
})

-- ============================================================================

-- ============================================================================
-- INITIALISATION DES 5 SOUS-SERVICES EXTRAITS (BOUTIQUE, RÉTENTION, TUTO, HERBES, STUDIO)
-- ============================================================================

local serverServiceCtx = {
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	AssetRegistry = AssetRegistry,
	ProfileStore = ProfileStore,
	QuestService = QuestService,
	GeneticsService = GeneticsService,
	LootCapsuleService = LootCapsuleService,
	BossService = BossService,
	LeaderboardService = LeaderboardService,
	WeatherEventService = WeatherEventService,
	StealSeedService = StealSeedService,
	PlaytestTelemetryService = PlaytestTelemetryService,
	PlotManager = PlotManager,
	CombatEngine = CombatEngine,
	PlayerPlots = playerPlots,
	CheckRateLimit = checkRateLimit,
	IsFiniteInt = isFiniteInt,
	IsFiniteNumber = isFiniteNumber,
	GetToolConfig = getToolConfig,
	PushGameState = pushGameState,
	UpdatePlayerPlotSign = updatePlayerPlotSign,
	ShopService = ShopService,
	RetentionService = RetentionService,
	Remotes = {
		VisualFX = VisualFXRemote,
		TutorialAction = TutorialActionRemote,
		BuyParcelTier = BuyParcelTierRemote,
		UnlockPlant = UnlockPlantRemote,
		BuyShopOffer = BuyShopOfferRemote,
		ClaimDailyLogin = ClaimDailyLoginRemote,
		ClaimOfflineHarvest = ClaimOfflineHarvestRemote,
		TriggerRebirth = TriggerRebirthRemote,
		UpdateSettings = UpdateSettingsRemote,
	},
}

TutorialService.Init(serverServiceCtx)
ShopService.Init(serverServiceCtx)
RetentionService.Init(serverServiceCtx)
WeedRewardHandler.Init(serverServiceCtx)

WeatherEventService.Init({
	GameConfig = GameConfig,
	VisualFXRemote = VisualFXRemote,
	OnGlobalWeatherChanged = function()
		ShopService.RotateStock()
	end,
	ApplyWateringToPlot = CombatEngine.ApplyFreeWateringToPlot,
})

-- REMOTES MONDE, BOUTIQUE & TÉLÉPORTATION
-- ============================================================================

-- Déplacement gratuit d'1 plante entre vagues (Phase 1 Mini-polish Boucle A)
MovePlantRemote.OnServerEvent:Connect(function(player: Player, a1: any, a2: any, a3: any, a4: any, a5: any)
	if not checkRateLimit(player, "MovePlant") then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot or plot.ownerUserId ~= player.UserId or not isPlayerNearPlot(player, plot) then
		return
	end

	local fromRow: any, fromCol: any, toRow: any, toCol: any
	if a5 ~= nil then
		if not isFiniteInt(a1) or a1 ~= plot.id then
			return
		end
		fromRow, fromCol, toRow, toCol = a2, a3, a4, a5
	else
		fromRow, fromCol, toRow, toCol = a1, a2, a3, a4
	end

	if not isFiniteInt(fromRow) or not isFiniteInt(fromCol) or not isFiniteInt(toRow) or not isFiniteInt(toCol) then
		return
	end

	local ok, msg = CombatEngine.MovePlantOnPlot(
		plot,
		math.floor(fromRow),
		math.floor(fromCol),
		math.floor(toRow),
		math.floor(toCol)
	)
	if ok then
		VisualFXRemote:FireClient(player, "Toast", {
			message = msg,
			color = Color3.fromRGB(116, 236, 118),
			sound = "Click",
		})
		pushGameState(player, "fast")
	else
		VisualFXRemote:FireClient(player, "Toast", {
			message = msg,
			color = Color3.fromRGB(245, 165, 65),
			sound = "Error",
		})
	end
end)

-- Déclenchement du Coup de Jus / Survoltage (4 s) sur une plante de la parcelle
TriggerJuiceBoostRemote.OnServerEvent:Connect(function(player: Player, a1: any, a2: any, a3: any)
	if not checkRateLimit(player, "TriggerJuiceBoost") then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot or plot.ownerUserId ~= player.UserId or not isPlayerNearPlot(player, plot) then
		return
	end

	local row: any, col: any
	if a3 ~= nil then
		if not isFiniteInt(a1) or a1 ~= plot.id then
			return
		end
		row, col = a2, a3
	else
		row, col = a1, a2
	end

	if not isFiniteInt(row) or not isFiniteInt(col) then
		return
	end

	local ok, errMsg = CombatEngine.TriggerJuiceBoost(player, plot, math.floor(row), math.floor(col))
	if not ok and type(errMsg) == "string" and errMsg ~= "" then
		VisualFXRemote:FireClient(player, "Toast", {
			message = errMsg,
			color = Color3.fromRGB(255, 175, 90),
			sound = "Error",
		})
	end
end)

TeleportRequestRemote.OnServerEvent:Connect(function(player: Player, destination: any)
	if not checkRateLimit(player, "TeleportRequest") or type(destination) ~= "string" then
		return
	end

	if StealSeedService.IsCarrier(player) then
		VisualFXRemote:FireClient(player, "Toast", {
			message = "🚫 Téléportation bloquée en portant la Capsule ! Cours jusqu'à ta parcelle !",
			color = Color3.fromRGB(255, 110, 90),
			sound = "Error",
		})
		return
	end

	local dest = destination
	if dest == "Parcelle" then
		dest = "Plot"
	elseif dest == "WeedZone" or dest == "Herbes" then
		dest = "Weeds"
	elseif dest == "Lab" then
		dest = "Machine"
	elseif dest == "Arena" or dest == "Steal" then
		dest = "StealArena"
	end

	PlotManager.TeleportPlayerTo(player, dest)
	if dest == "Plot" then
		local profile = ProfileStore.GetProfile(player)
		local plot = playerPlots[player]
		local state = if plot then CombatEngine.GetPlotState(plot.id) else nil
		if profile and state and type((CombatEngine :: any).ApplyDewBetweenWaves) == "function" then
			if (CombatEngine :: any).ApplyDewBetweenWaves(state, profile) > 0 then
				pushGameState(player, "fast")
			end
		end
	end
end)

StealArenaActionRemote.OnServerEvent:Connect(function(player: Player, action: any)
	if not checkRateLimit(player, "StealArenaAction") or type(action) ~= "string" then
		return
	end
	StealSeedService.HandleAction(player, action)
end)

local function onPlayerAdded(player: Player)
	local plot = PlotManager.AssignPlot(player)
	if not plot then
		player:Kick("Toutes les parcelles sont actuellement occupées.")
		return
	end

	local profile, loadedOk = ProfileStore.LoadPlayerProfile(player)
	if not player.Parent then
		if loadedOk then
			ProfileStore.ReleaseSessionLock(player)
		end
		ProfileStore.RemovePlayer(player)
		PlotManager.ReleasePlot(player)
		return
	end

	ProfileStore.SetProfile(player, profile, loadedOk)
	PlaytestTelemetryService.OnPlayerAdded(player, profile)
	playerPlots[player] = plot
	CombatEngine.CreatePlotRuntimeState(player, plot)

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local brainCash = Instance.new("IntValue")
	brainCash.Name = "BrainCash"
	brainCash.Value = math.floor(profile.cash)
	brainCash.Parent = leaderstats

	local vague = Instance.new("IntValue")
	vague.Name = "Vague"
	vague.Value = 0
	vague.Parent = leaderstats

	PlotManager.ApplyParcelTierVisuals(plot, profile.unlockedParcelTier)
	updatePlayerPlotSign(player)

	player.CharacterAdded:Connect(function(character: Model)
		local root = character:WaitForChild("HumanoidRootPart", 5)
		if root and player.Parent and playerPlots[player] == plot then
			task.defer(function()
				if character.Parent then
					PlotManager.TeleportPlayerTo(player, "Plot")
				end
			end)
		end
	end)

	if player.Character then
		PlotManager.TeleportPlayerTo(player, "Plot")
	end

	-- Re-vérifie après le éventuel yield de RequestStreamAroundAsync que le joueur est toujours connecté
	if not player.Parent or playerPlots[player] ~= plot then
		return
	end

	QuestService.EnsureDailyQuestsForToday(profile)
	ProfileStore.ComputeOfflineHarvestOnJoin(profile, os.time())
	QuestService.MarkDirty(player, "both")
	if loadedOk then
		LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
	else
		LeaderboardService.UpdateHubBoard()
	end
	pushGameState(player)

	-- Conformité Roblox TextService : refiltrer les noms sauvegardés à la connexion (snapshot immuable)
	local seedsToRefilter: { any } = {}
	for _, s in ipairs(profile.customSeeds) do
		if type(s.customName) == "string" and s.customName ~= "" then
			table.insert(seedsToRefilter, s)
		end
	end
	for _, s in ipairs(profile.pendingSeedLoot) do
		if type(s.customName) == "string" and s.customName ~= "" then
			table.insert(seedsToRefilter, s)
		end
	end
	if #seedsToRefilter > 0 then
		task.spawn(function()
			local changed = false
			for _, s in ipairs(seedsToRefilter) do
				if not player.Parent or ProfileStore.GetProfile(player) ~= profile then
					break
				end
				if type(s.customName) == "string" and s.customName ~= "" then
					local ok, filtered = ProfileStore.FilterCustomSeedName(player, s.customName)
					if ok and filtered then
						if filtered ~= s.customName then
							s.customName = filtered
							changed = true
						end
					else
						s.customName = nil
						changed = true
					end
				end
			end
			if changed and player.Parent and ProfileStore.GetProfile(player) == profile then
				pushGameState(player)
			end
		end)
	end

	-- Commandes chat de test Studio (/meteo, /global, /vague) utilisables directement en vue Client
	if RunService:IsStudio() then
		player.Chatted:Connect(function(rawMsg: string)
			local msg = string.gsub(rawMsg or "", "^%s*(.-)%s*$", "%1")
			local args = string.split(msg, " ")
			local cmd = string.lower(args[1] or "")
			if cmd == "/meteo" or cmd == "/weather" then
				local arg = args[2] or "PluieFrutigerAero"
				if string.lower(arg) == "off" or string.lower(arg) == "clear" or arg == "" then
					WeatherEventService.ClearPlotWeather(CombatEngine.GetPlotState(plot.id))
					pushGameState(player, "fast")
				elseif GameConfig.LOCAL_WEATHERS and GameConfig.LOCAL_WEATHERS[arg] ~= nil then
					WeatherEventService.ActivatePlotWeather(CombatEngine.GetPlotState(plot.id), arg)
					pushGameState(player, "fast")
				else
					VisualFXRemote:FireClient(player, "Toast", {
						message = "🌤️ Météos : PluieFrutigerAero, PluieOrbes, BrouillardViolet, SprintZombie, BoostSolaire, BrainrotOverdrive (ou off)",
						color = Color3.fromRGB(255, 200, 80),
					})
				end
			elseif cmd == "/global" then
				local arg = args[2] or "OrageCyberpunk"
				if string.lower(arg) == "off" or string.lower(arg) == "clear" or arg == "" then
					WeatherEventService.SetGlobalWeather(nil)
				elseif GameConfig.GLOBAL_WEATHERS and GameConfig.GLOBAL_WEATHERS[arg] ~= nil then
					local dur = tonumber(args[3]) or 90
					WeatherEventService.SetGlobalWeather(arg, dur)
				else
					VisualFXRemote:FireClient(player, "Toast", {
						message = "🌍 Météos Globales : OrageCyberpunk, EclipseBrainrot, PluieCristal, SoleilFrutiger (ou off)",
						color = Color3.fromRGB(205, 130, 255),
					})
				end
			elseif cmd == "/vague" or cmd == "/wave" then
				local targetW = tonumber(args[2]) or 5
				local cashBoost = tonumber(args[3]) or 1000
				local b = ServerScriptService:FindFirstChild("_TestSetWave")
				if b and b:IsA("BindableEvent") then
					b:Fire(player, targetW, cashBoost)
				end
			elseif cmd == "/steal" or cmd == "/arena" then
				local arg = string.lower(args[2] or "spawn")
				if arg == "off" or arg == "clear" then
					StealSeedService.ClearActiveEvent()
				else
					StealSeedService.SpawnCapsule(args[2])
				end
			elseif cmd == "/offline" then
				local mins = math.max(2, math.floor(tonumber(args[2]) or 120))
				profile.lastOnlineTimestamp = os.time() - (mins * 60)
				ProfileStore.ComputeOfflineHarvestOnJoin(profile, os.time())
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"💤 Simulation hors-ligne (%d min) : +%d $ / +%d ⚙️ prêts !",
						mins,
						profile.pendingOfflineCash or 0,
						profile.pendingOfflineOrganParts or 0
					),
					color = Color3.fromRGB(115, 220, 255),
				})
				pushGameState(player, "full")
			elseif cmd == "/rebirthready" then
				local req = GameConfig.GetRebirthRequirements(profile.rebirthCount or 0)
				local reqTier = math.max(1, math.floor(tonumber(req and req.reqParcelTier) or 5))
				local reqWave = math.max(1, math.floor(tonumber(req and req.reqBestWave) or 5))
				profile.unlockedParcelTier = math.max(profile.unlockedParcelTier or 1, reqTier)
				profile.bestWave = math.max(profile.bestWave or 0, reqWave)
				PlotManager.ApplyParcelTierVisuals(plot, profile.unlockedParcelTier)
				updatePlayerPlotSign(player)
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"⭐ Rebirth prêt : Parcelle %d & Record Vague %d !",
						profile.unlockedParcelTier,
						profile.bestWave
					),
					color = Color3.fromRGB(255, 210, 65),
				})
				pushGameState(player, "full")
			elseif cmd == "/organs" then
				local count = math.max(1, math.floor(tonumber(args[2]) or 10))
				profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + count
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"⚙️ +%d Pièces d'Organes ajoutées (Total : %d) !",
						count,
						profile.organParts
					),
					color = Color3.fromRGB(115, 225, 255),
				})
				pushGameState(player, "full")
			end
		end)
	end
end

local function onPlayerRemoving(player: Player)
	-- 1) Capture les scores finaux AVANT le nettoyage (jamais écraser le leaderboard à 0 !)
	local finalProfile = ProfileStore.GetProfile(player)
	local loadedOk = ProfileStore.IsProfileLoadedOk(player)
	local finalBestWave = if finalProfile then (tonumber(finalProfile.bestWave) or 0) else 0
	local finalCash = if finalProfile then (tonumber(finalProfile.cash) or 0) else 0

	-- 2) Stoppe immédiatement combat, parcelle et services avant tout yield DataStore
	StealSeedService.OnPlayerRemoving(player)

	local plot = playerPlots[player]
	playerPlots[player] = nil
	if plot then
		local stateBeforeLeave = CombatEngine.GetPlotState(plot.id)
		if stateBeforeLeave then
			ProfileStore.UpdatePlotArmySnapshot(player, CombatEngine.BuildPlotArmySnapshot(stateBeforeLeave))
		end
		CombatEngine.RemovePlotState(plot.id)
		PlotManager.ReleasePlot(player)
	end

	if finalProfile then
		BossService.AutoClaimPendingChestsOnLeave(player, finalProfile)
	end
	BossService.ClearPlayer(player)
	QuestService.CleanupPlayer(player)
	GeneticsService.CleanupPlayer(player)
	PlaytestTelemetryService.OnPlayerRemoving(player)
	actionTimestamps[player] = nil
	WeedRewardHandler.ClearPlayer(player.UserId)

	-- 3) Sauvegarde DataStore + libération du verrou de session (protégé par pcall)
	pcall(function()
		ProfileStore.SavePlayerProfile(player, true, true)
	end)
	ProfileStore.RemovePlayer(player)

	-- 4) Synchronise le vrai score final (uniquement si profil valide chargé) puis nettoie le cache joueur
	if loadedOk and finalProfile then
		LeaderboardService.OnPlayerScoreChanged(player, finalBestWave, finalCash, true)
	else
		LeaderboardService.UpdateHubBoard()
	end
	LeaderboardService.OnPlayerRemoving(player)
end
-- Initialisation des services monde & herbes
local gameWorld = Workspace:WaitForChild("GameWorld", 10)
local plotsFolder = if gameWorld then gameWorld:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
if plotsFolder and plotsFolder:IsA("Folder") then
	PlotManager.Init(plotsFolder)
else
	warn("[GardenServer] Plots folder not found; PlotManager not initialized.")
end

local hubFolder = if gameWorld then gameWorld:FindFirstChild("Hub") else nil
local hubBoard: Model? = if hubFolder then hubFolder:FindFirstChild("HubLeaderboard") :: Model? else nil
if hubFolder and not hubBoard then
	local wbMod = Modules:FindFirstChild("WorldBuilder")
	if wbMod then
		local okWb, wbObj = pcall(function()
			return (require :: any)(wbMod)
		end)
		if okWb and type(wbObj) == "table" and type((wbObj :: any).BuildHubLeaderboard) == "function" then
			hubBoard = (wbObj :: any).BuildHubLeaderboard(hubFolder)
		end
	end
end
LeaderboardService.Init(hubBoard, ProfileStore, {
	LeaderboardUpdate = LeaderboardUpdateRemote,
})
RequestLeaderboardRemote.OnServerEvent:Connect(function(player: Player)
	if not checkRateLimit(player, "RequestLeaderboard") then
		return
	end
	LeaderboardUpdateRemote:FireClient(player, LeaderboardService.BuildPayloadForPlayer(player))
end)

local weedZone = if hubFolder then hubFolder:FindFirstChild("WeedZone") else Workspace:FindFirstChild("WeedZone", true)
if weedZone and weedZone:IsA("Model") then
	WeedFarmService.Init(weedZone, WeedRewardHandler.OnWeedPulled)
else
	warn("[GardenServer] WeedZone Model not found; WeedFarmService not initialized.")
end

local stealArena = if hubFolder then hubFolder:FindFirstChild("StealArena") else nil
if hubFolder and not stealArena then
	local wbMod = Modules:FindFirstChild("WorldBuilder")
	if wbMod then
		local okWb, wbObj = pcall(function()
			return (require :: any)(wbMod)
		end)
		if okWb and type(wbObj) == "table" and type((wbObj :: any).BuildStealArena) == "function" then
			stealArena = (wbObj :: any).BuildStealArena(hubFolder)
		end
	end
end
StealSeedService.Init(if stealArena and stealArena:IsA("Model") then stealArena else nil, {
	GameConfig = GameConfig,
	GeneticsSystem = GeneticsSystem,
	PlotManager = PlotManager,
	ProfileStore = ProfileStore,
	GeneticsService = GeneticsService,
	WeatherEventService = WeatherEventService,
	LeaderboardService = LeaderboardService,
	VisualFXRemote = VisualFXRemote,
	PushGameState = pushGameState,
})

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, existingPlayer in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, existingPlayer)
end

-- Démarrage des boucles de fond des services modulaires
ProfileStore.StartAutosaveLoop()
ProfileStore.RegisterBindToClose(function()
	for player, plot in pairs(playerPlots) do
		if plot then
			local st = CombatEngine.GetPlotState(plot.id)
			if st then
				ProfileStore.UpdatePlotArmySnapshot(player, CombatEngine.BuildPlotArmySnapshot(st))
			end
		end
	end
end)
QuestService.StartMidnightResetLoop()
WeatherEventService.StartGlobalLoop()
StealSeedService.StartLoop()
CombatEngine.StartHeartbeatLoop()

-- Hooks Studio-only isolés dans `StudioTestHooks.luau`
StudioTestHooks.Init(serverServiceCtx)
