--!strict
--[[
	================================================================================
	MachineUIGenesFusionTabs.luau — Onglets 2 (Gènes/Banque) & 3 (Fusion ???) du Labo
	================================================================================
	Rôle dans Brainrot Garden :
	  - Construit intégralement les deux onglets secondaires du Labo d'Organes
	    (`GenesTab` et `FusionTab`) sur la charte sombre GW2 Moderne 2026 :
	      * Onglet Gènes : carte aperçu, grille des 6 gènes, file de loot & banque.
	      * Onglet Fusion : cartes Parents A/B, indice recettes secrètes, option
	        d'absorption dans A et CTA vert `FUSIONNER`.
	  - Retourne toutes les références de widgets pour pilotage par `MachineUI`.
	================================================================================
]]

local MachineUIHelpers = (require :: any)(script.Parent:WaitForChild("MachineUIHelpers"))

local WHITE_TEXT = MachineUIHelpers.WHITE_TEXT

local MachineUIGenesFusionTabs = {}

function MachineUIGenesFusionTabs.Build(deps: {
	ctx: any,
	UIHelpers: any,
	RightStageHost: Frame,
	Skin: any,
	GW2: any,
	H: any,
	fusionParentCardRefs: { any },
})
	local ctx = deps.ctx
	local UIHelpers = deps.UIHelpers
	local RightStageHost = deps.RightStageHost
	local Skin = deps.Skin
	local GW2 = deps.GW2
	local H = deps.H
	local fusionParentCardRefs = deps.fusionParentCardRefs

	local applyButtonVariant = H.applyButtonVariant
	local applySlotActive = H.applySlotActive
	local createPaddedContent = H.createPaddedContent
	local addTextSizeConstraint = H.addTextSizeConstraint
	local addTextOutline = H.addTextOutline

	local GenesPadding: UIPadding? = nil
	local MachinePreviewCardRef: Frame? = nil
	local GenesAndBankScrollRef: ScrollingFrame? = nil
	local FusionPadding: UIPadding? = nil
	local FusionDescCardRef: Frame? = nil
	local FusionParentsRowRef: Frame? = nil
	local HybridRecipeHintCardRef: Frame? = nil
	local AbsorbToggleBtnRef: TextButton? = nil
	local HybridizeButtonRef: TextButton? = nil
	local HybridBtnConstraintRef: UISizeConstraint? = nil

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

	return {
		GenesTab = GenesTab,
		GenesPadding = GenesPadding,
		MachinePreviewCardRef = MachinePreviewCardRef,
		PreviewOrganIconHost = PreviewOrganIconHost,
		PreviewOrganLabel = PreviewOrganLabel,
		PreviewStatsLabel = PreviewStatsLabel,
		PreviewRarityLabel = PreviewRarityLabel,
		PreviewConfirmBtn = PreviewConfirmBtn,
		GenesAndBankScroll = GenesAndBankScroll,
		GenesAndBankScrollRef = GenesAndBankScrollRef,
		FusionTab = FusionTab,
		FusionPadding = FusionPadding,
		FusionDescCardRef = FusionDescCardRef,
		FusionParentsRowRef = FusionParentsRowRef,
		HybridParentABtn = HybridParentABtn,
		HybridParentBBtn = HybridParentBBtn,
		ParentAPortraitHost = ParentAPortraitHost,
		ParentANameLabel = ParentANameLabel,
		ParentBPortraitHost = ParentBPortraitHost,
		ParentBNameLabel = ParentBNameLabel,
		UseActiveABtn = UseActiveABtn,
		UseActiveBBtn = UseActiveBBtn,
		HybridRecipeHintCard = HybridRecipeHintCard,
		HybridRecipeHintCardRef = HybridRecipeHintCardRef,
		HybridRecipeHintLabel = HybridRecipeHintLabel,
		AbsorbToggleBtn = AbsorbToggleBtn,
		AbsorbToggleBtnRef = AbsorbToggleBtnRef,
		HybridizeButton = HybridizeButton,
		HybridizeButtonRef = HybridizeButtonRef,
		HybridBtnConstraintRef = HybridBtnConstraintRef,
	}
end

return MachineUIGenesFusionTabs
