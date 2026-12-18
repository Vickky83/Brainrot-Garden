--!strict
--[[
	F06_10_LabAndWeatherProto.luau
	============================================================================
	PROTOTYPE AUTONOME ISOLÉ (NON COUPLÉ À src/) — Familles F08 et F10
	Couvre :
	  • F08 : Labo 3D (Vue Éclatée 0.06 s tremble + Back.Out + 6 pilules projetées,
	          Greffe VFXMesh_ShockRing + colliers ADN double-ton GraftBridge_*,
	          Réassemblage cascade 0.04 s + pulse GraftBridge_*, Naissance hybride
	          + LabFusion monde avec VFXMesh_DNAHelix, TR_BeamTexture,
	          FB_ShockRingCartoon_4x4, SP_PrismaticGlint & FB_JuiceOverdrive_4x4).
	          RÈGLE MOTEUR STRICTE : 0 ParticleEmitter dans ViewportFrame !
	  • F10 : Météo, Ambiance, 4 Catégories & Frutiger Aero :
	          Remplace Texture = "" sur les 10 météos exactes (6 locales +
	          4 globales), bulles glossy translucides dans la bande visible
	          Y = 6..18 (ancre Y = +12.5, jamais hors-écran à +20), clamp strict
	          double-météo <= 34/s (Élevé) / <= 15/s (Léger), Metalness = 0
	          verrouillé sur les 4 MaterialVariant (y compris Cyberpunk 0.72),
	          et catEm.Enabled = false en mode Léger.
	============================================================================
]]

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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
	Clean: (self: ProtoTrove) -> (),
	Destroy: (self: ProtoTrove) -> (),
}

local function newProtoTrove(): ProtoTrove
	local items: { CleanupItem } = {}
	local troveObj = {} :: any

	function troveObj.Add(_self: any, item: any): any
		local t = typeof(item)
		if t == "RBXScriptConnection" then
			table.insert(items, { kind = "Connection", target = item })
		elseif t == "Instance" then
			table.insert(items, { kind = "Instance", target = item })
		elseif t == "function" then
			table.insert(items, { kind = "Function", target = item })
		elseif t == "table" and type(item.Destroy) == "function" then
			table.insert(items, { kind = "Trove", target = item })
		end
		return item
	end

	function troveObj.Connect(_self: any, signal: RBXScriptSignal, fn: (...any) -> ()): RBXScriptConnection
		local conn = signal:Connect(fn)
		table.insert(items, { kind = "Connection", target = conn })
		return conn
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

-- Chemins strictement vérifiés dans TEXTURES_MANIFEST.json (uniquement pour LabFusion monde & Météo F10)
local WORLD_TEXTURE_PATHS = {
	SP_FrutigerBubble_Prism = "docs/preparation_vfx_beau/textures/finales/sprites/SP_FrutigerBubble_Prism.png",
	SP_FrutigerBubble_White = "docs/preparation_vfx_beau/textures/finales/sprites/SP_FrutigerBubble_White.png",
	FB_FrutigerBubbles_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_FrutigerBubbles_4x4.png",
	FB_FrutigerBubbles_White_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_FrutigerBubbles_White_4x4.png",
	SP_WaterDroplet_Clean = "docs/preparation_vfx_beau/textures/finales/sprites/SP_WaterDroplet_Clean.png",
	SP_WaterDroplet_White = "docs/preparation_vfx_beau/textures/finales/sprites/SP_WaterDroplet_White.png",
	SP_PrismaticGlint = "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint.png",
	SP_PrismaticGlint_White = "docs/preparation_vfx_beau/textures/finales/sprites/SP_PrismaticGlint_White.png",
	SP_CrystalFacet_Prism = "docs/preparation_vfx_beau/textures/finales/sprites/SP_CrystalFacet_Prism.png",
	FB_IceCristalShatter_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_IceCristalShatter_4x4.png",
	FB_MagnetGlitchArc_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_MagnetGlitchArc_4x4.png",
	FB_PeaPop_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_PeaPop_4x4.png",
	FB_ShockRingCartoon_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_ShockRingCartoon_4x4.png",
	FB_JuiceOverdrive_4x4 = "docs/preparation_vfx_beau/textures/finales/flipbooks/FB_JuiceOverdrive_4x4.png",
	TR_BeamTexture = "docs/preparation_vfx_beau/textures/finales/trails/TR_BeamTexture.png",
}

local CULL_DISTANCE_STUDS = 90
local MAX_CONCURRENT_VFX: { [QualityMode]: number } = {
	Eleve = 120,
	Leger = 60,
}
local activeWorldAnchors: { Instance } = {}

local function isWithinCullDistance(worldPos: Vector3): boolean
	local cam = Workspace.CurrentCamera
	if not cam then
		return true
	end
	return (cam.CFrame.Position - worldPos).Magnitude <= CULL_DISTANCE_STUDS
end

local function tryAcquireWorldVFXSlot(qual: QualityMode): boolean
	for i = #activeWorldAnchors, 1, -1 do
		if activeWorldAnchors[i].Parent == nil then
			table.remove(activeWorldAnchors, i)
		end
	end
	return #activeWorldAnchors < MAX_CONCURRENT_VFX[qual]
end

