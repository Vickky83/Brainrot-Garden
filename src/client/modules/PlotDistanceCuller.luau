--!strict
--[[
	================================================================================
	PlotDistanceCuller.luau — Distance Culling Client 20 Parcelles (Étape 31)
	================================================================================
	NOTE : Module client commenté en français pour faciliter la lecture.

	Rôle du module :
	  - Maintenir 60 FPS sur mobile lorsque 20 parcelles tournent en simultané.
	  - Parcourir périodiquement (toutes les 0.35 s, zéro allocation par frame)
	    les parcelles dans `Workspace.GameWorld.Plots`.
	  - Désactiver (`Enabled = false`) les `BillboardGui` (`PlantStatusGui`, barres
	    de PV), `ParticleEmitter`, `Beam` et `Trail` des parcelles situées au-delà
	    de 95 studs (hystérésis unifiée 90 / 95 st via `VFXConfig`).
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

local PlotDistanceCuller = {}

-- Hystérésis unifiée 90 / 95 studs via VFXConfig : coupe au-delà de 95 st, réactive en dessous de 90 st
local CULL_OFF_DISTANCE: number = VFXConfig.CULL_OFF_DISTANCE_STUDS
local CULL_ON_DISTANCE: number = VFXConfig.CULL_DISTANCE_STUDS
local UPDATE_INTERVAL_SEC = 0.35

local moduleTrove: any = nil
local culledPlotStates: { [Instance]: boolean } = {}
local savedEnabledState: { [Instance]: boolean } = {}
local lastStats: CullingStats = {
	totalPlots = 0,
	activePlots = 0,
	culledPlots = 0,
	culledBillboards = 0,
	culledFX = 0,
}

local function getPlotCenterPosition(plotModel: Instance): Vector3?
	if plotModel:IsA("Model") then
		if plotModel.PrimaryPart then
			return plotModel.PrimaryPart.Position
		end
		return plotModel:GetPivot().Position
	elseif plotModel:IsA("BasePart") then
		return plotModel.Position
	end
	local base = plotModel:FindFirstChild("Ground", true) or plotModel:FindFirstChildWhichIsA("BasePart", true)
	if base and base:IsA("BasePart") then
		return base.Position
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

local function setPlotVisualsCulled(plotModel: Instance, shouldCull: boolean): (number, number)
	local billboardsTouched = 0
	local fxTouched = 0

	-- On cible uniquement les sous-dossiers dynamiques (Plants, Zombies, Projectiles, Orbs)
	-- afin de ne jamais casser les enseignes fixes du quartier (PlotSign)
	local targetFolders = { "Plants", "Zombies", "Projectiles", "Orbs" }
	for _, folderName in ipairs(targetFolders) do
		local folder = plotModel:FindFirstChild(folderName)
		if folder then
			for _, desc in ipairs(folder:GetDescendants()) do
				if desc:IsA("BillboardGui") then
					if shouldCull then
						if savedEnabledState[desc] == nil then
							savedEnabledState[desc] = desc.Enabled
						end
						if desc.Enabled then
							desc.Enabled = false
						end
						billboardsTouched += 1
					else
						local prev = savedEnabledState[desc]
						if prev ~= nil then
							desc.Enabled = prev
							savedEnabledState[desc] = nil
						else
							desc.Enabled = true
						end
					end
				elseif desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") then
					if shouldCull then
						if savedEnabledState[desc] == nil then
							savedEnabledState[desc] = desc.Enabled
						end
						if desc.Enabled then
							desc.Enabled = false
						end
						fxTouched += 1
					else
						local prev = savedEnabledState[desc]
						if prev ~= nil then
							desc.Enabled = prev
							savedEnabledState[desc] = nil
						end
					end
				end
			end
		end
	end

	return billboardsTouched, fxTouched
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
	end
	table.clear(culledPlotStates)
	table.clear(savedEnabledState)

	moduleTrove = Trove.new()
	local localPlayer = ctx.LocalPlayer or Players.LocalPlayer
	local getOwnPlotId = ctx.GetOwnPlotId
	local accum = UPDATE_INTERVAL_SEC -- Exécute dès la 1re frame

	moduleTrove:Connect(RunService.Heartbeat, function(dt: number)
		accum += dt
		if accum < UPDATE_INTERVAL_SEC then
			return
		end
		accum = 0

		local gw = Workspace:FindFirstChild("GameWorld")
		local plots = if gw then gw:FindFirstChild("Plots") else nil
		if not plots then
			return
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

		for _, plotModel in ipairs(plots:GetChildren()) do
			totalPlots += 1
			local currentlyCulled = culledPlotStates[plotModel] == true
			local nextCulled = currentlyCulled

			if isOwnPlot(plotModel, ownPlotId) then
				nextCulled = false
			else
				local center = getPlotCenterPosition(plotModel)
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

			-- Applique le culling en continu sur les parcelles lointaines pour couvrir aussi les nouveaux zombies/plantes apparus
			if nextCulled then
				culledPlotStates[plotModel] = true
				culledPlots += 1
				local bbCount, fxCount = setPlotVisualsCulled(plotModel, true)
				culledBillboards += bbCount
				culledFX += fxCount
			else
				activePlots += 1
				if currentlyCulled then
					culledPlotStates[plotModel] = false
					setPlotVisualsCulled(plotModel, false)
				end
			end
		end

		-- Nettoyage périodique des instances détruites dans savedEnabledState
		for inst in pairs(savedEnabledState) do
			if inst.Parent == nil then
				savedEnabledState[inst] = nil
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
