--!strict
--[[
	================================================================================
	QuestService.luau
	================================================================================
	Service serveur responsable de :
	  1. La progression du Codex Botanique (résumé, paliers de bonus cash,
	     découverte d'espèces/éléments/traits/catégories et attribution des titres).
	  2. Les quêtes journalières UTC (initialisation/réinitialisation selon le
	     jour UTC courant, suivi de progression, détection de complétion).
	  3. Les succès permanents (calcul d'avancement depuis les statistiques du
	     profil, notifications uniques par session via `notifiedAchievements`).
	  4. La réclamation sécurisée des récompenses via `Remotes.ClaimQuestReward`.
	  5. La boucle de surveillance du changement de jour UTC (toutes les 15 s)
	     pour rafraîchir automatiquement les quêtes des joueurs en ligne.

	Contrat d'injection de dépendances (`QuestContext`) passé à `Init(ctx)` :
	  - GameConfig         : module partagé contenant plantes, quêtes et succès.
	  - GeneticsSystem     : module génétique (utilisé pour GetAllSpecialRecipes).
	  - ProfileStore       : gestionnaire de profils et constantes Codex :
	      * CODEX_CATEGORIES_V1, CODEX_ACTIVE_ELEMENTS, CODEX_ACTIVE_TRAITS
	      * CODEX_TITLE_LABELS, CODEX_DISCOVERY_REWARDS
	      * IsValidCodexCategory(catId), GetProfile(player)
	  - Remotes            : { ClaimQuestReward: RemoteEvent, VisualFX: RemoteEvent }.
	  - CheckRateLimit     : anti-spam par joueur et par action.
	  - PushGameState      : synchronise l'état complet ou rapide vers le client.
	  - UpdatePlayerPlotSign : met à jour le panneau de parcelle du joueur.
	  - GetPlayerPlot      : retourne l'état de parcelle du joueur (ou nil).
	================================================================================
]]

local Players = game:GetService("Players")

-- ============================================================================
-- TYPES EXPORTÉS
-- ============================================================================

export type QuestContext = {
	GameConfig: any,
	GeneticsSystem: any,
	ProfileStore: any,
	Remotes: {
		ClaimQuestReward: RemoteEvent,
		VisualFX: RemoteEvent,
	},
	CheckRateLimit: (player: Player, action: string) -> boolean,
	PushGameState: (player: Player, mode: ("full" | "fast")?) -> (),
	UpdatePlayerPlotSign: (player: Player) -> (),
	GetPlayerPlot: (player: Player) -> { [string]: any }?,
}

export type CodexDiscoveryOpts = {
	plantId: string?,
	secondaryId: string?,
	category: string?,
	element: string?,
	trait: string?,
}

-- ============================================================================
-- ÉTAT INTERNE DU SERVICE
-- ============================================================================

local QuestService = {}

local serviceCtx: QuestContext? = nil
local claimConnection: RBXScriptConnection? = nil
local midnightLoopStarted = false

-- Mémoire de session pour éviter d'envoyer plusieurs toasts pour un même succès
-- déjà débloqué mais pas encore réclamé durant la session courante.
local notifiedAchievements: { [Player]: { [string]: boolean } } = {}

-- Cache faible en mémoire (clé = table `profile`, jamais sérialisée en DataStore)
-- du taux de bonus cash Codex afin d'éviter de recalculer le Codex en O(N) à chaque orbe/récolte.
local codexCashBonusRateCache = setmetatable({}, { __mode = "k" }) :: { [any]: number }

-- Drapeaux par joueur (table faible en clés) indiquant si `quests` ou `retention` ont changé depuis le dernier push.
local dirtyStateByPlayer = setmetatable({}, { __mode = "k" }) :: { [Player]: { quests: boolean, retention: boolean } }

local function getCtx(): QuestContext
	assert(serviceCtx ~= nil, "[QuestService] Init(ctx) doit être appelé avant d'utiliser le service.")
	return serviceCtx :: QuestContext
end

-- ============================================================================
-- SECTION 1 : CODEX BOTANIQUE (RÉSUMÉ, BONUS CASH & DÉCOUVERTES)
-- ============================================================================

--[[
	Invalide le cache mémoire du taux de bonus cash Codex pour un profil donné.
	À appeler dès qu'une découverte Codex, recette secrète ou titre est modifié.
]]
function QuestService.InvalidateCodexCache(profile: any)
	if type(profile) == "table" then
		codexCashBonusRateCache[profile] = nil
	end
end

--[[
	Marque les payloads `quests` et/ou `retention` d'un joueur comme modifiés
	afin que le prochain `PushGameState("fast")` ne reconstruise que le nécessaire.
]]
function QuestService.MarkDirty(player: Player, kind: ("quests" | "retention" | "both")?)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return
	end
	local entry = dirtyStateByPlayer[player]
	if not entry then
		entry = { quests = false, retention = false }
		dirtyStateByPlayer[player] = entry
	end
	if kind == "quests" then
		entry.quests = true
	elseif kind == "retention" then
		entry.retention = true
	else
		entry.quests = true
		entry.retention = true
	end
end

--[[
	Lit et consomme les drapeaux dirty `quests` / `retention` d'un joueur pour
	alimenter un `PushGameState("fast")` en micro-delta.
]]
function QuestService.ConsumeDirty(player: Player): (boolean, boolean)
	local entry = dirtyStateByPlayer[player]
	if not entry then
		return false, false
	end
	local q = entry.quests
	local r = entry.retention
	entry.quests = false
	entry.retention = false
	return q, r
end

--[[
	Réinitialise les drapeaux dirty d'un joueur (appelé lors d'un push `"full"`).
]]
function QuestService.ClearDirty(player: Player)
	local entry = dirtyStateByPlayer[player]
	if entry then
		entry.quests = false
		entry.retention = false
	end
