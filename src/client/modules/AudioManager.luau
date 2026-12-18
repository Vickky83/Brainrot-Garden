--!strict
--[[
	================================================================================
	AudioManager.luau — Moteur Client Audio API 3D Moderne (Étape 34)
	================================================================================
	NOTE : Module client commenté en français pour faciliter la maintenance.

	Rôle du module :
	  - Pilote exclusivement la pile Audio API moderne Roblox 2026 :
	      `AudioPlayer` (propriété `.Asset`), `Wire`, `AudioEmitter`,
	      `AudioListener` (fallback uniquement si `DefaultListenerLocation == None`),
	      et `AudioDeviceOutput`.
	  - Zéro instance legacy `Sound`, `SoundGroup` ou `SoundEffect`.
	  - Isolation acoustique stricte entre parcelles (`> 60` studs) :
	      * Courbe `Plot60` tombant à `0.0` dès `58` studs.
	      * Culling client dur avant allocation de voix (`> 62` studs pour `Plot60`,
	        `> 72` studs pour `AmbientZone`, `> 78` studs pour `Boss80`).
	  - Pooling anti-saturation sans fuite mémoire (`Trove`) :
	      * Bus 2D (`SoundService.__ClientAudio2D`) : paire musique en crossfade
	        + pool `MAX_2D_UI_VOICES = 8` pour UI et alertes globales SFX.
	      * Bus 3D (`Workspace.__ClientAudio3D`) : pool `MAX_3D_VOICES = 24` nœuds
	        spatialisés + 2 couches d'ambiance 3D en fondu doux (`0.8 s`).
	      * Sécurité `IsReady` + jeton monotone `voice.generation` pour qu'une
	        voix réallouée ne joue jamais un ancien son chargé en retard.
	================================================================================
]]

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local AudioConfig: any = (require :: any)(SharedFolder:WaitForChild("AudioConfig"))
local JuiceConfig: any = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local Trove: any = (require :: any)(SharedFolder:WaitForChild("Trove"))

export type AttenuationCurveId = "Plot60" | "AmbientZone" | "Boss80"
export type Bus2DKind = "UI" | "SFX" | "Music"

export type PlayOpts = {
	volumeMult: number?,
	pitchMult: number?,
	priority: number?,
	cooldownKey: string?,
	minIntervalSec: number?,
	attenuationCurve: AttenuationCurveId?,
	looped: boolean?,
	isOrbCombo: boolean?,
	ignoreCooldown: boolean?,
}

export type PlayerSettings = {
	musicVolume: number?,
	sfxVolume: number?,
	uiVolume: number?,
	muted: boolean?,
	vfxQuality: string?,
	lowPerfPromptDismissed: boolean?,
}

export type AudioManagerStats = {
	active3D: number,
	active2D: number,
	muted: boolean,
	preloadedCount: number,
	readyCount: number,
	musicVolume: number,
	sfxVolume: number,
	uiVolume: number,
}

type VoiceSlot2D = {
	player: AudioPlayer,
	wire: Wire,
	generation: number,
	priority: number,
	startedAt: number,
	endsAt: number,
	soundKey: string,
	category: string,
	bus: "UI" | "SFX",
	baseVolume: number,
	isPlaying: boolean,
	pendingReadyCleanup: (() -> ())?,
}

type VoiceSlot3D = {
	part: Part,
	emitter: AudioEmitter,
	player: AudioPlayer,
	wire: Wire,
	generation: number,
	priority: number,
	startedAt: number,
	endsAt: number,
	soundKey: string,
	category: string,
	baseVolume: number,
	curveId: AttenuationCurveId,
	isPlaying: boolean,
	pendingReadyCleanup: (() -> ())?,
}

type MusicSlot = {
	player: AudioPlayer,
	wire: Wire,
	soundKey: string,
	baseVolume: number,
	currentWeight: number,
	targetWeight: number,
	generation: number,
	pendingReadyCleanup: (() -> ())?,
}

type AmbientLayer3D = {
	part: Part,
	emitter: AudioEmitter,
	player: AudioPlayer,
	wire: Wire,
	soundKey: string,
	baseVolume: number,
	currentWeight: number,
	targetWeight: number,
	followListener: boolean,
	targetPos: Vector3,
	generation: number,
	pendingReadyCleanup: (() -> ())?,
}

local MAX_2D_UI_VOICES = 8
local MAX_3D_VOICES = 24
local CULL_PLOT_STUDS = 62
local CULL_AMBIENT_STUDS = 72
local CULL_BOSS_STUDS = 78
local READY_TIMEOUT_SEC = 0.8
local LOOP_READY_TIMEOUT_SEC = 15.0
local CROSSFADE_DURATION_SEC = 0.8
local ORB_COMBO_WINDOW_SEC = 0.45
local ORB_COMBO_STEP = 0.035
local ORB_COMBO_MAX_PITCH = 1.38

local AudioManager = {}

local moduleTrove: any = nil
local isInitialized = false
local isDestroyed = false

-- Réglages audio persistants (mis à jour en direct via SettingsUI / serveur)
local musicVolume = 0.50
local sfxVolume = 0.80
local uiVolume = 0.80
local isMuted = false

-- Bus & pools
local musicSlots: { MusicSlot } = {}
local activeMusicIndex = 1
local currentMusicKey = "Music_GardenChill"
local voices2D: { VoiceSlot2D } = {}
local voices3D: { VoiceSlot3D } = {}
local ambientZoneLayer: AmbientLayer3D? = nil
local ambientWeatherLayer: AmbientLayer3D? = nil
local preloadPlayers: { AudioPlayer } = {}

-- Statistiques & anti-spam
local preloadedCount = 0
local readyCount = 0
local lastPlayedByKey: { [string]: number } = {}
local lastOrbCollectAt = 0
local orbComboCount = 0
local lastZoneKey = ""
local lastWeatherOverlayKey = ""

-- Calcule la position de référence de l'auditeur local (Character puis repli Caméra)
local function getListenerReferencePosition(): Vector3?
	local localPlayer = Players.LocalPlayer
	if localPlayer and localPlayer.Character then
		local char = localPlayer.Character
		local root = char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			return root.Position
		end
		if char.PrimaryPart then
			return char.PrimaryPart.Position
		end
	end
	local cam = Workspace.CurrentCamera
	if cam then
		return cam.CFrame.Position
	end
	return nil
end

-- Facteur maître (0 si muet, 1 sinon)
local function getMasterMultiplier(): number
	return if isMuted then 0 else 1
end

-- Retourne le multiplicateur de bus pour un type donné
local function getBusMultiplier(bus: string): number
	if bus == "Music" then
		return musicVolume * getMasterMultiplier()
	elseif bus == "UI" then
		return uiVolume * getMasterMultiplier()
	end
	return sfxVolume * getMasterMultiplier()
end

-- Calcule la distance limite de culling selon la courbe d'atténuation
local function getCullDistanceForCurve(curveId: AttenuationCurveId): number
	if curveId == "Boss80" then
		return CULL_BOSS_STUDS
	elseif curveId == "AmbientZone" then
		return CULL_AMBIENT_STUDS
	end
	return CULL_PLOT_STUDS
end

-- Vérifie qu'un nombre est fini (exclut NaN et ±infini)
local function isFiniteNumber(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) ~= math.huge
end

-- Vérifie qu'un Vector3 possède des composantes finies
local function isFiniteVector3(v: any): boolean
	return typeof(v) == "Vector3" and isFiniteNumber(v.X) and isFiniteNumber(v.Y) and isFiniteNumber(v.Z)
end

