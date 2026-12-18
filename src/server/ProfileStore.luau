--!strict

--[[
	============================================================================
	ProfileStore.luau
	----------------------------------------------------------------------------
	Gestionnaire de persistance des profils joueurs (DataStore, assainissement,
	sérialisation canonique, hachage anti-écritures inutiles, Codex, filtrage de
	noms personnalisés, leaderstats, sauvegarde automatique et arrêt propre).

	Ce module isole toute la logique de sauvegarde/chargement de GardenServer :
	  - Protection contre l'écrasement en cas d'échec de lecture DataStore
	    (le drapeau `profileLoadedOk` bloque toute sauvegarde si le chargement a
	    échoué après les tentatives).
	  - Métadonnées RGPD / RTBF (`{ player.UserId }`) conservées sur `UpdateAsync`.
	  - Calcul d'empreinte canonique (`ComputeProfileHash`) pour n'écrire dans
	    le DataStore que lorsque le profil a réellement changé.
	  - Synchronisation de base du Codex (espèces, éléments, traits).
	============================================================================
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig: any = (require :: any)(Shared:WaitForChild("GameConfig"))
local GeneticsSystem: any = (require :: any)(Shared:WaitForChild("GeneticsSystem"))

-- ============================================================================
-- TYPES EXPORTÉS
-- ============================================================================

-- Entrée stockée dans la banque de gènes d'un joueur.
export type GeneEntry = {
	slot: string,
	value: any,
	label: string,
}

-- Graine hybride ou personnalisée détenue par un joueur (inventaire ou butin en attente).
export type CustomSeed = {
	uid: string,
	primaryId: string,
	secondaryId: string?,
	dna: { [string]: any },
	rarity: string,
	category: string?,
	organs: { [string]: string }?,
	customName: string?,
	isFavorite: boolean?,
	recipeId: string?,
	createdAt: number?,
}

-- Entrée compacte d'une plante posée sur parcelle pour la Récolte Hors-Ligne (M4).
export type SavedPlotPlantEntry = {
	p: string,
	s: string?,
	o: { [string]: string }?,
	r: string,
	e: string,
	c: string,
	u: number,
}

-- Paramètres audio & qualité VFX persistés par joueur (Étape 34).
export type PlayerSettings = {
	musicVolume: number,
	sfxVolume: number,
	uiVolume: number,
	muted: boolean,
	vfxQuality: "Eleve" | "Leger",
	lowPerfPromptDismissed: boolean,
}

-- Structure complète du profil joueur persisté dans le DataStore.
export type PlayerProfile = {
	cash: number,
	unlockedPlants: { [string]: boolean },
	unlockedParcelTier: number,
	customSeeds: { CustomSeed },
	pendingSeedLoot: { CustomSeed },
	discoveredRecipes: { [string]: boolean },
	codex: {
		categorySpecies: { [string]: boolean },
		elements: { [string]: boolean },
		traits: { [string]: boolean },
		unlockedTitles: { [string]: boolean },
		activeTitleId: string?,
	},
	geneBank: { GeneEntry },
	bestWave: number,
	autoWaveEnabled: boolean,
	tools: { [string]: boolean },
	inventory: { fertilizer: number },
	dailyQuests: {
		dayKey: string,
		progress: { [string]: number },
		claimed: { [string]: boolean },
	},
	achievements: { [string]: boolean },
	stats: {
		weedsPulled: number,
		hybridsCreated: number,
		plantsPlanted: number,
		plantsWatered: number,
		plantsHarvested: number,
		juiceBoostsUsed: number,
		synergiesDeployed: number,
	},
	-- Rétention, Rebirth & Économie d'Organes (Étape 26)
	organParts: number,
	rebirthCount: number,
	loginStreak: {
		count: number,
		lastClaimDay: string,
	},
	lastOnlineTimestamp: number,
	pendingOfflineCash: number,
	pendingOfflineOrganParts: number,
	pendingOfflineSeconds: number,
	-- Hooks V1.1 Bio-Lab (Option A) : chaque entrée de bioLabQueue a { id: string, kind: string, endsAt: number }
	organInventory: { [string]: number },
	zombieDna: number,
	bioLabQueue: { any },
	-- Progression Tutoriel 60 s (Étape 30 — autoritaire serveur)
	tutorial: {
		completed: boolean,
		step: number,
		plantedSunflower: boolean,
		plantedPisto: boolean,
		bonus1Given: boolean,
		bonus2Given: boolean,
		bonus4Given: boolean,
	},
	-- Préférences audio & qualité VFX (Étape 34 — schéma v3 additif)
	settings: PlayerSettings,
	-- Progression WeedZone anti-inflation (PLAN_10_HERBES_CRIARDES.md)
	weedProgress: {
		dew: number,
		compost: number,
		dnaFragments: number,
		capsuleFragments: number,
		labDiscountVouchers: number,
		ronceRageReady: boolean,
		unlockedPorchDecos: { [string]: boolean },
		organ15mCount: number,
		organ15mResetAt: number,
		fert15mCount: number,
		fert15mResetAt: number,
		capsule1hCount: number,
		capsule1hResetAt: number,
	},
	-- Snapshot armée posée pour la Récolte Hors-Ligne liée à l'armée réelle (M4)
	savedPlotArmy: { SavedPlotPlantEntry },
	-- Structures génériques 0-paywall (0 Robux, 0 statistique combat) pour cosmétiques/confort/pass (M4)
	cosmeticInventory: { [string]: boolean },
	equippedCosmetics: { [string]: string },
	comfortSettings: {
		autoCollectOrbs: boolean,
		reduceCameraShake: boolean,
		compactDamageText: boolean,
	},
	seasonPassProgress: {
		seasonId: string,
		xp: number,
		level: number,
		claimedFree: { [string]: boolean },
	},
	giftFlags: { [string]: boolean },
}

export type InitContext = {
	GameConfig: any?,
	GeneticsSystem: any?,
	getCurrentWaveFn: ((player: Player) -> number?)?,
}

-- ============================================================================
-- CONSTANTES DE CONFIGURATION & CODEX
-- ============================================================================

local DATASTORE_NAME = "BrainrotGardenV1"
local AUTOSAVE_INTERVAL = 60
local DATASTORE_MAX_RETRIES = 3
local MAX_CUSTOM_SEEDS = 12
local MAX_PENDING_LOOT = 6
local RENAME_COOLDOWN = 60
local MAX_CUSTOM_NAME_LENGTH = 24
local MAX_GENE_BANK = 20

local CODEX_CATEGORIES_V1: { string } = if type(GameConfig.AESTHETIC_CATEGORIES_V1) == "table"
	then GameConfig.AESTHETIC_CATEGORIES_V1 :: { string }
	else { "BrainrotCore", "FrutigerAero", "Cyberpunk", "Cristal" }
local CODEX_ACTIVE_ELEMENTS: { string } = { "Feu", "Gel", "Acide", "Brainrot" }
local CODEX_ACTIVE_TRAITS: { string } = { "Perforant", "DoubleTir", "Epines", "Magnetique" }
local CODEX_TITLE_LABELS: { [string]: string } = {
	BrainrotCore = "👑 Maître Brainrot Core",
	FrutigerAero = "🫧 Architecte Frutiger Aero",
	Cyberpunk = "⚡ Netrunner Cyberpunk",
	Cristal = "💎 Seigneur Cristal",
	GrandBotaniste = "🌟 Grand Botaniste Brainrot",
	OperaCritic = "🎭 Critique d'Opéra",
	TruffleKing = "👑 Destituteur de Truffes",
}
local CODEX_DISCOVERY_REWARDS = {
	categorySpecies = 35,
	element = 45,
	trait = 55,
	categoryComplete = 150,
}

-- ============================================================================
-- INITIALISATION DU DATASTORE & ÉTAT INTERNE
-- ============================================================================

local dataStore: DataStore? = nil
do
	local ok, ds = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)
	if ok then
		dataStore = ds
	else
		warn("[ProfileStore] DataStore unavailable (Studio fallback active):", ds)
	end
end

-- Tables d'état en mémoire indexées par Player.
local playerProfiles: { [Player]: PlayerProfile } = {}
local profileLoadedOk: { [Player]: boolean } = {}
local lastSavedHash: { [Player]: string } = {}
local savingPlayers: { [Player]: boolean } = {}
local activeSaveCount = 0

-- Verrou de session DataStore (anti-écrasement inter-serveurs)
local SESSION_LOCK_TIMEOUT = 300
local SERVER_SESSION_ID = if game.JobId ~= "" then game.JobId else ("Studio_" .. tostring(os.time()))

-- Garde-fous pour éviter de démarrer plusieurs boucles ou hooks d'arrêt.
local autosaveStarted = false
local bindToCloseRegistered = false
local getCurrentWaveCallback: ((player: Player) -> number?)? = nil

-- ============================================================================
-- TABLE DU MODULE & EXPOSITION DES CONSTANTES
-- ============================================================================

local ProfileStore = {}

ProfileStore.DATASTORE_NAME = DATASTORE_NAME
ProfileStore.AUTOSAVE_INTERVAL = AUTOSAVE_INTERVAL
ProfileStore.MAX_CUSTOM_SEEDS = MAX_CUSTOM_SEEDS
ProfileStore.MAX_PENDING_LOOT = MAX_PENDING_LOOT
ProfileStore.MAX_GENE_BANK = MAX_GENE_BANK
ProfileStore.MAX_CUSTOM_NAME_LENGTH = MAX_CUSTOM_NAME_LENGTH
ProfileStore.RENAME_COOLDOWN = RENAME_COOLDOWN

ProfileStore.CODEX_CATEGORIES_V1 = CODEX_CATEGORIES_V1
ProfileStore.CODEX_ACTIVE_ELEMENTS = CODEX_ACTIVE_ELEMENTS
ProfileStore.CODEX_ACTIVE_TRAITS = CODEX_ACTIVE_TRAITS
ProfileStore.CODEX_TITLE_LABELS = CODEX_TITLE_LABELS
ProfileStore.CODEX_DISCOVERY_REWARDS = CODEX_DISCOVERY_REWARDS

--[[
	Initialise optionnellement les dépendances injectées (tests ou contexte custom).
	Le module reste autonome dès le `require`, mais `Init` permet de surcharger
	`GameConfig`, `GeneticsSystem` ou le fournisseur de vague courante pour les
	leaderstats.
]]
function ProfileStore.Init(ctx: InitContext?)
	if ctx then
		if ctx.GameConfig ~= nil then
			GameConfig = ctx.GameConfig
			if type(GameConfig.AESTHETIC_CATEGORIES_V1) == "table" then
				CODEX_CATEGORIES_V1 = GameConfig.AESTHETIC_CATEGORIES_V1 :: { string }
				ProfileStore.CODEX_CATEGORIES_V1 = CODEX_CATEGORIES_V1
			end
		end
		if ctx.GeneticsSystem ~= nil then
			GeneticsSystem = ctx.GeneticsSystem
		end
		if ctx.getCurrentWaveFn ~= nil then
			getCurrentWaveCallback = ctx.getCurrentWaveFn
		end
	end
	return ProfileStore
end

-- ============================================================================
-- ACCESSEURS DE L'ÉTAT EN MÉMOIRE DES PROFILS
-- ============================================================================

-- Retourne le profil actif d'un joueur s'il est chargé en mémoire.
function ProfileStore.GetProfile(player: Player): PlayerProfile?
	return playerProfiles[player]
end

-- Enregistre le profil d'un joueur et indique si la lecture DataStore a réussi.
function ProfileStore.SetProfile(player: Player, profile: PlayerProfile, loadedOk: boolean)
	playerProfiles[player] = profile
	profileLoadedOk[player] = loadedOk
end

-- Indique si le profil du joueur a été chargé sans erreur (autorise la sauvegarde).
function ProfileStore.IsProfileLoadedOk(player: Player): boolean
	return profileLoadedOk[player] == true
end

-- Met à jour manuellement l'état de protection d'écriture pour un joueur.
function ProfileStore.SetProfileLoadedOk(player: Player, ok: boolean)
	profileLoadedOk[player] = ok
end

-- Retourne la dernière empreinte JSON sauvegardée connue pour ce joueur.
function ProfileStore.GetLastSavedHash(player: Player): string?
	return lastSavedHash[player]
end

-- Met à jour la dernière empreinte JSON sauvegardée pour ce joueur.
function ProfileStore.SetLastSavedHash(player: Player, hash: string)
	lastSavedHash[player] = hash
end

-- Nettoie toutes les références mémoire associées à un joueur (après sauvegarde finale).
function ProfileStore.RemovePlayer(player: Player)
	playerProfiles[player] = nil
	profileLoadedOk[player] = nil
	lastSavedHash[player] = nil
	savingPlayers[player] = nil
end

-- Retourne la map complète des profils actuellement chargés en mémoire.
function ProfileStore.GetAllProfiles(): { [Player]: PlayerProfile }
	return playerProfiles
end

-- ============================================================================
-- UTILITAIRES CODEX & VALIDATION DE CATÉGORIE
-- ============================================================================

-- Vérifie qu'un identifiant de catégorie esthétique appartient bien à la V1 du Codex.
function ProfileStore.IsValidCodexCategory(catId: any): boolean
	if type(catId) ~= "string" then
		return false
	end
	for _, c in ipairs(CODEX_CATEGORIES_V1) do
		if c == catId then
			return true
		end
	end
	return false
end

-- Synchronise les découvertes de base du Codex à partir des plantes débloquées
-- et des graines possédées (inventaire + butin en attente).
function ProfileStore.SyncBaselineCodex(profile: PlayerProfile)
	local codex = profile.codex
	for plantId, unlocked in pairs(profile.unlockedPlants) do
		if unlocked == true and GameConfig.PLANTS[plantId] ~= nil then
			codex.categorySpecies["BrainrotCore:" .. plantId] = true
		end
	end
	local function scanSeedList(list: { CustomSeed })
		for _, seed in ipairs(list) do
			local cat = if ProfileStore.IsValidCodexCategory(seed.category)
				then tostring(seed.category)
				else "BrainrotCore"
			if GameConfig.PLANTS[seed.primaryId] ~= nil then
				codex.categorySpecies[cat .. ":" .. seed.primaryId] = true
			end
			if type(seed.secondaryId) == "string" and GameConfig.PLANTS[seed.secondaryId] ~= nil then
				codex.categorySpecies[cat .. ":" .. seed.secondaryId] = true
			end
			local dna = seed.dna
			if type(dna) == "table" then
				if type(dna.Element) == "string" and table.find(CODEX_ACTIVE_ELEMENTS, dna.Element) then
					codex.elements[dna.Element] = true
				end
				if type(dna.TraitSpecial) == "string" and table.find(CODEX_ACTIVE_TRAITS, dna.TraitSpecial) then
					codex.traits[dna.TraitSpecial] = true
				end
			end
		end
	end
	scanSeedList(profile.customSeeds)
	scanSeedList(profile.pendingSeedLoot)
end

-- ============================================================================
-- CRÉATION, NETTOYAGE & ASSAINISSEMENT DE PROFIL
-- ============================================================================

-- Crée un profil vierge avec les valeurs par défaut (cash initial, plantes de base, Codex, rétention).
function ProfileStore.CreateDefaultProfile(): PlayerProfile
	local startingOrganParts = if type(GameConfig.ECONOMY) == "table"
		then tonumber(GameConfig.ECONOMY.STARTING_ORGAN_PARTS)
		else nil
	local defaultOrganParts = math.clamp(math.floor(startingOrganParts or 2), 0, 999999)

	local profile: PlayerProfile = {
		cash = tonumber(GameConfig.STARTING_CASH) or 80,
		unlockedPlants = {
			TournesolSkibidi = true,
			PistoSigma = true,
		},
		unlockedParcelTier = 1,
		customSeeds = {},
		pendingSeedLoot = {},
		discoveredRecipes = {},
		codex = {
			categorySpecies = {},
			elements = {},
			traits = {},
			unlockedTitles = {},
			activeTitleId = nil,
		},
		geneBank = {},
		bestWave = 0,
		autoWaveEnabled = false,
		tools = {},
		inventory = {
			fertilizer = 0,
		},
		dailyQuests = {
			dayKey = "",
			progress = {},
			claimed = {},
		},
		achievements = {},
		stats = {
			weedsPulled = 0,
			hybridsCreated = 0,
			plantsPlanted = 0,
			plantsWatered = 0,
			plantsHarvested = 0,
			juiceBoostsUsed = 0,
			synergiesDeployed = 0,
		},
		organParts = defaultOrganParts,
		rebirthCount = 0,
		loginStreak = {
			count = 0,
			lastClaimDay = "",
		},
		lastOnlineTimestamp = os.time(),
		pendingOfflineCash = 0,
		pendingOfflineOrganParts = 0,
		pendingOfflineSeconds = 0,
		organInventory = {},
		zombieDna = 0,
		bioLabQueue = {},
		tutorial = {
			completed = false,
			step = 1,
			plantedSunflower = false,
			plantedPisto = false,
			bonus1Given = false,
			bonus2Given = false,
			bonus4Given = false,
		},
		settings = {
			musicVolume = 0.50,
			sfxVolume = 0.80,
			uiVolume = 0.80,
			muted = false,
			vfxQuality = "Eleve",
			lowPerfPromptDismissed = false,
		},
		weedProgress = {
			dew = 0,
			compost = 0,
			dnaFragments = 0,
			capsuleFragments = 0,
			labDiscountVouchers = 0,
			ronceRageReady = false,
			unlockedPorchDecos = {},
			organ15mCount = 0,
			organ15mResetAt = 0,
			fert15mCount = 0,
			fert15mResetAt = 0,
			capsule1hCount = 0,
			capsule1hResetAt = 0,
		},
		savedPlotArmy = {},
		cosmeticInventory = {
			Porch_Default = true,
			Sign_WoodGW2 = true,
			Title_Gardener = true,
			Pot_Terracotta = true,
		},
		equippedCosmetics = {
			PorchDeco = "Porch_Default",
			PlotSignTheme = "Sign_WoodGW2",
			HudTitle = "Title_Gardener",
			PotStyle = "Pot_Terracotta",
		},
		comfortSettings = {
			autoCollectOrbs = false,
			reduceCameraShake = false,
			compactDamageText = false,
		},
		seasonPassProgress = {
			seasonId = "Saison1_Jardin",
			xp = 0,
			level = 1,
			claimedFree = {},
		},
		giftFlags = {},
	}
	ProfileStore.SyncBaselineCodex(profile)
	return profile
end

-- Vérifie qu'une valeur est un nombre fini (ni NaN ni infini).
local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local MAX_SAVED_PLOT_ARMY = 45
local ARMY_ORGAN_SLOTS = { "Base", "Stem", "Limbs", "Core", "Head", "Hat" }

-- Nettoie et borne une liste d'entrées d'armée posée sur la parcelle (cap 45).
local function sanitizePlotArmyList(rawList: any): { SavedPlotPlantEntry }
	local out: { SavedPlotPlantEntry } = {}
	if type(rawList) ~= "table" then
		return out
	end
	for _, rawEntry in ipairs(rawList) do
		if #out >= MAX_SAVED_PLOT_ARMY then
			break
		end
		if type(rawEntry) == "table" then
			local pId = tostring(rawEntry.p or rawEntry.plantId or "")
			if pId ~= "" and #pId <= 40 then
				local sRaw = rawEntry.s or rawEntry.secondaryId
				local sId = if type(sRaw) == "string" and sRaw ~= "" and #sRaw <= 40 then sRaw else nil
				local organsCopy: { [string]: string }? = nil
				if type(rawEntry.o) == "table" then
					local map: { [string]: string } = {}
					local hasAny = false
					for _, slot in ipairs(ARMY_ORGAN_SLOTS) do
						local sp = rawEntry.o[slot]
						if type(sp) == "string" and sp ~= "" and #sp <= 40 then
							map[slot] = sp
							hasAny = true
						end
					end
					if hasAny then
						organsCopy = map
					end
				end
				local uVal = tonumber(rawEntry.u or rawEntry.upgradeLevel) or 0
				local uClamped = if uVal == uVal and math.abs(uVal) ~= math.huge
					then math.clamp(math.floor(uVal), 0, 20)
					else 0
				table.insert(out, {
					p = pId,
					s = sId,
					o = organsCopy,
					r = tostring(rawEntry.r or rawEntry.rarity or "Commun"):sub(1, 24),
					e = tostring(rawEntry.e or rawEntry.element or "Neutre"):sub(1, 24),
					c = tostring(rawEntry.c or rawEntry.category or "BrainrotCore"):sub(1, 32),
					u = uClamped,
				})
			end
		end
	end
	return out
end

-- Borne un volume dans [0, 1] et le quantifie à 0.01 près pour éviter le bruit DataStore.
local function quantizeSettingVolume(rawVal: any, fallback: number): number
	if not isFiniteNumber(rawVal) then
		return fallback
	end
	local clamped = math.clamp(rawVal :: number, 0, 1)
	return math.round(clamped * 100) / 100
end

-- Retourne le nombre maximal de graines personnalisées selon le rang de Rebirth du joueur.
function ProfileStore.GetMaxCustomSeeds(profile: any): number
	local r = if type(profile) == "table" then math.max(0, math.floor(tonumber(profile.rebirthCount) or 0)) else 0
	local cfg = GameConfig.REBIRTH_CONFIG
	local baseSlots = if type(cfg) == "table" and tonumber(cfg.BASE_CUSTOM_SEED_SLOTS)
		then math.floor(tonumber(cfg.BASE_CUSTOM_SEED_SLOTS) :: number)
		else MAX_CUSTOM_SEEDS
	local perRebirth = if type(cfg) == "table" and tonumber(cfg.CUSTOM_SEED_SLOTS_PER_REBIRTH)
		then math.floor(tonumber(cfg.CUSTOM_SEED_SLOTS_PER_REBIRTH) :: number)
		else 2
	local maxSlots = if type(cfg) == "table" and tonumber(cfg.MAX_CUSTOM_SEED_SLOTS)
		then math.floor(tonumber(cfg.MAX_CUSTOM_SEED_SLOTS) :: number)
		else 24
	return math.clamp(baseSlots + r * perRebirth, baseSlots, math.max(baseSlots, maxSlots))
end

-- Calcule et cumule la récolte hors-ligne au moment de la connexion si l'absence atteint le seuil minimal.
function ProfileStore.ComputeOfflineHarvestOnJoin(profile: any, nowTimestamp: number?): boolean
	if type(profile) ~= "table" then
		return false
	end
	local now = if isFiniteNumber(nowTimestamp) and (nowTimestamp :: number) > 0
		then math.floor(nowTimestamp :: number)
		else os.time()

	local cfg = if type(GameConfig.OFFLINE_HARVEST_CONFIG) == "table" then GameConfig.OFFLINE_HARVEST_CONFIG else nil
	local minAway = if cfg and tonumber(cfg.MIN_AWAY_SECONDS) then tonumber(cfg.MIN_AWAY_SECONDS) :: number else 120
	local maxAway = if cfg and tonumber(cfg.MAX_AWAY_SECONDS) then tonumber(cfg.MAX_AWAY_SECONDS) :: number else 28800
	local maxOrganParts = if cfg and tonumber(cfg.MAX_ORGAN_PARTS) then tonumber(cfg.MAX_ORGAN_PARTS) :: number else 2

	local lastTs = math.floor(tonumber(profile.lastOnlineTimestamp) or 0)
	local elapsed = now - lastTs

	if lastTs > 0 and elapsed >= minAway then
		local unlockedCount = 0
		if type(profile.unlockedPlants) == "table" then
			for plantId, unlocked in pairs(profile.unlockedPlants) do
				if unlocked == true and GameConfig.PLANTS[plantId] ~= nil then
					unlockedCount += 1
				end
			end
		end
		unlockedCount = math.max(1, unlockedCount)

		local result: { [string]: any }
		if type(GameConfig.ComputeOfflineHarvest) == "function" then
			result = GameConfig.ComputeOfflineHarvest(
				elapsed,
				profile.unlockedParcelTier or 1,
				unlockedCount,
				profile.rebirthCount or 0,
				profile.savedPlotArmy
			)
		else
			result = { cash = 0, organParts = 0, clampedSeconds = math.min(elapsed, maxAway) }
		end

		local gainCash = math.max(0, math.floor(tonumber(result.cash) or 0))
		local gainParts = math.max(0, math.floor(tonumber(result.organParts) or 0))
		local gainSeconds = math.max(0, math.floor(tonumber(result.clampedSeconds) or math.min(elapsed, maxAway)))

		profile.pendingOfflineCash =
			math.clamp(math.floor(tonumber(profile.pendingOfflineCash) or 0) + gainCash, 0, 999999)
		profile.pendingOfflineOrganParts =
			math.clamp(math.floor(tonumber(profile.pendingOfflineOrganParts) or 0) + gainParts, 0, maxOrganParts)
		profile.pendingOfflineSeconds =
			math.clamp(math.floor(tonumber(profile.pendingOfflineSeconds) or 0) + gainSeconds, 0, maxAway)
		profile.lastOnlineTimestamp = now
		return gainCash > 0 or gainParts > 0
	end

	profile.lastOnlineTimestamp = now
	return false
end

-- Supprime les caractères de contrôle et les espaces de début/fin sur une seule ligne.
function ProfileStore.TrimAndSingleLine(text: string): string
	local cleaned = string.gsub(text, "[%c]+", " ")
	cleaned = string.gsub(cleaned, "^%s+", "")
	cleaned = string.gsub(cleaned, "%s+$", "")
	return cleaned
end

-- Valide et reconstruit une entrée de graine personnalisée à partir de données brutes.
function ProfileStore.SanitizeSeedRecord(seed: any): CustomSeed?
	if type(seed) ~= "table" then
		return nil
	end
	local primaryId = seed.primaryId or seed.plantId
	if type(primaryId) ~= "string" or GameConfig.PLANTS[primaryId] == nil then
		return nil
	end
	local dnaSrc = if type(seed.dna) == "table" then seed.dna elseif type(seed.genes) == "table" then seed.genes else nil
	local rawName = if type(seed.customName) == "string" then ProfileStore.TrimAndSingleLine(seed.customName) else nil
	if rawName and #rawName > MAX_CUSTOM_NAME_LENGTH then
		rawName = string.sub(rawName, 1, MAX_CUSTOM_NAME_LENGTH)
	end
	if rawName == "" then
		rawName = nil
	end
	local instance =
		GeneticsSystem.CreateSeedInstance(primaryId, dnaSrc, seed.secondaryId, seed.uid, seed.category, seed.organs, {
			customName = rawName,
			isFavorite = (seed.isFavorite == true),
			recipeId = if type(seed.recipeId) == "string" then seed.recipeId else nil,
		}) :: CustomSeed
	if isFiniteNumber(seed.createdAt) and seed.createdAt > 0 then
		instance.createdAt = math.floor(seed.createdAt)
	end
	return instance
end

-- Assainit un profil lu depuis le DataStore en appliquant toutes les bornes et
-- valeurs par défaut attendues.
function ProfileStore.SanitizeProfile(raw: any): PlayerProfile
	local profile = ProfileStore.CreateDefaultProfile()
	if type(raw) ~= "table" then
		return profile
	end

	if isFiniteNumber(raw.cash) and raw.cash >= 0 then
		profile.cash = math.min(math.floor(raw.cash), 999999999)
	end

	if type(raw.unlockedPlants) == "table" then
		for plantId, unlocked in pairs(raw.unlockedPlants) do
			if type(plantId) == "string" and unlocked == true and GameConfig.PLANTS[plantId] ~= nil then
				profile.unlockedPlants[plantId] = true
			end
		end
	end
	profile.unlockedPlants.TournesolSkibidi = true
	profile.unlockedPlants.PistoSigma = true

	if isFiniteNumber(raw.unlockedParcelTier) and raw.unlockedParcelTier >= 1 then
		local maxTier = if type(GameConfig.PARCEL_TIERS) == "table" then #GameConfig.PARCEL_TIERS else 5
		profile.unlockedParcelTier = math.clamp(math.floor(raw.unlockedParcelTier), 1, math.max(1, maxTier))
	end

	if isFiniteNumber(raw.bestWave) and raw.bestWave >= 0 then
		profile.bestWave = math.floor(raw.bestWave)
	end
	profile.autoWaveEnabled = raw.autoWaveEnabled == true

	-- IMPORTANT : sanitiser rebirthCount AVANT customSeeds pour appliquer la vraie capacité d'inventaire
	local maxRebirth = if type(GameConfig.REBIRTH_CONFIG) == "table"
			and tonumber(GameConfig.REBIRTH_CONFIG.MAX_REBIRTH)
		then math.max(0, math.floor(tonumber(GameConfig.REBIRTH_CONFIG.MAX_REBIRTH) :: number))
		else 10
	if isFiniteNumber(raw.rebirthCount) and raw.rebirthCount >= 0 then
		profile.rebirthCount = math.clamp(math.floor(raw.rebirthCount), 0, maxRebirth)
	end

	if isFiniteNumber(raw.organParts) and raw.organParts >= 0 then
		profile.organParts = math.clamp(math.floor(raw.organParts), 0, 999999)
	end

	if type(raw.loginStreak) == "table" then
		if isFiniteNumber(raw.loginStreak.count) and raw.loginStreak.count >= 0 then
			profile.loginStreak.count = math.clamp(math.floor(raw.loginStreak.count), 0, 999999)
		end
		if type(raw.loginStreak.lastClaimDay) == "string" then
			local dayStr = ProfileStore.TrimAndSingleLine(raw.loginStreak.lastClaimDay)
			if #dayStr <= 16 then
				profile.loginStreak.lastClaimDay = dayStr
			end
		end
	end

	if isFiniteNumber(raw.lastOnlineTimestamp) and raw.lastOnlineTimestamp >= 0 then
		profile.lastOnlineTimestamp = math.floor(raw.lastOnlineTimestamp)
	end

	if isFiniteNumber(raw.pendingOfflineCash) and raw.pendingOfflineCash >= 0 then
		profile.pendingOfflineCash = math.clamp(math.floor(raw.pendingOfflineCash), 0, 999999)
	end
	if isFiniteNumber(raw.pendingOfflineOrganParts) and raw.pendingOfflineOrganParts >= 0 then
		profile.pendingOfflineOrganParts = math.clamp(math.floor(raw.pendingOfflineOrganParts), 0, 10)
	end
	if isFiniteNumber(raw.pendingOfflineSeconds) and raw.pendingOfflineSeconds >= 0 then
		profile.pendingOfflineSeconds = math.clamp(math.floor(raw.pendingOfflineSeconds), 0, 86400)
	end

	local maxCustomSeeds = ProfileStore.GetMaxCustomSeeds(profile)
	if type(raw.customSeeds) == "table" then
		for _, seed in ipairs(raw.customSeeds) do
			if #profile.customSeeds >= maxCustomSeeds then
				break
			end
			local instance = ProfileStore.SanitizeSeedRecord(seed)
			if instance then
				table.insert(profile.customSeeds, instance)
			end
		end
	end

	if type(raw.pendingSeedLoot) == "table" then
		for _, seed in ipairs(raw.pendingSeedLoot) do
			if #profile.pendingSeedLoot >= MAX_PENDING_LOOT then
				break
			end
			local instance = ProfileStore.SanitizeSeedRecord(seed)
			if instance then
				table.insert(profile.pendingSeedLoot, instance)
			end
		end
	end

	if type(raw.discoveredRecipes) == "table" then
		for recipeId, unlocked in pairs(raw.discoveredRecipes) do
			if
				type(recipeId) == "string"
				and unlocked == true
				and GeneticsSystem.GetSpecialRecipeById(recipeId) ~= nil
			then
				profile.discoveredRecipes[recipeId] = true
			end
		end
	end

	if type(raw.codex) == "table" then
		if type(raw.codex.categorySpecies) == "table" then
			for key, unlocked in pairs(raw.codex.categorySpecies) do
				if type(key) == "string" and unlocked == true then
					local catPart, plantPart = string.match(key, "^([^:]+):([^:]+)$")
					if
						catPart
						and plantPart
						and ProfileStore.IsValidCodexCategory(catPart)
						and GameConfig.PLANTS[plantPart] ~= nil
					then
						profile.codex.categorySpecies[key] = true
					end
				end
			end
		end
		if type(raw.codex.elements) == "table" then
			for elem, unlocked in pairs(raw.codex.elements) do
				if type(elem) == "string" and unlocked == true and table.find(CODEX_ACTIVE_ELEMENTS, elem) then
					profile.codex.elements[elem] = true
				end
			end
		end
		if type(raw.codex.traits) == "table" then
			for tr, unlocked in pairs(raw.codex.traits) do
				if type(tr) == "string" and unlocked == true and table.find(CODEX_ACTIVE_TRAITS, tr) then
					profile.codex.traits[tr] = true
				end
			end
		end
		if type(raw.codex.unlockedTitles) == "table" then
			for tId, unlocked in pairs(raw.codex.unlockedTitles) do
				if type(tId) == "string" and unlocked == true and CODEX_TITLE_LABELS[tId] ~= nil then
					profile.codex.unlockedTitles[tId] = true
				end
			end
		end
		if
			type(raw.codex.activeTitleId) == "string"
			and profile.codex.unlockedTitles[raw.codex.activeTitleId] == true
		then
			profile.codex.activeTitleId = raw.codex.activeTitleId
		end
	end

	ProfileStore.SyncBaselineCodex(profile)

	if type(raw.geneBank) == "table" then
		for _, gene in ipairs(raw.geneBank) do
			if #profile.geneBank >= MAX_GENE_BANK then
				break
			end
			if
				type(gene) == "table"
				and type(gene.slot) == "string"
				and table.find(GeneticsSystem.GENE_SLOTS, gene.slot) ~= nil
			then
				local val = gene.value
				local validVal = false
				if gene.slot == "Element" then
					validVal = type(val) == "string" and table.find(GeneticsSystem.ELEMENTS, val) ~= nil
				elseif gene.slot == "TraitSpecial" then
					validVal = type(val) == "string" and table.find(GeneticsSystem.TRAITS, val) ~= nil
				else
					if isFiniteNumber(val) then
						val = math.clamp(math.floor(val), 1, 5)
						validVal = true
					end
				end
				if validVal then
					table.insert(profile.geneBank, {
						slot = gene.slot,
						value = val,
						label = tostring(gene.label or GeneticsSystem.GetGeneLabel(gene.slot, val)),
					})
				end
			end
		end
	end

	if type(raw.tools) == "table" then
		local allowedTools = if type(GameConfig.GARDEN_TOOLS) == "table" then GameConfig.GARDEN_TOOLS else nil
		for toolId, owned in pairs(raw.tools) do
			if
				type(toolId) == "string"
				and #toolId <= 48
				and owned == true
				and (not allowedTools or allowedTools[toolId] ~= nil)
			then
				profile.tools[toolId] = true
			end
		end
	end

	if
		type(raw.inventory) == "table"
		and isFiniteNumber(raw.inventory.fertilizer)
		and raw.inventory.fertilizer >= 0
	then
		profile.inventory.fertilizer = math.clamp(math.floor(raw.inventory.fertilizer), 0, 999)
	end

	if type(raw.dailyQuests) == "table" then
		if type(raw.dailyQuests.dayKey) == "string" and #raw.dailyQuests.dayKey <= 16 then
			profile.dailyQuests.dayKey = raw.dailyQuests.dayKey
		end
		if type(raw.dailyQuests.progress) == "table" then
			local qCount = 0
			for qId, val in pairs(raw.dailyQuests.progress) do
				if qCount >= 32 then
					break
				end
				if type(qId) == "string" and #qId <= 48 and isFiniteNumber(val) and val >= 0 then
					profile.dailyQuests.progress[qId] = math.min(math.floor(val), 999999)
					qCount += 1
				end
			end
		end
		if type(raw.dailyQuests.claimed) == "table" then
			local cCount = 0
			for qId, claimed in pairs(raw.dailyQuests.claimed) do
				if cCount >= 32 then
					break
				end
				if type(qId) == "string" and #qId <= 48 and claimed == true then
					profile.dailyQuests.claimed[qId] = true
					cCount += 1
				end
			end
		end
	end

	if type(raw.achievements) == "table" then
		local aCount = 0
		for achId, unlocked in pairs(raw.achievements) do
			if aCount >= 64 then
				break
			end
			if type(achId) == "string" and #achId <= 48 and unlocked == true then
				profile.achievements[achId] = true
				aCount += 1
			end
		end
	end

	if type(raw.stats) == "table" then
		local statKeys = {
			"weedsPulled",
			"hybridsCreated",
			"plantsPlanted",
			"plantsWatered",
			"plantsHarvested",
			"juiceBoostsUsed",
			"synergiesDeployed",
		}
		for _, sk in ipairs(statKeys) do
			if isFiniteNumber(raw.stats[sk]) and raw.stats[sk] >= 0 then
				(profile.stats :: any)[sk] = math.min(math.floor(raw.stats[sk]), 999999999)
			end
		end
	end

	-- Hooks V1.1 Bio-Lab (Option A)
	if type(raw.organInventory) == "table" then
		local countKeys = 0
		for key, qtyVal in pairs(raw.organInventory) do
			if countKeys >= 64 then
				break
			end
			if type(key) == "string" and key ~= "" and #key <= 48 and isFiniteNumber(qtyVal) then
				local qty = math.floor(qtyVal)
				if qty >= 1 then
					profile.organInventory[key] = math.clamp(qty, 1, 999)
					countKeys += 1
				end
			end
		end
	end

	if isFiniteNumber(raw.zombieDna) and raw.zombieDna >= 0 then
		profile.zombieDna = math.clamp(math.floor(raw.zombieDna), 0, 999999)
	end

	if type(raw.bioLabQueue) == "table" then
		for _, entry in ipairs(raw.bioLabQueue) do
			if #profile.bioLabQueue >= 8 then
				break
			end
			if
				type(entry) == "table"
				and type(entry.id) == "string"
				and entry.id ~= ""
				and #entry.id <= 48
				and type(entry.kind) == "string"
				and entry.kind ~= ""
				and #entry.kind <= 48
				and isFiniteNumber(entry.endsAt)
				and entry.endsAt >= 0
			then
				table.insert(profile.bioLabQueue, {
					id = entry.id,
					kind = entry.kind,
					endsAt = math.floor(entry.endsAt),
				})
			end
		end
	end

	-- Progression Tutoriel 60 s (Étape 30) : auto-complété pour les joueurs déjà avancés
	if type(raw.tutorial) == "table" then
		local t = raw.tutorial
		profile.tutorial.completed = t.completed == true
		if isFiniteNumber(t.step) then
			profile.tutorial.step = math.clamp(math.floor(t.step), 1, 5)
		end
		profile.tutorial.plantedSunflower = t.plantedSunflower == true
		profile.tutorial.plantedPisto = t.plantedPisto == true
		profile.tutorial.bonus1Given = t.bonus1Given == true
		profile.tutorial.bonus2Given = t.bonus2Given == true
		profile.tutorial.bonus4Given = t.bonus4Given == true
	end

	-- Progression WeedZone (Rosée, Compost, Fragments, plafonds 15m/1h)
	if type(raw.weedProgress) == "table" then
		local wp = raw.weedProgress
		if isFiniteNumber(wp.dew) then
			profile.weedProgress.dew = math.clamp(math.floor(wp.dew), 0, 3)
		end
		if isFiniteNumber(wp.compost) then
			profile.weedProgress.compost = math.clamp(math.floor(wp.compost), 0, 10)
		end
		if isFiniteNumber(wp.dnaFragments) then
			profile.weedProgress.dnaFragments = math.clamp(math.floor(wp.dnaFragments), 0, 20)
		end
		if isFiniteNumber(wp.capsuleFragments) then
			profile.weedProgress.capsuleFragments = math.clamp(math.floor(wp.capsuleFragments), 0, 20)
		end
		if isFiniteNumber(wp.labDiscountVouchers) then
			profile.weedProgress.labDiscountVouchers = math.clamp(math.floor(wp.labDiscountVouchers), 0, 10)
		end
		profile.weedProgress.ronceRageReady = wp.ronceRageReady == true
		if type(wp.unlockedPorchDecos) == "table" then
			local dCount = 0
			for decoId, owned in pairs(wp.unlockedPorchDecos) do
				if dCount >= 16 then
					break
				end
				if type(decoId) == "string" and #decoId <= 48 and owned == true then
					profile.weedProgress.unlockedPorchDecos[decoId] = true
					dCount += 1
				end
			end
		end
		if isFiniteNumber(wp.organ15mCount) then
			profile.weedProgress.organ15mCount = math.clamp(math.floor(wp.organ15mCount), 0, 999)
		end
		if isFiniteNumber(wp.organ15mResetAt) and wp.organ15mResetAt >= 0 then
			profile.weedProgress.organ15mResetAt = math.floor(wp.organ15mResetAt)
		end
		if isFiniteNumber(wp.fert15mCount) then
			profile.weedProgress.fert15mCount = math.clamp(math.floor(wp.fert15mCount), 0, 99)
		end
		if isFiniteNumber(wp.fert15mResetAt) and wp.fert15mResetAt >= 0 then
			profile.weedProgress.fert15mResetAt = math.floor(wp.fert15mResetAt)
		end
		if isFiniteNumber(wp.capsule1hCount) then
			profile.weedProgress.capsule1hCount = math.clamp(math.floor(wp.capsule1hCount), 0, 99)
		end
		if isFiniteNumber(wp.capsule1hResetAt) and wp.capsule1hResetAt >= 0 then
			profile.weedProgress.capsule1hResetAt = math.floor(wp.capsule1hResetAt)
		end
	end
	if
		profile.tutorial.completed
		or profile.bestWave >= 1
		or profile.stats.hybridsCreated >= 1
		or profile.rebirthCount >= 1
	then
		profile.tutorial.completed = true
		profile.tutorial.step = 5
	end

	-- Préférences audio & qualité VFX (Étape 34)
	if type(raw.settings) == "table" then
		local s = raw.settings
		profile.settings.musicVolume = quantizeSettingVolume(s.musicVolume, 0.50)
		profile.settings.sfxVolume = quantizeSettingVolume(s.sfxVolume, 0.80)
		profile.settings.uiVolume = quantizeSettingVolume(s.uiVolume, 0.80)
		profile.settings.muted = s.muted == true
		profile.settings.vfxQuality = if s.vfxQuality == "Leger" then "Leger" else "Eleve"
		profile.settings.lowPerfPromptDismissed = s.lowPerfPromptDismissed == true
	end

	-- Snapshot armée posée pour la Récolte Hors-Ligne (M4)
	if type(raw.savedPlotArmy) == "table" then
		profile.savedPlotArmy = sanitizePlotArmyList(raw.savedPlotArmy)
	end

	-- Structures génériques 0-paywall : cosmétiques, confort, pass gratuit, drapeaux cadeaux
	if type(raw.cosmeticInventory) == "table" then
		local count = 0
		for itemId, owned in pairs(raw.cosmeticInventory) do
			if count >= 64 then
				break
			end
			if type(itemId) == "string" and itemId ~= "" and #itemId <= 48 and owned == true then
				profile.cosmeticInventory[itemId] = true
				count += 1
			end
		end
	end
	if type(raw.equippedCosmetics) == "table" then
		local count = 0
		for slotId, itemId in pairs(raw.equippedCosmetics) do
			if count >= 16 then
				break
			end
			if
				type(slotId) == "string"
				and slotId ~= ""
				and #slotId <= 32
				and type(itemId) == "string"
				and #itemId <= 48
			then
				profile.equippedCosmetics[slotId] = itemId
				count += 1
			end
		end
	end
	if type(raw.comfortSettings) == "table" then
		profile.comfortSettings.autoCollectOrbs = raw.comfortSettings.autoCollectOrbs == true
		profile.comfortSettings.reduceCameraShake = raw.comfortSettings.reduceCameraShake == true
		profile.comfortSettings.compactDamageText = raw.comfortSettings.compactDamageText == true
	end
	if type(raw.seasonPassProgress) == "table" then
		local sp = raw.seasonPassProgress
		if type(sp.seasonId) == "string" and sp.seasonId ~= "" and #sp.seasonId <= 48 then
			profile.seasonPassProgress.seasonId = sp.seasonId
		end
		if isFiniteNumber(sp.xp) and sp.xp >= 0 then
			profile.seasonPassProgress.xp = math.clamp(math.floor(sp.xp), 0, 9999999)
		end
		if isFiniteNumber(sp.level) and sp.level >= 1 then
			profile.seasonPassProgress.level = math.clamp(math.floor(sp.level), 1, 100)
		end
		if type(sp.claimedFree) == "table" then
			local cCount = 0
			for tierKey, claimed in pairs(sp.claimedFree) do
				if cCount >= 100 then
					break
				end
				if type(tierKey) == "string" and tierKey ~= "" and #tierKey <= 32 and claimed == true then
					profile.seasonPassProgress.claimedFree[tierKey] = true
					cCount += 1
				end
			end
		end
	end
	if type(raw.giftFlags) == "table" then
		local gCount = 0
		for flagKey, flagVal in pairs(raw.giftFlags) do
			if gCount >= 64 then
				break
			end
			if type(flagKey) == "string" and flagKey ~= "" and #flagKey <= 48 and flagVal == true then
				profile.giftFlags[flagKey] = true
				gCount += 1
			end
		end
	end

	return profile
end

-- ============================================================================
-- SÉRIALISATION & EMPREINTE CANONIQUE
-- ============================================================================

-- Sérialise une liste de graines personnalisées dans un format compatible DataStore.
function ProfileStore.SerializeSeedList(list: { CustomSeed }): { any }
	local out: { any } = {}
	for _, seed in ipairs(list) do
		local dna = seed.dna or {}
		table.insert(out, {
			uid = tostring(seed.uid or ""),
			primaryId = tostring(seed.primaryId or "PistoSigma"),
			secondaryId = if type(seed.secondaryId) == "string" and seed.secondaryId ~= ""
				then seed.secondaryId
				else nil,
			dna = {
				Degats = tonumber(dna.Degats) or 1,
				Cadence = tonumber(dna.Cadence) or 1,
				Vitalite = tonumber(dna.Vitalite) or 1,
				Rendement = tonumber(dna.Rendement) or 1,
				Element = tostring(dna.Element or "Neutre"),
				TraitSpecial = tostring(dna.TraitSpecial or "Aucun"),
			},
			rarity = tostring(seed.rarity or "Commun"),
			category = tostring(seed.category or "BrainrotCore"),
			organs = GeneticsSystem.NormalizeOrgans(seed.primaryId, seed.organs),
			customName = if type(seed.customName) == "string" and seed.customName ~= "" then seed.customName else nil,
			isFavorite = seed.isFavorite == true,
			recipeId = if type(seed.recipeId) == "string" and seed.recipeId ~= "" then seed.recipeId else nil,
			createdAt = tonumber(seed.createdAt) or 0,
		})
	end
	return out
end

-- Construit un instantané sérialisable (schéma v3) prêt pour le DataStore.
function ProfileStore.SerializeProfile(profile: PlayerProfile): { [string]: any }
	local unlockedPlantsCopy: { [string]: boolean } = {}
	for plantId, unlocked in pairs(profile.unlockedPlants) do
		if type(plantId) == "string" and unlocked == true then
			unlockedPlantsCopy[plantId] = true
		end
	end

	local customSeedsCopy = ProfileStore.SerializeSeedList(profile.customSeeds)
	local pendingSeedLootCopy = ProfileStore.SerializeSeedList(profile.pendingSeedLoot)

	local discoveredRecipesCopy: { [string]: boolean } = {}
	for recipeId, unlocked in pairs(profile.discoveredRecipes) do
		if type(recipeId) == "string" and unlocked == true then
			discoveredRecipesCopy[recipeId] = true
		end
	end

	local geneBankCopy: { any } = {}
	for _, gene in ipairs(profile.geneBank) do
		table.insert(geneBankCopy, {
			slot = tostring(gene.slot or "Degats"),
			value = gene.value,
			label = tostring(gene.label or ""),
		})
	end

	local toolsCopy: { [string]: boolean } = {}
	for toolId, owned in pairs(profile.tools) do
		if type(toolId) == "string" and owned == true then
			toolsCopy[toolId] = true
		end
	end

	local achievementsCopy: { [string]: boolean } = {}
	for achId, unlocked in pairs(profile.achievements) do
		if type(achId) == "string" and unlocked == true then
			achievementsCopy[achId] = true
		end
	end

	local dailyProgressCopy: { [string]: number } = {}
	for qId, val in pairs(profile.dailyQuests.progress) do
		if type(qId) == "string" and type(val) == "number" then
			dailyProgressCopy[qId] = math.max(0, math.floor(val))
		end
	end

	local dailyClaimedCopy: { [string]: boolean } = {}
	for qId, claimed in pairs(profile.dailyQuests.claimed) do
		if type(qId) == "string" and claimed == true then
			dailyClaimedCopy[qId] = true
		end
	end

	local codexCatSpeciesCopy: { [string]: boolean } = {}
	for k, v in pairs(profile.codex.categorySpecies) do
		if type(k) == "string" and v == true then
			codexCatSpeciesCopy[k] = true
		end
	end
	local codexElemsCopy: { [string]: boolean } = {}
	for k, v in pairs(profile.codex.elements) do
		if type(k) == "string" and v == true then
			codexElemsCopy[k] = true
		end
	end
	local codexTraitsCopy: { [string]: boolean } = {}
	for k, v in pairs(profile.codex.traits) do
		if type(k) == "string" and v == true then
			codexTraitsCopy[k] = true
		end
	end
	local codexTitlesCopy: { [string]: boolean } = {}
	for k, v in pairs(profile.codex.unlockedTitles) do
		if type(k) == "string" and v == true then
			codexTitlesCopy[k] = true
		end
	end

	local organInventoryCopy: { [string]: number } = {}
	if type(profile.organInventory) == "table" then
		local countKeys = 0
		for k, v in pairs(profile.organInventory) do
			if countKeys >= 64 then
				break
			end
			if type(k) == "string" and k ~= "" and #k <= 48 and isFiniteNumber(v) then
				local qty = math.floor(v)
				if qty >= 1 then
					organInventoryCopy[k] = math.clamp(qty, 1, 999)
					countKeys += 1
				end
			end
		end
	end

	local bioLabQueueCopy: { any } = {}
	if type(profile.bioLabQueue) == "table" then
		for _, entry in ipairs(profile.bioLabQueue) do
			if #bioLabQueueCopy >= 8 then
				break
			end
			if
				type(entry) == "table"
				and type(entry.id) == "string"
				and entry.id ~= ""
				and #entry.id <= 48
				and type(entry.kind) == "string"
				and entry.kind ~= ""
				and #entry.kind <= 48
				and isFiniteNumber(entry.endsAt)
				and entry.endsAt >= 0
			then
				table.insert(bioLabQueueCopy, {
					id = entry.id,
					kind = entry.kind,
					endsAt = math.floor(entry.endsAt),
				})
			end
		end
	end

	local rawSettings: any = if type(profile.settings) == "table" then profile.settings else {}
	local settingsCopy = {
		musicVolume = quantizeSettingVolume(rawSettings.musicVolume, 0.50),
		sfxVolume = quantizeSettingVolume(rawSettings.sfxVolume, 0.80),
		uiVolume = quantizeSettingVolume(rawSettings.uiVolume, 0.80),
		muted = rawSettings.muted == true,
		vfxQuality = if rawSettings.vfxQuality == "Leger" then "Leger" else "Eleve",
		lowPerfPromptDismissed = rawSettings.lowPerfPromptDismissed == true,
	}

	local maxRebirth = if type(GameConfig.REBIRTH_CONFIG) == "table"
			and tonumber(GameConfig.REBIRTH_CONFIG.MAX_REBIRTH)
		then math.max(0, math.floor(tonumber(GameConfig.REBIRTH_CONFIG.MAX_REBIRTH) :: number))
		else 10
	local maxTier = if type(GameConfig.PARCEL_TIERS) == "table" then #GameConfig.PARCEL_TIERS else 5
	return {
		schemaVersion = 3,
		cash = math.max(0, math.floor(profile.cash)),
		unlockedPlants = unlockedPlantsCopy,
		unlockedParcelTier = math.clamp(math.floor(profile.unlockedParcelTier), 1, math.max(1, maxTier)),
		bestWave = math.max(0, math.floor(profile.bestWave)),
		autoWaveEnabled = profile.autoWaveEnabled == true,
		customSeeds = customSeedsCopy,
		pendingSeedLoot = pendingSeedLootCopy,
		discoveredRecipes = discoveredRecipesCopy,
		codex = {
			categorySpecies = codexCatSpeciesCopy,
			elements = codexElemsCopy,
			traits = codexTraitsCopy,
			unlockedTitles = codexTitlesCopy,
			activeTitleId = profile.codex.activeTitleId,
		},
		geneBank = geneBankCopy,
		tools = toolsCopy,
		inventory = {
			fertilizer = math.max(0, math.floor(profile.inventory.fertilizer or 0)),
		},
		dailyQuests = {
			dayKey = tostring(profile.dailyQuests.dayKey or ""),
			progress = dailyProgressCopy,
			claimed = dailyClaimedCopy,
		},
		achievements = achievementsCopy,
		stats = {
			weedsPulled = math.max(0, math.floor(profile.stats.weedsPulled or 0)),
			hybridsCreated = math.max(0, math.floor(profile.stats.hybridsCreated or 0)),
			plantsPlanted = math.max(0, math.floor(profile.stats.plantsPlanted or 0)),
			plantsWatered = math.max(0, math.floor(profile.stats.plantsWatered or 0)),
			plantsHarvested = math.max(0, math.floor(profile.stats.plantsHarvested or 0)),
			juiceBoostsUsed = math.max(0, math.floor(profile.stats.juiceBoostsUsed or 0)),
			synergiesDeployed = math.max(0, math.floor(profile.stats.synergiesDeployed or 0)),
		},
		organParts = math.clamp(math.floor(tonumber(profile.organParts) or 0), 0, 999999),
		rebirthCount = math.clamp(math.floor(tonumber(profile.rebirthCount) or 0), 0, maxRebirth),
		loginStreak = {
			count = math.max(0, math.floor(tonumber(profile.loginStreak and profile.loginStreak.count) or 0)),
			lastClaimDay = tostring((profile.loginStreak and profile.loginStreak.lastClaimDay) or ""),
		},
		lastOnlineTimestamp = os.time(),
		pendingOfflineCash = math.clamp(math.floor(tonumber(profile.pendingOfflineCash) or 0), 0, 999999),
		pendingOfflineOrganParts = math.clamp(math.floor(tonumber(profile.pendingOfflineOrganParts) or 0), 0, 10),
		pendingOfflineSeconds = math.clamp(math.floor(tonumber(profile.pendingOfflineSeconds) or 0), 0, 86400),
		organInventory = organInventoryCopy,
		zombieDna = math.clamp(math.floor(tonumber(profile.zombieDna) or 0), 0, 999999),
		bioLabQueue = bioLabQueueCopy,
		tutorial = {
			completed = profile.tutorial and profile.tutorial.completed == true or false,
			step = math.clamp(math.floor(tonumber(profile.tutorial and profile.tutorial.step) or 1), 1, 5),
			plantedSunflower = profile.tutorial and profile.tutorial.plantedSunflower == true or false,
			plantedPisto = profile.tutorial and profile.tutorial.plantedPisto == true or false,
			bonus1Given = profile.tutorial and profile.tutorial.bonus1Given == true or false,
			bonus2Given = profile.tutorial and profile.tutorial.bonus2Given == true or false,
			bonus4Given = profile.tutorial and profile.tutorial.bonus4Given == true or false,
		},
		settings = settingsCopy,
		weedProgress = {
			dew = math.clamp(math.floor(tonumber(profile.weedProgress and profile.weedProgress.dew) or 0), 0, 3),
			compost = math.clamp(
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.compost) or 0),
				0,
				10
			),
			dnaFragments = math.clamp(
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.dnaFragments) or 0),
				0,
				20
			),
			capsuleFragments = math.clamp(
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.capsuleFragments) or 0),
				0,
				20
			),
			labDiscountVouchers = math.clamp(
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.labDiscountVouchers) or 0),
				0,
				10
			),
			ronceRageReady = profile.weedProgress ~= nil and profile.weedProgress.ronceRageReady == true,
			unlockedPorchDecos = (function()
				local copy: { [string]: boolean } = {}
				if profile.weedProgress and type(profile.weedProgress.unlockedPorchDecos) == "table" then
					for k, v in pairs(profile.weedProgress.unlockedPorchDecos) do
						if type(k) == "string" and v == true then
							copy[k] = true
						end
					end
				end
				return copy
			end)(),
			organ15mCount = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.organ15mCount) or 0)
			),
			organ15mResetAt = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.organ15mResetAt) or 0)
			),
			fert15mCount = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.fert15mCount) or 0)
			),
			fert15mResetAt = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.fert15mResetAt) or 0)
			),
			capsule1hCount = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.capsule1hCount) or 0)
			),
			capsule1hResetAt = math.max(
				0,
				math.floor(tonumber(profile.weedProgress and profile.weedProgress.capsule1hResetAt) or 0)
			),
		},
		savedPlotArmy = sanitizePlotArmyList(profile.savedPlotArmy),
		cosmeticInventory = (function()
			local copy: { [string]: boolean } = {}
			if type(profile.cosmeticInventory) == "table" then
				for k, v in pairs(profile.cosmeticInventory) do
					if type(k) == "string" and v == true then
						copy[k] = true
					end
				end
			end
			return copy
		end)(),
		equippedCosmetics = (function()
			local copy: { [string]: string } = {}
			if type(profile.equippedCosmetics) == "table" then
				for k, v in pairs(profile.equippedCosmetics) do
					if type(k) == "string" and type(v) == "string" then
						copy[k] = v
					end
				end
			end
			return copy
		end)(),
		comfortSettings = {
			autoCollectOrbs = profile.comfortSettings ~= nil and profile.comfortSettings.autoCollectOrbs == true,
			reduceCameraShake = profile.comfortSettings ~= nil and profile.comfortSettings.reduceCameraShake == true,
			compactDamageText = profile.comfortSettings ~= nil and profile.comfortSettings.compactDamageText == true,
		},
		seasonPassProgress = {
			seasonId = tostring(
				(profile.seasonPassProgress and profile.seasonPassProgress.seasonId) or "Saison1_Jardin"
			),
			xp = math.max(0, math.floor(tonumber(profile.seasonPassProgress and profile.seasonPassProgress.xp) or 0)),
			level = math.clamp(
				math.floor(tonumber(profile.seasonPassProgress and profile.seasonPassProgress.level) or 1),
				1,
				100
			),
			claimedFree = (function()
				local copy: { [string]: boolean } = {}
				if profile.seasonPassProgress and type(profile.seasonPassProgress.claimedFree) == "table" then
					for k, v in pairs(profile.seasonPassProgress.claimedFree) do
						if type(k) == "string" and v == true then
							copy[k] = true
						end
					end
				end
				return copy
			end)(),
		},
		giftFlags = (function()
			local copy: { [string]: boolean } = {}
			if type(profile.giftFlags) == "table" then
				for k, v in pairs(profile.giftFlags) do
					if type(k) == "string" and v == true then
						copy[k] = true
					end
				end
			end
			return copy
		end)(),
	}
