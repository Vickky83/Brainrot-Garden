--!strict
-- Configuration centrale du jeu (grille, plantes, zombies, mauvaises herbes, vagues, génétique)

export type ZoneTierInfo = {
	tier: number,
	name: string,
	description: string,
	cost: number,
}

export type PlantRole = "FARM" | "SHOOTER" | "TANK" | "RAPID" | "SUPPORT" | "AURA"

export type PlantConfig = {
	id: string,
	name: string,
	shortTag: string,
	icon: string,
	description: string,
	unlockCost: number,
	cost: number,
	maxHp: number,
	growTime: number,
	role: PlantRole,
	accentColor: Color3,
	-- Métadonnées & stats optionnelles selon le rôle / expansion V1
	rarity: string?,
	element: string?,
	category: string?,
	shopPrice: number?,
	plantCost: number?,
	hp: number?,
	range: number?,
	slowFactor: number?,
	slowDuration: number?,
	sunProduction: number?,
	sunInterval: number?,
	fireRate: number?,
	damage: number?,
	projectileSpeed: number?,
	shotsPerVolley: number?,
	volleyDelay: number?,
	killBonus: number?,
	splashRadius: number?,
	pierceCount: number?,
	healAmount: number?,
	healInterval: number?,
	healRadius: number?,
	auraSpeedBonus: number?,
	laneKillBonus: number?,
	laneGoldenChanceBonus: number?,
	defaultElement: string?,
	projectileColor: Color3?,
	requiresRebirth: number?,
	knockbackCd: number?,
	knockbackStuds: number?,
	rearShieldHp: number?,
	rearShieldCd: number?,
	magnetRange: number?,
	stripCd: number?,
	meleeRange: number?,
	chewDuration: number?,
	armorPiercing: boolean?,
	stunEveryNShots: number?,
	stunDuration: number?,
	stunImmunitySec: number?,
	sonicLaneRadius: number?,
	gelZoneAmplify: number?,
	slipCooldown: number?,
	slipPushStuds: number?,
	antiHealDuration: number?,
	frontBuffDamageBonus: number?,
}

export type ZombieConfig = {
	id: string,
	name: string,
	description: string,
	maxHp: number,
	speed: number,
	damage: number,
	attackRate: number,
	reward: number,
	accentColor: Color3,
	role: string?,
	rarity: string?,
	hp: number?,
	rewardCash: number?,
	minWave: number?,
	healAmount: number?,
	healRadius: number?,
	healInterval: number?,
	isBoss: boolean?,
	shieldHp: number?,
	summonThreshold: number?,
	summonCount: number?,
	summonType: string?,
	isTreasure: boolean?,
	capsuleChance: number?,
	glitchInterval: number?,
	glitchJump: number?,
	isMini: boolean?,
	element: string?,
	weakElement: string?,
	resistElement: string?,
	canPoleVault: boolean?,
	vaultDuration: number?,
	lobRangeCol: number?,
	lobChargeSec: number?,
	lobInterval: number?,
	lobDamage: number?,
	isMiniBoss: boolean?,
	potShieldHp: number?,
	potArmor: boolean?,
	ramCharge: boolean?,
	ramSpeedMult: number?,
	ramCd: number?,
	antiHealOnDeath: boolean?,
	antiHealRadius: number?,
	antiHealDuration: number?,
	freezeRadius: number?,
	freezeInterval: number?,
	freezeDuration: number?,
	laneSwitch: boolean?,
	laneSwitchInterval: number?,
	stealOrbs: boolean?,
	stealRadius: number?,
	stealCap: number?,
	speedAuraRadius: number?,
	speedAuraMult: number?,
	droneCount: number?,
	droneThreshold: number?,
	droneType: string?,
	mirrorReflect: boolean?,
	mirrorMaxReflects: number?,
	smokeDodgeChance: number?,
	smokeDodgeCooldown: number?,
	splitThreshold: number?,
	splitCount: number?,
	variantScaleFactor: number?,
	slamInterval: number?,
	slamChargeSec: number?,
	slamTileRange: number?,
	slamDamage: number?,
	slamStunSec: number?,
}

export type ZombieMutationConfig = {
	id: string,
	name: string,
	description: string,
	color: Color3,
}

export type WeedConfig = {
	id: string,
	name: string,
	description: string,
	reward: number,
	weight: number,
	rarity: string?,
	color: Color3,
	organPartChance: number?,
	bonusTwoPartsChance: number?,
	cashReward: number?,
	organChance: number?,
	comboGraceBonus: number?,
	holdDuration: number?,
	dewChance: number?,
	compostChance: number?,
	guaranteedDew: number?,
	speedBuffPct: number?,
	speedBuffSec: number?,
	comboWindowBonusSec: number?,
	fireRateBuffPct: number?,
	fireRateBuffSec: number?,
	fertilizerChance: number?,
	questPullCount: number?,
	dnaFragments: number?,
	capsuleFragments: number?,
	unlocksTitle: string?,
	unlocksPorchDeco: string?,
}

export type WaveDefinition = {
	zombies: { string },
	spawnInterval: number,
	clearBonus: number,
	hpMultiplier: number,
}

local GameConfig = {}

GameConfig.MAX_PLOTS = 20

local GRID: any = {
	ROWS = 5,
	COLS = 9,
	TILE_SIZE = 8,
	TILE_TOP_Y = 1,
	ORIGIN_X = -36,
	ORIGIN_Z = -20,
	HOUSE_DEFENSE_X = -38,
	ZOMBIE_SPAWN_X = 44,
}

function GRID.GetLocalTilePosition(row: number, col: number): Vector3
	return Vector3.new(-36 + (col - 0.5) * 8, 1, -20 + (row - 0.5) * 8)
end

function GRID.GetTileWorldCFrame(originCFrame: CFrame, row: number, col: number): CFrame
	local localPos = GRID.GetLocalTilePosition(row, col)
	return originCFrame * CFrame.new(localPos)
end

function GRID.GetZoneTier(row: number, col: number): number
	if col <= 3 and row >= 2 and row <= 4 then
		return 1
	elseif col <= 3 and (row == 1 or row == 5) then
		return 2
	elseif col >= 4 and col <= 5 then
		return 3
	elseif col >= 6 and col <= 7 then
		return 4
	else
		return 5
	end
end

function GRID.IsRowUnlocked(row: number, unlockedTier: number): boolean
	if unlockedTier <= 1 then
		return row >= 2 and row <= 4
	else
		return row >= 1 and row <= 5
	end
end

GameConfig.GRID = GRID :: {
	ROWS: number,
	COLS: number,
	TILE_SIZE: number,
	TILE_TOP_Y: number,
	ORIGIN_X: number,
	ORIGIN_Z: number,
	HOUSE_DEFENSE_X: number,
	ZOMBIE_SPAWN_X: number,
	GetLocalTilePosition: (row: number, col: number) -> Vector3,
	GetTileWorldCFrame: (originCFrame: CFrame, row: number, col: number) -> CFrame,
	GetZoneTier: (row: number, col: number) -> number,
	IsRowUnlocked: (row: number, unlockedTier: number) -> boolean,
}

GameConfig.PARCEL_TIERS = {
	{
		tier = 1,
		name = "Carré Central",
		description = "Les 3 lignes centrales près de la maison, parfaites pour démarrer.",
		cost = 0,
	},
	{
		tier = 2,
		name = "Bordures Nord & Sud",
		description = "Débloque les lignes 1 et 5 sur les premières colonnes.",
		cost = 175,
	},
	{
		tier = 3,
		name = "Jardin Médian",
		description = "Ouvre les colonnes 4 et 5 pour étendre ta ligne de défense.",
		cost = 420,
	},
	{
		tier = 4,
		name = "Front Avancé",
		description = "Débloque les colonnes 6 et 7 au plus près de la horde.",
		cost = 950,
	},
	{
		tier = 5,
		name = "Ligne Zéro Brainrot",
		description = "Débloque les dernières colonnes 8 et 9 pour un contrôle total.",
		cost = 1850,
	},
} :: { ZoneTierInfo }

GameConfig.ECONOMY = {
	STARTING_CASH = 75,
	STARTING_ORGAN_PARTS = 2,
	AMBIENT_ORB_INTERVAL = 20,
	AMBIENT_ORB_VALUE = 10,
	ORB_LIFETIME = 18,
	PLANT_HARVEST_INTERVAL = 22,
	PLANT_HARVEST_VALUE = 8,
	SHOVEL_REFUND_RATIO = 0.5,
	WAVE_CLEAR_BONUS_BASE = 25,
	WAVE_CLEAR_BONUS_PER_WAVE = 12,
	WAVE_ZOMBIE_REWARD_SCALING = 0.05,
	BRAINROT_CRIT_CHANCE = 0.2,
	BRAINROT_CRIT_DAMAGE_MULT = 1.75,
	BRAINROT_CRIT_CASH_BONUS = 5,
	GENE_EXTRACT_COST = 55,
	GENE_INJECT_COST = 55,
	HYBRIDIZE_COST = 160,
	ORGAN_GRAFT_COST = 65,
	ORGAN_GRAFT_INVENTORY_COST = 30,
	ORGAN_GRAFT_PARTS_COST = 1,
	HYBRID_PLANT_COST_MULT = 0.65,
	ELEMENT_ROLL_COST = 130,
	TRAIT_ROLL_COST = 190,
	NUMERIC_UPGRADE_COSTS = {
		[1] = 55,
		[2] = 120,
		[3] = 240,
		[4] = 420,
	},
}

GameConfig.STARTING_CASH = GameConfig.ECONOMY.STARTING_CASH
GameConfig.STARTING_ORGAN_PARTS = GameConfig.ECONOMY.STARTING_ORGAN_PARTS
GameConfig.MAX_HOUSE_HP = 5
GameConfig.AMBIENT_ORB_INTERVAL = GameConfig.ECONOMY.AMBIENT_ORB_INTERVAL
GameConfig.AMBIENT_ORB_VALUE = GameConfig.ECONOMY.AMBIENT_ORB_VALUE
GameConfig.PLANT_HARVEST_INTERVAL = GameConfig.ECONOMY.PLANT_HARVEST_INTERVAL
GameConfig.PLANT_HARVEST_VALUE = GameConfig.ECONOMY.PLANT_HARVEST_VALUE
GameConfig.SHOVEL_REFUND_RATIO = GameConfig.ECONOMY.SHOVEL_REFUND_RATIO
GameConfig.GENE_EXTRACT_COST = GameConfig.ECONOMY.GENE_EXTRACT_COST
GameConfig.HYBRIDIZE_COST = GameConfig.ECONOMY.HYBRIDIZE_COST

GameConfig.STARTER_PLANT_IDS = { "TournesolSkibidi", "PistoSigma" }

GameConfig.PLANT_ORDER = {
	"TournesolSkibidi",
	"PistoSigma",
	"NoixGigaChad",
	"MentheChill",
	"AloeDocteur",
	"PimentTurbo",
	"CactusTungTung",
	"BambouSniper",
	"OignonPleureur",
	"TrefleStonks",
	"DioneeCroqueuse",
	"ChampiAcide",
	"CitrouilleBunker",
	"OrchideeAimant",
	"MaisPopcorn",
	"BombaBrainrot",
	"AnanasBass",
	"LotusCristal",
	"BananeGlissade",
	"RafflesiaToxique",
	"DragonfruitOmega",
}