-- Interpolation linéaire simple
local function lerpNumber(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Calcule le pitch aléatoire borné selon la fiche SoundSpec et la modulation JuiceConfig
local function computePitch(spec: any, opts: PlayOpts?): number
	local pMin = tonumber(spec.pitchMin) or 1
	local pMax = tonumber(spec.pitchMax) or 1
	local basePitch = if math.abs(pMax - pMin) > 0.0001 then lerpNumber(pMin, pMax, math.random()) else pMin
	local mult = if opts and isFiniteNumber(opts.pitchMult) then opts.pitchMult :: number else 1
	local profile = JuiceConfig.GetEffectiveProfile(nil, "Eleve")
	local juiceJitter = math.clamp(tonumber(profile.audioPitchJitter) or 0, 0, 0.22)

	if opts and opts.isOrbCombo == true then
		local now = os.clock()
		if (now - lastOrbCollectAt) < ORB_COMBO_WINDOW_SEC then
			orbComboCount += 1
		else
			orbComboCount = 0
		end
		lastOrbCollectAt = now
		local comboPitch = math.min(ORB_COMBO_MAX_PITCH, basePitch * mult + orbComboCount * ORB_COMBO_STEP)
		local comboJitter = if juiceJitter > 0 then (1 + (math.random() * 2 - 1) * (juiceJitter * 0.35)) else 1
		return math.clamp(comboPitch * comboJitter, 0.45, 1.95)
	end

	local juiceFactor = if juiceJitter > 0 then (1 + (math.random() * 2 - 1) * juiceJitter) else 1
	return math.clamp(basePitch * mult * juiceFactor, 0.45, 2.20)
end

-- Calcule le volume de base (avant multiplicateur de bus/mute) avec jitter anti-fatigue et gain JuiceConfig borné
local function computeBaseVolume(spec: any, opts: PlayOpts?, applyJuiceGain: boolean?): number
	local base = tonumber(spec.volume) or 0.6
	local jitter = tonumber(spec.volumeJitter) or 0
	local mult = if opts and isFiniteNumber(opts.volumeMult) then opts.volumeMult :: number else 1
	local jitterFactor = if jitter > 0 then (1 + (math.random() * 2 - 1) * jitter) else 1
	local juiceGain = if applyJuiceGain == true
		then math.clamp(tonumber(JuiceConfig.GetEffectiveProfile(nil, "Eleve").audioJuiceGainMult) or 1, 0.75, 1.25)
		else 1
	return math.clamp(base * mult * jitterFactor * juiceGain, 0, 1.35)
end

-- Nettoie l'éventuelle attente `IsReady` en cours sur une voix avant réutilisation
local function cancelPendingReady(slot: { pendingReadyCleanup: (() -> ())? })
	if slot.pendingReadyCleanup then
		local fn = slot.pendingReadyCleanup
		slot.pendingReadyCleanup = nil
		fn()
	end
end

-- Démarre une lecture `AudioPlayer` de manière sûre vis-à-vis de `IsReady` et du jeton de génération
local function playWithReadyGuard(
	slot: {
		player: AudioPlayer,
		generation: number,
		isPlaying: boolean?,
		pendingReadyCleanup: (() -> ())?,
	},
	token: number,
	onReadyFailed: (() -> ())?,
	timeoutSec: number?
)
	cancelPendingReady(slot)
	local player = slot.player
	if player.IsReady then
		player:Play()
		return
	end

	local effectiveTimeout = if isFiniteNumber(timeoutSec) and (timeoutSec :: number) > 0
		then timeoutSec :: number
		else READY_TIMEOUT_SEC

	local conn: RBXScriptConnection? = nil
	local timeoutThread: thread? = nil
	local settled = false

	local function cleanup()
		if settled then
			return
		end
		settled = true
		if conn then
			conn:Disconnect()
			conn = nil
		end
		if timeoutThread then
			pcall(task.cancel, timeoutThread)
			timeoutThread = nil
		end
		if slot.pendingReadyCleanup == cleanup then
			slot.pendingReadyCleanup = nil
		end
	end

	slot.pendingReadyCleanup = cleanup

	conn = player:GetPropertyChangedSignal("IsReady"):Connect(function()
		if isDestroyed or slot.generation ~= token then
			cleanup()
			return
		end
		if player.IsReady then
			cleanup()
			player:Play()
		end
	end)

	timeoutThread = task.delay(effectiveTimeout, function()
		timeoutThread = nil
		cleanup()
		if isDestroyed or slot.generation ~= token then
			return
		end
		if player.IsReady then
			player:Play()
		elseif onReadyFailed then
			onReadyFailed()
		end
	end)
end

-- Met à jour les volumes effectifs de tous les bus actifs (appelé à chaque changement de réglage)
local function refreshAllActiveVolumes()
	local musicMult = getBusMultiplier("Music")
	for _, mSlot in ipairs(musicSlots) do
		if mSlot.player.Parent then
			mSlot.player.Volume = math.clamp(mSlot.baseVolume * mSlot.currentWeight * musicMult, 0, 2)
		end
	end

	for _, v2 in ipairs(voices2D) do
		if v2.isPlaying and v2.player.Parent then
			v2.player.Volume = math.clamp(v2.baseVolume * getBusMultiplier(v2.bus), 0, 2)
		end
	end

	local sfxMult = getBusMultiplier("SFX")
	for _, v3 in ipairs(voices3D) do
		if v3.isPlaying and v3.player.Parent then
			v3.player.Volume = math.clamp(v3.baseVolume * sfxMult, 0, 2)
		end
	end

	if ambientZoneLayer and ambientZoneLayer.player.Parent then
		ambientZoneLayer.player.Volume =
			math.clamp(ambientZoneLayer.baseVolume * ambientZoneLayer.currentWeight * sfxMult, 0, 2)
	end
	if ambientWeatherLayer and ambientWeatherLayer.player.Parent then
		ambientWeatherLayer.player.Volume =
			math.clamp(ambientWeatherLayer.baseVolume * ambientWeatherLayer.currentWeight * sfxMult, 0, 2)
	end
end

-- Rafraîchit le statut actif d'une voix (prévient les voix bloquées si `Ended` a déjà terminé)
local function syncVoicePlayingState(v: { player: AudioPlayer, isPlaying: boolean, endsAt: number, startedAt: number })
	if not v.isPlaying then
		return
	end
	local now = os.clock()
	if
		not v.player.IsPlaying
		and (now > v.endsAt or (v.player.IsReady and (now - v.startedAt) > 0.25 and not v.player.Looping))
	then
		-- La lecture s'est achevée ou son délai maximal est dépassé
		v.isPlaying = false
	end
end

-- Vérifie cooldown et plafond de voix simultanées pour un `SoundSpec`
local function checkAntiSpamAndCap(spec: any, opts: PlayOpts?, pool: { any }): boolean
	local now = os.clock()
	local cooldownKey = if opts
			and type(opts.cooldownKey) == "string"
			and opts.cooldownKey ~= ""
		then opts.cooldownKey
		else spec.key

	local minInterval = math.max(
		tonumber(spec.minIntervalSec) or 0.04,
		if opts and type(opts.minIntervalSec) == "number" then opts.minIntervalSec else 0
	)

	local maxConcurrent = math.max(1, tonumber(spec.maxConcurrent) or 3)
	local sameKeyCount = 0
	local activePoolCount = 0
	for _, v in ipairs(pool) do
		syncVoicePlayingState(v)
		if v.isPlaying then
			activePoolCount += 1
			if v.soundKey == spec.key then
				sameKeyCount += 1
			end
		end
	end
	-- Garde-fou anti-saturation (20+ plantes survoltées / PimentTurbo) : élargit le cooldown des sons <= priorité 2 sous forte charge
	if pool == voices3D and activePoolCount >= 18 and (tonumber(spec.priority) or 2) <= 2 then
		minInterval = math.max(minInterval, 0.24)
	end

	if not (opts and opts.ignoreCooldown == true) then
		local prev = lastPlayedByKey[cooldownKey]
		if prev and (now - prev) < minInterval then
			return false
		end
	end

	if sameKeyCount >= maxConcurrent then
		return false
	end

	lastPlayedByKey[cooldownKey] = now
	return true
end

-- Sélectionne un slot libre ou vole la voix la plus ancienne de priorité inférieure
local function acquireVoiceSlot<T>(pool: { T }, requestPriority: number): T?
	local freeSlot: T? = nil
	local stealCandidate: T? = nil
	local stealPriority = math.huge
	local stealStartedAt = math.huge

	for _, slot in ipairs(pool) do
		local v: any = slot
		syncVoicePlayingState(v)
		if not v.isPlaying then
			freeSlot = slot
			break
		end

		-- Règle stricte : ne jamais voler une voix Priority 4 depuis <= 3
		local canSteal = (v.priority < requestPriority)
			or (requestPriority >= 4 and v.priority <= 4)
			or (v.priority <= 2 and requestPriority >= 2 and (os.clock() - v.startedAt) > 0.18)

		if canSteal then
			if (v.priority < stealPriority) or (v.priority == stealPriority and v.startedAt < stealStartedAt) then
				stealCandidate = slot
				stealPriority = v.priority
				stealStartedAt = v.startedAt
			end
		end
	end

	return freeSlot or stealCandidate
end

-- Applique une courbe d'atténuation sur un `AudioEmitter` uniquement si elle change
local function applyAttenuationCurve(slot: VoiceSlot3D, curveId: AttenuationCurveId)
	if slot.curveId == curveId then
		return
	end
	local curve = AudioConfig.AttenuationCurves[curveId] or AudioConfig.AttenuationCurves.Plot60
	slot.emitter.DistanceAttenuationMode = Enum.DistanceAttenuationMode.Custom
	slot.emitter:SetDistanceAttenuation(curve)
	slot.curveId = curveId
end

-- Crée un nœud 3D spatialisé réutilisable (`Part` + `AudioEmitter` + `AudioPlayer` + `Wire`)
local function createSpatialNode(
	parent: Folder,
	name: string,
	defaultCurveId: AttenuationCurveId,
	looped: boolean
): {
	part: Part,
	emitter: AudioEmitter,
	player: AudioPlayer,
	wire: Wire,
}
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Position = Vector3.zero
	part.Parent = parent

	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "Emitter"
	emitter.AcousticSimulationEnabled = false
	emitter.DistanceAttenuationMode = Enum.DistanceAttenuationMode.Custom
	local curve = AudioConfig.AttenuationCurves[defaultCurveId] or AudioConfig.AttenuationCurves.Plot60
	emitter:SetDistanceAttenuation(curve)
	emitter.Parent = part

	local player = Instance.new("AudioPlayer")
	player.Name = "Player"
	player.AutoLoad = true
	player.Looping = looped
	player.Volume = 0
	player.Parent = part

	local wire = Instance.new("Wire")
	wire.Name = "AudioWire"
	wire.SourceInstance = player
	wire.TargetInstance = emitter
	wire.Parent = part

	return {
		part = part,
		emitter = emitter,
		player = player,
		wire = wire,
	}
end

-- Démarre ou bascule la piste musicale en crossfade doux
local function switchMusicTrack(soundKey: string, opts: PlayOpts?)
	local spec = AudioConfig.GetSound(soundKey)
	if not spec or #musicSlots < 2 then
		return
	end

	if currentMusicKey == spec.key and musicSlots[activeMusicIndex].player.IsPlaying then
		return
	end
	currentMusicKey = spec.key

	local prevSlot = musicSlots[activeMusicIndex]
	local nextIndex = if activeMusicIndex == 1 then 2 else 1
	local nextSlot = musicSlots[nextIndex]
	activeMusicIndex = nextIndex

	prevSlot.targetWeight = 0

	nextSlot.generation += 1
	local token = nextSlot.generation
	nextSlot.soundKey = spec.key
	nextSlot.baseVolume = computeBaseVolume(spec, opts, false)
	nextSlot.targetWeight = 1
	nextSlot.currentWeight = 0.02
	nextSlot.player:Stop()
	nextSlot.player.Looping = true
	nextSlot.player.PlaybackSpeed = tonumber(spec.pitchMin) or 1
	nextSlot.player.Volume = math.clamp(nextSlot.baseVolume * nextSlot.currentWeight * getBusMultiplier("Music"), 0, 2)
	nextSlot.player.Asset = spec.assetId

	playWithReadyGuard(nextSlot, token, nil, LOOP_READY_TIMEOUT_SEC)
end

-- Met à jour une couche d'ambiance 3D avec fondu entrant/sortant de `0.8 s`
local function setAmbientLayer(layer: AmbientLayer3D?, soundKey: string?, worldPos: Vector3?)
	if not layer then
		return
	end
	if type(soundKey) ~= "string" or soundKey == "" then
		layer.soundKey = ""
		layer.targetWeight = 0
		return
	end

	local spec = AudioConfig.GetSound(soundKey)
	if not spec then
		layer.soundKey = ""
		layer.targetWeight = 0
		return
	end

	layer.followListener = worldPos == nil
	if worldPos then
		layer.targetPos = worldPos
		layer.part.Position = worldPos
	else
		local refPos = getListenerReferencePosition()
		if refPos then
			layer.targetPos = refPos + Vector3.new(0, 4, 0)
			layer.part.Position = layer.targetPos
		end
	end

	if layer.soundKey == spec.key and layer.player.IsPlaying then
		layer.targetWeight = 1
		return
	end

	layer.generation += 1
	local token = layer.generation
	layer.soundKey = spec.key
	layer.baseVolume = tonumber(spec.volume) or 0.22
	layer.targetWeight = 1
	layer.currentWeight = math.max(layer.currentWeight, 0.02)
	layer.player:Stop()
	layer.player.Looping = true
	layer.player.PlaybackSpeed = 1
	layer.player.Volume = math.clamp(layer.baseVolume * layer.currentWeight * getBusMultiplier("SFX"), 0, 2)
	layer.player.Asset = spec.assetId

	playWithReadyGuard(layer, token, function()
		if layer.generation == token then
			layer.targetWeight = 0
		end
	end, LOOP_READY_TIMEOUT_SEC)
end

-- Renvoie un identifiant de compartiment de parcelle pour limiter les spawns zombies par zone
local function getSpatialBucketKey(worldPos: Vector3): string
	local bx = math.round(worldPos.X / 55)
	local bz = math.round(worldPos.Z / 55)
	return string.format("%d:%d", bx, bz)
end

-- ============================================================================
-- API PUBLIQUE DU MOTEUR AUDIO
-- ============================================================================

--- Initialise le moteur Audio API 3D moderne (`SoundService.__ClientAudio2D` & `Workspace.__ClientAudio3D`).
function AudioManager.Init(_ctx: { [string]: any }?)
	if isInitialized then
		AudioManager.Destroy()
	end

	isDestroyed = false
	isInitialized = true
	preloadedCount = 0
	readyCount = 0
	table.clear(lastPlayedByKey)
	table.clear(musicSlots)
	table.clear(voices2D)
	table.clear(voices3D)
	table.clear(preloadPlayers)
	lastZoneKey = ""
	lastWeatherOverlayKey = ""

	local trove = Trove.new()
	moduleTrove = trove

	-- 1. Bus 2D sous SoundService.__ClientAudio2D
	local folder2D = Instance.new("Folder")
	folder2D.Name = "__ClientAudio2D"
	folder2D.Parent = SoundService
	trove:Add(folder2D)

	local output = Instance.new("AudioDeviceOutput")
	output.Name = "ClientAudioOutput"
	output.Player = Players.LocalPlayer
	output.Parent = folder2D

	-- Fallback Listener uniquement si DefaultListenerLocation == None (laisse Character intact sinon)
	-- Note : en LocalScript, la lecture de DefaultListenerLocation nécessite pcall (sinon capability error).
	local okLoc, listenerLoc = pcall(function()
		return SoundService.DefaultListenerLocation
	end)
	if okLoc and listenerLoc == Enum.ListenerLocation.None and Workspace.CurrentCamera then
		local camListener = Instance.new("AudioListener")
		camListener.Name = "ClientFallbackListener"
		camListener.Parent = Workspace.CurrentCamera
		trove:Add(camListener)

		local listenerWire = Instance.new("Wire")
		listenerWire.Name = "ClientFallbackListenerWire"
		listenerWire.SourceInstance = camListener
		listenerWire.TargetInstance = output
		listenerWire.Parent = folder2D
	end

	-- Paire musicale en crossfade doux
	for i = 1, 2 do
		local mPlayer = Instance.new("AudioPlayer")
		mPlayer.Name = "MusicPlayer_" .. tostring(i)
		mPlayer.AutoLoad = true
		mPlayer.Looping = true
		mPlayer.Volume = 0
		mPlayer.Parent = folder2D

		local mWire = Instance.new("Wire")
		mWire.Name = "MusicWire_" .. tostring(i)
		mWire.SourceInstance = mPlayer
		mWire.TargetInstance = output
		mWire.Parent = folder2D

		table.insert(musicSlots, {
			player = mPlayer,
			wire = mWire,
			soundKey = "",
			baseVolume = 0.34,
			currentWeight = 0,
			targetWeight = 0,
			generation = 0,
			pendingReadyCleanup = nil,
		})
	end

	-- Pool de 8 voix 2D (UI + alertes globales SFX)
	for i = 1, MAX_2D_UI_VOICES do
		local p = Instance.new("AudioPlayer")
		p.Name = "Voice2D_" .. tostring(i)
		p.AutoLoad = true
		p.Looping = false
		p.Volume = 0
		p.Parent = folder2D

		local w = Instance.new("Wire")
		w.Name = "Voice2DWire_" .. tostring(i)
		w.SourceInstance = p
		w.TargetInstance = output
		w.Parent = folder2D

		local slot: VoiceSlot2D = {
			player = p,
			wire = w,
			generation = 0,
			priority = 1,
			startedAt = 0,
			endsAt = 0,
			soundKey = "",
			category = "",
			bus = "UI",
			baseVolume = 0.6,
			isPlaying = false,
			pendingReadyCleanup = nil,
		}
		trove:Connect(p.Ended, function()
			if not p.IsPlaying then
				slot.isPlaying = false
			end
		end)
		table.insert(voices2D, slot)
	end

	-- 2. Bus 3D spatialisé sous Workspace.__ClientAudio3D
	local folder3D = Instance.new("Folder")
	folder3D.Name = "__ClientAudio3D"
	folder3D.Parent = Workspace
	trove:Add(folder3D)

	for i = 1, MAX_3D_VOICES do
		local node = createSpatialNode(folder3D, "Voice3D_" .. tostring(i), "Plot60", false)
		local slot3D: VoiceSlot3D = {
			part = node.part,
			emitter = node.emitter,
			player = node.player,
			wire = node.wire,
			generation = 0,
			priority = 1,
			startedAt = 0,
			endsAt = 0,
			soundKey = "",
			category = "",
			baseVolume = 0.6,
			curveId = "Plot60",
			isPlaying = false,
			pendingReadyCleanup = nil,
		}
		trove:Connect(node.player.Ended, function()
			if not node.player.IsPlaying then
				slot3D.isPlaying = false
			end
		end)
		table.insert(voices3D, slot3D)
	end

	-- 2 couches d'ambiance 3D (Zone + Météo/Cimetière)
	local zNode = createSpatialNode(folder3D, "Ambient3D_Zone", "AmbientZone", true)
	ambientZoneLayer = {
		part = zNode.part,
		emitter = zNode.emitter,
		player = zNode.player,
		wire = zNode.wire,
		soundKey = "",
		baseVolume = 0.22,
		currentWeight = 0,
		targetWeight = 0,
		followListener = true,
		targetPos = Vector3.zero,
		generation = 0,
		pendingReadyCleanup = nil,
	}

	local wNode = createSpatialNode(folder3D, "Ambient3D_Weather", "AmbientZone", true)
	ambientWeatherLayer = {
		part = wNode.part,
		emitter = wNode.emitter,
		player = wNode.player,
		wire = wNode.wire,
		soundKey = "",
		baseVolume = 0.24,
		currentWeight = 0,
		targetWeight = 0,
		followListener = true,
		targetPos = Vector3.zero,
		generation = 0,
		pendingReadyCleanup = nil,
	}

	-- 3. Cache de préchargement non-bloquant (vérifie IsReady & TimeLength > 0)
	local preloadCache = Instance.new("Folder")
	preloadCache.Name = "__PreloadCache"
	preloadCache.Parent = folder2D

	local allIds: { string } = AudioConfig.GetAllAssetIds()
	for idx, assetId in ipairs(allIds) do
		local p = Instance.new("AudioPlayer")
		p.Name = "Preload_" .. tostring(idx)
		p.AutoLoad = true
		p.Looping = false
		p.Volume = 0
		p.Asset = assetId
		p.Parent = preloadCache
		table.insert(preloadPlayers, p)
	end

	local preloadThread = task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(preloadPlayers)
		end)
		if isDestroyed then
			return
		end
		preloadedCount = #preloadPlayers

		local function recomputeReadyCount(): number
			local count = 0
			for _, p in ipairs(preloadPlayers) do
				if p.IsReady and p.TimeLength > 0 then
					count += 1
				end
			end
			readyCount = count
			return count
		end

		local deadline = os.clock() + 4.0
		while not isDestroyed and recomputeReadyCount() < preloadedCount and os.clock() < deadline do
			task.wait(0.15)
		end
		if not isDestroyed then
			recomputeReadyCount()
			if preloadCache.Parent then
				preloadCache:Destroy()
			end
			table.clear(preloadPlayers)
		end
	end)
	trove:Add(preloadThread)

	-- 4. Boucle Heartbeat légère pour crossfades (0.8 s) et suivi d'ambiance locale
	local fadeRate = 1 / CROSSFADE_DURATION_SEC
	trove:Connect(RunService.Heartbeat, function(dt: number)
		local musicMult = getBusMultiplier("Music")
		for _, mSlot in ipairs(musicSlots) do
			if
				mSlot.targetWeight > 0
				and mSlot.soundKey ~= ""
				and mSlot.player.Asset ~= ""
				and mSlot.player.IsReady
				and not mSlot.player.IsPlaying
			then
				mSlot.player:Play()
			end
			if math.abs(mSlot.currentWeight - mSlot.targetWeight) > 0.001 then
				local dir = if mSlot.targetWeight > mSlot.currentWeight then 1 else -1
				local nextW = mSlot.currentWeight + dir * fadeRate * dt
				if (dir > 0 and nextW >= mSlot.targetWeight) or (dir < 0 and nextW <= mSlot.targetWeight) then
					nextW = mSlot.targetWeight
				end
				mSlot.currentWeight = nextW
				mSlot.player.Volume = math.clamp(mSlot.baseVolume * nextW * musicMult, 0, 2)
				if nextW <= 0.001 and mSlot.targetWeight <= 0 and mSlot.player.IsPlaying then
					mSlot.player:Stop()
				end
			end
		end

		local sfxMult = getBusMultiplier("SFX")
		local refPos = getListenerReferencePosition()
		local function stepAmbient(layer: AmbientLayer3D?)
			if not layer then
				return
			end
			if
				layer.targetWeight > 0
				and layer.soundKey ~= ""
				and layer.player.Asset ~= ""
				and layer.player.IsReady
				and not layer.player.IsPlaying
			then
				layer.player:Play()
			end
			if layer.followListener and refPos and layer.targetWeight > 0 then
				layer.part.Position = refPos + Vector3.new(0, 4, 0)
			end
			if math.abs(layer.currentWeight - layer.targetWeight) > 0.001 then
				local dir = if layer.targetWeight > layer.currentWeight then 1 else -1
				local nextW = layer.currentWeight + dir * fadeRate * dt
				if (dir > 0 and nextW >= layer.targetWeight) or (dir < 0 and nextW <= layer.targetWeight) then
					nextW = layer.targetWeight
				end
				layer.currentWeight = nextW
				layer.player.Volume = math.clamp(layer.baseVolume * nextW * sfxMult, 0, 2)
				if nextW <= 0.001 and layer.targetWeight <= 0 and layer.player.IsPlaying then
					layer.player:Stop()
				end
			end
		end

		stepAmbient(ambientZoneLayer)
		stepAmbient(ambientWeatherLayer)
	end)

	-- 5. Démarrage de la musique douce par défaut
	switchMusicTrack(currentMusicKey, nil)
