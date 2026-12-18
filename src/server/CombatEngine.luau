--!strict
--[[
	================================================================================
	CombatEngine.luau — Façade Publique du Moteur de Combat 20 Parcelles
	================================================================================
	Rôle dans Brainrot Garden :
	  - Préserve 100 % de l'API publique et des types exportés de `CombatEngine`
	    tout en déléguant les responsabilités à 7 sous-modules dédiés :
	      1. `CombatTypes`           : types, constantes, état partagé & grille.
	      2. `CombatVFXBatcher`      : triple protection réseau 20 joueurs.
	      3. `PlantVisualsAndTools`  : pousse, HUD plante, outils & Coup de Jus 4 s.
	      4. `PlantGridAndInspect`   : grille, récolte, inspection & déplacement.
	      5. `CombatSimulation`      : simulation Heartbeat, tirs, zombies & vagues.
	      6. `CombatRemoteHandlers`  : handlers RemoteEvents sécurisés.
	      7. `CombatStressBenchmark` : stress-test 20 parcelles.
	================================================================================
]]

local RunService = game:GetService("RunService")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local CombatVFXBatcher = require(script.Parent:WaitForChild("CombatVFXBatcher"))
local PlantVisualsAndTools = require(script.Parent:WaitForChild("PlantVisualsAndTools"))
local PlantGridAndInspect = require(script.Parent:WaitForChild("PlantGridAndInspect"))
local CombatSimulation = require(script.Parent:WaitForChild("CombatSimulation"))
local CombatRemoteHandlers = require(script.Parent:WaitForChild("CombatRemoteHandlers"))
local CombatStressBenchmark = require(script.Parent:WaitForChild("CombatStressBenchmark"))

export type PlantRuntime = CombatTypes.PlantRuntime
export type ZombieRuntime = CombatTypes.ZombieRuntime
export type ProjectileRuntime = CombatTypes.ProjectileRuntime
export type OrbRuntime = CombatTypes.OrbRuntime
export type SpawnQueueItem = CombatTypes.SpawnQueueItem
export type PlotRuntimeState = CombatTypes.PlotRuntimeState
export type CombatContext = CombatTypes.CombatContext

local S = CombatTypes.State
local CombatEngine = {}

-- Ré-exports publics vers les sous-modules spécialisés
function CombatEngine.QueueWorldCombatEvent(
	kind: string,
	worldPos: Vector3,
	color: Color3?,
	extra: CombatTypes.CombatVFXExtra?,
	radiusLimit: number?,
	excludePlayer: Player?
)
	CombatVFXBatcher.QueueWorldCombatEvent(kind, worldPos, color, extra, radiusLimit, excludePlayer)
end

function CombatEngine.BuildNextWavePreview(state: PlotRuntimeState): { [string]: any }
	return CombatSimulation.BuildNextWavePreview(state)
end

function CombatEngine.ApplyFreeWateringToPlot(state: PlotRuntimeState, duration: number?): number
	return PlantVisualsAndTools.ApplyFreeWateringToPlot(state, duration)
end

function CombatEngine.ApplyDewBetweenWaves(state: PlotRuntimeState?, profile: { [string]: any }?): number
	return PlantVisualsAndTools.ApplyDewBetweenWaves(state, profile)
end

function CombatEngine.SpawnZombieForPlot(
	state: PlotRuntimeState,
	zombieTypeId: string,
	row: number,
	waveNumber: number,
	mutations: { string }?,
	isBossWave: boolean?,
	bossId: string?,
	isMiniBoss: boolean?
): ZombieRuntime?
	return CombatSimulation.SpawnZombieForPlot(
		state,
		zombieTypeId,
		row,
		waveNumber,
		mutations,
		isBossWave,
		bossId,
		isMiniBoss
	)
end

function CombatEngine.GetSeedCooldownsPayload(state: PlotRuntimeState): { [string]: number }
	return PlantGridAndInspect.GetSeedCooldownsPayload(state)
end

function CombatEngine.BuildPlotArmySnapshot(state: PlotRuntimeState?): { any }
	return PlantGridAndInspect.BuildPlotArmySnapshot(state)
end

function CombatEngine.TriggerJuiceBoost(
	player: Player,
	state: PlotRuntimeState,
	row: number,
	col: number
): (boolean, string?)
	return PlantVisualsAndTools.TriggerJuiceBoost(player, state, row, col)
end

