--!strict
--[[
================================================================================
  CombatEngine.luau
  Moteur de combat, gestion de la grille de parcelle et simulation Heartbeat.

  Ce module centralise toute la logique de jeu en temps réel sur les parcelles :
  - Gestion du cycle de vie des états d'exécution de parcelle (`PlotRuntimeState`)
  - Plantation, déracinage, récolte manuelle/automatique et outils de jardinage
    (Arrosoir, Engrais) avec attributs `Local*` et interface d'état en jeu
  - Inspection locale des plantes et amélioration génétique sur le terrain
  - Lancement des vagues avec analyse défensive & mutations adaptatives
  - Simulation Heartbeat des plantes, projectiles (perforation, zone, éléments),
    zombies (morsures, épines, saut, brûlure, gel), orbes de BrainCash et fin de vague
================================================================================
]]

local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local PlantAssembler: any = nil
do
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local mod = if sharedFolder then sharedFolder:FindFirstChild("PlantAssembler") else nil
	if mod and mod:IsA("ModuleScript") then
		PlantAssembler = (require :: any)(mod)
	end
end

local PlantAbilities: any = nil
local ZombieAbilities: any = nil
do
	local parentFolder = script.Parent
	local paMod = if parentFolder then parentFolder:FindFirstChild("PlantAbilities") else nil
	if paMod and paMod:IsA("ModuleScript") then
		PlantAbilities = (require :: any)(paMod)
	end
	local zaMod = if parentFolder then parentFolder:FindFirstChild("ZombieAbilities") else nil
	if zaMod and zaMod:IsA("ModuleScript") then
		ZombieAbilities = (require :: any)(zaMod)
	end
end

-- ============================================================================
-- Types d'exécution et contrat de contexte (`CombatContext`)
-- ============================================================================

export type PlantRuntime = {
	id: string,
	plantId: string,
	seedKey: string?,
	secondaryId: string?,
	customName: string?,
	displayName: string,
	dna: { [string]: any },
	rarity: string,
	category: string,
	organs: { [string]: string },
	localUpgrades: number,
	row: number,
	col: number,
	localX: number,
	localZ: number,
	worldPos: Vector3,
	cost: number,
	hp: number,
	maxHp: number,
	role: string,
	isTank: boolean,
	canShoot: boolean,
	element: string,
	trait: string,
	damage: number,
	attackInterval: number,
	projectileSpeed: number,
	shotsPerVolley: number,
	volleyDelay: number,
	projectileColor: Color3,
	pierceCount: number,
	thornsDamage: number,
	magnetRange: number,
	killBonus: number,
	splashRadius: number,
	slowFactor: number?,
	slowDuration: number?,
	harvestValue: number,
	harvestInterval: number,
	harvestTimer: number,
	harvestReady: boolean,
	harvestGraceTimer: number,
	fireTimer: number,
	wateredUntil: number,
	waterCooldownUntil: number,
	waterBoostAppliedThisCycle: boolean,
	isWateredVisual: boolean,
	fertilizerCharges: number,
	stunTimer: number,
	statusUiTimer: number,
	lastProgressAttr: number,
	lastStatusText: string?,
	lastBarRatio: number?,
	lastBarColor: Color3?,
	lastTextColor: Color3?,
	lastHpRatio: number?,
	lastHpColor: Color3?,
	statusGui: BillboardGui?,
	statusBarFill: Frame?,
	statusLabel: TextLabel?,
	statusHpBarBg: Frame?,
	statusHpBarFill: Frame?,
	stats: { [string]: any },
	cfg: { [string]: any },
	model: Model,
	harvestPrompt: ProximityPrompt?,
	synergies: { any }?,
	synergyIds: { string }?,
	synergyModifiers: { [string]: any }?,
	juiceBoostUntil: number?,
	isJuiceBoostAttr: boolean?,
	synVfxCooldownUntil: number?,
	bioHealTimer: number?,
	aloeHealTimer: number?,
	antiHealUntil: number?,
	bunkerShieldHp: number?,
	omegaBuffUntil: number?,
	omegaBuffBonus: number?,
	knockbackTimer: number?,
	bunkerShieldTimer: number?,
	magnetStripTimer: number?,
	hasSlipPuddle: boolean?,
	slipLocalX: number?,
	slipTimer: number?,
	slipCheckAfter: number?,
	popcornShotCount: number?,
	nextShotPopcornStun: boolean?,
	cachedFireProfile: { [string]: any }?,
	cachedMuzzleOffsets: { [string]: Vector3 }?,
	cachedMuzzleGrowVerified: boolean?,
}

export type ZombieRuntime = {
	id: string,
	typeId: string,
	row: number,
	localX: number,
	localZ: number,
	yOffset: number,
	speed: number,
	hp: number,
	maxHp: number,
	biteDamage: number,
	attackInterval: number,
	attackTimer: number,
	reward: number,
	tankMultiplier: number,
	regenRate: number,
	fireResist: number,
	brainrotResist: number,
	immuneBurn: boolean,
	immuneSlow: boolean,
	armorMultiplier: number,
	canJumpTank: boolean,
	hasJumped: boolean,
	shieldHp: number,
	maxShieldHp: number,
	summonThreshold: number,
	summonCount: number,
	summonType: string?,
	hasSummoned: boolean,
	isTreasure: boolean,
	glitchInterval: number,
	glitchTimer: number,
	glitchJump: number,
	isMini: boolean,
	forceCapsuleOnKill: boolean?,
	bossShockwaveTimer: number,
	burnTimer: number,
	burnDps: number,
	burnAccum: number,
	slowTimer: number,
	slowFactor: number,
	isBurningAttr: boolean?,
	isFrozenAttr: boolean?,
	healAmount: number?,
	healRadius: number?,
	healInterval: number?,
	healTimer: number?,
	antiHealUntil: number?,
	mutations: { string },
	model: Model,
	cfg: { [string]: any }?,
	weakElement: string?,
	canPoleVault: boolean?,
	hasVaulted: boolean?,
	isVaulting: boolean?,
	vaultTimer: number?,
	isLobPaused: boolean?,
	stunTimer: number?,
	stunImmuneUntil: number?,
	gelAmplifyUntil: number?,
	potArmorActive: boolean?,
	mirrorActive: boolean?,
	mirrorReflectsLeft: number?,
	smokeDodgeChance: number?,
	smokeDodgeCooldown: number?,
	smokeDodgeUntil: number?,
	drumBuffUntil: number?,
	drumBuffMult: number?,
	isRamming: boolean?,
	ramSpeedMult: number?,
	ramTimer: number?,
	canSplit: boolean?,
	hasSplit: boolean?,
	isMiniBoss: boolean?,
	isBoss: boolean?,
	isSlamCharging: boolean?,
	isHiveDrone: boolean?,
	glitchDisruptedUntil: number?,
	lastRenderX: number?,
	lastRenderY: number?,
	lastRenderZ: number?,
	canBulkMove: boolean?,
	primaryPartRef: BasePart?,
	primaryRelCF: CFrame?,
}

export type ProjectileRuntime = {
	row: number,
	localX: number,
	localZ: number,
	speed: number,
	damage: number,
	element: string,
	trait: string,
	pierceLeft: number,
	splashRadius: number,
	killBonus: number,
	color: Color3,
	hitSet: { [ZombieRuntime]: boolean },
	part: BasePart,
	isArc: boolean?,
	arcElapsed: number?,
	arcDuration: number?,
	arcHeight: number?,
	startLocalX: number?,
	startLocalY: number?,
	targetLocalX: number?,
	kind: string?,
	species: string?,
	slowFactor: number?,
	slowDuration: number?,
	synergyModifiers: { [string]: any }?,
	priorityTarget: ZombieRuntime?,
	isPopcornStun: boolean?,
	stunDuration: number?,
	stunImmunitySec: number?,
	gelZoneAmplify: number?,
	antiHealDuration: number?,
}

export type CashOrbRuntime = {
	localX: number,
	localZ: number,
	value: number,
	lifeTimer: number,
	part: BasePart,
	isGolden: boolean?,
	isSoftHarvest: boolean?,
	attracting: boolean?,
	attractTimer: number?,
}

export type SpawnQueueItem = {
	typeId: string,
	delayAfterPrev: number,
}

export type DefeatInfo = {
	wave: number,
	killerId: string,
	killerName: string,
	mutations: { string },
	counterTip: string,
	counterSpec: {
		speciesId: string,
		organSlot: string,
		element: string?,
		reasonText: string,
	}?,
	lostPlantValue: number,
	survivingPlants: number,
	refundCash: number,
	retryFloorCash: number,
}

export type PlotRuntimeState = {
	plotId: number,
	plot: { [string]: any },
	owner: Player,
	plants: { { PlantRuntime? } },
	rowPlantCount: { number },
	rowZombieCount: { number },
	zombies: { ZombieRuntime },
	projectiles: { ProjectileRuntime },
	orbs: { CashOrbRuntime },
	houseHp: number,
	maxHouseHp: number,
	wave: number,
	waveActive: boolean,
	gameOver: boolean,
	clearBonus: number,
	hpMultiplier: number,
	spawnQueue: { SpawnQueueItem },
	spawnTimer: number,
	activeMutations: { string },
	mutationSummary: string,
	defenseHistory: { any },
	ambientOrbTimer: number,
	autoWaveCountdown: number,
	bossBarSyncTimer: number,
	lostPlantValueThisWave: number,
	lastDefeatInfo: DefeatInfo?,
	activeWeatherId: string?,
	pendingWeatherId: string?,
	isBenchmarkPlot: boolean?,
	lastWaveActiveAttr: boolean?,
	freeMovesUsedThisInterwave: number,
	seedCooldownUntil: { [string]: number },
	juiceGauge: number,
	juiceDmgAccum: number,
	lastJuiceGaugeSyncClock: number,
	lastSyncedJuiceGauge: number,
	ronceRageUntil: number?,
}

export type CombatContext = {
	GameConfig: any,
	GeneticsSystem: any,
	AssetRegistry: any,
	PlotManager: any,
	ZombieMutationEngine: any,
	ProfileStore: any,
	QuestService: any,
	GeneticsService: any,
	LootCapsuleService: any,
	BossService: any,
	LeaderboardService: any,
	WeatherEventService: any,
	Remotes: {
		PlantSeed: RemoteEvent,
		UprootPlant: RemoteEvent,
		HarvestPlot: RemoteEvent,
		UseGardenTool: RemoteEvent,
		InspectPlant: RemoteEvent,
		UpgradePlacedPlant: RemoteEvent,
		StartWave: RemoteEvent,
		RestartPlot: RemoteEvent,
		TriggerJuiceBoost: RemoteEvent?,
		ClaimBossChest: RemoteEvent,
		ToggleAutoWave: RemoteEvent,
		VisualFX: RemoteEvent,
	},
	CheckRateLimit: (player: Player, action: string) -> boolean,
	IsFiniteInt: (value: any) -> boolean,
	IsPlayerNearPlot: (player: Player, plot: { [string]: any }) -> boolean,
	GetPlayerPlot: (player: Player) -> { [string]: any }?,
	PushGameState: (player: Player, mode: ("full" | "fast")?) -> (),
	UpdatePlayerPlotSign: (player: Player) -> (),
	OnTutorialEvent: ((player: Player, eventKind: string, payload: { [string]: any }?) -> ())?,
	OnPlotArmyChanged: ((player: Player, armyList: { any }) -> ())?,
}

-- ============================================================================
-- Constantes et état interne du module
-- ============================================================================

local CombatEngine = {}

local ORB_COLLECT_RADIUS = 8
local ORB_MAGNET_RADIUS = 26
local SOFT_HARVEST_GRACE_SEC = 1.5
local MAX_PLOT_ORBS = 24
local PLANT_GROW_DURATION_SEC = 0.80
local PLANT_COOLDOWN_SEC = 0.80
local MAX_FREE_MOVES_PER_INTERWAVE = 1
local INSPECT_UPGRADE_SLOTS: { string } = { "Degats", "Cadence", "Vitalite", "Rendement" }
local ANIM_PROXIMITY_STUDS = 95
local ANIM_BATCH_WINDOW = 0.06
local MAX_VFX_BATCH_PER_PLOT = 24
local plantAnimQueue: { [number]: { originPos: Vector3, events: { { m: Model, a: string, c: number } } } } = {}
local lastAnimFlushClock = 0
local plantAnimRemote: BaseRemoteEvent? = nil
type CombatVFXEventItem = {
	k: string,
	p: Vector3,
	c: Color3?,
	b: boolean?,
	e: string?,
	sp: string?,
	r: number?,
	z: (string | number)?,
	d: number?,
	t: string?,
	ab: string?,
	x: number?,
	y: number?,
	tx: number?,
	ty: number?,
	tz: number?,
	zModel: Model?,
	species: string?,
	elem: string?,
	pModel: Model?,
	syn: string?,
}

type CombatVFXExtra = {
	e: string?,
	sp: string?,
	r: number?,
	z: string?,
	d: number?,
	t: string?,
	ab: string?,
	x: number?,
	y: number?,
	zNum: number?,
	tx: number?,
	ty: number?,
	tz: number?,
	zModel: Model?,
	species: string?,
	elem: string?,
	pModel: Model?,
	syn: string?,
}

type WorldCombatVFXEntry = {
	originPos: Vector3,
	radiusLimit: number,
	excludePlayer: Player?,
	event: CombatVFXEventItem,
}

local combatVFXQueue: { [number]: { originPos: Vector3, events: { CombatVFXEventItem } } } = {}
local worldCombatVFXQueue: { WorldCombatVFXEntry } = {}
local lastCombatVFXFlushClock = 0
local combatVFXRemote: BaseRemoteEvent? = nil
local lastHeartbeatTickMs = 0
local heartbeatSampleSink: { number }? = nil

local ELEMENT_COLORS: { [string]: Color3 } = {
	Feu = Color3.fromRGB(255, 105, 40),
	Gel = Color3.fromRGB(115, 225, 255),
	Acide = Color3.fromRGB(165, 255, 55),
	Brainrot = Color3.fromRGB(210, 75, 255),
	Neutre = Color3.fromRGB(90, 255, 80),
}

-- État temps réel des 20 parcelles indexé par `plotId`
local plotStates: { [number]: PlotRuntimeState } = {}
local abilityHelpers: { [string]: any } = {}

-- Contexte injecté lors de `CombatEngine.Init(ctx)`
local ctx: CombatContext = (nil :: any) :: CombatContext
local plotSpawnX = 44
local plotBreachX = -38
local remoteConnections: { RBXScriptConnection } = {}

-- ============================================================================
-- Utilitaires de grille, géométrie et parents de dossier
-- ============================================================================

local function getGridRows(): number
	local GameConfig = ctx.GameConfig
	return tonumber(GameConfig.GRID and GameConfig.GRID.ROWS) or 5
end

local function getGridCols(): number
	local GameConfig = ctx.GameConfig
	return tonumber(GameConfig.GRID and GameConfig.GRID.COLS) or 9
end

local function getPlotTileInstance(plot: { [string]: any }, row: number, col: number): BasePart?
	if type(ctx.PlotManager.GetTile) == "function" then
		local t = ctx.PlotManager.GetTile(plot, row, col)
		if typeof(t) == "Instance" and t:IsA("BasePart") then
			return t
		end
	end
	return nil
end

local function getRowLocalZ(plot: { [string]: any }, row: number): number
	local tileCFrame = ctx.GameConfig.GRID.GetTileWorldCFrame(plot.originCFrame, row, 1)
	local localPos = plot.originCFrame:ToObjectSpace(tileCFrame).Position
	return localPos.Z
end

local function getOrbsParent(plot: { [string]: any }): Instance
	return plot.orbsFolder or plot.model or Workspace
end

local function getProjectilesParent(plot: { [string]: any }): Instance
	return plot.projectilesFolder or plot.model or Workspace
end

local function getPlantsParent(plot: { [string]: any }): Instance
	return plot.plantsFolder or plot.model or Workspace
end

-- Réplique l'état `WaveActive` sur le modèle `Plot_X` pour piloter les étincelles du cimetière côté client
local function setPlotWaveActiveAttr(state: PlotRuntimeState, isActive: boolean)
	if state.lastWaveActiveAttr == isActive then
		return
	end
	state.lastWaveActiveAttr = isActive
	local model = state.plot and state.plot.model
	if typeof(model) == "Instance" then
		model:SetAttribute("WaveActive", isActive)
	end
end

-- Triple protection réseau (Étape 27) : UnreliableRemoteEvent + filtrage <= 95 st + micro-batch 0.06 s
local function queuePlantAnimAction(
	state: PlotRuntimeState,
	plant: PlantRuntime,
	actionKind: string,
	burstCount: number?
)
	if not plant.model or not plant.model.Parent then
		return
	end
	local q = plantAnimQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		plantAnimQueue[state.plotId] = q
	end
	table.insert(q.events, {
		m = plant.model,
		a = actionKind,
		c = math.max(1, math.floor(burstCount or 1)),
	})
end

-- Envoie une action d'animation squelettique zombie via la même file UnreliableRemoteEvent (<= 95 st, batch 0.06 s)
local function queueZombieAnimAction(state: PlotRuntimeState, zombieModel: Model?, actionKind: string)
	if not zombieModel or not zombieModel.Parent then
		return
	end
	local q = plantAnimQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		plantAnimQueue[state.plotId] = q
	end
	table.insert(q.events, {
		m = zombieModel,
		a = actionKind,
		c = 1,
	})
end

local function flushPlantAnimBatches(nowClock: number)
	if (nowClock - lastAnimFlushClock) < ANIM_BATCH_WINDOW then
		return
	end
	lastAnimFlushClock = nowClock
	if not plantAnimRemote then
		local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
		local found = if remotesFolder then remotesFolder:FindFirstChild("PlantAnimAction") else nil
		if found and found:IsA("BaseRemoteEvent") then
			plantAnimRemote = found
		end
	end
	if not plantAnimRemote or not next(plantAnimQueue) then
		table.clear(plantAnimQueue)
		return
	end

	local allPlayers = Players:GetPlayers()
	for _, entry in pairs(plantAnimQueue) do
		if #entry.events > 0 then
			for _, p in ipairs(allPlayers) do
				local char = p.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				if hrp and hrp:IsA("BasePart") then
					local dist = (hrp.Position - entry.originPos).Magnitude
					if dist <= ANIM_PROXIMITY_STUDS then
						plantAnimRemote:FireClient(p, entry.events)
					end
				end
			end
		end
	end
	table.clear(plantAnimQueue)
end

-- Triple protection réseau (Étape 31/32) : impacts combat via UnreliableRemoteEvent + proximité <= 95 st + micro-batch 0.06 s
local function queueCombatVFX(
	state: PlotRuntimeState,
	kind: string,
	worldPos: Vector3,
	color: Color3?,
	broken: boolean?,
	extra: CombatVFXExtra?
)
	local q = combatVFXQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		combatVFXQueue[state.plotId] = q
	end
	local eventItem: CombatVFXEventItem = {
		k = kind,
		p = worldPos,
		c = color,
		b = broken,
		e = if extra then extra.e else nil,
		sp = if extra then extra.sp else nil,
		r = if extra then extra.r else nil,
		z = if extra and extra.zNum ~= nil then extra.zNum elseif extra then extra.z else nil,
		d = if extra and type(extra.d) == "number" then math.round(extra.d) else nil,
		t = if extra then extra.t else nil,
		ab = if extra then extra.ab else nil,
		x = if extra then extra.x else nil,
		y = if extra then extra.y else nil,
		tx = if extra then extra.tx else nil,
		ty = if extra then extra.ty else nil,
		tz = if extra then extra.tz else nil,
		zModel = if extra then extra.zModel else nil,
		species = if extra then extra.species else nil,
		elem = if extra then extra.elem else nil,
		pModel = if extra then extra.pModel else nil,
		syn = if extra then extra.syn else nil,
	}
	if #q.events >= MAX_VFX_BATCH_PER_PLOT then
		if
			kind == "D"
			or kind == "X"
			or kind == "Crit"
			or kind == "ZAB"
			or kind == "JB"
			or kind == "SYN"
			or (kind == "S" and broken == true)
		then
			for idx = 1, #q.events do
				if q.events[idx].k == "H" then
					q.events[idx] = eventItem
					return
				end
			end
		end
		return
	end
	table.insert(q.events, eventItem)
end

