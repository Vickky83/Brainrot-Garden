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

local HttpService = game:GetService("HttpService")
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

-- ============================================================================
-- CONSTANTES SERVEUR & ANTI-EXPLOIT
-- ============================================================================

local TELEPORT_COOLDOWN = 0.5
local MAX_PLOT_INTERACTION_DISTANCE = 130
local SHOP_RESTOCK_INTERVAL = tonumber(GameConfig.SHOP_RESTOCK_INTERVAL) or 180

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
-- Compteur de garantie (pity) de pièces d'organes ⚙️ en WeedZone, nettoyé sur PlayerRemoving
local pullSinceOrganByUserId: { [number]: number } = {}

local shopCycleId = 1
local shopOffers: { any } = if type(GameConfig.GenerateRotatingShopOffers) == "function"
	then GameConfig.GenerateRotatingShopOffers(1)
	else {}
local shopNextRestockTime = os.time() + SHOP_RESTOCK_INTERVAL
-- Indexé par UserId (vidé uniquement au restock) pour bloquer le bypass par reconnexion sur le même serveur
local shopPurchasedByUserId: { [number]: { [string]: number } } = {}

-- Références déclarées en avant pour éviter toute dépendance circulaire entre services
local questService: any = nil
local geneticsService: any = nil
local combatEngine: any = nil
local weatherEventService: any = WeatherEventService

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

local function buildShopOffersForPlayer(player: Player): { any }
	local purchasedMap = shopPurchasedByUserId[player.UserId] or {}
	local list: { any } = {}
	for _, offer in ipairs(shopOffers) do
		local copy = table.clone(offer)
		local bought = tonumber(purchasedMap[offer.id]) or 0
		local maxStock = tonumber(offer.maxStock) or 1
		copy.remainingStock = math.max(0, maxStock - bought)
		table.insert(list, copy)
	end
	return list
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

-- Construit le bloc tutoriel envoyé dans GameStateUpdate (Étape 30)
local function buildTutorialPayload(profile: any): { [string]: any }
	local t = if type(profile) == "table" and type(profile.tutorial) == "table" then profile.tutorial else nil
	local completed = if t then (t.completed == true) else true
	local step = if completed then 5 elseif t then math.clamp(math.floor(tonumber(t.step) or 1), 1, 5) else 5
	return {
		completed = completed,
		step = step,
		plantedSunflower = if t then (t.plantedSunflower == true) else false,
		plantedPisto = if t then (t.plantedPisto == true) else false,
	}
end

-- Progression autoritaire serveur du Tutoriel 60 s (anti-exploit : chaque prime n'est versée qu'une fois)
local function onTutorialEvent(player: Player, eventKind: string, payload: { [string]: any }?)
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return
	end
	local data = payload or {}

	-- Télémétrie entonnoir (Étape 31) : suit les vagues et jalons même après la fin du tutoriel
	if eventKind == "WaveCleared" then
		local clearedWave = tonumber(data.wave) or 0
		if clearedWave >= 1 then
			PlaytestTelemetryService.RecordWaveCleared(player, clearedWave, profile)
		end
	elseif eventKind == "FirstGraft" then
		PlaytestTelemetryService.RecordStep(player, 5, profile)
	elseif eventKind == "PlantPlaced" then
		local primaryId = tostring(data.primaryId or "")
		if primaryId == "TournesolSkibidi" then
			PlaytestTelemetryService.RecordStep(player, 2, profile)
		elseif primaryId == "PistoSigma" then
			PlaytestTelemetryService.RecordStep(player, 3, profile)
		end
		if data.isCustom == true then
			PlaytestTelemetryService.RecordStep(player, 6, profile)
		end
	end

	if type(profile.tutorial) ~= "table" then
		return
	end
	local t = profile.tutorial
	if t.completed == true then
		return
	end

	if eventKind == "PlantPlaced" then
		local primaryId = tostring(data.primaryId or "")
		local isCustom = data.isCustom == true
		local plotPlantCount = tonumber(data.plotPlantCount) or 0

		if t.step <= 1 then
			if primaryId == "TournesolSkibidi" then
				t.plantedSunflower = true
				if not t.bonus1Given then
					t.bonus1Given = true
					profile.cash += 60
					VisualFXRemote:FireClient(player, "Toast", {
						message = "🎓 Bien joué ! +60 $ offerts — pose maintenant un Pisto-Sigma devant !",
						color = Color3.fromRGB(255, 218, 88),
					})
				end
			elseif primaryId == "PistoSigma" then
				t.plantedPisto = true
			end

			if (t.plantedSunflower and t.plantedPisto) or plotPlantCount >= 2 then
				t.step = 2
				VisualFXRemote:FireClient(player, "Toast", {
					message = "⚔️ Jardin prêt ! Clique sur LANCER VAGUE pour défendre ta parcelle !",
					color = Color3.fromRGB(116, 236, 118),
				})
			end
		elseif t.step == 4 and isCustom then
			t.step = 5
			t.completed = true
			if not t.bonus4Given then
				t.bonus4Given = true
				profile.cash += 50
			end
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🏆 Tutoriel terminé ! +50 $ — Boutique, Bonus & Menu débloqués !",
				color = Color3.fromRGB(255, 218, 88),
			})
		end
	elseif eventKind == "WaveCleared" then
		local clearedWave = tonumber(data.wave) or 0
		if t.step <= 2 and clearedWave >= 1 then
			t.step = 3
			if not t.bonus2Given then
				t.bonus2Given = true
				profile.cash += 50
			end
			-- Garantit au moins 1 Pièce d'Organe pour permettre la 1re greffe immédiate
			if (tonumber(profile.organParts) or 0) < 1 then
				profile.organParts = 1
			end
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🧬 Vague 1 vaincue ! +50 $ — ouvre le Labo à gauche pour greffer ton 1er organe !",
				color = Color3.fromRGB(118, 228, 255),
			})
		end
	elseif eventKind == "FirstGraft" then
		if t.step <= 3 then
			t.step = 4
			-- Petit coup de pouce (+45 $) afin que le joueur puisse poser immédiatement sa 1re hybride sans attendre
			profile.cash += 45
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🌱 Plante monstre créée ! +45 $ — ferme le Labo et pose ton hybride sur ton jardin !",
				color = Color3.fromRGB(116, 236, 118),
			})
		end
	end
end

