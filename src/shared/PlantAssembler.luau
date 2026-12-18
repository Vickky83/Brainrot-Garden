--!strict
--[[
	================================================================================
	PlantAssembler.luau — Façade Assembleur Modulaire 6 Organes (Blender → Studio)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Façade publique légère (~215 lignes) préservant 100 % de l'API historique
	    de `PlantAssembler` tout en déléguant la logique métier à 3 sous-modules :
	      1. `PlantSocketProfiles` : constantes, profils des 21 espèces, offsets
	         déclaratifs multi-armes et `ResolveFireProfile`.
	      2. `PlantHybridFitter`   : cache BBox par template, Auto-Fit hybrides,
	         colliers ADN `GraftBridge_*` et recalage au sol (`minY = 0`).
	      3. `PlantRigBuilder`     : pivots `SocketPos_*`, rig `Motor6D` 6 organes
	         (`Root -> Base -> Stem -> Limbs / Core -> Head -> Hat`) et diagnostic.
	  - Correspondance officielle `1 Gène = 1 Organe` :
	      Base -> Rendement | Stem -> Vitalite | Core -> Degats
	      Limbs -> Cadence  | Head -> Element  | Hat  -> TraitSpecial
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlantSocketProfiles = require(script.Parent:WaitForChild("PlantSocketProfiles"))
local PlantHybridFitter = require(script.Parent:WaitForChild("PlantHybridFitter"))
local PlantRigBuilder = require(script.Parent:WaitForChild("PlantRigBuilder"))

export type SpeciesProfile = PlantSocketProfiles.SpeciesProfile
export type FireProfile = PlantSocketProfiles.FireProfile

export type AssembleOptions = {
	forceModular: boolean?,
	category: string?,
	dna: any?,
	skipRig: boolean?,
}

local PlantAssembler = {}

-- Ré-exports publics intacts (compatibilité 100 % ascendante)
PlantAssembler.ORGAN_ORDER = PlantSocketProfiles.ORGAN_ORDER
PlantAssembler.ORGAN_FOLDERS = PlantSocketProfiles.ORGAN_FOLDERS
PlantAssembler.PRIORITY_ORGANS = PlantSocketProfiles.PRIORITY_ORGANS
PlantAssembler.SHARED_KIT_ORGANS = PlantSocketProfiles.SHARED_KIT_ORGANS
PlantAssembler.SOCKET_NAMES = PlantSocketProfiles.SOCKET_NAMES
PlantAssembler.SPECIES_PROFILES = PlantSocketProfiles.SPECIES_PROFILES
PlantAssembler.ARMED_LIMBS_SPECIES = PlantSocketProfiles.ARMED_LIMBS_SPECIES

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

function PlantAssembler.GetSpeciesProfile(speciesId: string): SpeciesProfile?
	return PlantSocketProfiles.GetSpeciesProfile(speciesId)
end

-- Normalise la table des 6 organes avec repli automatique vers `plantId`
function PlantAssembler.ResolveOrganMap(plantId: string, rawOrgans: { [string]: string }?): { [string]: string }
	return PlantSocketProfiles.ResolveOrganMap(plantId, rawOrgans)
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

-- Ajoute les sockets de tir multi-armes sur les organes concernés pour qu'ils suivent les animations Motor6D
function PlantAssembler.EnsureMultiWeaponSockets(model: Model, plantId: string, rawOrgans: { [string]: string }?)
	PlantSocketProfiles.EnsureMultiWeaponSockets(model, plantId, rawOrgans)
end

-- Résout le profil de tir et la priorité hybride officielle : Limbs armés > Core (visage)
function PlantAssembler.ResolveFireProfile(
	model: Model?,
	plantId: string,
	rawOrgans: { [string]: string }?
): FireProfile
	return PlantSocketProfiles.ResolveFireProfile(model, plantId, rawOrgans)
end

-- Transforme une plante modulaire assemblée en rig Motor6D à 6 organes
function PlantAssembler.RigModularPlant(model: Model): boolean
	return PlantRigBuilder.RigModularPlant(model)
end

-- Vide le cache interne des boîtes englobantes (utile après rechargement Studio)
function PlantAssembler.ClearBoundsCache()
	PlantHybridFitter.ClearBoundsCache()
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

	-- Root calibré au sol : centre à Y = 0.25, PivotOffset à Y = -0.25 => pivot exact à Y = 0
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
			PlantHybridFitter.RegisterCloneTemplate(clone, template)
			PlantHybridFitter.SanitizeOrganParts(clone, slotKey)
			clone.Parent = model
			clonesBySlot[slotKey] = clone
		end
	end

	-- Si même le kit `Default` est absent, abandonner proprement et rendre la main au fallback
	if not next(clonesBySlot) then
		model:Destroy()
		return nil
	end

	local isPurePlant = PlantHybridFitter.IsPureOrganMap(plantId, organMap)

	-- 1) Placement + Auto-Fit BBox caché + colliers ADN (sur hybrides uniquement)
	PlantHybridFitter.PlaceAndFitAllOrgans(clonesBySlot, organMap, isPurePlant)

	-- 2) Recalage précis au sol (`Y = 0`) + enregistrement des pivots `SocketPos_*`
	PlantHybridFitter.SnapClonesToGround(model, clonesBySlot)
	PlantRigBuilder.RecordSocketPositions(model, clonesBySlot, isPurePlant)

	-- 3) Garantit la présence d'un Attachment `Muzzle` (sinon repli sur Root) + sockets multi-armes
	if
		not PlantSocketProfiles.FindAttachmentIn(
			model,
			{ PlantAssembler.SOCKET_NAMES.MUZZLE, "MuzzleAttachment", "Canon" }
		)
	then
		local fallbackMuzzle = Instance.new("Attachment")
		fallbackMuzzle.Name = "Muzzle"
		fallbackMuzzle.Position = Vector3.new(1.55, 2.95, 0)
		fallbackMuzzle.Parent = root
	end

	PlantSocketProfiles.EnsureMultiWeaponSockets(model, plantId, organMap)

	-- 4) Rig Motor6D 6 organes par défaut (sauf si `skipRig == true`)
	if not (options and options.skipRig == true) then
		PlantRigBuilder.RigModularPlant(model)
	end

	return model
end

-- Mesure la boîte englobante locale et les sockets d'une plante assemblée (tests & calibration)
function PlantAssembler.InspectModelAlignment(model: Model): { [string]: any }
	return PlantRigBuilder.InspectModelAlignment(model)
end

return PlantAssembler
