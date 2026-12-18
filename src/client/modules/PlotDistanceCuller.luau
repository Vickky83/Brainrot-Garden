--!strict
--[[
	================================================================================
	PlotDistanceCuller.luau — Distance Culling Client 20 Parcelles (Étape 31)
	================================================================================
	NOTE : Module client commenté en français pour faciliter la lecture.

	Rôle du module :
	  - Maintenir 60 FPS sur mobile lorsque 20 parcelles tournent en simultané.
	  - Écouter de manière événementielle (`DescendantAdded` / `DescendantRemoving`)
	    les sous-dossiers dynamiques (`Plants`, `Zombies`, `Projectiles`, `Orbs`) de
	    chaque parcelle dans `Workspace.GameWorld.Plots` sans aucun `GetDescendants()`
	    périodique toutes les 0.35 s.
	  - Désactiver (`Enabled = false`) les `BillboardGui` (`PlantStatusGui`, barres
	    de PV), `ParticleEmitter`, `Beam`, `Trail` et `PointLight` des parcelles
	    situées au-delà de 95 studs (hystérésis unifiée 90 / 95 st via `VFXConfig`).
	  - Ne jamais figer `centerPos` sur un modèle vide avant le streaming d'au moins
	    un `BasePart` (`StreamingTargetRadius = 320` st).
	  - Ne jamais masquer la parcelle appartenant au joueur local.
	  - Exposer `GetStats()` pour les audits performance et stress-tests Studio.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))

export type PlotDistanceCullerContext = {
	LocalPlayer: Player?,
	GetOwnPlotId: (() -> number?)?,
}

export type CullingStats = {
	totalPlots: number,
	activePlots: number,
	culledPlots: number,
	culledBillboards: number,
	culledFX: number,
}

type PlotCacheEntry = {
	plotModel: Instance,
	plotTrove: any,
	centerPos: Vector3?,
	isCulled: boolean,
	targets: { [Instance]: boolean },
	billboardCount: number,
	fxCount: number,
	folderTroves: { [Instance]: any },
	folderTargets: { [Instance]: { [Instance]: boolean } },
}

local PlotDistanceCuller = {}

-- Hystérésis unifiée 90 / 95 studs via VFXConfig : coupe au-delà de 95 st, réactive en dessous de 90 st
local CULL_OFF_DISTANCE: number = VFXConfig.CULL_OFF_DISTANCE_STUDS
local CULL_ON_DISTANCE: number = VFXConfig.CULL_DISTANCE_STUDS
local UPDATE_INTERVAL_SEC = 0.35

local TARGET_FOLDER_NAMES: { [string]: boolean } = {
	Plants = true,
	Zombies = true,
	Projectiles = true,
	Orbs = true,
}

local moduleTrove: any = nil
local plotEntries: { [Instance]: PlotCacheEntry } = {}
local savedEnabledState: { [Instance]: boolean } = {}
local lastStats: CullingStats = {
	totalPlots = 0,
	activePlots = 0,
	culledPlots = 0,
	culledBillboards = 0,
	culledFX = 0,
}

local function isCullableVisual(inst: Instance): boolean
	return inst:IsA("BillboardGui")
		or inst:IsA("ParticleEmitter")
		or inst:IsA("Beam")
		or inst:IsA("Trail")
		or inst:IsA("PointLight")
end

-- Ne résout la position qu'après le streaming d'au moins un BasePart réel (évite Vector3.zero sur Model vide)
local function resolveStreamedPlotCenter(plotModel: Instance): Vector3?
	local originPart = plotModel:FindFirstChild("OriginPart")
	if originPart and originPart:IsA("BasePart") then
		return originPart.Position
	end
	if plotModel:IsA("Model") and plotModel.PrimaryPart then
		return plotModel.PrimaryPart.Position
	end
	if plotModel:IsA("BasePart") then
		return plotModel.Position
	end
	local ground = plotModel:FindFirstChild("Ground", true)
	if ground and ground:IsA("BasePart") then
		return ground.Position
	end
	local anyPart = plotModel:FindFirstChildWhichIsA("BasePart", true)
	if anyPart then
		return anyPart.Position
	end
	return nil
end

local function isOwnPlot(plotModel: Instance, ownPlotId: number?): boolean
	if type(ownPlotId) ~= "number" then
		return false
	end
	local attrId = plotModel:GetAttribute("PlotId")
	if tonumber(attrId) == ownPlotId then
		return true
	end
	return plotModel.Name == ("Plot_" .. tostring(ownPlotId))
end

local function applyCullToTarget(inst: Instance, shouldCull: boolean)
	if shouldCull then
		if savedEnabledState[inst] == nil then
			savedEnabledState[inst] = (inst :: any).Enabled == true
		end
		if (inst :: any).Enabled then
			(inst :: any).Enabled = false
		end
	else
		local prev = savedEnabledState[inst]
		if prev ~= nil then
			(inst :: any).Enabled = prev
			savedEnabledState[inst] = nil
		elseif inst:IsA("BillboardGui") then
			inst.Enabled = true
		end
	end
