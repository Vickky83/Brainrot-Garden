--!strict
--[[
	================================================================================
	PlantAssembler.luau — Assembleur Modulaire 6 Organes Blender 5.3 → Studio (Étape 21)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle, les sockets standardisés et son repli automatique.

	Rôle du module :
	  - Assembler dynamiquement une plante à partir des 6 dossiers d'organes dans
	    `ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Heads,Limbs,Hats}`.
	  - Respecter la correspondance officielle `1 Gène = 1 Organe` (modèles v4, Étape 25) :
	      Base  -> Rendement    | Stem -> Vitalite | Core -> Degats
	      Limbs -> Cadence      | Head -> Element  | Hat  -> TraitSpecial
	  - Aligner chaque organe par ses `Attachment` (`Attach_Bottom`, `Attach_Top`,
	    `Attach_Core`, `Attach_Limbs`, `Attach_Center`, `Attach_Hat`, `Muzzle`)
	    avec repli automatique si un socket ou une espèce manque.
	  - Préserver la compatibilité ascendante avec les anciennes graines (sans
	    champ `organs`) et garantir que le bas de la plante repose à `Y = 0` par
	    rapport au pivot du `Root`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlantAssembler = {}

PlantAssembler.ORGAN_ORDER = { "Base", "Stem", "Core", "Limbs", "Head", "Hat" }

PlantAssembler.ORGAN_FOLDERS = {
	Base = "Bases",
	Stem = "Stems",
	Core = "Cores",
	Head = "Heads",
	Limbs = "Limbs",
	Hat = "Hats",
}

-- Stratégie V1.0 pragmatique : modélisation unique prioritaire sur ces 3 organes clés
PlantAssembler.PRIORITY_ORGANS = { "Head", "Hat", "Core" }
PlantAssembler.SHARED_KIT_ORGANS = { "Base", "Stem", "Limbs" }

PlantAssembler.SOCKET_NAMES = {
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

-- Profils extensibles de tir et d'animation par espèce (Étape 27 + Pilote M1)
PlantAssembler.SPECIES_PROFILES = {
	TournesolSkibidi = {
		style = "sun_orb",
		sockets = { PlantAssembler.SOCKET_NAMES.ORB_TOP },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_L, PlantAssembler.SOCKET_NAMES.MUZZLE_R },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_L, PlantAssembler.SOCKET_NAMES.MUZZLE_R },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_THROW },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE, PlantAssembler.SOCKET_NAMES.ORB_TOP },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.ORB_TOP },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_R },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Tank",
	},
	OrchideeAimant = {
		style = "support_magnet",
		sockets = { PlantAssembler.SOCKET_NAMES.ORB_TOP },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "SunOrb",
		isArmedLimbs = false,
		attachTarget = "Head",
		animArchetype = "Support",
	},
	MaisPopcorn = {
		style = "popcorn_stun",
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Shooter",
		muzzleOffset = Vector3.new(0.75, 0.14, 0),
	},
	-- Lot 3 (Expansion V1 - M3)
	AnanasBass = {
		style = "sonic_wave",
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE, PlantAssembler.SOCKET_NAMES.ORB_TOP },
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_THROW },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		attachTarget = "Limbs",
		animArchetype = "Support",
	},
	RafflesiaToxique = {
		style = "toxic_breath",
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "AcidGlob",
		isArmedLimbs = false,
		attachTarget = "Core",
		animArchetype = "Shooter",
		muzzleOffset = Vector3.new(0.85, 0.15, 0),
	},
	DragonfruitOmega = {
		style = "burst_dual",
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_L, PlantAssembler.SOCKET_NAMES.MUZZLE_R },
		burstCount = 2,
		burstDelay = 0.14,
		arcDuration = 0,
		projectileKind = "DeagleBullet",
		isArmedLimbs = true,
		attachTarget = "Limbs",
		animArchetype = "Rapid",
	},
} :: { [string]: SpeciesProfile }

-- Espèces dont l'organe Limbs/Head possède des armes dédiées prioritaires sur le Core en hybride
PlantAssembler.ARMED_LIMBS_SPECIES = {} :: { [string]: boolean }
for spId, prof in pairs(PlantAssembler.SPECIES_PROFILES) do
	if prof.isArmedLimbs then
		PlantAssembler.ARMED_LIMBS_SPECIES[spId] = true
	end
end

function PlantAssembler.GetSpeciesProfile(speciesId: string): SpeciesProfile?
	return PlantAssembler.SPECIES_PROFILES[speciesId]
end

-- Ancres canoniques de repli des 6 joints Motor6D (en studs, Y=0 au sol)
local RIG_JOINT_HEIGHTS: { [string]: number } = {
	Base = 0.0,
	Stem = 1.0,
	Limbs = 1.79,
	Core = 3.0,
	Head = 2.4,
	Hat = 3.65,
}