end

--- Joue un son 3D spatialisé à `worldPos` avec culling dur (`> 62` st parcelles) et courbe Custom.
function AudioManager.Play3D(soundKey: string, worldPos: Vector3, opts: PlayOpts?)
	if not isInitialized or isDestroyed then
		return
	end
	if not isFiniteVector3(worldPos) then
		return
	end

	local spec = AudioConfig.GetSound(soundKey)
	if not spec then
		return
	end

	local curveId: AttenuationCurveId = (
		if opts and opts.attenuationCurve then opts.attenuationCurve else spec.attenuationCurve or "Plot60"
	) :: AttenuationCurveId

	-- Isolation acoustique stricte entre parcelles voisines (`> 60` studs)
	local refPos = getListenerReferencePosition()
	if refPos then
		local maxDist = getCullDistanceForCurve(curveId)
		local dist = (worldPos - refPos).Magnitude
		if dist ~= dist or dist > maxDist then
			return
		end
	end

	if not checkAntiSpamAndCap(spec, opts, voices3D) then
		return
	end

	local priority = if opts and type(opts.priority) == "number" then opts.priority else (tonumber(spec.priority) or 2)
	local slot = acquireVoiceSlot(voices3D, priority)
	if not slot then
		return
	end

	slot.generation += 1
	local token = slot.generation
	cancelPendingReady(slot)

	slot.soundKey = spec.key
	slot.category = spec.category
	slot.priority = priority
	slot.startedAt = os.clock()
	slot.endsAt = slot.startedAt + 6.0
	slot.isPlaying = true

	local baseVol = computeBaseVolume(spec, opts, true)
	slot.baseVolume = baseVol

	slot.part.Position = worldPos
	applyAttenuationCurve(slot, curveId)

	slot.player:Stop()
	slot.player.Looping = if opts and opts.looped ~= nil then opts.looped else false
	slot.player.PlaybackSpeed = computePitch(spec, opts)
	slot.player.Volume = math.clamp(baseVol * getBusMultiplier("SFX"), 0, 2)
	slot.player.Asset = spec.assetId

	playWithReadyGuard(slot, token, function()
		if slot.generation == token then
			slot.isPlaying = false
		end
	end)
