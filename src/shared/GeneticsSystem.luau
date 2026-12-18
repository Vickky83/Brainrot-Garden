--!strict
-- Système de génétique végétale : ADN, améliorations, injection et hybridation

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig")) :: any

export type ElementType = "Neutre" | "Feu" | "Gel" | "Acide" | "Brainrot"
export type TraitSpecialType = "Aucun" | "Perforant" | "DoubleTir" | "Epines" | "Magnetique" | "CryoChill"
export type GeneSlot = "Degats" | "Cadence" | "Vitalite" | "Rendement" | "Element" | "TraitSpecial"
export type OrganSlot = "Base" | "Stem" | "Core" | "Head" | "Limbs" | "Hat"

export type OrganMap = {
	Base: string,
	Stem: string,
	Core: string,
	Head: string,
	Limbs: string,
	Hat: string,
}

export type OrganMappingInfo = {
	organKey: OrganSlot,
	socketName: string,
	label: string,
	icon: string,
	effect: string,
}

export type SpecialRecipeBonus = {
	damageMult: number?,
	fireRateMult: number?,
	maxHpMult: number?,
	sunProductionMult: number?,
	splashRadiusBonus: number?,
	thornsBonus: number?,
	killBonusAdd: number?,
	extraShots: number?,
	projectileSpeedBonus: number?,
	forcedElement: ElementType?,
}

export type SpecialRecipe = {
	id: string,
	parentA: string,
	parentB: string,
	name: string,
	icon: string,
	hint: string,
	description: string,
	bonusLabel: string,
	accentColor: Color3,
	discoveryReward: number,
	bonuses: SpecialRecipeBonus,
}

export type DNA = {
	Degats: number,
	Cadence: number,
	Vitalite: number,
	Rendement: number,
	Element: ElementType,
	TraitSpecial: TraitSpecialType,
}

export type PartialDNA = {
	Degats: number?,
	Cadence: number?,
	Vitalite: number?,
	Rendement: number?,
	Element: ElementType?,
	TraitSpecial: TraitSpecialType?,
}

export type SeedInstance = {
	uid: string,
	primaryId: string,
	secondaryId: string?,
	dna: DNA,
	rarity: string,
	category: string?,
	organs: OrganMap,
	customName: string?,
	isFavorite: boolean?,
	recipeId: string?,
	createdAt: number,
}

export type ComputedPlantStats = {
	primaryId: string,
	secondaryId: string?,
	displayName: string,
	role: string,
	roles: { string },
	canFarm: boolean,
	canShoot: boolean,
	isFarm: boolean,
	isShooter: boolean,
	isTank: boolean,
	isRapid: boolean,
	rarity: string,
	cost: number,
	maxHp: number,
	growTime: number,
	damage: number,
	fireRate: number,
	projectileSpeed: number,
	shotsPerVolley: number,
	volleyDelay: number,
	splashRadius: number,
	killBonus: number,
	sunProduction: number,
	sunInterval: number,
	harvestBonusMultiplier: number,
	element: ElementType,
	traitSpecial: TraitSpecialType,
	projectileColor: Color3,
	pierceCount: number,
	thornsDamage: number,
	magnetRange: number,
	slowFactor: number?,
	slowDuration: number?,
	range: number?,
	recipeId: string?,
	recipeName: string?,
	recipeBonusLabel: string?,
	recipeIcon: string?,
	synergies: { OrganSynergyEntry }?,
	synergyIds: { string }?,
	synergyModifiers: { [string]: any }?,
}

export type OrganSynergyEntry = {
	id: string,
	name: string,
	icon: string,
	color: Color3,
	description: string,
	bonusLabel: string,
}

export type OrganGraftPreview = {
	valid: boolean,
	reason: string?,
	organSlot: OrganSlot,
	currentSpecies: string,
	targetSpecies: string,
	beforeOrgans: OrganMap,
	afterOrgans: OrganMap,
	beforeStats: ComputedPlantStats,
	afterStats: ComputedPlantStats,
	costInfo: { cash: number, organParts: number },
	unlockedRecipeName: string?,
	unlockedRecipeIcon: string?,
}

local GeneticsSystem = {}

GeneticsSystem.GENE_SLOTS = {
	"Degats",
	"Cadence",
	"Vitalite",
	"Rendement",
	"Element",
	"TraitSpecial",
} :: { GeneSlot }

GeneticsSystem.ORGAN_KEYS = {
	"Base",
	"Stem",
	"Core",
	"Head",
	"Limbs",
	"Hat",
} :: { OrganSlot }

-- Correspondance officielle 1 Gène = 1 Organe 3D alignée sur nos modèles Brainrot v4 (Étape 25)
GeneticsSystem.ORGAN_MAPPING = {
	Degats = {
		organKey = "Core",
		socketName = "Visage_Coeur",
		label = "Visage / Cœur",
		icon = "😎",
		effect = "Dégâts & identité du tir frontal",
	},
	Cadence = {
		organKey = "Limbs",
		socketName = "Membres_Armes",
		label = "Bras / Armes",
		icon = "💪",
		effect = "Cadence de tir & récolte",
	},
	Vitalite = {
		organKey = "Stem",
		socketName = "Tige_Torse",
		label = "Torse / Tige",
		icon = "🛡️",
		effect = "PV max & solidité",
	},
	Rendement = {
		organKey = "Base",
		socketName = "Base_Pieds",
		label = "Pieds / Racines",
		icon = "🌱",
		effect = "Production solaire & récolte",
	},
	Element = {
		organKey = "Head",
		socketName = "Petales_Collerette",
		label = "Pétales / Épaules",
		icon = "✨",
		effect = "Élément & aura de projectile",
	},
	TraitSpecial = {
		organKey = "Hat",
		socketName = "Coiffe_Chapeau",
		label = "Coiffe / Chapeau",
		icon = "👑",
		effect = "Trait spécial & aura",
	},
} :: { [GeneSlot]: OrganMappingInfo }

-- Ordre & fiches UI pour les 6 emplacements d'organes dans le Labo d'Organes 3D
GeneticsSystem.ORGAN_UI_ORDER = { "Core", "Head", "Limbs", "Stem", "Base", "Hat" } :: { OrganSlot }

GeneticsSystem.ORGAN_UI_INFO = {
	Core = {
		organKey = "Core",
		label = "Visage / Cœur",
		shortLabel = "Visage",
		icon = "😎",
		geneSlot = "Degats",
		effect = "Dégâts & identité du tir frontal",
	},
	Head = {
		organKey = "Head",
		label = "Pétales / Épaules",
		shortLabel = "Pétales",
		icon = "✨",
		geneSlot = "Element",
		effect = "Élément & aura de projectile",
	},
	Limbs = {
		organKey = "Limbs",
		label = "Bras / Armes",
		shortLabel = "Bras",
		icon = "💪",
		geneSlot = "Cadence",
		effect = "Cadence de tir & récolte",
	},
	Stem = {
		organKey = "Stem",
		label = "Torse / Tige",
		shortLabel = "Torse",
		icon = "🛡️",
		geneSlot = "Vitalite",
		effect = "PV max & solidité",
	},
	Base = {
		organKey = "Base",
		label = "Pieds / Racines",
		shortLabel = "Pieds",
		icon = "🌱",
		geneSlot = "Rendement",
		effect = "Production solaire & récolte",
	},
	Hat = {
		organKey = "Hat",
		label = "Coiffe / Chapeau",
		shortLabel = "Coiffe",
		icon = "👑",
		geneSlot = "TraitSpecial",
		effect = "Trait spécial & aura",
	},
}

GeneticsSystem.ELEMENTS = { "Neutre", "Feu", "Gel", "Acide", "Brainrot" } :: { ElementType }
GeneticsSystem.ACTIVE_ELEMENTS = { "Feu", "Gel", "Acide", "Brainrot" } :: { ElementType }
GeneticsSystem.TRAITS =
	{ "Aucun", "Perforant", "DoubleTir", "Epines", "Magnetique", "CryoChill" } :: { TraitSpecialType }
GeneticsSystem.ACTIVE_TRAITS = { "Perforant", "DoubleTir", "Epines", "Magnetique", "CryoChill" } :: { TraitSpecialType }

-- Liste générique des espèces végétales enregistrées dans GameConfig (extensible sans hardcode)
local function buildSpeciesList(): { string }
	local list: { string } = {}
	local seen: { [string]: boolean } = {}
	if type(GameConfig.PLANT_ORDER) == "table" then
		for _, id in ipairs(GameConfig.PLANT_ORDER) do
			if type(id) == "string" and GameConfig.PLANTS[id] ~= nil and not seen[id] then
				seen[id] = true
				table.insert(list, id)
			end
		end
	end
	for id in pairs(GameConfig.PLANTS or {}) do
		if type(id) == "string" and not seen[id] then
			seen[id] = true
			table.insert(list, id)
		end
	end
	return list
end

GeneticsSystem.SPECIES_LIST = buildSpeciesList()

function GeneticsSystem.GetSpeciesList(): { string }
	return buildSpeciesList()
end

function GeneticsSystem.IsKnownSpecies(speciesId: any): boolean
	return type(speciesId) == "string" and GameConfig.PLANTS[speciesId] ~= nil
end

-- Recettes secrètes d'hybrides spéciaux (Étape 13)
GeneticsSystem.SPECIAL_RECIPE_ORDER = {
	"TournesolLaser",
	"MortierToxique",
	"ForteresseEpines",
	"BunkerSolaire",
	"MitrailletteSigma",
	"CanonPyroSigma",
} :: { string }

