--!strict
--[[
	================================================================================
	ConfigZombiesAndWaves.luau — Catalogue des 25 Zombies, Mutations, Vagues & Contres
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les 25 archétypes de zombies (`ZOMBIES`), les 6 mutations
	    adaptatives (`ZOMBIE_MUTATIONS`), le générateur de vagues (`GetWaveDefinition`)
	    et les conseils tactiques de contre (`ZOMBIE_COUNTER_ADVICE`).
	================================================================================
]]

local ConfigEconomy = require(script.Parent:WaitForChild("ConfigEconomyAndRetention"))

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

export type WaveDefinition = {
	zombies: { string },
	spawnInterval: number,
	clearBonus: number,
	hpMultiplier: number,
}

export type ZombieCounterAdvice = {
	speciesId: string,
	organSlot: string,
	element: string?,
	reasonText: string,
}

local ConfigZombiesAndWaves = {}

ConfigZombiesAndWaves.ZOMBIES = {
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

ConfigZombiesAndWaves.ZOMBIE_MUTATIONS = {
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

function ConfigZombiesAndWaves.GetWaveClearBonus(waveNumber: number): number
	local wave = math.max(1, math.floor(waveNumber))
	return ConfigEconomy.ECONOMY.WAVE_CLEAR_BONUS_BASE + wave * ConfigEconomy.ECONOMY.WAVE_CLEAR_BONUS_PER_WAVE
end

function ConfigZombiesAndWaves.GetZombieWaveReward(zombieId: string, waveNumber: number): number
	local wave = math.max(1, math.floor(waveNumber))
	local cfg = ConfigZombiesAndWaves.ZOMBIES[zombieId] or ConfigZombiesAndWaves.ZOMBIES.ZombieBasique
	local baseReward = if cfg then (cfg.reward or 16) else 16
	return math.round(baseReward * (1 + (wave - 1) * ConfigEconomy.ECONOMY.WAVE_ZOMBIE_REWARD_SCALING))
end

function ConfigZombiesAndWaves.GetWaveDefinition(waveNumber: number): WaveDefinition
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
	local clearBonus = ConfigZombiesAndWaves.GetWaveClearBonus(wave)
	local hpMultiplier = 1 + (wave - 1) * 0.12

	return {
		zombies = zombies,
		spawnInterval = spawnInterval,
		clearBonus = clearBonus,
		hpMultiplier = hpMultiplier,
	}
end

ConfigZombiesAndWaves.ZOMBIE_COUNTER_ADVICE = {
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

function ConfigZombiesAndWaves.GetZombieCounterAdvice(killerId: string, mutations: { string }?): ZombieCounterAdvice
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
	local entry = ConfigZombiesAndWaves.ZOMBIE_COUNTER_ADVICE[killerId]
		or ConfigZombiesAndWaves.ZOMBIE_COUNTER_ADVICE.ZombieBasique
	return {
		speciesId = entry.speciesId,
		organSlot = entry.organSlot,
		element = entry.element,
		reasonText = entry.reasonText,
	}
end

return ConfigZombiesAndWaves