end

local function addTargetToEntry(entry: PlotCacheEntry, folder: Instance, inst: Instance)
	if entry.targets[inst] then
		return
	end
	entry.targets[inst] = true
	local fSet = entry.folderTargets[folder]
	if fSet then
		fSet[inst] = true
	end
	if inst:IsA("BillboardGui") then
		entry.billboardCount += 1
	else
		entry.fxCount += 1
	end
	if entry.isCulled then
		applyCullToTarget(inst, true)
	end
end

local function removeTargetFromEntry(entry: PlotCacheEntry, folder: Instance, inst: Instance)
	if not entry.targets[inst] then
		return
	end
	entry.targets[inst] = nil
	local fSet = entry.folderTargets[folder]
	if fSet then
		fSet[inst] = nil
	end
	if inst:IsA("BillboardGui") then
		entry.billboardCount = math.max(0, entry.billboardCount - 1)
	else
		entry.fxCount = math.max(0, entry.fxCount - 1)
	end
	savedEnabledState[inst] = nil
end

local function applyPlotCullTransition(entry: PlotCacheEntry, shouldCull: boolean)
	if entry.isCulled == shouldCull then
		return
	end
	entry.isCulled = shouldCull
	for inst in pairs(entry.targets) do
		if inst.Parent then
			applyCullToTarget(inst, shouldCull)
		else
			savedEnabledState[inst] = nil
			entry.targets[inst] = nil
		end
	end
end

local function unbindTargetFolder(entry: PlotCacheEntry, folder: Instance)
	local fTrove = entry.folderTroves[folder]
	if fTrove then
		entry.folderTroves[folder] = nil
		entry.plotTrove:Pop(fTrove)
		fTrove:Destroy()
	end
	local fSet = entry.folderTargets[folder]
	if fSet then
		entry.folderTargets[folder] = nil
		for inst in pairs(fSet) do
			if entry.targets[inst] then
				entry.targets[inst] = nil
				if inst:IsA("BillboardGui") then
					entry.billboardCount = math.max(0, entry.billboardCount - 1)
				else
					entry.fxCount = math.max(0, entry.fxCount - 1)
				end
			end
			savedEnabledState[inst] = nil
		end
	end
end

local function bindTargetFolder(entry: PlotCacheEntry, folder: Instance)
	if not TARGET_FOLDER_NAMES[folder.Name] or entry.folderTroves[folder] then
		return
	end
	local fTrove = entry.plotTrove:Extend()
	entry.folderTroves[folder] = fTrove
	entry.folderTargets[folder] = {}

	-- Scan unique à l'enregistrement du dossier (plus aucun GetDescendants() toutes les 0.35 s)
	for _, desc in ipairs(folder:GetDescendants()) do
		if isCullableVisual(desc) then
			addTargetToEntry(entry, folder, desc)
		end
	end

	fTrove:Connect(folder.DescendantAdded, function(desc: Instance)
		if isCullableVisual(desc) then
			addTargetToEntry(entry, folder, desc)
		end
	end)
	fTrove:Connect(folder.DescendantRemoving, function(desc: Instance)
		if entry.targets[desc] then
			removeTargetFromEntry(entry, folder, desc)
		end
	end)
end

local function unregisterPlot(plotModel: Instance)
	local entry = plotEntries[plotModel]
	if not entry then
		return
	end
	plotEntries[plotModel] = nil
	if entry.isCulled then
		applyPlotCullTransition(entry, false)
	end
	for inst in pairs(entry.targets) do
		savedEnabledState[inst] = nil
	end
	table.clear(entry.targets)
	table.clear(entry.folderTargets)
	table.clear(entry.folderTroves)
	if moduleTrove then
		moduleTrove:Pop(entry.plotTrove)
	end
	entry.plotTrove:Destroy()
end

local function registerPlot(plotModel: Instance)
	if not moduleTrove or plotEntries[plotModel] or not plotModel.Parent then
		return
	end
	local plotTrove = moduleTrove:Extend()
	local entry: PlotCacheEntry = {
		plotModel = plotModel,
		plotTrove = plotTrove,
		centerPos = resolveStreamedPlotCenter(plotModel),
		isCulled = false,
		targets = {},
		billboardCount = 0,
		fxCount = 0,
		folderTroves = {},
		folderTargets = {},
	}
	plotEntries[plotModel] = entry

	for _, child in ipairs(plotModel:GetChildren()) do
		if TARGET_FOLDER_NAMES[child.Name] then
			bindTargetFolder(entry, child)
		end
	end

	plotTrove:Connect(plotModel.ChildAdded, function(child: Instance)
		if TARGET_FOLDER_NAMES[child.Name] then
			bindTargetFolder(entry, child)
		elseif not entry.centerPos then
			entry.centerPos = resolveStreamedPlotCenter(plotModel)
		end
	end)
	plotTrove:Connect(plotModel.ChildRemoved, function(child: Instance)
		if entry.folderTroves[child] then
			unbindTargetFolder(entry, child)
		end
	end)
	plotTrove:Connect(plotModel.Destroying, function()
		unregisterPlot(plotModel)
	end)