end

--- Joue un son 2D sur le bus `"UI"`, `"SFX"` ou `"Music"`.
function AudioManager.Play2D(soundKey: string, bus: Bus2DKind?, opts: PlayOpts?)
	if not isInitialized or isDestroyed then
		return
	end

	local spec = AudioConfig.GetSound(soundKey)
	if not spec then
		return
	end

	local targetBus: Bus2DKind = bus
		or (if spec.bus == "Music" then "Music" elseif spec.bus == "UI" then "UI" else "SFX")
	if targetBus == "Music" then
		switchMusicTrack(spec.key, opts)
		return
	end

	if not checkAntiSpamAndCap(spec, opts, voices2D) then
		return
	end

	local priority = if opts and type(opts.priority) == "number" then opts.priority else (tonumber(spec.priority) or 4)
	local slot = acquireVoiceSlot(voices2D, priority)
	if not slot then
		return
	end

	slot.generation += 1
	local token = slot.generation
	cancelPendingReady(slot)

	local bus2D: "UI" | "SFX" = if targetBus == "UI" then "UI" else "SFX"
	slot.soundKey = spec.key
	slot.category = spec.category
	slot.bus = bus2D
	slot.priority = priority
	slot.startedAt = os.clock()
	slot.endsAt = slot.startedAt + 6.0
	slot.isPlaying = true

	local baseVol = computeBaseVolume(spec, opts, true)
	slot.baseVolume = baseVol

	slot.player:Stop()
	slot.player.Looping = if opts and opts.looped ~= nil then opts.looped else false
	slot.player.PlaybackSpeed = computePitch(spec, opts)
	slot.player.Volume = math.clamp(baseVol * getBusMultiplier(bus2D), 0, 2)
	slot.player.Asset = spec.assetId

	playWithReadyGuard(slot, token, function()
		if slot.generation == token then
			slot.isPlaying = false
		end
	end)