end

-- Calcule une empreinte JSON déterministe (clés triées) afin de détecter
-- si le profil a été modifié depuis la dernière sauvegarde.
function ProfileStore.ComputeProfileHash(snapshot: { [string]: any }): string
	local unlockedKeys: { string } = {}
	if type(snapshot.unlockedPlants) == "table" then
		for k, v in pairs(snapshot.unlockedPlants) do
			if v == true then
				table.insert(unlockedKeys, tostring(k))
			end
		end
		table.sort(unlockedKeys)
	end

	local toolsKeys: { string } = {}
	if type(snapshot.tools) == "table" then
		for k, v in pairs(snapshot.tools) do
			if v == true then
				table.insert(toolsKeys, tostring(k))
			end
		end
		table.sort(toolsKeys)
	end

	local achievementKeys: { string } = {}
	if type(snapshot.achievements) == "table" then
		for k, v in pairs(snapshot.achievements) do
			if v == true then
				table.insert(achievementKeys, tostring(k))
			end
		end
		table.sort(achievementKeys)
	end

	local dailyClaimedKeys: { string } = {}
	if type(snapshot.dailyQuests) == "table" and type(snapshot.dailyQuests.claimed) == "table" then
		for k, v in pairs(snapshot.dailyQuests.claimed) do
			if v == true then
				table.insert(dailyClaimedKeys, tostring(k))
			end
		end
		table.sort(dailyClaimedKeys)
	end

	local dailyProgressList: { { any } } = {}
	if type(snapshot.dailyQuests) == "table" and type(snapshot.dailyQuests.progress) == "table" then
		for k, v in pairs(snapshot.dailyQuests.progress) do
			table.insert(dailyProgressList, { tostring(k), tonumber(v) or 0 })
		end
		table.sort(dailyProgressList, function(a, b)
			return tostring(a[1]) < tostring(b[1])
		end)
	end

	local discoveredRecipeKeys: { string } = {}
	if type(snapshot.discoveredRecipes) == "table" then
		for k, v in pairs(snapshot.discoveredRecipes) do
			if v == true then
				table.insert(discoveredRecipeKeys, tostring(k))
			end
		end
		table.sort(discoveredRecipeKeys)
	end

	local function sortedTrueKeys(tbl: any): { string }
		local keys: { string } = {}
		if type(tbl) == "table" then
			for k, v in pairs(tbl) do
				if v == true then
					table.insert(keys, tostring(k))
				end
			end
			table.sort(keys)
		end
		return keys
	end

	local organInventoryList: { { any } } = {}
	if type(snapshot.organInventory) == "table" then
		for k, v in pairs(snapshot.organInventory) do
			table.insert(organInventoryList, { tostring(k), tonumber(v) or 0 })
		end
		table.sort(organInventoryList, function(a, b)
			return tostring(a[1]) < tostring(b[1])
		end)
	end

	local canonical = {
		schemaVersion = snapshot.schemaVersion,
		cash = snapshot.cash,
		unlockedPlants = unlockedKeys,
		unlockedParcelTier = snapshot.unlockedParcelTier,
		bestWave = snapshot.bestWave,
		autoWaveEnabled = snapshot.autoWaveEnabled == true,
		customSeeds = snapshot.customSeeds,
		pendingSeedLoot = snapshot.pendingSeedLoot,
		discoveredRecipes = discoveredRecipeKeys,
		codex = {
			categorySpecies = sortedTrueKeys(snapshot.codex and snapshot.codex.categorySpecies),
			elements = sortedTrueKeys(snapshot.codex and snapshot.codex.elements),
			traits = sortedTrueKeys(snapshot.codex and snapshot.codex.traits),
			unlockedTitles = sortedTrueKeys(snapshot.codex and snapshot.codex.unlockedTitles),
			activeTitleId = if snapshot.codex then snapshot.codex.activeTitleId else nil,
		},
		geneBank = snapshot.geneBank,
		tools = toolsKeys,
		inventory = snapshot.inventory,
		dailyQuests = {
			dayKey = if type(snapshot.dailyQuests) == "table" then snapshot.dailyQuests.dayKey else "",
			progress = dailyProgressList,
			claimed = dailyClaimedKeys,
		},
		achievements = achievementKeys,
		stats = snapshot.stats,
		organParts = snapshot.organParts,
		rebirthCount = snapshot.rebirthCount,
		loginStreak = snapshot.loginStreak,
		-- Note : lastOnlineTimestamp est volontairement exclu du hash pour éviter un autosave inutile chaque minute sur joueurs inactifs
		pendingOfflineCash = snapshot.pendingOfflineCash,
		pendingOfflineOrganParts = snapshot.pendingOfflineOrganParts,
		pendingOfflineSeconds = snapshot.pendingOfflineSeconds,
		organInventory = organInventoryList,
		zombieDna = snapshot.zombieDna,
		bioLabQueue = snapshot.bioLabQueue,
		tutorial = snapshot.tutorial,
		settings = if type(snapshot.settings) == "table"
			then {
				snapshot.settings.musicVolume,
				snapshot.settings.sfxVolume,
				snapshot.settings.uiVolume,
				snapshot.settings.muted == true,
				snapshot.settings.vfxQuality,
				snapshot.settings.lowPerfPromptDismissed == true,
			}
			else nil,
		weedProgress = if type(snapshot.weedProgress) == "table"
			then {
				snapshot.weedProgress.dew,
				snapshot.weedProgress.compost,
				snapshot.weedProgress.dnaFragments,
				snapshot.weedProgress.capsuleFragments,
				snapshot.weedProgress.organ15mCount,
				snapshot.weedProgress.fert15mCount,
				snapshot.weedProgress.capsule1hCount,
				snapshot.weedProgress.labDiscountVouchers,
				snapshot.weedProgress.ronceRageReady == true,
				sortedTrueKeys(snapshot.weedProgress.unlockedPorchDecos),
				snapshot.weedProgress.organ15mResetAt,
				snapshot.weedProgress.fert15mResetAt,
				snapshot.weedProgress.capsule1hResetAt,
			}
			else nil,
		savedPlotArmy = (function()
			local list: { { any } } = {}
			if type(snapshot.savedPlotArmy) == "table" then
				for _, entry in ipairs(snapshot.savedPlotArmy) do
					if type(entry) == "table" then
						local oList: { string } = {}
						if type(entry.o) == "table" then
							for _, slot in ipairs(ARMY_ORGAN_SLOTS) do
								table.insert(oList, tostring(entry.o[slot] or ""))
							end
						end
						table.insert(list, {
							tostring(entry.p or ""),
							tostring(entry.s or ""),
							table.concat(oList, ","),
							tostring(entry.r or ""),
							tostring(entry.e or ""),
							tostring(entry.c or ""),
							tonumber(entry.u) or 0,
						})
					end
				end
			end
			return list
		end)(),
		cosmeticInventory = sortedTrueKeys(snapshot.cosmeticInventory),
		equippedCosmetics = (function()
			local list: { { string } } = {}
			if type(snapshot.equippedCosmetics) == "table" then
				for k, v in pairs(snapshot.equippedCosmetics) do
					table.insert(list, { tostring(k), tostring(v) })
				end
				table.sort(list, function(a, b)
					return a[1] < b[1]
				end)
			end
			return list
		end)(),
		comfortSettings = if type(snapshot.comfortSettings) == "table"
			then {
				snapshot.comfortSettings.autoCollectOrbs == true,
				snapshot.comfortSettings.reduceCameraShake == true,
				snapshot.comfortSettings.compactDamageText == true,
			}
			else nil,
		seasonPassProgress = if type(snapshot.seasonPassProgress) == "table"
			then {
				tostring(snapshot.seasonPassProgress.seasonId or ""),
				tonumber(snapshot.seasonPassProgress.xp) or 0,
				tonumber(snapshot.seasonPassProgress.level) or 1,
				sortedTrueKeys(snapshot.seasonPassProgress.claimedFree),
			}
			else nil,
		giftFlags = sortedTrueKeys(snapshot.giftFlags),
	}

	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(canonical)
	end)
	if ok and type(encoded) == "string" then
		return encoded
	end
	return tostring(os.clock())
