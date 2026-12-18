--!strict
--[[
	WorldBuilder.luau
	Idempotently constructs ReplicatedStorage infrastructure (Remotes, Inputs, Assets),
	environment settings, the central Hub, and 20 persistent player plots in Workspace.GameWorld.
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(SharedFolder:WaitForChild("GameConfig") :: any) :: any
local AssetRegistry = require(SharedFolder:WaitForChild("AssetRegistry") :: any) :: any

local WorldBuilder = {}

local REMOTE_NAMES: { string } = {
	"PlantSeed",
	"UprootPlant",
	"MovePlant",
	"HarvestPlot",
	"BuyParcelTier",
	"UnlockPlant",
	"BuyShopOffer",
	"UseGardenTool",
	"ClaimQuestReward",
	"ClaimDailyLogin",
	"TriggerRebirth",
	"ClaimOfflineHarvest",
	"MutateGene",
	"ExtractGene",
	"HybridizeSeeds",
	"GraftOrgan",
	"ManageCustomSeed",
	"InspectPlant",
	"UpgradePlacedPlant",
	"StartWave",
	"RestartPlot",
	"TriggerJuiceBoost",
	"ClaimBossChest",
	"ToggleAutoWave",
	"RequestLeaderboard",
	"LeaderboardUpdate",
	"StealArenaAction",
	"TeleportRequest",
	"TutorialAction",
	"UpdateSettings",
	"GameStateUpdate",
	"VisualFX",
}

local SLOT_KEYCODES: { Enum.KeyCode } = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
}

local PLANT_DEFS = {
	{
		id = "TournesolSkibidi",
		isShooter = false,
		primaryColor = Color3.fromRGB(255, 214, 51),
		secondaryColor = Color3.fromRGB(92, 64, 34),
		stemColor = Color3.fromRGB(64, 176, 68),
		accentColor = Color3.fromRGB(255, 245, 130),
		scale = 1.0,
	},
	{
		id = "PistoSigma",
		isShooter = true,
		primaryColor = Color3.fromRGB(74, 210, 82),
		secondaryColor = Color3.fromRGB(45, 150, 52),
		stemColor = Color3.fromRGB(52, 165, 62),
		accentColor = Color3.fromRGB(165, 255, 140),
		scale = 1.0,
	},
	{
		id = "NoixGigaChad",
		isShooter = false,
		primaryColor = Color3.fromRGB(178, 124, 72),
		secondaryColor = Color3.fromRGB(124, 82, 46),
		stemColor = Color3.fromRGB(68, 148, 56),
		accentColor = Color3.fromRGB(224, 186, 132),
		scale = 1.15,
	},
	{
		id = "CactusTungTung",
		isShooter = true,
		primaryColor = Color3.fromRGB(46, 162, 84),
		secondaryColor = Color3.fromRGB(28, 118, 56),
		stemColor = Color3.fromRGB(36, 132, 68),
		accentColor = Color3.fromRGB(238, 224, 130),
		scale = 1.1,
	},
	{
		id = "ChampiAcide",
		isShooter = true,
		primaryColor = Color3.fromRGB(168, 68, 232),
		secondaryColor = Color3.fromRGB(222, 206, 242),
		stemColor = Color3.fromRGB(198, 184, 224),
		accentColor = Color3.fromRGB(128, 255, 72),
		scale = 1.05,
	},
	{
		id = "BombaBrainrot",
		isShooter = false,
		primaryColor = Color3.fromRGB(218, 38, 58),
		secondaryColor = Color3.fromRGB(44, 44, 52),
		stemColor = Color3.fromRGB(68, 168, 56),
		accentColor = Color3.fromRGB(255, 154, 46),
		scale = 1.05,
	},
}

local ZOMBIE_DEFS = {
	{
		id = "ZombieBasique",
		skinColor = Color3.fromRGB(118, 164, 102),
		coatColor = Color3.fromRGB(84, 72, 64),
		pantsColor = Color3.fromRGB(52, 62, 88),
		eyeColor = Color3.fromRGB(255, 82, 82),
		scale = 1.0,
		hasCone = false,
		isSprinter = false,
		isBoss = false,
	},
	{
		id = "ZombieCone",
		skinColor = Color3.fromRGB(114, 158, 98),
		coatColor = Color3.fromRGB(92, 80, 72),
		pantsColor = Color3.fromRGB(56, 68, 92),
		eyeColor = Color3.fromRGB(255, 124, 52),
		scale = 1.02,
		hasCone = true,
		isSprinter = false,
		isBoss = false,
	},
	{
		id = "ZombieSprinter",
		skinColor = Color3.fromRGB(108, 178, 134),
		coatColor = Color3.fromRGB(220, 56, 78),
		pantsColor = Color3.fromRGB(36, 40, 52),
		eyeColor = Color3.fromRGB(64, 240, 255),
		scale = 0.96,
		hasCone = false,
		isSprinter = true,
		isBoss = false,
	},
	{
		id = "ZombieBoss",
		skinColor = Color3.fromRGB(112, 86, 158),
		coatColor = Color3.fromRGB(58, 32, 76),
		pantsColor = Color3.fromRGB(38, 28, 48),
		eyeColor = Color3.fromRGB(255, 42, 168),
		scale = 1.65,
		hasCone = false,
		isSprinter = false,
		isBoss = true,
	},
}

local WEED_DEFS = {
	{
		id = "HerbeHurlante",
		bodyColor = Color3.fromRGB(82, 206, 76),
		accentColor = Color3.fromRGB(255, 88, 128),
		glow = false,
		scale = 1.0,
	},
	{
		id = "RonceBrainrot",
		bodyColor = Color3.fromRGB(122, 52, 164),
		accentColor = Color3.fromRGB(168, 255, 68),
		glow = true,
		scale = 1.15,
	},
	{
		id = "MandragoreDoree",
		bodyColor = Color3.fromRGB(255, 198, 48),
		accentColor = Color3.fromRGB(255, 246, 158),
		glow = true,
		scale = 1.05,
	},
	{
		id = "TruffeSkibidi",
		bodyColor = Color3.fromRGB(165, 55, 255),
		accentColor = Color3.fromRGB(255, 215, 50),
		glow = true,
		scale = 1.25,
		isTruffle = true,
	},
}

local TIER_LOCKED_COLORS: { [number]: Color3 } = {
	[2] = Color3.fromRGB(102, 122, 98),
	[3] = Color3.fromRGB(92, 110, 96),
	[4] = Color3.fromRGB(82, 98, 92),
	[5] = Color3.fromRGB(70, 84, 82),
}

local UNLOCKED_LIGHT_GREEN = Color3.fromRGB(98, 178, 66)
local UNLOCKED_DARK_GREEN = Color3.fromRGB(82, 158, 56)

-- Empreintes Z du Hub à protéger contre les bandes jaunes CenterDash de CentralAvenue :
-- WeedZone (BlenderShell inclus) occupe Z ∈ [-24.5, 24.5], WelcomePlaza + PlazaTrim occupe Z ∈ [17, 43]
local WEEDZONE_EXCLUDE_Z_MIN = -24.5
local WEEDZONE_EXCLUDE_Z_MAX = 24.5
local PLAZA_EXCLUDE_Z_MIN = 17.0
local PLAZA_EXCLUDE_Z_MAX = 43.0
local CENTER_DASH_HALF_LEN = 4.0

local function isZRangeOverlappingExcludedHubZones(zMin: number, zMax: number): boolean
	local overlapsWeedZone = zMax >= WEEDZONE_EXCLUDE_Z_MIN and zMin <= WEEDZONE_EXCLUDE_Z_MAX
	local overlapsPlaza = zMax >= PLAZA_EXCLUDE_Z_MIN and zMin <= PLAZA_EXCLUDE_Z_MAX
	return overlapsWeedZone or overlapsPlaza
end

local function isParasiticDebugPart(part: BasePart): boolean
	local nameLower = string.lower(part.Name)
	return string.find(nameLower, "centerdash", 1, true) ~= nil
		or string.find(nameLower, "debug", 1, true) ~= nil
		or string.find(nameLower, "selection", 1, true) ~= nil
		or string.find(nameLower, "hitbox", 1, true) ~= nil
		or string.find(nameLower, "bounds", 1, true) ~= nil
end

-- Garde-fou anti-bloc/cadre jaune parasite dans WeedZone (Root invisible + zéro adornment debug)
local function sanitizeWeedZoneInstances(weedZone: Instance)
	for _, desc in ipairs(weedZone:GetDescendants()) do
		if desc:IsA("SelectionBox") or desc:IsA("Highlight") or desc:IsA("HandleAdornment") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			if desc.Name == "Root" or desc.Name == "RootPart" or desc.Name == "OriginPart" then
				desc.Transparency = 1
				desc.CanCollide = false
				desc.CanQuery = false
				desc.CanTouch = false
				desc.CastShadow = false
			elseif isParasiticDebugPart(desc) then
				desc:Destroy()
			end
		end
	end
end

-- Tag défensif SpinDNA sur l'hélice ADN de GeneticsMachine pour la rotation côté client
local function ensureSpinDnaTag(machineRoot: Instance)
	for _, desc in ipairs(machineRoot:GetDescendants()) do
		if
			desc.Name == "Mesh_DNAHelix_Mesh"
			or desc.Name == "DNAHelix"
			or (desc:IsA("BasePart") and string.find(desc.Name, "DNAHelix", 1, true) ~= nil)
		then
			if not CollectionService:HasTag(desc, "SpinDNA") then
				CollectionService:AddTag(desc, "SpinDNA")
			end
		end
	end
end

-- Nettoie de manière idempotente un Hub déjà construit (CenterDash chevauchants, WeedZone, SpinDNA)
local function sanitizeExistingHub(hub: Instance)
	local avenue = hub:FindFirstChild("CentralAvenue")
	if avenue then
		for _, child in ipairs(avenue:GetChildren()) do
			if child:IsA("BasePart") and (child.Name == "CenterDash" or isParasiticDebugPart(child)) then
				local halfZ = math.max(CENTER_DASH_HALF_LEN, child.Size.Z * 0.5)
				local posZ = child.Position.Z
				if
					math.abs(child.Position.X) <= 24
					and isZRangeOverlappingExcludedHubZones(posZ - halfZ, posZ + halfZ)
				then
					child:Destroy()
				end
			end
		end
	end

	local weedZone = hub:FindFirstChild("WeedZone")
	if weedZone then
		sanitizeWeedZoneInstances(weedZone)
	end

	local geneticsMachine = hub:FindFirstChild("GeneticsMachine")
	if geneticsMachine then
		ensureSpinDnaTag(geneticsMachine)
	end
end

local function clearAndCreateFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function createPart(props: {
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?,
	anchored: boolean?,
	canCollide: boolean?,
	canTouch: boolean?,
	castShadow: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
	parent: Instance,
}): Part
	local part = Instance.new("Part")
	part.Name = props.name
	part.Size = props.size
	part.CFrame = props.cframe
	part.Color = props.color
	part.Material = props.material or Enum.Material.SmoothPlastic
	part.Anchored = if props.anchored ~= nil then props.anchored else true
	part.CanCollide = if props.canCollide ~= nil then props.canCollide else true
	part.CanTouch = if props.canTouch ~= nil then props.canTouch else (part.CanCollide == true)
	part.Transparency = props.transparency or 0
	if props.castShadow ~= nil then
		part.CastShadow = props.castShadow
	elseif part.Transparency >= 0.99 or props.name == "CenterDash" or props.name == "DefenseLine" then
		part.CastShadow = false
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if props.shape then
		part.Shape = props.shape
	end
	part.Parent = props.parent
	return part
end

local function createRootPart(model: Model): Part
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
	return root
end

local function createWedgePart(props: {
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?,
	canCollide: boolean?,
	parent: Instance,
}): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Name = props.name
	wedge.Size = props.size
	wedge.CFrame = props.cframe
	wedge.Color = props.color
	wedge.Material = props.material or Enum.Material.SmoothPlastic
	wedge.Anchored = true
	wedge.CanCollide = if props.canCollide ~= nil then props.canCollide else true
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.Parent = props.parent
	return wedge
end

local OPPOSITE_FACE: { [Enum.NormalId]: Enum.NormalId } = {
	[Enum.NormalId.Front] = Enum.NormalId.Back,
	[Enum.NormalId.Back] = Enum.NormalId.Front,
	[Enum.NormalId.Left] = Enum.NormalId.Right,
	[Enum.NormalId.Right] = Enum.NormalId.Left,
	[Enum.NormalId.Top] = Enum.NormalId.Bottom,
	[Enum.NormalId.Bottom] = Enum.NormalId.Top,
}

local function attachSignFace(
	board: BasePart,
	face: Enum.NormalId,
	bgColor: Color3,
	borderColor: Color3,
	textColor: Color3,
	text: string,
	labelName: string,
	guiName: string
): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name = guiName
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.Parent = board

	local frame = Instance.new("Frame")
	frame.Name = "SignFrame"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = bgColor
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Color = borderColor
	stroke.Thickness = 4
	stroke.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = labelName
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = Enum.Font.FredokaOne
	label.TextStrokeTransparency = 0.25
	label.TextStrokeColor3 = Color3.fromRGB(18, 22, 26)
	label.Parent = frame

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.05, 0)
	padding.PaddingRight = UDim.new(0.05, 0)
	padding.PaddingTop = UDim.new(0.08, 0)
	padding.PaddingBottom = UDim.new(0.08, 0)
	padding.Parent = label

	return label
