--!strict
--[[
	================================================================================
	VFXManager.luau — Moteur Client Unique des VFX 3D Monde (Étape 32)
	================================================================================
	NOTE : Module client commenté en français pour faciliter la maintenance.

	Rôle du module :
	  - Unique module client responsable des effets 3D dans le monde (`ParticleEmitter`,
	    `Trail`, `Beam`, clones `VFXMesh_*`, micro-secousse caméra, états zombies).
	  - Unique écouteur client de l'`UnreliableRemoteEvent` `CombatVFXBatch` (aucun
	    doublon avec `VisualFXController.luau`, qui reste dédié au HUD 2D / popups).
	  - Intègre 5 garde-fous de performance mobile / 20 parcelles :
	      1. Distance Culling > 90 studs autour du joueur (repli caméra).
	      2. Mode Qualité ("Eleve" | "Leger") avec réduction 50 % + coupure ambiants.
	      3. Rate-limiter glissant sur 1 s (priorité Explosion / Boss / Mort / Crit).
	      4. Zéro fuite mémoire (`Trove` + `Debris` + dossier dédié `Workspace.__ClientVFX`).
	      5. Zéro brouillard opaque : effets courts (<= 0.45 s), contrastés et lisibles.
	================================================================================
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local Trove = (require :: any)(SharedFolder:WaitForChild("Trove"))
local VFXAssets = (require :: any)(SharedFolder:WaitForChild("VFXAssets"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local JuiceConfig = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local AudioConfig = (require :: any)(SharedFolder:WaitForChild("AudioConfig"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

export type VFXQuality = "Eleve" | "Leger"

export type CombatVFXEvent = {
	k: string?,
	t: string?,
	ab: string?,
	p: Vector3?,
	x: number?,
	y: number?,
	tx: number?,
	ty: number?,
	tz: number?,
	zModel: Model?,
	m: Model?,
	pModel: Model?,
	dur: number?,
	syn: string?,
	c: Color3?,
	e: string?,
	sp: string?,
	b: boolean?,
	r: number?,
	z: (string | number)?,
	d: number?,
}

export type VFXManagerContext = {
	LocalPlayer: Player?,
	Remotes: { [string]: any }?,
	SpawnFloatingBillboard: ((
		worldPos: Vector3,
		text: string,
		textColor: Color3,
		textSize: number,
		riseHeight: number,
		duration: number,
		bounce: boolean
	) -> ())?,
	SpawnDamageNumber: ((worldPos: Vector3, amount: number, kind: string, element: string?) -> ())?,
	ShowBossVignette: ((color: Color3, peakAlpha: number, durationSec: number) -> ())?,
	OnOrbHudCollect: ((kind: "Cash" | "Organ", amount: number, worldPos: Vector3) -> ())?,
	OnBossStunPlant: ((targetPos: Vector3, durationSec: number) -> ())?,
}

export type VFXManagerHandle = {
	SetQuality: (mode: VFXQuality) -> (),
	GetQuality: () -> VFXQuality,
	GetActiveVFXCount: () -> number,
	PlayImpact: (worldPos: Vector3, element: string?, speciesId: string?, color: Color3?, kind: string?) -> (),
	PlayMuzzleFlash: (model: Model, socketTag: string?, element: string?, speciesId: string?) -> (),
	PlayCombatEvent: (ev: CombatVFXEvent) -> (),
	PlayWorldEvent: (fxType: string, data: { [string]: any }) -> (),
	SpawnOrganOrbFlight: (originPos: Vector3, organParts: number) -> (),
	PlaySprintDust: (worldPos: Vector3) -> (),
	PlayJumpDust: (worldPos: Vector3) -> (),
	Destroy: () -> (),
}

local VFXManager = {}

local VFX_ROOT_NAME = "__ClientVFX"

type ZombieFlashTarget = {
	inst: SurfaceAppearance | BasePart,
	orig: Color3,
}

type ZombieFlashState = {
	token: number,
	targets: { ZombieFlashTarget },
	timerThread: thread?,
}

type CachedSocketTarget = Attachment | BasePart | false

type CameraShakeState = {
	token: number,
	hum: Humanoid,
	startClock: number,
	durationSec: number,
	intensity: number,
}

type RenderJob = {
	step: (dt: number, nowClock: number) -> boolean,
	onCleanup: (() -> ())?,
}

type WeedClonePartEntry = {
	part: BasePart,
	baseSize: Vector3,
	baseRelPos: Vector3,
	baseRelRot: CFrame,
	fileMesh: SpecialMesh?,
	baseMeshScale: Vector3?,
}

type ActiveWeedHoldState = {
	prompt: ProximityPrompt,
	target: Instance,
	savedPivot: CFrame,
	holdStart: number,
	holdDuration: number,
	promptAncestryConn: RBXScriptConnection?,
	targetAncestryConn: RBXScriptConnection?,
	hiddenByPull: boolean,
}

type ReactiveWeedEntry = {
	model: Instance,
	weedType: string,
	basePivot: CFrame,
	seed: number,
	isReacting: boolean,
	partA: BasePart?,
	partB: BasePart?,
	partARel: CFrame?,
	partBRel: CFrame?,
}

local moduleTrove: any = nil
local currentQuality: VFXQuality = VFXConfig.DEFAULT_QUALITY
local currentContext: VFXManagerContext = {}
local vfxRootFolder: Folder? = nil
local rateWindowTimestamps: { number } = {}
local lastDustClock = 0
local lastHealAudioClock = 0
local lastZombieAbilityAudioClock = 0
local lastWeedScreamAudioClock = 0
local activeShakeToken = 0
local activeShakeState: CameraShakeState? = nil
local activeRenderJobs: { RenderJob } = {}
local graveyardEntries: { { plot: Instance, emitter: ParticleEmitter, pos: Vector3 } } = {}
local harvestGlowEntries: { { plant: Model, emitter: ParticleEmitter, light: PointLight, pos: Vector3 } } = {}
local reactiveWeedEntries: { [Instance]: ReactiveWeedEntry } = {}
local reactiveWeedConns: { [Instance]: RBXScriptConnection } = {}
local hookedInstances: { [Instance]: boolean } = {}
local watchedZombieModels: { [Model]: boolean } = {}
local announcedBossModels: { [Model]: boolean } = {}
local announcedBossArrivalVFX: { [Model]: boolean } = {}
local zombieFlashStates: { [Model]: ZombieFlashState } = {}
local zombieFlashTargetsCache: { [Model]: { ZombieFlashTarget } } = {}
local zombieVisiblePartsCache: { [Model]: { BasePart } } = {}
local socketCache: { [Model]: { [string]: CachedSocketTarget } } = {}
local socketCleanupConns: { [Model]: RBXScriptConnection } = {}
local sanitizedWeedTemplates: { [string]: Instance } = {}
local activeWeedHold: ActiveWeedHoldState? = nil
local graveyardRefreshAcc = 0

local MUZZLE_ATTACHMENT_NAMES = { "Muzzle", "MuzzleAttachment", "Canon", "ShootPoint", "Mouth" }
local MUZZLE_PART_NAMES = { "Muzzle", "Canon", "Barrel", "Head" }

local function clearModelCaches(model: Model)
	socketCache[model] = nil
	local sConn = socketCleanupConns[model]
	if sConn then
		socketCleanupConns[model] = nil
		sConn:Disconnect()
	end
	zombieFlashTargetsCache[model] = nil
	zombieVisiblePartsCache[model] = nil
end

local function ensureModelSocketCache(model: Model): { [string]: CachedSocketTarget }
	local perModel = socketCache[model]
	if not perModel then
		perModel = {}
		socketCache[model] = perModel
		if not socketCleanupConns[model] then
			socketCleanupConns[model] = model.Destroying:Connect(function()
				clearModelCaches(model)
			end)
		end
	end
	return perModel
end

local function getCachedFireSocketPosition(model: Model, socketTag: string?): Vector3
	local cacheKey = if type(socketTag) == "string" and socketTag ~= "" then socketTag else "__DEFAULT_MUZZLE__"
	local perModel = ensureModelSocketCache(model)
	local cached = perModel[cacheKey]
	if cached ~= nil then
		if cached == false then
			return model:GetPivot():PointToWorldSpace(Vector3.new(2, 2.5, 0))
		elseif cached.Parent then
			if cached:IsA("Attachment") then
				return cached.WorldPosition
			elseif cached:IsA("BasePart") then
				return cached.Position
			end
		end
		perModel[cacheKey] = nil
	end

	local resolved: CachedSocketTarget = false
	if type(socketTag) == "string" and socketTag ~= "" then
		local exactAtt = model:FindFirstChild(socketTag, true)
		if exactAtt and exactAtt:IsA("Attachment") then
			resolved = exactAtt
		end
	end
	if not resolved then
		for _, name in ipairs(MUZZLE_ATTACHMENT_NAMES) do
			local att = model:FindFirstChild(name, true)
			if att and att:IsA("Attachment") then
				resolved = att
				break
			end
		end
	end
	if not resolved then
		for _, name in ipairs(MUZZLE_PART_NAMES) do
			local part = model:FindFirstChild(name, true)
			if part and part:IsA("BasePart") then
				resolved = part
				break
			end
		end
	end

	perModel[cacheKey] = resolved
	if resolved == false then
		return model:GetPivot():PointToWorldSpace(Vector3.new(2, 2.5, 0))
	elseif resolved:IsA("Attachment") then
		return resolved.WorldPosition
	else
		return resolved.Position
	end
end

local function getCachedNamedSocketPosition(model: Model, socketTag: string, fallbackPos: Vector3): Vector3
	local cacheKey = "__NAMED_" .. socketTag
	local perModel = ensureModelSocketCache(model)
	local cached = perModel[cacheKey]
	if cached ~= nil then
		if cached == false then
			return fallbackPos
		elseif cached.Parent then
			if cached:IsA("Attachment") then
				return cached.WorldPosition
			elseif cached:IsA("BasePart") then
				return cached.Position
			end
		end
		perModel[cacheKey] = nil
	end

	local found = model:FindFirstChild(socketTag, true)
	local resolved: CachedSocketTarget = if found and (found:IsA("Attachment") or found:IsA("BasePart"))
		then found
		else false
	perModel[cacheKey] = resolved
	if resolved == false then
		return fallbackPos
	elseif resolved:IsA("Attachment") then
		return resolved.WorldPosition
	else
		return resolved.Position
	end
end

local MENTHE_MINT_FROST = Color3.fromRGB(106, 230, 255) -- #6AE6FF
local MENTHE_ICE_CORE = Color3.fromRGB(232, 253, 255)
local SPECIES_VFX_STYLES: { [string]: { primary: Color3, core: Color3, flipbook: string } } = {
	AloeDocteur = {
		primary = Color3.fromRGB(95, 227, 161), -- #5FE3A1
		core = Color3.fromRGB(220, 255, 236),
		flipbook = "SparkleBubble",
	},
	PimentTurbo = {
		primary = Color3.fromRGB(255, 108, 42), -- #FF6C2A
		core = Color3.fromRGB(255, 240, 175),
		flipbook = "CartoonFireBlast",
	},
	TrefleStonks = {
		primary = Color3.fromRGB(255, 214, 62), -- #FFD63E
		core = Color3.fromRGB(255, 250, 200),
		flipbook = "SparkleBubble",
	},
	BambouSniper = {
		primary = Color3.fromRGB(96, 228, 255), -- #60E4FF
		core = Color3.fromRGB(230, 252, 255),
		flipbook = "IceShatter",
	},
	-- Lot 2 (5 plantes)
	OignonPleureur = {
		primary = Color3.fromRGB(127, 216, 255), -- #7FD8FF
		core = Color3.fromRGB(232, 250, 255),
		flipbook = "IceShatter",
	},
	CitrouilleBunker = {
		primary = Color3.fromRGB(255, 150, 60),
		core = Color3.fromRGB(255, 235, 185),
		flipbook = "CartoonFireBlast",
	},
	DioneeCroqueuse = {
		primary = Color3.fromRGB(140, 232, 79),
		core = Color3.fromRGB(240, 255, 200),
		flipbook = "AcidSplash",
	},
	MaisPopcorn = {
		primary = Color3.fromRGB(255, 224, 85),
		core = Color3.fromRGB(255, 250, 210),
		flipbook = "CartoonImpact",
	},
	OrchideeAimant = {
		primary = Color3.fromRGB(232, 92, 255),
		core = Color3.fromRGB(255, 225, 255),
		flipbook = "SparkleBubble",
	},
	-- Lot 3 (5 plantes)
	AnanasBass = {
		primary = Color3.fromRGB(78, 234, 255),
		core = Color3.fromRGB(228, 253, 255),
		flipbook = "IceShatter",
	},
	LotusCristal = {
		primary = Color3.fromRGB(178, 150, 255),
		core = Color3.fromRGB(242, 235, 255),
		flipbook = "IceShatter",
	},
	BananeGlissade = {
		primary = Color3.fromRGB(255, 228, 77),
		core = Color3.fromRGB(255, 250, 205),
		flipbook = "SparkleBubble",
	},
	RafflesiaToxique = {
		primary = Color3.fromRGB(158, 255, 69),
		core = Color3.fromRGB(235, 255, 195),
		flipbook = "AcidSplash",
	},
	DragonfruitOmega = {
		primary = Color3.fromRGB(255, 59, 141),
		core = Color3.fromRGB(255, 225, 240),
		flipbook = "CartoonFireBlast",
	},
}

local function resolveElementStyle(element: string?, speciesId: string?, color: Color3?): { [string]: any }
	local style = VFXConfig.ResolveImpactStyle(element, speciesId, color)
	if speciesId == "MentheChill" or element == "Gel" then
		return {
			primary = if speciesId == "MentheChill" then MENTHE_MINT_FROST else style.primary,
			core = MENTHE_ICE_CORE,
			flipbook = "IceShatter",
		}
	end
	if type(speciesId) == "string" and SPECIES_VFX_STYLES[speciesId] then
		if element == nil or element == "" or element == "Neutre" then
			return SPECIES_VFX_STYLES[speciesId]
		end
	end
	return style
end

local function triggerZombieAnimSafe(zModel: Model?, clipName: string)
	if not zModel or not zModel.Parent then
		return
	end
	local zMod = script.Parent:FindFirstChild("ZombieAnimationController")
	if not zMod then
		return
	end
	local ok, zCtrl = pcall(require, zMod)
	if ok and type(zCtrl) == "table" and type((zCtrl :: any).TriggerAction) == "function" then
		(zCtrl :: any).TriggerAction(zModel, clipName)
	end
end

local function triggerPlantJuiceAnimSafe(worldPos: Vector3, plantModel: Model?, durationSec: number)
	local pMod = script.Parent:FindFirstChild("PlantAnimationController")
	if not pMod then
		return
	end
	local ok, pCtrl = pcall(require, pMod)
	if ok and type(pCtrl) == "table" and type((pCtrl :: any).TriggerJuiceBoostAt) == "function" then
		(pCtrl :: any).TriggerJuiceBoostAt(worldPos, plantModel, durationSec)
	end
end

-- Marque une instance comme surveillée et purge automatiquement `hookedInstances` à sa destruction
local function markHooked(inst: Instance): boolean
	if hookedInstances[inst] then
		return false
	end
	hookedInstances[inst] = true
	if moduleTrove then
		local conn: RBXScriptConnection
		conn = inst.Destroying:Connect(function()
			hookedInstances[inst] = nil
			if moduleTrove then
				moduleTrove:Pop(conn)
			end
			conn:Disconnect()
		end)
		moduleTrove:Add(conn)
	else
		inst.Destroying:Once(function()
			hookedInstances[inst] = nil
		end)
	end
	return true
end

-- Récupère ou crée le dossier dédié `Workspace.__ClientVFX` pour suivre les effets actifs
local function ensureVFXRoot(): Folder
	if vfxRootFolder and vfxRootFolder.Parent == Workspace then
		return vfxRootFolder
	end
	local existing = Workspace:FindFirstChild(VFX_ROOT_NAME)
	if existing and existing:IsA("Folder") then
		vfxRootFolder = existing
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = VFX_ROOT_NAME
	folder.Parent = Workspace
	vfxRootFolder = folder
	return folder
end

-- Calcule la position de référence client (HumanoidRootPart, sinon Caméra)
local function getReferencePosition(): Vector3?
	local player = currentContext.LocalPlayer or Players.LocalPlayer
	if player and player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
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

-- Garde-fou #1 : Distance Culling (> 90 studs coupé)
local function isWithinDistance(worldPos: Vector3, maxDist: number?): boolean
	local refPos = getReferencePosition()
	if not refPos then
		return true
	end
	local limit = maxDist or VFXConfig.CULL_DISTANCE_STUDS
	return (worldPos - refPos).Magnitude <= limit
end

-- Garde-fou #2 : Récupère le préréglage de qualité et le profil Juice effectif ("Eleve" ou "Leger")
local function getPreset(): any
	return VFXConfig.QUALITY_PRESETS[currentQuality] or VFXConfig.QUALITY_PRESETS.Eleve
end

local function getJuiceProfile(): any
	return JuiceConfig.GetEffectiveProfile(nil, currentQuality)
end

local function scaleCount(baseCount: number): number
	local profile = getJuiceProfile()
	local mult = tonumber(profile.particleCountMult) or 1
	return math.max(1, math.ceil(baseCount * mult))
end

local function scaleSize(baseSize: number): number
	local profile = getJuiceProfile()
	local mult = tonumber(profile.particleSizeMult) or 1
	return baseSize * mult
end

-- Garde-fou #3 : Rate-limiter glissant sur 1 s + plafond d'instances simultanées
local function tryAcquireBudget(isPriority: boolean): boolean
	local now = os.clock()
	local writeIdx = 1
	for i = 1, #rateWindowTimestamps do
		if (now - rateWindowTimestamps[i]) <= 1.0 then
			rateWindowTimestamps[writeIdx] = rateWindowTimestamps[i]
			writeIdx += 1
		end
	end
	for i = writeIdx, #rateWindowTimestamps do
		rateWindowTimestamps[i] = nil
	end

	local root = ensureVFXRoot()
	local activeCount = #root:GetChildren()
	local profile = getJuiceProfile()
	local maxConcurrent = tonumber(profile.maxConcurrentVFX) or 120
	if activeCount >= maxConcurrent then
		return false
	end

	local preset = getPreset()
	local maxPerSec = tonumber(preset.maxEffectsPerSec) or 90
	if #rateWindowTimestamps >= maxPerSec then
		if not isPriority or #rateWindowTimestamps >= (maxPerSec + 18) then
			return false
		end
	end

	table.insert(rateWindowTimestamps, now)
	return true
end

-- Crée un point d'ancrage invisible dans `__ClientVFX` nettoyé automatiquement via Debris
local function createVFXAnchor(name: string, worldPos: Vector3, lifetimeSec: number): (Part, Attachment)
	local anchor = Instance.new("Part")
	anchor.Name = name
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.15, 0.15, 0.15)
	anchor.CFrame = CFrame.new(worldPos)
	anchor.Parent = ensureVFXRoot()

	local att = Instance.new("Attachment")
	att.Name = "VFXAttachment"
	att.Parent = anchor

	Debris:AddItem(anchor, lifetimeSec)
	return anchor, att
end

-- Applique un flipbook 4×4 uniquement si son rbxassetid:// est déjà renseigné (jamais sur "")
local function applyFlipbookIfAvailable(emitter: ParticleEmitter, flipbookKey: string?)
	local tex = if type(flipbookKey) == "string" and flipbookKey ~= "" then VFXAssets.Flipbooks[flipbookKey] else nil
	if type(tex) == "string" and tex ~= "" then
		emitter.Texture = tex
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	else
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.None
	end
end

-- Fait apparaître un anneau de choc horizontal (`VFXMesh_ShockRing` ou repli cylindre plat)
local function spawnShockRingMesh(
	worldPos: Vector3,
	color: Color3,
	startDiameter: number,
	endDiameter: number,
	duration: number
)
	local ringTemplate = VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ShockRing)
	local ring: BasePart
	if ringTemplate then
		local cloned = ringTemplate:Clone()
		cloned.Name = "VFXShockRing"
		cloned.Color = color
		cloned.Material = Enum.Material.Neon
		cloned.Transparency = 0.15
		cloned.Anchored = true
		cloned.CanCollide = false
		cloned.CanQuery = false
		cloned.CanTouch = false
		cloned.CastShadow = false
		cloned.Size = Vector3.new(startDiameter, 0.14, startDiameter)
		cloned.CFrame = CFrame.new(worldPos)
		ring = cloned
	else
		local fallback = Instance.new("Part")
		fallback.Name = "VFXShockRingFallback"
		fallback.Shape = Enum.PartType.Cylinder
		fallback.Material = Enum.Material.Neon
		fallback.Color = color
		fallback.Transparency = 0.2
		fallback.Anchored = true
		fallback.CanCollide = false
		fallback.CanQuery = false
		fallback.CanTouch = false
		fallback.CastShadow = false
		fallback.Size = Vector3.new(0.12, startDiameter, startDiameter)
		fallback.CFrame = CFrame.new(worldPos) * CFrame.Angles(0, 0, math.rad(90))
		ring = fallback
	end

	ring.Parent = ensureVFXRoot()
	local targetSize = if ringTemplate
		then Vector3.new(endDiameter, 0.08, endDiameter)
		else Vector3.new(0.08, endDiameter, endDiameter)

	local tw = TweenService:Create(ring, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = targetSize,
		Transparency = 1,
	})
	tw:Play()
	Debris:AddItem(ring, duration + 0.05)
	tw.Completed:Connect(function()
		if ring.Parent then
			ring:Destroy()
		end
	end)
end

-- Micro-secousse caméra douce (désactivée en qualité "Leger" et au-delà de 55 st)
local function triggerCameraMicroShake(worldPos: Vector3, durationSec: number, intensity: number)
	if intensity <= 0.001 or durationSec <= 0.001 then
		return
	end
	if getPreset().allowCameraShake ~= true then
		return
	end
	local refPos = getReferencePosition()
	if refPos and (worldPos - refPos).Magnitude > 55 then
		return
	end
	local player = currentContext.LocalPlayer or Players.LocalPlayer
	local char = if player then player.Character else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hum then
		return
	end

	activeShakeToken += 1
	if activeShakeState and activeShakeState.hum ~= hum and activeShakeState.hum.Parent then
		activeShakeState.hum.CameraOffset = Vector3.zero
	end
	activeShakeState = {
		token = activeShakeToken,
		hum = hum,
		startClock = os.clock(),
		durationSec = durationSec,
		intensity = intensity,
	}
end

-- Étoile d'impact 3D low-poly (`VFXMesh_ImpactBurst` pour Explosions & Crits)
local function spawnImpactBurstMesh(
	worldPos: Vector3,
	color: Color3,
	startScale: number,
	endScale: number,
	duration: number
)
	local template = VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.ImpactBurst)
	local burstMesh: BasePart
	if template then
		local cloned = template:Clone()
		cloned.Name = "VFXImpactBurstMesh"
		cloned.Color = color
		cloned.Material = Enum.Material.Neon
		cloned.Transparency = 0.12
		cloned.Anchored = true
		cloned.CanCollide = false
		cloned.CanQuery = false
		cloned.CanTouch = false
		cloned.CastShadow = false
		cloned.Size = template.Size * startScale
		cloned.CFrame = CFrame.new(worldPos)
			* CFrame.Angles(math.random() * math.pi, math.random() * math.pi, math.random() * math.pi)
		burstMesh = cloned
	else
		local fallback = Instance.new("Part")
		fallback.Name = "VFXImpactBurstFallback"
		fallback.Shape = Enum.PartType.Ball
		fallback.Material = Enum.Material.Neon
		fallback.Color = color
		fallback.Transparency = 0.18
		fallback.Anchored = true
		fallback.CanCollide = false
		fallback.CanQuery = false
		fallback.CanTouch = false
		fallback.CastShadow = false
		fallback.Size = Vector3.new(startScale * 1.4, startScale * 1.4, startScale * 1.4)
		fallback.CFrame = CFrame.new(worldPos)
		burstMesh = fallback
	end

	burstMesh.Parent = ensureVFXRoot()
	local targetSize = if template
		then template.Size * endScale
		else Vector3.new(endScale * 1.4, endScale * 1.4, endScale * 1.4)
	local tw =
		TweenService:Create(burstMesh, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = targetSize,
			Transparency = 1,
		})
	tw:Play()
	Debris:AddItem(burstMesh, duration + 0.05)
	tw.Completed:Connect(function()
		if burstMesh.Parent then
			burstMesh:Destroy()
		end
	end)
end

-- Petit flash sphérique central rapide (core lumineux propre, jamais opaque)
local function spawnCoreFlash(
	worldPos: Vector3,
	coreColor: Color3,
	startSize: number,
	endSize: number,
	duration: number
)
	local core = Instance.new("Part")
	core.Name = "VFXCoreFlash"
	core.Shape = Enum.PartType.Ball
	core.Material = Enum.Material.Neon
	core.Color = coreColor
	core.Transparency = 0.08
	core.Anchored = true
	core.CanCollide = false
	core.CanQuery = false
	core.CanTouch = false
	core.CastShadow = false
	core.Size = Vector3.new(startSize, startSize, startSize)
	core.CFrame = CFrame.new(worldPos)
	core.Parent = ensureVFXRoot()

	local tw = TweenService:Create(core, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(endSize, endSize, endSize),
		Transparency = 1,
	})
	tw:Play()
	Debris:AddItem(core, duration + 0.05)
	tw.Completed:Connect(function()
		if core.Parent then
			core:Destroy()
		end
	end)
end

-- Anneau simple de transition pour les événements monde génériques (sans brouillard)
local function spawnSimpleBurstRing(
	worldPos: Vector3,
	color: Color3,
	startSize: number,
	endSize: number,
	duration: number
)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.35), worldPos.Z)
	spawnShockRingMesh(groundPos, color, startSize, endSize, duration)
	spawnCoreFlash(worldPos, color, startSize * 0.65, endSize * 0.45, duration * 0.75)
end

-- Flaque d'acide translucide au sol (ChampiAcide en Mode B / N5)
local function spawnAcidGroundPuddle(groundPos: Vector3, color: Color3, duration: number)
	local puddle = Instance.new("Part")
	puddle.Name = "VFXAcidPuddle"
	puddle.Shape = Enum.PartType.Cylinder
	puddle.Material = Enum.Material.Neon
	puddle.Color = color
	puddle.Transparency = 0.52
	puddle.Anchored = true
	puddle.CanCollide = false
	puddle.CanQuery = false
	puddle.CanTouch = false
	puddle.CastShadow = false
	puddle.Size = Vector3.new(0.08, 1.3, 1.3)
	puddle.CFrame = CFrame.new(groundPos) * CFrame.Angles(0, 0, math.rad(90))
	puddle.Parent = ensureVFXRoot()

	local tw = TweenService:Create(puddle, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.05, 4.4, 4.4),
		Transparency = 1,
	})
	tw:Play()
	Debris:AddItem(puddle, duration + 0.05)
	tw.Completed:Connect(function()
		if puddle.Parent then
			puddle:Destroy()
		end
	end)
end

-- Effet signature Tier 1 : Impact Acide (ChampiAcide / élément Acide)
-- Noyau blanc-jaune (#F5FFAA) + éclaboussure verte (#A5FF37) + FB_AcidSplash_4x4
-- + flaque/anneau translucide au sol uniquement sur ChampiAcide (sp == "ChampiAcide") en Mode B/N5
local function playAcidImpact(worldPos: Vector3, style: any, speciesId: string?, kind: string?)
	local profile = getJuiceProfile()
	local acidPrimary: Color3 = style.primary or Color3.fromRGB(165, 255, 55)
	local acidCore: Color3 = style.core or Color3.fromRGB(245, 255, 170)

	-- 1) Noyau lumineux instantané (#F5FFAA)
	spawnCoreFlash(worldPos, acidCore, scaleSize(0.55), scaleSize(1.85), 0.18)

	-- 2) Flaque/anneau acide translucide réservé à ChampiAcide (B/N5), Crit/X ou N5 (0 anneau sur tir normal "H" d'une autre espèce)
	local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 1.15), worldPos.Z)
	local isChampiAcid = (speciesId == "ChampiAcide")
	local isCritOrBlast = (kind == "Crit" or kind == "X" or kind == "Explosion")
	if isChampiAcid and profile.mode ~= "A" then
		spawnAcidGroundPuddle(ringPos, acidPrimary, 0.38)
		spawnShockRingMesh(ringPos + Vector3.new(0, 0.02, 0), acidPrimary, 0.85, 4.4, 0.34)
	elseif isCritOrBlast or profile.allowGroundRingNormalShot == true then
		spawnShockRingMesh(ringPos, acidPrimary, 0.85, 4.1, 0.34)
	end

	-- 3) Ancre de particules (<= 0.45 s de durée totale)
	local _, att = createVFXAnchor("VFXImpact_Acide", worldPos, 0.45)

	-- 3a) Éclaboussure flipbook 4×4 (OneShot)
	local splash = Instance.new("ParticleEmitter")
	splash.Name = "AcidSplashFlipbook"
	splash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, acidCore),
		ColorSequenceKeypoint.new(0.35, acidPrimary),
		ColorSequenceKeypoint.new(1, acidPrimary),
	})
	splash.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, scaleSize(1.35)),
		NumberSequenceKeypoint.new(0.55, scaleSize(2.25)),
		NumberSequenceKeypoint.new(1, scaleSize(2.65)),
	})
	splash.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(0.65, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	splash.Lifetime = NumberRange.new(0.24, 0.36)
	splash.Speed = NumberRange.new(0, 0.6)
	splash.RotSpeed = NumberRange.new(-40, 40)
	splash.Rotation = NumberRange.new(0, 360)
	splash.LightEmission = 0.7
	splash.LightInfluence = 0.1
	splash.ZOffset = 0.4
	splash.Enabled = false
	applyFlipbookIfAvailable(splash, "AcidSplash")
	splash.Parent = att
	splash:Emit(scaleCount(2))

	-- 3b) Micro-bulles acides pétillantes qui rapetissent à 0 en fin de vie
	local bubbles = Instance.new("ParticleEmitter")
	bubbles.Name = "AcidMicroBubbles"
	bubbles.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, acidCore),
		ColorSequenceKeypoint.new(0.4, acidPrimary),
		ColorSequenceKeypoint.new(1, acidPrimary),
	})
	bubbles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, scaleSize(0.26)),
		NumberSequenceKeypoint.new(0.55, scaleSize(0.38)),
		NumberSequenceKeypoint.new(0.88, scaleSize(0.22)),
		NumberSequenceKeypoint.new(1, 0),
	})
	bubbles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.75, 0.22),
		NumberSequenceKeypoint.new(1, 1),
	})
	bubbles.Lifetime = NumberRange.new(0.20, 0.38)
	bubbles.Speed = NumberRange.new(3.5, 7.8)
	bubbles.SpreadAngle = Vector2.new(180, 180)
	bubbles.Drag = 4.5
	bubbles.Acceleration = Vector3.new(0, 5.5, 0)
	bubbles.LightEmission = 0.75
	bubbles.LightInfluence = 0.1
	bubbles.ZOffset = 0.6
	bubbles.Enabled = false
	bubbles.Parent = att
	bubbles:Emit(scaleCount(7))