-- Hiérarchie unifiée avec l'Armature Blender 5.3 : Head est enfant de Core pour que
-- les lunettes MLG & accessoires de visage suivent à 100 % sans jamais glisser.
local RIG_PARENTS: { [string]: string } = {
	Base = "Root",
	Stem = "Base",
	Limbs = "Stem",
	Core = "Stem",
	Head = "Core",
	Hat = "Head",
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

export type AssembleOptions = {
	forceModular: boolean?,
	category: string?,
	dna: any?,
	skipRig: boolean?,
}

local function getPlantPartsFolder(): Folder?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets or not assets:IsA("Folder") then
		return nil
	end
	local plantParts = assets:FindFirstChild("PlantParts")
	if plantParts and plantParts:IsA("Folder") then
		return plantParts
	end
	return nil
end

-- Normalise la table des 6 organes avec repli automatique vers `plantId`
function PlantAssembler.ResolveOrganMap(plantId: string, rawOrgans: { [string]: string }?): { [string]: string }
	local resolved: { [string]: string } = {}
	local fallback = if type(plantId) == "string" and plantId ~= "" then plantId else "PistoSigma"

	for _, organKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		local candidate = if type(rawOrgans) == "table" then rawOrgans[organKey] else nil
		if type(candidate) == "string" and candidate ~= "" then
			resolved[organKey] = candidate
		else
			resolved[organKey] = fallback
		end
	end

	return resolved
end

-- Cherche d'abord l'organe de l'espèce demandée, puis bascule sur `Default`
function PlantAssembler.FindOrganTemplate(organKey: string, speciesId: string): (Model?, boolean)
	local partsRoot = getPlantPartsFolder()
	if not partsRoot then
		return nil, false
	end

	local folderName = PlantAssembler.ORGAN_FOLDERS[organKey]
	if not folderName then
		return nil, false
	end

	local subFolder = partsRoot:FindFirstChild(folderName)
	if not subFolder or not subFolder:IsA("Folder") then
		return nil, false
	end

	if type(speciesId) == "string" and speciesId ~= "" then
		local specific = subFolder:FindFirstChild(speciesId)
		if specific and specific:IsA("Model") then
			return specific, false
		end
	end

	local defaultTpl = subFolder:FindFirstChild("Default")
	if defaultTpl and defaultTpl:IsA("Model") then
		return defaultTpl, true
	end

	return nil, false
end

-- Indique si au moins un organe spécifique d'espèce existe dans `PlantParts`
function PlantAssembler.HasModularKit(plantId: string, rawOrgans: { [string]: string }?): boolean
	local organMap = PlantAssembler.ResolveOrganMap(plantId, rawOrgans)
	for _, organKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		local tpl, usedDefault = PlantAssembler.FindOrganTemplate(organKey, organMap[organKey])
		if tpl and not usedDefault then
			return true
		end
	end
	return false
end

local function findAttachmentIn(root: Instance?, names: { string }): Attachment?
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

local function ensureAttachmentAtWorldPos(parentPart: BasePart, attName: string, worldPos: Vector3): Attachment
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
function PlantAssembler.EnsureMultiWeaponSockets(model: Model, plantId: string, rawOrgans: { [string]: string }?)
	local organMap = PlantAssembler.ResolveOrganMap(plantId, rawOrgans)
	local rootPivot = model:GetPivot()

	local corePart = nil
	local coreGroup = model:FindFirstChild("Organ_Core")
	if coreGroup and coreGroup:IsA("Model") then
		corePart = coreGroup.PrimaryPart or coreGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if corePart then
		local coreSpecies = organMap.Core or plantId
		local existingCoreAtt = corePart:FindFirstChild(PlantAssembler.SOCKET_NAMES.MUZZLE_CORE)
		local preserveCore = coreGroup ~= nil and coreGroup:GetAttribute("PreserveAuthoredSockets") == true
		local hasAuthoredSocket = existingCoreAtt ~= nil
			and existingCoreAtt:IsA("Attachment")
			and existingCoreAtt.Position.Magnitude > 0.05
			and (coreSpecies == "MentheChill" or preserveCore)
		if not hasAuthoredSocket then
			local prof = PlantAssembler.SPECIES_PROFILES[coreSpecies]
			local relOff = if prof and prof.muzzleOffset
				then prof.muzzleOffset
				elseif coreSpecies == "PistoSigma" then Vector3.new(0.85, 0.15, 0)
				else Vector3.new(1.05, 0.05, 0)
			local cp = corePart.Position
			local targetWorld = rootPivot:PointToWorldSpace(rootPivot:PointToObjectSpace(cp) + relOff)
			ensureAttachmentAtWorldPos(corePart, PlantAssembler.SOCKET_NAMES.MUZZLE_CORE, targetWorld)
		end
	end

	local limbsPart = nil
	local limbsGroup = model:FindFirstChild("Organ_Limbs")
	if limbsGroup and limbsGroup:IsA("Model") then
		limbsPart = limbsGroup.PrimaryPart or limbsGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if limbsPart then
		local preserveLimbs = limbsGroup ~= nil and limbsGroup:GetAttribute("PreserveAuthoredSockets") == true
		local existingMuzzleL = limbsPart:FindFirstChild(PlantAssembler.SOCKET_NAMES.MUZZLE_L)
		local existingMuzzleR = limbsPart:FindFirstChild(PlantAssembler.SOCKET_NAMES.MUZZLE_R)
		local existingMuzzleThrow = limbsPart:FindFirstChild(PlantAssembler.SOCKET_NAMES.MUZZLE_THROW)
		local hasAuthoredLimbs = preserveLimbs
			and (
				(existingMuzzleL ~= nil and existingMuzzleL:IsA("Attachment"))
				or (existingMuzzleR ~= nil and existingMuzzleR:IsA("Attachment"))
				or (existingMuzzleThrow ~= nil and existingMuzzleThrow:IsA("Attachment"))
			)
		if not hasAuthoredLimbs then
			local limbsSpecies = organMap.Limbs or plantId
			local lp = rootPivot:PointToObjectSpace(limbsPart.Position)
			if limbsSpecies == "BombaBrainrot" then
				-- Main gauche (+Y dans Blender => -Z en Roblox) tenant le fagot de dynamite levé (recalibré M3A)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_THROW,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.10, lp.Y + 1.05, lp.Z - 1.00))
				)
			elseif limbsSpecies == "CactusTungTung" then
				-- Dual Deagles au niveau des mains (recalibré M3A pour compenser le centre relevé par la batte)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.64, lp.Y - 1.25, lp.Z - 0.50))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.64, lp.Y - 1.25, lp.Z + 0.86))
				)
			elseif limbsSpecies == "ChampiAcide" then
				-- Fiole toxique gauche + pulvérisateur bio-acide droit (recalibré M3A)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.15, lp.Y + 0.24, lp.Z - 0.76))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.67, lp.Y - 0.10, lp.Z + 0.69))
				)
			elseif limbsSpecies == "BambouSniper" then
				-- Bouche du fusil-sarbacane (recalibré M3A)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.83, lp.Y + 0.04, lp.Z + 0.11))
				)
			elseif limbsSpecies == "BananeGlissade" then
				-- Mini-banane epluchee dans la main gauche (+Y Blender => -Z Roblox)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_THROW,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.30, lp.Y + 0.14, lp.Z - 0.88))
				)
			elseif limbsSpecies == "MaisPopcorn" then
				-- Dual blasters retro popcorn (gauche -Z / droite +Z)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.56, lp.Y - 0.08, lp.Z - 0.84))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.56, lp.Y - 0.08, lp.Z + 0.84))
				)
			elseif limbsSpecies == "OrchideeAimant" then
				-- Dual aimants fer-a-cheval metalliques
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.44, lp.Y - 0.06, lp.Z - 0.88))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.44, lp.Y - 0.06, lp.Z + 0.88))
				)
			elseif limbsSpecies == "RafflesiaToxique" then
				-- Dual bio-canons fleurs toxiques
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.42, lp.Y - 0.08, lp.Z - 0.90))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.42, lp.Y - 0.08, lp.Z + 0.90))
				)
			elseif limbsSpecies == "DragonfruitOmega" then
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 1.30, lp.Y + 0.25, lp.Z - 0.72))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 1.30, lp.Y + 0.25, lp.Z + 0.72))
				)
			elseif limbsSpecies == "AnanasBass" then
				-- Caisson poitrine + double gantelets boombox cyan
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_CORE,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.46, lp.Y, lp.Z))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_L,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.44, lp.Y - 0.12, lp.Z - 0.94))
				)
				ensureAttachmentAtWorldPos(
					limbsPart,
					PlantAssembler.SOCKET_NAMES.MUZZLE_R,
					rootPivot:PointToWorldSpace(Vector3.new(lp.X + 0.44, lp.Y - 0.12, lp.Z + 0.94))
				)
			end
		end
	end

	local headPart = nil
	local headGroup = model:FindFirstChild("Organ_Head")
	if headGroup and headGroup:IsA("Model") then
		headPart = headGroup.PrimaryPart or headGroup:FindFirstChildWhichIsA("BasePart", true)
	end
	if headPart then
		local preserveHead = headGroup ~= nil and headGroup:GetAttribute("PreserveAuthoredSockets") == true
		local existingOrb = headPart:FindFirstChild(PlantAssembler.SOCKET_NAMES.ORB_TOP)
		if not (preserveHead and existingOrb ~= nil and existingOrb:IsA("Attachment")) then
			local hp = rootPivot:PointToObjectSpace(headPart.Position)
			ensureAttachmentAtWorldPos(
				headPart,
				PlantAssembler.SOCKET_NAMES.ORB_TOP,
				rootPivot:PointToWorldSpace(Vector3.new(hp.X + 0.20, hp.Y + 1.45, hp.Z))
			)
		end
	end