local function pushGameState(player: Player, mode: ("full" | "fast")?)
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot then
		return
	end

	local state = if combatEngine then combatEngine.GetPlotState(plot.id) else nil
	ProfileStore.SyncLeaderstats(player, if state then state.wave else nil)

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
			freeMovesRemaining = freeMovesRemaining,
			seedCooldowns = seedCooldowns,
			juiceGauge = juiceGauge,
			weedProgress = weedProgressPayload,
			gameOver = if state then state.gameOver else false,
			defeatInfo = if state and state.gameOver then (state.lastDefeatInfo or false) else false,
			tutorial = buildTutorialPayload(profile),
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
		tutorial = buildTutorialPayload(profile),
		settings = table.clone(profile.settings),
		codex = questService.ComputeCodexSummary(profile),
		shopCycleId = shopCycleId,
		shopNextRestockTime = shopNextRestockTime,
		shopRestockRemaining = math.max(0, shopNextRestockTime - os.time()),
		shopOffers = buildShopOffersForPlayer(player),
		bestWave = profile.bestWave,
		autoWaveEnabled = profile.autoWaveEnabled == true,
		autoWaveUnlocked = (profile.bestWave >= 3),
		wave = if state then state.wave else 0,
		currentWave = if state then state.wave else 0,
		waveActive = if state then state.waveActive else false,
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
	OnTutorialEvent = onTutorialEvent,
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
	},
	CheckRateLimit = checkRateLimit,
	IsFiniteInt = isFiniteInt,
	IsPlayerNearPlot = isPlayerNearPlot,
	GetPlayerPlot = function(player: Player)
		return playerPlots[player]
	end,
	PushGameState = pushGameState,
	UpdatePlayerPlotSign = updatePlayerPlotSign,
	OnTutorialEvent = onTutorialEvent,
	OnPlotArmyChanged = function(player: Player, armyList: { any })
		ProfileStore.UpdatePlotArmySnapshot(player, armyList)
	end,
})

-- ============================================================================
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

BuyParcelTierRemote.OnServerEvent:Connect(function(player: Player, tierIndex: any)
	if not checkRateLimit(player, "BuyParcelTier") or not isFiniteInt(tierIndex) then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot or plot.ownerUserId ~= player.UserId then
		return
	end

	if tierIndex ~= profile.unlockedParcelTier + 1 then
		return
	end

	local tiers = GameConfig.PARCEL_TIERS
	if type(tiers) ~= "table" or not tiers[tierIndex] then
		return
	end

	local tierCfg = tiers[tierIndex]
	local cost = tonumber(tierCfg.cost) or 0
	if profile.cash < cost then
		return
	end

	profile.cash -= cost
	profile.unlockedParcelTier = tierIndex
	QuestService.MarkDirty(player, "both")
	PlotManager.ApplyParcelTierVisuals(plot, tierIndex)
	updatePlayerPlotSign(player)
	QuestService.RecordQuestProgress(player, "ParcelTier", tierIndex)

	VisualFXRemote:FireClient(player, "ParcelUnlocked", {
		plotId = plot.id,
		tier = tierIndex,
		position = plot.originCFrame.Position,
		sound = "ParcelUpgrade",
	})
	pushGameState(player)
end)

UnlockPlantRemote.OnServerEvent:Connect(function(player: Player, plantId: any)
	if not checkRateLimit(player, "UnlockPlant") or type(plantId) ~= "string" or #plantId > 48 then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return
	end

	local plantCfg = GameConfig.PLANTS[plantId]
	if not plantCfg or profile.unlockedPlants[plantId] == true then
		return
	end

	local reqRebirth = math.max(0, math.floor(tonumber(plantCfg.requiresRebirth) or 0))
	if reqRebirth > 0 and (tonumber(profile.rebirthCount) or 0) < reqRebirth then
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format(
				"🔒 Rebirth %d requis pour débloquer %s !",
				reqRebirth,
				tostring(plantCfg.name or plantId)
			),
			color = Color3.fromRGB(255, 195, 70),
			sound = "Error",
		})
		return
	end

	local unlockCost = tonumber(plantCfg.unlockCost) or 0
	if profile.cash < unlockCost then
		return
	end

	profile.cash -= unlockCost
	profile.unlockedPlants[plantId] = true
	QuestService.MarkDirty(player, "quests")
	QuestService.RecordCodexDiscovery(player, profile, {
		plantId = plantId,
		category = "BrainrotCore",
	})
	updatePlayerPlotSign(player)

	VisualFXRemote:FireClient(player, "Toast", {
		message = "🌱 Débloqué : " .. tostring(plantCfg.name or plantId),
		sound = "UnlockPlant",
	})
	pushGameState(player)
end)

BuyShopOfferRemote.OnServerEvent:Connect(function(player: Player, offerId: any)
	if not checkRateLimit(player, "BuyShopOffer") or type(offerId) ~= "string" or #offerId > 64 then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return
	end

	local waterToolCfg = getToolConfig("WateringCan")
	local fertToolCfg = getToolConfig("Fertilizer")
	local waterOfferId = if waterToolCfg
		then tostring(waterToolCfg.offerId or "perm_watering_can")
		else "perm_watering_can"
	local fertOfferId = if fertToolCfg
		then tostring(fertToolCfg.offerId or "perm_fertilizer_1")
		else "perm_fertilizer_1"

	if offerId == waterOfferId or offerId == "WateringCan" then
		if profile.tools.WateringCan == true then
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🚿 Tu possèdes déjà l'Arrosoir Brainrot !",
				sound = "Error",
			})
			return
		end
		local price = tonumber(waterToolCfg and waterToolCfg.price) or 120
		if profile.cash < price then
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", price),
				sound = "Error",
			})
			return
		end
		profile.cash -= price
		profile.tools.WateringCan = true
		VisualFXRemote:FireClient(player, "Toast", {
			message = "🚿 Arrosoir Brainrot acheté ! Ajouté à ta Hotbar.",
			sound = "ShopBuy",
		})
		pushGameState(player)
		return
	elseif offerId == fertOfferId or offerId == "Fertilizer" then
		local price = tonumber(fertToolCfg and fertToolCfg.price) or 60
		if profile.cash < price then
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", price),
				sound = "Error",
			})
			return
		end
		profile.cash -= price
		profile.inventory.fertilizer = math.min(999, (profile.inventory.fertilizer or 0) + 1)
		VisualFXRemote:FireClient(player, "Toast", {
			message = "✨ +1 Engrais Brainrot acheté !",
			sound = "ShopBuy",
		})
		pushGameState(player)
		return
	end

	local targetOffer: any = nil
	for _, offer in ipairs(shopOffers) do
		if offer.id == offerId then
			targetOffer = offer
			break
		end
	end

	if not targetOffer then
		VisualFXRemote:FireClient(player, "Toast", {
			message = "🔄 Offre expirée, stock actualisé !",
			sound = "Error",
		})
		pushGameState(player)
		return
	end

	local purchasedMap = shopPurchasedByUserId[player.UserId]
	if not purchasedMap then
		purchasedMap = {}
		shopPurchasedByUserId[player.UserId] = purchasedMap
	end
	local bought = tonumber(purchasedMap[offerId]) or 0
	local maxStock = tonumber(targetOffer.maxStock) or 1
	if maxStock <= 0 then
		VisualFXRemote:FireClient(player, "Toast", {
			message = "👑 Offre Mythique en rupture ! Patiente jusqu'au restock.",
			color = Color3.fromRGB(255, 165, 65),
			sound = "Error",
		})
		return
	end
	if bought >= maxStock then
		return
	end

	local price = tonumber(targetOffer.price) or 0
	if price <= 0 or profile.cash < price then
		return
	end

	if targetOffer.kind == "PreMutatedSeed" then
		local maxCustomSeeds = ProfileStore.GetMaxCustomSeeds(profile)
		if #profile.customSeeds >= maxCustomSeeds and #profile.pendingSeedLoot >= ProfileStore.MAX_PENDING_LOOT then
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format(
					"⚠️ Inventaire (%d/%d) et File de Loot (%d/%d) pleins !",
					maxCustomSeeds,
					maxCustomSeeds,
					ProfileStore.MAX_PENDING_LOOT,
					ProfileStore.MAX_PENDING_LOOT
				),
				sound = "Error",
			})
			return
		end
		if type(targetOffer.plantId) ~= "string" or GameConfig.PLANTS[targetOffer.plantId] == nil then
			return
		end
		local newSeed =
			GeneticsSystem.CreateSeedInstance(targetOffer.plantId, targetOffer.dna, nil, nil, targetOffer.category)
		profile.cash -= price
		purchasedMap[offerId] = bought + 1
		local outcome = GeneticsService.GrantCustomSeedOrQueue(player, profile, newSeed, "Boutique")
		if outcome == "added" then
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🧬 Achat réussi : " .. tostring(targetOffer.title),
				sound = "ShopBuy",
			})
		end
	elseif targetOffer.kind == "Fertilizer" then
		local qty = math.max(1, math.floor(tonumber(targetOffer.quantity) or 1))
		profile.cash -= price
		purchasedMap[offerId] = bought + 1
		profile.inventory.fertilizer = math.min(999, (profile.inventory.fertilizer or 0) + qty)
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("✨ +%d Engrais Brainrot reçu !", qty),
			sound = "ShopBuy",
		})
	elseif targetOffer.kind == "OrganParts" then
		local qty = math.max(1, math.floor(tonumber(targetOffer.quantity) or 1))
		profile.cash -= price
		purchasedMap[offerId] = bought + 1
		profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + qty
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("⚙️ +%d Pièce(s) d'Organes obtenue(s) !", qty),
			color = Color3.fromRGB(115, 225, 255),
			sound = "ShopBuy",
		})
	else
		return
	end

	pushGameState(player)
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

