--!strict
--[[
	================================================================================
	MachineUIHelpers.luau — Types, Specs & Helpers de Formatage du Labo 3D (MachineUI)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les types exportés (`ClientContext`, `CounterSpec`,
	    `MachineController`, `RadialSlotSpec`, `OrganSlotWidget`, `GeneRowWidget`)
	    et les tables statiques du Labo 3D (`RADIAL_SLOT_SPECS`,
	    `SHORT_SPECIES_NAMES`, `DEFAULT_ORGAN_INFO`).
	  - Factorise les helpers UI & formatage génétique (`CreateHelpers(deps)`)
	    alignés sur le thème lumineux Pet Sim 99 (`PetSimMenuTheme`) :
	    boutons 3D dodus, cartes arrondies, badges élément/rareté, connecteurs
	    pointillés, portraits 3D, `resolveSeedMeta`, `previewGraftSafe`,
	    `formatGraftComparisonRichText`, `evaluateSynergiesSafe`, `buildPreviewDiffText`.
	================================================================================
]]

local PetSimMenuTheme = (require :: any)(script.Parent:WaitForChild("PetSimMenuTheme"))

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

export type RadialSlotSpec = {
	organKey: string,
	shortCode: string,
	frLabel: string,
	column: "Left" | "Right",
	rowIndex: number,
	connectorFrom: Vector2,
	connectorTo: Vector2,
}