end

function PlotDistanceCuller.GetStats(): CullingStats
	return {
		totalPlots = lastStats.totalPlots,
		activePlots = lastStats.activePlots,
		culledPlots = lastStats.culledPlots,
		culledBillboards = lastStats.culledBillboards,
		culledFX = lastStats.culledFX,
	}
end

function PlotDistanceCuller.Init(ctx: PlotDistanceCullerContext)
	if moduleTrove then
		moduleTrove:Destroy()
		moduleTrove = nil
	end
	table.clear(plotEntries)
	table.clear(savedEnabledState)

	moduleTrove = Trove.new()
	local localPlayer = ctx.LocalPlayer or Players.LocalPlayer
	local getOwnPlotId = ctx.GetOwnPlotId
	local accum = UPDATE_INTERVAL_SEC -- Exécute dès la 1re frame

	local hookedPlotsFolder: Instance? = nil
	local function bindPlotsFolder(plotsFolder: Instance)
		if not moduleTrove or hookedPlotsFolder == plotsFolder then
			return
		end
		hookedPlotsFolder = plotsFolder
		for _, plotModel in ipairs(plotsFolder:GetChildren()) do
			registerPlot(plotModel)
		end
		moduleTrove:Connect(plotsFolder.ChildAdded, function(plotModel: Instance)
			registerPlot(plotModel)
		end)
		moduleTrove:Connect(plotsFolder.ChildRemoved, function(plotModel: Instance)
			unregisterPlot(plotModel)
		end)
	end

	local function tryAttachGameWorld(gw: Instance)
		local plots = gw:FindFirstChild("Plots")
		if plots then
			bindPlotsFolder(plots)
		elseif moduleTrove then
			moduleTrove:Connect(gw.ChildAdded, function(sub: Instance)
				if sub.Name == "Plots" then
					bindPlotsFolder(sub)
				end
			end)
		end
	end

	local gwInit = Workspace:FindFirstChild("GameWorld")
	if gwInit then
		tryAttachGameWorld(gwInit)
	else
		moduleTrove:Connect(Workspace.ChildAdded, function(child: Instance)
			if child.Name == "GameWorld" then
				tryAttachGameWorld(child)
			end
		end)
	end

	-- Restauration propre de toutes les instances lors de la destruction du module
	moduleTrove:Add(function()
		for plotModel in pairs(table.clone(plotEntries)) do
			unregisterPlot(plotModel)
		end
		for inst, prev in pairs(savedEnabledState) do
			if inst.Parent then
				(inst :: any).Enabled = prev
			end
		end
		table.clear(savedEnabledState)
		table.clear(plotEntries)
	end)

	moduleTrove:Connect(RunService.Heartbeat, function(dt: number)
		accum += dt
		if accum < UPDATE_INTERVAL_SEC then
			return
		end
		accum = 0

		if not hookedPlotsFolder or not hookedPlotsFolder.Parent then
			local gw = Workspace:FindFirstChild("GameWorld")
			local plots = if gw then gw:FindFirstChild("Plots") else nil
			if plots then
				bindPlotsFolder(plots)
			else
				return
			end
		end

		local cam = Workspace.CurrentCamera
		local char = if localPlayer then localPlayer.Character else nil
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local refPos: Vector3
		if hrp and hrp:IsA("BasePart") then
			refPos = hrp.Position
		elseif cam then
			refPos = cam.CFrame.Position
		else
			return
		end

		local ownPlotId = if getOwnPlotId then getOwnPlotId() else nil
		local totalPlots = 0
		local activePlots = 0
		local culledPlots = 0
		local culledBillboards = 0
		local culledFX = 0

		for plotModel, entry in pairs(plotEntries) do
			if not plotModel.Parent then
				unregisterPlot(plotModel)
				continue
			end
			totalPlots += 1
			local currentlyCulled = entry.isCulled
			local nextCulled = currentlyCulled

			if isOwnPlot(plotModel, ownPlotId) then
				nextCulled = false
			else
				local center = entry.centerPos
				if not center then
					center = resolveStreamedPlotCenter(plotModel)
					if center then
						entry.centerPos = center
					end
				end
				if center then
					local dist = (center - refPos).Magnitude
					if currentlyCulled then
						if dist <= CULL_ON_DISTANCE then
							nextCulled = false
						end
					else
						if dist > CULL_OFF_DISTANCE then
							nextCulled = true
						end
					end
				end
			end

			if nextCulled ~= currentlyCulled then
				applyPlotCullTransition(entry, nextCulled)
			end

			if entry.isCulled then
				culledPlots += 1
				culledBillboards += entry.billboardCount
				culledFX += entry.fxCount
			else
				activePlots += 1
			end
		end

		lastStats.totalPlots = totalPlots
		lastStats.activePlots = activePlots
		lastStats.culledPlots = culledPlots
		lastStats.culledBillboards = culledBillboards
		lastStats.culledFX = culledFX
	end)

	return PlotDistanceCuller
end

return PlotDistanceCuller
