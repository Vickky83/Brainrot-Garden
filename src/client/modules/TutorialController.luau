--!strict
--[[
	================================================================================
	TutorialController.luau — Tutoriel Interactif 60 s vers la 1re Greffe (Étape 30)
	================================================================================
	Rôle dans Brainrot Garden (Direction Artistique « GW2 Moderne 2026 ») :
	  1. Affiche un bandeau d'objectif ultra-compact (1 ligne, acier-menthe riveté
	     + bleu-ardoise profond mat + pastille étape jaune-or + bouton discret
	     `Passer`), zéro fond blanc et zéro pavé de texte.
	  2. Pilote le déblocage progressif du HUD via `ctx.SetTutorialHudStage(stage)` :
	     - Étapes 1–2 : TopBar + Hotbar uniquement (zéro distraction).
	     - Étape 3    : débloque le bouton `Labo` pour la 1re greffe.
	     - Étape 4+   : débloque le HUD complet (`Shop`, `Bonus`, `☰ Menu`).
	  3. Affiche un halo doré pulsant (`UIStroke`) sur le bouton HUD exactement
	     ciblé (slot Hotbar Tournesol/Pisto-Sigma/Hybride, `LANCER VAGUE`, `Labo`).
	  4. Trace un faisceau 3D doré (`Beam` + anneau sol translucide, 0 `Highlight`)
	     entre le joueur et une case libre recommandée de sa parcelle aux étapes 1 et 4.
	  5. Nettoie 100 % de ses instances et connexions via `Trove` dès la fin du tuto.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local DefaultThemeAssets = (require :: any)(SharedFolder:WaitForChild("UIThemeAssets"))
local GW2Components = (require :: any)(script.Parent:WaitForChild("GW2Components"))

export type TutorialContext = {
	LocalPlayer: Player,
	ScreenGui: ScreenGui,
	UIHelpers: any,
	UISkinHelper: any,
	UIThemeAssets: any?,
	Remotes: { [string]: RemoteEvent? }?,
	GetState: () -> any,
	GetSelectedSeedKey: () -> string?,
	IsAnyModalOpen: () -> boolean,
	SetTutorialHudStage: (stage: number) -> (),
	GetGuideTargets: (
	) -> {
		StartWaveButton: GuiObject?,
		MachineButton: GuiObject?,
		GetHotbarButtonBySeedKey: ((seedKey: string) -> GuiObject?)?,
		GetFirstHybridSeedKey: (() -> string?)?,
	},
}

export type TutorialHandle = {
	Update: (state: any) -> (),
	GetRecommendedTile: () -> BasePart?,
	IsActive: () -> boolean,
	Destroy: () -> (),
}

local TutorialController = {}

-- Libellés ultra-courts 1 ligne pour chacune des 4 étapes du parcours 60-90 s
local function resolveStepText(
	step: number,
	plantedSunflower: boolean,
	plantedPisto: boolean,
	isModalOpen: boolean,
	isCompact: boolean
): (string, string)
	if step <= 1 then
		if not plantedSunflower then
			return "1/4",
				if isCompact then "Pose 1 Tournesol (+60 $)" else "Pose un Tournesol sur une case libre (+60 $ offerts)"
		elseif not plantedPisto then
			return "1/4",
				if isCompact then "Pose 1 Pisto-Sigma (2) !" else "Sélectionne Pisto-Sigma (2) et pose-le devant !"
		end
		return "1/4", if isCompact then "Pose 1 plante en plus !" else "Pose une plante supplémentaire sur ta parcelle"
	elseif step == 2 then
		return "2/4", if isCompact then "Clique ▶ Vague 1 !" else "Clique sur LANCER VAGUE et défends ton jardin !"
	elseif step == 3 then
		if isModalOpen then
			return "3/4",
				if isCompact
					then "Choisis 1 organe et Greffe !"
					else "Choisis un organe puis clique sur GREFFER / FUSER !"
		end
		return "3/4",
			if isCompact then "Ouvre le Labo ⚙️ !" else "Ouvre le Labo à gauche pour greffer ton 1er organe !"
	end
	return "4/4",
		if isCompact then "Pose ton hybride !" else "Sélectionne ton hybride en bas et pose-le sur ton jardin !"
end

function TutorialController.Init(ctx: TutorialContext): TutorialHandle
	local LocalPlayer = ctx.LocalPlayer
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local UISkinHelper = ctx.UISkinHelper
	local UIThemeAssets = ctx.UIThemeAssets or DefaultThemeAssets
	local GW2 = GW2Components.GetPalette(UIThemeAssets)

	local rootTrove = Trove.new()
	local beamTrove = rootTrove:Extend()

	local isActive = false
	local currentStep = 5
	local currentPlantedSun = false
	local currentPlantedPisto = false
	local lastTutorialState: any = nil
	local lastAppliedHudStage = -1
	local recommendedTile: BasePart? = nil
	local tileScanAccum = 0

	-- Halo doré pulsant déplacé dynamiquement sur le bouton HUD ciblé
	local pulseHalo: UIStroke? = nil
	local currentHaloTarget: GuiObject? = nil

	-- Instances 3D du faisceau doré (uniquement en client, 0 Highlight)
	local beamFolder: Folder? = nil
	local guideBeam: Beam? = nil
	local beamStartAtt: Attachment? = nil
	local beamEndPart: Part? = nil
	local groundRing: Part? = nil

	-- ========================================================================
	-- 1. BANDEAU OBJECTIF COMPACT 1 LIGNE (GW2 MODERNE 2026)
	-- ========================================================================
	local TutorialBanner = Instance.new("Frame")
	TutorialBanner.Name = "TutorialBanner"
	TutorialBanner.AnchorPoint = Vector2.new(0.5, 0)
	TutorialBanner.Position = UDim2.new(0.5, 0, 0, 86)
	TutorialBanner.Size = UDim2.fromOffset(500, 44)
	TutorialBanner.BackgroundTransparency = 1
	TutorialBanner.Visible = false
	TutorialBanner.ZIndex = 18
	TutorialBanner.Parent = ScreenGui
	rootTrove:Add(TutorialBanner)

	UISkinHelper.ApplyPanelSkin(TutorialBanner, {
		sliceScale = 0.36,
		fallbackColor = GW2.SlatePanel,
		fallbackStroke = GW2.GoldBg,
		strokeThickness = 2,
	})

	local tutCompactGradient = Instance.new("UIGradient")
	tutCompactGradient.Name = "CandidatAGradient"
	tutCompactGradient.Rotation = 90
	tutCompactGradient.Color = ColorSequence.new(Color3.fromRGB(43, 65, 88), Color3.fromRGB(21, 34, 49))
	tutCompactGradient.Enabled = false
	tutCompactGradient.Parent = TutorialBanner

	local tutCompactCorner = Instance.new("UICorner")
	tutCompactCorner.Name = "CandidatACorner"
	tutCompactCorner.CornerRadius = UDim.new(0, 10)
	tutCompactCorner.Parent = TutorialBanner

	local tutCompactStroke = Instance.new("UIStroke")
	tutCompactStroke.Name = "CandidatAStroke"
	tutCompactStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	tutCompactStroke.Color = Color3.fromRGB(169, 189, 196)
	tutCompactStroke.Thickness = 1.8
	tutCompactStroke.Enabled = false
	tutCompactStroke.Parent = TutorialBanner

	local bannerScale = Instance.new("UIScale")
	bannerScale.Name = "ResponsiveScale"
	bannerScale.Scale = 1
	bannerScale.Parent = TutorialBanner

	local contentPadding: UIPadding? = nil
	local StepBadge: Frame
	local StepBadgeLabel: TextLabel
	local ObjectiveLabel: TextLabel
	local SkipBtn: TextButton
	local isCompactBanner = false

	local function refreshBannerTextFromState()
		if not isActive and lastTutorialState == nil then
			return
		end
		local badgeTxt, objTxt =
			resolveStepText(currentStep, currentPlantedSun, currentPlantedPisto, ctx.IsAnyModalOpen(), isCompactBanner)
		if StepBadgeLabel then
			StepBadgeLabel.Text = badgeTxt
		end
		if ObjectiveLabel then
			ObjectiveLabel.Text = objTxt
		end
	end

	local function updateResponsiveBanner()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local vpX = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize.X else ScreenGui.AbsoluteSize.X
		if vpY <= 0 then
			vpY = 1080
		end
		if vpX <= 0 then
			vpX = 1920
		end
		local guiY = ScreenGui.AbsoluteSize.Y
		local isCompact = (vpY > 0 and vpY < 450) or (guiY > 0 and guiY < 450)
		isCompactBanner = isCompact
		local sc = if isCompact then 0.85 elseif vpY < 640 then 0.88 else 1
		bannerScale.Scale = sc

		-- Style Candidat A unifié sur mobile compact (`#2B4158 -> #152231`, bordure acier `#A9BDC4`)
		local skinBg = TutorialBanner:FindFirstChild("__UISkinBg")
		local fbStroke = TutorialBanner:FindFirstChild("__UISkinFallbackStroke")
		if isCompact then
			TutorialBanner.BackgroundColor3 = Color3.new(1, 1, 1)
			TutorialBanner.BackgroundTransparency = 0.04
			tutCompactGradient.Enabled = true
			tutCompactStroke.Enabled = true
			if skinBg and skinBg:IsA("GuiObject") then
				skinBg.Visible = false
			end
			if fbStroke and fbStroke:IsA("UIStroke") then
				fbStroke.Enabled = false
			end
		else
			tutCompactGradient.Enabled = false
			tutCompactStroke.Enabled = false
			UISkinHelper.ApplyPanelSkin(TutorialBanner, {
				sliceScale = 0.36,
				fallbackColor = GW2.SlatePanel,
				fallbackStroke = GW2.GoldBg,
				strokeThickness = 2,
			})
			if skinBg and skinBg:IsA("GuiObject") then
				skinBg.Visible = UIThemeAssets.IsSkinEnabled()
			end
		end

		-- Sur mobile (`vpY < 450`), format compact dédié `310×34 px` (échelle `0.85`) sans aucune troncature `...`
		local targetW = if isCompact then 310 else math.clamp(math.floor((vpX / sc) * 0.56), 380, 520)
		local targetH = if isCompact then 34 else 44
		TutorialBanner.Size = UDim2.fromOffset(targetW, targetH)

		if contentPadding then
			contentPadding.PaddingTop = UDim.new(0, if isCompact then 4 else 6)
			contentPadding.PaddingBottom = UDim.new(0, if isCompact then 4 else 6)
			contentPadding.PaddingLeft = UDim.new(0, if isCompact then 8 else 10)
			contentPadding.PaddingRight = UDim.new(0, if isCompact then 8 else 10)
		end
		if StepBadge then
			StepBadge.Size = if isCompact then UDim2.fromOffset(38, 24) else UDim2.fromOffset(46, 28)
		end
		if SkipBtn then
			SkipBtn.Size = if isCompact then UDim2.fromOffset(54, 24) else UDim2.fromOffset(64, 28)
		end
		if ObjectiveLabel then
			ObjectiveLabel.Position = if isCompact then UDim2.new(0, 44, 0.5, 0) else UDim2.new(0, 54, 0.5, 0)
			ObjectiveLabel.Size = if isCompact then UDim2.new(1, -104, 1, 0) else UDim2.new(1, -126, 1, 0)
		end

		local bossBottomAttr = ScreenGui:GetAttribute("BossBarBottomY")
		local bossBottomY = if typeof(bossBottomAttr) == "number"
			then bossBottomAttr
			else (if isCompact then 70 else 90)
		local topY = bossBottomY + 2
		TutorialBanner.Position = UDim2.new(0.5, 0, 0, topY)

		local bannerBottomY = if TutorialBanner.Visible then (topY + math.round(targetH * sc)) else bossBottomY
		ScreenGui:SetAttribute("TutorialBannerBottomY", bannerBottomY)
		refreshBannerTextFromState()
	end
	local camInit = Workspace.CurrentCamera
	if camInit then
		rootTrove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateResponsiveBanner)
	end
	rootTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveBanner)
	rootTrove:Connect(ScreenGui:GetAttributeChangedSignal("BossBarBottomY"), updateResponsiveBanner)
	rootTrove:Connect(TutorialBanner:GetPropertyChangedSignal("Visible"), updateResponsiveBanner)

	-- Conteneur interne paddé (protège `__UISkinBg`)
	local Content = Instance.new("Frame")
	Content.Name = "Content"
	Content.BackgroundTransparency = 1
	Content.Size = UDim2.fromScale(1, 1)
	Content.ZIndex = 19
	Content.Parent = TutorialBanner
	contentPadding = UIHelpers.addPadding(Content, 6, 10, 6, 10)

	-- Pastille étape dorée (`1/4` .. `4/4`)
	StepBadge = Instance.new("Frame")
	StepBadge.Name = "StepBadge"
	StepBadge.AnchorPoint = Vector2.new(0, 0.5)
	StepBadge.Position = UDim2.fromScale(0, 0.5)
	StepBadge.Size = UDim2.fromOffset(46, 28)
	StepBadge.BackgroundColor3 = GW2.GoldBg
	StepBadge.BorderSizePixel = 0
	StepBadge.ZIndex = 20
	StepBadge.Parent = Content
	UIHelpers.addCorner(StepBadge, 7)
	UIHelpers.addStroke(StepBadge, Color3.fromRGB(122, 74, 8), 1.5, 0.1)

	StepBadgeLabel = Instance.new("TextLabel")
	StepBadgeLabel.Name = "Label"
	StepBadgeLabel.BackgroundTransparency = 1
	StepBadgeLabel.Size = UDim2.fromScale(1, 1)
	StepBadgeLabel.Font = Enum.Font.GothamBlack
	StepBadgeLabel.TextSize = 13
	StepBadgeLabel.TextColor3 = GW2.TextOnGold
	StepBadgeLabel.Text = "1/4"
	StepBadgeLabel.ZIndex = 21
	StepBadgeLabel.Parent = StepBadge

	-- Texte d'objectif court 1 ligne (sans jamais tronquer avec `...`)
	ObjectiveLabel = Instance.new("TextLabel")
	ObjectiveLabel.Name = "ObjectiveLabel"
	ObjectiveLabel.BackgroundTransparency = 1
	ObjectiveLabel.AnchorPoint = Vector2.new(0, 0.5)
	ObjectiveLabel.Position = UDim2.new(0, 54, 0.5, 0)
	ObjectiveLabel.Size = UDim2.new(1, -126, 1, 0)
	ObjectiveLabel.Font = Enum.Font.GothamBold
	ObjectiveLabel.TextScaled = true
	ObjectiveLabel.TextSize = 13
	ObjectiveLabel.TextXAlignment = Enum.TextXAlignment.Left
	ObjectiveLabel.TextTruncate = Enum.TextTruncate.None
	ObjectiveLabel.TextColor3 = GW2.TextPrimary
	ObjectiveLabel.Text = "Pose 1 Tournesol (+60 $)"
	ObjectiveLabel.ZIndex = 20
	ObjectiveLabel.Parent = Content

	local objTextConstraint = Instance.new("UITextSizeConstraint")
	objTextConstraint.MinTextSize = 10
	objTextConstraint.MaxTextSize = 13
	objTextConstraint.Parent = ObjectiveLabel
	GW2Components.AddTextStroke(ObjectiveLabel, GW2.InkOutline, 1.5, 0.1, "TutorialObjectiveStroke")

	-- Bouton discret « Passer » (ardoise mat, 100 % à l'intérieur du bandeau)
	SkipBtn = Instance.new("TextButton")
	SkipBtn.Name = "TutorialSkipButton"
	SkipBtn.AnchorPoint = Vector2.new(1, 0.5)
	SkipBtn.Position = UDim2.fromScale(1, 0.5)
	SkipBtn.Size = UDim2.fromOffset(64, 28)
	SkipBtn.AutoButtonColor = false
	SkipBtn.Font = Enum.Font.GothamBold
	SkipBtn.TextSize = 12
	SkipBtn.TextColor3 = GW2.TextPrimary
	SkipBtn.Text = "Passer"
	SkipBtn.ZIndex = 20
	SkipBtn.Parent = Content
	UISkinHelper.ApplyButtonSkin(SkipBtn, "Slate", { sliceScale = 0.34 })
	updateResponsiveBanner()

	rootTrove:Connect(SkipBtn.MouseButton1Click, function()
		local remotes = ctx.Remotes
		local tutRemote = if remotes then remotes.TutorialAction else nil
		if tutRemote then
			tutRemote:FireServer("Skip")
		end
	end)

	-- ========================================================================
	-- 2. HALO DORÉ PULSANT SUR LE BOUTON HUD CIBLÉ
	-- ========================================================================
	local function clearHalo()
		if pulseHalo then
			pulseHalo:Destroy()
			pulseHalo = nil
		end
		currentHaloTarget = nil
	end

	local function attachHaloTo(target: GuiObject?)
		if target == currentHaloTarget then
			return
		end
		clearHalo()
		if not target or target.Parent == nil then
			return
		end
		currentHaloTarget = target
		local stroke = Instance.new("UIStroke")
		stroke.Name = "__TutorialPulseHalo"
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = GW2.GoldBg
		stroke.Thickness = 3.5
		stroke.Transparency = 0.05
		stroke.Parent = target
		pulseHalo = stroke
	end

	-- ========================================================================
	-- 3. FAISCEAU 3D DORÉ (`Beam` + ANNEAU SOL) VERS UNE CASE LIBRE RECOMMANDÉE
	-- ========================================================================
	local function clearBeam3D()
		beamTrove:Clean()
		beamFolder = nil
		guideBeam = nil
		beamStartAtt = nil
		beamEndPart = nil
		groundRing = nil
	end

	local function ensureBeam3D()
		if beamFolder and beamFolder.Parent then
			return
		end
		clearBeam3D()

		local folder = Instance.new("Folder")
		folder.Name = "__ClientTutorialGuide3D"
		folder.Parent = Workspace
		beamTrove:Add(folder)
		beamFolder = folder

		local anchorStart = Instance.new("Part")
		anchorStart.Name = "BeamStartAnchor"
		anchorStart.Anchored = true
		anchorStart.CanCollide = false
		anchorStart.CanQuery = false
		anchorStart.CanTouch = false
		anchorStart.CastShadow = false
		anchorStart.Transparency = 1
		anchorStart.Size = Vector3.new(0.2, 0.2, 0.2)
		anchorStart.Parent = folder
		local att0 = Instance.new("Attachment")
		att0.Parent = anchorStart
		beamStartAtt = att0

		local anchorEnd = Instance.new("Part")
		anchorEnd.Name = "BeamEndAnchor"
		anchorEnd.Anchored = true
		anchorEnd.CanCollide = false
		anchorEnd.CanQuery = false
		anchorEnd.CanTouch = false
		anchorEnd.CastShadow = false
		anchorEnd.Transparency = 1
		anchorEnd.Size = Vector3.new(0.2, 0.2, 0.2)
		anchorEnd.Parent = folder
		local att1 = Instance.new("Attachment")
		att1.Parent = anchorEnd
		beamEndPart = anchorEnd

		-- Anneau plat doré posé sur la case recommandée (0 Highlight moteur)
		local ring = Instance.new("Part")
		ring.Name = "TutorialTileRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Material = Enum.Material.Neon
		ring.Color = GW2.GoldBg
		ring.Transparency = 0.45
		ring.Size = Vector3.new(0.14, 4.4, 4.4)
		ring.Parent = folder
		groundRing = ring

		local beam = Instance.new("Beam")
		beam.Name = "TutorialGuideBeam"
		beam.Attachment0 = att0
		beam.Attachment1 = att1
		beam.FaceCamera = true
		beam.Width0 = 0.35
		beam.Width1 = 0.55
		beam.LightEmission = 0.85
		beam.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 232, 118)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(116, 236, 118)),
		})
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.5, 0.10),
			NumberSequenceKeypoint.new(1, 0.35),
		})
		beam.CurveSize0 = 1.5
		beam.CurveSize1 = -1.5
		beam.Parent = folder
		guideBeam = beam
	end

	-- Trouve la meilleure case libre et débloquée sur la parcelle du joueur
	local function findRecommendedFreeTile(): BasePart?
		local state = ctx.GetState()
		if typeof(state) ~= "table" or not state.plotId then
			return nil
		end
		local plotName = "Plot_" .. tostring(state.plotId)
		local gw = Workspace:FindFirstChild("GameWorld")
		local plots = if gw then gw:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
		local plotModel = if plots then plots:FindFirstChild(plotName) else nil
		local tilesFolder = if plotModel then plotModel:FindFirstChild("Tiles") else nil
		if not tilesFolder then
			return nil
		end

		local currentTier = tonumber(state.parcelTier or state.unlockedTier) or 1
		-- Préfère colonne 1-2 pour le Tournesol (arrière) et colonne 3-4 pour Pisto-Sigma/Hybride (ligne 3 au centre)
		local wantCol = if currentStep <= 1 and not currentPlantedSun then 1 else 3
		local bestTile: BasePart? = nil
		local bestScore = math.huge

		for _, child in ipairs(tilesFolder:GetChildren()) do
			if child:IsA("BasePart") then
				local attrTier = tonumber(child:GetAttribute("ZoneTier") or child:GetAttribute("Tier")) or 1
				local attrUnlocked = child:GetAttribute("Unlocked")
				local unlocked = if typeof(attrUnlocked) == "boolean" then attrUnlocked else (attrTier <= currentTier)
				local occupied = (child:GetAttribute("Occupied") == true)
					or (child:GetAttribute("PlantId") ~= nil and child:GetAttribute("PlantId") ~= "")
				if unlocked and not occupied then
					local r = tonumber(child:GetAttribute("Row")) or 3
					local c = tonumber(child:GetAttribute("Col")) or 1
					local score = math.abs(r - 3) * 3 + math.abs(c - wantCol)
					if score < bestScore then
						bestScore = score
						bestTile = child
					end
				end
			end
		end
		return bestTile
	end

	-- Résout le bouton HUD à mettre en surbrillance selon l'étape courante
	local function resolveCurrentHaloTarget(): GuiObject?
		if not isActive or ctx.IsAnyModalOpen() then
			return nil
		end
		local targets = ctx.GetGuideTargets()
		if not targets then
			return nil
		end
		local selectedKey = ctx.GetSelectedSeedKey()

		if currentStep <= 1 then
			local wantedSeed = if not currentPlantedSun then "TournesolSkibidi" else "PistoSigma"
			if selectedKey ~= wantedSeed and targets.GetHotbarButtonBySeedKey then
				return targets.GetHotbarButtonBySeedKey(wantedSeed)
			end
			return nil
		elseif currentStep == 2 then
			return targets.StartWaveButton
		elseif currentStep == 3 then
			return targets.MachineButton
		elseif currentStep == 4 then
			local hybridKey = if targets.GetFirstHybridSeedKey then targets.GetFirstHybridSeedKey() else nil
			if hybridKey and selectedKey ~= hybridKey and targets.GetHotbarButtonBySeedKey then
				return targets.GetHotbarButtonBySeedKey(hybridKey)
			end
		end
		return nil
	end

	-- ========================================================================
	-- 4. MISE À JOUR PAR ÉTAT SERVEUR (`Update`) & BOUCLE ANIMATION (`RenderStepped`)
	-- ========================================================================
	local function applyVisualState()
		if not isActive then
			TutorialBanner.Visible = false
			updateResponsiveBanner()
			clearHalo()
			clearBeam3D()
			recommendedTile = nil
			if lastAppliedHudStage ~= 4 then
				lastAppliedHudStage = 4
				ctx.SetTutorialHudStage(4)
			end
			return
		end

		TutorialBanner.Visible = true
		updateResponsiveBanner()
		local badgeTxt, objTxt =
			resolveStepText(currentStep, currentPlantedSun, currentPlantedPisto, ctx.IsAnyModalOpen(), isCompactBanner)
		StepBadgeLabel.Text = badgeTxt
		ObjectiveLabel.Text = objTxt

		-- Déblocage progressif du HUD (`HudLayoutController.SetTutorialHudStage`)
		local targetHudStage = if currentStep <= 2 then 1 elseif currentStep == 3 then 3 else 4
		if targetHudStage ~= lastAppliedHudStage then
			lastAppliedHudStage = targetHudStage
			ctx.SetTutorialHudStage(targetHudStage)
		end

		attachHaloTo(resolveCurrentHaloTarget())
	end

	local function updateFromState(state: any)
		lastTutorialState = state
		local tut = if typeof(state) == "table" and typeof(state.tutorial) == "table" then state.tutorial else nil
		if not tut or tut.completed == true then
			isActive = false
			currentStep = 5
			applyVisualState()
			return
		end

		isActive = true
		currentStep = math.clamp(math.floor(tonumber(tut.step) or 1), 1, 4)
		currentPlantedSun = tut.plantedSunflower == true
		currentPlantedPisto = tut.plantedPisto == true
		tileScanAccum = 1.0 -- Force un rafraîchissement immédiat de la case libre
		applyVisualState()
	end

	-- Boucle légère 60 FPS : pulse du halo + position du Beam 3D
	rootTrove:Connect(RunService.RenderStepped, function(dt: number)
		if not isActive then
			return
		end

		local t = os.clock()
		-- Rafraîchit le texte (si une modale s'ouvre/ferme en étape 3) et la cible halo
		local badgeTxt, objTxt =
			resolveStepText(currentStep, currentPlantedSun, currentPlantedPisto, ctx.IsAnyModalOpen(), isCompactBanner)
		if StepBadgeLabel.Text ~= badgeTxt then
			StepBadgeLabel.Text = badgeTxt
		end
		if ObjectiveLabel.Text ~= objTxt then
			ObjectiveLabel.Text = objTxt
		end
		attachHaloTo(resolveCurrentHaloTarget())

		if pulseHalo then
			local wave = 0.5 + 0.5 * math.sin(t * 6.0)
			pulseHalo.Thickness = 2.8 + wave * 2.2
			pulseHalo.Transparency = 0.05 + (1 - wave) * 0.35
		end

		-- Faisceau 3D actif uniquement aux étapes 1 et 4 quand aucune modale n'est ouverte
		local needBeam = (currentStep <= 1 or currentStep == 4) and not ctx.IsAnyModalOpen()
		if not needBeam then
			if beamFolder then
				clearBeam3D()
			end
			recommendedTile = nil
			return
		end

		tileScanAccum += dt
		if tileScanAccum >= 0.45 or not recommendedTile or not recommendedTile.Parent then
			tileScanAccum = 0
			recommendedTile = findRecommendedFreeTile()
		end

		local char = LocalPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if not recommendedTile or not hrp or not hrp:IsA("BasePart") then
			if beamFolder then
				clearBeam3D()
			end
			return
		end

		ensureBeam3D()
		if beamStartAtt and beamStartAtt.Parent and beamStartAtt.Parent:IsA("BasePart") then
			(beamStartAtt.Parent :: BasePart).CFrame = hrp.CFrame
		end
		local topY = recommendedTile.Position.Y + recommendedTile.Size.Y * 0.5
		if beamEndPart then
			beamEndPart.CFrame = CFrame.new(
				recommendedTile.Position.X,
				topY + 0.8 + math.sin(t * 4.5) * 0.25,
				recommendedTile.Position.Z
			)
		end
		if groundRing then
			local pulseScale = 4.1 + math.sin(t * 5.0) * 0.35
			groundRing.Size = Vector3.new(0.14, pulseScale, pulseScale)
			groundRing.CFrame = CFrame.new(recommendedTile.Position.X, topY + 0.09, recommendedTile.Position.Z)
				* CFrame.Angles(0, 0, math.rad(90))
		end
		if guideBeam then
			guideBeam.Enabled = true
		end
	end)

	return {
		Update = updateFromState,
		GetRecommendedTile = function(): BasePart?
			if isActive and (currentStep <= 1 or currentStep == 4) then
				return recommendedTile
			end
			return nil
		end,
		IsActive = function(): boolean
			return isActive
		end,
		Destroy = function()
			clearHalo()
			clearBeam3D()
			rootTrove:Clean()
		end,
	}
end

return TutorialController
