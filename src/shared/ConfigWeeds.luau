--!strict
--[[
	================================================================================
	ConfigWeeds.luau — Catalogue des 10 Herbes Criardes, Alias, Combo & Plafonds
	================================================================================
	Rôle dans Brainrot Garden :
	  - Regroupe les 10 Mauvaises Herbes Criardes évolutives (`WEED_TYPES`), les
	    4 alias historiques (`WEED_LEGACY_ALIASES`), les plafonds anti-abus, le
	    système de combo (`WEED_COMBO`) et les phrases de cris par rareté.
	================================================================================
]]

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

local ConfigWeeds = {}

ConfigWeeds.WEED_LEGACY_ALIASES = {
	HerbeHurlante = "Paniquille",
	RonceBrainrot = "RonceRage",
	MandragoreDoree = "DivaFleur",
	TruffeSkibidi = "TruffeRoi",
}

ConfigWeeds.WEED_TYPES = {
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
ConfigWeeds.WEED_RESOURCE_CAPS = {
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
ConfigWeeds.WEED_ORGAN_PITY_PULLS = 6

ConfigWeeds.WEED_COMBO = {
	WINDOW_SECONDS = 4.0,
	TIERS = {
		{ minCount = 10, multiplier = 1.5 },
		{ minCount = 6, multiplier = 1.3 },
		{ minCount = 3, multiplier = 1.15 },
	},
}

function ConfigWeeds.GetWeedComboMultiplier(comboCount: number): number
	local count = math.max(1, math.floor(comboCount))
	for _, tier in ipairs(ConfigWeeds.WEED_COMBO.TIERS) do
		if count >= tier.minCount then
			return tier.multiplier
		end
	end
	return 1.0
end

ConfigWeeds.WEED_SCREAM_PHRASES = {
	"AAAAAH ! PAS LA TONDEUSE !",
	"SKIBIDI-AU-SECOURS !!",
	"LÂCHE MES RACINES, FRÉROT !",
	"MON CERVEAU DE SALADE !",
	"TUNG TUNG TUNG, JE ME CASSE !",
	"MAIS J'AVAIS RIEN FAIT !!",
	"OH NON, PAS LE DÉSHERBAGE !",
}

ConfigWeeds.WEED_SCREAM_PHRASES_BY_RARITY = {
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

function ConfigWeeds.GetAverageWeedReward(): number
	local totalWeighted = 0
	local totalWeight = 0
	for _, cfg in pairs(ConfigWeeds.WEED_TYPES) do
		local w = math.max(0, cfg.weight or 0)
		totalWeighted += (cfg.reward or 0) * w
		totalWeight += w
	end
	if totalWeight <= 0 then
		return 0
	end
	return totalWeighted / totalWeight
end

return ConfigWeeds