end

-- ============================================================================
-- CHARGEMENT & SAUVEGARDE DATASTORE (AVEC PROTECTION & RETRIES)
-- ============================================================================

--[[
	Charge le profil d'un joueur depuis le DataStore (jusqu'à 3 tentatives avec
	back-off). Retourne `(profile, loadedOk)`. Si `loadedOk` vaut `false`, la
	protection contre l'écrasement empêchera toute sauvegarde ultérieure.
]]
function ProfileStore.LoadPlayerProfile(player: Player): (PlayerProfile, boolean)
	if not dataStore then
		return ProfileStore.CreateDefaultProfile(), false
	end

	local key = "User_" .. tostring(player.UserId)
	for attempt = 1, DATASTORE_MAX_RETRIES do
		local rawLoaded: any = nil
		local lockBlocked = false
		local ok, err = pcall(function()
			(dataStore :: DataStore):UpdateAsync(key, function(oldData: any)
				local now = os.time()
				if type(oldData) == "table" and type(oldData.sessionLock) == "table" then
					local lockJob = tostring(oldData.sessionLock.jobId or "")
					local lockTs = tonumber(oldData.sessionLock.timestamp) or 0
					if lockJob ~= "" and lockJob ~= SERVER_SESSION_ID and (now - lockTs) < SESSION_LOCK_TIMEOUT then
						-- Un autre serveur détient encore un verrou frais : on attend avant de voler
						lockBlocked = true
						return nil
					end
				end
				rawLoaded = oldData
				local nextData = if type(oldData) == "table" then table.clone(oldData) else {}
				nextData.sessionLock = {
					jobId = SERVER_SESSION_ID,
					timestamp = now,
				}
				return nextData, { player.UserId }
			end)
		end)
		if ok and not lockBlocked then
			local profile = ProfileStore.SanitizeProfile(rawLoaded)
			if rawLoaded ~= nil then
				lastSavedHash[player] = ProfileStore.ComputeProfileHash(ProfileStore.SerializeProfile(profile))
			else
				lastSavedHash[player] = ""
			end
			return profile, true
		end
		if lockBlocked then
			warn("[ProfileStore] Session lock active on another server for", player.Name, "(attempt", attempt, ")")
		else
			warn("[ProfileStore] Failed to load profile for", player.Name, "(attempt", attempt, "):", err)
		end
		if attempt < DATASTORE_MAX_RETRIES then
			task.wait(0.8 * attempt)
		end
	end

	warn("[ProfileStore] DataStore load failed after retries; save protection active for", player.Name)
	return ProfileStore.CreateDefaultProfile(), false
