--!strict
--[[
	================================================================================
	PlantHybridFitter.luau — Auto-Fit BBox Caché & Connexion Procédurale Hybrides
	================================================================================
	Rôle dans Brainrot Garden :
	  - Fournit un cache faible (`__mode = "k"`) des boîtes englobantes locales par
	    template d'organe (`GetTemplateLocalBounds` / `GetModelWorldBounds`),
	    évitant de parcourir tous les descendants × 8 sommets à chaque recalage
	    lors de l'assemblage d'hybrides ou de prévisualisations Labo 3D.
	  - Aligne chaque organe sur son socket cible (`PlaceOrganOnTarget`), prépare
	    les propriétés physiques de base (`SanitizeOrganParts`) et ajuste les 6
	    organes d'un hybride (`FitHybridOrgans`) sans jamais modifier les plantes
	    pures (`IsPureOrganMap == true`).
	  - Crée automatiquement les colliers cylindriques ADN (`GraftBridge_*`, base
	    orthonormée directe `det = +1`) si un organe hybride flotte (`gap > 0.15 st`).
	  - Recale précisément le bas visuel de la plante assemblée à `Y = 0`
	    (`SnapModelToGround`).
	================================================================================
]]

local PlantSocketProfiles = require(script.Parent:WaitForChild("PlantSocketProfiles"))

local SOCKETS = PlantSocketProfiles.SOCKET_NAMES
local findAttachmentIn = PlantSocketProfiles.FindAttachmentIn

type CachedTemplateBounds = {
	minOffset: Vector3,
	maxOffset: Vector3,
	baseScale: number,
	baseRotation: CFrame,
	found: boolean,
}

local PlantHybridFitter = {}

-- Cache faible des AABB locales par modèle template (libéré automatiquement si un template est détruit)
local templateBoundsCache: { [Model]: CachedTemplateBounds } = setmetatable({}, { __mode = "k" }) :: any
-- Association faible clone -> template source pour accélérer `GetModelWorldBounds`
local cloneToTemplate: { [Model]: Model } = setmetatable({}, { __mode = "k" }) :: any

-- Vide les caches internes (utile en cas de rechargement de templates en Studio)
function PlantHybridFitter.ClearBoundsCache()
	table.clear(templateBoundsCache)
	table.clear(cloneToTemplate)
end

-- Enregistre la correspondance clone -> template d'origine (pour l'évaluation O(1) des bornes)
function PlantHybridFitter.RegisterCloneTemplate(clone: Model, template: Model)
	cloneToTemplate[clone] = template
end

-- Calcule par parcours complet la boîte englobante monde réelle d'une instance (hors pièces invisibles & Root)
local function computeFullWorldBounds(inst: Instance): (Vector3, Vector3, Vector3, Vector3, boolean)
	local minX, minY, minZ = math.huge, math.huge, math.huge
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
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
						if wp.X < minX then
							minX = wp.X
						end
						if wp.Y < minY then
							minY = wp.Y
						end
						if wp.Z < minZ then
							minZ = wp.Z
						end
						if wp.X > maxX then
							maxX = wp.X
						end
						if wp.Y > maxY then
							maxY = wp.Y
						end
						if wp.Z > maxZ then
							maxZ = wp.Z
						end
					end
				end
			end
		end
	end

	if not found then
		return Vector3.zero, Vector3.zero, Vector3.one, Vector3.zero, false
	end

	local minV = Vector3.new(minX, minY, minZ)
	local maxV = Vector3.new(maxX, maxY, maxZ)
	return minV, maxV, maxV - minV, (minV + maxV) * 0.5, true
end

-- Retourne les offsets AABB relatifs au pivot d'un template (calculés une seule fois et mis en cache)
local function getTemplateCachedBounds(template: Model): CachedTemplateBounds
	local cached = templateBoundsCache[template]
	if cached then
		return cached
	end

	local pivot = template:GetPivot()
	local minV, maxV, _, _, found = computeFullWorldBounds(template)
	local entry: CachedTemplateBounds = {
		minOffset = if found then (minV - pivot.Position) else Vector3.zero,
		maxOffset = if found then (maxV - pivot.Position) else Vector3.zero,
		baseScale = math.max(0.0001, template:GetScale()),
		baseRotation = pivot.Rotation,
		found = found,
	}
	templateBoundsCache[template] = entry
	return entry
end

-- Vérifie si deux rotations CFrame sont identiques (pure translation + échelle uniforme)
local function isSameRotation(rotA: CFrame, rotB: CFrame): boolean
	return rotA.RightVector:Dot(rotB.RightVector) > 0.9999 and rotA.UpVector:Dot(rotB.UpVector) > 0.9999
end