end

-- Impact générique (Feu, Gel, Brainrot, Neutre, Crit, Explosion)
-- Règle stricte : 0 ShockRing au sol sur tir normal "H" lorsque allowGroundRingNormalShot == false
local function playStandardOrElementalImpact(worldPos: Vector3, style: any, kind: string?, splashRadius: number?)
	local profile = getJuiceProfile()
	local isExplosion = (kind == "X" or kind == "Explosion")
	local isCrit = (kind == "Crit")
	local isNormalHit = (kind == "H" or kind == nil or kind == "")

	local coreStart = if isExplosion then 1.0 elseif isCrit then 0.7 else 0.45
	local coreEnd = if isExplosion then 3.8 elseif isCrit then 2.3 else 1.55
	local coreDur = if isExplosion then 0.24 else 0.18
	spawnCoreFlash(worldPos, style.core, scaleSize(coreStart), scaleSize(coreEnd), coreDur)

	-- Anneau au sol filtré : coupé sur tir normal "H" en Mode A/B ; autorisé sur Crit / X / N5
	local allowRing = isExplosion
		or isCrit
		or (not isNormalHit and profile.allowGroundRingNormalShot)
		or (isNormalHit and profile.allowGroundRingNormalShot == true)
	if allowRing then
		local ringEnd = if isExplosion then math.max(5.5, (splashRadius or 6) * 1.15) elseif isCrit then 4.6 else 3.1
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 1.1), worldPos.Z)
		spawnShockRingMesh(
			ringPos,
			style.primary,
			if isExplosion then 1.2 else 0.7,
			ringEnd,
			if isExplosion then 0.38 else 0.30
		)
		if isExplosion and profile.mode ~= "A" then
			-- Double anneau interne doré/chaud pour distinguer nettement l'explosion BombaBrainrot
			spawnShockRingMesh(ringPos + Vector3.new(0, 0.04, 0), style.core, 0.75, ringEnd * 0.72, 0.28)
		end
	end

	if isExplosion then
		local burstScaleEnd = if profile.mode == "L5" then 3.4 else 2.35
		spawnImpactBurstMesh(worldPos, style.primary, 0.65, burstScaleEnd, 0.28)
		if profile.allowBigExplosionShake == true then
			local shakeInt = if profile.mode == "L5" then 0.60 else 0.28
			local shakeDur = if profile.mode == "L5" then 0.22 else 0.18
			triggerCameraMicroShake(worldPos, shakeDur, shakeInt)
		end
	elseif isCrit then
		spawnImpactBurstMesh(worldPos, style.primary, 0.42, scaleSize(1.45), 0.22)
	end

	local _, att = createVFXAnchor("VFXImpact_" .. tostring(kind or "Hit"), worldPos, 0.45)

	local burst = Instance.new("ParticleEmitter")
	burst.Name = "ImpactFlipbook"
	burst.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, style.core),
		ColorSequenceKeypoint.new(0.45, style.primary),
		ColorSequenceKeypoint.new(1, style.primary),
	})
	burst.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, scaleSize(if isExplosion then 2.2 else 1.1)),
		NumberSequenceKeypoint.new(0.6, scaleSize(if isExplosion then 3.6 else 1.85)),
		NumberSequenceKeypoint.new(1, scaleSize(if isExplosion then 4.1 else 2.1)),
	})
	burst.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(0.65, 0.32),
		NumberSequenceKeypoint.new(1, 1),
	})
	burst.Lifetime = NumberRange.new(0.20, if isExplosion then 0.38 else 0.30)
	burst.Speed = NumberRange.new(0, 0.5)
	burst.Rotation = NumberRange.new(0, 360)
	burst.LightEmission = 0.78
	burst.Enabled = false
	applyFlipbookIfAvailable(burst, if isExplosion then "CartoonFireBlast" else style.flipbook)
	burst.Parent = att
	-- En Mode B, plafonne CartoonFireBlast à <= 5 particules propres (aucune fumée opaque)
	local burstCount = if isExplosion
		then math.min(if profile.mode == "L5" then 10 else 5, scaleCount(4))
		else scaleCount(2)
	burst:Emit(burstCount)

	if isExplosion then
		local shockWave = Instance.new("ParticleEmitter")
		shockWave.Name = "ExplosionShockRingFlipbook"
		shockWave.Color = ColorSequence.new(style.core, style.primary)
		shockWave.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, scaleSize(1.6)),
			NumberSequenceKeypoint.new(0.7, scaleSize(4.4)),
			NumberSequenceKeypoint.new(1, scaleSize(5.2)),
		})
		shockWave.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.75, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		shockWave.Lifetime = NumberRange.new(0.24, 0.34)
		shockWave.Speed = NumberRange.new(0, 0)
		shockWave.LightEmission = 0.75
		shockWave.Enabled = false
		applyFlipbookIfAvailable(shockWave, "ShockRing")
		shockWave.Parent = att
		shockWave:Emit(1)
	end

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "ImpactSparks"
	sparks.Color = ColorSequence.new(style.core, style.primary)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, scaleSize(if isCrit then 0.32 else 0.24)),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new(0, 1)
	sparks.Lifetime = NumberRange.new(0.18, 0.32)
	sparks.Speed = NumberRange.new(4, if isExplosion then 12 else 8)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag = 4
	sparks.LightEmission = 0.8
	sparks.Enabled = false
	sparks.Parent = att
	sparks:Emit(scaleCount(if isExplosion then 8 elseif isCrit then 7 else 4))
end

-- Attache une traînée propre sur un projectile côté client (0 paquet réseau supplémentaire)
local function attachProjectileTrail(projInst: Instance)
	if not projInst:IsA("BasePart") then
		return
	end
	local preset = getPreset()
	if not preset.allowTrails then
		return
	end
	if not isWithinDistance(projInst.Position, VFXConfig.CULL_DISTANCE_STUDS) then
		return
	end
	if projInst:FindFirstChild("_VFXTrail") then
		return
	end

	local projKind = tostring(projInst:GetAttribute("ProjKind") or "Pea")
	local element = projInst:GetAttribute("Element")
	local species = projInst:GetAttribute("Species")
	local attrColor = projInst:GetAttribute("ProjColor")
	local explicitColor = if typeof(attrColor) == "Color3" then attrColor :: Color3 else projInst.Color
	local style = resolveElementStyle(
		if type(element) == "string" then element else nil,
		if type(species) == "string" then species else nil,
		explicitColor
	)
	local socketSpec = VFXConfig.MUZZLE_SOCKETS[projKind] or VFXConfig.MUZZLE_SOCKETS.Pea

	local att0 = Instance.new("Attachment")
	att0.Name = "_TrailAtt0"
	att0.Position = Vector3.new(0, 0.22, 0)
	att0.Parent = projInst

	local att1 = Instance.new("Attachment")
	att1.Name = "_TrailAtt1"
	att1.Position = Vector3.new(0, -0.22, 0)
	att1.Parent = projInst

	local trail = Instance.new("Trail")
	trail.Name = "_VFXTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.FaceCamera = true
	trail.Lifetime = math.min(0.22, socketSpec.trailLifetime)
	trail.MinLength = 0.08
	trail.LightEmission = 0.65
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, style.core),
		ColorSequenceKeypoint.new(0.4, style.primary),
		ColorSequenceKeypoint.new(1, style.primary),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if species == "BambouSniper" then 0.65 else 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	if species == "BambouSniper" then
		trail.Lifetime = 0.16
		trail.LightEmission = 0.85
	end
	local trailTex = VFXAssets.Trails[socketSpec.trailKey]
	if type(trailTex) == "string" and trailTex ~= "" then
		trail.Texture = trailTex
		trail.TextureMode = Enum.TextureMode.Stretch
	end
	trail.Parent = projInst

	-- Étincelles ardentes de PimentTurbo (mode Élevé/Léger, 0 fumée opaque)
	if species == "PimentTurbo" then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "_PimentTurboSparkFX"
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 240, 175), Color3.fromRGB(255, 108, 42))
		sparks.Size = NumberSequence.new(0.28, 0)
		sparks.Transparency = NumberSequence.new(0.08, 1)
		sparks.Lifetime = NumberRange.new(0.12, 0.22)
		sparks.Rate = if currentQuality == "Leger" then 4 else 10
		sparks.Speed = NumberRange.new(1.5, 3.6)
		sparks.SpreadAngle = Vector2.new(80, 80)
		sparks.LightEmission = 0.85
		applyFlipbookIfAvailable(sparks, "CartoonFireBlast")
		sparks.Parent = att0
	end

	-- Étincelles de mèche pour la dynamite de BombaBrainrot
	if projKind == "Dynamite" then
		local fuse = Instance.new("ParticleEmitter")
		fuse.Name = "_DynamiteFuseFX"
		fuse.Color = ColorSequence.new(Color3.fromRGB(255, 240, 168), Color3.fromRGB(255, 105, 40))
		fuse.Size = NumberSequence.new(0.36, 0)
		fuse.Transparency = NumberSequence.new(0.05, 1)
		fuse.Lifetime = NumberRange.new(0.14, 0.24)
		fuse.Rate = if currentQuality == "Leger" then 8 else 16
		fuse.Speed = NumberRange.new(1.8, 4.2)
		fuse.SpreadAngle = Vector2.new(95, 95)
		fuse.LightEmission = 0.85
		applyFlipbookIfAvailable(fuse, "CartoonFireBlast")
		fuse.Parent = att0
	end
end

-- Synchronise les émetteurs légers Brûlure (`IsBurning`) et Gel (`IsFrozen`) sur un zombie
local function getZombieTorsoAttachPart(zombieModel: Model): BasePart?
	-- Priorité au corps continu M2 (Mesh_Body) puis aux anciens noms de torse
	local torso = zombieModel:FindFirstChild("Mesh_Body")
		or zombieModel:FindFirstChild("Mesh_Torso")
		or zombieModel:FindFirstChild("Torso")
		or zombieModel.PrimaryPart
		or zombieModel:FindFirstChildWhichIsA("BasePart", true)
	if torso and torso:IsA("BasePart") then
		return torso
	end
	return nil
end

local function syncZombieElementStateFX(zombieModel: Model)
	if not zombieModel.Parent then
		return
	end
	local attachPart = getZombieTorsoAttachPart(zombieModel)
	if not attachPart then
		return
	end
	local withinRange = isWithinDistance(attachPart.Position, VFXConfig.CULL_DISTANCE_STUDS)
	local isBurning = withinRange and zombieModel:GetAttribute("IsBurning") == true
	local isFrozen = withinRange and zombieModel:GetAttribute("IsFrozen") == true

	local burnAtt = attachPart:FindFirstChild("_VFXBurnAtt")
	if isBurning then
		if not burnAtt then
			local att = Instance.new("Attachment")
			att.Name = "_VFXBurnAtt"
			att.Position = Vector3.new(0, 0.5, 0)
			att.Parent = attachPart

			local embers = Instance.new("ParticleEmitter")
			embers.Name = "_VFXBurnFX"
			embers.Color = ColorSequence.new(Color3.fromRGB(255, 240, 168), Color3.fromRGB(255, 105, 40))
			embers.Size = NumberSequence.new(0.42, 0.08)
			embers.Transparency = NumberSequence.new(0.1, 1)
			embers.Lifetime = NumberRange.new(0.28, 0.44)
			embers.Rate = if currentQuality == "Leger" then 5 else 9
			embers.Speed = NumberRange.new(1.4, 3.0)
			embers.SpreadAngle = Vector2.new(35, 35)
			embers.EmissionDirection = Enum.NormalId.Top
			embers.LightEmission = 0.85
			applyFlipbookIfAvailable(embers, "CartoonFireBlast")
			embers.Parent = att
		end
	elseif burnAtt then
		burnAtt:Destroy()
	end

	local freezeAtt = attachPart:FindFirstChild("_VFXFreezeAtt")
	if isFrozen then
		if not freezeAtt then
			local att = Instance.new("Attachment")
			att.Name = "_VFXFreezeAtt"
			att.Position = Vector3.new(0, 0.35, 0)
			att.Parent = attachPart

			local frost = Instance.new("ParticleEmitter")
			frost.Name = "_VFXFreezeFX"
			frost.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(115, 225, 255))
			frost.Size = NumberSequence.new(0.36, 0.06)
			frost.Transparency = NumberSequence.new(0.15, 1)
			frost.Lifetime = NumberRange.new(0.30, 0.50)
			frost.Rate = if currentQuality == "Leger" then 4 else 8
			frost.Speed = NumberRange.new(0.4, 1.4)
			frost.SpreadAngle = Vector2.new(60, 60)
			frost.LightEmission = 0.65
			applyFlipbookIfAvailable(frost, "IceShatter")
			frost.Parent = att
		end
	elseif freezeAtt then
		freezeAtt:Destroy()
	end
end

-- Collecte une seule fois les cibles tintables (SurfaceAppearance / BasePart) d'un zombie
local function getOrBuildZombieFlashTargets(zModel: Model): { ZombieFlashTarget }
	local cached = zombieFlashTargetsCache[zModel]
	if cached then
		return cached
	end
	local targets: { ZombieFlashTarget } = {}
	for _, desc in ipairs(zModel:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Transparency < 0.9 then
			local n = desc.Name
			if n ~= "Root" and n ~= "RootPart" and n ~= "FrontShield" and string.sub(n, 1, 9) ~= "_Mutation" then
				local sa = desc:FindFirstChildWhichIsA("SurfaceAppearance")
				if sa then
					table.insert(targets, { inst = sa, orig = sa.Color })
				else
					table.insert(targets, { inst = desc, orig = desc.Color })
				end
			end
		end
	end
	zombieFlashTargetsCache[zModel] = targets
	if not socketCleanupConns[zModel] then
		socketCleanupConns[zModel] = zModel.Destroying:Connect(function()
			clearModelCaches(zModel)
		end)
	end
	return targets
end

-- Restaure instantanément les couleurs d'origine (SurfaceAppearance.Color / BasePart.Color) d'un zombie
local function restoreZombieFlashColors(zombieModel: Model)
	local state = zombieFlashStates[zombieModel]
	if not state then
		return
	end
	-- Ne jamais annuler la coroutine courante si restoreZombieFlashColors est appelé depuis le timer lui-même
	if state.timerThread and state.timerThread ~= coroutine.running() then
		pcall(task.cancel, state.timerThread)
	end
	state.timerThread = nil
	for _, target in ipairs(state.targets) do
		local inst = target.inst
		if inst.Parent and (inst:IsA("SurfaceAppearance") or inst:IsA("BasePart")) then
			(inst :: any).Color = target.orig
		end
	end
	zombieFlashStates[zombieModel] = nil
end

-- Trouve le zombie le plus proche de `worldPos` parmi les modèles surveillés (<= maxDist studs)
local function findNearestZombieModel(worldPos: Vector3, maxDist: number, includeDead: boolean?): Model?
	local bestModel: Model? = nil
	local bestDist = maxDist
	for zModel in pairs(watchedZombieModels) do
		if zModel.Parent then
			if includeDead == true or zModel:GetAttribute("IsDead") ~= true then
				local root = zModel.PrimaryPart or zModel:FindFirstChildWhichIsA("BasePart")
				local zPos = if root then root.Position else zModel:GetPivot().Position
				local d = (zPos - worldPos).Magnitude
				if d <= bestDist then
					bestDist = d
					bestModel = zModel
				end
			end
		end
	end
	return bestModel
end

-- Flash teinté court sur SurfaceAppearance.Color (0 Highlight, 0 GetDescendants après le 1er hit)
local function flashZombieNearPos(worldPos: Vector3, tintKind: "Normal" | "Crit" | "Shield")
	local profile = getJuiceProfile()
	local alpha = tonumber(profile.zombieHitFlashAlpha) or 0
	local dur = tonumber(profile.zombieHitFlashSec) or 0
	if alpha <= 0.001 or dur <= 0.001 then
		return
	end

	local zModel = findNearestZombieModel(worldPos, 4.8, false)
	if not zModel then
		return
	end

	local tintColor: Color3 = VFXConfig.IMPACT_TINT_COLORS[tintKind] or VFXConfig.IMPACT_TINT_COLORS.Normal
	local state = zombieFlashStates[zModel]
	if not state then
		state = {
			token = 0,
			targets = getOrBuildZombieFlashTargets(zModel),
			timerThread = nil,
		}
		zombieFlashStates[zModel] = state
	end

	state.token += 1
	local myToken = state.token
	-- Ne jamais annuler la coroutine courante si restoreZombieFlashColors est appelé depuis le timer lui-même
	if state.timerThread and state.timerThread ~= coroutine.running() then
		pcall(task.cancel, state.timerThread)
	end
	state.timerThread = nil

	local clampedAlpha = math.clamp(alpha, 0, 1)
	for _, target in ipairs(state.targets) do
		local inst = target.inst
		if inst.Parent then
			(inst :: any).Color = target.orig:Lerp(tintColor, clampedAlpha)
		end
	end

	state.timerThread = task.delay(dur, function()
		local cur = zombieFlashStates[zModel]
		if cur and cur.token == myToken then
			cur.timerThread = nil
			restoreZombieFlashColors(zModel)
		end
	end)
end

-- Effet d'arrivée 3D du Méga-Zombie Boss (100 % côté client dans watchZombieModel, <= 95 st)
local function playBossArrival3D(bossModel: Model, spawnPos: Vector3)
	if announcedBossArrivalVFX[bossModel] then
		return
	end
	if not isWithinDistance(spawnPos, VFXConfig.NETWORK_PROXIMITY_STUDS) then
		return
	end
	if not tryAcquireBudget(true) then
		return
	end
	announcedBossArrivalVFX[bossModel] = true

	local profile = getJuiceProfile()
	local purple = Color3.fromRGB(165, 75, 255)
	local gold = Color3.fromRGB(255, 215, 85)
	local groundPos = Vector3.new(spawnPos.X, math.max(1.12, spawnPos.Y - 0.9), spawnPos.Z)

	spawnShockRingMesh(groundPos, purple, 1.5, if profile.mode == "L5" then 12.0 else 9.8, 0.52)
	if profile.mode ~= "A" then
		spawnShockRingMesh(groundPos + Vector3.new(0, 0.05, 0), gold, 1.0, 6.8, 0.42)
		spawnImpactBurstMesh(spawnPos + Vector3.new(0, 0.8, 0), gold, 0.65, 2.2, 0.32)
		spawnCoreFlash(spawnPos + Vector3.new(0, 0.8, 0), gold, 0.75, 2.6, 0.24)
	end

	local _, att = createVFXAnchor("VFXBossArrival", groundPos + Vector3.new(0, 0.4, 0), 0.52)
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "BossArrivalBurst"
	dust.Color = ColorSequence.new(gold, purple)
	dust.Size = NumberSequence.new(scaleSize(0.55), 0.06)
	dust.Transparency = NumberSequence.new(0.08, 1)
	dust.Lifetime = NumberRange.new(0.24, 0.40)
	dust.Speed = NumberRange.new(5, 11)
	dust.SpreadAngle = Vector2.new(130, 130)
	dust.Drag = 3.5
	dust.LightEmission = 0.8
	dust.Enabled = false
	applyFlipbookIfAvailable(dust, "CartoonImpact")
	dust.Parent = att
	dust:Emit(scaleCount(if profile.mode == "A" then 4 else 8))

	local shakeMult = tonumber(profile.bossShakeMult) or 0
	if profile.mode ~= "A" and shakeMult > 0 then
		triggerCameraMicroShake(spawnPos, 0.22, 0.38 * shakeMult)
	end
end

local function watchZombieModel(zombieInst: Instance, isNewSpawn: boolean?, plotOwnerUserId: number?)
	if not zombieInst:IsA("Model") or not moduleTrove or watchedZombieModels[zombieInst] then
		return
	end
	watchedZombieModels[zombieInst] = true
	syncZombieElementStateFX(zombieInst)

	-- Audio 3D d'apparition zombie (<= 62 st) ou arrivée Boss (VFX 3D + audio dédupliqué avec BossUI)
	if isNewSpawn then
		local root = zombieInst.PrimaryPart or zombieInst:FindFirstChildWhichIsA("BasePart")
		local spawnPos = if root then root.Position else zombieInst:GetPivot().Position
		local zType = tostring(zombieInst:GetAttribute("ZombieType") or zombieInst.Name or "ZombieBasique")
		local localPlayer = currentContext.LocalPlayer or Players.LocalPlayer
		local localUid = if localPlayer then localPlayer.UserId else 0
		if zType == "ZombieBoss" then
			playBossArrival3D(zombieInst, spawnPos)
			local lastBossAt = if localPlayer then tonumber(localPlayer:GetAttribute("__LastBossArrivalAt")) or 0 else 0
			local isOwnerPlot = (plotOwnerUserId ~= nil and plotOwnerUserId == localUid)
			if not isOwnerPlot and not announcedBossModels[zombieInst] and (os.clock() - lastBossAt) >= 2.0 then
				if isWithinDistance(spawnPos, 78) then
					announcedBossModels[zombieInst] = true
					AudioManager.PlayZombieEvent("Spawn", "ZombieBoss", spawnPos)
				end
			end
		elseif isWithinDistance(spawnPos, 62) then
			AudioManager.PlayZombieEvent("Spawn", zType, spawnPos)
		end
	end

	-- Toutes les connexions d'état élémentaire et restauration de flash sont rattachées à zombieTrove
	local zombieTrove = moduleTrove:Extend()
	zombieTrove:Connect(zombieInst:GetAttributeChangedSignal("IsBurning"), function()
		syncZombieElementStateFX(zombieInst)
	end)
	zombieTrove:Connect(zombieInst:GetAttributeChangedSignal("IsFrozen"), function()
		syncZombieElementStateFX(zombieInst)
	end)
	zombieTrove:Connect(zombieInst.Destroying, function()
		restoreZombieFlashColors(zombieInst)
		clearModelCaches(zombieInst)
		watchedZombieModels[zombieInst] = nil
		announcedBossModels[zombieInst] = nil
		announcedBossArrivalVFX[zombieInst] = nil
		if moduleTrove then
			moduleTrove:Pop(zombieTrove)
		end
		zombieTrove:Destroy()
	end)
end

-- ============================================================================
-- VOL 60 FPS DES ORBES AIMANTÉS (BrainCash & ⚙️ Organes)
-- ============================================================================

local function getPlayerTargetRoot(targetPlayer: Player?): BasePart?
	local player = targetPlayer or currentContext.LocalPlayer or Players.LocalPlayer
	local char = if player then player.Character else nil
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	return nil
end

-- Anime à 60 FPS un visuel d'orbe indépendant (client-only) avec pop initial squash/stretch vers le joueur
local function launchOrbFlightToPlayer(
	visualPart: BasePart,
	startPos: Vector3,
	targetPlayer: Player?,
	primaryColor: Color3,
	coreColor: Color3,
	isOwner: boolean,
	orbKind: "Cash" | "Organ",
	amount: number
)
	if not moduleTrove then
		visualPart:Destroy()
		return
	end

	local profile = getJuiceProfile()
	visualPart.Anchored = true
	visualPart.CanCollide = false
	visualPart.CanQuery = false
	visualPart.CanTouch = false
	visualPart.CastShadow = false
	visualPart.LocalTransparencyModifier = 0
	local function sanitizeOrbChild(inst: Instance)
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = false
			inst.CanQuery = false
			inst.CanTouch = false
			inst.CastShadow = false
			inst.LocalTransparencyModifier = 0
		elseif inst:IsA("ProximityPrompt") or inst:IsA("Script") or inst:IsA("LocalScript") then
			inst:Destroy()
		end
	end
	for _, child in ipairs(visualPart:GetChildren()) do
		sanitizeOrbChild(child)
		if child.Parent and child:IsA("Attachment") then
			for _, sub in ipairs(child:GetChildren()) do
				sanitizeOrbChild(sub)
			end
		end
	end
	visualPart.CFrame = CFrame.new(startPos)
	visualPart.Parent = ensureVFXRoot()

	-- Mini-anneau cyan rotatif dédié sur les orbes ⚙️ Organes en Mode B / N5
	local organRing: BasePart? = nil
	if orbKind == "Organ" and profile.mode ~= "A" then
		local ring = Instance.new("Part")
		ring.Name = "OrganOrbRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Material = Enum.Material.Neon
		ring.Color = coreColor
		ring.Transparency = 0.22
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Size = Vector3.new(0.08, 1.55, 1.55)
		ring.CFrame = CFrame.new(startPos) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = ensureVFXRoot()
		organRing = ring
	end

	local att0 = Instance.new("Attachment")
	att0.Name = "_OrbFlightAtt0"
	att0.Position = Vector3.new(0, 0.28, 0)
	att0.Parent = visualPart

	local att1 = Instance.new("Attachment")
	att1.Name = "_OrbFlightAtt1"
	att1.Position = Vector3.new(0, -0.28, 0)
	att1.Parent = visualPart

	if getPreset().allowTrails == true then
		local trail = Instance.new("Trail")
		trail.Name = "_OrbFlightTrail"
		trail.Attachment0 = att0
		trail.Attachment1 = att1
		trail.FaceCamera = true
		trail.Lifetime = 0.24
		trail.MinLength = 0.05
		trail.LightEmission = 0.85
		trail.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, coreColor),
			ColorSequenceKeypoint.new(0.45, primaryColor),
			ColorSequenceKeypoint.new(1, primaryColor),
		})
		trail.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		trail.WidthScale = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		local dripTex = if orbKind == "Organ" then VFXAssets.Trails.EnergyRibbon else VFXAssets.Trails.AcidDrip
		if type(dripTex) == "string" and dripTex ~= "" then
			trail.Texture = dripTex
			trail.TextureMode = Enum.TextureMode.Stretch
		end
		trail.Parent = visualPart
	end

	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "_OrbFlightSparkles"
	sparkles.Color = ColorSequence.new(coreColor, primaryColor)
	sparkles.Size = NumberSequence.new(scaleSize(0.42), 0.04)
	sparkles.Transparency = NumberSequence.new(0.08, 1)
	sparkles.Lifetime = NumberRange.new(0.18, 0.30)
	sparkles.Rate = if currentQuality == "Leger" then 8 else 16
	sparkles.Speed = NumberRange.new(0.8, 2.2)
	sparkles.SpreadAngle = Vector2.new(90, 90)
	sparkles.LightEmission = 0.9
	applyFlipbookIfAvailable(sparkles, "SparkleBubble")
	sparkles.Parent = att0

	local initialRoot = getPlayerTargetRoot(targetPlayer)
	local lastTargetPos = if initialRoot
		then initialRoot.Position + Vector3.new(0, 0.6, 0)
		else startPos + Vector3.new(0, 2, 0)
	local initialDist = (lastTargetPos - startPos).Magnitude
	local duration = math.clamp(initialDist / 42, 0.32, 0.58)
	local baseSize = visualPart.Size
	local popArcMin = tonumber(profile.orbArcPopHeight) or 1.4
	local arcHeight = math.max(popArcMin, math.clamp(initialDist * 0.16, 1.4, 3.8))
	local sideOffset = (if math.random() > 0.5 then 1 else -1) * math.clamp(initialDist * 0.10, 0.8, 2.6)
	local toTarget = lastTargetPos - startPos
	local horiz = Vector3.new(toTarget.X, 0, toTarget.Z)
	local perp = if horiz.Magnitude > 0.1 then Vector3.new(-horiz.Z, 0, horiz.X).Unit else Vector3.new(1, 0, 0)

	Debris:AddItem(visualPart, duration + 0.35)
	local ownerModuleTrove = moduleTrove
	local flightTrove = ownerModuleTrove:Extend()
	flightTrove:Add(visualPart)
	if organRing then
		Debris:AddItem(organRing, duration + 0.35)
		flightTrove:Add(organRing)
	end

	local elapsed = 0
	local function cleanupFlight()
		if moduleTrove == ownerModuleTrove and moduleTrove ~= nil then
			moduleTrove:Pop(flightTrove)
		end
		flightTrove:Destroy()
	end
	table.insert(activeRenderJobs, {
		step = function(dt: number): boolean
			if not visualPart.Parent or moduleTrove ~= ownerModuleTrove then
				cleanupFlight()
				return false
			end
			elapsed += dt
			local u = math.clamp(elapsed / duration, 0, 1)

			local liveRoot = getPlayerTargetRoot(targetPlayer)
			if liveRoot then
				lastTargetPos = liveRoot.Position + Vector3.new(0, 0.6, 0)
			end

			-- Pop initial vers le haut avec squash & stretch (u < 0.24) puis courbe aimantée accélérée
			local eased = u * u * (2.2 - 1.2 * u)
			local bell = math.sin(u * math.pi)
			local popImpulse = if u < 0.24 then math.sin((u / 0.24) * math.pi) * (popArcMin * 0.45) else 0
			local pos = startPos:Lerp(lastTargetPos, eased)
				+ Vector3.new(0, bell * arcHeight + popImpulse, 0)
				+ perp * (bell * sideOffset)

			local stretchY = if u < 0.24 and profile.mode ~= "A" then 1 + 0.38 * math.sin((u / 0.24) * math.pi) else 1
			local squashXZ = if stretchY > 1 then 1 / math.sqrt(stretchY) else 1
			local shrink = if u > 0.82 then 1 - ((u - 0.82) / 0.18) * 0.45 else 1
			visualPart.Size = Vector3.new(baseSize.X * squashXZ, baseSize.Y * stretchY, baseSize.Z * squashXZ) * shrink
			visualPart.CFrame = CFrame.new(pos) * CFrame.Angles(elapsed * 2.5, elapsed * 7.5, 0)

			if organRing and organRing.Parent then
				organRing.CFrame = CFrame.new(pos) * CFrame.Angles(elapsed * 6.0, elapsed * 8.5, math.rad(90))
				organRing.Transparency = if u > 0.82 then 0.22 + ((u - 0.82) / 0.18) * 0.78 else 0.22
			end

			if u >= 1 then
				if tryAcquireBudget(false) then
					spawnCoreFlash(pos, coreColor, scaleSize(0.32), scaleSize(1.05), 0.14)
				end
				-- STRICTEMENT réservé au propriétaire local (jamais de pulse HUD sur l'orbe d'un voisin)
				if isOwner == true and currentContext.OnOrbHudCollect then
					currentContext.OnOrbHudCollect(orbKind, amount, pos)
				end
				cleanupFlight()
				return false
			end
			return true
		end,
		onCleanup = cleanupFlight,
	})
