--!strict
--[[
	================================================================================
	QuestsUI.luau — Fenêtre des Quêtes & Succès « PvZ GW2 Moderne 2026 »
	================================================================================
	Rôle de ce module :
	  1. Afficher le panneau central "QUÊTES & SUCCÈS" habillé en GW2 Moderne 2026
	     (`Panel_GW2_Steel`, `sliceScale = 0.50`, feuilles PvZ discrètes en haut à
	     gauche, ruban titre `Header_GW2_Slate` centré à `Y = -6`, bouton fermer
	     `38×38` encastré à l'intérieur du coin haut-droit), 100 % débranchable via
	     `UIThemeAssets.USE_SKIN_ASSETS = true / false`.
	  2. Aligner sur une même barre sous-en-tête (`Y = 50`, `36 px`) le bandeau
	     `Reset UTC` à gauche (`ApplyInsetSkin`) et les 2 onglets à droite
	     (`"Gold"` + `TextOnGold` actif, `"Slate"` + `TextPrimary` inactif) :
	     - "Journalières (UTC)" : les 3 quêtes du jour (reset à minuit UTC).
	     - "Succès de Ferme"    : les 5 objectifs permanents à long terme.
	  3. Afficher chaque objectif dans une cuve `ApplyInsetSkin` (`Y = 94` à
	     `Height - 16`, marges `X = 20`) sur carte sombre `ApplySlotSkin(card, canClaim)`
	     (`Slot_GW2_Slate` en cours, `Slot_GW2_Gold` prête à réclamer avec encres
	     sombres lisibles et bouton vert `"Green"` `"Réclamer"`), piste sombre
	     `SlateDeep` + barre verte `GW2.GreenBg`, récompense dorée `GW2.GoldText`
	     + icône `Hud/BrainCash` dans une pilule sombre dédiée. Zéro fond blanc !
	  4. Mettre à jour proprement la pastille `ctx.QuestsBadge` via `UpdateBadge`
	     et envoyer l'événement sécurisé `ClaimQuestReward` au serveur.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultUIThemeAssets = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local DefaultUISkinHelper = (require :: any)(script.Parent:WaitForChild("UISkinHelper"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type QuestsUIContext = {
	ScreenGui: ScreenGui,
	QuestsBadge: GuiObject?,
	GameConfig: any,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? }?,
	GetState: () -> any,
	CloseAllPanels: () -> (),
	ShowToast: (message: string, accentColor: Color3?, duration: number?) -> (),
}

type GW2Palette = {
	SteelLight: Color3,
	SteelMid: Color3,
	SteelDark: Color3,
	InkOutline: Color3,
	SlateDeep: Color3,
	SlatePanel: Color3,
	SlateCard: Color3,
	SlateHover: Color3,
	SlateMuted: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextMuted: Color3,
	TextOnGold: Color3,
	GoldBg: Color3,
	GoldStroke: Color3,
	GoldText: Color3,
	GreenBg: Color3,
	GreenText: Color3,
	RedBg: Color3,
	RedText: Color3,
	CyanText: Color3,
	WoodBg: Color3,
	WoodText: Color3,
}

-- Palette de secours « GW2 Moderne 2026 » si `UIThemeAssets.GW2_COLORS` n'est pas injectée
local FALLBACK_GW2: GW2Palette = {
	SteelLight = Color3.fromRGB(186, 206, 214),
	SteelMid = Color3.fromRGB(150, 174, 186),
	SteelDark = Color3.fromRGB(88, 110, 124),
	InkOutline = Color3.fromRGB(18, 30, 42),
	SlateDeep = Color3.fromRGB(24, 37, 51),
	SlatePanel = Color3.fromRGB(32, 48, 66),
	SlateCard = Color3.fromRGB(48, 68, 90),
	SlateHover = Color3.fromRGB(64, 88, 114),
	SlateMuted = Color3.fromRGB(36, 50, 66),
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
	WoodBg = Color3.fromRGB(184, 130, 76),
	WoodText = Color3.fromRGB(42, 22, 8),
}

-- Assombrissement léger de `Slot_GW2_Slate` pour un contraste optimal sur textes clairs
local SLOT_SLATE_TINT = Color3.fromRGB(190, 204, 218)
-- Encre secondaire sombre utilisée uniquement sur carte dorée (`Slot_GW2_Gold`)
local GOLD_CARD_BODY_INK = Color3.fromRGB(68, 42, 14)
-- Contour vert foncé pour le bouton d'action `"Green"` (`Réclamer`)
local COLOR_GREEN_STROKE = Color3.fromRGB(16, 64, 24)

local QuestsUI = {}

-- Retire tout emoji potentiellement cassé dans les textes de quêtes (U+1FAD8)
local function sanitizeText(raw: string): string
	local cleaned = string.gsub(raw, "\u{1FAD8}", "")
	cleaned = string.gsub(cleaned, "^%s+", "")
	return cleaned
end

-- Fonction d'initialisation appelée une seule fois par GardenClient au démarrage.
-- Crée toute l'interface du panneau Quêtes et retourne `{ Panel, Refresh, UpdateBadge }`.
function QuestsUI.Init(ctx: QuestsUIContext)
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper = ctx.UISkinHelper or DefaultUISkinHelper
	local UIThemeAssets = ctx.UIThemeAssets or DefaultUIThemeAssets
	local COLORS = UIHelpers.COLORS
	local GW2: GW2Palette = if typeof(UIThemeAssets) == "table" and typeof(UIThemeAssets.GW2_COLORS) == "table"
		then UIThemeAssets.GW2_COLORS :: GW2Palette
		else FALLBACK_GW2
	local Remotes = ctx.Remotes or {}
	local ClaimQuestRewardRemote = Remotes.ClaimQuestReward

	local panelTrove = Trove.new()
	local isAlive = true
	panelTrove:Add(function()
		isAlive = false
	end)

	-- Onglet actif par défaut ("daily" = Quêtes du jour, "achievement" = Succès permanents)
	local activeTab: "daily" | "achievement" = "daily"
	-- Horloge locale de référence pour décompter le temps restant jusqu'au reset UTC
	local resetDeadlineClock: number? = nil
	-- Dernière référence `st.quests` reçue du serveur (évite de réinitialiser le timer sur un delta partiel ou changement d'onglet)
	local lastQuestsRef: any = nil
	-- Indique que la liste doit être synchronisée dès la prochaine ouverture
	local panelDirty: boolean = true

	-- Ajoute un contour contextuel net autour d'un texte (jamais Border)
	local function addTextStroke(label: TextLabel, color: Color3, thickness: number, transparency: number): UIStroke
		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = thickness
		stroke.Transparency = transparency
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		stroke.Parent = label
		return stroke
	end

	-- Crée un label enfant dédié sur un TextButton (`btn.Text = ""`) pour contrôler
	-- proprement `TextOnGold` (stroke OFF sur `"Gold"`) vs `TextPrimary` (stroke ON sur `"Slate"`/`"Green"`).
	local function attachButtonLabel(
		btn: TextButton,
		text: string,
		minSize: number,
		maxSize: number,
		zIndex: number
	): (TextLabel, UIStroke)
		btn.Text = ""
		local lbl = Instance.new("TextLabel")
		lbl.Name = "ButtonLabel"
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.Position = UDim2.fromScale(0.5, 0.5)
		lbl.Size = UDim2.fromScale(0.88, 0.72)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextColor3 = GW2.TextPrimary
		lbl.Text = text
		lbl.Active = false
		lbl.Selectable = false
		lbl.ZIndex = zIndex
		lbl.Parent = btn

		local constraint = Instance.new("UITextSizeConstraint")
		constraint.MinTextSize = minSize
		constraint.MaxTextSize = maxSize
		constraint.Parent = lbl

		local stroke = addTextStroke(lbl, GW2.InkOutline, 1.6, 0.16)
		return lbl, stroke
	end

	-- ========================================================================
	-- SECTION 1 : CADRE PRINCIPAL GW2 ACIER-MENTHE RIVETÉ (`Panel_GW2_Steel`)
	-- ========================================================================
	local QuestsPanel = Instance.new("Frame")
	QuestsPanel.Name = "QuestsPanel"
	QuestsPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	QuestsPanel.Position = UDim2.fromScale(0.5, 0.5)
	QuestsPanel.Size = UDim2.fromScale(0.84, 0.80)
	QuestsPanel.BackgroundColor3 = GW2.SlatePanel
	QuestsPanel.BackgroundTransparency = 0
	QuestsPanel.ClipsDescendants = false
	QuestsPanel.Visible = false
	QuestsPanel.ZIndex = 20
	QuestsPanel.Parent = ScreenGui
	UISkinHelper.ApplyPanelSkin(QuestsPanel, { sliceScale = 0.50 })

	-- Touche organique PvZ discrète en haut à gauche
	if type(UISkinHelper.AttachCornerLeaves) == "function" then
		UISkinHelper.AttachCornerLeaves(QuestsPanel)
	end

	panelTrove:Connect(QuestsPanel.Destroying, function()
		panelTrove:Clean()
	end)

	-- Contrainte de taille pour rester lisible sur téléphone comme sur écran 1080p
	local QuestsSizeConstraint = Instance.new("UISizeConstraint")
	QuestsSizeConstraint.MaxSize = Vector2.new(900, 600)
	QuestsSizeConstraint.MinSize = Vector2.new(320, 300)
	QuestsSizeConstraint.Parent = QuestsPanel

	-- ========================================================================
	-- SECTION 2 : RUBAN TITRE `Header_GW2_Slate` & BOUTON `X` ENCASTRÉ (`38×38`)
	-- ========================================================================
	local QuestsHeader = Instance.new("Frame")
	QuestsHeader.Name = "QuestsHeader"
	QuestsHeader.AnchorPoint = Vector2.new(0.5, 0)
	QuestsHeader.Position = UDim2.new(0.5, 0, 0, -6)
	QuestsHeader.Size = UDim2.new(0.50, 0, 0, 48)
	QuestsHeader.BackgroundColor3 = GW2.SlatePanel
	QuestsHeader.ZIndex = 24
	QuestsHeader.Parent = QuestsPanel
	UISkinHelper.ApplyHeaderSkin(QuestsHeader)

	local HeaderSizeConstraint = Instance.new("UISizeConstraint")
	HeaderSizeConstraint.MinSize = Vector2.new(200, 44)
	HeaderSizeConstraint.MaxSize = Vector2.new(340, 50)
	HeaderSizeConstraint.Parent = QuestsHeader

	local QuestsTitle = Instance.new("TextLabel")
	QuestsTitle.Name = "QuestsTitle"
	QuestsTitle.BackgroundTransparency = 1
	QuestsTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	QuestsTitle.Position = UDim2.fromScale(0.5, 0.5)
	QuestsTitle.Size = UDim2.fromScale(0.86, 0.68)
	QuestsTitle.Font = Enum.Font.GothamBlack
	QuestsTitle.TextScaled = true
	QuestsTitle.TextXAlignment = Enum.TextXAlignment.Center
	QuestsTitle.TextColor3 = GW2.TextPrimary
	QuestsTitle.Text = "QUÊTES & SUCCÈS"
	QuestsTitle.ZIndex = 25
	QuestsTitle.Parent = QuestsHeader
	addTextStroke(QuestsTitle, GW2.InkOutline, 2.2, 0.12)

	local TitleConstraint = Instance.new("UITextSizeConstraint")
	TitleConstraint.MinTextSize = 14
	TitleConstraint.MaxTextSize = 22
	TitleConstraint.Parent = QuestsTitle

	-- Bouton fermer `38×38` strictement encastré à l'intérieur du coin haut-droit
	local QuestsCloseBtn = Instance.new("TextButton")
	QuestsCloseBtn.Name = "QuestsCloseBtn"
	QuestsCloseBtn.AnchorPoint = Vector2.new(1, 0)
	QuestsCloseBtn.Position = UDim2.new(1, -14, 0, 12)
	QuestsCloseBtn.Size = UDim2.fromOffset(38, 38)
	QuestsCloseBtn.BackgroundColor3 = GW2.RedBg
	QuestsCloseBtn.Font = Enum.Font.GothamBlack
	QuestsCloseBtn.TextSize = 18
	QuestsCloseBtn.TextColor3 = GW2.TextPrimary
	QuestsCloseBtn.Text = "X"
	QuestsCloseBtn.ZIndex = 26
	QuestsCloseBtn.Parent = QuestsPanel
	UISkinHelper.ApplyButtonSkin(QuestsCloseBtn, "RedClose")

	-- ========================================================================
	-- SECTION 3 : BARRE SOUS-EN-TÊTE ALIGNÉE (RESET UTC + 2 ONGLETS GW2)
	-- ========================================================================
	local QuestsSubHeaderBar = Instance.new("Frame")
	QuestsSubHeaderBar.Name = "QuestsSubHeaderBar"
	QuestsSubHeaderBar.Position = UDim2.fromOffset(20, 50)
	QuestsSubHeaderBar.Size = UDim2.new(1, -40, 0, 36)
	QuestsSubHeaderBar.BackgroundTransparency = 1
	QuestsSubHeaderBar.ZIndex = 21
	QuestsSubHeaderBar.Parent = QuestsPanel

	-- Encart sombre du compte à rebours UTC aligné à gauche sur le même axe Y que les onglets
	local QuestsResetBar = Instance.new("Frame")
	QuestsResetBar.Name = "QuestsResetBar"
	QuestsResetBar.Position = UDim2.fromOffset(0, 0)
	QuestsResetBar.Size = UDim2.new(0.32, -6, 1, 0)
	QuestsResetBar.BackgroundColor3 = GW2.SlateDeep
	QuestsResetBar.BorderSizePixel = 0
	QuestsResetBar.ZIndex = 22
	QuestsResetBar.Parent = QuestsSubHeaderBar
	UISkinHelper.ApplyInsetSkin(QuestsResetBar)

	local QuestsResetLabel = Instance.new("TextLabel")
	QuestsResetLabel.Name = "QuestsResetLabel"
	QuestsResetLabel.BackgroundTransparency = 1
	QuestsResetLabel.Position = UDim2.fromOffset(8, 2)
	QuestsResetLabel.Size = UDim2.new(1, -16, 1, -4)
	QuestsResetLabel.Font = Enum.Font.GothamBold
	QuestsResetLabel.TextScaled = true
	QuestsResetLabel.TextXAlignment = Enum.TextXAlignment.Center
	QuestsResetLabel.TextColor3 = GW2.GoldText
	QuestsResetLabel.Text = "Reset UTC : --h --m"
	QuestsResetLabel.ZIndex = 23
	QuestsResetLabel.Parent = QuestsResetBar

	local ResetTextConstraint = Instance.new("UITextSizeConstraint")
	ResetTextConstraint.MinTextSize = 9
	ResetTextConstraint.MaxTextSize = 12
	ResetTextConstraint.Parent = QuestsResetLabel

	local TabDailyQuestsBtn = Instance.new("TextButton")
	TabDailyQuestsBtn.Name = "TabDailyQuestsBtn"
	TabDailyQuestsBtn.Position = UDim2.new(0.32, 2, 0, 0)
	TabDailyQuestsBtn.Size = UDim2.new(0.34, -5, 1, 0)
	TabDailyQuestsBtn.BackgroundColor3 = GW2.SlateCard
	TabDailyQuestsBtn.AutoButtonColor = false
	TabDailyQuestsBtn.ZIndex = 22
	TabDailyQuestsBtn.Parent = QuestsSubHeaderBar
	local dailyTabLabel, dailyTabStroke = attachButtonLabel(TabDailyQuestsBtn, "Journalières (UTC)", 10, 13, 23)

	local TabAchievementsBtn = Instance.new("TextButton")
	TabAchievementsBtn.Name = "TabAchievementsBtn"
	TabAchievementsBtn.Position = UDim2.new(0.66, 3, 0, 0)
	TabAchievementsBtn.Size = UDim2.new(0.34, -3, 1, 0)
	TabAchievementsBtn.BackgroundColor3 = GW2.SlateCard
	TabAchievementsBtn.AutoButtonColor = false
	TabAchievementsBtn.ZIndex = 22
	TabAchievementsBtn.Parent = QuestsSubHeaderBar
	local achTabLabel, achTabStroke = attachButtonLabel(TabAchievementsBtn, "Succès de Ferme", 10, 13, 23)

	-- ========================================================================
	-- SECTION 4 : CUVE ENCASTRÉE `ApplyInsetSkin` & ZONE DÉFILANTE (`Y = 94`)
	-- ========================================================================
	local QuestsScrollTray = Instance.new("Frame")
	QuestsScrollTray.Name = "QuestsScrollTray"
	QuestsScrollTray.Position = UDim2.fromOffset(20, 94)
	QuestsScrollTray.Size = UDim2.new(1, -40, 1, -110)
	QuestsScrollTray.BackgroundColor3 = GW2.SlateDeep
	QuestsScrollTray.ZIndex = 21
	QuestsScrollTray.Parent = QuestsPanel
	UISkinHelper.ApplyInsetSkin(QuestsScrollTray)

	-- Adapte la fenêtre, le ruban titre et les marges sur mobile compact (`800×360` / `vpY < 450`)
	local function updateQuestsResponsiveLayout()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local guiH = ScreenGui.AbsoluteSize.Y
		local isCompactViewport = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)

		if isCompactViewport then
			QuestsPanel.Position = UDim2.fromScale(0.5, 0.5)
			QuestsPanel.Size = UDim2.fromScale(0.95, 0.94)
			QuestsSizeConstraint.MinSize = Vector2.new(300, 248)
			QuestsHeader.AnchorPoint = Vector2.new(0.5, 0)
			QuestsHeader.Position = UDim2.new(0.5, 0, 0, 2)
			QuestsHeader.Size = UDim2.new(0.46, 0, 0, 28)
			HeaderSizeConstraint.MinSize = Vector2.new(150, 26)
			TitleConstraint.MinTextSize = 11
			TitleConstraint.MaxTextSize = 15
			QuestsCloseBtn.Size = UDim2.fromOffset(26, 26)
			QuestsCloseBtn.Position = UDim2.new(1, -12, 0, 6)
			QuestsSubHeaderBar.Position = UDim2.fromOffset(12, 32)
			QuestsSubHeaderBar.Size = UDim2.new(1, -24, 0, 28)
			QuestsScrollTray.Position = UDim2.fromOffset(12, 64)
			QuestsScrollTray.Size = UDim2.new(1, -24, 1, -72)
		else
			QuestsPanel.Position = UDim2.fromScale(0.5, 0.5)
			QuestsPanel.Size = UDim2.fromScale(0.84, 0.80)
			QuestsSizeConstraint.MinSize = Vector2.new(320, 300)
			QuestsHeader.AnchorPoint = Vector2.new(0.5, 0)
			QuestsHeader.Position = UDim2.new(0.5, 0, 0, -6)
			QuestsHeader.Size = UDim2.new(0.50, 0, 0, 48)
			HeaderSizeConstraint.MinSize = Vector2.new(200, 44)
			TitleConstraint.MinTextSize = 14
			TitleConstraint.MaxTextSize = 22
			QuestsCloseBtn.Size = UDim2.fromOffset(38, 38)
			QuestsCloseBtn.Position = UDim2.new(1, -14, 0, 12)
			QuestsSubHeaderBar.Position = UDim2.fromOffset(20, 50)
			QuestsSubHeaderBar.Size = UDim2.new(1, -40, 0, 36)
			QuestsScrollTray.Position = UDim2.fromOffset(20, 94)
			QuestsScrollTray.Size = UDim2.new(1, -40, 1, -110)
		end
	end
	updateQuestsResponsiveLayout()
	panelTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateQuestsResponsiveLayout)
	local camInit = Workspace.CurrentCamera
	if camInit then
		panelTrove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateQuestsResponsiveLayout)
	end

	-- ScrollingFrame enfant de la cuve (jamais de UIPadding/UIListLayout direct sur cible UISkinHelper)
	local QuestsScroll = Instance.new("ScrollingFrame")
	QuestsScroll.Name = "QuestsScroll"
	QuestsScroll.Position = UDim2.fromOffset(4, 4)
	QuestsScroll.Size = UDim2.new(1, -8, 1, -8)
	QuestsScroll.BackgroundTransparency = 1
	QuestsScroll.BorderSizePixel = 0
	QuestsScroll.ScrollBarThickness = 6
	QuestsScroll.ScrollBarImageColor3 = GW2.SteelMid
	QuestsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	QuestsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	QuestsScroll.ZIndex = 22
	QuestsScroll.Parent = QuestsScrollTray
	UIHelpers.addPadding(QuestsScroll, 8, 8, 10, 8)

	local QuestsLayout = Instance.new("UIListLayout")
	QuestsLayout.Name = "QuestsLayout"
	QuestsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	QuestsLayout.Padding = UDim.new(0, 8)
	QuestsLayout.Parent = QuestsScroll

	-- ========================================================================
	-- SECTION 5 : FONCTIONS DE MISE À JOUR (Pastille, Timer, Onglets, Cartes)
	-- ========================================================================

	-- Met à jour la pastille rouge sur le bouton Quêtes/Menu du HUD.
	-- Si readyCount > 0, la pastille s'allume avec le nombre de primes prêtes.
	local function updateBadge(readyCount: number?)
		local badge = ctx.QuestsBadge
		if not badge then
			return
		end
		local count = math.max(0, math.floor(tonumber(readyCount) or 0))
		badge.Visible = count > 0
		local countLbl = badge:FindFirstChild("Count")
		if countLbl and countLbl:IsA("TextLabel") then
			countLbl.Text = if count > 9 then "9+" else tostring(count)
		end
	end

	-- Formate et rafraîchit le texte du compte à rebours avant le reset UTC.
	local function updateResetLabelText()
		local st = ctx.GetState()
		local qState = if typeof(st) == "table" then st.quests else nil
		local remaining = 0
		if resetDeadlineClock then
			remaining = math.max(0, math.ceil(resetDeadlineClock - os.clock()))
		elseif typeof(qState) == "table" and typeof(qState.secondsUntilReset) == "number" then
			remaining = math.max(0, math.floor(qState.secondsUntilReset))
		end

		if remaining <= 0 then
			QuestsResetLabel.Text = "Reset UTC : Actif"
			return
		end
		local hours = math.floor(remaining / 3600)
		local mins = math.floor((remaining % 3600) / 60)
		QuestsResetLabel.Text = string.format("Reset UTC : %02dh %02dm", hours, mins)
	end

	-- Applique le skin GW2 des 2 onglets (`"Gold"` + `TextOnGold` actif, `"Slate"` + `TextPrimary` inactif)
	local function updateTabsVisuals()
		local isDaily = (activeTab == "daily")

		if isDaily then
			dailyTabLabel.TextColor3 = GW2.TextOnGold
			dailyTabLabel.Font = Enum.Font.GothamBlack
			dailyTabStroke.Enabled = false
			UISkinHelper.ApplyButtonSkin(TabDailyQuestsBtn, "Gold")

			achTabLabel.TextColor3 = GW2.TextPrimary
			achTabLabel.Font = Enum.Font.GothamBold
			achTabStroke.Color = GW2.InkOutline
			achTabStroke.Enabled = true
			UISkinHelper.ApplyButtonSkin(TabAchievementsBtn, "Slate")
		else
			dailyTabLabel.TextColor3 = GW2.TextPrimary
			dailyTabLabel.Font = Enum.Font.GothamBold
			dailyTabStroke.Color = GW2.InkOutline
			dailyTabStroke.Enabled = true
			UISkinHelper.ApplyButtonSkin(TabDailyQuestsBtn, "Slate")

			achTabLabel.TextColor3 = GW2.TextOnGold
			achTabLabel.Font = Enum.Font.GothamBlack
			achTabStroke.Enabled = false
			UISkinHelper.ApplyButtonSkin(TabAchievementsBtn, "Gold")
		end
	end

	type QuestCardHandle = {
		key: string,
		category: "daily" | "achievement",
		questId: string,
		card: Frame,
		titleLbl: TextLabel,
		descLbl: TextLabel,
		rewardPill: Frame,
		rewardPillStroke: UIStroke,
		cashIcon: GuiObject,
		rewardLbl: TextLabel,
		partsIcon: GuiObject,
		partsLbl: TextLabel,
		progressBg: Frame,
		progressBgStroke: UIStroke,
		progressFill: Frame,
		progressText: TextLabel,
		claimBtn: TextButton,
		claimLbl: TextLabel,
		claimStroke: UIStroke,
		progress: number,
		target: number,
		claimed: boolean,
		isReadyToClaim: boolean,
		lastSkinReady: boolean?,
		lastBtnMode: string?,
	}

	local cardHandles: { [string]: QuestCardHandle } = {}

	local emptyQuestsLabel = Instance.new("TextLabel")
	emptyQuestsLabel.Name = "EmptyQuestsLabel"
	emptyQuestsLabel.BackgroundTransparency = 1
	emptyQuestsLabel.Size = UDim2.new(1, 0, 0, 48)
	emptyQuestsLabel.Font = Enum.Font.GothamBold
	emptyQuestsLabel.TextSize = 13
	emptyQuestsLabel.TextColor3 = GW2.TextMuted
	emptyQuestsLabel.Text = "Synchronisation des quêtes avec le serveur..."
	emptyQuestsLabel.Visible = false
	emptyQuestsLabel.ZIndex = 23
	emptyQuestsLabel.Parent = QuestsScroll

	-- Crée une carte persistante de quête/succès (réutilisée en place sans Destroy/Instance.new à chaque mise à jour)
	local function createQuestCardHandle(qId: string, category: "daily" | "achievement"): QuestCardHandle
		local key = category .. ":" .. qId

		local card = Instance.new("Frame")
		card.Name = "QuestCard_" .. qId
		card.Size = UDim2.new(1, -4, 0, 104)
		card.BackgroundColor3 = GW2.SlateCard
		card.ZIndex = 23
		card.Parent = QuestsScroll

		-- Conteneur interne dédié aux marges (pour laisser `__UISkinBg` couvrir 100 % du cadre)
		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.Size = UDim2.fromScale(1, 1)
		content.ZIndex = 24
		content.Parent = card
		UIHelpers.addPadding(content, 10, 14, 12, 14)

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Title"
		titleLbl.BackgroundTransparency = 1
		-- Largeur plafonnée à <= 0.40 (0.39) pour ne jamais chevaucher le bloc récompense
		titleLbl.Size = UDim2.new(0.39, -4, 0, 22)
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 14
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = GW2.TextPrimary
		titleLbl.ZIndex = 25
		titleLbl.Parent = content

		-- Pilule sombre `SlateDeep` garantissant le contraste doré `GW2.GoldText` + icône sur tout état de carte
		local rewardPill = Instance.new("Frame")
		rewardPill.Name = "RewardGroup"
		rewardPill.AnchorPoint = Vector2.new(1, 0)
		rewardPill.Position = UDim2.new(0.67, -8, 0, -1)
		rewardPill.Size = UDim2.fromOffset(0, 24)
		rewardPill.AutomaticSize = Enum.AutomaticSize.X
		rewardPill.BackgroundColor3 = GW2.SlateDeep
		rewardPill.BorderSizePixel = 0
		rewardPill.ZIndex = 25
		rewardPill.Parent = content
		UIHelpers.addCorner(rewardPill, 999)
		local rewardPillStroke = UIHelpers.addStroke(rewardPill, GW2.SteelDark, 1.2, 0.15)
		UIHelpers.addPadding(rewardPill, 0, 8, 0, 8)

		local rewardLayout = Instance.new("UIListLayout")
		rewardLayout.FillDirection = Enum.FillDirection.Horizontal
		rewardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		rewardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rewardLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rewardLayout.Padding = UDim.new(0, 4)
		rewardLayout.Parent = rewardPill

		local cashIcon = UISkinHelper.CreateIcon("Hud", "BrainCash", {
			name = "BrainCashIcon",
			size = UDim2.fromOffset(16, 16),
			layoutOrder = 1,
			zIndex = 26,
			parent = rewardPill,
		})

		local rewardLbl = Instance.new("TextLabel")
		rewardLbl.Name = "Reward"
		rewardLbl.LayoutOrder = 2
		rewardLbl.BackgroundTransparency = 1
		rewardLbl.AutomaticSize = Enum.AutomaticSize.X
		rewardLbl.Size = UDim2.fromOffset(0, 20)
		rewardLbl.Font = Enum.Font.GothamBlack
		rewardLbl.TextSize = 12
		rewardLbl.TextXAlignment = Enum.TextXAlignment.Right
		rewardLbl.TextColor3 = GW2.GoldText
		rewardLbl.Text = "+0 $"
		rewardLbl.ZIndex = 26
		rewardLbl.Parent = rewardPill

		local partsIcon = UISkinHelper.CreateIcon("Hud", "OrganParts", {
			name = "OrganPartsIcon",
			size = UDim2.fromOffset(16, 16),
			layoutOrder = 3,
			zIndex = 26,
			parent = rewardPill,
		})

		local partsLbl = Instance.new("TextLabel")
		partsLbl.Name = "OrganPartsReward"
		partsLbl.LayoutOrder = 4
		partsLbl.BackgroundTransparency = 1
		partsLbl.AutomaticSize = Enum.AutomaticSize.X
		partsLbl.Size = UDim2.fromOffset(0, 20)
		partsLbl.Font = Enum.Font.GothamBlack
		partsLbl.TextSize = 12
		partsLbl.TextXAlignment = Enum.TextXAlignment.Right
		partsLbl.TextColor3 = GW2.CyanText
		partsLbl.Text = "+0"
		partsLbl.ZIndex = 26
		partsLbl.Parent = rewardPill

		local descLbl = Instance.new("TextLabel")
		descLbl.Name = "Description"
		descLbl.BackgroundTransparency = 1
		descLbl.Position = UDim2.fromOffset(0, 25)
		descLbl.Size = UDim2.new(0.67, -8, 0, 18)
		descLbl.Font = Enum.Font.GothamMedium
		descLbl.TextSize = 11
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.TextTruncate = Enum.TextTruncate.AtEnd
		descLbl.TextColor3 = GW2.TextSecondary
		descLbl.ZIndex = 25
		descLbl.Parent = content

		-- Piste de progression sombre `SlateDeep` + barre de remplissage verte `GW2.GreenBg`
		local progressBg = Instance.new("Frame")
		progressBg.Name = "ProgressBarBg"
		progressBg.Position = UDim2.fromOffset(0, 50)
		progressBg.Size = UDim2.new(0.67, -8, 0, 24)
		progressBg.BackgroundColor3 = GW2.SlateDeep
		progressBg.BorderSizePixel = 0
		progressBg.ClipsDescendants = true
		progressBg.ZIndex = 25
		progressBg.Parent = content
		UIHelpers.addCorner(progressBg, 8)
		local progressBgStroke = UIHelpers.addStroke(progressBg, GW2.SteelDark, 1.2, 0.15)

		local progressFill = Instance.new("Frame")
		progressFill.Name = "ProgressBarFill"
		progressFill.Size = UDim2.fromScale(0, 1)
		progressFill.BackgroundColor3 = GW2.GreenBg
		progressFill.BorderSizePixel = 0
		progressFill.ZIndex = 26
		progressFill.Parent = progressBg
		UIHelpers.addCorner(progressFill, 8)

		local progressText = Instance.new("TextLabel")
		progressText.Name = "ProgressText"
		progressText.BackgroundTransparency = 1
		progressText.Size = UDim2.fromScale(1, 1)
		progressText.Font = Enum.Font.GothamBlack
		progressText.TextSize = 11
		progressText.TextColor3 = GW2.TextPrimary
		progressText.Text = "0 / 1"
		progressText.ZIndex = 27
		progressText.Parent = progressBg
		addTextStroke(progressText, GW2.InkOutline, 1.6, 0.12)

		-- Bouton statut/action aligné à droite (`"Green"` si prête, `"Slate"` / `"Muted"` sinon)
		local claimBtn = Instance.new("TextButton")
		claimBtn.Name = "ClaimQuestBtn"
		claimBtn.AnchorPoint = Vector2.new(1, 0.5)
		claimBtn.Position = UDim2.fromScale(1, 0.5)
		claimBtn.Size = UDim2.new(0.30, 0, 0, 46)
		claimBtn.AutoButtonColor = false
		claimBtn.ZIndex = 25
		claimBtn.Parent = content
		local claimLbl, claimStroke = attachButtonLabel(claimBtn, "", 10, 14, 26)

		local handle: QuestCardHandle = {
			key = key,
			category = category,
			questId = qId,
			card = card,
			titleLbl = titleLbl,
			descLbl = descLbl,
			rewardPill = rewardPill,
			rewardPillStroke = rewardPillStroke,
			cashIcon = cashIcon,
			rewardLbl = rewardLbl,
			partsIcon = partsIcon,
			partsLbl = partsLbl,
			progressBg = progressBg,
			progressBgStroke = progressBgStroke,
			progressFill = progressFill,
			progressText = progressText,
			claimBtn = claimBtn,
			claimLbl = claimLbl,
			claimStroke = claimStroke,
			progress = 0,
			target = 1,
			claimed = false,
			isReadyToClaim = false,
			lastSkinReady = nil,
			lastBtnMode = nil,
		}

		panelTrove:Connect(claimBtn.MouseButton1Click, function()
			if handle.claimed then
				return
			end
			AudioManager.PlayUI("Click")
			if handle.isReadyToClaim then
				if ClaimQuestRewardRemote then
					ClaimQuestRewardRemote:FireServer(handle.category, handle.questId)
				end
			else
				ctx.ShowToast(
					string.format("⏳ Objectif en cours (%d / %d).", handle.progress, handle.target),
					COLORS.AccentBlue,
					1.8
				)
			end
		end)

		cardHandles[key] = handle
		return handle
	end

	-- Met à jour en place une carte de quête ou de succès sans destruction inutile
	local function patchQuestCard(
		entry: { [string]: any },
		orderIndex: number,
		category: "daily" | "achievement"
	): string
		local qId = tostring(entry.id or "")
		local key = category .. ":" .. qId
		local handle = cardHandles[key] or createQuestCardHandle(qId, category)

		local titleText = sanitizeText(tostring(entry.title or "Objectif"))
		local descText = sanitizeText(tostring(entry.description or ""))
		local iconText = sanitizeText(tostring(entry.icon or "🎯"))
		local target = math.max(1, tonumber(entry.target) or 1)
		local progress = math.clamp(math.floor(tonumber(entry.progress) or 0), 0, target)
		local reward = math.max(0, math.floor(tonumber(entry.reward) or 0))
		local organPartsReward =
			math.max(0, math.floor(tonumber(entry.organPartsReward or entry.rewardOrganParts or entry.organParts) or 0))
		local claimed = (entry.claimed == true)
		local canClaim = (entry.canClaim == true)
		local isReadyToClaim = canClaim and not claimed
		local ratio = math.clamp(progress / target, 0, 1)

		handle.progress = progress
		handle.target = target
		handle.claimed = claimed
		handle.isReadyToClaim = isReadyToClaim

		handle.card.LayoutOrder = orderIndex
		handle.card.Visible = true

		if handle.lastSkinReady ~= isReadyToClaim then
			handle.lastSkinReady = isReadyToClaim
			handle.card.BackgroundColor3 = if isReadyToClaim then GW2.GoldBg else GW2.SlateCard
			-- Fond ardoise sombre `Slot_GW2_Slate` en cours, `Slot_GW2_Gold` lorsqu'une prime est prête
			UISkinHelper.ApplySlotSkin(
				handle.card,
				isReadyToClaim,
				if isReadyToClaim then nil else { imageColor3 = SLOT_SLATE_TINT }
			)
			handle.titleLbl.TextColor3 = if isReadyToClaim then GW2.TextOnGold else GW2.TextPrimary
			handle.descLbl.TextColor3 = if isReadyToClaim then GOLD_CARD_BODY_INK else GW2.TextSecondary
			local strokeColor = if isReadyToClaim then GW2.GoldStroke else GW2.SteelDark
			handle.rewardPillStroke.Color = strokeColor
			handle.progressBgStroke.Color = strokeColor
		end

		local fullTitle = if iconText ~= "" then string.format("%s %s", iconText, titleText) else titleText
		if handle.titleLbl.Text ~= fullTitle then
			handle.titleLbl.Text = fullTitle
		end
		if handle.descLbl.Text ~= descText then
			handle.descLbl.Text = descText
		end

		local showCash = (reward > 0 or organPartsReward <= 0)
		handle.cashIcon.Visible = showCash
		handle.rewardLbl.Visible = showCash
		if showCash then
			local cashText = string.format("+%s", UIHelpers.formatCash(reward))
			if handle.rewardLbl.Text ~= cashText then
				handle.rewardLbl.Text = cashText
			end
		end

		local showParts = organPartsReward > 0
		handle.partsIcon.Visible = showParts
		handle.partsLbl.Visible = showParts
		if showParts then
			local partsText = string.format("+%d", organPartsReward)
			if handle.partsLbl.Text ~= partsText then
				handle.partsLbl.Text = partsText
			end
		end

		handle.progressFill.Size = UDim2.fromScale(ratio, 1)
		local progText = string.format("%d / %d", progress, target)
		if handle.progressText.Text ~= progText then
			handle.progressText.Text = progText
		end

		local nextBtnMode = if claimed then "claimed" elseif isReadyToClaim then "ready" else "progress"
		if handle.lastBtnMode ~= nextBtnMode then
			handle.lastBtnMode = nextBtnMode
			if nextBtnMode == "claimed" then
				handle.claimLbl.Text = "✅ Réclamé"
				handle.claimLbl.TextColor3 = GW2.GreenText
				handle.claimLbl.Font = Enum.Font.GothamBlack
				handle.claimStroke.Enabled = false
				handle.claimBtn.Active = false
				UISkinHelper.ApplyButtonSkin(handle.claimBtn, "Muted", {
					enableHoverFeedback = false,
				})
			elseif nextBtnMode == "ready" then
				handle.claimLbl.Text = "Réclamer"
				handle.claimLbl.TextColor3 = GW2.TextPrimary
				handle.claimLbl.Font = Enum.Font.GothamBlack
				handle.claimStroke.Color = COLOR_GREEN_STROKE
				handle.claimStroke.Enabled = true
				handle.claimBtn.Active = true
				UISkinHelper.ApplyButtonSkin(handle.claimBtn, "Green")
			else
				handle.claimLbl.Text = "En cours"
				handle.claimLbl.TextColor3 = GW2.TextSecondary
				handle.claimLbl.Font = Enum.Font.GothamBold
				handle.claimStroke.Enabled = false
				handle.claimBtn.Active = true
				UISkinHelper.ApplyButtonSkin(handle.claimBtn, "Slate")
			end
		end

		return key
	end

	-- Rafraîchit la liste en place selon l'onglet choisi ("daily" ou "achievement")
	-- et synchronise la pastille de notification sur le HUD sans reconstruire si fermé.
	local function refreshQuestsPanel()
		local st = ctx.GetState() or {}
		local questsState = if typeof(st) == "table" then st.quests else nil

		if typeof(questsState) == "table" then
			-- Ne réinitialise l'horloge UTC que si un nouveau payload serveur `quests` est arrivé
			if questsState ~= lastQuestsRef then
				lastQuestsRef = questsState
				if typeof(questsState.secondsUntilReset) == "number" then
					resetDeadlineClock = os.clock() + math.max(0, questsState.secondsUntilReset)
				end
			end
			updateBadge(questsState.readyCount)
		else
			lastQuestsRef = nil
			updateBadge(0)
		end

		if not QuestsPanel.Visible then
			panelDirty = true
			return
		end

		panelDirty = false
		updateTabsVisuals()
		updateResetLabelText()

		local items = if typeof(questsState) == "table"
			then (if activeTab == "daily" then questsState.daily else questsState.achievements)
			else nil

		if typeof(items) ~= "table" or #items == 0 then
			emptyQuestsLabel.Visible = true
			for _, handle in pairs(cardHandles) do
				handle.card.Visible = false
			end
			return
		end

		emptyQuestsLabel.Visible = false
		local visibleKeys: { [string]: boolean } = {}

		for index, entry in ipairs(items) do
			if typeof(entry) == "table" then
				local key = patchQuestCard(entry, index, activeTab)
				visibleKeys[key] = true
			end
		end

		-- Masque les cartes de l'autre onglet et supprime uniquement d'anciennes cartes du même onglet retirées au reset
		for key, handle in pairs(cardHandles) do
			if not visibleKeys[key] then
				if handle.category == activeTab then
					handle.card:Destroy()
					cardHandles[key] = nil
				else
					handle.card.Visible = false
				end
			end
		end
	end

	-- Connexions des boutons d'onglets et de fermeture (nettoyées par Trove)
	panelTrove:Connect(QuestsCloseBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		ctx.CloseAllPanels()
	end)

	panelTrove:Connect(TabDailyQuestsBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		if activeTab == "daily" and not panelDirty then
			return
		end
		activeTab = "daily"
		refreshQuestsPanel()
	end)

	panelTrove:Connect(TabAchievementsBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		if activeTab == "achievement" and not panelDirty then
			return
		end
		activeTab = "achievement"
		refreshQuestsPanel()
	end)

	-- Style initial des onglets dès la création
	updateTabsVisuals()

	-- Petite boucle légère rafraîchissant le timer UTC quand le panneau est affiché
	panelTrove:Add(task.spawn(function()
		while isAlive and QuestsPanel.Parent do
			task.wait(10)
			if isAlive and QuestsPanel.Visible then
				updateResetLabelText()
			end
		end
	end))

	return {
		Panel = QuestsPanel,
		Refresh = refreshQuestsPanel,
		UpdateBadge = updateBadge,
	}
end

return QuestsUI