local function flushCombatVFXBatches(nowClock: number)
	if (nowClock - lastCombatVFXFlushClock) < ANIM_BATCH_WINDOW then
		return
	end
	lastCombatVFXFlushClock = nowClock
	if not combatVFXRemote then
		local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
		local found = if remotesFolder then remotesFolder:FindFirstChild("CombatVFXBatch") else nil
		if found and found:IsA("BaseRemoteEvent") then
			combatVFXRemote = found
		end
	end
	if not combatVFXRemote or (not next(combatVFXQueue) and #worldCombatVFXQueue == 0) then
		table.clear(combatVFXQueue)
		table.clear(worldCombatVFXQueue)
		return
	end

	local allPlayers = Players:GetPlayers()
	for _, entry in pairs(combatVFXQueue) do
		if #entry.events > 0 then
			for _, p in ipairs(allPlayers) do
				local char = p.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				if hrp and hrp:IsA("BasePart") then
					if (hrp.Position - entry.originPos).Magnitude <= ANIM_PROXIMITY_STUDS then
						combatVFXRemote:FireClient(p, entry.events)
					end
				end
			end
		end
	end
	table.clear(combatVFXQueue)

	if #worldCombatVFXQueue > 0 then
		local perPlayerWorldBatch: { [Player]: { CombatVFXEventItem } } = {}
		for _, entry in ipairs(worldCombatVFXQueue) do
			for _, p in ipairs(allPlayers) do
				if p ~= entry.excludePlayer then
					local char = p.Character
					local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
					if hrp and hrp:IsA("BasePart") then
						if (hrp.Position - entry.originPos).Magnitude <= entry.radiusLimit then
							local list = perPlayerWorldBatch[p]
							if not list then
								list = {}
								perPlayerWorldBatch[p] = list
							end
							if #list < MAX_VFX_BATCH_PER_PLOT then
								table.insert(list, entry.event)
							end
						end
					end
				end
			end
		end
		for p, events in pairs(perPlayerWorldBatch) do
			if #events > 0 then
				combatVFXRemote:FireClient(p, events)
			end
		end
		table.clear(worldCombatVFXQueue)
	end
end

-- Enfile un événement CombatVFXBatch mondial (ex. cri d'herbe en WeedZone) avec rayon personnalisé et exclusion
function CombatEngine.QueueWorldCombatEvent(
	worldPos: Vector3,
	kind: string,
	sp: string?,
	z: string?,
	radiusLimit: number?,
	excludePlayer: Player?
)
	table.insert(worldCombatVFXQueue, {
		originPos = worldPos,
		radiusLimit = math.max(1, tonumber(radiusLimit) or ANIM_PROXIMITY_STUDS),
		excludePlayer = excludePlayer,
		event = {
			k = kind,
			p = worldPos,
			sp = sp,
			z = z,
		},
	})
end

local function getZombiesParent(plot: { [string]: any }): Instance
	return plot.zombiesFolder or plot.model or Workspace
end

local function getAttachPart(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		if instance.PrimaryPart then
			return instance.PrimaryPart
		end
		return instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function getToolConfig(toolId: string): { [string]: any }?
	local toolsCfg = (ctx.GameConfig :: any).GARDEN_TOOLS
	if type(toolsCfg) == "table" and type(toolsCfg[toolId]) == "table" then
		return toolsCfg[toolId]
	end
	return nil
end

-- ============================================================================
-- Visualisation des plantes, animations, GUI flottant et outils de jardinage
-- ============================================================================

-- Animation de pousse visuelle (~0.80 s, Phase 1 Mini-polish Boucle A)
-- S'interrompt proprement si la plante est détruite ou déplacée en cours de pousse (MoveSeq).
local function animatePlantGrow(plantModel: Model, targetCFrame: CFrame)
	local growSeq = tonumber(plantModel:GetAttribute("MoveSeq")) or 0
	plantModel:PivotTo(targetCFrame)
	plantModel:ScaleTo(0.35)

	local scaleValue = Instance.new("NumberValue")
	scaleValue.Value = 0.35

	local conn: RBXScriptConnection? = nil
	conn = scaleValue.Changed:Connect(function(newScale: number)
		if
			not plantModel.Parent
			or (tonumber(plantModel:GetAttribute("MoveSeq")) or 0) ~= growSeq
			or plantModel:GetAttribute("GrowDone") == true
		then
			if conn then
				conn:Disconnect()
			end
			scaleValue:Destroy()
			return
		end
		plantModel:ScaleTo(math.max(0.05, newScale))
		plantModel:PivotTo(targetCFrame)
	end)

	local tween = TweenService:Create(
		scaleValue,
		TweenInfo.new(PLANT_GROW_DURATION_SEC, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Value = 1.0 }
	)
	tween.Completed:Connect(function()
		if conn then
			conn:Disconnect()
		end
		if
			plantModel.Parent
			and (tonumber(plantModel:GetAttribute("MoveSeq")) or 0) == growSeq
			and plantModel:GetAttribute("GrowDone") ~= true
		then
			plantModel:ScaleTo(1.0)
			plantModel:PivotTo(targetCFrame)
			plantModel:SetAttribute("GrowDone", true)
		end
		scaleValue:Destroy()
	end)
	tween:Play()
end

local function attachPlantStatusGui(plantModel: Model): (BillboardGui?, Frame?, TextLabel?, Frame?, Frame?)
	local attachPart = getAttachPart(plantModel)
	if not attachPart then
		return nil, nil, nil, nil, nil
	end

	local existing = attachPart:FindFirstChild("PlantStatusGui")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "PlantStatusGui"
	gui.StudsOffset = Vector3.new(0, 4.4, 0)
	gui.Size = UDim2.fromOffset(112, 42)
	gui.MaxDistance = 65
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Parent = attachPart

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
	container.BackgroundTransparency = 0.22
	container.BorderSizePixel = 0
	container.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 90, 120)
	stroke.Thickness = 1
	stroke.Transparency = 0.35
	stroke.Parent = container

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.BackgroundTransparency = 1
	statusLabel.Position = UDim2.fromOffset(3, 2)
	statusLabel.Size = UDim2.new(1, -6, 0, 15)
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.TextSize = 11
	statusLabel.TextColor3 = Color3.new(1, 1, 1)
	statusLabel.Text = "⏱️ --"
	statusLabel.Parent = container

	local barBg = Instance.new("Frame")
	barBg.Name = "BarBg"
	barBg.Position = UDim2.fromOffset(5, 20)
	barBg.Size = UDim2.new(1, -10, 0, 6)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 46, 62)
	barBg.BorderSizePixel = 0
	barBg.Parent = container

	local barBgCorner = Instance.new("UICorner")
	barBgCorner.CornerRadius = UDim.new(0, 4)
	barBgCorner.Parent = barBg

	local barFill = Instance.new("Frame")
	barFill.Name = "BarFill"
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(95, 225, 120)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg

	local barFillCorner = Instance.new("UICorner")
	barFillCorner.CornerRadius = UDim.new(0, 4)
	barFillCorner.Parent = barFill

	-- Mini-barre de PV des plantes (masquée tant que PV >= maxHp, visible dès que la plante subit des dégâts)
	local hpBarBg = Instance.new("Frame")
	hpBarBg.Name = "HpBarBg"
	hpBarBg.Position = UDim2.fromOffset(5, 29)
	hpBarBg.Size = UDim2.new(1, -10, 0, 5)
	hpBarBg.BackgroundColor3 = Color3.fromRGB(22, 30, 40)
	hpBarBg.BorderSizePixel = 0
	hpBarBg.Visible = false
	hpBarBg.Parent = container

	local hpBarBgCorner = Instance.new("UICorner")
	hpBarBgCorner.CornerRadius = UDim.new(0, 3)
	hpBarBgCorner.Parent = hpBarBg

	local hpBarStroke = Instance.new("UIStroke")
	hpBarStroke.Color = Color3.fromRGB(52, 68, 88)
	hpBarStroke.Thickness = 1
	hpBarStroke.Transparency = 0.2
	hpBarStroke.Parent = hpBarBg

	local hpBarFill = Instance.new("Frame")
	hpBarFill.Name = "HpBarFill"
	hpBarFill.Size = UDim2.fromScale(1, 1)
	hpBarFill.BackgroundColor3 = Color3.fromRGB(73, 198, 82)
	hpBarFill.BorderSizePixel = 0
	hpBarFill.Parent = hpBarBg

	local hpBarFillCorner = Instance.new("UICorner")
	hpBarFillCorner.CornerRadius = UDim.new(0, 3)
	hpBarFillCorner.Parent = hpBarFill

	return gui, barFill, statusLabel, hpBarBg, hpBarFill
end

-- Met à jour immédiatement la mini-barre de PV et l'attribut `PlantHpRatio` sur le modèle
-- Helpers Coup de Jus / Survoltage (jauge parcelle 0..100 + réplication bridée)
local function getJuiceConfig(): { [string]: number }
	local cfg = if ctx
			and ctx.GameConfig
			and type(ctx.GameConfig.JUICE_BOOST_CONFIG) == "table"
		then ctx.GameConfig.JUICE_BOOST_CONFIG
		else nil
	return {
		durationSec = if cfg and tonumber(cfg.durationSec) then tonumber(cfg.durationSec) :: number else 4.0,
		gaugeMax = if cfg and tonumber(cfg.gaugeMax) then tonumber(cfg.gaugeMax) :: number else 100,
		gainPerKill = if cfg and tonumber(cfg.gainPerKill) then tonumber(cfg.gainPerKill) :: number else 5,
		damagePerGaugePoint = if cfg and tonumber(cfg.damagePerGaugePoint)
			then tonumber(cfg.damagePerGaugePoint) :: number
			else 40,
		gainPerWaveClear = if cfg and tonumber(cfg.gainPerWaveClear)
			then tonumber(cfg.gainPerWaveClear) :: number
			else 25,
		syncIntervalSec = if cfg and tonumber(cfg.syncIntervalSec)
			then tonumber(cfg.syncIntervalSec) :: number
			else 0.5,
		syncDeltaThreshold = if cfg and tonumber(cfg.syncDeltaThreshold)
			then tonumber(cfg.syncDeltaThreshold) :: number
			else 5,
	}
end

local function addJuiceGauge(state: PlotRuntimeState, delta: number, forceSync: boolean?)
	if not state or state.isBenchmarkPlot or delta <= 0 then
		return
	end
	local jc = getJuiceConfig()
	local maxGauge = jc.gaugeMax
	local prev = math.clamp(state.juiceGauge or 0, 0, maxGauge)
	local nextVal = math.clamp(prev + delta, 0, maxGauge)
	if nextVal == prev and not forceSync then
		return
	end
	state.juiceGauge = nextVal

	if not state.owner or not state.owner.Parent or not ctx or type(ctx.PushGameState) ~= "function" then
		return
	end
	local now = os.clock()
	local lastVal = state.lastSyncedJuiceGauge or 0
	local lastClock = state.lastJuiceGaugeSyncClock or 0
	if
		forceSync == true
		or nextVal >= maxGauge
		or math.abs(nextVal - lastVal) >= jc.syncDeltaThreshold
		or (now - lastClock) >= jc.syncIntervalSec
	then
		state.lastSyncedJuiceGauge = nextVal
		state.lastJuiceGaugeSyncClock = now
		ctx.PushGameState(state.owner, "fast")
	end
end

local function addJuiceDamage(state: PlotRuntimeState, damageDealt: number)
	if not state or state.isBenchmarkPlot or damageDealt <= 0 then
		return
	end
	local jc = getJuiceConfig()
	local perPt = math.max(1, jc.damagePerGaugePoint)
	state.juiceDmgAccum = (state.juiceDmgAccum or 0) + damageDealt
	if state.juiceDmgAccum >= perPt then
		local pts = math.floor(state.juiceDmgAccum / perPt)
		state.juiceDmgAccum -= pts * perPt
		addJuiceGauge(state, pts, false)
	end
end

local function resetAllPlantsJuiceBoost(state: PlotRuntimeState)
	if not state or not state.plants then
		return
	end
	local rows = getGridRows()
	local cols = getGridCols()
	for r = 1, rows do
		local rowT = state.plants[r]
		if rowT then
			for c = 1, cols do
				local plant = rowT[c]
				if plant then
					plant.juiceBoostUntil = 0
					plant.isJuiceBoostAttr = false
					if plant.model and plant.model.Parent then
						plant.model:SetAttribute("IsJuiceBoosted", false)
					end
				end
			end
		end
	end
end

-- Réplication VFX Brûlure/Gel et autres utilitaires HP plantes
local function updatePlantHpVisuals(plant: PlantRuntime)
	local maxHp = math.max(1, plant.maxHp)
	local ratio = math.clamp(plant.hp / maxHp, 0, 1)
	local roundedRatio = math.floor(ratio * 100 + 0.5) / 100
	if plant.model and plant.model.Parent and plant.lastHpRatio ~= roundedRatio then
		plant.model:SetAttribute("PlantHpRatio", roundedRatio)
	end
	plant.lastHpRatio = roundedRatio

	local hpBg = plant.statusHpBarBg
	local hpFill = plant.statusHpBarFill
	if not hpBg or not hpBg.Parent or not hpFill or not hpFill.Parent then
		return
	end

	local isDamaged = plant.hp < maxHp and plant.hp > 0
	hpBg.Visible = isDamaged
	if isDamaged then
		hpFill.Size = UDim2.fromScale(ratio, 1)
		local nextColor: Color3
		if ratio > 0.60 then
			nextColor = Color3.fromRGB(73, 198, 82)
		elseif ratio >= 0.25 then
			nextColor = Color3.fromRGB(255, 216, 89)
		else
			nextColor = Color3.fromRGB(230, 72, 78)
		end
		if plant.lastHpColor ~= nextColor then
			plant.lastHpColor = nextColor
			hpFill.BackgroundColor3 = nextColor
		end
	end
end

local function updatePlantStatusGui(plant: PlantRuntime, now: number)
	updatePlantHpVisuals(plant)
	if not plant.statusGui or not plant.statusGui.Parent then
		return
	end
	local interval = math.max(0.1, plant.harvestInterval)
	local progress = if plant.harvestReady then 1 else math.clamp(plant.harvestTimer / interval, 0, 1)
	local quantizedRatio = math.floor(progress * 20 + 0.5) / 20
	local isWatered = now < plant.wateredUntil
	local hasFert = plant.fertilizerCharges > 0

	if plant.statusBarFill then
		if plant.lastBarRatio ~= quantizedRatio then
			plant.lastBarRatio = quantizedRatio
			plant.statusBarFill.Size = UDim2.fromScale(quantizedRatio, 1)
		end
		local nextBarColor: Color3
		if plant.harvestReady then
			nextBarColor = Color3.fromRGB(255, 215, 65)
		elseif isWatered then
			nextBarColor = Color3.fromRGB(75, 195, 255)
		elseif hasFert then
			nextBarColor = Color3.fromRGB(255, 190, 55)
		else
			nextBarColor = Color3.fromRGB(95, 225, 120)
		end
		if plant.lastBarColor ~= nextBarColor then
			plant.lastBarColor = nextBarColor
			plant.statusBarFill.BackgroundColor3 = nextBarColor
		end
	end

	if plant.statusLabel then
		local nextText: string
		local nextTextColor: Color3
		if plant.harvestReady then
			nextText = if hasFert then string.format("✨ PRÊTE! (x%d)", plant.fertilizerCharges) else "✨ PRÊTE !"
			nextTextColor = Color3.fromRGB(255, 225, 90)
		else
			local remainingSec = math.max(0, math.ceil(interval - plant.harvestTimer))
			if isWatered and hasFert then
				nextText = string.format("🚿✨%d • %ds", plant.fertilizerCharges, remainingSec)
				nextTextColor = Color3.fromRGB(130, 230, 255)
			elseif isWatered then
				nextText = string.format("🚿 Arrosée • %ds", remainingSec)
				nextTextColor = Color3.fromRGB(115, 220, 255)
			elseif hasFert then
				nextText = string.format("✨ x%d • %ds", plant.fertilizerCharges, remainingSec)
				nextTextColor = Color3.fromRGB(255, 215, 85)
			else
				nextText = string.format("⏱️ %ds", remainingSec)
				nextTextColor = Color3.new(1, 1, 1)
			end
		end
		if plant.lastStatusText ~= nextText then
			plant.lastStatusText = nextText
			plant.statusLabel.Text = nextText
		end
		if plant.lastTextColor ~= nextTextColor then
			plant.lastTextColor = nextTextColor
			plant.statusLabel.TextColor3 = nextTextColor
		end
	end
end

-- Les VFX d'arrosage et d'engrais sont rendus côté client par `VFXManager` via les attributs
-- de tuile (`Watered`, `FertilizerCharges`) et les événements `PlantWatered` / `PlantFertilized`.
local function updatePlantToolVisuals(plant: PlantRuntime, now: number)
	if not plant.model or not plant.model.Parent then
		return
	end
	local isWatered = now < plant.wateredUntil
	if plant.model:GetAttribute("Watered") ~= isWatered then
		plant.model:SetAttribute("Watered", isWatered)
	end
	if plant.model:GetAttribute("FertilizerCharges") ~= plant.fertilizerCharges then
		plant.model:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
end

-- ============================================================================
-- Gestion de la grille, suppression de plantes, validation et récolte
-- ============================================================================

local function removePlantFromPlot(state: PlotRuntimeState, row: number, col: number, killedInCombat: boolean?)
	local rowTable = state.plants[row]
	if not rowTable then
		return
	end
	local plant = rowTable[col]
	if not plant then
		return
	end

	if killedInCombat == true then
		queueCombatVFX(state, "P", plant.worldPos, nil, nil, { sp = plant.plantId })
		if PlantAbilities and type(PlantAbilities.OnPlantDestroyed) == "function" then
			PlantAbilities.OnPlantDestroyed(abilityHelpers, state, plant, nil)
		end
	end

	plant.juiceBoostUntil = 0
	plant.isJuiceBoostAttr = false
	rowTable[col] = nil
	if state.rowPlantCount then
		state.rowPlantCount[row] = math.max(0, (state.rowPlantCount[row] or 0) - 1)
	end
	if plant.model and plant.model.Parent then
		plant.model:Destroy()
	end
	-- Fermer le panneau d'inspection côté client si la plante vient d'être retirée/détruite
	if state.owner and state.owner.Parent then
		ctx.Remotes.InspectPlant:FireClient(state.owner, {
			closed = true,
			plotId = state.plotId,
			row = row,
			col = col,
		})
	end

	local tile = getPlotTileInstance(state.plot, row, col)
	if tile then
		tile:SetAttribute("Occupied", false)
		tile:SetAttribute("PlantId", "")
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("Watered", false)
		tile:SetAttribute("Stunned", false)
		tile:SetAttribute("FertilizerCharges", 0)
		tile:SetAttribute("HarvestProgress", 0)
		local prompt = tile:FindFirstChild("HarvestPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt:Destroy()
		end
	end
end

local function validatePlayerPlotTile(
	player: Player,
	plotId: any,
	row: any,
	col: any,
	requireUnlocked: boolean
): (any, PlotRuntimeState?, number?, number?)
	if not ctx.IsFiniteInt(row) or not ctx.IsFiniteInt(col) then
		return nil, nil, nil, nil
	end
	local r = math.floor(row)
	local c = math.floor(col)
	if r < 1 or r > getGridRows() or c < 1 or c > getGridCols() then
		return nil, nil, nil, nil
	end

	local profile = ctx.ProfileStore.GetProfile(player)
	local plot = ctx.GetPlayerPlot(player)
	if not profile or not plot then
		return nil, nil, nil, nil
	end
	if plot.ownerUserId ~= player.UserId then
		return nil, nil, nil, nil
	end
	if plotId ~= nil and (not ctx.IsFiniteInt(plotId) or plotId ~= plot.id) then
		return nil, nil, nil, nil
	end
	if not ctx.IsPlayerNearPlot(player, plot) then
		return nil, nil, nil, nil
	end

	local state = plotStates[plot.id]
	if not state then
		return nil, nil, nil, nil
	end

	if requireUnlocked then
		if ctx.GameConfig.GRID.IsRowUnlocked(r, profile.unlockedParcelTier) ~= true then
			return nil, nil, nil, nil
		end
		local tile = getPlotTileInstance(plot, r, c)
		if tile and tile:GetAttribute("Unlocked") ~= true then
			return nil, nil, nil, nil
		end
	end

	return profile, state, r, c
end

local function performHarvest(player: Player, plotId: any, row: any, col: any)
	local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, true)
	if not profile or not state or not r or not c or state.gameOver then
		return
	end

	local plant = state.plants[r][c]
	if not plant or plant.harvestValue <= 0 or not plant.harvestReady then
		return
	end

	local now = os.clock()
	plant.harvestReady = false
	plant.harvestTimer = 0
	plant.harvestGraceTimer = 0
	plant.waterBoostAppliedThisCycle = false
	plant.lastProgressAttr = 0
	if plant.harvestPrompt then
		plant.harvestPrompt.Enabled = false
	end

	local payout = plant.harvestValue
	if PlantAbilities and type(PlantAbilities.OnHarvest) == "function" then
		local boostedPayout, bonusOrb = PlantAbilities.OnHarvest(abilityHelpers, state, plant, payout, now)
		payout = boostedPayout
		if bonusOrb and type(abilityHelpers.SpawnCashOrb) == "function" then
			abilityHelpers.SpawnCashOrb(
				state,
				plant.localX + (math.random() - 0.5) * 3.0,
				plant.localZ + (math.random() - 0.5) * 3.0,
				math.max(5, math.round(plant.harvestValue * 0.65)),
				false,
				true,
				false
			)
		end
	end
	local isGoldenHarvest = false
	local _, laneGoldenBonus =
		if PlantAbilities and type(PlantAbilities.GetLaneEconomyAura) == "function"
			then PlantAbilities.GetLaneEconomyAura(state, r)
			else 0,
		0
	if plant.fertilizerCharges > 0 then
		local fertCfg = getToolConfig("Fertilizer")
		local yieldBonus = tonumber(fertCfg and fertCfg.yieldBonus) or 0.15
		local goldenChance = (tonumber(fertCfg and fertCfg.goldenChance) or 0.25) + laneGoldenBonus
		local goldenMult = tonumber(fertCfg and fertCfg.goldenMultiplier) or 2.0

		payout = math.max(1, math.round(payout * (1 + yieldBonus)))
		if math.random() < goldenChance then
			isGoldenHarvest = true
			payout = math.max(1, math.round(payout * goldenMult))
		end

		plant.fertilizerCharges = math.max(0, plant.fertilizerCharges - 1)
		updatePlantToolVisuals(plant, now)
	elseif laneGoldenBonus > 0 and math.random() < laneGoldenBonus then
		isGoldenHarvest = true
		payout = math.max(1, math.round(payout * 2.0))
	end

	local tile = getPlotTileInstance(state.plot, r, c)
	if tile then
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("HarvestProgress", 0)
		tile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("HarvestReady", false)
	end
	updatePlantStatusGui(plant, now)

	payout = ctx.QuestService.ApplyCodexCashBonus(profile, payout)
	profile.cash += payout
	profile.stats.plantsHarvested += 1
	ctx.QuestService.RecordQuestProgress(player, "HarvestPlant", 1)
	if isGoldenHarvest then
		ctx.Remotes.VisualFX:FireClient(player, "GoldenHarvest", {
			amount = payout,
			position = plant.worldPos,
			remainingCharges = plant.fertilizerCharges,
		})
	else
		ctx.Remotes.VisualFX:FireClient(player, "CashPop", {
			amount = payout,
			position = plant.worldPos,
		})
	end
	ctx.PushGameState(player, "fast")
end

-- ============================================================================
-- Projectiles, zombies, mutation adaptative et orbes de BrainCash
-- ============================================================================

local function collectOrb(state: PlotRuntimeState, orbIndex: number, suppressNetwork: boolean?): number
	local orb = state.orbs[orbIndex]
	if not orb then
		return 0
	end
	local profile = ctx.ProfileStore.GetProfile(state.owner)
	local orbAmount = if profile then ctx.QuestService.ApplyCodexCashBonus(profile, orb.value) else orb.value
	if profile then
		profile.cash += orbAmount
	end
	local pos = orb.part.Position
	if orb.part.Parent then
		orb.part:Destroy()
	end
	table.remove(state.orbs, orbIndex)

	if suppressNetwork ~= true then
		ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
			amount = orbAmount,
			position = pos,
			orbKind = if orb.isGolden then "Golden" else "Cash",
		})
		ctx.PushGameState(state.owner, "fast")
	end
	return orbAmount
end