end

--[[
	Calcule le résumé complet du Codex pour un profil donné :
	  - Dénombre les espèces découvertes par catégorie esthétique, les éléments
	    actifs, les traits spéciaux et les recettes hybrides spéciales.
	  - Calcule le pourcentage global de complétion et le palier de bonus cash
	    actif (+3% à 25%, +5% à 50%, +10% à 75%, +15% à 100%).
	  - Résout le titre actif valide et renvoie des copies propres des tables.
]]
function QuestService.ComputeCodexSummary(profile: any): { [string]: any }
	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem
	local ProfileStore = ctx.ProfileStore

	local codex = profile.codex
	local plantOrder: { string } = if type(GameConfig.PLANT_ORDER) == "table"
		then GameConfig.PLANT_ORDER :: { string }
		else { "TournesolSkibidi", "PistoSigma", "NoixGigaChad", "CactusTungTung", "ChampiAcide", "BombaBrainrot" }

	local categoriesV1 = ProfileStore.CODEX_CATEGORIES_V1
	local activeElements = ProfileStore.CODEX_ACTIVE_ELEMENTS
	local activeTraits = ProfileStore.CODEX_ACTIVE_TRAITS
	local titleLabels = ProfileStore.CODEX_TITLE_LABELS

	local categoryCounts: { [string]: number } = {}
	local discoveredCatSpecies = 0
	for _, catId in ipairs(categoriesV1) do
		local catCount = 0
		for _, plantId in ipairs(plantOrder) do
			if codex.categorySpecies[catId .. ":" .. plantId] == true then
				catCount += 1
				discoveredCatSpecies += 1
			end
		end
		categoryCounts[catId] = catCount
	end

	local discoveredElements = 0
	for _, elem in ipairs(activeElements) do
		if codex.elements[elem] == true then
			discoveredElements += 1
		end
	end

	local discoveredTraits = 0
	for _, tr in ipairs(activeTraits) do
		if codex.traits[tr] == true then
			discoveredTraits += 1
		end
	end

	local discoveredRecipes = 0
	local allRecipes = if type(GeneticsSystem.GetAllSpecialRecipes) == "function"
		then GeneticsSystem.GetAllSpecialRecipes()
		else {}
	for _, r in ipairs(allRecipes) do
		if profile.discoveredRecipes[r.id] == true then
			discoveredRecipes += 1
		end
	end

	local totalEntries = (#categoriesV1 * #plantOrder) + #activeElements + #activeTraits + #allRecipes
	local discoveredTotal = discoveredCatSpecies + discoveredElements + discoveredTraits + discoveredRecipes
	local completionPct = if totalEntries > 0
		then math.min(100, math.round((discoveredTotal / totalEntries) * 100))
		else 0

	-- Paliers de bonus cash progressifs indexés sur le pourcentage du Codex
	local cashBonusRate = 0
	local nextMilestonePct: number? = 25
	if completionPct >= 100 then
		cashBonusRate = 0.15
		nextMilestonePct = nil
	elseif completionPct >= 75 then
		cashBonusRate = 0.10
		nextMilestonePct = 100
	elseif completionPct >= 50 then
		cashBonusRate = 0.05
		nextMilestonePct = 75
	elseif completionPct >= 25 then
		cashBonusRate = 0.03
		nextMilestonePct = 50
	end

	local activeTitleId = if type(codex.activeTitleId) == "string"
			and codex.unlockedTitles[codex.activeTitleId] == true
		then codex.activeTitleId
		else nil
	local activeTitle = if activeTitleId then titleLabels[activeTitleId] else nil

	if type(profile) == "table" then
		codexCashBonusRateCache[profile] = cashBonusRate
	end

	return {
		discoveredTotal = discoveredTotal,
		totalEntries = totalEntries,
		completionPct = completionPct,
		cashBonusRate = cashBonusRate,
		cashBonusPct = math.round(cashBonusRate * 100),
		nextMilestonePct = nextMilestonePct,
		categorySpecies = table.clone(codex.categorySpecies),
		categoryCounts = categoryCounts,
		elements = table.clone(codex.elements),
		traits = table.clone(codex.traits),
		unlockedTitles = table.clone(codex.unlockedTitles),
		titleLabels = titleLabels,
		activeTitle = activeTitle,
		activeTitleId = activeTitleId,
	}
end

--[[
	Applique le multiplicateur de bonus cash issu du Codex et du rang de Rebirth
	sur un montant de base. Garantit de ne jamais descendre en dessous de `baseAmount`.
]]
function QuestService.ApplyCodexCashBonus(profile: any, baseAmount: number): number
	if baseAmount <= 0 then
		return baseAmount
	end
	local GameConfig = getCtx().GameConfig
	local rate = 0
	if type(profile) == "table" then
		local cachedRate = codexCashBonusRateCache[profile]
		if type(cachedRate) == "number" then
			rate = cachedRate
		else
			local summary = QuestService.ComputeCodexSummary(profile)
			rate = tonumber(summary.cashBonusRate) or 0
			codexCashBonusRateCache[profile] = rate
		end
	end
	local codexMult = 1 + math.max(0, rate)
	local rebirthCount = if type(profile) == "table" then (tonumber(profile.rebirthCount) or 0) else 0
	local rebirthMult = if type(GameConfig.GetRebirthCashMultiplier) == "function"
		then tonumber(GameConfig.GetRebirthCashMultiplier(rebirthCount)) or 1
		else 1
	if codexMult <= 1 and rebirthMult <= 1 then
		return baseAmount
	end
	return math.max(baseAmount, math.round(baseAmount * codexMult * rebirthMult))
end

--[[
	Enregistre de nouvelles découvertes dans le Codex du joueur :
	  - Espèces (primaire et secondaire) associées à la catégorie validée.
	  - Élément et trait spécial s'ils appartiennent aux listes actives.
	  - Vérifie l'achèvement complet d'une catégorie (débloque son titre + prime).
	  - Vérifie le 100 % global (titre GrandBotaniste) ou le franchissement d'un
	    nouveau palier de bonus cash, et crédite les récompenses cumulées.
	Retourne `true` si le profil Codex a été modifié.
]]
function QuestService.RecordCodexDiscovery(player: Player, profile: any, opts: CodexDiscoveryOpts): boolean
	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local ProfileStore = ctx.ProfileStore
	local VisualFXRemote = ctx.Remotes.VisualFX

	local categoriesV1 = ProfileStore.CODEX_CATEGORIES_V1
	local activeElements = ProfileStore.CODEX_ACTIVE_ELEMENTS
	local activeTraits = ProfileStore.CODEX_ACTIVE_TRAITS
	local titleLabels = ProfileStore.CODEX_TITLE_LABELS
	local rewards = ProfileStore.CODEX_DISCOVERY_REWARDS

	local codex = profile.codex
	local cat = if ProfileStore.IsValidCodexCategory(opts.category) then tostring(opts.category) else "BrainrotCore"
	local changed = false
	local totalReward = 0
	local summaryBefore = QuestService.ComputeCodexSummary(profile)

	local function checkSpecies(speciesId: string?)
		if type(speciesId) ~= "string" or GameConfig.PLANTS[speciesId] == nil then
			return
		end
		local key = cat .. ":" .. speciesId
		if codex.categorySpecies[key] ~= true then
			codex.categorySpecies[key] = true
			changed = true
			totalReward += rewards.categorySpecies
			local pDef = GameConfig.PLANTS[speciesId]
			local pName = if pDef and pDef.name then tostring(pDef.name) else speciesId
			local cMeta = GameConfig.CATEGORY_META and GameConfig.CATEGORY_META[cat]
			local cLabel = if cMeta and cMeta.label then tostring(cMeta.label) else cat
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("📖 Codex : %s (%s) +%d $ !", pName, cLabel, rewards.categorySpecies),
				color = Color3.fromRGB(95, 220, 255),
				sound = "CodexDiscovery",
			})
		end
	end

	checkSpecies(opts.plantId)
	checkSpecies(opts.secondaryId)

	if type(opts.element) == "string" and table.find(activeElements, opts.element) then
		if codex.elements[opts.element] ~= true then
			codex.elements[opts.element] = true
			changed = true
			totalReward += rewards.element
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("📖 Codex Élément : %s +%d $ !", opts.element, rewards.element),
				color = Color3.fromRGB(255, 165, 65),
				sound = "CodexDiscovery",
			})
		end
	end

	if type(opts.trait) == "string" and table.find(activeTraits, opts.trait) then
		if codex.traits[opts.trait] ~= true then
			codex.traits[opts.trait] = true
			changed = true
			totalReward += rewards.trait
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("📖 Codex Trait : %s +%d $ !", opts.trait, rewards.trait),
				color = Color3.fromRGB(168, 95, 245),
				sound = "CodexDiscovery",
			})
		end
	end

	local plantOrderCount = if type(GameConfig.PLANT_ORDER) == "table" then #GameConfig.PLANT_ORDER else 6
	local summaryAfter = QuestService.ComputeCodexSummary(profile)
	for _, catId in ipairs(categoriesV1) do
		local countNow = summaryAfter.categoryCounts[catId] or 0
		if countNow >= plantOrderCount and codex.unlockedTitles[catId] ~= true then
			codex.unlockedTitles[catId] = true
			changed = true
			totalReward += rewards.categoryComplete
			if not codex.activeTitleId then
				codex.activeTitleId = catId
			end
			local titleTxt = titleLabels[catId] or catId
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format(
					"👑 Catégorie %s complétée ! Titre %s (+%d $) !",
					catId,
					titleTxt,
					rewards.categoryComplete
				),
				color = Color3.fromRGB(255, 215, 65),
				sound = "CodexDiscovery",
			})
		end
	end

	if summaryAfter.completionPct >= 100 and codex.unlockedTitles.GrandBotaniste ~= true then
		codex.unlockedTitles.GrandBotaniste = true
		changed = true
		codex.activeTitleId = "GrandBotaniste"
		VisualFXRemote:FireClient(player, "Toast", {
			message = "🌟 CODEX 100 % ! Titre Grand Botaniste Brainrot débloqué !",
			color = Color3.fromRGB(255, 215, 65),
			sound = "CodexDiscovery",
		})
	elseif summaryAfter.cashBonusPct > summaryBefore.cashBonusPct then
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("🔥 Palier Codex atteint : +%d%% bonus gains actif !", summaryAfter.cashBonusPct),
			color = Color3.fromRGB(115, 240, 145),
			sound = "CodexDiscovery",
		})
	end

	if totalReward > 0 then
		profile.cash += totalReward
	end
	if changed then
		QuestService.InvalidateCodexCache(profile)
	end
	return changed
