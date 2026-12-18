--!strict
--[[
	================================================================================
	StealSeedUI.luau — Interface HUD & Guide 3D « Steal a Seed » (Étape 20 bis)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle et son interface de manière claire.

	Rôle du module :
	  - Afficher un bandeau dynamique `StealHudBanner` en haut de l'écran dès
	    qu'une Capsule Ultra-Rare est disponible dans l'Arène du Hub ou portée
	    par un joueur (avec décalage automatique si `BossBarFrame` est visible).
	  - Proposer l'action adaptée au contexte :
	      1. Disponible -> bouton `🏃 Y aller` (téléportation vers l'Arène).
	      2. Portée par un adversaire -> bouton `🥊 Bousculer (F)` + suivi cooldown.
	      3. Portée par soi-même -> bouton `🛡️ Bouclier (R)` + compte à rebours.
	  - Afficher une balise 3D géante (`AlwaysOnTop`) au-dessus de la parcelle du
	    porteur local pour guider son sprint de retour sans ambiguïté.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type StealUIContext = {
	LocalPlayer: Player,
	ScreenGui: ScreenGui,
	UIHelpers: any,
	GameConfig: any,
	Remotes: {
		StealArenaAction: RemoteEvent?,
		TeleportRequest: RemoteEvent?,
	},
	GetState: () -> any,
	IsAnyModalOpen: (() -> boolean)?,
}

local StealSeedUI = {}

local function formatMMSS(seconds: number): string
	local secs = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", math.floor(secs / 60), secs % 60)
end

function StealSeedUI.Init(ctx: StealUIContext)
	local LocalPlayer = ctx.LocalPlayer
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local COLORS = UIHelpers.COLORS
	local cfg = if ctx.GameConfig and type(ctx.GameConfig.STEAL_ARENA) == "table"
		then ctx.GameConfig.STEAL_ARENA
		else {}

	local shoveCooldownSec = tonumber(cfg.SHOVE_COOLDOWN) or 3.0
	local shieldCooldownSec = tonumber(cfg.MANUAL_SHIELD_COOLDOWN) or 14.0

	local uiTrove = Trove.new()
	local lastShoveTrigger = 0
	local lastShieldTrigger = 0

	-- ========================================================================
	-- 1) Bandeau d'alerte Steal a Seed (`StealHudBanner`)
	-- ========================================================================
	local Banner = Instance.new("Frame")
	Banner.Name = "StealHudBanner"
	Banner.AnchorPoint = Vector2.new(0.5, 0)
	Banner.Position = UDim2.new(0.5, 0, 0, 96)
	Banner.Size = UDim2.new(0.46, 0, 0, 54)
	Banner.BackgroundColor3 = COLORS.PanelBg
	Banner.BackgroundTransparency = 0.08
	Banner.Visible = false
	Banner.ZIndex = 19
	Banner.Parent = ScreenGui
	uiTrove:Add(Banner)
	UIHelpers.addCorner(Banner, 12)
	local BannerStroke = UIHelpers.addStroke(Banner, COLORS.AccentGold, 2)
	UIHelpers.addPadding(Banner, 6, 12, 6, 12)

	local BannerConstraint = Instance.new("UISizeConstraint")
	BannerConstraint.MinSize = Vector2.new(340, 52)
	BannerConstraint.MaxSize = Vector2.new(560, 58)
	BannerConstraint.Parent = Banner

	local bannerScale = Instance.new("UIScale")
	bannerScale.Name = "ResponsiveScale"
	bannerScale.Scale = 1
	bannerScale.Parent = Banner

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Name = "TitleLabel"
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Position = UDim2.fromOffset(0, 0)
	TitleLabel.Size = UDim2.new(1, -158, 0, 20)
	TitleLabel.Font = Enum.Font.GothamBlack
	TitleLabel.TextSize = 13
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLabel.TextColor3 = COLORS.AccentGold
	TitleLabel.Text = "💎 CAPSULE ULTRA-RARE À L'ARÈNE !"
	TitleLabel.ZIndex = 20
	TitleLabel.Parent = Banner

	local SubLabel = Instance.new("TextLabel")
	SubLabel.Name = "SubLabel"
	SubLabel.BackgroundTransparency = 1
	SubLabel.Position = UDim2.fromOffset(0, 21)
	SubLabel.Size = UDim2.new(1, -158, 0, 18)
	SubLabel.Font = Enum.Font.GothamMedium
	SubLabel.TextSize = 11
	SubLabel.TextXAlignment = Enum.TextXAlignment.Left
	SubLabel.TextTruncate = Enum.TextTruncate.AtEnd
	SubLabel.TextColor3 = COLORS.TextMuted
	SubLabel.Text = ""
	SubLabel.ZIndex = 20
	SubLabel.Parent = Banner

	local ActionButton = Instance.new("TextButton")
	ActionButton.Name = "ActionButton"
	ActionButton.AnchorPoint = Vector2.new(1, 0.5)
	ActionButton.Position = UDim2.fromScale(1, 0.5)
	ActionButton.Size = UDim2.fromOffset(148, 36)
	ActionButton.BackgroundColor3 = COLORS.AccentGreen
	ActionButton.Font = Enum.Font.GothamBlack
	ActionButton.TextScaled = true
	ActionButton.TextSize = 13
	ActionButton.TextColor3 = Color3.new(1, 1, 1)
	ActionButton.Text = "🏃 Y aller"
	ActionButton.AutoButtonColor = true
	ActionButton.ZIndex = 20
	ActionButton.Parent = Banner
	UIHelpers.addCorner(ActionButton, 9)
	UIHelpers.addStroke(ActionButton, Color3.new(1, 1, 1), 1, 0.72)

	local actionTextConstraint = Instance.new("UITextSizeConstraint")
	actionTextConstraint.MinTextSize = 8
	actionTextConstraint.MaxTextSize = 13
	actionTextConstraint.Parent = ActionButton

	-- Adapte la taille & la position sur mobile (`vpY < 450` / `705×280`) sans jamais chevaucher `WavePreviewCard`
	local function updateResponsiveStealBanner()
		local cam = Workspace.CurrentCamera
		local vpY = if cam and cam.ViewportSize.Y > 0 then cam.ViewportSize.Y else ScreenGui.AbsoluteSize.Y
		local guiH = ScreenGui.AbsoluteSize.Y
		local isCompact = (vpY > 0 and vpY < 450) or (guiH > 0 and guiH <= 320)
		local wavePreviewCard = ScreenGui:FindFirstChild("WavePreviewCard")
		local wavePreviewVisible = wavePreviewCard ~= nil
			and wavePreviewCard:IsA("GuiObject")
			and wavePreviewCard.Visible == true

		if isCompact then
			bannerScale.Scale = 0.66
			if wavePreviewVisible then
				-- Entre vagues : centre-haut sous `WaveBadge` (libère la colonne droite pour `WavePreviewCard` et `WeatherHud` à gauche)
				Banner.AnchorPoint = Vector2.new(0.5, 0)
				Banner.Position = UDim2.new(0.5, 0, 0, 88)
				Banner.Size = UDim2.fromOffset(230, 42)
				BannerConstraint.MinSize = Vector2.new(220, 40)
				BannerConstraint.MaxSize = Vector2.new(244, 44)
			else
				-- En vague : sous `MenuButton` à droite (`WavePreviewCard` masquée pendant le combat)
				Banner.AnchorPoint = Vector2.new(1, 0)
				Banner.Position = UDim2.new(1, -12, 0, 56)
				Banner.Size = UDim2.fromOffset(240, 44)
				BannerConstraint.MinSize = Vector2.new(240, 44)
				BannerConstraint.MaxSize = Vector2.new(260, 48)
			end
			ActionButton.Size = UDim2.fromOffset(92, 30)
			TitleLabel.Size = UDim2.new(1, -98, 0, 18)
			SubLabel.Position = UDim2.fromOffset(0, 19)
			SubLabel.Size = UDim2.new(1, -98, 0, 14)
		else
			bannerScale.Scale = 1
			Banner.AnchorPoint = Vector2.new(0.5, 0)
			local bossBar = ScreenGui:FindFirstChild("BossBarFrame")
			local bossVisible = bossBar ~= nil and bossBar:IsA("GuiObject") and bossBar.Visible
			Banner.Position = UDim2.new(0.5, 0, 0, if bossVisible then 142 else 94)
			Banner.Size = UDim2.new(0.46, 0, 0, 54)
			BannerConstraint.MinSize = Vector2.new(340, 52)
			BannerConstraint.MaxSize = Vector2.new(560, 58)
			ActionButton.Size = UDim2.fromOffset(148, 36)
			TitleLabel.Size = UDim2.new(1, -158, 0, 20)
			SubLabel.Position = UDim2.fromOffset(0, 21)
			SubLabel.Size = UDim2.new(1, -158, 0, 18)
		end
	end

	updateResponsiveStealBanner()
	local camInit = Workspace.CurrentCamera
	if camInit then
		uiTrove:Connect(camInit:GetPropertyChangedSignal("ViewportSize"), updateResponsiveStealBanner)
	end
	uiTrove:Connect(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), updateResponsiveStealBanner)
	local function watchWavePreviewCard(inst: Instance)
		if inst.Name == "WavePreviewCard" and inst:IsA("GuiObject") then
			uiTrove:Connect(inst:GetPropertyChangedSignal("Visible"), updateResponsiveStealBanner)
		end
	end
	for _, child in ipairs(ScreenGui:GetChildren()) do
		watchWavePreviewCard(child)
	end
	uiTrove:Connect(ScreenGui.ChildAdded, watchWavePreviewCard)
	uiTrove:Connect(Banner.Destroying, function()
		uiTrove:Clean()
	end)

	-- ========================================================================
	-- 2) Guide 3D vers ta parcelle lorsque LocalPlayer porte la Capsule
	-- ========================================================================
	local activeGuideGui: BillboardGui? = nil
	local activeGuideLabel: TextLabel? = nil

	local function destroyParcelGuide()
		if activeGuideGui then
			activeGuideGui:Destroy()
			activeGuideGui = nil
			activeGuideLabel = nil
		end
	end

	local function updateParcelGuide(shouldShow: boolean)
		if not shouldShow then
			destroyParcelGuide()
			return
		end

		local state = ctx.GetState()
		local plotId = if type(state) == "table" then tonumber(state.plotId) else nil
		if not plotId then
			destroyParcelGuide()
			return
		end

		local gw = Workspace:FindFirstChild("GameWorld")
		local pf = if gw then gw:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
		local plotModel = if pf then pf:FindFirstChild("Plot_" .. tostring(plotId)) else nil
		local porch = if plotModel then plotModel:FindFirstChild("PorchSpawn", true) else nil
		if not porch or not porch:IsA("BasePart") then
			destroyParcelGuide()
			return
		end

		if not activeGuideGui or activeGuideGui.Parent ~= porch then
			destroyParcelGuide()
			local bb = Instance.new("BillboardGui")
			bb.Name = "StealDeliveryGuide"
			bb.Adornee = porch
			bb.Size = UDim2.fromOffset(250, 56)
			bb.StudsOffset = Vector3.new(0, 9.5, 0)
			bb.AlwaysOnTop = true
			bb.MaxDistance = 800
			bb.Parent = porch

			local lbl = Instance.new("TextLabel")
			lbl.Name = "GuideLabel"
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundColor3 = Color3.fromRGB(22, 36, 26)
			lbl.BackgroundTransparency = 0.12
			lbl.Font = Enum.Font.GothamBlack
			lbl.TextSize = 15
			lbl.TextColor3 = COLORS.AccentLime
			lbl.TextStrokeTransparency = 0.2
			lbl.Text = "🏡 LIVRE LA CAPSULE ICI !"
			lbl.Parent = bb

			UIHelpers.addCorner(lbl, 10)
			UIHelpers.addStroke(lbl, COLORS.AccentLime, 2)
			activeGuideGui = bb
			activeGuideLabel = lbl
		end

		if activeGuideLabel then
			local char = LocalPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				local dist = math.floor((hrp.Position - porch.Position).Magnitude)
				activeGuideLabel.Text = string.format("🏡 LIVRE LA CAPSULE ICI ! (%d m)", dist)
			else
				activeGuideLabel.Text = "🏡 LIVRE LA CAPSULE ICI !"
			end
		end
	end

	-- ========================================================================
	-- 3) Actions contextuelles (Téléport / Bousculer [F] / Bouclier [R])
	-- ========================================================================
	local function triggerCurrentAction()
		local evState = tostring(Workspace:GetAttribute("StealEventState") or "Idle")
		if evState == "Available" then
			AudioManager.PlayUI("Click")
			if ctx.Remotes and ctx.Remotes.TeleportRequest then
				ctx.Remotes.TeleportRequest:FireServer("StealArena")
			end
		elseif evState == "Carried" then
			local carrierId = tonumber(Workspace:GetAttribute("StealCarrierUserId")) or 0
			local nowClock = os.clock()
			if carrierId == LocalPlayer.UserId then
				if nowClock - lastShieldTrigger >= 0.45 then
					lastShieldTrigger = nowClock
					AudioManager.PlayUI("Click")
					if ctx.Remotes and ctx.Remotes.StealArenaAction then
						ctx.Remotes.StealArenaAction:FireServer("Shield")
					end
				end
			else
				if nowClock - lastShoveTrigger >= 0.45 then
					lastShoveTrigger = nowClock
					AudioManager.PlayUI("Click")
					if ctx.Remotes and ctx.Remotes.StealArenaAction then
						ctx.Remotes.StealArenaAction:FireServer("Shove")
					end
				end
			end
		end
	end

	uiTrove:Connect(ActionButton.MouseButton1Click, triggerCurrentAction)

	uiTrove:Connect(UserInputService.InputBegan, function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or UserInputService:GetFocusedTextBox() then
			return
		end
		if ctx.IsAnyModalOpen and ctx.IsAnyModalOpen() then
			return
		end
		local evState = tostring(Workspace:GetAttribute("StealEventState") or "Idle")
		if evState ~= "Carried" then
			return
		end
		local carrierId = tonumber(Workspace:GetAttribute("StealCarrierUserId")) or 0
		if
			(input.KeyCode == Enum.KeyCode.F and carrierId ~= LocalPlayer.UserId)
			or (input.KeyCode == Enum.KeyCode.R and carrierId == LocalPlayer.UserId)
		then
			triggerCurrentAction()
		end
	end)

	-- ========================================================================
	-- 4) Mise à jour temps réel du bandeau (attributs Workspace + BossBar)
	-- ========================================================================
	local function refreshBanner()
		-- Masque l'alerte PvP Arène pendant le tutoriel 60 s pour ne jamais recouvrir le bandeau tutoriel
		local tutBanner = ScreenGui:FindFirstChild("TutorialBanner")
		if tutBanner and tutBanner:IsA("GuiObject") and tutBanner.Visible then
			Banner.Visible = false
			return
		end

		-- Évite tout chevauchement avec WaveBadge / BossBar / WavePreviewCard selon la taille d'écran
		updateResponsiveStealBanner()

		local evState = tostring(Workspace:GetAttribute("StealEventState") or "Idle")
		if evState ~= "Available" and evState ~= "Carried" then
			Banner.Visible = false
			updateParcelGuide(false)
			return
		end

		Banner.Visible = true
		local seedLabel = tostring(Workspace:GetAttribute("StealSeedLabel") or "💎 Capsule Ultra-Rare")
		local endTime = tonumber(Workspace:GetAttribute("StealEventEndTime")) or 0
		local remSec = math.max(0, endTime - Workspace:GetServerTimeNow())
		local carrierId = tonumber(Workspace:GetAttribute("StealCarrierUserId")) or 0
		local carrierName = tostring(Workspace:GetAttribute("StealCarrierName") or "Un joueur")
		local shieldEndServer = tonumber(Workspace:GetAttribute("StealShieldEndTime")) or 0
		local shieldLeft = math.max(0, shieldEndServer - Workspace:GetServerTimeNow())

		if evState == "Available" then
			BannerStroke.Color = COLORS.AccentGold
			TitleLabel.TextColor3 = COLORS.AccentGold
			TitleLabel.Text = "💎 CAPSULE ULTRA-RARE À L'ARÈNE !"
			SubLabel.Text = string.format("%s • ⏳ %s", seedLabel, formatMMSS(remSec))
			ActionButton.BackgroundColor3 = COLORS.AccentGreen
			ActionButton.Text = "🏃 Y aller"
			updateParcelGuide(false)
		elseif carrierId == LocalPlayer.UserId then
			BannerStroke.Color = COLORS.AccentLime
			TitleLabel.TextColor3 = COLORS.AccentLime
			TitleLabel.Text = "🏃 RAMÈNE LA CAPSULE À TA PARCELLE !"
			local shieldTag = if shieldLeft > 0.1 then string.format(" • 🛡️ %.1fs", shieldLeft) else ""
			SubLabel.Text = string.format("%s • ⏳ %s%s", seedLabel, formatMMSS(remSec), shieldTag)

			local cdLeft = math.max(0, shieldCooldownSec - (os.clock() - lastShieldTrigger))
			if shieldLeft > 0.1 then
				ActionButton.BackgroundColor3 = Color3.fromRGB(48, 178, 224)
				ActionButton.Text = string.format("🛡️ Actif (%.1fs)", shieldLeft)
			elseif cdLeft > 0.1 then
				ActionButton.BackgroundColor3 = Color3.fromRGB(72, 86, 108)
				ActionButton.Text = string.format("🛡️ Recharge %ds", math.ceil(cdLeft))
			else
				ActionButton.BackgroundColor3 = Color3.fromRGB(42, 165, 220)
				ActionButton.Text = "🛡️ Bouclier (R)"
			end
			updateParcelGuide(true)
		else
			BannerStroke.Color = Color3.fromRGB(235, 72, 165)
			TitleLabel.TextColor3 = Color3.fromRGB(255, 118, 196)
			TitleLabel.Text = string.format("🚨 %s porte la Capsule !", carrierName)
			local shieldTag = if shieldLeft > 0.1 then string.format(" • 🛡️ %.1fs", shieldLeft) else ""
			SubLabel.Text = string.format("%s • ⏳ %s%s", seedLabel, formatMMSS(remSec), shieldTag)

			local cdLeft = math.max(0, shoveCooldownSec - (os.clock() - lastShoveTrigger))
			if cdLeft > 0.1 then
				ActionButton.BackgroundColor3 = Color3.fromRGB(92, 68, 86)
				ActionButton.Text = string.format("🥊 %.1fs", cdLeft)
			else
				ActionButton.BackgroundColor3 = Color3.fromRGB(218, 52, 118)
				ActionButton.Text = "🥊 Bousculer (F)"
			end
			updateParcelGuide(false)
		end
	end

	for _, attrName in ipairs({
		"StealEventState",
		"StealCarrierUserId",
		"StealCarrierName",
		"StealSeedLabel",
		"StealEventEndTime",
		"StealShieldEndTime",
	}) do
		uiTrove:Connect(Workspace:GetAttributeChangedSignal(attrName), refreshBanner)
	end

	uiTrove:Add(task.spawn(function()
		while Banner.Parent do
			local evState = tostring(Workspace:GetAttribute("StealEventState") or "Idle")
			if evState == "Available" or evState == "Carried" then
				refreshBanner()
				task.wait(0.2)
			else
				task.wait(1.0)
			end
		end
	end))

	refreshBanner()

	return {
		Banner = Banner,
		Refresh = refreshBanner,
	}
end

return StealSeedUI