end

-- Observe le portail du cimetière (`Environment/Graveyard`) et synchronise `_GraveyardSparksFX`
local function hookGraveyardModel(graveyard: Instance, plotModel: Instance)
	if not moduleTrove or not markHooked(graveyard) then
		return
	end

	local attachBase = graveyard:FindFirstChild("GraveyardGround")
		or (if graveyard:IsA("Model") then graveyard.PrimaryPart else nil)
		or graveyard:FindFirstChildWhichIsA("BasePart", true)
	if not attachBase or not attachBase:IsA("BasePart") then
		return
	end

	local existingAtt = attachBase:FindFirstChild("_GraveyardSparksAtt")
	if existingAtt then
		existingAtt:Destroy()
	end
	local gAtt = Instance.new("Attachment")
	gAtt.Name = "_GraveyardSparksAtt"
	gAtt.Position = Vector3.new(0, 2.2, 0)
	gAtt.Parent = attachBase

	local gSparks = Instance.new("ParticleEmitter")
	gSparks.Name = "_GraveyardSparksFX"
	gSparks.Color = ColorSequence.new(Color3.fromRGB(210, 125, 255), Color3.fromRGB(165, 75, 255))
	gSparks.Size = NumberSequence.new(0.38, 0.05)
	gSparks.Transparency = NumberSequence.new(0.22, 1)
	gSparks.Lifetime = NumberRange.new(0.7, 1.25)
	gSparks.Rate = if currentQuality == "Leger" then 3 else 7
	gSparks.Speed = NumberRange.new(1.8, 4.0)
	gSparks.EmissionDirection = Enum.NormalId.Top
	gSparks.SpreadAngle = Vector2.new(45, 45)
	gSparks.LightEmission = 0.85
	applyFlipbookIfAvailable(gSparks, "SparkleBubble")
	gSparks.Parent = gAtt

	local entry = {
		plot = plotModel,
		emitter = gSparks,
		pos = attachBase.Position,
	}
	table.insert(graveyardEntries, entry)

	local function syncGraveyard()
		if not gSparks.Parent then
			return
		end
		local active = plotModel:GetAttribute("WaveActive") == true
		gSparks.Rate = if currentQuality == "Leger" then 3 else 7
		gSparks.Enabled = active and isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
	end
	syncGraveyard()
	moduleTrove:Connect(plotModel:GetAttributeChangedSignal("WaveActive"), syncGraveyard)
end

-- Observe une parcelle (enfants existants + futurs via `ChildAdded`) pour projectiles, zombies, orbes, plantes et cimetière
local function bindPlotWatchers(plotModel: Instance)
	if not moduleTrove or not markHooked(plotModel) then
		return
	end

	local function hookProjectilesFolder(projectilesFolder: Instance)
		if not moduleTrove or not markHooked(projectilesFolder) then
			return
		end
		for _, existingProj in ipairs(projectilesFolder:GetChildren()) do
			attachProjectileTrail(existingProj)
		end
		moduleTrove:Connect(projectilesFolder.ChildAdded, function(child: Instance)
			attachProjectileTrail(child)
		end)
	end

	local function hookZombiesFolder(zombiesFolder: Instance)
		if not moduleTrove or not markHooked(zombiesFolder) then
			return
		end
		local plotOwnerUid = tonumber(plotModel:GetAttribute("OwnerUserId"))
		for _, existingZombie in ipairs(zombiesFolder:GetChildren()) do
			watchZombieModel(existingZombie, false, plotOwnerUid)
		end
		moduleTrove:Connect(zombiesFolder.ChildAdded, function(child: Instance)
			watchZombieModel(child, true, tonumber(plotModel:GetAttribute("OwnerUserId")))
		end)
	end

	local function watchOrbPart(orbInst: Instance)
		if not orbInst:IsA("BasePart") or not moduleTrove or not markHooked(orbInst) then
			return
		end

		local orbTrove = moduleTrove:Extend()
		local launched = false

		local function tryLaunchMagnetFlight()
			if launched or not orbInst.Parent or orbInst:GetAttribute("Magnetizing") ~= true then
				return
			end

			local localPlayer = currentContext.LocalPlayer or Players.LocalPlayer
			local localUserId = if localPlayer then localPlayer.UserId else 0
			local ownerId = tonumber(orbInst:GetAttribute("OwnerUserId"))
			local isOwner = (ownerId ~= nil and ownerId == localUserId)
			local withinRange = isWithinDistance(orbInst.Position, VFXConfig.CULL_DISTANCE_STUDS)
			if not isOwner and not withinRange then
				return
			end

			launched = true
			AudioManager.Play3D("Orb_Magnet", orbInst.Position)
			local isGolden = (orbInst:GetAttribute("IsGolden") == true)
				or (orbInst.Name == "BigTreasureCashOrb")
				or (orbInst:GetAttribute("SourceSpecies") == "TrefleStonks")
			local primaryCol = if isGolden then Color3.fromRGB(255, 215, 45) else Color3.fromRGB(255, 224, 72)
			local coreCol = if isGolden then Color3.fromRGB(255, 250, 185) else Color3.fromRGB(255, 245, 165)
			if isGolden and tryAcquireBudget(false) then
				local _, gAtt = createVFXAnchor("VFXTrefleOrbShimmer", orbInst.Position, 0.34)
				local shimmer = Instance.new("ParticleEmitter")
				shimmer.Name = "GoldenOrbShimmer"
				shimmer.Color = ColorSequence.new(coreCol, primaryCol)
				shimmer.Size = NumberSequence.new(scaleSize(0.36), 0.04)
				shimmer.Transparency = NumberSequence.new(0.08, 1)
				shimmer.Lifetime = NumberRange.new(0.18, 0.30)
				shimmer.Speed = NumberRange.new(2.2, 4.8)
				shimmer.SpreadAngle = Vector2.new(95, 95)
				shimmer.LightEmission = 0.85
				shimmer.Enabled = false
				applyFlipbookIfAvailable(shimmer, "SparkleBubble")
				shimmer.Parent = gAtt
				shimmer:Emit(math.min(4, scaleCount(4)))
			end

			-- Clone avant de masquer localement l'orbe serveur (ainsi le vol continue si le serveur détruit orb.part à <= 8 st)
			local visualClone: BasePart
			local okClone, cloned = pcall(function()
				return orbInst:Clone()
			end)
			if okClone and cloned and cloned:IsA("BasePart") then
				visualClone = cloned
				if isGolden then
					visualClone.Color = primaryCol
				end
			else
				local fallback = Instance.new("Part")
				fallback.Name = "ClientCashOrbVisual"
				fallback.Shape = Enum.PartType.Ball
				fallback.Material = Enum.Material.Neon
				fallback.Color = primaryCol
				fallback.Size = orbInst.Size
				visualClone = fallback
			end

			-- Masque localement l'orbe serveur et ses enfants (0 GetDescendants par collecte)
			orbInst.LocalTransparencyModifier = 1
			local function hideOrbChild(inst: Instance)
				if inst:IsA("BasePart") then
					inst.LocalTransparencyModifier = 1
				elseif
					inst:IsA("ParticleEmitter")
					or inst:IsA("BillboardGui")
					or inst:IsA("Light")
					or inst:IsA("Trail")
					or inst:IsA("Beam")
				then
					inst.Enabled = false
				end
			end
			for _, child in ipairs(orbInst:GetChildren()) do
				hideOrbChild(child)
				if child:IsA("Attachment") then
					for _, sub in ipairs(child:GetChildren()) do
						hideOrbChild(sub)
					end
				end
			end

			local targetPlayer = if ownerId then Players:GetPlayerByUserId(ownerId) else nil
			local orbAmount = math.max(0, math.floor(tonumber(orbInst:GetAttribute("OrbValue")) or 0))
			launchOrbFlightToPlayer(
				visualClone,
				orbInst.Position,
				targetPlayer or localPlayer,
				primaryCol,
				coreCol,
				isOwner,
				"Cash",
				orbAmount
			)

			if moduleTrove then
				moduleTrove:Pop(orbTrove)
			end
			orbTrove:Destroy()
		end

		orbTrove:Connect(orbInst:GetAttributeChangedSignal("Magnetizing"), tryLaunchMagnetFlight)
		orbTrove:Connect(orbInst.Destroying, function()
			hookedInstances[orbInst] = nil
			if moduleTrove then
				moduleTrove:Pop(orbTrove)
			end
			orbTrove:Destroy()
		end)
		tryLaunchMagnetFlight()
	end

	local function hookOrbsFolder(orbsFolder: Instance)
		if not moduleTrove or not markHooked(orbsFolder) then
			return
		end
		for _, existingOrb in ipairs(orbsFolder:GetChildren()) do
			watchOrbPart(existingOrb)
		end
		moduleTrove:Connect(orbsFolder.ChildAdded, function(child: Instance)
			if child:IsA("BasePart") then
				if isWithinDistance(child.Position) and tryAcquireBudget(false) then
					-- Pop d'apparition d'Orbe Solaire
					spawnCoreFlash(child.Position, Color3.fromRGB(255, 224, 72), 0.6, 2.2, 0.24)
					local _, att = createVFXAnchor("VFXOrbSpawnPop", child.Position, 0.36)
					local pop = Instance.new("ParticleEmitter")
					pop.Name = "OrbSpawnSparkles"
					pop.Color = ColorSequence.new(Color3.fromRGB(255, 245, 175), Color3.fromRGB(255, 215, 65))
					pop.Size = NumberSequence.new(0.45, 0.08)
					pop.Transparency = NumberSequence.new(0.05, 1)
					pop.Lifetime = NumberRange.new(0.20, 0.34)
					pop.Speed = NumberRange.new(2.5, 5.5)
					pop.SpreadAngle = Vector2.new(120, 120)
					pop.LightEmission = 0.85
					pop.Enabled = false
					applyFlipbookIfAvailable(pop, "SparkleBubble")
					pop.Parent = att
					pop:Emit(scaleCount(4))
				end
				watchOrbPart(child)
			end
		end)
	end

	local function watchPlantModel(plantInst: Instance)
		if not plantInst:IsA("Model") or not moduleTrove or not markHooked(plantInst) then
			return
		end

		local plantTrove = moduleTrove:Extend()
		local glowEntry: { plant: Model, emitter: ParticleEmitter, light: PointLight, pos: Vector3 }? = nil
		local setupStarted = false

		local function syncHarvestGlow()
			if not glowEntry or not plantInst.Parent then
				return
			end
			local ready = plantInst:GetAttribute("HarvestReady") == true
			local attachParent = glowEntry.emitter.Parent
			if
				attachParent
				and attachParent:IsA("Attachment")
				and attachParent.Parent
				and attachParent.Parent:IsA("BasePart")
			then
				glowEntry.pos = attachParent.Parent.Position
			end
			local enabled = ready and isWithinDistance(glowEntry.pos, VFXConfig.CULL_DISTANCE_STUDS)
			glowEntry.emitter.Rate = if currentQuality == "Leger" then 2 else 4
			glowEntry.emitter.Enabled = enabled
			glowEntry.light.Enabled = enabled
		end

		local function ensureGlowSetup()
			if setupStarted or not plantInst.Parent then
				return
			end
			local attachPart = plantInst:FindFirstChild("Core")
				or plantInst:FindFirstChild("Root")
				or plantInst.PrimaryPart
				or plantInst:FindFirstChildWhichIsA("BasePart", true)
			if not attachPart or not attachPart:IsA("BasePart") then
				return
			end
			setupStarted = true

			local existingAtt = attachPart:FindFirstChild("_VFXHarvestGlowAtt")
			if existingAtt then
				existingAtt:Destroy()
			end
			local att = Instance.new("Attachment")
			att.Name = "_VFXHarvestGlowAtt"
			att.Position = Vector3.new(0, 1.4, 0)
			att.Parent = attachPart
			plantTrove:Add(att)

			-- Lueur dorée discrète `HarvestReady` (SparkleBubble + PointLight douce, jamais Highlight)
			local sparkles = Instance.new("ParticleEmitter")
			sparkles.Name = "_VFXHarvestSparkleFX"
			sparkles.Color = ColorSequence.new(Color3.fromRGB(255, 248, 180), Color3.fromRGB(255, 212, 52))
			sparkles.Size = NumberSequence.new(0.28, 0.04)
			sparkles.Transparency = NumberSequence.new(0.25, 1)
			sparkles.Lifetime = NumberRange.new(0.55, 0.92)
			sparkles.Rate = if currentQuality == "Leger" then 2 else 4
			sparkles.Speed = NumberRange.new(0.6, 1.5)
			sparkles.EmissionDirection = Enum.NormalId.Top
			sparkles.SpreadAngle = Vector2.new(65, 65)
			sparkles.LightEmission = 0.85
			sparkles.Enabled = false
			applyFlipbookIfAvailable(sparkles, "SparkleBubble")
			sparkles.Parent = att

			local pointLight = Instance.new("PointLight")
			pointLight.Name = "_VFXHarvestLight"
			pointLight.Color = Color3.fromRGB(255, 215, 75)
			pointLight.Brightness = 0.75
			pointLight.Range = 7
			pointLight.Shadows = false
			pointLight.Enabled = false
			pointLight.Parent = att

			glowEntry = {
				plant = plantInst,
				emitter = sparkles,
				light = pointLight,
				pos = attachPart.Position,
			}
			table.insert(harvestGlowEntries, glowEntry)
			syncHarvestGlow()
		end

		ensureGlowSetup()
		if not setupStarted then
			plantTrove:Connect(plantInst.ChildAdded, function()
				ensureGlowSetup()
			end)
		end

		plantTrove:Connect(plantInst:GetAttributeChangedSignal("HarvestReady"), function()
			if not setupStarted then
				ensureGlowSetup()
			end
			syncHarvestGlow()
		end)

		plantTrove:Connect(plantInst.Destroying, function()
			hookedInstances[plantInst] = nil
			if glowEntry then
				for idx = #harvestGlowEntries, 1, -1 do
					if harvestGlowEntries[idx] == glowEntry then
						table.remove(harvestGlowEntries, idx)
						break
					end
				end
				glowEntry = nil
			end
			if moduleTrove then
				moduleTrove:Pop(plantTrove)
			end
			plantTrove:Destroy()
		end)
	end

	local function hookPlantsFolder(plantsFolder: Instance)
		if not moduleTrove or not markHooked(plantsFolder) then
			return
		end
		for _, existingPlant in ipairs(plantsFolder:GetChildren()) do
			watchPlantModel(existingPlant)
		end
		moduleTrove:Connect(plantsFolder.ChildAdded, function(child: Instance)
			watchPlantModel(child)
		end)
	end

	local function hookEnvironmentFolder(envFolder: Instance)
		if not moduleTrove or not markHooked(envFolder) then
			return
		end
		local existingGraveyard = envFolder:FindFirstChild("Graveyard")
		if existingGraveyard then
			hookGraveyardModel(existingGraveyard, plotModel)
		end
		moduleTrove:Connect(envFolder.ChildAdded, function(sub: Instance)
			if sub.Name == "Graveyard" then
				hookGraveyardModel(sub, plotModel)
			end
		end)
	end

	local function handlePlotChild(child: Instance)
		local name = child.Name
		if name == "Projectiles" then
			hookProjectilesFolder(child)
		elseif name == "Zombies" then
			hookZombiesFolder(child)
		elseif name == "Orbs" then
			hookOrbsFolder(child)
		elseif name == "Plants" then
			hookPlantsFolder(child)
		elseif name == "Environment" then
			hookEnvironmentFolder(child)
		end
	end

	for _, existingChild in ipairs(plotModel:GetChildren()) do
		handlePlotChild(existingChild)
	end
	moduleTrove:Connect(plotModel.ChildAdded, handlePlotChild)
end

local function refreshAllGraveyardSparks()
	for idx = #graveyardEntries, 1, -1 do
		local entry = graveyardEntries[idx]
		if not entry.plot.Parent or not entry.emitter.Parent then
			table.remove(graveyardEntries, idx)
		else
			local active = entry.plot:GetAttribute("WaveActive") == true
			entry.emitter.Rate = if currentQuality == "Leger" then 3 else 7
			entry.emitter.Enabled = active and isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
		end
	end
end

local function refreshAllHarvestGlows()
	for idx = #harvestGlowEntries, 1, -1 do
		local entry = harvestGlowEntries[idx]
		if not entry.plant.Parent or not entry.emitter.Parent or not entry.light.Parent then
			table.remove(harvestGlowEntries, idx)
		else
			local ready = entry.plant:GetAttribute("HarvestReady") == true
			local enabled = ready and isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
			entry.emitter.Rate = if currentQuality == "Leger" then 2 else 4
			entry.emitter.Enabled = enabled
			entry.light.Enabled = enabled
		end
	end
end

-- API Publique : définit la qualité VFX ("Eleve" | "Leger")
function VFXManager.SetQuality(mode: VFXQuality)
	if mode ~= "Eleve" and mode ~= "Leger" then
		return
	end
	currentQuality = mode
	refreshAllGraveyardSparks()
	refreshAllHarvestGlows()
end

-- API Publique : retourne la qualité VFX courante
function VFXManager.GetQuality(): VFXQuality
	return currentQuality
end

-- API Publique : compte le nombre d'effets 3D temporaires actifs dans Workspace.__ClientVFX
function VFXManager.GetActiveVFXCount(): number
	local folder = Workspace:FindFirstChild(VFX_ROOT_NAME)
	if folder then
		return #folder:GetChildren()
	end
	return 0
end

-- API Publique : joue un impact de projectile / élément / espèce à `worldPos`
function VFXManager.PlayImpact(worldPos: Vector3, element: string?, speciesId: string?, color: Color3?, kind: string?)
	if not isWithinDistance(worldPos) then
		return
	end
	local isPriority = (kind == "X" or kind == "Explosion" or kind == "Crit")
	if not tryAcquireBudget(isPriority) then
		return
	end

	local style = resolveElementStyle(element, speciesId, color)
	if kind == "P" then
		-- Mort / flétrissement express de plante : éclats de feuilles translucides + pop discret (0 fumée opaque)
		local wiltCol = Color3.fromRGB(115, 225, 88)
		local wiltCore = Color3.fromRGB(230, 255, 195)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.4, 0), wiltCore, scaleSize(0.36), scaleSize(1.25), 0.16)
		local _, popAtt = createVFXAnchor("VFXPlantDeath", worldPos + Vector3.new(0, 1.5, 0), 0.36)
		local petals = Instance.new("ParticleEmitter")
		petals.Name = "PlantWiltScatter"
		petals.Color = ColorSequence.new(wiltCore, style.primary or wiltCol)
		petals.Size = NumberSequence.new(scaleSize(0.45), 0.05)
		petals.Transparency = NumberSequence.new(0.10, 1)
		petals.Lifetime = NumberRange.new(0.20, 0.32)
		petals.Speed = NumberRange.new(3.2, 6.4)
		petals.SpreadAngle = Vector2.new(120, 120)
		petals.Acceleration = Vector3.new(0, -14, 0)
		petals.LightEmission = 0.55
		petals.Enabled = false
		applyFlipbookIfAvailable(petals, "SparkleBubble")
		petals.Parent = popAtt
		petals:Emit(math.min(6, scaleCount(5)))
		return
	end
	if element == "Acide" or speciesId == "ChampiAcide" or kind == "Acid" then
		playAcidImpact(worldPos, style, speciesId, kind)
		return
	end

	playStandardOrElementalImpact(worldPos, style, kind, nil)
end

-- API Publique : flash de bouche de canon (0 paquet réseau supplémentaire, Tier 3+)
function VFXManager.PlayMuzzleFlash(model: Model, socketTag: string?, element: string?, speciesId: string?)
	if not model or not model.Parent then
		return
	end
	local worldPos = getCachedFireSocketPosition(model, socketTag)
	if not isWithinDistance(worldPos) or not tryAcquireBudget(false) then
		return
	end
	local style = resolveElementStyle(element, speciesId, nil)
	local spec = VFXConfig.MUZZLE_SOCKETS[socketTag or "Muzzle"] or VFXConfig.MUZZLE_SOCKETS.Muzzle
	local flashSize = scaleSize(spec.flashSize)
	spawnCoreFlash(worldPos, style.core, 0.35 * flashSize, 1.15 * flashSize, 0.12)

	local _, att = createVFXAnchor("VFXMuzzle", worldPos, 0.22)
	local muzzle = Instance.new("ParticleEmitter")
	muzzle.Name = "MuzzlePop"
	muzzle.Color = ColorSequence.new(style.core, style.primary)
	muzzle.Size = NumberSequence.new(0.70 * flashSize, 1.25 * flashSize)
	muzzle.Transparency = NumberSequence.new(0.04, 1)
	muzzle.Lifetime = NumberRange.new(0.10, 0.16)
	muzzle.Speed = NumberRange.new(0.6, 2.2)
	muzzle.Rotation = NumberRange.new(0, 360)
	muzzle.LightEmission = 0.85
	muzzle.ZOffset = 0.5
	muzzle.Enabled = false
	applyFlipbookIfAvailable(muzzle, "MuzzlePop")
	muzzle.Parent = att
	muzzle:Emit(scaleCount(2))

	local muzzleSparks = Instance.new("ParticleEmitter")
	muzzleSparks.Name = "MuzzleSparks"
	muzzleSparks.Color = ColorSequence.new(style.core, style.primary)
	muzzleSparks.Size = NumberSequence.new(0.18 * flashSize, 0)
	muzzleSparks.Transparency = NumberSequence.new(0.05, 1)
	muzzleSparks.Lifetime = NumberRange.new(0.09, 0.16)
	muzzleSparks.Speed = NumberRange.new(3.5, 6.5)
	muzzleSparks.SpreadAngle = Vector2.new(55, 55)
	muzzleSparks.LightEmission = 0.85
	muzzleSparks.Enabled = false
	muzzleSparks.Parent = att
	muzzleSparks:Emit(scaleCount(4))
end

-- Effet Bouclier ZombieBouclier (Blocage cyan métallique ou Bris radial IceShatter + éclats cyan-blanc)
local function playShieldBlockOrShatter(worldPos: Vector3, broken: boolean)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z)
	local cyan = Color3.fromRGB(80, 215, 255)
	local iceCyan = Color3.fromRGB(145, 238, 255)
	local ringCol = if broken then iceCyan else cyan
	spawnShockRingMesh(groundPos, ringCol, 0.7, if broken then 4.8 else 2.8, if broken then 0.34 else 0.28)
	spawnCoreFlash(worldPos, Color3.fromRGB(235, 252, 255), 0.42, if broken then 2.0 else 1.25, 0.18)

	if broken then
		spawnImpactBurstMesh(worldPos, iceCyan, 0.38, 1.45, 0.24)
	end

	local _, att = createVFXAnchor(if broken then "VFXShieldBreak" else "VFXShieldBlock", worldPos, 0.42)
	if broken then
		local shatter = Instance.new("ParticleEmitter")
		shatter.Name = "ShieldShatterFlipbook"
		shatter.Color = ColorSequence.new(Color3.new(1, 1, 1), iceCyan)
		shatter.Size = NumberSequence.new(1.3, 2.7)
		shatter.Transparency = NumberSequence.new(0.05, 1)
		shatter.Lifetime = NumberRange.new(0.22, 0.35)
		shatter.Speed = NumberRange.new(0, 0.6)
		shatter.Rotation = NumberRange.new(0, 360)
		shatter.LightEmission = 0.85
		shatter.Enabled = false
		applyFlipbookIfAvailable(shatter, "IceShatter")
		shatter.Parent = att
		shatter:Emit(scaleCount(3))
	end

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = if broken then "ShieldShatterShards" else "ShieldSparks"
	sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), ringCol)
	sparks.Size = NumberSequence.new(if broken then 0.34 else 0.22, 0)
	sparks.Transparency = NumberSequence.new(0.04, 1)
	sparks.Lifetime = NumberRange.new(0.16, if broken then 0.35 else 0.24)
	sparks.Speed = NumberRange.new(if broken then 7 else 4, if broken then 13 else 7.5)
	sparks.SpreadAngle = Vector2.new(if broken then 115 else 150, if broken then 115 else 150)
	sparks.Drag = 4
	sparks.LightEmission = 0.85
	sparks.Enabled = false
	if broken then
		applyFlipbookIfAvailable(sparks, "IceShatter")
	end
	sparks.Parent = att
	sparks:Emit(scaleCount(if broken then 12 else 5))
end

-- Collecte une seule fois les BaseParts visibles d'un zombie (hors Root / RootPart)
local function getZombieVisibleParts(zModel: Model): { BasePart }
	local cached = zombieVisiblePartsCache[zModel]
	if cached then
		return cached
	end
	local parts: { BasePart } = {}
	for _, desc in ipairs(zModel:GetDescendants()) do
		if desc:IsA("BasePart") then
			local n = desc.Name
			if n ~= "Root" and n ~= "RootPart" and desc.Transparency < 1 then
				table.insert(parts, desc)
			end
		end
	end
	zombieVisiblePartsCache[zModel] = parts
	if not socketCleanupConns[zModel] then
		socketCleanupConns[zModel] = zModel.Destroying:Connect(function()
			clearModelCaches(zModel)
		end)
	end
	return parts
end

-- Fondu progressif (~0.20 s) via LocalTransparencyModifier + léger enfoncement + micro burst en fin de mort (0 ScaleTo)
local function scheduleZombieDeathShrinkPop(worldPos: Vector3)
	local profile = getJuiceProfile()
	if (tonumber(profile.zombieDeathPopScale) or 0) < 0.8 then
		return
	end
	local zModel = findNearestZombieModel(worldPos, 5.2, true)
	if not zModel or not zModel.Parent then
		return
	end
	restoreZombieFlashColors(zModel)
	local parts = getZombieVisibleParts(zModel)

	local ownerTrove = moduleTrove
	task.delay(0.62, function()
		if not zModel.Parent or moduleTrove ~= ownerTrove or not ownerTrove then
			return
		end
		local startPivot = zModel:GetPivot()
		local elapsed = 0
		local dur = 0.20
		table.insert(activeRenderJobs, {
			step = function(dt: number): boolean
				if not zModel.Parent or moduleTrove ~= ownerTrove then
					return false
				end
				elapsed += dt
				local u = math.clamp(elapsed / dur, 0, 1)
				if u >= 0.28 then
					local k = (u - 0.28) / 0.72
					for _, part in ipairs(parts) do
						if part.Parent then
							part.LocalTransparencyModifier = k
						end
					end
					pcall(function()
						zModel:PivotTo(startPivot * CFrame.new(0, -0.55 * k, 0))
					end)
				end
				if u >= 1 then
					local burstPos = startPivot.Position + Vector3.new(0, 0.5, 0)
					if isWithinDistance(burstPos) and tryAcquireBudget(false) then
						local _, popAtt = createVFXAnchor("VFXZombieFadePop", burstPos, 0.30)
						local burst = Instance.new("ParticleEmitter")
						burst.Name = "DeathFadeSparkles"
						burst.Color = ColorSequence.new(Color3.fromRGB(220, 255, 200), Color3.fromRGB(145, 235, 130))
						burst.Size = NumberSequence.new(scaleSize(0.34), 0.04)
						burst.Transparency = NumberSequence.new(0.08, 1)
						burst.Lifetime = NumberRange.new(0.16, 0.28)
						burst.Speed = NumberRange.new(2.5, 6.0)
						burst.SpreadAngle = Vector2.new(140, 140)
						burst.LightEmission = 0.75
						burst.Enabled = false
						applyFlipbookIfAvailable(burst, "SparkleBubble")
						burst.Parent = popAtt
						burst:Emit(scaleCount(4))
					end
					return false
				end
				return true
			end,
			onCleanup = nil,
		})
	end)
end

