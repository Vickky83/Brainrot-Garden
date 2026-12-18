--!strict
--[[
	================================================================================
	CombatVFXBatcher.luau — Triple Protection Réseau 20 Joueurs (Anims & VFX)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Applique la triple protection réseau obligatoire sur `PlantAnimAction` et
	    `CombatVFXBatch` :
	      1. `UnreliableRemoteEvent` (zéro blocage du trafic gameplay fiable).
	      2. Filtrage de proximité serveur `<= 95` studs autour de la parcelle.
	      3. Micro-batching `0.06 s` + plafond `24` événements par parcelle.
	  - Expose également `QueueWorldCombatEvent` pour les effets hors parcelle.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))

type PlotRuntimeState = CombatTypes.PlotRuntimeState
type PlantRuntime = CombatTypes.PlantRuntime
type CombatVFXEventItem = CombatTypes.CombatVFXEventItem
type CombatVFXExtra = CombatTypes.CombatVFXExtra
type WorldCombatVFXEntry = CombatTypes.WorldCombatVFXEntry

local S = CombatTypes.State
local CombatVFXBatcher = {}

function CombatVFXBatcher.queuePlantAnimAction(
	state: PlotRuntimeState,
	plant: PlantRuntime,
	actionKind: string,
	burstCount: number?
)
	if not plant.model or not plant.model.Parent then
		return
	end
	local q = S.plantAnimQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		S.plantAnimQueue[state.plotId] = q
	end
	table.insert(q.events, {
		m = plant.model,
		a = actionKind,
		c = math.max(1, math.floor(burstCount or 1)),
	})
end

-- Envoie une action d'animation squelettique zombie via la même file UnreliableRemoteEvent (<= 95 st, batch 0.06 s)
function CombatVFXBatcher.queueZombieAnimAction(state: PlotRuntimeState, zombieModel: Model?, actionKind: string)
	if not zombieModel or not zombieModel.Parent then
		return
	end
	local q = S.plantAnimQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		S.plantAnimQueue[state.plotId] = q
	end
	table.insert(q.events, {
		m = zombieModel,
		a = actionKind,
		c = 1,
	})
end

function CombatVFXBatcher.flushPlantAnimBatches(nowClock: number)
	if (nowClock - S.lastAnimFlushClock) < CombatTypes.ANIM_BATCH_WINDOW then
		return
	end
	S.lastAnimFlushClock = nowClock
	if not S.plantAnimRemote then
		local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
		local found = if remotesFolder then remotesFolder:FindFirstChild("PlantAnimAction") else nil
		if found and found:IsA("BaseRemoteEvent") then
			S.plantAnimRemote = found
		end
	end
	if not S.plantAnimRemote or not next(S.plantAnimQueue) then
		table.clear(S.plantAnimQueue)
		return
	end

	local allPlayers = Players:GetPlayers()
	for _, entry in pairs(S.plantAnimQueue) do
		if #entry.events > 0 then
			for _, p in ipairs(allPlayers) do
				local char = p.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				if hrp and hrp:IsA("BasePart") then
					local dist = (hrp.Position - entry.originPos).Magnitude
					if dist <= CombatTypes.ANIM_PROXIMITY_STUDS then
						S.plantAnimRemote:FireClient(p, entry.events)
					end
				end
			end
		end
	end
	table.clear(S.plantAnimQueue)
end

