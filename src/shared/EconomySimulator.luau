--!strict
-- Simulateur et audit économique hors-jeu (Étape 6 : validation ROI, courbe 10 min et pacing combat)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = (require :: any)(Shared:WaitForChild("GameConfig"))
local GeneticsSystem = (require :: any)(Shared:WaitForChild("GeneticsSystem"))

export type MilestoneRecord = {
	name: string,
	timeSec: number,
	wave: number,
	cashAfter: number,
}

export type WaveSimSnapshot = {
	wave: number,
	startTime: number,
	endTime: number,
	durationSec: number,
	zombieRewardTotal: number,
	clearBonus: number,
	farmIncome: number,
	cashEnd: number,
	farmsPlaced: number,
	shootersPlaced: number,
}

local EconomySimulator = {}

local function formatNum(n: number): string
	if n == math.huge then
		return "INF"
	end
	return string.format("%.1f", n)
end

function EconomySimulator.AuditPlantMetrics(): ({ any }, { string })
	local failures: { string } = {}
	local metricsList: { any } = {}
	local byId: { [string]: any } = {}

	for _, plantId in ipairs(GameConfig.PLANT_ORDER) do
		local m = GameConfig.GetPlantEconomyMetrics(plantId)
		if m then
			table.insert(metricsList, m)
			byId[plantId] = m
		else
			table.insert(failures, "Métriques manquantes pour la plante: " .. tostring(plantId))
		end
	end

	local sunflower = byId.TournesolSkibidi
	local pisto = byId.PistoSigma
	if not sunflower or not pisto then
		table.insert(failures, "Plantes de départ TournesolSkibidi / PistoSigma introuvables")
	else
		if sunflower.roiSeconds < 20 or sunflower.roiSeconds > 38 then
			table.insert(
				failures,
				string.format("TournesolSkibidi ROI hors cible [20s..38s]: %.2fs", sunflower.roiSeconds)
			)
		end
		if sunflower.incomePerSec < pisto.incomePerSec * 2.5 then
			table.insert(
				failures,
				string.format(
					"Rendement TournesolSkibidi trop proche des tireurs: %.2f vs %.2f $/s",
					sunflower.incomePerSec,
					pisto.incomePerSec
				)
			)
		end
	end

	local avgWeed = GameConfig.GetAverageWeedReward()
	if avgWeed < 6 or avgWeed > 12 then
		table.insert(failures, string.format("Récompense moyenne mauvaise herbe hors [6..12]: %.2f $", avgWeed))
	end

	-- Vérification du taux moyen de Pièces d'Organes ⚙️ en WeedZone (incluant le seuil pity)
	local totalWeedWeight = 0
	local weightedOrganChance = 0
	local weightedBonusTwo = 0
	for _, cfg in pairs(GameConfig.WEED_TYPES or {}) do
		local w = math.max(0, tonumber(cfg.weight) or 0)
		local p = math.clamp(tonumber(cfg.organPartChance) or 0, 0, 1)
		local b2 = math.clamp(tonumber(cfg.bonusTwoPartsChance) or 0, 0, 1)
		totalWeedWeight += w
		weightedOrganChance += w * p
		weightedBonusTwo += w * p * b2
	end
	local baseOrganProb = if totalWeedWeight > 0 then weightedOrganChance / totalWeedWeight else 0
	local extraTwoProb = if totalWeedWeight > 0 then weightedBonusTwo / totalWeedWeight else 0
	local pityPulls = math.max(1, math.floor(tonumber(GameConfig.WEED_ORGAN_PITY_PULLS) or 6))
	local expectedCycleLen = if baseOrganProb > 0
		then (1 - math.pow(1 - baseOrganProb, pityPulls)) / baseOrganProb
		else pityPulls
	local avgOrganPerWeed = (1 / expectedCycleLen) + extraTwoProb
	if avgOrganPerWeed < 0.18 then
		table.insert(
			failures,
			string.format("Taux moyen de drop ⚙️ en WeedZone trop faible: %.3f (< 0.18)", avgOrganPerWeed)
		)
	end

	-- Vérification anti court-circuit des prix Boutique (Élite >= 600 $, Mythique >= 1200 $)
	if type(GameConfig.GenerateRotatingShopOffers) == "function" then
		local offers = GameConfig.GenerateRotatingShopOffers(1)
		local elitePrice: number? = nil
		local mythicPrice: number? = nil
		for _, offer in ipairs(offers) do
			if offer.slotKey == "seed_elite" then
				elitePrice = tonumber(offer.price)
			elseif offer.slotKey == "seed_mythic" then
				mythicPrice = tonumber(offer.price)
			end
		end
		if not elitePrice or elitePrice < 600 then
			table.insert(
				failures,
				string.format("Prix Boutique seed_elite trop bas (< 600 $): %s", tostring(elitePrice))
			)
		end
		if not mythicPrice or mythicPrice < 1200 then
			table.insert(
				failures,
				string.format("Prix Boutique seed_mythic trop bas (< 1200 $): %s", tostring(mythicPrice))
			)
		end
	end

	local prevUnlock = -1
	for _, plantId in ipairs(GameConfig.PLANT_ORDER) do
		local plant = GameConfig.PLANTS[plantId]
		if plant then
			if plant.unlockCost < prevUnlock then
				table.insert(failures, string.format("unlockCost non croissant sur %s", plantId))
			end
			prevUnlock = plant.unlockCost
		end
	end

	local prevTierCost = -1
	for _, tierInfo in ipairs(GameConfig.PARCEL_TIERS) do
		if tierInfo.cost < prevTierCost then
			table.insert(failures, string.format("Coût palier non croissant sur tier %d", tierInfo.tier))
		end
		prevTierCost = tierInfo.cost
	end

	local econ = GameConfig.ECONOMY
	if type(econ) ~= "table" then
		table.insert(failures, "GameConfig.ECONOMY manquant")
	else
		local lvl1Cost = GeneticsSystem.GetUpgradeCost("Degats", 1)
		if lvl1Cost ~= econ.NUMERIC_UPGRADE_COSTS[1] then
			table.insert(failures, "GeneticsSystem.GetUpgradeCost(Degats, 1) désynchronisé de GameConfig.ECONOMY")
		end
		local elemCost = GeneticsSystem.GetUpgradeCost("Element", "Neutre")
		if elemCost ~= econ.ELEMENT_ROLL_COST then
			table.insert(failures, "GeneticsSystem.GetUpgradeCost(Element) désynchronisé de GameConfig.ECONOMY")
		end
	end

	return metricsList, failures
