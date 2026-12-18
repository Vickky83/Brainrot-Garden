--!strict
--[[
	F06_10_WorldVFXProto.luau
	============================================================================
	PROTOTYPE AUTONOME ISOLÉ (NON COUPLÉ À src/) — Familles F06, F07 et F09
	Couvre :
	  • F06 : Herbe criarde arrachée (10 herbes synchronisées avec GameConfig &
	          AudioConfig, Hold 0.28–0.85 s, restauration stricte 0.0000 st si
	          annulation, LocalTransparencyModifier = 1, spin squash-stretch
	          0.38 s, IC_ScreamBurst, palier CramponPousse 50 %, flip couronne
	          TruffeRoi 360° à u = 0.45 du vol, 2 billboards fusionnés en AgentB)
	  • F07 : Récompenses & Orbes (BrainCash, GoldenHarvest, ⚙️ Organes cyan +
	          double anneau gyroscopique + TR_BeamTexture, arc 2.20 st réservé
	          isOwner == true, pulse HUD via UIScale + debounce 0.24 s <= 1.26x,
	          LootCapsule 2.5 s mince translucide 1.90->0.65, <= 5 Highlight)
	  • F09 : Coup de Jus / Survoltage 4.0 s (_v2 complet : double anneau
	          orbital VFXMesh_ShockRing ±18°, FB_JuiceOverdrive_4x4 Rate 6/3,
	          burst <= 6, TR_SonicRibbon projectiles, contraction 0.25 s +
	          micro-flash clôture 0.14 s, 0 Highlight strict, Plant_Fertilize)
	Comparatif intégré : CandidateMode = "AgentA" | "AgentB" (sans label RETENU).
	Qualité supportée  : QualityMode = "Eleve" | "Leger" pour cible mobile 800×360.
	============================================================================
]]

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

export type CandidateMode = "AgentA" | "AgentB"
export type QualityMode = "Eleve" | "Leger"

type CleanupItem = {
	kind: "Connection" | "Instance" | "Function" | "Trove",
	target: any,
}

export type ProtoTrove = {
	Add: (self: ProtoTrove, item: any) -> any,
	Connect: (self: ProtoTrove, signal: RBXScriptSignal, fn: (...any) -> ()) -> RBXScriptConnection,
	Extend: (self: ProtoTrove) -> ProtoTrove,
	Clean: (self: ProtoTrove) -> (),
	Destroy: (self: ProtoTrove) -> (),
}

local function newProtoTrove(): ProtoTrove
	local items: { CleanupItem } = {}
	local troveObj = {} :: any

	function troveObj.Add(_self: any, item: any): any
		local itemType = typeof(item)
		if itemType == "RBXScriptConnection" then
			table.insert(items, { kind = "Connection", target = item })
		elseif itemType == "Instance" then
			table.insert(items, { kind = "Instance", target = item })
		elseif itemType == "function" then
			table.insert(items, { kind = "Function", target = item })
		elseif itemType == "table" and type(item.Destroy) == "function" then
			table.insert(items, { kind = "Trove", target = item })
		end
		return item
	end

	function troveObj.Connect(_self: any, signal: RBXScriptSignal, fn: (...any) -> ()): RBXScriptConnection
		local conn = signal:Connect(fn)
		table.insert(items, { kind = "Connection", target = conn })
		return conn
	end

	function troveObj.Extend(_self: any): ProtoTrove
		local child = newProtoTrove()
		table.insert(items, { kind = "Trove", target = child })
		return child
	end

	function troveObj.Clean(_self: any)
		for i = #items, 1, -1 do
			local entry = items[i]
			items[i] = nil
			if entry.kind == "Connection" then
				local conn = entry.target :: RBXScriptConnection
				if conn.Connected then
					conn:Disconnect()
				end
			elseif entry.kind == "Instance" then
				local inst = entry.target :: Instance
				if inst.Parent ~= nil then
					inst:Destroy()
				end
			elseif entry.kind == "Function" then
				local fn = entry.target :: () -> ()
				fn()
			elseif entry.kind == "Trove" then
				local sub = entry.target :: ProtoTrove
				sub:Destroy()
			end
		end
	end

	function troveObj.Destroy(selfRef: any)
		selfRef:Clean()
	end

	return troveObj :: ProtoTrove
end

-- Chemins strictement vérifiés dans TEXTURES_MANIFEST.json (zéro chemin fictif)
local TEXTURE_PATHS = {
	IC_ScreamBurst = "docs/preparation_vfx_beau/textures/finales/icons/IC_ScreamBurst.png",
	IC_CashSpark = "docs/preparation_vfx_beau/textures/finales/icons/IC_CashSpark.png",
	TR_BeamTexture = "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
	TR_CleanStreak = "docs/preparation_vfx_beau/textures/finales/trails/TR_CleanStreak.png",
	TR_SonicRibbon = "docs/preparation_vfx_beau/textures/finales/trails/TR_SonicRibbon.png",
	TR_GelTrail = "docs/preparation_vfx_beau/textures/finales/trails/TR_GelTrail.png",
	FB_ShockRingCartoon_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
	FB_JuiceOverdrive_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_JuiceOverdrive_4x4.png",
	FB_PeaPop_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
	FB_MagnetGlitchArc_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MagnetGlitchArc_4x4.png",
	FB_SonicPulseRing_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_SonicPulseRing_4x4.png",
	FB_FrutigerBubbles_White_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_FrutigerBubbles_White_4x4.png",
	SP_PrismaticGlint = "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
	SP_PrismaticGlint_White = "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint_White.png",
	SP_WaterDroplet_Clean = "docs/preparation_vfx_beau/textures/finales/sprites/SP_WaterDroplet_Clean.png",
	SP_HealingLeaf = "docs/preparation_vfx_beau/textures/finales/sprites/SP_HealingLeaf.png",
	SP_ShockStarburst = "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShockStarburst.png",
	SP_ShardDiamond = "docs/preparation_vfx_beau/textures/finales/sprites/SP_ShardDiamond.png",
}

-- Budgets mobiles 800×360 & distance culling stricts
local CULL_DISTANCE_STUDS = 90
local MAX_CONCURRENT_VFX: { [QualityMode]: number } = {
	Eleve = 120,
	Leger = 60,
}
local MAX_ACTIVE_BILLBOARDS: { [QualityMode]: number } = {
	Eleve = 28,
	Leger = 14,
}
local MAX_CAPSULE_HIGHLIGHTS = 5
local HUD_PULSE_DEBOUNCE_SEC = 0.24
local HUD_PULSE_MAX_SCALE = 1.26

local activeVFXAnchors: { Instance } = {}
local activeBillboards: { BillboardGui } = {}