GameConfig.PLANTS = {
	TournesolSkibidi = {
		id = "TournesolSkibidi",
		name = "Tournesol Skibidi",
		shortTag = "FERME",
		icon = "🌻",
		description = "Produit régulièrement des orbes solaires pour financer ton jardin.",
		unlockCost = 0,
		cost = 50,
		maxHp = 80,
		growTime = 4,
		role = "FARM",
		accentColor = Color3.fromRGB(255, 215, 65),
		sunProduction = 16,
		sunInterval = 10,
	},
	PistoSigma = {
		id = "PistoSigma",
		name = "Pisto-Sigma",
		shortTag = "TIREUR",
		icon = "🫛",
		description = "Tireur fiable qui envoie des pois énergétiques sur sa ligne.",
		unlockCost = 0,
		cost = 80,
		maxHp = 100,
		growTime = 4.5,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(90, 255, 80),
		fireRate = 1.45,
		damage = 25,
		projectileSpeed = 44,
		shotsPerVolley = 1,
		projectileColor = Color3.fromRGB(90, 255, 80),
	},
	NoixGigaChad = {
		id = "NoixGigaChad",
		name = "Noix GigaChad",
		shortTag = "TANK",
		icon = "🥥",
		description = "Muraille végétale ultra résistante qui encaisse les morsures.",
		unlockCost = 180,
		cost = 75,
		maxHp = 480,
		growTime = 3,
		role = "TANK",
		accentColor = Color3.fromRGB(175, 130, 85),
	},
	MentheChill = {
		id = "MentheChill",
		name = "Menthe Chill",
		shortTag = "GEL",
		icon = "❄️",
		description = "Crache des éclats de menthe glaciale qui ralentissent les zombies sur sa ligne.",
		rarity = "Commun",
		element = "Gel",
		category = "FrutigerAero",
		unlockCost = 260,
		shopPrice = 260,
		cost = 90,
		plantCost = 90,
		maxHp = 110,
		hp = 110,
		growTime = 3.5,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(106, 230, 255),
		defaultElement = "Gel",
		fireRate = 1.45,
		damage = 14,
		range = 52,
		projectileSpeed = 44,
		shotsPerVolley = 1,
		slowFactor = 0.55,
		slowDuration = 2.6,
		projectileColor = Color3.fromRGB(106, 230, 255),
	},
	AloeDocteur = {
		id = "AloeDocteur",
		name = "Aloe Docteur",
		shortTag = "SOIN",
		icon = "🩺",
		description = "Diffuse un gel apaisant qui soigne les plantes voisines (+20 PV / 4 s).",
		rarity = "Commun",
		element = "Neutre",
		category = "FrutigerAero",
		unlockCost = 320,
		shopPrice = 320,
		cost = 95,
		plantCost = 95,
		maxHp = 135,
		hp = 135,
		growTime = 3.5,
		role = "SUPPORT",
		accentColor = Color3.fromRGB(95, 227, 161),
		healAmount = 20,
		healInterval = 4.0,
		healRadius = 1,
	},
	PimentTurbo = {
		id = "PimentTurbo",
		name = "Piment Turbo",
		shortTag = "TURBO",
		icon = "🌶️",
		description = "Crache vite des flammes et accélère de +25 % la cadence de ses voisins.",
		rarity = "Commun",
		element = "Feu",
		defaultElement = "Feu",
		category = "BrainrotCore",
		unlockCost = 400,
		shopPrice = 400,
		cost = 120,
		plantCost = 120,
		maxHp = 90,
		hp = 90,
		growTime = 3.0,
		role = "RAPID",
		accentColor = Color3.fromRGB(255, 62, 46),
		fireRate = 0.85,
		damage = 12,
		projectileSpeed = 58,
		shotsPerVolley = 1,
		auraSpeedBonus = 0.25,
		projectileColor = Color3.fromRGB(255, 110, 40),
	},
	BambouSniper = {
		id = "BambouSniper",
		name = "Bambou Sniper",
		shortTag = "SNIPER",
		icon = "🎋",
		description = "Tire des fléchettes perforantes à longue portée en ciblant boucliers et soigneurs.",
		rarity = "Rare",
		element = "Neutre",
		category = "Cristal",
		unlockCost = 650,
		shopPrice = 650,
		cost = 185,
		plantCost = 185,
		maxHp = 115,
		hp = 115,
		growTime = 5.0,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(72, 184, 92),
		fireRate = 2.35,
		damage = 72,
		range = 72,
		projectileSpeed = 82,
		shotsPerVolley = 1,
		pierceCount = 2,
		projectileColor = Color3.fromRGB(68, 232, 255),
	},
	TrefleStonks = {
		id = "TrefleStonks",
		name = "Trèfle Stonks",
		shortTag = "STONKS",
		icon = "🍀",
		description = "Produit des pièces et offre +6 $/kill & +18 % Récolte Dorée sur sa ligne (1 aura max/ligne).",
		rarity = "Rare",
		element = "Neutre",
		category = "FrutigerAero",
		unlockCost = 780,
		shopPrice = 780,
		cost = 170,
		plantCost = 170,
		maxHp = 110,
		hp = 110,
		growTime = 4.5,
		role = "FARM",
		accentColor = Color3.fromRGB(32, 201, 106),
		sunProduction = 18,
		sunInterval = 11,
		laneKillBonus = 6,
		laneGoldenChanceBonus = 0.18,
	},
	CactusTungTung = {
		id = "CactusTungTung",
		name = "Cactus TungTung",
		shortTag = "RAFALE",
		icon = "🌵",
		description = "Tire en double rafale rapide et rapporte un bonus à chaque élimination.",
		unlockCost = 480,
		cost = 160,
		maxHp = 130,
		growTime = 5.5,
		role = "RAPID",
		accentColor = Color3.fromRGB(255, 215, 60),
		fireRate = 1.2,
		damage = 22,
		projectileSpeed = 54,
		shotsPerVolley = 2,
		volleyDelay = 0.16,
		killBonus = 15,
		projectileColor = Color3.fromRGB(255, 215, 60),
	},
	OignonPleureur = {
		id = "OignonPleureur",
		name = "Oignon Pleureur",
		shortTag = "REPOUSSE",
		icon = "🧅",
		description = "Pousse un sanglot tonitruant qui repousse les zombies proches (CD 5,5 s, Boss immunisés).",
		rarity = "Commun",
		element = "Neutre",
		category = "BrainrotCore",
		unlockCost = 720,
		shopPrice = 720,
		cost = 155,
		plantCost = 155,
		maxHp = 145,
		hp = 145,
		growTime = 4.0,
		role = "SUPPORT",
		accentColor = Color3.fromRGB(228, 174, 245),
		knockbackCd = 5.5,
		knockbackStuds = 5.0,
	},
	DioneeCroqueuse = {
		id = "DioneeCroqueuse",
		name = "Dionée Croqueuse",
		shortTag = "MÊLÉE",
		icon = "🪴",
		description = "Gobe un zombie proche en perçant l'armure puis mâche 4,5 s (dégâts plafonnés sur Boss).",
		rarity = "Epique",
		element = "Neutre",
		category = "BrainrotCore",
		unlockCost = 880,
		shopPrice = 880,
		cost = 230,
		plantCost = 230,
		maxHp = 170,
		hp = 170,
		growTime = 5.0,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(235, 68, 128),
		fireRate = 4.5,
		damage = 115,
		meleeRange = 11,
		chewDuration = 4.5,
		armorPiercing = true,
		projectileSpeed = 60,
		shotsPerVolley = 1,
		projectileColor = Color3.fromRGB(235, 68, 128),
	},
	ChampiAcide = {
		id = "ChampiAcide",
		name = "Champi Acide",
		shortTag = "ACIDE",
		icon = "🍄",
		description = "Projette des spores acides corrosives qui rongent les zombies.",
		unlockCost = 950,
		cost = 210,
		maxHp = 120,
		growTime = 5,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(165, 255, 55),
		defaultElement = "Acide",
		fireRate = 1.4,
		damage = 17,
		projectileSpeed = 42,
		shotsPerVolley = 2,
		volleyDelay = 0.14,
		projectileColor = Color3.fromRGB(165, 255, 55),
	},
	CitrouilleBunker = {
		id = "CitrouilleBunker",
		name = "Citrouille Bunker",
		shortTag = "BUNKER",
		icon = "🎃",
		description = "Mur blindé qui encaisse les chocs et octroie un bouclier à la plante juste derrière (CD 13,5 s).",
		rarity = "Rare",
		element = "Neutre",
		category = "BrainrotCore",
		unlockCost = 1150,
		shopPrice = 1150,
		cost = 220,
		plantCost = 220,
		maxHp = 390,
		hp = 390,
		growTime = 5.5,
		role = "TANK",
		accentColor = Color3.fromRGB(246, 134, 42),
		rearShieldHp = 140,
		rearShieldCd = 13.5,
	},
	OrchideeAimant = {
		id = "OrchideeAimant",
		name = "Orchidée Aimant",
		shortTag = "AIMANT",
		icon = "🧲",
		description = "Attire les orbes de loin et arrache boucliers, casseroles et miroirs métalliques (CD 7,5 s).",
		rarity = "Rare",
		element = "Neutre",
		category = "Cristal",
		unlockCost = 1300,
		shopPrice = 1300,
		cost = 240,
		plantCost = 240,
		maxHp = 110,
		hp = 110,
		growTime = 4.5,
		role = "SUPPORT",
		accentColor = Color3.fromRGB(238, 72, 178),
		magnetRange = 30,
		stripCd = 7.5,
	},
	MaisPopcorn = {
		id = "MaisPopcorn",
		name = "Maïs Popcorn",
		shortTag = "POPCORN",
		icon = "🌽",
		description = "Envoie des grains chauds : 1 tir sur 4 explose en AoE étourdissante (immunité 3,2 s après).",
		rarity = "Epique",
		element = "Feu",
		defaultElement = "Feu",
		category = "BrainrotCore",
		unlockCost = 1480,
		shopPrice = 1480,
		cost = 265,
		plantCost = 265,
		maxHp = 130,
		hp = 130,
		growTime = 5.0,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(255, 206, 52),
		fireRate = 1.50,
		damage = 30,
		projectileSpeed = 48,
		shotsPerVolley = 1,
		splashRadius = 4.5,
		stunEveryNShots = 4,
		stunDuration = 1.5,
		stunImmunitySec = 3.2,
		projectileColor = Color3.fromRGB(255, 198, 52),
	},
	BombaBrainrot = {
		id = "BombaBrainrot",
		name = "Bomba Brainrot",
		shortTag = "ZONE",
		icon = "💣",
		description = "Lance des charges incendiaires explosives infligeant des dégâts de zone.",
		unlockCost = 1650,
		cost = 300,
		maxHp = 150,
		growTime = 6,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(255, 105, 40),
		defaultElement = "Feu",
		splashRadius = 9,
		fireRate = 2.1,
		damage = 55,
		projectileSpeed = 36,
		shotsPerVolley = 1,
		projectileColor = Color3.fromRGB(255, 105, 40),
	},
	AnanasBass = {
		id = "AnanasBass",
		name = "Ananas Bass",
		shortTag = "SONIQUE",
		icon = "🍍",
		description = "Émet une onde de basses sur 3 lignes (CD 2,5 s) qui repousse et coupe les téléports VR.",
		rarity = "Epique",
		element = "Neutre",
		category = "Cyberpunk",
		unlockCost = 1950,
		shopPrice = 1950,
		cost = 315,
		plantCost = 315,
		maxHp = 145,
		hp = 145,
		growTime = 5.5,
		role = "AURA",
		accentColor = Color3.fromRGB(255, 196, 38),
		fireRate = 2.50,
		damage = 32,
		projectileSpeed = 56,
		shotsPerVolley = 1,
		sonicLaneRadius = 1,
		projectileColor = Color3.fromRGB(255, 196, 38),
	},
	LotusCristal = {
		id = "LotusCristal",
		name = "Lotus Cristal",
		shortTag = "PRISME",
		icon = "🪷",
		description = "Projette des éclats Gel et crée une zone qui ralentit et amplifie les dégâts (+20 %, non cumulable).",
		rarity = "Epique",
		element = "Gel",
		defaultElement = "Gel",
		category = "Cristal",
		unlockCost = 2400,
		shopPrice = 2400,
		cost = 340,
		plantCost = 340,
		maxHp = 135,
		hp = 135,
		growTime = 5.5,
		role = "SUPPORT",
		accentColor = Color3.fromRGB(132, 232, 255),
		fireRate = 1.65,
		damage = 22,
		projectileSpeed = 50,
		shotsPerVolley = 1,
		slowFactor = 0.52,
		slowDuration = 3.0,
		gelZoneAmplify = 0.20,
		projectileColor = Color3.fromRGB(132, 232, 255),
	},
	BananeGlissade = {
		id = "BananeGlissade",
		name = "Banane Glissade",
		shortTag = "GLISSADE",
		icon = "🍌",
		description = "Dépose une peau glissante devant elle (CD 6 s, 1 max) qui fait déraper Béliers et Perchistes.",
		rarity = "Rare",
		element = "Neutre",
		category = "BrainrotCore",
		unlockCost = 2850,
		shopPrice = 2850,
		cost = 280,
		plantCost = 280,
		maxHp = 125,
		hp = 125,
		growTime = 4.5,
		role = "SUPPORT",
		accentColor = Color3.fromRGB(255, 224, 62),
		slipCooldown = 6.0,
		slipPushStuds = 4.0,
	},
	RafflesiaToxique = {
		id = "RafflesiaToxique",
		name = "Rafflesia Toxique",
		shortTag = "ANTI-SOIN",
		icon = "🌺",
		description = "Souffle acide corrosif qui inflige Anti-Soin (4 s) et bloque Infirmiers & Régénérants.",
		rarity = "Legendaire",
		element = "Acide",
		defaultElement = "Acide",
		category = "Cyberpunk",
		unlockCost = 3600,
		shopPrice = 3600,
		cost = 390,
		plantCost = 390,
		maxHp = 165,
		hp = 165,
		growTime = 6.0,
		role = "SHOOTER",
		accentColor = Color3.fromRGB(174, 68, 226),
		fireRate = 1.70,
		damage = 42,
		projectileSpeed = 46,
		shotsPerVolley = 1,
		splashRadius = 7.5,
		antiHealDuration = 4.0,
		projectileColor = Color3.fromRGB(174, 255, 78),
	},
	DragonfruitOmega = {
		id = "DragonfruitOmega",
		name = "Dragonfruit Oméga",
		shortTag = "OMÉGA",
		icon = "🐉",
		description = "Élite Rebirth 1 : double rafale Brainrot + booste de +15 % les dégâts de la plante devant (non cumulable).",
		rarity = "Brainrot",
		element = "Brainrot",
		defaultElement = "Brainrot",
		category = "BrainrotCore",
		unlockCost = 4800,
		shopPrice = 4800,
		cost = 460,
		plantCost = 460,
		maxHp = 210,
		hp = 210,
		growTime = 6.5,
		role = "RAPID",
		accentColor = Color3.fromRGB(255, 62, 168),
		fireRate = 1.05,
		damage = 48,
		projectileSpeed = 62,
		shotsPerVolley = 2,
		volleyDelay = 0.14,
		frontBuffDamageBonus = 0.15,
		requiresRebirth = 1,
		projectileColor = Color3.fromRGB(255, 68, 212),
	},
} :: { [string]: PlantConfig }

