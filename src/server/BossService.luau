--!strict
--[[
	================================================================================
	BossService.luau — Combats de Boss Épiques & Coffre « 1 parmi 3 » (Étape 18)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle et sa structure de manière claire.

	Rôle du module :
	  - Gérer l'attaque spéciale périodique du Méga-Zombie Boss (`TickBossShockwave`) :
	    toutes les 5.5 s, envoie une onde de choc qui étourdit pendant 2.0 s la
	    première plante exposée sur sa ligne (impossible de tirer ni produire).
	  - Construire les données de la barre de PV de Boss affichée en haut d'écran
	    (`BuildBossBarPayload`) et notifier le client en temps réel.
	  - Ouvrir un Coffre de Boss « 1 graine au choix parmi 3 » côté serveur
	    (`OpenBossChest`) à la mort d'un Boss, avec validation anti-duplication
	    lors de la réclamation (`ClaimBossChestChoice`).
	================================================================================
]]

export type BossShockwavePlant = {
	row: number,
	col: number,
	localX: number,
	stunTimer: number,
	worldPos: Vector3,
}

export type BossChestChoice = {
	index: number,
	seed: any,
	displayName: string,
	rarity: string,
	category: string,
	categoryLabel: string,
	element: string,
	trait: string,
	color: Color3,
	genes: { Degats: number, Cadence: number, Vitalite: number, Rendement: number },
	statsSummary: string,
}

export type PendingBossChest = {
	wave: number,
	choices: { BossChestChoice },
}

export type BossServiceDeps = {
	GameConfig: any,
	GeneticsSystem: any,
	GeneticsService: any,
	VisualFXRemote: RemoteEvent?,
	PushGameState: ((player: Player, mode: ("full" | "fast")?) -> ())?,
	GetPlotTileInstance: ((plot: { [string]: any }, row: number, col: number) -> BasePart?)?,
}

local BossService = {}

-- Intervalle entre deux ondes de choc du Boss et durée d'étourdissement
local BOSS_SHOCKWAVE_INTERVAL = 5.5
local BOSS_STUN_DURATION = 2.0

-- Catégories esthétiques mises en avant dans le Coffre de Boss V1.0
local EXOTIC_CATEGORIES_V1: { string } = {
	"FrutigerAero",
	"Cyberpunk",
	"Cristal",
}

local BONUS_TRAITS: { string } = {
	"DoubleTir",
	"Perforant",
	"Epines",
	"Magnetique",
}

local deps: BossServiceDeps = (nil :: any) :: BossServiceDeps
-- File FIFO par joueur pour ne jamais écraser un coffre en attente sur les vagues multi-boss (V10+)
local pendingChestQueues: { [Player]: { PendingBossChest } } = {}
local chestIdCounter = 0

--[[
	Initialise `BossService` avec les références aux modules partagés et remotes.
]]
function BossService.Init(context: BossServiceDeps)
	deps = context
end

--[[
	Supprime les coffres en attente d'un joueur lors de sa déconnexion.
]]
function BossService.ClearPlayer(player: Player)
	pendingChestQueues[player] = nil
end

--[[
	Attribue silencieusement le Choix #1 (meilleure rareté garantie) de chaque coffre
	de Boss encore en attente avant la sauvegarde DataStore de déconnexion.
]]
function BossService.AutoClaimPendingChestsOnLeave(player: Player, profile: { [string]: any }?): number
	local queue = pendingChestQueues[player]
	if not queue or #queue == 0 or not profile or not deps or not deps.GeneticsService then
		return 0
	end
	-- Vide immédiatement la file (anti-duplication strict)
	pendingChestQueues[player] = nil
	local granted = 0
	for _, chest in ipairs(queue) do
		local chosen: BossChestChoice? = if type(chest.choices) == "table" then chest.choices[1] else nil
		if chosen and chosen.seed then
			local ok = pcall(function()
				deps.GeneticsService.GrantCustomSeedOrQueue(player, profile, chosen.seed, "BossChest")
			end)
			if ok then
				granted += 1
			end
		end
	end
	return granted
end