type BadgePulseState = {
	uiScale: UIScale,
	lastPulseAt: number,
}
local badgePulseCache: { [GuiObject]: BadgePulseState } = setmetatable({}, { __mode = "k" }) :: any

local function pruneInstances(list: { any })
	for i = #list, 1, -1 do
		local inst = list[i] :: Instance
		if inst.Parent == nil then
			table.remove(list, i)
		end
	end
end

local function isWithinCullDistance(worldPos: Vector3): boolean
	local cam = Workspace.CurrentCamera
	if not cam then
		return true
	end
	return (cam.CFrame.Position - worldPos).Magnitude <= CULL_DISTANCE_STUDS
end

local function tryAcquireVFXSlot(qual: QualityMode): boolean
	pruneInstances(activeVFXAnchors)
	return #activeVFXAnchors < MAX_CONCURRENT_VFX[qual]
end

local function registerBillboard(bb: BillboardGui, qual: QualityMode, isPriority: boolean): boolean
	pruneInstances(activeBillboards)
	local cap = MAX_ACTIVE_BILLBOARDS[qual]
	if #activeBillboards >= cap then
		if not isPriority then
			bb:Destroy()
			return false
		end
		local oldest = table.remove(activeBillboards, 1)
		if oldest and oldest.Parent then
			oldest:Destroy()
		end
	end
	bb.MaxDistance = CULL_DISTANCE_STUDS
	table.insert(activeBillboards, bb)
	return true
end

-- Palette, timings et clés audio exacts (GameConfig.WEED_TYPES + AudioConfig.WeedProfiles)
export type WeedProfile = {
	Id: string,
	Rarity: string,
	HoldDuration: number,
	PrimaryColor: Color3,
	AccentColor: Color3,
	PullAudioKey: string,
	AudioKey: string,
	BurstTexture: string,
	IsFlipbookBurst: boolean,
	TrailTexture: string,
	HasCramponStep: boolean,
	HasCrownFlip: boolean,
}