local function getMeshTemplate(meshName: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local meshes = if assets then assets:FindFirstChild("VFXMeshes") else nil
	local tpl = if meshes then meshes:FindFirstChild(meshName) else nil
	if tpl and tpl:IsA("BasePart") then
		return tpl
	end
	return nil
end

local F06_10_LabAndWeatherProto = {}

-- ============================================================================
-- FAMILLE F08 — LABO 3D (0 PARTICLEEMITTER DANS VIEWPORTFRAME)
-- ============================================================================
local ORGAN_ORDER = { "Base", "Stem", "Core", "Limbs", "Head", "Hat" }

local EXPLODED_OFFSETS: { [string]: Vector3 } = {
	Base = Vector3.new(0, -1.35, 0),
	Stem = Vector3.new(0, -0.35, 0),
	Core = Vector3.new(0, 0.35, 0),
	Limbs = Vector3.new(1.55, 0.35, 0),
	Head = Vector3.new(0, 1.45, 0),
	Hat = Vector3.new(0, 2.35, 0),
}

export type LabSessionHandle = {
	PlayExplodedView: (self: LabSessionHandle, pills: { [string]: GuiObject }?) -> (),
	PlayGraftSequence: (self: LabSessionHandle, organName: string, rarityColor: Color3) -> (),
	PlayCascadeReassemble: (self: LabSessionHandle) -> (),
	PlayHybridBirth: (self: LabSessionHandle, worldLabModel: Model?, isSecret: boolean) -> (),
	Destroy: (self: LabSessionHandle) -> (),
}

local function getOrganPivot(organInst: Instance): CFrame?
	if organInst:IsA("BasePart") then
		return organInst.CFrame
	elseif organInst:IsA("Model") then
		return organInst:GetPivot()
	end
	return nil
end

local function tweenOrganPivot(organInst: Instance, targetCF: CFrame, info: TweenInfo, trove: ProtoTrove)
	if organInst:IsA("BasePart") then
		TweenService:Create(organInst, info, { CFrame = targetCF }):Play()
	elseif organInst:IsA("Model") then
		local startCF = organInst:GetPivot()
		local elapsed = 0
		local dur = math.max(0.01, info.Time)
		local conn: RBXScriptConnection? = nil
		conn = trove:Connect(RunService.RenderStepped, function(dt: number)
			if organInst.Parent == nil then
				if conn and conn.Connected then
					conn:Disconnect()
				end
				return
			end
			elapsed += dt
			local alpha = math.clamp(elapsed / dur, 0, 1)
			local eased = TweenService:GetValue(alpha, info.EasingStyle, info.EasingDirection)
			organInst:PivotTo(startCF:Lerp(targetCF, eased))
			if alpha >= 1 and conn and conn.Connected then
				conn:Disconnect()
			end
		end)
	end
end

local function pulseGraftBridges(plantModel: Model, accentColor: Color3)
	for _, desc in ipairs(plantModel:GetDescendants()) do
		if desc:IsA("BasePart") and string.sub(desc.Name, 1, 12) == "GraftBridge_" then
			local origColor = desc.Color
			local origMat = desc.Material
			desc.Material = Enum.Material.Neon
			desc.Color = Color3.fromRGB(39, 215, 255)
			task.delay(0.11, function()
				if desc.Parent then
					desc.Color = accentColor
				end
			end)
			task.delay(0.26, function()
				if desc.Parent then
					desc.Color = origColor
					desc.Material = origMat
				end
			end)
		end
	end
end

function F06_10_LabAndWeatherProto.CreateLabPreviewController(
	viewportFrame: ViewportFrame,
	plantModel: Model,
	candidate: CandidateMode?,
	quality: QualityMode?
): LabSessionHandle
	local mode: CandidateMode = candidate or "AgentB"
	local qual: QualityMode = quality or "Eleve"
	local trove = newProtoTrove()

	-- Purge défensive stricte : 0 ParticleEmitter dans ViewportFrame
	for _, desc in ipairs(viewportFrame:GetDescendants()) do
		if desc:IsA("ParticleEmitter") then
			desc:Destroy()
		end
	end

	local worldModel = viewportFrame:FindFirstChildOfClass("WorldModel")
	if not worldModel then
		local wm = Instance.new("WorldModel")
		wm.Name = "LabWorldModel"
		wm.Parent = viewportFrame
		worldModel = wm
	end

	-- Mémorisation des pivots initiaux des 6 organes (BasePart ou Model)
	local baseCFrames: { [string]: CFrame } = {}
	for _, organName in ipairs(ORGAN_ORDER) do
		local organInst = plantModel:FindFirstChild("Organ_" .. organName, true)
		if organInst then
			local cf = getOrganPivot(organInst)
			if cf then
				baseCFrames[organName] = cf
			end
		end
	end

	local handle = {} :: any

	-- 1. Vue éclatée : micro-tremble 0.06 s + Back.Out + apparition des 6 pilules projetées ExplodedLabel_*
	function handle:PlayExplodedView(pills: { [string]: GuiObject }?)
		for index, organName in ipairs(ORGAN_ORDER) do
			local organInst = plantModel:FindFirstChild("Organ_" .. organName, true)
			local originCF = baseCFrames[organName]
			if organInst and originCF then
				tweenOrganPivot(
					organInst,
					originCF * CFrame.new(0.055, 0, -0.055),
					TweenInfo.new(0.06, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					trove
				)
				task.delay(0.06, function()
					if organInst.Parent then
						local offset = EXPLODED_OFFSETS[organName] or Vector3.zero
						local spreadScale = if mode == "AgentB" then 1.15 else 1.0
						tweenOrganPivot(
							organInst,
							originCF * CFrame.new(offset * spreadScale),
							TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							trove
						)
					end
				end)
			end

			if pills and pills[organName] then
				local pill = pills[organName]
				local uiScale = pill:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
				uiScale.Parent = pill
				uiScale.Scale = 0.62
				pill.Visible = true
				task.delay((index - 1) * 0.032, function()
					if pill.Parent then
						TweenService:Create(
							uiScale,
							TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Scale = 1.0 }
						):Play()
					end
				end)
			end
		end
	end

	-- 2. Séquence de greffe : clone VFXMesh_ShockRing 3D + squash éjection/entrée + colliers GraftBridge_*
	function handle:PlayGraftSequence(organName: string, rarityColor: Color3)
		local organInst = plantModel:FindFirstChild("Organ_" .. organName, true)
		if not organInst or not worldModel then
			return
		end
		local organPivot = getOrganPivot(organInst)
		if not organPivot then
			return
		end

		-- Anneau évidé VFXMesh_ShockRing (0 ParticleEmitter dans ViewportFrame)
		local ringTpl = getMeshTemplate("VFXMesh_ShockRing")
		local socketRing: BasePart
		if ringTpl then
			socketRing = ringTpl:Clone()
		else
			local fallback = Instance.new("Part")
			fallback.Shape = Enum.PartType.Cylinder
			socketRing = fallback
		end
		socketRing.Name = "F08_SocketRing3D"
		socketRing.Size = if ringTpl then Vector3.new(0.9, 0.10, 0.9) else Vector3.new(0.08, 0.9, 0.9)
		socketRing.CFrame = if ringTpl then organPivot else organPivot * CFrame.Angles(0, 0, math.rad(90))
		socketRing.Material = Enum.Material.Neon
		socketRing.Color = rarityColor
		socketRing.Transparency = 0.20
		socketRing.Anchored = true
		socketRing.CanCollide = false
		socketRing.Parent = worldModel
		Debris:AddItem(socketRing, 0.55)

		TweenService:Create(socketRing, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = if ringTpl then Vector3.new(2.8, 0.10, 2.8) else Vector3.new(0.08, 2.8, 2.8),
			Transparency = 1,
		}):Play()

		-- Collier ADN double-ton sur GraftBridge_<Organ>
		local bridge = plantModel:FindFirstChild("GraftBridge_" .. organName, true)
		if bridge and bridge:IsA("BasePart") then
			local oldColor = bridge.Color
			local oldMat = bridge.Material
			bridge.Material = Enum.Material.Neon
			bridge.Color = Color3.fromRGB(39, 215, 255)
			task.delay(0.11, function()
				if bridge.Parent then
					bridge.Color = rarityColor
				end
			end)
			task.delay(0.26, function()
				if bridge.Parent then
					bridge.Color = oldColor
					bridge.Material = oldMat
				end
			end)
		end

		-- Squash-pop 3D compatible BasePart et Model multi-parts
		if organInst:IsA("BasePart") then
			local targetSize = organInst.Size
			organInst.Size = targetSize * Vector3.new(0.75, 1.28, 0.75)
			TweenService:Create(
				organInst,
				TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Size = targetSize }
			):Play()
		elseif organInst:IsA("Model") then
			local baseScale = organInst:GetScale()
			organInst:ScaleTo(baseScale * 1.18)
			task.delay(0.12, function()
				if organInst.Parent then
					organInst:ScaleTo(baseScale)
				end
			end)
		end
	end

	-- 3. Réassemblage en cascade (0.04 s entre organes) + pulse de soudure GraftBridge_*
	function handle:PlayCascadeReassemble()
		for index, organName in ipairs(ORGAN_ORDER) do
			local organInst = plantModel:FindFirstChild("Organ_" .. organName, true)
			local originCF = baseCFrames[organName]
			if organInst and originCF then
				task.delay((index - 1) * 0.04, function()
					if organInst.Parent then
						tweenOrganPivot(
							organInst,
							originCF,
							TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							trove
						)
					end
				end)
			end
		end
		-- Déclenche la soudure ADN GraftBridge_* à la fin de la cascade
		task.delay((#ORGAN_ORDER - 1) * 0.04 + 0.24, function()
			if plantModel.Parent then
				pulseGraftBridges(plantModel, Color3.fromRGB(255, 216, 86))
			end
		end)
	end

	-- 4. Naissance hybride (0 ParticleEmitter en ViewportFrame) + LabFusion monde complet
	function handle:PlayHybridBirth(worldLabModel: Model?, isSecret: boolean)
		if not worldModel then
			return
		end
		local center = plantModel:GetPivot().Position
		local ringTpl = getMeshTemplate("VFXMesh_ShockRing")
		local shardTpl = getMeshTemplate("VFXMesh_ImpactBurst")

		-- Triple anneau ADN évidé 3D dans ViewportFrame
		for ringIdx = 1, 3 do
			local dnaRing: BasePart
			if ringTpl then
				dnaRing = ringTpl:Clone()
				dnaRing.Size = Vector3.new(0.8 + ringIdx * 0.55, 0.08, 0.8 + ringIdx * 0.55)
				dnaRing.CFrame = CFrame.new(center) * CFrame.Angles(math.rad(ringIdx * 18), math.rad(ringIdx * 42), 0)
			else
				local fallback = Instance.new("Part")
				fallback.Shape = Enum.PartType.Cylinder
				fallback.Size = Vector3.new(0.06, 0.8 + ringIdx * 0.55, 0.8 + ringIdx * 0.55)
				fallback.CFrame = CFrame.new(center)
					* CFrame.Angles(math.rad(ringIdx * 28), math.rad(ringIdx * 45), math.rad(90))
				dnaRing = fallback
			end
			dnaRing.Name = "F08_DNARing3D_" .. tostring(ringIdx)
			dnaRing.Material = Enum.Material.Neon
			dnaRing.Color = if isSecret then Color3.fromRGB(255, 206, 72) else Color3.fromRGB(98, 255, 168)
			dnaRing.Transparency = 0.25
			dnaRing.Anchored = true
			dnaRing.CanCollide = false
			dnaRing.Parent = worldModel
			Debris:AddItem(dnaRing, 0.85)

			TweenService:Create(dnaRing, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = if ringTpl
					then Vector3.new(3.6 + ringIdx * 0.7, 0.08, 3.6 + ringIdx * 0.7)
					else Vector3.new(0.06, 3.6 + ringIdx * 0.7, 3.6 + ringIdx * 0.7),
				Transparency = 1,
			}):Play()
		end

		-- Éclats étoilés 3D VFXMesh_ImpactBurst (12 Eleve / 6 Leger en AgentB)
		local shardCount = if qual == "Eleve" then (if mode == "AgentB" then 12 else 8) else 6
		for i = 1, shardCount do
			local angle = (i / shardCount) * math.pi * 2
			local shard: BasePart = if shardTpl then shardTpl:Clone() else Instance.new("Part")
			shard.Name = "F08_StarShard3D_" .. tostring(i)
			shard.Size = Vector3.new(0.24, 0.24, 0.24)
			shard.CFrame = CFrame.new(center + Vector3.new(math.cos(angle) * 2.2, 0.4, math.sin(angle) * 2.2))
				* CFrame.Angles(angle, angle * 0.5, 0)
			shard.Material = Enum.Material.Neon
			shard.Color = if isSecret then Color3.fromRGB(255, 214, 72) else Color3.fromRGB(72, 232, 255)
			shard.Anchored = true
			shard.CanCollide = false
			shard.Parent = worldModel
			Debris:AddItem(shard, 0.65)

			TweenService:Create(shard, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				CFrame = CFrame.new(center) * CFrame.Angles(angle + math.pi, 0, angle),
				Size = Vector3.new(0.02, 0.02, 0.02),
				Transparency = 1,
			}):Play()
		end

		pulseGraftBridges(plantModel, if isSecret then Color3.fromRGB(255, 214, 72) else Color3.fromRGB(39, 215, 255))

		-- Effet monde LabFusion dans Workspace (90 st culled, seul endroit autorisé pour ParticleEmitter)
		if
			worldLabModel
			and worldLabModel:IsDescendantOf(Workspace)
			and isWithinCullDistance(worldLabModel:GetPivot().Position)
			and tryAcquireWorldVFXSlot(qual)
		then
			local labPivot = worldLabModel:GetPivot()
			local fusionAnchor = Instance.new("Part")
			fusionAnchor.Name = "F08_WorldLabFusionVFX"
			fusionAnchor.Size = Vector3.new(0.2, 0.2, 0.2)
			fusionAnchor.CFrame = labPivot * CFrame.new(0, 2.2, 0)
			fusionAnchor.Anchored = true
			fusionAnchor.CanCollide = false
			fusionAnchor.Transparency = 1
			fusionAnchor.Parent = Workspace
			table.insert(activeWorldAnchors, fusionAnchor)
			Debris:AddItem(fusionAnchor, 1.4)

			local att = Instance.new("Attachment")
			att.Parent = fusionAnchor

			-- Clone VFXMesh_DNAHelix rotatif
			local helixTpl = getMeshTemplate("VFXMesh_DNAHelix")
			if helixTpl then
				local helix = helixTpl:Clone()
				helix.Name = "F08_WorldDNAHelix"
				helix.CFrame = labPivot * CFrame.new(0, 1.8, 0)
				helix.Material = Enum.Material.Neon
				helix.Color = if isSecret then Color3.fromRGB(255, 212, 64) else Color3.fromRGB(39, 215, 255)
				helix.Transparency = 0.25
				helix.Anchored = true
				helix.CanCollide = false
				helix.Parent = fusionAnchor
				TweenService:Create(
					helix,
					TweenInfo.new(if isSecret then 1.05 else 0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						CFrame = labPivot * CFrame.new(0, 5.2, 0) * CFrame.Angles(0, math.pi * 3, 0),
						Transparency = 1,
					}
				):Play()
			end

			-- Faisceau vertical TR_BeamTexture (Eleve uniquement)
			if qual == "Eleve" then
				local attTop = Instance.new("Attachment")
				attTop.Position = Vector3.new(0, 9.0, 0)
				attTop.Parent = fusionAnchor
				local beam = Instance.new("Beam")
				beam.Attachment0 = att
				beam.Attachment1 = attTop
				beam.Texture = WORLD_TEXTURE_PATHS.TR_BeamTexture
				beam.TextureMode = Enum.TextureMode.Wrap
				beam.TextureSpeed = 2.2
				beam.Width0 = 1.6
				beam.Width1 = 0.9
				beam.FaceCamera = true
				beam.LightEmission = 0.88
				beam.Color = ColorSequence.new(
					if isSecret then Color3.fromRGB(255, 212, 64) else Color3.fromRGB(39, 215, 255),
					Color3.fromRGB(255, 58, 168)
				)
				beam.Transparency = NumberSequence.new(0.28, 1)
				beam.Parent = fusionAnchor
			end

			local ringBurst = Instance.new("ParticleEmitter")
			ringBurst.Texture = WORLD_TEXTURE_PATHS.FB_ShockRingCartoon_4x4
			ringBurst.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			ringBurst.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			ringBurst.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
			ringBurst.Color =
				ColorSequence.new(if isSecret then Color3.fromRGB(255, 212, 64) else Color3.fromRGB(84, 244, 188))
			ringBurst.Size = NumberSequence.new(1.5, if qual == "Eleve" then 5.2 else 4.68)
			ringBurst.Transparency = NumberSequence.new(0.2, 1)
			ringBurst.Lifetime = NumberRange.new(0.35, 0.45)
			ringBurst.Rate = 0
			ringBurst.Parent = att
			ringBurst:Emit(1)

			local glintBurst = Instance.new("ParticleEmitter")
			glintBurst.Texture = if isSecret
				then WORLD_TEXTURE_PATHS.FB_JuiceOverdrive_4x4
				else WORLD_TEXTURE_PATHS.SP_PrismaticGlint
			if isSecret then
				glintBurst.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
				glintBurst.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
			end
			glintBurst.Color = ColorSequence.new(
				if isSecret then Color3.fromRGB(255, 212, 64) else Color3.fromRGB(39, 215, 255),
				Color3.fromRGB(255, 58, 168)
			)
			glintBurst.Size = NumberSequence.new(if isSecret then 0.72 else 0.48, 0.06)
			glintBurst.Transparency = NumberSequence.new(0.15, 1)
			glintBurst.Lifetime = NumberRange.new(0.35, 0.58)
			glintBurst.Speed = NumberRange.new(4, 9)
			glintBurst.LightEmission = 0.88
			glintBurst.Rate = 0
			glintBurst.Parent = att
			glintBurst:Emit(if qual == "Eleve" then (if isSecret then 6 else 8) else 3)
		end
	end

	function handle:Destroy()
		trove:Destroy()
	end

	return handle :: LabSessionHandle
