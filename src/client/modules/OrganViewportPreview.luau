--!strict
--[[
	================================================================================
	OrganViewportPreview.luau — Aperçu 3D rotatif & Vue Explosée du Labo (Étape 33A)
	================================================================================
	Rôle du module :
	  - Construire un ViewportFrame autonome avec WorldModel, Camera et éclairage
	    studio doux pour afficher n'importe quelle plante pure ou hybride 3D.
	  - Assembler les 6 organes modulaires via PlantAssembler (`skipRig = true`
	    uniquement dans ce ViewportFrame client afin de pouvoir déplacer chaque
	    sous-modèle `Organ_<Slot>` indépendamment sans Motor6D).
	  - Gérer la machine à états de vue explosée (`Assembled` / `Exploding` /
	    `Exploded` / `Reassembling`), les 6 étiquettes projetées en `RenderStepped`
	    via `Camera:WorldToViewportPoint`, et la préservation de l'état éclaté
	    lors d'un aperçu donneur.
	  - Jouer les séquences animées côté client (`PlayGraftSequence` et
	    `PlayHybridBirthSequence`) avec anneau ADN néon et nettoyage strict via `Trove`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlantAssembler: any = (require :: any)(Shared:WaitForChild("PlantAssembler"))
local AssetRegistry: any = (require :: any)(Shared:WaitForChild("AssetRegistry"))
local VFXConfig: any = (require :: any)(Shared:WaitForChild("VFXConfig"))
local JuiceConfig: any = (require :: any)(Shared:WaitForChild("JuiceConfig"))
local Trove: any = (require :: any)(Shared:WaitForChild("Trove"))
local AudioManager: any = (require :: any)(script.Parent:WaitForChild("AudioManager"))

local OrganViewportPreview = {}

export type ExplodeState = "Assembled" | "Exploding" | "Exploded" | "Reassembling"

export type PreviewPillStyle = {
	bgColor: Color3?,
	bgTransparency: number?,
	textColor: Color3?,
	selectedBgColor: Color3?,
	selectedTextColor: Color3?,
	borderColor: Color3?,
	selectedBorderColor: Color3?,
	strokeEnabled: boolean?,
	textSize: number?,
}

export type PreviewStyleOptions = {
	backdropColor: Color3?,
	backdropTransparency: number?,
	hidePedestal: boolean?,
	ambient: Color3?,
	lightColor: Color3?,
	pillStyle: PreviewPillStyle?,
	frenchLabels: boolean?,
}

export type PreviewController = {
	Viewport: ViewportFrame,
	SetPlant: (primaryId: string, organs: { [string]: string }?, highlightSlot: string?, category: string?) -> (),
	SetStyle: (styleOpts: PreviewStyleOptions?) -> (),
	SetSpinEnabled: (enabled: boolean) -> (),
	IsSpinEnabled: () -> boolean,
	SetExploded: (enabled: boolean, immediate: boolean?) -> (),
	IsExploded: () -> boolean,
	IsAnimating: () -> boolean,
	SetParent: (newParent: GuiObject?) -> (),
	SetVisible: (visible: boolean) -> (),
	IsDestroyed: () -> boolean,
	Clear: () -> (),
	PlayGraftSequence: (
		primaryId: string,
		beforeOrgans: { [string]: string },
		afterOrgans: { [string]: string },
		changedSlot: string,
		category: string?,
		onDone: (() -> ())?
	) -> (),
	PlayHybridBirthSequence: (
		primaryId: string,
		finalOrgans: { [string]: string },
		category: string?,
		onDone: (() -> ())?
	) -> (),
	CancelSequences: () -> (),
	GetCurrentModel: () -> Model?,
	Destroy: () -> (),
}

type CachedModelEntry = {
	signature: string,
	model: Model,
	assembledCFrames: { [string]: CFrame },
	organBoundsBySlot: { [string]: { min: Vector3, max: Vector3 } },
	organPartsBySlot: { [string]: { BasePart } },
	graftBridges: { BasePart },
	baseCamCenter: Vector3,
	baseCamDistance: number,
}

local MAX_CACHED_MODELS = 8
local MAX_POOLED_CONTROLLERS = 4
local _controllerPool: { PreviewController } = {}

local ORGAN_SLOTS: { string } = { "Base", "Stem", "Core", "Limbs", "Head", "Hat" }

-- Offsets calibrés en espace local de PreviewPlant pour séparer les 6 organes dans le cadre
local EXPLODE_OFFSETS: { [string]: Vector3 } = {
	Base = Vector3.new(0, -0.55, -0.35),
	Stem = Vector3.new(-0.45, 0.05, -0.65),
	Core = Vector3.new(1.45, 0.45, 0),
	Limbs = Vector3.new(0.25, 0.25, 1.75),
	Head = Vector3.new(-0.35, 1.20, 0),
	Hat = Vector3.new(0, 1.95, 0),
}

-- Libellés compacts GW2 affichés sur la vue explosée (1 rôle par organe)
local EXPLODED_LABEL_ORDER: { { slot: string, text: string, frenchText: string } } = {
	{ slot = "Core", text = "Core: Dégâts", frenchText = "Cœur : Dégâts" },
	{ slot = "Limbs", text = "Limbs: Cadence", frenchText = "Bras : Cadence" },
	{ slot = "Stem", text = "Stem: PV", frenchText = "Tige : PV" },
	{ slot = "Base", text = "Base: Soleil", frenchText = "Racines : Soleil" },
	{ slot = "Head", text = "Head: Élément", frenchText = "Pétales : Élément" },
	{ slot = "Hat", text = "Hat: Trait", frenchText = "Coiffe : Trait" },
}

local DEFAULT_BACKDROP_COLOR = Color3.fromRGB(16, 20, 30)
local DEFAULT_BACKDROP_TRANSPARENCY = 0
local DEFAULT_AMBIENT = Color3.fromRGB(190, 200, 222)
local DEFAULT_LIGHT_COLOR = Color3.fromRGB(255, 248, 236)

local COLOR_SLATE_DEEP = Color3.fromRGB(24, 37, 51)
local COLOR_STEEL_MID = Color3.fromRGB(150, 174, 186)
local COLOR_GOLD = Color3.fromRGB(255, 216, 86)
local COLOR_CYAN = Color3.fromRGB(90, 228, 255)
local COLOR_TEXT_PRIMARY = Color3.fromRGB(244, 249, 255)
local COLOR_INK_OUTLINE = Color3.fromRGB(18, 30, 42)

-- Vérifie qu'un GuiObject et tous ses ancêtres GuiObject jusqu'à ScreenGui sont visibles
local function isHierarchyVisible(gui: GuiObject): boolean
	if not gui.Visible then
		return false
	end
	local cur: Instance? = gui.Parent
	while cur do
		if cur:IsA("ScreenGui") then
			return cur.Enabled
		elseif cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		cur = cur.Parent
	end
	return false
end

-- Collecte une seule fois les BaseParts visibles d'un organe pour éviter GetDescendants() en RenderStepped
local function collectVisibleOrganParts(organModel: Model): { BasePart }
	local parts: { BasePart } = {}
	for _, desc in ipairs(organModel:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "Root" and desc.Transparency < 1 then
			table.insert(parts, desc)
		end
	end
	return parts
end

-- Calcule la boîte englobante à partir d'une liste déjà cachée de BaseParts
local function computeBoundsFromParts(parts: { BasePart }, fallbackModel: Model): (Vector3, Vector3)
	local minV = Vector3.new(math.huge, math.huge, math.huge)
	local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
	local found = false

	for _, desc in ipairs(parts) do
		if desc.Parent and desc.Transparency < 1 then
			found = true
			local cf = desc.CFrame
			local half = desc.Size * 0.5
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local p = cf:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						minV = minV:Min(p)
						maxV = maxV:Max(p)
					end
				end
			end
		end
	end

	if not found then
		local cf, size = fallbackModel:GetBoundingBox()
		return cf.Position - size * 0.5, cf.Position + size * 0.5
	end
	return minV, maxV
end

-- Centre monde d'un sous-modèle d'organe depuis ses BaseParts en cache (0 GetDescendants)
local function getOrganCenterFromParts(parts: { BasePart }?, organModel: Model): Vector3
	if parts and #parts > 0 then
		local minV, maxV = computeBoundsFromParts(parts, organModel)
		if minV.X < math.huge and maxV.X > -math.huge then
			return (minV + maxV) * 0.5
		end
	end
	return organModel:GetPivot().Position
end

-- Vérifie si deux CFrame diffèrent au-delà d'un epsilon numérique
local function hasCFrameMoved(a: CFrame?, b: CFrame): boolean
	if a == nil then
		return true
	end
	if (a.Position - b.Position).Magnitude > 1e-4 then
		return true
	end
	if (1 - a.LookVector:Dot(b.LookVector)) > 1e-5 or (1 - a.UpVector:Dot(b.UpVector)) > 1e-5 then
		return true
	end
	return false
end

-- Vérifie si la taille du viewport a changé au-delà de 0.5 px
local function hasVec2Changed(a: Vector2, b: Vector2): boolean
	return math.abs(a.X - b.X) > 0.5 or math.abs(a.Y - b.Y) > 0.5
end

-- Sérialise uniquement l'espèce + les 6 organes (sans highlightSlot pour éviter tout rebuild 3D au clic)
local function buildModelSignature(primaryId: string, organs: { [string]: string }?): string
	local parts = { primaryId }
	if type(organs) == "table" then
		for _, slot in ipairs(ORGAN_SLOTS) do
			table.insert(parts, slot .. "=" .. tostring(organs[slot] or primaryId))
		end
	end
	return table.concat(parts, "|")
end

-- Tween propre d'un sous-modèle via CFrameValue suivie par Trove
local function tweenModelPivot(trove: any, organModel: Model, fromCF: CFrame, toCF: CFrame, info: TweenInfo): Tween
	organModel:PivotTo(fromCF)
	local cfVal = Instance.new("CFrameValue")
	cfVal.Value = fromCF
	cfVal.Parent = organModel
	trove:Add(cfVal)
	trove:Connect(cfVal:GetPropertyChangedSignal("Value"), function()
		if organModel.Parent then
			organModel:PivotTo(cfVal.Value)
		end
	end)
	local tween = TweenService:Create(cfVal, info, { Value = toCF })
	trove:Add(tween, "Cancel")
	tween:Play()
	return tween
end

-- Initialise le ViewportFrame 3D dans un conteneur parent
function OrganViewportPreview.Create(parent: GuiObject, styleOpts: PreviewStyleOptions?): PreviewController
	local mainTrove = Trove.new()
	local transitionTrove = mainTrove:Extend()
	local sequenceTrove = mainTrove:Extend()
	local fxTrove = mainTrove:Extend()
	local ancestryWatchTrove = mainTrove:Extend()
	local renderTrove = mainTrove:Extend()

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "OrganViewport3D"
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundColor3 = DEFAULT_BACKDROP_COLOR
	viewport.BackgroundTransparency = DEFAULT_BACKDROP_TRANSPARENCY
	viewport.Ambient = DEFAULT_AMBIENT
	viewport.LightColor = DEFAULT_LIGHT_COLOR
	viewport.LightDirection = Vector3.new(-0.8, -1.0, -0.5)
	viewport.Active = true
	viewport.ZIndex = 24
	viewport.Parent = parent
	mainTrove:Add(viewport)

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = viewport

	local worldModel = Instance.new("WorldModel")
	worldModel.Name = "PreviewWorld"
	worldModel.Parent = viewport

	-- Socle discret sous la plante dans le ViewportFrame pour ancrer la perspective
	local pedestal = Instance.new("Part")
	pedestal.Name = "LabPedestal"
	pedestal.Shape = Enum.PartType.Cylinder
	pedestal.Size = Vector3.new(0.22, 3.8, 3.8)
	pedestal.CFrame = CFrame.new(0, -0.11, 0) * CFrame.Angles(0, 0, math.rad(90))
	pedestal.Anchored = true
	pedestal.CanCollide = false
	pedestal.Material = Enum.Material.SmoothPlastic
	pedestal.Color = Color3.fromRGB(48, 56, 78)
	pedestal.Parent = worldModel

	local camera = Instance.new("Camera")
	camera.Name = "PreviewCamera"
	camera.FieldOfView = 34
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	-- Overlay des 6 pilules GW2 projetées uniquement en mode Exploded
	local labelsOverlay = Instance.new("Frame")
	labelsOverlay.Name = "ExplodedLabelsOverlay"
	labelsOverlay.Size = UDim2.fromScale(1, 1)
	labelsOverlay.BackgroundTransparency = 1
	labelsOverlay.BorderSizePixel = 0
	labelsOverlay.Visible = false
	labelsOverlay.Active = false
	labelsOverlay.ZIndex = 32
	labelsOverlay.Parent = viewport

	type PillEntry = {
		slot: string,
		pill: Frame,
		stroke: UIStroke,
		label: TextLabel,
		labelStroke: UIStroke,
		scale: UIScale,
	}
	local pillEntries: { [string]: PillEntry } = {}
	local pillRevealHidden: { [string]: boolean } = {}
	local currentStyleOpts: PreviewStyleOptions? = nil

	for _, info in ipairs(EXPLODED_LABEL_ORDER) do
		local pill = Instance.new("Frame")
		pill.Name = "ExplodedLabel_" .. info.slot
		pill.AnchorPoint = Vector2.new(0.5, 0.5)
		pill.Position = UDim2.fromScale(0.5, 0.5)
		pill.Size = UDim2.fromOffset(0, 20)
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.BackgroundColor3 = COLOR_SLATE_DEEP
		pill.BackgroundTransparency = 0.1
		pill.BorderSizePixel = 0
		pill.Active = false
		pill.Visible = false
		pill.ZIndex = 33
		pill.Parent = labelsOverlay

		local pillScale = Instance.new("UIScale")
		pillScale.Name = "PillBounceScale"
		pillScale.Scale = 1
		pillScale.Parent = pill

		local pillCorner = Instance.new("UICorner")
		pillCorner.CornerRadius = UDim.new(0, 7)
		pillCorner.Parent = pill

		local pillStroke = Instance.new("UIStroke")
		pillStroke.Color = COLOR_STEEL_MID
		pillStroke.Thickness = 1.4
		pillStroke.Transparency = 0.08
		pillStroke.Parent = pill

		local pillPad = Instance.new("UIPadding")
		pillPad.PaddingLeft = UDim.new(0, 7)
		pillPad.PaddingRight = UDim.new(0, 7)
		pillPad.Parent = pill

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Text"
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromOffset(0, 20)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 10
		lbl.TextColor3 = COLOR_TEXT_PRIMARY
		lbl.Text = info.text
		lbl.ZIndex = 34
		lbl.Parent = pill

		local lblStroke = Instance.new("UIStroke")
		lblStroke.Color = COLOR_INK_OUTLINE
		lblStroke.Thickness = 1.2
		lblStroke.Transparency = 0.2
		lblStroke.Parent = lbl

		pillEntries[info.slot] = {
			slot = info.slot,
			pill = pill,
			stroke = pillStroke,
			label = lbl,
			labelStroke = lblStroke,
			scale = pillScale,
		}
	end

	-- État interne du contrôleur & cache LRU de modèles (évite les rebuilds 3D sur mobile)
	local currentModel: Model? = nil
	local currentMountedSig = ""
	local currentModelDirty = false
	local currentHighlight: SelectionBox? = nil
	local activeHighlightSlot: string? = nil
	local assembledCFrames: { [string]: CFrame } = {}
	local organBoundsBySlot: { [string]: { min: Vector3, max: Vector3 } } = {}
	local organModelsBySlot: { [string]: Model } = {}
	local organPartsBySlot: { [string]: { BasePart } } = {}
	local graftBridges: { BasePart } = {}
	local modelCache: { [string]: CachedModelEntry } = {}
	local modelCacheOrder: { string } = {}

	local lastSignature = ""
	local spinEnabled = true
	local isDragging = false
	local activeDragInput: InputObject? = nil
	local lastDragX = 0
	local yawAngle = math.rad(22)

	local baseCamCenter = Vector3.new(0, 2.4, 0)
	local baseCamDistance = 9.5
	local camCenter = baseCamCenter
	local camDistance = baseCamDistance

	local explodeState: ExplodeState = "Assembled"
	local exploded = false
	local isSequencePlaying = false
	local transitionToken = 0
	local sequenceToken = 0
	local destroyed = false
	local cleaningUp = false

	-- Cache dirty-check pour ne recalculer les étiquettes explosées que lors d'un mouvement réel
	local lastCamCFrame: CFrame? = nil
	local lastModelPivot: CFrame? = nil
	local lastViewportSize: Vector2 = Vector2.zero
	local lastExplodeProgress: number = -1
	local lastProjectedModel: Model? = nil
	local forceLabelRefresh: boolean = true
	local isRenderConnected: boolean = false

	local function isAnimating(): boolean
		return isSequencePlaying or explodeState == "Exploding" or explodeState == "Reassembling"
	end

	local function updateCameraTransform()
		local pitch = math.rad(-14)
		local dir =
			Vector3.new(math.cos(pitch) * math.cos(yawAngle), -math.sin(pitch), math.cos(pitch) * math.sin(yawAngle))
		camera.CFrame = CFrame.lookAt(camCenter + dir * camDistance, camCenter)
	end

	-- Calcule la pose caméra explosée à partir de la BBox réelle des 6 organes éclatés
	local function getExplodedCameraPose(): (Vector3, number)
		local minV = Vector3.new(math.huge, math.huge, math.huge)
		local maxV = Vector3.new(-math.huge, -math.huge, -math.huge)
		local found = false
		for _, slot in ipairs(ORGAN_SLOTS) do
			local bounds = organBoundsBySlot[slot]
			if bounds then
				found = true
				local off = EXPLODE_OFFSETS[slot] or Vector3.zero
				minV = minV:Min(bounds.min + off)
				maxV = maxV:Max(bounds.max + off)
			end
		end
		if not found then
			return baseCamCenter + Vector3.new(0, 0.70, 0), baseCamDistance * 1.48
		end

		local expCenter = Vector3.new((minV.X + maxV.X) * 0.25, (minV.Y + maxV.Y) * 0.5, (minV.Z + maxV.Z) * 0.25)
		local expSize = maxV - minV
		local explodedMaxExtent = math.max(expSize.X, expSize.Y, expSize.Z, 3.5)
		local halfFovRad = math.rad(math.clamp(camera.FieldOfView, 20, 70) * 0.5)
		local tanHalf = math.max(0.15, math.tan(halfFovRad))
		local distY = ((expSize.Y * 0.5) / tanHalf) * 1.26
		local absSize = viewport.AbsoluteSize
		local aspect = if absSize.X > 1 and absSize.Y > 1 then (absSize.X / absSize.Y) else 1.0
		local distXZ = ((math.max(expSize.X, expSize.Z) * 0.5) / (math.max(0.65, aspect) * tanHalf)) * 1.26
		local expDist = math.clamp(math.max(baseCamDistance * 1.48, explodedMaxExtent * 2.25, distY, distXZ), 9.5, 22.0)
		return expCenter, expDist
	end

	local function getExplodedOrganCFrame(slot: string, baseCF: CFrame): CFrame
		local off = EXPLODE_OFFSETS[slot] or Vector3.zero
		return baseCF + off
	end

	local function setBridgesVisible(visible: boolean)
		local targetTrans = if visible then 0 else 1
		for _, bridge in ipairs(graftBridges) do
			if bridge.Parent then
				bridge.Transparency = targetTrans
			end
		end
	end

	local function updateLabelsStyle()
		local pillStyle = if currentStyleOpts then currentStyleOpts.pillStyle else nil
		local baseBg = if pillStyle and pillStyle.bgColor ~= nil then pillStyle.bgColor else COLOR_SLATE_DEEP
		local selBg = if pillStyle and pillStyle.selectedBgColor ~= nil then pillStyle.selectedBgColor else baseBg
		local bgTrans = if pillStyle and pillStyle.bgTransparency ~= nil then pillStyle.bgTransparency else 0.1
		local baseBorder = if pillStyle and pillStyle.borderColor ~= nil then pillStyle.borderColor else COLOR_STEEL_MID
		local selBorder = if pillStyle and pillStyle.selectedBorderColor ~= nil
			then pillStyle.selectedBorderColor
			else COLOR_GOLD
		local baseText = if pillStyle and pillStyle.textColor ~= nil then pillStyle.textColor else COLOR_TEXT_PRIMARY
		local selText = if pillStyle and pillStyle.selectedTextColor ~= nil
			then pillStyle.selectedTextColor
			else COLOR_GOLD
		local lblStrokeEnabled = if pillStyle and pillStyle.strokeEnabled ~= nil then pillStyle.strokeEnabled else true
		local lblTextSize = if pillStyle and pillStyle.textSize ~= nil then pillStyle.textSize else 10

		for slot, entry in pairs(pillEntries) do
			local isSel = (activeHighlightSlot == slot)
			entry.pill.BackgroundColor3 = if isSel then selBg else baseBg
			entry.pill.BackgroundTransparency = bgTrans
			entry.stroke.Color = if isSel then selBorder else baseBorder
			entry.stroke.Thickness = if isSel then 1.8 else 1.3
			entry.label.TextColor3 = if isSel then selText else baseText
			entry.label.TextSize = lblTextSize
			entry.labelStroke.Enabled = lblStrokeEnabled
		end
	end

	-- Applique ou réinitialise les options d'habillage opt-in du ViewportFrame et des pilules
	local function setStyle(nextStyleOpts: PreviewStyleOptions?)
		if destroyed then
			return
		end
		currentStyleOpts = nextStyleOpts
		viewport.BackgroundColor3 = if nextStyleOpts and nextStyleOpts.backdropColor ~= nil
			then nextStyleOpts.backdropColor
			else DEFAULT_BACKDROP_COLOR
		viewport.BackgroundTransparency = if nextStyleOpts and nextStyleOpts.backdropTransparency ~= nil
			then nextStyleOpts.backdropTransparency
			else DEFAULT_BACKDROP_TRANSPARENCY
		viewport.Ambient = if nextStyleOpts and nextStyleOpts.ambient ~= nil
			then nextStyleOpts.ambient
			else DEFAULT_AMBIENT
		viewport.LightColor = if nextStyleOpts and nextStyleOpts.lightColor ~= nil
			then nextStyleOpts.lightColor
			else DEFAULT_LIGHT_COLOR
		pedestal.Transparency = if nextStyleOpts and nextStyleOpts.hidePedestal == true then 1 else 0

		local useFrench = nextStyleOpts ~= nil and nextStyleOpts.frenchLabels == true
		for _, info in ipairs(EXPLODED_LABEL_ORDER) do
			local entry = pillEntries[info.slot]
			if entry then
				entry.label.Text = if useFrench then info.frenchText else info.text
			end
		end

		updateLabelsStyle()
	end

	-- Projette les 6 organes vers le ViewportFrame uniquement si caméra/modèle/viewport/état a changé
	local function updateExplodedLabels(force: boolean?)
		if not exploded or explodeState ~= "Exploded" or not currentModel or not isHierarchyVisible(viewport) then
			if labelsOverlay.Visible then
				labelsOverlay.Visible = false
			end
			lastExplodeProgress = if exploded then 1 else 0
			return
		end

		local curCamCF = camera.CFrame
		local curModelPivot = currentModel:GetPivot()
		local absSize = viewport.AbsoluteSize
		local curExplodeProgress = 1

		if
			not force
			and not forceLabelRefresh
			and labelsOverlay.Visible
			and lastProjectedModel == currentModel
			and not hasCFrameMoved(lastCamCFrame, curCamCF)
			and not hasCFrameMoved(lastModelPivot, curModelPivot)
			and not hasVec2Changed(lastViewportSize, absSize)
			and math.abs(lastExplodeProgress - curExplodeProgress) <= 1e-4
		then
			return
		end

		forceLabelRefresh = false
		lastCamCFrame = curCamCF
		lastModelPivot = curModelPivot
		lastViewportSize = absSize
		lastExplodeProgress = curExplodeProgress
		lastProjectedModel = currentModel

		labelsOverlay.Visible = true
		local camSize = camera.ViewportSize
		local aspectMod = 1.0
		if absSize.X > 1 and absSize.Y > 1 then
			local viewportAspect = absSize.Y / absSize.X
			local cameraAspect = math.max(0.01, camSize.X / math.max(1, camSize.Y))
			aspectMod = viewportAspect / cameraAspect
		end

		type ProjectedLabel = {
			slot: string,
			entry: PillEntry,
			x: number,
			y: number,
		}
		local projected: { ProjectedLabel } = {}

		for _, slot in ipairs(ORGAN_SLOTS) do
			local entry = pillEntries[slot]
			local organModel = organModelsBySlot[slot]
			if entry and organModel and organModel.Parent then
				local worldPos = getOrganCenterFromParts(organPartsBySlot[slot], organModel)
				local vpPoint, _onScreen = camera:WorldToViewportPoint(worldPos)
				if vpPoint.Z > 0 then
					local normX = vpPoint.X / math.max(1, camSize.X)
					local normY = vpPoint.Y / math.max(1, camSize.Y)
					local correctedX = (normX - 0.5) * aspectMod + 0.5
					table.insert(projected, {
						slot = slot,
						entry = entry,
						x = math.clamp(correctedX, 0.12, 0.88),
						y = math.clamp(normY, 0.08, 0.92),
					})
				else
					entry.pill.Visible = false
				end
			elseif entry then
				entry.pill.Visible = false
			end
		end

		-- Trie de haut en bas pour une séparation 2D stable sans jitter
		table.sort(projected, function(a: ProjectedLabel, b: ProjectedLabel): boolean
			if math.abs(a.y - b.y) > 0.002 then
				return a.y < b.y
			end
			return a.slot < b.slot
		end)

		-- Passe légère anti-chevauchement entre pilules proches (ex. Stem / Limbs)
		for _ = 1, 3 do
			for i = 1, #projected - 1 do
				for j = i + 1, #projected do
					local a = projected[i]
					local b = projected[j]
					local dx = b.x - a.x
					local dy = b.y - a.y
					if math.abs(dx) < 0.20 and math.abs(dy) < 0.068 then
						local pushY = (0.068 - math.abs(dy)) * 0.55 + 0.003
						if dy >= 0 then
							a.y -= pushY
							b.y += pushY
						else
							a.y += pushY
							b.y -= pushY
						end
						if math.abs(dx) < 0.12 then
							local pushX = (0.12 - math.abs(dx)) * 0.30
							if dx >= 0 then
								a.x -= pushX
								b.x += pushX
							else
								a.x += pushX
								b.x -= pushX
							end
						end
						a.x = math.clamp(a.x, 0.12, 0.88)
						a.y = math.clamp(a.y, 0.08, 0.92)
						b.x = math.clamp(b.x, 0.12, 0.88)
						b.y = math.clamp(b.y, 0.08, 0.92)
					end
				end
			end
		end

		for _, item in ipairs(projected) do
			item.entry.pill.Position = UDim2.fromScale(item.x, item.y)
			item.entry.pill.Visible = not pillRevealHidden[item.slot]
		end
	end

	local function applyHighlight(slotName: string?)
		activeHighlightSlot = if type(slotName) == "string" and slotName ~= "" then slotName else nil
		updateLabelsStyle()

		if currentHighlight then
			currentHighlight:Destroy()
			currentHighlight = nil
		end
		if not currentModel or not activeHighlightSlot then
			return
		end
		local organGroup = currentModel:FindFirstChild("Organ_" .. activeHighlightSlot)
		if organGroup then
			local box = Instance.new("SelectionBox")
			box.Name = "SelectedOrganHighlight"
			box.Color3 = Color3.fromRGB(255, 212, 72)
			box.LineThickness = 0.035
			box.SurfaceColor3 = Color3.fromRGB(255, 212, 72)
			box.SurfaceTransparency = 0.88
			box.Adornee = organGroup
			box.Parent = organGroup
			currentHighlight = box
		end
	end

	-- Applique la matière PBR de la catégorie esthétique sur le socle du Labo 3D
	local function applyCategoryPedestal(category: string?)
		if currentStyleOpts and currentStyleOpts.hidePedestal == true then
			pedestal.Transparency = 1
		end
		if type(category) ~= "string" or category == "" then
			pedestal.Material = Enum.Material.SmoothPlastic
			pedestal.MaterialVariant = ""
			pedestal.Color = Color3.fromRGB(48, 56, 78)
			return
		end
		local catSpec = VFXConfig.GetCategorySpec(category)
		pedestal.Material = catSpec.baseMaterial
		pedestal.MaterialVariant = catSpec.materialVariant
		pedestal.Color = Color3.fromRGB(48, 56, 78):Lerp(catSpec.accentColor, 0.72)
	end

	-- Détache ou détruit proprement le modèle courant (mise en cache LRU si intact)
	local function releaseCurrentModel()
		if currentHighlight then
			currentHighlight:Destroy()
			currentHighlight = nil
		end
		if not currentModel then
			return
		end
		local cached = if not currentModelDirty and currentMountedSig ~= "" then modelCache[currentMountedSig] else nil
		if cached and cached.model == currentModel then
			-- Restaure les pivots d'origine avant rangement hors écran
			for _, slot in ipairs(ORGAN_SLOTS) do
				local baseCF = cached.assembledCFrames[slot]
				local organModel = currentModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					organModel:PivotTo(baseCF)
				end
			end
			for _, bridge in ipairs(cached.graftBridges) do
				if bridge.Parent then
					bridge.Transparency = 0
				end
			end
			currentModel.Parent = nil
		else
			currentModel:Destroy()
		end
		currentModel = nil
		currentMountedSig = ""
		currentModelDirty = false
		table.clear(organModelsBySlot)
		table.clear(organPartsBySlot)
		lastProjectedModel = nil
		lastCamCFrame = nil
		lastModelPivot = nil
		forceLabelRefresh = true
	end

	-- Supprime toutes les entrées du cache LRU (appelé lors de la destruction complète)
	local function purgeModelCache()
		for sig, entry in pairs(modelCache) do
			if entry.model and entry.model ~= currentModel then
				entry.model:Destroy()
			end
			modelCache[sig] = nil
		end
		table.clear(modelCacheOrder)
	end

	-- Marque le modèle courant comme LRU le plus récent
	local function touchCacheOrder(sig: string)
		local existingIdx = table.find(modelCacheOrder, sig)
		if existingIdx then
			table.remove(modelCacheOrder, existingIdx)
		end
		table.insert(modelCacheOrder, sig)
		while #modelCacheOrder > MAX_CACHED_MODELS do
			local oldestSig = table.remove(modelCacheOrder, 1)
			if oldestSig then
				local oldEntry = modelCache[oldestSig]
				modelCache[oldestSig] = nil
				if oldEntry and oldEntry.model and oldEntry.model ~= currentModel then
					oldEntry.model:Destroy()
				end
			end
		end
	end

	-- Reconstruit ou réutilise depuis le pool LRU le modèle modulaire dans PreviewWorld avec `skipRig = true`
	local function mountModularModel(
		safeId: string,
		organs: { [string]: string }?,
		highlightSlot: string?,
		preserveYaw: boolean,
		skipCache: boolean?
	): Model?
		local sig = buildModelSignature(safeId, organs)
		releaseCurrentModel()
		table.clear(assembledCFrames)
		table.clear(organBoundsBySlot)
		table.clear(organModelsBySlot)
		table.clear(organPartsBySlot)
		table.clear(graftBridges)
		forceLabelRefresh = true

		if skipCache ~= true then
			local cached = modelCache[sig]
			if cached and cached.model then
				local reused = cached.model
				for slot, cf in pairs(cached.assembledCFrames) do
					assembledCFrames[slot] = cf
					local om = reused:FindFirstChild("Organ_" .. slot)
					if om and om:IsA("Model") then
						organModelsBySlot[slot] = om
						om:PivotTo(cf)
					end
				end
				for slot, parts in pairs(cached.organPartsBySlot) do
					organPartsBySlot[slot] = parts
				end
				for slot, bounds in pairs(cached.organBoundsBySlot) do
					organBoundsBySlot[slot] = bounds
				end
				for _, bridge in ipairs(cached.graftBridges) do
					table.insert(graftBridges, bridge)
					if bridge.Parent then
						bridge.Transparency = 0
					end
				end
				baseCamCenter = cached.baseCamCenter
				baseCamDistance = cached.baseCamDistance
				reused:PivotTo(CFrame.new(0, 0, 0))
				reused.Parent = worldModel
				currentModel = reused
				currentMountedSig = sig
				currentModelDirty = false
				touchCacheOrder(sig)
				if not preserveYaw then
					yawAngle = math.rad(22)
				end
				applyHighlight(highlightSlot)
				return reused
			end
		end

		local assembled: Model? = nil
		if typeof(PlantAssembler) == "table" and typeof(PlantAssembler.AssemblePlant) == "function" then
			assembled = PlantAssembler.AssemblePlant(safeId, organs, { forceModular = true, skipRig = true })
		end
		if not assembled and typeof(AssetRegistry) == "table" and typeof(AssetRegistry.ClonePlant) == "function" then
			assembled = AssetRegistry.ClonePlant(safeId, nil, nil, nil, organs)
		end
		if not assembled then
			return nil
		end

		assembled.Name = "PreviewPlant"
		assembled:PivotTo(CFrame.new(0, 0, 0))
		assembled.Parent = worldModel
		currentModel = assembled
		currentMountedSig = sig
		currentModelDirty = skipCache == true

		-- Mémorise la CFrame, les bornes et les BaseParts visibles des 6 sous-modèles Organ_*
		local allModelParts: { BasePart } = {}
		for _, slot in ipairs(ORGAN_SLOTS) do
			local organModel = assembled:FindFirstChild("Organ_" .. slot)
			if organModel and organModel:IsA("Model") then
				organModelsBySlot[slot] = organModel
				local oParts = collectVisibleOrganParts(organModel)
				organPartsBySlot[slot] = oParts
				for _, p in ipairs(oParts) do
					table.insert(allModelParts, p)
				end
				assembledCFrames[slot] = organModel:GetPivot()
				local oMin, oMax = computeBoundsFromParts(oParts, organModel)
				organBoundsBySlot[slot] = { min = oMin, max = oMax }
			end
		end

		-- Répertorie les ponts procéduraux GraftBridge_* pour les masquer en vue explosée
		for _, desc in ipairs(assembled:GetDescendants()) do
			if desc:IsA("BasePart") and string.sub(desc.Name, 1, 12) == "GraftBridge_" then
				table.insert(graftBridges, desc)
			end
		end

		local minV, maxV = computeBoundsFromParts(allModelParts, assembled)
		local center = (minV + maxV) * 0.5
		local size = maxV - minV
		local maxExtent = math.max(size.X, size.Y, size.Z, 2.5)
		baseCamCenter = Vector3.new(0, center.Y, 0)
		baseCamDistance = math.clamp(maxExtent * 1.95, 6.2, 15.0)
		if not preserveYaw then
			yawAngle = math.rad(22)
		end

		if skipCache ~= true then
			local prevEntry = modelCache[sig]
			if prevEntry and prevEntry.model and prevEntry.model ~= assembled then
				prevEntry.model:Destroy()
			end
			modelCache[sig] = {
				signature = sig,
				model = assembled,
				assembledCFrames = table.clone(assembledCFrames),
				organBoundsBySlot = table.clone(organBoundsBySlot),
				organPartsBySlot = table.clone(organPartsBySlot),
				graftBridges = table.clone(graftBridges),
				baseCamCenter = baseCamCenter,
				baseCamDistance = baseCamDistance,
			}
			touchCacheOrder(sig)
		end

		applyHighlight(highlightSlot)
		return assembled
	end

	-- Positionne immédiatement les organes et la caméra selon l'état éclaté/assemblé
	local function applyExplodePoseImmediate(enabled: boolean)
		if not currentModel then
			return
		end
		for _, slot in ipairs(ORGAN_SLOTS) do
			local baseCF = assembledCFrames[slot]
			local organModel = currentModel:FindFirstChild("Organ_" .. slot)
			if baseCF and organModel and organModel:IsA("Model") then
				local targetCF = if enabled then getExplodedOrganCFrame(slot, baseCF) else baseCF
				organModel:PivotTo(targetCF)
			end
		end
		setBridgesVisible(not enabled)
		if enabled then
			camCenter, camDistance = getExplodedCameraPose()
		else
			camCenter = baseCamCenter
			camDistance = baseCamDistance
		end
		updateCameraTransform()
		forceLabelRefresh = true
		updateExplodedLabels(true)
	end

	-- Tween fluide de caméra (centre + distance) géré par Trove
	local function tweenCameraPose(trove: any, targetCenter: Vector3, targetDist: number, info: TweenInfo)
		local startCenter = camCenter
		local startDist = camDistance
		local alphaVal = Instance.new("NumberValue")
		alphaVal.Value = 0
		alphaVal.Parent = viewport
		trove:Add(alphaVal)
		trove:Connect(alphaVal:GetPropertyChangedSignal("Value"), function()
			local t = alphaVal.Value
			camCenter = startCenter:Lerp(targetCenter, t)
			camDistance = startDist + (targetDist - startDist) * t
			updateCameraTransform()
		end)
		local tween = TweenService:Create(alphaVal, info, { Value = 1 })
		trove:Add(tween, "Cancel")
		tween:Play()
	end

	-- Helpers 3D pour ViewportFrame (ParticleEmitter ne rend pas dans ViewportFrame, on utilise des Parts 3D dans worldModel)
	local function getLabProfile(): any
		return JuiceConfig.GetEffectiveProfile(nil, "Eleve")
	end

	-- Anneau 3D local sur socket d'éjection / emboîtement d'un organe
	local function spawnSocketRing3D(trove: any, centerPos: Vector3, color: Color3, maxRadius: number)
		local ring = Instance.new("Part")
		ring.Name = "LabSocketRing3D"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = color
		ring.Transparency = 0.14
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.Size = Vector3.new(0.06, 0.5, 0.5)
		ring.CFrame = CFrame.new(centerPos) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = worldModel
		trove:Add(ring)

		local tw = TweenService:Create(ring, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.03, maxRadius * 2, maxRadius * 2),
			Transparency = 1,
		})
		trove:Add(tw, "Cancel")
		tw:Play()
		local cleanup = task.delay(0.34, function()
			if ring.Parent then
				ring:Destroy()
			end
		end)
		trove:Add(cleanup)
	end

	-- Éclats géométriques 3D étoilés dans PreviewWorld (substitution native aux particules pour ViewportFrame)
	local function spawn3DBurstShards(
		trove: any,
		centerPos: Vector3,
		isGoldOnly: boolean,
		shardCount: number,
		radiusScale: number
	)
		local palette: { Color3 } = if isGoldOnly
			then { COLOR_GOLD, Color3.fromRGB(255, 240, 165), Color3.fromRGB(255, 190, 55) }
			else { COLOR_CYAN, COLOR_GOLD, Color3.fromRGB(145, 245, 255) }

		local info = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for i = 1, shardCount do
			local phi = ((i - 0.5) / shardCount) * math.pi
			local theta = i * 2.39996
			local dir = Vector3.new(
				math.sin(phi) * math.cos(theta),
				math.cos(phi) * 0.85 + 0.15,
				math.sin(phi) * math.sin(theta)
			).Unit
			local shard = Instance.new("Part")
			shard.Name = "LabBurstShard3D_" .. tostring(i)
			shard.Shape = Enum.PartType.Block
			shard.Material = Enum.Material.Neon
			shard.Color = palette[((i - 1) % #palette) + 1]
			shard.Transparency = 0.08
			shard.Anchored = true
			shard.CanCollide = false
			shard.CanQuery = false
			shard.CanTouch = false
			local baseSz = 0.22 * radiusScale
			shard.Size = Vector3.new(baseSz, baseSz * 1.8, baseSz)
			local startCF = CFrame.new(centerPos + dir * 0.25)
				* CFrame.Angles(math.rad(45 + i * 23), math.rad(i * 37), math.rad(45))
			local endDist = (2.1 + (i % 3) * 0.55) * radiusScale
			local endCF = CFrame.new(centerPos + dir * endDist)
				* CFrame.Angles(math.rad(165 + i * 40), math.rad(i * 95), math.rad(135))
			shard.CFrame = startCF
			shard.Parent = worldModel
			trove:Add(shard)

			local tw = TweenService:Create(shard, info, {
				CFrame = endCF,
				Size = Vector3.new(0.04, 0.04, 0.04),
				Transparency = 1,
			})
			trove:Add(tw, "Cancel")
			tw:Play()
		end
	end

	-- Squash & stretch 3D non-uniforme sur un organe avec restauration garantie dans Trove
	local function playOrganSquashPop(trove: any, organModel: Model, intensity: number, durationSec: number)
		if intensity <= 0.05 then
			return
		end
		type PartOrig = { size: Vector3, relCF: CFrame }
		local origMap: { [BasePart]: PartOrig } = {}
		local pivot = organModel:GetPivot()
		for _, desc in ipairs(organModel:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Name ~= "Root" then
				origMap[desc] = {
					size = desc.Size,
					relCF = pivot:ToObjectSpace(desc.CFrame),
				}
			end
		end
		if next(origMap) == nil then
			return
		end

		local function applyScaleVec(sv: Vector3)
			if not organModel.Parent then
				return
			end
			local curPivot = organModel:GetPivot()
			for part, orig in pairs(origMap) do
				if part.Parent then
					part.Size = Vector3.new(
						math.max(0.05, orig.size.X * sv.X),
						math.max(0.05, orig.size.Y * sv.Y),
						math.max(0.05, orig.size.Z * sv.Z)
					)
					local scaledPos = Vector3.new(orig.relCF.X * sv.X, orig.relCF.Y * sv.Y, orig.relCF.Z * sv.Z)
					local rotOnly = orig.relCF - orig.relCF.Position
					part.CFrame = curPivot * CFrame.new(scaledPos) * rotOnly
				end
			end
		end

		trove:Add(function()
			applyScaleVec(Vector3.one)
		end)

		local squashAmp = math.clamp(0.24 * intensity, 0.06, 0.42)
		local squashVec = Vector3.new(1 + squashAmp, 1 - squashAmp * 0.92, 1 + squashAmp)
		local stretchVec = Vector3.new(1 - squashAmp * 0.45, 1 + squashAmp * 0.55, 1 - squashAmp * 0.45)

		local phaseVal = Instance.new("NumberValue")
		phaseVal.Value = 0
		phaseVal.Parent = organModel
		trove:Add(phaseVal)
		trove:Connect(phaseVal:GetPropertyChangedSignal("Value"), function()
			local p = phaseVal.Value
			if p <= 0.45 then
				local k = p / 0.45
				applyScaleVec(squashVec:Lerp(stretchVec, k))
			else
				local k = (p - 0.45) / 0.55
				applyScaleVec(stretchVec:Lerp(Vector3.one, k))
			end
		end)

		applyScaleVec(squashVec)
		local tw =
			TweenService:Create(phaseVal, TweenInfo.new(durationSec, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 1,
			})
		trove:Add(tw, "Cancel")
		tw:Play()
	end

	-- Flash anneau ADN néon cyan/or + éclats 3D (triple anneau en B/L5, double burst en L5)
	local function spawnDnaRingFlash(isGoldOnly: boolean, intensityOverride: number?)
		fxTrove:Clean()
		local intensity = intensityOverride or (tonumber(getLabProfile().labSquashAndBurst) or 1.0)
		local isHighJuice = intensity >= 0.6
		local isL5 = intensity >= 1.4

		local ringSpecs: { { color: Color3, rotZ: number, rotX: number, scale: number } } = if isGoldOnly
			then {
				{ color = COLOR_GOLD, rotZ = 16, rotX = 8, scale = 1.0 },
				{ color = Color3.fromRGB(255, 240, 165), rotZ = -16, rotX = -8, scale = 1.0 },
			}
			else {
				{ color = COLOR_CYAN, rotZ = 18, rotX = 6, scale = 1.0 },
				{ color = COLOR_GOLD, rotZ = -18, rotX = -6, scale = 1.0 },
			}

		if isHighJuice then
			table.insert(ringSpecs, {
				color = if isGoldOnly then Color3.fromRGB(255, 228, 120) else Color3.fromRGB(165, 245, 255),
				rotZ = 0,
				rotX = 24,
				scale = 1.18,
			})
		end

		local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local centerPos = baseCamCenter

		for idx, spec in ipairs(ringSpecs) do
			local ring = Instance.new("Part")
			ring.Name = "LabDnaRingFlash_" .. tostring(idx)
			ring.Shape = Enum.PartType.Cylinder
			ring.Material = Enum.Material.Neon
			ring.Color = spec.color
			ring.Transparency = 0.15
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.CanTouch = false
			ring.Size = Vector3.new(0.08, 1.2, 1.2)
			local startCF = CFrame.new(centerPos) * CFrame.Angles(math.rad(spec.rotX), 0, math.rad(90 + spec.rotZ))
			local endCF = CFrame.new(centerPos)
				* CFrame.Angles(math.rad(spec.rotX), math.rad(130), math.rad(90 + spec.rotZ))
			ring.CFrame = startCF
			ring.Parent = worldModel
			fxTrove:Add(ring)

			local endDiameter = 5.6 * spec.scale * (if isL5 then 1.15 else 1.0)
			local tween = TweenService:Create(ring, info, {
				Size = Vector3.new(0.04, endDiameter, endDiameter),
				Transparency = 1,
				CFrame = endCF,
			})
			fxTrove:Add(tween, "Cancel")
			tween:Play()
		end

		if isHighJuice then
			local shardCount = if isGoldOnly then (if isL5 then 16 else 10) else (if isL5 then 12 else 6)
			local shardRadius = if isL5 then 1.25 else 0.95
			spawn3DBurstShards(fxTrove, centerPos, isGoldOnly, shardCount, shardRadius)
			if isL5 and isGoldOnly then
				local wave2 = task.delay(0.11, function()
					if not destroyed then
						spawn3DBurstShards(fxTrove, centerPos, true, 14, 1.35)
					end
				end)
				fxTrove:Add(wave2)
			end
		end

		local cleanupThread = task.delay(0.56, function()
			if not destroyed then
				fxTrove:Clean()
			end
		end)
		fxTrove:Add(cleanupThread)
	end

	-- Bascule la vue explosée (anticipation micro-tremble + séparation Back.Out + étalement pilules)
	local function setExploded(enabled: boolean, immediate: boolean?)
		if destroyed or isSequencePlaying then
			return
		end

		transitionTrove:Clean()
		table.clear(pillRevealHidden)
		transitionToken += 1
		local myToken = transitionToken

		exploded = enabled

		if not currentModel then
			explodeState = if enabled then "Exploded" else "Assembled"
			labelsOverlay.Visible = false
			return
		end

		if immediate == true then
			explodeState = if enabled then "Exploded" else "Assembled"
			applyExplodePoseImmediate(enabled)
			return
		end

		local profile = getLabProfile()
		local intensity = tonumber(profile.labSquashAndBurst) or 1.0
		local duration = if enabled then 0.32 else 0.30
		local info = TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

		explodeState = if enabled then "Exploding" else "Reassembling"
		if not isSequencePlaying then
			AudioManager.PlayLab(if enabled then "Explode" else "Reassemble")
		end
		if enabled then
			setBridgesVisible(false)
			labelsOverlay.Visible = false
		else
			labelsOverlay.Visible = false
		end

		local function launchExplodeTweens()
			if destroyed or myToken ~= transitionToken or not currentModel then
				return
			end
			for _, slot in ipairs(ORGAN_SLOTS) do
				local baseCF = assembledCFrames[slot]
				local organModel = currentModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					local targetCF = if enabled then getExplodedOrganCFrame(slot, baseCF) else baseCF
					tweenModelPivot(transitionTrove, organModel, organModel:GetPivot(), targetCF, info)
				end
			end

			if enabled then
				local expCenter, expDist = getExplodedCameraPose()
				tweenCameraPose(transitionTrove, expCenter, expDist, info)
			else
				tweenCameraPose(transitionTrove, baseCamCenter, baseCamDistance, info)
			end

			local doneThread = task.delay(duration + 0.02, function()
				if destroyed or myToken ~= transitionToken or isSequencePlaying then
					return
				end
				explodeState = if enabled then "Exploded" else "Assembled"
				if not enabled then
					setBridgesVisible(true)
					forceLabelRefresh = true
					updateExplodedLabels(true)
					return
				end

				-- Révélation échelonnée + bounce UIScale des 6 pilules ExplodedLabel_* en B/L5
				if intensity >= 0.6 then
					for idx, labelInfo in ipairs(EXPLODED_LABEL_ORDER) do
						pillRevealHidden[labelInfo.slot] = true
						local entry = pillEntries[labelInfo.slot]
						if entry then
							entry.scale.Scale = 1
						end
						local revealThread = task.delay((idx - 1) * 0.032, function()
							if destroyed or myToken ~= transitionToken or explodeState ~= "Exploded" then
								return
							end
							pillRevealHidden[labelInfo.slot] = nil
							local e = pillEntries[labelInfo.slot]
							if e then
								e.scale.Scale = 0.62
								local popTw = TweenService:Create(
									e.scale,
									TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
									{ Scale = 1 }
								)
								transitionTrove:Add(popTw, "Cancel")
								popTw:Play()
							end
							forceLabelRefresh = true
							updateExplodedLabels(true)
						end)
						transitionTrove:Add(revealThread)
					end
				else
					forceLabelRefresh = true
					updateExplodedLabels(true)
				end
			end)
			transitionTrove:Add(doneThread)
		end

		-- Micro-frémissement d'anticipation (0.06 s) avant l'éclatement en B/L5
		if enabled and intensity >= 0.6 then
			local preThread = task.spawn(function()
				local jitterAmp = 0.055 * math.clamp(intensity, 0.5, 1.8)
				for step = 1, 3 do
					if destroyed or myToken ~= transitionToken or not currentModel then
						return
					end
					local dir = if step % 2 == 1 then 1 else -1
					for _, slot in ipairs(ORGAN_SLOTS) do
						local baseCF = assembledCFrames[slot]
						local organModel = currentModel:FindFirstChild("Organ_" .. slot)
						if baseCF and organModel and organModel:IsA("Model") then
							organModel:PivotTo(baseCF + Vector3.new(dir * jitterAmp, -jitterAmp * 0.5, 0))
						end
					end
					task.wait(0.02)
				end
				for _, slot in ipairs(ORGAN_SLOTS) do
					local baseCF = assembledCFrames[slot]
					local organModel = if currentModel then currentModel:FindFirstChild("Organ_" .. slot) else nil
					if baseCF and organModel and organModel:IsA("Model") then
						organModel:PivotTo(baseCF)
					end
				end
				launchExplodeTweens()
			end)
			transitionTrove:Add(preThread)
		else
			launchExplodeTweens()
		end
	end

	-- Met à jour le modèle 3D affiché tout en préservant l'état explosé et en protégeant les animations actives
	local function setPlant(primaryId: string, organs: { [string]: string }?, highlightSlot: string?, category: string?)
		applyCategoryPedestal(category)

		-- Ne jamais écraser une séquence ou transition active par un Refresh passif
		if isAnimating() then
			return
		end

		local safeId = if type(primaryId) == "string" and primaryId ~= "" then primaryId else "PistoSigma"
		local sig = buildModelSignature(safeId, organs)
		if sig == lastSignature and currentModel ~= nil then
			applyHighlight(highlightSlot)
			return
		end
		lastSignature = sig

		local hadModel = (currentModel ~= nil)
		local assembled = mountModularModel(safeId, organs, highlightSlot, hadModel)
		if not assembled then
			return
		end

		-- Préserve l'état explosé lors d'un changement de plante ou d'un aperçu donneur
		if exploded then
			explodeState = "Exploded"
			applyExplodePoseImmediate(true)
		else
			explodeState = "Assembled"
			applyExplodePoseImmediate(false)
		end
	end

	-- Séquence animée de greffe d'organe (anticipation -> explode -> pullback & éjection 3D -> entrée + squash -> cascade + triple ADN)
	local function playGraftSequence(
		primaryId: string,
		beforeOrgans: { [string]: string },
		afterOrgans: { [string]: string },
		changedSlot: string,
		category: string?,
		onDone: (() -> ())?
	)
		if destroyed then
			return
		end

		transitionTrove:Clean()
		sequenceTrove:Clean()
		table.clear(pillRevealHidden)
		transitionToken += 1
		sequenceToken += 1
		local myToken = sequenceToken

		isSequencePlaying = true
		exploded = false
		explodeState = "Assembled"
		labelsOverlay.Visible = false

		local safeId = if type(primaryId) == "string" and primaryId ~= "" then primaryId else "PistoSigma"
		local slotKey = if type(changedSlot) == "string" and changedSlot ~= "" then changedSlot else "Core"
		applyCategoryPedestal(category)

		local profile = getLabProfile()
		local intensity = tonumber(profile.labSquashAndBurst) or 1.0
		local isJuicy = intensity >= 0.6

		local thread = task.spawn(function()
			local function isAborted(): boolean
				return destroyed or myToken ~= sequenceToken
			end

			-- Montage du modèle initial (`beforeOrgans`) avec `skipRig = true` (hors cache LRU)
			local beforeModel = mountModularModel(safeId, beforeOrgans, slotKey, currentModel ~= nil, true)
			if not beforeModel or isAborted() then
				isSequencePlaying = false
				if onDone and not isAborted() then
					onDone()
				end
				return
			end

			applyExplodePoseImmediate(false)
			setBridgesVisible(false)

			-- Micro-tremble anticipation avant éclatement (B/L5)
			if isJuicy then
				local amp = 0.05 * math.clamp(intensity, 0.5, 1.8)
				for step = 1, 2 do
					if isAborted() then
						return
					end
					local sign = if step == 1 then 1 else -1
					for _, slot in ipairs(ORGAN_SLOTS) do
						local bCF = assembledCFrames[slot]
						local om = beforeModel:FindFirstChild("Organ_" .. slot)
						if bCF and om and om:IsA("Model") then
							om:PivotTo(bCF + Vector3.new(sign * amp, -amp * 0.4, 0))
						end
					end
					task.wait(0.025)
				end
				for _, slot in ipairs(ORGAN_SLOTS) do
					local bCF = assembledCFrames[slot]
					local om = beforeModel:FindFirstChild("Organ_" .. slot)
					if bCF and om and om:IsA("Model") then
						om:PivotTo(bCF)
					end
				end
			end

			-- Phase 1 (0.28s Back Out) : Éclatement élastique des 6 organes + zoom arrière caméra
			AudioManager.PlayLab("Explode")
			local phase1Info = TweenInfo.new(
				0.28,
				if isJuicy then Enum.EasingStyle.Back else Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out
			)
			for _, slot in ipairs(ORGAN_SLOTS) do
				local baseCF = assembledCFrames[slot]
				local organModel = beforeModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					tweenModelPivot(sequenceTrove, organModel, baseCF, getExplodedOrganCFrame(slot, baseCF), phase1Info)
				end
			end
			local expCenter, expDist = getExplodedCameraPose()
			tweenCameraPose(sequenceTrove, expCenter, expDist, phase1Info)
			task.wait(0.28)
			if isAborted() then
				return
			end

			-- Phase 2 : Anticipation pullback + sortie tournoyante + anneau 3D dans WorldModel
			local oldOrgan = beforeModel:FindFirstChild("Organ_" .. slotKey)
			if oldOrgan and oldOrgan:IsA("Model") then
				local oldStartCF = oldOrgan:GetPivot()
				if isJuicy then
					local pullbackDir = if slotKey == "Core"
						then Vector3.new(-0.35, -0.12, -0.25)
						else Vector3.new(0, -0.15, -0.35)
					local pullCF = oldStartCF + pullbackDir * math.clamp(intensity, 0.6, 1.5)
					tweenModelPivot(
						sequenceTrove,
						oldOrgan,
						oldStartCF,
						pullCF,
						TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					)
					task.wait(0.07)
					if isAborted() then
						return
					end
					oldStartCF = pullCF
					spawnSocketRing3D(sequenceTrove, oldStartCF.Position, COLOR_CYAN, 1.55)
				end

				AudioManager.PlayLab("OldOrganOut")
				local exitDelta = if slotKey == "Core" then Vector3.new(2.8, 1.1, 2.2) else Vector3.new(0, 1.25, 3.2)
				local spinMult = math.clamp(intensity, 0.5, 1.8)
				local exitCF = (oldStartCF + exitDelta)
					* CFrame.Angles(math.rad(16 * spinMult), math.rad(135 * spinMult), math.rad(32 * spinMult))
				local phase2Info = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				tweenModelPivot(sequenceTrove, oldOrgan, oldStartCF, exitCF, phase2Info)
			end
			task.wait(0.26)
			if isAborted() then
				return
			end

			-- Phase 3 (swap modèle `afterOrgans`) : Entrée overshoot + anneau socket 3D + squash/impact pop à l'emboîtement
			sequenceTrove:Clean()
			lastSignature = buildModelSignature(safeId, afterOrgans)
			local afterModel = mountModularModel(safeId, afterOrgans, slotKey, true, true)
			if not afterModel or isAborted() then
				isSequencePlaying = false
				if onDone and not isAborted() then
					onDone()
				end
				return
			end

			setBridgesVisible(false)
			AudioManager.PlayLab("NewOrganIn")
			camCenter, camDistance = getExplodedCameraPose()
			updateCameraTransform()

			local newOrganRef: Model? = nil
			local newOrganTargetPos: Vector3? = nil
			for _, slot in ipairs(ORGAN_SLOTS) do
				local baseCF = assembledCFrames[slot]
				local organModel = afterModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					local explodedCF = getExplodedOrganCFrame(slot, baseCF)
					if slot == slotKey then
						newOrganRef = organModel
						newOrganTargetPos = explodedCF.Position
						local enterDelta = if slotKey == "Core"
							then Vector3.new(2.8, 1.1, -2.4)
							else Vector3.new(0, 1.25, -3.2)
						local enterSpin = math.clamp(intensity, 0.5, 1.8)
						local enterCF = (explodedCF + enterDelta)
							* CFrame.Angles(
								math.rad(-14 * enterSpin),
								math.rad(-110 * enterSpin),
								math.rad(-26 * enterSpin)
							)
						local phase3Info = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
						tweenModelPivot(sequenceTrove, organModel, enterCF, explodedCF, phase3Info)
					else
						organModel:PivotTo(explodedCF)
					end
				end
			end
			task.wait(0.28)
			if isAborted() then
				return
			end

			-- Impact pop 3D + halo socket doré au moment exact où le nouvel organe se verrouille
			if isJuicy and newOrganRef and newOrganTargetPos then
				spawnSocketRing3D(sequenceTrove, newOrganTargetPos, COLOR_GOLD, 1.85)
				playOrganSquashPop(sequenceTrove, newOrganRef, intensity, 0.14)
				task.wait(0.14)
				if isAborted() then
					return
				end
			end

			-- Phase 4 : Réassemblage en cascade (0.04 s d'écart en B/L5) + triple anneau ADN 3D
			AudioManager.PlayLab("Reassemble")
			local staggerSec = if isJuicy then 0.04 else 0
			local pieceDur = if isJuicy then 0.30 else 0.34
			local camDur = pieceDur + (#ORGAN_SLOTS - 1) * staggerSec
			tweenCameraPose(
				sequenceTrove,
				baseCamCenter,
				baseCamDistance,
				TweenInfo.new(camDur, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			)

			local phase4Info = TweenInfo.new(pieceDur, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for idx, slot in ipairs(ORGAN_SLOTS) do
				if isAborted() then
					return
				end
				local baseCF = assembledCFrames[slot]
				local organModel = afterModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					tweenModelPivot(sequenceTrove, organModel, organModel:GetPivot(), baseCF, phase4Info)
				end
				if staggerSec > 0 and idx < #ORGAN_SLOTS then
					task.wait(staggerSec)
				end
			end

			spawnDnaRingFlash(false, intensity)
			task.wait(pieceDur)
			if isAborted() then
				return
			end

			setBridgesVisible(true)
			exploded = false
			explodeState = "Assembled"
			isSequencePlaying = false
			labelsOverlay.Visible = false
			if onDone then
				onDone()
			end
		end)
		sequenceTrove:Add(thread)
	end

	-- Séquence animée de naissance d'hybride : convergence spirale des 6 organes + éclats 3D géométriques
	local function playHybridBirthSequence(
		primaryId: string,
		finalOrgans: { [string]: string },
		category: string?,
		onDone: (() -> ())?
	)
		if destroyed then
			return
		end

		transitionTrove:Clean()
		sequenceTrove:Clean()
		table.clear(pillRevealHidden)
		transitionToken += 1
		sequenceToken += 1
		local myToken = sequenceToken

		isSequencePlaying = true
		exploded = false
		explodeState = "Assembled"
		labelsOverlay.Visible = false

		local safeId = if type(primaryId) == "string" and primaryId ~= "" then primaryId else "PistoSigma"
		applyCategoryPedestal(category)

		local profile = getLabProfile()
		local intensity = tonumber(profile.labSquashAndBurst) or 1.0
		local isJuicy = intensity >= 0.6

		local thread = task.spawn(function()
			local function isAborted(): boolean
				return destroyed or myToken ~= sequenceToken
			end

			lastSignature = buildModelSignature(safeId, finalOrgans)
			local finalModel = mountModularModel(safeId, finalOrgans, nil, currentModel ~= nil, true)
			if not finalModel or isAborted() then
				isSequencePlaying = false
				if onDone and not isAborted() then
					onDone()
				end
				return
			end

			setBridgesVisible(false)
			camCenter, camDistance = getExplodedCameraPose()
			updateCameraTransform()

			-- Place immédiatement les 6 organes écartés (x1.65) pour la convergence en spirale
			local scatteredOffsets: { [string]: Vector3 } = {}
			for idx, slot in ipairs(ORGAN_SLOTS) do
				local baseCF = assembledCFrames[slot]
				local organModel = finalModel:FindFirstChild("Organ_" .. slot)
				if baseCF and organModel and organModel:IsA("Model") then
					local rawOff = EXPLODE_OFFSETS[slot] or Vector3.zero
					local scatterOff = if slot == "Stem" then Vector3.new(-1.35, 0.75, -1.2) else rawOff * 1.65
					local rotSign = if idx % 2 == 0 then 1 else -1
					scatteredOffsets[slot] = scatterOff
					local startCF = (baseCF + scatterOff)
						* CFrame.Angles(math.rad(12 * rotSign), math.rad(28 * rotSign), math.rad(-12 * rotSign))
					organModel:PivotTo(startCF)
				end
			end

			-- Phase 1 : Convergence spirale en cascade (0.46 s par pièce, décalage 0.05 s)
			local staggerSec = 0.05
			local pieceDur = 0.46
			local totalCamDur = pieceDur + (#ORGAN_SLOTS - 1) * staggerSec
			tweenCameraPose(
				sequenceTrove,
				baseCamCenter,
				baseCamDistance,
				TweenInfo.new(totalCamDur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			)

			local spiralInfo = TweenInfo.new(pieceDur, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for idx, slot in ipairs(ORGAN_SLOTS) do
				if isAborted() then
					return
				end
				local baseCF = assembledCFrames[slot]
				local scatterOff = scatteredOffsets[slot]
				local organModel = finalModel:FindFirstChild("Organ_" .. slot)
				if baseCF and scatterOff and organModel and organModel:IsA("Model") then
					local rotSign = if idx % 2 == 0 then 1 else -1
					local spiralAmp = if isJuicy then math.rad(115 * math.clamp(intensity, 0.6, 1.7)) else math.rad(25)
					local progVal = Instance.new("NumberValue")
					progVal.Value = 0
					progVal.Parent = organModel
					sequenceTrove:Add(progVal)
					sequenceTrove:Connect(progVal:GetPropertyChangedSignal("Value"), function()
						if not organModel.Parent then
							return
						end
						local t = progVal.Value
						local invT = 1 - t
						local yawSpin = rotSign * spiralAmp * invT
						local rotatedOff = CFrame.Angles(0, yawSpin, 0):VectorToWorldSpace(scatterOff * invT)
						local tiltCF =
							CFrame.Angles(math.rad(12 * rotSign * invT), yawSpin * 0.55, math.rad(-12 * rotSign * invT))
						organModel:PivotTo((baseCF + rotatedOff) * tiltCF)
					end)
					local tw = TweenService:Create(progVal, spiralInfo, { Value = 1 })
					sequenceTrove:Add(tw, "Cancel")
					tw:Play()
				end
				if idx < #ORGAN_SLOTS then
					task.wait(staggerSec)
				end
			end

			task.wait(pieceDur)
			if isAborted() then
				return
			end

			setBridgesVisible(true)

			-- Phase 2 : Triple anneau ADN doré + burst d'éclats géométriques 3D dans PreviewWorld
			AudioManager.PlayLab("HybridBirth")
			spawnDnaRingFlash(true, intensity)
			if isJuicy then
				playOrganSquashPop(sequenceTrove, finalModel, intensity * 0.75, 0.18)
			end
			task.wait(0.32)
			if isAborted() then
				return
			end

			exploded = false
			explodeState = "Assembled"
			isSequencePlaying = false
			labelsOverlay.Visible = false
			if onDone then
				onDone()
			end
		end)
		sequenceTrove:Add(thread)
	end

	-- Annule proprement toute séquence ou transition 3D en cours et restaure la pose assemblée
	local function cancelSequences()
		if destroyed then
			return
		end
		transitionToken += 1
		sequenceToken += 1
		transitionTrove:Clean()
		sequenceTrove:Clean()
		fxTrove:Clean()
		table.clear(pillRevealHidden)
		isSequencePlaying = false
		exploded = false
		explodeState = "Assembled"
		labelsOverlay.Visible = false
		if currentModel then
			applyExplodePoseImmediate(false)
		else
			camCenter = baseCamCenter
			camDistance = baseCamDistance
			updateCameraTransform()
		end
	end

	-- Rotation manuelle par glisser souris / doigt dans le ViewportFrame (suivi par InputObject anti-multi-touch)
	mainTrove:Connect(viewport.InputBegan, function(input: InputObject)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if not isDragging then
				isDragging = true
				activeDragInput = input
				lastDragX = input.Position.X
			end
		end
	end)

	mainTrove:Connect(UserInputService.InputChanged, function(input: InputObject)
		if not isDragging then
			return
		end
		local matches = (input.UserInputType == Enum.UserInputType.MouseMovement)
			or (input.UserInputType == Enum.UserInputType.Touch and input == activeDragInput)
		if matches then
			local dx = input.Position.X - lastDragX
			lastDragX = input.Position.X
			yawAngle += dx * 0.014
			updateCameraTransform()
			if exploded and explodeState == "Exploded" then
				updateExplodedLabels()
			end
		end
	end)

	mainTrove:Connect(UserInputService.InputEnded, function(input: InputObject)
		if not isDragging then
			return
		end
		if input == activeDragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			isDragging = false
			activeDragInput = nil
		end
	end)

	-- Boucle RenderStepped connectée uniquement lorsque le ViewportFrame et tous ses ancêtres sont visibles
	local function stepViewportRender(dt: number)
		if destroyed or not isHierarchyVisible(viewport) then
			if labelsOverlay.Visible then
				labelsOverlay.Visible = false
			end
			return
		end
		if not currentModel then
			if labelsOverlay.Visible then
				labelsOverlay.Visible = false
			end
			return
		end
		if spinEnabled and not isDragging then
			yawAngle += dt * 0.38
			updateCameraTransform()
		end
		if exploded and explodeState == "Exploded" then
			updateExplodedLabels(false)
		elseif labelsOverlay.Visible then
			labelsOverlay.Visible = false
		end
	end

	-- Connecte ou déconnecte RenderStepped immédiatement selon la visibilité effective de toute la hiérarchie UI
	local function syncRenderConnection()
		if destroyed or cleaningUp then
			if isRenderConnected then
				isRenderConnected = false
				renderTrove:Clean()
			end
			return
		end

		local shouldRun = isHierarchyVisible(viewport)
		if shouldRun and not isRenderConnected then
			isRenderConnected = true
			forceLabelRefresh = true
			renderTrove:Connect(RunService.RenderStepped, stepViewportRender)
			if exploded and explodeState == "Exploded" then
				updateExplodedLabels(true)
			end
		elseif not shouldRun and isRenderConnected then
			isRenderConnected = false
			renderTrove:Clean()
			isDragging = false
			activeDragInput = nil
			if labelsOverlay.Visible then
				labelsOverlay.Visible = false
			end
		elseif not shouldRun and labelsOverlay.Visible then
			labelsOverlay.Visible = false
		end
	end

	-- Recâble les écouteurs Visible / Enabled sur chaque ancêtre après changement de parent (ex. Acquire/Release CodexUI)
	local function rewireAncestorVisibilityWatchers()
		ancestryWatchTrove:Clean()
		if destroyed or cleaningUp then
			syncRenderConnection()
			return
		end

		ancestryWatchTrove:Connect(viewport:GetPropertyChangedSignal("Visible"), syncRenderConnection)
		local cur: Instance? = viewport.Parent
		while cur do
			if cur:IsA("ScreenGui") then
				ancestryWatchTrove:Connect(cur:GetPropertyChangedSignal("Enabled"), syncRenderConnection)
				break
			elseif cur:IsA("GuiObject") then
				ancestryWatchTrove:Connect(cur:GetPropertyChangedSignal("Visible"), syncRenderConnection)
			end
			cur = cur.Parent
		end

		syncRenderConnection()
	end

	mainTrove:Connect(viewport.AncestryChanged, rewireAncestorVisibilityWatchers)
	rewireAncestorVisibilityWatchers()

	local function destroyController()
		if destroyed or cleaningUp then
			return
		end
		cleaningUp = true
		destroyed = true
		isRenderConnected = false
		transitionToken += 1
		sequenceToken += 1
		releaseCurrentModel()
		purgeModelCache()
		mainTrove:Clean()
	end

	-- Nettoyage garanti si le parent ou le ViewportFrame est détruit par Roblox
	mainTrove:Connect(viewport.Destroying, function()
		if not destroyed and not cleaningUp then
			cleaningUp = true
			destroyed = true
			isRenderConnected = false
			transitionToken += 1
			sequenceToken += 1
			releaseCurrentModel()
			purgeModelCache()
			mainTrove:Clean()
		end
	end)

	if styleOpts ~= nil then
		setStyle(styleOpts)
	end

	updateCameraTransform()

	return {
		Viewport = viewport,
		SetPlant = setPlant,
		SetStyle = setStyle,
		SetSpinEnabled = function(enabled: boolean)
			spinEnabled = enabled
		end,
		IsSpinEnabled = function(): boolean
			return spinEnabled
		end,
		SetExploded = setExploded,
		IsExploded = function(): boolean
			return exploded
		end,
		IsAnimating = isAnimating,
		SetParent = function(newParent: GuiObject?)
			if destroyed then
				return
			end
			viewport.Parent = newParent
		end,
		SetVisible = function(visible: boolean)
			if destroyed then
				return
			end
			viewport.Visible = visible
			if not visible then
				labelsOverlay.Visible = false
			end
			syncRenderConnection()
		end,
		IsDestroyed = function(): boolean
			return destroyed
		end,
		Clear = function()
			if destroyed then
				return
			end
			cancelSequences()
			lastSignature = ""
			activeHighlightSlot = nil
			releaseCurrentModel()
			table.clear(assembledCFrames)
			table.clear(organBoundsBySlot)
			table.clear(graftBridges)
			labelsOverlay.Visible = false
		end,
		PlayGraftSequence = playGraftSequence,
		PlayHybridBirthSequence = playHybridBirthSequence,
		CancelSequences = cancelSequences,
		GetCurrentModel = function(): Model?
			return currentModel
		end,
		Destroy = destroyController,
	}
end

-- Récupère un contrôleur depuis le pool partagé (ou en crée un nouveau) pour réutilisation inter-panneaux
function OrganViewportPreview.Acquire(parent: GuiObject, styleOpts: PreviewStyleOptions?): PreviewController
	while #_controllerPool > 0 do
		local pooled = table.remove(_controllerPool) :: PreviewController
		if
			pooled
			and (typeof(pooled.IsDestroyed) ~= "function" or not pooled.IsDestroyed())
			and pooled.Viewport
			and pooled.Viewport.Parent == nil
		then
			pooled.SetParent(parent)
			pooled.SetVisible(true)
			pooled.SetSpinEnabled(true)
			pooled.SetExploded(false, true)
			pooled.SetStyle(styleOpts)
			return pooled
		end
	end
	return OrganViewportPreview.Create(parent, styleOpts)
end

-- Remet un contrôleur dans le pool partagé sans fuite de ViewportFrame ni d'animations
function OrganViewportPreview.Release(controller: PreviewController?)
	if not controller then
		return
	end
	if typeof(controller.IsDestroyed) == "function" and controller.IsDestroyed() then
		return
	end
	controller.Clear()
	controller.SetStyle(nil)
	controller.SetVisible(false)
	controller.SetParent(nil)
	if #_controllerPool < MAX_POOLED_CONTROLLERS and not table.find(_controllerPool, controller) then
		table.insert(_controllerPool, controller)
	else
		controller.Destroy()
	end
end

return OrganViewportPreview
