--!strict
--[[
	================================================================================
	ConfigEconomyAndRetention.luau — Grille, Économie, Rebirth, Hors-Ligne & Bonus 7j
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise la géométrie des 20 parcelles (`GRID`, `PARCEL_TIERS`), les
	    constantes économiques (`ECONOMY`), les drops d'organes (`ORGAN_PARTS_DROPS`),
	    le Prestige (`REBIRTH_CONFIG`), la récolte hors-ligne basée sur l'armée
	    réelle (`ComputeOfflineHarvest`) et le calendrier 7 jours (`LOGIN_CALENDAR_7D`).
	================================================================================
]]

local ConfigPlants = require(script.Parent:WaitForChild("ConfigPlants"))

export type ZoneTierInfo = {
	tier: number,
	name: string,
	description: string,
	cost: number,
}

local ConfigEconomyAndRetention = {}

ConfigEconomyAndRetention.MAX_PLOTS = 20

local GRID: any = {
	ROWS = 5,
	COLS = 9,
	TILE_SIZE = 8,
	TILE_TOP_Y = 1,
	ORIGIN_X = -36,
	ORIGIN_Z = -20,
	HOUSE_DEFENSE_X = -38,
	ZOMBIE_SPAWN_X = 44,
}

function GRID.GetLocalTilePosition(row: number, col: number): Vector3
	return Vector3.new(-36 + (col - 0.5) * 8, 1, -20 + (row - 0.5) * 8)
end

function GRID.GetTileWorldCFrame(originCFrame: CFrame, row: number, col: number): CFrame
	local localPos = GRID.GetLocalTilePosition(row, col)
	return originCFrame * CFrame.new(localPos)
end

function GRID.GetZoneTier(row: number, col: number): number
	if col <= 3 and row >= 2 and row <= 4 then
		return 1
	elseif col <= 3 and (row == 1 or row == 5) then
		return 2
	elseif col >= 4 and col <= 5 then
		return 3
	elseif col >= 6 and col <= 7 then
		return 4
	else
		return 5
	end
end

function GRID.IsRowUnlocked(row: number, unlockedTier: number): boolean
	if unlockedTier <= 1 then
		return row >= 2 and row <= 4
	else
		return row >= 1 and row <= 5
	end
end

ConfigEconomyAndRetention.GRID = GRID :: {
	ROWS: number,
	COLS: number,
	TILE_SIZE: number,
	TILE_TOP_Y: number,
	ORIGIN_X: number,
	ORIGIN_Z: number,
	HOUSE_DEFENSE_X: number,
	ZOMBIE_SPAWN_X: number,
	GetLocalTilePosition: (row: number, col: number) -> Vector3,
	GetTileWorldCFrame: (originCFrame: CFrame, row: number, col: number) -> CFrame,
	GetZoneTier: (row: number, col: number) -> number,
	IsRowUnlocked: (row: number, unlockedTier: number) -> boolean,
}

ConfigEconomyAndRetention.PARCEL_TIERS = {
	{
		tier = 1,
		name = "Carré Central",
		description = "Les 3 lignes centrales près de la maison, parfaites pour démarrer.",
		cost = 0,
	},
	{
		tier = 2,
		name = "Bordures Nord & Sud",
		description = "Débloque les lignes 1 et 5 sur les premières colonnes.",
		cost = 175,
	},
	{
		tier = 3,
		name = "Jardin Médian",
		description = "Ouvre les colonnes 4 et 5 pour étendre ta ligne de défense.",
		cost = 420,
	},
	{
		tier = 4,
		name = "Front Avancé",
		description = "Débloque les colonnes 6 et 7 au plus près de la horde.",
		cost = 950,
	},
	{
		tier = 5,
		name = "Ligne Zéro Brainrot",
		description = "Débloque les dernières colonnes 8 et 9 pour un contrôle total.",
		cost = 1850,
	},
} :: { ZoneTierInfo }

