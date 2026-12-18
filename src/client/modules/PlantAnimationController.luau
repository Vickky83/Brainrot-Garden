--!strict
--[[
	================================================================================
	PlantAnimationController.luau — Lecteur Blender 5.3 Slerp 60 FPS (Étape 27)
	================================================================================
	NOTE : Module client commenté en français pour faciliter la lecture.

	Rôle du module :
	  1. Lire les animations « GW2 Velouté » réalisées dans Blender 5.3
	     (`src/shared/PlantAnimationClips.luau`, 30 FPS Bézier AUTO_CLAMPED) et
	     les interpoler à 60 FPS par Slerp (`CFrame:Lerp`) sur les 6 `Motor6D` :
	       Root -> Base -> Stem -> Limbs
	                            -> Core -> Head -> Hat
	  2. Supporter nativement les 46 656 hybrides (et futurs organes Zombie_* V1.1)
	     sans aucun upload `rbxassetid://` manuel :
	       - Canaux du corps (`Base`, `Stem`, `Core`, `Head`, `Hat`) pilotés par
	         l'espèce principale (`organs.Core` ou `plantId`) avec verrouillage des
	         lunettes MLG (`Head` sur `Core`).
	       - Canal `Limbs` (et 35 % de l'élan d'épaule `Stem`) piloté par
	         `organs.Limbs` lorsque l'hybride porte des bras armés (`CactusTungTung`,
	         `ChampiAcide`, `BombaBrainrot`).
	       - Crossfade doux (`0.12 s`) entre `Idle` ↔ actions (`Shoot`, `ShootL`,
	         `ShootR`, `Harvest`, `Flex`, `Hit`).
	  3. Écouter `UnreliableRemoteEvent` `PlantAnimAction` (triple protection réseau
	     <= 95 st / micro-batch 0.06 s) + appliquer le Distance Culling (`> 90` studs).
	  4. Fournir `SetupABShowcase`, `SetABPhase`, `RunFPSBenchmark`, `CleanupABShowcase`
	     (hook `_Step27Benchmark`) pour la scène Showcase 6 espèces + 2 hybrides.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local PlantAnimationController = {}

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local PlantAssembler = (require :: any)(SharedFolder:WaitForChild("PlantAssembler"))
local AssetRegistry = (require :: any)(SharedFolder:WaitForChild("AssetRegistry"))
local PlantAnimationClips = (require :: any)(SharedFolder:WaitForChild("PlantAnimationClips"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local JuiceConfig = (require :: any)(SharedFolder:WaitForChild("JuiceConfig"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))

-- Aligné sur la proximité réseau serveur (95 st) via VFXConfig
local CULL_DISTANCE_STUDS: number = VFXConfig.CULL_OFF_DISTANCE_STUDS
local CROSSFADE_SEC = 0.12
local ORGAN_SLOTS = { "Base", "Stem", "Limbs", "Core", "Head", "Hat" }

export type RigHandle = {
	model: Model,
	mode: string,
	plantId: string,
	organs: { [string]: string },
	bodySpecies: string,
	limbsSpecies: string,
	limbsAudioSpecies: string,
	hasArmedHybridLimbs: boolean,
	lockHeadToCore: boolean,
	fireProfile: any,
	joints: { [string]: Motor6D },
	baseC0: { [string]: CFrame },
	worldPos: Vector3,
	rootPart: BasePart?,
	seedPhase: number,
	-- État du lecteur Slerp + crossfade
	actionKind: string,
	actionClipName: string,
	actionLimbsClipName: string?,
	actionTime: number,
	actionDuration: number,
	blendOutDuration: number,
	-- État additif Juice (anticipation squash, recul élastique, suivi Hat, étourdissement Boss)
	juiceActionTime: number,
	juiceActionKind: string,
	juiceShotIndex: number,
	stunUntil: number,
	juiceBoostUntil: number,
	isSlowed: boolean,
	appearUntil: number,
	moveUntil: number,
	healUntil: number,
	victoryUntil: number,
	lastTransforms: { [string]: CFrame },
	idlePosesScratch: { [string]: CFrame },
	targetPosesScratch: { [string]: CFrame },
}

local trackedRigs: { [Model]: RigHandle } = {}
local pendingAttach: { [Model]: boolean } = {}
local destroyingHooked: { [Model]: boolean } = {}
local rigSyncConnections: { [Model]: { RBXScriptConnection } } = {}
local activeConnections: { RBXScriptConnection } = {}

local function cleanupPlantRig(model: Model)
	trackedRigs[model] = nil
	pendingAttach[model] = nil
	destroyingHooked[model] = nil
	local conns = rigSyncConnections[model]
	if conns then
		for _, c in ipairs(conns) do
			c:Disconnect()
		end
		rigSyncConnections[model] = nil
	end
end
local localPlayerRef: Player? = nil
local rootScreenGui: ScreenGui? = nil
local vfxManagerRef: any = nil
local stepConnection: RBXScriptConnection? = nil
local scanAccumulator = 0
local lastAnimatedRigCount = 0
local lastCulledRigCount = 0
local PLOT_SCAN_RADIUS_STUDS: number = VFXConfig.CULL_OFF_DISTANCE_STUDS + 20

-- État de la scène Showcase 6 Espèces + 2 Hybrides
local showcaseState: {
	folder: Folder?,
	phaseBanner: Frame?,
	phaseLabel: TextLabel?,
	hiddenHudFrames: { { gui: GuiObject, prev: boolean } },
	prevCameraType: Enum.CameraType?,
	prevCameraCF: CFrame?,
	lockedCamCF: CFrame?,
	lockedCamFov: number,
	entries: { { kind: string, handle: RigHandle, dummy: BasePart, actionType: string } },
	currentPhase: string,
} =
	{
		folder = nil,
		phaseBanner = nil,
		phaseLabel = nil,
		hiddenHudFrames = {},
		prevCameraType = nil,
		prevCameraCF = nil,
		lockedCamCF = nil,
		lockedCamFov = 46,
		entries = {},
		currentPhase = "Idle",
	}

-- ============================================================================
-- UTILITAIRES DE RIGGING ET RÉSOLUTION D'HYBRIDES
-- ============================================================================

local function collectRigJoints(model: Model): { [string]: Motor6D }
	local joints: { [string]: Motor6D } = {}
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("Motor6D") and string.sub(desc.Name, 1, 6) == "Joint_" then
			local slotKey = string.sub(desc.Name, 7)
			joints[slotKey] = desc
		end
	end
	return joints
end

local function readOrganMapFromModel(model: Model): (string, { [string]: string })
	local plantId = tostring(model:GetAttribute("PlantId") or model.Name or "PistoSigma")
	local organs: { [string]: string } = {}
	for _, slot in ipairs(ORGAN_SLOTS) do
		local v = model:GetAttribute("Organ_" .. slot)
		organs[slot] = if type(v) == "string" and v ~= "" then v else plantId
	end
	return plantId, organs
end

local ARCHETYPE_CLIP_FALLBACK: { [string]: string } = {
	Shooter = "PistoSigma",
	DualShooter = "CactusTungTung",
	BurstShooter = "ChampiAcide",
	Rapid = "CactusTungTung",
	Tank = "NoixGigaChad",
	Support = "TournesolSkibidi",
	Sun = "TournesolSkibidi",
	Farm = "TournesolSkibidi",
	Lobber = "BombaBrainrot",
	Melee = "NoixGigaChad",
	Chomp = "NoixGigaChad",
	Trap = "TournesolSkibidi",
	Aura = "TournesolSkibidi",
	Sonic = "PistoSigma",
	Magnet = "TournesolSkibidi",
	Prism = "TournesolSkibidi",
	Breath = "ChampiAcide",
}

local SPECIES_CLIP_FALLBACK: { [string]: string } = {
	MentheChill = "PistoSigma",
	AloeDocteur = "TournesolSkibidi",
	PimentTurbo = "PistoSigma",
	TrefleStonks = "TrefleStonks",
	BambouSniper = "PistoSigma",
	DragonfruitOmega = "BombaBrainrot",
}

local function resolveSpeciesClipKey(speciesId: string?): string?
	if type(speciesId) ~= "string" or speciesId == "" then
		return nil
	end
	if PlantAnimationClips.CLIPS[speciesId] then
		return speciesId
	end
	local profiles = (PlantAssembler :: any).SPECIES_PROFILES
	if type(profiles) == "table" then
		local prof = profiles[speciesId]
		if type(prof) == "table" and type(prof.animArchetype) == "string" then
			local mapped = ARCHETYPE_CLIP_FALLBACK[prof.animArchetype]
			if mapped and PlantAnimationClips.CLIPS[mapped] then
				return mapped
			end
		end
	end
	local fallback = SPECIES_CLIP_FALLBACK[speciesId]
	if fallback and PlantAnimationClips.CLIPS[fallback] then
		return fallback
	end
	return if speciesId == "TrefleStonks" then "TournesolSkibidi" else nil
end

local function resolveBodySpecies(plantId: string, organs: { [string]: string }): string
	local fromCore = resolveSpeciesClipKey(organs.Core)
	if fromCore then
		return fromCore
	end
	local fromPlant = resolveSpeciesClipKey(plantId)
	if fromPlant then
		return fromPlant
	end
	return "PistoSigma"
end

function PlantAnimationController.RegisterPlantModel(model: Model, modeOverride: string?): RigHandle?
	if not model or not model.Parent then
		return nil
	end
	if trackedRigs[model] then
		return trackedRigs[model]
	end

	-- Sur une parcelle en jeu réel, attendre strictement `GrowDone == true` quand l'attribut vaut `false`
	-- (évite la race condition où EasingStyle.Back traverse scale=1.0 avant la fin du tween serveur).
	local isPlotPlant = (model.Parent ~= nil and model.Parent.Name == "Plants")
	local growDoneAttr = model:GetAttribute("GrowDone")
	local waitingGrow = isPlotPlant
		and ((growDoneAttr == false) or (growDoneAttr ~= true and math.abs(model:GetScale() - 1.0) > 0.015))
	if waitingGrow then
		if not pendingAttach[model] then
			pendingAttach[model] = true
			task.spawn(function()
				local deadline = os.clock() + 1.8
				while model.Parent and os.clock() < deadline do
					local attr = model:GetAttribute("GrowDone")
					if attr == true then
						break
					end
					if attr ~= false and math.abs(model:GetScale() - 1.0) <= 0.015 then
						break
					end
					task.wait(0.06)
				end
				pendingAttach[model] = nil
				if model.Parent and not trackedRigs[model] then
					PlantAnimationController.RegisterPlantModel(model, modeOverride)
				end
			end)
		end
		return nil
	end

	local joints = collectRigJoints(model)
	if not next(joints) then
		if isPlotPlant then
			if not pendingAttach[model] then
				pendingAttach[model] = true
				task.spawn(function()
					local deadline = os.clock() + 2.0
					while model.Parent and not next(collectRigJoints(model)) and os.clock() < deadline do
						task.wait(0.08)
					end
					pendingAttach[model] = nil
					if model.Parent and not trackedRigs[model] then
						PlantAnimationController.RegisterPlantModel(model, modeOverride)
					end
				end)
			end
			return nil
		end
		if model:GetAttribute("IsMotor6DRigged") ~= true then
			PlantAssembler.RigModularPlant(model)
		end
		joints = collectRigJoints(model)
		if not next(joints) then
			return nil
		end
	end

	-- Garde-fou : s'assurer côté client que seul Root reste ancré pour activer les 6 Motor6D
	local rootPart = model.PrimaryPart or model:FindFirstChild("Root")
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			if desc == rootPart or desc.Name == "Root" then
				desc.Anchored = true
			elseif desc:FindFirstAncestorWhichIsA("Model") ~= model then
				desc.Anchored = false
				desc.Massless = true
			end
		end
	end

	local baseC0: { [string]: CFrame } = {}
	for slot, joint in pairs(joints) do
		baseC0[slot] = joint.C0
		joint.Transform = CFrame.identity
	end

	local plantId, organs = readOrganMapFromModel(model)
	local bodySp = resolveBodySpecies(plantId, organs)
	local limbsSp = resolveSpeciesClipKey(organs.Limbs) or bodySp
	local rawCoreKey = if type(organs.Core) == "string" and organs.Core ~= "" then organs.Core else plantId
	local rawLimbsKey = if type(organs.Limbs) == "string" and organs.Limbs ~= "" then organs.Limbs else rawCoreKey
	local isArmedLimbs = (rawLimbsKey == "BambouSniper")
		or (
			PlantAssembler.ARMED_LIMBS_SPECIES
			and (
				PlantAssembler.ARMED_LIMBS_SPECIES[rawLimbsKey] == true
				or PlantAssembler.ARMED_LIMBS_SPECIES[limbsSp] == true
			)
		)
	local lockHead = PlantAnimationClips.LOCKED_HEAD_SPECIES
		and PlantAnimationClips.LOCKED_HEAD_SPECIES[organs.Head or bodySp] == true
		and (organs.Core == organs.Head or bodySp == (organs.Head or bodySp))
	local fireProfile = PlantAssembler.ResolveFireProfile(model, plantId, organs)
	if rawLimbsKey == "BambouSniper" and fireProfile and fireProfile.sourceSpecies ~= "BambouSniper" then
		fireProfile = {
			style = "sniper_single",
			sockets = { "Muzzle_R" },
			burstCount = 1,
			burstDelay = 0,
			arcDuration = 0,
			projectileKind = "Pea",
			sourceSlot = "Limbs",
			sourceSpecies = "BambouSniper",
		}
	end

	local lastTransforms: { [string]: CFrame } = {}
	local idleScratch: { [string]: CFrame } = {}
	local targetScratch: { [string]: CFrame } = {}
	for _, slot in ipairs(ORGAN_SLOTS) do
		lastTransforms[slot] = CFrame.identity
		idleScratch[slot] = CFrame.identity
		targetScratch[slot] = CFrame.identity
	end

	local pivotPos = if rootPart and rootPart:IsA("BasePart") then rootPart.Position else model:GetPivot().Position

	local handle: RigHandle = {
		model = model,
		mode = modeOverride or "BlenderSlerp",
		plantId = plantId,
		organs = organs,
		bodySpecies = bodySp,
		limbsSpecies = limbsSp,
		limbsAudioSpecies = if fireProfile
				and type(fireProfile.sourceSpecies) == "string"
				and fireProfile.sourceSpecies ~= ""
			then fireProfile.sourceSpecies
			else rawLimbsKey,
		hasArmedHybridLimbs = (isArmedLimbs and rawLimbsKey ~= rawCoreKey),
		lockHeadToCore = lockHead,
		fireProfile = fireProfile,
		joints = joints,
		baseC0 = baseC0,
		worldPos = pivotPos,
		rootPart = if rootPart and rootPart:IsA("BasePart") then rootPart else nil,
		seedPhase = (math.abs((pivotPos.X * 0.73) + (pivotPos.Z * 1.19)) % 6.28),
		actionKind = "None",
		actionClipName = "Idle",
		actionLimbsClipName = nil,
		actionTime = 0,
		actionDuration = 0.65,
		blendOutDuration = CROSSFADE_SEC,
		juiceActionTime = 99,
		juiceActionKind = "None",
		juiceShotIndex = 1,
		stunUntil = 0,
		juiceBoostUntil = 0,
		isSlowed = model:GetAttribute("IsSlowed") == true,
		appearUntil = if isPlotPlant and model:GetAttribute("AppearPlayed") ~= true then (os.clock() + 0.34) else 0,
		moveUntil = 0,
		healUntil = 0,
		victoryUntil = 0,
		lastTransforms = lastTransforms,
		idlePosesScratch = idleScratch,
		targetPosesScratch = targetScratch,
	}
	if isPlotPlant and model:GetAttribute("AppearPlayed") ~= true then
		model:SetAttribute("AppearPlayed", true)
	end

	trackedRigs[model] = handle
	pendingAttach[model] = nil

	-- Synchronise immédiatement handle.worldPos et IsSlowed (ralentissement ZombieCryo / Boss)
	local syncConns: { RBXScriptConnection } = {}
	table.insert(
		syncConns,
		model:GetAttributeChangedSignal("IsSlowed"):Connect(function()
			handle.isSlowed = (model:GetAttribute("IsSlowed") == true)
		end)
	)
	local function refreshHandleWorldPos()
		if not model.Parent then
			return
		end
		local attrPos = model:GetAttribute("WorldPos")
		if typeof(attrPos) == "Vector3" then
			handle.worldPos = attrPos
		elseif handle.rootPart and handle.rootPart.Parent then
			handle.worldPos = handle.rootPart.Position
		else
			handle.worldPos = model:GetPivot().Position
		end
	end
	table.insert(syncConns, model:GetAttributeChangedSignal("WorldPos"):Connect(refreshHandleWorldPos))
	table.insert(syncConns, model:GetAttributeChangedSignal("Row"):Connect(refreshHandleWorldPos))
	table.insert(syncConns, model:GetAttributeChangedSignal("Col"):Connect(refreshHandleWorldPos))
	if handle.rootPart then
		table.insert(
			syncConns,
			handle.rootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
				if handle.rootPart and handle.rootPart.Parent then
					handle.worldPos = handle.rootPart.Position
				end
			end)
		)
	end
	rigSyncConnections[model] = syncConns

	if not destroyingHooked[model] then
		destroyingHooked[model] = true
		model.Destroying:Connect(function()
			cleanupPlantRig(model)
		end)
	end
	return handle
end

-- ============================================================================
-- MOTEUR BLENDER SLERP 60 FPS PAR ORGANE (AVEC CROSSFADE DOUX 0.12 s)
-- ============================================================================

local function getActionClipForSpecies(species: string, actionKind: string, shotIdx: number?): string
	if actionKind == "Hit" then
		return "Hit"
	elseif actionKind == "Harvest" then
		if species == "TournesolSkibidi" then
			return "Harvest"
		elseif species == "NoixGigaChad" then
			return "Flex"
		end
		return "Shoot"
	elseif actionKind == "JB" then
		local spClips = PlantAnimationClips.CLIPS[species]
		if spClips and spClips.JB then
			return "JB"
		end
		return if species == "NoixGigaChad" then "Flex" else "Shoot"
	elseif actionKind == "Flex" then
		return if species == "NoixGigaChad" then "Flex" else "Shoot"
	elseif actionKind == "Special" then
		local spClips = PlantAnimationClips.CLIPS[species]
		if spClips and spClips.Special then
			return "Special"
		elseif spClips and spClips.Shoot then
			return "Shoot"
		end
		return if species == "NoixGigaChad" then "Flex" else "Harvest"
	elseif actionKind == "Shoot" then
		local spClips = PlantAnimationClips.CLIPS[species]
		if spClips and spClips.ShootL and spClips.ShootR then
			return if (shotIdx or 1) % 2 == 1 then "ShootL" else "ShootR"
		elseif species == "TournesolSkibidi" then
			return "Harvest"
		elseif species == "NoixGigaChad" then
			return "Flex"
		end
		return "Shoot"
	end
	return "Idle"
end

local function computeJuiceAdditiveOffset(handle: RigHandle, slot: string, profile: any, now: number): CFrame
	local offsetCF = CFrame.identity

	-- 0a) Apparition (atterrissage souple Motor6D.C0 après GrowDone, 0 ScaleTo)
	if now < handle.appearUntil then
		local u = math.clamp(1 - (handle.appearUntil - now) / 0.34, 0, 1)
		local env = math.sin(u * math.pi) * (1 - u * 0.45)
		local bob = math.sin(u * math.pi * 2) * (1 - u)
		if slot == "Base" or slot == "Core" then
			offsetCF = offsetCF * CFrame.new(0, 0.08 * env, 0)
		elseif slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, -0.06 * bob, 0) * CFrame.Angles(0, 0, 0.08 * bob)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, 0.10 * bob, 0) * CFrame.Angles(0, 0, -0.14 * bob)
		end
	end

	-- 0b) Déplacement inter-vague ("Move" hop & settle)
	if now < handle.moveUntil then
		local u = math.clamp(1 - (handle.moveUntil - now) / 0.32, 0, 1)
		local arc = math.sin(u * math.pi)
		local settle = math.sin(u * math.pi * 2) * (1 - u)
		if slot == "Base" then
			offsetCF = offsetCF * CFrame.new(0, 0.24 * arc, 0)
		elseif slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, 0.08 * arc, 0) * CFrame.Angles(0, 0, -0.12 * settle)
		elseif slot == "Limbs" then
			offsetCF = offsetCF * CFrame.Angles(0.14 * arc, 0, 0.16 * arc)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, 0.08 * arc, 0) * CFrame.Angles(0, 0, 0.14 * settle)
		end
	end

	-- 0c) Ralentissement / Gel (ZombieCryo) : frisson + léger affaissement
	if handle.isSlowed then
		local shiver = math.sin(now * 28 + handle.seedPhase) * 0.045
		if slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, -0.05, 0) * CFrame.Angles(shiver * 0.5, 0, -0.07 + shiver)
		elseif slot == "Core" then
			offsetCF = offsetCF * CFrame.Angles(0, shiver * 0.6, -0.06)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.Angles(shiver, 0, -0.08 - shiver)
		end
	end

	-- 0d) Soin reçu ("Heal") : balancement léger vers le haut
	if now < handle.healUntil then
		local u = math.clamp(1 - (handle.healUntil - now) / 0.45, 0, 1)
		local wave = math.sin(u * math.pi)
		if slot == "Stem" or slot == "Core" then
			offsetCF = offsetCF * CFrame.new(0, 0.07 * wave, 0)
		elseif slot == "Limbs" then
			offsetCF = offsetCF * CFrame.Angles(0, 0, 0.16 * wave)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, 0.09 * wave, 0)
		end
	end

	-- 0e) Victoire de vague ("Victory") : sautillement joyeux
	if now < handle.victoryUntil then
		local rem = math.clamp(handle.victoryUntil - now, 0, 1.6)
		local fade = math.min(1, rem / 0.35)
		local jump = math.abs(math.sin(now * 10.5 + handle.seedPhase)) * fade
		local sway = math.sin(now * 5.25 + handle.seedPhase) * fade
		if slot == "Base" then
			offsetCF = offsetCF * CFrame.new(0, 0.12 * jump, 0)
		elseif slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, 0.08 * jump, 0) * CFrame.Angles(0, sway * 0.12, 0.06 * sway)
		elseif slot == "Limbs" then
			offsetCF = offsetCF * CFrame.Angles(sway * 0.15, 0, 0.24 * jump)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, 0.10 * jump, 0) * CFrame.Angles(0, 0, -0.14 * sway)
		end
	end

	-- 1) Étourdissement Boss : tremblement visible sur Stem/Core/Limbs/Hat tant que `now < handle.stunUntil`
	if now < handle.stunUntil then
		local rem = math.clamp(handle.stunUntil - now, 0, 2.5)
		local env = math.min(1, rem / 0.25)
		local vibA = math.sin(now * 44 + handle.seedPhase) * 0.085 * env
		local vibB = math.cos(now * 31 + handle.seedPhase) * 0.055 * env
		if slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, -0.05 * env, 0) * CFrame.Angles(vibB, vibA * 0.5, vibA)
		elseif slot == "Core" then
			offsetCF = offsetCF * CFrame.Angles(vibA * 0.7, -vibB, vibA * 0.8)
		elseif slot == "Limbs" then
			offsetCF = offsetCF * CFrame.Angles(-vibA, vibB, vibB)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, math.abs(vibB) * 0.8, 0) * CFrame.Angles(-vibB * 1.4, vibA, -vibA * 1.2)
		end
	end

	-- 1b) Coup de Jus / Survoltage 4 s ("JB") : rebond énergique sur Motor6D.C0 (0 ScaleTo)
	if now < handle.juiceBoostUntil then
		local rem = math.clamp(handle.juiceBoostUntil - now, 0, 4.0)
		local fadeOut = math.min(1, rem / 0.35)
		local phase = now * 16 + handle.seedPhase
		local bounce = math.abs(math.sin(phase)) * fadeOut
		local sway = math.sin(phase * 0.5) * fadeOut
		if slot == "Base" then
			offsetCF = offsetCF * CFrame.new(0, 0.04 * bounce, 0)
		elseif slot == "Stem" then
			offsetCF = offsetCF * CFrame.new(0, 0.08 * bounce, 0) * CFrame.Angles(0, sway * 0.08, -0.09 * bounce)
		elseif slot == "Core" then
			offsetCF = offsetCF * CFrame.new(0.04 * bounce, 0.06 * bounce, 0) * CFrame.Angles(0, 0, -0.07 * sway)
		elseif slot == "Limbs" then
			offsetCF = offsetCF * CFrame.Angles(sway * 0.14, 0, 0.18 * bounce)
		elseif slot == "Hat" then
			offsetCF = offsetCF * CFrame.new(0, 0.07 * bounce, 0) * CFrame.Angles(0, -sway * 0.10, 0.12 * bounce)
		end
	end

	-- 2) Anticipation squash + recul élastique + suivi retardé du Hat lors d'un tir/récolte
	local actKind = handle.juiceActionKind
	if actKind == "Shoot" or actKind == "Harvest" or actKind == "Flex" or actKind == "Special" then
		local t = handle.juiceActionTime
		local squash = tonumber(profile.plantSquashIntensity) or 0.2
		local recoil = tonumber(profile.plantRecoilIntensity) or 0.35
		local hatLag = tonumber(profile.hatFollowThroughLag) or 0.25
		local antBase = tonumber(profile.plantAnticipationSec) or 0

		local sp = if handle.hasArmedHybridLimbs then handle.limbsSpecies else handle.bodySpecies
		local isBomba = (sp == "BombaBrainrot" or handle.plantId == "BombaBrainrot")
		local isChampi = (sp == "ChampiAcide" or handle.plantId == "ChampiAcide")
		local isCactus = (sp == "CactusTungTung" or handle.plantId == "CactusTungTung")

		-- Légère accentuation d'anticipation pour les spéciales BombaBrainrot & ChampiAcide
		local antSec = if antBase > 0 and (isBomba or isChampi) then antBase * 1.35 else antBase
		local recDur = 0.34

		if t < antSec and antSec > 0.001 then
			-- Phase A : Anticipation (tassement vers le bas et l'arrière avant claquement)
			local u = math.clamp(t / antSec, 0, 1)
			local bell = math.sin(u * math.pi)
			if slot == "Base" then
				offsetCF = offsetCF * CFrame.new(0, -0.04 * squash * bell, 0)
			elseif slot == "Stem" then
				local leanBack = if isBomba then 0.18 else 0.10
				offsetCF = offsetCF
					* CFrame.new(-0.07 * squash * bell, -0.10 * squash * bell, 0)
					* CFrame.Angles(0, 0, leanBack * squash * bell)
			elseif slot == "Core" then
				local pullX = if isBomba then -0.14 else -0.08
				offsetCF = offsetCF
					* CFrame.new(pullX * squash * bell, -0.06 * squash * bell, 0)
					* CFrame.Angles(0, 0, 0.08 * squash * bell)
			elseif slot == "Hat" then
				if isChampi then
					-- ChampiAcide écrase nettement son chapeau avant de relâcher
					offsetCF = offsetCF
						* CFrame.new(0, -0.20 * squash * bell, 0)
						* CFrame.Angles(0, 0, 0.14 * squash * bell)
				else
					offsetCF = offsetCF * CFrame.Angles(0, 0, 0.10 * hatLag * bell)
				end
			end
		elseif t < (antSec + recDur) then
			-- Phase B : Claquement + recul élastique amorti (retourne strictement à 0 à t >= antSec + recDur)
			local tr = math.max(0, t - antSec)
			local env = math.max(0, 1 - (tr / recDur))
			local damp = math.exp(-tr * 11) * env
			local spring = math.sin(tr * 22) * math.exp(-tr * 9) * env
			local twistSign = if (handle.juiceShotIndex % 2) == 1 then 1 else -1

			if slot == "Base" then
				offsetCF = offsetCF * CFrame.new(0, -0.03 * squash * damp, 0)
			elseif slot == "Stem" then
				local cactusYaw = if isCactus then twistSign * 0.18 * recoil * damp else 0
				local forwardSnap = if isBomba then 0.12 else 0.07
				offsetCF = offsetCF
					* CFrame.new(-0.08 * recoil * damp + forwardSnap * squash * spring, -0.05 * squash * damp, 0)
					* CFrame.Angles(0, cactusYaw, 0.14 * recoil * damp - 0.10 * squash * spring)
			elseif slot == "Core" then
				local cactusYaw = if isCactus then twistSign * 0.14 * recoil * damp else 0
				offsetCF = offsetCF
					* CFrame.new(-0.18 * recoil * damp, 0.04 * squash * spring, 0)
					* CFrame.Angles(0, cactusYaw, 0.15 * recoil * damp)
			elseif slot == "Limbs" then
				local limbKick = if isCactus then twistSign * 0.22 else 0.18
				offsetCF = offsetCF
					* CFrame.new(-0.16 * recoil * damp, 0, 0)
					* CFrame.Angles(0, limbKick * recoil * damp, 0.16 * recoil * damp)
			elseif slot == "Hat" then
				-- Suivi retardé du Hat : oscille en contre-phase avec un léger déphasage temporel
				local hatTr = math.max(0, tr - 0.035)
				local hatEnv = math.max(0, 1 - (hatTr / recDur))
				local hatSpring = math.sin(hatTr * 19) * math.exp(-hatTr * 8.5) * hatEnv
				local capPopY = if isChampi then 0.14 * squash * hatSpring else 0.05 * hatLag * hatSpring
				offsetCF = offsetCF
					* CFrame.new(-0.05 * hatLag * hatEnv, capPopY, 0)
					* CFrame.Angles(0, 0, -0.18 * hatLag * hatSpring)
			end
		else
			handle.juiceActionKind = "None"
		end
	end

	return offsetCF
end

local function updateBlenderSlerpRig(handle: RigHandle, now: number, dt: number, profile: any)
	local tIdle = now + handle.seedPhase
	local idleBodyClip = PlantAnimationClips.GetClip(handle.bodySpecies, "Idle")
	local idleLimbsClip = if handle.hasArmedHybridLimbs
		then PlantAnimationClips.GetClip(handle.limbsSpecies, "Idle")
		else idleBodyClip

	-- 1) Pose d'Idle courante pour chacun des 6 organes (tables pré-allouées : 0 GC / frame)
	local idlePoses = handle.idlePosesScratch
	for _, slot in ipairs(ORGAN_SLOTS) do
		if slot == "Head" and handle.lockHeadToCore then
			idlePoses[slot] = CFrame.identity
		else
			local clip = if slot == "Limbs" then idleLimbsClip else idleBodyClip
			idlePoses[slot] = PlantAnimationClips.SampleBonePose(clip, tIdle, slot)
		end
	end

	-- 2) Superposition douce d'une action (Shoot / ShootL / ShootR / Harvest / Flex / Hit)
	local targetPoses = idlePoses
	if handle.actionKind ~= "None" then
		targetPoses = handle.targetPosesScratch
		handle.actionTime += dt
		local dur = math.max(0.15, handle.actionDuration)
		local u = math.clamp(handle.actionTime / dur, 0, 1)

		-- Enveloppe d'entrée/sortie douce (Smoothstep sur fade-in 0.08 s & fade-out 0.12 s)
		local fadeIn = math.clamp(handle.actionTime / 0.08, 0, 1)
		local rem = dur - handle.actionTime
		local fadeOut = math.clamp(rem / math.max(0.05, handle.blendOutDuration), 0, 1)
		local actionWeight = math.min(fadeIn, fadeOut)
		actionWeight = actionWeight * actionWeight * (3 - 2 * actionWeight)

		local actBodyClip = PlantAnimationClips.GetClip(handle.bodySpecies, handle.actionClipName)
		local actLimbsClip = if handle.actionLimbsClipName
			then PlantAnimationClips.GetClip(handle.limbsSpecies, handle.actionLimbsClipName)
			else actBodyClip

		for _, slot in ipairs(ORGAN_SLOTS) do
			if slot == "Head" and handle.lockHeadToCore then
				targetPoses[slot] = CFrame.identity
				continue
			end
			local idleCF = idlePoses[slot]
			local actPose = idleCF
			if slot == "Limbs" then
				actPose = PlantAnimationClips.SampleBonePose(actLimbsClip, handle.actionTime, "Limbs")
			elseif handle.hasArmedHybridLimbs and handle.actionKind == "Shoot" then
				-- Sur un hybride armé, le torse suit à 35 % l'élan d'arme tout en gardant le visage/lunettes stables
				if slot == "Stem" then
					local armStem = PlantAnimationClips.SampleBonePose(actLimbsClip, handle.actionTime, "Stem")
					actPose = idleCF:Lerp(armStem, 0.35)
				else
					actPose = PlantAnimationClips.SampleBonePose(actBodyClip, handle.actionTime, slot)
				end
			else
				actPose = PlantAnimationClips.SampleBonePose(actBodyClip, handle.actionTime, slot)
			end
			targetPoses[slot] = idleCF:Lerp(actPose, actionWeight)
		end

		if u >= 1 then
			handle.actionKind = "None"
			handle.actionTime = 0
		end
	end

	if handle.juiceActionKind ~= "None" then
		handle.juiceActionTime += dt
	end

	-- Lissage inter-frame léger lors de transitions rapides (le Hat suit avec un léger retard contrôlé)
	local smoothAlpha = math.clamp(dt * 28, 0.25, 1)
	local hatLag = tonumber(profile.hatFollowThroughLag) or 0.25
	local hatSmoothAlpha = math.clamp(smoothAlpha / (1 + hatLag * 0.65), 0.10, 1)
	for _, slot in ipairs(ORGAN_SLOTS) do
		if slot == "Head" and handle.lockHeadToCore then
			continue
		end
		local baseTargetCF = targetPoses[slot] or CFrame.identity
		local additiveCF = computeJuiceAdditiveOffset(handle, slot, profile, now)
		local targetCF = baseTargetCF * additiveCF
		local prevCF = handle.lastTransforms[slot] or targetCF
		local alpha = if slot == "Hat" then hatSmoothAlpha else smoothAlpha
		local finalCF = prevCF:Lerp(targetCF, alpha)
		handle.lastTransforms[slot] = finalCF
		local j = handle.joints[slot]
		if j then
			-- Pilote directement `C0 = baseC0 * finalCF` car `Transform` est ignoré sur un Root ancré répliqué par le serveur
			local bC0 = handle.baseC0[slot] or j.C0
			j.C0 = bC0 * finalCF
			j.Transform = CFrame.identity
		end
	end