function CombatEngine.MovePlantOnPlot(
	player: Player,
	state: PlotRuntimeState,
	fromRow: number,
	fromCol: number,
	toRow: number,
	toCol: number
): (boolean, string?)
	return PlantGridAndInspect.MovePlantOnPlot(player, state, fromRow, fromCol, toRow, toCol)
end

function CombatEngine.CreatePlotRuntimeState(player: Player, plot: { [string]: any }): PlotRuntimeState
	local rows = CombatTypes.getGridRows()
	local plantsGrid: { { PlantRuntime? } } = {}
	local rowPlantCount: { number } = {}
	local rowZombieCount: { number } = {}
	for r = 1, rows do
		plantsGrid[r] = {}
		rowPlantCount[r] = 0
		rowZombieCount[r] = 0
	end

	local maxHouseHp = tonumber(S.ctx.GameConfig and S.ctx.GameConfig.MAX_HOUSE_HP) or 5

	local state: PlotRuntimeState = {
		plotId = plot.id,
		plot = plot,
		owner = player,
		plants = plantsGrid,
		rowPlantCount = rowPlantCount,
		rowZombieCount = rowZombieCount,
		zombies = {},
		projectiles = {},
		orbs = {},
		houseHp = maxHouseHp,
		maxHouseHp = maxHouseHp,
		wave = 0,
		waveActive = false,
		gameOver = false,
		clearBonus = 0,
		hpMultiplier = 1,
		spawnQueue = {},
		spawnTimer = 0,
		activeMutations = {},
		mutationSummary = "",
		defenseHistory = {},
		ambientOrbTimer = 0,
		autoWaveCountdown = 0,
		bossBarSyncTimer = 0,
		lostPlantValueThisWave = 0,
		lastDefeatInfo = nil,
		activeWeatherId = nil,
		pendingWeatherId = nil,
		lastWaveActiveAttr = false,
		freeMovesUsedThisInterwave = 0,
		seedCooldownUntil = {},
		juiceGauge = 0,
		juiceDmgAccum = 0,
		lastJuiceGaugeSyncClock = 0,
		lastSyncedJuiceGauge = 0,
		ronceRageUntil = 0,
	}

	if typeof(plot.model) == "Instance" then
		plot.model:SetAttribute("WaveActive", false)
	end

	S.plotStates[plot.id] = state
	return state
end

--[[
	Retourne l'état d'exécution actif pour un identifiant de parcelle donné.
]]
function CombatEngine.GetPlotState(plotId: number): PlotRuntimeState?
	return S.plotStates[plotId]
end

--[[
	Nettoie toutes les entités dynamiques (plantes, zombies, projectiles, orbes)
	et réinitialise les compteurs de vague d'une parcelle.
]]
function CombatEngine.ClearPlotRuntime(state: PlotRuntimeState)
	if S.ctx.WeatherEventService then
		S.ctx.WeatherEventService.ClearPlotWeather(state)
	end
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	for r = 1, rows do
		for c = 1, cols do
			PlantGridAndInspect.removePlantFromPlot(state, r, c)
		end
		if state.rowPlantCount then
			state.rowPlantCount[r] = 0
		end
		if state.rowZombieCount then
			state.rowZombieCount[r] = 0
		end
	end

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

	for _, orb in ipairs(state.orbs) do
		if orb.part and orb.part.Parent then
			orb.part:Destroy()
		end
	end
	table.clear(state.orbs)

	table.clear(state.spawnQueue)
	state.waveActive = false
	state.freeMovesUsedThisInterwave = 0
	table.clear(state.seedCooldownUntil)
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = 0
	PlantVisualsAndTools.resetAllPlantsJuiceBoost(state)
	state.ronceRageUntil = 0
	CombatTypes.setPlotWaveActiveAttr(state, false)
	state.spawnTimer = 0
	state.activeMutations = {}
	state.mutationSummary = ""
end

--[[
	Réinitialise intégralement l'état combat d'une parcelle lors d'un Prestige (Rebirth) :
	détruit plantes, zombies, projectiles et orbes, remet la vague à 0 et restaure la maison.
]]
function CombatEngine.ResetPlotForRebirth(plotId: number)
	local state = S.plotStates[plotId]
	if not state then
		return
	end
	CombatEngine.ClearPlotRuntime(state)
	table.clear(state.defenseHistory)
	state.wave = 0
	state.waveActive = false
	state.freeMovesUsedThisInterwave = 0
	table.clear(state.seedCooldownUntil)
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = 0
	PlantVisualsAndTools.resetAllPlantsJuiceBoost(state)
	state.ronceRageUntil = 0
	CombatTypes.setPlotWaveActiveAttr(state, false)
	state.gameOver = false
	state.clearBonus = 0
	state.hpMultiplier = 1
	state.autoWaveCountdown = 0
	state.bossBarSyncTimer = 0
	state.lostPlantValueThisWave = 0
	state.lastDefeatInfo = nil
	state.houseHp = state.maxHouseHp
	state.activeMutations = {}
	state.mutationSummary = ""
	if state.owner and state.owner.Parent then
		S.ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
		S.ctx.ProfileStore.SyncLeaderstats(state.owner, 0)
	end