ConfigEconomyAndRetention.ECONOMY = {
	STARTING_CASH = 75,
	STARTING_ORGAN_PARTS = 2,
	AMBIENT_ORB_INTERVAL = 20,
	AMBIENT_ORB_VALUE = 10,
	ORB_LIFETIME = 18,
	PLANT_HARVEST_INTERVAL = 22,
	PLANT_HARVEST_VALUE = 8,
	SHOVEL_REFUND_RATIO = 0.5,
	WAVE_CLEAR_BONUS_BASE = 25,
	WAVE_CLEAR_BONUS_PER_WAVE = 12,
	WAVE_ZOMBIE_REWARD_SCALING = 0.05,
	BRAINROT_CRIT_CHANCE = 0.2,
	BRAINROT_CRIT_DAMAGE_MULT = 1.75,
	BRAINROT_CRIT_CASH_BONUS = 5,
	GENE_EXTRACT_COST = 55,
	GENE_INJECT_COST = 55,
	HYBRIDIZE_COST = 160,
	ORGAN_GRAFT_COST = 65,
	ORGAN_GRAFT_INVENTORY_COST = 30,
	ORGAN_GRAFT_PARTS_COST = 1,
	HYBRID_PLANT_COST_MULT = 0.65,
	ELEMENT_ROLL_COST = 130,
	TRAIT_ROLL_COST = 190,
	-- Bonus de BrainCash non cumulable (+10 %) appliqué sur la vague lancée via le bouton vert inter-vagues
	NEXT_WAVE_GOLD_BONUS_RATE = 0.10,
	-- Jauge minimale (%) garantie côté serveur pour le Coup de Jus au démarrage de chaque vague
	JUICE_WAVE_START_MIN = 35,
	NUMERIC_UPGRADE_COSTS = {
		[1] = 55,
		[2] = 120,
		[3] = 240,
		[4] = 420,
	},
}

ConfigEconomyAndRetention.STARTING_CASH = ConfigEconomyAndRetention.ECONOMY.STARTING_CASH
ConfigEconomyAndRetention.STARTING_ORGAN_PARTS = ConfigEconomyAndRetention.ECONOMY.STARTING_ORGAN_PARTS
ConfigEconomyAndRetention.MAX_HOUSE_HP = 5
ConfigEconomyAndRetention.AMBIENT_ORB_INTERVAL = ConfigEconomyAndRetention.ECONOMY.AMBIENT_ORB_INTERVAL
ConfigEconomyAndRetention.AMBIENT_ORB_VALUE = ConfigEconomyAndRetention.ECONOMY.AMBIENT_ORB_VALUE
ConfigEconomyAndRetention.PLANT_HARVEST_INTERVAL = ConfigEconomyAndRetention.ECONOMY.PLANT_HARVEST_INTERVAL
ConfigEconomyAndRetention.PLANT_HARVEST_VALUE = ConfigEconomyAndRetention.ECONOMY.PLANT_HARVEST_VALUE
ConfigEconomyAndRetention.SHOVEL_REFUND_RATIO = ConfigEconomyAndRetention.ECONOMY.SHOVEL_REFUND_RATIO
ConfigEconomyAndRetention.GENE_EXTRACT_COST = ConfigEconomyAndRetention.ECONOMY.GENE_EXTRACT_COST
ConfigEconomyAndRetention.HYBRIDIZE_COST = ConfigEconomyAndRetention.ECONOMY.HYBRIDIZE_COST