local function getCustomPropTemplate(propName: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local props = if assets then assets:FindFirstChild("Props") else nil
	local tpl = if props then props:FindFirstChild(propName) else nil
	if tpl and tpl:IsA("BasePart") and tpl:GetAttribute("IsCustomBlenderAsset") == true then
		return tpl
	end
	return nil
end

local function spawnCashOrb(
	state: PlotRuntimeState,
	localX: number,
	localZ: number,
	value: number,
	isBig: boolean?,
	isGolden: boolean?,
	isSoftHarvest: boolean?
)
	if value <= 0 then
		return
	end
	-- Utilise le médaillon solaire 3D Blender si présent (secours sphère Neon sinon)
	local orbPart: BasePart
	local customOrb = getCustomPropTemplate("SunOrbTemplate")
	if customOrb then
		orbPart = customOrb:Clone()
		orbPart.Name = if isBig then "BigTreasureCashOrb" else "BrainCashOrb"
		if isBig then
			orbPart.Size = customOrb.Size * 1.4
		end
	else
		local fallbackOrb = Instance.new("Part")
		fallbackOrb.Name = if isBig then "BigTreasureCashOrb" else "BrainCashOrb"
		fallbackOrb.Shape = Enum.PartType.Ball
		fallbackOrb.Size = if isBig then Vector3.new(2.4, 2.4, 2.4) else Vector3.new(1.6, 1.6, 1.6)
		fallbackOrb.Material = Enum.Material.Neon
		fallbackOrb.Color = if isGolden
			then Color3.fromRGB(255, 224, 54)
			elseif isBig then Color3.fromRGB(255, 235, 75)
			else Color3.fromRGB(255, 215, 65)
		orbPart = fallbackOrb
	end
	orbPart.Anchored = true
	orbPart.CanCollide = false
	orbPart.CanQuery = false
	orbPart.CanTouch = false
	orbPart.CastShadow = false
	orbPart:SetAttribute("OwnerUserId", if state.owner then state.owner.UserId else 0)
	orbPart:SetAttribute("OrbValue", value)
	orbPart:SetAttribute("IsGolden", isGolden == true)
	orbPart:SetAttribute("Magnetizing", false)
	orbPart.CFrame = state.plot.originCFrame * CFrame.new(localX, if isBig then 2.1 else 1.8, localZ)
	orbPart.Parent = getOrbsParent(state.plot)

	local orbLifetime = tonumber(ctx.GameConfig.ECONOMY and ctx.GameConfig.ECONOMY.ORB_LIFETIME) or 18
	table.insert(state.orbs, {
		localX = localX,
		localZ = localZ,
		value = value,
		lifeTimer = orbLifetime,
		part = orbPart,
		isGolden = isGolden == true,
		isSoftHarvest = isSoftHarvest == true,
		attracting = false,
		attractTimer = 0,
	})
end

local function killZombie(
	state: PlotRuntimeState,
	zombieIndex: number,
	killBonus: number?,
	weatherMod: { [string]: any }?
)
	local zombie = state.zombies[zombieIndex]
	if not zombie then
		return
	end

	local worldPos = if zombie.model and zombie.model.PrimaryPart
		then zombie.model.PrimaryPart.Position
		else (state.plot.originCFrame * CFrame.new(zombie.localX, 2.2, zombie.localZ)).Position
	if ZombieAbilities and type(ZombieAbilities.OnDeath) == "function" then
		ZombieAbilities.OnDeath(abilityHelpers, state, zombie)
	end
	queueCombatVFX(state, "D", worldPos, nil, nil, { z = zombie.typeId })
	addJuiceGauge(state, getJuiceConfig().gainPerKill, true)

	if zombie.model and zombie.model.Parent then
		-- Coupe les états visuels élémentaires dès la mort du zombie
		zombie.model:SetAttribute("IsBurning", false)
		zombie.model:SetAttribute("IsFrozen", false)
		-- Joue l'animation de chute Blender (0.85 s) sur les zombies riggés avant nettoyage Debris
		if zombie.model:GetAttribute("IsArmatureRigged") == true then
			zombie.model:SetAttribute("IsDead", true)
			queueZombieAnimAction(state, zombie.model, "ZDeath")
			Debris:AddItem(zombie.model, 0.85)
		else
			zombie.model:Destroy()
		end
	end
	table.remove(state.zombies, zombieIndex)

	local isBigOrb = zombie.isTreasure == true
	local rewardMult = if weatherMod and tonumber(weatherMod.zombieRewardMult)
		then tonumber(weatherMod.zombieRewardMult) :: number
		else 1.0
	local orbMult = if weatherMod and tonumber(weatherMod.orbMultiplier)
		then tonumber(weatherMod.orbMultiplier) :: number
		else 1.0
	local totalDrop = math.round((zombie.reward * rewardMult + (killBonus or 0)) * orbMult)
	if isBigOrb then
		totalDrop = math.max(80, totalDrop)
	end
	spawnCashOrb(state, zombie.localX, zombie.localZ, totalDrop, isBigOrb)

	-- Coffre de Boss « 1 graine parmi 3 » ou tirage de Capsule Graine Rare
	if zombie.typeId == "ZombieBoss" and state.owner.Parent and ctx.BossService then
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			ctx.BossService.OpenBossChest(state.owner, profile, math.max(1, state.wave))
		end
		ctx.Remotes.VisualFX:FireClient(
			state.owner,
			"BossBarUpdate",
			ctx.BossService.BuildBossBarPayload(state) or { active = false }
		)
	elseif zombie.typeId == "ZombieTitanChantier" and state.owner.Parent then
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + 1
			ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
				message = "🚧 Titan du Chantier vaincu ! +1 ⚙️ Pièce d'Organe !",
				color = Color3.fromRGB(255, 198, 65),
				sound = "QuestClaim",
			})
			if type(ctx.PushGameState) == "function" then
				ctx.PushGameState(state.owner, "fast")
			end
		end
		if ctx.BossService then
			ctx.Remotes.VisualFX:FireClient(
				state.owner,
				"BossBarUpdate",
				ctx.BossService.BuildBossBarPayload(state) or { active = false }
			)
		end
	end

	-- Tirage de Capsule Graine Rare pour tout zombie hors ZombieBoss (y compris ZombieTitanChantier : 85 %)
	if zombie.typeId ~= "ZombieBoss" and state.owner.Parent and ctx.LootCapsuleService then
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			local rebirthCount = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
			local rebirthLuck = if type(ctx.GameConfig.GetRebirthLuckBonus) == "function"
				then (tonumber(ctx.GameConfig.GetRebirthLuckBonus(rebirthCount)) or 0)
				else 0
			local baseWeatherCapsule = if weatherMod then (tonumber(weatherMod.capsuleBonus) or 0) else 0
			local totalCapsuleBonus = baseWeatherCapsule + rebirthLuck
			local weatherBonus = if weatherMod or rebirthLuck > 0
				then {
					capsuleBonus = if totalCapsuleBonus > 0 then totalCapsuleBonus else nil,
					boostCategory = if weatherMod then weatherMod.boostCategory else nil,
				}
				else nil
			ctx.LootCapsuleService.TryDropCapsule(
				state.owner,
				profile,
				zombie.typeId,
				math.max(1, state.wave),
				worldPos,
				{
					GeneticsService = ctx.GeneticsService,
					VisualFXRemote = ctx.Remotes.VisualFX,
					PushGameState = ctx.PushGameState,
				},
				zombie.forceCapsuleOnKill == true,
				weatherBonus
			)
		end
	end
end

local function createSignatureProjectilePart(kind: string, projColor: Color3): BasePart
	-- Utilise le projectile 3D Blender calibré correspondant (Pea, DeagleBullet, AcidGlob, Dynamite)
	local customProj = getCustomPropTemplate("Projectile_" .. kind) or getCustomPropTemplate("Projectile_Pea")
	if customProj then
		local clone = customProj:Clone()
		clone.Name = "Projectile_" .. kind
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CastShadow = false
		return clone
	end

	local projPart = Instance.new("Part")
	projPart.Name = "Projectile_" .. kind
	projPart.Anchored = true
	projPart.CanCollide = false
	projPart.CanQuery = false
	projPart.CanTouch = false
	projPart.CastShadow = false

	if kind == "Dynamite" then
		projPart.Shape = Enum.PartType.Cylinder
		projPart.Size = Vector3.new(1.3, 0.36, 0.36)
		projPart.Color = Color3.fromRGB(226, 36, 36)
		projPart.Material = Enum.Material.SmoothPlastic
		local spark = Instance.new("Part")
		spark.Name = "FuseSpark"
		spark.Shape = Enum.PartType.Ball
		spark.Size = Vector3.new(0.4, 0.4, 0.4)
		spark.Color = Color3.fromRGB(255, 200, 55)
		spark.Material = Enum.Material.Neon
		-- Désancré + Massless afin que WeldConstraint suive dynamiquement projPart.CFrame
		spark.Anchored = false
		spark.Massless = true
		spark.CanCollide = false
		spark.CanQuery = false
		spark.CanTouch = false
		spark.CastShadow = false
		spark.CFrame = projPart.CFrame * CFrame.new(0.7, 0.15, 0)
		spark.Parent = projPart
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = projPart
		weld.Part1 = spark
		weld.Parent = projPart
	elseif kind == "DeagleBullet" then
		projPart.Shape = Enum.PartType.Block
		projPart.Size = Vector3.new(1.35, 0.22, 0.22)
		projPart.Color = Color3.fromRGB(255, 215, 75)
		projPart.Material = Enum.Material.Neon
	elseif kind == "AcidGlob" then
		projPart.Shape = Enum.PartType.Ball
		projPart.Size = Vector3.new(0.95, 0.95, 0.95)
		projPart.Color = Color3.fromRGB(165, 255, 55)
		projPart.Material = Enum.Material.Neon
	else
		projPart.Shape = Enum.PartType.Ball
		projPart.Size = Vector3.new(0.95, 0.95, 0.95)
		projPart.Color = projColor
		projPart.Material = Enum.Material.Neon
	end

	return projPart
end