local WEED_PROFILES: { [string]: WeedProfile } = {
	Paniquille = {
		Id = "Paniquille",
		Rarity = "Commun",
		HoldDuration = 0.28,
		PrimaryColor = Color3.fromRGB(78, 209, 68),
		AccentColor = Color3.fromRGB(255, 78, 158),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_PaniquilleScream",
		BurstTexture = TEXTURE_PATHS.FB_PeaPop_4x4,
		IsFlipbookBurst = true,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	PitiePousse = {
		Id = "PitiePousse",
		Rarity = "Commun",
		HoldDuration = 0.30,
		PrimaryColor = Color3.fromRGB(109, 230, 156),
		AccentColor = Color3.fromRGB(107, 224, 255),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_PitiePousseScream",
		BurstTexture = TEXTURE_PATHS.SP_WaterDroplet_Clean,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	RonflHerbe = {
		Id = "RonflHerbe",
		Rarity = "Commun",
		HoldDuration = 0.35,
		PrimaryColor = Color3.fromRGB(116, 184, 110),
		AccentColor = Color3.fromRGB(255, 206, 82),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_RonflHerbeScream",
		BurstTexture = TEXTURE_PATHS.FB_FrutigerBubbles_White_4x4,
		IsFlipbookBurst = true,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	RougiPousse = {
		Id = "RougiPousse",
		Rarity = "PeuCommun",
		HoldDuration = 0.35,
		PrimaryColor = Color3.fromRGB(255, 134, 168),
		AccentColor = Color3.fromRGB(107, 224, 255),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_RougiPousseScream",
		BurstTexture = TEXTURE_PATHS.SP_HealingLeaf,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	RigolHerbe = {
		Id = "RigolHerbe",
		Rarity = "PeuCommun",
		HoldDuration = 0.40,
		PrimaryColor = Color3.fromRGB(244, 232, 68),
		AccentColor = Color3.fromRGB(132, 236, 86),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_RigolHerbeScream",
		BurstTexture = TEXTURE_PATHS.SP_ShockStarburst,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	RonceRage = {
		Id = "RonceRage",
		Rarity = "Rare",
		HoldDuration = 0.55,
		PrimaryColor = Color3.fromRGB(194, 62, 138),
		AccentColor = Color3.fromRGB(165, 255, 55),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_RonceRageScream",
		BurstTexture = TEXTURE_PATHS.SP_ShardDiamond,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	CramponPousse = {
		Id = "CramponPousse",
		Rarity = "Rare",
		HoldDuration = 0.75,
		PrimaryColor = Color3.fromRGB(238, 128, 48),
		AccentColor = Color3.fromRGB(145, 92, 48),
		PullAudioKey = "Plant_Uproot",
		AudioKey = "Weed_CramponPousseScream",
		BurstTexture = TEXTURE_PATHS.SP_ShockStarburst,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_CleanStreak,
		HasCramponStep = true,
		HasCrownFlip = false,
	},
	ChocRacine = {
		Id = "ChocRacine",
		Rarity = "Epique",
		HoldDuration = 0.55,
		PrimaryColor = Color3.fromRGB(82, 224, 255),
		AccentColor = Color3.fromRGB(255, 230, 68),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_ChocRacineScream",
		BurstTexture = TEXTURE_PATHS.FB_MagnetGlitchArc_4x4,
		IsFlipbookBurst = true,
		TrailTexture = TEXTURE_PATHS.TR_GelTrail,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	DivaFleur = {
		Id = "DivaFleur",
		Rarity = "Epique",
		HoldDuration = 0.60,
		PrimaryColor = Color3.fromRGB(255, 198, 68),
		AccentColor = Color3.fromRGB(255, 78, 188),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_DivaFleurScream",
		BurstTexture = TEXTURE_PATHS.FB_SonicPulseRing_4x4,
		IsFlipbookBurst = true,
		TrailTexture = TEXTURE_PATHS.TR_SonicRibbon,
		HasCramponStep = false,
		HasCrownFlip = false,
	},
	TruffeRoi = {
		Id = "TruffeRoi",
		Rarity = "Brainrot",
		HoldDuration = 0.85,
		PrimaryColor = Color3.fromRGB(192, 92, 255),
		AccentColor = Color3.fromRGB(255, 216, 65),
		PullAudioKey = "Weed_Pull",
		AudioKey = "Weed_TruffeRoiScream",
		BurstTexture = TEXTURE_PATHS.SP_PrismaticGlint,
		IsFlipbookBurst = false,
		TrailTexture = TEXTURE_PATHS.TR_SonicRibbon,
		HasCramponStep = false,
		HasCrownFlip = true,
	},
}

local ELEMENT_SURGE_COLORS: { [string]: { primary: Color3, core: Color3 } } = {
	Neutre = { primary = Color3.fromRGB(255, 218, 72), core = Color3.fromRGB(255, 250, 210) },
	Feu = { primary = Color3.fromRGB(255, 105, 40), core = Color3.fromRGB(255, 240, 168) },
	Gel = { primary = Color3.fromRGB(115, 225, 255), core = Color3.fromRGB(255, 255, 255) },
	Acide = { primary = Color3.fromRGB(165, 255, 55), core = Color3.fromRGB(245, 255, 170) },
	Brainrot = { primary = Color3.fromRGB(210, 75, 255), core = Color3.fromRGB(39, 215, 255) },
}

local F06_10_WorldVFXProto = {}

local function createAnchorPart(parent: Instance, cframe: CFrame, name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.CFrame = cframe
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Parent = parent
	table.insert(activeVFXAnchors, part)
	return part
end

local function cloneShockRingMeshOrFallback(name: string, parent: Instance, radius: number, color: Color3): BasePart
	local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
	local vfxMeshes = if assetsFolder then assetsFolder:FindFirstChild("VFXMeshes") else nil
	local template = if vfxMeshes then vfxMeshes:FindFirstChild("VFXMesh_ShockRing") else nil
	if template and template:IsA("BasePart") then
		local ring = template:Clone()
		ring.Name = name
		ring.Size = Vector3.new(radius * 2, 0.14, radius * 2)
		ring.Material = Enum.Material.Neon
		ring.Color = color
		ring.Transparency = 0.32
		ring.Anchored = true
		ring.CanCollide = false
		ring.CanQuery = false
		ring.CanTouch = false
		ring.CastShadow = false
		ring.Parent = parent
		return ring
	end

	-- Repli géométrique propre et fin si VFXMesh_ShockRing n'est pas monté en mode isolé
	local ringPart = Instance.new("Part")
	ringPart.Name = name
	ringPart.Shape = Enum.PartType.Cylinder
	ringPart.Size = Vector3.new(0.08, radius * 2, radius * 2)
	ringPart.Material = Enum.Material.Neon
	ringPart.Color = color
	ringPart.Transparency = 0.45
	ringPart.Anchored = true
	ringPart.CanCollide = false
	ringPart.CanQuery = false
	ringPart.CanTouch = false
	ringPart.CastShadow = false
	ringPart.Parent = parent
	return ringPart
end

local function playLogicalSound(soundKey: string, position: Vector3?, volume: number)
	local container = Workspace:FindFirstChild("_ProtoAudioAnchor")
	if not container then
		local folder = Instance.new("Folder")
		folder.Name = "_ProtoAudioAnchor"
		folder.Parent = Workspace
		container = folder
	end
	local sound = Instance.new("Sound")
	sound.Name = "ProtoSFX_" .. soundKey
	sound.Volume = volume
	sound:SetAttribute("AudioConfigKey", soundKey)
	if position then
		local emitter = createAnchorPart(container :: Instance, CFrame.new(position), "Audio_" .. soundKey)
		sound.Parent = emitter
		Debris:AddItem(emitter, 2.2)
	else
		sound.Parent = SoundService
		Debris:AddItem(sound, 2.2)
	end
end

-- ============================================================================
-- FAMILLE F06 — HERBE CRIARDE ARRACHÉE (10 HERBES + HOLD + EXTRACT SPIN)
-- ============================================================================
export type WeedHoldHandle = {
	SetProgress: (self: WeedHoldHandle, progress: number) -> (),
	Cancel: (self: WeedHoldHandle) -> (),
	CompleteAndPull: (
		self: WeedHoldHandle,
		rewardCash: number,
		organCount: number?,
		comboCount: number?
	) -> (),
	Destroy: (self: WeedHoldHandle) -> (),
}

function F06_10_WorldVFXProto.BeginWeedHold(
	weedModel: Model,
	weedId: string,
	candidate: CandidateMode?,
	quality: QualityMode?
): WeedHoldHandle
	local mode: CandidateMode = candidate or "AgentB"
	local qual: QualityMode = quality or "Eleve"
	local profile = WEED_PROFILES[weedId] or WEED_PROFILES.Paniquille
	local trove = newProtoTrove()

	-- Sauvegarde exacte du pivot d'origine pour garantir une restauration à 0.0000 st sur annulation
	local initialPivot = weedModel:GetPivot()
	local withinRange = isWithinCullDistance(initialPivot.Position)

	local anchor: Part? = nil
	local ring: Part? = nil
	local soilEmitter: ParticleEmitter? = nil
	if withinRange and tryAcquireVFXSlot(qual) then
		local a = createAnchorPart(Workspace, initialPivot, "F06_HoldAnchor_" .. profile.Id)
		trove:Add(a)
		anchor = a

		local att = Instance.new("Attachment")
		att.Parent = a

		-- Anneau de progression au sol (Agent B) contenu dans l'empreinte de l'herbe
		local rPart = Instance.new("Part")
		rPart.Name = "F06_PullRing"
		rPart.Shape = Enum.PartType.Cylinder
		rPart.Size = Vector3.new(0.06, 2.6, 2.6)
		rPart.CFrame = initialPivot * CFrame.Angles(0, 0, math.rad(90))
		rPart.Material = Enum.Material.SmoothPlastic
		rPart.Color = profile.PrimaryColor
		rPart.Transparency = 0.48
		rPart.Anchored = true
		rPart.CanCollide = false
		rPart.CanQuery = false
		rPart.CastShadow = false
		rPart.Parent = a
		trove:Add(rPart)
		ring = rPart

		local soil = Instance.new("ParticleEmitter")
		soil.Name = "F06_SoilChips"
		soil.Texture = TEXTURE_PATHS.SP_ShardDiamond
		soil.Color = ColorSequence.new(Color3.fromRGB(130, 92, 54), profile.PrimaryColor)
		soil.Size = NumberSequence.new(0.18, 0.04)
		soil.Transparency = NumberSequence.new(0.15, 1)
		soil.Lifetime = NumberRange.new(0.24, 0.40)
		soil.Speed = NumberRange.new(4, 8)
		soil.Acceleration = Vector3.new(0, -18, 0)
		soil.SpreadAngle = Vector2.new(65, 65)
		soil.Rate = if qual == "Eleve" then (if mode == "AgentB" then 14 else 9) else 5
		soil.Parent = att
		soilEmitter = soil
	end

	local cramponTriggered = false
	local ended = false

	if withinRange then
		playLogicalSound(profile.PullAudioKey, initialPivot.Position, 0.42)
	end

	local handle = {} :: any

	function handle:SetProgress(rawProgress: number)
		if ended then
			return
		end
		local p = math.clamp(rawProgress, 0, 1)
		-- CramponPousse : palier de résistance à 50 % (t = 0.375 s sur Hold 0.75 s)
		local resistanceOffset = 0
		if profile.HasCramponStep and p >= 0.48 and p <= 0.60 then
			resistanceOffset = -0.18 * math.sin(((p - 0.48) / 0.12) * math.pi)
			if not cramponTriggered then
				cramponTriggered = true
				if ring then
					ring.Color = Color3.fromRGB(255, 226, 98)
				end
				if soilEmitter then
					soilEmitter:Emit(if qual == "Eleve" then 6 else 3)
				end
			end
		end

		-- Anticipation contrôlée : élévation + vibration sinus 46 rad/s (couronne intacte pendant Hold)
		local liftY = math.max(0, p * (if mode == "AgentB" then 0.52 else 0.38) + resistanceOffset)
		local wobbleAmp = if mode == "AgentB" then 0.09 * p else 0.05 * p
		local wobbleX = math.sin(p * 46) * wobbleAmp
		local wobbleZ = math.cos(p * 39) * wobbleAmp
		weedModel:PivotTo(initialPivot * CFrame.new(wobbleX, liftY, wobbleZ))

		if ring then
			if mode == "AgentB" then
				local ringDiam = 2.6 - p * 1.45
				ring.Size = Vector3.new(0.06, ringDiam, ringDiam)
				ring.Transparency = 0.52 - (p * 0.12)
			else
				local ringDiam = 1.4 + p * 1.1
				ring.Size = Vector3.new(0.06, ringDiam, ringDiam)
				ring.Transparency = 0.55 - (p * 0.15)
			end
		end
	end

	function handle:Cancel()
		if ended then
			return
		end
		ended = true
		if soilEmitter then
			soilEmitter.Enabled = false
		end
		-- RÈGLE STRICTE : restauration exacte à 0.0000 st sur annulation
		weedModel:PivotTo(initialPivot)
		trove:Destroy()
	end

	function handle:CompleteAndPull(rewardCash: number, organCount: number?, comboCount: number?)
		if ended then
			return
		end
		ended = true
		if soilEmitter then
			soilEmitter.Enabled = false
		end
		if not withinRange then
			trove:Destroy()
			return
		end

		playLogicalSound(profile.AudioKey, initialPivot.Position, 0.65)

		-- Masquer immédiatement l'instance serveur côté client local pendant le vol client
		for _, desc in ipairs(weedModel:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.LocalTransparencyModifier = 1
			end
		end

		if not anchor then
			trove:Destroy()
			return
		end
		local activeAnchor = anchor
		local activeAtt = activeAnchor:FindFirstChildOfClass("Attachment")

		-- Anneau de choc cranté FB_ShockRingCartoon_4x4 au sol (Transparency >= 0.45)
		if activeAtt then
			local groundRing = Instance.new("ParticleEmitter")
			groundRing.Name = "F06_ShockRingGround"
			groundRing.Texture = TEXTURE_PATHS.FB_ShockRingCartoon_4x4
			groundRing.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			groundRing.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			groundRing.FlipbookFramerate = 28
			groundRing.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
			groundRing.Color = ColorSequence.new(Color3.fromRGB(130, 92, 54), profile.AccentColor)
			groundRing.Size = NumberSequence.new(1.2, if qual == "Eleve" then 3.4 else 3.0)
			groundRing.Transparency = NumberSequence.new(0.45, 1)
			groundRing.Lifetime = NumberRange.new(0.26, 0.34)
			groundRing.Speed = NumberRange.new(0.01, 0.01)
			groundRing.Rate = 0
			groundRing.Parent = activeAtt
			groundRing:Emit(1)
		end

		-- Clone visuel client pour le spin squash-stretch de 0.38 s (aucune altération rig serveur)
		local ghostModel = weedModel:Clone()
		for _, desc in ipairs(ghostModel:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
				desc.CanCollide = false
				desc.CanQuery = false
				desc.LocalTransparencyModifier = 0
			elseif desc:IsA("ProximityPrompt") or desc:IsA("ParticleEmitter") then
				desc:Destroy()
			end
		end
		ghostModel:PivotTo(initialPivot * CFrame.new(0, 0.45, 0))
		ghostModel.Parent = Workspace
		Debris:AddItem(ghostModel, 0.50)

		local ghostCrown = ghostModel:FindFirstChild("Crown", true) :: BasePart?
		local crownBaseOffset = if ghostCrown then ghostModel:GetPivot():ToObjectSpace(ghostCrown.CFrame) else nil

		-- Traînée ruban courte sur le clone en vrille (Agent B + Eleve uniquement)
		if mode == "AgentB" and qual == "Eleve" then
			local rootPart = ghostModel.PrimaryPart or ghostModel:FindFirstChildWhichIsA("BasePart", true)
			if rootPart then
				local t0 = Instance.new("Attachment")
				t0.Position = Vector3.new(0, 0.3, 0)
				t0.Parent = rootPart
				local t1 = Instance.new("Attachment")
				t1.Position = Vector3.new(0, -0.3, 0)
				t1.Parent = rootPart
				local trail = Instance.new("Trail")
				trail.Attachment0 = t0
				trail.Attachment1 = t1
				trail.Texture = profile.TrailTexture
				trail.Color = ColorSequence.new(profile.PrimaryColor, profile.AccentColor)
				trail.Transparency = NumberSequence.new(0.25, 1)
				trail.WidthScale = NumberSequence.new(0.9, 0)
				trail.LightEmission = 0.72
				trail.Lifetime = 0.16
				trail.Parent = rootPart
			end
		end

		-- Burst aérien dédié par espèce à l'éjection
		if activeAtt then
			local airBurst = Instance.new("ParticleEmitter")
			airBurst.Name = "F06_AirPopBurst"
			airBurst.Texture = profile.BurstTexture
			if profile.IsFlipbookBurst then
				airBurst.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
				airBurst.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
				airBurst.FlipbookFramerate = 28
			end
			airBurst.Color = ColorSequence.new(profile.PrimaryColor, profile.AccentColor)
			airBurst.Size = NumberSequence.new(0.46, 0.06)
			airBurst.Transparency = NumberSequence.new(0.12, 1)
			airBurst.Lifetime = NumberRange.new(0.22, 0.36)
			airBurst.Speed = NumberRange.new(4, 9)
			airBurst.SpreadAngle = Vector2.new(85, 85)
			airBurst.LightEmission = 0.72
			airBurst.Rate = 0
			airBurst.Parent = activeAtt
			airBurst:Emit(if qual == "Eleve" then 6 else 3)
		end

		-- Billboards fusionnés (strict <= 2 billboards en Agent B) sous plafond global 28 / 14
		local screamGui = Instance.new("BillboardGui")
		screamGui.Name = "F06_ScreamBurst"
		screamGui.Size = UDim2.fromOffset(144, 44)
		screamGui.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
		screamGui.AlwaysOnTop = true
		screamGui.Parent = activeAnchor
		if registerBillboard(screamGui, qual, profile.Rarity == "Brainrot" or profile.Rarity == "Epique") then
			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.fromOffset(26, 26)
			icon.Position = UDim2.fromOffset(0, 9)
			icon.BackgroundTransparency = 1
			icon.Image = TEXTURE_PATHS.IC_ScreamBurst
			icon.ImageColor3 = profile.AccentColor
			icon.Parent = screamGui

			local screamLbl = Instance.new("TextLabel")
			screamLbl.Size = UDim2.new(1, -30, 1, 0)
			screamLbl.Position = UDim2.fromOffset(30, 0)
			screamLbl.BackgroundTransparency = 1
			screamLbl.Font = Enum.Font.FredokaOne
			screamLbl.TextScaled = true
			screamLbl.TextXAlignment = Enum.TextXAlignment.Left
			screamLbl.Text = if profile.Id == "TruffeRoi" then "COURONNE !" else "AAAH !"
			screamLbl.TextColor3 = profile.AccentColor
			screamLbl.TextStrokeTransparency = 0.2
			screamLbl.Parent = screamGui

			TweenService:Create(
				screamGui,
				TweenInfo.new(0.40, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ StudsOffsetWorldSpace = Vector3.new(0, 4.1, 0) }
			):Play()
		end

		-- 2e billboard compact unifié (+$ / +⚙️ / COMBO)
		local rewardGui = Instance.new("BillboardGui")
		rewardGui.Name = "F06_RewardPill"
		rewardGui.Size = UDim2.fromOffset(132, 30)
		rewardGui.StudsOffsetWorldSpace = Vector3.new(0, 1.7, 0)
		rewardGui.AlwaysOnTop = true
		rewardGui.Parent = activeAnchor
		if registerBillboard(rewardGui, qual, false) then
			local parts: { string } = { "+" .. tostring(math.max(1, rewardCash)) .. " $" }
			if organCount and organCount > 0 then
				table.insert(parts, "+" .. tostring(organCount) .. " Org")
			end
			if comboCount and comboCount >= 2 then
				table.insert(parts, "x" .. tostring(comboCount))
			end

			local rewardLbl = Instance.new("TextLabel")
			rewardLbl.Size = UDim2.fromScale(1, 1)
			rewardLbl.BackgroundTransparency = 1
			rewardLbl.Font = Enum.Font.FredokaOne
			rewardLbl.TextScaled = true
			rewardLbl.Text = table.concat(parts, " • ")
			rewardLbl.TextColor3 = Color3.fromRGB(255, 224, 92)
			rewardLbl.TextStrokeTransparency = 0.2
			rewardLbl.Parent = rewardGui

			TweenService:Create(
				rewardGui,
				TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0) }
			):Play()
		end

		-- Spin squash-stretch client exact 0.38 s + flip couronne TruffeRoi 360° à u = 0.45
		local spinDuration = 0.38
		local elapsed = 0
		local crownFlipStarted = false
		local spinConn: RBXScriptConnection? = nil
		spinConn = RunService.RenderStepped:Connect(function(dt: number)
			elapsed += dt
			local alpha = math.clamp(elapsed / spinDuration, 0, 1)
			local arcY = 0.45 + math.sin(alpha * math.pi) * (if mode == "AgentB" then 3.2 else 2.2)
			local spinAngle = alpha * math.pi * (if mode == "AgentB" then 4 else 2)
			local newPivot = initialPivot * CFrame.new(0, arcY, 0) * CFrame.Angles(0, spinAngle, alpha * 0.6)
			ghostModel:PivotTo(newPivot)
			ghostModel:ScaleTo(math.max(0.08, 1 - alpha * 0.92))

			-- TruffeRoi : flip couronne 360° à u = 0.45 (0.171 s) pendant le vol
			if profile.HasCrownFlip and alpha >= 0.45 then
				if not crownFlipStarted then
					crownFlipStarted = true
					if activeAtt then
						local glint = Instance.new("ParticleEmitter")
						glint.Name = "F06_TruffeRoyalGlint"
						glint.Texture = TEXTURE_PATHS.SP_PrismaticGlint
						glint.Color = ColorSequence.new(Color3.fromRGB(255, 216, 65), Color3.fromRGB(255, 255, 255))
						glint.Size = NumberSequence.new(0.55, 0.05)
						glint.Transparency = NumberSequence.new(0.1, 1)
						glint.Lifetime = NumberRange.new(0.24, 0.38)
						glint.Speed = NumberRange.new(4, 8)
						glint.LightEmission = 0.92
						glint.Rate = 0
						glint.Parent = activeAtt
						glint:Emit(if qual == "Eleve" then 4 else 2)
					end
				end
				if ghostCrown and ghostCrown.Parent and crownBaseOffset then
					local flipProgress = math.clamp((alpha - 0.45) / 0.40, 0, 1)
					ghostCrown.CFrame = newPivot
						* crownBaseOffset
						* CFrame.new(0, math.sin(flipProgress * math.pi) * 0.55, 0)
						* CFrame.Angles(0, 0, flipProgress * math.pi * 2)
				end
			end

			if alpha >= 1 then
				if spinConn then
					spinConn:Disconnect()
					spinConn = nil
				end
				if ghostModel.Parent then
					ghostModel:Destroy()
				end
			end
		end)

		Debris:AddItem(activeAnchor, 1.15)
		trove:Extend()
	end

	function handle:Destroy()
		if not ended then
			self:Cancel()
		else
			trove:Destroy()
		end
	end

	return handle :: WeedHoldHandle
end

-- ============================================================================
-- FAMILLE F07 — RÉCOMPENSES & ORBES (BRAINCASH, GOLDENHARVEST, ORGANE, CAPSULE)
-- ============================================================================
export type OrbKind = "BrainCash" | "GoldenHarvest" | "OrganOrb"

local function triggerSafeHudBadgePulse(hudBadge: GuiObject?, mode: CandidateMode)
	if not hudBadge or hudBadge.Parent == nil then
		return
	end
	local state = badgePulseCache[hudBadge]
	if not state then
		local existingScale = hudBadge:FindFirstChild("F07_HudPulseScale")
		local uiScale = if existingScale and existingScale:IsA("UIScale")
			then existingScale
			else Instance.new("UIScale")
		uiScale.Name = "F07_HudPulseScale"
		uiScale.Scale = 1.0
		uiScale.Parent = hudBadge
		state = {
			uiScale = uiScale,
			lastPulseAt = 0,
		}
		badgePulseCache[hudBadge] = state
	end

	local now = os.clock()
	if (now - state.lastPulseAt) < HUD_PULSE_DEBOUNCE_SEC then
		return
	end
	state.lastPulseAt = now

	local peakScale = math.min(HUD_PULSE_MAX_SCALE, if mode == "AgentB" then 1.24 else 1.16)
	state.uiScale.Scale = 1.0
	local tUp = TweenService:Create(
		state.uiScale,
		TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Scale = peakScale }
	)
	tUp.Completed:Once(function()
		if state.uiScale.Parent then
			TweenService:Create(
				state.uiScale,
				TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = 1.0 }
			):Play()
		end
	end)
	tUp:Play()
end

function F06_10_WorldVFXProto.PlayOrbMagneticCollect(
	originPos: Vector3,
	collectorRoot: BasePart,
	isOwner: boolean,
	orbKind: OrbKind,
	hudBadge: GuiObject?,
	candidate: CandidateMode?,
	quality: QualityMode?
)
	-- RÈGLE SÉCURITÉ & LISIBILITÉ : seul le propriétaire réel déclenche l'attraction magnétique + HUD pulse
	if not isOwner then
		return
	end

	local mode: CandidateMode = candidate or "AgentB"
	local qual: QualityMode = quality or "Eleve"
	if not isWithinCullDistance(originPos) or not tryAcquireVFXSlot(qual) then
		triggerSafeHudBadgePulse(hudBadge, mode)
		return
	end

	local trove = newProtoTrove()
	local orbColor = if orbKind == "GoldenHarvest"
		then Color3.fromRGB(255, 212, 58)
		elseif orbKind == "OrganOrb" then Color3.fromRGB(65, 238, 255)
		else Color3.fromRGB(90, 255, 118)

	local orbPart = createAnchorPart(Workspace, CFrame.new(originPos), "F07_Orb_" .. orbKind)
	orbPart.Shape = Enum.PartType.Ball
	orbPart.Size = if orbKind == "GoldenHarvest" then Vector3.new(0.95, 0.95, 0.95) else Vector3.new(0.72, 0.72, 0.72)
	orbPart.Material = Enum.Material.Neon
	orbPart.Color = orbColor
	orbPart.Transparency = 0.08
	trove:Add(orbPart)

	-- Organe ⚙️ : double anneau gyroscopique cyan + faisceau fin TR_BeamTexture
	local cyanOuterRing: BasePart? = nil
	local cyanInnerRing: BasePart? = nil
	if orbKind == "OrganOrb" then
		cyanOuterRing = cloneShockRingMeshOrFallback("F07_OrganCyanOuter", orbPart, 0.78, Color3.fromRGB(70, 228, 255))
		cyanInnerRing = cloneShockRingMeshOrFallback("F07_OrganCyanInner", orbPart, 0.56, Color3.fromRGB(220, 252, 255))

		local attTop = Instance.new("Attachment")
		attTop.Position = Vector3.new(0, 4.6, 0)
		attTop.Parent = orbPart
		local attBot = Instance.new("Attachment")
		attBot.Parent = orbPart

		local beam = Instance.new("Beam")
		beam.Attachment0 = attBot
		beam.Attachment1 = attTop
		beam.Texture = TEXTURE_PATHS.TR_BeamTexture
		beam.TextureMode = Enum.TextureMode.Wrap
		beam.TextureSpeed = 1.8
		beam.Width0 = 0.85
		beam.Width1 = 0.30
		beam.FaceCamera = true
		beam.Color = ColorSequence.new(Color3.fromRGB(65, 238, 255), Color3.fromRGB(255, 255, 255))
		beam.Transparency = NumberSequence.new(0.32, 1)
		beam.Parent = orbPart
	end

	-- Traînée magnétique propre (Agent B + Eleve, TR_BeamTexture pour OrganOrb, TR_CleanStreak sinon)
	if mode == "AgentB" and qual == "Eleve" then
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.22, 0)
		a0.Parent = orbPart
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.22, 0)
		a1.Parent = orbPart

		local trail = Instance.new("Trail")
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Texture = if orbKind == "OrganOrb" then TEXTURE_PATHS.TR_BeamTexture else TEXTURE_PATHS.TR_CleanStreak
		trail.Color = ColorSequence.new(orbColor)
		trail.Transparency = NumberSequence.new(0.22, 1)
		trail.WidthScale = NumberSequence.new(1.0, 0)
		trail.LightEmission = 0.82
		trail.Lifetime = 0.22
		trail.Parent = orbPart
	end

	-- Trajectoire en cloche magnétique de hauteur 2.20 st
	local flightDuration = if mode == "AgentB" then 0.44 else 0.38
	local arcHeight = 2.20
	local elapsed = 0
	local finished = false

	trove:Connect(RunService.RenderStepped, function(dt: number)
		if finished or collectorRoot.Parent == nil then
			trove:Destroy()
			return
		end
		elapsed += dt
		local alpha = math.clamp(elapsed / flightDuration, 0, 1)
		local eased = 1 - (1 - alpha) * (1 - alpha)
		local targetPos = collectorRoot.Position + Vector3.new(0, 1.4, 0)
		local pos = originPos:Lerp(targetPos, eased) + Vector3.new(0, math.sin(alpha * math.pi) * arcHeight, 0)
		orbPart.CFrame = CFrame.new(pos)
		if cyanOuterRing then
			cyanOuterRing.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(65), elapsed * 6.0, 0)
		end
		if cyanInnerRing then
			cyanInnerRing.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(-65), -elapsed * 8.5, 0)
		end

		if alpha >= 1 then
			finished = true
			local soundKey = if orbKind == "OrganOrb" then "Organ_Collect" else "Orb_Collect"
			playLogicalSound(soundKey, targetPos, 0.55)

			-- Éclat IC_CashSpark à l'absorption
			local sparkAnchor = createAnchorPart(Workspace, CFrame.new(targetPos), "F07_CollectSpark")
			local sparkGui = Instance.new("BillboardGui")
			sparkGui.Size = UDim2.fromOffset(48, 48)
			sparkGui.AlwaysOnTop = true
			sparkGui.Parent = sparkAnchor
			if registerBillboard(sparkGui, qual, false) then
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromScale(1, 1)
				icon.BackgroundTransparency = 1
				icon.Image = TEXTURE_PATHS.IC_CashSpark
				icon.ImageColor3 = orbColor
				icon.Parent = sparkGui
				TweenService:Create(icon, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					ImageTransparency = 1,
				}):Play()
			end
			Debris:AddItem(sparkAnchor, 0.30)

			-- Pulse HUD sécurisé par UIScale mis en cache + debounce 0.24 s (strict <= 1.26x)
			triggerSafeHudBadgePulse(hudBadge, mode)
			trove:Destroy()
		end
	end)
end

-- Faisceau LootCapsule rare pendant 2.5 s (mince, translucide, <= 5 Highlight)
function F06_10_WorldVFXProto.SpawnRareLootCapsuleBeam(
	capsuleModel: Model,
	activeHighlightCount: number,
	quality: QualityMode?
): ProtoTrove
	local qual: QualityMode = quality or "Eleve"
	local trove = newProtoTrove()
	local pivot = capsuleModel:GetPivot()
	if not isWithinCullDistance(pivot.Position) or not tryAcquireVFXSlot(qual) then
		return trove
	end

	playLogicalSound("UI_CapsuleRare", pivot.Position, 0.62)

	local beamAnchor = createAnchorPart(Workspace, pivot, "F07_CapsuleBeamAnchor")
	trove:Add(beamAnchor)

	local aBot = Instance.new("Attachment")
	aBot.Parent = beamAnchor
	local aTop = Instance.new("Attachment")
	aTop.Position = Vector3.new(0, if qual == "Eleve" then 22 else 14, 0)
	aTop.Parent = beamAnchor

	local beam = Instance.new("Beam")
	beam.Attachment0 = aBot
	beam.Attachment1 = aTop
	beam.Texture = TEXTURE_PATHS.TR_BeamTexture
	beam.TextureMode = Enum.TextureMode.Wrap
	beam.TextureSpeed = 2.0
	beam.TextureLength = 7.0
	beam.Width0 = if qual == "Eleve" then 1.90 else 1.65
	beam.Width1 = if qual == "Eleve" then 0.65 else 0.55
	beam.FaceCamera = true
	beam.LightEmission = 0.88
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 214, 68), Color3.fromRGB(162, 114, 255))
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.28),
		NumberSequenceKeypoint.new(0.35, 0.85),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	beam.Parent = beamAnchor

	-- Étincelles montantes SP_PrismaticGlint (jamais d'occultation zombie)
	local glints = Instance.new("ParticleEmitter")
	glints.Name = "F07_CapsuleGlints"
	glints.Texture = TEXTURE_PATHS.SP_PrismaticGlint
	glints.Color = ColorSequence.new(Color3.fromRGB(255, 214, 68), Color3.fromRGB(255, 255, 255))
	glints.Size = NumberSequence.new(0.52, 0.06)
	glints.Transparency = NumberSequence.new(0.15, 1)
	glints.Lifetime = NumberRange.new(0.35, 0.65)
	glints.Speed = NumberRange.new(3, 7)
	glints.EmissionDirection = Enum.NormalId.Top
	glints.LightEmission = 0.90
	glints.Rate = 0
	glints.Parent = aBot
	glints:Emit(if qual == "Eleve" then 6 else 3)

	if activeHighlightCount < MAX_CAPSULE_HIGHLIGHTS then
		local hl = Instance.new("Highlight")
		hl.Name = "F07_RareCapsuleHighlight"
		hl.FillColor = Color3.fromRGB(255, 214, 68)
		hl.FillTransparency = 0.72
		hl.OutlineColor = Color3.fromRGB(255, 246, 184)
		hl.OutlineTransparency = 0.15
		hl.Adornee = capsuleModel
		hl.Parent = beamAnchor
	end

	task.delay(2.5, function()
		if beamAnchor.Parent then
			TweenService:Create(beam, TweenInfo.new(0.28), { Width0 = 0, Width1 = 0 }):Play()
			task.delay(0.30, function()
				trove:Destroy()
			end)
		end
	end)

	return trove
end

-- ============================================================================
-- FAMILLE F09 — COUP DE JUS / SURVOLTAGE (4.0 S, _V2 COMPLET, 0 HIGHLIGHT STRICT)
-- ============================================================================
-- [RECOMMANDATION FUTURE NON APPLIQUÉE] : Ajouter un son dédié "Juice_Activate"
-- dans AudioConfig.luau lors du passage en production ; en attendant, on utilise
-- exclusivement la clé existante vérifiée "Plant_Fertilize".
function F06_10_WorldVFXProto.AttachBoostedProjectileTrail(
	projectilePart: BasePart,
	element: string?,
	quality: QualityMode?
): ProtoTrove
	local qual: QualityMode = quality or "Eleve"
	local trove = newProtoTrove()
	local elemPalette = ELEMENT_SURGE_COLORS[element or "Neutre"] or ELEMENT_SURGE_COLORS.Neutre

	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.22, 0)
	a0.Parent = projectilePart
	trove:Add(a0)

	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.22, 0)
	a1.Parent = projectilePart
	trove:Add(a1)

	local ribbon = Instance.new("Trail")
	ribbon.Name = "F09_BoostedSonicRibbon"
	ribbon.Attachment0 = a0
	ribbon.Attachment1 = a1
	ribbon.Texture = TEXTURE_PATHS.TR_SonicRibbon
	ribbon.Color = ColorSequence.new(elemPalette.core, elemPalette.primary)
	ribbon.Transparency = NumberSequence.new(0.12, 1)
	ribbon.WidthScale = NumberSequence.new(if qual == "Eleve" then 1.25 else 1.10, 0)
	ribbon.LightEmission = 0.88
	ribbon.Lifetime = if qual == "Eleve" then 0.20 else 0.16
	ribbon.Parent = projectilePart
	trove:Add(ribbon)

	return trove
