--!strict
--[[
================================================================================
  PlantAbilities.luau
  Registre modulaire des capacités spéciales des plantes, des 8 synergies
  d'organes et du mode « Coup de Jus / Survoltage » (4 secondes).

  Ce module extrait de `CombatEngine` les comportements spécifiques :
  - Multiplicateurs de Survoltage (`fireRate ×2.2`, `damage ×1.5`, `sunYield ×2.2`)
  - Attaques signatures (`ExecuteAttack`) et passifs d'espèce (`TickPassive`, `OnHarvest`)
  - Modificateurs d'impact (`OnProjectileHit` : Pyro-Cryo, Sniper Crit, Bio-Toxique,
    Contrôle Sonique, ricochet prismatique Aimant Cristal <= 10 st / 45 %)
  - Renvoi d'épines (`OnPlantDamaged` : NoixGigaChad + Bunker Épineux 20 %)
  - Explosion finale au KO (`OnPlantDestroyed` : Chaos Brainrot 85 % / 9 st)
================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig: any = nil
do
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local mod = if sharedFolder then sharedFolder:FindFirstChild("GameConfig") else nil
	if mod and mod:IsA("ModuleScript") then
		GameConfig = (require :: any)(mod)
	end
end

local PlantAbilities = {}

-- Intervalle minimal entre deux VFX `"SYN"` d'une même plante (budget réseau <= 2 Ko/s)
local SYN_VFX_COOLDOWN_SEC = 1.4
local NEIGHBOR_OFFSETS = {
	{ -1, 0 },
	{ 1, 0 },
	{ 0, -1 },
	{ 0, 1 },
}

local function getGridDims(state: any): (number, number)
	local rows = if GameConfig
			and type(GameConfig.GRID) == "table"
			and tonumber(GameConfig.GRID.ROWS)
		then tonumber(GameConfig.GRID.ROWS) :: number
		elseif state and type(state.plants) == "table" then math.max(5, #state.plants)
		else 5
	local cols = if GameConfig
			and type(GameConfig.GRID) == "table"
			and tonumber(GameConfig.GRID.COLS)
		then tonumber(GameConfig.GRID.COLS) :: number
		else 9
	return rows, cols
end

local function hasPimentTurboNeighbor(state: any, plant: any): boolean
	if not state or not state.plants or not plant then
		return false
	end
	local rows, cols = getGridDims(state)
	for _, off in ipairs(NEIGHBOR_OFFSETS) do
		local nr = plant.row + off[1]
		local nc = plant.col + off[2]
		if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
			local rowT = state.plants[nr]
			local neighbor = if rowT then rowT[nc] else nil
			if neighbor and (tonumber(neighbor.hp) or 0) > 0 then
				local bonus = tonumber(neighbor.cfg and neighbor.cfg.auraSpeedBonus) or 0
				if neighbor.plantId == "PimentTurbo" or bonus > 0 then
					return true
				end
			end
		end
	end
	return false
end

local function getJuiceConfig(): { [string]: number }
	if GameConfig and type(GameConfig.JUICE_BOOST_CONFIG) == "table" then
		return GameConfig.JUICE_BOOST_CONFIG
	end
	return {
		durationSec = 4.0,
		fireRateMultiplier = 2.2,
		damageMultiplier = 1.5,
		sunYieldMultiplier = 2.2,
	}
end

local function canEmitSynergyVFX(plant: any, nowClock: number): boolean
	if not plant then
		return false
	end
	local untilT = tonumber(plant.synVfxCooldownUntil) or 0
	if nowClock < untilT then
		return false
	end
	plant.synVfxCooldownUntil = nowClock + SYN_VFX_COOLDOWN_SEC
	return true
end

local function emitSynergyPulse(
	helpers: { [string]: any },
	state: any,
	synId: string,
	pos: Vector3,
	targetPos: Vector3?,
	color: Color3?
)
	if type(helpers.QueueCombatVFX) ~= "function" then
		return
	end
	local synDef = if GameConfig and type(GameConfig.ORGAN_SYNERGIES) == "table"
		then GameConfig.ORGAN_SYNERGIES[synId]
		else nil
	local resolvedColor = color
		or (if synDef and typeof(synDef.color) == "Color3" then synDef.color else Color3.fromRGB(128, 245, 255))
	local extra: { [string]: any } = {
		t = "SYN",
		syn = synId,
		x = pos.X,
		y = pos.Y,
		zNum = pos.Z,
	}
	if targetPos then
		extra.tx = targetPos.X
		extra.ty = targetPos.Y
		extra.tz = targetPos.Z
	end
	helpers.QueueCombatVFX(state, "SYN", pos, resolvedColor, nil, extra)
end

--[[
	Indique si une plante est actuellement sous l'effet « Coup de Jus / Survoltage ».
]]
function PlantAbilities.IsJuiceBoostActive(plant: any, nowClock: number?): boolean
	if not plant then
		return false
	end
	local now = nowClock or os.clock()
	local untilTime = tonumber(plant.juiceBoostUntil) or 0
	return untilTime > now
end

function PlantAbilities.GetFireRateMultiplier(plant: any, nowClock: number?, state: any?): number
	local now = nowClock or os.clock()
	local mult = 1.0
	if PlantAbilities.IsJuiceBoostActive(plant, now) then
		mult *= (tonumber(getJuiceConfig().fireRateMultiplier) or 2.2)
	end
	-- Boost temporaire Ronce-Rage (+10 % cadence pendant 20 s en début de vague, non cumulable)
	if state and (tonumber(state.ronceRageUntil) or 0) > now then
		mult *= 1.10
	end
	-- Aura non cumulable de Piment Turbo (+25 % cadence sur les 4 voisins cardinaux)
	if state and hasPimentTurboNeighbor(state, plant) then
		mult *= 1.25
	end
	-- Plancher strict >= 0.25 s pour l'intervalle effectif de tir
	local baseInterval = tonumber(plant and plant.attackInterval) or 1.45
	if baseInterval > 0 and (baseInterval / mult) < 0.25 then
		mult = math.max(1.0, baseInterval / 0.25)
	end
	return mult
end

--[[
	Retourne l'aura économique de ligne (`killBonus`, `goldenChanceBonus`) fournie
	par Trèfle Stonks : strictement plafonnée à 1 aura active par ligne.
]]
function PlantAbilities.GetLaneEconomyAura(state: any, row: number): (number, number)
	if not state or not state.plants or not state.plants[row] then
		return 0, 0
	end
	for _, p in pairs(state.plants[row]) do
		if p and (tonumber(p.hp) or 0) > 0 then
			if p.plantId == "TrefleStonks" or (tonumber(p.cfg and p.cfg.laneKillBonus) or 0) > 0 then
				local kBonus = tonumber(p.cfg and p.cfg.laneKillBonus) or 6
				local gBonus = tonumber(p.cfg and p.cfg.laneGoldenChanceBonus) or 0.18
				return kBonus, gBonus
			end
		end
	end
	return 0, 0
end

--[[
	Sélectionne la cible prioritaire sur la ligne pour une plante :
	- BambouSniper vise en priorité boucliers (`shieldHp > 0` / `ZombieBouclier`)
	  et soigneurs (`ZombieInfirmier`) avant les autres zombies de sa ligne.
]]
function PlantAbilities.SelectPriorityTarget(state: any, plant: any): any?
	if not state or not state.zombies or #state.zombies == 0 or not plant then
		return nil
	end
	local isSniper = plant.plantId == "BambouSniper"
		or (
			type(plant.organs) == "table"
			and (plant.organs.Limbs == "BambouSniper" or plant.organs.Head == "BambouSniper")
		)
	local isMelee = plant.plantId == "DioneeCroqueuse" or (tonumber(plant.cfg and plant.cfg.meleeRange) or 0) > 0
	local meleeRange = if isMelee then math.max(6, tonumber(plant.cfg and plant.cfg.meleeRange) or 11) else math.huge
	local isSonic = plant.plantId == "AnanasBass" or (tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 0) > 0
	local sonicLaneRadius = if isSonic then math.max(1, tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 1) else 0
	if not isSonic and type(state.rowZombieCount) == "table" and (state.rowZombieCount[plant.row] or 0) <= 0 then
		return nil
	end

	local bestPriority: any = nil
	local bestPriorityX = math.huge
	local bestFallback: any = nil
	local bestFallbackX = math.huge

	for _, zombie in ipairs(state.zombies) do
		local laneMatch = if isSonic
			then math.abs((tonumber(zombie.row) or 0) - plant.row) <= sonicLaneRadius
			else (zombie.row == plant.row)
		local zx = tonumber(zombie.localX) or 0
		local distX = zx - (tonumber(plant.localX) or 0)
		if laneMatch and (tonumber(zombie.hp) or 0) > 0 and zx >= (plant.localX - 2) and distX <= meleeRange then
			if isSniper then
				local isHighValue = (tonumber(zombie.shieldHp) or 0) > 0
					or zombie.typeId == "ZombieBouclier"
					or zombie.typeId == "ZombieChefMetal"
					or zombie.typeId == "ZombieMiroir"
					or zombie.typeId == "ZombieInfirmier"
					or zombie.typeId == "ZombieCatapulte"
				if isHighValue and zx < bestPriorityX then
					bestPriorityX = zx
					bestPriority = zombie
				end
			end
			if zx < bestFallbackX then
				bestFallbackX = zx
				bestFallback = zombie
			end
		end
	end

	return bestPriority or bestFallback
end

function PlantAbilities.GetDamageMultiplier(plant: any, nowClock: number?): number
	local now = nowClock or os.clock()
	local mult = 1.0
	if PlantAbilities.IsJuiceBoostActive(plant, now) then
		mult *= (tonumber(getJuiceConfig().damageMultiplier) or 1.5)
	end
	-- Aura non cumulable de Dragonfruit Oméga (+15 % dégâts sur la plante juste devant col + 1)
	if plant and (tonumber(plant.omegaBuffUntil) or 0) > now then
		mult *= (1 + math.clamp(tonumber(plant.omegaBuffBonus) or 0.15, 0, 0.25))
	end
	return mult
end

function PlantAbilities.GetSunYieldMultiplier(plant: any, nowClock: number?): number
	if PlantAbilities.IsJuiceBoostActive(plant, nowClock) then
		return tonumber(getJuiceConfig().sunYieldMultiplier) or 2.2
	end
	return 1.0
end

--[[
	Exécute une salve d'attaque complète pour une plante, avec profil multi-socket
	et prise en compte du bonus de dégâts du Survoltage + synergies.
]]
function PlantAbilities.ExecuteAttack(
	helpers: { [string]: any },
	state: any,
	plant: any,
	targetZombie: any?,
	shotIndexOverride: number?
)
	if not plant or not plant.canShoot or (tonumber(plant.damage) or 0) <= 0 then
		return
	end

	local now = os.clock()
	-- 1. Dionée Croqueuse : morsure mêlée perce-armure puis mastication 4,5 s (jamais 1-shot sur Boss/MiniBoss)
	if plant.plantId == "DioneeCroqueuse" or (tonumber(plant.cfg and plant.cfg.meleeRange) or 0) > 0 then
		local meleeTarget = targetZombie or PlantAbilities.SelectPriorityTarget(state, plant)
		local range = math.max(6, tonumber(plant.cfg and plant.cfg.meleeRange) or 11)
		if
			meleeTarget
			and (tonumber(meleeTarget.hp) or 0) > 0
			and math.abs((tonumber(meleeTarget.localX) or 0) - plant.localX) <= range
		then
			local dmgMult = PlantAbilities.GetDamageMultiplier(plant, now)
			local rawDmg = math.max(1, math.round((tonumber(plant.damage) or 115) * dmgMult))
			local isBossUnit = meleeTarget.typeId == "ZombieBoss"
				or meleeTarget.typeId == "ZombieTitanChantier"
				or meleeTarget.isBoss == true
				or meleeTarget.isMiniBoss == true
			if isBossUnit then
				-- Garde-fou PLAN_05 : ne peut jamais 1-shot un Boss ou Mini-Boss
				rawDmg = math.min(rawDmg, math.max(90, math.round((tonumber(meleeTarget.maxHp) or 500) * 0.22)))
			end
			if type(helpers.QueuePlantAnimAction) == "function" then
				helpers.QueuePlantAnimAction(state, plant, "Shoot", 1)
			end
			if type(helpers.ApplyDirectZombieDamage) == "function" then
				helpers.ApplyDirectZombieDamage(
					state,
					meleeTarget,
					rawDmg,
					plant.element or "Neutre",
					true,
					plant.killBonus
				)
			end
			if type(helpers.QueueCombatVFX) == "function" then
				local zPos = (state.plot.originCFrame * CFrame.new(meleeTarget.localX, 2.2, meleeTarget.localZ)).Position
				helpers.QueueCombatVFX(state, "H", zPos, Color3.fromRGB(235, 68, 128), nil, {
					e = plant.element or "Neutre",
					sp = plant.plantId,
					d = rawDmg,
				})
			end
		end
		return
	end

	-- 2. Ananas Bass : onde sonore sur 3 lignes (repousse léger + coupe téléports VR, traverse Miroir/Fumée)
	if plant.plantId == "AnanasBass" or (tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 0) > 0 then
		local laneRadius = math.max(1, tonumber(plant.cfg and plant.cfg.sonicLaneRadius) or 1)
		local dmgMult = PlantAbilities.GetDamageMultiplier(plant, now)
		local waveDmg = math.max(1, math.round((tonumber(plant.damage) or 32) * dmgMult))
		local maxSpawnX = tonumber(helpers.PlotSpawnX) or 44
		local hitAny = false
		local totalWaveDmg = 0
		if type(helpers.QueuePlantAnimAction) == "function" then
			helpers.QueuePlantAnimAction(state, plant, "Special", 1)
		end
		for zIdx = #state.zombies, 1, -1 do
			local z = state.zombies[zIdx]
			if
				z
				and (tonumber(z.hp) or 0) > 0
				and math.abs((tonumber(z.row) or 0) - plant.row) <= laneRadius
				and (tonumber(z.localX) or 0) >= (plant.localX - 2)
				and ((tonumber(z.localX) or 0) - plant.localX) <= 32
			then
				hitAny = true
				local isBossUnit = z.typeId == "ZombieBoss"
					or z.typeId == "ZombieTitanChantier"
					or z.isBoss == true
					or z.isMiniBoss == true
				if not isBossUnit and not z.isTreasure then
					z.localX = math.min(maxSpawnX, (tonumber(z.localX) or 0) + 2.2)
				end
				-- Coupe le téléport Glitch du ZombieVRGlitch
				if (tonumber(z.glitchInterval) or 0) > 0 then
					z.glitchTimer = -2.5
					z.glitchDisruptedUntil = now + 4.0
				end
				if type(helpers.ApplyDirectZombieDamage) == "function" then
					totalWaveDmg += helpers.ApplyDirectZombieDamage(
						state,
						z,
						waveDmg,
						plant.element or "Neutre",
						false,
						plant.killBonus
					)
				end
			end
		end
		if hitAny and type(helpers.QueueCombatVFX) == "function" then
			local pos = plant.worldPos
				or (state.plot.originCFrame * CFrame.new(plant.localX, 2.2, plant.localZ)).Position
			helpers.QueueCombatVFX(state, "PAB", pos + Vector3.new(4, 0, 0), Color3.fromRGB(78, 234, 255), nil, {
				ab = "SonicWave",
				e = "Neutre",
				sp = plant.plantId,
				r = 10,
				d = math.round(totalWaveDmg),
			})
		end
		return
	end

	-- 3. Maïs Popcorn : 1 tir sur 4 déclenche une détonation étourdissante avec immunité >= 3 s
	if plant.plantId == "MaisPopcorn" or (tonumber(plant.cfg and plant.cfg.stunEveryNShots) or 0) > 0 then
		plant.popcornShotCount = (tonumber(plant.popcornShotCount) or 0) + 1
		local everyN = math.max(2, math.floor(tonumber(plant.cfg and plant.cfg.stunEveryNShots) or 4))
		plant.nextShotPopcornStun = (plant.popcornShotCount % everyN) == 0
	else
		plant.nextShotPopcornStun = false
	end

	local totalShots = math.max(1, math.floor(tonumber(plant.shotsPerVolley) or 1))
	local volleyDelay = math.max(0.05, tonumber(plant.volleyDelay) or 0.16)
	local startShot = shotIndexOverride or 1
	local endShot = if shotIndexOverride then shotIndexOverride else totalShots

	for shotIndex = startShot, endShot do
		if shotIndex == startShot then
			helpers.FireProjectile(state, plant, 0, shotIndex)
		else
			local delaySec = (shotIndex - startShot) * volleyDelay
			local capturedIndex = shotIndex
			task.delay(delaySec, function()
				if
					not state.gameOver
					and state.owner
					and state.owner.Parent
					and state.plants
					and state.plants[plant.row]
					and state.plants[plant.row][plant.col] == plant
				then
					helpers.FireProjectile(state, plant, 0, capturedIndex)
				end
			end)
		end
	end
end

--[[
	Tick passif d'une plante :
	- Bio-Toxique : soigne les plantes alliées adjacentes (+8 PV toutes les 3,5 s).
	- Maintien visuel de l'attribut `IsJuiceBoosted` sur le modèle 3D.
]]
function PlantAbilities.TickPassive(
	helpers: { [string]: any },
	state: any,
	plant: any,
	dt: number,
	nowClock: number,
	_weatherMod: any?
)
	if not plant then
		return
	end

	local boosted = PlantAbilities.IsJuiceBoostActive(plant, nowClock)
	if plant.isJuiceBoostAttr ~= boosted then
		plant.isJuiceBoostAttr = boosted
		if plant.model and plant.model.Parent then
			plant.model:SetAttribute("IsJuiceBoosted", boosted)
		end
	end

	-- Capacité active d'AloeDocteur : soin borné (15-25 PV / 4 s) sur les 4 voisins cardinaux
	local aloeAmt = tonumber(plant.cfg and plant.cfg.healAmount) or 0
	local aloeInterval = tonumber(plant.cfg and plant.cfg.healInterval) or 0
	if (plant.plantId == "AloeDocteur" or aloeAmt > 0) and aloeInterval > 0 and state.waveActive then
		local clampedHeal = math.clamp(if aloeAmt > 0 then aloeAmt else 20, 15, 25)
		local timer = (tonumber(plant.aloeHealTimer) or 0) + dt
		if timer >= aloeInterval then
			timer = 0
			local rows, cols = getGridDims(state)
			local healedCount = 0
			for _, off in ipairs(NEIGHBOR_OFFSETS) do
				local nr = plant.row + off[1]
				local nc = plant.col + off[2]
				if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
					local rowT = state.plants[nr]
					local ally = if rowT then rowT[nc] else nil
					if
						ally
						and ally.hp > 0
						and ally.hp < ally.maxHp
						and (tonumber(ally.antiHealUntil) or 0) <= nowClock
					then
						ally.hp = math.min(ally.maxHp, ally.hp + clampedHeal)
						if type(helpers.UpdatePlantHpVisuals) == "function" then
							helpers.UpdatePlantHpVisuals(ally)
						end
						if type(helpers.QueuePlantAnimAction) == "function" then
							helpers.QueuePlantAnimAction(state, ally, "Heal", 1)
						end
						healedCount += 1
					end
				end
			end
			if healedCount > 0 then
				if type(helpers.QueuePlantAnimAction) == "function" then
					helpers.QueuePlantAnimAction(state, plant, "Special", 1)
				end
				if plant.worldPos then
					emitSynergyPulse(
						helpers,
						state,
						"AloeHeal",
						plant.worldPos + Vector3.new(0, 2.2, 0),
						nil,
						Color3.fromRGB(95, 227, 161)
					)
				end
			end
		end
		plant.aloeHealTimer = timer
	end

	-- 2. Oignon Pleureur : sanglot repoussant les zombies proches sur sa ligne (CD 5,5 s, Boss immunisés)
	local kbCd = tonumber(plant.cfg and plant.cfg.knockbackCd) or 0
	if (plant.plantId == "OignonPleureur" or kbCd > 0) and state.waveActive then
		local cd = math.max(4.5, if kbCd > 0 then kbCd else 5.5)
		local timer = (tonumber(plant.knockbackTimer) or 0) + dt
		if timer >= cd then
			local zombies = state.zombies
			local hasRowZombies = zombies ~= nil
				and #zombies > 0
				and (type(state.rowZombieCount) ~= "table" or (state.rowZombieCount[plant.row] or 0) > 0)
			if not hasRowZombies then
				timer = math.max(0, cd - 0.15)
			else
				local maxSpawnX = tonumber(helpers.PlotSpawnX) or 44
				local pushStuds = tonumber(plant.cfg and plant.cfg.knockbackStuds) or 5.0
				local pushedAny = false
				for _, z in ipairs(zombies) do
					local isBossUnit = z.typeId == "ZombieBoss"
						or z.typeId == "ZombieTitanChantier"
						or z.isBoss == true
						or z.isMiniBoss == true
					if
						z.row == plant.row
						and (tonumber(z.hp) or 0) > 0
						and not isBossUnit
						and not z.isTreasure
						and (tonumber(z.localX) or 0) >= (plant.localX - 1)
						and ((tonumber(z.localX) or 0) - plant.localX) <= 15
					then
						z.localX = math.min(maxSpawnX, (tonumber(z.localX) or 0) + pushStuds)
						pushedAny = true
					end
				end
				if pushedAny then
					timer = 0
					if type(helpers.QueuePlantAnimAction) == "function" then
						helpers.QueuePlantAnimAction(state, plant, "Special", 1)
					end
					if type(helpers.QueueCombatVFX) == "function" and plant.worldPos then
						helpers.QueueCombatVFX(
							state,
							"PAB",
							plant.worldPos + Vector3.new(3, 1.5, 0),
							Color3.fromRGB(228, 174, 245),
							nil,
							{
								ab = "TearWave",
								e = "Neutre",
								sp = plant.plantId,
								r = 6,
							}
						)
					end
				else
					timer = math.max(0, cd - 0.15)
				end
			end
		end
		plant.knockbackTimer = timer
	end

	-- 3. Citrouille Bunker : bouclier protecteur sur la plante juste derrière (col - 1, CD 13,5 s)
	local rearShieldHp = tonumber(plant.cfg and plant.cfg.rearShieldHp) or 0
	if (plant.plantId == "CitrouilleBunker" or rearShieldHp > 0) and state.waveActive then
		local cd = math.max(10, tonumber(plant.cfg and plant.cfg.rearShieldCd) or 13.5)
		local timer = (tonumber(plant.bunkerShieldTimer) or cd) + dt
		if timer >= cd then
			local rowT = state.plants and state.plants[plant.row]
			local rearPlant = if rowT and plant.col > 1 then rowT[plant.col - 1] else nil
			if rearPlant and (tonumber(rearPlant.hp) or 0) > 0 then
				local targetCap = if rearShieldHp > 0 then rearShieldHp else 140
				if (tonumber(rearPlant.bunkerShieldHp) or 0) < targetCap then
					rearPlant.bunkerShieldHp = targetCap
					if rearPlant.model and rearPlant.model.Parent then
						rearPlant.model:SetAttribute("BunkerShieldHp", targetCap)
					end
					timer = 0
					if type(helpers.QueuePlantAnimAction) == "function" then
						helpers.QueuePlantAnimAction(state, plant, "Special", 1)
					end
					if plant.worldPos and rearPlant.worldPos then
						emitSynergyPulse(
							helpers,
							state,
							"BunkerEpineux",
							plant.worldPos + Vector3.new(0, 2.0, 0),
							rearPlant.worldPos + Vector3.new(0, 2.0, 0),
							Color3.fromRGB(246, 134, 42)
						)
					end
				else
					timer = math.max(0, cd - 0.15)
				end
			else
				timer = math.max(0, cd - 0.15)
			end
		end
		plant.bunkerShieldTimer = timer
	end

	-- 4. Orchidée Aimant : arrache bouclier frontal, marmite métal et miroir des zombies proches (CD 7,5 s)
	local stripCd = tonumber(plant.cfg and plant.cfg.stripCd) or 0
	if (plant.plantId == "OrchideeAimant" or stripCd > 0) and state.waveActive then
		local cd = math.max(6.0, if stripCd > 0 then stripCd else 7.5)
		local timer = (tonumber(plant.magnetStripTimer) or cd * 0.5) + dt
		if timer >= cd then
			local zombies = state.zombies
			if not zombies or #zombies == 0 then
				timer = math.max(0, cd - 0.15)
			else
				local bestTarget: any = nil
				local bestDistSq = 34 * 34
				for _, z in ipairs(zombies) do
					if (tonumber(z.hp) or 0) > 0 then
						local hasMetalOrShield = (tonumber(z.shieldHp) or 0) > 0
							or z.potArmorActive == true
							or z.mirrorActive == true
							or ((z.typeId == "ZombieCone" or z.typeId == "ZombieConeTriple") and z.coneStripped ~= true)
						if hasMetalOrShield then
							local dx = (tonumber(z.localX) or 0) - plant.localX
							local dz = (tonumber(z.localZ) or 0) - plant.localZ
							local dSq = dx * dx + dz * dz
							if dSq <= bestDistSq then
								bestDistSq = dSq
								bestTarget = z
							end
						end
					end
				end
				if bestTarget then
					timer = 0
					bestTarget.shieldHp = math.max(0, (tonumber(bestTarget.shieldHp) or 0) - 140)
					bestTarget.potArmorActive = false
					bestTarget.mirrorActive = false
					bestTarget.mirrorReflectsLeft = 0
					local wasConeZombie = bestTarget.typeId == "ZombieCone" or bestTarget.typeId == "ZombieConeTriple"
					if wasConeZombie then
						bestTarget.coneStripped = true
					end
					if bestTarget.model and bestTarget.model.Parent then
						bestTarget.model:SetAttribute("ShieldHp", math.round(bestTarget.shieldHp))
						local shieldPart = bestTarget.model:FindFirstChild("FrontShield")
						if shieldPart then
							shieldPart:Destroy()
						end
						for _, eqName in ipairs({ "Equip_PotHat", "Equip_MirrorShield" }) do
							local eq = bestTarget.model:FindFirstChild(eqName, true)
							if eq then
								eq:Destroy()
							end
						end
						if wasConeZombie then
							for _, coneName in ipairs({ "Cone", "Cone_1", "Cone_2", "Cone_3" }) do
								local conePart = bestTarget.model:FindFirstChild(coneName, true)
								if conePart then
									conePart:Destroy()
								end
							end
						end
					end
					if type(helpers.ApplyDirectZombieDamage) == "function" then
						helpers.ApplyDirectZombieDamage(state, bestTarget, 22, "Neutre", true, plant.killBonus)
					end
					if type(helpers.QueuePlantAnimAction) == "function" then
						helpers.QueuePlantAnimAction(state, plant, "Special", 1)
					end
					if plant.worldPos then
						local dstPos = (state.plot.originCFrame * CFrame.new(bestTarget.localX, 2.5, bestTarget.localZ)).Position
						emitSynergyPulse(
							helpers,
							state,
							"AimantCristal",
							plant.worldPos + Vector3.new(0, 2.4, 0),
							dstPos,
							Color3.fromRGB(238, 72, 178)
						)
					end
				else
					timer = math.max(0, cd - 0.15)
				end
			end
		end
		plant.magnetStripTimer = timer
	end

	-- 5. Banane Glissade : maintient max 1 flaque glissante sur la case devant elle (col + 1, CD 6 s)
	local slipCd = tonumber(plant.cfg and plant.cfg.slipCooldown) or 0
	if (plant.plantId == "BananeGlissade" or slipCd > 0) and state.waveActive then
		local cd = math.max(5.0, if slipCd > 0 then slipCd else 6.0)
		if not plant.hasSlipPuddle then
			local timer = (tonumber(plant.slipTimer) or cd) + dt
			if timer >= cd then
				plant.hasSlipPuddle = true
				plant.slipLocalX = plant.localX + 8
				plant.slipTimer = 0
				if type(helpers.QueuePlantAnimAction) == "function" then
					helpers.QueuePlantAnimAction(state, plant, "Special", 1)
				end
				if type(helpers.QueueCombatVFX) == "function" then
					local originPos = (state.plot.originCFrame * CFrame.new(plant.slipLocalX, 1.2, plant.localZ)).Position
					helpers.QueueCombatVFX(state, "PAB", originPos, Color3.fromRGB(255, 228, 77), nil, {
						ab = "BananaPuddle",
						sp = plant.plantId,
						tx = originPos.X,
						ty = originPos.Y,
						tz = originPos.Z,
					})
				end
			else
				plant.slipTimer = timer
			end
		end
		if plant.hasSlipPuddle then
			local zombies = state.zombies
			local hasRowZombies = zombies ~= nil
				and #zombies > 0
				and (type(state.rowZombieCount) ~= "table" or (state.rowZombieCount[plant.row] or 0) > 0)
			if hasRowZombies and nowClock >= (tonumber(plant.slipCheckAfter) or 0) then
				local slipX = tonumber(plant.slipLocalX) or (plant.localX + 8)
				local pushStuds = tonumber(plant.cfg and plant.cfg.slipPushStuds) or 4.0
				local maxSpawnX = tonumber(helpers.PlotSpawnX) or 44
				local triggeredSlip = false
				for _, z in ipairs(zombies) do
					if
						z.row == plant.row
						and (tonumber(z.hp) or 0) > 0
						and not z.isTreasure
						and math.abs((tonumber(z.localX) or 0) - slipX) <= 3.6
					then
						plant.hasSlipPuddle = false
						triggeredSlip = true
						local isBossUnit = z.typeId == "ZombieBoss"
							or z.typeId == "ZombieTitanChantier"
							or z.isBoss == true
							or z.isMiniBoss == true
						if not isBossUnit then
							z.localX = math.min(maxSpawnX, (tonumber(z.localX) or 0) + pushStuds)
						end
						if not z.immuneSlow then
							z.slowTimer = math.max(tonumber(z.slowTimer) or 0, 2.5)
							z.slowFactor = math.min(tonumber(z.slowFactor) or 1.0, 0.45)
						end
						-- Interrompt la charge Bélier et le saut à la perche Parkour
						z.isRamming = false
						z.ramTimer = 0
						if z.isVaulting then
							z.isVaulting = false
							z.vaultTimer = 0
							z.hasVaulted = true
							z.yOffset = z.vaultStartY or 0
						end
						if type(helpers.QueueCombatVFX) == "function" then
							local slipPos = (state.plot.originCFrame * CFrame.new(slipX, 1.5, plant.localZ)).Position
							helpers.QueueCombatVFX(state, "J", slipPos, Color3.fromRGB(255, 224, 62))
						end
						break
					end
				end
				if not triggeredSlip then
					plant.slipCheckAfter = nowClock + 0.12
				end
			end
		end
	end

	-- 6. Dragonfruit Oméga : booste de +15 % les dégâts de la plante juste devant (col + 1, non cumulable)
	local frontBuff = tonumber(plant.cfg and plant.cfg.frontBuffDamageBonus) or 0
	if (plant.plantId == "DragonfruitOmega" or frontBuff > 0) and state.plants then
		local rowT = state.plants[plant.row]
		local frontPlant = if rowT and plant.col < 9 then rowT[plant.col + 1] else nil
		if frontPlant and (tonumber(frontPlant.hp) or 0) > 0 then
			frontPlant.omegaBuffUntil = nowClock + 0.65
			frontPlant.omegaBuffBonus = if frontBuff > 0 then frontBuff else 0.15
		end
	end

	local synMods = plant.synergyModifiers
	if type(synMods) ~= "table" then
		return
	end

	-- Synergie Bio-Toxique : impulsion de soin sur les plantes voisines blessées
	local healAmt = tonumber(synMods.adjacentHealAmount) or 0
	local healInterval = tonumber(synMods.adjacentHealInterval) or 0
	if healAmt > 0 and healInterval > 0 and state.waveActive then
		local timer = (tonumber(plant.bioHealTimer) or 0) + dt
		if timer >= healInterval then
			timer = 0
			local rows, cols = getGridDims(state)
			local healedAny = false
			for _, off in ipairs(NEIGHBOR_OFFSETS) do
				local nr = plant.row + off[1]
				local nc = plant.col + off[2]
				if nr >= 1 and nr <= rows and nc >= 1 and nc <= cols then
					local rowT = state.plants[nr]
					local ally = if rowT then rowT[nc] else nil
					if
						ally
						and ally.hp > 0
						and ally.hp < ally.maxHp
						and (tonumber(ally.antiHealUntil) or 0) <= nowClock
					then
						ally.hp = math.min(ally.maxHp, ally.hp + healAmt)
						if type(helpers.UpdatePlantHpVisuals) == "function" then
							helpers.UpdatePlantHpVisuals(ally)
						end
						if type(helpers.QueuePlantAnimAction) == "function" then
							helpers.QueuePlantAnimAction(state, ally, "Heal", 1)
						end
						healedAny = true
					end
				end
			end
			if healedAny and plant.worldPos and canEmitSynergyVFX(plant, nowClock) then
				emitSynergyPulse(helpers, state, "BioToxique", plant.worldPos + Vector3.new(0, 2.2, 0), nil, nil)
			end
		end
		plant.bioHealTimer = timer
	end
end

--[[
	Calcule le rendement final d'une récolte (Tournesol / Éco-Jackpot / Coup de Jus).
	Retourne `(montantFinal, bonusOrbDeclenche)`.
]]
function PlantAbilities.OnHarvest(
	helpers: { [string]: any },
	state: any,
	plant: any,
	baseAmount: number,
	nowClock: number
): (number, boolean)
	local amount = math.max(0, baseAmount)
	local sunMult = PlantAbilities.GetSunYieldMultiplier(plant, nowClock)
	if sunMult > 1 then
		amount = math.round(amount * sunMult)
	end

	local bonusOrb = false
	local synMods = plant and plant.synergyModifiers
	if type(synMods) == "table" then
		local orbChance = tonumber(synMods.bonusOrbChance) or 0
		if orbChance > 0 and math.random() < orbChance then
			bonusOrb = true
			if plant.worldPos and canEmitSynergyVFX(plant, nowClock) then
				emitSynergyPulse(helpers, state, "EcoJackpot", plant.worldPos + Vector3.new(0, 2.5, 0), nil, nil)
			end
		end
	end

	return math.max(1, amount), bonusOrb
end

--[[
	Applique les modificateurs de synergies à l'impact d'un projectile :
	- Pyro-Cryo (+18 % vs bouclier / armure)
	- Sniper Crit (20 % crit ×1.6 + perce-armure)
	- Bio-Toxique (+15 % durée DoT)
	- Contrôle Sonique (+25 % puissance/durée slow + recul)
	- Aimant Cristal (ricochet prismatique <= 10 st pour 45 % dégâts + VFX `"SYN"`)
]]
function PlantAbilities.OnProjectileHit(
	helpers: { [string]: any },
	state: any,
	proj: any,
	hitZombie: any,
	rawDamage: number,
	isArmorPiercing: boolean,
	_weatherMod: any?
): (number, boolean, boolean)
	local finalRaw = rawDamage
	local armorPierce = isArmorPiercing
	local isCrit = false
	local now = os.clock()

	-- Mécaniques signatures Lot 2 & Lot 3 sur impact projectile :
	-- 1) Maïs Popcorn : 1 tir sur 4 étourdit les zombies proches (immunité 3,2 s)
	if proj.isPopcornStun and hitZombie and state.zombies then
		local stunDur = math.max(0.8, tonumber(proj.stunDuration) or 1.5)
		local immunitySec = math.max(3.0, tonumber(proj.stunImmunitySec) or 3.2)
		local rSq = math.pow(math.max(3.0, tonumber(proj.splashRadius) or 4.5), 2)
		for _, z in ipairs(state.zombies) do
			local isBossUnit = z.typeId == "ZombieBoss"
				or z.typeId == "ZombieTitanChantier"
				or z.isBoss == true
				or z.isMiniBoss == true
			if not isBossUnit and (tonumber(z.hp) or 0) > 0 then
				local dx = (tonumber(z.localX) or 0) - (tonumber(hitZombie.localX) or 0)
				local dz = (tonumber(z.localZ) or 0) - (tonumber(hitZombie.localZ) or 0)
				if (dx * dx + dz * dz) <= rSq and now >= (tonumber(z.stunImmuneUntil) or 0) then
					z.stunTimer = math.max(tonumber(z.stunTimer) or 0, stunDur)
					z.stunImmuneUntil = now + immunitySec
				end
			end
		end
	end

	-- 2) Lotus Cristal : zone Gel amplifiant les dégâts de +20 % (non cumulable)
	if (proj.species == "LotusCristal" or (tonumber(proj.gelZoneAmplify) or 0) > 0) and hitZombie and state.zombies then
		local rSq = 8 * 8
		for _, z in ipairs(state.zombies) do
			if (tonumber(z.hp) or 0) > 0 then
				local dx = (tonumber(z.localX) or 0) - (tonumber(hitZombie.localX) or 0)
				local dz = (tonumber(z.localZ) or 0) - (tonumber(hitZombie.localZ) or 0)
				if (dx * dx + dz * dz) <= rSq then
					z.gelAmplifyUntil = now + 3.5
					if not z.immuneSlow then
						z.slowTimer = math.max(tonumber(z.slowTimer) or 0, tonumber(proj.slowDuration) or 3.0)
						z.slowFactor = math.min(tonumber(z.slowFactor) or 1.0, tonumber(proj.slowFactor) or 0.52)
					end
				end
			end
		end
	end

	-- 3) Rafflésia Toxique : souffle Anti-Soin (4 s) sur cible + éclaboussure
	if
		(proj.species == "RafflesiaToxique" or (tonumber(proj.antiHealDuration) or 0) > 0)
		and hitZombie
		and state.zombies
	then
		local antiDur = math.max(3.5, tonumber(proj.antiHealDuration) or 4.0)
		local rSq = math.pow(math.max(4.0, tonumber(proj.splashRadius) or 7.5), 2)
		for _, z in ipairs(state.zombies) do
			if (tonumber(z.hp) or 0) > 0 then
				local dx = (tonumber(z.localX) or 0) - (tonumber(hitZombie.localX) or 0)
				local dz = (tonumber(z.localZ) or 0) - (tonumber(hitZombie.localZ) or 0)
				if (dx * dx + dz * dz) <= rSq then
					z.antiHealUntil = math.max(tonumber(z.antiHealUntil) or 0, now + antiDur)
				end
			end
		end
	end

	local synMods = proj.synergyModifiers
	if type(synMods) ~= "table" then
		return finalRaw, armorPierce, isCrit
	end

	local hitPos = if proj.part then proj.part.Position else Vector3.zero

	-- 1. Sniper Crit : perce-armure + 20 % critique ×1.6
	if synMods.armorPierce == true then
		armorPierce = true
	end
	local critChance = tonumber(synMods.critChance) or 0
	if critChance > 0 and math.random() < critChance then
		local critMult = tonumber(synMods.critDamageMult) or 1.60
		finalRaw *= critMult
		isCrit = true
		if proj.part then
			emitSynergyPulse(helpers, state, "SniperCrit", hitPos, nil, nil)
		end
	end

	-- 2. Pyro-Cryo : +18 % contre bouclier ou zombie blindé (Carapace / ChefMétal)
	local shieldMult = tonumber(synMods.shieldDamageMult) or 1.0
	if shieldMult > 1 and hitZombie then
		local hasShieldOrArmor = (tonumber(hitZombie.shieldHp) or 0) > 0
			or (tonumber(hitZombie.armorMultiplier) or 1) < 0.99
			or hitZombie.potArmorActive == true
			or hitZombie.typeId == "ZombieBouclier"
		if hasShieldOrArmor then
			finalRaw *= shieldMult
			if proj.part then
				emitSynergyPulse(helpers, state, "PyroCryo", hitPos, nil, nil)
			end
		end
	end

	-- 3. Contrôle Sonique : recul léger sur le zombie touché
	local kbStuds = tonumber(synMods.knockbackStuds) or 0
	if kbStuds > 0 and hitZombie and not hitZombie.isTreasure and hitZombie.typeId ~= "ZombieBoss" then
		local maxSpawnX = tonumber(helpers.PlotSpawnX) or 64
		hitZombie.localX = math.min(maxSpawnX, (tonumber(hitZombie.localX) or 0) + kbStuds)
		if proj.part and math.random() < 0.35 then
			emitSynergyPulse(helpers, state, "ControleSonique", hitPos, nil, nil)
		end
	end

	-- 4. Aimant Cristal : ricochet prismatique sur 1 zombie adjacent <= 10 studs (45 % dégâts)
	local ricochetRange = tonumber(synMods.ricochetRange) or 0
	local ricochetRatio = tonumber(synMods.ricochetDamageRatio) or 0
	if ricochetRange > 0 and ricochetRatio > 0 and hitZombie and state.zombies then
		local bestTarget: any = nil
		local bestDistSq = ricochetRange * ricochetRange
		for _, cand in ipairs(state.zombies) do
			if cand ~= hitZombie and (tonumber(cand.hp) or 0) > 0 then
				local dx = (tonumber(cand.localX) or 0) - (tonumber(hitZombie.localX) or 0)
				local dz = (tonumber(cand.localZ) or 0) - (tonumber(hitZombie.localZ) or 0)
				local dSq = dx * dx + dz * dz
				if dSq <= bestDistSq then
					bestDistSq = dSq
					bestTarget = cand
				end
			end
		end
		if bestTarget then
			local ricochetRaw = math.max(1, math.round(finalRaw * ricochetRatio))
			if type(helpers.ApplyDirectZombieDamage) == "function" then
				helpers.ApplyDirectZombieDamage(
					state,
					bestTarget,
					ricochetRaw,
					proj.element,
					armorPierce,
					proj.killBonus
				)
			end
			local originWorld = (state.plot.originCFrame * CFrame.new(hitZombie.localX, 2.2, hitZombie.localZ)).Position
			local targetWorld = (state.plot.originCFrame * CFrame.new(bestTarget.localX, 2.2, bestTarget.localZ)).Position
			emitSynergyPulse(helpers, state, "AimantCristal", originWorld, targetWorld, Color3.fromRGB(128, 245, 255))
		end
	end

	-- Éviter l'avertissement de variable inutilisée tout en gardant `now` prêt pour extensions
	if now < 0 then
		return finalRaw, armorPierce, isCrit
	end

	return finalRaw, armorPierce, isCrit