end

-- ============================================================================
-- FAMILLE F10 — 10 MÉTÉOS + 4 CATÉGORIES + FRUTIGER AERO (MÉTÉO TEXTURÉE)
-- ============================================================================
export type WeatherVisualSpec = {
	Id: string,
	Scope: "Local" | "Global",
	Kind: "Rain" | "Gold" | "Mist" | "Wind" | "Sun" | "Glitch",
	PrimaryTexture: string,
	SecondaryBubbleTexture: string?,
	Color: Color3,
	AccentColor: Color3,
	LightEmission: number,
	AtmosphereDensity: number,
	RateEleve: number,
	RateLeger: number,
	Squash: number,
	LightningPeriodS: number?,
}

local WEATHER_SPECS: { [string]: WeatherVisualSpec } = {
	PluieFrutigerAero = {
		Id = "PluieFrutigerAero",
		Scope = "Local",
		Kind = "Rain",
		PrimaryTexture = WORLD_TEXTURE_PATHS.SP_WaterDroplet_Clean,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_FrutigerBubble_Prism,
		Color = Color3.fromRGB(65, 215, 255),
		AccentColor = Color3.fromRGB(255, 255, 255),
		LightEmission = 0.35,
		AtmosphereDensity = 0.36,
		RateEleve = 28,
		RateLeger = 12,
		Squash = -0.30,
	},
	PluieOrbes = {
		Id = "PluieOrbes",
		Scope = "Local",
		Kind = "Gold",
		PrimaryTexture = WORLD_TEXTURE_PATHS.SP_PrismaticGlint_White,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_FrutigerBubble_White,
		Color = Color3.fromRGB(255, 212, 58),
		AccentColor = Color3.fromRGB(255, 242, 178),
		LightEmission = 0.70,
		AtmosphereDensity = 0.28,
		RateEleve = 18,
		RateLeger = 8,
		Squash = 0,
	},
	BrouillardViolet = {
		Id = "BrouillardViolet",
		Scope = "Local",
		Kind = "Mist",
		PrimaryTexture = WORLD_TEXTURE_PATHS.FB_FrutigerBubbles_White_4x4,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_PrismaticGlint_White,
		Color = Color3.fromRGB(175, 95, 255),
		AccentColor = Color3.fromRGB(216, 180, 255),
		LightEmission = 0.45,
		AtmosphereDensity = 0.24,
		RateEleve = 10,
		RateLeger = 4,
		Squash = 0,
	},
	SprintZombie = {
		Id = "SprintZombie",
		Scope = "Local",
		Kind = "Wind",
		PrimaryTexture = WORLD_TEXTURE_PATHS.FB_MagnetGlitchArc_4x4,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_WaterDroplet_White,
		Color = Color3.fromRGB(255, 95, 72),
		AccentColor = Color3.fromRGB(255, 209, 153),
		LightEmission = 0.55,
		AtmosphereDensity = 0.44,
		RateEleve = 16,
		RateLeger = 7,
		Squash = -0.22,
	},
	BoostSolaire = {
		Id = "BoostSolaire",
		Scope = "Local",
		Kind = "Sun",
		PrimaryTexture = WORLD_TEXTURE_PATHS.SP_PrismaticGlint,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_FrutigerBubble_Prism,
		Color = Color3.fromRGB(255, 195, 65),
		AccentColor = Color3.fromRGB(255, 248, 220),
		LightEmission = 0.72,
		AtmosphereDensity = 0.25,
		RateEleve = 14,
		RateLeger = 6,
		Squash = 0,
	},
	BrainrotOverdrive = {
		Id = "BrainrotOverdrive",
		Scope = "Local",
		Kind = "Glitch",
		PrimaryTexture = WORLD_TEXTURE_PATHS.FB_MagnetGlitchArc_4x4,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.FB_PeaPop_4x4,
		Color = Color3.fromRGB(235, 65, 255),
		AccentColor = Color3.fromRGB(90, 255, 80),
		LightEmission = 0.85,
		AtmosphereDensity = 0.48,
		RateEleve = 18,
		RateLeger = 8,
		Squash = 0,
	},
	OrageCyberpunk = {
		Id = "OrageCyberpunk",
		Scope = "Global",
		Kind = "Glitch",
		PrimaryTexture = WORLD_TEXTURE_PATHS.FB_MagnetGlitchArc_4x4,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_WaterDroplet_White,
		Color = Color3.fromRGB(255, 65, 165),
		AccentColor = Color3.fromRGB(0, 240, 255),
		LightEmission = 0.88,
		AtmosphereDensity = 0.45,
		RateEleve = 20,
		RateLeger = 9,
		Squash = -0.15,
		LightningPeriodS = 3.8,
	},
	EclipseBrainrot = {
		Id = "EclipseBrainrot",
		Scope = "Global",
		Kind = "Mist",
		PrimaryTexture = WORLD_TEXTURE_PATHS.FB_FrutigerBubbles_White_4x4,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.SP_PrismaticGlint_White,
		Color = Color3.fromRGB(205, 75, 255),
		AccentColor = Color3.fromRGB(58, 28, 90),
		LightEmission = 0.50,
		AtmosphereDensity = 0.26,
		RateEleve = 12,
		RateLeger = 5,
		Squash = 0,
	},
	PluieCristal = {
		Id = "PluieCristal",
		Scope = "Global",
		Kind = "Rain",
		PrimaryTexture = WORLD_TEXTURE_PATHS.SP_CrystalFacet_Prism,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.FB_IceCristalShatter_4x4,
		Color = Color3.fromRGB(145, 235, 255),
		AccentColor = Color3.fromRGB(255, 255, 255),
		LightEmission = 0.72,
		AtmosphereDensity = 0.34,
		RateEleve = 24,
		RateLeger = 10,
		Squash = -0.25,
	},
	SoleilFrutiger = {
		Id = "SoleilFrutiger",
		Scope = "Global",
		Kind = "Sun",
		PrimaryTexture = WORLD_TEXTURE_PATHS.SP_FrutigerBubble_Prism,
		SecondaryBubbleTexture = WORLD_TEXTURE_PATHS.FB_FrutigerBubbles_4x4,
		Color = Color3.fromRGB(65, 210, 255),
		AccentColor = Color3.fromRGB(136, 255, 179),
		LightEmission = 0.62,
		AtmosphereDensity = 0.28,
		RateEleve = 16,
		RateLeger = 7,
		Squash = 0,
	},
}