end

-- ============================================================================
-- DÉCLENCHEMENT D'ACTIONS & PROJECTILES VISUELS SIGNATURES
-- ============================================================================

local function spawnSignatureVisualProjectile(handle: RigHandle, socketTag: string?, targetWorldPos: Vector3)
	local model = handle.model
	local profile = handle.fireProfile
	local kind = if profile then tostring(profile.projectileKind) else "Pea"
	local fallback = model:GetPivot() * CFrame.new(1.4, 3.0, 0)
	local startPos = AssetRegistry.GetFireSocketWorldPosition(model, socketTag, fallback)
	local travelTime = if kind == "Dynamite"
		then 0.45
		elseif kind == "SunOrb" then 0.42
		elseif kind == "AcidGlob" then 0.30
		elseif kind == "DeagleBullet" then 0.20
		else 0.28

	local proj = Instance.new("Part")
	proj.Name = "Step27FinalProj_" .. kind
	proj.Anchored = true
	proj.CanCollide = false
	proj.CanQuery = false
	proj.CanTouch = false

	local sparkPart: Part? = nil
	if kind == "Dynamite" then
		proj.Shape = Enum.PartType.Cylinder
		proj.Size = Vector3.new(1.35, 0.38, 0.38)
		proj.Color = Color3.fromRGB(228, 38, 38)
		proj.Material = Enum.Material.SmoothPlastic
		local spark = Instance.new("Part")
		spark.Name = "FuseSpark"
		spark.Shape = Enum.PartType.Ball
		spark.Size = Vector3.new(0.42, 0.42, 0.42)
		spark.Color = Color3.fromRGB(255, 200, 50)
		spark.Material = Enum.Material.Neon
		spark.Anchored = true
		spark.CanCollide = false
		spark.CanQuery = false
		spark.Parent = proj
		sparkPart = spark
	elseif kind == "DeagleBullet" then
		proj.Shape = Enum.PartType.Block
		proj.Size = Vector3.new(1.35, 0.22, 0.22)
		proj.Color = Color3.fromRGB(255, 215, 70)
		proj.Material = Enum.Material.Neon
	elseif kind == "AcidGlob" then
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(0.85, 0.85, 0.85)
		proj.Color = Color3.fromRGB(165, 255, 55)
		proj.Material = Enum.Material.Neon
	elseif kind == "SunOrb" then
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(0.92, 0.92, 0.92)
		proj.Color = Color3.fromRGB(255, 232, 85)
		proj.Material = Enum.Material.Neon
	else
		proj.Shape = Enum.PartType.Ball
		proj.Size = Vector3.new(0.88, 0.88, 0.88)
		proj.Color = Color3.fromRGB(115, 255, 110)
		proj.Material = Enum.Material.Neon
	end

	proj.CFrame = CFrame.new(startPos)
	proj.Parent = showcaseState.folder or Workspace

	local arcHeight = if kind == "Dynamite"
		then 5.5
		elseif kind == "SunOrb" then 3.2
		elseif kind == "AcidGlob" then 2.1
		else 0.0

	task.spawn(function()
		local elapsed = 0
		while elapsed < travelTime and proj.Parent do
			local dt = RunService.RenderStepped:Wait()
			elapsed += dt
			local alpha = math.clamp(elapsed / travelTime, 0, 1)
			local linear = startPos:Lerp(targetWorldPos, alpha)
			local arcY = 4 * arcHeight * alpha * (1 - alpha)
			local pos = Vector3.new(linear.X, linear.Y + arcY, linear.Z)
			if kind == "Dynamite" then
				local rotCF = CFrame.new(pos) * CFrame.Angles(alpha * 7, alpha * 4.5, alpha * 10)
				proj.CFrame = rotCF
				if sparkPart then
					sparkPart.CFrame = rotCF * CFrame.new(0.75, 0.2, 0)
				end
			else
				proj.CFrame = CFrame.lookAt(pos, targetWorldPos)
			end
		end

		if proj.Parent then
			local pop = Instance.new("Part")
			pop.Name = "ImpactPop"
			pop.Shape = Enum.PartType.Ball
			pop.Anchored = true
			pop.CanCollide = false
			pop.CanQuery = false
			pop.Material = Enum.Material.Neon
			pop.Color = if kind == "Dynamite"
				then Color3.fromRGB(255, 130, 35)
				elseif kind == "SunOrb" then Color3.fromRGB(255, 235, 95)
				elseif kind == "AcidGlob" then Color3.fromRGB(165, 255, 55)
				else Color3.fromRGB(130, 255, 120)
			pop.Size = if kind == "Dynamite" then Vector3.new(2.0, 2.0, 2.0) else Vector3.new(1.0, 1.0, 1.0)
			pop.CFrame = CFrame.new(targetWorldPos)
			pop.Parent = showcaseState.folder or Workspace
			proj:Destroy()

			local targetSize = if kind == "Dynamite" then Vector3.new(5.0, 5.0, 5.0) else Vector3.new(2.0, 2.0, 2.0)
			local tw = TweenService:Create(pop, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = targetSize,
				Transparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if pop.Parent then
					pop:Destroy()
				end
			end)
		end
	end)