end

-- ============================================================================
-- SECTION 2 : QUÊTES JOURNALIÈRES UTC & SUCCÈS PERMANENTS
-- ============================================================================

--[[
	Vérifie que `profile.dailyQuests` correspond bien au jour UTC courant.
	Si le jour a changé, réinitialise `dayKey`, `progress` et `claimed` et
	retourne `true` ; sinon retourne `false`.
]]
function QuestService.EnsureDailyQuestsForToday(profile: any): boolean
	local GameConfig = getCtx().GameConfig
	local todayKey = if type(GameConfig.GetUtcDayKey) == "function" then GameConfig.GetUtcDayKey() else "2026-01-01"
	if profile.dailyQuests.dayKey ~= todayKey then
		profile.dailyQuests.dayKey = todayKey
		profile.dailyQuests.progress = {}
		profile.dailyQuests.claimed = {}
		return true
	end
	return false
end

--[[
	Compte le nombre de graines hybrides présentes dans `profile.customSeeds`
	(une graine est hybride si `secondaryId` est non vide et différent de `primaryId`).
]]
function QuestService.CountHybridSeedsInProfile(profile: any): number
	local count = 0
	for _, seed in ipairs(profile.customSeeds) do
		if type(seed.secondaryId) == "string" and seed.secondaryId ~= "" and seed.secondaryId ~= seed.primaryId then
			count += 1
		end
	end
	return count
