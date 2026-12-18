--!strict
-- Interaction sur la parcelle : surbrillance de tuile, Aperçu Fantôme 3D (Étape 30),
-- clic/toucher, raycast caméra et suivi StreamingEnabled

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local PlantAssembler: any = (require :: any)(SharedFolder:WaitForChild("PlantAssembler"))
local AssetRegistry: any = (require :: any)(SharedFolder:WaitForChild("AssetRegistry"))
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultUIThemeAssets: any = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local DefaultUISkinHelper: any = (require :: any)(script.Parent:WaitForChild("UISkinHelper"))
local AudioManager: any = (require :: any)(script.Parent:WaitForChild("AudioManager"))

local PlotInteraction = {}

local TOOL_KEYS: { [string]: boolean } = {
	Shovel = true,
	Inspect = true,
	WateringCan = true,
	Fertilizer = true,
}

local GHOST_VALID_COLOR = Color3.fromRGB(78, 236, 112)
local GHOST_INVALID_COLOR = Color3.fromRGB(238, 72, 78)

local FALLBACK_GW2_COLORS = {
	SteelMid = Color3.fromRGB(150, 174, 186),
	InkOutline = Color3.fromRGB(18, 30, 42),
	SlateDeep = Color3.fromRGB(24, 37, 51),
	SlatePanel = Color3.fromRGB(32, 48, 66),
	TextPrimary = Color3.fromRGB(244, 249, 255),
	TextSecondary = Color3.fromRGB(182, 202, 222),
	GoldText = Color3.fromRGB(255, 218, 88),
	GreenBg = Color3.fromRGB(74, 198, 82),
}

export type PlotInteractionHandle = {
	AttachPlot: (plotId: number) -> (),
	Clear: () -> (),
	RefreshGhost: () -> (),
	IsConfirmOpen: () -> boolean,
	CloseConfirm: () -> (),
	ToggleMoveMode: () -> boolean,
	SetMoveMode: (active: boolean) -> (),
	IsMoveModeActive: () -> boolean,
	ToggleJuiceAimMode: () -> boolean,
	SetJuiceAimMode: (active: boolean) -> (),
	IsJuiceAimMode: () -> boolean,
	SyncState: (state: any) -> (),
}