GameConfig.ZOMBIES = {
	ZombieBasique = {
		id = "ZombieBasique",
		name = "Zombie Basique",
		description = "Marcheur classique attiré par ton cerveau et tes salades.",
		maxHp = 100,
		speed = 3.2,
		damage = 18,
		attackRate = 1.0,
		reward = 16,
		capsuleChance = 0.02,
		accentColor = Color3.fromRGB(115, 175, 105),
	},
	ZombieCone = {
		id = "ZombieCone",
		name = "Zombie Cône",
		description = "Protégé par un cône de chantier sur la tête, bien plus tenace.",
		maxHp = 220,
		speed = 2.7,
		damage = 22,
		attackRate = 1.0,
		reward = 30,
		capsuleChance = 0.04,
		accentColor = Color3.fromRGB(245, 145, 45),
	},
	ZombieConeTriple = {
		id = "ZombieConeTriple",
		name = "Zombie Cône ×3",
		description = "Empile trois cônes blindés pour absorber un déluge de tirs.",
		maxHp = 360,
		speed = 2.45,
		damage = 25,
		attackRate = 1.0,
		reward = 44,
		capsuleChance = 0.08,
		accentColor = Color3.fromRGB(255, 120, 30),
	},
	ZombieBouclier = {
		id = "ZombieBouclier",
		name = "Zombie Bouclier",
		description = "Porte un bouclier frontal (180 PV) qui bloque les tirs directs non perforants.",
		maxHp = 190,
		shieldHp = 180,
		speed = 2.55,
		damage = 22,
		attackRate = 1.0,
		reward = 46,
		capsuleChance = 0.10,
		accentColor = Color3.fromRGB(85, 165, 225),
	},
	ZombieSprinter = {
		id = "ZombieSprinter",
		name = "Zombie Sprinter",
		description = "Fonce à toute allure sur la ligne pour surprendre ta défense.",
		maxHp = 75,
		speed = 5.3,
		damage = 15,
		attackRate = 0.75,
		reward = 26,
		capsuleChance = 0.04,
		accentColor = Color3.fromRGB(235, 70, 95),
	},
	ZombieVRGlitch = {
		id = "ZombieVRGlitch",
		name = "Zombie VR Glitch",
		description = "Équipé d'un casque VR : se téléporte en avant par à-coups toutes les 3.8 s.",
		maxHp = 155,
		speed = 3.7,
		damage = 20,
		attackRate = 0.85,
		reward = 48,
		glitchInterval = 3.8,
		glitchJump = 6.5,
		capsuleChance = 0.14,
		accentColor = Color3.fromRGB(255, 55, 195),
	},
	ZombieInvoqueur = {
		id = "ZombieInvoqueur",
		name = "Zombie Invoqueur",
		description = "Invoque 2 Mini-Zombies sur sa ligne lorsqu'il tombe à 50 % de ses PV.",
		maxHp = 260,
		speed = 2.3,
		damage = 18,
		attackRate = 1.1,
		reward = 56,
		summonThreshold = 0.5,
		summonCount = 2,
		summonType = "ZombieMini",
		capsuleChance = 0.16,
		accentColor = Color3.fromRGB(145, 70, 235),
	},
	ZombieTresor = {
		id = "ZombieTresor",
		name = "Zombie Trésor",
		description = "Fuit à toute vitesse sans attaquer ! Élimine-le pour +80 $ et une Capsule Graine Rare.",
		maxHp = 165,
		speed = 4.6,
		damage = 0,
		attackRate = 1.0,
		reward = 80,
		isTreasure = true,
		capsuleChance = 0.75,
		accentColor = Color3.fromRGB(255, 210, 55),
	},
	ZombieMini = {
		id = "ZombieMini",
		name = "Mini-Zombie",
		description = "Petit sbire nerveux invoqué au combat par le Zombie Invoqueur.",
		maxHp = 50,
		speed = 4.1,
		damage = 10,
		attackRate = 0.85,
		reward = 8,
		isMini = true,
		capsuleChance = 0,
		accentColor = Color3.fromRGB(155, 220, 125),
	},
	ZombieBoss = {
		id = "ZombieBoss",
		name = "Méga-Zombie Boss",
		description = "Colosse brainrot massif capable de broyer une rangée entière.",
		maxHp = 760,
		speed = 2.1,
		damage = 45,
		attackRate = 1.2,
		reward = 150,
		capsuleChance = 1.0,
		accentColor = Color3.fromRGB(165, 55, 220),
	},
	ZombieInfirmier = {
		id = "ZombieInfirmier",
		name = "Zombie Infirmier Patch",
		description = "Soigneur de ligne qui diffuse une aura verte régénérant les zombies proches.",
		role = "Soigneur",
		rarity = "Rare",
		maxHp = 175,
		hp = 175,
		speed = 3.2,
		damage = 16,
		attackRate = 1.0,
		reward = 24,
		rewardCash = 24,
		minWave = 6,
		healAmount = 32,
		healRadius = 14,
		healInterval = 3.6,
		isBoss = false,
		capsuleChance = 0.14,
		accentColor = Color3.fromRGB(75, 255, 154),
	},
	ZombieParkour = {
		id = "ZombieParkour",
		name = "Zombie Perche Parkour",
		description = "Sprinte avec sa perche pour sauter 1 fois par-dessus ta première plante (interrompu par Gel).",
		role = "Sauteur",
		rarity = "Rare",
		maxHp = 145,
		hp = 145,
		speed = 4.6,
		damage = 16,
		attackRate = 0.90,
		reward = 32,
		rewardCash = 32,
		minWave = 6,
		canPoleVault = true,
		vaultDuration = 0.6,
		capsuleChance = 0.12,
		accentColor = Color3.fromRGB(255, 228, 46),
	},
	ZombieCatapulte = {
		id = "ZombieCatapulte",
		name = "Zombie Catapulte Pizza",
		description = "S'arrête à mi-ligne et catapulte des pizzas brûlantes sur tes plantes arrière (faible au Gel).",
		role = "Artilleur",
		rarity = "Epique",
		element = "Feu",
		weakElement = "Gel",
		resistElement = "Feu",
		maxHp = 215,
		hp = 215,
		speed = 2.6,
		damage = 22,
		attackRate = 1.1,
		reward = 52,
		rewardCash = 52,
		minWave = 7,
		lobRangeCol = 6.5,
		lobChargeSec = 1.0,
		lobInterval = 4.2,
		lobDamage = 24,
		capsuleChance = 0.16,
		accentColor = Color3.fromRGB(232, 54, 54),
	},
	ZombieChefMetal = {
		id = "ZombieChefMetal",
		name = "Zombie Chef Métal",
		description = "Protégé par une marmite blindée aimantable et sensible à l'Acide/Perforant.",
		role = "Tank",
		rarity = "Epique",
		maxHp = 260,
		hp = 260,
		speed = 2.9,
		damage = 22,
		attackRate = 1.0,
		reward = 48,
		rewardCash = 48,
		minWave = 8,
		shieldHp = 120,
		potArmor = true,
		weakElement = "Acide",
		capsuleChance = 0.15,
		accentColor = Color3.fromRGB(184, 198, 214),
	},
	ZombieBelier = {
		id = "ZombieBelier",
		name = "Zombie Bélier Frigo",
		description = "Charge avec sa porte de frigo contre la première ligne (stoppé par Glissade ou Gel).",
		role = "Chargeur",
		rarity = "Epique",
		maxHp = 310,
		hp = 310,
		speed = 2.7,
		damage = 35,
		attackRate = 1.05,
		reward = 56,
		rewardCash = 56,
		minWave = 8,
		ramCharge = true,
		ramSpeedMult = 2.1,
		ramCd = 6.5,
		capsuleChance = 0.16,
		accentColor = Color3.fromRGB(115, 206, 255),
	},
	ZombieBarilTox = {
		id = "ZombieBarilTox",
		name = "Zombie Baril Toxique",
		description = "Son baril éclate à sa mort en flaque toxique bloquant le soin des plantes proches (6 s).",
		role = "Toxique",
		rarity = "Epique",
		element = "Acide",
		weakElement = "Feu",
		maxHp = 245,
		hp = 245,
		speed = 2.8,
		damage = 20,
		attackRate = 1.0,
		reward = 50,
		rewardCash = 50,
		minWave = 9,
		antiHealOnDeath = true,
		antiHealRadius = 14,
		antiHealDuration = 6.0,
		capsuleChance = 0.16,
		accentColor = Color3.fromRGB(154, 245, 58),
	},
	ZombieCryo = {
		id = "ZombieCryo",
		name = "Zombie Cryo-Spray",
		description = "Gèle la plante devant lui (2,5 s) ; très vulnérable aux flammes.",
		role = "Contrôle",
		rarity = "Rare",
		element = "Gel",
		weakElement = "Feu",
		maxHp = 195,
		hp = 195,
		speed = 3.0,
		damage = 18,
		attackRate = 1.0,
		reward = 38,
		rewardCash = 38,
		minWave = 7,
		freezeRadius = 11,
		freezeInterval = 6.5,
		freezeDuration = 2.5,
		capsuleChance = 0.14,
		accentColor = Color3.fromRGB(98, 224, 255),
	},
	ZombieRoller = {
		id = "ZombieRoller",
		name = "Zombie Roller",
		description = "Fonce en patins et change de ligne vers un couloir moins défendu (freiné par le Gel).",
		role = "Agile",
		rarity = "Rare",
		maxHp = 150,
		hp = 150,
		speed = 4.8,
		damage = 16,
		attackRate = 0.9,
		reward = 34,
		rewardCash = 34,
		minWave = 6,
		laneSwitch = true,
		laneSwitchInterval = 4.5,
		capsuleChance = 0.12,
		accentColor = Color3.fromRGB(255, 118, 214),
	},
	ZombieAspiCash = {
		id = "ZombieAspiCash",
		name = "Zombie Aspi-Cash",
		description = "Aspire les orbes au sol et libère un gros pactole bonus (+120 %) une fois vaincu !",
		role = "Voleur",
		rarity = "Rare",
		maxHp = 180,
		hp = 180,
		speed = 3.4,
		damage = 16,
		attackRate = 1.0,
		reward = 36,
		rewardCash = 36,
		minWave = 7,
		stealOrbs = true,
		stealRadius = 18,
		stealCap = 120,
		capsuleChance = 0.16,
		accentColor = Color3.fromRGB(255, 216, 65),
	},
	ZombieTambour = {
		id = "ZombieTambour",
		name = "Zombie Tambour",
		description = "Son rythme accélère la marche des zombies proches (aura non cumulable).",
		role = "Aura",
		rarity = "Epique",
		maxHp = 235,
		hp = 235,
		speed = 2.9,
		damage = 18,
		attackRate = 1.0,
		reward = 46,
		rewardCash = 46,
		minWave = 9,
		speedAuraRadius = 16,
		speedAuraMult = 1.28,
		capsuleChance = 0.15,
		accentColor = Color3.fromRGB(255, 136, 52),
	},
	ZombieRuche = {
		id = "ZombieRuche",
		name = "Zombie Ruche",
		description = "Libère des mini-drones sur 3 lignes (strictement plafonnés à 6 actifs par parcelle).",
		role = "Invocateur",
		rarity = "Epique",
		maxHp = 275,
		hp = 275,
		speed = 2.6,
		damage = 20,
		attackRate = 1.0,
		reward = 54,
		rewardCash = 54,
		minWave = 10,
		droneCount = 2,
		droneThreshold = 0.5,
		droneType = "ZombieMini",
		capsuleChance = 0.18,
		accentColor = Color3.fromRGB(244, 198, 56),
	},
	ZombieMiroir = {
		id = "ZombieMiroir",
		name = "Zombie Miroir",
		description = "Renvoie les tirs directs simples (traversé par cloche, mêlée, onde sonore, Acide ou Aimant).",
		role = "Déflecteur",
		rarity = "Legendaire",
		maxHp = 290,
		hp = 290,
		speed = 2.7,
		damage = 24,
		attackRate = 1.0,
		reward = 68,
		rewardCash = 68,
		minWave = 11,
		mirrorReflect = true,
		mirrorMaxReflects = 5,
		capsuleChance = 0.22,
		accentColor = Color3.fromRGB(164, 244, 255),
	},
	ZombieFumee = {
		id = "ZombieFumee",
		name = "Zombie Fumée",
		description = "Esquive dans un écran de fumée certains tirs directs (annulé par Gel, cloche ou onde).",
		role = "Furtif",
		rarity = "Rare",
		maxHp = 175,
		hp = 175,
		speed = 3.5,
		damage = 18,
		attackRate = 0.95,
		reward = 42,
		rewardCash = 42,
		minWave = 8,
		smokeDodgeChance = 0.45,
		smokeDodgeCooldown = 1.2,
		capsuleChance = 0.14,
		accentColor = Color3.fromRGB(142, 132, 178),
	},
	ZombieGigogne = {
		id = "ZombieGigogne",
		name = "Zombie Gigogne",
		description = "Sous 35 % PV, se sépare 1 fois en 2 mini-zombies gigognes rapides.",
		role = "Scission",
		rarity = "Epique",
		maxHp = 340,
		hp = 340,
		speed = 2.5,
		damage = 24,
		attackRate = 1.0,
		reward = 62,
		rewardCash = 62,
		minWave = 10,
		splitThreshold = 0.35,
		splitCount = 2,
		variantScaleFactor = 0.55,
		capsuleChance = 0.20,
		accentColor = Color3.fromRGB(238, 88, 72),
	},
	ZombieTitanChantier = {
		id = "ZombieTitanChantier",
		name = "Titan du Chantier",
		description = "Mini-Boss Vagues 8, 12, 16+ : frappe au marteau-piqueur sur 2 cases devant lui toutes les 6 s.",
		role = "MiniBoss",
		rarity = "Brainrot",
		maxHp = 1150,
		hp = 1150,
		speed = 1.9,
		damage = 42,
		attackRate = 1.2,
		reward = 135,
		rewardCash = 135,
		minWave = 8,
		isBoss = false,
		isMiniBoss = true,
		slamInterval = 6.0,
		slamChargeSec = 1.0,
		slamTileRange = 2,
		slamDamage = 34,
		slamStunSec = 1.6,
		capsuleChance = 0.85,
		accentColor = Color3.fromRGB(255, 168, 36),
	},
} :: { [string]: ZombieConfig }

GameConfig.ZOMBIE_MUTATIONS = {
	Carapace = {
		id = "Carapace",
		name = "Carapace Blindée",
		description = "Réduit les dégâts subis grâce à une croûte minérale.",
		color = Color3.fromRGB(145, 165, 185),
	},
	Sauteur = {
		id = "Sauteur",
		name = "Sauteur Agile",
		description = "Bondit par-dessus la première plante rencontrée.",
		color = Color3.fromRGB(95, 225, 255),
	},
	Ignifuge = {
		id = "Ignifuge",
		name = "Peau Ignifugée",
		description = "Résiste fortement aux attaques et brûlures de Feu.",
		color = Color3.fromRGB(255, 115, 45),
	},
	Antigivre = {
		id = "Antigivre",
		name = "Sang Antigivre",
		description = "Immunité partielle contre les ralentissements de Gel.",
		color = Color3.fromRGB(130, 210, 255),
	},
	Regenerant = {
		id = "Regenerant",
		name = "Régénérant",
		description = "Récupère lentement ses PV tant qu'il reste en vie.",
		color = Color3.fromRGB(90, 240, 125),
	},
	SurchargeBrainrot = {
		id = "SurchargeBrainrot",
		name = "Surcharge Brainrot",
		description = "Boost de vitesse et d'attaque instable à haute énergie.",
		color = Color3.fromRGB(215, 75, 255),
	},
} :: { [string]: ZombieMutationConfig }

-- Alias de compatibilité ascendante pour les 4 anciennes mauvaises herbes
GameConfig.WEED_LEGACY_ALIASES = {
	HerbeHurlante = "Paniquille",
	RonceBrainrot = "RonceRage",
	MandragoreDoree = "DivaFleur",
	TruffeSkibidi = "TruffeRoi",
}