end

--[[
	Calcule la progression actuelle d'un succès permanent selon son `statKey`
	(`unlockedParcelTier`, `bestWave`, `hybridsCreated` ou compteur `profile.stats`).
]]
function QuestService.GetAchievementProgress(profile: any, ach: any): number
	local statKey = tostring(ach.statKey or "")
	if statKey == "unlockedParcelTier" then
		return profile.unlockedParcelTier or 1
	elseif statKey == "bestWave" then
		return profile.bestWave or 0
	elseif statKey == "hybridsCreated" then
		return math.max(profile.stats.hybridsCreated or 0, QuestService.CountHybridSeedsInProfile(profile))
	elseif statKey == "unlockedPlantsCount" then
		local count = 0
		if profile and type(profile.unlockedPlants) == "table" then
			for _, unlocked in pairs(profile.unlockedPlants) do
				if unlocked == true then
					count += 1
				end
			end
		end
		return count
	elseif statKey ~= "" then
		return tonumber((profile.stats :: any)[statKey]) or 0
	end
	return 0
end

--[[
	Construit le payload complet des quêtes journalières et des succès envoyé au
	client dans `PushGameState` (inclut `readyCount` et `secondsUntilReset`).
]]
function QuestService.BuildQuestsPayload(profile: any): { [string]: any }
	local GameConfig = getCtx().GameConfig
	QuestService.EnsureDailyQuestsForToday(profile)
	local dayKey = profile.dailyQuests.dayKey
	local dailyDefs = if type(GameConfig.GetDailyQuestsForDay) == "function"
		then GameConfig.GetDailyQuestsForDay(dayKey)
		else {}
	local achDefs = if type(GameConfig.ACHIEVEMENTS) == "table" then GameConfig.ACHIEVEMENTS else {}

	local readyCount = 0
	local dailyList: { any } = {}
	for _, q in ipairs(dailyDefs) do
		local target = math.max(1, tonumber(q.target) or 1)
		local prog = math.min(target, math.max(0, math.floor(tonumber(profile.dailyQuests.progress[q.id]) or 0)))
		local claimed = (profile.dailyQuests.claimed[q.id] == true)
		local completed = prog >= target
		local canClaim = completed and not claimed
		if canClaim then
			readyCount += 1
		end
		table.insert(dailyList, {
			id = q.id,
			category = "daily",
			title = q.title,
			description = q.description,
			icon = q.icon or "🎯",
			progress = prog,
			target = target,
			reward = tonumber(q.reward) or 50,
			completed = completed,
			claimed = claimed,
			canClaim = canClaim,
		})
	end

	local achList: { any } = {}
	for _, ach in ipairs(achDefs) do
		local target = math.max(1, tonumber(ach.target) or 1)
		local prog = math.min(target, math.max(0, math.floor(QuestService.GetAchievementProgress(profile, ach))))
		local claimed = (profile.achievements[ach.id] == true)
		local completed = prog >= target
		local canClaim = completed and not claimed
		if canClaim then
			readyCount += 1
		end
		table.insert(achList, {
			id = ach.id,
			category = "achievement",
			title = ach.title,
			description = ach.description,
			icon = ach.icon or "🏆",
			progress = prog,
			target = target,
			reward = tonumber(ach.reward) or 100,
			completed = completed,
			claimed = claimed,
			canClaim = canClaim,
		})
	end

	local secReset = if type(GameConfig.GetSecondsUntilUtcReset) == "function"
		then GameConfig.GetSecondsUntilUtcReset()
		else 3600

	return {
		dayKey = dayKey,
		secondsUntilReset = secReset,
		readyCount = readyCount,
		daily = dailyList,
		achievements = achList,
	}