end

--[[
	Libère explicitement le verrou de session DataStore uniquement s'il appartient
	à cette instance serveur (utile si un joueur quitte juste pendant LoadPlayerProfile).
]]
function ProfileStore.ReleaseSessionLock(player: Player): boolean
	if not dataStore then
		return false
	end
	local key = "User_" .. tostring(player.UserId)
	local released = false
	local ok, err = pcall(function()
		(dataStore :: DataStore):UpdateAsync(key, function(oldData: any)
			if type(oldData) ~= "table" or type(oldData.sessionLock) ~= "table" then
				return nil
			end
			if tostring(oldData.sessionLock.jobId or "") ~= SERVER_SESSION_ID then
				return nil
			end
			local nextData = table.clone(oldData)
			nextData.sessionLock = nil
			released = true
			return nextData, { player.UserId }
		end)
	end)
	if not ok then
		warn("[ProfileStore] Failed to release session lock for", player.Name, ":", err)
		return false
	end
	return released
end

--[[
	Sauvegarde le profil d'un joueur dans le DataStore via `UpdateAsync` en
	associant le tag UserId (RGPD/RTBF) et en vérifiant le verrou de session.
	Si `releaseLock == true` (déconnexion / BindToClose), libère le verrou.
]]
function ProfileStore.SavePlayerProfile(player: Player, force: boolean?, releaseLock: boolean?): boolean
	if not dataStore then
		return false
	end
	if profileLoadedOk[player] ~= true then
		return false
	end

	local waitDeadline = os.clock() + 10
	while savingPlayers[player] and os.clock() < waitDeadline do
		task.wait(0.1)
	end
	if savingPlayers[player] then
		return false
	end

	local profile = playerProfiles[player]
	if not profile then
		return false
	end

	local snapshot = ProfileStore.SerializeProfile(profile)
	local hash = ProfileStore.ComputeProfileHash(snapshot)
	if not force and not releaseLock and lastSavedHash[player] == hash then
		return true
	end

	savingPlayers[player] = true
	activeSaveCount += 1
	local key = "User_" .. tostring(player.UserId)
	local payloadToSave = table.clone(snapshot)
	payloadToSave.savedAt = os.time()
	if releaseLock == true then
		payloadToSave.sessionLock = nil
	else
		payloadToSave.sessionLock = {
			jobId = SERVER_SESSION_ID,
			timestamp = os.time(),
		}
	end

	local savedOk = false
	local lockConflict = false
	for attempt = 1, DATASTORE_MAX_RETRIES do
		lockConflict = false
		local ok, err = pcall(function()
			(dataStore :: DataStore):UpdateAsync(key, function(oldData: any)
				if type(oldData) == "table" and type(oldData.sessionLock) == "table" then
					local lockJob = tostring(oldData.sessionLock.jobId or "")
					local lockTs = tonumber(oldData.sessionLock.timestamp) or 0
					if
						lockJob ~= ""
						and lockJob ~= SERVER_SESSION_ID
						and (os.time() - lockTs) < SESSION_LOCK_TIMEOUT
					then
						-- Ne jamais écraser un verrou actif appartenant à un autre serveur plus récent
						lockConflict = true
						return nil
					end
				end
				return payloadToSave, { player.UserId }
			end)
		end)
		if lockConflict then
			warn("[ProfileStore] Aborted save due to newer session lock on another server for", player.Name)
			break
		end
		if ok then
			lastSavedHash[player] = hash
			savedOk = true
			break
		end
		warn("[ProfileStore] Failed to save profile for", player.Name, "(attempt", attempt, "):", err)
		if attempt < DATASTORE_MAX_RETRIES then
			task.wait(0.5 * attempt)
		end
	end

	savingPlayers[player] = nil
	activeSaveCount = math.max(0, activeSaveCount - 1)
	return savedOk