end

-- Résout le profil de tir et la priorité hybride officielle : Limbs armés > Core (visage)
function PlantAssembler.ResolveFireProfile(
	model: Model?,
	plantId: string,
	rawOrgans: { [string]: string }?
): FireProfile
	local resolvedOrgans = PlantAssembler.ResolveOrganMap(plantId, rawOrgans)
	if model then
		for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
			local attrVal = model:GetAttribute("Organ_" .. slotKey)
			if type(attrVal) == "string" and attrVal ~= "" then
				resolvedOrgans[slotKey] = attrVal
			end
		end
	end

	local limbsSp = resolvedOrgans.Limbs or plantId
	local coreSp = resolvedOrgans.Core or plantId

	local limbsProfile = PlantAssembler.SPECIES_PROFILES[limbsSp]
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

	local coreProfile = PlantAssembler.SPECIES_PROFILES[coreSp]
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
		sockets = { PlantAssembler.SOCKET_NAMES.MUZZLE_CORE },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		sourceSlot = "Core",
		sourceSpecies = coreSp,
	}
end

-- Transforme une plante modulaire assemblée en rig Motor6D à 6 organes (prêt pour Option A & Option B)
function PlantAssembler.RigModularPlant(model: Model): boolean
	if model:GetAttribute("IsMotor6DRigged") == true then
		return true
	end
	local root = model.PrimaryPart or model:FindFirstChild("Root")
	if not root or not root:IsA("BasePart") then
		return false
	end

	root.Name = "Root"
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false

	local organPrimary: { [string]: BasePart } = {
		Root = root,
	}

	-- 1) Soude les sous-pièces de chaque organe sur son BasePart principal
	for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		local organModel = model:FindFirstChild("Organ_" .. slotKey)
		if organModel and organModel:IsA("Model") then
			local mainPart = organModel.PrimaryPart or organModel:FindFirstChildWhichIsA("BasePart", true)
			if mainPart then
				mainPart.Name = slotKey
				organPrimary[slotKey] = mainPart
				for _, desc in ipairs(organModel:GetDescendants()) do
					if desc:IsA("BasePart") then
						desc.Anchored = false
						desc.Massless = true
						desc.CanCollide = false
						desc.CanTouch = false
						desc.CanQuery = (desc == mainPart)
						if
							slotKey == "Hat"
							or desc.Transparency >= 0.99
							or desc.Name == "Root"
							or desc.Name == "RootPart"
							or string.sub(desc.Name, 1, 12) == "GraftBridge_"
						then
							desc.CastShadow = false
						end
						if desc ~= mainPart then
							local wc = Instance.new("WeldConstraint")
							wc.Name = "OrganWeld_" .. desc.Name
							wc.Part0 = mainPart
							wc.Part1 = desc
							wc.Parent = mainPart
						end
					end
				end
			end
		end
	end

	-- 2) Crée les Motor6D dynamiques alignés sur les vrais sockets assemblés de la plante
	local modelPivot = model:GetPivot()
	local createdJoints = 0
	for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		local childPart = organPrimary[slotKey]
		local parentKey = RIG_PARENTS[slotKey] or "Root"
		local parentPart = organPrimary[parentKey] or root
		if childPart and parentPart then
			local attrPos = model:GetAttribute("SocketPos_" .. slotKey)
			local jointLocalPos = if typeof(attrPos) == "Vector3"
				then attrPos
				else Vector3.new(0, RIG_JOINT_HEIGHTS[slotKey] or 0, 0)
			local jointWorldPos = modelPivot:PointToWorldSpace(jointLocalPos)
			local jointWorldCF = CFrame.new(jointWorldPos) * modelPivot.Rotation

			local m6d = Instance.new("Motor6D")
			m6d.Name = "Joint_" .. slotKey
			m6d.Part0 = parentPart
			m6d.Part1 = childPart
			m6d.C0 = parentPart.CFrame:Inverse() * jointWorldCF
			m6d.C1 = childPart.CFrame:Inverse() * jointWorldCF
			m6d.Transform = CFrame.identity
			m6d.Parent = parentPart
			createdJoints += 1
		end
	end

	model:SetAttribute("IsMotor6DRigged", createdJoints > 0)
	return createdJoints > 0