end

--- Joue un son d'interface UI 2D à partir d'une action nommée ou d'une clé AudioConfig.
function AudioManager.PlayUI(uiAction: string, opts: PlayOpts?)
	if not isInitialized or isDestroyed then
		return
	end
	local action = tostring(uiAction or "Click")
	local mappedKey = "UI_Click"
	local customOpts = opts

	if AudioConfig.GetSound(action) then
		mappedKey = action
	elseif action == "Tab" or action == "Filter" or action == "Hover" then
		mappedKey = "UI_Tab"
	elseif action == "Buy" or action == "Purchase" or action == "ShopBuy" then
		mappedKey = "UI_Buy"
	elseif action == "Sell" or action == "Recycle" or action == "ConvertCash" or action == "ShopSell" then
		mappedKey = "UI_Sell"
	elseif action == "CapsuleRare" or action == "LootCapsule" then
		mappedKey = "UI_CapsuleRare"
	elseif action == "QuestDone" or action == "QuestClaim" or action == "QuestComplete" then
		mappedKey = "UI_QuestDone"
	elseif action == "Rebirth" then
		mappedKey = "Rebirth_Fanfare"
	elseif
		action == "Reward"
		or action == "Claim"
		or action == "DailyLogin"
		or action == "OfflineClaim"
		or action == "BossChestClaim"
		or action == "SecretRecipe"
		or action == "CodexDiscovery"
		or action == "UnlockPlant"
		or action == "ParcelUpgrade"
	then
		mappedKey = "UI_Reward"
	elseif action == "Error" or action == "Refusal" or action == "Denied" then
		mappedKey = "UI_Error"
	elseif action == "Close" then
		mappedKey = "UI_Click"
		if not customOpts then
			customOpts = { pitchMult = 0.90 }
		end
	end

	AudioManager.Play2D(mappedKey, "UI", customOpts)
end

--- Joue un son dédié du Labo ADN 3D (`Open`, `SelectOrgan`, `Explode`, `OldOut`, `NewIn`, `Reassemble`, `HybridBirth`, `Error`, etc.).
function AudioManager.PlayLab(labEvent: string)
	if not isInitialized or isDestroyed then
		return
	end
	local ev = tostring(labEvent or "")
	if ev == "Open" then
		AudioManager.Play2D("Lab_Open", "UI")
	elseif ev == "Close" then
		AudioManager.Play2D("UI_Click", "UI", { pitchMult = 0.90 })
	elseif ev == "SelectOrgan" or ev == "Select" or ev == "Mutate" or ev == "Extract" then
		AudioManager.Play2D("Lab_SelectOrgan", "UI")
	elseif ev == "Explode" or ev == "ExplodeOpen" then
		AudioManager.Play2D("Lab_Explode", "UI")
	elseif ev == "OldOut" or ev == "OldOrganOut" then
		AudioManager.Play2D("Lab_OldOrganOut", "UI")
	elseif ev == "NewIn" or ev == "NewOrganIn" or ev == "Inject" then
		AudioManager.Play2D("Lab_NewOrganIn", "UI")
	elseif ev == "Reassemble" or ev == "ReassembleRing" or ev == "ExplodeClose" then
		AudioManager.Play2D("Lab_Reassemble", "UI")
	elseif ev == "GraftSuccess" or ev == "Graft" then
		AudioManager.Play2D("Lab_GraftSuccess", "UI")
	elseif ev == "HybridBirth" or ev == "Cascade" or ev == "DnaFlash" then
		AudioManager.Play2D("Lab_HybridBirth", "UI")
	elseif ev == "Recycle" then
		AudioManager.Play2D("UI_Sell", "UI")
	elseif ev == "Error" or ev == "Refusal" then
		AudioManager.Play2D("Lab_Error", "UI")
	elseif AudioConfig.GetSound(ev) then
		AudioManager.Play2D(ev, "UI")
	end
end

