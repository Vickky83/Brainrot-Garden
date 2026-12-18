--!strict
--[[
	================================================================================
	PlantRigBuilder.luau — Constructeur de Rig Motor6D 6 Organes & Inspection
	================================================================================
	Rôle dans Brainrot Garden :
	  - Enregistre les vrais pivots locaux `SocketPos_*` des 6 organes après le
	    recalage au sol (`RecordSocketPositions`).
	  - Transforme une plante modulaire assemblée en rig `Motor6D` à 6 organes
	    (`RigModularPlant`) aligné sur l'armature Blender 5.3 :
	      `Root -> Base -> Stem -> Limbs / Core -> Head -> Hat`
	    (`Head` reste enfant de `Core` pour verrouiller les lunettes MLG sans drift).
	  - Respecte la règle critique anti-régression : seul `Root` reste ancré
	    (`Anchored = true`), tous les organes `Organ_*` sont désancrés
	    (`Anchored = false, Massless = true`) pour garder `Motor6D.Active == true`.
	  - Fournit l'outil de diagnostic `InspectModelAlignment` (tests & calibration).
	================================================================================
]]

local PlantSocketProfiles = require(script.Parent:WaitForChild("PlantSocketProfiles"))
local PlantHybridFitter = require(script.Parent:WaitForChild("PlantHybridFitter"))

local SOCKETS = PlantSocketProfiles.SOCKET_NAMES
local findAttachmentIn = PlantSocketProfiles.FindAttachmentIn

local PlantRigBuilder = {}

-- Ancres canoniques de repli des 6 joints Motor6D (en studs, Y = 0 au sol)
PlantRigBuilder.RIG_JOINT_HEIGHTS = {
	Base = 0.0,
	Stem = 1.0,
	Limbs = 1.79,
	Core = 3.0,
	Head = 2.4,
	Hat = 3.65,
} :: { [string]: number }

-- Hiérarchie unifiée avec l'Armature Blender 5.3 : Head est enfant de Core pour que
-- les lunettes MLG & accessoires de visage suivent à 100 % sans jamais glisser.
PlantRigBuilder.RIG_PARENTS = {
	Base = "Root",
	Stem = "Base",
	Limbs = "Stem",
	Core = "Stem",
	Head = "Core",
	Hat = "Head",
} :: { [string]: string }

-- Enregistre les vrais pivots de sockets locaux (après recalage `minY = 0`) pour `RigModularPlant`
function PlantRigBuilder.RecordSocketPositions(model: Model, clonesBySlot: { [string]: Model }, isPurePlant: boolean)
	local modelPivot = model:GetPivot()
	local function recordSocketPos(slotKey: string, worldPos: Vector3)
		model:SetAttribute("SocketPos_" .. slotKey, modelPivot:PointToObjectSpace(worldPos))
	end

	if clonesBySlot.Base then
		local bBot = findAttachmentIn(clonesBySlot.Base, { SOCKETS.BOTTOM })
		recordSocketPos("Base", if bBot then bBot.WorldPosition else modelPivot.Position)
	end

	if clonesBySlot.Stem then
		local sBot = findAttachmentIn(clonesBySlot.Stem, { SOCKETS.BOTTOM })
		if sBot then
			recordSocketPos("Stem", sBot.WorldPosition)
		end
		local lAtt = findAttachmentIn(clonesBySlot.Stem, { SOCKETS.LIMBS, SOCKETS.CENTER })
		if lAtt and clonesBySlot.Limbs then
			local _, _, _, lCent = PlantHybridFitter.GetModelWorldBounds(clonesBySlot.Limbs)
			recordSocketPos("Limbs", if isPurePlant then lAtt.WorldPosition else lCent)
		end
		local cAtt = findAttachmentIn(clonesBySlot.Stem, { SOCKETS.CORE })
		if cAtt then
			recordSocketPos("Core", cAtt.WorldPosition)
		end
	end

	if clonesBySlot.Head then
		local hBot = findAttachmentIn(clonesBySlot.Head, { SOCKETS.BOTTOM })
		if hBot then
			recordSocketPos("Head", hBot.WorldPosition)
		end
		if isPurePlant then
			local hatA = findAttachmentIn(clonesBySlot.Head, { SOCKETS.HAT, SOCKETS.TOP })
			if hatA then
				recordSocketPos("Hat", hatA.WorldPosition)
			end
		elseif clonesBySlot.Hat then
			-- Sur hybride, Hat peut avoir été recalé verticalement : on enregistre son vrai pivot Attach_Bottom
			local hatBot = findAttachmentIn(clonesBySlot.Hat, { SOCKETS.BOTTOM })
			if hatBot then
				recordSocketPos("Hat", hatBot.WorldPosition)
			else
				local hatA = findAttachmentIn(clonesBySlot.Head, { SOCKETS.HAT, SOCKETS.TOP })
				if hatA then
					recordSocketPos("Hat", hatA.WorldPosition)
				end
			end
		end
	end
end

-- Transforme une plante modulaire assemblée en rig Motor6D à 6 organes
function PlantRigBuilder.RigModularPlant(model: Model): boolean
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
	for _, slotKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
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
	for _, slotKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
		local childPart = organPrimary[slotKey]
		local parentKey = PlantRigBuilder.RIG_PARENTS[slotKey] or "Root"
		local parentPart = organPrimary[parentKey] or root
		if childPart and parentPart then
			local attrPos = model:GetAttribute("SocketPos_" .. slotKey)
			local jointLocalPos = if typeof(attrPos) == "Vector3"
				then attrPos
				else Vector3.new(0, PlantRigBuilder.RIG_JOINT_HEIGHTS[slotKey] or 0, 0)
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

-- Mesure la boîte englobante locale et les sockets d'une plante assemblée (tests & calibration)
function PlantRigBuilder.InspectModelAlignment(model: Model): { [string]: any }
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

	local muzzleAtt = findAttachmentIn(model, { SOCKETS.MUZZLE })
	local muzzleLocal = if muzzleAtt then pivot:PointToObjectSpace(muzzleAtt.WorldPosition) else nil

	local organCount = 0
	for _, slotKey in ipairs(PlantSocketProfiles.ORGAN_ORDER) do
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

return PlantRigBuilder
