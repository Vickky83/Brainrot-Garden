--!strict
--[[
	================================================================================
	CombatStressBenchmark.luau — Benchmark Serveur 20 Parcelles Simultanées
	================================================================================
	Rôle dans Brainrot Garden :
	  - Exécute un stress-test réaliste de 20 parcelles actives en parallèle
	    (120 plantes + 80 zombies) et mesure les temps Heartbeat moyen et p95 (ms)
	    ainsi que le nombre d'événements VFX / réseau générés.
	================================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local PlantVisualsAndTools = require(script.Parent:WaitForChild("PlantVisualsAndTools"))
local CombatSimulation = require(script.Parent:WaitForChild("CombatSimulation"))

type PlotRuntimeState = CombatTypes.PlotRuntimeState
type PlantRuntime = CombatTypes.PlantRuntime

local S = CombatTypes.State
local CombatStressBenchmark = {}

function CombatStressBenchmark.Run20PlotStressBenchmark(
	durationSec: number?,
	hooks: {
		CreatePlotRuntimeState: (Player, { [string]: any }) -> PlotRuntimeState,
		RemovePlotState: (number) -> (),
	}
): { [string]: any }
	if not RunService:IsStudio() then
		return { ok = false, reason = "StudioOnly" }
	end

	local simDuration = math.clamp(tonumber(durationSec) or 4.0, 1.0, 15.0)
	local realOwner = Players:GetPlayers()[1]
	if not realOwner then
		return { ok = false, reason = "NoPlayer" }
	end

	local gw = Workspace:FindFirstChild("GameWorld")
	local plotsFolder = if gw then gw:FindFirstChild("Plots") else nil
	if not plotsFolder or not plotsFolder:IsA("Folder") then
		return { ok = false, reason = "NoPlotsFolder" }
	end
	local ServerScriptService = game:GetService("ServerScriptService")
	local WorldBuilder: any = (require :: any)(ServerScriptService:WaitForChild("Modules"):WaitForChild("WorldBuilder"))

	local syntheticEntries: { { plotId: number, model: Model } } = {}
	local roster =
		{ "PistoSigma", "TournesolSkibidi", "CactusTungTung", "ChampiAcide", "BombaBrainrot", "NoixGigaChad" }
	local totalSyntheticPlants = 0
	local totalSyntheticZombies = 0

	for plotId = 1, (tonumber(S.ctx.GameConfig.MAX_PLOTS) or 20) do
		if not S.plotStates[plotId] then
			local plotModel: Model = WorldBuilder.BuildPlot(plotId, plotsFolder)
			local originPart = plotModel:FindFirstChild("OriginPart")
			local originCF = if originPart and originPart:IsA("BasePart")
				then originPart.CFrame
				else plotModel:GetPivot()
			local synthPlot = {
				id = plotId,
				model = plotModel,
				originCFrame = originCF,
				ownerUserId = 0,
				tiles = {},
				tileMap = {},
				plantsFolder = plotModel:FindFirstChild("Plants"),
				zombiesFolder = plotModel:FindFirstChild("Zombies"),
				projectilesFolder = plotModel:FindFirstChild("Projectiles"),
				orbsFolder = plotModel:FindFirstChild("Orbs"),
			}

			local fakeState = hooks.CreatePlotRuntimeState(realOwner, synthPlot)
			fakeState.isBenchmarkPlot = true
			fakeState.wave = 3
			fakeState.waveActive = true
			fakeState.hpMultiplier = 3.0
			table.insert(syntheticEntries, { plotId = plotId, model = plotModel })

			-- 6 plantes actives sur les 3 lignes centrales (colonnes 1 et 2)
			local plantIdx = 0
			for r = 2, 4 do
				for c = 1, 2 do
					plantIdx += 1
					local pId = roster[((plantIdx - 1) % #roster) + 1]
					local cfg = S.ctx.GameConfig.PLANTS[pId] or S.ctx.GameConfig.PLANTS.PistoSigma
					local tileCF = S.ctx.GameConfig.GRID.GetTileWorldCFrame(originCF, r, c)
					local localPos = originCF:ToObjectSpace(tileCF).Position
					local plantModel = S.ctx.AssetRegistry.CloneModularPlant(pId, nil, nil, nil, nil)
					plantModel:SetAttribute("PlantId", pId)
					plantModel:SetAttribute("GrowDone", true)
					plantModel:PivotTo(tileCF)
					plantModel.Parent = CombatTypes.getPlantsParent(synthPlot)
					local statusGui, statusBarFill, statusLabel, statusHpBarBg, statusHpBarFill =
						PlantVisualsAndTools.attachPlantStatusGui(plantModel)

					local plantObj: PlantRuntime = {
						plantId = pId,
						seedKey = pId,
						displayName = cfg.name or pId,
						row = r,
						col = c,
						localX = localPos.X,
						localZ = localPos.Z,
						worldPos = tileCF.Position,
						hp = cfg.maxHp or 120,
						maxHp = cfg.maxHp or 120,
						damage = cfg.damage or 20,
						canShoot = (cfg.damage or 0) > 0,
						attackInterval = cfg.fireRate or 1.35,
						projectileSpeed = cfg.projectileSpeed or 26,
						shotsPerVolley = cfg.shotsPerVolley or 1,
						volleyDelay = cfg.volleyDelay or 0.14,
						element = cfg.defaultElement or "Neutre",
						trait = "Aucun",
						projectileColor = cfg.projectileColor or CombatTypes.ELEMENT_COLORS.Neutre,
						pierceCount = 0,
						magnetRange = 0,
						killBonus = 0,
						splashRadius = cfg.splashRadius or 0,
						harvestValue = cfg.sunProduction or 12,
						harvestInterval = cfg.sunInterval or 12,
						harvestTimer = math.random() * 8,
						harvestReady = false,
						harvestGraceTimer = 0,
						fireTimer = math.random() * 0.8,
						wateredUntil = 0,
						waterCooldownUntil = 0,
						waterBoostAppliedThisCycle = false,
						isWateredVisual = false,
						fertilizerCharges = 0,
						stunTimer = 0,
						statusUiTimer = 0,
						lastProgressAttr = 0,
						statusGui = statusGui,
						statusBarFill = statusBarFill,
						statusLabel = statusLabel,
						statusHpBarBg = statusHpBarBg,
						statusHpBarFill = statusHpBarFill,
						stats = {
							primaryId = pId,
							organs = {
								Base = pId,
								Stem = pId,
								Core = pId,
								Head = pId,
								Limbs = pId,
								Hat = pId,
							},
						},
						cfg = cfg,
						model = plantModel,
						harvestPrompt = nil,
					}
					fakeState.plants[r][c] = plantObj
					fakeState.rowPlantCount[r] = (fakeState.rowPlantCount[r] or 0) + 1
					totalSyntheticPlants += 1
				end
			end

			-- 4 zombies résistants par parcelle pour entretenir un combat soutenu pendant toute la mesure
			for zIdx = 1, 4 do
				local zRow = 2 + ((zIdx - 1) % 3)
				local zX = S.plotSpawnX - (zIdx * 5)
				local z = CombatSimulation.spawnZombieForPlot(fakeState, "ZombieCone", zRow, zX, 4500, true)
				if z then
					totalSyntheticZombies += 1
				end
			end
		end
	end

	-- Temps de chauffe puis collecte des échantillons Heartbeat réels
	task.wait(0.6)
	local samples: { number } = {}
	S.heartbeatSampleSink = samples
	task.wait(simDuration)
	S.heartbeatSampleSink = nil

	local activePlotCount = 0
	for _ in pairs(S.plotStates) do
		activePlotCount += 1
	end

	-- Nettoyage intégral des parcelles simulées
	for _, entry in ipairs(syntheticEntries) do
		hooks.RemovePlotState(entry.plotId)
		if entry.model and entry.model.Parent then
			entry.model:Destroy()
		end
	end

	table.sort(samples)
	local n = #samples
	local sum = 0
	for _, ms in ipairs(samples) do
		sum += ms
	end
	local avgMs = if n > 0 then sum / n else 0
	local p95Ms = if n > 0 then samples[math.max(1, math.floor(n * 0.95))] else 0
	local maxMs = if n > 0 then samples[n] else 0

	return {
		ok = avgMs < 8.0 and n > 20,
		activePlots = activePlotCount,
		syntheticPlotsAdded = #syntheticEntries,
		syntheticPlants = totalSyntheticPlants,
		syntheticZombies = totalSyntheticZombies,
		framesSampled = n,
		heartbeatAvgMs = math.floor(avgMs * 1000) / 1000,
		heartbeatP95Ms = math.floor(p95Ms * 1000) / 1000,
		heartbeatMaxMs = math.floor(maxMs * 1000) / 1000,
		lastTickMs = math.floor(S.lastHeartbeatTickMs * 1000) / 1000,
	}
end

return CombatStressBenchmark
