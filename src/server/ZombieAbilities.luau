--!strict
--[[
================================================================================
  ZombieAbilities.luau
  Registre modulaire des capacités spéciales des zombies (sans aucune mutation
  inter-zombies : chaque archétype reste purement déterministe).

  Ce module centralise les cycles `OnSpawn`, `Tick`, `OnHit`, `OnDeath` :
  - `ZombieBoss` : onde de choc (`BossService.TickBossShockwave` + anim `ZBossStomp`)
  - `ZombieInfirmier` : impulsion de soin sur jusqu'à 2 alliés blessés (`ZHealCast`)
  - `ZombieVRGlitch` : téléportation courte périodique vers la gauche
  - `ZombieInvoqueur` : invocation de renforts sous le seuil de PV (`tryTriggerSummon`)
  - `ZombieBouclier` : absorption par le bouclier frontal et destruction visuelle
================================================================================
]]

local ZombieAbilities = {}

--[[
	Appelé à l'apparition d'un zombie (initialisation de compteurs d'aptitude).
]]
function ZombieAbilities.OnSpawn(_helpers: { [string]: any }, _state: any, zombie: any, cfg: { [string]: any }?)
	if not zombie then
		return
	end
	zombie.healTimer = tonumber(zombie.healTimer) or 0
	zombie.glitchTimer = tonumber(zombie.glitchTimer) or 0

	local zCfg = cfg or zombie.cfg
	if type(zCfg) == "table" then
		-- Résistance/faiblesse élémentaire déterministe (ex: ZombieCatapulte Feu faible au Gel)
		if zCfg.resistElement == "Feu" or zombie.typeId == "ZombieCatapulte" then
			zombie.fireResist = math.max(tonumber(zombie.fireResist) or 0, 0.40)
			zombie.weakElement = tostring(zCfg.weakElement or "Gel")
		end
		if zCfg.canPoleVault == true or zombie.typeId == "ZombieParkour" then
			zombie.canPoleVault = true
			zombie.hasVaulted = false
			zombie.vaultTimer = 0
			zombie.vaultDuration = math.max(0.35, tonumber(zCfg.vaultDuration) or 0.60)
		end
		if (tonumber(zCfg.lobInterval) or 0) > 0 or zombie.typeId == "ZombieCatapulte" then
			zombie.canLob = true
			zombie.lobStopX = -36 + ((tonumber(zCfg.lobRangeCol) or 6.5) - 0.5) * 8
			zombie.lobChargeSec = math.max(0.4, tonumber(zCfg.lobChargeSec) or 1.0)
			zombie.lobInterval = math.max(1.5, tonumber(zCfg.lobInterval) or 4.2)
			zombie.lobDamage = math.max(8, tonumber(zCfg.lobDamage) or 24)
			zombie.lobCooldownTimer = zombie.lobInterval * 0.65
			zombie.lobChargeTimer = 0
			zombie.isLobCharging = false
			zombie.isLobPaused = false
		end
		-- Lot 2 & Lot 3 (Expansion V1 - M3)
		if zCfg.potArmor == true or zombie.typeId == "ZombieChefMetal" then
			zombie.potArmorActive = true
			zombie.weakElement = tostring(zCfg.weakElement or "Acide")
		end
		if zCfg.ramCharge == true or zombie.typeId == "ZombieBelier" then
			zombie.canRamCharge = true
			zombie.ramSpeedMult = math.max(1.5, tonumber(zCfg.ramSpeedMult) or 2.1)
			zombie.ramCd = math.max(4.0, tonumber(zCfg.ramCd) or 6.5)
			zombie.ramCooldownTimer = zombie.ramCd * 0.6
			zombie.ramTimer = 0
			zombie.isRamming = false
		end
		if zCfg.antiHealOnDeath == true or zombie.typeId == "ZombieBarilTox" then
			zombie.antiHealOnDeath = true
			zombie.antiHealRadius = math.max(8, tonumber(zCfg.antiHealRadius) or 14)
			zombie.antiHealDuration = math.max(3.0, tonumber(zCfg.antiHealDuration) or 6.0)
			zombie.weakElement = tostring(zCfg.weakElement or "Feu")
		end
		if (tonumber(zCfg.freezeInterval) or 0) > 0 or zombie.typeId == "ZombieCryo" then
			zombie.canCryoFreeze = true
			zombie.freezeRadius = math.max(6, tonumber(zCfg.freezeRadius) or 11)
			zombie.freezeInterval = math.max(4.0, tonumber(zCfg.freezeInterval) or 6.5)
			zombie.freezeDuration = math.max(1.5, tonumber(zCfg.freezeDuration) or 2.5)
			zombie.freezeTimer = zombie.freezeInterval * 0.5
			zombie.weakElement = tostring(zCfg.weakElement or "Feu")
		end
		if zCfg.laneSwitch == true or zombie.typeId == "ZombieRoller" then
			zombie.canLaneSwitch = true
			zombie.laneSwitchInterval = math.max(3.0, tonumber(zCfg.laneSwitchInterval) or 4.5)
			zombie.laneSwitchTimer = zombie.laneSwitchInterval * 0.6
		end
		if zCfg.stealOrbs == true or zombie.typeId == "ZombieAspiCash" then
			zombie.canStealOrbs = true
			zombie.stealRadius = math.max(10, tonumber(zCfg.stealRadius) or 18)
			zombie.stealCap = math.max(40, tonumber(zCfg.stealCap) or 120)
			zombie.stolenCash = 0
		end
		if (tonumber(zCfg.speedAuraRadius) or 0) > 0 or zombie.typeId == "ZombieTambour" then
			zombie.hasDrumAura = true
			zombie.speedAuraRadius = math.max(8, tonumber(zCfg.speedAuraRadius) or 16)
			zombie.speedAuraMult = math.clamp(tonumber(zCfg.speedAuraMult) or 1.28, 1.05, 1.40)
			zombie.drumTimer = 0
		end
		if (tonumber(zCfg.droneCount) or 0) > 0 or zombie.typeId == "ZombieRuche" then
			zombie.canSpawnDrones = true
			zombie.droneThreshold = tonumber(zCfg.droneThreshold) or 0.5
			zombie.droneCount = math.max(1, math.floor(tonumber(zCfg.droneCount) or 2))
			zombie.droneType = tostring(zCfg.droneType or "ZombieMini")
			zombie.droneDropsUsed = 0
		end
		if zCfg.mirrorReflect == true or zombie.typeId == "ZombieMiroir" then
			zombie.mirrorActive = true
			zombie.mirrorReflectsLeft = math.max(1, math.floor(tonumber(zCfg.mirrorMaxReflects) or 5))
		end
		if (tonumber(zCfg.smokeDodgeChance) or 0) > 0 or zombie.typeId == "ZombieFumee" then
			zombie.smokeDodgeChance = math.clamp(tonumber(zCfg.smokeDodgeChance) or 0.45, 0.1, 0.70)
			zombie.smokeDodgeCooldown = math.max(0.6, tonumber(zCfg.smokeDodgeCooldown) or 1.2)
			zombie.smokeDodgeUntil = 0
		end
		if (tonumber(zCfg.splitThreshold) or 0) > 0 or zombie.typeId == "ZombieGigogne" then
			zombie.canSplit = (zombie.isMini ~= true)
			zombie.hasSplit = false
			zombie.splitThreshold = math.clamp(tonumber(zCfg.splitThreshold) or 0.35, 0.15, 0.65)
			zombie.splitCount = math.max(2, math.floor(tonumber(zCfg.splitCount) or 2))
		end
		if zCfg.isMiniBoss == true or zombie.typeId == "ZombieTitanChantier" then
			zombie.isMiniBoss = true
			zombie.slamInterval = math.max(4.5, tonumber(zCfg.slamInterval) or 6.0)
			zombie.slamChargeSec = math.max(0.6, tonumber(zCfg.slamChargeSec) or 1.0)
			zombie.slamTileRange = math.max(1, math.floor(tonumber(zCfg.slamTileRange) or 2))
			zombie.slamDamage = math.max(15, tonumber(zCfg.slamDamage) or 34)
			zombie.slamStunSec = math.max(0.8, tonumber(zCfg.slamStunSec) or 1.6)
			zombie.slamTimer = 2.0
			zombie.isSlamCharging = false
			zombie.slamChargeTimer = 0
		end
	end
end

local function hideVaultPole(zombie: any)
	if not zombie or not zombie.model or not zombie.model.Parent then
		return
	end
	local pole = zombie.model:FindFirstChild("Equip_VaultPole", true)
	if pole then
		if pole:IsA("BasePart") then
			pole.Transparency = 1
		end
		pole:Destroy()
	end
end

--[[
	Gère la tentative de saut à la perche du `ZombieParkour` au contact d'une plante.
	Retourne `true` si le saut démarre (ou est en cours) et que la morsure normale doit
	être sautée ce tick ; `false` sinon (ex: déjà sauté ou interrompu par Gel).
]]
function ZombieAbilities.TryStartPoleVault(
	helpers: { [string]: any },
	state: any,
	zombie: any,
	blockingPlant: any
): boolean
	if not zombie or not zombie.canPoleVault or zombie.hasVaulted then
		return false
	end
	if (tonumber(zombie.vaultTimer) or 0) > 0 then
		return true
	end

	-- Interrompu par Gel / ralentissement : perd sa perche et ne saute pas !
	if (tonumber(zombie.slowTimer) or 0) > 0 and not zombie.immuneSlow then
		zombie.hasVaulted = true
		hideVaultPole(zombie)
		if type(helpers.QueueCombatVFX) == "function" and zombie.model and zombie.model.PrimaryPart then
			helpers.QueueCombatVFX(state, "S", zombie.model.PrimaryPart.Position, Color3.fromRGB(106, 230, 255), true)
		end
		return false
	end

	local breachX = tonumber(helpers.PlotBreachX) or -38
	local dur = math.max(0.35, tonumber(zombie.vaultDuration) or 0.60)
	local startX = tonumber(zombie.localX) or 0
	-- Ne saute jamais directement dans la maison devant la colonne 1
	local targetX = math.max(breachX + 3.0, (tonumber(blockingPlant.localX) or startX) - 6.5)

	zombie.vaultStartX = startX
	zombie.vaultTargetX = targetX
	zombie.vaultStartY = tonumber(zombie.yOffset) or 0
	zombie.vaultTimer = dur
	zombie.vaultTotalDuration = dur
	zombie.isVaulting = true

	if type(helpers.QueueZombieAnimAction) == "function" then
		helpers.QueueZombieAnimAction(state, zombie.model, "ZPoleVault")
	end
	if type(helpers.QueueCombatVFX) == "function" then
		local srcPos = (state.plot.originCFrame * CFrame.new(startX, 1.5, zombie.localZ)).Position
		helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
			t = "ZAB",
			ab = "Vault",
			x = srcPos.X,
			y = srcPos.Y,
			zNum = srcPos.Z,
			zModel = zombie.model,
		})
	end
	return true
