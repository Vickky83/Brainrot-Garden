--!strict
--[[
	================================================================================
	CombatTypes.luau — Types, Constantes, État Partagé & Utilitaires de Grille Combat
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise tous les contrats de types (`PlantRuntime`, `ZombieRuntime`,
	    `ProjectileRuntime`, `OrbRuntime`, `PlotRuntimeState`, `CombatContext`, etc.).
	  - Regroupe les constantes d'équilibrage / réseau du moteur de combat et
	    l'état runtime partagé `CombatTypes.State` entre les 7 sous-modules serveur.
	  - Fournit les accesseurs de grille et de dossiers par parcelle
	    (`getGridRows`, `getGridCols`, `getPlotTileInstance`, `getPlantsParent`, etc.).
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PlantAssemblerMod: any = nil
do
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local mod = if sharedFolder then sharedFolder:FindFirstChild("PlantAssembler") else nil
	if mod and mod:IsA("ModuleScript") then
		PlantAssemblerMod = (require :: any)(mod)
	end
end

local PlantAbilitiesMod: any = nil
local ZombieAbilitiesMod: any = nil
do
	local parentFolder = script.Parent
	local paMod = if parentFolder then parentFolder:FindFirstChild("PlantAbilities") else nil
	if paMod and paMod:IsA("ModuleScript") then
		PlantAbilitiesMod = (require :: any)(paMod)
	end
	local zaMod = if parentFolder then parentFolder:FindFirstChild("ZombieAbilities") else nil
	if zaMod and zaMod:IsA("ModuleScript") then
		ZombieAbilitiesMod = (require :: any)(zaMod)
	end
end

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

export type OrbRuntime = CashOrbRuntime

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
	-- État serveur du bonus inter-vagues (+10 % non cumulable) et du verrou auto-vague si menu ouvert
	waveReadyForNextBonus: boolean?,
	waveGoldBonusMult: number?,
	isClientMenuOpen: boolean?,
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
		-- Signal client -> serveur indiquant si un menu/modale bloque l'auto-démarrage de vague
		SetMenuOpen: RemoteEvent?,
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

export type CombatVFXEventItem = {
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

export type CombatVFXExtra = {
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

export type WorldCombatVFXEntry = {
	originPos: Vector3,
	radiusLimit: number,
	excludePlayer: Player?,
	event: CombatVFXEventItem,
}

local CombatTypes = {}

-- Constantes partagées du moteur de combat & budget réseau 20 joueurs
CombatTypes.ORB_COLLECT_RADIUS = 8
CombatTypes.ORB_MAGNET_RADIUS = 26
CombatTypes.SOFT_HARVEST_GRACE_SEC = 1.5
CombatTypes.MAX_PLOT_ORBS = 24
CombatTypes.PLANT_GROW_DURATION_SEC = 0.80
CombatTypes.PLANT_COOLDOWN_SEC = 0.80
CombatTypes.MAX_FREE_MOVES_PER_INTERWAVE = 1
CombatTypes.INSPECT_UPGRADE_SLOTS = { "Degats", "Cadence", "Vitalite", "Rendement" } :: { string }
CombatTypes.ANIM_PROXIMITY_STUDS = 95
CombatTypes.ANIM_BATCH_WINDOW = 0.06
CombatTypes.MAX_VFX_BATCH_PER_PLOT = 24

CombatTypes.ELEMENT_COLORS = {
	Feu = Color3.fromRGB(255, 105, 40),
	Gel = Color3.fromRGB(115, 225, 255),
	Acide = Color3.fromRGB(165, 255, 55),
	Brainrot = Color3.fromRGB(210, 75, 255),
	Neutre = Color3.fromRGB(90, 255, 80),
} :: { [string]: Color3 }

-- État runtime unique partagé entre tous les sous-modules de CombatEngine
local S = {
	plantAnimQueue = {} :: { [number]: { originPos: Vector3, events: { { m: Model, a: string, c: number } } } },
	lastAnimFlushClock = 0,
	plantAnimRemote = nil :: BaseRemoteEvent?,
	combatVFXQueue = {} :: { [number]: { originPos: Vector3, events: { CombatVFXEventItem } } },
	worldCombatVFXQueue = {} :: { WorldCombatVFXEntry },
	lastCombatVFXFlushClock = 0,
	combatVFXRemote = nil :: BaseRemoteEvent?,
	lastHeartbeatTickMs = 0,
	heartbeatSampleSink = nil :: { number }?,
	plotStates = {} :: { [number]: PlotRuntimeState },
	abilityHelpers = {} :: { [string]: any },
	ctx = (nil :: any) :: CombatContext,
	plotSpawnX = 44,
	plotBreachX = -38,
	remoteConnections = {} :: { RBXScriptConnection },
	PlantAssembler = PlantAssemblerMod,
	PlantAbilities = PlantAbilitiesMod,
	ZombieAbilities = ZombieAbilitiesMod,
}

CombatTypes.State = S

function CombatTypes.getGridRows(): number
	local GameConfig = S.ctx.GameConfig
	return tonumber(GameConfig.GRID and GameConfig.GRID.ROWS) or 5
end

function CombatTypes.getGridCols(): number
	local GameConfig = S.ctx.GameConfig
	return tonumber(GameConfig.GRID and GameConfig.GRID.COLS) or 9
end

function CombatTypes.getPlotTileInstance(plot: { [string]: any }, row: number, col: number): BasePart?
	if type(S.ctx.PlotManager.GetTile) == "function" then
		local t = S.ctx.PlotManager.GetTile(plot, row, col)
		if typeof(t) == "Instance" and t:IsA("BasePart") then
			return t
		end
	end
	return nil
end

function CombatTypes.getRowLocalZ(plot: { [string]: any }, row: number): number
	local tileCFrame = S.ctx.GameConfig.GRID.GetTileWorldCFrame(plot.originCFrame, row, 1)
	local localPos = plot.originCFrame:ToObjectSpace(tileCFrame).Position
	return localPos.Z
end

function CombatTypes.getOrbsParent(plot: { [string]: any }): Instance
	return plot.orbsFolder or plot.model or Workspace
end

function CombatTypes.getProjectilesParent(plot: { [string]: any }): Instance
	return plot.projectilesFolder or plot.model or Workspace
end

function CombatTypes.getPlantsParent(plot: { [string]: any }): Instance
	return plot.plantsFolder or plot.model or Workspace
end

-- Réplique l'état `WaveActive` sur le modèle `Plot_X` pour piloter les étincelles du cimetière côté client
function CombatTypes.setPlotWaveActiveAttr(state: PlotRuntimeState, isActive: boolean)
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

function CombatTypes.getZombiesParent(plot: { [string]: any }): Instance
	return plot.zombiesFolder or plot.model or Workspace
end

function CombatTypes.getAttachPart(instance: Instance): BasePart?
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

function CombatTypes.getToolConfig(toolId: string): { [string]: any }?
	local toolsCfg = (S.ctx.GameConfig :: any).GARDEN_TOOLS
	if type(toolsCfg) == "table" and type(toolsCfg[toolId]) == "table" then
		return toolsCfg[toolId]
	end
	return nil
end

return CombatTypes