GeneticsSystem.SPECIAL_RECIPES = {
	TournesolLaser = {
		id = "TournesolLaser",
		parentA = "TournesolSkibidi",
		parentB = "PistoSigma",
		name = "Tournesol Laser",
		icon = "🌞",
		hint = "Croise la source de lumière de départ avec le tireur emblématique.",
		description = "Hybride solaire à rayons laser : génère du BrainCash tout en tirant des rayons rapides.",
		bonusLabel = "+25 % Dégâts • +20 % Cadence • +15 % Solaire",
		accentColor = Color3.fromRGB(255, 225, 65),
		discoveryReward = 75,
		bonuses = {
			damageMult = 1.25,
			fireRateMult = 0.83,
			sunProductionMult = 1.15,
		},
	},
	MortierToxique = {
		id = "MortierToxique",
		parentA = "ChampiAcide",
		parentB = "BombaBrainrot",
		name = "Mortier Toxique",
		icon = "☣️",
		hint = "Mélange les spores corrosives avec l'explosif de zone.",
		description = "Bombarde les rangées d'obus acides explosifs qui fondent les carapaces en zone.",
		bonusLabel = "+25 % Dégâts • +3 studs Zone • Élément Acide",
		accentColor = Color3.fromRGB(165, 255, 55),
		discoveryReward = 150,
		bonuses = {
			damageMult = 1.25,
			splashRadiusBonus = 3,
			forcedElement = "Acide",
		},
	},
	ForteresseEpines = {
		id = "ForteresseEpines",
		parentA = "NoixGigaChad",
		parentB = "CactusTungTung",
		name = "Forteresse Épines",
		icon = "🛡️",
		hint = "Fusionne la muraille végétale avec le tireur à pointes.",
		description = "Bastion épineux blindé qui tire en rafale et renvoie de lourds dégâts aux morsures.",
		bonusLabel = "+30 % PV • +20 Épines • +10 $/kill",
		accentColor = Color3.fromRGB(220, 170, 80),
		discoveryReward = 110,
		bonuses = {
			maxHpMult = 1.30,
			thornsBonus = 20,
			killBonusAdd = 10,
		},
	},
	BunkerSolaire = {
		id = "BunkerSolaire",
		parentA = "TournesolSkibidi",
		parentB = "NoixGigaChad",
		name = "Bunker Solaire",
		icon = "🏰",
		hint = "Protège ta ferme solaire de départ derrière une coque incassable.",
		description = "Producteur solaire fortifié capable de tenir la ligne tout en finançant ton jardin.",
		bonusLabel = "+35 % PV • +25 % Production solaire",
		accentColor = Color3.fromRGB(245, 195, 85),
		discoveryReward = 90,
		bonuses = {
			maxHpMult = 1.35,
			sunProductionMult = 1.25,
		},
	},
	MitrailletteSigma = {
		id = "MitrailletteSigma",
		parentA = "PistoSigma",
		parentB = "CactusTungTung",
		name = "Mitraillette Sigma",
		icon = "⚡",
		hint = "Assemble le tireur classique et la double rafale dorée.",
		description = "Sature toute la ligne avec des salves ultra-rapides et rentables.",
		bonusLabel = "+1 Tir/salve • +10 Vitesse • +10 $/kill",
		accentColor = Color3.fromRGB(115, 255, 130),
		discoveryReward = 100,
		bonuses = {
			extraShots = 1,
			projectileSpeedBonus = 10,
			killBonusAdd = 10,
		},
	},
	CanonPyroSigma = {
		id = "CanonPyroSigma",
		parentA = "PistoSigma",
		parentB = "BombaBrainrot",
		name = "Canon Pyro-Sigma",
		icon = "🔥",
		hint = "Charge les pois énergétiques avec de la poudre explosive.",
		description = "Tire des obus sigma incendiaires à cadence soutenue avec souffle explosif.",
		bonusLabel = "+20 % Dégâts • +2 studs Zone • +18 % Cadence",
		accentColor = Color3.fromRGB(255, 115, 45),
		discoveryReward = 130,
		bonuses = {
			damageMult = 1.20,
			splashRadiusBonus = 2,
			fireRateMult = 0.85,
		},
	},
} :: { [string]: SpecialRecipe }

local DEGATS_MULT: { number } = { 1.0, 1.25, 1.55, 1.9, 2.35 }
local CADENCE_MULT: { number } = { 1.0, 1.15, 1.32, 1.52, 1.75 }
local VITALITE_MULT: { number } = { 1.0, 1.3, 1.65, 2.1, 2.7 }
local RENDEMENT_MULT: { number } = { 1.0, 1.3, 1.65, 2.1, 2.6 }

local economyConfig: any = if type(GameConfig.ECONOMY) == "table" then GameConfig.ECONOMY else {}
local NUMERIC_UPGRADE_COSTS: { [number]: number } = (economyConfig.NUMERIC_UPGRADE_COSTS :: any)
	or {
		[1] = 55,
		[2] = 120,
		[3] = 240,
		[4] = 420,
	}

local ORGAN_GRAFT_COST = tonumber(economyConfig.ORGAN_GRAFT_COST) or 65
local ORGAN_GRAFT_INVENTORY_COST = tonumber(economyConfig.ORGAN_GRAFT_INVENTORY_COST) or 30
local ORGAN_GRAFT_PARTS_COST = tonumber(economyConfig.ORGAN_GRAFT_PARTS_COST) or 1
local ELEMENT_ROLL_COST = tonumber(economyConfig.ELEMENT_ROLL_COST) or 130
local TRAIT_ROLL_COST = tonumber(economyConfig.TRAIT_ROLL_COST) or 190
local HYBRID_PLANT_COST_MULT = tonumber(economyConfig.HYBRID_PLANT_COST_MULT) or 0.65

local ELEMENT_COLORS: { [string]: Color3 } = {
	Neutre = Color3.fromRGB(90, 255, 80),
	Feu = Color3.fromRGB(255, 105, 40),
	Gel = Color3.fromRGB(115, 225, 255),
	Acide = Color3.fromRGB(165, 255, 55),
	Brainrot = Color3.fromRGB(210, 75, 255),
}

local ELEMENT_LABELS: { [string]: string } = {
	Neutre = "Neutre",
	Feu = "Feu",
	Gel = "Gel",
	Acide = "Acide",
	Brainrot = "Brainrot",
}

local TRAIT_LABELS: { [string]: string } = {
	Aucun = "Aucun",
	Perforant = "Perforant",
	DoubleTir = "Double tir",
	Epines = "Épines",
	Magnetique = "Magnétique",
	CryoChill = "Cryo-Chill",
}

-- Affinités élémentaires des têtes/pétales et traits des coiffes greffées (Étape 33A + Pilote M1 + Lot 1–3)
local SPECIES_HEAD_ELEMENT: { [string]: ElementType } = {
	ChampiAcide = "Acide",
	BombaBrainrot = "Feu",
	CactusTungTung = "Brainrot",
	TournesolSkibidi = "Gel",
	PistoSigma = "Neutre",
	NoixGigaChad = "Neutre",
	MentheChill = "Gel",
	AloeDocteur = "Neutre",
	PimentTurbo = "Feu",
	TrefleStonks = "Neutre",
	BambouSniper = "Neutre",
	OignonPleureur = "Neutre",
	DioneeCroqueuse = "Acide",
	CitrouilleBunker = "Neutre",
	OrchideeAimant = "Neutre",
	MaisPopcorn = "Feu",
	AnanasBass = "Neutre",
	LotusCristal = "Gel",
	BananeGlissade = "Neutre",
	RafflesiaToxique = "Acide",
	DragonfruitOmega = "Brainrot",
}

local SPECIES_HAT_TRAIT: { [string]: TraitSpecialType } = {
	NoixGigaChad = "Epines",
	CactusTungTung = "DoubleTir",
	PistoSigma = "Perforant",
	TournesolSkibidi = "Magnetique",
	ChampiAcide = "Perforant",
	BombaBrainrot = "DoubleTir",
	MentheChill = "CryoChill",
	AloeDocteur = "Epines",
	PimentTurbo = "DoubleTir",
	TrefleStonks = "Magnetique",
	BambouSniper = "Perforant",
	OignonPleureur = "CryoChill",
	DioneeCroqueuse = "Perforant",
	CitrouilleBunker = "Epines",
	OrchideeAimant = "Magnetique",
	MaisPopcorn = "DoubleTir",
	AnanasBass = "CryoChill",
	LotusCristal = "Magnetique",
	BananeGlissade = "Epines",
	RafflesiaToxique = "Perforant",
	DragonfruitOmega = "DoubleTir",
}

-- Bonus spécifiques par organe pour les nouvelles espèces (Pilote M1 + Lot 1 M2)
local ORGAN_STAT_BONUSES: { [string]: { [OrganSlot]: { [string]: number } } } = {
	MentheChill = {
		Base = { growTimeReduction = 0.20, harvestMult = 1.05 },
		Stem = { hpBonus = 12 },
		Limbs = { fireRateMult = 0.94 },
		Core = { slowBonus = 0.05 },
		Head = { slowDurationBonus = 0.35 },
		Hat = { slowDurationBonus = 0.50 },
	},
	AloeDocteur = {
		Base = { growTimeReduction = 0.15, harvestMult = 1.08 },
		Stem = { hpBonus = 22 },
		Limbs = { fireRateMult = 0.95 },
		Core = { hpBonus = 18 },
		Head = { hpBonus = 12 },
		Hat = { hpBonus = 15 },
	},
	PimentTurbo = {
		Base = { harvestMult = 1.05, growTimeReduction = 0.20 },
		Stem = { growTimeReduction = 0.30 },
		Limbs = { fireRateMult = 0.86 },
		Core = { fireRateMult = 0.92 },
		Head = { fireRateMult = 0.94 },
		Hat = { fireRateMult = 0.92 },
	},
	TrefleStonks = {
		Base = { harvestMult = 1.18 },
		Stem = { hpBonus = 10 },
		Limbs = { harvestMult = 1.10 },
		Core = { harvestMult = 1.10 },
		Head = { harvestMult = 1.12 },
		Hat = { harvestMult = 1.08 },
	},
	BambouSniper = {
		Base = { harvestMult = 1.06 },
		Stem = { hpBonus = 16 },
		Limbs = { fireRateMult = 0.92 },
		Core = { hpBonus = 14 },
		Head = { hpBonus = 10 },
		Hat = { hpBonus = 10 },
	},
	OignonPleureur = {
		Base = { growTimeReduction = 0.15, harvestMult = 1.08 },
		Stem = { hpBonus = 16 },
		Limbs = { fireRateMult = 0.95 },
		Core = { hpBonus = 14 },
		Head = { slowDurationBonus = 0.25 },
		Hat = { hpBonus = 12 },
	},
	DioneeCroqueuse = {
		Base = { harvestMult = 1.05 },
		Stem = { hpBonus = 22 },
		Limbs = { fireRateMult = 0.90 },
		Core = { hpBonus = 18 },
		Head = { hpBonus = 12 },
		Hat = { fireRateMult = 0.94 },
	},
	CitrouilleBunker = {
		Base = { harvestMult = 1.05 },
		Stem = { hpBonus = 40 },
		Limbs = { hpBonus = 24 },
		Core = { hpBonus = 36 },
		Head = { hpBonus = 20 },
		Hat = { hpBonus = 25 },
	},
	OrchideeAimant = {
		Base = { harvestMult = 1.12, growTimeReduction = 0.15 },
		Stem = { hpBonus = 12 },
		Limbs = { fireRateMult = 0.94 },
		Core = { harvestMult = 1.08 },
		Head = { harvestMult = 1.08 },
		Hat = { harvestMult = 1.10 },
	},
	MaisPopcorn = {
		Base = { growTimeReduction = 0.15 },
		Stem = { hpBonus = 14 },
		Limbs = { fireRateMult = 0.92 },
		Core = { fireRateMult = 0.95 },
		Head = { hpBonus = 10 },
		Hat = { fireRateMult = 0.94 },
	},
	AnanasBass = {
		Base = { harvestMult = 1.08 },
		Stem = { hpBonus = 20 },
		Limbs = { fireRateMult = 0.92 },
		Core = { hpBonus = 16 },
		Head = { slowDurationBonus = 0.25 },
		Hat = { fireRateMult = 0.95 },
	},
	LotusCristal = {
		Base = { harvestMult = 1.10 },
		Stem = { hpBonus = 16 },
		Limbs = { fireRateMult = 0.94 },
		Core = { slowBonus = 0.04 },
		Head = { slowDurationBonus = 0.40 },
		Hat = { slowDurationBonus = 0.30 },
	},
	BananeGlissade = {
		Base = { growTimeReduction = 0.20, harvestMult = 1.08 },
		Stem = { hpBonus = 14 },
		Limbs = { fireRateMult = 0.94 },
		Core = { hpBonus = 12 },
		Head = { harvestMult = 1.06 },
		Hat = { hpBonus = 12 },
	},
	RafflesiaToxique = {
		Base = { harvestMult = 1.08 },
		Stem = { hpBonus = 20 },
		Limbs = { fireRateMult = 0.93 },
		Core = { hpBonus = 18 },
		Head = { slowDurationBonus = 0.20 },
		Hat = { fireRateMult = 0.95 },
	},
	DragonfruitOmega = {
		Base = { harvestMult = 1.15, growTimeReduction = 0.20 },
		Stem = { hpBonus = 28 },
		Limbs = { fireRateMult = 0.88 },
		Core = { fireRateMult = 0.92 },
		Head = { hpBonus = 20 },
		Hat = { fireRateMult = 0.90 },
	},
}

