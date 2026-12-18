--!strict
--[[
	PlotManager.luau
	Manages the 20 player plots dynamically: spawns a plot only when a player joins,
	destroys it when they leave, maintains persistent streaming ownership,
	parcel tier visuals, signage, and destination teleports.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(SharedFolder:WaitForChild("GameConfig") :: any) :: any

local ModulesFolder = ServerScriptService:WaitForChild("Modules")
local WorldBuilder = require(ModulesFolder:WaitForChild("WorldBuilder") :: any) :: any

export type PlotState = {
	unlockedTier: number,
	waveActive: boolean,
	waveNumber: number,
	sun: number,
	plantsCount: number,
}

export type PlotData = {
	id: number,
	model: Model,
	originCFrame: CFrame,
	ownerUserId: number,
	tiles: { BasePart },
	tileMap: { [string]: BasePart },
	plantsFolder: Folder,
	zombiesFolder: Folder,
	projectilesFolder: Folder,
	orbsFolder: Folder,
	porchSpawnCFrame: CFrame,
	signLabel: TextLabel?,
	signLabels: { TextLabel },
	state: PlotState,
}

local PlotManager = {}

local plotsById: { [number]: PlotData } = {}
local plotsByUserId: { [number]: PlotData } = {}
local managedPlotsFolder: Folder? = nil
local maxPlots: number = (GameConfig.MAX_PLOTS :: number?) or 20

local TIER_LOCKED_COLORS: { [number]: Color3 } = {
	[2] = Color3.fromRGB(102, 122, 98),
	[3] = Color3.fromRGB(92, 110, 96),
	[4] = Color3.fromRGB(82, 98, 92),
	[5] = Color3.fromRGB(70, 84, 82),
}

local UNLOCKED_LIGHT_GREEN = Color3.fromRGB(98, 178, 66)
local UNLOCKED_DARK_GREEN = Color3.fromRGB(82, 158, 56)

local function getTileKey(row: number, col: number): string
	return tostring(row) .. "_" .. tostring(col)
end

local function getDefaultSun(): number
	if type(GameConfig) == "table" and type(GameConfig.STARTING_CASH) == "number" then
		return GameConfig.STARTING_CASH
	end
	return 80
end

local function createPlotData(plotId: number, plotModel: Model): PlotData
	local originPart = plotModel:FindFirstChild("OriginPart")
	local originCFrame = if originPart and originPart:IsA("BasePart") then originPart.CFrame else plotModel:GetPivot()

	local tilesFolder = plotModel:FindFirstChild("Tiles")
	local tiles: { BasePart } = {}
	local tileMap: { [string]: BasePart } = {}

	if tilesFolder then
		for _, tileInst in ipairs(tilesFolder:GetChildren()) do
			if tileInst:IsA("BasePart") then
				table.insert(tiles, tileInst)
				local r = (tileInst:GetAttribute("Row") :: number?) or 1
				local c = (tileInst:GetAttribute("Col") :: number?) or 1
				tileMap[getTileKey(r, c)] = tileInst
			end
		end
		table.sort(tiles, function(a: BasePart, b: BasePart): boolean
			local ar = (a:GetAttribute("Row") :: number?) or 0
			local br = (b:GetAttribute("Row") :: number?) or 0
			if ar ~= br then
				return ar < br
			end
			local ac = (a:GetAttribute("Col") :: number?) or 0
			local bc = (b:GetAttribute("Col") :: number?) or 0
			return ac < bc
		end)
	end

	local envFolder = plotModel:FindFirstChild("Environment")
	local porchSpawn = if envFolder then envFolder:FindFirstChild("PorchSpawn") else nil
	local porchSpawnCFrame = if porchSpawn and porchSpawn:IsA("BasePart")
		then porchSpawn.CFrame
		else originCFrame * CFrame.new(-41, 2, 0) * CFrame.Angles(0, -math.pi * 0.5, 0)

	local signLabels: { TextLabel } = {}
	local signLabel: TextLabel? = nil
	if envFolder then
		for _, desc in ipairs(envFolder:GetDescendants()) do
			if desc:IsA("TextLabel") and (desc.Name == "SignLabel" or desc.Name == "SignLabelBack") then
				table.insert(signLabels, desc)
				if desc.Name == "SignLabel" and not signLabel then
					signLabel = desc
				end
			end
		end
	end
	if not signLabel and #signLabels > 0 then
		signLabel = signLabels[1]
	end

	local plantsFolder = plotModel:FindFirstChild("Plants") :: Folder
	local zombiesFolder = plotModel:FindFirstChild("Zombies") :: Folder
	local projectilesFolder = plotModel:FindFirstChild("Projectiles") :: Folder
	local orbsFolder = plotModel:FindFirstChild("Orbs") :: Folder

	return {
		id = plotId,
		model = plotModel,
		originCFrame = originCFrame,
		ownerUserId = 0,
		tiles = tiles,
		tileMap = tileMap,
		plantsFolder = plantsFolder,
		zombiesFolder = zombiesFolder,
		projectilesFolder = projectilesFolder,
		orbsFolder = orbsFolder,
		porchSpawnCFrame = porchSpawnCFrame,
		signLabel = signLabel,
		signLabels = signLabels,
		state = {
			unlockedTier = 1,
			waveActive = false,
			waveNumber = 0,
			sun = getDefaultSun(),
			plantsCount = 0,
		},
	}
end

function PlotManager.Init(plotsFolder: Folder)
	table.clear(plotsById)
	table.clear(plotsByUserId)
	managedPlotsFolder = plotsFolder
	maxPlots = (type(GameConfig) == "table" and tonumber(GameConfig.MAX_PLOTS)) or 20
	plotsFolder:ClearAllChildren()
end

function PlotManager.AssignPlot(player: Player): PlotData?
	local existing = plotsByUserId[player.UserId]
	if existing then
		return existing
	end

	local plotsFolder = managedPlotsFolder
	if not plotsFolder then
		local gw = Workspace:FindFirstChild("GameWorld")
		local found = if gw then gw:FindFirstChild("Plots") else nil
		if found and found:IsA("Folder") then
			plotsFolder = found
			managedPlotsFolder = found
		end
	end
	if not plotsFolder then
		return nil
	end

	local chosenPlotId: number? = nil
	for plotId = 1, maxPlots do
		if plotsById[plotId] == nil then
			chosenPlotId = plotId
			break
		end
	end

	if not chosenPlotId then
		return nil
	end

	local plotModel: Model = WorldBuilder.BuildPlot(chosenPlotId, plotsFolder)
	local plotData = createPlotData(chosenPlotId, plotModel)
	plotData.ownerUserId = player.UserId
	plotsById[chosenPlotId] = plotData
	plotsByUserId[player.UserId] = plotData
	plotModel:SetAttribute("OwnerUserId", player.UserId)

	pcall(function()
		plotModel:AddPersistentPlayer(player)
	end)

	PlotManager.ApplyParcelTierVisuals(plotData, 1)
	PlotManager.UpdatePlotSign(plotData, "🏡 Parcelle #" .. tostring(chosenPlotId) .. " — " .. player.DisplayName)
	return plotData
end

function PlotManager.ReleasePlot(player: Player): PlotData?
	local plot = plotsByUserId[player.UserId]
	if not plot then
		for _, candidate in pairs(plotsById) do
			if candidate.ownerUserId == player.UserId then
				plot = candidate
				break
			end
		end
	end

	if not plot then
		return nil
	end

	plotsByUserId[player.UserId] = nil
	plotsById[plot.id] = nil
	plot.ownerUserId = 0

	pcall(function()
		plot.model:RemovePersistentPlayer(player)
	end)

	if plot.model and plot.model.Parent then
		plot.model:Destroy()
	end

	return plot
end

function PlotManager.GetPlayerPlot(player: Player): PlotData?
	return plotsByUserId[player.UserId]
end

function PlotManager.GetPlotById(plotId: number): PlotData?
	return plotsById[plotId]
end

function PlotManager.GetTile(plot: PlotData, row: number, col: number): BasePart?
	return plot.tileMap[getTileKey(row, col)]
end

function PlotManager.ApplyParcelTierVisuals(plot: PlotData, unlockedTier: number)
	plot.state.unlockedTier = unlockedTier

	for _, tile in ipairs(plot.tiles) do
		local row = (tile:GetAttribute("Row") :: number?) or 1
		local col = (tile:GetAttribute("Col") :: number?) or 1
		local zoneTier = (tile:GetAttribute("ZoneTier") :: number?) or 1
		local isUnlocked = zoneTier <= unlockedTier

		tile:SetAttribute("Unlocked", isUnlocked)
		if isUnlocked then
			tile.Material = Enum.Material.Grass
			tile.Color = if (row + col) % 2 == 0 then UNLOCKED_LIGHT_GREEN else UNLOCKED_DARK_GREEN
		else
			tile.Material = Enum.Material.Slate
			tile.Color = TIER_LOCKED_COLORS[zoneTier] or Color3.fromRGB(84, 98, 90)
		end
	end
end

function PlotManager.UpdatePlotSign(plot: PlotData, text: string)
	if #plot.signLabels > 0 then
		for _, label in ipairs(plot.signLabels) do
			label.Text = text
		end
	elseif plot.signLabel then
		plot.signLabel.Text = text
	end
end

function PlotManager.TeleportPlayerTo(player: Player, destination: string): boolean
	local character = player.Character
	if not character then
		return false
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart or not rootPart:IsA("BasePart") then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then
		return false
	end

	local targetCFrame: CFrame? = nil

	if destination == "Plot" then
		local plot = PlotManager.GetPlayerPlot(player)
		if not plot then
			return false
		end
		targetCFrame = plot.porchSpawnCFrame * CFrame.new(0, 2.5, 0)
	elseif destination == "Hub" then
		local spawnLoc = Workspace:FindFirstChildOfClass("SpawnLocation")
		if spawnLoc then
			targetCFrame = spawnLoc.CFrame * CFrame.new(0, 3, 0)
		else
			targetCFrame = CFrame.new(0, 4, 28)
		end
	elseif destination == "Weeds" then
		targetCFrame = CFrame.new(0, 4, 16)
	elseif destination == "Machine" then
		targetCFrame = CFrame.lookAt(Vector3.new(-32, 4, -14), Vector3.new(-32, 4, -22))
	elseif destination == "Shop" then
		targetCFrame = CFrame.lookAt(Vector3.new(32, 4, -14), Vector3.new(32, 4, -22))
	elseif destination == "StealArena" then
		targetCFrame = CFrame.lookAt(Vector3.new(0, 4, -38), Vector3.new(0, 4, -58))
	else
		return false
	end

	if not targetCFrame then
		return false
	end

	local dist = (rootPart.Position - targetCFrame.Position).Magnitude
	if dist > 180 then
		pcall(function()
			player:RequestStreamAroundAsync(targetCFrame.Position, 5)
		end)
		if not player.Parent or player.Character ~= character or not character.Parent or not rootPart.Parent then
			return false
		end
		if humanoid and humanoid.Health <= 0 then
			return false
		end
	end

	if humanoid and humanoid.Sit then
		humanoid.Sit = false
	end
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(targetCFrame)
	return true
end

return PlotManager