end

local function triggerClipInternal(handle: RigHandle, actionKind: string, shotIndex: number)
	local bodyClipName = getActionClipForSpecies(handle.bodySpecies, actionKind, shotIndex)
	local limbsClipName = if handle.hasArmedHybridLimbs
		then getActionClipForSpecies(handle.limbsSpecies, actionKind, shotIndex)
		else bodyClipName

	local clipObj = PlantAnimationClips.GetClip(
		if handle.hasArmedHybridLimbs and actionKind == "Shoot" then handle.limbsSpecies else handle.bodySpecies,
		if handle.hasArmedHybridLimbs and actionKind == "Shoot" then limbsClipName else bodyClipName
	)
	local dur = if clipObj and tonumber(clipObj.duration) then tonumber(clipObj.duration) else 0.60

	handle.actionKind = actionKind
	handle.actionClipName = bodyClipName
	handle.actionLimbsClipName = limbsClipName
	handle.actionTime = 0
	handle.actionDuration = math.max(0.25, dur :: number)
	handle.juiceActionKind = actionKind
	handle.juiceActionTime = 0
	handle.juiceShotIndex = shotIndex
end

-- Déclenche un tremblement visuel d'étourdissement sur la plante la plus proche de `worldPos` (onde de choc Boss)
function PlantAnimationController.TriggerStunAt(worldPos: Vector3, durationSec: number?)
	if typeof(worldPos) ~= "Vector3" then
		return
	end
	local dur = math.clamp(tonumber(durationSec) or 2.0, 0.2, 4.0)
	local bestHandle: RigHandle? = nil
	local bestDist = 4.5
	for model, handle in pairs(trackedRigs) do
		if model.Parent then
			local pos = if handle.rootPart and handle.rootPart.Parent
				then handle.rootPart.Position
				else model:GetPivot().Position
			local d = (pos - worldPos).Magnitude
			if d <= bestDist then
				bestDist = d
				bestHandle = handle
			end
		end
	end
	if bestHandle then
		bestHandle.stunUntil = os.clock() + dur
		if bestHandle.actionKind == "None" then
			triggerClipInternal(bestHandle, "Hit", 1)
		end
	end