end

--[[
	Vérifie et déclenche l'invocation du `ZombieInvoqueur` sous son seuil de PV.
]]
function ZombieAbilities.CheckSummon(helpers: { [string]: any }, state: any, zombie: any)
	if not zombie or (tonumber(zombie.hp) or 0) <= 0 or (tonumber(zombie.maxHp) or 0) <= 0 then
		return
	end

	-- 1) ZombieRuche : lâche des drones sur 3 lignes (max 2 lâchers, strictement plafonnés à 6 drones actifs/parcelle)
	if zombie.canSpawnDrones and (tonumber(zombie.droneDropsUsed) or 0) < 2 then
		local threshold = if zombie.droneDropsUsed == 0 then (tonumber(zombie.droneThreshold) or 0.5) else 0.22
		if (zombie.hp / zombie.maxHp) <= threshold then
			zombie.droneDropsUsed = (tonumber(zombie.droneDropsUsed) or 0) + 1
			local activeDrones = 0
			for _, z in ipairs(state.zombies or {}) do
				if z.isHiveDrone == true and (tonumber(z.hp) or 0) > 0 then
					activeDrones += 1
				end
			end
			local room = math.max(0, 6 - activeDrones)
			if room > 0 and type(helpers.SpawnZombie) == "function" then
				local toSpawn = math.min(room, tonumber(zombie.droneCount) or 2)
				local hpMult = if (tonumber(state.hpMultiplier) or 0) > 0 then state.hpMultiplier else 1
				local droneHp = math.max(20, math.round(42 * hpMult))
				local breachX = tonumber(helpers.PlotBreachX) or -38
				local spawnX = tonumber(helpers.PlotSpawnX) or 44
				local laneOffsets = { 0, -1, 1 }
				for i = 1, toSpawn do
					local targetRow = math.clamp(zombie.row + laneOffsets[((i - 1) % 3) + 1], 1, 5)
					-- Empêche ZombieRuche de spawner des drones sur une ligne verrouillée au Tier 1
					if type(helpers.IsRowUnlocked) == "function" and not helpers.IsRowUnlocked(state, targetRow) then
						targetRow = zombie.row
					end
					local sx = math.clamp(zombie.localX - 1.5 + i * 0.8, breachX + 4, spawnX)
					local drone =
						helpers.SpawnZombie(state, zombie.droneType or "ZombieMini", targetRow, sx, droneHp, true)
					if drone then
						drone.isHiveDrone = true
					end
				end
				if type(helpers.QueueCombatVFX) == "function" then
					local srcPos = (state.plot.originCFrame * CFrame.new(
						zombie.localX,
						zombie.yOffset + 2.2,
						zombie.localZ
					)).Position
					helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
						t = "ZAB",
						ab = "Swarm",
						x = srcPos.X,
						y = srcPos.Y,
						zNum = srcPos.Z,
						zModel = zombie.model,
					})
				end
			end
		end
	end

	-- 2) ZombieGigogne : scission unique 1 -> 2 minis sous 35 % PV
	if zombie.canSplit and not zombie.hasSplit then
		local splitRatio = tonumber(zombie.splitThreshold) or 0.35
		if (zombie.hp / zombie.maxHp) <= splitRatio then
			zombie.hasSplit = true
			if type(helpers.SpawnZombie) == "function" then
				local count = math.max(2, tonumber(zombie.splitCount) or 2)
				local miniHp = math.max(35, math.round(zombie.maxHp * 0.30))
				local breachX = tonumber(helpers.PlotBreachX) or -38
				local spawnX = tonumber(helpers.PlotSpawnX) or 44
				for i = 1, count do
					local sx = math.clamp(zombie.localX + (if i == 1 then -1.8 else 1.8), breachX + 4, spawnX)
					local mini = helpers.SpawnZombie(state, "ZombieGigogne", zombie.row, sx, miniHp, true, 0.55)
					if mini then
						mini.isMini = true
						mini.canSplit = false
						mini.hasSplit = true
						mini.speed = (tonumber(zombie.speed) or 2.5) * 1.25
					end
				end
				if type(helpers.QueueCombatVFX) == "function" then
					local srcPos = (state.plot.originCFrame * CFrame.new(
						zombie.localX,
						zombie.yOffset + 1.8,
						zombie.localZ
					)).Position
					helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
						t = "ZAB",
						ab = "Split",
						x = srcPos.X,
						y = srcPos.Y,
						zNum = srcPos.Z,
						zModel = zombie.model,
					})
				end
			end
		end
	end

	if zombie.hasSummoned or (tonumber(zombie.summonThreshold) or 0) <= 0 then
		return
	end
	if (zombie.hp / zombie.maxHp) > zombie.summonThreshold then
		return
	end

	zombie.hasSummoned = true
	local summonType = zombie.summonType or "ZombieMini"
	local summonCount = if (tonumber(zombie.summonCount) or 0) > 0 then zombie.summonCount else 2
	local hpMult = if (tonumber(state.hpMultiplier) or 0) > 0 then state.hpMultiplier else 1
	local miniHp = math.max(25, math.round(50 * hpMult))
	local breachX = tonumber(helpers.PlotBreachX) or -24
	local spawnX = tonumber(helpers.PlotSpawnX) or 64

	for i = 1, summonCount do
		local offset = if i == 1 then -1.5 else 1.5
		local sx = math.clamp(zombie.localX + offset, breachX + 4, spawnX)
		if type(helpers.SpawnZombie) == "function" then
			helpers.SpawnZombie(state, summonType, zombie.row, sx, miniHp, true)
		end
	end

	if helpers.VisualFXRemote and state.owner then
		local worldPos = (state.plot.originCFrame * CFrame.new(zombie.localX, 2.5, zombie.localZ)).Position
		helpers.VisualFXRemote:FireClient(state.owner, "ZombieSummon", {
			position = worldPos,
			count = summonCount,
		})
	end
