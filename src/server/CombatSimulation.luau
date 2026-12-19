--!strict
--[[
	================================================================================
	CombatSimulation.luau — Boucle de Combat, Projectiles, Zombies & Fin de Vague
	================================================================================
	Rôle dans Brainrot Garden :
	  - Simule chaque parcelle à chaque tick Heartbeat (`tickPlot`, `tickPlant`) :
	      * récolte douce & orbes aimantés (`softHarvestPlant`, `spawnCashOrb`, `collectOrb`),
	      * tirs multi-sockets & projectiles signatures (`firePlantProjectile`,
	        `createSignatureProjectilePart`),
	      * file d'apparition & IA zombies (`buildWaveSpawnQueue`, `spawnZombieForPlot`,
	        `applyDirectZombieDamage`, `killZombie`, `tryTriggerSummon`),
	      * lancement, victoire, défaite & aperçu de vague (`startNextWaveForState`,
	        `BuildNextWavePreview`).
	  - Enregistre les 9 callbacks dans `CombatTypes.State.abilityHelpers` pour
	    `PlantAbilities` et `ZombieAbilities`.
	================================================================================
]]

local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local CombatVFXBatcher = require(script.Parent:WaitForChild("CombatVFXBatcher"))
local PlantVisualsAndTools = require(script.Parent:WaitForChild("PlantVisualsAndTools"))
local PlantGridAndInspect = require(script.Parent:WaitForChild("PlantGridAndInspect"))

type PlotRuntimeState = CombatTypes.PlotRuntimeState
type PlantRuntime = CombatTypes.PlantRuntime
type ZombieRuntime = CombatTypes.ZombieRuntime
type ProjectileRuntime = CombatTypes.ProjectileRuntime
type OrbRuntime = CombatTypes.OrbRuntime
type SpawnQueueItem = CombatTypes.SpawnQueueItem

local S = CombatTypes.State
local CombatSimulation = {}

function CombatSimulation.collectOrb(state: PlotRuntimeState, orbIndex: number, suppressNetwork: boolean?): number
	local orb = state.orbs[orbIndex]
	if not orb then
		return 0
	end
	local profile = S.ctx.ProfileStore.GetProfile(state.owner)
	local orbAmount = if profile then S.ctx.QuestService.ApplyCodexCashBonus(profile, orb.value) else orb.value
	-- Bonus serveur +10 % non cumulable lorsque la vague active a été lancée via le bouton inter-vagues
	local econ = S.ctx.GameConfig and S.ctx.GameConfig.ECONOMY
	local bonusRate = tonumber(econ and econ.NEXT_WAVE_GOLD_BONUS_RATE) or 0.10
	local bonusMult = math.clamp(state.waveGoldBonusMult or 1.0, 1.0, 1.0 + bonusRate)
	if bonusMult > 1.0 and orbAmount > 0 then
		orbAmount = math.max(1, math.round(orbAmount * bonusMult))
	end
	if profile then
		profile.cash += orbAmount
	end
	local pos = orb.part.Position
	if orb.part.Parent then
		orb.part:Destroy()
	end
	table.remove(state.orbs, orbIndex)

	if suppressNetwork ~= true then
		S.ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
			amount = orbAmount,
			position = pos,
			orbKind = if orb.isGolden then "Golden" else "Cash",
		})
		S.ctx.PushGameState(state.owner, "fast")
	end
	return orbAmount
end

function CombatSimulation.getCustomPropTemplate(propName: string): BasePart?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local props = if assets then assets:FindFirstChild("Props") else nil
	local tpl = if props then props:FindFirstChild(propName) else nil
	if tpl and tpl:IsA("BasePart") and tpl:GetAttribute("IsCustomBlenderAsset") == true then
		return tpl
	end
	return nil
end

function CombatSimulation.spawnCashOrb(
	state: PlotRuntimeState,
	localX: number,
	localZ: number,
	value: number,
	isBig: boolean?,
	isGolden: boolean?,
	isSoftHarvest: boolean?
)
	if value <= 0 then
		return
	end
	-- Utilise le médaillon solaire 3D Blender si présent (secours sphère Neon sinon)
	local orbPart: BasePart
	local customOrb = CombatSimulation.getCustomPropTemplate("SunOrbTemplate")
	if customOrb then
		orbPart = customOrb:Clone()
		orbPart.Name = if isBig then "BigTreasureCashOrb" else "BrainCashOrb"
		if isBig then
			orbPart.Size = customOrb.Size * 1.4
		end
	else
		local fallbackOrb = Instance.new("Part")
		fallbackOrb.Name = if isBig then "BigTreasureCashOrb" else "BrainCashOrb"
		fallbackOrb.Shape = Enum.PartType.Ball
		fallbackOrb.Size = if isBig then Vector3.new(2.4, 2.4, 2.4) else Vector3.new(1.6, 1.6, 1.6)
		fallbackOrb.Material = Enum.Material.Neon
		fallbackOrb.Color = if isGolden
			then Color3.fromRGB(255, 224, 54)
			elseif isBig then Color3.fromRGB(255, 235, 75)
			else Color3.fromRGB(255, 215, 65)
		orbPart = fallbackOrb
	end
	orbPart.Anchored = true
	orbPart.CanCollide = false
	orbPart.CanQuery = false
	orbPart.CanTouch = false
	orbPart.CastShadow = false
	orbPart:SetAttribute("OwnerUserId", if state.owner then state.owner.UserId else 0)
	orbPart:SetAttribute("OrbValue", value)
	orbPart:SetAttribute("IsGolden", isGolden == true)
	orbPart:SetAttribute("Magnetizing", false)
	orbPart.CFrame = state.plot.originCFrame * CFrame.new(localX, if isBig then 2.1 else 1.8, localZ)
	orbPart.Parent = CombatTypes.getOrbsParent(state.plot)

	local orbLifetime = tonumber(S.ctx.GameConfig.ECONOMY and S.ctx.GameConfig.ECONOMY.ORB_LIFETIME) or 18
	table.insert(state.orbs, {
		localX = localX,
		localZ = localZ,
		value = value,
		lifeTimer = orbLifetime,
		part = orbPart,
		isGolden = isGolden == true,
		isSoftHarvest = isSoftHarvest == true,
		attracting = false,
		attractTimer = 0,
	})
end

function CombatSimulation.killZombie(
	state: PlotRuntimeState,
	zombieIndex: number,
	killBonus: number?,
	weatherMod: { [string]: any }?
)
	local zombie = state.zombies[zombieIndex]
	if not zombie then
		return
	end

	local worldPos = if zombie.model and zombie.model.PrimaryPart
		then zombie.model.PrimaryPart.Position
		else (state.plot.originCFrame * CFrame.new(zombie.localX, 2.2, zombie.localZ)).Position
	if S.ZombieAbilities and type(S.ZombieAbilities.OnDeath) == "function" then
		S.ZombieAbilities.OnDeath(S.abilityHelpers, state, zombie)
	end
	CombatVFXBatcher.queueCombatVFX(state, "D", worldPos, nil, nil, { z = zombie.typeId })
	PlantVisualsAndTools.addJuiceGauge(state, PlantVisualsAndTools.getJuiceConfig().gainPerKill, true)

	if zombie.model and zombie.model.Parent then
		-- Coupe les états visuels élémentaires dès la mort du zombie
		zombie.model:SetAttribute("IsBurning", false)
		zombie.model:SetAttribute("IsFrozen", false)
		-- Joue l'animation de chute Blender (0.85 s) sur les zombies riggés avant nettoyage Debris
		if zombie.model:GetAttribute("IsArmatureRigged") == true then
			zombie.model:SetAttribute("IsDead", true)
			CombatVFXBatcher.queueZombieAnimAction(state, zombie.model, "ZDeath")
			Debris:AddItem(zombie.model, 0.85)
		else
			zombie.model:Destroy()
		end
	end
	table.remove(state.zombies, zombieIndex)

	local isBigOrb = zombie.isTreasure == true
	local rewardMult = if weatherMod and tonumber(weatherMod.zombieRewardMult)
		then tonumber(weatherMod.zombieRewardMult) :: number
		else 1.0
	local orbMult = if weatherMod and tonumber(weatherMod.orbMultiplier)
		then tonumber(weatherMod.orbMultiplier) :: number
		else 1.0
	local totalDrop = math.round((zombie.reward * rewardMult + (killBonus or 0)) * orbMult)
	if isBigOrb then
		totalDrop = math.max(80, totalDrop)
	end
	CombatSimulation.spawnCashOrb(state, zombie.localX, zombie.localZ, totalDrop, isBigOrb)

	-- Coffre de Boss « 1 graine parmi 3 » ou tirage de Capsule Graine Rare
	if zombie.typeId == "ZombieBoss" and state.owner.Parent and S.ctx.BossService then
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			S.ctx.BossService.OpenBossChest(state.owner, profile, math.max(1, state.wave))
		end
		S.ctx.Remotes.VisualFX:FireClient(
			state.owner,
			"BossBarUpdate",
			S.ctx.BossService.BuildBossBarPayload(state) or { active = false }
		)
	elseif zombie.typeId == "ZombieTitanChantier" and state.owner.Parent then
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + 1
			S.ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
				message = "🚧 Titan du Chantier vaincu ! +1 ⚙️ Pièce d'Organe !",
				color = Color3.fromRGB(255, 198, 65),
				sound = "QuestClaim",
			})
			if type(S.ctx.PushGameState) == "function" then
				S.ctx.PushGameState(state.owner, "fast")
			end
		end
		if S.ctx.BossService then
			S.ctx.Remotes.VisualFX:FireClient(
				state.owner,
				"BossBarUpdate",
				S.ctx.BossService.BuildBossBarPayload(state) or { active = false }
			)
		end
	end

	-- Tirage de Capsule Graine Rare pour tout zombie hors ZombieBoss (y compris ZombieTitanChantier : 85 %)
	if zombie.typeId ~= "ZombieBoss" and state.owner.Parent and S.ctx.LootCapsuleService then
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			local rebirthCount = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
			local rebirthLuck = if type(S.ctx.GameConfig.GetRebirthLuckBonus) == "function"
				then (tonumber(S.ctx.GameConfig.GetRebirthLuckBonus(rebirthCount)) or 0)
				else 0
			local baseWeatherCapsule = if weatherMod then (tonumber(weatherMod.capsuleBonus) or 0) else 0
			local totalCapsuleBonus = baseWeatherCapsule + rebirthLuck
			local weatherBonus = if weatherMod or rebirthLuck > 0
				then {
					capsuleBonus = if totalCapsuleBonus > 0 then totalCapsuleBonus else nil,
					boostCategory = if weatherMod then weatherMod.boostCategory else nil,
				}
				else nil
			S.ctx.LootCapsuleService.TryDropCapsule(
				state.owner,
				profile,
				zombie.typeId,
				math.max(1, state.wave),
				worldPos,
				{
					GeneticsService = S.ctx.GeneticsService,
					VisualFXRemote = S.ctx.Remotes.VisualFX,
					PushGameState = S.ctx.PushGameState,
				},
				zombie.forceCapsuleOnKill == true,
				weatherBonus
			)
		end
	end