end

local function createSignBoard(props: {
	name: string,
	cframe: CFrame,
	size: Vector3,
	bgColor: Color3,
	textColor: Color3,
	borderColor: Color3?,
	doubleSided: boolean?,
	text: string,
	face: Enum.NormalId?,
	labelName: string?,
	postHeight: number?,
	parent: Instance,
}): (Model, TextLabel)
	local signModel = Instance.new("Model")
	signModel.Name = props.name
	signModel.Parent = props.parent

	local board = createPart({
		name = "SignBoard",
		size = props.size,
		cframe = props.cframe,
		color = props.bgColor,
		material = Enum.Material.Wood,
		canCollide = false,
		parent = signModel,
	})

	local postH = props.postHeight or 0
	if postH > 0 then
		local postOffset = props.size.Y * 0.5 + postH * 0.5
		local offsetAxisZ = props.size.Z > props.size.X
		local leftOffset = if offsetAxisZ
			then CFrame.new(0, -postOffset, -props.size.Z * 0.35)
			else CFrame.new(-props.size.X * 0.35, -postOffset, 0)
		local rightOffset = if offsetAxisZ
			then CFrame.new(0, -postOffset, props.size.Z * 0.35)
			else CFrame.new(props.size.X * 0.35, -postOffset, 0)

		createPart({
			name = "LeftPost",
			size = Vector3.new(0.45, postH, 0.45),
			cframe = props.cframe * leftOffset,
			color = Color3.fromRGB(98, 68, 42),
			material = Enum.Material.Wood,
			parent = signModel,
		})
		createPart({
			name = "RightPost",
			size = Vector3.new(0.45, postH, 0.45),
			cframe = props.cframe * rightOffset,
			color = Color3.fromRGB(98, 68, 42),
			material = Enum.Material.Wood,
			parent = signModel,
		})
	end

	local frontFace = props.face or Enum.NormalId.Front
	local borderColor = props.borderColor or props.textColor
	local baseLabelName = props.labelName or "SignText"

	local label = attachSignFace(
		board,
		frontFace,
		props.bgColor,
		borderColor,
		props.textColor,
		props.text,
		baseLabelName,
		"SignGui"
	)

	if props.doubleSided then
		local oppositeFace = OPPOSITE_FACE[frontFace] or Enum.NormalId.Back
		attachSignFace(
			board,
			oppositeFace,
			props.bgColor,
			borderColor,
			props.textColor,
			props.text,
			baseLabelName .. "_Back",
			"SignGuiBack"
		)
	end

	return signModel, label
end

local function buildRemotes()
	local remotesFolder = clearAndCreateFolder(ReplicatedStorage, "Remotes")
	for _, remoteName in ipairs(REMOTE_NAMES) do
		local remote = Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote.Parent = remotesFolder
	end

	-- Triple protection réseau (Étapes 27 & 31) : UnreliableRemoteEvents dédiés au visuel pur (animations & impacts VFX)
	local plantAnimRemote = Instance.new("UnreliableRemoteEvent")
	plantAnimRemote.Name = "PlantAnimAction"
	plantAnimRemote.Parent = remotesFolder

	local combatVFXRemote = Instance.new("UnreliableRemoteEvent")
	combatVFXRemote.Name = "CombatVFXBatch"
	combatVFXRemote.Parent = remotesFolder
end

local function buildInputs()
	local inputsFolder = clearAndCreateFolder(ReplicatedStorage, "Inputs")

	local context = Instance.new("InputContext")
	context.Name = "GardenContext"
	context.Enabled = true
	context.Priority = 1000
	context.Sink = false
	context.Parent = inputsFolder

	for index, keyCode in ipairs(SLOT_KEYCODES) do
		local action = Instance.new("InputAction")
		action.Name = "SelectSlot" .. tostring(index)
		action.Type = Enum.InputActionType.Bool
		action.Parent = context

		local binding = Instance.new("InputBinding")
		binding.Name = "KeyBinding"
		binding.KeyCode = keyCode
		binding.Parent = action
	end

	local waveAction = Instance.new("InputAction")
	waveAction.Name = "StartWaveAction"
	waveAction.Type = Enum.InputActionType.Bool
	waveAction.Parent = context

	local gBinding = Instance.new("InputBinding")
	gBinding.Name = "KeyboardBinding"
	gBinding.KeyCode = Enum.KeyCode.G
	gBinding.Parent = waveAction

	local gamepadBinding = Instance.new("InputBinding")
	gamepadBinding.Name = "GamepadBinding"
	gamepadBinding.KeyCode = Enum.KeyCode.ButtonY
	gamepadBinding.Parent = waveAction
end

local function buildPlantModel(
	def: {
		id: string,
		isShooter: boolean,
		primaryColor: Color3,
		secondaryColor: Color3,
		stemColor: Color3,
		accentColor: Color3,
		scale: number,
	},
	parent: Instance
): Model
	-- Optional color overrides from AssetRegistry if provided
	local regEntry = if type(AssetRegistry) == "table" and type(AssetRegistry.Plants) == "table"
		then AssetRegistry.Plants[def.id]
		else nil
	local primaryColor = if type(regEntry) == "table" and typeof(regEntry.Color) == "Color3"
		then regEntry.Color
		else def.primaryColor

	local model = Instance.new("Model")
	model.Name = def.id
	model.Parent = parent

	-- Root toujours invisible et non-bloquant (évite tout bloc/cadre parasite au niveau des mauvaises herbes)
	local root = createRootPart(model)
	root.Transparency = 1
	local s = def.scale

	-- Base leaves sitting flush on Y = 0
	createPart({
		name = "LeafLeft",
		size = Vector3.new(1.5 * s, 0.25 * s, 0.8 * s),
		cframe = CFrame.new(0, 0.14 * s, -0.75 * s) * CFrame.Angles(0, 0.35, 0),
		color = def.stemColor,
		canCollide = false,
		parent = model,
	})
	createPart({
		name = "LeafRight",
		size = Vector3.new(1.5 * s, 0.25 * s, 0.8 * s),
		cframe = CFrame.new(0, 0.14 * s, 0.75 * s) * CFrame.Angles(0, -0.35, 0),
		color = def.stemColor,
		canCollide = false,
		parent = model,
	})

	if def.id == "NoixGigaChad" then
		-- Sturdy armored walnut tank facing +X
		local body = createPart({
			name = "Body",
			size = Vector3.new(2.2 * s, 2.7 * s, 2.2 * s),
			cframe = CFrame.new(0, 1.35 * s, 0),
			color = primaryColor,
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			parent = model,
		})
		createPart({
			name = "ChiseledJaw",
			size = Vector3.new(0.6 * s, 0.8 * s, 1.6 * s),
			cframe = CFrame.new(0.95 * s, 0.85 * s, 0),
			color = def.secondaryColor,
			canCollide = false,
			parent = model,
		})
		createPart({
			name = "Brow",
			size = Vector3.new(0.45 * s, 0.32 * s, 1.8 * s),
			cframe = CFrame.new(1.05 * s, 2.05 * s, 0),
			color = def.secondaryColor,
			canCollide = false,
			parent = model,
		})
		for _, zSide in ipairs({ -0.45 * s, 0.45 * s }) do
			createPart({
				name = "Eye",
				size = Vector3.new(0.18 * s, 0.26 * s, 0.26 * s),
				cframe = CFrame.new(1.12 * s, 1.72 * s, zSide),
				color = def.accentColor,
				material = Enum.Material.Neon,
				canCollide = false,
				parent = model,
			})
		end
		local _ = body
	elseif def.id == "BombaBrainrot" then
		-- Chaotic glowing bomb cherry pod facing +X
		createPart({
			name = "Stem",
			size = Vector3.new(0.45 * s, 1.1 * s, 0.45 * s),
			cframe = CFrame.new(0, 1.8 * s, 0),
			color = def.stemColor,
			canCollide = false,
			parent = model,
		})
		local body = createPart({
			name = "BombBody",
			size = Vector3.new(2.1 * s, 2.0 * s, 2.1 * s),
			cframe = CFrame.new(0, 1.0 * s, 0),
			color = primaryColor,
			shape = Enum.PartType.Ball,
			canCollide = false,
			parent = model,
		})
		local muzzle = Instance.new("Attachment")
		muzzle.Name = "Muzzle"
		muzzle.Position = Vector3.new(1.1 * s, 0.3 * s, 0)
		muzzle.Parent = body
		createPart({
			name = "FuseSpark",
			size = Vector3.new(0.55 * s, 0.55 * s, 0.55 * s),
			cframe = CFrame.new(0, 2.55 * s, 0),
			color = def.accentColor,
			material = Enum.Material.Neon,
			shape = Enum.PartType.Ball,
			canCollide = false,
			parent = model,
		})
		for _, zSide in ipairs({ -0.42 * s, 0.42 * s }) do
			createPart({
				name = "Eye",
				size = Vector3.new(0.25 * s, 0.35 * s, 0.3 * s),
				cframe = CFrame.new(0.96 * s, 1.25 * s, zSide),
				color = Color3.fromRGB(255, 255, 255),
				material = Enum.Material.Neon,
				canCollide = false,
				parent = model,
			})
		end
	else
		-- Stemmed plants (TournesolSkibidi, PistoSigma, CactusTungTung, ChampiAcide)
		local stemHeight = if def.id == "CactusTungTung" then 2.3 * s else 1.5 * s
		local stemWidth = if def.id == "CactusTungTung" then 1.3 * s else 0.55 * s
		createPart({
			name = "Stem",
			size = Vector3.new(stemWidth, stemHeight, stemWidth),
			cframe = CFrame.new(0, stemHeight * 0.5, 0),
			color = def.stemColor,
			canCollide = false,
			parent = model,
		})

		local headY = stemHeight + 0.55 * s
		if def.id == "TournesolSkibidi" then
			-- Sun face facing +X with radiant petals
			createPart({
				name = "Head",
				size = Vector3.new(0.75 * s, 1.45 * s, 1.45 * s),
				cframe = CFrame.new(0.15 * s, headY, 0),
				color = def.secondaryColor,
				shape = Enum.PartType.Cylinder,
				canCollide = false,
				parent = model,
			})
			createPart({
				name = "PetalRing",
				size = Vector3.new(0.45 * s, 2.3 * s, 2.3 * s),
				cframe = CFrame.new(0.05 * s, headY, 0),
				color = primaryColor,
				shape = Enum.PartType.Cylinder,
				canCollide = false,
				parent = model,
			})
			for _, zSide in ipairs({ -0.32 * s, 0.32 * s }) do
				createPart({
					name = "Eye",
					size = Vector3.new(0.15 * s, 0.25 * s, 0.25 * s),
					cframe = CFrame.new(0.55 * s, headY + 0.2 * s, zSide),
					color = def.accentColor,
					material = Enum.Material.Neon,
					canCollide = false,
					parent = model,
				})
			end
		elseif def.id == "ChampiAcide" then
			-- Glowing mushroom cap + acid shooter snout facing +X
			createPart({
				name = "Cap",
				size = Vector3.new(2.2 * s, 1.15 * s, 2.2 * s),
				cframe = CFrame.new(0, headY + 0.25 * s, 0),
				color = primaryColor,
				shape = Enum.PartType.Ball,
				canCollide = false,
				parent = model,
			})
			createPart({
				name = "Spot",
				size = Vector3.new(0.5 * s, 0.4 * s, 0.5 * s),
				cframe = CFrame.new(0.5 * s, headY + 0.72 * s, 0.4 * s),
				color = def.accentColor,
				material = Enum.Material.Neon,
				shape = Enum.PartType.Ball,
				canCollide = false,
				parent = model,
			})
		elseif def.id == "CactusTungTung" then
			-- Side cactus arms + top face facing +X
			createPart({
				name = "ArmLeft",
				size = Vector3.new(0.65 * s, 1.2 * s, 0.65 * s),
				cframe = CFrame.new(0, 1.65 * s, -1.05 * s),
				color = primaryColor,
				canCollide = false,
				parent = model,
			})
			createPart({
				name = "ArmRight",
				size = Vector3.new(0.65 * s, 1.1 * s, 0.65 * s),
				cframe = CFrame.new(0, 1.85 * s, 1.05 * s),
				color = primaryColor,
				canCollide = false,
				parent = model,
			})
			createPart({
				name = "Head",
				size = Vector3.new(1.35 * s, 1.1 * s, 1.35 * s),
				cframe = CFrame.new(0, headY - 0.1 * s, 0),
				color = primaryColor,
				canCollide = false,
				parent = model,
			})
		else
			-- PistoSigma bulbous peashooter head facing +X
			createPart({
				name = "Head",
				size = Vector3.new(1.5 * s, 1.35 * s, 1.35 * s),
				cframe = CFrame.new(0.15 * s, headY, 0),
				color = primaryColor,
				shape = Enum.PartType.Ball,
				canCollide = false,
				parent = model,
			})
		end

		if def.isShooter then
			-- Snout barrel pointing +X with Muzzle Attachment
			local barrel = createPart({
				name = "Barrel",
				size = Vector3.new(0.95 * s, 0.6 * s, 0.6 * s),
				cframe = CFrame.new(1.05 * s, headY - 0.05 * s, 0),
				color = def.secondaryColor,
				canCollide = false,
				parent = model,
			})
			local muzzle = Instance.new("Attachment")
			muzzle.Name = "Muzzle"
			muzzle.Position = Vector3.new(barrel.Size.X * 0.5, 0, 0)
			muzzle.Parent = barrel

			for _, zSide in ipairs({ -0.32 * s, 0.32 * s }) do
				createPart({
					name = "Eye",
					size = Vector3.new(0.16 * s, 0.24 * s, 0.24 * s),
					cframe = CFrame.new(0.75 * s, headY + 0.35 * s, zSide),
					color = Color3.fromRGB(20, 24, 28),
					canCollide = false,
					parent = model,
				})
			end
		end
	end

	return model
