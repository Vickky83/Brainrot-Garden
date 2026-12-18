--!strict
--[[
	================================================================================
	PlantSocketProfiles.luau — Profils d'Espèces & Sockets Multi-Armes des Plantes
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les constantes d'organes (`ORGAN_ORDER`, `ORGAN_FOLDERS`,
	    `PRIORITY_ORGANS`, `SHARED_KIT_ORGANS`, `SOCKET_NAMES`) et la table
	    officielle `SPECIES_PROFILES` des 21 espèces de plantes.
	  - Remplace l'ancienne chaîne `if / elseif` de 110 lignes de
	    `EnsureMultiWeaponSockets` par une table de données déclarative
	    (`LIMB_SOCKET_OFFSETS`).
	  - Corrige la cohérence des sockets / profils de tir sur les 4 espèces :
	      * `MaisPopcorn`      : dual blasters rétro popcorn (`Muzzle_L`/`Muzzle_R`, `Limbs`)
	      * `OrchideeAimant`   : dual aimants fer-à-cheval + `Orb_Top` (`Muzzle_L`/`Muzzle_R`/`Orb_Top`)
	      * `RafflesiaToxique` : dual bio-canons fleurs toxiques (`Muzzle_L`/`Muzzle_R`, `Limbs`)
	      * `AnanasBass`       : caisson poitrine + double gantelets boombox (`Muzzle_Core`/`Muzzle_L`/`Muzzle_R`, `Limbs`)
	  - Expose `ResolveOrganMap`, `GetSpeciesProfile`, `EnsureMultiWeaponSockets`,
	    `ResolveFireProfile`, `FindAttachmentIn` et `EnsureAttachmentAtWorldPos`.
	================================================================================
]]

local PlantSocketProfiles = {}

PlantSocketProfiles.ORGAN_ORDER = { "Base", "Stem", "Core", "Limbs", "Head", "Hat" }

PlantSocketProfiles.ORGAN_FOLDERS = {
	Base = "Bases",
	Stem = "Stems",
	Core = "Cores",
	Head = "Heads",
	Limbs = "Limbs",
	Hat = "Hats",
}

-- Stratégie V1.0 pragmatique : modélisation unique prioritaire sur ces 3 organes clés
PlantSocketProfiles.PRIORITY_ORGANS = { "Head", "Hat", "Core" }
PlantSocketProfiles.SHARED_KIT_ORGANS = { "Base", "Stem", "Limbs" }

PlantSocketProfiles.SOCKET_NAMES = {
	BOTTOM = "Attach_Bottom",
	TOP = "Attach_Top",
	CORE = "Attach_Core",
	LIMBS = "Attach_Limbs",
	CENTER = "Attach_Center",
	LEFT = "Attach_Left",
	RIGHT = "Attach_Right",
	HAT = "Attach_Hat",
	MUZZLE = "Muzzle",
	MUZZLE_CORE = "Muzzle_Core",
	MUZZLE_L = "Muzzle_L",
	MUZZLE_R = "Muzzle_R",
	MUZZLE_THROW = "Muzzle_Throw",
	ORB_TOP = "Orb_Top",
}

local SOCKETS = PlantSocketProfiles.SOCKET_NAMES

export type SpeciesProfile = {
	style: string,
	sockets: { string },
	burstCount: number,
	burstDelay: number,
	arcDuration: number,
	projectileKind: string,
	isArmedLimbs: boolean,
	attachTarget: "Core" | "Limbs" | "Head",
	animArchetype: string,
	muzzleOffset: Vector3?,
}

export type FireProfile = {
	style: string,
	sockets: { string },
	burstCount: number,
	burstDelay: number,
	arcDuration: number,
	projectileKind: string,
	sourceSlot: string,
	sourceSpecies: string,
}

export type LimbSocketSpec = {
	name: string,
	offset: Vector3,
}