export type RadialSlotRef = {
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

export type OrganSlotWidget = RadialSlotRef

export type GeneRowRef = {
	row: Frame,
	nameLbl: TextLabel,
	valLbl: TextLabel,
	mutateBtn: TextButton,
	upgradeCost: number?,
}

local MachineUIHelpers = {}

MachineUIHelpers.WHITE_TEXT = PetSimMenuTheme.Colors.TextWhite
MachineUIHelpers.SUBTEXT_ON_GOLD = Color3.fromRGB(78, 48, 12)
MachineUIHelpers.CONNECTOR_STEEL_BLUE = Color3.fromRGB(255, 255, 255)
MachineUIHelpers.CONNECTOR_WHITE = Color3.fromRGB(255, 255, 255)
MachineUIHelpers.CONNECTOR_GOLD = Color3.fromRGB(255, 214, 48)

-- Disposition exacte des 6 emplacements radiaux (3 gauche + 3 droite, ardoise unifié / or actif)
MachineUIHelpers.RADIAL_SLOT_SPECS = {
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
MachineUIHelpers.SHORT_SPECIES_NAMES = {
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
MachineUIHelpers.DEFAULT_ORGAN_INFO = {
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

local RADIAL_SLOT_SPECS = MachineUIHelpers.RADIAL_SLOT_SPECS
local SHORT_SPECIES_NAMES = MachineUIHelpers.SHORT_SPECIES_NAMES
local DEFAULT_ORGAN_INFO = MachineUIHelpers.DEFAULT_ORGAN_INFO
local WHITE_TEXT = MachineUIHelpers.WHITE_TEXT
local CONNECTOR_STEEL_BLUE = MachineUIHelpers.CONNECTOR_STEEL_BLUE

function MachineUIHelpers.AddTextSizeConstraint(
	label: GuiObject,
	minSize: number,
	maxSize: number
): UITextSizeConstraint
	return PetSimMenuTheme.AddTextConstraint(label, minSize, maxSize)
end

function MachineUIHelpers.AddTextOutline(label: GuiObject, thickness: number?, color: Color3?): UIStroke
	return PetSimMenuTheme.AddTextStroke(label, color, thickness or 1.8, 0.08)
end

-- Instancie le jeu complet de helpers liés au contexte courant de `MachineUI.Init`
function MachineUIHelpers.CreateHelpers(deps: {
	ctx: ClientContext,
	UIHelpers: any,
	Skin: any,
	ThemeAssets: any,
	GW2: any?,
	PetSim: any?,
	addCorner: any,
	addStroke: any,
	addPadding: any,
	getSelectedOrganSlot: () -> string,
	getSelectedGeneSlot: () -> string,
})
	local ctx = deps.ctx
	local UIHelpers = deps.UIHelpers
	local Skin = deps.Skin
	local ThemeAssets = deps.ThemeAssets
	local PetSim = deps.PetSim or PetSimMenuTheme
	local addCorner = deps.addCorner
	local addStroke = deps.addStroke
	local addPadding = deps.addPadding
	local addTextSizeConstraint = MachineUIHelpers.AddTextSizeConstraint
	local addTextOutline = MachineUIHelpers.AddTextOutline

	-- Conservé par compatibilité interne (le thème Pet Sim gère le contraste via ApplyChunkyButton)
	local function syncButtonTextContrast(_btn: GuiObject, _variant: string) end

	-- Applique une variante de bouton dodu Pet Sim (`Green`, `Gold`, `Cyan`, `Orange`, `Purple`, `Red`, `Slate`, `InactiveTab`, `Muted`)
	local function applyButtonVariant(btn: GuiObject, variant: string, opts: { [string]: any }?)
		if not btn:IsA("TextButton") then
			return
		end
		local mappedVariant = variant
		if mappedVariant == "RedClose" or mappedVariant == "Danger" then
			mappedVariant = "Red"
		end

		local cacheKey = mappedVariant
		if opts then
			cacheKey = mappedVariant
				.. "|"
				.. tostring(opts.cornerRadius or "")
				.. "|"
				.. tostring(opts.strokeThickness or "")
		end
		if btn:GetAttribute("__MachineBtnVariant") == cacheKey then
			return
		end
		btn:SetAttribute("__MachineBtnVariant", cacheKey)

		local chunkyOpts = if opts
			then {
				cornerRadius = opts.cornerRadius,
				strokeThickness = opts.strokeThickness,
				enableBounce = opts.enableBounce,
				textColorOverride = opts.textColorOverride,
				minTextSize = opts.minTextSize,
				maxTextSize = opts.maxTextSize,
			}
			else nil
		PetSim.ApplyChunkyButton(btn, mappedVariant, chunkyOpts)
	end

	-- Applique le style carte lumineux Pet Sim (neutre crème/ciel ou sélectionné or chaud)
	local function applySlotActive(target: GuiObject, isActive: boolean, opts: { [string]: any }?, stateTag: string?)
		local rarity = if opts and type(opts.rarity) == "string" then opts.rarity else ""
		local key = (if isActive then "1" else "0") .. "|" .. rarity .. "|" .. (stateTag or "")
		if target:GetAttribute("__MachineSlotState") == key and (not opts or opts.accentColor == nil) then
			return
		end
		target:SetAttribute("__MachineSlotState", key)

		PetSim.ApplyCardStyle(target, {
			rarity = if rarity ~= "" then rarity else nil,
			isSelected = isActive,
			isMythic = if opts and opts.isMythic ~= nil then opts.isMythic else nil,
			accentColor = if opts then opts.accentColor else nil,
			cornerRadius = if opts and opts.cornerRadius then opts.cornerRadius else 12,
			strokeThickness = if opts then opts.strokeThickness else nil,
			showSparkles = if opts then opts.showSparkles else nil,
		})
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
		return Skin.CreateIcon("Organs", deps.getSelectedOrganSlot(), {
			name = "PortraitFallback_" .. speciesId,
			size = size,
			position = pos,
			anchorPoint = anchor,
			zIndex = zIndex,
			parent = parent,
		})
	end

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

	-- Formate un résumé comparatif RichText `Avant → Après` en encres foncées/saturées haute lisibilité sur fond clair
	local function formatGraftComparisonRichText(
		beforeStats: any,
		afterStats: any,
		recipeName: string?,
		onGoldBg: boolean?
	): string
		if type(beforeStats) ~= "table" or type(afterStats) ~= "table" then
			return ""
		end
		local posCol = if onGoldBg then "#0D5E24" else "#16862C"
		local neuCol = if onGoldBg then "#4E300C" else "#15243A"
		local negCol = if onGoldBg then "#9E1424" else "#C81E32"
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
			local recCol = if onGoldBg then "#3D2200" else "#C46208"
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
					local synCol = if onGoldBg then "#0D5E24" else "#0B66B2"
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

	local function buildPreviewDiffText(preview: { [string]: any }): string
		local b = preview.beforeStats
		local a = preview.afterStats
		if not b then
			return ""
		end

		if preview.isRandomRoll then
			local cands = if typeof(preview.candidates) == "table" then table.concat(preview.candidates, ", ") else ""
			if deps.getSelectedGeneSlot() == "Element" then
				return string.format("Actuel : %s\nTirage : %s", tostring(preview.currentValue), cands)
			else
				return string.format("Actuel : %s\nTirage : %s", tostring(preview.currentValue), cands)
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

	return {
		addTextSizeConstraint = addTextSizeConstraint,
		addTextOutline = addTextOutline,
		syncButtonTextContrast = syncButtonTextContrast,
		applyButtonVariant = applyButtonVariant,
		applySlotActive = applySlotActive,
		createPaddedContent = createPaddedContent,
		createElementCircleSafe = createElementCircleSafe,
		createRarityDiamondSafe = createRarityDiamondSafe,
		createDottedConnectorSafe = createDottedConnectorSafe,
		setConnectorStyle = setConnectorStyle,
		getOrganUiInfo = getOrganUiInfo,
		getRadialSpec = getRadialSpec,
		getShortSpeciesName = getShortSpeciesName,
		resolveThemeKey = resolveThemeKey,
		clearGuiChildren = clearGuiChildren,
		createSpeciesPortrait = createSpeciesPortrait,
		resolveSeedMeta = resolveSeedMeta,
		getNormalizedOrgans = getNormalizedOrgans,
		previewGraftSafe = previewGraftSafe,
		formatGraftComparisonRichText = formatGraftComparisonRichText,
		getDnaVoucherCount = getDnaVoucherCount,
		evaluateSynergiesSafe = evaluateSynergiesSafe,
		buildPreviewDiffText = buildPreviewDiffText,
	}
end

return MachineUIHelpers