GameConfig.WEED_TYPES = {
	Paniquille = {
		id = "Paniquille",
		name = "Paniquille",
		description = "Herbe hystérique rose et verte qui pousse un cri suraigu en prolongeant le combo (+0,5 s) !",
		reward = 5,
		cashReward = 5,
		weight = 26,
		rarity = "Commun",
		color = Color3.fromRGB(78, 209, 68),
		organPartChance = 0.08,
		organChance = 0.08,
		comboGraceBonus = 0.5,
		holdDuration = 0.28,
	},
	PitiePousse = {
		id = "PitiePousse",
		name = "Pitié-Pousse",
		description = "Supplie avec ses grands yeux larmoyants : 35 % de chance d'offrir 1 Goutte de Rosée !",
		reward = 6,
		cashReward = 6,
		weight = 22,
		rarity = "Commun",
		color = Color3.fromRGB(109, 230, 156),
		organPartChance = 0.08,
		organChance = 0.08,
		dewChance = 0.35,
		holdDuration = 0.30,
	},
	RonflHerbe = {
		id = "RonflHerbe",
		name = "Ronfl'Herbe",
		description = "Râle en bonnet de nuit si on la réveille : 40 % de chance de lâcher 1 Éclat de Compost !",
		reward = 7,
		cashReward = 7,
		weight = 18,
		rarity = "Commun",
		color = Color3.fromRGB(116, 184, 110),
		organPartChance = 0.10,
		organChance = 0.10,
		compostChance = 0.40,
		holdDuration = 0.35,
	},
	RougiPousse = {
		id = "RougiPousse",
		name = "Rougi-Pousse",
		description = "Ultra-timide, elle rougit et offre 1 Goutte de Rosée fraîche garantie !",
		reward = 9,
		cashReward = 9,
		weight = 11,
		rarity = "PeuCommun",
		color = Color3.fromRGB(255, 134, 168),
		organPartChance = 0.15,
		organChance = 0.15,
		guaranteedDew = 1,
		holdDuration = 0.35,
	},
	RigolHerbe = {
		id = "RigolHerbe",
		name = "Rigol'Herbe",
		description = "Rire nerveux contagieux : +18 % vitesse Hub (15 s) et fenêtre de combo élargie à 6 s !",
		reward = 10,
		cashReward = 10,
		weight = 9,
		rarity = "PeuCommun",
		color = Color3.fromRGB(244, 232, 68),
		organPartChance = 0.20,
		organChance = 0.20,
		speedBuffPct = 0.18,
		speedBuffSec = 15,
		comboWindowBonusSec = 2.0,
		holdDuration = 0.40,
	},
	RonceRage = {
		id = "RonceRage",
		name = "Ronce-Rage",
		description = "Enragée et piquante : +10 % cadence de tir (20 s prochaine vague) ou 20 % Engrais !",
		reward = 14,
		cashReward = 14,
		weight = 5,
		rarity = "Rare",
		color = Color3.fromRGB(194, 62, 138),
		organPartChance = 0.45,
		organChance = 0.45,
		fireRateBuffPct = 0.10,
		fireRateBuffSec = 20,
		fertilizerChance = 0.20,
		holdDuration = 0.55,
	},
	CramponPousse = {
		id = "CramponPousse",
		name = "Crampon-Pousse",
		description = "Rebelle tenace (0,75 s) : 30 % Engrais, 75 % ⚙️ et compte ×2 pour tes quêtes d'arrachage !",
		reward = 16,
		cashReward = 16,
		weight = 4,
		rarity = "Rare",
		color = Color3.fromRGB(238, 128, 48),
		organPartChance = 0.75,
		organChance = 0.75,
		fertilizerChance = 0.30,
		questPullCount = 2,
		holdDuration = 0.75,
	},
	ChocRacine = {
		id = "ChocRacine",
		name = "Choc-Racine",
		description = "Électrisée ! Donne 1 Fragment ADN (4/4 → Bon Labo -50 % cash) !",
		reward = 22,
		cashReward = 22,
		weight = 2.5,
		rarity = "Epique",
		color = Color3.fromRGB(82, 224, 255),
		organPartChance = 0.70,
		organChance = 0.70,
		dnaFragments = 1,
		holdDuration = 0.55,
	},
	DivaFleur = {
		id = "DivaFleur",
		name = "Diva-Fleur",
		description = "Diva dramatique dorée : 1 Fragment Capsule Rare (5/5 → Capsule Rare) + Titre Opéra !",
		reward = 28,
		cashReward = 28,
		weight = 1.7,
		rarity = "Epique",
		color = Color3.fromRGB(255, 198, 68),
		organPartChance = 0.85,
		organChance = 0.85,
		capsuleFragments = 1,
		unlocksTitle = "OperaCritic",
		holdDuration = 0.60,
	},
	TruffeRoi = {
		id = "TruffeRoi",
		name = "Truffe-Roi",
		description = "Truffe royale ultra-rare : +1 ⚙️ garanti (20 % ×2), 2 Frag. Capsule, 1 Frag. ADN & Couronne !",
		reward = 45,
		cashReward = 45,
		weight = 0.8,
		rarity = "Brainrot",
		color = Color3.fromRGB(192, 92, 255),
		organPartChance = 1.00,
		organChance = 1.00,
		bonusTwoPartsChance = 0.20,
		capsuleFragments = 2,
		dnaFragments = 1,
		unlocksTitle = "TruffleKing",
		unlocksPorchDeco = "TruffeRoiCrown",
		holdDuration = 0.85,
	},
} :: { [string]: WeedConfig }

-- Plafonds anti-inflation WeedZone (PLAN_10_HERBES_CRIARDES.md)
GameConfig.WEED_RESOURCE_CAPS = {
	dew = 3,
	compostPerFertilizer = 4,
	fertilizerCap15m = 3,
	organCap15m = 12,
	window15mSec = 900,
	dnaPerVoucher = 4,
	capsuleFragmentsPerCapsule = 5,
	capsuleCap1h = 1,
	window1hSec = 3600,
	minSpacingStuds = 4.8,
	borderMarginStuds = 2.5,
	rarityQuotas = {
		Commun = { min = 9, max = 11 },
		PeuCommun = { min = 2, max = 4 },
		Rare = { min = 1, max = 2 },
		Epique = { min = 0, max = 1 },
		Brainrot = { min = 0, max = 1 },
	},
}

-- Seuil de garantie (pity) : 1 Pièce d'Organe ⚙️ offerte au bout de 6 herbes sans drop
GameConfig.WEED_ORGAN_PITY_PULLS = 6

GameConfig.WEED_COMBO = {
	WINDOW_SECONDS = 4.0,
	TIERS = {
		{ minCount = 10, multiplier = 1.5 },
		{ minCount = 6, multiplier = 1.3 },
		{ minCount = 3, multiplier = 1.15 },
	},
}

function GameConfig.GetWeedComboMultiplier(comboCount: number): number
	local count = math.max(1, math.floor(comboCount))
	for _, tier in ipairs(GameConfig.WEED_COMBO.TIERS) do
		if count >= tier.minCount then
			return tier.multiplier
		end
	end
	return 1.0
end

GameConfig.WEED_SCREAM_PHRASES = {
	"AAAAAH ! PAS LA TONDEUSE !",
	"SKIBIDI-AU-SECOURS !!",
	"LÂCHE MES RACINES, FRÉROT !",
	"MON CERVEAU DE SALADE !",
	"TUNG TUNG TUNG, JE ME CASSE !",
	"MAIS J'AVAIS RIEN FAIT !!",
	"OH NON, PAS LE DÉSHERBAGE !",
}

GameConfig.WEED_SCREAM_PHRASES_BY_RARITY = {
	Commun = {
		"AAAAAH ! PAS LA TONDEUSE !",
		"LÂCHE MES RACINES, FRÉROT !",
		"MAIS J'AVAIS RIEN FAIT !!",
		"OH NON, PAS LE DÉSHERBAGE !",
	},
	Rare = {
		"SKIBIDI-AU-SECOURS !!",
		"MES ÉPINES BRAINROT !!",
		"TUNG TUNG TUNG, JE ME CASSE !",
	},
	Epique = {
		"MON CERVEAU DORÉ DE SALADE !",
		"AAAH ! PAS UNE MANDRAGORE !!",
		"TU VAS ME PAYER EN ORBES !",
	},
	Brainrot = {
		"👑 OMEGA-SKIBIDI-TRUFFEEEE !!",
		"NOOOON ! MA COURONNE NÉON !!",
		"SIGMA DÉSHERBEUR DÉTECTÉ !!",
	},
}

function GameConfig.GetWaveClearBonus(waveNumber: number): number
	local wave = math.max(1, math.floor(waveNumber))
	return GameConfig.ECONOMY.WAVE_CLEAR_BONUS_BASE + wave * GameConfig.ECONOMY.WAVE_CLEAR_BONUS_PER_WAVE
end

function GameConfig.GetZombieWaveReward(zombieId: string, waveNumber: number): number
	local wave = math.max(1, math.floor(waveNumber))
	local cfg = GameConfig.ZOMBIES[zombieId] or GameConfig.ZOMBIES.ZombieBasique
	local baseReward = if cfg then (cfg.reward or 16) else 16
	return math.round(baseReward * (1 + (wave - 1) * GameConfig.ECONOMY.WAVE_ZOMBIE_REWARD_SCALING))
end

function GameConfig.GetAverageWeedReward(): number
	local totalWeighted = 0
	local totalWeight = 0
	for _, cfg in pairs(GameConfig.WEED_TYPES) do
		local w = math.max(0, cfg.weight or 0)
		totalWeighted += (cfg.reward or 0) * w
		totalWeight += w
	end
	if totalWeight <= 0 then
		return 0
	end
	return totalWeighted / totalWeight
end

function GameConfig.GetPlantEconomyMetrics(plantId: string): {
	id: string,
	cost: number,
	unlockCost: number,
	role: PlantRole,
	incomePerSec: number,
	roiSeconds: number,
	dps: number,
	dpsPer100Cash: number,
}?
	local plant = GameConfig.PLANTS[plantId]
	if not plant then
		return nil
	end

	local incomePerSec: number
	if plant.role == "FARM" and (plant.sunProduction or 0) > 0 and (plant.sunInterval or 0) > 0 then
		incomePerSec = (plant.sunProduction :: number) / (plant.sunInterval :: number)
	else
		incomePerSec = GameConfig.ECONOMY.PLANT_HARVEST_VALUE / GameConfig.ECONOMY.PLANT_HARVEST_INTERVAL
	end

	local roiSeconds = if incomePerSec > 0 then plant.cost / incomePerSec else math.huge

	local dps = 0
	if (plant.damage or 0) > 0 and (plant.fireRate or 0) > 0 then
		local shots = plant.shotsPerVolley or 1
		dps = ((plant.damage :: number) * shots) / (plant.fireRate :: number)
	end

	local dpsPer100Cash = if plant.cost > 0 then (dps / plant.cost) * 100 else 0

	return {
		id = plant.id,
		cost = plant.cost,
		unlockCost = plant.unlockCost,
		role = plant.role,
		incomePerSec = incomePerSec,
		roiSeconds = roiSeconds,
		dps = dps,
		dpsPer100Cash = dpsPer100Cash,
	}
end

