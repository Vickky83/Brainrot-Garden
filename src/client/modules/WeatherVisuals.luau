--!strict
--[[
	================================================================================
	WeatherVisuals.luau — Ambiances Météo Parcelle & Globale Client (Étape 19)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son fonctionnement côté client.

	Rôle du module :
	  - Détecter en direct sur quelle parcelle physique (`Plot_X`) se trouve le
	    personnage local (même s'il visite la parcelle d'un autre joueur).
	  - Donner la priorité visuelle à la météo de la parcelle visitée
	    (`Plot_X:GetAttribute("LocalWeatherId")`), puis se replier sur la météo
	    globale du serveur (`Workspace:GetAttribute("GlobalWeatherId")`), puis
	    restaurer proprement `Lighting` + `Atmosphere` + effets post-process.
	  - Afficher deux cartes HUD riches en haut à gauche (`LocalWeatherBadge` et
	    `GlobalWeatherBadge`) avec description et compte à rebours `MM:SS`,
	    ainsi que des particules 3D bien visibles autour du joueur.
	================================================================================
]]

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local VFXAssets = (require :: any)(SharedFolder:WaitForChild("VFXAssets"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))
local VFXManager = (require :: any)(script.Parent:WaitForChild("VFXManager"))

export type WeatherVisualsContext = {
	LocalPlayer: Player,
	ScreenGui: ScreenGui,
	UIHelpers: any,
	GameConfig: any,
	IsAnyModalOpen: (() -> boolean)?,
}

type AtmosphereProfile = {
	density: number,
	haze: number,
	glare: number,
	color: Color3,
	decay: Color3,
	bloomIntensity: number?,
	sunRaysIntensity: number?,
	saturation: number?,
	contrast: number?,
}

local ATMOSPHERE_PROFILES: { [string]: AtmosphereProfile } = {
	PluieFrutigerAero = {
		density = 0.36,
		haze = 2.5,
		glare = 0.25,
		color = Color3.fromRGB(135, 228, 255),
		decay = Color3.fromRGB(70, 170, 215),
		bloomIntensity = 0.65,
		sunRaysIntensity = 0.08,
		saturation = 0.22,
		contrast = 0.06,
	},
	PluieOrbes = {
		density = 0.28,
		haze = 1.8,
		glare = 0.6,
		color = Color3.fromRGB(255, 228, 130),
		decay = Color3.fromRGB(220, 175, 70),
		bloomIntensity = 0.85,
		sunRaysIntensity = 0.35,
		saturation = 0.25,
		contrast = 0.08,
	},
	BrouillardViolet = {
		density = 0.24,
		haze = 1.8,
		glare = 0.1,
		color = Color3.fromRGB(145, 72, 215),
		decay = Color3.fromRGB(75, 30, 120),
		bloomIntensity = 0.75,
		sunRaysIntensity = 0.02,
		saturation = 0.12,
		contrast = 0.12,
	},
	SprintZombie = {
		density = 0.44,
		haze = 4.0,
		glare = 0.35,
		color = Color3.fromRGB(235, 95, 70),
		decay = Color3.fromRGB(165, 50, 45),
		bloomIntensity = 0.7,
		sunRaysIntensity = 0.12,
		saturation = 0.2,
		contrast = 0.12,
	},
	BoostSolaire = {
		density = 0.25,
		haze = 1.4,
		glare = 0.75,
		color = Color3.fromRGB(255, 240, 175),
		decay = Color3.fromRGB(235, 195, 110),
		bloomIntensity = 0.85,
		sunRaysIntensity = 0.35,
		saturation = 0.24,
		contrast = 0.08,
	},
	BrainrotOverdrive = {
		density = 0.48,
		haze = 4.8,
		glare = 0.2,
		color = Color3.fromRGB(215, 60, 235),
		decay = Color3.fromRGB(115, 35, 155),
		bloomIntensity = 1.1,
		sunRaysIntensity = 0.04,
		saturation = 0.32,
		contrast = 0.15,
	},
	OrageCyberpunk = {
		density = 0.45,
		haze = 4.5,
		glare = 0.2,
		color = Color3.fromRGB(215, 55, 180),
		decay = Color3.fromRGB(95, 30, 130),
		bloomIntensity = 1.1,
		sunRaysIntensity = 0.04,
		saturation = 0.28,
		contrast = 0.16,
	},
	EclipseBrainrot = {
		density = 0.26,
		haze = 2.0,
		glare = 0.15,
		color = Color3.fromRGB(125, 58, 200),
		decay = Color3.fromRGB(58, 22, 105),
		bloomIntensity = 0.9,
		sunRaysIntensity = 0.02,
		saturation = 0.16,
		contrast = 0.16,
	},
	PluieCristal = {
		density = 0.34,
		haze = 2.6,
		glare = 0.45,
		color = Color3.fromRGB(155, 238, 255),
		decay = Color3.fromRGB(95, 195, 235),
		bloomIntensity = 0.85,
		sunRaysIntensity = 0.22,
		saturation = 0.18,
		contrast = 0.08,
	},
	SoleilFrutiger = {
		density = 0.28,
		haze = 1.8,
		glare = 0.65,
		color = Color3.fromRGB(165, 244, 255),
		decay = Color3.fromRGB(110, 205, 230),
		bloomIntensity = 0.85,
		sunRaysIntensity = 0.35,
		saturation = 0.26,
		contrast = 0.08,
	},
}

local COMPACT_WEATHER_NAMES: { [string]: string } = {
	OrageCyberpunk = "Orage Cyber",
	PluieFrutigerAero = "Pluie Aero",
	PluieOrbes = "Pluie Orbes",
	BrouillardViolet = "Brume Violette",
	SprintZombie = "Sprint Zombie",
	BoostSolaire = "Boost Solaire",
	BrainrotOverdrive = "Overdrive",
	EclipseBrainrot = "Éclipse",
	PluieCristal = "Pluie Cristal",
	SoleilFrutiger = "Soleil Aero",
}

local function resolveCompactWeatherName(weatherId: string, rawName: string): string
	local mapped = COMPACT_WEATHER_NAMES[weatherId]
	if mapped then
		return mapped
	end
	if #rawName <= 14 then
		return rawName
	end
	return string.sub(rawName, 1, 14)
end

local WeatherVisuals = {}

