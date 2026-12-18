--!strict
--[[
	================================================================================
	GameOverUI.luau — Modale Pédagogique de Défaite (« GW2 Moderne 2026 »)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Remplace l'ancienne bannière temporaire par une modale dédiée (`ZIndex = 48`)
	    dès que la maison tombe (`gameOver == true` ou `VisualFX("GameOver")`).
	  - Explique clairement au joueur :
	      1. Quelle vague a provoqué la défaite et quel zombie a percé (`killerName`).
	      2. Quelles mutations étaient actives sur la vague (badges colorés).
	      3. Un conseil tactique ciblé (`counterTip`) pour contrer ces menaces.
	      4. Le bilan de sa pelouse (plantes conservées à 100 % PV, remboursement
	         50 % des plantes détruites, plancher garanti `>= 75 $`).
	  - Propose deux actions encastrées à l'intérieur du cadre (marges >= 12 px) :
	      * CTA vert : `"🔄 Réessayer cette vague"` -> `FireServer("RetryWave")`
	      * Bouton secondaire : `"🧬 Aller au Labo"` -> ferme la modale, relance
	        la préparation via `"RetryWave"`, puis ouvre le Labo 3D (`MachineUI`).
	  - Nettoie 100 % de ses connexions et instances via `Trove`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultGameConfig: any = (require :: any)(SharedFolder:WaitForChild("GameConfig"))
local DefaultUIThemeAssets: any = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))

local ScriptModules = script.Parent
local DefaultUISkinHelper: any = (require :: any)(ScriptModules:WaitForChild("UISkinHelper"))
local AudioManager: any = (require :: any)(ScriptModules:WaitForChild("AudioManager"))

export type CounterSpec = {
	speciesId: string,
	organSlot: string,
	element: string?,
	reasonText: string?,
}

export type DefeatInfoPayload = {
	wave: number?,
	killerId: string?,
	killerName: string?,
	mutations: { string }?,
	counterTip: string?,
	counterSpec: CounterSpec?,
	lostPlantValue: number?,
	survivingPlants: number?,
	refundCash: number?,
	retryFloorCash: number?,
}

export type GameOverUIContext = {
	ScreenGui: ScreenGui,
	GameConfig: any?,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? },
	GetState: () -> any,
	CloseAllPanels: (() -> ())?,
	OpenMachinePanel: ((counterSpec: CounterSpec?) -> ())?,
}

export type GameOverController = {
	Panel: Frame,
	Show: (payload: DefeatInfoPayload?) -> (),
	Hide: () -> (),
	IsOpen: () -> boolean,
	SyncFromState: (state: any) -> (),
}

local GameOverUI = {}

-- Libellés et couleurs GW2 pour les badges de mutations actives
local MUTATION_BADGE_META: { [string]: { label: string, color: Color3 } } = {
	Carapace = { label = "🛡️ Carapace", color = Color3.fromRGB(145, 165, 185) },
	Sauteur = { label = "🦘 Sauteur", color = Color3.fromRGB(95, 225, 255) },
	Ignifuge = { label = "🔥 Ignifuge", color = Color3.fromRGB(255, 128, 56) },
	Antigivre = { label = "❄️ Antigivre", color = Color3.fromRGB(130, 210, 255) },
	Regenerant = { label = "💚 Régénérant", color = Color3.fromRGB(95, 236, 130) },
	SurchargeBrainrot = { label = "🟣 Surcharge", color = Color3.fromRGB(215, 95, 255) },
}

local FALLBACK_GW2_COLORS = {
	SteelMid = Color3.fromRGB(150, 174, 186),
	InkOutline = Color3.fromRGB(18, 30, 42),
	SlateDeep = Color3.fromRGB(24, 37, 51),
	SlatePanel = Color3.fromRGB(32, 48, 66),
	SlateCard = Color3.fromRGB(48, 68, 90),
	TextPrimary = Color3.fromRGB(244, 249, 255),
	TextSecondary = Color3.fromRGB(182, 202, 222),
	TextMuted = Color3.fromRGB(134, 156, 178),
	TextOnGold = Color3.fromRGB(38, 22, 6),
	GoldBg = Color3.fromRGB(255, 216, 86),
	GoldStroke = Color3.fromRGB(162, 102, 12),
	GoldText = Color3.fromRGB(255, 218, 88),
	GreenBg = Color3.fromRGB(74, 198, 82),
	GreenText = Color3.fromRGB(116, 236, 118),
	RedBg = Color3.fromRGB(208, 68, 72),
	RedText = Color3.fromRGB(255, 124, 128),
	CyanText = Color3.fromRGB(118, 228, 255),
}