local function firePlantProjectile(state: PlotRuntimeState, plant: PlantRuntime, xOffset: number, shotIndex: number?)
	local sIdx = shotIndex or 1
	local profile = plant.cachedFireProfile
	if not profile then
		profile = if PlantAssembler and type(PlantAssembler.ResolveFireProfile) == "function"
			then PlantAssembler.ResolveFireProfile(plant.model, plant.plantId, plant.organs)
			else nil
		if profile then
			plant.cachedFireProfile = profile
		end
	end

	local sockets = if profile
			and type(profile.sockets) == "table"
			and #profile.sockets > 0
		then profile.sockets
		else { "Muzzle" }
	local socketTag = sockets[((sIdx - 1) % #sockets) + 1]
	local projKind = if profile then tostring(profile.projectileKind) else "Pea"
	local fireStyle = if profile then tostring(profile.style) else "pea_straight"

	local isGrowDone = (plant.model ~= nil and plant.model:GetAttribute("GrowDone") == true)
	if isGrowDone and plant.cachedMuzzleGrowVerified ~= true then
		plant.cachedMuzzleOffsets = {}
		plant.cachedMuzzleGrowVerified = true
	end

	local muzzleWorld: Vector3
	local cachedMap = if isGrowDone then plant.cachedMuzzleOffsets else nil
	local cachedLocal = if cachedMap then cachedMap[socketTag] else nil
	if cachedLocal and plant.model and plant.model.Parent then
		muzzleWorld = plant.model:GetPivot():PointToWorldSpace(cachedLocal)
	else
		local fallbackWorld = state.plot.originCFrame * CFrame.new(plant.localX + 1.5, 2.5, plant.localZ)
		muzzleWorld = if type(ctx.AssetRegistry.GetFireSocketWorldPosition) == "function"
			then ctx.AssetRegistry.GetFireSocketWorldPosition(plant.model, socketTag, fallbackWorld)
			else ctx.AssetRegistry.GetMuzzleWorldPosition(plant.model, fallbackWorld)
		if isGrowDone and cachedMap and plant.model and plant.model.Parent then
			cachedMap[socketTag] = plant.model:GetPivot():PointToObjectSpace(muzzleWorld)
		end
	end
	local muzzleLocal = state.plot.originCFrame:PointToObjectSpace(muzzleWorld)
	local startX = math.max(plant.localX + 0.6, muzzleLocal.X) + xOffset
	local startY = math.max(1.8, muzzleLocal.Y)

	local projPart = createSignatureProjectilePart(projKind, plant.projectileColor)
	-- Attributs VFX côté client : utilise `profile.sourceSpecies` pour refléter l'arme (`Limbs`) sur les hybrides
	local fireSpecies = if profile
			and type(profile.sourceSpecies) == "string"
			and profile.sourceSpecies ~= ""
		then profile.sourceSpecies
		else plant.plantId
	projPart:SetAttribute("ProjKind", projKind)
	projPart:SetAttribute("Element", plant.element)
	projPart:SetAttribute("ProjColor", plant.projectileColor)
	projPart:SetAttribute("Species", fireSpecies)
	projPart.CFrame = state.plot.originCFrame * CFrame.new(startX, startY, plant.localZ)
	projPart.Parent = getProjectilesParent(state.plot)

	local dmgMult = if PlantAbilities and type(PlantAbilities.GetDamageMultiplier) == "function"
		then PlantAbilities.GetDamageMultiplier(plant, os.clock())
		else 1.0
	local scaledDamage = math.max(1, math.round(plant.damage * dmgMult))

	local isArc = (fireStyle == "lob_parabolic" or fireStyle == "acid_dual_arc")
	local targetX: number? = nil
	local arcDuration: number? = nil
	local arcHeight: number? = nil
	if isArc then
		-- Cloche dynamique ciblée sur le 1er zombie de la ligne (~0.45 s pour BombaBrainrot)
		local bestDist = math.huge
		local chosenZombie: ZombieRuntime? = nil
		for _, z in ipairs(state.zombies) do
			if z.row == plant.row and z.localX >= (plant.localX - 1) then
				local d = z.localX - plant.localX
				if d < bestDist then
					bestDist = d
					chosenZombie = z
				end
			end
		end
		arcDuration = if fireStyle == "lob_parabolic" then 0.45 else 0.28
		arcHeight = if fireStyle == "lob_parabolic" then 5.8 else 1.8
		local predShift = if chosenZombie then math.min(2.4, chosenZombie.speed * (arcDuration :: number) * 0.45) else 0
		targetX = if chosenZombie then math.max(startX + 1.5, chosenZombie.localX - predShift) else (startX + 16)
	end

	if sIdx == 1 then
		local animBurst = math.max(plant.shotsPerVolley or 1, if profile then (profile.burstCount or 1) else 1)
		queuePlantAnimAction(state, plant, "Shoot", animBurst)
	end

	local laneKillBonus = if PlantAbilities and type(PlantAbilities.GetLaneEconomyAura) == "function"
		then select(1, PlantAbilities.GetLaneEconomyAura(state, plant.row))
		else 0
	local priorityTarget: ZombieRuntime? = if PlantAbilities
			and type(PlantAbilities.SelectPriorityTarget) == "function"
		then PlantAbilities.SelectPriorityTarget(state, plant)
		else nil
	local isSniperShot = plant.plantId == "BambouSniper"
		or (
			type(plant.organs) == "table"
			and (plant.organs.Limbs == "BambouSniper" or plant.organs.Head == "BambouSniper")
		)

	table.insert(state.projectiles, {
		row = plant.row,
		localX = startX,
		localZ = plant.localZ,
		speed = plant.projectileSpeed,
		damage = scaledDamage,
		element = plant.element,
		trait = plant.trait,
		pierceLeft = plant.pierceCount,
		splashRadius = plant.splashRadius,
		killBonus = plant.killBonus + laneKillBonus,
		color = plant.projectileColor,
		hitSet = {},
		part = projPart,
		isArc = isArc,
		arcElapsed = 0,
		arcDuration = arcDuration,
		arcHeight = arcHeight,
		startLocalX = startX,
		startLocalY = startY,
		targetLocalX = targetX,
		kind = projKind,
		species = fireSpecies,
		slowFactor = plant.slowFactor,
		slowDuration = plant.slowDuration,
		synergyModifiers = plant.synergyModifiers,
		priorityTarget = if isSniperShot then priorityTarget else nil,
		isPopcornStun = plant.nextShotPopcornStun == true,
		stunDuration = tonumber(plant.cfg and plant.cfg.stunDuration) or nil,
		stunImmunitySec = tonumber(plant.cfg and plant.cfg.stunImmunitySec) or nil,
		gelZoneAmplify = tonumber(plant.cfg and plant.cfg.gelZoneAmplify) or nil,
		antiHealDuration = tonumber(plant.cfg and plant.cfg.antiHealDuration) or nil,
	})
end

local function buildWaveSpawnQueue(waveNumber: number): ({ SpawnQueueItem }, number, number)
	local waveDef = ctx.GameConfig.GetWaveDefinition(waveNumber)
	local queue: { SpawnQueueItem } = {}
	for i, zombieId in ipairs(waveDef.zombies) do
		table.insert(queue, {
			typeId = zombieId,
			delayAfterPrev = if i == 1 then 0.5 else waveDef.spawnInterval,
		})
	end
	return queue, waveDef.clearBonus, waveDef.hpMultiplier
end

local function spawnZombieForPlot(
	state: PlotRuntimeState,
	typeId: string,
	forcedRow: number?,
	forcedLocalX: number?,
	customMaxHp: number?,
	skipMutations: boolean?,
	scaleOverride: number?
): ZombieRuntime?
	local profile = ctx.ProfileStore.GetProfile(state.owner)
	if not profile then
		return nil
	end

	local GameConfig = ctx.GameConfig
	local unlockedRows: { number } = {}
	for r = 1, getGridRows() do
		if GameConfig.GRID.IsRowUnlocked(r, profile.unlockedParcelTier) == true then
			table.insert(unlockedRows, r)
		end
	end
	if #unlockedRows == 0 then
		return nil
	end

	local row: number
	if forcedRow and forcedRow >= 1 and forcedRow <= getGridRows() then
		if GameConfig.GRID.IsRowUnlocked(forcedRow, profile.unlockedParcelTier) == true then
			row = forcedRow
		else
			-- Garde-fou : rabat toute ligne verrouillée (ZombieRuche / forcedRow) sur la ligne débloquée la plus proche
			local closestRow = unlockedRows[1]
			local bestDist = math.abs(closestRow - forcedRow)
			for i = 2, #unlockedRows do
				local cand = unlockedRows[i]
				local dist = math.abs(cand - forcedRow)
				if dist < bestDist then
					bestDist = dist
					closestRow = cand
				end
			end
			row = closestRow
		end
	else
		row = unlockedRows[math.random(1, #unlockedRows)]
	end
	local rowLocalZ = getRowLocalZ(state.plot, row)
	local spawnX = if forcedLocalX ~= nil then forcedLocalX else plotSpawnX

	local cfg = (GameConfig.ZOMBIES and GameConfig.ZOMBIES[typeId]) or GameConfig.ZOMBIES.ZombieBasique
	local hpMult = if state.hpMultiplier > 0 then state.hpMultiplier else 1
	local maxHp = if customMaxHp and customMaxHp > 0
		then math.round(customMaxHp)
		else math.round((tonumber(cfg.maxHp) or 100) * hpMult)
	local shieldHp = if cfg.shieldHp and tonumber(cfg.shieldHp) :: number > 0
		then math.round((tonumber(cfg.shieldHp) or 0) * hpMult)
		else 0
	local speed = tonumber(cfg.speed) or 3.2
	local biteDamage = tonumber(cfg.damage) or 18
	local reward = if type(GameConfig.GetZombieWaveReward) == "function"
		then GameConfig.GetZombieWaveReward(typeId, math.max(1, state.wave))
		else math.round((tonumber(cfg.reward) or 16) * (1 + math.max(0, state.wave - 1) * 0.05))
	local attackInterval = tonumber(cfg.attackRate) or 1.0

	local appliedMutations = if skipMutations == true then {} else state.activeMutations
	local model = ctx.AssetRegistry.CloneZombie(typeId, appliedMutations, scaleOverride)
	local yOffset = 1
	model:SetAttribute("ZombieType", typeId)
	model:SetAttribute("ShieldHp", shieldHp)
	model:SetAttribute("IsTreasure", cfg.isTreasure == true)
	model:PivotTo(state.plot.originCFrame * CFrame.new(spawnX, yOffset, rowLocalZ))
	model.Parent = getZombiesParent(state.plot)

	local primaryPart = model.PrimaryPart
	local anchoredCount = 0
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Anchored then
			anchoredCount += 1
		end
	end
	local canBulkMove = (primaryPart ~= nil) and primaryPart.Anchored and (anchoredCount == 1)
	local primaryRelCF = if canBulkMove and primaryPart then model:GetPivot():ToObjectSpace(primaryPart.CFrame) else nil

	local zombieObj: ZombieRuntime = {
		id = HttpService:GenerateGUID(false),
		typeId = typeId,
		row = row,
		localX = spawnX,
		localZ = rowLocalZ,
		yOffset = yOffset,
		speed = speed,
		hp = maxHp,
		maxHp = maxHp,
		biteDamage = biteDamage,
		attackInterval = attackInterval,
		attackTimer = 0,
		reward = reward,
		tankMultiplier = 1,
		regenRate = 0,
		fireResist = 0,
		brainrotResist = 0,
		immuneBurn = false,
		immuneSlow = false,
		armorMultiplier = 1,
		canJumpTank = false,
		hasJumped = false,
		shieldHp = shieldHp,
		maxShieldHp = shieldHp,
		summonThreshold = tonumber(cfg.summonThreshold) or 0,
		summonCount = math.max(0, math.floor(tonumber(cfg.summonCount) or 0)),
		summonType = if type(cfg.summonType) == "string" then cfg.summonType else nil,
		hasSummoned = false,
		isTreasure = cfg.isTreasure == true,
		glitchInterval = tonumber(cfg.glitchInterval) or 0,
		glitchTimer = 0,
		glitchJump = tonumber(cfg.glitchJump) or 0,
		isMini = cfg.isMini == true,
		forceCapsuleOnKill = false,
		bossShockwaveTimer = 0,
		burnTimer = 0,
		burnDps = 0,
		burnAccum = 0,
		slowTimer = 0,
		slowFactor = 1,
		isBurningAttr = false,
		isFrozenAttr = false,
		healAmount = tonumber(cfg.healAmount) or 0,
		healRadius = tonumber(cfg.healRadius) or 0,
		healInterval = tonumber(cfg.healInterval) or 0,
		healTimer = 0,
		antiHealUntil = 0,
		mutations = {},
		model = model,
		cfg = cfg,
		lastRenderX = spawnX,
		lastRenderY = yOffset,
		lastRenderZ = rowLocalZ,
		canBulkMove = canBulkMove,
		primaryPartRef = primaryPart,
		primaryRelCF = primaryRelCF,
	}

	ctx.ZombieMutationEngine.ApplyMutationEffectsToZombie(zombieObj, appliedMutations)
	if ZombieAbilities and type(ZombieAbilities.OnSpawn) == "function" then
		ZombieAbilities.OnSpawn(abilityHelpers, state, zombieObj, cfg)
	end
	table.insert(state.zombies, zombieObj)
	if state.rowZombieCount then
		state.rowZombieCount[row] = (state.rowZombieCount[row] or 0) + 1
	end
	return zombieObj
end

local function applyDirectZombieDamage(
	state: PlotRuntimeState,
	targetZombie: ZombieRuntime,
	rawDamage: number,
	element: string,
	isArmorPiercing: boolean,
	killBonus: number?
): number
	if not targetZombie or targetZombie.hp <= 0 then
		return 0
	end
	local finalDmg = ctx.ZombieMutationEngine.ComputeIncomingDamage(targetZombie, rawDamage, element, isArmorPiercing)
	if targetZombie.weakElement and targetZombie.weakElement == element then
		finalDmg = math.max(1, math.round(finalDmg * 1.40))
	end
	if os.clock() < (tonumber(targetZombie.gelAmplifyUntil) or 0) then
		finalDmg = math.max(1, math.round(finalDmg * 1.20))
	end
	targetZombie.hp -= finalDmg
	addJuiceDamage(state, finalDmg)
	if targetZombie.hp <= 0 then
		for zIdx = #state.zombies, 1, -1 do
			if state.zombies[zIdx] == targetZombie then
				local weatherMod = if ctx.WeatherEventService
					then ctx.WeatherEventService.GetEffectiveModifiers(state)
					else nil
				killZombie(state, zIdx, killBonus or 0, weatherMod)
				break
			end
		end
	elseif ZombieAbilities and type(ZombieAbilities.OnHit) == "function" then
		ZombieAbilities.OnHit(abilityHelpers, state, targetZombie)
	end
	return finalDmg
end

abilityHelpers.FireProjectile = firePlantProjectile
abilityHelpers.QueueCombatVFX = queueCombatVFX
abilityHelpers.QueueZombieAnimAction = queueZombieAnimAction
abilityHelpers.UpdatePlantHpVisuals = updatePlantHpVisuals
abilityHelpers.ApplyDirectZombieDamage = applyDirectZombieDamage
abilityHelpers.SpawnZombie = spawnZombieForPlot
abilityHelpers.SpawnCashOrb = spawnCashOrb
abilityHelpers.QueuePlantAnimAction = queuePlantAnimAction
abilityHelpers.RemovePlantFromPlot = removePlantFromPlot

local function tryTriggerSummon(state: PlotRuntimeState, zombie: ZombieRuntime)
	if ZombieAbilities and type(ZombieAbilities.CheckSummon) == "function" then
		ZombieAbilities.CheckSummon(abilityHelpers, state, zombie)
	end
end

-- ============================================================================
-- Inspection et amélioration locale des plantes posées sur la grille
-- ============================================================================

local function buildPlantInspectPayload(state: PlotRuntimeState, plant: PlantRuntime): { [string]: any }
	local now = os.clock()
	local wateredRemaining = if now < plant.wateredUntil then math.max(0, math.ceil(plant.wateredUntil - now)) else 0
	local dps = if plant.canShoot and plant.attackInterval > 0
		then math.round(((plant.damage * math.max(1, plant.shotsPerVolley)) / plant.attackInterval) * 10) / 10
		else 0

	local upgrades: { [string]: any } = {}
	for _, slotKey in ipairs(INSPECT_UPGRADE_SLOTS) do
		local preview = ctx.GeneticsSystem.PreviewGeneUpgrade(
			plant.plantId,
			plant.secondaryId,
			plant.dna,
			slotKey,
			plant.rarity,
			plant.organs
		)
		local diffText = "Max"
		if not preview.isMaxed and preview.beforeStats and preview.afterStats then
			local b = preview.beforeStats
			local a = preview.afterStats
			if slotKey == "Degats" then
				if b.canShoot or a.canShoot then
					diffText = string.format("⚔️ %d → %d", b.damage or 0, a.damage or 0)
				else
					diffText = string.format("❤️ %d → %d", b.maxHp or 0, a.maxHp or 0)
				end
			elseif slotKey == "Cadence" then
				if b.canShoot or a.canShoot then
					diffText = string.format("⏱️ %.2fs → %.2fs", b.fireRate or 1.45, a.fireRate or 1.45)
				elseif b.canFarm then
					diffText = string.format("☀️ %.1fs → %.1fs", b.sunInterval or 10, a.sunInterval or 10)
				else
					diffText = "+15 % Cadence"
				end
			elseif slotKey == "Vitalite" then
				diffText = string.format("❤️ PV %d → %d", b.maxHp or 0, a.maxHp or 0)
			elseif slotKey == "Rendement" then
				if b.canFarm and (b.sunProduction or 0) > 0 then
					diffText = string.format("☀️ +%d$ → +%d$", b.sunProduction or 0, a.sunProduction or 0)
				else
					local bPct = math.round(((b.harvestBonusMultiplier or 1) - 1) * 100)
					local aPct = math.round(((a.harvestBonusMultiplier or 1) - 1) * 100)
					diffText = string.format("🌾 +%d%% → +%d%%", bPct, aPct)
				end
			end
		end
		upgrades[slotKey] = {
			level = tonumber(preview.currentValue) or 1,
			cost = preview.cost,
			diffText = diffText,
			isMaxed = preview.isMaxed == true,
		}
	end

	return {
		closed = false,
		plotId = state.plotId,
		row = plant.row,
		col = plant.col,
		plantId = plant.plantId,
		secondaryId = plant.secondaryId,
		displayName = plant.displayName,
		rarity = plant.rarity,
		category = plant.category,
		role = plant.role,
		hp = math.max(0, math.round(plant.hp)),
		maxHp = math.max(1, math.round(plant.maxHp)),
		canShoot = plant.canShoot,
		canFarm = plant.stats and plant.stats.canFarm == true,
		damage = math.round(plant.damage),
		fireRate = math.round(plant.attackInterval * 100) / 100,
		shotsPerVolley = plant.shotsPerVolley,
		dps = dps,
		harvestValue = plant.harvestValue,
		harvestInterval = math.round(plant.harvestInterval * 10) / 10,
		harvestReady = plant.harvestReady,
		wateredRemaining = wateredRemaining,
		fertilizerCharges = plant.fertilizerCharges,
		element = plant.element,
		trait = plant.trait,
		localUpgrades = plant.localUpgrades,
		dna = table.clone(plant.dna),
		organs = table.clone(plant.organs),
		synergies = plant.synergies,
		juiceBoostRemaining = math.max(0, math.round(((tonumber(plant.juiceBoostUntil) or 0) - now) * 10) / 10),
		upgrades = upgrades,
	}
end

-- ============================================================================
-- Boucle de simulation Heartbeat (plantes, projectiles, zombies, orbes, vagues)
-- ============================================================================

-- Récolte douce automatique après la fenêtre de grâce : éjecte un orbe sans bloquer le cycle
local function softHarvestPlant(state: PlotRuntimeState, plant: PlantRuntime, tile: BasePart?, now: number)
	plant.harvestReady = false
	plant.harvestTimer = 0
	plant.harvestGraceTimer = 0
	plant.waterBoostAppliedThisCycle = false
	plant.lastProgressAttr = 0
	if plant.harvestPrompt then
		plant.harvestPrompt.Enabled = false
	end

	-- Payout calculé avec Coup de Jus / Éco-Jackpot / Engrais
	local payout = plant.harvestValue
	if PlantAbilities and type(PlantAbilities.OnHarvest) == "function" then
		local boostedPayout, bonusOrb = PlantAbilities.OnHarvest(abilityHelpers, state, plant, payout, now)
		payout = boostedPayout
		if bonusOrb then
			spawnCashOrb(
				state,
				plant.localX + (math.random() - 0.5) * 3.0,
				plant.localZ + (math.random() - 0.5) * 3.0,
				math.max(5, math.round(plant.harvestValue * 0.65)),
				false,
				true,
				true
			)
		end
	end
	local isGoldenHarvest = false
	local _, laneGoldenBonusSoft =
		if PlantAbilities and type(PlantAbilities.GetLaneEconomyAura) == "function"
			then PlantAbilities.GetLaneEconomyAura(state, plant.row)
			else 0,
		0
	if plant.fertilizerCharges > 0 then
		local fertCfg = getToolConfig("Fertilizer")
		local yieldBonus = tonumber(fertCfg and fertCfg.yieldBonus) or 0.15
		local goldenChance = (tonumber(fertCfg and fertCfg.goldenChance) or 0.25) + laneGoldenBonusSoft
		local goldenMult = tonumber(fertCfg and fertCfg.goldenMultiplier) or 2.0

		payout = math.max(1, math.round(payout * (1 + yieldBonus)))
		if math.random() < goldenChance then
			isGoldenHarvest = true
			payout = math.max(1, math.round(payout * goldenMult))
		end

		plant.fertilizerCharges = math.max(0, plant.fertilizerCharges - 1)
		updatePlantToolVisuals(plant, now)
	elseif laneGoldenBonusSoft > 0 and math.random() < laneGoldenBonusSoft then
		isGoldenHarvest = true
		payout = math.max(1, math.round(payout * 2.0))
	end

	if tile then
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("HarvestProgress", 0)
		tile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("HarvestReady", false)
	end
	updatePlantStatusGui(plant, now)

	-- Libère de la place si la parcelle atteint le plafond d'orbes sans perte économique
	while #state.orbs >= MAX_PLOT_ORBS do
		collectOrb(state, 1, state.isBenchmarkPlot == true)
	end

	local jitterX = (math.random() - 0.5) * 3.0
	local jitterZ = (math.random() - 0.5) * 3.0
	spawnCashOrb(state, plant.localX + jitterX, plant.localZ + jitterZ, payout, false, isGoldenHarvest, true)
	queuePlantAnimAction(state, plant, "Harvest", 1)

	if not state.isBenchmarkPlot and state.owner and state.owner.Parent then
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			profile.stats.plantsHarvested += 1
		end
		ctx.QuestService.RecordQuestProgress(state.owner, "HarvestPlant", 1)
	end
end

local function tickPlant(state: PlotRuntimeState, plant: PlantRuntime, dt: number, weatherMod: { [string]: any }?)
	if plant.stunTimer > 0 then
		plant.stunTimer = math.max(0, plant.stunTimer - dt)
		local isSlowedNow = plant.stunTimer > 0
		if plant.model and plant.model.Parent and plant.model:GetAttribute("IsSlowed") ~= isSlowedNow then
			plant.model:SetAttribute("IsSlowed", isSlowedNow)
		end
		local tile = getPlotTileInstance(state.plot, plant.row, plant.col)
		if tile then
			tile:SetAttribute("Stunned", isSlowedNow)
		end
		if isSlowedNow then
			return
		end
	elseif plant.model and plant.model.Parent and plant.model:GetAttribute("IsSlowed") == true then
		plant.model:SetAttribute("IsSlowed", false)
	end

	local now = os.clock()
	if PlantAbilities and type(PlantAbilities.TickPassive) == "function" then
		PlantAbilities.TickPassive(abilityHelpers, state, plant, dt, now, weatherMod)
	end
	local isWatered = now < plant.wateredUntil
	if plant.isWateredVisual ~= isWatered then
		plant.isWateredVisual = isWatered
		updatePlantToolVisuals(plant, now)
		local tile = getPlotTileInstance(state.plot, plant.row, plant.col)
		if tile then
			tile:SetAttribute("Watered", isWatered)
		end
	end

	if plant.harvestValue > 0 then
		if not plant.harvestReady then
			local waterCfg = getToolConfig("WateringCan")
			local reduction = math.clamp(tonumber(waterCfg and waterCfg.harvestReduction) or 0.35, 0.05, 0.85)
			local speedMult = if isWatered and not plant.waterBoostAppliedThisCycle then (1 / (1 - reduction)) else 1.0
			local weatherHarvestMult = if weatherMod and tonumber(weatherMod.harvestSpeedMult)
				then tonumber(weatherMod.harvestSpeedMult) :: number
				else 1.0
			plant.harvestTimer += dt * speedMult * weatherHarvestMult
			if plant.harvestTimer >= plant.harvestInterval then
				plant.harvestTimer = plant.harvestInterval
				plant.harvestReady = true
				plant.harvestGraceTimer = SOFT_HARVEST_GRACE_SEC
				if plant.harvestPrompt then
					plant.harvestPrompt.Enabled = true
				end
				local tile = getPlotTileInstance(state.plot, plant.row, plant.col)
				if tile then
					tile:SetAttribute("HarvestReady", true)
					tile:SetAttribute("HarvestProgress", 1)
				end
				if plant.model and plant.model.Parent then
					plant.model:SetAttribute("HarvestReady", true)
				end
				plant.lastProgressAttr = 1
				updatePlantStatusGui(plant, now)
				queuePlantAnimAction(state, plant, "Harvest", 1)
				if not state.isBenchmarkPlot then
					ctx.Remotes.VisualFX:FireClient(state.owner, "PlantGrown", {
						plotId = state.plotId,
						row = plant.row,
						col = plant.col,
						position = plant.worldPos,
					})
				end
			end
		else
			plant.harvestGraceTimer -= dt
			if plant.harvestGraceTimer <= 0 then
				local tile = getPlotTileInstance(state.plot, plant.row, plant.col)
				softHarvestPlant(state, plant, tile, now)
			end
		end
	end

	plant.statusUiTimer += dt
	if plant.statusUiTimer >= 0.50 then
		plant.statusUiTimer = 0
		updatePlantStatusGui(plant, now)
		local progress = if plant.harvestReady
			then 1
			else math.clamp(plant.harvestTimer / math.max(0.1, plant.harvestInterval), 0, 1)
		local rounded = math.floor(progress * 20 + 0.5) / 20
		if math.abs(rounded - plant.lastProgressAttr) >= 0.05 then
			plant.lastProgressAttr = rounded
			local tile = getPlotTileInstance(state.plot, plant.row, plant.col)
			if tile then
				tile:SetAttribute("HarvestProgress", rounded)
			end
		end
	end

	if plant.canShoot and plant.damage > 0 then
		local fireRateMult = if weatherMod and tonumber(weatherMod.fireRateMult)
			then tonumber(weatherMod.fireRateMult) :: number
			else 1.0
		local juiceRateMult = if PlantAbilities and type(PlantAbilities.GetFireRateMultiplier) == "function"
			then PlantAbilities.GetFireRateMultiplier(plant, now, state)
			else 1.0
		plant.fireTimer += dt * fireRateMult * juiceRateMult
		if plant.fireTimer >= plant.attackInterval then
			if #state.zombies == 0 then
				plant.fireTimer = plant.attackInterval
			else
				local isSonicPlant = plant.plantId == "AnanasBass"
					or (tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 0) > 0
				local rowZCount = if state.rowZombieCount then (state.rowZombieCount[plant.row] or 0) else 1
				if not isSonicPlant and rowZCount == 0 then
					plant.fireTimer = math.max(0, plant.attackInterval - 0.14)
				else
					local targetZombie: ZombieRuntime? = if PlantAbilities
							and type(PlantAbilities.SelectPriorityTarget) == "function"
						then PlantAbilities.SelectPriorityTarget(state, plant)
						else nil
					local isMeleePlant = plant.plantId == "DioneeCroqueuse"
						or (tonumber(plant.cfg and plant.cfg.meleeRange) or 0) > 0
					if not targetZombie and not isMeleePlant then
						for _, zombie in ipairs(state.zombies) do
							if zombie.row == plant.row and zombie.localX >= (plant.localX - 2) then
								targetZombie = zombie
								break
							end
						end
					end

					if targetZombie then
						plant.fireTimer = 0
						if PlantAbilities and type(PlantAbilities.ExecuteAttack) == "function" then
							PlantAbilities.ExecuteAttack(abilityHelpers, state, plant, targetZombie)
						else
							firePlantProjectile(state, plant, 0, 1)
						end
					else
						plant.fireTimer = math.max(0, plant.attackInterval - 0.14)
					end
				end
			end
		end
	end
end

local function startNextWaveForState(state: PlotRuntimeState, profile: { [string]: any })
	state.autoWaveCountdown = 0
	state.freeMovesUsedThisInterwave = 0
	state.lostPlantValueThisWave = 0
	state.lastDefeatInfo = nil
	-- Consomme le boost « Rage Verte » stocké par Ronce-Rage (+10 % cadence pendant 20 s)
	if
		type(profile) == "table"
		and type(profile.weedProgress) == "table"
		and profile.weedProgress.ronceRageReady == true
	then
		profile.weedProgress.ronceRageReady = false
		state.ronceRageUntil = os.clock() + 20.0
		if state.owner and state.owner.Parent then
			ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
				message = "😡 Rage Verte activée : +10 % cadence de tir pendant 20 s !",
				color = Color3.fromRGB(255, 118, 168),
			})
		end
	else
		state.ronceRageUntil = 0
	end
	state.wave += 1
	local defenseProfile = ctx.ZombieMutationEngine.AnalyzePlotDefense(state.plants)
	local mutationResult =
		ctx.ZombieMutationEngine.SelectWaveMutations(state.wave, defenseProfile, state.defenseHistory)
	-- Enregistre le profil défensif courant dans l'historique glissant (2 vagues max)
	table.insert(state.defenseHistory, 1, defenseProfile)
	while #state.defenseHistory > 2 do
		table.remove(state.defenseHistory)
	end

	local spawnQueue, clearBonus, hpMultiplier = buildWaveSpawnQueue(state.wave)
	state.activeMutations = mutationResult.mutations
	state.mutationSummary = if #mutationResult.mutations > 0 then mutationResult.summary else ""
	state.spawnQueue = spawnQueue
	state.clearBonus = clearBonus
	state.hpMultiplier = hpMultiplier
	state.spawnTimer = 0
	state.waveActive = true
	setPlotWaveActiveAttr(state, true)

	-- Tirage et activation de la Météo Locale de Parcelle (avec délai 5 s avant les premiers zombies)
	if ctx.WeatherEventService then
		local rolledWeather = ctx.WeatherEventService.RollPlotWeatherForWave(state.wave, state.pendingWeatherId)
		state.pendingWeatherId = nil
		if rolledWeather then
			ctx.WeatherEventService.ActivatePlotWeather(state, rolledWeather)
			if #state.spawnQueue > 0 then
				state.spawnQueue[1].delayAfterPrev = 5.0
			end
		else
			ctx.WeatherEventService.ClearPlotWeather(state)
		end
	end

	ctx.Remotes.VisualFX:FireClient(state.owner, "WaveStart", {
		wave = state.wave,
		mutation = state.mutationSummary,
	})
	if #state.activeMutations > 0 then
		ctx.Remotes.VisualFX:FireClient(state.owner, "MutationAlert", {
			message = state.mutationSummary,
		})
	end
	ctx.PushGameState(state.owner)
end

local function tickPlot(state: PlotRuntimeState, dt: number)
	local GameConfig = ctx.GameConfig
	local ZombieMutationEngine = ctx.ZombieMutationEngine
	setPlotWaveActiveAttr(state, state.waveActive == true)
	local weatherMod = if ctx.WeatherEventService then ctx.WeatherEventService.GetEffectiveModifiers(state) else nil

	-- Chute d'orbe de BrainCash ambiant pendant la vague
	if state.waveActive and not state.isBenchmarkPlot then
		local ambientMult = if weatherMod and tonumber(weatherMod.ambientOrbMult)
			then tonumber(weatherMod.ambientOrbMult) :: number
			else 1.0
		local ambientInterval = (tonumber(GameConfig.AMBIENT_ORB_INTERVAL) or 14) * ambientMult
		state.ambientOrbTimer += dt
		if state.ambientOrbTimer >= ambientInterval then
			state.ambientOrbTimer = 0
			local randX = math.random(-28, 28)
			local randZ = math.random(-12, 12)
			local orbMult = if weatherMod and tonumber(weatherMod.orbMultiplier)
				then tonumber(weatherMod.orbMultiplier) :: number
				else 1.0
			local orbVal = math.round((tonumber(GameConfig.AMBIENT_ORB_VALUE) or 20) * orbMult)
			spawnCashOrb(state, randX, randZ, orbVal)
		end
	end

	-- 1. File d'apparition des zombies de la vague
	if state.waveActive and #state.spawnQueue > 0 then
		state.spawnTimer += dt
		local nextItem = state.spawnQueue[1]
		if state.spawnTimer >= nextItem.delayAfterPrev then
			state.spawnTimer = 0
			table.remove(state.spawnQueue, 1)
			spawnZombieForPlot(state, nextItem.typeId)
		end
	end

	-- 2. Mise à jour de toutes les plantes placées (suspendue en gameOver pour empêcher le farm sécurisé)
	local magnetPlants: { PlantRuntime } = {}
	local rows = getGridRows()
	local cols = getGridCols()
	local rowZombieCount = state.rowZombieCount
	if not rowZombieCount then
		rowZombieCount = {}
		state.rowZombieCount = rowZombieCount
	end
	for r = 1, rows do
		rowZombieCount[r] = 0
	end
	if #state.zombies > 0 then
		for _, z in ipairs(state.zombies) do
			local zr = z.row
			if zr and zr >= 1 and zr <= rows and z.hp > 0 then
				rowZombieCount[zr] = (rowZombieCount[zr] or 0) + 1
			end
		end
	end

	if not state.gameOver then
		for r = 1, rows do
			if not state.rowPlantCount or (state.rowPlantCount[r] or 0) > 0 then
				local rowMap = state.plants[r]
				for c = 1, cols do
					local plant = rowMap[c]
					if plant then
						if plant.trait == "Magnetique" or plant.magnetRange > 0 then
							table.insert(magnetPlants, plant)
						end
						tickPlant(state, plant, dt, weatherMod)
					end
				end
			end
		end
	end

	-- 3. Mise à jour des projectiles et collisions
	for pIdx = #state.projectiles, 1, -1 do
		local proj = state.projectiles[pIdx]
		local localY = 2.5
		local rotAngleCF = CFrame.identity
		if proj.isArc and proj.arcDuration and proj.startLocalX and proj.targetLocalX then
			local elapsed = (proj.arcElapsed or 0) + dt
			proj.arcElapsed = elapsed
			local alpha = math.clamp(elapsed / math.max(0.08, proj.arcDuration), 0, 1.35)
			proj.localX = proj.startLocalX + (proj.targetLocalX - proj.startLocalX) * alpha
			local h = proj.arcHeight or 4.5
			local y0 = proj.startLocalY or 2.8
			local baseY = y0 * (1 - math.min(alpha, 1)) + 2.2 * math.min(alpha, 1)
			localY = baseY + 4 * h * alpha * (1 - alpha)
			if proj.kind == "Dynamite" then
				rotAngleCF = CFrame.Angles(alpha * 7, alpha * 5, alpha * 11)
			end
			if localY <= 0.3 then
				-- Impact au sol : déclenche quand même l'explosion AoE (BombaBrainrot) et les synergies avant destruction
				local impactPos = (state.plot.originCFrame * CFrame.new(proj.localX, 1.0, proj.localZ)).Position
				if proj.part then
					proj.part.Position = impactPos
				end
				if proj.splashRadius > 0 then
					local isArmorPiercingGround = (proj.element == "Acide") or (proj.trait == "Perforant")
					local rSq = proj.splashRadius * proj.splashRadius
					local groundHits = {}
					for _, sz in ipairs(state.zombies) do
						local dx = sz.localX - proj.localX
						local dz = sz.localZ - proj.localZ
						if (dx * dx + dz * dz) <= rSq and (tonumber(sz.hp) or 0) > 0 then
							table.insert(groundHits, sz)
						end
					end

					local totalBlastDmg = 0
					for _, sz in ipairs(groundHits) do
						if (tonumber(sz.hp) or 0) > 0 then
							local groundRawDmg = math.round(proj.damage * 0.75)
							local groundPierce = isArmorPiercingGround
							if PlantAbilities and type(PlantAbilities.OnProjectileHit) == "function" then
								groundRawDmg, groundPierce = PlantAbilities.OnProjectileHit(
									abilityHelpers,
									state,
									proj,
									sz,
									groundRawDmg,
									groundPierce,
									weatherMod
								)
							end
							-- Re-vérifie si un ricochet AimantCristal n'a pas déjà éliminé ce zombie
							if (tonumber(sz.hp) or 0) > 0 then
								local splashDmg = ZombieMutationEngine.ComputeIncomingDamage(
									sz,
									groundRawDmg,
									proj.element,
									groundPierce
								)
								if sz.weakElement and sz.weakElement == proj.element then
									splashDmg = math.max(1, math.round(splashDmg * 1.40))
								end
								if os.clock() < (tonumber(sz.gelAmplifyUntil) or 0) then
									splashDmg = math.max(1, math.round(splashDmg * 1.20))
								end
								sz.hp -= splashDmg
								totalBlastDmg += splashDmg
								local dotMult = if PlantAbilities
										and type(PlantAbilities.GetDotDurationMultiplier) == "function"
									then PlantAbilities.GetDotDurationMultiplier(proj)
									else 1.0
								if proj.element == "Feu" and not sz.immuneBurn then
									sz.burnTimer = 3.0 * dotMult
									sz.burnDps = math.max(4, proj.damage * 0.25)
								elseif proj.element == "Gel" and not sz.immuneSlow then
									local prevSlowTimer = sz.slowTimer or 0
									local slowDur = (proj.slowDuration or 3.0) * dotMult
									local slowFac = proj.slowFactor or 0.5
									sz.slowTimer = math.max(prevSlowTimer, slowDur)
									sz.slowFactor = if prevSlowTimer > 0 and sz.slowFactor < 1
										then math.min(sz.slowFactor, slowFac)
										else slowFac
								end
								if sz.hp <= 0 then
									local killIdx = table.find(state.zombies, sz)
									if killIdx then
										killZombie(state, killIdx, proj.killBonus, weatherMod)
									end
								end
							end
						end
					end
					addJuiceDamage(state, totalBlastDmg)
					-- Émet un unique paquet "X" avec le cumul total des dégâts de zone (aucun "H" supplémentaire)
					queueCombatVFX(state, "X", impactPos, proj.color, nil, {
						e = proj.element,
						sp = proj.species,
						r = proj.splashRadius,
						d = math.round(totalBlastDmg),
					})
				end
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end
		else
			proj.localX += proj.speed * dt
			if proj.localX > plotSpawnX + 6 then
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end
		end

		-- Oriente l'avant (+X Blender -> -X glTF) des projectiles 3D Blender vers +X (les zombies)
		local customFlipCF = if proj.part:GetAttribute("IsCustomBlenderAsset") == true
			then CFrame.Angles(0, math.pi, 0)
			else CFrame.identity
		proj.part.CFrame = state.plot.originCFrame
			* CFrame.new(proj.localX, localY, proj.localZ)
			* customFlipCF
			* rotAngleCF

		local hitZombie: ZombieRuntime? = nil
		local hitIndex: number? = nil
		-- Pour les tirs en cloche, n'impacte un zombie que lorsque le projectile redescend à hauteur de cible (localY <= 4.5)
		local canCollideAtHeight = (not proj.isArc) or (localY <= 4.5)
		if canCollideAtHeight then
			local pTarget = proj.priorityTarget
			local mustWaitPriority = pTarget ~= nil
				and pTarget.hp > 0
				and pTarget.row == proj.row
				and not proj.hitSet[pTarget]
			for zIdx = #state.zombies, 1, -1 do
				local zombie = state.zombies[zIdx]
				if
					zombie.row == proj.row
					and not proj.hitSet[zombie]
					and (not mustWaitPriority or zombie == pTarget)
					and math.abs(proj.localX - zombie.localX) <= 2.4
				then
					hitZombie = zombie
					hitIndex = zIdx
					break
				end
			end
		end

		if hitZombie and hitIndex then
			proj.hitSet[hitZombie] = true

			local isArmorPiercing = (proj.element == "Acide") or (proj.trait == "Perforant")
			-- ZombieMiroir : réfléchit les tirs directs simples (traversé par cloche, Acide/Perforant ou une fois arraché par Aimant)
			if
				hitZombie.mirrorActive == true
				and (tonumber(hitZombie.mirrorReflectsLeft) or 0) > 0
				and not proj.isArc
				and not isArmorPiercing
				and proj.element ~= "Acide"
			then
				hitZombie.mirrorReflectsLeft = (tonumber(hitZombie.mirrorReflectsLeft) or 1) - 1
				queueCombatVFX(
					state,
					"S",
					proj.part.Position,
					Color3.fromRGB(164, 244, 255),
					hitZombie.mirrorReflectsLeft <= 0
				)
				queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
					t = "ZAB",
					ab = "Reflect",
					x = proj.part.Position.X,
					y = proj.part.Position.Y,
					zNum = proj.part.Position.Z,
					zModel = hitZombie.model,
				})
				queueZombieAnimAction(state, hitZombie.model, "ZReact")
				if hitZombie.mirrorReflectsLeft <= 0 then
					hitZombie.mirrorActive = false
				end
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end

			-- ZombieFumee : esquive en fumée certains tirs directs simples (annulé par Gel ou tir en cloche)
			local dodgeChance = tonumber(hitZombie.smokeDodgeChance) or 0
			local nowProj = os.clock()
			if
				dodgeChance > 0
				and not proj.isArc
				and (tonumber(hitZombie.slowTimer) or 0) <= 0
				and nowProj >= (tonumber(hitZombie.smokeDodgeUntil) or 0)
				and math.random() < dodgeChance
			then
				hitZombie.smokeDodgeUntil = nowProj + (tonumber(hitZombie.smokeDodgeCooldown) or 1.2)
				queueCombatVFX(state, "J", proj.part.Position, Color3.fromRGB(142, 132, 178))
				queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
					t = "ZAB",
					ab = "Smoke",
					x = proj.part.Position.X,
					y = proj.part.Position.Y,
					zNum = proj.part.Position.Z,
					zModel = hitZombie.model,
				})
				queueZombieAnimAction(state, hitZombie.model, "ZReact")
				continue
			end

			local rawDamage = proj.damage
			local isBrainrotCrit = false
			local critChance = (tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_CHANCE) or 0.2)
				+ (
					if weatherMod and tonumber(weatherMod.brainrotCritBonus)
						then tonumber(weatherMod.brainrotCritBonus) :: number
						else 0
				)
			if proj.element == "Brainrot" and math.random() < critChance then
				isBrainrotCrit = true
				local critMult = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_DAMAGE_MULT) or 1.75
				local critCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_CASH_BONUS) or 5
				rawDamage *= critMult
				local ownerProfile = ctx.ProfileStore.GetProfile(state.owner)
				if ownerProfile and critCash > 0 then
					ownerProfile.cash += critCash
					ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
						amount = critCash,
						position = proj.part.Position,
					})
					ctx.PushGameState(state.owner, "fast")
				end
			end

			-- Application des synergies d'impact (Pyro-Cryo, Sniper Crit, Contrôle Sonique, Aimant Cristal)
			if PlantAbilities and type(PlantAbilities.OnProjectileHit) == "function" then
				local synRaw, synPierce, synCrit = PlantAbilities.OnProjectileHit(
					abilityHelpers,
					state,
					proj,
					hitZombie,
					rawDamage,
					isArmorPiercing,
					weatherMod
				)
				rawDamage = synRaw
				isArmorPiercing = synPierce
				if synCrit then
					isBrainrotCrit = true
				end
			end

			-- Gestion du bouclier frontal (ZombieBouclier) déléguée à ZombieAbilities
			local hpDamageInput, fullyBlocked
			if ZombieAbilities and type(ZombieAbilities.OnHitShield) == "function" then
				hpDamageInput, fullyBlocked = ZombieAbilities.OnHitShield(
					abilityHelpers,
					state,
					hitZombie,
					rawDamage,
					proj.part.Position,
					isArmorPiercing,
					proj.splashRadius
				)
			else
				hpDamageInput = rawDamage
				fullyBlocked = false
			end

			local directFinalDamage = 0
			if hpDamageInput > 0 then
				local finalDamage =
					ZombieMutationEngine.ComputeIncomingDamage(hitZombie, hpDamageInput, proj.element, isArmorPiercing)
				if hitZombie.weakElement and hitZombie.weakElement == proj.element then
					finalDamage = math.max(1, math.round(finalDamage * 1.40))
				end
				if os.clock() < (tonumber(hitZombie.gelAmplifyUntil) or 0) then
					finalDamage = math.max(1, math.round(finalDamage * 1.20))
				end
				directFinalDamage = finalDamage
				hitZombie.hp -= finalDamage
				addJuiceDamage(state, finalDamage)
				if
					hitZombie.potArmorActive == true
					and not isArmorPiercing
					and (nowProj - (tonumber(hitZombie._lastClangAt) or 0)) >= 0.25
				then
					hitZombie._lastClangAt = nowProj
					queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
						t = "ZAB",
						ab = "Clang",
						x = proj.part.Position.X,
						y = proj.part.Position.Y,
						zNum = proj.part.Position.Z,
						zModel = hitZombie.model,
					})
				end
				if hitZombie.hp > 0 then
					queueZombieAnimAction(state, hitZombie.model, "ZHit")
				end
				if ZombieAbilities and type(ZombieAbilities.OnHit) == "function" then
					ZombieAbilities.OnHit(abilityHelpers, state, hitZombie)
				else
					tryTriggerSummon(state, hitZombie)
				end
			end

			if not fullyBlocked then
				local dotMult = if PlantAbilities
						and type(PlantAbilities.GetDotDurationMultiplier) == "function"
					then PlantAbilities.GetDotDurationMultiplier(proj)
					else 1.0
				if proj.element == "Feu" and not hitZombie.immuneBurn then
					hitZombie.burnTimer = 3.0 * dotMult
					hitZombie.burnDps = math.max(4, proj.damage * 0.25)
				elseif proj.element == "Gel" and not hitZombie.immuneSlow then
					local prevSlowTimer = hitZombie.slowTimer or 0
					local slowDur = (proj.slowDuration or 3.0) * dotMult
					local slowFac = proj.slowFactor or 0.5
					hitZombie.slowTimer = math.max(prevSlowTimer, slowDur)
					hitZombie.slowFactor = if prevSlowTimer > 0 and hitZombie.slowFactor < 1
						then math.min(hitZombie.slowFactor, slowFac)
						else slowFac
				end
			end

			-- Dégâts de zone (BombaBrainrot) : on cumule d'abord tous les dégâts splash avant d'émettre l'unique "X"
			if proj.splashRadius > 0 then
				local totalBlastDmg = directFinalDamage
				local rSq = proj.splashRadius * proj.splashRadius
				for sIdx = #state.zombies, 1, -1 do
					local sz = state.zombies[sIdx]
					if sz ~= hitZombie then
						local dx = sz.localX - hitZombie.localX
						local dz = sz.localZ - hitZombie.localZ
						if (dx * dx + dz * dz) <= rSq then
							local splashDmg = ZombieMutationEngine.ComputeIncomingDamage(
								sz,
								math.round(rawDamage * 0.65),
								proj.element,
								isArmorPiercing
							)
							sz.hp -= splashDmg
							totalBlastDmg += splashDmg
							addJuiceDamage(state, splashDmg)
							if sz.hp <= 0 then
								killZombie(state, sIdx, proj.killBonus, weatherMod)
							end
						end
					end
				end
				queueCombatVFX(state, "X", proj.part.Position, proj.color, nil, {
					e = proj.element,
					sp = proj.species,
					r = proj.splashRadius,
					d = math.round(totalBlastDmg),
				})
			elseif isBrainrotCrit then
				queueCombatVFX(state, "Crit", proj.part.Position, proj.color, nil, {
					e = "Brainrot",
					sp = proj.species,
					d = if directFinalDamage > 0 then math.round(directFinalDamage) else nil,
				})
			elseif not fullyBlocked then
				queueCombatVFX(state, "H", proj.part.Position, proj.color, nil, {
					e = proj.element,
					sp = proj.species,
					d = if directFinalDamage > 0 then math.round(directFinalDamage) else nil,
				})
			end

			-- Vérifier la mort du zombie principal (réindexation après d'éventuels kills de zone)
			for checkIdx = #state.zombies, 1, -1 do
				if state.zombies[checkIdx] == hitZombie and hitZombie.hp <= 0 then
					killZombie(state, checkIdx, proj.killBonus, weatherMod)
					break
				end
			end

			if proj.pierceLeft > 0 then
				proj.pierceLeft -= 1
			else
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
			end
		end
	end

	-- 4. Mise à jour des zombies (mutations, aptitudes ZombieAbilities, DoTs élémentaires, saut/morsure, déplacement)
	local function findZombieIndex(target: ZombieRuntime): number?
		for i = #state.zombies, 1, -1 do
			if state.zombies[i] == target then
				return i
			end
		end
		return nil
	end
	local hasLivingBoss = false
	local processedZombies: { [ZombieRuntime]: boolean } = {}
	local bulkParts: { BasePart } = {}
	local bulkCFrames: { CFrame } = {}
	local zIdx = #state.zombies
	while zIdx >= 1 do
		local zombie = state.zombies[zIdx]
		zIdx = math.min(zIdx - 1, #state.zombies)
		if not zombie or processedZombies[zombie] then
			continue
		end
		processedZombies[zombie] = true
		local prevZHp = zombie.hp
		ZombieMutationEngine.TickZombieMutation(zombie, dt)
		-- Rafflésia Toxique : bloque la régénération de la mutation Régénérant pendant Anti-Soin
		if os.clock() < (tonumber(zombie.antiHealUntil) or 0) and zombie.hp > prevZHp then
			zombie.hp = prevZHp
		end
		if (tonumber(zombie.stunTimer) or 0) > 0 then
			zombie.stunTimer = math.max(0, (zombie.stunTimer :: number) - dt)
		end

		if ZombieAbilities and type(ZombieAbilities.Tick) == "function" then
			if ZombieAbilities.Tick(abilityHelpers, state, zombie, dt) then
				hasLivingBoss = true
			end
		elseif zombie.typeId == "ZombieBoss" and zombie.hp > 0 then
			hasLivingBoss = true
		end

		if zombie.burnTimer > 0 then
			zombie.burnTimer -= dt
			if not zombie.immuneBurn then
				-- Accumulation fractionnaire pour respecter le vrai burnDps (indépendant des FPS serveur)
				zombie.burnAccum = (zombie.burnAccum or 0) + zombie.burnDps * dt
				if zombie.burnAccum >= 1 then
					local wholeRaw = math.floor(zombie.burnAccum)
					zombie.burnAccum -= wholeRaw
					local burnDmg = ZombieMutationEngine.ComputeIncomingDamage(zombie, wholeRaw, "Feu", false)
					zombie.hp -= burnDmg
					addJuiceDamage(state, burnDmg)
				end
			end
		else
			zombie.burnAccum = 0
		end

		if zombie.slowTimer > 0 then
			zombie.slowTimer -= dt
		end

		-- Réplication VFX Brûlure/Gel uniquement sur transition d'état (0 paquet réseau dédié)
		local nextBurning = (zombie.burnTimer > 0) and not zombie.immuneBurn
		if nextBurning ~= (zombie.isBurningAttr == true) then
			zombie.isBurningAttr = nextBurning
			if zombie.model and zombie.model.Parent then
				zombie.model:SetAttribute("IsBurning", nextBurning)
			end
		end
		local nextFrozen = (zombie.slowTimer > 0) and not zombie.immuneSlow
		if nextFrozen ~= (zombie.isFrozenAttr == true) then
			zombie.isFrozenAttr = nextFrozen
			if zombie.model and zombie.model.Parent then
				zombie.model:SetAttribute("IsFrozen", nextFrozen)
			end
		end

		if zombie.hp <= 0 then
			local liveIdx = findZombieIndex(zombie)
			if liveIdx then
				killZombie(state, liveIdx, 0, weatherMod)
				zIdx = math.min(zIdx, #state.zombies)
			end
			continue
		end

		local blockingPlant: PlantRuntime? = nil
		if not zombie.isTreasure and (not state.rowPlantCount or (state.rowPlantCount[zombie.row] or 0) > 0) then
			for c = cols, 1, -1 do
				local candidate = state.plants[zombie.row][c]
				if candidate then
					local dist = zombie.localX - candidate.localX
					if dist >= -0.4 and dist <= 2.6 then
						blockingPlant = candidate
						break
					end
				end
			end
		end

		if not zombie.isVaulting and (tonumber(zombie.stunTimer) or 0) <= 0 then
			if blockingPlant then
				local didPoleVault = ZombieAbilities ~= nil
					and type(ZombieAbilities.TryStartPoleVault) == "function"
					and ZombieAbilities.TryStartPoleVault(abilityHelpers, state, zombie, blockingPlant)
				if not didPoleVault then
					zombie.attackTimer += dt
					if zombie.attackTimer >= zombie.attackInterval then
						zombie.attackTimer = 0
						local biteDmg = math.round(zombie.biteDamage * zombie.tankMultiplier)
						if zombie.isRamming then
							biteDmg = math.round(biteDmg * 1.6)
							zombie.isRamming = false
							zombie.ramTimer = 0
						end
						local remBite = biteDmg
						if (tonumber(blockingPlant.bunkerShieldHp) or 0) > 0 then
							local absorbed = math.min(blockingPlant.bunkerShieldHp, remBite)
							blockingPlant.bunkerShieldHp -= absorbed
							remBite -= absorbed
							if blockingPlant.model and blockingPlant.model.Parent then
								blockingPlant.model:SetAttribute(
									"BunkerShieldHp",
									math.round(blockingPlant.bunkerShieldHp)
								)
							end
						end
						if remBite > 0 then
							blockingPlant.hp -= remBite
						end
						if blockingPlant.hp > 0 then
							updatePlantHpVisuals(blockingPlant)
						end
						queuePlantAnimAction(state, blockingPlant, "Hit", 1)
						queueZombieAnimAction(state, zombie.model, "ZBite")
						queueCombatVFX(state, "B", blockingPlant.worldPos, nil, nil, { z = zombie.typeId })

						local reflectRaw = if PlantAbilities
								and type(PlantAbilities.ComputeMeleeReflect) == "function"
							then PlantAbilities.ComputeMeleeReflect(abilityHelpers, state, blockingPlant, biteDmg)
							elseif blockingPlant.trait == "Epines" or blockingPlant.thornsDamage > 0 then (
								if blockingPlant.thornsDamage > 0
									then blockingPlant.thornsDamage
									else math.max(8, math.round(biteDmg * 0.65))
							)
							else 0
						if reflectRaw > 0 then
							local reflectDmg =
								ZombieMutationEngine.ComputeIncomingDamage(zombie, reflectRaw, "Neutre", false)
							zombie.hp -= reflectDmg
							addJuiceDamage(state, reflectDmg)
							local thornsWorld = (
								state.plot.originCFrame * CFrame.new(zombie.localX, 2.2, zombie.localZ)
							).Position
							queueCombatVFX(state, "T", thornsWorld, nil, nil, { d = math.round(reflectDmg) })
						end

						if blockingPlant.hp <= 0 then
							state.lostPlantValueThisWave += math.max(0, math.round(blockingPlant.cost or 0))
							removePlantFromPlot(state, blockingPlant.row, blockingPlant.col, true)
						end

						if zombie.hp <= 0 then
							local liveIdx = findZombieIndex(zombie)
							if liveIdx then
								killZombie(state, liveIdx, 0, weatherMod)
								zIdx = math.min(zIdx, #state.zombies)
							end
							continue
						end
						-- Si le zombie a déjà été tué/retiré par l'explosion ChaosBrainrot, ne pas continuer
						if not findZombieIndex(zombie) then
							continue
						end
						tryTriggerSummon(state, zombie)
					end
				end
			elseif not zombie.isLobPaused then
				local speedMult = if zombie.slowTimer > 0 and not zombie.immuneSlow then zombie.slowFactor else 1
				local weatherSpeedMult = if weatherMod and tonumber(weatherMod.zombieSpeedMult)
					then tonumber(weatherMod.zombieSpeedMult) :: number
					else 1.0
				local ramMult = if zombie.isRamming then (tonumber(zombie.ramSpeedMult) or 2.1) else 1.0
				local drumMult = if os.clock() < (tonumber(zombie.drumBuffUntil) or 0)
					then math.clamp(tonumber(zombie.drumBuffMult) or 1.28, 1.0, 1.40)
					else 1.0
				zombie.localX -= zombie.speed * speedMult * weatherSpeedMult * ramMult * drumMult * dt
			end
		end

		if zombie.localX <= plotBreachX then
			if state.isBenchmarkPlot then
				zombie.localX = plotSpawnX
				zombie.lastRenderX = zombie.localX
				zombie.lastRenderY = zombie.yOffset
				zombie.lastRenderZ = zombie.localZ
				zombie.model:PivotTo(state.plot.originCFrame * CFrame.new(zombie.localX, zombie.yOffset, zombie.localZ))
				continue
			end
			if zombie.model and zombie.model.Parent then
				zombie.model:Destroy()
			end
			local liveIdx = findZombieIndex(zombie)
			if liveIdx then
				table.remove(state.zombies, liveIdx)
				zIdx = math.min(zIdx, #state.zombies)
			end
			if zombie.isTreasure then
				-- Le Zombie Trésor fuit sans endommager la maison
				ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
					message = "💨 Le Zombie Trésor s'est enfui !",
					color = Color3.fromRGB(255, 200, 85),
				})
				continue
			end
			state.houseHp = math.max(0, state.houseHp - 1)
			ctx.Remotes.VisualFX:FireClient(state.owner, "HouseHit", {
				zombieType = tostring(zombie.typeId or "ZombieBasique"),
				position = (state.plot.originCFrame * CFrame.new(zombie.localX, 2.0, zombie.localZ)).Position,
			})

			if state.houseHp <= 0 then
				state.gameOver = true
				state.waveActive = false
				state.autoWaveCountdown = 0
				state.bossBarSyncTimer = 0
				resetAllPlantsJuiceBoost(state)
				setPlotWaveActiveAttr(state, false)
				if ctx.WeatherEventService then
					ctx.WeatherEventService.ClearPlotWeather(state)
				end
				for _, z in ipairs(state.zombies) do
					if z.model and z.model.Parent then
						z.model:Destroy()
					end
				end
				table.clear(state.zombies)
				for _, p in ipairs(state.projectiles) do
					if p.part and p.part.Parent then
						p.part:Destroy()
					end
				end
				table.clear(state.projectiles)
				table.clear(state.spawnQueue)

				-- Construction du bilan pédagogique de défaite pour GameOverUI
				local survivingPlants = 0
				for r = 1, rows do
					for c = 1, cols do
						if state.plants[r][c] ~= nil then
							survivingPlants += 1
						end
					end
				end

				local killerId = tostring(zombie.typeId or "ZombieBasique")
				local killerCfg = GameConfig.ZOMBIES and GameConfig.ZOMBIES[killerId]
				local killerName = if killerCfg and killerCfg.name then tostring(killerCfg.name) else killerId
				local activeMuts = if type(state.activeMutations) == "table"
					then table.clone(state.activeMutations)
					else {}

				local ARCHETYPE_DEFEAT_TIPS: { [string]: string } = {
					ZombieConeTriple = "Astuce : Pose un 2e tireur ou greffe des membres Cactus pour abattre le Cône ×3.",
					ZombieBouclier = "Astuce : Utilise l'élément Acide ou le trait Perforant pour traverser son bouclier !",
					ZombieSprinter = "Astuce : Place une Noix GigaChad devant ou utilise le Gel pour freiner le Sprinter.",
					ZombieVRGlitch = "Astuce : Garde un tireur en ligne arrière et ralentis-le avec le Gel !",
					ZombieInvoqueur = "Astuce : Concentre ton DPS ou utilise des dégâts de zone contre ses Mini-Zombies.",
					ZombieBoss = "Astuce : Combine Gel + Acide/Perforant au Labo et une Noix GigaChad devant le Boss !",
				}
				local counterSpec = if type(GameConfig.GetZombieCounterAdvice) == "function"
					then GameConfig.GetZombieCounterAdvice(killerId, activeMuts)
					else {
						speciesId = "PistoSigma",
						organSlot = "Limbs",
						element = nil,
						reasonText = "Pose des tireurs à l'arrière et un tank devant tes plantes.",
					}
				local counterTip = if #activeMuts > 0
					then ZombieMutationEngine.GetCounterTip(activeMuts)
					else (ARCHETYPE_DEFEAT_TIPS[killerId] or ("Astuce : " .. tostring(counterSpec.reasonText or "")))

				local lostPlantValue = math.max(0, math.round(state.lostPlantValueThisWave or 0))
				local refundCash = math.round(lostPlantValue * 0.5)
				local floorCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.STARTING_CASH)
					or tonumber(GameConfig.STARTING_CASH)
					or 75

				state.lastDefeatInfo = {
					wave = math.max(1, state.wave),
					killerId = killerId,
					killerName = killerName,
					mutations = activeMuts,
					counterTip = counterTip,
					counterSpec = counterSpec,
					lostPlantValue = lostPlantValue,
					survivingPlants = survivingPlants,
					refundCash = refundCash,
					retryFloorCash = floorCash,
				}

				if (ctx.Remotes :: any).BossBarUpdate then
					(ctx.Remotes :: any).BossBarUpdate:FireClient(state.owner, { active = false })
				end
				ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
				ctx.Remotes.VisualFX:FireClient(state.owner, "GameOver", state.lastDefeatInfo)
				ctx.PushGameState(state.owner)
				return
			end
			ctx.PushGameState(state.owner, "fast")
			continue
		end

		if
			zombie.localX ~= zombie.lastRenderX
			or zombie.yOffset ~= zombie.lastRenderY
			or zombie.localZ ~= zombie.lastRenderZ
		then
			zombie.lastRenderX = zombie.localX
			zombie.lastRenderY = zombie.yOffset
			zombie.lastRenderZ = zombie.localZ
			local targetWorldCF = state.plot.originCFrame * CFrame.new(zombie.localX, zombie.yOffset, zombie.localZ)
			if
				zombie.canBulkMove
				and zombie.primaryPartRef
				and zombie.primaryPartRef.Parent
				and zombie.primaryRelCF
			then
				table.insert(bulkParts, zombie.primaryPartRef)
				table.insert(bulkCFrames, targetWorldCF * zombie.primaryRelCF)
			elseif zombie.model and zombie.model.Parent then
				zombie.model:PivotTo(targetWorldCF)
			end
		end
	end
	if #bulkParts > 0 then
		Workspace:BulkMoveTo(bulkParts, bulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end

	-- Synchronisation temps réel de la barre de PV Boss
	if hasLivingBoss and ctx.BossService then
		state.bossBarSyncTimer += dt
		if state.bossBarSyncTimer >= 0.25 then
			state.bossBarSyncTimer = 0
			ctx.Remotes.VisualFX:FireClient(
				state.owner,
				"BossBarUpdate",
				ctx.BossService.BuildBossBarPayload(state) or { active = false }
			)
		end
	elseif state.bossBarSyncTimer ~= 0 then
		state.bossBarSyncTimer = 0
	end

	-- 5. Mise à jour des orbes de BrainCash (aimantation logique, plantes Magnétiques & secours)
	local char = state.owner.Character
	local rootPart = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	local suppressOrbNet = state.isBenchmarkPlot == true
	for oIdx = #state.orbs, 1, -1 do
		local orb = state.orbs[oIdx]
		if not orb.part or not orb.part.Parent then
			table.remove(state.orbs, oIdx)
			continue
		end

		orb.lifeTimer -= dt
		if orb.isSoftHarvest == true and orb.lifeTimer <= 1.0 then
			collectOrb(state, oIdx, suppressOrbNet)
			continue
		end
		if orb.lifeTimer <= 0 then
			orb.part:Destroy()
			table.remove(state.orbs, oIdx)
			continue
		end

		local dist = if rootPart then (rootPart.Position - orb.part.Position).Magnitude else math.huge
		if dist <= ORB_COLLECT_RADIUS then
			collectOrb(state, oIdx, suppressOrbNet)
			continue
		end

		if orb.attracting then
			orb.attractTimer = (orb.attractTimer or 0) - dt
			if (orb.attractTimer :: number) <= 0 then
				collectOrb(state, oIdx, suppressOrbNet)
			end
			continue
		end

		if dist <= ORB_MAGNET_RADIUS then
			orb.attracting = true
			orb.attractTimer = 0.40
			orb.part:SetAttribute("Magnetizing", true)
		else
			for _, magPlant in ipairs(magnetPlants) do
				local range = if magPlant.magnetRange > 0 then magPlant.magnetRange else 24
				local dx = magPlant.localX - orb.localX
				local dz = magPlant.localZ - orb.localZ
				if (dx * dx + dz * dz) <= (range * range) then
					orb.attracting = true
					orb.attractTimer = 0.40
					orb.part:SetAttribute("Magnetizing", true)
					break
				end
			end
		end
	end

	-- 6. Vérification de fin de vague
	if state.waveActive and #state.spawnQueue == 0 and #state.zombies == 0 then
		state.waveActive = false
		state.freeMovesUsedThisInterwave = 0
		setPlotWaveActiveAttr(state, false)
		state.bossBarSyncTimer = 0
		local hadWeather = ctx.WeatherEventService ~= nil
			and ctx.WeatherEventService.GetPlotWeatherPayload(state) ~= nil
		if ctx.WeatherEventService then
			ctx.WeatherEventService.ClearPlotWeather(state)
		end
		ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
		local waveClearOrbCash = 0
		for oIdx = #state.orbs, 1, -1 do
			waveClearOrbCash += collectOrb(state, oIdx, true)
		end
		if waveClearOrbCash > 0 then
			ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
				amount = waveClearOrbCash,
				position = (state.plot.originCFrame * CFrame.new(0, 4, 0)).Position,
			})
		end

		local rawBonus = if state.clearBonus > 0
			then state.clearBonus
			elseif type(GameConfig.GetWaveClearBonus) == "function" then GameConfig.GetWaveClearBonus(state.wave)
			else (35 + state.wave * 15)
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		local bonus = if profile then ctx.QuestService.ApplyCodexCashBonus(profile, rawBonus) else rawBonus
		local partsGain = if type(GameConfig.GetWaveOrganPartsReward) == "function"
			then math.max(0, math.floor(tonumber(GameConfig.GetWaveOrganPartsReward(state.wave, hadWeather)) or 0))
			else 0
		if profile then
			profile.cash += bonus
			if partsGain > 0 then
				profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + partsGain
			end
			if state.wave > profile.bestWave then
				profile.bestWave = state.wave
				if ctx.QuestService and type(ctx.QuestService.MarkDirty) == "function" then
					ctx.QuestService.MarkDirty(state.owner, "both")
				end
			end
			ctx.UpdatePlayerPlotSign(state.owner)
			ctx.QuestService.RecordQuestProgress(state.owner, "WaveCleared", state.wave)
			if type(ctx.OnTutorialEvent) == "function" then
				ctx.OnTutorialEvent(state.owner, "WaveCleared", { wave = state.wave })
			end
			if ctx.LeaderboardService then
				ctx.LeaderboardService.OnPlayerScoreChanged(state.owner, profile.bestWave, profile.cash, false)
			end
			if
				profile.autoWaveEnabled == true
				and profile.bestWave >= 3
				and (not ctx.BossService or not ctx.BossService.HasPendingChest(state.owner))
			then
				state.autoWaveCountdown = 3.5
			end
		end

		ctx.Remotes.VisualFX:FireClient(state.owner, "WaveCleared", {
			wave = state.wave,
			bonus = bonus,
			organParts = partsGain,
		})
		addJuiceGauge(state, getJuiceConfig().gainPerWaveClear, true)
		if profile and type((CombatEngine :: any).ApplyDewBetweenWaves) == "function" then
			(CombatEngine :: any).ApplyDewBetweenWaves(state, profile)
		end
		if ctx and type(ctx.OnPlotArmyChanged) == "function" and state.owner then
			ctx.OnPlotArmyChanged(state.owner, CombatEngine.BuildPlotArmySnapshot(state))
		end
		ctx.PushGameState(state.owner)
	elseif not state.waveActive and not state.gameOver and state.autoWaveCountdown > 0 then
		local profile = ctx.ProfileStore.GetProfile(state.owner)
		if
			not profile
			or profile.autoWaveEnabled ~= true
			or profile.bestWave < 3
			or (ctx.BossService and ctx.BossService.HasPendingChest(state.owner))
		then
			state.autoWaveCountdown = 0
		else
			state.autoWaveCountdown -= dt
			if state.autoWaveCountdown <= 0 then
				state.autoWaveCountdown = 0
				startNextWaveForState(state, profile)
			end
		end
	end
end

-- ============================================================================
-- API publique exportée : gestion des états de parcelle et boucle Heartbeat
-- ============================================================================

--[[
	Crée et enregistre un nouvel état d'exécution pour la parcelle d'un joueur.
]]
function CombatEngine.CreatePlotRuntimeState(player: Player, plot: { [string]: any }): PlotRuntimeState
	local rows = getGridRows()
	local plantsGrid: { { PlantRuntime? } } = {}
	local rowPlantCount: { number } = {}
	local rowZombieCount: { number } = {}
	for r = 1, rows do
		plantsGrid[r] = {}
		rowPlantCount[r] = 0
		rowZombieCount[r] = 0
	end

	local maxHouseHp = tonumber(ctx.GameConfig and ctx.GameConfig.MAX_HOUSE_HP) or 5

	local state: PlotRuntimeState = {
		plotId = plot.id,
		plot = plot,
		owner = player,
		plants = plantsGrid,
		rowPlantCount = rowPlantCount,
		rowZombieCount = rowZombieCount,
		zombies = {},
		projectiles = {},
		orbs = {},
		houseHp = maxHouseHp,
		maxHouseHp = maxHouseHp,
		wave = 0,
		waveActive = false,
		gameOver = false,
		clearBonus = 0,
		hpMultiplier = 1,
		spawnQueue = {},
		spawnTimer = 0,
		activeMutations = {},
		mutationSummary = "",
		defenseHistory = {},
		ambientOrbTimer = 0,
		autoWaveCountdown = 0,
		bossBarSyncTimer = 0,
		lostPlantValueThisWave = 0,
		lastDefeatInfo = nil,
		activeWeatherId = nil,
		pendingWeatherId = nil,
		lastWaveActiveAttr = false,
		freeMovesUsedThisInterwave = 0,
		seedCooldownUntil = {},
		juiceGauge = 0,
		juiceDmgAccum = 0,
		lastJuiceGaugeSyncClock = 0,
		lastSyncedJuiceGauge = 0,
		ronceRageUntil = 0,
	}

	if typeof(plot.model) == "Instance" then
		plot.model:SetAttribute("WaveActive", false)
	end

	plotStates[plot.id] = state
	return state
end

--[[
	Retourne l'état d'exécution actif pour un identifiant de parcelle donné.
]]
function CombatEngine.GetPlotState(plotId: number): PlotRuntimeState?
	return plotStates[plotId]
end

--[[
	Nettoie toutes les entités dynamiques (plantes, zombies, projectiles, orbes)
	et réinitialise les compteurs de vague d'une parcelle.
]]
function CombatEngine.ClearPlotRuntime(state: PlotRuntimeState)
	if ctx.WeatherEventService then
		ctx.WeatherEventService.ClearPlotWeather(state)
	end
	local rows = getGridRows()
	local cols = getGridCols()
	for r = 1, rows do
		for c = 1, cols do
			removePlantFromPlot(state, r, c)
		end
		if state.rowPlantCount then
			state.rowPlantCount[r] = 0
		end
		if state.rowZombieCount then
			state.rowZombieCount[r] = 0
		end
	end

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

	for _, orb in ipairs(state.orbs) do
		if orb.part and orb.part.Parent then
			orb.part:Destroy()
		end
	end
	table.clear(state.orbs)

	table.clear(state.spawnQueue)
	state.waveActive = false
	state.freeMovesUsedThisInterwave = 0
	table.clear(state.seedCooldownUntil)
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = 0
	resetAllPlantsJuiceBoost(state)
	state.ronceRageUntil = 0
	setPlotWaveActiveAttr(state, false)
	state.spawnTimer = 0
	state.activeMutations = {}
	state.mutationSummary = ""
end

--[[
	Réinitialise intégralement l'état combat d'une parcelle lors d'un Prestige (Rebirth) :
	détruit plantes, zombies, projectiles et orbes, remet la vague à 0 et restaure la maison.
]]
function CombatEngine.ResetPlotForRebirth(plotId: number)
	local state = plotStates[plotId]
	if not state then
		return
	end
	CombatEngine.ClearPlotRuntime(state)
	table.clear(state.defenseHistory)
	state.wave = 0
	state.waveActive = false
	state.freeMovesUsedThisInterwave = 0
	table.clear(state.seedCooldownUntil)
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = 0
	resetAllPlantsJuiceBoost(state)
	state.ronceRageUntil = 0
	setPlotWaveActiveAttr(state, false)
	state.gameOver = false
	state.clearBonus = 0
	state.hpMultiplier = 1
	state.autoWaveCountdown = 0
	state.bossBarSyncTimer = 0
	state.lostPlantValueThisWave = 0
	state.lastDefeatInfo = nil
	state.houseHp = state.maxHouseHp
	state.activeMutations = {}
	state.mutationSummary = ""
	if state.owner and state.owner.Parent then
		ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
		ctx.ProfileStore.SyncLeaderstats(state.owner, 0)
	end
end

--[[
	Construit l'aperçu de la prochaine vague (composition, menace mutation et contre)
	en tenant compte de la défense actuelle et de l'historique glissant.
]]
function CombatEngine.BuildNextWavePreview(state: PlotRuntimeState): { [string]: any }
	return ctx.ZombieMutationEngine.BuildNextWavePreview(
		state.wave + 1,
		state.plants,
		state.defenseHistory,
		ctx.GameConfig
	)
end

--[[
	Synergie outil (Étape 19) : applique gratuitement l'état Arrosée à toutes
	les plantes placées sur la parcelle pendant `duration` secondes.
]]
function CombatEngine.ApplyFreeWateringToPlot(state: PlotRuntimeState, duration: number?): number
	local dur = tonumber(duration) or 60
	local now = os.clock()
	local count = 0
	local rows = getGridRows()
	local cols = getGridCols()
	for r = 1, rows do
		for c = 1, cols do
			local plant = state.plants[r][c]
			if plant then
				plant.wateredUntil = math.max(plant.wateredUntil, now + dur)
				plant.waterBoostAppliedThisCycle = false
				plant.isWateredVisual = true
				updatePlantToolVisuals(plant, now)
				local tile = getPlotTileInstance(state.plot, r, c)
				if tile then
					tile:SetAttribute("Watered", true)
				end
				count += 1
			end
		end
	end
	return count
end

--[[
	Applique automatiquement la Rosée stockée (`profile.weedProgress.dew`, max 3)
	entre les vagues sur les plantes ayant besoin d'eau ou de soin léger.
]]
function CombatEngine.ApplyDewBetweenWaves(state: PlotRuntimeState?, profile: { [string]: any }?): number
	if not state or state.waveActive or state.gameOver or type(profile) ~= "table" then
		return 0
	end
	local wp = profile.weedProgress
	if type(wp) ~= "table" or (tonumber(wp.dew) or 0) <= 0 then
		return 0
	end

	local now = os.clock()
	local rows = getGridRows()
	local cols = getGridCols()
	local applied = 0
	while (tonumber(wp.dew) or 0) > 0 do
		local bestPlant: PlantRuntime? = nil
		local bestScore = -1
		for r = 1, rows do
			for c = 1, cols do
				local plant = state.plants[r][c]
				if plant and plant.hp > 0 then
					local needWater = now >= plant.wateredUntil
					local missingRatio = (plant.maxHp - plant.hp) / math.max(1, plant.maxHp)
					if needWater or missingRatio > 0 then
						local score = (if missingRatio > 0 then 2 + missingRatio else 0) + (if needWater then 1 else 0)
						if score > bestScore then
							bestScore = score
							bestPlant = plant
						end
					end
				end
			end
		end

		if not bestPlant then
			break
		end
		wp.dew = math.max(0, math.floor(tonumber(wp.dew) or 0) - 1)
		bestPlant.wateredUntil = math.max(bestPlant.wateredUntil, now + 20)
		bestPlant.waterBoostAppliedThisCycle = false
		bestPlant.isWateredVisual = true
		bestPlant.hp = math.min(bestPlant.maxHp, bestPlant.hp + math.max(8, math.round(bestPlant.maxHp * 0.12)))
		updatePlantToolVisuals(bestPlant, now)
		updatePlantStatusGui(bestPlant, now)
		local tile = getPlotTileInstance(state.plot, bestPlant.row, bestPlant.col)
		if tile then
			tile:SetAttribute("Watered", true)
		end
		applied += 1
	end

	if applied > 0 and state.owner and state.owner.Parent then
		ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
			message = string.format("💧 %d× Rosée appliquée : plantes arrosées (20 s) & soignées !", applied),
			color = Color3.fromRGB(106, 230, 255),
			sound = "Water",
		})
	end
	return applied