-- Profils extensibles de tir et d'animation des 21 espèces (Étape 27 + Expansion V1)
PlantSocketProfiles.SPECIES_PROFILES = {
	TournesolSkibidi = {
		style = "sun_orb",
		sockets = { SOCKETS.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0.42,
		projectileKind = "SunOrb",
		isArmedLimbs = false,
		attachTarget = "Head",
		animArchetype = "Farm",
	},
	PistoSigma = {
		style = "pea_straight",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Shooter",
		-- Bouche du canon recalibrée M3A (bout du museau à X = 1.40 st, Core.X = 0.30 st)
		muzzleOffset = Vector3.new(1.10, 0.08, 0),
	},
	NoixGigaChad = {
		style = "tank_melee",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Tank",
	},
	MentheChill = {
		style = "shooter_single",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Shooter",
		muzzleOffset = Vector3.new(0.75, 0.08, 0),
	},
	CactusTungTung = {
		style = "burst_dual",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 2,
		burstDelay = 0.12,
		arcDuration = 0,
		projectileKind = "DeagleBullet",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Rapid",
	},
	ChampiAcide = {
		style = "acid_dual_arc",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 2,
		burstDelay = 0.10,
		arcDuration = 0.24,
		projectileKind = "AcidGlob",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Shooter",
	},
	BombaBrainrot = {
		style = "lob_parabolic",
		sockets = { SOCKETS.MUZZLE_THROW },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0.45,
		projectileKind = "Dynamite",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Lobber",
	},
	-- Lot 1 (Expansion V1 - M2)
	AloeDocteur = {
		style = "support_heal",
		sockets = { SOCKETS.MUZZLE_CORE, SOCKETS.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Support",
	},
	PimentTurbo = {
		style = "shooter_single",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Aura",
		muzzleOffset = Vector3.new(0.75, 0.12, 0),
	},
	TrefleStonks = {
		style = "sun_orb",
		sockets = { SOCKETS.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0.40,
		projectileKind = "SunOrb",
		isArmedLimbs = false,
		attachTarget = "Head",
		animArchetype = "Aura",
	},
	BambouSniper = {
		style = "sniper_pierce",
		sockets = { SOCKETS.MUZZLE_R },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "DeagleBullet",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Shooter",
	},
	-- Lot 2 (Expansion V1 - M3)
	OignonPleureur = {
		style = "support_knockback",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Support",
	},
	DioneeCroqueuse = {
		style = "melee_bite",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Melee",
	},
	CitrouilleBunker = {
		style = "tank_bunker",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Tank",
	},
	OrchideeAimant = {
		-- Support : double aimants fer-à-cheval sur Limbs + Orb_Top (isArmedLimbs=false pour ne pas écraser un hybride tireur)
		style = "support_magnet",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R, SOCKETS.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "SunOrb",
		isArmedLimbs = false,
		attachTarget = "Limbs",
		animArchetype = "Support",
	},
	MaisPopcorn = {
		-- Corrigé : dual blasters rétro popcorn sur Limbs (aligné sur les attachments Muzzle_L / Muzzle_R)
		style = "popcorn_stun",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Shooter",
		muzzleOffset = Vector3.new(0.75, 0.14, 0),
	},
	-- Lot 3 (Expansion V1 - M3)
	AnanasBass = {
		-- Corrigé : caisson poitrine + double gantelets boombox cyan sur Limbs
		style = "sonic_wave",
		sockets = { SOCKETS.MUZZLE_CORE, SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Aura",
	},
	LotusCristal = {
		style = "gel_zone_shooter",
		sockets = { SOCKETS.MUZZLE_CORE, SOCKETS.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Support",
		muzzleOffset = Vector3.new(0.75, 0.10, 0),
	},
	BananeGlissade = {
		style = "support_slip",
		sockets = { SOCKETS.MUZZLE_THROW },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Limbs",
		animArchetype = "Support",
	},
	RafflesiaToxique = {
		-- Corrigé : dual bio-canons fleurs toxiques sur Limbs (aligné sur les attachments Muzzle_L / Muzzle_R)
		style = "toxic_breath",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "AcidGlob",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Shooter",
		muzzleOffset = Vector3.new(0.85, 0.15, 0),
	},
	DragonfruitOmega = {
		style = "burst_dual",
		sockets = { SOCKETS.MUZZLE_L, SOCKETS.MUZZLE_R },
		burstCount = 2,
		burstDelay = 0.14,
		arcDuration = 0,
		projectileKind = "DeagleBullet",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Rapid",
	},
} :: { [string]: SpeciesProfile }

-- Espèces dont l'organe Limbs possède des armes dédiées prioritaires sur le Core en hybride
PlantSocketProfiles.ARMED_LIMBS_SPECIES = {} :: { [string]: boolean }
for spId, prof in pairs(PlantSocketProfiles.SPECIES_PROFILES) do
	if prof.isArmedLimbs then
		PlantSocketProfiles.ARMED_LIMBS_SPECIES[spId] = true
	end
end

-- Table déclarative des offsets de sockets sur `Organ_Limbs` (remplace l'ancienne chaîne if/elseif)
PlantSocketProfiles.LIMB_SOCKET_OFFSETS = {
	-- Main gauche (+Y dans Blender => -Z en Roblox) tenant le fagot de dynamite levé (recalibré M3A)
	BombaBrainrot = {
		{ name = SOCKETS.MUZZLE_THROW, offset = Vector3.new(0.10, 1.05, -1.00) },
	},
	-- Dual Deagles au niveau des mains (recalibré M3A pour compenser le centre relevé par la batte)
	CactusTungTung = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.64, -1.25, -0.50) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.64, -1.25, 0.86) },
	},
	-- Fiole toxique gauche + pulvérisateur bio-acide droit (recalibré M3A)
	ChampiAcide = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.15, 0.24, -0.76) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.67, -0.10, 0.69) },
	},
	-- Bouche du fusil-sarbacane (recalibré M3A)
	BambouSniper = {
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.83, 0.04, 0.11) },
	},
	-- Mini-banane épluchée dans la main gauche (+Y Blender => -Z Roblox)
	BananeGlissade = {
		{ name = SOCKETS.MUZZLE_THROW, offset = Vector3.new(0.30, 0.14, -0.88) },
	},
	-- Dual blasters rétro popcorn (gauche -Z / droite +Z)
	MaisPopcorn = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.56, -0.08, -0.84) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.56, -0.08, 0.84) },
	},
	-- Dual aimants fer-à-cheval métalliques
	OrchideeAimant = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.44, -0.06, -0.88) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.44, -0.06, 0.88) },
	},
	-- Dual bio-canons fleurs toxiques
	RafflesiaToxique = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.42, -0.08, -0.90) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.42, -0.08, 0.90) },
	},
	-- Double lanceur draconique
	DragonfruitOmega = {
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(1.30, 0.25, -0.72) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(1.30, 0.25, 0.72) },
	},
	-- Caisson poitrine + double gantelets boombox cyan
	AnanasBass = {
		{ name = SOCKETS.MUZZLE_CORE, offset = Vector3.new(0.46, 0, 0) },
		{ name = SOCKETS.MUZZLE_L, offset = Vector3.new(0.44, -0.12, -0.94) },
		{ name = SOCKETS.MUZZLE_R, offset = Vector3.new(0.44, -0.12, 0.94) },
	},
} :: { [string]: { LimbSocketSpec } }

