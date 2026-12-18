--!strict
--[[
	================================================================================
	VFXWeedController.luau — Contrôleur Client des 10 Herbes Criardes & Arrachage
	================================================================================
	Rôle dans Brainrot Garden :
	  - Anime les 10 Mauvaises Herbes Criardes réactives à l'approche du joueur
	    (`stepReactiveWeeds`, <= 14 st, culling <= 90 st, coupé en Qualité Léger,
	    restauration exacte `0.0000 st`).
	  - Gère l'anticipation vibrante pendant le maintien du `ProximityPrompt`
	    `PullWeedPrompt` (`StepWeedHold` / `BindWeedZoneAndPrompts`), le masquage
	    immédiat local et l'éjection comique avec cri/VFX (`playWeedScreamFX`).
	================================================================================
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local AudioConfig = (require :: any)(SharedFolder:WaitForChild("AudioConfig"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))
local VFXCore = (require :: any)(script.Parent:WaitForChild("VFXCore"))

type WeedClonePartEntry = VFXCore.WeedClonePartEntry
type ActiveWeedHoldState = VFXCore.ActiveWeedHoldState
type ReactiveWeedEntry = VFXCore.ReactiveWeedEntry

local S = VFXCore.State
local VFXWeedController = {}

function VFXWeedController.getWeedWorldPivot(inst: Instance): CFrame?
	if inst:IsA("Model") then
		return inst:GetPivot()
	elseif inst:IsA("BasePart") then
		return inst.CFrame
	end
	return nil
end

function VFXWeedController.setWeedWorldPivot(inst: Instance, cf: CFrame)
	if inst:IsA("Model") then
		inst:PivotTo(cf)
	elseif inst:IsA("BasePart") then
		inst.CFrame = cf
	end
end

-- Parcours itératif via GetChildren() (évite l'allocation de GetDescendants() sur les hot paths)
function VFXWeedController.visitChildrenIterative(rootInst: Instance, visitor: (inst: Instance) -> boolean?)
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

function VFXWeedController.restoreReactiveWeedPose(entry: ReactiveWeedEntry)
	if not entry.model.Parent then
		entry.isReacting = false
		return
	end
	VFXWeedController.setWeedWorldPivot(entry.model, entry.basePivot)
	if entry.partA and entry.partA.Parent and entry.partARel then
		entry.partA.CFrame = entry.basePivot * entry.partARel
	end
	if entry.partB and entry.partB.Parent and entry.partBRel then
		entry.partB.CFrame = entry.basePivot * entry.partBRel
	end
	entry.isReacting = false
end

-- Nettoie un éventuel hold d'herbe en cours en restaurant strictement son CFrame/Pivot si non arrachée
function VFXWeedController.stopActiveWeedHold(restoreIfNotPulled: boolean)
	local hold = S.activeWeedHold
	if not hold then
		return
	end
	S.activeWeedHold = nil
	if hold.promptAncestryConn then
		hold.promptAncestryConn:Disconnect()
		hold.promptAncestryConn = nil
	end
	if hold.targetAncestryConn then
		hold.targetAncestryConn:Disconnect()
		hold.targetAncestryConn = nil
	end
	if restoreIfNotPulled and not hold.hiddenByPull and hold.target.Parent then
		local rEntry = S.reactiveWeedEntries[hold.target]
		if rEntry then
			rEntry.basePivot = hold.savedPivot
			VFXWeedController.restoreReactiveWeedPose(rEntry)
		else
			VFXWeedController.setWeedWorldPivot(hold.target, hold.savedPivot)
		end
	end
end

function VFXWeedController.resolveWeedInstanceFromPrompt(prompt: ProximityPrompt): Instance?
	local cur: Instance? = prompt.Parent
	while cur and cur ~= Workspace do
		if cur:GetAttribute("WeedId") ~= nil or (cur.Parent and cur.Parent.Name == "WeedsContainer") then
			return cur
		end
		cur = cur.Parent
	end
	return if prompt.Parent and prompt.Parent:IsA("BasePart") then prompt.Parent else nil
end

function VFXWeedController.findNearestServerWeed(worldPos: Vector3): Instance?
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
	if not best and S.activeWeedHold and S.activeWeedHold.target.Parent then
		local hPos = S.activeWeedHold.savedPivot.Position
		if (hPos - worldPos).Magnitude <= 6.0 then
			best = S.activeWeedHold.target
		end
	end
	return best
end

function VFXWeedController.hideServerWeedLocally(weedInst: Instance)
	if weedInst:IsA("BasePart") then
		weedInst.LocalTransparencyModifier = 1
	end
	VFXWeedController.visitChildrenIterative(weedInst, function(desc: Instance): boolean?
		if desc:IsA("BasePart") then
			desc.LocalTransparencyModifier = 1
		elseif desc:IsA("ProximityPrompt") or desc:IsA("ParticleEmitter") or desc:IsA("BillboardGui") then
			(desc :: any).Enabled = false
		end
		return true
	end)
end

function VFXWeedController.sanitizeWeedVisualInstance(root: Instance)
	local toDestroy: { Instance } = {}
	VFXWeedController.visitChildrenIterative(root, function(desc: Instance): boolean?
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

function VFXWeedController.createClientWeedVisualClone(
	weedId: string,
	fallbackColor: Color3,
	weedScale: number,
	startPivot: CFrame
): (Instance, { WeedClonePartEntry })
	local visual: Instance
	local cachedSanitized = if weedId ~= "" then S.sanitizedWeedTemplates[weedId] else nil
	if cachedSanitized then
		visual = cachedSanitized:Clone()
	else
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local weedsFolder = if assets then assets:FindFirstChild("Weeds") else nil
		local tpl = if weedsFolder and weedId ~= "" then weedsFolder:FindFirstChild(weedId) else nil
		if tpl and (tpl:IsA("Model") or tpl:IsA("BasePart")) then
			local baseClean = tpl:Clone()
			VFXWeedController.sanitizeWeedVisualInstance(baseClean)
			if weedId ~= "" then
				S.sanitizedWeedTemplates[weedId] = baseClean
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
	VFXWeedController.visitChildrenIterative(visual, function(desc: Instance): boolean?
		if desc:IsA("BasePart") then
			capturePart(desc)
		end
		return true
	end)

	return visual, capturedParts
end

-- Effet arrachage d'herbe qui crie (compatible Hold & ClickDetector) : masque l'instance serveur + clone client en vrille
function VFXWeedController.playWeedScreamFX(worldPos: Vector3, data: { [string]: any })
	local profile = VFXCore.getJuiceProfile()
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
	local serverWeed = VFXWeedController.findNearestServerWeed(worldPos)
	local resolvedWeedId = tostring(data.weedId or "")
	local weedScale = 1.0
	if serverWeed then
		if resolvedWeedId == "" then
			resolvedWeedId = tostring(serverWeed:GetAttribute("WeedId") or serverWeed.Name or "")
		end
		weedScale = tonumber(serverWeed:GetAttribute("WeedScale")) or 1.0
		if S.activeWeedHold and S.activeWeedHold.target == serverWeed then
			S.activeWeedHold.hiddenByPull = true
			VFXWeedController.stopActiveWeedHold(false)
		end
		if S.reactiveWeedEntries[serverWeed] then
			S.reactiveWeedEntries[serverWeed] = nil
		end
		VFXWeedController.hideServerWeedLocally(serverWeed)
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
		if (nowClock - S.lastWeedScreamAudioClock) >= 0.18 then
			S.lastWeedScreamAudioClock = nowClock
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
	VFXCore.spawnShockRingMesh(groundPos, Color3.fromRGB(130, 92, 54), 0.55, groundRingEnd, 0.30)
	VFXCore.spawnSimpleBurstRing(worldPos + Vector3.new(0, 0.5, 0), popTint, 0.6, if isCombo then 4.6 else 3.2, 0.36)
	if
		isCombo
		or resolvedWeedId == "CramponPousse"
		or resolvedWeedId == "DivaFleur"
		or resolvedWeedId == "TruffeRoi"
	then
		VFXCore.spawnImpactBurstMesh(worldPos + Vector3.new(0, 1.0, 0), popTint, 0.38, VFXCore.scaleSize(1.35), 0.24)
	end
	if resolvedWeedId == "ChocRacine" and S.currentContext.SpawnFloatingBillboard then
		S.currentContext.SpawnFloatingBillboard(worldPos + Vector3.new(0, 2.6, 0), "🧬", popTint, 20, 1.6, 0.8, false)
	end

	local _, att = VFXCore.createVFXAnchor("VFXWeedPull", worldPos + Vector3.new(0, 0.85, 0), 0.48)
	local dirtBurst = Instance.new("ParticleEmitter")
	dirtBurst.Name = "WeedDirtBurst"
	dirtBurst.Color = ColorSequence.new(Color3.fromRGB(145, 102, 58), popTint)
	dirtBurst.Size = NumberSequence.new(VFXCore.scaleSize(0.46), 0.06)
	dirtBurst.Transparency = NumberSequence.new(0.08, 1)
	dirtBurst.Lifetime = NumberRange.new(0.20, 0.36)
	dirtBurst.Speed = NumberRange.new(4.5, 9.5)
	dirtBurst.EmissionDirection = Enum.NormalId.Top
	dirtBurst.SpreadAngle = Vector2.new(85, 85)
	dirtBurst.Acceleration = Vector3.new(0, -18, 0)
	dirtBurst.LightEmission = 0.25
	dirtBurst.Enabled = false
	VFXCore.applyFlipbookIfAvailable(dirtBurst, "CartoonImpact")
	dirtBurst.Parent = att
	dirtBurst:Emit(math.min(7, VFXCore.scaleCount(if profile.mode == "A" then 3 else 7)))

	local weedPop = Instance.new("ParticleEmitter")
	weedPop.Name = "WeedSparkles"
	weedPop.Color = ColorSequence.new(Color3.new(1, 1, 1), popTint)
	weedPop.Size = NumberSequence.new(VFXCore.scaleSize(if isCombo then 0.50 else 0.38), 0.06)
	weedPop.Transparency = NumberSequence.new(0.05, 1)
	weedPop.Lifetime = NumberRange.new(0.24, 0.40)
	weedPop.Speed = NumberRange.new(4, if isCombo then 10 else 7)
	weedPop.EmissionDirection = Enum.NormalId.Top
	weedPop.SpreadAngle = Vector2.new(95, 95)
	weedPop.LightEmission = 0.85
	weedPop.Enabled = false
	VFXCore.applyFlipbookIfAvailable(weedPop, weedFlipbook)
	weedPop.Parent = att
	local isCappedWeed = (WEED_PULL_SFX[resolvedWeedId] ~= nil)
	local popCount = if isCappedWeed
		then math.min(7, VFXCore.scaleCount(if isCombo then 7 else 5))
		else VFXCore.scaleCount(if isCombo then 10 else 6)
	weedPop:Emit(popCount)

	-- 3) Clone visuel client qui part en vrille squash-stretch vers le ciel (0.38 s) puis éclate en SparkleBubble
	local spinMult = tonumber(profile.weedEjectSpinIntensity) or 0
	if spinMult <= 0.01 or not S.moduleTrove then
		return
	end

	local startPivot = CFrame.new(worldPos)
	local visualClone, cloneParts =
		VFXWeedController.createClientWeedVisualClone(resolvedWeedId, col, weedScale, startPivot)
	visualClone.Parent = VFXCore.ensureVFXRoot()

	local flightDur = 0.38
	Debris:AddItem(visualClone, flightDur + 0.08)
	local ownerTrove = S.moduleTrove
	local ejectTrove = ownerTrove:Extend()
	ejectTrove:Add(visualClone)

	local function cleanupEject()
		if S.moduleTrove == ownerTrove and ownerTrove then
			ownerTrove:Pop(ejectTrove)
		end
		ejectTrove:Destroy()
	end

	local elapsed = 0
	table.insert(S.activeRenderJobs, {
		step = function(dt: number): boolean
			if not visualClone.Parent or S.moduleTrove ~= ownerTrove then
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
				if VFXCore.tryAcquireBudget(false) then
					VFXCore.spawnCoreFlash(popPos, col, VFXCore.scaleSize(0.45), VFXCore.scaleSize(1.55), 0.16)
					local _, popAtt = VFXCore.createVFXAnchor("VFXWeedAirPop", popPos, 0.36)
					local airBurst = Instance.new("ParticleEmitter")
					airBurst.Name = "WeedAirPopSparkles"
					airBurst.Color = ColorSequence.new(Color3.new(1, 1, 1), col)
					airBurst.Size = NumberSequence.new(VFXCore.scaleSize(0.46), 0.04)
					airBurst.Transparency = NumberSequence.new(0.04, 1)
					airBurst.Lifetime = NumberRange.new(0.18, 0.32)
					airBurst.Speed = NumberRange.new(4, 10)
					airBurst.SpreadAngle = Vector2.new(180, 180)
					airBurst.Drag = 4
					airBurst.LightEmission = 0.88
					airBurst.Enabled = false
					VFXCore.applyFlipbookIfAvailable(airBurst, "SparkleBubble")
					airBurst.Parent = popAtt
					airBurst:Emit(VFXCore.scaleCount(7))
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

function VFXWeedController.stepReactiveWeeds(nowClock: number)
	local disableReaction = (S.currentQuality == "Leger") or (VFXCore.getJuiceProfile().weedHoldAnticipation == false)
	local refPos = VFXCore.getReferencePosition()
	if not refPos then
		return
	end
	for inst, entry in pairs(S.reactiveWeedEntries) do
		if not inst.Parent then
			S.reactiveWeedEntries[inst] = nil
			continue
		end
		if inst:GetAttribute("_HiddenLocally") == true then
			continue
		end
		if S.activeWeedHold and S.activeWeedHold.target == inst then
			continue
		end
		local dist = (entry.basePivot.Position - refPos).Magnitude
		if disableReaction or dist > VFXConfig.CULL_DISTANCE_STUDS then
			if entry.isReacting then
				VFXWeedController.restoreReactiveWeedPose(entry)
			end
			continue
		end
		if dist > 14 then
			-- État Idle (<= 90 st, coupé en mode Léger) : respiration et léger balancement
			entry.isReacting = true
			local idleSway = math.sin(nowClock * 1.9 + entry.seed) * 0.045
			local idleBob = (0.5 + 0.5 * math.sin(nowClock * 1.9 + entry.seed)) * 0.025
			local idleCF = entry.basePivot * CFrame.new(0, idleBob, 0) * CFrame.Angles(0, idleSway * 0.5, idleSway)
			VFXWeedController.setWeedWorldPivot(inst, idleCF)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "RonceRage" then
			-- RonceRage : tremblement furieux et poings serrés <= 14 st
			local shakeX = math.sin(t * 42.0 + entry.seed) * 0.07 * intensity
			local shakeZ = math.cos(t * 38.0 + entry.seed) * 0.07 * intensity
			local rageRoll = math.sin(t * 34.0 + entry.seed) * 0.12 * intensity
			nextPivot = entry.basePivot * CFrame.new(shakeX, 0.03 * intensity, shakeZ) * CFrame.Angles(0, 0, rageRoll)
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "CramponPousse" then
			-- CramponPousse : s'accroche obstinément au sol <= 14 st
			local brace = math.sin(t * 16.0 + entry.seed) * 0.06 * intensity
			nextPivot = entry.basePivot * CFrame.new(brace * 0.5, -0.04 * intensity, 0) * CFrame.Angles(0, brace, 0)
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "ChocRacine" then
			-- ChocRacine : mâchoire tombante + décharges rapides <= 14 st
			local zap = math.sin(t * 48.0 + entry.seed) * 0.05 * intensity
			local hop = math.abs(math.sin(t * 15.0 + entry.seed)) * 0.09 * intensity
			nextPivot = entry.basePivot * CFrame.new(zap, hop, -zap) * CFrame.Angles(zap * 1.4, 0, -zap * 1.2)
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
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
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
		elseif entry.weedType == "TruffeRoi" then
			-- TruffeRoi : inclinaison royale lente <= 14 st
			local regalTilt = math.sin(t * 2.5 + entry.seed) * 0.08 * intensity
			nextPivot = entry.basePivot
				* CFrame.new(0, 0.03 * intensity, 0)
				* CFrame.Angles(0, regalTilt, regalTilt * 0.5)
			VFXWeedController.setWeedWorldPivot(inst, nextPivot)
			if entry.partA and entry.partA.Parent and entry.partARel then
				entry.partA.CFrame = nextPivot * entry.partARel * CFrame.Angles(0, 0, regalTilt * 0.8)
			end
		end
	end
end

-- Boucle RenderStepped centrale unique (O(1) quand aucune tâche active)

-- Avance la vibration d'arrachage d'herbe en cours pendant le hold du joueur
function VFXWeedController.StepWeedHold(nowClock: number)
	if not S.activeWeedHold then
		return
	end
	local hold = S.activeWeedHold
	if not hold.prompt.Parent or not hold.target.Parent or hold.hiddenByPull then
		VFXWeedController.stopActiveWeedHold(not hold.hiddenByPull)
		return
	end
	local elapsed = nowClock - hold.holdStart
	local ramp = math.clamp(elapsed / hold.holdDuration, 0.25, 1.0)
	local vib = math.sin(elapsed * 46) * 0.09 * ramp
	local lift = 0.14 * ramp
	local nextCF = hold.savedPivot * CFrame.new(vib * 0.6, lift, -vib * 0.4) * CFrame.Angles(vib, 0, -vib * 0.85)
	VFXWeedController.setWeedWorldPivot(hold.target, nextCF)
end

-- Connecte la zone `WeedZone` et les événements `ProximityPromptService` d'arrachage
function VFXWeedController.BindWeedZoneAndPrompts()
	local gameWorld = Workspace:FindFirstChild("GameWorld")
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
		if S.reactiveWeedEntries[inst] or not inst.Parent then
			return
		end
		local wType = tostring(inst:GetAttribute("WeedType") or inst:GetAttribute("WeedId") or inst.Name or "")
		if not REACTIVE_WEED_TYPES[wType] then
			return
		end
		local basePivot = VFXWeedController.getWeedWorldPivot(inst)
		if not basePivot then
			return
		end
		local partNames = WEED_PART_NAMES[wType] or { "Arms_Leaves_L", "Arms_Leaves_R" }
		local nameA = partNames[1]
		local nameB = partNames[2]
		local rawA: BasePart? = nil
		local rawB: BasePart? = nil
		local weldedParts: { [BasePart]: boolean } = {}
		VFXWeedController.visitChildrenIterative(inst, function(desc: Instance): boolean?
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
		S.reactiveWeedEntries[inst] = entry
		if S.reactiveWeedConns[inst] then
			S.reactiveWeedConns[inst]:Disconnect()
			S.reactiveWeedConns[inst] = nil
		end
		S.reactiveWeedConns[inst] = inst.Destroying:Connect(function()
			S.reactiveWeedEntries[inst] = nil
			local c = S.reactiveWeedConns[inst]
			S.reactiveWeedConns[inst] = nil
			if c then
				c:Disconnect()
			end
		end)
	end

	local function attachWeedsContainer(container: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(container) then
			return
		end
		for _, child in ipairs(container:GetChildren()) do
			registerReactiveWeed(child)
		end
		S.moduleTrove:Connect(container.ChildAdded, function(child: Instance)
			task.defer(function()
				if S.moduleTrove and child.Parent then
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
				elseif S.moduleTrove then
					S.moduleTrove:Connect(wz.ChildAdded, function(sub: Instance)
						if sub.Name == "WeedsContainer" then
							attachWeedsContainer(sub)
						end
					end)
				end
			elseif S.moduleTrove then
				S.moduleTrove:Connect(hub.ChildAdded, function(sub: Instance)
					if sub.Name == "WeedZone" then
						local wc = sub:FindFirstChild("WeedsContainer")
						if wc then
							attachWeedsContainer(wc)
						elseif S.moduleTrove then
							S.moduleTrove:Connect(sub.ChildAdded, function(wcSub: Instance)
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
		S.moduleTrove:Connect(Workspace.ChildAdded, function(child: Instance)
			if child.Name == "GameWorld" then
				tryBindWeedZone(child)
			end
		end)
	end

	-- Anticipation client pendant le hold d'une mauvaise herbe (HoldDuration dynamique + reset strict si annulé)
	S.moduleTrove:Connect(
		ProximityPromptService.PromptButtonHoldBegan,
		function(prompt: ProximityPrompt, player: Player)
			local localPlayer = S.currentContext.LocalPlayer or Players.LocalPlayer
			if player ~= nil and localPlayer ~= nil and player ~= localPlayer then
				return
			end
			if prompt.Name ~= "PullWeedPrompt" then
				return
			end
			if VFXCore.getJuiceProfile().weedHoldAnticipation ~= true then
				return
			end
			local target = VFXWeedController.resolveWeedInstanceFromPrompt(prompt)
			if not target or not target.Parent then
				return
			end
			VFXWeedController.stopActiveWeedHold(true)

			local rEntry = S.reactiveWeedEntries[target]
			if rEntry then
				VFXWeedController.restoreReactiveWeedPose(rEntry)
			end

			local savedPivot = if rEntry then rEntry.basePivot else VFXWeedController.getWeedWorldPivot(target)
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
			S.activeWeedHold = holdState
			-- Nettoyage immédiat si le prompt ou l'herbe perd son Parent avant PromptButtonHoldEnded
			holdState.promptAncestryConn = prompt.AncestryChanged:Connect(function()
				if S.activeWeedHold == holdState and not prompt.Parent then
					VFXWeedController.stopActiveWeedHold(true)
				end
			end)
			holdState.targetAncestryConn = target.AncestryChanged:Connect(function()
				if S.activeWeedHold == holdState and not target.Parent then
					VFXWeedController.stopActiveWeedHold(false)
				end
			end)
		end
	)

	S.moduleTrove:Connect(
		ProximityPromptService.PromptButtonHoldEnded,
		function(prompt: ProximityPrompt, player: Player)
			local localPlayer = S.currentContext.LocalPlayer or Players.LocalPlayer
			if player ~= nil and localPlayer ~= nil and player ~= localPlayer then
				return
			end
			if
				S.activeWeedHold
				and (
					S.activeWeedHold.prompt == prompt
					or not S.activeWeedHold.prompt.Parent
					or not S.activeWeedHold.target.Parent
				)
			then
				VFXWeedController.stopActiveWeedHold(true)
			end
		end
	)
end

-- Nettoie toutes les poses réactives, holds en cours et templates sanitizés
function VFXWeedController.DestroyAll()
	VFXWeedController.stopActiveWeedHold(true)
	for _, entry in pairs(table.clone(S.reactiveWeedEntries)) do
		VFXWeedController.restoreReactiveWeedPose(entry)
	end
	table.clear(S.reactiveWeedEntries)
	for inst, conn in pairs(S.reactiveWeedConns) do
		conn:Disconnect()
		S.reactiveWeedConns[inst] = nil
	end
	for weedId, tpl in pairs(S.sanitizedWeedTemplates) do
		tpl:Destroy()
		S.sanitizedWeedTemplates[weedId] = nil
	end
end

return VFXWeedController