end

local function getVisualMinMaxY(model: Instance, excludeRootPart: boolean): (number, number)
	local minY = math.huge
	local maxY = -math.huge
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and (not excludeRootPart or desc.Name ~= "Root") and desc.Transparency < 1 then
			local half = desc.Size * 0.5
			local cf = desc.CFrame
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					for sz = -1, 1, 2 do
						local wy = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz)).Y
						if wy < minY then
							minY = wy
						end
						if wy > maxY then
							maxY = wy
						end
					end
				end
			end
		end
	end
	return minY, maxY
end

-- ============================================================================
-- CONNEXION PROCÉDURALE DES ORGANES HYBRIDES (AUTO-FIT, PONTS ADN, PIVOTS)
-- ============================================================================

-- Calcule la boîte englobante monde réelle d'un organe (hors pièces invisibles)
local function getModelWorldBounds(inst: Instance): (Vector3, Vector3, Vector3, Vector3)
	local minV = Vector3.new(math.huge, math.huge, math.huge)
	local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
	local found = false
	for _, desc in ipairs(inst:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "Root" and desc.Transparency < 1 then
			found = true
			local half = desc.Size * 0.5
			local cf = desc.CFrame
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					for sz = -1, 1, 2 do
						local wp = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						minV = Vector3.new(math.min(minV.X, wp.X), math.min(minV.Y, wp.Y), math.min(minV.Z, wp.Z))
						maxV = Vector3.new(math.max(maxV.X, wp.X), math.max(maxV.Y, wp.Y), math.max(maxV.Z, wp.Z))
					end
				end
			end
		end
	end
	if not found then
		return Vector3.zero, Vector3.zero, Vector3.one, Vector3.zero
	end
	local size = maxV - minV
	local center = (minV + maxV) * 0.5
	return minV, maxV, size, center
end

-- Calcule l'écart minimal (en studs) entre deux boîtes englobantes AABB (0 s'il y a contact)
local function computeAABBClosestPointsAndGap(
	minA: Vector3,
	maxA: Vector3,
	minB: Vector3,
	maxB: Vector3
): (number, Vector3, Vector3)
	local cB = (minB + maxB) * 0.5
	local pA = Vector3.new(
		math.clamp(cB.X, minA.X, maxA.X),
		math.clamp(cB.Y, minA.Y, maxA.Y),
		math.clamp(cB.Z, minA.Z, maxA.Z)
	)
	local pB = Vector3.new(
		math.clamp(pA.X, minB.X, maxB.X),
		math.clamp(pA.Y, minB.Y, maxB.Y),
		math.clamp(pA.Z, minB.Z, maxB.Z)
	)
	pA = Vector3.new(
		math.clamp(pB.X, minA.X, maxA.X),
		math.clamp(pB.Y, minA.Y, maxA.Y),
		math.clamp(pB.Z, minA.Z, maxA.Z)
	)
	return (pB - pA).Magnitude, pA, pB
end

-- Crée un mini-pont cylindrique ADN teinté comme la tige si un organe hybride flotte (> 0.15 stud)
local function addGraftBridgeIfNeeded(parentModel: Model, childModel: Model, slotKey: string, stemColor: Color3)
	local minP, maxP = getModelWorldBounds(parentModel)
	local minC, maxC = getModelWorldBounds(childModel)
	local gap, ptP, ptC = computeAABBClosestPointsAndGap(minP, maxP, minC, maxC)
	if gap <= 0.15 then
		return
	end
	-- Ajoute un léger ancrage aux deux bouts (+0.08 st) pour éviter toute fente visuelle
	local dir = ptC - ptP
	local dist = dir.Magnitude
	if dist < 0.01 then
		return
	end
	local unit = dir.Unit
	local p0 = ptP - unit * 0.08
	local p1 = ptC + unit * 0.08
	local totalLen = math.clamp((p1 - p0).Magnitude, 0.22, 2.2)
	local mid = (p0 + p1) * 0.5

	local bridge = Instance.new("Part")
	bridge.Name = "GraftBridge_" .. slotKey
	bridge.Shape = Enum.PartType.Cylinder
	bridge.Size = Vector3.new(totalLen, 0.30, 0.30) -- L'axe X d'un Cylinder est sa longueur
	-- Oriente l'axe X du cylindre le long de `unit` (base orthonormée directe det = +1)
	local right = unit
	local upRef = if math.abs(right.Y) < 0.95 then Vector3.new(0, 1, 0) else Vector3.new(1, 0, 0)
	local look = right:Cross(upRef).Unit
	local up = look:Cross(right).Unit
	bridge.CFrame = CFrame.fromMatrix(mid, right, up)
	bridge.Color = stemColor
	bridge.Material = Enum.Material.SmoothPlastic
	bridge.Anchored = true
	bridge.CanCollide = false
	bridge.CanQuery = false
	bridge.CanTouch = false
	bridge.CastShadow = false
	bridge.Massless = true
	bridge.Parent = childModel
