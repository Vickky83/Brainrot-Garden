--!strict
--[[
	================================================================================
	ZombieAnimationController.luau — Lecteur Squelettique Blender 5.3 Slerp 60 FPS
	================================================================================
	NOTE : Module client commenté en français pour faciliter la lecture.

	Rôle du module :
	  1. Animer en temps réel à 60 FPS tous les zombies 3D riggés avec une vraie
	     Armature Blender 17 os (`Root` + 16 os de déformation : `Pelvis`, `Spine`,
	     `Chest`, `Neck`, `Head`, `Hat`, `UpperArm/LowerArm.L/R`, `Thigh/Shin/Foot.L/R`).
	  2. Convertir de façon 100 % exacte (indépendante du roll d'os) les poses
	     Model-Space de `src/shared/ZombieAnimationClips.luau` vers `Bone.Transform` :
	       Bone.Transform = CFrame.new(Q:VectorToObjectSpace(t_model)) * (Q:Inverse() * R_model * Q)
	     où `Q` est l'orientation de repos de l'os dans le repère du `RootPart`.
	  3. Piloter automatiquement `Walk` / `Run` / `Idle` selon la vitesse réelle du
	     zombie sur sa parcelle, et réagir aux événements combat `ZBite`, `ZHit`,
	     `ZDeath`, `ZBossStomp` reçus sur l'`UnreliableRemoteEvent` `PlantAnimAction`
	     (triple protection réseau <= 95 st + micro-batch 0.06 s).
	  4. Respecter strictement le Distance Culling unifié (`> 95` studs via `VFXConfig`)
	     et nettoyer toutes les connexions via `Trove` sans fuite mémoire.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ZombieAnimationController = {}

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local JuiceConfig = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local ZombieAnimationClips = (require :: any)(SharedFolder:WaitForChild("ZombieAnimationClips"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

local CULL_DISTANCE_STUDS: number = VFXConfig.CULL_OFF_DISTANCE_STUDS
local PLOT_SCAN_RADIUS_STUDS: number = VFXConfig.CULL_OFF_DISTANCE_STUDS + 25
local CROSSFADE_SEC = 0.12
local AXIS_UP = Vector3.new(0, 1, 0)
local AXIS_RIGHT = Vector3.new(0, 0, -1)
local AXIS_FWD = Vector3.new(-1, 0, 0)

local RUNNER_TYPES: { [string]: boolean } = {
	ZombieSprinter = true,
	ZombieMini = true,
	ZombieTresor = true,
	ZombieParkour = true,
	ZombieRoller = true,
}

export type ZombieRigHandle = {
	model: Model,
	rootPart: BasePart,
	zombieType: string,
	isRunner: boolean,
	bones: { [string]: Bone },
	restRot: { [string]: CFrame },
	restRotInv: { [string]: CFrame },
	seedPhase: number,
	lastPos: Vector3,
	smoothSpeed: number,
	locoTime: number,
	actionClip: string?,
	actionTime: number,
	actionDuration: number,
	actionHold: boolean,
	isDead: boolean,
	lastDustClock: number,
	-- Sursaut additif ZHit, pop de mort ZDeath, Gel (ralentissement) et boost/soin
	flinchTimer: number,
	flinchDuration: number,
	flinchSeed: number,
	deathPopTimer: number,
	deathPopDuration: number,
	buffReactTimer: number,
	buffReactDuration: number,
	isFrozen: boolean,
	lastLocalCF: { [string]: CFrame },
}

local trackedRigs: { [Model]: ZombieRigHandle } = {}
local rigConnections: { [Model]: { RBXScriptConnection } } = {}
local destroyingHooked: { [Model]: boolean } = {}
local lastBossStompByModel: { [Model]: number } = {}

local function cleanupZombieRig(model: Model)
	local conns = rigConnections[model]
	if conns then
		for _, c in ipairs(conns) do
			c:Disconnect()
		end
		rigConnections[model] = nil
	end
	trackedRigs[model] = nil
	destroyingHooked[model] = nil
	lastBossStompByModel[model] = nil
end
local controllerTrove: any = nil
local localPlayerRef: Player? = nil
local vfxManagerRef: any = nil
local scanAccumulator = 0
local lastAnimatedCount = 0
local lastCulledCount = 0

-- ============================================================================
-- PRÉ-CALCUL DES POSES MODEL-SPACE & UTILITAIRES MATHÉMATIQUES -> BONE.TRANSFORM
-- ============================================================================

type PrecomputedTrack = {
	poses: { CFrame },
	hasTranslation: boolean,
}

local function buildModelRotation(pitch: number, yaw: number, roll: number): CFrame
	-- Ordre identique au script Blender animate_zombies_v1.py : Rot(U, yaw) * Rot(R, pitch) * Rot(F, roll)
	return CFrame.fromAxisAngle(AXIS_UP, yaw)
		* CFrame.fromAxisAngle(AXIS_RIGHT, pitch)
		* CFrame.fromAxisAngle(AXIS_FWD, roll)
end

local PRECOMPUTED_CLIPS: { [any]: { [string]: PrecomputedTrack } } = {}

local function buildPrecomputedTracks(clip: any): { [string]: PrecomputedTrack }
	local existing = PRECOMPUTED_CLIPS[clip]
	if existing then
		return existing
	end
	local result: { [string]: PrecomputedTrack } = {}
	if type(clip) == "table" and type(clip.tracks) == "table" then
		for bname, track in pairs(clip.tracks) do
			if type(track) == "table" then
				local poses: { CFrame } = table.create(#track)
				local hasTrans = false
				for i, s in ipairs(track) do
					local fx = s[4] or 0
					local uy = s[5] or 0
					local rz = s[6] or 0
					local rot = buildModelRotation(s[1] or 0, s[2] or 0, s[3] or 0)
					if fx ~= 0 or uy ~= 0 or rz ~= 0 then
						hasTrans = true
						-- En repère Roblox zombie : Avant = -X, Haut = +Y, Droite = -Z
						poses[i] = CFrame.new(-fx, uy, -rz) * rot
					else
						poses[i] = rot
					end
				end
				result[bname] = {
					poses = poses,
					hasTranslation = hasTrans,
				}
			end
		end
	end
	PRECOMPUTED_CLIPS[clip] = result
	return result
end

-- Pré-calcule toutes les rotations et translations des keyframes au chargement du module
for _, clipDef in pairs(ZombieAnimationClips.CLIPS) do
	buildPrecomputedTracks(clipDef)
end

local function sampleTrackCFrame(track: PrecomputedTrack?, u: number, isLoop: boolean): (CFrame, boolean)
	if not track then
		return CFrame.identity, false
	end
	local poses = track.poses
	local n = #poses
	if n == 0 then
		return CFrame.identity, false
	elseif n == 1 then
		return poses[1], track.hasTranslation
	end

	local idx0: number
	local idx1: number
	local alpha: number
	if isLoop then
		local f = (u % 1) * n
		local i0 = math.floor(f)
		alpha = f - i0
		idx0 = (i0 % n) + 1
		idx1 = ((i0 + 1) % n) + 1
	else
		local clamped = math.clamp(u, 0, 1)
		local f = clamped * (n - 1)
		local i0 = math.floor(f)
		alpha = f - i0
		idx0 = math.clamp(i0 + 1, 1, n)
		idx1 = math.clamp(i0 + 2, 1, n)
	end

	if alpha <= 0.0001 then
		return poses[idx0], track.hasTranslation
	elseif alpha >= 0.9999 then
		return poses[idx1], track.hasTranslation
	end
	return poses[idx0]:Lerp(poses[idx1], alpha), track.hasTranslation
end

local function computeBoneTransformFromPose(
	handle: ZombieRigHandle,
	boneName: string,
	basePose: CFrame,
	hasBaseTrans: boolean,
	dp: number,
	dy: number,
	dr: number,
	dfx: number,
	duy: number,
	drz: number
): CFrame
	local q = handle.restRot[boneName]
	local qInv = handle.restRotInv[boneName]
	if not q or not qInv then
		return CFrame.identity
	end
	local rModel = basePose.Rotation
	if dp ~= 0 or dy ~= 0 or dr ~= 0 then
		rModel = rModel * buildModelRotation(dp, dy, dr)
	end
	local rLocal = qInv * rModel * q
	if hasBaseTrans or dfx ~= 0 or duy ~= 0 or drz ~= 0 then
		local tModel = basePose.Position
		if dfx ~= 0 or duy ~= 0 or drz ~= 0 then
			tModel += Vector3.new(-dfx, duy, -drz)
		end
		local tLocal = q:VectorToObjectSpace(tModel)
		return CFrame.new(tLocal) * rLocal
	end
	return rLocal
end

-- ============================================================================
-- ENREGISTREMENT DES ZOMBIES RIGGÉS (ARMATURE 17 OS)
-- ============================================================================

function ZombieAnimationController.RegisterZombieModel(model: Model, isFreshSpawn: boolean?): ZombieRigHandle?
	if not model or not model.Parent then
		return nil
	end
	if trackedRigs[model] then
		return trackedRigs[model]
	end

	local rootPart = model.PrimaryPart or model:FindFirstChild("RootPart") or model:FindFirstChild("Root")
	if not rootPart or not rootPart:IsA("BasePart") then
		return nil
	end

	-- Collecte les 16 os de déformation présents dans l'Armature du modèle
	local bones: { [string]: Bone } = {}
	local boneCount = 0
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("Bone") and desc.Name ~= "Root" then
			bones[desc.Name] = desc
			boneCount += 1
		end
	end
	if boneCount == 0 then
		return nil
	end

	-- Remet temporairement Transform à l'identité pour capturer l'orientation exacte de repos Q
	for _, bone in pairs(bones) do
		bone.Transform = CFrame.identity
	end

	local rootCF = rootPart.CFrame
	local restRot: { [string]: CFrame } = {}
	local restRotInv: { [string]: CFrame } = {}
	local lastLocalCF: { [string]: CFrame } = {}
	for bname, bone in pairs(bones) do
		local rel = rootCF:ToObjectSpace(bone.WorldCFrame)
		local q = rel.Rotation
		restRot[bname] = q
		restRotInv[bname] = q:Inverse()
		lastLocalCF[bname] = CFrame.identity
	end

	local zType = tostring(model:GetAttribute("ZombieType") or model.Name or "ZombieBasique")
	local pos = rootPart.Position
	local handle: ZombieRigHandle = {
		model = model,
		rootPart = rootPart,
		zombieType = zType,
		isRunner = RUNNER_TYPES[zType] == true,
		bones = bones,
		restRot = restRot,
		restRotInv = restRotInv,
		seedPhase = math.abs(pos.X * 0.61 + pos.Z * 1.37) % 1.0,
		lastPos = pos,
		smoothSpeed = 0,
		locoTime = 0,
		actionClip = nil,
		actionTime = 0,
		actionDuration = 0.5,
		actionHold = false,
		isDead = model:GetAttribute("IsDead") == true,
		lastDustClock = 0,
		flinchTimer = 0,
		flinchDuration = 0.18,
		flinchSeed = 0,
		deathPopTimer = 0,
		deathPopDuration = 0.22,
		buffReactTimer = 0,
		buffReactDuration = 0.34,
		isFrozen = model:GetAttribute("IsFrozen") == true,
		lastLocalCF = lastLocalCF,
	}

	if rigConnections[model] then
		for _, c in ipairs(rigConnections[model]) do
			c:Disconnect()
		end
		rigConnections[model] = nil
	end

	local healAttrConn = model:GetAttributeChangedSignal("HealCastTick"):Connect(function()
		ZombieAnimationController.TriggerAction(model, "ZHealCast")
	end)
	local frozenAttrConn = model:GetAttributeChangedSignal("IsFrozen"):Connect(function()
		handle.isFrozen = model:GetAttribute("IsFrozen") == true
	end)
	local buffAttrConn = model:GetAttributeChangedSignal("BuffReactTick"):Connect(function()
		handle.buffReactDuration = 0.34
		handle.buffReactTimer = 0.34
	end)

	trackedRigs[model] = handle
	local connsList: { RBXScriptConnection } = { healAttrConn, frozenAttrConn, buffAttrConn }
	rigConnections[model] = connsList
	destroyingHooked[model] = true
	local destroyingConn = model.Destroying:Connect(function()
		cleanupZombieRig(model)
	end)
	table.insert(connsList, destroyingConn)

	-- Déclenche l'animation R3 d'apparition (l'audio ZombieSpawn/Boss_Arrival est géré en propriétaire unique par VFXManager)
	if isFreshSpawn == true and not handle.isDead then
		ZombieAnimationController.TriggerAction(model, "ZSpawn")
	end

	return handle
end

local SHARED_ZOMBIE_CLIP_FALLBACKS: { [string]: { alt: string, fallback: string } } = {
	ZSpawn = { alt = "Spawn", fallback = "Idle" },
	Spawn = { alt = "ZSpawn", fallback = "Idle" },
	ZAnticipate = { alt = "Anticipate", fallback = "Idle" },
	Anticipate = { alt = "ZAnticipate", fallback = "Idle" },
	ZReact = { alt = "React", fallback = "ZSpecialCast" },
	React = { alt = "ZReact", fallback = "ZSpecialCast" },
	ZVictory = { alt = "ZReact", fallback = "ZSpecialCast" },
	Victory = { alt = "ZReact", fallback = "ZSpecialCast" },
	ZHealCast = { alt = "HealCast", fallback = "Bite" },
	HealCast = { alt = "ZHealCast", fallback = "Bite" },
	ZLobThrow = { alt = "LobThrow", fallback = "Bite" },
	LobThrow = { alt = "ZLobThrow", fallback = "Bite" },
	ZPoleVault = { alt = "PoleVault", fallback = "Run" },
	PoleVault = { alt = "ZPoleVault", fallback = "Run" },
	ZRamCharge = { alt = "RamCharge", fallback = "Run" },
	RamCharge = { alt = "ZRamCharge", fallback = "Run" },
	ZSlamDrill = { alt = "SlamDrill", fallback = "BossStomp" },
	SlamDrill = { alt = "ZSlamDrill", fallback = "BossStomp" },
	ZSpecialCast = { alt = "SpecialCast", fallback = "Bite" },
	SpecialCast = { alt = "ZSpecialCast", fallback = "Bite" },
}

local function resolveZombieClipName(requestedClip: string): (string, any?)
	local direct = ZombieAnimationClips.CLIPS[requestedClip]
	if direct then
		return requestedClip, direct
	end
	local meta = SHARED_ZOMBIE_CLIP_FALLBACKS[requestedClip]
	if meta then
		local altClip = ZombieAnimationClips.CLIPS[meta.alt]
		if altClip then
			return meta.alt, altClip
		end
		local fbClip = ZombieAnimationClips.CLIPS[meta.fallback] or ZombieAnimationClips.CLIPS.Bite
		if fbClip then
			return if ZombieAnimationClips.CLIPS[meta.fallback] then meta.fallback else "Bite", fbClip
		end
	end
	return requestedClip, nil
end

function ZombieAnimationController.TriggerAction(model: Model, clipName: string)
	if not model or not model.Parent then
		return
	end
	local handle = trackedRigs[model] or ZombieAnimationController.RegisterZombieModel(model)
	if not handle then
		return
	end
	local resolvedName, clip = resolveZombieClipName(clipName)
	if not clip then
		return
	end
	-- Ne jamais écraser une animation de mort déjà lancée
	if handle.isDead and resolvedName ~= "Death" then
		return
	end
	-- Évite un double déclenchement simultané PlantAnimAction + CombatVFXBatch ("ZAB") sur le même tick
	if
		SHARED_ZOMBIE_CLIP_FALLBACKS[clipName] ~= nil
		and handle.actionClip == resolvedName
		and handle.actionTime < 0.08
	then
		return
	end
	handle.actionClip = resolvedName
	handle.actionTime = 0
	handle.actionDuration = clip.duration
	handle.actionHold = clip.hold == true
	if resolvedName == "Hit" then
		-- Déclenche un sursaut additif immédiat même si une salve touche en rafale
		handle.flinchDuration = 0.18
		handle.flinchTimer = 0.18
		handle.flinchSeed += 1
	elseif resolvedName == "Death" then
		handle.isDead = true
		handle.deathPopDuration = 0.22
		handle.deathPopTimer = 0.22
	end
end

-- ============================================================================
-- SCAN DES PARCELLES & BOUCLE RENDERSTEPPED 60 FPS (DISTANCE CULLING > 95 ST)
-- ============================================================================

local function getCameraOrPlayerPos(): Vector3
	local cam = Workspace.CurrentCamera
	if cam then
		return cam.CFrame.Position
	end
	if localPlayerRef and localPlayerRef.Character then
		local hrp = localPlayerRef.Character:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") then
			return hrp.Position
		end
	end
	return Vector3.zero
end

local function scanNearbyZombies(refPos: Vector3)
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	local plotsFolder = if gameWorld then gameWorld:FindFirstChild("Plots") else nil
	if not plotsFolder then
		return
	end

	for _, plotModel in ipairs(plotsFolder:GetChildren()) do
		local zombiesFolder = plotModel:FindFirstChild("Zombies")
		if zombiesFolder then
			local originPart = plotModel:FindFirstChild("OriginPart")
			local near = true
			if originPart and originPart:IsA("BasePart") then
				near = (originPart.Position - refPos).Magnitude <= PLOT_SCAN_RADIUS_STUDS
			end
			if near then
				for _, child in ipairs(zombiesFolder:GetChildren()) do
					if child:IsA("Model") and not trackedRigs[child] then
						ZombieAnimationController.RegisterZombieModel(child)
					end
				end
			end
		end
	end
end

local function stepZombieRig(handle: ZombieRigHandle, dt: number, profile: any)
	local curPos = handle.rootPart.Position
	local moved = (curPos - handle.lastPos).Magnitude
	handle.lastPos = curPos
	local instSpeed = if dt > 0.0001 then (moved / dt) else 0
	handle.smoothSpeed = handle.smoothSpeed + (instSpeed - handle.smoothSpeed) * math.min(1, dt * 10)

	-- Poussière de course périodique (~0.28 s) sur les zombies rapides (filtrée "Eleve" + <= 90 st dans VFXManager)
	if handle.isRunner and not handle.isDead and handle.smoothSpeed > 3.8 then
		if vfxManagerRef and typeof(vfxManagerRef.PlaySprintDust) == "function" then
			local now = os.clock()
			if (now - handle.lastDustClock) >= 0.28 then
				handle.lastDustClock = now
				local footY = math.max(1.12, curPos.Y - math.max(0.4, handle.rootPart.Size.Y * 0.42))
				vfxManagerRef.PlaySprintDust(Vector3.new(curPos.X, footY, curPos.Z))
			end
		end
	end

	-- Détermine le clip de locomotion actif (Idle / Walk / Run) avec ralentissement Gel
	local locoName = "Idle"
	local locoRate = 1.0
	if handle.smoothSpeed > 0.35 then
		if handle.isRunner then
			locoName = "Run"
			locoRate = math.clamp(handle.smoothSpeed / 6.0, 0.75, 1.75)
		else
			locoName = "Walk"
			locoRate = math.clamp(handle.smoothSpeed / 3.2, 0.65, 1.65)
		end
	end
	if handle.isFrozen then
		locoRate *= 0.48
	end
	local locoClip = ZombieAnimationClips.CLIPS[locoName] or ZombieAnimationClips.CLIPS.Walk
	handle.locoTime = (handle.locoTime + dt * locoRate) % math.max(0.1, locoClip.duration)
	local locoU = ((handle.locoTime / math.max(0.1, locoClip.duration)) + handle.seedPhase) % 1.0

	-- Vérifie si un clip d'action (Bite / Hit / Death / BossStomp) prime
	local activeClip = locoClip
	local activeU = locoU
	local isLoop = true
	if handle.actionClip then
		local aClip = ZombieAnimationClips.CLIPS[handle.actionClip]
		if aClip then
			handle.actionTime += dt
			if handle.actionTime >= handle.actionDuration then
				if handle.actionHold then
					activeClip = aClip
					activeU = 1.0
					isLoop = false
				else
					handle.actionClip = nil
				end
			else
				activeClip = aClip
				activeU = handle.actionTime / math.max(0.05, handle.actionDuration)
				isLoop = false
			end
		else
			handle.actionClip = nil
		end
	end

	-- Mise à jour des minuteurs additifs (sursaut ZHit + pop initial ZDeath)
	local flinchAmp = 0
	if handle.flinchTimer > 0 then
		handle.flinchTimer = math.max(0, handle.flinchTimer - dt)
		local elapsed = handle.flinchDuration - handle.flinchTimer
		local decay = math.exp(-elapsed * 14)
			* math.clamp(handle.flinchTimer / math.max(0.01, handle.flinchDuration), 0, 1)
		flinchAmp = (tonumber(profile.zombieFlinchIntensity) or 0) * decay
	end
	local flinchSide = if (handle.flinchSeed % 2) == 1 then 1 else -1

	local deathPopAmp = 0
	if handle.deathPopTimer > 0 then
		handle.deathPopTimer = math.max(0, handle.deathPopTimer - dt)
		local uPop = 1 - (handle.deathPopTimer / math.max(0.01, handle.deathPopDuration))
		local popArc = math.sin(math.min(1, uPop * 1.35) * math.pi) * (1 - uPop * 0.35)
		deathPopAmp = (tonumber(profile.zombieDeathPopScale) or 0) * math.max(0, popArc)
	end

	local buffAmp = 0
	if handle.buffReactTimer > 0 then
		handle.buffReactTimer = math.max(0, handle.buffReactTimer - dt)
		local uBuff = 1 - (handle.buffReactTimer / math.max(0.01, handle.buffReactDuration))
		buffAmp = math.max(0, math.sin(uBuff * math.pi))
	end

	local chillShiver = if handle.isFrozen and not handle.isDead
		then math.sin(os.clock() * 34 + handle.seedPhase * 12) * 0.045
		else 0

	local isBossStomp = (handle.actionClip == "BossStomp")
	local stompBoost = if isBossStomp
		then math.clamp(((tonumber(profile.zombieFlinchIntensity) or 0.25) - 0.25) * 0.85, 0, 1.35)
		else 0

	local blendAlpha = math.clamp(dt / CROSSFADE_SEC, 0.15, 1.0)
	local preTracks = PRECOMPUTED_CLIPS[activeClip] or buildPrecomputedTracks(activeClip)
	local hasFlinch = flinchAmp > 0.001
	local hasDeathPop = deathPopAmp > 0.001
	local hasStomp = stompBoost > 0.001
	local hasFrozen = handle.isFrozen and not handle.isDead
	local hasBuff = buffAmp > 0.001
	local hasAnyAdditive = hasFlinch or hasDeathPop or hasStomp or hasFrozen or hasBuff
	local stompWindup = if hasStomp and activeU < 0.38 then math.sin((activeU / 0.38) * math.pi) else 0
	local stompSlam = if hasStomp
			and activeU >= 0.42
			and activeU <= 0.72
		then math.sin(((activeU - 0.42) / 0.30) * math.pi)
		else 0

	for bname, bone in pairs(handle.bones) do
		local basePose, hasBaseTrans = sampleTrackCFrame(preTracks[bname], activeU, isLoop)
		local dp, dy, dr, dfx, duy, drz = 0, 0, 0, 0, 0, 0

		if hasAnyAdditive then
			-- Sursaut additif ZHit sur Pelvis, Spine, Head/Hat (visible même en rafale rapide)
			if hasFlinch then
				if bname == "Pelvis" then
					dp += 0.16 * flinchAmp
					dr += flinchSide * 0.09 * flinchAmp
					dfx -= 0.24 * flinchAmp
					duy += 0.26 * flinchAmp
				elseif bname == "Spine" then
					dp += 0.20 * flinchAmp
					dy += flinchSide * 0.10 * flinchAmp
				elseif bname == "Head" or bname == "Hat" then
					dp += 0.28 * flinchAmp
					dy += flinchSide * 0.14 * flinchAmp
					dr -= flinchSide * 0.12 * flinchAmp
				end
			end

			-- Pop initial sur ZDeath avant la chute finale
			if hasDeathPop then
				if bname == "Pelvis" then
					duy += 0.34 * deathPopAmp
					dfx -= 0.18 * deathPopAmp
					dp += 0.16 * deathPopAmp
				elseif bname == "Head" or bname == "Hat" then
					dp += 0.22 * deathPopAmp
				end
			end

			-- Accentuation du windup et de l'écrasement sur ZBossStomp (B / N5)
			if hasStomp then
				if stompWindup > 0 then
					if bname == "Pelvis" then
						duy += 0.22 * stompBoost * stompWindup
					elseif bname == "UpperArm.L" or bname == "UpperArm.R" then
						dp += 0.20 * stompBoost * stompWindup
					end
				elseif stompSlam > 0 then
					if bname == "Pelvis" then
						duy -= 0.24 * stompBoost * stompSlam
					elseif bname == "Chest" or bname == "Spine" then
						dp -= 0.18 * stompBoost * stompSlam
					end
				end
			end

			-- Ralentissement Gel : posture frigorifiée + frisson haute fréquence
			if hasFrozen then
				if bname == "Spine" then
					dp += 0.14
					dy += chillShiver
				elseif bname == "Chest" then
					dp += 0.18
					dr += chillShiver * 0.8
				elseif bname == "Head" then
					dp += 0.12
					dy -= chillShiver * 1.2
				elseif bname == "UpperArm.L" then
					dp += 0.22
					dr -= 0.16 + chillShiver
				elseif bname == "UpperArm.R" then
					dp += 0.22
					dr += 0.16 + chillShiver
				end
			end

			-- Réaction Soin / Boost (Infirmier ou Tambour) : rebond fier du torse et des bras
			if hasBuff then
				if bname == "Pelvis" then
					duy += 0.22 * buffAmp
				elseif bname == "Chest" then
					dp -= 0.20 * buffAmp
				elseif bname == "UpperArm.L" or bname == "UpperArm.R" then
					dp += 0.30 * buffAmp
				end
			end
		end

		local targetCF = computeBoneTransformFromPose(handle, bname, basePose, hasBaseTrans, dp, dy, dr, dfx, duy, drz)
		local prevCF = handle.lastLocalCF[bname] or CFrame.identity
		-- Réactivité immédiate sur flinch pour ne pas gommer le sursaut initial
		local effectiveAlpha = if flinchAmp > 0.08 then math.max(blendAlpha, 0.72) else blendAlpha
		local finalCF = prevCF:Lerp(targetCF, effectiveAlpha)
		handle.lastLocalCF[bname] = finalCF
		bone.Transform = finalCF
	end
end

-- Propriétaire unique de l'audio de stomp Boss (dédupliqué >= 0.5 s par modèle ; ZBite/ZHit/ZDeath restent gérés par VFXManager)
local function playBossStompAudioDeduped(model: Model)
	local now = os.clock()
	local lastAt = lastBossStompByModel[model] or 0
	if (now - lastAt) < 0.5 then
		return
	end
	lastBossStompByModel[model] = now
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	local worldPos = if root then root.Position else model:GetPivot().Position
	AudioManager.PlayZombieEvent("ZBossStomp", "ZombieBoss", worldPos)
end

local function handleRemoteEventPayload(payload: any, legacyAction: any)
	-- Format micro-batch { { m = model, a = "ZBite"|"ZHit"|"ZDeath"|"ZBossStomp", c = 1 }, ... }
	if type(payload) == "table" then
		for _, item in ipairs(payload) do
			if type(item) == "table" and typeof(item.m) == "Instance" and item.m:IsA("Model") then
				local a = tostring(item.a or "")
				if a == "ZBite" then
					ZombieAnimationController.TriggerAction(item.m, "Bite")
				elseif a == "ZHit" then
					ZombieAnimationController.TriggerAction(item.m, "Hit")
				elseif a == "ZDeath" then
					ZombieAnimationController.TriggerAction(item.m, "Death")
				elseif a == "ZBossStomp" then
					ZombieAnimationController.TriggerAction(item.m, "BossStomp")
					playBossStompAudioDeduped(item.m)
				elseif a == "ZHealCast" or a == "HealCast" then
					ZombieAnimationController.TriggerAction(item.m, "ZHealCast")
				elseif a == "ZLobThrow" or a == "LobThrow" then
					ZombieAnimationController.TriggerAction(item.m, "ZLobThrow")
				elseif a == "ZPoleVault" or a == "PoleVault" then
					ZombieAnimationController.TriggerAction(item.m, "ZPoleVault")
				elseif a == "ZRamCharge" or a == "RamCharge" then
					ZombieAnimationController.TriggerAction(item.m, "ZRamCharge")
				elseif a == "ZSlamDrill" or a == "SlamDrill" then
					ZombieAnimationController.TriggerAction(item.m, "ZSlamDrill")
				elseif a == "ZSpecialCast" or a == "SpecialCast" then
					ZombieAnimationController.TriggerAction(item.m, "ZSpecialCast")
				elseif a == "ZSpawn" or a == "Spawn" then
					ZombieAnimationController.TriggerAction(item.m, "ZSpawn")
				elseif a == "ZAnticipate" or a == "Anticipate" then
					ZombieAnimationController.TriggerAction(item.m, "ZAnticipate")
				elseif a == "ZReact" or a == "React" or a == "ZVictory" or a == "Victory" then
					ZombieAnimationController.TriggerAction(item.m, "ZReact")
				end
			end
		end
	elseif typeof(payload) == "Instance" and payload:IsA("Model") and type(legacyAction) == "string" then
		if legacyAction == "ZBite" or legacyAction == "Bite" then
			ZombieAnimationController.TriggerAction(payload, "Bite")
		elseif legacyAction == "ZHit" or legacyAction == "Hit" then
			ZombieAnimationController.TriggerAction(payload, "Hit")
		elseif legacyAction == "ZDeath" or legacyAction == "Death" then
			ZombieAnimationController.TriggerAction(payload, "Death")
		elseif legacyAction == "ZBossStomp" or legacyAction == "BossStomp" then
			ZombieAnimationController.TriggerAction(payload, "BossStomp")
			playBossStompAudioDeduped(payload)
		elseif legacyAction == "ZHealCast" or legacyAction == "HealCast" then
			ZombieAnimationController.TriggerAction(payload, "ZHealCast")
		elseif legacyAction == "ZLobThrow" or legacyAction == "LobThrow" then
			ZombieAnimationController.TriggerAction(payload, "ZLobThrow")
		elseif legacyAction == "ZPoleVault" or legacyAction == "PoleVault" then
			ZombieAnimationController.TriggerAction(payload, "ZPoleVault")
		elseif legacyAction == "ZRamCharge" or legacyAction == "RamCharge" then
			ZombieAnimationController.TriggerAction(payload, "ZRamCharge")
		elseif legacyAction == "ZSlamDrill" or legacyAction == "SlamDrill" then
			ZombieAnimationController.TriggerAction(payload, "ZSlamDrill")
		elseif legacyAction == "ZSpecialCast" or legacyAction == "SpecialCast" then
			ZombieAnimationController.TriggerAction(payload, "ZSpecialCast")
		elseif legacyAction == "ZSpawn" or legacyAction == "Spawn" then
			ZombieAnimationController.TriggerAction(payload, "ZSpawn")
		elseif legacyAction == "ZAnticipate" or legacyAction == "Anticipate" then
			ZombieAnimationController.TriggerAction(payload, "ZAnticipate")
		elseif
			legacyAction == "ZReact"
			or legacyAction == "React"
			or legacyAction == "ZVictory"
			or legacyAction == "Victory"
		then
			ZombieAnimationController.TriggerAction(payload, "ZReact")
		end
	end
end

function ZombieAnimationController.GetStats(): { animated: number, culled: number, tracked: number }
	local total = 0
	for _ in pairs(trackedRigs) do
		total += 1
	end
	return {
		animated = lastAnimatedCount,
		culled = lastCulledCount,
		tracked = total,
	}
end

function ZombieAnimationController.Init(options: { LocalPlayer: Player?, VFXManager: any? }?)
	if controllerTrove then
		return
	end
	controllerTrove = Trove.new()
	localPlayerRef = if options and options.LocalPlayer then options.LocalPlayer else Players.LocalPlayer
	vfxManagerRef = if options then options.VFXManager else nil

	-- Écoute l'UnreliableRemoteEvent partagé PlantAnimAction (triple protection réseau déjà active)
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
		local animRemote = if remotes then remotes:WaitForChild("PlantAnimAction", 10) else nil
		if animRemote and animRemote:IsA("BaseRemoteEvent") and controllerTrove then
			controllerTrove:Connect((animRemote :: any).OnClientEvent, handleRemoteEventPayload)
		end
	end)

	-- Détecte immédiatement les nouveaux zombies ajoutés dans les dossiers Zombies des parcelles
	local function hookPlot(plotModel: Instance)
		local zFolder = plotModel:FindFirstChild("Zombies")
		if zFolder and controllerTrove then
			for _, child in ipairs(zFolder:GetChildren()) do
				if child:IsA("Model") then
					ZombieAnimationController.RegisterZombieModel(child)
				end
			end
			controllerTrove:Connect(zFolder.ChildAdded, function(child: Instance)
				if child:IsA("Model") then
					task.defer(function()
						if child.Parent then
							ZombieAnimationController.RegisterZombieModel(child, true)
						end
					end)
				end
			end)
		end
	end

	task.spawn(function()
		local gw = Workspace:WaitForChild("GameWorld", 10)
		local plots = if gw then gw:WaitForChild("Plots", 10) else nil
		if plots and controllerTrove then
			for _, p in ipairs(plots:GetChildren()) do
				hookPlot(p)
			end
			controllerTrove:Connect(plots.ChildAdded, hookPlot)
		end
	end)

	-- Boucle Slerp 60 FPS avec Distance Culling strict (> 95 st)
	controllerTrove:Connect(RunService.RenderStepped, function(dt: number)
		local clampedDt = math.min(dt, 0.05)
		local refPos = getCameraOrPlayerPos()

		scanAccumulator += clampedDt
		if scanAccumulator >= 0.65 then
			scanAccumulator = 0
			scanNearbyZombies(refPos)
		end

		-- Lecture unique du profil Juice par frame RenderStepped (évite table.clone par zombie à 60 FPS)
		local profile = JuiceConfig.GetProfile()
		local animCount = 0
		local cullCount = 0
		for model, handle in pairs(trackedRigs) do
			if not model.Parent or not handle.rootPart.Parent then
				cleanupZombieRig(model)
			else
				local dist = (handle.rootPart.Position - refPos).Magnitude
				if dist <= CULL_DISTANCE_STUDS then
					animCount += 1
					stepZombieRig(handle, clampedDt, profile)
				else
					cullCount += 1
				end
			end
		end
		lastAnimatedCount = animCount
		lastCulledCount = cullCount
	end)
end

function ZombieAnimationController.Destroy()
	if controllerTrove then
		controllerTrove:Destroy()
		controllerTrove = nil
	end
	for model in pairs(table.clone(rigConnections)) do
		cleanupZombieRig(model)
	end
	vfxManagerRef = nil
	table.clear(trackedRigs)
	table.clear(rigConnections)
	table.clear(destroyingHooked)
	table.clear(lastBossStompByModel)
end

return ZombieAnimationController