end

--[[
	Point d'entrée utilitaire pour faire apparaître un archétype sur une parcelle
	(utilisé notamment par les hooks de test Studio).
]]
function CombatEngine.SpawnZombieForPlot(
	state: PlotRuntimeState,
	typeId: string,
	forcedRow: number?,
	forcedLocalX: number?,
	customMaxHp: number?,
	skipMutations: boolean?,
	scaleOverride: number?
): ZombieRuntime?
	return spawnZombieForPlot(state, typeId, forcedRow, forcedLocalX, customMaxHp, skipMutations, scaleOverride)
end

--[[
	Nettoie et supprime l'état d'exécution d'une parcelle (lors de la déconnexion
	du propriétaire ou de la libération de la parcelle).
]]
function CombatEngine.RemovePlotState(plotId: number)
	local state = plotStates[plotId]
	if state then
		CombatEngine.ClearPlotRuntime(state)
		plotStates[plotId] = nil
	end
end

--[[
	Retourne la table des états d'exécution de toutes les parcelles actives.
]]
function CombatEngine.GetAllPlotStates(): { [number]: PlotRuntimeState }
	return plotStates
end

--[[
	Retourne la table des cooldowns de plantation encore actifs (`{ [seedKey]: expiryServerTime }`)
	en purgeant les entrées expirées pour éviter toute croissance mémoire non bornée.
]]
function CombatEngine.GetSeedCooldownsPayload(state: PlotRuntimeState): { [string]: number }
	local result: { [string]: number } = {}
	if not state or type(state.seedCooldownUntil) ~= "table" then
		return result
	end
	local nowServer = Workspace:GetServerTimeNow()
	for k, expiry in pairs(state.seedCooldownUntil) do
		if type(expiry) == "number" and expiry > nowServer then
			result[k] = expiry
		else
			state.seedCooldownUntil[k] = nil
		end
	end
	return result