local ORGAN_SLOT_LABELS: { [string]: string } = {
	Base = "Base",
	Stem = "Tige",
	Limbs = "Membres",
	Core = "Cœur",
	Head = "Tête",
	Hat = "Chapeau",
}

-- Ajoute une contrainte de taille texte lisible et bornée pour PC & Mobile
local function addTextConstraint(label: TextLabel | TextButton, minSz: number, maxSz: number)
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = minSz
	constraint.MaxTextSize = maxSz
	constraint.Parent = label
end

function GameOverUI.Init(ctx: GameOverUIContext): GameOverController
	local UIHelpers = ctx.UIHelpers
	local GameConfig = ctx.GameConfig or DefaultGameConfig
	local UISkinHelper = ctx.UISkinHelper or DefaultUISkinHelper
	local UIThemeAssets = ctx.UIThemeAssets or DefaultUIThemeAssets
	local GW2 = if UIThemeAssets and UIThemeAssets.GW2_COLORS then UIThemeAssets.GW2_COLORS else FALLBACK_GW2_COLORS

	local uiTrove = Trove.new()
	local lastActionAt = 0
	local lastRenderedSignature = ""
	local lastCounterSpec: CounterSpec? = nil

	-- Fond semi-transparent bloquant les clics en arrière-plan lorsque la modale est ouverte
	local Backdrop = Instance.new("Frame")
	Backdrop.Name = "GameOverBackdrop"
	Backdrop.Size = UDim2.fromScale(1, 1)
	Backdrop.BackgroundColor3 = Color3.fromRGB(10, 16, 24)
	Backdrop.BackgroundTransparency = 0.42
	Backdrop.BorderSizePixel = 0
	Backdrop.Active = true
	Backdrop.Visible = false
	Backdrop.ZIndex = 47
	Backdrop.Parent = ctx.ScreenGui

	uiTrove:Connect(Backdrop.Destroying, function()
		uiTrove:Clean()
	end)

	-- Cadre principal GW2 Moderne 2026 (strictement <= 0.86 largeur et <= 0.84 hauteur, compatible 800×360)
	local Panel = Instance.new("Frame")
	Panel.Name = "GameOverPanel"
	Panel.AnchorPoint = Vector2.new(0.5, 0.5)
	Panel.Position = UDim2.fromScale(0.5, 0.5)
	Panel.Size = UDim2.fromScale(0.80, 0.84)
	Panel.BackgroundColor3 = GW2.SlatePanel
	Panel.BackgroundTransparency = 1
	Panel.BorderSizePixel = 0
	Panel.ZIndex = 48
	Panel.Parent = Backdrop
	UISkinHelper.ApplyPanelSkin(Panel, {
		sliceScale = 0.50,
		fallbackColor = GW2.SlatePanel,
		fallbackStroke = GW2.SteelMid,
	})
	UISkinHelper.AttachCornerLeaves(Panel, {
		position = UDim2.fromOffset(8, -2),
		size = UDim2.fromOffset(36, 36),
		zIndex = 49,
	})

	local panelConstraint = Instance.new("UISizeConstraint")
	panelConstraint.MinSize = Vector2.new(300, 280)
	panelConstraint.MaxSize = Vector2.new(660, 456)
	panelConstraint.Parent = Panel

	-- Conteneur interne dédié aux marges (>= 12 px) pour respecter UISkinHelper
	local Content = Instance.new("Frame")
	Content.Name = "Content"
	Content.BackgroundTransparency = 1
	Content.Size = UDim2.fromScale(1, 1)
	Content.ZIndex = 49
	Content.Parent = Panel
	UIHelpers.addPadding(Content, 12, 14, 12, 14)

	-- En-tête danger GW2
	local HeaderBar = Instance.new("Frame")
	HeaderBar.Name = "HeaderBar"
	HeaderBar.Size = UDim2.new(1, 0, 0, 38)
	HeaderBar.BackgroundColor3 = GW2.SlateDeep
	HeaderBar.BackgroundTransparency = 1
	HeaderBar.ZIndex = 50
	HeaderBar.Parent = Content
	UISkinHelper.ApplyHeaderSkin(HeaderBar, {
		sliceScale = 0.42,
		fallbackColor = GW2.SlateDeep,
		fallbackStroke = GW2.RedBg,
	})

	local HeaderTitle = Instance.new("TextLabel")
	HeaderTitle.Name = "HeaderTitle"
	HeaderTitle.BackgroundTransparency = 1
	HeaderTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	HeaderTitle.Position = UDim2.fromScale(0.5, 0.5)
	HeaderTitle.Size = UDim2.fromScale(0.92, 0.78)
	HeaderTitle.Font = Enum.Font.GothamBlack
	HeaderTitle.TextScaled = true
	HeaderTitle.TextColor3 = GW2.RedText
	HeaderTitle.Text = "💀 DÉFAITE — VAGUE 1"
	HeaderTitle.ZIndex = 51
	HeaderTitle.Parent = HeaderBar
	addTextConstraint(HeaderTitle, 13, 21)
	UIHelpers.addStroke(HeaderTitle, GW2.InkOutline, 1.5, 0.15)

	-- Zone centrale empilée (Cause + Carte Contre conseillé + Bilan)
	local BodyFrame = Instance.new("Frame")
	BodyFrame.Name = "BodyFrame"
	BodyFrame.BackgroundTransparency = 1
	BodyFrame.Position = UDim2.fromOffset(0, 44)
	BodyFrame.Size = UDim2.new(1, 0, 1, -94)
	BodyFrame.ZIndex = 50
	BodyFrame.Parent = Content

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Padding = UDim.new(0, 6)
	bodyLayout.Parent = BodyFrame

	-- 1) Carte Cause & Mutations actives
	local CauseBox = Instance.new("Frame")
	CauseBox.Name = "CauseBox"
	CauseBox.LayoutOrder = 1
	CauseBox.Size = UDim2.new(1, 0, 0.24, -4)
	CauseBox.BackgroundColor3 = GW2.SlateDeep
	CauseBox.BackgroundTransparency = 1
	CauseBox.ZIndex = 50
	CauseBox.Parent = BodyFrame
	UISkinHelper.ApplyInsetSkin(CauseBox, {
		sliceScale = 0.44,
		fallbackColor = GW2.SlateDeep,
		fallbackStroke = GW2.SteelMid,
	})

	local CauseContent = Instance.new("Frame")
	CauseContent.Name = "CauseContent"
	CauseContent.BackgroundTransparency = 1
	CauseContent.Size = UDim2.fromScale(1, 1)
	CauseContent.ZIndex = 51
	CauseContent.Parent = CauseBox
	UIHelpers.addPadding(CauseContent, 5, 10, 5, 10)

	local KillerLabel = Instance.new("TextLabel")
	KillerLabel.Name = "KillerLabel"
	KillerLabel.BackgroundTransparency = 1
	KillerLabel.Size = UDim2.fromScale(1, 0.46)
	KillerLabel.Font = Enum.Font.GothamBold
	KillerLabel.TextScaled = true
	KillerLabel.TextXAlignment = Enum.TextXAlignment.Left
	KillerLabel.TextColor3 = GW2.TextPrimary
	KillerLabel.Text = "Percée par : Zombie Basique"
	KillerLabel.ZIndex = 52
	KillerLabel.Parent = CauseContent
	addTextConstraint(KillerLabel, 11, 16)

	local MutationsRow = Instance.new("Frame")
	MutationsRow.Name = "MutationsRow"
	MutationsRow.BackgroundTransparency = 1
	MutationsRow.Position = UDim2.fromScale(0, 0.50)
	MutationsRow.Size = UDim2.fromScale(1, 0.50)
	MutationsRow.ZIndex = 52
	MutationsRow.Parent = CauseContent

	local mutationsLayout = Instance.new("UIListLayout")
	mutationsLayout.FillDirection = Enum.FillDirection.Horizontal
	mutationsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	mutationsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	mutationsLayout.Padding = UDim.new(0, 6)
	mutationsLayout.Parent = MutationsRow

	-- 2) Carte « Contre conseillé » (Portrait espèce + organe + élément + conseil tactique)
	local CounterCard = Instance.new("Frame")
	CounterCard.Name = "CounterCard"
	CounterCard.LayoutOrder = 2
	CounterCard.Size = UDim2.new(1, 0, 0.48, -4)
	CounterCard.BackgroundColor3 = GW2.SlateDeep
	CounterCard.BackgroundTransparency = 1
	CounterCard.ZIndex = 50
	CounterCard.Parent = BodyFrame
	UISkinHelper.ApplyInsetSkin(CounterCard, {
		sliceScale = 0.44,
		fallbackColor = GW2.SlateDeep,
		fallbackStroke = GW2.GoldBg,
	})

	local CounterContent = Instance.new("Frame")
	CounterContent.Name = "CounterContent"
	CounterContent.BackgroundTransparency = 1
	CounterContent.Size = UDim2.fromScale(1, 1)
	CounterContent.ZIndex = 51
	CounterContent.Parent = CounterCard
	UIHelpers.addPadding(CounterContent, 6, 10, 6, 10)

	local CounterPortraitFrame = Instance.new("Frame")
	CounterPortraitFrame.Name = "CounterPortraitFrame"
	CounterPortraitFrame.AnchorPoint = Vector2.new(0, 0.5)
	CounterPortraitFrame.Position = UDim2.fromScale(0, 0.5)
	CounterPortraitFrame.Size = UDim2.fromScale(0.18, 0.88)
	CounterPortraitFrame.BackgroundColor3 = GW2.SlateCard
	CounterPortraitFrame.BorderSizePixel = 0
	CounterPortraitFrame.ZIndex = 52
	CounterPortraitFrame.Parent = CounterContent
	UIHelpers.addCorner(CounterPortraitFrame, 8)
	UIHelpers.addStroke(CounterPortraitFrame, GW2.GoldBg, 1.5, 0.1)

	local portraitAspect = Instance.new("UIAspectRatioConstraint")
	portraitAspect.AspectRatio = 1
	portraitAspect.DominantAxis = Enum.DominantAxis.Height
	portraitAspect.Parent = CounterPortraitFrame

	local CounterPortraitImg = Instance.new("ImageLabel")
	CounterPortraitImg.Name = "Portrait"
	CounterPortraitImg.BackgroundTransparency = 1
	CounterPortraitImg.AnchorPoint = Vector2.new(0.5, 0.5)
	CounterPortraitImg.Position = UDim2.fromScale(0.5, 0.5)
	CounterPortraitImg.Size = UDim2.fromScale(0.88, 0.88)
	CounterPortraitImg.ScaleType = Enum.ScaleType.Fit
	CounterPortraitImg.ZIndex = 53
	CounterPortraitImg.Parent = CounterPortraitFrame

	local CounterPortraitFallback = Instance.new("TextLabel")
	CounterPortraitFallback.Name = "FallbackIcon"
	CounterPortraitFallback.BackgroundTransparency = 1
	CounterPortraitFallback.Size = UDim2.fromScale(1, 1)
	CounterPortraitFallback.Font = Enum.Font.GothamBlack
	CounterPortraitFallback.TextScaled = true
	CounterPortraitFallback.TextColor3 = GW2.GoldText
	CounterPortraitFallback.Text = "🧬"
	CounterPortraitFallback.ZIndex = 53
	CounterPortraitFallback.Parent = CounterPortraitFrame
	addTextConstraint(CounterPortraitFallback, 14, 24)

	local CounterTextCol = Instance.new("Frame")
	CounterTextCol.Name = "CounterTextCol"
	CounterTextCol.BackgroundTransparency = 1
	CounterTextCol.Position = UDim2.new(0.19, 6, 0, 0)
	CounterTextCol.Size = UDim2.new(0.81, -6, 1, 0)
	CounterTextCol.ZIndex = 52
	CounterTextCol.Parent = CounterContent

	local CounterHeader = Instance.new("TextLabel")
	CounterHeader.Name = "CounterHeader"
	CounterHeader.BackgroundTransparency = 1
	CounterHeader.Size = UDim2.fromScale(1, 0.34)
	CounterHeader.Font = Enum.Font.GothamBlack
	CounterHeader.TextScaled = true
	CounterHeader.TextXAlignment = Enum.TextXAlignment.Left
	CounterHeader.TextColor3 = GW2.GoldText
	CounterHeader.Text = "🎯 CONTRE CONSEILLÉ : PISTO SIGMA • MEMBRES"
	CounterHeader.ZIndex = 52
	CounterHeader.Parent = CounterTextCol
	addTextConstraint(CounterHeader, 10, 14)

	local CounterReasonLabel = Instance.new("TextLabel")
	CounterReasonLabel.Name = "CounterReasonLabel"
	CounterReasonLabel.BackgroundTransparency = 1
	CounterReasonLabel.Position = UDim2.fromScale(0, 0.36)
	CounterReasonLabel.Size = UDim2.fromScale(1, 0.64)
	CounterReasonLabel.Font = Enum.Font.GothamMedium
	CounterReasonLabel.TextWrapped = true
	CounterReasonLabel.TextScaled = true
	CounterReasonLabel.TextXAlignment = Enum.TextXAlignment.Left
	CounterReasonLabel.TextYAlignment = Enum.TextYAlignment.Center
	CounterReasonLabel.TextColor3 = GW2.CyanText
	CounterReasonLabel.Text = "Utilise le Labo pour greffer le contre adapté !"
	CounterReasonLabel.ZIndex = 52
	CounterReasonLabel.Parent = CounterTextCol
	addTextConstraint(CounterReasonLabel, 10, 14)

	-- 3) Carte Bilan Pelouse & Plancher garanti
	local SummaryBox = Instance.new("Frame")
	SummaryBox.Name = "SummaryBox"
	SummaryBox.LayoutOrder = 3
	SummaryBox.Size = UDim2.new(1, 0, 0.28, -4)
	SummaryBox.BackgroundColor3 = GW2.SlateDeep
	SummaryBox.BackgroundTransparency = 1
	SummaryBox.ZIndex = 50
	SummaryBox.Parent = BodyFrame
	UISkinHelper.ApplyInsetSkin(SummaryBox, {
		sliceScale = 0.44,
		fallbackColor = GW2.SlateDeep,
		fallbackStroke = GW2.SteelMid,
	})

	local SummaryContent = Instance.new("Frame")
	SummaryContent.Name = "SummaryContent"
	SummaryContent.BackgroundTransparency = 1
	SummaryContent.Size = UDim2.fromScale(1, 1)
	SummaryContent.ZIndex = 51
	SummaryContent.Parent = SummaryBox
	UIHelpers.addPadding(SummaryContent, 5, 10, 5, 10)

	local SummaryTopLabel = Instance.new("TextLabel")
	SummaryTopLabel.Name = "SummaryTopLabel"
	SummaryTopLabel.BackgroundTransparency = 1
	SummaryTopLabel.Size = UDim2.fromScale(1, 0.48)
	SummaryTopLabel.Font = Enum.Font.GothamBold
	SummaryTopLabel.TextScaled = true
	SummaryTopLabel.TextXAlignment = Enum.TextXAlignment.Left
	SummaryTopLabel.TextColor3 = GW2.GreenText
	SummaryTopLabel.Text = "🌱 Pelouse conservée : 0 plantes soignées à 100 %"
	SummaryTopLabel.ZIndex = 52
	SummaryTopLabel.Parent = SummaryContent
	addTextConstraint(SummaryTopLabel, 10, 15)

	local SummaryBottomLabel = Instance.new("TextLabel")
	SummaryBottomLabel.Name = "SummaryBottomLabel"
	SummaryBottomLabel.BackgroundTransparency = 1
	SummaryBottomLabel.Position = UDim2.fromScale(0, 0.50)
	SummaryBottomLabel.Size = UDim2.fromScale(1, 0.50)
	SummaryBottomLabel.Font = Enum.Font.GothamMedium
	SummaryBottomLabel.TextScaled = true
	SummaryBottomLabel.TextXAlignment = Enum.TextXAlignment.Left
	SummaryBottomLabel.TextColor3 = GW2.TextSecondary
	SummaryBottomLabel.Text = "💰 Remboursement (50 % pertes) : +0 $  •  Plancher garanti : >= 75 $"
	SummaryBottomLabel.ZIndex = 52
	SummaryBottomLabel.Parent = SummaryContent
	addTextConstraint(SummaryBottomLabel, 10, 14)

	-- Barre d'actions encastrée en pied de panneau (hauteur 44 px >= 44 px tactile, strictement dans le cadre)
	local ActionsRow = Instance.new("Frame")
	ActionsRow.Name = "ActionsRow"
	ActionsRow.BackgroundTransparency = 1
	ActionsRow.AnchorPoint = Vector2.new(0, 1)
	ActionsRow.Position = UDim2.fromScale(0, 1)
	ActionsRow.Size = UDim2.new(1, 0, 0, 44)
	ActionsRow.ZIndex = 50
	ActionsRow.Parent = Content

	local RetryButton = Instance.new("TextButton")
	RetryButton.Name = "RetryWaveButton"
	RetryButton.AutoButtonColor = false
	RetryButton.Selectable = true
	RetryButton.Size = UDim2.new(0.52, -6, 1, 0)
	RetryButton.Position = UDim2.fromScale(0, 0)
	RetryButton.Font = Enum.Font.GothamBlack
	RetryButton.TextScaled = true
	RetryButton.TextColor3 = GW2.TextPrimary
	RetryButton.Text = "🔄 Réessayer cette vague"
	RetryButton.ZIndex = 51
	RetryButton.Parent = ActionsRow
	addTextConstraint(RetryButton, 11, 16)
	UISkinHelper.ApplyButtonSkin(RetryButton, "Green", { sliceScale = 0.40 })

	local LabButton = Instance.new("TextButton")
	LabButton.Name = "GoToLabButton"
	LabButton.AutoButtonColor = false
	LabButton.Selectable = true
	LabButton.Size = UDim2.new(0.48, -6, 1, 0)
	LabButton.Position = UDim2.new(0.52, 6, 0, 0)
	LabButton.Font = Enum.Font.GothamBlack
	LabButton.TextScaled = true
	LabButton.TextColor3 = GW2.TextOnGold
	LabButton.Text = "🧬 Greffer le contre au Labo"
	LabButton.ZIndex = 51
	LabButton.Parent = ActionsRow
	addTextConstraint(LabButton, 11, 15)
	UISkinHelper.ApplyButtonSkin(LabButton, "Gold", { sliceScale = 0.40 })

	local function clearMutationsRow()
		for _, child in ipairs(MutationsRow:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	local function renderMutations(mutations: { string })
		clearMutationsRow()
		if #mutations == 0 then
			local noneLbl = Instance.new("TextLabel")
			noneLbl.Name = "NoMutationLabel"
			noneLbl.BackgroundTransparency = 1
			noneLbl.Size = UDim2.fromScale(1, 1)
			noneLbl.Font = Enum.Font.GothamMedium
			noneLbl.TextScaled = true
			noneLbl.TextXAlignment = Enum.TextXAlignment.Left
			noneLbl.TextColor3 = GW2.TextMuted
			noneLbl.Text = "Mutations actives : Aucune (vague standard)"
			noneLbl.ZIndex = 53
			noneLbl.Parent = MutationsRow
			addTextConstraint(noneLbl, 10, 13)
			return
		end

		for idx, mutId in ipairs(mutations) do
			local meta = MUTATION_BADGE_META[mutId]
			local col = if meta then meta.color else GW2.GoldText
			local text = if meta then meta.label else tostring(mutId)

			local badge = Instance.new("Frame")
			badge.Name = "MutBadge_" .. tostring(idx)
			badge.LayoutOrder = idx
			badge.AutomaticSize = Enum.AutomaticSize.X
			badge.Size = UDim2.fromScale(0, 0.86)
			badge.BackgroundColor3 = GW2.SlateCard
			badge.ZIndex = 53
			badge.Parent = MutationsRow
			UIHelpers.addCorner(badge, 6)
			UIHelpers.addStroke(badge, col, 1.5, 0.1)
			UIHelpers.addPadding(badge, 2, 8, 2, 8)

			local badgeLbl = Instance.new("TextLabel")
			badgeLbl.BackgroundTransparency = 1
			badgeLbl.AutomaticSize = Enum.AutomaticSize.X
			badgeLbl.Size = UDim2.fromScale(0, 1)
			badgeLbl.Font = Enum.Font.GothamBold
			badgeLbl.TextScaled = true
			badgeLbl.TextColor3 = col
			badgeLbl.Text = text
			badgeLbl.ZIndex = 54
			badgeLbl.Parent = badge
			addTextConstraint(badgeLbl, 10, 13)
		end
	end

	local function hide()
		Backdrop.Visible = false
		lastRenderedSignature = ""
	end

	local function show(payload: DefeatInfoPayload?)
		local state = ctx.GetState()
		local info: DefeatInfoPayload = if type(payload) == "table"
			then payload
			elseif type(state) == "table" and type(state.defeatInfo) == "table" then state.defeatInfo
			else {}

		local waveNum = math.max(
			1,
			math.floor(tonumber(info.wave) or (if type(state) == "table" then tonumber(state.wave) else nil) or 1)
		)
		local killerName = tostring(info.killerName or "Zombie")
		local mutations: { string } = if type(info.mutations) == "table"
			then info.mutations :: { string }
			elseif type(state) == "table" and type(state.activeMutations) == "table" then state.activeMutations
			else {}
		local counterTip = tostring(
			info.counterTip or "Place des Tournesols à l'arrière et utilise le Labo pour greffer des éléments !"
		)
		local survivingPlants = math.max(0, math.floor(tonumber(info.survivingPlants) or 0))
		local refundCash = math.max(0, math.floor(tonumber(info.refundCash) or 0))
		local floorCash = math.max(75, math.floor(tonumber(info.retryFloorCash) or 75))

		local signature = string.format(
			"%d|%s|%s|%d|%d",
			waveNum,
			killerName,
			table.concat(mutations, ","),
			survivingPlants,
			refundCash
		)

		HeaderTitle.Text = string.format("💀 DÉFAITE — VAGUE %d", waveNum)
		KillerLabel.Text = string.format("Percée par : %s", killerName)

		-- Résolution de la carte « Contre conseillé » (`defeatInfo.counterSpec` ou repli dynamique)
		local resolvedSpec: CounterSpec? = nil
		if type(info.counterSpec) == "table" and type(info.counterSpec.speciesId) == "string" then
			resolvedSpec = {
				speciesId = info.counterSpec.speciesId,
				organSlot = tostring(info.counterSpec.organSlot or "Core"),
				element = if type(info.counterSpec.element) == "string" and info.counterSpec.element ~= ""
					then info.counterSpec.element
					else nil,
				reasonText = if type(info.counterSpec.reasonText) == "string"
						and info.counterSpec.reasonText ~= ""
					then info.counterSpec.reasonText
					else counterTip,
			}
		elseif GameConfig and type(GameConfig.GetZombieCounterAdvice) == "function" then
			local adv = GameConfig.GetZombieCounterAdvice(tostring(info.killerId or "ZombieBasique"), mutations)
			if type(adv) == "table" and type(adv.speciesId) == "string" then
				resolvedSpec = {
					speciesId = adv.speciesId,
					organSlot = tostring(adv.organSlot or "Core"),
					element = adv.element,
					reasonText = adv.reasonText or counterTip,
				}
			end
		end
		lastCounterSpec = resolvedSpec

		if resolvedSpec then
			local plantCfg = if GameConfig and GameConfig.PLANTS then GameConfig.PLANTS[resolvedSpec.speciesId] else nil
			local speciesName = if plantCfg and plantCfg.name then tostring(plantCfg.name) else resolvedSpec.speciesId
			local slotLabel = ORGAN_SLOT_LABELS[resolvedSpec.organSlot] or resolvedSpec.organSlot
			local elemSuffix = if resolvedSpec.element then (" (" .. resolvedSpec.element .. ")") else ""
			CounterHeader.Text =
				string.format("🎯 CONTRE CONSEILLÉ : %s • %s%s", speciesName, slotLabel, elemSuffix)

			local reasonMsg = tostring(resolvedSpec.reasonText or counterTip)
			if #mutations > 0 and counterTip ~= "" and counterTip ~= reasonMsg then
				CounterReasonLabel.Text = reasonMsg .. " — " .. counterTip
			else
				CounterReasonLabel.Text = reasonMsg
			end

			local portraitAsset = if UIThemeAssets and UIThemeAssets.Portraits
				then UIThemeAssets.Portraits[resolvedSpec.speciesId]
				else nil
			local portraitId: string? = if type(portraitAsset) == "table"
				then (if type(portraitAsset.id) == "string" then portraitAsset.id else nil)
				elseif type(portraitAsset) == "string" then portraitAsset
				else nil
			if portraitId and portraitId ~= "" then
				CounterPortraitImg.Image = portraitId
				CounterPortraitImg.Visible = true
				CounterPortraitFallback.Visible = false
			else
				CounterPortraitImg.Image = ""
				CounterPortraitImg.Visible = false
				CounterPortraitFallback.Visible = true
			end
			LabButton.Text = "🧬 Greffer le contre au Labo"
		else
			CounterHeader.Text = "💡 CONSEIL TACTIQUE POUR CONTRE-ATTAQUER"
			CounterReasonLabel.Text = counterTip
			CounterPortraitImg.Image = ""
			CounterPortraitImg.Visible = false
			CounterPortraitFallback.Visible = true
			LabButton.Text = "🧬 Aller au Labo"
		end

		local plantWord = if survivingPlants > 1 then "plantes conservées" else "plante conservée"
		SummaryTopLabel.Text =
			string.format("🌱 Pelouse : %d %s (soignées à 100 %% au retour)", survivingPlants, plantWord)
		SummaryBottomLabel.Text = string.format(
			"💰 Remboursement (50 %% pertes) : +%d $  •  Plancher garanti : >= %d $",
			refundCash,
			floorCash
		)

		if signature ~= lastRenderedSignature then
			lastRenderedSignature = signature
			renderMutations(mutations)
		end

		if not Backdrop.Visible then
			if ctx.CloseAllPanels then
				ctx.CloseAllPanels()
			end
			Backdrop.Visible = true
			Panel.Size = UDim2.fromScale(0.74, 0.78)
			TweenService:Create(Panel, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromScale(0.80, 0.84),
			}):Play()
		end
	end

	local retrySuppressUntil = 0

	local function syncFromState(state: any)
		if type(state) ~= "table" then
			return
		end
		local hp = tonumber(state.houseHp) or 5
		local isGameOver = (state.gameOver == true) or (hp <= 0)
		if isGameOver then
			-- Anti-race : ignore un paquet gameOver encore en transit juste après RetryWave / Aller au Labo
			if os.clock() < retrySuppressUntil then
				return
			end
			show(if type(state.defeatInfo) == "table" then state.defeatInfo else nil)
		else
			retrySuppressUntil = 0
			if Backdrop.Visible then
				hide()
			end
		end
	end

	local function fireRetryWave()
		retrySuppressUntil = os.clock() + 1.5
		local restartRemote = ctx.Remotes.RestartGame or ctx.Remotes.RestartPlot
		if restartRemote then
			restartRemote:FireServer("RetryWave")
		end
	end

	uiTrove:Connect(RetryButton.Activated, function()
		local now = os.clock()
		if now - lastActionAt < 0.45 then
			return
		end
		lastActionAt = now
		AudioManager.PlayUI("Click")
		hide()
		fireRetryWave()
	end)

	uiTrove:Connect(LabButton.Activated, function()
		local now = os.clock()
		if now - lastActionAt < 0.45 then
			return
		end
		lastActionAt = now
		AudioManager.PlayUI("Click")
		local specToSend = lastCounterSpec
		hide()
		fireRetryWave()
		if ctx.OpenMachinePanel then
			ctx.OpenMachinePanel(specToSend)
		end
	end)

	return {
		Panel = Panel,
		Show = show,
		Hide = hide,
		IsOpen = function(): boolean
			return Backdrop.Visible
		end,
		SyncFromState = syncFromState,
	}
end

return GameOverUI