end

local function isPureOrganMap(plantId: string, organMap: { [string]: string }): boolean
	for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		if organMap[slotKey] ~= plantId then
			return false
		end
	end
	return true
end

-- Positionne un sous-modèle d'organe pour aligner la position de son socket source sur une cible
-- tout en conservant l'orientation (+X avant, +Y haut) de l'organe assemblé
local function placeOrganOnTarget(organModel: Model, sourceSocketNames: { string }, targetCFrame: CFrame)
	local sourceAtt = findAttachmentIn(organModel, sourceSocketNames)
	local currentPivot = organModel:GetPivot()

	if sourceAtt then
		local delta = targetCFrame.Position - sourceAtt.WorldPosition
		organModel:PivotTo(currentPivot + delta)
		return
	end

	-- Repli si un mesh importé n'a pas encore de socket : ancrer sur son centre-bas
	local minY, _ = getVisualMinMaxY(organModel, false)
	local cf, _ = organModel:GetBoundingBox()
	local baseY = if minY < math.huge then minY else cf.Position.Y
	local delta = targetCFrame.Position - Vector3.new(cf.Position.X, baseY, cf.Position.Z)
	organModel:PivotTo(currentPivot + delta)
end

local function sanitizeOrganParts(organModel: Model, slotKey: string?)
	for _, desc in ipairs(organModel:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanTouch = false
			desc.CanQuery = true
			if slotKey == "Hat" or desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
				desc.CastShadow = false
			end
		end
	end
end

--[[
	Assemble une plante complète à partir de `PlantParts`.
	Retourne `nil` si aucun organe spécifique n'existe encore (sauf `forceModular == true`)
	afin de laisser `AssetRegistry.ClonePlant` utiliser les modèles classiques sans régression.
]]
function PlantAssembler.AssemblePlant(
	plantId: string,
	rawOrgans: { [string]: string }?,
	options: AssembleOptions?
): Model?
	local forceModular = options ~= nil and options.forceModular == true
	local organMap = PlantAssembler.ResolveOrganMap(plantId, rawOrgans)

	if not forceModular and not PlantAssembler.HasModularKit(plantId, organMap) then
		return nil
	end

	local model = Instance.new("Model")
	model.Name = plantId
	model:SetAttribute("AssembledModular", true)

	-- Root calibré au sol : centre à Y=0.25, PivotOffset à Y=-0.25 => pivot exact à Y=0
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1.5, 0.5, 1.5)
	root.CFrame = CFrame.new(0, 0.25, 0)
	root.PivotOffset = CFrame.new(0, -0.25, 0)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CastShadow = false
	root.TopSurface = Enum.SurfaceType.Smooth
	root.BottomSurface = Enum.SurfaceType.Smooth
	root.Parent = model
	model.PrimaryPart = root

	local clonesBySlot: { [string]: Model } = {}
	for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		local sourceSpecies = organMap[slotKey]
		local template, usedDefault = PlantAssembler.FindOrganTemplate(slotKey, sourceSpecies)
		if template then
			local clone = template:Clone()
			clone.Name = "Organ_" .. slotKey
			clone:SetAttribute("OrganSlot", slotKey)
			clone:SetAttribute("OrganSpecies", sourceSpecies)
			clone:SetAttribute("UsedFallback", usedDefault)
			sanitizeOrganParts(clone, slotKey)
			clone.Parent = model
			clonesBySlot[slotKey] = clone
		end
	end

	-- Si même le kit `Default` est absent, abandonner proprement et rendre la main au fallback
	if not next(clonesBySlot) then
		model:Destroy()
		return nil
	end

	local isPurePlant = isPureOrganMap(plantId, organMap)

	-- 1) Base posée sur l'origine (0, 0, 0)
	local baseClone = clonesBySlot.Base
	local stemTargetCF = CFrame.new(0, 0.80, 0)
	if baseClone then
		placeOrganOnTarget(baseClone, { PlantAssembler.SOCKET_NAMES.BOTTOM }, CFrame.new(0, 0, 0))
		local baseTop = findAttachmentIn(baseClone, { PlantAssembler.SOCKET_NAMES.TOP })
		if baseTop then
			stemTargetCF = baseTop.WorldCFrame
		end
	end

	-- 2) Stem aligné sur Base.Attach_Top (+ recalage vertical anti-flottement sur hybrides
	--    quand Base et Stem viennent d'espèces aux hauteurs de socle différentes, ex. rosette Tournesol + torse Pisto)
	local stemClone = clonesBySlot.Stem
	local coreTargetCF = stemTargetCF * CFrame.new(0.35, 0.90, 0)
	local limbsTargetCF = stemTargetCF * CFrame.new(0, 0.95, 0)
	local headTargetCF = stemTargetCF * CFrame.new(0, 1.70, 0)
	if stemClone then
		placeOrganOnTarget(stemClone, { PlantAssembler.SOCKET_NAMES.BOTTOM }, stemTargetCF)
		if not isPurePlant and baseClone and organMap.Stem ~= organMap.Base then
			local baseMin, baseMax = getModelWorldBounds(baseClone)
			local sMin, _ = getModelWorldBounds(stemClone)
			if sMin.Y > baseMax.Y - 0.08 then
				-- Empêche le torse de flotter au-dessus d'une base basse (ex. rosette TournesolSkibidi)
				local dropY = (baseMax.Y - 0.12) - sMin.Y
				stemClone:PivotTo(stemClone:GetPivot() + Vector3.new(0, dropY, 0))
			elseif sMin.Y < baseMin.Y + 0.08 and baseMax.Y - baseMin.Y > 0.70 then
				-- Empêche une tige longue (ex. TournesolSkibidi) de transpercer des chaussures hautes
				local liftY = (baseMax.Y - 0.16) - sMin.Y
				stemClone:PivotTo(stemClone:GetPivot() + Vector3.new(0, liftY, 0))
			end
		end
		local coreAtt = findAttachmentIn(stemClone, { PlantAssembler.SOCKET_NAMES.CORE })
		if coreAtt then
			coreTargetCF = coreAtt.WorldCFrame
		end
		local limbsAtt =
			findAttachmentIn(stemClone, { PlantAssembler.SOCKET_NAMES.LIMBS, PlantAssembler.SOCKET_NAMES.CENTER })
		if limbsAtt then
			limbsTargetCF = limbsAtt.WorldCFrame
		end
		local headAtt = findAttachmentIn(stemClone, { PlantAssembler.SOCKET_NAMES.TOP })
		if headAtt then
			headTargetCF = headAtt.WorldCFrame
		end
	end

	-- Mesure du volume Stem + couleur dominante (pour Auto-Fit & colliers ADN sur hybrides)
	local stemMin, stemMax, stemSize, stemCenter = Vector3.zero, Vector3.zero, Vector3.one, Vector3.zero
	local stemColor = Color3.fromRGB(76, 175, 80)
	if stemClone then
		stemMin, stemMax, stemSize, stemCenter = getModelWorldBounds(stemClone)
		local spPart = stemClone:FindFirstChildWhichIsA("BasePart", true)
		if spPart then
			stemColor = spPart.Color
		end
	end

	-- 3) Core & Limbs sur les sockets de Stem (avec Auto-Fit BBox borné uniquement si espèce différente)
	if clonesBySlot.Core then
		if not isPurePlant and stemClone and organMap.Core ~= organMap.Stem then
			local _, _, cSize = getModelWorldBounds(clonesBySlot.Core)
			local ratio =
				math.clamp(math.max(stemSize.X, stemSize.Z) / math.max(0.25, math.max(cSize.X, cSize.Z)), 0.84, 1.18)
			if math.abs(ratio - 1.0) > 0.14 then
				clonesBySlot.Core:ScaleTo(clonesBySlot.Core:GetScale() * ratio)
			end
		end
		placeOrganOnTarget(
			clonesBySlot.Core,
			{ PlantAssembler.SOCKET_NAMES.BOTTOM, PlantAssembler.SOCKET_NAMES.CENTER },
			coreTargetCF
		)
		if not isPurePlant and stemClone and organMap.Core ~= organMap.Stem then
			local cMin, _ = getModelWorldBounds(clonesBySlot.Core)
			local wantedOverlap = if organMap.Core == "LotusCristal" then 0.28 else 0.16
			if cMin.Y > stemMax.Y - wantedOverlap then
				local dropY = (stemMax.Y - wantedOverlap) - cMin.Y
				clonesBySlot.Core:PivotTo(clonesBySlot.Core:GetPivot() + Vector3.new(0, dropY, 0))
			end
		end
	end

	-- Mesure réelle du torse (Core/Stem) après placement pour caler Limbs & Head proprement
	local torsoMin, torsoMax, torsoSize = stemMin, stemMax, stemSize
	if clonesBySlot.Core then
		local cMin, cMax = getModelWorldBounds(clonesBySlot.Core)
		if stemClone then
			torsoMin =
				Vector3.new(math.min(stemMin.X, cMin.X), math.min(stemMin.Y, cMin.Y), math.min(stemMin.Z, cMin.Z))
			torsoMax =
				Vector3.new(math.max(stemMax.X, cMax.X), math.max(stemMax.Y, cMax.Y), math.max(stemMax.Z, cMax.Z))
		else
			torsoMin = cMin
			torsoMax = cMax
		end
		torsoSize = torsoMax - torsoMin
	end

	if clonesBySlot.Limbs then
		if not isPurePlant then
			local _, _, lSize = getModelWorldBounds(clonesBySlot.Limbs)
			local wRatio = math.clamp((torsoSize.Z * 1.15) / math.max(0.35, lSize.Z), 0.85, 1.18)
			if math.abs(wRatio - 1.0) > 0.14 then
				clonesBySlot.Limbs:ScaleTo(clonesBySlot.Limbs:GetScale() * wRatio)
			end
			-- Recalage vertical doux vers le haut de Stem si Limbs vient d'une espèce différente
			if organMap.Limbs ~= organMap.Stem then
				local minClampY = torsoMin.Y + 0.35
				local maxClampY = torsoMax.Y - 0.35
				local targetY = if minClampY <= maxClampY
					then math.clamp(stemCenter.Y + stemSize.Y * 0.10, minClampY, maxClampY)
					else (torsoMin.Y + torsoMax.Y) * 0.5
				limbsTargetCF = CFrame.new(limbsTargetCF.Position.X, targetY, limbsTargetCF.Position.Z)
					* limbsTargetCF.Rotation
			end
		end
		placeOrganOnTarget(
			clonesBySlot.Limbs,
			{ PlantAssembler.SOCKET_NAMES.CENTER, PlantAssembler.SOCKET_NAMES.BOTTOM },
			limbsTargetCF
		)
	end

	-- 4) Head sur Stem.Attach_Top (sans jamais pousser une collerette/écharpe au-dessus du visage Core)
	local headClone = clonesBySlot.Head
	local hatTargetCF = headTargetCF * CFrame.new(0, 1.55, 0)
	if headClone then
		local coreMin, coreMax, coreSize = Vector3.zero, Vector3.zero, Vector3.one
		if not isPurePlant and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			coreMin, coreMax, coreSize = getModelWorldBounds(clonesBySlot.Core)
			local _, _, hSize = getModelWorldBounds(headClone)
			local hRatio = math.clamp((coreSize.Z * 1.12) / math.max(0.35, hSize.Z), 0.84, 1.18)
			if math.abs(hRatio - 1.0) > 0.15 then
				headClone:ScaleTo(headClone:GetScale() * hRatio)
			end
			-- Aligne la base de Head autour du cou/base de Core sans jamais soulever une collerette vers le front
			local _, _, hSizeRaw = getModelWorldBounds(headClone)
			local minNeckY = coreMin.Y - 0.06
			local maxNeckY = if hSizeRaw.Y < 0.85 then (coreMin.Y + 0.14) else math.max(minNeckY, coreMax.Y - 0.35)
			local clampedY = math.clamp(headTargetCF.Position.Y, minNeckY, maxNeckY)
			headTargetCF = CFrame.new(headTargetCF.Position.X, clampedY, headTargetCF.Position.Z)
				* headTargetCF.Rotation
		end
		placeOrganOnTarget(headClone, { PlantAssembler.SOCKET_NAMES.BOTTOM }, headTargetCF)
		if not isPurePlant and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			local hMin, hMax = getModelWorldBounds(headClone)
			local minWantedMaxY = coreMin.Y + coreSize.Y * 0.35
			if hMin.Y > coreMax.Y - 0.04 then
				-- Head flotte au-dessus de Core : redescendre vers la base de Core
				local dropY = (coreMax.Y - 0.18) - hMin.Y
				headClone:PivotTo(headClone:GetPivot() + Vector3.new(0, dropY, 0))
			elseif hMax.Y < minWantedMaxY then
				-- Core massif (ex: NoixGigaChad) qui engloutit totalement une petite tête : relever juste assez
				local liftNeed = minWantedMaxY - hMax.Y
				local maxAllowedBottomShift = math.max(0, (coreMax.Y - 0.35) - hMin.Y)
				local safeLift = math.min(liftNeed, maxAllowedBottomShift)
				if safeLift > 0.02 then
					headClone:PivotTo(headClone:GetPivot() + Vector3.new(0, safeLift, 0))
				end
			end
		end
		local hatAtt = findAttachmentIn(headClone, { PlantAssembler.SOCKET_NAMES.HAT, PlantAssembler.SOCKET_NAMES.TOP })
		if hatAtt then
			hatTargetCF = hatAtt.WorldCFrame
		end
	end

	-- 5) Hat calé sur Head.Attach_Hat en pur, et directement ancré sur Organ_Core en hybride (0 flottement)
	if clonesBySlot.Hat then
		if not isPurePlant and clonesBySlot.Core then
			local cMin, cMax, cSize, cCenter = getModelWorldBounds(clonesBySlot.Core)
			if organMap.Hat == "TournesolSkibidi" then
				-- Cas spécial lunettes MLG : portées sur le visage à hauteur des yeux, jamais hissées sur le sommet
				if organMap.Head ~= "TournesolSkibidi" then
					local eyeY = cMin.Y + cSize.Y * 0.62
					hatTargetCF = CFrame.new(cCenter.X, eyeY, cCenter.Z) * hatTargetCF.Rotation
				end
			elseif organMap.Hat ~= organMap.Head or organMap.Head ~= organMap.Core then
				-- Pour tout chapeau sur hybride : ancrage direct sur le sommet d'Organ_Core (cMax.Y - 0.06), centré sur Core
				local targetHatY = cMax.Y - 0.06
				hatTargetCF = CFrame.new(cCenter.X, targetHatY, cCenter.Z) * hatTargetCF.Rotation
			end
		end
		placeOrganOnTarget(clonesBySlot.Hat, { PlantAssembler.SOCKET_NAMES.BOTTOM }, hatTargetCF)
		if not isPurePlant and clonesBySlot.Core and organMap.Hat ~= "TournesolSkibidi" then
			if organMap.Hat ~= organMap.Head or organMap.Head ~= organMap.Core then
				local _, cMax = getModelWorldBounds(clonesBySlot.Core)
				local hatMin = getModelWorldBounds(clonesBySlot.Hat)
				if hatMin.Y > cMax.Y + 0.02 then
					local fixY = (cMax.Y - 0.04) - hatMin.Y
					clonesBySlot.Hat:PivotTo(clonesBySlot.Hat:GetPivot() + Vector3.new(0, fixY, 0))
				end
			end
		end
	end

	-- 5b) Colliers / Ponts ADN anti-flottement sur hybrides uniquement
	if not isPurePlant and stemClone then
		if clonesBySlot.Limbs and organMap.Limbs ~= organMap.Stem then
			addGraftBridgeIfNeeded(stemClone, clonesBySlot.Limbs, "Limbs", stemColor)
		end
		if clonesBySlot.Core and organMap.Core ~= organMap.Stem then
			addGraftBridgeIfNeeded(stemClone, clonesBySlot.Core, "Core", stemColor)
		end
		if headClone and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			addGraftBridgeIfNeeded(clonesBySlot.Core, headClone, "Head", stemColor)
		end
	end

	-- 6) Recalage précis au sol (Y = 0) pour garantir 0 flottement / 0 enfoncement
	local minY, _ = getVisualMinMaxY(model, true)
	if minY < math.huge and math.abs(minY) > 0.01 then
		local delta = Vector3.new(0, -minY, 0)
		for _, subModel in pairs(clonesBySlot) do
			subModel:PivotTo(subModel:GetPivot() + delta)
		end
	end

	-- 6b) Enregistre les vrais pivots de sockets locaux (après minY=0) pour RigModularPlant
	local modelPivot = model:GetPivot()
	local function recordSocketPos(slotKey: string, worldPos: Vector3)
		model:SetAttribute("SocketPos_" .. slotKey, modelPivot:PointToObjectSpace(worldPos))
	end
	if clonesBySlot.Base then
		local bBot = findAttachmentIn(clonesBySlot.Base, { PlantAssembler.SOCKET_NAMES.BOTTOM })
		recordSocketPos("Base", if bBot then bBot.WorldPosition else modelPivot.Position)
	end
	if clonesBySlot.Stem then
		local sBot = findAttachmentIn(clonesBySlot.Stem, { PlantAssembler.SOCKET_NAMES.BOTTOM })
		if sBot then
			recordSocketPos("Stem", sBot.WorldPosition)
		end
		local lAtt = findAttachmentIn(
			clonesBySlot.Stem,
			{ PlantAssembler.SOCKET_NAMES.LIMBS, PlantAssembler.SOCKET_NAMES.CENTER }
		)
		if lAtt and clonesBySlot.Limbs then
			local _, _, _, lCent = getModelWorldBounds(clonesBySlot.Limbs)
			recordSocketPos("Limbs", if isPurePlant then lAtt.WorldPosition else lCent)
		end
		local cAtt = findAttachmentIn(clonesBySlot.Stem, { PlantAssembler.SOCKET_NAMES.CORE })
		if cAtt then
			recordSocketPos("Core", cAtt.WorldPosition)
		end
	end
	if clonesBySlot.Head then
		local hBot = findAttachmentIn(clonesBySlot.Head, { PlantAssembler.SOCKET_NAMES.BOTTOM })
		if hBot then
			recordSocketPos("Head", hBot.WorldPosition)
		end
		if isPurePlant then
			local hatA = findAttachmentIn(
				clonesBySlot.Head,
				{ PlantAssembler.SOCKET_NAMES.HAT, PlantAssembler.SOCKET_NAMES.TOP }
			)
			if hatA then
				recordSocketPos("Hat", hatA.WorldPosition)
			end
		elseif clonesBySlot.Hat then
			-- Sur hybride, Hat peut avoir été recalé verticalement : on enregistre son vrai pivot Attach_Bottom
			local hatBot = findAttachmentIn(clonesBySlot.Hat, { PlantAssembler.SOCKET_NAMES.BOTTOM })
			if hatBot then
				recordSocketPos("Hat", hatBot.WorldPosition)
			else
				local hatA = findAttachmentIn(
					clonesBySlot.Head,
					{ PlantAssembler.SOCKET_NAMES.HAT, PlantAssembler.SOCKET_NAMES.TOP }
				)
				if hatA then
					recordSocketPos("Hat", hatA.WorldPosition)
				end
			end
		end
	end

	-- 7) Garantit la présence d'un Attachment `Muzzle` (sinon repli sur Root) + sockets multi-armes
	if not findAttachmentIn(model, { PlantAssembler.SOCKET_NAMES.MUZZLE, "MuzzleAttachment", "Canon" }) then
		local fallbackMuzzle = Instance.new("Attachment")
		fallbackMuzzle.Name = "Muzzle"
		fallbackMuzzle.Position = Vector3.new(1.55, 2.95, 0)
		fallbackMuzzle.Parent = root
	end

	PlantAssembler.EnsureMultiWeaponSockets(model, plantId, organMap)

	-- 8) Rig Motor6D 6 organes par défaut (sauf si skipRig == true)
	if not (options and options.skipRig == true) then
		PlantAssembler.RigModularPlant(model)
	end

	return model