end

--[[
	Gère la réduction/absorption par le bouclier frontal (`ZombieBouclier`).
	Retourne `(hpDamageInput, fullyBlocked)`.
]]
function ZombieAbilities.OnHitShield(
	helpers: { [string]: any },
	state: any,
	zombie: any,
	rawDamage: number,
	hitPosition: Vector3,
	isArmorPiercing: boolean,
	splashRadius: number
): (number, boolean)
	if not zombie or (tonumber(zombie.shieldHp) or 0) <= 0 then
		return rawDamage, false
	end

	local hpDamageInput = rawDamage
	local fullyBlocked = false

	if isArmorPiercing or splashRadius > 0 then
		zombie.shieldHp = math.max(0, zombie.shieldHp - math.round(rawDamage * 0.25))
		if zombie.shieldHp <= 0 and type(helpers.QueueCombatVFX) == "function" then
			helpers.QueueCombatVFX(state, "S", hitPosition, nil, true)
		end
	else
		local absorbed = math.min(zombie.shieldHp, rawDamage)
		zombie.shieldHp -= absorbed
		hpDamageInput = rawDamage - absorbed
		fullyBlocked = hpDamageInput <= 0
		if type(helpers.QueueCombatVFX) == "function" then
			helpers.QueueCombatVFX(state, "S", hitPosition, nil, zombie.shieldHp <= 0)
		end
	end

	if zombie.model and zombie.model.Parent then
		zombie.model:SetAttribute("ShieldHp", math.max(0, math.round(zombie.shieldHp)))
		if zombie.shieldHp <= 0 then
			local shieldPart = zombie.model:FindFirstChild("FrontShield")
			if shieldPart then
				shieldPart:Destroy()
			end
		end
	end

	return hpDamageInput, fullyBlocked
