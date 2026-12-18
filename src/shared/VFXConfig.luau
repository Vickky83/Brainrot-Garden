--!strict
--[[
	================================================================================
	VFXConfig.luau — Configuration Extensible & Styles VFX (Étape 32)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les distances de Distance Culling client (90 st) et filtrage
	    réseau serveur (95 st).
	  - Définit les préréglages de qualité ("Eleve" | "Leger").
	  - Associe chaque Élément, Espèce, Catégorie esthétique V1.0 et Socket de tir
	    à ses couleurs, matériaux (`MaterialVariant` + `BaseMaterial`) et flipbooks.
	  - Fournit des résolveurs avec repli automatique (`ResolveImpactStyle`,
	    `GetCategorySpec`) afin qu'une future 7e espèce ou 5e catégorie fonctionne
	    immédiatement sans modifier `VFXManager.luau`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local GameConfig: any = (require :: any)(SharedFolder:WaitForChild("GameConfig"))

export type VFXQuality = "Eleve" | "Leger"

export type QualityPreset = {
	burstScale: number,
	allowTrails: boolean,
	allowAmbientCategoryParticles: boolean,
	allowCameraShake: boolean,
	allowSprintJumpDust: boolean,
	maxEffectsPerSec: number,
}

export type ElementProfile = {
	primary: Color3,
	core: Color3,
	flipbook: string,
}

export type ImpactStyle = {
	primary: Color3,
	core: Color3,
	flipbook: string,
}

export type CategorySpec = {
	materialVariant: string,
	baseMaterial: Enum.Material,
	accentColor: Color3,
	flipbook: string,
	rate: number,
}

export type MuzzleSocketSpec = {
	flashSize: number,
	trailKey: string,
	trailLifetime: number,
}

local VFXConfig = {}

-- Distances officielles : coupure client 90 st, hystérésis haute / proximité serveur 95 st
VFXConfig.CULL_DISTANCE_STUDS = 90
VFXConfig.CULL_OFF_DISTANCE_STUDS = 95
VFXConfig.NETWORK_PROXIMITY_STUDS = 95

-- Qualité VFX par défaut (paramétrable plus tard dans SettingsUI à l'Étape 34)
VFXConfig.DEFAULT_QUALITY = "Eleve" :: VFXQuality

VFXConfig.QUALITY_PRESETS = {
	Eleve = {
		burstScale = 1.0,
		allowTrails = true,
		allowAmbientCategoryParticles = true,
		allowCameraShake = true,
		allowSprintJumpDust = true,
		maxEffectsPerSec = 90,
	},
	Leger = {
		burstScale = 0.5,
		allowTrails = true,
		allowAmbientCategoryParticles = false,
		allowCameraShake = false,
		allowSprintJumpDust = false,
		maxEffectsPerSec = 42,
	},
} :: { [VFXQuality]: QualityPreset }

-- Plafonds clients coordonnés avec JuiceConfig ("Eleve" vs "Leger") pour mobile 800×360
VFXConfig.MAX_CONCURRENT_VFX = {
	Eleve = 120,
	Leger = 60,
} :: { [VFXQuality]: number }

VFXConfig.MAX_ACTIVE_BILLBOARDS = {
	Eleve = 28,
	Leger = 14,
} :: { [VFXQuality]: number }

-- Teintes vives d'impact pour le flash court sur SurfaceAppearance.Color (0 Highlight)
VFXConfig.IMPACT_TINT_COLORS = {
	Normal = Color3.fromRGB(255, 105, 90),
	Crit = Color3.fromRGB(255, 215, 85),
	Shield = Color3.fromRGB(95, 225, 255),
} :: { [string]: Color3 }

-- Couleurs de bordure de vignette brève pour les alertes Boss
VFXConfig.BOSS_VIGNETTE_COLORS = {
	Shockwave = Color3.fromRGB(165, 75, 255),
	Arrival = Color3.fromRGB(255, 215, 85),
} :: { [string]: Color3 }

-- Couleurs élémentaires officielles (aucune référence à un champ inexistant de GameConfig)
VFXConfig.ELEMENT_COLORS = {
	Feu = Color3.fromRGB(255, 105, 40),
	Gel = Color3.fromRGB(115, 225, 255),
	Acide = Color3.fromRGB(165, 255, 55),
	Brainrot = Color3.fromRGB(210, 75, 255),
	Neutre = Color3.fromRGB(90, 255, 80),
} :: { [string]: Color3 }

VFXConfig.ELEMENT_PROFILES = {
	Feu = {
		primary = Color3.fromRGB(255, 105, 40),
		core = Color3.fromRGB(255, 240, 168),
		flipbook = "CartoonFireBlast",
	},
	Gel = {
		primary = Color3.fromRGB(115, 225, 255),
		core = Color3.fromRGB(255, 255, 255),
		flipbook = "IceShatter",
	},
	Acide = {
		primary = Color3.fromRGB(165, 255, 55),
		core = Color3.fromRGB(245, 255, 170),
		flipbook = "AcidSplash",
	},
	Brainrot = {
		primary = Color3.fromRGB(210, 75, 255),
		core = Color3.fromRGB(39, 215, 255),
		flipbook = "GlitchPixel",
	},
	Neutre = {
		primary = Color3.fromRGB(90, 255, 80),
		core = Color3.fromRGB(255, 255, 255),
		flipbook = "CartoonImpact",
	},
} :: { [string]: ElementProfile }

-- Couleurs signatures des espèces de plantes (extensible automatiquement via GameConfig.PLANTS)
VFXConfig.SPECIES_COLORS = {
	TournesolSkibidi = Color3.fromRGB(255, 215, 65),
	PistoSigma = Color3.fromRGB(90, 255, 80),
	NoixGigaChad = Color3.fromRGB(175, 130, 85),
	MentheChill = Color3.fromRGB(106, 230, 255),
	AloeDocteur = Color3.fromRGB(95, 227, 161),
	PimentTurbo = Color3.fromRGB(255, 62, 46),
	TrefleStonks = Color3.fromRGB(32, 201, 106),
	BambouSniper = Color3.fromRGB(68, 232, 255),
	CactusTungTung = Color3.fromRGB(255, 215, 60),
	ChampiAcide = Color3.fromRGB(165, 255, 55),
	BombaBrainrot = Color3.fromRGB(255, 105, 40),
	OignonPleureur = Color3.fromRGB(228, 174, 245),
	DioneeCroqueuse = Color3.fromRGB(235, 68, 128),
	CitrouilleBunker = Color3.fromRGB(246, 134, 42),
	OrchideeAimant = Color3.fromRGB(238, 72, 178),
	MaisPopcorn = Color3.fromRGB(255, 206, 52),
	AnanasBass = Color3.fromRGB(255, 196, 38),
	LotusCristal = Color3.fromRGB(132, 232, 255),
	BananeGlissade = Color3.fromRGB(255, 224, 62),
	RafflesiaToxique = Color3.fromRGB(174, 255, 78),
	DragonfruitOmega = Color3.fromRGB(255, 68, 212),
} :: { [string]: Color3 }

-- Profils VFX dédiés (Pilote M1 + Lot 1 M2)
VFXConfig.SPECIES_VFX_PROFILES = {
	MentheChill = {
		primary = Color3.fromRGB(106, 230, 255),
		secondary = Color3.fromRGB(130, 245, 200),
		element = "Gel",
		muzzleSocket = "Muzzle_Core",
		flipbook = "IceShatter",
	},
	AloeDocteur = {
		primary = Color3.fromRGB(95, 227, 161),
		secondary = Color3.fromRGB(246, 250, 252),
		element = "Neutre",
		muzzleSocket = "Muzzle_Core",
		flipbook = "SparkleBubble",
	},
	PimentTurbo = {
		primary = Color3.fromRGB(255, 62, 46),
		secondary = Color3.fromRGB(255, 212, 40),
		element = "Feu",
		muzzleSocket = "Muzzle_Core",
		flipbook = "CartoonFireBlast",
	},
	TrefleStonks = {
		primary = Color3.fromRGB(32, 201, 106),
		secondary = Color3.fromRGB(255, 212, 56),
		element = "Neutre",
		muzzleSocket = "Orb_Top",
		flipbook = "SparkleBubble",
	},
	BambouSniper = {
		primary = Color3.fromRGB(68, 232, 255),
		secondary = Color3.fromRGB(72, 184, 92),
		element = "Neutre",
		muzzleSocket = "Muzzle_R",
		flipbook = "CartoonImpact",
	},
	OignonPleureur = {
		primary = Color3.fromRGB(228, 174, 245),
		secondary = Color3.fromRGB(145, 225, 255),
		element = "Neutre",
		muzzleSocket = "Muzzle_Core",
		flipbook = "ShockRing",
	},
	DioneeCroqueuse = {
		primary = Color3.fromRGB(235, 68, 128),
		secondary = Color3.fromRGB(165, 255, 55),
		element = "Neutre",
		muzzleSocket = "Muzzle_Core",
		flipbook = "CartoonImpact",
	},
	CitrouilleBunker = {
		primary = Color3.fromRGB(246, 134, 42),
		secondary = Color3.fromRGB(255, 215, 85),
		element = "Neutre",
		muzzleSocket = "Muzzle_Core",
		flipbook = "SparkleBubble",
	},
	OrchideeAimant = {
		primary = Color3.fromRGB(238, 72, 178),
		secondary = Color3.fromRGB(120, 235, 255),
		element = "Neutre",
		muzzleSocket = "Orb_Top",
		flipbook = "SparkleBubble",
	},
	MaisPopcorn = {
		primary = Color3.fromRGB(255, 206, 52),
		secondary = Color3.fromRGB(255, 105, 40),
		element = "Feu",
		muzzleSocket = "Muzzle_Core",
		flipbook = "CartoonFireBlast",
	},
	AnanasBass = {
		primary = Color3.fromRGB(255, 196, 38),
		secondary = Color3.fromRGB(68, 232, 255),
		element = "Neutre",
		muzzleSocket = "Muzzle_Core",
		flipbook = "ShockRing",
	},
	LotusCristal = {
		primary = Color3.fromRGB(132, 232, 255),
		secondary = Color3.fromRGB(224, 248, 255),
		element = "Gel",
		muzzleSocket = "Muzzle_Core",
		flipbook = "IceShatter",
	},
	BananeGlissade = {
		primary = Color3.fromRGB(255, 224, 62),
		secondary = Color3.fromRGB(255, 248, 168),
		element = "Neutre",
		muzzleSocket = "Muzzle_Throw",
		flipbook = "SparkleBubble",
	},
	RafflesiaToxique = {
		primary = Color3.fromRGB(174, 255, 78),
		secondary = Color3.fromRGB(174, 68, 226),
		element = "Acide",
		muzzleSocket = "Muzzle_Core",
		flipbook = "AcidSplash",
	},
	DragonfruitOmega = {
		primary = Color3.fromRGB(255, 68, 212),
		secondary = Color3.fromRGB(68, 232, 255),
		element = "Brainrot",
		muzzleSocket = "Muzzle_L",
		flipbook = "GlitchPixel",
	},
}

-- Palettes VFX des zombies spéciaux & mauvaises herbes criardes (Pilote M1 + Lots 1–3)
VFXConfig.ZOMBIE_VFX = {
	ZombieInfirmier = {
		primary = Color3.fromRGB(75, 255, 154),
		secondary = Color3.fromRGB(210, 255, 235),
		socket = "Muzzle_Heal",
		flipbook = "SparkleBubble",
	},
	ZombieCatapulte = {
		primary = Color3.fromRGB(232, 54, 54),
		secondary = Color3.fromRGB(255, 211, 61),
		socket = "Muzzle_Lob",
		flipbook = "CartoonFireBlast",
	},
	ZombieParkour = {
		primary = Color3.fromRGB(255, 228, 46),
		secondary = Color3.fromRGB(46, 168, 255),
		socket = "RootPart",
		flipbook = "CartoonImpact",
	},
	ZombieChefMetal = {
		primary = Color3.fromRGB(184, 198, 214),
		secondary = Color3.fromRGB(255, 220, 120),
		socket = "RootPart",
		flipbook = "CartoonImpact",
	},
	ZombieBelier = {
		primary = Color3.fromRGB(115, 206, 255),
		secondary = Color3.fromRGB(255, 255, 255),
		socket = "RootPart",
		flipbook = "ShockRing",
	},
	ZombieBarilTox = {
		primary = Color3.fromRGB(154, 245, 58),
		secondary = Color3.fromRGB(115, 45, 185),
		socket = "RootPart",
		flipbook = "AcidSplash",
	},
	ZombieCryo = {
		primary = Color3.fromRGB(98, 224, 255),
		secondary = Color3.fromRGB(232, 250, 255),
		socket = "RootPart",
		flipbook = "IceShatter",
	},
	ZombieRoller = {
		primary = Color3.fromRGB(255, 118, 214),
		secondary = Color3.fromRGB(255, 232, 85),
		socket = "RootPart",
		flipbook = "CartoonImpact",
	},
	ZombieAspiCash = {
		primary = Color3.fromRGB(255, 216, 65),
		secondary = Color3.fromRGB(115, 220, 255),
		socket = "RootPart",
		flipbook = "SparkleBubble",
	},
	ZombieTambour = {
		primary = Color3.fromRGB(255, 136, 52),
		secondary = Color3.fromRGB(255, 216, 65),
		socket = "RootPart",
		flipbook = "ShockRing",
	},
	ZombieRuche = {
		primary = Color3.fromRGB(244, 198, 56),
		secondary = Color3.fromRGB(165, 255, 55),
		socket = "RootPart",
		flipbook = "SparkleBubble",
	},
	ZombieMiroir = {
		primary = Color3.fromRGB(164, 244, 255),
		secondary = Color3.fromRGB(255, 130, 235),
		socket = "RootPart",
		flipbook = "GlitchPixel",
	},
	ZombieFumee = {
		primary = Color3.fromRGB(142, 132, 178),
		secondary = Color3.fromRGB(205, 188, 235),
		socket = "RootPart",
		flipbook = "CartoonImpact",
	},
	ZombieGigogne = {
		primary = Color3.fromRGB(238, 88, 72),
		secondary = Color3.fromRGB(255, 212, 88),
		socket = "RootPart",
		flipbook = "SparkleBubble",
	},
	ZombieTitanChantier = {
		primary = Color3.fromRGB(255, 168, 36),
		secondary = Color3.fromRGB(255, 88, 42),
		socket = "RootPart",
		flipbook = "ShockRing",
	},
}

VFXConfig.WEED_VFX = {
	Paniquille = {
		primary = Color3.fromRGB(78, 209, 68),
		accent = Color3.fromRGB(255, 78, 158),
		flipbook = "SparkleBubble",
	},
	PitiePousse = {
		primary = Color3.fromRGB(109, 230, 156),
		accent = Color3.fromRGB(107, 224, 255),
		flipbook = "SparkleBubble",
	},
	RonflHerbe = {
		primary = Color3.fromRGB(116, 184, 110),
		accent = Color3.fromRGB(124, 114, 214),
		flipbook = "SparkleBubble",
	},
	RougiPousse = {
		primary = Color3.fromRGB(255, 134, 168),
		accent = Color3.fromRGB(107, 224, 255),
		flipbook = "SparkleBubble",
	},
	RigolHerbe = {
		primary = Color3.fromRGB(244, 232, 68),
		accent = Color3.fromRGB(132, 236, 86),
		flipbook = "SparkleBubble",
	},
	RonceRage = {
		primary = Color3.fromRGB(194, 62, 138),
		accent = Color3.fromRGB(165, 255, 55),
		flipbook = "CartoonImpact",
	},
	CramponPousse = {
		primary = Color3.fromRGB(238, 128, 48),
		accent = Color3.fromRGB(145, 92, 48),
		flipbook = "CartoonImpact",
	},
	ChocRacine = {
		primary = Color3.fromRGB(82, 224, 255),
		accent = Color3.fromRGB(255, 230, 68),
		flipbook = "GlitchPixel",
	},
	DivaFleur = {
		primary = Color3.fromRGB(255, 198, 68),
		accent = Color3.fromRGB(255, 78, 188),
		flipbook = "SparkleBubble",
	},
	TruffeRoi = {
		primary = Color3.fromRGB(192, 92, 255),
		accent = Color3.fromRGB(255, 216, 65),
		flipbook = "SparkleBubble",
	},
}

-- 4 Catégories esthétiques V1.0 et leur MaterialVariant PBR associé
VFXConfig.CATEGORIES = {
	BrainrotCore = {
		materialVariant = "BG_BrainrotCore",
		baseMaterial = Enum.Material.SmoothPlastic,
		accentColor = Color3.fromRGB(90, 255, 80),
		flipbook = "SparkleBubble",
		rate = 2.0,
	},
	FrutigerAero = {
		materialVariant = "BG_FrutigerAero",
		baseMaterial = Enum.Material.Plastic,
		accentColor = Color3.fromRGB(98, 232, 122),
		flipbook = "SparkleBubble",
		rate = 2.0,
	},
	Cyberpunk = {
		materialVariant = "BG_Cyberpunk",
		baseMaterial = Enum.Material.Metal,
		accentColor = Color3.fromRGB(0, 240, 255),
		flipbook = "GlitchPixel",
		rate = 2.2,
	},
	Cristal = {
		materialVariant = "BG_Cristal",
		baseMaterial = Enum.Material.Ice,
		accentColor = Color3.fromRGB(255, 255, 255),
		flipbook = "IceShatter",
		rate = 1.8,
	},
} :: { [string]: CategorySpec }

-- Correspondance sockets PlantAssembler & types de projectiles -> taille flash & traînée
VFXConfig.MUZZLE_SOCKETS = {
	-- Sockets exacts (PlantAssembler.SOCKET_NAMES)
	Muzzle_Core = {
		flashSize = 1.0,
		trailKey = "CleanStreak",
		trailLifetime = 0.17,
	},
	Muzzle_L = {
		flashSize = 0.9,
		trailKey = "CleanStreak",
		trailLifetime = 0.16,
	},
	Muzzle_R = {
		flashSize = 0.9,
		trailKey = "CleanStreak",
		trailLifetime = 0.16,
	},
	Muzzle_Throw = {
		flashSize = 1.15,
		trailKey = "EnergyRibbon",
		trailLifetime = 0.24,
	},
	Muzzle_Heal = {
		flashSize = 1.05,
		trailKey = "SparkleBubble",
		trailLifetime = 0.22,
	},
	Orb_Top = {
		flashSize = 1.1,
		trailKey = "AcidDrip",
		trailLifetime = 0.20,
	},
	Muzzle = {
		flashSize = 1.0,
		trailKey = "CleanStreak",
		trailLifetime = 0.17,
	},
	-- Kinds de projectiles CombatEngine
	Pea = {
		flashSize = 0.95,
		trailKey = "CleanStreak",
		trailLifetime = 0.16,
	},
	DeagleBullet = {
		flashSize = 0.85,
		trailKey = "CleanStreak",
		trailLifetime = 0.15,
	},
	AcidGlob = {
		flashSize = 1.05,
		trailKey = "AcidDrip",
		trailLifetime = 0.20,
	},
	Dynamite = {
		flashSize = 1.2,
		trailKey = "EnergyRibbon",
		trailLifetime = 0.24,
	},
	SunOrb = {
		flashSize = 1.1,
		trailKey = "AcidDrip",
		trailLifetime = 0.22,
	},
} :: { [string]: MuzzleSocketSpec }

-- Résout dynamiquement la palette + flipbook d'impact (compatible futures espèces & futurs éléments)
function VFXConfig.ResolveImpactStyle(element: string?, speciesId: string?, explicitColor: Color3?): ImpactStyle
	-- 1) Priorité à l'élément s'il est renseigné et non Neutre
	if type(element) == "string" and element ~= "" and element ~= "Neutre" then
		local elemProfile = VFXConfig.ELEMENT_PROFILES[element]
		if elemProfile then
			return {
				primary = elemProfile.primary,
				core = elemProfile.core,
				flipbook = elemProfile.flipbook,
			}
		end
		-- Futur élément non encore listé : dérive proprement de la couleur serveur
		local derivedPrimary = if typeof(explicitColor) == "Color3" then explicitColor else Color3.fromRGB(255, 215, 90)
		return {
			primary = derivedPrimary,
			core = Color3.new(1, 1, 1),
			flipbook = "CartoonImpact",
		}
	end

	-- 2) Sinon couleur naturelle de l'espèce (table locale ou GameConfig.PLANTS)
	local speciesColor: Color3? = nil
	if type(speciesId) == "string" and speciesId ~= "" then
		speciesColor = VFXConfig.SPECIES_COLORS[speciesId]
		if not speciesColor and type(GameConfig) == "table" and type(GameConfig.PLANTS) == "table" then
			local plantCfg = GameConfig.PLANTS[speciesId]
			if type(plantCfg) == "table" then
				if typeof(plantCfg.projectileColor) == "Color3" then
					speciesColor = plantCfg.projectileColor
				elseif typeof(plantCfg.accentColor) == "Color3" then
					speciesColor = plantCfg.accentColor
				end
			end
		end
	end

	local primary = speciesColor
		or (if typeof(explicitColor) == "Color3" then explicitColor else VFXConfig.ELEMENT_PROFILES.Neutre.primary)

	-- Cas particulier selon l'espèce si element n'était pas renseigné
	local flipbook = if speciesId == "ChampiAcide"
		then "AcidSplash"
		elseif speciesId == "BombaBrainrot" then "CartoonFireBlast"
		elseif speciesId == "MentheChill" then "IceShatter"
		else "CartoonImpact"

	return {
		primary = primary,
		core = if speciesId == "ChampiAcide"
			then Color3.fromRGB(245, 255, 170)
			elseif speciesId == "MentheChill" then Color3.fromRGB(130, 245, 200)
			else Color3.new(1, 1, 1),
		flipbook = flipbook,
	}
end

-- Résout la configuration visuelle d'une catégorie esthétique avec repli automatique
function VFXConfig.GetCategorySpec(category: string?): CategorySpec
	if type(category) == "string" and category ~= "" then
		local direct = VFXConfig.CATEGORIES[category]
		if direct then
			return direct
		end
		-- Repli automatique si une future catégorie (ex: Vaporwave, Kawaii) est ajoutée dans GameConfig
		if type(GameConfig) == "table" and type(GameConfig.CATEGORY_META) == "table" then
			local meta = GameConfig.CATEGORY_META[category]
			if type(meta) == "table" and typeof(meta.color) == "Color3" then
				local col = meta.color :: Color3
				return {
					materialVariant = "BG_BrainrotCore",
					baseMaterial = Enum.Material.SmoothPlastic,
					accentColor = col,
					flipbook = "SparkleBubble",
					rate = 2.0,
				}
			end
		end
	end
	return VFXConfig.CATEGORIES.BrainrotCore
end

return VFXConfig