end

-- ============================================================================
-- LEADERSTATS & FILTRAGE DE TEXTE
-- ============================================================================

--[[
	Synchronise les `leaderstats` (`BrainCash` et `Vague`) du joueur.
	Si `currentWave` n'est pas fourni, utilise le callback enregistré via `Init`
	(le cas échéant) puis se rabat sur `profile.bestWave`.
]]
function ProfileStore.SyncLeaderstats(player: Player, currentWave: number?)
	local profile = playerProfiles[player]
	if not profile then
		return
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end

	local brainCash = leaderstats:FindFirstChild("BrainCash")
	if brainCash and brainCash:IsA("IntValue") then
		brainCash.Value = math.floor(profile.cash)
	end

	local waveValue = currentWave
	if waveValue == nil and getCurrentWaveCallback ~= nil then
		waveValue = getCurrentWaveCallback(player)
	end
	local vague = leaderstats:FindFirstChild("Vague")
	if vague and vague:IsA("IntValue") then
		vague.Value = if waveValue ~= nil then waveValue else profile.bestWave
	end
end

-- Filtre un nom de graine personnalisé via `TextService` pour diffusion publique.
function ProfileStore.FilterCustomSeedName(player: Player, rawText: string): (boolean, string?)
	local filterResult: TextFilterResult? = nil
	local okFilter, resultOrErr = pcall(function()
		return TextService:FilterStringAsync(rawText, player.UserId)
	end)
	if not okFilter or not resultOrErr then
		warn("[ProfileStore] TextService:FilterStringAsync failed:", resultOrErr)
		return false, nil
	end
	filterResult = resultOrErr :: TextFilterResult

	local okBroadcast, filteredOrErr = pcall(function()
		return (filterResult :: TextFilterResult):GetNonChatStringForBroadcastAsync()
	end)
	if not okBroadcast or type(filteredOrErr) ~= "string" then
		warn("[ProfileStore] TextFilterResult:GetNonChatStringForBroadcastAsync failed:", filteredOrErr)
		return false, nil
	end

	local cleaned = ProfileStore.TrimAndSingleLine(filteredOrErr)
	if cleaned == "" then
		return false, nil
	end
	if #cleaned > MAX_CUSTOM_NAME_LENGTH then
		cleaned = string.sub(cleaned, 1, MAX_CUSTOM_NAME_LENGTH)
	end
	return true, cleaned