end

function CombatSimulation.createSignatureProjectilePart(kind: string, projColor: Color3): BasePart
	-- Utilise le projectile 3D Blender calibré correspondant (Pea, DeagleBullet, AcidGlob, Dynamite)
	local customProj = CombatSimulation.getCustomPropTemplate("Projectile_" .. kind)
		or CombatSimulation.getCustomPropTemplate("Projectile_Pea")
	if customProj then
		local clone = customProj:Clone()
		clone.Name = "Projectile_" .. kind
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CastShadow = false
		return clone
	end

	local projPart = Instance.new("Part")
	projPart.Name = "Projectile_" .. kind
	projPart.Anchored = true
	projPart.CanCollide = false
	projPart.CanQuery = false
	projPart.CanTouch = false
	projPart.CastShadow = false

	if kind == "Dynamite" then
		projPart.Shape = Enum.PartType.Cylinder
		projPart.Size = Vector3.new(1.3, 0.36, 0.36)
		projPart.Color = Color3.fromRGB(226, 36, 36)
		projPart.Material = Enum.Material.SmoothPlastic
		local spark = Instance.new("Part")
		spark.Name = "FuseSpark"
		spark.Shape = Enum.PartType.Ball
		spark.Size = Vector3.new(0.4, 0.4, 0.4)
		spark.Color = Color3.fromRGB(255, 200, 55)
		spark.Material = Enum.Material.Neon
		-- Désancré + Massless afin que WeldConstraint suive dynamiquement projPart.CFrame
		spark.Anchored = false
		spark.Massless = true
		spark.CanCollide = false
		spark.CanQuery = false
		spark.CanTouch = false
		spark.CastShadow = false
		spark.CFrame = projPart.CFrame * CFrame.new(0.7, 0.15, 0)
		spark.Parent = projPart
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = projPart
		weld.Part1 = spark
		weld.Parent = projPart
	elseif kind == "DeagleBullet" then
		projPart.Shape = Enum.PartType.Block
		projPart.Size = Vector3.new(1.35, 0.22, 0.22)
		projPart.Color = Color3.fromRGB(255, 215, 75)
		projPart.Material = Enum.Material.Neon
	elseif kind == "AcidGlob" then
		projPart.Shape = Enum.PartType.Ball
		projPart.Size = Vector3.new(0.95, 0.95, 0.95)
		projPart.Color = Color3.fromRGB(165, 255, 55)
		projPart.Material = Enum.Material.Neon
	else
		projPart.Shape = Enum.PartType.Ball
		projPart.Size = Vector3.new(0.95, 0.95, 0.95)
		projPart.Color = projColor
		projPart.Material = Enum.Material.Neon
	end

	return projPart
end