end

local function buildZombieModel(
	def: {
		id: string,
		skinColor: Color3,
		coatColor: Color3,
		pantsColor: Color3,
		eyeColor: Color3,
		scale: number,
		hasCone: boolean,
		isSprinter: boolean,
		isBoss: boolean,
	},
	parent: Instance
): Model
	local regEntry = if type(AssetRegistry) == "table" and type(AssetRegistry.Zombies) == "table"
		then AssetRegistry.Zombies[def.id]
		else nil
	local skinColor = if type(regEntry) == "table" and typeof(regEntry.Color) == "Color3"
		then regEntry.Color
		else def.skinColor

	local model = Instance.new("Model")
	model.Name = def.id
	model.Parent = parent

	-- Root toujours invisible et non-bloquant (évite tout bloc/cadre parasite au niveau des mauvaises herbes)
	local root = createRootPart(model)
	root.Transparency = 1
	local s = def.scale

	-- Legs resting on Y = 0
	for _, zSide in ipairs({ -0.45 * s, 0.45 * s }) do
		createPart({
			name = "Leg",
			size = Vector3.new(0.65 * s, 1.65 * s, 0.65 * s),
			cframe = CFrame.new(0, 0.825 * s, zSide),
			color = def.pantsColor,
			canCollide = false,
			parent = model,
		})
	end

	-- Torso
	local torsoTilt = if def.isSprinter then CFrame.Angles(0, 0, 0.2) else CFrame.identity
	createPart({
		name = "Torso",
		size = Vector3.new(0.95 * s, 1.85 * s, 1.65 * s),
		cframe = CFrame.new(0, 2.55 * s, 0) * torsoTilt,
		color = def.coatColor,
		canCollide = false,
		parent = model,
	})

	-- Outstretched arms reaching -X (zombie direction)
	for _, zSide in ipairs({ -1.05 * s, 1.05 * s }) do
		createPart({
			name = "Arm",
			size = Vector3.new(1.55 * s, 0.52 * s, 0.52 * s),
			cframe = CFrame.new(-0.9 * s, 3.05 * s, zSide),
			color = skinColor,
			canCollide = false,
			parent = model,
		})
	end

	-- Head + glowing eyes on the -X face
	local headY = 4.1 * s
	createPart({
		name = "Head",
		size = Vector3.new(1.25 * s, 1.25 * s, 1.25 * s),
		cframe = CFrame.new(-0.08 * s, headY, 0),
		color = skinColor,
		canCollide = false,
		parent = model,
	})
	for _, zSide in ipairs({ -0.3 * s, 0.3 * s }) do
		createPart({
			name = "Eye",
			size = Vector3.new(0.16 * s, 0.24 * s, 0.24 * s),
			cframe = CFrame.new(-0.72 * s, headY + 0.1 * s, zSide),
			color = def.eyeColor,
			material = Enum.Material.Neon,
			canCollide = false,
			parent = model,
		})
	end

	if def.hasCone then
		createPart({
			name = "ConeBase",
			size = Vector3.new(1.4 * s, 0.22 * s, 1.4 * s),
			cframe = CFrame.new(-0.08 * s, headY + 0.72 * s, 0),
			color = Color3.fromRGB(245, 118, 24),
			canCollide = false,
			parent = model,
		})
		createPart({
			name = "ConeBody",
			size = Vector3.new(0.95 * s, 1.15 * s, 0.95 * s),
			cframe = CFrame.new(-0.08 * s, headY + 1.35 * s, 0),
			color = Color3.fromRGB(255, 134, 34),
			canCollide = false,
			parent = model,
		})
	end

	if def.isSprinter then
		createPart({
			name = "Headband",
			size = Vector3.new(1.32 * s, 0.22 * s, 1.32 * s),
			cframe = CFrame.new(-0.08 * s, headY + 0.35 * s, 0),
			color = Color3.fromRGB(255, 224, 52),
			material = Enum.Material.Neon,
			canCollide = false,
			parent = model,
		})
	end

	if def.isBoss then
		for _, zSide in ipairs({ -1.1 * s, 1.1 * s }) do
			createPart({
				name = "ShoulderSpike",
				size = Vector3.new(0.85 * s, 0.85 * s, 0.85 * s),
				cframe = CFrame.new(0, 3.65 * s, zSide) * CFrame.Angles(0.5, 0.4, 0),
				color = Color3.fromRGB(255, 58, 128),
				material = Enum.Material.Neon,
				canCollide = false,
				parent = model,
			})
		end
	end

	return model
end

local function buildWeedModel(
	def: {
		id: string,
		bodyColor: Color3,
		accentColor: Color3,
		glow: boolean,
		scale: number,
	},
	parent: Instance
): Model
	local model = Instance.new("Model")
	model.Name = def.id
	model.Parent = parent

	-- Root toujours invisible et non-bloquant (évite tout bloc/cadre parasite au niveau des mauvaises herbes)
	local root = createRootPart(model)
	root.Transparency = 1
	local s = def.scale

	createPart({
		name = "BaseClump",
		size = Vector3.new(1.8 * s, 1.2 * s, 1.8 * s),
		cframe = CFrame.new(0, 0.6 * s, 0),
		color = def.bodyColor,
		material = if def.glow then Enum.Material.Neon else Enum.Material.Grass,
		canCollide = false,
		parent = model,
	})

	for idx = 1, 4 do
		local angle = (idx - 1) * (math.pi * 0.5) + 0.3
		createPart({
			name = "Blade" .. tostring(idx),
			size = Vector3.new(0.45 * s, 1.6 * s, 0.22 * s),
			cframe = CFrame.new(math.cos(angle) * 0.55 * s, 1.25 * s, math.sin(angle) * 0.55 * s)
				* CFrame.Angles(0, -angle, 0.28),
			color = def.bodyColor,
			canCollide = false,
			parent = model,
		})
	end

	createPart({
		name = "Bud",
		size = Vector3.new(0.7 * s, 0.7 * s, 0.7 * s),
		cframe = CFrame.new(0, 1.75 * s, 0),
		color = def.accentColor,
		material = Enum.Material.Neon,
		shape = Enum.PartType.Ball,
		canCollide = false,
		parent = model,
	})

	if def.isTruffle then
		local crown = createPart({
			name = "CrownRing",
			size = Vector3.new(1.35 * s, 0.3 * s, 1.35 * s),
			cframe = CFrame.new(0, 2.25 * s, 0),
			color = def.accentColor,
			material = Enum.Material.Neon,
			shape = Enum.PartType.Cylinder,
			canCollide = false,
			parent = model,
		})
		crown.CFrame = CFrame.new(0, 2.25 * s, 0) * CFrame.Angles(0, 0, math.rad(90))
		local light = Instance.new("PointLight")
		light.Color = def.accentColor
		light.Brightness = 1.6
		light.Range = 10
		light.Parent = crown
	end

	return model
end

local function buildProps(propsFolder: Folder)
	if not propsFolder:FindFirstChild("SunOrbTemplate") then
		local orb = createPart({
			name = "SunOrbTemplate",
			size = Vector3.new(1.3, 1.3, 1.3),
			cframe = CFrame.new(0, 0.65, 0),
			color = Color3.fromRGB(255, 224, 54),
			material = Enum.Material.Neon,
			shape = Enum.PartType.Ball,
			canCollide = false,
			canTouch = false,
			castShadow = false,
			parent = propsFolder,
		})
		orb.CanQuery = false
	end

	if not propsFolder:FindFirstChild("ProjectileTemplate") then
		local proj = createPart({
			name = "ProjectileTemplate",
			size = Vector3.new(0.7, 0.7, 0.7),
			cframe = CFrame.new(0, 0.35, 0),
			color = Color3.fromRGB(114, 255, 92),
			material = Enum.Material.Neon,
			shape = Enum.PartType.Ball,
			canCollide = false,
			canTouch = false,
			castShadow = false,
			parent = propsFolder,
		})
		proj.CanQuery = false
	end
end

local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function createAttachment(parentPart: BasePart, name: string, localPos: Vector3): Attachment
	local att = Instance.new("Attachment")
	att.Name = name
	att.Position = localPos
	att.Parent = parentPart
	return att
end

local function createOrganKitTemplates(
	plantPartsFolder: Folder,
	kitName: string,
	theme: {
		baseColor: Color3,
		stemColor: Color3,
		coreColor: Color3,
		limbsColor: Color3,
		headColor: Color3,
		barrelColor: Color3,
		hatColor: Color3,
		glowCore: boolean,
	},
	forceRebuild: boolean
)
	local subFolders: { [string]: Folder } = {}
	for _, folderName in ipairs({ "Bases", "Stems", "Cores", "Heads", "Limbs", "Hats" }) do
		subFolders[folderName] = ensureFolder(plantPartsFolder, folderName)
	end

	local function prepareOrganSlot(folderName: string): Model?
		local sub = subFolders[folderName]
		local existing = sub:FindFirstChild(kitName)
		if existing then
			if not forceRebuild then
				return nil
			end
			existing:Destroy()
		end
		local m = Instance.new("Model")
		m.Name = kitName
		m.Parent = sub
		return m
	end

	-- 1) Base (hauteur 0.80 studs au sol Y=0)
	local baseModel = prepareOrganSlot("Bases")
	if baseModel then
		local basePart = createPart({
			name = "BasePart",
			size = Vector3.new(0.8, 3.0, 3.0),
			cframe = CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			color = theme.baseColor,
			material = Enum.Material.SmoothPlastic,
			shape = Enum.PartType.Cylinder,
			canCollide = false,
			parent = baseModel,
		})
		createAttachment(basePart, "Attach_Bottom", Vector3.new(-0.4, 0, 0))
		createAttachment(basePart, "Attach_Top", Vector3.new(0.4, 0, 0))
		for _, angIdx in ipairs({ 0, 1, 2, 3 }) do
			local ang = angIdx * (math.pi * 0.5) + math.pi * 0.25
			createPart({
				name = "RootToe_" .. tostring(angIdx + 1),
				size = Vector3.new(0.95, 0.36, 0.65),
				cframe = CFrame.new(math.cos(ang) * 1.25, 0.18, math.sin(ang) * 1.25) * CFrame.Angles(0, -ang, 0),
				color = theme.baseColor,
				material = Enum.Material.SmoothPlastic,
				canCollide = false,
				parent = baseModel,
			})
		end
		baseModel.PrimaryPart = basePart
	end

	-- 2) Stem (hauteur 1.70 studs)
	local stemModel = prepareOrganSlot("Stems")
	if stemModel then
		local stalk = createPart({
			name = "StalkPart",
			size = Vector3.new(0.76, 1.7, 0.76),
			cframe = CFrame.new(0, 0.85, 0),
			color = theme.stemColor,
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			parent = stemModel,
		})
		createPart({
			name = "CollarRing",
			size = Vector3.new(0.95, 0.28, 0.95),
			cframe = CFrame.new(0, 0.9, 0),
			color = theme.limbsColor,
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			parent = stemModel,
		})
		createAttachment(stalk, "Attach_Bottom", Vector3.new(0, -0.85, 0))
		createAttachment(stalk, "Attach_Core", Vector3.new(0.35, 0.05, 0))
		createAttachment(stalk, "Attach_Limbs", Vector3.new(0, 0.10, 0))
		createAttachment(stalk, "Attach_Left", Vector3.new(0, 0.10, -0.55))
		createAttachment(stalk, "Attach_Right", Vector3.new(0, 0.10, 0.55))
		createAttachment(stalk, "Attach_Top", Vector3.new(0, 0.85, 0))
		stemModel.PrimaryPart = stalk
	end

	-- 3) Core (gemme frontale +X)
	local coreModel = prepareOrganSlot("Cores")
	if coreModel then
		local gem = createPart({
			name = "CoreGem",
			size = Vector3.new(0.55, 0.88, 0.88),
			cframe = CFrame.new(0.15, 0, 0),
			color = theme.coreColor,
			material = if theme.glowCore then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			shape = Enum.PartType.Ball,
			canCollide = false,
			parent = coreModel,
		})
		createAttachment(gem, "Attach_Bottom", Vector3.new(-0.15, 0, 0))
		coreModel.PrimaryPart = gem
	end

	-- 4) Limbs (2 feuilles latérales symétriques +/-Z)
	local limbsModel = prepareOrganSlot("Limbs")
	if limbsModel then
		local hubAnchor = createPart({
			name = "LimbHub",
			size = Vector3.new(0.6, 0.25, 0.6),
			cframe = CFrame.new(0, 0, 0),
			color = theme.limbsColor,
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			parent = limbsModel,
		})
		createAttachment(hubAnchor, "Attach_Center", Vector3.new(0, 0, 0))
		for idx, zSide in ipairs({ -1, 1 }) do
			createPart({
				name = "Leaf_" .. tostring(idx),
				size = Vector3.new(0.85, 0.26, 1.45),
				cframe = CFrame.new(0, 0.12, zSide * 0.95) * CFrame.Angles(zSide * 0.25, 0, 0),
				color = theme.limbsColor,
				material = Enum.Material.SmoothPlastic,
				shape = Enum.PartType.Ball,
				canCollide = false,
				parent = limbsModel,
			})
		end
		limbsModel.PrimaryPart = hubAnchor
	end

	-- 5) Head (tête +X + canon avec Attachment Muzzle exact + Attach_Hat)
	local headModel = prepareOrganSlot("Heads")
	if headModel then
		local cranium = createPart({
			name = "HeadBulb",
			size = Vector3.new(1.75, 1.55, 1.6),
			cframe = CFrame.new(0, 0.78, 0),
			color = theme.headColor,
			material = Enum.Material.SmoothPlastic,
			shape = Enum.PartType.Ball,
			canCollide = false,
			parent = headModel,
		})
		createAttachment(cranium, "Attach_Bottom", Vector3.new(0, -0.78, 0))
		createAttachment(cranium, "Attach_Hat", Vector3.new(0, 0.77, 0))

		local barrel = createPart({
			name = "Barrel",
			size = Vector3.new(0.95, 0.62, 0.62),
			cframe = CFrame.new(1.08, 0.78, 0),
			color = theme.barrelColor,
			material = Enum.Material.SmoothPlastic,
			canCollide = false,
			parent = headModel,
		})
		createAttachment(barrel, "Muzzle", Vector3.new(0.47, 0, 0))

		for idx, zEye in ipairs({ -0.34, 0.34 }) do
			createPart({
				name = "Eye_" .. tostring(idx),
				size = Vector3.new(0.22, 0.26, 0.26),
				cframe = CFrame.new(0.75, 1.12, zEye),
				color = Color3.fromRGB(22, 26, 32),
				material = Enum.Material.SmoothPlastic,
				canCollide = false,
				parent = headModel,
			})
		end
		headModel.PrimaryPart = cranium
	end

	-- 6) Hat (couronne / coiffe au sommet de la tête)
	local hatModel = prepareOrganSlot("Hats")
	if hatModel then
		local crownBase = createPart({
			name = "CrownBand",
			size = Vector3.new(1.4, 0.34, 1.4),
			cframe = CFrame.new(0, 0.17, 0),
			color = theme.hatColor,
			material = Enum.Material.Neon,
			canCollide = false,
			canTouch = false,
			castShadow = false,
			parent = hatModel,
		})
		createAttachment(crownBase, "Attach_Bottom", Vector3.new(0, -0.17, 0))
		for idx = 0, 3 do
			local ang = idx * (math.pi * 0.5)
			createPart({
				name = "CrownSpike_" .. tostring(idx + 1),
				size = Vector3.new(0.28, 0.45, 0.28),
				cframe = CFrame.new(math.cos(ang) * 0.52, 0.52, math.sin(ang) * 0.52),
				color = theme.hatColor,
				material = Enum.Material.Neon,
				canCollide = false,
				canTouch = false,
				castShadow = false,
				parent = hatModel,
			})
		end
		hatModel.PrimaryPart = crownBase
	end