end

-- ============================================================================
-- CYCLE DE VIE : SAUVEGARDE AUTOMATIQUE & FERMETURE DU SERVEUR
-- ============================================================================

--[[
	Démarre la boucle de sauvegarde automatique toutes les `AUTOSAVE_INTERVAL`
	secondes (60 s). Un prédicat optionnel `shouldSaveFn(player)` permet de
	filtrer les joueurs éligibles à chaque cycle.
]]
function ProfileStore.StartAutosaveLoop(shouldSaveFn: ((player: Player) -> boolean)?)
	if autosaveStarted then
		return
	end
	autosaveStarted = true

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_INTERVAL)
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Parent and playerProfiles[player] and profileLoadedOk[player] then
					if shouldSaveFn == nil or shouldSaveFn(player) then
						ProfileStore.SavePlayerProfile(player, false)
						task.wait(0.25)
					end
				end
			end
		end
	end)
end

--[[
	Enregistre le hook `game:BindToClose` pour forcer la sauvegarde en parallèle
	de tous les profils chargés lors de l'arrêt du serveur (5 s max en Studio,
	20 s max en production). Un callback optionnel `beforeSaveFn` s'exécute
	juste avant de lancer les écritures.
]]
--[[
	Met à jour le snapshot compact de l'armée posée sur la parcelle (`savedPlotArmy`, cap 45).
	Permet de lier la Récolte Hors-Ligne aux vraies plantes & hybrides du joueur.
]]
function ProfileStore.UpdatePlotArmySnapshot(player: Player, armyList: { any })
	local profile = playerProfiles[player]
	if not profile then
		return
	end
	profile.savedPlotArmy = sanitizePlotArmyList(armyList)