GeneticsSystem.SPECIES_HEAD_ELEMENT = SPECIES_HEAD_ELEMENT
GeneticsSystem.SPECIES_HAT_TRAIT = SPECIES_HAT_TRAIT
GeneticsSystem.ORGAN_STAT_BONUSES = ORGAN_STAT_BONUSES
GeneticsSystem.ORGAN_SYNERGY_ORDER = GameConfig.ORGAN_SYNERGY_ORDER or {}
GeneticsSystem.ORGAN_SYNERGIES = GameConfig.ORGAN_SYNERGIES or {}

--[[
	Évalue les 8 synergies d'organes déterministes pour une carte `organs` + `dna`.
	Garde-fou strict : exige au moins 2 espèces distinctes dans les organes équipés
	(une plante pure mono-espèce ne déclenche JAMAIS de synergie).
]]
function GeneticsSystem.EvaluateSynergies(
	organs: OrganMap?,
	dna: PartialDNA?
): ({ OrganSynergyEntry }, { [string]: any }, { string })
	local activeList: { OrganSynergyEntry } = {}
	local activeIds: { string } = {}
	local modifiers: { [string]: any } = {
		shieldDamageMult = 1.0,
		dotDurationBonus = 0,
		adjacentHealAmount = 0,
		adjacentHealInterval = 0,
		critChance = 0,
		critDamageMult = 1.0,
		armorPierce = false,
		maxHpMult = 1.0,
		meleeReflectRatio = 0,
		sunYieldMult = 1.0,
		harvestYieldMult = 1.0,
		bonusOrbChance = 0,
		slowPowerBonus = 0,
		slowDurationMult = 1.0,
		knockbackStuds = 0,
		magnetRangeMult = 1.0,
		ricochetRange = 0,
		ricochetDamageRatio = 0,
		splashRadiusMult = 1.0,
		deathBlastDamageRatio = 0,
		deathBlastRadius = 0,
	}

	if type(organs) ~= "table" then
		return activeList, modifiers, activeIds
	end

	local organsAny = organs :: { [string]: any }
	local distinctSpecies: { [string]: boolean } = {}
	local distinctCount = 0
	for _, slotKey in ipairs(GeneticsSystem.ORGAN_KEYS) do
		local sp = organsAny[slotKey]
		if type(sp) == "string" and sp ~= "" then
			if not distinctSpecies[sp] then
				distinctSpecies[sp] = true
				distinctCount += 1
			end
		end
	end

	-- Garde-fou strict : aucune synergie sur plante pure mono-espèce
	if distinctCount < 2 then
		return activeList, modifiers, activeIds
	end

	local headSpecies = if type(organsAny.Head) == "string" then organsAny.Head else ""
	local limbsSpecies = if type(organsAny.Limbs) == "string" then organsAny.Limbs else ""
	local headElem = SPECIES_HEAD_ELEMENT[headSpecies] or ""
	local dnaElem = if type(dna) == "table" and type((dna :: any).Element) == "string"
		then tostring((dna :: any).Element)
		else ""

	local matched: { [string]: boolean } = {
		PyroCryo = (headElem == "Gel" or dnaElem == "Gel")
			and (distinctSpecies.PimentTurbo == true or distinctSpecies.BombaBrainrot == true),
		BioToxique = distinctSpecies.AloeDocteur == true
			and (distinctSpecies.ChampiAcide == true or distinctSpecies.RafflesiaToxique == true),
		SniperCrit = (headSpecies == "BambouSniper" or limbsSpecies == "BambouSniper")
			and (distinctSpecies.PistoSigma == true or distinctSpecies.CactusTungTung == true),
		BunkerEpineux = distinctSpecies.NoixGigaChad == true and distinctSpecies.CitrouilleBunker == true,
		EcoJackpot = distinctSpecies.TournesolSkibidi == true and distinctSpecies.TrefleStonks == true,
		ControleSonique = distinctSpecies.AnanasBass == true
			and (distinctSpecies.OignonPleureur == true or distinctSpecies.BananeGlissade == true),
		AimantCristal = distinctSpecies.OrchideeAimant == true and distinctSpecies.LotusCristal == true,
		ChaosBrainrot = distinctSpecies.BombaBrainrot == true and distinctSpecies.DragonfruitOmega == true,
	}

	local catalog = GameConfig.ORGAN_SYNERGIES or {}
	local order = GameConfig.ORGAN_SYNERGY_ORDER or {}
	for _, synId in ipairs(order) do
		if matched[synId] then
			local def = catalog[synId]
			if def then
				table.insert(activeIds, synId)
				table.insert(activeList, {
					id = synId,
					name = tostring(def.name or synId),
					icon = tostring(def.icon or "✨"),
					color = if typeof(def.color) == "Color3" then def.color else Color3.fromRGB(145, 235, 255),
					description = tostring(def.description or ""),
					bonusLabel = tostring(def.bonusLabel or ""),
				})
				if def.shieldDamageMult then
					modifiers.shieldDamageMult = math.min(1.30, modifiers.shieldDamageMult * def.shieldDamageMult)
				end
				if def.dotDurationBonus then
					modifiers.dotDurationBonus = math.min(0.30, modifiers.dotDurationBonus + def.dotDurationBonus)
				end
				if def.adjacentHealAmount then
					modifiers.adjacentHealAmount = math.max(modifiers.adjacentHealAmount, def.adjacentHealAmount)
					modifiers.adjacentHealInterval =
						math.max(modifiers.adjacentHealInterval, tonumber(def.adjacentHealInterval) or 3.5)
				end
				if def.critChance then
					modifiers.critChance = math.min(0.30, modifiers.critChance + def.critChance)
					modifiers.critDamageMult = math.max(modifiers.critDamageMult, tonumber(def.critDamageMult) or 1.60)
				end
				if def.armorPierce then
					modifiers.armorPierce = true
				end
				if def.maxHpMult then
					modifiers.maxHpMult = math.min(1.30, modifiers.maxHpMult * def.maxHpMult)
				end
				if def.meleeReflectRatio then
					modifiers.meleeReflectRatio = math.min(0.30, modifiers.meleeReflectRatio + def.meleeReflectRatio)
				end
				if def.sunYieldMult then
					modifiers.sunYieldMult = math.min(1.30, modifiers.sunYieldMult * def.sunYieldMult)
				end
				if def.harvestYieldMult then
					modifiers.harvestYieldMult = math.min(1.30, modifiers.harvestYieldMult * def.harvestYieldMult)
				end
				if def.bonusOrbChance then
					modifiers.bonusOrbChance = math.min(0.30, modifiers.bonusOrbChance + def.bonusOrbChance)
				end
				if def.slowPowerBonus then
					modifiers.slowPowerBonus = math.min(0.25, modifiers.slowPowerBonus + def.slowPowerBonus)
				end
				if def.slowDurationMult then
					modifiers.slowDurationMult = math.min(1.30, modifiers.slowDurationMult * def.slowDurationMult)
				end
				if def.knockbackStuds then
					modifiers.knockbackStuds = math.max(modifiers.knockbackStuds, def.knockbackStuds)
				end
				if def.magnetRangeMult then
					modifiers.magnetRangeMult = math.min(1.30, modifiers.magnetRangeMult * def.magnetRangeMult)
				end
				if def.ricochetRange then
					modifiers.ricochetRange = math.max(modifiers.ricochetRange, def.ricochetRange)
					modifiers.ricochetDamageRatio =
						math.max(modifiers.ricochetDamageRatio, tonumber(def.ricochetDamageRatio) or 0.45)
				end
				if def.splashRadiusMult then
					modifiers.splashRadiusMult = math.min(1.30, modifiers.splashRadiusMult * def.splashRadiusMult)
				end
				if def.deathBlastDamageRatio then
					modifiers.deathBlastDamageRatio =
						math.max(modifiers.deathBlastDamageRatio, def.deathBlastDamageRatio)
					modifiers.deathBlastRadius =
						math.max(modifiers.deathBlastRadius, tonumber(def.deathBlastRadius) or 9)
				end
			end
		end
	end

	return activeList, modifiers, activeIds
end

local SLOT_LABELS: { [string]: string } = {
	Degats = "Dégâts",
	Cadence = "Cadence",
	Vitalite = "Vitalité",
	Rendement = "Rendement",
	Element = "Élément",
	TraitSpecial = "Trait spécial",
}

local RARITY_MULT: { [string]: number } = {
	Commun = 1.0,
	Rare = 1.08,
	Epique = 1.18,
	Legendaire = 1.3,
	Mythique = 1.4,
	Brainrot = 1.45,
	Hybride = 1.15,
}

GeneticsSystem.RARITY_COLORS = {
	Commun = Color3.fromRGB(165, 175, 195),
	Rare = Color3.fromRGB(70, 160, 255),
	Epique = Color3.fromRGB(178, 85, 255),
	Legendaire = Color3.fromRGB(255, 195, 45),
	Mythique = Color3.fromRGB(255, 65, 210),
	Brainrot = Color3.fromRGB(255, 65, 210),
	Hybride = Color3.fromRGB(95, 235, 195),
}

local function isNumericSlot(slot: GeneSlot): boolean
	return slot == "Degats" or slot == "Cadence" or slot == "Vitalite" or slot == "Rendement"
end

local function isValidElement(value: any): boolean
	if typeof(value) ~= "string" then
		return false
	end
	for _, elem in ipairs(GeneticsSystem.ELEMENTS) do
		if elem == value then
			return true
		end
	end
	return false
end

local function isValidTrait(value: any): boolean
	if typeof(value) ~= "string" then
		return false
	end
	for _, trait in ipairs(GeneticsSystem.TRAITS) do
		if trait == value then
			return true
		end
	end
	return false