-- Triple protection réseau (Étape 31/32) : impacts combat via UnreliableRemoteEvent + proximité <= 95 st + micro-batch 0.06 s
function CombatVFXBatcher.queueCombatVFX(
	state: PlotRuntimeState,
	kind: string,
	worldPos: Vector3,
	color: Color3?,
	broken: boolean?,
	extra: CombatVFXExtra?
)
	local q = S.combatVFXQueue[state.plotId]
	if not q then
		q = {
			originPos = state.plot.originCFrame.Position,
			events = {},
		}
		S.combatVFXQueue[state.plotId] = q
	end
	local eventItem: CombatVFXEventItem = {
		k = kind,
		p = worldPos,
		c = color,
		b = broken,
		e = if extra then extra.e else nil,
		sp = if extra then extra.sp else nil,
		r = if extra then extra.r else nil,
		z = if extra and extra.zNum ~= nil then extra.zNum elseif extra then extra.z else nil,
		d = if extra and type(extra.d) == "number" then math.round(extra.d) else nil,
		t = if extra then extra.t else nil,
		ab = if extra then extra.ab else nil,
		x = if extra then extra.x else nil,
		y = if extra then extra.y else nil,
		tx = if extra then extra.tx else nil,
		ty = if extra then extra.ty else nil,
		tz = if extra then extra.tz else nil,
		zModel = if extra then extra.zModel else nil,
		species = if extra then extra.species else nil,
		elem = if extra then extra.elem else nil,
		pModel = if extra then extra.pModel else nil,
		syn = if extra then extra.syn else nil,
	}
	if #q.events >= CombatTypes.MAX_VFX_BATCH_PER_PLOT then
		if
			kind == "D"
			or kind == "X"
			or kind == "Crit"
			or kind == "ZAB"
			or kind == "JB"
			or kind == "SYN"
			or (kind == "S" and broken == true)
		then
			for idx = 1, #q.events do
				if q.events[idx].k == "H" then
					q.events[idx] = eventItem
					return
				end
			end
		end
		return
	end
	table.insert(q.events, eventItem)
end

function CombatVFXBatcher.flushCombatVFXBatches(nowClock: number)
	if (nowClock - S.lastCombatVFXFlushClock) < CombatTypes.ANIM_BATCH_WINDOW then
		return
	end
	S.lastCombatVFXFlushClock = nowClock
	if not S.combatVFXRemote then
		local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
		local found = if remotesFolder then remotesFolder:FindFirstChild("CombatVFXBatch") else nil
		if found and found:IsA("BaseRemoteEvent") then
			S.combatVFXRemote = found
		end
	end
	if not S.combatVFXRemote or (not next(S.combatVFXQueue) and #S.worldCombatVFXQueue == 0) then
		table.clear(S.combatVFXQueue)
		table.clear(S.worldCombatVFXQueue)
		return
	end

	local allPlayers = Players:GetPlayers()
	for _, entry in pairs(S.combatVFXQueue) do
		if #entry.events > 0 then
			for _, p in ipairs(allPlayers) do
				local char = p.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				if hrp and hrp:IsA("BasePart") then
					if (hrp.Position - entry.originPos).Magnitude <= CombatTypes.ANIM_PROXIMITY_STUDS then
						S.combatVFXRemote:FireClient(p, entry.events)
					end
				end
			end
		end
	end
	table.clear(S.combatVFXQueue)

	if #S.worldCombatVFXQueue > 0 then
		local perPlayerWorldBatch: { [Player]: { CombatVFXEventItem } } = {}
		for _, entry in ipairs(S.worldCombatVFXQueue) do
			for _, p in ipairs(allPlayers) do
				if p ~= entry.excludePlayer then
					local char = p.Character
					local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
					if hrp and hrp:IsA("BasePart") then
						if (hrp.Position - entry.originPos).Magnitude <= entry.radiusLimit then
							local list = perPlayerWorldBatch[p]
							if not list then
								list = {}
								perPlayerWorldBatch[p] = list
							end
							if #list < CombatTypes.MAX_VFX_BATCH_PER_PLOT then
								table.insert(list, entry.event)
							end
						end
					end
				end
			end
		end
		for p, events in pairs(perPlayerWorldBatch) do
			if #events > 0 then
				S.combatVFXRemote:FireClient(p, events)
			end
		end
		table.clear(S.worldCombatVFXQueue)
	end
end

-- Enfile un événement CombatVFXBatch mondial (ex. cri d'herbe en WeedZone) avec rayon personnalisé et exclusion
function CombatVFXBatcher.QueueWorldCombatEvent(
	worldPos: Vector3,
	kind: string,
	sp: string?,
	z: string?,
	radiusLimit: number?,
	excludePlayer: Player?
)
	table.insert(S.worldCombatVFXQueue, {
		originPos = worldPos,
		radiusLimit = math.max(1, tonumber(radiusLimit) or CombatTypes.ANIM_PROXIMITY_STUDS),
		excludePlayer = excludePlayer,
		event = {
			k = kind,
			p = worldPos,
			sp = sp,
			z = z,
		},
	})
end

return CombatVFXBatcher