end

--[[
	Retourne le multiplicateur de durée DoT (Bio-Toxique +15 %).
]]
function PlantAbilities.GetDotDurationMultiplier(projOrPlant: any): number
	local synMods = projOrPlant and projOrPlant.synergyModifiers
	if type(synMods) == "table" and tonumber(synMods.dotDurationBonus) then
		return 1.0 + math.clamp(tonumber(synMods.dotDurationBonus) :: number, 0, 0.35)
	end
	return 1.0
end

--[[
	Calcule le renvoi de dégâts en mêlée quand un zombie mord une plante :
	- Trait `Epines` / `thornsDamage` (NoixGigaChad)
	- Synergie `BunkerEpineux` (+20 % des dégâts reçus en mêlée)
]]
function PlantAbilities.ComputeMeleeReflect(helpers: { [string]: any }, state: any, plant: any, biteDmg: number): number
	if not plant then
		return 0
	end
	local reflect = 0
	if plant.trait == "Epines" or (tonumber(plant.thornsDamage) or 0) > 0 then
		local baseThorns = tonumber(plant.thornsDamage) or 0
		reflect += if baseThorns > 0 then baseThorns else math.max(8, math.round(biteDmg * 0.65))
	end

	local synMods = plant.synergyModifiers
	if type(synMods) == "table" then
		local ratio = tonumber(synMods.meleeReflectRatio) or 0
		if ratio > 0 then
			reflect += math.max(2, math.round(biteDmg * ratio))
			if plant.worldPos and canEmitSynergyVFX(plant, os.clock()) then
				emitSynergyPulse(helpers, state, "BunkerEpineux", plant.worldPos + Vector3.new(0, 2.0, 0), nil, nil)
			end
		end
	end

	return reflect