--[[
	Indique si le joueur possède actuellement au moins un Coffre de Boss non réclamé
	(permet notamment de mettre en pause le mode Auto-Vague le temps du choix).
]]
function BossService.HasPendingChest(player: Player): boolean
	local q = pendingChestQueues[player]
	return q ~= nil and #q > 0
end

--[[
	Exécute le minuteur d'onde de choc sur un `ZombieBoss` actif et étourdit
	pendant 2 s la première plante devant lui sur sa rangée.
]]
function BossService.TickBossShockwave(state: { [string]: any }, boss: { [string]: any }, dt: number): boolean
	if boss.typeId ~= "ZombieBoss" or (boss.hp or 0) <= 0 then
		return false
	end

	boss.bossShockwaveTimer = (boss.bossShockwaveTimer or 0) + dt
	if boss.bossShockwaveTimer < BOSS_SHOCKWAVE_INTERVAL then
		return false
	end
	boss.bossShockwaveTimer = 0

	local rowPlants = if type(state.plants) == "table" then state.plants[boss.row] else nil
	if type(rowPlants) ~= "table" then
		return false
	end

	local cols = tonumber(deps.GameConfig.GRID and deps.GameConfig.GRID.COLS) or 9
	local targetPlant: BossShockwavePlant? = nil

	-- Priorité : la plante la plus avancée (col max) devant le Boss non encore étourdie
	for c = cols, 1, -1 do
		local cand = rowPlants[c]
		if cand and (cand.localX or 0) <= (boss.localX or 0) + 2 and (cand.stunTimer or 0) <= 0 then
			targetPlant = cand
			break
		end
	end

	-- Repli : n'importe quelle plante sur la même ligne si toutes étaient déjà étourdies
	if not targetPlant then
		for c = cols, 1, -1 do
			local cand = rowPlants[c]
			if cand then
				targetPlant = cand
				break
			end
		end
	end

	if not targetPlant then
		return false
	end

	targetPlant.stunTimer = BOSS_STUN_DURATION
	if deps.GetPlotTileInstance then
		local tile = deps.GetPlotTileInstance(state.plot, targetPlant.row, targetPlant.col)
		if tile then
			tile:SetAttribute("Stunned", true)
		end
	end

	local bossWorldPos = if boss.model and boss.model.PrimaryPart
		then boss.model.PrimaryPart.Position
		else (state.plot.originCFrame * CFrame.new(boss.localX or 0, 3.0, boss.localZ or 0)).Position

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireClient(state.owner, "BossShockwave", {
			origin = bossWorldPos,
			position = bossWorldPos,
			targetPosition = targetPlant.worldPos,
			duration = BOSS_STUN_DURATION,
		})
	end
	return true
end

--[[
	Agrège les PV de tous les `ZombieBoss` vivants d'une parcelle pour la barre
	de Boss en haut d'écran. Retourne `nil` si aucun Boss n'est actif.
]]
function BossService.BuildBossBarPayload(state: { [string]: any }?): { [string]: any }?
	if type(state) ~= "table" or type(state.zombies) ~= "table" then
		return nil
	end

	local totalHp = 0
	local totalMaxHp = 0
	local count = 0
	local hasBoss = false
	local hasTitan = false
	for _, zombie in ipairs(state.zombies) do
		if
			(zombie.typeId == "ZombieBoss" or zombie.typeId == "ZombieTitanChantier" or zombie.isMiniBoss == true)
			and (zombie.hp or 0) > 0
		then
			count += 1
			totalHp += math.max(0, zombie.hp or 0)
			totalMaxHp += math.max(1, zombie.maxHp or 1)
			if zombie.typeId == "ZombieBoss" then
				hasBoss = true
			else
				hasTitan = true
			end
		end
	end

	if count == 0 then
		return nil
	end

	local baseLabel = if hasBoss
		then "👑 Méga-Zombie Boss"
		elseif hasTitan then "🚧 Titan du Chantier (Mini-Boss)"
		else "👑 Boss"

	return {
		active = true,
		name = if count > 1 then string.format("%s (×%d)", baseLabel, count) else baseLabel,
		isMiniBoss = not hasBoss and hasTitan,
		hp = math.round(totalHp),
		maxHp = math.round(totalMaxHp),
		wave = tonumber(state.wave) or 5,
		count = count,
		mutations = tostring(state.mutationSummary or ""),
	}