--- Joue le tir 3D d'une plante pure ou hybride (règle `Limbs` armés > `Core` + accent élémentaire).
function AudioManager.PlayPlantShoot(
	species: string,
	element: string?,
	worldPos: Vector3,
	burstCount: number?,
	limbsOrOpts: (string | PlayOpts)?
)
	if not isInitialized or isDestroyed then
		return
	end
	if not isFiniteVector3(worldPos) then
		return
	end

	local limbsSpecies: string? = nil
	local extraOpts: PlayOpts? = nil
	if type(limbsOrOpts) == "string" then
		limbsSpecies = limbsOrOpts
	elseif type(limbsOrOpts) == "table" then
		extraOpts = limbsOrOpts
	end

	local primarySpec, accentSpec = AudioConfig.ResolvePlantShoot(species, limbsSpecies, element)
	if primarySpec then
		local activeSpecies = if limbsSpecies and limbsSpecies ~= "" then limbsSpecies else species
		local cooldownId = "Shoot:" .. tostring(activeSpecies)
		-- Anti-saturation M2 : plafond minimal 0.18 s par espèce (PimentTurbo / Coup de Jus 4 s / 20+ plantes)
		local perSpeciesMinInterval = math.max(0.18, tonumber(primarySpec.minIntervalSec) or 0.18)
		AudioManager.Play3D(primarySpec.key, worldPos, {
			cooldownKey = cooldownId,
			minIntervalSec = perSpeciesMinInterval,
			pitchMult = if extraOpts then extraOpts.pitchMult else nil,
			volumeMult = if extraOpts then extraOpts.volumeMult else nil,
		})

		-- Double tir rapide (ex. Cactus TungTung 2× Deagles), coupé si le bus 3D approche du plafond (24 voix)
		if type(burstCount) == "number" and burstCount > 1 then
			local capturedKey = primarySpec.key
			task.delay(0.075, function()
				if not isDestroyed and isInitialized then
					local active3DCount = 0
					for _, slot in ipairs(voices3D) do
						syncVoicePlayingState(slot)
						if slot.isPlaying then
							active3DCount += 1
						end
					end
					if active3DCount < 16 then
						AudioManager.Play3D(capturedKey, worldPos, {
							cooldownKey = cooldownId .. ":burst",
							minIntervalSec = perSpeciesMinInterval,
							pitchMult = 1.07,
							volumeMult = 0.85,
							priority = 1,
						})
					end
				end
			end)
		end
	end

	-- Couche élémentaire discrète pour les plantes/hybrides Feu, Gel, Acide, Brainrot
	if accentSpec then
		AudioManager.Play3D(accentSpec.key, worldPos, {
			cooldownKey = "ShootElem:" .. tostring(element or "Neutre"),
			minIntervalSec = 0.20,
			volumeMult = 0.45,
			priority = 1,
		})
	end
end

--- Joue le son 3D de récolte solaire d'une plante (ex. TournesolSkibidi, TrefleStonks).
function AudioManager.PlayPlantHarvest(species: string, worldPos: Vector3)
	if not isInitialized or isDestroyed then
		return
	end
	local profile = AudioConfig.PlantProfiles[species]
	local key = if profile and profile.harvestKey then profile.harvestKey else "Shoot_Sun"
	AudioManager.Play3D(key, worldPos, {
		cooldownKey = "Harvest:" .. tostring(species),
		minIntervalSec = 0.25,
	})
end

local function isBossOrMiniBossZombie(zType: string): boolean
	return zType == "ZombieBoss" or zType == "ZombieTitanChantier"
end

--- Joue un événement issu de `CombatVFXBatch` ou d'orbes aimantés (zéro double déclenchement).
function AudioManager.PlayCombatEvent(kind: string, worldPos: Vector3, extra: { [string]: any }?)
	if not isInitialized or isDestroyed then
		return
	end
	local k = tostring(kind or "H")
	local data = if type(extra) == "table" then extra else {}

	if k == "OrbCollect" or k == "Orb" then
		AudioManager.Play2D("Orb_Collect", "SFX", { isOrbCombo = true })
		return
	elseif k == "OrganCollect" or k == "OrganOrbFlight" then
		AudioManager.Play2D("Organ_Collect", "SFX", { isOrbCombo = true })
		return
	elseif k == "OrbMagnet" then
		if isFiniteVector3(worldPos) then
			AudioManager.Play3D("Orb_Magnet", worldPos, { priority = 1 })
		end
		return
	end

	if not isFiniteVector3(worldPos) then
		return
	end

	if k == "H" then
		local elem = if type(data.e) == "string" then data.e else nil
		local elemKey = if elem then AudioConfig.ElementImpactKeys[elem] else nil
		local sp = if type(data.sp) == "string" then data.sp else nil
		if sp == "BombaBrainrot" then
			AudioManager.Play3D("Bomb_Explode", worldPos)
		elseif elemKey then
			AudioManager.Play3D(elemKey, worldPos)
		else
			AudioManager.Play3D("Impact_Hit", worldPos)
		end
	elseif k == "Crit" then
		AudioManager.Play3D("Impact_Crit", worldPos)
	elseif k == "X" then
		AudioManager.Play3D("Bomb_Explode", worldPos)
	elseif k == "S" then
		local broken = data.b == true
		AudioManager.Play3D("Impact_ShieldBlock", worldPos, {
			pitchMult = if broken then 1.15 else 1.0,
			volumeMult = if broken then 1.15 else 0.95,
			priority = if broken then 3 else 2,
		})
	elseif k == "T" then
		AudioManager.Play3D("Impact_ShieldBlock", worldPos, {
			volumeMult = 0.72,
			pitchMult = 1.10,
			priority = 1,
		})
	elseif k == "B" then
		local zType = if type(data.z) == "string" then data.z else "ZombieBasique"
		if zType == "ZombieBoss" then
			AudioManager.Play3D("Boss_Attack", worldPos, { attenuationCurve = "Boss80", priority = 4 })
		else
			local spec = AudioConfig.ResolveZombieSound(zType, "degats")
			if spec then
				local isTitan = isBossOrMiniBossZombie(zType)
				AudioManager.Play3D(spec.key, worldPos, {
					attenuationCurve = if isTitan then "Boss80" else "Plot60",
					priority = if isTitan then 4 else nil,
					cooldownKey = "ZBite:" .. zType,
					minIntervalSec = 0.16,
				})
			end
		end
	elseif k == "D" then
		local zType = if type(data.z) == "string" then data.z else "ZombieBasique"
		if zType == "ZombieBoss" then
			AudioManager.Play3D("Boss_Death", worldPos, { attenuationCurve = "Boss80", priority = 4 })
		else
			local spec = AudioConfig.ResolveZombieSound(zType, "mort")
			if spec then
				local isTitan = isBossOrMiniBossZombie(zType)
				AudioManager.Play3D(spec.key, worldPos, {
					attenuationCurve = if isTitan then "Boss80" else "Plot60",
					priority = if isTitan then 4 else nil,
					cooldownKey = "ZDeath:" .. zType,
					minIntervalSec = 0.14,
				})
			end
		end
	elseif k == "P" then
		AudioManager.Play3D("Plant_Death", worldPos, { priority = 3 })
	elseif k == "W" then
		local weedId = if type(data.sp) == "string" then data.sp else nil
		local rarity = if type(data.z) == "string" then data.z else nil
		AudioManager.PlayWeedScream(weedId, rarity, worldPos)
	end
end