end

--[[
	Construit le snapshot compact de l'armée vivante posée sur une parcelle (cap 45)
	pour alimenter `ProfileStore.savedPlotArmy` et la Récolte Hors-Ligne.
]]
function CombatEngine.BuildPlotArmySnapshot(state: PlotRuntimeState?): { any }
	local out: { any } = {}
	if not state or type(state.plants) ~= "table" then
		return out
	end
	local rows = getGridRows()
	local cols = getGridCols()
	for r = 1, rows do
		local rowList = state.plants[r]
		if type(rowList) == "table" then
			for c = 1, cols do
				local plant = rowList[c]
				if plant and plant.hp > 0 then
					local organsCopy: { [string]: string } = {}
					if type(plant.organs) == "table" then
						for slot, sp in pairs(plant.organs) do
							organsCopy[slot] = sp
						end
					end
					table.insert(out, {
						p = plant.plantId,
						s = plant.secondaryId,
						o = organsCopy,
						r = plant.rarity or "Commun",
						e = plant.element or "Neutre",
						c = plant.category or "BrainrotCore",
						u = math.max(0, math.floor(tonumber(plant.localUpgrades) or 0)),
					})
					if #out >= 45 then
						return out
					end
				end
			end
		end
	end
	return out
end

local function notifyPlotArmyChanged(state: PlotRuntimeState?)
	if not state or not state.owner or not ctx or type(ctx.OnPlotArmyChanged) ~= "function" then
		return
	end
	ctx.OnPlotArmyChanged(state.owner, CombatEngine.BuildPlotArmySnapshot(state))
end

--[[
	Déclenche le « Coup de Jus / Survoltage » (4,0 s) sur une plante vivante.
	Exige `state.juiceGauge >= 100`, une vague en cours, et une plante non déjà survoltée.
]]
function CombatEngine.TriggerJuiceBoost(
	player: Player,
	plot: { [string]: any },
	row: number,
	col: number
): (boolean, string?)
	local state = if plot then plotStates[plot.id] else nil
	if not state or state.owner ~= player or state.gameOver then
		return false, "Parcelle indisponible."
	end
	if not state.waveActive then
		return false, "⚡ Lance une vague pour activer le Coup de Jus !"
	end
	local jc = getJuiceConfig()
	if (state.juiceGauge or 0) < jc.gaugeMax then
		return false, "⚡ Jauge de Coup de Jus pas encore pleine !"
	end

	local rows = getGridRows()
	local cols = getGridCols()
	if row < 1 or row > rows or col < 1 or col > cols then
		return false, "Tuile invalide."
	end
	local plant = state.plants[row][col]
	if not plant or plant.hp <= 0 then
		return false, "Aucune plante vivante sur cette tuile !"
	end

	local now = os.clock()
	if PlantAbilities and type(PlantAbilities.IsJuiceBoostActive) == "function" then
		if PlantAbilities.IsJuiceBoostActive(plant, now) then
			return false, "⚡ Cette plante est déjà en Survoltage !"
		end
	elseif (tonumber(plant.juiceBoostUntil) or 0) > now then
		return false, "⚡ Cette plante est déjà en Survoltage !"
	end

	local dur = jc.durationSec
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = now
	plant.juiceBoostUntil = now + dur
	plant.isJuiceBoostAttr = true
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("IsJuiceBoosted", true)
	end

	local pos = plant.worldPos or (state.plot.originCFrame * CFrame.new(plant.localX, 2.5, plant.localZ)).Position
	queueCombatVFX(state, "JB", pos, Color3.fromRGB(255, 224, 70), nil, {
		t = "JB",
		x = pos.X,
		y = pos.Y,
		zNum = pos.Z,
		species = plant.plantId,
		elem = plant.element,
		pModel = plant.model,
	})
	queuePlantAnimAction(state, plant, "JB", 1)

	local profile = if ctx and ctx.ProfileStore then ctx.ProfileStore.GetProfile(player) else nil
	if profile and type(profile.stats) == "table" then
		profile.stats.juiceBoostsUsed = (tonumber(profile.stats.juiceBoostsUsed) or 0) + 1
	end
	if ctx and ctx.QuestService and type(ctx.QuestService.RecordQuestProgress) == "function" then
		ctx.QuestService.RecordQuestProgress(player, "JuiceBoost", 1)
	end

	if ctx and type(ctx.PushGameState) == "function" then
		ctx.PushGameState(player, "fast")
	end
	return true, nil
end