end

--[[
	Met à jour les aptitudes actives d'un zombie à chaque tick Heartbeat :
	- Boss shockwave (`ZombieBoss`)
	- Soin de zone (`ZombieInfirmier`)
	- Téléportation Glitch (`ZombieVRGlitch`)
	- Invocation sous seuil (`ZombieInvoqueur`)
	Retourne `isLivingBoss: boolean`.
]]
function ZombieAbilities.Tick(helpers: { [string]: any }, state: any, zombie: any, dt: number): boolean
	if not zombie or (tonumber(zombie.hp) or 0) <= 0 then
		return false
	end

	local isLivingBoss = false

	-- 1. Onde de choc du Boss ou Frappe du Mini-Boss Titan du Chantier
	if zombie.typeId == "ZombieBoss" then
		isLivingBoss = true
		if helpers.BossService and type(helpers.BossService.TickBossShockwave) == "function" then
			if helpers.BossService.TickBossShockwave(state, zombie, dt) then
				if type(helpers.QueueZombieAnimAction) == "function" then
					helpers.QueueZombieAnimAction(state, zombie.model, "ZBossStomp")
				end
			end
		end
	elseif zombie.typeId == "ZombieTitanChantier" or zombie.isMiniBoss then
		isLivingBoss = true
		if zombie.isSlamCharging then
			zombie.slamChargeTimer = (tonumber(zombie.slamChargeTimer) or 0) + dt
			if zombie.slamChargeTimer >= (tonumber(zombie.slamChargeSec) or 1.0) then
				zombie.isSlamCharging = false
				zombie.slamChargeTimer = 0
				zombie.slamTimer = 0
				-- Frappe au marteau-piqueur sur les 2 cases devant lui uniquement (0 étourdissement pleine ligne)
				local slamRangeStuds = (tonumber(zombie.slamTileRange) or 2) * 8 + 2
				local slamDmg = tonumber(zombie.slamDamage) or 34
				local slamStun = tonumber(zombie.slamStunSec) or 1.6
				local rowPlants = if state.plants
						and (type(state.rowPlantCount) ~= "table" or (state.rowPlantCount[zombie.row] or 0) > 0)
					then state.plants[zombie.row]
					else nil
				if rowPlants then
					for colIdx = 9, 1, -1 do
						local p = rowPlants[colIdx]
						if p and (tonumber(p.hp) or 0) > 0 then
							local dist = (tonumber(zombie.localX) or 0) - (tonumber(p.localX) or 0)
							if dist >= -2 and dist <= slamRangeStuds then
								local rem = slamDmg
								if (tonumber(p.bunkerShieldHp) or 0) > 0 then
									local absorbed = math.min(p.bunkerShieldHp, rem)
									p.bunkerShieldHp -= absorbed
									rem -= absorbed
									if p.model and p.model.Parent then
										p.model:SetAttribute("BunkerShieldHp", math.round(p.bunkerShieldHp))
									end
								end
								if rem > 0 then
									p.hp -= rem
								end
								p.stunTimer = math.max(tonumber(p.stunTimer) or 0, slamStun)
								if type(helpers.UpdatePlantHpVisuals) == "function" then
									helpers.UpdatePlantHpVisuals(p)
								end
								if type(helpers.QueuePlantAnimAction) == "function" then
									helpers.QueuePlantAnimAction(state, p, "Hit", 1)
								end
								if p.hp <= 0 and type(helpers.RemovePlantFromPlot) == "function" then
									state.lostPlantValueThisWave = (state.lostPlantValueThisWave or 0)
										+ math.max(0, math.round(p.cost or 0))
									helpers.RemovePlantFromPlot(state, p.row, p.col, true)
								end
							end
						end
					end
				end
				if type(helpers.QueueCombatVFX) == "function" then
					local slamPos = (state.plot.originCFrame * CFrame.new(zombie.localX - 4, 1.8, zombie.localZ)).Position
					helpers.QueueCombatVFX(state, "ZAB", slamPos, Color3.fromRGB(255, 168, 36), nil, {
						t = "ZAB",
						ab = "SlamDrill",
						x = slamPos.X,
						y = slamPos.Y,
						zNum = slamPos.Z,
						tx = slamPos.X,
						ty = slamPos.Y,
						tz = slamPos.Z,
						zModel = zombie.model,
					})
				end
			end
		else
			zombie.slamTimer = (tonumber(zombie.slamTimer) or 0) + dt
			if zombie.slamTimer >= (tonumber(zombie.slamInterval) or 6.0) then
				zombie.isSlamCharging = true
				zombie.slamChargeTimer = 0
				if type(helpers.QueueZombieAnimAction) == "function" then
					helpers.QueueZombieAnimAction(state, zombie.model, "ZAnticipate")
				end
			end
		end
	end

	-- 2. Invocation sous seuil de PV (`ZombieInvoqueur`)
	ZombieAbilities.CheckSummon(helpers, state, zombie)

	-- 3. ZombieInfirmier : impulsion de soin sur jusqu'à 2 alliés blessés à portée
	local zHealAmount = tonumber(zombie.healAmount) or 0
	local zHealRadius = tonumber(zombie.healRadius) or 0
	local zHealInterval = tonumber(zombie.healInterval) or 0
	if zHealAmount > 0 and zHealRadius > 0 and zHealInterval > 0 then
		local nextHealTimer = (tonumber(zombie.healTimer) or 0) + dt
		if nextHealTimer >= zHealInterval then
			if not state.zombies or #state.zombies <= 1 then
				zombie.healTimer = math.max(0, zHealInterval - 0.15)
			else
				local healNow = os.clock()
				local healRadSq = zHealRadius * zHealRadius
				local healCandidates: { { ally: any, hpRatio: number, distSq: number } } = {}
				for _, ally in ipairs(state.zombies) do
					if
						ally ~= zombie
						and ally.hp > 0
						and ally.hp < ally.maxHp
						and math.abs(ally.row - zombie.row) <= 1
						and (ally.antiHealUntil or 0) <= healNow
					then
						local dx = ally.localX - zombie.localX
						local dz = ally.localZ - zombie.localZ
						local distSq = dx * dx + dz * dz
						if distSq <= healRadSq then
							table.insert(healCandidates, {
								ally = ally,
								hpRatio = ally.hp / math.max(1, ally.maxHp),
								distSq = distSq,
							})
						end
					end
				end

				if #healCandidates > 0 then
					table.sort(healCandidates, function(a, b)
						if math.abs(a.hpRatio - b.hpRatio) > 0.01 then
							return a.hpRatio < b.hpRatio
						end
						return a.distSq < b.distSq
					end)

					zombie.healTimer = 0
					if type(helpers.QueueZombieAnimAction) == "function" then
						helpers.QueueZombieAnimAction(state, zombie.model, "ZHealCast")
					end

					local healSourcePos = (state.plot.originCFrame * CFrame.new(
						zombie.localX,
						zombie.yOffset + 2.6,
						zombie.localZ
					)).Position
					if zombie.model and zombie.model.Parent then
						local muzzleHeal = zombie.model:FindFirstChild("Muzzle_Heal", true)
						if muzzleHeal and muzzleHeal:IsA("Attachment") then
							healSourcePos = muzzleHeal.WorldPosition
						elseif muzzleHeal and muzzleHeal:IsA("BasePart") then
							healSourcePos = muzzleHeal.Position
						end
					end

					local maxTargets = math.min(2, #healCandidates)
					for idx = 1, maxTargets do
						local ally = healCandidates[idx].ally
						ally.hp = math.min(ally.maxHp, ally.hp + zHealAmount)
						if ally.model and ally.model.Parent then
							ally.model:SetAttribute(
								"BuffReactTick",
								(tonumber(ally.model:GetAttribute("BuffReactTick")) or 0) + 1
							)
						end
						local allyPos = (state.plot.originCFrame * CFrame.new(
							ally.localX,
							ally.yOffset + 2.0,
							ally.localZ
						)).Position
						if type(helpers.QueueCombatVFX) == "function" then
							helpers.QueueCombatVFX(state, "ZAB", healSourcePos, nil, nil, {
								t = "ZAB",
								ab = "Heal",
								x = healSourcePos.X,
								y = healSourcePos.Y,
								zNum = healSourcePos.Z,
								tx = allyPos.X,
								ty = allyPos.Y,
								tz = allyPos.Z,
								zModel = zombie.model,
							})
						end
					end
				else
					zombie.healTimer = math.max(0, zHealInterval - 0.15)
				end
			end
		else
			zombie.healTimer = nextHealTimer
		end
	end

	-- 4. Téléportation courte du Zombie VR Glitch
	local gInterval = tonumber(zombie.glitchInterval) or 0
	local gJump = tonumber(zombie.glitchJump) or 0
	if gInterval > 0 and gJump > 0 and not zombie.isTreasure then
		zombie.glitchTimer = (tonumber(zombie.glitchTimer) or 0) + dt
		if zombie.glitchTimer >= gInterval then
			zombie.glitchTimer = 0
			local breachX = tonumber(helpers.PlotBreachX) or -24
			local oldGlitchWorld = (state.plot.originCFrame * CFrame.new(zombie.localX, 2.5, zombie.localZ)).Position
			local jumpDist = if (tonumber(zombie.slowTimer) or 0) > 0 and not zombie.immuneSlow
				then gJump * 0.5
				else gJump
			zombie.localX = math.max(breachX + 2.5, zombie.localX - jumpDist)
			local glitchWorld = (state.plot.originCFrame * CFrame.new(zombie.localX, 2.5, zombie.localZ)).Position
			if helpers.VisualFXRemote and state.owner then
				helpers.VisualFXRemote:FireClient(state.owner, "ZombieGlitch", {
					fromPosition = oldGlitchWorld,
					position = glitchWorld,
				})
			end
		end
	end

	-- 5. Saut à la perche actif du ZombieParkour (arc 0.60 s puis retrait Equip_VaultPole)
	if zombie.isVaulting and (tonumber(zombie.vaultTimer) or 0) > 0 then
		-- Si un effet de Gel frappe en plein saut, annule l'élan et ramène au sol
		if (tonumber(zombie.slowTimer) or 0) > 0 and not zombie.immuneSlow then
			zombie.isVaulting = false
			zombie.vaultTimer = 0
			zombie.hasVaulted = true
			zombie.yOffset = zombie.vaultStartY or 0
			hideVaultPole(zombie)
		else
			zombie.vaultTimer -= dt
			local totalDur = math.max(0.1, tonumber(zombie.vaultTotalDuration) or 0.60)
			local alpha = math.clamp(1 - (zombie.vaultTimer / totalDur), 0, 1)
			local sx = tonumber(zombie.vaultStartX) or zombie.localX
			local tx = tonumber(zombie.vaultTargetX) or zombie.localX
			local baseY = tonumber(zombie.vaultStartY) or 0
			zombie.localX = sx + (tx - sx) * alpha
			zombie.yOffset = baseY + 4 * 4.5 * alpha * (1 - alpha)
			if zombie.vaultTimer <= 0 then
				zombie.isVaulting = false
				zombie.vaultTimer = 0
				zombie.hasVaulted = true
				zombie.yOffset = baseY
				zombie.speed = (tonumber(zombie.speed) or 4.6) * 0.72
				hideVaultPole(zombie)
			end
		end
	end

	-- 6. ZombieCatapulte : arrêt à mi-ligne et tir en cloche sur la plante la plus en arrière
	if zombie.canLob and not zombie.isTreasure then
		-- Résolution d'une boîte pizza déjà en vol (0.65 s de trajet)
		if zombie.pendingLob then
			zombie.pendingLob.remaining -= dt
			if zombie.pendingLob.remaining <= 0 then
				local targetPlant = zombie.pendingLob.plant
				local lobDmg = zombie.pendingLob.damage
				zombie.pendingLob = nil
				if
					targetPlant
					and state.plants
					and state.plants[targetPlant.row]
					and state.plants[targetPlant.row][targetPlant.col] == targetPlant
					and (tonumber(targetPlant.hp) or 0) > 0
				then
					local safeDmg = math.min(lobDmg, math.max(10, math.floor(targetPlant.maxHp * 0.45)))
					targetPlant.hp -= safeDmg
					if type(helpers.UpdatePlantHpVisuals) == "function" then
						helpers.UpdatePlantHpVisuals(targetPlant)
					end
					if type(helpers.QueuePlantAnimAction) == "function" then
						helpers.QueuePlantAnimAction(state, targetPlant, "Hit", 1)
					end
					if type(helpers.QueueCombatVFX) == "function" and targetPlant.worldPos then
						helpers.QueueCombatVFX(state, "X", targetPlant.worldPos, Color3.fromRGB(232, 54, 54), nil, {
							e = "Feu",
							r = 2.5,
							d = safeDmg,
						})
					end
					if targetPlant.hp <= 0 and type(helpers.RemovePlantFromPlot) == "function" then
						state.lostPlantValueThisWave = (state.lostPlantValueThisWave or 0)
							+ math.max(0, math.round(targetPlant.cost or 0))
						helpers.RemovePlantFromPlot(state, targetPlant.row, targetPlant.col, true)
					end
				end
			end
		end

		-- Recherche de la plante vivante la plus à gauche (colonne minimale) sur la ligne
		local backlinePlant: any = nil
		local rowPlants = if state.plants
				and (type(state.rowPlantCount) ~= "table" or (state.rowPlantCount[zombie.row] or 0) > 0)
			then state.plants[zombie.row]
			else nil
		if rowPlants then
			for colIdx = 1, 9 do
				local cand = rowPlants[colIdx]
				if cand and (tonumber(cand.hp) or 0) > 0 and cand.localX < (zombie.localX - 4) then
					backlinePlant = cand
					break
				end
			end
		end

		local stopX = tonumber(zombie.lobStopX) or 12
		if backlinePlant and zombie.localX <= stopX then
			zombie.isLobPaused = true
			local slowMult = if (tonumber(zombie.slowTimer) or 0) > 0 and not zombie.immuneSlow
				then math.clamp(tonumber(zombie.slowFactor) or 0.55, 0.25, 1.0)
				else 1.0
			if zombie.isLobCharging then
				zombie.lobChargeTimer = (tonumber(zombie.lobChargeTimer) or 0) + dt * slowMult
				if zombie.lobChargeTimer >= (tonumber(zombie.lobChargeSec) or 1.0) then
					zombie.isLobCharging = false
					zombie.lobChargeTimer = 0
					zombie.lobCooldownTimer = 0
					local lobOrigin = (state.plot.originCFrame * CFrame.new(
						zombie.localX,
						zombie.yOffset + 3.2,
						zombie.localZ
					)).Position
					if zombie.model and zombie.model.Parent then
						local muzzleLob = zombie.model:FindFirstChild("Muzzle_Lob", true)
						if muzzleLob and muzzleLob:IsA("Attachment") then
							lobOrigin = muzzleLob.WorldPosition
						elseif muzzleLob and muzzleLob:IsA("BasePart") then
							lobOrigin = muzzleLob.Position
						end
					end
					local dstPos = backlinePlant.worldPos
						or (state.plot.originCFrame * CFrame.new(backlinePlant.localX, 2.0, backlinePlant.localZ)).Position
					if type(helpers.QueueCombatVFX) == "function" then
						helpers.QueueCombatVFX(state, "ZAB", lobOrigin, Color3.fromRGB(255, 140, 48), nil, {
							t = "ZAB",
							ab = "Lob",
							x = lobOrigin.X,
							y = lobOrigin.Y,
							zNum = lobOrigin.Z,
							tx = dstPos.X,
							ty = dstPos.Y,
							tz = dstPos.Z,
							zModel = zombie.model,
						})
					end
					zombie.pendingLob = {
						plant = backlinePlant,
						damage = tonumber(zombie.lobDamage) or 24,
						remaining = 0.65,
					}
				end
			else
				zombie.lobCooldownTimer = (tonumber(zombie.lobCooldownTimer) or 0) + dt * slowMult
				if zombie.lobCooldownTimer >= (tonumber(zombie.lobInterval) or 4.2) then
					zombie.isLobCharging = true
					zombie.lobChargeTimer = 0
					if type(helpers.QueueZombieAnimAction) == "function" then
						helpers.QueueZombieAnimAction(state, zombie.model, "ZAnticipate")
					end
				end
			end
		else
			zombie.isLobPaused = false
			zombie.isLobCharging = false
			zombie.lobChargeTimer = 0
		end
	end

	-- 7. ZombieBelier : charge rapide périodique (annulée par Gel / Glissade)
	if zombie.canRamCharge and not zombie.isTreasure then
		if (tonumber(zombie.slowTimer) or 0) > 0 and not zombie.immuneSlow then
			zombie.isRamming = false
			zombie.ramTimer = 0
		elseif zombie.isRamming then
			zombie.ramTimer = (tonumber(zombie.ramTimer) or 0) - dt
			if zombie.ramTimer <= 0 then
				zombie.isRamming = false
			end
		else
			zombie.ramCooldownTimer = (tonumber(zombie.ramCooldownTimer) or 0) + dt
			if zombie.ramCooldownTimer >= (tonumber(zombie.ramCd) or 6.5) then
				zombie.ramCooldownTimer = 0
				zombie.isRamming = true
				zombie.ramTimer = 1.6
				if type(helpers.QueueZombieAnimAction) == "function" then
					helpers.QueueZombieAnimAction(state, zombie.model, "ZRamCharge")
				end
				if type(helpers.QueueCombatVFX) == "function" then
					local srcPos = (state.plot.originCFrame * CFrame.new(
						zombie.localX,
						zombie.yOffset + 1.8,
						zombie.localZ
					)).Position
					helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
						t = "ZAB",
						ab = "Ram",
						x = srcPos.X,
						y = srcPos.Y,
						zNum = srcPos.Z,
						zModel = zombie.model,
					})
				end
			end
		end
	end

	-- 8. ZombieCryo : gèle temporairement la plante la plus proche devant lui (sauf plante Feu)
	if zombie.canCryoFreeze and not zombie.isTreasure then
		zombie.freezeTimer = (tonumber(zombie.freezeTimer) or 0) + dt
		if zombie.freezeTimer >= (tonumber(zombie.freezeInterval) or 6.5) then
			zombie.freezeTimer = 0
			local rowPlants = if state.plants
					and (type(state.rowPlantCount) ~= "table" or (state.rowPlantCount[zombie.row] or 0) > 0)
				then state.plants[zombie.row]
				else nil
			if rowPlants then
				local rad = tonumber(zombie.freezeRadius) or 11
				for colIdx = 9, 1, -1 do
					local p = rowPlants[colIdx]
					if
						p
						and (tonumber(p.hp) or 0) > 0
						and p.element ~= "Feu"
						and math.abs((tonumber(zombie.localX) or 0) - (tonumber(p.localX) or 0)) <= rad
					then
						p.stunTimer = math.max(tonumber(p.stunTimer) or 0, tonumber(zombie.freezeDuration) or 2.5)
						if type(helpers.QueueZombieAnimAction) == "function" then
							helpers.QueueZombieAnimAction(state, zombie.model, "ZSpecialCast")
						end
						if type(helpers.QueueCombatVFX) == "function" and p.worldPos then
							local srcPos = (state.plot.originCFrame * CFrame.new(
								zombie.localX,
								zombie.yOffset + 2.0,
								zombie.localZ
							)).Position
							helpers.QueueCombatVFX(state, "ZAB", srcPos, Color3.fromRGB(98, 224, 255), nil, {
								t = "ZAB",
								ab = "CryoFreeze",
								x = srcPos.X,
								y = srcPos.Y,
								zNum = srcPos.Z,
								tx = p.worldPos.X,
								ty = p.worldPos.Y,
								tz = p.worldPos.Z,
								zModel = zombie.model,
							})
							helpers.QueueCombatVFX(
								state,
								"H",
								p.worldPos,
								Color3.fromRGB(98, 224, 255),
								nil,
								{ e = "Gel" }
							)
						end
						break
					end
				end
			end
		end
	end

	-- 9. ZombieRoller : slalome vers une ligne adjacente débloquée moins défendue (freiné si Gel hors Antigivre)
	if
		zombie.canLaneSwitch
		and not zombie.isTreasure
		and ((tonumber(zombie.slowTimer) or 0) <= 0 or zombie.immuneSlow == true)
	then
		zombie.laneSwitchTimer = (tonumber(zombie.laneSwitchTimer) or 0) + dt
		if zombie.laneSwitchTimer >= (tonumber(zombie.laneSwitchInterval) or 4.5) then
			zombie.laneSwitchTimer = 0
			local breachX = tonumber(helpers.PlotBreachX) or -38
			if zombie.localX > (breachX + 14) then
				local bestRow = zombie.row
				local bestScore = 999
				for _, candRow in ipairs({ zombie.row - 1, zombie.row + 1 }) do
					local rowUnlocked = type(helpers.IsRowUnlocked) ~= "function"
						or helpers.IsRowUnlocked(state, candRow)
					if rowUnlocked and candRow >= 1 and candRow <= 5 and state.plants and state.plants[candRow] then
						local pCount = 0
						if type(state.rowPlantCount) == "table" then
							pCount = state.rowPlantCount[candRow] or 0
						else
							for c = 1, 9 do
								if state.plants[candRow][c] ~= nil then
									pCount += 1
								end
							end
						end
						if pCount < bestScore then
							bestScore = pCount
							bestRow = candRow
						end
					end
				end
				if bestRow ~= zombie.row then
					zombie.row = bestRow
					zombie.localZ = -20 + (bestRow - 0.5) * 8
					if type(helpers.QueueZombieAnimAction) == "function" then
						helpers.QueueZombieAnimAction(state, zombie.model, "ZSpecialCast")
					end
					if type(helpers.QueueCombatVFX) == "function" then
						local srcPos = (state.plot.originCFrame * CFrame.new(
							zombie.localX,
							zombie.yOffset + 1.2,
							zombie.localZ
						)).Position
						helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
							t = "ZAB",
							ab = "Skid",
							x = srcPos.X,
							y = srcPos.Y,
							zNum = srcPos.Z,
							zModel = zombie.model,
						})
					end
				end
			end
		end
	end

	-- 10. ZombieAspiCash : aspire les orbes au sol (jusqu'à stealCap)
	if
		zombie.canStealOrbs
		and state.orbs
		and (tonumber(zombie.stolenCash) or 0) < (tonumber(zombie.stealCap) or 120)
	then
		local rSq = math.pow(tonumber(zombie.stealRadius) or 18, 2)
		for oIdx = #state.orbs, 1, -1 do
			local orb = state.orbs[oIdx]
			if orb and orb.part and orb.part.Parent then
				local dx = (tonumber(orb.localX) or 0) - zombie.localX
				local dz = (tonumber(orb.localZ) or 0) - zombie.localZ
				if (dx * dx + dz * dz) <= rSq then
					zombie.stolenCash = math.min(
						tonumber(zombie.stealCap) or 120,
						(tonumber(zombie.stolenCash) or 0) + (tonumber(orb.value) or 10)
					)
					local orbPos = orb.part.Position
					orb.part:Destroy()
					table.remove(state.orbs, oIdx)
					if type(helpers.QueueCombatVFX) == "function" then
						local srcPos = (state.plot.originCFrame * CFrame.new(
							zombie.localX,
							zombie.yOffset + 2.0,
							zombie.localZ
						)).Position
						helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
							t = "ZAB",
							ab = "Vacuum",
							x = srcPos.X,
							y = srcPos.Y,
							zNum = srcPos.Z,
							tx = orbPos.X,
							ty = orbPos.Y,
							tz = orbPos.Z,
							zModel = zombie.model,
						})
					end
					if (tonumber(zombie.stolenCash) or 0) >= (tonumber(zombie.stealCap) or 120) then
						break
					end
				end
			end
		end
	end

	-- 11. ZombieTambour : aura de vitesse non cumulable sur les zombies voisins
	if zombie.hasDrumAura then
		zombie.drumTimer = (tonumber(zombie.drumTimer) or 0) + dt
		if zombie.drumTimer >= 0.45 then
			zombie.drumTimer = 0
			local now = os.clock()
			local zombies = state.zombies
			if zombies and #zombies > 1 then
				local rSq = math.pow(tonumber(zombie.speedAuraRadius) or 16, 2)
				local mult = tonumber(zombie.speedAuraMult) or 1.28
				for _, other in ipairs(zombies) do
					if other ~= zombie and (tonumber(other.hp) or 0) > 0 then
						local dx = (tonumber(other.localX) or 0) - zombie.localX
						local dz = (tonumber(other.localZ) or 0) - zombie.localZ
						if (dx * dx + dz * dz) <= rSq then
							local wasBuffed = now < (tonumber(other.drumBuffUntil) or 0)
							other.drumBuffUntil = now + 0.85
							other.drumBuffMult = math.max(tonumber(other.drumBuffMult) or 1.0, mult)
							if not wasBuffed and other.model and other.model.Parent then
								other.model:SetAttribute(
									"BuffReactTick",
									(tonumber(other.model:GetAttribute("BuffReactTick")) or 0) + 1
								)
							end
						end
					end
				end
			end
			if type(helpers.QueueCombatVFX) == "function" and now >= (tonumber(zombie.drumVfxUntil) or 0) then
				zombie.drumVfxUntil = now + 1.85
				local srcPos = (
					state.plot.originCFrame * CFrame.new(zombie.localX, zombie.yOffset + 2.0, zombie.localZ)
				).Position
				helpers.QueueCombatVFX(state, "ZAB", srcPos, nil, nil, {
					t = "ZAB",
					ab = "Hype",
					x = srcPos.X,
					y = srcPos.Y,
					zNum = srcPos.Z,
					zModel = zombie.model,
				})
			end
		end
	end

	return isLivingBoss
