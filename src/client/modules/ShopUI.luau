--!strict
--[[
	============================================================================
	ShopUI.luau — Panneau Boutique « PvZ Garden Warfare Moderne 2026 »
	============================================================================
	Rôle de ce module client (Mobile-first & Habillage Débranchable) :
	1. Afficher la Boutique sur la charte sombre acier-menthe / ardoise mat GW2 :
	   - Cadre principal `Panel_GW2_Steel` (`ApplyPanelSkin`, `sliceScale = 0.50`),
	     borné dans l'écran (`0.84 × 0.80`, `Max 900×600`, `Min 320×300`) avec une
	     touche discrète de feuilles PvZ (`AttachCornerLeaves`) en haut-gauche.
	   - Ruban titre `Header_GW2_Slate` centré en haut (`Y = -6`) : `"BOUTIQUE"`.
	   - Bouton fermer `38×38` encastré à l'intérieur du coin haut-droit
	     (`UDim2.new(1, -14, 0, 12)`), `ApplyButtonSkin("RedClose")`, texte `"X"`.
	   - Barre sous-en-tête unique (`40 px`, `Y = 46`, marges `X = 20`) alignant :
	     * À gauche : plaques sombres `ApplyInsetSkin` (`BrainCash` & `OrganParts`,
	       `TextTruncate.None`).
	     * À droite sur le même axe Y : onglets `Stock Tournant` / `Permanent`
	       (`"Gold"` actif avec `TextOnGold` sans stroke, `"Slate"` inactif).
	2. Onglet 1 « Stock Tournant » dans une cuve `ApplyInsetSkin` (`Y = 94` à
	   `Height - 16`, marges `X = 20`) :
	   - Ligne d'info réassort (`GW2.GoldText`) + Engrais (`GW2.TextSecondary`).
	   - Grille `UIGridLayout` (3 colonnes sur PC, 2 colonnes sur mobile `< 680 px`)
	     de cartes sombres `ApplySlotSkin(card, isMythic)` (`Slot_GW2_Slate` normal,
	     `Slot_GW2_Gold` vitrine Mythique) avec fenêtre portrait `SlateDeep` (`68×68`),
	     mini-bannière Thème Lot 4, badges élément/rareté et bouton prix aligné
	     (`"Green"` / `"Muted"`). Vérification dynamique du solde au clic préservée.
	3. Onglet 2 « Permanent » : même esthétique ardoise/acier/vert/or (Extension
	   Parcelle, Outils Arrosoir/Engrais, grille des 6 Plantes Permanentes).
	4. Cycle de vie 100 % nettoyé par `Trove` et strictement sans layout/padding
	   direct sur les conteneurs habillés par `UISkinHelper` (`Content` interne).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local UIThemeAssets: any = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultSkinHelper: any = (require :: any)(script.Parent:WaitForChild("UISkinHelper"))
local AudioManager: any = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type ShopUIContext = {
	ScreenGui: ScreenGui,
	GameConfig: any,
	GeneticsSystem: any,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? }?,
	GetState: () -> any,
	CloseAllPanels: () -> (),
	ShowToast: (message: string, accentColor: Color3?, duration: number?) -> (),
}

type GW2ButtonVariant = "Green" | "Slate" | "Gold" | "Danger" | "Muted"

type GW2ButtonHandle = {
	button: TextButton,
	label: TextLabel,
	stroke: UIStroke,
	coinIcon: Frame?,
	setStyle: (variant: GW2ButtonVariant, text: string, showCoin: boolean?, textColorOverride: Color3?) -> (),
}

local ShopUI = {}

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

-- Couleurs de secours pour le losange rareté si le helper avancé n'est pas chargé
local RARITY_DIAMOND_COLORS: { [string]: Color3 } = {
	Commun = Color3.fromRGB(154, 168, 194),
	Rare = Color3.fromRGB(64, 156, 255),
	Epique = Color3.fromRGB(178, 86, 255),
	Legendaire = Color3.fromRGB(255, 194, 42),
	Mythique = Color3.fromRGB(58, 238, 255),
	Brainrot = Color3.fromRGB(255, 58, 214),
}

-- Ordre canonique des raretés pour le tri du catalogue Permanent (21 plantes)
local RARITY_SORT_RANK: { [string]: number } = {
	Commun = 1,
	Rare = 2,
	Epique = 3,
	["Épique"] = 3,
	Legendaire = 4,
	["Légendaire"] = 4,
	Mythique = 5,
	Brainrot = 6,
}

-- Dérive dynamiquement la rareté d'une plante permanente depuis sa config `GameConfig.PLANTS`
local function resolvePermanentPlantRarity(def: { [string]: any }?, computedRarity: string?): string
	if type(computedRarity) == "string" and computedRarity ~= "" then
		return computedRarity
	end
	if typeof(def) == "table" then
		if type(def.rarity) == "string" and def.rarity ~= "" then
			return def.rarity
		end
		if (tonumber(def.requiresRebirth) or 0) > 0 then
			return "Brainrot"
		end
		local unlockCost = tonumber(def.unlockCost or def.price or def.shopPrice) or 0
		if unlockCost >= 1500 then
			return "Legendaire"
		elseif unlockCost >= 450 then
			return "Epique"
		elseif unlockCost >= 150 then
			return "Rare"
		end
	end
	return "Commun"
end

-- Normalise une chaîne pour une recherche insensible à la casse et aux accents courants
local function normalizeSearchText(raw: string): string
	local s = string.lower(raw)
	s = string.gsub(s, "[éèêë]", "e")
	s = string.gsub(s, "[àâä]", "a")
	s = string.gsub(s, "[îï]", "i")
	s = string.gsub(s, "[ôö]", "o")
	s = string.gsub(s, "[ùûü]", "u")
	s = string.gsub(s, "ç", "c")
	return s
end

-- Nettoie les préfixes emojis envoyés par le serveur pour éviter les doublons avec les PNG
local LEADING_EMOJI_PREFIXES = {
	"✨ ",
	"🎁 ",
	"⚙️ ",
	"👑 ",
	"🌱 ",
	"🧬 ",
	"🌟 ",
	"🚿 ",
	"🌻 ",
	"🥥 ",
	"🌵 ",
	"🍄 ",
	"💣 ",
	"\u{1FAD8} ",
}

local function stripLeadingEmojiPrefix(rawText: string): string
	local text = rawText
	for _ = 1, 2 do
		local changed = false
		for _, prefix in ipairs(LEADING_EMOJI_PREFIXES) do
			if string.sub(text, 1, #prefix) == prefix then
				text = string.sub(text, #prefix + 1)
				changed = true
				break
			end
		end
		if not changed then
			break
		end
	end
	return text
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
		zIndex: number?,
		parent: Instance?,
	}
): Frame
	if type(skinHelper.CreateRarityDiamond) == "function" then
		return skinHelper.CreateRarityDiamond(rarity, opts)
	end

	local container = Instance.new("Frame")
	container.Name = opts.name or ("RarityDiamond_" .. rarity)
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Size = opts.size or UDim2.fromOffset(16, 16)
	container.Position = opts.position or UDim2.fromScale(0.5, 0.5)
	container.AnchorPoint = opts.anchorPoint or Vector2.new(0.5, 0.5)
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

-- Crée un badge rond d'élément avec garde douce
local function createElementCircleSafe(
	skinHelper: any,
	themeAssets: any,
	elementId: string?,
	opts: {
		name: string?,
		size: UDim2?,
		position: UDim2?,
		anchorPoint: Vector2?,
		zIndex: number?,
		parent: Instance?,
	}
): Frame?
	if type(elementId) ~= "string" or elementId == "" or elementId == "Neutre" then
		return nil
	end
	if type(skinHelper.CreateElementCircle) == "function" then
		return skinHelper.CreateElementCircle(elementId, opts)
	end
	local spec = if type(themeAssets.GetIconSpec) == "function"
		then themeAssets.GetIconSpec("Elements", elementId)
		else nil
	if not spec then
		return nil
	end

	local circle = Instance.new("Frame")
	circle.Name = opts.name or ("ElemCircle_" .. elementId)
	circle.Size = opts.size or UDim2.fromOffset(22, 22)
	circle.Position = opts.position or UDim2.fromScale(0.5, 0.5)
	circle.AnchorPoint = opts.anchorPoint or Vector2.new(0.5, 0.5)
	circle.BackgroundColor3 = Color3.fromRGB(24, 37, 51)
	circle.BackgroundTransparency = 0.08
	circle.BorderSizePixel = 0
	circle.ZIndex = opts.zIndex or 28

	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = circle

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 999)
	corner.Parent = circle

	local stroke = Instance.new("UIStroke")
	stroke.Color = spec.fallbackColor or Color3.fromRGB(244, 249, 255)
	stroke.Thickness = 1.6
	stroke.Parent = circle

	skinHelper.CreateIcon("Elements", elementId, {
		size = UDim2.fromScale(0.78, 0.78),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		zIndex = circle.ZIndex + 1,
		parent = circle,
	})

	if opts.parent then
		circle.Parent = opts.parent
	end
	return circle
end

-- Vérifie si une catégorie correspond à une bannière de Thème Lot 4 connue
local function isValidThemeCategory(themeAssets: any, categoryId: string?): boolean
	if type(categoryId) ~= "string" or categoryId == "" then
		return false
	end
	if type(themeAssets.GetThemeSpec) == "function" then
		return themeAssets.GetThemeSpec(categoryId) ~= nil
	end
	return false
end