end

function EconomySimulator.AuditCombatPacing(): ({ string }, { string })
	local lines: { string } = {}
	local failures: { string } = {}

	local pisto = GameConfig.PLANTS.PistoSigma
	local cactus = GameConfig.PLANTS.CactusTungTung
	local zBasic = GameConfig.ZOMBIES.ZombieBasique
	local zCone = GameConfig.ZOMBIES.ZombieCone
	local zConeTriple = GameConfig.ZOMBIES.ZombieConeTriple
	local zBoss = GameConfig.ZOMBIES.ZombieBoss

	local pistoDps = ((pisto.damage or 25) * (pisto.shotsPerVolley or 1)) / (pisto.fireRate or 1.45)
	local cactusDps = ((cactus.damage or 22) * (cactus.shotsPerVolley or 2)) / (cactus.fireRate or 1.2)
	local pistoCarapaceDps = math.max(1, math.round((pisto.damage or 25) * 0.72))
		* (pisto.shotsPerVolley or 1)
		/ (pisto.fireRate or 1.45)
	local cactusCarapaceDps = math.max(1, math.round((cactus.damage or 22) * 0.72))
		* (cactus.shotsPerVolley or 2)
		/ (cactus.fireRate or 1.2)

	local laneLength = (GameConfig.GRID.ZOMBIE_SPAWN_X or 44) - -32 -- spawn vers colonne 1 (~76 studs)
	local basicTravel = laneLength / zBasic.speed
	local coneTravel = laneLength / zCone.speed
	local coneTripleTravel = laneLength / zConeTriple.speed

	local ttkBasic = zBasic.maxHp / pistoDps
	local wave2ConeHp = zCone.maxHp * GameConfig.GetWaveDefinition(2).hpMultiplier
	local ttkCone = wave2ConeHp / pistoDps
	local ttkConeCarapace = wave2ConeHp / pistoCarapaceDps
	local ttkConeRegen = wave2ConeHp / math.max(0.1, pistoDps - math.min(18, wave2ConeHp * 0.02))

	-- V3 : ZombieConeTriple muté (Carapace / Régénérant) contre 2× Pisto ou 1× Pisto + 1× Cactus
	local wave3ConeTripleHp = math.round(zConeTriple.maxHp * GameConfig.GetWaveDefinition(3).hpMultiplier)
	local v3CarapaceDps = pistoCarapaceDps + cactusCarapaceDps
	local v3RegenDps = math.max(0.1, (pistoDps + cactusDps) - math.min(18, wave3ConeTripleHp * 0.02))
	local ttkV3ConeTripleCarapace = wave3ConeTripleHp / v3CarapaceDps
	local ttkV3ConeTripleRegen = wave3ConeTripleHp / v3RegenDps

	-- V5 : ZombieBoss avec SurchargeBrainrot (+12% PV, +12% vitesse) + Carapace + Régénérant (plafonné à 10 PV/s)
	local wave5BossBaseHp = math.round(zBoss.maxHp * GameConfig.GetWaveDefinition(5).hpMultiplier)
	local wave5BossMutatedHp = math.round(wave5BossBaseHp * 1.12)
	local bossMutatedSpeed = zBoss.speed * 1.12
	local bossMutatedTravel = laneLength / bossMutatedSpeed
	local midDefenseDps = pistoDps * 2 + cactusDps
	local midDefenseCarapaceDps = pistoCarapaceDps * 2 + cactusCarapaceDps
	local bossRegenPerSec = math.min(10, wave5BossMutatedHp * 0.02)
	local ttkBossMutated = wave5BossMutatedHp / math.max(0.1, midDefenseCarapaceDps - bossRegenPerSec)
	local ttkBossMutatedNoCarapace = wave5BossMutatedHp / math.max(0.1, midDefenseDps - bossRegenPerSec)

	table.insert(lines, string.format("ZombieBasique V1: TTK=%.1fs (1x Pisto) vs trajet=%.1fs", ttkBasic, basicTravel))
	table.insert(lines, string.format("ZombieCone V2: TTK=%.1fs (1x Pisto) vs trajet=%.1fs", ttkCone, coneTravel))
	table.insert(
		lines,
		string.format("ZombieCone V2 (Carapace): TTK=%.1fs (1x Pisto) vs trajet=%.1fs", ttkConeCarapace, coneTravel)
	)
	table.insert(
		lines,
		string.format("ZombieCone V2 (Regenerant): TTK=%.1fs (1x Pisto) vs trajet=%.1fs", ttkConeRegen, coneTravel)
	)
	table.insert(
		lines,
		string.format(
			"ZombieConeTriple V3 (Carapace/Regen, 1x Pisto+Cactus): TTK=%.1fs/%.1fs vs trajet=%.1fs",
			ttkV3ConeTripleCarapace,
			ttkV3ConeTripleRegen,
			coneTripleTravel
		)
	)
	table.insert(
		lines,
		string.format(
			"ZombieBoss V5 (Surcharge+Carapace+Regen 10PV/s): TTK=%.1fs (sans Carapace: %.1fs) vs trajet=%.1fs",
			ttkBossMutated,
			ttkBossMutatedNoCarapace,
			bossMutatedTravel
		)
	)

	if ttkBasic > basicTravel * 0.65 then
		table.insert(
			failures,
			string.format("TTK ZombieBasique V1 trop long: %.1fs > %.1fs", ttkBasic, basicTravel * 0.65)
		)
	end
	if ttkCone > coneTravel * 0.95 then
		table.insert(
			failures,
			string.format("TTK ZombieCone V2 critique pour 1 Pisto: %.1fs > %.1fs", ttkCone, coneTravel * 0.95)
		)
	end
	if ttkConeCarapace > coneTravel * 0.90 then
		table.insert(
			failures,
			string.format("TTK ZombieCone V2 (Carapace) critique: %.1fs > %.1fs", ttkConeCarapace, coneTravel * 0.90)
		)
	end
	if ttkConeRegen > coneTravel * 0.90 then
		table.insert(
			failures,
			string.format("TTK ZombieCone V2 (Regenerant) critique: %.1fs > %.1fs", ttkConeRegen, coneTravel * 0.90)
		)
	end
	if ttkV3ConeTripleCarapace >= coneTripleTravel * 0.90 then
		table.insert(
			failures,
			string.format(
				"TTK ZombieConeTriple V3 (Carapace) trop élevé: %.1fs >= %.1fs",
				ttkV3ConeTripleCarapace,
				coneTripleTravel * 0.90
			)
		)
	end
	if ttkV3ConeTripleRegen >= coneTripleTravel * 0.90 then
		table.insert(
			failures,
			string.format(
				"TTK ZombieConeTriple V3 (Regenerant) trop élevé: %.1fs >= %.1fs",
				ttkV3ConeTripleRegen,
				coneTripleTravel * 0.90
			)
		)
	end
	if ttkBossMutated >= bossMutatedTravel * 0.98 then
		table.insert(
			failures,
			string.format(
				"TTK ZombieBoss V5 (Surcharge+Carapace+Regen) critique: %.1fs >= %.1fs",
				ttkBossMutated,
				bossMutatedTravel * 0.98
			)
		)
	end
	if ttkBossMutatedNoCarapace >= bossMutatedTravel * 0.85 then
		table.insert(
			failures,
			string.format(
				"TTK ZombieBoss V5 (Surcharge+Regen sans Carapace) trop élevé: %.1fs >= %.1fs",
				ttkBossMutatedNoCarapace,
				bossMutatedTravel * 0.85
			)
		)
	end

	return lines, failures