end

--[[
	Construit l'aperçu de la prochaine vague (composition, menace mutation et contre)
	en tenant compte de la défense actuelle et de l'historique glissant.
]]

function CombatEngine.RemovePlotState(plotId: number)
	local state = S.plotStates[plotId]
	if state then
		CombatEngine.ClearPlotRuntime(state)
		S.plotStates[plotId] = nil
	end
end

--[[
	Retourne la table des états d'exécution de toutes les parcelles actives.
]]
function CombatEngine.GetAllPlotStates(): { [number]: PlotRuntimeState }
	return S.plotStates
end

--[[
	Retourne la table des cooldowns de plantation encore actifs (`{ [seedKey]: expiryServerTime }`)
	en purgeant les entrées expirées pour éviter toute croissance mémoire non bornée.
]]

function CombatEngine.StartHeartbeatLoop(): RBXScriptConnection
	return RunService.Heartbeat:Connect(function(dt: number)
		local t0 = os.clock()
		local clampedDt = math.min(dt, 0.1)
		for _, state in pairs(S.plotStates) do
			if state.isBenchmarkPlot == true or (state.owner and state.owner.Parent) then
				local ok, err = pcall(CombatSimulation.tickPlot, state, clampedDt)
				if not ok then
					warn(
						string.format(
							"[CombatEngine] Erreur Heartbeat sur la parcelle %s : %s",
							tostring(state.plotId),
							tostring(err)
						)
					)
				end
			end
		end
		local nowClock = os.clock()
		CombatVFXBatcher.flushPlantAnimBatches(nowClock)
		CombatVFXBatcher.flushCombatVFXBatches(nowClock)
		S.lastHeartbeatTickMs = (os.clock() - t0) * 1000
		if S.heartbeatSampleSink then
			table.insert(S.heartbeatSampleSink, S.lastHeartbeatTickMs)
		end
	end)
end

--[[
	Stress-test Studio-only (Étape 31) : peuple les 20 parcelles simultanément
	(6 plantes + 4 zombies actifs par parcelle = 120 plantes, 80 zombies)
	afin de mesurer le coût réel du Heartbeat serveur (cible < 8 ms) et le
	Distance Culling client (> 90 st), puis nettoie intégralement les parcelles simulées.
]]

function CombatEngine.Run20PlotStressBenchmark(durationSec: number?): { [string]: any }
	return CombatStressBenchmark.Run20PlotStressBenchmark(durationSec, {
		CreatePlotRuntimeState = CombatEngine.CreatePlotRuntimeState,
		RemovePlotState = CombatEngine.RemovePlotState,
	})
end

--[[
	Initialise le moteur de combat avec ses dépendances et connecte tous les
	RemoteEvents liés à la parcelle, aux outils, à l'inspection et aux vagues.
]]
function CombatEngine.Init(context: CombatContext)
	S.ctx = context
	S.plotSpawnX = tonumber(S.ctx.GameConfig.GRID and S.ctx.GameConfig.GRID.ZOMBIE_SPAWN_X) or 44
	S.plotBreachX = tonumber(S.ctx.GameConfig.GRID and S.ctx.GameConfig.GRID.HOUSE_DEFENSE_X) or -38
	S.abilityHelpers.VisualFXRemote = S.ctx.Remotes.VisualFX
	S.abilityHelpers.BossService = S.ctx.BossService
	S.abilityHelpers.PlotBreachX = S.plotBreachX
	S.abilityHelpers.PlotSpawnX = S.plotSpawnX
	S.abilityHelpers.IsRowUnlocked = function(st: any, rowNum: number): boolean
		local prof = if st and st.owner then S.ctx.ProfileStore.GetProfile(st.owner) else nil
		local tier = if prof then (tonumber(prof.unlockedParcelTier) or 1) else 1
		return S.ctx.GameConfig.GRID.IsRowUnlocked(rowNum, tier) == true
	end

	CombatRemoteHandlers.BindAll({
		ClearPlotRuntime = CombatEngine.ClearPlotRuntime,
	})
end

return CombatEngine