end

-- Sélectionne une espèce débloquée par le joueur (ou tirée parmi tout le catalogue)
local function pickSpeciesPool(profile: { [string]: any }?): { string }
	local GameConfig = deps.GameConfig
	local unlocked: { string } = {}
	if type(profile) == "table" and type(profile.unlockedPlants) == "table" then
		for plantId, ok in pairs(profile.unlockedPlants) do
			if ok == true and GameConfig.PLANTS[plantId] ~= nil then
				table.insert(unlocked, plantId)
			end
		end
	end
	-- Ajoute aussi CactusTungTung/ChampiAcide sur les vagues avancées pour varier les récompenses
	if #unlocked < 2 then
		for _, fallbackId in ipairs({ "TournesolSkibidi", "PistoSigma", "NoixGigaChad", "CactusTungTung" }) do
			if GameConfig.PLANTS[fallbackId] ~= nil then
				table.insert(unlocked, fallbackId)
			end
		end
	end
	return unlocked
end

-- Génère une proposition individuelle pour le coffre 1 parmi 3
local function buildChestChoice(
	choiceIndex: number,
	speciesPool: { string },
	forceTier: "Mythique" | "Legendaire" | "Epique" | nil,
	usedSignatures: { [string]: boolean }
): BossChestChoice
	local GameConfig = deps.GameConfig
	local GeneticsSystem = deps.GeneticsSystem
	local activeElems = GeneticsSystem.ACTIVE_ELEMENTS

	local chosenSpecies = speciesPool[math.random(1, #speciesPool)]
	local chosenElem = activeElems[((choiceIndex - 1) % #activeElems) + 1]
	local chosenCat = EXOTIC_CATEGORIES_V1[((choiceIndex - 1) % #EXOTIC_CATEGORIES_V1) + 1]
	if math.random() < 0.25 then
		local allCats = GameConfig.AESTHETIC_CATEGORIES_V1
		if type(allCats) == "table" and #allCats > 0 then
			chosenCat = allCats[math.random(1, #allCats)]
		end
	end

	-- Ajustement des niveaux de gènes pour garantir le palier de rareté attendu
	local d, c, v, r = 2, 2, 1, 2
	local trait: string? = nil
	if forceTier == "Mythique" then
		d, c, v, r = 4, 4, 3, 3
		trait = BONUS_TRAITS[math.random(1, #BONUS_TRAITS)]
	elseif forceTier == "Legendaire" then
		d, c, v, r = 3, 3, 3, 2
		trait = BONUS_TRAITS[math.random(1, #BONUS_TRAITS)]
	elseif forceTier == "Epique" then
		d, c, v, r = 3, 2, 2, 2
		trait = if math.random() < 0.8 then BONUS_TRAITS[math.random(1, #BONUS_TRAITS)] else nil
	else
		d = math.random(2, 3)
		c = math.random(2, 3)
		v = math.random(1, 2)
		r = math.random(1, 2)
		if math.random() < 0.55 then
			trait = BONUS_TRAITS[math.random(1, #BONUS_TRAITS)]
		end
	end

	-- Diversifie la combinaison espèce + élément entre les 3 cartes
	local sig = chosenSpecies .. "|" .. chosenElem
	if usedSignatures[sig] then
		chosenElem = activeElems[math.random(1, #activeElems)]
		if #speciesPool > 1 then
			chosenSpecies = speciesPool[(choiceIndex % #speciesPool) + 1]
		end
	end
	usedSignatures[chosenSpecies .. "|" .. chosenElem] = true

	local dnaInput = {
		Degats = d,
		Cadence = c,
		Vitalite = v,
		Rendement = r,
		Element = chosenElem,
		TraitSpecial = trait,
	}

	local seed = GeneticsSystem.CreateSeedInstance(chosenSpecies, dnaInput, nil, nil, chosenCat)
	local stats = GeneticsSystem.ComputeStats(
		seed.primaryId,
		seed.secondaryId,
		seed.dna,
		seed.rarity,
		seed.customName,
		seed.organs
	)

	local catMeta = GameConfig.CATEGORY_META and GameConfig.CATEGORY_META[chosenCat]
	local catLabel = if catMeta and catMeta.label then tostring(catMeta.label) else chosenCat
	local rarity = tostring(seed.rarity or "Rare")
	local color = (GameConfig.SHOP_RARITY_COLORS and GameConfig.SHOP_RARITY_COLORS[rarity])
		or (GeneticsSystem.RARITY_COLORS and GeneticsSystem.RARITY_COLORS[rarity])
		or (catMeta and catMeta.color)
		or Color3.fromRGB(255, 208, 64)

	local summaryText: string
	if stats.canShoot and (tonumber(stats.damage) or 0) > 0 then
		summaryText = string.format(
			"⚔️ %d Dégâts • ⏱️ %.2fs • ❤️ %d PV",
			math.round(stats.damage or 0),
			tonumber(stats.fireRate) or 1.45,
			math.round(stats.maxHp or 100)
		)
	elseif stats.canFarm and (tonumber(stats.sunProduction) or 0) > 0 then
		summaryText = string.format(
			"☀️ +%d$/%ds • ❤️ %d PV",
			math.round(stats.sunProduction or 0),
			math.round(stats.sunInterval or 10),
			math.round(stats.maxHp or 100)
		)
	else
		summaryText = string.format(
			"🛡️ Tank %d PV • Coût %d $",
			math.round(stats.maxHp or 100),
			math.round(stats.cost or 80)
		)
	end

	return {
		index = choiceIndex,
		seed = seed,
		displayName = tostring(stats.displayName or chosenSpecies),
		rarity = rarity,
		category = chosenCat,
		categoryLabel = catLabel,
		element = tostring(seed.dna.Element or chosenElem),
		trait = tostring(seed.dna.TraitSpecial or "Aucun"),
		color = color,
		genes = {
			Degats = tonumber(seed.dna.Degats) or d,
			Cadence = tonumber(seed.dna.Cadence) or c,
			Vitalite = tonumber(seed.dna.Vitalite) or v,
			Rendement = tonumber(seed.dna.Rendement) or r,
		},
		statsSummary = summaryText,
	}
end

--[[
	Génère un Coffre de Boss « 1 parmi 3 » pour le joueur et l'enregistre côté serveur.
]]
function BossService.OpenBossChest(player: Player, profile: { [string]: any }?, waveNumber: number)
	if not player or not player.Parent or not profile then
		return
	end

	local GameConfig = deps.GameConfig
	local wave = math.max(5, math.floor(waveNumber or 5))

	-- Récompense directe de Pièces d'Organes à la mort d'un Boss
	local dropsCfg = if type(GameConfig.ORGAN_PARTS_DROPS) == "table" then GameConfig.ORGAN_PARTS_DROPS else nil
	local bossParts = math.max(0, math.floor(tonumber(dropsCfg and dropsCfg.BOSS_KILL_BONUS) or 3))
	if bossParts > 0 then
		profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + bossParts
		if deps.VisualFXRemote then
			deps.VisualFXRemote:FireClient(player, "Toast", {
				message = string.format("⚙️ +%d Pièces d'Organes du Boss !", bossParts),
				color = Color3.fromRGB(115, 225, 255),
			})
		end
	end

	local speciesPool = pickSpeciesPool(profile)
	local usedSignatures: { [string]: boolean } = {}
	local rebirthCount = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
	local luckBonus = if type(GameConfig.GetRebirthLuckBonus) == "function"
		then (tonumber(GameConfig.GetRebirthLuckBonus(rebirthCount)) or 0)
		else math.min(0.50, rebirthCount * 0.05)

	-- Au moins 1 Épique dès Vague 5 ; Légendaire/Mythique progressif dès Vague 10+ et avec chance Rebirth
	local choices: { BossChestChoice } = {}
	for i = 1, 3 do
		local forceTier: "Mythique" | "Legendaire" | "Epique" | nil = nil
		if i == 1 then
			local mythicChance = if wave >= 10 then math.min(0.85, 0.35 + luckBonus) else luckBonus
			if mythicChance > 0 and math.random() < mythicChance then
				forceTier = "Mythique"
			else
				forceTier = if wave >= 10 then "Legendaire" else "Epique"
			end
		elseif i == 2 then
			if wave >= 10 then
				forceTier = "Epique"
			elseif luckBonus > 0 and math.random() < luckBonus then
				forceTier = "Legendaire"
			end
		elseif i == 3 and luckBonus > 0 and math.random() < (luckBonus * 0.5) then
			forceTier = "Epique"
		end
		table.insert(choices, buildChestChoice(i, speciesPool, forceTier, usedSignatures))
	end

	chestIdCounter += 1
	local queue = pendingChestQueues[player]
	if not queue then
		queue = {}
		pendingChestQueues[player] = queue
	end
	table.insert(
		queue,
		{
			chestId = chestIdCounter,
			wave = wave,
			choices = choices,
		} :: any
	)

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireClient(player, "BossChestReady", {
			wave = wave,
		})
	end
	if deps.PushGameState then
		deps.PushGameState(player, "full")
	end
end

--[[
	Retourne le payload sérialisable du Coffre en attente pour l'interface client.
]]
function BossService.GetPendingChestPayload(player: Player): { [string]: any }?
	local queue = pendingChestQueues[player]
	local chest = if queue and #queue > 0 then queue[1] else nil
	if not chest then
		return nil
	end

	local serializedChoices: { { [string]: any } } = {}
	for _, ch in ipairs(chest.choices) do
		table.insert(serializedChoices, {
			index = ch.index,
			displayName = ch.displayName,
			rarity = ch.rarity,
			category = ch.category,
			categoryLabel = ch.categoryLabel,
			element = ch.element,
			trait = ch.trait,
			genes = ch.genes,
			statsSummary = ch.statsSummary,
		})
	end

	return {
		chestId = (chest :: any).chestId,
		remainingCount = #(queue :: { PendingBossChest }),
		wave = chest.wave,
		choices = serializedChoices,
	}
end

--[[
	Valide le choix du joueur (1..3), dépile le coffre AVANT d'ajouter la graine
	pour empêcher toute duplication, puis crédite et synchronise le joueur.
]]
function BossService.ClaimBossChestChoice(
	player: Player,
	profile: { [string]: any }?,
	choiceIndex: any
): (boolean, string?)
	local queue = pendingChestQueues[player]
	local chest = if queue and #queue > 0 then queue[1] else nil
	if not chest or not profile then
		return false, "Aucun coffre de Boss disponible."
	end
	if type(choiceIndex) ~= "number" or choiceIndex ~= math.floor(choiceIndex) then
		return false, "Choix invalide."
	end

	local chosen: BossChestChoice? = chest.choices[choiceIndex]
	if not chosen then
		return false, "Carte hors limites."
	end

	-- Dépilement immédiat AVANT l'ajout de la graine (anti-duplication strict)
	table.remove(queue :: { PendingBossChest }, 1)
	if #(queue :: { PendingBossChest }) == 0 then
		pendingChestQueues[player] = nil
	end

	local outcome = deps.GeneticsService.GrantCustomSeedOrQueue(player, profile, chosen.seed, "BossChest")
	if deps.VisualFXRemote then
		local char = player.Character
		local worldPos = if char then char:GetPivot().Position else Vector3.new(0, 4, 0)
		deps.VisualFXRemote:FireClient(player, "LootCapsule", {
			position = worldPos,
			displayName = chosen.displayName,
			rarity = chosen.rarity,
			category = chosen.category,
			categoryLabel = chosen.categoryLabel,
			color = chosen.color,
			source = "BossChest",
			outcome = outcome,
			sound = "BossChestClaim",
		})
	end
	if deps.PushGameState then
		deps.PushGameState(player, "full")
	end

	return true, outcome
end

return BossService