-- ============================================================================
-- RÉTENTION : CONNEXION 7J, RÉCOLTE HORS-LIGNE & PRESTIGE (REBIRTH)
-- ============================================================================

local function handleClaimDailyLogin(player: Player): (boolean, string?)
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local ok, msg = questService.ClaimDailyLoginReward(player, profile, geneticsService)
	if ok then
		LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
		VisualFXRemote:FireClient(player, "Toast", {
			message = msg or "🎁 Récompense journalière réclamée !",
			color = Color3.fromRGB(95, 230, 130),
			sound = "DailyLogin",
		})
		pushGameState(player)
		return true, msg
	elseif type(msg) == "string" and msg ~= "" then
		VisualFXRemote:FireClient(player, "Toast", {
			message = msg,
			color = Color3.fromRGB(245, 165, 65),
			sound = "Error",
		})
	end
	return false, msg
end

local function handleClaimOfflineHarvest(player: Player): (boolean, string)
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return false, "no_profile"
	end
	local offlineCash = math.max(0, math.floor(tonumber(profile.pendingOfflineCash) or 0))
	local offlineParts = math.max(0, math.floor(tonumber(profile.pendingOfflineOrganParts) or 0))
	if offlineCash <= 0 and offlineParts <= 0 then
		VisualFXRemote:FireClient(player, "Toast", {
			message = "💤 Aucune récolte hors-ligne en attente pour le moment.",
			color = Color3.fromRGB(185, 195, 215),
			sound = "Error",
		})
		return false, "empty"
	end

	-- Anti-duplication strict : remise à zéro AVANT de créditer les gains
	profile.pendingOfflineCash = 0
	profile.pendingOfflineOrganParts = 0
	profile.pendingOfflineSeconds = 0
	QuestService.MarkDirty(player, "retention")

	if offlineCash > 0 then
		profile.cash += offlineCash
	end
	if offlineParts > 0 then
		profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + offlineParts
	end

	LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
	VisualFXRemote:FireClient(player, "Toast", {
		message = if offlineParts > 0
			then string.format(
				"💤 Récolte hors-ligne récupérée : +%d $ et +%d ⚙️ !",
				offlineCash,
				offlineParts
			)
			else string.format("💤 Récolte hors-ligne récupérée : +%d $ !", offlineCash),
		color = Color3.fromRGB(95, 230, 145),
		sound = "OfflineClaim",
	})
	pushGameState(player)
	return true, "claimed"
end

local function handleTriggerRebirth(player: Player): (boolean, string)
	local profile = ProfileStore.GetProfile(player)
	local plot = playerPlots[player]
	if not profile or not plot or plot.ownerUserId ~= player.UserId then
		return false, "no_plot"
	end
	local state = if combatEngine then combatEngine.GetPlotState(plot.id) else nil
	if not state then
		return false, "no_state"
	end
	if state.waveActive == true then
		VisualFXRemote:FireClient(player, "Toast", {
			message = "⚠️ Termine la vague en cours avant de lancer un Rebirth !",
			color = Color3.fromRGB(245, 160, 65),
			sound = "Error",
		})
		return false, "wave_active"
	end

	local rebirthCfg = GameConfig.REBIRTH_CONFIG or {}
	local maxRebirth = math.max(1, math.floor(tonumber(rebirthCfg.MAX_REBIRTH) or 10))
	local currentRebirth = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
	if currentRebirth >= maxRebirth then
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("👑 Tu as déjà atteint le rang maximum (Rebirth %d) !", maxRebirth),
			color = Color3.fromRGB(255, 205, 65),
			sound = "Error",
		})
		return false, "max_rebirth"
	end

	local req = GameConfig.GetRebirthRequirements(currentRebirth)
	local reqTier = math.max(1, math.floor(tonumber(req and req.reqParcelTier) or 5))
	local reqWave = math.max(1, math.floor(tonumber(req and req.reqBestWave) or 5))
	if (tonumber(profile.unlockedParcelTier) or 1) < reqTier or (tonumber(profile.bestWave) or 0) < reqWave then
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format(
				"🔒 Prérequis Rebirth : Parcelle %d/%d et Record Vague %d.",
				tonumber(profile.unlockedParcelTier) or 1,
				reqTier,
				reqWave
			),
			color = Color3.fromRGB(245, 150, 60),
			sound = "Error",
		})
		return false, "requirements_not_met"
	end

	local newRebirth = currentRebirth + 1
	local startingCash = math.max(0, math.floor(tonumber(rebirthCfg.STARTING_CASH_ON_REBIRTH) or 100))
	local rewardParts = math.max(0, math.floor(tonumber(rebirthCfg.REWARD_ORGAN_PARTS) or 4))

	-- Reset sélectif : Cash & Parcelle remis à zéro ; Plantes, Graines Custom,
	-- File de Loot, Codex, Succès, Outils, Organes et ADN Zombie conservés.
	profile.rebirthCount = newRebirth
	profile.cash = startingCash
	profile.unlockedParcelTier = 1
	profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + rewardParts
	QuestService.MarkDirty(player, "both")

	CombatEngine.ResetPlotForRebirth(plot.id)
	ProfileStore.UpdatePlotArmySnapshot(player, {})
	PlotManager.ApplyParcelTierVisuals(plot, 1)
	updatePlayerPlotSign(player)
	LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)

	local newMult = GameConfig.GetRebirthCashMultiplier(newRebirth)
	VisualFXRemote:FireClient(player, "Toast", {
		message = string.format(
			"⭐ REBIRTH %d RÉUSSI ! ×%.2f Cash permanent + %d ⚙️ Pièces d'Organes !",
			newRebirth,
			newMult,
			rewardParts
		),
		color = Color3.fromRGB(255, 210, 65),
		sound = "Rebirth",
	})
	VisualFXRemote:FireClient(player, "RebirthSuccess", {
		rebirthCount = newRebirth,
		cashMultiplier = newMult,
		rewardOrganParts = rewardParts,
		position = plot.originCFrame.Position,
	})
	pushGameState(player, "full")
	return true, "rebirth_ok"