-- Mort de zombie (Boss purple-or, Trésor pluie dorée, Standard pop vert-gris sans brouillard)
local function playZombieDeathFX(worldPos: Vector3, zombieType: string?)
	local profile = getJuiceProfile()
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z)
	scheduleZombieDeathShrinkPop(worldPos)

	if zombieType == "ZombieBoss" then
		spawnShockRingMesh(groundPos, Color3.fromRGB(165, 75, 255), 1.4, 9.5, 0.52)
		spawnShockRingMesh(groundPos + Vector3.new(0, 0.04, 0), Color3.fromRGB(255, 215, 65), 1.0, 6.8, 0.42)
		spawnImpactBurstMesh(worldPos, Color3.fromRGB(255, 215, 65), 0.75, 2.6, 0.35)
		spawnCoreFlash(worldPos, Color3.fromRGB(255, 235, 130), scaleSize(0.9), scaleSize(3.4), 0.28)
		local shakeMult = tonumber(profile.bossShakeMult) or 0
		if shakeMult > 0 then
			triggerCameraMicroShake(worldPos, 0.22, 0.34 * shakeMult)
		end
		local _, att = createVFXAnchor("VFXBossDeath", worldPos, 0.60)
		local wave = Instance.new("ParticleEmitter")
		wave.Name = "BossDeathRing"
		wave.Color = ColorSequence.new(Color3.fromRGB(255, 215, 65), Color3.fromRGB(165, 75, 255))
		wave.Size = NumberSequence.new(scaleSize(1.8), scaleSize(5.2))
		wave.Transparency = NumberSequence.new(0.08, 1)
		wave.Lifetime = NumberRange.new(0.30, 0.44)
		wave.Speed = NumberRange.new(0, 0)
		wave.LightEmission = 0.8
		wave.Enabled = false
		applyFlipbookIfAvailable(wave, "ShockRing")
		wave.Parent = att
		wave:Emit(1)

		local goldSparkles = Instance.new("ParticleEmitter")
		goldSparkles.Name = "BossDeathSparkles"
		goldSparkles.Color = ColorSequence.new(Color3.fromRGB(255, 230, 90), Color3.fromRGB(210, 75, 255))
		goldSparkles.Size = NumberSequence.new(scaleSize(0.55), 0)
		goldSparkles.Transparency = NumberSequence.new(0.05, 1)
		goldSparkles.Lifetime = NumberRange.new(0.30, 0.52)
		goldSparkles.Speed = NumberRange.new(5, 12)
		goldSparkles.SpreadAngle = Vector2.new(180, 180)
		goldSparkles.Drag = 3.5
		goldSparkles.LightEmission = 0.85
		goldSparkles.Enabled = false
		applyFlipbookIfAvailable(goldSparkles, "SparkleBubble")
		goldSparkles.Parent = att
		goldSparkles:Emit(scaleCount(10))
	elseif zombieType == "ZombieTresor" then
		spawnShockRingMesh(groundPos, Color3.fromRGB(255, 224, 54), 0.8, 4.6, 0.36)
		spawnCoreFlash(worldPos, Color3.fromRGB(255, 245, 170), scaleSize(0.65), scaleSize(2.2), 0.22)
		local _, att = createVFXAnchor("VFXTreasureDeath", worldPos, 0.50)
		local shower = Instance.new("ParticleEmitter")
		shower.Name = "TreasureCoinShower"
		shower.Color = ColorSequence.new(Color3.fromRGB(255, 245, 170), Color3.fromRGB(255, 210, 45))
		shower.Size = NumberSequence.new(scaleSize(0.48), 0.12)
		shower.Transparency = NumberSequence.new(0.04, 1)
		shower.Lifetime = NumberRange.new(0.28, 0.44)
		shower.Speed = NumberRange.new(5, 10)
		shower.SpreadAngle = Vector2.new(75, 75)
		shower.EmissionDirection = Enum.NormalId.Top
		shower.Acceleration = Vector3.new(0, -14, 0)
		shower.LightEmission = 0.85
		shower.Enabled = false
		applyFlipbookIfAvailable(shower, "SparkleBubble")
		shower.Parent = att
		shower:Emit(scaleCount(10))
		if profile.mode ~= "A" and currentContext.SpawnFloatingBillboard then
			currentContext.SpawnFloatingBillboard(
				worldPos + Vector3.new(0, 1.5, 0),
				"🪙 +$",
				Color3.fromRGB(255, 224, 54),
				19,
				2.0,
				0.72,
				true
			)
		end
	else
		spawnShockRingMesh(groundPos, Color3.fromRGB(145, 235, 130), 0.65, 3.2, 0.28)
		spawnCoreFlash(worldPos, Color3.fromRGB(210, 245, 195), scaleSize(0.45), scaleSize(1.5), 0.16)
		local _, att = createVFXAnchor("VFXZombieDeath", worldPos, 0.42)
		local pop = Instance.new("ParticleEmitter")
		pop.Name = "DeathPop"
		pop.Color = ColorSequence.new(Color3.fromRGB(205, 240, 190), Color3.fromRGB(130, 175, 125))
		pop.Size = NumberSequence.new(scaleSize(0.95), scaleSize(1.85))
		pop.Transparency = NumberSequence.new(0.12, 1)
		pop.Lifetime = NumberRange.new(0.18, 0.30)
		pop.Speed = NumberRange.new(0.5, 2.0)
		pop.Rotation = NumberRange.new(0, 360)
		pop.LightEmission = 0.55
		pop.Enabled = false
		applyFlipbookIfAvailable(pop, "CartoonImpact")
		pop.Parent = att
		pop:Emit(scaleCount(if profile.mode == "A" then 2 else 6))

		if profile.mode ~= "A" then
			local spark = Instance.new("ParticleEmitter")
			spark.Name = "DeathSparkleBurst"
			spark.Color = ColorSequence.new(Color3.fromRGB(235, 255, 210), Color3.fromRGB(145, 235, 130))
			spark.Size = NumberSequence.new(scaleSize(0.40), 0.04)
			spark.Transparency = NumberSequence.new(0.06, 1)
			spark.Lifetime = NumberRange.new(0.20, 0.34)
			spark.Speed = NumberRange.new(4, 9)
			spark.SpreadAngle = Vector2.new(150, 150)
			spark.Drag = 4
			spark.LightEmission = 0.8
			spark.Enabled = false
			applyFlipbookIfAvailable(spark, "SparkleBubble")
			spark.Parent = att
			spark:Emit(scaleCount(5))

			if currentContext.SpawnFloatingBillboard then
				currentContext.SpawnFloatingBillboard(
					worldPos + Vector3.new(0, 1.4, 0),
					"💥 KO!",
					Color3.fromRGB(165, 255, 135),
					16,
					1.6,
					0.62,
					true
				)
			end
		end
	end
end

-- Morsure zombie ("B") ou Épines ("T")
local function playBiteOrThornsFX(worldPos: Vector3, kind: string)
	local isThorns = (kind == "T")
	local fxPos = if isThorns then worldPos else (worldPos + Vector3.new(0, 1.35, 0))
	local primary = if isThorns then Color3.fromRGB(120, 255, 110) else Color3.fromRGB(255, 95, 95)
	local core = if isThorns then Color3.fromRGB(235, 255, 200) else Color3.fromRGB(255, 225, 180)
	spawnCoreFlash(fxPos, primary, 0.42, 1.5, 0.18)

	local _, att = createVFXAnchor(if isThorns then "VFXThorns" else "VFXBite", fxPos, 0.30)
	local pop = Instance.new("ParticleEmitter")
	pop.Name = if isThorns then "ThornsImpact" else "BiteImpact"
	pop.Color = ColorSequence.new(core, primary)
	pop.Size = NumberSequence.new(0.7, 1.45)
	pop.Transparency = NumberSequence.new(0.08, 1)
	pop.Lifetime = NumberRange.new(0.14, 0.24)
	pop.Speed = NumberRange.new(0, 0.5)
	pop.Rotation = NumberRange.new(0, 360)
	pop.LightEmission = 0.75
	pop.Enabled = false
	applyFlipbookIfAvailable(pop, "CartoonImpact")
	pop.Parent = att
	pop:Emit(1)

	if isThorns then
		local spikes = Instance.new("ParticleEmitter")
		spikes.Name = "ThornsSparks"
		spikes.Color = ColorSequence.new(core, primary)
		spikes.Size = NumberSequence.new(0.24, 0)
		spikes.Transparency = NumberSequence.new(0.05, 1)
		spikes.Lifetime = NumberRange.new(0.15, 0.25)
		spikes.Speed = NumberRange.new(4, 8)
		spikes.SpreadAngle = Vector2.new(140, 140)
		spikes.LightEmission = 0.8
		spikes.Enabled = false
		spikes.Parent = att
		spikes:Emit(scaleCount(4))
	end
end

-- Téléportation ZombieVRGlitch : burst rose/cyan à la position donnée (départ ou arrivée)
local function playGlitchBurstAt(worldPos: Vector3)
	local pink = Color3.fromRGB(255, 55, 195)
	local cyan = Color3.fromRGB(39, 215, 255)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z)
	spawnShockRingMesh(groundPos, cyan, 0.7, 3.6, 0.28)
	spawnCoreFlash(worldPos, pink, 0.5, 1.85, 0.20)

	local _, att = createVFXAnchor("VFXGlitch", worldPos, 0.38)
	local pixels = Instance.new("ParticleEmitter")
	pixels.Name = "GlitchPixelBurst"
	pixels.Color = ColorSequence.new(cyan, pink)
	pixels.Size = NumberSequence.new(1.1, 2.2)
	pixels.Transparency = NumberSequence.new(0.05, 1)
	pixels.Lifetime = NumberRange.new(0.18, 0.30)
	pixels.Speed = NumberRange.new(0.5, 2.2)
	pixels.Rotation = NumberRange.new(0, 360)
	pixels.LightEmission = 0.85
	pixels.Enabled = false
	applyFlipbookIfAvailable(pixels, "GlitchPixel")
	pixels.Parent = att
	pixels:Emit(scaleCount(3))
end

-- Invocation ZombieInvoqueur : anneau violet foncé au sol + mini anneaux montants
local function playZombieSummonFX(worldPos: Vector3)
	local darkViolet = Color3.fromRGB(145, 70, 235)
	local brightPink = Color3.fromRGB(210, 75, 255)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.9), worldPos.Z)
	spawnShockRingMesh(groundPos, darkViolet, 0.9, 5.4, 0.45)
	spawnCoreFlash(worldPos, brightPink, 0.6, 2.1, 0.24)

	local _, att = createVFXAnchor("VFXZombieSummon", worldPos, 0.48)
	local rising = Instance.new("ParticleEmitter")
	rising.Name = "SummonRisingRings"
	rising.Color = ColorSequence.new(brightPink, darkViolet)
	rising.Size = NumberSequence.new(0.65, 1.75)
	rising.Transparency = NumberSequence.new(0.08, 1)
	rising.Lifetime = NumberRange.new(0.28, 0.42)
	rising.Speed = NumberRange.new(4.0, 7.5)
	rising.EmissionDirection = Enum.NormalId.Top
	rising.SpreadAngle = Vector2.new(18, 18)
	rising.LightEmission = 0.8
	rising.Enabled = false
	applyFlipbookIfAvailable(rising, "ShockRing")
	rising.Parent = att
	rising:Emit(scaleCount(3))
end

-- Onde de choc du Boss + propagation vers la plante + 2.0 s d'étoiles jaunes tournoyantes + vignette & tremblement plante
local function playBossShockwaveAndStun(bossPos: Vector3, targetPos: Vector3?, stunDuration: number)
	local profile = getJuiceProfile()
	local purple = Color3.fromRGB(165, 75, 255)
	local magenta = Color3.fromRGB(255, 58, 168)
	local bossGround = Vector3.new(bossPos.X, math.max(1.12, bossPos.Y - 1.1), bossPos.Z)

	spawnShockRingMesh(bossGround, purple, 1.4, if profile.mode == "L5" then 11.4 else 9.6, 0.55)
	spawnShockRingMesh(bossGround + Vector3.new(0, 0.04, 0), magenta, 1.0, 6.8, 0.42)
	spawnImpactBurstMesh(bossPos + Vector3.new(0, 0.5, 0), magenta, 0.5, scaleSize(1.9), 0.30)

	local shakeMult = tonumber(profile.bossShakeMult) or 0
	if shakeMult > 0 then
		triggerCameraMicroShake(bossPos, 0.22, 0.40 * shakeMult)
	end

	local peakAlpha = tonumber(profile.bossVignettePeakAlpha) or 0
	if peakAlpha > 0 and currentContext.ShowBossVignette then
		currentContext.ShowBossVignette(VFXConfig.BOSS_VIGNETTE_COLORS.Shockwave, peakAlpha, 0.18)
	end

	local _, bossAtt = createVFXAnchor("VFXBossShockwave", bossGround + Vector3.new(0, 0.35, 0), 0.52)
	local ringFlip = Instance.new("ParticleEmitter")
	ringFlip.Name = "BossShockRingFlipbook"
	ringFlip.Color = ColorSequence.new(magenta, purple)
	ringFlip.Size = NumberSequence.new(scaleSize(2.0), scaleSize(6.4))
	ringFlip.Transparency = NumberSequence.new(0.08, 1)
	ringFlip.Lifetime = NumberRange.new(0.32, 0.44)
	ringFlip.Speed = NumberRange.new(0, 0)
	ringFlip.LightEmission = 0.8
	ringFlip.Enabled = false
	applyFlipbookIfAvailable(ringFlip, "ShockRing")
	ringFlip.Parent = bossAtt
	ringFlip:Emit(1)

	if not targetPos then
		return
	end

	local dur = math.clamp(stunDuration, 0.5, 2.5)
	if currentContext.OnBossStunPlant then
		currentContext.OnBossStunPlant(targetPos, dur)
	end
	local targetGround = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y + 0.12), targetPos.Z)

	-- Faisceau + anneau voyageur du Boss vers la plante étourdie (0.24 s)
	local beamAnchor = createVFXAnchor("VFXBossWaveTravel", bossGround + Vector3.new(0, 0.28, 0), 0.32)
	local bAtt0 = Instance.new("Attachment")
	bAtt0.WorldPosition = bossGround + Vector3.new(0, 0.35, 0)
	bAtt0.Parent = beamAnchor
	local bAtt1 = Instance.new("Attachment")
	bAtt1.WorldPosition = targetGround + Vector3.new(0, 0.35, 0)
	bAtt1.Parent = beamAnchor
	local waveBeam = Instance.new("Beam")
	waveBeam.Name = "BossShockBeam"
	waveBeam.Attachment0 = bAtt0
	waveBeam.Attachment1 = bAtt1
	waveBeam.FaceCamera = true
	waveBeam.Color = ColorSequence.new(purple, magenta)
	waveBeam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 0.35),
	})
	waveBeam.Width0 = 1.6
	waveBeam.Width1 = 1.1
	waveBeam.LightEmission = 0.85
	local energyTex = VFXAssets.Trails.EnergyRibbon
	if type(energyTex) == "string" and energyTex ~= "" then
		waveBeam.Texture = energyTex
		waveBeam.TextureSpeed = 3.5
		waveBeam.TextureLength = 4
	end
	waveBeam.Parent = beamAnchor
	task.delay(0.24, function()
		if waveBeam.Parent then
			waveBeam.Enabled = false
		end
	end)

	spawnShockRingMesh(targetGround, Color3.fromRGB(255, 215, 65), 0.7, 3.8, 0.36)

	-- Couronne de 3 étoiles jaunes 3D qui tournent au-dessus de la plante pendant `dur` (2.0 s)
	local stunAnchor, stunAtt = createVFXAnchor("VFXBossStunStars", targetPos + Vector3.new(0, 3.8, 0), dur + 0.12)
	local starParts: { Part } = {}
	local starCount = 3
	for i = 1, starCount do
		local star = Instance.new("Part")
		star.Name = "StunStar_" .. tostring(i)
		star.Material = Enum.Material.Neon
		star.Color = Color3.fromRGB(255, 224, 65)
		star.Size = Vector3.new(0.42, 0.42, 0.42)
		star.Anchored = true
		star.CanCollide = false
		star.CanQuery = false
		star.CanTouch = false
		star.CastShadow = false
		star.Parent = stunAnchor
		table.insert(starParts, star)
	end

	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Name = "StunSparkles"
	sparkle.Color = ColorSequence.new(Color3.fromRGB(255, 245, 160), Color3.fromRGB(255, 215, 65))
	sparkle.Size = NumberSequence.new(0.45, 0.08)
	sparkle.Transparency = NumberSequence.new(0.08, 1)
	sparkle.Lifetime = NumberRange.new(0.35, 0.50)
	sparkle.Rate = if currentQuality == "Leger" then 3 else 6
	sparkle.Speed = NumberRange.new(0.5, 1.5)
	sparkle.SpreadAngle = Vector2.new(80, 80)
	sparkle.LightEmission = 0.85
	applyFlipbookIfAvailable(sparkle, "SparkleBubble")
	sparkle.Parent = stunAtt

	local centerPos = stunAnchor.Position
	local startClock = os.clock()
	local ownerTrove = moduleTrove
	table.insert(activeRenderJobs, {
		step = function(_dt: number, nowClock: number): boolean
			if not stunAnchor.Parent or moduleTrove ~= ownerTrove then
				return false
			end
			local elapsed = nowClock - startClock
			if elapsed >= dur then
				if stunAnchor.Parent then
					stunAnchor:Destroy()
				end
				return false
			end
			local baseAngle = elapsed * 4.8
			local fade = if elapsed > (dur - 0.25) then (dur - elapsed) / 0.25 else 1
			local radius = 1.15
			for idx, star in ipairs(starParts) do
				if star.Parent then
					local ang = baseAngle + ((idx - 1) * (math.pi * 2 / starCount))
					local pos = centerPos
						+ Vector3.new(
							math.cos(ang) * radius,
							math.sin(elapsed * 6 + idx) * 0.14,
							math.sin(ang) * radius
						)
					star.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(45), ang * 1.5, math.rad(45))
					star.Transparency = 1 - math.clamp(fade, 0, 1)
				end
			end
			return true
		end,
		onCleanup = function()
			if stunAnchor.Parent then
				stunAnchor:Destroy()
			end
		end,
	})
end

-- Effet de soin du ZombieInfirmier : anneau vert translucide, Beam Muzzle_Heal -> allié et <= 5 particules "+"
local function playZombieHealVFX(sourcePos: Vector3, targetPos: Vector3)
	if not tryAcquireBudget(false) then
		return
	end

	local healGreen = Color3.fromRGB(85, 240, 125)
	local healCore = Color3.fromRGB(220, 255, 230)
	local preset = getPreset()

	-- 1) Anneau vert translucide sous la cible soignée
	local ringGround = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 1.1), targetPos.Z)
	spawnShockRingMesh(ringGround, healGreen, 0.65, 3.2, 0.34)
	spawnCoreFlash(targetPos + Vector3.new(0, 0.2, 0), healCore, scaleSize(0.35), scaleSize(1.25), 0.16)

	-- 2) Rayon Beam translucide entre Muzzle_Heal et l'allié soigné (mode Élevé)
	if preset.allowTrails and (targetPos - sourcePos).Magnitude > 0.35 then
		local _, srcAtt = createVFXAnchor("VFXHealSrc", sourcePos, 0.38)
		local _, dstAtt = createVFXAnchor("VFXHealDst", targetPos, 0.38)
		local beam = Instance.new("Beam")
		beam.Name = "InfirmierHealBeam"
		beam.Attachment0 = srcAtt
		beam.Attachment1 = dstAtt
		beam.FaceCamera = true
		beam.LightEmission = 0.80
		beam.Color = ColorSequence.new(healCore, healGreen)
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.28),
			NumberSequenceKeypoint.new(0.5, 0.16),
			NumberSequenceKeypoint.new(1, 0.30),
		})
		beam.Width0 = 0.28
		beam.Width1 = 0.44
		local beamTex = VFXAssets.Trails and (VFXAssets.Trails.AcidDrip or VFXAssets.Trails.EnergyRibbon)
		if type(beamTex) == "string" and beamTex ~= "" then
			beam.Texture = beamTex
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureLength = 3.0
			beam.TextureSpeed = 2.4
		end
		beam.Parent = srcAtt

		local fadeInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(beam, fadeInfo, { Width0 = 0.02, Width1 = 0.02 }):Play()
		Debris:AddItem(beam, 0.35)
	end

	-- 3) <= 5 éclats verts légers sur le zombie soigné (0 fumée opaque, 0 Highlight)
	local _, popAtt = createVFXAnchor("VFXHealPop", targetPos + Vector3.new(0, 0.4, 0), 0.45)
	local healBurst = Instance.new("ParticleEmitter")
	healBurst.Name = "HealPlusSparkles"
	healBurst.Color = ColorSequence.new(healCore, healGreen)
	healBurst.Size = NumberSequence.new(scaleSize(0.42), 0.05)
	healBurst.Transparency = NumberSequence.new(0.06, 1)
	healBurst.Lifetime = NumberRange.new(0.24, 0.38)
	healBurst.Speed = NumberRange.new(2.2, 4.8)
	healBurst.EmissionDirection = Enum.NormalId.Top
	healBurst.SpreadAngle = Vector2.new(65, 65)
	healBurst.LightEmission = 0.78
	healBurst.Enabled = false
	applyFlipbookIfAvailable(healBurst, "SparkleBubble")
	healBurst.Parent = popAtt
	healBurst:Emit(math.min(5, scaleCount(4)))
end

-- Helper local : masque Equip_VaultPole sur ZombieParkour après saut à la perche
local function hideVaultPoleLocally(zModel: Model?)
	if not zModel or not zModel.Parent then
		return
	end
	local pole = zModel:FindFirstChild("Equip_VaultPole", true)
	if not pole then
		return
	end
	if pole:IsA("BasePart") then
		pole.LocalTransparencyModifier = 1
	end
	for _, desc in ipairs(pole:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.LocalTransparencyModifier = 1
		end
	end
end

-- Projectile pizza enflammée (#FF6B2B) lancé en cloche par ZombieCatapulte ("ZAB" ab == "Lob")
local function playCatapultLobProjectileFX(sourcePos: Vector3, targetPos: Vector3, durationSec: number?)
	if not tryAcquireBudget(false) then
		return
	end
	local dur = math.clamp(tonumber(durationSec) or 0.45, 0.20, 0.90)
	local pizzaOrange = Color3.fromRGB(255, 107, 43) -- #FF6B2B
	local pizzaCore = Color3.fromRGB(255, 226, 155)
	local preset = getPreset()

	local box = Instance.new("Part")
	box.Name = "ClientCatapultPizzaBox"
	box.Size = Vector3.new(1.25, 0.26, 1.25)
	box.Material = Enum.Material.SmoothPlastic
	box.Color = pizzaOrange
	box.Anchored = true
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.CFrame = CFrame.new(sourcePos)
	box.Parent = ensureVFXRoot()
	Debris:AddItem(box, dur + 0.15)

	if preset.allowTrails then
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.14, 0)
		a0.Parent = box
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.14, 0)
		a1.Parent = box
		local tr = Instance.new("Trail")
		tr.Attachment0 = a0
		tr.Attachment1 = a1
		tr.FaceCamera = true
		tr.Lifetime = 0.20
		tr.LightEmission = 0.78
		tr.Color = ColorSequence.new(pizzaCore, pizzaOrange)
		tr.Transparency = NumberSequence.new(0.15, 1)
		tr.WidthScale = NumberSequence.new(1, 0)
		tr.Parent = box
	end

	local startClock = os.clock()
	local ownerTrove = moduleTrove
	local lobTrove = if ownerTrove then ownerTrove:Extend() else nil
	if lobTrove then
		lobTrove:Add(box)
	end
	local function cleanupLob()
		if lobTrove then
			if moduleTrove == ownerTrove and ownerTrove then
				ownerTrove:Pop(lobTrove)
			end
			lobTrove:Destroy()
			lobTrove = nil
		end
	end
	table.insert(activeRenderJobs, {
		step = function(_dt: number, nowClock: number): boolean
			if not box.Parent or moduleTrove ~= ownerTrove then
				cleanupLob()
				return false
			end
			local u = math.clamp((nowClock - startClock) / dur, 0, 1)
			local p = sourcePos:Lerp(targetPos, u) + Vector3.new(0, math.sin(u * math.pi) * 5.2, 0)
			box.CFrame = CFrame.new(p) * CFrame.Angles(u * 4.5, u * 6.0, u * 2.5)
			if u >= 1 then
				box:Destroy()
				cleanupLob()
				if isWithinDistance(targetPos) and tryAcquireBudget(false) then
					local landGround = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.8), targetPos.Z)
					spawnShockRingMesh(landGround, pizzaOrange, 0.60, 3.0, 0.28)
					spawnCoreFlash(targetPos, pizzaCore, scaleSize(0.38), scaleSize(1.30), 0.16)
					local _, popAtt = createVFXAnchor("VFXCatapultLand", targetPos, 0.36)
					local pop = Instance.new("ParticleEmitter")
					pop.Name = "CatapultPizzaSparks"
					pop.Color = ColorSequence.new(pizzaCore, pizzaOrange)
					pop.Size = NumberSequence.new(scaleSize(0.42), 0.05)
					pop.Transparency = NumberSequence.new(0.08, 1)
					pop.Lifetime = NumberRange.new(0.18, 0.30)
					pop.Speed = NumberRange.new(3.5, 7.5)
					pop.SpreadAngle = Vector2.new(90, 90)
					pop.LightEmission = 0.82
					pop.Enabled = false
					applyFlipbookIfAvailable(pop, "CartoonFireBlast")
					pop.Parent = popAtt
					pop:Emit(math.min(4, scaleCount(4)))
				end
				return false
			end
			return true
		end,
		onCleanup = cleanupLob,
	})
end

-- Traînée de saut cyan/jaune du ZombieParkour ("ZAB" ab == "Vault") + masquage Equip_VaultPole
local function playParkourVaultFX(sourcePos: Vector3, targetPos: Vector3, zModel: Model?, durationSec: number?)
	local dur = math.clamp(tonumber(durationSec) or 0.42, 0.20, 0.80)
	task.delay(dur, function()
		hideVaultPoleLocally(zModel)
	end)
	if not tryAcquireBudget(false) then
		return
	end
	local cyan = Color3.fromRGB(80, 235, 255)
	local gold = Color3.fromRGB(255, 224, 65)
	local preset = getPreset()

	if preset.allowTrails and (targetPos - sourcePos).Magnitude > 0.3 then
		local apex = sourcePos:Lerp(targetPos, 0.5) + Vector3.new(0, 3.8, 0)
		local _, attStart = createVFXAnchor("VFXVaultStart", sourcePos + Vector3.new(0, 1.2, 0), 0.36)
		local _, attApex = createVFXAnchor("VFXVaultApex", apex, 0.36)
		local _, attEnd = createVFXAnchor("VFXVaultEnd", targetPos + Vector3.new(0, 1.2, 0), 0.36)
		for idx, pair in ipairs({ { attStart, attApex }, { attApex, attEnd } }) do
			local beam = Instance.new("Beam")
			beam.Name = "ParkourVaultArc_" .. tostring(idx)
			beam.Attachment0 = pair[1]
			beam.Attachment1 = pair[2]
			beam.FaceCamera = true
			beam.LightEmission = 0.82
			beam.Color = ColorSequence.new(cyan, gold)
			beam.Transparency = NumberSequence.new(0.18, 0.45)
			beam.Width0 = 0.24
			beam.Width1 = 0.20
			beam.Parent = pair[1]
			TweenService:Create(beam, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.02,
				Width1 = 0.02,
			}):Play()
			Debris:AddItem(beam, 0.30)
		end
	end

	local _, popAtt = createVFXAnchor("VFXVaultSparks", targetPos + Vector3.new(0, 0.8, 0), 0.36)
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "ParkourVaultSparks"
	sparks.Color = ColorSequence.new(cyan, gold)
	sparks.Size = NumberSequence.new(scaleSize(0.36), 0.05)
	sparks.Transparency = NumberSequence.new(0.08, 1)
	sparks.Lifetime = NumberRange.new(0.18, 0.30)
	sparks.Speed = NumberRange.new(3.0, 6.5)
	sparks.SpreadAngle = Vector2.new(85, 85)
	sparks.LightEmission = 0.82
	sparks.Enabled = false
	applyFlipbookIfAvailable(sparks, "SparkleBubble")
	sparks.Parent = popAtt
	sparks:Emit(math.min(4, scaleCount(4)))
end