-- Calcule la boîte englobante monde réelle d'un organe en O(1) grâce au cache template (repli complet si tourné)
function PlantHybridFitter.GetModelWorldBounds(inst: Instance): (Vector3, Vector3, Vector3, Vector3)
	if inst:IsA("Model") then
		local template = cloneToTemplate[inst]
		if template and template.Parent then
			local cached = getTemplateCachedBounds(template)
			if cached.found then
				local curPivot = inst:GetPivot()
				if isSameRotation(curPivot.Rotation, cached.baseRotation) then
					local scaleRatio = inst:GetScale() / cached.baseScale
					local minV = curPivot.Position + cached.minOffset * scaleRatio
					local maxV = curPivot.Position + cached.maxOffset * scaleRatio
					return minV, maxV, maxV - minV, (minV + maxV) * 0.5
				end
			else
				return Vector3.zero, Vector3.zero, Vector3.one, Vector3.zero
			end
		end
	end

	local minV, maxV, size, center = computeFullWorldBounds(inst)
	return minV, maxV, size, center
end

-- Calcule les extrêmes verticaux visuels (minY, maxY) d'un modèle
function PlantHybridFitter.GetVisualMinMaxY(model: Instance, excludeRootPart: boolean): (number, number)
	if model:IsA("Model") and not excludeRootPart then
		local template = cloneToTemplate[model]
		if template and template.Parent then
			local minV, maxV = PlantHybridFitter.GetModelWorldBounds(model)
			if minV ~= Vector3.zero or maxV ~= Vector3.zero then
				return minV.Y, maxV.Y
			end
		end
	end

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