-- 4 Catégories esthétiques avec maintien strict du mat-velouté (roughness 0.72..0.92, Metalness = 0)
export type CategoryProfile = {
	Id: string,
	MaterialVariant: string,
	BaseMaterial: Enum.Material,
	Roughness: number,
	MetalnessLock: number,
	Color: Color3,
	AccentTexture: string,
	RateEleve: number,
}

local CATEGORY_PROFILES: { [string]: CategoryProfile } = {
	BrainrotCore = {
		Id = "BrainrotCore",
		MaterialVariant = "BG_BrainrotCore",
		BaseMaterial = Enum.Material.SmoothPlastic,
		Roughness = 0.82,
		MetalnessLock = 0,
		Color = Color3.fromRGB(90, 255, 80),
		AccentTexture = WORLD_TEXTURE_PATHS.FB_PeaPop_4x4,
		RateEleve = 1.6,
	},
	FrutigerAero = {
		Id = "FrutigerAero",
		MaterialVariant = "BG_FrutigerAero",
		BaseMaterial = Enum.Material.Plastic,
		Roughness = 0.78,
		MetalnessLock = 0,
		Color = Color3.fromRGB(98, 232, 122),
		AccentTexture = WORLD_TEXTURE_PATHS.SP_FrutigerBubble_Prism,
		RateEleve = 2.0,
	},
	Cyberpunk = {
		Id = "Cyberpunk",
		MaterialVariant = "BG_Cyberpunk",
		BaseMaterial = Enum.Material.Metal,
		Roughness = 0.72,
		MetalnessLock = 0,
		Color = Color3.fromRGB(0, 240, 255),
		AccentTexture = WORLD_TEXTURE_PATHS.FB_MagnetGlitchArc_4x4,
		RateEleve = 1.8,
	},
	Cristal = {
		Id = "Cristal",
		MaterialVariant = "BG_Cristal",
		BaseMaterial = Enum.Material.Ice,
		Roughness = 0.74,
		MetalnessLock = 0,
		Color = Color3.fromRGB(255, 255, 255),
		AccentTexture = WORLD_TEXTURE_PATHS.SP_CrystalFacet_Prism,
		RateEleve = 1.6,
	},
}