-- Effets capacités plantes Lot 1 ("PAB" / VisualFX "PlantAbility") conformes Charte Juice Niv. 4
local function playPlantAbilityVFX(worldPos: Vector3, sp: string, ab: string, tx: number?, ty: number?, tz: number?)
	if not tryAcquireBudget(false) then
		return
	end
	local preset = getPreset()
	local hasTarget = type(tx) == "number" and type(ty) == "number" and type(tz) == "number"
	local targetPos = if hasTarget then Vector3.new(tx :: number, ty :: number, tz :: number) else worldPos

	if sp == "AloeDocteur" or ab == "AloeHeal" or ab == "Heal" then
		local aloeGreen = Color3.fromRGB(95, 227, 161) -- #5FE3A1
		local aloeCore = Color3.fromRGB(220, 255, 236)
		local groundPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.1), targetPos.Z)
		spawnShockRingMesh(groundPos, aloeGreen, 0.65, 3.6, 0.34)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), aloeCore, scaleSize(0.35), scaleSize(1.25), 0.16)
		if hasTarget and preset.allowTrails and (targetPos - worldPos).Magnitude > 0.35 then
			local _, srcAtt = createVFXAnchor("VFXAloeSrc", worldPos + Vector3.new(0, 1.4, 0), 0.32)
			local _, dstAtt = createVFXAnchor("VFXAloeDst", targetPos + Vector3.new(0, 1.2, 0), 0.32)
			local beam = Instance.new("Beam")
			beam.Name = "AloeHealBeam"
			beam.Attachment0 = srcAtt
			beam.Attachment1 = dstAtt
			beam.FaceCamera = true
			beam.LightEmission = 0.78
			beam.Color = ColorSequence.new(aloeCore, aloeGreen)
			beam.Transparency = NumberSequence.new(0.22, 0.45)
			beam.Width0 = 0.22
			beam.Width1 = 0.32
			beam.Parent = srcAtt
			TweenService:Create(beam, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.02,
				Width1 = 0.02,
			}):Play()
			Debris:AddItem(beam, 0.28)
		end
		local _, popAtt = createVFXAnchor("VFXAloeHealPop", targetPos + Vector3.new(0, 1.1, 0), 0.40)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "AloeHealPlusSparkles"
		burst.Color = ColorSequence.new(aloeCore, aloeGreen)
		burst.Size = NumberSequence.new(scaleSize(0.40), 0.05)
		burst.Transparency = NumberSequence.new(0.08, 1)
		burst.Lifetime = NumberRange.new(0.22, 0.36)
		burst.Speed = NumberRange.new(2.2, 4.8)
		burst.EmissionDirection = Enum.NormalId.Top
		burst.SpreadAngle = Vector2.new(65, 65)
		burst.LightEmission = 0.80
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "SparkleBubble")
		burst.Parent = popAtt
		burst:Emit(math.min(5, scaleCount(4)))
	elseif sp == "PimentTurbo" or ab == "TurboAura" or ab == "SpeedAura" then
		local turboWarm = Color3.fromRGB(255, 138, 48)
		local turboCore = Color3.fromRGB(255, 240, 175)
		local ringPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.1), targetPos.Z)
		spawnShockRingMesh(ringPos, turboWarm, 0.70, 4.0, 0.36)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), turboCore, scaleSize(0.36), scaleSize(1.30), 0.16)
		local _, popAtt = createVFXAnchor("VFXPimentAura", targetPos + Vector3.new(0, 1.0, 0), 0.38)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "PimentTurboAuraSparks"
		burst.Color = ColorSequence.new(turboCore, turboWarm)
		burst.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		burst.Transparency = NumberSequence.new(0.08, 1)
		burst.Lifetime = NumberRange.new(0.18, 0.32)
		burst.Speed = NumberRange.new(3.0, 6.2)
		burst.SpreadAngle = Vector2.new(85, 85)
		burst.LightEmission = 0.85
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "SparkleBubble")
		burst.Parent = popAtt
		burst:Emit(math.min(5, scaleCount(4)))
	elseif sp == "TrefleStonks" or ab == "Stonks" or ab == "GoldenOrb" then
		local gold = Color3.fromRGB(255, 214, 62) -- #FFD63E
		local goldCore = Color3.fromRGB(255, 250, 200)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, gold, 0.60, 3.2, 0.32)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.3, 0), goldCore, scaleSize(0.40), scaleSize(1.45), 0.18)
		local _, popAtt = createVFXAnchor("VFXTrefleStonks", worldPos + Vector3.new(0, 1.4, 0), 0.42)
		local coins = Instance.new("ParticleEmitter")
		coins.Name = "TrefleCoinSparkles"
		coins.Color = ColorSequence.new(goldCore, gold)
		coins.Size = NumberSequence.new(scaleSize(0.42), 0.05)
		coins.Transparency = NumberSequence.new(0.06, 1)
		coins.Lifetime = NumberRange.new(0.24, 0.38)
		coins.Speed = NumberRange.new(3.0, 6.8)
		coins.EmissionDirection = Enum.NormalId.Top
		coins.SpreadAngle = Vector2.new(85, 85)
		coins.LightEmission = 0.86
		coins.Enabled = false
		applyFlipbookIfAvailable(coins, "SparkleBubble")
		coins.Parent = popAtt
		coins:Emit(math.min(5, scaleCount(5)))
	elseif sp == "BambouSniper" or ab == "Snipe" then
		local cyan = Color3.fromRGB(96, 228, 255)
		local cyanCore = Color3.fromRGB(230, 252, 255)
		spawnCoreFlash(worldPos, cyanCore, scaleSize(0.40), scaleSize(1.40), 0.14)
		if hasTarget and preset.allowTrails and (targetPos - worldPos).Magnitude > 0.3 then
			local _, srcAtt = createVFXAnchor("VFXSnipeSrc", worldPos, 0.24)
			local _, dstAtt = createVFXAnchor("VFXSnipeDst", targetPos, 0.24)
			local beam = Instance.new("Beam")
			beam.Name = "BambouSniperLine"
			beam.Attachment0 = srcAtt
			beam.Attachment1 = dstAtt
			beam.FaceCamera = true
			beam.LightEmission = 0.90
			beam.Color = ColorSequence.new(cyanCore, cyan)
			beam.Transparency = NumberSequence.new(0.12, 0.35)
			beam.Width0 = 0.18
			beam.Width1 = 0.10
			beam.Parent = srcAtt
			TweenService:Create(beam, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.01,
				Width1 = 0.01,
			}):Play()
			Debris:AddItem(beam, 0.20)
		end
		local _, popAtt = createVFXAnchor("VFXSnipePop", targetPos, 0.32)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "BambouSnipeSparks"
		sparks.Color = ColorSequence.new(cyanCore, cyan)
		sparks.Size = NumberSequence.new(scaleSize(0.34), 0.04)
		sparks.Transparency = NumberSequence.new(0.06, 1)
		sparks.Lifetime = NumberRange.new(0.14, 0.24)
		sparks.Speed = NumberRange.new(3.5, 7.0)
		sparks.SpreadAngle = Vector2.new(75, 75)
		sparks.LightEmission = 0.85
		sparks.Enabled = false
		applyFlipbookIfAvailable(sparks, "IceShatter")
		sparks.Parent = popAtt
		sparks:Emit(math.min(4, scaleCount(4)))
	-- Lots 2 & 3 (10 plantes : Charte Juice Niv. 4, 0 fumée opaque, 0 Highlight)
	elseif sp == "OignonPleureur" or ab == "TearWave" or ab == "Knockback" then
		local tearCyan = Color3.fromRGB(127, 216, 255)
		local tearCore = Color3.fromRGB(232, 250, 255)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, tearCyan, 0.65, 4.0, 0.32)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.2, 0), tearCore, scaleSize(0.36), scaleSize(1.25), 0.16)
		local _, popAtt = createVFXAnchor("VFXOignonTear", worldPos + Vector3.new(0, 1.3, 0), 0.38)
		local drops = Instance.new("ParticleEmitter")
		drops.Name = "OignonTearSparkles"
		drops.Color = ColorSequence.new(tearCore, tearCyan)
		drops.Size = NumberSequence.new(scaleSize(0.38), 0.05)
		drops.Transparency = NumberSequence.new(0.10, 1)
		drops.Lifetime = NumberRange.new(0.20, 0.34)
		drops.Speed = NumberRange.new(2.8, 5.8)
		drops.SpreadAngle = Vector2.new(85, 85)
		drops.LightEmission = 0.78
		drops.Enabled = false
		applyFlipbookIfAvailable(drops, "SparkleBubble")
		drops.Parent = popAtt
		drops:Emit(math.min(5, scaleCount(5)))
	elseif sp == "CitrouilleBunker" or ab == "EmberShield" then
		local ember = Color3.fromRGB(255, 150, 60)
		local emberCore = Color3.fromRGB(255, 235, 185)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, ember, 0.80, 4.2, 0.34)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.2, 0), emberCore, scaleSize(0.40), scaleSize(1.35), 0.16)
		local _, popAtt = createVFXAnchor("VFXCitrouilleShield", worldPos + Vector3.new(0, 1.2, 0), 0.40)
		local embers = Instance.new("ParticleEmitter")
		embers.Name = "CitrouilleEmbers"
		embers.Color = ColorSequence.new(emberCore, ember)
		embers.Size = NumberSequence.new(scaleSize(0.36), 0.04)
		embers.Transparency = NumberSequence.new(0.10, 1)
		embers.Lifetime = NumberRange.new(0.22, 0.36)
		embers.Speed = NumberRange.new(2.2, 4.8)
		embers.EmissionDirection = Enum.NormalId.Top
		embers.SpreadAngle = Vector2.new(70, 70)
		embers.LightEmission = 0.82
		embers.Enabled = false
		applyFlipbookIfAvailable(embers, "SparkleBubble")
		embers.Parent = popAtt
		embers:Emit(math.min(5, scaleCount(5)))
	elseif sp == "DioneeCroqueuse" or ab == "Chomp" then
		local chompCol = Color3.fromRGB(140, 232, 79)
		local chompCore = Color3.fromRGB(255, 130, 160)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), chompCore, scaleSize(0.42), scaleSize(1.40), 0.15)
		local _, popAtt = createVFXAnchor("VFXDioneeChomp", targetPos + Vector3.new(0, 1.1, 0), 0.34)
		local chompSparks = Instance.new("ParticleEmitter")
		chompSparks.Name = "DioneeChompSparks"
		chompSparks.Color = ColorSequence.new(chompCore, chompCol)
		chompSparks.Size = NumberSequence.new(scaleSize(0.40), 0.05)
		chompSparks.Transparency = NumberSequence.new(0.08, 1)
		chompSparks.Lifetime = NumberRange.new(0.16, 0.28)
		chompSparks.Speed = NumberRange.new(3.5, 7.2)
		chompSparks.SpreadAngle = Vector2.new(90, 90)
		chompSparks.LightEmission = 0.80
		chompSparks.Enabled = false
		applyFlipbookIfAvailable(chompSparks, "CartoonImpact")
		chompSparks.Parent = popAtt
		chompSparks:Emit(math.min(5, scaleCount(5)))
	elseif sp == "MaisPopcorn" or ab == "PopStun" then
		local butterGold = Color3.fromRGB(255, 224, 85)
		local butterCore = Color3.fromRGB(255, 252, 215)
		local ringPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.1), targetPos.Z)
		spawnShockRingMesh(ringPos, butterGold, 0.55, 3.4, 0.28)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), butterCore, scaleSize(0.42), scaleSize(1.45), 0.16)
		local _, popAtt = createVFXAnchor("VFXMaisPop", targetPos + Vector3.new(0, 1.1, 0), 0.36)
		local popSparks = Instance.new("ParticleEmitter")
		popSparks.Name = "PopcornStunSparks"
		popSparks.Color = ColorSequence.new(butterCore, butterGold)
		popSparks.Size = NumberSequence.new(scaleSize(0.40), 0.04)
		popSparks.Transparency = NumberSequence.new(0.06, 1)
		popSparks.Lifetime = NumberRange.new(0.18, 0.30)
		popSparks.Speed = NumberRange.new(3.2, 6.8)
		popSparks.SpreadAngle = Vector2.new(95, 95)
		popSparks.LightEmission = 0.85
		popSparks.Enabled = false
		applyFlipbookIfAvailable(popSparks, "CartoonImpact")
		popSparks.Parent = popAtt
		popSparks:Emit(math.min(5, scaleCount(5)))
	elseif sp == "OrchideeAimant" or ab == "Magnet" or ab == "MagnetArc" then
		local magCol = Color3.fromRGB(232, 92, 255)
		local magCore = Color3.fromRGB(255, 225, 255)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), magCore, scaleSize(0.35), scaleSize(1.25), 0.16)
		if hasTarget and preset.allowTrails and (targetPos - worldPos).Magnitude > 0.3 then
			local _, srcAtt = createVFXAnchor("VFXMagnetSrc", worldPos + Vector3.new(0, 1.6, 0), 0.28)
			local _, dstAtt = createVFXAnchor("VFXMagnetDst", targetPos + Vector3.new(0, 1.0, 0), 0.28)
			local beam = Instance.new("Beam")
			beam.Name = "OrchideeMagnetArc"
			beam.Attachment0 = srcAtt
			beam.Attachment1 = dstAtt
			beam.FaceCamera = true
			beam.LightEmission = 0.85
			beam.Color = ColorSequence.new(magCore, magCol)
			beam.Transparency = NumberSequence.new(0.18, 0.38)
			beam.Width0 = 0.22
			beam.Width1 = 0.30
			beam.Parent = srcAtt
			TweenService:Create(beam, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.02,
				Width1 = 0.02,
			}):Play()
			Debris:AddItem(beam, 0.26)
		end
		local _, popAtt = createVFXAnchor("VFXMagnetPop", targetPos + Vector3.new(0, 1.0, 0), 0.34)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "OrchideeMagnetSparks"
		sparks.Color = ColorSequence.new(magCore, magCol)
		sparks.Size = NumberSequence.new(scaleSize(0.36), 0.04)
		sparks.Transparency = NumberSequence.new(0.08, 1)
		sparks.Lifetime = NumberRange.new(0.18, 0.30)
		sparks.Speed = NumberRange.new(2.8, 5.6)
		sparks.SpreadAngle = Vector2.new(85, 85)
		sparks.LightEmission = 0.84
		sparks.Enabled = false
		applyFlipbookIfAvailable(sparks, "SparkleBubble")
		sparks.Parent = popAtt
		sparks:Emit(math.min(4, scaleCount(4)))
	elseif sp == "AnanasBass" or ab == "SonicWave" or ab == "SonicRing" then
		local sonicCyan = Color3.fromRGB(78, 234, 255)
		local sonicCore = Color3.fromRGB(228, 253, 255)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, sonicCyan, 0.90, 6.8, 0.38)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.3, 0), sonicCore, scaleSize(0.45), scaleSize(1.55), 0.16)
		local _, popAtt = createVFXAnchor("VFXAnanasSonic", worldPos + Vector3.new(0, 1.3, 0), 0.38)
		local pulses = Instance.new("ParticleEmitter")
		pulses.Name = "AnanasSonicPulses"
		pulses.Color = ColorSequence.new(sonicCore, sonicCyan)
		pulses.Size = NumberSequence.new(scaleSize(0.44), 0.05)
		pulses.Transparency = NumberSequence.new(0.12, 1)
		pulses.Lifetime = NumberRange.new(0.20, 0.34)
		pulses.Speed = NumberRange.new(4.0, 8.2)
		pulses.SpreadAngle = Vector2.new(85, 85)
		pulses.LightEmission = 0.84
		pulses.Enabled = false
		applyFlipbookIfAvailable(pulses, "IceShatter")
		pulses.Parent = popAtt
		pulses:Emit(math.min(5, scaleCount(5)))
	elseif sp == "LotusCristal" or ab == "CrystalAmp" or ab == "AmpRing" then
		local crystalCol = Color3.fromRGB(178, 150, 255)
		local crystalCore = Color3.fromRGB(242, 235, 255)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, crystalCol, 0.75, 4.4, 0.34)
		spawnCoreFlash(worldPos + Vector3.new(0, 1.2, 0), crystalCore, scaleSize(0.38), scaleSize(1.35), 0.16)
		local _, popAtt = createVFXAnchor("VFXLotusAmp", worldPos + Vector3.new(0, 1.2, 0), 0.38)
		local shards = Instance.new("ParticleEmitter")
		shards.Name = "LotusPrismSparks"
		shards.Color = ColorSequence.new(crystalCore, crystalCol)
		shards.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		shards.Transparency = NumberSequence.new(0.10, 1)
		shards.Lifetime = NumberRange.new(0.20, 0.34)
		shards.Speed = NumberRange.new(2.5, 5.5)
		shards.SpreadAngle = Vector2.new(85, 85)
		shards.LightEmission = 0.82
		shards.Enabled = false
		applyFlipbookIfAvailable(shards, "IceShatter")
		shards.Parent = popAtt
		shards:Emit(math.min(5, scaleCount(5)))
	elseif sp == "BananeGlissade" or ab == "BananaPuddle" or ab == "Slip" then
		local bananaCol = Color3.fromRGB(255, 228, 77)
		local puddlePos = Vector3.new(targetPos.X, math.max(1.06, targetPos.Y - 0.85), targetPos.Z)
		local puddle = Instance.new("Part")
		puddle.Name = "ClientBananaPuddle"
		puddle.Shape = Enum.PartType.Cylinder
		puddle.Size = Vector3.new(0.12, 3.2, 3.2)
		puddle.Material = Enum.Material.SmoothPlastic
		puddle.Color = bananaCol
		puddle.Transparency = 0.42
		puddle.Anchored = true
		puddle.CanCollide = false
		puddle.CanQuery = false
		puddle.CanTouch = false
		puddle.CastShadow = false
		puddle.CFrame = CFrame.new(puddlePos) * CFrame.Angles(0, 0, math.rad(90))
		puddle.Parent = ensureVFXRoot()
		TweenService:Create(puddle, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
		}):Play()
		Debris:AddItem(puddle, 1.55)

		local _, popAtt = createVFXAnchor("VFXBananaSlip", targetPos + Vector3.new(0, 0.5, 0), 0.36)
		local slipSparks = Instance.new("ParticleEmitter")
		slipSparks.Name = "BananaSlipSparks"
		slipSparks.Color = ColorSequence.new(Color3.fromRGB(255, 250, 205), bananaCol)
		slipSparks.Size = NumberSequence.new(scaleSize(0.34), 0.04)
		slipSparks.Transparency = NumberSequence.new(0.12, 1)
		slipSparks.Lifetime = NumberRange.new(0.18, 0.30)
		slipSparks.Speed = NumberRange.new(2.5, 5.2)
		slipSparks.SpreadAngle = Vector2.new(85, 85)
		slipSparks.LightEmission = 0.72
		slipSparks.Enabled = false
		applyFlipbookIfAvailable(slipSparks, "SparkleBubble")
		slipSparks.Parent = popAtt
		slipSparks:Emit(math.min(4, scaleCount(4)))
	elseif sp == "RafflesiaToxique" or ab == "ToxicBreath" or ab == "Breath" then
		-- Souffle toxique court et STRICTEMENT translucide (jamais opaque)
		local toxCol = Color3.fromRGB(158, 255, 69)
		local toxCore = Color3.fromRGB(235, 255, 195)
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
		spawnShockRingMesh(ringPos, toxCol, 0.70, 3.8, 0.30)
		local _, popAtt = createVFXAnchor("VFXRafflesiaBreath", worldPos + Vector3.new(1.1, 1.2, 0), 0.36)
		local breath = Instance.new("ParticleEmitter")
		breath.Name = "RafflesiaToxicBreath"
		breath.Color = ColorSequence.new(toxCore, toxCol)
		breath.Size = NumberSequence.new(scaleSize(0.46), scaleSize(0.85))
		breath.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.42),
			NumberSequenceKeypoint.new(0.6, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		})
		breath.Lifetime = NumberRange.new(0.20, 0.32)
		breath.Speed = NumberRange.new(3.5, 6.8)
		breath.EmissionDirection = Enum.NormalId.Right
		breath.SpreadAngle = Vector2.new(35, 35)
		breath.LightEmission = 0.65
		breath.Enabled = false
		applyFlipbookIfAvailable(breath, "AcidSplash")
		breath.Parent = popAtt
		breath:Emit(math.min(5, scaleCount(5)))
	elseif sp == "DragonfruitOmega" or ab == "OmegaBurst" or ab == "Omega" then
		local omegaCol = Color3.fromRGB(255, 59, 141)
		local omegaCore = Color3.fromRGB(255, 232, 180)
		local ringPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.1), targetPos.Z)
		spawnShockRingMesh(ringPos, omegaCol, 0.85, 4.8, 0.36)
		spawnCoreFlash(targetPos + Vector3.new(0, 1.1, 0), omegaCore, scaleSize(0.48), scaleSize(1.65), 0.18)
		spawnImpactBurstMesh(targetPos + Vector3.new(0, 1.1, 0), omegaCol, 0.45, scaleSize(1.65), 0.24)
		local _, popAtt = createVFXAnchor("VFXDragonfruitOmega", targetPos + Vector3.new(0, 1.2, 0), 0.40)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "OmegaBurstSparks"
		burst.Color = ColorSequence.new(omegaCore, omegaCol)
		burst.Size = NumberSequence.new(scaleSize(0.44), 0.05)
		burst.Transparency = NumberSequence.new(0.08, 1)
		burst.Lifetime = NumberRange.new(0.20, 0.34)
		burst.Speed = NumberRange.new(4.0, 8.2)
		burst.SpreadAngle = Vector2.new(110, 110)
		burst.LightEmission = 0.85
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "CartoonFireBlast")
		burst.Parent = popAtt
		burst:Emit(math.min(5, scaleCount(5)))
	end
end

-- Effets capacités zombies Lots 2 & 3 ("ZAB") conformes Charte Juice Niv. 4 (0 fumée opaque, 0 Highlight)
local function playLot23ZombieAbilityVFX(
	ab: string,
	sourcePos: Vector3,
	targetPos: Vector3,
	zModel: Model?,
	durationSec: number?
)
	local preset = getPreset()
	local nowClock = os.clock()
	local function playAbilityAudioDeduped(soundKey: string, zTypeFallback: string, posRef: Vector3, isBoss: boolean?)
		if (nowClock - lastZombieAbilityAudioClock) < 0.12 then
			return
		end
		lastZombieAbilityAudioClock = nowClock
		if AudioConfig.GetSound(soundKey) then
			AudioManager.Play3D(soundKey, posRef, {
				attenuationCurve = if isBoss then "Boss80" else "Plot60",
				priority = if isBoss then 4 else 3,
			})
		else
			AudioManager.PlayZombieEvent("capacite_speciale", zTypeFallback, posRef)
		end
	end

	if ab == "Ram" or ab == "RamCharge" then
		triggerZombieAnimSafe(zModel, "ZRamCharge")
		playAbilityAudioDeduped("Zombie_BelierCharge", "ZombieBelier", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local ramCol = Color3.fromRGB(255, 158, 68)
		local groundPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.8), targetPos.Z)
		spawnShockRingMesh(groundPos, ramCol, 0.70, 3.6, 0.30)
		spawnCoreFlash(targetPos, Color3.fromRGB(255, 235, 195), scaleSize(0.36), scaleSize(1.25), 0.16)
		local _, popAtt = createVFXAnchor("VFXBelierRam", groundPos + Vector3.new(0, 0.4, 0), 0.36)
		local dust = Instance.new("ParticleEmitter")
		dust.Name = "BelierRamDust"
		dust.Color = ColorSequence.new(Color3.fromRGB(235, 210, 175), ramCol)
		dust.Size = NumberSequence.new(scaleSize(0.38), 0.05)
		dust.Transparency = NumberSequence.new(0.25, 1)
		dust.Lifetime = NumberRange.new(0.18, 0.30)
		dust.Speed = NumberRange.new(2.5, 5.5)
		dust.SpreadAngle = Vector2.new(80, 80)
		dust.Enabled = false
		applyFlipbookIfAvailable(dust, "CartoonImpact")
		dust.Parent = popAtt
		dust:Emit(math.min(4, scaleCount(4)))
	elseif ab == "Clang" then
		playAbilityAudioDeduped("Zombie_ChefMetalClang", "ZombieChefMetal", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		spawnCoreFlash(sourcePos, Color3.fromRGB(235, 245, 255), scaleSize(0.32), scaleSize(1.05), 0.14)
		local _, popAtt = createVFXAnchor("VFXChefClang", sourcePos, 0.30)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "ChefClangSparks"
		sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 215, 255))
		sparks.Size = NumberSequence.new(scaleSize(0.28), 0.04)
		sparks.Transparency = NumberSequence.new(0.10, 1)
		sparks.Lifetime = NumberRange.new(0.14, 0.24)
		sparks.Speed = NumberRange.new(3.5, 7.0)
		sparks.SpreadAngle = Vector2.new(90, 90)
		sparks.LightEmission = 0.85
		sparks.Enabled = false
		sparks.Parent = popAtt
		sparks:Emit(math.min(4, scaleCount(4)))
	elseif ab == "ToxicSplash" or ab == "BarrelSplash" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_BarilToxSplash", "ZombieBarilTox", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local lime = Color3.fromRGB(166, 255, 56)
		local groundPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.8), targetPos.Z)
		spawnShockRingMesh(groundPos, lime, 0.80, 4.4, 0.34)
		spawnCoreFlash(targetPos, Color3.fromRGB(235, 255, 195), scaleSize(0.40), scaleSize(1.35), 0.16)
		local _, popAtt = createVFXAnchor("VFXBarilToxSplash", targetPos, 0.38)
		local splash = Instance.new("ParticleEmitter")
		splash.Name = "BarilToxDrops"
		splash.Color = ColorSequence.new(Color3.fromRGB(235, 255, 195), lime)
		splash.Size = NumberSequence.new(scaleSize(0.40), 0.05)
		splash.Transparency = NumberSequence.new(0.20, 1)
		splash.Lifetime = NumberRange.new(0.20, 0.34)
		splash.Speed = NumberRange.new(3.5, 7.0)
		splash.SpreadAngle = Vector2.new(90, 90)
		splash.LightEmission = 0.72
		splash.Enabled = false
		applyFlipbookIfAvailable(splash, "AcidSplash")
		splash.Parent = popAtt
		splash:Emit(math.min(5, scaleCount(5)))
	elseif ab == "CryoFreeze" or ab == "Freeze" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_CryoFreeze", "ZombieCryo", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local ice = Color3.fromRGB(106, 230, 255)
		local groundPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.8), targetPos.Z)
		spawnShockRingMesh(groundPos, ice, 0.80, 4.2, 0.34)
		spawnCoreFlash(targetPos, Color3.fromRGB(232, 253, 255), scaleSize(0.38), scaleSize(1.35), 0.16)
		local _, popAtt = createVFXAnchor("VFXCryoFreeze", targetPos, 0.38)
		local shards = Instance.new("ParticleEmitter")
		shards.Name = "CryoIceShards"
		shards.Color = ColorSequence.new(Color3.fromRGB(232, 253, 255), ice)
		shards.Size = NumberSequence.new(scaleSize(0.38), 0.05)
		shards.Transparency = NumberSequence.new(0.12, 1)
		shards.Lifetime = NumberRange.new(0.20, 0.32)
		shards.Speed = NumberRange.new(3.0, 6.2)
		shards.SpreadAngle = Vector2.new(90, 90)
		shards.LightEmission = 0.78
		shards.Enabled = false
		applyFlipbookIfAvailable(shards, "IceShatter")
		shards.Parent = popAtt
		shards:Emit(math.min(5, scaleCount(5)))
	elseif ab == "Skid" or ab == "Dash" then
		playAbilityAudioDeduped("Zombie_RollerDash", "ZombieRoller", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local _, popAtt = createVFXAnchor("VFXRollerSkid", sourcePos, 0.32)
		local skid = Instance.new("ParticleEmitter")
		skid.Name = "RollerSkidSparks"
		skid.Color = ColorSequence.new(Color3.fromRGB(255, 220, 95), Color3.fromRGB(95, 230, 255))
		skid.Size = NumberSequence.new(scaleSize(0.30), 0.04)
		skid.Transparency = NumberSequence.new(0.12, 1)
		skid.Lifetime = NumberRange.new(0.14, 0.24)
		skid.Speed = NumberRange.new(3.0, 6.0)
		skid.SpreadAngle = Vector2.new(75, 75)
		skid.LightEmission = 0.80
		skid.Enabled = false
		skid.Parent = popAtt
		skid:Emit(math.min(4, scaleCount(4)))
	elseif ab == "Vacuum" or ab == "AspiCash" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_AspiCashVac", "ZombieAspiCash", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local gold = Color3.fromRGB(255, 216, 89)
		local cyan = Color3.fromRGB(106, 230, 255)
		if preset.allowTrails and (targetPos - sourcePos).Magnitude > 0.35 then
			local _, srcAtt = createVFXAnchor("VFXAspiSrc", targetPos, 0.30)
			local _, dstAtt = createVFXAnchor("VFXAspiDst", sourcePos, 0.30)
			local beam = Instance.new("Beam")
			beam.Name = "AspiCashVacuumArc"
			beam.Attachment0 = srcAtt
			beam.Attachment1 = dstAtt
			beam.FaceCamera = true
			beam.LightEmission = 0.78
			beam.Color = ColorSequence.new(gold, cyan)
			beam.Transparency = NumberSequence.new(0.22, 0.45)
			beam.Width0 = 0.28
			beam.Width1 = 0.14
			beam.Parent = srcAtt
			TweenService:Create(beam, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.02,
				Width1 = 0.02,
			}):Play()
			Debris:AddItem(beam, 0.28)
		end
		local _, popAtt = createVFXAnchor("VFXAspiCoinPop", targetPos, 0.34)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "AspiCoinSparks"
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 250, 200), gold)
		sparks.Size = NumberSequence.new(scaleSize(0.36), 0.04)
		sparks.Transparency = NumberSequence.new(0.10, 1)
		sparks.Lifetime = NumberRange.new(0.18, 0.28)
		sparks.Speed = NumberRange.new(2.2, 4.8)
		sparks.SpreadAngle = Vector2.new(80, 80)
		sparks.LightEmission = 0.80
		sparks.Enabled = false
		applyFlipbookIfAvailable(sparks, "SparkleBubble")
		sparks.Parent = popAtt
		sparks:Emit(math.min(4, scaleCount(4)))
	elseif ab == "Hype" or ab == "March" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_TambourMarch", "ZombieTambour", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local hypeCol = Color3.fromRGB(255, 184, 56)
		local groundPos = Vector3.new(sourcePos.X, math.max(1.12, sourcePos.Y - 0.8), sourcePos.Z)
		spawnShockRingMesh(groundPos, hypeCol, 0.80, 4.8, 0.36)
		local _, popAtt = createVFXAnchor("VFXTambourHype", sourcePos, 0.36)
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "TambourHypeSparks"
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 244, 180), hypeCol)
		sparks.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		sparks.Transparency = NumberSequence.new(0.10, 1)
		sparks.Lifetime = NumberRange.new(0.18, 0.30)
		sparks.Speed = NumberRange.new(3.0, 6.0)
		sparks.SpreadAngle = Vector2.new(85, 85)
		sparks.LightEmission = 0.82
		sparks.Enabled = false
		applyFlipbookIfAvailable(sparks, "SparkleBubble")
		sparks.Parent = popAtt
		sparks:Emit(math.min(5, scaleCount(5)))
	elseif ab == "Swarm" or ab == "Buzz" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_RucheBuzz", "ZombieRuche", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local beeGold = Color3.fromRGB(255, 210, 64)
		local groundPos = Vector3.new(sourcePos.X, math.max(1.12, sourcePos.Y - 0.8), sourcePos.Z)
		spawnShockRingMesh(groundPos, beeGold, 0.60, 3.0, 0.28)
		local _, popAtt = createVFXAnchor("VFXRucheBuzz", sourcePos, 0.38)
		local drones = Instance.new("ParticleEmitter")
		drones.Name = "RucheDroneBuzz"
		drones.Color = ColorSequence.new(beeGold, Color3.fromRGB(60, 50, 25))
		drones.Size = NumberSequence.new(scaleSize(0.32), 0.05)
		drones.Transparency = NumberSequence.new(0.10, 1)
		drones.Lifetime = NumberRange.new(0.22, 0.36)
		drones.Speed = NumberRange.new(3.5, 7.0)
		drones.SpreadAngle = Vector2.new(105, 105)
		drones.LightEmission = 0.72
		drones.Enabled = false
		applyFlipbookIfAvailable(drones, "SparkleBubble")
		drones.Parent = popAtt
		drones:Emit(math.min(5, scaleCount(5)))
	elseif ab == "Reflect" or ab == "Mirror" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_MiroirSparkle", "ZombieMiroir", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local silverCyan = Color3.fromRGB(205, 245, 255)
		spawnCoreFlash(sourcePos, Color3.new(1, 1, 1), scaleSize(0.45), scaleSize(1.55), 0.16)
		local _, popAtt = createVFXAnchor("VFXMiroirReflect", sourcePos, 0.34)
		local glints = Instance.new("ParticleEmitter")
		glints.Name = "MiroirDiscoGlints"
		glints.Color = ColorSequence.new(Color3.new(1, 1, 1), silverCyan)
		glints.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		glints.Transparency = NumberSequence.new(0.06, 1)
		glints.Lifetime = NumberRange.new(0.16, 0.28)
		glints.Speed = NumberRange.new(3.5, 7.2)
		glints.SpreadAngle = Vector2.new(100, 100)
		glints.LightEmission = 0.90
		glints.Enabled = false
		applyFlipbookIfAvailable(glints, "IceShatter")
		glints.Parent = popAtt
		glints:Emit(math.min(5, scaleCount(5)))
	elseif ab == "Smoke" or ab == "SmokePuff" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_FumeePoof", "ZombieFumee", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		-- Pouf ninja STRICTEMENT translucide (Transparency >= 0.48, 0 brouillard opaque)
		local smokeCol = Color3.fromRGB(168, 150, 210)
		local groundPos = Vector3.new(sourcePos.X, math.max(1.12, sourcePos.Y - 0.8), sourcePos.Z)
		spawnShockRingMesh(groundPos, smokeCol, 0.65, 3.2, 0.28)
		local _, popAtt = createVFXAnchor("VFXFumeePuff", sourcePos, 0.36)
		local puff = Instance.new("ParticleEmitter")
		puff.Name = "FumeeNinjaPuff"
		puff.Color = ColorSequence.new(Color3.fromRGB(220, 212, 240), smokeCol)
		puff.Size = NumberSequence.new(scaleSize(0.45), scaleSize(0.85))
		puff.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.48),
			NumberSequenceKeypoint.new(0.65, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		puff.Lifetime = NumberRange.new(0.20, 0.34)
		puff.Speed = NumberRange.new(2.2, 4.8)
		puff.SpreadAngle = Vector2.new(90, 90)
		puff.LightEmission = 0.35
		puff.Enabled = false
		applyFlipbookIfAvailable(puff, "SparkleBubble")
		puff.Parent = popAtt
		puff:Emit(math.min(5, scaleCount(5)))
	elseif ab == "Split" or ab == "Pop" then
		triggerZombieAnimSafe(zModel, "ZSpecialCast")
		playAbilityAudioDeduped("Zombie_GigognePop", "ZombieGigogne", sourcePos, false)
		if not tryAcquireBudget(false) then
			return
		end
		local popPink = Color3.fromRGB(255, 156, 230)
		spawnCoreFlash(sourcePos, Color3.fromRGB(255, 235, 250), scaleSize(0.40), scaleSize(1.40), 0.16)
		spawnSimpleBurstRing(sourcePos, popPink, 0.6, 3.4, 0.30)
		local _, popAtt = createVFXAnchor("VFXGigognePop", sourcePos, 0.36)
		local pop = Instance.new("ParticleEmitter")
		pop.Name = "GigogneSplitSparkles"
		pop.Color = ColorSequence.new(Color3.fromRGB(255, 235, 250), popPink)
		pop.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		pop.Transparency = NumberSequence.new(0.08, 1)
		pop.Lifetime = NumberRange.new(0.18, 0.30)
		pop.Speed = NumberRange.new(3.5, 6.8)
		pop.SpreadAngle = Vector2.new(110, 110)
		pop.LightEmission = 0.80
		pop.Enabled = false
		applyFlipbookIfAvailable(pop, "SparkleBubble")
		pop.Parent = popAtt
		pop:Emit(math.min(5, scaleCount(5)))
	elseif ab == "SlamDrill" or ab == "Slam" then
		triggerZombieAnimSafe(zModel, "ZSlamDrill")
		playAbilityAudioDeduped("Zombie_TitanChantierSlam", "ZombieTitanChantier", sourcePos, true)
		if not tryAcquireBudget(true) then
			return
		end
		local titanAmber = Color3.fromRGB(255, 140, 42)
		local groundPos = Vector3.new(targetPos.X, math.max(1.12, targetPos.Y - 0.8), targetPos.Z)
		spawnShockRingMesh(groundPos, titanAmber, 1.2, 7.6, 0.45)
		spawnCoreFlash(
			groundPos + Vector3.new(0, 0.6, 0),
			Color3.fromRGB(255, 232, 175),
			scaleSize(0.55),
			scaleSize(2.0),
			0.20
		)
		local _, popAtt = createVFXAnchor("VFXTitanSlam", groundPos + Vector3.new(0, 0.6, 0), 0.42)
		local debris = Instance.new("ParticleEmitter")
		debris.Name = "TitanDrillSparks"
		debris.Color = ColorSequence.new(Color3.fromRGB(255, 232, 175), titanAmber)
		debris.Size = NumberSequence.new(scaleSize(0.46), 0.05)
		debris.Transparency = NumberSequence.new(0.12, 1)
		debris.Lifetime = NumberRange.new(0.22, 0.36)
		debris.Speed = NumberRange.new(4.5, 9.5)
		debris.EmissionDirection = Enum.NormalId.Top
		debris.SpreadAngle = Vector2.new(85, 85)
		debris.LightEmission = 0.78
		debris.Enabled = false
		applyFlipbookIfAvailable(debris, "CartoonImpact")
		debris.Parent = popAtt
		debris:Emit(math.min(5, scaleCount(5)))
		-- Vignette douce coupée strictement en Qualité Léger
		if currentQuality ~= "Leger" and currentContext.ShowBossVignette then
			local durV = math.clamp(tonumber(durationSec) or 0.22, 0.14, 0.35)
			currentContext.ShowBossVignette(titanAmber, 0.20, durV)
		end
	end
end

-- Aura Coup de Jus / Survoltage 4 s ("JB") conforme Charte Juice Niv. 4 :
-- anneau sol + étincelles non opaques teintées par l'élément, 0 flash plein écran, 0 Highlight
local function playJuiceBoostAuraFX(worldPos: Vector3, ev: CombatVFXEvent)
	local dur = math.clamp(tonumber(ev.dur) or 4.0, 0.5, 6.0)
	local plantModel = if typeof(ev.m) == "Instance" and ev.m:IsA("Model")
		then ev.m
		elseif typeof(ev.pModel) == "Instance" and ev.pModel:IsA("Model") then ev.pModel
		else nil
	triggerPlantJuiceAnimSafe(worldPos, plantModel, dur)

	if AudioConfig.GetSound("Juice_Activate") then
		AudioManager.Play3D("Juice_Activate", worldPos)
	elseif AudioConfig.GetSound("Plant_Fertilize") then
		AudioManager.Play3D("Plant_Fertilize", worldPos)
	end

	if not tryAcquireBudget(true) then
		return
	end

	local style = resolveElementStyle(ev.e, ev.sp, ev.c)
	local auraColor = if ev.e and ev.e ~= "Neutre" then style.primary else Color3.fromRGB(255, 218, 72)
	local auraCore = Color3.fromRGB(255, 250, 210)
	local preset = getPreset()

	-- 1) Anneau d'activation au sol + micro pop central (0 flash plein écran, 0 Highlight)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)
	spawnShockRingMesh(groundPos, auraColor, 0.85, 4.8, 0.38)
	spawnCoreFlash(worldPos + Vector3.new(0, 1.3, 0), auraCore, scaleSize(0.40), scaleSize(1.65), 0.18)

	-- 2) Émetteur d'étincelles non opaques pendant 4.0 s autour de la plante survoltée
	local _, auraAtt = createVFXAnchor("VFXJuiceBoostAura", worldPos + Vector3.new(0, 1.35, 0), dur + 0.45)
	local aura = Instance.new("ParticleEmitter")
	aura.Name = "JuiceBoostSparkles"
	aura.Color = ColorSequence.new(auraCore, auraColor)
	aura.Size = NumberSequence.new(scaleSize(0.40), 0.05)
	aura.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.18),
		NumberSequenceKeypoint.new(0.7, 0.42),
		NumberSequenceKeypoint.new(1, 1),
	})
	aura.Lifetime = NumberRange.new(0.32, 0.54)
	aura.Rate = if preset.allowAmbientCategoryParticles then 9 else 4
	aura.Speed = NumberRange.new(1.8, 4.4)
	aura.EmissionDirection = Enum.NormalId.Top
	aura.SpreadAngle = Vector2.new(60, 60)
	aura.LightEmission = 0.82
	applyFlipbookIfAvailable(aura, "SparkleBubble")
	aura.Parent = auraAtt
	aura:Emit(math.min(6, scaleCount(5)))

	task.delay(math.max(0.1, dur - 0.2), function()
		if aura.Parent then
			aura.Enabled = false
		end
	end)
