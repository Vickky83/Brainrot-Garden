--!strict
--[[
	================================================================================
	ConfigQuestsAndArena.luau — Quêtes Journalières UTC, Succès & Arène Steal a Seed
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise le pool de quêtes journalières (`DAILY_QUEST_POOL`), le tirage
	    déterministe par jour UTC (`GetDailyQuestsForDay`), les succès permanents
	    (`ACHIEVEMENTS`) et les paramètres de l'arène (`STEAL_ARENA`).
	================================================================================
]]

local ConfigQuestsAndArena = {}

ConfigQuestsAndArena.DAILY_QUEST_COUNT = 3

ConfigQuestsAndArena.DAILY_QUEST_POOL = {
	{
		id = "dq_pull_weeds_15",
		title = "Désherbeur Express",
		description = "Arracher 15 mauvaises herbes dans le Hub.",
		icon = "🌿",
		eventType = "PullWeed",
		mode = "sum",
		target = 15,
		reward = 100,
		isStarterPool = true,
	},
	{
		id = "dq_plant_seeds_10",
		title = "Main Verte Brainrot",
		description = "Planter 10 graines sur ta parcelle.",
		icon = "🌱",
		eventType = "PlantSeed",
		mode = "sum",
		target = 10,
		reward = 80,
		isStarterPool = true,
	},
	{
		id = "dq_survive_wave_3",
		title = "Défenseur du Jardin",
		description = "Survivre à la Vague 3 (ou plus).",
		icon = "🌊",
		eventType = "WaveCleared",
		mode = "max",
		target = 3,
		reward = 150,
		isStarterPool = false,
	},
	{
		id = "dq_mutate_hybrid_1",
		title = "Généticien Fou",
		description = "Muter ou hybrider 1 graine à la Machine.",
		icon = "🧬",
		eventType = "MutateOrHybrid",
		mode = "sum",
		target = 1,
		reward = 140,
		isStarterPool = false,
	},
	{
		id = "dq_water_plants_5",
		title = "Douche Végétale",
		description = "Arroser 5 plantes avec l'Arrosoir.",
		icon = "🚿",
		eventType = "WaterPlant",
		mode = "sum",
		target = 5,
		reward = 90,
		isStarterPool = false,
	},
	{
		id = "dq_harvest_plants_8",
		title = "Récolte Active",
		description = "Récolter 8 fois tes plantes mûres.",
		icon = "☀️",
		eventType = "HarvestPlant",
		mode = "sum",
		target = 8,
		reward = 95,
		isStarterPool = false,
	},
	{
		id = "dq_juice_boost_2",
		title = "Survoltage Végétal",
		description = "Activer 2 fois le Coup de Jus (4 s) en combat.",
		icon = "⚡",
		eventType = "JuiceBoost",
		mode = "sum",
		target = 2,
		reward = 130,
		isStarterPool = false,
	},
	{
		id = "dq_synergy_plant_1",
		title = "Alchimie d'Organes",
		description = "Déployer 1 plante hybride avec une Synergie d'Organes.",
		icon = "🔗",
		eventType = "SynergyGraft",
		mode = "sum",
		target = 1,
		reward = 150,
		isStarterPool = false,
	},
	{
		id = "dq_survive_wave_8",
		title = "Chasseur de Titan",
		description = "Terminer la Vague 8 (ou plus) face au Titan du Chantier.",
		icon = "🚜",
		eventType = "WaveCleared",
		mode = "max",
		target = 8,
		reward = 220,
		isStarterPool = false,
	},
}

ConfigQuestsAndArena.ACHIEVEMENTS = {
	{
		id = "ach_first_hybrid",
		title = "Premier Hybride",
		description = "Créer ton tout premier hybride génétique à la Machine.",
		icon = "🧬",
		statKey = "hybridsCreated",
		eventType = "MutateOrHybrid",
		target = 1,
		reward = 150,
	},
	{
		id = "ach_tier_5",
		title = "Jardin Complet (Palier 5)",
		description = "Débloquer les 5 paliers d'extension de ta parcelle.",
		icon = "🏡",
		statKey = "unlockedParcelTier",
		eventType = "ParcelTier",
		target = 5,
		reward = 350,
	},
	{
		id = "ach_wave_5",
		title = "Tombeur de Boss (Vague 5)",
		description = "Terrasser le Méga-Zombie Boss et terminer la Vague 5.",
		icon = "👑",
		statKey = "bestWave",
		eventType = "WaveCleared",
		target = 5,
		reward = 250,
	},
	{
		id = "ach_weeds_100",
		title = "Maître Désherbeur",
		description = "Arracher un total de 100 mauvaises herbes hurlantes.",
		icon = "🌿",
		statKey = "weedsPulled",
		eventType = "PullWeed",
		target = 100,
		reward = 300,
	},
	{
		id = "ach_gardener_25",
		title = "Botaniste Confirmé",
		description = "Planter 25 graines sur ton terrain de défense.",
		icon = "🌻",
		statKey = "plantsPlanted",
		eventType = "PlantSeed",
		target = 25,
		reward = 180,
	},
	{
		id = "ach_juice_master",
		title = "Maître du Survoltage",
		description = "Activer 10 fois le Coup de Jus (4 s) en vague.",
		icon = "⚡",
		statKey = "juiceBoostsUsed",
		eventType = "JuiceBoost",
		target = 10,
		reward = 220,
	},
	{
		id = "ach_synergy_architect",
		title = "Architecte des Synergies",
		description = "Déployer 5 plantes hybrides dotées d'une Synergie d'Organes.",
		icon = "🔗",
		statKey = "synergiesDeployed",
		eventType = "SynergyGraft",
		target = 5,
		reward = 260,
	},
	{
		id = "ach_wave_10",
		title = "Vétéran du Jardin (Vague 10)",
		description = "Repousser le Titan du Chantier et atteindre la Vague 10.",
		icon = "🚜",
		statKey = "bestWave",
		eventType = "WaveCleared",
		target = 10,
		reward = 450,
	},
	{
		id = "ach_codex_collector",
		title = "Encyclopédie Vivante",
		description = "Débloquer 12 espèces de plantes différentes dans le Codex.",
		icon = "📖",
		statKey = "unlockedPlantsCount",
		eventType = "PlantUnlocked",
		target = 12,
		reward = 320,
	},
}

