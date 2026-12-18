--!strict
--[[
	================================================================================
	MachineUI.luau — ORGAN LAB « PvZ Garden Warfare Moderne 2026 — PROMOTIONS »
	================================================================================
	NOTE : Ce module UI inclut des commentaires explicatifs en français pour décrire
	son architecture modulaire, mobile-first et 100 % habillée via `UISkinHelper`
	(compatible en direct avec la bascule `UIThemeAssets.USE_SKIN_ASSETS`).

	Architecture visuelle verrouillée (fidèle à `docs/ui_ref_gw2_labo.jpg`) :
	  1. Cadre principal acier-menthe riveté `Panel_GW2_Steel` centré (`0.84 × 0.80`,
	     `MinSize 320×300`, `MaxSize 940×610`) + feuilles organiques `LeafSprig_GW2`
	     en coin haut-gauche, ruban titre ardoise `Header_GW2_Slate` ("ORGAN LAB")
	     et bouton fermer `RedClose` ("X") ENCASTRÉ À L'INTÉRIEUR du coin haut-droit.
	  2. Barre sous-en-tête unique alignée (`SubHeaderBar`, hauteur `40 px`) :
	     - Gauche : 2 plaques sombres encastrées (`BrainCash` or + `OrganParts` cyan).
	     - Droite (même axe Y) : 3 onglets (`Greffer`, `Gènes`, `Fusion ???`) — actif
	       en `Gold` (`TextOnGold`, sans contour), inactifs en `Slate` (blanc net).
	  3. Corps 2 colonnes strict (`Y = 94` à `Height - 16`, marges `X = 20`, gap `12 px`) :
	     - Colonne gauche (`28 %`, `Panel_GW2_Inset`) : liste verticale de plantes
	       style GW2 *Promotions* (`46 px` par ligne : portrait 3D `34×34`, nom,
	       sous-libellé rareté/Base, flèche `▸` + `Slot_GW2_Gold` sur sélection)
	       + barre contextuelle basse (`⭐`, `✏️`, `♻️`) sur graines custom.
	     - Scène droite (`72 %`, `Panel_GW2_Inset` + `Sunburst_GW2`) :
	       * Onglet `Greffer` : titre centré + bannière thème Lot 4 + bouton `360°`,
	         6 slots organes unifiés ardoise/or (`HAT/HEAD/STEM` à gauche,
	         `ARMS/CORE/ROOTS` à droite) reliés par pointillés au Viewport 3D posé
	         sur `HoloPedestal_GW2`, et gros bouton vert `GREFFER / FUSER` intégré
	         À L'INTÉRIEUR du pied de scène (jamais coupé hors cadre).
	       * Onglets `Gènes` & `Fusion ???` + Pop-over Donneur : même charte sombre
	         GW2 (`SlateDeep` / `SlateCard` / `Gold` / `Green`), zéro fond blanc.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local DefaultUIThemeAssets: any = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local JuiceConfig: any = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))

local ScriptModules = script.Parent
local OrganViewportPreview: any = (require :: any)(ScriptModules:WaitForChild("OrganViewportPreview"))
local DefaultUISkinHelper: any = (require :: any)(ScriptModules:WaitForChild("UISkinHelper"))
local AudioManager: any = (require :: any)(ScriptModules:WaitForChild("AudioManager"))

local MachineUI = {}

export type ClientContext = {
	LocalPlayer: Player,
	ScreenGui: ScreenGui,
	HpBadge: GuiObject?,
	GameConfig: any,
	GeneticsSystem: any,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? },
	GetState: () -> any,
	GetSelectedSeedKey: () -> string?,
	IsAnyModalOpen: () -> boolean,
	CloseAllPanels: () -> (),
	ShowToast: (text: string, color: Color3?, duration: number?) -> (),
	ShowBanner: (text: string, color: Color3?, duration: number?) -> (),
}

export type CounterSpec = {
	speciesId: string,
	organSlot: string,
	element: string?,
	reasonText: string?,
}

export type MachineController = {
	Panel: Frame,
	Refresh: () -> (),
	UpdateCash: (cash: number, organParts: number?) -> (),
	SelectSeed: (seedKey: string) -> (),
	OpenWithCounter: (counterSpec: CounterSpec?) -> (),
	PlayLabAnimation: (payload: { [string]: any }) -> (),
}

type RadialSlotSpec = {
	organKey: string,
	shortCode: string,
	frLabel: string,
	column: "Left" | "Right",
	rowIndex: number,
	connectorFrom: Vector2,
	connectorTo: Vector2,
}

type RadialSlotRef = {
	spec: RadialSlotSpec,
	button: TextButton,
	slotLabel: TextLabel,
	slotLabelStroke: UIStroke,
	slotScale: UIScale,
	slotConstraint: UISizeConstraint,
	slotPadding: UIPadding,
	slotLabelConstraint: UITextSizeConstraint,
	graftDot: Frame,
	connector: Frame,
}

type GeneRowRef = {
	row: Frame,
	nameLbl: TextLabel,
	valLbl: TextLabel,
	mutateBtn: TextButton,
	upgradeCost: number?,
}

