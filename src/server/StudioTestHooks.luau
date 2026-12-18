--!strict
--[[
	================================================================================
	StudioTestHooks.luau — Bindables de Test & Benchmark Réservés à Roblox Studio
	================================================================================
	Rôle dans Brainrot Garden :
	  - Strictement inactif en production (`if not RunService:IsStudio() then return end`).
	  - Expose les `BindableEvent` / `BindableFunction` utilisés par nos playtests
	    et benchmarks automatisés (`_TestShopRestock`, `_TestJumpWave`,
	    `_TestArchetype`, `_TestPlotWeather`, `_TestGlobalWeather`, `_TestSpawnSteal`,
	    `_TestClearSteal`, `_TestStealDebug`, `_TestStep26Debug`, `_Step31ServerBench`).
	================================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local StudioTestHooks = {}

function StudioTestHooks.Init(ctx: any)
	if not RunService:IsStudio() then
		return
	end

	-- Hook de test Studio uniquement pour forcer une rotation boutique
	local existingTestRestock = ServerScriptService:FindFirstChild("_TestForceShopRestock")
	if existingTestRestock then
		existingTestRestock:Destroy()
	end
	if RunService:IsStudio() then
		local testRestockBindable = Instance.new("BindableEvent")
		testRestockBindable.Name = "_TestForceShopRestock"
		testRestockBindable.Parent = ServerScriptService
		testRestockBindable.Event:Connect(ctx.ShopService.RotateStock)
	end

	-- Hook de test Studio pour sauter directement à une vague précise (ex: Vague 5 Boss)
	local existingTestWave = ServerScriptService:FindFirstChild("_TestSetWave")
	if existingTestWave then
		existingTestWave:Destroy()
	end
	if RunService:IsStudio() then
		local testWaveBindable = Instance.new("BindableEvent")
		testWaveBindable.Name = "_TestSetWave"
		testWaveBindable.Parent = ServerScriptService
		testWaveBindable.Event:Connect(function(player: Player?, nextWave: number?, bonusCash: number?)
			local targetPlayer = player or Players:GetPlayers()[1]
			if not targetPlayer then
				return
			end
			local profile = ctx.ProfileStore.GetProfile(targetPlayer)
			local plot = ctx.PlayerPlots[targetPlayer]
			local state = if plot then ctx.CombatEngine.GetPlotState(plot.id) else nil
			if not profile or not plot or not state then
				return
			end

			local targetNextWave = math.clamp(math.floor(tonumber(nextWave) or 5), 1, 999)
			for _, zombie in ipairs(state.zombies) do
				if zombie.model and zombie.model.Parent then
					zombie.model:Destroy()
				end
			end
			table.clear(state.zombies)
			for _, proj in ipairs(state.projectiles) do
				if proj.part and proj.part.Parent then
					proj.part:Destroy()
				end
			end
			table.clear(state.projectiles)
			table.clear(state.spawnQueue)

			state.waveActive = false
			state.gameOver = false
			state.spawnTimer = 0
			state.activeMutations = {}
			state.mutationSummary = ""
			state.wave = targetNextWave - 1
			profile.bestWave = math.max(profile.bestWave, state.wave)
			ctx.LeaderboardService.OnPlayerScoreChanged(targetPlayer, profile.bestWave, profile.cash, false)

			local cashAdd = tonumber(bonusCash)
			if cashAdd and cashAdd > 0 then
				profile.cash += math.floor(cashAdd)
			end

			ctx.PushGameState(targetPlayer, "full")
		end)

		-- Hook de test Studio pour faire apparaître n'importe quel archétype de zombie (Étape 17)
		local existingTestArchetype = ServerScriptService:FindFirstChild("_TestSpawnArchetype")
		if existingTestArchetype then
			existingTestArchetype:Destroy()
		end
		local testArchBindable = Instance.new("BindableEvent")
		testArchBindable.Name = "_TestSpawnArchetype"
		testArchBindable.Parent = ServerScriptService
		testArchBindable.Event:Connect(
			function(player: Player?, typeId: string?, row: number?, forceCapsuleOnKill: boolean?)
				local targetPlayer = player or Players:GetPlayers()[1]
				if not targetPlayer then
					return
				end
				local plot = ctx.PlayerPlots[targetPlayer]
				local state = if plot then ctx.CombatEngine.GetPlotState(plot.id) else nil
				if not plot or not state then
					return
				end
				local zType = if type(typeId) == "string" and ctx.GameConfig.ZOMBIES[typeId] ~= nil
					then typeId
					else "ZombieBouclier"
				state.waveActive = true
				state.gameOver = false
				local zObj = ctx.CombatEngine.SpawnZombieForPlot(state, zType, row, nil, nil, false)
				if zObj and forceCapsuleOnKill == true then
					zObj.forceCapsuleOnKill = true
				end
			end
		)

		-- Hooks de test Studio Double Météo (Étape 19)
		local existingPlotW = ServerScriptService:FindFirstChild("_TestTriggerPlotWeather")
		if existingPlotW then
			existingPlotW:Destroy()
		end
		local testPlotWBindable = Instance.new("BindableEvent")
		testPlotWBindable.Name = "_TestTriggerPlotWeather"
		testPlotWBindable.Parent = ServerScriptService
		testPlotWBindable.Event:Connect(function(player: Player?, weatherId: string?, plotIdOverride: number?)
			local targetPlayer = player or Players:GetPlayers()[1]
			local plotObj = if targetPlayer then ctx.PlayerPlots[targetPlayer] else nil
			local overrideModel: Instance? = nil
			if type(plotIdOverride) == "number" then
				local gw = Workspace:FindFirstChild("GameWorld")
				local pf = if gw then gw:FindFirstChild("Plots") else Workspace:FindFirstChild("Plots")
				if pf then
					overrideModel = pf:FindFirstChild("Plot_" .. tostring(plotIdOverride))
				end
			end

			if type(weatherId) == "string" and weatherId ~= "" then
				if overrideModel then
					ctx.WeatherEventService.ActivatePlotWeather(nil, weatherId, overrideModel)
				elseif plotObj then
					local state = ctx.CombatEngine.GetPlotState(plotObj.id)
					ctx.WeatherEventService.ActivatePlotWeather(state, weatherId)
					if targetPlayer then
						ctx.PushGameState(targetPlayer, "fast")
					end
				end
			else
				if overrideModel then
					ctx.WeatherEventService.ClearPlotWeather(nil, overrideModel)
				elseif plotObj then
					local state = ctx.CombatEngine.GetPlotState(plotObj.id)
					ctx.WeatherEventService.ClearPlotWeather(state)
					if targetPlayer then
						ctx.PushGameState(targetPlayer, "fast")
					end
				end
			end
		end)

		local existingGlobalW = ServerScriptService:FindFirstChild("_TestTriggerGlobalWeather")
		if existingGlobalW then
			existingGlobalW:Destroy()
		end
		local testGlobalWBindable = Instance.new("BindableEvent")
		testGlobalWBindable.Name = "_TestTriggerGlobalWeather"
		testGlobalWBindable.Parent = ServerScriptService
		testGlobalWBindable.Event:Connect(function(weatherId: string?, durationSeconds: number?)
			ctx.WeatherEventService.SetGlobalWeather(weatherId, durationSeconds)
		end)

		-- Hooks de test Studio Arène Steal a Seed (Étape 20 bis)
		local existingSpawnSteal = ServerScriptService:FindFirstChild("_TestSpawnStealCapsule")
		if existingSpawnSteal then
			existingSpawnSteal:Destroy()
		end
		local testSpawnStealBindable = Instance.new("BindableEvent")
		testSpawnStealBindable.Name = "_TestSpawnStealCapsule"
		testSpawnStealBindable.Parent = ServerScriptService
		testSpawnStealBindable.Event:Connect(function(categoryOverride: string?)
			ctx.StealSeedService.SpawnCapsule(categoryOverride)
		end)

		local existingClearSteal = ServerScriptService:FindFirstChild("_TestClearStealCapsule")
		if existingClearSteal then
			existingClearSteal:Destroy()
		end
		local testClearStealBindable = Instance.new("BindableEvent")
		testClearStealBindable.Name = "_TestClearStealCapsule"
		testClearStealBindable.Parent = ServerScriptService
		testClearStealBindable.Event:Connect(function()
			ctx.StealSeedService.ClearActiveEvent()
		end)

		local existingStealDebug = ServerScriptService:FindFirstChild("_TestStealDebug")
		if existingStealDebug then
			existingStealDebug:Destroy()
		end
		local testStealDebug = Instance.new("BindableFunction")
		testStealDebug.Name = "_TestStealDebug"
		testStealDebug.Parent = ServerScriptService
		testStealDebug.OnInvoke = function(cmd: string, arg1: any, arg2: any): any
			if cmd == "state" then
				return ctx.StealSeedService.GetDebugState()
			elseif cmd == "pickup" then
				local targetP = arg1 or Players:GetPlayers()[1]
				return ctx.StealSeedService.ForcePickupForTest(targetP)
			elseif cmd == "shove" then
				local targetP = arg1 or Players:GetPlayers()[1]
				return ctx.StealSeedService.SimulateShoveForTest(targetP, arg2 == true)
			elseif cmd == "deliver" then
				return ctx.StealSeedService.ForceDeliveryCheckForTest()
			elseif cmd == "profile" then
				local targetP = arg1 or Players:GetPlayers()[1]
				local prof = if targetP then ctx.ProfileStore.GetProfile(targetP) else nil
				if not prof then
					return nil
				end
				return {
					cash = prof.cash,
					customSeedsCount = #prof.customSeeds,
					pendingLootCount = #prof.pendingSeedLoot,
				}
			end
			return nil
		end

		-- Hooks de test Studio Rétention, Rebirth & Pièces d'Organes (Étape 26)
		local existingStep26Debug = ServerScriptService:FindFirstChild("_TestStep26Debug")
		if existingStep26Debug then
			existingStep26Debug:Destroy()
		end
		local testStep26Debug = Instance.new("BindableFunction")
		testStep26Debug.Name = "_TestStep26Debug"
		testStep26Debug.Parent = ServerScriptService
		testStep26Debug.OnInvoke = function(cmd: string, arg1: any, arg2: any): any
			local targetP = (if typeof(arg1) == "Instance" and arg1:IsA("Player") then arg1 else nil)
				or Players:GetPlayers()[1]
			if not targetP then
				return nil
			end
			local prof = ctx.ProfileStore.GetProfile(targetP)
			local plot = ctx.PlayerPlots[targetP]
			if not prof then
				return nil
			end

			if cmd == "simOffline" then
				local mins = math.max(2, math.floor(tonumber(arg2) or (if type(arg1) == "number" then arg1 else 120)))
				prof.lastOnlineTimestamp = os.time() - (mins * 60)
				local computed = ctx.ProfileStore.ComputeOfflineHarvestOnJoin(prof, os.time())
				ctx.PushGameState(targetP, "full")
				return {
					computed = computed,
					cash = prof.pendingOfflineCash or 0,
					organParts = prof.pendingOfflineOrganParts or 0,
					awaySeconds = prof.pendingOfflineSeconds or 0,
					armySummary = ctx.ProfileStore.BuildOfflineArmySummary(prof),
				}
			elseif cmd == "prepRebirth" then
				local req = ctx.GameConfig.GetRebirthRequirements(prof.rebirthCount or 0)
				local reqTier = math.max(1, math.floor(tonumber(req and req.reqParcelTier) or 5))
				local reqWave = math.max(1, math.floor(tonumber(req and req.reqBestWave) or 5))
				prof.unlockedParcelTier = math.max(prof.unlockedParcelTier or 1, reqTier)
				prof.bestWave = math.max(prof.bestWave or 0, reqWave)
				if plot then
					ctx.PlotManager.ApplyParcelTierVisuals(plot, prof.unlockedParcelTier)
				end
				ctx.UpdatePlayerPlotSign(targetP)
				ctx.PushGameState(targetP, "full")
				return {
					unlockedParcelTier = prof.unlockedParcelTier,
					bestWave = prof.bestWave,
				}
			elseif cmd == "grantOrgans" then
				local count = math.max(1, math.floor(tonumber(arg2) or (if type(arg1) == "number" then arg1 else 10)))
				prof.organParts = math.max(0, math.floor(tonumber(prof.organParts) or 0)) + count
				ctx.PushGameState(targetP, "full")
				return prof.organParts
			elseif cmd == "claimLogin" then
				local ok, msg = ctx.RetentionService.HandleClaimDailyLogin(targetP)
				return { ok = ok, message = msg }
			elseif cmd == "claimOffline" then
				local ok, status = ctx.RetentionService.HandleClaimOfflineHarvest(targetP)
				return { ok = ok, status = status }
			elseif cmd == "triggerRebirth" then
				local ok, status = ctx.RetentionService.HandleTriggerRebirth(targetP)
				return { ok = ok, status = status }
			elseif cmd == "profile" then
				return {
					cash = prof.cash,
					organParts = prof.organParts or 0,
					rebirthCount = prof.rebirthCount or 0,
					maxCustomSeeds = ctx.ProfileStore.GetMaxCustomSeeds(prof),
					unlockedParcelTier = prof.unlockedParcelTier,
					bestWave = prof.bestWave,
					pendingOfflineCash = prof.pendingOfflineCash or 0,
					pendingOfflineOrganParts = prof.pendingOfflineOrganParts or 0,
					pendingOfflineSeconds = prof.pendingOfflineSeconds or 0,
					loginStreak = prof.loginStreak,
					customSeedsCount = #prof.customSeeds,
				}
			end
			return nil
		end
	end

	-- Hook Studio-only (Étape 31) pour exécuter le stress-test 20 parcelles et lire la télémétrie en Playtest
	if RunService:IsStudio() then
		local existingBench = ServerScriptService:FindFirstChild("_Step31ServerBench")
		if existingBench then
			existingBench:Destroy()
		end
		local benchFn = Instance.new("BindableFunction")
		benchFn.Name = "_Step31ServerBench"
		benchFn.Parent = ServerScriptService
		benchFn.OnInvoke = function(cmd: string, arg1: any): any
			if cmd == "stress20" then
				return ctx.CombatEngine.Run20PlotStressBenchmark(tonumber(arg1) or 4.0)
			elseif cmd == "telemetry" then
				return ctx.PlaytestTelemetryService.GetAllReports()
			end
			return nil
		end
	end
end

return StudioTestHooks