function ConfigEconomyAndRetention.GetPlantEconomyMetrics(plantId: string): {
	id: string,
	cost: number,
	unlockCost: number,
	role: PlantRole,
	incomePerSec: number,
	roiSeconds: number,
	dps: number,
	dpsPer100Cash: number,
}?
	local plant = ConfigPlants.PLANTS[plantId]
	if not plant then
		return nil
	end

	local incomePerSec: number
	if plant.role == "FARM" and (plant.sunProduction or 0) > 0 and (plant.sunInterval or 0) > 0 then
		incomePerSec = (plant.sunProduction :: number) / (plant.sunInterval :: number)
	else
		incomePerSec = ConfigEconomyAndRetention.ECONOMY.PLANT_HARVEST_VALUE
			/ ConfigEconomyAndRetention.ECONOMY.PLANT_HARVEST_INTERVAL
	end

	local roiSeconds = if incomePerSec > 0 then plant.cost / incomePerSec else math.huge

	local dps = 0
	if (plant.damage or 0) > 0 and (plant.fireRate or 0) > 0 then
		local shots = plant.shotsPerVolley or 1
		dps = ((plant.damage :: number) * shots) / (plant.fireRate :: number)
	end

	local dpsPer100Cash = if plant.cost > 0 then (dps / plant.cost) * 100 else 0

	return {
		id = plant.id,
		cost = plant.cost,
		unlockCost = plant.unlockCost,
		role = plant.role,
		incomePerSec = incomePerSec,
		roiSeconds = roiSeconds,
		dps = dps,
		dpsPer100Cash = dpsPer100Cash,
	}
end

ConfigEconomyAndRetention.ORGAN_PARTS_DROPS = {
	BOSS_KILL_BONUS = 3,
	STEAL_DELIVERY_BONUS = 2,
	WEATHER_BONUS = 1,
}

-- Récompense de Pièces d'Organes ⚙️ par vague : +1 ⚙️ garanti dès la Vague 1 (même hors tutoriel)
function ConfigEconomyAndRetention.GetWaveOrganPartsReward(waveNum: number, hasWeatherBonus: boolean?): number
	local wave = math.floor(tonumber(waveNum) or 0)
	if wave < 1 then
		return 0
	end
	local base = 1
	if wave >= 10 then
		base = 3
	elseif wave >= 5 then
		base = 2
	end
	local weatherExtra = if hasWeatherBonus == true
		then (ConfigEconomyAndRetention.ORGAN_PARTS_DROPS.WEATHER_BONUS or 1)
		else 0
	return base + weatherExtra
end

ConfigEconomyAndRetention.REBIRTH_CONFIG = {
	MAX_REBIRTH = 10,
	CASH_MULT_PER_REBIRTH = 0.25,
	LUCK_BONUS_PER_REBIRTH = 0.05,
	MAX_LUCK_BONUS = 0.50,
	CUSTOM_SEED_SLOTS_PER_REBIRTH = 2,
	BASE_CUSTOM_SEED_SLOTS = 12,
	MAX_CUSTOM_SEED_SLOTS = 24,
	REWARD_ORGAN_PARTS = 4,
	STARTING_CASH_ON_REBIRTH = 100,
}

function ConfigEconomyAndRetention.GetRebirthRequirements(
	currentRebirth: number
): { reqParcelTier: number, reqBestWave: number }
	local r = math.max(0, math.floor(tonumber(currentRebirth) or 0))
	local reqWave = 5
	if r == 1 then
		reqWave = 8
	elseif r >= 2 then
		-- Palier progressif jusqu'à la Vague 25 pour les Rebirths élevés (E5)
		reqWave = math.min(25, 5 + r * 3)
	end
	return {
		reqParcelTier = 5,
		reqBestWave = reqWave,
	}
end

function ConfigEconomyAndRetention.GetRebirthCashMultiplier(rebirthCount: number): number
	local cfg = ConfigEconomyAndRetention.REBIRTH_CONFIG
	local r = math.clamp(math.floor(tonumber(rebirthCount) or 0), 0, cfg.MAX_REBIRTH)
	return 1 + cfg.CASH_MULT_PER_REBIRTH * r
end

function ConfigEconomyAndRetention.GetRebirthLuckBonus(rebirthCount: number): number
	local cfg = ConfigEconomyAndRetention.REBIRTH_CONFIG
	local r = math.clamp(math.floor(tonumber(rebirthCount) or 0), 0, cfg.MAX_REBIRTH)
	return math.min(cfg.MAX_LUCK_BONUS, cfg.LUCK_BONUS_PER_REBIRTH * r)
end