end

local function clampLevel(level: any): number
	if typeof(level) ~= "number" or level ~= level or level == math.huge or level == -math.huge then
		return 1
	end
	return math.clamp(math.floor(level + 0.5), 1, 5)
end

local function computeRarityFromDNA(dna: DNA, isHybrid: boolean): string
	local score = dna.Degats + dna.Cadence + dna.Vitalite + dna.Rendement
	if dna.Element ~= "Neutre" then
		score += 2
	end
	if dna.TraitSpecial ~= "Aucun" then
		score += 3
	end
	if isHybrid then
		score += 2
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
	else
		return "Commun"
	end
end

local function getPlantConfig(plantId: string): any
	local plant = GameConfig.PLANTS[plantId]
	if plant then
		return plant
	end
	return GameConfig.PLANTS.PistoSigma
end

function GeneticsSystem.CreateBaseDNA(plantId: string): DNA
	local plant = GameConfig.PLANTS[plantId]
	local defaultElement: ElementType = "Neutre"
	if plant and plant.defaultElement and isValidElement(plant.defaultElement) then
		defaultElement = plant.defaultElement :: ElementType
	end

	local defaultTrait: TraitSpecialType = "Aucun"
	if plant and (tonumber(plant.pierceCount) or 0) > 0 then
		defaultTrait = "Perforant"
	end

	return {
		Degats = 1,
		Cadence = 1,
		Vitalite = 1,
		Rendement = 1,
		Element = defaultElement,
		TraitSpecial = defaultTrait,
	}
end

local function resolveCategory(category: any): string
	if typeof(category) == "string" and category ~= "" then
		local meta = GameConfig.CATEGORY_META
		if type(meta) ~= "table" or meta[category] ~= nil then
			return category
		end
	end
	return "BrainrotCore"
end

function GeneticsSystem.CreateDefaultOrgans(plantId: string): OrganMap
	local fallbackId = if GameConfig.PLANTS[plantId] ~= nil then plantId else "PistoSigma"
	return {
		Base = fallbackId,
		Stem = fallbackId,
		Core = fallbackId,
		Head = fallbackId,
		Limbs = fallbackId,
		Hat = fallbackId,
	}
end

-- Accepte toute espèce de plante connue OU tout futur organe Bio-Lab préfixé `Zombie_` (Hook V1.1)
function GeneticsSystem.IsValidOrganSpecies(speciesId: any): boolean
	if type(speciesId) ~= "string" or speciesId == "" or #speciesId > 40 then
		return false
	end
	if GameConfig.PLANTS[speciesId] ~= nil then
		return true
	end
	if string.sub(speciesId, 1, 7) == "Zombie_" and string.match(speciesId, "^[A-Za-z0-9_]+$") ~= nil then
		return true
	end
	return false
end

function GeneticsSystem.NormalizeOrgans(primaryId: string, rawOrgans: { [string]: any }?): OrganMap
	local fallbackId = if GameConfig.PLANTS[primaryId] ~= nil then primaryId else "PistoSigma"
	local result = GeneticsSystem.CreateDefaultOrgans(fallbackId)
	if type(rawOrgans) == "table" then
		for _, organKey in ipairs(GeneticsSystem.ORGAN_KEYS) do
			local candidate = rawOrgans[organKey]
			if GeneticsSystem.IsValidOrganSpecies(candidate) then
				(result :: any)[organKey] = candidate
			end
		end
	end
	return result
end

function GeneticsSystem.GetOrganMapping(geneSlot: GeneSlot): OrganMappingInfo
	return GeneticsSystem.ORGAN_MAPPING[geneSlot] or GeneticsSystem.ORGAN_MAPPING.Degats
end

function GeneticsSystem.FindSpecialRecipe(speciesA: string?, speciesB: string?): SpecialRecipe?
	if type(speciesA) ~= "string" or type(speciesB) ~= "string" then
		return nil
	end
	if speciesA == "" or speciesB == "" or speciesA == speciesB then
		return nil
	end
	for _, recipeId in ipairs(GeneticsSystem.SPECIAL_RECIPE_ORDER) do
		local recipe = GeneticsSystem.SPECIAL_RECIPES[recipeId]
		if recipe then
			if
				(recipe.parentA == speciesA and recipe.parentB == speciesB)
				or (recipe.parentA == speciesB and recipe.parentB == speciesA)
			then
				return recipe
			end
		end
	end
	return nil
end

function GeneticsSystem.GetSpecialRecipeById(recipeId: string?): SpecialRecipe?
	if type(recipeId) ~= "string" or recipeId == "" then
		return nil
	end
	return GeneticsSystem.SPECIAL_RECIPES[recipeId]
end

function GeneticsSystem.GetAllSpecialRecipes(): { SpecialRecipe }
	local list: { SpecialRecipe } = {}
	for _, recipeId in ipairs(GeneticsSystem.SPECIAL_RECIPE_ORDER) do
		local recipe = GeneticsSystem.SPECIAL_RECIPES[recipeId]
		if recipe then
			table.insert(list, recipe)
		end
	end
	return list
end

function GeneticsSystem.GetRecycleRefund(seed: SeedInstance): number
	if type(seed) ~= "table" then
		return 25
	end
	local isHybrid = type(seed.secondaryId) == "string"
		and seed.secondaryId ~= ""
		and seed.secondaryId ~= seed.primaryId
	local refund = if isHybrid then 60 else 35
	local dna: any = if type(seed.dna) == "table" then seed.dna else {}
	local degats = clampLevel(dna.Degats)
	local cadence = clampLevel(dna.Cadence)
	local vitalite = clampLevel(dna.Vitalite)
	local rendement = clampLevel(dna.Rendement)
	refund += math.max(0, (degats + cadence + vitalite + rendement) - 4) * 15
	if type(dna.Element) == "string" and dna.Element ~= "Neutre" then
		refund += 25
	end
	if type(dna.TraitSpecial) == "string" and dna.TraitSpecial ~= "Aucun" then
		refund += 35
	end
	if isHybrid and GeneticsSystem.FindSpecialRecipe(seed.primaryId, seed.secondaryId) ~= nil then
		refund += 25
	end
	return math.clamp(math.round(refund), 25, 350)
end

function GeneticsSystem.PickBestGeneForExtraction(dna: DNA): (GeneSlot, any)
	if type(dna) == "table" then
		if type(dna.TraitSpecial) == "string" and dna.TraitSpecial ~= "Aucun" and isValidTrait(dna.TraitSpecial) then
			return "TraitSpecial", dna.TraitSpecial
		end
		if type(dna.Element) == "string" and dna.Element ~= "Neutre" and isValidElement(dna.Element) then
			return "Element", dna.Element
		end
		local bestSlot: GeneSlot = "Degats"
		local bestLevel = clampLevel((dna :: any).Degats)
		local numericOrder: { GeneSlot } = { "Degats", "Cadence", "Vitalite", "Rendement" }
		for _, slot in ipairs(numericOrder) do
			local lvl = clampLevel((dna :: any)[slot])
			if lvl > bestLevel then
				bestLevel = lvl
				bestSlot = slot
			end
		end
		return bestSlot, bestLevel
	end
	return "Degats", 1
end

function GeneticsSystem.CreateSeedInstance(
	plantId: string,
	dnaOverride: PartialDNA?,
	secondaryId: string?,
	uid: string?,
	category: string?,
	organsOverride: { [string]: any }?,
	extraMeta: { customName: string?, isFavorite: boolean?, recipeId: string? }?
): SeedInstance
	local dna = GeneticsSystem.CreateBaseDNA(plantId)

	if dnaOverride then
		if dnaOverride.Degats ~= nil then
			dna.Degats = clampLevel(dnaOverride.Degats)
		end
		if dnaOverride.Cadence ~= nil then
			dna.Cadence = clampLevel(dnaOverride.Cadence)
		end
		if dnaOverride.Vitalite ~= nil then
			dna.Vitalite = clampLevel(dnaOverride.Vitalite)
		end
		if dnaOverride.Rendement ~= nil then
			dna.Rendement = clampLevel(dnaOverride.Rendement)
		end
		if dnaOverride.Element ~= nil and isValidElement(dnaOverride.Element) then
			dna.Element = dnaOverride.Element
		end
		if dnaOverride.TraitSpecial ~= nil and isValidTrait(dnaOverride.TraitSpecial) then
			dna.TraitSpecial = dnaOverride.TraitSpecial
		end
	end

	local validSecondary: string? = nil
	if secondaryId and secondaryId ~= "" and secondaryId ~= plantId and GameConfig.PLANTS[secondaryId] then
		validSecondary = secondaryId
	end

	local resolvedUid = if uid and uid ~= "" then uid else HttpService:GenerateGUID(false)
	local rarity = computeRarityFromDNA(dna, validSecondary ~= nil)
	local matchedRecipe = GeneticsSystem.FindSpecialRecipe(plantId, validSecondary)
	local customName: string? = nil
	if extraMeta and type(extraMeta.customName) == "string" and extraMeta.customName ~= "" then
		customName = extraMeta.customName
	end
	local isFavorite = (extraMeta ~= nil and extraMeta.isFavorite == true)

	return {
		uid = resolvedUid,
		primaryId = plantId,
		secondaryId = validSecondary,
		dna = dna,
		rarity = rarity,
		category = resolveCategory(category),
		organs = GeneticsSystem.NormalizeOrgans(plantId, organsOverride),
		customName = customName,
		isFavorite = isFavorite,
		recipeId = if matchedRecipe then matchedRecipe.id else nil,
		createdAt = os.time(),
	}
end