function PlantSocketProfiles.GetSpeciesProfile(speciesId: string): SpeciesProfile?
	return PlantSocketProfiles.SPECIES_PROFILES[speciesId]
end

-- Normalise la table des 6 organes avec repli automatique vers `plantId`
function PlantSocketProfiles.ResolveOrganMap(plantId: string, rawOrgans: { [string]: string }?): { [string]: string }
	local resolved: { [string]: string } = {}
	local fallback = if type(plantId) == "string" and plantId ~= "" then plantId else "PistoSigma"

	for _, organKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
		local candidate = if type(rawOrgans) == "table" then rawOrgans[organKey] else nil
		if type(candidate) == "string" and candidate ~= "" then
			resolved[organKey] = candidate
		else
			resolved[organKey] = fallback
		end
	end

	return resolved
end

-- Cherche le premier Attachment correspondant parmi une liste de noms candidats
function PlantSocketProfiles.FindAttachmentIn(root: Instance?, names: { string }): Attachment?
	if not root then
		return nil
	end
	for _, attName in ipairs(names) do
		local found = root:FindFirstChild(attName, true)
		if found and found:IsA("Attachment") then
			return found
		end
	end
	return nil
end

-- Crée ou repositionne un Attachment sur `parentPart` à la position monde demandée
function PlantSocketProfiles.EnsureAttachmentAtWorldPos(
	parentPart: BasePart,
	attName: string,
	worldPos: Vector3
): Attachment
	local existing = parentPart:FindFirstChild(attName)
	if existing and existing:IsA("Attachment") then
		existing.WorldPosition = worldPos
		return existing
	end
	local att = Instance.new("Attachment")
	att.Name = attName
	att.Parent = parentPart
	att.WorldPosition = worldPos
	return att