end

-- Effet Synergie d'organes ("SYN") : arc prisme cyan AimantCristal ou flash synergie sobre
local function playSynergyVFX(worldPos: Vector3, ev: CombatVFXEvent)
	if not tryAcquireBudget(false) then
		return
	end
	local preset = getPreset()
	local style = resolveElementStyle(ev.e, ev.sp, ev.c)
	local prismColor = if typeof(ev.c) == "Color3"
		then ev.c :: Color3
		elseif ev.e and ev.e ~= "Neutre" then style.primary
		else Color3.fromRGB(92, 232, 255)
	local prismCore = Color3.fromRGB(232, 253, 255)

	local hasTarget = type(ev.tx) == "number" and type(ev.ty) == "number" and type(ev.tz) == "number"
	if hasTarget then
		local targetPos = Vector3.new(ev.tx :: number, ev.ty :: number, ev.tz :: number)
		spawnCoreFlash(worldPos, prismCore, scaleSize(0.30), scaleSize(1.05), 0.14)
		spawnCoreFlash(targetPos, prismCore, scaleSize(0.35), scaleSize(1.25), 0.16)

		if preset.allowTrails and (targetPos - worldPos).Magnitude > 0.25 then
			local _, srcAtt = createVFXAnchor("VFXSynSrc", worldPos, 0.30)
			local _, dstAtt = createVFXAnchor("VFXSynDst", targetPos, 0.30)
			local beam = Instance.new("Beam")
			beam.Name = "SynergyPrismBeam"
			beam.Attachment0 = srcAtt
			beam.Attachment1 = dstAtt
			beam.FaceCamera = true
			beam.LightEmission = 0.85
			beam.Color = ColorSequence.new(prismCore, prismColor)
			beam.Transparency = NumberSequence.new(0.18, 0.35)
			beam.Width0 = 0.22
			beam.Width1 = 0.32
			local beamTex = VFXAssets.Trails and (VFXAssets.Trails.EnergyRibbon or VFXAssets.Trails.CleanStreak)
			if type(beamTex) == "string" and beamTex ~= "" then
				beam.Texture = beamTex
				beam.TextureMode = Enum.TextureMode.Stretch
			end
			beam.Parent = srcAtt
			TweenService:Create(beam, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Width0 = 0.02,
				Width1 = 0.02,
			}):Play()
			Debris:AddItem(beam, 0.24)
		end

		local _, popAtt = createVFXAnchor("VFXSynPop", targetPos, 0.36)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "SynergyPrismBurst"
		burst.Color = ColorSequence.new(prismCore, prismColor)
		burst.Size = NumberSequence.new(scaleSize(0.38), 0.04)
		burst.Transparency = NumberSequence.new(0.08, 1)
		burst.Lifetime = NumberRange.new(0.16, 0.28)
		burst.Speed = NumberRange.new(3.0, 6.5)
		burst.SpreadAngle = Vector2.new(90, 90)
		burst.LightEmission = 0.82
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "IceShatter")
		burst.Parent = popAtt
		burst:Emit(math.min(5, scaleCount(4)))
	else
		spawnCoreFlash(worldPos, prismCore, scaleSize(0.38), scaleSize(1.35), 0.16)
		local _, popAtt = createVFXAnchor("VFXSynPop", worldPos, 0.36)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "SynergyBurst"
		burst.Color = ColorSequence.new(prismCore, prismColor)
		burst.Size = NumberSequence.new(scaleSize(0.40), 0.04)
		burst.Transparency = NumberSequence.new(0.08, 1)
		burst.Lifetime = NumberRange.new(0.18, 0.32)
		burst.Speed = NumberRange.new(2.5, 5.5)
		burst.SpreadAngle = Vector2.new(85, 85)
		burst.LightEmission = 0.80
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "SparkleBubble")
		burst.Parent = popAtt
		burst:Emit(math.min(5, scaleCount(4)))
	end
end

-- API Publique : exécute un événement micro-batché issu de `CombatVFXBatch`
function VFXManager.PlayCombatEvent(ev: CombatVFXEvent)
	if type(ev) ~= "table" then
		return
	end
	local pos: Vector3? = if typeof(ev.p) == "Vector3"
		then ev.p
		elseif type(ev.x) == "number" and type(ev.y) == "number" and type(ev.z) == "number" then Vector3.new(
			ev.x,
			ev.y,
			ev.z :: number
		)
		else nil
	if not pos then
		return
	end
	local kind = tostring(ev.k or ev.t or "H")
	local zTypeStr = if type(ev.z) == "string" then ev.z else nil
	local profile = getJuiceProfile()

	if kind == "ZAB" or ev.t == "ZAB" then
		if not isWithinDistance(pos) then
			return
		end
		local ab = tostring(ev.ab or "")
		local zModel = if typeof(ev.zModel) == "Instance" and ev.zModel:IsA("Model") then ev.zModel else nil
		if ab == "Heal" then
			triggerZombieAnimSafe(zModel, "ZHealCast")

			local sourcePos = pos
			if zModel and zModel.Parent then
				sourcePos = getCachedNamedSocketPosition(zModel, "Muzzle_Heal", pos)
			end

			local targetPos = if type(ev.tx) == "number"
					and type(ev.ty) == "number"
					and type(ev.tz) == "number"
				then Vector3.new(ev.tx, ev.ty, ev.tz)
				else pos

			local nowClock = os.clock()
			if (nowClock - lastHealAudioClock) >= 0.12 then
				lastHealAudioClock = nowClock
				if AudioConfig.GetSound("Zombie_InfirmierHeal") then
					AudioManager.Play3D("Zombie_InfirmierHeal", sourcePos)
				else
					AudioManager.PlayZombieEvent("capacite_speciale", "ZombieInfirmier", sourcePos)
				end
			end

			playZombieHealVFX(sourcePos, targetPos)
		elseif ab == "Lob" then
			triggerZombieAnimSafe(zModel, "ZLobThrow")
			local sourcePos = pos
			if zModel and zModel.Parent then
				sourcePos = getCachedNamedSocketPosition(zModel, "Muzzle_Lob", pos)
			end
			local targetPos = if type(ev.tx) == "number"
					and type(ev.ty) == "number"
					and type(ev.tz) == "number"
				then Vector3.new(ev.tx, ev.ty, ev.tz)
				else (sourcePos + Vector3.new(-16, 0, 0))
			local nowClock = os.clock()
			if (nowClock - lastZombieAbilityAudioClock) >= 0.12 then
				lastZombieAbilityAudioClock = nowClock
				if AudioConfig.GetSound("Zombie_CatapulteLob") then
					AudioManager.Play3D("Zombie_CatapulteLob", sourcePos)
				else
					AudioManager.PlayZombieEvent("capacite_speciale", "ZombieCatapulte", sourcePos)
				end
			end
			playCatapultLobProjectileFX(sourcePos, targetPos, ev.dur)
		elseif ab == "Vault" then
			triggerZombieAnimSafe(zModel, "ZPoleVault")
			local targetPos = if type(ev.tx) == "number"
					and type(ev.ty) == "number"
					and type(ev.tz) == "number"
				then Vector3.new(ev.tx, ev.ty, ev.tz)
				else (pos + Vector3.new(-5.5, 0, 0))
			local nowClock = os.clock()
			if (nowClock - lastZombieAbilityAudioClock) >= 0.12 then
				lastZombieAbilityAudioClock = nowClock
				if AudioConfig.GetSound("Zombie_ParkourVault") then
					AudioManager.Play3D("Zombie_ParkourVault", pos)
				else
					AudioManager.PlayZombieEvent("capacite_speciale", "ZombieParkour", pos)
				end
			end
			playParkourVaultFX(pos, targetPos, zModel, ev.dur)
		else
			local targetPos = if type(ev.tx) == "number"
					and type(ev.ty) == "number"
					and type(ev.tz) == "number"
				then Vector3.new(ev.tx, ev.ty, ev.tz)
				else pos
			playLot23ZombieAbilityVFX(ab, pos, targetPos, zModel, ev.dur)
		end
		return
	elseif kind == "PAB" or ev.t == "PAB" then
		if isWithinDistance(pos) then
			playPlantAbilityVFX(pos, tostring(ev.sp or ""), tostring(ev.ab or ""), ev.tx, ev.ty, ev.tz)
		end
		return
	elseif kind == "JB" or ev.t == "JB" then
		if isWithinDistance(pos) then
			playJuiceBoostAuraFX(pos, ev)
		end
		return
	elseif kind == "SYN" or ev.t == "SYN" then
		if isWithinDistance(pos) then
			playSynergyVFX(pos, ev)
		end
		return
	end

	if kind == "S" then
		if not isWithinDistance(pos) then
			return
		end
		local broken = ev.b == true
		AudioManager.PlayCombatEvent("S", pos, { b = broken, e = ev.e, sp = ev.sp, z = zTypeStr, r = ev.r })
		flashZombieNearPos(pos, "Shield")
		if tryAcquireBudget(broken) then
			playShieldBlockOrShatter(pos, broken)
		end
		if currentContext.SpawnFloatingBillboard then
			local label = if broken then "💥 Bouclier brisé !" else "🛡️ Bloqué !"
			local col = if broken then Color3.fromRGB(255, 215, 70) else Color3.fromRGB(80, 215, 255)
			currentContext.SpawnFloatingBillboard(pos + Vector3.new(0, 1.8, 0), label, col, 18, 2.2, 0.9, broken)
		end
	elseif kind == "X" then
		if not isWithinDistance(pos) then
			return
		end
		AudioManager.PlayCombatEvent("X", pos, { e = ev.e, sp = ev.sp, z = zTypeStr, r = ev.r })
		flashZombieNearPos(pos, "Crit")
		if type(ev.d) == "number" and ev.d > 0 and profile.damagePopScale > 0 and currentContext.SpawnDamageNumber then
			currentContext.SpawnDamageNumber(pos, ev.d, "X", ev.e)
		end
		if not tryAcquireBudget(true) then
			return
		end
		local style = resolveElementStyle(ev.e, ev.sp, ev.c)
		playStandardOrElementalImpact(pos, style, "X", ev.r)
	elseif kind == "Crit" then
		if not isWithinDistance(pos) then
			return
		end
		AudioManager.PlayCombatEvent("Crit", pos, { e = ev.e, sp = ev.sp, z = zTypeStr })
		flashZombieNearPos(pos, "Crit")
		if type(ev.d) == "number" and ev.d > 0 and profile.damagePopScale > 0 and currentContext.SpawnDamageNumber then
			currentContext.SpawnDamageNumber(pos, ev.d, "Crit", ev.e)
		end
		if not tryAcquireBudget(true) then
			return
		end
		local style = resolveElementStyle("Brainrot", ev.sp, ev.c)
		playStandardOrElementalImpact(pos, style, "Crit", nil)
	elseif kind == "D" then
		if not isWithinDistance(pos) then
			return
		end
		AudioManager.PlayCombatEvent("D", pos, { e = ev.e, sp = ev.sp, z = zTypeStr })
		if not tryAcquireBudget(true) then
			return
		end
		playZombieDeathFX(pos, zTypeStr)
	elseif kind == "B" or kind == "T" then
		if not isWithinDistance(pos) then
			return
		end
		AudioManager.PlayCombatEvent(kind, pos, { e = ev.e, sp = ev.sp, z = zTypeStr })
		if kind == "T" then
			flashZombieNearPos(pos, "Normal")
			if
				type(ev.d) == "number"
				and ev.d > 0
				and profile.damagePopScale > 0
				and currentContext.SpawnDamageNumber
			then
				currentContext.SpawnDamageNumber(pos, ev.d, "T", ev.e)
			end
		end
		if not tryAcquireBudget(false) then
			return
		end
		playBiteOrThornsFX(pos, kind)
	elseif kind == "J" then
		VFXManager.PlayJumpDust(pos)
	elseif kind == "P" then
		if isWithinDistance(pos) then
			AudioManager.PlayCombatEvent("P", pos, { sp = ev.sp })
			VFXManager.PlayImpact(pos, ev.e, ev.sp, ev.c, "P")
		end
	elseif kind == "W" then
		if isWithinDistance(pos) then
			local wId = ev.sp or zTypeStr
			local EVOLVED_WEED_SOUND_KEYS: { [string]: string } = {
				Paniquille = "Weed_PaniquilleScream",
				PitiePousse = "Weed_PitiePousseScream",
				RonflHerbe = "Weed_RonflHerbeScream",
				RougiPousse = "Weed_RougiPousseScream",
				RigolHerbe = "Weed_RigolHerbeScream",
				RonceRage = "Weed_RonceRageScream",
				CramponPousse = "Weed_CramponPousseScream",
				ChocRacine = "Weed_ChocRacineScream",
				DivaFleur = "Weed_DivaFleurScream",
				TruffeRoi = "Weed_TruffeRoiScream",
			}
			local screamSoundKey = if type(wId) == "string" then EVOLVED_WEED_SOUND_KEYS[wId] else nil
			if screamSoundKey and AudioConfig.GetSound(screamSoundKey) then
				local nowClock = os.clock()
				if (nowClock - lastWeedScreamAudioClock) >= 0.18 then
					lastWeedScreamAudioClock = nowClock
					AudioManager.Play3D(screamSoundKey, pos)
				end
			else
				AudioManager.PlayWeedScream(ev.sp, zTypeStr, pos)
			end
		end
	else
		if isWithinDistance(pos) then
			AudioManager.PlayCombatEvent(kind, pos, { e = ev.e, sp = ev.sp, z = zTypeStr, r = ev.r })
			if kind == "H" then
				flashZombieNearPos(pos, "Normal")
				if
					type(ev.d) == "number"
					and ev.d > 0
					and profile.damagePopScale > 0
					and currentContext.SpawnDamageNumber
				then
					currentContext.SpawnDamageNumber(pos, ev.d, "H", ev.e)
				end
			end
		end
		VFXManager.PlayImpact(pos, ev.e, ev.sp, ev.c, kind)
	end
end

-- Résout la machine ADN la plus proche (Hub GeneticsMachine ou PorchMachine de parcelle, repli joueur)
local function resolveLabFusionPosition(): Vector3?
	local refPos = getReferencePosition()
	local bestPos: Vector3? = nil
	local bestDist = math.huge

	local function considerInstance(inst: Instance?)
		if not inst then
			return
		end
		local pos: Vector3? = if inst:IsA("Model")
			then inst:GetPivot().Position
			elseif inst:IsA("BasePart") then inst.Position
			else nil
		if not pos then
			return
		end
		if refPos then
			local d = (pos - refPos).Magnitude
			if d < bestDist then
				bestDist = d
				bestPos = pos
			end
		elseif not bestPos then
			bestPos = pos
		end
	end

	local gw = Workspace:FindFirstChild("GameWorld")
	local hub = if gw then gw:FindFirstChild("Hub") else nil
	if hub then
		considerInstance(hub:FindFirstChild("GeneticsMachine"))
	end
	local plots = if gw then gw:FindFirstChild("Plots") else nil
	if plots then
		for _, plotModel in ipairs(plots:GetChildren()) do
			local env = plotModel:FindFirstChild("Environment")
			if env then
				local porch = env:FindFirstChild("PorchMachine")
				if porch then
					local blenderShell = porch:FindFirstChild("BlenderShell")
					local meshPorch = (if blenderShell then blenderShell:FindFirstChild("Mesh_PorchMachine") else nil)
						or porch:FindFirstChild("Mesh_PorchMachine", true)
					considerInstance(meshPorch or porch)
				end
			end
		end
	end

	if bestPos and (not refPos or bestDist <= VFXConfig.CULL_DISTANCE_STUDS) then
		return bestPos
	end
	return refPos
end