--- Joue un événement zombie explicite (`ZombieSpawn`, `ZBossStomp`, etc.).
function AudioManager.PlayZombieEvent(eventName: string, zombieType: string, worldPos: Vector3)
	if not isInitialized or isDestroyed then
		return
	end
	if not isFiniteVector3(worldPos) then
		return
	end

	local ev = tostring(eventName or "")
	local zType = tostring(zombieType or "ZombieBasique")

	if ev == "ZBossStomp" or ev == "Stomp" or ev == "ZSlamDrill" or ev == "SlamDrill" then
		local soundKey = if zType == "ZombieTitanChantier" and AudioConfig.GetSound("Zombie_TitanChantierSlam")
			then "Zombie_TitanChantierSlam"
			else "Boss_Stomp"
		AudioManager.Play3D(soundKey, worldPos, {
			attenuationCurve = "Boss80",
			priority = 4,
			cooldownKey = if zType == "ZombieTitanChantier" then "ZTitanSlam" else "ZBossStomp",
		})
	elseif ev == "ZombieSpawn" or ev == "Spawn" then
		if isBossOrMiniBossZombie(zType) then
			AudioManager.Play3D("Boss_Arrival", worldPos, {
				attenuationCurve = "Boss80",
				priority = 4,
				cooldownKey = "BossArrival:" .. zType,
			})
		elseif zType == "ZombieTresor" then
			AudioManager.Play3D("Steal_Spawn", worldPos, {
				priority = 3,
				cooldownKey = "ZombieTresorSpawn",
			})
		else
			local spec = AudioConfig.ResolveZombieSound(zType, "apparition")
			if spec then
				AudioManager.Play3D(spec.key, worldPos, {
					cooldownKey = "ZSpawn:" .. getSpatialBucketKey(worldPos),
					minIntervalSec = 0.16,
				})
			end
		end
	elseif ev == "Attack" or ev == "Bite" or ev == "ZBite" then
		local spec = AudioConfig.ResolveZombieSound(zType, "degats")
		if spec then
			local isBoss = isBossOrMiniBossZombie(zType)
			AudioManager.Play3D(spec.key, worldPos, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				priority = if isBoss then 4 else nil,
				cooldownKey = "ZAttack:" .. zType,
				minIntervalSec = 0.16,
			})
		end
	elseif ev == "Special" or ev == "Glitch" or ev == "Summon" or ev == "capacite_speciale" or ev == "Ability" then
		local spec = AudioConfig.ResolveZombieSound(zType, "capacite_speciale")
		if spec then
			local isBoss = isBossOrMiniBossZombie(zType)
			AudioManager.Play3D(spec.key, worldPos, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				priority = if isBoss then 4 else nil,
				cooldownKey = "ZSpecial:" .. zType,
				minIntervalSec = 0.16,
			})
		end
	elseif ev == "Anticipate" or ev == "ZAnticipate" then
		local spec = AudioConfig.ResolveZombieSound(zType, "capacite_speciale")
		if spec then
			local isBoss = isBossOrMiniBossZombie(zType)
			AudioManager.Play3D(spec.key, worldPos, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				pitchMult = 0.88,
				volumeMult = 0.65,
				cooldownKey = "ZAnticipate:" .. zType,
				minIntervalSec = 0.28,
			})
		end
	elseif ev == "Victory" or ev == "ZVictory" then
		local spec = AudioConfig.ResolveZombieSound(zType, "degats")
		if spec then
			local isBoss = isBossOrMiniBossZombie(zType)
			AudioManager.Play3D(spec.key, worldPos, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				pitchMult = 1.08,
				priority = 3,
				cooldownKey = "ZVictory:" .. zType,
				minIntervalSec = 0.35,
			})
		end
	elseif ev == "Death" or ev == "ZDeath" then
		local spec = AudioConfig.ResolveZombieSound(zType, "mort")
		if spec then
			local isBoss = isBossOrMiniBossZombie(zType)
			AudioManager.Play3D(spec.key, worldPos, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				priority = if isBoss then 4 else nil,
				cooldownKey = "ZDeath:" .. zType,
				minIntervalSec = 0.14,
			})
		end
	end
end

--- Joue l'arrachage + le cri varié d'une mauvaise herbe en 3D (avec isolation `> 60` st).
function AudioManager.PlayWeedScream(weedId: string?, rarity: string?, worldPos: Vector3)
	if not isInitialized or isDestroyed then
		return
	end
	if not isFiniteVector3(worldPos) then
		return
	end

	local profile = if type(weedId) == "string" then AudioConfig.WeedProfiles[weedId] else nil
	local pullKey = if profile and profile.pullKey then profile.pullKey else "Weed_Pull"
	AudioManager.Play3D(pullKey, worldPos, {
		cooldownKey = "WeedPull:" .. getSpatialBucketKey(worldPos),
	})

	local screamSpec, pitchMult = AudioConfig.ResolveWeedSound(weedId, rarity)
	if screamSpec then
		AudioManager.Play3D(screamSpec.key, worldPos, {
			pitchMult = pitchMult,
			cooldownKey = "WeedScream:" .. tostring(weedId or rarity or "Base"),
		})
	end
end