--[[
	Déplace gratuitement 1 plante vivante entre deux vagues (`fromRow, fromCol` -> `toRow, toCol`)
	en préservant intégralement son modèle 3D, ses PV, son ADN, ses organes, ses améliorations
	locales, ses charges d'engrais, son arrosage, sa barre d'état et `GrowDone = true`.
]]
function CombatEngine.MovePlantOnPlot(
	plot: { [string]: any },
	fromRow: number,
	fromCol: number,
	toRow: number,
	toCol: number
): (boolean, string)
	if type(plot) ~= "table" or type(plot.id) ~= "number" then
		return false, "Parcelle introuvable."
	end
	local state = plotStates[plot.id]
	if not state or state.gameOver then
		return false, "Impossible de déplacer une plante maintenant."
	end
	if state.waveActive then
		return false, "⚔️ Déplacement disponible uniquement entre les vagues !"
	end
	if (state.freeMovesUsedThisInterwave or 0) >= MAX_FREE_MOVES_PER_INTERWAVE then
		return false, "🔄 Tu as déjà utilisé ton déplacement gratuit pour cet inter-vague !"
	end

	local rows = getGridRows()
	local cols = getGridCols()
	if
		fromRow < 1
		or fromRow > rows
		or fromCol < 1
		or fromCol > cols
		or toRow < 1
		or toRow > rows
		or toCol < 1
		or toCol > cols
	then
		return false, "Coordonnées de case invalides."
	end
	if fromRow == toRow and fromCol == toCol then
		return false, "Sélectionne une autre case libre."
	end

	local profile = ctx.ProfileStore.GetProfile(state.owner)
	if not profile then
		return false, "Profil introuvable."
	end

	local plant = state.plants[fromRow] and state.plants[fromRow][fromCol]
	if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
		return false, "Aucune plante vivante sur la case source."
	end
	if state.plants[toRow][toCol] ~= nil then
		return false, "La case de destination est déjà occupée !"
	end

	local unlockedTier = tonumber(profile.unlockedParcelTier) or 1
	if
		ctx.GameConfig.GRID.IsRowUnlocked(toRow, unlockedTier) ~= true
		or ctx.GameConfig.GRID.GetZoneTier(toRow, toCol) > unlockedTier
	then
		return false, "🔒 Cette case n'est pas encore débloquée !"
	end

	local destTile = getPlotTileInstance(state.plot, toRow, toCol)
	if not destTile or destTile:GetAttribute("Unlocked") ~= true then
		return false, "🔒 Cette case n'est pas encore débloquée !"
	end

	local destTileCF = ctx.GameConfig.GRID.GetTileWorldCFrame(state.plot.originCFrame, toRow, toCol)
	local newLocalPos = state.plot.originCFrame:ToObjectSpace(destTileCF).Position
	local newWorldPos = destTileCF.Position

	-- Interrompt proprement un éventuel tween de pousse en cours sans réinitialiser la croissance
	local nextMoveSeq = (tonumber(plant.model:GetAttribute("MoveSeq")) or 0) + 1
	plant.model:SetAttribute("MoveSeq", nextMoveSeq)
	plant.model:SetAttribute("GrowDone", true)
	if math.abs(plant.model:GetScale() - 1.0) > 0.005 then
		plant.model:ScaleTo(1.0)
	end

	-- Déplacement exact via PivotTo (minY = 0 sur la surface de la tuile cible)
	plant.model:PivotTo(destTileCF)
	plant.model:SetAttribute("WorldPos", newWorldPos)

	-- Mise à jour des références grille et des champs d'exécution (préserve PV, ADN, organes, upgrades, outils)
	state.plants[fromRow][fromCol] = nil
	state.plants[toRow][toCol] = plant
	if fromRow ~= toRow and state.rowPlantCount then
		state.rowPlantCount[fromRow] = math.max(0, (state.rowPlantCount[fromRow] or 0) - 1)
		state.rowPlantCount[toRow] = (state.rowPlantCount[toRow] or 0) + 1
	end
	plant.row = toRow
	plant.col = toCol
	plant.localX = newLocalPos.X
	plant.localZ = newLocalPos.Z
	plant.worldPos = newWorldPos
	plant.cachedFireProfile = nil
	plant.cachedMuzzleOffsets = nil
	plant.cachedMuzzleGrowVerified = false
	-- Réinitialise la flaque glissante (BananeGlissade) afin qu'elle ne reste pas sur l'ancienne case
	plant.hasSlipPuddle = false
	plant.slipLocalX = nil

	local fromTile = getPlotTileInstance(state.plot, fromRow, fromCol)
	if fromTile then
		fromTile:SetAttribute("Occupied", false)
		fromTile:SetAttribute("PlantId", "")
		fromTile:SetAttribute("HarvestReady", false)
		fromTile:SetAttribute("Watered", false)
		fromTile:SetAttribute("Stunned", false)
		fromTile:SetAttribute("FertilizerCharges", 0)
		fromTile:SetAttribute("HarvestProgress", 0)
	end

	local nowClock = os.clock()
	destTile:SetAttribute("Occupied", true)
	destTile:SetAttribute("PlantId", plant.plantId)
	destTile:SetAttribute("HarvestReady", plant.harvestReady)
	destTile:SetAttribute("Watered", nowClock < plant.wateredUntil)
	destTile:SetAttribute("Stunned", plant.stunTimer > 0)
	destTile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	destTile:SetAttribute("HarvestProgress", plant.lastProgressAttr)

	if plant.harvestPrompt and plant.harvestPrompt.Parent then
		local strayPrompt = destTile:FindFirstChild("HarvestPrompt")
		if strayPrompt and strayPrompt ~= plant.harvestPrompt and strayPrompt:IsA("ProximityPrompt") then
			strayPrompt:Destroy()
		end
		plant.harvestPrompt.Parent = destTile
	end

	if state.owner and state.owner.Parent then
		ctx.Remotes.InspectPlant:FireClient(state.owner, {
			closed = true,
			plotId = state.plotId,
			row = fromRow,
			col = fromCol,
		})
	end

	state.freeMovesUsedThisInterwave = (state.freeMovesUsedThisInterwave or 0) + 1
	notifyPlotArmyChanged(state)
	queuePlantAnimAction(state, plant, "Move", 1)

	-- Diffuse l'événement aux clients à proximité (<= 95 st) pour rafraîchir le cache worldPos & l'AudioEmitter
	local originPos = state.plot.originCFrame.Position
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local inRange = hrp and hrp:IsA("BasePart") and (hrp.Position - originPos).Magnitude <= ANIM_PROXIMITY_STUDS
		if p == state.owner or inRange then
			ctx.Remotes.VisualFX:FireClient(p, "PlantMoved", {
				model = plant.model,
				worldPos = newWorldPos,
				position = newWorldPos,
				plotId = state.plotId,
				fromRow = fromRow,
				fromCol = fromCol,
				toRow = toRow,
				toCol = toCol,
			})
		end
	end

	return true, string.format("🔄 %s déplacée !", plant.displayName)
end

--[[
	Démarre la boucle Heartbeat sur l'ensemble des 20 parcelles actives.
	Chaque parcelle est exécutée dans un `pcall` afin qu'une erreur isolée
	ne bloque jamais les autres joueurs.
]]
function CombatEngine.StartHeartbeatLoop(): RBXScriptConnection
	return RunService.Heartbeat:Connect(function(dt: number)
		local t0 = os.clock()
		local clampedDt = math.min(dt, 0.1)
		for _, state in pairs(plotStates) do
			if state.isBenchmarkPlot == true or (state.owner and state.owner.Parent) then
				local ok, err = pcall(tickPlot, state, clampedDt)
				if not ok then
					warn(
						string.format(
							"[CombatEngine] Erreur Heartbeat sur la parcelle %s : %s",
							tostring(state.plotId),
							tostring(err)
						)
					)
				end
			end
		end
		local nowClock = os.clock()
		flushPlantAnimBatches(nowClock)
		flushCombatVFXBatches(nowClock)
		lastHeartbeatTickMs = (os.clock() - t0) * 1000
		if heartbeatSampleSink then
			table.insert(heartbeatSampleSink, lastHeartbeatTickMs)
		end
	end)
end