end

--[[
	Met à jour l'avancement des quêtes journalières (mode additif ou `"max"`) et
	vérifie le déblocage des succès correspondant à `eventType`.
	Envoie un toast au client dès qu'une quête ou un succès devient réclamable.
]]
function QuestService.RecordQuestProgress(player: Player, eventType: string, amount: number)
	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local VisualFXRemote = ctx.Remotes.VisualFX
	local profile = ctx.ProfileStore.GetProfile(player)
	if not profile then
		return
	end

	QuestService.EnsureDailyQuestsForToday(profile)
	QuestService.MarkDirty(player, "quests")
	local dailyDefs = if type(GameConfig.GetDailyQuestsForDay) == "function"
		then GameConfig.GetDailyQuestsForDay(profile.dailyQuests.dayKey)
		else {}

	for _, q in ipairs(dailyDefs) do
		if q.eventType == eventType then
			local target = math.max(1, tonumber(q.target) or 1)
			local prev = math.max(0, math.floor(tonumber(profile.dailyQuests.progress[q.id]) or 0))
			local nextVal = if q.mode == "max" then math.max(prev, amount) else (prev + amount)
			local clamped = math.min(target, math.max(0, math.floor(nextVal)))
			profile.dailyQuests.progress[q.id] = clamped

			if prev < target and clamped >= target and profile.dailyQuests.claimed[q.id] ~= true then
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"🎯 Quête terminée : %s (+%d $ à réclamer) !",
						tostring(q.title),
						tonumber(q.reward) or 0
					),
					color = Color3.fromRGB(255, 210, 60),
					sound = "QuestComplete",
				})
			end
		end
	end

	local notified = notifiedAchievements[player]
	if not notified then
		notified = {}
		notifiedAchievements[player] = notified
	end
	local achDefs = if type(GameConfig.ACHIEVEMENTS) == "table" then GameConfig.ACHIEVEMENTS else {}
	for _, ach in ipairs(achDefs) do
		if ach.eventType == eventType and profile.achievements[ach.id] ~= true and not notified[ach.id] then
			local target = math.max(1, tonumber(ach.target) or 1)
			if QuestService.GetAchievementProgress(profile, ach) >= target then
				notified[ach.id] = true
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"🏆 Succès débloqué : %s (+%d $ à réclamer) !",
						tostring(ach.title),
						tonumber(ach.reward) or 0
					),
					color = Color3.fromRGB(168, 85, 247),
					sound = "QuestComplete",
				})
			end
		end
	end
end

-- ============================================================================
-- SECTION 2 bis : RÉTENTION (CALENDRIER 7 JOURS, REBIRTH & RÉCOLTE HORS-LIGNE)
-- ============================================================================

--[[
	Construit le payload du calendrier de connexion 7 jours UTC pour le client.
]]
function QuestService.BuildLoginCalendarPayload(profile: any): { [string]: any }
	local GameConfig = getCtx().GameConfig
	local todayKey = if type(GameConfig.GetUtcDayKey) == "function" then GameConfig.GetUtcDayKey() else "2026-01-01"
	local yesterdayKey = if type(GameConfig.GetPreviousUtcDayKey) == "function"
		then GameConfig.GetPreviousUtcDayKey()
		else ""
	local secReset = if type(GameConfig.GetSecondsUntilUtcReset) == "function"
		then GameConfig.GetSecondsUntilUtcReset()
		else 3600

	local loginStreak = if type(profile) == "table" and type(profile.loginStreak) == "table"
		then profile.loginStreak
		else { count = 0, lastClaimDay = "" }
	local streakCount = math.max(0, math.floor(tonumber(loginStreak.count) or 0))
	local lastClaimDay = tostring(loginStreak.lastClaimDay or "")

	local claimedToday = (lastClaimDay == todayKey)
	local canClaim = not claimedToday
	local nextDayIndex = 1
	local displayStreak = 0
	local claimedUpTo = 0

	if claimedToday then
		displayStreak = ((math.max(1, streakCount) - 1) % 7) + 1
		claimedUpTo = displayStreak
		nextDayIndex = (displayStreak % 7) + 1
	elseif lastClaimDay == yesterdayKey and streakCount > 0 then
		nextDayIndex = (streakCount % 7) + 1
		displayStreak = nextDayIndex - 1
		claimedUpTo = nextDayIndex - 1
	else
		nextDayIndex = 1
		displayStreak = 0
		claimedUpTo = 0
	end

	local calendarDefs = if type(GameConfig.LOGIN_CALENDAR_7D) == "table" then GameConfig.LOGIN_CALENDAR_7D else {}
	local days: { any } = {}
	for i, entry in ipairs(calendarDefs) do
		local dayNum = math.max(1, math.floor(tonumber(entry.day) or i))
		local seedInfo = if type(entry.rewardSeed) == "table" then entry.rewardSeed else nil
		table.insert(days, {
			day = dayNum,
			title = tostring(entry.title or ("Jour " .. tostring(dayNum))),
			icon = tostring(entry.icon or "🎁"),
			rewardCash = math.max(0, math.floor(tonumber(entry.rewardCash) or 0)),
			rewardOrganParts = math.max(0, math.floor(tonumber(entry.rewardOrganParts) or 0)),
			rewardFertilizer = math.max(0, math.floor(tonumber(entry.rewardFertilizer) or 0)),
			hasSeed = seedInfo ~= nil,
			seedRarity = if seedInfo and type(seedInfo.rarity) == "string" then seedInfo.rarity else nil,
			claimed = dayNum <= claimedUpTo,
			isCurrent = canClaim and (dayNum == nextDayIndex),
		})
	end

	return {
		todayKey = todayKey,
		streakCount = displayStreak,
		nextDayIndex = nextDayIndex,
		claimedToday = claimedToday,
		canClaim = canClaim,
		secondsUntilReset = secReset,
		days = days,
	}