end

--[[
	Hook appelé après un impact sur un zombie (ex: vérifier seuil d'invocation).
]]
function ZombieAbilities.OnHit(helpers: { [string]: any }, state: any, zombie: any)
	ZombieAbilities.CheckSummon(helpers, state, zombie)
end

--[[
	Hook appelé juste avant le nettoyage d'un zombie vaincu :
	- ZombieBarilTox : flaque toxique bloquant le soin des plantes proches pendant 6 s.
	- ZombieAspiCash : restitue un jackpot (+120 %) des orbes aspirés.
]]
function ZombieAbilities.OnDeath(helpers: { [string]: any }, state: any, zombie: any)
	if not zombie or not state then
		return
	end
	if zombie.antiHealOnDeath and state.plants then
		local now = os.clock()
		local rSq = math.pow(tonumber(zombie.antiHealRadius) or 14, 2)
		local dur = tonumber(zombie.antiHealDuration) or 6.0
		for rowIdx, rowT in pairs(state.plants) do
			if
				type(rowT) == "table"
				and (type(state.rowPlantCount) ~= "table" or (state.rowPlantCount[rowIdx] or 0) > 0)
			then
				for _, p in pairs(rowT) do
					if p and (tonumber(p.hp) or 0) > 0 then
						local dx = (tonumber(p.localX) or 0) - zombie.localX
						local dz = (tonumber(p.localZ) or 0) - zombie.localZ
						if (dx * dx + dz * dz) <= rSq then
							p.antiHealUntil = math.max(tonumber(p.antiHealUntil) or 0, now + dur)
						end
					end
				end
			end
		end
		if type(helpers.QueueCombatVFX) == "function" then
			local pos = (state.plot.originCFrame * CFrame.new(zombie.localX, 1.5, zombie.localZ)).Position
			helpers.QueueCombatVFX(state, "ZAB", pos, Color3.fromRGB(154, 245, 58), nil, {
				t = "ZAB",
				ab = "ToxicSplash",
				x = pos.X,
				y = pos.Y,
				zNum = pos.Z,
				zModel = zombie.model,
			})
			helpers.QueueCombatVFX(state, "X", pos, Color3.fromRGB(154, 245, 58), nil, {
				e = "Acide",
				r = zombie.antiHealRadius or 14,
			})
		end
	end

	local stolen = tonumber(zombie.stolenCash) or 0
	if stolen > 0 and type(helpers.SpawnCashOrb) == "function" then
		local loot = math.max(15, math.round(stolen * 1.20))
		helpers.SpawnCashOrb(state, zombie.localX, zombie.localZ, loot, true, true, false)
	end
end

return ZombieAbilities