--[[
	Stress-test Studio-only (Étape 31) : peuple les 20 parcelles simultanément
	(6 plantes + 4 zombies actifs par parcelle = 120 plantes, 80 zombies)
	afin de mesurer le coût réel du Heartbeat serveur (cible < 8 ms) et le
	Distance Culling client (> 90 st), puis nettoie intégralement les parcelles simulées.
]]
function CombatEngine.Run20PlotStressBenchmark(durationSec: number?): { [string]: any }
	if not RunService:IsStudio() then
		return { ok = false, reason = "StudioOnly" }
	end

	local simDuration = math.clamp(tonumber(durationSec) or 4.0, 1.0, 15.0)
	local realOwner = Players:GetPlayers()[1]
	if not realOwner then
		return { ok = false, reason = "NoPlayer" }
	end

	local gw = Workspace:FindFirstChild("GameWorld")
	local plotsFolder = if gw then gw:FindFirstChild("Plots") else nil
	if not plotsFolder or not plotsFolder:IsA("Folder") then
		return { ok = false, reason = "NoPlotsFolder" }
	end
	local ServerScriptService = game:GetService("ServerScriptService")
	local WorldBuilder: any = (require :: any)(ServerScriptService:WaitForChild("Modules"):WaitForChild("WorldBuilder"))

	local syntheticEntries: { { plotId: number, model: Model } } = {}
	local roster =
		{ "PistoSigma", "TournesolSkibidi", "CactusTungTung", "ChampiAcide", "BombaBrainrot", "NoixGigaChad" }
	local totalSyntheticPlants = 0
	local totalSyntheticZombies = 0

	for plotId = 1, (tonumber(ctx.GameConfig.MAX_PLOTS) or 20) do
		if not plotStates[plotId] then
			local plotModel: Model = WorldBuilder.BuildPlot(plotId, plotsFolder)
			local originPart = plotModel:FindFirstChild("OriginPart")
			local originCF = if originPart and originPart:IsA("BasePart")
				then originPart.CFrame
				else plotModel:GetPivot()
			local synthPlot = {
				id = plotId,
				model = plotModel,
				originCFrame = originCF,
				ownerUserId = 0,
				tiles = {},
				tileMap = {},
				plantsFolder = plotModel:FindFirstChild("Plants"),
				zombiesFolder = plotModel:FindFirstChild("Zombies"),
				projectilesFolder = plotModel:FindFirstChild("Projectiles"),
				orbsFolder = plotModel:FindFirstChild("Orbs"),
			}

			local fakeState = CombatEngine.CreatePlotRuntimeState(realOwner, synthPlot)
			fakeState.isBenchmarkPlot = true
			fakeState.wave = 3
			fakeState.waveActive = true
			fakeState.hpMultiplier = 3.0
			table.insert(syntheticEntries, { plotId = plotId, model = plotModel })

			-- 6 plantes actives sur les 3 lignes centrales (colonnes 1 et 2)
			local plantIdx = 0
			for r = 2, 4 do
				for c = 1, 2 do
					plantIdx += 1
					local pId = roster[((plantIdx - 1) % #roster) + 1]
					local cfg = ctx.GameConfig.PLANTS[pId] or ctx.GameConfig.PLANTS.PistoSigma
					local tileCF = ctx.GameConfig.GRID.GetTileWorldCFrame(originCF, r, c)
					local localPos = originCF:ToObjectSpace(tileCF).Position
					local plantModel = ctx.AssetRegistry.CloneModularPlant(pId, nil, nil, nil, nil)
					plantModel:SetAttribute("PlantId", pId)
					plantModel:SetAttribute("GrowDone", true)
					plantModel:PivotTo(tileCF)
					plantModel.Parent = getPlantsParent(synthPlot)
					local statusGui, statusBarFill, statusLabel, statusHpBarBg, statusHpBarFill =
						attachPlantStatusGui(plantModel)

					local plantObj: PlantRuntime = {
						plantId = pId,
						seedKey = pId,
						displayName = cfg.name or pId,
						row = r,
						col = c,
						localX = localPos.X,
						localZ = localPos.Z,
						worldPos = tileCF.Position,
						hp = cfg.maxHp or 120,
						maxHp = cfg.maxHp or 120,
						damage = cfg.damage or 20,
						canShoot = (cfg.damage or 0) > 0,
						attackInterval = cfg.fireRate or 1.35,
						projectileSpeed = cfg.projectileSpeed or 26,
						shotsPerVolley = cfg.shotsPerVolley or 1,
						volleyDelay = cfg.volleyDelay or 0.14,
						element = cfg.defaultElement or "Neutre",
						trait = "Aucun",
						projectileColor = cfg.projectileColor or ELEMENT_COLORS.Neutre,
						pierceCount = 0,
						magnetRange = 0,
						killBonus = 0,
						splashRadius = cfg.splashRadius or 0,
						harvestValue = cfg.sunProduction or 12,
						harvestInterval = cfg.sunInterval or 12,
						harvestTimer = math.random() * 8,
						harvestReady = false,
						harvestGraceTimer = 0,
						fireTimer = math.random() * 0.8,
						wateredUntil = 0,
						waterCooldownUntil = 0,
						waterBoostAppliedThisCycle = false,
						isWateredVisual = false,
						fertilizerCharges = 0,
						stunTimer = 0,
						statusUiTimer = 0,
						lastProgressAttr = 0,
						statusGui = statusGui,
						statusBarFill = statusBarFill,
						statusLabel = statusLabel,
						statusHpBarBg = statusHpBarBg,
						statusHpBarFill = statusHpBarFill,
						stats = {
							primaryId = pId,
							organs = {
								Base = pId,
								Stem = pId,
								Core = pId,
								Head = pId,
								Limbs = pId,
								Hat = pId,
							},
						},
						cfg = cfg,
						model = plantModel,
						harvestPrompt = nil,
					}
					fakeState.plants[r][c] = plantObj
					fakeState.rowPlantCount[r] = (fakeState.rowPlantCount[r] or 0) + 1
					totalSyntheticPlants += 1
				end
			end

			-- 4 zombies résistants par parcelle pour entretenir un combat soutenu pendant toute la mesure
			for zIdx = 1, 4 do
				local zRow = 2 + ((zIdx - 1) % 3)
				local zX = plotSpawnX - (zIdx * 5)
				local z = spawnZombieForPlot(fakeState, "ZombieCone", zRow, zX, 4500, true)
				if z then
					totalSyntheticZombies += 1
				end
			end
		end
	end

	-- Temps de chauffe puis collecte des échantillons Heartbeat réels
	task.wait(0.6)
	local samples: { number } = {}
	heartbeatSampleSink = samples
	task.wait(simDuration)
	heartbeatSampleSink = nil

	local activePlotCount = 0
	for _ in pairs(plotStates) do
		activePlotCount += 1
	end

	-- Nettoyage intégral des parcelles simulées
	for _, entry in ipairs(syntheticEntries) do
		CombatEngine.RemovePlotState(entry.plotId)
		if entry.model and entry.model.Parent then
			entry.model:Destroy()
		end
	end

	table.sort(samples)
	local n = #samples
	local sum = 0
	for _, ms in ipairs(samples) do
		sum += ms
	end
	local avgMs = if n > 0 then sum / n else 0
	local p95Ms = if n > 0 then samples[math.max(1, math.floor(n * 0.95))] else 0
	local maxMs = if n > 0 then samples[n] else 0

	return {
		ok = avgMs < 8.0 and n > 20,
		activePlots = activePlotCount,
		syntheticPlotsAdded = #syntheticEntries,
		syntheticPlants = totalSyntheticPlants,
		syntheticZombies = totalSyntheticZombies,
		framesSampled = n,
		heartbeatAvgMs = math.floor(avgMs * 1000) / 1000,
		heartbeatP95Ms = math.floor(p95Ms * 1000) / 1000,
		heartbeatMaxMs = math.floor(maxMs * 1000) / 1000,
		lastTickMs = math.floor(lastHeartbeatTickMs * 1000) / 1000,
	}
end

-- ============================================================================
-- Initialisation du module et branchement des RemoteEvents de combat
-- ============================================================================

--[[
	Initialise le moteur de combat avec ses dépendances et connecte les 8
	RemoteEvents liés à la parcelle, aux outils, à l'inspection et aux vagues.
]]
function CombatEngine.Init(context: CombatContext)
	ctx = context
	plotSpawnX = tonumber(ctx.GameConfig.GRID and ctx.GameConfig.GRID.ZOMBIE_SPAWN_X) or 44
	plotBreachX = tonumber(ctx.GameConfig.GRID and ctx.GameConfig.GRID.HOUSE_DEFENSE_X) or -38
	abilityHelpers.VisualFXRemote = ctx.Remotes.VisualFX
	abilityHelpers.BossService = ctx.BossService
	abilityHelpers.PlotBreachX = plotBreachX
	abilityHelpers.PlotSpawnX = plotSpawnX
	abilityHelpers.IsRowUnlocked = function(st: any, rowNum: number): boolean
		local prof = if st and st.owner then ctx.ProfileStore.GetProfile(st.owner) else nil
		local tier = if prof then (tonumber(prof.unlockedParcelTier) or 1) else 1
		return ctx.GameConfig.GRID.IsRowUnlocked(rowNum, tier) == true
	end

	for _, conn in ipairs(remoteConnections) do
		conn:Disconnect()
	end
	table.clear(remoteConnections)

	local Remotes = ctx.Remotes
	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem
	local AssetRegistry = ctx.AssetRegistry

	-- 1. Plantation d'une graine sur une tuile débloquée
	table.insert(
		remoteConnections,
		Remotes.PlantSeed.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any, seedKey: any)
			if not ctx.CheckRateLimit(player, "PlantSeed") or type(seedKey) ~= "string" then
				return
			end
			local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, true)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			if state.plants[r][c] ~= nil then
				return
			end

			-- Cooldown serveur par graine/espèce (0.80 s) pour synchroniser la Hotbar
			local nowServer = Workspace:GetServerTimeNow()
			for k, expiry in pairs(state.seedCooldownUntil) do
				if type(expiry) ~= "number" or expiry <= nowServer then
					state.seedCooldownUntil[k] = nil
				end
			end
			local cdUntil = state.seedCooldownUntil[seedKey]
			if type(cdUntil) == "number" and nowServer < cdUntil then
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = "⏳ Graine en rechargement...",
					color = Color3.fromRGB(255, 195, 75),
					sound = "Error",
				})
				return
			end

			local seedSpec, isCustomSeed = ctx.GeneticsService.ResolveSeedSpec(profile, seedKey)
			if not seedSpec then
				return
			end

			local cfg = GameConfig.PLANTS[seedSpec.primaryId]
			if not cfg then
				return
			end

			local stats = GeneticsSystem.ComputeStats(
				seedSpec.primaryId,
				seedSpec.secondaryId,
				seedSpec.dna,
				seedSpec.rarity,
				seedSpec.customName,
				seedSpec.organs
			)
			local cost = math.max(0, math.round(tonumber(stats.cost or cfg.cost) or 25))
			if profile.cash < cost then
				return
			end

			profile.cash -= cost
			state.seedCooldownUntil[seedKey] = nowServer + PLANT_COOLDOWN_SEC

			local plantModel = AssetRegistry.ClonePlant(
				seedSpec.primaryId,
				seedSpec.dna,
				seedSpec.rarity,
				seedSpec.category,
				seedSpec.organs
			)
			if stats.recipeId then
				plantModel:SetAttribute("RecipeId", stats.recipeId)
			end
			local copiedDna = table.clone(seedSpec.dna)
			local normOrgans = GeneticsSystem.NormalizeOrgans(seedSpec.primaryId, seedSpec.organs)
			plantModel:SetAttribute("Rarity", tostring(seedSpec.rarity or "Commun"))
			plantModel:SetAttribute("LocalDamage", tonumber(stats.damage) or 0)
			plantModel:SetAttribute("LocalFireRate", math.max(0.22, tonumber(stats.fireRate) or 1.45))
			plantModel:SetAttribute("LocalMaxHp", stats.maxHp)
			plantModel:SetAttribute("LocalLevel_Degats", tonumber(copiedDna.Degats) or 1)
			plantModel:SetAttribute("LocalLevel_Cadence", tonumber(copiedDna.Cadence) or 1)
			plantModel:SetAttribute("LocalLevel_Vitalite", tonumber(copiedDna.Vitalite) or 1)
			plantModel:SetAttribute("LocalLevel_Rendement", tonumber(copiedDna.Rendement) or 1)
			plantModel:SetAttribute("LocalUpgrades", 0)
			local tileCFrame = GameConfig.GRID.GetTileWorldCFrame(state.plot.originCFrame, r, c)
			local localPos = state.plot.originCFrame:ToObjectSpace(tileCFrame).Position

			plantModel:SetAttribute("GrowDone", false)
			plantModel:SetAttribute("MoveSeq", 0)
			plantModel:SetAttribute("WorldPos", tileCFrame.Position)
			plantModel:SetAttribute("HarvestReady", false)
			plantModel:SetAttribute("PlantHpRatio", 1)
			plantModel.Parent = getPlantsParent(state.plot)
			animatePlantGrow(plantModel, tileCFrame)

			local tile = getPlotTileInstance(state.plot, r, c)
			if tile then
				tile:SetAttribute("Occupied", true)
				tile:SetAttribute("PlantId", seedSpec.primaryId)
				tile:SetAttribute("HarvestReady", false)
				tile:SetAttribute("Watered", false)
				tile:SetAttribute("Stunned", false)
				tile:SetAttribute("FertilizerCharges", 0)
				tile:SetAttribute("HarvestProgress", 0)
			end

			local statusGui, statusBarFill, statusLabel, statusHpBarBg, statusHpBarFill =
				attachPlantStatusGui(plantModel)

			local harvestValue = if stats.canFarm and (tonumber(stats.sunProduction) or 0) > 0
				then math.round(tonumber(stats.sunProduction) :: number)
				else math.round(
					(tonumber(GameConfig.PLANT_HARVEST_VALUE) or 15) * (tonumber(stats.harvestBonusMultiplier) or 1)
				)
			local harvestInterval = if stats.canFarm and (tonumber(stats.sunInterval) or 0) > 0
				then tonumber(stats.sunInterval) :: number
				else (tonumber(GameConfig.PLANT_HARVEST_INTERVAL) or 15)

			local plantObj: PlantRuntime
			local harvestPrompt: ProximityPrompt? = nil
			local attachPart = tile or getAttachPart(plantModel)
			if attachPart and harvestValue > 0 then
				local existingPrompt = attachPart:FindFirstChild("HarvestPrompt")
				if existingPrompt then
					existingPrompt:Destroy()
				end
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "HarvestPrompt"
				prompt.ActionText = "Récolter"
				prompt.ObjectText = tostring(stats.displayName or cfg.name or seedSpec.primaryId)
				prompt.HoldDuration = 0
				prompt.MaxActivationDistance = 12
				prompt.RequiresLineOfSight = false
				prompt.ClickablePrompt = false
				prompt.Enabled = false
				prompt.Parent = attachPart

				prompt.Triggered:Connect(function(triggerPlayer: Player)
					if triggerPlayer == player and plantObj then
						performHarvest(triggerPlayer, state.plotId, plantObj.row, plantObj.col)
					end
				end)
				harvestPrompt = prompt
			end

			local elem = tostring(stats.element or "Neutre")
			local projColor = stats.projectileColor or ELEMENT_COLORS[elem] or ELEMENT_COLORS.Neutre

			plantObj = {
				id = HttpService:GenerateGUID(false),
				plantId = seedSpec.primaryId,
				seedKey = seedKey,
				secondaryId = seedSpec.secondaryId,
				customName = seedSpec.customName,
				displayName = tostring(stats.displayName or cfg.name or seedSpec.primaryId),
				dna = copiedDna,
				rarity = tostring(seedSpec.rarity or "Commun"),
				category = tostring(seedSpec.category or "BrainrotCore"),
				organs = normOrgans,
				localUpgrades = 0,
				row = r,
				col = c,
				localX = localPos.X,
				localZ = localPos.Z,
				worldPos = tileCFrame.Position,
				cost = cost,
				hp = stats.maxHp,
				maxHp = stats.maxHp,
				role = stats.role,
				isTank = stats.isTank == true,
				canShoot = stats.canShoot == true and (tonumber(stats.damage) or 0) > 0,
				element = elem,
				trait = tostring(stats.traitSpecial or "Aucun"),
				damage = tonumber(stats.damage) or 0,
				attackInterval = math.max(0.25, tonumber(stats.fireRate) or 1.45),
				projectileSpeed = tonumber(stats.projectileSpeed) or 44,
				shotsPerVolley = math.max(1, tonumber(stats.shotsPerVolley) or 1),
				volleyDelay = tonumber(stats.volleyDelay) or 0.16,
				projectileColor = projColor,
				pierceCount = tonumber(stats.pierceCount) or 0,
				thornsDamage = tonumber(stats.thornsDamage) or 0,
				magnetRange = tonumber(stats.magnetRange) or 0,
				killBonus = tonumber(stats.killBonus) or 0,
				splashRadius = tonumber(stats.splashRadius) or 0,
				slowFactor = tonumber(stats.slowFactor or cfg.slowFactor) or nil,
				slowDuration = tonumber(stats.slowDuration or cfg.slowDuration) or nil,
				harvestValue = harvestValue,
				harvestInterval = math.max(1, harvestInterval),
				harvestTimer = 0,
				harvestReady = false,
				harvestGraceTimer = 0,
				fireTimer = 0,
				wateredUntil = 0,
				waterCooldownUntil = 0,
				waterBoostAppliedThisCycle = false,
				isWateredVisual = false,
				fertilizerCharges = 0,
				stunTimer = 0,
				statusUiTimer = 0,
				lastProgressAttr = 0,
				statusGui = statusGui,
				statusBarFill = statusBarFill,
				statusLabel = statusLabel,
				statusHpBarBg = statusHpBarBg,
				statusHpBarFill = statusHpBarFill,
				stats = stats,
				cfg = cfg,
				model = plantModel,
				harvestPrompt = harvestPrompt,
				synergies = stats.synergies,
				synergyIds = stats.synergyIds,
				synergyModifiers = stats.synergyModifiers,
				juiceBoostUntil = 0,
				isJuiceBoostAttr = false,
				synVfxCooldownUntil = 0,
				bioHealTimer = 0,
				aloeHealTimer = 0,
				antiHealUntil = 0,
			}

			updatePlantStatusGui(plantObj, os.clock())
			state.plants[r][c] = plantObj
			state.rowPlantCount[r] = (state.rowPlantCount[r] or 0) + 1
			-- Synergie pluie en cours : toute plante posée sous PluieFrutigerAero est arrosée
			if state.activeWeatherId == "PluieFrutigerAero" then
				plantObj.wateredUntil = os.clock() + 60
				plantObj.isWateredVisual = true
				updatePlantToolVisuals(plantObj, os.clock())
				if tile then
					tile:SetAttribute("Watered", true)
				end
			end
			profile.stats.plantsPlanted += 1
			ctx.QuestService.RecordQuestProgress(player, "PlantSeed", 1)
			if plantObj.synergyIds and #plantObj.synergyIds > 0 then
				profile.stats.synergiesDeployed = (tonumber(profile.stats.synergiesDeployed) or 0) + 1
				ctx.QuestService.RecordQuestProgress(player, "SynergyGraft", 1)
			end
			notifyPlotArmyChanged(state)
			if type(ctx.OnTutorialEvent) == "function" then
				local plotPlantCount = 0
				for _, rowMap in pairs(state.plants) do
					for _ in pairs(rowMap) do
						plotPlantCount += 1
					end
				end
				ctx.OnTutorialEvent(player, "PlantPlaced", {
					primaryId = seedSpec.primaryId,
					isCustom = isCustomSeed == true,
					plotPlantCount = plotPlantCount,
				})
			end

			Remotes.VisualFX:FireClient(player, "PlantPlaced", {
				plotId = state.plotId,
				row = r,
				col = c,
				plantId = seedSpec.primaryId,
				position = tileCFrame.Position,
			})
			ctx.PushGameState(player, "fast")
		end)
	)

	-- 2. Déracinage d'une plante (pelle avec remboursement partiel)
	table.insert(
		remoteConnections,
		Remotes.UprootPlant.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not ctx.CheckRateLimit(player, "UprootPlant") then
				return
			end
			local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, false)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			local plant = state.plants[r][c]
			if not plant then
				return
			end

			local refundRatio = tonumber(GameConfig.SHOVEL_REFUND_RATIO) or 0.5
			local refund = math.floor(plant.cost * refundRatio)
			profile.cash += refund
			local pos = plant.worldPos
			removePlantFromPlot(state, r, c)
			notifyPlotArmyChanged(state)

			Remotes.VisualFX:FireClient(player, "UprootPlant", {
				position = pos,
				refund = refund,
			})
			if refund > 0 then
				Remotes.VisualFX:FireClient(player, "CashPop", {
					amount = refund,
					position = pos,
				})
			end
			ctx.PushGameState(player, "fast")
		end)
	)

	-- 3. Récolte manuelle d'une plante prête
	table.insert(
		remoteConnections,
		Remotes.HarvestPlot.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not ctx.CheckRateLimit(player, "HarvestPlot") then
				return
			end
			performHarvest(player, plotId, row, col)
		end)
	)

	-- 4. Utilisation des outils de jardinage (Arrosoir & Engrais)
	table.insert(
		remoteConnections,
		Remotes.UseGardenTool.OnServerEvent:Connect(
			function(player: Player, toolId: any, plotId: any, row: any, col: any)
				if not ctx.CheckRateLimit(player, "UseGardenTool") or type(toolId) ~= "string" then
					return
				end

				local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, true)
				if not profile or not state or not r or not c or state.gameOver then
					return
				end

				local plant = state.plants[r][c]
				if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
					return
				end

				local now = os.clock()
				local tile = getPlotTileInstance(state.plot, r, c)

				if toolId == "WateringCan" then
					if profile.tools.WateringCan ~= true then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = "🔒 Achète d'abord l'Arrosoir en Boutique !",
							sound = "Error",
						})
						return
					end

					if now < plant.waterCooldownUntil then
						local cdLeft = math.max(1, math.ceil(plant.waterCooldownUntil - now))
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = string.format("🚿 Arrosoir en recharge sur cette plante (%ds)", cdLeft),
							sound = "Error",
						})
						return
					end

					local waterCfg = getToolConfig("WateringCan")
					local duration = tonumber(waterCfg and waterCfg.duration) or 60
					local cooldown = tonumber(waterCfg and waterCfg.cooldown) or 15
					local reduction = math.clamp(tonumber(waterCfg and waterCfg.harvestReduction) or 0.35, 0.05, 0.85)

					local wasAlreadyWatered = now < plant.wateredUntil
					plant.wateredUntil = now + duration
					plant.waterCooldownUntil = now + cooldown

					if not plant.harvestReady then
						if not wasAlreadyWatered and not plant.waterBoostAppliedThisCycle then
							local remaining = math.max(0, plant.harvestInterval - plant.harvestTimer)
							plant.harvestTimer =
								math.min(plant.harvestInterval, plant.harvestTimer + remaining * reduction)
							plant.waterBoostAppliedThisCycle = true
						end
					else
						plant.waterBoostAppliedThisCycle = false
					end

					plant.isWateredVisual = true
					updatePlantToolVisuals(plant, now)
					updatePlantStatusGui(plant, now)

					local progress = if plant.harvestReady
						then 1
						else math.clamp(plant.harvestTimer / math.max(0.1, plant.harvestInterval), 0, 1)
					local rounded = math.floor(progress * 100 + 0.5) / 100
					plant.lastProgressAttr = rounded

					if tile then
						tile:SetAttribute("Watered", true)
						tile:SetAttribute("HarvestProgress", rounded)
					end

					if
						plant.harvestValue > 0
						and not plant.harvestReady
						and plant.harvestTimer >= plant.harvestInterval
					then
						plant.harvestTimer = plant.harvestInterval
						plant.harvestReady = true
						plant.harvestGraceTimer = SOFT_HARVEST_GRACE_SEC
						if plant.harvestPrompt then
							plant.harvestPrompt.Enabled = true
						end
						if tile then
							tile:SetAttribute("HarvestReady", true)
							tile:SetAttribute("HarvestProgress", 1)
						end
						if plant.model and plant.model.Parent then
							plant.model:SetAttribute("HarvestReady", true)
						end
						plant.lastProgressAttr = 1
						updatePlantStatusGui(plant, now)
						queuePlantAnimAction(state, plant, "Harvest", 1)
						Remotes.VisualFX:FireClient(player, "PlantGrown", {
							plotId = state.plotId,
							row = r,
							col = c,
							position = plant.worldPos,
						})
					end

					Remotes.VisualFX:FireClient(player, "PlantWatered", {
						plotId = state.plotId,
						row = r,
						col = c,
						position = plant.worldPos,
						duration = duration,
					})
					profile.stats.plantsWatered += 1
					ctx.QuestService.RecordQuestProgress(player, "WaterPlant", 1)
					ctx.PushGameState(player, "fast")
				elseif toolId == "Fertilizer" then
					local count = profile.inventory.fertilizer or 0
					if count < 1 then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = "✨ Plus d'Engrais en stock ! Achètes-en en Boutique.",
							sound = "Error",
						})
						return
					end

					if plant.fertilizerCharges > 0 then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = string.format(
								"✨ Plante déjà fertilisée (%d récoltes restantes) !",
								plant.fertilizerCharges
							),
							sound = "Error",
						})
						return
					end

					local fertCfg = getToolConfig("Fertilizer")
					local charges = math.max(1, math.floor(tonumber(fertCfg and fertCfg.charges) or 3))

					profile.inventory.fertilizer = count - 1
					plant.fertilizerCharges = charges
					updatePlantToolVisuals(plant, now)
					updatePlantStatusGui(plant, now)

					if tile then
						tile:SetAttribute("FertilizerCharges", charges)
					end

					Remotes.VisualFX:FireClient(player, "PlantFertilized", {
						plotId = state.plotId,
						row = r,
						col = c,
						position = plant.worldPos,
						charges = charges,
					})
					ctx.PushGameState(player)
				end
			end
		)
	)

	-- 5. Inspection d'une plante placée sur la grille
	table.insert(
		remoteConnections,
		Remotes.InspectPlant.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not ctx.CheckRateLimit(player, "InspectPlant") then
				return
			end
			local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, false)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			local plant = state.plants[r][c]
			if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
				Remotes.InspectPlant:FireClient(player, {
					closed = true,
					plotId = state.plotId,
					row = r,
					col = c,
				})
				return
			end

			Remotes.InspectPlant:FireClient(player, buildPlantInspectPayload(state, plant))
		end)
	)

	-- 6. Amélioration génétique locale d'une plante déjà posée
	table.insert(
		remoteConnections,
		Remotes.UpgradePlacedPlant.OnServerEvent:Connect(
			function(player: Player, plotId: any, row: any, col: any, geneSlot: any)
				if not ctx.CheckRateLimit(player, "UpgradePlacedPlant") or type(geneSlot) ~= "string" then
					return
				end
				if not table.find(INSPECT_UPGRADE_SLOTS, geneSlot) then
					return
				end

				local profile, state, r, c = validatePlayerPlotTile(player, plotId, row, col, false)
				if not profile or not state or not r or not c or state.gameOver then
					return
				end

				local plant = state.plants[r][c]
				if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
					Remotes.InspectPlant:FireClient(player, {
						closed = true,
						plotId = state.plotId,
						row = r,
						col = c,
					})
					return
				end

				local currentLevel = math.clamp(math.floor(tonumber(plant.dna[geneSlot]) or 1), 1, 5)
				if currentLevel >= 5 then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = "✅ Ce gène local est déjà au niveau maximum (5/5) !",
						color = Color3.fromRGB(95, 225, 120),
					})
					return
				end

				local cost = GeneticsSystem.GetUpgradeCost(geneSlot, currentLevel)
				if not cost then
					return
				end
				if profile.cash < cost then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", cost),
						color = Color3.fromRGB(228, 72, 82),
						sound = "Error",
					})
					return
				end

				local nextLevel = currentLevel + 1
				profile.cash -= cost
				plant.dna[geneSlot] = nextLevel
				plant.localUpgrades += 1
				plant.cost += cost

				-- Recalculer l'ensemble des stats locales via GeneticsSystem
				local seedShadow = GeneticsSystem.CreateSeedInstance(
					plant.plantId,
					plant.dna,
					plant.secondaryId,
					nil,
					plant.category,
					plant.organs,
					{ customName = plant.customName }
				)
				local newStats = GeneticsSystem.ComputeStats(
					plant.plantId,
					plant.secondaryId,
					seedShadow.dna,
					seedShadow.rarity,
					plant.customName,
					plant.organs
				)
				local prevMaxHp = plant.maxHp
				local hpGain = math.max(0, newStats.maxHp - prevMaxHp)

				plant.rarity = seedShadow.rarity
				plant.maxHp = newStats.maxHp
				plant.hp = math.min(plant.maxHp, plant.hp + hpGain)
				plant.canShoot = newStats.canShoot == true and (tonumber(newStats.damage) or 0) > 0
				plant.damage = tonumber(newStats.damage) or 0
				plant.attackInterval = math.max(0.22, tonumber(newStats.fireRate) or 1.45)
				plant.projectileSpeed = tonumber(newStats.projectileSpeed) or 44
				plant.shotsPerVolley = math.max(1, tonumber(newStats.shotsPerVolley) or 1)
				plant.volleyDelay = tonumber(newStats.volleyDelay) or 0.16
				plant.projectileColor = newStats.projectileColor or plant.projectileColor
				plant.thornsDamage = tonumber(newStats.thornsDamage) or 0
				plant.killBonus = tonumber(newStats.killBonus) or 0
				plant.splashRadius = tonumber(newStats.splashRadius) or 0
				local baseCfg = GameConfig.PLANTS[plant.plantId]
				plant.slowFactor = tonumber(newStats.slowFactor or (baseCfg and baseCfg.slowFactor)) or plant.slowFactor
				plant.slowDuration = tonumber(newStats.slowDuration or (baseCfg and baseCfg.slowDuration))
					or plant.slowDuration
				plant.synergies = newStats.synergies
				plant.synergyIds = newStats.synergyIds
				plant.synergyModifiers = newStats.synergyModifiers
				plant.stats = newStats
				plant.cachedFireProfile = nil
				plant.cachedMuzzleOffsets = nil
				plant.cachedMuzzleGrowVerified = false

				if newStats.canFarm and (tonumber(newStats.sunProduction) or 0) > 0 then
					plant.harvestValue = math.round(tonumber(newStats.sunProduction) :: number)
					plant.harvestInterval = math.max(1, tonumber(newStats.sunInterval) :: number)
				else
					plant.harvestValue = math.round(
						(tonumber(GameConfig.PLANT_HARVEST_VALUE) or 15)
							* (tonumber(newStats.harvestBonusMultiplier) or 1)
					)
				end

				AssetRegistry.ApplyGeneVisuals(plant.model, seedShadow.dna, plant.rarity)
				plant.model:SetAttribute("Rarity", tostring(plant.rarity or "Commun"))
				plant.model:SetAttribute("LocalDamage", math.round(plant.damage))
				plant.model:SetAttribute("LocalFireRate", math.round(plant.attackInterval * 100) / 100)
				plant.model:SetAttribute("LocalMaxHp", math.round(plant.maxHp))
				plant.model:SetAttribute("LocalLevel_" .. geneSlot, nextLevel)
				plant.model:SetAttribute("LocalUpgrades", plant.localUpgrades)

				local now = os.clock()
				updatePlantStatusGui(plant, now)
				notifyPlotArmyChanged(state)

				Remotes.VisualFX:FireClient(player, "PlantUpgraded", {
					position = plant.worldPos,
					slot = geneSlot,
					newLevel = nextLevel,
					damage = plant.damage,
				})
				Remotes.InspectPlant:FireClient(player, buildPlantInspectPayload(state, plant))
				ctx.PushGameState(player, "fast")
			end
		)
	)

	-- 7. Lancement d'une vague de zombies avec mutations adaptatives
	table.insert(
		remoteConnections,
		Remotes.StartWave.OnServerEvent:Connect(function(player: Player)
			if not ctx.CheckRateLimit(player, "StartWave") then
				return
			end
			local profile = ctx.ProfileStore.GetProfile(player)
			local plot = ctx.GetPlayerPlot(player)
			if not profile or not plot or plot.ownerUserId ~= player.UserId then
				return
			end

			local state = plotStates[plot.id]
			if not state or state.waveActive or state.gameOver then
				return
			end

			startNextWaveForState(state, profile)
		end)
	)

	-- 7b. Réclamation du Coffre de Boss « 1 parmi 3 »
	if Remotes.ClaimBossChest then
		table.insert(
			remoteConnections,
			Remotes.ClaimBossChest.OnServerEvent:Connect(function(player: Player, choiceIndex: any)
				if not ctx.CheckRateLimit(player, "ClaimBossChest") or not ctx.BossService then
					return
				end
				local profile = ctx.ProfileStore.GetProfile(player)
				local plot = ctx.GetPlayerPlot(player)
				if not profile or not plot or plot.ownerUserId ~= player.UserId then
					return
				end
				local state = plotStates[plot.id]
				if not state then
					return
				end
				local ok = ctx.BossService.ClaimBossChestChoice(player, profile, choiceIndex)
				if
					ok
					and profile.autoWaveEnabled == true
					and profile.bestWave >= 3
					and not state.waveActive
					and not state.gameOver
				then
					state.autoWaveCountdown = 3.0
				end
			end)
		)
	end

	-- 7c. Activation / désactivation du Mode Auto-Vague (débloqué après la Vague 3)
	if Remotes.ToggleAutoWave then
		table.insert(
			remoteConnections,
			Remotes.ToggleAutoWave.OnServerEvent:Connect(function(player: Player)
				if not ctx.CheckRateLimit(player, "ToggleAutoWave") then
					return
				end
				local profile = ctx.ProfileStore.GetProfile(player)
				local plot = ctx.GetPlayerPlot(player)
				if not profile or not plot or plot.ownerUserId ~= player.UserId then
					return
				end
				local state = plotStates[plot.id]
				if not state then
					return
				end
				if (tonumber(profile.bestWave) or 0) < 3 then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = "🔒 Mode Auto-Vague débloqué après la Vague 3 !",
						color = Color3.fromRGB(255, 190, 65),
						sound = "Error",
					})
					return
				end
				profile.autoWaveEnabled = not (profile.autoWaveEnabled == true)
				if
					profile.autoWaveEnabled
					and not state.waveActive
					and not state.gameOver
					and (not ctx.BossService or not ctx.BossService.HasPendingChest(player))
				then
					state.autoWaveCountdown = 2.0
				else
					state.autoWaveCountdown = 0
				end
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = if profile.autoWaveEnabled
						then "🔁 Mode Auto-Vague activé !"
						else "⏸️ Mode Auto-Vague désactivé.",
					color = if profile.autoWaveEnabled
						then Color3.fromRGB(90, 235, 130)
						else Color3.fromRGB(185, 195, 215),
				})
				ctx.PushGameState(player, "fast")
			end)
		)
	end

	-- 8. Réinitialisation / Retry de la vague après Game Over
	table.insert(
		remoteConnections,
		Remotes.RestartPlot.OnServerEvent:Connect(function(player: Player, mode: any)
			if not ctx.CheckRateLimit(player, "RestartPlot") then
				return
			end
			local profile = ctx.ProfileStore.GetProfile(player)
			local plot = ctx.GetPlayerPlot(player)
			if not profile or not plot or plot.ownerUserId ~= player.UserId then
				return
			end

			local state = plotStates[plot.id]
			if not state or (not state.gameOver and state.houseHp > 0) then
				return
			end

			local floorCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.STARTING_CASH)
				or tonumber(GameConfig.STARTING_CASH)
				or 75

			if mode == "ResetRun" then
				CombatEngine.ClearPlotRuntime(state)
				table.clear(state.defenseHistory)
				state.wave = 0
				state.gameOver = false
				state.freeMovesUsedThisInterwave = 0
				state.juiceGauge = 0
				state.juiceDmgAccum = 0
				state.lastSyncedJuiceGauge = 0
				state.lastJuiceGaugeSyncClock = 0
				resetAllPlantsJuiceBoost(state)
				state.lastDefeatInfo = nil
				state.lostPlantValueThisWave = 0
				state.autoWaveCountdown = 0
				state.bossBarSyncTimer = 0
				state.houseHp = state.maxHouseHp
				profile.cash = math.max(profile.cash, floorCash)

				if (Remotes :: any).BossBarUpdate then
					(Remotes :: any).BossBarUpdate:FireClient(player, { active = false })
				end
				Remotes.VisualFX:FireClient(player, "BossBarUpdate", { active = false })
				ctx.ProfileStore.SyncLeaderstats(player, 0)
				notifyPlotArmyChanged(state)
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🔄 Parcelle réinitialisée !",
				})
				ctx.PushGameState(player)
				return
			end

			-- Mode "RetryWave" (par défaut) : préserve et soigne les plantes survivantes,
			-- rembourse 50 % de la valeur des plantes perdues et garantit >= 75 $
			local failedWave = math.max(1, state.wave)
			local lostPlantValue = math.max(0, math.round(state.lostPlantValueThisWave or 0))
			local refundCash = math.round(lostPlantValue * 0.5)

			if ctx.WeatherEventService then
				ctx.WeatherEventService.ClearPlotWeather(state)
			end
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
			for _, orb in ipairs(state.orbs) do
				if orb.part and orb.part.Parent then
					orb.part:Destroy()
				end
			end
			table.clear(state.orbs)
			table.clear(state.spawnQueue)

			local rows = getGridRows()
			local cols = getGridCols()
			for r = 1, rows do
				for c = 1, cols do
					local plant = state.plants[r][c]
					if plant then
						plant.hp = plant.maxHp
						plant.stunTimer = 0
						plant.fireTimer = 0
						plant.juiceBoostUntil = 0
						plant.isJuiceBoostAttr = false
						plant.hasSlipPuddle = false
						plant.slipLocalX = nil
						local maxBunkerShield = tonumber(plant.cfg and plant.cfg.rearShieldHp) or 0
						plant.bunkerShieldHp = maxBunkerShield
						if plant.model and plant.model.Parent then
							plant.model:SetAttribute("IsJuiceBoosted", false)
							if maxBunkerShield > 0 then
								plant.model:SetAttribute("BunkerShieldHp", math.round(maxBunkerShield))
							end
						end
						updatePlantHpVisuals(plant)
						updatePlantStatusGui(plant, os.clock())
						local tile = getPlotTileInstance(state.plot, r, c)
						if tile then
							tile:SetAttribute("Stunned", false)
						end
					end
				end
			end

			state.juiceGauge = 0
			state.juiceDmgAccum = 0
			state.lastSyncedJuiceGauge = 0
			state.lastJuiceGaugeSyncClock = os.clock()
			state.wave = math.max(0, failedWave - 1)
			state.waveActive = false
			state.freeMovesUsedThisInterwave = 0
			setPlotWaveActiveAttr(state, false)
			state.spawnTimer = 0
			state.activeMutations = {}
			state.mutationSummary = ""
			state.houseHp = state.maxHouseHp
			state.gameOver = false
			state.lastDefeatInfo = nil
			state.lostPlantValueThisWave = 0
			state.autoWaveCountdown = 0
			state.bossBarSyncTimer = 0

			local cashBefore = profile.cash
			profile.cash = math.max(profile.cash + refundCash, floorCash)
			local recoveredCash = math.max(0, math.round(profile.cash - cashBefore))

			if (Remotes :: any).BossBarUpdate then
				(Remotes :: any).BossBarUpdate:FireClient(player, { active = false })
			end
			Remotes.VisualFX:FireClient(player, "BossBarUpdate", { active = false })
			ctx.ProfileStore.SyncLeaderstats(player, state.wave)
			CombatEngine.BuildNextWavePreview(state)

			Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format(
					"🔄 Prêt pour réessayer la Vague %d ! (+%d $ récupérés)",
					failedWave,
					recoveredCash
				),
				color = Color3.fromRGB(116, 236, 118),
			})
			ctx.PushGameState(player)
		end)
	)
end

return CombatEngine