end

-- Assure l'arborescence non destructive ReplicatedStorage.Assets.PlantParts/{Bases,Stems,Cores,Heads,Limbs,Hats} (Étape 21)
function WorldBuilder.EnsurePlantParts(assetsFolder: Folder?, forceRebuildDefaults: boolean?): Folder
	local assets = assetsFolder or ensureFolder(ReplicatedStorage, "Assets")
	local plantParts = ensureFolder(assets, "PlantParts")
	local rebuild = forceRebuildDefaults == true

	createOrganKitTemplates(plantParts, "Default", {
		baseColor = Color3.fromRGB(122, 84, 52),
		stemColor = Color3.fromRGB(64, 168, 62),
		coreColor = Color3.fromRGB(130, 235, 145),
		limbsColor = Color3.fromRGB(84, 198, 74),
		headColor = Color3.fromRGB(78, 212, 86),
		barrelColor = Color3.fromRGB(48, 150, 56),
		hatColor = Color3.fromRGB(255, 220, 92),
		glowCore = false,
	}, rebuild)

	createOrganKitTemplates(plantParts, "CalibrationWitness", {
		baseColor = Color3.fromRGB(115, 76, 46),
		stemColor = Color3.fromRGB(58, 180, 74),
		coreColor = Color3.fromRGB(55, 230, 255),
		limbsColor = Color3.fromRGB(96, 222, 72),
		headColor = Color3.fromRGB(74, 224, 92),
		barrelColor = Color3.fromRGB(36, 138, 62),
		hatColor = Color3.fromRGB(255, 204, 48),
		glowCore = true,
	}, rebuild)

	return plantParts
end

local function buildAssets()
	local existingAssets = ReplicatedStorage:FindFirstChild("Assets")
	local preservedPlantParts: Instance? = nil
	-- Préserve les assets 3D Blender calibrés (Plants, Zombies, Weeds, Props, Structures, MutationAccessories, VFX)
	local preservedBuckets: { [string]: { Instance } } = {
		Plants = {},
		Zombies = {},
		Weeds = {},
		Props = {},
		Structures = {},
		MutationAccessories = {},
		VFX = {},
	}
	if existingAssets then
		local foundParts = existingAssets:FindFirstChild("PlantParts")
		if foundParts then
			preservedPlantParts = foundParts
			foundParts.Parent = nil
		end
		for bucketName, list in pairs(preservedBuckets) do
			local foundFolder = existingAssets:FindFirstChild(bucketName)
			if foundFolder then
				for _, child in ipairs(foundFolder:GetChildren()) do
					local isCustom = child:GetAttribute("IsCustomBlenderAsset") == true
						or child:IsA("MeshPart")
						or (child:IsA("Model") and child:FindFirstChildWhichIsA("MeshPart", true) ~= nil)
					if isCustom then
						child.Parent = nil
						table.insert(list, child)
					end
				end
			end
		end
	end

	local assetsFolder = clearAndCreateFolder(ReplicatedStorage, "Assets")
	if preservedPlantParts then
		preservedPlantParts.Parent = assetsFolder
	end
	local plantsFolder = clearAndCreateFolder(assetsFolder, "Plants")
	local zombiesFolder = clearAndCreateFolder(assetsFolder, "Zombies")
	local weedsFolder = clearAndCreateFolder(assetsFolder, "Weeds")
	local propsFolder = clearAndCreateFolder(assetsFolder, "Props")
	local structuresFolder = clearAndCreateFolder(assetsFolder, "Structures")
	local mutationAccFolder = clearAndCreateFolder(assetsFolder, "MutationAccessories")
	local vfxFolder = clearAndCreateFolder(assetsFolder, "VFX")

	local folderMap: { [string]: Folder } = {
		Plants = plantsFolder,
		Zombies = zombiesFolder,
		Weeds = weedsFolder,
		Props = propsFolder,
		Structures = structuresFolder,
		MutationAccessories = mutationAccFolder,
		VFX = vfxFolder,
	}
	for bucketName, list in pairs(preservedBuckets) do
		local dest = folderMap[bucketName]
		for _, item in ipairs(list) do
			item.Parent = dest
		end
	end

	for _, plantDef in ipairs(PLANT_DEFS) do
		-- Ne crée un placeholder bloc que si aucun modèle 3D Blender calibré n'est déjà présent
		if not plantsFolder:FindFirstChild(plantDef.id) then
			buildPlantModel(plantDef, plantsFolder)
		end
	end
	for _, zombieDef in ipairs(ZOMBIE_DEFS) do
		-- Ne crée un placeholder bloc que si aucun modèle 3D Blender calibré n'est déjà présent
		if not zombiesFolder:FindFirstChild(zombieDef.id) then
			buildZombieModel(zombieDef, zombiesFolder)
		end
	end
	for _, weedDef in ipairs(WEED_DEFS) do
		if not weedsFolder:FindFirstChild(weedDef.id) then
			buildWeedModel(weedDef, weedsFolder)
		end
	end
	buildProps(propsFolder)
	WorldBuilder.EnsurePlantParts(assetsFolder, false)
end

local function setupEnvironment()
	Lighting.ClockTime = 10.5
	Lighting.Brightness = 2.2
	-- Streaming cible à 320 studs (optimisation FPS mobile / RAM)
	pcall(function()
		Workspace.StreamingEnabled = true
		Workspace.StreamingMinRadius = 64
		Workspace.StreamingTargetRadius = 320
	end)
	-- DefaultListenerLocation exige la capacité PluginOrOpenCloud en dehors du mode Édition/Plugin
	pcall(function()
		SoundService.DefaultListenerLocation = Enum.ListenerLocation.Character
	end)

	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate.Color = Color3.fromRGB(72, 146, 62)
		baseplate.Material = Enum.Material.Grass
		for _, child in ipairs(baseplate:GetChildren()) do
			if child:IsA("Texture") then
				child:Destroy()
			end
		end
	end
end