local function applyFlipbookIf4x4(emitter: ParticleEmitter, texPath: string)
	if string.find(texPath, "_4x4", 1, true) then
		emitter.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		emitter.FlipbookFramerate = 18
	end
end

-- Applique une météo F10 complète (clamp <= 34/s Eleve / <= 15/s Leger, Metalness = 0, catEm off en Leger)
function F06_10_LabAndWeatherProto.ApplyWeatherStage(
	plotCenter: CFrame,
	weatherId: string,
	categoryId: string?,
	hasGlobalOverlap: boolean,
	candidate: CandidateMode?,
	quality: QualityMode?
): ProtoTrove
	local mode: CandidateMode = candidate or "AgentB"
	local qual: QualityMode = quality or "Eleve"
	local spec = WEATHER_SPECS[weatherId] or WEATHER_SPECS.PluieFrutigerAero
	local trove = newProtoTrove()
	if not isWithinCullDistance(plotCenter.Position) or not tryAcquireWorldVFXSlot(qual) then
		return trove
	end

	-- Montée Atmosphere douce (0.55 s) avec restauration propre
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		local prevDensity = atmosphere.Density
		TweenService:Create(
			atmosphere,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Density = spec.AtmosphereDensity }
		):Play()
		trove:Add(function()
			if atmosphere.Parent then
				TweenService:Create(
					atmosphere,
					TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Density = prevDensity }
				):Play()
			end
		end)
	end

	-- Ancrage ciel conforme (46×1×46 à +20 Y)
	local skyAnchor = Instance.new("Part")
	skyAnchor.Name = "F10_WeatherSkyAnchor_" .. spec.Id
	skyAnchor.Size = Vector3.new(46, 1, 46)
	skyAnchor.CFrame = plotCenter * CFrame.new(0, 20, 0)
	skyAnchor.Anchored = true
	skyAnchor.CanCollide = false
	skyAnchor.CanQuery = false
	skyAnchor.Transparency = 1
	skyAnchor.Parent = Workspace
	table.insert(activeWorldAnchors, skyAnchor)
	trove:Add(skyAnchor)

	-- Plafond combiné strict (<= 34/s Eleve, <= 15/s Leger, même en double météo Locale+Globale)
	local overlapScale = if hasGlobalOverlap then 0.65 else 1.0
	local maxPlotRate = if qual == "Eleve" then 34 else 15
	local rawPrimaryRate = (if qual == "Eleve" then spec.RateEleve else spec.RateLeger) * overlapScale
	local hasBubbleLayer = (mode == "AgentB" and spec.SecondaryBubbleTexture ~= nil)
	local rawBubbleRate = if hasBubbleLayer then (if qual == "Eleve" then 6 else 2.5) * overlapScale else 0
	local totalRaw = rawPrimaryRate + rawBubbleRate
	local clampScale = if totalRaw > maxPlotRate then (maxPlotRate / totalRaw) else 1.0

	local primary = Instance.new("ParticleEmitter")
	primary.Name = "F10_Primary_" .. spec.Kind
	primary.Texture = spec.PrimaryTexture
	applyFlipbookIf4x4(primary, spec.PrimaryTexture)
	primary.Color = ColorSequence.new(spec.Color, spec.AccentColor)
	primary.LightEmission = spec.LightEmission
	primary.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.38),
		NumberSequenceKeypoint.new(0.55, 0.56),
		NumberSequenceKeypoint.new(1, 0.90),
	})
	primary.Squash = NumberSequence.new(spec.Squash)
	primary.Lifetime = NumberRange.new(0.85, 1.45)
	primary.Speed = if spec.Kind == "Rain" then NumberRange.new(26, 34) else NumberRange.new(3, 8)
	primary.EmissionDirection = Enum.NormalId.Bottom
	primary.Rate = rawPrimaryRate * clampScale
	primary.Parent = skyAnchor

	-- Couche secondaire Agent B : bulles Frutiger Aero glossy translucides dans la bande Y = 6..18 (ancre Y = +12.5)
	local bubbleLayer: ParticleEmitter? = nil
	if hasBubbleLayer and spec.SecondaryBubbleTexture then
		local bubbleBandAnchor = Instance.new("Part")
		bubbleBandAnchor.Name = "F10_FrutigerBubbleBand_" .. spec.Id
		bubbleBandAnchor.Size = Vector3.new(42, 4, 42)
		bubbleBandAnchor.CFrame = plotCenter * CFrame.new(0, 12.5, 0)
		bubbleBandAnchor.Anchored = true
		bubbleBandAnchor.CanCollide = false
		bubbleBandAnchor.CanQuery = false
		bubbleBandAnchor.Transparency = 1
		bubbleBandAnchor.Parent = Workspace
		table.insert(activeWorldAnchors, bubbleBandAnchor)
		trove:Add(bubbleBandAnchor)

		local bl = Instance.new("ParticleEmitter")
		bl.Name = "F10_FrutigerBubbleLayer"
		bl.Texture = spec.SecondaryBubbleTexture
		applyFlipbookIf4x4(bl, spec.SecondaryBubbleTexture)
		bl.Color = ColorSequence.new(spec.AccentColor, spec.Color)
		bl.LightEmission = 0.55
		bl.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.40),
			NumberSequenceKeypoint.new(0.7, 0.68),
			NumberSequenceKeypoint.new(1, 0.92),
		})
		bl.Size = NumberSequence.new(0.55, 1.05)
		bl.Lifetime = NumberRange.new(1.4, 2.2)
		bl.Speed = NumberRange.new(0.8, 2.0)
		bl.EmissionDirection = Enum.NormalId.Top
		bl.SpreadAngle = Vector2.new(80, 80)
		bl.RotSpeed = NumberRange.new(-25, 25)
		bl.Rate = rawBubbleRate * clampScale
		bl.Parent = bubbleBandAnchor
		bubbleLayer = bl
	end

	-- Flash OrageCyberpunk plafonné à +0.18 ExposureCompensation toutes les 3.8 s (jamais en Léger)
	if spec.LightningPeriodS and qual == "Eleve" then
		local period = spec.LightningPeriodS
		local timer = 0
		local baseExposure = Lighting.ExposureCompensation
		trove:Connect(RunService.Heartbeat, function(dt: number)
			timer += dt
			if timer >= period then
				timer = 0
				local flashUp = TweenService:Create(
					Lighting,
					TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ ExposureCompensation = baseExposure + 0.18 }
				)
				flashUp.Completed:Once(function()
					TweenService:Create(
						Lighting,
						TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ ExposureCompensation = baseExposure }
					):Play()
				end)
				flashUp:Play()
			end
		end)
		trove:Add(function()
			Lighting.ExposureCompensation = baseExposure
		end)
	end

	-- Accent catégorie (mat-velouté roughness 0.72..0.92 + Metalness = 0 verrouillé ; catEm coupé en Léger)
	local catEm: ParticleEmitter? = nil
	if categoryId then
		local cat = CATEGORY_PROFILES[categoryId]
		if cat then
			local catAnchor = Instance.new("Part")
			catAnchor.Name = "F10_CategoryPlot_" .. cat.Id
			catAnchor.Size = Vector3.new(28, 0.5, 28)
			catAnchor.CFrame = plotCenter * CFrame.new(0, 0.6, 0)
			catAnchor.Material = cat.BaseMaterial
			catAnchor.MaterialVariant = cat.MaterialVariant
			catAnchor.Color = cat.Color
			catAnchor.Transparency = 0.85
			catAnchor.Anchored = true
			catAnchor.CanCollide = false
			catAnchor.CanQuery = false
			catAnchor.Parent = Workspace
			catAnchor:SetAttribute("LockedRoughness", math.clamp(cat.Roughness, 0.72, 0.92))
			catAnchor:SetAttribute("LockedMetalness", cat.MetalnessLock)
			table.insert(activeWorldAnchors, catAnchor)
			trove:Add(catAnchor)

			local em = Instance.new("ParticleEmitter")
			em.Name = "F10_CategoryAmbient"
			em.Texture = cat.AccentTexture
			applyFlipbookIf4x4(em, cat.AccentTexture)
			em.Color = ColorSequence.new(cat.Color)
			em.LightEmission = 0.62
			em.Transparency = NumberSequence.new(0.42, 1)
			em.Size = NumberSequence.new(0.35, 0.60)
			em.Lifetime = NumberRange.new(1.1, 1.8)
			em.Speed = NumberRange.new(1.2, 2.8)
			-- Règle VFXConfig.QUALITY_PRESETS.Leger.allowAmbientCategoryParticles = false
			em.Enabled = (qual == "Eleve")
			em.Rate = if qual == "Eleve" then cat.RateEleve else 0
			em.Parent = catAnchor
			catEm = em
		end
	end

	trove:Add(function()
		primary.Enabled = false
		if bubbleLayer then
			bubbleLayer.Enabled = false
		end
		if catEm then
			catEm.Enabled = false
		end
	end)

	return trove
end

function F06_10_LabAndWeatherProto.GetWeatherSpecs(): { [string]: WeatherVisualSpec }
	return WEATHER_SPECS
end

function F06_10_LabAndWeatherProto.GetCategoryProfiles(): { [string]: CategoryProfile }
	return CATEGORY_PROFILES
end

return F06_10_LabAndWeatherProto
