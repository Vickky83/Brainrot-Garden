--!strict
-- Registre des modèles 3D (ReplicatedStorage.Assets) et effets visuels non destructifs

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioConfig = require(Shared:WaitForChild("AudioConfig")) :: any
local GameConfig = require(Shared:WaitForChild("GameConfig")) :: any
local PlantAssembler = require(Shared:WaitForChild("PlantAssembler")) :: any

export type DNA = {
	Degats: number,
	Cadence: number,
	Vitalite: number,
	Rendement: number,
	Element: string,
	TraitSpecial: string,
}

local AssetRegistry = {}

-- Registre audio synchronisé avec AudioConfig (conserve WeedScream pour rétro-compatibilité)
AssetRegistry.Audio = {
	WeedScream = "rbxassetid://9125652432",
	Sounds = AudioConfig.Sounds,
	GetSoundAssetId = function(key: string): string?
		local spec = AudioConfig.GetSound(key)
		return if spec then spec.assetId else nil
	end,
	GetAllAudioIds = function(): { string }
		return AudioConfig.GetAllAssetIds()
	end,
}

local ASSET_FOLDERS = {
	Plants = "Plants",
	PlantParts = "PlantParts",
	Zombies = "Zombies",
	Weeds = "Weeds",
	Props = "Props",
}

local function getAssetsFolder(): Folder?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets and assets:IsA("Folder") then
		return assets
	end
	return nil
end

local function findAssetTemplate(category: string, assetId: string): Model?
	local assets = getAssetsFolder()
	if not assets then
		return nil
	end
	local folderName = ASSET_FOLDERS[category] or category
	local categoryFolder = assets:FindFirstChild(folderName)
	if not categoryFolder then
		return nil
	end
	local found = categoryFolder:FindFirstChild(assetId)
	if found and found:IsA("Model") then
		return found
	end
	return nil
end