-- Résout la configuration d'un organe avec garde-fou explicite sur GameConfig.PLANTS
-- (les futurs organes hors catalogue plantes, ex. Zombie_*, conservent l'espèce fallback sans injecter PistoSigma)
local function resolveOrganConfig(rawSpecies: any, fallbackCfg: any): (string, any)
	if type(rawSpecies) == "string" and GameConfig.PLANTS[rawSpecies] ~= nil then
		return rawSpecies, GameConfig.PLANTS[rawSpecies]
	end
	return fallbackCfg.id, fallbackCfg
end

-- Calcule l'espèce étrangère majoritaire parmi les 6 organes (départage selon ORGAN_UI_ORDER)
local function computeMajorityForeignSpecies(primaryId: string, organsMap: { [string]: any }): string?
	local counts: { [string]: number } = {}
	for _, key in ipairs(GeneticsSystem.ORGAN_UI_ORDER) do
		local sp = organsMap[key]
		if type(sp) == "string" and sp ~= primaryId and GameConfig.PLANTS[sp] ~= nil then
			counts[sp] = (counts[sp] or 0) + 1
		end
	end

	local bestSpecies: string? = nil
	local bestCount = 0
	for _, key in ipairs(GeneticsSystem.ORGAN_UI_ORDER) do
		local sp = organsMap[key]
		if type(sp) == "string" and counts[sp] ~= nil then
			local c = counts[sp]
			if c > bestCount then
				bestCount = c
				bestSpecies = sp
			end
		end
	end

	return bestSpecies
end

function GeneticsSystem.ComputeStats(
	primaryId: string,
	secondaryId: string?,
	dna: DNA,
	rarity: string?,
	customName: string?,
	organs: OrganMap?
): ComputedPlantStats
	local primary = getPlantConfig(primaryId)
	local secondary: any = nil
	if secondaryId and secondaryId ~= "" and secondaryId ~= primaryId and GameConfig.PLANTS[secondaryId] then
		secondary = GameConfig.PLANTS[secondaryId]
	end
	local specialRecipe = GeneticsSystem.FindSpecialRecipe(primary.id, if secondary then secondary.id else nil)

	local degatsLevel = clampLevel(dna.Degats)
	local cadenceLevel = clampLevel(dna.Cadence)
	local vitaliteLevel = clampLevel(dna.Vitalite)
	local rendementLevel = clampLevel(dna.Rendement)

	local degatsMult = DEGATS_MULT[degatsLevel]
	local cadenceMult = CADENCE_MULT[cadenceLevel]
	local vitaliteMult = VITALITE_MULT[vitaliteLevel]
	local rendementMult = RENDEMENT_MULT[rendementLevel]

	local resolvedRarity = rarity or computeRarityFromDNA(dna, secondary ~= nil)
	local rarityMult = RARITY_MULT[resolvedRarity] or 1.0

	local hasOrgans = type(organs) == "table"
	local speciesBase = primary.id
	local cfgBase: any = primary
	local cfgStem: any = primary
	local speciesCore = primary.id
	local cfgCore: any = primary
	local speciesLimbs = primary.id
	local cfgLimbs: any = primary
	local speciesHead = primary.id
	local cfgHead: any = primary
	local speciesHat = primary.id
	local cfgHat: any = primary

	local foreignOrganCount = 0
	local graftSynergyMult = 1.0
	local foreignCostSum = 0

	if hasOrgans then
		local organsAny = organs :: { [string]: any }
		speciesBase, cfgBase = resolveOrganConfig(organsAny.Base, primary)
		local _, resolvedStemCfg = resolveOrganConfig(organsAny.Stem, primary)
		cfgStem = resolvedStemCfg
		speciesCore, cfgCore = resolveOrganConfig(organsAny.Core, primary)
		speciesLimbs, cfgLimbs = resolveOrganConfig(organsAny.Limbs, primary)
		speciesHead, cfgHead = resolveOrganConfig(organsAny.Head, primary)
		speciesHat, cfgHat = resolveOrganConfig(organsAny.Hat, primary)

		local organCfgBySlot: { [OrganSlot]: any } = {
			Base = cfgBase,
			Stem = cfgStem,
			Core = cfgCore,
			Limbs = cfgLimbs,
			Head = cfgHead,
			Hat = cfgHat,
		}
		local seenSpecies: { [string]: boolean } = {}
		local uniqueSpeciesCount = 0
		for _, slotKey in ipairs(GeneticsSystem.ORGAN_KEYS) do
			local rawSp = organsAny[slotKey]
			local effectiveSp = if GeneticsSystem.IsValidOrganSpecies(rawSp) then rawSp :: string else primary.id
			if not seenSpecies[effectiveSp] then
				seenSpecies[effectiveSp] = true
				uniqueSpeciesCount += 1
			end
			if effectiveSp ~= primary.id then
				foreignOrganCount += 1
				local slotCfg = organCfgBySlot[slotKey]
				foreignCostSum += (tonumber(slotCfg.cost) or 0) * 0.08
			end
		end
		-- +4 % de synergie par espèce distincte au-delà de la plante de base (jusqu'à +20 %)
		graftSynergyMult = 1 + math.max(0, uniqueSpeciesCount - 1) * 0.04
	end

	-- Une plante est offensive si son rôle est SHOOTER/RAPID ou si elle possède des stats de tir/morsure actives
	-- (ex. AnanasBass AURA & LotusCristal SUPPORT qui tirent malgré un rôle secondaire).
	local function isOffensivePlantCfg(cfg: any): boolean
		if type(cfg) ~= "table" then
			return false
		end
		if cfg.role == "SHOOTER" or cfg.role == "RAPID" then
			return true
		end
		return (tonumber(cfg.damage) or 0) > 0 and (tonumber(cfg.fireRate) or 0) > 0
	end

	-- Dérivation des rôles depuis les 6 organes quand `organs` est fourni (sinon repli 2-parents historique)
	local isFarm: boolean
	local isShooter: boolean
	local isRapid: boolean
	local isTank: boolean

	if hasOrgans then
		isFarm = (cfgBase ~= nil and cfgBase.role == "FARM")
			or (primary.role == "FARM")
			or (cfgCore ~= nil and cfgCore.role == "FARM")
		isShooter = isOffensivePlantCfg(cfgCore) or isOffensivePlantCfg(cfgLimbs)
		isRapid = (cfgCore ~= nil and cfgCore.role == "RAPID") or (cfgLimbs ~= nil and cfgLimbs.role == "RAPID")
		isTank = (cfgStem ~= nil and cfgStem.role == "TANK")
			or (cfgCore ~= nil and cfgCore.role == "TANK")
			or (primary.role == "TANK")
	else
		isFarm = (primary.role == "FARM") or (secondary ~= nil and secondary.role == "FARM")
		isShooter = isOffensivePlantCfg(primary) or isOffensivePlantCfg(secondary)
		isRapid = (primary.role == "RAPID") or (secondary ~= nil and secondary.role == "RAPID")
		isTank = (primary.role == "TANK") or (secondary ~= nil and secondary.role == "TANK")
	end

	local roles: { string } = {}
	if isFarm then
		table.insert(roles, "FARM")
	end
	if isShooter then
		table.insert(roles, if isRapid then "RAPID" else "SHOOTER")
	end
	if isTank then
		table.insert(roles, "TANK")
	end
	if #roles == 0 then
		table.insert(roles, primary.role)
	end

	local baseMaxHp = primary.maxHp
	local baseGrowTime = primary.growTime
	local baseCost = primary.cost
	local displayName = primary.name

	if hasOrgans then
		-- Stem pilote la vitalité et la pousse (moyenne avec Base et plante principale)
		baseMaxHp = (cfgStem.maxHp or primary.maxHp) * 0.75 + primary.maxHp * 0.25
		baseGrowTime = math.max(
			1.5,
			(primary.growTime + (cfgStem.growTime or primary.growTime) + (cfgBase.growTime or primary.growTime)) / 3
		)
		if foreignOrganCount > 0 then
			baseCost = math.round(math.min(primary.cost * 1.45, primary.cost + foreignCostSum))
		elseif secondary then
			baseCost = math.round((primary.cost + secondary.cost) * HYBRID_PLANT_COST_MULT)
		end
		if secondary then
			displayName = string.format("%s × %s", primary.name, secondary.name)
		end
	elseif secondary then
		baseMaxHp = (primary.maxHp + secondary.maxHp) * 0.55
		baseGrowTime = math.max(1.5, (primary.growTime + secondary.growTime) * 0.5)
		baseCost = math.round((primary.cost + secondary.cost) * HYBRID_PLANT_COST_MULT)
		displayName = string.format("%s × %s", primary.name, secondary.name)
	end

	-- Résolution précoce de l'élément (Head) et du trait (Hat) pour intégrer leurs bonus aux stats de combat
	local rawDnaElement: ElementType = if isValidElement(dna.Element) then dna.Element else "Neutre"
	local rawDnaTrait: TraitSpecialType = if isValidTrait(dna.TraitSpecial) then dna.TraitSpecial else "Aucun"
	local element: ElementType = rawDnaElement
	local traitSpecial: TraitSpecialType = if rawDnaTrait == "Aucun" and primary.id == "BambouSniper"
		then "Perforant"
		else rawDnaTrait
	local headElemBonusMult = 1.0
	local hatTraitSynergy = false

	if hasOrgans then
		local headAffinity: ElementType = if cfgHead.defaultElement and isValidElement(cfgHead.defaultElement)
			then cfgHead.defaultElement :: ElementType
			else (SPECIES_HEAD_ELEMENT[speciesHead] or "Neutre")

		if rawDnaElement == "Neutre" then
			if (speciesHead ~= primary.id or cfgHead.defaultElement ~= nil) and headAffinity ~= "Neutre" then
				element = headAffinity
			end
		elseif speciesHead ~= primary.id and rawDnaElement == headAffinity then
			headElemBonusMult = 1.10
		end

		if speciesHat ~= primary.id then
			local hatTrait = SPECIES_HAT_TRAIT[speciesHat]
			if hatTrait then
				if rawDnaTrait == "Aucun" then
					traitSpecial = hatTrait
				elseif rawDnaTrait == hatTrait then
					hatTraitSynergy = true
				end
			end
		end
	end

	-- Calcul des stats de tir (Core + Limbs en mode 6 organes, ou repli 2-parents)
	local damage = 0
	local fireRate = 0
	local projectileSpeed = 0
	local shotsPerVolley = 0
	local volleyDelay = 0
	local splashRadius = 0
	local killBonus = 0

	if isShooter then
		if hasOrgans then
			local coreIsShooter = isOffensivePlantCfg(cfgCore)
			local limbsIsShooter = isOffensivePlantCfg(cfgLimbs)

			if coreIsShooter and limbsIsShooter then
				if speciesCore ~= speciesLimbs then
					damage = (cfgCore.damage or 25) * 0.72 + (cfgLimbs.damage or 25) * 0.38
				else
					damage = cfgCore.damage or 25
				end
			elseif coreIsShooter then
				damage = cfgCore.damage or 25
			elseif limbsIsShooter then
				damage = 22 + ((cfgLimbs.damage or 25) * 0.35)
			end

			fireRate = cfgLimbs.fireRate or cfgCore.fireRate or 1.45
			if speciesLimbs ~= primary.id and cfgLimbs.role == "RAPID" then
				fireRate *= 0.90
			end
			projectileSpeed = cfgLimbs.projectileSpeed or cfgCore.projectileSpeed or 44
			shotsPerVolley = math.max(cfgLimbs.shotsPerVolley or 1, cfgCore.shotsPerVolley or 1)
			if
				speciesLimbs ~= speciesCore
				and (cfgLimbs.shotsPerVolley or 1) >= 2
				and (cfgCore.shotsPerVolley or 1) >= 2
			then
				shotsPerVolley = math.min(4, shotsPerVolley + 1)
			end
			volleyDelay = cfgLimbs.volleyDelay or cfgCore.volleyDelay or 0.16

			if speciesLimbs ~= speciesCore then
				splashRadius = math.max(cfgCore.splashRadius or 0, (cfgLimbs.splashRadius or 0) * 0.6)
				killBonus = (cfgCore.killBonus or 0) + math.round((cfgLimbs.killBonus or 0) * 0.5)
			else
				splashRadius = cfgCore.splashRadius or 0
				killBonus = cfgCore.killBonus or 0
			end

			damage = math.max(1, math.round(damage * degatsMult * rarityMult * graftSynergyMult * headElemBonusMult))
			fireRate = math.max(0.25, fireRate / cadenceMult)
		else
			local pIsShooter = isOffensivePlantCfg(primary)
			local sIsShooter = isOffensivePlantCfg(secondary)

			if pIsShooter and sIsShooter then
				damage = ((primary.damage or 0) + (secondary.damage or 0)) * 0.55
				fireRate = ((primary.fireRate or 1.45) + (secondary.fireRate or 1.45)) * 0.5
				projectileSpeed = ((primary.projectileSpeed or 44) + (secondary.projectileSpeed or 44)) * 0.5
				shotsPerVolley = math.max(primary.shotsPerVolley or 1, secondary.shotsPerVolley or 1)
				volleyDelay = primary.volleyDelay or secondary.volleyDelay or 0.16
			elseif pIsShooter then
				local hybridBonus = if secondary ~= nil then 1.08 else 1.0
				damage = (primary.damage or 25) * hybridBonus
				fireRate = primary.fireRate or 1.45
				projectileSpeed = primary.projectileSpeed or 44
				shotsPerVolley = primary.shotsPerVolley or 1
				volleyDelay = primary.volleyDelay or 0.16
			elseif secondary and sIsShooter then
				damage = (secondary.damage or 25) * 1.08
				fireRate = secondary.fireRate or 1.45
				projectileSpeed = secondary.projectileSpeed or 44
				shotsPerVolley = secondary.shotsPerVolley or 1
				volleyDelay = secondary.volleyDelay or 0.16
			end

			splashRadius = math.max(primary.splashRadius or 0, if secondary then (secondary.splashRadius or 0) else 0)
			killBonus = (primary.killBonus or 0) + (if secondary then (secondary.killBonus or 0) else 0)

			damage = math.max(1, math.round(damage * degatsMult * rarityMult))
			fireRate = math.max(0.25, fireRate / cadenceMult)
		end
	end

	-- Calcul des stats de ferme solaire (Base + synergie en mode 6 organes, ou repli 2-parents)
	local sunProduction = 0
	local sunInterval = 0
	if isFarm then
		if hasOrgans then
			if cfgBase.role == "FARM" then
				sunProduction = cfgBase.sunProduction or 25
				sunInterval = cfgBase.sunInterval or 6
			else
				local farmCfg = if cfgCore.role == "FARM" then cfgCore else primary
				sunProduction = (farmCfg.sunProduction or 25) * 0.75
				sunInterval = farmCfg.sunInterval or 6
			end
			sunProduction = math.max(1, math.round(sunProduction * rendementMult * rarityMult * graftSynergyMult))
			sunInterval = math.max(2.0, sunInterval / (1 + (cadenceMult - 1) * 0.5))
		else
			local pIsFarm = primary.role == "FARM"
			local sIsFarm = secondary ~= nil and secondary.role == "FARM"
			if pIsFarm and sIsFarm then
				sunProduction = ((primary.sunProduction or 25) + (secondary.sunProduction or 25)) * 0.58
				sunInterval = ((primary.sunInterval or 6) + (secondary.sunInterval or 6)) * 0.5
			elseif pIsFarm then
				sunProduction = primary.sunProduction or 25
				sunInterval = primary.sunInterval or 6
			elseif secondary and sIsFarm then
				sunProduction = secondary.sunProduction or 25
				sunInterval = secondary.sunInterval or 6
			end

			sunProduction = math.max(1, math.round(sunProduction * rendementMult * rarityMult))
			sunInterval = math.max(2.0, sunInterval / (1 + (cadenceMult - 1) * 0.5))
		end
	end

	local harvestBonusMultiplier = rendementMult * rarityMult
	if hasOrgans and speciesBase == "TournesolSkibidi" and primary.id ~= "TournesolSkibidi" then
		harvestBonusMultiplier *= 1.20
	end

	-- Couleur de projectile guidée par l'élément actif ou le parent/organe
	local projectileColor: Color3
	if element ~= "Neutre" and ELEMENT_COLORS[element] then
		projectileColor = ELEMENT_COLORS[element]
	elseif hasOrgans and cfgCore.projectileColor then
		projectileColor = cfgCore.projectileColor
	elseif primary.projectileColor then
		projectileColor = primary.projectileColor
	elseif hasOrgans and cfgLimbs.projectileColor then
		projectileColor = cfgLimbs.projectileColor
	elseif secondary and secondary.projectileColor then
		projectileColor = secondary.projectileColor
	else
		projectileColor = ELEMENT_COLORS.Neutre
	end

	-- Effets des traits spéciaux (+ synergies si le chapeau greffé correspond déjà au trait)
	local pierceCount = math.max(0, tonumber(primary.pierceCount) or 0)
	if hasOrgans and cfgHat.pierceCount then
		pierceCount = math.max(pierceCount, tonumber(cfgHat.pierceCount) or 0)
	end
	local thornsDamage = 0
	local magnetRange = 0
	local slowFactor: number? = primary.slowFactor or cfgCore.slowFactor
	local slowDuration: number? = primary.slowDuration or cfgCore.slowDuration

	if traitSpecial == "DoubleTir" and isShooter then
		shotsPerVolley += 1
		if volleyDelay <= 0 then
			volleyDelay = 0.15
		end
		if hatTraitSynergy and damage > 0 then
			damage = math.max(1, math.round(damage * 1.08))
		end
	elseif traitSpecial == "Perforant" then
		pierceCount = math.max(pierceCount, 2 + (if hatTraitSynergy then 1 else 0))
	elseif traitSpecial == "Epines" then
		thornsDamage = math.round(12 * degatsMult * rarityMult * graftSynergyMult) + (if hatTraitSynergy then 8 else 0)
	elseif traitSpecial == "Magnetique" then
		magnetRange = 24 + (if hatTraitSynergy then 8 else 0)
	elseif traitSpecial == "CryoChill" then
		slowFactor = math.min(slowFactor or 0.72, if hatTraitSynergy then 0.55 else 0.68)
		slowDuration = math.max(slowDuration or 0, if hatTraitSynergy then 2.8 else 2.2)
	end

	-- Application des bonus organes granulaires pour les espèces enregistrées (ex: MentheChill)
	local maxHp = math.max(1, math.round(baseMaxHp * vitaliteMult * rarityMult))
	if hasOrgans then
		local organsAny = organs :: { [string]: any }
		for _, slotKey in ipairs(GeneticsSystem.ORGAN_KEYS) do
			local sp = organsAny[slotKey]
			local spBonuses = if type(sp) == "string" then ORGAN_STAT_BONUSES[sp] else nil
			local slotBonus = if spBonuses then spBonuses[slotKey] else nil
			if slotBonus then
				if slotBonus.hpBonus and sp ~= primary.id then
					maxHp += math.round(slotBonus.hpBonus)
				end
				if slotBonus.fireRateMult and sp ~= primary.id and isShooter and fireRate > 0 then
					fireRate = math.max(0.25, fireRate * slotBonus.fireRateMult)
				end
				if slotBonus.growTimeReduction and sp ~= primary.id then
					baseGrowTime = math.max(1.5, baseGrowTime - slotBonus.growTimeReduction)
				end
				if slotBonus.harvestMult and sp ~= primary.id then
					harvestBonusMultiplier *= slotBonus.harvestMult
				end
				if slotBonus.slowBonus then
					slowFactor = math.clamp((slowFactor or 0.75) - slotBonus.slowBonus, 0.35, 0.90)
					slowDuration = math.max(slowDuration or 2.0, 2.0)
				end
				if slotBonus.slowDurationBonus then
					slowFactor = slowFactor or 0.72
					slowDuration = (slowDuration or 2.0) + slotBonus.slowDurationBonus
				end
			end
		end
	end

	local rangeStuds = primary.range or cfgCore.range

	-- Évaluation et application des 8 synergies d'organes (hybrides >= 2 espèces uniquement)
	local activeSynergies, synergyMods, activeSynergyIds =
		GeneticsSystem.EvaluateSynergies(if hasOrgans then organs :: OrganMap else nil, dna)
	if #activeSynergyIds > 0 then
		if synergyMods.maxHpMult and synergyMods.maxHpMult > 1 then
			maxHp = math.max(1, math.round(maxHp * synergyMods.maxHpMult))
		end
		if synergyMods.sunYieldMult and synergyMods.sunYieldMult > 1 and isFarm and sunProduction > 0 then
			sunProduction = math.max(1, math.round(sunProduction * synergyMods.sunYieldMult))
		end
		if synergyMods.harvestYieldMult and synergyMods.harvestYieldMult > 1 then
			harvestBonusMultiplier *= synergyMods.harvestYieldMult
		end
		if synergyMods.magnetRangeMult and synergyMods.magnetRangeMult > 1 and magnetRange > 0 then
			magnetRange = math.round(magnetRange * synergyMods.magnetRangeMult * 10) / 10
		end
		if synergyMods.splashRadiusMult and synergyMods.splashRadiusMult > 1 and splashRadius > 0 then
			splashRadius = math.round(splashRadius * synergyMods.splashRadiusMult * 10) / 10
		end
		if synergyMods.slowPowerBonus and synergyMods.slowPowerBonus > 0 and slowFactor then
			slowFactor = math.clamp(slowFactor - synergyMods.slowPowerBonus, 0.32, 0.90)
		end
		if synergyMods.slowDurationMult and synergyMods.slowDurationMult > 1 and slowDuration then
			slowDuration = math.round(slowDuration * synergyMods.slowDurationMult * 100) / 100
		end
	end

	-- Application des bonus passifs d'hybride spécial (Étape 13)
	if specialRecipe then
		local b = specialRecipe.bonuses
		if b.damageMult and isShooter and damage > 0 then
			damage = math.max(1, math.round(damage * b.damageMult))
		end
		if b.fireRateMult and isShooter and fireRate > 0 then
			fireRate = math.max(0.22, fireRate * b.fireRateMult)
		end
		if b.maxHpMult then
			maxHp = math.max(1, math.round(maxHp * b.maxHpMult))
		end
		if b.sunProductionMult and isFarm and sunProduction > 0 then
			sunProduction = math.max(1, math.round(sunProduction * b.sunProductionMult))
		end
		if b.splashRadiusBonus then
			splashRadius += b.splashRadiusBonus
		end
		if b.thornsBonus then
			thornsDamage += b.thornsBonus
		end
		if b.killBonusAdd then
			killBonus += b.killBonusAdd
		end
		if b.extraShots and isShooter then
			shotsPerVolley += b.extraShots
			if volleyDelay <= 0 then
				volleyDelay = 0.14
			end
		end
		if b.projectileSpeedBonus and isShooter then
			projectileSpeed += b.projectileSpeedBonus
		end
		if b.forcedElement and isValidElement(b.forcedElement) then
			element = b.forcedElement
			if ELEMENT_COLORS[element] then
				projectileColor = ELEMENT_COLORS[element]
			end
		end
	end

	if type(customName) == "string" and customName ~= "" then
		displayName = customName
	elseif specialRecipe then
		displayName = specialRecipe.name
	end

	return {
		primaryId = primary.id,
		secondaryId = if secondary then secondary.id else nil,
		displayName = displayName,
		role = if (secondary ~= nil or foreignOrganCount > 0) and #roles > 1 then "HYBRIDE" else primary.role,
		roles = roles,
		canFarm = isFarm,
		canShoot = isShooter,
		isFarm = isFarm,
		isShooter = isShooter,
		isTank = isTank,
		isRapid = isRapid,
		rarity = resolvedRarity,
		cost = baseCost,
		maxHp = maxHp,
		growTime = baseGrowTime,
		damage = damage,
		fireRate = fireRate,
		projectileSpeed = projectileSpeed,
		shotsPerVolley = shotsPerVolley,
		volleyDelay = volleyDelay,
		splashRadius = splashRadius,
		killBonus = killBonus,
		sunProduction = sunProduction,
		sunInterval = sunInterval,
		harvestBonusMultiplier = harvestBonusMultiplier,
		element = element,
		traitSpecial = traitSpecial,
		projectileColor = projectileColor,
		pierceCount = pierceCount,
		thornsDamage = thornsDamage,
		magnetRange = magnetRange,
		slowFactor = slowFactor,
		slowDuration = slowDuration,
		range = rangeStuds,
		recipeId = if specialRecipe then specialRecipe.id else nil,
		recipeName = if specialRecipe then specialRecipe.name else nil,
		recipeBonusLabel = if specialRecipe then specialRecipe.bonusLabel else nil,
		recipeIcon = if specialRecipe then specialRecipe.icon else nil,
		synergies = activeSynergies,
		synergyIds = activeSynergyIds,
		synergyModifiers = synergyMods,
	}
end

function GeneticsSystem.PreviewGeneUpgrade(
	primaryId: string,
	secondaryId: string?,
	currentDna: PartialDNA?,
	geneSlot: GeneSlot,
	currentRarity: string?,
	organs: OrganMap?
): { [string]: any }
	local safeSeed = GeneticsSystem.CreateSeedInstance(primaryId, currentDna, secondaryId, "preview", nil, organs)
	local baseDna = safeSeed.dna
	local validSecondary = safeSeed.secondaryId
	local resolvedOrgans: OrganMap? = if type(organs) == "table" then safeSeed.organs else nil
	local resolvedCurrentRarity = currentRarity or computeRarityFromDNA(baseDna, validSecondary ~= nil)
	local beforeStats =
		GeneticsSystem.ComputeStats(primaryId, validSecondary, baseDna, resolvedCurrentRarity, nil, resolvedOrgans)
	local organ = GeneticsSystem.GetOrganMapping(geneSlot)
	local currentVal = (baseDna :: any)[geneSlot]
	local cost = GeneticsSystem.GetUpgradeCost(geneSlot, currentVal)

	if isNumericSlot(geneSlot) then
		local currentLevel = clampLevel(currentVal)
		if currentLevel >= 5 then
			return {
				canUpgrade = false,
				isMaxed = true,
				isRandomRoll = false,
				cost = nil,
				organ = organ,
				currentValue = currentLevel,
				nextValue = 5,
				nextRarity = resolvedCurrentRarity,
				beforeStats = beforeStats,
				afterStats = nil,
			}
		end

		local nextDna = table.clone(baseDna)
		local nextLevel = currentLevel + 1
		(nextDna :: any)[geneSlot] = nextLevel
		local nextRarity = computeRarityFromDNA(nextDna, validSecondary ~= nil)
		local afterStats =
			GeneticsSystem.ComputeStats(primaryId, validSecondary, nextDna, nextRarity, nil, resolvedOrgans)

		return {
			canUpgrade = true,
			isMaxed = false,
			isRandomRoll = false,
			cost = cost,
			organ = organ,
			currentValue = currentLevel,
			nextValue = nextLevel,
			nextRarity = nextRarity,
			beforeStats = beforeStats,
			afterStats = afterStats,
		}
	end

	local candidates: { string } = {}
	if geneSlot == "Element" then
		for _, elem in ipairs(GeneticsSystem.ACTIVE_ELEMENTS) do
			if elem ~= baseDna.Element then
				table.insert(candidates, elem)
			end
		end
	elseif geneSlot == "TraitSpecial" then
		for _, trait in ipairs(GeneticsSystem.ACTIVE_TRAITS) do
			if trait ~= baseDna.TraitSpecial then
				table.insert(candidates, trait)
			end
		end
	end

	return {
		canUpgrade = true,
		isMaxed = false,
		isRandomRoll = true,
		cost = cost,
		organ = organ,
		currentValue = currentVal,
		candidates = candidates,
		nextRarity = nil,
		beforeStats = beforeStats,
		afterStats = nil,
	}
end

function GeneticsSystem.GetUpgradeCost(geneSlot: GeneSlot, currentValue: any): number?
	if isNumericSlot(geneSlot) then
		local level = clampLevel(currentValue)
		return NUMERIC_UPGRADE_COSTS[level]
	elseif geneSlot == "Element" then
		return ELEMENT_ROLL_COST
	elseif geneSlot == "TraitSpecial" then
		return TRAIT_ROLL_COST
	end
	return nil
end

function GeneticsSystem.UpgradeOrRollGene(seedInstance: SeedInstance, geneSlot: GeneSlot): (boolean, any, string?)
	local dna = seedInstance.dna

	if isNumericSlot(geneSlot) then
		local current = clampLevel((dna :: any)[geneSlot])
		if current >= 5 then
			return false, current, "Niveau maximum atteint (5/5)"
		end
		local nextLevel = current + 1
		(dna :: any)[geneSlot] = nextLevel
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, nextLevel, nil
	elseif geneSlot == "Element" then
		local candidates: { ElementType } = {}
		for _, elem in ipairs(GeneticsSystem.ACTIVE_ELEMENTS) do
			if elem ~= dna.Element then
				table.insert(candidates, elem)
			end
		end
		local rolled = candidates[math.random(1, #candidates)]
		dna.Element = rolled
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, rolled, nil
	elseif geneSlot == "TraitSpecial" then
		local candidates: { TraitSpecialType } = {}
		for _, trait in ipairs(GeneticsSystem.ACTIVE_TRAITS) do
			if trait ~= dna.TraitSpecial then
				table.insert(candidates, trait)
			end
		end
		local rolled = candidates[math.random(1, #candidates)]
		dna.TraitSpecial = rolled
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, rolled, nil
	end

	return false, nil, "Emplacement génétique invalide"
end

function GeneticsSystem.InjectGene(seedInstance: SeedInstance, geneSlot: GeneSlot, value: any): (boolean, string?)
	local dna = seedInstance.dna

	if isNumericSlot(geneSlot) then
		if typeof(value) ~= "number" then
			return false, "Valeur numérique attendue"
		end
		local level = clampLevel(value);
		(dna :: any)[geneSlot] = level
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, nil
	elseif geneSlot == "Element" then
		if not isValidElement(value) then
			return false, "Élément génétique inconnu"
		end
		dna.Element = value :: ElementType
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, nil
	elseif geneSlot == "TraitSpecial" then
		if not isValidTrait(value) then
			return false, "Trait spécial inconnu"
		end
		dna.TraitSpecial = value :: TraitSpecialType
		seedInstance.rarity = computeRarityFromDNA(dna, seedInstance.secondaryId ~= nil)
		return true, nil
	end

	return false, "Emplacement génétique invalide"
end

-- Retourne le coût d'une greffe d'organe sur place (BrainCash + Pièces d'Organes ⚙️)
function GeneticsSystem.GetOrganGraftCost(
	_organSlot: OrganSlot?,
	_targetSpecies: string?,
	isFromInventory: boolean?
): { cash: number, organParts: number }
	local econ: any = if type(GameConfig.ECONOMY) == "table" then GameConfig.ECONOMY else {}
	if isFromInventory == true then
		return {
			cash = tonumber(econ.ORGAN_GRAFT_INVENTORY_COST) or ORGAN_GRAFT_INVENTORY_COST,
			organParts = 0,
		}
	end
	return {
		cash = tonumber(econ.ORGAN_GRAFT_COST) or ORGAN_GRAFT_COST,
		organParts = tonumber(econ.ORGAN_GRAFT_PARTS_COST) or ORGAN_GRAFT_PARTS_COST,
	}
end

-- Greffe un organe précis directement sur place sur une graine existante (sans recréer de graine)
function GeneticsSystem.GraftOrganInPlace(
	seedInstance: SeedInstance,
	organSlot: OrganSlot,
	sourceSpecies: string
): (boolean, string?)
	if type(seedInstance) ~= "table" or type(seedInstance.dna) ~= "table" then
		return false, "Graine invalide"
	end

	local validSlot = false
	for _, key in ipairs(GeneticsSystem.ORGAN_KEYS) do
		if key == organSlot then
			validSlot = true
			break
		end
	end
	if not validSlot then
		return false, "Emplacement d'organe inconnu"
	end

	if not GeneticsSystem.IsValidOrganSpecies(sourceSpecies) then
		return false, "Espèce source d'organe inconnue"
	end

	seedInstance.organs = GeneticsSystem.NormalizeOrgans(seedInstance.primaryId, seedInstance.organs)
	local currentSource = (seedInstance.organs :: any)[organSlot]
	if currentSource == sourceSpecies then
		return false, "Cet organe provient déjà de cette espèce"
	end

	local organsMap: any = seedInstance.organs
	organsMap[organSlot] = sourceSpecies

	-- Met à jour l'identité hybride selon l'espèce étrangère majoritaire parmi les 6 organes
	-- (départage selon ORGAN_UI_ORDER ; efface secondaryId si aucun organe étranger)
	seedInstance.secondaryId = computeMajorityForeignSpecies(seedInstance.primaryId, organsMap)

	local matchedRecipe = GeneticsSystem.FindSpecialRecipe(seedInstance.primaryId, seedInstance.secondaryId)
	seedInstance.recipeId = if matchedRecipe then matchedRecipe.id else nil
	if
		matchedRecipe
		and matchedRecipe.bonuses
		and matchedRecipe.bonuses.forcedElement
		and isValidElement(matchedRecipe.bonuses.forcedElement)
	then
		seedInstance.dna.Element = matchedRecipe.bonuses.forcedElement
	end
	seedInstance.rarity = computeRarityFromDNA(seedInstance.dna, seedInstance.secondaryId ~= nil)

	return true, nil
end

-- Prévisualise une greffe d'organe (Avant -> Après) sur une copie clonée sans muter l'original
function GeneticsSystem.PreviewOrganGraft(
	seedOrPlantId: SeedInstance | string,
	organSlot: OrganSlot,
	sourceSpecies: string,
	fromInventory: boolean?
): OrganGraftPreview
	local clonedSeed: SeedInstance
	local beforeRarityOverride: string? = nil

	if typeof(seedOrPlantId) == "table" then
		local raw: any = seedOrPlantId
		local primaryId = tostring(raw.primaryId or raw.basePlantId or raw.plantId or "PistoSigma")
		local rawDna: PartialDNA? = if type(raw.dna) == "table"
			then raw.dna
			elseif type(raw.genes) == "table" then raw.genes
			else nil
		local rawSecondary: string? = if type(raw.secondaryId) == "string" and raw.secondaryId ~= ""
			then raw.secondaryId
			else nil
		local rawCategory: string? = if type(raw.category) == "string" and raw.category ~= "" then raw.category else nil
		local rawOrgans: { [string]: any }? = if type(raw.organs) == "table" then raw.organs else nil
		local rawCustomName: string? = if type(raw.customName) == "string" and raw.customName ~= ""
			then raw.customName
			else nil

		clonedSeed =
			GeneticsSystem.CreateSeedInstance(primaryId, rawDna, rawSecondary, raw.uid, rawCategory, rawOrgans, {
				customName = rawCustomName,
				isFavorite = raw.isFavorite == true,
				recipeId = if type(raw.recipeId) == "string" then raw.recipeId else nil,
			})
		if type(raw.rarity) == "string" and raw.rarity ~= "" then
			beforeRarityOverride = raw.rarity
			clonedSeed.rarity = raw.rarity
		end
	else
		local plantId = if type(seedOrPlantId) == "string" and seedOrPlantId ~= "" then seedOrPlantId else "PistoSigma"
		clonedSeed = GeneticsSystem.CreateSeedInstance(plantId)
	end

	local beforeOrgans = table.clone(clonedSeed.organs) :: OrganMap
	local beforeStats = GeneticsSystem.ComputeStats(
		clonedSeed.primaryId,
		clonedSeed.secondaryId,
		clonedSeed.dna,
		beforeRarityOverride or clonedSeed.rarity,
		clonedSeed.customName,
		beforeOrgans
	)
	local currentSpecies = tostring((beforeOrgans :: any)[organSlot] or clonedSeed.primaryId)
	local costInfo = GeneticsSystem.GetOrganGraftCost(organSlot, sourceSpecies, fromInventory)

	local ok, err = GeneticsSystem.GraftOrganInPlace(clonedSeed, organSlot, sourceSpecies)
	local afterOrgans = table.clone(clonedSeed.organs) :: OrganMap
	local afterStats = if ok
		then GeneticsSystem.ComputeStats(
			clonedSeed.primaryId,
			clonedSeed.secondaryId,
			clonedSeed.dna,
			clonedSeed.rarity,
			clonedSeed.customName,
			afterOrgans
		)
		else beforeStats

	local unlockedRecipeName: string? = nil
	local unlockedRecipeIcon: string? = nil
	if ok and afterStats.recipeId ~= nil and afterStats.recipeId ~= beforeStats.recipeId then
		unlockedRecipeName = afterStats.recipeName
		unlockedRecipeIcon = afterStats.recipeIcon
	end

	return {
		valid = ok,
		reason = err,
		organSlot = organSlot,
		currentSpecies = currentSpecies,
		targetSpecies = sourceSpecies,
		beforeOrgans = beforeOrgans,
		afterOrgans = afterOrgans,
		beforeStats = beforeStats,
		afterStats = afterStats,
		costInfo = costInfo,
		unlockedRecipeName = unlockedRecipeName,
		unlockedRecipeIcon = unlockedRecipeIcon,
	}
end

-- Hybride Parent B directement DANS la graine custom A existante (conserve UID, nom custom et favori)
function GeneticsSystem.HybridizeIntoExisting(seedA: SeedInstance, seedB: SeedInstance): SeedInstance
	local merged = GeneticsSystem.Hybridize(seedA, seedB, seedA.uid)
	merged.customName = seedA.customName
	merged.isFavorite = seedA.isFavorite == true
	return merged
end

function GeneticsSystem.Hybridize(seedA: SeedInstance, seedB: SeedInstance, uid: string?): SeedInstance
	local dnaA = seedA.dna
	local dnaB = seedB.dna

	local function mergeNumeric(a: number, b: number): number
		local highest = math.max(clampLevel(a), clampLevel(b))
		if highest < 5 and math.random() < 0.25 then
			highest += 1
		end
		return math.clamp(highest, 1, 5)
	end

	-- Sélection de l'élément : priorité aux éléments actifs
	local mergedElement: ElementType = "Neutre"
	if dnaA.Element ~= "Neutre" and dnaB.Element ~= "Neutre" then
		mergedElement = if math.random() < 0.5 then dnaA.Element else dnaB.Element
	elseif dnaA.Element ~= "Neutre" then
		mergedElement = dnaA.Element
	elseif dnaB.Element ~= "Neutre" then
		mergedElement = dnaB.Element
	end

	-- Sélection du trait spécial : priorité aux traits actifs, avec petite chance de mutation
	local mergedTrait: TraitSpecialType = "Aucun"
	if dnaA.TraitSpecial ~= "Aucun" and dnaB.TraitSpecial ~= "Aucun" then
		mergedTrait = if math.random() < 0.5 then dnaA.TraitSpecial else dnaB.TraitSpecial
	elseif dnaA.TraitSpecial ~= "Aucun" then
		mergedTrait = dnaA.TraitSpecial
	elseif dnaB.TraitSpecial ~= "Aucun" then
		mergedTrait = dnaB.TraitSpecial
	elseif math.random() < 0.2 then
		mergedTrait = GeneticsSystem.ACTIVE_TRAITS[math.random(1, #GeneticsSystem.ACTIVE_TRAITS)]
	end

	local secondaryId: string? = nil
	if seedB.primaryId ~= seedA.primaryId then
		secondaryId = seedB.primaryId
	elseif seedB.secondaryId and seedB.secondaryId ~= seedA.primaryId then
		secondaryId = seedB.secondaryId
	elseif seedA.secondaryId and seedA.secondaryId ~= seedA.primaryId then
		secondaryId = seedA.secondaryId
	end

	local specialRecipe = GeneticsSystem.FindSpecialRecipe(seedA.primaryId, secondaryId)
	if
		specialRecipe
		and specialRecipe.bonuses.forcedElement
		and isValidElement(specialRecipe.bonuses.forcedElement)
	then
		mergedElement = specialRecipe.bonuses.forcedElement
	end

	local mergedDNA: PartialDNA = {
		Degats = mergeNumeric(dnaA.Degats, dnaB.Degats),
		Cadence = mergeNumeric(dnaA.Cadence, dnaB.Cadence),
		Vitalite = mergeNumeric(dnaA.Vitalite, dnaB.Vitalite),
		Rendement = mergeNumeric(dnaA.Rendement, dnaB.Rendement),
		Element = mergedElement,
		TraitSpecial = mergedTrait,
	}

	local mergedCategory = if seedA.category == seedB.category
		then seedA.category
		elseif math.random() < 0.5 then seedA.category
		else seedB.category

	local organsA = GeneticsSystem.NormalizeOrgans(seedA.primaryId, seedA.organs)
	local organsB = GeneticsSystem.NormalizeOrgans(seedB.primaryId, seedB.organs)
	local hasDifferentOrgans = seedA.primaryId ~= seedB.primaryId
	if not hasDifferentOrgans then
		for _, organKey in ipairs(GeneticsSystem.ORGAN_KEYS) do
			if (organsA :: any)[organKey] ~= (organsB :: any)[organKey] then
				hasDifferentOrgans = true
				break
			end
		end
	end
	local mergedOrgans: OrganMap
	if hasDifferentOrgans then
		local shuffled = table.clone(GeneticsSystem.ORGAN_KEYS)
		for i = #shuffled, 2, -1 do
			local j = math.random(1, i)
			shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
		end
		local map: { [string]: string } = {}
		for idx, organKey in ipairs(shuffled) do
			if idx <= 2 then
				map[organKey] = (organsA :: any)[organKey]
			elseif idx <= 4 then
				map[organKey] = (organsB :: any)[organKey]
			else
				map[organKey] = if math.random() < 0.5 then (organsA :: any)[organKey] else (organsB :: any)[organKey]
			end
		end
		mergedOrgans = GeneticsSystem.NormalizeOrgans(seedA.primaryId, map)
	else
		mergedOrgans = organsA
	end

	return GeneticsSystem.CreateSeedInstance(
		seedA.primaryId,
		mergedDNA,
		secondaryId,
		uid,
		mergedCategory,
		mergedOrgans,
		{
			recipeId = if specialRecipe then specialRecipe.id else nil,
		}
	)
end

function GeneticsSystem.GetGeneLabel(geneSlot: GeneSlot, value: any): string
	local slotLabel = SLOT_LABELS[geneSlot] or tostring(geneSlot)

	if geneSlot == "Degats" then
		local lvl = clampLevel(value)
		local pct = math.round((DEGATS_MULT[lvl] - 1) * 100)
		return string.format("%s Nv.%d (+%d%%)", slotLabel, lvl, pct)
	elseif geneSlot == "Cadence" then
		local lvl = clampLevel(value)
		local pct = math.round((CADENCE_MULT[lvl] - 1) * 100)
		return string.format("%s Nv.%d (+%d%%)", slotLabel, lvl, pct)
	elseif geneSlot == "Vitalite" then
		local lvl = clampLevel(value)
		local pct = math.round((VITALITE_MULT[lvl] - 1) * 100)
		return string.format("%s Nv.%d (+%d%%)", slotLabel, lvl, pct)
	elseif geneSlot == "Rendement" then
		local lvl = clampLevel(value)
		local pct = math.round((RENDEMENT_MULT[lvl] - 1) * 100)
		return string.format("%s Nv.%d (+%d%%)", slotLabel, lvl, pct)
	elseif geneSlot == "Element" then
		local elemLabel = ELEMENT_LABELS[tostring(value)] or tostring(value)
		return string.format("%s : %s", slotLabel, elemLabel)
	elseif geneSlot == "TraitSpecial" then
		local traitLabel = TRAIT_LABELS[tostring(value)] or tostring(value)
		return string.format("%s : %s", slotLabel, traitLabel)
	end

	return string.format("%s : %s", slotLabel, tostring(value))
end

function GeneticsSystem.DescribeDNA(dna: DNA): string
	local parts = {
		GeneticsSystem.GetGeneLabel("Degats", dna.Degats),
		GeneticsSystem.GetGeneLabel("Cadence", dna.Cadence),
		GeneticsSystem.GetGeneLabel("Vitalite", dna.Vitalite),
		GeneticsSystem.GetGeneLabel("Rendement", dna.Rendement),
		GeneticsSystem.GetGeneLabel("Element", dna.Element),
		GeneticsSystem.GetGeneLabel("TraitSpecial", dna.TraitSpecial),
	}
	return table.concat(parts, " | ")
end

return GeneticsSystem