end

-- Mesure la boîte englobante locale et les sockets d'une plante assemblée (tests & calibration)
function PlantAssembler.InspectModelAlignment(model: Model): { [string]: any }
	local pivot = model:GetPivot()
	local minY = math.huge
	local maxY = -math.huge
	local minX = math.huge
	local maxX = -math.huge
	local minZ = math.huge
	local maxZ = -math.huge

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "Root" and desc.Transparency < 1 then
			local half = desc.Size * 0.5
			local cf = desc.CFrame
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					for sz = -1, 1, 2 do
						local worldCorner = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						local localCorner = pivot:PointToObjectSpace(worldCorner)
						minX = math.min(minX, localCorner.X)
						maxX = math.max(maxX, localCorner.X)
						minY = math.min(minY, localCorner.Y)
						maxY = math.max(maxY, localCorner.Y)
						minZ = math.min(minZ, localCorner.Z)
						maxZ = math.max(maxZ, localCorner.Z)
					end
				end
			end
		end
	end

	local muzzleAtt = findAttachmentIn(model, { PlantAssembler.SOCKET_NAMES.MUZZLE })
	local muzzleLocal = if muzzleAtt then pivot:PointToObjectSpace(muzzleAtt.WorldPosition) else nil

	local organCount = 0
	for _, slotKey in ipairs(PlantAssembler.ORGAN_ORDER) do
		if model:FindFirstChild("Organ_" .. slotKey) then
			organCount += 1
		end
	end

	return {
		assembledModular = model:GetAttribute("AssembledModular") == true,
		organCount = organCount,
		localMinY = if minY < math.huge then minY else 0,
		localMaxY = if maxY > -math.huge then maxY else 0,
		sizeX = if maxX > minX then (maxX - minX) else 0,
		sizeY = if maxY > minY then (maxY - minY) else 0,
		sizeZ = if maxZ > minZ then (maxZ - minZ) else 0,
		hasMuzzle = muzzleAtt ~= nil,
		muzzleLocalX = if muzzleLocal then muzzleLocal.X else nil,
		muzzleLocalY = if muzzleLocal then muzzleLocal.Y else nil,
	}
end

return PlantAssembler