function ConfigQuestsAndArena.GetUtcDayKey(timestamp: number?): string
	local utc = os.date("!*t", timestamp or os.time()) :: { [string]: any }
	return string.format("%04d-%02d-%02d", tonumber(utc.year) or 2026, tonumber(utc.month) or 1, tonumber(utc.day) or 1)
end

function ConfigQuestsAndArena.GetPreviousUtcDayKey(timestamp: number?): string
	return ConfigQuestsAndArena.GetUtcDayKey((timestamp or os.time()) - 86400)
end

function ConfigQuestsAndArena.GetSecondsUntilUtcReset(timestamp: number?): number
	local nowSec = math.floor(timestamp or os.time())
	return math.max(1, 86400 - (nowSec % 86400))
end

-- Hash 32-bit exact sans débordement IEEE-754 53-bit (multiplicateur 31 + bit32.bxor)
local function hashStringDeterministic(str: string): number
	local h = 5381
	for i = 1, #str do
		h = (h * 33 + string.byte(str, i)) % 2147483647
		h = bit32.bxor(h, bit32.rshift(h, 13))
	end
	return h % 2147483647
end

function ConfigQuestsAndArena.GetDailyQuestsForDay(dayKey: string): { any }
	local seed = hashStringDeterministic(tostring(dayKey or "2026-01-01"))
	local rng = Random.new(seed)
	local function nextRandInt(maxVal: number): number
		return rng:NextInteger(1, math.max(1, maxVal))
	end

	local starters: { any } = {}
	local others: { any } = {}
	for _, q in ipairs(ConfigQuestsAndArena.DAILY_QUEST_POOL) do
		if q.isStarterPool then
			table.insert(starters, q)
		else
			table.insert(others, q)
		end
	end

	local chosen: { any } = {}
	if #starters > 0 then
		local idx = nextRandInt(#starters)
		local picked = table.remove(starters, idx)
		if picked then
			table.insert(chosen, picked)
		end
		-- Ajouter les quêtes restantes des starters dans le pool commun
		for _, rest in ipairs(starters) do
			table.insert(others, rest)
		end
	end

	-- Mélange Fisher-Yates local pour choisir 2 autres quêtes distinctes
	for i = #others, 2, -1 do
		local j = nextRandInt(i)
		others[i], others[j] = others[j], others[i]
	end

	local targetCount = tonumber(ConfigQuestsAndArena.DAILY_QUEST_COUNT) or 3
	for _, q in ipairs(others) do
		if #chosen >= targetCount then
			break
		end
		table.insert(chosen, q)
	end

	return chosen
end

function ConfigQuestsAndArena.GetDailyQuestById(questId: string): any?
	for _, q in ipairs(ConfigQuestsAndArena.DAILY_QUEST_POOL) do
		if q.id == questId then
			return q
		end
	end
	return nil
end

function ConfigQuestsAndArena.GetAchievementById(achId: string): any?
	for _, ach in ipairs(ConfigQuestsAndArena.ACHIEVEMENTS) do
		if ach.id == achId then
			return ach
		end
	end
	return nil
end

ConfigQuestsAndArena.STEAL_ARENA = {
	ARENA_CENTER = Vector3.new(0, 0, -58),
	ARENA_RADIUS = 17,
	SPAWN_INTERVAL = 180,
	EVENT_DURATION = 120,
	STEAL_EXTENSION_MIN_TIME = 25,
	PICKUP_HOLD_DURATION = 0.6,
	PICKUP_MAX_DISTANCE = 11,
	SHOVE_RANGE = 11,
	SHOVE_COOLDOWN = 3.0,
	SHOVE_KNOCKBACK = 42,
	PICKUP_SHIELD_DURATION = 3.5,
	MANUAL_SHIELD_DURATION = 3.0,
	MANUAL_SHIELD_COOLDOWN = 14.0,
	CARRIER_WALK_SPEED = 14.5,
	DEFAULT_WALK_SPEED = 16,
	DELIVERY_CASH_BONUS = 150,
	EXOTIC_CATEGORIES = { "FrutigerAero", "Cyberpunk", "Cristal" },
	BONUS_TRAITS = { "Perforant", "DoubleTir", "Epines", "Magnetique" },
}

return ConfigQuestsAndArena