function GameConfig.GetWaveDefinition(waveNumber: number): WaveDefinition
	local wave = math.max(1, math.floor(waveNumber))
	local zombies: { string } = {}

	local baseCount = 4 + math.floor(wave * 1.6)
	if wave <= 2 then
		-- Vagues 1 et 2 conservées à l'identique pour la progression de départ
		for i = 1, baseCount do
			if wave >= 2 and i % 3 == 0 then
				table.insert(zombies, "ZombieCone")
			else
				table.insert(zombies, "ZombieBasique")
			end
		end
	elseif wave == 3 then
		-- Lissage Vague 3 : 7 zombies de ligne + 1 ZombieTrésor (= 8 au total),
		-- avec exactement 1× ZombieConeTriple et 1× ZombieBouclier
		local v3Count = 7
		for i = 1, v3Count do
			if i == 4 then
				table.insert(zombies, "ZombieConeTriple")
			elseif i == 6 then
				table.insert(zombies, "ZombieBouclier")
			elseif i % 2 == 0 then
				table.insert(zombies, "ZombieCone")
			else
				table.insert(zombies, "ZombieBasique")
			end
		end
		table.insert(zombies, "ZombieTresor")
	else
		local hasConeTriple = false
		local hasBouclier = false
		local hasVRGlitch = false
		local hasInvoqueur = false
		local hasInfirmier = false
		local hasParkour = false
		local hasCatapulte = false
		local hasRoller = false
		local hasCryo = false
		local hasAspiCash = false
		local hasChefMetal = false
		local hasBelier = false
		local hasFumee = false
		local hasBaril = false
		local hasTambour = false
		local hasRuche = false
		local hasGigogne = false
		local hasMiroir = false

		for i = 1, baseCount do
			local zType = "ZombieBasique"
			if wave >= 11 and i % 16 == 0 then
				zType = "ZombieMiroir"
				hasMiroir = true
			elseif wave >= 10 and i % 15 == 0 then
				zType = "ZombieGigogne"
				hasGigogne = true
			elseif wave >= 10 and i % 14 == 0 then
				zType = "ZombieRuche"
				hasRuche = true
			elseif wave >= 9 and i % 13 == 0 then
				zType = "ZombieTambour"
				hasTambour = true
			elseif wave >= 9 and i % 12 == 0 then
				zType = "ZombieBarilTox"
				hasBaril = true
			elseif wave >= 8 and i % 11 == 0 then
				zType = "ZombieBelier"
				hasBelier = true
			elseif wave >= 8 and i % 10 == 5 then
				zType = "ZombieChefMetal"
				hasChefMetal = true
			elseif wave >= 8 and i % 9 == 4 then
				zType = "ZombieFumee"
				hasFumee = true
			elseif wave >= 7 and i % 10 == 0 then
				zType = "ZombieCatapulte"
				hasCatapulte = true
			elseif wave >= 7 and i % 8 == 3 then
				zType = "ZombieCryo"
				hasCryo = true
			elseif wave >= 7 and i % 9 == 6 then
				zType = "ZombieAspiCash"
				hasAspiCash = true
			elseif wave >= 6 and i % 9 == 0 then
				zType = "ZombieParkour"
				hasParkour = true
			elseif wave >= 6 and i % 7 == 3 then
				zType = "ZombieRoller"
				hasRoller = true
			elseif wave >= 6 and i % 8 == 0 then
				zType = "ZombieInfirmier"
				hasInfirmier = true
			elseif wave >= 4 and i % 7 == 0 then
				zType = "ZombieInvoqueur"
				hasInvoqueur = true
			elseif wave >= 4 and i % 6 == 0 then
				zType = "ZombieVRGlitch"
				hasVRGlitch = true
			elseif wave >= 4 and i % 5 == 0 then
				zType = "ZombieSprinter"
			elseif i % 4 == 0 then
				zType = "ZombieBouclier"
				hasBouclier = true
			elseif i % 5 == 2 then
				zType = "ZombieConeTriple"
				hasConeTriple = true
			elseif i % 3 == 0 then
				zType = "ZombieCone"
			end
			table.insert(zombies, zType)
		end

		-- Garanties de variété dès la Vague 4 (V6+ Parkour/Roller/Infirmier, V7+ Cryo/Aspi/Catapulte, V8+ Chef/Bélier/Fumée/Titan, V9+ Baril/Tambour, V10+ Ruche/Gigogne, V11+ Miroir)
		if not hasConeTriple and #zombies >= 2 then
			zombies[2] = "ZombieConeTriple"
		end
		if not hasBouclier and #zombies >= 4 then
			zombies[4] = "ZombieBouclier"
		end
		if wave >= 4 then
			if not hasVRGlitch and #zombies >= 3 then
				zombies[3] = "ZombieVRGlitch"
			end
			if not hasInvoqueur and #zombies >= 5 then
				zombies[5] = "ZombieInvoqueur"
			end
		end
		if wave >= 6 then
			if not hasInfirmier then
				table.insert(zombies, math.min(#zombies + 1, 6), "ZombieInfirmier")
			end
			if not hasParkour then
				table.insert(zombies, math.min(#zombies + 1, 7), "ZombieParkour")
			end
			if not hasRoller then
				table.insert(zombies, math.min(#zombies + 1, 8), "ZombieRoller")
			end
		end
		if wave >= 7 then
			if not hasCatapulte then
				table.insert(zombies, math.min(#zombies + 1, 9), "ZombieCatapulte")
			end
			if not hasCryo then
				table.insert(zombies, math.min(#zombies + 1, 10), "ZombieCryo")
			end
			if not hasAspiCash then
				table.insert(zombies, math.min(#zombies + 1, 11), "ZombieAspiCash")
			end
		end
		if wave >= 8 then
			if not hasChefMetal then
				table.insert(zombies, math.min(#zombies + 1, 12), "ZombieChefMetal")
			end
			if not hasBelier then
				table.insert(zombies, math.min(#zombies + 1, 13), "ZombieBelier")
			end
			if not hasFumee then
				table.insert(zombies, math.min(#zombies + 1, 14), "ZombieFumee")
			end
		end
		if wave >= 9 then
			if not hasBaril then
				table.insert(zombies, math.min(#zombies + 1, 15), "ZombieBarilTox")
			end
			if not hasTambour then
				table.insert(zombies, math.min(#zombies + 1, 16), "ZombieTambour")
			end
		end
		if wave >= 10 then
			if not hasRuche then
				table.insert(zombies, math.min(#zombies + 1, 17), "ZombieRuche")
			end
			if not hasGigogne then
				table.insert(zombies, math.min(#zombies + 1, 18), "ZombieGigogne")
			end
		end
		if wave >= 11 and not hasMiroir then
			table.insert(zombies, math.min(#zombies + 1, 19), "ZombieMiroir")
		end

		-- Zombie Trésor sur les vagues impaires ou multiples de 3 (Vagues 5, 6, 7, 9...)
		if wave % 2 == 1 or wave % 3 == 0 then
			table.insert(zombies, "ZombieTresor")
		end

		-- Mini-Boss Titan du Chantier sur Vagues 8, 12, 16, 20, 24+
		if wave >= 8 and wave % 4 == 0 then
			table.insert(zombies, "ZombieTitanChantier")
		end

		-- Boss toutes les 5 vagues
		if wave % 5 == 0 then
			local bossCount = math.max(1, math.floor(wave / 5))
			for _ = 1, bossCount do
				table.insert(zombies, "ZombieBoss")
			end
		end
	end

	-- Intervalle de spawn resserré à 2.40 s dès la Vague 1 (Phase 1 Mini-polish Boucle A)
	local spawnInterval = math.max(0.85, 2.40 - (wave - 1) * 0.11)
	local clearBonus = GameConfig.GetWaveClearBonus(wave)
	local hpMultiplier = 1 + (wave - 1) * 0.12

	return {
		zombies = zombies,
		spawnInterval = spawnInterval,
		clearBonus = clearBonus,
		hpMultiplier = hpMultiplier,
	}
end

-- ============================================================================
-- Outils de Jardinier (Arrosoir & Engrais) (Étape 9)
-- ============================================================================

GameConfig.GARDEN_TOOLS = {
	WateringCan = {
		id = "WateringCan",
		offerId = "perm_watering_can",
		name = "Arrosoir Brainrot",
		icon = "🚿",
		description = "Applique Arrosée (60 s, CD 15 s/plante) : -35 % sur le temps de récolte.",
		price = 120,
		duration = 60,
		cooldown = 15,
		harvestReduction = 0.35,
	},
	Fertilizer = {
		id = "Fertilizer",
		offerId = "perm_fertilizer_1",
		name = "Engrais Brainrot",
		icon = "✨",
		description = "Appliqué sur une plante pour 3 récoltes : +15 % rendement et +25 % Récolte Dorée (x2 $).",
		price = 60,
		charges = 3,
		yieldBonus = 0.15,
		goldenChance = 0.25,
		goldenMultiplier = 2.0,
	},
}

-- ============================================================================
-- Catégories Esthétiques V1.0 & Boutique Stock Tournant (Étape 8)
-- ============================================================================

GameConfig.AESTHETIC_CATEGORIES_V1 = {
	"BrainrotCore",
	"FrutigerAero",
	"Cyberpunk",
	"Cristal",
}

GameConfig.CATEGORY_META = {
	BrainrotCore = {
		id = "BrainrotCore",
		label = "Brainrot Core",
		color = Color3.fromRGB(220, 75, 255),
	},
	FrutigerAero = {
		id = "FrutigerAero",
		label = "Frutiger Aero",
		color = Color3.fromRGB(65, 210, 255),
	},
	Cyberpunk = {
		id = "Cyberpunk",
		label = "Cyberpunk",
		color = Color3.fromRGB(255, 65, 165),
	},
	Cristal = {
		id = "Cristal",
		label = "Cristal",
		color = Color3.fromRGB(145, 235, 255),
	},
}

GameConfig.SHOP_RESTOCK_INTERVAL = 180

-- ============================================================================
-- Double Météo : Météo Locale de Parcelle + Météo Globale Serveur (Étape 19)
-- ============================================================================

GameConfig.GLOBAL_WEATHER_INTERVAL = 240
GameConfig.GLOBAL_WEATHER_DURATION = 120

GameConfig.LOCAL_WEATHERS = {
	PluieFrutigerAero = {
		id = "PluieFrutigerAero",
		name = "Pluie Frutiger Aero",
		icon = "💧",
		description = "Arrose gratuitement toutes tes plantes (-35 % temps de récolte) + boost Capsules Frutiger Aero !",
		color = Color3.fromRGB(65, 215, 255),
		freeWatering = true,
		boostCategory = "FrutigerAero",
		capsuleBonus = 0.08,
		particleKind = "Rain",
		lighting = {
			clockTime = 13.5,
			fogColor = Color3.fromRGB(150, 225, 250),
			fogEnd = 240,
			ambient = Color3.fromRGB(120, 195, 225),
			brightness = 2.2,
			tintColor = Color3.fromRGB(220, 248, 255),
		},
	},
	PluieOrbes = {
		id = "PluieOrbes",
		name = "Pluie d'Orbes ×2",
		icon = "💰",
		description = "Double la valeur de tous les orbes de BrainCash et accélère leur apparition !",
		color = Color3.fromRGB(255, 212, 58),
		orbMultiplier = 2.0,
		ambientOrbMult = 0.5,
		particleKind = "Gold",
		lighting = {
			clockTime = 15.0,
			fogColor = Color3.fromRGB(255, 232, 165),
			fogEnd = 300,
			ambient = Color3.fromRGB(195, 175, 120),
			brightness = 2.4,
			tintColor = Color3.fromRGB(255, 246, 218),
		},
	},
	BrouillardViolet = {
		id = "BrouillardViolet",
		name = "Brouillard Violet",
		icon = "🌫️",
		description = "Brume mystique (+15 % Capsules Graines Rares, affinité Cristal).",
		color = Color3.fromRGB(175, 95, 255),
		capsuleBonus = 0.15,
		boostCategory = "Cristal",
		particleKind = "Mist",
		lighting = {
			clockTime = 18.4,
			fogColor = Color3.fromRGB(130, 82, 175),
			fogEnd = 320,
			ambient = Color3.fromRGB(150, 120, 175),
			brightness = 2.0,
			tintColor = Color3.fromRGB(235, 210, 255),
		},
	},
	SprintZombie = {
		id = "SprintZombie",
		name = "Sprint Zombie",
		icon = "⚡",
		description = "Zombies +25 % plus rapides, mais +35 % BrainCash lâché à l'élimination !",
		color = Color3.fromRGB(255, 95, 72),
		zombieSpeedMult = 1.25,
		zombieRewardMult = 1.35,
		particleKind = "Wind",
		lighting = {
			clockTime = 17.8,
			fogColor = Color3.fromRGB(210, 115, 92),
			fogEnd = 220,
			ambient = Color3.fromRGB(165, 105, 95),
			brightness = 1.9,
			tintColor = Color3.fromRGB(255, 222, 210),
		},
	},
	BoostSolaire = {
		id = "BoostSolaire",
		name = "Boost Solaire",
		icon = "☀️",
		description = "Accélère de +50 % la vitesse de croissance/récolte de toute la parcelle.",
		color = Color3.fromRGB(255, 195, 65),
		harvestSpeedMult = 1.5,
		particleKind = "Sun",
		lighting = {
			clockTime = 12.2,
			fogColor = Color3.fromRGB(255, 240, 195),
			fogEnd = 360,
			ambient = Color3.fromRGB(200, 188, 145),
			brightness = 2.6,
			tintColor = Color3.fromRGB(255, 250, 225),
		},
	},
	BrainrotOverdrive = {
		id = "BrainrotOverdrive",
		name = "Brainrot Overdrive",
		icon = "🌀",
		description = "Cadence plantes +25 %, crits Brainrot +20 %, +20 % Capsules, zombies +15 % vitesse !",
		color = Color3.fromRGB(235, 65, 255),
		fireRateMult = 1.25,
		brainrotCritBonus = 0.20,
		zombieSpeedMult = 1.15,
		capsuleBonus = 0.20,
		boostCategory = "BrainrotCore",
		particleKind = "Glitch",
		lighting = {
			clockTime = 20.5,
			fogColor = Color3.fromRGB(165, 58, 205),
			fogEnd = 190,
			ambient = Color3.fromRGB(145, 75, 175),
			brightness = 1.75,
			tintColor = Color3.fromRGB(246, 208, 255),
		},
	},
}

GameConfig.GLOBAL_WEATHERS = {
	OrageCyberpunk = {
		id = "OrageCyberpunk",
		name = "Orage Cyberpunk",
		icon = "⚡",
		description = "Événement serveur : Boutique & Capsules orientées Cyberpunk (+10 % Capsules) !",
		color = Color3.fromRGB(255, 65, 165),
		boostCategory = "Cyberpunk",
		capsuleBonus = 0.10,
		particleKind = "Glitch",
		lighting = {
			clockTime = 21.0,
			fogColor = Color3.fromRGB(145, 52, 130),
			fogEnd = 220,
			ambient = Color3.fromRGB(125, 75, 145),
			brightness = 1.7,
			tintColor = Color3.fromRGB(255, 214, 240),
		},
	},
	EclipseBrainrot = {
		id = "EclipseBrainrot",
		name = "Éclipse Brainrot",
		icon = "🌑",
		description = "Événement serveur : Boutique & Capsules Brainrot Core (+15 % Capsules) !",
		color = Color3.fromRGB(205, 75, 255),
		boostCategory = "BrainrotCore",
		capsuleBonus = 0.15,
		particleKind = "Mist",
		lighting = {
			clockTime = 22.0,
			fogColor = Color3.fromRGB(95, 52, 145),
			fogEnd = 320,
			ambient = Color3.fromRGB(135, 105, 170),
			brightness = 1.95,
			tintColor = Color3.fromRGB(232, 205, 255),
		},
	},
	PluieCristal = {
		id = "PluieCristal",
		name = "Pluie Cristal",
		icon = "💎",
		description = "Événement serveur : Boutique & Capsules Cristal (+10 % Capsules) !",
		color = Color3.fromRGB(145, 235, 255),
		boostCategory = "Cristal",
		capsuleBonus = 0.10,
		particleKind = "Rain",
		lighting = {
			clockTime = 14.5,
			fogColor = Color3.fromRGB(170, 230, 255),
			fogEnd = 260,
			ambient = Color3.fromRGB(145, 195, 225),
			brightness = 2.15,
			tintColor = Color3.fromRGB(224, 248, 255),
		},
	},
	SoleilFrutiger = {
		id = "SoleilFrutiger",
		name = "Soleil Frutiger Aero",
		icon = "🫧",
		description = "Événement serveur : Boutique & Capsules Frutiger Aero (+10 % Capsules) !",
		color = Color3.fromRGB(65, 210, 255),
		boostCategory = "FrutigerAero",
		capsuleBonus = 0.10,
		particleKind = "Sun",
		lighting = {
			clockTime = 13.0,
			fogColor = Color3.fromRGB(175, 238, 250),
			fogEnd = 320,
			ambient = Color3.fromRGB(155, 208, 225),
			brightness = 2.35,
			tintColor = Color3.fromRGB(228, 252, 255),
		},
	},
}

GameConfig.SHOP_RARITY_COLORS = {
	Commun = Color3.fromRGB(165, 175, 195),
	Rare = Color3.fromRGB(70, 160, 255),
	Epique = Color3.fromRGB(178, 85, 255),
	Legendaire = Color3.fromRGB(255, 195, 45),
	Mythique = Color3.fromRGB(255, 65, 210),
	Brainrot = Color3.fromRGB(255, 65, 210),
}

local function computeOfferSeedRarity(dna: { [string]: any }): string
	local score = (dna.Degats or 1) + (dna.Cadence or 1) + (dna.Vitalite or 1) + (dna.Rendement or 1)
	if dna.Element and dna.Element ~= "Neutre" then
		score += 2
	end
	if dna.TraitSpecial and dna.TraitSpecial ~= "Aucun" then
		score += 3
	end
	if score >= 21 then
		return "Brainrot"
	elseif score >= 18 then
		return "Mythique"
	elseif score >= 15 then
		return "Legendaire"
	elseif score >= 12 then
		return "Epique"
	elseif score >= 8 then
		return "Rare"
	end
	return "Commun"
end

function GameConfig.GenerateRotatingShopOffers(cycleId: number, featuredCategory: string?): { any }
	local cycle = math.max(1, math.floor(cycleId))
	local cats = GameConfig.AESTHETIC_CATEGORIES_V1
	local validFeatured = if type(featuredCategory) == "string"
			and GameConfig.CATEGORY_META
			and GameConfig.CATEGORY_META[featuredCategory] ~= nil
		then featuredCategory
		else nil

	-- Pools étendus aux 20 espèces déblocables sans Rebirth (DragonfruitOmega reste exclu car requiresRebirth = 1)
	local elemSpeciesPool = {
		"TournesolSkibidi",
		"PistoSigma",
		"NoixGigaChad",
		"MentheChill",
		"AloeDocteur",
		"PimentTurbo",
		"OignonPleureur",
	}
	local elemPool = { "Feu", "Gel", "Acide" }
	local elemSpecies = elemSpeciesPool[math.random(1, #elemSpeciesPool)]
	local elemChosen = elemPool[math.random(1, #elemPool)]
	local elemCat = validFeatured or cats[math.random(1, #cats)]
	local elemDna: { [string]: any } = {
		Degats = if elemSpecies == "TournesolSkibidi" then 1 else 2,
		Cadence = 2,
		Vitalite = 1,
		Rendement = if elemSpecies == "TournesolSkibidi" then 2 else 1,
		Element = elemChosen,
		TraitSpecial = "Aucun",
	}
	local elemCfg = GameConfig.PLANTS[elemSpecies]
	local elemRarity = computeOfferSeedRarity(elemDna)

	local eliteSpeciesPool = {
		"PistoSigma",
		"NoixGigaChad",
		"CactusTungTung",
		"BambouSniper",
		"TrefleStonks",
		"CitrouilleBunker",
		"OrchideeAimant",
		"BananeGlissade",
	}
	local eliteElemPool = { "Feu", "Gel", "Acide", "Brainrot" }
	local eliteTraitPool = { "DoubleTir", "Perforant", "Epines", "Magnetique" }
	local eliteSpecies = eliteSpeciesPool[math.random(1, #eliteSpeciesPool)]
	local eliteElem = eliteElemPool[math.random(1, #eliteElemPool)]
	local eliteTrait = eliteTraitPool[math.random(1, #eliteTraitPool)]
	local eliteCat = validFeatured or cats[math.random(1, #cats)]
	local rollTier = math.random(1, 3)
	local eliteDna: { [string]: any } = {
		Degats = if rollTier == 3 then 4 else 3,
		Cadence = if rollTier >= 2 then 3 else 2,
		Vitalite = if rollTier >= 2 then 3 else 2,
		Rendement = if rollTier == 3 then 2 else 2,
		Element = eliteElem,
		TraitSpecial = eliteTrait,
	}
	local eliteCfg = GameConfig.PLANTS[eliteSpecies]
	local eliteRarity = computeOfferSeedRarity(eliteDna)

	local mythicSpeciesPool = {
		"CactusTungTung",
		"ChampiAcide",
		"BombaBrainrot",
		"DioneeCroqueuse",
		"MaisPopcorn",
		"AnanasBass",
		"LotusCristal",
		"RafflesiaToxique",
		"BambouSniper",
		"PistoSigma",
	}
	local mythicSpecies = mythicSpeciesPool[math.random(1, #mythicSpeciesPool)]
	local mythicElem = eliteElemPool[math.random(1, #eliteElemPool)]
	local mythicTrait = eliteTraitPool[math.random(1, #eliteTraitPool)]
	local exoticCats = { "FrutigerAero", "Cyberpunk", "Cristal" }
	local exoticCat = exoticCats[math.random(1, #exoticCats)]
	local mythicCat = validFeatured or exoticCat
	-- Score ADN garanti dans [19, 20] => rareté réelle "Mythique" alignée avec GeneticsSystem
	local mythicDna: { [string]: any } = {
		Degats = math.random(4, 5),
		Cadence = 4,
		Vitalite = 3,
		Rendement = 3,
		Element = mythicElem,
		TraitSpecial = mythicTrait,
	}
	local mythicCfg = GameConfig.PLANTS[mythicSpecies]
	local mythicRarity = computeOfferSeedRarity(mythicDna)
	local mythicAvailable = (cycle % 2 == 1) or (validFeatured ~= nil) or (math.random() < 0.35)

	return {
		{
			id = string.format("c%d_fertilizer_1", cycle),
			slotKey = "fertilizer_1",
			kind = "Fertilizer",
			title = "✨ Engrais Brainrot (x1)",
			description = "1 charge d'engrais : 3 récoltes à +15 % rendement et +25 % Récolte Dorée (x2 $).",
			icon = "✨",
			price = 60,
			maxStock = 2,
			quantity = 1,
			rarity = "Commun",
			category = "BrainrotCore",
		},
		{
			id = string.format("c%d_fertilizer_pack", cycle),
			slotKey = "fertilizer_pack",
			kind = "Fertilizer",
			title = "🎁 Pack 2x Engrais (-10%)",
			description = "Lot économique de 2 charges d'engrais Frutiger Aero.",
			icon = "🎁",
			price = 108,
			maxStock = 1,
			quantity = 2,
			rarity = "Rare",
			category = "FrutigerAero",
		},
		{
			id = string.format("c%d_seed_elem", cycle),
			slotKey = "seed_elem",
			kind = "PreMutatedSeed",
			title = string.format("%s Pré-Mutée (%s)", if elemCfg then elemCfg.name else elemSpecies, elemChosen),
			description = string.format("Graine prête à planter avec gène %s et bonus Nv.2.", elemChosen),
			icon = if elemCfg then elemCfg.icon else "🧬",
			plantId = elemSpecies,
			dna = elemDna,
			price = 240,
			maxStock = 1,
			quantity = 1,
			rarity = elemRarity,
			category = elemCat,
		},
		{
			id = string.format("c%d_seed_elite", cycle),
			slotKey = "seed_elite",
			kind = "PreMutatedSeed",
			title = string.format(
				"%s Élite (%s + %s)",
				if eliteCfg then eliteCfg.name else eliteSpecies,
				eliteElem,
				eliteTrait
			),
			description = string.format("Graine rare avec %s et trait %s pré-installés.", eliteElem, eliteTrait),
			icon = if eliteCfg then eliteCfg.icon else "🌟",
			plantId = eliteSpecies,
			dna = eliteDna,
			price = 680,
			maxStock = 1,
			quantity = 1,
			rarity = eliteRarity,
			category = eliteCat,
		},
		{
			id = string.format("c%d_organ_parts_pack", cycle),
			slotKey = "organ_parts_pack",
			kind = "OrganParts",
			title = "Pack 2x Pieces d'Organes",
			description = "2 Pieces d'Organes pour greffer tes plantes au Labo 3D.",
			icon = "⚙️",
			price = 95,
			maxStock = 2,
			quantity = 2,
			rarity = "Rare",
			category = "Cyberpunk",
		},
		{
			id = string.format("c%d_seed_mythic", cycle),
			slotKey = "seed_mythic",
			kind = "PreMutatedSeed",
			title = string.format(
				"%s Mythique (%s + %s)",
				if mythicCfg then mythicCfg.name else mythicSpecies,
				mythicElem,
				mythicTrait
			),
			description = string.format(
				"Vitrine Mythique : gènes 4-5, élément %s et trait %s pré-installés.",
				mythicElem,
				mythicTrait
			),
			icon = if mythicCfg then mythicCfg.icon else "👑",
			plantId = mythicSpecies,
			dna = mythicDna,
			price = 1350,
			maxStock = if mythicAvailable then 1 else 0,
			soldOutPreview = not mythicAvailable,
			isMythicShowcase = true,
			quantity = 1,
			rarity = mythicRarity,
			category = mythicCat,
		},
	}
end

-- ============================================================================
-- Quêtes Journalières & Succès Permanents de Ferme (Étape 10)
-- ============================================================================

GameConfig.DAILY_QUEST_COUNT = 3

GameConfig.DAILY_QUEST_POOL = {
	{
		id = "dq_pull_weeds_15",
		title = "Désherbeur Express",
		description = "Arracher 15 mauvaises herbes dans le Hub.",
		icon = "🌿",
		eventType = "PullWeed",
		mode = "sum",
		target = 15,
		reward = 100,
		isStarterPool = true,
	},
	{
		id = "dq_plant_seeds_10",
		title = "Main Verte Brainrot",
		description = "Planter 10 graines sur ta parcelle.",
		icon = "🌱",
		eventType = "PlantSeed",
		mode = "sum",
		target = 10,
		reward = 80,
		isStarterPool = true,
	},
	{
		id = "dq_survive_wave_3",
		title = "Défenseur du Jardin",
		description = "Survivre à la Vague 3 (ou plus).",
		icon = "🌊",
		eventType = "WaveCleared",
		mode = "max",
		target = 3,
		reward = 150,
		isStarterPool = false,
	},
	{
		id = "dq_mutate_hybrid_1",
		title = "Généticien Fou",
		description = "Muter ou hybrider 1 graine à la Machine.",
		icon = "🧬",
		eventType = "MutateOrHybrid",
		mode = "sum",
		target = 1,
		reward = 140,
		isStarterPool = false,
	},
	{
		id = "dq_water_plants_5",
		title = "Douche Végétale",
		description = "Arroser 5 plantes avec l'Arrosoir.",
		icon = "🚿",
		eventType = "WaterPlant",
		mode = "sum",
		target = 5,
		reward = 90,
		isStarterPool = false,
	},
	{
		id = "dq_harvest_plants_8",
		title = "Récolte Active",
		description = "Récolter 8 fois tes plantes mûres.",
		icon = "☀️",
		eventType = "HarvestPlant",
		mode = "sum",
		target = 8,
		reward = 95,
		isStarterPool = false,
	},
	{
		id = "dq_juice_boost_2",
		title = "Survoltage Végétal",
		description = "Activer 2 fois le Coup de Jus (4 s) en combat.",
		icon = "⚡",
		eventType = "JuiceBoost",
		mode = "sum",
		target = 2,
		reward = 130,
		isStarterPool = false,
	},
	{
		id = "dq_synergy_plant_1",
		title = "Alchimie d'Organes",
		description = "Déployer 1 plante hybride avec une Synergie d'Organes.",
		icon = "🔗",
		eventType = "SynergyGraft",
		mode = "sum",
		target = 1,
		reward = 150,
		isStarterPool = false,
	},
	{
		id = "dq_survive_wave_8",
		title = "Chasseur de Titan",
		description = "Terminer la Vague 8 (ou plus) face au Titan du Chantier.",
		icon = "🚜",
		eventType = "WaveCleared",
		mode = "max",
		target = 8,
		reward = 220,
		isStarterPool = false,
	},
}

GameConfig.ACHIEVEMENTS = {
	{
		id = "ach_first_hybrid",
		title = "Premier Hybride",
		description = "Créer ton tout premier hybride génétique à la Machine.",
		icon = "🧬",
		statKey = "hybridsCreated",
		eventType = "MutateOrHybrid",
		target = 1,
		reward = 150,
	},
	{
		id = "ach_tier_5",
		title = "Jardin Complet (Palier 5)",
		description = "Débloquer les 5 paliers d'extension de ta parcelle.",
		icon = "🏡",
		statKey = "unlockedParcelTier",
		eventType = "ParcelTier",
		target = 5,
		reward = 350,
	},
	{
		id = "ach_wave_5",
		title = "Tombeur de Boss (Vague 5)",
		description = "Terrasser le Méga-Zombie Boss et terminer la Vague 5.",
		icon = "👑",
		statKey = "bestWave",
		eventType = "WaveCleared",
		target = 5,
		reward = 250,
	},
	{
		id = "ach_weeds_100",
		title = "Maître Désherbeur",
		description = "Arracher un total de 100 mauvaises herbes hurlantes.",
		icon = "🌿",
		statKey = "weedsPulled",
		eventType = "PullWeed",
		target = 100,
		reward = 300,
	},
	{
		id = "ach_gardener_25",
		title = "Botaniste Confirmé",
		description = "Planter 25 graines sur ton terrain de défense.",
		icon = "🌻",
		statKey = "plantsPlanted",
		eventType = "PlantSeed",
		target = 25,
		reward = 180,
	},
	{
		id = "ach_juice_master",
		title = "Maître du Survoltage",
		description = "Activer 10 fois le Coup de Jus (4 s) en vague.",
		icon = "⚡",
		statKey = "juiceBoostsUsed",
		eventType = "JuiceBoost",
		target = 10,
		reward = 220,
	},
	{
		id = "ach_synergy_architect",
		title = "Architecte des Synergies",
		description = "Déployer 5 plantes hybrides dotées d'une Synergie d'Organes.",
		icon = "🔗",
		statKey = "synergiesDeployed",
		eventType = "SynergyGraft",
		target = 5,
		reward = 260,
	},
	{
		id = "ach_wave_10",
		title = "Vétéran du Jardin (Vague 10)",
		description = "Repousser le Titan du Chantier et atteindre la Vague 10.",
		icon = "🚜",
		statKey = "bestWave",
		eventType = "WaveCleared",
		target = 10,
		reward = 450,
	},
	{
		id = "ach_codex_collector",
		title = "Encyclopédie Vivante",
		description = "Débloquer 12 espèces de plantes différentes dans le Codex.",
		icon = "📖",
		statKey = "unlockedPlantsCount",
		eventType = "PlantUnlocked",
		target = 12,
		reward = 320,
	},
}

function GameConfig.GetUtcDayKey(timestamp: number?): string
	local utc = os.date("!*t", timestamp or os.time()) :: { [string]: any }
	return string.format("%04d-%02d-%02d", tonumber(utc.year) or 2026, tonumber(utc.month) or 1, tonumber(utc.day) or 1)
end

function GameConfig.GetPreviousUtcDayKey(timestamp: number?): string
	return GameConfig.GetUtcDayKey((timestamp or os.time()) - 86400)
end

function GameConfig.GetSecondsUntilUtcReset(timestamp: number?): number
	local nowSec = math.floor(timestamp or os.time())
	return math.max(1, 86400 - (nowSec % 86400))
end

-- Hash 32-bit exact sans débordement IEEE-754 53-bit (multiplicateur 31 + bit32.bxor)
local function hashStringDeterministic(str: string): number
	local h = 5381
	for i = 1, #str do
		h = (h * 33 + string.byte(str, i)) % 2147483647
		h = bit32.bxor(h, bit32.rshift(h, 13))
	end
	return h % 2147483647
end

function GameConfig.GetDailyQuestsForDay(dayKey: string): { any }
	local seed = hashStringDeterministic(tostring(dayKey or "2026-01-01"))
	local rng = Random.new(seed)
	local function nextRandInt(maxVal: number): number
		return rng:NextInteger(1, math.max(1, maxVal))
	end

	local starters: { any } = {}
	local others: { any } = {}
	for _, q in ipairs(GameConfig.DAILY_QUEST_POOL) do
		if q.isStarterPool then
			table.insert(starters, q)
		else
			table.insert(others, q)
		end
	end

	local chosen: { any } = {}
	if #starters > 0 then
		local idx = nextRandInt(#starters)
		local picked = table.remove(starters, idx)
		if picked then
			table.insert(chosen, picked)
		end
		-- Ajouter les quêtes restantes des starters dans le pool commun
		for _, rest in ipairs(starters) do
			table.insert(others, rest)
		end
	end

	-- Mélange Fisher-Yates local pour choisir 2 autres quêtes distinctes
	for i = #others, 2, -1 do
		local j = nextRandInt(i)
		others[i], others[j] = others[j], others[i]
	end

	local targetCount = tonumber(GameConfig.DAILY_QUEST_COUNT) or 3
	for _, q in ipairs(others) do
		if #chosen >= targetCount then
			break
		end
		table.insert(chosen, q)
	end

	return chosen
end

function GameConfig.GetDailyQuestById(questId: string): any?
	for _, q in ipairs(GameConfig.DAILY_QUEST_POOL) do
		if q.id == questId then
			return q
		end
	end
	return nil
end

function GameConfig.GetAchievementById(achId: string): any?
	for _, ach in ipairs(GameConfig.ACHIEVEMENTS) do
		if ach.id == achId then
			return ach
		end
	end
	return nil
end

GameConfig.STEAL_ARENA = {
	ARENA_CENTER = Vector3.new(0, 0, -58),
	ARENA_RADIUS = 17,
	SPAWN_INTERVAL = 180,
	EVENT_DURATION = 120,
	STEAL_EXTENSION_MIN_TIME = 25,
	PICKUP_HOLD_DURATION = 0.6,
	PICKUP_MAX_DISTANCE = 11,
	SHOVE_RANGE = 11,
	SHOVE_COOLDOWN = 3.0,
	SHOVE_KNOCKBACK = 42,
	PICKUP_SHIELD_DURATION = 3.5,
	MANUAL_SHIELD_DURATION = 3.0,
	MANUAL_SHIELD_COOLDOWN = 14.0,
	CARRIER_WALK_SPEED = 14.5,
	DEFAULT_WALK_SPEED = 16,
	DELIVERY_CASH_BONUS = 150,
	EXOTIC_CATEGORIES = { "FrutigerAero", "Cyberpunk", "Cristal" },
	BONUS_TRAITS = { "Perforant", "DoubleTir", "Epines", "Magnetique" },
}

-- ============================================================================
-- Pièces d'Organes, Récolte Hors-Ligne, Rebirth & Calendrier 7 Jours (Étape 26)
-- ============================================================================

GameConfig.ORGAN_PARTS_DROPS = {
	BOSS_KILL_BONUS = 3,
	STEAL_DELIVERY_BONUS = 2,
	WEATHER_BONUS = 1,
}

-- Récompense de Pièces d'Organes ⚙️ par vague : +1 ⚙️ garanti dès la Vague 1 (même hors tutoriel)
function GameConfig.GetWaveOrganPartsReward(waveNum: number, hasWeatherBonus: boolean?): number
	local wave = math.floor(tonumber(waveNum) or 0)
	if wave < 1 then
		return 0
	end
	local base = 1
	if wave >= 10 then
		base = 3
	elseif wave >= 5 then
		base = 2
	end
	local weatherExtra = if hasWeatherBonus == true then (GameConfig.ORGAN_PARTS_DROPS.WEATHER_BONUS or 1) else 0
	return base + weatherExtra
end

GameConfig.REBIRTH_CONFIG = {
	MAX_REBIRTH = 10,
	CASH_MULT_PER_REBIRTH = 0.25,
	LUCK_BONUS_PER_REBIRTH = 0.05,
	MAX_LUCK_BONUS = 0.50,
	CUSTOM_SEED_SLOTS_PER_REBIRTH = 2,
	BASE_CUSTOM_SEED_SLOTS = 12,
	MAX_CUSTOM_SEED_SLOTS = 24,
	REWARD_ORGAN_PARTS = 4,
	STARTING_CASH_ON_REBIRTH = 100,
}

function GameConfig.GetRebirthRequirements(currentRebirth: number): { reqParcelTier: number, reqBestWave: number }
	local r = math.max(0, math.floor(tonumber(currentRebirth) or 0))
	local reqWave = 5
	if r == 1 then
		reqWave = 8
	elseif r >= 2 then
		-- Palier progressif jusqu'à la Vague 25 pour les Rebirths élevés (E5)
		reqWave = math.min(25, 5 + r * 3)
	end
	return {
		reqParcelTier = 5,
		reqBestWave = reqWave,
	}
end

function GameConfig.GetRebirthCashMultiplier(rebirthCount: number): number
	local cfg = GameConfig.REBIRTH_CONFIG
	local r = math.clamp(math.floor(tonumber(rebirthCount) or 0), 0, cfg.MAX_REBIRTH)
	return 1 + cfg.CASH_MULT_PER_REBIRTH * r
end

function GameConfig.GetRebirthLuckBonus(rebirthCount: number): number
	local cfg = GameConfig.REBIRTH_CONFIG
	local r = math.clamp(math.floor(tonumber(rebirthCount) or 0), 0, cfg.MAX_REBIRTH)
	return math.min(cfg.MAX_LUCK_BONUS, cfg.LUCK_BONUS_PER_REBIRTH * r)
end

GameConfig.OFFLINE_HARVEST_CONFIG = {
	MIN_AWAY_SECONDS = 120,
	MAX_AWAY_SECONDS = 28800,
	BASE_CASH_PER_MINUTE = 2.5,
	TIER_BONUS_PER_TIER = 1.25,
	PLANT_UNLOCK_BONUS = 0.6,
	ORGAN_PART_INTERVAL_SECONDS = 14400,
	MAX_ORGAN_PARTS = 2,
}

export type OfflineArmySummary = {
	totalPlants: number,
	hybridCount: number,
	bonusMult: number,
	headlineText: string,
}

local OFFLINE_RARITY_BONUS: { [string]: number } = {
	Commun = 0.04,
	Rare = 0.09,
	["Épique"] = 0.15,
	Epique = 0.15,
	["Légendaire"] = 0.22,
	Legendaire = 0.22,
	Mythique = 0.30,
	Brainrot = 0.40,
}

-- Évalue le bonus de récolte hors-ligne d'après l'armée réellement posée sur la parcelle.
local function evaluateOfflineArmySummary(armyEntries: { any }?): OfflineArmySummary
	if type(armyEntries) ~= "table" then
		return {
			totalPlants = 0,
			hybridCount = 0,
			bonusMult = 1.0,
			headlineText = "Rendement de base de la parcelle (aucune armée enregistrée).",
		}
	end

	local totalPlants = 0
	local hybridCount = 0
	local boostAccum = 0

	for i, entry in ipairs(armyEntries) do
		if i > 45 then
			break
		end
		if type(entry) == "table" then
			local plantId = tostring(entry.p or entry.plantId or "")
			if plantId ~= "" then
				totalPlants += 1
				local secId = tostring(entry.s or entry.secondaryId or "")
				local isHybrid = secId ~= "" and secId ~= plantId
				if not isHybrid and type(entry.o) == "table" then
					local seenSpecies: { [string]: boolean } = {}
					local distinct = 0
					for _, sp in pairs(entry.o) do
						if type(sp) == "string" and sp ~= "" and not seenSpecies[sp] then
							seenSpecies[sp] = true
							distinct += 1
						end
					end
					if distinct >= 2 then
						isHybrid = true
					end
				end
				if isHybrid then
					hybridCount += 1
				end

				local plantCfg = GameConfig.PLANTS[plantId]
				local plantCost = if plantCfg then (tonumber(plantCfg.cost) or 60) else 60
				local sunProd = if plantCfg then (tonumber(plantCfg.sunProduction) or 0) else 0
				local rarityStr = tostring(entry.r or entry.rarity or (plantCfg and plantCfg.rarity) or "Commun")
				local rarityBonus = OFFLINE_RARITY_BONUS[rarityStr] or 0.04
				local upgradeLevel = math.clamp(math.floor(tonumber(entry.u or entry.upgradeLevel) or 0), 0, 20)

				local plantContribution = 0.05
					+ rarityBonus
					+ math.min(0.24, plantCost / 1200)
					+ (if sunProd > 0 then 0.08 else 0)
					+ (if isHybrid then 0.18 else 0)
					+ (upgradeLevel * 0.03)
				boostAccum += plantContribution
			end
		end
	end

	if totalPlants == 0 then
		return {
			totalPlants = 0,
			hybridCount = 0,
			bonusMult = 1.0,
			headlineText = "Parcelle vide : plancher de sécurité actif. Pose des plantes pour booster ton gain !",
		}
	end

	local bonusMult = math.round(math.clamp(1 + boostAccum, 1.0, 4.5) * 100) / 100
	local hybridLabel = if hybridCount > 1 then "hybrides" else "hybride"
	local plantLabel = if totalPlants > 1 then "plantes" else "plante"
	local headlineText = string.format(
		"Tes %d %s (dont %d %s) ont multiplié ta récolte ×%.2f !",
		totalPlants,
		plantLabel,
		hybridCount,
		hybridLabel,
		bonusMult
	)
	return {
		totalPlants = totalPlants,
		hybridCount = hybridCount,
		bonusMult = bonusMult,
		headlineText = headlineText,
	}
end

function GameConfig.ComputeOfflineHarvest(
	elapsedSeconds: number,
	parcelTier: number,
	unlockedPlantCount: number,
	rebirthCount: number,
	armyEntries: { any }?
): {
	cash: number,
	organParts: number,
	clampedSeconds: number,
	armySummary: OfflineArmySummary,
}
	local cfg = GameConfig.OFFLINE_HARVEST_CONFIG
	local rawElapsed = math.max(0, tonumber(elapsedSeconds) or 0)
	local armySummary = evaluateOfflineArmySummary(armyEntries)
	if rawElapsed < cfg.MIN_AWAY_SECONDS then
		return {
			cash = 0,
			organParts = 0,
			clampedSeconds = 0,
			armySummary = armySummary,
		}
	end
	local clampedSeconds = math.min(rawElapsed, cfg.MAX_AWAY_SECONDS)
	local minutes = clampedSeconds / 60
	local tier = math.max(1, math.floor(tonumber(parcelTier) or 1))
	local unlocked = math.max(1, math.floor(tonumber(unlockedPlantCount) or 2))
	local rebirthMult = GameConfig.GetRebirthCashMultiplier(rebirthCount)

	local ratePerMinute = cfg.BASE_CASH_PER_MINUTE
		+ math.max(0, tier - 1) * cfg.TIER_BONUS_PER_TIER
		+ math.max(0, unlocked - 2) * cfg.PLANT_UNLOCK_BONUS
	local cash = math.max(1, math.round(minutes * ratePerMinute * rebirthMult * armySummary.bonusMult))
	local organParts = math.clamp(math.floor(clampedSeconds / cfg.ORGAN_PART_INTERVAL_SECONDS), 0, cfg.MAX_ORGAN_PARTS)

	return {
		cash = cash,
		organParts = organParts,
		clampedSeconds = math.floor(clampedSeconds),
		armySummary = armySummary,
	}
end

GameConfig.LOGIN_CALENDAR_7D = {
	{
		day = 1,
		title = "Jour 1 : Premier Boost",
		icon = "💰",
		rewardCash = 80,
		rewardOrganParts = 0,
		rewardFertilizer = 0,
	},
	{
		day = 2,
		title = "Jour 2 : Pièce d'Organe",
		icon = "⚙️",
		rewardCash = 120,
		rewardOrganParts = 1,
		rewardFertilizer = 0,
	},
	{
		day = 3,
		title = "Jour 3 : Engrais Pro",
		icon = "✨",
		rewardCash = 100,
		rewardOrganParts = 0,
		rewardFertilizer = 2,
	},
	{
		day = 4,
		title = "Jour 4 : Kit du Labo",
		icon = "⚙️",
		rewardCash = 200,
		rewardOrganParts = 2,
		rewardFertilizer = 0,
	},
	{
		day = 5,
		title = "Jour 5 : Graine Rare",
		icon = "🌱",
		rewardCash = 150,
		rewardOrganParts = 0,
		rewardFertilizer = 0,
		rewardSeed = {
			rarity = "Rare",
			plantId = "CactusTungTung",
			category = "FrutigerAero",
			element = "Gel",
			trait = "Aucun",
		},
	},
	{
		day = 6,
		title = "Jour 6 : Réserve d'Organes",
		icon = "⚙️",
		rewardCash = 300,
		rewardOrganParts = 3,
		rewardFertilizer = 0,
	},
	{
		day = 7,
		title = "Jour 7 : Coffre Mythique",
		icon = "👑",
		rewardCash = 500,
		rewardOrganParts = 5,
		rewardFertilizer = 0,
		rewardSeed = {
			rarity = "Mythique",
			plantId = "BombaBrainrot",
			category = "Cyberpunk",
			element = "Brainrot",
			trait = "DoubleTir",
		},
	},
}

-- ============================================================================
-- Coup de Jus / Survoltage (4 secondes) — Jauge d'équipe parcelle (0..100)
-- ============================================================================

GameConfig.JUICE_BOOST_CONFIG = {
	durationSec = 4.0,
	fireRateMultiplier = 2.2,
	damageMultiplier = 1.5,
	sunYieldMultiplier = 2.2,
	gaugeMax = 100,
	gainPerKill = 5,
	damagePerGaugePoint = 40,
	gainPerWaveClear = 25,
	syncIntervalSec = 0.5,
	syncDeltaThreshold = 5,
}

-- ============================================================================
-- 8 Synergies d'Organes Déterministes (Hybrides uniquement : >= 2 espèces)
-- ============================================================================

GameConfig.ORGAN_SYNERGY_ORDER = {
	"PyroCryo",
	"BioToxique",
	"SniperCrit",
	"BunkerEpineux",
	"EcoJackpot",
	"ControleSonique",
	"AimantCristal",
	"ChaosBrainrot",
}

GameConfig.ORGAN_SYNERGIES = {
	PyroCryo = {
		id = "PyroCryo",
		name = "Pyro-Cryo",
		icon = "🔥❄️",
		color = Color3.fromRGB(255, 138, 92),
		description = "Choc thermique : +18 % de dégâts contre les boucliers et armures.",
		bonusLabel = "+18 % Dégâts vs Bouclier",
		shieldDamageMult = 1.18,
	},
	BioToxique = {
		id = "BioToxique",
		name = "Bio-Toxique",
		icon = "🧪🌿",
		color = Color3.fromRGB(114, 240, 128),
		description = "+15 % durée poison/brûlure et soigne les plantes adjacentes (+8 PV / 3,5 s).",
		bonusLabel = "+15 % DoT & Soin allié",
		dotDurationBonus = 0.15,
		adjacentHealAmount = 8,
		adjacentHealInterval = 3.5,
	},
	SniperCrit = {
		id = "SniperCrit",
		name = "Sniper Crit",
		icon = "🎯🔫",
		color = Color3.fromRGB(255, 212, 82),
		description = "20 % de chance de coup critique (×1,6 dégâts) avec perforation d'armure.",
		bonusLabel = "20 % Crit ×1,6 & Perce-Armure",
		critChance = 0.20,
		critDamageMult = 1.60,
		armorPierce = true,
	},
	BunkerEpineux = {
		id = "BunkerEpineux",
		name = "Bunker Épineux",
		icon = "🛡️🌵",
		color = Color3.fromRGB(140, 216, 122),
		description = "+25 % PV max et renvoie 20 % des dégâts reçus en mêlée.",
		bonusLabel = "+25 % PV Max & 20 % Renvoi",
		maxHpMult = 1.25,
		meleeReflectRatio = 0.20,
	},
	EcoJackpot = {
		id = "EcoJackpot",
		name = "Éco-Jackpot",
		icon = "☀️🍀",
		color = Color3.fromRGB(255, 232, 95),
		description = "+22 % de rendement récolte/soleil et 10 % de chance d'orbe bonus.",
		bonusLabel = "+22 % Récolte & 10 % Orbe",
		sunYieldMult = 1.22,
		harvestYieldMult = 1.22,
		bonusOrbChance = 0.10,
	},
	ControleSonique = {
		id = "ControleSonique",
		name = "Contrôle Sonique",
		icon = "🔊🍌",
		color = Color3.fromRGB(122, 224, 255),
		description = "+25 % durée/puissance de ralentissement et recul sonique.",
		bonusLabel = "+25 % Slow & Recul",
		slowPowerBonus = 0.08,
		slowDurationMult = 1.25,
		knockbackStuds = 1.6,
	},
	AimantCristal = {
		id = "AimantCristal",
		name = "Aimant Cristal",
		icon = "🧲💎",
		color = Color3.fromRGB(128, 245, 255),
		description = "+30 % portée d'aimant et ricochet prismatique (<= 10 st, 45 % dégâts).",
		bonusLabel = "+30 % Aimant & Ricochet 45 %",
		magnetRangeMult = 1.30,
		ricochetRange = 10,
		ricochetDamageRatio = 0.45,
	},
	ChaosBrainrot = {
		id = "ChaosBrainrot",
		name = "Chaos Brainrot",
		icon = "💣🐉",
		color = Color3.fromRGB(224, 114, 255),
		description = "+20 % rayon AoE et explosion finale au KO (85 % dégâts, 9 st).",
		bonusLabel = "+20 % Rayon AoE & Boom KO",
		splashRadiusMult = 1.20,
		deathBlastDamageRatio = 0.85,
		deathBlastRadius = 9,
	},
}

-- ============================================================================
-- Registre Cosmétiques & Confort sans paywall (0 Robux, 0 statistique combat)
-- ============================================================================

GameConfig.COSMETIC_SLOTS = {
	PorchDeco = {
		id = "PorchDeco",
		label = "Décor de Porche",
		defaultId = "Porch_Default",
		items = {
			Porch_Default = { id = "Porch_Default", name = "Porche Classique", rarity = "Commun", source = "Base" },
			Porch_DivaStage = {
				id = "Porch_DivaStage",
				name = "Scène Diva-Fleur",
				rarity = "Épique",
				source = "Herbier",
			},
			Porch_TruffeCrown = {
				id = "Porch_TruffeCrown",
				name = "Trône Truffe-Roi",
				rarity = "Mythique",
				source = "Herbier",
			},
		},
	},
	PlotSignTheme = {
		id = "PlotSignTheme",
		label = "Panneau de Parcelle",
		defaultId = "Sign_WoodGW2",
		items = {
			Sign_WoodGW2 = { id = "Sign_WoodGW2", name = "Pancarte Bois GW2", rarity = "Commun", source = "Base" },
			Sign_MintSteel = { id = "Sign_MintSteel", name = "Acier-Menthe Riveté", rarity = "Rare", source = "Codex" },
			Sign_GoldRebirth = {
				id = "Sign_GoldRebirth",
				name = "Cadre Or Prestige",
				rarity = "Légendaire",
				source = "Rebirth",
			},
		},
	},
	HudTitle = {
		id = "HudTitle",
		label = "Titre de Jardinier",
		defaultId = "Title_Gardener",
		items = {
			Title_Gardener = { id = "Title_Gardener", name = "Jardinier Brainrot", rarity = "Commun", source = "Base" },
			Title_TruffeRoi = {
				id = "Title_TruffeRoi",
				name = "Roi de la Truffe",
				rarity = "Mythique",
				source = "Herbier",
			},
			Title_OmegaMaster = {
				id = "Title_OmegaMaster",
				name = "Maître Oméga",
				rarity = "Mythique",
				source = "Rebirth",
			},
		},
	},
	PotStyle = {
		id = "PotStyle",
		label = "Style de Socle",
		defaultId = "Pot_Terracotta",
		items = {
			Pot_Terracotta = { id = "Pot_Terracotta", name = "Terre Cuite", rarity = "Commun", source = "Base" },
			Pot_CyberMint = { id = "Pot_CyberMint", name = "Socle Menthe-Chrome", rarity = "Rare", source = "Succès" },
		},
	},
}

-- ============================================================================
-- Conseils de Contre Pédagogiques pour les 25 Zombies (GameOverUI -> Labo)
-- ============================================================================

export type ZombieCounterAdvice = {
	speciesId: string,
	organSlot: string,
	element: string?,
	reasonText: string,
}

GameConfig.ZOMBIE_COUNTER_ADVICE = {
	ZombieBasique = {
		speciesId = "PistoSigma",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Pose des Pisto-Sigma ou greffe leurs canons sur une plante rapide pour couvrir toutes les lignes.",
	},
	ZombieCone = {
		speciesId = "CactusTungTung",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Greffe des membres Cactus Tung Tung pour percer son cône grâce aux doubles rafales.",
	},
	ZombieConeTriple = {
		speciesId = "ChampiAcide",
		organSlot = "Head",
		element = "Acide",
		reasonText = "La tête Champi Acide dissout son triple cône avec l'élément Acide.",
	},
	ZombieBouclier = {
		speciesId = "OrchideeAimant",
		organSlot = "Head",
		element = "Acide",
		reasonText = "Orchidée Aimant arrache son bouclier métallique (ou utilise Acide / Perforant) !",
	},
	ZombieSprinter = {
		speciesId = "MentheChill",
		organSlot = "Head",
		element = "Gel",
		reasonText = "Le Gel de Menthe Chill brise son sprint et laisse le temps à tes tireurs de l'abattre.",
	},
	ZombieVRGlitch = {
		speciesId = "MentheChill",
		organSlot = "Core",
		element = "Gel",
		reasonText = "Ralentis ses glitchs avec du Gel et garde un tireur à longue portée en ligne arrière.",
	},
	ZombieInvoqueur = {
		speciesId = "BombaBrainrot",
		organSlot = "Limbs",
		element = "Feu",
		reasonText = "Les dégâts de zone de Bomba Brainrot nettoient ses Mini-Zombies invoqués en un tir.",
	},
	ZombieTresor = {
		speciesId = "BambouSniper",
		organSlot = "Limbs",
		element = nil,
		reasonText = "La portée et le tir perforant de Bambou Sniper abattent le Zombie Trésor avant sa fuite.",
	},
	ZombieMini = {
		speciesId = "AnanasBass",
		organSlot = "Core",
		element = nil,
		reasonText = "L'onde sonore 3 lignes d'Ananas Bass balaie rapidement les nuées de Mini-Zombies.",
	},
	ZombieBoss = {
		speciesId = "DragonfruitOmega",
		organSlot = "Limbs",
		element = "Gel",
		reasonText = "Combine du Gel ralentisseur devant une Noix GigaChad et un fort DPS contre le Boss.",
	},
	ZombieInfirmier = {
		speciesId = "BambouSniper",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Bambou Sniper vise en priorité les soigneurs, ou applique l'anti-soin de Rafflesia Toxique !",
	},
	ZombieParkour = {
		speciesId = "MentheChill",
		organSlot = "Head",
		element = "Gel",
		reasonText = "Le Gel interrompt sa perche de saut avant qu'il ne franchisse ta première plante !",
	},
	ZombieCatapulte = {
		speciesId = "BambouSniper",
		organSlot = "Limbs",
		element = "Gel",
		reasonText = "Élimine-le à longue portée avec Bambou Sniper ou protège ton arrière-garde avec Citrouille Bunker.",
	},
	ZombieChefMetal = {
		speciesId = "OrchideeAimant",
		organSlot = "Head",
		element = "Acide",
		reasonText = "Orchidée Aimant arrache sa marmite blindée (ou perce-la avec Acide / Dionée Croqueuse).",
	},
	ZombieBelier = {
		speciesId = "NoixGigaChad",
		organSlot = "Core",
		element = "Gel",
		reasonText = "Freine sa charge bélier avec du Gel ou encaisse le choc sur une Noix GigaChad / Citrouille Bunker.",
	},
	ZombieBarilTox = {
		speciesId = "AloeDocteur",
		organSlot = "Core",
		element = nil,
		reasonText = "Aloe Docteur soigne ta ligne de front pendant que tes tireurs éclatent son baril à distance.",
	},
	ZombieCryo = {
		speciesId = "PimentTurbo",
		organSlot = "Core",
		element = "Feu",
		reasonText = "L'élément Feu de Piment Turbo dégèle tes alliés et punit efficacement le Zombie Cryo.",
	},
	ZombieRoller = {
		speciesId = "BananeGlissade",
		organSlot = "Core",
		element = "Gel",
		reasonText = "Pose Banane Glissade ou du Gel pour bloquer ses dérapages et changements de ligne.",
	},
	ZombieAspiCash = {
		speciesId = "TrefleStonks",
		organSlot = "Core",
		element = nil,
		reasonText = "Compense le vol d'orbes avec Trèfle Stonks et abats-le vite pour récupérer le butin.",
	},
	ZombieTambour = {
		speciesId = "BambouSniper",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Bambou Sniper élimine le Zombie Tambour en priorité pour couper son aura de vitesse.",
	},
	ZombieRuche = {
		speciesId = "AnanasBass",
		organSlot = "Core",
		element = nil,
		reasonText = "L'onde sonore 3 lignes d'Ananas Bass ou l'AoE de Bomba détruit ses drones rapidement.",
	},
	ZombieMiroir = {
		speciesId = "DioneeCroqueuse",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Les tirs directs rebondissent : contre avec mêlée (Dionée), lob (Bomba), onde (Ananas) ou Aimant !",
	},
	ZombieFumee = {
		speciesId = "MaisPopcorn",
		organSlot = "Limbs",
		element = nil,
		reasonText = "Les tirs explosifs/AoE (Maïs Popcorn, Bomba, Ananas) contournent son esquive fumigène.",
	},
	ZombieGigogne = {
		speciesId = "BombaBrainrot",
		organSlot = "Limbs",
		element = "Feu",
		reasonText = "Son dédoublement sous 35 % PV se nettoie facilement avec les dégâts de zone de Bomba ou Ananas.",
	},
	ZombieTitanChantier = {
		speciesId = "RafflesiaToxique",
		organSlot = "Head",
		element = "Gel",
		reasonText = "Enchaîne Gel + Acide/Poison devant une Citrouille Bunker pour stopper le Titan du Chantier !",
	},
}

function GameConfig.GetZombieCounterAdvice(killerId: string, mutations: { string }?): ZombieCounterAdvice
	if type(mutations) == "table" and #mutations > 0 then
		for _, mutId in ipairs(mutations) do
			if mutId == "Carapace" and killerId == "ZombieBasique" then
				return {
					speciesId = "ChampiAcide",
					organSlot = "Head",
					element = "Acide",
					reasonText = "La mutation Carapace résiste aux tirs simples : greffe l'élément Acide (Champi Acide).",
				}
			elseif mutId == "Regenerant" and killerId == "ZombieBasique" then
				return {
					speciesId = "RafflesiaToxique",
					organSlot = "Head",
					element = "Acide",
					reasonText = "La mutation Régénérant soigne le zombie : contre avec l'anti-soin de Rafflesia Toxique ou un gros DPS.",
				}
			elseif mutId == "Sauteur" and killerId == "ZombieBasique" then
				return {
					speciesId = "MentheChill",
					organSlot = "Head",
					element = "Gel",
					reasonText = "La mutation Sauteur esquive les lignes avant : ralentis avec Gel (Menthe Chill) et protège l'arrière.",
				}
			end
		end
	end
	local entry = GameConfig.ZOMBIE_COUNTER_ADVICE[killerId] or GameConfig.ZOMBIE_COUNTER_ADVICE.ZombieBasique
	return {
		speciesId = entry.speciesId,
		organSlot = entry.organSlot,
		element = entry.element,
		reasonText = entry.reasonText,
	}
end

return GameConfig