end

ClaimDailyLoginRemote.OnServerEvent:Connect(function(player: Player)
	if not checkRateLimit(player, "ClaimDailyLogin") then
		return
	end
	handleClaimDailyLogin(player)
end)

ClaimOfflineHarvestRemote.OnServerEvent:Connect(function(player: Player)
	if not checkRateLimit(player, "ClaimOfflineHarvest") then
		return
	end
	handleClaimOfflineHarvest(player)
end)

TriggerRebirthRemote.OnServerEvent:Connect(function(player: Player)
	if not checkRateLimit(player, "TriggerRebirth") then
		return
	end
	handleTriggerRebirth(player)
end)

-- Action client du Tutoriel 60 s (`Skip` pour passer, `Reset` réservé à Studio pour les tests QA)
TutorialActionRemote.OnServerEvent:Connect(function(player: Player, actionName: any)
	if not checkRateLimit(player, "TutorialAction") or type(actionName) ~= "string" then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	if not profile or type(profile.tutorial) ~= "table" then
		return
	end
	if actionName == "Skip" then
		if not profile.tutorial.completed then
			profile.tutorial.completed = true
			profile.tutorial.step = 5
			PlaytestTelemetryService.RecordTutorialSkipped(player, profile)
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🎓 Tutoriel passé — tous les menus sont débloqués !",
				color = Color3.fromRGB(182, 202, 222),
			})
			pushGameState(player, "full")
		end
	elseif actionName == "Reset" and RunService:IsStudio() then
		profile.tutorial = {
			completed = false,
			step = 1,
			plantedSunflower = false,
			plantedPisto = false,
			bonus1Given = false,
			bonus2Given = false,
			bonus4Given = false,
		}
		pushGameState(player, "full")
	end
end)

-- Mise à jour sécurisée des paramètres audio et qualité VFX du joueur (Étape 34)
local ALLOWED_SETTING_KEYS: { [string]: boolean } = {
	musicVolume = true,
	sfxVolume = true,
	uiVolume = true,
	muted = true,
	vfxQuality = true,
	lowPerfPromptDismissed = true,
}

UpdateSettingsRemote.OnServerEvent:Connect(function(player: Player, payload: any)
	if not checkRateLimit(player, "UpdateSettings") or type(payload) ~= "table" then
		return
	end
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return
	end
	if type(profile.settings) ~= "table" then
		profile.settings = {
			musicVolume = 0.50,
			sfxVolume = 0.80,
			uiVolume = 0.80,
			muted = false,
			vfxQuality = "Eleve",
			lowPerfPromptDismissed = false,
		}
	end

	local settings: { [string]: any } = profile.settings
	local updated = false
	for key in pairs(ALLOWED_SETTING_KEYS) do
		local val = payload[key]
		if val ~= nil then
			if key == "musicVolume" or key == "sfxVolume" or key == "uiVolume" then
				if isFiniteNumber(val) then
					local clamped = math.clamp(val :: number, 0, 1)
					settings[key] = math.round(clamped * 100) / 100
					updated = true
				end
			elseif key == "muted" or key == "lowPerfPromptDismissed" then
				if type(val) == "boolean" then
					settings[key] = val
					updated = true
				end
			elseif key == "vfxQuality" then
				if val == "Eleve" or val == "Leger" then
					settings[key] = val
					updated = true
				end
			end
		end
	end

	if updated then
		pushGameState(player, "fast")
	end
end)

-- ============================================================================
-- CYCLE DE VIE JOUEURS, MAUVAISES HERBES, BOUTIQUE & BOUCLES SERVEUR
-- ============================================================================