local function buildHub(gameWorld: Folder)
	local hub = clearAndCreateFolder(gameWorld, "Hub")

	-- Central welcome plaza + SpawnLocation at (0, 1.5, 28) facing -Z
	createPart({
		name = "WelcomePlaza",
		size = Vector3.new(44, 1, 24),
		cframe = CFrame.new(0, 0.5, 30),
		color = Color3.fromRGB(204, 198, 182),
		material = Enum.Material.Cobblestone,
		parent = hub,
	})
	createPart({
		name = "PlazaTrim",
		size = Vector3.new(46, 0.4, 26),
		cframe = CFrame.new(0, 0.2, 30),
		color = Color3.fromRGB(132, 128, 118),
		material = Enum.Material.Slate,
		parent = hub,
	})

	local spawnLoc = Workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawnLoc then
		spawnLoc = Instance.new("SpawnLocation")
		spawnLoc.Name = "SpawnLocation"
		spawnLoc.Anchored = true
		spawnLoc.Size = Vector3.new(10, 1, 10)
		spawnLoc.Parent = Workspace
	end
	spawnLoc.CFrame = CFrame.new(0, 1.5, 28)
	spawnLoc.Neutral = true
	spawnLoc.Duration = 0
	spawnLoc.Color = Color3.fromRGB(122, 206, 98)
	spawnLoc.Material = Enum.Material.SmoothPlastic

	-- WeedZone (Model at (0, 0, 0)) — bordure & arche pergola 3D Blender si présente
	local structuresFolder = ReplicatedStorage:FindFirstChild("Assets")
		and ReplicatedStorage.Assets:FindFirstChild("Structures")
	local weedZone = Instance.new("Model")
	weedZone.Name = "WeedZone"
	weedZone.Parent = hub

	createPart({
		name = "WeedFloor",
		size = Vector3.new(44, 1, 36),
		cframe = CFrame.new(0, 0.5, 0),
		color = Color3.fromRGB(88, 134, 62),
		material = Enum.Material.Grass,
		parent = weedZone,
	})

	local customWeedZoneTpl = if structuresFolder then structuresFolder:FindFirstChild("WeedZone") else nil
	if customWeedZoneTpl and customWeedZoneTpl:IsA("Model") then
		local shell = customWeedZoneTpl:Clone()
		shell.Name = "BlenderShell"
		-- Blender face +X (arche Sud) orientée vers +Z (Sud du Hub, côté Spawn) via rotation -90° Y
		shell:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, -math.pi * 0.5, 0))
		for _, desc in ipairs(shell:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanTouch = false
				if desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
					desc.CastShadow = false
				end
			end
		end
		shell.Parent = weedZone
		if shell.PrimaryPart then
			weedZone.PrimaryPart = shell.PrimaryPart
		end
	else
		-- Secours géométrique (bordures rondins autour de WeedFloor 44x36)
		local borderConfigs = {
			{ size = Vector3.new(45, 1.2, 1.4), pos = Vector3.new(0, 0.9, -18.5) },
			{ size = Vector3.new(45, 1.2, 1.4), pos = Vector3.new(0, 0.9, 18.5) },
			{ size = Vector3.new(1.4, 1.2, 36), pos = Vector3.new(-22.5, 0.9, 0) },
			{ size = Vector3.new(1.4, 1.2, 36), pos = Vector3.new(22.5, 0.9, 0) },
		}
		for idx, cfg in ipairs(borderConfigs) do
			createPart({
				name = "BorderLog" .. tostring(idx),
				size = cfg.size,
				cframe = CFrame.new(cfg.pos),
				color = Color3.fromRGB(116, 82, 52),
				material = Enum.Material.Wood,
				parent = weedZone,
			})
		end
	end

	local weedsContainer = Instance.new("Folder")
	weedsContainer.Name = "WeedsContainer"
	weedsContainer.Parent = weedZone

	local hasCustomWeedZone = customWeedZoneTpl ~= nil and customWeedZoneTpl:IsA("Model")
	createSignBoard({
		name = "WeedZoneSign",
		cframe = CFrame.new(0, if hasCustomWeedZone then 10.95 else 5.2, if hasCustomWeedZone then 18.8 else 18.5)
			* CFrame.Angles(0, math.pi, 0),
		size = Vector3.new(18, 3.2, 0.5),
		bgColor = Color3.fromRGB(42, 92, 46),
		textColor = Color3.fromRGB(255, 242, 112),
		doubleSided = true,
		text = "🌿 HERBES QUI CRIENT — ARRACHE POUR $!",
		face = Enum.NormalId.Front,
		postHeight = if hasCustomWeedZone then 0 else 3.6,
		parent = weedZone,
	})
	sanitizeWeedZoneInstances(weedZone)

	-- GeneticsMachine (Model at (-32, 0, -22)) — utilise le modèle 3D Blender GW2 calibré si présent
	local machineOrigin = CFrame.new(-32, 0, -22)
	local geneticsMachine = Instance.new("Model")
	geneticsMachine.Name = "GeneticsMachine"
	geneticsMachine.Parent = hub

	local customMachineTpl = if structuresFolder then structuresFolder:FindFirstChild("GeneticsMachine") else nil
	if customMachineTpl and customMachineTpl:IsA("Model") then
		local shell = customMachineTpl:Clone()
		shell.Name = "BlenderShell"
		-- Blender face +X orientée vers +Z (Sud du Hub) par rotation -90° Y
		shell:PivotTo(machineOrigin * CFrame.Angles(0, -math.pi * 0.5, 0))
		shell.Parent = geneticsMachine
		if shell.PrimaryPart then
			geneticsMachine.PrimaryPart = shell.PrimaryPart
		end
		ensureSpinDnaTag(geneticsMachine)
	else
		createPart({
			name = "BasePad",
			size = Vector3.new(12, 0.8, 10),
			cframe = machineOrigin * CFrame.new(0, 0.4, 0),
			color = Color3.fromRGB(54, 64, 88),
			material = Enum.Material.Metal,
			parent = geneticsMachine,
		})
		createPart({
			name = "LabCore",
			size = Vector3.new(8, 5.5, 6),
			cframe = machineOrigin * CFrame.new(0, 3.55, -1),
			color = Color3.fromRGB(72, 86, 122),
			material = Enum.Material.SmoothPlastic,
			parent = geneticsMachine,
		})
		-- Glowing neon DNA tubes (fallback si aucun modèle Blender)
		for idx, xOff in ipairs({ -3.2, -1.1, 1.1, 3.2 }) do
			local tubeColor = if idx % 2 == 0 then Color3.fromRGB(68, 255, 198) else Color3.fromRGB(214, 82, 255)
			createPart({
				name = "DNATube" .. tostring(idx),
				size = Vector3.new(4.4, 1.1, 1.1),
				cframe = machineOrigin * CFrame.new(xOff, 3.6, 2.2) * CFrame.Angles(0, 0, math.pi * 0.5),
				color = tubeColor,
				material = Enum.Material.Neon,
				shape = Enum.PartType.Cylinder,
				parent = geneticsMachine,
			})
		end
		createPart({
			name = "RoofCap",
			size = Vector3.new(10, 1.0, 7.5),
			cframe = machineOrigin * CFrame.new(0, 6.8, -0.5),
			color = Color3.fromRGB(48, 212, 245),
			material = Enum.Material.Neon,
			parent = geneticsMachine,
		})
	end

	local machinePromptPart = createPart({
		name = "PromptPart",
		size = Vector3.new(4, 3, 2.5),
		cframe = machineOrigin * CFrame.new(0, 2.8, 3.8),
		color = Color3.fromRGB(64, 210, 255),
		material = Enum.Material.Glass,
		transparency = if customMachineTpl then 1 else 0.5,
		canCollide = false,
		parent = geneticsMachine,
	})
	local machinePrompt = Instance.new("ProximityPrompt")
	machinePrompt.Name = "MachinePrompt"
	machinePrompt.ActionText = "Ouvrir Machine Génétique"
	machinePrompt.ObjectText = "Machine ADN"
	machinePrompt.HoldDuration = 0
	machinePrompt.MaxActivationDistance = 12
	machinePrompt.Parent = machinePromptPart

	createSignBoard({
		name = "MachineSign",
		cframe = machineOrigin
			* CFrame.new(0, if customMachineTpl then 10.6 else 8.8, if customMachineTpl then 1.2 else 2.4)
			* CFrame.Angles(0, math.pi, 0),
		size = Vector3.new(11, 2.4, 0.5),
		bgColor = Color3.fromRGB(28, 36, 72),
		textColor = Color3.fromRGB(108, 255, 224),
		doubleSided = true,
		text = "🧬 MACHINE GÉNÉTIQUE",
		face = Enum.NormalId.Front,
		postHeight = if customMachineTpl then 1.2 else 1.6,
		parent = geneticsMachine,
	})

	-- SeedShop (Model at (32, 0, -22)) — utilise le modèle 3D Blender étal de jardin si présent
	local shopOrigin = CFrame.new(32, 0, -22)
	local seedShop = Instance.new("Model")
	seedShop.Name = "SeedShop"
	seedShop.Parent = hub

	local customShopTpl = if structuresFolder then structuresFolder:FindFirstChild("SeedShop") else nil
	if customShopTpl and customShopTpl:IsA("Model") then
		local shell = customShopTpl:Clone()
		shell.Name = "BlenderShell"
		-- Blender face +X orientée vers +Z (Sud du Hub) par rotation -90° Y
		shell:PivotTo(shopOrigin * CFrame.Angles(0, -math.pi * 0.5, 0))
		shell.Parent = seedShop
		if shell.PrimaryPart then
			seedShop.PrimaryPart = shell.PrimaryPart
		end
	else
		createPart({
			name = "BasePad",
			size = Vector3.new(12, 0.8, 10),
			cframe = shopOrigin * CFrame.new(0, 0.4, 0),
			color = Color3.fromRGB(156, 114, 72),
			material = Enum.Material.WoodPlanks,
			parent = seedShop,
		})
		createPart({
			name = "BackWall",
			size = Vector3.new(10.5, 5.2, 1.2),
			cframe = shopOrigin * CFrame.new(0, 3.4, -3.5),
			color = Color3.fromRGB(238, 224, 186),
			material = Enum.Material.SmoothPlastic,
			parent = seedShop,
		})
		createPart({
			name = "Counter",
			size = Vector3.new(10.2, 2.2, 2.0),
			cframe = shopOrigin * CFrame.new(0, 1.9, 1.6),
			color = Color3.fromRGB(128, 84, 46),
			material = Enum.Material.Wood,
			parent = seedShop,
		})
		for _, xPost in ipairs({ -4.8, 4.8 }) do
			createPart({
				name = "AwningPost",
				size = Vector3.new(0.6, 5.6, 0.6),
				cframe = shopOrigin * CFrame.new(xPost, 3.6, 2.2),
				color = Color3.fromRGB(106, 68, 36),
				material = Enum.Material.Wood,
				parent = seedShop,
			})
		end
		-- Striped awning roof (fallback)
		for stripeIdx = 1, 6 do
			local xPos = -4.5 + (stripeIdx - 1) * 1.8
			local stripeColor = if stripeIdx % 2 == 1
				then Color3.fromRGB(232, 62, 62)
				else Color3.fromRGB(252, 248, 238)
			createPart({
				name = "AwningStripe" .. tostring(stripeIdx),
				size = Vector3.new(1.8, 0.45, 7.6),
				cframe = shopOrigin * CFrame.new(xPos, 6.4, -0.5) * CFrame.Angles(0.18, 0, 0),
				color = stripeColor,
				material = Enum.Material.Fabric,
				parent = seedShop,
			})
		end
	end

	local shopPromptPart = createPart({
		name = "PromptPart",
		size = Vector3.new(4, 3, 2.5),
		cframe = shopOrigin * CFrame.new(0, 2.6, 3.8),
		color = Color3.fromRGB(255, 206, 72),
		material = Enum.Material.Glass,
		transparency = if customShopTpl then 1 else 0.5,
		canCollide = false,
		parent = seedShop,
	})
	local shopPrompt = Instance.new("ProximityPrompt")
	shopPrompt.Name = "ShopPrompt"
	shopPrompt.ActionText = "Ouvrir Boutique"
	shopPrompt.ObjectText = "Boutique Brainrot"
	shopPrompt.HoldDuration = 0
	shopPrompt.MaxActivationDistance = 12
	shopPrompt.Parent = shopPromptPart

	createSignBoard({
		name = "ShopSign",
		cframe = shopOrigin
			* CFrame.new(0, if customShopTpl then 10.4 else 8.6, if customShopTpl then 0.2 else 2.2)
			* CFrame.Angles(0, math.pi, 0),
		size = Vector3.new(11, 2.4, 0.5),
		bgColor = Color3.fromRGB(142, 42, 42),
		textColor = Color3.fromRGB(255, 238, 128),
		doubleSided = true,
		text = "🛒 BOUTIQUE BRAINROT",
		face = Enum.NormalId.Front,
		postHeight = if customShopTpl then 1.2 else 1.6,
		parent = seedShop,
	})

	-- CentralAvenue along Z (X=0, width 16, spanning Z=-310..310)
	local avenueFolder = Instance.new("Folder")
	avenueFolder.Name = "CentralAvenue"
	avenueFolder.Parent = hub

	createPart({
		name = "RoadSurface",
		size = Vector3.new(16, 0.2, 620),
		cframe = CFrame.new(0, 0.1, 0),
		color = Color3.fromRGB(64, 68, 76),
		material = Enum.Material.Asphalt,
		parent = avenueFolder,
	})
	for _, xCurb in ipairs({ -8.5, 8.5 }) do
		createPart({
			name = "Curb",
			size = Vector3.new(1, 0.35, 620),
			cframe = CFrame.new(xCurb, 0.175, 0),
			color = Color3.fromRGB(186, 186, 178),
			material = Enum.Material.Concrete,
			parent = avenueFolder,
		})
	end
	for zDash = -300, 300, 20 do
		-- Exclut les bandes jaunes CenterDash qui tomberaient sous WeedZone ou WelcomePlaza
		if not isZRangeOverlappingExcludedHubZones(zDash - CENTER_DASH_HALF_LEN, zDash + CENTER_DASH_HALF_LEN) then
			createPart({
				name = "CenterDash",
				size = Vector3.new(0.6, 0.05, 8),
				cframe = CFrame.new(0, 0.22, zDash),
				color = Color3.fromRGB(245, 212, 82),
				material = Enum.Material.SmoothPlastic,
				canCollide = false,
				parent = avenueFolder,
			})
		end
	end

	WorldBuilder.BuildHubLeaderboard(hub)
	WorldBuilder.BuildStealArena(hub)
	sanitizeExistingHub(hub)
end

-- Construit de manière idempotente le monument de classements du Hub (Étape 20 + Rework 3D #24)
function WorldBuilder.BuildHubLeaderboard(hub: Instance): Model
	local existing = hub:FindFirstChild("HubLeaderboard")
	if existing and existing:IsA("Model") then
		existing:Destroy()
	end

	local origin = CFrame.new(0, 0, -28)
	local boardModel = Instance.new("Model")
	boardModel.Name = "HubLeaderboard"
	boardModel.Parent = hub

	local structuresFolder = ReplicatedStorage:FindFirstChild("Assets")
		and ReplicatedStorage.Assets:FindFirstChild("Structures")
	local customLbTpl = if structuresFolder then structuresFolder:FindFirstChild("HubLeaderboard") else nil

	if customLbTpl and customLbTpl:IsA("Model") then
		local shell = customLbTpl:Clone()
		shell.Name = "BlenderShell"
		-- Face avant Blender (+X) orientée vers +Z (Sud / joueur) par rotation -90° Y
		shell:PivotTo(origin * CFrame.Angles(0, -math.pi * 0.5, 0))
		shell.Parent = boardModel
		-- 2 colliders piliers invisibles laissant l'avenue centrale (16 studs) 100 % libre dessous
		for idx, xPost in ipairs({ -9.8, 9.8 }) do
			createPart({
				name = "PillarCollider_" .. tostring(idx),
				size = Vector3.new(2.4, 15.0, 2.4),
				cframe = origin * CFrame.new(xPost, 7.5, 0),
				color = Color3.fromRGB(58, 64, 82),
				transparency = 1,
				canCollide = true,
				parent = boardModel,
			})
		end
	else
		-- Fallback procédural si le modèle 3D Blender n'est pas encore présent
		for _, xPost in ipairs({ -9.2, 9.2 }) do
			createPart({
				name = "PostBase",
				size = Vector3.new(2.2, 0.8, 2.2),
				cframe = origin * CFrame.new(xPost, 0.4, 0),
				color = Color3.fromRGB(92, 96, 112),
				material = Enum.Material.Slate,
				parent = boardModel,
			})
			createPart({
				name = "Pillar",
				size = Vector3.new(1.3, 13.5, 1.3),
				cframe = origin * CFrame.new(xPost, 7.15, 0),
				color = Color3.fromRGB(58, 64, 82),
				material = Enum.Material.Metal,
				parent = boardModel,
			})
		end
	end

	local boardPart = createPart({
		name = "BoardPart",
		size = if customLbTpl then Vector3.new(17.4, 8.6, 0.35) else Vector3.new(18, 9, 0.8),
		cframe = origin * CFrame.new(0, if customLbTpl then 10.6 else 9.2, if customLbTpl then 0.85 else 0),
		color = Color3.fromRGB(22, 26, 38),
		material = Enum.Material.SmoothPlastic,
		canCollide = false,
		parent = boardModel,
	})

	local gui = Instance.new("SurfaceGui")
	gui.Name = "SurfaceGui"
	-- NormalId.Back pointe vers +Z (Sud = joueurs arrivant du Spawn & WeedZone) !
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.Parent = boardPart

	local bg = Instance.new("Frame")
	bg.Name = "Container"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.Size = UDim2.fromScale(1, 0.16)
	header.BackgroundColor3 = Color3.fromRGB(48, 36, 78)
	header.BorderSizePixel = 0
	header.Font = Enum.Font.GothamBlack
	header.TextScaled = true
	header.TextColor3 = Color3.fromRGB(255, 214, 72)
	header.Text = "🏆 CLASSEMENTS BRAINROT GARDEN"
	header.Parent = bg

	local waveList = Instance.new("TextLabel")
	waveList.Name = "WaveList"
	waveList.Position = UDim2.fromScale(0.02, 0.18)
	waveList.Size = UDim2.fromScale(0.47, 0.78)
	waveList.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
	waveList.BorderSizePixel = 0
	waveList.Font = Enum.Font.GothamBold
	waveList.TextSize = 22
	waveList.TextYAlignment = Enum.TextYAlignment.Top
	waveList.TextXAlignment = Enum.TextXAlignment.Left
	waveList.TextColor3 = Color3.fromRGB(235, 244, 255)
	waveList.Text = "🏆 TOP MEILLEURE VAGUE\nChargement..."
	waveList.Parent = bg

	local cashList = Instance.new("TextLabel")
	cashList.Name = "CashList"
	cashList.Position = UDim2.fromScale(0.51, 0.18)
	cashList.Size = UDim2.fromScale(0.47, 0.78)
	cashList.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
	cashList.BorderSizePixel = 0
	cashList.Font = Enum.Font.GothamBold
	cashList.TextSize = 22
	cashList.TextYAlignment = Enum.TextYAlignment.Top
	cashList.TextXAlignment = Enum.TextXAlignment.Left
	cashList.TextColor3 = Color3.fromRGB(255, 224, 112)
	cashList.Text = "💰 TOP PLUS RICHE JARDINIER\nChargement..."
	cashList.Parent = bg

	local promptPart = createPart({
		name = "PromptPart",
		size = Vector3.new(3.2, 2.8, 2.2),
		cframe = origin * CFrame.new(if customLbTpl then 9.7 else -9.2, 2.5, 1.8),
		color = Color3.fromRGB(255, 205, 65),
		material = Enum.Material.Neon,
		transparency = if customLbTpl then 1 else 0.35,
		canCollide = false,
		parent = boardModel,
	})
	local lbPrompt = Instance.new("ProximityPrompt")
	lbPrompt.Name = "LeaderboardPrompt"
	lbPrompt.ActionText = "Voir les Classements"
	lbPrompt.ObjectText = "Tableau des Records"
	lbPrompt.HoldDuration = 0
	lbPrompt.MaxActivationDistance = 14
	lbPrompt.RequiresLineOfSight = false
	lbPrompt.Parent = promptPart

	boardModel.PrimaryPart = boardPart
	return boardModel
end

-- Construit de manière idempotente l'arène PvP-lite « Steal a Seed » au centre du Hub (Étape 20 bis + Rework 3D #23)
function WorldBuilder.BuildStealArena(hub: Instance): Model
	local existing = hub:FindFirstChild("StealArena")
	if existing and existing:IsA("Model") then
		existing:Destroy()
	end

	local origin = CFrame.new(0, 0, -58)
	local arena = Instance.new("Model")
	arena.Name = "StealArena"
	arena.Parent = hub

	local structuresFolder = ReplicatedStorage:FindFirstChild("Assets")
		and ReplicatedStorage.Assets:FindFirstChild("Structures")
	local customArenaTpl = if structuresFolder then structuresFolder:FindFirstChild("StealArena") else nil
	local pedestal: BasePart

	if customArenaTpl and customArenaTpl:IsA("Model") then
		-- Enveloppe 3D Blender Obsidienne/Or/Violet (CanCollide = false pour 0 blocage convexe) + colliders propres
		local shell = customArenaTpl:Clone()
		shell.Name = "BlenderShell"
		shell:PivotTo(origin * CFrame.Angles(0, -math.pi * 0.5, 0))
		shell.Parent = arena

		-- Dalle de marche plate invisible (garantit une course fluide dans les 4 entrées N/S/E/O)
		createPart({
			name = "ArenaFloor",
			size = Vector3.new(34, 0.72, 34),
			cframe = origin * CFrame.new(0, 0.36, 0),
			color = Color3.fromRGB(36, 30, 52),
			transparency = 1,
			canCollide = true,
			parent = arena,
		})
		-- 4 colliders d'angle pour les pylônes monumentaux
		for idx, c in ipairs({
			{ sx = -1, sz = -1 },
			{ sx = 1, sz = -1 },
			{ sx = -1, sz = 1 },
			{ sx = 1, sz = 1 },
		}) do
			createPart({
				name = "CornerPillarCollider_" .. tostring(idx),
				size = Vector3.new(2.4, 9.0, 2.4),
				cframe = origin * CFrame.new(c.sx * 15.8, 4.5, c.sz * 15.8),
				color = Color3.fromRGB(48, 44, 72),
				transparency = 1,
				canCollide = true,
				parent = arena,
			})
		end
		pedestal = createPart({
			name = "CapsulePedestal",
			size = Vector3.new(2.2, 6.2, 6.2),
			cframe = origin * CFrame.new(0, 1.35, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			color = Color3.fromRGB(64, 52, 98),
			shape = Enum.PartType.Cylinder,
			transparency = 1,
			canCollide = true,
			parent = arena,
		})
	else
		-- Fallback procédural si le modèle 3D Blender n'est pas encore présent
		createPart({
			name = "ArenaFloor",
			size = Vector3.new(34, 0.5, 34),
			cframe = origin * CFrame.new(0, 0.25, 0),
			color = Color3.fromRGB(36, 30, 52),
			material = Enum.Material.Slate,
			parent = arena,
		})
		createPart({
			name = "ArenaInnerRing",
			size = Vector3.new(20, 0.55, 20),
			cframe = origin * CFrame.new(0, 0.3, 0),
			color = Color3.fromRGB(58, 42, 92),
			material = Enum.Material.SmoothPlastic,
			parent = arena,
		})
		local cornerSigns = {
			{ name = "NW", sx = -1, sz = -1 },
			{ name = "NE", sx = 1, sz = -1 },
			{ name = "SW", sx = -1, sz = 1 },
			{ name = "SE", sx = 1, sz = 1 },
		}
		for idx, c in ipairs(cornerSigns) do
			local trimColor = if idx % 2 == 1 then Color3.fromRGB(255, 198, 56) else Color3.fromRGB(228, 72, 210)
			createPart({
				name = "CornerTrimX_" .. c.name,
				size = Vector3.new(9, 0.35, 1.1),
				cframe = origin * CFrame.new(c.sx * 12.5, 0.58, c.sz * 16.5),
				color = trimColor,
				material = Enum.Material.Neon,
				canCollide = false,
				parent = arena,
			})
			createPart({
				name = "CornerTrimZ_" .. c.name,
				size = Vector3.new(1.1, 0.35, 9),
				cframe = origin * CFrame.new(c.sx * 16.5, 0.58, c.sz * 12.5),
				color = trimColor,
				material = Enum.Material.Neon,
				canCollide = false,
				parent = arena,
			})
			createPart({
				name = "CornerPillar_" .. tostring(idx),
				size = Vector3.new(1.8, 7.5, 1.8),
				cframe = origin * CFrame.new(c.sx * 16.0, 4.0, c.sz * 16.0),
				color = Color3.fromRGB(48, 44, 72),
				material = Enum.Material.Metal,
				parent = arena,
			})
			createPart({
				name = "CornerPillarBand_" .. tostring(idx),
				size = Vector3.new(2.05, 0.9, 2.05),
				cframe = origin * CFrame.new(c.sx * 16.0, 6.8, c.sz * 16.0),
				color = trimColor,
				material = Enum.Material.Neon,
				canCollide = false,
				parent = arena,
			})
		end
		pedestal = createPart({
			name = "CapsulePedestal",
			size = Vector3.new(1.8, 5.4, 5.4),
			cframe = origin * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			color = Color3.fromRGB(64, 52, 98),
			material = Enum.Material.SmoothPlastic,
			shape = Enum.PartType.Cylinder,
			parent = arena,
		})
		createPart({
			name = "PedestalNeonRing",
			size = Vector3.new(0.45, 5.8, 5.8),
			cframe = origin * CFrame.new(0, 1.95, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
			color = Color3.fromRGB(255, 205, 65),
			material = Enum.Material.Neon,
			shape = Enum.PartType.Cylinder,
			canCollide = false,
			parent = arena,
		})
	end

	createPart({
		name = "PedestalAnchor",
		size = Vector3.new(1, 1, 1),
		cframe = origin * CFrame.new(0, 4.1, 0),
		color = Color3.fromRGB(255, 215, 70),
		transparency = 1,
		canCollide = false,
		parent = arena,
	})

	local beacon = createPart({
		name = "BeaconBeam",
		size = Vector3.new(60, 2.2, 2.2),
		cframe = origin * CFrame.new(0, 31, 0) * CFrame.Angles(0, 0, math.pi * 0.5),
		color = Color3.fromRGB(255, 205, 65),
		material = Enum.Material.Neon,
		shape = Enum.PartType.Cylinder,
		transparency = 1,
		canCollide = false,
		parent = arena,
	})
	beacon.CanQuery = false

	createSignBoard({
		name = "StealArenaSign",
		cframe = origin * CFrame.new(0, if customArenaTpl then 8.9 else 6.2, -16.3),
		size = Vector3.new(17, 2.6, 0.5),
		bgColor = Color3.fromRGB(48, 22, 74),
		textColor = Color3.fromRGB(255, 224, 96),
		borderColor = Color3.fromRGB(230, 82, 220),
		doubleSided = true,
		text = "💎 ARÈNE STEAL A SEED — RAMÈNE LA CAPSULE CHEZ TOI !",
		face = Enum.NormalId.Front,
		postHeight = if customArenaTpl then 0 else 4.4,
		parent = arena,
	})

	-- Arche d'état en temps réel côté Sud (passante en dessous ; colonnes déjà sculptées dans BlenderShell)
	if not customArenaTpl then
		for _, xPost in ipairs({ -6.8, 6.8 }) do
			createPart({
				name = "StatusGatePost",
				size = Vector3.new(0.8, 6.8, 0.8),
				cframe = origin * CFrame.new(xPost, 3.6, 16.5),
				color = Color3.fromRGB(58, 50, 84),
				material = Enum.Material.Metal,
				parent = arena,
			})
		end
	end
	local statusBoard = createPart({
		name = "StatusBoard",
		size = Vector3.new(14.0, 2.4, 0.55),
		cframe = origin * CFrame.new(0, if customArenaTpl then 8.9 else 6.4, 16.3),
		color = Color3.fromRGB(24, 20, 42),
		material = Enum.Material.SmoothPlastic,
		canCollide = false,
		parent = arena,
	})
	attachSignFace(
		statusBoard,
		Enum.NormalId.Front,
		Color3.fromRGB(24, 20, 42),
		Color3.fromRGB(255, 205, 65),
		Color3.fromRGB(242, 246, 255),
		"💎 Prochaine Capsule : ...",
		"StatusLabel",
		"StatusGuiFront"
	)
	attachSignFace(
		statusBoard,
		Enum.NormalId.Back,
		Color3.fromRGB(24, 20, 42),
		Color3.fromRGB(255, 205, 65),
		Color3.fromRGB(242, 246, 255),
		"💎 Prochaine Capsule : ...",
		"StatusLabel",
		"StatusGuiBack"
	)

	arena.PrimaryPart = pedestal
	return arena
end

local function buildPlot(plotIndex: number, plotsFolder: Folder): Model
	local isWest = plotIndex <= 10
	local rowInColumn = if isWest then (plotIndex - 1) else (plotIndex - 11)
	local zPos = -270 + rowInColumn * 60
	local originCFrame = if isWest
		then CFrame.new(-114, 0, zPos) * CFrame.Angles(0, math.pi, 0)
		else CFrame.new(114, 0, zPos)

	local plotModel = Instance.new("Model")
	plotModel.Name = "Plot_" .. tostring(plotIndex)
	plotModel.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	plotModel:SetAttribute("PlotId", plotIndex)
	plotModel:SetAttribute("OwnerUserId", 0)
	plotModel.Parent = plotsFolder

	createPart({
		name = "OriginPart",
		size = Vector3.new(1, 1, 1),
		cframe = originCFrame,
		color = Color3.fromRGB(255, 255, 255),
		transparency = 1,
		canCollide = false,
		parent = plotModel,
	})

	-- Tiles (45 tiles: 5 rows x 9 cols)
	local tilesFolder = Instance.new("Folder")
	tilesFolder.Name = "Tiles"
	tilesFolder.Parent = plotModel

	local gridConfig = GameConfig.GRID
	local rows: number = gridConfig.ROWS or 5
	local cols: number = gridConfig.COLS or 9
	local spacing: number = gridConfig.CELL_SIZE or gridConfig.TILE_SPACING or 8

	for row = 1, rows do
		for col = 1, cols do
			local localPos: Vector3
			if type(gridConfig.GetLocalTilePosition) == "function" then
				local p = gridConfig.GetLocalTilePosition(row, col)
				localPos = Vector3.new(p.X, 0.5, p.Z)
			else
				localPos = Vector3.new((col - (cols + 1) * 0.5) * spacing, 0.5, (row - (rows + 1) * 0.5) * spacing)
			end

			local zoneTier: number = gridConfig.GetZoneTier(row, col)
			local isUnlocked = (zoneTier == 1)
			local tileColor: Color3
			local tileMaterial: Enum.Material
			if isUnlocked then
				tileMaterial = Enum.Material.Grass
				tileColor = if (row + col) % 2 == 0 then UNLOCKED_LIGHT_GREEN else UNLOCKED_DARK_GREEN
			else
				tileMaterial = Enum.Material.Slate
				tileColor = TIER_LOCKED_COLORS[zoneTier] or Color3.fromRGB(86, 102, 92)
			end

			local tile = createPart({
				name = string.format("Tile_%d_%d", row, col),
				size = Vector3.new(7.6, 1, 7.6),
				cframe = originCFrame * CFrame.new(localPos),
				color = tileColor,
				material = tileMaterial,
				parent = tilesFolder,
			})
			tile:SetAttribute("PlotId", plotIndex)
			tile:SetAttribute("Row", row)
			tile:SetAttribute("Col", col)
			tile:SetAttribute("ZoneTier", zoneTier)
			tile:SetAttribute("Unlocked", isUnlocked)
			tile:SetAttribute("Occupied", false)
			tile:SetAttribute("PlantId", "")
			tile:SetAttribute("HarvestReady", false)

			local clickDetector = Instance.new("ClickDetector")
			clickDetector.Name = "TileClick"
			clickDetector.MaxActivationDistance = 160
			clickDetector.Parent = tile

			local harvestPrompt = Instance.new("ProximityPrompt")
			harvestPrompt.Name = "HarvestPrompt"
			harvestPrompt.Enabled = false
			harvestPrompt.ActionText = "Récolter"
			harvestPrompt.ObjectText = "Plante"
			harvestPrompt.HoldDuration = 0
			harvestPrompt.MaxActivationDistance = 10
			harvestPrompt.Parent = tile
		end
	end

	-- Environment
	local envFolder = Instance.new("Folder")
	envFolder.Name = "Environment"
	envFolder.Parent = plotModel

	-- Dark garden soil bed beneath the 5x9 tile grid
	createPart({
		name = "GardenSoilBed",
		size = Vector3.new(72.6, 0.9, 40.6),
		cframe = originCFrame * CFrame.new(0, 0.45, 0),
		color = Color3.fromRGB(76, 52, 34),
		material = Enum.Material.Ground,
		parent = envFolder,
	})

	-- Driveway path along +Z side connecting CentralAvenue to the porch
	createPart({
		name = "DrivewayPath",
		size = Vector3.new(58, 0.25, 6),
		cframe = originCFrame * CFrame.new(-77, 0.125, 18.5),
		color = Color3.fromRGB(198, 188, 168),
		material = Enum.Material.Cobblestone,
		parent = envFolder,
	})

	-- Porch deck & white defense boundary line
	createPart({
		name = "PorchDeck",
		size = Vector3.new(11, 1, 44),
		cframe = originCFrame * CFrame.new(-42, 0.5, 0),
		color = Color3.fromRGB(145, 98, 58),
		material = Enum.Material.WoodPlanks,
		parent = envFolder,
	})
	createPart({
		name = "DefenseLine",
		size = Vector3.new(0.6, 0.1, 41),
		cframe = originCFrame * CFrame.new(-36.5, 1.03, 0),
		color = Color3.fromRGB(255, 255, 255),
		material = Enum.Material.SmoothPlastic,
		canCollide = false,
		parent = envFolder,
	})

	-- Centered cozy Brainrot farmhouse (localX = -54.5, localZ = 0) — utilise le cottage Blender 3D si présent
	local plotStructuresFolder = ReplicatedStorage:FindFirstChild("Assets")
		and ReplicatedStorage.Assets:FindFirstChild("Structures")
	local houseModel = Instance.new("Model")
	houseModel.Name = "House"
	houseModel.Parent = envFolder

	local customHouseTpl = if plotStructuresFolder then plotStructuresFolder:FindFirstChild("PlotHouse") else nil
	if customHouseTpl and customHouseTpl:IsA("Model") then
		local shell = customHouseTpl:Clone()
		shell.Name = "BlenderShell"
		-- Blender +X (façade porte) déjà aligné sur +X local de la parcelle (face au jardin)
		shell:PivotTo(originCFrame * CFrame.new(-54.5, 0, 0))
		for _, desc in ipairs(shell:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanTouch = false
				if desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
					desc.CastShadow = false
				end
			end
		end
		shell.Parent = houseModel
		if shell.PrimaryPart then
			houseModel.PrimaryPart = shell.PrimaryPart
		end
		-- Collider boîte propre empêchant de traverser la maison sans bloquer sur les avant-toits
		createPart({
			name = "HouseCollider",
			size = Vector3.new(13.2, 14, 28.4),
			cframe = originCFrame * CFrame.new(-54.5, 7, 0),
			color = Color3.fromRGB(255, 255, 255),
			transparency = 1,
			canCollide = true,
			parent = houseModel,
		})
	else
		createPart({
			name = "HouseFoundation",
			size = Vector3.new(14, 1.2, 30),
			cframe = originCFrame * CFrame.new(-54.5, 0.6, 0),
			color = Color3.fromRGB(165, 155, 145),
			material = Enum.Material.Concrete,
			parent = houseModel,
		})
		createPart({
			name = "HouseWalls",
			size = Vector3.new(13, 13, 28),
			cframe = originCFrame * CFrame.new(-54.5, 7.7, 0),
			color = Color3.fromRGB(246, 236, 206),
			material = Enum.Material.SmoothPlastic,
			parent = houseModel,
		})
		createWedgePart({
			name = "RoofFront",
			size = Vector3.new(30, 5.5, 7.5),
			cframe = originCFrame * CFrame.new(-50.75, 16.95, 0) * CFrame.Angles(0, -math.pi * 0.5, 0),
			color = Color3.fromRGB(185, 68, 52),
			material = Enum.Material.Slate,
			parent = houseModel,
		})
		createWedgePart({
			name = "RoofBack",
			size = Vector3.new(30, 5.5, 7.5),
			cframe = originCFrame * CFrame.new(-58.25, 16.95, 0) * CFrame.Angles(0, math.pi * 0.5, 0),
			color = Color3.fromRGB(185, 68, 52),
			material = Enum.Material.Slate,
			parent = houseModel,
		})
		createPart({
			name = "Chimney",
			size = Vector3.new(2.5, 6.5, 2.5),
			cframe = originCFrame * CFrame.new(-56.5, 18.8, -8.5),
			color = Color3.fromRGB(130, 62, 54),
			material = Enum.Material.Brick,
			parent = houseModel,
		})
		createPart({
			name = "ChimneyCap",
			size = Vector3.new(3.0, 0.5, 3.0),
			cframe = originCFrame * CFrame.new(-56.5, 22.25, -8.5),
			color = Color3.fromRGB(72, 68, 72),
			material = Enum.Material.Concrete,
			parent = houseModel,
		})

		-- Front door + frame + gold doorknob (+X garden side)
		createPart({
			name = "DoorFrame",
			size = Vector3.new(0.5, 7.6, 4.8),
			cframe = originCFrame * CFrame.new(-47.95, 4.9, 0),
			color = Color3.fromRGB(72, 42, 22),
			material = Enum.Material.Wood,
			parent = houseModel,
		})
		createPart({
			name = "FrontDoor",
			size = Vector3.new(0.6, 7.0, 4.0),
			cframe = originCFrame * CFrame.new(-47.85, 4.7, 0),
			color = Color3.fromRGB(108, 62, 32),
			material = Enum.Material.Wood,
			parent = houseModel,
		})
		createPart({
			name = "Doorknob",
			size = Vector3.new(0.4, 0.4, 0.4),
			cframe = originCFrame * CFrame.new(-47.45, 4.5, 1.3),
			color = Color3.fromRGB(255, 210, 60),
			material = Enum.Material.Metal,
			shape = Enum.PartType.Ball,
			parent = houseModel,
		})

		-- Warm glowing framed windows on both front and back walls
		local windowSpecs = {
			{ x = -47.95, y = 6.2 },
			{ x = -61.05, y = 5.5 },
		}
		for _, spec in ipairs(windowSpecs) do
			for _, zWin in ipairs({ -8.5, 8.5 }) do
				createPart({
					name = "WindowFrame",
					size = Vector3.new(0.5, 4.6, 4.6),
					cframe = originCFrame * CFrame.new(spec.x, spec.y, zWin),
					color = Color3.fromRGB(85, 52, 28),
					material = Enum.Material.Wood,
					parent = houseModel,
				})
				createPart({
					name = "WindowGlass",
					size = Vector3.new(0.6, 3.8, 3.8),
					cframe = originCFrame * CFrame.new(spec.x, spec.y, zWin),
					color = Color3.fromRGB(255, 232, 130),
					material = Enum.Material.Neon,
					parent = houseModel,
				})
				createPart({
					name = "WindowMullionV",
					size = Vector3.new(0.66, 3.8, 0.25),
					cframe = originCFrame * CFrame.new(spec.x, spec.y, zWin),
					color = Color3.fromRGB(85, 52, 28),
					material = Enum.Material.Wood,
					canCollide = false,
					parent = houseModel,
				})
				createPart({
					name = "WindowMullionH",
					size = Vector3.new(0.66, 0.25, 3.8),
					cframe = originCFrame * CFrame.new(spec.x, spec.y, zWin),
					color = Color3.fromRGB(85, 52, 28),
					material = Enum.Material.Wood,
					canCollide = false,
					parent = houseModel,
				})
			end
		end
	end

	-- Front & back owner signs (posés dans le bandeau crème libre au-dessus de la porte)
	local hasCustomHouse = customHouseTpl ~= nil and customHouseTpl:IsA("Model")
	createSignBoard({
		name = "HouseSign",
		cframe = originCFrame
			* CFrame.new(if hasCustomHouse then -47.80 else -47.55, if hasCustomHouse then 11.4 else 11.2, 0),
		size = Vector3.new(0.45, 2.6, 16.5),
		bgColor = Color3.fromRGB(88, 52, 26),
		textColor = Color3.fromRGB(255, 240, 120),
		borderColor = Color3.fromRGB(255, 215, 70),
		text = "🏡 Parcelle #" .. tostring(plotIndex) .. " — Libre",
		face = Enum.NormalId.Right,
		labelName = "SignLabel",
		postHeight = 0,
		parent = houseModel,
	})
	createSignBoard({
		name = "HouseSignBack",
		cframe = originCFrame
			* CFrame.new(if hasCustomHouse then -61.35 else -61.45, if hasCustomHouse then 11.4 else 11.2, 0),
		size = Vector3.new(0.45, 2.6, 16.5),
		bgColor = Color3.fromRGB(88, 52, 26),
		textColor = Color3.fromRGB(255, 240, 120),
		borderColor = Color3.fromRGB(255, 215, 70),
		text = "🏡 Parcelle #" .. tostring(plotIndex) .. " — Libre",
		face = Enum.NormalId.Left,
		labelName = "SignLabelBack",
		postHeight = 0,
		parent = houseModel,
	})

	-- Mini PorchMachine terminal tucked neatly on the porch (+Z side) — utilise le modèle Blender GW2 si présent
	local porchMachine = Instance.new("Model")
	porchMachine.Name = "PorchMachine"
	porchMachine.Parent = envFolder

	local customPorchTpl = if plotStructuresFolder then plotStructuresFolder:FindFirstChild("PorchMachine") else nil
	local porchScreen: Part
	if customPorchTpl and customPorchTpl:IsA("Model") then
		local shell = customPorchTpl:Clone()
		shell.Name = "BlenderShell"
		-- Posé sur PorchDeck (topY = 1.0) et légèrement orienté vers PorchSpawn
		shell:PivotTo(originCFrame * CFrame.new(-42.5, 1.0, 17) * CFrame.Angles(0, math.rad(-25), 0))
		for _, desc in ipairs(shell:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = true
				if desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
					desc.CastShadow = false
				end
			end
		end
		shell.Parent = porchMachine
		if shell.PrimaryPart then
			porchMachine.PrimaryPart = shell.PrimaryPart
		end
		porchScreen = createPart({
			name = "Screen",
			size = Vector3.new(2.8, 4.6, 2.8),
			cframe = originCFrame * CFrame.new(-42.5, 3.3, 17),
			color = Color3.fromRGB(68, 232, 255),
			transparency = 1,
			canCollide = false,
			parent = porchMachine,
		})
	else
		createPart({
			name = "Stand",
			size = Vector3.new(2.2, 2.8, 2.2),
			cframe = originCFrame * CFrame.new(-42.5, 2.4, 17),
			color = Color3.fromRGB(64, 78, 114),
			material = Enum.Material.Metal,
			parent = porchMachine,
		})
		porchScreen = createPart({
			name = "Screen",
			size = Vector3.new(1.8, 1.5, 1.8),
			cframe = originCFrame * CFrame.new(-42.5, 4.2, 17),
			color = Color3.fromRGB(68, 232, 255),
			material = Enum.Material.Neon,
			parent = porchMachine,
		})
	end
	local porchPrompt = Instance.new("ProximityPrompt")
	porchPrompt.Name = "MachinePrompt"
	porchPrompt.ActionText = "Ouvrir Machine Génétique"
	porchPrompt.ObjectText = "Mini Machine ADN"
	porchPrompt.HoldDuration = 0
	porchPrompt.MaxActivationDistance = 10
	porchPrompt.Parent = porchScreen

	-- PorchSpawn at (localX = -41, localY = 2, localZ = 0) facing +X local
	createPart({
		name = "PorchSpawn",
		size = Vector3.new(4, 1, 4),
		cframe = originCFrame * CFrame.new(-41, 2, 0) * CFrame.Angles(0, -math.pi * 0.5, 0),
		color = Color3.fromRGB(118, 255, 128),
		transparency = 1,
		canCollide = false,
		parent = envFolder,
	})

	-- Dense white picket fences & outer decorative bushes along localZ = -21.2 and +21.2
	-- Utilise le kit modulaire Blender PlotFenceStrip (2 MeshParts + 2 colliders au lieu de 62 Parts/parcelle!)
	local customFenceTpl = if plotStructuresFolder then plotStructuresFolder:FindFirstChild("PlotFenceStrip") else nil
	if customFenceTpl and customFenceTpl:IsA("Model") then
		for idx, sideSpec in ipairs({
			{ zCenter = 23.37, zLine = 21.2, yaw = 0 },
			{ zCenter = -23.37, zLine = -21.2, yaw = math.pi },
		}) do
			local strip = customFenceTpl:Clone()
			strip.Name = "PlotFenceStrip_" .. tostring(idx)
			strip:PivotTo(originCFrame * CFrame.new(0, 0, sideSpec.zCenter) * CFrame.Angles(0, sideSpec.yaw, 0))
			for _, desc in ipairs(strip:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Anchored = true
					desc.CanCollide = false
					desc.CanTouch = false
					if desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
						desc.CastShadow = false
					end
				end
			end
			strip.Parent = envFolder
			-- Collider bas fin sur la ligne de clôture (sautable facilement, 0 blocage sur les buissons)
			createPart({
				name = "FenceCollider_" .. tostring(idx),
				size = Vector3.new(74, 3.0, 0.7),
				cframe = originCFrame * CFrame.new(0, 1.5, sideSpec.zLine),
				color = Color3.fromRGB(255, 255, 255),
				transparency = 1,
				canCollide = true,
				parent = envFolder,
			})
		end
	else
		for _, zFence in ipairs({ -21.2, 21.2 }) do
			createPart({
				name = "FenceRailTop",
				size = Vector3.new(74, 0.3, 0.25),
				cframe = originCFrame * CFrame.new(0, 2.45, zFence),
				color = Color3.fromRGB(246, 246, 240),
				material = Enum.Material.Wood,
				parent = envFolder,
			})
			createPart({
				name = "FenceRailBottom",
				size = Vector3.new(74, 0.3, 0.25),
				cframe = originCFrame * CFrame.new(0, 1.15, zFence),
				color = Color3.fromRGB(246, 246, 240),
				material = Enum.Material.Wood,
				parent = envFolder,
			})
			for xP = -36, 36, 4 do
				createPart({
					name = "FencePicket",
					size = Vector3.new(0.55, 3.0, 0.3),
					cframe = originCFrame * CFrame.new(xP, 1.5, zFence),
					color = Color3.fromRGB(250, 250, 245),
					material = Enum.Material.Wood,
					parent = envFolder,
				})
			end
		end

		for _, zSide in ipairs({ -1, 1 }) do
			for _, xBush in ipairs({ -30, -14, 2, 18, 32 }) do
				createPart({
					name = "DecorativeBushMain",
					size = Vector3.new(4.2, 3.0, 4.2),
					cframe = originCFrame * CFrame.new(xBush, 1.3, zSide * 24.2),
					color = Color3.fromRGB(52, 134, 46),
					material = Enum.Material.Grass,
					shape = Enum.PartType.Ball,
					canCollide = false,
					parent = envFolder,
				})
				createPart({
					name = "DecorativeBushSmall",
					size = Vector3.new(2.6, 2.0, 2.6),
					cframe = originCFrame * CFrame.new(xBush + 1.6, 0.9, zSide * 24.8),
					color = Color3.fromRGB(64, 152, 54),
					material = Enum.Material.Grass,
					shape = Enum.PartType.Ball,
					canCollide = false,
					parent = envFolder,
				})
			end
		end
	end

	-- Spooky zombie graveyard (localX = +46) — utilise le kit cimetière Blender 3D si présent (28 Parts -> 1 MeshPart!)
	local graveyard = Instance.new("Model")
	graveyard.Name = "Graveyard"
	graveyard.Parent = envFolder

	createPart({
		name = "GraveyardGround",
		size = Vector3.new(20, 1, 44),
		cframe = originCFrame * CFrame.new(46, 0.5, 0),
		color = Color3.fromRGB(54, 48, 64),
		material = Enum.Material.Slate,
		parent = graveyard,
	})

	local customGraveTpl = if plotStructuresFolder then plotStructuresFolder:FindFirstChild("PlotGraveyard") else nil
	local hasCustomGrave = customGraveTpl ~= nil and customGraveTpl:IsA("Model")
	if hasCustomGrave and customGraveTpl then
		local shell = customGraveTpl:Clone()
		shell.Name = "BlenderShell"
		-- Blender +X (arche d'entrée) retourné 180° Y pour regarder -X vers la pelouse et la maison!
		shell:PivotTo(originCFrame * CFrame.new(46, 1.0, 0) * CFrame.Angles(0, math.pi, 0))
		for _, desc in ipairs(shell:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanTouch = false
				if desc.Transparency >= 0.99 or desc.Name == "Root" or desc.Name == "RootPart" then
					desc.CastShadow = false
				end
			end
		end
		shell.Parent = graveyard
		if shell.PrimaryPart then
			graveyard.PrimaryPart = shell.PrimaryPart
		end
	else
		local tombSpecs = {
			{ 44, -15, 0.08 },
			{ 49, -9, -0.06 },
			{ 45, -2, 0.05 },
			{ 51, 4, -0.09 },
			{ 44, 11, 0.07 },
			{ 49, 16, -0.05 },
		}
		for idx, spec in ipairs(tombSpecs) do
			local xT, zT, tilt = spec[1], spec[2], spec[3]
			local tiltCf = CFrame.Angles(tilt, 0, tilt * 0.5)
			createPart({
				name = "TombstoneBase" .. tostring(idx),
				size = Vector3.new(1.2, 3.8, 2.6),
				cframe = originCFrame * CFrame.new(xT, 2.7, zT) * tiltCf,
				color = Color3.fromRGB(115, 115, 128),
				material = Enum.Material.Concrete,
				canCollide = false,
				parent = graveyard,
			})
			createPart({
				name = "TombstoneCap" .. tostring(idx),
				size = Vector3.new(1.2, 0.85, 1.9),
				cframe = originCFrame * CFrame.new(xT, 4.9, zT) * tiltCf,
				color = Color3.fromRGB(115, 115, 128),
				material = Enum.Material.Concrete,
				canCollide = false,
				parent = graveyard,
			})
		end

		for idx, zTree in ipairs({ -16, 15 }) do
			createPart({
				name = "DeadTreeTrunk" .. tostring(idx),
				size = Vector3.new(9, 1.8, 1.8),
				cframe = originCFrame * CFrame.new(52, 5.0, zTree) * CFrame.Angles(0, 0, math.pi * 0.5 + 0.07),
				color = Color3.fromRGB(58, 44, 38),
				material = Enum.Material.Wood,
				shape = Enum.PartType.Cylinder,
				canCollide = false,
				parent = graveyard,
			})
			createPart({
				name = "DeadTreeBranch1_" .. tostring(idx),
				size = Vector3.new(4.2, 0.75, 0.75),
				cframe = originCFrame * CFrame.new(50.8, 7.6, zTree - 1.2) * CFrame.Angles(0.55, 0.25, 0.7),
				color = Color3.fromRGB(58, 44, 38),
				material = Enum.Material.Wood,
				canCollide = false,
				parent = graveyard,
			})
			createPart({
				name = "DeadTreeBranch2_" .. tostring(idx),
				size = Vector3.new(3.8, 0.7, 0.7),
				cframe = originCFrame * CFrame.new(53.0, 8.2, zTree + 1.3) * CFrame.Angles(-0.5, -0.2, -0.65),
				color = Color3.fromRGB(58, 44, 38),
				material = Enum.Material.Wood,
				canCollide = false,
				parent = graveyard,
			})
		end

		local crystalSpecs = {
			{ 40.5, -18.5, 0.4 },
			{ 41.5, 18.5, -0.5 },
			{ 53.5, 0, 0.2 },
		}
		for idx, spec in ipairs(crystalSpecs) do
			local xC, zC, rot = spec[1], spec[2], spec[3]
			createPart({
				name = "SpookyCrystal" .. tostring(idx),
				size = Vector3.new(1.5, 4.4, 1.5),
				cframe = originCFrame * CFrame.new(xC, 2.4, zC) * CFrame.Angles(rot * 0.4, rot, 0.22),
				color = Color3.fromRGB(165, 75, 255),
				material = Enum.Material.Neon,
				canCollide = false,
				parent = graveyard,
			})
			createPart({
				name = "SpookyCrystalShard" .. tostring(idx),
				size = Vector3.new(0.9, 2.5, 0.9),
				cframe = originCFrame * CFrame.new(xC + 0.9, 1.5, zC + 0.7) * CFrame.Angles(-0.25, rot, -0.3),
				color = Color3.fromRGB(165, 75, 255),
				material = Enum.Material.Neon,
				canCollide = false,
				parent = graveyard,
			})
		end
	end

	createSignBoard({
		name = "ZombieZoneSign",
		cframe = originCFrame * CFrame.new(
			if hasCustomGrave then 39.1 else 41.5,
			if hasCustomGrave then 10.6 else 5.2,
			if hasCustomGrave then 0 else -14.5
		),
		size = Vector3.new(0.5, 2.4, 10.5),
		bgColor = Color3.fromRGB(55, 24, 70),
		textColor = Color3.fromRGB(255, 210, 80),
		borderColor = Color3.fromRGB(220, 72, 255),
		text = "🧟 ZONE ZOMBIES",
		face = Enum.NormalId.Left,
		postHeight = if hasCustomGrave then 0 else 3.6,
		parent = graveyard,
	})

	-- Empty gameplay folders
	for _, folderName in ipairs({ "Plants", "Zombies", "Projectiles", "Orbs" }) do
		local f = Instance.new("Folder")
		f.Name = folderName
		f.Parent = plotModel
	end

	return plotModel
end

WorldBuilder.BuildPlot = buildPlot
WorldBuilder.SanitizeHub = sanitizeExistingHub

-- Applique les nettoyages & tags défensifs sur un GameWorld déjà présent (sans le reconstruire)
function WorldBuilder.SanitizeExistingWorld()
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	local hub = if gameWorld then gameWorld:FindFirstChild("Hub") else nil
	if hub then
		sanitizeExistingHub(hub)
	end
end

function WorldBuilder.BuildAll()
	buildRemotes()
	buildInputs()
	buildAssets()
	setupEnvironment()

	local gameWorld = clearAndCreateFolder(Workspace, "GameWorld")
	buildHub(gameWorld)

	clearAndCreateFolder(gameWorld, "Plots")
end

-- Au boot serveur sur un GameWorld déjà persisté dans Studio, nettoie le Hub existant et garantit SpinDNA
if RunService:IsServer() and RunService:IsRunning() then
	WorldBuilder.SanitizeExistingWorld()
end

return WorldBuilder