end

--[[
	Calcule le résumé structuré de l'armée hors-ligne à afficher dans `RetentionUI`.
]]
function ProfileStore.BuildOfflineArmySummary(profile: any): { [string]: any }
	local awaySec = math.max(120, math.floor(tonumber(profile and profile.pendingOfflineSeconds) or 120))
	local unlockedCount = 0
	if profile and type(profile.unlockedPlants) == "table" then
		for _, isUnlocked in pairs(profile.unlockedPlants) do
			if isUnlocked then
				unlockedCount += 1
			end
		end
	end
	unlockedCount = math.max(1, unlockedCount)
	if type(GameConfig.ComputeOfflineHarvest) == "function" then
		local res = GameConfig.ComputeOfflineHarvest(
			awaySec,
			(profile and profile.unlockedParcelTier) or 1,
			unlockedCount,
			(profile and profile.rebirthCount) or 0,
			profile and profile.savedPlotArmy
		)
		if type(res) == "table" and type(res.armySummary) == "table" then
			return res.armySummary
		end
	end
	return {
		totalPlants = 0,
		hybridCount = 0,
		bonusMult = 1.0,
		headlineText = "Rendement de base de la parcelle.",
	}
end

function ProfileStore.RegisterBindToClose(beforeSaveFn: (() -> ())?)
	if bindToCloseRegistered then
		return
	end
	bindToCloseRegistered = true

	game:BindToClose(function()
		if beforeSaveFn then
			local ok, err = pcall(beforeSaveFn)
			if not ok then
				warn("[ProfileStore] beforeSaveFn failed during BindToClose:", err)
			end
		end

		local playersToSave = Players:GetPlayers()
		local pending = 0
		for _, player in ipairs(playersToSave) do
			if playerProfiles[player] and profileLoadedOk[player] then
				pending += 1
				task.spawn(function()
					local ok, err = pcall(function()
						ProfileStore.SavePlayerProfile(player, true, true)
					end)
					if not ok then
						warn("[ProfileStore] Save error during BindToClose for", player.Name, ":", err)
					end
					pending -= 1
				end)
			end
		end

		local maxWait = if RunService:IsStudio() then 5 else 25
		local deadline = os.clock() + maxWait
		-- Attend les sauvegardes lancées ici ET celles déjà en cours depuis PlayerRemoving
		while (pending > 0 or activeSaveCount > 0) and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return ProfileStore