end

--[[
	Déclenché à la destruction d'une plante par les zombies :
	- Synergie `ChaosBrainrot` : explosion finale (85 % dégâts dans un rayon de 9 st).
]]
function PlantAbilities.OnPlantDestroyed(helpers: { [string]: any }, state: any, plant: any, _weatherMod: any?)
	if not plant or type(plant.synergyModifiers) ~= "table" then
		return
	end
	local synMods = plant.synergyModifiers
	local ratio = tonumber(synMods.deathBlastDamageRatio) or 0
	local radius = tonumber(synMods.deathBlastRadius) or 0
	if ratio <= 0 or radius <= 0 or not state or not state.zombies then
		return
	end

	local baseBlast = math.max(tonumber(plant.damage) or 0, math.round((tonumber(plant.maxHp) or 100) * 0.35), 35)
	local rawDmg = math.max(10, math.round(baseBlast * ratio))
	local rSq = radius * radius
	local totalDealt = 0

	for zIdx = #state.zombies, 1, -1 do
		local zombie = state.zombies[zIdx]
		if zombie and (tonumber(zombie.hp) or 0) > 0 then
			local dx = (tonumber(zombie.localX) or 0) - (tonumber(plant.localX) or 0)
			local dz = (tonumber(zombie.localZ) or 0) - (tonumber(plant.localZ) or 0)
			if (dx * dx + dz * dz) <= rSq and type(helpers.ApplyDirectZombieDamage) == "function" then
				local dealt =
					helpers.ApplyDirectZombieDamage(state, zombie, rawDmg, plant.element or "Brainrot", false, 0)
				totalDealt += dealt
			end
		end
	end

	local centerPos = plant.worldPos or (state.plot.originCFrame * CFrame.new(plant.localX, 2.0, plant.localZ)).Position
	if type(helpers.QueueCombatVFX) == "function" then
		helpers.QueueCombatVFX(state, "X", centerPos, Color3.fromRGB(224, 114, 255), nil, {
			e = "Brainrot",
			sp = plant.plantId,
			r = radius,
			d = math.round(totalDealt),
		})
	end
	emitSynergyPulse(helpers, state, "ChaosBrainrot", centerPos, nil, Color3.fromRGB(224, 114, 255))
end

return PlantAbilities