end

function EconomySimulator.SimulateTenMinuteRun(): {
	ok: boolean,
	failures: { string },
	milestones: { MilestoneRecord },
	waves: { WaveSimSnapshot },
	finalCash: number,
	totalEarned: number,
	totalTimeSec: number,
}
	local econ = GameConfig.ECONOMY
	local failures: { string } = {}
	local milestones: { MilestoneRecord } = {}
	local waves: { WaveSimSnapshot } = {}

	local cash = econ.STARTING_CASH
	local totalEarned = econ.STARTING_CASH
	local t = 0
	local currentWave = 0

	local harvestEfficiency = 0.78
	local orbPickupEfficiency = 0.85

	local farmsPlaced = 0
	local shootersPlaced = 0
	local unlockedTier = 1
	local unlockedChad = false
	local unlockedCactus = false
	local didFirstMutation = false
	local didFirstHybrid = false

	local milestoneWaveByKey: { [string]: number } = {}
	local milestoneTimeByKey: { [string]: number } = {}

	local function recordMilestone(key: string, label: string)
		if milestoneTimeByKey[key] == nil then
			milestoneTimeByKey[key] = t
			milestoneWaveByKey[key] = currentWave
			table.insert(milestones, {
				name = label,
				timeSec = t,
				wave = currentWave,
				cashAfter = math.round(cash),
			})
		end
	end

	local function earn(amount: number)
		if amount > 0 then
			cash += amount
			totalEarned += amount
		end
	end

	local function spend(amount: number): boolean
		if cash >= amount then
			cash -= amount
			return true
		end
		return false
	end

	local function tryAdvanceMilestones()
		if unlockedTier < 2 then
			local tier2Cost = GameConfig.PARCEL_TIERS[2].cost
			if spend(tier2Cost) then
				unlockedTier = 2
				recordMilestone("tier2", "Palier 2 (Lignes 1 & 5)")
			end
		end

		if unlockedTier >= 2 and not unlockedChad then
			local chadCost = GameConfig.PLANTS.NoixGigaChad.unlockCost
			if spend(chadCost) then
				unlockedChad = true
				recordMilestone("chad", "Déblocage NoixGigaChad")
			end
		end

		if unlockedChad and not didFirstMutation then
			local mutCost = econ.NUMERIC_UPGRADE_COSTS[1]
			if spend(mutCost) then
				didFirstMutation = true
				recordMilestone("mut1", "1re Mutation Génétique")
			end
		end

		if unlockedTier == 2 and didFirstMutation then
			local tier3Cost = GameConfig.PARCEL_TIERS[3].cost
			if spend(tier3Cost) then
				unlockedTier = 3
				recordMilestone("tier3", "Palier 3 (Jardin Médian)")
			end
		end

		if unlockedTier >= 3 and not didFirstHybrid then
			if spend(econ.HYBRIDIZE_COST) then
				didFirstHybrid = true
				recordMilestone("hybrid1", "1re Hybridation")
			end
		end

		if didFirstHybrid and not unlockedCactus then
			local cactusCost = GameConfig.PLANTS.CactusTungTung.unlockCost
			if spend(cactusCost) then
				unlockedCactus = true
				recordMilestone("cactus", "Déblocage CactusTungTung")
			end
		end
	end

	-- Ouverture (0 -> ~35 s avant Vague 1) : 1 Tournesol + 5 mauvaises herbes + 1 Pisto-Sigma
	local sunflowerCost = GameConfig.PLANTS.TournesolSkibidi.cost
	local pistoCost = GameConfig.PLANTS.PistoSigma.cost
	if spend(sunflowerCost) then
		farmsPlaced += 1
		recordMilestone("farm1", "1er TournesolSkibidi posé")
	end

	local openingWeeds = 5
	t += 28
	earn(openingWeeds * GameConfig.GetAverageWeedReward())
	-- 1re récolte du Tournesol déjà actif pendant le désherbage
	earn((GameConfig.PLANTS.TournesolSkibidi.sunProduction or 16) * 2 * harvestEfficiency)

	if spend(pistoCost) then
		shootersPlaced += 1
		recordMilestone("shooter1", "1er PistoSigma posé")
	end

	-- Simulation Vagues 1 à 5 (avec préparation réaliste entre les vagues)
	for waveNum = 1, 5 do
		currentWave = waveNum
		local waveStart = t
		local waveDef = GameConfig.GetWaveDefinition(waveNum)

		-- Préparation inter-vague : renforcer fermes/tireurs selon la progression
		local targetFarms = math.min(4, waveNum + 1)
		while farmsPlaced < targetFarms and cash >= sunflowerCost + 20 do
			spend(sunflowerCost)
			farmsPlaced += 1
		end
		local targetShooters = if unlockedTier >= 2 then math.min(5, waveNum + 1) else math.min(3, waveNum)
		while shootersPlaced < targetShooters and cash >= pistoCost do
			spend(pistoCost)
			shootersPlaced += 1
		end

		local prepTime = 18
		local combatDuration = (#waveDef.zombies - 1) * waveDef.spawnInterval + 26
		local stepDuration = prepTime + combatDuration

		-- Revenus des plantes déjà posées (fermes + récoltes secondaires des tireurs)
		local sunflowerMetrics = GameConfig.GetPlantEconomyMetrics("TournesolSkibidi")
		local shooterMetrics = GameConfig.GetPlantEconomyMetrics("PistoSigma")
		local farmRate = (sunflowerMetrics.incomePerSec * farmsPlaced + shooterMetrics.incomePerSec * shootersPlaced)
			* harvestEfficiency
		local farmIncome = farmRate * stepDuration

		-- Orbes zombies + orbes ambiants durant la vague
		local zombieOrbTotal = 0
		for _, zId in ipairs(waveDef.zombies) do
			zombieOrbTotal += GameConfig.GetZombieWaveReward(zId, waveNum)
		end
		local zombieCash = zombieOrbTotal * orbPickupEfficiency
		local ambientOrbs = math.floor(combatDuration / econ.AMBIENT_ORB_INTERVAL)
			* econ.AMBIENT_ORB_VALUE
			* orbPickupEfficiency
		local clearBonus = waveDef.clearBonus
		local interWaveWeeds = 2 * GameConfig.GetAverageWeedReward()

		earn(farmIncome + zombieCash + ambientOrbs + clearBonus + interWaveWeeds)
		t += stepDuration

		tryAdvanceMilestones()

		table.insert(waves, {
			wave = waveNum,
			startTime = waveStart,
			endTime = t,
			durationSec = stepDuration,
			zombieRewardTotal = math.round(zombieCash),
			clearBonus = clearBonus,
			farmIncome = math.round(farmIncome),
			cashEnd = math.round(cash),
			farmsPlaced = farmsPlaced,
			shootersPlaced = shootersPlaced,
		})

		if waveNum == 2 then
			local bombaUnlock = GameConfig.PLANTS.BombaBrainrot.unlockCost
			if cash >= bombaUnlock then
				table.insert(
					failures,
					string.format(
						"Inflation excessive fin Vague 2: cash=%d >= BombaBrainrot(%d)",
						math.round(cash),
						bombaUnlock
					)
				)
			end
		end
	end

	-- Vérification des jalons cibles de la feuille de route (Étape 6)
	if farmsPlaced < 1 or shootersPlaced < 1 then
		table.insert(failures, "Impossible de poser 1 TournesolSkibidi + 1 PistoSigma à l'ouverture")
	end
	if not milestoneWaveByKey.tier2 or milestoneWaveByKey.tier2 > 3 then
		table.insert(
			failures,
			string.format(
				"Palier 2 (%d$) non atteint avant la Vague 4 (atteint vague: %s)",
				GameConfig.PARCEL_TIERS[2].cost,
				tostring(milestoneWaveByKey.tier2)
			)
		)
	end
	if not milestoneWaveByKey.chad or milestoneWaveByKey.chad > 3 then
		table.insert(
			failures,
			string.format(
				"NoixGigaChad (%d$) non débloqué avant la Vague 4 (vague: %s)",
				GameConfig.PLANTS.NoixGigaChad.unlockCost,
				tostring(milestoneWaveByKey.chad)
			)
		)
	end
	if not milestoneWaveByKey.mut1 or milestoneWaveByKey.mut1 > 3 then
		table.insert(
			failures,
			string.format(
				"1re Mutation (%d$) non atteinte avant la Vague 4 (vague: %s)",
				econ.NUMERIC_UPGRADE_COSTS[1],
				tostring(milestoneWaveByKey.mut1)
			)
		)
	end
	if not milestoneTimeByKey.tier3 or milestoneTimeByKey.tier3 > 600 then
		table.insert(failures, string.format("Palier 3 (%d$) non atteint sous 10 min", GameConfig.PARCEL_TIERS[3].cost))
	end
	if not milestoneTimeByKey.hybrid1 or milestoneTimeByKey.hybrid1 > 600 then
		table.insert(failures, string.format("1re Hybridation (%d$) non atteinte sous 10 min", econ.HYBRIDIZE_COST))
	end
	if not milestoneTimeByKey.cactus or milestoneTimeByKey.cactus > 600 then
		table.insert(
			failures,
			string.format("CactusTungTung (%d$) non atteint sous 10 min", GameConfig.PLANTS.CactusTungTung.unlockCost)
		)
	end
	if t > 600 then
		table.insert(failures, string.format("Durée simulée Vagues 1-5 dépasse 600s: %.1fs", t))
	end

	return {
		ok = #failures == 0,
		failures = failures,
		milestones = milestones,
		waves = waves,
		finalCash = math.round(cash),
		totalEarned = math.round(totalEarned),
		totalTimeSec = math.round(t),
	}
end

-- Audit complet des systèmes de rétention, Pièces d'Organes, Rebirth, Hors-Ligne et Boutique Mythique (Étape 26)
function EconomySimulator.AuditRetentionSystems(): ({ string }, { string })
	local lines: { string } = {}
	local failures: { string } = {}

	-- 1. Calendrier de connexion 7 jours
	local cal = GameConfig.LOGIN_CALENDAR_7D
	if type(cal) ~= "table" or #cal ~= 7 then
		table.insert(
			failures,
			string.format(
				"LOGIN_CALENDAR_7D doit contenir 7 jours (trouvé: %s)",
				tostring(if type(cal) == "table" then #cal else nil)
			)
		)
	else
		for idx, entry in ipairs(cal) do
			if entry.day ~= idx then
				table.insert(
					failures,
					string.format("LOGIN_CALENDAR_7D[%d].day attendu=%d, obtenu=%s", idx, idx, tostring(entry.day))
				)
			end
		end
		if not cal[5].rewardSeed or cal[5].rewardSeed.rarity ~= "Rare" then
			table.insert(failures, "LOGIN_CALENDAR_7D[5] doit octroyer une Graine Rare")
		end
		if not cal[7].rewardSeed or cal[7].rewardSeed.rarity ~= "Mythique" then
			table.insert(failures, "LOGIN_CALENDAR_7D[7] doit octroyer une Graine Mythique")
		end
		local todayKey = GameConfig.GetUtcDayKey(1776000000)
		local prevKey = GameConfig.GetPreviousUtcDayKey(1776000000)
		if type(prevKey) ~= "string" or prevKey == todayKey then
			table.insert(failures, "GetPreviousUtcDayKey invalide")
		end
		table.insert(
			lines,
			string.format(
				"Calendrier 7j OK (%d jours, J1=%d$, J7=%d$ + %d Organes)",
				#cal,
				cal[1].rewardCash,
				cal[7].rewardCash,
				cal[7].rewardOrganParts
			)
		)
	end

	-- 2. Rebirth & Prestige
	local rCfg = GameConfig.REBIRTH_CONFIG
	if type(rCfg) ~= "table" or rCfg.MAX_REBIRTH ~= 10 then
		table.insert(failures, "REBIRTH_CONFIG invalide ou MAX_REBIRTH ~= 10")
	else
		local mult0 = GameConfig.GetRebirthCashMultiplier(0)
		local mult2 = GameConfig.GetRebirthCashMultiplier(2)
		local luck10 = GameConfig.GetRebirthLuckBonus(10)
		local req0 = GameConfig.GetRebirthRequirements(0)
		local req1 = GameConfig.GetRebirthRequirements(1)
		if mult0 ~= 1 or math.abs(mult2 - 1.5) > 0.001 then
			table.insert(
				failures,
				string.format("GetRebirthCashMultiplier incohérent: R0=%s, R2=%s", tostring(mult0), tostring(mult2))
			)
		end
		if math.abs(luck10 - 0.50) > 0.001 then
			table.insert(failures, string.format("GetRebirthLuckBonus(10) attendu=0.50, obtenu=%s", tostring(luck10)))
		end
		if req0.reqParcelTier ~= 5 or req0.reqBestWave ~= 5 or req1.reqBestWave ~= 8 then
			table.insert(failures, "GetRebirthRequirements R0/R1 incohérent")
		end
		table.insert(
			lines,
			string.format(
				"Rebirth OK (Max %d | R2=x%.2f Cash | R10=+%.0f%% Chance)",
				rCfg.MAX_REBIRTH,
				mult2,
				luck10 * 100
			)
		)
	end

	-- 3. Récolte Hors-Ligne
	if type(GameConfig.OFFLINE_HARVEST_CONFIG) ~= "table" or type(GameConfig.ComputeOfflineHarvest) ~= "function" then
		table.insert(failures, "OFFLINE_HARVEST_CONFIG ou ComputeOfflineHarvest manquant")
	else
		local tooShort = GameConfig.ComputeOfflineHarvest(60, 1, 2, 0)
		local fourHours = GameConfig.ComputeOfflineHarvest(14400, 1, 2, 0)
		local tenHours = GameConfig.ComputeOfflineHarvest(36000, 5, 6, 2)
		if tooShort.cash ~= 0 or tooShort.organParts ~= 0 then
			table.insert(failures, "ComputeOfflineHarvest doit retourner 0 sous MIN_AWAY_SECONDS")
		end
		if fourHours.cash <= 0 or fourHours.organParts ~= 1 then
			table.insert(
				failures,
				string.format(
					"ComputeOfflineHarvest(4h) incohérent: cash=%d organParts=%d",
					fourHours.cash,
					fourHours.organParts
				)
			)
		end
		if tenHours.clampedSeconds ~= 28800 or tenHours.organParts ~= 2 then
			table.insert(
				failures,
				string.format(
					"ComputeOfflineHarvest(10h) mal borné: sec=%d organParts=%d",
					tenHours.clampedSeconds,
					tenHours.organParts
				)
			)
		end
		table.insert(
			lines,
			string.format(
				"Hors-Ligne OK (4h=%d$+%d⚙️ | 8h cap R2=%d$+%d⚙️)",
				fourHours.cash,
				fourHours.organParts,
				tenHours.cash,
				tenHours.organParts
			)
		)
	end

	-- 4. Pièces d'Organes par vague & greffe (V1 garantit +1 ⚙️ même hors tutoriel)
	local w0 = GameConfig.GetWaveOrganPartsReward(0, false)
	local w1 = GameConfig.GetWaveOrganPartsReward(1, false)
	local w2 = GameConfig.GetWaveOrganPartsReward(2, false)
	local w5 = GameConfig.GetWaveOrganPartsReward(5, false)
	local w10 = GameConfig.GetWaveOrganPartsReward(10, false)
	local w5Weather = GameConfig.GetWaveOrganPartsReward(5, true)
	if w0 ~= 0 or w1 ~= 1 or w2 ~= 1 or w5 ~= 2 or w10 ~= 3 or w5Weather ~= 3 then
		table.insert(
			failures,
			string.format(
				"GetWaveOrganPartsReward incohérent: V0=%d V1=%d V2=%d V5=%d V10=%d V5+W=%d",
				w0,
				w1,
				w2,
				w5,
				w10,
				w5Weather
			)
		)
	end

	local graftNormal = GeneticsSystem.GetOrganGraftCost(nil, "PistoSigma", false)
	local graftInv = GeneticsSystem.GetOrganGraftCost(nil, "PistoSigma", true)
	if graftNormal.organParts ~= 1 or graftNormal.cash ~= 65 then
		table.insert(
			failures,
			string.format(
				"GetOrganGraftCost(false) attendu 65$+1⚙️, obtenu %d$+%d⚙️",
				graftNormal.cash,
				graftNormal.organParts
			)
		)
	end
	if graftInv.organParts ~= 0 or graftInv.cash ~= 30 then
		table.insert(
			failures,
			string.format(
				"GetOrganGraftCost(true) attendu 30$+0⚙️, obtenu %d$+%d⚙️",
				graftInv.cash,
				graftInv.organParts
			)
		)
	end
	table.insert(
		lines,
		string.format(
			"Organes & Greffe OK (V1=%d V2=%d V5=%d V10=%d | Greffe=%d$+%d⚙️ / Inv=%d$)",
			w1,
			w2,
			w5,
			w10,
			graftNormal.cash,
			graftNormal.organParts,
			graftInv.cash
		)
	)

	-- 5. Boutique Mythique & Pack Organes
	if not GameConfig.SHOP_RARITY_COLORS or not GameConfig.SHOP_RARITY_COLORS.Mythique then
		table.insert(failures, "GameConfig.SHOP_RARITY_COLORS.Mythique manquant")
	end
	local offersCycle1 = GameConfig.GenerateRotatingShopOffers(1)
	local hasOrganPack = false
	local hasMythicOffer = false
	for _, offer in ipairs(offersCycle1) do
		if offer.kind == "OrganParts" then
			hasOrganPack = true
		end
		if offer.rarity == "Mythique" then
			hasMythicOffer = true
		end
	end
	if #offersCycle1 < 6 then
		table.insert(
			failures,
			string.format("GenerateRotatingShopOffers doit retourner 6 offres (trouvé: %d)", #offersCycle1)
		)
	end
	if not hasOrganPack then
		table.insert(failures, "GenerateRotatingShopOffers ne contient pas d'offre OrganParts")
	end
	if not hasMythicOffer then
		table.insert(failures, "GenerateRotatingShopOffers ne contient pas d'offre Mythique")
	end
	table.insert(
		lines,
		string.format(
			"Boutique OK (%d offres, Pack Organes=%s, Vitrine Mythique=%s)",
			#offersCycle1,
			tostring(hasOrganPack),
			tostring(hasMythicOffer)
		)
	)

	return lines, failures
end

-- Audit Étape 31 : trajectoire réelle Tutoriel 60 s -> 1re Greffe -> Vague 5 (BrainCash + Pièces d'Organes ⚙️)
function EconomySimulator.AuditTutorialAndOrganCurve(): ({ string }, { string })
	local lines: { string } = {}
	local failures: { string } = {}
	local econ = GameConfig.ECONOMY

	local cash = econ.STARTING_CASH
	local parts = econ.STARTING_ORGAN_PARTS or 0
	local t = 0

	-- Étape 1/4 : Tournesol (50 $, +60 $ bonus tuto) puis Pisto-Sigma (80 $)
	local sunCost = GameConfig.PLANTS.TournesolSkibidi.cost
	local pistoCost = GameConfig.PLANTS.PistoSigma.cost
	if cash < sunCost then
		table.insert(
			failures,
			string.format("Tuto Étape 1 impossible: StartingCash=%d < Tournesol(%d)", cash, sunCost)
		)
	end
	cash = cash - sunCost + 60
	t += 12
	if cash < pistoCost then
		table.insert(failures, string.format("Tuto Étape 1 Pisto bloqué: cash=%d < PistoSigma(%d)", cash, pistoCost))
	end
	cash -= pistoCost
	t += 8

	-- Étape 2/4 : Vague 1 (zombies + clearBonus + 1 récolte Tournesol + bonus tuto +50 $)
	local w1Def = GameConfig.GetWaveDefinition(1)
	local w1Zombies = 0
	for _, zId in ipairs(w1Def.zombies) do
		w1Zombies += GameConfig.GetZombieWaveReward(zId, 1)
	end
	local w1Duration = (#w1Def.zombies - 1) * w1Def.spawnInterval + 22
	t += w1Duration
	cash += math.round(w1Zombies * 0.85) + w1Def.clearBonus + (GameConfig.PLANTS.TournesolSkibidi.sunProduction or 16) + 50
	parts = math.max(1, parts + GameConfig.GetWaveOrganPartsReward(1, false))

	-- Étape 3/4 : 1re Greffe immédiate (65 $ + 1 ⚙️) + bonus tuto (+45 $)
	local graftCost = GeneticsSystem.GetOrganGraftCost(nil, "PistoSigma", false)
	if cash < graftCost.cash or parts < graftCost.organParts then
		table.insert(
			failures,
			string.format(
				"Mur 1re Greffe après Vague 1: cash=%d/%d, parts=%d/%d",
				cash,
				graftCost.cash,
				parts,
				graftCost.organParts
			)
		)
	end
	cash = cash - graftCost.cash + 45
	parts -= graftCost.organParts
	t += 12
	local timeToFirstGraft = math.round(t)

	-- Étape 4/4 : Plantation de la 1re hybride (coût ~65 % d'un Pisto = ~52 $ ou Tournesol ~33 $) + bonus final +50 $
	local hybridPlantCost = math.round(pistoCost * (econ.HYBRID_PLANT_COST_MULT or 0.65))
	if cash < hybridPlantCost then
		table.insert(failures, string.format("Mur plantation 1re hybride: cash=%d < %d", cash, hybridPlantCost))
	end
	cash = cash - hybridPlantCost + 50
	t += 8

	-- Accumulation Pièces d'Organes Vagues 2 → 5 (pour vérifier 2 à 4 greffes confortables)
	local totalPartsEarnedV5 = (econ.STARTING_ORGAN_PARTS or 0)
	for w = 1, 5 do
		totalPartsEarnedV5 += GameConfig.GetWaveOrganPartsReward(w, false)
	end
	-- Ajoute 1 pack Organes achetable en boutique (+2) ou drops quêtes, vérifie déjà le socle pur sans boutique
	if totalPartsEarnedV5 < 5 then
		table.insert(
			failures,
			string.format("Trop peu de Pièces d'Organes V1-V5 hors boutique: %d (< 5)", totalPartsEarnedV5)
		)
	end
	if timeToFirstGraft > 95 then
		table.insert(failures, string.format("Temps vers 1re greffe trop long: %ds (> 95s)", timeToFirstGraft))
	end

	table.insert(
		lines,
		string.format(
			"Parcours Tuto 60 s OK : 1re Greffe à t=%ds (solde post-tuto=%d$, parts restantes=%d⚙️, cumul V1-V5=%d⚙️)",
			timeToFirstGraft,
			math.round(cash),
			parts,
			totalPartsEarnedV5
		)
	)

	return lines, failures
end

-- Audit complet Expansion Pré-V1.0 (21 plantes, 25 zombies, 10 herbes, 8 synergies, Coup de Jus, Armée hors-ligne & V1-V20+)
function EconomySimulator.AuditExpansionV1RosterAndSystems(): ({ string }, { string })
	local lines: { string } = {}
	local failures: { string } = {}

	-- 1. 21 plantes ordonnées & présentes dans PLANTS + GeneticsSystem
	local plantOrder = GameConfig.PLANT_ORDER or {}
	if #plantOrder ~= 21 then
		table.insert(failures, string.format("Roster plantes attendu = 21, obtenu = %d", #plantOrder))
	end
	for _, pid in ipairs(plantOrder) do
		if not GameConfig.PLANTS[pid] then
			table.insert(failures, "Plante absente de GameConfig.PLANTS: " .. tostring(pid))
		end
	end
	if type(GeneticsSystem.SPECIES_LIST) == "table" and #GeneticsSystem.SPECIES_LIST ~= 21 then
		table.insert(
			failures,
			string.format("GeneticsSystem.SPECIES_LIST attendu = 21, obtenu = %d", #GeneticsSystem.SPECIES_LIST)
		)
	end

	-- 2. 25 zombies, 6 mutations (0 mutation inventée) et 25 conseils de contre valides
	local zombieCount = 0
	local validSlots = { Base = true, Stem = true, Limbs = true, Core = true, Head = true, Hat = true }
	for zId, _ in pairs(GameConfig.ZOMBIES or {}) do
		zombieCount += 1
		local advice = GameConfig.ZOMBIE_COUNTER_ADVICE and GameConfig.ZOMBIE_COUNTER_ADVICE[zId]
		if type(advice) ~= "table" then
			table.insert(failures, "ZOMBIE_COUNTER_ADVICE manquant pour: " .. tostring(zId))
		else
			if not GameConfig.PLANTS[advice.speciesId] then
				table.insert(
					failures,
					"Contre espèce invalide pour " .. tostring(zId) .. ": " .. tostring(advice.speciesId)
				)
			end
			if not validSlots[tostring(advice.organSlot or "")] then
				table.insert(
					failures,
					"Contre organSlot invalide pour " .. tostring(zId) .. ": " .. tostring(advice.organSlot)
				)
			end
		end
	end
	if zombieCount ~= 25 then
		table.insert(failures, string.format("Roster zombies attendu = 25, obtenu = %d", zombieCount))
	end

	local mutCount = 0
	for _ in pairs(GameConfig.ZOMBIE_MUTATIONS or {}) do
		mutCount += 1
	end
	if mutCount ~= 6 then
		table.insert(failures, string.format("Mutations zombies attendues = 6, obtenu = %d", mutCount))
	end

	-- 3. 10 herbes évoluées (poids = 100, moyenne = 8.50 $) + 4 alias historiques
	local weedCount = 0
	local weightSum = 0
	for _, wCfg in pairs(GameConfig.WEED_TYPES or {}) do
		weedCount += 1
		weightSum += tonumber(wCfg.weight) or 0
	end
	local avgWeed = GameConfig.GetAverageWeedReward()
	if weedCount ~= 10 or math.abs(weightSum - 100) > 0.01 or math.abs(avgWeed - 8.50) > 0.15 then
		table.insert(
			failures,
			string.format(
				"Herbes évoluées incohérentes: count=%d poids=%.2f avg=%.2f$",
				weedCount,
				weightSum,
				avgWeed
			)
		)
	end

	-- 4. 8 synergies d'organes (garde-fou strict : 0 synergie sur plante pure mono-espèce)
	local synOrder = GameConfig.ORGAN_SYNERGY_ORDER or {}
	if #synOrder ~= 8 then
		table.insert(failures, string.format("Synergies attendues = 8, obtenu = %d", #synOrder))
	end
	local _, _, pureSyns = GeneticsSystem.EvaluateSynergies({
		Base = "BombaBrainrot",
		Stem = "BombaBrainrot",
		Limbs = "BombaBrainrot",
		Core = "BombaBrainrot",
		Head = "BombaBrainrot",
		Hat = "BombaBrainrot",
	}, { Element = "Feu" })
	if #pureSyns ~= 0 then
		table.insert(failures, "Garde-fou plante pure violé: synergie déclenchée sur mono-espèce")
	end

	local synergyPairs: { { id: string, organs: { [string]: string }, elem: string } } = {
		{
			id = "PyroCryo",
			organs = { Base = "MentheChill", Head = "MentheChill", Core = "PimentTurbo" },
			elem = "Gel",
		},
		{ id = "BioToxique", organs = { Base = "AloeDocteur", Head = "ChampiAcide" }, elem = "Acide" },
		{ id = "SniperCrit", organs = { Base = "PistoSigma", Limbs = "BambouSniper" }, elem = "Neutre" },
		{ id = "BunkerEpineux", organs = { Base = "NoixGigaChad", Core = "CitrouilleBunker" }, elem = "Neutre" },
		{ id = "EcoJackpot", organs = { Base = "TournesolSkibidi", Core = "TrefleStonks" }, elem = "Neutre" },
		{ id = "ControleSonique", organs = { Base = "AnanasBass", Core = "BananeGlissade" }, elem = "Neutre" },
		{ id = "AimantCristal", organs = { Base = "OrchideeAimant", Core = "LotusCristal" }, elem = "Neutre" },
		{ id = "ChaosBrainrot", organs = { Base = "BombaBrainrot", Core = "DragonfruitOmega" }, elem = "Feu" },
	}
	for _, caseSpec in ipairs(synergyPairs) do
		local _, _, synIds = GeneticsSystem.EvaluateSynergies(caseSpec.organs, { Element = caseSpec.elem })
		if not table.find(synIds, caseSpec.id) then
			table.insert(failures, "Synergie non déclenchée sur hybride valide: " .. caseSpec.id)
		end
	end

	-- 5. Coup de Jus / Survoltage 4 s
	local jc = GameConfig.JUICE_BOOST_CONFIG
	if
		type(jc) ~= "table"
		or jc.durationSec ~= 4.0
		or jc.fireRateMultiplier ~= 2.2
		or jc.damageMultiplier ~= 1.5
		or jc.gaugeMax ~= 100
	then
		table.insert(failures, "JUICE_BOOST_CONFIG hors contrat (4.0 s, x2.2 cadence, x1.5 dégâts, jauge 100)")
	end

	-- 6. Récolte Hors-Ligne liée à l'armée réelle (hybrides > pure, plancher vide, cap 45)
	local hPure = GameConfig.ComputeOfflineHarvest(14400, 2, 6, 0, {
		{ p = "TournesolSkibidi", r = "Commun", u = 0 },
		{ p = "PistoSigma", r = "Commun", u = 0 },
	})
	local hHybrid = GameConfig.ComputeOfflineHarvest(14400, 2, 6, 0, {
		{
			p = "TournesolSkibidi",
			s = "TrefleStonks",
			o = { Base = "TournesolSkibidi", Core = "TrefleStonks" },
			r = "Rare",
			u = 2,
		},
		{
			p = "DragonfruitOmega",
			s = "BombaBrainrot",
			o = { Base = "DragonfruitOmega", Limbs = "BombaBrainrot" },
			r = "Brainrot",
			u = 4,
		},
	})
	local hEmpty = GameConfig.ComputeOfflineHarvest(14400, 1, 2, 0, {})
	if hEmpty.cash <= 0 or hHybrid.cash <= hPure.cash or hHybrid.armySummary.hybridCount ~= 2 then
		table.insert(failures, "ComputeOfflineHarvest armée réelle incohérent")
	end

	-- 7. Courbe des vagues V1–V20+ (V1 spawn 2.40s, Titan V8/V12/V16/V20, Boss V5/V10/V15/V20)
	local w1Def = GameConfig.GetWaveDefinition(1)
	local w8Def = GameConfig.GetWaveDefinition(8)
	local w20Def = GameConfig.GetWaveDefinition(20)
	if math.abs(w1Def.spawnInterval - 2.40) > 0.01 then
		table.insert(failures, string.format("V1 spawnInterval attendu 2.40s, obtenu %.2fs", w1Def.spawnInterval))
	end
	if not table.find(w8Def.zombies, "ZombieTitanChantier") or not table.find(w20Def.zombies, "ZombieBoss") then
		table.insert(failures, "Courbe V8/V20 manquante pour Titan/Boss")
	end

	table.insert(
		lines,
		string.format(
			"Roster %dP/%dZ/%dH (%d Mut) | 8 Synergies OK (0 pure) | CoupDeJus 4s | Offline Army %d$->%d$ (x%.2f) | V1=%.2fs V20 x%.2f HP",
			#plantOrder,
			zombieCount,
			weedCount,
			mutCount,
			hPure.cash,
			hHybrid.cash,
			hHybrid.armySummary.bonusMult,
			w1Def.spawnInterval,
			w20Def.hpMultiplier
		)
	)

	return lines, failures
end

function EconomySimulator.RunAll()
	local plantMetrics, plantFailures = EconomySimulator.AuditPlantMetrics()
	local combatLines, combatFailures = EconomySimulator.AuditCombatPacing()
	local retentionLines, retentionFailures = EconomySimulator.AuditRetentionSystems()
	local tutorialLines, tutorialFailures = EconomySimulator.AuditTutorialAndOrganCurve()
	local expansionLines, expansionFailures = EconomySimulator.AuditExpansionV1RosterAndSystems()
	local sim = EconomySimulator.SimulateTenMinuteRun()

	local allFailures: { string } = {}
	for _, msg in ipairs(plantFailures) do
		table.insert(allFailures, msg)
	end
	for _, msg in ipairs(combatFailures) do
		table.insert(allFailures, msg)
	end
	for _, msg in ipairs(retentionFailures) do
		table.insert(allFailures, msg)
	end
	for _, msg in ipairs(tutorialFailures) do
		table.insert(allFailures, msg)
	end
	for _, msg in ipairs(expansionFailures) do
		table.insert(allFailures, msg)
	end
	for _, msg in ipairs(sim.failures) do
		table.insert(allFailures, msg)
	end

	local lines: { string } = {}
	table.insert(lines, "=== AUDIT ÉCONOMIQUE BRAINROT GARDEN (ÉTAPE 6 & 26) ===")
	table.insert(
		lines,
		string.format(
			"Moyenne Mauvaise Herbe: %.2f $ | StartingCash: %d $ | StartingOrganParts: %d",
			GameConfig.GetAverageWeedReward(),
			GameConfig.ECONOMY.STARTING_CASH,
			GameConfig.ECONOMY.STARTING_ORGAN_PARTS or 0
		)
	)
	table.insert(lines, "--- Métriques Plantes (ROI & DPS) ---")
	for _, m in ipairs(plantMetrics) do
		table.insert(
			lines,
			string.format(
				"  %-16s | Unlock %4d$ | Pose %3d$ | Revenu %.2f$/s (ROI %5ss) | DPS %.1f (%.1f/100$)",
				m.id,
				m.unlockCost,
				m.cost,
				m.incomePerSec,
				formatNum(m.roiSeconds),
				m.dps,
				m.dpsPer100Cash
			)
		)
	end
	table.insert(lines, "--- Pacing Combat ---")
	for _, cl in ipairs(combatLines) do
		table.insert(lines, "  " .. cl)
	end
	table.insert(lines, "--- Systèmes Rétention, Organes & Boutique Mythique ---")
	for _, rl in ipairs(retentionLines) do
		table.insert(lines, "  " .. rl)
	end
	table.insert(lines, "--- Parcours Tutoriel 60 s & Courbe Organes V1→V5 (Étape 31) ---")
	for _, tl in ipairs(tutorialLines) do
		table.insert(lines, "  " .. tl)
	end
	table.insert(lines, "--- Expansion Pré-V1.0 (21/25/10, 8 Synergies, Coup de Jus, Armée Hors-Ligne) ---")
	for _, el in ipairs(expansionLines) do
		table.insert(lines, "  " .. el)
	end
	table.insert(
		lines,
		string.format(
			"--- Simulation 10 min (durée: %ds | total gagné: %d$ | solde fin V5: %d$) ---",
			sim.totalTimeSec,
			sim.totalEarned,
			sim.finalCash
		)
	)
	for _, w in ipairs(sim.waves) do
		table.insert(
			lines,
			string.format(
				"  Vague %d (%3d-%3ds): zombies=%d$ clear=%d$ ferme=%d$ -> solde=%d$ (%dF/%dS)",
				w.wave,
				math.round(w.startTime),
				math.round(w.endTime),
				w.zombieRewardTotal,
				w.clearBonus,
				w.farmIncome,
				w.cashEnd,
				w.farmsPlaced,
				w.shootersPlaced
			)
		)
	end
	table.insert(lines, "--- Jalons débloqués ---")
	for _, ms in ipairs(sim.milestones) do
		table.insert(
			lines,
			string.format(
				"  [t=%3ds | V%d] %s (solde après: %d$)",
				math.round(ms.timeSec),
				ms.wave,
				ms.name,
				ms.cashAfter
			)
		)
	end

	if #allFailures == 0 then
		table.insert(lines, "RESULTAT: SUCCES (0 echec)")
	else
		table.insert(lines, string.format("RESULTAT: ECHEC (%d problemes)", #allFailures))
		for _, err in ipairs(allFailures) do
			table.insert(lines, "  [FAIL] " .. err)
		end
	end

	return {
		ok = #allFailures == 0,
		failedChecks = allFailures,
		plantMetrics = plantMetrics,
		simulation = sim,
		summary = table.concat(lines, "\n"),
	}
end

return EconomySimulator