local function onWeedPulled(player: Player, reward: number, pos: Vector3, phrase: string, meta: { [string]: any }?)
	local profile = ProfileStore.GetProfile(player)
	if not profile then
		return
	end

	local finalReward = QuestService.ApplyCodexCashBonus(profile, reward)
	profile.cash += finalReward
	profile.stats.weedsPulled += 1

	-- Tirage de Pièce d'Organe ⚙️ avec garantie pity (tous les 6 arrachages sans drop)
	local weedId = if meta then meta.weedId else nil
	local weedCfg = if type(weedId) == "string" and GameConfig.WEED_TYPES then GameConfig.WEED_TYPES[weedId] else nil
	local organChance = if meta and meta.organPartChance ~= nil
		then (tonumber(meta.organPartChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.organPartChance) or 0)
		else 0
	local bonusTwoChance = if meta and meta.bonusTwoPartsChance ~= nil
		then (tonumber(meta.bonusTwoPartsChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.bonusTwoPartsChance) or 0)
		else 0
	local pityThreshold = math.max(1, math.floor(tonumber(GameConfig.WEED_ORGAN_PITY_PULLS) or 6))

	local pullsSince = (pullSinceOrganByUserId[player.UserId] or 0) + 1
	local rolledOrgan = organChance > 0 and math.random() < organChance
	local organPartsGranted = 0
	if rolledOrgan or pullsSince >= pityThreshold then
		organPartsGranted = 1
		if rolledOrgan and bonusTwoChance > 0 and math.random() < bonusTwoChance then
			organPartsGranted = 2
		end
		pullSinceOrganByUserId[player.UserId] = 0
	else
		pullSinceOrganByUserId[player.UserId] = pullsSince
	end

	if type(profile.weedProgress) ~= "table" then
		profile.weedProgress = {
			dew = 0,
			compost = 0,
			dnaFragments = 0,
			capsuleFragments = 0,
			labDiscountVouchers = 0,
			ronceRageReady = false,
			unlockedPorchDecos = {},
			organ15mCount = 0,
			organ15mResetAt = 0,
			fert15mCount = 0,
			fert15mResetAt = 0,
			capsule1hCount = 0,
			capsule1hResetAt = 0,
		}
	end
	local wp = profile.weedProgress
	local caps = if type(GameConfig.WEED_RESOURCE_CAPS) == "table"
		then GameConfig.WEED_RESOURCE_CAPS
		else {
			dew = 3,
			compostPerFertilizer = 4,
			fertilizerCap15m = 3,
			organCap15m = 12,
			window15mSec = 900,
			dnaPerVoucher = 4,
			capsuleFragmentsPerCapsule = 5,
			capsuleCap1h = 1,
			window1hSec = 3600,
		}
	local nowUnix = os.time()
	local win15m = tonumber(caps.window15mSec) or 900
	local win1h = tonumber(caps.window1hSec) or 3600
	if (tonumber(wp.organ15mResetAt) or 0) <= nowUnix then
		wp.organ15mCount = 0
		wp.organ15mResetAt = nowUnix + win15m
	end
	if (tonumber(wp.fert15mResetAt) or 0) <= nowUnix then
		wp.fert15mCount = 0
		wp.fert15mResetAt = nowUnix + win15m
	end
	if (tonumber(wp.capsule1hResetAt) or 0) <= nowUnix then
		wp.capsule1hCount = 0
		wp.capsule1hResetAt = nowUnix + win1h
	end

	local organCap15m = tonumber(caps.organCap15m) or 12
	if organPartsGranted > 0 then
		if (wp.organ15mCount or 0) >= organCap15m then
			organPartsGranted = 0
		else
			local room = organCap15m - (wp.organ15mCount or 0)
			organPartsGranted = math.min(organPartsGranted, room)
			wp.organ15mCount = (wp.organ15mCount or 0) + organPartsGranted
			profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + organPartsGranted
		end
	end

	-- Mécaniques des 10 Herbes Criardes (PLAN_10_HERBES_CRIARDES.md) :
	-- 1) Rosée (PitiePousse 35 % / RougiPousse garantie, stock max 3)
	local guaranteedDew = if meta and meta.guaranteedDew ~= nil
		then math.max(0, math.floor(tonumber(meta.guaranteedDew) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.guaranteedDew) or 0))
		else 0
	local dewChance = if meta and meta.dewChance ~= nil
		then (tonumber(meta.dewChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.dewChance) or 0)
		else 0
	local dewGain = guaranteedDew
	if dewGain == 0 and dewChance > 0 and math.random() < dewChance then
		dewGain = 1
	end
	if dewGain > 0 then
		local dewCap = tonumber(caps.dew) or 3
		if (wp.dew or 0) < dewCap then
			wp.dew = math.min(dewCap, (wp.dew or 0) + dewGain)
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("💧 +1 Rosée (%d/%d) — appliquée entre les vagues !", wp.dew, dewCap),
				color = Color3.fromRGB(106, 230, 255),
			})
		end
	end

	-- 2) Compost (RonflHerbe 40 %, 4/4 -> +1 Engrais, cap 3 / 15 min)
	local compostChance = if meta and meta.compostChance ~= nil
		then (tonumber(meta.compostChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.compostChance) or 0)
		else 0
	if compostChance > 0 and math.random() < compostChance then
		local perFert = tonumber(caps.compostPerFertilizer) or 4
		local fertCap = tonumber(caps.fertilizerCap15m) or 3
		wp.compost = (wp.compost or 0) + 1
		if wp.compost >= perFert then
			if (wp.fert15mCount or 0) < fertCap then
				wp.compost -= perFert
				wp.fert15mCount = (wp.fert15mCount or 0) + 1
				profile.inventory.fertilizer = (profile.inventory.fertilizer or 0) + 1
				VisualFXRemote:FireClient(player, "Toast", {
					message = "✨ Compost 4/4 → +1 Engrais Brainrot ajouté !",
					color = Color3.fromRGB(132, 236, 86),
					sound = "Buy",
				})
			else
				wp.compost = perFert - 1
			end
		else
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("🌱 +1 Éclat de Compost (%d/%d)", wp.compost, perFert),
				color = Color3.fromRGB(145, 224, 122),
			})
		end
	end

	-- 3) Drop direct d'Engrais (RonceRage 20 % / CramponPousse 30 %, cap 3 / 15 min partagé)
	local fertChance = if meta and meta.fertilizerChance ~= nil
		then (tonumber(meta.fertilizerChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.fertilizerChance) or 0)
		else 0
	if fertChance > 0 and math.random() < fertChance then
		local fertCap = tonumber(caps.fertilizerCap15m) or 3
		if (wp.fert15mCount or 0) < fertCap then
			wp.fert15mCount = (wp.fert15mCount or 0) + 1
			profile.inventory.fertilizer = (profile.inventory.fertilizer or 0) + 1
			VisualFXRemote:FireClient(player, "Toast", {
				message = "✨ +1 Engrais Brainrot trouvé !",
				color = Color3.fromRGB(132, 236, 86),
				sound = "Buy",
			})
		end
	end

	-- 4) Rigol'Herbe : boost « Fou Rire » (+18 % vitesse Hub pendant 15 s, non cumulable)
	local speedPct = if meta and meta.speedBuffPct ~= nil
		then (tonumber(meta.speedBuffPct) or 0)
		elseif weedCfg then (tonumber(weedCfg.speedBuffPct) or 0)
		else 0
	if speedPct > 0 then
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local dur = math.max(5, tonumber(meta and meta.speedBuffSec or (weedCfg and weedCfg.speedBuffSec)) or 15)
		if hum then
			local baseWalk = tonumber(hum:GetAttribute("BaseWalkSpeed")) or 16
			if hum:GetAttribute("BaseWalkSpeed") == nil then
				hum:SetAttribute("BaseWalkSpeed", hum.WalkSpeed)
				baseWalk = hum.WalkSpeed
			end
			hum.WalkSpeed = math.round(baseWalk * (1 + speedPct))
			local token = HttpService:GenerateGUID(false)
			hum:SetAttribute("RigolBoostToken", token)
			task.delay(dur, function()
				if hum.Parent and hum:GetAttribute("RigolBoostToken") == token then
					hum.WalkSpeed = baseWalk
				end
			end)
		end
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("😂 Fou Rire ! +18 %% vitesse & combo 6 s (%ds) !", math.round(dur)),
			color = Color3.fromRGB(244, 232, 68),
		})
	end

	-- 5) Ronce-Rage : prépare le boost « Rage Verte » (+10 % cadence 20 s sur la prochaine vague)
	local fireRatePct = if meta and meta.fireRateBuffPct ~= nil
		then (tonumber(meta.fireRateBuffPct) or 0)
		elseif weedCfg then (tonumber(weedCfg.fireRateBuffPct) or 0)
		else 0
	if fireRatePct > 0 then
		wp.ronceRageReady = true
		VisualFXRemote:FireClient(player, "Toast", {
			message = "😡 Rage Verte prête ! +10 % cadence (20 s) à la prochaine vague !",
			color = Color3.fromRGB(255, 118, 168),
		})
	end

	-- 6) Choc-Racine / Truffe-Roi : Fragments ADN (4/4 -> Bon Labo -50 % cash, jamais sur ⚙️)
	local dnaGain = if meta and meta.dnaFragments ~= nil
		then math.max(0, math.floor(tonumber(meta.dnaFragments) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.dnaFragments) or 0))
		else 0
	if dnaGain > 0 then
		local perVoucher = tonumber(caps.dnaPerVoucher) or 4
		wp.dnaFragments = (wp.dnaFragments or 0) + dnaGain
		if wp.dnaFragments >= perVoucher then
			wp.dnaFragments -= perVoucher
			wp.labDiscountVouchers = math.min(10, (wp.labDiscountVouchers or 0) + 1)
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🧬 ADN 4/4 → Bon Labo -50 % cash prêt pour ta prochaine greffe !",
				color = Color3.fromRGB(82, 224, 255),
				sound = "QuestClaim",
			})
		else
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("🧬 +%d Fragment ADN (%d/%d)", dnaGain, wp.dnaFragments, perVoucher),
				color = Color3.fromRGB(82, 224, 255),
			})
		end
	end

	-- 7) Diva-Fleur / Truffe-Roi : Fragments Capsule Rare (5/5 -> Capsule Rare, cap 1 / heure)
	local capGain = if meta and meta.capsuleFragments ~= nil
		then math.max(0, math.floor(tonumber(meta.capsuleFragments) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.capsuleFragments) or 0))
		else 0
	if capGain > 0 then
		local perCapsule = tonumber(caps.capsuleFragmentsPerCapsule) or 5
		local cap1h = tonumber(caps.capsuleCap1h) or 1
		wp.capsuleFragments = (wp.capsuleFragments or 0) + capGain
		if wp.capsuleFragments >= perCapsule then
			if (wp.capsule1hCount or 0) < cap1h then
				wp.capsuleFragments -= perCapsule
				wp.capsule1hCount = (wp.capsule1hCount or 0) + 1
				local unlockedPool: { string } = {}
				for pid, ok in pairs(profile.unlockedPlants) do
					if ok == true and GameConfig.PLANTS[pid] ~= nil then
						table.insert(unlockedPool, pid)
					end
				end
				local sp = if #unlockedPool > 0 then unlockedPool[math.random(1, #unlockedPool)] else "PistoSigma"
				local cats = GameConfig.AESTHETIC_CATEGORIES_V1 or { "FrutigerAero", "Cyberpunk", "Cristal" }
				local cat = cats[math.random(1, #cats)]
				local elems = GeneticsSystem.ACTIVE_ELEMENTS
				local rareSeed = GeneticsSystem.CreateSeedInstance(sp, {
					Degats = 3,
					Cadence = 3,
					Vitalite = 2,
					Rendement = 2,
					Element = elems[math.random(1, #elems)],
					TraitSpecial = "Aucun",
				}, nil, nil, cat)
				GeneticsService.GrantCustomSeedOrQueue(player, profile, rareSeed, "Capsule Herbe")
				VisualFXRemote:FireClient(player, "Toast", {
					message = "🎁 Capsule 5/5 → 1 Capsule Graine Rare reçue !",
					color = Color3.fromRGB(255, 205, 65),
					sound = "QuestClaim",
				})
			else
				wp.capsuleFragments = perCapsule - 1
			end
		else
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("🎁 +%d Fragment Capsule (%d/%d)", capGain, wp.capsuleFragments, perCapsule),
				color = Color3.fromRGB(255, 198, 68),
			})
		end
	end

	-- 8) Diva-Fleur / Truffe-Roi : Titres Codex & Déco Porche prestige (0 pay-to-win)
	local titleUnlock = if meta and type(meta.unlocksTitle) == "string"
		then meta.unlocksTitle
		elseif weedCfg and type(weedCfg.unlocksTitle) == "string" then weedCfg.unlocksTitle
		else nil
	if titleUnlock and profile.codex and type(profile.codex.unlockedTitles) == "table" then
		if profile.codex.unlockedTitles[titleUnlock] ~= true then
			profile.codex.unlockedTitles[titleUnlock] = true
			QuestService.InvalidateCodexCache(profile)
			local titleLabel = (ProfileStore.CODEX_TITLE_LABELS and ProfileStore.CODEX_TITLE_LABELS[titleUnlock])
				or titleUnlock
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("👑 Nouveau Titre débloqué : %s !", tostring(titleLabel)),
				color = Color3.fromRGB(255, 215, 65),
				sound = "SecretRecipe",
			})
		end
	end
	local decoUnlock = if meta and type(meta.unlocksPorchDeco) == "string"
		then meta.unlocksPorchDeco
		elseif weedCfg and type(weedCfg.unlocksPorchDeco) == "string" then weedCfg.unlocksPorchDeco
		else nil
	if decoUnlock then
		if type(wp.unlockedPorchDecos) ~= "table" then
			wp.unlockedPorchDecos = {}
		end
		wp.unlockedPorchDecos[decoUnlock] = true
	end

	local questPullCount = if meta and meta.questPullCount ~= nil
		then math.max(1, math.floor(tonumber(meta.questPullCount) or 1))
		elseif weedCfg and weedCfg.questPullCount ~= nil then math.max(
			1,
			math.floor(tonumber(weedCfg.questPullCount) or 1)
		)
		else 1
	QuestService.RecordQuestProgress(player, "PullWeed", questPullCount)
	VisualFXRemote:FireClient(player, "WeedScream", {
		amount = finalReward,
		baseReward = if meta then meta.baseReward else reward,
		organParts = organPartsGranted,
		position = pos,
		phrase = phrase,
		weedId = weedId,
		rarity = if meta then meta.rarity else "Commun",
		comboCount = if meta then meta.comboCount else 1,
		comboMultiplier = if meta then meta.comboMultiplier else 1.0,
		color = if meta then meta.color else nil,
	})
	-- Diffuse le cri d'herbe aux joueurs voisins <= 65 studs via UnreliableRemoteEvent (sans doublon pour l'arracheur)
	local weedIdStr = if type(weedId) == "string" then weedId else nil
	local rarityStr = if meta and type(meta.rarity) == "string" then meta.rarity else "Commun"
	CombatEngine.QueueWorldCombatEvent(pos, "W", weedIdStr, rarityStr, 65, player)
	pushGameState(player, "fast")