end

-- Ajoute les sockets de tir multi-armes sur les organes concernés pour qu'ils suivent les animations Motor6D
function PlantSocketProfiles.EnsureMultiWeaponSockets(model: Model, plantId: string, rawOrgans: { [string]: string }?)
	local organMap = PlantSocketProfiles.ResolveOrganMap(plantId, rawOrgans)
	local rootPivot = model:GetPivot()

	-- 1) Socket principal du Core (`Muzzle_Core`)
	local coreGroup = model:FindFirstChild("Organ_Core")
	local corePart: BasePart? = nil
	if coreGroup and coreGroup:IsA("Model") then
		corePart = coreGroup.PrimaryPart or coreGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if corePart then
		local coreSpecies = organMap.Core or plantId
		local existingCoreAtt = corePart:FindFirstChild(SOCKETS.MUZZLE_CORE)
		local preserveCore = coreGroup ~= nil and coreGroup:GetAttribute("PreserveAuthoredSockets") == true
		local hasAuthoredSocket = existingCoreAtt ~= nil
			and existingCoreAtt:IsA("Attachment")
			and existingCoreAtt.Position.Magnitude > 0.05
			and (coreSpecies == "MentheChill" or preserveCore)
		if not hasAuthoredSocket then
			local prof = PlantSocketProfiles.SPECIES_PROFILES[coreSpecies]
			local relOff = if prof and prof.muzzleOffset
				then prof.muzzleOffset
				elseif coreSpecies == "PistoSigma" then Vector3.new(0.85, 0.15, 0)
				else Vector3.new(1.05, 0.05, 0)
			local targetWorld = rootPivot:PointToWorldSpace(rootPivot:PointToObjectSpace(corePart.Position) + relOff)
			PlantSocketProfiles.EnsureAttachmentAtWorldPos(corePart, SOCKETS.MUZZLE_CORE, targetWorld)
		end
	end

	-- 2) Sockets dédiés sur Limbs (table déclarative `LIMB_SOCKET_OFFSETS`)
	local limbsGroup = model:FindFirstChild("Organ_Limbs")
	local limbsPart: BasePart? = nil
	if limbsGroup and limbsGroup:IsA("Model") then
		limbsPart = limbsGroup.PrimaryPart or limbsGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if limbsPart then
		local preserveLimbs = limbsGroup ~= nil and limbsGroup:GetAttribute("PreserveAuthoredSockets") == true
		local existingMuzzleL = limbsPart:FindFirstChild(SOCKETS.MUZZLE_L)
		local existingMuzzleR = limbsPart:FindFirstChild(SOCKETS.MUZZLE_R)
		local existingMuzzleThrow = limbsPart:FindFirstChild(SOCKETS.MUZZLE_THROW)
		local hasAuthoredLimbs = preserveLimbs
			and (
				(existingMuzzleL ~= nil and existingMuzzleL:IsA("Attachment"))
				or (existingMuzzleR ~= nil and existingMuzzleR:IsA("Attachment"))
				or (existingMuzzleThrow ~= nil and existingMuzzleThrow:IsA("Attachment"))
			)
		if not hasAuthoredLimbs then
			local limbsSpecies = organMap.Limbs or plantId
			local specs = PlantSocketProfiles.LIMB_SOCKET_OFFSETS[limbsSpecies]
			if specs then
				local lp = rootPivot:PointToObjectSpace(limbsPart.Position)
				for _, spec in ipairs(specs) do
					-- Évite de créer un doublon `Muzzle_Core` sur Limbs si `Organ_Core` possède déjà `Muzzle_Core`
					if spec.name ~= SOCKETS.MUZZLE_CORE or corePart == nil then
						PlantSocketProfiles.EnsureAttachmentAtWorldPos(
							limbsPart,
							spec.name,
							rootPivot:PointToWorldSpace(lp + spec.offset)
						)
					end
				end
			end
		end
	end

	-- 3) Socket supérieur de la tête (`Orb_Top`)
	local headGroup = model:FindFirstChild("Organ_Head")
	local headPart: BasePart? = nil
	if headGroup and headGroup:IsA("Model") then
		headPart = headGroup.PrimaryPart or headGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if headPart then
		local preserveHead = headGroup ~= nil and headGroup:GetAttribute("PreserveAuthoredSockets") == true
		local existingOrb = headPart:FindFirstChild(SOCKETS.ORB_TOP)
		if not (preserveHead and existingOrb ~= nil and existingOrb:IsA("Attachment")) then
			local hp = rootPivot:PointToObjectSpace(headPart.Position)
			PlantSocketProfiles.EnsureAttachmentAtWorldPos(
				headPart,
				SOCKETS.ORB_TOP,
				rootPivot:PointToWorldSpace(Vector3.new(hp.X + 0.20, hp.Y + 1.45, hp.Z))
			)
		end
	end