-- Palette de secours GW2 Moderne 2026 (si `UIThemeAssets.GW2_COLORS` est absent)
local FALLBACK_GW2_COLORS = {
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

local WHITE_TEXT = Color3.fromRGB(255, 255, 255)
local SUBTEXT_ON_GOLD = Color3.fromRGB(78, 48, 12)
local CONNECTOR_STEEL_BLUE = Color3.fromRGB(122, 166, 194)

-- Contours sombres harmonisés pour les boutons GW2 (aucun contour sur Gold)
local BUTTON_STROKE_COLORS: { [string]: Color3 } = {
	Green = Color3.fromRGB(16, 62, 22),
	Slate = Color3.fromRGB(18, 30, 42),
	Muted = Color3.fromRGB(18, 30, 42),
	Red = Color3.fromRGB(84, 18, 22),
	Danger = Color3.fromRGB(84, 18, 22),
}

-- État interne persistant entre les rafraîchissements du panneau
local selectedMachineSeedKey: string? = nil
local selectedOrganSlot: string = "Core"
local previewCandidateSpecies: string? = nil
local previewFromInventory: boolean = false
local selectedGeneSlot: string = "Degats"
local activeRightTab: "Graft" | "Genes" | "Fusion" = "Graft"
local hybridParentA: string? = nil
local hybridParentB: string? = nil
local absorbHybridIntoA: boolean = true
local renameBarOpen: boolean = false
local activeCounterSpec: CounterSpec? = nil
local recycleConfirmSeedKey: string? = nil
local recycleConfirmDeadline: number = 0

-- Disposition exacte des 6 emplacements radiaux (3 gauche + 3 droite, ardoise unifié / or actif)
local RADIAL_SLOT_SPECS: { RadialSlotSpec } = {
	{
		organKey = "Hat",
		shortCode = "HAT",
		frLabel = "Coiffe",
		column = "Left",
		rowIndex = 1,
		connectorFrom = Vector2.new(0.22, 0.17),
		connectorTo = Vector2.new(0.39, 0.28),
	},
	{
		organKey = "Head",
		shortCode = "HEAD",
		frLabel = "Pétales",
		column = "Left",
		rowIndex = 2,
		connectorFrom = Vector2.new(0.22, 0.50),
		connectorTo = Vector2.new(0.38, 0.49),
	},
	{
		organKey = "Stem",
		shortCode = "STEM",
		frLabel = "Tige",
		column = "Left",
		rowIndex = 3,
		connectorFrom = Vector2.new(0.22, 0.83),
		connectorTo = Vector2.new(0.39, 0.69),
	},
	{
		organKey = "Limbs",
		shortCode = "ARMS",
		frLabel = "Bras",
		column = "Right",
		rowIndex = 1,
		connectorFrom = Vector2.new(0.78, 0.17),
		connectorTo = Vector2.new(0.61, 0.30),
	},
	{
		organKey = "Core",
		shortCode = "CORE",
		frLabel = "Cœur",
		column = "Right",
		rowIndex = 2,
		connectorFrom = Vector2.new(0.78, 0.50),
		connectorTo = Vector2.new(0.62, 0.50),
	},
	{
		organKey = "Base",
		shortCode = "ROOTS",
		frLabel = "Racines",
		column = "Right",
		rowIndex = 3,
		connectorFrom = Vector2.new(0.78, 0.83),
		connectorTo = Vector2.new(0.61, 0.72),
	},
}

-- Noms courts lisibles pour les 21 espèces dans les cases radiales & synergies
local SHORT_SPECIES_NAMES: { [string]: string } = {
	TournesolSkibidi = "Tournesol",
	PistoSigma = "Pisto-Sigma",
	NoixGigaChad = "Noix",
	MentheChill = "Menthe",
	AloeDocteur = "Aloé",
	PimentTurbo = "Piment",
	BambouSniper = "Bambou",
	TrefleStonks = "Trèfle",
	CactusTungTung = "Cactus",
	OignonPleureur = "Oignon",
	DioneeCroqueuse = "Dionée",
	ChampiAcide = "Champi",
	CitrouilleBunker = "Citrouille",
	OrchideeAimant = "Orchidée",
	MaisPopcorn = "Popcorn",
	BombaBrainrot = "Bomba",
	AnanasBass = "Ananas",
	LotusCristal = "Lotus",
	BananeGlissade = "Banane",
	RafflesiaToxique = "Rafflesia",
	DragonfruitOmega = "Dragon",
}

-- Fallback local si GeneticsSystem.ORGAN_UI_INFO n'est pas encore chargé
local DEFAULT_ORGAN_INFO: { [string]: { shortLabel: string, label: string, geneSlot: string, effect: string } } = {
	Core = {
		shortLabel = "Cœur",
		label = "Visage / Cœur",
		geneSlot = "Degats",
		effect = "Dégâts & identité du tir",
	},
	Head = { shortLabel = "Pétales", label = "Pétales / Épaules", geneSlot = "Element", effect = "Élément & aura" },
	Limbs = { shortLabel = "Bras", label = "Bras / Armes", geneSlot = "Cadence", effect = "Cadence & récolte" },
	Stem = { shortLabel = "Tige", label = "Torse / Tige", geneSlot = "Vitalite", effect = "PV max & solidité" },
	Base = { shortLabel = "Racines", label = "Pieds / Racines", geneSlot = "Rendement", effect = "Production solaire" },
	Hat = { shortLabel = "Coiffe", label = "Coiffe / Chapeau", geneSlot = "TraitSpecial", effect = "Trait spécial" },
}

-- Contrainte de taille de texte pour garantir une lisibilité nette sur mobile et desktop
local function addTextSizeConstraint(label: GuiObject, minSize: number, maxSize: number): UITextSizeConstraint
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = minSize
	constraint.MaxTextSize = maxSize
	constraint.Parent = label
	return constraint
end

-- Ajoute un contour discret sur un texte clair posé sur fond sombre ou vert/rouge
local function addTextOutline(label: GuiObject, thickness: number?, color: Color3?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or FALLBACK_GW2_COLORS.InkOutline
	stroke.Thickness = thickness or 1.6
	stroke.Transparency = 0.15
	stroke.Parent = label
	return stroke
end

-- Initialise et câble tout le Labo d'Organes « GW2 Moderne 2026 » (`MachineUI`)
function MachineUI.Init(ctx: ClientContext): MachineController
	selectedMachineSeedKey = nil
	selectedOrganSlot = "Core"
	previewCandidateSpecies = nil
	previewFromInventory = false
	selectedGeneSlot = "Degats"
	activeRightTab = "Graft"
	hybridParentA = nil
	hybridParentB = nil
	absorbHybridIntoA = true
	renameBarOpen = false

	local UIHelpers = ctx.UIHelpers
	local Skin: any = ctx.UISkinHelper or DefaultUISkinHelper
	local ThemeAssets: any = ctx.UIThemeAssets or DefaultUIThemeAssets
	local GW2: any = ThemeAssets.GW2_COLORS or FALLBACK_GW2_COLORS
	local COLORS = UIHelpers.COLORS
	local GENE_SLOTS = UIHelpers.GENE_SLOTS
	local addCorner = UIHelpers.addCorner
	local addStroke = UIHelpers.addStroke
	local addPadding = UIHelpers.addPadding

	-- Trove de cycle de vie pour nettoyer connexions et Viewport 3D à la destruction du panneau
	local panelTrove = Trove.new()

	-- Synchronise le contraste texte + contour du miroir `__UISkinText` selon la variante GW2
	local function syncButtonTextContrast(btn: GuiObject, variant: string)
		local isGold = (variant == "Gold")
		local isMuted = (variant == "Muted")
		local textColor = if isGold
			then GW2.TextOnGold
			elseif isMuted then GW2.TextSecondary
			elseif variant == "Slate" then GW2.TextPrimary
			else WHITE_TEXT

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
					stroke.Color = BUTTON_STROKE_COLORS[variant] or GW2.InkOutline
					stroke.Thickness = if variant == "Slate" or isMuted then 1.3 else 1.7
					stroke.Transparency = if variant == "Slate" or isMuted then 0.25 else 0.14
				end
			end
		end
	end

	-- Applique une variante de bouton GW2 (`Green`, `Slate`, `Gold`, `Red`, `Danger`, `RedClose`, `Muted`)
	local function applyButtonVariant(btn: GuiObject, variant: string, opts: { [string]: any }?)
		if btn:GetAttribute("__MachineBtnVariant") == variant and opts == nil then
			syncButtonTextContrast(btn, variant)
			return
		end
		btn:SetAttribute("__MachineBtnVariant", variant)
		Skin.ApplyButtonSkin(btn, variant, opts)
		syncButtonTextContrast(btn, variant)
	end

	-- Applique l'état actif (`Slot_GW2_Gold`) ou inactif (`Slot_GW2_Slate`) d'une case/carte
	local function applySlotActive(target: GuiObject, isActive: boolean, opts: { [string]: any }?, stateTag: string?)
		local key = (if isActive then "1" else "0") .. "|" .. (stateTag or "")
		if target:GetAttribute("__MachineSlotState") == key and opts == nil then
			return
		end
		target:SetAttribute("__MachineSlotState", key)
		Skin.ApplySlotSkin(target, isActive, opts)
	end

	-- Crée un conteneur interne paddé afin que UIPadding/UIListLayout ne touchent jamais `__UISkinBg`
	local function createPaddedContent(
		parent: GuiObject,
		top: number,
		right: number,
		bottom: number,
		left: number
	): (Frame, UIPadding)
		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.BorderSizePixel = 0
		content.Size = UDim2.fromScale(1, 1)
		content.Active = false
		content.Selectable = false
		content.ZIndex = parent.ZIndex + 1
		content.Parent = parent
		local pad = addPadding(content, top, right, bottom, left)
		return content, pad
	end

	-- Wrapper sûr pour `UISkinHelper.CreateElementCircle`
	local function createElementCircleSafe(elementId: string, opts: { [string]: any }?): Frame?
		if elementId == "" or elementId == "Neutre" then
			return nil
		end
		if typeof(Skin.CreateElementCircle) == "function" then
			return Skin.CreateElementCircle(elementId, opts)
		end
		if typeof(ThemeAssets.GetIconSpec) == "function" and ThemeAssets.GetIconSpec("Elements", elementId) == nil then
			return nil
		end
		return Skin.CreateIcon("Elements", elementId, opts)
	end

	-- Wrapper sûr pour `UISkinHelper.CreateRarityDiamond`
	local function createRarityDiamondSafe(rarity: string, opts: { [string]: any }?): Frame
		if typeof(Skin.CreateRarityDiamond) == "function" then
			return Skin.CreateRarityDiamond(rarity, opts)
		end
		local container = Instance.new("Frame")
		container.Name = if opts and opts.name then opts.name else "RarityDiamond_" .. rarity
		container.BackgroundTransparency = 1
		container.BorderSizePixel = 0
		container.Size = if opts and opts.size then opts.size else UDim2.fromOffset(12, 12)
		container.Position = if opts and opts.position then opts.position else UDim2.fromScale(0, 0)
		container.AnchorPoint = if opts and opts.anchorPoint then opts.anchorPoint else Vector2.new(0, 0)
		if opts and opts.zIndex then
			container.ZIndex = opts.zIndex
		end

		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.AspectRatio = 1
		ratio.Parent = container

		local diamond = Instance.new("Frame")
		diamond.Name = "Diamond"
		diamond.AnchorPoint = Vector2.new(0.5, 0.5)
		diamond.Position = UDim2.fromScale(0.5, 0.5)
		diamond.Size = UDim2.fromScale(0.68, 0.68)
		diamond.Rotation = 45
		diamond.BorderSizePixel = 0
		diamond.BackgroundColor3 = UIHelpers.getRarityBadgeColor(ctx.GameConfig, rarity)
		diamond.ZIndex = container.ZIndex + 1
		diamond.Parent = container
		addCorner(diamond, 2)
		addStroke(diamond, WHITE_TEXT, 1.2, 0.12)

		if opts and opts.parent then
			container.Parent = opts.parent
		end
		return container
	end

	-- Wrapper sûr pour `UISkinHelper.CreateDottedConnector` (traits pointillés bleu-acier / or)
	local function createDottedConnectorSafe(
		parent: Instance,
		fromScale: Vector2,
		toScale: Vector2,
		opts: { [string]: any }?
	): Frame
		if typeof(Skin.CreateDottedConnector) == "function" then
			return Skin.CreateDottedConnector(parent, fromScale, toScale, opts)
		end
		local holder = Instance.new("Frame")
		holder.Name = if opts and opts.name then opts.name else "DottedConnector"
		holder.BackgroundTransparency = 1
		holder.BorderSizePixel = 0
		holder.Size = UDim2.fromScale(1, 1)
		holder.ZIndex = if opts and opts.zIndex then opts.zIndex else 24
		holder.Parent = parent

		local count = if opts and opts.dotCount then opts.dotCount else 7
		local dotPx = if opts and opts.dotSizePx then opts.dotSizePx else 4
		local col = if opts and opts.color then opts.color else CONNECTOR_STEEL_BLUE
		local trans = if opts and opts.transparency then opts.transparency else 0.32

		for i = 1, math.max(1, count) do
			local t = if count <= 1 then 0.5 else (i - 1) / (count - 1)
			local p = fromScale:Lerp(toScale, t)
			local dot = Instance.new("Frame")
			dot.Name = "Dot_" .. tostring(i)
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.fromScale(p.X, p.Y)
			dot.Size = UDim2.fromOffset(dotPx, dotPx)
			dot.BackgroundColor3 = col
			dot.BackgroundTransparency = trans
			dot.BorderSizePixel = 0
			dot.ZIndex = holder.ZIndex
			dot.Parent = holder
			addCorner(dot, 999)
		end
		return holder
	end

	-- Recolore tous les points d'un connecteur pointillé (or si actif, bleu-acier sinon)
	local function setConnectorStyle(connector: Frame, color: Color3, transparency: number)
		for _, child in ipairs(connector:GetChildren()) do
			if child:IsA("Frame") then
				child.BackgroundColor3 = color
				child.BackgroundTransparency = transparency
			end
		end
	end

	local function getOrganUiInfo(organSlot: string)
		if typeof(ctx.GeneticsSystem) == "table" and type(ctx.GeneticsSystem.ORGAN_UI_INFO) == "table" then
			local info = ctx.GeneticsSystem.ORGAN_UI_INFO[organSlot]
			if info then
				return info
			end
		end
		return DEFAULT_ORGAN_INFO[organSlot] or DEFAULT_ORGAN_INFO.Core
	end

	local function getRadialSpec(organSlot: string): RadialSlotSpec
		for _, spec in ipairs(RADIAL_SLOT_SPECS) do
			if spec.organKey == organSlot then
				return spec
			end
		end
		return RADIAL_SLOT_SPECS[5]
	end

	local function getShortSpeciesName(speciesId: string): string
		local mapped = SHORT_SPECIES_NAMES[speciesId]
		if mapped then
			return mapped
		end
		local def = UIHelpers.getPlantDef(ctx.GameConfig, speciesId)
		if def and type(def.name) == "string" and def.name ~= "" then
			return def.name
		end
		if string.sub(speciesId, 1, 7) == "Zombie_" then
			return string.sub(speciesId, 8)
		end
		return speciesId
	end

	local function resolveThemeKey(category: string?): string
		if
			type(category) == "string"
			and category ~= ""
			and typeof(ThemeAssets.GetThemeSpec) == "function"
			and ThemeAssets.GetThemeSpec(category) ~= nil
		then
			return category
		end
		return "BrainrotCore"
	end

	local function clearGuiChildren(container: Instance)
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	-- Crée un portrait PNG 3D d'espèce (ou icône d'organe de secours pour stock Bio-Lab)
	local function createSpeciesPortrait(
		speciesId: string,
		parent: Instance,
		size: UDim2,
		pos: UDim2,
		anchor: Vector2,
		zIndex: number
	): Frame
		local hasPortrait = typeof(ThemeAssets.GetIconSpec) == "function"
			and ThemeAssets.GetIconSpec("Portraits", speciesId) ~= nil
		if hasPortrait then
			return Skin.CreateIcon("Portraits", speciesId, {
				name = "Portrait_" .. speciesId,
				size = size,
				position = pos,
				anchorPoint = anchor,
				zIndex = zIndex,
				parent = parent,
			})
		end
		return Skin.CreateIcon("Organs", selectedOrganSlot, {
			name = "PortraitFallback_" .. speciesId,
			size = size,
			position = pos,
			anchorPoint = anchor,
			zIndex = zIndex,
			parent = parent,
		})
	end

	-- ========================================================================
	-- 1. CADRE PRINCIPAL ACIER-MENTHE RIVETÉ (`Panel_GW2_Steel`, ZÉRO COUPE)
	-- ========================================================================

	local MachinePanel = Instance.new("Frame")
	MachinePanel.Name = "MachinePanel"
	MachinePanel.AnchorPoint = Vector2.new(0.5, 0.5)
	MachinePanel.Position = UDim2.fromScale(0.5, 0.5)
	MachinePanel.Size = UDim2.fromScale(0.84, 0.80)
	MachinePanel.BackgroundColor3 = GW2.SlatePanel
	MachinePanel.BackgroundTransparency = 0
	MachinePanel.ClipsDescendants = false
	MachinePanel.Visible = false
	MachinePanel.ZIndex = 20
	MachinePanel.Parent = ctx.ScreenGui
	Skin.ApplyPanelSkin(MachinePanel, { sliceScale = 0.50 })

	local MachineSizeConstraint = Instance.new("UISizeConstraint")
	MachineSizeConstraint.MinSize = Vector2.new(320, 300)
	MachineSizeConstraint.MaxSize = Vector2.new(940, 610)
	MachineSizeConstraint.Parent = MachinePanel

	-- Touche organique PvZ discrète au coin haut-gauche du cadre acier
	if typeof(Skin.AttachCornerLeaves) == "function" then
		Skin.AttachCornerLeaves(MachinePanel, {
			position = UDim2.fromOffset(10, -4),
			size = UDim2.fromOffset(42, 42),
			rotation = -16,
			zIndex = 19,
		})
	end

	-- Ruban titre `Header_GW2_Slate` centré en haut (`Y = -6`, jusqu'à `270×44`)
	local HeaderRibbon = Instance.new("Frame")
	HeaderRibbon.Name = "HeaderRibbon"
	HeaderRibbon.AnchorPoint = Vector2.new(0.5, 0)
	HeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
	HeaderRibbon.Size = UDim2.new(0.42, 0, 0, 44)
	HeaderRibbon.BackgroundColor3 = GW2.SlatePanel
	HeaderRibbon.ZIndex = 29
	HeaderRibbon.Parent = MachinePanel
	Skin.ApplyHeaderSkin(HeaderRibbon)

	local HeaderRibbonConstraint = Instance.new("UISizeConstraint")
	HeaderRibbonConstraint.MinSize = Vector2.new(150, 36)
	HeaderRibbonConstraint.MaxSize = Vector2.new(270, 44)
	HeaderRibbonConstraint.Parent = HeaderRibbon

	local HeaderTitle = Instance.new("TextLabel")
	HeaderTitle.Name = "HeaderTitle"
	HeaderTitle.BackgroundTransparency = 1
	HeaderTitle.AnchorPoint = Vector2.new(0.5, 0.5)
	HeaderTitle.Position = UDim2.fromScale(0.5, 0.5)
	HeaderTitle.Size = UDim2.fromScale(0.88, 0.72)
	HeaderTitle.Font = Enum.Font.GothamBlack
	HeaderTitle.TextScaled = true
	HeaderTitle.TextColor3 = GW2.TextPrimary
	HeaderTitle.Text = "ORGAN LAB"
	HeaderTitle.ZIndex = 31
	HeaderTitle.Parent = HeaderRibbon
	addTextSizeConstraint(HeaderTitle, 13, 22)
	addTextOutline(HeaderTitle, 2.0, GW2.InkOutline)

	-- Bouton fermer `CloseButton` (`38×38`) ENCASTRÉ À L'INTÉRIEUR du coin haut-droit
	local CloseButton = Instance.new("TextButton")
	CloseButton.Name = "CloseButton"
	CloseButton.AnchorPoint = Vector2.new(1, 0)
	CloseButton.Position = UDim2.new(1, -14, 0, 12)
	CloseButton.Size = UDim2.fromOffset(38, 38)
	CloseButton.BackgroundColor3 = GW2.RedBg
	CloseButton.Font = Enum.Font.GothamBlack
	CloseButton.TextSize = 18
	CloseButton.TextColor3 = WHITE_TEXT
	CloseButton.Text = "X"
	CloseButton.ZIndex = 32
	CloseButton.Parent = MachinePanel
	applyButtonVariant(CloseButton, "RedClose")
	panelTrove:Connect(CloseButton.MouseButton1Click, function()
		AudioManager.PlayLab("Close")
		ctx.CloseAllPanels()
	end)

	-- ========================================================================
	-- 2. BARRE SOUS-EN-TÊTE UNIQUE ALIGNÉE (`SubHeaderBar`, Y = 46, H = 40)
	-- ========================================================================

	local SubHeaderBar = Instance.new("Frame")
	SubHeaderBar.Name = "SubHeaderBar"
	SubHeaderBar.Position = UDim2.fromOffset(20, 46)
	SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
	SubHeaderBar.BackgroundTransparency = 1
	SubHeaderBar.ZIndex = 22
	SubHeaderBar.Parent = MachinePanel

	-- Gauche : 2 plaques sombres encastrées (`BrainCash` or + `OrganParts` cyan)
	local ResourcesRow = Instance.new("Frame")
	ResourcesRow.Name = "ResourcesRow"
	ResourcesRow.AnchorPoint = Vector2.new(0, 0.5)
	ResourcesRow.Position = UDim2.fromScale(0, 0.5)
	ResourcesRow.Size = UDim2.new(0.34, -6, 0, 34)
	ResourcesRow.BackgroundTransparency = 1
	ResourcesRow.ZIndex = 23
	ResourcesRow.Parent = SubHeaderBar

	local ResourcesLayout = Instance.new("UIListLayout")
	ResourcesLayout.FillDirection = Enum.FillDirection.Horizontal
	ResourcesLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ResourcesLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ResourcesLayout.Padding = UDim.new(0, 8)
	ResourcesLayout.Parent = ResourcesRow

	local CashPill = Instance.new("Frame")
	CashPill.Name = "CashPill"
	CashPill.LayoutOrder = 1
	CashPill.Size = UDim2.new(0.58, -4, 1, 0)
	CashPill.BackgroundColor3 = GW2.SlateDeep
	CashPill.ZIndex = 23
	CashPill.Parent = ResourcesRow
	Skin.ApplyInsetSkin(CashPill, { sliceScale = 0.35 })

	local CashPillConstraint = Instance.new("UISizeConstraint")
	CashPillConstraint.MinSize = Vector2.new(76, 30)
	CashPillConstraint.MaxSize = Vector2.new(132, 34)
	CashPillConstraint.Parent = CashPill

	local CashPillContent = createPaddedContent(CashPill, 2, 8, 2, 6)
	Skin.CreateIcon("Hud", "BrainCash", {
		name = "CashIcon",
		size = UDim2.fromOffset(20, 20),
		position = UDim2.fromScale(0, 0.5),
		anchorPoint = Vector2.new(0, 0.5),
		zIndex = 25,
		parent = CashPillContent,
	})

	local CashValueLabel = Instance.new("TextLabel")
	CashValueLabel.Name = "CashValueLabel"
	CashValueLabel.BackgroundTransparency = 1
	CashValueLabel.Position = UDim2.fromOffset(24, 0)
	CashValueLabel.Size = UDim2.new(1, -24, 1, 0)
	CashValueLabel.Font = Enum.Font.GothamBlack
	CashValueLabel.TextScaled = true
	CashValueLabel.TextXAlignment = Enum.TextXAlignment.Left
	CashValueLabel.TextTruncate = Enum.TextTruncate.None
	CashValueLabel.TextColor3 = GW2.GoldText
	CashValueLabel.Text = "75 $"
	CashValueLabel.ZIndex = 25
	CashValueLabel.Parent = CashPillContent
	addTextSizeConstraint(CashValueLabel, 10, 15)
	addTextOutline(CashValueLabel, 1.4, GW2.InkOutline)

	local PartsPill = Instance.new("Frame")
	PartsPill.Name = "PartsPill"
	PartsPill.LayoutOrder = 2
	PartsPill.Size = UDim2.new(0.40, -4, 1, 0)
	PartsPill.BackgroundColor3 = GW2.SlateDeep
	PartsPill.ZIndex = 23
	PartsPill.Parent = ResourcesRow
	Skin.ApplyInsetSkin(PartsPill, { sliceScale = 0.35 })

	local PartsPillConstraint = Instance.new("UISizeConstraint")
	PartsPillConstraint.MinSize = Vector2.new(54, 30)
	PartsPillConstraint.MaxSize = Vector2.new(90, 34)
	PartsPillConstraint.Parent = PartsPill

	local PartsPillContent = createPaddedContent(PartsPill, 2, 8, 2, 6)
	Skin.CreateIcon("Hud", "OrganParts", {
		name = "PartsIcon",
		size = UDim2.fromOffset(20, 20),
		position = UDim2.fromScale(0, 0.5),
		anchorPoint = Vector2.new(0, 0.5),
		zIndex = 25,
		parent = PartsPillContent,
	})

	local PartsValueLabel = Instance.new("TextLabel")
	PartsValueLabel.Name = "PartsValueLabel"
	PartsValueLabel.BackgroundTransparency = 1
	PartsValueLabel.Position = UDim2.fromOffset(24, 0)
	PartsValueLabel.Size = UDim2.new(1, -24, 1, 0)
	PartsValueLabel.Font = Enum.Font.GothamBlack
	PartsValueLabel.TextScaled = true
	PartsValueLabel.TextXAlignment = Enum.TextXAlignment.Left
	PartsValueLabel.TextTruncate = Enum.TextTruncate.None
	PartsValueLabel.TextColor3 = GW2.CyanText
	PartsValueLabel.Text = "0"
	PartsValueLabel.ZIndex = 25
	PartsValueLabel.Parent = PartsPillContent
	addTextSizeConstraint(PartsValueLabel, 10, 15)
	addTextOutline(PartsValueLabel, 1.4, GW2.InkOutline)

	-- Droite (même axe Y) : 3 onglets alignés côte à côte (`Greffer`, `Gènes`, `Fusion ???`)
	local TabBar = Instance.new("Frame")
	TabBar.Name = "TabBar"
	TabBar.AnchorPoint = Vector2.new(1, 0.5)
	TabBar.Position = UDim2.fromScale(1, 0.5)
	TabBar.Size = UDim2.new(0.65, 0, 0, 34)
	TabBar.BackgroundTransparency = 1
	TabBar.ZIndex = 23
	TabBar.Parent = SubHeaderBar

	local TabBarConstraint = Instance.new("UISizeConstraint")
	TabBarConstraint.MaxSize = Vector2.new(476, 36)
	TabBarConstraint.Parent = TabBar

	local TabGraftBtn = Instance.new("TextButton")
	TabGraftBtn.Name = "TabGraftBtn"
	TabGraftBtn.Position = UDim2.fromScale(0, 0)
	TabGraftBtn.Size = UDim2.new(0.333, -4, 1, 0)
	TabGraftBtn.BackgroundColor3 = GW2.GoldBg
	TabGraftBtn.Font = Enum.Font.GothamBlack
	TabGraftBtn.TextScaled = true
	TabGraftBtn.TextColor3 = GW2.TextOnGold
	TabGraftBtn.Text = "Greffer"
	TabGraftBtn.ZIndex = 24
	TabGraftBtn.Parent = TabBar
	addTextSizeConstraint(TabGraftBtn, 10, 14)

	local TabGenesBtn = Instance.new("TextButton")
	TabGenesBtn.Name = "TabGenesBtn"
	TabGenesBtn.Position = UDim2.new(0.333, 2, 0, 0)
	TabGenesBtn.Size = UDim2.new(0.333, -4, 1, 0)
	TabGenesBtn.BackgroundColor3 = GW2.SlateCard
	TabGenesBtn.Font = Enum.Font.GothamBlack
	TabGenesBtn.TextScaled = true
	TabGenesBtn.TextColor3 = GW2.TextPrimary
	TabGenesBtn.Text = "Gènes"
	TabGenesBtn.ZIndex = 24
	TabGenesBtn.Parent = TabBar
	addTextSizeConstraint(TabGenesBtn, 10, 14)

	local TabFusionBtn = Instance.new("TextButton")
	TabFusionBtn.Name = "TabFusionBtn"
	TabFusionBtn.AnchorPoint = Vector2.new(1, 0)
	TabFusionBtn.Position = UDim2.fromScale(1, 0)
	TabFusionBtn.Size = UDim2.new(0.333, -4, 1, 0)
	TabFusionBtn.BackgroundColor3 = GW2.SlateCard
	TabFusionBtn.Font = Enum.Font.GothamBlack
	TabFusionBtn.TextScaled = true
	TabFusionBtn.TextColor3 = GW2.TextPrimary
	TabFusionBtn.Text = "Fusion ???"
	TabFusionBtn.ZIndex = 24
	TabFusionBtn.Parent = TabBar
	addTextSizeConstraint(TabFusionBtn, 10, 14)

	-- ========================================================================
	-- 3. CORPS 2 COLONNES STRICT (Y = 94 à Height - 16, MARGES X = 20, GAP 12)
	-- ========================================================================

	local BodyContainer = Instance.new("Frame")
	BodyContainer.Name = "BodyContainer"
	BodyContainer.Position = UDim2.fromOffset(20, 94)
	BodyContainer.Size = UDim2.new(1, -40, 1, -110)
	BodyContainer.BackgroundTransparency = 1
	BodyContainer.ZIndex = 22
	BodyContainer.Parent = MachinePanel

	-- ------------------------------------------------------------------------
	-- 3A. COLONNE GAUCHE (28 % — Liste verticale de plantes style GW2 Promotions)
	-- ------------------------------------------------------------------------

	local LeftPlantsCol = Instance.new("Frame")
	LeftPlantsCol.Name = "LeftPlantsCol"
	LeftPlantsCol.Position = UDim2.fromOffset(0, 0)
	LeftPlantsCol.Size = UDim2.fromScale(0.28, 1)
	LeftPlantsCol.BackgroundColor3 = GW2.SlateDeep
	LeftPlantsCol.ZIndex = 22
	LeftPlantsCol.Parent = BodyContainer
	Skin.ApplyInsetSkin(LeftPlantsCol, { sliceScale = 0.45 })

	local LeftColContent = createPaddedContent(LeftPlantsCol, 8, 8, 8, 8)

	local SeedListScroll = Instance.new("ScrollingFrame")
	SeedListScroll.Name = "SeedListScroll"
	SeedListScroll.Position = UDim2.fromOffset(0, 0)
	SeedListScroll.Size = UDim2.fromScale(1, 1)
	SeedListScroll.BackgroundTransparency = 1
	SeedListScroll.BorderSizePixel = 0
	SeedListScroll.ScrollingDirection = Enum.ScrollingDirection.Y
	SeedListScroll.ScrollBarThickness = 4
	SeedListScroll.ScrollBarImageColor3 = GW2.SteelMid
	SeedListScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	SeedListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	SeedListScroll.ZIndex = 23
	SeedListScroll.Parent = LeftColContent

	-- Barre inline de renommage (visible uniquement quand l'utilisateur clique ✏️ sur une custom)
	local RenameInlineBar = Instance.new("Frame")
	RenameInlineBar.Name = "RenameInlineBar"
	RenameInlineBar.AnchorPoint = Vector2.new(0, 1)
	RenameInlineBar.Position = UDim2.new(0, 0, 1, -38)
	RenameInlineBar.Size = UDim2.new(1, 0, 0, 30)
	RenameInlineBar.BackgroundTransparency = 1
	RenameInlineBar.Visible = false
	RenameInlineBar.ZIndex = 25
	RenameInlineBar.Parent = LeftColContent

	local RenameSeedInput = Instance.new("TextBox")
	RenameSeedInput.Name = "RenameSeedInput"
	RenameSeedInput.Position = UDim2.fromScale(0, 0)
	RenameSeedInput.Size = UDim2.new(1, -44, 1, 0)
	RenameSeedInput.BackgroundColor3 = GW2.SlatePanel
	RenameSeedInput.ClearTextOnFocus = false
	RenameSeedInput.PlaceholderText = "Nouveau nom..."
	RenameSeedInput.PlaceholderColor3 = GW2.TextMuted
	RenameSeedInput.Font = Enum.Font.GothamBold
	RenameSeedInput.TextSize = 11
	RenameSeedInput.TextXAlignment = Enum.TextXAlignment.Left
	RenameSeedInput.TextColor3 = GW2.TextPrimary
	RenameSeedInput.Text = ""
	RenameSeedInput.ZIndex = 26
	RenameSeedInput.Parent = RenameInlineBar
	addCorner(RenameSeedInput, 6)
	addStroke(RenameSeedInput, GW2.SteelDark, 1.4, 0.1)
	addPadding(RenameSeedInput, 0, 6, 0, 6)

	local RenameConfirmBtn = Instance.new("TextButton")
	RenameConfirmBtn.Name = "RenameConfirmBtn"
	RenameConfirmBtn.AnchorPoint = Vector2.new(1, 0)
	RenameConfirmBtn.Position = UDim2.fromScale(1, 0)
	RenameConfirmBtn.Size = UDim2.new(0, 40, 1, 0)
	RenameConfirmBtn.BackgroundColor3 = GW2.GreenBg
	RenameConfirmBtn.Font = Enum.Font.GothamBlack
	RenameConfirmBtn.TextScaled = true
	RenameConfirmBtn.TextColor3 = WHITE_TEXT
	RenameConfirmBtn.Text = "OK"
	RenameConfirmBtn.ZIndex = 26
	RenameConfirmBtn.Parent = RenameInlineBar
	addTextSizeConstraint(RenameConfirmBtn, 9, 12)
	applyButtonVariant(RenameConfirmBtn, "Green", { sliceScale = 0.28 })

	-- Mini barre d'actions basse (hauteur 32 px, visible uniquement sur une graine custom)
	local CustomSeedActionsBar = Instance.new("Frame")
	CustomSeedActionsBar.Name = "CustomSeedActionsBar"
	CustomSeedActionsBar.AnchorPoint = Vector2.new(0, 1)
	CustomSeedActionsBar.Position = UDim2.fromScale(0, 1)
	CustomSeedActionsBar.Size = UDim2.new(1, 0, 0, 32)
	CustomSeedActionsBar.BackgroundTransparency = 1
	CustomSeedActionsBar.Visible = false
	CustomSeedActionsBar.ZIndex = 25
	CustomSeedActionsBar.Parent = LeftColContent

	local FavoriteSeedBtn = Instance.new("TextButton")
	FavoriteSeedBtn.Name = "FavoriteSeedBtn"
	FavoriteSeedBtn.Position = UDim2.fromScale(0, 0)
	FavoriteSeedBtn.Size = UDim2.new(0.22, -2, 1, 0)
	FavoriteSeedBtn.BackgroundColor3 = GW2.SlateCard
	FavoriteSeedBtn.Font = Enum.Font.GothamBlack
	FavoriteSeedBtn.TextScaled = true
	FavoriteSeedBtn.TextColor3 = GW2.TextPrimary
	FavoriteSeedBtn.Text = "☆"
	FavoriteSeedBtn.ZIndex = 26
	FavoriteSeedBtn.Parent = CustomSeedActionsBar
	addTextSizeConstraint(FavoriteSeedBtn, 10, 14)
	applyButtonVariant(FavoriteSeedBtn, "Slate", { sliceScale = 0.28 })

	local RenameToggleBtn = Instance.new("TextButton")
	RenameToggleBtn.Name = "RenameToggleBtn"
	RenameToggleBtn.AnchorPoint = Vector2.new(0, 0)
	RenameToggleBtn.Position = UDim2.fromScale(0.23, 0)
	RenameToggleBtn.Size = UDim2.new(0.22, -2, 1, 0)
	RenameToggleBtn.BackgroundColor3 = GW2.SlateCard
	RenameToggleBtn.Font = Enum.Font.GothamBlack
	RenameToggleBtn.TextScaled = true
	RenameToggleBtn.TextColor3 = GW2.TextPrimary
	RenameToggleBtn.Text = "✏️"
	RenameToggleBtn.ZIndex = 26
	RenameToggleBtn.Parent = CustomSeedActionsBar
	addTextSizeConstraint(RenameToggleBtn, 10, 14)
	applyButtonVariant(RenameToggleBtn, "Slate", { sliceScale = 0.28 })

	local RecycleSeedBtn = Instance.new("TextButton")
	RecycleSeedBtn.Name = "RecycleSeedBtn"
	RecycleSeedBtn.AnchorPoint = Vector2.new(1, 0)
	RecycleSeedBtn.Position = UDim2.fromScale(1, 0)
	RecycleSeedBtn.Size = UDim2.new(0.54, -2, 1, 0)
	RecycleSeedBtn.BackgroundColor3 = GW2.RedBg
	RecycleSeedBtn.Font = Enum.Font.GothamBlack
	RecycleSeedBtn.TextScaled = true
	RecycleSeedBtn.TextColor3 = WHITE_TEXT
	RecycleSeedBtn.Text = "♻️ +35 $ & +1 ⚙️"
	RecycleSeedBtn.ZIndex = 26
	RecycleSeedBtn.Parent = CustomSeedActionsBar
	addTextSizeConstraint(RecycleSeedBtn, 7, 12)
	applyButtonVariant(RecycleSeedBtn, "Red", { sliceScale = 0.28 })

	-- ------------------------------------------------------------------------
	-- 3B. HÔTE SCÈNE DROITE (72 % largeur, gap 12 px) — Onglets Greffer / Gènes / Fusion
	-- ------------------------------------------------------------------------

	local RightStageHost = Instance.new("Frame")
	RightStageHost.Name = "RightStageHost"
	RightStageHost.Position = UDim2.new(0.28, 12, 0, 0)
	RightStageHost.Size = UDim2.new(0.72, -12, 1, 0)
	RightStageHost.BackgroundTransparency = 1
	RightStageHost.ZIndex = 22
	RightStageHost.Parent = BodyContainer

	-- ========================================================================
	-- 4. ONGLET 1 : SCÈNE DROITE 3D RADIALE (`RightStage` / `Greffer`)
	-- ========================================================================

	local RightStage = Instance.new("Frame")
	RightStage.Name = "RightStage"
	RightStage.Size = UDim2.fromScale(1, 1)
	RightStage.BackgroundColor3 = GW2.SlateDeep
	RightStage.ClipsDescendants = true
	RightStage.Visible = true
	RightStage.ZIndex = 22
	RightStage.Parent = RightStageHost
	Skin.ApplyInsetSkin(RightStage, { sliceScale = 0.45 })

	-- Rayons radiaux subtils `Sunburst_GW2` en fond de scène 3D
	if typeof(Skin.AttachSunburst) == "function" then
		Skin.AttachSunburst(RightStage, {
			name = "StageSunburst",
			transparency = 0.14,
			zIndex = 23,
			color = Color3.fromRGB(168, 222, 255),
		})
	end

	local RightStageContent, RightStagePadding = createPaddedContent(RightStage, 8, 12, 8, 12)

	-- Voile flash de confirmation lors d'une greffe ou naissance hybride réussie (GW2 Or/Vert, jamais blanc)
	local GraftSuccessFlash = Instance.new("Frame")
	GraftSuccessFlash.Name = "GraftSuccessFlash"
	GraftSuccessFlash.Size = UDim2.fromScale(1, 1)
	GraftSuccessFlash.BackgroundColor3 = GW2.GreenBg
	GraftSuccessFlash.BackgroundTransparency = 1
	GraftSuccessFlash.BorderSizePixel = 0
	GraftSuccessFlash.Visible = false
	GraftSuccessFlash.ZIndex = 33
	GraftSuccessFlash.Parent = RightStage
	addCorner(GraftSuccessFlash, 12)

	-- Bordures lumineuses GW2 synchronisées sur les séquences du Labo (sans toucher ModalAnimScale)
	local LabBorderGlow = Instance.new("Frame")
	LabBorderGlow.Name = "LabBorderGlow"
	LabBorderGlow.Size = UDim2.fromScale(1, 1)
	LabBorderGlow.BackgroundTransparency = 1
	LabBorderGlow.BorderSizePixel = 0
	LabBorderGlow.Visible = false
	LabBorderGlow.ZIndex = 34
	LabBorderGlow.Parent = RightStage
	addCorner(LabBorderGlow, 12)
	local LabBorderStroke = addStroke(LabBorderGlow, GW2.GoldBg, 0, 1)

	local MachineBorderGlow = Instance.new("Frame")
	MachineBorderGlow.Name = "MachineBorderGlow"
	MachineBorderGlow.Size = UDim2.fromScale(1, 1)
	MachineBorderGlow.BackgroundTransparency = 1
	MachineBorderGlow.BorderSizePixel = 0
	MachineBorderGlow.Visible = false
	MachineBorderGlow.ZIndex = 34
	MachineBorderGlow.Parent = MachinePanel
	addCorner(MachineBorderGlow, 14)
	local MachineBorderStroke = addStroke(MachineBorderGlow, GW2.GoldBg, 0, 1)

	-- En-tête scène (48 px nominal, 40 px compact mobile) : Titre + Bannière Thème + Éclater + 360°
	local StageHeader = Instance.new("Frame")
	StageHeader.Name = "StageHeader"
	StageHeader.Position = UDim2.fromOffset(0, 0)
	StageHeader.Size = UDim2.new(1, 0, 0, 48)
	StageHeader.BackgroundTransparency = 1
	StageHeader.ZIndex = 28
	StageHeader.Parent = RightStageContent

	local ViewportSeedTitle = Instance.new("TextLabel")
	ViewportSeedTitle.Name = "ViewportSeedTitle"
	ViewportSeedTitle.BackgroundTransparency = 1
	ViewportSeedTitle.AnchorPoint = Vector2.new(0, 0)
	ViewportSeedTitle.Position = UDim2.fromOffset(0, 0)
	ViewportSeedTitle.Size = UDim2.new(1, -154, 0, 24)
	ViewportSeedTitle.Font = Enum.Font.GothamBlack
	ViewportSeedTitle.TextScaled = true
	ViewportSeedTitle.TextXAlignment = Enum.TextXAlignment.Center
	ViewportSeedTitle.TextTruncate = Enum.TextTruncate.AtEnd
	ViewportSeedTitle.TextColor3 = GW2.TextPrimary
	ViewportSeedTitle.Text = "-"
	ViewportSeedTitle.ZIndex = 29
	ViewportSeedTitle.Parent = StageHeader
	addTextSizeConstraint(ViewportSeedTitle, 11, 21)
	addTextOutline(ViewportSeedTitle, 1.8, GW2.InkOutline)

	local ExplodeToggleBtn = Instance.new("TextButton")
	ExplodeToggleBtn.Name = "ExplodeToggleBtn"
	ExplodeToggleBtn.AnchorPoint = Vector2.new(1, 0)
	ExplodeToggleBtn.Position = UDim2.new(1, -54, 0, 2)
	ExplodeToggleBtn.Size = UDim2.fromOffset(92, 24)
	ExplodeToggleBtn.BackgroundColor3 = GW2.SlateCard
	ExplodeToggleBtn.Font = Enum.Font.GothamBlack
	ExplodeToggleBtn.TextScaled = true
	ExplodeToggleBtn.TextColor3 = GW2.TextPrimary
	ExplodeToggleBtn.Text = "🧩 Éclater"
	ExplodeToggleBtn.ZIndex = 30
	ExplodeToggleBtn.Parent = StageHeader
	addTextSizeConstraint(ExplodeToggleBtn, 8, 11)
	applyButtonVariant(ExplodeToggleBtn, "Slate", { sliceScale = 0.28 })

	local SpinToggleBtn = Instance.new("TextButton")
	SpinToggleBtn.Name = "SpinToggleBtn"
	SpinToggleBtn.AnchorPoint = Vector2.new(1, 0)
	SpinToggleBtn.Position = UDim2.new(1, 0, 0, 2)
	SpinToggleBtn.Size = UDim2.fromOffset(48, 24)
	SpinToggleBtn.BackgroundColor3 = GW2.SlateCard
	SpinToggleBtn.Font = Enum.Font.GothamBlack
	SpinToggleBtn.TextScaled = true
	SpinToggleBtn.TextColor3 = GW2.TextPrimary
	SpinToggleBtn.Text = "360°"
	SpinToggleBtn.ZIndex = 30
	SpinToggleBtn.Parent = StageHeader
	addTextSizeConstraint(SpinToggleBtn, 9, 12)
	applyButtonVariant(SpinToggleBtn, "Slate", { sliceScale = 0.28 })

	local CenterBadgesRow = Instance.new("Frame")
	CenterBadgesRow.Name = "CenterBadgesRow"
	CenterBadgesRow.Position = UDim2.fromOffset(0, 26)
	CenterBadgesRow.Size = UDim2.new(1, 0, 0, 20)
	CenterBadgesRow.BackgroundTransparency = 1
	CenterBadgesRow.ZIndex = 29
	CenterBadgesRow.Parent = StageHeader

	local CenterBadgesLayout = Instance.new("UIListLayout")
	CenterBadgesLayout.FillDirection = Enum.FillDirection.Horizontal
	CenterBadgesLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	CenterBadgesLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	CenterBadgesLayout.SortOrder = Enum.SortOrder.LayoutOrder
	CenterBadgesLayout.Padding = UDim.new(0, 6)
	CenterBadgesLayout.Parent = CenterBadgesRow

	local ThemeBannerFrame = Instance.new("Frame")
	ThemeBannerFrame.Name = "ThemeBannerFrame"
	ThemeBannerFrame.LayoutOrder = 1
	ThemeBannerFrame.Size = UDim2.fromOffset(112, 20)
	ThemeBannerFrame.BackgroundTransparency = 1
	ThemeBannerFrame.ZIndex = 30
	ThemeBannerFrame.Parent = CenterBadgesRow

	local ElementBadgeHost = Instance.new("Frame")
	ElementBadgeHost.Name = "ElementBadgeHost"
	ElementBadgeHost.LayoutOrder = 2
	ElementBadgeHost.Size = UDim2.fromOffset(20, 20)
	ElementBadgeHost.BackgroundTransparency = 1
	ElementBadgeHost.Visible = false
	ElementBadgeHost.ZIndex = 30
	ElementBadgeHost.Parent = CenterBadgesRow

	local CenterRarityHost = Instance.new("Frame")
	CenterRarityHost.Name = "CenterRarityHost"
	CenterRarityHost.LayoutOrder = 3
	CenterRarityHost.Size = UDim2.fromOffset(16, 16)
	CenterRarityHost.BackgroundTransparency = 1
	CenterRarityHost.ZIndex = 30
	CenterRarityHost.Parent = CenterBadgesRow

	-- Pilule compacte affichant le nombre et le nom des synergies actives sur la plante
	local SynergyBadgePill = Instance.new("Frame")
	SynergyBadgePill.Name = "SynergyBadgePill"
	SynergyBadgePill.LayoutOrder = 4
	SynergyBadgePill.Size = UDim2.fromOffset(0, 18)
	SynergyBadgePill.AutomaticSize = Enum.AutomaticSize.X
	SynergyBadgePill.BackgroundColor3 = GW2.SlateCard
	SynergyBadgePill.BorderSizePixel = 0
	SynergyBadgePill.Visible = false
	SynergyBadgePill.ZIndex = 30
	SynergyBadgePill.Parent = CenterBadgesRow
	addCorner(SynergyBadgePill, 999)
	addStroke(SynergyBadgePill, GW2.GoldBg, 1.3, 0.1)
	addPadding(SynergyBadgePill, 0, 7, 0, 7)

	local SynergyBadgeLabel = Instance.new("TextLabel")
	SynergyBadgeLabel.Name = "Label"
	SynergyBadgeLabel.BackgroundTransparency = 1
	SynergyBadgeLabel.Size = UDim2.fromOffset(0, 18)
	SynergyBadgeLabel.AutomaticSize = Enum.AutomaticSize.X
	SynergyBadgeLabel.Font = Enum.Font.GothamBlack
	SynergyBadgeLabel.TextSize = 10
	SynergyBadgeLabel.TextColor3 = GW2.GoldText
	SynergyBadgeLabel.Text = ""
	SynergyBadgeLabel.ZIndex = 31
	SynergyBadgeLabel.Parent = SynergyBadgePill

	-- Zone centrale : 3 slots gauche + Viewport 3D sur HoloPedestal_GW2 + 3 slots droite
	local StageMiddle = Instance.new("Frame")
	StageMiddle.Name = "StageMiddle"
	StageMiddle.Position = UDim2.fromOffset(0, 50)
	StageMiddle.Size = UDim2.new(1, 0, 1, -138)
	StageMiddle.BackgroundTransparency = 1
	StageMiddle.ZIndex = 24
	StageMiddle.Parent = RightStageContent

	-- Calque des 6 connecteurs pointillés fins bleu-acier (ou or sur le slot actif)
	local ConnectorsLayer = Instance.new("Frame")
	ConnectorsLayer.Name = "ConnectorsLayer"
	ConnectorsLayer.Size = UDim2.fromScale(1, 1)
	ConnectorsLayer.BackgroundTransparency = 1
	ConnectorsLayer.ZIndex = 24
	ConnectorsLayer.Parent = StageMiddle

	local LeftSlotsCol = Instance.new("Frame")
	LeftSlotsCol.Name = "LeftSlotsCol"
	LeftSlotsCol.Position = UDim2.fromScale(0.01, 0)
	LeftSlotsCol.Size = UDim2.fromScale(0.22, 1)
	LeftSlotsCol.BackgroundTransparency = 1
	LeftSlotsCol.ZIndex = 26
	LeftSlotsCol.Parent = StageMiddle

	local RightSlotsCol = Instance.new("Frame")
	RightSlotsCol.Name = "RightSlotsCol"
	RightSlotsCol.AnchorPoint = Vector2.new(1, 0)
	RightSlotsCol.Position = UDim2.fromScale(0.99, 0)
	RightSlotsCol.Size = UDim2.fromScale(0.22, 1)
	RightSlotsCol.BackgroundTransparency = 1
	RightSlotsCol.ZIndex = 26
	RightSlotsCol.Parent = StageMiddle

	-- Scène 3D centrale : HoloPedestal_GW2 statique + OrganViewportPreview transparent
	local CenterStage = Instance.new("Frame")
	CenterStage.Name = "CenterStage"
	CenterStage.AnchorPoint = Vector2.new(0.5, 0.5)
	CenterStage.Position = UDim2.fromScale(0.5, 0.5)
	CenterStage.Size = UDim2.fromScale(0.56, 1)
	CenterStage.BackgroundTransparency = 1
	CenterStage.ZIndex = 25
	CenterStage.Parent = StageMiddle

	local holoPedestalFrame = Skin.ApplyHoloPedestal(CenterStage, {
		name = "LabHoloPedestal",
		size = UDim2.new(0.78, 0, 0, 72),
		position = UDim2.fromScale(0.5, 0.87),
		anchorPoint = Vector2.new(0.5, 0.5),
		zIndex = 25,
		rotationSpeedDeg = 0,
		imageTransparency = 0.04,
	})
	if holoPedestalFrame then
		local holoConstraint = Instance.new("UISizeConstraint")
		holoConstraint.MinSize = Vector2.new(108, 36)
		holoConstraint.MaxSize = Vector2.new(230, 74)
		holoConstraint.Parent = holoPedestalFrame

		local holoImg = holoPedestalFrame:FindFirstChild("HoloRingImage")
		if holoImg and holoImg:IsA("ImageLabel") then
			holoImg.ScaleType = Enum.ScaleType.Stretch
		end
	end

	local ViewportCard = Instance.new("Frame")
	ViewportCard.Name = "ViewportCard"
	ViewportCard.AnchorPoint = Vector2.new(0.5, 0.5)
	ViewportCard.Position = UDim2.fromScale(0.5, 0.46)
	ViewportCard.Size = UDim2.fromScale(1, 0.92)
	ViewportCard.BackgroundTransparency = 1
	ViewportCard.BorderSizePixel = 0
	ViewportCard.ZIndex = 26
	ViewportCard.Parent = CenterStage

	local ViewportCardPulseScale = Instance.new("UIScale")
	ViewportCardPulseScale.Name = "ViewportCardPulseScale"
	ViewportCardPulseScale.Scale = 1
	ViewportCardPulseScale.Parent = ViewportCard

	local viewportPreview = OrganViewportPreview.Create(ViewportCard)
	panelTrove:Add(function()
		if viewportPreview and typeof(viewportPreview.Destroy) == "function" then
			viewportPreview.Destroy()
		end
	end)

	if viewportPreview and viewportPreview.Viewport then
		viewportPreview.Viewport.BackgroundTransparency = 1
		viewportPreview.Viewport.Ambient = Color3.fromRGB(205, 218, 236)
		viewportPreview.Viewport.LightColor = Color3.fromRGB(255, 250, 240)
		viewportPreview.Viewport.ZIndex = 27
		local previewCam = viewportPreview.Viewport:FindFirstChild("PreviewCamera")
		if previewCam and previewCam:IsA("Camera") then
			previewCam.FieldOfView = 30
		end
		local previewWorld = viewportPreview.Viewport:FindFirstChild("PreviewWorld")
		if previewWorld then
			local internalPedestal = previewWorld:FindFirstChild("LabPedestal")
			if internalPedestal and internalPedestal:IsA("BasePart") then
				internalPedestal.Transparency = 1
			end
		end
	end

	-- Synchronise l'état visuel du bouton Vue Explosée (`🧩 Éclater` / `🧩 Assembler`)
	local function syncExplodeButton()
		local isExp = typeof(viewportPreview.IsExploded) == "function" and viewportPreview.IsExploded()
		ExplodeToggleBtn.Text = if isExp then "🧩 Assembler" else "🧩 Éclater"
		applyButtonVariant(ExplodeToggleBtn, if isExp then "Gold" else "Slate", { sliceScale = 0.28 })
	end

	panelTrove:Connect(ExplodeToggleBtn.MouseButton1Click, function()
		if typeof(viewportPreview.IsAnimating) == "function" and viewportPreview.IsAnimating() then
			return
		end
		AudioManager.PlayUI("Click")
		local currentlyExploded = typeof(viewportPreview.IsExploded) == "function" and viewportPreview.IsExploded()
		if typeof(viewportPreview.SetExploded) == "function" then
			viewportPreview.SetExploded(not currentlyExploded, false)
		end
		syncExplodeButton()
	end)

	panelTrove:Connect(SpinToggleBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		local nextSpin = not viewportPreview.IsSpinEnabled()
		viewportPreview.SetSpinEnabled(nextSpin)
		applyButtonVariant(SpinToggleBtn, if nextSpin then "Slate" else "Muted", { sliceScale = 0.28 })
	end)

	-- Pied de scène INTÉGRÉ À L'INTÉRIEUR DU CADRE (84 px nominal, 64 px compact mobile)
	local StageFooter = Instance.new("Frame")
	StageFooter.Name = "StageFooter"
	StageFooter.AnchorPoint = Vector2.new(0, 1)
	StageFooter.Position = UDim2.fromScale(0, 1)
	StageFooter.Size = UDim2.new(1, 0, 0, 84)
	StageFooter.BackgroundTransparency = 1
	StageFooter.ZIndex = 28
	StageFooter.Parent = RightStageContent

	-- Barre d'aperçu comparatif `Avant → Après` (au-dessus de `GraftConfirmBtn`)
	local GraftPreviewBar = Instance.new("Frame")
	GraftPreviewBar.Name = "GraftPreviewBar"
	GraftPreviewBar.Position = UDim2.fromOffset(0, 0)
	GraftPreviewBar.Size = UDim2.new(1, 0, 0, 34)
	GraftPreviewBar.BackgroundColor3 = GW2.SlateDeep
	GraftPreviewBar.ZIndex = 28
	GraftPreviewBar.Parent = StageFooter
	Skin.ApplyInsetSkin(GraftPreviewBar, { sliceScale = 0.35 })

	local GraftPreviewContent = createPaddedContent(GraftPreviewBar, 2, 10, 2, 10)

	local GraftPreviewLabel = Instance.new("TextLabel")
	GraftPreviewLabel.Name = "GraftPreviewLabel"
	GraftPreviewLabel.BackgroundTransparency = 1
	GraftPreviewLabel.Size = UDim2.fromScale(1, 1)
	GraftPreviewLabel.Font = Enum.Font.GothamBold
	GraftPreviewLabel.RichText = true
	GraftPreviewLabel.TextScaled = true
	GraftPreviewLabel.TextXAlignment = Enum.TextXAlignment.Center
	GraftPreviewLabel.TextYAlignment = Enum.TextYAlignment.Center
	GraftPreviewLabel.TextColor3 = GW2.TextSecondary
	GraftPreviewLabel.Text = "Clique sur un organe pour comparer Avant → Après"
	GraftPreviewLabel.ZIndex = 29
	GraftPreviewLabel.Parent = GraftPreviewContent
	addTextSizeConstraint(GraftPreviewLabel, 8, 12)

	local GraftActionRow = Instance.new("Frame")
	GraftActionRow.Name = "GraftActionRow"
	GraftActionRow.AnchorPoint = Vector2.new(0.5, 1)
	GraftActionRow.Position = UDim2.new(0.5, 0, 1, -2)
	GraftActionRow.Size = UDim2.new(1, 0, 0, 42)
	GraftActionRow.BackgroundTransparency = 1
	GraftActionRow.ZIndex = 29
	GraftActionRow.Parent = StageFooter

	-- Badge Bon ADN -50 % Cash (issu de `weedProgress.dnaVouchers` / `labDiscountVouchers`)
	local DnaVoucherBadge = Instance.new("Frame")
	DnaVoucherBadge.Name = "DnaVoucherBadge"
	DnaVoucherBadge.AnchorPoint = Vector2.new(0, 0.5)
	DnaVoucherBadge.Position = UDim2.fromScale(0, 0.5)
	DnaVoucherBadge.Size = UDim2.fromOffset(112, 34)
	DnaVoucherBadge.BackgroundColor3 = GW2.GoldBg
	DnaVoucherBadge.BorderSizePixel = 0
	DnaVoucherBadge.Visible = false
	DnaVoucherBadge.ZIndex = 30
	DnaVoucherBadge.Parent = GraftActionRow
	addCorner(DnaVoucherBadge, 8)
	addStroke(DnaVoucherBadge, GW2.GoldStroke, 1.5, 0.08)

	local DnaVoucherLabel = Instance.new("TextLabel")
	DnaVoucherLabel.Name = "Label"
	DnaVoucherLabel.BackgroundTransparency = 1
	DnaVoucherLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	DnaVoucherLabel.Position = UDim2.fromScale(0.5, 0.5)
	DnaVoucherLabel.Size = UDim2.fromScale(0.92, 0.84)
	DnaVoucherLabel.Font = Enum.Font.GothamBlack
	DnaVoucherLabel.TextScaled = true
	DnaVoucherLabel.TextColor3 = GW2.TextOnGold
	DnaVoucherLabel.Text = "🎟️ BON -50% CASH"
	DnaVoucherLabel.ZIndex = 31
	DnaVoucherLabel.Parent = DnaVoucherBadge
	addTextSizeConstraint(DnaVoucherLabel, 7, 11)

	local GraftConfirmBtn = Instance.new("TextButton")
	GraftConfirmBtn.Name = "GraftConfirmBtn"
	GraftConfirmBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	GraftConfirmBtn.Position = UDim2.fromScale(0.5, 0.5)
	GraftConfirmBtn.Size = UDim2.new(0.76, 0, 0, 42)
	GraftConfirmBtn.BackgroundColor3 = GW2.SlateCard
	GraftConfirmBtn.Font = Enum.Font.GothamBlack
	GraftConfirmBtn.TextScaled = true
	GraftConfirmBtn.TextColor3 = GW2.TextPrimary
	GraftConfirmBtn.Text = "Sélectionne un organe à greffer"
	GraftConfirmBtn.ZIndex = 29
	GraftConfirmBtn.Parent = GraftActionRow
	addTextSizeConstraint(GraftConfirmBtn, 9, 16)
	applyButtonVariant(GraftConfirmBtn, "Slate")

	local GraftBtnConstraint = Instance.new("UISizeConstraint")
	GraftBtnConstraint.MinSize = Vector2.new(140, 24)
	GraftBtnConstraint.MaxSize = Vector2.new(440, 44)
	GraftBtnConstraint.Parent = GraftConfirmBtn

	local GraftBtnScale = Instance.new("UIScale")
	GraftBtnScale.Name = "GraftBtnScale"
	GraftBtnScale.Scale = 1
	GraftBtnScale.Parent = GraftConfirmBtn

	local activeTweens: { [Instance]: Tween } = {}
	local function playScaleBounce(scaleObj: UIScale, startScale: number, duration: number)
		local prev = activeTweens[scaleObj]
		if prev then
			prev:Cancel()
			activeTweens[scaleObj] = nil
		end
		scaleObj.Scale = startScale
		local tw = TweenService:Create(
			scaleObj,
			TweenInfo.new(duration, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		)
		activeTweens[scaleObj] = tw
		tw.Completed:Connect(function()
			if activeTweens[scaleObj] == tw then
				activeTweens[scaleObj] = nil
			end
		end)
		tw:Play()
	end

	local function pulseLabBorderAndCard(isHybrid: boolean, intensity: number)
		local pulseCol = if isHybrid then GW2.GoldBg else GW2.GreenBg
		local dur = if intensity >= 1.4 then 0.48 else 0.36
		local cardPeak = 1 + 0.045 * math.clamp(intensity, 0.25, 1.8)
		playScaleBounce(ViewportCardPulseScale, cardPeak, dur * 0.72)

		local peakThick = if intensity >= 1.4 then 4.0 elseif intensity >= 0.6 then 3.0 else 1.8
		local peakTrans = if intensity >= 1.4 then 0.12 elseif intensity >= 0.6 then 0.22 else 0.52

		local function animBorder(frame: Frame, stroke: UIStroke)
			local prev = activeTweens[stroke]
			if prev then
				prev:Cancel()
				activeTweens[stroke] = nil
			end
			stroke.Color = pulseCol
			stroke.Thickness = peakThick
			stroke.Transparency = peakTrans
			frame.Visible = true
			local tw = TweenService:Create(
				stroke,
				TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Thickness = 0, Transparency = 1 }
			)
			activeTweens[stroke] = tw
			tw.Completed:Connect(function()
				if activeTweens[stroke] == tw then
					activeTweens[stroke] = nil
					stroke.Thickness = 0
					stroke.Transparency = 1
					frame.Visible = false
				end
			end)
			tw:Play()
		end

		animBorder(LabBorderGlow, LabBorderStroke)
		animBorder(MachineBorderGlow, MachineBorderStroke)
	end

	local function resetLabJuiceOverlays()
		for _, target in ipairs({
			GraftSuccessFlash :: Instance,
			LabBorderStroke :: Instance,
			MachineBorderStroke :: Instance,
			ViewportCardPulseScale :: Instance,
		}) do
			local tw = activeTweens[target]
			if tw then
				tw:Cancel()
				activeTweens[target] = nil
			end
		end
		GraftSuccessFlash.BackgroundTransparency = 1
		GraftSuccessFlash.Visible = false
		LabBorderStroke.Thickness = 0
		LabBorderStroke.Transparency = 1
		LabBorderGlow.Visible = false
		MachineBorderStroke.Thickness = 0
		MachineBorderStroke.Transparency = 1
		MachineBorderGlow.Visible = false
		ViewportCardPulseScale.Scale = 1
	end

	local function flashGraftSuccess(isHybrid: boolean)
		local profile = JuiceConfig.GetEffectiveProfile(nil, "Eleve")
		local intensity = tonumber(profile.labSquashAndBurst) or 1.0

		local prev = activeTweens[GraftSuccessFlash]
		if prev then
			prev:Cancel()
			activeTweens[GraftSuccessFlash] = nil
		end
		-- Modulation GW2 Or / Vert (STRICTEMENT jamais de flash blanc)
		GraftSuccessFlash.BackgroundColor3 = if isHybrid then GW2.GoldBg else GW2.GreenBg
		GraftSuccessFlash.BackgroundTransparency = if intensity >= 1.4
			then (if isHybrid then 0.42 else 0.48)
			elseif intensity >= 0.6 then (if isHybrid then 0.52 else 0.58)
			else 0.74
		GraftSuccessFlash.Visible = true
		local dur = if intensity >= 1.4 then 0.48 else 0.38
		local tw = TweenService:Create(
			GraftSuccessFlash,
			TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 }
		)
		activeTweens[GraftSuccessFlash] = tw
		tw.Completed:Connect(function()
			if activeTweens[GraftSuccessFlash] == tw then
				activeTweens[GraftSuccessFlash] = nil
				GraftSuccessFlash.Visible = false
			end
		end)
		tw:Play()
		pulseLabBorderAndCard(isHybrid, intensity)
	end

	-- Table persistante des 6 slots radiaux unifiés ardoise/or (déclarée avant le layout responsive)
	local radialSlotRefs: { [string]: RadialSlotRef } = {}

	-- Déclarations anticipées pour les tweens Popover & layout responsive (Gènes / Fusion)
	local DonorPopoverBackdrop: TextButton
	local DonorPopoverPanel: Frame
	local DonorPopoverConstraint: UISizeConstraint
	local GenesPadding: UIPadding?
	local MachinePreviewCardRef: Frame?
	local GenesAndBankScrollRef: ScrollingFrame?
	local FusionPadding: UIPadding?
	local FusionDescCardRef: Frame?
	local FusionParentsRowRef: Frame?
	local HybridRecipeHintCardRef: Frame?
	local AbsorbToggleBtnRef: TextButton?
	local HybridizeButtonRef: TextButton?
	local HybridBtnConstraintRef: UISizeConstraint?
	local fusionParentCardRefs: {
		{
			portrait: Frame,
			nameLbl: TextLabel,
			hintLbl: TextLabel,
			useBtn: TextButton,
		}
	} =
		{}

	-- Compactage responsive mobile (`800×360` où `ScreenGui = 705×280`) et fallback compact `RightStage < 280 px`
	local function applyResponsiveStageLayout()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ctx.ScreenGui.AbsoluteSize.Y
		local guiH = ctx.ScreenGui.AbsoluteSize.Y
		local isSmallViewport = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)

		if isSmallViewport then
			MachinePanel.Size = UDim2.fromScale(0.95, 0.96)
			MachineSizeConstraint.MinSize = Vector2.new(300, 268)
			HeaderRibbon.AnchorPoint = Vector2.new(0.5, 0)
			HeaderRibbon.Position = UDim2.new(0.5, 0, 0, 2)
			HeaderRibbon.Size = UDim2.new(0.42, 0, 0, 26)
			HeaderRibbonConstraint.MinSize = Vector2.new(136, 24)
			CloseButton.Size = UDim2.fromOffset(24, 24)
			CloseButton.Position = UDim2.new(1, -12, 0, 6)
			SubHeaderBar.Position = UDim2.fromOffset(12, 32)
			SubHeaderBar.Size = UDim2.new(1, -24, 0, 24)
			ResourcesRow.Size = UDim2.new(0.34, -4, 0, 24)
			CashPillConstraint.MinSize = Vector2.new(60, 22)
			PartsPillConstraint.MinSize = Vector2.new(44, 22)
			TabBar.Size = UDim2.new(0.65, 0, 0, 24)
			BodyContainer.Position = UDim2.fromOffset(12, 58)
			BodyContainer.Size = UDim2.new(1, -24, 1, -70)

			RightStagePadding.PaddingTop = UDim.new(0, 4)
			RightStagePadding.PaddingBottom = UDim.new(0, 4)
			RightStagePadding.PaddingLeft = UDim.new(0, 8)
			RightStagePadding.PaddingRight = UDim.new(0, 8)

			-- En-tête compact 1 ligne (titre + badges élément/rareté + Éclater + 360°) sans collision avec StageMiddle
			StageHeader.Size = UDim2.new(1, 0, 0, 26)
			ViewportSeedTitle.Position = UDim2.fromOffset(0, 2)
			ViewportSeedTitle.Size = UDim2.new(1, -172, 0, 22)
			ViewportSeedTitle.TextXAlignment = Enum.TextXAlignment.Left
			ThemeBannerFrame.Visible = false
			CenterBadgesRow.AnchorPoint = Vector2.new(1, 0.5)
			CenterBadgesRow.Position = UDim2.new(1, -126, 0.5, 0)
			CenterBadgesRow.Size = UDim2.fromOffset(42, 20)
			ExplodeToggleBtn.Size = UDim2.fromOffset(78, 20)
			ExplodeToggleBtn.Position = UDim2.new(1, -44, 0, 3)
			SpinToggleBtn.Size = UDim2.fromOffset(40, 20)
			SpinToggleBtn.Position = UDim2.new(1, 0, 0, 3)

			StageFooter.Size = UDim2.new(1, 0, 0, 42)
			GraftPreviewBar.Size = UDim2.new(1, 0, 0, 15)
			GraftActionRow.Size = UDim2.new(1, 0, 0, 25)
			DnaVoucherBadge.Size = UDim2.fromOffset(78, 23)
			GraftBtnConstraint.MinSize = Vector2.new(120, 22)
			if DnaVoucherBadge.Visible then
				GraftConfirmBtn.AnchorPoint = Vector2.new(1, 0.5)
				GraftConfirmBtn.Position = UDim2.fromScale(1, 0.5)
				GraftConfirmBtn.Size = UDim2.new(1, -84, 0, 24)
			else
				GraftConfirmBtn.AnchorPoint = Vector2.new(0.5, 0.5)
				GraftConfirmBtn.Position = UDim2.fromScale(0.5, 0.5)
				GraftConfirmBtn.Size = UDim2.new(0.80, 0, 0, 25)
			end

			-- Libère ~125 px verticaux pour les 3 lignes de slots (`3 × 34 = 102 px`, >= 6 px d'écart)
			StageMiddle.Position = UDim2.fromOffset(0, 28)
			StageMiddle.Size = UDim2.new(1, 0, 1, -72)

			LeftSlotsCol.Size = UDim2.fromScale(0.25, 1)
			RightSlotsCol.Size = UDim2.fromScale(0.25, 1)
			CenterStage.Size = UDim2.fromScale(0.48, 1)

			if DonorPopoverPanel and DonorPopoverConstraint then
				DonorPopoverPanel.Size = UDim2.fromScale(0.88, 0.90)
				DonorPopoverConstraint.MinSize = Vector2.new(280, 236)
			end
			for _, ref in pairs(radialSlotRefs) do
				ref.slotConstraint.MinSize = Vector2.new(32, 32)
				ref.slotConstraint.MaxSize = Vector2.new(35, 35)
				ref.button.Size = UDim2.fromOffset(34, 34)
				ref.slotPadding.PaddingTop = UDim.new(0, 2)
				ref.slotPadding.PaddingBottom = UDim.new(0, 2)
				ref.slotPadding.PaddingLeft = UDim.new(0, 2)
				ref.slotPadding.PaddingRight = UDim.new(0, 2)
				ref.slotLabelConstraint.MinTextSize = 7
				ref.slotLabelConstraint.MaxTextSize = 10
			end

			if GenesPadding and MachinePreviewCardRef and GenesAndBankScrollRef then
				GenesPadding.PaddingTop = UDim.new(0, 6)
				GenesPadding.PaddingBottom = UDim.new(0, 6)
				GenesPadding.PaddingLeft = UDim.new(0, 8)
				GenesPadding.PaddingRight = UDim.new(0, 8)
				MachinePreviewCardRef.Size = UDim2.new(1, 0, 0, 72)
				GenesAndBankScrollRef.Position = UDim2.fromOffset(0, 78)
				GenesAndBankScrollRef.Size = UDim2.new(1, 0, 1, -78)
			end

			if
				FusionPadding
				and FusionDescCardRef
				and FusionParentsRowRef
				and HybridRecipeHintCardRef
				and AbsorbToggleBtnRef
				and HybridizeButtonRef
				and HybridBtnConstraintRef
			then
				FusionPadding.PaddingTop = UDim.new(0, 5)
				FusionPadding.PaddingBottom = UDim.new(0, 5)
				FusionPadding.PaddingLeft = UDim.new(0, 8)
				FusionPadding.PaddingRight = UDim.new(0, 8)
				FusionDescCardRef.Size = UDim2.new(1, 0, 0, 22)
				FusionParentsRowRef.Position = UDim2.fromOffset(0, 26)
				FusionParentsRowRef.Size = UDim2.new(1, 0, 0, 62)
				HybridRecipeHintCardRef.Position = UDim2.fromOffset(0, 92)
				HybridRecipeHintCardRef.Size = UDim2.new(1, 0, 0, 28)
				AbsorbToggleBtnRef.Position = UDim2.fromOffset(0, 124)
				AbsorbToggleBtnRef.Size = UDim2.new(1, 0, 0, 26)
				HybridizeButtonRef.Position = UDim2.fromScale(0.5, 1)
				HybridizeButtonRef.Size = UDim2.new(0.76, 0, 0, 32)
				HybridBtnConstraintRef.MinSize = Vector2.new(150, 26)
				for _, cardRef in ipairs(fusionParentCardRefs) do
					cardRef.portrait.Size = UDim2.fromOffset(38, 38)
					cardRef.nameLbl.Position = UDim2.fromOffset(44, 16)
					cardRef.nameLbl.Size = UDim2.new(1, -46, 0, 22)
					cardRef.hintLbl.Position = UDim2.new(0, 44, 1, 0)
					cardRef.hintLbl.Size = UDim2.new(1, -46, 0, 12)
					cardRef.useBtn.Size = UDim2.fromOffset(44, 18)
				end
			end
		else
			MachinePanel.Size = UDim2.fromScale(0.84, 0.80)
			MachineSizeConstraint.MinSize = Vector2.new(320, 300)
			HeaderRibbon.AnchorPoint = Vector2.new(0.5, 0)
			HeaderRibbon.Size = UDim2.new(0.42, 0, 0, 44)
			HeaderRibbon.Position = UDim2.new(0.5, 0, 0, -6)
			HeaderRibbonConstraint.MinSize = Vector2.new(150, 36)
			CloseButton.Size = UDim2.fromOffset(38, 38)
			CloseButton.Position = UDim2.new(1, -14, 0, 12)
			SubHeaderBar.Position = UDim2.fromOffset(20, 46)
			SubHeaderBar.Size = UDim2.new(1, -40, 0, 40)
			ResourcesRow.Size = UDim2.new(0.34, -6, 0, 34)
			CashPillConstraint.MinSize = Vector2.new(76, 30)
			PartsPillConstraint.MinSize = Vector2.new(54, 30)
			TabBar.Size = UDim2.new(0.65, 0, 0, 34)
			BodyContainer.Position = UDim2.fromOffset(20, 94)
			BodyContainer.Size = UDim2.new(1, -40, 1, -110)

			RightStagePadding.PaddingTop = UDim.new(0, 8)
			RightStagePadding.PaddingBottom = UDim.new(0, 8)
			RightStagePadding.PaddingLeft = UDim.new(0, 12)
			RightStagePadding.PaddingRight = UDim.new(0, 12)

			ViewportSeedTitle.Position = UDim2.fromOffset(0, 0)
			ViewportSeedTitle.TextXAlignment = Enum.TextXAlignment.Center
			ThemeBannerFrame.Visible = true
			CenterBadgesRow.AnchorPoint = Vector2.new(0, 0)

			LeftSlotsCol.Size = UDim2.fromScale(0.22, 1)
			RightSlotsCol.Size = UDim2.fromScale(0.22, 1)
			CenterStage.Size = UDim2.fromScale(0.56, 1)

			if DonorPopoverPanel and DonorPopoverConstraint then
				DonorPopoverPanel.Size = UDim2.fromScale(0.76, 0.80)
				DonorPopoverConstraint.MinSize = Vector2.new(290, 260)
			end
			for _, ref in pairs(radialSlotRefs) do
				ref.slotConstraint.MinSize = Vector2.new(22, 22)
				ref.slotConstraint.MaxSize = Vector2.new(74, 74)
				ref.button.Size = UDim2.fromScale(0.92, 0.90)
				ref.slotPadding.PaddingTop = UDim.new(0, 5)
				ref.slotPadding.PaddingBottom = UDim.new(0, 5)
				ref.slotPadding.PaddingLeft = UDim.new(0, 5)
				ref.slotPadding.PaddingRight = UDim.new(0, 5)
				ref.slotLabelConstraint.MinTextSize = 8
				ref.slotLabelConstraint.MaxTextSize = 11
			end

			if GenesPadding and MachinePreviewCardRef and GenesAndBankScrollRef then
				GenesPadding.PaddingTop = UDim.new(0, 10)
				GenesPadding.PaddingBottom = UDim.new(0, 10)
				GenesPadding.PaddingLeft = UDim.new(0, 12)
				GenesPadding.PaddingRight = UDim.new(0, 12)
				MachinePreviewCardRef.Size = UDim2.new(1, 0, 0, 92)
				GenesAndBankScrollRef.Position = UDim2.fromOffset(0, 100)
				GenesAndBankScrollRef.Size = UDim2.new(1, 0, 1, -100)
			end

			if
				FusionPadding
				and FusionDescCardRef
				and FusionParentsRowRef
				and HybridRecipeHintCardRef
				and AbsorbToggleBtnRef
				and HybridizeButtonRef
				and HybridBtnConstraintRef
			then
				FusionPadding.PaddingTop = UDim.new(0, 10)
				FusionPadding.PaddingBottom = UDim.new(0, 10)
				FusionPadding.PaddingLeft = UDim.new(0, 12)
				FusionPadding.PaddingRight = UDim.new(0, 12)
				FusionDescCardRef.Size = UDim2.new(1, 0, 0, 40)
				FusionParentsRowRef.Position = UDim2.fromOffset(0, 48)
				FusionParentsRowRef.Size = UDim2.new(1, 0, 0, 96)
				HybridRecipeHintCardRef.Position = UDim2.fromOffset(0, 152)
				HybridRecipeHintCardRef.Size = UDim2.new(1, 0, 0, 48)
				AbsorbToggleBtnRef.Position = UDim2.fromOffset(0, 208)
				AbsorbToggleBtnRef.Size = UDim2.new(1, 0, 0, 38)
				HybridizeButtonRef.Position = UDim2.new(0.5, 0, 1, -2)
				HybridizeButtonRef.Size = UDim2.new(0.72, 0, 0, 42)
				HybridBtnConstraintRef.MinSize = Vector2.new(180, 36)
				for _, cardRef in ipairs(fusionParentCardRefs) do
					cardRef.portrait.Size = UDim2.fromOffset(52, 52)
					cardRef.nameLbl.Position = UDim2.fromOffset(58, 20)
					cardRef.nameLbl.Size = UDim2.new(1, -62, 0, 36)
					cardRef.hintLbl.Position = UDim2.new(0, 58, 1, 0)
					cardRef.hintLbl.Size = UDim2.new(1, -62, 0, 14)
					cardRef.useBtn.Size = UDim2.fromOffset(52, 22)
				end
			end

			local stageH = RightStage.AbsoluteSize.Y
			local isCompact = stageH > 0 and stageH < 280
			if isCompact then
				StageHeader.Size = UDim2.new(1, 0, 0, 40)
				ViewportSeedTitle.Size = UDim2.new(1, -148, 0, 20)
				ExplodeToggleBtn.Size = UDim2.fromOffset(88, 20)
				ExplodeToggleBtn.Position = UDim2.new(1, -50, 0, 1)
				SpinToggleBtn.Size = UDim2.fromOffset(44, 20)
				SpinToggleBtn.Position = UDim2.new(1, 0, 0, 1)
				CenterBadgesRow.Position = UDim2.fromOffset(0, 21)
				CenterBadgesRow.Size = UDim2.new(1, 0, 0, 18)
				StageMiddle.Position = UDim2.fromOffset(0, 42)
				StageMiddle.Size = UDim2.new(1, 0, 1, -108)
				StageFooter.Size = UDim2.new(1, 0, 0, 64)
				GraftPreviewBar.Size = UDim2.new(1, 0, 0, 24)
				GraftActionRow.Size = UDim2.new(1, 0, 0, 34)
				DnaVoucherBadge.Size = UDim2.fromOffset(104, 30)
				GraftBtnConstraint.MinSize = Vector2.new(140, 26)
				if DnaVoucherBadge.Visible then
					GraftConfirmBtn.AnchorPoint = Vector2.new(1, 0.5)
					GraftConfirmBtn.Position = UDim2.fromScale(1, 0.5)
					GraftConfirmBtn.Size = UDim2.new(1, -110, 0, 34)
				else
					GraftConfirmBtn.AnchorPoint = Vector2.new(0.5, 0.5)
					GraftConfirmBtn.Position = UDim2.fromScale(0.5, 0.5)
					GraftConfirmBtn.Size = UDim2.new(0.78, 0, 0, 34)
				end
			else
				StageHeader.Size = UDim2.new(1, 0, 0, 48)
				ViewportSeedTitle.Size = UDim2.new(1, -154, 0, 24)
				ExplodeToggleBtn.Size = UDim2.fromOffset(92, 24)
				ExplodeToggleBtn.Position = UDim2.new(1, -54, 0, 2)
				SpinToggleBtn.Size = UDim2.fromOffset(48, 24)
				SpinToggleBtn.Position = UDim2.new(1, 0, 0, 2)
				CenterBadgesRow.Position = UDim2.fromOffset(0, 26)
				CenterBadgesRow.Size = UDim2.new(1, 0, 0, 20)
				StageMiddle.Position = UDim2.fromOffset(0, 50)
				StageMiddle.Size = UDim2.new(1, 0, 1, -138)
				StageFooter.Size = UDim2.new(1, 0, 0, 84)
				GraftPreviewBar.Size = UDim2.new(1, 0, 0, 34)
				GraftActionRow.Size = UDim2.new(1, 0, 0, 42)
				DnaVoucherBadge.Size = UDim2.fromOffset(112, 34)
				GraftBtnConstraint.MinSize = Vector2.new(150, 26)
				if DnaVoucherBadge.Visible then
					GraftConfirmBtn.AnchorPoint = Vector2.new(1, 0.5)
					GraftConfirmBtn.Position = UDim2.fromScale(1, 0.5)
					GraftConfirmBtn.Size = UDim2.new(1, -118, 0, 42)
				else
					GraftConfirmBtn.AnchorPoint = Vector2.new(0.5, 0.5)
					GraftConfirmBtn.Position = UDim2.fromScale(0.5, 0.5)
					GraftConfirmBtn.Size = UDim2.new(0.76, 0, 0, 42)
				end
			end
		end
	end

	panelTrove:Connect(RightStage:GetPropertyChangedSignal("AbsoluteSize"), applyResponsiveStageLayout)
	panelTrove:Connect(ctx.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), applyResponsiveStageLayout)
	local camInitStage = Workspace.CurrentCamera
	if camInitStage then
		panelTrove:Connect(camInitStage:GetPropertyChangedSignal("ViewportSize"), applyResponsiveStageLayout)
	end

	-- ========================================================================
	-- 5. POP-OVER SÉLECTEUR D'ESPÈCE DONNEUSE (CHARTE SOMBRE GW2)
	-- ========================================================================

	DonorPopoverBackdrop = Instance.new("TextButton")
	DonorPopoverBackdrop.Name = "DonorPopoverBackdrop"
	DonorPopoverBackdrop.Size = UDim2.fromScale(1, 1)
	DonorPopoverBackdrop.BackgroundColor3 = Color3.fromRGB(10, 18, 28)
	DonorPopoverBackdrop.BackgroundTransparency = 0.45
	DonorPopoverBackdrop.BorderSizePixel = 0
	DonorPopoverBackdrop.Text = ""
	DonorPopoverBackdrop.AutoButtonColor = false
	DonorPopoverBackdrop.Visible = false
	DonorPopoverBackdrop.ZIndex = 34
	DonorPopoverBackdrop.Parent = MachinePanel
	addCorner(DonorPopoverBackdrop, 14)

	DonorPopoverPanel = Instance.new("Frame")
	DonorPopoverPanel.Name = "DonorPopoverPanel"
	DonorPopoverPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	DonorPopoverPanel.Position = UDim2.fromScale(0.5, 0.5)
	DonorPopoverPanel.Size = UDim2.fromScale(0.76, 0.80)
	DonorPopoverPanel.BackgroundColor3 = GW2.SlatePanel
	DonorPopoverPanel.ZIndex = 35
	DonorPopoverPanel.Parent = DonorPopoverBackdrop
	Skin.ApplyPanelSkin(DonorPopoverPanel, { sliceScale = 0.48 })

	local PopoverAnimScale = Instance.new("UIScale")
	PopoverAnimScale.Name = "PopoverAnimScale"
	PopoverAnimScale.Scale = 1
	PopoverAnimScale.Parent = DonorPopoverPanel

	DonorPopoverConstraint = Instance.new("UISizeConstraint")
	DonorPopoverConstraint.MinSize = Vector2.new(290, 260)
	DonorPopoverConstraint.MaxSize = Vector2.new(540, 440)
	DonorPopoverConstraint.Parent = DonorPopoverPanel

	local DonorHeader = Instance.new("Frame")
	DonorHeader.Name = "DonorHeader"
	DonorHeader.Position = UDim2.fromOffset(18, 14)
	DonorHeader.Size = UDim2.new(1, -70, 0, 44)
	DonorHeader.BackgroundTransparency = 1
	DonorHeader.ZIndex = 36
	DonorHeader.Parent = DonorPopoverPanel

	local DonorOrganIconHost = Instance.new("Frame")
	DonorOrganIconHost.Name = "DonorOrganIconHost"
	DonorOrganIconHost.AnchorPoint = Vector2.new(0, 0.5)
	DonorOrganIconHost.Position = UDim2.fromScale(0, 0.5)
	DonorOrganIconHost.Size = UDim2.fromOffset(38, 38)
	DonorOrganIconHost.BackgroundTransparency = 1
	DonorOrganIconHost.ZIndex = 37
	DonorOrganIconHost.Parent = DonorHeader

	local DonorSlotTitle = Instance.new("TextLabel")
	DonorSlotTitle.Name = "DonorSlotTitle"
	DonorSlotTitle.BackgroundTransparency = 1
	DonorSlotTitle.Position = UDim2.fromOffset(46, 2)
	DonorSlotTitle.Size = UDim2.new(1, -48, 0, 20)
	DonorSlotTitle.Font = Enum.Font.GothamBlack
	DonorSlotTitle.TextScaled = true
	DonorSlotTitle.TextXAlignment = Enum.TextXAlignment.Left
	DonorSlotTitle.TextTruncate = Enum.TextTruncate.AtEnd
	DonorSlotTitle.TextColor3 = GW2.TextPrimary
	DonorSlotTitle.Text = "CORE — Visage / Cœur"
	DonorSlotTitle.ZIndex = 37
	DonorSlotTitle.Parent = DonorHeader
	addTextSizeConstraint(DonorSlotTitle, 11, 15)

	local DonorSlotSub = Instance.new("TextLabel")
	DonorSlotSub.Name = "DonorSlotSub"
	DonorSlotSub.BackgroundTransparency = 1
	DonorSlotSub.Position = UDim2.fromOffset(46, 23)
	DonorSlotSub.Size = UDim2.new(1, -48, 0, 18)
	DonorSlotSub.Font = Enum.Font.GothamBold
	DonorSlotSub.TextScaled = true
	DonorSlotSub.TextXAlignment = Enum.TextXAlignment.Left
	DonorSlotSub.TextTruncate = Enum.TextTruncate.AtEnd
	DonorSlotSub.TextColor3 = GW2.TextSecondary
	DonorSlotSub.Text = "Choisis une espèce donneuse pour prévisualiser en 3D"
	DonorSlotSub.ZIndex = 37
	DonorSlotSub.Parent = DonorHeader
	addTextSizeConstraint(DonorSlotSub, 9, 12)

	-- Bouton fermer encastré à l'intérieur du coin haut-droit du Pop-over
	local DonorCloseBtn = Instance.new("TextButton")
	DonorCloseBtn.Name = "DonorCloseBtn"
	DonorCloseBtn.AnchorPoint = Vector2.new(1, 0)
	DonorCloseBtn.Position = UDim2.new(1, -12, 0, 12)
	DonorCloseBtn.Size = UDim2.fromOffset(34, 34)
	DonorCloseBtn.BackgroundColor3 = GW2.RedBg
	DonorCloseBtn.Font = Enum.Font.GothamBlack
	DonorCloseBtn.TextSize = 16
	DonorCloseBtn.TextColor3 = WHITE_TEXT
	DonorCloseBtn.Text = "X"
	DonorCloseBtn.ZIndex = 39
	DonorCloseBtn.Parent = DonorPopoverPanel
	applyButtonVariant(DonorCloseBtn, "RedClose")

	local DonorListInset = Instance.new("Frame")
	DonorListInset.Name = "DonorListInset"
	DonorListInset.Position = UDim2.fromOffset(16, 64)
	DonorListInset.Size = UDim2.new(1, -32, 1, -122)
	DonorListInset.BackgroundColor3 = GW2.SlateDeep
	DonorListInset.ZIndex = 36
	DonorListInset.Parent = DonorPopoverPanel
	Skin.ApplyInsetSkin(DonorListInset, { sliceScale = 0.42 })

	local DonorListContent = createPaddedContent(DonorListInset, 8, 8, 8, 8)

	local DonorListScroll = Instance.new("ScrollingFrame")
	DonorListScroll.Name = "DonorListScroll"
	DonorListScroll.Size = UDim2.fromScale(1, 1)
	DonorListScroll.BackgroundTransparency = 1
	DonorListScroll.BorderSizePixel = 0
	DonorListScroll.ScrollBarThickness = 4
	DonorListScroll.ScrollBarImageColor3 = GW2.SteelMid
	DonorListScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	DonorListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	DonorListScroll.ZIndex = 37
	DonorListScroll.Parent = DonorListContent

	-- Zone basse du pop-over : affiche l'impact chiffré exact de la sélection courante
	local DonorPreviewFooter = Instance.new("Frame")
	DonorPreviewFooter.Name = "DonorPreviewFooter"
	DonorPreviewFooter.AnchorPoint = Vector2.new(0, 1)
	DonorPreviewFooter.Position = UDim2.new(0, 16, 1, -12)
	DonorPreviewFooter.Size = UDim2.new(1, -32, 0, 38)
	DonorPreviewFooter.BackgroundColor3 = GW2.SlateDeep
	DonorPreviewFooter.ZIndex = 36
	DonorPreviewFooter.Parent = DonorPopoverPanel
	Skin.ApplyInsetSkin(DonorPreviewFooter, { sliceScale = 0.35 })

	local DonorPreviewFooterContent = createPaddedContent(DonorPreviewFooter, 3, 10, 3, 10)
	local DonorPreviewFooterLabel = Instance.new("TextLabel")
	DonorPreviewFooterLabel.Name = "DonorPreviewFooterLabel"
	DonorPreviewFooterLabel.BackgroundTransparency = 1
	DonorPreviewFooterLabel.Size = UDim2.fromScale(1, 1)
	DonorPreviewFooterLabel.Font = Enum.Font.GothamBold
	DonorPreviewFooterLabel.RichText = true
	DonorPreviewFooterLabel.TextScaled = true
	DonorPreviewFooterLabel.TextXAlignment = Enum.TextXAlignment.Center
	DonorPreviewFooterLabel.TextColor3 = GW2.TextSecondary
	DonorPreviewFooterLabel.Text = "Sélectionne un donneur pour afficher le delta Avant → Après"
	DonorPreviewFooterLabel.ZIndex = 37
	DonorPreviewFooterLabel.Parent = DonorPreviewFooterContent
	addTextSizeConstraint(DonorPreviewFooterLabel, 8, 12)

	local popoverAnimToken = 0
	local function closeDonorPopover()
		popoverAnimToken += 1
		local prevPanelTw = activeTweens[PopoverAnimScale]
		if prevPanelTw then
			prevPanelTw:Cancel()
			activeTweens[PopoverAnimScale] = nil
		end
		local prevBgTw = activeTweens[DonorPopoverBackdrop]
		if prevBgTw then
			prevBgTw:Cancel()
			activeTweens[DonorPopoverBackdrop] = nil
		end
		PopoverAnimScale.Scale = 1
		DonorPopoverBackdrop.BackgroundTransparency = 0.45
		DonorPopoverBackdrop.Visible = false
	end

	local function openDonorPopover()
		popoverAnimToken += 1
		local token = popoverAnimToken
		local wasOpen = DonorPopoverBackdrop.Visible
		DonorPopoverBackdrop.Visible = true
		if wasOpen then
			return
		end
		DonorPopoverBackdrop.BackgroundTransparency = 1
		local bgTw = TweenService:Create(
			DonorPopoverBackdrop,
			TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.45 }
		)
		activeTweens[DonorPopoverBackdrop] = bgTw
		bgTw.Completed:Connect(function()
			if activeTweens[DonorPopoverBackdrop] == bgTw then
				activeTweens[DonorPopoverBackdrop] = nil
			end
			if popoverAnimToken == token then
				DonorPopoverBackdrop.BackgroundTransparency = 0.45
			end
		end)
		bgTw:Play()
		playScaleBounce(PopoverAnimScale, 0.88, 0.18)
	end

	panelTrove:Connect(DonorPopoverBackdrop.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		closeDonorPopover()
	end)
	panelTrove:Connect(DonorCloseBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		closeDonorPopover()
	end)

	-- ========================================================================
	-- 6. ONGLET 2 : GÈNES, FILE DE LOOT & BANQUE (`GenesTab` — SOMBRE GW2)
	-- ========================================================================

	local GenesTab = Instance.new("Frame")
	GenesTab.Name = "GenesTab"
	GenesTab.Size = UDim2.fromScale(1, 1)
	GenesTab.BackgroundColor3 = GW2.SlateDeep
	GenesTab.Visible = false
	GenesTab.ZIndex = 22
	GenesTab.Parent = RightStageHost
	Skin.ApplyInsetSkin(GenesTab, { sliceScale = 0.45 })

	local GenesContent, genesPad = createPaddedContent(GenesTab, 10, 12, 10, 12)
	GenesPadding = genesPad

	local MachinePreviewCard = Instance.new("Frame")
	MachinePreviewCard.Name = "MachinePreviewCard"
	MachinePreviewCard.Size = UDim2.new(1, 0, 0, 92)
	MachinePreviewCard.BackgroundColor3 = GW2.SlateCard
	MachinePreviewCard.ZIndex = 23
	MachinePreviewCard.Parent = GenesContent
	MachinePreviewCardRef = MachinePreviewCard
	applySlotActive(MachinePreviewCard, false)
	local MachinePreviewContent = createPaddedContent(MachinePreviewCard, 8, 10, 8, 10)

	local PreviewOrganIconHost = Instance.new("Frame")
	PreviewOrganIconHost.Name = "PreviewOrganIconHost"
	PreviewOrganIconHost.AnchorPoint = Vector2.new(0, 0.5)
	PreviewOrganIconHost.Position = UDim2.fromScale(0, 0.5)
	PreviewOrganIconHost.Size = UDim2.fromOffset(44, 44)
	PreviewOrganIconHost.BackgroundTransparency = 1
	PreviewOrganIconHost.ZIndex = 24
	PreviewOrganIconHost.Parent = MachinePreviewContent

	local PreviewOrganLabel = Instance.new("TextLabel")
	PreviewOrganLabel.Name = "PreviewOrganLabel"
	PreviewOrganLabel.BackgroundTransparency = 1
	PreviewOrganLabel.Position = UDim2.fromOffset(52, 0)
	PreviewOrganLabel.Size = UDim2.new(1, -190, 0, 18)
	PreviewOrganLabel.Font = Enum.Font.GothamBlack
	PreviewOrganLabel.TextSize = 12
	PreviewOrganLabel.TextXAlignment = Enum.TextXAlignment.Left
	PreviewOrganLabel.TextTruncate = Enum.TextTruncate.AtEnd
	PreviewOrganLabel.TextColor3 = GW2.GoldText
	PreviewOrganLabel.Text = "Organe : -"
	PreviewOrganLabel.ZIndex = 24
	PreviewOrganLabel.Parent = MachinePreviewContent

	local PreviewStatsLabel = Instance.new("TextLabel")
	PreviewStatsLabel.Name = "PreviewStatsLabel"
	PreviewStatsLabel.BackgroundTransparency = 1
	PreviewStatsLabel.Position = UDim2.fromOffset(52, 20)
	PreviewStatsLabel.Size = UDim2.new(1, -190, 0, 34)
	PreviewStatsLabel.Font = Enum.Font.GothamBold
	PreviewStatsLabel.TextSize = 11
	PreviewStatsLabel.TextWrapped = true
	PreviewStatsLabel.TextXAlignment = Enum.TextXAlignment.Left
	PreviewStatsLabel.TextYAlignment = Enum.TextYAlignment.Top
	PreviewStatsLabel.TextColor3 = GW2.TextPrimary
	PreviewStatsLabel.Text = "Sélectionne un gène pour prévisualiser l'évolution."
	PreviewStatsLabel.ZIndex = 24
	PreviewStatsLabel.Parent = MachinePreviewContent

	local PreviewRarityLabel = Instance.new("TextLabel")
	PreviewRarityLabel.Name = "PreviewRarityLabel"
	PreviewRarityLabel.BackgroundTransparency = 1
	PreviewRarityLabel.AnchorPoint = Vector2.new(0, 1)
	PreviewRarityLabel.Position = UDim2.new(0, 52, 1, 0)
	PreviewRarityLabel.Size = UDim2.new(1, -190, 0, 18)
	PreviewRarityLabel.Font = Enum.Font.GothamBlack
	PreviewRarityLabel.TextSize = 11
	PreviewRarityLabel.TextXAlignment = Enum.TextXAlignment.Left
	PreviewRarityLabel.TextTruncate = Enum.TextTruncate.AtEnd
	PreviewRarityLabel.TextColor3 = GW2.CyanText
	PreviewRarityLabel.Text = ""
	PreviewRarityLabel.ZIndex = 24
	PreviewRarityLabel.Parent = MachinePreviewContent

	local PreviewConfirmBtn = Instance.new("TextButton")
	PreviewConfirmBtn.Name = "PreviewConfirmBtn"
	PreviewConfirmBtn.AnchorPoint = Vector2.new(1, 0.5)
	PreviewConfirmBtn.Position = UDim2.fromScale(1, 0.5)
	PreviewConfirmBtn.Size = UDim2.fromOffset(132, 42)
	PreviewConfirmBtn.BackgroundColor3 = GW2.GreenBg
	PreviewConfirmBtn.Font = Enum.Font.GothamBlack
	PreviewConfirmBtn.TextScaled = true
	PreviewConfirmBtn.TextColor3 = WHITE_TEXT
	PreviewConfirmBtn.Text = "Confirmer"
	PreviewConfirmBtn.ZIndex = 24
	PreviewConfirmBtn.Parent = MachinePreviewContent
	addTextSizeConstraint(PreviewConfirmBtn, 10, 13)
	applyButtonVariant(PreviewConfirmBtn, "Green")

	local GenesAndBankScroll = Instance.new("ScrollingFrame")
	GenesAndBankScroll.Name = "GenesAndBankScroll"
	GenesAndBankScroll.Position = UDim2.fromOffset(0, 100)
	GenesAndBankScroll.Size = UDim2.new(1, 0, 1, -100)
	GenesAndBankScroll.BackgroundTransparency = 1
	GenesAndBankScroll.BorderSizePixel = 0
	GenesAndBankScroll.ScrollBarThickness = 4
	GenesAndBankScroll.ScrollBarImageColor3 = GW2.SteelMid
	GenesAndBankScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	GenesAndBankScroll.CanvasSize = UDim2.fromOffset(0, 0)
	GenesAndBankScroll.ZIndex = 23
	GenesAndBankScroll.Parent = GenesContent
	GenesAndBankScrollRef = GenesAndBankScroll

	local GenesBankLayout = Instance.new("UIListLayout")
	GenesBankLayout.SortOrder = Enum.SortOrder.LayoutOrder
	GenesBankLayout.Padding = UDim.new(0, 6)
	GenesBankLayout.Parent = GenesAndBankScroll

	-- ========================================================================
	-- 7. ONGLET 3 : FUSION & RECETTES SECRÈTES (`FusionTab` — SOMBRE GW2)
	-- ========================================================================

	local FusionTab = Instance.new("Frame")
	FusionTab.Name = "FusionTab"
	FusionTab.Size = UDim2.fromScale(1, 1)
	FusionTab.BackgroundColor3 = GW2.SlateDeep
	FusionTab.Visible = false
	FusionTab.ZIndex = 22
	FusionTab.Parent = RightStageHost
	Skin.ApplyInsetSkin(FusionTab, { sliceScale = 0.45 })

	local FusionContent, fusionPad = createPaddedContent(FusionTab, 10, 12, 10, 12)
	FusionPadding = fusionPad

	local FusionDescCard = Instance.new("Frame")
	FusionDescCard.Name = "FusionDescCard"
	FusionDescCard.Size = UDim2.new(1, 0, 0, 40)
	FusionDescCard.BackgroundColor3 = GW2.SlateCard
	FusionDescCard.ZIndex = 23
	FusionDescCard.Parent = FusionContent
	FusionDescCardRef = FusionDescCard
	applySlotActive(FusionDescCard, false)
	local FusionDescContent = createPaddedContent(FusionDescCard, 6, 10, 6, 10)

	local FusionDescLabel = Instance.new("TextLabel")
	FusionDescLabel.Name = "FusionDescLabel"
	FusionDescLabel.BackgroundTransparency = 1
	FusionDescLabel.Size = UDim2.fromScale(1, 1)
	FusionDescLabel.Font = Enum.Font.GothamBold
	FusionDescLabel.TextScaled = true
	FusionDescLabel.TextWrapped = true
	FusionDescLabel.TextColor3 = GW2.TextSecondary
	FusionDescLabel.Text =
		"Combine deux espèces pour débloquer les Recettes Secrètes (???) et booster leurs stats génétiques."
	FusionDescLabel.ZIndex = 24
	FusionDescLabel.Parent = FusionDescContent
	addTextSizeConstraint(FusionDescLabel, 9, 12)

	-- Ligne des 2 Parents (Parent A × Parent B avec portraits 3D PNG)
	local FusionParentsRow = Instance.new("Frame")
	FusionParentsRow.Name = "FusionParentsRow"
	FusionParentsRow.Position = UDim2.fromOffset(0, 48)
	FusionParentsRow.Size = UDim2.new(1, 0, 0, 96)
	FusionParentsRow.BackgroundTransparency = 1
	FusionParentsRow.ZIndex = 23
	FusionParentsRow.Parent = FusionContent
	FusionParentsRowRef = FusionParentsRow

	local function createParentCard(name: string, tagText: string, pos: UDim2, anchor: Vector2)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.AnchorPoint = anchor
		btn.Position = pos
		btn.Size = UDim2.fromScale(0.455, 1)
		btn.BackgroundColor3 = GW2.SlateCard
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 23
		btn.Parent = FusionParentsRow
		applySlotActive(btn, false)
		local btnContent = createPaddedContent(btn, 6, 8, 6, 8)

		local portraitHost = Instance.new("Frame")
		portraitHost.Name = "PortraitHost"
		portraitHost.AnchorPoint = Vector2.new(0, 0.5)
		portraitHost.Position = UDim2.fromScale(0, 0.5)
		portraitHost.Size = UDim2.fromOffset(52, 52)
		portraitHost.BackgroundTransparency = 1
		portraitHost.ZIndex = 24
		portraitHost.Parent = btnContent

		local roleLbl = Instance.new("TextLabel")
		roleLbl.Name = "RoleLabel"
		roleLbl.BackgroundTransparency = 1
		roleLbl.Position = UDim2.fromOffset(58, 2)
		roleLbl.Size = UDim2.new(1, -114, 0, 16)
		roleLbl.Font = Enum.Font.GothamBlack
		roleLbl.TextSize = 10
		roleLbl.TextXAlignment = Enum.TextXAlignment.Left
		roleLbl.TextColor3 = GW2.CyanText
		roleLbl.Text = tagText
		roleLbl.ZIndex = 25
		roleLbl.Parent = btnContent

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Name = "SeedNameLabel"
		nameLbl.BackgroundTransparency = 1
		nameLbl.Position = UDim2.fromOffset(58, 20)
		nameLbl.Size = UDim2.new(1, -62, 0, 36)
		nameLbl.Font = Enum.Font.GothamBlack
		nameLbl.TextScaled = true
		nameLbl.TextWrapped = true
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextColor3 = GW2.TextPrimary
		nameLbl.Text = "-"
		nameLbl.ZIndex = 25
		nameLbl.Parent = btnContent
		addTextSizeConstraint(nameLbl, 10, 14)

		local hintLbl = Instance.new("TextLabel")
		hintLbl.Name = "ClickHint"
		hintLbl.BackgroundTransparency = 1
		hintLbl.AnchorPoint = Vector2.new(0, 1)
		hintLbl.Position = UDim2.new(0, 58, 1, 0)
		hintLbl.Size = UDim2.new(1, -62, 0, 14)
		hintLbl.Font = Enum.Font.GothamBold
		hintLbl.TextSize = 9
		hintLbl.TextXAlignment = Enum.TextXAlignment.Left
		hintLbl.TextColor3 = GW2.TextMuted
		hintLbl.Text = "Clique pour changer"
		hintLbl.ZIndex = 25
		hintLbl.Parent = btnContent

		local useActiveBtn = Instance.new("TextButton")
		useActiveBtn.Name = "UseActiveBtn"
		useActiveBtn.AnchorPoint = Vector2.new(1, 0)
		useActiveBtn.Position = UDim2.fromScale(1, 0)
		useActiveBtn.Size = UDim2.fromOffset(52, 22)
		useActiveBtn.BackgroundColor3 = GW2.SlatePanel
		useActiveBtn.Font = Enum.Font.GothamBlack
		useActiveBtn.TextScaled = true
		useActiveBtn.TextColor3 = GW2.TextPrimary
		useActiveBtn.Text = "Active"
		useActiveBtn.ZIndex = 26
		useActiveBtn.Parent = btnContent
		addTextSizeConstraint(useActiveBtn, 8, 10)
		applyButtonVariant(useActiveBtn, "Slate", { sliceScale = 0.25 })

		table.insert(fusionParentCardRefs, {
			portrait = portraitHost,
			nameLbl = nameLbl,
			hintLbl = hintLbl,
			useBtn = useActiveBtn,
		})

		return btn, portraitHost, nameLbl, useActiveBtn
	end

	local HybridParentABtn, ParentAPortraitHost, ParentANameLabel, UseActiveABtn =
		createParentCard("HybridParentABtn", "PARENT A", UDim2.fromScale(0, 0), Vector2.new(0, 0))
	local HybridParentBBtn, ParentBPortraitHost, ParentBNameLabel, UseActiveBBtn =
		createParentCard("HybridParentBBtn", "PARENT B", UDim2.fromScale(1, 0), Vector2.new(1, 0))

	local FusionCrossLabel = Instance.new("TextLabel")
	FusionCrossLabel.Name = "FusionCrossLabel"
	FusionCrossLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	FusionCrossLabel.Position = UDim2.fromScale(0.5, 0.5)
	FusionCrossLabel.Size = UDim2.fromOffset(32, 32)
	FusionCrossLabel.BackgroundTransparency = 1
	FusionCrossLabel.Font = Enum.Font.GothamBlack
	FusionCrossLabel.TextScaled = true
	FusionCrossLabel.TextColor3 = GW2.GoldText
	FusionCrossLabel.Text = "×"
	FusionCrossLabel.ZIndex = 25
	FusionCrossLabel.Parent = FusionParentsRow
	addTextOutline(FusionCrossLabel, 1.8, GW2.InkOutline)

	local HybridRecipeHintCard = Instance.new("Frame")
	HybridRecipeHintCard.Name = "HybridRecipeHintCard"
	HybridRecipeHintCard.Position = UDim2.fromOffset(0, 152)
	HybridRecipeHintCard.Size = UDim2.new(1, 0, 0, 48)
	HybridRecipeHintCard.BackgroundColor3 = GW2.SlateCard
	HybridRecipeHintCard.ZIndex = 23
	HybridRecipeHintCard.Parent = FusionContent
	HybridRecipeHintCardRef = HybridRecipeHintCard
	applySlotActive(HybridRecipeHintCard, false)
	local HybridRecipeHintContent = createPaddedContent(HybridRecipeHintCard, 6, 10, 6, 10)

	local HybridRecipeHintLabel = Instance.new("TextLabel")
	HybridRecipeHintLabel.Name = "HybridRecipeHintLabel"
	HybridRecipeHintLabel.BackgroundTransparency = 1
	HybridRecipeHintLabel.Size = UDim2.fromScale(1, 1)
	HybridRecipeHintLabel.Font = Enum.Font.GothamBlack
	HybridRecipeHintLabel.TextScaled = true
	HybridRecipeHintLabel.TextWrapped = true
	HybridRecipeHintLabel.TextColor3 = GW2.GoldText
	HybridRecipeHintLabel.Text = "Choisis Parent A et Parent B."
	HybridRecipeHintLabel.ZIndex = 24
	HybridRecipeHintLabel.Parent = HybridRecipeHintContent
	addTextSizeConstraint(HybridRecipeHintLabel, 10, 13)

	local AbsorbToggleBtn = Instance.new("TextButton")
	AbsorbToggleBtn.Name = "AbsorbToggleBtn"
	AbsorbToggleBtn.Position = UDim2.fromOffset(0, 208)
	AbsorbToggleBtn.Size = UDim2.new(1, 0, 0, 38)
	AbsorbToggleBtn.BackgroundColor3 = GW2.SlateCard
	AbsorbToggleBtn.Font = Enum.Font.GothamBlack
	AbsorbToggleBtn.TextScaled = true
	AbsorbToggleBtn.TextWrapped = true
	AbsorbToggleBtn.TextColor3 = GW2.TextPrimary
	AbsorbToggleBtn.Text = "Absorber Parent B dans A (sur place)"
	AbsorbToggleBtn.ZIndex = 23
	AbsorbToggleBtn.Parent = FusionContent
	AbsorbToggleBtnRef = AbsorbToggleBtn
	addTextSizeConstraint(AbsorbToggleBtn, 9, 12)
	applyButtonVariant(AbsorbToggleBtn, "Slate")

	-- Gros bouton vert `FUSIONNER` strictement à l'intérieur du pied de l'onglet
	local HybridizeButton = Instance.new("TextButton")
	HybridizeButton.Name = "HybridizeButton"
	HybridizeButton.AnchorPoint = Vector2.new(0.5, 1)
	HybridizeButton.Position = UDim2.new(0.5, 0, 1, -2)
	HybridizeButton.Size = UDim2.new(0.72, 0, 0, 42)
	HybridizeButton.BackgroundColor3 = GW2.GreenBg
	HybridizeButton.Font = Enum.Font.GothamBlack
	HybridizeButton.TextScaled = true
	HybridizeButton.TextColor3 = WHITE_TEXT
	HybridizeButton.Text = string.format("FUSIONNER  (%d $)", UIHelpers.getHybridCost(ctx.GameConfig))
	HybridizeButton.ZIndex = 28
	HybridizeButton.Parent = FusionContent
	HybridizeButtonRef = HybridizeButton
	addTextSizeConstraint(HybridizeButton, 11, 17)
	applyButtonVariant(HybridizeButton, "Green")

	local HybridBtnConstraint = Instance.new("UISizeConstraint")
	HybridBtnConstraint.MinSize = Vector2.new(180, 36)
	HybridBtnConstraint.MaxSize = Vector2.new(440, 44)
	HybridBtnConstraint.Parent = HybridizeButton
	HybridBtnConstraintRef = HybridBtnConstraint

	-- ========================================================================
	-- 8. LOGIQUE MÉTIER & SYNCHRONISATION 3D / ÉTAT
	-- ========================================================================

	local geneRowRefs: { [string]: GeneRowRef } = {}
	local dirtyTabs: { Graft: boolean, Genes: boolean, Fusion: boolean } = {
		Graft = true,
		Genes = true,
		Fusion = true,
	}
	local lastPopulatedCustomKey: string? = nil
	local lastPopulatedCustomName: string = ""
	local lastAppliedThemeKey: string = ""
	local lastAppliedElement: string = ""
	local lastAppliedRarity: string = ""
	local lastPreviewOrganKey: string = ""

	-- Résout les métadonnées d'une graine (base ou custom) : primaryId, secondaryId, dna, rarity, organs, category
	local function resolveSeedMeta(
		state: any,
		seedKey: string
	): (string, string?, any, string?, { [string]: string }?, string)
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local custom = if typeof(customSeeds) == "table" then customSeeds[seedKey] else nil
		local genes = UIHelpers.getSeedGenes(state, ctx.GameConfig, ctx.GeneticsSystem, seedKey)
		if typeof(custom) == "table" then
			local pId = tostring(custom.primaryId or custom.plantId or seedKey)
			local sId = if type(custom.secondaryId) == "string" and custom.secondaryId ~= ""
				then custom.secondaryId
				else nil
			local cat = if type(custom.category) == "string" and custom.category ~= ""
				then custom.category
				else "BrainrotCore"
			return pId, sId, genes, tostring(custom.rarity or "Commun"), custom.organs, cat
		end
		return seedKey, nil, genes, "Commun", nil, "BrainrotCore"
	end

	local function getNormalizedOrgans(pId: string, organs: { [string]: string }?): { [string]: string }
		if typeof(ctx.GeneticsSystem) == "table" and typeof(ctx.GeneticsSystem.NormalizeOrgans) == "function" then
			return table.clone(ctx.GeneticsSystem.NormalizeOrgans(pId, organs))
		end
		return {
			Base = pId,
			Stem = pId,
			Core = pId,
			Head = pId,
			Limbs = pId,
			Hat = pId,
		}
	end

	-- Met à jour la taille du ScrollingFrame gauche selon la visibilité des barres custom/renommage
	local function updateSeedScrollBounds()
		if not CustomSeedActionsBar.Visible then
			RenameInlineBar.Visible = false
			SeedListScroll.Size = UDim2.fromScale(1, 1)
		elseif renameBarOpen then
			RenameInlineBar.Visible = true
			SeedListScroll.Size = UDim2.new(1, 0, 1, -74)
		else
			RenameInlineBar.Visible = false
			SeedListScroll.Size = UDim2.new(1, 0, 1, -38)
		end
	end

	-- 3 onglets alignés : actif en `Gold` (`TextOnGold`, sans stroke), inactifs en `Slate` (blanc net)
	local function updateTabButtons()
		applyButtonVariant(TabGraftBtn, if activeRightTab == "Graft" then "Gold" else "Slate")
		applyButtonVariant(TabGenesBtn, if activeRightTab == "Genes" then "Gold" else "Slate")
		applyButtonVariant(TabFusionBtn, if activeRightTab == "Fusion" then "Gold" else "Slate")
		RightStage.Visible = (activeRightTab == "Graft")
		GenesTab.Visible = (activeRightTab == "Genes")
		FusionTab.Visible = (activeRightTab == "Fusion")
	end

	-- Appelle `GeneticsSystem.PreviewOrganGraft` de façon sûre sur graine custom ou espèce de base
	local function previewGraftSafe(
		state: any,
		seedKey: string,
		organSlot: string,
		sourceSpecies: string,
		fromInventory: boolean?
	): any?
		if typeof(ctx.GeneticsSystem) ~= "table" or typeof(ctx.GeneticsSystem.PreviewOrganGraft) ~= "function" then
			return nil
		end
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local custom = if typeof(customSeeds) == "table" then customSeeds[seedKey] else nil
		local seedOrId: any = if typeof(custom) == "table" then custom else seedKey
		local ok, result =
			pcall(ctx.GeneticsSystem.PreviewOrganGraft, seedOrId, organSlot, sourceSpecies, fromInventory == true)
		if ok and typeof(result) == "table" then
			return result
		end
		return nil
	end

	-- Formate un résumé comparatif RichText `Avant → Après` (vert positif #5AE87A, gris neutre, orange malus)
	local function formatGraftComparisonRichText(
		beforeStats: any,
		afterStats: any,
		recipeName: string?,
		onGoldBg: boolean?
	): string
		if type(beforeStats) ~= "table" or type(afterStats) ~= "table" then
			return ""
		end
		local posCol = if onGoldBg then "#0D5E24" else "#5AE87A"
		local neuCol = if onGoldBg then "#4E300C" else "#C8D6E5"
		local negCol = if onGoldBg then "#8C2D08" else "#FFA64D"
		local parts: { string } = {}

		local bCanShoot = beforeStats.canShoot == true or (tonumber(beforeStats.damage) or 0) > 0
		local aCanShoot = afterStats.canShoot == true or (tonumber(afterStats.damage) or 0) > 0
		if bCanShoot or aCanShoot then
			local bDmg = math.round(tonumber(beforeStats.damage) or 0)
			local aDmg = math.round(tonumber(afterStats.damage) or 0)
			local dDiff = aDmg - bDmg
			if dDiff > 0 then
				table.insert(
					parts,
					string.format('<font color="%s">⚔️ %d→%d (+%d)</font>', posCol, bDmg, aDmg, dDiff)
				)
			elseif dDiff < 0 then
				table.insert(
					parts,
					string.format('<font color="%s">⚔️ %d→%d (%d)</font>', negCol, bDmg, aDmg, dDiff)
				)
			else
				table.insert(parts, string.format('<font color="%s">⚔️ %d</font>', neuCol, aDmg))
			end

			local bShots = math.max(1, math.round(tonumber(beforeStats.shotsPerVolley) or 1))
			local aShots = math.max(1, math.round(tonumber(afterStats.shotsPerVolley) or 1))
			if aShots ~= bShots then
				local sCol = if aShots > bShots then posCol else negCol
				table.insert(parts, string.format('<font color="%s">🎯 %dx→%dx</font>', sCol, bShots, aShots))
			end
		end

		local bHp = math.round(tonumber(beforeStats.maxHp) or 0)
		local aHp = math.round(tonumber(afterStats.maxHp) or 0)
		local hpDiff = aHp - bHp
		if hpDiff > 0 then
			table.insert(parts, string.format('<font color="%s">❤️ %d→%d (+%d)</font>', posCol, bHp, aHp, hpDiff))
		elseif hpDiff < 0 then
			table.insert(parts, string.format('<font color="%s">❤️ %d→%d (%d)</font>', negCol, bHp, aHp, hpDiff))
		else
			table.insert(parts, string.format('<font color="%s">❤️ %d</font>', neuCol, aHp))
		end

		local bFr = tonumber(beforeStats.fireRate) or 0
		local aFr = tonumber(afterStats.fireRate) or 0
		if (bCanShoot or aCanShoot) and (bFr > 0 or aFr > 0) then
			local frDiff = aFr - bFr
			if math.abs(frDiff) >= 0.01 then
				local frCol = if bFr <= 0 or frDiff < 0 then posCol else negCol
				table.insert(parts, string.format('<font color="%s">⏱️ %.2fs→%.2fs</font>', frCol, bFr, aFr))
			elseif aFr > 0 then
				table.insert(parts, string.format('<font color="%s">⏱️ %.2fs</font>', neuCol, aFr))
			end
		end

		local bSun = math.round(tonumber(beforeStats.sunProduction) or 0)
		local aSun = math.round(tonumber(afterStats.sunProduction) or 0)
		local sunDiff = aSun - bSun
		if sunDiff > 0 then
			table.insert(
				parts,
				string.format('<font color="%s">☀️ %d→%d (+%d$)</font>', posCol, bSun, aSun, sunDiff)
			)
		elseif sunDiff < 0 then
			table.insert(
				parts,
				string.format('<font color="%s">☀️ %d→%d (%d$)</font>', negCol, bSun, aSun, sunDiff)
			)
		elseif aSun > 0 then
			table.insert(parts, string.format('<font color="%s">☀️ %d$</font>', neuCol, aSun))
		end

		local bElem = tostring(beforeStats.element or "Neutre")
		local aElem = tostring(afterStats.element or "Neutre")
		if aElem ~= bElem then
			local elCol = if aElem ~= "Neutre" then posCol else negCol
			table.insert(parts, string.format('<font color="%s">✨ %s→%s</font>', elCol, bElem, aElem))
		elseif aElem ~= "Neutre" then
			table.insert(parts, string.format('<font color="%s">✨ %s</font>', neuCol, aElem))
		end

		local bTrait = tostring(beforeStats.traitSpecial or "Aucun")
		local aTrait = tostring(afterStats.traitSpecial or "Aucun")
		if aTrait ~= bTrait then
			local trCol = if aTrait ~= "Aucun" then posCol else negCol
			table.insert(parts, string.format('<font color="%s">👑 %s→%s</font>', trCol, bTrait, aTrait))
		elseif aTrait ~= "Aucun" then
			table.insert(parts, string.format('<font color="%s">👑 %s</font>', neuCol, aTrait))
		end

		if type(recipeName) == "string" and recipeName ~= "" then
			local recCol = if onGoldBg then "#3D2200" else "#FFD859"
			table.insert(parts, string.format('<font color="%s">🌟 %s</font>', recCol, recipeName))
		end

		-- Comparatif Synergies d'Organes Avant -> Après (`EvaluateSynergies`)
		local bSynList = if type(beforeStats.synergies) == "table" then beforeStats.synergies :: { any } else {}
		local aSynList = if type(afterStats.synergies) == "table" then afterStats.synergies :: { any } else {}
		local bSynMap: { [string]: any } = {}
		local aSynMap: { [string]: any } = {}
		for _, syn in ipairs(bSynList) do
			if type(syn) == "table" and syn.id then
				bSynMap[tostring(syn.id)] = syn
			end
		end
		for _, syn in ipairs(aSynList) do
			if type(syn) == "table" and syn.id then
				aSynMap[tostring(syn.id)] = syn
				if not bSynMap[tostring(syn.id)] then
					local synCol = if onGoldBg then "#0D5E24" else "#FFD859"
					table.insert(
						parts,
						string.format(
							'<font color="%s">%s +%s (%s)</font>',
							synCol,
							tostring(syn.icon or "✨"),
							tostring(syn.name or syn.id),
							tostring(syn.bonusLabel or "Synergie")
						)
					)
				end
			end
		end
		for _, syn in ipairs(bSynList) do
			if type(syn) == "table" and syn.id and not aSynMap[tostring(syn.id)] then
				table.insert(
					parts,
					string.format('<font color="%s">⚠️ -%s</font>', negCol, tostring(syn.name or syn.id))
				)
			end
		end

		return table.concat(parts, " • ")
	end

	-- Lit le nombre de Bons ADN (-50 % cash) dans `state.weedProgress`
	local function getDnaVoucherCount(state: any): number
		if typeof(state) ~= "table" or typeof(state.weedProgress) ~= "table" then
			return 0
		end
		local wp = state.weedProgress
		return math.max(0, math.floor(tonumber(wp.dnaVouchers) or tonumber(wp.labDiscountVouchers) or 0))
	end

	-- Évalue les synergies d'organes actives d'une carte d'organes + ADN
	local function evaluateSynergiesSafe(organs: { [string]: string }?, dna: any): { any }
		if typeof(ctx.GeneticsSystem) == "table" and typeof(ctx.GeneticsSystem.EvaluateSynergies) == "function" then
			local ok, list = pcall(ctx.GeneticsSystem.EvaluateSynergies, organs, dna)
			if ok and type(list) == "table" then
				return list
			end
		end
		return {}
	end

	-- Met à jour le ViewportFrame 3D + titre + bannière thème Lot 4 + Élément + Rareté
	local function update3DPreview(state: any)
		if not selectedMachineSeedKey then
			ViewportSeedTitle.Text = "Aucune graine"
			return
		end

		local pId, sId, genes, rarity, organs, category = resolveSeedMeta(state, selectedMachineSeedKey)
		local displayOrgans = getNormalizedOrgans(pId, organs)
		local currentSource = displayOrgans[selectedOrganSlot] or pId
		local isPreviewing = (activeRightTab == "Graft")
			and (previewCandidateSpecies ~= nil)
			and (previewCandidateSpecies ~= currentSource)

		if isPreviewing and previewCandidateSpecies then
			displayOrgans[selectedOrganSlot] = previewCandidateSpecies
		end

		ViewportSeedTitle.Text = UIHelpers.getSeedDisplayName(state, ctx.GameConfig, selectedMachineSeedKey)

		-- Bannière de Thème Lot 4
		local themeKey = resolveThemeKey(category)
		if themeKey ~= lastAppliedThemeKey then
			lastAppliedThemeKey = themeKey
			Skin.ApplyThemeBanner(ThemeBannerFrame, themeKey, {
				textSize = 10,
				useNineSlice = true,
			})
		end

		-- Badge rond Élément effectif (lit stats.element incluant l'organe Head au lieu du seul genes.Element)
		local elemId = if typeof(genes) == "table" and type(genes.Element) == "string" then genes.Element else "Neutre"
		if typeof(ctx.GeneticsSystem) == "table" and typeof(ctx.GeneticsSystem.ComputeStats) == "function" then
			local okStats, computedStats =
				pcall(ctx.GeneticsSystem.ComputeStats, pId, sId, genes, rarity, nil, displayOrgans)
			if okStats and typeof(computedStats) == "table" and type(computedStats.element) == "string" then
				elemId = computedStats.element
			end
		end
		if elemId ~= lastAppliedElement then
			lastAppliedElement = elemId
			clearGuiChildren(ElementBadgeHost)
			local circle = createElementCircleSafe(elemId, {
				name = "ActiveElementCircle",
				size = UDim2.fromScale(1, 1),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 31,
				parent = ElementBadgeHost,
			})
			ElementBadgeHost.Visible = (circle ~= nil)
		end

		-- Losange Rareté
		local rarityStr = tostring(rarity or "Commun")
		if rarityStr ~= lastAppliedRarity then
			lastAppliedRarity = rarityStr
			clearGuiChildren(CenterRarityHost)
			createRarityDiamondSafe(rarityStr, {
				name = "CenterRarityDiamond",
				size = UDim2.fromScale(1, 1),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 31,
				parent = CenterRarityHost,
			})
		end

		-- Met à jour la pilule Synergies actives dans l'en-tête 3D
		local activeSyns = evaluateSynergiesSafe(displayOrgans, genes)
		if #activeSyns > 0 then
			local synNames: { string } = {}
			for _, syn in ipairs(activeSyns) do
				table.insert(synNames, tostring(syn.icon or "✨") .. " " .. tostring(syn.name))
			end
			SynergyBadgeLabel.Text = if #synNames == 1
				then synNames[1]
				else string.format("✨ %d Synergies", #synNames)
			SynergyBadgePill.Visible = true
		else
			SynergyBadgePill.Visible = false
		end

		-- Met à jour la plante 3D et le socle MaterialVariant associé à sa catégorie
		viewportPreview.SetPlant(pId, displayOrgans, selectedOrganSlot, themeKey)
	end

	-- Met à jour les portraits et noms des Parents A & B dans l'onglet Fusion
	local function updateFusionParentCards(state: any)
		local function renderParent(seedKey: string?, portraitHost: Frame, nameLbl: TextLabel)
			clearGuiChildren(portraitHost)
			if not seedKey then
				nameLbl.Text = "-"
				return
			end
			local pId = resolveSeedMeta(state, seedKey)
			createSpeciesPortrait(
				pId,
				portraitHost,
				UDim2.fromScale(1, 1),
				UDim2.fromScale(0.5, 0.5),
				Vector2.new(0.5, 0.5),
				25
			)
			nameLbl.Text = UIHelpers.getSeedDisplayName(state, ctx.GameConfig, seedKey)
		end
		renderParent(hybridParentA, ParentAPortraitHost, ParentANameLabel)
		renderParent(hybridParentB, ParentBPortraitHost, ParentBNameLabel)
	end

	local function updateHybridRecipeHint(state: any)
		updateFusionParentCards(state)
		if not hybridParentA or not hybridParentB then
			HybridRecipeHintLabel.Text = "Choisis deux parents pour hybrider."
			HybridRecipeHintLabel.TextColor3 = GW2.TextMuted
			applySlotActive(HybridRecipeHintCard, false)
			return
		end

		local pA = resolveSeedMeta(state, hybridParentA)
		local pB = resolveSeedMeta(state, hybridParentB)
		local recipe = if typeof(ctx.GeneticsSystem) == "table"
				and typeof(ctx.GeneticsSystem.FindSpecialRecipe) == "function"
			then ctx.GeneticsSystem.FindSpecialRecipe(pA, pB)
			else nil

		if recipe then
			applySlotActive(HybridRecipeHintCard, true)
			local discoveredMap = if typeof(state) == "table" and typeof(state.discoveredRecipes) == "table"
				then state.discoveredRecipes
				else {}
			if discoveredMap[recipe.id] == true then
				HybridRecipeHintLabel.Text =
					string.format("🌟 %s : %s", tostring(recipe.name), tostring(recipe.bonusLabel or ""))
			else
				HybridRecipeHintLabel.Text = "❓ Combinaison mystère détectée !"
			end
			HybridRecipeHintLabel.TextColor3 = GW2.TextOnGold
		else
			applySlotActive(HybridRecipeHintCard, false)
			HybridRecipeHintLabel.Text = "Hybride standard (hérite des 6 organes)"
			HybridRecipeHintLabel.TextColor3 = GW2.TextSecondary
		end

		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local isCustomA = typeof(customSeeds) == "table" and customSeeds[hybridParentA] ~= nil
		if isCustomA and absorbHybridIntoA then
			AbsorbToggleBtn.Text = "☑️ Absorber B dans A sur place (0 doublon)"
			applyButtonVariant(AbsorbToggleBtn, "Gold")
		elseif isCustomA then
			AbsorbToggleBtn.Text = "⬜ Créer nouvelle graine (clique pour absorber)"
			applyButtonVariant(AbsorbToggleBtn, "Slate")
		else
			AbsorbToggleBtn.Text = "ℹ️ Parent A = base : créera une nouvelle graine hybride"
			applyButtonVariant(AbsorbToggleBtn, "Muted")
		end
	end

	-- Affiche ou masque la mini barre basse d'actions custom dans la colonne gauche
	local function updateCustomSeedActionsBar(state: any, seedKey: string?)
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local custom = if seedKey and typeof(customSeeds) == "table" then customSeeds[seedKey] else nil

		if not seedKey or typeof(custom) ~= "table" then
			CustomSeedActionsBar.Visible = false
			renameBarOpen = false
			lastPopulatedCustomKey = nil
			lastPopulatedCustomName = ""
			updateSeedScrollBounds()
			return
		end

		CustomSeedActionsBar.Visible = true
		updateSeedScrollBounds()

		local isFav = custom.isFavorite == true
		FavoriteSeedBtn.Text = if isFav then "⭐" else "☆"
		applyButtonVariant(FavoriteSeedBtn, if isFav then "Gold" else "Slate", { sliceScale = 0.28 })

		local serverCustomName = if type(custom.customName) == "string" then custom.customName else ""
		if
			(seedKey ~= lastPopulatedCustomKey or serverCustomName ~= lastPopulatedCustomName)
			and not RenameSeedInput:IsFocused()
		then
			RenameSeedInput.Text = serverCustomName
			lastPopulatedCustomKey = seedKey
			lastPopulatedCustomName = serverCustomName
		end

		local refund = tonumber(custom.recycleRefund) or 35
		if isFav then
			recycleConfirmSeedKey = nil
			RecycleSeedBtn.Text = "🔒 Favori"
			applyButtonVariant(RecycleSeedBtn, "Muted", { sliceScale = 0.28 })
		elseif recycleConfirmSeedKey == seedKey and os.clock() < recycleConfirmDeadline then
			RecycleSeedBtn.Text = "CONFIRMER ♻️ ?"
			applyButtonVariant(RecycleSeedBtn, "Danger", { sliceScale = 0.28 })
		else
			-- Indique explicitement le double remboursement (+Cash & +1 ⚙️ Organe)
			RecycleSeedBtn.Text = string.format("♻️ +%d $ & +1 ⚙️", refund)
			applyButtonVariant(RecycleSeedBtn, "Red", { sliceScale = 0.28 })
		end
	end

	-- Met à jour la surbrillance dorée + contraste des textes sur les 6 lignes de gènes
	local function updateGeneRowsHighlight()
		for slotKey, ref in pairs(geneRowRefs) do
			local isSel = (slotKey == selectedGeneSlot)
			applySlotActive(ref.row, isSel)
			ref.nameLbl.TextColor3 = if isSel then GW2.TextOnGold else GW2.TextPrimary
			ref.valLbl.TextColor3 = if isSel then SUBTEXT_ON_GOLD else GW2.GreenText
		end
	end

	local function buildPreviewDiffText(preview: { [string]: any }): string
		local b = preview.beforeStats
		local a = preview.afterStats
		if not b then
			return ""
		end

		if preview.isRandomRoll then
			local cands = if typeof(preview.candidates) == "table" then table.concat(preview.candidates, ", ") else ""
			if selectedGeneSlot == "Element" then
				return string.format("✨ Actuel : %s\n🎲 Tirage : %s", tostring(preview.currentValue), cands)
			else
				return string.format("👑 Actuel : %s\n🎲 Tirage : %s", tostring(preview.currentValue), cands)
			end
		end

		if preview.isMaxed or not a then
			return string.format(
				"✅ Niveau 5/5 atteint !\n%s",
				UIHelpers.formatPlantStatsLine(b, UIHelpers.getPlantDef(ctx.GameConfig, b.primaryId))
			)
		end

		local parts: { string } = {}
		if b.canShoot or a.canShoot then
			local dDiff = (a.damage or 0) - (b.damage or 0)
			table.insert(
				parts,
				if dDiff ~= 0
					then string.format("⚔️ Dégâts %d → %d (+%d)", b.damage or 0, a.damage or 0, dDiff)
					else string.format("⚔️ Dégâts %d", b.damage or 0)
			)
			if math.abs((a.fireRate or 0) - (b.fireRate or 0)) >= 0.01 then
				table.insert(parts, string.format("⏱️ Tir %.2fs → %.2fs", b.fireRate or 0, a.fireRate or 0))
			end
		end
		local hpDiff = (a.maxHp or 0) - (b.maxHp or 0)
		table.insert(
			parts,
			if hpDiff ~= 0
				then string.format("❤️ PV %d → %d (+%d)", b.maxHp or 0, a.maxHp or 0, hpDiff)
				else string.format("❤️ PV %d", b.maxHp or 0)
		)
		if b.canFarm and (b.sunProduction or 0) > 0 then
			local sunDiff = (a.sunProduction or 0) - (b.sunProduction or 0)
			if sunDiff ~= 0 then
				table.insert(parts, string.format("☀️ +%d$ → +%d$", b.sunProduction or 0, a.sunProduction or 0))
			end
		end

		return string.format(
			"🔮 Nv.%d → Nv.%d : %s",
			tonumber(preview.currentValue) or 1,
			tonumber(preview.nextValue) or 2,
			table.concat(parts, " • ")
		)
	end

	local function updatePreviewCard(state: any, seedKey: string?)
		updateGeneRowsHighlight()
		if not seedKey then
			PreviewOrganLabel.Text = "Organe : Aucune graine"
			PreviewStatsLabel.Text = "Sélectionne une plante dans la liste à gauche."
			PreviewRarityLabel.Text = ""
			PreviewConfirmBtn.Text = "Confirmer"
			applyButtonVariant(PreviewConfirmBtn, "Muted")
			PreviewConfirmBtn.Active = false
			return
		end

		local pId, sId, dna, rarity, organs = resolveSeedMeta(state, seedKey)
		if typeof(ctx.GeneticsSystem) ~= "table" or typeof(ctx.GeneticsSystem.PreviewGeneUpgrade) ~= "function" then
			return
		end

		local preview = ctx.GeneticsSystem.PreviewGeneUpgrade(pId, sId, dna, selectedGeneSlot, rarity, organs)
		local organInfo = preview.organ
		local organKey = if organInfo then tostring(organInfo.organKey) else "Core"
		if organKey ~= lastPreviewOrganKey then
			lastPreviewOrganKey = organKey
			clearGuiChildren(PreviewOrganIconHost)
			Skin.CreateIcon("Organs", organKey, {
				name = "PreviewOrganIcon",
				size = UDim2.fromScale(1, 1),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				zIndex = 25,
				parent = PreviewOrganIconHost,
			})
		end

		local sourceSpecies = if type(organs) == "table"
				and type(organs[organKey]) == "string"
				and organs[organKey] ~= ""
			then organs[organKey]
			else pId
		local sourceName = getShortSpeciesName(sourceSpecies)

		if organInfo then
			PreviewOrganLabel.Text = string.format("%s • Équipé : %s", tostring(organInfo.label), sourceName)
		end

		PreviewStatsLabel.Text = buildPreviewDiffText(preview)

		local cash = if typeof(state) == "table" and typeof(state.cash) == "number" then state.cash else 0
		local cost = tonumber(preview.cost) or 0
		local beforeRarity = tostring(preview.beforeStats and preview.beforeStats.rarity or rarity or "Commun")
		local nextRarity = tostring(preview.nextRarity or beforeRarity)

		if preview.isMaxed then
			PreviewRarityLabel.Text = string.format("◆ %s • MAX", beforeRarity)
			PreviewConfirmBtn.Text = "✅ MAX"
			applyButtonVariant(PreviewConfirmBtn, "Muted")
			PreviewConfirmBtn.Active = false
		elseif preview.isRandomRoll then
			PreviewRarityLabel.Text = string.format("◆ %s • Tirage", beforeRarity)
			PreviewConfirmBtn.Text = string.format("🎲 Tirer (%s)", UIHelpers.formatCash(cost))
			applyButtonVariant(PreviewConfirmBtn, if cash >= cost then "Green" else "Red")
			PreviewConfirmBtn.Active = true
		else
			PreviewRarityLabel.Text = if nextRarity ~= beforeRarity
				then string.format("◆ %s → %s", beforeRarity, nextRarity)
				else string.format("◆ Rareté : %s", beforeRarity)
			PreviewConfirmBtn.Text = string.format("Confirmer (%s)", UIHelpers.formatCash(cost))
			applyButtonVariant(PreviewConfirmBtn, if cash >= cost then "Green" else "Red")
			PreviewConfirmBtn.Active = true
		end
	end

	-- Déclaration anticipée pour les clics depuis le pop-over donneur et les 6 slots radiaux
	local refreshOrganSection: (state: any) -> ()

	-- Helper de portrait réutilisable pour les pools virtualisés (obéit à USE_SKIN_ASSETS sans recréer de Trove)
	local function bindMachinePortrait(speciesId: string, img: ImageLabel, fb: Frame, fbTxt: TextLabel)
		local spec = if typeof(ThemeAssets.GetIconSpec) == "function"
			then ThemeAssets.GetIconSpec("Portraits", speciesId)
			else nil
		local fallbackKey = if spec then speciesId else selectedOrganSlot
		local fallbackCat = if spec then "Portraits" else "Organs"
		local fallbackSpec = if spec
			then spec
			elseif typeof(ThemeAssets.GetIconSpec) == "function" then ThemeAssets.GetIconSpec(
				"Organs",
				selectedOrganSlot
			)
			else nil
		local skinEnabled = if typeof(ThemeAssets.IsSkinEnabled) == "function"
			then ThemeAssets.IsSkinEnabled()
			else ThemeAssets.USE_SKIN_ASSETS == true
		local rawId = if skinEnabled and typeof(ThemeAssets.GetRawAssetId) == "function"
			then ThemeAssets.GetRawAssetId(fallbackCat, fallbackKey)
			else ""
		local showImg = skinEnabled and rawId ~= ""
		img.Image = rawId
		img.Visible = showImg
		fb.Visible = not showImg
		fb.BackgroundColor3 = if fallbackSpec then fallbackSpec.fallbackColor else GW2.SlateHover
		fbTxt.Text = if fallbackSpec then fallbackSpec.fallbackText else string.upper(string.sub(speciesId, 1, 4))
	end

	-- ------------------------------------------------------------------------
	-- POOL VIRTUALISÉ POUR `DonorListScroll` (21 espèces + Stock Bio-Lab)
	-- ------------------------------------------------------------------------
	type DonorItem = {
		species: string,
		title: string,
		isEquipped: boolean,
		isHighlighted: boolean,
		fromInventory: boolean,
		costLabel: string,
		costParts: number,
		effectFallback: string,
		yTop: number,
	}
	type DonorRowWidget = {
		btn: TextButton,
		img: ImageLabel,
		fb: Frame,
		fbTxt: TextLabel,
		titleLbl: TextLabel,
		effectLbl: TextLabel,
		statusLbl: TextLabel,
		boundIdx: number?,
		boundItem: DonorItem?,
	}

	local donorItems: { DonorItem } = {}
	local donorPreviewCache: { [string]: any } = {}
	local donorRowPool: { DonorRowWidget } = {}
	local activeDonorRows: { [number]: DonorRowWidget } = {}
	local donorPopoverOrganParts = 0
	local donorPopoverSeedKey: string? = nil
	local donorPopoverSlot: string = "Core"
	local donorLastCacheKey: string = ""

	local function acquireDonorRow(): DonorRowWidget
		local recycled = table.remove(donorRowPool)
		if recycled then
			recycled.btn.Visible = true
			return recycled
		end
		local rowBtn = Instance.new("TextButton")
		rowBtn.Name = "VirtualDonorRow"
		rowBtn.Size = UDim2.new(1, -6, 0, 54)
		rowBtn.BackgroundColor3 = GW2.SlateCard
		rowBtn.Text = ""
		rowBtn.AutoButtonColor = false
		rowBtn.ZIndex = 38
		rowBtn.Parent = DonorListScroll
		applySlotActive(rowBtn, false)
		local rowContent = createPaddedContent(rowBtn, 4, 10, 4, 8)

		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.AnchorPoint = Vector2.new(0, 0.5)
		img.Position = UDim2.fromScale(0, 0.5)
		img.Size = UDim2.fromOffset(42, 42)
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 39
		img.Parent = rowContent

		local fb = Instance.new("Frame")
		fb.AnchorPoint = Vector2.new(0, 0.5)
		fb.Position = UDim2.fromScale(0, 0.5)
		fb.Size = UDim2.fromOffset(42, 42)
		fb.BorderSizePixel = 0
		fb.Visible = false
		fb.ZIndex = 39
		fb.Parent = rowContent
		addCorner(fb, 8)
		addStroke(fb, Color3.fromRGB(240, 246, 255), 1.3, 0.25)

		local fbTxt = Instance.new("TextLabel")
		fbTxt.BackgroundTransparency = 1
		fbTxt.AnchorPoint = Vector2.new(0.5, 0.5)
		fbTxt.Position = UDim2.fromScale(0.5, 0.5)
		fbTxt.Size = UDim2.fromScale(0.9, 0.72)
		fbTxt.Font = Enum.Font.GothamBlack
		fbTxt.TextScaled = true
		fbTxt.TextColor3 = WHITE_TEXT
		fbTxt.ZIndex = 40
		fbTxt.Parent = fb

		local titleLbl = Instance.new("TextLabel")
		titleLbl.BackgroundTransparency = 1
		titleLbl.Position = UDim2.fromOffset(50, 4)
		titleLbl.Size = UDim2.new(1, -152, 0, 20)
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 13
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.TextColor3 = GW2.TextPrimary
		titleLbl.ZIndex = 39
		titleLbl.Parent = rowContent

		local effectLbl = Instance.new("TextLabel")
		effectLbl.BackgroundTransparency = 1
		effectLbl.Position = UDim2.fromOffset(50, 25)
		effectLbl.Size = UDim2.new(1, -152, 0, 17)
		effectLbl.Font = Enum.Font.GothamBold
		effectLbl.RichText = true
		effectLbl.TextSize = 10
		effectLbl.TextXAlignment = Enum.TextXAlignment.Left
		effectLbl.TextTruncate = Enum.TextTruncate.AtEnd
		effectLbl.TextColor3 = GW2.TextSecondary
		effectLbl.ZIndex = 39
		effectLbl.Parent = rowContent

		local statusLbl = Instance.new("TextLabel")
		statusLbl.BackgroundTransparency = 1
		statusLbl.AnchorPoint = Vector2.new(1, 0.5)
		statusLbl.Position = UDim2.fromScale(1, 0.5)
		statusLbl.Size = UDim2.fromOffset(96, 24)
		statusLbl.Font = Enum.Font.GothamBlack
		statusLbl.TextScaled = true
		statusLbl.TextXAlignment = Enum.TextXAlignment.Right
		statusLbl.TextColor3 = GW2.GoldText
		statusLbl.ZIndex = 39
		statusLbl.Parent = rowContent
		addTextSizeConstraint(statusLbl, 9, 12)

		local widget: DonorRowWidget = {
			btn = rowBtn,
			img = img,
			fb = fb,
			fbTxt = fbTxt,
			titleLbl = titleLbl,
			effectLbl = effectLbl,
			statusLbl = statusLbl,
			boundIdx = nil,
			boundItem = nil,
		}

		panelTrove:Connect(rowBtn.MouseButton1Click, function()
			local item = widget.boundItem
			if not item then
				return
			end
			AudioManager.PlayLab("SelectOrgan")
			if item.isEquipped and not item.fromInventory then
				previewCandidateSpecies = nil
				previewFromInventory = false
			else
				previewCandidateSpecies = item.species
				previewFromInventory = item.fromInventory
			end
			activeCounterSpec = nil
			closeDonorPopover()
			local st = ctx.GetState()
			refreshOrganSection(st)
			update3DPreview(st)
			if not item.isEquipped then
				playScaleBounce(GraftBtnScale, 1.06, 0.18)
			end
		end)

		return widget
	end

	local function bindDonorRow(w: DonorRowWidget, idx: number, item: DonorItem)
		w.boundIdx = idx
		w.boundItem = item
		w.btn.Name = (if item.fromInventory then "InvDonor_" else "Donor_") .. item.species
		w.btn.Position = UDim2.fromOffset(0, item.yTop)
		applySlotActive(w.btn, item.isHighlighted)
		bindMachinePortrait(item.species, w.img, w.fb, w.fbTxt)

		w.titleLbl.TextColor3 = if item.isHighlighted
			then GW2.TextOnGold
			elseif item.fromInventory then GW2.CyanText
			else GW2.TextPrimary
		w.titleLbl.Text = item.title

		local deltaText = item.effectFallback
		if not item.isEquipped and donorPopoverSeedKey then
			local cacheKey = donorPopoverSeedKey
				.. "|"
				.. donorPopoverSlot
				.. "|"
				.. item.species
				.. "|"
				.. (if item.fromInventory then "1" else "0")
			local cachedPreview = donorPreviewCache[cacheKey]
			if cachedPreview == nil then
				cachedPreview = previewGraftSafe(
					ctx.GetState(),
					donorPopoverSeedKey,
					donorPopoverSlot,
					item.species,
					item.fromInventory
				) or false
				donorPreviewCache[cacheKey] = cachedPreview
			end
			if typeof(cachedPreview) == "table" and cachedPreview.beforeStats and cachedPreview.afterStats then
				local formatted = formatGraftComparisonRichText(
					cachedPreview.beforeStats,
					cachedPreview.afterStats,
					cachedPreview.unlockedRecipeName,
					item.isHighlighted
				)
				if formatted ~= "" then
					deltaText = formatted
				end
			end
		end
		w.effectLbl.TextColor3 = if item.isHighlighted then SUBTEXT_ON_GOLD else GW2.TextSecondary
		w.effectLbl.Text = deltaText

		w.statusLbl.TextColor3 = if item.isHighlighted
			then GW2.TextOnGold
			elseif donorPopoverOrganParts < item.costParts then GW2.RedText
			elseif item.fromInventory then GW2.GreenText
			else GW2.GoldText
		if item.isEquipped and not item.fromInventory then
			w.statusLbl.Text = "✅ Équipé"
		elseif item.isHighlighted and not item.isEquipped then
			w.statusLbl.Text = "👁 Aperçu"
		else
			w.statusLbl.Text = item.costLabel
		end
	end

	local function renderVisibleDonors()
		if not DonorPopoverBackdrop.Visible then
			return
		end
		local canvasY = DonorListScroll.CanvasPosition.Y
		local viewH = math.max(180, DonorListScroll.AbsoluteSize.Y)
		local minY = canvasY - 70
		local maxY = canvasY + viewH + 90
		local needed: { [number]: boolean } = {}
		for idx, item in ipairs(donorItems) do
			if (item.yTop + 54) >= minY and item.yTop <= maxY then
				needed[idx] = true
			end
		end
		for idx, w in pairs(activeDonorRows) do
			if not needed[idx] then
				activeDonorRows[idx] = nil
				w.boundIdx = nil
				w.boundItem = nil
				w.btn.Visible = false
				table.insert(donorRowPool, w)
			end
		end
		for idx in pairs(needed) do
			if not activeDonorRows[idx] then
				local w = acquireDonorRow()
				bindDonorRow(w, idx, donorItems[idx])
				activeDonorRows[idx] = w
			end
		end
	end

	panelTrove:Connect(DonorListScroll:GetPropertyChangedSignal("CanvasPosition"), renderVisibleDonors)
	panelTrove:Connect(DonorListScroll:GetPropertyChangedSignal("AbsoluteSize"), renderVisibleDonors)

	-- Remplit le Pop-over Sélecteur d'Espèce Donneuse virtualisé en charte sombre GW2
	local function populateDonorPopover(state: any, preserveScroll: boolean?)
		local cacheKey = tostring(selectedMachineSeedKey or "") .. ":" .. tostring(selectedOrganSlot or "")
		local shouldResetScroll = (preserveScroll ~= true) or (cacheKey ~= donorLastCacheKey)
		local prevScrollY = DonorListScroll.CanvasPosition.Y

		clearGuiChildren(DonorOrganIconHost)
		for idx, w in pairs(activeDonorRows) do
			activeDonorRows[idx] = nil
			w.boundIdx = nil
			w.boundItem = nil
			w.btn.Visible = false
			table.insert(donorRowPool, w)
		end
		table.clear(donorItems)
		if shouldResetScroll then
			table.clear(donorPreviewCache)
			donorLastCacheKey = cacheKey
		end

		if not selectedMachineSeedKey then
			DonorListScroll.CanvasSize = UDim2.fromOffset(0, 0)
			return
		end

		local pId, _, _, _, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		local normalizedOrgans = getNormalizedOrgans(pId, organs)
		local spec = getRadialSpec(selectedOrganSlot)
		local activeInfo = getOrganUiInfo(selectedOrganSlot)
		local currentEquipped = tostring(normalizedOrgans[selectedOrganSlot] or pId)
		local eqName = getShortSpeciesName(currentEquipped)

		Skin.CreateIcon("Organs", selectedOrganSlot, {
			name = "PopoverOrganIcon",
			size = UDim2.fromScale(1, 1),
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			zIndex = 38,
			parent = DonorOrganIconHost,
		})

		DonorSlotTitle.Text =
			string.format("%s — %s (Actuel : %s)", spec.shortCode, tostring(activeInfo.label), eqName)
		DonorSlotSub.Text = string.format("Effet : %s • Choisis une espèce donneuse", tostring(activeInfo.effect))

		local activeFooterSummary = ""
		if previewCandidateSpecies and previewCandidateSpecies ~= currentEquipped then
			local selPreview = previewGraftSafe(
				state,
				selectedMachineSeedKey,
				selectedOrganSlot,
				previewCandidateSpecies,
				previewFromInventory
			)
			if selPreview and selPreview.beforeStats and selPreview.afterStats then
				activeFooterSummary = string.format(
					"Aperçu %s : %s",
					getShortSpeciesName(previewCandidateSpecies),
					formatGraftComparisonRichText(
						selPreview.beforeStats,
						selPreview.afterStats,
						selPreview.unlockedRecipeName,
						false
					)
				)
			end
		end
		DonorPreviewFooterLabel.Text = if activeFooterSummary ~= ""
			then activeFooterSummary
			else string.format(
				"%s actuel : %s • Clique une espèce pour prévisualiser l'impact réel",
				tostring(activeInfo.label),
				eqName
			)

		local plantOrder = UIHelpers.getPlantOrder(ctx.GameConfig)
		local organParts = if typeof(state) == "table" and typeof(state.organParts) == "number"
			then math.max(0, math.floor(state.organParts))
			else 0
		local vouchers = getDnaVoucherCount(state)
		donorPopoverOrganParts = organParts
		donorPopoverSeedKey = selectedMachineSeedKey
		donorPopoverSlot = selectedOrganSlot

		local costStdInfo = if typeof(ctx.GeneticsSystem) == "table"
				and typeof(ctx.GeneticsSystem.GetOrganGraftCost) == "function"
			then ctx.GeneticsSystem.GetOrganGraftCost(selectedOrganSlot, currentEquipped, false)
			else { cash = 65, organParts = 1 }
		local rawStdCash = tonumber(costStdInfo.cash) or 65
		local effStdCash = if vouchers > 0 then math.max(1, math.floor(rawStdCash * 0.5)) else rawStdCash
		local costStdParts = math.max(0, math.floor(tonumber(costStdInfo.organParts) or 0))
		local voucherSuffix = if vouchers > 0 then " (-50%)" else ""
		local costStdLabel = if costStdParts > 0
			then string.format("%d $ + %d ⚙%s", effStdCash, costStdParts, voucherSuffix)
			else string.format("%d $%s", effStdCash, voucherSuffix)

		local yCursor = 0
		for _, candSpecies in ipairs(plantOrder) do
			if UIHelpers.isPlantUnlocked(state, candSpecies) then
				local candDef = UIHelpers.getPlantDef(ctx.GameConfig, candSpecies)
				local candName = if candDef and candDef.name then tostring(candDef.name) else candSpecies
				local candTag = if candDef and candDef.shortTag then tostring(candDef.shortTag) else "PLANTE"
				local isEquipped = (candSpecies == currentEquipped)
				local isPreview = (candSpecies == previewCandidateSpecies) and not previewFromInventory
				table.insert(donorItems, {
					species = candSpecies,
					title = string.format("%s  [%s]", candName, candTag),
					isEquipped = isEquipped,
					isHighlighted = isPreview or isEquipped,
					fromInventory = false,
					costLabel = costStdLabel,
					costParts = costStdParts,
					effectFallback = if isEquipped
						then ("Organe actuellement équipé • " .. tostring(activeInfo.effect))
						else tostring(activeInfo.effect),
					yTop = yCursor,
				})
				yCursor += 60
			end
		end

		local inv = if typeof(state) == "table" and typeof(state.organInventory) == "table"
			then state.organInventory
			else nil
		if inv then
			local invCostInfo = if typeof(ctx.GeneticsSystem) == "table"
					and typeof(ctx.GeneticsSystem.GetOrganGraftCost) == "function"
				then ctx.GeneticsSystem.GetOrganGraftCost(selectedOrganSlot, currentEquipped, true)
				else { cash = 30, organParts = 0 }
			local rawInvCash = tonumber(invCostInfo.cash) or 30
			local effInvCash = if vouchers > 0 then math.max(1, math.floor(rawInvCash * 0.5)) else rawInvCash
			local invCostParts = math.max(0, math.floor(tonumber(invCostInfo.organParts) or 0))
			local invCostLabel = if invCostParts > 0
				then string.format("%d $ + %d ⚙%s", effInvCash, invCostParts, voucherSuffix)
				else string.format("%d $ (Stock)%s", effInvCash, voucherSuffix)

			for invKey, qty in pairs(inv) do
				local countNum = tonumber(qty) or 0
				if countNum > 0 then
					local slotPrefix, speciesSuffix = string.match(tostring(invKey), "^([^:]+):(.+)$")
					local matchedSlot = (slotPrefix == selectedOrganSlot) or (slotPrefix == nil)
					local targetSp = speciesSuffix or tostring(invKey)
					if matchedSlot then
						local isInvPreview = (previewCandidateSpecies == targetSp) and previewFromInventory
						table.insert(donorItems, {
							species = targetSp,
							title = string.format("Stock Bio-Lab : %s (x%d)", getShortSpeciesName(targetSp), countNum),
							isEquipped = false,
							isHighlighted = isInvPreview,
							fromInventory = true,
							costLabel = invCostLabel,
							costParts = invCostParts,
							effectFallback = tostring(activeInfo.effect),
							yTop = yCursor,
						})
						yCursor += 60
					end
				end
			end
		end

		DonorListScroll.CanvasSize = UDim2.fromOffset(0, math.max(0, yCursor))
		if shouldResetScroll then
			DonorListScroll.CanvasPosition = Vector2.zero
		else
			local maxScrollY = math.max(0, yCursor - DonorListScroll.AbsoluteWindowSize.Y)
			DonorListScroll.CanvasPosition = Vector2.new(0, math.clamp(prevScrollY, 0, maxScrollY))
		end
		renderVisibleDonors()
	end

	-- Construction persistante des 6 slots organes unifiés GW2 (ardoise mat / or si sélectionné)
	for _, spec in ipairs(RADIAL_SLOT_SPECS) do
		local isInitSelected = (spec.organKey == selectedOrganSlot)

		local connector = createDottedConnectorSafe(ConnectorsLayer, spec.connectorFrom, spec.connectorTo, {
			name = "Connector_" .. spec.organKey,
			dotCount = 7,
			dotSizePx = 4,
			color = if isInitSelected then GW2.GoldBg else CONNECTOR_STEEL_BLUE,
			transparency = if isInitSelected then 0.08 else 0.32,
			zIndex = 24,
		})

		local parentCol = if spec.column == "Left" then LeftSlotsCol else RightSlotsCol
		local rowY = (spec.rowIndex - 1) / 3

		local slotWrap = Instance.new("Frame")
		slotWrap.Name = "RadialWrap_" .. spec.organKey
		slotWrap.Position = UDim2.fromScale(0, rowY)
		slotWrap.Size = UDim2.fromScale(1, 1 / 3)
		slotWrap.BackgroundTransparency = 1
		slotWrap.ZIndex = 26
		slotWrap.Parent = parentCol

		local slotBtn = Instance.new("TextButton")
		slotBtn.Name = "OrganSlot_" .. spec.organKey
		slotBtn.AnchorPoint = Vector2.new(0.5, 0.5)
		slotBtn.Position = UDim2.fromScale(0.5, 0.5)
		slotBtn.Size = UDim2.fromScale(0.92, 0.90)
		slotBtn.BackgroundColor3 = GW2.SlateCard
		slotBtn.Text = ""
		slotBtn.AutoButtonColor = false
		slotBtn.ZIndex = 27
		slotBtn.Parent = slotWrap
		applySlotActive(slotBtn, isInitSelected)

		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.AspectRatio = 1
		ratio.AspectType = Enum.AspectType.FitWithinMaxSize
		ratio.Parent = slotBtn

		local slotSizeConstraint = Instance.new("UISizeConstraint")
		slotSizeConstraint.MinSize = Vector2.new(22, 22)
		slotSizeConstraint.MaxSize = Vector2.new(74, 74)
		slotSizeConstraint.Parent = slotBtn

		local slotScale = Instance.new("UIScale")
		slotScale.Name = "SlotScale"
		slotScale.Scale = 1
		slotScale.Parent = slotBtn

		-- Contenu interne (ne jamais placer UIPadding directement sur le bouton habillé)
		local slotContent, slotPadding = createPaddedContent(slotBtn, 5, 5, 5, 5)

		-- Icône d'organe `Organs/<key>` (`~36×36` dans un slot `72×72`)
		local organIcon = Skin.CreateIcon("Organs", spec.organKey, {
			name = "OrganIcon_" .. spec.organKey,
			size = UDim2.fromScale(0.56, 0.56),
			position = UDim2.fromScale(0.5, 0.36),
			anchorPoint = Vector2.new(0.5, 0.5),
			zIndex = 29,
			parent = slotContent,
		})
		local iconMax = Instance.new("UISizeConstraint")
		iconMax.MaxSize = Vector2.new(38, 38)
		iconMax.Parent = organIcon

		-- Libellé court en bas (`HAT`/`HEAD`/`STEM`/`ARMS`/`CORE`/`ROOTS`)
		local slotLabel = Instance.new("TextLabel")
		slotLabel.Name = "SlotLabel"
		slotLabel.BackgroundTransparency = 1
		slotLabel.AnchorPoint = Vector2.new(0.5, 1)
		slotLabel.Position = UDim2.fromScale(0.5, 1)
		slotLabel.Size = UDim2.fromScale(0.96, 0.34)
		slotLabel.Font = Enum.Font.GothamBlack
		slotLabel.TextScaled = true
		slotLabel.TextTruncate = Enum.TextTruncate.AtEnd
		slotLabel.TextColor3 = if isInitSelected then GW2.TextOnGold else GW2.TextPrimary
		slotLabel.Text = spec.shortCode
		slotLabel.ZIndex = 30
		slotLabel.Parent = slotContent
		local slotLabelConstraint = addTextSizeConstraint(slotLabel, 8, 11)
		local slotLabelStroke = addTextOutline(slotLabel, 1.3, GW2.InkOutline)
		slotLabelStroke.Enabled = not isInitSelected

		-- Pastille discrète en coin haut-droit si l'organe est greffé ou en aperçu
		local graftDot = Instance.new("Frame")
		graftDot.Name = "GraftDot"
		graftDot.AnchorPoint = Vector2.new(1, 0)
		graftDot.Position = UDim2.new(1, -2, 0, 2)
		graftDot.Size = UDim2.fromOffset(8, 8)
		graftDot.BackgroundColor3 = GW2.GreenBg
		graftDot.BorderSizePixel = 0
		graftDot.Visible = false
		graftDot.ZIndex = 31
		graftDot.Parent = slotContent
		addCorner(graftDot, 999)
		addStroke(graftDot, GW2.InkOutline, 1.2, 0.1)

		radialSlotRefs[spec.organKey] = {
			spec = spec,
			button = slotBtn,
			slotLabel = slotLabel,
			slotLabelStroke = slotLabelStroke,
			slotScale = slotScale,
			slotConstraint = slotSizeConstraint,
			slotPadding = slotPadding,
			slotLabelConstraint = slotLabelConstraint,
			graftDot = graftDot,
			connector = connector,
		}

		panelTrove:Connect(slotBtn.MouseButton1Click, function()
			AudioManager.PlayLab("SelectOrgan")
			local info = getOrganUiInfo(spec.organKey)
			local changedSlot = (selectedOrganSlot ~= spec.organKey)
			selectedOrganSlot = spec.organKey
			selectedGeneSlot = tostring(info.geneSlot or "Degats")
			if changedSlot then
				previewCandidateSpecies = nil
				previewFromInventory = false
			end
			playScaleBounce(slotScale, 0.90, 0.18)
			local st = ctx.GetState()
			refreshOrganSection(st)
			updatePreviewCard(st, selectedMachineSeedKey)
			update3DPreview(st)
			populateDonorPopover(st)
			openDonorPopover()
		end)
	end

	-- Applique l'adaptation responsive initiale une fois les 6 slots et le Pop-over construits
	applyResponsiveStageLayout()

	-- Met à jour la barre `GraftPreviewBar` (`Avant → Après` ou rôle/bonus du slot actif)
	local function updateGraftPreviewBar(state: any)
		if not selectedMachineSeedKey then
			GraftPreviewLabel.Text = "Sélectionne une plante pour prévisualiser l'impact des organes"
			return
		end

		local pId, sId, dna, rarity, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		local normalizedOrgans = getNormalizedOrgans(pId, organs)
		local currentEquipped = tostring(normalizedOrgans[selectedOrganSlot] or pId)
		local info = getOrganUiInfo(selectedOrganSlot)
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local isCustomSeed = typeof(customSeeds) == "table" and customSeeds[selectedMachineSeedKey] ~= nil
		local modeNote = if isCustomSeed then "Sur place • 0 doublon" else "Crée 1 graine greffée"

		if previewCandidateSpecies and previewCandidateSpecies ~= currentEquipped then
			local graftPreview = previewGraftSafe(
				state,
				selectedMachineSeedKey,
				selectedOrganSlot,
				previewCandidateSpecies,
				previewFromInventory
			)
			if graftPreview and graftPreview.beforeStats and graftPreview.afterStats then
				local cmpText = formatGraftComparisonRichText(
					graftPreview.beforeStats,
					graftPreview.afterStats,
					graftPreview.unlockedRecipeName,
					false
				)
				if cmpText ~= "" then
					GraftPreviewLabel.Text = string.format(
						'<font color="#FFD859">%s→%s :</font> %s <font color="#96AEBA">(%s)</font>',
						getShortSpeciesName(currentEquipped),
						getShortSpeciesName(previewCandidateSpecies),
						cmpText,
						modeNote
					)
					return
				end
			end
			GraftPreviewLabel.Text = string.format(
				'<font color="#FFD859">Aperçu %s :</font> %s (%s → %s • %s)',
				tostring(info.label),
				tostring(info.effect),
				getShortSpeciesName(currentEquipped),
				getShortSpeciesName(previewCandidateSpecies),
				modeNote
			)
			return
		end

		-- Si GameOver -> OpenWithCounter a ciblé une espèce non encore débloquée, affiche la recommandation
		if activeCounterSpec and activeCounterSpec.organSlot == selectedOrganSlot then
			local recName = getShortSpeciesName(activeCounterSpec.speciesId)
			local reasonStr = if type(activeCounterSpec.reasonText) == "string"
					and activeCounterSpec.reasonText ~= ""
				then activeCounterSpec.reasonText
				else ("Débloque " .. recName .. " en Boutique ou choisis un donneur")
			GraftPreviewLabel.Text =
				string.format('<font color="#FFD859">🛡️ Contre conseillé (%s) :</font> %s', recName, reasonStr)
			return
		end

		-- Aucun donneur sélectionné : affiche le rôle actuel du slot + bonus courant + synergies actives
		local eqName = getShortSpeciesName(currentEquipped)
		local currentStatNote = tostring(info.effect)
		local activeSyns = evaluateSynergiesSafe(normalizedOrgans, dna)
		if typeof(ctx.GeneticsSystem) == "table" and typeof(ctx.GeneticsSystem.ComputeStats) == "function" then
			local okStats, curStats =
				pcall(ctx.GeneticsSystem.ComputeStats, pId, sId, dna, rarity, nil, normalizedOrgans)
			if okStats and typeof(curStats) == "table" then
				if selectedOrganSlot == "Core" then
					currentStatNote = string.format("⚔️ %d Dégâts", math.round(tonumber(curStats.damage) or 0))
				elseif selectedOrganSlot == "Limbs" then
					local shots = math.max(1, math.round(tonumber(curStats.shotsPerVolley) or 1))
					currentStatNote = string.format("⏱️ %.2fs (%dx)", tonumber(curStats.fireRate) or 0, shots)
				elseif selectedOrganSlot == "Stem" then
					currentStatNote = string.format("❤️ %d PV", math.round(tonumber(curStats.maxHp) or 0))
				elseif selectedOrganSlot == "Base" then
					local sunVal = math.round(tonumber(curStats.sunProduction) or 0)
					currentStatNote = if sunVal > 0
						then string.format("☀️ +%d$ Soleil", sunVal)
						else string.format("🌱 Récolte x%.2f", tonumber(curStats.harvestBonusMultiplier) or 1)
				elseif selectedOrganSlot == "Head" then
					currentStatNote = string.format("✨ %s", tostring(curStats.element or "Neutre"))
				elseif selectedOrganSlot == "Hat" then
					currentStatNote = string.format("👑 %s", tostring(curStats.traitSpecial or "Aucun"))
				end
			end
		end

		local synSuffix = ""
		if #activeSyns > 0 then
			local synNames: { string } = {}
			for _, syn in ipairs(activeSyns) do
				table.insert(synNames, tostring(syn.icon or "✨") .. " " .. tostring(syn.name))
			end
			synSuffix = string.format(' • <font color="#76E4FF">%s</font>', table.concat(synNames, ", "))
		end

		GraftPreviewLabel.Text = string.format(
			'<font color="#FFD859">%s</font> • %s • <font color="#5AE87A">%s</font>%s',
			tostring(info.label),
			eqName,
			currentStatNote,
			synSuffix
		)
	end

	-- Met à jour uniquement le bouton de confirmation de greffe (et l'abordabilité du pop-over si ouvert)
	local function updateGraftConfirmButtonOnly(state: any)
		local vouchers = getDnaVoucherCount(state)
		local shouldShowBadge = vouchers > 0 and selectedMachineSeedKey ~= nil
		if DnaVoucherBadge.Visible ~= shouldShowBadge then
			DnaVoucherBadge.Visible = shouldShowBadge
			applyResponsiveStageLayout()
		end
		if vouchers > 0 then
			DnaVoucherLabel.Text = string.format("🎟️ -50%% CASH (×%d)", vouchers)
		end

		if not selectedMachineSeedKey then
			GraftConfirmBtn.Text = "Sélectionne une plante"
			applyButtonVariant(GraftConfirmBtn, "Muted")
			GraftConfirmBtn.Active = false
			return
		end

		local pId, _, _, _, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		local normalizedOrgans = getNormalizedOrgans(pId, organs)
		local currentEquipped = tostring(normalizedOrgans[selectedOrganSlot] or pId)
		local targetSp = previewCandidateSpecies or currentEquipped
		local cash = if typeof(state) == "table" and typeof(state.cash) == "number" then state.cash else 0
		local organParts = if typeof(state) == "table" and typeof(state.organParts) == "number"
			then math.max(0, math.floor(state.organParts))
			else 0
		local activeCostInfo = if typeof(ctx.GeneticsSystem) == "table"
				and typeof(ctx.GeneticsSystem.GetOrganGraftCost) == "function"
			then ctx.GeneticsSystem.GetOrganGraftCost(selectedOrganSlot, targetSp, previewFromInventory)
			else { cash = 65, organParts = if previewFromInventory then 0 else 1 }
		local rawCashCost = tonumber(activeCostInfo.cash) or 65
		local activeCashCost = if vouchers > 0 then math.max(1, math.floor(rawCashCost * 0.5)) else rawCashCost
		local activePartsCost = math.max(0, math.floor(tonumber(activeCostInfo.organParts) or 0))
		local discountNote = if vouchers > 0 then " (-50%)" else ""

		if targetSp == currentEquipped then
			GraftConfirmBtn.Text = "Choisis un donneur à greffer"
			applyButtonVariant(GraftConfirmBtn, "Slate")
			GraftConfirmBtn.Active = true
		elseif organParts < activePartsCost then
			GraftConfirmBtn.Text = string.format("ORGANES REQUIS  (%d/%d ⚙)", organParts, activePartsCost)
			applyButtonVariant(GraftConfirmBtn, "Red")
			GraftConfirmBtn.Active = true
		elseif cash < activeCashCost then
			GraftConfirmBtn.Text = string.format("CASH REQUIS  (%d $%s)", activeCashCost, discountNote)
			applyButtonVariant(GraftConfirmBtn, "Red")
			GraftConfirmBtn.Active = true
		else
			if activePartsCost > 0 then
				GraftConfirmBtn.Text =
					string.format("GREFFER / FUSER  (%d $ + %d ⚙%s)", activeCashCost, activePartsCost, discountNote)
			else
				GraftConfirmBtn.Text =
					string.format("GREFFER / FUSER  (%d $ • Stock%s)", activeCashCost, discountNote)
			end
			applyButtonVariant(GraftConfirmBtn, "Green")
			GraftConfirmBtn.Active = true
		end

		if DonorPopoverBackdrop.Visible then
			donorPopoverOrganParts = organParts
			for idx, w in pairs(activeDonorRows) do
				local item = donorItems[idx]
				if item then
					w.statusLbl.TextColor3 = if item.isHighlighted
						then GW2.TextOnGold
						elseif donorPopoverOrganParts < item.costParts then GW2.RedText
						elseif item.fromInventory then GW2.GreenText
						else GW2.GoldText
				end
			end
		end
	end

	-- Rafraîchit les 6 slots organes ardoise/or + connecteurs + barre Avant → Après + Bon ADN -50 % + bouton `GREFFER / FUSER`
	refreshOrganSection = function(state: any)
		local vouchers = getDnaVoucherCount(state)
		DnaVoucherBadge.Visible = vouchers > 0 and selectedMachineSeedKey ~= nil
		if vouchers > 0 then
			DnaVoucherLabel.Text = string.format("🎟️ -50%% CASH (×%d)", vouchers)
		end

		applyResponsiveStageLayout()
		updateGraftPreviewBar(state)
		if not selectedMachineSeedKey then
			updateGraftConfirmButtonOnly(state)
			return
		end

		local pId, _, _, _, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		local normalizedOrgans = getNormalizedOrgans(pId, organs)

		for organKey, ref in pairs(radialSlotRefs) do
			local equippedSpecies = tostring(normalizedOrgans[organKey] or pId)
			local isSelected = (organKey == selectedOrganSlot)
			local isPreviewSlot = isSelected
				and (previewCandidateSpecies ~= nil)
				and (previewCandidateSpecies ~= equippedSpecies)
			local isGolden = isSelected or isPreviewSlot

			applySlotActive(ref.button, isGolden)
			setConnectorStyle(
				ref.connector,
				if isGolden then GW2.GoldBg else CONNECTOR_STEEL_BLUE,
				if isGolden then 0.08 else 0.32
			)

			if isPreviewSlot and previewCandidateSpecies then
				ref.slotLabel.Text = "👁 " .. getShortSpeciesName(previewCandidateSpecies)
				ref.slotLabel.TextColor3 = GW2.TextOnGold
				ref.slotLabelStroke.Enabled = false
				ref.graftDot.BackgroundColor3 = GW2.GoldBg
				ref.graftDot.Visible = true
			else
				local isGrafted = (equippedSpecies ~= pId)
				if isGrafted then
					ref.slotLabel.Text = "★ " .. getShortSpeciesName(equippedSpecies)
					ref.slotLabel.TextColor3 = if isGolden then GW2.TextOnGold else GW2.GreenText
					ref.slotLabelStroke.Enabled = not isGolden
					ref.graftDot.BackgroundColor3 = GW2.GreenBg
					ref.graftDot.Visible = true
				else
					ref.slotLabel.Text = ref.spec.shortCode
					ref.slotLabel.TextColor3 = if isGolden then GW2.TextOnGold else GW2.TextPrimary
					ref.slotLabelStroke.Enabled = not isGolden
					ref.graftDot.Visible = false
				end
			end
		end

		updateGraftConfirmButtonOnly(state)

		if DonorPopoverBackdrop.Visible then
			populateDonorPopover(state, true)
		end
	end

	-- ========================================================================
	-- 9. CONNEXIONS DES BOUTONS D'ACTION & REMOTES
	-- ========================================================================

	local refreshGenesTab: (state: any) -> ()

	panelTrove:Connect(TabGraftBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeRightTab = "Graft"
		closeDonorPopover()
		updateTabButtons()
		if MachinePanel.Visible and dirtyTabs.Graft then
			local st = ctx.GetState()
			refreshOrganSection(st)
			update3DPreview(st)
			syncExplodeButton()
			dirtyTabs.Graft = false
		end
	end)

	panelTrove:Connect(TabGenesBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeRightTab = "Genes"
		previewCandidateSpecies = nil
		previewFromInventory = false
		activeCounterSpec = nil
		closeDonorPopover()
		updateTabButtons()
		if MachinePanel.Visible and dirtyTabs.Genes then
			refreshGenesTab(ctx.GetState())
			dirtyTabs.Genes = false
		end
	end)

	panelTrove:Connect(TabFusionBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		activeRightTab = "Fusion"
		previewCandidateSpecies = nil
		previewFromInventory = false
		activeCounterSpec = nil
		closeDonorPopover()
		updateTabButtons()
		if MachinePanel.Visible and dirtyTabs.Fusion then
			local st = ctx.GetState()
			local cashVal = if typeof(st) == "table" and typeof(st.cash) == "number" then math.floor(st.cash) else 0
			local hybridCost = UIHelpers.getHybridCost(ctx.GameConfig)
			HybridizeButton.Text = string.format("FUSIONNER  (%d $)", hybridCost)
			applyButtonVariant(HybridizeButton, if cashVal >= hybridCost then "Green" else "Red")
			updateHybridRecipeHint(st)
			dirtyTabs.Fusion = false
		end
	end)

	panelTrove:Connect(GraftConfirmBtn.MouseButton1Click, function()
		if not selectedMachineSeedKey then
			AudioManager.PlayLab("Error")
			ctx.ShowToast("Sélectionne d'abord une plante dans la liste.", COLORS.AccentBlue, 1.8)
			return
		end
		local state = ctx.GetState()
		local pId, _, _, _, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		local cur = if type(organs) == "table" and type(organs[selectedOrganSlot]) == "string"
			then organs[selectedOrganSlot]
			else pId
		-- Si aucun donneur différent n'est encore choisi, ouvre le sélecteur pour ce slot
		if not previewCandidateSpecies or previewCandidateSpecies == cur then
			AudioManager.PlayUI("Click")
			populateDonorPopover(state)
			openDonorPopover()
			return
		end

		local cash = if typeof(state) == "table" and typeof(state.cash) == "number" then state.cash else 0
		local organParts = if typeof(state) == "table" and typeof(state.organParts) == "number"
			then math.max(0, math.floor(state.organParts))
			else 0
		local vouchers = getDnaVoucherCount(state)
		local costInfo = if typeof(ctx.GeneticsSystem) == "table"
				and typeof(ctx.GeneticsSystem.GetOrganGraftCost) == "function"
			then ctx.GeneticsSystem.GetOrganGraftCost(selectedOrganSlot, previewCandidateSpecies, previewFromInventory)
			else { cash = 65, organParts = if previewFromInventory then 0 else 1 }
		local rawCashCost = tonumber(costInfo.cash) or 65
		local cashCost = if vouchers > 0 then math.max(1, math.floor(rawCashCost * 0.5)) else rawCashCost
		local partsCost = math.max(0, math.floor(tonumber(costInfo.organParts) or 0))
		if organParts < partsCost then
			AudioManager.PlayLab("Error")
			ctx.ShowToast(
				string.format("⚙️ %d Pièce(s) d'Organe requise(s) (tu en as %d) !", partsCost, organParts),
				COLORS.AccentRed,
				2.2
			)
			return
		end
		if cash < cashCost then
			AudioManager.PlayLab("Error")
			ctx.ShowToast(
				string.format("💸 %s requis pour cette greffe !", UIHelpers.formatCash(cashCost)),
				COLORS.AccentRed,
				2.0
			)
			return
		end
		local graftRemote = if ctx.Remotes then ctx.Remotes.GraftOrgan else nil
		if graftRemote then
			AudioManager.PlayUI("Click")
			activeCounterSpec = nil
			playScaleBounce(GraftBtnScale, 0.94, 0.16)
			graftRemote:FireServer(
				selectedMachineSeedKey,
				selectedOrganSlot,
				previewCandidateSpecies,
				previewFromInventory
			)
		else
			AudioManager.PlayLab("Error")
			ctx.ShowToast("⚠️ Remote GraftOrgan introuvable.", COLORS.AccentRed)
		end
	end)

	local function submitRename()
		if not selectedMachineSeedKey then
			return
		end
		AudioManager.PlayUI("Click")
		local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
		if manageRemote then
			manageRemote:FireServer("Rename", selectedMachineSeedKey, RenameSeedInput.Text)
		end
		renameBarOpen = false
		updateSeedScrollBounds()
	end

	panelTrove:Connect(FavoriteSeedBtn.MouseButton1Click, function()
		if not selectedMachineSeedKey then
			return
		end
		AudioManager.PlayUI("Click")
		local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
		if manageRemote then
			manageRemote:FireServer("ToggleFavorite", selectedMachineSeedKey)
		end
	end)

	panelTrove:Connect(RenameToggleBtn.MouseButton1Click, function()
		if not selectedMachineSeedKey then
			return
		end
		AudioManager.PlayUI("Click")
		renameBarOpen = not renameBarOpen
		updateSeedScrollBounds()
		if renameBarOpen then
			RenameSeedInput:CaptureFocus()
		end
	end)

	panelTrove:Connect(RenameConfirmBtn.MouseButton1Click, submitRename)
	panelTrove:Connect(RenameSeedInput.FocusLost, function(enterPressed: boolean)
		if enterPressed then
			submitRename()
		end
	end)

	panelTrove:Connect(RecycleSeedBtn.MouseButton1Click, function()
		if not selectedMachineSeedKey then
			return
		end
		local state = ctx.GetState()
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local custom = if typeof(customSeeds) == "table" then customSeeds[selectedMachineSeedKey] else nil
		if typeof(custom) == "table" and custom.isFavorite == true then
			AudioManager.PlayLab("Error")
			ctx.ShowToast("⭐ Retire le Favori avant de recycler cette graine.", COLORS.AccentOrange, 2.0)
			return
		end

		local now = os.clock()
		if recycleConfirmSeedKey ~= selectedMachineSeedKey or now >= recycleConfirmDeadline then
			recycleConfirmSeedKey = selectedMachineSeedKey
			recycleConfirmDeadline = now + 4.0
			AudioManager.PlayUI("Click")
			local refund = if typeof(custom) == "table" then (tonumber(custom.recycleRefund) or 35) else 35
			ctx.ShowToast(
				string.format("Clique encore pour recycler (+%d $ & +1 ⚙️) !", refund),
				COLORS.AccentOrange,
				2.2
			)
			updateCustomSeedActionsBar(state, selectedMachineSeedKey)
			return
		end

		recycleConfirmSeedKey = nil
		recycleConfirmDeadline = 0
		AudioManager.PlayUI("Click")
		local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
		if manageRemote then
			manageRemote:FireServer("Recycle", selectedMachineSeedKey)
		end
	end)

	panelTrove:Connect(PreviewConfirmBtn.MouseButton1Click, function()
		if not selectedMachineSeedKey then
			return
		end
		local state = ctx.GetState()
		local pId, sId, dna, rarity, organs = resolveSeedMeta(state, selectedMachineSeedKey)
		if typeof(ctx.GeneticsSystem) == "table" and typeof(ctx.GeneticsSystem.PreviewGeneUpgrade) == "function" then
			local preview = ctx.GeneticsSystem.PreviewGeneUpgrade(pId, sId, dna, selectedGeneSlot, rarity, organs)
			if preview.isMaxed then
				AudioManager.PlayLab("Error")
				ctx.ShowToast("✅ Ce gène est déjà au niveau maximum (5/5) !", COLORS.AccentGreen, 1.8)
				return
			end
			local cost = tonumber(preview.cost) or 0
			local cash = if typeof(state) == "table" and typeof(state.cash) == "number" then state.cash else 0
			if cash < cost then
				AudioManager.PlayLab("Error")
				ctx.ShowToast(
					string.format("💸 %s requis pour cette mutation !", UIHelpers.formatCash(cost)),
					COLORS.AccentRed,
					1.8
				)
				return
			end
		end
		AudioManager.PlayUI("Click")
		local mutateRemote = if ctx.Remotes then ctx.Remotes.MutateGene else nil
		if mutateRemote then
			mutateRemote:FireServer(selectedMachineSeedKey, selectedGeneSlot, "Upgrade")
		end
	end)

	local function cycleHybridParent(which: "A" | "B")
		local state = ctx.GetState()
		local keys = UIHelpers.getAllOwnedSeedKeys(state, ctx.GameConfig)
		if #keys == 0 then
			return
		end
		local currentKey = if which == "A" then hybridParentA else hybridParentB
		local nextIndex = 1
		if currentKey then
			for i, key in ipairs(keys) do
				if key == currentKey then
					nextIndex = (i % #keys) + 1
					break
				end
			end
		end
		if which == "A" then
			hybridParentA = keys[nextIndex]
		else
			hybridParentB = keys[nextIndex]
		end
		updateHybridRecipeHint(state)
	end

	panelTrove:Connect(HybridParentABtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		cycleHybridParent("A")
	end)
	panelTrove:Connect(HybridParentBBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		cycleHybridParent("B")
	end)
	panelTrove:Connect(UseActiveABtn.MouseButton1Click, function()
		if selectedMachineSeedKey then
			AudioManager.PlayUI("Click")
			hybridParentA = selectedMachineSeedKey
			updateHybridRecipeHint(ctx.GetState())
		end
	end)
	panelTrove:Connect(UseActiveBBtn.MouseButton1Click, function()
		if selectedMachineSeedKey then
			AudioManager.PlayUI("Click")
			hybridParentB = selectedMachineSeedKey
			updateHybridRecipeHint(ctx.GetState())
		end
	end)

	panelTrove:Connect(AbsorbToggleBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		absorbHybridIntoA = not absorbHybridIntoA
		updateHybridRecipeHint(ctx.GetState())
	end)

	panelTrove:Connect(HybridizeButton.MouseButton1Click, function()
		if not hybridParentA or not hybridParentB then
			AudioManager.PlayLab("Error")
			ctx.ShowToast("⚠️ Choisis Parent A et Parent B !", COLORS.AccentOrange)
			return
		end
		local hybridizeRemote = if ctx.Remotes then ctx.Remotes.HybridizeSeeds else nil
		if not hybridizeRemote then
			AudioManager.PlayLab("Error")
			ctx.ShowToast("⚠️ Remote HybridizeSeeds introuvable.", COLORS.AccentRed)
			return
		end
		AudioManager.PlayUI("Click")
		local state = ctx.GetState()
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local isCustomA = typeof(customSeeds) == "table" and customSeeds[hybridParentA] ~= nil
		hybridizeRemote:FireServer(hybridParentA, hybridParentB, isCustomA and absorbHybridIntoA)
	end)

	panelTrove:Connect(MachinePanel:GetPropertyChangedSignal("Visible"), function()
		if MachinePanel.Visible then
			AudioManager.PlayLab("Open")
			applyResponsiveStageLayout()
			syncExplodeButton()
		else
			previewCandidateSpecies = nil
			previewFromInventory = false
			activeCounterSpec = nil
			recycleConfirmSeedKey = nil
			recycleConfirmDeadline = 0
			renameBarOpen = false
			closeDonorPopover()
			if viewportPreview and typeof(viewportPreview.CancelSequences) == "function" then
				viewportPreview.CancelSequences()
			end
			resetLabJuiceOverlays()
			updateSeedScrollBounds()
		end
	end)

	MachinePanel.Destroying:Connect(function()
		resetLabJuiceOverlays()
		for _, tw in pairs(activeTweens) do
			tw:Cancel()
		end
		table.clear(activeTweens)
		panelTrove:Clean()
	end)

	-- ========================================================================
	-- 10. POOL VIRTUALISÉ COLONNE GAUCHE (`SeedListScroll`) & RAFRAÎCHISSEMENT
	-- ========================================================================

	type SeedItem = {
		seedKey: string,
		baseSpeciesId: string,
		displayName: string,
		subText: string,
		rarity: string,
		isCustom: boolean,
		isSelected: boolean,
		yTop: number,
	}
	type SeedRowWidget = {
		btn: TextButton,
		arrowLbl: TextLabel,
		img: ImageLabel,
		fb: Frame,
		fbTxt: TextLabel,
		nameLbl: TextLabel,
		typeLbl: TextLabel,
		rarityInner: Frame,
		boundIdx: number?,
		boundKey: string?,
	}

	local seedItems: { SeedItem } = {}
	local seedRowPool: { SeedRowWidget } = {}
	local activeSeedRows: { [number]: SeedRowWidget } = {}
	local refreshMachinePanel: () -> ()

	local function acquireSeedRow(): SeedRowWidget
		local recycled = table.remove(seedRowPool)
		if recycled then
			recycled.btn.Visible = true
			return recycled
		end
		local rowBtn = Instance.new("TextButton")
		rowBtn.Name = "VirtualSeedRow"
		rowBtn.Size = UDim2.new(1, -4, 0, 46)
		rowBtn.BackgroundColor3 = GW2.SlateCard
		rowBtn.Text = ""
		rowBtn.AutoButtonColor = false
		rowBtn.ZIndex = 24
		rowBtn.Parent = SeedListScroll
		applySlotActive(rowBtn, false)
		local rowContent = createPaddedContent(rowBtn, 3, 6, 3, 4)

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Name = "SelectedArrow"
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.AnchorPoint = Vector2.new(0, 0.5)
		arrowLbl.Position = UDim2.fromScale(0, 0.5)
		arrowLbl.Size = UDim2.fromOffset(10, 18)
		arrowLbl.Font = Enum.Font.GothamBlack
		arrowLbl.TextSize = 13
		arrowLbl.TextColor3 = GW2.TextOnGold
		arrowLbl.Text = ">"
		arrowLbl.Visible = false
		arrowLbl.ZIndex = 26
		arrowLbl.Parent = rowContent

		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.AnchorPoint = Vector2.new(0, 0.5)
		img.Position = UDim2.new(0, 10, 0.5, 0)
		img.Size = UDim2.fromOffset(34, 34)
		img.ScaleType = Enum.ScaleType.Fit
		img.ZIndex = 26
		img.Parent = rowContent

		local fb = Instance.new("Frame")
		fb.AnchorPoint = Vector2.new(0, 0.5)
		fb.Position = UDim2.new(0, 10, 0.5, 0)
		fb.Size = UDim2.fromOffset(34, 34)
		fb.BorderSizePixel = 0
		fb.Visible = false
		fb.ZIndex = 26
		fb.Parent = rowContent
		addCorner(fb, 8)
		addStroke(fb, Color3.fromRGB(240, 246, 255), 1.2, 0.25)

		local fbTxt = Instance.new("TextLabel")
		fbTxt.BackgroundTransparency = 1
		fbTxt.AnchorPoint = Vector2.new(0.5, 0.5)
		fbTxt.Position = UDim2.fromScale(0.5, 0.5)
		fbTxt.Size = UDim2.fromScale(0.9, 0.72)
		fbTxt.Font = Enum.Font.GothamBlack
		fbTxt.TextScaled = true
		fbTxt.TextColor3 = WHITE_TEXT
		fbTxt.ZIndex = 27
		fbTxt.Parent = fb

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Name = "SeedName"
		nameLbl.BackgroundTransparency = 1
		nameLbl.Position = UDim2.fromOffset(48, 3)
		nameLbl.Size = UDim2.new(1, -52, 0, 19)
		nameLbl.Font = Enum.Font.GothamBlack
		nameLbl.TextSize = 12
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.TextColor3 = GW2.TextPrimary
		nameLbl.ZIndex = 26
		nameLbl.Parent = rowContent

		local typeLbl = Instance.new("TextLabel")
		typeLbl.Name = "SeedSub"
		typeLbl.BackgroundTransparency = 1
		typeLbl.Position = UDim2.fromOffset(48, 22)
		typeLbl.Size = UDim2.new(1, -66, 0, 14)
		typeLbl.Font = Enum.Font.GothamBold
		typeLbl.TextSize = 9
		typeLbl.TextXAlignment = Enum.TextXAlignment.Left
		typeLbl.TextTruncate = Enum.TextTruncate.AtEnd
		typeLbl.TextColor3 = GW2.TextSecondary
		typeLbl.ZIndex = 26
		typeLbl.Parent = rowContent

		local diamond = Instance.new("Frame")
		diamond.Name = "SeedRarityDiamond"
		diamond.BackgroundTransparency = 1
		diamond.AnchorPoint = Vector2.new(1, 1)
		diamond.Position = UDim2.new(1, -2, 1, -2)
		diamond.Size = UDim2.fromOffset(10, 10)
		diamond.ZIndex = 27
		diamond.Parent = rowContent
		local diamondInner = Instance.new("Frame")
		diamondInner.AnchorPoint = Vector2.new(0.5, 0.5)
		diamondInner.Position = UDim2.fromScale(0.5, 0.5)
		diamondInner.Size = UDim2.fromScale(0.68, 0.68)
		diamondInner.Rotation = 45
		diamondInner.BorderSizePixel = 0
		diamondInner.ZIndex = 28
		diamondInner.Parent = diamond
		addCorner(diamondInner, 2)
		addStroke(diamondInner, WHITE_TEXT, 1.0, 0.15)

		local widget: SeedRowWidget = {
			btn = rowBtn,
			arrowLbl = arrowLbl,
			img = img,
			fb = fb,
			fbTxt = fbTxt,
			nameLbl = nameLbl,
			typeLbl = typeLbl,
			rarityInner = diamondInner,
			boundIdx = nil,
			boundKey = nil,
		}

		panelTrove:Connect(rowBtn.MouseButton1Click, function()
			if not widget.boundKey then
				return
			end
			AudioManager.PlayUI("Click")
			selectedMachineSeedKey = widget.boundKey
			previewCandidateSpecies = nil
			previewFromInventory = false
			recycleConfirmSeedKey = nil
			recycleConfirmDeadline = 0
			renameBarOpen = false
			closeDonorPopover()
			refreshMachinePanel()
		end)

		return widget
	end

	local function bindSeedRow(w: SeedRowWidget, idx: number, item: SeedItem)
		w.boundIdx = idx
		w.boundKey = item.seedKey
		w.btn.Name = "SeedRow_" .. item.seedKey
		w.btn.Position = UDim2.fromOffset(0, item.yTop)
		w.btn.BackgroundColor3 = if item.isSelected then GW2.GoldBg else GW2.SlateCard
		applySlotActive(w.btn, item.isSelected)
		w.arrowLbl.Visible = item.isSelected
		bindMachinePortrait(item.baseSpeciesId, w.img, w.fb, w.fbTxt)
		w.nameLbl.TextColor3 = if item.isSelected then GW2.TextOnGold else GW2.TextPrimary
		w.nameLbl.Text = item.displayName
		w.typeLbl.TextColor3 = if item.isSelected
			then SUBTEXT_ON_GOLD
			elseif item.isCustom then GW2.GreenText
			else GW2.TextSecondary
		w.typeLbl.Text = item.subText
		w.rarityInner.BackgroundColor3 = UIHelpers.getRarityBadgeColor(ctx.GameConfig, item.rarity)
	end

	local function renderVisibleSeeds()
		local canvasY = SeedListScroll.CanvasPosition.Y
		local viewH = math.max(180, SeedListScroll.AbsoluteSize.Y)
		local minY = canvasY - 64
		local maxY = canvasY + viewH + 80
		local needed: { [number]: boolean } = {}
		for idx, item in ipairs(seedItems) do
			if (item.yTop + 46) >= minY and item.yTop <= maxY then
				needed[idx] = true
			end
		end
		for idx, w in pairs(activeSeedRows) do
			if not needed[idx] then
				activeSeedRows[idx] = nil
				w.boundIdx = nil
				w.boundKey = nil
				w.btn.Visible = false
				table.insert(seedRowPool, w)
			end
		end
		for idx in pairs(needed) do
			if not activeSeedRows[idx] then
				local w = acquireSeedRow()
				bindSeedRow(w, idx, seedItems[idx])
				activeSeedRows[idx] = w
			end
		end
	end

	panelTrove:Connect(SeedListScroll:GetPropertyChangedSignal("CanvasPosition"), renderVisibleSeeds)
	panelTrove:Connect(SeedListScroll:GetPropertyChangedSignal("AbsoluteSize"), renderVisibleSeeds)

	if typeof(ThemeAssets.OnSkinToggleChanged) == "function" then
		local unsubSkin = ThemeAssets.OnSkinToggleChanged(function()
			for idx, w in pairs(activeSeedRows) do
				if seedItems[idx] then
					bindSeedRow(w, idx, seedItems[idx])
				end
			end
			for idx, w in pairs(activeDonorRows) do
				if donorItems[idx] then
					bindDonorRow(w, idx, donorItems[idx])
				end
			end
		end)
		panelTrove:Add(unsubSkin)
	end

	-- Rafraîchit la colonne gauche et UNIQUEMENT l'onglet actif ; marque les onglets cachés dirty
	refreshMachinePanel = function()
		local state = ctx.GetState()
		local cash = if typeof(state) == "table" and typeof(state.cash) == "number" then math.floor(state.cash) else 0
		local organParts = if typeof(state) == "table" and typeof(state.organParts) == "number"
			then math.max(0, math.floor(state.organParts))
			else 0
		CashValueLabel.Text = UIHelpers.formatCash(cash)
		PartsValueLabel.Text = tostring(organParts)

		dirtyTabs.Graft = true
		dirtyTabs.Genes = true
		dirtyTabs.Fusion = true

		if not MachinePanel.Visible then
			return
		end

		updateTabButtons()

		local ownedKeys = UIHelpers.getAllOwnedSeedKeys(state, ctx.GameConfig)
		if not selectedMachineSeedKey or not table.find(ownedKeys, selectedMachineSeedKey) then
			selectedMachineSeedKey = ownedKeys[1]
			previewCandidateSpecies = nil
			previewFromInventory = false
			renameBarOpen = false
		end
		if not hybridParentA or not table.find(ownedKeys, hybridParentA) then
			hybridParentA = ownedKeys[1]
		end
		if not hybridParentB or not table.find(ownedKeys, hybridParentB) then
			hybridParentB = ownedKeys[2] or ownedKeys[1]
		end

		-- 1) Colonne gauche : Liste virtualisée de plantes style GW2 *Promotions*
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		for idx, w in pairs(activeSeedRows) do
			activeSeedRows[idx] = nil
			w.boundIdx = nil
			w.boundKey = nil
			w.btn.Visible = false
			table.insert(seedRowPool, w)
		end
		table.clear(seedItems)

		local yCursor = 0
		for _, seedKey in ipairs(ownedKeys) do
			local customEntry = if typeof(customSeeds) == "table" then customSeeds[seedKey] else nil
			local isCustom = typeof(customEntry) == "table"
			local isFav = isCustom and customEntry.isFavorite == true
			local isSelected = (seedKey == selectedMachineSeedKey)
			local baseSpeciesId, _, _, seedRarity = resolveSeedMeta(state, seedKey)
			local subPrefix = if isFav then "⭐ " elseif isCustom then "🧬 " else ""
			local subText = if isCustom then (subPrefix .. tostring(seedRarity or "Custom")) else "Base"

			table.insert(seedItems, {
				seedKey = seedKey,
				baseSpeciesId = baseSpeciesId,
				displayName = UIHelpers.getSeedDisplayName(state, ctx.GameConfig, seedKey),
				subText = subText,
				rarity = tostring(seedRarity or "Commun"),
				isCustom = isCustom,
				isSelected = isSelected,
				yTop = yCursor,
			})
			yCursor += 52
		end

		SeedListScroll.CanvasSize = UDim2.fromOffset(0, math.max(0, yCursor))
		renderVisibleSeeds()
		updateCustomSeedActionsBar(state, selectedMachineSeedKey)

		-- 2) Rafraîchit uniquement l'onglet actif à l'écran
		if activeRightTab == "Graft" then
			refreshOrganSection(state)
			update3DPreview(state)
			syncExplodeButton()
			dirtyTabs.Graft = false
		elseif activeRightTab == "Genes" then
			refreshGenesTab(state)
			dirtyTabs.Genes = false
		else
			local hybridCost = UIHelpers.getHybridCost(ctx.GameConfig)
			HybridizeButton.Text = string.format("FUSIONNER  (%d $)", hybridCost)
			applyButtonVariant(HybridizeButton, if cash >= hybridCost then "Green" else "Red")
			updateHybridRecipeHint(state)
			dirtyTabs.Fusion = false
		end
	end

	-- Rafraîchit uniquement l'onglet Gènes + File de Loot + Banque génétique (appelé à la demande)
	refreshGenesTab = function(state: any)
		table.clear(geneRowRefs)
		clearGuiChildren(GenesAndBankScroll)

		local cashVal = if typeof(state) == "table" and typeof(state.cash) == "number"
			then math.floor(state.cash)
			else 0
		local orderCursor = 1
		if selectedMachineSeedKey then
			local activeSeedKey = selectedMachineSeedKey
			local _, _, genes, _, organs = resolveSeedMeta(state, activeSeedKey)

			for _, slotInfo in ipairs(GENE_SLOTS) do
				local geneVal = genes[slotInfo.key]
				local organInfo = if typeof(ctx.GeneticsSystem) == "table"
						and typeof(ctx.GeneticsSystem.GetOrganMapping) == "function"
					then ctx.GeneticsSystem.GetOrganMapping(slotInfo.key)
					else nil
				local organKey = if organInfo then tostring(organInfo.organKey) else "Core"
				local upgradeCost = if typeof(ctx.GeneticsSystem) == "table"
						and typeof(ctx.GeneticsSystem.GetUpgradeCost) == "function"
					then ctx.GeneticsSystem.GetUpgradeCost(slotInfo.key, geneVal)
					else nil
				local isGeneSel = (slotInfo.key == selectedGeneSlot)

				local row = Instance.new("Frame")
				row.Name = "GeneRow_" .. slotInfo.key
				row.LayoutOrder = orderCursor
				orderCursor += 1
				row.Size = UDim2.new(1, -6, 0, 56)
				row.BackgroundColor3 = GW2.SlateCard
				row.ZIndex = 24
				row.Parent = GenesAndBankScroll
				applySlotActive(row, isGeneSel)
				local geneRowContent = createPaddedContent(row, 6, 8, 6, 8)

				Skin.CreateIcon("Organs", organKey, {
					name = "GeneOrganIcon",
					size = UDim2.fromOffset(34, 34),
					position = UDim2.fromScale(0, 0.5),
					anchorPoint = Vector2.new(0, 0.5),
					zIndex = 25,
					parent = geneRowContent,
				})

				local selectGeneBtn = Instance.new("TextButton")
				selectGeneBtn.Name = "SelectGeneBtn"
				selectGeneBtn.BackgroundTransparency = 1
				selectGeneBtn.Size = UDim2.new(1, -156, 1, 0)
				selectGeneBtn.Text = ""
				selectGeneBtn.ZIndex = 26
				selectGeneBtn.Parent = geneRowContent
				selectGeneBtn.MouseButton1Click:Connect(function()
					AudioManager.PlayLab("SelectOrgan")
					selectedGeneSlot = slotInfo.key
					selectedOrganSlot = organKey
					dirtyTabs.Graft = true
					updatePreviewCard(ctx.GetState(), activeSeedKey)
				end)

				local organSuffix = if organInfo then (" • " .. tostring(organInfo.label)) else ""
				local nameLbl = Instance.new("TextLabel")
				nameLbl.BackgroundTransparency = 1
				nameLbl.Position = UDim2.fromOffset(42, 2)
				nameLbl.Size = UDim2.new(1, -198, 0, 20)
				nameLbl.Font = Enum.Font.GothamBlack
				nameLbl.TextSize = 12
				nameLbl.TextXAlignment = Enum.TextXAlignment.Left
				nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
				nameLbl.TextColor3 = if isGeneSel then GW2.TextOnGold else GW2.TextPrimary
				nameLbl.Text = slotInfo.label .. organSuffix
				nameLbl.ZIndex = 25
				nameLbl.Parent = geneRowContent

				local originNote = ""
				if type(organs) == "table" and type(organs[organKey]) == "string" then
					originNote = " • " .. getShortSpeciesName(organs[organKey])
				end

				local valLbl = Instance.new("TextLabel")
				valLbl.BackgroundTransparency = 1
				valLbl.Position = UDim2.fromOffset(42, 23)
				valLbl.Size = UDim2.new(1, -198, 0, 18)
				valLbl.Font = Enum.Font.GothamBold
				valLbl.TextSize = 11
				valLbl.TextXAlignment = Enum.TextXAlignment.Left
				valLbl.TextTruncate = Enum.TextTruncate.AtEnd
				valLbl.TextColor3 = if isGeneSel then SUBTEXT_ON_GOLD else GW2.GreenText
				valLbl.Text = UIHelpers.formatGeneValue(ctx.GeneticsSystem, slotInfo.key, geneVal) .. originNote
				valLbl.ZIndex = 25
				valLbl.Parent = geneRowContent

				local mutateBtn = Instance.new("TextButton")
				mutateBtn.Name = "MutateBtn"
				mutateBtn.AnchorPoint = Vector2.new(1, 0.5)
				mutateBtn.Position = UDim2.new(1, -74, 0.5, 0)
				mutateBtn.Size = UDim2.fromOffset(72, 36)
				mutateBtn.BackgroundColor3 = GW2.GreenBg
				mutateBtn.Font = Enum.Font.GothamBlack
				mutateBtn.TextScaled = true
				mutateBtn.TextColor3 = WHITE_TEXT
				if not upgradeCost then
					mutateBtn.Text = "✅ MAX"
					mutateBtn.Active = false
				elseif slotInfo.key == "Element" or slotInfo.key == "TraitSpecial" then
					mutateBtn.Text = string.format("🎲 %s", UIHelpers.formatCash(upgradeCost))
				else
					mutateBtn.Text = UIHelpers.formatCash(upgradeCost)
				end
				mutateBtn.ZIndex = 25
				mutateBtn.Parent = geneRowContent
				addTextSizeConstraint(mutateBtn, 9, 12)
				local mutateVariant = if not upgradeCost
					then "Muted"
					elseif cashVal >= (upgradeCost :: number) then "Green"
					else "Red"
				applyButtonVariant(mutateBtn, mutateVariant, { sliceScale = 0.28 })

				geneRowRefs[slotInfo.key] = {
					row = row,
					nameLbl = nameLbl,
					valLbl = valLbl,
					mutateBtn = mutateBtn,
					upgradeCost = if typeof(upgradeCost) == "number" then upgradeCost else nil,
				}

				mutateBtn.MouseButton1Click:Connect(function()
					selectedGeneSlot = slotInfo.key
					updatePreviewCard(ctx.GetState(), activeSeedKey)
					if not upgradeCost then
						AudioManager.PlayLab("Error")
						ctx.ShowToast("✅ Ce gène est déjà au maximum (5/5).", COLORS.AccentGreen, 1.8)
						return
					end
					AudioManager.PlayUI("Click")
					local mutateRemote = if ctx.Remotes then ctx.Remotes.MutateGene else nil
					if mutateRemote then
						mutateRemote:FireServer(activeSeedKey, slotInfo.key, "Upgrade")
					end
				end)

				local extractBtn = Instance.new("TextButton")
				extractBtn.Name = "ExtractBtn"
				extractBtn.AnchorPoint = Vector2.new(1, 0.5)
				extractBtn.Position = UDim2.fromScale(1, 0.5)
				extractBtn.Size = UDim2.fromOffset(68, 36)
				extractBtn.BackgroundColor3 = GW2.SlatePanel
				extractBtn.Font = Enum.Font.GothamBlack
				extractBtn.TextScaled = true
				extractBtn.TextColor3 = GW2.TextPrimary
				extractBtn.Text = "Extraire"
				extractBtn.ZIndex = 25
				extractBtn.Parent = geneRowContent
				addTextSizeConstraint(extractBtn, 9, 11)
				applyButtonVariant(extractBtn, "Slate", { sliceScale = 0.28 })

				extractBtn.MouseButton1Click:Connect(function()
					AudioManager.PlayUI("Click")
					local extractRemote = if ctx.Remotes then ctx.Remotes.ExtractGene else nil
					if extractRemote then
						extractRemote:FireServer(activeSeedKey, slotInfo.key)
					end
				end)
			end
			updatePreviewCard(state, activeSeedKey)
		else
			updatePreviewCard(state, nil)
		end

		-- File de Loot en attente (cartes sombres GW2)
		local pendingLoot = if typeof(state) == "table" and typeof(state.pendingSeedLoot) == "table"
			then state.pendingSeedLoot
			else {}
		local maxPending = if typeof(state) == "table" and typeof(state.maxPendingLoot) == "number"
			then state.maxPendingLoot
			else 6
		if #pendingLoot > 0 then
			local lootHdr = Instance.new("TextLabel")
			lootHdr.Name = "PendingLootHeader"
			lootHdr.LayoutOrder = orderCursor
			orderCursor += 1
			lootHdr.BackgroundTransparency = 1
			lootHdr.Size = UDim2.new(1, -6, 0, 22)
			lootHdr.Font = Enum.Font.GothamBlack
			lootHdr.TextSize = 12
			lootHdr.TextXAlignment = Enum.TextXAlignment.Left
			lootHdr.TextColor3 = GW2.GoldText
			lootHdr.Text = string.format("📦 File de Loot (%d/%d)", #pendingLoot, maxPending)
			lootHdr.ZIndex = 24
			lootHdr.Parent = GenesAndBankScroll

			for _, entry in ipairs(pendingLoot) do
				local uid = tostring(entry.uid or "")
				local entryPrimaryId = tostring(entry.primaryId or "PistoSigma")
				local entryRarity = tostring(entry.rarity or "Rare")

				local pCard = Instance.new("Frame")
				pCard.Name = "PendingCard_" .. uid
				pCard.LayoutOrder = orderCursor
				orderCursor += 1
				pCard.Size = UDim2.new(1, -6, 0, 60)
				pCard.BackgroundColor3 = GW2.SlateCard
				pCard.ZIndex = 24
				pCard.Parent = GenesAndBankScroll
				applySlotActive(pCard, false)
				local pCardContent = createPaddedContent(pCard, 6, 8, 6, 8)

				createSpeciesPortrait(
					entryPrimaryId,
					pCardContent,
					UDim2.fromOffset(40, 40),
					UDim2.fromScale(0, 0.5),
					Vector2.new(0, 0.5),
					25
				)

				createRarityDiamondSafe(entryRarity, {
					name = "LootRarityDiamond",
					size = UDim2.fromOffset(12, 12),
					position = UDim2.new(0, 2, 1, -2),
					anchorPoint = Vector2.new(0, 1),
					zIndex = 27,
					parent = pCardContent,
				})

				local pTitle = Instance.new("TextLabel")
				pTitle.BackgroundTransparency = 1
				pTitle.Position = UDim2.fromOffset(48, 0)
				pTitle.Size = UDim2.new(1, -50, 0, 18)
				pTitle.Font = Enum.Font.GothamBlack
				pTitle.TextSize = 11
				pTitle.TextTruncate = Enum.TextTruncate.AtEnd
				pTitle.TextXAlignment = Enum.TextXAlignment.Left
				pTitle.TextColor3 = GW2.TextPrimary
				pTitle.Text = string.format("%s [%s]", tostring(entry.displayName or entryPrimaryId), entryRarity)
				pTitle.ZIndex = 25
				pTitle.Parent = pCardContent

				local btnRow = Instance.new("Frame")
				btnRow.BackgroundTransparency = 1
				btnRow.Position = UDim2.fromOffset(48, 20)
				btnRow.Size = UDim2.new(1, -50, 0, 26)
				btnRow.ZIndex = 25
				btnRow.Parent = pCardContent

				local claimBtn = Instance.new("TextButton")
				claimBtn.Position = UDim2.fromScale(0, 0)
				claimBtn.Size = UDim2.new(0.33, -3, 1, 0)
				claimBtn.BackgroundColor3 = GW2.GreenBg
				claimBtn.Font = Enum.Font.GothamBlack
				claimBtn.TextScaled = true
				claimBtn.TextColor3 = WHITE_TEXT
				claimBtn.Text = "Garder"
				claimBtn.ZIndex = 25
				claimBtn.Parent = btnRow
				addTextSizeConstraint(claimBtn, 9, 11)
				applyButtonVariant(claimBtn, "Green", { sliceScale = 0.26 })
				claimBtn.MouseButton1Click:Connect(function()
					AudioManager.PlayUI("Click")
					local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
					if manageRemote then
						manageRemote:FireServer("ClaimPendingLoot", uid, "Claim")
					end
				end)

				local extractLootBtn = Instance.new("TextButton")
				extractLootBtn.Position = UDim2.fromScale(0.333, 0)
				extractLootBtn.Size = UDim2.new(0.333, -3, 1, 0)
				extractLootBtn.BackgroundColor3 = GW2.SlatePanel
				extractLootBtn.Font = Enum.Font.GothamBlack
				extractLootBtn.TextScaled = true
				extractLootBtn.TextColor3 = GW2.TextPrimary
				extractLootBtn.Text = "Extraire"
				extractLootBtn.ZIndex = 25
				extractLootBtn.Parent = btnRow
				addTextSizeConstraint(extractLootBtn, 9, 11)
				applyButtonVariant(extractLootBtn, "Slate", { sliceScale = 0.26 })
				extractLootBtn.MouseButton1Click:Connect(function()
					AudioManager.PlayUI("Click")
					local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
					if manageRemote then
						manageRemote:FireServer("ClaimPendingLoot", uid, "ExtractGene")
					end
				end)

				local recycleLootBtn = Instance.new("TextButton")
				recycleLootBtn.Position = UDim2.fromScale(0.667, 0)
				recycleLootBtn.Size = UDim2.fromScale(0.333, 1)
				recycleLootBtn.BackgroundColor3 = GW2.RedBg
				recycleLootBtn.Font = Enum.Font.GothamBlack
				recycleLootBtn.TextScaled = true
				recycleLootBtn.TextColor3 = WHITE_TEXT
				recycleLootBtn.Text = string.format("♻️ +%d$", tonumber(entry.recycleRefund) or 35)
				recycleLootBtn.ZIndex = 25
				recycleLootBtn.Parent = btnRow
				addTextSizeConstraint(recycleLootBtn, 9, 11)
				applyButtonVariant(recycleLootBtn, "Red", { sliceScale = 0.26 })
				recycleLootBtn.MouseButton1Click:Connect(function()
					AudioManager.PlayUI("Click")
					local manageRemote = if ctx.Remotes then ctx.Remotes.ManageCustomSeed else nil
					if manageRemote then
						manageRemote:FireServer("ClaimPendingLoot", uid, "ConvertCash")
					end
				end)
			end
		end

		-- Banque de Gènes (cartes ardoise GW2)
		local bank = if typeof(state) == "table" then state.geneBank else nil
		local bankCount = if typeof(bank) == "table" then #bank else 0
		local bankHdr = Instance.new("TextLabel")
		bankHdr.Name = "BankSectionHeader"
		bankHdr.LayoutOrder = orderCursor
		orderCursor += 1
		bankHdr.BackgroundTransparency = 1
		bankHdr.Size = UDim2.new(1, -6, 0, 22)
		bankHdr.Font = Enum.Font.GothamBlack
		bankHdr.TextSize = 12
		bankHdr.TextXAlignment = Enum.TextXAlignment.Left
		bankHdr.TextColor3 = GW2.CyanText
		bankHdr.Text = string.format("🧪 Banque de Gènes (%d/20)", bankCount)
		bankHdr.ZIndex = 24
		bankHdr.Parent = GenesAndBankScroll

		if typeof(bank) == "table" and #bank > 0 then
			for bankIndex, entry in ipairs(bank) do
				local slotName = tostring(entry.slot or entry.geneSlot or "Degats")
				local valText = if entry.label
					then tostring(entry.label)
					else UIHelpers.formatGeneValue(ctx.GeneticsSystem, slotName, entry.value)
				local organMap = if typeof(ctx.GeneticsSystem) == "table"
						and typeof(ctx.GeneticsSystem.GetOrganMapping) == "function"
					then ctx.GeneticsSystem.GetOrganMapping(slotName)
					else nil
				local bankOrganKey = if organMap then tostring(organMap.organKey) else "Core"

				local bankBtn = Instance.new("TextButton")
				bankBtn.Name = "BankEntry_" .. tostring(bankIndex)
				bankBtn.LayoutOrder = orderCursor
				orderCursor += 1
				bankBtn.Size = UDim2.new(1, -6, 0, 44)
				bankBtn.BackgroundColor3 = GW2.SlateCard
				bankBtn.Text = ""
				bankBtn.AutoButtonColor = false
				bankBtn.ZIndex = 24
				bankBtn.Parent = GenesAndBankScroll
				applySlotActive(bankBtn, false)
				local bankContent = createPaddedContent(bankBtn, 4, 10, 4, 8)

				Skin.CreateIcon("Organs", bankOrganKey, {
					name = "BankOrganIcon",
					size = UDim2.fromOffset(28, 28),
					position = UDim2.fromScale(0, 0.5),
					anchorPoint = Vector2.new(0, 0.5),
					zIndex = 25,
					parent = bankContent,
				})

				local bankText = Instance.new("TextLabel")
				bankText.BackgroundTransparency = 1
				bankText.Position = UDim2.fromOffset(36, 0)
				bankText.Size = UDim2.new(1, -118, 1, 0)
				bankText.Font = Enum.Font.GothamBold
				bankText.TextSize = 11
				bankText.TextXAlignment = Enum.TextXAlignment.Left
				bankText.TextTruncate = Enum.TextTruncate.AtEnd
				bankText.TextColor3 = GW2.TextPrimary
				bankText.Text = string.format("[%s] %s", slotName, valText)
				bankText.ZIndex = 25
				bankText.Parent = bankContent

				local injectTag = Instance.new("TextLabel")
				injectTag.BackgroundTransparency = 1
				injectTag.AnchorPoint = Vector2.new(1, 0.5)
				injectTag.Position = UDim2.fromScale(1, 0.5)
				injectTag.Size = UDim2.fromOffset(76, 24)
				injectTag.Font = Enum.Font.GothamBlack
				injectTag.TextSize = 11
				injectTag.TextXAlignment = Enum.TextXAlignment.Right
				injectTag.TextColor3 = GW2.GreenText
				injectTag.Text = "💉 Injecter"
				injectTag.ZIndex = 25
				injectTag.Parent = bankContent

				bankBtn.MouseButton1Click:Connect(function()
					if not selectedMachineSeedKey then
						AudioManager.PlayLab("Error")
						ctx.ShowToast("⚠️ Sélectionne une plante cible d'abord !", COLORS.AccentOrange)
						return
					end
					AudioManager.PlayUI("Click")
					local mutateRemote = if ctx.Remotes then ctx.Remotes.MutateGene else nil
					if mutateRemote then
						mutateRemote:FireServer(selectedMachineSeedKey, slotName, "Inject", bankIndex)
					end
				end)
			end
		end
	end

	-- Joue une séquence animée 3D côté client dans le ViewportFrame (`Graft` ou `Hybrid`)
	local function playLabAnimation(payload: { [string]: any })
		if typeof(payload) ~= "table" or not MachinePanel.Visible then
			return
		end
		local action = tostring(payload.action or "")
		if action ~= "Graft" and action ~= "Hybrid" then
			return
		end

		activeRightTab = "Graft"
		previewCandidateSpecies = nil
		previewFromInventory = false
		closeDonorPopover()
		updateTabButtons()

		if type(payload.seedUid) == "string" and payload.seedUid ~= "" then
			selectedMachineSeedKey = payload.seedUid
		end

		local state = ctx.GetState()
		local pId = if type(payload.primaryId) == "string" and payload.primaryId ~= ""
			then payload.primaryId
			elseif selectedMachineSeedKey then (resolveSeedMeta(state, selectedMachineSeedKey))
			else "PistoSigma"
		local cat = if type(payload.category) == "string" and payload.category ~= ""
			then payload.category
			else "BrainrotCore"
		local themeKey = resolveThemeKey(cat)

		local changedSlot = if type(payload.organSlot) == "string" and payload.organSlot ~= ""
			then payload.organSlot
			else selectedOrganSlot

		local profile = JuiceConfig.GetEffectiveProfile(nil, "Eleve")
		local intensity = tonumber(profile.labSquashAndBurst) or 1.0
		if intensity >= 0.6 then
			-- Pré-pulse synchronisé à l'entrée de la séquence 3D du Labo
			playScaleBounce(ViewportCardPulseScale, 0.955, 0.22)
		end

		local function onAnimDone()
			if not MachinePanel.Visible then
				return
			end
			refreshMachinePanel()
			syncExplodeButton()
			flashGraftSuccess(action == "Hybrid")
			local mult = math.clamp(intensity, 0.45, 1.55)
			playScaleBounce(GraftBtnScale, 1 + 0.07 * mult, 0.22)
			local slotRef = radialSlotRefs[changedSlot]
			if slotRef then
				playScaleBounce(slotRef.slotScale, 1 + 0.12 * mult, 0.24)
			end
		end

		if action == "Graft" then
			local beforeOrgans = if typeof(payload.beforeOrgans) == "table"
				then payload.beforeOrgans
				else getNormalizedOrgans(pId, nil)
			local afterOrgans = if typeof(payload.afterOrgans) == "table"
				then payload.afterOrgans
				else getNormalizedOrgans(pId, nil)
			if typeof(viewportPreview.PlayGraftSequence) == "function" then
				viewportPreview.PlayGraftSequence(pId, beforeOrgans, afterOrgans, changedSlot, themeKey, onAnimDone)
			else
				onAnimDone()
			end
		elseif action == "Hybrid" then
			local finalOrgans = if typeof(payload.afterOrgans) == "table"
				then payload.afterOrgans
				else getNormalizedOrgans(pId, nil)
			if typeof(viewportPreview.PlayHybridBirthSequence) == "function" then
				viewportPreview.PlayHybridBirthSequence(pId, finalOrgans, themeKey, onAnimDone)
			else
				onAnimDone()
			end
		end
	end

	-- Applique l'habillage initial des 3 onglets dès l'initialisation
	updateTabButtons()
	syncExplodeButton()

	-- Exports publics conservés + PlayLabAnimation (Étape 33A)
	return {
		Panel = MachinePanel,
		Refresh = refreshMachinePanel,
		UpdateCash = function(cash: number, organParts: number?)
			if not MachinePanel.Visible then
				dirtyTabs.Graft = true
				dirtyTabs.Genes = true
				dirtyTabs.Fusion = true
				return
			end
			local st = ctx.GetState() or {}
			local cashVal = math.floor(tonumber(cash) or tonumber(st.cash) or 0)
			local partsVal =
				math.max(0, math.floor(tonumber(if organParts ~= nil then organParts else st.organParts) or 0))
			CashValueLabel.Text = UIHelpers.formatCash(cashVal)
			PartsValueLabel.Text = tostring(partsVal)

			if activeRightTab ~= "Graft" then
				dirtyTabs.Graft = true
			end
			if activeRightTab ~= "Genes" then
				dirtyTabs.Genes = true
			end
			if activeRightTab ~= "Fusion" then
				dirtyTabs.Fusion = true
			end

			if activeRightTab == "Graft" then
				updateGraftConfirmButtonOnly(st)
			elseif activeRightTab == "Genes" then
				updatePreviewCard(st, selectedMachineSeedKey)
				for _, ref in pairs(geneRowRefs) do
					if ref.upgradeCost then
						local nextVar = if cashVal >= ref.upgradeCost then "Green" else "Red"
						applyButtonVariant(ref.mutateBtn, nextVar, { sliceScale = 0.28 })
					end
				end
			else
				local hybridCost = UIHelpers.getHybridCost(ctx.GameConfig)
				HybridizeButton.Text = string.format("FUSIONNER  (%d $)", hybridCost)
				applyButtonVariant(HybridizeButton, if cashVal >= hybridCost then "Green" else "Red")
			end
		end,
		SelectSeed = function(seedKey: string)
			if type(seedKey) == "string" and seedKey ~= "" then
				selectedMachineSeedKey = seedKey
				previewCandidateSpecies = nil
				previewFromInventory = false
				recycleConfirmSeedKey = nil
				recycleConfirmDeadline = 0
				renameBarOpen = false
				closeDonorPopover()
				dirtyTabs.Graft = true
				dirtyTabs.Genes = true
				dirtyTabs.Fusion = true
				if MachinePanel.Visible then
					refreshMachinePanel()
				end
			end
		end,
		-- Ouvre directement l'onglet Greffer pré-ciblé sur l'espèce/organe conseillé par GameOverUI
		OpenWithCounter = function(counterSpec: CounterSpec?)
			activeRightTab = "Graft"
			closeDonorPopover()
			renameBarOpen = false
			recycleConfirmSeedKey = nil
			recycleConfirmDeadline = 0

			local state = ctx.GetState()
			local ownedKeys = UIHelpers.getAllOwnedSeedKeys(state, ctx.GameConfig)
			if not selectedMachineSeedKey or not table.find(ownedKeys, selectedMachineSeedKey) then
				selectedMachineSeedKey = ownedKeys[1]
			end

			if typeof(counterSpec) == "table" then
				activeCounterSpec = counterSpec
				local targetSlot = tostring(counterSpec.organSlot or "Core")
				if DEFAULT_ORGAN_INFO[targetSlot] ~= nil then
					selectedOrganSlot = targetSlot
					local info = getOrganUiInfo(targetSlot)
					selectedGeneSlot = tostring(info.geneSlot or "Degats")
				end

				local sp = tostring(counterSpec.speciesId or "")
				if sp ~= "" then
					if UIHelpers.isPlantUnlocked(state, sp) then
						previewCandidateSpecies = sp
						previewFromInventory = false
					else
						local inv = if typeof(state) == "table" and typeof(state.organInventory) == "table"
							then state.organInventory
							else nil
						local hasStock = inv ~= nil
							and (
								(tonumber(inv[selectedOrganSlot .. ":" .. sp]) or 0) > 0
								or (tonumber(inv[sp]) or 0) > 0
							)
						if hasStock then
							previewCandidateSpecies = sp
							previewFromInventory = true
						else
							previewCandidateSpecies = nil
							previewFromInventory = false
						end
					end
				end
				if type(counterSpec.reasonText) == "string" and counterSpec.reasonText ~= "" then
					ctx.ShowToast("🛡️ Contre conseillé : " .. counterSpec.reasonText, COLORS.AccentGold, 3.2)
				end
			else
				activeCounterSpec = nil
			end

			MachinePanel.Visible = true
			refreshMachinePanel()
		end,
		PlayLabAnimation = playLabAnimation,
	}
end

return MachineUI