-- Effet Labo ADN (`LabFusion`) : double hélice rotative + spirale cyan/magenta + explosion dorée si Recette Secrète
local function playLabFusionFX(worldPos: Vector3, data: { [string]: any })
	local cyan = Color3.fromRGB(39, 215, 255)
	local magenta = Color3.fromRGB(255, 58, 168)
	local gold = Color3.fromRGB(255, 224, 54)
	local isSecret = data.isSecretRecipe == true
	local duration = if isSecret then 1.05 else 0.85
	local centerPos = worldPos + Vector3.new(0, 3.2, 0)

	spawnShockRingMesh(Vector3.new(worldPos.X, math.max(1.12, worldPos.Y + 0.12), worldPos.Z), cyan, 0.9, 5.2, 0.45)
	spawnCoreFlash(centerPos, if isSecret then gold else magenta, 0.7, if isSecret then 3.2 else 2.2, 0.28)

	-- Hélice ADN 3D low-poly (`VFXMesh_DNAHelix`) rotative et montante
	local helixTemplate = VFXAssets.GetMeshTemplate(VFXAssets.MeshNames.DNAHelix)
	local helixPart: BasePart
	if helixTemplate then
		local cloned = helixTemplate:Clone()
		cloned.Name = "VFXLabDNAHelix"
		cloned.Color = if isSecret then gold else cyan
		cloned.Material = Enum.Material.Neon
		cloned.Transparency = 0.08
		cloned.Anchored = true
		cloned.CanCollide = false
		cloned.CanQuery = false
		cloned.CanTouch = false
		cloned.CastShadow = false
		cloned.Size = helixTemplate.Size * 0.72
		cloned.CFrame = CFrame.new(centerPos)
		helixPart = cloned
	else
		local fallback = Instance.new("Part")
		fallback.Name = "VFXLabDNAHelixFallback"
		fallback.Shape = Enum.PartType.Cylinder
		fallback.Material = Enum.Material.Neon
		fallback.Color = cyan
		fallback.Transparency = 0.1
		fallback.Anchored = true
		fallback.CanCollide = false
		fallback.CanQuery = false
		fallback.CanTouch = false
		fallback.CastShadow = false
		fallback.Size = Vector3.new(3.6, 1.4, 1.4)
		fallback.CFrame = CFrame.new(centerPos) * CFrame.Angles(0, 0, math.rad(90))
		helixPart = fallback
	end
	helixPart.Parent = ensureVFXRoot()
	Debris:AddItem(helixPart, duration + 0.1)

	local baseHelixSize = helixPart.Size
	local startClock = os.clock()
	local ownerTrove = moduleTrove
	table.insert(activeRenderJobs, {
		step = function(_dt: number, nowClock: number): boolean
			if not helixPart.Parent or moduleTrove ~= ownerTrove then
				return false
			end
			local elapsed = nowClock - startClock
			if elapsed >= duration then
				if helixPart.Parent then
					helixPart:Destroy()
				end
				return false
			end
			local u = elapsed / duration
			local rise = u * 1.4
			local sc = 0.75 + 0.45 * math.sin(u * math.pi)
			helixPart.Size = baseHelixSize * sc
			helixPart.CFrame = CFrame.new(centerPos + Vector3.new(0, rise, 0)) * CFrame.Angles(0, elapsed * 6.2, 0)
			helixPart.Transparency = if u > 0.65 then (u - 0.65) / 0.35 else 0.08
			return true
		end,
		onCleanup = function()
			if helixPart.Parent then
				helixPart:Destroy()
			end
		end,
	})

	-- Double spirale d'étincelles cyan (#27D7FF) & magenta (#FF3AA8)
	local _, att = createVFXAnchor("VFXLabFusionSparkles", centerPos, duration + 0.1)
	local spiralCyan = Instance.new("ParticleEmitter")
	spiralCyan.Name = "LabSpiralCyan"
	spiralCyan.Color = ColorSequence.new(Color3.new(1, 1, 1), cyan)
	spiralCyan.Size = NumberSequence.new(0.45, 0.06)
	spiralCyan.Transparency = NumberSequence.new(0.05, 1)
	spiralCyan.Lifetime = NumberRange.new(0.35, 0.58)
	spiralCyan.Speed = NumberRange.new(4, 9)
	spiralCyan.SpreadAngle = Vector2.new(130, 130)
	spiralCyan.Drag = 3.5
	spiralCyan.LightEmission = 0.85
	spiralCyan.Enabled = false
	applyFlipbookIfAvailable(spiralCyan, "SparkleBubble")
	spiralCyan.Parent = att
	spiralCyan:Emit(scaleCount(8))

	local spiralMag = Instance.new("ParticleEmitter")
	spiralMag.Name = "LabSpiralMagenta"
	spiralMag.Color = ColorSequence.new(Color3.new(1, 1, 1), magenta)
	spiralMag.Size = NumberSequence.new(0.45, 0.06)
	spiralMag.Transparency = NumberSequence.new(0.05, 1)
	spiralMag.Lifetime = NumberRange.new(0.35, 0.58)
	spiralMag.Speed = NumberRange.new(4, 9)
	spiralMag.SpreadAngle = Vector2.new(130, 130)
	spiralMag.Drag = 3.5
	spiralMag.LightEmission = 0.85
	spiralMag.Enabled = false
	applyFlipbookIfAvailable(spiralMag, "SparkleBubble")
	spiralMag.Parent = att
	spiralMag:Emit(scaleCount(8))

	if isSecret then
		-- Explosion dorée Recette Secrète (#FFE036)
		spawnShockRingMesh(Vector3.new(worldPos.X, math.max(1.14, worldPos.Y + 0.16), worldPos.Z), gold, 1.2, 7.8, 0.55)
		spawnImpactBurstMesh(centerPos, gold, 0.65, 2.4, 0.35)
		triggerCameraMicroShake(centerPos, 0.20, 0.32)

		local goldBurst = Instance.new("ParticleEmitter")
		goldBurst.Name = "SecretRecipeGoldBurst"
		goldBurst.Color = ColorSequence.new(Color3.fromRGB(255, 248, 180), gold)
		goldBurst.Size = NumberSequence.new(0.68, 0.08)
		goldBurst.Transparency = NumberSequence.new(0.04, 1)
		goldBurst.Lifetime = NumberRange.new(0.40, 0.72)
		goldBurst.Speed = NumberRange.new(7, 15)
		goldBurst.SpreadAngle = Vector2.new(180, 180)
		goldBurst.Drag = 3.2
		goldBurst.LightEmission = 0.9
		goldBurst.Enabled = false
		applyFlipbookIfAvailable(goldBurst, "SparkleBubble")
		goldBurst.Parent = att
		goldBurst:Emit(scaleCount(14))
	end
end

-- Helpers Paniquille : lecture/restauration exacte à 0.0000 st du pivot et des bras feuilles
local function getWeedWorldPivot(inst: Instance): CFrame?
	if inst:IsA("Model") then
		return inst:GetPivot()
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end
	return nil
end

local function setWeedWorldPivot(inst: Instance, cf: CFrame)
	if inst:IsA("Model") then
		inst:PivotTo(cf)
	elseif inst:IsA("BasePart") then
		inst.CFrame = cf
	end
end

-- Parcours itératif via GetChildren() (évite l'allocation de GetDescendants() sur les hot paths)
local function visitChildrenIterative(rootInst: Instance, visitor: (inst: Instance) -> boolean?)
	local stack: { Instance } = { rootInst }
	while #stack > 0 do
		local cur = table.remove(stack) :: Instance
		for _, child in ipairs(cur:GetChildren()) do
			local enter = visitor(child)
			if enter ~= false then
				table.insert(stack, child)
			end
		end
	end
end

local function restoreReactiveWeedPose(entry: ReactiveWeedEntry)
	if not entry.model.Parent then
		entry.isReacting = false
		return
	end
	setWeedWorldPivot(entry.model, entry.basePivot)
	if entry.partA and entry.partA.Parent and entry.partARel then
		entry.partA.CFrame = entry.basePivot * entry.partARel
	end
	if entry.partB and entry.partB.Parent and entry.partBRel then
		entry.partB.CFrame = entry.basePivot * entry.partBRel
	end
	entry.isReacting = false
end

-- Nettoie un éventuel hold d'herbe en cours en restaurant strictement son CFrame/Pivot si non arrachée
local function stopActiveWeedHold(restoreIfNotPulled: boolean)
	local hold = activeWeedHold
	if not hold then
		return
	end
	activeWeedHold = nil
	if hold.promptAncestryConn then
		hold.promptAncestryConn:Disconnect()
		hold.promptAncestryConn = nil
	end
	if hold.targetAncestryConn then
		hold.targetAncestryConn:Disconnect()
		hold.targetAncestryConn = nil
	end
	if restoreIfNotPulled and not hold.hiddenByPull and hold.target.Parent then
		local rEntry = reactiveWeedEntries[hold.target]
		if rEntry then
			rEntry.basePivot = hold.savedPivot
			restoreReactiveWeedPose(rEntry)
		else
			setWeedWorldPivot(hold.target, hold.savedPivot)
		end
	end
end

local function resolveWeedInstanceFromPrompt(prompt: ProximityPrompt): Instance?
	local cur: Instance? = prompt.Parent
	while cur and cur ~= Workspace do
		if cur:GetAttribute("WeedId") ~= nil or (cur.Parent and cur.Parent.Name == "WeedsContainer") then
			return cur
		end
		cur = cur.Parent
	end
	return if prompt.Parent and prompt.Parent:IsA("BasePart") then prompt.Parent else nil
end

local function findNearestServerWeed(worldPos: Vector3): Instance?
	local gw = Workspace:FindFirstChild("GameWorld")
	local hub = if gw then gw:FindFirstChild("Hub") else nil
	local wz = if hub then hub:FindFirstChild("WeedZone") else nil
	local container = if wz then wz:FindFirstChild("WeedsContainer") else nil
	local best: Instance? = nil
	-- Rayon élargi (6.0 st) pour couvrir toutes les herbes M5 (2.9–4.2 st de haut)
	local bestDist = 6.0
	if container then
		for _, child in ipairs(container:GetChildren()) do
			local cPos: Vector3? = if child:IsA("Model")
				then child:GetPivot().Position
				elseif child:IsA("BasePart") then child.Position
				else nil
			if cPos then
				local d = (cPos - worldPos).Magnitude
				if d <= bestDist then
					bestDist = d
					best = child
				end
			end
		end
	end
	if not best and activeWeedHold and activeWeedHold.target.Parent then
		local hPos = activeWeedHold.savedPivot.Position
		if (hPos - worldPos).Magnitude <= 6.0 then
			best = activeWeedHold.target
		end
	end
	return best
end

local function hideServerWeedLocally(weedInst: Instance)
	if weedInst:IsA("BasePart") then
		weedInst.LocalTransparencyModifier = 1
	end
	visitChildrenIterative(weedInst, function(desc: Instance): boolean?
		if desc:IsA("BasePart") then
			desc.LocalTransparencyModifier = 1
		elseif desc:IsA("ProximityPrompt") or desc:IsA("ParticleEmitter") or desc:IsA("BillboardGui") then
			(desc :: any).Enabled = false
		end
		return true
	end)
end

local function sanitizeWeedVisualInstance(root: Instance)
	local toDestroy: { Instance } = {}
	visitChildrenIterative(root, function(desc: Instance): boolean?
		if
			desc:IsA("ProximityPrompt")
			or desc:IsA("ClickDetector")
			or desc:IsA("Script")
			or desc:IsA("LocalScript")
			or desc:IsA("Highlight")
			or desc:IsA("SelectionBox")
			or desc:IsA("Constraint")
			or desc:IsA("JointInstance")
		then
			table.insert(toDestroy, desc)
			return false
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CanQuery = false
			desc.CanTouch = false
			desc.CastShadow = false
		end
		return true
	end)
	for _, inst in ipairs(toDestroy) do
		inst:Destroy()
	end
	if root:IsA("BasePart") then
		root.Anchored = true
		root.CanCollide = false
		root.CanQuery = false
		root.CanTouch = false
		root.CastShadow = false
	end
end

local function createClientWeedVisualClone(
	weedId: string,
	fallbackColor: Color3,
	weedScale: number,
	startPivot: CFrame
): (Instance, { WeedClonePartEntry })
	local visual: Instance
	local cachedSanitized = if weedId ~= "" then sanitizedWeedTemplates[weedId] else nil
	if cachedSanitized then
		visual = cachedSanitized:Clone()
	else
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local weedsFolder = if assets then assets:FindFirstChild("Weeds") else nil
		local tpl = if weedsFolder and weedId ~= "" then weedsFolder:FindFirstChild(weedId) else nil
		if tpl and (tpl:IsA("Model") or tpl:IsA("BasePart")) then
			local baseClean = tpl:Clone()
			sanitizeWeedVisualInstance(baseClean)
			if weedId ~= "" then
				sanitizedWeedTemplates[weedId] = baseClean
				visual = baseClean:Clone()
			else
				visual = baseClean
			end
		else
			local tuft = Instance.new("Model")
			tuft.Name = "ClientWeedTuftFallback"
			for i = 1, 3 do
				local blade = Instance.new("Part")
				blade.Name = "Blade_" .. tostring(i)
				blade.Size = Vector3.new(0.45, 1.6, 0.45)
				blade.Material = Enum.Material.Grass
				blade.Color = fallbackColor
				blade.Anchored = true
				blade.CanCollide = false
				blade.CanQuery = false
				blade.CanTouch = false
				blade.CastShadow = false
				local ang = math.rad((i - 1) * 120)
				blade.CFrame = CFrame.new(math.cos(ang) * 0.35, 0.8, math.sin(ang) * 0.35)
					* CFrame.Angles(0, ang, math.rad(14))
				blade.Parent = tuft
			end
			visual = tuft
		end
	end

	-- Applique l'échelle initiale et le pivot UNE seule fois avant capture des BaseParts (0 ScaleTo en RenderStepped)
	if visual:IsA("BasePart") then
		visual.Size = visual.Size * weedScale
		visual.CFrame = startPivot
	elseif visual:IsA("Model") then
		pcall(function()
			visual:ScaleTo(math.max(0.2, weedScale))
		end)
		visual:PivotTo(startPivot)
	end

	local capturedParts: { WeedClonePartEntry } = {}
	local function capturePart(part: BasePart)
		local rel = startPivot:ToObjectSpace(part.CFrame)
		local sm = part:FindFirstChildOfClass("SpecialMesh")
		local fileMesh = if sm and sm.MeshType == Enum.MeshType.FileMesh then sm else nil
		table.insert(capturedParts, {
			part = part,
			baseSize = part.Size,
			baseRelPos = rel.Position,
			baseRelRot = rel.Rotation,
			fileMesh = fileMesh,
			baseMeshScale = if fileMesh then fileMesh.Scale else nil,
		})
	end

	if visual:IsA("BasePart") then
		capturePart(visual)
	end
	visitChildrenIterative(visual, function(desc: Instance): boolean?
		if desc:IsA("BasePart") then
			capturePart(desc)
		end
		return true
	end)

	return visual, capturedParts
end

-- Effet arrachage d'herbe qui crie (compatible Hold & ClickDetector) : masque l'instance serveur + clone client en vrille
local function playWeedScreamFX(worldPos: Vector3, data: { [string]: any })
	local profile = getJuiceProfile()
	local rarity = tostring(data.rarity or "Commun")
	local col = if typeof(data.color) == "Color3"
		then data.color :: Color3
		elseif rarity == "Brainrot" then Color3.fromRGB(255, 110, 240)
		elseif rarity == "Epique" then Color3.fromRGB(255, 215, 65)
		elseif rarity == "Rare" then Color3.fromRGB(185, 85, 255)
		else Color3.fromRGB(125, 245, 95)
	local comboMult = tonumber(data.comboMultiplier) or 1.0
	local isCombo = comboMult > 1.0

	-- 1) Masque immédiatement l'herbe serveur côté client (évite tout chevauchement visuel)
	local serverWeed = findNearestServerWeed(worldPos)
	local resolvedWeedId = tostring(data.weedId or "")
	local weedScale = 1.0
	if serverWeed then
		if resolvedWeedId == "" then
			resolvedWeedId = tostring(serverWeed:GetAttribute("WeedId") or serverWeed.Name or "")
		end
		weedScale = tonumber(serverWeed:GetAttribute("WeedScale")) or 1.0
		if activeWeedHold and activeWeedHold.target == serverWeed then
			activeWeedHold.hiddenByPull = true
			stopActiveWeedHold(false)
		end
		if reactiveWeedEntries[serverWeed] then
			reactiveWeedEntries[serverWeed] = nil
		end
		hideServerWeedLocally(serverWeed)
	end

	-- Cri dédié des 10 herbes évoluées lors de l'arrachage (dédupliqué avec "W")
	local WEED_PULL_SFX: { [string]: string } = {
		Paniquille = "Weed_PaniquilleScream",
		PitiePousse = "Weed_PitiePousseScream",
		RonflHerbe = "Weed_RonflHerbeScream",
		RougiPousse = "Weed_RougiPousseScream",
		RigolHerbe = "Weed_RigolHerbeScream",
		RonceRage = "Weed_RonceRageScream",
		CramponPousse = "Weed_CramponPousseScream",
		ChocRacine = "Weed_ChocRacineScream",
		DivaFleur = "Weed_DivaFleurScream",
		TruffeRoi = "Weed_TruffeRoiScream",
	}
	local weedScreamKey = WEED_PULL_SFX[resolvedWeedId]
	if weedScreamKey and data._audioPlayed ~= true then
		local nowClock = os.clock()
		if (nowClock - lastWeedScreamAudioClock) >= 0.18 then
			lastWeedScreamAudioClock = nowClock
			if AudioConfig.GetSound(weedScreamKey) then
				AudioManager.Play3D(weedScreamKey, worldPos)
			else
				AudioManager.PlayWeedScream(resolvedWeedId, rarity, worldPos)
			end
		end
	end

	local WEED_PULL_TINTS: { [string]: Color3 } = {
		PitiePousse = Color3.fromRGB(105, 195, 255), -- larmes bleues
		RonflHerbe = Color3.fromRGB(255, 206, 82), -- or compost
		RougiPousse = Color3.fromRGB(255, 126, 182), -- pétales roses
		RigolHerbe = Color3.fromRGB(255, 224, 66), -- étoiles jaunes
		RonceRage = Color3.fromRGB(180, 85, 255), -- étincelles violettes
		CramponPousse = Color3.fromRGB(255, 160, 68), -- crack/pop orange-terre
		ChocRacine = Color3.fromRGB(102, 232, 255), -- zaps électriques cyan
		DivaFleur = Color3.fromRGB(255, 216, 79), -- éclat or diva
		TruffeRoi = Color3.fromRGB(255, 225, 74), -- éclat royal doré
	}
	local popTint = WEED_PULL_TINTS[resolvedWeedId] or col
	local weedFlipbook = if resolvedWeedId == "RonceRage"
		then "CartoonImpact"
		elseif resolvedWeedId == "ChocRacine" then "IceShatter"
		else "SparkleBubble"

	-- 2) Anneau terre + anneau de rareté + éclats terre/feuilles cartoon
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.65), worldPos.Z)
	local groundRingEnd = if resolvedWeedId == "CramponPousse" or resolvedWeedId == "TruffeRoi" then 4.0 else 3.0
	spawnShockRingMesh(groundPos, Color3.fromRGB(130, 92, 54), 0.55, groundRingEnd, 0.30)
	spawnSimpleBurstRing(worldPos + Vector3.new(0, 0.5, 0), popTint, 0.6, if isCombo then 4.6 else 3.2, 0.36)
	if
		isCombo
		or resolvedWeedId == "CramponPousse"
		or resolvedWeedId == "DivaFleur"
		or resolvedWeedId == "TruffeRoi"
	then
		spawnImpactBurstMesh(worldPos + Vector3.new(0, 1.0, 0), popTint, 0.38, scaleSize(1.35), 0.24)
	end
	if resolvedWeedId == "ChocRacine" and currentContext.SpawnFloatingBillboard then
		currentContext.SpawnFloatingBillboard(worldPos + Vector3.new(0, 2.6, 0), "🧬", popTint, 20, 1.6, 0.8, false)
	end

	local _, att = createVFXAnchor("VFXWeedPull", worldPos + Vector3.new(0, 0.85, 0), 0.48)
	local dirtBurst = Instance.new("ParticleEmitter")
	dirtBurst.Name = "WeedDirtBurst"
	dirtBurst.Color = ColorSequence.new(Color3.fromRGB(145, 102, 58), popTint)
	dirtBurst.Size = NumberSequence.new(scaleSize(0.46), 0.06)
	dirtBurst.Transparency = NumberSequence.new(0.08, 1)
	dirtBurst.Lifetime = NumberRange.new(0.20, 0.36)
	dirtBurst.Speed = NumberRange.new(4.5, 9.5)
	dirtBurst.EmissionDirection = Enum.NormalId.Top
	dirtBurst.SpreadAngle = Vector2.new(85, 85)
	dirtBurst.Acceleration = Vector3.new(0, -18, 0)
	dirtBurst.LightEmission = 0.25
	dirtBurst.Enabled = false
	applyFlipbookIfAvailable(dirtBurst, "CartoonImpact")
	dirtBurst.Parent = att
	dirtBurst:Emit(math.min(7, scaleCount(if profile.mode == "A" then 3 else 7)))

	local weedPop = Instance.new("ParticleEmitter")
	weedPop.Name = "WeedSparkles"
	weedPop.Color = ColorSequence.new(Color3.new(1, 1, 1), popTint)
	weedPop.Size = NumberSequence.new(scaleSize(if isCombo then 0.50 else 0.38), 0.06)
	weedPop.Transparency = NumberSequence.new(0.05, 1)
	weedPop.Lifetime = NumberRange.new(0.24, 0.40)
	weedPop.Speed = NumberRange.new(4, if isCombo then 10 else 7)
	weedPop.EmissionDirection = Enum.NormalId.Top
	weedPop.SpreadAngle = Vector2.new(95, 95)
	weedPop.LightEmission = 0.85
	weedPop.Enabled = false
	applyFlipbookIfAvailable(weedPop, weedFlipbook)
	weedPop.Parent = att
	local isCappedWeed = (WEED_PULL_SFX[resolvedWeedId] ~= nil)
	local popCount = if isCappedWeed
		then math.min(7, scaleCount(if isCombo then 7 else 5))
		else scaleCount(if isCombo then 10 else 6)
	weedPop:Emit(popCount)

	-- 3) Clone visuel client qui part en vrille squash-stretch vers le ciel (0.38 s) puis éclate en SparkleBubble
	local spinMult = tonumber(profile.weedEjectSpinIntensity) or 0
	if spinMult <= 0.01 or not moduleTrove then
		return
	end

	local startPivot = CFrame.new(worldPos)
	local visualClone, cloneParts = createClientWeedVisualClone(resolvedWeedId, col, weedScale, startPivot)
	visualClone.Parent = ensureVFXRoot()

	local flightDur = 0.38
	Debris:AddItem(visualClone, flightDur + 0.08)
	local ownerTrove = moduleTrove
	local ejectTrove = ownerTrove:Extend()
	ejectTrove:Add(visualClone)

	local function cleanupEject()
		if moduleTrove == ownerTrove and ownerTrove then
			ownerTrove:Pop(ejectTrove)
		end
		ejectTrove:Destroy()
	end

	local elapsed = 0
	table.insert(activeRenderJobs, {
		step = function(dt: number): boolean
			if not visualClone.Parent or moduleTrove ~= ownerTrove then
				cleanupEject()
				return false
			end
			elapsed += dt
			local u = math.clamp(elapsed / flightDur, 0, 1)
			local riseY = (u * (6.2 + 2.2 * spinMult)) + math.sin(u * math.pi) * 1.4
			local spinAngle = u * (13.0 * spinMult)
			local stretch = if u < 0.25
				then 1 + 0.32 * math.sin((u / 0.25) * math.pi)
				elseif u > 0.72 then math.max(0.12, 1 - ((u - 0.72) / 0.28) * 0.88)
				else 1.0
			local cf = startPivot
				* CFrame.new(0, riseY, 0)
				* CFrame.Angles(u * 2.2 * spinMult, spinAngle, math.sin(u * 9) * 0.35)

			-- Mise à jour directe des BaseParts pré-capturées (0 Model:ScaleTo() en RenderStepped)
			for _, pEntry in ipairs(cloneParts) do
				local part = pEntry.part
				if part.Parent then
					part.Size = pEntry.baseSize * stretch
					part.CFrame = cf * CFrame.new(pEntry.baseRelPos * stretch) * pEntry.baseRelRot
					if pEntry.fileMesh and pEntry.baseMeshScale then
						pEntry.fileMesh.Scale = pEntry.baseMeshScale * stretch
					end
				end
			end

			if u >= 1 then
				local popPos = cf.Position
				if tryAcquireBudget(false) then
					spawnCoreFlash(popPos, col, scaleSize(0.45), scaleSize(1.55), 0.16)
					local _, popAtt = createVFXAnchor("VFXWeedAirPop", popPos, 0.36)
					local airBurst = Instance.new("ParticleEmitter")
					airBurst.Name = "WeedAirPopSparkles"
					airBurst.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
					airBurst.Size = NumberSequence.new(scaleSize(0.46), 0.04)
					airBurst.Transparency = NumberSequence.new(0.04, 1)
					airBurst.Lifetime = NumberRange.new(0.18, 0.32)
					airBurst.Speed = NumberRange.new(4, 10)
					airBurst.SpreadAngle = Vector2.new(180, 180)
					airBurst.Drag = 4
					airBurst.LightEmission = 0.88
					airBurst.Enabled = false
					applyFlipbookIfAvailable(airBurst, "SparkleBubble")
					airBurst.Parent = popAtt
					airBurst:Emit(scaleCount(7))
				end
				cleanupEject()
				return false
			end
			return true
		end,
		onCleanup = cleanupEject,
	})
end

-- API Publique : délégation centralisée des effets 3D issus du canal `VisualFX`
function VFXManager.PlayWorldEvent(fxType: string, data: { [string]: any })
	local posVal = data.position or data.pos or data.worldPosition
	local worldPos: Vector3? = if typeof(posVal) == "Vector3"
		then posVal :: Vector3
		elseif typeof(posVal) == "CFrame" then (posVal :: CFrame).Position
		elseif fxType == "LabFusion" then resolveLabFusionPosition()
		else nil

	if not worldPos then
		return
	end
	if not isWithinDistance(worldPos) then
		return
	end

	local isPriority = (fxType == "BossShockwave" or fxType == "LabFusion" or fxType == "GoldenHarvest")
	if not tryAcquireBudget(isPriority) then
		return
	end

	if fxType == "BurstRing" then
		local col = if typeof(data.color) == "Color3" then data.color :: Color3 else Color3.fromRGB(255, 215, 65)
		local startSize = tonumber(data.startSize) or 0.8
		local endSize = tonumber(data.endSize) or 4.0
		local duration = tonumber(data.duration) or 0.35
		spawnSimpleBurstRing(worldPos, col, startSize, endSize, duration)
	elseif fxType == "HitSpark" then
		local col = if typeof(data.color) == "Color3" then data.color :: Color3 else nil
		VFXManager.PlayImpact(
			worldPos,
			if type(data.element) == "string" then data.element else nil,
			if type(data.species) == "string" then data.species else nil,
			col,
			"H"
		)
	elseif fxType == "LabFusion" then
		playLabFusionFX(worldPos, data)
	elseif fxType == "CashPop" then
		spawnCoreFlash(worldPos + Vector3.new(0, 1.0, 0), Color3.fromRGB(255, 224, 54), 0.4, 1.5, 0.20)
		local _, att = createVFXAnchor("VFXCashPop", worldPos + Vector3.new(0, 1.1, 0), 0.36)
		local pop = Instance.new("ParticleEmitter")
		pop.Name = "CashPopSparkles"
		pop.Color = ColorSequence.new(Color3.fromRGB(255, 245, 175), Color3.fromRGB(255, 224, 54))
		pop.Size = NumberSequence.new(0.36, 0.06)
		pop.Transparency = NumberSequence.new(0.05, 1)
		pop.Lifetime = NumberRange.new(0.20, 0.32)
		pop.Speed = NumberRange.new(2.5, 5.0)
		pop.SpreadAngle = Vector2.new(90, 90)
		pop.LightEmission = 0.85
		pop.Enabled = false
		applyFlipbookIfAvailable(pop, "SparkleBubble")
		pop.Parent = att
		pop:Emit(scaleCount(4))
	elseif fxType == "PlantPlaced" then
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 0.35, 0), Color3.fromRGB(115, 245, 95), 0.8, 3.6, 0.35)
		local _, att = createVFXAnchor("VFXPlantPlaced", worldPos + Vector3.new(0, 0.8, 0), 0.38)
		local leafPop = Instance.new("ParticleEmitter")
		leafPop.Name = "PlantPlacedPop"
		leafPop.Color = ColorSequence.new(Color3.fromRGB(205, 255, 185), Color3.fromRGB(115, 245, 95))
		leafPop.Size = NumberSequence.new(0.35, 0.06)
		leafPop.Transparency = NumberSequence.new(0.05, 1)
		leafPop.Lifetime = NumberRange.new(0.20, 0.34)
		leafPop.Speed = NumberRange.new(3.0, 6.0)
		leafPop.SpreadAngle = Vector2.new(85, 85)
		leafPop.EmissionDirection = Enum.NormalId.Top
		leafPop.LightEmission = 0.7
		leafPop.Enabled = false
		applyFlipbookIfAvailable(leafPop, "SparkleBubble")
		leafPop.Parent = att
		leafPop:Emit(scaleCount(5))
	elseif fxType == "PlantGrown" then
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 0.9, 0), Color3.fromRGB(255, 215, 65), 0.7, 3.6, 0.42)
	elseif fxType == "PlantWatered" then
		-- Gouttelettes d'eau fraîches (#5FD7FF + blanc), sans sphères bleues
		spawnShockRingMesh(
			Vector3.new(worldPos.X, math.max(1.12, worldPos.Y + 0.12), worldPos.Z),
			Color3.fromRGB(95, 215, 255),
			0.8,
			4.2,
			0.38
		)
		local _, att = createVFXAnchor("VFXWatered", worldPos + Vector3.new(0, 2.2, 0), 0.50)
		local drops = Instance.new("ParticleEmitter")
		drops.Name = "WaterSplash"
		drops.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(95, 215, 255))
		drops.Size = NumberSequence.new(0.32, 0.08)
		drops.Transparency = NumberSequence.new(0.08, 1)
		drops.Lifetime = NumberRange.new(0.28, 0.44)
		drops.Speed = NumberRange.new(3.5, 6.5)
		drops.SpreadAngle = Vector2.new(65, 65)
		drops.Acceleration = Vector3.new(0, -16, 0)
		drops.LightEmission = 0.75
		drops.Enabled = false
		applyFlipbookIfAvailable(drops, "AcidSplash")
		drops.Parent = att
		drops:Emit(scaleCount(10))
	elseif fxType == "PlantFertilized" or fxType == "GoldenHarvest" then
		local isGold = (fxType == "GoldenHarvest")
		local endSz = if isGold then 5.8 else 4.6
		local goldCol = Color3.fromRGB(255, 224, 54)
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 0.8, 0), goldCol, 0.9, endSz, 0.45)
		if isGold then
			spawnImpactBurstMesh(worldPos + Vector3.new(0, 1.4, 0), goldCol, 0.45, 1.65, 0.28)
		end
		local _, att = createVFXAnchor(
			if isGold then "VFXGoldenHarvest" else "VFXFertilized",
			worldPos + Vector3.new(0, 1.5, 0),
			0.55
		)
		local stars = Instance.new("ParticleEmitter")
		stars.Name = "GoldenSparkles"
		stars.Color = ColorSequence.new(Color3.fromRGB(255, 248, 180), goldCol)
		stars.Size = NumberSequence.new(if isGold then 0.54 else 0.40, 0.06)
		stars.Transparency = NumberSequence.new(0.04, 1)
		stars.Lifetime = NumberRange.new(0.30, 0.50)
		stars.Speed = NumberRange.new(4, if isGold then 10 else 7)
		stars.SpreadAngle = Vector2.new(120, 120)
		stars.EmissionDirection = Enum.NormalId.Top
		stars.LightEmission = 0.85
		stars.Enabled = false
		applyFlipbookIfAvailable(stars, "SparkleBubble")
		stars.Parent = att
		stars:Emit(scaleCount(if isGold then 12 else 7))
	elseif fxType == "PlantUpgraded" then
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 1.0, 0), Color3.fromRGB(185, 85, 255), 1.0, 5.2, 0.45)
		local _, att = createVFXAnchor("VFXPlantUpgraded", worldPos + Vector3.new(0, 1.5, 0), 0.50)
		local upg = Instance.new("ParticleEmitter")
		upg.Name = "UpgradeSparkles"
		upg.Color = ColorSequence.new(Color3.fromRGB(255, 224, 54), Color3.fromRGB(185, 85, 255))
		upg.Size = NumberSequence.new(0.45, 0.08)
		upg.Transparency = NumberSequence.new(0.05, 1)
		upg.Lifetime = NumberRange.new(0.28, 0.46)
		upg.Speed = NumberRange.new(4, 8)
		upg.EmissionDirection = Enum.NormalId.Top
		upg.SpreadAngle = Vector2.new(55, 55)
		upg.LightEmission = 0.85
		upg.Enabled = false
		applyFlipbookIfAvailable(upg, "SparkleBubble")
		upg.Parent = att
		upg:Emit(scaleCount(8))
	elseif fxType == "ZombieSummon" then
		playZombieSummonFX(worldPos)
	elseif fxType == "WeedScream" then
		playWeedScreamFX(worldPos, data)
	elseif fxType == "PlantAbility" then
		playPlantAbilityVFX(
			worldPos,
			tostring(data.species or data.sp or ""),
			tostring(data.ability or data.ab or ""),
			tonumber(data.tx),
			tonumber(data.ty),
			tonumber(data.tz)
		)
	elseif fxType == "ParcelUnlocked" then
		local cyan = Color3.fromRGB(75, 195, 255)
		local gold = Color3.fromRGB(255, 224, 54)
		spawnSimpleBurstRing(worldPos, cyan, 1.2, 7.2, 0.52)
		spawnShockRingMesh(Vector3.new(worldPos.X, math.max(1.14, worldPos.Y + 0.14), worldPos.Z), gold, 0.9, 5.4, 0.42)
		local _, att = createVFXAnchor("VFXParcelUnlocked", worldPos + Vector3.new(0, 1.5, 0), 0.55)
		local burst = Instance.new("ParticleEmitter")
		burst.Name = "ParcelCelebrate"
		burst.Color = ColorSequence.new(gold, cyan)
		burst.Size = NumberSequence.new(0.55, 0.08)
		burst.Transparency = NumberSequence.new(0.05, 1)
		burst.Lifetime = NumberRange.new(0.32, 0.52)
		burst.Speed = NumberRange.new(5, 11)
		burst.EmissionDirection = Enum.NormalId.Top
		burst.SpreadAngle = Vector2.new(120, 120)
		burst.LightEmission = 0.85
		burst.Enabled = false
		applyFlipbookIfAvailable(burst, "SparkleBubble")
		burst.Parent = att
		burst:Emit(scaleCount(10))
	elseif fxType == "ShieldBlock" then
		playShieldBlockOrShatter(worldPos, data.broken == true)
	elseif fxType == "ZombieGlitch" then
		if typeof(data.fromPosition) == "Vector3" and isWithinDistance(data.fromPosition :: Vector3) then
			playGlitchBurstAt(data.fromPosition :: Vector3)
		end
		playGlitchBurstAt(worldPos)
	elseif fxType == "BossShockwave" then
		local explicitBoss = if typeof(data.bossPosition) == "Vector3"
			then data.bossPosition :: Vector3
			elseif typeof(data.fromPosition) == "Vector3" then data.fromPosition :: Vector3
			else nil
		local explicitPlant = if typeof(data.targetPosition) == "Vector3"
			then data.targetPosition :: Vector3
			elseif typeof(data.plantPosition) == "Vector3" then data.plantPosition :: Vector3
			else nil
		local bossPos = explicitBoss or worldPos
		local targetPos = explicitPlant or (if explicitBoss then worldPos else nil)
		local stunDur = tonumber(data.duration) or 2.0
		playBossShockwaveAndStun(bossPos, targetPos, stunDur)
	elseif fxType == "LootCapsule" or fxType == "BossChestReady" then
		local col = if typeof(data.color) == "Color3" then data.color :: Color3 else Color3.fromRGB(255, 215, 65)
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 1.0, 0), col, 0.9, 6.2, 0.52)
		spawnImpactBurstMesh(worldPos + Vector3.new(0, 1.4, 0), col, 0.45, 1.8, 0.30)

		if fxType == "LootCapsule" and moduleTrove then
			-- Faisceau vertical lumineux (~2.5 s) + étincelles SparkleBubble (zéro Highlight)
			local beamLifetime = 2.5
			local beamAnchor, attBottom =
				createVFXAnchor("VFXLootCapsuleBeam", worldPos + Vector3.new(0, 0.25, 0), beamLifetime + 0.15)
			local attTop = Instance.new("Attachment")
			attTop.Name = "VFXBeamTop"
			attTop.Position = Vector3.new(0, 26, 0)
			attTop.Parent = beamAnchor

			local beam = Instance.new("Beam")
			beam.Name = "LootCapsuleBeam"
			beam.Attachment0 = attBottom
			beam.Attachment1 = attTop
			beam.FaceCamera = true
			beam.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
			beam.Width0 = 2.3
			beam.Width1 = 0.85
			beam.LightEmission = 0.9
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.65, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			})
			local beamTex = VFXAssets.Trails.EnergyRibbon
			if type(beamTex) ~= "string" or beamTex == "" then
				beamTex = VFXAssets.Trails.AcidDrip
			end
			if type(beamTex) == "string" and beamTex ~= "" then
				beam.Texture = beamTex
				beam.TextureSpeed = 1.8
				beam.TextureLength = 8
			end
			beam.Parent = beamAnchor

			local capSparkles = Instance.new("ParticleEmitter")
			capSparkles.Name = "LootCapsuleSparkles"
			capSparkles.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
			capSparkles.Size = NumberSequence.new(0.52, 0.06)
			capSparkles.Transparency = NumberSequence.new(0.06, 1)
			capSparkles.Lifetime = NumberRange.new(0.45, 0.85)
			capSparkles.Rate = if currentQuality == "Leger" then 6 else 12
			capSparkles.Speed = NumberRange.new(3.5, 7.5)
			capSparkles.EmissionDirection = Enum.NormalId.Top
			capSparkles.SpreadAngle = Vector2.new(38, 38)
			capSparkles.LightEmission = 0.9
			applyFlipbookIfAvailable(capSparkles, "SparkleBubble")
			capSparkles.Parent = attBottom

			local ownerModuleTrove = moduleTrove
			local capTrove = ownerModuleTrove:Extend()
			capTrove:Add(beamAnchor)
			task.delay(beamLifetime - 0.35, function()
				if capSparkles.Parent then
					capSparkles.Enabled = false
				end
				if beam.Parent then
					beam.Transparency = NumberSequence.new(0.75, 1)
				end
			end)
			task.delay(beamLifetime, function()
				if moduleTrove == ownerModuleTrove and moduleTrove ~= nil then
					moduleTrove:Pop(capTrove)
				end
				capTrove:Destroy()
			end)
		end
	elseif
		fxType == "StealSpawned"
		or fxType == "StealPickedUp"
		or fxType == "StealIntercept"
		or fxType == "StealBlocked"
		or fxType == "StealShield"
		or fxType == "StealDelivered"
		or fxType == "StealDropped"
	then
		local col = if typeof(data.color) == "Color3"
			then data.color :: Color3
			elseif fxType == "StealBlocked" or fxType == "StealShield" then Color3.fromRGB(80, 225, 255)
			elseif fxType == "StealIntercept" then Color3.fromRGB(255, 95, 180)
			elseif fxType == "StealDropped" then Color3.fromRGB(255, 145, 55)
			else Color3.fromRGB(255, 215, 65)
		spawnSimpleBurstRing(worldPos + Vector3.new(0, 1.1, 0), col, 0.9, 6.6, 0.45)
		if fxType == "StealSpawned" or fxType == "StealIntercept" or fxType == "StealDelivered" then
			spawnImpactBurstMesh(worldPos + Vector3.new(0, 1.5, 0), col, 0.45, 1.9, 0.30)
		end
		local _, att = createVFXAnchor("VFX" .. fxType, worldPos + Vector3.new(0, 1.4, 0), 0.48)
		local arenaFX = Instance.new("ParticleEmitter")
		arenaFX.Name = "ArenaSparkles"
		arenaFX.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
		arenaFX.Size = NumberSequence.new(0.48, 0.08)
		arenaFX.Transparency = NumberSequence.new(0.05, 1)
		arenaFX.Lifetime = NumberRange.new(0.24, 0.42)
		arenaFX.Speed = NumberRange.new(4, 10)
		arenaFX.SpreadAngle = Vector2.new(125, 125)
		arenaFX.LightEmission = 0.85
		arenaFX.Enabled = false
		local fbKey = if fxType == "StealBlocked" or fxType == "StealShield" then "IceShatter" else "SparkleBubble"
		applyFlipbookIfAvailable(arenaFX, fbKey)
		arenaFX.Parent = att
		arenaFX:Emit(scaleCount(8))
	end
