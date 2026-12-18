--!strict
--[[
	================================================================================
	UIThemeAssets.luau — Registre Central des Assets UI PNG RGBA (Étape 28)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les 44 `rbxassetid://` PNG RGBA uploadés sur Roblox Open Cloud
	    (cadres/boutons 9-slice, socle holo, 6 icônes d'organes, 4 éléments,
	    6 portraits 3D v4, 11 icônes outils/ressources/HUD, 8 bannières de thèmes).
	  - Fournit l'interrupteur maître débranchable `UIThemeAssets.USE_SKIN_ASSETS` :
	    * `true`  : affiche l'habillage PNG RGBA définitif via `UISkinHelper`.
	    * `false` : bascule instantanément sur un fallback plat propre (couleurs
	      `UIHelpers`, `UICorner`, `UIStroke`) sans casser la logique gameplay.
	  - Contient les métadonnées exactes `SliceCenter` / `SliceScale` pour chaque
	    asset 9-slice ainsi que les couleurs & libellés de secours.
	================================================================================
]]

export type FrameSkinSpec = {
	id: string,
	isNineSlice: boolean,
	sliceCenter: Rect,
	sliceScale: number,
	fallbackColor: Color3,
	fallbackStroke: Color3,
	fallbackCorner: number,
}

export type IconSkinSpec = {
	id: string,
	fallbackText: string,
	fallbackColor: Color3,
}

export type ThemeBannerSpec = {
	id: string,
	label: string,
	sliceCenter: Rect,
	sliceScale: number,
	fallbackColor: Color3,
	fallbackStroke: Color3,
	textColor: Color3,
	versionTag: string,
}

type ToggleListener = (enabled: boolean) -> ()

local UIThemeAssets = {}

-- Interrupteur maître débranchable : passer à `false` retire tout l'habillage PNG
UIThemeAssets.USE_SKIN_ASSETS = true

-- Listeners notifiés quand `SetSkinEnabled` est appelé (utilisé par UISkinHelper.RefreshAll)
local _toggleListeners: { ToggleListener } = {}