local function createPart(
	name: string,
	size: Vector3,
	color: Color3,
	material: Enum.Material,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.Shape = shape or Enum.PartType.Block
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = true
	part.CanTouch = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if
		name == "Root"
		or name == "RootPart"
		or name == "FrontShield"
		or name == "GlitchBit_1"
		or name == "GlitchBit_2"
		or name == "SummonerOrb"
	then
		part.CastShadow = false
	end
	return part
end

local function buildFallbackPlant(plantId: string): Model
	local cfg = GameConfig.PLANTS[plantId]
	local accent: Color3 = if cfg and cfg.accentColor then cfg.accentColor else Color3.fromRGB(90, 220, 90)

	local model = Instance.new("Model")
	model.Name = plantId

	local root = createPart("Root", Vector3.new(1.5, 0.5, 1.5), accent, Enum.Material.SmoothPlastic)
	root.Transparency = 1
	root.CFrame = CFrame.new(0, 0.25, 0)
	root.PivotOffset = CFrame.new(0, -0.25, 0)
	root.Parent = model

	local base = createPart(
		"Base",
		Vector3.new(0.8, 3.2, 3.2),
		Color3.fromRGB(125, 85, 55),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Cylinder
	)
	base.CFrame = CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.rad(90))
	base.Parent = model

	local stem =
		createPart("Stem", Vector3.new(0.8, 2.2, 0.8), Color3.fromRGB(65, 165, 60), Enum.Material.SmoothPlastic)
	stem.CFrame = CFrame.new(0, 1.8, 0)
	stem.Parent = model

	local head = createPart("Head", Vector3.new(2.2, 2.0, 2.2), accent, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	head.CFrame = CFrame.new(0.15, 3.2, 0)
	head.Parent = model

	local muzzle = Instance.new("Attachment")
	muzzle.Name = "Muzzle"
	muzzle.Position = Vector3.new(1.2, 0, 0)
	muzzle.Parent = head

	model.PrimaryPart = root
	return model
end

local function buildFallbackZombie(zombieId: string): Model
	local cfg = GameConfig.ZOMBIES[zombieId]
	local accent: Color3 = if cfg and cfg.accentColor then cfg.accentColor else Color3.fromRGB(115, 175, 105)
	local scale = if zombieId == "ZombieBoss" then 1.65 elseif zombieId == "ZombieMini" then 0.62 else 1.0

	local model = Instance.new("Model")
	model.Name = zombieId

	local root = createPart("Root", Vector3.new(1.5, 0.5, 1.5), accent, Enum.Material.SmoothPlastic)
	root.Transparency = 1
	root.CFrame = CFrame.new(0, 0.25, 0)
	root.PivotOffset = CFrame.new(0, -0.25, 0)
	root.Parent = model

	local body =
		createPart("Torso", Vector3.new(1.8 * scale, 3.0 * scale, 1.4 * scale), accent, Enum.Material.SmoothPlastic)
	body.CFrame = CFrame.new(0, 1.5 * scale, 0)
	body.Parent = model

	local head = createPart(
		"Head",
		Vector3.new(1.4 * scale, 1.4 * scale, 1.4 * scale),
		Color3.fromRGB(130, 190, 115),
		Enum.Material.SmoothPlastic
	)
	head.CFrame = CFrame.new(0, 3.7 * scale, 0)
	head.Parent = model

	if zombieId == "ZombieCone" then
		local cone =
			createPart("Cone", Vector3.new(1.4, 1.5, 1.4), Color3.fromRGB(245, 145, 45), Enum.Material.SmoothPlastic)
		cone.CFrame = CFrame.new(0, 5.05, 0)
		cone.Parent = model
	elseif zombieId == "ZombieConeTriple" then
		for idx = 1, 3 do
			local w = 1.55 - (idx - 1) * 0.24
			local col = if idx == 3 then Color3.fromRGB(255, 205, 55) else Color3.fromRGB(255, 120, 30)
			local cone = createPart("Cone_" .. tostring(idx), Vector3.new(w, 1.1, w), col, Enum.Material.SmoothPlastic)
			cone.CFrame = CFrame.new(0, 4.7 + (idx - 1) * 0.9, 0)
			cone.Parent = model
		end
	elseif zombieId == "ZombieBouclier" then
		local shield =
			createPart("FrontShield", Vector3.new(0.45, 3.0, 2.3), Color3.fromRGB(80, 215, 255), Enum.Material.Neon)
		shield.Transparency = 0.25
		shield.CFrame = CFrame.new(-1.35, 1.85, 0)
		shield.Parent = model
	elseif zombieId == "ZombieVRGlitch" then
		local visor =
			createPart("VRVisor", Vector3.new(0.45, 0.72, 1.6), Color3.fromRGB(255, 55, 195), Enum.Material.Neon)
		visor.CFrame = CFrame.new(-0.82, 3.8, 0)
		visor.Parent = model
		local bit1 =
			createPart("GlitchBit_1", Vector3.new(0.42, 0.42, 0.42), Color3.fromRGB(95, 245, 255), Enum.Material.Neon)
		bit1.CFrame = CFrame.new(0.55, 4.8, -0.9)
		bit1.Parent = model
		local bit2 =
			createPart("GlitchBit_2", Vector3.new(0.36, 0.36, 0.36), Color3.fromRGB(255, 75, 215), Enum.Material.Neon)
		bit2.CFrame = CFrame.new(-0.45, 5.0, 0.9)
		bit2.Parent = model
	elseif zombieId == "ZombieInvoqueur" then
		local hood =
			createPart("Hood", Vector3.new(1.75, 0.95, 1.75), Color3.fromRGB(85, 35, 145), Enum.Material.SmoothPlastic)
		hood.CFrame = CFrame.new(0, 4.4, 0)
		hood.Parent = model
		local orb =
			createPart("SummonerOrb", Vector3.new(0.9, 0.9, 0.9), Color3.fromRGB(185, 85, 255), Enum.Material.Neon)
		orb.Shape = Enum.PartType.Ball
		orb.CFrame = CFrame.new(0, 5.5, 0)
		orb.Parent = model
	elseif zombieId == "ZombieTresor" then
		local pack =
			createPart("TreasurePack", Vector3.new(1.2, 1.9, 1.85), Color3.fromRGB(255, 195, 40), Enum.Material.Metal)
		pack.CFrame = CFrame.new(1.2, 1.9, 0)
		pack.Parent = model
		local crown =
			createPart("TreasureCrown", Vector3.new(1.3, 0.65, 1.3), Color3.fromRGB(255, 230, 80), Enum.Material.Neon)
		crown.CFrame = CFrame.new(0, 4.8, 0)
		crown.Parent = model
	end

	model.PrimaryPart = root
	return model
end

local function buildFallbackWeed(weedId: string): Model
	local cfg = GameConfig.WEED_TYPES[weedId]
	local color: Color3 = if cfg and cfg.color then cfg.color else Color3.fromRGB(120, 200, 75)

	local model = Instance.new("Model")
	model.Name = weedId

	local root = createPart("Root", Vector3.new(2.2, 0.5, 2.2), Color3.fromRGB(70, 115, 50), Enum.Material.Grass)
	root.Transparency = 1
	root.CFrame = CFrame.new(0, 0.25, 0)
	root.PivotOffset = CFrame.new(0, -0.25, 0)
	root.Parent = model

	for i = 1, 3 do
		local blade = createPart("Blade" .. tostring(i), Vector3.new(0.6, 2.0, 0.6), color, Enum.Material.Grass)
		local angle = math.rad((i - 1) * 120)
		blade.CFrame = CFrame.new(math.cos(angle) * 0.5, 1.2, math.sin(angle) * 0.5)
			* CFrame.Angles(0, angle, math.rad(14))
		blade.Parent = model
	end

	model.PrimaryPart = root
	return model
end

local function attachOverlayOrb(
	model: Model,
	name: string,
	worldPos: Vector3,
	color: Color3,
	size: number,
	addLight: boolean
)
	local primary = model.PrimaryPart
	local shouldAnchor = if primary then primary.Anchored else true

	local orb = Instance.new("Part")
	orb.Name = name
	orb.Shape = Enum.PartType.Ball
	orb.Material = Enum.Material.Neon
	orb.Color = color
	orb.Size = Vector3.new(size, size, size)
	orb.CFrame = CFrame.new(worldPos)
	orb.Anchored = shouldAnchor
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	orb.Massless = true

	if addLight then
		local light = Instance.new("PointLight")
		light.Color = color
		light.Brightness = 1.4
		light.Range = 8
		light.Parent = orb
	end

	orb.Parent = model

	if not shouldAnchor and primary then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = primary
		weld.Part1 = orb
		weld.Parent = orb
	end
end

local function removeExistingOverlays(model: Model, prefix: string)
	for _, child in ipairs(model:GetChildren()) do
		if string.sub(child.Name, 1, #prefix) == prefix then
			child:Destroy()
		end
	end
end

function AssetRegistry.NormalizeModel(model: Model): Model
	local hasHumanoid = model:FindFirstChildOfClass("Humanoid") ~= nil
	local isMotor6DRigged = model:GetAttribute("IsMotor6DRigged") == true
		or (model:FindFirstChild("Root") ~= nil and model:FindFirstChildWhichIsA("Motor6D", true) ~= nil)
	-- Détecte les modèles zombies/boss riggés avec une vraie Armature d'os Blender (Étape 35 + M1)
	local isArmatureRigged = model:GetAttribute("IsArmatureRigged") == true
		or model:FindFirstChildWhichIsA("Bone", true) ~= nil
	if isMotor6DRigged and model:GetAttribute("IsMotor6DRigged") ~= true then
		model:SetAttribute("IsMotor6DRigged", true)
	end
	if isArmatureRigged and model:GetAttribute("IsArmatureRigged") ~= true then
		model:SetAttribute("IsArmatureRigged", true)
	end

	-- Assure un PrimaryPart valide sans modifier les maillages existants
	if not model.PrimaryPart then
		local preferredNames = { "PrimaryPart", "HumanoidRootPart", "RootPart", "Root", "Base" }
		local chosen: BasePart? = nil

		for _, name in ipairs(preferredNames) do
			local candidate = model:FindFirstChild(name, true)
			if candidate and candidate:IsA("BasePart") then
				chosen = candidate
				break
			end
		end

		if not chosen then
			local largestVolume = -1
			for _, desc in ipairs(model:GetDescendants()) do
				if desc:IsA("BasePart") then
					local vol = desc.Size.X * desc.Size.Y * desc.Size.Z
					if vol > largestVolume then
						largestVolume = vol
						chosen = desc
					end
				end
			end
		end

		if chosen then
			model.PrimaryPart = chosen
		end
	end

	-- Recense les joints existants pour éviter de dupliquer des WeldConstraints sur un rig Armature
	local connectedParts: { [BasePart]: boolean } = {}
	local chestBone: Bone? = nil
	local headBone: Bone? = nil
	local pelvisBone: Bone? = nil
	local lowerArmRBone: Bone? = nil
	local lowerArmLBone: Bone? = nil
	local footLBone: Bone? = nil
	local footRBone: Bone? = nil
	local torsoAnchorPart: BasePart? = nil
	if isArmatureRigged then
		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("JointInstance") or desc:IsA("WeldConstraint") then
				if desc.Part0 then
					connectedParts[desc.Part0] = true
				end
				if desc.Part1 then
					connectedParts[desc.Part1] = true
				end
			elseif desc:IsA("RigidConstraint") then
				local p0 = if desc.Attachment0 then desc.Attachment0:FindFirstAncestorWhichIsA("BasePart") else nil
				local p1 = if desc.Attachment1 then desc.Attachment1:FindFirstAncestorWhichIsA("BasePart") else nil
				if p0 then
					connectedParts[p0] = true
				end
				if p1 then
					connectedParts[p1] = true
				end
			elseif desc:IsA("Bone") then
				if desc.Name == "Chest" or desc.Name == "UpperTorso" then
					if not chestBone or desc.Name == "Chest" then
						chestBone = desc
					end
				elseif desc.Name == "Head" or desc.Name == "Hat" then
					if not headBone or desc.Name == "Head" then
						headBone = desc
					end
				elseif desc.Name == "Pelvis" then
					pelvisBone = desc
				elseif desc.Name == "LowerArm.R" or desc.Name == "RightLowerArm" then
					if not lowerArmRBone or desc.Name == "LowerArm.R" then
						lowerArmRBone = desc
					end
				elseif desc.Name == "LowerArm.L" or desc.Name == "LeftLowerArm" then
					if not lowerArmLBone or desc.Name == "LowerArm.L" then
						lowerArmLBone = desc
					end
				elseif desc.Name == "Foot.L" or desc.Name == "LeftFoot" then
					if not footLBone or desc.Name == "Foot.L" then
						footLBone = desc
					end
				elseif desc.Name == "Foot.R" or desc.Name == "RightFoot" then
					if not footRBone or desc.Name == "Foot.R" then
						footRBone = desc
					end
				end
			elseif
				desc:IsA("BasePart")
				and (
					desc.Name == "UpperTorso"
					or desc.Name == "Chest"
					or desc.Name == "Mesh_Body"
					or desc.Name == "Mesh_Torso"
					or desc.Name == "Torso"
				)
			then
				if not torsoAnchorPart or desc.Name == "UpperTorso" or desc.Name == "Chest" then
					torsoAnchorPart = desc
				end
			end
		end
	end

	local primaryPart = model.PrimaryPart
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CanCollide = false
			desc.CanTouch = false
			if
				desc.Name == "Root"
				or desc.Name == "RootPart"
				or desc.Transparency >= 0.99
				or string.sub(desc.Name, 1, 12) == "GraftBridge_"
				or string.sub(desc.Name, 1, 10) == "_Mutation"
				or desc.Name == "Hat"
				or (desc.Parent ~= nil and desc.Parent.Name == "Organ_Hat")
			then
				desc.CastShadow = false
			end
			if isMotor6DRigged or isArmatureRigged then
				local isRootPart = (desc == primaryPart or (desc.Parent == model and desc.Name == "Root"))
				desc.Anchored = isRootPart
				if not isRootPart then
					desc.Massless = true
					-- Sur un modèle Armature, relie les équipements (Equip_VaultPole / Equip_Jackhammer -> LowerArm.R ; Equip_MirrorShield / FrontShield -> LowerArm.L ; Equip_PotHat -> Head ; Equip_RollerSkates_L/R -> Foot.L/R ; Equip_SmokeBelt -> Pelvis ; autres Equip_* -> Chest)
					if isArmatureRigged and primaryPart and not connectedParts[desc] then
						local isHandEquipR = desc.Name == "Equip_VaultPole" or desc.Name == "Equip_Jackhammer"
						local isHandEquipL = desc.Name == "Equip_MirrorShield" or desc.Name == "FrontShield"
						local isHandEquip = isHandEquipR or isHandEquipL
						local isHeadEquip = desc.Name == "Equip_PotHat"
						local isFootLEquip = desc.Name == "Equip_RollerSkates_L"
						local isFootREquip = desc.Name == "Equip_RollerSkates_R"
						local isPelvisEquip = desc.Name == "Equip_RollerSkates" or desc.Name == "Equip_SmokeBelt"
						local isChestEquip = not isHandEquipR
							and not isHandEquipL
							and not isHeadEquip
							and not isFootLEquip
							and not isFootREquip
							and not isPelvisEquip
							and string.sub(desc.Name, 1, 6) == "Equip_"
						local targetBone: Bone? = if isHandEquipR
							then (lowerArmRBone or chestBone)
							elseif isHandEquipL then (lowerArmLBone or chestBone)
							elseif isHeadEquip then (headBone or chestBone)
							elseif isFootLEquip then (footLBone or pelvisBone or chestBone)
							elseif isFootREquip then (footRBone or pelvisBone or chestBone)
							elseif isPelvisEquip then (pelvisBone or chestBone)
							elseif isChestEquip then chestBone
							else nil
						if targetBone then
							local mountAtt = desc:FindFirstChild("EquipMountAttachment")
								or desc:FindFirstChild("ChestMountAttachment")
							local att: Attachment
							if mountAtt and mountAtt:IsA("Attachment") then
								att = mountAtt
							else
								att = Instance.new("Attachment")
								att.Name = if isHandEquip then "HandMountAttachment" else "ChestMountAttachment"
								att.Parent = desc
							end
							att.WorldCFrame = targetBone.WorldCFrame
							local rc = Instance.new("RigidConstraint")
							rc.Name = "EquipRigConstraint"
							rc.Attachment0 = targetBone
							rc.Attachment1 = att
							rc.Parent = desc
							connectedParts[desc] = true
						else
							local weld = Instance.new("WeldConstraint")
							weld.Name = if (isChestEquip or isHandEquip) and torsoAnchorPart
								then "EquipTorsoWeld"
								else "RootRigWeld"
							weld.Part0 = if (isChestEquip or isHandEquip) and torsoAnchorPart
								then torsoAnchorPart
								else primaryPart
							weld.Part1 = desc
							weld.Parent = desc
							connectedParts[desc] = true
						end
					end
				end
			elseif not hasHumanoid then
				desc.Anchored = true
			end
		end
	end

	-- Place le pivot au centre-bas uniquement si aucun Root / RootPart calibré ou rig Armature n'est déjà présent
	local primaryName = if model.PrimaryPart then model.PrimaryPart.Name else ""
	if not isArmatureRigged and primaryName ~= "Root" and primaryName ~= "RootPart" then
		local cf, size = model:GetBoundingBox()
		if size.Magnitude > 0 then
			local bottomCenter = Vector3.new(cf.Position.X, cf.Position.Y - size.Y * 0.5, cf.Position.Z)
			model.WorldPivot = CFrame.new(bottomCenter) * (cf - cf.Position)
		end
	end

	return model
end

-- Applique les attributs génétiques et de catégorie esthétique (sans socle au sol `_CategorySocle` :
-- toutes les plantes reposent directement sur la pelouse ; purge défensive des anciens overlays conservée)
function AssetRegistry.ApplyGeneVisuals(model: Model, dna: DNA?, _rarity: string?, category: string?)
	removeExistingOverlays(model, "_Gene")
	removeExistingOverlays(model, "_Category")

	local elem = if dna and type(dna.Element) == "string" and dna.Element ~= "" then dna.Element else "Neutre"
	local trait = if dna
			and type(dna.TraitSpecial) == "string"
			and dna.TraitSpecial ~= ""
		then dna.TraitSpecial
		else "Aucun"

	if dna then
		model:SetAttribute("Element", elem)
		model:SetAttribute("TraitSpecial", trait)
	end

	local attrCat = model:GetAttribute("Category")
	if type(category) == "string" and category ~= "" then
		model:SetAttribute("Category", category)
	elseif type(attrCat) ~= "string" or attrCat == "" then
		model:SetAttribute("Category", "BrainrotCore")
	end
end

-- Spec d'attache par mutation dans le repère RootPart du zombie (-X = avant, +X = dos, +Y = haut depuis les pieds, hauteur réf. 4.4 st)
local MUTATION_ACCESSORY_SPECS: { [string]: { offset: Vector3, scale: number } } = {
	Carapace = { offset = Vector3.new(0.55, 2.25, 0), scale = 0.62 },
	SurchargeBrainrot = { offset = Vector3.new(-0.12, 4.30, 0), scale = 0.62 },
	Regenerant = { offset = Vector3.new(0.50, 2.15, 0), scale = 0.78 },
	Ignifuge = { offset = Vector3.new(-0.08, 2.80, 0), scale = 0.56 },
	Antigivre = { offset = Vector3.new(-0.12, 2.95, 0), scale = 0.56 },
	Sauteur = { offset = Vector3.new(0.58, 2.28, 0), scale = 0.68 },
}

local function computeVisibleZombieHeightAndFoot(model: Model, anchorPart: BasePart?): (number, CFrame)
	local rootRot = if anchorPart then (anchorPart.CFrame - anchorPart.CFrame.Position) else CFrame.identity
	local minY = math.huge
	local maxY = -math.huge
	local sumX, sumZ, visCount = 0, 0, 0
	for _, desc in ipairs(model:GetDescendants()) do
		if
			desc:IsA("BasePart")
			and desc.Transparency < 0.9
			and desc.Name ~= "RootPart"
			and not desc.Name:match("^_Mutation")
		then
			local halfY = desc.Size.Y * 0.5
			minY = math.min(minY, desc.Position.Y - halfY)
			maxY = math.max(maxY, desc.Position.Y + halfY)
			sumX += desc.Position.X
			sumZ += desc.Position.Z
			visCount += 1
		end
	end
	if visCount > 0 and maxY > minY then
		local footPos = if anchorPart and model:GetAttribute("IsArmatureRigged") == true
			then Vector3.new(anchorPart.Position.X, minY, anchorPart.Position.Z)
			else Vector3.new(sumX / visCount, minY, sumZ / visCount)
		return math.max(1.5, maxY - minY), CFrame.new(footPos) * rootRot
	end
	local cf, size = model:GetBoundingBox()
	return math.max(1.5, size.Y), CFrame.new(cf.Position.X, cf.Position.Y - size.Y * 0.5, cf.Position.Z) * rootRot
end

function AssetRegistry.ApplyZombieMutationVisuals(model: Model, mutations: { string }?)
	removeExistingOverlays(model, "_Mutation")

	if not mutations or #mutations == 0 then
		return
	end

	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	local accFolder = if assetsFolder then assetsFolder:FindFirstChild("MutationAccessories") else nil
	local anchorPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	local visHeight, footOrigin = computeVisibleZombieHeightAndFoot(model, anchorPart)
	local bodyScale = math.clamp(visHeight / 4.40, 0.55, 2.4)

	local hasCarapace = table.find(mutations, "Carapace") ~= nil
	local attached3DCount = 0
	local fallbackColors: { Color3 } = {}

	for _, mutationId in ipairs(mutations) do
		local tpl = if accFolder then accFolder:FindFirstChild(mutationId) else nil
		if tpl and tpl:IsA("BasePart") and tpl:GetAttribute("IsCustomBlenderAsset") == true and anchorPart then
			local spec = MUTATION_ACCESSORY_SPECS[mutationId] or { offset = Vector3.new(0.55, 2.25, 0), scale = 0.65 }
			local acc = tpl:Clone()
			acc.Name = "_MutationAcc_" .. mutationId
			acc.Size = tpl.Size * (spec.scale * bodyScale)
			acc.Anchored = false
			acc.Massless = true
			acc.CanCollide = false
			acc.CanQuery = false
			acc.CanTouch = false
			acc.CastShadow = false

			local localOff = spec.offset
			if hasCarapace and (mutationId == "Regenerant" or mutationId == "Sauteur") then
				localOff = localOff + Vector3.new(0.45, 0, 0)
			end
			-- Compense le flip glTF (+X/-X) par rotation 180° Y afin que l'accessoire s'aligne avec la face -X du zombie
			acc.CFrame = footOrigin * CFrame.new(localOff * bodyScale) * CFrame.Angles(0, math.pi, 0)
			acc.Parent = model

			local weld = Instance.new("WeldConstraint")
			weld.Name = "_MutationWeld_" .. mutationId
			weld.Part0 = anchorPart
			weld.Part1 = acc
			weld.Parent = acc
			attached3DCount += 1
		else
			local cfg = GameConfig.ZOMBIE_MUTATIONS[mutationId]
			table.insert(fallbackColors, if cfg and cfg.color then cfg.color else Color3.fromRGB(215, 75, 255))
		end
	end

	-- Si tous les accessoires 3D Blender sont montés, on évite le spam Highlight (limite moteur 31) & sphères Neon!
	if attached3DCount > 0 and #fallbackColors == 0 then
		return
	end

	if #fallbackColors == 0 then
		return
	end

	-- Repli léger sans Highlight (préserve la limite globale de <= 5 Highlights pour Boss & Capsules)
	local cf, size = model:GetBoundingBox()
	local topY = cf.Position.Y + size.Y * 0.5 + 0.7
	local count = #fallbackColors

	for i, color in ipairs(fallbackColors) do
		local offsetX = 0
		local offsetZ = 0
		if count > 1 then
			local angle = ((i - 1) / count) * math.pi * 2
			offsetX = math.cos(angle) * 0.85
			offsetZ = math.sin(angle) * 0.85
		end
		local orbPos = Vector3.new(cf.Position.X + offsetX, topY, cf.Position.Z + offsetZ)
		attachOverlayOrb(model, "_MutationOrb" .. tostring(i), orbPos, color, 0.5, i == 1)
	end
end

local function finalizeClonedPlant(
	model: Model,
	plantId: string,
	dna: DNA?,
	rarity: string?,
	category: string?,
	organs: { [string]: string }?
): Model
	AssetRegistry.NormalizeModel(model)
	model:SetAttribute("Category", if type(category) == "string" and category ~= "" then category else "BrainrotCore")
	local organKeys = { "Base", "Stem", "Core", "Head", "Limbs", "Hat" }
	for _, organKey in ipairs(organKeys) do
		local sourceSpecies = if type(organs) == "table"
				and type(organs[organKey]) == "string"
				and organs[organKey] ~= ""
			then organs[organKey]
			else plantId
		model:SetAttribute("Organ_" .. organKey, sourceSpecies)
	end
	AssetRegistry.ApplyGeneVisuals(model, dna, rarity, category)
	return model
end

function AssetRegistry.ClonePlant(
	plantId: string,
	dna: DNA?,
	rarity: string?,
	category: string?,
	organs: { [string]: string }?
): Model
	local modularModel = PlantAssembler.AssemblePlant(plantId, organs, {
		forceModular = false,
		category = category,
		dna = dna,
	})
	if modularModel then
		return finalizeClonedPlant(modularModel, plantId, dna, rarity, category, organs)
	end

	local template = findAssetTemplate("Plants", plantId)
	local model = if template then template:Clone() else buildFallbackPlant(plantId)
	return finalizeClonedPlant(model, plantId, dna, rarity, category, organs)
end

-- Force l'assemblage modulaire (même sur kits Default) pour tests et aperçus 3D
function AssetRegistry.CloneModularPlant(
	plantId: string,
	dna: DNA?,
	rarity: string?,
	category: string?,
	organs: { [string]: string }?
): Model
	local modularModel = PlantAssembler.AssemblePlant(plantId, organs, {
		forceModular = true,
		category = category,
		dna = dna,
	})
	if modularModel then
		return finalizeClonedPlant(modularModel, plantId, dna, rarity, category, organs)
	end

	local template = findAssetTemplate("Plants", plantId)
	local model = if template then template:Clone() else buildFallbackPlant(plantId)
	return finalizeClonedPlant(model, plantId, dna, rarity, category, organs)
end

function AssetRegistry.CloneZombie(zombieId: string, mutations: { string }?, scaleOverride: number?): Model
	local template = findAssetTemplate("Zombies", zombieId)
	local model = if template then template:Clone() else buildFallbackZombie(zombieId)
	AssetRegistry.NormalizeModel(model)
	if type(scaleOverride) == "number" and scaleOverride > 0 and scaleOverride ~= 1 then
		model:ScaleTo(model:GetScale() * scaleOverride)
	end
	AssetRegistry.ApplyZombieMutationVisuals(model, mutations)
	return model
end

function AssetRegistry.CloneWeed(weedId: string): Model
	local resolvedId = if type(GameConfig.WEED_LEGACY_ALIASES) == "table"
			and type(GameConfig.WEED_LEGACY_ALIASES[weedId]) == "string"
		then GameConfig.WEED_LEGACY_ALIASES[weedId]
		else weedId
	local assets = getAssetsFolder()
	local weedsFolder = if assets then assets:FindFirstChild("Weeds") else nil
	local rawFound = if weedsFolder
		then (weedsFolder:FindFirstChild(resolvedId) or weedsFolder:FindFirstChild(weedId))
		else nil
	local model: Model
	if rawFound and rawFound:IsA("Model") then
		model = rawFound:Clone()
	elseif rawFound and rawFound:IsA("BasePart") then
		model = Instance.new("Model")
		model.Name = resolvedId
		local clonedPart = rawFound:Clone()
		clonedPart.Parent = model
		model.PrimaryPart = clonedPart
	else
		model = buildFallbackWeed(resolvedId)
	end
	AssetRegistry.NormalizeModel(model)
	return model
end

function AssetRegistry.GetFireSocketWorldPosition(model: Model, socketTag: string?, fallbackCFrame: CFrame): Vector3
	if type(socketTag) == "string" and socketTag ~= "" then
		local exactAtt = model:FindFirstChild(socketTag, true)
		if exactAtt and exactAtt:IsA("Attachment") then
			return exactAtt.WorldPosition
		end
	end
	return AssetRegistry.GetMuzzleWorldPosition(model, fallbackCFrame)
end

function AssetRegistry.GetMuzzleWorldPosition(model: Model, fallbackCFrame: CFrame): Vector3
	local attachmentNames = { "Muzzle", "MuzzleAttachment", "Canon", "ShootPoint", "Mouth" }
	for _, name in ipairs(attachmentNames) do
		local att = model:FindFirstChild(name, true)
		if att and att:IsA("Attachment") then
			return att.WorldPosition
		end
	end

	local partNames = { "Muzzle", "Canon", "Barrel", "Head" }
	for _, name in ipairs(partNames) do
		local part = model:FindFirstChild(name, true)
		if part and part:IsA("BasePart") then
			return part.Position
		end
	end

	return fallbackCFrame:PointToWorldSpace(Vector3.new(2, 2.5, 0))
end

return AssetRegistry