end

-- Déclenche l'impulsion d'animation Coup de Jus 4 s ("JB") sur la plante ciblée (par modèle ou position)
function PlantAnimationController.TriggerJuiceBoostAt(worldPos: Vector3?, plantModel: Model?, durationSec: number?)
	local dur = math.clamp(tonumber(durationSec) or 4.0, 0.5, 8.0)
	local targetHandle: RigHandle? = nil
	if plantModel and plantModel.Parent then
		targetHandle = trackedRigs[plantModel]
			or PlantAnimationController.RegisterPlantModel(plantModel, "BlenderSlerp")
	elseif typeof(worldPos) == "Vector3" then
		local bestDist = 3.5
		for model, handle in pairs(trackedRigs) do
			if model.Parent then
				local pos = if handle.rootPart and handle.rootPart.Parent
					then handle.rootPart.Position
					else model:GetPivot().Position
				local d = (pos - worldPos).Magnitude
				if d <= bestDist then
					bestDist = d
					targetHandle = handle
				end
			end
		end
	end
	if targetHandle then
		targetHandle.juiceBoostUntil = os.clock() + dur
		triggerClipInternal(targetHandle, "JB", 1)
	end
end

function PlantAnimationController.TriggerAction(
	handle: RigHandle,
	actionKind: string,
	burstCount: number?,
	targetWorldPos: Vector3?
)
	if actionKind == "JB" then
		handle.juiceBoostUntil = os.clock() + 4.0
		triggerClipInternal(handle, "JB", 1)
		return
	elseif actionKind == "Move" then
		handle.moveUntil = os.clock() + 0.32
		return
	elseif actionKind == "Heal" then
		handle.healUntil = os.clock() + 0.45
		return
	elseif actionKind == "Victory" then
		handle.victoryUntil = os.clock() + 1.60
		return
	end
	local count = math.max(1, burstCount or (handle.fireProfile and handle.fireProfile.burstCount) or 1)
	local delaySec = (handle.fireProfile and handle.fireProfile.burstDelay) or 0.12
	local prof = handle.fireProfile
	local sockets = if prof
			and type(prof.sockets) == "table"
			and #prof.sockets > 0
		then prof.sockets
		else { "Muzzle_Core" }
	local elemAttr = handle.model:GetAttribute("Element")
	local element: string? = if type(elemAttr) == "string" then elemAttr else nil
	local sourceSpecies: string = if prof and type(prof.sourceSpecies) == "string"
		then prof.sourceSpecies
		else handle.plantId

	triggerClipInternal(handle, actionKind, 1)

	-- Flash de bouche de canon immédiat (t = 0) pour les tirs & éjection d'orbe Tournesol (0 paquet réseau supplémentaire)
	if vfxManagerRef and typeof(vfxManagerRef.PlayMuzzleFlash) == "function" then
		if actionKind == "Shoot" and (not prof or prof.style ~= "tank_melee") then
			vfxManagerRef.PlayMuzzleFlash(handle.model, sockets[1], element, sourceSpecies)
		elseif actionKind == "Harvest" and prof and prof.style == "sun_orb" then
			vfxManagerRef.PlayMuzzleFlash(handle.model, "Orb_Top", element, sourceSpecies)
		end
	end

	-- Si double rafale (ex. CactusTungTung 2 Deagles), re-déclenche le 2e bras et son flash sans décalage 0.14 s
	if actionKind == "Shoot" and count >= 2 then
		for idx = 2, math.min(count, 3) do
			local sock = sockets[((idx - 1) % #sockets) + 1]
			task.delay((idx - 1) * delaySec, function()
				if handle.model.Parent then
					triggerClipInternal(handle, actionKind, idx)
					if
						vfxManagerRef
						and typeof(vfxManagerRef.PlayMuzzleFlash) == "function"
						and (not prof or prof.style ~= "tank_melee")
					then
						vfxManagerRef.PlayMuzzleFlash(handle.model, sock, element, sourceSpecies)
					end
				end
			end)
		end
	end

	-- Projectiles visuels légers uniquement si une cible Showcase est fournie (en jeu réel CombatEngine gère les projectiles serveur)
	if actionKind == "Shoot" and targetWorldPos then
		if prof and prof.style == "tank_melee" then
			return
		end
		for idx = 1, count do
			local sock = sockets[((idx - 1) % #sockets) + 1]
			task.delay(0.14 + (idx - 1) * delaySec, function()
				if handle.model.Parent then
					spawnSignatureVisualProjectile(handle, sock, targetWorldPos)
				end
			end)
		end
	end
end

-- ============================================================================
-- SCÈNE SHOWCASE FINAL (6 ESPÈCES PURES + 2 HYBRIDES) & BENCHMARK FPS 20 PLANTES
-- ============================================================================

local function buildSign(parent: Instance, text: string, color: Color3, cf: CFrame)
	local p = Instance.new("Part")
	p.Name = "ShowcaseSign"
	p.Size = Vector3.new(0.35, 1.8, 7.6)
	p.Anchored = true
	p.CanCollide = false
	p.Color = Color3.fromRGB(22, 26, 38)
	p.Material = Enum.Material.SmoothPlastic
	p.CFrame = cf
	p.Parent = parent

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Right
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.Parent = p

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextColor3 = color
	lbl.Text = text
	lbl.Parent = gui
end

function PlantAnimationController.CleanupABShowcase()
	if showcaseState.folder then
		showcaseState.folder:Destroy()
		showcaseState.folder = nil
	end
	if showcaseState.phaseBanner then
		showcaseState.phaseBanner:Destroy()
		showcaseState.phaseBanner = nil
		showcaseState.phaseLabel = nil
	end
	for _, entry in ipairs(showcaseState.entries) do
		local m = entry.handle.model
		trackedRigs[m] = nil
		local conns = rigSyncConnections[m]
		if conns then
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			rigSyncConnections[m] = nil
		end
	end
	showcaseState.entries = {}

	for _, rec in ipairs(showcaseState.hiddenHudFrames) do
		if rec.gui and rec.gui.Parent then
			rec.gui.Visible = rec.prev
		end
	end
	showcaseState.hiddenHudFrames = {}

	local cam = Workspace.CurrentCamera
	if cam and showcaseState.prevCameraType then
		cam.CameraType = showcaseState.prevCameraType
		if showcaseState.prevCameraCF then
			cam.CFrame = showcaseState.prevCameraCF
		end
	end
	showcaseState.prevCameraType = nil
	showcaseState.prevCameraCF = nil
	showcaseState.lockedCamCF = nil
end

function PlantAnimationController.SetABPhase(phaseName: string, triggerBurst: boolean?)
	showcaseState.currentPhase = phaseName
	if showcaseState.phaseLabel then
		if phaseName == "Idle" then
			showcaseState.phaseLabel.Text = "BLENDER « GW2 VELOUTÉ » — 1/3 IDLE (6 Espèces + 2 Hybrides Auto-Fit)"
			showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(165, 240, 255)
		elseif phaseName == "Shoot" then
			showcaseState.phaseLabel.Text = "BLENDER « GW2 VELOUTÉ » — 2/3 TIRS MULTI-SOCKETS & ACTIONS"
			showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(255, 225, 95)
		elseif phaseName == "Hit" then
			showcaseState.phaseLabel.Text = "BLENDER « GW2 VELOUTÉ » — 3/3 RÉACTION MORSURE (Zéro clipping MLG)"
			showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(255, 130, 130)
		end
	end

	if triggerBurst then
		for _, item in ipairs(showcaseState.entries) do
			if phaseName == "Shoot" then
				local targetPos = item.dummy.Position + Vector3.new(0, 0.8, 0)
				PlantAnimationController.TriggerAction(item.handle, item.actionType, nil, targetPos)
			elseif phaseName == "Hit" then
				PlantAnimationController.TriggerAction(item.handle, "Hit", 1, nil)
			end
		end
	end
end

function PlantAnimationController.SetupABShowcase(): { [string]: any }
	PlantAnimationController.CleanupABShowcase()

	local folder = Instance.new("Folder")
	folder.Name = "Step27_Final_ShowcaseStage"
	folder.Parent = Workspace
	showcaseState.folder = folder

	if rootScreenGui then
		for _, child in ipairs(rootScreenGui:GetChildren()) do
			if child:IsA("GuiObject") then
				table.insert(showcaseState.hiddenHudFrames, { gui = child, prev = child.Visible })
				child.Visible = false
			end
		end

		local banner = Instance.new("Frame")
		banner.Name = "FinalPhaseBanner"
		banner.AnchorPoint = Vector2.new(0.5, 0)
		banner.Position = UDim2.new(0.5, 0, 0, 12)
		banner.Size = UDim2.new(0.76, 0, 0, 46)
		banner.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
		banner.BackgroundTransparency = 0.10
		banner.ZIndex = 50
		banner.Parent = rootScreenGui
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = banner
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(95, 205, 255)
		s.Thickness = 2
		s.Parent = banner

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 19
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Text = "BLENDER 5.3 « GW2 VELOUTÉ » — 6 ESPÈCES + 2 HYBRIDES"
		lbl.ZIndex = 51
		lbl.Parent = banner

		showcaseState.phaseBanner = banner
		showcaseState.phaseLabel = lbl
	end

	local stageCenter = Vector3.new(0, 46, -150)

	local deck = Instance.new("Part")
	deck.Name = "StageDeck"
	deck.Size = Vector3.new(26, 1.2, 46)
	deck.CFrame = CFrame.new(stageCenter + Vector3.new(6, -0.6, 0))
	deck.Anchored = true
	deck.Color = Color3.fromRGB(28, 34, 48)
	deck.Material = Enum.Material.SmoothPlastic
	deck.Parent = folder

	local divider = Instance.new("Part")
	divider.Name = "HybridDivider"
	divider.Size = Vector3.new(24, 0.16, 0.30)
	divider.CFrame = CFrame.new(stageCenter + Vector3.new(6, 0.08, 9.4))
	divider.Anchored = true
	divider.Color = Color3.fromRGB(255, 195, 70)
	divider.Material = Enum.Material.Neon
	divider.Parent = folder

	buildSign(
		folder,
		"6 ESPÈCES PURES (Blender Slerp 60 FPS)",
		Color3.fromRGB(110, 235, 255),
		CFrame.new(stageCenter + Vector3.new(-2.4, 7.2, -5.2)) * CFrame.Angles(0, 0, 0)
	)
	buildSign(
		folder,
		"HYBRIDES AUTO-FIT + PONTS ADN",
		Color3.fromRGB(255, 200, 90),
		CFrame.new(stageCenter + Vector3.new(-2.4, 7.2, 14.8))
	)

	-- 6 espèces pures + 2 hybrides alignés en Z (-16.5 à +17.5)
	local zCoords = { -16.5, -11.5, -6.5, -1.5, 3.5, 8.0, 13.0, 18.0 }
	local specs = {
		{ kind = "TournesolSkibidi", plantId = "TournesolSkibidi", organs = nil, action = "Shoot" },
		{ kind = "PistoSigma", plantId = "PistoSigma", organs = nil, action = "Shoot" },
		{ kind = "NoixGigaChad", plantId = "NoixGigaChad", organs = nil, action = "Shoot" },
		{ kind = "CactusTungTung", plantId = "CactusTungTung", organs = nil, action = "Shoot" },
		{ kind = "ChampiAcide", plantId = "ChampiAcide", organs = nil, action = "Shoot" },
		{ kind = "BombaBrainrot", plantId = "BombaBrainrot", organs = nil, action = "Shoot" },
		{
			kind = "Hybride_TournesolBomba",
			plantId = "TournesolSkibidi",
			organs = {
				Base = "TournesolSkibidi",
				Stem = "TournesolSkibidi",
				Core = "TournesolSkibidi",
				Head = "TournesolSkibidi",
				Hat = "TournesolSkibidi",
				Limbs = "BombaBrainrot",
			},
			action = "Shoot",
		},
		{
			kind = "Hybride_NoixCactus",
			plantId = "NoixGigaChad",
			organs = {
				Base = "NoixGigaChad",
				Stem = "NoixGigaChad",
				Core = "NoixGigaChad",
				Head = "NoixGigaChad",
				Hat = "TournesolSkibidi",
				Limbs = "CactusTungTung",
			},
			action = "Shoot",
		},
	}

	local summary: { [string]: any } = {}
	for idx, sp in ipairs(specs) do
		local zPos = zCoords[idx]
		local pPos = stageCenter + Vector3.new(0, 0, zPos)
		local dummyPos = stageCenter + Vector3.new(14.5, 1.5, zPos)

		local model = AssetRegistry.CloneModularPlant(sp.plantId, nil, nil, nil, sp.organs)
		model.Name = "Showcase_" .. sp.kind
		model:SetAttribute("PlantId", sp.plantId)
		model:PivotTo(CFrame.new(pPos))
		model.Parent = folder

		local dummy = Instance.new("Part")
		dummy.Name = "TargetDummy_" .. tostring(idx)
		dummy.Size = Vector3.new(1.3, 3.0, 1.3)
		dummy.CFrame = CFrame.new(dummyPos)
		dummy.Anchored = true
		dummy.Color = Color3.fromRGB(105, 145, 88)
		dummy.Material = Enum.Material.SmoothPlastic
		dummy.Parent = folder

		local dHead = Instance.new("Part")
		dHead.Size = Vector3.new(1.1, 1.1, 1.1)
		dHead.CFrame = CFrame.new(dummyPos + Vector3.new(0, 2.05, 0))
		dHead.Anchored = true
		dHead.Color = Color3.fromRGB(145, 195, 115)
		dHead.Material = Enum.Material.SmoothPlastic
		dHead.Parent = dummy

		local handle = PlantAnimationController.RegisterPlantModel(model, "BlenderSlerp")
		if handle then
			table.insert(showcaseState.entries, {
				kind = sp.kind,
				handle = handle,
				dummy = dummy,
				actionType = sp.action,
			})
			local bridges = 0
			for _, desc in ipairs(model:GetDescendants()) do
				if desc:IsA("BasePart") and string.sub(desc.Name, 1, 12) == "GraftBridge_" then
					bridges += 1
				end
			end
			summary[sp.kind] = {
				body = handle.bodySpecies,
				limbs = handle.limbsSpecies,
				armedHybrid = handle.hasArmedHybridLimbs,
				lockHead = handle.lockHeadToCore,
				graftBridges = bridges,
			}
		end
	end

	local targetCamCF =
		CFrame.lookAt(stageCenter + Vector3.new(23.5, 14.5, 29.0), stageCenter + Vector3.new(4.5, 2.4, 0.8))
	showcaseState.lockedCamFov = 48
	showcaseState.lockedCamCF = targetCamCF
	local cam = Workspace.CurrentCamera
	if cam then
		showcaseState.prevCameraType = cam.CameraType
		showcaseState.prevCameraCF = cam.CFrame
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = showcaseState.lockedCamFov
		cam.CFrame = targetCamCF
	end

	PlantAnimationController.SetABPhase("Idle", false)
	return {
		ok = #showcaseState.entries == 8,
		count = #showcaseState.entries,
		rigs = summary,
	}
end

-- Mesure réelle des FPS et du frametime RenderStepped sur 20 plantes (6 espèces + hybrides)
function PlantAnimationController.RunFPSBenchmark(): { [string]: any }
	local benchFolder = Instance.new("Folder")
	benchFolder.Name = "Step27_FPS_20Plants_Final"
	benchFolder.Parent = Workspace

	local origin = Vector3.new(0, 56, -210)
	local roster =
		{ "TournesolSkibidi", "PistoSigma", "NoixGigaChad", "CactusTungTung", "ChampiAcide", "BombaBrainrot" }
	local hybridOrgans = {
		Base = "TournesolSkibidi",
		Stem = "TournesolSkibidi",
		Core = "TournesolSkibidi",
		Head = "TournesolSkibidi",
		Hat = "TournesolSkibidi",
		Limbs = "BombaBrainrot",
	}

	local handles: { RigHandle } = {}
	local models: { Model } = {}
	for i = 1, 20 do
		local row = math.floor((i - 1) / 5)
		local col = (i - 1) % 5
		local isHybrid = (i % 4 == 0)
		local pId = if isHybrid then "TournesolSkibidi" else roster[((i - 1) % #roster) + 1]
		local org = if isHybrid then hybridOrgans else nil
		local m = AssetRegistry.CloneModularPlant(pId, nil, nil, nil, org)
		m:SetAttribute("PlantId", pId)
		m:PivotTo(CFrame.new(origin + Vector3.new(col * 5.0, 0, (row - 1.5) * 5.0)))
		m.Parent = benchFolder
		table.insert(models, m)
		local h = PlantAnimationController.RegisterPlantModel(m, "BlenderSlerp")
		if h then
			table.insert(handles, h)
		end
	end

	task.wait(0.5)
	local samples: { number } = {}
	local shootTick = 0
	local done = false
	local conn = RunService.RenderStepped:Connect(function(dt: number)
		if done then
			return
		end
		table.insert(samples, dt)
		shootTick += dt
		if shootTick >= 0.85 then
			shootTick = 0
			for idx, h in ipairs(handles) do
				if idx % 3 == 1 then
					PlantAnimationController.TriggerAction(h, "Shoot", nil, nil)
				end
			end
		end
	end)
	task.wait(2.5)
	done = true
	conn:Disconnect()

	for _, m in ipairs(models) do
		trackedRigs[m] = nil
		m:Destroy()
	end
	benchFolder:Destroy()

	table.sort(samples)
	local n = #samples
	local sum = 0
	for _, v in ipairs(samples) do
		sum += v
	end
	local avgDt = if n > 0 then sum / n else 0.0166
	local p95Dt = if n > 0 then samples[math.max(1, math.floor(n * 0.95))] else 0.0166
	return {
		BlenderSlerp_20Plants = {
			plants = #handles,
			frames = n,
			avgMs = math.floor(avgDt * 100000) / 100,
			p95Ms = math.floor(p95Dt * 100000) / 100,
			avgFps = math.floor((1 / math.max(0.0001, avgDt)) * 10) / 10,
		},
	}
end

-- ============================================================================
-- INITIALISATION & BOUCLE CLIENT 60 FPS (AVEC DISTANCE CULLING > 90 STUDS)
-- ============================================================================

local function hookPlantsFolder(pf: Instance)
	for _, pm in ipairs(pf:GetChildren()) do
		if pm:IsA("Model") then
			PlantAnimationController.RegisterPlantModel(pm, "BlenderSlerp")
		end
	end
	table.insert(
		activeConnections,
		pf.ChildAdded:Connect(function(child: Instance)
			if child:IsA("Model") then
				PlantAnimationController.RegisterPlantModel(child, "BlenderSlerp")
			end
		end)
	)
end

local function hookPlotModel(plotModel: Instance)
	local pf = plotModel:FindFirstChild("Plants")
	if pf then
		hookPlantsFolder(pf)
	end
	table.insert(
		activeConnections,
		plotModel.ChildAdded:Connect(function(child: Instance)
			if child.Name == "Plants" then
				hookPlantsFolder(child)
			end
		end)
	)
end

local function hookGameWorld(gw: Instance)
	-- Écoute ciblée sur Plots/*/Plants (évite de réveiller DescendantAdded sur chaque projectile/VFX/zombie)
	local plots = gw:FindFirstChild("Plots")
	if plots then
		for _, plotModel in ipairs(plots:GetChildren()) do
			hookPlotModel(plotModel)
		end
		table.insert(activeConnections, plots.ChildAdded:Connect(hookPlotModel))
	else
		table.insert(
			activeConnections,
			gw.ChildAdded:Connect(function(child: Instance)
				if child.Name == "Plots" then
					for _, plotModel in ipairs(child:GetChildren()) do
						hookPlotModel(plotModel)
					end
					table.insert(activeConnections, child.ChildAdded:Connect(hookPlotModel))
				end
			end)
		)
	end
end

function PlantAnimationController.Init(ctx: {
	LocalPlayer: Player?,
	ScreenGui: ScreenGui?,
	PlantAnimAction: BaseRemoteEvent?,
	VisualFX: RemoteEvent?,
	VFXManager: any?,
})
	for _, conn in ipairs(activeConnections) do
		conn:Disconnect()
	end
	table.clear(activeConnections)

	localPlayerRef = ctx.LocalPlayer or Players.LocalPlayer
	rootScreenGui = ctx.ScreenGui
	vfxManagerRef = ctx.VFXManager

	-- Découvre les plantes déjà présentes dans GameWorld/Plots et celles plantées ensuite (même si GameWorld réplique après Init)
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	if gameWorld then
		hookGameWorld(gameWorld)
	else
		task.spawn(function()
			local gw = Workspace:WaitForChild("GameWorld", 15)
			if gw then
				hookGameWorld(gw)
			end
		end)
	end

	-- Écoute du canal réseau UnreliableRemoteEvent (micro-batch + filtré <= 95 st côté serveur)
	if ctx.PlantAnimAction then
		table.insert(
			activeConnections,
			ctx.PlantAnimAction.OnClientEvent:Connect(function(batch: any)
				if type(batch) ~= "table" then
					return
				end
				for _, ev in ipairs(batch) do
					if type(ev) == "table" and typeof(ev.m) == "Instance" and ev.m:IsA("Model") then
						local actStr = tostring(ev.a or "Shoot")
						-- Les actions préfixées "Z" (ZBite/ZHit/ZDeath/ZBossStomp) sont gérées par ZombieAnimationController
						if string.sub(actStr, 1, 1) == "Z" then
							continue
						end
						local handle = trackedRigs[ev.m]
							or PlantAnimationController.RegisterPlantModel(ev.m, "BlenderSlerp")
						if handle then
							local burst = tonumber(ev.c) or 1
							PlantAnimationController.TriggerAction(handle, actStr, burst, nil)
							-- Audio 3D plante (propriétaire unique : Shoot & Harvest)
							local worldPos = if handle.rootPart and handle.rootPart.Parent
								then handle.rootPart.Position
								elseif handle.model.Parent then handle.model:GetPivot().Position
								else handle.worldPos
							local primarySpecies = tostring(
								handle.model:GetAttribute("Species")
									or handle.model:GetAttribute("PlantId")
									or handle.plantId
									or handle.bodySpecies
									or "PistoSigma"
							)
							local limbsAudioSpecies = tostring(
								(
									if handle.fireProfile
											and type(handle.fireProfile.sourceSpecies) == "string"
											and handle.fireProfile.sourceSpecies ~= ""
										then handle.fireProfile.sourceSpecies
										else nil
								)
									or handle.limbsAudioSpecies
									or handle.organs.Limbs
									or handle.limbsSpecies
									or primarySpecies
							)
							if actStr == "Shoot" or actStr == "Special" then
								local elemAttr = handle.model:GetAttribute("Element")
								local elem: string? = if type(elemAttr) == "string" then elemAttr else nil
								AudioManager.PlayPlantShoot(primarySpecies, elem, worldPos, burst, limbsAudioSpecies)
							elseif actStr == "Harvest" then
								AudioManager.PlayPlantHarvest(primarySpecies, worldPos)
							end
						end
					end
				end
			end)
		)
	end

	-- Écoute VisualFX "PlantMoved" pour rafraîchir immédiatement le cache worldPos (culling 90 st exact)
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	local fallbackVfx = if remotesFolder then remotesFolder:FindFirstChild("VisualFX") else nil
	local visualFxRemote: RemoteEvent? = ctx.VisualFX
		or (if fallbackVfx and fallbackVfx:IsA("RemoteEvent") then fallbackVfx else nil)
	if visualFxRemote then
		table.insert(
			activeConnections,
			visualFxRemote.OnClientEvent:Connect(function(kind: any, payload: any)
				if kind == "WaveCleared" then
					local nowClock = os.clock()
					local originPos = if type(payload) == "table" and typeof(payload.position) == "Vector3"
						then payload.position
						else nil
					for m, handle in pairs(trackedRigs) do
						if m.Parent then
							local pPos = if handle.rootPart and handle.rootPart.Parent
								then handle.rootPart.Position
								else handle.worldPos
							if not originPos or (pPos - originPos).Magnitude <= CULL_DISTANCE_STUDS then
								handle.victoryUntil = nowClock + 1.60
							end
						end
					end
					return
				end
				if kind ~= "PlantMoved" or typeof(payload) ~= "table" then
					return
				end
				local movedModel = if typeof(payload.model) == "Instance" and payload.model:IsA("Model")
					then payload.model
					else nil
				local newPos = if typeof(payload.worldPos) == "Vector3" then payload.worldPos else nil
				if movedModel then
					local handle = trackedRigs[movedModel]
					if handle then
						handle.worldPos = newPos
							or (
								if handle.rootPart and handle.rootPart.Parent
									then handle.rootPart.Position
									else movedModel:GetPivot().Position
							)
					end
					return
				end
				if newPos then
					for m, handle in pairs(trackedRigs) do
						if m.Parent then
							local rAttr = m:GetAttribute("Row")
							local cAttr = m:GetAttribute("Col")
							local matchByCoords = payload.toRow ~= nil
								and payload.toCol ~= nil
								and rAttr == payload.toRow
								and cAttr == payload.toCol
							local matchByOldPos = typeof(payload.oldPos) == "Vector3"
								and (handle.worldPos - payload.oldPos).Magnitude < 1.5
							if matchByCoords or matchByOldPos then
								handle.worldPos = newPos
							end
						end
					end
				end
			end)
		)
	end

	if stepConnection then
		stepConnection:Disconnect()
	end
	stepConnection = RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		local cam = Workspace.CurrentCamera
		if showcaseState.folder ~= nil and showcaseState.lockedCamCF ~= nil and cam then
			if cam.CameraType ~= Enum.CameraType.Scriptable then
				cam.CameraType = Enum.CameraType.Scriptable
			end
			cam.FieldOfView = showcaseState.lockedCamFov
			cam.CFrame = showcaseState.lockedCamCF
		end
		local camPos = if cam then cam.CFrame.Position else Vector3.zero
		local char = if localPlayerRef then localPlayerRef.Character else nil
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local refPos = if hrp and hrp:IsA("BasePart") then hrp.Position else camPos

		-- Lecture unique du profil Juice par frame RenderStepped (évite table.clone par rig à 60 FPS)
		local profile = JuiceConfig.GetProfile()
		local animatedCount = 0
		local culledCount = 0
		for model, handle in pairs(trackedRigs) do
			if not model.Parent then
				cleanupPlantRig(model)
				continue
			end
			local pPos = if handle.rootPart and handle.rootPart.Parent
				then handle.rootPart.Position
				else handle.worldPos
			local inStage = (showcaseState.folder ~= nil and model:IsDescendantOf(showcaseState.folder))
			if inStage or (pPos - refPos).Magnitude <= CULL_DISTANCE_STUDS then
				updateBlenderSlerpRig(handle, now, dt, profile)
				animatedCount += 1
			else
				culledCount += 1
			end
		end
		lastAnimatedRigCount = animatedCount
		lastCulledRigCount = culledCount

		-- Rattrapage périodique (0.75 s) limité aux parcelles proches (<= 115 st) pour préserver le CPU sur 20 joueurs
		scanAccumulator += dt
		if scanAccumulator >= 0.75 then
			scanAccumulator = 0
			local gw = Workspace:FindFirstChild("GameWorld")
			local plots = if gw then gw:FindFirstChild("Plots") else nil
			if plots then
				for _, plotModel in ipairs(plots:GetChildren()) do
					local plotPos: Vector3? = nil
					if plotModel:IsA("Model") then
						plotPos = if plotModel.PrimaryPart
							then plotModel.PrimaryPart.Position
							else plotModel:GetPivot().Position
					end
					if plotPos and (plotPos - refPos).Magnitude > PLOT_SCAN_RADIUS_STUDS then
						continue
					end
					local pf = plotModel:FindFirstChild("Plants")
					if pf then
						for _, pm in ipairs(pf:GetChildren()) do
							if pm:IsA("Model") and not trackedRigs[pm] and not pendingAttach[pm] then
								PlantAnimationController.RegisterPlantModel(pm, "BlenderSlerp")
							end
						end
					end
				end
			end
		end
	end)

	return PlantAnimationController
end

function PlantAnimationController.Destroy()
	if stepConnection then
		stepConnection:Disconnect()
		stepConnection = nil
	end
	for _, conn in ipairs(activeConnections) do
		conn:Disconnect()
	end
	table.clear(activeConnections)
	for model in pairs(table.clone(rigSyncConnections)) do
		cleanupPlantRig(model)
	end
	for model in pairs(table.clone(trackedRigs)) do
		cleanupPlantRig(model)
	end
	table.clear(trackedRigs)
	table.clear(pendingAttach)
	table.clear(destroyingHooked)
	table.clear(rigSyncConnections)
end

function PlantAnimationController.GetCullingStats(): { tracked: number, animated: number, culled: number }
	local total = 0
	for _ in pairs(trackedRigs) do
		total += 1
	end
	return {
		tracked = total,
		animated = lastAnimatedRigCount,
		culled = lastCulledRigCount,
	}
end

return PlantAnimationController
