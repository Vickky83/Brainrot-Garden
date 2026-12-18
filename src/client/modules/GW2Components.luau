--!strict
--[[
	================================================================================
	GW2Components.luau — Composants & Palette Partagés « GW2 Moderne 2026 »
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise la palette de couleurs « GW2 Moderne 2026 » (acier-menthe riveté,
	    bleu-ardoise profond mat, jaune-or actif, vert jardin CTA — zéro fond blanc)
	    ainsi que les couleurs secondaires (contours de boutons, losanges de rareté).
	  - Factorise les briques UI répétées dans les 11 écrans client :
	      * résolution sécurisée de la palette (`GetPalette`),
	      * contours contextuels de texte & contraintes lisibles mobile/PC
	        (`AddTextStroke`, `AddTextConstraint`),
	      * labels dédiés sur boutons (`AttachButtonLabel`, `SyncButtonTextContrast`,
	        `ApplyButtonVariant`, `CreateVariantButton`),
	      * constructeurs réutilisables (`CreateSteelPanel`, `CreateInsetFrame`,
	        `CreateActionButton`, `CreateCloseButton`, `CreateBadge`,
	        `CreateResourcePlaque`, `CreateRarityDiamond`).
	  - Reste 100 % compatible avec `UIThemeAssets.USE_SKIN_ASSETS = true / false`
	    et `UISkinHelper`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local DefaultUIThemeAssets = require(SharedFolder:WaitForChild("UIThemeAssets")) :: any
local DefaultUISkinHelper = require(script.Parent:WaitForChild("UISkinHelper")) :: any

export type GW2Palette = {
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

export type GW2ButtonVariant = "Slate" | "Gold" | "Green" | "Red" | "Danger" | "Muted"

export type ActionButtonHandle = {
	button: TextButton,
	label: TextLabel,
	stroke: UIStroke,
	setVariant: (variant: GW2ButtonVariant, newText: string?) -> (),
}

export type VariantButtonHandle = {
	button: TextButton,
	label: TextLabel,
	stroke: UIStroke,
	coinIcon: Frame?,
	setStyle: (variant: GW2ButtonVariant, text: string, showCoin: boolean?, textColorOverride: Color3?) -> (),
}

export type BadgeHandle = {
	frame: Frame,
	label: TextLabel,
	stroke: UIStroke?,
}

local GW2Components = {}

-- Palette de secours officielle « GW2 Moderne 2026 » (identique à UIThemeAssets.GW2_COLORS)
GW2Components.FALLBACK_PALETTE = {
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
} :: GW2Palette

-- Encres & teintes d'appoint partagées entre cartes ardoise / or / boutons CTA
GW2Components.SLOT_SLATE_TINT = Color3.fromRGB(190, 204, 218)
GW2Components.GOLD_CARD_BODY_INK = Color3.fromRGB(68, 42, 14)
GW2Components.GOLD_CARD_BADGE_INK = Color3.fromRGB(112, 54, 4)
GW2Components.GOLD_CARD_GREEN_INK = Color3.fromRGB(18, 94, 34)
GW2Components.GOLD_CARD_CYAN_INK = Color3.fromRGB(16, 72, 108)
GW2Components.COLOR_GREEN_STROKE = Color3.fromRGB(16, 64, 24)
GW2Components.WHITE_TEXT = Color3.fromRGB(255, 255, 255)

-- Contours de texte harmonisés par variante de bouton GW2 (aucun contour sur Gold)
GW2Components.BUTTON_STROKE_COLORS = {
	Green = Color3.fromRGB(16, 62, 22),
	Slate = Color3.fromRGB(18, 30, 42),
	Muted = Color3.fromRGB(18, 30, 42),
	Red = Color3.fromRGB(84, 18, 22),
	Danger = Color3.fromRGB(84, 18, 22),
} :: { [string]: Color3 }

-- Couleurs canoniques des losanges de rareté (fallback si UISkinHelper.CreateRarityDiamond absent)
GW2Components.RARITY_DIAMOND_COLORS = {
	Commun = Color3.fromRGB(154, 168, 194),
	Rare = Color3.fromRGB(64, 156, 255),
	Epique = Color3.fromRGB(178, 86, 255),
	Legendaire = Color3.fromRGB(255, 194, 42),
	Mythique = Color3.fromRGB(58, 238, 255),
	Brainrot = Color3.fromRGB(255, 58, 214),
} :: { [string]: Color3 }

-- Retourne la palette officielle depuis `UIThemeAssets.GW2_COLORS` avec repli automatique
function GW2Components.GetPalette(uiThemeAssets: any?): GW2Palette
	local src = uiThemeAssets or DefaultUIThemeAssets
	if typeof(src) == "table" and typeof(src.GW2_COLORS) == "table" then
		return src.GW2_COLORS :: GW2Palette
	end
	return GW2Components.FALLBACK_PALETTE
end

-- Ajoute une contrainte de taille texte bornée (lisibilité mobile 800x360 et PC 1920x1080)
function GW2Components.AddTextConstraint(label: GuiObject, minSize: number, maxSize: number): UITextSizeConstraint
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = minSize
	constraint.MaxTextSize = maxSize
	constraint.Parent = label
	return constraint
end

-- Ajoute un contour contextuel net autour d'un texte (jamais ApplyStrokeMode.Border)
function GW2Components.AddTextStroke(
	label: GuiObject,
	color: Color3?,
	thickness: number?,
	transparency: number?,
	name: string?
): UIStroke
	local stroke = Instance.new("UIStroke")
	if name and name ~= "" then
		stroke.Name = name
	end
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Color = color or GW2Components.FALLBACK_PALETTE.InkOutline
	stroke.Thickness = thickness or 1.5
	stroke.Transparency = if transparency ~= nil then transparency else 0.16
	stroke.Parent = label
	return stroke
end

-- Crée un label enfant dédié (`ButtonLabel`) dans un TextButton (`btn.Text = ""`) pour éviter
-- les artefacts de contour sur la variante dorée (`TextOnGold`).
function GW2Components.AttachButtonLabel(
	btn: TextButton,
	text: string,
	minSize: number,
	maxSize: number,
	zIndex: number,
	palette: GW2Palette?,
	sizeScale: UDim2?,
	strokeThickness: number?
): (TextLabel, UIStroke)
	local gw2 = palette or GW2Components.GetPalette()
	btn.Text = ""
	local lbl = Instance.new("TextLabel")
	lbl.Name = "ButtonLabel"
	lbl.BackgroundTransparency = 1
	lbl.BorderSizePixel = 0
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Position = UDim2.fromScale(0.5, 0.5)
	lbl.Size = sizeScale or UDim2.fromScale(0.90, 0.74)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextColor3 = gw2.TextPrimary
	lbl.Text = text
	lbl.Active = false
	lbl.Selectable = false
	lbl.ZIndex = zIndex
	lbl.Parent = btn
	GW2Components.AddTextConstraint(lbl, minSize, maxSize)
	local stroke = GW2Components.AddTextStroke(lbl, gw2.InkOutline, strokeThickness or 1.5, 0.16)
	return lbl, stroke
end

-- Synchronise la couleur du texte et du miroir `__UISkinText` d'un bouton selon sa variante GW2
function GW2Components.SyncButtonTextContrast(btn: GuiObject, variant: string, palette: GW2Palette?)
	local gw2 = palette or GW2Components.GetPalette()
	local isGold = (variant == "Gold")
	local isMuted = (variant == "Muted")
	local textColor = if isGold
		then gw2.TextOnGold
		elseif isMuted then gw2.TextSecondary
		elseif variant == "Slate" then gw2.TextPrimary
		else GW2Components.WHITE_TEXT

	if btn:IsA("TextButton") or btn:IsA("TextLabel") then
		btn.TextColor3 = textColor
	end

	local mirror = btn:FindFirstChild("__UISkinText")
	if mirror and mirror:IsA("TextLabel") then
		mirror.TextColor3 = textColor
		local stroke = mirror:FindFirstChildOfClass("UIStroke")
		if stroke then
			if isGold then
				-- Règle GW2 : aucun contour noir sur les boutons/onglets dorés
				stroke.Enabled = false
			else
				stroke.Enabled = true
				stroke.Color = GW2Components.BUTTON_STROKE_COLORS[variant] or gw2.InkOutline
				stroke.Thickness = if variant == "Slate" or isMuted then 1.3 else 1.7
				stroke.Transparency = if variant == "Slate" or isMuted then 0.25 else 0.14
			end
		end
	end
end

-- Applique une variante visuelle GW2 (`Slate`, `Gold`, `Green`, `Red`, `Danger`, `Muted`) sur un bouton + label dédié
function GW2Components.ApplyButtonVariant(
	btn: TextButton,
	label: TextLabel,
	stroke: UIStroke,
	variant: GW2ButtonVariant,
	skinHelper: any?,
	palette: GW2Palette?,
	sliceScale: number?
)
	local gw2 = palette or GW2Components.GetPalette()
	local skin = skinHelper or DefaultUISkinHelper
	local skinVariant = if variant == "Muted" then "Slate" else variant
	skin.ApplyButtonSkin(btn, skinVariant, {
		sliceScale = sliceScale or 0.36,
	})
	if variant == "Gold" then
		label.TextColor3 = gw2.TextOnGold
		stroke.Transparency = 1
	elseif variant == "Green" then
		label.TextColor3 = gw2.TextPrimary
		stroke.Color = GW2Components.COLOR_GREEN_STROKE
		stroke.Transparency = 0.14
	elseif variant == "Red" or variant == "Danger" then
		label.TextColor3 = gw2.TextPrimary
		stroke.Color = GW2Components.BUTTON_STROKE_COLORS.Red
		stroke.Transparency = 0.14
	elseif variant == "Muted" then
		label.TextColor3 = gw2.TextMuted
		stroke.Color = gw2.InkOutline
		stroke.Transparency = 0.45
	else
		label.TextColor3 = gw2.TextPrimary
		stroke.Color = gw2.InkOutline
		stroke.Transparency = 0.18
	end
end

-- Construit un cadre modal principal acier-menthe riveté (`Panel_GW2_Steel`, zéro fond blanc)
function GW2Components.CreateSteelPanel(opts: {
	name: string,
	size: UDim2,
	position: UDim2?,
	anchorPoint: Vector2?,
	zIndex: number?,
	visible: boolean?,
	sliceScale: number?,
	minSize: Vector2?,
	maxSize: Vector2?,
	attachLeaves: boolean?,
	skinHelper: any?,
	palette: GW2Palette?,
	parent: Instance?,
}): Frame
	local gw2 = opts.palette or GW2Components.GetPalette()
	local skin = opts.skinHelper or DefaultUISkinHelper
	local zIndex = opts.zIndex or 20

	local panel = Instance.new("Frame")
	panel.Name = opts.name
	panel.AnchorPoint = opts.anchorPoint or Vector2.new(0.5, 0.5)
	panel.Position = opts.position or UDim2.fromScale(0.5, 0.5)
	panel.Size = opts.size
	panel.BackgroundColor3 = gw2.SlatePanel
	panel.BackgroundTransparency = 1
	panel.BorderSizePixel = 0
	panel.Visible = if opts.visible ~= nil then opts.visible else false
	panel.ZIndex = zIndex
	if opts.parent then
		panel.Parent = opts.parent
	end

	skin.ApplyPanelSkin(panel, {
		sliceScale = opts.sliceScale or 0.50,
		fallbackColor = gw2.SlatePanel,
		fallbackStroke = gw2.SteelMid,
	})

	if opts.attachLeaves then
		skin.AttachCornerLeaves(panel, {
			position = UDim2.fromOffset(8, -2),
			size = UDim2.fromOffset(36, 36),
			zIndex = zIndex + 1,
		})
	end

	if opts.minSize or opts.maxSize then
		local constraint = Instance.new("UISizeConstraint")
		if opts.minSize then
			constraint.MinSize = opts.minSize
		end
		if opts.maxSize then
			constraint.MaxSize = opts.maxSize
		end
		constraint.Parent = panel
	end

	return panel
end

-- Construit un conteneur interne sombre ardoise (`Panel_GW2_Inset`)
function GW2Components.CreateInsetFrame(opts: {
	name: string,
	size: UDim2,
	position: UDim2?,
	anchorPoint: Vector2?,
	zIndex: number?,
	sliceScale: number?,
	skinHelper: any?,
	palette: GW2Palette?,
	parent: Instance?,
}): Frame
	local gw2 = opts.palette or GW2Components.GetPalette()
	local skin = opts.skinHelper or DefaultUISkinHelper

	local frame = Instance.new("Frame")
	frame.Name = opts.name
	frame.AnchorPoint = opts.anchorPoint or Vector2.new(0, 0)
	frame.Position = opts.position or UDim2.fromScale(0, 0)
	frame.Size = opts.size
	frame.BackgroundColor3 = gw2.SlateDeep
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	frame.ZIndex = opts.zIndex or 21
	if opts.parent then
		frame.Parent = opts.parent
	end

	if type(skin.ApplyInsetSkin) == "function" then
		skin.ApplyInsetSkin(frame, {
			sliceScale = opts.sliceScale or 0.36,
			fallbackColor = gw2.SlateDeep,
			fallbackStroke = gw2.SteelDark,
		})
	end

	return frame
end

-- Construit un bouton d'action GW2 réutilisable (avec label dédié & bascule de variante live)
function GW2Components.CreateActionButton(opts: {
	name: string,
	text: string,
	variant: GW2ButtonVariant?,
	size: UDim2,
	position: UDim2?,
	anchorPoint: Vector2?,
	zIndex: number?,
	minTextSize: number?,
	maxTextSize: number?,
	sliceScale: number?,
	layoutOrder: number?,
	skinHelper: any?,
	palette: GW2Palette?,
	parent: Instance?,
}): ActionButtonHandle
	local gw2 = opts.palette or GW2Components.GetPalette()
	local skin = opts.skinHelper or DefaultUISkinHelper
	local zIndex = opts.zIndex or 22

	local btn = Instance.new("TextButton")
	btn.Name = opts.name
	btn.AnchorPoint = opts.anchorPoint or Vector2.new(0, 0)
	btn.Position = opts.position or UDim2.fromScale(0, 0)
	btn.Size = opts.size
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.ZIndex = zIndex
	if opts.layoutOrder ~= nil then
		btn.LayoutOrder = opts.layoutOrder
	end
	if opts.parent then
		btn.Parent = opts.parent
	end

	local label, stroke =
		GW2Components.AttachButtonLabel(btn, opts.text, opts.minTextSize or 11, opts.maxTextSize or 18, zIndex + 2, gw2)

	local function setVariant(nextVariant: GW2ButtonVariant, newText: string?)
		if newText ~= nil then
			label.Text = newText
		end
		GW2Components.ApplyButtonVariant(btn, label, stroke, nextVariant, skin, gw2, opts.sliceScale)
	end

	setVariant(opts.variant or "Slate")

	return {
		button = btn,
		label = label,
		stroke = stroke,
		setVariant = setVariant,
	}
end

-- Construit un bouton de fermeture rouge `X` conforme GW2 (strictement à l'intérieur du cadre)
function GW2Components.CreateCloseButton(opts: {
	name: string?,
	size: UDim2?,
	position: UDim2?,
	anchorPoint: Vector2?,
	zIndex: number?,
	skinHelper: any?,
	palette: GW2Palette?,
	parent: Instance?,
}): TextButton
	local gw2 = opts.palette or GW2Components.GetPalette()
	local skin = opts.skinHelper or DefaultUISkinHelper

	local btn = Instance.new("TextButton")
	btn.Name = opts.name or "CloseBtn"
	btn.AnchorPoint = opts.anchorPoint or Vector2.new(1, 0.5)
	btn.Position = opts.position or UDim2.new(1, -12, 0.5, 0)
	btn.Size = opts.size or UDim2.fromOffset(38, 38)
	btn.BackgroundColor3 = gw2.RedBg
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = "X"
	btn.Font = Enum.Font.GothamBlack
	btn.TextColor3 = gw2.TextPrimary
	btn.TextScaled = true
	btn.ZIndex = opts.zIndex or 24
	if opts.parent then
		btn.Parent = opts.parent
	end

	GW2Components.AddTextConstraint(btn, 12, 20)
	if type(skin.ApplyCloseButtonSkin) == "function" then
		skin.ApplyCloseButtonSkin(btn)
	else
		skin.ApplyButtonSkin(btn, "Red", { sliceScale = 0.28 })
	end

	return btn
end

-- Construit un badge compact GW2 (pilule ardoise/or/vert avec texte contraint)
function GW2Components.CreateBadge(opts: {
	name: string,
	text: string,
	size: UDim2,
	position: UDim2?,
	anchorPoint: Vector2?,
	bgColor: Color3?,
	textColor: Color3?,
	strokeColor: Color3?,
	cornerRadius: number?,
	minTextSize: number?,
	maxTextSize: number?,
	zIndex: number?,
	layoutOrder: number?,
	palette: GW2Palette?,
	parent: Instance?,
}): BadgeHandle
	local gw2 = opts.palette or GW2Components.GetPalette()
	local zIndex = opts.zIndex or 22

	local frame = Instance.new("Frame")
	frame.Name = opts.name
	frame.AnchorPoint = opts.anchorPoint or Vector2.new(0, 0)
	frame.Position = opts.position or UDim2.fromScale(0, 0)
	frame.Size = opts.size
	frame.BackgroundColor3 = opts.bgColor or gw2.SlateCard
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	if opts.layoutOrder ~= nil then
		frame.LayoutOrder = opts.layoutOrder
	end
	if opts.parent then
		frame.Parent = opts.parent
	end

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, opts.cornerRadius or 8)
	corner.Parent = frame

	local frameStroke: UIStroke? = nil
	if opts.strokeColor then
		local s = Instance.new("UIStroke")
		s.Color = opts.strokeColor
		s.Thickness = 1.5
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = frame
		frameStroke = s
	end

	local label = Instance.new("TextLabel")
	label.Name = "BadgeLabel"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = opts.textColor or gw2.TextPrimary
	label.Text = opts.text
	label.ZIndex = zIndex + 1
	label.Parent = frame
	GW2Components.AddTextConstraint(label, opts.minTextSize or 9, opts.maxTextSize or 14)

	return {
		frame = frame,
		label = label,
		stroke = frameStroke,
	}
end

-- Crée une plaque ressource sombre `ApplyInsetSkin` (`TextTruncate.None` garanti, utilisée par ShopUI & RetentionUI)
function GW2Components.CreateResourcePlaque(
	skinHelper: any,
	uiHelpers: any,
	parent: Instance,
	name: string,
	order: number,
	iconCategory: string,
	iconKey: string,
	initialText: string,
	textColor: Color3,
	baseZIndex: number,
	opts: {
		minWidth: number?,
		iconSize: number?,
		padRight: number?,
		padLeft: number?,
	}?
): (TextLabel, UIPadding, Frame)
	local skin = skinHelper or DefaultUISkinHelper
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
	minSize.MinSize = Vector2.new(if opts and opts.minWidth then opts.minWidth else 68, 34)
	minSize.Parent = plaque

	skin.ApplyInsetSkin(plaque, {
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
	local pad = uiHelpers.addPadding(
		content,
		0,
		if opts and opts.padRight then opts.padRight else 10,
		0,
		if opts and opts.padLeft then opts.padLeft else 8
	)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 5)
	layout.Parent = content

	local iconPx = if opts and opts.iconSize then opts.iconSize else 20
	local icon = skin.CreateIcon(iconCategory, iconKey, {
		name = "Icon",
		size = UDim2.fromOffset(iconPx, iconPx),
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

-- Crée un bouton GW2 avec `Content` interne et cache anti-redessin (utilisé par ShopUI & RetentionUI)
function GW2Components.CreateVariantButton(
	skinHelper: any,
	palette: GW2Palette?,
	opts: {
		name: string,
		parent: Instance,
		size: UDim2,
		position: UDim2?,
		anchorPoint: Vector2?,
		layoutOrder: number?,
		zIndex: number,
		textSize: number?,
		withCoinIcon: boolean?,
	}
): VariantButtonHandle
	local skin = skinHelper or DefaultUISkinHelper
	local gw2 = palette or GW2Components.GetPalette()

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

	-- Conteneur interne dédié au contenu (jamais de layout/padding direct sur `btn` habillé)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = (opts.withCoinIcon == true)
	content.Active = false
	content.Selectable = false
	content.ZIndex = opts.zIndex + 2
	content.Parent = btn

	local coinIcon: Frame? = nil
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextSize = opts.textSize or 13
	label.TextColor3 = gw2.TextPrimary
	label.Text = ""
	label.Active = false
	label.Selectable = false
	label.ZIndex = opts.zIndex + 3

	if opts.withCoinIcon then
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.Padding = UDim.new(0, 5)
		layout.Parent = content

		coinIcon = skin.CreateIcon("Hud", "BrainCash", {
			name = "CoinIcon",
			size = UDim2.fromOffset(18, 18),
			layoutOrder = 1,
			zIndex = opts.zIndex + 3,
			parent = content,
		})

		label.LayoutOrder = 2
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromScale(0, 0.86)
		label.TextTruncate = Enum.TextTruncate.None
		label.Parent = content
	else
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.Size = UDim2.new(1, -12, 0.86, 0)
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Parent = content
	end

	local stroke = GW2Components.AddTextStroke(label, gw2.InkOutline, 1.5, 0.24)
	local lastVariant: GW2ButtonVariant? = nil
	local lastText: string? = nil
	local lastShowCoin: boolean? = nil
	local lastColor: Color3? = nil

	local function setStyle(variant: GW2ButtonVariant, text: string, showCoin: boolean?, textColorOverride: Color3?): ()
		if lastText ~= text then
			lastText = text
			label.Text = text
		end
		local coinFlag = (showCoin == true)
		if coinIcon and lastShowCoin ~= coinFlag then
			lastShowCoin = coinFlag
			coinIcon.Visible = coinFlag
		end
		if lastVariant == variant and lastColor == textColorOverride then
			return
		end
		lastVariant = variant
		lastColor = textColorOverride

		if variant == "Gold" then
			skin.ApplyButtonSkin(btn, "Gold", { sliceScale = 0.36 })
			label.TextColor3 = textColorOverride or gw2.TextOnGold
			stroke.Enabled = false
		elseif variant == "Muted" then
			skin.ApplyButtonSkin(btn, "Muted", { sliceScale = 0.36, enableHoverFeedback = false })
			label.TextColor3 = textColorOverride or gw2.TextMuted
			stroke.Enabled = false
		elseif variant == "Slate" then
			skin.ApplyButtonSkin(btn, "Slate", { sliceScale = 0.36 })
			label.TextColor3 = textColorOverride or gw2.TextPrimary
			stroke.Enabled = false
		else
			skin.ApplyButtonSkin(btn, variant, { sliceScale = 0.36 })
			label.TextColor3 = textColorOverride or gw2.TextPrimary
			stroke.Enabled = true
		end
	end

	return {
		button = btn,
		label = label,
		stroke = stroke,
		coinIcon = coinIcon,
		setStyle = setStyle,
	}
end

-- Crée un losange de rareté avec repli propre si `skinHelper.CreateRarityDiamond` n'est pas fourni
function GW2Components.CreateRarityDiamond(
	skinHelper: any?,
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
	local skin = skinHelper or DefaultUISkinHelper
	if typeof(skin) == "table" and type(skin.CreateRarityDiamond) == "function" then
		local frame = skin.CreateRarityDiamond(rarity, opts)
		if opts.layoutOrder ~= nil then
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
	if opts.layoutOrder ~= nil then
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
	diamond.BackgroundColor3 = GW2Components.RARITY_DIAMOND_COLORS[rarity] or GW2Components.RARITY_DIAMOND_COLORS.Commun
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

return GW2Components