function WeatherVisuals.Init(ctx: WeatherVisualsContext)
	local LocalPlayer = ctx.LocalPlayer
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local COLORS = UIHelpers.COLORS
	local GameConfig = ctx.GameConfig

	-- Capture de l'éclairage ET de l'Atmosphere / post-process d'origine
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local createdAtmosphere = false
	if not atmosphere then
		local newAtm = Instance.new("Atmosphere")
		newAtm.Name = "Atmosphere"
		newAtm.Parent = Lighting
		atmosphere = newAtm
		createdAtmosphere = true
	end

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	local sunRays = Lighting:FindFirstChildOfClass("SunRaysEffect")

	local baselineLighting = {
		ClockTime = Lighting.ClockTime,
		FogColor = Lighting.FogColor,
		FogEnd = Lighting.FogEnd,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
	}

	local baselineAtmosphere = {
		Density = (atmosphere :: Atmosphere).Density,
		Haze = (atmosphere :: Atmosphere).Haze,
		Glare = (atmosphere :: Atmosphere).Glare,
		Color = (atmosphere :: Atmosphere).Color,
		Decay = (atmosphere :: Atmosphere).Decay,
	}

	local baselineBloom = if bloom then bloom.Intensity else 0.4
	local baselineSunRays = if sunRays then sunRays.Intensity else 0.15

	-- Gestionnaire Trove centralisé pour Lighting, ancres 3D, HUD et tâches de polling
	local uiTrove = Trove.new()

	local existingTint = Lighting:FindFirstChild("WeatherColorTint")
	if existingTint then
		existingTint:Destroy()
	end
	local colorTint = Instance.new("ColorCorrectionEffect")
	colorTint.Name = "WeatherColorTint"
	colorTint.TintColor = Color3.new(1, 1, 1)
	colorTint.Saturation = 0
	colorTint.Contrast = 0
	colorTint.Parent = Lighting
	uiTrove:Add(colorTint)

	-- Support aérien & support au sol pour des particules météo très visibles
	local existingPart = Workspace:FindFirstChild("LocalWeatherParticleAnchor")
	if existingPart then
		existingPart:Destroy()
	end
	local emitterAnchor = Instance.new("Part")
	emitterAnchor.Name = "LocalWeatherParticleAnchor"
	emitterAnchor.Size = Vector3.new(46, 1, 46)
	emitterAnchor.Transparency = 1
	emitterAnchor.Anchored = true
	emitterAnchor.CanCollide = false
	emitterAnchor.CanQuery = false
	emitterAnchor.CanTouch = false
	emitterAnchor.Parent = Workspace
	uiTrove:Add(emitterAnchor)

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Name = "WeatherParticles"
	particleEmitter.Enabled = false
	particleEmitter.Rate = 120
	particleEmitter.LightEmission = 0.85
	particleEmitter.Lifetime = NumberRange.new(1.2, 2.0)
	particleEmitter.Speed = NumberRange.new(26, 38)
	particleEmitter.EmissionDirection = Enum.NormalId.Bottom
	particleEmitter.Parent = emitterAnchor

	local existingGround = Workspace:FindFirstChild("LocalWeatherGroundAnchor")
	if existingGround then
		existingGround:Destroy()
	end
	local groundAnchor = Instance.new("Part")
	groundAnchor.Name = "LocalWeatherGroundAnchor"
	groundAnchor.Size = Vector3.new(42, 0.5, 42)
	groundAnchor.Transparency = 1
	groundAnchor.Anchored = true
	groundAnchor.CanCollide = false
	groundAnchor.CanQuery = false
	groundAnchor.CanTouch = false
	groundAnchor.Parent = Workspace
	uiTrove:Add(groundAnchor)

	local groundSplash = Instance.new("ParticleEmitter")
	groundSplash.Name = "GroundWeatherParticles"
	groundSplash.Enabled = false
	groundSplash.Rate = 55
	groundSplash.LightEmission = 0.9
	groundSplash.Lifetime = NumberRange.new(0.4, 0.8)
	groundSplash.Speed = NumberRange.new(3, 7)
	groundSplash.EmissionDirection = Enum.NormalId.Top
	groundSplash.Parent = groundAnchor

	-- ========================================================================
	-- Cartes d'information HUD en haut à gauche (`WeatherHudContainer`)
	-- ========================================================================
	uiTrove:Connect(ScreenGui.Destroying, function()
		uiTrove:Clean()
	end)

	local WeatherHudContainer = Instance.new("Frame")
	WeatherHudContainer.Name = "WeatherHudContainer"
	WeatherHudContainer.Position = UDim2.fromOffset(14, 74)
	WeatherHudContainer.Size = UDim2.fromOffset(350, 128)
	WeatherHudContainer.BackgroundTransparency = 1
	WeatherHudContainer.ZIndex = 14
	WeatherHudContainer.Parent = ScreenGui
	uiTrove:Add(WeatherHudContainer)

	local weatherScale = Instance.new("UIScale")
	weatherScale.Name = "ResponsiveScale"
	weatherScale.Scale = 1
	weatherScale.Parent = WeatherHudContainer

	-- Calcule si l'affichage courant est en mode mobile compact (`vpY < 450` ou `vpX < 850`)
	local function isCompactWeatherViewport(): (boolean, number, number)
		local cam = Workspace.CurrentCamera
		local vpX = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize.X else ScreenGui.AbsoluteSize.X
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local isCompact = (vpY > 0 and vpY < 450) or (vpX > 0 and vpX < 850)
		return isCompact, vpX, vpY
	end

	-- Retourne le décalage haut sûr sous la barre système Roblox (`GuiService:GetGuiInset`)
	local function getSafeTopInset(): number
		local topInset = 0
		pcall(function()
			local tlInset, _ = GuiService:GetGuiInset()
			if typeof(tlInset) == "Vector2" then
				topInset = math.max(0, tlInset.Y)
			end
		end)
		if topInset <= 0 then
			pcall(function()
				local tbRect = (GuiService :: any).TopbarInset
				if tbRect and typeof(tbRect.Max) == "Vector2" and tbRect.Max.Y > 0 then
					topInset = tbRect.Max.Y
				end
			end)
		end
		return topInset
	end

	local MODAL_PANEL_SET: { [string]: boolean } = {
		MachinePanel = true,
		ShopPanel = true,
		CodexPanel = true,
		QuestsPanel = true,
		RetentionPanel = true,
		LeaderboardPanel = true,
		SettingsPanel = true,
		BossChestPanel = true,
		GameOverBackdrop = true,
		ParcelConfirmBackdrop = true,
		PlantInspectCard = true,
	}

	local cachedModalPanels: { [GuiObject]: RBXScriptConnection } = {}
	local cachedAnyModalVisible = false

	local function recomputeCachedModalVisible()
		for panel in pairs(cachedModalPanels) do
			if panel.Parent and panel.Visible then
				cachedAnyModalVisible = true
				return
			end
		end
		cachedAnyModalVisible = false
	end

	local function isModalOpenNow(): boolean
		if ctx.IsAnyModalOpen and ctx.IsAnyModalOpen() then
			return true
		end
		return cachedAnyModalVisible
	end

	local function syncWeatherContainerVisibility()
		local shouldShow = not isModalOpenNow()
		if WeatherHudContainer.Visible ~= shouldShow then
			WeatherHudContainer.Visible = shouldShow
		end
	end

	local function trackModalPanel(child: Instance)
		if not MODAL_PANEL_SET[child.Name] or not child:IsA("GuiObject") or cachedModalPanels[child] then
			return
		end
		cachedModalPanels[child] = child:GetPropertyChangedSignal("Visible"):Connect(function()
			recomputeCachedModalVisible()
			syncWeatherContainerVisibility()
		end)
		recomputeCachedModalVisible()
		syncWeatherContainerVisibility()
	end

	local function untrackModalPanel(child: Instance)
		if not child:IsA("GuiObject") then
			return
		end
		local conn = cachedModalPanels[child]
		if conn then
			conn:Disconnect()
			cachedModalPanels[child] = nil
			recomputeCachedModalVisible()
			syncWeatherContainerVisibility()
		end
	end

	for _, child in ipairs(ScreenGui:GetChildren()) do
		trackModalPanel(child)
	end
	uiTrove:Connect(ScreenGui.ChildAdded, trackModalPanel)
	uiTrove:Connect(ScreenGui.ChildRemoved, untrackModalPanel)
	uiTrove:Add(function()
		for panel, conn in pairs(cachedModalPanels) do
			conn:Disconnect()
			cachedModalPanels[panel] = nil
		end
		cachedAnyModalVisible = false
	end)

	-- Cache du HumanoidRootPart sur CharacterAdded / CharacterRemoving (0 FindFirstChild par frame)
	local cachedRootPart: BasePart? = nil
	local charTrove: any = nil
	local function bindCharacter(char: Model?)
		if charTrove then
			uiTrove:Pop(charTrove)
			charTrove:Destroy()
			charTrove = nil
		end
		cachedRootPart = nil
		if not char then
			return
		end
		local cTrove = uiTrove:Extend()
		charTrove = cTrove
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			cachedRootPart = hrp
		end
		cTrove:Connect(char.ChildAdded, function(sub: Instance)
			if sub.Name == "HumanoidRootPart" and sub:IsA("BasePart") then
				cachedRootPart = sub
			end
		end)
		cTrove:Connect(char.ChildRemoved, function(sub: Instance)
			if sub == cachedRootPart then
				cachedRootPart = nil
			end
		end)
	end

	bindCharacter(LocalPlayer.Character)
	uiTrove:Connect(LocalPlayer.CharacterAdded, bindCharacter)
	uiTrove:Connect(LocalPlayer.CharacterRemoving, function()
		bindCharacter(nil)
	end)

	local function getCachedRootPart(): BasePart?
		if cachedRootPart and cachedRootPart.Parent then
			return cachedRootPart
		end
		return nil
	end

	local HudLayout = Instance.new("UIListLayout")
	HudLayout.SortOrder = Enum.SortOrder.LayoutOrder
	HudLayout.Padding = UDim.new(0, 3)
	HudLayout.Parent = WeatherHudContainer

	local function createWeatherCard(
		name: string,
		order: number,
		strokeCol: Color3
	): (
		Frame,
		TextLabel,
		TextLabel,
		UISizeConstraint,
		UITextSizeConstraint,
		UIListLayout,
		UIStroke,
		UIGradient,
		UIPadding
	)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.LayoutOrder = order
		frame.Size = UDim2.new(1, 0, 0, 48)
		frame.BackgroundColor3 = Color3.new(1, 1, 1)
		frame.BackgroundTransparency = 0.03
		frame.Visible = false
		frame.ZIndex = 15
		frame.Parent = WeatherHudContainer
		UIHelpers.addCorner(frame, 10)
		local frameStroke = UIHelpers.addStroke(frame, strokeCol, 1.8, 0.06)
		local cardPadding = UIHelpers.addPadding(frame, 3, 9, 3, 9)

		local cardGradient = Instance.new("UIGradient")
		cardGradient.Name = "CandidatAGradient"
		cardGradient.Rotation = 90
		cardGradient.Color = ColorSequence.new(Color3.fromRGB(43, 65, 88), Color3.fromRGB(21, 34, 49))
		cardGradient.Enabled = false
		cardGradient.Parent = frame

		local cardLayout = Instance.new("UIListLayout")
		cardLayout.FillDirection = Enum.FillDirection.Vertical
		cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
		cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		cardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		cardLayout.Padding = UDim.new(0, 2)
		cardLayout.Parent = frame

		local sizeConstraint = Instance.new("UISizeConstraint")
		sizeConstraint.MinSize = Vector2.new(120, 23)
		sizeConstraint.MaxSize = Vector2.new(410, 96)
		sizeConstraint.Parent = frame

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Label"
		titleLbl.LayoutOrder = 1
		titleLbl.BackgroundTransparency = 1
		titleLbl.Size = UDim2.new(1, 0, 0, 18)
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextSize = 12
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.None
		titleLbl.TextColor3 = COLORS.TextPrimary
		titleLbl.Text = ""
		titleLbl.ZIndex = 16
		titleLbl.Parent = frame

		local titleTextConstraint = Instance.new("UITextSizeConstraint")
		titleTextConstraint.MinTextSize = 9
		titleTextConstraint.MaxTextSize = 12
		titleTextConstraint.Parent = titleLbl

		local titleStroke = Instance.new("UIStroke")
		titleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		titleStroke.Color = Color3.fromRGB(13, 22, 34)
		titleStroke.Thickness = 1.8
		titleStroke.Transparency = 0.06
		titleStroke.Parent = titleLbl

		local descLbl = Instance.new("TextLabel")
		descLbl.Name = "DescLabel"
		descLbl.LayoutOrder = 2
		descLbl.BackgroundTransparency = 1
		descLbl.Size = UDim2.fromScale(1, 0)
		descLbl.AutomaticSize = Enum.AutomaticSize.Y
		descLbl.TextWrapped = true
		descLbl.Font = Enum.Font.GothamMedium
		descLbl.TextSize = 10
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.TextTruncate = Enum.TextTruncate.None
		descLbl.TextColor3 = COLORS.TextMuted
		descLbl.Text = ""
		descLbl.ZIndex = 16
		descLbl.Parent = frame

		return frame,
			titleLbl,
			descLbl,
			sizeConstraint,
			titleTextConstraint,
			cardLayout,
			frameStroke,
			cardGradient,
			cardPadding
	end

	local LocalWeatherBadge, LocalWeatherLabel, LocalWeatherDesc, LocalWeatherConstraint, LocalTextConstraint, LocalCardLayout, LocalBadgeStroke, LocalCardGradient, LocalCardPadding =
		createWeatherCard("LocalWeatherBadge", 1, COLORS.AccentBlue)
	local GlobalWeatherBadge, GlobalWeatherLabel, GlobalWeatherDesc, GlobalWeatherConstraint, GlobalTextConstraint, GlobalCardLayout, GlobalBadgeStroke, GlobalCardGradient, GlobalCardPadding =
		createWeatherCard("GlobalWeatherBadge", 2, COLORS.AccentPurple)

	-- Repositionne & adapte les cartes météo (1 seule carte Candidat A dans RightHudStack sur mobile, cartes complètes wrappées sur PC)
	local function updateResponsiveWeatherHud()
		local isCompact = isCompactWeatherViewport()
		local topInset = getSafeTopInset()
		local rightStack = ScreenGui:FindFirstChild("RightHudStack")
		local wavePreviewCard = ScreenGui:FindFirstChild("WavePreviewCard")
			or (if rightStack then rightStack:FindFirstChild("WavePreviewCard") else nil)
		local isPreviewVisible = wavePreviewCard ~= nil
			and wavePreviewCard:IsA("GuiObject")
			and wavePreviewCard.Visible == true
		local previewBody = if wavePreviewCard then wavePreviewCard:FindFirstChild("WavePreviewBody", true) else nil
		local wavePreviewExpanded = isPreviewVisible
			and (not previewBody or not previewBody:IsA("GuiObject") or previewBody.Visible == true)

		WeatherHudContainer.LayoutOrder = 3
		-- Style Candidat A unifié : dégradé ardoise `#2B4158 -> #152231`, bordure acier `#A9BDC4` sur Mobile ET PC
		LocalWeatherBadge.BackgroundColor3 = Color3.new(1, 1, 1)
		LocalWeatherBadge.BackgroundTransparency = if isCompact then 0 else 0.03
		LocalCardGradient.Enabled = true
		LocalBadgeStroke.Color = Color3.fromRGB(169, 189, 196)
		LocalBadgeStroke.Thickness = 1.8
		GlobalWeatherBadge.BackgroundColor3 = Color3.new(1, 1, 1)
		GlobalWeatherBadge.BackgroundTransparency = if isCompact then 0 else 0.03
		GlobalCardGradient.Enabled = true
		GlobalBadgeStroke.Color = Color3.fromRGB(169, 189, 196)
		GlobalBadgeStroke.Thickness = 1.8

		if isCompact then
			weatherScale.Scale = 1
			HudLayout.Padding = UDim.new(0, 3)
			LocalCardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			GlobalCardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			LocalWeatherDesc.Visible = false
			GlobalWeatherDesc.Visible = false
			LocalCardPadding.PaddingTop = UDim.new(0, 3)
			LocalCardPadding.PaddingBottom = UDim.new(0, 3)
			LocalCardPadding.PaddingLeft = UDim.new(0, 9)
			LocalCardPadding.PaddingRight = UDim.new(0, 9)
			GlobalCardPadding.PaddingTop = UDim.new(0, 3)
			GlobalCardPadding.PaddingBottom = UDim.new(0, 3)
			GlobalCardPadding.PaddingLeft = UDim.new(0, 9)
			GlobalCardPadding.PaddingRight = UDim.new(0, 9)

			if wavePreviewExpanded then
				-- Dépliée : hors RightHudStack, ancrée sous NextWaveButton et à droite de JuiceBoostBtn
				if WeatherHudContainer.Parent ~= ScreenGui then
					WeatherHudContainer.Parent = ScreenGui
				end
				WeatherHudContainer.AutomaticSize = Enum.AutomaticSize.None
				LocalWeatherBadge.AutomaticSize = Enum.AutomaticSize.None
				LocalWeatherBadge.Size = UDim2.fromOffset(132, 26)
				GlobalWeatherBadge.AutomaticSize = Enum.AutomaticSize.None
				GlobalWeatherBadge.Size = UDim2.fromOffset(132, 26)
				LocalWeatherConstraint.MinSize = Vector2.new(132, 26)
				LocalWeatherConstraint.MaxSize = Vector2.new(132, 26)
				GlobalWeatherConstraint.MinSize = Vector2.new(132, 26)
				GlobalWeatherConstraint.MaxSize = Vector2.new(132, 26)
				LocalWeatherLabel.AutomaticSize = Enum.AutomaticSize.None
				LocalWeatherLabel.Size = UDim2.fromScale(1, 1)
				LocalWeatherLabel.TextScaled = true
				LocalTextConstraint.MinTextSize = 9
				LocalTextConstraint.MaxTextSize = 11
				GlobalWeatherLabel.AutomaticSize = Enum.AutomaticSize.None
				GlobalWeatherLabel.Size = UDim2.fromScale(1, 1)
				GlobalWeatherLabel.TextScaled = true
				GlobalTextConstraint.MinTextSize = 9
				GlobalTextConstraint.MaxTextSize = 11
				HudLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				WeatherHudContainer.AnchorPoint = Vector2.new(0, 0)
				WeatherHudContainer.Position = UDim2.fromOffset(154, 126)
				WeatherHudContainer.Size = UDim2.fromOffset(132, 28)
			else
				-- Dans `RightHudStack` (`LayoutOrder = 3`, 1 seul badge prioritaire 26 px)
				if rightStack and rightStack:IsA("GuiObject") then
					if WeatherHudContainer.Parent ~= rightStack then
						WeatherHudContainer.Parent = rightStack
					end
					WeatherHudContainer.AutomaticSize = Enum.AutomaticSize.XY
					WeatherHudContainer.Size = UDim2.fromOffset(0, 0)
				else
					if WeatherHudContainer.Parent ~= ScreenGui then
						WeatherHudContainer.Parent = ScreenGui
					end
					local stealBottom = tonumber(ScreenGui:GetAttribute("StealBannerBottomY")) or 0
					local baseWeatherTop = if isPreviewVisible then 73 else 44
					local weatherTopY = if stealBottom > 0
						then math.max(baseWeatherTop, stealBottom + 4)
						else baseWeatherTop
					WeatherHudContainer.AutomaticSize = Enum.AutomaticSize.None
					WeatherHudContainer.AnchorPoint = Vector2.new(1, 0)
					WeatherHudContainer.Position = UDim2.new(1, -10, 0, weatherTopY)
					WeatherHudContainer.Size = UDim2.fromOffset(206, 26)
				end
				LocalWeatherBadge.AutomaticSize = Enum.AutomaticSize.X
				LocalWeatherBadge.Size = UDim2.fromOffset(0, 26)
				GlobalWeatherBadge.AutomaticSize = Enum.AutomaticSize.X
				GlobalWeatherBadge.Size = UDim2.fromOffset(0, 26)
				LocalWeatherConstraint.MinSize = Vector2.new(116, 26)
				LocalWeatherConstraint.MaxSize = Vector2.new(206, 26)
				GlobalWeatherConstraint.MinSize = Vector2.new(116, 26)
				GlobalWeatherConstraint.MaxSize = Vector2.new(206, 26)
				LocalWeatherLabel.AutomaticSize = Enum.AutomaticSize.X
				LocalWeatherLabel.Size = UDim2.fromScale(0, 1)
				LocalWeatherLabel.TextScaled = false
				LocalWeatherLabel.TextSize = 11
				GlobalWeatherLabel.AutomaticSize = Enum.AutomaticSize.X
				GlobalWeatherLabel.Size = UDim2.fromScale(0, 1)
				GlobalWeatherLabel.TextScaled = false
				GlobalWeatherLabel.TextSize = 11
				HudLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			end
		else
			-- Desktop : hors RightHudStack, style Candidat A unifié + marge généreuse + desc wrappée
			if WeatherHudContainer.Parent ~= ScreenGui then
				WeatherHudContainer.Parent = ScreenGui
			end
			weatherScale.Scale = 1
			HudLayout.Padding = UDim.new(0, 6)
			LocalCardLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			GlobalCardLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			LocalCardPadding.PaddingTop = UDim.new(0, 8)
			LocalCardPadding.PaddingBottom = UDim.new(0, 10)
			LocalCardPadding.PaddingLeft = UDim.new(0, 12)
			LocalCardPadding.PaddingRight = UDim.new(0, 12)
			GlobalCardPadding.PaddingTop = UDim.new(0, 8)
			GlobalCardPadding.PaddingBottom = UDim.new(0, 10)
			GlobalCardPadding.PaddingLeft = UDim.new(0, 12)
			GlobalCardPadding.PaddingRight = UDim.new(0, 12)

			LocalWeatherBadge.AutomaticSize = Enum.AutomaticSize.Y
			LocalWeatherBadge.Size = UDim2.fromScale(1, 0)
			LocalWeatherConstraint.MinSize = Vector2.new(360, 56)
			LocalWeatherConstraint.MaxSize = Vector2.new(430, 114)
			GlobalWeatherBadge.AutomaticSize = Enum.AutomaticSize.Y
			GlobalWeatherBadge.Size = UDim2.fromScale(1, 0)
			GlobalWeatherConstraint.MinSize = Vector2.new(360, 56)
			GlobalWeatherConstraint.MaxSize = Vector2.new(430, 114)
			LocalWeatherDesc.Visible = true
			LocalWeatherDesc.TextWrapped = true
			LocalWeatherDesc.AutomaticSize = Enum.AutomaticSize.Y
			LocalWeatherDesc.Size = UDim2.fromScale(1, 0)
			GlobalWeatherDesc.Visible = true
			GlobalWeatherDesc.TextWrapped = true
			GlobalWeatherDesc.AutomaticSize = Enum.AutomaticSize.Y
			GlobalWeatherDesc.Size = UDim2.fromScale(1, 0)
			LocalWeatherLabel.AutomaticSize = Enum.AutomaticSize.None
			LocalWeatherLabel.Size = UDim2.new(1, 0, 0, 18)
			LocalWeatherLabel.TextScaled = true
			LocalTextConstraint.MinTextSize = 10
			LocalTextConstraint.MaxTextSize = 12
			GlobalWeatherLabel.AutomaticSize = Enum.AutomaticSize.None
			GlobalWeatherLabel.Size = UDim2.new(1, 0, 0, 18)
			GlobalWeatherLabel.TextScaled = true
			GlobalTextConstraint.MinTextSize = 10
			GlobalTextConstraint.MaxTextSize = 12

			WeatherHudContainer.AutomaticSize = Enum.AutomaticSize.None
			HudLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			WeatherHudContainer.AnchorPoint = Vector2.new(0, 0)
			WeatherHudContainer.Position = UDim2.fromOffset(14, math.max(68, topInset + 10))
			WeatherHudContainer.Size = UDim2.fromOffset(430, 220)
		end
		syncWeatherContainerVisibility()
	end

	updateResponsiveWeatherHud()
	local camInit = Workspace.CurrentCamera
	if camInit then
		uiTrove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateResponsiveWeatherHud)
	end
	uiTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveWeatherHud)
	uiTrove:Connect(ScreenGui:GetAttributeChangedSignal("StealBannerBottomY"), updateResponsiveWeatherHud)
	local watchedPreviewCard: GuiObject? = nil
	local watchedPreviewBody: GuiObject? = nil
	local watchedJuiceBtn: GuiObject? = nil
	local watchedPreviewNodes: { [Instance]: boolean } = {}
	local function hookPreviewBody(body: Instance?)
		if body and body:IsA("GuiObject") and watchedPreviewBody ~= body then
			watchedPreviewBody = body
			uiTrove:Connect(body:GetPropertyChangedSignal("Visible"), updateResponsiveWeatherHud)
			updateResponsiveWeatherHud()
		end
	end
	local function watchPreviewSubtree(node: Instance)
		if node.Name == "WavePreviewBody" then
			hookPreviewBody(node)
			return
		end
		if not watchedPreviewNodes[node] then
			watchedPreviewNodes[node] = true
			uiTrove:Connect(node.ChildAdded, watchPreviewSubtree)
			for _, sub in ipairs(node:GetChildren()) do
				watchPreviewSubtree(sub)
			end
		end
	end
	local function hookPreviewVisibility(inst: Instance)
		if inst.Name == "WavePreviewCard" and inst:IsA("GuiObject") and watchedPreviewCard ~= inst then
			watchedPreviewCard = inst
			uiTrove:Connect(inst:GetPropertyChangedSignal("Visible"), updateResponsiveWeatherHud)
			uiTrove:Connect(inst:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveWeatherHud)
			uiTrove:Connect(inst.ChildAdded, watchPreviewSubtree)
			for _, sub in ipairs(inst:GetChildren()) do
				watchPreviewSubtree(sub)
			end
			hookPreviewBody(inst:FindFirstChild("WavePreviewBody", true))
			updateResponsiveWeatherHud()
		elseif inst.Name == "JuiceBoostBtn" and inst:IsA("GuiObject") and watchedJuiceBtn ~= inst then
			watchedJuiceBtn = inst
			uiTrove:Connect(inst:GetPropertyChangedSignal("Visible"), updateResponsiveWeatherHud)
			uiTrove:Connect(inst:GetPropertyChangedSignal("Parent"), updateResponsiveWeatherHud)
			updateResponsiveWeatherHud()
		elseif
			(inst.Name == "LeftNavColumn" or inst.Name == "LeftActionColumn" or inst.Name == "RightHudStack")
			and not watchedPreviewNodes[inst]
		then
			watchedPreviewNodes[inst] = true
			uiTrove:Connect(inst.ChildAdded, hookPreviewVisibility)
			for _, sub in ipairs(inst:GetChildren()) do
				hookPreviewVisibility(sub)
			end
			if inst.Name == "RightHudStack" then
				updateResponsiveWeatherHud()
			end
		end
	end
	for _, existingChild in ipairs(ScreenGui:GetChildren()) do
		hookPreviewVisibility(existingChild)
	end
	uiTrove:Connect(ScreenGui.ChildAdded, hookPreviewVisibility)

	local activeZonePlotId: number? = nil
	local activeAppliedId: string? = nil
	local lastAudioZoneKey = ""
	local lastLightningPulse = 0

	-- Détermine la zone audio actuelle (`Plot`, `WeedZone`, `StealArena`, `Hub`) et la proximité du Cimetière
	local function resolveAudioZoneState(plotInst: Instance?): (string, boolean)
		local root = getCachedRootPart()
		if not root then
			return "Hub", false
		end
		local pos = root.Position
		if plotInst then
			local isNearGraveyard = false
			local originPart = plotInst:FindFirstChild("OriginPart")
			if originPart and originPart:IsA("BasePart") then
				local rel = originPart.CFrame:PointToObjectSpace(pos)
				if rel.X >= 28 then
					isNearGraveyard = true
				end
			end
			return "Plot", isNearGraveyard
		end
		if math.abs(pos.X) <= 24 and math.abs(pos.Z) <= 20 then
			return "WeedZone", false
		end
		if math.abs(pos.X) <= 20 and math.abs(pos.Z + 58) <= 20 then
			return "StealArena", false
		end
		return "Hub", false
	end

	-- Détecte la parcelle physique contenant le joueur local (inclut les parcelles voisines)
	local function findOccupiedPlot(): (number?, Instance?)
		local root = getCachedRootPart()
		if not root then
			return nil, nil
		end
		local pos = root.Position

		local gameWorld = Workspace:FindFirstChild("GameWorld")
		local plotsFolder = if gameWorld then gameWorld:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
		if not plotsFolder then
			return nil, nil
		end

		for _, plotInst in ipairs(plotsFolder:GetChildren()) do
			local originPart = plotInst:FindFirstChild("OriginPart")
			if originPart and originPart:IsA("BasePart") then
				local rel = originPart.CFrame:PointToObjectSpace(pos)
				if math.abs(rel.X) <= 62 and math.abs(rel.Z) <= 29 then
					local pid = tonumber(plotInst:GetAttribute("PlotId"))
						or tonumber(string.match(plotInst.Name, "Plot_(%d+)"))
					return pid, plotInst
				end
			end
		end
		return nil, nil
	end

	local function resolveWeatherConfig(weatherId: string?): { [string]: any }?
		if type(weatherId) ~= "string" or weatherId == "" then
			return nil
		end
		if type(GameConfig.LOCAL_WEATHERS) == "table" and GameConfig.LOCAL_WEATHERS[weatherId] then
			return GameConfig.LOCAL_WEATHERS[weatherId]
		end
		if type(GameConfig.GLOBAL_WEATHERS) == "table" and GameConfig.GLOBAL_WEATHERS[weatherId] then
			return GameConfig.GLOBAL_WEATHERS[weatherId]
		end
		return nil
	end

	local function isLightVfxQuality(): boolean
		return VFXManager ~= nil and type(VFXManager.GetQuality) == "function" and VFXManager.GetQuality() == "Leger"
	end
	local lastAppliedLightQuality = isLightVfxQuality()

	local function configureParticles(cfg: { [string]: any }?)
		local kind = if cfg then tostring(cfg.particleKind or "") else ""
		if kind == "" then
			particleEmitter.Enabled = false
			groundSplash.Enabled = false
			return
		end

		local lightMode = isLightVfxQuality()
		local rateScale = if lightMode then 0.35 else 1.0
		local function scaledRate(baseRate: number): number
			return math.max(6, math.round(baseRate * rateScale))
		end

		particleEmitter.EmissionDirection = Enum.NormalId.Bottom
		particleEmitter.Squash = NumberSequence.new(0)
		particleEmitter.LightEmission = 0.85
		-- Réinitialise texture & flipbook à chaque transition météo (évite toute fuite d'état)
		particleEmitter.Texture = ""
		particleEmitter.FlipbookLayout = Enum.ParticleFlipbookLayout.None
		particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.Loop
		groundSplash.Enabled = false

		if kind == "Rain" then
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(95, 232, 255))
			particleEmitter.Size = NumberSequence.new(0.55, 0.35)
			particleEmitter.Squash = NumberSequence.new(2.8)
			particleEmitter.Speed = NumberRange.new(36, 48)
			particleEmitter.Rate = scaledRate(180)
			particleEmitter.Lifetime = NumberRange.new(0.9, 1.4)
			groundSplash.Color = ColorSequence.new(Color3.fromRGB(130, 240, 255))
			groundSplash.Size = NumberSequence.new(0.45, 0.1)
			groundSplash.Rate = scaledRate(75)
			groundSplash.Enabled = not lightMode
		elseif kind == "Gold" then
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 224, 70))
			particleEmitter.Size = NumberSequence.new(0.85, 0.4)
			particleEmitter.LightEmission = 1
			particleEmitter.Speed = NumberRange.new(18, 28)
			particleEmitter.Rate = scaledRate(100)
			particleEmitter.Lifetime = NumberRange.new(1.3, 2.0)
		elseif kind == "Mist" then
			-- Paillettes violettes légères et transparentes pour garder le combat 100 % lisible
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(205, 140, 255), Color3.fromRGB(155, 95, 255))
			particleEmitter.Size = NumberSequence.new(0.45, 0.15)
			particleEmitter.Transparency = NumberSequence.new(0.35, 1.0)
			particleEmitter.Speed = NumberRange.new(3, 7)
			particleEmitter.Rate = scaledRate(38)
			particleEmitter.Lifetime = NumberRange.new(1.4, 2.2)
			local sparkleTex = VFXAssets.Flipbooks.SparkleBubble
			if type(sparkleTex) == "string" and sparkleTex ~= "" then
				particleEmitter.Texture = sparkleTex
				particleEmitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
				particleEmitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			end
			groundSplash.Enabled = false
		elseif kind == "Glitch" then
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 70, 215), Color3.fromRGB(85, 240, 255))
			particleEmitter.Size = NumberSequence.new(0.75, 0.35)
			particleEmitter.LightEmission = 1
			particleEmitter.Speed = NumberRange.new(18, 30)
			particleEmitter.Rate = scaledRate(125)
			particleEmitter.Lifetime = NumberRange.new(1.0, 1.8)
		elseif kind == "Wind" then
			particleEmitter.EmissionDirection = Enum.NormalId.Right
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 115, 78))
			particleEmitter.Size = NumberSequence.new(0.55, 0.25)
			particleEmitter.Squash = NumberSequence.new(2.4)
			particleEmitter.Speed = NumberRange.new(28, 40)
			particleEmitter.Rate = scaledRate(120)
			particleEmitter.Lifetime = NumberRange.new(1.0, 1.6)
		else
			-- Sun / particules lumineuses dorées
			particleEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 240, 130))
			particleEmitter.Size = NumberSequence.new(0.75, 0.3)
			particleEmitter.LightEmission = 1
			particleEmitter.Speed = NumberRange.new(9, 16)
			particleEmitter.Rate = scaledRate(80)
			particleEmitter.Lifetime = NumberRange.new(1.6, 2.5)
		end

		if kind ~= "Mist" then
			particleEmitter.Transparency = NumberSequence.new(0.1, 0.85)
		end
		particleEmitter.Enabled = true
	end

	local function applyLightingTarget(weatherId: string?, cfg: { [string]: any }?)
		local ti = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local targetLighting = if cfg and type(cfg.lighting) == "table" then cfg.lighting else nil
		local atmProfile = if type(weatherId) == "string" then ATMOSPHERE_PROFILES[weatherId] else nil

		if targetLighting then
			TweenService:Create(Lighting, ti, {
				ClockTime = tonumber(targetLighting.clockTime) or baselineLighting.ClockTime,
				FogColor = targetLighting.fogColor or baselineLighting.FogColor,
				FogEnd = tonumber(targetLighting.fogEnd) or baselineLighting.FogEnd,
				Ambient = targetLighting.ambient or baselineLighting.Ambient,
				OutdoorAmbient = targetLighting.ambient or baselineLighting.OutdoorAmbient,
				Brightness = tonumber(targetLighting.brightness) or baselineLighting.Brightness,
			}):Play()

			TweenService:Create(colorTint, ti, {
				TintColor = targetLighting.tintColor or Color3.new(1, 1, 1),
				Saturation = if atmProfile and atmProfile.saturation then atmProfile.saturation else 0.15,
				Contrast = if atmProfile and atmProfile.contrast then atmProfile.contrast else 0.05,
			}):Play()

			if atmosphere and atmProfile then
				TweenService:Create(atmosphere, ti, {
					Density = atmProfile.density,
					Haze = atmProfile.haze,
					Glare = atmProfile.glare,
					Color = atmProfile.color,
					Decay = atmProfile.decay,
				}):Play()
			end
			if bloom and atmProfile and atmProfile.bloomIntensity then
				TweenService:Create(bloom, ti, { Intensity = atmProfile.bloomIntensity }):Play()
			end
			if sunRays and atmProfile and atmProfile.sunRaysIntensity then
				TweenService:Create(sunRays, ti, { Intensity = atmProfile.sunRaysIntensity }):Play()
			end
		else
			TweenService:Create(Lighting, ti, {
				ClockTime = baselineLighting.ClockTime,
				FogColor = baselineLighting.FogColor,
				FogEnd = baselineLighting.FogEnd,
				Ambient = baselineLighting.Ambient,
				OutdoorAmbient = baselineLighting.OutdoorAmbient,
				Brightness = baselineLighting.Brightness,
			}):Play()
			TweenService:Create(colorTint, ti, {
				TintColor = Color3.new(1, 1, 1),
				Saturation = 0,
				Contrast = 0,
			}):Play()
			if atmosphere then
				TweenService:Create(atmosphere, ti, {
					Density = if createdAtmosphere then 0 else baselineAtmosphere.Density,
					Haze = baselineAtmosphere.Haze,
					Glare = baselineAtmosphere.Glare,
					Color = baselineAtmosphere.Color,
					Decay = baselineAtmosphere.Decay,
				}):Play()
			end
			if bloom then
				TweenService:Create(bloom, ti, { Intensity = baselineBloom }):Play()
			end
			if sunRays then
				TweenService:Create(sunRays, ti, { Intensity = baselineSunRays }):Play()
			end
		end
		configureParticles(cfg)
	end

	local function refresh()
		updateResponsiveWeatherHud()
		local plotId, plotInst = findOccupiedPlot()
		activeZonePlotId = plotId

		local isCompact = isCompactWeatherViewport()
		local localWeatherId = if plotInst then tostring(plotInst:GetAttribute("LocalWeatherId") or "") else ""
		local localCfg = resolveWeatherConfig(localWeatherId)

		local nowSrv = Workspace:GetServerTimeNow()
		local localEndsAt = if plotInst then tonumber(plotInst:GetAttribute("LocalWeatherEndsAt")) else nil
		local isLocalExpired = localEndsAt ~= nil and localEndsAt > 0 and localEndsAt <= nowSrv

		if localCfg and plotId and not isLocalExpired then
			LocalWeatherBadge.Visible = true
			local iconStr = tostring(localCfg.icon or "🌤️")
			local nameStr = tostring(localCfg.name or localWeatherId)
			if isCompact then
				local shortName = resolveCompactWeatherName(localWeatherId, nameStr)
				if localEndsAt and localEndsAt > nowSrv then
					local remLocal = math.max(0, math.floor(localEndsAt - nowSrv))
					LocalWeatherLabel.Text = string.format(
						"%s %s • %02d:%02d",
						iconStr,
						shortName,
						math.floor(remLocal / 60),
						remLocal % 60
					)
				else
					LocalWeatherLabel.Text = string.format("%s %s", iconStr, shortName)
				end
			else
				LocalWeatherLabel.Text = string.format("📍 Parcelle #%d : %s %s", plotId, iconStr, nameStr)
				LocalWeatherDesc.Text = tostring(localCfg.description or "")
			end
			LocalBadgeStroke.Color = Color3.fromRGB(169, 189, 196)
		else
			LocalWeatherBadge.Visible = false
		end

		local globalId = tostring(Workspace:GetAttribute("GlobalWeatherId") or "")
		local globalCfg = resolveWeatherConfig(globalId)
		local endsAt = tonumber(Workspace:GetAttribute("GlobalWeatherEndsAt")) or 0
		local rem = math.max(0, math.floor(endsAt - nowSrv))
		local isGlobalExpired = endsAt > 0 and (endsAt <= nowSrv or rem <= 0)
		-- Sur mobile compact : affiche UNIQUEMENT 1 météo prioritaire (Locale > Globale), jamais 2 boîtes empilées
		if globalCfg and not isGlobalExpired and (not isCompact or not LocalWeatherBadge.Visible) then
			GlobalWeatherBadge.Visible = true
			local timerStr = string.format("%02d:%02d", math.floor(rem / 60), rem % 60)
			if isCompact then
				local shortGlobal = resolveCompactWeatherName(globalId, tostring(globalCfg.name or globalId))
				GlobalWeatherLabel.Text =
					string.format("%s %s • %s", tostring(globalCfg.icon or "🌍"), shortGlobal, timerStr)
			else
				local catMeta = GameConfig.CATEGORY_META
					and globalCfg.boostCategory
					and GameConfig.CATEGORY_META[globalCfg.boostCategory]
				local catStr = if catMeta and catMeta.label then (" • +" .. tostring(catMeta.label)) else ""
				GlobalWeatherLabel.Text = string.format(
					"🌍 Serveur : %s %s (%s)",
					tostring(globalCfg.icon or "🌍"),
					tostring(globalCfg.name or globalId),
					timerStr
				)
				GlobalWeatherDesc.Text = tostring(globalCfg.description or "") .. catStr
			end
			GlobalBadgeStroke.Color = Color3.fromRGB(169, 189, 196)
		else
			GlobalWeatherBadge.Visible = false
		end
		syncWeatherContainerVisibility()

		-- Priorité visuelle : météo de la parcelle visitée > météo globale serveur > défaut
		local chosenId: string? = if localCfg then localCfg.id elseif globalCfg then globalCfg.id else nil
		local lightNow = isLightVfxQuality()
		if chosenId ~= activeAppliedId then
			activeAppliedId = chosenId
			lastAppliedLightQuality = lightNow
			applyLightingTarget(chosenId, resolveWeatherConfig(chosenId))
		elseif lightNow ~= lastAppliedLightQuality then
			lastAppliedLightQuality = lightNow
			configureParticles(resolveWeatherConfig(chosenId))
		end

		-- Synchronise l'ambiance audio 3D de zone + météo + cimetière dès qu'un paramètre change
		local zoneName, nearGraveyard = resolveAudioZoneState(plotInst)
		local audioSignature = string.format(
			"%s|%s|%s|%s",
			zoneName,
			tostring(localWeatherId or ""),
			tostring(globalId or ""),
			tostring(nearGraveyard)
		)
		if audioSignature ~= lastAudioZoneKey then
			lastAudioZoneKey = audioSignature
			AudioManager.SetZoneAndWeather(zoneName, localWeatherId, globalId, nearGraveyard, nil)
		end
	end

	-- Maintient les supports de particules centrés sur le joueur + flash éclair subtil sous OrageCyberpunk
	uiTrove:Connect(RunService.Heartbeat, function()
		if not ScreenGui.Parent then
			uiTrove:Clean()
			return
		end
		syncWeatherContainerVisibility()
		local root = getCachedRootPart()
		if root then
			emitterAnchor.CFrame = CFrame.new(root.Position + Vector3.new(0, 20, 0))
			groundAnchor.CFrame = CFrame.new(root.Position - Vector3.new(0, 1.5, 0))
		end

		if activeAppliedId == "OrageCyberpunk" and not isLightVfxQuality() then
			local now = os.clock()
			if now - lastLightningPulse >= 3.8 then
				lastLightningPulse = now
				colorTint.Brightness = 0.25
				TweenService:Create(colorTint, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Brightness = 0,
				}):Play()
			end
		elseif colorTint.Brightness ~= 0 then
			colorTint.Brightness = 0
		end
	end)

	uiTrove:Connect(Workspace:GetAttributeChangedSignal("GlobalWeatherId"), refresh)

	uiTrove:Add(task.spawn(function()
		while ScreenGui.Parent do
			refresh()
			task.wait(0.25)
		end
	end))

	refresh()

	return {
		WeatherHudContainer = WeatherHudContainer,
		LocalWeatherBadge = LocalWeatherBadge,
		GlobalWeatherBadge = GlobalWeatherBadge,
		Refresh = refresh,
		GetActiveVisualState = function()
			return {
				zonePlotId = activeZonePlotId,
				localWeatherId = if LocalWeatherBadge.Visible then activeAppliedId else "",
				globalWeatherId = tostring(Workspace:GetAttribute("GlobalWeatherId") or ""),
				appliedWeatherId = activeAppliedId or "",
			}
		end,
	}
end

return WeatherVisuals
