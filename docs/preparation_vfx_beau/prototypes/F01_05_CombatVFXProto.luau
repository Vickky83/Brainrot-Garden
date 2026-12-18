--!strict
--[[
	================================================================================
	F01_05_CombatVFXProto.luau — Prototype Client Isolé (Familles F01–F05)
	================================================================================
	NOTE : Prototype strictement autonome pour la phase de préparation isolée M2.
	Ne modifie aucun fichier de `src/` et n'interagit pas avec `Jardin1212`.

	Démontre proprement :
	  - Le cycle de vie `Trove` sans fuite mémoire (`Cleanup`, `ResetToCalm`, purge
	    automatique sur `Destroying` des modèles zombies et ancres éphémères).
	  - Les budgets mobiles `800×360` stricts (`Eleve: 120 VFX / 28 Billboards`,
	    `Leger: 60 VFX / 14 Billboards`, `particleCountMult = 0.48`, `0` shake Léger).
	  - L'assignation systématique de `.Texture` + `.FlipbookLayout` sur chaque
	    `ParticleEmitter` et `.Texture` (`TR_*`) sur chaque `Beam` (0 carré blanc).
	  - La différenciation complète `Candidate A` vs `Candidate B` sur `F01`–`F05`,
	    incluant les refontes `_v2` / `_v3` (`Toxique`, `OignonPleureur`,
	    `Rafflesia`, `Lotus`, `Piment`, `MaisPopcorn` 4 tirs, `DioneeCroqueuse`
	    `emitCount = 1` horizontal, `IC_CritStarBadge` / `IC_ShieldBreak` / `IC_CashSpark`,
	    et `F05` télégraphe Titan + `BossArrivalBeam` + 3 étoiles stun).
	================================================================================
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local F01_05_VFXProfiles = require(script.Parent:WaitForChild("F01_05_VFXProfiles"))

export type CandidateId = F01_05_VFXProfiles.CandidateId
export type QualityId = F01_05_VFXProfiles.QualityId
export type F03HitKind = "H" | "Crit" | "S" | "ChefMetal" | "Miroir" | "Fumee"

-- Pattern Trove autonome (compatible avec `src/shared/Trove.luau`, zéro couplage runtime)
type ProtoTrove = {
	_items: { { kind: string, obj: any } },
	AddInstance: (self: ProtoTrove, inst: Instance) -> Instance,
	AddThread: (self: ProtoTrove, threadObj: thread) -> thread,
	Connect: (self: ProtoTrove, signal: RBXScriptSignal, fn: (...any) -> ()) -> RBXScriptConnection,
	Clean: (self: ProtoTrove) -> (),
}

local ProtoTroveImpl = {}
ProtoTroveImpl.__index = ProtoTroveImpl

local function createProtoTrove(): ProtoTrove
	local self = setmetatable({
		_items = {},
	}, ProtoTroveImpl)
	return (self :: any) :: ProtoTrove
end

function ProtoTroveImpl:AddInstance(inst: Instance): Instance
	table.insert(self._items, { kind = "Instance", obj = inst })
	return inst
end

function ProtoTroveImpl:AddThread(threadObj: thread): thread
	table.insert(self._items, { kind = "Thread", obj = threadObj })
	return threadObj
end

function ProtoTroveImpl:Connect(signal: RBXScriptSignal, fn: (...any) -> ()): RBXScriptConnection
	local conn = signal:Connect(fn)
	table.insert(self._items, { kind = "Connection", obj = conn })
	return conn
end

function ProtoTroveImpl:Clean()
	for i = #self._items, 1, -1 do
		local entry = self._items[i]
		if entry.kind == "Instance" and entry.obj then
			local inst = entry.obj :: Instance
			if inst.Parent then
				inst:Destroy()
			end
		elseif entry.kind == "Connection" and entry.obj then
			(entry.obj :: RBXScriptConnection):Disconnect()
		elseif entry.kind == "Thread" and entry.obj then
			local th = entry.obj :: thread
			if th ~= coroutine.running() then
				pcall(task.cancel, th)
			end
		end
	end
	table.clear(self._items)
end

type BurstOptions = {
	orientation: Enum.ParticleOrientation?,
	spreadAngle: Vector2?,
	acceleration: Vector3?,
	transparencyStart: number?,
	speedMin: number?,
	speedMax: number?,
	sizeEnd: number?,
	overrideCount: number?,
	drag: number?,
	lightEmission: number?,
	rotSpeed: NumberRange?,
	emissionDirection: Enum.NormalId?,
}

type BillboardOptions = {
	iconKey: string?,
	rotateIconFromDeg: number?,
	isPriority: boolean?,
	durationSec: number?,
}

export type ProtoHandle = {
	SetQuality: (quality: QualityId) -> (),
	SetCandidate: (candidate: CandidateId) -> (),
	PlayF01NormalShot: (muzzlePos: Vector3, hitPos: Vector3, speciesId: string) -> (),
	PlayF02Special: (subcaseId: string, originPos: Vector3, targetPos: Vector3?) -> (),
	PlayF03ZombieHit: (worldPos: Vector3, zombieModel: Model?, kind: F03HitKind, broken: boolean?) -> (),
	PlayF04ZombieDeath: (worldPos: Vector3, zombieType: string) -> (),
	PlayF05BossEvent: (
		eventKind: "Arrival" | "Shockwave" | "Death" | "TitanAnticipate" | "TitanSlam",
		bossPos: Vector3,
		targetPos: Vector3?
	) -> (),
	GetActiveVFXCount: () -> number,
	GetActiveBillboardCount: () -> number,
	ResetToCalm: () -> (),
	Destroy: () -> (),
}

local F01_05_CombatVFXProto = {}

local PROTO_ROOT_NAME = "__ProtoVFX_F01_05"

local function resolveTexturePath(textureKey: string): string
	local meta = F01_05_VFXProfiles.GetTextureMeta(textureKey)
	if meta and type(meta.path) == "string" and meta.path ~= "" then
		return meta.path
	end
	local fallback = F01_05_VFXProfiles.GetTextureMeta("SP_ShardDiamond")
	if fallback then
		return fallback.path
	end
	return "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png"
end

local function isGrid4x4Flipbook(textureKey: string): boolean
	return string.sub(textureKey, 1, 3) == "FB_" or string.find(textureKey, "_4x4", 1, true) ~= nil
end

local function createProtoController(): ProtoHandle
	local rootTrove = createProtoTrove()
	local currentQuality: QualityId = "Eleve"
	local currentCandidate: CandidateId = "B"
	local activeAnchors: { Instance } = {}
	local activeBillboards: { Instance } = {}
	local activeTimers: { thread } = {}
	local flashThreads: { [Model]: thread } = {}
	local flashOriginals: { [Model]: { [Instance]: Color3 } } = {}
	local flashDestroyConns: { [Model]: RBXScriptConnection } = {}
	local maisShotCounts: { [string]: number } = {}

	local function ensureProtoRoot(): Folder
		local existing = Workspace:FindFirstChild(PROTO_ROOT_NAME)
		if existing and existing:IsA("Folder") then
			return existing
		end
		local folder = Instance.new("Folder")
		folder.Name = PROTO_ROOT_NAME
		folder.Parent = Workspace
		rootTrove:AddInstance(folder)
		return folder
	end

	local function trackTimer(dur: number, fn: () -> ()): thread
		local th: thread
		th = task.delay(dur, function()
			local idx = table.find(activeTimers, th)
			if idx then
				table.remove(activeTimers, idx)
			end
			fn()
		end)
		table.insert(activeTimers, th)
		return th
	end

	local function getRefPosition(): Vector3?
		local lp = Players.LocalPlayer
		if lp and lp.Character then
			local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") then
				return hrp.Position
			end
		end
		local cam = Workspace.CurrentCamera
		if cam then
			return cam.CFrame.Position
		end
		return nil
	end

	local function isWithinCullDistance(worldPos: Vector3): boolean
		local ref = getRefPosition()
		if not ref then
			return true
		end
		return (worldPos - ref).Magnitude <= F01_05_VFXProfiles.NETWORK_AND_CULL.CULL_DISTANCE_STUDS
	end

	local function pruneDestroyed(list: { Instance })
		for i = #list, 1, -1 do
			if not list[i].Parent then
				table.remove(list, i)
			end
		end
	end

	-- Plafond strict Charte : jamais au-delà de 120 (Eleve) / 60 (Leger)
	local function tryAcquireVFXSlot(_isPriority: boolean): boolean
		pruneDestroyed(activeAnchors)
		local budget = F01_05_VFXProfiles.GetBudget(currentQuality)
		if #activeAnchors >= budget.maxConcurrentVFX then
			return false
		end
		return true
	end

	-- Les ancres éphémères sont parentées au dossier du rootTrove et gérées par Debris
	-- (évite toute accumulation dans rootTrove._items ; ResetToCalm détruit le dossier).
	local function createAnchor(name: string, pos: Vector3, lifetimeSec: number): (Part, Attachment)
		local part = Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = 1
		part.Size = Vector3.new(0.15, 0.15, 0.15)
		part.CFrame = CFrame.new(pos)
		part.Parent = ensureProtoRoot()

		local att = Instance.new("Attachment")
		att.Name = "ProtoVFXAtt"
		att.Parent = part

		table.insert(activeAnchors, part)
		Debris:AddItem(part, lifetimeSec)
		return part, att
	end

	local function spawnRing(pos: Vector3, color: Color3, startDia: number, endDia: number, dur: number, trans: number)
		local ring = Instance.new("Part")
		ring.Name = "ProtoShockRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = color
		ring.Transparency = math.clamp(trans, 0.1, 0.9)
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Size = Vector3.new(0.08, startDia, startDia)
		ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = ensureProtoRoot()
		table.insert(activeAnchors, ring)

		TweenService:Create(ring, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.06, endDia, endDia),
			Transparency = 1,
		}):Play()
		Debris:AddItem(ring, dur + 0.05)
	end

	local function spawnHexPetalRing(pos: Vector3, primaryCol: Color3, secondaryCol: Color3, dia: number, dur: number)
		local anchor, _ = createAnchor("ProtoLotusHexRing", pos, dur + 0.06)
		local radius = dia * 0.5
		for i = 0, 5 do
			local angle = (i / 6) * math.pi * 2
			local seg = Instance.new("Part")
			seg.Name = "LotusPetal_" .. tostring(i)
			seg.Material = Enum.Material.Neon
			seg.Color = if i % 2 == 0 then primaryCol else secondaryCol
			seg.Transparency = 0.58
			seg.Anchored = true
			seg.CanCollide = false
			seg.CanQuery = false
			seg.CanTouch = false
			seg.CastShadow = false
			seg.Size = Vector3.new(radius * 0.95, 0.06, 0.22)
			local offset = Vector3.new(math.cos(angle) * radius * 0.85, 0.03, math.sin(angle) * radius * 0.85)
			seg.CFrame = CFrame.new(pos + offset) * CFrame.Angles(0, -angle + math.pi * 0.5, 0)
			seg.Parent = anchor

			TweenService:Create(seg, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Transparency = 1,
				Size = Vector3.new(radius * 1.15, 0.04, 0.14),
			}):Play()
		end
	end

	local function spawnCoreFlash(pos: Vector3, color: Color3, startSz: number, endSz: number, dur: number)
		local core = Instance.new("Part")
		core.Name = "ProtoCoreFlash"
		core.Shape = Enum.PartType.Ball
		core.Material = Enum.Material.Neon
		core.Color = color
		core.Transparency = 0.08
		core.Anchored = true
		core.CanCollide = false
		core.CanQuery = false
		core.CanTouch = false
		core.CastShadow = false
		core.Size = Vector3.new(startSz, startSz, startSz)
		core.CFrame = CFrame.new(pos)
		core.Parent = ensureProtoRoot()
		table.insert(activeAnchors, core)

		TweenService:Create(core, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(endSz, endSz, endSz),
			Transparency = 1,
		}):Play()
		Debris:AddItem(core, dur + 0.05)
	end

	local function spawnStunStars(targetPos: Vector3, dur: number, color: Color3)
		local anchor, _ = createAnchor("ProtoStunStars", targetPos + Vector3.new(0, 2.2, 0), dur + 0.06)
		for i = 0, 2 do
			local ang = (i / 3) * math.pi * 2
			local star = Instance.new("Part")
			star.Name = "StunStar_" .. tostring(i)
			star.Material = Enum.Material.Neon
			star.Color = color
			star.Transparency = 0.12
			star.Anchored = true
			star.CanCollide = false
			star.CanQuery = false
			star.CanTouch = false
			star.CastShadow = false
			star.Size = Vector3.new(0.24, 0.24, 0.24)
			star.CFrame = CFrame.new(targetPos + Vector3.new(math.cos(ang) * 0.65, 2.2, math.sin(ang) * 0.65))
				* CFrame.Angles(0.5, ang, 0.5)
			star.Parent = anchor
			TweenService:Create(star, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
				Transparency = 0.85,
				CFrame = CFrame.new(
					targetPos
						+ Vector3.new(math.cos(ang + math.pi * 2) * 0.65, 2.35, math.sin(ang + math.pi * 2) * 0.65)
				) * CFrame.Angles(0.5, ang + math.pi * 2, 0.5),
			}):Play()
		end
	end

	local function emitBurst(
		att: Attachment,
		textureKey: string,
		coreCol: Color3,
		primCol: Color3,
		baseCount: number,
		baseSize: number,
		lifeMin: number,
		lifeMax: number,
		opts: BurstOptions?
	)
		local budget = F01_05_VFXProfiles.GetBudget(currentQuality)
		local count = if opts and opts.overrideCount
			then opts.overrideCount
			else math.max(1, math.ceil(baseCount * budget.particleCountMult))
		local sz = baseSize * budget.particleSizeMult
		local szEnd = if opts and opts.sizeEnd then opts.sizeEnd * budget.particleSizeMult else 0.04

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = textureKey
		emitter.Texture = resolveTexturePath(textureKey)
		if isGrid4x4Flipbook(textureKey) then
			emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			emitter.FlipbookFramerate = NumberRange.new(if currentQuality == "Leger" then 24 else 30)
		else
			emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.None
		end

		emitter.Color = ColorSequence.new(coreCol, primCol)
		emitter.Size = NumberSequence.new(sz, szEnd)
		local tStart = if opts and opts.transparencyStart then opts.transparencyStart else 0.08
		emitter.Transparency = NumberSequence.new(tStart, 1)
		emitter.Lifetime = NumberRange.new(lifeMin, lifeMax)
		emitter.Speed = NumberRange.new(
			if opts and opts.speedMin then opts.speedMin else 3.5,
			if opts and opts.speedMax then opts.speedMax else 8.0
		)
		emitter.SpreadAngle = if opts and opts.spreadAngle then opts.spreadAngle else Vector2.new(90, 90)
		emitter.Drag = if opts and opts.drag then opts.drag else 4
		emitter.LightEmission = if opts and opts.lightEmission then opts.lightEmission else 0.85
		if opts and opts.orientation then
			emitter.Orientation = opts.orientation
		end
		if opts and opts.acceleration then
			emitter.Acceleration = opts.acceleration
		end
		if opts and opts.rotSpeed then
			emitter.RotSpeed = opts.rotSpeed
		end
		if opts and opts.emissionDirection then
			emitter.EmissionDirection = opts.emissionDirection
		end
		emitter.Enabled = false
		emitter.Parent = att
		emitter:Emit(count)
	end

	local function spawnBillboardTag(
		pos: Vector3,
		text: string,
		color: Color3,
		optsOrPriority: boolean | BillboardOptions?
	)
		local opts: BillboardOptions = if type(optsOrPriority) == "table"
			then optsOrPriority
			else { isPriority = optsOrPriority == true }
		local isPriority = opts.isPriority == true
		local dur = opts.durationSec or 0.72

		pruneDestroyed(activeBillboards)
		local budget = F01_05_VFXProfiles.GetBudget(currentQuality)
		if #activeBillboards >= budget.maxActiveBillboards then
			if not isPriority then
				return
			end
			local oldest = table.remove(activeBillboards, 1)
			if oldest and oldest.Parent then
				oldest:Destroy()
			end
		end

		local anchor, _ = createAnchor("ProtoBillboardAnchor", pos, dur)
		local bb = Instance.new("BillboardGui")
		bb.Name = "ProtoPopup"
		bb.AlwaysOnTop = true
		bb.MaxDistance = F01_05_VFXProfiles.NETWORK_AND_CULL.CULL_DISTANCE_STUDS
		bb.Size = UDim2.fromOffset(165, 42)
		bb.Parent = anchor

		local container = Instance.new("Frame")
		container.BackgroundTransparency = 1
		container.Size = UDim2.fromScale(1, 1)
		container.Parent = bb

		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 0.45
		uiScale.Parent = container

		if opts.iconKey then
			local iconPx = if currentQuality == "Leger" then 18 else 22
			local img = Instance.new("ImageLabel")
			img.Name = "BadgeIcon"
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromOffset(iconPx, iconPx)
			img.Position = UDim2.new(0, 8, 0.5, -iconPx * 0.5)
			img.ScaleType = Enum.ScaleType.Fit
			img.Image = resolveTexturePath(opts.iconKey)
			img.Rotation = opts.rotateIconFromDeg or 0
			img.Parent = container
			if opts.rotateIconFromDeg and opts.rotateIconFromDeg ~= 0 then
				TweenService
					:Create(img, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 })
					:Play()
			end
		end

		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = if opts.iconKey then UDim2.new(1, -34, 1, 0) else UDim2.fromScale(1, 1)
		lbl.Position = if opts.iconKey then UDim2.fromOffset(32, 0) else UDim2.fromOffset(0, 0)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 18
		lbl.TextColor3 = color
		lbl.TextStrokeTransparency = 0.15
		lbl.Text = text
		lbl.Parent = container

		local popIn = TweenService:Create(
			uiScale,
			TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = if isPriority and currentCandidate == "B" then 1.32 else 1.25 }
		)
		popIn:Play()
		popIn.Completed:Once(function()
			if uiScale.Parent then
				TweenService
					:Create(
						uiScale,
						TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Scale = 1.0 }
					)
					:Play()
			end
		end)

		table.insert(activeBillboards, anchor)
	end

	local function flashZombieSurfaceAppearance(zombieModel: Model, kind: F03HitKind)
		local tintKey = if kind == "Crit" then "Crit" elseif kind == "S" or kind == "Miroir" then "Shield" else "Normal"
		local tint = F01_05_VFXProfiles.IMPACT_TINT_COLORS[tintKey]
		local alpha = F01_05_VFXProfiles.NETWORK_AND_CULL.HIT_FLASH_ALPHA
		local dur = F01_05_VFXProfiles.NETWORK_AND_CULL.HIT_FLASH_DURATION_SEC

		local prevThread = flashThreads[zombieModel]
		if prevThread and prevThread ~= coroutine.running() then
			pcall(task.cancel, prevThread)
			local prevIdx = table.find(activeTimers, prevThread)
			if prevIdx then
				table.remove(activeTimers, prevIdx)
			end
		end

		local origMap = flashOriginals[zombieModel]
		if not origMap then
			origMap = {}
			flashOriginals[zombieModel] = origMap
		end

		if not flashDestroyConns[zombieModel] then
			flashDestroyConns[zombieModel] = zombieModel.Destroying:Once(function()
				local th = flashThreads[zombieModel]
				if th and th ~= coroutine.running() then
					pcall(task.cancel, th)
				end
				flashThreads[zombieModel] = nil
				flashOriginals[zombieModel] = nil
				flashDestroyConns[zombieModel] = nil
			end)
		end

		-- Règle stricte Charte : 0 Highlight, jamais de lerp vers blanc (1,1,1)
		for _, desc in ipairs(zombieModel:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Transparency < 0.9 and desc.Name ~= "Root" and desc.Name ~= "RootPart" then
				local sa = desc:FindFirstChildWhichIsA("SurfaceAppearance")
				if sa then
					if not origMap[sa] then
						origMap[sa] = sa.Color
					end
					sa.Color = origMap[sa]:Lerp(tint, alpha)
				else
					if not origMap[desc] then
						origMap[desc] = desc.Color
					end
					desc.Color = origMap[desc]:Lerp(tint, alpha)
				end
			end
		end

		local newThread = trackTimer(dur, function()
			local saved = flashOriginals[zombieModel]
			if saved then
				for inst, col in pairs(saved) do
					if inst.Parent and (inst:IsA("SurfaceAppearance") or inst:IsA("BasePart")) then
						(inst :: any).Color = col
					end
				end
			end
			flashOriginals[zombieModel] = nil
			flashThreads[zombieModel] = nil
			local conn = flashDestroyConns[zombieModel]
			if conn and conn.Connected then
				conn:Disconnect()
			end
			flashDestroyConns[zombieModel] = nil
		end)
		flashThreads[zombieModel] = newThread
	end

	-- F01 — Tir normal de plante (0 ShockRing sur "H", 0 shake, 0 Highlight, 0 carré blanc)
	local function playF01NormalShot(muzzlePos: Vector3, hitPos: Vector3, speciesId: string)
		if not isWithinCullDistance(muzzlePos) or not tryAcquireVFXSlot(false) then
			return
		end
		local palette = F01_05_VFXProfiles.UNIFIED_SPECIES_COLORS[speciesId]
			or F01_05_VFXProfiles.UNIFIED_SPECIES_COLORS.PistoSigma

		spawnCoreFlash(muzzlePos, palette.core, 0.34, 1.15, 0.12)
		local _, mAtt = createAnchor("ProtoF01_Muzzle", muzzlePos, 0.22)
		local muzzleCount = if currentCandidate == "B" then 2 else 1
		emitBurst(mAtt, "FB_MuzzleStar_4x4", palette.core, palette.primary, muzzleCount, 0.72, 0.11, 0.15)
		emitBurst(
			mAtt,
			"SP_ShardDiamond",
			palette.core,
			palette.primary,
			if currentCandidate == "B" then 3 else 2,
			0.28,
			0.09,
			0.15,
			{
				orientation = Enum.ParticleOrientation.VelocityParallel,
				spreadAngle = Vector2.new(22, 22),
				speedMin = 5.5,
				speedMax = 9.5,
				sizeEnd = 0,
			}
		)

		if isWithinCullDistance(hitPos) and tryAcquireVFXSlot(false) then
			spawnCoreFlash(hitPos, palette.core, 0.44, 1.50, 0.16)
			local _, hAtt = createAnchor("ProtoF01_Impact", hitPos, 0.32)
			if currentCandidate == "B" then
				emitBurst(hAtt, "SP_ShockStarburst", palette.core, palette.primary, 1, 1.0, 0.10, 0.13, {
					speedMin = 0,
					speedMax = 0.2,
					sizeEnd = 1.45,
					rotSpeed = NumberRange.new(-180, 180),
				})
			end
			emitBurst(hAtt, "FB_PeaPop_4x4", palette.core, palette.primary, 2, 1.05, 0.18, 0.28, { sizeEnd = 1.85 })
			emitBurst(
				hAtt,
				"SP_ShardDiamond",
				palette.core,
				palette.primary,
				if currentCandidate == "B" then 4 else 2,
				0.28,
				0.12,
				0.24,
				{
					orientation = Enum.ParticleOrientation.VelocityParallel,
					spreadAngle = Vector2.new(135, 135),
					drag = 4.5,
					sizeEnd = 0,
				}
			)
		end
	end

	-- F02 — Tir spécial / explosif / zone (14 sous-cas + sous-profils dédiés OignonPleureur & BioToxique)
	local function playF02Special(subcaseId: string, originPos: Vector3, targetPos: Vector3?)
		local dst = targetPos or originPos
		if not isWithinCullDistance(dst) then
			return
		end
		local sub = F01_05_VFXProfiles.ResolveF02Subcase(subcaseId)
		local isPriority = (sub.id == "Feu" or sub.id == "Sonic" or sub.id == "Popcorn" or sub.id == "MaisPopcorn")
		if not tryAcquireVFXSlot(isPriority) then
			return
		end

		-- MaisPopcorn (_v2) : rythme 4 tirs (tirs 1..3 charge dorée -> tir 4 grain 1.25x + stun 1.5s)
		if sub.id == "MaisPopcorn" then
			local key = string.format("%d_%d", math.round(originPos.X), math.round(originPos.Z))
			local shotIdx = ((maisShotCounts[key] or 0) % 4) + 1
			maisShotCounts[key] = shotIdx
			if shotIdx < 4 then
				spawnCoreFlash(originPos, sub.primaryColor, 0.30 + shotIdx * 0.10, 0.95 + shotIdx * 0.15, 0.14)
				local _, cAtt = createAnchor("ProtoF02_MaisCharge", dst, 0.28)
				emitBurst(cAtt, "FB_PeaPop_4x4", sub.coreColor, sub.primaryColor, 2, 0.85, 0.16, 0.24)
				spawnBillboardTag(
					originPos + Vector3.new(0, 1.8, 0),
					string.format("CHARGE %d/3", shotIdx),
					sub.primaryColor,
					false
				)
				return
			end
		end

		-- DioneeCroqueuse (_v2) : SP_ChompBiteArc contient déjà mâchoire sup+inf -> emitCount = 1 strict !
		if sub.id == "DioneeCroqueuse" then
			local bitePos = originPos + Vector3.new(1.2, 0.4, 0)
			local biteAnchor, bAtt = createAnchor("ProtoF02_DioneeChomp", bitePos, 0.36)
			local squashPart = Instance.new("Part")
			squashPart.Name = "ChompSquashProxy"
			squashPart.Anchored = true
			squashPart.CanCollide = false
			squashPart.CanQuery = false
			squashPart.CanTouch = false
			squashPart.Transparency = 0.25
			squashPart.Material = Enum.Material.Neon
			squashPart.Color = sub.primaryColor
			squashPart.Size = Vector3.new(1.65, 1.65, 0.18)
			squashPart.CFrame = CFrame.new(bitePos)
			squashPart.Parent = biteAnchor
			TweenService:Create(squashPart, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Size = Vector3.new(1.45, 0.32, 0.18),
				Transparency = 1,
			}):Play()

			emitBurst(bAtt, "SP_ChompBiteArc", sub.coreColor, sub.primaryColor, 1, 1.65, 0.14, 0.18, {
				overrideCount = 1,
				speedMin = 0,
				speedMax = 0.1,
				spreadAngle = Vector2.new(0, 0),
				sizeEnd = 0.85,
			})
			if currentCandidate == "B" then
				emitBurst(
					bAtt,
					"SP_ShockStarburst",
					sub.coreColor,
					sub.secondaryColor or sub.primaryColor,
					1,
					1.0,
					0.10,
					0.14
				)
				emitBurst(
					bAtt,
					"SP_ShardDiamond",
					sub.coreColor,
					sub.secondaryColor or sub.primaryColor,
					4,
					0.36,
					0.14,
					0.24,
					{
						orientation = Enum.ParticleOrientation.VelocityParallel,
						sizeEnd = 0,
					}
				)
			else
				emitBurst(bAtt, "FB_PeaPop_4x4", sub.coreColor, sub.primaryColor, 4, 0.95, 0.16, 0.26)
			end
			spawnBillboardTag(
				originPos + Vector3.new(0, 2.1, 0),
				"MASTICATION 4.5s",
				sub.secondaryColor or sub.primaryColor,
				{
					isPriority = false,
					durationSec = 0.95,
				}
			)
			return
		end

		spawnCoreFlash(dst, sub.coreColor, 0.55, if sub.id == "MaisPopcorn" then 2.25 else 1.85, 0.18)

		if sub.allowGroundRing and sub.groundRingMaxRadius > 0 then
			local groundPos = Vector3.new(dst.X, math.max(1.06, dst.Y - 0.85), dst.Z)
			if sub.id == "Lotus" and currentCandidate == "B" then
				spawnHexPetalRing(
					groundPos,
					sub.primaryColor,
					sub.secondaryColor or sub.coreColor,
					sub.groundRingMaxRadius,
					sub.impactDurationSec
				)
				spawnBillboardTag(dst + Vector3.new(0, 2.0, 0), "+20% ZONE", sub.primaryColor, false)
			else
				spawnRing(
					groundPos,
					sub.primaryColor,
					0.8,
					sub.groundRingMaxRadius,
					sub.impactDurationSec,
					sub.groundTransparency
				)
			end
			if sub.id == "Feu" and currentCandidate == "B" then
				spawnRing(
					groundPos + Vector3.new(0, 0.04, 0),
					sub.coreColor,
					0.6,
					sub.groundRingMaxRadius * 0.72,
					0.28,
					0.24
				)
			elseif sub.id == "Piment" and currentCandidate == "B" then
				local offsets = {
					Vector3.new(6, 0, 0),
					Vector3.new(-6, 0, 0),
					Vector3.new(0, 0, 6),
					Vector3.new(0, 0, -6),
				}
				for _, off in ipairs(offsets) do
					spawnRing(groundPos + off, sub.primaryColor, 0.6, 3.6, 0.34, 0.64)
				end
			elseif (sub.id == "Toxique" or sub.id == "Rafflesia") and currentCandidate == "B" then
				spawnRing(
					groundPos + Vector3.new(0, 0.02, 0),
					sub.secondaryColor or sub.primaryColor,
					0.6,
					sub.groundRingMaxRadius * 0.78,
					0.32,
					0.58
				)
				spawnBillboardTag(
					dst + Vector3.new(0, 1.9, 0),
					"ANTI-SOIN 4.0s",
					sub.secondaryColor or sub.primaryColor,
					false
				)
			end
		end

		if
			(sub.id == "Aimant" or sub.id == "Cristal" or sub.id == "BambouSniper" or sub.id == "Sonic")
			and (dst - originPos).Magnitude > 0.3
		then
			local beamKey = sub.trailKey or "TR_BeamTexture"
			local laneOffsets = if sub.id == "Sonic" and currentCandidate == "B"
				then { Vector3.new(0, 0, -6), Vector3.zero, Vector3.new(0, 0, 6) }
				else { Vector3.zero }
			for laneIdx, laneOff in ipairs(laneOffsets) do
				local _, a0 = createAnchor("ProtoF02_BeamSrc_" .. tostring(laneIdx), originPos + laneOff * 0.2, 0.28)
				local _, a1 = createAnchor("ProtoF02_BeamDst_" .. tostring(laneIdx), dst + laneOff, 0.28)
				local beam = Instance.new("Beam")
				beam.Name = "ProtoF02Beam"
				beam.Texture = resolveTexturePath(beamKey)
				beam.TextureMode = Enum.TextureMode.Wrap
				beam.TextureSpeed = if sub.id == "Aimant" and currentCandidate == "B" then -4.0 else 3.5
				beam.Attachment0 = a0
				beam.Attachment1 = a1
				beam.FaceCamera = true
				beam.LightEmission = 0.88
				beam.Color = ColorSequence.new(sub.coreColor, sub.primaryColor)
				if sub.id == "Aimant" and currentCandidate == "B" then
					beam.CurveSize0 = 1.4
					beam.CurveSize1 = -1.4
				elseif sub.id == "Sonic" and currentCandidate == "B" then
					beam.CurveSize0 = 2.8
				end
				beam.Width0 = if sub.id == "BambouSniper" then 0.16 else 0.26
				beam.Width1 = if sub.id == "BambouSniper" then 0.06 else 0.18
				beam.Parent = a0
				TweenService:Create(
					beam,
					TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Width0 = 0.01, Width1 = 0.01 }
				):Play()
			end
		end

		local _, att = createAnchor("ProtoF02_" .. sub.id, dst, sub.returnToCalmSec + 0.05)
		local emitBase = if currentCandidate == "B" then 4 else 3
		local tStart = if sub.id == "Toxique" or sub.id == "Rafflesia" then 0.45 else 0.08
		emitBurst(att, sub.flipbookKey, sub.coreColor, sub.primaryColor, emitBase, 0.90, 0.18, sub.impactDurationSec, {
			transparencyStart = tStart,
			spreadAngle = if sub.id == "Rafflesia" then Vector2.new(28, 28) else Vector2.new(90, 90),
		})

		if sub.id == "OignonPleureur" then
			emitBurst(
				att,
				"SP_WaterDroplet_Clean",
				sub.coreColor,
				sub.secondaryColor or sub.primaryColor,
				5,
				0.36,
				0.22,
				0.36,
				{
					acceleration = Vector3.new(0, -11, 0),
					sizeEnd = 0.10,
				}
			)
		elseif sub.id == "Lotus" and currentCandidate == "B" then
			emitBurst(
				att,
				"SP_PrismaticGlint",
				sub.coreColor,
				sub.secondaryColor or sub.primaryColor,
				3,
				0.65,
				0.24,
				0.42,
				{
					speedMin = 0.8,
					speedMax = 1.6,
					acceleration = Vector3.new(0, 1.5, 0),
					sizeEnd = 0,
				}
			)
		elseif sub.id == "Cristal" and currentCandidate == "B" then
			emitBurst(
				att,
				"SP_PrismaticGlint",
				sub.coreColor,
				sub.secondaryColor or sub.primaryColor,
				2,
				0.72,
				0.18,
				0.28,
				{
					sizeEnd = 0,
				}
			)
			emitBurst(att, "SP_CrystalFacet_Prism", sub.coreColor, sub.primaryColor, 3, 0.38, 0.18, 0.30, {
				orientation = Enum.ParticleOrientation.VelocityParallel,
				sizeEnd = 0,
			})
		elseif sub.id == "MaisPopcorn" then
			if currentCandidate == "B" then
				emitBurst(
					att,
					"SP_ShockStarburst",
					sub.coreColor,
					sub.primaryColor,
					1,
					1.35,
					0.10,
					0.14,
					{ sizeEnd = 1.9 }
				)
			end
			spawnStunStars(dst, sub.stunDurationSec or 1.5, sub.primaryColor)
		elseif sub.id == "BambouSniper" and currentCandidate == "B" then
			emitBurst(att, "SP_ShardDiamond", sub.coreColor, sub.primaryColor, 4, 0.34, 0.12, 0.22, {
				orientation = Enum.ParticleOrientation.VelocityParallel,
				spreadAngle = Vector2.new(18, 18),
				sizeEnd = 0,
			})
		end
	end

	-- F03 — Zombie touché ("H", "Crit", "S", "ChefMetal", "Miroir", "Fumee")
	local function playF03ZombieHit(worldPos: Vector3, zombieModel: Model?, kind: F03HitKind, broken: boolean?)
		if not isWithinCullDistance(worldPos) then
			return
		end
		local isPriority = (kind == "Crit") or (kind == "S" and broken == true)
		if not tryAcquireVFXSlot(isPriority) then
			return
		end
		if zombieModel and zombieModel.Parent then
			flashZombieSurfaceAppearance(zombieModel, kind)
		end

		local tintKey = if kind == "Crit" then "Crit" elseif kind == "S" or kind == "Miroir" then "Shield" else "Normal"
		local col = F01_05_VFXProfiles.IMPACT_TINT_COLORS[tintKey]
		spawnCoreFlash(worldPos, Color3.fromRGB(255, 245, 220), 0.42, if kind == "Crit" then 2.1 else 1.35, 0.16)

		-- Règle stricte Charte : 0 ShockRing sur tir normal "H"
		if kind == "Crit" or kind == "S" then
			local groundPos = Vector3.new(worldPos.X, math.max(1.06, worldPos.Y - 0.85), worldPos.Z)
			spawnRing(groundPos, col, 0.7, if broken then 4.8 else 3.2, 0.30, 0.25)
		end

		local _, att = createAnchor("ProtoF03_" .. kind, worldPos, 0.36)
		if kind == "S" and broken == true and currentCandidate == "B" then
			emitBurst(att, "FB_IceCristalShatter_4x4", Color3.new(1, 1, 1), col, 3, 1.1, 0.18, 0.30)
			emitBurst(att, "SP_CrystalFacet_White", Color3.new(1, 1, 1), col, 8, 0.36, 0.18, 0.34, {
				orientation = Enum.ParticleOrientation.VelocityParallel,
				spreadAngle = Vector2.new(115, 115),
				sizeEnd = 0,
			})
		elseif kind == "Miroir" and currentCandidate == "B" then
			emitBurst(
				att,
				"SP_PrismaticGlint",
				Color3.new(1, 1, 1),
				Color3.fromRGB(164, 244, 255),
				3,
				0.55,
				0.16,
				0.26,
				{
					sizeEnd = 0,
				}
			)
		elseif kind == "Fumee" and currentCandidate == "B" then
			emitBurst(
				att,
				"FB_AcidToxicBubble_4x4",
				Color3.fromRGB(220, 210, 245),
				Color3.fromRGB(168, 150, 210),
				3,
				0.85,
				0.18,
				0.28,
				{
					transparencyStart = 0.56,
				}
			)
		elseif kind == "ChefMetal" and currentCandidate == "B" then
			emitBurst(att, "SP_ShardDiamond", Color3.new(1, 1, 1), Color3.fromRGB(255, 220, 120), 4, 0.30, 0.12, 0.22, {
				orientation = Enum.ParticleOrientation.VelocityParallel,
				sizeEnd = 0,
			})
		else
			if currentCandidate == "B" then
				emitBurst(att, "SP_ShockStarburst", Color3.new(1, 1, 1), col, 1, 0.95, 0.10, 0.14)
				if kind == "Crit" then
					emitBurst(att, "FB_MagnetGlitchArc_4x4", Color3.new(1, 1, 1), col, 3, 0.85, 0.16, 0.26)
				elseif kind == "S" then
					emitBurst(att, "FB_ShockRingCartoon_4x4", Color3.new(1, 1, 1), col, 1, 1.25, 0.14, 0.18)
				end
			else
				emitBurst(att, "FB_PeaPop_4x4", Color3.new(1, 1, 1), col, 2, 0.85, 0.16, 0.26)
			end
			emitBurst(
				att,
				"SP_ShardDiamond",
				Color3.new(1, 1, 1),
				col,
				if kind == "Crit" then 5 else 3,
				0.30,
				0.14,
				0.26,
				{
					orientation = Enum.ParticleOrientation.VelocityParallel,
					sizeEnd = 0,
				}
			)
		end

		if kind == "Crit" then
			spawnBillboardTag(worldPos + Vector3.new(0, 1.8, 0), "CRIT!", col, {
				iconKey = "IC_CritStarBadge",
				rotateIconFromDeg = if currentCandidate == "B" then -12 else 0,
				isPriority = true,
			})
		elseif kind == "S" then
			spawnBillboardTag(worldPos + Vector3.new(0, 1.8, 0), if broken then "BRISE!" else "BLOQUE", col, {
				iconKey = "IC_ShieldBreak",
				isPriority = broken == true,
			})
		elseif kind == "ChefMetal" then
			spawnBillboardTag(worldPos + Vector3.new(0, 1.7, 0), "CLANG!", Color3.fromRGB(255, 220, 120), false)
		elseif kind == "Miroir" then
			spawnBillboardTag(worldPos + Vector3.new(0, 1.7, 0), "REFLET!", Color3.fromRGB(164, 244, 255), false)
		elseif kind == "Fumee" then
			spawnBillboardTag(worldPos + Vector3.new(0, 1.7, 0), "ESQUIVE!", Color3.fromRGB(185, 168, 228), false)
		end
	end

	-- F04 — Zombie mort ("D", ZombieTresor, ZombieBarilTox, ZombieGigogne)
	local function playF04ZombieDeath(worldPos: Vector3, zombieType: string)
		if not isWithinCullDistance(worldPos) or not tryAcquireVFXSlot(true) then
			return
		end
		local groundPos = Vector3.new(worldPos.X, math.max(1.06, worldPos.Y - 0.85), worldPos.Z)
		local col = Color3.fromRGB(145, 235, 130)
		local flipKey = "FB_PeaPop_4x4"
		local count = 6
		if zombieType == "ZombieTresor" then
			col = Color3.fromRGB(255, 224, 54)
			flipKey = "IC_CashSpark"
			count = if currentCandidate == "B" then 8 else 10
			spawnBillboardTag(worldPos + Vector3.new(0, 1.6, 0), "+$", col, {
				iconKey = "IC_CashSpark",
				isPriority = true,
			})
		elseif zombieType == "ZombieBarilTox" then
			col = Color3.fromRGB(154, 245, 58)
			flipKey = "FB_AcidToxicBubble_4x4"
			count = 5
			if currentCandidate == "B" then
				spawnRing(groundPos + Vector3.new(0, 0.03, 0), Color3.fromRGB(115, 45, 185), 0.6, 4.2, 0.30, 0.54)
			end
		elseif zombieType == "ZombieGigogne" then
			col = Color3.fromRGB(255, 156, 230)
			flipKey = "FB_PopcornBurst_4x4"
			count = 5
			spawnBillboardTag(worldPos + Vector3.new(0, 1.5, 0), "SPLIT x2", col, true)
		else
			spawnBillboardTag(worldPos + Vector3.new(0, 1.4, 0), "KO!", col, false)
		end

		spawnRing(groundPos, col, 0.7, 3.4, 0.28, if zombieType == "ZombieBarilTox" then 0.54 else 0.22)
		spawnCoreFlash(worldPos, Color3.fromRGB(235, 255, 225), 0.45, 1.65, 0.16)
		local _, att = createAnchor("ProtoF04_" .. zombieType, worldPos, 0.42)
		emitBurst(att, flipKey, Color3.new(1, 1, 1), col, count, 0.68, 0.18, 0.32, {
			acceleration = if zombieType == "ZombieTresor" then Vector3.new(0, -16, 0) else nil,
		})
		if currentCandidate == "B" then
			emitBurst(att, "FB_ShockRingCartoon_4x4", Color3.new(1, 1, 1), col, 1, 1.2, 0.22, 0.30)
			if zombieType == "ZombieTresor" then
				emitBurst(att, "SP_PrismaticGlint", Color3.new(1, 1, 1), col, 4, 0.55, 0.20, 0.34, { sizeEnd = 0 })
			elseif zombieType == "ZombieGigogne" then
				emitBurst(att, "SP_ShardDiamond", Color3.new(1, 1, 1), col, 4, 0.34, 0.14, 0.26, {
					orientation = Enum.ParticleOrientation.VelocityParallel,
					sizeEnd = 0,
				})
			else
				emitBurst(att, "SP_ShockStarburst", Color3.new(1, 1, 1), col, 1, 0.95, 0.10, 0.14)
			end
		end
	end

	-- F05 — Boss & Mini-Boss (Arrival, Shockwave, Death, TitanAnticipate, TitanSlam)
	local function playF05BossEvent(
		eventKind: "Arrival" | "Shockwave" | "Death" | "TitanAnticipate" | "TitanSlam",
		bossPos: Vector3,
		targetPos: Vector3?
	)
		if not isWithinCullDistance(bossPos) or not tryAcquireVFXSlot(true) then
			return
		end
		local groundPos = Vector3.new(bossPos.X, math.max(1.06, bossPos.Y - 0.9), bossPos.Z)
		local purple = Color3.fromRGB(165, 75, 255)
		local gold = Color3.fromRGB(255, 215, 85)
		local amber = Color3.fromRGB(255, 140, 42)

		if eventKind == "TitanAnticipate" then
			if currentCandidate == "A" then
				return
			end
			-- Télégraphe de zone 2 cases devant le Titan du Chantier (Transparency >= 0.68)
			local warnPart = Instance.new("Part")
			warnPart.Name = "ProtoTitanWarningZone"
			warnPart.Anchored = true
			warnPart.CanCollide = false
			warnPart.CanQuery = false
			warnPart.CanTouch = false
			warnPart.CastShadow = false
			warnPart.Material = Enum.Material.Neon
			warnPart.Color = Color3.fromRGB(255, 168, 36)
			warnPart.Transparency = 0.72
			warnPart.Size = Vector3.new(16, 0.06, 6)
			warnPart.CFrame = CFrame.new(groundPos + Vector3.new(-8, 0.02, 0))
			warnPart.Parent = ensureProtoRoot()
			table.insert(activeAnchors, warnPart)
			Debris:AddItem(warnPart, 1.0)
			spawnBillboardTag(groundPos + Vector3.new(-8, 1.2, 0), "TELEGRAPHE 2 CASES", gold, {
				isPriority = true,
				durationSec = 0.95,
			})
			return
		elseif eventKind == "TitanSlam" then
			spawnRing(groundPos, amber, 1.2, 7.6, 0.45, 0.20)
			spawnCoreFlash(groundPos + Vector3.new(0, 0.6, 0), Color3.fromRGB(255, 232, 175), 0.55, 2.0, 0.20)
			local _, att = createAnchor("ProtoF05_TitanSlam", groundPos + Vector3.new(0, 0.5, 0), 0.42)
			if currentCandidate == "B" then
				emitBurst(att, "FB_ShockRingCartoon_4x4", Color3.fromRGB(255, 232, 175), amber, 1, 2.0, 0.26, 0.38)
				emitBurst(att, "SP_ShardDiamond", Color3.fromRGB(255, 232, 175), amber, 5, 0.42, 0.24, 0.38, {
					acceleration = Vector3.new(0, -24, 0),
					emissionDirection = Enum.NormalId.Top,
					spreadAngle = Vector2.new(55, 55),
					speedMin = 6,
					speedMax = 12,
					sizeEnd = 0.08,
				})
			else
				emitBurst(att, "FB_PeaPop_4x4", Color3.fromRGB(255, 232, 175), amber, 5, 0.65, 0.22, 0.34)
			end
			return
		end

		spawnRing(groundPos, purple, 1.4, 9.6, 0.52, 0.18)
		spawnRing(groundPos + Vector3.new(0, 0.04, 0), gold, 1.0, 6.8, 0.42, 0.20)
		spawnCoreFlash(bossPos + Vector3.new(0, 0.8, 0), gold, 0.75, 2.6, 0.24)
		local _, att = createAnchor("ProtoF05_" .. eventKind, bossPos + Vector3.new(0, 0.6, 0), 0.55)

		if eventKind == "Arrival" and currentCandidate == "B" then
			local _, b0 = createAnchor("ProtoF05_ArrBot", groundPos, 0.44)
			local _, b1 = createAnchor("ProtoF05_ArrTop", groundPos + Vector3.new(0, 20, 0), 0.44)
			local arrBeam = Instance.new("Beam")
			arrBeam.Name = "BossArrivalBeam"
			arrBeam.Texture = resolveTexturePath("TR_BeamTexture")
			arrBeam.TextureMode = Enum.TextureMode.Wrap
			arrBeam.TextureSpeed = 3.5
			arrBeam.Attachment0 = b0
			arrBeam.Attachment1 = b1
			arrBeam.FaceCamera = true
			arrBeam.LightEmission = 0.90
			arrBeam.Color = ColorSequence.new(gold, purple)
			arrBeam.Width0 = 2.4
			arrBeam.Width1 = 0.6
			arrBeam.Parent = b0
			TweenService:Create(arrBeam, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.1,
				Width1 = 0.05,
			}):Play()
			emitBurst(att, "FB_SonicPulseRing_4x4", gold, purple, 2, 1.8, 0.24, 0.38)
			emitBurst(att, "SP_ShardDiamond", gold, purple, 6, 0.40, 0.20, 0.36, { sizeEnd = 0 })
		elseif eventKind == "Death" and currentCandidate == "B" then
			emitBurst(att, "FB_CartoonFireBlast_4x4", gold, purple, 6, 1.8, 0.28, 0.44, { sizeEnd = 3.8 })
			emitBurst(att, "SP_PrismaticGlint", gold, purple, 6, 0.65, 0.28, 0.48, { sizeEnd = 0 })
		else
			emitBurst(att, "FB_ShockRingCartoon_4x4", gold, purple, 1, 2.0, 0.32, 0.44)
			emitBurst(att, "FB_PeaPop_4x4", gold, purple, if eventKind == "Death" then 7 else 6, 0.95, 0.24, 0.42)
		end

		if eventKind == "Shockwave" and targetPos then
			local dstGround = Vector3.new(targetPos.X, math.max(1.06, targetPos.Y + 0.1), targetPos.Z)
			spawnRing(dstGround, gold, 0.7, 3.8, 0.36, 0.22)
			if currentCandidate == "B" then
				local _, s0 = createAnchor("ProtoF05_BeamSrc", bossPos + Vector3.new(0, 0.8, 0), 0.28)
				local _, s1 = createAnchor("ProtoF05_BeamDst", targetPos + Vector3.new(0, 0.8, 0), 0.28)
				local shockBeam = Instance.new("Beam")
				shockBeam.Name = "BossShockBeam"
				shockBeam.Texture = resolveTexturePath("TR_BeamTexture")
				shockBeam.TextureMode = Enum.TextureMode.Wrap
				shockBeam.TextureSpeed = 3.5
				shockBeam.Attachment0 = s0
				shockBeam.Attachment1 = s1
				shockBeam.FaceCamera = true
				shockBeam.LightEmission = 0.85
				shockBeam.Color = ColorSequence.new(gold, Color3.fromRGB(255, 58, 168))
				shockBeam.Width0 = 1.6
				shockBeam.Width1 = 1.1
				shockBeam.Parent = s0
				TweenService:Create(shockBeam, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Width0 = 0.05,
					Width1 = 0.05,
				}):Play()
			end
			spawnStunStars(targetPos, 2.0, gold)
			spawnBillboardTag(targetPos + Vector3.new(0, 2.6, 0), "ETOURDIE!", gold, {
				iconKey = if currentCandidate == "B" then "IC_CritStarBadge" else nil,
				isPriority = true,
			})
		end
	end

	local function resetToCalm()
		for _, th in ipairs(activeTimers) do
			if th ~= coroutine.running() then
				pcall(task.cancel, th)
			end
		end
		table.clear(activeTimers)

		for zModel, conn in pairs(flashDestroyConns) do
			if conn.Connected then
				conn:Disconnect()
			end
			flashDestroyConns[zModel] = nil
		end
		table.clear(flashThreads)

		for zModel, origMap in pairs(flashOriginals) do
			if zModel.Parent then
				for inst, col in pairs(origMap) do
					if inst.Parent and (inst:IsA("SurfaceAppearance") or inst:IsA("BasePart")) then
						(inst :: any).Color = col
					end
				end
			end
			flashOriginals[zModel] = nil
		end
		table.clear(maisShotCounts)
		table.clear(activeAnchors)
		table.clear(activeBillboards)
		rootTrove:Clean()
	end

	return {
		SetQuality = function(q: QualityId)
			if q == "Eleve" or q == "Leger" then
				currentQuality = q
			end
		end,
		SetCandidate = function(c: CandidateId)
			if c == "A" or c == "B" then
				currentCandidate = c
			end
		end,
		PlayF01NormalShot = playF01NormalShot,
		PlayF02Special = playF02Special,
		PlayF03ZombieHit = playF03ZombieHit,
		PlayF04ZombieDeath = playF04ZombieDeath,
		PlayF05BossEvent = playF05BossEvent,
		GetActiveVFXCount = function(): number
			pruneDestroyed(activeAnchors)
			return #activeAnchors
		end,
		GetActiveBillboardCount = function(): number
			pruneDestroyed(activeBillboards)
			return #activeBillboards
		end,
		ResetToCalm = resetToCalm,
		Destroy = resetToCalm,
	}
end

function F01_05_CombatVFXProto.New(): ProtoHandle
	return createProtoController()
end

return F01_05_CombatVFXProto
