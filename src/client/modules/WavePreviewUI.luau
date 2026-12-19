--!strict
--[[
	================================================================================
	WavePreviewUI.luau — Carte d'Aperçu de la Prochaine Vague (GW2 Moderne 2026)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Affiche en haut à droite sous le bouton `MenuButton` une carte ardoise sombre
	    repliable (`Panel_GW2_Steel`, zéro fond blanc) entre deux vagues avec la
	    palette `UIThemeAssets.GW2_COLORS` (`TextPrimary`, `TextSecondary`, `GoldText`,
	    `GreenText`, `RedText`, `CyanText`) :
	    * Le numéro de la prochaine vague et sa prime de victoire estimée
	    * La composition dynamique des 25 zombies attendus + badge Mini-Boss
	      (`ZombieTitanChantier`) et Boss (`ZombieBoss`)
	    * Le build dominant détecté et la ou les mutations zombies probables
	    * Un conseil concret de contre-stratégie appuyé sur `ZOMBIE_COUNTER_ADVICE`
	      (roster 21 plantes) et les mutations actives
	  - Se masque automatiquement en combat, devant un panneau modal ou lorsque le
	    tiroir `MenuDrawer` est déplié (`ctx.IsMenuDrawerOpen()`).
	  - Nettoie toutes ses connexions via `Trove`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local GW2Components = (require :: any)(script.Parent:WaitForChild("GW2Components"))

local WavePreviewUI = {}

export type ClientContext = {
	ScreenGui: ScreenGui,
	GameConfig: any?,
	UIHelpers: any,
	UISkinHelper: any?,
	UIThemeAssets: any?,
	GetState: () -> any,
	IsAnyModalOpen: () -> boolean,
	IsMenuDrawerOpen: (() -> boolean)?,
	OnMenuDrawerToggled: (((isOpen: boolean) -> ()) -> () -> ())?,
}

export type WavePreviewController = {
	Card: Frame,
	Refresh: () -> (),
}

type GW2Palette = GW2Components.GW2Palette

-- Ordre de priorité tactique parmi les 25 zombies pour le conseil de contre intelligent
local ZOMBIE_COUNTER_PRIORITY: { string } = {
	"ZombieBoss",
	"ZombieTitanChantier",
	"ZombieMiroir",
	"ZombieFumee",
	"ZombieGigogne",
	"ZombieRuche",
	"ZombieTambour",
	"ZombieBarilTox",
	"ZombieBelier",
	"ZombieChefMetal",
	"ZombieCryo",
	"ZombieAspiCash",
	"ZombieCatapulte",
	"ZombieParkour",
	"ZombieInfirmier",
	"ZombieRoller",
	"ZombieInvoqueur",
	"ZombieVRGlitch",
	"ZombieBouclier",
	"ZombieConeTriple",
	"ZombieTresor",
	"ZombieSprinter",
	"ZombieCone",
	"ZombieBasique",
}

local function trimText(text: string, maxChars: number): string
	if #text <= maxChars then
		return text
	end
	return string.sub(text, 1, math.max(1, maxChars - 1)) .. "…"
end

function WavePreviewUI.Init(ctx: ClientContext): WavePreviewController
	local GameConfig = ctx.GameConfig or (require :: any)(SharedFolder:WaitForChild("GameConfig"))
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper = ctx.UISkinHelper or (require :: any)(script.Parent:WaitForChild("UISkinHelper"))
	local UIThemeAssets = ctx.UIThemeAssets or (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
	local GW2: GW2Palette = GW2Components.GetPalette(UIThemeAssets)
	local addCorner = UIHelpers.addCorner
	local addPadding = UIHelpers.addPadding

	local cardTrove = Trove.new()
	local isCollapsed = false
	local hasUserToggled = false
	local wasCompactViewport: boolean? = nil

	-- Carte ardoise sombre riveté (`Panel_GW2_Steel`) ancrée sous `MenuButton` (`50×50` à `Y = 12`)
	local WavePreviewCard = Instance.new("Frame")
	WavePreviewCard.Name = "WavePreviewCard"
	WavePreviewCard.AnchorPoint = Vector2.new(1, 0)
	WavePreviewCard.Position = UDim2.new(1, -12, 0, 70)
	WavePreviewCard.Size = UDim2.fromScale(0.28, 0)
	WavePreviewCard.AutomaticSize = Enum.AutomaticSize.Y
	WavePreviewCard.BackgroundColor3 = GW2.SlatePanel
	WavePreviewCard.BackgroundTransparency = 1
	WavePreviewCard.Visible = false
	WavePreviewCard.ZIndex = 12
	WavePreviewCard.Parent = ctx.ScreenGui
	UISkinHelper.ApplyPanelSkin(WavePreviewCard, {
		sliceScale = 0.42,
		fallbackColor = GW2.SlatePanel,
		fallbackStroke = GW2.SteelMid,
	})

	local wpCompactGradient = Instance.new("UIGradient")
	wpCompactGradient.Name = "CandidatAGradient"
	wpCompactGradient.Rotation = 90
	wpCompactGradient.Color = ColorSequence.new(Color3.fromRGB(43, 65, 88), Color3.fromRGB(21, 34, 49))
	wpCompactGradient.Enabled = false
	wpCompactGradient.Parent = WavePreviewCard

	local wpCompactCorner = Instance.new("UICorner")
	wpCompactCorner.Name = "CandidatACorner"
	wpCompactCorner.CornerRadius = UDim.new(0, 9)
	wpCompactCorner.Parent = WavePreviewCard

	local wpCompactStroke = Instance.new("UIStroke")
	wpCompactStroke.Name = "CandidatAStroke"
	wpCompactStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	wpCompactStroke.Color = Color3.fromRGB(169, 189, 196)
	wpCompactStroke.Thickness = 1.8
	wpCompactStroke.Enabled = false
	wpCompactStroke.Parent = WavePreviewCard

	cardTrove:Connect(WavePreviewCard.Destroying, function()
		cardTrove:Clean()
	end)

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(240, 0)
	sizeConstraint.MaxSize = Vector2.new(330, 270)
	sizeConstraint.Parent = WavePreviewCard

	-- Adaptation responsive mobile (évite tout chevauchement sur écrans < 450 px de haut)
	local responsiveScale = Instance.new("UIScale")
	responsiveScale.Name = "ResponsiveScale"
	responsiveScale.Scale = 1
	responsiveScale.Parent = WavePreviewCard

	local isCompactViewport = false
	local Content: Frame
	local contentPadding: UIPadding
	local AccentBar: Frame
	local TitleLabel: TextLabel
	local BonusLabel: TextLabel
	local ToggleBtn: TextButton
	local Body: Frame

	local function attachRightStackIfCompact(shouldAttach: boolean)
		if shouldAttach then
			local rightStack = ctx.ScreenGui:FindFirstChild("RightHudStack")
			if rightStack and rightStack:IsA("GuiObject") then
				if WavePreviewCard.Parent ~= rightStack then
					WavePreviewCard.Parent = rightStack
				end
				WavePreviewCard.LayoutOrder = 1
				return
			end
		end
		if WavePreviewCard.Parent ~= ctx.ScreenGui then
			WavePreviewCard.Parent = ctx.ScreenGui
		end
	end

	-- Applique la mise en forme dédiée mobile (pilule compacte Candidat A dans RightHudStack) vs PC
	local function updateResponsivePreviewScale()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else 1080
		isCompactViewport = vpY > 0 and vpY < 450
		if wasCompactViewport ~= isCompactViewport then
			wasCompactViewport = isCompactViewport
			if not hasUserToggled then
				isCollapsed = isCompactViewport
			end
		end

		if ToggleBtn and Body then
			ToggleBtn.Text = if isCollapsed then "+" else "−"
			Body.Visible = not isCollapsed
		end

		local skinBg = WavePreviewCard:FindFirstChild("__UISkinBg")
		local fbStroke = WavePreviewCard:FindFirstChild("__UISkinFallbackStroke")
		if isCompactViewport then
			WavePreviewCard.BackgroundColor3 = Color3.new(1, 1, 1)
			WavePreviewCard.BackgroundTransparency = 0.04
			wpCompactGradient.Enabled = true
			wpCompactStroke.Enabled = true
			if skinBg and skinBg:IsA("GuiObject") then
				skinBg.Visible = false
			end
			if fbStroke and fbStroke:IsA("UIStroke") then
				fbStroke.Enabled = false
			end
		else
			wpCompactGradient.Enabled = false
			wpCompactStroke.Enabled = false
			UISkinHelper.ApplyPanelSkin(WavePreviewCard, {
				sliceScale = 0.42,
				fallbackColor = GW2.SlatePanel,
				fallbackStroke = GW2.SteelMid,
			})
			if skinBg and skinBg:IsA("GuiObject") then
				skinBg.Visible = UIThemeAssets.IsSkinEnabled()
			end
		end

		if isCompactViewport and isCollapsed then
			attachRightStackIfCompact(true)
			responsiveScale.Scale = 1
			WavePreviewCard.AutomaticSize = Enum.AutomaticSize.None
			WavePreviewCard.Size = UDim2.fromOffset(162, 24)
			sizeConstraint.MinSize = Vector2.new(156, 24)
			sizeConstraint.MaxSize = Vector2.new(178, 24)
			WavePreviewCard.Position = UDim2.new(1, -10, 0, 44)
			if AccentBar then
				AccentBar.Visible = false
			end
			if contentPadding then
				contentPadding.PaddingTop = UDim.new(0, 2)
				contentPadding.PaddingBottom = UDim.new(0, 2)
				contentPadding.PaddingLeft = UDim.new(0, 8)
				contentPadding.PaddingRight = UDim.new(0, 6)
			end
			if ToggleBtn then
				ToggleBtn.Size = UDim2.fromOffset(18, 18)
			end
			if TitleLabel then
				TitleLabel.Size = UDim2.new(1, -64, 1, 0)
				TitleLabel.TextScaled = true
				TitleLabel.TextTruncate = Enum.TextTruncate.None
			end
			if BonusLabel then
				BonusLabel.Position = UDim2.new(1, -22, 0.5, 0)
				BonusLabel.Size = UDim2.fromOffset(42, 18)
				BonusLabel.TextScaled = true
				BonusLabel.TextTruncate = Enum.TextTruncate.None
			end
		else
			attachRightStackIfCompact(false)
			local sc = if isCompactViewport then 0.72 elseif vpY < 640 then 0.86 else 1
			responsiveScale.Scale = sc
			WavePreviewCard.AutomaticSize = Enum.AutomaticSize.Y
			WavePreviewCard.Size = UDim2.fromScale(0.28, 0)
			sizeConstraint.MinSize = Vector2.new(240, 0)
			sizeConstraint.MaxSize = if isCompactViewport then Vector2.new(316, 236) else Vector2.new(340, 290)
			WavePreviewCard.Position = if isCompactViewport
				then UDim2.new(1, -10, 0, 44)
				else UDim2.new(1, -12, 0, 12 + math.round(56 * sc))
			if AccentBar then
				AccentBar.Visible = true
			end
			if contentPadding then
				contentPadding.PaddingTop = UDim.new(0, 12)
				contentPadding.PaddingBottom = UDim.new(0, 14)
				contentPadding.PaddingLeft = UDim.new(0, 14)
				contentPadding.PaddingRight = UDim.new(0, 14)
			end
			if ToggleBtn then
				ToggleBtn.Size = UDim2.fromOffset(22, 22)
			end
			if TitleLabel then
				TitleLabel.Size = UDim2.new(1, -96, 1, 0)
				TitleLabel.TextScaled = false
				TitleLabel.TextSize = 13
				TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
			end
			if BonusLabel then
				BonusLabel.Position = UDim2.new(1, -28, 0.5, 0)
				BonusLabel.Size = UDim2.fromOffset(64, 20)
				BonusLabel.TextScaled = false
				BonusLabel.TextSize = 12
				BonusLabel.TextTruncate = Enum.TextTruncate.None
			end
		end
	end
	local camRef = Workspace.CurrentCamera
	if camRef then
		cardTrove:Connect(camRef:GetPropertyChangedSignal("ViewportSize"), updateResponsivePreviewScale)
	end
	cardTrove:Connect(ctx.ScreenGui.ChildAdded, function(child: Instance)
		if child.Name == "RightHudStack" then
			updateResponsivePreviewScale()
		end
	end)

	-- Conteneur interne dédié au padding + layout afin que `__UISkinBg` couvre 100 % de la carte
	Content = Instance.new("Frame")
	Content.Name = "Content"
	Content.BackgroundTransparency = 1
	Content.Size = UDim2.fromScale(1, 0)
	Content.AutomaticSize = Enum.AutomaticSize.Y
	Content.ZIndex = 13
	Content.Parent = WavePreviewCard
	contentPadding = addPadding(Content, 12, 14, 14, 14)

	local rootLayout = Instance.new("UIListLayout")
	rootLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rootLayout.Padding = UDim.new(0, 6)
	rootLayout.Parent = Content

	-- Liseré supérieur indiquant le niveau de menace (Boss / Mutations / Standard)
	AccentBar = Instance.new("Frame")
	AccentBar.Name = "WaveAccentBar"
	AccentBar.LayoutOrder = 0
	AccentBar.Size = UDim2.new(1, 0, 0, 3)
	AccentBar.BackgroundColor3 = GW2.GreenText
	AccentBar.BorderSizePixel = 0
	AccentBar.ZIndex = 14
	AccentBar.Parent = Content
	addCorner(AccentBar, 2)

	-- En-tête : titre de vague, prime estimée et bouton de repli ardoise
	local Header = Instance.new("Frame")
	Header.Name = "WavePreviewHeader"
	Header.LayoutOrder = 1
	Header.BackgroundTransparency = 1
	Header.Size = UDim2.new(1, 0, 0, 24)
	Header.ZIndex = 14
	Header.Parent = Content

	TitleLabel = Instance.new("TextLabel")
	TitleLabel.Name = "WavePreviewTitleLabel"
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Position = UDim2.fromOffset(0, 0)
	TitleLabel.Size = UDim2.new(1, -96, 1, 0)
	TitleLabel.Font = Enum.Font.GothamBlack
	TitleLabel.TextSize = 13
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLabel.TextColor3 = GW2.TextPrimary
	TitleLabel.Text = "Aperçu Vague 1"
	TitleLabel.ZIndex = 15
	TitleLabel.Parent = Header

	local titleTextConstraint = Instance.new("UITextSizeConstraint")
	titleTextConstraint.MinTextSize = 9
	titleTextConstraint.MaxTextSize = 13
	titleTextConstraint.Parent = TitleLabel

	BonusLabel = Instance.new("TextLabel")
	BonusLabel.Name = "WaveBonusLabel"
	BonusLabel.BackgroundTransparency = 1
	BonusLabel.AnchorPoint = Vector2.new(1, 0.5)
	BonusLabel.Position = UDim2.new(1, -28, 0.5, 0)
	BonusLabel.Size = UDim2.fromOffset(64, 20)
	BonusLabel.Font = Enum.Font.GothamBlack
	BonusLabel.TextSize = 12
	BonusLabel.TextXAlignment = Enum.TextXAlignment.Right
	BonusLabel.TextColor3 = GW2.GoldText
	BonusLabel.Text = "+50 $"
	BonusLabel.ZIndex = 15
	BonusLabel.Parent = Header

	local bonusTextConstraint = Instance.new("UITextSizeConstraint")
	bonusTextConstraint.MinTextSize = 9
	bonusTextConstraint.MaxTextSize = 12
	bonusTextConstraint.Parent = BonusLabel

	ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Name = "WavePreviewToggleBtn"
	ToggleBtn.AnchorPoint = Vector2.new(1, 0.5)
	ToggleBtn.Position = UDim2.fromScale(1, 0.5)
	ToggleBtn.Size = UDim2.fromOffset(22, 22)
	ToggleBtn.BackgroundColor3 = GW2.SlateCard
	ToggleBtn.AutoButtonColor = false
	ToggleBtn.Font = Enum.Font.GothamBlack
	ToggleBtn.TextSize = 13
	ToggleBtn.TextColor3 = GW2.TextPrimary
	ToggleBtn.Text = "−"
	ToggleBtn.ZIndex = 15
	ToggleBtn.Parent = Header
	UISkinHelper.ApplyButtonSkin(ToggleBtn, "Slate", { sliceScale = 0.28 })

	-- Garantit un glyphe blanc net sur le bouton ardoise de repli (y compris lors d'un toggle skin)
	local function syncToggleBtnInk()
		ToggleBtn.TextColor3 = GW2.TextPrimary
		local mirror = ToggleBtn:FindFirstChild("__UISkinText")
		if mirror and mirror:IsA("TextLabel") then
			mirror.TextColor3 = GW2.TextPrimary
			local stroke = mirror:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Enabled = false
			end
		end
	end
	syncToggleBtnInk()
	if UIThemeAssets and UIThemeAssets.OnSkinToggleChanged then
		cardTrove:Add(UIThemeAssets.OnSkinToggleChanged(syncToggleBtnInk))
	end

	-- Corps repliable contenant composition, menace mutation et contre-conseil
	Body = Instance.new("Frame")
	Body.Name = "WavePreviewBody"
	Body.LayoutOrder = 2
	Body.BackgroundTransparency = 1
	Body.Size = UDim2.fromScale(1, 0)
	Body.AutomaticSize = Enum.AutomaticSize.Y
	Body.ZIndex = 14
	Body.Parent = Content

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Padding = UDim.new(0, 5)
	bodyLayout.Parent = Body

	local CompLabel = Instance.new("TextLabel")
	CompLabel.Name = "WaveCompLabel"
	CompLabel.LayoutOrder = 1
	CompLabel.BackgroundTransparency = 1
	CompLabel.Size = UDim2.fromScale(1, 0)
	CompLabel.AutomaticSize = Enum.AutomaticSize.Y
	CompLabel.TextWrapped = true
	CompLabel.TextTruncate = Enum.TextTruncate.AtEnd
	CompLabel.Font = Enum.Font.GothamBold
	CompLabel.TextSize = 11
	CompLabel.TextXAlignment = Enum.TextXAlignment.Left
	CompLabel.TextColor3 = GW2.TextSecondary
	CompLabel.Text = ""
	CompLabel.ZIndex = 15
	CompLabel.Parent = Body

	local ThreatLabel = Instance.new("TextLabel")
	ThreatLabel.Name = "WaveThreatLabel"
	ThreatLabel.LayoutOrder = 2
	ThreatLabel.BackgroundTransparency = 1
	ThreatLabel.Size = UDim2.fromScale(1, 0)
	ThreatLabel.AutomaticSize = Enum.AutomaticSize.Y
	ThreatLabel.TextWrapped = true
	ThreatLabel.TextTruncate = Enum.TextTruncate.AtEnd
	ThreatLabel.Font = Enum.Font.GothamBold
	ThreatLabel.TextSize = 11
	ThreatLabel.TextXAlignment = Enum.TextXAlignment.Left
	ThreatLabel.TextColor3 = GW2.GoldText
	ThreatLabel.Text = ""
	ThreatLabel.ZIndex = 15
	ThreatLabel.Parent = Body

	local CounterLabel = Instance.new("TextLabel")
	CounterLabel.Name = "WaveCounterLabel"
	CounterLabel.LayoutOrder = 3
	CounterLabel.BackgroundTransparency = 1
	CounterLabel.Size = UDim2.fromScale(1, 0)
	CounterLabel.AutomaticSize = Enum.AutomaticSize.Y
	CounterLabel.TextWrapped = true
	CounterLabel.TextTruncate = Enum.TextTruncate.AtEnd
	CounterLabel.Font = Enum.Font.GothamMedium
	CounterLabel.TextSize = 11
	CounterLabel.TextXAlignment = Enum.TextXAlignment.Left
	CounterLabel.TextColor3 = GW2.CyanText
	CounterLabel.Text = ""
	CounterLabel.ZIndex = 15
	CounterLabel.Parent = Body

	updateResponsivePreviewScale()

	local refreshPendingFn: (() -> ())? = nil
	cardTrove:Connect(ToggleBtn.MouseButton1Click, function()
		hasUserToggled = true
		isCollapsed = not isCollapsed
		updateResponsivePreviewScale()
		if refreshPendingFn then
			refreshPendingFn()
		end
	end)

	-- Résout dynamiquement le nom court d'un zombie parmi les 25 espèces de `GameConfig.ZOMBIES`
	local function resolveZombieDisplayName(zombieId: string, serverLabel: string?): string
		local zombiesMap = if typeof(GameConfig) == "table" then GameConfig.ZOMBIES else nil
		local zCfg = if typeof(zombiesMap) == "table" then zombiesMap[zombieId] else nil
		local rawName = if typeof(zCfg) == "table"
				and type(zCfg.name) == "string"
				and zCfg.name ~= ""
			then zCfg.name
			elseif type(serverLabel) == "string" and serverLabel ~= "" and serverLabel ~= zombieId then serverLabel
			else zombieId
		local shortName = string.gsub(rawName, "^Zombie%s+", "")
		return shortName
	end

	-- Résout un conseil de contre intelligent basé sur les 25 zombies + roster 21 plantes
	local function buildSmartCounterText(
		countsById: { [string]: number },
		mutations: { any },
		baseServerTip: string
	): string
		local priorityId: string? = nil
		for _, candidateId in ipairs(ZOMBIE_COUNTER_PRIORITY) do
			if (countsById[candidateId] or 0) > 0 then
				priorityId = candidateId
				break
			end
		end

		local adviceMap = if typeof(GameConfig) == "table" then GameConfig.ZOMBIE_COUNTER_ADVICE else nil
		local plantsMap = if typeof(GameConfig) == "table" then GameConfig.PLANTS else nil
		local advice = if priorityId and typeof(adviceMap) == "table" then adviceMap[priorityId] else nil

		local mutList: { string } = {}
		for _, m in ipairs(mutations) do
			if type(m) == "string" and m ~= "" then
				table.insert(mutList, m)
			end
		end

		if advice and priorityId and priorityId ~= "ZombieBasique" then
			local plantCfg = if typeof(plantsMap) == "table" and type(advice.speciesId) == "string"
				then plantsMap[advice.speciesId]
				else nil
			local plantName = if typeof(plantCfg) == "table" and type(plantCfg.name) == "string"
				then plantCfg.name
				else tostring(advice.speciesId or "Plante adaptée")
			local zombieName = resolveZombieDisplayName(priorityId, nil)
			local elemTag = if type(advice.element) == "string" and advice.element ~= ""
				then (" [" .. advice.element .. "]")
				else ""
			local rosterLine = string.format("🎯 %s%s vs %s", plantName, elemTag, zombieName)
			if #mutList > 0 and baseServerTip ~= "" then
				return trimText(
					string.format("%s • %s", baseServerTip, rosterLine),
					if isCompactViewport then 96 else 145
				)
			end
			local detailText = if type(advice.reasonText) == "string" and not isCompactViewport
				then (" — " .. advice.reasonText)
				else ""
			return trimText(rosterLine .. detailText, if isCompactViewport then 96 else 145)
		end

		if baseServerTip ~= "" then
			return trimText(baseServerTip, if isCompactViewport then 96 else 145)
		end
		return ""
	end

	-- Met à jour la carte à partir de `state.nextWavePreview` et masque durant le combat / modaux / tiroir Menu
	local function refresh()
		local state = ctx.GetState()
		if
			typeof(state) ~= "table"
			or state.waveActive == true
			or state.gameOver == true
			or ctx.IsAnyModalOpen() == true
			or (ctx.IsMenuDrawerOpen ~= nil and ctx.IsMenuDrawerOpen() == true)
		then
			WavePreviewCard.Visible = false
			return
		end

		local preview = state.nextWavePreview
		if typeof(preview) ~= "table" then
			WavePreviewCard.Visible = false
			return
		end

		local nextWave = math.max(1, math.floor(tonumber(preview.wave) or 1))
		local totalZombies = math.max(0, math.floor(tonumber(preview.totalZombies) or 0))
		local clearBonus = math.max(0, math.floor(tonumber(preview.clearBonus) or 50))
		local mutations = if typeof(preview.mutations) == "table" then preview.mutations else {}
		local hasMutations = #mutations > 0

		local countsById: { [string]: number } = {}
		local compParts: { string } = {}
		if typeof(preview.composition) == "table" then
			for _, item in ipairs(preview.composition) do
				if typeof(item) == "table" and (tonumber(item.count) or 0) > 0 then
					local zId = tostring(item.id or "")
					local cnt = math.floor(tonumber(item.count) or 0)
					if zId ~= "" then
						countsById[zId] = (countsById[zId] or 0) + cnt
					end
					local labelName = resolveZombieDisplayName(zId, if item.label then tostring(item.label) else nil)
					table.insert(compParts, string.format("%s ×%d", labelName, cnt))
				end
			end
		end

		local isBossWave = (preview.isBossWave == true) or ((countsById.ZombieBoss or 0) > 0)
		local hasMiniBoss = (preview.isMiniBossWave == true) or ((countsById.ZombieTitanChantier or 0) > 0)

		local isCompactPill = isCompactViewport and isCollapsed
		if isBossWave and hasMiniBoss then
			TitleLabel.Text = string.format("👑 BOSS + TITAN — V%d", nextWave)
		elseif isBossWave then
			TitleLabel.Text = if isCompactPill
				then string.format("👑 BOSS V%d", nextWave)
				else string.format("👑 BOSS — VAGUE %d", nextWave)
		elseif hasMiniBoss then
			TitleLabel.Text = if isCompactPill
				then string.format("🚜 TITAN V%d", nextWave)
				else string.format("🚜 MINI-BOSS — VAGUE %d", nextWave)
		else
			TitleLabel.Text = if isCompactPill
				then string.format("APERÇU V%d", nextWave)
				else string.format("APERÇU VAGUE %d", nextWave)
		end
		BonusLabel.Text = "+" .. UIHelpers.formatCash(clearBonus)

		if isBossWave then
			AccentBar.BackgroundColor3 = GW2.GoldText
			TitleLabel.TextColor3 = GW2.GoldText
		elseif hasMiniBoss then
			AccentBar.BackgroundColor3 = Color3.fromRGB(255, 168, 56)
			TitleLabel.TextColor3 = Color3.fromRGB(255, 188, 78)
		elseif hasMutations then
			AccentBar.BackgroundColor3 = GW2.RedText
			TitleLabel.TextColor3 = GW2.TextPrimary
		else
			AccentBar.BackgroundColor3 = GW2.GreenText
			TitleLabel.TextColor3 = GW2.TextPrimary
		end

		local maxCompShown = if isCompactViewport then 4 else 6
		local compText: string
		if #compParts > maxCompShown then
			local shown: { string } = {}
			for idx = 1, maxCompShown do
				table.insert(shown, compParts[idx])
			end
			compText = string.format(
				"%d zombies : %s +%d types",
				totalZombies,
				table.concat(shown, " • "),
				#compParts - maxCompShown
			)
		else
			compText = string.format("%d zombies : %s", totalZombies, table.concat(compParts, " • "))
		end
		CompLabel.Text = trimText(compText, if isCompactViewport then 92 else 140)

		local mutSummary = tostring(preview.mutationSummary or "Aucune mutation")
		local domThreat = tostring(preview.dominantThreat or "")
		if hasMutations then
			ThreatLabel.TextColor3 = if isBossWave or hasMiniBoss then GW2.GoldText else GW2.RedText
			local threatRaw = if domThreat ~= ""
				then string.format("Menace : %s → %s", domThreat, mutSummary)
				else string.format("Menace : %s", mutSummary)
			ThreatLabel.Text = trimText(threatRaw, if isCompactViewport then 84 else 120)
		else
			ThreatLabel.TextColor3 = GW2.GreenText
			ThreatLabel.Text = trimText("Statut : " .. mutSummary, if isCompactViewport then 78 else 110)
		end

		local baseTip = tostring(preview.counterTip or "")
		local smartTip = buildSmartCounterText(countsById, mutations, baseTip)
		CounterLabel.Visible = smartTip ~= ""
		CounterLabel.Text = if smartTip ~= "" then ("Contre : " .. smartTip) else ""

		updateResponsivePreviewScale()
		Body.Visible = not isCollapsed
		WavePreviewCard.Visible = true
	end
	refreshPendingFn = refresh

	return {
		Card = WavePreviewCard,
		Refresh = refresh,
	}
end

return WavePreviewUI
