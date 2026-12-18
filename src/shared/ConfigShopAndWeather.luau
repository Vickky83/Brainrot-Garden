--!strict
--[[
	================================================================================
	ConfigShopAndWeather.luau — Boutique Tournante, Outils, Météos & Cosmétiques
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les outils de jardinage (`GARDEN_TOOLS`), les catégories
	    esthétiques V1.0 (`CATEGORY_META`), la double météo locale/globale
	    (`LOCAL_WEATHERS`, `GLOBAL_WEATHERS`), les cosmétiques (`COSMETIC_SLOTS`)
	    et le générateur d'offres tournantes (`GenerateRotatingShopOffers`).
	================================================================================
]]

local ConfigPlants = require(script.Parent:WaitForChild("ConfigPlants"))

local ConfigShopAndWeather = {}

ConfigShopAndWeather.GARDEN_TOOLS = {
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

ConfigShopAndWeather.AESTHETIC_CATEGORIES_V1 = {
	"BrainrotCore",
	"FrutigerAero",
	"Cyberpunk",
	"Cristal",
}

ConfigShopAndWeather.CATEGORY_META = {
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

ConfigShopAndWeather.SHOP_RESTOCK_INTERVAL = 180

-- ============================================================================
-- Double Météo : Météo Locale de Parcelle + Météo Globale Serveur (Étape 19)
-- ============================================================================

ConfigShopAndWeather.GLOBAL_WEATHER_INTERVAL = 240
ConfigShopAndWeather.GLOBAL_WEATHER_DURATION = 120

ConfigShopAndWeather.LOCAL_WEATHERS = {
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

ConfigShopAndWeather.GLOBAL_WEATHERS = {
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

ConfigShopAndWeather.SHOP_RARITY_COLORS = {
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

function ConfigShopAndWeather.GenerateRotatingShopOffers(cycleId: number, featuredCategory: string?): { any }
	local cycle = math.max(1, math.floor(cycleId))
	local cats = ConfigShopAndWeather.AESTHETIC_CATEGORIES_V1
	local validFeatured = if type(featuredCategory) == "string"
			and ConfigShopAndWeather.CATEGORY_META
			and ConfigShopAndWeather.CATEGORY_META[featuredCategory] ~= nil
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
	local elemCfg = ConfigPlants.PLANTS[elemSpecies]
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
	local eliteCfg = ConfigPlants.PLANTS[eliteSpecies]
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
	local mythicCfg = ConfigPlants.PLANTS[mythicSpecies]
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

ConfigShopAndWeather.COSMETIC_SLOTS = {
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

return ConfigShopAndWeather