end

--[[
	Réclame la récompense journalière du calendrier 7 jours avec verrouillage
	anti-duplication avant le crédit des gains.
]]
function QuestService.ClaimDailyLoginReward(player: Player, profile: any, geneticsService: any): (boolean, string?)
	if type(profile) ~= "table" then
		return false, "Profil introuvable."
	end

	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem

	if type(profile.loginStreak) ~= "table" then
		profile.loginStreak = { count = 0, lastClaimDay = "" }
	end

	local todayKey = if type(GameConfig.GetUtcDayKey) == "function" then GameConfig.GetUtcDayKey() else "2026-01-01"
	local yesterdayKey = if type(GameConfig.GetPreviousUtcDayKey) == "function"
		then GameConfig.GetPreviousUtcDayKey()
		else ""

	if profile.loginStreak.lastClaimDay == todayKey then
		return false, "Récompense du jour déjà réclamée !"
	end

	local prevCount = math.max(0, math.floor(tonumber(profile.loginStreak.count) or 0))
	local dayIdx = 1
	if profile.loginStreak.lastClaimDay == yesterdayKey and prevCount > 0 then
		dayIdx = (prevCount % 7) + 1
	end

	local calendarDefs = if type(GameConfig.LOGIN_CALENDAR_7D) == "table" then GameConfig.LOGIN_CALENDAR_7D else {}
	local entry = calendarDefs[dayIdx]
	if type(entry) ~= "table" then
		return false, "Calendrier de connexion indisponible."
	end

	-- Verrouiller la réclamation AVANT de créditer les récompenses (anti-duplication)
	profile.loginStreak.count = dayIdx
	profile.loginStreak.lastClaimDay = todayKey

	local rewardCash = math.max(0, math.floor(tonumber(entry.rewardCash) or 0))
	local rewardParts = math.max(0, math.floor(tonumber(entry.rewardOrganParts) or 0))
	local rewardFertilizer = math.max(0, math.floor(tonumber(entry.rewardFertilizer) or 0))

	local rewardSummary: { string } = {}
	if rewardCash > 0 then
		profile.cash = math.max(0, math.floor(tonumber(profile.cash) or 0)) + rewardCash
		table.insert(rewardSummary, string.format("💰 +%d $", rewardCash))
	end
	if rewardParts > 0 then
		profile.organParts = math.clamp(math.floor(tonumber(profile.organParts) or 0) + rewardParts, 0, 999999)
		table.insert(rewardSummary, string.format("⚙️ +%d", rewardParts))
	end
	if rewardFertilizer > 0 then
		if type(profile.inventory) ~= "table" then
			profile.inventory = { fertilizer = 0 }
		end
		profile.inventory.fertilizer = math.max(0, math.floor(tonumber(profile.inventory.fertilizer) or 0))
			+ rewardFertilizer
		table.insert(rewardSummary, string.format("✨ +%d Engrais", rewardFertilizer))
	end

	if type(entry.rewardSeed) == "table" and type(GeneticsSystem.CreateSeedInstance) == "function" then
		local seedDef = entry.rewardSeed
		local plantId = if type(seedDef.plantId) == "string" and GameConfig.PLANTS[seedDef.plantId] ~= nil
			then seedDef.plantId
			else "PistoSigma"
		local dnaOverride: { [string]: any }? = if type(seedDef.dna) == "table" then table.clone(seedDef.dna) else nil
		if not dnaOverride then
			if seedDef.rarity == "Mythique" then
				dnaOverride = {
					Degats = 4,
					Cadence = 4,
					Vitalite = 3,
					Rendement = 3,
					Element = seedDef.element or "Brainrot",
					TraitSpecial = seedDef.trait or "DoubleTir",
				}
			else
				dnaOverride = {
					Degats = 2,
					Cadence = 2,
					Vitalite = 1,
					Rendement = 1,
					Element = seedDef.element or "Feu",
					TraitSpecial = seedDef.trait or "Aucun",
				}
			end
		end

		local seedInstance =
			GeneticsSystem.CreateSeedInstance(plantId, dnaOverride, seedDef.secondaryId, nil, seedDef.category)
		if type(seedDef.rarity) == "string" and seedDef.rarity ~= "" then
			seedInstance.rarity = seedDef.rarity
		end

		if geneticsService and type(geneticsService.GrantCustomSeedOrQueue) == "function" then
			geneticsService.GrantCustomSeedOrQueue(player, profile, seedInstance, "Connexion J" .. tostring(dayIdx))
		end
		table.insert(rewardSummary, string.format("🌱 Graine %s", tostring(seedInstance.rarity or "Rare")))
	end

	local msg = string.format("🎁 Jour %d/7 réclamé : %s !", dayIdx, table.concat(rewardSummary, " • "))
	QuestService.MarkDirty(player, "retention")
	return true, msg
