--!strict
--[[
	============================================================================
	RetentionUI.luau — Panneau Bonus & Prestige « PvZ GW Moderne 2026 »
	============================================================================
	Rôle de ce module client (Mobile-first & Habillage Débranchable) :
	1. Afficher le panneau "BONUS & PRESTIGE" sur la charte sombre acier-menthe /
	   ardoise mat GW2 :
	   - Cadre principal `Panel_GW2_Steel` (`ApplyPanelSkin`, `sliceScale = 0.50`),
	     borné dans l'écran (`0.84 × 0.80`, `Max 900×600`, `Min 320×300`) avec une
	     touche discrète de feuilles PvZ (`AttachCornerLeaves`) en haut-gauche.
	   - Ruban titre `Header_GW2_Slate` centré en haut (`Y = -6`) : `"BONUS & PRESTIGE"`.
	   - Bouton fermer `38×38` encastré à l'intérieur du coin haut-droit
	     (`UDim2.new(1, -14, 0, 12)`), `ApplyButtonSkin("RedClose")`, texte `"X"`.
	   - Barre sous-en-tête unique (`40 px`, `Y = 46`, marges `X = 20`) alignant :
	     * À gauche : plaques sombres `ApplyInsetSkin` (`BrainCash`, `OrganParts`,
	       `Rebirth` — `TextTruncate.None`).
	     * À droite sur le même axe Y : 3 onglets `Connexion 7j` / `Hors-Ligne` /
	       `Prestige` (`"Gold"` actif avec `TextOnGold` stroke OFF, `"Slate"` inactif).
	2. Zone contenu dans une cuve sombre `ApplyInsetSkin` (`Y = 94` à `Height - 16`) :
	   - « Connexion 7j » : grille 4×2 (2 col sur mobile `< 680 px`) de tuiles
	     `ApplySlotSkin(tile, isReady)` (`Slot_GW2_Gold` texte `TextOnGold` pour
	     le jour prêt, `Slot_GW2_Slate` texte `TextPrimary` pour les autres,
	     grisé/coché vert pour les jours déjà pris) + pied intégré à l'intérieur
	     avec gros bouton vert `ApplyButtonSkin("Green")` `"Réclamer Jour X"`.
	   - « Hors-Ligne » : cartes sombres `ApplySlotSkin(..., false)`, jauge sombre
	     plafond 8h, gains PNG haute lisibilité et bouton vert `"Récupérer la récolte"`.
	   - « Prestige » : cartes sombres `ApplySlotSkin(..., false)`, prérequis verts/rouges,
	     bouton `"Gold"` `"Lancer Rebirth"` (passant en `"Danger"` sur double
	     confirmation 4 s, réinitialisé à la fermeture/changement d'onglet).
	3. Cycle de vie nettoyé par `Trove`, strictement sans layout/padding direct
	   sur les conteneurs habillés par `UISkinHelper` (`Content` interne).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local UIThemeAssets: any = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultSkinHelper: any = (require :: any)(script.Parent:WaitForChild("UISkinHelper"))
local AudioManager: any = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type RetentionTab = "Login" | "Offline" | "Rebirth"

export type RetentionUIContext = {
	ScreenGui: ScreenGui,
	RetentionBadge: GuiObject?,
	GameConfig: any,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? }?,
	GetState: () -> any,
	CloseAllPanels: () -> (),
	ShowToast: (message: string, accentColor: Color3?, duration: number?) -> (),
}

export type RetentionController = {
	Panel: Frame,
	SetOpen: (open: boolean) -> (),
	Toggle: () -> (),
	Refresh: () -> (),
	SwitchTab: (tabName: string) -> (),
	UpdateCash: (cash: number?, organParts: number?, rebirthCount: number?) -> (),
}

type GW2ButtonVariant = "Green" | "Slate" | "Gold" | "Danger" | "Muted"

type GW2ButtonHandle = {
	button: TextButton,
	label: TextLabel,
	stroke: UIStroke,
	setStyle: (variant: GW2ButtonVariant, text: string, textColorOverride: Color3?) -> (),
}

local RetentionUI = {}

-- Palette de secours « GW2 Moderne 2026 » si `UIThemeAssets.GW2_COLORS` n'est pas injectée
local DEFAULT_GW2_COLORS: { [string]: Color3 } = {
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

-- Couleurs de secours pour le losange rareté
local RARITY_DIAMOND_COLORS: { [string]: Color3 } = {
	Commun = Color3.fromRGB(154, 168, 194),
	Rare = Color3.fromRGB(64, 156, 255),
	Epique = Color3.fromRGB(178, 86, 255),
	Legendaire = Color3.fromRGB(255, 194, 42),
	Mythique = Color3.fromRGB(58, 238, 255),
	Brainrot = Color3.fromRGB(255, 58, 214),
}

-- Formate une durée en secondes de manière lisible ("3h 12m", "45m 10s", etc.)
local function formatDuration(totalSeconds: number): string
	local secs = math.max(0, math.floor(totalSeconds))
	local hours = math.floor(secs / 3600)
	local mins = math.floor((secs % 3600) / 60)
	local remSecs = secs % 60
	if hours > 0 then
		return string.format("%dh %02dm", hours, mins)
	elseif mins > 0 then
		return string.format("%dm %02ds", mins, remSecs)
	end
	return string.format("%ds", remSecs)
end

-- Formate un multiplicateur numérique proprement (ex. "x1.25")
local function formatMultiplier(mult: number): string
	return string.format("x%.2f", mult)
end

-- Ajoute un contour net sur un texte blanc posé sur ruban ou bouton coloré
local function addTextOutline(label: TextLabel, color: Color3, thickness: number?, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1.6
	stroke.Transparency = if transparency ~= nil then transparency else 0.18
	stroke.Parent = label
	return stroke
end

-- Crée un losange de rareté avec garde douce
local function createRarityDiamondSafe(
	skinHelper: any,
	rarity: string,
	opts: {
		name: string?,
		size: UDim2?,
		position: UDim2?,
		anchorPoint: Vector2?,
		layoutOrder: number?,
		zIndex: number?,
		parent: Instance?,
	}
): Frame
	if type(skinHelper.CreateRarityDiamond) == "function" then
		local frame = skinHelper.CreateRarityDiamond(rarity, opts)
		if opts.layoutOrder then
			frame.LayoutOrder = opts.layoutOrder
		end
		return frame
	end

	local container = Instance.new("Frame")
	container.Name = opts.name or ("RarityDiamond_" .. rarity)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Size = opts.size or UDim2.fromOffset(16, 16)
	container.Position = opts.position or UDim2.fromScale(0.5, 0.5)
	container.AnchorPoint = opts.anchorPoint or Vector2.new(0.5, 0.5)
	if opts.layoutOrder then
		container.LayoutOrder = opts.layoutOrder
	end
	container.ZIndex = opts.zIndex or 28

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = container

	local diamond = Instance.new("Frame")
	diamond.Name = "Diamond"
	diamond.AnchorPoint = Vector2.new(0.5, 0.5)
	diamond.Position = UDim2.fromScale(0.5, 0.5)
	diamond.Size = UDim2.fromScale(0.68, 0.68)
	diamond.Rotation = 45
	diamond.BackgroundColor3 = RARITY_DIAMOND_COLORS[rarity] or RARITY_DIAMOND_COLORS.Commun
	diamond.BorderSizePixel = 0
	diamond.ZIndex = container.ZIndex + 1
	diamond.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = diamond

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(244, 249, 255)
	stroke.Thickness = 1.4
	stroke.Parent = diamond

	if opts.parent then
		container.Parent = opts.parent
	end
	return container
end

-- Crée une plaque ressource sombre `ApplyInsetSkin` (`TextTruncate.None` garanti)
local function createGW2ResourcePlaque(
	skinHelper: any,
	UIHelpers: any,
	parent: Instance,
	name: string,
	order: number,
	iconCategory: string,
	iconKey: string,
	initialText: string,
	textColor: Color3,
	baseZIndex: number
): (TextLabel, UIPadding, Frame)
	local plaque = Instance.new("Frame")
	plaque.Name = name
	plaque.LayoutOrder = order
	plaque.AutomaticSize = Enum.AutomaticSize.X
	plaque.Size = UDim2.fromOffset(0, 34)
	plaque.BackgroundTransparency = 1
	plaque.BorderSizePixel = 0
	plaque.ZIndex = baseZIndex
	plaque.Parent = parent

	local minSize = Instance.new("UISizeConstraint")
	minSize.MinSize = Vector2.new(54, 34)
	minSize.Parent = plaque

	skinHelper.ApplyInsetSkin(plaque, {
		sliceScale = 0.40,
	})

	-- Conteneur interne paddé (protège `__UISkinBg` plein cadre)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AutomaticSize = Enum.AutomaticSize.X
	content.Size = UDim2.fromScale(0, 1)
	content.BackgroundTransparency = 1
	content.ZIndex = baseZIndex + 2
	content.Parent = plaque
	local pad = UIHelpers.addPadding(content, 0, 9, 0, 7)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 5)
	layout.Parent = content

	local icon = skinHelper.CreateIcon(iconCategory, iconKey, {
		name = "Icon",
		size = UDim2.fromOffset(18, 18),
		layoutOrder = 1,
		zIndex = baseZIndex + 3,
		parent = content,
	})

	local valueLbl = Instance.new("TextLabel")
	valueLbl.Name = "Value"
	valueLbl.LayoutOrder = 2
	valueLbl.BackgroundTransparency = 1
	valueLbl.AutomaticSize = Enum.AutomaticSize.X
	valueLbl.Size = UDim2.fromScale(0, 1)
	valueLbl.Font = Enum.Font.GothamBlack
	valueLbl.TextSize = 13
	valueLbl.TextTruncate = Enum.TextTruncate.None
	valueLbl.TextColor3 = textColor
	valueLbl.Text = initialText
	valueLbl.ZIndex = baseZIndex + 3
	valueLbl.Parent = content

	return valueLbl, pad, icon
end

-- Crée un bouton GW2 avec `Content` interne (contraste garanti par rôle : Gold / Green / Slate / Danger / Muted)
local function createGW2Button(
	skinHelper: any,
	GW2: { [string]: Color3 },
	opts: {
		name: string,
		parent: Instance,
		size: UDim2,
		position: UDim2?,
		anchorPoint: Vector2?,
		layoutOrder: number?,
		zIndex: number,
		textSize: number?,
	}
): GW2ButtonHandle
	local btn = Instance.new("TextButton")
	btn.Name = opts.name
	btn.Size = opts.size
	if opts.position then
		btn.Position = opts.position
	end
	if opts.anchorPoint then
		btn.AnchorPoint = opts.anchorPoint
	end
	if opts.layoutOrder then
		btn.LayoutOrder = opts.layoutOrder
	end
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = opts.zIndex
	btn.Parent = opts.parent

	-- Conteneur interne dédié au label (jamais de layout/padding direct sur `btn` habillé)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.Active = false
	content.Selectable = false
	content.ZIndex = opts.zIndex + 2
	content.Parent = btn

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.new(1, -12, 0.86, 0)
	label.Font = Enum.Font.GothamBlack
	label.TextSize = opts.textSize or 14
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextColor3 = GW2.TextPrimary
	label.Text = ""
	label.Active = false
	label.Selectable = false
	label.ZIndex = opts.zIndex + 3
	label.Parent = content

	local stroke = addTextOutline(label, GW2.InkOutline, 1.6, 0.22)
	local lastVariant: GW2ButtonVariant? = nil
	local lastText: string? = nil
	local lastColor: Color3? = nil

	local function setStyle(variant: GW2ButtonVariant, text: string, textColorOverride: Color3?): ()
		if lastText ~= text then
			lastText = text
			label.Text = text
		end
		if lastVariant == variant and lastColor == textColorOverride then
			return
		end
		lastVariant = variant
		lastColor = textColorOverride

		if variant == "Gold" then
			skinHelper.ApplyButtonSkin(btn, "Gold", {
				sliceScale = 0.36,
			})
			label.TextColor3 = textColorOverride or GW2.TextOnGold
			stroke.Enabled = false
		elseif variant == "Muted" then
			skinHelper.ApplyButtonSkin(btn, "Muted", {
				sliceScale = 0.36,
				enableHoverFeedback = false,
			})
			label.TextColor3 = textColorOverride or GW2.TextMuted
			stroke.Enabled = false
		elseif variant == "Slate" then
			skinHelper.ApplyButtonSkin(btn, "Slate", {
				sliceScale = 0.36,
			})
			label.TextColor3 = textColorOverride or GW2.TextPrimary
			stroke.Enabled = false
		else
			-- Variantes d'action saturées ("Green" / "Danger") : texte blanc net avec contour sombre
			skinHelper.ApplyButtonSkin(btn, variant, {
				sliceScale = 0.36,
			})
			label.TextColor3 = textColorOverride or GW2.TextPrimary
			stroke.Enabled = true
		end
	end

	return {
		button = btn,
		label = label,
		stroke = stroke,
		setStyle = setStyle,
	}
end

-- Initialise le panneau Rétention dans ScreenGui et retourne son contrôleur
function RetentionUI.Init(ctx: RetentionUIContext): RetentionController
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper: any = ctx.UISkinHelper or DefaultSkinHelper
	local ThemeAssets: any = ctx.UIThemeAssets or UIThemeAssets
	local COLORS = UIHelpers.COLORS
	local GW2: { [string]: Color3 } = ThemeAssets.GW2_COLORS or DEFAULT_GW2_COLORS
	local addCorner = UIHelpers.addCorner
	local addStroke = UIHelpers.addStroke
	local addPadding = UIHelpers.addPadding
	local Remotes = ctx.Remotes or {}

	local ClaimDailyLoginRemote = Remotes.ClaimDailyLogin
	local TriggerRebirthRemote = Remotes.TriggerRebirth
	local ClaimOfflineHarvestRemote = Remotes.ClaimOfflineHarvest

	-- Gestionnaire Trove pour garantir zéro fuite mémoire
	local trove = Trove.new()

	-- État local de navigation, minuterie UTC, onglets sales (lazy refresh) et sécurité double-clic Rebirth
	local activeTab: RetentionTab = "Login"
	local dirtyTabs: { [RetentionTab]: boolean } = {
		Login = true,
		Offline = true,
		Rebirth = true,
	}
	local lastRetentionRef: any = nil
	local resetDeadlineClock: number? = nil
	local rebirthConfirmDeadline: number = 0
	local rebirthConfirmSeq = 0

	-- ========================================================================
	-- SECTION 1 : FENÊTRE PRINCIPALE CENTRÉE (`Panel_GW2_Steel`)
	-- ========================================================================
	local RetentionPanel = Instance.new("Frame")
	RetentionPanel.Name = "RetentionPanel"
	RetentionPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	RetentionPanel.Position = UDim2.fromScale(0.5, 0.52)
	RetentionPanel.Size = UDim2.fromScale(0.84, 0.80)
	RetentionPanel.BackgroundColor3 = GW2.SlatePanel
	RetentionPanel.BackgroundTransparency = 0
	RetentionPanel.BorderSizePixel = 0
	RetentionPanel.ClipsDescendants = false
	RetentionPanel.Visible = false
	RetentionPanel.ZIndex = 20
	RetentionPanel.Parent = ScreenGui

	trove:AttachToInstance(RetentionPanel)

	UISkinHelper.ApplyPanelSkin(RetentionPanel, {
		sliceScale = 0.50,
	})

	-- Touche organique discrète de feuilles PvZ en haut-gauche du cadre métallique
	if type(UISkinHelper.AttachCornerLeaves) == "function" then
		UISkinHelper.AttachCornerLeaves(RetentionPanel, {
			name = "RetentionCornerLeaves",
			position = UDim2.fromOffset(10, -4),
			size = UDim2.fromOffset(42, 42),
			rotation = -14,
			zIndex = 19,
		})
	end

	local RetentionSizeConstraint = Instance.new("UISizeConstraint")
	RetentionSizeConstraint.MaxSize = Vector2.new(900, 600)
	RetentionSizeConstraint.MinSize = Vector2.new(320, 300)
	RetentionSizeConstraint.Parent = RetentionPanel

	-- ========================================================================
	-- SECTION 2 : RUBAN TITRE ARDOISE (`Header_GW2_Slate`) CENTRÉ EN HAUT (Y = -6)
	-- ========================================================================
	local RetentionHeaderRibbon = Instance.new("Frame")
	RetentionHeaderRibbon.Name = "RetentionHeader"
	RetentionHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0.5)
	RetentionHeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
	RetentionHeaderRibbon.Size = UDim2.new(0.46, 0, 0, 48)
	RetentionHeaderRibbon.BackgroundTransparency = 1
	RetentionHeaderRibbon.BorderSizePixel = 0
	RetentionHeaderRibbon.ZIndex = 29
	RetentionHeaderRibbon.Parent = RetentionPanel

	local RibbonConstraint = Instance.new("UISizeConstraint")
	RibbonConstraint.MinSize = Vector2.new(210, 42)
	RibbonConstraint.MaxSize = Vector2.new(350, 50)
	RibbonConstraint.Parent = RetentionHeaderRibbon

	UISkinHelper.ApplyHeaderSkin(RetentionHeaderRibbon, {
		sliceScale = 0.45,
	})

	local RibbonContent = Instance.new("Frame")
	RibbonContent.Name = "Content"
	RibbonContent.Size = UDim2.fromScale(1, 1)
	RibbonContent.BackgroundTransparency = 1
	RibbonContent.ZIndex = 30
	RibbonContent.Parent = RetentionHeaderRibbon

	local RibbonLayout = Instance.new("UIListLayout")
	RibbonLayout.FillDirection = Enum.FillDirection.Horizontal
	RibbonLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RibbonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	RibbonLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	RibbonLayout.Padding = UDim.new(0, 7)
	RibbonLayout.Parent = RibbonContent

	UISkinHelper.CreateIcon("Hud", "Bonus", {
		name = "RetentionHeaderIcon",
		size = UDim2.fromOffset(24, 24),
		layoutOrder = 1,
		zIndex = 31,
		parent = RibbonContent,
	})

	local RetentionTitle = Instance.new("TextLabel")
	RetentionTitle.Name = "RetentionTitle"
	RetentionTitle.LayoutOrder = 2
	RetentionTitle.BackgroundTransparency = 1
	RetentionTitle.AutomaticSize = Enum.AutomaticSize.X
	RetentionTitle.Size = UDim2.fromScale(0, 0.85)
	RetentionTitle.Font = Enum.Font.GothamBlack
	RetentionTitle.TextSize = 19
	RetentionTitle.TextColor3 = GW2.TextPrimary
	RetentionTitle.Text = "BONUS & PRESTIGE"
	RetentionTitle.ZIndex = 31
	RetentionTitle.Parent = RibbonContent
	addTextOutline(RetentionTitle, GW2.InkOutline, 1.8, 0.15)

	-- ========================================================================
	-- BOUTON FERMER (`38×38`) ENCASTRÉ À L'INTÉRIEUR DU COIN HAUT-DROIT
	-- ========================================================================
	local RetentionCloseBtn = Instance.new("TextButton")
	RetentionCloseBtn.Name = "CloseButton"
	RetentionCloseBtn.AnchorPoint = Vector2.new(1, 0)
	RetentionCloseBtn.Position = UDim2.new(1, -14, 0, 12)
	RetentionCloseBtn.Size = UDim2.fromOffset(38, 38)
	RetentionCloseBtn.BackgroundColor3 = GW2.RedBg
	RetentionCloseBtn.BorderSizePixel = 0
	RetentionCloseBtn.Font = Enum.Font.GothamBlack
	RetentionCloseBtn.TextSize = 18
	RetentionCloseBtn.TextColor3 = GW2.TextPrimary
	RetentionCloseBtn.Text = "X"
	RetentionCloseBtn.ZIndex = 31
	RetentionCloseBtn.Parent = RetentionPanel
	UISkinHelper.ApplyButtonSkin(RetentionCloseBtn, "RedClose")

	-- ========================================================================
	-- BARRE SOUS-EN-TÊTE UNIQUE ALIGNÉE (`40 px`, `Y = 46`, marges `X = 20`)
	-- Gauche : plaques sombres Cash / Organes / Rebirth | Droite : 3 onglets
	-- ========================================================================
	local SubHeaderBar = Instance.new("Frame")
	SubHeaderBar.Name = "SubHeaderBar"
	SubHeaderBar.Position = UDim2.fromOffset(20, 46)
	SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
	SubHeaderBar.BackgroundTransparency = 1
	SubHeaderBar.ZIndex = 22
	SubHeaderBar.Parent = RetentionPanel

	local HeaderBalanceRow = Instance.new("Frame")
	HeaderBalanceRow.Name = "HeaderBalanceRow"
	HeaderBalanceRow.BackgroundTransparency = 1
	HeaderBalanceRow.AnchorPoint = Vector2.new(0, 0.5)
	HeaderBalanceRow.Position = UDim2.fromScale(0, 0.5)
	HeaderBalanceRow.AutomaticSize = Enum.AutomaticSize.X
	HeaderBalanceRow.Size = UDim2.fromOffset(0, 36)
	HeaderBalanceRow.ZIndex = 23
	HeaderBalanceRow.Parent = SubHeaderBar

	local HeaderBalanceLayout = Instance.new("UIListLayout")
	HeaderBalanceLayout.FillDirection = Enum.FillDirection.Horizontal
	HeaderBalanceLayout.SortOrder = Enum.SortOrder.LayoutOrder
	HeaderBalanceLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	HeaderBalanceLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	HeaderBalanceLayout.Padding = UDim.new(0, 6)
	HeaderBalanceLayout.Parent = HeaderBalanceRow

	local BalanceCashValue, cashPad, cashIcon = createGW2ResourcePlaque(
		UISkinHelper,
		UIHelpers,
		HeaderBalanceRow,
		"CashPlaque",
		1,
		"Hud",
		"BrainCash",
		"0 $",
		GW2.GoldText,
		23
	)

	local BalancePartsValue, partsPad, partsIcon = createGW2ResourcePlaque(
		UISkinHelper,
		UIHelpers,
		HeaderBalanceRow,
		"OrganPartsPlaque",
		2,
		"Hud",
		"OrganParts",
		"0",
		GW2.TextPrimary,
		23
	)

	local BalanceRebirthValue, rebirthPad, rebirthIcon = createGW2ResourcePlaque(
		UISkinHelper,
		UIHelpers,
		HeaderBalanceRow,
		"RebirthPlaque",
		3,
		"Hud",
		"Bonus",
		"R0",
		GW2.CyanText,
		23
	)

	local TabBar = Instance.new("Frame")
	TabBar.Name = "RetentionTabBar"
	TabBar.AnchorPoint = Vector2.new(1, 0.5)
	TabBar.Position = UDim2.fromScale(1, 0.5)
	TabBar.AutomaticSize = Enum.AutomaticSize.X
	TabBar.Size = UDim2.fromOffset(0, 36)
	TabBar.BackgroundTransparency = 1
	TabBar.ZIndex = 23
	TabBar.Parent = SubHeaderBar

	local TabBarLayout = Instance.new("UIListLayout")
	TabBarLayout.FillDirection = Enum.FillDirection.Horizontal
	TabBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TabBarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	TabBarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	TabBarLayout.Padding = UDim.new(0, 6)
	TabBarLayout.Parent = TabBar

	local TabLoginHandle = createGW2Button(UISkinHelper, GW2, {
		name = "TabLoginBtn",
		parent = TabBar,
		size = UDim2.fromOffset(122, 36),
		layoutOrder = 1,
		zIndex = 24,
		textSize = 12,
	})

	local TabOfflineHandle = createGW2Button(UISkinHelper, GW2, {
		name = "TabOfflineBtn",
		parent = TabBar,
		size = UDim2.fromOffset(108, 36),
		layoutOrder = 2,
		zIndex = 24,
		textSize = 12,
	})

	local TabRebirthHandle = createGW2Button(UISkinHelper, GW2, {
		name = "TabRebirthBtn",
		parent = TabBar,
		size = UDim2.fromOffset(96, 36),
		layoutOrder = 3,
		zIndex = 24,
		textSize = 12,
	})

	-- Ajuste la compacité de la barre sous-en-tête sur petits écrans (iPhone 7 : ~520 px utiles) sans jamais couper les nombres
	local function updateSubHeaderResponsive()
		local barWidth = SubHeaderBar.AbsoluteSize.X
		local isTight = (barWidth > 0 and barWidth < 580)
		local isUltraTight = (barWidth > 0 and barWidth < 460)

		if isUltraTight then
			TabLoginHandle.button.Size = UDim2.fromOffset(78, 32)
			TabOfflineHandle.button.Size = UDim2.fromOffset(72, 32)
			TabRebirthHandle.button.Size = UDim2.fromOffset(64, 32)
			TabLoginHandle.label.TextSize = 10
			TabOfflineHandle.label.TextSize = 10
			TabRebirthHandle.label.TextSize = 10
			TabBarLayout.Padding = UDim.new(0, 4)
			HeaderBalanceLayout.Padding = UDim.new(0, 4)
			BalanceCashValue.TextSize = 11
			BalancePartsValue.TextSize = 11
			BalanceRebirthValue.TextSize = 11
			cashIcon.Size = UDim2.fromOffset(15, 15)
			partsIcon.Size = UDim2.fromOffset(15, 15)
			rebirthIcon.Size = UDim2.fromOffset(15, 15)
			cashPad.PaddingLeft = UDim.new(0, 5)
			cashPad.PaddingRight = UDim.new(0, 6)
			partsPad.PaddingLeft = UDim.new(0, 5)
			partsPad.PaddingRight = UDim.new(0, 6)
			rebirthPad.PaddingLeft = UDim.new(0, 5)
			rebirthPad.PaddingRight = UDim.new(0, 6)
		elseif isTight then
			TabLoginHandle.button.Size = UDim2.fromOffset(96, 34)
			TabOfflineHandle.button.Size = UDim2.fromOffset(88, 34)
			TabRebirthHandle.button.Size = UDim2.fromOffset(78, 34)
			TabLoginHandle.label.TextSize = 11
			TabOfflineHandle.label.TextSize = 11
			TabRebirthHandle.label.TextSize = 11
			TabBarLayout.Padding = UDim.new(0, 5)
			HeaderBalanceLayout.Padding = UDim.new(0, 5)
			BalanceCashValue.TextSize = 12
			BalancePartsValue.TextSize = 12
			BalanceRebirthValue.TextSize = 12
			cashIcon.Size = UDim2.fromOffset(16, 16)
			partsIcon.Size = UDim2.fromOffset(16, 16)
			rebirthIcon.Size = UDim2.fromOffset(16, 16)
			cashPad.PaddingLeft = UDim.new(0, 6)
			cashPad.PaddingRight = UDim.new(0, 7)
			partsPad.PaddingLeft = UDim.new(0, 6)
			partsPad.PaddingRight = UDim.new(0, 7)
			rebirthPad.PaddingLeft = UDim.new(0, 6)
			rebirthPad.PaddingRight = UDim.new(0, 7)
		else
			TabLoginHandle.button.Size = UDim2.fromOffset(124, 36)
			TabOfflineHandle.button.Size = UDim2.fromOffset(112, 36)
			TabRebirthHandle.button.Size = UDim2.fromOffset(100, 36)
			TabLoginHandle.label.TextSize = 12
			TabOfflineHandle.label.TextSize = 12
			TabRebirthHandle.label.TextSize = 12
			TabBarLayout.Padding = UDim.new(0, 6)
			HeaderBalanceLayout.Padding = UDim.new(0, 7)
			BalanceCashValue.TextSize = 13
			BalancePartsValue.TextSize = 13
			BalanceRebirthValue.TextSize = 13
			cashIcon.Size = UDim2.fromOffset(18, 18)
			partsIcon.Size = UDim2.fromOffset(18, 18)
			rebirthIcon.Size = UDim2.fromOffset(18, 18)
			cashPad.PaddingLeft = UDim.new(0, 7)
			cashPad.PaddingRight = UDim.new(0, 9)
			partsPad.PaddingLeft = UDim.new(0, 7)
			partsPad.PaddingRight = UDim.new(0, 9)
			rebirthPad.PaddingLeft = UDim.new(0, 7)
			rebirthPad.PaddingRight = UDim.new(0, 9)
		end
	end
	updateSubHeaderResponsive()
	trove:Connect(SubHeaderBar:GetPropertyChangedSignal("AbsoluteSize"), updateSubHeaderResponsive)

	-- ========================================================================
	-- SECTION 3 : CUVE CONTENU SOMBRE (`ApplyInsetSkin`, Y = 94 à Height - 16)
	-- ========================================================================
	local ContentTub = Instance.new("Frame")
	ContentTub.Name = "ContentTub"
	ContentTub.Position = UDim2.fromOffset(20, 94)
	ContentTub.Size = UDim2.new(1, -40, 1, -110)
	ContentTub.BackgroundColor3 = GW2.SlateDeep
	ContentTub.BorderSizePixel = 0
	ContentTub.ZIndex = 21
	ContentTub.Parent = RetentionPanel
	UISkinHelper.ApplyInsetSkin(ContentTub, {
		sliceScale = 0.45,
	})

	-- Adapte la fenêtre, le ruban titre et les marges sur mobile compact (`800×360` / `vpY < 450`)
	local function updateRetentionResponsiveLayout()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local guiH = ScreenGui.AbsoluteSize.Y
		local isCompactViewport = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)

		if isCompactViewport then
			RetentionPanel.Position = UDim2.fromScale(0.5, 0.5)
			RetentionPanel.Size = UDim2.fromScale(0.95, 0.94)
			RetentionSizeConstraint.MinSize = Vector2.new(300, 248)
			RetentionHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0)
			RetentionHeaderRibbon.Position = UDim2.new(0.5, 0, 0, 2)
			RetentionHeaderRibbon.Size = UDim2.new(0.44, 0, 0, 28)
			RibbonConstraint.MinSize = Vector2.new(150, 26)
			RetentionTitle.TextSize = 14
			RetentionCloseBtn.Size = UDim2.fromOffset(26, 26)
			RetentionCloseBtn.Position = UDim2.new(1, -12, 0, 6)
			SubHeaderBar.Position = UDim2.fromOffset(12, 32)
			SubHeaderBar.Size = UDim2.new(1, -24, 0, 28)
			ContentTub.Position = UDim2.fromOffset(12, 64)
			ContentTub.Size = UDim2.new(1, -24, 1, -72)
		else
			RetentionPanel.Position = UDim2.fromScale(0.5, 0.52)
			RetentionPanel.Size = UDim2.fromScale(0.84, 0.80)
			RetentionSizeConstraint.MinSize = Vector2.new(320, 300)
			RetentionHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0.5)
			RetentionHeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
			RetentionHeaderRibbon.Size = UDim2.new(0.46, 0, 0, 48)
			RibbonConstraint.MinSize = Vector2.new(210, 42)
			RetentionTitle.TextSize = 19
			RetentionCloseBtn.Size = UDim2.fromOffset(38, 38)
			RetentionCloseBtn.Position = UDim2.new(1, -14, 0, 12)
			SubHeaderBar.Position = UDim2.fromOffset(20, 46)
			SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
			ContentTub.Position = UDim2.fromOffset(20, 94)
			ContentTub.Size = UDim2.new(1, -40, 1, -110)
		end
	end
	updateRetentionResponsiveLayout()
	trove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateRetentionResponsiveLayout)
	local camInit = Workspace.CurrentCamera
	if camInit then
		trove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateRetentionResponsiveLayout)
	end

	-- Conteneur interne paddé (jamais de UIPadding direct sur `ContentTub` habillé)
	local ContentHost = Instance.new("Frame")
	ContentHost.Name = "Content"
	ContentHost.Size = UDim2.fromScale(1, 1)
	ContentHost.BackgroundTransparency = 1
	ContentHost.ClipsDescendants = true
	ContentHost.ZIndex = 22
	ContentHost.Parent = ContentTub
	addPadding(ContentHost, 10, 12, 10, 12)

	-- ------------------------------------------------------------------------
	-- ONGLET 1 : CONNEXION 7 JOURS (GRILLE 4×2 ARDOISE/OR + PIED INTÉGRÉ)
	-- ------------------------------------------------------------------------
	local LoginContainer = Instance.new("Frame")
	LoginContainer.Name = "LoginContainer"
	LoginContainer.Size = UDim2.fromScale(1, 1)
	LoginContainer.BackgroundTransparency = 1
	LoginContainer.Visible = true
	LoginContainer.ZIndex = 23
	LoginContainer.Parent = ContentHost

	local LoginTopBar = Instance.new("Frame")
	LoginTopBar.Name = "LoginTopBar"
	LoginTopBar.Size = UDim2.new(1, 0, 0, 24)
	LoginTopBar.BackgroundTransparency = 1
	LoginTopBar.ZIndex = 24
	LoginTopBar.Parent = LoginContainer

	local LoginStreakLabel = Instance.new("TextLabel")
	LoginStreakLabel.Name = "LoginStreakLabel"
	LoginStreakLabel.BackgroundTransparency = 1
	LoginStreakLabel.Size = UDim2.fromScale(0.52, 1)
	LoginStreakLabel.Font = Enum.Font.GothamBlack
	LoginStreakLabel.TextSize = 13
	LoginStreakLabel.TextXAlignment = Enum.TextXAlignment.Left
	LoginStreakLabel.TextTruncate = Enum.TextTruncate.AtEnd
	LoginStreakLabel.TextColor3 = GW2.GreenText
	LoginStreakLabel.Text = "Série : 0 / 7 jours"
	LoginStreakLabel.ZIndex = 25
	LoginStreakLabel.Parent = LoginTopBar

	local LoginResetLabel = Instance.new("TextLabel")
	LoginResetLabel.Name = "LoginResetLabel"
	LoginResetLabel.BackgroundTransparency = 1
	LoginResetLabel.AnchorPoint = Vector2.new(1, 0)
	LoginResetLabel.Position = UDim2.fromScale(1, 0)
	LoginResetLabel.Size = UDim2.fromScale(0.48, 1)
	LoginResetLabel.Font = Enum.Font.GothamBold
	LoginResetLabel.TextSize = 12
	LoginResetLabel.TextXAlignment = Enum.TextXAlignment.Right
	LoginResetLabel.TextTruncate = Enum.TextTruncate.AtEnd
	LoginResetLabel.TextColor3 = GW2.GoldText
	LoginResetLabel.Text = "Reset UTC : --h --m"
	LoginResetLabel.ZIndex = 25
	LoginResetLabel.Parent = LoginTopBar

	local LoginEmptyLabel = Instance.new("TextLabel")
	LoginEmptyLabel.Name = "LoginEmptyLabel"
	LoginEmptyLabel.BackgroundTransparency = 1
	LoginEmptyLabel.Position = UDim2.fromOffset(0, 30)
	LoginEmptyLabel.Size = UDim2.new(1, 0, 1, -82)
	LoginEmptyLabel.Font = Enum.Font.GothamBold
	LoginEmptyLabel.TextSize = 14
	LoginEmptyLabel.TextColor3 = GW2.TextMuted
	LoginEmptyLabel.Text = "Synchronisation du calendrier 7 jours avec le serveur..."
	LoginEmptyLabel.Visible = false
	LoginEmptyLabel.ZIndex = 25
	LoginEmptyLabel.Parent = LoginContainer

	local LoginScroll = Instance.new("ScrollingFrame")
	LoginScroll.Name = "LoginScroll"
	LoginScroll.Position = UDim2.fromOffset(0, 30)
	LoginScroll.Size = UDim2.new(1, 0, 1, -82)
	LoginScroll.BackgroundTransparency = 1
	LoginScroll.BorderSizePixel = 0
	LoginScroll.ScrollBarThickness = 5
	LoginScroll.ScrollBarImageColor3 = GW2.SteelMid
	LoginScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	LoginScroll.CanvasSize = UDim2.fromOffset(0, 0)
	LoginScroll.ZIndex = 24
	LoginScroll.Parent = LoginContainer

	local LoginGrid = Instance.new("UIGridLayout")
	LoginGrid.Name = "LoginGrid"
	LoginGrid.SortOrder = Enum.SortOrder.LayoutOrder
	LoginGrid.CellPadding = UDim2.fromOffset(8, 8)
	LoginGrid.CellSize = UDim2.new(0.25, -6, 0, 148)
	LoginGrid.Parent = LoginScroll

	-- Grille 4×2 sur desktop/tablette, 2 colonnes sur mobile étroit (< 680 px)
	local function updateLoginGridColumns()
		local screenWidth = ScreenGui.AbsoluteSize.X
		local hostWidth = LoginScroll.AbsoluteSize.X
		local isMobile = (screenWidth > 0 and screenWidth < 680)
			or (screenWidth <= 0 and hostWidth > 0 and hostWidth < 480)
		if isMobile then
			LoginGrid.CellSize = UDim2.new(0.5, -5, 0, 144)
		else
			LoginGrid.CellSize = UDim2.new(0.25, -6, 0, 148)
		end
	end
	updateLoginGridColumns()
	trove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateLoginGridColumns)
	trove:Connect(LoginScroll:GetPropertyChangedSignal("AbsoluteSize"), updateLoginGridColumns)

	-- Pied de panneau intégré À L'INTÉRIEUR avec gros bouton vert `Réclamer Jour X`
	local ClaimLoginHandle = createGW2Button(UISkinHelper, GW2, {
		name = "ClaimLoginBtn",
		parent = LoginContainer,
		anchorPoint = Vector2.new(0, 1),
		position = UDim2.fromScale(0, 1),
		size = UDim2.new(1, 0, 0, 44),
		zIndex = 25,
		textSize = 15,
	})

	-- ------------------------------------------------------------------------
	-- ONGLET 2 : RÉCOLTE HORS-LIGNE (CARTES SOMBRES ARDOISE)
	-- ------------------------------------------------------------------------
	local OfflineContainer = Instance.new("Frame")
	OfflineContainer.Name = "OfflineContainer"
	OfflineContainer.Size = UDim2.fromScale(1, 1)
	OfflineContainer.BackgroundTransparency = 1
	OfflineContainer.Visible = false
	OfflineContainer.ZIndex = 23
	OfflineContainer.Parent = ContentHost

	local OfflineScroll = Instance.new("ScrollingFrame")
	OfflineScroll.Name = "OfflineScroll"
	OfflineScroll.Size = UDim2.new(1, 0, 1, -54)
	OfflineScroll.BackgroundTransparency = 1
	OfflineScroll.BorderSizePixel = 0
	OfflineScroll.ScrollBarThickness = 5
	OfflineScroll.ScrollBarImageColor3 = GW2.SteelMid
	OfflineScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	OfflineScroll.CanvasSize = UDim2.fromOffset(0, 0)
	OfflineScroll.ZIndex = 24
	OfflineScroll.Parent = OfflineContainer

	local OfflineLayout = Instance.new("UIListLayout")
	OfflineLayout.SortOrder = Enum.SortOrder.LayoutOrder
	OfflineLayout.Padding = UDim.new(0, 10)
	OfflineLayout.Parent = OfflineScroll

	-- Carte Temps d'absence & Plafond 8h (`Slot_GW2_Slate`)
	local OfflineTimeCard = Instance.new("Frame")
	OfflineTimeCard.Name = "OfflineTimeCard"
	OfflineTimeCard.LayoutOrder = 1
	OfflineTimeCard.Size = UDim2.new(1, -4, 0, 114)
	OfflineTimeCard.BackgroundColor3 = GW2.SlateCard
	OfflineTimeCard.BorderSizePixel = 0
	OfflineTimeCard.ZIndex = 24
	OfflineTimeCard.Parent = OfflineScroll
	UISkinHelper.ApplySlotSkin(OfflineTimeCard, false, {
		sliceScale = 0.36,
	})

	local OfflineTimeContent = Instance.new("Frame")
	OfflineTimeContent.Name = "Content"
	OfflineTimeContent.Size = UDim2.fromScale(1, 1)
	OfflineTimeContent.BackgroundTransparency = 1
	OfflineTimeContent.ZIndex = 25
	OfflineTimeContent.Parent = OfflineTimeCard
	addPadding(OfflineTimeContent, 10, 14, 10, 14)

	local OfflineTimeTitle = Instance.new("TextLabel")
	OfflineTimeTitle.BackgroundTransparency = 1
	OfflineTimeTitle.Size = UDim2.new(1, 0, 0, 20)
	OfflineTimeTitle.Font = Enum.Font.GothamBold
	OfflineTimeTitle.TextSize = 13
	OfflineTimeTitle.TextXAlignment = Enum.TextXAlignment.Left
	OfflineTimeTitle.TextColor3 = GW2.CyanText
	OfflineTimeTitle.Text = "Temps d'absence cumulé"
	OfflineTimeTitle.ZIndex = 26
	OfflineTimeTitle.Parent = OfflineTimeContent

	local OfflineTimeValue = Instance.new("TextLabel")
	OfflineTimeValue.BackgroundTransparency = 1
	OfflineTimeValue.Position = UDim2.fromOffset(0, 24)
	OfflineTimeValue.Size = UDim2.new(1, 0, 0, 26)
	OfflineTimeValue.Font = Enum.Font.GothamBlack
	OfflineTimeValue.TextSize = 18
	OfflineTimeValue.TextXAlignment = Enum.TextXAlignment.Left
	OfflineTimeValue.TextColor3 = GW2.TextPrimary
	OfflineTimeValue.Text = "0s (plafond max 8h)"
	OfflineTimeValue.ZIndex = 26
	OfflineTimeValue.Parent = OfflineTimeContent

	local OfflineBarBg = Instance.new("Frame")
	OfflineBarBg.Position = UDim2.fromOffset(0, 60)
	OfflineBarBg.Size = UDim2.new(1, 0, 0, 24)
	OfflineBarBg.BackgroundColor3 = GW2.SlateDeep
	OfflineBarBg.BorderSizePixel = 0
	OfflineBarBg.ZIndex = 26
	OfflineBarBg.Parent = OfflineTimeContent
	addCorner(OfflineBarBg, 8)
	addStroke(OfflineBarBg, GW2.SteelDark, 1.4)

	local OfflineBarFill = Instance.new("Frame")
	OfflineBarFill.Size = UDim2.fromScale(0, 1)
	OfflineBarFill.BackgroundColor3 = GW2.GreenBg
	OfflineBarFill.BorderSizePixel = 0
	OfflineBarFill.ZIndex = 27
	OfflineBarFill.Parent = OfflineBarBg
	addCorner(OfflineBarFill, 8)

	local OfflineBarText = Instance.new("TextLabel")
	OfflineBarText.BackgroundTransparency = 1
	OfflineBarText.Size = UDim2.fromScale(1, 1)
	OfflineBarText.Font = Enum.Font.GothamBold
	OfflineBarText.TextSize = 11
	OfflineBarText.TextColor3 = GW2.TextPrimary
	OfflineBarText.Text = "Plafond de stockage : 0% (max 8h)"
	OfflineBarText.ZIndex = 28
	OfflineBarText.Parent = OfflineBarBg
	addTextOutline(OfflineBarText, GW2.InkOutline, 1.4, 0.25)

	-- Carte Armée Réelle enregistrée pour le calcul Hors-Ligne (`Slot_GW2_Slate`)
	local OfflineArmyCard = Instance.new("Frame")
	OfflineArmyCard.Name = "OfflineArmyCard"
	OfflineArmyCard.LayoutOrder = 2
	OfflineArmyCard.Size = UDim2.new(1, -4, 0, 96)
	OfflineArmyCard.BackgroundColor3 = GW2.SlateCard
	OfflineArmyCard.BorderSizePixel = 0
	OfflineArmyCard.ZIndex = 24
	OfflineArmyCard.Parent = OfflineScroll
	UISkinHelper.ApplySlotSkin(OfflineArmyCard, false, {
		sliceScale = 0.36,
	})

	local OfflineArmyContent = Instance.new("Frame")
	OfflineArmyContent.Name = "Content"
	OfflineArmyContent.Size = UDim2.fromScale(1, 1)
	OfflineArmyContent.BackgroundTransparency = 1
	OfflineArmyContent.ZIndex = 25
	OfflineArmyContent.Parent = OfflineArmyCard
	addPadding(OfflineArmyContent, 8, 14, 8, 14)

	local OfflineArmyTitle = Instance.new("TextLabel")
	OfflineArmyTitle.Name = "OfflineArmyTitle"
	OfflineArmyTitle.BackgroundTransparency = 1
	OfflineArmyTitle.Size = UDim2.new(1, 0, 0, 18)
	OfflineArmyTitle.Font = Enum.Font.GothamBlack
	OfflineArmyTitle.TextSize = 12
	OfflineArmyTitle.TextXAlignment = Enum.TextXAlignment.Left
	OfflineArmyTitle.TextColor3 = GW2.CyanText
	OfflineArmyTitle.Text = "🌿 ARMÉE ACTIVE SUR TA PARCELLE"
	OfflineArmyTitle.ZIndex = 26
	OfflineArmyTitle.Parent = OfflineArmyContent

	local OfflineArmyStatsLabel = Instance.new("TextLabel")
	OfflineArmyStatsLabel.Name = "OfflineArmyStatsLabel"
	OfflineArmyStatsLabel.BackgroundTransparency = 1
	OfflineArmyStatsLabel.Position = UDim2.fromOffset(0, 21)
	OfflineArmyStatsLabel.Size = UDim2.new(1, 0, 0, 22)
	OfflineArmyStatsLabel.Font = Enum.Font.GothamBold
	OfflineArmyStatsLabel.TextSize = 13
	OfflineArmyStatsLabel.TextWrapped = true
	OfflineArmyStatsLabel.TextXAlignment = Enum.TextXAlignment.Left
	OfflineArmyStatsLabel.TextColor3 = GW2.GoldText
	OfflineArmyStatsLabel.Text = "🌱 Plantes : 0   •   🧬 Hybrides : 0   •   ⚡ Bonus : ×1.00"
	OfflineArmyStatsLabel.ZIndex = 26
	OfflineArmyStatsLabel.Parent = OfflineArmyContent

	local OfflineArmyHeadlineLabel = Instance.new("TextLabel")
	OfflineArmyHeadlineLabel.Name = "OfflineArmyHeadlineLabel"
	OfflineArmyHeadlineLabel.BackgroundTransparency = 1
	OfflineArmyHeadlineLabel.Position = UDim2.fromOffset(0, 45)
	OfflineArmyHeadlineLabel.Size = UDim2.new(1, 0, 0, 34)
	OfflineArmyHeadlineLabel.Font = Enum.Font.GothamMedium
	OfflineArmyHeadlineLabel.TextSize = 11
	OfflineArmyHeadlineLabel.TextWrapped = true
	OfflineArmyHeadlineLabel.TextXAlignment = Enum.TextXAlignment.Left
	OfflineArmyHeadlineLabel.TextYAlignment = Enum.TextYAlignment.Top
	OfflineArmyHeadlineLabel.TextColor3 = GW2.TextSecondary
	OfflineArmyHeadlineLabel.Text =
		"Pose des plantes et des hybrides sur ta parcelle pour multiplier ta récolte hors-ligne !"
	OfflineArmyHeadlineLabel.ZIndex = 26
	OfflineArmyHeadlineLabel.Parent = OfflineArmyContent

	-- Carte Gains en attente (`Slot_GW2_Slate` + icônes PNG)
	local OfflineRewardCard = Instance.new("Frame")
	OfflineRewardCard.Name = "OfflineRewardCard"
	OfflineRewardCard.LayoutOrder = 3
	OfflineRewardCard.Size = UDim2.new(1, -4, 0, 152)
	OfflineRewardCard.BackgroundColor3 = GW2.SlateCard
	OfflineRewardCard.BorderSizePixel = 0
	OfflineRewardCard.ZIndex = 24
	OfflineRewardCard.Parent = OfflineScroll
	UISkinHelper.ApplySlotSkin(OfflineRewardCard, false, {
		sliceScale = 0.36,
	})

	local OfflineRewardContent = Instance.new("Frame")
	OfflineRewardContent.Name = "Content"
	OfflineRewardContent.Size = UDim2.fromScale(1, 1)
	OfflineRewardContent.BackgroundTransparency = 1
	OfflineRewardContent.ZIndex = 25
	OfflineRewardContent.Parent = OfflineRewardCard
	addPadding(OfflineRewardContent, 10, 14, 10, 14)

	local OfflineRewardTitle = Instance.new("TextLabel")
	OfflineRewardTitle.BackgroundTransparency = 1
	OfflineRewardTitle.Size = UDim2.new(1, 0, 0, 22)
	OfflineRewardTitle.Font = Enum.Font.GothamBlack
	OfflineRewardTitle.TextSize = 14
	OfflineRewardTitle.TextXAlignment = Enum.TextXAlignment.Left
	OfflineRewardTitle.TextColor3 = GW2.TextPrimary
	OfflineRewardTitle.Text = "Gains en attente dans ton jardin"
	OfflineRewardTitle.ZIndex = 26
	OfflineRewardTitle.Parent = OfflineRewardContent

	-- Ligne gain BrainCash avec icône PNG
	local OfflineCashRow = Instance.new("Frame")
	OfflineCashRow.Name = "OfflineCashRow"
	OfflineCashRow.BackgroundTransparency = 1
	OfflineCashRow.Position = UDim2.fromOffset(0, 28)
	OfflineCashRow.Size = UDim2.new(1, 0, 0, 28)
	OfflineCashRow.ZIndex = 26
	OfflineCashRow.Parent = OfflineRewardContent

	local OfflineCashRowLayout = Instance.new("UIListLayout")
	OfflineCashRowLayout.FillDirection = Enum.FillDirection.Horizontal
	OfflineCashRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	OfflineCashRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	OfflineCashRowLayout.Padding = UDim.new(0, 8)
	OfflineCashRowLayout.Parent = OfflineCashRow

	UISkinHelper.CreateIcon("Hud", "BrainCash", {
		name = "CashIcon",
		size = UDim2.fromOffset(24, 24),
		layoutOrder = 1,
		zIndex = 27,
		parent = OfflineCashRow,
	})

	local OfflineCashGainLabel = Instance.new("TextLabel")
	OfflineCashGainLabel.LayoutOrder = 2
	OfflineCashGainLabel.BackgroundTransparency = 1
	OfflineCashGainLabel.AutomaticSize = Enum.AutomaticSize.X
	OfflineCashGainLabel.Size = UDim2.fromScale(0, 1)
	OfflineCashGainLabel.Font = Enum.Font.GothamBlack
	OfflineCashGainLabel.TextSize = 20
	OfflineCashGainLabel.TextTruncate = Enum.TextTruncate.None
	OfflineCashGainLabel.TextXAlignment = Enum.TextXAlignment.Left
	OfflineCashGainLabel.TextColor3 = GW2.GoldText
	OfflineCashGainLabel.Text = "+0 $"
	OfflineCashGainLabel.ZIndex = 27
	OfflineCashGainLabel.Parent = OfflineCashRow

	-- Ligne gain Pièces d'Organes avec icône PNG
	local OfflinePartsRow = Instance.new("Frame")
	OfflinePartsRow.Name = "OfflinePartsRow"
	OfflinePartsRow.BackgroundTransparency = 1
	OfflinePartsRow.Position = UDim2.fromOffset(0, 60)
	OfflinePartsRow.Size = UDim2.new(1, 0, 0, 26)
	OfflinePartsRow.ZIndex = 26
	OfflinePartsRow.Parent = OfflineRewardContent

	local OfflinePartsRowLayout = Instance.new("UIListLayout")
	OfflinePartsRowLayout.FillDirection = Enum.FillDirection.Horizontal
	OfflinePartsRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	OfflinePartsRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	OfflinePartsRowLayout.Padding = UDim.new(0, 8)
	OfflinePartsRowLayout.Parent = OfflinePartsRow

	UISkinHelper.CreateIcon("Hud", "OrganParts", {
		name = "PartsIcon",
		size = UDim2.fromOffset(24, 24),
		layoutOrder = 1,
		zIndex = 27,
		parent = OfflinePartsRow,
	})

	local OfflinePartsGainLabel = Instance.new("TextLabel")
	OfflinePartsGainLabel.LayoutOrder = 2
	OfflinePartsGainLabel.BackgroundTransparency = 1
	OfflinePartsGainLabel.AutomaticSize = Enum.AutomaticSize.X
	OfflinePartsGainLabel.Size = UDim2.fromScale(0, 1)
	OfflinePartsGainLabel.Font = Enum.Font.GothamBlack
	OfflinePartsGainLabel.TextSize = 15
	OfflinePartsGainLabel.TextTruncate = Enum.TextTruncate.None
	OfflinePartsGainLabel.TextXAlignment = Enum.TextXAlignment.Left
	OfflinePartsGainLabel.TextColor3 = GW2.GreenText
	OfflinePartsGainLabel.Text = "+0 Pièce d'Organe"
	OfflinePartsGainLabel.ZIndex = 27
	OfflinePartsGainLabel.Parent = OfflinePartsRow

	local OfflineInfoHint = Instance.new("TextLabel")
	OfflineInfoHint.BackgroundTransparency = 1
	OfflineInfoHint.Position = UDim2.fromOffset(0, 94)
	OfflineInfoHint.Size = UDim2.new(1, 0, 0, 34)
	OfflineInfoHint.Font = Enum.Font.GothamMedium
	OfflineInfoHint.TextSize = 11
	OfflineInfoHint.TextWrapped = true
	OfflineInfoHint.TextXAlignment = Enum.TextXAlignment.Left
	OfflineInfoHint.TextColor3 = GW2.TextSecondary
	OfflineInfoHint.Text =
		"Tes plantes récoltent automatiquement jusqu'à 8h hors-ligne selon ta parcelle, tes espèces et ton Rebirth !"
	OfflineInfoHint.ZIndex = 26
	OfflineInfoHint.Parent = OfflineRewardContent

	local ClaimOfflineHandle = createGW2Button(UISkinHelper, GW2, {
		name = "ClaimOfflineBtn",
		parent = OfflineContainer,
		anchorPoint = Vector2.new(0, 1),
		position = UDim2.fromScale(0, 1),
		size = UDim2.new(1, 0, 0, 44),
		zIndex = 25,
		textSize = 15,
	})

	-- ------------------------------------------------------------------------
	-- ONGLET 3 : PRESTIGE / REBIRTH (CARTES SOMBRES ARDOISE)
	-- ------------------------------------------------------------------------
	local RebirthContainer = Instance.new("Frame")
	RebirthContainer.Name = "RebirthContainer"
	RebirthContainer.Size = UDim2.fromScale(1, 1)
	RebirthContainer.BackgroundTransparency = 1
	RebirthContainer.Visible = false
	RebirthContainer.ZIndex = 23
	RebirthContainer.Parent = ContentHost

	local RebirthScroll = Instance.new("ScrollingFrame")
	RebirthScroll.Name = "RebirthScroll"
	RebirthScroll.Size = UDim2.new(1, 0, 1, -54)
	RebirthScroll.BackgroundTransparency = 1
	RebirthScroll.BorderSizePixel = 0
	RebirthScroll.ScrollBarThickness = 5
	RebirthScroll.ScrollBarImageColor3 = GW2.SteelMid
	RebirthScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	RebirthScroll.CanvasSize = UDim2.fromOffset(0, 0)
	RebirthScroll.ZIndex = 24
	RebirthScroll.Parent = RebirthContainer

	local RebirthLayout = Instance.new("UIListLayout")
	RebirthLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RebirthLayout.Padding = UDim.new(0, 8)
	RebirthLayout.Parent = RebirthScroll

	-- Carte Rang Actuel & Bonus Actifs / Suivant (`Slot_GW2_Slate`)
	local RebirthRankCard = Instance.new("Frame")
	RebirthRankCard.Name = "RebirthRankCard"
	RebirthRankCard.LayoutOrder = 1
	RebirthRankCard.Size = UDim2.new(1, -4, 0, 0)
	RebirthRankCard.AutomaticSize = Enum.AutomaticSize.Y
	RebirthRankCard.BackgroundColor3 = GW2.SlateCard
	RebirthRankCard.BorderSizePixel = 0
	RebirthRankCard.ZIndex = 24
	RebirthRankCard.Parent = RebirthScroll
	UISkinHelper.ApplySlotSkin(RebirthRankCard, false, {
		sliceScale = 0.36,
	})

	local RebirthRankContent = Instance.new("Frame")
	RebirthRankContent.Name = "Content"
	RebirthRankContent.Size = UDim2.fromScale(1, 0)
	RebirthRankContent.AutomaticSize = Enum.AutomaticSize.Y
	RebirthRankContent.BackgroundTransparency = 1
	RebirthRankContent.ZIndex = 25
	RebirthRankContent.Parent = RebirthRankCard
	addPadding(RebirthRankContent, 10, 14, 10, 14)

	local RebirthRankLayout = Instance.new("UIListLayout")
	RebirthRankLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RebirthRankLayout.Padding = UDim.new(0, 5)
	RebirthRankLayout.Parent = RebirthRankContent

	local RebirthTitleRow = Instance.new("Frame")
	RebirthTitleRow.Name = "TitleRow"
	RebirthTitleRow.LayoutOrder = 1
	RebirthTitleRow.Size = UDim2.new(1, 0, 0, 26)
	RebirthTitleRow.BackgroundTransparency = 1
	RebirthTitleRow.ZIndex = 26
	RebirthTitleRow.Parent = RebirthRankContent

	local RebirthTitleLayout = Instance.new("UIListLayout")
	RebirthTitleLayout.FillDirection = Enum.FillDirection.Horizontal
	RebirthTitleLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RebirthTitleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	RebirthTitleLayout.Padding = UDim.new(0, 6)
	RebirthTitleLayout.Parent = RebirthTitleRow

	UISkinHelper.CreateIcon("Hud", "Bonus", {
		name = "RankIcon",
		size = UDim2.fromOffset(22, 22),
		layoutOrder = 1,
		zIndex = 27,
		parent = RebirthTitleRow,
	})

	local RebirthRankTitle = Instance.new("TextLabel")
	RebirthRankTitle.LayoutOrder = 2
	RebirthRankTitle.BackgroundTransparency = 1
	RebirthRankTitle.AutomaticSize = Enum.AutomaticSize.X
	RebirthRankTitle.Size = UDim2.fromScale(0, 1)
	RebirthRankTitle.Font = Enum.Font.GothamBlack
	RebirthRankTitle.TextSize = 17
	RebirthRankTitle.TextXAlignment = Enum.TextXAlignment.Left
	RebirthRankTitle.TextColor3 = GW2.GoldText
	RebirthRankTitle.Text = "Rebirth 0 / 10"
	RebirthRankTitle.ZIndex = 27
	RebirthRankTitle.Parent = RebirthTitleRow

	local RebirthCurrentBonusLabel = Instance.new("TextLabel")
	RebirthCurrentBonusLabel.LayoutOrder = 2
	RebirthCurrentBonusLabel.BackgroundTransparency = 1
	RebirthCurrentBonusLabel.Size = UDim2.fromScale(1, 0)
	RebirthCurrentBonusLabel.AutomaticSize = Enum.AutomaticSize.Y
	RebirthCurrentBonusLabel.Font = Enum.Font.GothamMedium
	RebirthCurrentBonusLabel.TextSize = 12
	RebirthCurrentBonusLabel.TextWrapped = true
	RebirthCurrentBonusLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthCurrentBonusLabel.TextColor3 = GW2.TextPrimary
	RebirthCurrentBonusLabel.Text = "Bonus actifs : x1.00 Cash • +0% Chance • 12 Slots graines custom"
	RebirthCurrentBonusLabel.ZIndex = 26
	RebirthCurrentBonusLabel.Parent = RebirthRankContent

	local RebirthNextBonusLabel = Instance.new("TextLabel")
	RebirthNextBonusLabel.LayoutOrder = 3
	RebirthNextBonusLabel.BackgroundTransparency = 1
	RebirthNextBonusLabel.Size = UDim2.fromScale(1, 0)
	RebirthNextBonusLabel.AutomaticSize = Enum.AutomaticSize.Y
	RebirthNextBonusLabel.Font = Enum.Font.GothamBold
	RebirthNextBonusLabel.TextSize = 12
	RebirthNextBonusLabel.TextWrapped = true
	RebirthNextBonusLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthNextBonusLabel.TextColor3 = GW2.GreenText
	RebirthNextBonusLabel.Text = "Prochain palier : x1.25 Cash • +5% Chance • 14 Slots"
	RebirthNextBonusLabel.ZIndex = 26
	RebirthNextBonusLabel.Parent = RebirthRankContent

	local RebirthPartsRewardRow = Instance.new("Frame")
	RebirthPartsRewardRow.Name = "RebirthPartsRewardRow"
	RebirthPartsRewardRow.LayoutOrder = 4
	RebirthPartsRewardRow.Size = UDim2.new(1, 0, 0, 22)
	RebirthPartsRewardRow.BackgroundTransparency = 1
	RebirthPartsRewardRow.ZIndex = 26
	RebirthPartsRewardRow.Parent = RebirthRankContent

	local RebirthPartsRewardLayout = Instance.new("UIListLayout")
	RebirthPartsRewardLayout.FillDirection = Enum.FillDirection.Horizontal
	RebirthPartsRewardLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RebirthPartsRewardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	RebirthPartsRewardLayout.Padding = UDim.new(0, 6)
	RebirthPartsRewardLayout.Parent = RebirthPartsRewardRow

	UISkinHelper.CreateIcon("Hud", "OrganParts", {
		name = "RewardPartsIcon",
		size = UDim2.fromOffset(18, 18),
		layoutOrder = 1,
		zIndex = 27,
		parent = RebirthPartsRewardRow,
	})

	local RebirthPartsRewardLabel = Instance.new("TextLabel")
	RebirthPartsRewardLabel.LayoutOrder = 2
	RebirthPartsRewardLabel.BackgroundTransparency = 1
	RebirthPartsRewardLabel.AutomaticSize = Enum.AutomaticSize.X
	RebirthPartsRewardLabel.Size = UDim2.fromScale(0, 1)
	RebirthPartsRewardLabel.Font = Enum.Font.GothamBlack
	RebirthPartsRewardLabel.TextSize = 12
	RebirthPartsRewardLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthPartsRewardLabel.TextColor3 = GW2.CyanText
	RebirthPartsRewardLabel.Text = "Bonus immédiat : +4 Pièces d'Organes"
	RebirthPartsRewardLabel.ZIndex = 27
	RebirthPartsRewardLabel.Parent = RebirthPartsRewardRow

	-- Carte Checklist Prérequis (`Slot_GW2_Slate`)
	local RebirthReqCard = Instance.new("Frame")
	RebirthReqCard.Name = "RebirthReqCard"
	RebirthReqCard.LayoutOrder = 2
	RebirthReqCard.Size = UDim2.new(1, -4, 0, 0)
	RebirthReqCard.AutomaticSize = Enum.AutomaticSize.Y
	RebirthReqCard.BackgroundColor3 = GW2.SlateCard
	RebirthReqCard.BorderSizePixel = 0
	RebirthReqCard.ZIndex = 24
	RebirthReqCard.Parent = RebirthScroll
	UISkinHelper.ApplySlotSkin(RebirthReqCard, false, {
		sliceScale = 0.36,
	})

	local RebirthReqContent = Instance.new("Frame")
	RebirthReqContent.Name = "Content"
	RebirthReqContent.Size = UDim2.fromScale(1, 0)
	RebirthReqContent.AutomaticSize = Enum.AutomaticSize.Y
	RebirthReqContent.BackgroundTransparency = 1
	RebirthReqContent.ZIndex = 25
	RebirthReqContent.Parent = RebirthReqCard
	addPadding(RebirthReqContent, 10, 14, 10, 14)

	local RebirthReqLayout = Instance.new("UIListLayout")
	RebirthReqLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RebirthReqLayout.Padding = UDim.new(0, 4)
	RebirthReqLayout.Parent = RebirthReqContent

	local RebirthReqHeader = Instance.new("TextLabel")
	RebirthReqHeader.LayoutOrder = 1
	RebirthReqHeader.BackgroundTransparency = 1
	RebirthReqHeader.Size = UDim2.new(1, 0, 0, 20)
	RebirthReqHeader.Font = Enum.Font.GothamBlack
	RebirthReqHeader.TextSize = 13
	RebirthReqHeader.TextXAlignment = Enum.TextXAlignment.Left
	RebirthReqHeader.TextColor3 = GW2.TextPrimary
	RebirthReqHeader.Text = "Prérequis du prochain Rebirth"
	RebirthReqHeader.ZIndex = 26
	RebirthReqHeader.Parent = RebirthReqContent

	local RebirthReqParcelLabel = Instance.new("TextLabel")
	RebirthReqParcelLabel.LayoutOrder = 2
	RebirthReqParcelLabel.BackgroundTransparency = 1
	RebirthReqParcelLabel.Size = UDim2.new(1, 0, 0, 20)
	RebirthReqParcelLabel.Font = Enum.Font.GothamBold
	RebirthReqParcelLabel.TextSize = 12
	RebirthReqParcelLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthReqParcelLabel.TextColor3 = GW2.RedText
	RebirthReqParcelLabel.Text = "[NON] Parcelle 1 / 5"
	RebirthReqParcelLabel.ZIndex = 26
	RebirthReqParcelLabel.Parent = RebirthReqContent

	local RebirthReqWaveLabel = Instance.new("TextLabel")
	RebirthReqWaveLabel.LayoutOrder = 3
	RebirthReqWaveLabel.BackgroundTransparency = 1
	RebirthReqWaveLabel.Size = UDim2.new(1, 0, 0, 20)
	RebirthReqWaveLabel.Font = Enum.Font.GothamBold
	RebirthReqWaveLabel.TextSize = 12
	RebirthReqWaveLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthReqWaveLabel.TextColor3 = GW2.RedText
	RebirthReqWaveLabel.Text = "[NON] Meilleure Vague 0 / 5"
	RebirthReqWaveLabel.ZIndex = 26
	RebirthReqWaveLabel.Parent = RebirthReqContent

	-- Carte Récapitulatif Conservé vs Réinitialisé (`Slot_GW2_Slate`)
	local RebirthSummaryCard = Instance.new("Frame")
	RebirthSummaryCard.Name = "RebirthSummaryCard"
	RebirthSummaryCard.LayoutOrder = 3
	RebirthSummaryCard.Size = UDim2.new(1, -4, 0, 0)
	RebirthSummaryCard.AutomaticSize = Enum.AutomaticSize.Y
	RebirthSummaryCard.BackgroundColor3 = GW2.SlateCard
	RebirthSummaryCard.BorderSizePixel = 0
	RebirthSummaryCard.ZIndex = 24
	RebirthSummaryCard.Parent = RebirthScroll
	UISkinHelper.ApplySlotSkin(RebirthSummaryCard, false, {
		sliceScale = 0.36,
	})

	local RebirthSummaryContent = Instance.new("Frame")
	RebirthSummaryContent.Name = "Content"
	RebirthSummaryContent.Size = UDim2.fromScale(1, 0)
	RebirthSummaryContent.AutomaticSize = Enum.AutomaticSize.Y
	RebirthSummaryContent.BackgroundTransparency = 1
	RebirthSummaryContent.ZIndex = 25
	RebirthSummaryContent.Parent = RebirthSummaryCard
	addPadding(RebirthSummaryContent, 10, 14, 10, 14)

	local RebirthSummaryLabel = Instance.new("TextLabel")
	RebirthSummaryLabel.BackgroundTransparency = 1
	RebirthSummaryLabel.Size = UDim2.fromScale(1, 0)
	RebirthSummaryLabel.AutomaticSize = Enum.AutomaticSize.Y
	RebirthSummaryLabel.Font = Enum.Font.GothamMedium
	RebirthSummaryLabel.TextSize = 12
	RebirthSummaryLabel.TextWrapped = true
	RebirthSummaryLabel.TextXAlignment = Enum.TextXAlignment.Left
	RebirthSummaryLabel.TextColor3 = GW2.TextSecondary
	RebirthSummaryLabel.Text =
		"Conservé : Plantes, Graines Custom, Codex, Outils, Organes  |  Réinitialisé : Cash & Parcelle"
	RebirthSummaryLabel.ZIndex = 26
	RebirthSummaryLabel.Parent = RebirthSummaryContent

	local RebirthActionHandle = createGW2Button(UISkinHelper, GW2, {
		name = "RebirthActionBtn",
		parent = RebirthContainer,
		anchorPoint = Vector2.new(0, 1),
		position = UDim2.fromScale(0, 1),
		size = UDim2.new(1, 0, 0, 44),
		zIndex = 25,
		textSize = 15,
	})

	-- ========================================================================
	-- SECTION 4 : LOGIQUE DE RAFRAÎCHISSEMENT & INTERACTIONS
	-- ========================================================================

	-- Met à jour les 3 plaques ressources de la barre sous-en-tête
	local function updateHeaderBalance(cashArg: number?, organPartsArg: number?, rebirthCountArg: number?)
		local st = ctx.GetState() or {}
		local cash = math.floor(tonumber(if cashArg ~= nil then cashArg else st.cash) or 0)
		local organParts =
			math.max(0, math.floor(tonumber(if organPartsArg ~= nil then organPartsArg else st.organParts) or 0))
		local rebirthCount =
			math.max(0, math.floor(tonumber(if rebirthCountArg ~= nil then rebirthCountArg else st.rebirthCount) or 0))
		BalanceCashValue.Text = UIHelpers.formatCash(cash)
		BalancePartsValue.Text = tostring(organParts)
		BalanceRebirthValue.Text = string.format("R%d", rebirthCount)
	end

	-- Met à jour la pastille rouge sur le bouton HUD Bonus si fournie
	local function updateBadge(readyCount: number?)
		local badge = ctx.RetentionBadge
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

	-- Met à jour l'affichage du compte à rebours UTC sur l'onglet Connexion 7j
	local function updateLoginResetLabel()
		local st = ctx.GetState() or {}
		local ret = if typeof(st.retention) == "table" then st.retention else nil
		local cal = if ret and typeof(ret.loginCalendar) == "table" then ret.loginCalendar else nil
		local remaining = 0
		if resetDeadlineClock then
			remaining = math.max(0, math.ceil(resetDeadlineClock - os.clock()))
		elseif cal and typeof(cal.secondsUntilReset) == "number" then
			remaining = math.max(0, math.floor(cal.secondsUntilReset))
		end

		if remaining <= 0 then
			LoginResetLabel.Text = "Cycle UTC en cours"
			return
		end
		local hours = math.floor(remaining / 3600)
		local mins = math.floor((remaining % 3600) / 60)
		LoginResetLabel.Text = string.format("Reset UTC : %02dh %02dm", hours, mins)
	end

	-- Met en surbrillance l'onglet actif (`"Gold"` + `TextOnGold` sans stroke, `"Slate"` + `TextPrimary` inactif)
	local function updateTabsVisuals()
		LoginContainer.Visible = (activeTab == "Login")
		OfflineContainer.Visible = (activeTab == "Offline")
		RebirthContainer.Visible = (activeTab == "Rebirth")

		TabLoginHandle.setStyle(if activeTab == "Login" then "Gold" else "Slate", "Connexion 7j")
		TabOfflineHandle.setStyle(if activeTab == "Offline" then "Gold" else "Slate", "Hors-Ligne")
		TabRebirthHandle.setStyle(if activeTab == "Rebirth" then "Gold" else "Slate", "Prestige")
	end

	-- Résout l'icône PNG principale d'un jour du calendrier 7 jours
	local function resolveDayMainIcon(dayInfo: { [string]: any }, dayNum: number): (string, string)
		local hasSeed = (dayInfo.hasSeed == true)
		local rewardSeed = if typeof(dayInfo.rewardSeed) == "table" then dayInfo.rewardSeed else nil
		if hasSeed and rewardSeed and type(rewardSeed.plantId) == "string" and rewardSeed.plantId ~= "" then
			if
				type(ThemeAssets.GetIconSpec) == "function"
				and ThemeAssets.GetIconSpec("Portraits", rewardSeed.plantId) ~= nil
			then
				return "Portraits", rewardSeed.plantId
			end
		end
		if hasSeed and typeof(ctx.GameConfig) == "table" and typeof(ctx.GameConfig.LOGIN_CALENDAR_7D) == "table" then
			local cfgDay = ctx.GameConfig.LOGIN_CALENDAR_7D[dayNum]
			if
				typeof(cfgDay) == "table"
				and typeof(cfgDay.rewardSeed) == "table"
				and type(cfgDay.rewardSeed.plantId) == "string"
			then
				return "Portraits", cfgDay.rewardSeed.plantId
			end
		end
		if hasSeed then
			return "Hud", "Bonus"
		end
		if (tonumber(dayInfo.rewardFertilizer) or 0) > 0 then
			return "Tools", "Engrais"
		end
		if (tonumber(dayInfo.rewardOrganParts) or 0) > 0 then
			return "Hud", "OrganParts"
		end
		return "Hud", "BrainCash"
	end

	type DayCardHandle = {
		card: Frame,
		dayLbl: TextLabel,
		statusBadge: TextLabel,
		iconBox: Frame,
		iconBoxStroke: UIStroke,
		mainIconHost: Frame,
		rarityHost: Frame,
		mainAmountLbl: TextLabel,
		subLbl: TextLabel,
		lastSkinMode: string?,
		lastIconKey: string,
		lastRarityKey: string,
	}
	local dayCardHandles: { [number]: DayCardHandle } = {}

	-- Crée ou réutilise une des 7 tuiles jour sans jamais détruire/recréer les frames à chaque mise à jour
	local function getOrCreateDayCardHandle(slotIndex: number): DayCardHandle
		local existing = dayCardHandles[slotIndex]
		if existing then
			return existing
		end

		local card = Instance.new("Frame")
		card.Name = "LoginDayCard_" .. tostring(slotIndex)
		card.LayoutOrder = slotIndex
		card.BackgroundColor3 = GW2.SlateCard
		card.BorderSizePixel = 0
		card.ZIndex = 24
		card.Parent = LoginScroll

		local cardContent = Instance.new("Frame")
		cardContent.Name = "Content"
		cardContent.Size = UDim2.fromScale(1, 1)
		cardContent.BackgroundTransparency = 1
		cardContent.ZIndex = 25
		cardContent.Parent = card
		addPadding(cardContent, 7, 8, 7, 8)

		-- HAUT : numéro de jour + badge état
		local topRow = Instance.new("Frame")
		topRow.Name = "TopRow"
		topRow.Size = UDim2.new(1, 0, 0, 18)
		topRow.BackgroundTransparency = 1
		topRow.ZIndex = 26
		topRow.Parent = cardContent

		local dayLbl = Instance.new("TextLabel")
		dayLbl.Name = "DayLabel"
		dayLbl.BackgroundTransparency = 1
		dayLbl.Size = UDim2.fromScale(0.55, 1)
		dayLbl.Font = Enum.Font.GothamBlack
		dayLbl.TextSize = 11
		dayLbl.TextXAlignment = Enum.TextXAlignment.Left
		dayLbl.TextColor3 = GW2.TextSecondary
		dayLbl.Text = string.format("JOUR %d", slotIndex)
		dayLbl.ZIndex = 27
		dayLbl.Parent = topRow

		local statusBadge = Instance.new("TextLabel")
		statusBadge.Name = "StatusBadge"
		statusBadge.AnchorPoint = Vector2.new(1, 0.5)
		statusBadge.Position = UDim2.fromScale(1, 0.5)
		statusBadge.AutomaticSize = Enum.AutomaticSize.X
		statusBadge.Size = UDim2.fromOffset(0, 16)
		statusBadge.Font = Enum.Font.GothamBlack
		statusBadge.TextSize = 9
		statusBadge.ZIndex = 27
		statusBadge.Parent = topRow
		addCorner(statusBadge, 5)
		addPadding(statusBadge, 0, 5, 0, 5)

		-- CENTRE : fenêtre sombre encastrée (`SlateDeep`, coins 8) + hôte icône + hôte rareté
		local iconBox = Instance.new("Frame")
		iconBox.Name = "DayIconBox"
		iconBox.AnchorPoint = Vector2.new(0.5, 0)
		iconBox.Position = UDim2.new(0.5, 0, 0, 22)
		iconBox.Size = UDim2.fromOffset(60, 60)
		iconBox.BackgroundColor3 = GW2.SlateDeep
		iconBox.BorderSizePixel = 0
		iconBox.ZIndex = 26
		iconBox.Parent = cardContent
		addCorner(iconBox, 8)
		local iconBoxStroke = addStroke(iconBox, GW2.SteelDark, 1.4)

		local mainIconHost = Instance.new("Frame")
		mainIconHost.Name = "MainIconHost"
		mainIconHost.BackgroundTransparency = 1
		mainIconHost.AnchorPoint = Vector2.new(0.5, 0.5)
		mainIconHost.Position = UDim2.fromScale(0.5, 0.5)
		mainIconHost.Size = UDim2.fromOffset(50, 50)
		mainIconHost.ZIndex = 27
		mainIconHost.Parent = iconBox

		local rarityHost = Instance.new("Frame")
		rarityHost.Name = "RarityHost"
		rarityHost.BackgroundTransparency = 1
		rarityHost.AnchorPoint = Vector2.new(0.5, 0.5)
		rarityHost.Position = UDim2.new(0, 7, 1, -7)
		rarityHost.Size = UDim2.fromOffset(16, 16)
		rarityHost.Visible = false
		rarityHost.ZIndex = 29
		rarityHost.Parent = iconBox

		local mainAmountLbl = Instance.new("TextLabel")
		mainAmountLbl.Name = "PrimaryReward"
		mainAmountLbl.BackgroundTransparency = 1
		mainAmountLbl.Position = UDim2.fromOffset(0, 86)
		mainAmountLbl.Size = UDim2.new(1, 0, 0, 22)
		mainAmountLbl.Font = Enum.Font.GothamBlack
		mainAmountLbl.TextSize = 13
		mainAmountLbl.TextXAlignment = Enum.TextXAlignment.Center
		mainAmountLbl.TextTruncate = Enum.TextTruncate.AtEnd
		mainAmountLbl.TextColor3 = GW2.TextPrimary
		mainAmountLbl.Text = ""
		mainAmountLbl.ZIndex = 27
		mainAmountLbl.Parent = cardContent

		local subLbl = Instance.new("TextLabel")
		subLbl.Name = "ExtraRewards"
		subLbl.BackgroundTransparency = 1
		subLbl.Position = UDim2.fromOffset(0, 108)
		subLbl.Size = UDim2.new(1, 0, 0, 18)
		subLbl.Font = Enum.Font.GothamBold
		subLbl.TextSize = 10
		subLbl.TextXAlignment = Enum.TextXAlignment.Center
		subLbl.TextTruncate = Enum.TextTruncate.AtEnd
		subLbl.TextColor3 = GW2.TextSecondary
		subLbl.Text = ""
		subLbl.Visible = false
		subLbl.ZIndex = 27
		subLbl.Parent = cardContent

		local handle: DayCardHandle = {
			card = card,
			dayLbl = dayLbl,
			statusBadge = statusBadge,
			iconBox = iconBox,
			iconBoxStroke = iconBoxStroke,
			mainIconHost = mainIconHost,
			rarityHost = rarityHost,
			mainAmountLbl = mainAmountLbl,
			subLbl = subLbl,
			lastSkinMode = nil,
			lastIconKey = "",
			lastRarityKey = "",
		}
		dayCardHandles[slotIndex] = handle
		return handle
	end

	-- Met à jour en place une tuile jour (1..7) dans la grille 4×2 sans Destroy/Instance.new
	local function patchDayCard(
		handle: DayCardHandle,
		dayInfo: { [string]: any },
		orderIndex: number,
		calendarCanClaim: boolean
	)
		local dayNum = math.floor(tonumber(dayInfo.day) or orderIndex)
		local rewardCash = math.max(0, math.floor(tonumber(dayInfo.rewardCash) or 0))
		local rewardOrganParts = math.max(0, math.floor(tonumber(dayInfo.rewardOrganParts) or 0))
		local rewardFert = math.max(0, math.floor(tonumber(dayInfo.rewardFertilizer) or 0))
		local hasSeed = (dayInfo.hasSeed == true)
		local seedRarity = tostring(dayInfo.seedRarity or "")
		local claimed = (dayInfo.claimed == true)
		local isCurrent = (dayInfo.isCurrent == true)
		local isReady = isCurrent and not claimed and calendarCanClaim

		handle.card.LayoutOrder = orderIndex
		handle.card.Visible = true

		local skinMode = if isReady then "ready" elseif claimed then "claimed" else "normal"
		if handle.lastSkinMode ~= skinMode then
			handle.lastSkinMode = skinMode
			handle.card.BackgroundColor3 = if isReady
				then GW2.GoldBg
				elseif claimed then GW2.SlateMuted
				else GW2.SlateCard
			if isReady then
				UISkinHelper.ApplySlotSkin(handle.card, true, {
					sliceScale = 0.36,
				})
			elseif claimed then
				UISkinHelper.ApplySlotSkin(handle.card, false, {
					sliceScale = 0.36,
					imageColor3 = Color3.fromRGB(162, 178, 194),
					fallbackColor = GW2.SlateMuted,
					fallbackStroke = GW2.GreenBg,
				})
			else
				UISkinHelper.ApplySlotSkin(handle.card, false, {
					sliceScale = 0.36,
				})
			end
		end

		handle.dayLbl.Text = string.format("JOUR %d", dayNum)
		handle.dayLbl.TextColor3 = if isReady
			then GW2.TextOnGold
			elseif claimed then GW2.GreenText
			else GW2.TextSecondary

		if claimed then
			handle.statusBadge.Visible = true
			handle.statusBadge.Text = "✓ REÇU"
			handle.statusBadge.BackgroundColor3 = GW2.GreenBg
			handle.statusBadge.TextColor3 = GW2.TextPrimary
		elseif isReady then
			handle.statusBadge.Visible = true
			handle.statusBadge.Text = "PRÊT !"
			handle.statusBadge.BackgroundColor3 = GW2.GreenBg
			handle.statusBadge.TextColor3 = GW2.TextPrimary
		elseif isCurrent then
			handle.statusBadge.Visible = true
			handle.statusBadge.Text = "AUJ."
			handle.statusBadge.BackgroundColor3 = GW2.SlateDeep
			handle.statusBadge.TextColor3 = GW2.TextSecondary
		else
			handle.statusBadge.Text = ""
			handle.statusBadge.Visible = false
		end

		handle.iconBoxStroke.Color = if isReady then GW2.GoldStroke elseif claimed then GW2.GreenBg else GW2.SteelDark

		local mainCat, mainKey = resolveDayMainIcon(dayInfo, dayNum)
		local iconSig = mainCat .. ":" .. mainKey
		if handle.lastIconKey ~= iconSig then
			handle.lastIconKey = iconSig
			for _, child in ipairs(handle.mainIconHost:GetChildren()) do
				child:Destroy()
			end
			UISkinHelper.CreateIcon(mainCat, mainKey, {
				name = "MainIcon",
				size = UDim2.fromScale(1, 1),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 27,
				parent = handle.mainIconHost,
			})
		end

		if hasSeed then
			local effRarity = if seedRarity ~= "" then seedRarity else "Rare"
			if handle.lastRarityKey ~= effRarity then
				handle.lastRarityKey = effRarity
				for _, child in ipairs(handle.rarityHost:GetChildren()) do
					child:Destroy()
				end
				createRarityDiamondSafe(UISkinHelper, effRarity, {
					name = "SeedRarity",
					size = UDim2.fromScale(1, 1),
					position = UDim2.fromScale(0.5, 0.5),
					anchorPoint = Vector2.new(0.5, 0.5),
					zIndex = 29,
					parent = handle.rarityHost,
				})
			end
			handle.rarityHost.Visible = true
		else
			handle.rarityHost.Visible = false
		end

		-- BAS : montant principal contrasté + bonus secondaire compact
		local primaryText = "Bonus spécial"
		local primaryColor = GW2.TextPrimary
		local extraParts: { string } = {}

		if hasSeed then
			primaryText = if seedRarity ~= "" then ("Graine " .. seedRarity) else "Graine Bonus"
			primaryColor = if isReady then GW2.TextOnGold else GW2.CyanText
			if rewardCash > 0 then
				table.insert(extraParts, string.format("+%d $", rewardCash))
			end
			if rewardOrganParts > 0 then
				table.insert(extraParts, string.format("+%d Org.", rewardOrganParts))
			end
			if rewardFert > 0 then
				table.insert(extraParts, string.format("+%d Engr.", rewardFert))
			end
		elseif rewardCash > 0 then
			primaryText = string.format("+%d $", rewardCash)
			primaryColor = if isReady then GW2.TextOnGold else GW2.GoldText
			if rewardOrganParts > 0 then
				table.insert(extraParts, string.format("+%d Org.", rewardOrganParts))
			end
			if rewardFert > 0 then
				table.insert(extraParts, string.format("+%d Engr.", rewardFert))
			end
		elseif rewardOrganParts > 0 then
			primaryText = string.format("+%d Organes", rewardOrganParts)
			primaryColor = if isReady then GW2.TextOnGold else GW2.TextPrimary
			if rewardFert > 0 then
				table.insert(extraParts, string.format("+%d Engr.", rewardFert))
			end
		elseif rewardFert > 0 then
			primaryText = string.format("+%d Engrais", rewardFert)
			primaryColor = if isReady then GW2.TextOnGold else GW2.GreenText
		end

		if claimed then
			primaryColor = GW2.TextMuted
		end

		handle.mainAmountLbl.TextColor3 = primaryColor
		handle.mainAmountLbl.Text = primaryText

		if #extraParts > 0 then
			handle.subLbl.Visible = true
			handle.subLbl.TextColor3 = if isReady
				then GW2.TextOnGold
				elseif claimed then GW2.TextMuted
				else GW2.TextSecondary
			handle.subLbl.Text = table.concat(extraParts, " • ")
		else
			handle.subLbl.Visible = false
		end
	end

	-- Rafraîchit en place l'onglet Connexion 7 jours sans détruire les 7 cartes
	local function refreshLoginTab(retentionState: { [string]: any }?)
		local cal = if retentionState and typeof(retentionState.loginCalendar) == "table"
			then retentionState.loginCalendar
			else nil

		updateLoginResetLabel()

		local streakCount = if cal then math.max(0, math.floor(tonumber(cal.streakCount) or 0)) else 0
		local nextDayIndex = if cal then math.clamp(math.floor(tonumber(cal.nextDayIndex) or 1), 1, 7) else 1
		local canClaim = (cal ~= nil and cal.canClaim == true)
		local claimedToday = (cal ~= nil and cal.claimedToday == true)

		LoginStreakLabel.Text = string.format("Série en cours : %d / 7 jours", streakCount)

		local days = if cal and typeof(cal.days) == "table" then cal.days else nil
		local hasDays = (typeof(days) == "table" and #days > 0)
		LoginEmptyLabel.Visible = not hasDays

		local usedCount = 0
		if hasDays and days then
			for idx, dayInfo in ipairs(days) do
				if typeof(dayInfo) == "table" then
					usedCount += 1
					local handle = getOrCreateDayCardHandle(usedCount)
					patchDayCard(handle, dayInfo, idx, canClaim)
				end
			end
		end
		for idx, handle in pairs(dayCardHandles) do
			if idx > usedCount then
				handle.card.Visible = false
			end
		end

		if canClaim then
			ClaimLoginHandle.button.Active = true
			ClaimLoginHandle.setStyle("Green", string.format("Réclamer Jour %d", nextDayIndex))
		elseif claimedToday then
			ClaimLoginHandle.button.Active = false
			ClaimLoginHandle.setStyle("Muted", "Réclamé aujourd'hui (Reviens demain !)", GW2.GreenText)
		else
			ClaimLoginHandle.button.Active = false
			ClaimLoginHandle.setStyle("Muted", "En attente du serveur...", GW2.TextMuted)
		end
	end

	-- Met à jour l'onglet Récolte Hors-Ligne
	local function refreshOfflineTab(retentionState: { [string]: any }?)
		local off = if retentionState and typeof(retentionState.offlineHarvest) == "table"
			then retentionState.offlineHarvest
			else nil

		local awaySeconds = if off then math.max(0, math.floor(tonumber(off.awaySeconds) or 0)) else 0
		local cashGain = if off then math.max(0, math.floor(tonumber(off.cash) or 0)) else 0
		local partsGain = if off then math.max(0, math.floor(tonumber(off.organParts) or 0)) else 0
		local canClaim = (off ~= nil and off.canClaim == true)

		local maxAway = 28800 -- 8h par défaut
		if typeof(ctx.GameConfig) == "table" and typeof(ctx.GameConfig.OFFLINE_HARVEST_CONFIG) == "table" then
			maxAway = math.max(60, tonumber(ctx.GameConfig.OFFLINE_HARVEST_CONFIG.MAX_AWAY_SECONDS) or 28800)
		end

		local ratio = math.clamp(awaySeconds / maxAway, 0, 1)
		local pct = math.floor(ratio * 100 + 0.5)

		OfflineTimeValue.Text = string.format("%s (plafond max 8h)", formatDuration(awaySeconds))
		OfflineBarFill.Size = UDim2.fromScale(ratio, 1)
		OfflineBarText.Text = string.format("Plafond de stockage : %d%% (max 8h)", pct)

		OfflineCashGainLabel.Text = string.format("+%d $", cashGain)
		local partWord = if partsGain > 1 then "Pièces d'Organes" else "Pièce d'Organe"
		OfflinePartsGainLabel.Text = string.format("+%d %s", partsGain, partWord)

		local army = if off and typeof(off.armySummary) == "table" then off.armySummary else nil
		local totalPlants = if army then math.max(0, math.floor(tonumber(army.totalPlants) or 0)) else 0
		local hybridCount = if army then math.max(0, math.floor(tonumber(army.hybridCount) or 0)) else 0
		local bonusMult = if army then math.max(1.0, tonumber(army.bonusMult) or 1.0) else 1.0
		local headlineText = if army
				and type(army.headlineText) == "string"
				and army.headlineText ~= ""
			then army.headlineText
			elseif totalPlants > 0 then string.format(
				"Tes %d plantes (dont %d hybrides) ont boosté ta récolte ×%.2f !",
				totalPlants,
				hybridCount,
				bonusMult
			)
			else "Parcelle vide : plancher de sécurité actif. Pose des plantes pour booster ton gain !"

		OfflineArmyStatsLabel.Text = string.format(
			"🌱 Plantes : %d   •   🧬 Hybrides : %d   •   ⚡ Bonus : ×%.2f",
			totalPlants,
			hybridCount,
			bonusMult
		)
		OfflineArmyHeadlineLabel.Text = headlineText

		if canClaim then
			ClaimOfflineHandle.button.Active = true
			ClaimOfflineHandle.setStyle("Green", "Récupérer la récolte")
		else
			ClaimOfflineHandle.button.Active = true
			ClaimOfflineHandle.setStyle("Muted", "Reviens après 2+ min hors-ligne", GW2.TextMuted)
		end
	end

	-- Met à jour le bouton double-clic Rebirth (`Gold` prêt, `Danger` confirmation, `Muted` indisponible/max)
	local function updateRebirthButtonVisual(rebirthData: { [string]: any }?)
		local rCount = if rebirthData then math.max(0, math.floor(tonumber(rebirthData.rebirthCount) or 0)) else 0
		local maxR = if rebirthData then math.max(1, math.floor(tonumber(rebirthData.maxRebirth) or 10)) else 10
		local canRebirth = (rebirthData ~= nil and rebirthData.canRebirth == true)

		if rCount >= maxR then
			rebirthConfirmDeadline = 0
			RebirthActionHandle.button.Active = false
			RebirthActionHandle.setStyle("Muted", "Rebirth Maximum Atteint", GW2.GoldText)
			return
		end

		if not canRebirth then
			rebirthConfirmDeadline = 0
			RebirthActionHandle.button.Active = true
			RebirthActionHandle.setStyle("Muted", "Prérequis incomplets pour Rebirth", GW2.TextMuted)
		elseif os.clock() < rebirthConfirmDeadline then
			RebirthActionHandle.button.Active = true
			RebirthActionHandle.setStyle("Danger", "CONFIRMER REBIRTH ?")
		else
			RebirthActionHandle.button.Active = true
			RebirthActionHandle.setStyle("Gold", "Lancer Rebirth")
		end
	end

	-- Met à jour l'onglet Prestige (Rebirth)
	local function refreshRebirthTab(retentionState: { [string]: any }?)
		local rb = if retentionState and typeof(retentionState.rebirth) == "table" then retentionState.rebirth else nil

		local st = ctx.GetState() or {}
		local rCount = if rb
			then math.max(0, math.floor(tonumber(rb.rebirthCount) or 0))
			else math.max(0, math.floor(tonumber(st.rebirthCount) or 0))
		local maxR = if rb then math.max(1, math.floor(tonumber(rb.maxRebirth) or 10)) else 10
		local curCashMult = if rb then (tonumber(rb.currentCashMult) or 1) else (tonumber(st.rebirthMultiplier) or 1)
		local curLuckPct = if rb then math.floor((tonumber(rb.currentLuckBonus) or 0) * 100 + 0.5) else 0
		local curSlots = if rb
			then math.floor(tonumber(rb.currentMaxCustomSeeds) or tonumber(st.maxCustomSeeds) or 12)
			else math.floor(tonumber(st.maxCustomSeeds) or 12)

		RebirthRankTitle.Text = string.format("Rebirth %d / %d", rCount, maxR)
		RebirthCurrentBonusLabel.Text = string.format(
			"Bonus actifs : %s Cash • +%d%% Chance • %d Slots graines custom",
			formatMultiplier(curCashMult),
			curLuckPct,
			curSlots
		)

		if rCount >= maxR then
			RebirthNextBonusLabel.Text = "Palier Prestige maximal atteint !"
			RebirthNextBonusLabel.TextColor3 = GW2.GoldText
			RebirthPartsRewardRow.Visible = false
		else
			local nextCashMult = if rb
				then (tonumber(rb.nextCashMult) or (curCashMult + 0.25))
				else (curCashMult + 0.25)
			local nextLuckPct = if rb
				then math.floor((tonumber(rb.nextLuckBonus) or 0.05) * 100 + 0.5)
				else (curLuckPct + 5)
			local nextSlots = if rb
				then math.floor(tonumber(rb.nextMaxCustomSeeds) or (curSlots + 2))
				else (curSlots + 2)
			local rewardParts = if rb then math.max(0, math.floor(tonumber(rb.rewardOrganParts) or 4)) else 4
			RebirthNextBonusLabel.Text = string.format(
				"Palier suivant : %s Cash • +%d%% Chance • %d Slots graines custom",
				formatMultiplier(nextCashMult),
				nextLuckPct,
				nextSlots
			)
			RebirthNextBonusLabel.TextColor3 = GW2.GreenText
			RebirthPartsRewardLabel.Text = string.format("Bonus immédiat : +%d Pièces d'Organes", rewardParts)
			RebirthPartsRewardRow.Visible = true
		end

		local reqTier = if rb then math.max(1, math.floor(tonumber(rb.reqParcelTier) or 5)) else 5
		local curTier = if rb
			then math.max(1, math.floor(tonumber(rb.currentParcelTier) or 1))
			else math.max(1, math.floor(tonumber(st.parcelTier) or 1))
		local tierOk = curTier >= reqTier

		local reqWave = if rb then math.max(1, math.floor(tonumber(rb.reqBestWave) or 5)) else 5
		local curWave = if rb
			then math.max(0, math.floor(tonumber(rb.currentBestWave) or 0))
			else math.max(0, math.floor(tonumber(st.bestWave) or 0))
		local waveOk = curWave >= reqWave

		RebirthReqParcelLabel.Text =
			string.format("%s Parcelle %d / %d", if tierOk then "[OK]" else "[NON]", curTier, reqTier)
		RebirthReqParcelLabel.TextColor3 = if tierOk then GW2.GreenText else GW2.RedText

		RebirthReqWaveLabel.Text =
			string.format("%s Meilleure Vague %d / %d", if waveOk then "[OK]" else "[NON]", curWave, reqWave)
		RebirthReqWaveLabel.TextColor3 = if waveOk then GW2.GreenText else GW2.RedText

		updateRebirthButtonVisual(rb)
	end

	-- Met à jour le timer UTC (uniquement sur nouveau payload serveur `retention`) et la pastille HUD
	local function syncRetentionMetadata(retentionState: { [string]: any }?)
		local readyCount = if retentionState then tonumber(retentionState.readyCount) or 0 else 0
		updateBadge(readyCount)
		if retentionState and retentionState ~= lastRetentionRef then
			lastRetentionRef = retentionState
			local cal = if typeof(retentionState.loginCalendar) == "table" then retentionState.loginCalendar else nil
			if cal and typeof(cal.secondsUntilReset) == "number" then
				resetDeadlineClock = os.clock() + math.max(0, cal.secondsUntilReset)
			end
		elseif retentionState == nil then
			lastRetentionRef = nil
		end
	end

	-- Rafraîchit uniquement l'onglet actif si le panneau est ouvert, et marque les onglets cachés dirty
	local function refreshActiveRetentionTab(retentionState: { [string]: any }?)
		if activeTab == "Login" then
			refreshLoginTab(retentionState)
			dirtyTabs.Login = false
		elseif activeTab == "Offline" then
			refreshOfflineTab(retentionState)
			dirtyTabs.Offline = false
		else
			refreshRebirthTab(retentionState)
			dirtyTabs.Rebirth = false
		end
	end

	-- Rafraîchit le panneau Rétention (en-tête + onglet actif uniquement, onglets cachés en lazy refresh)
	local function refreshRetentionPanel()
		local st = ctx.GetState() or {}
		local retentionState = if typeof(st.retention) == "table" then st.retention else nil
		syncRetentionMetadata(retentionState)

		dirtyTabs.Login = true
		dirtyTabs.Offline = true
		dirtyTabs.Rebirth = true

		if not RetentionPanel.Visible then
			return
		end

		updateTabsVisuals()
		updateHeaderBalance(st.cash, st.organParts, st.rebirthCount)
		refreshActiveRetentionTab(retentionState)
	end

	-- Normalise un nom d'onglet et bascule vers l'onglet demandé (rafraîchissement paresseux si dirty)
	local function switchTab(tabName: string)
		local lower = string.lower(tostring(tabName))
		if lower == "offline" or lower == "hors-ligne" then
			activeTab = "Offline"
		elseif lower == "rebirth" or lower == "prestige" then
			activeTab = "Rebirth"
		else
			activeTab = "Login"
		end
		rebirthConfirmDeadline = 0
		updateTabsVisuals()
		if RetentionPanel.Visible and dirtyTabs[activeTab] then
			local st = ctx.GetState() or {}
			local retentionState = if typeof(st.retention) == "table" then st.retention else nil
			updateHeaderBalance(st.cash, st.organParts, st.rebirthCount)
			refreshActiveRetentionTab(retentionState)
		end
	end

	-- Mise à jour légère de trésorerie : plaques d'en-tête + bouton Rebirth uniquement si l'onglet Prestige est actif
	local function updateCashOnly(cashArg: number?, organPartsArg: number?, rebirthCountArg: number?)
		updateHeaderBalance(cashArg, organPartsArg, rebirthCountArg)
		if RetentionPanel.Visible and activeTab == "Rebirth" then
			local st = ctx.GetState() or {}
			local ret = if typeof(st.retention) == "table" then st.retention else nil
			local rb = if ret and typeof(ret.rebirth) == "table" then ret.rebirth else nil
			updateRebirthButtonVisual(rb)
		end
	end

	-- Ouvre ou ferme le panneau avec exclusivité modale via ctx.CloseAllPanels()
	local function setOpen(open: boolean)
		if open then
			if not RetentionPanel.Visible then
				ctx.CloseAllPanels()
			end
			RetentionPanel.Visible = true
			refreshRetentionPanel()
		else
			rebirthConfirmDeadline = 0
			RetentionPanel.Visible = false
		end
	end

	local function toggle()
		setOpen(not RetentionPanel.Visible)
	end

	-- Initialisation visuelle des onglets et boutons
	updateTabsVisuals()
	ClaimLoginHandle.setStyle("Green", "Réclamer Jour 1")
	ClaimOfflineHandle.setStyle("Green", "Récupérer la récolte")
	RebirthActionHandle.setStyle("Gold", "Lancer Rebirth")

	-- ========================================================================
	-- SECTION 5 : CONNEXIONS DES BOUTONS & MINUTERIE UTC (GÉRÉES PAR TROVE)
	-- ========================================================================
	trove:Connect(RetentionPanel:GetPropertyChangedSignal("Visible"), function()
		if not RetentionPanel.Visible and rebirthConfirmDeadline > 0 then
			rebirthConfirmDeadline = 0
			local st = ctx.GetState() or {}
			local ret = if typeof(st.retention) == "table" then st.retention else nil
			local rb = if ret and typeof(ret.rebirth) == "table" then ret.rebirth else nil
			updateRebirthButtonVisual(rb)
		end
	end)

	trove:Connect(RetentionCloseBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		ctx.CloseAllPanels()
	end)

	trove:Connect(TabLoginHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		switchTab("Login")
	end)

	trove:Connect(TabOfflineHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		switchTab("Offline")
	end)

	trove:Connect(TabRebirthHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		switchTab("Rebirth")
	end)

	trove:Connect(ClaimLoginHandle.button.MouseButton1Click, function()
		local st = ctx.GetState() or {}
		local ret = if typeof(st.retention) == "table" then st.retention else nil
		local cal = if ret and typeof(ret.loginCalendar) == "table" then ret.loginCalendar else nil
		if not cal then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Synchronisation serveur en cours...", COLORS.AccentBlue, 1.8)
			return
		end
		if cal.canClaim ~= true then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Récompense déjà réclamée pour aujourd'hui !", COLORS.AccentGreen, 1.8)
			return
		end
		AudioManager.PlayUI("Click")
		if ClaimDailyLoginRemote then
			ClaimDailyLoginRemote:FireServer()
		else
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Remote ClaimDailyLogin introuvable.", COLORS.AccentRed, 1.8)
		end
	end)

	trove:Connect(ClaimOfflineHandle.button.MouseButton1Click, function()
		local st = ctx.GetState() or {}
		local ret = if typeof(st.retention) == "table" then st.retention else nil
		local off = if ret and typeof(ret.offlineHarvest) == "table" then ret.offlineHarvest else nil
		if not off or off.canClaim ~= true then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Reviens après 2+ min hors-ligne pour accumuler une récolte !", COLORS.AccentBlue, 2.2)
			return
		end
		AudioManager.PlayUI("Click")
		if ClaimOfflineHarvestRemote then
			ClaimOfflineHarvestRemote:FireServer()
		else
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Remote ClaimOfflineHarvest introuvable.", COLORS.AccentRed, 1.8)
		end
	end)

	trove:Connect(RebirthActionHandle.button.MouseButton1Click, function()
		local st = ctx.GetState() or {}
		local ret = if typeof(st.retention) == "table" then st.retention else nil
		local rb = if ret and typeof(ret.rebirth) == "table" then ret.rebirth else nil
		if not rb then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Synchronisation des données Prestige en cours...", COLORS.AccentBlue, 1.8)
			return
		end

		local rCount = math.max(0, math.floor(tonumber(rb.rebirthCount) or 0))
		local maxR = math.max(1, math.floor(tonumber(rb.maxRebirth) or 10))
		if rCount >= maxR then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Tu as déjà atteint le Rebirth maximum !", COLORS.AccentGold, 2.0)
			return
		end

		if rb.canRebirth ~= true then
			AudioManager.PlayUI("Error")
			local reqTier = math.max(1, math.floor(tonumber(rb.reqParcelTier) or 5))
			local curTier = math.max(1, math.floor(tonumber(rb.currentParcelTier) or 1))
			local reqWave = math.max(1, math.floor(tonumber(rb.reqBestWave) or 5))
			local curWave = math.max(0, math.floor(tonumber(rb.currentBestWave) or 0))
			ctx.ShowToast(
				string.format("Prérequis : Parcelle %d/%d et Vague %d/%d", curTier, reqTier, curWave, reqWave),
				COLORS.AccentOrange,
				2.4
			)
			return
		end

		-- Sécurité double-clic : 1er clic arme la confirmation (`Danger`) pendant 4 secondes
		local now = os.clock()
		if now >= rebirthConfirmDeadline then
			AudioManager.PlayUI("Click")
			rebirthConfirmDeadline = now + 4.0
			rebirthConfirmSeq += 1
			local seq = rebirthConfirmSeq
			updateRebirthButtonVisual(rb)
			ctx.ShowToast("Clique encore pour confirmer le Rebirth !", COLORS.AccentOrange, 2.2)
			task.delay(4.05, function()
				if rebirthConfirmSeq == seq and os.clock() >= rebirthConfirmDeadline then
					rebirthConfirmDeadline = 0
					local curSt = ctx.GetState() or {}
					local curRet = if typeof(curSt.retention) == "table" then curSt.retention else nil
					local curRb = if curRet and typeof(curRet.rebirth) == "table" then curRet.rebirth else nil
					updateRebirthButtonVisual(curRb)
				end
			end)
			return
		end

		-- 2e clic dans la fenêtre de 4s : envoi au serveur
		AudioManager.PlayUI("Click")
		rebirthConfirmDeadline = 0
		updateRebirthButtonVisual(rb)
		if TriggerRebirthRemote then
			TriggerRebirthRemote:FireServer()
		else
			ctx.ShowToast("Remote TriggerRebirth introuvable.", COLORS.AccentRed, 1.8)
		end
	end)

	-- Boucle légère pour maintenir le compte à rebours UTC à jour tant que le panneau est ouvert
	trove:Add(task.spawn(function()
		while RetentionPanel.Parent do
			task.wait(10)
			if RetentionPanel.Visible and activeTab == "Login" then
				updateLoginResetLabel()
			end
		end
	end))

	return {
		Panel = RetentionPanel,
		SetOpen = setOpen,
		Toggle = toggle,
		Refresh = refreshRetentionPanel,
		SwitchTab = switchTab,
		UpdateCash = updateCashOnly,
	}
end

return RetentionUI
