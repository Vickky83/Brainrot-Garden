--!strict
--[[
	================================================================================
	HudLayoutController.luau — Contrôleur HUD « PvZ Garden Warfare Moderne 2026 »
	================================================================================
	Rôle dans Brainrot Garden :
	  - Construit et pilote l'intégralité du HUD permanent dans `BrainrotGardenHUD`
	    selon la direction artistique GW2 Moderne 2026 (acier-menthe riveté,
	    ardoise mat profond, accents Or `#FFD859` et Vert `#49C652`, zéro fond blanc,
	    zéro bonbon glossy, zéro arc-en-ciel) :
	    1. TopBar UNIFIÉE acier-menthe (`Panel_GW2_Steel` + touches feuilles aux coins) :
	       * CashBadge (`Panel_GW2_Inset` + icône `Hud/BrainCash` 24×24 + valeur or)
	       * HpBadge (jauge verte proportionnelle `VIE JARDIN 5/5` + icône `Hud/Heart`)
	       * StartWaveButton (`Btn_GW2_Green` / `Muted` / `Danger` `"LANCER VAGUE"`)
	       * OrganPartsBadge (`Panel_GW2_Inset` + icône `Hud/OrganParts` 24×24)
	       * Onglet `WaveBadge` emboîté sous le centre (`Header_GW2_Slate` `"VAGUE 0 • #1"`)
	    2. Colonne Gauche (`LeftNavColumn`) : 3 tuiles ardoise unifiées `Slot_GW2_Slate`
	       (`Labo`, `Shop`, `Bonus` — `Bonus` bascule en `Slot_GW2_Gold` lorsqu'une
	       récompense est prête + pastille `RetentionBadge` contenue dans le coin).
	    3. Colonne Droite (`MenuButton` + `MenuDrawer` style *Garden Ops*) :
	       * Bouton `50×50` ardoise (`Slot_GW2_Slate` + icône `Hud/Menu` + `QuestsBadge`)
	       * Tiroir `Panel_GW2_Steel` avec liste unifiée `Btn_GW2_Slate` (icônes PNG
	         GW2 22×22 à gauche + texte blanc net, zéro emoji). Les entrées avec notif
	         (`Quêtes` prête) ou actives (`Auto-Vague` ON) passent en `Btn_GW2_Gold`
	         avec encre `GW2.TextOnGold`.
	    4. Hotbar bas-centre GW2 (`HotbarDock` en `Panel_GW2_Steel` + feuilles aux coins) :
	       * Cartes `74×84` (`Slot_GW2_Slate` par défaut ; `Slot_GW2_Gold` + surélévation
	         de `-8 px` quand sélectionnée), bandeau prix propre sans contour géant,
	         `RarityDiamond` discret en haut-droit sans collision.
	       * `SeedInfoCard` en pancarte bois `WoodPlank_GW2` (`GW2.WoodText`) + bannière
	         Thème Lot 4 à droite, et `HotbarFilterBar` compacte au-dessus si `> 4` items.
	    5. Hook Tutoriel Étape 30 (`SetTutorialHudStage`), `UIScale` responsive mobile,
	       préchargement des assets PNG et nettoyage intégral via `Trove`.
	================================================================================
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local JuiceConfig = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local AudioManager: any = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type HotbarFilter = "All" | "Seeds" | "Hybrids" | "Tools"

export type HotbarEntry = {
	seedKey: string,
	label: string,
	costText: string,
	isShovel: boolean,
	isCustom: boolean,
	isTool: boolean,
	isFavorite: boolean,
	baseSpeciesId: string?,
	toolIconKey: string?,
	elementId: string,
	rarity: string,
	themeKey: string?,
	accentColor: Color3,
	subColor: Color3?,
}

export type HudCallbacks = {
	OnToggleMachine: () -> (),
	OnToggleShop: () -> (),
	OnToggleRetention: () -> (),
	OnToggleQuests: () -> (),
	OnToggleCodex: () -> (),
	OnToggleLeaderboard: () -> (),
	OnToggleSettings: (() -> ())?,
	OnToggleMoveMode: (() -> ())?,
	OnToggleJuiceAim: (() -> ())?,
	OnTeleportStealArena: () -> (),
	OnTeleportWeeds: () -> (),
	OnTeleportGarden: () -> (),
	OnStartOrRestartWave: () -> (),
	OnToggleAutoWave: () -> (),
	OnSelectionChanged: (seedKey: string?) -> (),
}

export type HudInitContext = {
	ScreenGui: ScreenGui,
	GameConfig: any,
	GeneticsSystem: any,
	UIHelpers: any,
	UISkinHelper: any,
	UIThemeAssets: any,
	GetState: () -> any,
	IsAnyModalOpen: () -> boolean,
	IsTutorialActive: (() -> boolean)?,
	Callbacks: HudCallbacks,
}

export type HudController = {
	TopBar: Frame,
	HpBadge: Frame,
	QuestsBadge: Frame,
	RetentionBadge: Frame,
	LaboBadge: Frame,
	MiniCompass: Frame,
	MovePlantButton: TextButton,
	JuiceBoostBtn: TextButton,
	StartWaveButton: TextButton,
	MachineButton: TextButton,
	AutoWaveButton: TextButton,
	MenuButton: TextButton,
	MenuDrawer: Frame,
	SeedInfoCard: Frame,
	RefreshTopBar: (state: any) -> (),
	PulseBadge: (kind: "Cash" | "Organ", customScale: number?) -> (),
	RebuildHotbarIfNeeded: (state: any, forceRebuild: boolean?) -> (),
	RefreshSeedInfoCard: (state: any) -> (),
	SelectHotbarSlot: (slotIndex: number) -> (),
	GetSelectedSeedKey: () -> string?,
	GetHotbarButtonBySeedKey: (seedKey: string) -> GuiObject?,
	GetFirstHybridSeedKey: () -> string?,
	SetTutorialHudStage: (stage: number) -> (),
	SetSettingsAttention: (show: boolean) -> (),
	SetMiniCompassSuppressed: (reason: string, flag: boolean) -> (),
	IsMiniCompassVisible: () -> boolean,
	SetMoveModeState: (active: boolean, hasSource: boolean) -> (),
	SetJuiceAimState: (active: boolean) -> (),
	CloseMenuDrawer: () -> (),
	IsMenuDrawerOpen: () -> boolean,
	OnMenuDrawerToggled: (listener: (isOpen: boolean) -> ()) -> () -> (),
	Destroy: () -> (),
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

type SlotVisualRef = {
	seedKey: string,
	holder: Frame,
	button: TextButton,
	priceBand: Frame,
	costLabel: TextLabel,
	cooldownOverlay: Frame,
	cooldownTint: Frame,
	cooldownBar: Frame,
}

local HudLayoutController = {}

-- Correspondance exacte clé interne outil -> clé d'icône PNG dans UIThemeAssets.Tools
local TOOL_ICON_KEYS: { [string]: string } = {
	WateringCan = "Arrosoir",
	Fertilizer = "Engrais",
	Inspect = "Inspecter",
	Shovel = "Pelle",
}

-- Dimensions constantes de la Hotbar GW2 (cartes 74×84 + surélévation -8 px sur sélection + outils épinglés)
local SLOT_WIDTH = 74
local SLOT_HEIGHT = 84
local TOOL_SLOT_WIDTH = 62
local TOOL_SLOT_GAP = 6
local SELECTED_LIFT = 8
local SLOT_GAP = 8
local HOTBAR_SIDE_PAD = 8
local HOTBAR_DOCK_PAD = 8
local HOTBAR_DOCK_HEIGHT = 100
local HOTBAR_WRAPPER_HEIGHT = 108
local MAX_UNSCROLLED_SEED_SLOTS = 7

-- Résout dynamiquement la rareté d'une plante depuis `GameConfig.PLANTS` (sans table statique limitée aux 6 plantes)
local function resolvePlantRarityDynamic(baseDef: { [string]: any }?): string
	if typeof(baseDef) == "table" then
		if type(baseDef.rarity) == "string" and baseDef.rarity ~= "" then
			return baseDef.rarity
		end
		if tonumber(baseDef.requiresRebirth) and (tonumber(baseDef.requiresRebirth) :: number) > 0 then
			return "Brainrot"
		end
		local unlockCost = tonumber(baseDef.unlockCost or baseDef.shopPrice or baseDef.price) or 0
		if unlockCost >= 3000 then
			return "Legendaire"
		elseif unlockCost >= 1500 then
			return "Legendaire"
		elseif unlockCost >= 450 then
			return "Epique"
		elseif unlockCost >= 150 then
			return "Rare"
		end
	end
	return "Commun"
end

-- Palette de secours GW2 Moderne 2026 si `UIThemeAssets.GW2_COLORS` était absent
local FALLBACK_GW2_COLORS: GW2Palette = {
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

-- Ajoute un contour discret de glyphes (`Contextual`) pour garder un contraste net sur ardoise/vert
local function addTextOutline(label: TextLabel, thickness: number?, color: Color3?, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Name = "GW2TextOutline"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Color = color or FALLBACK_GW2_COLORS.InkOutline
	stroke.Thickness = thickness or 1.5
	stroke.Transparency = transparency or 0.16
	stroke.Parent = label
	return stroke
end

-- Retire l'emoji pois cassé (U+1FAD8) qui peut venir de GameConfig/UIHelpers
local function sanitizeBrokenEmoji(text: string): string
	local cleaned = string.gsub(text, "\u{1FAD8}%s*", "")
	return cleaned
end

-- Formate les mutations actives de la vague pour l'onglet compact `WaveBadge`
local function formatActiveMutations(state: any): string
	local mut = state.activeMutations or state.activeMutation
	if mut == nil or mut == "" or mut == false then
		return ""
	end
	if typeof(mut) == "table" then
		local parts: { string } = {}
		for _, v in ipairs(mut) do
			table.insert(parts, tostring(v))
		end
		if #parts == 0 then
			for k, v in pairs(mut) do
				if v then
					table.insert(parts, if typeof(v) == "string" then v else tostring(k))
				end
			end
		end
		if #parts > 0 then
			return " • " .. table.concat(parts, ",")
		end
		return ""
	end
	return " • " .. tostring(mut)
end

-- Détermine l'espèce de base pour le portrait 3D PNG d'une graine (pure ou hybride custom)
local function resolveBaseSpeciesId(state: any, UIThemeAssets: any, seedKey: string): string
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	local candidate = seedKey
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local custom = customSeeds[seedKey]
		candidate = tostring(custom.primaryId or custom.basePlantId or custom.plantId or "PistoSigma")
	end
	if UIThemeAssets.GetIconSpec("Portraits", candidate) ~= nil then
		return candidate
	end
	return "PistoSigma"
end

-- Détermine la clé de bannière Thème Lot 4 pour une plante ou graine custom (lecture dynamique GameConfig.PLANTS)
local function resolveSeedThemeKey(state: any, GameConfig: any, UIThemeAssets: any, seedKey: string): string?
	if TOOL_ICON_KEYS[seedKey] ~= nil then
		return nil
	end
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local cat = customSeeds[seedKey].category
		if type(cat) == "string" and cat ~= "" and UIThemeAssets.GetThemeSpec(cat) ~= nil then
			return cat
		end
	end
	local plantsMap = if typeof(GameConfig) == "table" then GameConfig.PLANTS else nil
	local baseDef = if typeof(plantsMap) == "table" then plantsMap[seedKey] else nil
	if
		typeof(baseDef) == "table"
		and type(baseDef.category) == "string"
		and UIThemeAssets.GetThemeSpec(baseDef.category) ~= nil
	then
		return baseDef.category
	end
	if UIThemeAssets.GetThemeSpec("BrainrotCore") ~= nil then
		return "BrainrotCore"
	end
	return nil
end

function HudLayoutController.Init(ctx: HudInitContext): HudController
	local ScreenGui = ctx.ScreenGui
	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper = ctx.UISkinHelper
	local UIThemeAssets = ctx.UIThemeAssets
	local GW2: GW2Palette = if UIThemeAssets and UIThemeAssets.GW2_COLORS
		then UIThemeAssets.GW2_COLORS :: GW2Palette
		else FALLBACK_GW2_COLORS
	local callbacks = ctx.Callbacks

	-- Trove racine du HUD + sous-Trove recyclé à chaque reconstruction des cartes Hotbar
	local rootTrove = Trove.new()
	local hotbarSlotsTrove = rootTrove:Extend()

	local selectedSeedKey: string? = nil
	local activeFilter: HotbarFilter = "All"
	local hotbarEntries: { HotbarEntry } = {}
	local hotbarSlotRefs: { [number]: SlotVisualRef } = {}
	local hotbarSignature = ""
	local totalOwnedItemsCount = 0

	local isMenuDrawerOpen = false
	local menuToggleListeners: { (isOpen: boolean) -> () } = {}
	local currentTutorialStage = 4
	local currentHudScale = 1

	-- Mémorisation des variantes actives pour éviter les ré-applications redondantes
	local lastStartWaveVariant: string = ""
	local lastAutoWaveVariant: string = ""
	local lastRetentionGoldState: boolean = false
	local lastLaboGoldState: boolean = false
	local lastQuestsGoldState: boolean = false

	-- État du mode Déplacement gratuit inter-vagues, Coup de Jus 4s & Mini-Boussole & Cooldowns Hotbar
	local isMoveModeActive = false
	local isMoveModeHasSource = false
	local lastFreeMovesRemaining = 0
	local isJuiceAimActive = false
	local lastJuiceGauge = 0
	local lastJuiceWaveActive = false
	local lastJuiceBtnVariant = ""
	local miniCompassSuppressReasons: { [string]: boolean } = {}
	local activeCooldowns: { [string]: { expiry: number, duration: number } } = {}

	-- Suivi des boutons texte natifs (ex. filtres Hotbar) pour harmoniser le miroir `__UISkinText`
	local trackedSkinnedTextButtons: { [TextButton]: boolean } = {}

	local function syncSkinnedTextButtonStyle(btn: TextButton, useGoldInk: boolean)
		trackedSkinnedTextButtons[btn] = useGoldInk
		btn.TextColor3 = if useGoldInk then GW2.TextOnGold else GW2.TextPrimary
		local mirror = btn:FindFirstChild("__UISkinText")
		if mirror and mirror:IsA("TextLabel") then
			mirror.TextColor3 = btn.TextColor3
			local stroke = mirror:FindFirstChildOfClass("UIStroke")
			if stroke then
				if useGoldInk then
					stroke.Enabled = false
				else
					stroke.Enabled = true
					stroke.Color = GW2.InkOutline
					stroke.Thickness = 1.4
					stroke.Transparency = 0.2
				end
			end
		end
	end

	-- Resynchronise les styles texte dès que le skin global est basculé ON/OFF
	if UIThemeAssets and UIThemeAssets.OnSkinToggleChanged then
		local unsubMirrorSync = UIThemeAssets.OnSkinToggleChanged(function()
			for btn, isGoldInk in pairs(trackedSkinnedTextButtons) do
				if btn.Parent ~= nil then
					syncSkinnedTextButtonStyle(btn, isGoldInk)
				else
					trackedSkinnedTextButtons[btn] = nil
				end
			end
		end)
		rootTrove:Add(unsubMirrorSync)
	end

	-- ========================================================================
	-- 1. TOP BAR UNIFIÉE GW2 (Acier-menthe riveté + feuilles aux coins)
	-- ========================================================================
	local TopBar = Instance.new("Frame")
	TopBar.Name = "TopBar"
	TopBar.AnchorPoint = Vector2.new(0.5, 0)
	TopBar.Position = UDim2.new(0.5, 0, 0, 10)
	TopBar.AutomaticSize = Enum.AutomaticSize.X
	TopBar.Size = UDim2.fromOffset(0, 56)
	TopBar.BackgroundTransparency = 1
	TopBar.BorderSizePixel = 0
	TopBar.ClipsDescendants = false
	TopBar.ZIndex = 10
	TopBar.Parent = ScreenGui
	rootTrove:Add(TopBar)
	UISkinHelper.ApplyPanelSkin(TopBar, { sliceScale = 0.40 })

	-- Touches organiques PvZ discrètes aux coins gauche/droite de la TopBar
	UISkinHelper.AttachCornerLeaves(TopBar, {
		name = "TopBarLeafLeft",
		position = UDim2.new(0, -6, 0.5, 4),
		size = UDim2.fromOffset(30, 30),
		rotation = -30,
		zIndex = 9,
	})
	UISkinHelper.AttachCornerLeaves(TopBar, {
		name = "TopBarLeafRight",
		position = UDim2.new(1, 6, 0.5, 4),
		size = UDim2.fromOffset(30, 30),
		rotation = 30,
		zIndex = 9,
	})

	-- Conteneur interne dédié au padding + layout (jamais directement sur le Frame habillé)
	local TopBarContent = Instance.new("Frame")
	TopBarContent.Name = "Content"
	TopBarContent.BackgroundTransparency = 1
	TopBarContent.AutomaticSize = Enum.AutomaticSize.X
	TopBarContent.Size = UDim2.fromScale(0, 1)
	TopBarContent.ZIndex = 12
	TopBarContent.Parent = TopBar
	UIHelpers.addPadding(TopBarContent, 8, 12, 8, 12)

	local topBarLayout = Instance.new("UIListLayout")
	topBarLayout.FillDirection = Enum.FillDirection.Horizontal
	topBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topBarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topBarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topBarLayout.Padding = UDim.new(0, 8)
	topBarLayout.Parent = TopBarContent

	-- Fabrique une plaque sombre encastrée (`Panel_GW2_Inset`) avec icône 24×24 et valeur non tronquée
	local function createTopInsetStat(
		name: string,
		order: number,
		hudIconKey: string,
		textColor: Color3,
		minWidth: number
	): (Frame, TextLabel)
		local inset = Instance.new("Frame")
		inset.Name = name
		inset.LayoutOrder = order
		inset.AutomaticSize = Enum.AutomaticSize.X
		inset.Size = UDim2.fromOffset(0, 40)
		inset.BackgroundTransparency = 1
		inset.BorderSizePixel = 0
		inset.ZIndex = 13
		inset.Parent = TopBarContent
		UISkinHelper.ApplyInsetSkin(inset, { sliceScale = 0.34 })

		local sizeConstraint = Instance.new("UISizeConstraint")
		sizeConstraint.MinSize = Vector2.new(minWidth, 40)
		sizeConstraint.Parent = inset

		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.AutomaticSize = Enum.AutomaticSize.X
		content.Size = UDim2.fromScale(0, 1)
		content.ZIndex = 14
		content.Parent = inset
		UIHelpers.addPadding(content, 0, 12, 0, 10)

		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Padding = UDim.new(0, 7)
		rowLayout.Parent = content

		UISkinHelper.CreateIcon("Hud", hudIconKey, {
			name = "BadgeIcon",
			size = UDim2.fromOffset(24, 24),
			layoutOrder = 1,
			zIndex = 15,
			parent = content,
		})

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.LayoutOrder = 2
		lbl.BackgroundTransparency = 1
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Size = UDim2.fromScale(0, 1)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 16
		lbl.TextColor3 = textColor
		lbl.TextTruncate = Enum.TextTruncate.None
		lbl.Text = ""
		lbl.ZIndex = 15
		lbl.Parent = content
		addTextOutline(lbl, 1.4, GW2.InkOutline, 0.16)

		return inset, lbl
	end

	-- Bloc 1 (gauche) : BrainCash (plaque sombre + icône 24×24 + valeur or)
	local CashBadge, CashLabel = createTopInsetStat("CashBadge", 1, "BrainCash", GW2.GoldText, 96)
	CashLabel.Text = "75 $"

	local cashPulseScale = Instance.new("UIScale")
	cashPulseScale.Name = "GainPulseScale"
	cashPulseScale.Scale = 1
	cashPulseScale.Parent = CashBadge

	-- Bloc 2 (centre-gauche) : Jauge verte `VIE JARDIN 5/5` (exposé sur `HpBadge` pour VisualFXController)
	local HpBadge = Instance.new("Frame")
	HpBadge.Name = "HpBadge"
	HpBadge.LayoutOrder = 2
	HpBadge.Size = UDim2.fromOffset(188, 40)
	HpBadge.BackgroundTransparency = 1
	HpBadge.BorderSizePixel = 0
	HpBadge.ClipsDescendants = false
	HpBadge.ZIndex = 13
	HpBadge.Parent = TopBarContent
	UISkinHelper.ApplyInsetSkin(HpBadge, { sliceScale = 0.34 })

	local HpTrack = Instance.new("Frame")
	HpTrack.Name = "HpTrack"
	HpTrack.Position = UDim2.fromOffset(5, 5)
	HpTrack.Size = UDim2.new(1, -10, 1, -10)
	HpTrack.BackgroundColor3 = GW2.SlateDeep
	HpTrack.BackgroundTransparency = 0.12
	HpTrack.BorderSizePixel = 0
	HpTrack.ClipsDescendants = true
	HpTrack.ZIndex = 14
	HpTrack.Parent = HpBadge
	UIHelpers.addCorner(HpTrack, 6)

	local HpFill = Instance.new("Frame")
	HpFill.Name = "HpFill"
	HpFill.Position = UDim2.fromScale(0, 0)
	HpFill.Size = UDim2.fromScale(1, 1)
	HpFill.BackgroundColor3 = GW2.GreenBg
	HpFill.BorderSizePixel = 0
	HpFill.ZIndex = 15
	HpFill.Parent = HpTrack
	UIHelpers.addCorner(HpFill, 6)

	local hpFillGrad = Instance.new("UIGradient")
	hpFillGrad.Rotation = 90
	hpFillGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 224, 198)),
	})
	hpFillGrad.Parent = HpFill

	local HpOverlay = Instance.new("Frame")
	HpOverlay.Name = "Content"
	HpOverlay.BackgroundTransparency = 1
	HpOverlay.Size = UDim2.fromScale(1, 1)
	HpOverlay.ZIndex = 16
	HpOverlay.Parent = HpBadge

	UISkinHelper.CreateIcon("Hud", "Heart", {
		name = "HeartIcon",
		size = UDim2.fromOffset(20, 20),
		position = UDim2.new(0, 10, 0.5, 0),
		anchorPoint = Vector2.new(0, 0.5),
		zIndex = 17,
		parent = HpOverlay,
	})

	local HpLabel = Instance.new("TextLabel")
	HpLabel.Name = "Label"
	HpLabel.BackgroundTransparency = 1
	HpLabel.Position = UDim2.fromOffset(30, 0)
	HpLabel.Size = UDim2.new(1, -36, 1, 0)
	HpLabel.Font = Enum.Font.GothamBlack
	HpLabel.TextSize = 13
	HpLabel.TextXAlignment = Enum.TextXAlignment.Center
	HpLabel.TextTruncate = Enum.TextTruncate.None
	HpLabel.TextColor3 = GW2.TextPrimary
	HpLabel.Text = "VIE JARDIN 5/5"
	HpLabel.ZIndex = 17
	HpLabel.Parent = HpOverlay
	addTextOutline(HpLabel, 1.5, GW2.InkOutline, 0.14)

	-- Bloc 3 (centre-droit) : Gros bouton vert riveté `LANCER VAGUE`
	local StartWaveButton = Instance.new("TextButton")
	StartWaveButton.Name = "StartWaveButton"
	StartWaveButton.LayoutOrder = 3
	StartWaveButton.Size = UDim2.fromOffset(158, 40)
	StartWaveButton.AutoButtonColor = false
	StartWaveButton.Text = ""
	StartWaveButton.Selectable = true
	StartWaveButton.ZIndex = 13
	StartWaveButton.Parent = TopBarContent

	local startWaveContent = Instance.new("Frame")
	startWaveContent.Name = "Content"
	startWaveContent.BackgroundTransparency = 1
	startWaveContent.Size = UDim2.fromScale(1, 1)
	startWaveContent.ZIndex = 14
	startWaveContent.Parent = StartWaveButton
	UIHelpers.addPadding(startWaveContent, 0, 8, 0, 8)

	local startWaveLayout = Instance.new("UIListLayout")
	startWaveLayout.FillDirection = Enum.FillDirection.Horizontal
	startWaveLayout.SortOrder = Enum.SortOrder.LayoutOrder
	startWaveLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	startWaveLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	startWaveLayout.Padding = UDim.new(0, 5)
	startWaveLayout.Parent = startWaveContent

	local startWaveIcon = UISkinHelper.CreateIcon("Hud", "Vague", {
		name = "WaveIcon",
		size = UDim2.fromOffset(18, 18),
		layoutOrder = 1,
		zIndex = 15,
		parent = startWaveContent,
	})

	local StartWaveLabel = Instance.new("TextLabel")
	StartWaveLabel.Name = "Label"
	StartWaveLabel.LayoutOrder = 2
	StartWaveLabel.BackgroundTransparency = 1
	StartWaveLabel.AutomaticSize = Enum.AutomaticSize.X
	StartWaveLabel.Size = UDim2.fromScale(0, 1)
	StartWaveLabel.Font = Enum.Font.GothamBlack
	StartWaveLabel.TextSize = 13
	StartWaveLabel.TextTruncate = Enum.TextTruncate.None
	StartWaveLabel.TextColor3 = GW2.TextPrimary
	StartWaveLabel.Text = "LANCER VAGUE"
	StartWaveLabel.ZIndex = 15
	StartWaveLabel.Parent = startWaveContent
	local StartWaveOutline = addTextOutline(StartWaveLabel, 1.5, GW2.InkOutline, 0.14)

	UISkinHelper.ApplyButtonSkin(StartWaveButton, "Green", { sliceScale = 0.36 })
	lastStartWaveVariant = "Green"

	rootTrove:Connect(StartWaveButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		callbacks.OnStartOrRestartWave()
	end)

	-- Bloc 4 (droite) : OrganParts (plaque sombre + icône engrenage 24×24 + valeur blanche)
	local OrganPartsBadge, OrganPartsLabel = createTopInsetStat("OrganPartsBadge", 4, "OrganParts", GW2.TextPrimary, 74)
	OrganPartsLabel.Text = "2"

	local organPulseScale = Instance.new("UIScale")
	organPulseScale.Name = "GainPulseScale"
	organPulseScale.Scale = 1
	organPulseScale.Parent = OrganPartsBadge

	-- Onglet sombre riveté `WaveBadge` emboîté juste sous le centre de la TopBar
	local WaveBadge = Instance.new("Frame")
	WaveBadge.Name = "WaveBadge"
	WaveBadge.AnchorPoint = Vector2.new(0.5, 0)
	WaveBadge.Position = UDim2.new(0.5, 0, 0, 62)
	WaveBadge.AutomaticSize = Enum.AutomaticSize.X
	WaveBadge.Size = UDim2.fromOffset(0, 26)
	WaveBadge.BackgroundTransparency = 1
	WaveBadge.BorderSizePixel = 0
	WaveBadge.ZIndex = 11
	WaveBadge.Parent = ScreenGui
	rootTrove:Add(WaveBadge)
	UISkinHelper.ApplyHeaderSkin(WaveBadge, { sliceScale = 0.34 })

	local waveBadgeConstraint = Instance.new("UISizeConstraint")
	waveBadgeConstraint.MinSize = Vector2.new(118, 26)
	waveBadgeConstraint.MaxSize = Vector2.new(280, 26)
	waveBadgeConstraint.Parent = WaveBadge

	local WaveBadgeContent = Instance.new("Frame")
	WaveBadgeContent.Name = "Content"
	WaveBadgeContent.BackgroundTransparency = 1
	WaveBadgeContent.AutomaticSize = Enum.AutomaticSize.X
	WaveBadgeContent.Size = UDim2.fromScale(0, 1)
	WaveBadgeContent.ZIndex = 12
	WaveBadgeContent.Parent = WaveBadge
	UIHelpers.addPadding(WaveBadgeContent, 0, 14, 0, 14)

	local WaveLabel = Instance.new("TextLabel")
	WaveLabel.Name = "Label"
	WaveLabel.BackgroundTransparency = 1
	WaveLabel.AutomaticSize = Enum.AutomaticSize.X
	WaveLabel.Size = UDim2.fromScale(0, 1)
	WaveLabel.Font = Enum.Font.GothamBlack
	WaveLabel.TextSize = 12
	WaveLabel.TextXAlignment = Enum.TextXAlignment.Center
	WaveLabel.TextTruncate = Enum.TextTruncate.AtEnd
	WaveLabel.TextColor3 = GW2.TextPrimary
	WaveLabel.Text = "VAGUE 0 • #1"
	WaveLabel.ZIndex = 13
	WaveLabel.Parent = WaveBadgeContent
	addTextOutline(WaveLabel, 1.3, GW2.InkOutline, 0.2)

	local waveLabelConstraint = Instance.new("UISizeConstraint")
	waveLabelConstraint.MaxSize = Vector2.new(252, 26)
	waveLabelConstraint.Parent = WaveLabel

	-- Mini-Boussole objectif 1 ligne (`26 px`) sous `WaveBadge`, auto-masquée si Tuto/Modale/Boss/Bannière/Toast
	local MiniCompass = Instance.new("Frame")
	MiniCompass.Name = "MiniCompass"
	MiniCompass.AnchorPoint = Vector2.new(0.5, 0)
	MiniCompass.Position = UDim2.new(0.5, 0, 0, 90)
	MiniCompass.AutomaticSize = Enum.AutomaticSize.X
	MiniCompass.Size = UDim2.fromOffset(0, 26)
	MiniCompass.BackgroundTransparency = 1
	MiniCompass.BorderSizePixel = 0
	MiniCompass.Visible = true
	MiniCompass.ZIndex = 11
	MiniCompass.Parent = ScreenGui
	rootTrove:Add(MiniCompass)
	UISkinHelper.ApplyInsetSkin(MiniCompass, {
		sliceScale = 0.34,
		fallbackColor = GW2.SlateDeep,
		fallbackStroke = GW2.SteelMid,
	})

	local miniCompassConstraint = Instance.new("UISizeConstraint")
	miniCompassConstraint.MinSize = Vector2.new(150, 26)
	miniCompassConstraint.MaxSize = Vector2.new(380, 26)
	miniCompassConstraint.Parent = MiniCompass

	local MiniCompassContent = Instance.new("Frame")
	MiniCompassContent.Name = "Content"
	MiniCompassContent.BackgroundTransparency = 1
	MiniCompassContent.AutomaticSize = Enum.AutomaticSize.X
	MiniCompassContent.Size = UDim2.fromScale(0, 1)
	MiniCompassContent.ZIndex = 12
	MiniCompassContent.Parent = MiniCompass
	UIHelpers.addPadding(MiniCompassContent, 0, 12, 0, 12)

	local MiniCompassLabel = Instance.new("TextLabel")
	MiniCompassLabel.Name = "Label"
	MiniCompassLabel.BackgroundTransparency = 1
	MiniCompassLabel.AutomaticSize = Enum.AutomaticSize.X
	MiniCompassLabel.Size = UDim2.fromScale(0, 1)
	MiniCompassLabel.Font = Enum.Font.GothamBold
	MiniCompassLabel.TextSize = 12
	MiniCompassLabel.TextXAlignment = Enum.TextXAlignment.Center
	MiniCompassLabel.TextTruncate = Enum.TextTruncate.AtEnd
	MiniCompassLabel.TextColor3 = Color3.fromRGB(234, 244, 255)
	MiniCompassLabel.Text = "🌱 Pose une plante"
	MiniCompassLabel.ZIndex = 13
	MiniCompassLabel.Parent = MiniCompassContent
	addTextOutline(MiniCompassLabel, 1.4, GW2.InkOutline, 0.12)

	local miniCompassLblConstraint = Instance.new("UISizeConstraint")
	miniCompassLblConstraint.MaxSize = Vector2.new(356, 26)
	miniCompassLblConstraint.Parent = MiniCompassLabel

	-- ========================================================================
	-- 2. COLONNE GAUCHE : 3 TUILES ARDOISE UNIFIÉES (`Slot_GW2_Slate`)
	-- ========================================================================
	local LeftNavColumn = Instance.new("Frame")
	LeftNavColumn.Name = "LeftNavColumn"
	LeftNavColumn.AnchorPoint = Vector2.new(0, 0.5)
	LeftNavColumn.Position = UDim2.new(0, 12, 0.38, 0)
	LeftNavColumn.AutomaticSize = Enum.AutomaticSize.XY
	LeftNavColumn.Size = UDim2.fromOffset(0, 0)
	LeftNavColumn.BackgroundTransparency = 1
	LeftNavColumn.ClipsDescendants = false
	LeftNavColumn.ZIndex = 10
	LeftNavColumn.Parent = ScreenGui
	rootTrove:Add(LeftNavColumn)

	local leftNavLayout = Instance.new("UIListLayout")
	leftNavLayout.FillDirection = Enum.FillDirection.Vertical
	leftNavLayout.SortOrder = Enum.SortOrder.LayoutOrder
	leftNavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	leftNavLayout.Padding = UDim.new(0, 10)
	leftNavLayout.Parent = LeftNavColumn

	-- 2e colonne compacte mobile (vpY < 450) : héberge Déplacer & Coup de Jus en haut-gauche sans toucher le Thumbstick
	local LeftActionColumn = Instance.new("Frame")
	LeftActionColumn.Name = "LeftActionColumn"
	LeftActionColumn.AnchorPoint = Vector2.new(0, 0)
	LeftActionColumn.Position = UDim2.fromOffset(64, 10)
	LeftActionColumn.AutomaticSize = Enum.AutomaticSize.XY
	LeftActionColumn.Size = UDim2.fromOffset(0, 0)
	LeftActionColumn.BackgroundTransparency = 1
	LeftActionColumn.ClipsDescendants = false
	LeftActionColumn.Visible = false
	LeftActionColumn.ZIndex = 10
	LeftActionColumn.Parent = ScreenGui
	rootTrove:Add(LeftActionColumn)

	local leftActionLayout = Instance.new("UIListLayout")
	leftActionLayout.FillDirection = Enum.FillDirection.Vertical
	leftActionLayout.SortOrder = Enum.SortOrder.LayoutOrder
	leftActionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	leftActionLayout.Padding = UDim.new(0, 6)
	leftActionLayout.Parent = LeftActionColumn

	local function createLeftActionTile(
		name: string,
		order: number,
		iconKey: string,
		labelText: string
	): (TextButton, TextLabel, UIStroke)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.LayoutOrder = order
		btn.Size = UDim2.fromOffset(66, 68)
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.ClipsDescendants = false
		btn.Selectable = true
		btn.ZIndex = 11
		btn.Parent = LeftNavColumn

		UISkinHelper.ApplySlotSkin(btn, false, { sliceScale = 0.38 })

		UISkinHelper.CreateIcon("Hud", iconKey, {
			name = "ActionIcon",
			size = UDim2.fromOffset(36, 36),
			position = UDim2.new(0.5, 0, 0, 7),
			anchorPoint = Vector2.new(0.5, 0),
			zIndex = 12,
			parent = btn,
		})

		local lbl = Instance.new("TextLabel")
		lbl.Name = "ActionLabel"
		lbl.BackgroundTransparency = 1
		lbl.AnchorPoint = Vector2.new(0.5, 1)
		lbl.Position = UDim2.new(0.5, 0, 1, -5)
		lbl.Size = UDim2.new(1, -8, 0, 17)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextSize = 12
		lbl.TextColor3 = GW2.TextPrimary
		lbl.Text = labelText
		lbl.ZIndex = 13
		lbl.Parent = btn
		local lblConstraint = Instance.new("UITextSizeConstraint")
		lblConstraint.MinTextSize = 8
		lblConstraint.MaxTextSize = 12
		lblConstraint.Parent = lbl
		local outline = addTextOutline(lbl, 1.4, GW2.InkOutline, 0.2)

		return btn, lbl, outline
	end

	local MachineButton, MachineLabel, MachineLabelOutline = createLeftActionTile("MachineButton", 1, "Labo", "Labo")

	-- Pastille GW2 `LaboBadge` (`⚙️`) sur `MachineButton` dès `organParts >= 1`
	local LaboBadge = Instance.new("Frame")
	LaboBadge.Name = "LaboBadge"
	LaboBadge.AnchorPoint = Vector2.new(1, 0)
	LaboBadge.Position = UDim2.new(1, -4, 0, 4)
	LaboBadge.Size = UDim2.fromOffset(20, 20)
	LaboBadge.BackgroundColor3 = GW2.GreenBg
	LaboBadge.Visible = false
	LaboBadge.ZIndex = 16
	LaboBadge.Parent = MachineButton
	UIHelpers.addCorner(LaboBadge, 10)
	UIHelpers.addStroke(LaboBadge, GW2.TextPrimary, 1.5)

	local LaboBadgeText = Instance.new("TextLabel")
	LaboBadgeText.Name = "Count"
	LaboBadgeText.BackgroundTransparency = 1
	LaboBadgeText.Size = UDim2.fromScale(1, 1)
	LaboBadgeText.Font = Enum.Font.GothamBlack
	LaboBadgeText.TextSize = 11
	LaboBadgeText.TextColor3 = GW2.TextPrimary
	LaboBadgeText.Text = "⚙️"
	LaboBadgeText.ZIndex = 17
	LaboBadgeText.Parent = LaboBadge

	local ShopButton = createLeftActionTile("ShopButton", 2, "Boutique", "Shop")
	local RetentionButton, RetentionLabel, RetentionLabelOutline =
		createLeftActionTile("RetentionButton", 3, "Bonus", "Bonus")

	-- Pilule compacte inter-vagues `Déplacer (1 gratuit)` dans la colonne gauche (0 chevauchement 800×360)
	local MovePlantButton = Instance.new("TextButton")
	MovePlantButton.Name = "MovePlantButton"
	MovePlantButton.LayoutOrder = 4
	MovePlantButton.Size = UDim2.fromOffset(138, 36)
	MovePlantButton.AutoButtonColor = false
	MovePlantButton.Text = ""
	MovePlantButton.ClipsDescendants = false
	MovePlantButton.Selectable = true
	MovePlantButton.Visible = false
	MovePlantButton.ZIndex = 11
	MovePlantButton.Parent = LeftNavColumn
	UISkinHelper.ApplyButtonSkin(MovePlantButton, "Slate", { sliceScale = 0.34 })

	local MovePlantContent = Instance.new("Frame")
	MovePlantContent.Name = "Content"
	MovePlantContent.BackgroundTransparency = 1
	MovePlantContent.Size = UDim2.fromScale(1, 1)
	MovePlantContent.ZIndex = 12
	MovePlantContent.Parent = MovePlantButton
	UIHelpers.addPadding(MovePlantContent, 2, 6, 2, 6)

	local MovePlantLabel = Instance.new("TextLabel")
	MovePlantLabel.Name = "Label"
	MovePlantLabel.BackgroundTransparency = 1
	MovePlantLabel.Size = UDim2.fromScale(1, 1)
	MovePlantLabel.Font = Enum.Font.GothamBlack
	MovePlantLabel.TextScaled = true
	MovePlantLabel.TextWrapped = true
	MovePlantLabel.TextColor3 = GW2.TextPrimary
	MovePlantLabel.Text = "🔄 Déplacer (1 gratuit)"
	MovePlantLabel.ZIndex = 13
	MovePlantLabel.Parent = MovePlantContent
	local moveTextConstraint = Instance.new("UITextSizeConstraint")
	moveTextConstraint.MinTextSize = 8
	moveTextConstraint.MaxTextSize = 12
	moveTextConstraint.Parent = MovePlantLabel
	local MovePlantOutline = addTextOutline(MovePlantLabel, 1.3, GW2.InkOutline, 0.2)

	-- Pilule GW2 Coup de Jus / Survoltage 4 s (`JuiceBoostBtn`, jauge 0–100 %, actif en vague)
	local JuiceBoostBtn = Instance.new("TextButton")
	JuiceBoostBtn.Name = "JuiceBoostBtn"
	JuiceBoostBtn.LayoutOrder = 5
	JuiceBoostBtn.Size = UDim2.fromOffset(138, 40)
	JuiceBoostBtn.AutoButtonColor = false
	JuiceBoostBtn.Text = ""
	JuiceBoostBtn.ClipsDescendants = true
	JuiceBoostBtn.Selectable = true
	JuiceBoostBtn.Visible = false
	JuiceBoostBtn.ZIndex = 11
	JuiceBoostBtn.Parent = LeftNavColumn
	UISkinHelper.ApplyButtonSkin(JuiceBoostBtn, "Muted", { sliceScale = 0.34 })

	local JuiceGaugeBg = Instance.new("Frame")
	JuiceGaugeBg.Name = "GaugeBg"
	JuiceGaugeBg.AnchorPoint = Vector2.new(0, 1)
	JuiceGaugeBg.Position = UDim2.new(0, 6, 1, -4)
	JuiceGaugeBg.Size = UDim2.new(1, -12, 0, 5)
	JuiceGaugeBg.BackgroundColor3 = GW2.SlateDeep
	JuiceGaugeBg.BorderSizePixel = 0
	JuiceGaugeBg.ZIndex = 12
	JuiceGaugeBg.Parent = JuiceBoostBtn
	UIHelpers.addCorner(JuiceGaugeBg, 3)

	local JuiceGaugeFill = Instance.new("Frame")
	JuiceGaugeFill.Name = "GaugeFill"
	JuiceGaugeFill.Size = UDim2.fromScale(0, 1)
	JuiceGaugeFill.BackgroundColor3 = GW2.GoldBg
	JuiceGaugeFill.BorderSizePixel = 0
	JuiceGaugeFill.ZIndex = 13
	JuiceGaugeFill.Parent = JuiceGaugeBg
	UIHelpers.addCorner(JuiceGaugeFill, 3)

	local JuiceBoostContent = Instance.new("Frame")
	JuiceBoostContent.Name = "Content"
	JuiceBoostContent.BackgroundTransparency = 1
	JuiceBoostContent.Size = UDim2.new(1, 0, 1, -7)
	JuiceBoostContent.ZIndex = 12
	JuiceBoostContent.Parent = JuiceBoostBtn
	UIHelpers.addPadding(JuiceBoostContent, 2, 6, 1, 6)

	local JuiceBoostLabel = Instance.new("TextLabel")
	JuiceBoostLabel.Name = "Label"
	JuiceBoostLabel.BackgroundTransparency = 1
	JuiceBoostLabel.Size = UDim2.fromScale(1, 1)
	JuiceBoostLabel.Font = Enum.Font.GothamBlack
	JuiceBoostLabel.TextScaled = true
	JuiceBoostLabel.TextWrapped = true
	JuiceBoostLabel.TextColor3 = GW2.TextMuted
	JuiceBoostLabel.Text = "⚡ Jus 0%"
	JuiceBoostLabel.ZIndex = 13
	JuiceBoostLabel.Parent = JuiceBoostContent
	local juiceTextConstraint = Instance.new("UITextSizeConstraint")
	juiceTextConstraint.MinTextSize = 8
	juiceTextConstraint.MaxTextSize = 12
	juiceTextConstraint.Parent = JuiceBoostLabel
	local JuiceBoostOutline = addTextOutline(JuiceBoostLabel, 1.3, GW2.InkOutline, 0.2)

	-- Pastille rouge propre bien contenue dans le coin haut-droit du bouton Bonus
	local RetentionBadge = Instance.new("Frame")
	RetentionBadge.Name = "RetentionBadge"
	RetentionBadge.AnchorPoint = Vector2.new(1, 0)
	RetentionBadge.Position = UDim2.new(1, -4, 0, 4)
	RetentionBadge.Size = UDim2.fromOffset(20, 20)
	RetentionBadge.BackgroundColor3 = GW2.RedBg
	RetentionBadge.Visible = false
	RetentionBadge.ZIndex = 16
	RetentionBadge.Parent = RetentionButton
	UIHelpers.addCorner(RetentionBadge, 10)
	UIHelpers.addStroke(RetentionBadge, GW2.TextPrimary, 1.5)

	local RetentionBadgeCount = Instance.new("TextLabel")
	RetentionBadgeCount.Name = "Count"
	RetentionBadgeCount.BackgroundTransparency = 1
	RetentionBadgeCount.Size = UDim2.fromScale(1, 1)
	RetentionBadgeCount.Font = Enum.Font.GothamBlack
	RetentionBadgeCount.TextSize = 10
	RetentionBadgeCount.TextColor3 = GW2.TextPrimary
	RetentionBadgeCount.Text = "1"
	RetentionBadgeCount.ZIndex = 17
	RetentionBadgeCount.Parent = RetentionBadge

	-- ========================================================================
	-- 3. COLONNE DROITE : `MenuButton` + `MenuDrawer` UNIFIÉ STYLE GARDEN OPS
	-- ========================================================================
	local MenuButton = Instance.new("TextButton")
	MenuButton.Name = "MenuButton"
	MenuButton.AnchorPoint = Vector2.new(1, 0)
	MenuButton.Position = UDim2.new(1, -12, 0, 12)
	MenuButton.Size = UDim2.fromOffset(50, 50)
	MenuButton.AutoButtonColor = false
	MenuButton.Text = ""
	MenuButton.ClipsDescendants = false
	MenuButton.Selectable = true
	MenuButton.ZIndex = 14
	MenuButton.Parent = ScreenGui
	rootTrove:Add(MenuButton)
	UISkinHelper.ApplySlotSkin(MenuButton, false, { sliceScale = 0.36 })

	UISkinHelper.CreateIcon("Hud", "Menu", {
		name = "MenuIcon",
		size = UDim2.fromOffset(28, 28),
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		zIndex = 15,
		parent = MenuButton,
	})

	-- Pastille rouge contenue dans le coin haut-droit de `MenuButton` (pilotée par QuestsUI)
	local QuestsBadge = Instance.new("Frame")
	QuestsBadge.Name = "QuestsBadge"
	QuestsBadge.AnchorPoint = Vector2.new(1, 0)
	QuestsBadge.Position = UDim2.new(1, -2, 0, 2)
	QuestsBadge.Size = UDim2.fromOffset(20, 20)
	QuestsBadge.BackgroundColor3 = GW2.RedBg
	QuestsBadge.Visible = false
	QuestsBadge.ZIndex = 18
	QuestsBadge.Parent = MenuButton
	UIHelpers.addCorner(QuestsBadge, 10)
	UIHelpers.addStroke(QuestsBadge, GW2.TextPrimary, 1.5)

	local QuestsBadgeCount = Instance.new("TextLabel")
	QuestsBadgeCount.Name = "Count"
	QuestsBadgeCount.BackgroundTransparency = 1
	QuestsBadgeCount.Size = UDim2.fromScale(1, 1)
	QuestsBadgeCount.Font = Enum.Font.GothamBlack
	QuestsBadgeCount.TextSize = 10
	QuestsBadgeCount.TextColor3 = GW2.TextPrimary
	QuestsBadgeCount.Text = "1"
	QuestsBadgeCount.ZIndex = 19
	QuestsBadgeCount.Parent = QuestsBadge

	-- Pastille discrète en haut-gauche de `MenuButton` signalant le conseil mode Léger sur mobile faible
	local SettingsAttentionDot = Instance.new("Frame")
	SettingsAttentionDot.Name = "SettingsAttentionDot"
	SettingsAttentionDot.AnchorPoint = Vector2.new(0, 0)
	SettingsAttentionDot.Position = UDim2.fromOffset(3, 3)
	SettingsAttentionDot.Size = UDim2.fromOffset(11, 11)
	SettingsAttentionDot.BackgroundColor3 = GW2.GoldBg
	SettingsAttentionDot.BorderSizePixel = 0
	SettingsAttentionDot.Visible = false
	SettingsAttentionDot.ZIndex = 18
	SettingsAttentionDot.Parent = MenuButton
	UIHelpers.addCorner(SettingsAttentionDot, 999)
	UIHelpers.addStroke(SettingsAttentionDot, GW2.InkOutline, 1.5)

	-- Tiroir vertical dépliable `Panel_GW2_Steel` (hauteur explicite bornée + scroll sur 800×360)
	local MenuDrawer = Instance.new("Frame")
	MenuDrawer.Name = "MenuDrawer"
	MenuDrawer.AnchorPoint = Vector2.new(1, 0)
	MenuDrawer.Position = UDim2.new(1, -12, 0, 70)
	MenuDrawer.Size = UDim2.fromOffset(192, 320)
	MenuDrawer.AutomaticSize = Enum.AutomaticSize.None
	MenuDrawer.ClipsDescendants = false
	MenuDrawer.Visible = false
	MenuDrawer.ZIndex = 16
	MenuDrawer.Parent = ScreenGui
	rootTrove:Add(MenuDrawer)
	UISkinHelper.ApplyPanelSkin(MenuDrawer, { sliceScale = 0.42 })

	-- Conteneur interne défilant dédié au layout + padding afin que `__UISkinBg` couvre 100 % du tiroir
	local MenuDrawerContent = Instance.new("ScrollingFrame")
	MenuDrawerContent.Name = "Content"
	MenuDrawerContent.BackgroundTransparency = 1
	MenuDrawerContent.BorderSizePixel = 0
	MenuDrawerContent.Size = UDim2.fromScale(1, 1)
	MenuDrawerContent.AutomaticSize = Enum.AutomaticSize.None
	MenuDrawerContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
	MenuDrawerContent.CanvasSize = UDim2.new(0, 0, 0, 0)
	MenuDrawerContent.ScrollingDirection = Enum.ScrollingDirection.Y
	MenuDrawerContent.ScrollBarThickness = 3
	MenuDrawerContent.ScrollBarImageColor3 = GW2.SteelMid
	MenuDrawerContent.ZIndex = 17
	MenuDrawerContent.Parent = MenuDrawer
	UIHelpers.addPadding(MenuDrawerContent, 10, 10, 10, 10)

	local drawerLayout = Instance.new("UIListLayout")
	drawerLayout.FillDirection = Enum.FillDirection.Vertical
	drawerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	drawerLayout.Padding = UDim.new(0, 6)
	drawerLayout.Parent = MenuDrawerContent

	local drawerRowButtons: { TextButton } = {}

	local function notifyMenuDrawerListeners(openState: boolean)
		for _, listener in ipairs(table.clone(menuToggleListeners)) do
			pcall(listener, openState)
		end
	end

	local function setMenuDrawerOpen(openState: boolean)
		local nextOpen = openState == true
		if isMenuDrawerOpen == nextOpen then
			return
		end
		isMenuDrawerOpen = nextOpen
		MenuDrawer.Visible = nextOpen
		UISkinHelper.ApplySlotSkin(MenuButton, nextOpen, { sliceScale = 0.36 })
		notifyMenuDrawerListeners(nextOpen)
	end

	local function closeMenuDrawer()
		setMenuDrawerOpen(false)
	end

	rootTrove:Connect(MenuButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		setMenuDrawerOpen(not isMenuDrawerOpen)
	end)

	-- Applique la variante ardoise mat / or actif / discret sur une ligne du tiroir
	local function applyDrawerRowStyle(
		btn: TextButton,
		label: TextLabel,
		outline: UIStroke,
		variant: "Slate" | "Gold" | "Muted"
	)
		UISkinHelper.ApplyButtonSkin(btn, variant, { sliceScale = 0.35 })
		if variant == "Gold" then
			label.TextColor3 = GW2.TextOnGold
			outline.Enabled = false
		elseif variant == "Muted" then
			label.TextColor3 = GW2.TextMuted
			outline.Enabled = false
		else
			label.TextColor3 = GW2.TextPrimary
			outline.Enabled = true
		end
	end

	-- Fabrique une ligne unifiée Garden Ops (icône GW2 22×22 à gauche + texte propre à droite, zéro emoji)
	local function createDrawerRow(
		name: string,
		order: number,
		labelText: string,
		hudIconKey: string
	): (TextButton, TextLabel, UIStroke)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.LayoutOrder = order
		btn.Size = UDim2.new(1, 0, 0, 38)
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.Selectable = true
		btn.ZIndex = 18
		btn.Parent = MenuDrawerContent

		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.Size = UDim2.fromScale(1, 1)
		content.ZIndex = 19
		content.Parent = btn
		UIHelpers.addPadding(content, 0, 10, 0, 10)

		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Padding = UDim.new(0, 9)
		rowLayout.Parent = content

		UISkinHelper.CreateIcon("Hud", hudIconKey, {
			name = "RowIcon",
			size = UDim2.fromOffset(22, 22),
			layoutOrder = 1,
			zIndex = 20,
			parent = content,
		})

		local lbl = Instance.new("TextLabel")
		lbl.Name = "RowLabel"
		lbl.LayoutOrder = 2
		lbl.BackgroundTransparency = 1
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Size = UDim2.fromScale(0, 1)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 14
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.None
		lbl.TextColor3 = GW2.TextPrimary
		lbl.Text = labelText
		lbl.ZIndex = 20
		lbl.Parent = content
		local outline = addTextOutline(lbl, 1.3, GW2.InkOutline, 0.22)

		applyDrawerRowStyle(btn, lbl, outline, "Slate")
		table.insert(drawerRowButtons, btn)
		return btn, lbl, outline
	end

	local QuestsButton, QuestsRowLabel, QuestsRowOutline = createDrawerRow("QuestsButton", 1, "Quêtes", "Quetes")

	-- Pastille compteur Quêtes bien contenue à droite à l'intérieur du bouton
	local DrawerQuestsPill = Instance.new("Frame")
	DrawerQuestsPill.Name = "DrawerQuestsPill"
	DrawerQuestsPill.AnchorPoint = Vector2.new(1, 0.5)
	DrawerQuestsPill.Position = UDim2.new(1, -8, 0.5, 0)
	DrawerQuestsPill.Size = UDim2.fromOffset(22, 20)
	DrawerQuestsPill.BackgroundColor3 = GW2.RedBg
	DrawerQuestsPill.Visible = false
	DrawerQuestsPill.ZIndex = 21
	DrawerQuestsPill.Parent = QuestsButton
	UIHelpers.addCorner(DrawerQuestsPill, 10)
	UIHelpers.addStroke(DrawerQuestsPill, GW2.TextPrimary, 1.4)

	local DrawerQuestsPillCount = Instance.new("TextLabel")
	DrawerQuestsPillCount.Name = "Count"
	DrawerQuestsPillCount.BackgroundTransparency = 1
	DrawerQuestsPillCount.Size = UDim2.fromScale(1, 1)
	DrawerQuestsPillCount.Font = Enum.Font.GothamBlack
	DrawerQuestsPillCount.TextSize = 10
	DrawerQuestsPillCount.TextColor3 = GW2.TextPrimary
	DrawerQuestsPillCount.Text = "1"
	DrawerQuestsPillCount.ZIndex = 22
	DrawerQuestsPillCount.Parent = DrawerQuestsPill

	-- Passe la ligne `Quêtes` en or GW2 dès qu'une récompense est prête à réclamer
	local function syncDrawerQuestsState()
		local hasNotif = QuestsBadge.Visible
		DrawerQuestsPill.Visible = hasNotif
		DrawerQuestsPillCount.Text = QuestsBadgeCount.Text
		if hasNotif ~= lastQuestsGoldState then
			lastQuestsGoldState = hasNotif
			applyDrawerRowStyle(QuestsButton, QuestsRowLabel, QuestsRowOutline, if hasNotif then "Gold" else "Slate")
		end
	end
	rootTrove:Connect(QuestsBadge:GetPropertyChangedSignal("Visible"), syncDrawerQuestsState)
	rootTrove:Connect(QuestsBadgeCount:GetPropertyChangedSignal("Text"), syncDrawerQuestsState)

	local CodexButton = createDrawerRow("CodexButton", 2, "Codex", "Codex")
	local LeaderboardButton = createDrawerRow("LeaderboardButton", 3, "Top", "Top")
	local StealArenaButton = createDrawerRow("StealArenaButton", 4, "Arène", "Arene")
	local WeedsButton = createDrawerRow("WeedsButton", 5, "Herbes", "Herbes")
	local GardenButton = createDrawerRow("GardenButton", 6, "Jardin", "Jardin")
	local AutoWaveButton, AutoWaveRowLabel, AutoWaveRowOutline =
		createDrawerRow("AutoWaveButton", 7, "Auto (V3)", "AutoWave")
	applyDrawerRowStyle(AutoWaveButton, AutoWaveRowLabel, AutoWaveRowOutline, "Muted")
	lastAutoWaveVariant = "Muted"

	local SettingsButton, SettingsRowLabel, SettingsRowOutline =
		createDrawerRow("SettingsButton", 8, "Paramètres", "Settings")

	local SettingsAttentionPill = Instance.new("Frame")
	SettingsAttentionPill.Name = "SettingsAttentionPill"
	SettingsAttentionPill.AnchorPoint = Vector2.new(1, 0.5)
	SettingsAttentionPill.Position = UDim2.new(1, -8, 0.5, 0)
	SettingsAttentionPill.Size = UDim2.fromOffset(20, 18)
	SettingsAttentionPill.BackgroundColor3 = GW2.GoldBg
	SettingsAttentionPill.Visible = false
	SettingsAttentionPill.ZIndex = 21
	SettingsAttentionPill.Parent = SettingsButton
	UIHelpers.addCorner(SettingsAttentionPill, 9)
	UIHelpers.addStroke(SettingsAttentionPill, GW2.InkOutline, 1.4)

	local SettingsAttentionText = Instance.new("TextLabel")
	SettingsAttentionText.Name = "Mark"
	SettingsAttentionText.BackgroundTransparency = 1
	SettingsAttentionText.Size = UDim2.fromScale(1, 1)
	SettingsAttentionText.Font = Enum.Font.GothamBlack
	SettingsAttentionText.TextSize = 11
	SettingsAttentionText.TextColor3 = GW2.TextOnGold
	SettingsAttentionText.Text = "!"
	SettingsAttentionText.ZIndex = 22
	SettingsAttentionText.Parent = SettingsAttentionPill

	local function setSettingsAttention(show: boolean)
		local shouldShow = show == true
		SettingsAttentionDot.Visible = shouldShow
		SettingsAttentionPill.Visible = shouldShow
		applyDrawerRowStyle(
			SettingsButton,
			SettingsRowLabel,
			SettingsRowOutline,
			if shouldShow then "Gold" else "Slate"
		)
	end

	-- Bouton discret de test A/B du skin PNG RGBA réservé exclusivement à Roblox Studio
	if RunService:IsStudio() then
		local SkinToggleButton, SkinRowLabel, SkinRowOutline =
			createDrawerRow("SkinToggleButton", 9, "Skin: ON", "OrganParts")
		local function refreshSkinToggleBtn(enabled: boolean)
			SkinRowLabel.Text = if enabled then "Skin: ON" else "Skin: OFF"
			applyDrawerRowStyle(SkinToggleButton, SkinRowLabel, SkinRowOutline, if enabled then "Slate" else "Muted")
		end
		refreshSkinToggleBtn(UIThemeAssets.IsSkinEnabled())
		rootTrove:Connect(SkinToggleButton.MouseButton1Click, function()
			AudioManager.PlayUI("Click")
			UIThemeAssets.SetSkinEnabled(not UIThemeAssets.IsSkinEnabled())
		end)
		local unsubSkin = UIThemeAssets.OnSkinToggleChanged(refreshSkinToggleBtn)
		rootTrove:Add(unsubSkin)
	end

	-- Câblage des actions (chaque clic ferme automatiquement le tiroir `MenuDrawer`)
	rootTrove:Connect(MachineButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleMachine()
	end)
	rootTrove:Connect(ShopButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleShop()
	end)
	rootTrove:Connect(RetentionButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleRetention()
	end)
	rootTrove:Connect(MovePlantButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		if callbacks.OnToggleMoveMode then
			callbacks.OnToggleMoveMode()
		end
	end)
	rootTrove:Connect(JuiceBoostBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		if callbacks.OnToggleJuiceAim then
			callbacks.OnToggleJuiceAim()
		end
	end)
	rootTrove:Connect(QuestsButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleQuests()
	end)
	rootTrove:Connect(CodexButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleCodex()
	end)
	rootTrove:Connect(LeaderboardButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleLeaderboard()
	end)
	rootTrove:Connect(StealArenaButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnTeleportStealArena()
	end)
	rootTrove:Connect(WeedsButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnTeleportWeeds()
	end)
	rootTrove:Connect(GardenButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnTeleportGarden()
	end)
	rootTrove:Connect(AutoWaveButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		callbacks.OnToggleAutoWave()
	end)
	rootTrove:Connect(SettingsButton.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		closeMenuDrawer()
		if callbacks.OnToggleSettings then
			callbacks.OnToggleSettings()
		end
	end)

	-- ========================================================================
	-- 4. HOTBAR BAS-CENTRE GW2 + PANCARTE BOIS (`SeedInfoCard`) + FILTRES
	-- ========================================================================
	local HotbarWrapper = Instance.new("Frame")
	HotbarWrapper.Name = "HotbarWrapper"
	HotbarWrapper.AnchorPoint = Vector2.new(0.5, 1)
	HotbarWrapper.Position = UDim2.new(0.5, 0, 1, -8)
	HotbarWrapper.Size = UDim2.fromOffset(332, HOTBAR_WRAPPER_HEIGHT)
	HotbarWrapper.BackgroundTransparency = 1
	HotbarWrapper.BorderSizePixel = 0
	HotbarWrapper.ClipsDescendants = false
	HotbarWrapper.ZIndex = 10
	HotbarWrapper.Parent = ScreenGui
	rootTrove:Add(HotbarWrapper)

	-- Dock acier-menthe riveté encadrant la Hotbar avec 2 petites touches feuilles aux coins bas
	local HotbarDock = Instance.new("Frame")
	HotbarDock.Name = "HotbarDock"
	HotbarDock.AnchorPoint = Vector2.new(0.5, 1)
	HotbarDock.Position = UDim2.fromScale(0.5, 1)
	HotbarDock.Size = UDim2.new(1, 0, 0, HOTBAR_DOCK_HEIGHT)
	HotbarDock.BackgroundTransparency = 1
	HotbarDock.BorderSizePixel = 0
	HotbarDock.ClipsDescendants = false
	HotbarDock.ZIndex = 10
	HotbarDock.Parent = HotbarWrapper
	UISkinHelper.ApplyPanelSkin(HotbarDock, { sliceScale = 0.38 })

	UISkinHelper.AttachCornerLeaves(HotbarDock, {
		name = "HotbarLeafLeft",
		position = UDim2.new(0, -6, 1, -14),
		size = UDim2.fromOffset(32, 32),
		rotation = -26,
		zIndex = 9,
	})
	UISkinHelper.AttachCornerLeaves(HotbarDock, {
		name = "HotbarLeafRight",
		position = UDim2.new(1, 6, 1, -14),
		size = UDim2.fromOffset(32, 32),
		rotation = 26,
		zIndex = 9,
	})

	-- Zone interne défilante des graines (laisse la carte sélectionnée dépasser de -8 px + barre de scroll dessous sans couper)
	local HotbarFrame = Instance.new("ScrollingFrame")
	HotbarFrame.Name = "Hotbar"
	HotbarFrame.AnchorPoint = Vector2.new(0, 1)
	HotbarFrame.Position = UDim2.new(0, HOTBAR_DOCK_PAD, 1, -2)
	HotbarFrame.Size = UDim2.new(1, -(HOTBAR_DOCK_PAD * 2), 0, SLOT_HEIGHT + SELECTED_LIFT + 8)
	HotbarFrame.ScrollingDirection = Enum.ScrollingDirection.X
	HotbarFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	HotbarFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
	HotbarFrame.CanvasSize = UDim2.fromOffset(0, 0)
	HotbarFrame.ScrollBarThickness = 0
	HotbarFrame.ScrollBarImageColor3 = GW2.SteelLight
	HotbarFrame.ScrollingEnabled = false
	HotbarFrame.ClipsDescendants = true
	HotbarFrame.BorderSizePixel = 0
	HotbarFrame.BackgroundTransparency = 1
	HotbarFrame.ZIndex = 12
	HotbarFrame.Parent = HotbarWrapper
	UIHelpers.addPadding(HotbarFrame, 2, HOTBAR_SIDE_PAD, 6, HOTBAR_SIDE_PAD)

	local hotbarLayout = Instance.new("UIListLayout")
	hotbarLayout.FillDirection = Enum.FillDirection.Horizontal
	hotbarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	hotbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	hotbarLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	hotbarLayout.Padding = UDim.new(0, SLOT_GAP)
	hotbarLayout.Parent = HotbarFrame

	-- Séparateur vertical subtil entre la bande graines scrollable et les outils toujours épinglés à droite
	local HotbarDivider = Instance.new("Frame")
	HotbarDivider.Name = "HotbarDivider"
	HotbarDivider.AnchorPoint = Vector2.new(1, 1)
	HotbarDivider.Position = UDim2.new(1, -140, 1, -14)
	HotbarDivider.Size = UDim2.fromOffset(2, 68)
	HotbarDivider.BackgroundColor3 = GW2.SteelDark
	HotbarDivider.BackgroundTransparency = 0.25
	HotbarDivider.BorderSizePixel = 0
	HotbarDivider.Visible = false
	HotbarDivider.ZIndex = 12
	HotbarDivider.Parent = HotbarWrapper
	UIHelpers.addCorner(HotbarDivider, 1)

	-- Zone outils toujours accessible à droite (`Arrosoir`, `Engrais`, `Stats`, `Pelle`) même avec 21 plantes
	local HotbarToolsFrame = Instance.new("Frame")
	HotbarToolsFrame.Name = "HotbarTools"
	HotbarToolsFrame.AnchorPoint = Vector2.new(1, 1)
	HotbarToolsFrame.Position = UDim2.new(1, -HOTBAR_DOCK_PAD, 1, -6)
	HotbarToolsFrame.Size = UDim2.fromOffset(0, SLOT_HEIGHT + SELECTED_LIFT + 4)
	HotbarToolsFrame.BackgroundTransparency = 1
	HotbarToolsFrame.ClipsDescendants = false
	HotbarToolsFrame.Visible = false
	HotbarToolsFrame.ZIndex = 12
	HotbarToolsFrame.Parent = HotbarWrapper

	local hotbarToolsLayout = Instance.new("UIListLayout")
	hotbarToolsLayout.FillDirection = Enum.FillDirection.Horizontal
	hotbarToolsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	hotbarToolsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	hotbarToolsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	hotbarToolsLayout.Padding = UDim.new(0, TOOL_SLOT_GAP)
	hotbarToolsLayout.Parent = HotbarToolsFrame

	-- Pancarte bois contextuelle `SeedInfoCard` juste au-dessus de la Hotbar
	local SeedInfoCard = Instance.new("Frame")
	SeedInfoCard.Name = "SeedInfoCard"
	SeedInfoCard.AnchorPoint = Vector2.new(0.5, 1)
	SeedInfoCard.Position = UDim2.new(0.5, 0, 1, -118)
	SeedInfoCard.AutomaticSize = Enum.AutomaticSize.X
	SeedInfoCard.Size = UDim2.fromOffset(0, 34)
	SeedInfoCard.BackgroundTransparency = 1
	SeedInfoCard.ZIndex = 11
	SeedInfoCard.Parent = ScreenGui
	rootTrove:Add(SeedInfoCard)
	UISkinHelper.ApplyWoodPlankSkin(SeedInfoCard, { sliceScale = 0.40 })

	local seedInfoConstraint = Instance.new("UISizeConstraint")
	seedInfoConstraint.MinSize = Vector2.new(148, 34)
	seedInfoConstraint.MaxSize = Vector2.new(430, 34)
	seedInfoConstraint.Parent = SeedInfoCard

	-- Conteneur interne paddé afin que `__UISkinBg` couvre 100 % de la pancarte bois
	local SeedInfoContent = Instance.new("Frame")
	SeedInfoContent.Name = "Content"
	SeedInfoContent.BackgroundTransparency = 1
	SeedInfoContent.AutomaticSize = Enum.AutomaticSize.X
	SeedInfoContent.Size = UDim2.fromScale(0, 1)
	SeedInfoContent.ZIndex = 12
	SeedInfoContent.Parent = SeedInfoCard
	UIHelpers.addPadding(SeedInfoContent, 0, 12, 0, 14)

	local seedInfoLayout = Instance.new("UIListLayout")
	seedInfoLayout.FillDirection = Enum.FillDirection.Horizontal
	seedInfoLayout.SortOrder = Enum.SortOrder.LayoutOrder
	seedInfoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	seedInfoLayout.Padding = UDim.new(0, 8)
	seedInfoLayout.Parent = SeedInfoContent

	local SeedInfoTitle = Instance.new("TextLabel")
	SeedInfoTitle.Name = "Title"
	SeedInfoTitle.LayoutOrder = 1
	SeedInfoTitle.BackgroundTransparency = 1
	SeedInfoTitle.AutomaticSize = Enum.AutomaticSize.X
	SeedInfoTitle.Size = UDim2.fromScale(0, 1)
	SeedInfoTitle.Font = Enum.Font.GothamBlack
	SeedInfoTitle.TextSize = 13
	SeedInfoTitle.TextXAlignment = Enum.TextXAlignment.Left
	SeedInfoTitle.TextTruncate = Enum.TextTruncate.AtEnd
	SeedInfoTitle.TextColor3 = GW2.WoodText
	SeedInfoTitle.Text = "Tournesol Skibidi • 50 $"
	SeedInfoTitle.ZIndex = 13
	SeedInfoTitle.Parent = SeedInfoContent

	local seedTitleConstraint = Instance.new("UISizeConstraint")
	seedTitleConstraint.MaxSize = Vector2.new(296, 34)
	seedTitleConstraint.Parent = SeedInfoTitle

	-- Bannière Thème Lot 4 propre à droite sur la pancarte bois (visible sur plantes/hybrides)
	local SeedThemeBanner = Instance.new("Frame")
	SeedThemeBanner.Name = "SeedThemeBanner"
	SeedThemeBanner.LayoutOrder = 2
	SeedThemeBanner.Size = UDim2.fromOffset(90, 22)
	SeedThemeBanner.Visible = false
	SeedThemeBanner.ZIndex = 13
	SeedThemeBanner.Parent = SeedInfoContent

	-- Pilules de filtres compacts `Slate` / `Gold` (actif) au-dessus de la pancarte bois si `> 4` items
	local HotbarFilterBar = Instance.new("Frame")
	HotbarFilterBar.Name = "HotbarFilterBar"
	HotbarFilterBar.AnchorPoint = Vector2.new(0.5, 1)
	HotbarFilterBar.Position = UDim2.new(0.5, 0, 1, -156)
	HotbarFilterBar.AutomaticSize = Enum.AutomaticSize.X
	HotbarFilterBar.Size = UDim2.fromOffset(0, 26)
	HotbarFilterBar.BackgroundTransparency = 1
	HotbarFilterBar.Visible = false
	HotbarFilterBar.ZIndex = 11
	HotbarFilterBar.Parent = ScreenGui
	rootTrove:Add(HotbarFilterBar)

	local filterBarLayout = Instance.new("UIListLayout")
	filterBarLayout.FillDirection = Enum.FillDirection.Horizontal
	filterBarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	filterBarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	filterBarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	filterBarLayout.Padding = UDim.new(0, 6)
	filterBarLayout.Parent = HotbarFilterBar

	local FILTER_DEFS: { { id: HotbarFilter, label: string, width: number } } = {
		{ id = "All", label = "Tout", width = 62 },
		{ id = "Seeds", label = "Graines", width = 76 },
		{ id = "Hybrids", label = "Hybrides", width = 82 },
		{ id = "Tools", label = "Outils", width = 68 },
	}
	local filterButtons: { [HotbarFilter]: TextButton } = {}

	local function refreshFilterButtonsVisuals()
		for _, def in ipairs(FILTER_DEFS) do
			local btn = filterButtons[def.id]
			if btn then
				local isActive = (activeFilter == def.id)
				if isActive then
					UISkinHelper.ApplyButtonSkin(btn, "Gold", { sliceScale = 0.28 })
					syncSkinnedTextButtonStyle(btn, true)
				else
					UISkinHelper.ApplyButtonSkin(btn, "Slate", { sliceScale = 0.28 })
					syncSkinnedTextButtonStyle(btn, false)
				end
			end
		end
	end

	-- ========================================================================
	-- POSITIONNEMENT DYNAMIQUE BAS D'ÉCRAN & AUTO-AJUSTEMENT DU DOCK HOTBAR
	-- ========================================================================

	local function updateBottomPositions()
		local sc = currentHudScale
		local seedInfoOffset = 8 + math.round((HOTBAR_WRAPPER_HEIGHT + 4) * sc)
		SeedInfoCard.Position = UDim2.new(0.5, 0, 1, -seedInfoOffset)
		if SeedInfoCard.Visible then
			HotbarFilterBar.Position = UDim2.new(0.5, 0, 1, -(seedInfoOffset + math.round(38 * sc)))
		else
			HotbarFilterBar.Position = UDim2.new(0.5, 0, 1, -seedInfoOffset)
		end
	end

	-- Adapte la largeur exacte du dock acier GW2 (bande graines scrollable bornée + outils épinglés à droite sans débordement `800×360`)
	local function updateHotbarContainerLayout()
		local cam = Workspace.CurrentCamera
		local vpX = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize.X else 1280
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else 720
		local isCompactViewport = vpY > 0 and vpY < 450
		local safeScale = math.max(0.5, currentHudScale)

		-- Marge sûre sur mobile `800×360` pour éviter le DynamicThumbstick (gauche) et JumpButton (droite)
		local widthRatio = if isCompactViewport then 0.66 else 0.78
		local hardCap = if isCompactViewport then 636 else 880
		local maxUnscaledWidth = math.min(hardCap, math.max(260, math.floor((vpX * widthRatio) / safeScale)))

		local seedCount = 0
		local toolCount = 0
		local separateTools = (activeFilter ~= "Tools")
		for _, entry in ipairs(hotbarEntries) do
			if separateTools and entry.isTool then
				toolCount += 1
			else
				seedCount += 1
			end
		end

		local effectiveMainSlotWidth = if activeFilter == "Tools" then TOOL_SLOT_WIDTH else SLOT_WIDTH
		local effectiveMainGap = if activeFilter == "Tools" then TOOL_SLOT_GAP else SLOT_GAP
		local mainInnerWidth = if seedCount > 0
			then (seedCount * effectiveMainSlotWidth + math.max(0, seedCount - 1) * effectiveMainGap + HOTBAR_SIDE_PAD * 2)
			else 220

		local hasPinnedTools = separateTools and toolCount > 0 and seedCount > 0
		local pinnedToolsWidth = if hasPinnedTools
			then (toolCount * TOOL_SLOT_WIDTH + math.max(0, toolCount - 1) * TOOL_SLOT_GAP)
			else 0
		local dividerReserved = if hasPinnedTools then 14 else 0

		local neededDockWidth = (HOTBAR_DOCK_PAD * 2) + mainInnerWidth + dividerReserved + pinnedToolsWidth
		local targetDockWidth = math.min(maxUnscaledWidth, math.max(240, neededDockWidth))
		local availableMainWidth =
			math.max(110, targetDockWidth - (HOTBAR_DOCK_PAD * 2) - dividerReserved - pinnedToolsWidth)
		local needsScroll = (seedCount > MAX_UNSCROLLED_SEED_SLOTS) or (mainInnerWidth > availableMainWidth)

		HotbarWrapper.Size = UDim2.fromOffset(targetDockWidth, HOTBAR_WRAPPER_HEIGHT)

		if hasPinnedTools then
			HotbarToolsFrame.Visible = true
			HotbarToolsFrame.Size = UDim2.fromOffset(pinnedToolsWidth, SLOT_HEIGHT + SELECTED_LIFT + 4)
			HotbarDivider.Visible = true
			HotbarDivider.Position = UDim2.new(1, -(HOTBAR_DOCK_PAD + pinnedToolsWidth + 7), 1, -14)
		else
			HotbarToolsFrame.Visible = false
			HotbarDivider.Visible = false
		end

		HotbarFrame.Position = UDim2.new(0, HOTBAR_DOCK_PAD, 1, -2)
		HotbarFrame.Size = UDim2.fromOffset(availableMainWidth, SLOT_HEIGHT + SELECTED_LIFT + 8)

		if needsScroll then
			HotbarFrame.ClipsDescendants = true
			HotbarFrame.ScrollingEnabled = true
			HotbarFrame.ScrollBarThickness = 4
			HotbarFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
			HotbarFrame.CanvasSize = UDim2.fromOffset(mainInnerWidth, 0)
			hotbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		else
			HotbarFrame.ClipsDescendants = false
			HotbarFrame.ScrollingEnabled = false
			HotbarFrame.ScrollBarThickness = 0
			HotbarFrame.AutomaticCanvasSize = Enum.AutomaticSize.None
			HotbarFrame.CanvasSize = UDim2.fromOffset(0, 0)
			HotbarFrame.CanvasPosition = Vector2.new(0, 0)
			hotbarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		end
	end

	-- ========================================================================
	-- LOGIQUE DE RAFRAÎCHISSEMENT : SEED INFO CARD, HOTBAR & TOPBAR
	-- ========================================================================

	local function formatCompactSeedInfo(state: any, seedKey: string): string
		if seedKey == "Shovel" then
			return "Pelle • Rembourse 50%"
		elseif seedKey == "WateringCan" then
			return "Arrosoir • -35% récolte"
		elseif seedKey == "Inspect" then
			return "Inspecter • Stats & +1"
		elseif seedKey == "Fertilizer" then
			local fertCount = if typeof(state) == "table" and typeof(state.inventory) == "table"
				then math.max(0, math.floor(tonumber(state.inventory.fertilizer) or 0))
				else 0
			return string.format("Engrais (x%d) • +15%% & x2 $", fertCount)
		end

		local displayName = sanitizeBrokenEmoji(UIHelpers.getSeedDisplayName(state, GameConfig, seedKey))
		local cost = UIHelpers.getSeedPlantCost(state, GameConfig, seedKey)
		local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
		local customEntry = if typeof(customSeeds) == "table" then customSeeds[seedKey] else nil
		local prefix = if typeof(customEntry) == "table" and customEntry.isFavorite == true
			then "[FAV] "
			elseif typeof(customEntry) == "table" then "[HYB] "
			else ""
		return string.format("%s%s • %s", prefix, displayName, UIHelpers.formatCash(cost))
	end

	local function refreshSeedInfoCard(state: any)
		local shouldShow = not ctx.IsAnyModalOpen() and selectedSeedKey ~= nil
		local visibilityChanged = (SeedInfoCard.Visible ~= shouldShow)
		if not shouldShow or not selectedSeedKey then
			SeedInfoCard.Visible = false
			if visibilityChanged then
				updateBottomPositions()
			end
			return
		end

		SeedInfoCard.Visible = true
		SeedInfoTitle.Text = formatCompactSeedInfo(state, selectedSeedKey)

		local themeKey = resolveSeedThemeKey(state, GameConfig, UIThemeAssets, selectedSeedKey)
		if themeKey then
			SeedThemeBanner.Visible = true
			seedTitleConstraint.MaxSize = Vector2.new(296, 34)
			UISkinHelper.ApplyThemeBanner(SeedThemeBanner, themeKey, {
				textSize = 10,
				sliceScale = 0.22,
			})
		else
			SeedThemeBanner.Visible = false
			seedTitleConstraint.MaxSize = Vector2.new(392, 34)
		end

		if visibilityChanged then
			updateBottomPositions()
		end
	end

	-- Met à jour le skin or/ardoise, la surélévation de -8 px et le bandeau prix de chaque carte
	local function updateHotbarSelectionVisuals(state: any)
		for i, ref in pairs(hotbarSlotRefs) do
			local entry = hotbarEntries[i]
			local isSelected = entry ~= nil and entry.seedKey == selectedSeedKey
			UISkinHelper.ApplySlotSkin(ref.button, isSelected, { sliceScale = 0.36 })

			ref.button.Position = UDim2.fromOffset(0, if isSelected then 0 else SELECTED_LIFT)

			if isSelected then
				ref.priceBand.BackgroundColor3 = GW2.GoldBg
				ref.priceBand.BackgroundTransparency = 0.85
				ref.costLabel.TextColor3 = GW2.TextOnGold
			else
				ref.priceBand.BackgroundColor3 = GW2.SlateDeep
				ref.priceBand.BackgroundTransparency = 0.14
				ref.costLabel.TextColor3 = GW2.TextPrimary
			end
		end
		refreshSeedInfoCard(state)
	end

	local function selectHotbarSlot(slotIndex: number)
		local entry = hotbarEntries[slotIndex]
		if not entry then
			return
		end
		selectedSeedKey = entry.seedKey
		callbacks.OnSelectionChanged(selectedSeedKey)
		updateHotbarSelectionVisuals(ctx.GetState())

		-- Fait défiler la bande Hotbar si la case sélectionnée est en dehors de la fenêtre visible (normalisé par `currentHudScale`)
		local ref = hotbarSlotRefs[slotIndex]
		if ref and ref.holder.Parent == HotbarFrame and HotbarFrame.ScrollingEnabled then
			local safeScale = math.max(0.01, currentHudScale)
			local slotX = ref.holder.Position.X.Offset
			local absLeft = ((ref.holder.AbsolutePosition.X - HotbarFrame.AbsolutePosition.X) / safeScale)
				+ HotbarFrame.CanvasPosition.X
			local viewW = HotbarFrame.AbsoluteSize.X / safeScale
			if viewW > 0 then
				local targetLeft = if absLeft > 0 or slotIndex == 1 then absLeft else slotX
				local curX = HotbarFrame.CanvasPosition.X
				if targetLeft < curX then
					HotbarFrame.CanvasPosition = Vector2.new(math.max(0, targetLeft - HOTBAR_SIDE_PAD), 0)
				elseif targetLeft + SLOT_WIDTH > curX + viewW then
					HotbarFrame.CanvasPosition =
						Vector2.new(math.max(0, targetLeft + SLOT_WIDTH + HOTBAR_SIDE_PAD - viewW), 0)
				end
			end
		end
	end

	-- Construit la liste complète des entrées selon l'état serveur + filtre actif
	local function buildHotbarEntries(state: any): ({ HotbarEntry }, { HotbarEntry }, string)
		local allEntries: { HotbarEntry } = {}
		local seen: { [string]: boolean } = {}

		local customMap: { [string]: any } = if typeof(state.customSeeds) == "table"
			then state.customSeeds :: { [string]: any }
			else {}
		local favoriteCustomKeys: { string } = {}
		local normalCustomKeys: { string } = {}
		for seedKey, custom in pairs(customMap) do
			if typeof(custom) == "table" and custom.isFavorite == true then
				table.insert(favoriteCustomKeys, seedKey)
			else
				table.insert(normalCustomKeys, seedKey)
			end
		end

		local function sortCustomKeys(a: string, b: string): boolean
			local ca = customMap[a]
			local cb = customMap[b]
			local ta = if typeof(ca) == "table" and typeof(ca.createdAt) == "number" then ca.createdAt else 0
			local tb = if typeof(cb) == "table" and typeof(cb.createdAt) == "number" then cb.createdAt else 0
			if ta ~= tb then
				return ta > tb
			end
			return a < b
		end
		table.sort(favoriteCustomKeys, sortCustomKeys)
		table.sort(normalCustomKeys, sortCustomKeys)

		local function makeSeedEntry(seedKey: string, isCustom: boolean, isFavorite: boolean): HotbarEntry
			local stats, baseDef, _, customRarity, customCategory =
				UIHelpers.computeSeedStatsSafe(state, GameConfig, GeneticsSystem, seedKey)
			local cost = UIHelpers.getSeedPlantCost(state, GameConfig, seedKey)
			local label = sanitizeBrokenEmoji(UIHelpers.getSeedDisplayName(state, GameConfig, seedKey))
			local speciesId = resolveBaseSpeciesId(state, UIThemeAssets, seedKey)
			local elemId = if stats and type(stats.element) == "string"
				then stats.element
				elseif baseDef and type(baseDef.defaultElement) == "string" then baseDef.defaultElement
				elseif baseDef and type(baseDef.element) == "string" then baseDef.element
				else "Neutre"
			local rarity = if isCustom then (customRarity or "Rare") else resolvePlantRarityDynamic(baseDef)
			local themeKey = if isCustom
					and type(customCategory) == "string"
					and customCategory ~= ""
				then customCategory
				elseif baseDef and type(baseDef.category) == "string" and baseDef.category ~= "" then baseDef.category
				else "BrainrotCore"
			local accent = if isFavorite
				then GW2.GoldText
				elseif isCustom then GW2.CyanText
				elseif baseDef and typeof(baseDef.accentColor) == "Color3" then baseDef.accentColor :: Color3
				else GW2.GreenText

			return {
				seedKey = seedKey,
				label = label,
				costText = UIHelpers.formatCash(cost),
				isShovel = false,
				isCustom = isCustom,
				isTool = false,
				isFavorite = isFavorite,
				baseSpeciesId = speciesId,
				toolIconKey = nil,
				elementId = elemId,
				rarity = rarity,
				themeKey = themeKey,
				accentColor = accent,
			}
		end

		-- 1) Graines Favorites en tête de Hotbar
		for _, seedKey in ipairs(favoriteCustomKeys) do
			seen[seedKey] = true
			table.insert(allEntries, makeSeedEntry(seedKey, true, true))
		end

		-- 2) Plantes de base débloquées
		for _, plantId in ipairs(UIHelpers.getPlantOrder(GameConfig)) do
			if UIHelpers.isPlantUnlocked(state, plantId) and not seen[plantId] then
				seen[plantId] = true
				table.insert(allEntries, makeSeedEntry(plantId, false, false))
			end
		end

		if typeof(state.unlockedPlants) == "table" then
			for k, v in pairs(state.unlockedPlants) do
				local plantId = if typeof(k) == "number" and typeof(v) == "string"
					then v
					elseif typeof(k) == "string" and v == true then k
					else nil
				if plantId and not seen[plantId] then
					seen[plantId] = true
					table.insert(allEntries, makeSeedEntry(plantId, false, false))
				end
			end
		end

		-- 3) Graines custom / hybrides non-favorites
		for _, seedKey in ipairs(normalCustomKeys) do
			if not seen[seedKey] then
				seen[seedKey] = true
				table.insert(allEntries, makeSeedEntry(seedKey, true, false))
			end
		end

		-- 4) Outils de jardinier (icônes PNG dans UIThemeAssets.Tools)
		local hasWateringCan = typeof(state.tools) == "table" and state.tools.WateringCan == true
		if hasWateringCan then
			table.insert(allEntries, {
				seedKey = "WateringCan",
				label = "Arrosoir",
				costText = "-35%",
				isShovel = false,
				isCustom = false,
				isTool = true,
				isFavorite = false,
				baseSpeciesId = nil,
				toolIconKey = TOOL_ICON_KEYS.WateringCan,
				elementId = "Neutre",
				rarity = "Commun",
				themeKey = nil,
				accentColor = GW2.CyanText,
				subColor = GW2.CyanText,
			})
		end

		local fertCount = if typeof(state.inventory) == "table"
			then math.max(0, math.floor(tonumber(state.inventory.fertilizer) or 0))
			else 0
		if fertCount > 0 then
			table.insert(allEntries, {
				seedKey = "Fertilizer",
				label = "Engrais",
				costText = string.format("x%d", fertCount),
				isShovel = false,
				isCustom = false,
				isTool = true,
				isFavorite = false,
				baseSpeciesId = nil,
				toolIconKey = TOOL_ICON_KEYS.Fertilizer,
				elementId = "Neutre",
				rarity = "Commun",
				themeKey = nil,
				accentColor = GW2.GoldText,
				subColor = GW2.GoldText,
			})
		end

		table.insert(allEntries, {
			seedKey = "Inspect",
			label = "Inspecter",
			costText = "Stats",
			isShovel = false,
			isCustom = false,
			isTool = true,
			isFavorite = false,
			baseSpeciesId = nil,
			toolIconKey = TOOL_ICON_KEYS.Inspect,
			elementId = "Neutre",
			rarity = "Commun",
			themeKey = nil,
			accentColor = GW2.CyanText,
			subColor = GW2.CyanText,
		})

		table.insert(allEntries, {
			seedKey = "Shovel",
			label = "Pelle",
			costText = "Pelle",
			isShovel = true,
			isCustom = false,
			isTool = true,
			isFavorite = false,
			baseSpeciesId = nil,
			toolIconKey = TOOL_ICON_KEYS.Shovel,
			elementId = "Neutre",
			rarity = "Commun",
			themeKey = nil,
			accentColor = GW2.RedText,
			subColor = GW2.RedText,
		})

		-- Si le joueur possède `<= 4` items, on repasse sur `All` pour ne jamais rester bloqué sur un filtre caché
		if #allEntries <= 4 and activeFilter ~= "All" then
			activeFilter = "All"
			refreshFilterButtonsVisuals()
		end

		local filtered: { HotbarEntry } = {}
		local sigParts: { string } = { "F=" .. activeFilter, "T=" .. tostring(#allEntries) }
		for _, entry in ipairs(allEntries) do
			local keep = if activeFilter == "All"
				then true
				elseif activeFilter == "Seeds" then (not entry.isCustom and not entry.isTool)
				elseif activeFilter == "Hybrids" then entry.isCustom
				else entry.isTool
			if keep then
				table.insert(filtered, entry)
				table.insert(
					sigParts,
					table.concat({
						entry.seedKey,
						entry.label,
						entry.costText,
						entry.elementId,
						entry.rarity,
						if entry.isFavorite then "1" else "0",
					}, ":")
				)
			end
		end

		return filtered, allEntries, table.concat(sigParts, "|")
	end

	local function rebuildHotbarIfNeeded(state: any, forceRebuild: boolean?)
		local newEntries, allEntries, newSig = buildHotbarEntries(state)

		-- Masque automatiquement la barre de filtres si le joueur a `<= 4` items au total
		local shouldShowFilters = #allEntries > 4
		if totalOwnedItemsCount ~= #allEntries or HotbarFilterBar.Visible ~= shouldShowFilters then
			totalOwnedItemsCount = #allEntries
			HotbarFilterBar.Visible = shouldShowFilters
			updateBottomPositions()
		end

		if not forceRebuild and newSig == hotbarSignature and #hotbarEntries == #newEntries then
			updateHotbarSelectionVisuals(state)
			return
		end

		hotbarSignature = newSig
		hotbarEntries = newEntries
		table.clear(hotbarSlotRefs)
		hotbarSlotsTrove:Clean()

		-- Vérifie si la sélection actuelle reste valide dans l'inventaire global
		local selectionStillOwned = false
		if selectedSeedKey then
			for _, entry in ipairs(allEntries) do
				if entry.seedKey == selectedSeedKey then
					selectionStillOwned = true
					break
				end
			end
		end
		if not selectionStillOwned then
			if #hotbarEntries > 0 then
				selectedSeedKey = hotbarEntries[1].seedKey
			elseif #allEntries > 0 then
				selectedSeedKey = allEntries[1].seedKey
			else
				selectedSeedKey = nil
			end
			callbacks.OnSelectionChanged(selectedSeedKey)
		end

		-- Ajuste largeur & mode scroll du dock acier GW2 selon le nombre réel de cartes
		updateHotbarContainerLayout()

		-- Message discret sur carte ardoise si un filtre est vide (ex. aucun hybride avant le 1er Labo)
		if #hotbarEntries == 0 then
			local emptyCard = Instance.new("Frame")
			emptyCard.Name = "EmptyFilterCard"
			emptyCard.Size = UDim2.fromOffset(284, 56)
			emptyCard.BackgroundTransparency = 1
			emptyCard.ZIndex = 13
			emptyCard.Parent = HotbarFrame
			hotbarSlotsTrove:Add(emptyCard)
			UISkinHelper.ApplyInsetSkin(emptyCard, { sliceScale = 0.34 })

			local emptyLabel = Instance.new("TextLabel")
			emptyLabel.Name = "EmptyFilterLabel"
			emptyLabel.BackgroundTransparency = 1
			emptyLabel.Size = UDim2.new(1, -16, 1, 0)
			emptyLabel.Position = UDim2.fromOffset(8, 0)
			emptyLabel.Font = Enum.Font.GothamBold
			emptyLabel.TextSize = 12
			emptyLabel.TextColor3 = GW2.TextSecondary
			emptyLabel.TextWrapped = true
			emptyLabel.Text = if activeFilter == "Hybrids"
				then "Aucun hybride — ouvre le Labo pour greffer !"
				else "Aucun élément dans cette catégorie."
			emptyLabel.ZIndex = 14
			emptyLabel.Parent = emptyCard

			refreshSeedInfoCard(state)
			return
		end

		local separateTools = (activeFilter ~= "Tools") and (HotbarToolsFrame.Visible == true)
		for index, entry in ipairs(hotbarEntries) do
			local isPinnedTool = separateTools and entry.isTool
			local targetParent: Instance = if isPinnedTool then HotbarToolsFrame else HotbarFrame
			local cardWidth = if entry.isTool then TOOL_SLOT_WIDTH else SLOT_WIDTH

			-- Gabarit externe permettant la surélévation de -8 px sans gêner `UIListLayout`
			local slotHolder = Instance.new("Frame")
			slotHolder.Name = "SlotHolder_" .. tostring(index)
			slotHolder.LayoutOrder = index
			slotHolder.Size = UDim2.fromOffset(cardWidth, SLOT_HEIGHT + SELECTED_LIFT)
			slotHolder.BackgroundTransparency = 1
			slotHolder.ClipsDescendants = false
			slotHolder.ZIndex = 12
			slotHolder.Parent = targetParent
			hotbarSlotsTrove:Add(slotHolder)

			local slotBtn = Instance.new("TextButton")
			slotBtn.Name = "Slot_" .. tostring(index)
			slotBtn.Position = UDim2.fromOffset(0, SELECTED_LIFT)
			slotBtn.Size = UDim2.fromOffset(cardWidth, SLOT_HEIGHT)
			slotBtn.AutoButtonColor = false
			slotBtn.Text = ""
			slotBtn.Selectable = true
			slotBtn.ClipsDescendants = false
			slotBtn.ZIndex = 13
			slotBtn.Parent = slotHolder

			-- Portrait 3D plante (`48×48`) ou icône outil (`38×38`) centré au-dessus du bandeau prix
			if entry.isTool and entry.toolIconKey then
				UISkinHelper.CreateIcon("Tools", entry.toolIconKey, {
					name = "ToolIcon",
					size = UDim2.fromOffset(38, 38),
					position = UDim2.new(0.5, 0, 0, 12),
					anchorPoint = Vector2.new(0.5, 0),
					zIndex = 14,
					parent = slotBtn,
				})
			elseif entry.baseSpeciesId then
				UISkinHelper.CreateIcon("Portraits", entry.baseSpeciesId, {
					name = "PortraitIcon",
					size = UDim2.fromOffset(48, 48),
					position = UDim2.new(0.5, 0, 0, 6),
					anchorPoint = Vector2.new(0.5, 0),
					zIndex = 14,
					parent = slotBtn,
				})
			end

			-- Numéro de raccourci `1–9` discret en coin haut-gauche
			if index <= 9 then
				local keyBadge = Instance.new("TextLabel")
				keyBadge.Name = "KeyBadge"
				keyBadge.Position = UDim2.fromOffset(5, 5)
				keyBadge.Size = UDim2.fromOffset(15, 15)
				keyBadge.BackgroundColor3 = GW2.SlateDeep
				keyBadge.BackgroundTransparency = 0.16
				keyBadge.Font = Enum.Font.GothamBlack
				keyBadge.TextSize = 10
				keyBadge.TextColor3 = GW2.TextSecondary
				keyBadge.Text = tostring(index)
				keyBadge.ZIndex = 17
				keyBadge.Parent = slotBtn
				UIHelpers.addCorner(keyBadge, 4)
			end

			-- Marqueur discret Favori / Hybride sous la touche (sans emoji surchargé)
			if entry.isFavorite or entry.isCustom then
				local tagLbl = Instance.new("TextLabel")
				tagLbl.Name = "CustomTag"
				tagLbl.Position = UDim2.fromOffset(5, if index <= 9 then 22 else 5)
				tagLbl.Size = UDim2.fromOffset(15, 13)
				tagLbl.BackgroundColor3 = if entry.isFavorite then GW2.GoldBg else GW2.SlateDeep
				tagLbl.BackgroundTransparency = if entry.isFavorite then 0.08 else 0.18
				tagLbl.Font = Enum.Font.GothamBlack
				tagLbl.TextSize = 9
				tagLbl.TextColor3 = if entry.isFavorite then GW2.TextOnGold else GW2.CyanText
				tagLbl.Text = if entry.isFavorite then "★" else "H"
				tagLbl.ZIndex = 17
				tagLbl.Parent = slotBtn
				UIHelpers.addCorner(tagLbl, 4)
			end

			-- Badges discrets sur les plantes : Losange Rareté haut-droit + Rond Élément dessous (zéro collision)
			if not entry.isTool then
				UISkinHelper.CreateRarityDiamond(entry.rarity, {
					name = "RarityDiamond",
					size = UDim2.fromOffset(11, 11),
					anchorPoint = Vector2.new(1, 0),
					position = UDim2.new(1, -5, 0, 5),
					zIndex = 17,
					parent = slotBtn,
				})

				if entry.elementId ~= "" and entry.elementId ~= "Neutre" then
					UISkinHelper.CreateElementCircle(entry.elementId, {
						name = "ElemBadge",
						size = UDim2.fromOffset(16, 16),
						anchorPoint = Vector2.new(1, 0),
						position = UDim2.new(1, -4, 0, 20),
						zIndex = 17,
						parent = slotBtn,
					})
				end
			end

			-- Bandeau prix/action propre en bas de la carte (sans contour géant illisible)
			local priceBand = Instance.new("Frame")
			priceBand.Name = "PriceBand"
			priceBand.AnchorPoint = Vector2.new(0.5, 1)
			priceBand.Position = UDim2.new(0.5, 0, 1, -5)
			priceBand.Size = UDim2.new(1, -10, 0, 20)
			priceBand.BackgroundColor3 = GW2.SlateDeep
			priceBand.BackgroundTransparency = 0.14
			priceBand.BorderSizePixel = 0
			priceBand.ZIndex = 15
			priceBand.Parent = slotBtn
			UIHelpers.addCorner(priceBand, 5)

			local costLabel = Instance.new("TextLabel")
			costLabel.Name = "Cost"
			costLabel.BackgroundTransparency = 1
			costLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			costLabel.Position = UDim2.fromScale(0.5, 0.5)
			costLabel.Size = UDim2.new(1, -6, 1, 0)
			costLabel.Font = Enum.Font.GothamBlack
			costLabel.TextSize = 11
			costLabel.TextTruncate = Enum.TextTruncate.AtEnd
			costLabel.TextColor3 = GW2.TextPrimary
			costLabel.Text = entry.costText
			costLabel.ZIndex = 16
			costLabel.Parent = priceBand

			-- Surcouche non-bloquante de cooldown de pose (~0.8 s) synchronisée avec state.seedCooldowns
			local cooldownOverlay = Instance.new("Frame")
			cooldownOverlay.Name = "CooldownOverlay"
			cooldownOverlay.Size = UDim2.fromScale(1, 1)
			cooldownOverlay.BackgroundTransparency = 1
			cooldownOverlay.BorderSizePixel = 0
			cooldownOverlay.ClipsDescendants = true
			cooldownOverlay.Active = false
			cooldownOverlay.Visible = false
			cooldownOverlay.ZIndex = 18
			cooldownOverlay.Parent = slotBtn
			UIHelpers.addCorner(cooldownOverlay, 8)

			local cooldownTint = Instance.new("Frame")
			cooldownTint.Name = "CooldownTint"
			cooldownTint.AnchorPoint = Vector2.new(0, 1)
			cooldownTint.Position = UDim2.fromScale(0, 1)
			cooldownTint.Size = UDim2.fromScale(1, 0)
			cooldownTint.BackgroundColor3 = Color3.fromRGB(12, 22, 34)
			cooldownTint.BackgroundTransparency = 0.44
			cooldownTint.BorderSizePixel = 0
			cooldownTint.Active = false
			cooldownTint.ZIndex = 18
			cooldownTint.Parent = cooldownOverlay

			local cooldownBar = Instance.new("Frame")
			cooldownBar.Name = "CooldownBar"
			cooldownBar.AnchorPoint = Vector2.new(0, 1)
			cooldownBar.Position = UDim2.fromScale(0, 1)
			cooldownBar.Size = UDim2.fromOffset(0, 4)
			cooldownBar.BackgroundColor3 = GW2.CyanText
			cooldownBar.BorderSizePixel = 0
			cooldownBar.Active = false
			cooldownBar.ZIndex = 19
			cooldownBar.Parent = cooldownOverlay

			hotbarSlotsTrove:Connect(slotBtn.MouseButton1Click, function()
				AudioManager.PlayUI("Tab")
				selectHotbarSlot(index)
			end)

			hotbarSlotRefs[index] = {
				seedKey = entry.seedKey,
				holder = slotHolder,
				button = slotBtn,
				priceBand = priceBand,
				costLabel = costLabel,
				cooldownOverlay = cooldownOverlay,
				cooldownTint = cooldownTint,
				cooldownBar = cooldownBar,
			}
		end

		updateHotbarSelectionVisuals(state)
	end

	-- Création des 4 pilules de filtres compacts (`Slate` / `Gold` actif)
	for idx, def in ipairs(FILTER_DEFS) do
		local btn = Instance.new("TextButton")
		btn.Name = "Filter_" .. def.id
		btn.LayoutOrder = idx
		btn.Size = UDim2.fromOffset(def.width, 26)
		btn.AutoButtonColor = false
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 11
		btn.TextColor3 = GW2.TextPrimary
		btn.Text = def.label
		btn.Selectable = true
		btn.ZIndex = 12
		btn.Parent = HotbarFilterBar
		filterButtons[def.id] = btn

		rootTrove:Connect(btn.MouseButton1Click, function()
			if activeFilter == def.id then
				return
			end
			AudioManager.PlayUI("Tab")
			activeFilter = def.id
			refreshFilterButtonsVisuals()
			rebuildHotbarIfNeeded(ctx.GetState(), true)
		end)
	end
	refreshFilterButtonsVisuals()

	-- ========================================================================
	-- 5. RAFRAÎCHISSEMENT TOPBAR & HOOK TUTORIEL (ÉTAPE 30)
	-- ========================================================================

	local lastCashAmount: number? = nil
	local lastOrganPartsAmount: number? = nil
	local activeBadgePulseTweens: { [UIScale]: Tween } = {}
	local lastBadgePulseTime: { [UIScale]: number } = {}

	-- Pulse TweenService unifié sur un badge TopBar avec garde anti-double-pulse (orbes + refreshTopBar)
	local function pulseGainBadge(scaleObj: UIScale, peakScale: number, isStateSync: boolean?)
		local now = os.clock()
		if isStateSync == true then
			local lastAt = lastBadgePulseTime[scaleObj]
			if lastAt and (now - lastAt) < 0.24 then
				return
			end
		end
		lastBadgePulseTime[scaleObj] = now

		local prev = activeBadgePulseTweens[scaleObj]
		if prev then
			prev:Cancel()
			activeBadgePulseTweens[scaleObj] = nil
		end
		local clampedPeak = math.clamp(math.max(scaleObj.Scale, peakScale), 1.04, 1.50)
		scaleObj.Scale = clampedPeak
		local tw = TweenService:Create(
			scaleObj,
			TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		)
		activeBadgePulseTweens[scaleObj] = tw
		tw.Completed:Connect(function()
			if activeBadgePulseTweens[scaleObj] == tw then
				activeBadgePulseTweens[scaleObj] = nil
				scaleObj.Scale = 1
			end
		end)
		tw:Play()
	end

	-- Déclenche un pulse badge TopBar piloté par JuiceConfig (appelé à l'arrivée d'un orbe joueur)
	local function pulseBadge(kind: "Cash" | "Organ", customScale: number?)
		local profile = JuiceConfig.GetEffectiveProfile(nil, "Eleve")
		local targetPeak = if type(customScale) == "number"
			then customScale
			else (tonumber(profile.hudBadgePulseScale) or 1.26)
		local scaleObj = if kind == "Organ" then organPulseScale else cashPulseScale
		pulseGainBadge(scaleObj, targetPeak, false)
	end

	local function refreshJuiceBoostButtonStyle()
		local cam = Workspace.CurrentCamera
		local vpY = if cam then cam.ViewportSize.Y else 1080
		local isCompact = vpY > 0 and vpY < 450
		local pct = math.clamp(math.floor(lastJuiceGauge), 0, 100)
		local isReady = lastJuiceWaveActive and pct >= 100

		JuiceGaugeFill.Size = UDim2.fromScale(pct / 100, 1)

		local targetVariant: "Gold" | "Green" | "Slate" | "Muted"
		if isJuiceAimActive and isReady then
			targetVariant = "Gold"
			JuiceGaugeFill.BackgroundColor3 = GW2.GreenBg
			JuiceBoostLabel.TextColor3 = GW2.TextOnGold
			JuiceBoostOutline.Enabled = false
			JuiceBoostLabel.Text = if isCompact then "⚡ Vise\nplante" else "⚡ Choisis une plante !"
		elseif isReady then
			targetVariant = "Green"
			JuiceGaugeFill.BackgroundColor3 = GW2.GoldBg
			JuiceBoostLabel.TextColor3 = Color3.fromRGB(255, 248, 200)
			JuiceBoostOutline.Enabled = true
			JuiceBoostLabel.Text = if isCompact then "⚡ JUS\n100%" else "⚡ Coup de Jus PRÊT !"
		elseif lastJuiceWaveActive then
			targetVariant = "Slate"
			JuiceGaugeFill.BackgroundColor3 = GW2.GoldBg
			JuiceBoostLabel.TextColor3 = GW2.TextPrimary
			JuiceBoostOutline.Enabled = true
			JuiceBoostLabel.Text = if isCompact
				then string.format("⚡ Jus\n%d%%", pct)
				else string.format("⚡ Coup de Jus %d%%", pct)
		else
			targetVariant = "Muted"
			JuiceGaugeFill.BackgroundColor3 = GW2.SteelDark
			JuiceBoostLabel.TextColor3 = GW2.TextMuted
			JuiceBoostOutline.Enabled = false
			JuiceBoostLabel.Text = if isCompact
				then string.format("⚡ %d%%", pct)
				else string.format("⚡ Jus %d%% (En vague)", pct)
		end

		if targetVariant ~= lastJuiceBtnVariant then
			lastJuiceBtnVariant = targetVariant
			UISkinHelper.ApplyButtonSkin(JuiceBoostBtn, targetVariant, { sliceScale = 0.34 })
		end
	end

	local function refreshMovePlantButtonStyle()
		local cam = Workspace.CurrentCamera
		local vpY = if cam then cam.ViewportSize.Y else 1080
		local isCompact = vpY > 0 and vpY < 450
		local countTxt = tostring(math.max(1, lastFreeMovesRemaining))
		if isMoveModeActive then
			UISkinHelper.ApplyButtonSkin(MovePlantButton, "Gold", { sliceScale = 0.34 })
			MovePlantLabel.TextColor3 = GW2.TextOnGold
			MovePlantOutline.Enabled = false
			if isMoveModeHasSource then
				MovePlantLabel.Text = if isCompact then "Choisis\ncase" else "📍 Choisis une case libre"
			else
				MovePlantLabel.Text = if isCompact then "Annuler\ndépl." else "🔄 Annuler (clique plante)"
			end
		else
			UISkinHelper.ApplyButtonSkin(MovePlantButton, "Slate", { sliceScale = 0.34 })
			MovePlantLabel.TextColor3 = GW2.TextPrimary
			MovePlantOutline.Enabled = true
			MovePlantLabel.Text = if isCompact
				then string.format("Déplacer\n(%s gratuit)", countTxt)
				else string.format("🔄 Déplacer (%s gratuit)", countTxt)
		end
	end

	-- Cooldown de pose Hotbar (`state.seedCooldowns` comparé à `Workspace:GetServerTimeNow()`)
	local function syncHotbarCooldownVisuals()
		local nowServer = Workspace:GetServerTimeNow()
		local anyActive = false
		for seedKey, rec in pairs(activeCooldowns) do
			if rec.expiry <= nowServer then
				activeCooldowns[seedKey] = nil
			else
				anyActive = true
			end
		end

		for _, ref in pairs(hotbarSlotRefs) do
			local rec = activeCooldowns[ref.seedKey]
			if rec and rec.expiry > nowServer then
				local rem = rec.expiry - nowServer
				local ratio = math.clamp(rem / math.max(0.15, rec.duration), 0, 1)
				ref.cooldownOverlay.Visible = true
				ref.cooldownTint.Size = UDim2.fromScale(1, ratio)
				ref.cooldownBar.Size = UDim2.new(ratio, 0, 0, 4)
			else
				ref.cooldownOverlay.Visible = false
			end
		end

		return anyActive
	end

	local function ingestSeedCooldowns(state: any)
		if typeof(state) ~= "table" or typeof(state.seedCooldowns) ~= "table" then
			table.clear(activeCooldowns)
			syncHotbarCooldownVisuals()
			return
		end
		local nowServer = Workspace:GetServerTimeNow()
		local seenKeys: { [string]: boolean } = {}
		for seedKey, rawExpiry in pairs(state.seedCooldowns) do
			if type(seedKey) == "string" and type(rawExpiry) == "number" and rawExpiry > nowServer then
				seenKeys[seedKey] = true
				local existing = activeCooldowns[seedKey]
				if not existing or math.abs(existing.expiry - rawExpiry) > 0.05 then
					activeCooldowns[seedKey] = {
						expiry = rawExpiry,
						duration = math.clamp(rawExpiry - nowServer, 0.25, 10),
					}
				end
			end
		end
		for seedKey in pairs(activeCooldowns) do
			if not seenKeys[seedKey] then
				activeCooldowns[seedKey] = nil
			end
		end
		syncHotbarCooldownVisuals()
	end

	rootTrove:Connect(RunService.RenderStepped, function()
		if next(activeCooldowns) ~= nil then
			syncHotbarCooldownVisuals()
		end
	end)

	-- Mini-Boussole objectif : calcul du texte et auto-masquage strict anti-collision `800×360`
	local function getOwnPlantCount(state: any): number
		if typeof(state) == "table" and typeof(state.plantCount) == "number" then
			return math.max(0, math.floor(state.plantCount))
		end
		local plotId = if typeof(state) == "table" then state.plotId else nil
		if typeof(plotId) ~= "number" then
			return 0
		end
		local gw = Workspace:FindFirstChild("GameWorld")
		local plots = if gw then gw:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
		local plotModel = if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) else nil
		local pf = if plotModel then plotModel:FindFirstChild("Plants") else nil
		if not pf then
			return 0
		end
		return #pf:GetChildren()
	end

	local function hasVisibleGuiChild(containerName: string): boolean
		local container = ScreenGui:FindFirstChild(containerName)
		if not container then
			return false
		end
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				return true
			end
		end
		return false
	end

	local function isNamedOverlayVisible(frameName: string): boolean
		local inst = ScreenGui:FindFirstChild(frameName)
		return inst ~= nil and inst:IsA("GuiObject") and inst.Visible == true
	end

	local function shouldShowMiniCompass(): boolean
		if next(miniCompassSuppressReasons) ~= nil then
			return false
		end
		if ctx.IsAnyModalOpen() then
			return false
		end
		if ctx.IsTutorialActive and ctx.IsTutorialActive() then
			return false
		end
		if
			isNamedOverlayVisible("TutorialBanner")
			or isNamedOverlayVisible("BossBarFrame")
			or isNamedOverlayVisible("StealHudBanner")
		then
			return false
		end
		if hasVisibleGuiChild("BannerFrame") or hasVisibleGuiChild("ToastContainer") then
			return false
		end
		return true
	end

	local function updateMiniCompassVisibility()
		MiniCompass.Visible = shouldShowMiniCompass()
	end

	local function refreshMiniCompassText(state: any)
		local wave = math.max(0, math.floor(tonumber(state.wave or state.currentWave) or 0))
		local isWaveActive = (state.waveActive == true) or (state.inWave == true)
		local organParts = math.max(0, math.floor(tonumber(state.organParts) or 0))
		local cash = math.floor(tonumber(state.cash) or 0)
		local juiceGauge = math.clamp(math.floor(tonumber(state.juiceGauge) or 0), 0, 100)
		local plantCount = getOwnPlantCount(state)

		local brightText = Color3.fromRGB(234, 244, 255) -- #EAF4FF
		local goldHighlight = Color3.fromRGB(255, 232, 133) -- #FFE885
		local useGold = false

		if isWaveActive then
			if juiceGauge >= 100 then
				MiniCompassLabel.Text = "⚡ Coup de Jus 100 % prêt !"
				useGold = true
			elseif organParts >= 1 and cash >= 65 then
				MiniCompassLabel.Text = "⚙️ Vague en cours — Labo prêt après !"
				useGold = true
			else
				MiniCompassLabel.Text = string.format("⚔️ Défends ton jardin (Vague %d)", math.max(1, wave))
			end
		elseif plantCount == 0 then
			MiniCompassLabel.Text = "🌱 Pose une plante sur ta parcelle"
		elseif organParts >= 1 and cash >= 65 then
			MiniCompassLabel.Text = "⚙️ Ouvre le Labo (⚙️ prêt !)"
			useGold = true
		elseif wave == 0 then
			MiniCompassLabel.Text = "🚀 Lance la Vague 1 !"
			useGold = true
		elseif cash >= 50 then
			MiniCompassLabel.Text = string.format("🚀 Prépare & Lance la Vague %d", wave + 1)
			useGold = true
		else
			MiniCompassLabel.Text = string.format("🌿 Arrache des herbes ou prépare Vague %d", wave + 1)
		end
		MiniCompassLabel.TextColor3 = if useGold then goldHighlight else brightText
		updateMiniCompassVisibility()
	end

	-- Observe les bannières / toasts / barres Boss dans ScreenGui pour masquer MiniCompass immédiatement
	local watchedOverlays: { [Instance]: boolean } = {}
	local function watchOverlayInstance(inst: Instance)
		if watchedOverlays[inst] then
			return
		end
		if inst.Name == "TutorialBanner" or inst.Name == "BossBarFrame" or inst.Name == "StealHudBanner" then
			watchedOverlays[inst] = true
			if inst:IsA("GuiObject") then
				rootTrove:Connect(inst:GetPropertyChangedSignal("Visible"), updateMiniCompassVisibility)
			end
		elseif inst.Name == "BannerFrame" or inst.Name == "ToastContainer" then
			watchedOverlays[inst] = true
			rootTrove:Connect(inst.ChildAdded, updateMiniCompassVisibility)
			rootTrove:Connect(inst.ChildRemoved, updateMiniCompassVisibility)
		end
	end
	for _, existingChild in ipairs(ScreenGui:GetChildren()) do
		watchOverlayInstance(existingChild)
	end
	rootTrove:Connect(ScreenGui.ChildAdded, watchOverlayInstance)
	rootTrove:Connect(ScreenGui:GetAttributeChangedSignal("WaveBannerBottomY"), updateMiniCompassVisibility)
	rootTrove:Connect(ScreenGui:GetAttributeChangedSignal("BossBarBottomY"), updateMiniCompassVisibility)
	rootTrove:Connect(ScreenGui:GetAttributeChangedSignal("TutorialBannerBottomY"), updateMiniCompassVisibility)

	local function refreshTopBar(state: any)
		local cash = math.floor(tonumber(state.cash) or 0)
		local organParts = math.max(0, math.floor(tonumber(state.organParts) or 0))
		local rebirthCount = math.max(0, math.floor(tonumber(state.rebirthCount) or 0))
		local hp = math.max(0, math.floor(tonumber(state.houseHp) or 5))
		local maxHp = math.max(1, math.floor(tonumber(state.maxHouseHp) or 5))
		local wave = math.max(0, math.floor(tonumber(state.wave or state.currentWave) or 0))
		local isWaveActive = (state.waveActive == true) or (state.inWave == true)
		local isGameOver = (state.gameOver == true) or (hp <= 0)
		local badgePulsePeak = tonumber(JuiceConfig.GetEffectiveProfile(nil, "Eleve").hudBadgePulseScale) or 1.14

		if lastCashAmount ~= nil and cash > lastCashAmount then
			pulseGainBadge(cashPulseScale, badgePulsePeak, true)
		end
		lastCashAmount = cash

		if lastOrganPartsAmount ~= nil and organParts > lastOrganPartsAmount then
			pulseGainBadge(organPulseScale, badgePulsePeak, true)
		end
		lastOrganPartsAmount = organParts

		CashLabel.Text = UIHelpers.formatCash(cash)
		OrganPartsLabel.Text = tostring(organParts)

		-- Jauge verte proportionnelle `VIE JARDIN X/Y` (basculant ambre/rouge si critique)
		local hpRatio = math.clamp(hp / maxHp, 0, 1)
		HpFill.Size = UDim2.fromScale(hpRatio, 1)
		if hpRatio <= 0.25 then
			HpFill.BackgroundColor3 = GW2.RedBg
		elseif hpRatio <= 0.5 then
			HpFill.BackgroundColor3 = GW2.GoldBg
		else
			HpFill.BackgroundColor3 = GW2.GreenBg
		end
		HpLabel.Text = string.format("VIE JARDIN %d/%d", hp, maxHp)

		-- Onglet sombre emboîté `WaveBadge` : VAGUE X • R# • #plotId
		local waveParts: { string } = { string.format("VAGUE %d", wave) }
		if rebirthCount > 0 then
			table.insert(waveParts, string.format("R%d", rebirthCount))
		end
		if typeof(state.plotId) == "number" then
			table.insert(waveParts, "#" .. tostring(state.plotId))
		end
		WaveLabel.Text = table.concat(waveParts, " • ") .. formatActiveMutations(state)

		-- Pastille GW2 `LaboBadge` (`⚙️`) sur `MachineButton` dès `organParts >= 1`
		local hasOrganParts = organParts >= 1
		local canAffordGraft = hasOrganParts and cash >= 65
		LaboBadge.Visible = hasOrganParts
		LaboBadge.BackgroundColor3 = if canAffordGraft then GW2.GreenBg else GW2.GoldBg
		LaboBadgeText.TextColor3 = if canAffordGraft then GW2.TextPrimary else GW2.TextOnGold
		if canAffordGraft ~= lastLaboGoldState then
			lastLaboGoldState = canAffordGraft
			UISkinHelper.ApplySlotSkin(MachineButton, canAffordGraft, { sliceScale = 0.38 })
			MachineLabel.Text = if canAffordGraft then "Labo Prêt !" else "Labo"
			MachineLabel.TextColor3 = if canAffordGraft then GW2.TextOnGold else GW2.TextPrimary
			MachineLabelOutline.Enabled = not canAffordGraft
		end

		-- Bouton inter-vagues `Déplacer (1 gratuit)` visible hors vague si `freeMovesRemaining > 0`
		local freeMoves = math.max(0, math.floor(tonumber(state.freeMovesRemaining) or 0))
		lastFreeMovesRemaining = freeMoves
		local canShowMoveBtn = (not isWaveActive) and not isGameOver and (freeMoves > 0) and (currentTutorialStage >= 4)
		MovePlantButton.Visible = canShowMoveBtn
		if canShowMoveBtn then
			refreshMovePlantButtonStyle()
		end

		-- Pilule Coup de Jus 0–100 % (`JuiceBoostBtn`)
		local juiceVal = math.clamp(tonumber(state.juiceGauge) or 0, 0, 100)
		lastJuiceGauge = juiceVal
		lastJuiceWaveActive = isWaveActive and not isGameOver
		if not lastJuiceWaveActive or juiceVal < 100 then
			isJuiceAimActive = false
		end
		JuiceBoostBtn.Visible = (currentTutorialStage >= 4) or (juiceVal > 0)
		if JuiceBoostBtn.Visible then
			refreshJuiceBoostButtonStyle()
		end

		-- Cooldowns Hotbar + Mini-Boussole 1 ligne
		ingestSeedCooldowns(state)
		refreshMiniCompassText(state)

		-- Pastille rouge RetentionBadge + mise en valeur Or sur Bonus uniquement quand une récompense attend
		local retReady = if typeof(state.retention) == "table"
			then math.max(0, math.floor(tonumber((state.retention :: any).readyCount) or 0))
			else 0
		local hasRetentionReady = retReady > 0
		RetentionBadge.Visible = hasRetentionReady
		RetentionBadgeCount.Text = if retReady > 9 then "9+" else tostring(retReady)

		if hasRetentionReady ~= lastRetentionGoldState then
			lastRetentionGoldState = hasRetentionReady
			UISkinHelper.ApplySlotSkin(RetentionButton, hasRetentionReady, { sliceScale = 0.38 })
			RetentionLabel.TextColor3 = if hasRetentionReady then GW2.TextOnGold else GW2.TextPrimary
			RetentionLabelOutline.Enabled = not hasRetentionReady
		end

		-- Bouton StartWave riveté (`Green` / `Muted` / `Danger`)
		local targetWaveVariant: "Green" | "Muted" | "Danger"
		if isGameOver then
			StartWaveLabel.Text = "REJOUER"
			StartWaveLabel.TextColor3 = GW2.TextPrimary
			StartWaveOutline.Enabled = true
			startWaveIcon.Visible = false
			StartWaveButton.Active = true
			targetWaveVariant = "Danger"
		elseif isWaveActive then
			StartWaveLabel.Text = "EN COURS"
			StartWaveLabel.TextColor3 = GW2.TextSecondary
			StartWaveOutline.Enabled = false
			startWaveIcon.Visible = false
			StartWaveButton.Active = false
			targetWaveVariant = "Muted"
		else
			StartWaveLabel.Text = "LANCER VAGUE"
			StartWaveLabel.TextColor3 = GW2.TextPrimary
			StartWaveOutline.Enabled = true
			startWaveIcon.Visible = true
			StartWaveButton.Active = true
			targetWaveVariant = "Green"
		end
		if targetWaveVariant ~= lastStartWaveVariant then
			lastStartWaveVariant = targetWaveVariant
			UISkinHelper.ApplyButtonSkin(StartWaveButton, targetWaveVariant, { sliceScale = 0.36 })
		end

		-- Ligne Auto-Vague dans `MenuDrawer` (`Gold` quand actif, `Slate` disponible, `Muted` verrouillé)
		local bestWave = tonumber(state.bestWave) or 0
		local autoUnlocked = (state.autoWaveUnlocked == true) or (bestWave >= 3)
		local autoOn = state.autoWaveEnabled == true
		local targetAutoVariant: "Slate" | "Gold" | "Muted"
		if not autoUnlocked then
			AutoWaveRowLabel.Text = "Auto (V3)"
			targetAutoVariant = "Muted"
		elseif autoOn then
			AutoWaveRowLabel.Text = "Auto : ON"
			targetAutoVariant = "Gold"
		else
			AutoWaveRowLabel.Text = "Auto-Vague"
			targetAutoVariant = "Slate"
		end
		if targetAutoVariant ~= lastAutoWaveVariant then
			lastAutoWaveVariant = targetAutoVariant
			applyDrawerRowStyle(AutoWaveButton, AutoWaveRowLabel, AutoWaveRowOutline, targetAutoVariant)
		end
	end

	-- Hook progressif réservé au Tutoriel Étape 30 (stages 1..4+)
	local function setTutorialHudStage(stage: number)
		local normalized = math.floor(tonumber(stage) or 4)
		currentTutorialStage = normalized
		if normalized <= 2 then
			MachineButton.Visible = false
			ShopButton.Visible = false
			RetentionButton.Visible = false
			MenuButton.Visible = false
			closeMenuDrawer()
		elseif normalized == 3 then
			MachineButton.Visible = true
			ShopButton.Visible = false
			RetentionButton.Visible = false
			MenuButton.Visible = false
			closeMenuDrawer()
		else
			MachineButton.Visible = true
			ShopButton.Visible = true
			RetentionButton.Visible = true
			MenuButton.Visible = true
		end
		if normalized <= 3 then
			MovePlantButton.Visible = false
			JuiceBoostBtn.Visible = lastJuiceGauge > 0
		else
			local st = ctx.GetState()
			if typeof(st) == "table" then
				local isWaveActive = (st.waveActive == true) or (st.inWave == true)
				local hp = math.max(0, math.floor(tonumber(st.houseHp) or 5))
				local isGameOver = (st.gameOver == true) or (hp <= 0)
				local freeMoves = math.max(0, math.floor(tonumber(st.freeMovesRemaining) or 0))
				MovePlantButton.Visible = (not isWaveActive) and not isGameOver and (freeMoves > 0)
				if MovePlantButton.Visible then
					refreshMovePlantButtonStyle()
				end
				JuiceBoostBtn.Visible = true
				refreshJuiceBoostButtonStyle()
			end
		end
		updateMiniCompassVisibility()
	end

	-- Mise à l'échelle responsive mobile-first sur petits écrans (ex. iPhone 667×375)
	local responsiveScales: { UIScale } = {}
	for _, hudPart in ipairs({
		TopBar,
		WaveBadge,
		MiniCompass,
		LeftNavColumn,
		LeftActionColumn,
		MenuButton,
		MenuDrawer,
		HotbarWrapper,
		HotbarFilterBar,
		SeedInfoCard,
	}) do
		local sc = Instance.new("UIScale")
		sc.Name = "ResponsiveScale"
		sc.Scale = 1
		sc.Parent = hudPart
		table.insert(responsiveScales, sc)
	end

	local function applyResponsiveHudScale()
		local cam = Workspace.CurrentCamera
		local vpY = if cam then cam.ViewportSize.Y else 1080
		local scale = if vpY < 450 then 0.72 elseif vpY < 640 then 0.86 else 1
		currentHudScale = scale
		for _, sc in ipairs(responsiveScales) do
			sc.Scale = scale
		end
		-- Emboîte `WaveBadge` juste sous la bordure inférieure de `TopBar` quelle que soit l'échelle
		WaveBadge.Position = UDim2.new(0.5, 0, 0, 10 + math.round(52 * scale))
		-- Emboîte `MiniCompass` (26 px) juste sous `WaveBadge`
		MiniCompass.Position = UDim2.new(0.5, 0, 0, 10 + math.round(80 * scale))
		-- Sur mobile compact (vpY < 450) : ancre LeftNavColumn en haut-gauche (10,10) et place Move/Juice
		-- dans LeftActionColumn en (64,10) pour libérer totalement le DynamicThumbstick bas-gauche.
		if vpY < 450 then
			leftNavLayout.Padding = UDim.new(0, 6)
			LeftNavColumn.AnchorPoint = Vector2.new(0, 0)
			LeftNavColumn.Position = UDim2.fromOffset(10, 10)
			LeftActionColumn.Visible = true
			LeftActionColumn.Position = UDim2.fromOffset(64, 10)
			MovePlantButton.Parent = LeftActionColumn
			JuiceBoostBtn.Parent = LeftActionColumn
			MovePlantButton.Size = UDim2.fromOffset(66, 44)
			JuiceBoostBtn.Size = UDim2.fromOffset(66, 44)
		else
			leftNavLayout.Padding = UDim.new(0, 10)
			LeftNavColumn.AnchorPoint = Vector2.new(0, 0.5)
			LeftNavColumn.Position = UDim2.new(0, 12, 0.38, 0)
			LeftActionColumn.Visible = false
			MovePlantButton.Parent = LeftNavColumn
			JuiceBoostBtn.Parent = LeftNavColumn
			MovePlantButton.Size = UDim2.fromOffset(138, 36)
			JuiceBoostBtn.Size = UDim2.fromOffset(138, 40)
		end
		refreshMovePlantButtonStyle()
		refreshJuiceBoostButtonStyle()
		-- Aligne `MenuDrawer` juste sous `MenuButton` (`50×50` à `Y = 12`) avec hauteur calculée anti-débordement
		MenuDrawer.Position = UDim2.new(1, -12, 0, 12 + math.round(56 * scale))
		local compactRow = vpY < 450
		local rowHeight = if compactRow then 32 else 38
		local rowGap = if compactRow then 4 else 6
		drawerLayout.Padding = UDim.new(0, rowGap)
		for _, rowBtn in ipairs(drawerRowButtons) do
			rowBtn.Size = UDim2.new(1, 0, 0, rowHeight)
		end
		local rowCount = #drawerRowButtons
		local neededHeight = 20 + rowCount * rowHeight + math.max(0, rowCount - 1) * rowGap
		local maxDrawerHeight = math.max(150, math.floor((vpY - 84) / scale))
		MenuDrawer.Size = UDim2.fromOffset(192, math.min(neededHeight, maxDrawerHeight))
		updateHotbarContainerLayout()
		updateBottomPositions()
	end

	applyResponsiveHudScale()
	local camRef = Workspace.CurrentCamera
	if camRef then
		rootTrove:Connect(camRef:GetPropertyChangedSignal("ViewportSize"), applyResponsiveHudScale)
	end

	-- Préchargement discret en arrière-plan des PNG RGBA pour affichage immédiat sans clignotement
	task.spawn(function()
		local allIds = if UIThemeAssets and UIThemeAssets.GetAllAssetIds then UIThemeAssets.GetAllAssetIds() else {}
		if #allIds == 0 then
			return
		end
		local preloadHolder = Instance.new("Folder")
		local labels: { Instance } = {}
		for _, id in ipairs(allIds) do
			local img = Instance.new("ImageLabel")
			img.Image = id
			img.Parent = preloadHolder
			table.insert(labels, img)
		end
		pcall(function()
			ContentProvider:PreloadAsync(labels)
		end)
		preloadHolder:Destroy()
	end)

	-- Par défaut hors tutoriel : tous les accès HUD sont visibles
	setTutorialHudStage(currentTutorialStage)

	return {
		TopBar = TopBar,
		HpBadge = HpBadge,
		QuestsBadge = QuestsBadge,
		RetentionBadge = RetentionBadge,
		LaboBadge = LaboBadge,
		MiniCompass = MiniCompass,
		MovePlantButton = MovePlantButton,
		JuiceBoostBtn = JuiceBoostBtn,
		StartWaveButton = StartWaveButton,
		MachineButton = MachineButton,
		AutoWaveButton = AutoWaveButton,
		MenuButton = MenuButton,
		MenuDrawer = MenuDrawer,
		SeedInfoCard = SeedInfoCard,
		RefreshTopBar = refreshTopBar,
		PulseBadge = pulseBadge,
		RebuildHotbarIfNeeded = function(state: any, forceRebuild: boolean?)
			rebuildHotbarIfNeeded(state, forceRebuild)
			ingestSeedCooldowns(state)
		end,
		RefreshSeedInfoCard = function(state: any)
			refreshSeedInfoCard(state)
			updateMiniCompassVisibility()
		end,
		SelectHotbarSlot = selectHotbarSlot,
		GetSelectedSeedKey = function(): string?
			return selectedSeedKey
		end,
		GetHotbarButtonBySeedKey = function(seedKey: string): GuiObject?
			for idx, entry in ipairs(hotbarEntries) do
				if entry.seedKey == seedKey then
					local ref = hotbarSlotRefs[idx]
					return if ref then ref.button else nil
				end
			end
			return nil
		end,
		GetFirstHybridSeedKey = function(): string?
			for _, entry in ipairs(hotbarEntries) do
				if entry.isCustom then
					return entry.seedKey
				end
			end
			return nil
		end,
		SetTutorialHudStage = setTutorialHudStage,
		SetSettingsAttention = setSettingsAttention,
		SetMiniCompassSuppressed = function(reason: string, flag: boolean)
			if type(reason) ~= "string" or reason == "" then
				return
			end
			if flag then
				miniCompassSuppressReasons[reason] = true
			else
				miniCompassSuppressReasons[reason] = nil
			end
			updateMiniCompassVisibility()
		end,
		IsMiniCompassVisible = function(): boolean
			return MiniCompass.Visible
		end,
		SetMoveModeState = function(active: boolean, hasSource: boolean)
			isMoveModeActive = active == true
			isMoveModeHasSource = hasSource == true
			refreshMovePlantButtonStyle()
		end,
		SetJuiceAimState = function(active: boolean)
			isJuiceAimActive = active == true
			refreshJuiceBoostButtonStyle()
		end,
		CloseMenuDrawer = closeMenuDrawer,
		IsMenuDrawerOpen = function(): boolean
			return isMenuDrawerOpen
		end,
		OnMenuDrawerToggled = function(listener: (isOpen: boolean) -> ()): () -> ()
			table.insert(menuToggleListeners, listener)
			local disconnected = false
			return function()
				if disconnected then
					return
				end
				disconnected = true
				local idx = table.find(menuToggleListeners, listener)
				if idx then
					table.remove(menuToggleListeners, idx)
				end
			end
		end,
		Destroy = function()
			for _, tw in pairs(activeBadgePulseTweens) do
				tw:Cancel()
			end
			table.clear(activeBadgePulseTweens)
			table.clear(lastBadgePulseTime)
			cashPulseScale.Scale = 1
			organPulseScale.Scale = 1
			table.clear(menuToggleListeners)
			table.clear(trackedSkinnedTextButtons)
			table.clear(hotbarSlotRefs)
			rootTrove:Clean()
		end,
	}
end

return HudLayoutController
