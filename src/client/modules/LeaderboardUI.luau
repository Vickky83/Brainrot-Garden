--!strict
--[[
	================================================================================
	LeaderboardUI.luau — Interface Classements Serveur, Amis & Global (Étape 20)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son fonctionnement et faciliter sa lecture.

	Rôle du module :
	  - Afficher le panneau modal `LeaderboardPanel` avec 3 onglets :
	      1. 🌐 Serveur (classement en temps réel des 20 joueurs de la session)
	      2. 🏆 Global Vagues (Top 10 mondial ou repli serveur en Studio)
	      3. 💰 Global Richesse (Top 10 mondial ou repli serveur en Studio)
	  - Offrir un bouton filtre `👥 Amis` pour ne garder que ses amis Roblox.
	  - Synchroniser automatiquement via `RequestLeaderboard` / `LeaderboardUpdate`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type LeaderboardUIContext = {
	ScreenGui: ScreenGui,
	UIHelpers: any,
	Remotes: {
		RequestLeaderboard: RemoteEvent?,
		LeaderboardUpdate: RemoteEvent?,
	},
	OnClose: (() -> ())?,
}

local LeaderboardUI = {}

function LeaderboardUI.Init(ctx: LeaderboardUIContext)
	local ScreenGui = ctx.ScreenGui
	local UIHelpers = ctx.UIHelpers
	local COLORS = UIHelpers.COLORS

	local uiTrove = Trove.new()
	local currentTab: "server" | "globalWave" | "globalCash" = "server"
	local friendsOnly = false
	local latestPayload: { [string]: any }? = nil

	-- Panneau principal Mobile-first (Scale + UISizeConstraint)
	local Panel = Instance.new("Frame")
	Panel.Name = "LeaderboardPanel"
	Panel.AnchorPoint = Vector2.new(0.5, 0.5)
	Panel.Position = UDim2.fromScale(0.5, 0.5)
	Panel.Size = UDim2.fromScale(0.68, 0.66)
	Panel.BackgroundColor3 = COLORS.PanelBg
	Panel.BackgroundTransparency = 0.04
	Panel.Visible = false
	Panel.ZIndex = 32
	Panel.Parent = ScreenGui
	UIHelpers.addCorner(Panel, 18)
	UIHelpers.addStroke(Panel, COLORS.AccentGold, 2)
	UIHelpers.addPadding(Panel, 16, 18, 16, 18)

	local panelConstraint = Instance.new("UISizeConstraint")
	panelConstraint.MinSize = Vector2.new(320, 280)
	panelConstraint.MaxSize = Vector2.new(660, 480)
	panelConstraint.Parent = Panel

	local HeaderTitle = Instance.new("TextLabel")
	HeaderTitle.Name = "HeaderTitle"
	HeaderTitle.BackgroundTransparency = 1
	HeaderTitle.Size = UDim2.new(0.75, 0, 0, 30)
	HeaderTitle.Font = Enum.Font.GothamBlack
	HeaderTitle.TextSize = 20
	HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
	HeaderTitle.TextColor3 = COLORS.AccentGold
	HeaderTitle.Text = "🏆 CLASSEMENTS — JARDINIERS"
	HeaderTitle.ZIndex = 33
	HeaderTitle.Parent = Panel

	local CloseButton = Instance.new("TextButton")
	CloseButton.Name = "CloseButton"
	CloseButton.AnchorPoint = Vector2.new(1, 0)
	CloseButton.Position = UDim2.fromScale(1, 0)
	CloseButton.Size = UDim2.fromOffset(32, 30)
	CloseButton.BackgroundColor3 = COLORS.AccentRed
	CloseButton.Font = Enum.Font.GothamBlack
	CloseButton.TextSize = 15
	CloseButton.TextColor3 = Color3.new(1, 1, 1)
	CloseButton.Text = "✕"
	CloseButton.ZIndex = 34
	CloseButton.Parent = Panel
	UIHelpers.addCorner(CloseButton, 8)

	-- Barre d'onglets + Filtre Amis
	local TabsBar = Instance.new("Frame")
	TabsBar.Name = "TabsBar"
	TabsBar.BackgroundTransparency = 1
	TabsBar.Position = UDim2.fromOffset(0, 38)
	TabsBar.Size = UDim2.new(1, 0, 0, 34)
	TabsBar.ZIndex = 33
	TabsBar.Parent = Panel

	local TabsLayout = Instance.new("UIListLayout")
	TabsLayout.FillDirection = Enum.FillDirection.Horizontal
	TabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	TabsLayout.Padding = UDim.new(0, 6)
	TabsLayout.Parent = TabsBar

	local function createTabBtn(name: string, order: number, text: string): TextButton
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.LayoutOrder = order
		btn.Size = UDim2.new(0.24, -4, 1, 0)
		btn.BackgroundColor3 = COLORS.PanelBgAlt
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = COLORS.TextPrimary
		btn.Text = text
		btn.ZIndex = 34
		btn.Parent = TabsBar
		UIHelpers.addCorner(btn, 8)
		UIHelpers.addStroke(btn, COLORS.Border, 1, 0.5)
		return btn
	end

	local ServerTabBtn = createTabBtn("ServerTabBtn", 1, "🌐 Serveur")
	local GlobalWaveTabBtn = createTabBtn("GlobalWaveTabBtn", 2, "🏆 Vagues")
	local GlobalCashTabBtn = createTabBtn("GlobalCashTabBtn", 3, "💰 Richesse")
	local FriendsFilterBtn = createTabBtn("FriendsFilterBtn", 4, "👥 Amis : OFF")

	local StatusInfoLabel = Instance.new("TextLabel")
	StatusInfoLabel.Name = "StatusInfoLabel"
	StatusInfoLabel.BackgroundTransparency = 1
	StatusInfoLabel.Position = UDim2.fromOffset(0, 76)
	StatusInfoLabel.Size = UDim2.new(1, 0, 0, 18)
	StatusInfoLabel.Font = Enum.Font.GothamMedium
	StatusInfoLabel.TextSize = 11
	StatusInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
	StatusInfoLabel.TextColor3 = COLORS.TextMuted
	StatusInfoLabel.Text = "Chargement du classement..."
	StatusInfoLabel.ZIndex = 33
	StatusInfoLabel.Parent = Panel

	local ListScroll = Instance.new("ScrollingFrame")
	ListScroll.Name = "ListScroll"
	ListScroll.Position = UDim2.fromOffset(0, 98)
	ListScroll.Size = UDim2.new(1, 0, 1, -102)
	ListScroll.BackgroundColor3 = COLORS.PanelBgAlt
	ListScroll.BackgroundTransparency = 0.25
	ListScroll.BorderSizePixel = 0
	ListScroll.ScrollBarThickness = 6
	ListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ListScroll.CanvasSize = UDim2.fromOffset(0, 0)
	ListScroll.ZIndex = 33
	ListScroll.Parent = Panel
	UIHelpers.addCorner(ListScroll, 12)
	UIHelpers.addPadding(ListScroll, 8, 8, 8, 8)

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Padding = UDim.new(0, 6)
	ListLayout.Parent = ListScroll

	local function updateTabVisuals()
		ServerTabBtn.BackgroundColor3 = if currentTab == "server" then COLORS.AccentBlue else COLORS.PanelBgAlt
		GlobalWaveTabBtn.BackgroundColor3 = if currentTab == "globalWave"
			then COLORS.AccentPurple
			else COLORS.PanelBgAlt
		GlobalCashTabBtn.BackgroundColor3 = if currentTab == "globalCash" then COLORS.AccentGold else COLORS.PanelBgAlt
		GlobalCashTabBtn.TextColor3 = if currentTab == "globalCash"
			then Color3.fromRGB(22, 22, 32)
			else COLORS.TextPrimary
		FriendsFilterBtn.BackgroundColor3 = if friendsOnly then COLORS.AccentGreen else COLORS.PanelBgAlt
		FriendsFilterBtn.Text = if friendsOnly then "👥 Amis : ON" else "👥 Amis : OFF"
	end

	local function renderRows()
		updateTabVisuals()
		for _, child in ipairs(ListScroll:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		if not latestPayload then
			StatusInfoLabel.Text = "Synchronisation en cours avec le serveur..."
			return
		end

		local sourceList: { any } = if currentTab == "globalWave"
			then (latestPayload.globalWave or {})
			elseif currentTab == "globalCash" then (latestPayload.globalCash or {})
			else (latestPayload.server or {})

		local filtered: { any } = {}
		for _, item in ipairs(sourceList) do
			if not friendsOnly or item.isFriend == true then
				table.insert(filtered, item)
			end
		end

		local studioNote = if latestPayload.studioFallback and currentTab ~= "server"
			then " (Repli live Studio : DataStore API désactivé)"
			else ""
		StatusInfoLabel.Text = string.format("%d entrée(s) affichée(s)%s", #filtered, studioNote)

		if #filtered == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.new(1, 0, 0, 44)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Font = Enum.Font.GothamBold
			emptyLbl.TextSize = 13
			emptyLbl.TextColor3 = COLORS.TextMuted
			emptyLbl.Text = if friendsOnly
				then "Aucun ami connecté dans ce classement."
				else "Aucune donnée disponible."
			emptyLbl.ZIndex = 34
			emptyLbl.Parent = ListScroll
			return
		end

		for i, entry in ipairs(filtered) do
			local rank = tonumber(entry.rank) or i
			local rankColor = if rank == 1
				then COLORS.AccentGold
				elseif rank == 2 then Color3.fromRGB(205, 215, 230)
				elseif rank == 3 then Color3.fromRGB(215, 140, 75)
				else COLORS.TextMuted

			local row = Instance.new("Frame")
			row.Name = "RankRow_" .. tostring(i)
			row.LayoutOrder = i
			row.Size = UDim2.new(1, 0, 0, 38)
			row.BackgroundColor3 = COLORS.CardBg
			row.ZIndex = 34
			row.Parent = ListScroll
			UIHelpers.addCorner(row, 8)
			UIHelpers.addStroke(row, rankColor, 1, if rank <= 3 then 0.25 else 0.75)
			UIHelpers.addPadding(row, 4, 10, 4, 10)

			local rankLbl = Instance.new("TextLabel")
			rankLbl.BackgroundTransparency = 1
			rankLbl.Size = UDim2.new(0, 42, 1, 0)
			rankLbl.Font = Enum.Font.GothamBlack
			rankLbl.TextSize = 14
			rankLbl.TextXAlignment = Enum.TextXAlignment.Left
			rankLbl.TextColor3 = rankColor
			rankLbl.Text = "#" .. tostring(rank)
			rankLbl.ZIndex = 35
			rankLbl.Parent = row

			local friendTag = if entry.isFriend then " 👥" else ""
			local nameLbl = Instance.new("TextLabel")
			nameLbl.BackgroundTransparency = 1
			nameLbl.Position = UDim2.fromOffset(44, 0)
			nameLbl.Size = UDim2.new(0.55, -44, 1, 0)
			nameLbl.Font = Enum.Font.GothamBold
			nameLbl.TextSize = 13
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nameLbl.TextColor3 = COLORS.TextPrimary
			nameLbl.Text = tostring(entry.name or "Jardinier") .. friendTag
			nameLbl.ZIndex = 35
			nameLbl.Parent = row

			local scoreText: string
			if currentTab == "globalCash" then
				scoreText = "💰 " .. UIHelpers.formatCash(tonumber(entry.cash) or 0)
			elseif currentTab == "globalWave" then
				scoreText = string.format("🌊 Vague %d", tonumber(entry.bestWave) or 0)
			else
				scoreText = string.format(
					"🌊 V.%d  |  💰 %s",
					tonumber(entry.bestWave) or 0,
					UIHelpers.formatCash(tonumber(entry.cash) or 0)
				)
			end

			local scoreLbl = Instance.new("TextLabel")
			scoreLbl.BackgroundTransparency = 1
			scoreLbl.Position = UDim2.fromScale(0.55, 0)
			scoreLbl.Size = UDim2.fromScale(0.45, 1)
			scoreLbl.Font = Enum.Font.GothamBlack
			scoreLbl.TextSize = 12
			scoreLbl.TextXAlignment = Enum.TextXAlignment.Right
			scoreLbl.TextColor3 = COLORS.AccentLime
			scoreLbl.Text = scoreText
			scoreLbl.ZIndex = 35
			scoreLbl.Parent = row
		end
	end

	local function refresh()
		renderRows()
		if ctx.Remotes and ctx.Remotes.RequestLeaderboard then
			ctx.Remotes.RequestLeaderboard:FireServer()
		end
	end

	uiTrove:Connect(ServerTabBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		currentTab = "server"
		renderRows()
	end)
	uiTrove:Connect(GlobalWaveTabBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		currentTab = "globalWave"
		renderRows()
	end)
	uiTrove:Connect(GlobalCashTabBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Tab")
		currentTab = "globalCash"
		renderRows()
	end)
	uiTrove:Connect(FriendsFilterBtn.MouseButton1Click, function()
		AudioManager.PlayUI("Click")
		friendsOnly = not friendsOnly
		renderRows()
	end)
	uiTrove:Connect(CloseButton.MouseButton1Click, function()
		AudioManager.PlayUI("Close")
		if ctx.OnClose then
			ctx.OnClose()
		else
			Panel.Visible = false
		end
	end)

	if ctx.Remotes and ctx.Remotes.LeaderboardUpdate then
		uiTrove:Connect(ctx.Remotes.LeaderboardUpdate.OnClientEvent, function(payload: any)
			if typeof(payload) == "table" then
				latestPayload = payload
				if Panel.Visible then
					renderRows()
				end
			end
		end)
	end

	uiTrove:Connect(Panel.Destroying, function()
		uiTrove:Destroy()
	end)

	updateTabVisuals()

	return {
		Panel = Panel,
		Refresh = refresh,
		ApplyData = function(payload: any)
			if typeof(payload) == "table" then
				latestPayload = payload
				if Panel.Visible then
					renderRows()
				end
			end
		end,
		Destroy = function()
			uiTrove:Destroy()
		end,
	}
end

return LeaderboardUI