-- Calcule l'écart minimal (en studs) entre deux boîtes englobantes AABB (0 s'il y a contact)
function PlantHybridFitter.ComputeAABBClosestPointsAndGap(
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
function PlantHybridFitter.AddGraftBridgeIfNeeded(
	parentModel: Model,
	childModel: Model,
	slotKey: string,
	stemColor: Color3
)
	local minP, maxP = PlantHybridFitter.GetModelWorldBounds(parentModel)
	local minC, maxC = PlantHybridFitter.GetModelWorldBounds(childModel)
	local gap, ptP, ptC = PlantHybridFitter.ComputeAABBClosestPointsAndGap(minP, maxP, minC, maxC)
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

function PlantHybridFitter.IsPureOrganMap(plantId: string, organMap: { [string]: string }): boolean
	for _, slotKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
		if organMap[slotKey] ~= plantId then
			return false
		end
	end
	return true
end

-- Positionne un sous-modèle d'organe pour aligner la position de son socket source sur une cible
-- tout en conservant l'orientation (+X avant, +Y haut) de l'organe assemblé
function PlantHybridFitter.PlaceOrganOnTarget(organModel: Model, sourceSocketNames: { string }, targetCFrame: CFrame)
	local sourceAtt = findAttachmentIn(organModel, sourceSocketNames)
	local currentPivot = organModel:GetPivot()

	if sourceAtt then
		local delta = targetCFrame.Position - sourceAtt.WorldPosition
		organModel:PivotTo(currentPivot + delta)
		return
	end

	-- Repli si un mesh importé n'a pas encore de socket : ancrer sur son centre-bas
	local minY, _ = PlantHybridFitter.GetVisualMinMaxY(organModel, false)
	local cf, _ = organModel:GetBoundingBox()
	local baseY = if minY < math.huge then minY else cf.Position.Y
	local delta = targetCFrame.Position - Vector3.new(cf.Position.X, baseY, cf.Position.Z)
	organModel:PivotTo(currentPivot + delta)
end

-- Normalise les propriétés physiques de base des pièces d'un organe avant le rig Motor6D
function PlantHybridFitter.SanitizeOrganParts(organModel: Model, slotKey: string?)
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

-- Exécute le placement complet des 6 organes (purs intacts ; Auto-Fit BBox + colliers ADN sur hybrides)
function PlantHybridFitter.PlaceAndFitAllOrgans(
	clonesBySlot: { [string]: Model },
	organMap: { [string]: string },
	isPurePlant: boolean
)
	local getBounds = PlantHybridFitter.GetModelWorldBounds
	local placeOrgan = PlantHybridFitter.PlaceOrganOnTarget

	-- 1) Base posée sur l'origine (0, 0, 0)
	local baseClone = clonesBySlot.Base
	local stemTargetCF = CFrame.new(0, 0.80, 0)
	if baseClone then
		placeOrgan(baseClone, { SOCKETS.BOTTOM }, CFrame.new(0, 0, 0))
		local baseTop = findAttachmentIn(baseClone, { SOCKETS.TOP })
		if baseTop then
			stemTargetCF = baseTop.WorldCFrame
		end
	end

	-- 2) Stem aligné sur Base.Attach_Top (+ recalage vertical anti-flottement sur hybrides)
	local stemClone = clonesBySlot.Stem
	local coreTargetCF = stemTargetCF * CFrame.new(0.35, 0.90, 0)
	local limbsTargetCF = stemTargetCF * CFrame.new(0, 0.95, 0)
	local headTargetCF = stemTargetCF * CFrame.new(0, 1.70, 0)
	if stemClone then
		placeOrgan(stemClone, { SOCKETS.BOTTOM }, stemTargetCF)
		if not isPurePlant and baseClone and organMap.Stem ~= organMap.Base then
			local baseMin, baseMax = getBounds(baseClone)
			local sMin, _ = getBounds(stemClone)
			if sMin.Y > baseMax.Y - 0.08 then
				local dropY = (baseMax.Y - 0.12) - sMin.Y
				stemClone:PivotTo(stemClone:GetPivot() + Vector3.new(0, dropY, 0))
			elseif sMin.Y < baseMin.Y + 0.08 and baseMax.Y - baseMin.Y > 0.70 then
				local liftY = (baseMax.Y - 0.16) - sMin.Y
				stemClone:PivotTo(stemClone:GetPivot() + Vector3.new(0, liftY, 0))
			end
		end
		local coreAtt = findAttachmentIn(stemClone, { SOCKETS.CORE })
		if coreAtt then
			coreTargetCF = coreAtt.WorldCFrame
		end
		local limbsAtt = findAttachmentIn(stemClone, { SOCKETS.LIMBS, SOCKETS.CENTER })
		if limbsAtt then
			limbsTargetCF = limbsAtt.WorldCFrame
		end
		local headAtt = findAttachmentIn(stemClone, { SOCKETS.TOP })
		if headAtt then
			headTargetCF = headAtt.WorldCFrame
		end
	end

	-- Mesure du volume Stem + couleur dominante (pour Auto-Fit & colliers ADN sur hybrides)
	local stemMin, stemMax, stemSize, stemCenter = Vector3.zero, Vector3.zero, Vector3.one, Vector3.zero
	local stemColor = Color3.fromRGB(76, 175, 80)
	if stemClone then
		stemMin, stemMax, stemSize, stemCenter = getBounds(stemClone)
		local spPart = stemClone:FindFirstChildWhichIsA("BasePart", true)
		if spPart then
			stemColor = spPart.Color
		end
	end

	-- 3) Core & Limbs sur les sockets de Stem (avec Auto-Fit BBox borné uniquement si espèce différente)
	if clonesBySlot.Core then
		if not isPurePlant and stemClone and organMap.Core ~= organMap.Stem then
			local _, _, cSize = getBounds(clonesBySlot.Core)
			local ratio =
				math.clamp(math.max(stemSize.X, stemSize.Z) / math.max(0.25, math.max(cSize.X, cSize.Z)), 0.84, 1.18)
			if math.abs(ratio - 1.0) > 0.14 then
				clonesBySlot.Core:ScaleTo(clonesBySlot.Core:GetScale() * ratio)
			end
		end
		placeOrgan(clonesBySlot.Core, { SOCKETS.BOTTOM, SOCKETS.CENTER }, coreTargetCF)
		if not isPurePlant and stemClone and organMap.Core ~= organMap.Stem then
			local cMin, _ = getBounds(clonesBySlot.Core)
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
		local cMin, cMax = getBounds(clonesBySlot.Core)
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
			local _, _, lSize = getBounds(clonesBySlot.Limbs)
			local wRatio = math.clamp((torsoSize.Z * 1.15) / math.max(0.35, lSize.Z), 0.85, 1.18)
			if math.abs(wRatio - 1.0) > 0.14 then
				clonesBySlot.Limbs:ScaleTo(clonesBySlot.Limbs:GetScale() * wRatio)
			end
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
		placeOrgan(clonesBySlot.Limbs, { SOCKETS.CENTER, SOCKETS.BOTTOM }, limbsTargetCF)
	end

	-- 4) Head sur Stem.Attach_Top (sans jamais pousser une collerette au-dessus du visage Core)
	local headClone = clonesBySlot.Head
	local hatTargetCF = headTargetCF * CFrame.new(0, 1.55, 0)
	if headClone then
		local coreMin, coreMax, coreSize = Vector3.zero, Vector3.zero, Vector3.one
		if not isPurePlant and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			coreMin, coreMax, coreSize = getBounds(clonesBySlot.Core)
			local _, _, hSize = getBounds(headClone)
			local hRatio = math.clamp((coreSize.Z * 1.12) / math.max(0.35, hSize.Z), 0.84, 1.18)
			if math.abs(hRatio - 1.0) > 0.15 then
				headClone:ScaleTo(headClone:GetScale() * hRatio)
			end
			local _, _, hSizeRaw = getBounds(headClone)
			local minNeckY = coreMin.Y - 0.06
			local maxNeckY = if hSizeRaw.Y < 0.85 then (coreMin.Y + 0.14) else math.max(minNeckY, coreMax.Y - 0.35)
			local clampedY = math.clamp(headTargetCF.Position.Y, minNeckY, maxNeckY)
			headTargetCF = CFrame.new(headTargetCF.Position.X, clampedY, headTargetCF.Position.Z)
				* headTargetCF.Rotation
		end
		placeOrgan(headClone, { SOCKETS.BOTTOM }, headTargetCF)
		if not isPurePlant and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			local hMin, hMax = getBounds(headClone)
			local minWantedMaxY = coreMin.Y + coreSize.Y * 0.35
			if hMin.Y > coreMax.Y - 0.04 then
				local dropY = (coreMax.Y - 0.18) - hMin.Y
				headClone:PivotTo(headClone:GetPivot() + Vector3.new(0, dropY, 0))
			elseif hMax.Y < minWantedMaxY then
				local liftNeed = minWantedMaxY - hMax.Y
				local maxAllowedBottomShift = math.max(0, (coreMax.Y - 0.35) - hMin.Y)
				local safeLift = math.min(liftNeed, maxAllowedBottomShift)
				if safeLift > 0.02 then
					headClone:PivotTo(headClone:GetPivot() + Vector3.new(0, safeLift, 0))
				end
			end
		end
		local hatAtt = findAttachmentIn(headClone, { SOCKETS.HAT, SOCKETS.TOP })
		if hatAtt then
			hatTargetCF = hatAtt.WorldCFrame
		end
	end

	-- 5) Hat calé sur Head.Attach_Hat en pur, et directement ancré sur Organ_Core en hybride
	if clonesBySlot.Hat then
		if not isPurePlant and clonesBySlot.Core then
			local cMin, cMax, cSize, cCenter = getBounds(clonesBySlot.Core)
			if organMap.Hat == "TournesolSkibidi" then
				if organMap.Head ~= "TournesolSkibidi" then
					local eyeY = cMin.Y + cSize.Y * 0.62
					hatTargetCF = CFrame.new(cCenter.X, eyeY, cCenter.Z) * hatTargetCF.Rotation
				end
			elseif organMap.Hat ~= organMap.Head or organMap.Head ~= organMap.Core then
				local targetHatY = cMax.Y - 0.06
				hatTargetCF = CFrame.new(cCenter.X, targetHatY, cCenter.Z) * hatTargetCF.Rotation
			end
		end
		placeOrgan(clonesBySlot.Hat, { SOCKETS.BOTTOM }, hatTargetCF)
		if not isPurePlant and clonesBySlot.Core and organMap.Hat ~= "TournesolSkibidi" then
			if organMap.Hat ~= organMap.Head or organMap.Head ~= organMap.Core then
				local _, cMax = getBounds(clonesBySlot.Core)
				local hatMin = getBounds(clonesBySlot.Hat)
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
			PlantHybridFitter.AddGraftBridgeIfNeeded(stemClone, clonesBySlot.Limbs, "Limbs", stemColor)
		end
		if clonesBySlot.Core and organMap.Core ~= organMap.Stem then
			PlantHybridFitter.AddGraftBridgeIfNeeded(stemClone, clonesBySlot.Core, "Core", stemColor)
		end
		if headClone and clonesBySlot.Core and organMap.Head ~= organMap.Core then
			PlantHybridFitter.AddGraftBridgeIfNeeded(clonesBySlot.Core, headClone, "Head", stemColor)
		end
	end
end

-- Recale précisément la plante assemblée au sol (Y = 0) pour garantir 0 flottement / 0 enfoncement
function PlantHybridFitter.SnapClonesToGround(model: Model, clonesBySlot: { [string]: Model })
	-- Utilise le cache O(1) organe par organe lorsque disponible, sinon repli sur le scan complet
	local minY = math.huge
	local allCached = true
	for _, subModel in pairs(clonesBySlot) do
		if cloneToTemplate[subModel] == nil then
			allCached = false
			break
		end
		local sMin = PlantHybridFitter.GetModelWorldBounds(subModel)
		if sMin.Y < minY then
			minY = sMin.Y
		end
	end
	if not allCached or minY >= math.huge then
		minY = PlantHybridFitter.GetVisualMinMaxY(model, true)
	end

	if minY < math.huge and math.abs(minY) > 0.01 then
		local delta = Vector3.new(0, -minY, 0)
		for _, subModel in pairs(clonesBySlot) do
			subModel:PivotTo(subModel:GetPivot() + delta)
		end
	end
end

return PlantHybridFitter