function CombatSimulation.firePlantProjectile(
	state: PlotRuntimeState,
	plant: PlantRuntime,
	xOffset: number,
	shotIndex: number?
)
	local sIdx = shotIndex or 1
	local profile = plant.cachedFireProfile
	if not profile then
		profile = if S.PlantAssembler and type(S.PlantAssembler.ResolveFireProfile) == "function"
			then S.PlantAssembler.ResolveFireProfile(plant.model, plant.plantId, plant.organs)
			else nil
		if profile then
			plant.cachedFireProfile = profile
		end
	end

	local sockets = if profile
			and type(profile.sockets) == "table"
			and #profile.sockets > 0
		then profile.sockets
		else { "Muzzle" }
	local socketTag = sockets[((sIdx - 1) % #sockets) + 1]
	local projKind = if profile then tostring(profile.projectileKind) else "Pea"
	local fireStyle = if profile then tostring(profile.style) else "pea_straight"

	local isGrowDone = (plant.model ~= nil and plant.model:GetAttribute("GrowDone") == true)
	if isGrowDone and plant.cachedMuzzleGrowVerified ~= true then
		plant.cachedMuzzleOffsets = {}
		plant.cachedMuzzleGrowVerified = true
	end

	local muzzleWorld: Vector3
	local cachedMap = if isGrowDone then plant.cachedMuzzleOffsets else nil
	local cachedLocal = if cachedMap then cachedMap[socketTag] else nil
	if cachedLocal and plant.model and plant.model.Parent then
		muzzleWorld = plant.model:GetPivot():PointToWorldSpace(cachedLocal)
	else
		local fallbackWorld = state.plot.originCFrame * CFrame.new(plant.localX + 1.5, 2.5, plant.localZ)
		muzzleWorld = if type(S.ctx.AssetRegistry.GetFireSocketWorldPosition) == "function"
			then S.ctx.AssetRegistry.GetFireSocketWorldPosition(plant.model, socketTag, fallbackWorld)
			else S.ctx.AssetRegistry.GetMuzzleWorldPosition(plant.model, fallbackWorld)
		if isGrowDone and cachedMap and plant.model and plant.model.Parent then
			cachedMap[socketTag] = plant.model:GetPivot():PointToObjectSpace(muzzleWorld)
		end
	end
	local muzzleLocal = state.plot.originCFrame:PointToObjectSpace(muzzleWorld)
	local startX = math.max(plant.localX + 0.6, muzzleLocal.X) + xOffset
	local startY = math.max(1.8, muzzleLocal.Y)

	local projPart = CombatSimulation.createSignatureProjectilePart(projKind, plant.projectileColor)
	-- Attributs VFX côté client : utilise `profile.sourceSpecies` pour refléter l'arme (`Limbs`) sur les hybrides
	local fireSpecies = if profile
			and type(profile.sourceSpecies) == "string"
			and profile.sourceSpecies ~= ""
		then profile.sourceSpecies
		else plant.plantId
	projPart:SetAttribute("ProjKind", projKind)
	projPart:SetAttribute("Element", plant.element)
	projPart:SetAttribute("ProjColor", plant.projectileColor)
	projPart:SetAttribute("Species", fireSpecies)
	projPart.CFrame = state.plot.originCFrame * CFrame.new(startX, startY, plant.localZ)
	projPart.Parent = CombatTypes.getProjectilesParent(state.plot)

	local dmgMult = if S.PlantAbilities and type(S.PlantAbilities.GetDamageMultiplier) == "function"
		then S.PlantAbilities.GetDamageMultiplier(plant, os.clock())
		else 1.0
	local scaledDamage = math.max(1, math.round(plant.damage * dmgMult))

	local isArc = (fireStyle == "lob_parabolic" or fireStyle == "acid_dual_arc")
	local targetX: number? = nil
	local arcDuration: number? = nil
	local arcHeight: number? = nil
	if isArc then
		-- Cloche dynamique ciblée sur le 1er zombie de la ligne (~0.45 s pour BombaBrainrot)
		local bestDist = math.huge
		local chosenZombie: ZombieRuntime? = nil
		for _, z in ipairs(state.zombies) do
			if z.row == plant.row and z.localX >= (plant.localX - 1) then
				local d = z.localX - plant.localX
				if d < bestDist then
					bestDist = d
					chosenZombie = z
				end
			end
		end
		arcDuration = if fireStyle == "lob_parabolic" then 0.45 else 0.28
		arcHeight = if fireStyle == "lob_parabolic" then 5.8 else 1.8
		local predShift = if chosenZombie then math.min(2.4, chosenZombie.speed * (arcDuration :: number) * 0.45) else 0
		targetX = if chosenZombie then math.max(startX + 1.5, chosenZombie.localX - predShift) else (startX + 16)
	end

	if sIdx == 1 then
		local animBurst = math.max(plant.shotsPerVolley or 1, if profile then (profile.burstCount or 1) else 1)
		CombatVFXBatcher.queuePlantAnimAction(state, plant, "Shoot", animBurst)
	end

	local laneKillBonus = if S.PlantAbilities and type(S.PlantAbilities.GetLaneEconomyAura) == "function"
		then select(1, S.PlantAbilities.GetLaneEconomyAura(state, plant.row))
		else 0
	local priorityTarget: ZombieRuntime? = if S.PlantAbilities
			and type(S.PlantAbilities.SelectPriorityTarget) == "function"
		then S.PlantAbilities.SelectPriorityTarget(state, plant)
		else nil
	local isSniperShot = plant.plantId == "BambouSniper"
		or (
			type(plant.organs) == "table"
			and (plant.organs.Limbs == "BambouSniper" or plant.organs.Head == "BambouSniper")
		)

	table.insert(state.projectiles, {
		row = plant.row,
		localX = startX,
		localZ = plant.localZ,
		speed = plant.projectileSpeed,
		damage = scaledDamage,
		element = plant.element,
		trait = plant.trait,
		pierceLeft = plant.pierceCount,
		splashRadius = plant.splashRadius,
		killBonus = plant.killBonus + laneKillBonus,
		color = plant.projectileColor,
		hitSet = {},
		part = projPart,
		isArc = isArc,
		arcElapsed = 0,
		arcDuration = arcDuration,
		arcHeight = arcHeight,
		startLocalX = startX,
		startLocalY = startY,
		targetLocalX = targetX,
		kind = projKind,
		species = fireSpecies,
		slowFactor = plant.slowFactor,
		slowDuration = plant.slowDuration,
		synergyModifiers = plant.synergyModifiers,
		priorityTarget = if isSniperShot then priorityTarget else nil,
		isPopcornStun = plant.nextShotPopcornStun == true,
		stunDuration = tonumber(plant.cfg and plant.cfg.stunDuration) or nil,
		stunImmunitySec = tonumber(plant.cfg and plant.cfg.stunImmunitySec) or nil,
		gelZoneAmplify = tonumber(plant.cfg and plant.cfg.gelZoneAmplify) or nil,
		antiHealDuration = tonumber(plant.cfg and plant.cfg.antiHealDuration) or nil,
	})
end

function CombatSimulation.buildWaveSpawnQueue(waveNumber: number): ({ SpawnQueueItem }, number, number)
	local waveDef = S.ctx.GameConfig.GetWaveDefinition(waveNumber)
	local queue: { SpawnQueueItem } = {}
	for i, zombieId in ipairs(waveDef.zombies) do
		table.insert(queue, {
			typeId = zombieId,
			delayAfterPrev = if i == 1 then 0.5 else waveDef.spawnInterval,
		})
	end
	return queue, waveDef.clearBonus, waveDef.hpMultiplier
end

function CombatSimulation.spawnZombieForPlot(
	state: PlotRuntimeState,
	typeId: string,
	forcedRow: number?,
	forcedLocalX: number?,
	customMaxHp: number?,
	skipMutations: boolean?,
	scaleOverride: number?
): ZombieRuntime?
	local profile = S.ctx.ProfileStore.GetProfile(state.owner)
	if not profile then
		return nil
	end

	local GameConfig = S.ctx.GameConfig
	local unlockedRows: { number } = {}
	for r = 1, CombatTypes.getGridRows() do
		if GameConfig.GRID.IsRowUnlocked(r, profile.unlockedParcelTier) == true then
			table.insert(unlockedRows, r)
		end
	end
	if #unlockedRows == 0 then
		return nil
	end

	local row: number
	if forcedRow and forcedRow >= 1 and forcedRow <= CombatTypes.getGridRows() then
		if GameConfig.GRID.IsRowUnlocked(forcedRow, profile.unlockedParcelTier) == true then
			row = forcedRow
		else
			-- Garde-fou : rabat toute ligne verrouillée (ZombieRuche / forcedRow) sur la ligne débloquée la plus proche
			local closestRow = unlockedRows[1]
			local bestDist = math.abs(closestRow - forcedRow)
			for i = 2, #unlockedRows do
				local cand = unlockedRows[i]
				local dist = math.abs(cand - forcedRow)
				if dist < bestDist then
					bestDist = dist
					closestRow = cand
				end
			end
			row = closestRow
		end
	else
		row = unlockedRows[math.random(1, #unlockedRows)]
	end
	local rowLocalZ = CombatTypes.getRowLocalZ(state.plot, row)
	local spawnX = if forcedLocalX ~= nil then forcedLocalX else S.plotSpawnX

	local cfg = (GameConfig.ZOMBIES and GameConfig.ZOMBIES[typeId]) or GameConfig.ZOMBIES.ZombieBasique
	local hpMult = if state.hpMultiplier > 0 then state.hpMultiplier else 1
	local maxHp = if customMaxHp and customMaxHp > 0
		then math.round(customMaxHp)
		else math.round((tonumber(cfg.maxHp) or 100) * hpMult)
	local shieldHp = if cfg.shieldHp and tonumber(cfg.shieldHp) :: number > 0
		then math.round((tonumber(cfg.shieldHp) or 0) * hpMult)
		else 0
	local speed = tonumber(cfg.speed) or 3.2
	local biteDamage = tonumber(cfg.damage) or 18
	local reward = if type(GameConfig.GetZombieWaveReward) == "function"
		then GameConfig.GetZombieWaveReward(typeId, math.max(1, state.wave))
		else math.round((tonumber(cfg.reward) or 16) * (1 + math.max(0, state.wave - 1) * 0.05))
	local attackInterval = tonumber(cfg.attackRate) or 1.0

	local appliedMutations = if skipMutations == true then {} else state.activeMutations
	local model = S.ctx.AssetRegistry.CloneZombie(typeId, appliedMutations, scaleOverride)
	local yOffset = 1
	model:SetAttribute("ZombieType", typeId)
	model:SetAttribute("ShieldHp", shieldHp)
	model:SetAttribute("IsTreasure", cfg.isTreasure == true)
	model:PivotTo(state.plot.originCFrame * CFrame.new(spawnX, yOffset, rowLocalZ))
	model.Parent = CombatTypes.getZombiesParent(state.plot)

	local primaryPart = model.PrimaryPart
	local anchoredCount = 0
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Anchored then
			anchoredCount += 1
		end
	end
	local canBulkMove = (primaryPart ~= nil) and primaryPart.Anchored and (anchoredCount == 1)
	local primaryRelCF = if canBulkMove and primaryPart then model:GetPivot():ToObjectSpace(primaryPart.CFrame) else nil

	local zombieObj: ZombieRuntime = {
		id = HttpService:GenerateGUID(false),
		typeId = typeId,
		row = row,
		localX = spawnX,
		localZ = rowLocalZ,
		yOffset = yOffset,
		speed = speed,
		hp = maxHp,
		maxHp = maxHp,
		biteDamage = biteDamage,
		attackInterval = attackInterval,
		attackTimer = 0,
		reward = reward,
		tankMultiplier = 1,
		regenRate = 0,
		fireResist = 0,
		brainrotResist = 0,
		immuneBurn = false,
		immuneSlow = false,
		armorMultiplier = 1,
		canJumpTank = false,
		hasJumped = false,
		shieldHp = shieldHp,
		maxShieldHp = shieldHp,
		summonThreshold = tonumber(cfg.summonThreshold) or 0,
		summonCount = math.max(0, math.floor(tonumber(cfg.summonCount) or 0)),
		summonType = if type(cfg.summonType) == "string" then cfg.summonType else nil,
		hasSummoned = false,
		isTreasure = cfg.isTreasure == true,
		glitchInterval = tonumber(cfg.glitchInterval) or 0,
		glitchTimer = 0,
		glitchJump = tonumber(cfg.glitchJump) or 0,
		isMini = cfg.isMini == true,
		forceCapsuleOnKill = false,
		bossShockwaveTimer = 0,
		burnTimer = 0,
		burnDps = 0,
		burnAccum = 0,
		slowTimer = 0,
		slowFactor = 1,
		isBurningAttr = false,
		isFrozenAttr = false,
		healAmount = tonumber(cfg.healAmount) or 0,
		healRadius = tonumber(cfg.healRadius) or 0,
		healInterval = tonumber(cfg.healInterval) or 0,
		healTimer = 0,
		antiHealUntil = 0,
		mutations = {},
		model = model,
		cfg = cfg,
		lastRenderX = spawnX,
		lastRenderY = yOffset,
		lastRenderZ = rowLocalZ,
		canBulkMove = canBulkMove,
		primaryPartRef = primaryPart,
		primaryRelCF = primaryRelCF,
	}

	S.ctx.ZombieMutationEngine.ApplyMutationEffectsToZombie(zombieObj, appliedMutations)
	if S.ZombieAbilities and type(S.ZombieAbilities.OnSpawn) == "function" then
		S.ZombieAbilities.OnSpawn(S.abilityHelpers, state, zombieObj, cfg)
	end
	table.insert(state.zombies, zombieObj)
	if state.rowZombieCount then
		state.rowZombieCount[row] = (state.rowZombieCount[row] or 0) + 1
	end
	return zombieObj
end

function CombatSimulation.applyDirectZombieDamage(
	state: PlotRuntimeState,
	targetZombie: ZombieRuntime,
	rawDamage: number,
	element: string,
	isArmorPiercing: boolean,
	killBonus: number?
): number
	if not targetZombie or targetZombie.hp <= 0 then
		return 0
	end
	local finalDmg = S.ctx.ZombieMutationEngine.ComputeIncomingDamage(targetZombie, rawDamage, element, isArmorPiercing)
	if targetZombie.weakElement and targetZombie.weakElement == element then
		finalDmg = math.max(1, math.round(finalDmg * 1.40))
	end
	if os.clock() < (tonumber(targetZombie.gelAmplifyUntil) or 0) then
		finalDmg = math.max(1, math.round(finalDmg * 1.20))
	end
	targetZombie.hp -= finalDmg
	PlantVisualsAndTools.addJuiceDamage(state, finalDmg)
	if targetZombie.hp <= 0 then
		for zIdx = #state.zombies, 1, -1 do
			if state.zombies[zIdx] == targetZombie then
				local weatherMod = if S.ctx.WeatherEventService
					then S.ctx.WeatherEventService.GetEffectiveModifiers(state)
					else nil
				CombatSimulation.killZombie(state, zIdx, killBonus or 0, weatherMod)
				break
			end
		end
	elseif S.ZombieAbilities and type(S.ZombieAbilities.OnHit) == "function" then
		S.ZombieAbilities.OnHit(S.abilityHelpers, state, targetZombie)
	end
	return finalDmg
end

S.abilityHelpers.FireProjectile = CombatSimulation.firePlantProjectile
S.abilityHelpers.QueueCombatVFX = CombatVFXBatcher.queueCombatVFX
S.abilityHelpers.QueueZombieAnimAction = CombatVFXBatcher.queueZombieAnimAction
S.abilityHelpers.UpdatePlantHpVisuals = PlantVisualsAndTools.updatePlantHpVisuals
S.abilityHelpers.ApplyDirectZombieDamage = CombatSimulation.applyDirectZombieDamage
S.abilityHelpers.SpawnZombie = CombatSimulation.spawnZombieForPlot
S.abilityHelpers.SpawnCashOrb = CombatSimulation.spawnCashOrb
S.abilityHelpers.QueuePlantAnimAction = CombatVFXBatcher.queuePlantAnimAction
S.abilityHelpers.RemovePlantFromPlot = PlantGridAndInspect.removePlantFromPlot

function CombatSimulation.tryTriggerSummon(state: PlotRuntimeState, zombie: ZombieRuntime)
	if S.ZombieAbilities and type(S.ZombieAbilities.CheckSummon) == "function" then
		S.ZombieAbilities.CheckSummon(S.abilityHelpers, state, zombie)
	end
end

function CombatSimulation.softHarvestPlant(state: PlotRuntimeState, plant: PlantRuntime, tile: BasePart?, now: number)
	plant.harvestReady = false
	plant.harvestTimer = 0
	plant.harvestGraceTimer = 0
	plant.waterBoostAppliedThisCycle = false
	plant.lastProgressAttr = 0
	if plant.harvestPrompt then
		plant.harvestPrompt.Enabled = false
	end

	-- Payout calculé avec Coup de Jus / Éco-Jackpot / Engrais
	local payout = plant.harvestValue
	if S.PlantAbilities and type(S.PlantAbilities.OnHarvest) == "function" then
		local boostedPayout, bonusOrb = S.PlantAbilities.OnHarvest(S.abilityHelpers, state, plant, payout, now)
		payout = boostedPayout
		if bonusOrb then
			CombatSimulation.spawnCashOrb(
				state,
				plant.localX + (math.random() - 0.5) * 3.0,
				plant.localZ + (math.random() - 0.5) * 3.0,
				math.max(5, math.round(plant.harvestValue * 0.65)),
				false,
				true,
				true
			)
		end
	end
	local isGoldenHarvest = false
	local _, laneGoldenBonusSoft =
		if S.PlantAbilities and type(S.PlantAbilities.GetLaneEconomyAura) == "function"
			then S.PlantAbilities.GetLaneEconomyAura(state, plant.row)
			else 0,
		0
	if plant.fertilizerCharges > 0 then
		local fertCfg = CombatTypes.getToolConfig("Fertilizer")
		local yieldBonus = tonumber(fertCfg and fertCfg.yieldBonus) or 0.15
		local goldenChance = (tonumber(fertCfg and fertCfg.goldenChance) or 0.25) + laneGoldenBonusSoft
		local goldenMult = tonumber(fertCfg and fertCfg.goldenMultiplier) or 2.0

		payout = math.max(1, math.round(payout * (1 + yieldBonus)))
		if math.random() < goldenChance then
			isGoldenHarvest = true
			payout = math.max(1, math.round(payout * goldenMult))
		end

		plant.fertilizerCharges = math.max(0, plant.fertilizerCharges - 1)
		PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
	elseif laneGoldenBonusSoft > 0 and math.random() < laneGoldenBonusSoft then
		isGoldenHarvest = true
		payout = math.max(1, math.round(payout * 2.0))
	end

	if tile then
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("HarvestProgress", 0)
		tile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("HarvestReady", false)
	end
	PlantVisualsAndTools.updatePlantStatusGui(plant, now)

	-- Libère de la place si la parcelle atteint le plafond d'orbes sans perte économique
	while #state.orbs >= CombatTypes.MAX_PLOT_ORBS do
		CombatSimulation.collectOrb(state, 1, state.isBenchmarkPlot == true)
	end

	local jitterX = (math.random() - 0.5) * 3.0
	local jitterZ = (math.random() - 0.5) * 3.0
	CombatSimulation.spawnCashOrb(
		state,
		plant.localX + jitterX,
		plant.localZ + jitterZ,
		payout,
		false,
		isGoldenHarvest,
		true
	)
	CombatVFXBatcher.queuePlantAnimAction(state, plant, "Harvest", 1)

	if not state.isBenchmarkPlot and state.owner and state.owner.Parent then
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		if profile then
			profile.stats.plantsHarvested += 1
		end
		S.ctx.QuestService.RecordQuestProgress(state.owner, "HarvestPlant", 1)
	end
end

function CombatSimulation.tickPlant(
	state: PlotRuntimeState,
	plant: PlantRuntime,
	dt: number,
	weatherMod: { [string]: any }?
)
	if plant.stunTimer > 0 then
		plant.stunTimer = math.max(0, plant.stunTimer - dt)
		local isSlowedNow = plant.stunTimer > 0
		if plant.model and plant.model.Parent and plant.model:GetAttribute("IsSlowed") ~= isSlowedNow then
			plant.model:SetAttribute("IsSlowed", isSlowedNow)
		end
		local tile = CombatTypes.getPlotTileInstance(state.plot, plant.row, plant.col)
		if tile then
			tile:SetAttribute("Stunned", isSlowedNow)
		end
		if isSlowedNow then
			return
		end
	elseif plant.model and plant.model.Parent and plant.model:GetAttribute("IsSlowed") == true then
		plant.model:SetAttribute("IsSlowed", false)
	end

	local now = os.clock()
	if S.PlantAbilities and type(S.PlantAbilities.TickPassive) == "function" then
		S.PlantAbilities.TickPassive(S.abilityHelpers, state, plant, dt, now, weatherMod)
	end
	local isWatered = now < plant.wateredUntil
	if plant.isWateredVisual ~= isWatered then
		plant.isWateredVisual = isWatered
		PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
		local tile = CombatTypes.getPlotTileInstance(state.plot, plant.row, plant.col)
		if tile then
			tile:SetAttribute("Watered", isWatered)
		end
	end

	if plant.harvestValue > 0 then
		if not plant.harvestReady then
			local waterCfg = CombatTypes.getToolConfig("WateringCan")
			local reduction = math.clamp(tonumber(waterCfg and waterCfg.harvestReduction) or 0.35, 0.05, 0.85)
			local speedMult = if isWatered and not plant.waterBoostAppliedThisCycle then (1 / (1 - reduction)) else 1.0
			local weatherHarvestMult = if weatherMod and tonumber(weatherMod.harvestSpeedMult)
				then tonumber(weatherMod.harvestSpeedMult) :: number
				else 1.0
			plant.harvestTimer += dt * speedMult * weatherHarvestMult
			if plant.harvestTimer >= plant.harvestInterval then
				plant.harvestTimer = plant.harvestInterval
				plant.harvestReady = true
				plant.harvestGraceTimer = CombatTypes.SOFT_HARVEST_GRACE_SEC
				if plant.harvestPrompt then
					plant.harvestPrompt.Enabled = true
				end
				local tile = CombatTypes.getPlotTileInstance(state.plot, plant.row, plant.col)
				if tile then
					tile:SetAttribute("HarvestReady", true)
					tile:SetAttribute("HarvestProgress", 1)
				end
				if plant.model and plant.model.Parent then
					plant.model:SetAttribute("HarvestReady", true)
				end
				plant.lastProgressAttr = 1
				PlantVisualsAndTools.updatePlantStatusGui(plant, now)
				CombatVFXBatcher.queuePlantAnimAction(state, plant, "Harvest", 1)
				if not state.isBenchmarkPlot then
					S.ctx.Remotes.VisualFX:FireClient(state.owner, "PlantGrown", {
						plotId = state.plotId,
						row = plant.row,
						col = plant.col,
						position = plant.worldPos,
					})
				end
			end
		else
			plant.harvestGraceTimer -= dt
			if plant.harvestGraceTimer <= 0 then
				local tile = CombatTypes.getPlotTileInstance(state.plot, plant.row, plant.col)
				CombatSimulation.softHarvestPlant(state, plant, tile, now)
			end
		end
	end

	plant.statusUiTimer += dt
	if plant.statusUiTimer >= 0.50 then
		plant.statusUiTimer = 0
		PlantVisualsAndTools.updatePlantStatusGui(plant, now)
		local progress = if plant.harvestReady
			then 1
			else math.clamp(plant.harvestTimer / math.max(0.1, plant.harvestInterval), 0, 1)
		local rounded = math.floor(progress * 20 + 0.5) / 20
		if math.abs(rounded - plant.lastProgressAttr) >= 0.05 then
			plant.lastProgressAttr = rounded
			local tile = CombatTypes.getPlotTileInstance(state.plot, plant.row, plant.col)
			if tile then
				tile:SetAttribute("HarvestProgress", rounded)
			end
		end
	end

	if plant.canShoot and plant.damage > 0 then
		local fireRateMult = if weatherMod and tonumber(weatherMod.fireRateMult)
			then tonumber(weatherMod.fireRateMult) :: number
			else 1.0
		local juiceRateMult = if S.PlantAbilities
				and type(S.PlantAbilities.GetFireRateMultiplier) == "function"
			then S.PlantAbilities.GetFireRateMultiplier(plant, now, state)
			else 1.0
		plant.fireTimer += dt * fireRateMult * juiceRateMult
		if plant.fireTimer >= plant.attackInterval then
			if #state.zombies == 0 then
				plant.fireTimer = plant.attackInterval
			else
				local isSonicPlant = plant.plantId == "AnanasBass"
					or (tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 0) > 0
				local rowZCount = if state.rowZombieCount then (state.rowZombieCount[plant.row] or 0) else 1
				if not isSonicPlant and rowZCount == 0 then
					plant.fireTimer = math.max(0, plant.attackInterval - 0.14)
				else
					local targetZombie: ZombieRuntime? = if S.PlantAbilities
							and type(S.PlantAbilities.SelectPriorityTarget) == "function"
						then S.PlantAbilities.SelectPriorityTarget(state, plant)
						else nil
					local isMeleePlant = plant.plantId == "DioneeCroqueuse"
						or (tonumber(plant.cfg and plant.cfg.meleeRange) or 0) > 0
					if not targetZombie and not isMeleePlant then
						for _, zombie in ipairs(state.zombies) do
							if zombie.row == plant.row and zombie.localX >= (plant.localX - 2) then
								targetZombie = zombie
								break
							end
						end
					end

					if targetZombie then
						plant.fireTimer = 0
						if S.PlantAbilities and type(S.PlantAbilities.ExecuteAttack) == "function" then
							S.PlantAbilities.ExecuteAttack(S.abilityHelpers, state, plant, targetZombie)
						else
							CombatSimulation.firePlantProjectile(state, plant, 0, 1)
						end
					else
						plant.fireTimer = math.max(0, plant.attackInterval - 0.14)
					end
				end
			end
		end
	end
end

function CombatSimulation.startNextWaveForState(
	state: PlotRuntimeState,
	profile: { [string]: any },
	grantNextWaveBonus: boolean?
)
	-- Garde anti-réentrance : empêche un double lancement ou un départ pendant un Game Over
	if state.waveActive or state.gameOver then
		return
	end

	-- Attribution directe (= 1.10, jamais +=) du bonus +10 % uniquement si au moins 1 vague est déjà complétée (exclut Vague 0 / post-Rebirth)
	local econ = S.ctx.GameConfig and S.ctx.GameConfig.ECONOMY
	local bonusRate = tonumber(econ and econ.NEXT_WAVE_GOLD_BONUS_RATE) or 0.10
	if grantNextWaveBonus == true and state.waveReadyForNextBonus == true and (state.wave or 0) >= 1 then
		state.waveGoldBonusMult = 1.0 + bonusRate
	else
		state.waveGoldBonusMult = 1.0
	end
	state.waveReadyForNextBonus = false

	-- Autorité serveur : le Coup de Jus démarre à 35 % minimum (ou garde la valeur supérieure)
	local minJuice = tonumber(econ and econ.JUICE_WAVE_START_MIN) or 35
	local juiceCfg = S.ctx.GameConfig and S.ctx.GameConfig.JUICE_BOOST_CONFIG
	local juiceMax = tonumber(juiceCfg and juiceCfg.gaugeMax) or 100
	local prevJuice = tonumber(state.juiceGauge) or 0
	local nextJuice = math.clamp(math.max(prevJuice, minJuice), 0, juiceMax)
	state.juiceGauge = nextJuice
	if nextJuice > prevJuice then
		state.lastSyncedJuiceGauge = nextJuice
	end

	state.autoWaveCountdown = 0
	state.freeMovesUsedThisInterwave = 0
	state.lostPlantValueThisWave = 0
	state.lastDefeatInfo = nil
	-- Consomme le boost « Rage Verte » stocké par Ronce-Rage (+10 % cadence pendant 20 s)
	if
		type(profile) == "table"
		and type(profile.weedProgress) == "table"
		and profile.weedProgress.ronceRageReady == true
	then
		profile.weedProgress.ronceRageReady = false
		state.ronceRageUntil = os.clock() + 20.0
		if state.owner and state.owner.Parent then
			S.ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
				message = "😡 Rage Verte activée : +10 % cadence de tir pendant 20 s !",
				color = Color3.fromRGB(255, 118, 168),
			})
		end
	else
		state.ronceRageUntil = 0
	end
	state.wave += 1
	local defenseProfile = S.ctx.ZombieMutationEngine.AnalyzePlotDefense(state.plants)
	local mutationResult =
		S.ctx.ZombieMutationEngine.SelectWaveMutations(state.wave, defenseProfile, state.defenseHistory)
	-- Enregistre le profil défensif courant dans l'historique glissant (2 vagues max)
	table.insert(state.defenseHistory, 1, defenseProfile)
	while #state.defenseHistory > 2 do
		table.remove(state.defenseHistory)
	end

	local spawnQueue, clearBonus, hpMultiplier = CombatSimulation.buildWaveSpawnQueue(state.wave)
	state.activeMutations = mutationResult.mutations
	state.mutationSummary = if #mutationResult.mutations > 0 then mutationResult.summary else ""
	state.spawnQueue = spawnQueue
	state.clearBonus = clearBonus
	state.hpMultiplier = hpMultiplier
	state.spawnTimer = 0
	state.waveActive = true
	CombatTypes.setPlotWaveActiveAttr(state, true)

	-- Tirage et activation de la Météo Locale de Parcelle (avec délai 5 s avant les premiers zombies)
	if S.ctx.WeatherEventService then
		local rolledWeather = S.ctx.WeatherEventService.RollPlotWeatherForWave(state.wave, state.pendingWeatherId)
		state.pendingWeatherId = nil
		if rolledWeather then
			S.ctx.WeatherEventService.ActivatePlotWeather(state, rolledWeather)
			if #state.spawnQueue > 0 then
				state.spawnQueue[1].delayAfterPrev = 5.0
			end
		else
			S.ctx.WeatherEventService.ClearPlotWeather(state)
		end
	end

	S.ctx.Remotes.VisualFX:FireClient(state.owner, "WaveStart", {
		wave = state.wave,
		mutation = state.mutationSummary,
	})
	if #state.activeMutations > 0 then
		S.ctx.Remotes.VisualFX:FireClient(state.owner, "MutationAlert", {
			message = state.mutationSummary,
		})
	end
	S.ctx.PushGameState(state.owner)
end

function CombatSimulation.tickPlot(state: PlotRuntimeState, dt: number)
	local GameConfig = S.ctx.GameConfig
	local ZombieMutationEngine = S.ctx.ZombieMutationEngine
	CombatTypes.setPlotWaveActiveAttr(state, state.waveActive == true)
	local weatherMod = if S.ctx.WeatherEventService then S.ctx.WeatherEventService.GetEffectiveModifiers(state) else nil

	-- Chute d'orbe de BrainCash ambiant pendant la vague
	if state.waveActive and not state.isBenchmarkPlot then
		local ambientMult = if weatherMod and tonumber(weatherMod.ambientOrbMult)
			then tonumber(weatherMod.ambientOrbMult) :: number
			else 1.0
		local ambientInterval = (tonumber(GameConfig.AMBIENT_ORB_INTERVAL) or 14) * ambientMult
		state.ambientOrbTimer += dt
		if state.ambientOrbTimer >= ambientInterval then
			state.ambientOrbTimer = 0
			local randX = math.random(-28, 28)
			local randZ = math.random(-12, 12)
			local orbMult = if weatherMod and tonumber(weatherMod.orbMultiplier)
				then tonumber(weatherMod.orbMultiplier) :: number
				else 1.0
			local orbVal = math.round((tonumber(GameConfig.AMBIENT_ORB_VALUE) or 20) * orbMult)
			CombatSimulation.spawnCashOrb(state, randX, randZ, orbVal)
		end
	end

	-- 1. File d'apparition des zombies de la vague
	if state.waveActive and #state.spawnQueue > 0 then
		state.spawnTimer += dt
		local nextItem = state.spawnQueue[1]
		if state.spawnTimer >= nextItem.delayAfterPrev then
			state.spawnTimer = 0
			table.remove(state.spawnQueue, 1)
			CombatSimulation.spawnZombieForPlot(state, nextItem.typeId)
		end
	end

	-- 2. Mise à jour de toutes les plantes placées (suspendue en gameOver pour empêcher le farm sécurisé)
	local magnetPlants: { PlantRuntime } = {}
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	local rowZombieCount = state.rowZombieCount
	if not rowZombieCount then
		rowZombieCount = {}
		state.rowZombieCount = rowZombieCount
	end
	for r = 1, rows do
		rowZombieCount[r] = 0
	end
	if #state.zombies > 0 then
		for _, z in ipairs(state.zombies) do
			local zr = z.row
			if zr and zr >= 1 and zr <= rows and z.hp > 0 then
				rowZombieCount[zr] = (rowZombieCount[zr] or 0) + 1
			end
		end
	end

	if not state.gameOver then
		for r = 1, rows do
			if not state.rowPlantCount or (state.rowPlantCount[r] or 0) > 0 then
				local rowMap = state.plants[r]
				for c = 1, cols do
					local plant = rowMap[c]
					if plant then
						if plant.trait == "Magnetique" or plant.magnetRange > 0 then
							table.insert(magnetPlants, plant)
						end
						CombatSimulation.tickPlant(state, plant, dt, weatherMod)
					end
				end
			end
		end
	end

	-- 3. Mise à jour des projectiles et collisions
	for pIdx = #state.projectiles, 1, -1 do
		local proj = state.projectiles[pIdx]
		local localY = 2.5
		local rotAngleCF = CFrame.identity
		if proj.isArc and proj.arcDuration and proj.startLocalX and proj.targetLocalX then
			local elapsed = (proj.arcElapsed or 0) + dt
			proj.arcElapsed = elapsed
			local alpha = math.clamp(elapsed / math.max(0.08, proj.arcDuration), 0, 1.35)
			proj.localX = proj.startLocalX + (proj.targetLocalX - proj.startLocalX) * alpha
			local h = proj.arcHeight or 4.5
			local y0 = proj.startLocalY or 2.8
			local baseY = y0 * (1 - math.min(alpha, 1)) + 2.2 * math.min(alpha, 1)
			localY = baseY + 4 * h * alpha * (1 - alpha)
			if proj.kind == "Dynamite" then
				rotAngleCF = CFrame.Angles(alpha * 7, alpha * 5, alpha * 11)
			end
			if localY <= 0.3 then
				-- Impact au sol : déclenche quand même l'explosion AoE (BombaBrainrot) et les synergies avant destruction
				local impactPos = (state.plot.originCFrame * CFrame.new(proj.localX, 1.0, proj.localZ)).Position
				if proj.part then
					proj.part.Position = impactPos
				end
				if proj.splashRadius > 0 then
					local isArmorPiercingGround = (proj.element == "Acide") or (proj.trait == "Perforant")
					local rSq = proj.splashRadius * proj.splashRadius
					local groundHits = {}
					for _, sz in ipairs(state.zombies) do
						local dx = sz.localX - proj.localX
						local dz = sz.localZ - proj.localZ
						if (dx * dx + dz * dz) <= rSq and (tonumber(sz.hp) or 0) > 0 then
							table.insert(groundHits, sz)
						end
					end

					local totalBlastDmg = 0
					for _, sz in ipairs(groundHits) do
						if (tonumber(sz.hp) or 0) > 0 then
							local groundRawDmg = math.round(proj.damage * 0.75)
							local groundPierce = isArmorPiercingGround
							if S.PlantAbilities and type(S.PlantAbilities.OnProjectileHit) == "function" then
								groundRawDmg, groundPierce = S.PlantAbilities.OnProjectileHit(
									S.abilityHelpers,
									state,
									proj,
									sz,
									groundRawDmg,
									groundPierce,
									weatherMod
								)
							end
							-- Re-vérifie si un ricochet AimantCristal n'a pas déjà éliminé ce zombie
							if (tonumber(sz.hp) or 0) > 0 then
								local splashDmg = ZombieMutationEngine.ComputeIncomingDamage(
									sz,
									groundRawDmg,
									proj.element,
									groundPierce
								)
								if sz.weakElement and sz.weakElement == proj.element then
									splashDmg = math.max(1, math.round(splashDmg * 1.40))
								end
								if os.clock() < (tonumber(sz.gelAmplifyUntil) or 0) then
									splashDmg = math.max(1, math.round(splashDmg * 1.20))
								end
								sz.hp -= splashDmg
								totalBlastDmg += splashDmg
								local dotMult = if S.PlantAbilities
										and type(S.PlantAbilities.GetDotDurationMultiplier) == "function"
									then S.PlantAbilities.GetDotDurationMultiplier(proj)
									else 1.0
								if proj.element == "Feu" and not sz.immuneBurn then
									sz.burnTimer = 3.0 * dotMult
									sz.burnDps = math.max(4, proj.damage * 0.25)
								elseif proj.element == "Gel" and not sz.immuneSlow then
									local prevSlowTimer = sz.slowTimer or 0
									local slowDur = (proj.slowDuration or 3.0) * dotMult
									local slowFac = proj.slowFactor or 0.5
									sz.slowTimer = math.max(prevSlowTimer, slowDur)
									sz.slowFactor = if prevSlowTimer > 0 and sz.slowFactor < 1
										then math.min(sz.slowFactor, slowFac)
										else slowFac
								end
								if sz.hp <= 0 then
									local killIdx = table.find(state.zombies, sz)
									if killIdx then
										CombatSimulation.killZombie(state, killIdx, proj.killBonus, weatherMod)
									end
								end
							end
						end
					end
					PlantVisualsAndTools.addJuiceDamage(state, totalBlastDmg)
					-- Émet un unique paquet "X" avec le cumul total des dégâts de zone (aucun "H" supplémentaire)
					CombatVFXBatcher.queueCombatVFX(state, "X", impactPos, proj.color, nil, {
						e = proj.element,
						sp = proj.species,
						r = proj.splashRadius,
						d = math.round(totalBlastDmg),
					})
				end
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end
		else
			proj.localX += proj.speed * dt
			if proj.localX > S.plotSpawnX + 6 then
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end
		end

		-- Oriente l'avant (+X Blender -> -X glTF) des projectiles 3D Blender vers +X (les zombies)
		local customFlipCF = if proj.part:GetAttribute("IsCustomBlenderAsset") == true
			then CFrame.Angles(0, math.pi, 0)
			else CFrame.identity
		proj.part.CFrame = state.plot.originCFrame
			* CFrame.new(proj.localX, localY, proj.localZ)
			* customFlipCF
			* rotAngleCF

		local hitZombie: ZombieRuntime? = nil
		local hitIndex: number? = nil
		-- Pour les tirs en cloche, n'impacte un zombie que lorsque le projectile redescend à hauteur de cible (localY <= 4.5)
		local canCollideAtHeight = (not proj.isArc) or (localY <= 4.5)
		if canCollideAtHeight then
			local pTarget = proj.priorityTarget
			local mustWaitPriority = pTarget ~= nil
				and pTarget.hp > 0
				and pTarget.row == proj.row
				and not proj.hitSet[pTarget]
			for zIdx = #state.zombies, 1, -1 do
				local zombie = state.zombies[zIdx]
				if
					zombie.row == proj.row
					and not proj.hitSet[zombie]
					and (not mustWaitPriority or zombie == pTarget)
					and math.abs(proj.localX - zombie.localX) <= 2.4
				then
					hitZombie = zombie
					hitIndex = zIdx
					break
				end
			end
		end

		if hitZombie and hitIndex then
			proj.hitSet[hitZombie] = true

			local isArmorPiercing = (proj.element == "Acide") or (proj.trait == "Perforant")
			-- ZombieMiroir : réfléchit les tirs directs simples (traversé par cloche, Acide/Perforant ou une fois arraché par Aimant)
			if
				hitZombie.mirrorActive == true
				and (tonumber(hitZombie.mirrorReflectsLeft) or 0) > 0
				and not proj.isArc
				and not isArmorPiercing
				and proj.element ~= "Acide"
			then
				hitZombie.mirrorReflectsLeft = (tonumber(hitZombie.mirrorReflectsLeft) or 1) - 1
				CombatVFXBatcher.queueCombatVFX(
					state,
					"S",
					proj.part.Position,
					Color3.fromRGB(164, 244, 255),
					hitZombie.mirrorReflectsLeft <= 0
				)
				CombatVFXBatcher.queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
					t = "ZAB",
					ab = "Reflect",
					x = proj.part.Position.X,
					y = proj.part.Position.Y,
					zNum = proj.part.Position.Z,
					zModel = hitZombie.model,
				})
				CombatVFXBatcher.queueZombieAnimAction(state, hitZombie.model, "ZReact")
				if hitZombie.mirrorReflectsLeft <= 0 then
					hitZombie.mirrorActive = false
				end
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
				continue
			end

			-- ZombieFumee : esquive en fumée certains tirs directs simples (annulé par Gel ou tir en cloche)
			local dodgeChance = tonumber(hitZombie.smokeDodgeChance) or 0
			local nowProj = os.clock()
			if
				dodgeChance > 0
				and not proj.isArc
				and (tonumber(hitZombie.slowTimer) or 0) <= 0
				and nowProj >= (tonumber(hitZombie.smokeDodgeUntil) or 0)
				and math.random() < dodgeChance
			then
				hitZombie.smokeDodgeUntil = nowProj + (tonumber(hitZombie.smokeDodgeCooldown) or 1.2)
				CombatVFXBatcher.queueCombatVFX(state, "J", proj.part.Position, Color3.fromRGB(142, 132, 178))
				CombatVFXBatcher.queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
					t = "ZAB",
					ab = "Smoke",
					x = proj.part.Position.X,
					y = proj.part.Position.Y,
					zNum = proj.part.Position.Z,
					zModel = hitZombie.model,
				})
				CombatVFXBatcher.queueZombieAnimAction(state, hitZombie.model, "ZReact")
				continue
			end

			local rawDamage = proj.damage
			local isBrainrotCrit = false
			local critChance = (tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_CHANCE) or 0.2)
				+ (
					if weatherMod and tonumber(weatherMod.brainrotCritBonus)
						then tonumber(weatherMod.brainrotCritBonus) :: number
						else 0
				)
			if proj.element == "Brainrot" and math.random() < critChance then
				isBrainrotCrit = true
				local critMult = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_DAMAGE_MULT) or 1.75
				local critCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.BRAINROT_CRIT_CASH_BONUS) or 5
				rawDamage *= critMult
				local ownerProfile = S.ctx.ProfileStore.GetProfile(state.owner)
				if ownerProfile and critCash > 0 then
					ownerProfile.cash += critCash
					S.ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
						amount = critCash,
						position = proj.part.Position,
					})
					S.ctx.PushGameState(state.owner, "fast")
				end
			end

			-- Application des synergies d'impact (Pyro-Cryo, Sniper Crit, Contrôle Sonique, Aimant Cristal)
			if S.PlantAbilities and type(S.PlantAbilities.OnProjectileHit) == "function" then
				local synRaw, synPierce, synCrit = S.PlantAbilities.OnProjectileHit(
					S.abilityHelpers,
					state,
					proj,
					hitZombie,
					rawDamage,
					isArmorPiercing,
					weatherMod
				)
				rawDamage = synRaw
				isArmorPiercing = synPierce
				if synCrit then
					isBrainrotCrit = true
				end
			end

			-- Gestion du bouclier frontal (ZombieBouclier) déléguée à S.ZombieAbilities
			local hpDamageInput, fullyBlocked
			if S.ZombieAbilities and type(S.ZombieAbilities.OnHitShield) == "function" then
				hpDamageInput, fullyBlocked = S.ZombieAbilities.OnHitShield(
					S.abilityHelpers,
					state,
					hitZombie,
					rawDamage,
					proj.part.Position,
					isArmorPiercing,
					proj.splashRadius
				)
			else
				hpDamageInput = rawDamage
				fullyBlocked = false
			end

			local directFinalDamage = 0
			if hpDamageInput > 0 then
				local finalDamage =
					ZombieMutationEngine.ComputeIncomingDamage(hitZombie, hpDamageInput, proj.element, isArmorPiercing)
				if hitZombie.weakElement and hitZombie.weakElement == proj.element then
					finalDamage = math.max(1, math.round(finalDamage * 1.40))
				end
				if os.clock() < (tonumber(hitZombie.gelAmplifyUntil) or 0) then
					finalDamage = math.max(1, math.round(finalDamage * 1.20))
				end
				directFinalDamage = finalDamage
				hitZombie.hp -= finalDamage
				PlantVisualsAndTools.addJuiceDamage(state, finalDamage)
				if
					hitZombie.potArmorActive == true
					and not isArmorPiercing
					and (nowProj - (tonumber(hitZombie._lastClangAt) or 0)) >= 0.25
				then
					hitZombie._lastClangAt = nowProj
					CombatVFXBatcher.queueCombatVFX(state, "ZAB", proj.part.Position, nil, nil, {
						t = "ZAB",
						ab = "Clang",
						x = proj.part.Position.X,
						y = proj.part.Position.Y,
						zNum = proj.part.Position.Z,
						zModel = hitZombie.model,
					})
				end
				if hitZombie.hp > 0 then
					CombatVFXBatcher.queueZombieAnimAction(state, hitZombie.model, "ZHit")
				end
				if S.ZombieAbilities and type(S.ZombieAbilities.OnHit) == "function" then
					S.ZombieAbilities.OnHit(S.abilityHelpers, state, hitZombie)
				else
					CombatSimulation.tryTriggerSummon(state, hitZombie)
				end
			end

			if not fullyBlocked then
				local dotMult = if S.PlantAbilities
						and type(S.PlantAbilities.GetDotDurationMultiplier) == "function"
					then S.PlantAbilities.GetDotDurationMultiplier(proj)
					else 1.0
				if proj.element == "Feu" and not hitZombie.immuneBurn then
					hitZombie.burnTimer = 3.0 * dotMult
					hitZombie.burnDps = math.max(4, proj.damage * 0.25)
				elseif proj.element == "Gel" and not hitZombie.immuneSlow then
					local prevSlowTimer = hitZombie.slowTimer or 0
					local slowDur = (proj.slowDuration or 3.0) * dotMult
					local slowFac = proj.slowFactor or 0.5
					hitZombie.slowTimer = math.max(prevSlowTimer, slowDur)
					hitZombie.slowFactor = if prevSlowTimer > 0 and hitZombie.slowFactor < 1
						then math.min(hitZombie.slowFactor, slowFac)
						else slowFac
				end
			end

			-- Dégâts de zone (BombaBrainrot) : on cumule d'abord tous les dégâts splash avant d'émettre l'unique "X"
			if proj.splashRadius > 0 then
				local totalBlastDmg = directFinalDamage
				local rSq = proj.splashRadius * proj.splashRadius
				for sIdx = #state.zombies, 1, -1 do
					local sz = state.zombies[sIdx]
					if sz ~= hitZombie then
						local dx = sz.localX - hitZombie.localX
						local dz = sz.localZ - hitZombie.localZ
						if (dx * dx + dz * dz) <= rSq then
							local splashDmg = ZombieMutationEngine.ComputeIncomingDamage(
								sz,
								math.round(rawDamage * 0.65),
								proj.element,
								isArmorPiercing
							)
							sz.hp -= splashDmg
							totalBlastDmg += splashDmg
							PlantVisualsAndTools.addJuiceDamage(state, splashDmg)
							if sz.hp <= 0 then
								CombatSimulation.killZombie(state, sIdx, proj.killBonus, weatherMod)
							end
						end
					end
				end
				CombatVFXBatcher.queueCombatVFX(state, "X", proj.part.Position, proj.color, nil, {
					e = proj.element,
					sp = proj.species,
					r = proj.splashRadius,
					d = math.round(totalBlastDmg),
				})
			elseif isBrainrotCrit then
				CombatVFXBatcher.queueCombatVFX(state, "Crit", proj.part.Position, proj.color, nil, {
					e = "Brainrot",
					sp = proj.species,
					d = if directFinalDamage > 0 then math.round(directFinalDamage) else nil,
				})
			elseif not fullyBlocked then
				CombatVFXBatcher.queueCombatVFX(state, "H", proj.part.Position, proj.color, nil, {
					e = proj.element,
					sp = proj.species,
					d = if directFinalDamage > 0 then math.round(directFinalDamage) else nil,
				})
			end

			-- Vérifier la mort du zombie principal (réindexation après d'éventuels kills de zone)
			for checkIdx = #state.zombies, 1, -1 do
				if state.zombies[checkIdx] == hitZombie and hitZombie.hp <= 0 then
					CombatSimulation.killZombie(state, checkIdx, proj.killBonus, weatherMod)
					break
				end
			end

			if proj.pierceLeft > 0 then
				proj.pierceLeft -= 1
			else
				proj.part:Destroy()
				table.remove(state.projectiles, pIdx)
			end
		end
	end

	-- 4. Mise à jour des zombies (mutations, aptitudes S.ZombieAbilities, DoTs élémentaires, saut/morsure, déplacement)
	local function findZombieIndex(target: ZombieRuntime): number?
		for i = #state.zombies, 1, -1 do
			if state.zombies[i] == target then
				return i
			end
		end
		return nil
	end
	local hasLivingBoss = false
	local processedZombies: { [ZombieRuntime]: boolean } = {}
	local bulkParts: { BasePart } = {}
	local bulkCFrames: { CFrame } = {}
	local zIdx = #state.zombies
	while zIdx >= 1 do
		local zombie = state.zombies[zIdx]
		zIdx = math.min(zIdx - 1, #state.zombies)
		if not zombie or processedZombies[zombie] then
			continue
		end
		processedZombies[zombie] = true
		local prevZHp = zombie.hp
		ZombieMutationEngine.TickZombieMutation(zombie, dt)
		-- Rafflésia Toxique : bloque la régénération de la mutation Régénérant pendant Anti-Soin
		if os.clock() < (tonumber(zombie.antiHealUntil) or 0) and zombie.hp > prevZHp then
			zombie.hp = prevZHp
		end
		if (tonumber(zombie.stunTimer) or 0) > 0 then
			zombie.stunTimer = math.max(0, (zombie.stunTimer :: number) - dt)
		end

		if S.ZombieAbilities and type(S.ZombieAbilities.Tick) == "function" then
			if S.ZombieAbilities.Tick(S.abilityHelpers, state, zombie, dt) then
				hasLivingBoss = true
			end
		elseif zombie.typeId == "ZombieBoss" and zombie.hp > 0 then
			hasLivingBoss = true
		end

		if zombie.burnTimer > 0 then
			zombie.burnTimer -= dt
			if not zombie.immuneBurn then
				-- Accumulation fractionnaire pour respecter le vrai burnDps (indépendant des FPS serveur)
				zombie.burnAccum = (zombie.burnAccum or 0) + zombie.burnDps * dt
				if zombie.burnAccum >= 1 then
					local wholeRaw = math.floor(zombie.burnAccum)
					zombie.burnAccum -= wholeRaw
					local burnDmg = ZombieMutationEngine.ComputeIncomingDamage(zombie, wholeRaw, "Feu", false)
					zombie.hp -= burnDmg
					PlantVisualsAndTools.addJuiceDamage(state, burnDmg)
				end
			end
		else
			zombie.burnAccum = 0
		end

		if zombie.slowTimer > 0 then
			zombie.slowTimer -= dt
		end

		-- Réplication VFX Brûlure/Gel uniquement sur transition d'état (0 paquet réseau dédié)
		local nextBurning = (zombie.burnTimer > 0) and not zombie.immuneBurn
		if nextBurning ~= (zombie.isBurningAttr == true) then
			zombie.isBurningAttr = nextBurning
			if zombie.model and zombie.model.Parent then
				zombie.model:SetAttribute("IsBurning", nextBurning)
			end
		end
		local nextFrozen = (zombie.slowTimer > 0) and not zombie.immuneSlow
		if nextFrozen ~= (zombie.isFrozenAttr == true) then
			zombie.isFrozenAttr = nextFrozen
			if zombie.model and zombie.model.Parent then
				zombie.model:SetAttribute("IsFrozen", nextFrozen)
			end
		end

		if zombie.hp <= 0 then
			local liveIdx = findZombieIndex(zombie)
			if liveIdx then
				CombatSimulation.killZombie(state, liveIdx, 0, weatherMod)
				zIdx = math.min(zIdx, #state.zombies)
			end
			continue
		end

		local blockingPlant: PlantRuntime? = nil
		if not zombie.isTreasure and (not state.rowPlantCount or (state.rowPlantCount[zombie.row] or 0) > 0) then
			for c = cols, 1, -1 do
				local candidate = state.plants[zombie.row][c]
				if candidate then
					local dist = zombie.localX - candidate.localX
					if dist >= -0.4 and dist <= 2.6 then
						blockingPlant = candidate
						break
					end
				end
			end
		end

		if not zombie.isVaulting and (tonumber(zombie.stunTimer) or 0) <= 0 then
			if blockingPlant then
				local didPoleVault = S.ZombieAbilities ~= nil
					and type(S.ZombieAbilities.TryStartPoleVault) == "function"
					and S.ZombieAbilities.TryStartPoleVault(S.abilityHelpers, state, zombie, blockingPlant)
				if not didPoleVault then
					zombie.attackTimer += dt
					if zombie.attackTimer >= zombie.attackInterval then
						zombie.attackTimer = 0
						local biteDmg = math.round(zombie.biteDamage * zombie.tankMultiplier)
						if zombie.isRamming then
							biteDmg = math.round(biteDmg * 1.6)
							zombie.isRamming = false
							zombie.ramTimer = 0
						end
						local remBite = biteDmg
						if (tonumber(blockingPlant.bunkerShieldHp) or 0) > 0 then
							local absorbed = math.min(blockingPlant.bunkerShieldHp, remBite)
							blockingPlant.bunkerShieldHp -= absorbed
							remBite -= absorbed
							if blockingPlant.model and blockingPlant.model.Parent then
								blockingPlant.model:SetAttribute(
									"BunkerShieldHp",
									math.round(blockingPlant.bunkerShieldHp)
								)
							end
						end
						if remBite > 0 then
							blockingPlant.hp -= remBite
						end
						if blockingPlant.hp > 0 then
							PlantVisualsAndTools.updatePlantHpVisuals(blockingPlant)
						end
						CombatVFXBatcher.queuePlantAnimAction(state, blockingPlant, "Hit", 1)
						CombatVFXBatcher.queueZombieAnimAction(state, zombie.model, "ZBite")
						CombatVFXBatcher.queueCombatVFX(
							state,
							"B",
							blockingPlant.worldPos,
							nil,
							nil,
							{ z = zombie.typeId }
						)

						local reflectRaw = if S.PlantAbilities
								and type(S.PlantAbilities.ComputeMeleeReflect) == "function"
							then S.PlantAbilities.ComputeMeleeReflect(S.abilityHelpers, state, blockingPlant, biteDmg)
							elseif blockingPlant.trait == "Epines" or blockingPlant.thornsDamage > 0 then (
								if blockingPlant.thornsDamage > 0
									then blockingPlant.thornsDamage
									else math.max(8, math.round(biteDmg * 0.65))
							)
							else 0
						if reflectRaw > 0 then
							local reflectDmg =
								ZombieMutationEngine.ComputeIncomingDamage(zombie, reflectRaw, "Neutre", false)
							zombie.hp -= reflectDmg
							PlantVisualsAndTools.addJuiceDamage(state, reflectDmg)
							local thornsWorld = (
								state.plot.originCFrame * CFrame.new(zombie.localX, 2.2, zombie.localZ)
							).Position
							CombatVFXBatcher.queueCombatVFX(
								state,
								"T",
								thornsWorld,
								nil,
								nil,
								{ d = math.round(reflectDmg) }
							)
						end

						if blockingPlant.hp <= 0 then
							state.lostPlantValueThisWave += math.max(0, math.round(blockingPlant.cost or 0))
							PlantGridAndInspect.removePlantFromPlot(state, blockingPlant.row, blockingPlant.col, true)
						end

						if zombie.hp <= 0 then
							local liveIdx = findZombieIndex(zombie)
							if liveIdx then
								CombatSimulation.killZombie(state, liveIdx, 0, weatherMod)
								zIdx = math.min(zIdx, #state.zombies)
							end
							continue
						end
						-- Si le zombie a déjà été tué/retiré par l'explosion ChaosBrainrot, ne pas continuer
						if not findZombieIndex(zombie) then
							continue
						end
						CombatSimulation.tryTriggerSummon(state, zombie)
					end
				end
			elseif not zombie.isLobPaused then
				local speedMult = if zombie.slowTimer > 0 and not zombie.immuneSlow then zombie.slowFactor else 1
				local weatherSpeedMult = if weatherMod and tonumber(weatherMod.zombieSpeedMult)
					then tonumber(weatherMod.zombieSpeedMult) :: number
					else 1.0
				local ramMult = if zombie.isRamming then (tonumber(zombie.ramSpeedMult) or 2.1) else 1.0
				local drumMult = if os.clock() < (tonumber(zombie.drumBuffUntil) or 0)
					then math.clamp(tonumber(zombie.drumBuffMult) or 1.28, 1.0, 1.40)
					else 1.0
				zombie.localX -= zombie.speed * speedMult * weatherSpeedMult * ramMult * drumMult * dt
			end
		end

		if zombie.localX <= S.plotBreachX then
			if state.isBenchmarkPlot then
				zombie.localX = S.plotSpawnX
				zombie.lastRenderX = zombie.localX
				zombie.lastRenderY = zombie.yOffset
				zombie.lastRenderZ = zombie.localZ
				zombie.model:PivotTo(state.plot.originCFrame * CFrame.new(zombie.localX, zombie.yOffset, zombie.localZ))
				continue
			end
			if zombie.model and zombie.model.Parent then
				zombie.model:Destroy()
			end
			local liveIdx = findZombieIndex(zombie)
			if liveIdx then
				table.remove(state.zombies, liveIdx)
				zIdx = math.min(zIdx, #state.zombies)
			end
			if zombie.isTreasure then
				-- Le Zombie Trésor fuit sans endommager la maison
				S.ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
					message = "💨 Le Zombie Trésor s'est enfui !",
					color = Color3.fromRGB(255, 200, 85),
				})
				continue
			end
			state.houseHp = math.max(0, state.houseHp - 1)
			S.ctx.Remotes.VisualFX:FireClient(state.owner, "HouseHit", {
				zombieType = tostring(zombie.typeId or "ZombieBasique"),
				position = (state.plot.originCFrame * CFrame.new(zombie.localX, 2.0, zombie.localZ)).Position,
			})

			if state.houseHp <= 0 then
				state.gameOver = true
				state.waveActive = false
				state.autoWaveCountdown = 0
				state.bossBarSyncTimer = 0
				-- Annule le bonus inter-vagues sur défaite pour éviter un faux +10 % après RetryWave
				state.waveGoldBonusMult = 1.0
				state.waveReadyForNextBonus = false
				PlantVisualsAndTools.resetAllPlantsJuiceBoost(state)
				CombatTypes.setPlotWaveActiveAttr(state, false)
				if S.ctx.WeatherEventService then
					S.ctx.WeatherEventService.ClearPlotWeather(state)
				end
				for _, z in ipairs(state.zombies) do
					if z.model and z.model.Parent then
						z.model:Destroy()
					end
				end
				table.clear(state.zombies)
				for _, p in ipairs(state.projectiles) do
					if p.part and p.part.Parent then
						p.part:Destroy()
					end
				end
				table.clear(state.projectiles)
				table.clear(state.spawnQueue)

				-- Construction du bilan pédagogique de défaite pour GameOverUI
				local survivingPlants = 0
				for r = 1, rows do
					for c = 1, cols do
						if state.plants[r][c] ~= nil then
							survivingPlants += 1
						end
					end
				end

				local killerId = tostring(zombie.typeId or "ZombieBasique")
				local killerCfg = GameConfig.ZOMBIES and GameConfig.ZOMBIES[killerId]
				local killerName = if killerCfg and killerCfg.name then tostring(killerCfg.name) else killerId
				local activeMuts = if type(state.activeMutations) == "table"
					then table.clone(state.activeMutations)
					else {}

				local ARCHETYPE_DEFEAT_TIPS: { [string]: string } = {
					ZombieConeTriple = "Astuce : Pose un 2e tireur ou greffe des membres Cactus pour abattre le Cône ×3.",
					ZombieBouclier = "Astuce : Utilise l'élément Acide ou le trait Perforant pour traverser son bouclier !",
					ZombieSprinter = "Astuce : Place une Noix GigaChad devant ou utilise le Gel pour freiner le Sprinter.",
					ZombieVRGlitch = "Astuce : Garde un tireur en ligne arrière et ralentis-le avec le Gel !",
					ZombieInvoqueur = "Astuce : Concentre ton DPS ou utilise des dégâts de zone contre ses Mini-Zombies.",
					ZombieBoss = "Astuce : Combine Gel + Acide/Perforant au Labo et une Noix GigaChad devant le Boss !",
				}
				local counterSpec = if type(GameConfig.GetZombieCounterAdvice) == "function"
					then GameConfig.GetZombieCounterAdvice(killerId, activeMuts)
					else {
						speciesId = "PistoSigma",
						organSlot = "Limbs",
						element = nil,
						reasonText = "Pose des tireurs à l'arrière et un tank devant tes plantes.",
					}
				local counterTip = if #activeMuts > 0
					then ZombieMutationEngine.GetCounterTip(activeMuts)
					else (ARCHETYPE_DEFEAT_TIPS[killerId] or ("Astuce : " .. tostring(counterSpec.reasonText or "")))

				local lostPlantValue = math.max(0, math.round(state.lostPlantValueThisWave or 0))
				local refundCash = math.round(lostPlantValue * 0.5)
				local floorCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.STARTING_CASH)
					or tonumber(GameConfig.STARTING_CASH)
					or 75

				state.lastDefeatInfo = {
					wave = math.max(1, state.wave),
					killerId = killerId,
					killerName = killerName,
					mutations = activeMuts,
					counterTip = counterTip,
					counterSpec = counterSpec,
					lostPlantValue = lostPlantValue,
					survivingPlants = survivingPlants,
					refundCash = refundCash,
					retryFloorCash = floorCash,
				}

				if (S.ctx.Remotes :: any).BossBarUpdate then
					(S.ctx.Remotes :: any).BossBarUpdate:FireClient(state.owner, { active = false })
				end
				S.ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
				S.ctx.Remotes.VisualFX:FireClient(state.owner, "GameOver", state.lastDefeatInfo)
				S.ctx.PushGameState(state.owner)
				return
			end
			S.ctx.PushGameState(state.owner, "fast")
			continue
		end

		if
			zombie.localX ~= zombie.lastRenderX
			or zombie.yOffset ~= zombie.lastRenderY
			or zombie.localZ ~= zombie.lastRenderZ
		then
			zombie.lastRenderX = zombie.localX
			zombie.lastRenderY = zombie.yOffset
			zombie.lastRenderZ = zombie.localZ
			local targetWorldCF = state.plot.originCFrame * CFrame.new(zombie.localX, zombie.yOffset, zombie.localZ)
			if
				zombie.canBulkMove
				and zombie.primaryPartRef
				and zombie.primaryPartRef.Parent
				and zombie.primaryRelCF
			then
				table.insert(bulkParts, zombie.primaryPartRef)
				table.insert(bulkCFrames, targetWorldCF * zombie.primaryRelCF)
			elseif zombie.model and zombie.model.Parent then
				zombie.model:PivotTo(targetWorldCF)
			end
		end
	end
	if #bulkParts > 0 then
		Workspace:BulkMoveTo(bulkParts, bulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end

	-- Synchronisation temps réel de la barre de PV Boss
	if hasLivingBoss and S.ctx.BossService then
		state.bossBarSyncTimer += dt
		if state.bossBarSyncTimer >= 0.25 then
			state.bossBarSyncTimer = 0
			S.ctx.Remotes.VisualFX:FireClient(
				state.owner,
				"BossBarUpdate",
				S.ctx.BossService.BuildBossBarPayload(state) or { active = false }
			)
		end
	elseif state.bossBarSyncTimer ~= 0 then
		state.bossBarSyncTimer = 0
	end

	-- 5. Mise à jour des orbes de BrainCash (aimantation logique, plantes Magnétiques & secours)
	local char = state.owner.Character
	local rootPart = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	local suppressOrbNet = state.isBenchmarkPlot == true
	for oIdx = #state.orbs, 1, -1 do
		local orb = state.orbs[oIdx]
		if not orb.part or not orb.part.Parent then
			table.remove(state.orbs, oIdx)
			continue
		end

		orb.lifeTimer -= dt
		if orb.isSoftHarvest == true and orb.lifeTimer <= 1.0 then
			CombatSimulation.collectOrb(state, oIdx, suppressOrbNet)
			continue
		end
		if orb.lifeTimer <= 0 then
			orb.part:Destroy()
			table.remove(state.orbs, oIdx)
			continue
		end

		local dist = if rootPart then (rootPart.Position - orb.part.Position).Magnitude else math.huge
		if dist <= CombatTypes.ORB_COLLECT_RADIUS then
			CombatSimulation.collectOrb(state, oIdx, suppressOrbNet)
			continue
		end

		if orb.attracting then
			orb.attractTimer = (orb.attractTimer or 0) - dt
			if (orb.attractTimer :: number) <= 0 then
				CombatSimulation.collectOrb(state, oIdx, suppressOrbNet)
			end
			continue
		end

		if dist <= CombatTypes.ORB_MAGNET_RADIUS then
			orb.attracting = true
			orb.attractTimer = 0.40
			orb.part:SetAttribute("Magnetizing", true)
		else
			for _, magPlant in ipairs(magnetPlants) do
				local range = if magPlant.magnetRange > 0 then magPlant.magnetRange else 24
				local dx = magPlant.localX - orb.localX
				local dz = magPlant.localZ - orb.localZ
				if (dx * dx + dz * dz) <= (range * range) then
					orb.attracting = true
					orb.attractTimer = 0.40
					orb.part:SetAttribute("Magnetizing", true)
					break
				end
			end
		end
	end

	-- 6. Vérification de fin de vague
	if state.waveActive and #state.spawnQueue == 0 and #state.zombies == 0 then
		state.waveActive = false
		state.freeMovesUsedThisInterwave = 0
		CombatTypes.setPlotWaveActiveAttr(state, false)
		state.bossBarSyncTimer = 0
		local hadWeather = S.ctx.WeatherEventService ~= nil
			and S.ctx.WeatherEventService.GetPlotWeatherPayload(state) ~= nil
		if S.ctx.WeatherEventService then
			S.ctx.WeatherEventService.ClearPlotWeather(state)
		end
		S.ctx.Remotes.VisualFX:FireClient(state.owner, "BossBarUpdate", { active = false })
		local waveClearOrbCash = 0
		for oIdx = #state.orbs, 1, -1 do
			waveClearOrbCash += CombatSimulation.collectOrb(state, oIdx, true)
		end
		if waveClearOrbCash > 0 then
			S.ctx.Remotes.VisualFX:FireClient(state.owner, "CashPop", {
				amount = waveClearOrbCash,
				position = (state.plot.originCFrame * CFrame.new(0, 4, 0)).Position,
			})
		end

		local rawBonus = if state.clearBonus > 0
			then state.clearBonus
			elseif type(GameConfig.GetWaveClearBonus) == "function" then GameConfig.GetWaveClearBonus(state.wave)
			else (35 + state.wave * 15)
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		local bonus = if profile then S.ctx.QuestService.ApplyCodexCashBonus(profile, rawBonus) else rawBonus
		-- Applique le bonus +10 % de la vague achevée à la prime de fin de vague (avant crédit et FX)
		local econ = GameConfig.ECONOMY
		local bonusRate = tonumber(econ and econ.NEXT_WAVE_GOLD_BONUS_RATE) or 0.10
		local bonusMult = math.clamp(state.waveGoldBonusMult or 1.0, 1.0, 1.0 + bonusRate)
		if bonusMult > 1.0 and bonus > 0 then
			bonus = math.max(1, math.round(bonus * bonusMult))
		end
		local partsGain = if type(GameConfig.GetWaveOrganPartsReward) == "function"
			then math.max(0, math.floor(tonumber(GameConfig.GetWaveOrganPartsReward(state.wave, hadWeather)) or 0))
			else 0
		if profile then
			profile.cash += bonus
			if partsGain > 0 then
				profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + partsGain
			end
			if state.wave > profile.bestWave then
				profile.bestWave = state.wave
				if S.ctx.QuestService and type(S.ctx.QuestService.MarkDirty) == "function" then
					S.ctx.QuestService.MarkDirty(state.owner, "both")
				end
			end
			S.ctx.UpdatePlayerPlotSign(state.owner)
			S.ctx.QuestService.RecordQuestProgress(state.owner, "WaveCleared", state.wave)
			if type(S.ctx.OnTutorialEvent) == "function" then
				S.ctx.OnTutorialEvent(state.owner, "WaveCleared", { wave = state.wave })
			end
			if S.ctx.LeaderboardService then
				S.ctx.LeaderboardService.OnPlayerScoreChanged(state.owner, profile.bestWave, profile.cash, false)
			end
			if
				profile.autoWaveEnabled == true
				and profile.bestWave >= 3
				and (not S.ctx.BossService or not S.ctx.BossService.HasPendingChest(state.owner))
			then
				state.autoWaveCountdown = 3.5
			end
		end

		S.ctx.Remotes.VisualFX:FireClient(state.owner, "WaveCleared", {
			wave = state.wave,
			bonus = bonus,
			organParts = partsGain,
		})
		-- Réinitialise le multiplicateur consommé et arme le bouton vert +10 % pour la vague suivante
		state.waveGoldBonusMult = 1.0
		if not state.gameOver and state.wave >= 1 then
			state.waveReadyForNextBonus = true
		end
		PlantVisualsAndTools.addJuiceGauge(state, PlantVisualsAndTools.getJuiceConfig().gainPerWaveClear, true)
		if profile and type(PlantVisualsAndTools.ApplyDewBetweenWaves) == "function" then
			PlantVisualsAndTools.ApplyDewBetweenWaves(state, profile)
		end
		if S.ctx and type(S.ctx.OnPlotArmyChanged) == "function" and state.owner then
			S.ctx.OnPlotArmyChanged(state.owner, PlantGridAndInspect.BuildPlotArmySnapshot(state))
		end
		S.ctx.PushGameState(state.owner)
	elseif not state.waveActive and not state.gameOver and state.autoWaveCountdown > 0 then
		local profile = S.ctx.ProfileStore.GetProfile(state.owner)
		if
			not profile
			or profile.autoWaveEnabled ~= true
			or profile.bestWave < 3
			or (S.ctx.BossService and S.ctx.BossService.HasPendingChest(state.owner))
		then
			state.autoWaveCountdown = 0
		elseif state.isClientMenuOpen ~= true then
			-- Gèle le compte à rebours tant qu'un menu/modale est ouvert côté client ; aucun bonus +10 % en auto-vague
			state.autoWaveCountdown -= dt
			if state.autoWaveCountdown <= 0 then
				state.autoWaveCountdown = 0
				CombatSimulation.startNextWaveForState(state, profile, false)
			end
		end
	end
end

function CombatSimulation.BuildNextWavePreview(state: PlotRuntimeState): { [string]: any }
	return S.ctx.ZombieMutationEngine.BuildNextWavePreview(
		state.wave + 1,
		state.plants,
		state.defenseHistory,
		S.ctx.GameConfig
	)
end

--[[
	Synergie outil (Étape 19) : applique gratuitement l'état Arrosée à toutes
	les plantes placées sur la parcelle pendant `duration` secondes.
]]

function CombatSimulation.SpawnZombieForPlot(
	state: PlotRuntimeState,
	typeId: string,
	forcedRow: number?,
	forcedLocalX: number?,
	customMaxHp: number?,
	skipMutations: boolean?,
	scaleOverride: number?
): ZombieRuntime?
	return CombatSimulation.spawnZombieForPlot(
		state,
		typeId,
		forcedRow,
		forcedLocalX,
		customMaxHp,
		skipMutations,
		scaleOverride
	)
end

--[[
	Nettoie et supprime l'état d'exécution d'une parcelle (lors de la déconnexion
	du propriétaire ou de la libération de la parcelle).
]]

return CombatSimulation