end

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
	pullSinceOrganByUserId[player.UserId] = nil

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

local function rotateShopStock()
	shopCycleId += 1
	local featuredCategory = if weatherEventService then weatherEventService.GetActiveGlobalCategory() else nil
	shopOffers = if type(GameConfig.GenerateRotatingShopOffers) == "function"
		then GameConfig.GenerateRotatingShopOffers(shopCycleId, featuredCategory)
		else {}
	table.clear(shopPurchasedByUserId)
	shopNextRestockTime = os.time() + SHOP_RESTOCK_INTERVAL
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Parent and ProfileStore.GetProfile(p) and playerPlots[p] then
			VisualFXRemote:FireClient(p, "Toast", {
				message = "🔄 Stock de la Boutique renouvelé !",
			})
			pushGameState(p)
		end
	end
end

WeatherEventService.Init({
	GameConfig = GameConfig,
	VisualFXRemote = VisualFXRemote,
	OnGlobalWeatherChanged = function()
		rotateShopStock()
	end,
	ApplyWateringToPlot = CombatEngine.ApplyFreeWateringToPlot,
})

-- Hook de test Studio uniquement pour forcer une rotation boutique
local existingTestRestock = ServerScriptService:FindFirstChild("_TestForceShopRestock")
if existingTestRestock then
	existingTestRestock:Destroy()