end

--[[
	Construit le payload Prestige / Rebirth envoyé au client.
]]
function QuestService.BuildRebirthPayload(profile: any): { [string]: any }
	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local ProfileStore = ctx.ProfileStore

	local cfg = if type(GameConfig.REBIRTH_CONFIG) == "table" then GameConfig.REBIRTH_CONFIG else {}
	local maxRebirth = math.max(1, math.floor(tonumber(cfg.MAX_REBIRTH) or 10))
	local rebirthCount = math.clamp(math.floor(tonumber(profile and profile.rebirthCount) or 0), 0, maxRebirth)

	local currentCashMult = if type(GameConfig.GetRebirthCashMultiplier) == "function"
		then GameConfig.GetRebirthCashMultiplier(rebirthCount)
		else (1 + 0.25 * rebirthCount)
	local currentLuckBonus = if type(GameConfig.GetRebirthLuckBonus) == "function"
		then GameConfig.GetRebirthLuckBonus(rebirthCount)
		else math.min(0.5, 0.05 * rebirthCount)

	local function resolveMaxSeeds(rCount: number): number
		if type(ProfileStore.GetMaxCustomSeeds) == "function" then
			return ProfileStore.GetMaxCustomSeeds({ rebirthCount = rCount })
		end
		local baseSlots = tonumber(cfg.BASE_CUSTOM_SEED_SLOTS) or 12
		local perRebirth = tonumber(cfg.CUSTOM_SEED_SLOTS_PER_REBIRTH) or 2
		local maxSlots = tonumber(cfg.MAX_CUSTOM_SEED_SLOTS) or 24
		return math.clamp(baseSlots + rCount * perRebirth, baseSlots, maxSlots)
	end

	local currentMaxCustomSeeds = resolveMaxSeeds(rebirthCount)
	local reqs = if type(GameConfig.GetRebirthRequirements) == "function"
		then GameConfig.GetRebirthRequirements(rebirthCount)
		else { reqParcelTier = 5, reqBestWave = 5 }
	local reqParcelTier = math.max(1, math.floor(tonumber(reqs.reqParcelTier) or 5))
	local reqBestWave = math.max(1, math.floor(tonumber(reqs.reqBestWave) or 5))

	local currentParcelTier = math.max(1, math.floor(tonumber(profile and profile.unlockedParcelTier) or 1))
	local currentBestWave = math.max(0, math.floor(tonumber(profile and profile.bestWave) or 0))
	local canRebirth = (rebirthCount < maxRebirth)
		and (currentParcelTier >= reqParcelTier)
		and (currentBestWave >= reqBestWave)

	local nextRebirth = math.min(maxRebirth, rebirthCount + 1)
	local nextCashMult = if type(GameConfig.GetRebirthCashMultiplier) == "function"
		then GameConfig.GetRebirthCashMultiplier(nextRebirth)
		else (1 + 0.25 * nextRebirth)
	local nextLuckBonus = if type(GameConfig.GetRebirthLuckBonus) == "function"
		then GameConfig.GetRebirthLuckBonus(nextRebirth)
		else math.min(0.5, 0.05 * nextRebirth)
	local nextMaxCustomSeeds = resolveMaxSeeds(nextRebirth)
	local rewardOrganParts = math.max(0, math.floor(tonumber(cfg.REWARD_ORGAN_PARTS) or 4))

	return {
		rebirthCount = rebirthCount,
		maxRebirth = maxRebirth,
		currentCashMult = currentCashMult,
		currentLuckBonus = currentLuckBonus,
		currentMaxCustomSeeds = currentMaxCustomSeeds,
		canRebirth = canRebirth,
		reqParcelTier = reqParcelTier,
		reqBestWave = reqBestWave,
		currentParcelTier = currentParcelTier,
		currentBestWave = currentBestWave,
		nextCashMult = nextCashMult,
		nextLuckBonus = nextLuckBonus,
		nextMaxCustomSeeds = nextMaxCustomSeeds,
		rewardOrganParts = rewardOrganParts,
	}
end

--[[
	Agrège l'état complet des 3 boucles de rétention (Connexion 7j, Hors-Ligne, Rebirth).
]]
function QuestService.BuildRetentionPayload(profile: any): { [string]: any }
	local loginCalendar = QuestService.BuildLoginCalendarPayload(profile)
	local rebirth = QuestService.BuildRebirthPayload(profile)

	local offlineCash = math.max(0, math.floor(tonumber(profile and profile.pendingOfflineCash) or 0))
	local offlineParts = math.max(0, math.floor(tonumber(profile and profile.pendingOfflineOrganParts) or 0))
	local offlineSeconds = math.max(0, math.floor(tonumber(profile and profile.pendingOfflineSeconds) or 0))
	local offlineCanClaim = (offlineCash > 0) or (offlineParts > 0)

	local ctxObj = getCtx()
	local armySummary = if ctxObj.ProfileStore
			and type(ctxObj.ProfileStore.BuildOfflineArmySummary) == "function"
		then ctxObj.ProfileStore.BuildOfflineArmySummary(profile)
		else {
			totalPlants = 0,
			hybridCount = 0,
			bonusMult = 1.0,
			headlineText = "Rendement de base de la parcelle.",
		}

	local readyCount = (if loginCalendar.canClaim == true then 1 else 0)
		+ (if offlineCanClaim then 1 else 0)
		+ (if rebirth.canRebirth == true then 1 else 0)

	return {
		readyCount = readyCount,
		loginCalendar = loginCalendar,
		rebirth = rebirth,
		offlineHarvest = {
			cash = offlineCash,
			organParts = offlineParts,
			awaySeconds = offlineSeconds,
			canClaim = offlineCanClaim,
			armySummary = armySummary,
		},
	}