function PlotInteraction.Init(ctx: any): PlotInteractionHandle
	local LocalPlayer: Player = ctx.LocalPlayer
	local ScreenGui: ScreenGui = ctx.ScreenGui
	local GameConfig: any = ctx.GameConfig
	local UIHelpers: any = ctx.UIHelpers
	local Skin: any = ctx.UISkinHelper or DefaultUISkinHelper
	local ThemeAssets: any = ctx.UIThemeAssets or DefaultUIThemeAssets
	local GW2: any = if typeof(ThemeAssets) == "table" and typeof(ThemeAssets.GW2_COLORS) == "table"
		then ThemeAssets.GW2_COLORS
		else FALLBACK_GW2_COLORS
	local COLORS = UIHelpers.COLORS
	local Remotes: any = ctx.Remotes or {}

	local trackedPlotId: number? = nil
	local myPlotModel: Model? = nil
	local myTilesFolder: Instance? = nil
	local hoveredTile: Instance? = nil
	local cachedTileCandidates: { Instance } = {}
	local cachedRaycastParams: RaycastParams? = nil
	local hoverRefreshAccum = 0

	local interactionTrove = Trove.new()
	local plotConnections: { RBXScriptConnection } = {}
	local tilesFolderConnections: { RBXScriptConnection } = {}
	local tileClickConnections: { [Instance]: { RBXScriptConnection } } = {}
	local lastTileClickTime = 0
	local lastClickedTile: Instance? = nil

	type ActiveTouchState = {
		input: InputObject,
		tile: Instance,
		startPos: Vector2,
		cancelled: boolean,
		inspected: boolean,
		thread: thread?,
	}
	local activeTouch: ActiveTouchState? = nil
	local suppressClickUntil = 0

	local function cancelActiveTouch()
		local current = activeTouch
		if current then
			current.cancelled = true
			if current.thread and coroutine.status(current.thread) == "suspended" then
				pcall(task.cancel, current.thread)
			end
			current.thread = nil
			activeTouch = nil
		end
	end

	local HoverHighlight = Instance.new("SelectionBox")
	HoverHighlight.Name = "TileSelectionBox"
	HoverHighlight.LineThickness = 0.06
	HoverHighlight.SurfaceTransparency = 0.78
	HoverHighlight.Color3 = COLORS.AccentLime
	HoverHighlight.SurfaceColor3 = COLORS.AccentLime
	HoverHighlight.Parent = ScreenGui
	interactionTrove:Add(HoverHighlight)

	-- Surbrillance dorée de la plante source sélectionnée durant le flux MovePlant en 2 étapes
	local MoveSourceHighlight = Instance.new("SelectionBox")
	MoveSourceHighlight.Name = "MoveSourceSelectionBox"
	MoveSourceHighlight.LineThickness = 0.08
	MoveSourceHighlight.SurfaceTransparency = 0.62
	MoveSourceHighlight.Color3 = GW2.GoldText
	MoveSourceHighlight.SurfaceColor3 = GW2.GoldText
	MoveSourceHighlight.Parent = ScreenGui
	interactionTrove:Add(MoveSourceHighlight)

	local moveModeActive = false
	local moveSourceTile: Instance? = nil
	local moveSourceRow: number? = nil
	local moveSourceCol: number? = nil
	local juiceAimMode = false

	local function notifyJuiceAimChanged()
		if typeof(ctx.OnJuiceAimChanged) == "function" then
			ctx.OnJuiceAimChanged(juiceAimMode)
		end
	end

	local function notifyMoveModeChanged()
		if typeof(ctx.OnMoveModeChanged) == "function" then
			ctx.OnMoveModeChanged(moveModeActive, moveSourceTile ~= nil)
		end
	end

	local function clearMoveSource()
		moveSourceTile = nil
		moveSourceRow = nil
		moveSourceCol = nil
		MoveSourceHighlight.Adornee = nil
	end

	-- ========================================================================
	-- MODALE DE CONFIRMATION EXTENSION PARCELLE (`ParcelConfirmModal`, ZIndex 45)
	-- ========================================================================
	local modalTrove = Trove.new()
	local parcelConfirmOpen = false
	local pendingConfirmTier: number? = nil
	local pendingConfirmCost = 0
	local lastConfirmClickTime = 0
	local modalAnimToken = 0
	local activeBackdropTween: Tween? = nil
	local activeScaleTween: Tween? = nil

	local function isBlockedByModal(): boolean
		return parcelConfirmOpen or ctx.IsAnyModalOpen()
	end

	local ParcelConfirmBackdrop = Instance.new("TextButton")
	ParcelConfirmBackdrop.Name = "ParcelConfirmBackdrop"
	ParcelConfirmBackdrop.Size = UDim2.fromScale(1, 1)
	ParcelConfirmBackdrop.BackgroundColor3 = Color3.fromRGB(10, 16, 24)
	ParcelConfirmBackdrop.BackgroundTransparency = 0.45
	ParcelConfirmBackdrop.BorderSizePixel = 0
	ParcelConfirmBackdrop.Text = ""
	ParcelConfirmBackdrop.AutoButtonColor = false
	ParcelConfirmBackdrop.Visible = false
	ParcelConfirmBackdrop.ZIndex = 45
	ParcelConfirmBackdrop.Parent = ScreenGui
	modalTrove:Add(ParcelConfirmBackdrop)

	local ParcelConfirmModal = Instance.new("Frame")
	ParcelConfirmModal.Name = "ParcelConfirmModal"
	ParcelConfirmModal.AnchorPoint = Vector2.new(0.5, 0.5)
	ParcelConfirmModal.Position = UDim2.fromScale(0.5, 0.5)
	ParcelConfirmModal.Size = UDim2.fromOffset(360, 214)
	ParcelConfirmModal.BackgroundColor3 = GW2.SlatePanel
	ParcelConfirmModal.BorderSizePixel = 0
	ParcelConfirmModal.Active = true
	ParcelConfirmModal.Visible = true
	ParcelConfirmModal.ZIndex = 46
	ParcelConfirmModal.Parent = ParcelConfirmBackdrop
	Skin.ApplyPanelSkin(ParcelConfirmModal, {
		sliceScale = 0.46,
		fallbackColor = GW2.SlatePanel,
		fallbackStroke = GW2.SteelMid,
	})

	local confirmConstraint = Instance.new("UISizeConstraint")
	confirmConstraint.MinSize = Vector2.new(280, 184)
	confirmConstraint.MaxSize = Vector2.new(400, 232)
	confirmConstraint.Parent = ParcelConfirmModal

	local modalAnimScale = Instance.new("UIScale")
	modalAnimScale.Name = "ModalAnimScale"
	modalAnimScale.Scale = 1
	modalAnimScale.Parent = ParcelConfirmModal

	local ConfirmContent = Instance.new("Frame")
	ConfirmContent.Name = "Content"
	ConfirmContent.BackgroundTransparency = 1
	ConfirmContent.Size = UDim2.fromScale(1, 1)
	ConfirmContent.ZIndex = 47
	ConfirmContent.Parent = ParcelConfirmModal
	UIHelpers.addPadding(ConfirmContent, 14, 16, 14, 16)

	local ConfirmTitleLabel = Instance.new("TextLabel")
	ConfirmTitleLabel.Name = "TitleLabel"
	ConfirmTitleLabel.BackgroundTransparency = 1
	ConfirmTitleLabel.Size = UDim2.new(1, 0, 0, 28)
	ConfirmTitleLabel.Font = Enum.Font.GothamBlack
	ConfirmTitleLabel.TextScaled = true
	ConfirmTitleLabel.TextColor3 = GW2.GoldText
	ConfirmTitleLabel.Text = "Agrandir la Parcelle — Palier 2"
	ConfirmTitleLabel.ZIndex = 48
	ConfirmTitleLabel.Parent = ConfirmContent

	local titleConstraint = Instance.new("UITextSizeConstraint")
	titleConstraint.MinTextSize = 13
	titleConstraint.MaxTextSize = 18
	titleConstraint.Parent = ConfirmTitleLabel

	local ConfirmInfoInset = Instance.new("Frame")
	ConfirmInfoInset.Name = "InfoInset"
	ConfirmInfoInset.Position = UDim2.fromOffset(0, 34)
	ConfirmInfoInset.Size = UDim2.new(1, 0, 1, -86)
	ConfirmInfoInset.BackgroundColor3 = GW2.SlateDeep
	ConfirmInfoInset.BorderSizePixel = 0
	ConfirmInfoInset.ZIndex = 47
	ConfirmInfoInset.Parent = ConfirmContent
	Skin.ApplyInsetSkin(ConfirmInfoInset, { sliceScale = 0.36 })

	local InfoInsetContent = Instance.new("Frame")
	InfoInsetContent.Name = "Content"
	InfoInsetContent.BackgroundTransparency = 1
	InfoInsetContent.Size = UDim2.fromScale(1, 1)
	InfoInsetContent.ZIndex = 48
	InfoInsetContent.Parent = ConfirmInfoInset
	UIHelpers.addPadding(InfoInsetContent, 8, 12, 8, 12)

	local ConfirmDescLabel = Instance.new("TextLabel")
	ConfirmDescLabel.Name = "DescLabel"
	ConfirmDescLabel.BackgroundTransparency = 1
	ConfirmDescLabel.Size = UDim2.new(1, 0, 0, 36)
	ConfirmDescLabel.Font = Enum.Font.GothamBold
	ConfirmDescLabel.TextSize = 12
	ConfirmDescLabel.TextWrapped = true
	ConfirmDescLabel.TextColor3 = GW2.TextSecondary
	ConfirmDescLabel.Text = "Débloque de nouvelles cases pour planter plus de défenses !"
	ConfirmDescLabel.ZIndex = 49
	ConfirmDescLabel.Parent = InfoInsetContent

	local CostRow = Instance.new("Frame")
	CostRow.Name = "CostRow"
	CostRow.AnchorPoint = Vector2.new(0.5, 1)
	CostRow.Position = UDim2.fromScale(0.5, 1)
	CostRow.AutomaticSize = Enum.AutomaticSize.X
	CostRow.Size = UDim2.fromOffset(0, 26)
	CostRow.BackgroundTransparency = 1
	CostRow.ZIndex = 49
	CostRow.Parent = InfoInsetContent

	local costLayout = Instance.new("UIListLayout")
	costLayout.FillDirection = Enum.FillDirection.Horizontal
	costLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	costLayout.SortOrder = Enum.SortOrder.LayoutOrder
	costLayout.Padding = UDim.new(0, 6)
	costLayout.Parent = CostRow

	Skin.CreateIcon("Hud", "BrainCash", {
		name = "CostIcon",
		size = UDim2.fromOffset(20, 20),
		layoutOrder = 1,
		zIndex = 50,
		parent = CostRow,
	})

	local ConfirmCostLabel = Instance.new("TextLabel")
	ConfirmCostLabel.Name = "CostLabel"
	ConfirmCostLabel.LayoutOrder = 2
	ConfirmCostLabel.BackgroundTransparency = 1
	ConfirmCostLabel.AutomaticSize = Enum.AutomaticSize.X
	ConfirmCostLabel.Size = UDim2.fromScale(0, 1)
	ConfirmCostLabel.Font = Enum.Font.GothamBlack
	ConfirmCostLabel.TextSize = 15
	ConfirmCostLabel.TextColor3 = GW2.GoldText
	ConfirmCostLabel.Text = "Coût : 250 $"
	ConfirmCostLabel.ZIndex = 50
	ConfirmCostLabel.Parent = CostRow

	local ConfirmButtonsRow = Instance.new("Frame")
	ConfirmButtonsRow.Name = "ButtonsRow"
	ConfirmButtonsRow.AnchorPoint = Vector2.new(0, 1)
	ConfirmButtonsRow.Position = UDim2.fromScale(0, 1)
	ConfirmButtonsRow.Size = UDim2.new(1, 0, 0, 40)
	ConfirmButtonsRow.BackgroundTransparency = 1
	ConfirmButtonsRow.ZIndex = 48
	ConfirmButtonsRow.Parent = ConfirmContent

	local CancelTierBtn = Instance.new("TextButton")
	CancelTierBtn.Name = "CancelBtn"
	CancelTierBtn.Position = UDim2.fromScale(0, 0)
	CancelTierBtn.Size = UDim2.fromScale(0.47, 1)
	CancelTierBtn.BackgroundColor3 = GW2.SlateDeep
	CancelTierBtn.Font = Enum.Font.GothamBlack
	CancelTierBtn.TextSize = 14
	CancelTierBtn.TextColor3 = GW2.TextPrimary
	CancelTierBtn.Text = "Annuler"
	CancelTierBtn.AutoButtonColor = false
	CancelTierBtn.ZIndex = 49
	CancelTierBtn.Parent = ConfirmButtonsRow
	Skin.ApplyButtonSkin(CancelTierBtn, "Slate", { sliceScale = 0.36 })

	local ConfirmTierBtn = Instance.new("TextButton")
	ConfirmTierBtn.Name = "ConfirmBtn"
	ConfirmTierBtn.AnchorPoint = Vector2.new(1, 0)
	ConfirmTierBtn.Position = UDim2.fromScale(1, 0)
	ConfirmTierBtn.Size = UDim2.fromScale(0.49, 1)
	ConfirmTierBtn.BackgroundColor3 = GW2.GreenBg
	ConfirmTierBtn.Font = Enum.Font.GothamBlack
	ConfirmTierBtn.TextSize = 14
	ConfirmTierBtn.TextColor3 = Color3.new(1, 1, 1)
	ConfirmTierBtn.Text = "Confirmer"
	ConfirmTierBtn.AutoButtonColor = false
	ConfirmTierBtn.ZIndex = 49
	ConfirmTierBtn.Parent = ConfirmButtonsRow
	Skin.ApplyButtonSkin(ConfirmTierBtn, "Green", { sliceScale = 0.36 })

	-- ========================================================================
	-- APERÇU FANTÔME 3D (ÉTAPE 30 — 0 Highlight, cache client par graine)
	-- ========================================================================
	local ghostTrove = Trove.new()
	local ghostFolder: Folder? = nil
	local ghostModel: Model? = nil
	local ghostParts: { BasePart } = {}
	local ghostSignature = ""
	local ghostBasePivotYOffset = 0
	local ghostCurrentTile: BasePart? = nil
	local ghostIsValidColor: boolean? = nil

	local function ensureGhostFolder(): Folder
		if ghostFolder and ghostFolder.Parent then
			return ghostFolder
		end
		local existing = Workspace:FindFirstChild("__ClientGhostPreview")
		if existing and existing:IsA("Folder") then
			ghostFolder = existing
			return existing
		end
		local folder = Instance.new("Folder")
		folder.Name = "__ClientGhostPreview"
		folder.Parent = Workspace
		ghostTrove:Add(folder)
		ghostFolder = folder
		return folder
	end

	local function destroyGhostModel()
		if ghostModel then
			ghostModel:Destroy()
			ghostModel = nil
		end
		table.clear(ghostParts)
		ghostSignature = ""
		ghostBasePivotYOffset = 0
		ghostCurrentTile = nil
		ghostIsValidColor = nil
	end

	local function hideGhostPreview()
		ghostCurrentTile = nil
		if ghostModel and ghostModel.Parent ~= nil then
			ghostModel.Parent = nil
		end
	end

	-- Résout l'espèce, les organes (hybride exact), la signature de cache et le coût d'une graine sélectionnée
	local function resolveSeedGhostInfo(seedKey: string?, state: any): (string?, { [string]: string }?, string, number)
		if type(seedKey) ~= "string" or seedKey == "" or TOOL_KEYS[seedKey] then
			return nil, nil, "", 0
		end

		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
			local custom = customSeeds[seedKey]
			local primaryId = tostring(custom.primaryId or custom.basePlantId or "PistoSigma")
			local organs: { [string]: string }? = if typeof(custom.organs) == "table" then custom.organs else nil
			local sigParts = { seedKey, primaryId }
			if organs then
				for _, slot in ipairs({ "Base", "Stem", "Core", "Head", "Limbs", "Hat" }) do
					table.insert(sigParts, tostring(organs[slot] or primaryId))
				end
			end
			local cost = tonumber(custom.cost)
			if not cost then
				local pDef = GameConfig and GameConfig.PLANTS and GameConfig.PLANTS[primaryId]
				cost = if pDef then (tonumber(pDef.cost) or 50) else 50
			end
			return primaryId, organs, table.concat(sigParts, "|"), cost
		end

		local pDef = GameConfig and GameConfig.PLANTS and GameConfig.PLANTS[seedKey]
		if type(pDef) == "table" then
			return seedKey, nil, seedKey, tonumber(pDef.cost) or 50
		end
		return nil, nil, "", 0
	end

	-- Assemble et convertit un clone de plante (pure ou hybride) en silhouette fantôme 3D propre
	local function ensureGhostModelFor(primaryId: string, organs: { [string]: string }?, sig: string): boolean
		if ghostModel and ghostSignature == sig then
			return true
		end
		destroyGhostModel()

		local assembled: Model? = nil
		if typeof(PlantAssembler) == "table" and typeof(PlantAssembler.AssemblePlant) == "function" then
			local ok, result = pcall(function()
				return PlantAssembler.AssemblePlant(primaryId, organs, { forceModular = true })
			end)
			if ok and typeof(result) == "Instance" and result:IsA("Model") then
				assembled = result
			end
		end
		if
			not assembled
			and typeof(AssetRegistry) == "table"
			and typeof(AssetRegistry.CreatePlantModel) == "function"
		then
			local ok, result = pcall(function()
				return AssetRegistry.CreatePlantModel(primaryId)
			end)
			if ok and typeof(result) == "Instance" and result:IsA("Model") then
				assembled = result
			end
		end
		if not assembled then
			return false
		end

		assembled.Name = "PlantGhost3D"
		local parts: { BasePart } = {}
		for _, desc in ipairs(assembled:GetDescendants()) do
			if
				desc:IsA("JointInstance")
				or desc:IsA("SurfaceAppearance")
				or desc:IsA("BillboardGui")
				or desc:IsA("ParticleEmitter")
				or desc:IsA("Light")
				or desc:IsA("ClickDetector")
				or desc:IsA("ProximityPrompt")
				or desc:IsA("Script")
				or desc:IsA("LocalScript")
			then
				desc:Destroy()
			elseif desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanQuery = false
				desc.CanTouch = false
				desc.CastShadow = false
				desc.Massless = true
				-- Masque la hitbox Root invisible pour ne garder que la silhouette visuelle des organes
				if desc.Name == "Root" or desc.Transparency >= 0.95 then
					desc.Transparency = 1
				else
					desc.Material = Enum.Material.SmoothPlastic
					desc.Transparency = 0.46
					desc.Color = GHOST_VALID_COLOR
					table.insert(parts, desc)
				end
			end
		end

		-- Calcule l'offset vertical exact pour que `minY` du fantôme affleure le dessus de la tuile
		assembled:PivotTo(CFrame.new(0, 0, 0))
		local bbCf, bbSize = assembled:GetBoundingBox()
		local minY = bbCf.Position.Y - bbSize.Y * 0.5
		ghostBasePivotYOffset = -minY
		ghostModel = assembled
		ghostParts = parts
		ghostSignature = sig
		ghostIsValidColor = nil
		return #parts > 0
	end

	local function tintGhostModel(isValid: boolean)
		if ghostIsValidColor == isValid then
			return
		end
		ghostIsValidColor = isValid
		local col = if isValid then GHOST_VALID_COLOR else GHOST_INVALID_COLOR
		for _, part in ipairs(ghostParts) do
			if part.Parent then
				part.Color = col
			end
		end
	end

	local function updateGhostOnTile(tile: Instance?, isValid: boolean, seedKey: string?, state: any)
		if not tile or not tile:IsA("BasePart") or isBlockedByModal() then
			hideGhostPreview()
			return
		end
		local primaryId, organs, sig = resolveSeedGhostInfo(seedKey, state)
		if not primaryId then
			hideGhostPreview()
			return
		end
		if not ensureGhostModelFor(primaryId, organs, sig) or not ghostModel then
			hideGhostPreview()
			return
		end
		tintGhostModel(isValid)
		ghostCurrentTile = tile
		local folder = ensureGhostFolder()
		if ghostModel.Parent ~= folder then
			ghostModel.Parent = folder
		end
		local topY = tile.Position.Y + tile.Size.Y * 0.5
		local bob = math.sin(os.clock() * 4.2) * 0.05
		-- Orienté face +X (même orientation canonique que les plantes posées en combat)
		local targetCFrame = CFrame.new(tile.Position.X, topY + ghostBasePivotYOffset + bob, tile.Position.Z)
		ghostModel:PivotTo(targetCFrame)
	end

	local function clearPlotConnections()
		cancelActiveTouch()
		hideGhostPreview()
		moveModeActive = false
		clearMoveSource()
		notifyMoveModeChanged()
		if juiceAimMode then
			juiceAimMode = false
			notifyJuiceAimChanged()
		end

		for _, conn in ipairs(plotConnections) do
			conn:Disconnect()
		end
		table.clear(plotConnections)

		for _, list in pairs(tileClickConnections) do
			for _, conn in ipairs(list) do
				conn:Disconnect()
			end
		end
		table.clear(tileClickConnections)

		trackedPlotId = nil
		myPlotModel = nil
		myTilesFolder = nil
		hoveredTile = nil
		HoverHighlight.Adornee = nil
	end

	local function resolveTileInfo(tile: Instance): (number?, number?, number, boolean, boolean, boolean)
		local state: any = ctx.GetState() or {}

		-- Row & Col
		local rawRow = tile:GetAttribute("Row") or tile:GetAttribute("row")
		local rawCol = tile:GetAttribute("Col") or tile:GetAttribute("col")
		local row: number? = if typeof(rawRow) == "number"
			then rawRow
			elseif typeof(rawRow) == "string" then tonumber(rawRow)
			else nil
		local col: number? = if typeof(rawCol) == "number"
			then rawCol
			elseif typeof(rawCol) == "string" then tonumber(rawCol)
			else nil
		if not row or not col then
			local rStr, cStr = string.match(tile.Name, "^[%a_]*(%d+)_(%d+)$")
			if rStr and cStr then
				row = row or tonumber(rStr)
				col = col or tonumber(cStr)
			end
		end

		-- ZoneTier
		local attrTier = tile:GetAttribute("ZoneTier") or tile:GetAttribute("Tier") or tile:GetAttribute("zoneTier")
		local zoneTier = if typeof(attrTier) == "number"
			then attrTier
			elseif typeof(attrTier) == "string" then (tonumber(attrTier) or 1)
			else 1

		-- État depuis GameState si présent
		local stateTile: any = nil
		local grid = state.tiles or state.grid
		if typeof(grid) == "table" and row and col then
			local key = string.format("%d_%d", row, col)
			stateTile = grid[key]
			if not stateTile and typeof(grid[row]) == "table" then
				stateTile = grid[row][col]
			end
		end

		-- Unlocked
		local unlocked = true
		local attrUnlocked = tile:GetAttribute("Unlocked")
		local attrLocked = tile:GetAttribute("Locked")
		if typeof(attrUnlocked) == "boolean" then
			unlocked = attrUnlocked
		elseif typeof(attrLocked) == "boolean" then
			unlocked = not attrLocked
		elseif typeof(stateTile) == "table" and typeof(stateTile.unlocked) == "boolean" then
			unlocked = stateTile.unlocked
		else
			local currentTier = state.parcelTier or state.unlockedTier or 1
			unlocked = zoneTier <= currentTier
		end

		-- Occupied
		local occupied = false
		local attrOccupied = tile:GetAttribute("Occupied") or tile:GetAttribute("HasPlant")
		local attrPlant = tile:GetAttribute("PlantId") or tile:GetAttribute("SeedKey") or tile:GetAttribute("PlantKey")
		if typeof(attrOccupied) == "boolean" then
			occupied = attrOccupied
		elseif attrPlant ~= nil and attrPlant ~= "" then
			occupied = true
		elseif typeof(stateTile) == "table" then
			occupied = (stateTile.occupied == true) or (stateTile.seedKey ~= nil) or (stateTile.plantId ~= nil)
		end

		-- Harvestable
		local harvestable = false
		local attrHarvest = tile:GetAttribute("HarvestReady")
			or tile:GetAttribute("Harvestable")
			or tile:GetAttribute("CanHarvest")
			or tile:GetAttribute("Ready")
			or tile:GetAttribute("IsMature")
		if typeof(attrHarvest) == "boolean" then
			harvestable = attrHarvest
		elseif typeof(stateTile) == "table" then
			harvestable = (stateTile.harvestable == true) or (stateTile.ready == true)
		end

		return row, col, zoneTier, unlocked, occupied, harvestable
	end

	local function updateHoverHighlight(tile: Instance?)
		if isBlockedByModal() then
			hoveredTile = nil
			HoverHighlight.Adornee = nil
			hideGhostPreview()
			return
		end
		hoveredTile = tile
		if not tile or not tile.Parent or not tile:IsA("PVInstance") then
			HoverHighlight.Adornee = nil
			hideGhostPreview()
			return
		end

		local _, _, _, unlocked, occupied, harvestable = resolveTileInfo(tile)
		if moveModeActive then
			hideGhostPreview()
			local moveColor: Color3
			if not unlocked then
				moveColor = COLORS.AccentRed
			elseif moveSourceTile == nil then
				moveColor = if occupied then GW2.GoldText else COLORS.AccentRed
			else
				moveColor = if not occupied then GHOST_VALID_COLOR else GW2.GoldText
			end
			HoverHighlight.Color3 = moveColor
			HoverHighlight.SurfaceColor3 = moveColor
			HoverHighlight.Adornee = tile
			return
		end

		if juiceAimMode then
			hideGhostPreview()
			local aimColor = if unlocked and occupied then GW2.GoldText else COLORS.AccentRed
			HoverHighlight.Color3 = aimColor
			HoverHighlight.SurfaceColor3 = aimColor
			HoverHighlight.Adornee = tile
			return
		end

		local selectedSeedKey: string? = ctx.GetSelectedSeedKey()
		local state: any = ctx.GetState() or {}
		local cash = tonumber(state.cash) or 0
		local primaryId, _, _, seedCost = resolveSeedGhostInfo(selectedSeedKey, state)
		local canPlaceSeed = (primaryId ~= nil) and unlocked and not occupied and (cash >= seedCost)

		local color: Color3
		if not unlocked or (selectedSeedKey == "Shovel" and occupied) then
			color = COLORS.AccentRed
		elseif selectedSeedKey == "Inspect" and occupied then
			color = Color3.fromRGB(85, 220, 255)
		elseif occupied and (selectedSeedKey == "Fertilizer" or harvestable) then
			color = COLORS.AccentGold
		elseif primaryId ~= nil then
			color = if canPlaceSeed then GHOST_VALID_COLOR else GHOST_INVALID_COLOR
		elseif not occupied then
			color = COLORS.AccentLime
		else
			color = COLORS.AccentBlue
		end

		HoverHighlight.Color3 = color
		HoverHighlight.SurfaceColor3 = color
		HoverHighlight.Adornee = tile

		-- Met à jour l'Aperçu Fantôme 3D uniquement quand une graine (pure ou hybride) est sélectionnée
		if primaryId ~= nil then
			updateGhostOnTile(tile, canPlaceSeed, selectedSeedKey, state)
		else
			hideGhostPreview()
		end
	end

	local function closeParcelConfirm()
		modalAnimToken += 1
		if activeBackdropTween then
			activeBackdropTween:Cancel()
			activeBackdropTween = nil
		end
		if activeScaleTween then
			activeScaleTween:Cancel()
			activeScaleTween = nil
		end
		local wasOpen = parcelConfirmOpen or ParcelConfirmBackdrop.Visible
		parcelConfirmOpen = false
		pendingConfirmTier = nil
		pendingConfirmCost = 0
		modalAnimScale.Scale = 1
		ParcelConfirmBackdrop.BackgroundTransparency = 0.45
		ParcelConfirmBackdrop.Visible = false
		if wasOpen and typeof(ctx.OnConfirmModalChanged) == "function" then
			ctx.OnConfirmModalChanged(false)
		end
	end

	local function setJuiceAimMode(active: boolean)
		local nextActive = active == true
		if nextActive then
			local state: any = ctx.GetState() or {}
			local isWave = (state.waveActive == true) or (state.inWave == true)
			if not isWave or state.gameOver == true then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("⚡ Coup de Jus utilisable uniquement pendant une vague !", COLORS.AccentOrange, 2.0)
				return
			end
			if (tonumber(state.juiceGauge) or 0) < 100 then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("⚡ Charge la jauge Coup de Jus à 100 % d'abord !", COLORS.AccentOrange, 2.0)
				return
			end
			cancelActiveTouch()
			hideGhostPreview()
			if moveModeActive then
				moveModeActive = false
				clearMoveSource()
				notifyMoveModeChanged()
			end
			juiceAimMode = true
			AudioManager.PlayUI("Click")
			ctx.ShowToast("⚡ Mode Coup de Jus : touche une plante alliée !", GW2.GoldText, 2.2)
			notifyJuiceAimChanged()
			if hoveredTile then
				updateHoverHighlight(hoveredTile)
			end
		else
			local wasActive = juiceAimMode
			juiceAimMode = false
			if wasActive then
				notifyJuiceAimChanged()
			end
			if hoveredTile and not isBlockedByModal() then
				updateHoverHighlight(hoveredTile)
			end
		end
	end

	local function toggleJuiceAimMode(): boolean
		setJuiceAimMode(not juiceAimMode)
		return juiceAimMode
	end

	local function setMoveMode(active: boolean)
		local nextActive = active == true
		if nextActive then
			local state: any = ctx.GetState() or {}
			if state.waveActive == true or state.inWave == true then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("⚔️ Déplacement disponible uniquement entre les vagues !", COLORS.AccentOrange, 2.0)
				return
			end
			if (tonumber(state.freeMovesRemaining) or 0) <= 0 then
				AudioManager.PlayUI("Error")
				ctx.ShowToast(
					"🔄 Aucun déplacement gratuit restant pour cette inter-vague.",
					COLORS.AccentOrange,
					2.0
				)
				return
			end
			cancelActiveTouch()
			hideGhostPreview()
			if juiceAimMode then
				setJuiceAimMode(false)
			end
			moveModeActive = true
			clearMoveSource()
			AudioManager.PlayUI("Click")
			ctx.ShowToast("🔄 Mode Déplacer : clique sur une de tes plantes !", GW2.GoldText, 2.2)
			notifyMoveModeChanged()
			if hoveredTile then
				updateHoverHighlight(hoveredTile)
			end
		else
			local wasActive = moveModeActive or moveSourceTile ~= nil
			moveModeActive = false
			clearMoveSource()
			if wasActive then
				notifyMoveModeChanged()
			end
			if hoveredTile and not isBlockedByModal() then
				updateHoverHighlight(hoveredTile)
			end
		end
	end

	local function toggleMoveMode(): boolean
		setMoveMode(not moveModeActive)
		return moveModeActive
	end

	local function openParcelConfirm(targetTier: number, cost: number)
		setMoveMode(false)
		setJuiceAimMode(false)
		cancelActiveTouch()
		hoveredTile = nil
		HoverHighlight.Adornee = nil
		hideGhostPreview()

		pendingConfirmTier = targetTier
		pendingConfirmCost = cost

		local tierDef = UIHelpers.getParcelTierDef(GameConfig, targetTier)
		local tierName = if tierDef and (tierDef.name or tierDef.label)
			then tostring(tierDef.name or tierDef.label)
			else string.format("Extension Palier %d", targetTier)

		ConfirmTitleLabel.Text = string.format("Agrandir la Parcelle — Palier %d", targetTier)
		ConfirmDescLabel.Text = string.format("%s • Débloque de nouvelles cases pour ton jardin !", tierName)
		ConfirmCostLabel.Text = string.format("Coût : %s", UIHelpers.formatCash(cost))

		parcelConfirmOpen = true
		ParcelConfirmBackdrop.Visible = true
		if typeof(ctx.OnConfirmModalChanged) == "function" then
			ctx.OnConfirmModalChanged(true)
		end

		modalAnimToken += 1
		local token = modalAnimToken
		if activeBackdropTween then
			activeBackdropTween:Cancel()
		end
		if activeScaleTween then
			activeScaleTween:Cancel()
		end

		ParcelConfirmBackdrop.BackgroundTransparency = 1
		modalAnimScale.Scale = 0.88

		local bgTw = TweenService:Create(
			ParcelConfirmBackdrop,
			TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.45 }
		)
		local scTw = TweenService:Create(
			modalAnimScale,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		)
		activeBackdropTween = bgTw
		activeScaleTween = scTw
		scTw.Completed:Connect(function()
			if modalAnimToken == token then
				activeScaleTween = nil
				activeBackdropTween = nil
				modalAnimScale.Scale = 1
			end
		end)
		bgTw:Play()
		scTw:Play()
	end

	modalTrove:Connect(CancelTierBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		closeParcelConfirm()
	end)
	modalTrove:Connect(ParcelConfirmBackdrop.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		closeParcelConfirm()
	end)
	modalTrove:Connect(ConfirmTierBtn.MouseButton1Click, function()
		local now = os.clock()
		if now - lastConfirmClickTime < 0.35 then
			return
		end
		lastConfirmClickTime = now

		local targetTier = pendingConfirmTier
		local cost = pendingConfirmCost
		if not targetTier then
			closeParcelConfirm()
			return
		end

		local st = ctx.GetState() or {}
		local currentCash = tonumber(st.cash) or 0
		if currentCash < cost then
			AudioManager.PlayUI("Error")
			closeParcelConfirm()
			ctx.ShowToast(
				string.format("🔒 Palier %d verrouillé (%s requis)", targetTier, UIHelpers.formatCash(cost)),
				COLORS.AccentOrange
			)
			return
		end

		AudioManager.PlayUI("Click")
		closeParcelConfirm()
		if Remotes.BuyParcelTier then
			Remotes.BuyParcelTier:FireServer(targetTier)
		end
	end)

	local function tryInspectTile(tile: Instance): boolean
		if isBlockedByModal() then
			return false
		end
		local state: any = ctx.GetState() or {}
		local plotId = state.plotId
		if not plotId then
			return false
		end
		local row, col, _, unlocked, occupied = resolveTileInfo(tile)
		if row and col and unlocked and occupied then
			if Remotes.InspectPlant then
				Remotes.InspectPlant:FireServer(plotId, row, col)
			end
			return true
		end
		return false
	end

	local function handleTileClick(tile: Instance)
		if isBlockedByModal() then
			return
		end
		local now = os.clock()
		-- Anti-double-clic (InputBegan + ClickDetector.MouseClick ou tap rapide)
		if tile == lastClickedTile and (now - lastTileClickTime) < 0.25 then
			return
		end
		if (now - lastTileClickTime) < 0.08 then
			return
		end
		lastTileClickTime = now
		lastClickedTile = tile

		local state: any = ctx.GetState() or {}
		local plotId = state.plotId
		if not plotId then
			return
		end

		local row, col, zoneTier, unlocked, occupied, harvestable = resolveTileInfo(tile)

		-- Flux Coup de Jus / Survoltage 4 s (`JuiceAimMode`) : clique une plante vivante alliée
		if juiceAimMode then
			local isWave = (state.waveActive == true) or (state.inWave == true)
			if not isWave or state.gameOver == true or (tonumber(state.juiceGauge) or 0) < 100 then
				setJuiceAimMode(false)
				AudioManager.PlayUI("Error")
				ctx.ShowToast("⚡ Coup de Jus indisponible.", COLORS.AccentOrange, 1.8)
				return
			end
			if unlocked and occupied and row and col then
				setJuiceAimMode(false)
				AudioManager.PlayUI("Click")
				if Remotes.TriggerJuiceBoost then
					Remotes.TriggerJuiceBoost:FireServer(row, col)
				end
			else
				AudioManager.PlayUI("Error")
				ctx.ShowToast("⚡ Clique sur une de tes plantes vivantes !", COLORS.AccentOrange, 1.8)
			end
			return
		end

		-- Flux MovePlant en 2 étapes (ne doit jamais entrer en conflit avec Inspecter / Pelle / Arrosoir / Engrais)
		if moveModeActive then
			if state.waveActive == true or state.inWave == true or (tonumber(state.freeMovesRemaining) or 0) <= 0 then
				setMoveMode(false)
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🔄 Déplacement inter-vague indisponible.", COLORS.AccentOrange, 1.8)
				return
			end
			if not unlocked then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🔒 Case verrouillée — choisis une case débloquée !", COLORS.AccentOrange, 1.8)
				return
			end
			if not row or not col then
				return
			end

			if moveSourceTile == nil then
				if occupied then
					moveSourceTile = tile
					moveSourceRow = row
					moveSourceCol = col
					MoveSourceHighlight.Adornee = tile
					AudioManager.PlayUI("Click")
					ctx.ShowToast("📍 Choisis une case libre !", GW2.GoldText, 2.2)
					notifyMoveModeChanged()
				else
					AudioManager.PlayUI("Error")
					ctx.ShowToast("🌱 Clique d'abord sur une plante déjà posée !", COLORS.AccentOrange, 1.8)
				end
				return
			end

			if tile == moveSourceTile then
				AudioManager.PlayUI("Click")
				clearMoveSource()
				ctx.ShowToast("🔄 Sélection annulée — clique sur une plante.", COLORS.TextSecondary, 1.8)
				notifyMoveModeChanged()
				return
			end

			if occupied then
				moveSourceTile = tile
				moveSourceRow = row
				moveSourceCol = col
				MoveSourceHighlight.Adornee = tile
				AudioManager.PlayUI("Click")
				ctx.ShowToast("📍 Choisis une case libre !", GW2.GoldText, 2.2)
				notifyMoveModeChanged()
				return
			end

			local fromR = moveSourceRow
			local fromC = moveSourceCol
			setMoveMode(false)
			AudioManager.PlayUI("Click")
			if fromR and fromC and Remotes.MovePlant then
				Remotes.MovePlant:FireServer(fromR, fromC, row, col)
			end
			return
		end

		if not unlocked then
			local currentTier = math.max(
				1,
				math.floor(tonumber(state.unlockedParcelTier or state.parcelTier or state.unlockedTier) or 1)
			)
			local nextTier = currentTier + 1
			local maxTiers = UIHelpers.getParcelTierCount(GameConfig)
			if nextTier > maxTiers then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🏡 Ta parcelle est déjà au maximum !", COLORS.AccentGreen)
				return
			end
			if zoneTier > nextTier then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🔒 Débloque d'abord le Palier " .. tostring(nextTier) .. " !", COLORS.AccentOrange)
				return
			end

			local targetTier = nextTier
			local tierPrice = UIHelpers.getTierPrice(GameConfig, targetTier)
			if not tierPrice then
				return
			end
			local cash = tonumber(state.cash) or 0
			if cash < tierPrice then
				AudioManager.PlayUI("Error")
				ctx.ShowToast(
					string.format("🔒 Palier %d verrouillé (%s requis)", targetTier, UIHelpers.formatCash(tierPrice)),
					COLORS.AccentOrange
				)
				return
			end
			AudioManager.PlayUI("Click")
			openParcelConfirm(targetTier, tierPrice)
			return
		end

		if not row or not col then
			return
		end

		local selectedSeedKey: string? = ctx.GetSelectedSeedKey()

		if selectedSeedKey == "Shovel" then
			if occupied then
				AudioManager.PlayUI("Click")
				if Remotes.UprootPlant then
					Remotes.UprootPlant:FireServer(plotId, row, col)
				end
			else
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🪓 Aucune plante à déterrer sur cette case.", COLORS.TextMuted, 1.8)
			end
			return
		end

		if selectedSeedKey == "WateringCan" or selectedSeedKey == "Fertilizer" then
			if not occupied then
				AudioManager.PlayUI("Error")
				ctx.ShowToast(
					"🌱 Clique sur une plante déjà posée pour utiliser cet outil.",
					COLORS.TextMuted,
					1.8
				)
				return
			end
			if selectedSeedKey == "Fertilizer" then
				local fertCount = if typeof(state.inventory) == "table"
					then tonumber(state.inventory.fertilizer) or 0
					else 0
				if fertCount < 1 then
					AudioManager.PlayUI("Error")
					ctx.ShowToast("✨ Plus d'Engrais en stock ! Achètes-en en Boutique.", COLORS.AccentOrange, 2.0)
					return
				end
			end
			AudioManager.PlayUI("Click")
			if Remotes.UseGardenTool then
				Remotes.UseGardenTool:FireServer(selectedSeedKey, plotId, row, col)
			end
			return
		end

		if selectedSeedKey == "Inspect" then
			if occupied then
				AudioManager.PlayUI("Click")
				if Remotes.InspectPlant then
					Remotes.InspectPlant:FireServer(plotId, row, col)
				end
			else
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🔍 Clique sur une plante déjà posée pour l'inspecter.", COLORS.TextMuted, 1.8)
			end
			return
		end

		if occupied then
			if harvestable then
				AudioManager.PlayUI("Click")
				if Remotes.HarvestPlot then
					Remotes.HarvestPlot:FireServer(plotId, row, col)
				end
			else
				AudioManager.PlayUI("Error")
				ctx.ShowToast("🌱 Cette plante pousse encore...", COLORS.AccentBlue, 1.6)
			end
			return
		end

		-- Case libre et débloquée : planter la graine sélectionnée
		local seedToPlant = selectedSeedKey
		if not seedToPlant or seedToPlant == "" then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("🌱 Sélectionne une graine dans ta barre !", COLORS.AccentOrange)
			return
		end

		AudioManager.PlayUI("Click")
		if Remotes.PlantSeed then
			Remotes.PlantSeed:FireServer(plotId, row, col, seedToPlant)
		end
	end

	local function hookClickDetector(tile: Instance, cd: ClickDetector)
		local list = tileClickConnections[tile]
		if not list then
			list = {}
			tileClickConnections[tile] = list
		end

		table.insert(
			list,
			cd.MouseClick:Connect(function(playerWhoClicked: Player)
				if os.clock() < suppressClickUntil or isBlockedByModal() then
					return
				end
				if playerWhoClicked == nil or playerWhoClicked == LocalPlayer then
					handleTileClick(tile)
				end
			end)
		)

		table.insert(
			list,
			cd.MouseHoverEnter:Connect(function()
				updateHoverHighlight(tile)
			end)
		)

		table.insert(
			list,
			cd.MouseHoverLeave:Connect(function()
				if hoveredTile == tile then
					updateHoverHighlight(nil)
				end
			end)
		)
	end

	local function bindTile(tile: Instance)
		if not tile:IsA("BasePart") and not tile:IsA("Model") then
			return
		end
		if tileClickConnections[tile] then
			return
		end
		tileClickConnections[tile] = {}

		for _, desc in ipairs(tile:GetDescendants()) do
			if desc:IsA("ClickDetector") then
				hookClickDetector(tile, desc)
			end
		end

		table.insert(
			tileClickConnections[tile],
			tile.DescendantAdded:Connect(function(desc: Instance)
				if desc:IsA("ClickDetector") then
					hookClickDetector(tile, desc)
				end
			end)
		)
	end

	local function rebuildTileRaycastCache()
		local tilesFolder = myTilesFolder
		if not tilesFolder then
			table.clear(cachedTileCandidates)
			cachedRaycastParams = nil
			return
		end
		cachedTileCandidates = tilesFolder:GetChildren()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = cachedTileCandidates
		params.IgnoreWater = true
		cachedRaycastParams = params
	end

	local function clearTilesFolderConnections()
		for _, c in ipairs(tilesFolderConnections) do
			c:Disconnect()
		end
		table.clear(tilesFolderConnections)
	end

	local function bindTilesFolder(tilesFolder: Instance)
		clearTilesFolderConnections()
		myTilesFolder = tilesFolder
		rebuildTileRaycastCache()
		for _, child in ipairs(tilesFolder:GetChildren()) do
			bindTile(child)
		end
		table.insert(
			tilesFolderConnections,
			tilesFolder.ChildAdded:Connect(function(child: Instance)
				bindTile(child)
				rebuildTileRaycastCache()
			end)
		)
		table.insert(
			tilesFolderConnections,
			tilesFolder.ChildRemoved:Connect(function(removedChild: Instance)
				local conns = tileClickConnections[removedChild]
				if conns then
					for _, c in ipairs(conns) do
						c:Disconnect()
					end
					tileClickConnections[removedChild] = nil
				end
				rebuildTileRaycastCache()
			end)
		)
	end

	local function bindPlotModel(plotModel: Instance)
		if not plotModel:IsA("Model") then
			return
		end
		myPlotModel = plotModel

		local tiles = plotModel:FindFirstChild("Tiles")
		if tiles then
			bindTilesFolder(tiles)
		end

		table.insert(
			plotConnections,
			plotModel.ChildAdded:Connect(function(child: Instance)
				if child.Name == "Tiles" then
					bindTilesFolder(child)
				end
			end)
		)
	end

	local function attachPlot(plotId: number)
		if trackedPlotId == plotId and myPlotModel and myPlotModel.Parent then
			return
		end
		clearPlotConnections()
		trackedPlotId = plotId

		local targetPlotName = "Plot_" .. tostring(plotId)

		local function watchPlotsFolder(plotsFolder: Instance)
			local existingPlot = plotsFolder:FindFirstChild(targetPlotName)
			if existingPlot then
				bindPlotModel(existingPlot)
			end
			table.insert(
				plotConnections,
				plotsFolder.ChildAdded:Connect(function(child: Instance)
					if child.Name == targetPlotName then
						bindPlotModel(child)
					end
				end)
			)
		end

		local function watchGameWorld(gameWorld: Instance)
			local plotsFolder = gameWorld:FindFirstChild("Plots")
			if plotsFolder then
				watchPlotsFolder(plotsFolder)
			end
			table.insert(
				plotConnections,
				gameWorld.ChildAdded:Connect(function(child: Instance)
					if child.Name == "Plots" then
						watchPlotsFolder(child)
					end
				end)
			)
		end

		local gameWorld = Workspace:FindFirstChild("GameWorld")
		if gameWorld then
			watchGameWorld(gameWorld)
		else
			local topPlots = Workspace:FindFirstChild("Plots")
			if topPlots then
				watchPlotsFolder(topPlots)
			end
			table.insert(
				plotConnections,
				Workspace.ChildAdded:Connect(function(child: Instance)
					if child.Name == "GameWorld" then
						watchGameWorld(child)
					elseif child.Name == "Plots" then
						watchPlotsFolder(child)
					end
				end)
			)
		end
	end

	local function raycastPlotTile(ray: Ray): Instance?
		local tilesFolder = myTilesFolder
		if not tilesFolder then
			return nil
		end
		if not cachedRaycastParams or #cachedTileCandidates == 0 then
			rebuildTileRaycastCache()
		end
		local params = cachedRaycastParams
		if not params or #cachedTileCandidates == 0 then
			return nil
		end

		local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, params)
		if not result or not result.Instance then
			return nil
		end

		local hit: Instance? = result.Instance
		while hit and hit.Parent ~= tilesFolder do
			hit = hit.Parent
		end
		return hit
	end

	-- Hover highlight + Aperçu Fantôme 3D via RunService.RenderStepped (PC souris + Mobile tutoriel/maintien)
	interactionTrove:Connect(RunService.RenderStepped, function(dt: number)
		if isBlockedByModal() or not myTilesFolder then
			if hoveredTile or ghostCurrentTile or HoverHighlight.Adornee ~= nil then
				updateHoverHighlight(nil)
			end
			return
		end

		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			-- Mode Mobile : pose directe 1 tap conservée + fantôme 3D sur la case maintenue ou recommandée par le tutoriel
			local mobileTile: Instance? = if activeTouch and not activeTouch.cancelled
				then activeTouch.tile
				elseif typeof(ctx.GetTutorialTargetTile) == "function" then ctx.GetTutorialTargetTile()
				else nil
			if mobileTile and mobileTile:IsA("BasePart") then
				if moveModeActive then
					hideGhostPreview()
				else
					local _, _, _, unlocked, occupied = resolveTileInfo(mobileTile)
					local state: any = ctx.GetState() or {}
					local seedKey = ctx.GetSelectedSeedKey()
					local primaryId, _, _, seedCost = resolveSeedGhostInfo(seedKey, state)
					if primaryId ~= nil then
						local valid = unlocked and not occupied and ((tonumber(state.cash) or 0) >= seedCost)
						updateGhostOnTile(mobileTile, valid, seedKey, state)
					else
						hideGhostPreview()
					end
				end
			else
				hideGhostPreview()
			end
			if hoveredTile then
				HoverHighlight.Adornee = nil
				hoveredTile = nil
			end
			return
		end

		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end

		local mousePos = UserInputService:GetMouseLocation()
		local ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
		local tile = raycastPlotTile(ray)
		hoverRefreshAccum += dt
		if tile ~= hoveredTile or (tile and hoverRefreshAccum >= 0.20) then
			hoverRefreshAccum = 0
			updateHoverHighlight(tile)
		elseif ghostModel and ghostModel.Parent and ghostCurrentTile and ghostCurrentTile.Parent then
			-- Micro-respiration fluide 60 FPS du fantôme 3D posé sur la case survolée
			local topY = ghostCurrentTile.Position.Y + ghostCurrentTile.Size.Y * 0.5
			local bob = math.sin(os.clock() * 4.2) * 0.05
			ghostModel:PivotTo(
				CFrame.new(ghostCurrentTile.Position.X, topY + ghostBasePivotYOffset + bob, ghostCurrentTile.Position.Z)
			)
		end
	end)

	local function getTileAtScreenPos(pos: Vector3): Instance?
		if isBlockedByModal() then
			return nil
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return nil
		end
		local ray = camera:ScreenPointToRay(pos.X, pos.Y)
		return raycastPlotTile(ray)
	end

	-- Clic direct via Raycast caméra (MouseButton1 / MouseButton2 / Touch avec appui long) + Escape modale
	interactionTrove:Connect(UserInputService.InputBegan, function(input: InputObject, gameProcessedEvent: boolean)
		if input.KeyCode == Enum.KeyCode.Escape and not UserInputService:GetFocusedTextBox() then
			if parcelConfirmOpen then
				closeParcelConfirm()
				return
			elseif moveModeActive then
				setMoveMode(false)
				return
			end
		end
		if gameProcessedEvent then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local tile = getTileAtScreenPos(input.Position)
			if tile then
				-- Bloque le ClickDetector.MouseClick au relâchement pour éviter tout double-clic
				suppressClickUntil = os.clock() + 0.35
				handleTileClick(tile)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			local tile = getTileAtScreenPos(input.Position)
			if tile then
				tryInspectTile(tile)
			end
		elseif input.UserInputType == Enum.UserInputType.Touch then
			local tile = getTileAtScreenPos(input.Position)
			if not tile then
				return
			end

			-- Tous les taps mobiles (case vide, verrouillée ou occupée) attendent InputEnded + garde drag <= 16 px
			-- pour ne jamais planter ou acheter par accident lors d'un glissement caméra
			cancelActiveTouch()
			local touchState: ActiveTouchState = {
				input = input,
				tile = tile,
				startPos = Vector2.new(input.Position.X, input.Position.Y),
				cancelled = false,
				inspected = false,
				thread = nil,
			}
			activeTouch = touchState

			local _, _, _, unlocked, occupied = resolveTileInfo(tile)
			if not moveModeActive and not juiceAimMode and unlocked and occupied then
				touchState.thread = task.delay(0.45, function()
					touchState.thread = nil
					if activeTouch ~= touchState or touchState.cancelled then
						return
					end
					if isBlockedByModal() then
						cancelActiveTouch()
						return
					end
					local currentPos = Vector2.new(input.Position.X, input.Position.Y)
					if (currentPos - touchState.startPos).Magnitude > 16 then
						cancelActiveTouch()
						return
					end
					touchState.inspected = true
					suppressClickUntil = os.clock() + 0.35
					tryInspectTile(tile)
				end)
			end
		end
	end)

	interactionTrove:Connect(UserInputService.InputChanged, function(input: InputObject)
		local current = activeTouch
		if not current or input ~= current.input then
			return
		end
		local currentPos = Vector2.new(input.Position.X, input.Position.Y)
		if (currentPos - current.startPos).Magnitude > 16 then
			cancelActiveTouch()
		end
	end)

	interactionTrove:Connect(UserInputService.InputEnded, function(input: InputObject)
		local current = activeTouch
		if not current or input ~= current.input then
			return
		end
		activeTouch = nil
		if current.thread and coroutine.status(current.thread) == "suspended" then
			pcall(task.cancel, current.thread)
		end
		current.thread = nil

		if not current.inspected and not current.cancelled and not isBlockedByModal() then
			local endPos = Vector2.new(input.Position.X, input.Position.Y)
			if (endPos - current.startPos).Magnitude <= 16 then
				handleTileClick(current.tile)
			end
		end
	end)

	return {
		AttachPlot = attachPlot,
		Clear = function()
			setMoveMode(false)
			setJuiceAimMode(false)
			closeParcelConfirm()
			clearTilesFolderConnections()
			clearPlotConnections()
			destroyGhostModel()
			ghostTrove:Clean()
			modalTrove:Clean()
		end,
		Destroy = function()
			cancelActiveTouch()
			setMoveMode(false)
			setJuiceAimMode(false)
			closeParcelConfirm()
			clearTilesFolderConnections()
			clearPlotConnections()
			destroyGhostModel()
			ghostTrove:Destroy()
			modalTrove:Destroy()
			interactionTrove:Destroy()
		end,
		RefreshGhost = function()
			if hoveredTile and not isBlockedByModal() then
				updateHoverHighlight(hoveredTile)
			else
				updateHoverHighlight(nil)
			end
		end,
		IsConfirmOpen = function(): boolean
			return parcelConfirmOpen
		end,
		CloseConfirm = closeParcelConfirm,
		ToggleMoveMode = toggleMoveMode,
		SetMoveMode = setMoveMode,
		IsMoveModeActive = function(): boolean
			return moveModeActive
		end,
		ToggleJuiceAimMode = toggleJuiceAimMode,
		SetJuiceAimMode = setJuiceAimMode,
		IsJuiceAimMode = function(): boolean
			return juiceAimMode
		end,
		SyncState = function(state: any)
			if typeof(state) ~= "table" then
				return
			end
			if
				moveModeActive
				and (state.waveActive == true or state.inWave == true or (tonumber(state.freeMovesRemaining) or 0) <= 0)
			then
				setMoveMode(false)
			end
			if
				juiceAimMode
				and (
					not (state.waveActive == true or state.inWave == true)
					or state.gameOver == true
					or (tonumber(state.juiceGauge) or 0) < 100
				)
			then
				setJuiceAimMode(false)
			end
		end,
	}
end

return PlotInteraction