-- Crée une plaque ressource sombre `ApplyInsetSkin` (jamais de troncature sur les chiffres)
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
): TextLabel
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
	minSize.MinSize = Vector2.new(68, 34)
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
	UIHelpers.addPadding(content, 0, 10, 0, 8)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 5)
	layout.Parent = content

	skinHelper.CreateIcon(iconCategory, iconKey, {
		name = "Icon",
		size = UDim2.fromOffset(20, 20),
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

	return valueLbl
end

-- Crée un bouton GW2 avec `Content` interne (respecte strictement les rôles Green / Gold / Slate / Muted)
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
		withCoinIcon: boolean?,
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

	-- Conteneur interne dédié au contenu (jamais de layout direct sur `btn` habillé)
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.Size = UDim2.fromScale(1, 1)
	content.BackgroundTransparency = 1
	content.ClipsDescendants = true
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
	label.TextColor3 = GW2.TextPrimary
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

		coinIcon = skinHelper.CreateIcon("Hud", "BrainCash", {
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

	local stroke = addTextOutline(label, GW2.InkOutline, 1.5, 0.25)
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
			-- Variantes actives ("Green" / "Danger") : texte blanc net sur fond saturé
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
		coinIcon = coinIcon,
		setStyle = setStyle,
	}
end

-- Ajuste dynamiquement la grille (3 colonnes sur PC, 2 colonnes sur mobile < 680 px)
local function bindResponsiveGridColumns(
	trove: any,
	screenGui: ScreenGui,
	host: GuiObject,
	grid: UIGridLayout,
	cardHeightDesktop: number,
	cardHeightMobile: number
): ()
	local function updateColumns()
		local screenWidth = screenGui.AbsoluteSize.X
		local hostWidth = host.AbsoluteSize.X
		local isMobile = (screenWidth > 0 and screenWidth < 680)
			or (screenWidth <= 0 and hostWidth > 0 and hostWidth < 510)
		if isMobile then
			grid.CellSize = UDim2.new(0.5, -5, 0, cardHeightMobile)
		else
			grid.CellSize = UDim2.new(0.333, -7, 0, cardHeightDesktop)
		end
	end
	updateColumns()
	trove:Connect(screenGui:GetPropertyChangedSignal("AbsoluteSize"), updateColumns)
	trove:Connect(host:GetPropertyChangedSignal("AbsoluteSize"), updateColumns)
end

function ShopUI.Init(ctx: ShopUIContext)
	local ScreenGui = ctx.ScreenGui
	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper: any = ctx.UISkinHelper or DefaultSkinHelper
	local ThemeAssets: any = ctx.UIThemeAssets or UIThemeAssets
	local COLORS = UIHelpers.COLORS
	local GW2: { [string]: Color3 } = ThemeAssets.GW2_COLORS or DEFAULT_GW2_COLORS
	local Remotes = ctx.Remotes or {}

	local BuyParcelTierRemote = Remotes.BuyParcelTier
	local UnlockPlantRemote = Remotes.UnlockPlant
	local BuyShopOfferRemote = Remotes.BuyShopOffer

	-- Gestionnaire Trove pour garantir zéro fuite de connexions ou de tâches
	local trove = Trove.new()

	-- ============================================================================
	-- PANNEAU PRINCIPAL BOUTIQUE (`Panel_GW2_Steel`, borné dans l'écran)
	-- ============================================================================

	local ShopPanel = Instance.new("Frame")
	ShopPanel.Name = "ShopPanel"
	ShopPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	ShopPanel.Position = UDim2.fromScale(0.5, 0.52)
	ShopPanel.Size = UDim2.fromScale(0.84, 0.80)
	ShopPanel.BackgroundColor3 = GW2.SlatePanel
	ShopPanel.BackgroundTransparency = 0
	ShopPanel.BorderSizePixel = 0
	ShopPanel.ClipsDescendants = false
	ShopPanel.Visible = false
	ShopPanel.ZIndex = 20
	ShopPanel.Parent = ScreenGui

	trove:AttachToInstance(ShopPanel)

	UISkinHelper.ApplyPanelSkin(ShopPanel, {
		sliceScale = 0.50,
	})

	-- Touche organique discrète de feuilles PvZ en haut-gauche du cadre métallique
	if type(UISkinHelper.AttachCornerLeaves) == "function" then
		UISkinHelper.AttachCornerLeaves(ShopPanel, {
			name = "ShopCornerLeaves",
			position = UDim2.fromOffset(10, -4),
			size = UDim2.fromOffset(42, 42),
			rotation = -14,
			zIndex = 19,
		})
	end

	local ShopSizeConstraint = Instance.new("UISizeConstraint")
	ShopSizeConstraint.MaxSize = Vector2.new(900, 600)
	ShopSizeConstraint.MinSize = Vector2.new(320, 300)
	ShopSizeConstraint.Parent = ShopPanel

	-- ============================================================================
	-- RUBAN TITRE ARDOISE RIVETÉ (`Header_GW2_Slate`) CENTRÉ EN HAUT (Y = -6)
	-- ============================================================================

	local ShopHeaderRibbon = Instance.new("Frame")
	ShopHeaderRibbon.Name = "ShopHeader"
	ShopHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0.5)
	ShopHeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
	ShopHeaderRibbon.Size = UDim2.new(0.40, 0, 0, 48)
	ShopHeaderRibbon.BackgroundTransparency = 1
	ShopHeaderRibbon.BorderSizePixel = 0
	ShopHeaderRibbon.ZIndex = 29
	ShopHeaderRibbon.Parent = ShopPanel

	local RibbonConstraint = Instance.new("UISizeConstraint")
	RibbonConstraint.MinSize = Vector2.new(186, 42)
	RibbonConstraint.MaxSize = Vector2.new(310, 50)
	RibbonConstraint.Parent = ShopHeaderRibbon

	UISkinHelper.ApplyHeaderSkin(ShopHeaderRibbon, {
		sliceScale = 0.45,
	})

	local RibbonContent = Instance.new("Frame")
	RibbonContent.Name = "Content"
	RibbonContent.Size = UDim2.fromScale(1, 1)
	RibbonContent.BackgroundTransparency = 1
	RibbonContent.ZIndex = 30
	RibbonContent.Parent = ShopHeaderRibbon

	local RibbonLayout = Instance.new("UIListLayout")
	RibbonLayout.FillDirection = Enum.FillDirection.Horizontal
	RibbonLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RibbonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	RibbonLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	RibbonLayout.Padding = UDim.new(0, 8)
	RibbonLayout.Parent = RibbonContent

	UISkinHelper.CreateIcon("Hud", "Boutique", {
		name = "ShopHeaderIcon",
		size = UDim2.fromOffset(24, 24),
		layoutOrder = 1,
		zIndex = 31,
		parent = RibbonContent,
	})

	local ShopTitle = Instance.new("TextLabel")
	ShopTitle.Name = "ShopTitle"
	ShopTitle.LayoutOrder = 2
	ShopTitle.BackgroundTransparency = 1
	ShopTitle.AutomaticSize = Enum.AutomaticSize.X
	ShopTitle.Size = UDim2.fromScale(0, 0.85)
	ShopTitle.Font = Enum.Font.GothamBlack
	ShopTitle.TextSize = 20
	ShopTitle.TextColor3 = GW2.TextPrimary
	ShopTitle.Text = "BOUTIQUE"
	ShopTitle.ZIndex = 31
	ShopTitle.Parent = RibbonContent
	addTextOutline(ShopTitle, GW2.InkOutline, 1.8, 0.15)

	-- ============================================================================
	-- BOUTON FERMER (`38×38`) ENCASTRÉ À L'INTÉRIEUR DU COIN HAUT-DROIT
	-- ============================================================================

	local ShopCloseBtn = Instance.new("TextButton")
	ShopCloseBtn.Name = "CloseButton"
	ShopCloseBtn.AnchorPoint = Vector2.new(1, 0)
	ShopCloseBtn.Position = UDim2.new(1, -14, 0, 12)
	ShopCloseBtn.Size = UDim2.fromOffset(38, 38)
	ShopCloseBtn.BackgroundColor3 = GW2.RedBg
	ShopCloseBtn.BorderSizePixel = 0
	ShopCloseBtn.Font = Enum.Font.GothamBlack
	ShopCloseBtn.TextSize = 18
	ShopCloseBtn.TextColor3 = GW2.TextPrimary
	ShopCloseBtn.Text = "X"
	ShopCloseBtn.ZIndex = 31
	ShopCloseBtn.Parent = ShopPanel
	UISkinHelper.ApplyButtonSkin(ShopCloseBtn, "RedClose")

	-- ============================================================================
	-- BARRE SOUS-EN-TÊTE UNIQUE ALIGNÉE (`40 px`, `Y = 46`, marges `X = 20`)
	-- Gauche : plaques sombres BrainCash & OrganParts | Droite : onglets alignés
	-- ============================================================================

	local SubHeaderBar = Instance.new("Frame")
	SubHeaderBar.Name = "SubHeaderBar"
	SubHeaderBar.Position = UDim2.fromOffset(20, 46)
	SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
	SubHeaderBar.BackgroundTransparency = 1
	SubHeaderBar.ZIndex = 22
	SubHeaderBar.Parent = ShopPanel

	local HeaderResourcesRow = Instance.new("Frame")
	HeaderResourcesRow.Name = "HeaderResourcesRow"
	HeaderResourcesRow.BackgroundTransparency = 1
	HeaderResourcesRow.AnchorPoint = Vector2.new(0, 0.5)
	HeaderResourcesRow.Position = UDim2.fromScale(0, 0.5)
	HeaderResourcesRow.AutomaticSize = Enum.AutomaticSize.X
	HeaderResourcesRow.Size = UDim2.fromOffset(0, 36)
	HeaderResourcesRow.ZIndex = 23
	HeaderResourcesRow.Parent = SubHeaderBar

	local HeaderResLayout = Instance.new("UIListLayout")
	HeaderResLayout.FillDirection = Enum.FillDirection.Horizontal
	HeaderResLayout.SortOrder = Enum.SortOrder.LayoutOrder
	HeaderResLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	HeaderResLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	HeaderResLayout.Padding = UDim.new(0, 8)
	HeaderResLayout.Parent = HeaderResourcesRow

	local ShopCashValue = createGW2ResourcePlaque(
		UISkinHelper,
		UIHelpers,
		HeaderResourcesRow,
		"CashPlaque",
		1,
		"Hud",
		"BrainCash",
		"80 $",
		GW2.GoldText,
		23
	)

	local ShopPartsValue = createGW2ResourcePlaque(
		UISkinHelper,
		UIHelpers,
		HeaderResourcesRow,
		"OrganPartsPlaque",
		2,
		"Hud",
		"OrganParts",
		"0",
		GW2.TextPrimary,
		23
	)

	local activeShopTab: "Rotating" | "Permanent" = "Rotating"
	local dirtyTabs: { Rotating: boolean, Permanent: boolean } = {
		Rotating = true,
		Permanent = true,
	}
	local shopLocalRestockDeadline: number? = nil
	local nextTierToBuy: number? = nil
	local cachedParcelPrice: number? = nil
	local cachedWaterPrice: number = 120
	local cachedFertPrice: number = 60
	local cachedOwnsWateringCan: boolean = false

	local ShopTabBar = Instance.new("Frame")
	ShopTabBar.Name = "ShopTabBar"
	ShopTabBar.AnchorPoint = Vector2.new(1, 0.5)
	ShopTabBar.Position = UDim2.fromScale(1, 0.5)
	ShopTabBar.AutomaticSize = Enum.AutomaticSize.X
	ShopTabBar.Size = UDim2.fromOffset(0, 36)
	ShopTabBar.BackgroundTransparency = 1
	ShopTabBar.ZIndex = 23
	ShopTabBar.Parent = SubHeaderBar

	local ShopTabLayout = Instance.new("UIListLayout")
	ShopTabLayout.FillDirection = Enum.FillDirection.Horizontal
	ShopTabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ShopTabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	ShopTabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ShopTabLayout.Padding = UDim.new(0, 8)
	ShopTabLayout.Parent = ShopTabBar

	local TabShopRotatingHandle = createGW2Button(UISkinHelper, GW2, {
		name = "TabShopRotatingBtn",
		parent = ShopTabBar,
		size = UDim2.fromOffset(146, 36),
		layoutOrder = 1,
		zIndex = 24,
		textSize = 13,
	})

	local TabShopPermanentHandle = createGW2Button(UISkinHelper, GW2, {
		name = "TabShopPermanentBtn",
		parent = ShopTabBar,
		size = UDim2.fromOffset(132, 36),
		layoutOrder = 2,
		zIndex = 24,
		textSize = 13,
	})

	-- ============================================================================
	-- CUVE CONTENU SOMBRE (`ApplyInsetSkin`, `Y = 94` à `Height - 16`, marges `X = 20`)
	-- ============================================================================

	local ContentTub = Instance.new("Frame")
	ContentTub.Name = "ContentTub"
	ContentTub.Position = UDim2.fromOffset(20, 94)
	ContentTub.Size = UDim2.new(1, -40, 1, -110)
	ContentTub.BackgroundColor3 = GW2.SlateDeep
	ContentTub.BorderSizePixel = 0
	ContentTub.ZIndex = 21
	ContentTub.Parent = ShopPanel
	UISkinHelper.ApplyInsetSkin(ContentTub, {
		sliceScale = 0.45,
	})

	-- Adapte proprement la largeur des onglets sur écrans compacts et compacte la fenêtre sur `800×360`
	local function updateShopResponsiveLayout()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local guiH = ScreenGui.AbsoluteSize.Y
		local isCompactViewport = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)

		if isCompactViewport then
			ShopPanel.Position = UDim2.fromScale(0.5, 0.5)
			ShopPanel.Size = UDim2.fromScale(0.95, 0.96)
			ShopSizeConstraint.MinSize = Vector2.new(300, 268)
			ShopHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0)
			ShopHeaderRibbon.Position = UDim2.new(0.5, 0, 0, 2)
			ShopHeaderRibbon.Size = UDim2.new(0.40, 0, 0, 28)
			RibbonConstraint.MinSize = Vector2.new(140, 26)
			ShopCloseBtn.Size = UDim2.fromOffset(26, 26)
			ShopCloseBtn.Position = UDim2.new(1, -12, 0, 6)
			SubHeaderBar.Position = UDim2.fromOffset(12, 32)
			SubHeaderBar.Size = UDim2.new(1, -24, 0, 28)
			ContentTub.Position = UDim2.fromOffset(12, 64)
			ContentTub.Size = UDim2.new(1, -24, 1, -72)
		else
			ShopPanel.Position = UDim2.fromScale(0.5, 0.52)
			ShopPanel.Size = UDim2.fromScale(0.84, 0.80)
			ShopSizeConstraint.MinSize = Vector2.new(320, 300)
			ShopHeaderRibbon.AnchorPoint = Vector2.new(0.5, 0.5)
			ShopHeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
			ShopHeaderRibbon.Size = UDim2.new(0.40, 0, 0, 48)
			RibbonConstraint.MinSize = Vector2.new(186, 42)
			ShopCloseBtn.Size = UDim2.fromOffset(38, 38)
			ShopCloseBtn.Position = UDim2.new(1, -14, 0, 12)
			SubHeaderBar.Position = UDim2.fromOffset(20, 46)
			SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
			ContentTub.Position = UDim2.fromOffset(20, 94)
			ContentTub.Size = UDim2.new(1, -40, 1, -110)
		end

		local barWidth = SubHeaderBar.AbsoluteSize.X
		if barWidth > 0 and barWidth < 460 then
			TabShopRotatingHandle.button.Size = UDim2.fromOffset(102, if isCompactViewport then 26 else 34)
			TabShopPermanentHandle.button.Size = UDim2.fromOffset(88, if isCompactViewport then 26 else 34)
			TabShopRotatingHandle.label.TextSize = 11
			TabShopPermanentHandle.label.TextSize = 11
			ShopTabLayout.Padding = UDim.new(0, 5)
			HeaderResLayout.Padding = UDim.new(0, 5)
		elseif barWidth > 0 and barWidth < 600 then
			TabShopRotatingHandle.button.Size = UDim2.fromOffset(128, if isCompactViewport then 26 else 36)
			TabShopPermanentHandle.button.Size = UDim2.fromOffset(112, if isCompactViewport then 26 else 36)
			TabShopRotatingHandle.label.TextSize = 12
			TabShopPermanentHandle.label.TextSize = 12
			ShopTabLayout.Padding = UDim.new(0, 6)
			HeaderResLayout.Padding = UDim.new(0, 6)
		else
			TabShopRotatingHandle.button.Size = UDim2.fromOffset(152, if isCompactViewport then 26 else 36)
			TabShopPermanentHandle.button.Size = UDim2.fromOffset(136, if isCompactViewport then 26 else 36)
			TabShopRotatingHandle.label.TextSize = 13
			TabShopPermanentHandle.label.TextSize = 13
			ShopTabLayout.Padding = UDim.new(0, 8)
			HeaderResLayout.Padding = UDim.new(0, 8)
		end
	end
	updateShopResponsiveLayout()
	trove:Connect(SubHeaderBar:GetPropertyChangedSignal("AbsoluteSize"), updateShopResponsiveLayout)
	trove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateShopResponsiveLayout)
	local camInit = Workspace.CurrentCamera
	if camInit then
		trove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateShopResponsiveLayout)
	end

	-- Conteneur interne paddé (jamais de UIPadding direct sur `ContentTub` habillé)
	local TubContent = Instance.new("Frame")
	TubContent.Name = "Content"
	TubContent.Size = UDim2.fromScale(1, 1)
	TubContent.BackgroundTransparency = 1
	TubContent.ClipsDescendants = true
	TubContent.ZIndex = 22
	TubContent.Parent = ContentTub
	UIHelpers.addPadding(TubContent, 10, 12, 10, 12)

	-- ============================================================================
	-- ONGLET 1 : STOCK TOURNANT (GRILLE VISUELLE SOMBRE ARDOISE ALIGNÉE)
	-- ============================================================================

	local RotatingShopContainer = Instance.new("Frame")
	RotatingShopContainer.Name = "RotatingShopContainer"
	RotatingShopContainer.Size = UDim2.fromScale(1, 1)
	RotatingShopContainer.BackgroundTransparency = 1
	RotatingShopContainer.Visible = true
	RotatingShopContainer.ZIndex = 22
	RotatingShopContainer.Parent = TubContent

	local RotatingHeader = Instance.new("Frame")
	RotatingHeader.Name = "RotatingHeader"
	RotatingHeader.Size = UDim2.new(1, 0, 0, 26)
	RotatingHeader.BackgroundTransparency = 1
	RotatingHeader.ZIndex = 23
	RotatingHeader.Parent = RotatingShopContainer

	local ShopRestockTimerLabel = Instance.new("TextLabel")
	ShopRestockTimerLabel.Name = "ShopRestockTimerLabel"
	ShopRestockTimerLabel.BackgroundTransparency = 1
	ShopRestockTimerLabel.Size = UDim2.fromScale(0.58, 1)
	ShopRestockTimerLabel.Font = Enum.Font.GothamBlack
	ShopRestockTimerLabel.TextSize = 13
	ShopRestockTimerLabel.TextXAlignment = Enum.TextXAlignment.Left
	ShopRestockTimerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	ShopRestockTimerLabel.TextColor3 = GW2.GoldText
	ShopRestockTimerLabel.Text = "Réassort dans 03:00"
	ShopRestockTimerLabel.ZIndex = 24
	ShopRestockTimerLabel.Parent = RotatingHeader

	-- Compteur Engrais à droite avec icône PNG `Icon_Tool_Engrais`
	local ShopFertRow = Instance.new("Frame")
	ShopFertRow.Name = "ShopFertRow"
	ShopFertRow.BackgroundTransparency = 1
	ShopFertRow.AnchorPoint = Vector2.new(1, 0.5)
	ShopFertRow.Position = UDim2.fromScale(1, 0.5)
	ShopFertRow.AutomaticSize = Enum.AutomaticSize.X
	ShopFertRow.Size = UDim2.fromScale(0, 1)
	ShopFertRow.ZIndex = 23
	ShopFertRow.Parent = RotatingHeader

	local ShopFertLayout = Instance.new("UIListLayout")
	ShopFertLayout.FillDirection = Enum.FillDirection.Horizontal
	ShopFertLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ShopFertLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	ShopFertLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ShopFertLayout.Padding = UDim.new(0, 5)
	ShopFertLayout.Parent = ShopFertRow

	UISkinHelper.CreateIcon("Tools", "Engrais", {
		name = "FertHeaderIcon",
		size = UDim2.fromOffset(18, 18),
		layoutOrder = 1,
		zIndex = 24,
		parent = ShopFertRow,
	})

	local ShopFertilizerLabel = Instance.new("TextLabel")
	ShopFertilizerLabel.Name = "ShopFertilizerLabel"
	ShopFertilizerLabel.LayoutOrder = 2
	ShopFertilizerLabel.BackgroundTransparency = 1
	ShopFertilizerLabel.AutomaticSize = Enum.AutomaticSize.X
	ShopFertilizerLabel.Size = UDim2.fromScale(0, 1)
	ShopFertilizerLabel.Font = Enum.Font.GothamBold
	ShopFertilizerLabel.TextSize = 13
	ShopFertilizerLabel.TextXAlignment = Enum.TextXAlignment.Right
	ShopFertilizerLabel.TextTruncate = Enum.TextTruncate.None
	ShopFertilizerLabel.TextColor3 = GW2.TextSecondary
	ShopFertilizerLabel.Text = "Engrais : 0"
	ShopFertilizerLabel.ZIndex = 24
	ShopFertilizerLabel.Parent = ShopFertRow

	local RotatingEmptyLabel = Instance.new("TextLabel")
	RotatingEmptyLabel.Name = "RotatingEmptyLabel"
	RotatingEmptyLabel.BackgroundTransparency = 1
	RotatingEmptyLabel.Position = UDim2.fromOffset(0, 32)
	RotatingEmptyLabel.Size = UDim2.new(1, 0, 1, -32)
	RotatingEmptyLabel.Font = Enum.Font.GothamBold
	RotatingEmptyLabel.TextSize = 14
	RotatingEmptyLabel.TextColor3 = GW2.TextMuted
	RotatingEmptyLabel.Text = "En attente du prochain stock du serveur..."
	RotatingEmptyLabel.Visible = false
	RotatingEmptyLabel.ZIndex = 24
	RotatingEmptyLabel.Parent = RotatingShopContainer

	local RotatingShopScroll = Instance.new("ScrollingFrame")
	RotatingShopScroll.Name = "RotatingShopScroll"
	RotatingShopScroll.Position = UDim2.fromOffset(0, 32)
	RotatingShopScroll.Size = UDim2.new(1, 0, 1, -32)
	RotatingShopScroll.BackgroundTransparency = 1
	RotatingShopScroll.BorderSizePixel = 0
	RotatingShopScroll.ScrollBarThickness = 5
	RotatingShopScroll.ScrollBarImageColor3 = GW2.SteelMid
	RotatingShopScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	RotatingShopScroll.CanvasSize = UDim2.fromOffset(0, 0)
	RotatingShopScroll.ZIndex = 23
	RotatingShopScroll.Parent = RotatingShopContainer
	UIHelpers.addPadding(RotatingShopScroll, 2, 8, 4, 2)

	local RotatingShopGrid = Instance.new("UIGridLayout")
	RotatingShopGrid.Name = "RotatingShopGrid"
	RotatingShopGrid.SortOrder = Enum.SortOrder.LayoutOrder
	RotatingShopGrid.CellPadding = UDim2.fromOffset(8, 8)
	RotatingShopGrid.CellSize = UDim2.new(0.333, -7, 0, 198)
	RotatingShopGrid.Parent = RotatingShopScroll
	bindResponsiveGridColumns(trove, ScreenGui, RotatingShopScroll, RotatingShopGrid, 198, 194)

	-- ============================================================================
	-- ONGLET 2 : PERMANENT (EXTENSION PARCELLE + OUTILS + 6 PLANTES)
	-- ============================================================================

	local PermanentShopContainer = Instance.new("Frame")
	PermanentShopContainer.Name = "PermanentShopContainer"
	PermanentShopContainer.Size = UDim2.fromScale(1, 1)
	PermanentShopContainer.BackgroundTransparency = 1
	PermanentShopContainer.Visible = false
	PermanentShopContainer.ZIndex = 22
	PermanentShopContainer.Parent = TubContent

	local PermanentShopScroll = Instance.new("ScrollingFrame")
	PermanentShopScroll.Name = "PermanentShopScroll"
	PermanentShopScroll.Size = UDim2.fromScale(1, 1)
	PermanentShopScroll.BackgroundTransparency = 1
	PermanentShopScroll.BorderSizePixel = 0
	PermanentShopScroll.ScrollBarThickness = 5
	PermanentShopScroll.ScrollBarImageColor3 = GW2.SteelMid
	PermanentShopScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	PermanentShopScroll.CanvasSize = UDim2.fromOffset(0, 0)
	PermanentShopScroll.ZIndex = 23
	PermanentShopScroll.Parent = PermanentShopContainer
	UIHelpers.addPadding(PermanentShopScroll, 2, 6, 4, 2)

	local PermanentShopLayout = Instance.new("UIListLayout")
	PermanentShopLayout.Name = "PermanentShopLayout"
	PermanentShopLayout.SortOrder = Enum.SortOrder.LayoutOrder
	PermanentShopLayout.Padding = UDim.new(0, 10)
	PermanentShopLayout.Parent = PermanentShopScroll

	-- Section 1 : Extension de Parcelle (carte sombre ardoise `Slot_GW2_Slate`)
	local ParcelSection = Instance.new("Frame")
	ParcelSection.Name = "ParcelSection"
	ParcelSection.LayoutOrder = 1
	ParcelSection.Size = UDim2.new(1, -6, 0, 94)
	ParcelSection.BackgroundColor3 = GW2.SlateCard
	ParcelSection.BorderSizePixel = 0
	ParcelSection.ZIndex = 23
	ParcelSection.Parent = PermanentShopScroll
	UISkinHelper.ApplySlotSkin(ParcelSection, false, {
		sliceScale = 0.36,
	})

	local ParcelContent = Instance.new("Frame")
	ParcelContent.Name = "Content"
	ParcelContent.Size = UDim2.fromScale(1, 1)
	ParcelContent.BackgroundTransparency = 1
	ParcelContent.ZIndex = 24
	ParcelContent.Parent = ParcelSection
	UIHelpers.addPadding(ParcelContent, 10, 14, 10, 14)

	local ParcelSectionTitle = Instance.new("TextLabel")
	ParcelSectionTitle.Name = "ParcelSectionTitle"
	ParcelSectionTitle.BackgroundTransparency = 1
	ParcelSectionTitle.Size = UDim2.new(0.60, -8, 0, 22)
	ParcelSectionTitle.Font = Enum.Font.GothamBlack
	ParcelSectionTitle.TextSize = 14
	ParcelSectionTitle.TextXAlignment = Enum.TextXAlignment.Left
	ParcelSectionTitle.TextColor3 = GW2.TextPrimary
	ParcelSectionTitle.Text = "Extensions de Parcelle"
	ParcelSectionTitle.ZIndex = 25
	ParcelSectionTitle.Parent = ParcelContent

	local ParcelInfoLabel = Instance.new("TextLabel")
	ParcelInfoLabel.Name = "ParcelInfoLabel"
	ParcelInfoLabel.BackgroundTransparency = 1
	ParcelInfoLabel.Position = UDim2.fromOffset(0, 24)
	ParcelInfoLabel.Size = UDim2.new(0.60, -8, 0, 46)
	ParcelInfoLabel.Font = Enum.Font.GothamMedium
	ParcelInfoLabel.TextSize = 12
	ParcelInfoLabel.TextWrapped = true
	ParcelInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
	ParcelInfoLabel.TextColor3 = GW2.TextSecondary
	ParcelInfoLabel.Text = "Palier actuel : 1"
	ParcelInfoLabel.ZIndex = 25
	ParcelInfoLabel.Parent = ParcelContent

	local BuyParcelHandle = createGW2Button(UISkinHelper, GW2, {
		name = "BuyParcelButton",
		parent = ParcelContent,
		anchorPoint = Vector2.new(1, 0.5),
		position = UDim2.fromScale(1, 0.5),
		size = UDim2.new(0.36, 0, 0, 40),
		zIndex = 26,
		textSize = 13,
		withCoinIcon = true,
	})

	-- Section 2 : Outils & Engrais en 2 cartes sombres côte à côte
	local ToolsShopSection = Instance.new("Frame")
	ToolsShopSection.Name = "ToolsShopSection"
	ToolsShopSection.LayoutOrder = 2
	ToolsShopSection.Size = UDim2.new(1, -6, 0, 206)
	ToolsShopSection.BackgroundTransparency = 1
	ToolsShopSection.ZIndex = 23
	ToolsShopSection.Parent = PermanentShopScroll

	local ToolsShopTitle = Instance.new("TextLabel")
	ToolsShopTitle.Name = "ToolsShopTitle"
	ToolsShopTitle.BackgroundTransparency = 1
	ToolsShopTitle.Size = UDim2.new(1, 0, 0, 22)
	ToolsShopTitle.Font = Enum.Font.GothamBlack
	ToolsShopTitle.TextSize = 14
	ToolsShopTitle.TextXAlignment = Enum.TextXAlignment.Left
	ToolsShopTitle.TextColor3 = GW2.TextPrimary
	ToolsShopTitle.Text = "Outils & Engrais"
	ToolsShopTitle.ZIndex = 24
	ToolsShopTitle.Parent = ToolsShopSection

	local ToolsGridHost = Instance.new("Frame")
	ToolsGridHost.Name = "ToolsGridHost"
	ToolsGridHost.Position = UDim2.fromOffset(0, 26)
	ToolsGridHost.Size = UDim2.new(1, 0, 0, 178)
	ToolsGridHost.BackgroundTransparency = 1
	ToolsGridHost.ZIndex = 24
	ToolsGridHost.Parent = ToolsShopSection

	local ToolsGrid = Instance.new("UIGridLayout")
	ToolsGrid.SortOrder = Enum.SortOrder.LayoutOrder
	ToolsGrid.CellPadding = UDim2.fromOffset(8, 8)
	ToolsGrid.CellSize = UDim2.new(0.5, -5, 1, 0)
	ToolsGrid.Parent = ToolsGridHost

	-- Carte Arrosoir Brainrot (`Slot_GW2_Slate`)
	local ToolCardWatering = Instance.new("Frame")
	ToolCardWatering.Name = "ToolCard_WateringCan"
	ToolCardWatering.LayoutOrder = 1
	ToolCardWatering.BackgroundColor3 = GW2.SlateCard
	ToolCardWatering.BorderSizePixel = 0
	ToolCardWatering.ZIndex = 24
	ToolCardWatering.Parent = ToolsGridHost
	UISkinHelper.ApplySlotSkin(ToolCardWatering, false, {
		sliceScale = 0.36,
	})

	local WateringContent = Instance.new("Frame")
	WateringContent.Name = "Content"
	WateringContent.Size = UDim2.fromScale(1, 1)
	WateringContent.BackgroundTransparency = 1
	WateringContent.ZIndex = 25
	WateringContent.Parent = ToolCardWatering
	UIHelpers.addPadding(WateringContent, 8, 9, 8, 9)

	local WateringTag = Instance.new("TextLabel")
	WateringTag.BackgroundTransparency = 1
	WateringTag.Size = UDim2.new(1, 0, 0, 16)
	WateringTag.Font = Enum.Font.GothamBold
	WateringTag.TextSize = 10
	WateringTag.TextColor3 = GW2.CyanText
	WateringTag.Text = "OUTIL PERMANENT • -35 % RÉCOLTE"
	WateringTag.TextTruncate = Enum.TextTruncate.AtEnd
	WateringTag.ZIndex = 26
	WateringTag.Parent = WateringContent

	local WateringIconBox = Instance.new("Frame")
	WateringIconBox.AnchorPoint = Vector2.new(0.5, 0)
	WateringIconBox.Position = UDim2.new(0.5, 0, 0, 20)
	WateringIconBox.Size = UDim2.fromOffset(74, 74)
	WateringIconBox.BackgroundColor3 = GW2.SlateDeep
	WateringIconBox.BorderSizePixel = 0
	WateringIconBox.ZIndex = 26
	WateringIconBox.Parent = WateringContent
	UIHelpers.addCorner(WateringIconBox, 8)
	UIHelpers.addStroke(WateringIconBox, GW2.SteelDark, 1.4)

	UISkinHelper.CreateIcon("Tools", "Arrosoir", {
		name = "ToolIcon",
		size = UDim2.fromOffset(64, 64),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		zIndex = 27,
		parent = WateringIconBox,
	})

	local WateringTitle = Instance.new("TextLabel")
	WateringTitle.BackgroundTransparency = 1
	WateringTitle.Position = UDim2.fromOffset(0, 98)
	WateringTitle.Size = UDim2.new(1, 0, 0, 20)
	WateringTitle.Font = Enum.Font.GothamBlack
	WateringTitle.TextSize = 13
	WateringTitle.TextTruncate = Enum.TextTruncate.AtEnd
	WateringTitle.TextColor3 = GW2.TextPrimary
	WateringTitle.Text = "Arrosoir Brainrot"
	WateringTitle.ZIndex = 26
	WateringTitle.Parent = WateringContent

	local BuyWateringCanHandle = createGW2Button(UISkinHelper, GW2, {
		name = "BuyWateringCanBtn",
		parent = WateringContent,
		anchorPoint = Vector2.new(0.5, 1),
		position = UDim2.fromScale(0.5, 1),
		size = UDim2.new(1, 0, 0, 36),
		zIndex = 27,
		textSize = 13,
		withCoinIcon = true,
	})

	-- Carte Engrais Brainrot (`Slot_GW2_Slate`)
	local ToolCardFertilizer = Instance.new("Frame")
	ToolCardFertilizer.Name = "ToolCard_Fertilizer"
	ToolCardFertilizer.LayoutOrder = 2
	ToolCardFertilizer.BackgroundColor3 = GW2.SlateCard
	ToolCardFertilizer.BorderSizePixel = 0
	ToolCardFertilizer.ZIndex = 24
	ToolCardFertilizer.Parent = ToolsGridHost
	UISkinHelper.ApplySlotSkin(ToolCardFertilizer, false, {
		sliceScale = 0.36,
	})

	local FertContent = Instance.new("Frame")
	FertContent.Name = "Content"
	FertContent.Size = UDim2.fromScale(1, 1)
	FertContent.BackgroundTransparency = 1
	FertContent.ZIndex = 25
	FertContent.Parent = ToolCardFertilizer
	UIHelpers.addPadding(FertContent, 8, 9, 8, 9)

	local FertilizerStockLbl = Instance.new("TextLabel")
	FertilizerStockLbl.Name = "FertilizerStockLabel"
	FertilizerStockLbl.BackgroundTransparency = 1
	FertilizerStockLbl.Size = UDim2.new(1, 0, 0, 16)
	FertilizerStockLbl.Font = Enum.Font.GothamBold
	FertilizerStockLbl.TextSize = 10
	FertilizerStockLbl.TextColor3 = GW2.GreenText
	FertilizerStockLbl.Text = "En stock : 0 • +25 % DORÉE"
	FertilizerStockLbl.TextTruncate = Enum.TextTruncate.AtEnd
	FertilizerStockLbl.ZIndex = 26
	FertilizerStockLbl.Parent = FertContent

	local FertIconBox = Instance.new("Frame")
	FertIconBox.AnchorPoint = Vector2.new(0.5, 0)
	FertIconBox.Position = UDim2.new(0.5, 0, 0, 20)
	FertIconBox.Size = UDim2.fromOffset(74, 74)
	FertIconBox.BackgroundColor3 = GW2.SlateDeep
	FertIconBox.BorderSizePixel = 0
	FertIconBox.ZIndex = 26
	FertIconBox.Parent = FertContent
	UIHelpers.addCorner(FertIconBox, 8)
	UIHelpers.addStroke(FertIconBox, GW2.SteelDark, 1.4)

	UISkinHelper.CreateIcon("Tools", "Engrais", {
		name = "ToolIcon",
		size = UDim2.fromOffset(64, 64),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		zIndex = 27,
		parent = FertIconBox,
	})

	local FertTitle = Instance.new("TextLabel")
	FertTitle.BackgroundTransparency = 1
	FertTitle.Position = UDim2.fromOffset(0, 98)
	FertTitle.Size = UDim2.new(1, 0, 0, 20)
	FertTitle.Font = Enum.Font.GothamBlack
	FertTitle.TextSize = 13
	FertTitle.TextTruncate = Enum.TextTruncate.AtEnd
	FertTitle.TextColor3 = GW2.TextPrimary
	FertTitle.Text = "Engrais Brainrot"
	FertTitle.ZIndex = 26
	FertTitle.Parent = FertContent

	local BuyFertilizerHandle = createGW2Button(UISkinHelper, GW2, {
		name = "BuyFertilizerBtn",
		parent = FertContent,
		anchorPoint = Vector2.new(0.5, 1),
		position = UDim2.fromScale(0.5, 1),
		size = UDim2.new(1, 0, 0, 36),
		zIndex = 27,
		textSize = 13,
		withCoinIcon = true,
	})

	-- Section 3 : Plantes Permanentes (21 espèces) avec Recherche, Filtres & Tri GW2
	type ShopFilterKind = "All" | "Role" | "Element" | "Rarity" | "Theme"
	type ShopFilterDef = {
		id: string,
		label: string,
		kind: ShopFilterKind,
		value: string,
	}
	type ShopSortMode = "Default" | "PriceAsc" | "PriceDesc" | "Rarity" | "Name"

	local SHOP_FILTERS: { ShopFilterDef } = {
		{ id = "All", label = "Tout (21)", kind = "All", value = "All" },
		{ id = "Role_SHOOTER", label = "Tireur", kind = "Role", value = "SHOOTER" },
		{ id = "Role_FARM", label = "Ferme", kind = "Role", value = "FARM" },
		{ id = "Role_TANK", label = "Tank", kind = "Role", value = "TANK" },
		{ id = "Role_SUPPORT", label = "Soutien", kind = "Role", value = "SUPPORT" },
		{ id = "Elem_Feu", label = "🔥 Feu", kind = "Element", value = "Feu" },
		{ id = "Elem_Gel", label = "❄️ Gel", kind = "Element", value = "Gel" },
		{ id = "Elem_Acide", label = "🧪 Acide", kind = "Element", value = "Acide" },
		{ id = "Elem_Brainrot", label = "🟣 Brainrot", kind = "Element", value = "Brainrot" },
		{ id = "Rar_Commun", label = "Commun", kind = "Rarity", value = "Commun" },
		{ id = "Rar_Rare", label = "Rare", kind = "Rarity", value = "Rare" },
		{ id = "Rar_Epique", label = "Épique", kind = "Rarity", value = "Epique" },
		{ id = "Rar_Legendaire", label = "Légendaire", kind = "Rarity", value = "Legendaire" },
		{ id = "Rar_Brainrot", label = "Brainrot ★", kind = "Rarity", value = "Brainrot" },
		{ id = "Cat_BrainrotCore", label = "Brainrot Core", kind = "Theme", value = "BrainrotCore" },
		{ id = "Cat_FrutigerAero", label = "Frutiger Aero", kind = "Theme", value = "FrutigerAero" },
		{ id = "Cat_Cyberpunk", label = "Cyberpunk", kind = "Theme", value = "Cyberpunk" },
		{ id = "Cat_Cristal", label = "Cristal", kind = "Theme", value = "Cristal" },
	}

	local SORT_CYCLE: { { mode: ShopSortMode, label: string } } = {
		{ mode = "Default", label = "Tri : Défaut" },
		{ mode = "PriceAsc", label = "Tri : Prix ↑" },
		{ mode = "PriceDesc", label = "Tri : Prix ↓" },
		{ mode = "Rarity", label = "Tri : Rareté" },
		{ mode = "Name", label = "Tri : Nom A–Z" },
	}

	local activeFilterId = "All"
	local activeSortIndex = 1
	local searchQuery = ""
	local filterPillButtons: { [string]: { button: TextButton, def: ShopFilterDef } } = {}

	local SeedsShopSection = Instance.new("Frame")
	SeedsShopSection.Name = "SeedsShopSection"
	SeedsShopSection.LayoutOrder = 3
	SeedsShopSection.Size = UDim2.new(1, -6, 0, 0)
	SeedsShopSection.AutomaticSize = Enum.AutomaticSize.Y
	SeedsShopSection.BackgroundTransparency = 1
	SeedsShopSection.ZIndex = 23
	SeedsShopSection.Parent = PermanentShopScroll

	local SeedsHeaderRow = Instance.new("Frame")
	SeedsHeaderRow.Name = "SeedsHeaderRow"
	SeedsHeaderRow.Size = UDim2.new(1, 0, 0, 28)
	SeedsHeaderRow.BackgroundTransparency = 1
	SeedsHeaderRow.ZIndex = 24
	SeedsHeaderRow.Parent = SeedsShopSection

	local SeedsShopTitle = Instance.new("TextLabel")
	SeedsShopTitle.Name = "SeedsShopTitle"
	SeedsShopTitle.BackgroundTransparency = 1
	SeedsShopTitle.Size = UDim2.new(1, -138, 1, 0)
	SeedsShopTitle.Font = Enum.Font.GothamBlack
	SeedsShopTitle.TextSize = 14
	SeedsShopTitle.TextXAlignment = Enum.TextXAlignment.Left
	SeedsShopTitle.TextTruncate = Enum.TextTruncate.AtEnd
	SeedsShopTitle.TextColor3 = GW2.TextPrimary
	SeedsShopTitle.Text = "Plantes Permanentes (21)"
	SeedsShopTitle.ZIndex = 24
	SeedsShopTitle.Parent = SeedsHeaderRow

	local SortToggleHandle = createGW2Button(UISkinHelper, GW2, {
		name = "ShopSortToggleBtn",
		parent = SeedsHeaderRow,
		anchorPoint = Vector2.new(1, 0.5),
		position = UDim2.fromScale(1, 0.5),
		size = UDim2.fromOffset(130, 28),
		zIndex = 25,
		textSize = 11,
	})
	SortToggleHandle.setStyle("Slate", SORT_CYCLE[1].label, false)

	-- Barre de recherche sombre GW2 (#1C2B3A — zéro panneau #FFFFFF)
	local SearchBarFrame = Instance.new("Frame")
	SearchBarFrame.Name = "ShopSearchBar"
	SearchBarFrame.Position = UDim2.fromOffset(0, 32)
	SearchBarFrame.Size = UDim2.new(1, 0, 0, 30)
	SearchBarFrame.BackgroundColor3 = Color3.fromRGB(28, 43, 58) -- #1C2B3A
	SearchBarFrame.BorderSizePixel = 0
	SearchBarFrame.ZIndex = 24
	SearchBarFrame.Parent = SeedsShopSection
	UIHelpers.addCorner(SearchBarFrame, 8)
	UIHelpers.addStroke(SearchBarFrame, GW2.SteelDark, 1.4)

	local SearchBox = Instance.new("TextBox")
	SearchBox.Name = "SearchInput"
	SearchBox.BackgroundTransparency = 1
	SearchBox.Position = UDim2.fromOffset(10, 0)
	SearchBox.Size = UDim2.new(1, -44, 1, 0)
	SearchBox.ClearTextOnFocus = false
	SearchBox.Font = Enum.Font.GothamMedium
	SearchBox.TextSize = 12
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left
	SearchBox.TextColor3 = GW2.TextPrimary
	SearchBox.PlaceholderColor3 = GW2.TextMuted
	SearchBox.PlaceholderText = "🔍 Rechercher une plante, élément ou rôle..."
	SearchBox.Text = ""
	SearchBox.ZIndex = 25
	SearchBox.Parent = SearchBarFrame

	local ClearSearchBtn = Instance.new("TextButton")
	ClearSearchBtn.Name = "ClearSearchBtn"
	ClearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
	ClearSearchBtn.Position = UDim2.new(1, -6, 0.5, 0)
	ClearSearchBtn.Size = UDim2.fromOffset(22, 22)
	ClearSearchBtn.BackgroundColor3 = GW2.SlateCard
	ClearSearchBtn.BorderSizePixel = 0
	ClearSearchBtn.Font = Enum.Font.GothamBlack
	ClearSearchBtn.TextSize = 12
	ClearSearchBtn.TextColor3 = GW2.TextPrimary
	ClearSearchBtn.Text = "×"
	ClearSearchBtn.Visible = false
	ClearSearchBtn.ZIndex = 26
	ClearSearchBtn.Parent = SearchBarFrame
	UIHelpers.addCorner(ClearSearchBtn, 6)

	-- Ruban scrollable horizontal de pilules de filtres (Catégorie / Rareté / Élément / Rôle)
	local FilterScroll = Instance.new("ScrollingFrame")
	FilterScroll.Name = "ShopFilterScroll"
	FilterScroll.Position = UDim2.fromOffset(0, 66)
	FilterScroll.Size = UDim2.new(1, 0, 0, 28)
	FilterScroll.BackgroundTransparency = 1
	FilterScroll.BorderSizePixel = 0
	FilterScroll.ScrollingDirection = Enum.ScrollingDirection.X
	FilterScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	FilterScroll.CanvasSize = UDim2.fromOffset(0, 0)
	FilterScroll.ScrollBarThickness = 2
	FilterScroll.ScrollBarImageColor3 = GW2.SteelMid
	FilterScroll.ZIndex = 24
	FilterScroll.Parent = SeedsShopSection

	local FilterLayout = Instance.new("UIListLayout")
	FilterLayout.FillDirection = Enum.FillDirection.Horizontal
	FilterLayout.SortOrder = Enum.SortOrder.LayoutOrder
	FilterLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	FilterLayout.Padding = UDim.new(0, 6)
	FilterLayout.Parent = FilterScroll

	local function refreshFilterPillStyles()
		for id, entry in pairs(filterPillButtons) do
			local isActive = (activeFilterId == id)
			local btn = entry.button
			btn.BackgroundColor3 = if isActive then GW2.GoldBg else GW2.SlateCard
			btn.TextColor3 = if isActive then GW2.TextOnGold else GW2.TextPrimary
			local stroke = btn:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = if isActive then GW2.GoldStroke else GW2.SteelDark
			end
		end
	end

	local SeedsEmptyLabel = Instance.new("TextLabel")
	SeedsEmptyLabel.Name = "SeedsEmptyLabel"
	SeedsEmptyLabel.BackgroundTransparency = 1
	SeedsEmptyLabel.Position = UDim2.fromOffset(0, 102)
	SeedsEmptyLabel.Size = UDim2.new(1, 0, 0, 44)
	SeedsEmptyLabel.Font = Enum.Font.GothamBold
	SeedsEmptyLabel.TextSize = 13
	SeedsEmptyLabel.TextColor3 = GW2.TextMuted
	SeedsEmptyLabel.Text = "Aucune plante ne correspond à ta recherche."
	SeedsEmptyLabel.Visible = false
	SeedsEmptyLabel.ZIndex = 24
	SeedsEmptyLabel.Parent = SeedsShopSection

	local SeedsShopScroll = Instance.new("Frame")
	SeedsShopScroll.Name = "SeedsShopScroll"
	SeedsShopScroll.Position = UDim2.fromOffset(0, 100)
	SeedsShopScroll.Size = UDim2.fromScale(1, 0)
	SeedsShopScroll.AutomaticSize = Enum.AutomaticSize.Y
	SeedsShopScroll.BackgroundTransparency = 1
	SeedsShopScroll.ZIndex = 24
	SeedsShopScroll.Parent = SeedsShopSection

	local SeedsShopGrid = Instance.new("UIGridLayout")
	SeedsShopGrid.Name = "SeedsShopGrid"
	SeedsShopGrid.SortOrder = Enum.SortOrder.LayoutOrder
	SeedsShopGrid.CellPadding = UDim2.fromOffset(8, 8)
	SeedsShopGrid.CellSize = UDim2.new(0.333, -7, 0, 202)
	SeedsShopGrid.Parent = SeedsShopScroll
	bindResponsiveGridColumns(trove, ScreenGui, SeedsShopScroll, SeedsShopGrid, 202, 198)

	-- ============================================================================
	-- LOGIQUE & RAFRAÎCHISSEMENT
	-- ============================================================================

	local function updateHeaderResources(cashVal: number, partsVal: number)
		ShopCashValue.Text = UIHelpers.formatCash(cashVal)
		ShopPartsValue.Text = tostring(partsVal)
	end

	-- Met à jour l'onglet actif en `"Gold"` (`TextOnGold`, stroke OFF) et inactif en `"Slate"` (`TextPrimary`)
	local function updateShopTabUI()
		local isRotating = (activeShopTab == "Rotating")
		RotatingShopContainer.Visible = isRotating
		PermanentShopContainer.Visible = not isRotating

		TabShopRotatingHandle.setStyle(if isRotating then "Gold" else "Slate", "Stock Tournant", false)
		TabShopPermanentHandle.setStyle(if not isRotating then "Gold" else "Slate", "Permanent", false)
	end

	local function updateRestockTimerText()
		local currentState = ctx.GetState()
		local remaining = 0
		if shopLocalRestockDeadline then
			remaining = math.max(0, math.ceil(shopLocalRestockDeadline - os.clock()))
		elseif typeof(currentState) == "table" and typeof(currentState.shopRestockRemaining) == "number" then
			remaining = math.max(0, math.floor(currentState.shopRestockRemaining))
		end
		local mins = math.floor(remaining / 60)
		local secs = remaining % 60
		ShopRestockTimerLabel.Text = string.format("Réassort dans %02d:%02d", mins, secs)
	end

	local function setRestockRemaining(seconds: number)
		shopLocalRestockDeadline = os.clock() + math.max(0, seconds)
		updateRestockTimerText()
	end

	-- Résout la catégorie + clé d'icône PNG exacte pour une offre tournante
	local function resolveOfferIconSpec(offer: { [string]: any }): (string, string)
		local offerKind = tostring(offer.kind or "")
		if offerKind == "PreMutatedSeed" and type(offer.plantId) == "string" and offer.plantId ~= "" then
			return "Portraits", offer.plantId
		elseif offerKind == "OrganParts" then
			return "Hud", "OrganParts"
		elseif offerKind == "Fertilizer" then
			return "Tools", "Engrais"
		elseif offerKind == "WateringCan" then
			return "Tools", "Arrosoir"
		end
		return "Hud", "BrainCash"
	end

	type OfferCardHandle = {
		key: string,
		offerId: string,
		structSig: string,
		card: Frame,
		stockLbl: TextLabel,
		titleLbl: TextLabel,
		buyHandle: GW2ButtonHandle,
		isMythic: boolean,
		price: number,
		remainingStock: number,
		isSoldOutPreview: boolean,
	}

	type SeedCardHandle = {
		plantId: string,
		card: Frame,
		rebirthPill: TextLabel,
		themeOrTag: GuiObject,
		poseLbl: TextLabel,
		portraitStroke: UIStroke,
		titleLbl: TextLabel,
		actionHandle: GW2ButtonHandle,
		displayName: string,
		unlocked: boolean,
		missingRebirth: boolean,
		reqRebirth: number,
		unlockCost: number,
		lastGoldRebirthCard: boolean?,
	}

	local offerCardHandles: { [string]: OfferCardHandle } = {}
	local seedCardHandles: { [string]: SeedCardHandle } = {}
	local searchDebounceThread: thread? = nil

	-- Crée une carte persistante d'offre tournante (réutilisée tant que sa structure ne change pas)
	local function createOfferCardHandle(offerKey: string, offer: { [string]: any }, structSig: string): OfferCardHandle
		local offerId = tostring(offer.id or "")
		local offerKind = tostring(offer.kind or "")
		local rarityStr = tostring(offer.rarity or "Commun")
		local isMythic = (rarityStr == "Mythique") or (offer.isMythicShowcase == true and rarityStr == "Mythique")
		local catId = tostring(offer.category or "")
		local quantity = math.max(1, math.floor(tonumber(offer.quantity) or 1))

		-- Carte sombre ardoise (`Slot_GW2_Slate`) ou dorée (`Slot_GW2_Gold`) pour Mythique
		local card = Instance.new("Frame")
		card.Name = "OfferCard_" .. offerId
		card.BackgroundColor3 = if isMythic then GW2.GoldBg else GW2.SlateCard
		card.BorderSizePixel = 0
		card.ZIndex = 24
		card.Parent = RotatingShopScroll

		UISkinHelper.ApplySlotSkin(card, isMythic, {
			sliceScale = 0.36,
		})

		-- Conteneur interne paddé (protège `__UISkinBg` plein cadre)
		local cardContent = Instance.new("Frame")
		cardContent.Name = "Content"
		cardContent.Size = UDim2.fromScale(1, 1)
		cardContent.BackgroundTransparency = 1
		cardContent.ZIndex = 25
		cardContent.Parent = card
		UIHelpers.addPadding(cardContent, 8, 9, 8, 9)

		-- HAUT : mini-bannière Thème Lot 4 (ou badge ardoise/or discret) + stock court (`2/2`)
		local topRow = Instance.new("Frame")
		topRow.Name = "TopRow"
		topRow.Size = UDim2.new(1, 0, 0, 20)
		topRow.BackgroundTransparency = 1
		topRow.ZIndex = 26
		topRow.Parent = cardContent

		if isValidThemeCategory(ThemeAssets, catId) then
			local themeBanner = Instance.new("Frame")
			themeBanner.Name = "ThemeBanner"
			themeBanner.Size = UDim2.fromOffset(88, 20)
			themeBanner.BackgroundTransparency = 1
			themeBanner.BorderSizePixel = 0
			themeBanner.ZIndex = 27
			themeBanner.Parent = topRow
			UISkinHelper.ApplyThemeBanner(themeBanner, catId, {
				useNineSlice = false,
				textSize = 9,
			})
		else
			local badgePill = Instance.new("TextLabel")
			badgePill.Name = "RarityPill"
			badgePill.AutomaticSize = Enum.AutomaticSize.X
			badgePill.Size = UDim2.fromOffset(0, 18)
			badgePill.BackgroundColor3 = GW2.SlateDeep
			badgePill.Font = Enum.Font.GothamBlack
			badgePill.TextSize = 9
			badgePill.TextColor3 = if isMythic
				then GW2.GoldText
				elseif offerKind == "OrganParts" then GW2.CyanText
				else GW2.TextSecondary
			badgePill.Text = if isMythic
				then "MYTHIQUE"
				elseif offerKind == "OrganParts" then string.format("ORGANES x%d", quantity)
				else string.upper(rarityStr)
			badgePill.ZIndex = 27
			badgePill.Parent = topRow
			UIHelpers.addCorner(badgePill, 6)
			UIHelpers.addStroke(badgePill, if isMythic then GW2.GoldStroke else GW2.SteelDark, 1.1)
			UIHelpers.addPadding(badgePill, 0, 6, 0, 6)
		end

		local stockLbl = Instance.new("TextLabel")
		stockLbl.Name = "Stock"
		stockLbl.BackgroundTransparency = 1
		stockLbl.AnchorPoint = Vector2.new(1, 0.5)
		stockLbl.Position = UDim2.fromScale(1, 0.5)
		stockLbl.AutomaticSize = Enum.AutomaticSize.X
		stockLbl.Size = UDim2.fromScale(0, 1)
		stockLbl.Font = Enum.Font.GothamBold
		stockLbl.TextSize = 11
		stockLbl.TextTruncate = Enum.TextTruncate.None
		stockLbl.TextXAlignment = Enum.TextXAlignment.Right
		stockLbl.ZIndex = 27
		stockLbl.Parent = topRow

		-- CENTRE : fenêtre sombre encastrée (`SlateDeep`, coins 8) + portrait 3D `68×68` + badges coins
		local iconFrame = Instance.new("Frame")
		iconFrame.Name = "IconBox"
		iconFrame.AnchorPoint = Vector2.new(0.5, 0)
		iconFrame.Position = UDim2.new(0.5, 0, 0, 24)
		iconFrame.Size = UDim2.fromOffset(78, 78)
		iconFrame.BackgroundColor3 = GW2.SlateDeep
		iconFrame.BorderSizePixel = 0
		iconFrame.ZIndex = 26
		iconFrame.Parent = cardContent
		UIHelpers.addCorner(iconFrame, 8)
		UIHelpers.addStroke(iconFrame, if isMythic then GW2.GoldStroke else GW2.SteelDark, 1.5)

		local iconCat, iconKey = resolveOfferIconSpec(offer)
		UISkinHelper.CreateIcon(iconCat, iconKey, {
			name = "OfferIcon",
			size = UDim2.fromOffset(68, 68),
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			zIndex = 27,
			parent = iconFrame,
		})

		if rarityStr ~= "" then
			createRarityDiamondSafe(UISkinHelper, rarityStr, {
				name = "RarityDiamond",
				size = UDim2.fromOffset(16, 16),
				position = UDim2.new(0, 7, 1, -7),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 29,
				parent = iconFrame,
			})
		end

		local offerElem: string? = if typeof(offer.dna) == "table" and type(offer.dna.Element) == "string"
			then offer.dna.Element
			else nil
		if offerElem and offerElem ~= "Neutre" then
			createElementCircleSafe(UISkinHelper, ThemeAssets, offerElem, {
				name = "ElementBadge",
				size = UDim2.fromOffset(20, 20),
				position = UDim2.new(1, -7, 0, 7),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 29,
				parent = iconFrame,
			})
		end

		-- TITRE COURT (2 lignes max bien centré, haute lisibilité sur ardoise ou or)
		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Title"
		titleLbl.BackgroundTransparency = 1
		titleLbl.Position = UDim2.fromOffset(0, 105)
		titleLbl.Size = UDim2.new(1, 0, 0, 32)
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 12
		titleLbl.TextWrapped = true
		titleLbl.TextXAlignment = Enum.TextXAlignment.Center
		titleLbl.TextYAlignment = Enum.TextYAlignment.Center
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = if isMythic then GW2.TextOnGold else GW2.TextPrimary
		titleLbl.ZIndex = 27
		titleLbl.Parent = cardContent

		-- BAS : bouton prix aligné (`"Green"` si achetable, `"Muted"` sinon) + icône pièce
		local buyOfferHandle = createGW2Button(UISkinHelper, GW2, {
			name = "BuyOfferBtn",
			parent = cardContent,
			anchorPoint = Vector2.new(0.5, 1),
			position = UDim2.fromScale(0.5, 1),
			size = UDim2.new(1, 0, 0, 36),
			zIndex = 27,
			textSize = 13,
			withCoinIcon = true,
		})

		local handle: OfferCardHandle = {
			key = offerKey,
			offerId = offerId,
			structSig = structSig,
			card = card,
			stockLbl = stockLbl,
			titleLbl = titleLbl,
			buyHandle = buyOfferHandle,
			isMythic = isMythic,
			price = 0,
			remainingStock = 0,
			isSoldOutPreview = false,
		}

		-- Connexion unique par carte : lit dynamiquement l'état de `handle` au clic
		trove:Connect(buyOfferHandle.button.MouseButton1Click, function()
			if handle.isSoldOutPreview or handle.remainingStock <= 0 then
				return
			end
			local latestState = ctx.GetState() or {}
			local latestCash = tonumber(latestState.cash) or 0
			if latestCash < handle.price then
				AudioManager.PlayUI("Error")
				ctx.ShowToast("Pas assez de BrainCash !", COLORS.AccentRed, 1.8)
				return
			end
			AudioManager.PlayUI("Click")
			if BuyShopOfferRemote then
				BuyShopOfferRemote:FireServer(handle.offerId)
			end
		end)

		offerCardHandles[offerKey] = handle
		return handle
	end

	-- Crée une carte persistante d'espèce permanente (max 21 cartes créées une seule fois)
	local function createSeedCardHandle(
		plantId: string,
		shortTag: string,
		effectiveCategory: string?,
		effectiveRarity: string,
		defaultElement: string
	): SeedCardHandle
		local card = Instance.new("Frame")
		card.Name = "SeedRow_" .. plantId
		card.BackgroundColor3 = GW2.SlateCard
		card.BorderSizePixel = 0
		card.ZIndex = 24
		card.Parent = SeedsShopScroll

		local cardContent = Instance.new("Frame")
		cardContent.Name = "Content"
		cardContent.Size = UDim2.fromScale(1, 1)
		cardContent.BackgroundTransparency = 1
		cardContent.ZIndex = 25
		cardContent.Parent = card
		UIHelpers.addPadding(cardContent, 8, 9, 8, 9)

		-- HAUT : mini-bannière Thème Lot 4 (ou tag rôle / Rebirth) + coût de pose court
		local topRow = Instance.new("Frame")
		topRow.Name = "TopRow"
		topRow.Size = UDim2.new(1, 0, 0, 20)
		topRow.BackgroundTransparency = 1
		topRow.ClipsDescendants = true
		topRow.ZIndex = 26
		topRow.Parent = cardContent

		local rebirthPill = Instance.new("TextLabel")
		rebirthPill.Name = "RebirthPill"
		rebirthPill.AutomaticSize = Enum.AutomaticSize.X
		rebirthPill.Size = UDim2.fromOffset(0, 18)
		rebirthPill.BackgroundColor3 = Color3.fromRGB(92, 34, 58)
		rebirthPill.Font = Enum.Font.GothamBlack
		rebirthPill.TextSize = 9
		rebirthPill.TextColor3 = GW2.GoldText
		rebirthPill.Text = "🔒 REBIRTH 1"
		rebirthPill.Visible = false
		rebirthPill.ZIndex = 27
		rebirthPill.Parent = topRow
		UIHelpers.addCorner(rebirthPill, 6)
		UIHelpers.addStroke(rebirthPill, GW2.GoldStroke, 1.1)
		UIHelpers.addPadding(rebirthPill, 0, 6, 0, 6)

		local themeOrTag: GuiObject
		if isValidThemeCategory(ThemeAssets, effectiveCategory) and effectiveCategory then
			local seedThemeBanner = Instance.new("Frame")
			seedThemeBanner.Name = "ThemeBanner"
			seedThemeBanner.Size = UDim2.fromOffset(86, 20)
			seedThemeBanner.BackgroundTransparency = 1
			seedThemeBanner.BorderSizePixel = 0
			seedThemeBanner.ZIndex = 27
			seedThemeBanner.Parent = topRow
			UISkinHelper.ApplyThemeBanner(seedThemeBanner, effectiveCategory, {
				useNineSlice = false,
				textSize = 9,
			})
			themeOrTag = seedThemeBanner
		else
			local tagPill = Instance.new("TextLabel")
			tagPill.Name = "RoleTag"
			tagPill.AutomaticSize = Enum.AutomaticSize.X
			tagPill.Size = UDim2.fromOffset(0, 18)
			tagPill.BackgroundColor3 = GW2.SlateDeep
			tagPill.Font = Enum.Font.GothamBlack
			tagPill.TextSize = 9
			tagPill.TextColor3 = GW2.TextSecondary
			tagPill.Text = string.upper(shortTag)
			tagPill.ZIndex = 27
			tagPill.Parent = topRow
			UIHelpers.addCorner(tagPill, 6)
			UIHelpers.addStroke(tagPill, GW2.SteelDark, 1)
			UIHelpers.addPadding(tagPill, 0, 6, 0, 6)
			themeOrTag = tagPill
		end

		local poseLbl = Instance.new("TextLabel")
		poseLbl.Name = "PoseCost"
		poseLbl.BackgroundTransparency = 1
		poseLbl.AnchorPoint = Vector2.new(1, 0.5)
		poseLbl.Position = UDim2.fromScale(1, 0.5)
		poseLbl.AutomaticSize = Enum.AutomaticSize.X
		poseLbl.Size = UDim2.fromScale(0, 1)
		poseLbl.Font = Enum.Font.GothamBold
		poseLbl.TextSize = 10
		poseLbl.TextTruncate = Enum.TextTruncate.None
		poseLbl.TextXAlignment = Enum.TextXAlignment.Right
		poseLbl.TextColor3 = GW2.TextSecondary
		poseLbl.ZIndex = 27
		poseLbl.Parent = topRow

		-- CENTRE : fenêtre sombre `SlateDeep` (coins 8) + portrait 3D `68×68` + Élément & Rareté
		local portraitBox = Instance.new("Frame")
		portraitBox.Name = "PortraitBox"
		portraitBox.AnchorPoint = Vector2.new(0.5, 0)
		portraitBox.Position = UDim2.new(0.5, 0, 0, 24)
		portraitBox.Size = UDim2.fromOffset(78, 78)
		portraitBox.BackgroundColor3 = GW2.SlateDeep
		portraitBox.BorderSizePixel = 0
		portraitBox.ZIndex = 26
		portraitBox.Parent = cardContent
		UIHelpers.addCorner(portraitBox, 8)
		local portraitStroke = UIHelpers.addStroke(portraitBox, GW2.SteelDark, 1.5)

		UISkinHelper.CreateIcon("Portraits", plantId, {
			name = "PlantPortrait",
			size = UDim2.fromOffset(68, 68),
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			zIndex = 27,
			parent = portraitBox,
		})

		if effectiveRarity ~= "" then
			createRarityDiamondSafe(UISkinHelper, effectiveRarity, {
				name = "RarityDiamond",
				size = UDim2.fromOffset(16, 16),
				position = UDim2.new(0, 7, 1, -7),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 29,
				parent = portraitBox,
			})
		end

		if defaultElement ~= "" and defaultElement ~= "Neutre" then
			createElementCircleSafe(UISkinHelper, ThemeAssets, defaultElement, {
				name = "ElementBadge",
				size = UDim2.fromOffset(20, 20),
				position = UDim2.new(1, -7, 0, 7),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 29,
				parent = portraitBox,
			})
		end

		-- TITRE COURT (2 lignes max bien centré, haute lisibilité sur ardoise ou or)
		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Title"
		titleLbl.BackgroundTransparency = 1
		titleLbl.Position = UDim2.fromOffset(0, 105)
		titleLbl.Size = UDim2.new(1, 0, 0, 34)
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 12
		titleLbl.TextWrapped = true
		titleLbl.TextXAlignment = Enum.TextXAlignment.Center
		titleLbl.TextYAlignment = Enum.TextYAlignment.Center
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = GW2.TextPrimary
		titleLbl.ZIndex = 27
		titleLbl.Parent = cardContent

		-- BAS : bouton prix aligné (`"Green"` si achetable, `"Muted"` si bloqué / Rebirth / déjà débloqué)
		local actionHandle = createGW2Button(UISkinHelper, GW2, {
			name = "UnlockBtn",
			parent = cardContent,
			anchorPoint = Vector2.new(0.5, 1),
			position = UDim2.fromScale(0.5, 1),
			size = UDim2.new(1, 0, 0, 36),
			zIndex = 27,
			textSize = 12,
			withCoinIcon = true,
		})

		local handle: SeedCardHandle = {
			plantId = plantId,
			card = card,
			rebirthPill = rebirthPill,
			themeOrTag = themeOrTag,
			poseLbl = poseLbl,
			portraitStroke = portraitStroke,
			titleLbl = titleLbl,
			actionHandle = actionHandle,
			displayName = plantId,
			unlocked = false,
			missingRebirth = false,
			reqRebirth = 0,
			unlockCost = 0,
			lastGoldRebirthCard = nil,
		}

		-- Connexion unique par espèce : lit dynamiquement `handle` au clic
		trove:Connect(actionHandle.button.MouseButton1Click, function()
			if handle.unlocked then
				return
			end
			if handle.missingRebirth then
				AudioManager.PlayUI("Error")
				ctx.ShowToast(
					string.format(
						"Rebirth %d requis pour débloquer %s (%s) !",
						handle.reqRebirth,
						handle.displayName,
						UIHelpers.formatCash(handle.unlockCost)
					),
					COLORS.AccentGold,
					2.4
				)
				return
			end
			local stNow = ctx.GetState() or {}
			local nowCash = tonumber(stNow.cash) or 0
			if nowCash < handle.unlockCost then
				AudioManager.PlayUI("Error")
				ctx.ShowToast(
					string.format(
						"%s requis pour débloquer %s !",
						UIHelpers.formatCash(handle.unlockCost),
						handle.displayName
					),
					COLORS.AccentRed,
					1.8
				)
				return
			end
			AudioManager.PlayUI("Click")
			if UnlockPlantRemote then
				UnlockPlantRemote:FireServer(handle.plantId)
			end
		end)

		seedCardHandles[plantId] = handle
		return handle
	end

	-- Rafraîchit uniquement l'onglet « Stock Tournant » en réutilisant les cartes existantes
	local function refreshRotatingTab(currentState: { [string]: any }, cashAmount: number)
		updateRestockTimerText()

		local fertCount = if typeof(currentState.inventory) == "table"
			then tonumber(currentState.inventory.fertilizer) or 0
			else 0
		ShopFertilizerLabel.Text = string.format("Engrais : %d", fertCount)

		local offers = if typeof(currentState.shopOffers) == "table" then currentState.shopOffers else {}
		RotatingEmptyLabel.Visible = (#offers == 0)

		local activeKeys: { [string]: boolean } = {}
		for idx, offer in ipairs(offers) do
			if typeof(offer) == "table" then
				local offerId = tostring(offer.id or "")
				local offerKey = if offerId ~= "" then offerId else ("idx_" .. tostring(idx))
				local offerKind = tostring(offer.kind or "")
				local plantIdStr = tostring(offer.plantId or "")
				local rawTitle = tostring(offer.title or "Offre Limitée")
				local titleStr = stripLeadingEmojiPrefix(rawTitle)
				local rarityStr = tostring(offer.rarity or "Commun")
				local catId = tostring(offer.category or "")
				local offerElem = if typeof(offer.dna) == "table" and type(offer.dna.Element) == "string"
					then offer.dna.Element
					else ""
				local price = tonumber(offer.price) or 0
				local quantity = math.max(1, math.floor(tonumber(offer.quantity) or 1))
				local maxStock = if offer.maxStock ~= nil
					then math.max(0, math.floor(tonumber(offer.maxStock) or 0))
					else 1
				local remainingNum = tonumber(offer.remainingStock)
				local remainingStock: number = if remainingNum ~= nil then remainingNum else maxStock
				local isSoldOutPreview = (maxStock == 0) or (offer.soldOutPreview == true)

				local structSig = table.concat({
					offerKind,
					plantIdStr,
					rarityStr,
					catId,
					offerElem,
					tostring(quantity),
				}, "|")

				local existing = offerCardHandles[offerKey]
				if existing and existing.structSig ~= structSig then
					existing.card:Destroy()
					offerCardHandles[offerKey] = nil
					existing = nil
				end

				local handle = existing or createOfferCardHandle(offerKey, offer, structSig)
				activeKeys[offerKey] = true

				handle.card.LayoutOrder = idx
				handle.card.Visible = true
				handle.offerId = offerId
				handle.price = price
				handle.remainingStock = remainingStock
				handle.isSoldOutPreview = isSoldOutPreview
				handle.titleLbl.Text = titleStr

				if isSoldOutPreview then
					handle.stockLbl.TextColor3 = if handle.isMythic then GW2.TextOnGold else GW2.GoldText
					handle.stockLbl.Text = "VITRINE"
				else
					if handle.isMythic then
						handle.stockLbl.TextColor3 = GW2.TextOnGold
					else
						handle.stockLbl.TextColor3 = if remainingStock > 0 then GW2.TextSecondary else GW2.RedText
					end
					handle.stockLbl.Text = string.format("%d/%d", remainingStock, maxStock)
				end

				if isSoldOutPreview then
					handle.buyHandle.button.Active = false
					handle.buyHandle.setStyle("Muted", "RUPTURE", false, GW2.TextMuted)
				elseif remainingStock <= 0 then
					handle.buyHandle.button.Active = false
					handle.buyHandle.setStyle("Muted", "ÉPUISÉ", false, GW2.TextMuted)
				else
					local priceText = UIHelpers.formatCash(price)
					local canAfford = cashAmount >= price
					handle.buyHandle.setStyle(if canAfford then "Green" else "Muted", priceText, true)
					handle.buyHandle.button.Active = true
				end
			end
		end

		for key, handle in pairs(offerCardHandles) do
			if not activeKeys[key] then
				handle.card:Destroy()
				offerCardHandles[key] = nil
			end
		end
	end

	-- Rafraîchit uniquement l'onglet « Permanent » en réutilisant les cartes des 21 espèces
	local function refreshPermanentTab(currentState: { [string]: any }, cashAmount: number)
		local fertCount = if typeof(currentState.inventory) == "table"
			then tonumber(currentState.inventory.fertilizer) or 0
			else 0

		-- SECTION 1 : EXTENSIONS DE PARCELLE
		local currentTier = currentState.parcelTier or currentState.unlockedTier or 1
		local maxTiers = UIHelpers.getParcelTierCount(GameConfig)
		local candidateTier = currentTier + 1
		local tierDef = UIHelpers.getParcelTierDef(GameConfig, candidateTier)

		if tierDef and candidateTier <= maxTiers then
			nextTierToBuy = candidateTier
			local tierName = tostring(tierDef.name or tierDef.label or ("Extension Palier " .. tostring(candidateTier)))
			local price = UIHelpers.getTierPrice(GameConfig, candidateTier) or 0
			cachedParcelPrice = price
			ParcelInfoLabel.Text = string.format("Palier %d / %d • Prochain : %s", currentTier, maxTiers, tierName)
			BuyParcelHandle.button.Active = true
			BuyParcelHandle.setStyle(
				if cashAmount >= price then "Green" else "Muted",
				UIHelpers.formatCash(price),
				true
			)
		else
			nextTierToBuy = nil
			cachedParcelPrice = nil
			ParcelInfoLabel.Text = string.format("Palier %d / %d • Parcelle complète !", currentTier, maxTiers)
			BuyParcelHandle.button.Active = false
			BuyParcelHandle.setStyle("Muted", "Niveau Max", false, GW2.GreenText)
		end

		-- SECTION 2 : OUTILS & ENGRAIS PERMANENTS
		local toolsCfg = (GameConfig :: any).GARDEN_TOOLS
		local waterCfg = if type(toolsCfg) == "table" then toolsCfg.WateringCan else nil
		local fertCfg = if type(toolsCfg) == "table" then toolsCfg.Fertilizer else nil
		local waterPrice = tonumber(waterCfg and waterCfg.price) or 120
		local fertPrice = tonumber(fertCfg and fertCfg.price) or 60
		local ownsWateringCan = typeof(currentState.tools) == "table" and currentState.tools.WateringCan == true
		cachedWaterPrice = waterPrice
		cachedFertPrice = fertPrice
		cachedOwnsWateringCan = ownsWateringCan

		if ownsWateringCan then
			BuyWateringCanHandle.button.Active = false
			BuyWateringCanHandle.setStyle("Muted", "Possédé", false, GW2.GreenText)
		else
			BuyWateringCanHandle.button.Active = true
			BuyWateringCanHandle.setStyle(
				if cashAmount >= waterPrice then "Green" else "Muted",
				UIHelpers.formatCash(waterPrice),
				true
			)
		end

		FertilizerStockLbl.Text = string.format("En stock : %d • +25 %% DORÉE", fertCount)
		BuyFertilizerHandle.button.Active = true
		BuyFertilizerHandle.setStyle(
			if cashAmount >= fertPrice then "Green" else "Muted",
			UIHelpers.formatCash(fertPrice),
			true
		)

		-- SECTION 3 : GRILLE DES 21 PLANTES PERMANENTES (FILTRÉE, TRIÉE & RECHERCHABLE)
		local allOrder = UIHelpers.getPlantOrder(GameConfig)
		local totalSpeciesCount = #allOrder
		local currentRebirth = math.max(0, math.floor(tonumber(currentState.rebirthCount) or 0))
		local normalizedQuery = normalizeSearchText(searchQuery)

		local activeFilterDef: ShopFilterDef = SHOP_FILTERS[1]
		for _, fDef in ipairs(SHOP_FILTERS) do
			if fDef.id == activeFilterId then
				activeFilterDef = fDef
				break
			end
		end

		type ShopPlantItem = {
			plantId: string,
			orderIdx: number,
			def: { [string]: any }?,
			unlocked: boolean,
			displayName: string,
			shortTag: string,
			unlockCost: number,
			plantCost: number,
			effectiveCategory: string?,
			effectiveRarity: string,
			defaultElement: string,
			roleStr: string,
			reqRebirth: number,
		}

		local matchedItems: { ShopPlantItem } = {}
		local unlockedTotalCount = 0

		for idx, plantId in ipairs(allOrder) do
			local def = UIHelpers.getPlantDef(GameConfig, plantId)
			local unlocked = UIHelpers.isPlantUnlocked(currentState, plantId)
			if unlocked then
				unlockedTotalCount += 1
			end
			local displayName = UIHelpers.getSeedDisplayName(currentState, GameConfig, plantId)
			local shortTag = if def and def.shortTag then tostring(def.shortTag) else "PLANTE"
			local unlockCost = if def then (tonumber(def.unlockCost or def.price or def.shopPrice) or 0) else 0
			local plantCost = UIHelpers.getSeedPlantCost(currentState, GameConfig, plantId)
			local _, _, _, seedRarity, seedCategory =
				UIHelpers.computeSeedStatsSafe(currentState, GameConfig, GeneticsSystem, plantId)
			local effectiveCategory: string? = seedCategory
				or (if def and type(def.category) == "string" then def.category else nil)
			local effectiveRarity = resolvePermanentPlantRarity(def, seedRarity)
			local defaultElement = if def and type(def.defaultElement) == "string"
				then def.defaultElement
				elseif def and type(def.element) == "string" then def.element
				else "Neutre"
			local roleStr = if def and type(def.role) == "string" then string.upper(def.role) else "SHOOTER"
			local reqRebirth = if def and tonumber(def.requiresRebirth)
				then math.max(0, math.floor(tonumber(def.requiresRebirth) :: number))
				else 0

			local passesFilter = true
			if activeFilterDef.kind == "Role" then
				if activeFilterDef.value == "SHOOTER" then
					passesFilter = (roleStr == "SHOOTER" or roleStr == "RAPID")
				elseif activeFilterDef.value == "SUPPORT" then
					passesFilter = (roleStr == "SUPPORT" or roleStr == "AURA")
				else
					passesFilter = (roleStr == activeFilterDef.value)
				end
			elseif activeFilterDef.kind == "Element" then
				passesFilter = (defaultElement == activeFilterDef.value)
			elseif activeFilterDef.kind == "Rarity" then
				passesFilter = (effectiveRarity == activeFilterDef.value)
			elseif activeFilterDef.kind == "Theme" then
				passesFilter = (effectiveCategory == activeFilterDef.value)
			end

			local passesSearch = true
			if normalizedQuery ~= "" then
				local hay = normalizeSearchText(table.concat({
					displayName,
					plantId,
					shortTag,
					defaultElement,
					effectiveRarity,
					tostring(effectiveCategory or ""),
					if def and def.description then tostring(def.description) else "",
				}, " "))
				passesSearch = string.find(hay, normalizedQuery, 1, true) ~= nil
			end

			if passesFilter and passesSearch then
				table.insert(matchedItems, {
					plantId = plantId,
					orderIdx = idx,
					def = def,
					unlocked = unlocked,
					displayName = displayName,
					shortTag = shortTag,
					unlockCost = unlockCost,
					plantCost = plantCost,
					effectiveCategory = effectiveCategory,
					effectiveRarity = effectiveRarity,
					defaultElement = defaultElement,
					roleStr = roleStr,
					reqRebirth = reqRebirth,
				})
			end
		end

		local sortMode: ShopSortMode = (SORT_CYCLE[activeSortIndex] or SORT_CYCLE[1]).mode
		if sortMode == "PriceAsc" then
			table.sort(matchedItems, function(a, b)
				if a.unlockCost ~= b.unlockCost then
					return a.unlockCost < b.unlockCost
				end
				return a.orderIdx < b.orderIdx
			end)
		elseif sortMode == "PriceDesc" then
			table.sort(matchedItems, function(a, b)
				if a.unlockCost ~= b.unlockCost then
					return a.unlockCost > b.unlockCost
				end
				return a.orderIdx < b.orderIdx
			end)
		elseif sortMode == "Rarity" then
			table.sort(matchedItems, function(a, b)
				local ra = RARITY_SORT_RANK[a.effectiveRarity] or 1
				local rb = RARITY_SORT_RANK[b.effectiveRarity] or 1
				if ra ~= rb then
					return ra > rb
				end
				return a.orderIdx < b.orderIdx
			end)
		elseif sortMode == "Name" then
			table.sort(matchedItems, function(a, b)
				return normalizeSearchText(a.displayName) < normalizeSearchText(b.displayName)
			end)
		end

		SeedsShopTitle.Text = string.format(
			"Plantes Permanentes (%d/%d • %d débloquées)",
			#matchedItems,
			totalSpeciesCount,
			unlockedTotalCount
		)
		SeedsEmptyLabel.Visible = (#matchedItems == 0)

		for _, handle in pairs(seedCardHandles) do
			handle.card.Visible = false
		end

		for idx, item in ipairs(matchedItems) do
			local plantId = item.plantId
			local unlocked = item.unlocked
			local displayName = item.displayName
			local unlockCost = item.unlockCost
			local plantCost = item.plantCost
			local reqRebirth = item.reqRebirth
			local missingRebirth = (not unlocked) and (reqRebirth > currentRebirth)
			local isGoldRebirthCard = reqRebirth > 0 and not unlocked

			local handle = seedCardHandles[plantId]
				or createSeedCardHandle(
					plantId,
					item.shortTag,
					item.effectiveCategory,
					item.effectiveRarity,
					item.defaultElement
				)

			handle.unlocked = unlocked
			handle.missingRebirth = missingRebirth
			handle.reqRebirth = reqRebirth
			handle.unlockCost = unlockCost
			handle.displayName = displayName

			handle.card.LayoutOrder = idx
			handle.card.Visible = true

			if handle.lastGoldRebirthCard ~= isGoldRebirthCard then
				handle.lastGoldRebirthCard = isGoldRebirthCard
				UISkinHelper.ApplySlotSkin(handle.card, isGoldRebirthCard, {
					sliceScale = 0.36,
				})
				handle.portraitStroke.Color = if isGoldRebirthCard then GW2.GoldStroke else GW2.SteelDark
				handle.poseLbl.TextColor3 = if isGoldRebirthCard then GW2.TextOnGold else GW2.TextSecondary
				handle.titleLbl.TextColor3 = if isGoldRebirthCard then GW2.TextOnGold else GW2.TextPrimary
			end

			if missingRebirth then
				handle.rebirthPill.Text = string.format("🔒 REBIRTH %d", reqRebirth)
				handle.rebirthPill.Visible = true
				handle.themeOrTag.Visible = false
			else
				handle.rebirthPill.Visible = false
				handle.themeOrTag.Visible = true
			end

			handle.poseLbl.Text = string.format("Pose %s", UIHelpers.formatCash(plantCost))
			handle.titleLbl.Text = displayName

			if unlocked then
				handle.actionHandle.button.Active = false
				handle.actionHandle.setStyle("Muted", "Débloqué", false, GW2.GreenText)
			elseif missingRebirth then
				handle.actionHandle.button.Active = true
				handle.actionHandle.setStyle(
					"Muted",
					string.format("Rebirth %d requis", reqRebirth),
					false,
					GW2.GoldText
				)
			else
				handle.actionHandle.button.Active = true
				handle.actionHandle.setStyle(
					if cashAmount >= unlockCost then "Green" else "Muted",
					UIHelpers.formatCash(unlockCost),
					true
				)
			end
		end
	end

	-- Rafraîchit uniquement l'onglet actif ; marque l'onglet caché dirty (lazy refresh au switch)
	local function refreshShopPanel()
		local currentState = ctx.GetState() or {}
		local cashAmount = math.floor(tonumber(currentState.cash) or 0)
		local organPartsAmount = math.max(0, math.floor(tonumber(currentState.organParts) or 0))
		updateHeaderResources(cashAmount, organPartsAmount)

		dirtyTabs.Rotating = true
		dirtyTabs.Permanent = true

		if not ShopPanel.Visible then
			return
		end

		updateShopTabUI()
		if activeShopTab == "Rotating" then
			refreshRotatingTab(currentState, cashAmount)
			dirtyTabs.Rotating = false
		else
			refreshPermanentTab(currentState, cashAmount)
			dirtyTabs.Permanent = false
		end
	end

	-- Mise à jour rapide des soldes et couleurs d'abordabilité (0 Destroy, 0 Instance.new)
	local function updateAffordabilityOnly(cash: number, organParts: number?)
		local st = ctx.GetState() or {}
		local cashVal = math.floor(tonumber(cash) or tonumber(st.cash) or 0)
		local partsVal = math.max(0, math.floor(tonumber(if organParts ~= nil then organParts else st.organParts) or 0))
		updateHeaderResources(cashVal, partsVal)

		if not ShopPanel.Visible then
			dirtyTabs.Rotating = true
			dirtyTabs.Permanent = true
			return
		end

		if activeShopTab == "Rotating" then
			dirtyTabs.Permanent = true
			for _, handle in pairs(offerCardHandles) do
				if handle.card.Visible and not handle.isSoldOutPreview and handle.remainingStock > 0 then
					local canAfford = cashVal >= handle.price
					handle.buyHandle.setStyle(
						if canAfford then "Green" else "Muted",
						UIHelpers.formatCash(handle.price),
						true
					)
				end
			end
		else
			dirtyTabs.Rotating = true
			if nextTierToBuy ~= nil and cachedParcelPrice ~= nil then
				BuyParcelHandle.setStyle(
					if cashVal >= cachedParcelPrice then "Green" else "Muted",
					UIHelpers.formatCash(cachedParcelPrice),
					true
				)
			end
			if not cachedOwnsWateringCan then
				BuyWateringCanHandle.setStyle(
					if cashVal >= cachedWaterPrice then "Green" else "Muted",
					UIHelpers.formatCash(cachedWaterPrice),
					true
				)
			end
			BuyFertilizerHandle.setStyle(
				if cashVal >= cachedFertPrice then "Green" else "Muted",
				UIHelpers.formatCash(cachedFertPrice),
				true
			)
			for _, handle in pairs(seedCardHandles) do
				if handle.card.Visible and not handle.unlocked and not handle.missingRebirth then
					handle.actionHandle.setStyle(
						if cashVal >= handle.unlockCost then "Green" else "Muted",
						UIHelpers.formatCash(handle.unlockCost),
						true
					)
				end
			end
		end
	end

	-- Applique le filtre de recherche sur l'onglet Permanent uniquement (ou marque dirty)
	local function applySearchFilter(nextText: string)
		if searchDebounceThread then
			pcall(task.cancel, searchDebounceThread)
			searchDebounceThread = nil
		end
		ClearSearchBtn.Visible = (nextText ~= "")
		if searchQuery == nextText then
			return
		end
		searchQuery = nextText
		if ShopPanel.Visible and activeShopTab == "Permanent" then
			local st = ctx.GetState() or {}
			local cashVal = math.floor(tonumber(st.cash) or 0)
			refreshPermanentTab(st, cashVal)
			dirtyTabs.Permanent = false
		else
			dirtyTabs.Permanent = true
		end
	end

	trove:Add(function()
		if searchDebounceThread then
			pcall(task.cancel, searchDebounceThread)
			searchDebounceThread = nil
		end
	end)

	-- Création des pilules de filtres du catalogue Permanent (connectées une seule fois via Trove)
	for fIdx, fDef in ipairs(SHOP_FILTERS) do
		local pill = Instance.new("TextButton")
		pill.Name = "FilterPill_" .. fDef.id
		pill.LayoutOrder = fIdx
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.Size = UDim2.fromOffset(0, 24)
		pill.BackgroundColor3 = GW2.SlateCard
		pill.BorderSizePixel = 0
		pill.AutoButtonColor = false
		pill.Font = Enum.Font.GothamBlack
		pill.TextSize = 10
		pill.TextColor3 = GW2.TextPrimary
		pill.Text = fDef.label
		pill.ZIndex = 25
		pill.Parent = FilterScroll
		UIHelpers.addCorner(pill, 7)
		UIHelpers.addStroke(pill, GW2.SteelDark, 1.2)
		UIHelpers.addPadding(pill, 0, 9, 0, 9)

		filterPillButtons[fDef.id] = { button = pill, def = fDef }
		trove:Connect(pill.MouseButton1Click, function()
			if activeFilterId == fDef.id then
				return
			end
			AudioManager.PlayUI("Tab")
			activeFilterId = fDef.id
			refreshFilterPillStyles()
			if ShopPanel.Visible and activeShopTab == "Permanent" then
				local st = ctx.GetState() or {}
				refreshPermanentTab(st, math.floor(tonumber(st.cash) or 0))
				dirtyTabs.Permanent = false
			else
				dirtyTabs.Permanent = true
			end
		end)
	end
	refreshFilterPillStyles()

	trove:Connect(SortToggleHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeSortIndex = (activeSortIndex % #SORT_CYCLE) + 1
		SortToggleHandle.setStyle("Slate", SORT_CYCLE[activeSortIndex].label, false)
		if ShopPanel.Visible and activeShopTab == "Permanent" then
			local st = ctx.GetState() or {}
			refreshPermanentTab(st, math.floor(tonumber(st.cash) or 0))
			dirtyTabs.Permanent = false
		else
			dirtyTabs.Permanent = true
		end
	end)

	trove:Connect(SearchBox:GetPropertyChangedSignal("Text"), function()
		local nextText = SearchBox.Text
		ClearSearchBtn.Visible = (nextText ~= "")
		if searchDebounceThread then
			pcall(task.cancel, searchDebounceThread)
			searchDebounceThread = nil
		end
		if nextText == "" then
			applySearchFilter("")
		else
			searchDebounceThread = task.delay(0.15, function()
				searchDebounceThread = nil
				applySearchFilter(SearchBox.Text)
			end)
		end
	end)

	trove:Connect(SearchBox.FocusLost, function()
		applySearchFilter(SearchBox.Text)
	end)

	trove:Connect(ClearSearchBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		SearchBox.Text = ""
		applySearchFilter("")
	end)

	-- Initialisation visuelle des onglets
	updateShopTabUI()

	-- ============================================================================
	-- CONNEXIONS UI & MINUTERIE LOCALE DE RÉASSORT (GÉRÉES PAR TROVE)
	-- ============================================================================

	trove:Connect(ShopCloseBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		ctx.CloseAllPanels()
	end)

	trove:Connect(TabShopRotatingHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeShopTab = "Rotating"
		updateShopTabUI()
		if ShopPanel.Visible and dirtyTabs.Rotating then
			local st = ctx.GetState() or {}
			refreshRotatingTab(st, math.floor(tonumber(st.cash) or 0))
			dirtyTabs.Rotating = false
		end
	end)

	trove:Connect(TabShopPermanentHandle.button.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeShopTab = "Permanent"
		updateShopTabUI()
		if ShopPanel.Visible and dirtyTabs.Permanent then
			local st = ctx.GetState() or {}
			refreshPermanentTab(st, math.floor(tonumber(st.cash) or 0))
			dirtyTabs.Permanent = false
		end
	end)

	trove:Connect(BuyParcelHandle.button.MouseButton1Click, function()
		if not nextTierToBuy then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Ta parcelle est déjà au maximum !", COLORS.AccentGreen)
			return
		end
		local st = ctx.GetState() or {}
		local price = UIHelpers.getTierPrice(GameConfig, nextTierToBuy) or 0
		if (tonumber(st.cash) or 0) < price then
			AudioManager.PlayUI("Error")
			ctx.ShowToast(
				string.format("%s requis pour agrandir la parcelle !", UIHelpers.formatCash(price)),
				COLORS.AccentRed,
				1.8
			)
			return
		end
		AudioManager.PlayUI("Click")
		if BuyParcelTierRemote then
			BuyParcelTierRemote:FireServer(nextTierToBuy)
		end
	end)

	trove:Connect(BuyWateringCanHandle.button.MouseButton1Click, function()
		local st = ctx.GetState() or {}
		local owns = typeof(st.tools) == "table" and st.tools.WateringCan == true
		if owns then
			AudioManager.PlayUI("Error")
			ctx.ShowToast("Tu possèdes déjà l'Arrosoir Brainrot !", COLORS.AccentBlue, 1.8)
			return
		end
		local toolsCfg = (GameConfig :: any).GARDEN_TOOLS
		local waterCfg = if type(toolsCfg) == "table" then toolsCfg.WateringCan else nil
		local price = tonumber(waterCfg and waterCfg.price) or 120
		if (tonumber(st.cash) or 0) < price then
			AudioManager.PlayUI("Error")
			ctx.ShowToast(
				string.format("%s requis pour l'Arrosoir !", UIHelpers.formatCash(price)),
				COLORS.AccentRed,
				1.8
			)
			return
		end
		AudioManager.PlayUI("Click")
		if BuyShopOfferRemote then
			local offerId = if waterCfg and waterCfg.offerId then tostring(waterCfg.offerId) else "perm_watering_can"
			BuyShopOfferRemote:FireServer(offerId)
		end
	end)

	trove:Connect(BuyFertilizerHandle.button.MouseButton1Click, function()
		local st = ctx.GetState() or {}
		local toolsCfg = (GameConfig :: any).GARDEN_TOOLS
		local fertCfg = if type(toolsCfg) == "table" then toolsCfg.Fertilizer else nil
		local price = tonumber(fertCfg and fertCfg.price) or 60
		if (tonumber(st.cash) or 0) < price then
			AudioManager.PlayUI("Error")
			ctx.ShowToast(
				string.format("%s requis pour l'Engrais !", UIHelpers.formatCash(price)),
				COLORS.AccentRed,
				1.8
			)
			return
		end
		AudioManager.PlayUI("Click")
		if BuyShopOfferRemote then
			local offerId = if fertCfg and fertCfg.offerId then tostring(fertCfg.offerId) else "perm_fertilizer_1"
			BuyShopOfferRemote:FireServer(offerId)
		end
	end)

	-- Timer local de réassort (rafraîchissement toutes les 0.5 s quand l'onglet est visible)
	trove:Add(task.spawn(function()
		while ShopPanel.Parent do
			task.wait(0.5)
			if ShopPanel.Visible and activeShopTab == "Rotating" then
				updateRestockTimerText()
			end
		end
	end))

	return {
		Panel = ShopPanel,
		Refresh = refreshShopPanel,
		UpdateCash = updateAffordabilityOnly,
		SetRestockRemaining = setRestockRemaining,
	}
end

return ShopUI
