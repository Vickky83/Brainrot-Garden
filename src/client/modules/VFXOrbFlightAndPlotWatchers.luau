--!strict
--[[
	================================================================================
	VFXOrbFlightAndPlotWatchers.luau — Vol d'Orbes Aimantés & Observateurs Parcelles
	================================================================================
	Rôle dans Brainrot Garden :
	  - Gère le vol magnétique en cloche des orbes solaires et pièces d'organes
	    vers le joueur (`launchOrbFlightToPlayer`, `SpawnOrganOrbFlight`).
	  - Attache les observateurs par parcelle (`bindPlotWatchers`) : traînées sur
	    les projectiles, pops de récolte, lueurs `HarvestReady`, étincelles de
	    cimetière (`hookGraveyardModel`) et rafraîchissement périodique
	    (`refreshAllGraveyardSparks`, `refreshAllHarvestGlows`).
	================================================================================
]]

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local VFXAssets = (require :: any)(SharedFolder:WaitForChild("VFXAssets"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local AudioManager = (require :: any)(script.Parent:WaitForChild("AudioManager"))
local VFXCore = (require :: any)(script.Parent:WaitForChild("VFXCore"))
local VFXCombatImpacts = (require :: any)(script.Parent:WaitForChild("VFXCombatImpacts"))
local VFXZombieStatus = (require :: any)(script.Parent:WaitForChild("VFXZombieStatus"))

local S = VFXCore.State
local VFXOrbFlightAndPlotWatchers = {}

function VFXOrbFlightAndPlotWatchers.getPlayerTargetRoot(targetPlayer: Player?): BasePart?
	local player = targetPlayer or S.currentContext.LocalPlayer or Players.LocalPlayer
	local char = if player then player.Character else nil
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	return nil
end

-- Anime à 60 FPS un visuel d'orbe indépendant (client-only) avec pop initial squash/stretch vers le joueur
function VFXOrbFlightAndPlotWatchers.launchOrbFlightToPlayer(
	visualPart: BasePart,
	startPos: Vector3,
	targetPlayer: Player?,
	primaryColor: Color3,
	coreColor: Color3,
	isOwner: boolean,
	orbKind: "Cash" | "Organ",
	amount: number
)
	if not S.moduleTrove then
		visualPart:Destroy()
		return
	end

	local profile = VFXCore.getJuiceProfile()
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
	visualPart.Parent = VFXCore.ensureVFXRoot()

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
		ring.Parent = VFXCore.ensureVFXRoot()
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

	if VFXCore.getPreset().allowTrails == true then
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
	sparkles.Size = NumberSequence.new(VFXCore.scaleSize(0.42), 0.04)
	sparkles.Transparency = NumberSequence.new(0.08, 1)
	sparkles.Lifetime = NumberRange.new(0.18, 0.30)
	sparkles.Rate = if S.currentQuality == "Leger" then 8 else 16
	sparkles.Speed = NumberRange.new(0.8, 2.2)
	sparkles.SpreadAngle = Vector2.new(90, 90)
	sparkles.LightEmission = 0.9
	VFXCore.applyFlipbookIfAvailable(sparkles, "SparkleBubble")
	sparkles.Parent = att0

	local initialRoot = VFXOrbFlightAndPlotWatchers.getPlayerTargetRoot(targetPlayer)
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
	local ownerModuleTrove = S.moduleTrove
	local flightTrove = ownerModuleTrove:Extend()
	flightTrove:Add(visualPart)
	if organRing then
		Debris:AddItem(organRing, duration + 0.35)
		flightTrove:Add(organRing)
	end

	local elapsed = 0
	local function cleanupFlight()
		if S.moduleTrove == ownerModuleTrove and S.moduleTrove ~= nil then
			S.moduleTrove:Pop(flightTrove)
		end
		flightTrove:Destroy()
	end
	table.insert(S.activeRenderJobs, {
		step = function(dt: number): boolean
			if not visualPart.Parent or S.moduleTrove ~= ownerModuleTrove then
				cleanupFlight()
				return false
			end
			elapsed += dt
			local u = math.clamp(elapsed / duration, 0, 1)

			local liveRoot = VFXOrbFlightAndPlotWatchers.getPlayerTargetRoot(targetPlayer)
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
				if VFXCore.tryAcquireBudget(false) then
					VFXCore.spawnCoreFlash(pos, coreColor, VFXCore.scaleSize(0.32), VFXCore.scaleSize(1.05), 0.14)
				end
				-- STRICTEMENT réservé au propriétaire local (jamais de pulse HUD sur l'orbe d'un voisin)
				if isOwner == true and S.currentContext.OnOrbHudCollect then
					S.currentContext.OnOrbHudCollect(orbKind, amount, pos)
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
function VFXOrbFlightAndPlotWatchers.hookGraveyardModel(graveyard: Instance, plotModel: Instance)
	if not S.moduleTrove or not VFXCore.markHooked(graveyard) then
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
	gSparks.Rate = if S.currentQuality == "Leger" then 3 else 7
	gSparks.Speed = NumberRange.new(1.8, 4.0)
	gSparks.EmissionDirection = Enum.NormalId.Top
	gSparks.SpreadAngle = Vector2.new(45, 45)
	gSparks.LightEmission = 0.85
	VFXCore.applyFlipbookIfAvailable(gSparks, "SparkleBubble")
	gSparks.Parent = gAtt

	local entry = {
		plot = plotModel,
		emitter = gSparks,
		pos = attachBase.Position,
	}
	table.insert(S.graveyardEntries, entry)

	local function syncGraveyard()
		if not gSparks.Parent then
			return
		end
		local active = plotModel:GetAttribute("WaveActive") == true
		gSparks.Rate = if S.currentQuality == "Leger" then 3 else 7
		gSparks.Enabled = active and VFXCore.isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
	end
	syncGraveyard()
	S.moduleTrove:Connect(plotModel:GetAttributeChangedSignal("WaveActive"), syncGraveyard)
end

-- Observe une parcelle (enfants existants + futurs via `ChildAdded`) pour projectiles, zombies, orbes, plantes et cimetière
function VFXOrbFlightAndPlotWatchers.bindPlotWatchers(plotModel: Instance)
	if not S.moduleTrove or not VFXCore.markHooked(plotModel) then
		return
	end

	local function hookProjectilesFolder(projectilesFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(projectilesFolder) then
			return
		end
		for _, existingProj in ipairs(projectilesFolder:GetChildren()) do
			VFXCombatImpacts.attachProjectileTrail(existingProj)
		end
		S.moduleTrove:Connect(projectilesFolder.ChildAdded, function(child: Instance)
			VFXCombatImpacts.attachProjectileTrail(child)
		end)
	end

	local function hookZombiesFolder(zombiesFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(zombiesFolder) then
			return
		end
		local plotOwnerUid = tonumber(plotModel:GetAttribute("OwnerUserId"))
		for _, existingZombie in ipairs(zombiesFolder:GetChildren()) do
			VFXZombieStatus.watchZombieModel(existingZombie, false, plotOwnerUid)
		end
		S.moduleTrove:Connect(zombiesFolder.ChildAdded, function(child: Instance)
			VFXZombieStatus.watchZombieModel(child, true, tonumber(plotModel:GetAttribute("OwnerUserId")))
		end)
	end

	local function watchOrbPart(orbInst: Instance)
		if not orbInst:IsA("BasePart") or not S.moduleTrove or not VFXCore.markHooked(orbInst) then
			return
		end

		local orbTrove = S.moduleTrove:Extend()
		local launched = false

		local function tryLaunchMagnetFlight()
			if launched or not orbInst.Parent or orbInst:GetAttribute("Magnetizing") ~= true then
				return
			end

			local localPlayer = S.currentContext.LocalPlayer or Players.LocalPlayer
			local localUserId = if localPlayer then localPlayer.UserId else 0
			local ownerId = tonumber(orbInst:GetAttribute("OwnerUserId"))
			local isOwner = (ownerId ~= nil and ownerId == localUserId)
			local withinRange = VFXCore.isWithinDistance(orbInst.Position, VFXConfig.CULL_DISTANCE_STUDS)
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
			if isGolden and VFXCore.tryAcquireBudget(false) then
				local _, gAtt = VFXCore.createVFXAnchor("VFXTrefleOrbShimmer", orbInst.Position, 0.34)
				local shimmer = Instance.new("ParticleEmitter")
				shimmer.Name = "GoldenOrbShimmer"
				shimmer.Color = ColorSequence.new(coreCol, primaryCol)
				shimmer.Size = NumberSequence.new(VFXCore.scaleSize(0.36), 0.04)
				shimmer.Transparency = NumberSequence.new(0.08, 1)
				shimmer.Lifetime = NumberRange.new(0.18, 0.30)
				shimmer.Speed = NumberRange.new(2.2, 4.8)
				shimmer.SpreadAngle = Vector2.new(95, 95)
				shimmer.LightEmission = 0.85
				shimmer.Enabled = false
				VFXCore.applyFlipbookIfAvailable(shimmer, "SparkleBubble")
				shimmer.Parent = gAtt
				shimmer:Emit(math.min(4, VFXCore.scaleCount(4)))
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
			VFXOrbFlightAndPlotWatchers.launchOrbFlightToPlayer(
				visualClone,
				orbInst.Position,
				targetPlayer or localPlayer,
				primaryCol,
				coreCol,
				isOwner,
				"Cash",
				orbAmount
			)

			if S.moduleTrove then
				S.moduleTrove:Pop(orbTrove)
			end
			orbTrove:Destroy()
		end

		orbTrove:Connect(orbInst:GetAttributeChangedSignal("Magnetizing"), tryLaunchMagnetFlight)
		orbTrove:Connect(orbInst.Destroying, function()
			S.hookedInstances[orbInst] = nil
			if S.moduleTrove then
				S.moduleTrove:Pop(orbTrove)
			end
			orbTrove:Destroy()
		end)
		tryLaunchMagnetFlight()
	end

	local function hookOrbsFolder(orbsFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(orbsFolder) then
			return
		end
		for _, existingOrb in ipairs(orbsFolder:GetChildren()) do
			watchOrbPart(existingOrb)
		end
		S.moduleTrove:Connect(orbsFolder.ChildAdded, function(child: Instance)
			if child:IsA("BasePart") then
				if VFXCore.isWithinDistance(child.Position) and VFXCore.tryAcquireBudget(false) then
					-- Pop d'apparition d'Orbe Solaire
					VFXCore.spawnCoreFlash(child.Position, Color3.fromRGB(255, 224, 72), 0.6, 2.2, 0.24)
					local _, att = VFXCore.createVFXAnchor("VFXOrbSpawnPop", child.Position, 0.36)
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
					VFXCore.applyFlipbookIfAvailable(pop, "SparkleBubble")
					pop.Parent = att
					pop:Emit(VFXCore.scaleCount(4))
				end
				watchOrbPart(child)
			end
		end)
	end

	local function watchPlantModel(plantInst: Instance)
		if not plantInst:IsA("Model") or not S.moduleTrove or not VFXCore.markHooked(plantInst) then
			return
		end

		local plantTrove = S.moduleTrove:Extend()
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
			local enabled = ready and VFXCore.isWithinDistance(glowEntry.pos, VFXConfig.CULL_DISTANCE_STUDS)
			glowEntry.emitter.Rate = if S.currentQuality == "Leger" then 2 else 4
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
			sparkles.Rate = if S.currentQuality == "Leger" then 2 else 4
			sparkles.Speed = NumberRange.new(0.6, 1.5)
			sparkles.EmissionDirection = Enum.NormalId.Top
			sparkles.SpreadAngle = Vector2.new(65, 65)
			sparkles.LightEmission = 0.85
			sparkles.Enabled = false
			VFXCore.applyFlipbookIfAvailable(sparkles, "SparkleBubble")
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
			table.insert(S.harvestGlowEntries, glowEntry)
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
			S.hookedInstances[plantInst] = nil
			if glowEntry then
				for idx = #S.harvestGlowEntries, 1, -1 do
					if S.harvestGlowEntries[idx] == glowEntry then
						table.remove(S.harvestGlowEntries, idx)
						break
					end
				end
				glowEntry = nil
			end
			if S.moduleTrove then
				S.moduleTrove:Pop(plantTrove)
			end
			plantTrove:Destroy()
		end)
	end

	local function hookPlantsFolder(plantsFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(plantsFolder) then
			return
		end
		for _, existingPlant in ipairs(plantsFolder:GetChildren()) do
			watchPlantModel(existingPlant)
		end
		S.moduleTrove:Connect(plantsFolder.ChildAdded, function(child: Instance)
			watchPlantModel(child)
		end)
	end

	local function hookEnvironmentFolder(envFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(envFolder) then
			return
		end
		local existingGraveyard = envFolder:FindFirstChild("Graveyard")
		if existingGraveyard then
			VFXOrbFlightAndPlotWatchers.hookGraveyardModel(existingGraveyard, plotModel)
		end
		S.moduleTrove:Connect(envFolder.ChildAdded, function(sub: Instance)
			if sub.Name == "Graveyard" then
				VFXOrbFlightAndPlotWatchers.hookGraveyardModel(sub, plotModel)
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
	S.moduleTrove:Connect(plotModel.ChildAdded, handlePlotChild)
end

function VFXOrbFlightAndPlotWatchers.refreshAllGraveyardSparks()
	for idx = #S.graveyardEntries, 1, -1 do
		local entry = S.graveyardEntries[idx]
		if not entry.plot.Parent or not entry.emitter.Parent then
			table.remove(S.graveyardEntries, idx)
		else
			local active = entry.plot:GetAttribute("WaveActive") == true
			entry.emitter.Rate = if S.currentQuality == "Leger" then 3 else 7
			entry.emitter.Enabled = active and VFXCore.isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
		end
	end
end

function VFXOrbFlightAndPlotWatchers.refreshAllHarvestGlows()
	for idx = #S.harvestGlowEntries, 1, -1 do
		local entry = S.harvestGlowEntries[idx]
		if not entry.plant.Parent or not entry.emitter.Parent or not entry.light.Parent then
			table.remove(S.harvestGlowEntries, idx)
		else
			local ready = entry.plant:GetAttribute("HarvestReady") == true
			local enabled = ready and VFXCore.isWithinDistance(entry.pos, VFXConfig.CULL_DISTANCE_STUDS)
			entry.emitter.Rate = if S.currentQuality == "Leger" then 2 else 4
			entry.emitter.Enabled = enabled
			entry.light.Enabled = enabled
		end
	end
end

-- API Publique : définit la qualité VFX ("Eleve" | "Leger")

function VFXOrbFlightAndPlotWatchers.SpawnOrganOrbFlight(originPos: Vector3, organParts: number)
	if not S.moduleTrove or typeof(originPos) ~= "Vector3" then
		return
	end
	if not VFXCore.isWithinDistance(originPos, VFXConfig.CULL_DISTANCE_STUDS) then
		return
	end
	local count = math.min(3, math.max(0, math.floor(tonumber(organParts) or 0)))
	if count <= 0 then
		return
	end

	AudioManager.Play3D("Organ_Collect", originPos)
	local cyanPrimary = Color3.fromRGB(70, 228, 255)
	local cyanCore = Color3.fromRGB(220, 252, 255)
	local targetPlayer = S.currentContext.LocalPlayer or Players.LocalPlayer

	for i = 1, count do
		if not VFXCore.tryAcquireBudget(false) then
			break
		end
		local offset = Vector3.new((i - (count + 1) * 0.5) * 0.95, 1.3 + (i * 0.18), (i % 2 - 0.5) * 0.55)
		local startPos = originPos + offset
		task.delay((i - 1) * 0.06, function()
			if not S.moduleTrove then
				return
			end
			local orb = Instance.new("Part")
			orb.Name = "ClientOrganOrbVisual"
			orb.Shape = Enum.PartType.Ball
			orb.Material = Enum.Material.Neon
			orb.Color = cyanPrimary
			orb.Size = Vector3.new(0.85, 0.85, 0.85)
			local amountOnArrive = if i == 1 then math.max(1, math.floor(tonumber(organParts) or 1)) else 0
			VFXOrbFlightAndPlotWatchers.launchOrbFlightToPlayer(
				orb,
				startPos,
				targetPlayer,
				cyanPrimary,
				cyanCore,
				true,
				"Organ",
				amountOnArrive
			)
		end)
	end
end

-- API Publique : poussière de sprint zombie ("Eleve" uniquement, rate-limitée)

-- Attache les observateurs sur le dossier `GameWorld.Plots` (gère aussi l'arrivée tardive en streaming)
function VFXOrbFlightAndPlotWatchers.AttachPlotsRoot()
	local function attachPlotsFolder(plotsFolder: Instance)
		if not S.moduleTrove or not VFXCore.markHooked(plotsFolder) then
			return
		end
		for _, plotModel in ipairs(plotsFolder:GetChildren()) do
			VFXOrbFlightAndPlotWatchers.bindPlotWatchers(plotModel)
		end
		S.moduleTrove:Connect(plotsFolder.ChildAdded, function(plotModel: Instance)
			VFXOrbFlightAndPlotWatchers.bindPlotWatchers(plotModel)
		end)
	end

	local gameWorld = Workspace:FindFirstChild("GameWorld")
	if gameWorld then
		local plots = gameWorld:FindFirstChild("Plots")
		if plots then
			attachPlotsFolder(plots)
		else
			S.moduleTrove:Connect(gameWorld.ChildAdded, function(child: Instance)
				if child.Name == "Plots" then
					attachPlotsFolder(child)
				end
			end)
		end
	else
		S.moduleTrove:Connect(Workspace.ChildAdded, function(child: Instance)
			if child.Name == "GameWorld" then
				local plots = child:FindFirstChild("Plots")
				if plots then
					attachPlotsFolder(plots)
				else
					S.moduleTrove:Connect(child.ChildAdded, function(sub: Instance)
						if sub.Name == "Plots" then
							attachPlotsFolder(sub)
						end
					end)
				end
			end
		end)
	end
end

return VFXOrbFlightAndPlotWatchers