ConfigEconomyAndRetention.OFFLINE_HARVEST_CONFIG = {
	MIN_AWAY_SECONDS = 120,
	MAX_AWAY_SECONDS = 28800,
	BASE_CASH_PER_MINUTE = 2.5,
	TIER_BONUS_PER_TIER = 1.25,
	PLANT_UNLOCK_BONUS = 0.6,
	ORGAN_PART_INTERVAL_SECONDS = 14400,
	MAX_ORGAN_PARTS = 2,
}

export type OfflineArmySummary = {
	totalPlants: number,
	hybridCount: number,
	bonusMult: number,
	headlineText: string,
}

local OFFLINE_RARITY_BONUS: { [string]: number } = {
	Commun = 0.04,
	Rare = 0.09,
	["Épique"] = 0.15,
	Epique = 0.15,
	["Légendaire"] = 0.22,
	Legendaire = 0.22,
	Mythique = 0.30,
	Brainrot = 0.40,
}

-- Évalue le bonus de récolte hors-ligne d'après l'armée réellement posée sur la parcelle.
local function evaluateOfflineArmySummary(armyEntries: { any }?): OfflineArmySummary
	if type(armyEntries) ~= "table" then
		return {
			totalPlants = 0,
			hybridCount = 0,
			bonusMult = 1.0,
			headlineText = "Rendement de base de la parcelle (aucune armée enregistrée).",
		}
	end

	local totalPlants = 0
	local hybridCount = 0
	local boostAccum = 0

	for i, entry in ipairs(armyEntries) do
		if i > 45 then
			break
		end
		if type(entry) == "table" then
			local plantId = tostring(entry.p or entry.plantId or "")
			if plantId ~= "" then
				totalPlants += 1
				local secId = tostring(entry.s or entry.secondaryId or "")
				local isHybrid = secId ~= "" and secId ~= plantId
				if not isHybrid and type(entry.o) == "table" then
					local seenSpecies: { [string]: boolean } = {}
					local distinct = 0
					for _, sp in pairs(entry.o) do
						if type(sp) == "string" and sp ~= "" and not seenSpecies[sp] then
							seenSpecies[sp] = true
							distinct += 1
						end
					end
					if distinct >= 2 then
						isHybrid = true
					end
				end
				if isHybrid then
					hybridCount += 1
				end

				local plantCfg = ConfigPlants.PLANTS[plantId]
				local plantCost = if plantCfg then (tonumber(plantCfg.cost) or 60) else 60
				local sunProd = if plantCfg then (tonumber(plantCfg.sunProduction) or 0) else 0
				local rarityStr = tostring(entry.r or entry.rarity or (plantCfg and plantCfg.rarity) or "Commun")
				local rarityBonus = OFFLINE_RARITY_BONUS[rarityStr] or 0.04
				local upgradeLevel = math.clamp(math.floor(tonumber(entry.u or entry.upgradeLevel) or 0), 0, 20)

				local plantContribution = 0.05
					+ rarityBonus
					+ math.min(0.24, plantCost / 1200)
					+ (if sunProd > 0 then 0.08 else 0)
					+ (if isHybrid then 0.18 else 0)
					+ (upgradeLevel * 0.03)
				boostAccum += plantContribution
			end
		end
	end

	if totalPlants == 0 then
		return {
			totalPlants = 0,
			hybridCount = 0,
			bonusMult = 1.0,
			headlineText = "Parcelle vide : plancher de sécurité actif. Pose des plantes pour booster ton gain !",
		}
	end

	local bonusMult = math.round(math.clamp(1 + boostAccum, 1.0, 4.5) * 100) / 100
	local hybridLabel = if hybridCount > 1 then "hybrides" else "hybride"
	local plantLabel = if totalPlants > 1 then "plantes" else "plante"
	local headlineText = string.format(
		"Tes %d %s (dont %d %s) ont multiplié ta récolte ×%.2f !",
		totalPlants,
		plantLabel,
		hybridCount,
		hybridLabel,
		bonusMult
	)
	return {
		totalPlants = totalPlants,
		hybridCount = hybridCount,
		bonusMult = bonusMult,
		headlineText = headlineText,
	}