end

-- API Publique : génère des orbes cyan ⚙️ (max 3) volant en courbe 60 FPS vers le joueur (arrachage d'herbe)
function VFXManager.SpawnOrganOrbFlight(originPos: Vector3, organParts: number)
	if not moduleTrove or typeof(originPos) ~= "Vector3" then
		return
	end
	if not isWithinDistance(originPos, VFXConfig.CULL_DISTANCE_STUDS) then
		return
	end
	local count = math.min(3, math.max(0, math.floor(tonumber(organParts) or 0)))
	if count <= 0 then
		return
	end

	AudioManager.Play3D("Organ_Collect", originPos)
	local cyanPrimary = Color3.fromRGB(70, 228, 255)
	local cyanCore = Color3.fromRGB(220, 252, 255)
	local targetPlayer = currentContext.LocalPlayer or Players.LocalPlayer

	for i = 1, count do
		if not tryAcquireBudget(false) then
			break
		end
		local offset = Vector3.new((i - (count + 1) * 0.5) * 0.95, 1.3 + (i * 0.18), (i % 2 - 0.5) * 0.55)
		local startPos = originPos + offset
		task.delay((i - 1) * 0.06, function()
			if not moduleTrove then
				return
			end
			local orb = Instance.new("Part")
			orb.Name = "ClientOrganOrbVisual"
			orb.Shape = Enum.PartType.Ball
			orb.Material = Enum.Material.Neon
			orb.Color = cyanPrimary
			orb.Size = Vector3.new(0.85, 0.85, 0.85)
			local amountOnArrive = if i == 1 then math.max(1, math.floor(tonumber(organParts) or 1)) else 0
			launchOrbFlightToPlayer(orb, startPos, targetPlayer, cyanPrimary, cyanCore, true, "Organ", amountOnArrive)
		end)
	end
end

-- API Publique : poussière de sprint zombie ("Eleve" uniquement, rate-limitée)
function VFXManager.PlaySprintDust(worldPos: Vector3)
	if getPreset().allowSprintJumpDust ~= true then
		return
	end
	local now = os.clock()
	if (now - lastDustClock) < 0.08 then
		return
	end
	lastDustClock = now
	if not isWithinDistance(worldPos) or not tryAcquireBudget(false) then
		return
	end
	local _, att = createVFXAnchor("VFXSprintDust", worldPos, 0.35)
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "SprintDust"
	dust.Color = ColorSequence.new(Color3.fromRGB(190, 210, 175))
	dust.Size = NumberSequence.new(0.28, 0.05)
	dust.Transparency = NumberSequence.new(0.35, 1)
	dust.Lifetime = NumberRange.new(0.18, 0.30)
	dust.Speed = NumberRange.new(1.2, 2.6)
	dust.SpreadAngle = Vector2.new(45, 45)
	dust.Enabled = false
	dust.Parent = att
	dust:Emit(2)
end

-- API Publique : poussière de saut zombie ("Eleve" uniquement)
function VFXManager.PlayJumpDust(worldPos: Vector3)
	if getPreset().allowSprintJumpDust ~= true then
		return
	end
	if not isWithinDistance(worldPos) or not tryAcquireBudget(false) then
		return
	end
	spawnShockRingMesh(
		Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z),
		Color3.fromRGB(165, 235, 255),
		0.6,
		2.6,
		0.25
	)
	local _, att = createVFXAnchor("VFXJumpDust", worldPos, 0.34)
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "JumpDust"
	dust.Color = ColorSequence.new(Color3.fromRGB(215, 240, 255), Color3.fromRGB(165, 235, 255))
	dust.Size = NumberSequence.new(0.32, 0.05)
	dust.Transparency = NumberSequence.new(0.28, 1)
	dust.Lifetime = NumberRange.new(0.18, 0.28)
	dust.Speed = NumberRange.new(2.0, 4.2)
	dust.SpreadAngle = Vector2.new(75, 75)
	dust.Enabled = false
	dust.Parent = att
	dust:Emit(4)
end

-- Pas de animations RenderStepped des herbes réactives (<= 14 st, <= 90 st, coupé en Léger)
local function stepReactiveWeeds(nowClock: number)
	local disableReaction = (currentQuality == "Leger") or (getJuiceProfile().weedHoldAnticipation == false)
	local refPos = getReferencePosition()
	if not refPos then
		return
	end
	for inst, entry in pairs(reactiveWeedEntries) do
		if not inst.Parent then
			reactiveWeedEntries[inst] = nil
			continue
		end
		if inst:GetAttribute("_HiddenLocally") == true then
			continue
		end
		if activeWeedHold and activeWeedHold.target == inst then
			continue
		end
		local dist = (entry.basePivot.Position - refPos).Magnitude
		if disableReaction or dist > VFXConfig.CULL_DISTANCE_STUDS then
			if entry.isReacting then
				restoreReactiveWeedPose(entry)
			end
			continue
		end
		if dist > 14 then
			-- État Idle (<= 90 st, coupé en mode Léger) : respiration et léger balancement
			entry.isReacting = true
			local idleSway = math.sin(nowClock * 1.9 + entry.seed) * 0.045
			local idleBob = (0.5 + 0.5 * math.sin(nowClock * 1.9 + entry.seed)) * 0.025
			local idleCF = entry.basePivot * CFrame.new(0, idleBob, 0) * CFrame.Angles(0, idleSway * 0.5, idleSway)
			setWeedWorldPivot(inst, idleCF)
			if entry.partA and entry.partA.Parent and entry.partARel then
				entry.partA.CFrame = idleCF * entry.partARel
			end
			if entry.partB and entry.partB.Parent and entry.partBRel then
				entry.partB.CFrame = idleCF * entry.partBRel
			end
			continue
		end
		entry.isReacting = true
		local intensity = math.clamp(1 - (dist / 14), 0.35, 1.0)
		local t = nowClock
		local nextPivot = entry.basePivot
		if entry.weedType == "Paniquille" then
			local trembleX = math.sin(t * 36 + entry.seed) * 0.06 * intensity
			local trembleZ = math.cos(t * 29 + entry.seed) * 0.06 * intensity
			local hopY = math.abs(math.sin(t * 14 + entry.seed)) * 0.14 * intensity
			local tiltZ = math.sin(t * 32 + entry.seed) * 0.11 * intensity
			local yawOsc = math.sin(t * 18 + entry.seed) * 0.16 * intensity
			nextPivot = entry.basePivot * CFrame.new(trembleX, hopY, trembleZ) * CFrame.Angles(0, yawOsc, tiltZ)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				local armWave = math.sin(t * 28 + entry.seed) * 0.25 * intensity
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, -0.65 * intensity + armWave)
			end
			if entry.partB and entry.partB.Parent and entry.partBRel then
				local armWave = math.sin(t * 28 + entry.seed) * 0.25 * intensity
				entry.partB.CFrame = nextPivot * entry.partBRel * CFrame.Angles(0, 0, 0.65 * intensity - armWave)
			end
		elseif entry.weedType == "PitiePousse" then
			-- Inclinaison suppliante douce + petit rebond timide <= 14 st
			local pleadBounce = math.abs(math.sin(t * 7.2 + entry.seed)) * 0.07 * intensity
			local headTiltX = math.sin(t * 3.6 + entry.seed) * 0.08 * intensity
			local pleadLeanZ = -0.10 * intensity + math.sin(t * 5.0 + entry.seed) * 0.06 * intensity
			nextPivot = entry.basePivot * CFrame.new(0, pleadBounce, 0) * CFrame.Angles(headTiltX, 0, pleadLeanZ)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				local droop = 0.22 * intensity + math.sin(t * 5.5 + entry.seed) * 0.08
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, droop)
			end
			if entry.partB and entry.partB.Parent and entry.partBRel then
				local droop = -0.22 * intensity - math.sin(t * 5.5 + entry.seed) * 0.08
				entry.partB.CFrame = nextPivot * entry.partBRel * CFrame.Angles(0, 0, droop)
			end
		elseif entry.weedType == "RonflHerbe" then
			-- RonflHerbe : respiration lente et profonde pendant son sommeil <= 14 st
			local breathe = math.sin(t * 2.2 + entry.seed)
			local breatheY = math.max(0, breathe) * 0.055 * intensity
			local snoreRoll = breathe * 0.045 * intensity
			nextPivot = entry.basePivot * CFrame.new(0, breatheY, 0) * CFrame.Angles(snoreRoll * 0.6, 0, snoreRoll)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, breathe * 0.10 * intensity)
			end
			if entry.partB and entry.partB.Parent and entry.partBRel then
				local bob = (0.5 + 0.5 * breathe) * 0.08 * intensity
				entry.partB.CFrame = nextPivot * entry.partBRel * CFrame.new(0, bob, 0)
			end
		elseif entry.weedType == "RougiPousse" then
			-- RougiPousse : s'enfonce timidement et rougit <= 14 st
			local sinkY = -0.08 * intensity
			local shySway = math.sin(t * 4.5 + entry.seed) * 0.07 * intensity
			nextPivot = entry.basePivot * CFrame.new(0, sinkY, 0) * CFrame.Angles(0.06 * intensity, shySway, 0)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, 0.25 * intensity)
			end
			if entry.partB and entry.partB.Parent and entry.partBRel then
				entry.partB.CFrame = nextPivot * entry.partBRel * CFrame.Angles(0, 0, -0.25 * intensity)
			end
		elseif entry.weedType == "RigolHerbe" then
			-- RigolHerbe : rebond ressort joyeux <= 14 st
			local springY = math.abs(math.sin(t * 11.0 + entry.seed)) * 0.14 * intensity
			local giggle = math.sin(t * 22.0 + entry.seed) * 0.10 * intensity
			nextPivot = entry.basePivot * CFrame.new(0, springY, 0) * CFrame.Angles(0, giggle, giggle * 0.6)
			setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "RonceRage" then
			-- RonceRage : tremblement furieux et poings serrés <= 14 st
			local shakeX = math.sin(t * 42.0 + entry.seed) * 0.07 * intensity
			local shakeZ = math.cos(t * 38.0 + entry.seed) * 0.07 * intensity
			local rageRoll = math.sin(t * 34.0 + entry.seed) * 0.12 * intensity
			nextPivot = entry.basePivot * CFrame.new(shakeX, 0.03 * intensity, shakeZ) * CFrame.Angles(0, 0, rageRoll)
			setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "CramponPousse" then
			-- CramponPousse : s'accroche obstinément au sol <= 14 st
			local brace = math.sin(t * 16.0 + entry.seed) * 0.06 * intensity
			nextPivot = entry.basePivot * CFrame.new(brace * 0.5, -0.04 * intensity, 0) * CFrame.Angles(0, brace, 0)
			setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "ChocRacine" then
			-- ChocRacine : mâchoire tombante + décharges rapides <= 14 st
			local zap = math.sin(t * 48.0 + entry.seed) * 0.05 * intensity
			local hop = math.abs(math.sin(t * 15.0 + entry.seed)) * 0.09 * intensity
			nextPivot = entry.basePivot * CFrame.new(zap, hop, -zap) * CFrame.Angles(zap * 1.4, 0, -zap * 1.2)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partB and entry.partB.Parent and entry.partBRel then
				entry.partB.CFrame = nextPivot * entry.partBRel * CFrame.new(0, -0.10 * intensity, 0)
			end
		elseif entry.weedType == "DivaFleur" then
			-- DivaFleur : pose théâtrale d'opéra <= 14 st
			local drama = math.sin(t * 3.8 + entry.seed) * 0.13 * intensity
			local lift = (0.5 + 0.5 * math.sin(t * 3.8 + entry.seed)) * 0.07 * intensity
			nextPivot = entry.basePivot
				* CFrame.new(0, lift, 0)
				* CFrame.Angles(0.08 * intensity, drama * 1.2, drama * 0.5)
			setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "TruffeRoi" then
			-- TruffeRoi : inclinaison royale lente <= 14 st
			local regalTilt = math.sin(t * 2.5 + entry.seed) * 0.08 * intensity
			nextPivot = entry.basePivot
				* CFrame.new(0, 0.03 * intensity, 0)
				* CFrame.Angles(0, regalTilt, regalTilt * 0.5)
			setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, regalTilt * 0.8)
			end
		end
	end
end

-- Boucle RenderStepped centrale unique (O(1) quand aucune tâche active)
local function stepAllRenderTasks(dt: number)
	local clampedDt = math.min(dt, 0.05)
	local nowClock = os.clock()

	-- 1) Micro-secousse caméra active (remet toujours CameraOffset à zéro en fin/annulation)
	if activeShakeState then
		local shake = activeShakeState
		if shake.token ~= activeShakeToken or not shake.hum.Parent then
			if shake.hum.Parent then
				shake.hum.CameraOffset = Vector3.zero
			end
			activeShakeState = nil
		else
			local elapsed = nowClock - shake.startClock
			if elapsed >= shake.durationSec then
				shake.hum.CameraOffset = Vector3.zero
				activeShakeState = nil
			else
				local decay = 1 - (elapsed / shake.durationSec)
				local amp = shake.intensity * decay
				shake.hum.CameraOffset =
					Vector3.new((math.random() * 2 - 1) * amp, (math.random() * 2 - 1) * amp * 0.75, 0)
			end
		end
	end

	-- 2) Vibration d'arrachage d'herbe en cours (hold)
	if activeWeedHold then
		local hold = activeWeedHold
		if not hold.prompt.Parent or not hold.target.Parent or hold.hiddenByPull then
			stopActiveWeedHold(not hold.hiddenByPull)
		else
			local elapsed = nowClock - hold.holdStart
			local ramp = math.clamp(elapsed / hold.holdDuration, 0.25, 1.0)
			local vib = math.sin(elapsed * 46) * 0.09 * ramp
			local lift = 0.14 * ramp
			local nextCF = hold.savedPivot
				* CFrame.new(vib * 0.6, lift, -vib * 0.4)
				* CFrame.Angles(vib, 0, -vib * 0.85)
			setWeedWorldPivot(hold.target, nextCF)
		end
	end

	-- 3) Tâches ponctuelles actives (orbes, mort zombie, étoiles boss, lob pizza, hélice ADN, éjection herbe)
	for idx = #activeRenderJobs, 1, -1 do
		local job = activeRenderJobs[idx]
		if not job.step(clampedDt, nowClock) then
			local lastIdx = #activeRenderJobs
			if idx ~= lastIdx then
				activeRenderJobs[idx] = activeRenderJobs[lastIdx]
			end
			activeRenderJobs[lastIdx] = nil
		end
	end

	-- 4) Herbes réactives (<= 14 st / idle <= 90 st)
	if next(reactiveWeedEntries) ~= nil then
		stepReactiveWeeds(nowClock)
	end
end

-- API Publique : nettoie intégralement les connexions Trove et les effets actifs
function VFXManager.Destroy()
	stopActiveWeedHold(true)
	for _, entry in pairs(table.clone(reactiveWeedEntries)) do
		restoreReactiveWeedPose(entry)
	end
	table.clear(reactiveWeedEntries)
	for inst, conn in pairs(reactiveWeedConns) do
		conn:Disconnect()
		reactiveWeedConns[inst] = nil
	end
	for zModel in pairs(table.clone(zombieFlashStates)) do
		restoreZombieFlashColors(zModel)
	end
	table.clear(zombieFlashStates)
	for _, job in ipairs(activeRenderJobs) do
		if job.onCleanup then
			job.onCleanup()
		end
	end
	table.clear(activeRenderJobs)
	activeShakeToken += 1
	if activeShakeState and activeShakeState.hum.Parent then
		activeShakeState.hum.CameraOffset = Vector3.zero
	end
	activeShakeState = nil
	local player = currentContext.LocalPlayer or Players.LocalPlayer
	local char = if player then player.Character else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if hum then
		hum.CameraOffset = Vector3.zero
	end
	for model in pairs(table.clone(socketCleanupConns)) do
		clearModelCaches(model)
	end
	table.clear(socketCache)
	table.clear(socketCleanupConns)
	table.clear(zombieFlashTargetsCache)
	table.clear(zombieVisiblePartsCache)
	for weedId, tpl in pairs(sanitizedWeedTemplates) do
		tpl:Destroy()
		sanitizedWeedTemplates[weedId] = nil
	end
	if moduleTrove then
		moduleTrove:Destroy()
		moduleTrove = nil
	end
	table.clear(rateWindowTimestamps)
	table.clear(graveyardEntries)
	table.clear(harvestGlowEntries)
	table.clear(hookedInstances)
	table.clear(watchedZombieModels)
	table.clear(announcedBossModels)
	table.clear(announcedBossArrivalVFX)
	graveyardRefreshAcc = 0
	local existing = Workspace:FindFirstChild(VFX_ROOT_NAME)
	if existing then
		existing:Destroy()
	end
	vfxRootFolder = nil
end

-- API Publique : initialise l'unique moteur 3D VFX client et l'écouteur `CombatVFXBatch`
function VFXManager.Init(ctx: VFXManagerContext): VFXManagerHandle
	VFXManager.Destroy()

	currentContext = ctx or {}
	moduleTrove = Trove.new()
	ensureVFXRoot()

	-- Unique connexion RenderStepped centrale pour toutes les animations/effets 60 FPS du module
	moduleTrove:Connect(RunService.RenderStepped, stepAllRenderTasks)

	-- Écouteur UNIQUE de `CombatVFXBatch` (UnreliableRemoteEvent <= 95 st, batch 0.06 s)
	local combatVFXRemote = if currentContext.Remotes then currentContext.Remotes.CombatVFXBatch else nil
	if combatVFXRemote and combatVFXRemote:IsA("BaseRemoteEvent") then
		moduleTrove:Connect(combatVFXRemote.OnClientEvent, function(batch: any)
			if type(batch) ~= "table" then
				return
			end
			for _, ev in ipairs(batch) do
				if type(ev) == "table" then
					VFXManager.PlayCombatEvent(ev :: CombatVFXEvent)
				end
			end
		end)
	end

	-- Surveillance des parcelles pour traînées de projectiles et pop d'orbes solaires
	local function attachPlotsFolder(plotsFolder: Instance)
		if not moduleTrove or not markHooked(plotsFolder) then
			return
		end
		for _, plotModel in ipairs(plotsFolder:GetChildren()) do
			bindPlotWatchers(plotModel)
		end
		moduleTrove:Connect(plotsFolder.ChildAdded, function(plotModel: Instance)
			bindPlotWatchers(plotModel)
		end)
	end

	local gameWorld = Workspace:FindFirstChild("GameWorld")
	if gameWorld then
		local plots = gameWorld:FindFirstChild("Plots")
		if plots then
			attachPlotsFolder(plots)
		else
			moduleTrove:Connect(gameWorld.ChildAdded, function(child: Instance)
				if child.Name == "Plots" then
					attachPlotsFolder(child)
				end
			end)
		end
	else
		moduleTrove:Connect(Workspace.ChildAdded, function(child: Instance)
			if child.Name == "GameWorld" then
				local plots = child:FindFirstChild("Plots")
				if plots then
					attachPlotsFolder(plots)
				else
					moduleTrove:Connect(child.ChildAdded, function(sub: Instance)
						if sub.Name == "Plots" then
							attachPlotsFolder(sub)
						end
					end)
				end
			end
		end)
	end

	-- Rafraîchissement périodique (~0.75 s) des étincelles de cimetière & lueurs HarvestReady selon la distance (<= 90 studs)
	graveyardRefreshAcc = 0
	moduleTrove:Connect(RunService.Heartbeat, function(dt: number)
		graveyardRefreshAcc += dt
		if graveyardRefreshAcc < 0.75 then
			return
		end
		graveyardRefreshAcc = 0
		if #graveyardEntries > 0 then
			local hasActiveWave = false
			for _, entry in ipairs(graveyardEntries) do
				if entry.plot.Parent and entry.plot:GetAttribute("WaveActive") == true then
					hasActiveWave = true
					break
				end
			end
			if hasActiveWave then
				refreshAllGraveyardSparks()
			end
		end
		if #harvestGlowEntries > 0 then
			refreshAllHarvestGlows()
		end
	end)

	-- Réactions client des 10 Herbes évoluées (<= 14 st, culling <= 90 st, coupé en Qualité Léger, 0.0000 st restore)
	local REACTIVE_WEED_TYPES: { [string]: boolean } = {
		Paniquille = true,
		PitiePousse = true,
		RonflHerbe = true,
		RougiPousse = true,
		RigolHerbe = true,
		RonceRage = true,
		CramponPousse = true,
		ChocRacine = true,
		DivaFleur = true,
		TruffeRoi = true,
	}

	local WEED_PART_NAMES: { [string]: { string } } = {
		Paniquille = { "Arms_Leaves_L", "Arms_Leaves_R" },
		PitiePousse = { "Ears_Leaves_L", "Ears_Leaves_R" },
		RonflHerbe = { "Nightcap_Leaf", "SleepBubble" },
		RougiPousse = { "Arms_Blush_L", "Arms_Blush_R" },
		RigolHerbe = { "Antenna_Leaves", "Arms_Belly" },
		RonceRage = { "Arms_Fist_L", "Arms_Fist_R" },
		CramponPousse = { "Arms_Grip_L", "Arms_Grip_R" },
		ChocRacine = { "Crown_Lightning", "Jaw_Drop" },
		DivaFleur = { "Arms_Diva_L", "Arms_Diva_R" },
		TruffeRoi = { "Crown_Royal", "Royal_Cape" },
	}

	local function registerReactiveWeed(inst: Instance)
		if reactiveWeedEntries[inst] or not inst.Parent then
			return
		end
		local wType = tostring(inst:GetAttribute("WeedType") or inst:GetAttribute("WeedId") or inst.Name or "")
		if not REACTIVE_WEED_TYPES[wType] then
			return
		end
		local basePivot = getWeedWorldPivot(inst)
		if not basePivot then
			return
		end
		local partNames = WEED_PART_NAMES[wType] or { "Arms_Leaves_L", "Arms_Leaves_R" }
		local nameA = partNames[1]
		local nameB = partNames[2]
		local rawA: BasePart? = nil
		local rawB: BasePart? = nil
		local weldedParts: { [BasePart]: boolean } = {}
		visitChildrenIterative(inst, function(desc: Instance): boolean?
			if desc:IsA("BasePart") then
				if not rawA and desc.Name == nameA then
					rawA = desc
				elseif not rawB and desc.Name == nameB then
					rawB = desc
				end
			elseif desc:IsA("WeldConstraint") or desc:IsA("Weld") or desc:IsA("Motor6D") then
				local p0 = (desc :: any).Part0
				local p1 = (desc :: any).Part1
				if p0 and p0:IsA("BasePart") then
					weldedParts[p0] = true
				end
				if p1 and p1:IsA("BasePart") then
					weldedParts[p1] = true
				end
			end
			return true
		end)
		local partA = if rawA and not weldedParts[rawA] then rawA else nil
		local partB = if rawB and not weldedParts[rawB] then rawB else nil
		local entry: ReactiveWeedEntry = {
			model = inst,
			weedType = wType,
			basePivot = basePivot,
			seed = math.abs(basePivot.Position.X * 0.71 + basePivot.Position.Z * 1.13) % 6.28,
			isReacting = false,
			partA = partA,
			partB = partB,
			partARel = if partA then basePivot:ToObjectSpace(partA.CFrame) else nil,
			partBRel = if partB then basePivot:ToObjectSpace(partB.CFrame) else nil,
		}
		reactiveWeedEntries[inst] = entry
		if reactiveWeedConns[inst] then
			reactiveWeedConns[inst]:Disconnect()
			reactiveWeedConns[inst] = nil
		end
		reactiveWeedConns[inst] = inst.Destroying:Connect(function()
			reactiveWeedEntries[inst] = nil
			local c = reactiveWeedConns[inst]
			reactiveWeedConns[inst] = nil
			if c then
				c:Disconnect()
			end
		end)
	end

	local function attachWeedsContainer(container: Instance)
		if not moduleTrove or not markHooked(container) then
			return
		end
		for _, child in ipairs(container:GetChildren()) do
			registerReactiveWeed(child)
		end
		moduleTrove:Connect(container.ChildAdded, function(child: Instance)
			task.defer(function()
				if moduleTrove and child.Parent then
					registerReactiveWeed(child)
				end
			end)
		end)
	end

	local function tryBindWeedZone(gw: Instance)
		local hub = gw:FindFirstChild("Hub")
		if hub then
			local wz = hub:FindFirstChild("WeedZone")
			if wz then
				local wc = wz:FindFirstChild("WeedsContainer")
				if wc then
					attachWeedsContainer(wc)
				elseif moduleTrove then
					moduleTrove:Connect(wz.ChildAdded, function(sub: Instance)
						if sub.Name == "WeedsContainer" then
							attachWeedsContainer(sub)
						end
					end)
				end
			elseif moduleTrove then
				moduleTrove:Connect(hub.ChildAdded, function(sub: Instance)
					if sub.Name == "WeedZone" then
						local wc = sub:FindFirstChild("WeedsContainer")
						if wc then
							attachWeedsContainer(wc)
						elseif moduleTrove then
							moduleTrove:Connect(sub.ChildAdded, function(wcSub: Instance)
								if wcSub.Name == "WeedsContainer" then
									attachWeedsContainer(wcSub)
								end
							end)
						end
					end
				end)
			end
		end
	end

	if gameWorld then
		tryBindWeedZone(gameWorld)
	else
		moduleTrove:Connect(Workspace.ChildAdded, function(child: Instance)
			if child.Name == "GameWorld" then
				tryBindWeedZone(child)
			end
		end)
	end

	-- Anticipation client pendant le hold d'une mauvaise herbe (HoldDuration dynamique + reset strict si annulé)
	moduleTrove:Connect(ProximityPromptService.PromptButtonHoldBegan, function(prompt: ProximityPrompt, player: Player)
		local localPlayer = currentContext.LocalPlayer or Players.LocalPlayer
		if player ~= nil and localPlayer ~= nil and player ~= localPlayer then
			return
		end
		if prompt.Name ~= "PullWeedPrompt" then
			return
		end
		if getJuiceProfile().weedHoldAnticipation ~= true then
			return
		end
		local target = resolveWeedInstanceFromPrompt(prompt)
		if not target or not target.Parent then
			return
		end
		stopActiveWeedHold(true)

		local rEntry = reactiveWeedEntries[target]
		if rEntry then
			restoreReactiveWeedPose(rEntry)
		end

		local savedPivot = if rEntry then rEntry.basePivot else getWeedWorldPivot(target)
		if not savedPivot then
			return
		end

		local holdDuration =
			math.max(0.08, tonumber(target:GetAttribute("HoldDuration")) or prompt.HoldDuration or 0.35)
		local holdState: ActiveWeedHoldState = {
			prompt = prompt,
			target = target,
			savedPivot = savedPivot,
			holdStart = os.clock(),
			holdDuration = holdDuration,
			promptAncestryConn = nil,
			targetAncestryConn = nil,
			hiddenByPull = false,
		}
		activeWeedHold = holdState
		-- Nettoyage immédiat si le prompt ou l'herbe perd son Parent avant PromptButtonHoldEnded
		holdState.promptAncestryConn = prompt.AncestryChanged:Connect(function()
			if activeWeedHold == holdState and not prompt.Parent then
				stopActiveWeedHold(true)
			end
		end)
		holdState.targetAncestryConn = target.AncestryChanged:Connect(function()
			if activeWeedHold == holdState and not target.Parent then
				stopActiveWeedHold(false)
			end
		end)
	end)

	moduleTrove:Connect(ProximityPromptService.PromptButtonHoldEnded, function(prompt: ProximityPrompt, player: Player)
		local localPlayer = currentContext.LocalPlayer or Players.LocalPlayer
		if player ~= nil and localPlayer ~= nil and player ~= localPlayer then
			return
		end
		if
			activeWeedHold
			and (
				activeWeedHold.prompt == prompt
				or not activeWeedHold.prompt.Parent
				or not activeWeedHold.target.Parent
			)
		then
			stopActiveWeedHold(true)
		end
	end)

	return {
		SetQuality = VFXManager.SetQuality,
		GetQuality = VFXManager.GetQuality,
		GetActiveVFXCount = VFXManager.GetActiveVFXCount,
		PlayImpact = VFXManager.PlayImpact,
		PlayMuzzleFlash = VFXManager.PlayMuzzleFlash,
		PlayCombatEvent = VFXManager.PlayCombatEvent,
		PlayWorldEvent = VFXManager.PlayWorldEvent,
		SpawnOrganOrbFlight = VFXManager.SpawnOrganOrbFlight,
		PlaySprintDust = VFXManager.PlaySprintDust,
		PlayJumpDust = VFXManager.PlayJumpDust,
		Destroy = VFXManager.Destroy,
	}
end

return VFXManager