--- Joue un événement global/parcelle issu de `VisualFX` ou d'un `Toast` serveur.
function AudioManager.PlayWorldEvent(kind: string, payload: { [string]: any }?)
	if not isInitialized or isDestroyed then
		return
	end
	local fxType = tostring(kind or "")
	local data = if type(payload) == "table" then payload else {}
	local pos: Vector3? = if isFiniteVector3(data.position)
		then data.position :: Vector3
		elseif isFiniteVector3(data.worldPos) then data.worldPos :: Vector3
		else nil

	if fxType == "CashPop" then
		AudioManager.Play2D("Orb_Collect", "SFX", { isOrbCombo = true, volumeMult = 0.78 })
	elseif fxType == "GoldenHarvest" then
		AudioManager.Play2D("UI_Reward", "SFX", { pitchMult = 1.06 })
	elseif fxType == "PlantPlaced" and pos then
		AudioManager.Play3D("Plant_Place", pos)
	elseif fxType == "PlantGrown" and pos then
		AudioManager.Play3D("Plant_Grow", pos)
	elseif fxType == "PlantWatered" and pos then
		AudioManager.Play3D("Plant_Water", pos)
	elseif fxType == "PlantFertilized" and pos then
		AudioManager.Play3D("Plant_Fertilize", pos)
	elseif fxType == "PlantUpgraded" and pos then
		AudioManager.Play3D("Plant_Fertilize", pos, { pitchMult = 1.14, priority = 3 })
	elseif fxType == "UprootPlant" and pos then
		AudioManager.Play3D("Plant_Uproot", pos)
	elseif fxType == "WaveStart" then
		AudioManager.Play2D("Wave_Start", "SFX")
	elseif fxType == "WaveCleared" then
		AudioManager.Play2D("Wave_Cleared", "SFX")
	elseif fxType == "HouseHit" then
		AudioManager.Play2D("House_Hit", "SFX")
		if type(data.zombieType) == "string" and pos then
			AudioManager.PlayZombieEvent("Victory", data.zombieType, pos)
		end
	elseif fxType == "GameOver" then
		AudioManager.Play2D("Game_Over", "SFX")
	elseif fxType == "WeedScream" and pos then
		local wId = if type(data.weedId) == "string" then data.weedId else nil
		local rar = if type(data.rarity) == "string" then data.rarity else nil
		AudioManager.PlayWeedScream(wId, rar, pos)
	elseif fxType == "ParcelUnlocked" or fxType == "LootCapsule" then
		AudioManager.Play2D("UI_CapsuleRare", "SFX")
	elseif fxType == "MutationAlert" or fxType == "WeatherAnnouncement" or fxType == "GlobalWeatherStart" then
		AudioManager.Play2D("Weather_Alert", "SFX")
	elseif fxType == "ShieldBlock" and pos then
		AudioManager.Play3D("Impact_ShieldBlock", pos, {
			pitchMult = if data.broken == true then 1.15 else 1.0,
		})
	elseif fxType == "ZombieSummon" and pos then
		AudioManager.Play3D("Zombie_Summon", pos)
	elseif fxType == "ZombieGlitch" and pos then
		AudioManager.Play3D("Zombie_Glitch", pos)
	elseif fxType == "BossShockwave" then
		local targetPos = if typeof(data.targetPosition) == "Vector3"
			then data.targetPosition :: Vector3
			elseif typeof(data.plantPosition) == "Vector3" then data.plantPosition :: Vector3
			else pos
		if targetPos then
			AudioManager.Play3D("Boss_Stun", targetPos, { attenuationCurve = "Boss80", priority = 4 })
		else
			AudioManager.Play2D("Boss_Stun", "SFX", { priority = 4 })
		end
	elseif fxType == "BossChestReady" then
		AudioManager.Play2D("UI_CapsuleRare", "SFX", { pitchMult = 1.04 })
	elseif fxType == "BossArrival" then
		AudioManager.Play2D("Boss_Arrival", "SFX", { priority = 4, cooldownKey = "BossArrival" })
	elseif fxType == "LabFusion" then
		AudioManager.Play2D("Lab_HybridBirth", "UI")
	elseif fxType == "GlobalWeatherEnd" then
		AudioManager.Play2D("UI_Tab", "SFX", { volumeMult = 0.7 })
	elseif fxType == "StealSpawned" or fxType == "StealPickedUp" then
		AudioManager.Play2D("Steal_Spawn", "SFX")
	elseif fxType == "StealIntercept" or fxType == "StealDropped" then
		AudioManager.Play2D("Steal_Intercept", "SFX")
	elseif fxType == "StealBlocked" or fxType == "StealShield" then
		if pos then
			AudioManager.Play3D("Impact_ShieldBlock", pos)
		else
			AudioManager.Play2D("Impact_ShieldBlock", "SFX")
		end
	elseif fxType == "StealDelivered" then
		AudioManager.Play2D("Steal_Success", "SFX")
	elseif fxType == "Toast" then
		local soundTag = if type(data.sound) == "string" then data.sound else nil
		if soundTag and soundTag ~= "" then
			AudioManager.PlayUI(soundTag)
			return
		end
		-- Repli sur préfixes d'erreur/récompense si le toast ne précise pas de tag (longueur UTF-8 dynamique)
		local msg = tostring(data.message or data.text or data.value or "")
		if
			string.sub(msg, 1, #"⚠️") == "⚠️"
			or string.sub(msg, 1, #"⚠") == "⚠"
			or string.sub(msg, 1, #"❌") == "❌"
			or string.sub(msg, 1, #"💸") == "💸"
		then
			AudioManager.PlayUI("Error")
		elseif string.sub(msg, 1, #"⭐") == "⭐" then
			AudioManager.PlayUI("Reward")
		end
	end
end

--- Pilote les ambiances 3D spatialisées (Hub, Parcelle, WeedZone, Arène, Cimetière, Météo) en fondu doux `0.8 s`.
function AudioManager.SetZoneAndWeather(
	zone: string,
	localWeatherId: string?,
	globalWeatherId: string?,
	isNearGraveyard: boolean?,
	zonePos: Vector3?
)
	if not isInitialized or isDestroyed then
		return
	end

	local zName = tostring(zone or "Hub")
	local targetZoneKey = "Amb_Hub"
	if zName == "WeedZone" then
		targetZoneKey = "Amb_WeedZone"
	elseif zName == "StealArena" or zName == "Arena" then
		targetZoneKey = "Amb_Arena"
	elseif zName == "Plot" or zName == "Garden" then
		targetZoneKey = "Amb_Plot"
	end

	local weatherId = if type(localWeatherId) == "string" and localWeatherId ~= ""
		then localWeatherId
		elseif type(globalWeatherId) == "string" and globalWeatherId ~= "" then globalWeatherId
		else ""

	local targetOverlayKey = ""
	if isNearGraveyard == true then
		targetOverlayKey = "Amb_Graveyard"
	elseif weatherId == "OrageCyberpunk" or weatherId == "BrainrotOverdrive" or weatherId == "EclipseBrainrot" then
		targetOverlayKey = "Amb_Storm"
	elseif
		weatherId == "PluieFrutigerAero"
		or weatherId == "PluieOrbes"
		or weatherId == "PluieCristal"
		or weatherId == "SprintZombie"
		or weatherId == "BrouillardViolet"
	then
		targetOverlayKey = "Amb_Rain"
	end

	local validZonePos: Vector3? = if zonePos ~= nil and isFiniteVector3(zonePos) then zonePos else nil
	if targetZoneKey ~= lastZoneKey or validZonePos ~= nil then
		lastZoneKey = targetZoneKey
		setAmbientLayer(ambientZoneLayer, targetZoneKey, validZonePos)
	end

	if targetOverlayKey ~= lastWeatherOverlayKey then
		lastWeatherOverlayKey = targetOverlayKey
		setAmbientLayer(ambientWeatherLayer, if targetOverlayKey ~= "" then targetOverlayKey else nil, nil)
	end
end

--- Applique un bloc de réglages joueur (`musicVolume`, `sfxVolume`, `uiVolume`, `muted`).
function AudioManager.ApplySettings(settings: PlayerSettings?)
	if type(settings) ~= "table" then
		return
	end
	if isFiniteNumber(settings.musicVolume) then
		musicVolume = math.clamp(settings.musicVolume :: number, 0, 1)
	end
	if isFiniteNumber(settings.sfxVolume) then
		sfxVolume = math.clamp(settings.sfxVolume :: number, 0, 1)
	end
	if isFiniteNumber(settings.uiVolume) then
		uiVolume = math.clamp(settings.uiVolume :: number, 0, 1)
	end
	if type(settings.muted) == "boolean" then
		isMuted = settings.muted
	end
	if isInitialized and not isDestroyed then
		refreshAllActiveVolumes()
	end
end

--- Règle le volume de la musique (`0..1`) en direct.
function AudioManager.SetMusicVolume(v: number)
	if not isFiniteNumber(v) then
		return
	end
	musicVolume = math.clamp(v, 0, 1)
	if isInitialized and not isDestroyed then
		refreshAllActiveVolumes()
	end
end

--- Règle le volume des effets sonores et ambiances (`0..1`) en direct.
function AudioManager.SetSfxVolume(v: number)
	if not isFiniteNumber(v) then
		return
	end
	sfxVolume = math.clamp(v, 0, 1)
	if isInitialized and not isDestroyed then
		refreshAllActiveVolumes()
	end
end

--- Règle le volume des sons d'interface (`0..1`) en direct.
function AudioManager.SetUiVolume(v: number)
	if not isFiniteNumber(v) then
		return
	end
	uiVolume = math.clamp(v, 0, 1)
	if isInitialized and not isDestroyed then
		refreshAllActiveVolumes()
	end
end

--- Coupe ou rétablit instantanément tout le son client.
function AudioManager.SetMuted(muted: boolean)
	isMuted = muted == true
	if isInitialized and not isDestroyed then
		refreshAllActiveVolumes()
	end
end

--- Retourne les métriques temps réel (voix actives, préchargement, volumes) pour diagnostics & QA.
function AudioManager.GetStats(): AudioManagerStats
	local active3D = 0
	for _, v3 in ipairs(voices3D) do
		syncVoicePlayingState(v3)
		if v3.isPlaying then
			active3D += 1
		end
	end

	local active2D = 0
	for _, v2 in ipairs(voices2D) do
		syncVoicePlayingState(v2)
		if v2.isPlaying then
			active2D += 1
		end
	end

	if #preloadPlayers > 0 then
		local liveReady = 0
		for _, p in ipairs(preloadPlayers) do
			if p.IsReady and p.TimeLength > 0 then
				liveReady += 1
			end
		end
		readyCount = math.max(readyCount, liveReady)
	end

	return {
		active3D = active3D,
		active2D = active2D,
		muted = isMuted,
		preloadedCount = preloadedCount,
		readyCount = readyCount,
		musicVolume = musicVolume,
		sfxVolume = sfxVolume,
		uiVolume = uiVolume,
	}
end

--- Détruit proprement tous les nœuds, connexions et tâches via `Trove`.
function AudioManager.Destroy()
	if isDestroyed and not moduleTrove then
		return
	end
	isDestroyed = true
	isInitialized = false

	for _, mSlot in ipairs(musicSlots) do
		cancelPendingReady(mSlot)
		mSlot.player:Stop()
	end
	for _, v2 in ipairs(voices2D) do
		cancelPendingReady(v2)
		v2.player:Stop()
	end
	for _, v3 in ipairs(voices3D) do
		cancelPendingReady(v3)
		v3.player:Stop()
	end
	if ambientZoneLayer then
		cancelPendingReady(ambientZoneLayer)
		ambientZoneLayer.player:Stop()
	end
	if ambientWeatherLayer then
		cancelPendingReady(ambientWeatherLayer)
		ambientWeatherLayer.player:Stop()
	end

	table.clear(musicSlots)
	table.clear(voices2D)
	table.clear(voices3D)
	table.clear(preloadPlayers)
	table.clear(lastPlayedByKey)
	ambientZoneLayer = nil
	ambientWeatherLayer = nil

	if moduleTrove then
		moduleTrove:Destroy()
		moduleTrove = nil
	end
end

return AudioManager