-- Palette officielle « GW2 Moderne 2026 » (acier-menthe riveté + ardoise mat profond — ZÉRO fond blanc !)
UIThemeAssets.GW2_COLORS = {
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

-- Alias de compatibilité ascendante (remappé sur la palette sombre ardoise GW2 : zéro fond blanc)
UIThemeAssets.POP_COLORS = {
	SurfaceWhite = UIThemeAssets.GW2_COLORS.SlatePanel,
	SurfaceSky = UIThemeAssets.GW2_COLORS.SlateDeep,
	InkDark = UIThemeAssets.GW2_COLORS.TextPrimary,
	InkBody = UIThemeAssets.GW2_COLORS.TextSecondary,
	InkMuted = UIThemeAssets.GW2_COLORS.TextMuted,
	BorderBlue = UIThemeAssets.GW2_COLORS.SteelMid,
	BorderSoft = UIThemeAssets.GW2_COLORS.SteelDark,
	GoldText = UIThemeAssets.GW2_COLORS.GoldText,
	GreenText = UIThemeAssets.GW2_COLORS.GreenText,
	RedText = UIThemeAssets.GW2_COLORS.RedText,
	PurpleText = UIThemeAssets.GW2_COLORS.CyanText,
}

-- Alias pratiques pour accepter aussi bien les clés anglaises internes (Hotbar/GameConfig) que françaises
local KEY_ALIASES: { [string]: { [string]: string } } = {
	Tools = {
		Fertilizer = "Engrais",
		WateringCan = "Arrosoir",
		Shovel = "Pelle",
		Inspect = "Inspecter",
	},
	Organs = {
		Arms = "Limbs",
		Roots = "Base",
	},
	Hud = {
		Shop = "Boutique",
		Vies = "Heart",
		Life = "Heart",
		Quests = "Quetes",
		Leaderboard = "Top",
		Arena = "Arene",
		StealArena = "Arene",
		Weeds = "Herbes",
		Garden = "Jardin",
		Parametres = "Settings",
	},
	Frames = {
		Panel = "PanelDarkTech",
		PanelSteel = "PanelDarkTech",
		PanelPopWhite = "PanelDarkTech",
		Inset = "PanelInset",
		Header = "HeaderMetal",
		HeaderGold = "HeaderMetal",
		HeaderBlue = "HeaderMetal",
		HeaderSlate = "HeaderMetal",
		Slot = "SlotDefault",
		SlotSlate = "SlotDefault",
		SlotActive = "SlotActiveGlow",
		SlotGold = "SlotActiveGlow",
		Green = "BtnGreen",
		Slate = "BtnSlate",
		Blue = "BtnSlate",
		Purple = "BtnSlate",
		Gold = "BtnGold",
		Red = "BtnRed",
		RedClose = "BtnRedClose",
		Close = "BtnRedClose",
		Wood = "WoodPlank",
		Sun = "Sunburst",
		Leaf = "LeafSprig",
		Holo = "HoloPedestal",
	},
}

-- ============================================================================
-- LOT 1 : Cadres, Boutons 9-Slice & Décors « GW2 Moderne 2026 » (14 PNG RGBA)
-- ============================================================================
UIThemeAssets.Frames = {
	PanelDarkTech = {
		id = "rbxassetid://81902041662147", -- @ASSET:Panel_GW2_Steel
		isNineSlice = true,
		sliceCenter = Rect.new(56, 56, 200, 200),
		sliceScale = 0.55,
		fallbackColor = Color3.fromRGB(28, 43, 59),
		fallbackStroke = Color3.fromRGB(154, 178, 190),
		fallbackCorner = 12,
	},
	PanelInset = {
		id = "rbxassetid://87975025527600", -- @ASSET:Panel_GW2_Inset
		isNineSlice = true,
		sliceCenter = Rect.new(36, 36, 220, 220),
		sliceScale = 0.50,
		fallbackColor = Color3.fromRGB(22, 34, 48),
		fallbackStroke = Color3.fromRGB(84, 108, 124),
		fallbackCorner = 10,
	},
	HeaderMetal = {
		id = "rbxassetid://94499022985014", -- @ASSET:Header_GW2_Slate
		isNineSlice = true,
		sliceCenter = Rect.new(64, 34, 448, 94),
		sliceScale = 0.45,
		fallbackColor = Color3.fromRGB(34, 52, 70),
		fallbackStroke = Color3.fromRGB(166, 188, 198),
		fallbackCorner = 10,
	},
	HeaderBlue = {
		id = "rbxassetid://94499022985014", -- @ASSET:Header_GW2_Slate
		isNineSlice = true,
		sliceCenter = Rect.new(64, 34, 448, 94),
		sliceScale = 0.45,
		fallbackColor = Color3.fromRGB(34, 52, 70),
		fallbackStroke = Color3.fromRGB(166, 188, 198),
		fallbackCorner = 10,
	},
	SlotDefault = {
		id = "rbxassetid://138942570073703", -- @ASSET:Slot_GW2_Slate
		isNineSlice = true,
		sliceCenter = Rect.new(44, 44, 212, 212),
		sliceScale = 0.42,
		fallbackColor = Color3.fromRGB(48, 68, 90),
		fallbackStroke = Color3.fromRGB(132, 156, 170),
		fallbackCorner = 10,
	},
	SlotActiveGlow = {
		id = "rbxassetid://120826201382403", -- @ASSET:Slot_GW2_Gold
		isNineSlice = true,
		sliceCenter = Rect.new(44, 44, 212, 212),
		sliceScale = 0.42,
		fallbackColor = Color3.fromRGB(252, 212, 78),
		fallbackStroke = Color3.fromRGB(152, 92, 10),
		fallbackCorner = 10,
	},
	BtnGreen = {
		id = "rbxassetid://139906214688772", -- @ASSET:Btn_GW2_Green
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(68, 186, 76),
		fallbackStroke = Color3.fromRGB(24, 68, 28),
		fallbackCorner = 10,
	},
	BtnSlate = {
		id = "rbxassetid://118500956063391", -- @ASSET:Btn_GW2_Slate
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(54, 76, 100),
		fallbackStroke = Color3.fromRGB(134, 158, 172),
		fallbackCorner = 10,
	},
	BtnBlue = {
		id = "rbxassetid://118500956063391", -- @ASSET:Btn_GW2_Slate (unifié sans arc-en-ciel)
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(54, 76, 100),
		fallbackStroke = Color3.fromRGB(134, 158, 172),
		fallbackCorner = 10,
	},
	BtnPurple = {
		id = "rbxassetid://118500956063391", -- @ASSET:Btn_GW2_Slate (unifié sans arc-en-ciel)
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(54, 76, 100),
		fallbackStroke = Color3.fromRGB(134, 158, 172),
		fallbackCorner = 10,
	},
	BtnGold = {
		id = "rbxassetid://90164914606194", -- @ASSET:Btn_GW2_Gold
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(252, 210, 74),
		fallbackStroke = Color3.fromRGB(136, 80, 10),
		fallbackCorner = 10,
	},
	BtnRed = {
		id = "rbxassetid://77069174822280", -- @ASSET:Btn_GW2_Red
		isNineSlice = true,
		sliceCenter = Rect.new(54, 34, 458, 94),
		sliceScale = 0.40,
		fallbackColor = Color3.fromRGB(196, 62, 66),
		fallbackStroke = Color3.fromRGB(84, 22, 26),
		fallbackCorner = 10,
	},
	BtnRedClose = {
		id = "rbxassetid://94999430665325", -- @ASSET:Btn_GW2_Close
		isNineSlice = false,
		sliceCenter = Rect.new(0, 0, 0, 0),
		sliceScale = 1,
		fallbackColor = Color3.fromRGB(196, 58, 62),
		fallbackStroke = Color3.fromRGB(154, 178, 190),
		fallbackCorner = 8,
	},
	WoodPlank = {
		id = "rbxassetid://108017387170249", -- @ASSET:WoodPlank_GW2
		isNineSlice = true,
		sliceCenter = Rect.new(56, 30, 456, 82),
		sliceScale = 0.45,
		fallbackColor = Color3.fromRGB(184, 130, 76),
		fallbackStroke = Color3.fromRGB(68, 38, 16),
		fallbackCorner = 8,
	},
	Sunburst = {
		id = "rbxassetid://135691713672097", -- @ASSET:Sunburst_GW2
		isNineSlice = false,
		sliceCenter = Rect.new(0, 0, 0, 0),
		sliceScale = 1,
		fallbackColor = Color3.fromRGB(32, 48, 66),
		fallbackStroke = Color3.fromRGB(84, 108, 124),
		fallbackCorner = 8,
	},
	LeafSprig = {
		id = "rbxassetid://121133831736650", -- @ASSET:LeafSprig_GW2
		isNineSlice = false,
		sliceCenter = Rect.new(0, 0, 0, 0),
		sliceScale = 1,
		fallbackColor = Color3.fromRGB(92, 202, 74),
		fallbackStroke = Color3.fromRGB(24, 58, 24),
		fallbackCorner = 999,
	},
	HoloPedestal = {
		id = "rbxassetid://119596512586822", -- @ASSET:HoloPedestal_GW2
		isNineSlice = false,
		sliceCenter = Rect.new(0, 0, 0, 0),
		sliceScale = 1,
		fallbackColor = Color3.fromRGB(72, 224, 204),
		fallbackStroke = Color3.fromRGB(142, 252, 236),
		fallbackCorner = 999,
	},
} :: { [string]: FrameSkinSpec }

-- ============================================================================
-- LOT 2 : 6 Icônes d'Organes du Labo Radial (6 PNG RGBA 256x256)
-- ============================================================================
UIThemeAssets.Organs = {
	Hat = {
		id = "rbxassetid://75147537111830", -- @ASSET:Icon_Organ_Hat
		fallbackText = "HAT",
		fallbackColor = Color3.fromRGB(255, 208, 64),
	},
	Head = {
		id = "rbxassetid://120098939017621", -- @ASSET:Icon_Organ_Head
		fallbackText = "HEAD",
		fallbackColor = Color3.fromRGB(255, 126, 178),
	},
	Stem = {
		id = "rbxassetid://131570699429988", -- @ASSET:Icon_Organ_Stem
		fallbackText = "STEM",
		fallbackColor = Color3.fromRGB(84, 214, 108),
	},
	Limbs = {
		id = "rbxassetid://109512276991510", -- @ASSET:Icon_Organ_Limbs
		fallbackText = "ARMS",
		fallbackColor = Color3.fromRGB(92, 208, 245),
	},
	Core = {
		id = "rbxassetid://110106708735281", -- @ASSET:Icon_Organ_Core
		fallbackText = "CORE",
		fallbackColor = Color3.fromRGB(235, 86, 212),
	},
	Base = {
		id = "rbxassetid://91724913178881", -- @ASSET:Icon_Organ_Base
		fallbackText = "ROOTS",
		fallbackColor = Color3.fromRGB(186, 148, 96),
	},
} :: { [string]: IconSkinSpec }

-- ============================================================================
-- LOT 2 BIS : 4 Icônes d'Éléments (4 PNG RGBA 256x256)
-- ============================================================================
UIThemeAssets.Elements = {
	Feu = {
		id = "rbxassetid://120824582627872", -- @ASSET:Icon_Elem_Feu
		fallbackText = "FEU",
		fallbackColor = Color3.fromRGB(248, 136, 44),
	},
	Gel = {
		id = "rbxassetid://113893994579551", -- @ASSET:Icon_Elem_Gel
		fallbackText = "GEL",
		fallbackColor = Color3.fromRGB(96, 224, 255),
	},
	Acide = {
		id = "rbxassetid://75091816277035", -- @ASSET:Icon_Elem_Acide
		fallbackText = "ACIDE",
		fallbackColor = Color3.fromRGB(145, 242, 74),
	},
	Brainrot = {
		id = "rbxassetid://74062454772061", -- @ASSET:Icon_Elem_Brainrot
		fallbackText = "BRAIN",
		fallbackColor = Color3.fromRGB(184, 88, 255),
	},
} :: { [string]: IconSkinSpec }

-- ============================================================================
-- LOT 3A : Portraits 3D Blender v4 des 6 Espèces (6 PNG RGBA 256x256)
-- ============================================================================
UIThemeAssets.Portraits = {
	TournesolSkibidi = {
		id = "rbxassetid://77437173580994", -- @ASSET:Portrait_TournesolSkibidi_M3A
		fallbackText = "SOL",
		fallbackColor = Color3.fromRGB(255, 215, 65),
	},
	PistoSigma = {
		id = "rbxassetid://115371004869812", -- @ASSET:Portrait_PistoSigma_M3A
		fallbackText = "PISTO",
		fallbackColor = Color3.fromRGB(90, 235, 92),
	},
	NoixGigaChad = {
		id = "rbxassetid://108795978144097", -- @ASSET:Portrait_NoixGigaChad_M3A
		fallbackText = "NOIX",
		fallbackColor = Color3.fromRGB(206, 152, 92),
	},
	CactusTungTung = {
		id = "rbxassetid://84410967666274", -- @ASSET:Portrait_CactusTungTung_M3A
		fallbackText = "CACT",
		fallbackColor = Color3.fromRGB(72, 208, 134),
	},
	ChampiAcide = {
		id = "rbxassetid://115951649283222", -- @ASSET:Portrait_ChampiAcide_M3A
		fallbackText = "CHMP",
		fallbackColor = Color3.fromRGB(154, 242, 78),
	},
	BombaBrainrot = {
		id = "rbxassetid://129664696904948", -- @ASSET:Portrait_BombaBrainrot_M3A
		fallbackText = "BOMB",
		fallbackColor = Color3.fromRGB(242, 92, 68),
	},
	-- Pilote M1 (Expansion V1) : portraits 512x512 vérifiés Open Cloud (M3A)
	MentheChill = {
		id = "rbxassetid://83877083384840", -- @ASSET:Portrait_MentheChill_M3A
		fallbackText = "MENTH",
		fallbackColor = Color3.fromRGB(106, 230, 255),
	},
	ZombieInfirmier = {
		id = "rbxassetid://88386285375589", -- @ASSET:Portrait_ZombieInfirmier_M4B
		fallbackText = "MED",
		fallbackColor = Color3.fromRGB(75, 255, 154),
	},
	Paniquille = {
		id = "rbxassetid://103312893129691", -- @ASSET:Portrait_Paniquille_M5
		fallbackText = "PANIQ",
		fallbackColor = Color3.fromRGB(78, 209, 68),
	},
	-- Lot 1 M2 (Expansion V1) : portraits 512x512 vérifiés Open Cloud (M3A)
	AloeDocteur = {
		id = "rbxassetid://88646387718407", -- @ASSET:Portrait_AloeDocteur_M3A
		fallbackText = "ALOE",
		fallbackColor = Color3.fromRGB(95, 227, 161),
	},
	PimentTurbo = {
		id = "rbxassetid://114175031331718", -- @ASSET:Portrait_PimentTurbo_M3A
		fallbackText = "PIMENT",
		fallbackColor = Color3.fromRGB(255, 62, 46),
	},
	TrefleStonks = {
		id = "rbxassetid://113558730684362", -- @ASSET:Portrait_TrefleStonks_M3A
		fallbackText = "STONKS",
		fallbackColor = Color3.fromRGB(32, 201, 106),
	},
	BambouSniper = {
		id = "rbxassetid://122501612728024", -- @ASSET:Portrait_BambouSniper_M3A
		fallbackText = "SNIPER",
		fallbackColor = Color3.fromRGB(72, 184, 92),
	},
	ZombieBasique = {
		id = "rbxassetid://102909840945842", -- @ASSET:Portrait_ZombieBasique_M4A
		fallbackText = "ZOMB",
		fallbackColor = Color3.fromRGB(110, 148, 86),
	},
	ZombieCone = {
		id = "rbxassetid://80370839781597", -- @ASSET:Portrait_ZombieCone_M4A
		fallbackText = "CONE",
		fallbackColor = Color3.fromRGB(245, 145, 45),
	},
	ZombieConeTriple = {
		id = "rbxassetid://80577100489625", -- @ASSET:Portrait_ZombieConeTriple_M4A
		fallbackText = "CONEx3",
		fallbackColor = Color3.fromRGB(245, 118, 32),
	},
	ZombieBouclier = {
		id = "rbxassetid://99110342956541", -- @ASSET:Portrait_ZombieBouclier_M4A
		fallbackText = "RIOT",
		fallbackColor = Color3.fromRGB(72, 168, 224),
	},
	ZombieSprinter = {
		id = "rbxassetid://98870031056193", -- @ASSET:Portrait_ZombieSprinter_M4A
		fallbackText = "SPRINT",
		fallbackColor = Color3.fromRGB(224, 52, 56),
	},
	ZombieVRGlitch = {
		id = "rbxassetid://114440836131215", -- @ASSET:Portrait_ZombieVRGlitch_M4A
		fallbackText = "VR",
		fallbackColor = Color3.fromRGB(48, 224, 240),
	},
	ZombieInvoqueur = {
		id = "rbxassetid://71087299917009", -- @ASSET:Portrait_ZombieInvoqueur_M4A
		fallbackText = "MAGE",
		fallbackColor = Color3.fromRGB(142, 72, 212),
	},
	ZombieTresor = {
		id = "rbxassetid://108592258966602", -- @ASSET:Portrait_ZombieTresor_M4A
		fallbackText = "TRESOR",
		fallbackColor = Color3.fromRGB(245, 192, 42),
	},
	ZombieMini = {
		id = "rbxassetid://124732262757572", -- @ASSET:Portrait_ZombieMini_M4A
		fallbackText = "MINI",
		fallbackColor = Color3.fromRGB(128, 72, 224),
	},
	ZombieBoss = {
		id = "rbxassetid://79211378142602", -- @ASSET:Portrait_ZombieBoss_M4A
		fallbackText = "BOSS",
		fallbackColor = Color3.fromRGB(186, 48, 62),
	},
	ZombieCatapulte = {
		id = "rbxassetid://123872970345836", -- @ASSET:Portrait_ZombieCatapulte_M4A
		fallbackText = "PIZZA",
		fallbackColor = Color3.fromRGB(232, 54, 54),
	},
	ZombieParkour = {
		id = "rbxassetid://83792017186714", -- @ASSET:Portrait_ZombieParkour_M4A
		fallbackText = "PARKR",
		fallbackColor = Color3.fromRGB(255, 228, 46),
	},
	PitiePousse = {
		id = "rbxassetid://101357229316987", -- @ASSET:Portrait_PitiePousse_M5
		fallbackText = "PITIE",
		fallbackColor = Color3.fromRGB(109, 230, 156),
	},
	RonflHerbe = {
		id = "rbxassetid://131015094995530", -- @ASSET:Portrait_RonflHerbe_M5
		fallbackText = "RONFL",
		fallbackColor = Color3.fromRGB(116, 184, 110),
	},
	-- Lot 2 M3 (Expansion V1) : 15 portraits 512x512 vérifiés Open Cloud
	OignonPleureur = {
		id = "rbxassetid://103867043695103", -- @ASSET:Portrait_OignonPleureur_v5
		fallbackText = "OIGN",
		fallbackColor = Color3.fromRGB(228, 174, 245),
	},
	DioneeCroqueuse = {
		id = "rbxassetid://136101300059969", -- @ASSET:Portrait_DioneeCroqueuse_v5
		fallbackText = "DION",
		fallbackColor = Color3.fromRGB(235, 68, 128),
	},
	CitrouilleBunker = {
		id = "rbxassetid://96878494382592", -- @ASSET:Portrait_CitrouilleBunker_v5
		fallbackText = "CITR",
		fallbackColor = Color3.fromRGB(246, 134, 42),
	},
	OrchideeAimant = {
		id = "rbxassetid://73291863137303", -- @ASSET:Portrait_OrchideeAimant_v5
		fallbackText = "ORCH",
		fallbackColor = Color3.fromRGB(238, 72, 178),
	},
	MaisPopcorn = {
		id = "rbxassetid://103405804752606", -- @ASSET:Portrait_MaisPopcorn_v5
		fallbackText = "MAIS",
		fallbackColor = Color3.fromRGB(255, 206, 52),
	},
	ZombieBelier = {
		id = "rbxassetid://95257721836454", -- @ASSET:Portrait_ZombieBelier_M4B
		fallbackText = "BELIR",
		fallbackColor = Color3.fromRGB(115, 206, 255),
	},
	ZombieChefMetal = {
		id = "rbxassetid://135285429346180", -- @ASSET:Portrait_ZombieChefMetal_M4B
		fallbackText = "CHEF",
		fallbackColor = Color3.fromRGB(184, 198, 214),
	},
	ZombieBarilTox = {
		id = "rbxassetid://73099854127493", -- @ASSET:Portrait_ZombieBarilTox_M4B
		fallbackText = "BARIL",
		fallbackColor = Color3.fromRGB(154, 245, 58),
	},
	ZombieCryo = {
		id = "rbxassetid://132833508867832", -- @ASSET:Portrait_ZombieCryo_M4B
		fallbackText = "CRYO",
		fallbackColor = Color3.fromRGB(98, 224, 255),
	},
	ZombieRoller = {
		id = "rbxassetid://100913541339870", -- @ASSET:Portrait_ZombieRoller_M4B
		fallbackText = "ROLLR",
		fallbackColor = Color3.fromRGB(255, 118, 214),
	},
	ZombieAspiCash = {
		id = "rbxassetid://136085408571223", -- @ASSET:Portrait_ZombieAspiCash_M4B
		fallbackText = "ASPI",
		fallbackColor = Color3.fromRGB(255, 216, 65),
	},
	RougiPousse = {
		id = "rbxassetid://104419021655995", -- @ASSET:Portrait_RougiPousse_M2
		fallbackText = "ROUGI",
		fallbackColor = Color3.fromRGB(255, 134, 168),
	},
	RigolHerbe = {
		id = "rbxassetid://117505044989772", -- @ASSET:Portrait_RigolHerbe_M5
		fallbackText = "RIGOL",
		fallbackColor = Color3.fromRGB(244, 232, 68),
	},
	RonceRage = {
		id = "rbxassetid://124653978878348", -- @ASSET:Portrait_RonceRage_M5
		fallbackText = "RONCE",
		fallbackColor = Color3.fromRGB(194, 62, 138),
	},
	CramponPousse = {
		id = "rbxassetid://75653181852039", -- @ASSET:Portrait_CramponPousse_M5
		fallbackText = "CRAMP",
		fallbackColor = Color3.fromRGB(238, 128, 48),
	},
	-- Lot 3 M3 (Expansion V1) : 14 portraits 512x512 vérifiés Open Cloud
	AnanasBass = {
		id = "rbxassetid://86597695052647", -- @ASSET:Portrait_AnanasBass_v5
		fallbackText = "BASS",
		fallbackColor = Color3.fromRGB(255, 196, 38),
	},
	LotusCristal = {
		id = "rbxassetid://115158984803565", -- @ASSET:Portrait_LotusCristal_v5
		fallbackText = "LOTUS",
		fallbackColor = Color3.fromRGB(132, 232, 255),
	},
	BananeGlissade = {
		id = "rbxassetid://78381911840770", -- @ASSET:Portrait_BananeGlissade_v5
		fallbackText = "BANAN",
		fallbackColor = Color3.fromRGB(255, 224, 62),
	},
	RafflesiaToxique = {
		id = "rbxassetid://97461009911725", -- @ASSET:Portrait_RafflesiaToxique_v5
		fallbackText = "RAFF",
		fallbackColor = Color3.fromRGB(174, 255, 78),
	},
	DragonfruitOmega = {
		id = "rbxassetid://119273622558780", -- @ASSET:Portrait_DragonfruitOmega_M2
		fallbackText = "OMEGA",
		fallbackColor = Color3.fromRGB(255, 68, 212),
	},
	ZombieTambour = {
		id = "rbxassetid://79513149676154", -- @ASSET:Portrait_ZombieTambour_M4B
		fallbackText = "TAMBR",
		fallbackColor = Color3.fromRGB(255, 136, 52),
	},
	ZombieRuche = {
		id = "rbxassetid://135037307796619", -- @ASSET:Portrait_ZombieRuche_M4B
		fallbackText = "RUCHE",
		fallbackColor = Color3.fromRGB(244, 198, 56),
	},
	ZombieMiroir = {
		id = "rbxassetid://130098145705453", -- @ASSET:Portrait_ZombieMiroir_M2
		fallbackText = "MIROI",
		fallbackColor = Color3.fromRGB(164, 244, 255),
	},
	ZombieFumee = {
		id = "rbxassetid://92574656343038", -- @ASSET:Portrait_ZombieFumee_M4B
		fallbackText = "FUMEE",
		fallbackColor = Color3.fromRGB(142, 132, 178),
	},
	ZombieGigogne = {
		id = "rbxassetid://115966191090206", -- @ASSET:Portrait_ZombieGigogne_M4B
		fallbackText = "GIGO",
		fallbackColor = Color3.fromRGB(238, 88, 72),
	},
	ZombieTitanChantier = {
		id = "rbxassetid://103678150348270", -- @ASSET:Portrait_ZombieTitanChantier_M4B
		fallbackText = "TITAN",
		fallbackColor = Color3.fromRGB(255, 168, 36),
	},
	ChocRacine = {
		id = "rbxassetid://74039235957730", -- @ASSET:Portrait_ChocRacine_M5
		fallbackText = "CHOC",
		fallbackColor = Color3.fromRGB(82, 224, 255),
	},
	DivaFleur = {
		id = "rbxassetid://126013901967775", -- @ASSET:Portrait_DivaFleur_M5
		fallbackText = "DIVA",
		fallbackColor = Color3.fromRGB(255, 198, 68),
	},
	TruffeRoi = {
		id = "rbxassetid://140102382763502", -- @ASSET:Portrait_TruffeRoi_M5
		fallbackText = "TRUFF",
		fallbackColor = Color3.fromRGB(192, 92, 255),
	},
} :: { [string]: IconSkinSpec }

-- ============================================================================
-- LOT 3B (Outils) : 4 Icônes Outils Jardin (4 PNG RGBA 256x256)
-- ============================================================================
UIThemeAssets.Tools = {
	Engrais = {
		id = "rbxassetid://79366600819417", -- @ASSET:Icon_Tool_Engrais
		fallbackText = "ENG",
		fallbackColor = Color3.fromRGB(132, 236, 86),
	},
	Arrosoir = {
		id = "rbxassetid://102733566826623", -- @ASSET:Icon_Tool_Arrosoir
		fallbackText = "EAU",
		fallbackColor = Color3.fromRGB(72, 178, 255),
	},
	Pelle = {
		id = "rbxassetid://75532763452643", -- @ASSET:Icon_Tool_Pelle
		fallbackText = "PEL",
		fallbackColor = Color3.fromRGB(228, 92, 96),
	},
	Inspecter = {
		id = "rbxassetid://138248497352034", -- @ASSET:Icon_Tool_Inspecter
		fallbackText = "INFO",
		fallbackColor = Color3.fromRGB(98, 216, 255),
	},
} :: { [string]: IconSkinSpec }

-- ============================================================================
-- LOT 3B & 3C : Icônes Ressources, HUD & Menu « GW2 Moderne 2026 » (15 PNG RGBA)
-- ============================================================================
UIThemeAssets.Hud = {
	BrainCash = {
		id = "rbxassetid://106408030560200", -- @ASSET:Icon_BrainCash
		fallbackText = "$",
		fallbackColor = Color3.fromRGB(255, 212, 62),
	},
	OrganParts = {
		id = "rbxassetid://125677977342092", -- @ASSET:Icon_OrganParts
		fallbackText = "ORG",
		fallbackColor = Color3.fromRGB(118, 214, 248),
	},
	Vague = {
		id = "rbxassetid://129026592087006", -- @ASSET:Icon_Hud_Vague
		fallbackText = "GO",
		fallbackColor = Color3.fromRGB(92, 214, 96),
	},
	Heart = {
		id = "rbxassetid://103308259135320", -- @ASSET:Icon_GW2_Heart
		fallbackText = "PV",
		fallbackColor = Color3.fromRGB(224, 68, 74),
	},
	Labo = {
		id = "rbxassetid://84441611406952", -- @ASSET:Icon_GW2_Labo
		fallbackText = "LABO",
		fallbackColor = Color3.fromRGB(86, 214, 206),
	},
	Boutique = {
		id = "rbxassetid://92866690977671", -- @ASSET:Icon_GW2_Shop
		fallbackText = "SHOP",
		fallbackColor = Color3.fromRGB(204, 134, 76),
	},
	Bonus = {
		id = "rbxassetid://70930306829361", -- @ASSET:Icon_GW2_Bonus
		fallbackText = "GIFT",
		fallbackColor = Color3.fromRGB(246, 184, 58),
	},
	Quetes = {
		id = "rbxassetid://75142239988896", -- @ASSET:Icon_GW2_Quetes
		fallbackText = "QST",
		fallbackColor = Color3.fromRGB(232, 206, 146),
	},
	Codex = {
		id = "rbxassetid://133326666493544", -- @ASSET:Icon_GW2_Codex
		fallbackText = "CDX",
		fallbackColor = Color3.fromRGB(114, 152, 186),
	},
	Top = {
		id = "rbxassetid://127521184087694", -- @ASSET:Icon_GW2_Top
		fallbackText = "TOP",
		fallbackColor = Color3.fromRGB(252, 206, 68),
	},
	Arene = {
		id = "rbxassetid://73447265281360", -- @ASSET:Icon_GW2_Arene
		fallbackText = "PVP",
		fallbackColor = Color3.fromRGB(168, 188, 202),
	},
	Herbes = {
		id = "rbxassetid://124557268022906", -- @ASSET:Icon_GW2_Herbes
		fallbackText = "HRB",
		fallbackColor = Color3.fromRGB(98, 204, 78),
	},
	Jardin = {
		id = "rbxassetid://123223951912228", -- @ASSET:Icon_GW2_Jardin
		fallbackText = "JRD",
		fallbackColor = Color3.fromRGB(196, 118, 68),
	},
	AutoWave = {
		id = "rbxassetid://92032589458143", -- @ASSET:Icon_GW2_AutoWave
		fallbackText = "AUTO",
		fallbackColor = Color3.fromRGB(132, 210, 242),
	},
	Menu = {
		id = "rbxassetid://121510112797440", -- @ASSET:Icon_GW2_Menu
		fallbackText = "MENU",
		fallbackColor = Color3.fromRGB(178, 198, 210),
	},
	Settings = {
		id = "rbxassetid://125677977342092", -- @ASSET:Icon_GW2_Settings
		fallbackText = "CFG",
		fallbackColor = Color3.fromRGB(168, 196, 214),
	},
} :: { [string]: IconSkinSpec }

-- ============================================================================
-- LOT 4 : 8 Bannières de Thèmes Pilules (4 V1.0 + 4 Bonus V1.1, 512x128 RGBA)
-- ============================================================================
UIThemeAssets.Themes = {
	BrainrotCore = {
		id = "rbxassetid://109167809511565", -- @ASSET:Banner_BrainrotCore
		label = "BRAINROT",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(214, 78, 248),
		fallbackStroke = Color3.fromRGB(114, 242, 255),
		textColor = Color3.fromRGB(255, 255, 255),
		versionTag = "V1.0",
	},
	FrutigerAero = {
		id = "rbxassetid://112585888599619", -- @ASSET:Banner_FrutigerAero
		label = "FRUTIGER AERO",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(58, 188, 246),
		fallbackStroke = Color3.fromRGB(196, 244, 255),
		textColor = Color3.fromRGB(255, 255, 255),
		versionTag = "V1.0",
	},
	Cyberpunk = {
		id = "rbxassetid://137603332766700", -- @ASSET:Banner_Cyberpunk
		label = "CYBERPUNK",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(24, 38, 72),
		fallbackStroke = Color3.fromRGB(64, 242, 255),
		textColor = Color3.fromRGB(220, 250, 255),
		versionTag = "V1.0",
	},
	Cristal = {
		id = "rbxassetid://139912100187842", -- @ASSET:Banner_Cristal
		label = "CRISTAL",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(118, 214, 248),
		fallbackStroke = Color3.fromRGB(235, 250, 255),
		textColor = Color3.fromRGB(255, 255, 255),
		versionTag = "V1.0",
	},
	Vaporwave = {
		id = "rbxassetid://132853025170401", -- @ASSET:Banner_Vaporwave
		label = "VAPORWAVE",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(154, 62, 198),
		fallbackStroke = Color3.fromRGB(255, 128, 218),
		textColor = Color3.fromRGB(255, 246, 255),
		versionTag = "V1.1",
	},
	Y2K = {
		id = "rbxassetid://125369730481458", -- @ASSET:Banner_Y2K
		label = "Y2K",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(158, 174, 196),
		fallbackStroke = Color3.fromRGB(238, 246, 255),
		textColor = Color3.fromRGB(255, 255, 255),
		versionTag = "V1.1",
	},
	Kawaii = {
		id = "rbxassetid://135039614800838", -- @ASSET:Banner_Kawaii
		label = "KAWAII",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(246, 146, 196),
		fallbackStroke = Color3.fromRGB(255, 224, 240),
		textColor = Color3.fromRGB(255, 255, 255),
		versionTag = "V1.1",
	},
	Steampunk = {
		id = "rbxassetid://139458448481940", -- @ASSET:Banner_Steampunk
		label = "STEAMPUNK",
		sliceCenter = Rect.new(56, 28, 456, 100),
		sliceScale = 0.35,
		fallbackColor = Color3.fromRGB(156, 104, 48),
		fallbackStroke = Color3.fromRGB(236, 188, 96),
		textColor = Color3.fromRGB(255, 244, 218),
		versionTag = "V1.1",
	},
} :: { [string]: ThemeBannerSpec }

-- Résout un éventuel alias de clé pour une catégorie donnée
local function resolveKey(category: string, key: string): string
	local aliasMap = KEY_ALIASES[category]
	if aliasMap and aliasMap[key] then
		return aliasMap[key]
	end
	return key
end

-- Récupère la table d'une catégorie autorisée
local function getCategoryTable(category: string): { [string]: any }?
	if category == "Frames" then
		return UIThemeAssets.Frames
	elseif category == "Organs" then
		return UIThemeAssets.Organs
	elseif category == "Portraits" then
		return UIThemeAssets.Portraits
	elseif category == "Elements" then
		return UIThemeAssets.Elements
	elseif category == "Tools" then
		return UIThemeAssets.Tools
	elseif category == "Hud" then
		return UIThemeAssets.Hud
	elseif category == "Themes" then
		return UIThemeAssets.Themes
	end
	return nil
end

--- Retourne l'état courant de l'interrupteur maître d'habillage PNG.
function UIThemeAssets.IsSkinEnabled(): boolean
	return UIThemeAssets.USE_SKIN_ASSETS == true
end

--- Active ou désactive l'habillage PNG RGBA globalement et prévient les abonnés.
function UIThemeAssets.SetSkinEnabled(enabled: boolean): ()
	local nextState = enabled == true
	if UIThemeAssets.USE_SKIN_ASSETS == nextState then
		return
	end
	UIThemeAssets.USE_SKIN_ASSETS = nextState
	for _, listener in ipairs(table.clone(_toggleListeners)) do
		pcall(listener, nextState)
	end
end

--- Enregistre un callback appelé lors d'une bascule `SetSkinEnabled`. Retourne une fonction de désabonnement.
function UIThemeAssets.OnSkinToggleChanged(callback: ToggleListener): () -> ()
	table.insert(_toggleListeners, callback)
	local disconnected = false
	return function()
		if disconnected then
			return
		end
		disconnected = true
		local idx = table.find(_toggleListeners, callback)
		if idx then
			table.remove(_toggleListeners, idx)
		end
	end
end

--- Retourne le `rbxassetid://` brut d'un asset, même si `USE_SKIN_ASSETS == false` (utile pour PreloadAsync).
function UIThemeAssets.GetRawAssetId(category: string, key: string): string
	local tbl = getCategoryTable(category)
	if not tbl then
		return ""
	end
	local entry = tbl[resolveKey(category, key)]
	if type(entry) == "table" and type(entry.id) == "string" then
		return entry.id
	end
	return ""
end

--- Retourne le `rbxassetid://` actif pour `(category, key)`, ou `""` si l'habillage est désactivé.
function UIThemeAssets.GetAssetId(category: string, key: string): string
	if not UIThemeAssets.IsSkinEnabled() then
		return ""
	end
	return UIThemeAssets.GetRawAssetId(category, key)
end

--- Retourne la fiche complète d'un cadre/bouton 9-slice (Lot 1).
function UIThemeAssets.GetFrameSpec(key: string): FrameSkinSpec?
	return UIThemeAssets.Frames[resolveKey("Frames", key)]
end

--- Retourne la fiche complète d'une icône (`Organs`, `Elements`, `Portraits`, `Tools`, `Hud`).
function UIThemeAssets.GetIconSpec(category: string, key: string): IconSkinSpec?
	local tbl = getCategoryTable(category)
	if not tbl then
		return nil
	end
	local entry = tbl[resolveKey(category, key)]
	if type(entry) == "table" and type(entry.fallbackText) == "string" then
		return entry :: IconSkinSpec
	end
	return nil
end

--- Retourne la fiche complète d'une bannière de thème (Lot 4).
function UIThemeAssets.GetThemeSpec(key: string): ThemeBannerSpec?
	return UIThemeAssets.Themes[key]
end

--- Retourne la liste dédupliquée de tous les `rbxassetid://` configurés (pour ContentProvider:PreloadAsync).
function UIThemeAssets.GetAllAssetIds(): { string }
	local out: { string } = {}
	local seen: { [string]: boolean } = {}
	local categories = { "Frames", "Organs", "Elements", "Portraits", "Tools", "Hud", "Themes" }
	for _, cat in ipairs(categories) do
		local tbl = getCategoryTable(cat)
		if tbl then
			for _, entry in pairs(tbl) do
				if type(entry) == "table" and type(entry.id) == "string" and entry.id ~= "" and not seen[entry.id] then
					seen[entry.id] = true
					table.insert(out, entry.id)
				end
			end
		end
	end
	table.sort(out)
	return out
end

return UIThemeAssets