end

function F06_10_WorldVFXProto.PlayJuiceSurgeSequence(
	plotOrigin: CFrame,
	plantAnchors: { BasePart },
	candidate: CandidateMode?,
	quality: QualityMode?,
	plantElements: { [BasePart]: string }?
): ProtoTrove
	local mode: CandidateMode = candidate or "AgentB"
	local qual: QualityMode = quality or "Eleve"
	local trove = newProtoTrove()
	if not isWithinCullDistance(plotOrigin.Position) or not tryAcquireVFXSlot(qual) then
		return trove
	end

	-- Phase 1/2 : Activation (0.00 -> 0.35 s) — ZÉRO Highlight, son existant Plant_Fertilize
	playLogicalSound("Plant_Fertilize", plotOrigin.Position, 0.70)

	local centerAnchor = createAnchorPart(Workspace, plotOrigin, "F09_JuicePlotAnchor")
	trove:Add(centerAnchor)

	local centerAtt = Instance.new("Attachment")
	centerAtt.Parent = centerAnchor

	local surgeRing = Instance.new("ParticleEmitter")
	surgeRing.Name = "F09_ActivationShockRing"
	surgeRing.Texture = TEXTURE_PATHS.FB_ShockRingCartoon_4x4
	surgeRing.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	surgeRing.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	surgeRing.FlipbookFramerate = 28
	surgeRing.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	surgeRing.Color = ColorSequence.new(Color3.fromRGB(255, 224, 92), Color3.fromRGB(39, 215, 255))
	surgeRing.Size = NumberSequence.new(1.6, if qual == "Eleve" then 5.0 else 4.5)
	surgeRing.Transparency = NumberSequence.new(0.22, 1)
	surgeRing.Lifetime = NumberRange.new(0.26, 0.35)
	surgeRing.Speed = NumberRange.new(0.01, 0.01)
	surgeRing.LightEmission = 0.84
	surgeRing.Rate = 0
	surgeRing.Parent = centerAtt
	surgeRing:Emit(1)

	-- Calcul de lissage multi-plantes pour rester sous le plafond parcelle <= 45/s (15–20 plantes boostées)
	local activeCount = math.max(1, #plantAnchors)
	local basePerPlantRate = if qual == "Eleve" then 6 else 3
	local plotCap = if qual == "Eleve" then 45 else 22
	local perPlantRate = math.min(basePerPlantRate, math.max(1.5, plotCap / activeCount))
	local activationBurst = if qual == "Eleve" then math.min(6, math.max(2, math.floor(18 / activeCount))) else 2

	type OrbitalEntry = {
		anchorPart: BasePart,
		ringA: BasePart,
		ringB: BasePart?,
		angle: number,
		baseScaleA: Vector3,
		baseScaleB: Vector3?,
	}
	local orbitals: { OrbitalEntry } = {}
	local plantEmitters: { ParticleEmitter } = {}

	for _, anchorPart in ipairs(plantAnchors) do
		if not tryAcquireVFXSlot(qual) then
			break
		end
		local elemName = if plantElements then plantElements[anchorPart] else nil
		local elemPalette = ELEMENT_SURGE_COLORS[elemName or "Neutre"] or ELEMENT_SURGE_COLORS.Neutre

		local pAtt = Instance.new("Attachment")
		pAtt.Position = Vector3.new(0, 1.35, 0)
		pAtt.Parent = anchorPart
		trove:Add(pAtt)

		-- Burst initial FB_JuiceOverdrive_4x4 (cap <= 6) + émetteur soutenu 6/s (Eleve) ou 3/s (Leger)
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "F09_JuiceOverdriveAura"
		aura.Texture = TEXTURE_PATHS.FB_JuiceOverdrive_4x4
		aura.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		aura.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		aura.FlipbookFramerate = 28
		aura.Color = ColorSequence.new(elemPalette.core, elemPalette.primary)
		aura.LightEmission = 0.88
		aura.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.34),
			NumberSequenceKeypoint.new(0.45, if qual == "Eleve" then 0.56 else 0.46),
			NumberSequenceKeypoint.new(1, 0.06),
		})
		aura.Transparency = NumberSequence.new(0.14, 1)
		aura.Lifetime = NumberRange.new(0.28, 0.46)
		aura.Speed = NumberRange.new(2.2, 4.8)
		aura.SpreadAngle = Vector2.new(65, 65)
		aura.Rate = perPlantRate
		aura.Enabled = false
		aura.Parent = pAtt
		aura:Emit(activationBurst)
		table.insert(plantEmitters, aura)

		-- Phase 3 : Double anneau orbital VFXMesh_ShockRing incliné ±18° (Agent B)
		if mode == "AgentB" then
			local ringContainer = createAnchorPart(Workspace, anchorPart.CFrame, "F09_OrbitalContainer")
			trove:Add(ringContainer)
			local rA = cloneShockRingMeshOrFallback("F09_OrbitalPlus18", ringContainer, 2.05, elemPalette.primary)
			local rB: BasePart? = nil
			if qual == "Eleve" then
				rB = cloneShockRingMeshOrFallback("F09_OrbitalMinus18", ringContainer, 1.72, elemPalette.core)
			end
			table.insert(orbitals, {
				anchorPart = anchorPart,
				ringA = rA,
				ringB = rB,
				angle = 0,
				baseScaleA = rA.Size,
				baseScaleB = if rB then rB.Size else nil,
			})
		end
	end

	-- Rotation fluide des anneaux orbitaux ±18° à +4.2 / -3.6 rad/s
	local closing = false
	local orbitalConn: RBXScriptConnection? = nil
	if #orbitals > 0 then
		orbitalConn = trove:Connect(RunService.RenderStepped, function(dt: number)
			if closing then
				return
			end
			for _, orb in ipairs(orbitals) do
				if orb.anchorPart.Parent then
					orb.angle += dt
					local centerPos = orb.anchorPart.Position + Vector3.new(0, 1.45, 0)
					orb.ringA.CFrame = CFrame.new(centerPos) * CFrame.Angles(math.rad(18), orb.angle * 4.2, 0)
					if orb.ringB then
						orb.ringB.CFrame = CFrame.new(centerPos) * CFrame.Angles(math.rad(-18), -orb.angle * 3.6, 0)
					end
				end
			end
		end)
	end

	task.delay(0.35, function()
		if centerAnchor.Parent == nil then
			return
		end
		for _, em in ipairs(plantEmitters) do
			em.Enabled = true
		end
	end)

	-- Phase 4 : Fin propre (3.75 -> 4.00+ s) : coupure + contraction 0.25 s + micro-flash clôture 0.14 s
	task.delay(3.75, function()
		closing = true
		if orbitalConn and orbitalConn.Connected then
			orbitalConn:Disconnect()
		end
		for _, em in ipairs(plantEmitters) do
			em.Enabled = false
		end
		for _, orb in ipairs(orbitals) do
			TweenService:Create(orb.ringA, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = Vector3.new(0.25, 0.08, 0.25),
				Transparency = 1,
			}):Play()
			if orb.ringB then
				TweenService:Create(orb.ringB, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(0.25, 0.08, 0.25),
					Transparency = 1,
				}):Play()
			end
		end
	end)

	task.delay(4.00, function()
		if centerAnchor.Parent == nil then
			return
		end
		for _, orb in ipairs(orbitals) do
			if orb.anchorPart.Parent then
				local flash = createAnchorPart(
					centerAnchor,
					CFrame.new(orb.anchorPart.Position + Vector3.new(0, 1.45, 0)),
					"F09_CloseFlash"
				)
				flash.Shape = Enum.PartType.Ball
				flash.Material = Enum.Material.Neon
				flash.Color = Color3.fromRGB(255, 248, 190)
				flash.Size = Vector3.new(0.35, 0.35, 0.35)
				flash.Transparency = 0.35
				TweenService:Create(flash, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(1.15, 1.15, 1.15),
					Transparency = 1,
				}):Play()
			end
		end
	end)

	task.delay(4.22, function()
		trove:Destroy()
	end)

	return trove
end

return F06_10_WorldVFXProto