end
if RunService:IsStudio() then
	local testRestockBindable = Instance.new("BindableEvent")
	testRestockBindable.Name = "_TestForceShopRestock"
	testRestockBindable.Parent = ServerScriptService
	testRestockBindable.Event:Connect(rotateShopStock)
end

-- Hook de test Studio pour sauter directement à une vague précise (ex: Vague 5 Boss)
local existingTestWave = ServerScriptService:FindFirstChild("_TestSetWave")
if existingTestWave then
	existingTestWave:Destroy()
end
if RunService:IsStudio() then
	local testWaveBindable = Instance.new("BindableEvent")
	testWaveBindable.Name = "_TestSetWave"
	testWaveBindable.Parent = ServerScriptService
	testWaveBindable.Event:Connect(function(player: Player?, nextWave: number?, bonusCash: number?)
		local targetPlayer = player or Players:GetPlayers()[1]
		if not targetPlayer then
			return
		end
		local profile = ProfileStore.GetProfile(targetPlayer)
		local plot = playerPlots[targetPlayer]
		local state = if plot then CombatEngine.GetPlotState(plot.id) else nil
		if not profile or not plot or not state then
			return
		end

		local targetNextWave = math.clamp(math.floor(tonumber(nextWave) or 5), 1, 999)
		for _, zombie in ipairs(state.zombies) do
			if zombie.model and zombie.model.Parent then
				zombie.model:Destroy()
			end
		end
		table.clear(state.zombies)
		for _, proj in ipairs(state.projectiles) do
			if proj.part and proj.part.Parent then
				proj.part:Destroy()
			end
		end
		table.clear(state.projectiles)
		table.clear(state.spawnQueue)

		state.waveActive = false
		state.gameOver = false
		state.spawnTimer = 0
		state.activeMutations = {}
		state.mutationSummary = ""
		state.wave = targetNextWave - 1
		profile.bestWave = math.max(profile.bestWave, state.wave)
		LeaderboardService.OnPlayerScoreChanged(targetPlayer, profile.bestWave, profile.cash, false)

		local cashAdd = tonumber(bonusCash)
		if cashAdd and cashAdd > 0 then
			profile.cash += math.floor(cashAdd)
		end

		pushGameState(targetPlayer, "full")
	end)

	-- Hook de test Studio pour faire apparaître n'importe quel archétype de zombie (Étape 17)
	local existingTestArchetype = ServerScriptService:FindFirstChild("_TestSpawnArchetype")
	if existingTestArchetype then
		existingTestArchetype:Destroy()
	end
	local testArchBindable = Instance.new("BindableEvent")
	testArchBindable.Name = "_TestSpawnArchetype"
	testArchBindable.Parent = ServerScriptService
	testArchBindable.Event:Connect(
		function(player: Player?, typeId: string?, row: number?, forceCapsuleOnKill: boolean?)
			local targetPlayer = player or Players:GetPlayers()[1]
			if not targetPlayer then
				return
			end
			local plot = playerPlots[targetPlayer]
			local state = if plot then CombatEngine.GetPlotState(plot.id) else nil
			if not plot or not state then
				return
			end
			local zType = if type(typeId) == "string" and GameConfig.ZOMBIES[typeId] ~= nil
				then typeId
				else "ZombieBouclier"
			state.waveActive = true
			state.gameOver = false
			local zObj = CombatEngine.SpawnZombieForPlot(state, zType, row, nil, nil, false)
			if zObj and forceCapsuleOnKill == true then
				zObj.forceCapsuleOnKill = true
			end
		end
	)

	-- Hooks de test Studio Double Météo (Étape 19)
	local existingPlotW = ServerScriptService:FindFirstChild("_TestTriggerPlotWeather")
	if existingPlotW then
		existingPlotW:Destroy()
	end
	local testPlotWBindable = Instance.new("BindableEvent")
	testPlotWBindable.Name = "_TestTriggerPlotWeather"
	testPlotWBindable.Parent = ServerScriptService
	testPlotWBindable.Event:Connect(function(player: Player?, weatherId: string?, plotIdOverride: number?)
		local targetPlayer = player or Players:GetPlayers()[1]
		local plotObj = if targetPlayer then playerPlots[targetPlayer] else nil
		local overrideModel: Instance? = nil
		if type(plotIdOverride) == "number" then
			local gw = Workspace:FindFirstChild("GameWorld")
			local pf = if gw then gw:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
			if pf then
				overrideModel = pf:FindFirstChild("Plot_" .. tostring(plotIdOverride))
			end
		end

		if type(weatherId) == "string" and weatherId ~= "" then
			if overrideModel then
				WeatherEventService.ActivatePlotWeather(nil, weatherId, overrideModel)
			elseif plotObj then
				local state = CombatEngine.GetPlotState(plotObj.id)
				WeatherEventService.ActivatePlotWeather(state, weatherId)
				if targetPlayer then
					pushGameState(targetPlayer, "fast")
				end
			end
		else
			if overrideModel then
				WeatherEventService.ClearPlotWeather(nil, overrideModel)
			elseif plotObj then
				local state = CombatEngine.GetPlotState(plotObj.id)
				WeatherEventService.ClearPlotWeather(state)
				if targetPlayer then
					pushGameState(targetPlayer, "fast")
				end
			end
		end
	end)

	local existingGlobalW = ServerScriptService:FindFirstChild("_TestTriggerGlobalWeather")
	if existingGlobalW then
		existingGlobalW:Destroy()
	end
	local testGlobalWBindable = Instance.new("BindableEvent")
	testGlobalWBindable.Name = "_TestTriggerGlobalWeather"
	testGlobalWBindable.Parent = ServerScriptService
	testGlobalWBindable.Event:Connect(function(weatherId: string?, durationSeconds: number?)
		WeatherEventService.SetGlobalWeather(weatherId, durationSeconds)
	end)

	-- Hooks de test Studio Arène Steal a Seed (Étape 20 bis)
	local existingSpawnSteal = ServerScriptService:FindFirstChild("_TestSpawnStealCapsule")
	if existingSpawnSteal then
		existingSpawnSteal:Destroy()
	end
	local testSpawnStealBindable = Instance.new("BindableEvent")
	testSpawnStealBindable.Name = "_TestSpawnStealCapsule"
	testSpawnStealBindable.Parent = ServerScriptService
	testSpawnStealBindable.Event:Connect(function(categoryOverride: string?)
		StealSeedService.SpawnCapsule(categoryOverride)
	end)

	local existingClearSteal = ServerScriptService:FindFirstChild("_TestClearStealCapsule")
	if existingClearSteal then
		existingClearSteal:Destroy()
	end
	local testClearStealBindable = Instance.new("BindableEvent")
	testClearStealBindable.Name = "_TestClearStealCapsule"
	testClearStealBindable.Parent = ServerScriptService
	testClearStealBindable.Event:Connect(function()
		StealSeedService.ClearActiveEvent()
	end)

	local existingStealDebug = ServerScriptService:FindFirstChild("_TestStealDebug")
	if existingStealDebug then
		existingStealDebug:Destroy()
	end
	local testStealDebug = Instance.new("BindableFunction")
	testStealDebug.Name = "_TestStealDebug"
	testStealDebug.Parent = ServerScriptService
	testStealDebug.OnInvoke = function(cmd: string, arg1: any, arg2: any): any
		if cmd == "state" then
			return StealSeedService.GetDebugState()
		elseif cmd == "pickup" then
			local targetP = arg1 or Players:GetPlayers()[1]
			return StealSeedService.ForcePickupForTest(targetP)
		elseif cmd == "shove" then
			local targetP = arg1 or Players:GetPlayers()[1]
			return StealSeedService.SimulateShoveForTest(targetP, arg2 == true)
		elseif cmd == "deliver" then
			return StealSeedService.ForceDeliveryCheckForTest()
		elseif cmd == "profile" then
			local targetP = arg1 or Players:GetPlayers()[1]
			local prof = if targetP then ProfileStore.GetProfile(targetP) else nil
			if not prof then
				return nil
			end
			return {
				cash = prof.cash,
				customSeedsCount = #prof.customSeeds,
				pendingLootCount = #prof.pendingSeedLoot,
			}
		end
		return nil
	end

	-- Hooks de test Studio Rétention, Rebirth & Pièces d'Organes (Étape 26)
	local existingStep26Debug = ServerScriptService:FindFirstChild("_TestStep26Debug")
	if existingStep26Debug then
		existingStep26Debug:Destroy()
	end
	local testStep26Debug = Instance.new("BindableFunction")
	testStep26Debug.Name = "_TestStep26Debug"
	testStep26Debug.Parent = ServerScriptService
	testStep26Debug.OnInvoke = function(cmd: string, arg1: any, arg2: any): any
		local targetP = (if typeof(arg1) == "Instance" and arg1:IsA("Player") then arg1 else nil)
			or Players:GetPlayers()[1]
		if not targetP then
			return nil
		end
		local prof = ProfileStore.GetProfile(targetP)
		local plot = playerPlots[targetP]
		if not prof then
			return nil
		end

		if cmd == "simOffline" then
			local mins = math.max(2, math.floor(tonumber(arg2) or (if type(arg1) == "number" then arg1 else 120)))
			prof.lastOnlineTimestamp = os.time() - (mins * 60)
			local computed = ProfileStore.ComputeOfflineHarvestOnJoin(prof, os.time())
			pushGameState(targetP, "full")
			return {
				computed = computed,
				cash = prof.pendingOfflineCash or 0,
				organParts = prof.pendingOfflineOrganParts or 0,
				awaySeconds = prof.pendingOfflineSeconds or 0,
				armySummary = ProfileStore.BuildOfflineArmySummary(prof),
			}
		elseif cmd == "prepRebirth" then
			local req = GameConfig.GetRebirthRequirements(prof.rebirthCount or 0)
			local reqTier = math.max(1, math.floor(tonumber(req and req.reqParcelTier) or 5))
			local reqWave = math.max(1, math.floor(tonumber(req and req.reqBestWave) or 5))
			prof.unlockedParcelTier = math.max(prof.unlockedParcelTier or 1, reqTier)
			prof.bestWave = math.max(prof.bestWave or 0, reqWave)
			if plot then
				PlotManager.ApplyParcelTierVisuals(plot, prof.unlockedParcelTier)
			end
			updatePlayerPlotSign(targetP)
			pushGameState(targetP, "full")
			return {
				unlockedParcelTier = prof.unlockedParcelTier,
				bestWave = prof.bestWave,
			}
		elseif cmd == "grantOrgans" then
			local count = math.max(1, math.floor(tonumber(arg2) or (if type(arg1) == "number" then arg1 else 10)))
			prof.organParts = math.max(0, math.floor(tonumber(prof.organParts) or 0)) + count
			pushGameState(targetP, "full")
			return prof.organParts
		elseif cmd == "claimLogin" then
			local ok, msg = handleClaimDailyLogin(targetP)
			return { ok = ok, message = msg }
		elseif cmd == "claimOffline" then
			local ok, status = handleClaimOfflineHarvest(targetP)
			return { ok = ok, status = status }
		elseif cmd == "triggerRebirth" then
			local ok, status = handleTriggerRebirth(targetP)
			return { ok = ok, status = status }
		elseif cmd == "profile" then
			return {
				cash = prof.cash,
				organParts = prof.organParts or 0,
				rebirthCount = prof.rebirthCount or 0,
				maxCustomSeeds = ProfileStore.GetMaxCustomSeeds(prof),
				unlockedParcelTier = prof.unlockedParcelTier,
				bestWave = prof.bestWave,
				pendingOfflineCash = prof.pendingOfflineCash or 0,
				pendingOfflineOrganParts = prof.pendingOfflineOrganParts or 0,
				pendingOfflineSeconds = prof.pendingOfflineSeconds or 0,
				loginStreak = prof.loginStreak,
				customSeedsCount = #prof.customSeeds,
			}
		end
		return nil
	end
end

-- Rotation automatique du stock de la boutique toutes les 180 secondes
task.spawn(function()
	while true do
		task.wait(1)
		if os.time() >= shopNextRestockTime then
			rotateShopStock()
		end
	end
end)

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
	WeedFarmService.Init(weedZone, onWeedPulled)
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

-- Hook Studio-only (Étape 31) pour exécuter le stress-test 20 parcelles et lire la télémétrie en Playtest
if RunService:IsStudio() then
	local existingBench = ServerScriptService:FindFirstChild("_Step31ServerBench")
	if existingBench then
		existingBench:Destroy()
	end
	local benchFn = Instance.new("BindableFunction")
	benchFn.Name = "_Step31ServerBench"
	benchFn.Parent = ServerScriptService
	benchFn.OnInvoke = function(cmd: string, arg1: any): any
		if cmd == "stress20" then
			return CombatEngine.Run20PlotStressBenchmark(tonumber(arg1) or 4.0)
		elseif cmd == "telemetry" then
			return PlaytestTelemetryService.GetAllReports()
		end
		return nil
	end
end