end

-- Résout le profil de tir et la priorité hybride officielle : Limbs armés > Core (visage)
function PlantSocketProfiles.ResolveFireProfile(
	model: Model?,
	plantId: string,
	rawOrgans: { [string]: string }?
): FireProfile
	local resolvedOrgans = PlantSocketProfiles.ResolveOrganMap(plantId, rawOrgans)
	if model then
		for _, slotKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
			local attrVal = model:GetAttribute("Organ_" .. slotKey)
			if type(attrVal) == "string" and attrVal ~= "" then
				resolvedOrgans[slotKey] = attrVal
			end
		end
	end

	local limbsSp = resolvedOrgans.Limbs or plantId
	local coreSp = resolvedOrgans.Core or plantId

	local limbsProfile = PlantSocketProfiles.SPECIES_PROFILES[limbsSp]
	if limbsProfile and limbsProfile.isArmedLimbs then
		return {
			style = limbsProfile.style,
			sockets = table.clone(limbsProfile.sockets),
			burstCount = limbsProfile.burstCount,
			burstDelay = limbsProfile.burstDelay,
			arcDuration = limbsProfile.arcDuration,
			projectileKind = limbsProfile.projectileKind,
			sourceSlot = "Limbs",
			sourceSpecies = limbsSp,
		}
	end

	local coreProfile = PlantSocketProfiles.SPECIES_PROFILES[coreSp]
	if coreProfile then
		return {
			style = coreProfile.style,
			sockets = table.clone(coreProfile.sockets),
			burstCount = coreProfile.burstCount,
			burstDelay = coreProfile.burstDelay,
			arcDuration = coreProfile.arcDuration,
			projectileKind = coreProfile.projectileKind,
			sourceSlot = "Core",
			sourceSpecies = coreSp,
		}
	end

	return {
		style = "shooter_single",
		sockets = { SOCKETS.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		sourceSlot = "Core",
		sourceSpecies = coreSp,
	}
end

return PlantSocketProfiles
