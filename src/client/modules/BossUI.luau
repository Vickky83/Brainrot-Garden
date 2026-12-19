--!strict
--[[
	================================================================================
	BossUI.luau — Barre de PV du Boss & Coffre « 1 parmi 3 » (Étape 18)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle et son interface de manière claire.

	Rôle du module :
	  - Afficher une barre de vie dédiée en haut de l'écran (`BossBarFrame`) dès
	    qu'un Méga-Zombie Boss apparaît sur la parcelle du joueur.
	  - Afficher une fenêtre modale `BossChestPanel` (« 1 graine au choix parmi 3 »)
	    lorsque le joueur bat un Boss, avec rareté, catégorie V1.0, gènes, résumé
	    de stats et protection anti-double-clic à l'envoi sur `ClaimBossChest`.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type BossUIContext = {
	ScreenGui: ScreenGui,
	UIHelpers: any,
	GameConfig: any,
	Remotes: {
		ClaimBossChest: RemoteEvent?,
		VisualFX: RemoteEvent?,
	},
	CloseAllPanels: (() -> ())?,
	OnChestVisibilityChanged: (() -> ())?,
}

local BossUI = {}

local ELEMENT_ICONS: { [string]: string } = {
	Feu = "🔥",
	Gel = "❄️",
	Acide = "🧪",
	Brainrot = "🌀",
	Neutre = "🌿",
}

function BossUI.Init(ctx: BossUIContext)
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local COLORS = UIHelpers.COLORS
	local GameConfig = ctx.GameConfig

	local uiTrove = Trove.new()

	-- ========================================================================
	-- 1) Barre de PV du Boss en haut d'écran (`BossBarFrame`)
	-- ========================================================================
	local BossBarFrame = Instance.new("Frame")
	BossBarFrame.Name = "BossBarFrame"
	BossBarFrame.AnchorPoint = Vector2.new(0.5, 0)
	BossBarFrame.Position = UDim2.new(0.5, 0, 0, 74)
	BossBarFrame.Size = UDim2.new(0.46, 0, 0, 44)
	BossBarFrame.BackgroundColor3 = COLORS.PanelBg
	BossBarFrame.BackgroundTransparency = 0.08
	BossBarFrame.Visible = false
	BossBarFrame.ZIndex = 18
	BossBarFrame.Parent = ScreenGui
	uiTrove:Add(BossBarFrame)
	UIHelpers.addCorner(BossBarFrame, 12)
	local barStroke = UIHelpers.addStroke(BossBarFrame, COLORS.AccentPurple, 2)
	local barPadding = UIHelpers.addPadding(BossBarFrame, 5, 12, 5, 12)

	local barGradient = Instance.new("UIGradient")
	barGradient.Name = "CandidatAGradient"
	barGradient.Rotation = 90
	barGradient.Color = ColorSequence.new(Color3.fromRGB(43, 65, 88), Color3.fromRGB(21, 34, 49))
	barGradient.Enabled = false
	barGradient.Parent = BossBarFrame

	local barConstraint = Instance.new("UISizeConstraint")
	barConstraint.MinSize = Vector2.new(280, 42)
	barConstraint.MaxSize = Vector2.new(480, 48)
	barConstraint.Parent = BossBarFrame

	local BossTitleLabel = Instance.new("TextLabel")
	BossTitleLabel.Name = "BossTitleLabel"
	BossTitleLabel.BackgroundTransparency = 1
	BossTitleLabel.Position = UDim2.fromOffset(0, 0)
	BossTitleLabel.Size = UDim2.new(0.68, 0, 0, 18)
	BossTitleLabel.Font = Enum.Font.GothamBlack
	BossTitleLabel.TextScaled = true
	BossTitleLabel.TextSize = 13
	BossTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	BossTitleLabel.TextTruncate = Enum.TextTruncate.None
	BossTitleLabel.TextColor3 = COLORS.AccentGold
	BossTitleLabel.Text = "👑 Méga-Zombie Boss"
	BossTitleLabel.ZIndex = 19
	BossTitleLabel.Parent = BossBarFrame

	local bossTitleConstraint = Instance.new("UITextSizeConstraint")
	bossTitleConstraint.MinTextSize = 11
	bossTitleConstraint.MaxTextSize = 13
	bossTitleConstraint.Parent = BossTitleLabel

	local bossTitleStroke = Instance.new("UIStroke")
	bossTitleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	bossTitleStroke.Color = Color3.fromRGB(16, 22, 34)
	bossTitleStroke.Thickness = 1.6
	bossTitleStroke.Transparency = 0.06
	bossTitleStroke.Parent = BossTitleLabel

	local BossHpTextLabel = Instance.new("TextLabel")
	BossHpTextLabel.Name = "BossHpTextLabel"
	BossHpTextLabel.BackgroundTransparency = 1
	BossHpTextLabel.Position = UDim2.fromScale(0.68, 0)
	BossHpTextLabel.Size = UDim2.new(0.32, 0, 0, 18)
	BossHpTextLabel.Font = Enum.Font.GothamBlack
	BossHpTextLabel.TextScaled = true
	BossHpTextLabel.TextSize = 12
	BossHpTextLabel.TextXAlignment = Enum.TextXAlignment.Right
	BossHpTextLabel.TextTruncate = Enum.TextTruncate.None
	BossHpTextLabel.TextColor3 = COLORS.TextPrimary
	BossHpTextLabel.Text = "0 / 0"
	BossHpTextLabel.ZIndex = 19
	BossHpTextLabel.Parent = BossBarFrame

	local bossHpConstraint = Instance.new("UITextSizeConstraint")
	bossHpConstraint.MinTextSize = 11
	bossHpConstraint.MaxTextSize = 13
	bossHpConstraint.Parent = BossHpTextLabel

	local bossHpStroke = Instance.new("UIStroke")
	bossHpStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	bossHpStroke.Color = Color3.fromRGB(16, 22, 34)
	bossHpStroke.Thickness = 1.6
	bossHpStroke.Transparency = 0.06
	bossHpStroke.Parent = BossHpTextLabel

	local BossHpTrack = Instance.new("Frame")
	BossHpTrack.Name = "BossHpTrack"
	BossHpTrack.Position = UDim2.fromOffset(0, 21)
	BossHpTrack.Size = UDim2.new(1, 0, 0, 12)
	BossHpTrack.BackgroundColor3 = Color3.fromRGB(34, 24, 44)
	BossHpTrack.BorderSizePixel = 0
	BossHpTrack.ZIndex = 19
	BossHpTrack.Parent = BossBarFrame
	UIHelpers.addCorner(BossHpTrack, 6)

	local BossHpFill = Instance.new("Frame")
	BossHpFill.Name = "BossHpFill"
	BossHpFill.Size = UDim2.fromScale(1, 1)
	BossHpFill.BackgroundColor3 = Color3.new(1, 1, 1)
	BossHpFill.BorderSizePixel = 0
	BossHpFill.ZIndex = 20
	BossHpFill.Parent = BossHpTrack
	UIHelpers.addCorner(BossHpFill, 6)

	local bossHpGrad = Instance.new("UIGradient")
	bossHpGrad.Name = "BossHpGradient"
	bossHpGrad.Rotation = 90
	bossHpGrad.Color = ColorSequence.new(Color3.fromRGB(255, 82, 158), Color3.fromRGB(198, 33, 101))
	bossHpGrad.Parent = BossHpFill

	local lastBossData: any = nil

	-- Formate les libellés de la barre Boss sans jamais tronquer avec `...`
	local function formatBossBarTexts(isCompact: boolean)
		if typeof(lastBossData) ~= "table" or lastBossData.active ~= true then
			return
		end
		local hp = math.max(0, tonumber(lastBossData.hp) or 0)
		local maxHp = math.max(1, tonumber(lastBossData.maxHp) or 1)
		local rawName = tostring(lastBossData.name or "👑 Méga-Zombie Boss")
		local rawMut = if type(lastBossData.mutations) == "string" then lastBossData.mutations else ""

		local mutSuffix = ""
		if rawMut ~= "" then
			local mutCount = 0
			for _ in string.gmatch(rawMut, "[^,%+]+") do
				mutCount += 1
			end
			if mutCount > 1 or (isCompact and #rawMut > 10) then
				mutSuffix = string.format(" • %d Mut.", math.max(1, mutCount))
			elseif #rawMut > 28 then
				local cleanedMut = string.gsub(rawMut, "%s*%b()", "")
				mutSuffix = " • " .. cleanedMut
			else
				mutSuffix = " • " .. rawMut
			end
		end

		local displayName = if isCompact then string.gsub(rawName, "Méga%-Zombie Boss", "Méga-Boss") else rawName
		BossTitleLabel.Text = displayName .. mutSuffix
		BossHpTextLabel.Text = if isCompact
			then string.format("%d / %d", math.round(hp), math.round(maxHp))
			else string.format("%d / %d PV", math.round(hp), math.round(maxHp))
	end

	-- Ajuste la taille de la barre Boss sur petit mobile (`800×360`) sous `MiniCompassBottomY` et publie `BossBarBottomY`
	local function updateResponsiveBossBar()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local isCompact = vpY > 0 and vpY < 450
		-- Ancrage dynamique juste sous la carte d'objectif permanente (`MiniCompassBottomY`, haut de Zone 2)
		local compassBottom = tonumber(ScreenGui:GetAttribute("MiniCompassBottomY")) or (if isCompact then 38 else 52)
		local bossTop = compassBottom + 4
		local bossHeight = if isCompact then 32 else 54

		-- Style Candidat A unifié sur Mobile ET PC : dégradé ardoise `#2B4158 -> #152231` + bordure acier `#A9BDC4`
		BossBarFrame.BackgroundColor3 = Color3.new(1, 1, 1)
		BossBarFrame.BackgroundTransparency = if isCompact then 0 else 0.02
		barGradient.Enabled = true
		barStroke.Color = Color3.fromRGB(169, 189, 196)
		barStroke.Thickness = if isCompact then 2 else 2.4
		BossHpTrack.BackgroundColor3 = Color3.fromRGB(14, 24, 36) -- #0E1824

		if isCompact then
			BossBarFrame.Position = UDim2.new(0.5, 0, 0, bossTop)
			BossBarFrame.Size = UDim2.new(0.38, 0, 0, bossHeight)
			barConstraint.MinSize = Vector2.new(236, 32)
			barConstraint.MaxSize = Vector2.new(304, 32)
			barPadding.PaddingTop = UDim.new(0, 4)
			barPadding.PaddingBottom = UDim.new(0, 4)
			barPadding.PaddingLeft = UDim.new(0, 10)
			barPadding.PaddingRight = UDim.new(0, 10)
			BossTitleLabel.Size = UDim2.new(0.56, 0, 0, 14)
			bossTitleConstraint.MinTextSize = 11
			bossTitleConstraint.MaxTextSize = 13
			BossHpTextLabel.Position = UDim2.fromScale(0.56, 0)
			BossHpTextLabel.Size = UDim2.new(0.44, 0, 0, 14)
			bossHpConstraint.MinTextSize = 11
			bossHpConstraint.MaxTextSize = 13
			BossHpTrack.Position = UDim2.fromOffset(0, 16)
			BossHpTrack.Size = UDim2.new(1, 0, 0, 7)
		else
			BossBarFrame.Position = UDim2.new(0.5, 0, 0, bossTop)
			BossBarFrame.Size = UDim2.new(0.42, 0, 0, bossHeight)
			barConstraint.MinSize = Vector2.new(420, 52)
			barConstraint.MaxSize = Vector2.new(600, 56)
			barPadding.PaddingTop = UDim.new(0, 6)
			barPadding.PaddingBottom = UDim.new(0, 6)
			barPadding.PaddingLeft = UDim.new(0, 14)
			barPadding.PaddingRight = UDim.new(0, 14)
			BossTitleLabel.Size = UDim2.new(0.68, 0, 0, 20)
			BossTitleLabel.TextSize = 16
			bossTitleConstraint.MinTextSize = 13
			bossTitleConstraint.MaxTextSize = 17
			BossHpTextLabel.Position = UDim2.fromScale(0.68, 0)
			BossHpTextLabel.Size = UDim2.new(0.32, 0, 0, 20)
			BossHpTextLabel.TextSize = 15
			bossHpConstraint.MinTextSize = 12
			bossHpConstraint.MaxTextSize = 16
			BossHpTrack.Position = UDim2.fromOffset(0, 26)
			BossHpTrack.Size = UDim2.new(1, 0, 0, 14)
		end
		formatBossBarTexts(isCompact)
		-- Ne publie jamais 0 afin que TutorialController et VisualFXController s'ancrent sous MiniCompass
		ScreenGui:SetAttribute("BossBarBottomY", if BossBarFrame.Visible then (bossTop + bossHeight) else compassBottom)
	end

	updateResponsiveBossBar()
	local camInit = Workspace.CurrentCamera
	if camInit then
		uiTrove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateResponsiveBossBar)
	end
	uiTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveBossBar)
	uiTrove:Connect(ScreenGui:GetAttributeChangedSignal("MiniCompassBottomY"), updateResponsiveBossBar)
	uiTrove:Connect(BossBarFrame:GetPropertyChangedSignal("Visible"), updateResponsiveBossBar)
	uiTrove:Connect(BossBarFrame.Destroying, function()
		uiTrove:Clean()
	end)

	local wasBossBarActive = false

	local function updateBossBar(data: any)
		lastBossData = data
		if typeof(data) ~= "table" or data.active ~= true then
			wasBossBarActive = false
			BossBarFrame.Visible = false
			return
		end
		if not wasBossBarActive then
			wasBossBarActive = true
			if Players.LocalPlayer then
				Players.LocalPlayer:SetAttribute("__LastBossArrivalAt", os.clock())
			end
			AudioManager.PlayWorldEvent("BossArrival", {})
		end
		local hp = math.max(0, tonumber(data.hp) or 0)
		local maxHp = math.max(1, tonumber(data.maxHp) or 1)
		local ratio = math.clamp(hp / maxHp, 0, 1)

		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local isCompact = vpY > 0 and vpY < 450
		formatBossBarTexts(isCompact)
		BossBarFrame.Visible = true

		TweenService:Create(BossHpFill, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(ratio, 1),
		}):Play()
	end

	-- ========================================================================
	-- 2) Fenêtre Coffre de Boss « 1 graine parmi 3 » (`BossChestPanel`)
	-- ========================================================================
	local BossChestPanel = Instance.new("Frame")
	BossChestPanel.Name = "BossChestPanel"
	BossChestPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	BossChestPanel.Position = UDim2.fromScale(0.5, 0.5)
	BossChestPanel.Size = UDim2.fromScale(0.76, 0.62)
	BossChestPanel.BackgroundColor3 = COLORS.PanelBg
	BossChestPanel.BackgroundTransparency = 0.04
	BossChestPanel.Visible = false
	BossChestPanel.ZIndex = 45
	BossChestPanel.Parent = ScreenGui
	UIHelpers.addCorner(BossChestPanel, 18)
	UIHelpers.addStroke(BossChestPanel, COLORS.AccentGold, 2.5)
	local chestPadding = UIHelpers.addPadding(BossChestPanel, 14, 16, 14, 16)

	local chestConstraint = Instance.new("UISizeConstraint")
	chestConstraint.MinSize = Vector2.new(440, 310)
	chestConstraint.MaxSize = Vector2.new(800, 420)
	chestConstraint.Parent = BossChestPanel

	local ChestHeader = Instance.new("TextLabel")
	ChestHeader.Name = "ChestHeader"
	ChestHeader.BackgroundTransparency = 1
	ChestHeader.Size = UDim2.new(1, 0, 0, 30)
	ChestHeader.Font = Enum.Font.GothamBlack
	ChestHeader.TextScaled = true
	ChestHeader.TextSize = 20
	ChestHeader.TextColor3 = COLORS.AccentGold
	ChestHeader.Text = "👑 COFFRE DE BOSS — Choisis 1 Graine parmi 3"
	ChestHeader.ZIndex = 46
	ChestHeader.Parent = BossChestPanel

	local chestHeaderConstraint = Instance.new("UITextSizeConstraint")
	chestHeaderConstraint.MinTextSize = 11
	chestHeaderConstraint.MaxTextSize = 20
	chestHeaderConstraint.Parent = ChestHeader

	local ChestSub = Instance.new("TextLabel")
	ChestSub.Name = "ChestSub"
	ChestSub.BackgroundTransparency = 1
	ChestSub.Position = UDim2.fromOffset(0, 30)
	ChestSub.Size = UDim2.new(1, 0, 0, 18)
	ChestSub.Font = Enum.Font.GothamMedium
	ChestSub.TextSize = 12
	ChestSub.TextTruncate = Enum.TextTruncate.AtEnd
	ChestSub.TextColor3 = COLORS.TextMuted
	ChestSub.Text = "Sélectionne ta récompense génétique pour continuer."
	ChestSub.ZIndex = 46
	ChestSub.Parent = BossChestPanel

	local CardsRow = Instance.new("Frame")
	CardsRow.Name = "CardsRow"
	CardsRow.BackgroundTransparency = 1
	CardsRow.Position = UDim2.fromOffset(0, 54)
	CardsRow.Size = UDim2.new(1, 0, 1, -56)
	CardsRow.ZIndex = 46
	CardsRow.Parent = BossChestPanel

	local CardsLayout = Instance.new("UIListLayout")
	CardsLayout.FillDirection = Enum.FillDirection.Horizontal
	CardsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	CardsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	CardsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	CardsLayout.Padding = UDim.new(0, 12)
	CardsLayout.Parent = CardsRow

	local isCompactChest = false
	local function updateResponsiveChestLayout()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local guiH = ScreenGui.AbsoluteSize.Y
		isCompactChest = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)
		if isCompactChest then
			BossChestPanel.Size = UDim2.fromScale(0.94, 0.92)
			chestConstraint.MinSize = Vector2.new(310, 248)
			chestConstraint.MaxSize = Vector2.new(760, 330)
			chestPadding.PaddingTop = UDim.new(0, 8)
			chestPadding.PaddingBottom = UDim.new(0, 8)
			chestPadding.PaddingLeft = UDim.new(0, 10)
			chestPadding.PaddingRight = UDim.new(0, 10)
			ChestHeader.Size = UDim2.new(1, 0, 0, 24)
			ChestSub.Position = UDim2.fromOffset(0, 24)
			ChestSub.Size = UDim2.new(1, 0, 0, 16)
			ChestSub.TextSize = 11
			CardsRow.Position = UDim2.fromOffset(0, 44)
			CardsRow.Size = UDim2.new(1, 0, 1, -46)
			CardsLayout.Padding = UDim.new(0, 8)
		else
			BossChestPanel.Size = UDim2.fromScale(0.76, 0.62)
			chestConstraint.MinSize = Vector2.new(440, 310)
			chestConstraint.MaxSize = Vector2.new(800, 420)
			chestPadding.PaddingTop = UDim.new(0, 14)
			chestPadding.PaddingBottom = UDim.new(0, 14)
			chestPadding.PaddingLeft = UDim.new(0, 16)
			chestPadding.PaddingRight = UDim.new(0, 16)
			ChestHeader.Size = UDim2.new(1, 0, 0, 30)
			ChestSub.Position = UDim2.fromOffset(0, 30)
			ChestSub.Size = UDim2.new(1, 0, 0, 18)
			ChestSub.TextSize = 12
			CardsRow.Position = UDim2.fromOffset(0, 54)
			CardsRow.Size = UDim2.new(1, 0, 1, -56)
			CardsLayout.Padding = UDim.new(0, 12)
		end
	end
	updateResponsiveChestLayout()
	uiTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveChestLayout)
	local camRefChest = Workspace.CurrentCamera
	if camRefChest then
		uiTrove:Connect(camRefChest:GetPropertyChangedSignal("ViewportSize"), updateResponsiveChestLayout)
	end

	local lastClaimTimestamp = 0
	local renderedChestKey = ""

	local function clearCards()
		for _, child in ipairs(CardsRow:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	local function refreshBossChest(chestData: any)
		local wasVisible = BossChestPanel.Visible
		if typeof(chestData) ~= "table" or type(chestData.choices) ~= "table" or #chestData.choices == 0 then
			BossChestPanel.Visible = false
			renderedChestKey = ""
			clearCards()
			if wasVisible and ctx.OnChestVisibilityChanged then
				ctx.OnChestVisibilityChanged()
			end
			return
		end

		local waveNum = tonumber(chestData.wave) or 5
		local chestKey = tostring(chestData.chestId or waveNum) .. "_" .. tostring(chestData.remainingCount or 1)
		if renderedChestKey == chestKey and BossChestPanel.Visible and #CardsRow:GetChildren() > 1 then
			return
		end
		renderedChestKey = chestKey
		clearCards()

		local remCount = tonumber(chestData.remainingCount) or 1
		local queueSuffix = if remCount > 1 then string.format(" (%d en attente)", remCount) else ""
		ChestHeader.Text = string.format("👑 COFFRE VAGUE %d — Choisis 1 Graine parmi 3%s", waveNum, queueSuffix)

		for idx, ch in ipairs(chestData.choices) do
			local rarity = tostring(ch.rarity or "Rare")
			local rarityColor = (GameConfig.SHOP_RARITY_COLORS and GameConfig.SHOP_RARITY_COLORS[rarity])
				or COLORS.AccentBlue
			local catId = tostring(ch.category or "BrainrotCore")
			local catMeta = GameConfig.CATEGORY_META and GameConfig.CATEGORY_META[catId]
			local catColor = if catMeta and catMeta.color then catMeta.color else COLORS.AccentPurple
			local catLabel = tostring(ch.categoryLabel or (catMeta and catMeta.label) or catId)

			local card = Instance.new("Frame")
			card.Name = "ChoiceCard_" .. tostring(idx)
			card.LayoutOrder = idx
			card.Size = UDim2.new(0.32, -4, 1, 0)
			card.BackgroundColor3 = COLORS.PanelBgAlt
			card.ZIndex = 47
			card.Parent = CardsRow
			UIHelpers.addCorner(card, 14)
			UIHelpers.addStroke(card, rarityColor, 2)
			local cardPad = if isCompactChest then 7 else 10
			UIHelpers.addPadding(card, cardPad, cardPad, cardPad, cardPad)

			local btnHeight = if isCompactChest then 30 else 36

			-- Zone info défilante au-dessus du bouton ClaimBtn pour zéro chevauchement même sur 800×360
			local infoScroll = Instance.new("ScrollingFrame")
			infoScroll.Name = "CardInfoScroll"
			infoScroll.BackgroundTransparency = 1
			infoScroll.BorderSizePixel = 0
			infoScroll.Size = UDim2.new(1, 0, 1, -(btnHeight + 6))
			infoScroll.ScrollBarThickness = 2
			infoScroll.ScrollBarImageColor3 = COLORS.Border
			infoScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			infoScroll.CanvasSize = UDim2.fromOffset(0, 0)
			infoScroll.ZIndex = 48
			infoScroll.Parent = card

			local infoLayout = Instance.new("UIListLayout")
			infoLayout.SortOrder = Enum.SortOrder.LayoutOrder
			infoLayout.Padding = UDim.new(0, if isCompactChest then 3 else 5)
			infoLayout.Parent = infoScroll

			local badgesRow = Instance.new("Frame")
			badgesRow.Name = "BadgesRow"
			badgesRow.LayoutOrder = 1
			badgesRow.BackgroundTransparency = 1
			badgesRow.Size = UDim2.new(1, 0, 0, if isCompactChest then 18 else 22)
			badgesRow.ZIndex = 48
			badgesRow.Parent = infoScroll

			local rarityBadge = Instance.new("TextLabel")
			rarityBadge.Size = UDim2.fromScale(0.46, 1)
			rarityBadge.BackgroundColor3 = rarityColor
			rarityBadge.Font = Enum.Font.GothamBlack
			rarityBadge.TextSize = if isCompactChest then 9 else 11
			rarityBadge.TextTruncate = Enum.TextTruncate.AtEnd
			rarityBadge.TextColor3 = Color3.new(1, 1, 1)
			rarityBadge.Text = string.upper(rarity)
			rarityBadge.ZIndex = 49
			rarityBadge.Parent = badgesRow
			UIHelpers.addCorner(rarityBadge, 6)

			local catBadge = Instance.new("TextLabel")
			catBadge.Position = UDim2.fromScale(0.5, 0)
			catBadge.Size = UDim2.fromScale(0.5, 1)
			catBadge.BackgroundColor3 = catColor
			catBadge.Font = Enum.Font.GothamBold
			catBadge.TextSize = if isCompactChest then 9 else 10
			catBadge.TextColor3 = Color3.new(1, 1, 1)
			catBadge.Text = catLabel
			catBadge.TextTruncate = Enum.TextTruncate.AtEnd
			catBadge.ZIndex = 49
			catBadge.Parent = badgesRow
			UIHelpers.addCorner(catBadge, 6)

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Name = "SeedNameLabel"
			nameLabel.LayoutOrder = 2
			nameLabel.BackgroundTransparency = 1
			nameLabel.Size = UDim2.fromScale(1, 0)
			nameLabel.AutomaticSize = Enum.AutomaticSize.Y
			nameLabel.Font = Enum.Font.GothamBlack
			nameLabel.TextSize = if isCompactChest then 12 else 14
			nameLabel.TextWrapped = true
			nameLabel.TextColor3 = COLORS.TextPrimary
			nameLabel.Text = tostring(ch.displayName or "Graine")
			nameLabel.ZIndex = 48
			nameLabel.Parent = infoScroll

			local elemStr = tostring(ch.element or "Neutre")
			local elemIcon = ELEMENT_ICONS[elemStr] or "🌿"
			local traitStr = tostring(ch.trait or "Aucun")
			local traitLine = if traitStr ~= "" and traitStr ~= "Aucun" then (" • ✨ " .. traitStr) else ""

			local elemLabel = Instance.new("TextLabel")
			elemLabel.Name = "ElemLabel"
			elemLabel.LayoutOrder = 3
			elemLabel.BackgroundTransparency = 1
			elemLabel.Size = UDim2.fromScale(1, 0)
			elemLabel.AutomaticSize = Enum.AutomaticSize.Y
			elemLabel.Font = Enum.Font.GothamBold
			elemLabel.TextSize = if isCompactChest then 10 else 12
			elemLabel.TextColor3 = COLORS.AccentBlue
			elemLabel.Text = string.format("%s %s%s", elemIcon, elemStr, traitLine)
			elemLabel.TextWrapped = true
			elemLabel.ZIndex = 48
			elemLabel.Parent = infoScroll

			local genes = if type(ch.genes) == "table" then ch.genes else {}
			local genesLabel = Instance.new("TextLabel")
			genesLabel.Name = "GenesLabel"
			genesLabel.LayoutOrder = 4
			genesLabel.BackgroundTransparency = 1
			genesLabel.Size = UDim2.fromScale(1, 0)
			genesLabel.AutomaticSize = Enum.AutomaticSize.Y
			genesLabel.Font = Enum.Font.GothamMedium
			genesLabel.TextSize = if isCompactChest then 10 else 11
			genesLabel.TextWrapped = true
			genesLabel.TextColor3 = COLORS.TextMuted
			genesLabel.Text = string.format(
				"🧬 Dég Nv.%d • Cad Nv.%d • Vit Nv.%d • Rdt Nv.%d",
				tonumber(genes.Degats) or 1,
				tonumber(genes.Cadence) or 1,
				tonumber(genes.Vitalite) or 1,
				tonumber(genes.Rendement) or 1
			)
			genesLabel.ZIndex = 48
			genesLabel.Parent = infoScroll

			local statsLabel = Instance.new("TextLabel")
			statsLabel.Name = "StatsLabel"
			statsLabel.LayoutOrder = 5
			statsLabel.BackgroundTransparency = 1
			statsLabel.Size = UDim2.fromScale(1, 0)
			statsLabel.AutomaticSize = Enum.AutomaticSize.Y
			statsLabel.Font = Enum.Font.GothamBold
			statsLabel.TextSize = if isCompactChest then 10 else 11
			statsLabel.TextWrapped = true
			statsLabel.TextColor3 = COLORS.AccentLime
			statsLabel.Text = tostring(ch.statsSummary or "")
			statsLabel.ZIndex = 48
			statsLabel.Parent = infoScroll

			local claimBtn = Instance.new("TextButton")
			claimBtn.Name = "ClaimBtn"
			claimBtn.AnchorPoint = Vector2.new(0.5, 1)
			claimBtn.Position = UDim2.fromScale(0.5, 1)
			claimBtn.Size = UDim2.new(1, 0, 0, btnHeight)
			claimBtn.BackgroundColor3 = COLORS.AccentGreen
			claimBtn.Font = Enum.Font.GothamBlack
			claimBtn.TextSize = if isCompactChest then 12 else 14
			claimBtn.TextColor3 = Color3.new(1, 1, 1)
			claimBtn.Text = "✨ Choisir"
			claimBtn.ZIndex = 49
			claimBtn.Parent = card
			UIHelpers.addCorner(claimBtn, 10)
			UIHelpers.addStroke(claimBtn, Color3.new(1, 1, 1), 1.2, 0.7)

			local choiceIdx = tonumber(ch.index) or idx
			claimBtn.MouseButton1Click:Connect(function()
				local now = os.clock()
				if now - lastClaimTimestamp < 0.45 then
					return
				end
				lastClaimTimestamp = now
				AudioManager.PlayUI("Reward")
				if ctx.Remotes and ctx.Remotes.ClaimBossChest then
					ctx.Remotes.ClaimBossChest:FireServer(choiceIdx)
				end
			end)
		end

		if not wasVisible and ctx.CloseAllPanels then
			ctx.CloseAllPanels()
		end
		BossChestPanel.Visible = true
		if not wasVisible and ctx.OnChestVisibilityChanged then
			ctx.OnChestVisibilityChanged()
		end
	end

	-- Écoute des mises à jour temps réel de la barre de PV Boss via VisualFX
	if ctx.Remotes and ctx.Remotes.VisualFX then
		uiTrove:Connect(ctx.Remotes.VisualFX.OnClientEvent, function(arg1: any, arg2: any)
			if arg1 == "BossBarUpdate" then
				updateBossBar(arg2)
			end
		end)
	end

	return {
		BossBarFrame = BossBarFrame,
		BossChestPanel = BossChestPanel,
		UpdateBossBar = updateBossBar,
		RefreshBossChest = refreshBossChest,
		IsChestOpen = function(): boolean
			return BossChestPanel.Visible
		end,
	}
end

return BossUI