end

-- ============================================================================
-- SECTION 3 : NETTOYAGE, BOUCLE MINUIT UTC & INITIALISATION REMOTES
-- ============================================================================

--[[
	Nettoie l'état en mémoire associé au joueur lors de sa déconnexion.
]]
function QuestService.CleanupPlayer(player: Player)
	notifiedAchievements[player] = nil
	dirtyStateByPlayer[player] = nil
end

--[[
	Lance la boucle périodique (toutes les 15 secondes) détectant le passage au
	jour UTC suivant. Lors du changement de jour, réinitialise les quêtes des
	joueurs en ligne, envoie un toast et pousse le nouvel état client.
]]
function QuestService.StartMidnightResetLoop()
	if midnightLoopStarted then
		return
	end
	midnightLoopStarted = true

	local ctx = getCtx()
	local GameConfig = ctx.GameConfig
	local lastCheckedUtcDay = if type(GameConfig.GetUtcDayKey) == "function" then GameConfig.GetUtcDayKey() else ""

	task.spawn(function()
		while true do
			task.wait(15)
			local nowDay = if type(GameConfig.GetUtcDayKey) == "function"
				then GameConfig.GetUtcDayKey()
				else lastCheckedUtcDay
			if nowDay ~= lastCheckedUtcDay then
				lastCheckedUtcDay = nowDay
				for _, p in ipairs(Players:GetPlayers()) do
					local profile = ctx.ProfileStore.GetProfile(p)
					local plot = ctx.GetPlayerPlot(p)
					if p.Parent and profile and plot then
						QuestService.EnsureDailyQuestsForToday(profile)
						QuestService.MarkDirty(p, "both")
						ctx.Remotes.VisualFX:FireClient(p, "Toast", {
							message = "🌅 Nouvelles Quêtes Journalières disponibles !",
						})
						ctx.PushGameState(p)
					end
				end
			end
		end
	end)
end

--[[
	Initialise le service avec son contexte et connecte le RemoteEvent de
	réclamation des récompenses (`ClaimQuestReward`).
]]
function QuestService.Init(ctx: QuestContext)
	serviceCtx = ctx

	if claimConnection then
		claimConnection:Disconnect()
		claimConnection = nil
	end

	claimConnection = ctx.Remotes.ClaimQuestReward.OnServerEvent:Connect(
		function(player: Player, category: any, questId: any)
			if
				not ctx.CheckRateLimit(player, "ClaimQuestReward")
				or type(category) ~= "string"
				or type(questId) ~= "string"
			then
				return
			end

			local profile = ctx.ProfileStore.GetProfile(player)
			if not profile then
				return
			end

			QuestService.EnsureDailyQuestsForToday(profile)

			if category == "daily" then
				local dailyDefs = if type(ctx.GameConfig.GetDailyQuestsForDay) == "function"
					then ctx.GameConfig.GetDailyQuestsForDay(profile.dailyQuests.dayKey)
					else {}
				local matchedQuest: any = nil
				for _, q in ipairs(dailyDefs) do
					if q.id == questId then
						matchedQuest = q
						break
					end
				end
				if not matchedQuest then
					return
				end
				if profile.dailyQuests.claimed[questId] == true then
					return
				end
				local target = math.max(1, tonumber(matchedQuest.target) or 1)
				local prog = tonumber(profile.dailyQuests.progress[questId]) or 0
				if prog < target then
					return
				end

				local reward = math.max(0, math.floor(tonumber(matchedQuest.reward) or 0))
				profile.dailyQuests.claimed[questId] = true
				profile.cash += reward
				QuestService.MarkDirty(player, "quests")
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = string.format(
						"🎁 Prime réclamée (%s) : +%d $ !",
						tostring(matchedQuest.title),
						reward
					),
					color = Color3.fromRGB(65, 220, 120),
					sound = "QuestClaim",
				})
				ctx.PushGameState(player)
			elseif category == "achievement" then
				local ach = if type(ctx.GameConfig.GetAchievementById) == "function"
					then ctx.GameConfig.GetAchievementById(questId)
					else nil
				if not ach then
					return
				end
				if profile.achievements[questId] == true then
					return
				end
				local target = math.max(1, tonumber(ach.target) or 1)
				if QuestService.GetAchievementProgress(profile, ach) < target then
					return
				end

				local reward = math.max(0, math.floor(tonumber(ach.reward) or 0))
				profile.achievements[questId] = true
				profile.cash += reward
				QuestService.MarkDirty(player, "quests")
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = string.format("🏆 Succès réclamé (%s) : +%d $ !", tostring(ach.title), reward),
					color = Color3.fromRGB(255, 210, 60),
					sound = "QuestClaim",
				})
				ctx.PushGameState(player)
			end
		end
	)
end

return QuestService