end

function ConfigEconomyAndRetention.ComputeOfflineHarvest(
	elapsedSeconds: number,
	parcelTier: number,
	unlockedPlantCount: number,
	rebirthCount: number,
	armyEntries: { any }?
): {
	cash: number,
	organParts: number,
	clampedSeconds: number,
	armySummary: OfflineArmySummary,
}
	local cfg = ConfigEconomyAndRetention.OFFLINE_HARVEST_CONFIG
	local rawElapsed = math.max(0, tonumber(elapsedSeconds) or 0)
	local armySummary = evaluateOfflineArmySummary(armyEntries)
	if rawElapsed < cfg.MIN_AWAY_SECONDS then
		return {
			cash = 0,
			organParts = 0,
			clampedSeconds = 0,
			armySummary = armySummary,
		}
	end
	local clampedSeconds = math.min(rawElapsed, cfg.MAX_AWAY_SECONDS)
	local minutes = clampedSeconds / 60
	local tier = math.max(1, math.floor(tonumber(parcelTier) or 1))
	local unlocked = math.max(1, math.floor(tonumber(unlockedPlantCount) or 2))
	local rebirthMult = ConfigEconomyAndRetention.GetRebirthCashMultiplier(rebirthCount)

	local ratePerMinute = cfg.BASE_CASH_PER_MINUTE
		+ math.max(0, tier - 1) * cfg.TIER_BONUS_PER_TIER
		+ math.max(0, unlocked - 2) * cfg.PLANT_UNLOCK_BONUS
	local cash = math.max(1, math.round(minutes * ratePerMinute * rebirthMult * armySummary.bonusMult))
	local organParts = math.clamp(math.floor(clampedSeconds / cfg.ORGAN_PART_INTERVAL_SECONDS), 0, cfg.MAX_ORGAN_PARTS)

	return {
		cash = cash,
		organParts = organParts,
		clampedSeconds = math.floor(clampedSeconds),
		armySummary = armySummary,
	}
end

ConfigEconomyAndRetention.LOGIN_CALENDAR_7D = {
	{
		day = 1,
		title = "Jour 1 : Premier Boost",
		icon = "💰",
		rewardCash = 80,
		rewardOrganParts = 0,
		rewardFertilizer = 0,
	},
	{
		day = 2,
		title = "Jour 2 : Pièce d'Organe",
		icon = "⚙️",
		rewardCash = 120,
		rewardOrganParts = 1,
		rewardFertilizer = 0,
	},
	{
		day = 3,
		title = "Jour 3 : Engrais Pro",
		icon = "✨",
		rewardCash = 100,
		rewardOrganParts = 0,
		rewardFertilizer = 2,
	},
	{
		day = 4,
		title = "Jour 4 : Kit du Labo",
		icon = "⚙️",
		rewardCash = 200,
		rewardOrganParts = 2,
		rewardFertilizer = 0,
	},
	{
		day = 5,
		title = "Jour 5 : Graine Rare",
		icon = "🌱",
		rewardCash = 150,
		rewardOrganParts = 0,
		rewardFertilizer = 0,
		rewardSeed = {
			rarity = "Rare",
			plantId = "CactusTungTung",
			category = "FrutigerAero",
			element = "Gel",
			trait = "Aucun",
		},
	},
	{
		day = 6,
		title = "Jour 6 : Réserve d'Organes",
		icon = "⚙️",
		rewardCash = 300,
		rewardOrganParts = 3,
		rewardFertilizer = 0,
	},
	{
		day = 7,
		title = "Jour 7 : Coffre Mythique",
		icon = "👑",
		rewardCash = 500,
		rewardOrganParts = 5,
		rewardFertilizer = 0,
		rewardSeed = {
			rarity = "Mythique",
			plantId = "BombaBrainrot",
			category = "Cyberpunk",
			element = "Brainrot",
			trait = "DoubleTir",
		},
	},
}

return ConfigEconomyAndRetention
