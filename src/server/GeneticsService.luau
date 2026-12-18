--!strict
--[[
	================================================================================
	GeneticsService.luau — Gestion de la génétique, des graines custom & du Codex
	================================================================================
	Ce module centralise toute la logique serveur liée à la génétique des plantes :
	  1. Résolution de graines (espèces de base débloquées vs graines custom UID).
	  2. Construction des payloads réseau pour l'inventaire custom et la File de Loot.
	  3. File de Loot en attente (PendingLoot) et extraction/recyclage automatique
	     lorsque l'inventaire et la file sont pleins.
	  4. Remotes de laboratoire génétique :
	     - MutateGene       : amélioration d'un gène ou injection depuis la Banque.
	     - ExtractGene      : extraction d'un gène vers la Banque génétique.
	     - HybridizeSeeds   : croisement de deux graines et détection des recettes secrètes.
	     - ManageCustomSeed : gestion des titres Codex, récupération de la File de Loot,
	                          favoris, renommage filtré (TextService + cooldown) et recyclage.
	  5. Hook de test Studio (_TestGrantSeedLoot) pour injecter des graines de boss loot.
	================================================================================
]]

local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

export type GeneticsContext = {
	GameConfig: any,
	GeneticsSystem: any,
	ProfileStore: any,
	QuestService: any,
	Remotes: {
		MutateGene: RemoteEvent,
		ExtractGene: RemoteEvent,
		HybridizeSeeds: RemoteEvent,
		GraftOrgan: RemoteEvent,
		ManageCustomSeed: RemoteEvent,
		VisualFX: RemoteEvent,
	},
	CheckRateLimit: (player: Player, action: string) -> boolean,
	PushGameState: (player: Player, mode: ("full" | "fast")?) -> (),
	UpdatePlayerPlotSign: (player: Player) -> (),
	OnTutorialEvent: ((player: Player, eventName: string, data: { [string]: any }?) -> ())?,
}

type GeneEntry = {
	slot: string,
	value: any,
	label: string,
}

type CustomSeed = {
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

local GeneticsService = {}

-- Contexte injecté lors de GeneticsService.Init(ctx)
local context: GeneticsContext? = nil

-- Anti-spam dédié au renommage des graines custom (cooldown par joueur)
local renameTimestamps: { [Player]: number } = {}

--------------------------------------------------------------------------------
-- Utilitaires internes
--------------------------------------------------------------------------------

local function getCtx(): GeneticsContext
	local c = context
	if not c then
		error("[GeneticsService] Module utilisé avant l'appel à GeneticsService.Init(ctx)")
	end
	return c
end

local function isFiniteInt(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge and math.floor(value) == value
end

-- Capacité dynamique de graines custom selon le rang Rebirth du joueur
local function getMaxCustomSeeds(profile: any): number
	local c = getCtx()
	local ps = c.ProfileStore
	if ps and type(ps.GetMaxCustomSeeds) == "function" then
		return math.max(1, math.floor(tonumber(ps.GetMaxCustomSeeds(profile)) or 12))
	end
	return tonumber(ps and ps.MAX_CUSTOM_SEEDS) or 12
end

--------------------------------------------------------------------------------
-- Résolution des graines & sérialisation des payloads client
--------------------------------------------------------------------------------

-- Résout un `seedKey` soit vers une graine de base débloquée (GameConfig.PLANTS),
-- soit vers une graine custom possédée dans `profile.customSeeds`.
-- Retourne : (seedSpec?, isCustom, customIndex?)
function GeneticsService.ResolveSeedSpec(profile: any, seedKey: string): (any?, boolean, number?)
	local c = getCtx()
	local GameConfig = c.GameConfig
	local GeneticsSystem = c.GeneticsSystem

	if GameConfig.PLANTS[seedKey] ~= nil then
		if profile.unlockedPlants[seedKey] ~= true then
			return nil, false, nil
		end
		local baseSeed = GeneticsSystem.CreateSeedInstance(seedKey) :: CustomSeed
		return baseSeed, false, nil
	end

	for index, customSeed in ipairs(profile.customSeeds) do
		if customSeed.uid == seedKey then
			return customSeed, true, index
		end
	end

	return nil, false, nil
end

-- Construit la map complète des graines custom du joueur pour GameStateUpdate.
function GeneticsService.BuildCustomSeedsPayload(profile: any): { [string]: any }
	local GeneticsSystem = getCtx().GeneticsSystem
	local map: { [string]: any } = {}

	for _, seed in ipairs(profile.customSeeds) do
		local stats = GeneticsSystem.ComputeStats(
			seed.primaryId,
			seed.secondaryId,
			seed.dna,
			seed.rarity,
			seed.customName,
			seed.organs
		)
		map[seed.uid] = {
			seedKey = seed.uid,
			uid = seed.uid,
			primaryId = seed.primaryId,
			secondaryId = seed.secondaryId,
			plantId = seed.primaryId,
			basePlantId = seed.primaryId,
			displayName = stats.displayName,
			name = stats.displayName,
			customName = seed.customName,
			isFavorite = seed.isFavorite == true,
			recipeId = stats.recipeId,
			recipeName = stats.recipeName,
			recipeBonusLabel = stats.recipeBonusLabel,
			recipeIcon = stats.recipeIcon,
			recycleRefund = GeneticsSystem.GetRecycleRefund(seed),
			createdAt = tonumber(seed.createdAt) or 0,
			cost = stats.cost,
			plantCost = stats.cost,
			dna = seed.dna,
			genes = seed.dna,
			rarity = seed.rarity,
			category = seed.category or "BrainrotCore",
			organs = GeneticsSystem.NormalizeOrgans(seed.primaryId, seed.organs),
		}
	end

	return map
end

-- Construit la liste ordonnée des graines en attente dans la File de Loot.
function GeneticsService.BuildPendingLootPayload(profile: any): { any }
	local GeneticsSystem = getCtx().GeneticsSystem
	local list: { any } = {}

	for _, seed in ipairs(profile.pendingSeedLoot) do
		local stats = GeneticsSystem.ComputeStats(
			seed.primaryId,
			seed.secondaryId,
			seed.dna,
			seed.rarity,
			seed.customName,
			seed.organs
		)
		local bestSlot, bestVal = GeneticsSystem.PickBestGeneForExtraction(seed.dna)
		table.insert(list, {
			uid = seed.uid,
			primaryId = seed.primaryId,
			secondaryId = seed.secondaryId,
			displayName = stats.displayName,
			rarity = seed.rarity,
			category = seed.category or "BrainrotCore",
			recipeId = stats.recipeId,
			recipeIcon = stats.recipeIcon,
			recycleRefund = GeneticsSystem.GetRecycleRefund(seed),
			dna = seed.dna,
			bestGeneLabel = GeneticsSystem.GetGeneLabel(bestSlot, bestVal),
		})
	end

	return list
end

--------------------------------------------------------------------------------
-- Banque génétique & File de Loot (PendingSeedLoot)
--------------------------------------------------------------------------------

-- Extrait automatiquement le meilleur gène d'une graine vers la Banque si elle a
-- de la place, sinon recycle la graine en cash.
function GeneticsService.AutoExtractSeedToBankOrCash(_player: Player, profile: any, seed: any): (string, string)
	local c = getCtx()
	local GeneticsSystem = c.GeneticsSystem
	local MAX_GENE_BANK = c.ProfileStore.MAX_GENE_BANK

	local slot, val = GeneticsSystem.PickBestGeneForExtraction(seed.dna)
	local label = GeneticsSystem.GetGeneLabel(slot, val)
	if #profile.geneBank < MAX_GENE_BANK then
		table.insert(profile.geneBank, {
			slot = tostring(slot),
			value = val,
			label = label,
		})
		return "auto_extracted", label
	end

	local refund = GeneticsSystem.GetRecycleRefund(seed)
	profile.cash += refund
	return "auto_refunded", tostring(refund)
end

-- Donne une graine custom au joueur :
--   1. Enregistre la découverte Codex et met à jour le panneau de parcelle.
--   2. Ajoute directement à `customSeeds` si une place est libre.
--   3. Sinon place dans `pendingSeedLoot` si la file n'est pas pleine.
--   4. Sinon déclenche `AutoExtractSeedToBankOrCash` (Banque ou cash).
function GeneticsService.GrantCustomSeedOrQueue(player: Player, profile: any, seed: any, sourceLabel: string?): string
	local c = getCtx()
	local GeneticsSystem = c.GeneticsSystem
	local ProfileStore = c.ProfileStore
	local QuestService = c.QuestService
	local VisualFXRemote = c.Remotes.VisualFX
	local maxCustomSeeds = getMaxCustomSeeds(profile)
	local MAX_PENDING_LOOT = ProfileStore.MAX_PENDING_LOOT

	QuestService.RecordCodexDiscovery(player, profile, {
		plantId = seed.primaryId,
		secondaryId = seed.secondaryId,
		category = seed.category,
		element = seed.dna and seed.dna.Element,
		trait = seed.dna and seed.dna.TraitSpecial,
	})
	c.UpdatePlayerPlotSign(player)

	local stats = GeneticsSystem.ComputeStats(
		seed.primaryId,
		seed.secondaryId,
		seed.dna,
		seed.rarity,
		seed.customName,
		seed.organs
	)
	local seedTitle = tostring(stats.displayName or seed.primaryId)
	local srcSuffix = if sourceLabel and sourceLabel ~= "" then (" (" .. sourceLabel .. ")") else ""

	if #profile.customSeeds < maxCustomSeeds then
		table.insert(profile.customSeeds, seed)
		if type(QuestService.MarkDirty) == "function" then
			QuestService.MarkDirty(player, "quests")
		end
		return "added"
	elseif #profile.pendingSeedLoot < MAX_PENDING_LOOT then
		table.insert(profile.pendingSeedLoot, seed)
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format(
				"📦 Inventaire %d/%d plein ! %s%s placée en File de Loot (%d/%d) dans la Machine.",
				maxCustomSeeds,
				maxCustomSeeds,
				seedTitle,
				srcSuffix,
				#profile.pendingSeedLoot,
				MAX_PENDING_LOOT
			),
			color = Color3.fromRGB(255, 200, 60),
		})
		return "queued"
	else
		local outcome, detail = GeneticsService.AutoExtractSeedToBankOrCash(player, profile, seed)
		if outcome == "auto_extracted" then
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format(
					"🧬 File pleine → Extraction auto de %s%s : %s !",
					seedTitle,
					srcSuffix,
					detail
				),
				color = Color3.fromRGB(168, 95, 245),
			})
		else
			VisualFXRemote:FireClient(player, "Toast", {
				message = string.format(
					"♻️ File & Banque pleines → %s%s recyclée (+%s $)",
					seedTitle,
					srcSuffix,
					detail
				),
				color = Color3.fromRGB(95, 220, 130),
				sound = "ShopSell",
			})
		end
		return outcome
	end
end

-- Transfère autant de graines que possible depuis la File de Loot vers l'inventaire
-- custom (appelé notamment après un recyclage qui libère un emplacement).
function GeneticsService.DrainPendingSeedLoot(player: Player, profile: any): number
	local c = getCtx()
	local maxCustomSeeds = getMaxCustomSeeds(profile)
	local VisualFXRemote = c.Remotes.VisualFX

	local moved = 0
	while #profile.customSeeds < maxCustomSeeds and #profile.pendingSeedLoot > 0 do
		local nextSeed = table.remove(profile.pendingSeedLoot, 1)
		if nextSeed then
			table.insert(profile.customSeeds, nextSeed)
			moved += 1
		end
	end
	if moved > 0 then
		VisualFXRemote:FireClient(player, "Toast", {
			message = string.format("📥 %d graine(s) transférée(s) depuis la File de Loot !", moved),
			color = Color3.fromRGB(115, 220, 255),
		})
	end
	return moved
end

--------------------------------------------------------------------------------
-- Nettoyage à la déconnexion
--------------------------------------------------------------------------------

function GeneticsService.CleanupPlayer(player: Player)
	renameTimestamps[player] = nil
end

--------------------------------------------------------------------------------
-- Initialisation & branchement des RemoteEvents
--------------------------------------------------------------------------------

function GeneticsService.Init(ctx: GeneticsContext)
	context = ctx

	local GameConfig = ctx.GameConfig
	local GeneticsSystem = ctx.GeneticsSystem
	local ProfileStore = ctx.ProfileStore
	local QuestService = ctx.QuestService
	local Remotes = ctx.Remotes
	local VisualFXRemote = Remotes.VisualFX

	local MAX_GENE_BANK = ProfileStore.MAX_GENE_BANK
	local MAX_CUSTOM_NAME_LENGTH = ProfileStore.MAX_CUSTOM_NAME_LENGTH
	local RENAME_COOLDOWN = ProfileStore.RENAME_COOLDOWN
	local CODEX_TITLE_LABELS = ProfileStore.CODEX_TITLE_LABELS

	-- ------------------------------------------------------------------------
	-- 1) Mutation / Injection de gène (MutateGeneRemote)
	-- ------------------------------------------------------------------------
	Remotes.MutateGene.OnServerEvent:Connect(
		function(player: Player, seedKey: any, geneSlot: any, mode: any, bankIndex: any)
			if
				not ctx.CheckRateLimit(player, "MutateGene")
				or type(seedKey) ~= "string"
				or type(geneSlot) ~= "string"
				or type(mode) ~= "string"
			then
				return
			end

			local profile = ProfileStore.GetProfile(player)
			if not profile then
				return
			end

			local seedSpec, isCustom = GeneticsService.ResolveSeedSpec(profile, seedKey)
			if not seedSpec then
				return
			end

			local isInject = (mode == "Inject") or (bankIndex ~= nil)
			local cost: number? = nil
			local bankEntry: GeneEntry? = nil
			local validBankIndex: number? = nil

			if isInject then
				if not isFiniteInt(bankIndex) or bankIndex < 1 or bankIndex > #profile.geneBank then
					return
				end
				bankEntry = profile.geneBank[bankIndex]
				if not bankEntry then
					return
				end
				-- Sécurité anti-exploit : interdit d'injecter un gène extrait d'un slot dans un autre slot
				if bankEntry.slot ~= geneSlot then
					VisualFXRemote:FireClient(player, "Toast", {
						message = "⚠️ Ce gène appartient au slot "
							.. tostring(bankEntry.slot)
							.. ", pas à "
							.. tostring(geneSlot)
							.. " !",
						color = Color3.fromRGB(228, 72, 82),
						sound = "Error",
					})
					return
				end
				validBankIndex = bankIndex
				cost = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.GENE_INJECT_COST)
					or tonumber(GameConfig.GENE_EXTRACT_COST)
					or 40
			else
				local currentVal = seedSpec.dna[geneSlot]
				cost = GeneticsSystem.GetUpgradeCost(geneSlot, currentVal)
				if not cost then
					return
				end
			end

			if not cost or profile.cash < cost then
				return
			end

			-- Si l'action cible une espèce de base, on crée une nouvelle graine custom
			-- dans l'inventaire du joueur (vérification de la capacité requise).
			local targetSeed: CustomSeed
			if isCustom then
				targetSeed = seedSpec
			else
				local maxCustomSeeds = getMaxCustomSeeds(profile)
				if #profile.customSeeds >= maxCustomSeeds then
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format(
							"⚠️ Inventaire graines custom plein (%d/%d) ! Recycle une graine.",
							maxCustomSeeds,
							maxCustomSeeds
						),
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
				targetSeed = GeneticsSystem.CreateSeedInstance(
					seedSpec.primaryId,
					seedSpec.dna,
					seedSpec.secondaryId,
					nil,
					seedSpec.category,
					seedSpec.organs
				) :: CustomSeed
			end

			local mutateOk = false
			if isInject and bankEntry then
				local ok = GeneticsSystem.InjectGene(targetSeed, geneSlot, bankEntry.value)
				mutateOk = (ok == true)
			else
				local ok = GeneticsSystem.UpgradeOrRollGene(targetSeed, geneSlot)
				mutateOk = (ok == true)
			end

			if not mutateOk then
				return
			end

			if not isCustom then
				table.insert(profile.customSeeds, targetSeed)
			end

			if validBankIndex then
				table.remove(profile.geneBank, validBankIndex)
			end

			profile.cash -= cost
			QuestService.RecordQuestProgress(player, "MutateOrHybrid", 1)
			QuestService.RecordCodexDiscovery(player, profile, {
				plantId = targetSeed.primaryId,
				secondaryId = targetSeed.secondaryId,
				category = targetSeed.category,
				element = targetSeed.dna.Element,
				trait = targetSeed.dna.TraitSpecial,
			})
			ctx.UpdatePlayerPlotSign(player)
			VisualFXRemote:FireClient(player, "Toast", {
				message = "🧬 Mutation réussie : "
					.. GeneticsSystem.GetGeneLabel(geneSlot, targetSeed.dna[geneSlot]),
			})
			-- Déclenche le VFX ADN 3D sur la machine du joueur (Labo Hub ou Porche)
			VisualFXRemote:FireClient(player, "LabFusion", {
				action = "Mutate",
				isSecretRecipe = false,
				element = targetSeed.dna and targetSeed.dna.Element or nil,
				category = targetSeed.category,
			})
			ctx.PushGameState(player)
			if not isCustom then
				VisualFXRemote:FireClient(player, "SelectMachineSeed", { seedKey = targetSeed.uid })
			end
		end
	)

	-- ------------------------------------------------------------------------
	-- 2) Extraction d'un gène vers la Banque (ExtractGeneRemote)
	-- ------------------------------------------------------------------------
	Remotes.ExtractGene.OnServerEvent:Connect(function(player: Player, seedKey: any, geneSlot: any)
		if not ctx.CheckRateLimit(player, "ExtractGene") or type(seedKey) ~= "string" or type(geneSlot) ~= "string" then
			return
		end

		local profile = ProfileStore.GetProfile(player)
		if not profile or #profile.geneBank >= MAX_GENE_BANK then
			return
		end

		local cost = tonumber(GameConfig.GENE_EXTRACT_COST) or 40
		if profile.cash < cost then
			return
		end

		local seedSpec = GeneticsService.ResolveSeedSpec(profile, seedKey)
		if not seedSpec or seedSpec.dna[geneSlot] == nil then
			return
		end

		local value = seedSpec.dna[geneSlot]
		local label = GeneticsSystem.GetGeneLabel(geneSlot, value)

		profile.cash -= cost
		table.insert(profile.geneBank, {
			slot = geneSlot,
			value = value,
			label = label,
		})

		VisualFXRemote:FireClient(player, "Toast", {
			message = "🧬 Gène extrait : " .. label,
		})
		ctx.PushGameState(player)
	end)

	-- ------------------------------------------------------------------------
	-- 3) Hybridation de deux graines & recettes secrètes (HybridizeSeedsRemote)
	--    Prend en charge `absorbIntoA = true` pour fusionner dans A sur place.
	-- ------------------------------------------------------------------------
	Remotes.HybridizeSeeds.OnServerEvent:Connect(
		function(player: Player, seedKeyA: any, seedKeyB: any, absorbIntoA: any)
			if
				not ctx.CheckRateLimit(player, "HybridizeSeeds")
				or type(seedKeyA) ~= "string"
				or type(seedKeyB) ~= "string"
			then
				return
			end

			local profile = ProfileStore.GetProfile(player)
			if not profile then
				return
			end

			local cost = tonumber(GameConfig.HYBRIDIZE_COST) or 120
			if profile.cash < cost then
				return
			end

			local specA, isCustomA, customIdxA = GeneticsService.ResolveSeedSpec(profile, seedKeyA)
			local specB, isCustomB, customIdxB = GeneticsService.ResolveSeedSpec(profile, seedKeyB)
			if not specA or not specB then
				return
			end

			-- Sécurité anti-exploit : interdit l'auto-hybridation sur la même graine custom ou l'absorption d'un Favori non consommé
			if seedKeyA == seedKeyB or (isCustomA and isCustomB and customIdxA == customIdxB) then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "⚠️ Choisis deux graines différentes pour hybrider !",
					color = Color3.fromRGB(245, 150, 60),
					sound = "Error",
				})
				return
			end

			local doAbsorb = (absorbIntoA == true) and isCustomA and (customIdxA ~= nil)
			if doAbsorb and isCustomB and specB.isFavorite == true then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "⭐ Retire le Favori du Parent B avant de l'absorber dans le Parent A !",
					color = Color3.fromRGB(255, 200, 60),
					sound = "Error",
				})
				return
			end
			local maxCustomSeeds = getMaxCustomSeeds(profile)
			if not doAbsorb and #profile.customSeeds >= maxCustomSeeds then
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format(
						"⚠️ Inventaire graines custom plein (%d/%d) ! Recycle une graine ou absorbe dans Parent A.",
						maxCustomSeeds,
						maxCustomSeeds
					),
					color = Color3.fromRGB(245, 150, 60),
					sound = "Error",
				})
				return
			end

			local hybrid: CustomSeed
			if doAbsorb and customIdxA then
				hybrid = GeneticsSystem.HybridizeIntoExisting(specA, specB) :: CustomSeed
			else
				hybrid = GeneticsSystem.Hybridize(specA, specB) :: CustomSeed
			end
			if type(hybrid) ~= "table" then
				return
			end

			profile.cash -= cost
			if doAbsorb and customIdxA then
				profile.customSeeds[customIdxA] = hybrid
				if isCustomB and customIdxB ~= nil and customIdxB ~= customIdxA and specB.isFavorite ~= true then
					for idx, entry in ipairs(profile.customSeeds) do
						if entry.uid == specB.uid then
							table.remove(profile.customSeeds, idx)
							GeneticsService.DrainPendingSeedLoot(player, profile)
							break
						end
					end
				end
			else
				table.insert(profile.customSeeds, hybrid)
			end

			profile.stats.hybridsCreated += 1
			QuestService.RecordQuestProgress(player, "MutateOrHybrid", 1)
			QuestService.RecordCodexDiscovery(player, profile, {
				plantId = hybrid.primaryId,
				secondaryId = hybrid.secondaryId,
				category = hybrid.category,
				element = hybrid.dna and hybrid.dna.Element,
				trait = hybrid.dna and hybrid.dna.TraitSpecial,
			})
			ctx.UpdatePlayerPlotSign(player)

			local stats = GeneticsSystem.ComputeStats(
				hybrid.primaryId,
				hybrid.secondaryId,
				hybrid.dna,
				hybrid.rarity,
				hybrid.customName,
				hybrid.organs
			)
			local discoveredNewRecipe = false
			if hybrid.recipeId then
				local recipe = GeneticsSystem.GetSpecialRecipeById(hybrid.recipeId)
				if recipe and profile.discoveredRecipes[recipe.id] ~= true then
					discoveredNewRecipe = true
					profile.discoveredRecipes[recipe.id] = true
					if type(QuestService.InvalidateCodexCache) == "function" then
						QuestService.InvalidateCodexCache(profile)
					end
					local reward = math.max(0, math.floor(tonumber(recipe.discoveryReward) or 75))
					profile.cash += reward
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format(
							"🌟 RECETTE SECRÈTE DÉCOUVERTE : %s (+%d $) !",
							tostring(recipe.name),
							reward
						),
						color = Color3.fromRGB(255, 215, 65),
						sound = "SecretRecipe",
					})
				end
			end

			if not discoveredNewRecipe then
				VisualFXRemote:FireClient(player, "Toast", {
					message = (if doAbsorb then "🔄 Fusion sur place réussie : " else "🧬 Hybride créé : ")
						.. tostring(stats.displayName),
				})
			end
			if type(ctx.OnTutorialEvent) == "function" then
				ctx.OnTutorialEvent(player, "FirstGraft", { seedUid = hybrid.uid })
			end
			-- Déclenche le VFX double hélice ADN (+ animation d'assemblage Labo 3D + explosion dorée si Recette Secrète)
			local hybridRecipe = if hybrid.recipeId then GeneticsSystem.GetSpecialRecipeById(hybrid.recipeId) else nil
			local hybridAfterOrgans = table.clone(GeneticsSystem.NormalizeOrgans(hybrid.primaryId, hybrid.organs))
			VisualFXRemote:FireClient(player, "LabFusion", {
				action = "Hybrid",
				seedUid = hybrid.uid,
				primaryId = hybrid.primaryId,
				afterOrgans = hybridAfterOrgans,
				isSecretRecipe = discoveredNewRecipe,
				recipeName = if hybridRecipe then tostring(hybridRecipe.name) else nil,
				element = hybrid.dna and hybrid.dna.Element or nil,
				category = hybrid.category,
			})
			ctx.PushGameState(player)
			VisualFXRemote:FireClient(player, "SelectMachineSeed", { seedKey = hybrid.uid })
		end
	)

	-- ------------------------------------------------------------------------
	-- 3 bis) Greffe d'un organe sur graine unique (GraftOrganRemote - Étape 25)
	--        Modifie la graine existante sur place sans dupliquer l'inventaire.
	--        Inclut déjà le hook `useInventory` pour Bio-Lab / Zombie_* (V1.1).
	-- ------------------------------------------------------------------------
	Remotes.GraftOrgan.OnServerEvent:Connect(
		function(player: Player, seedKey: any, organSlot: any, sourceSpecies: any, useInventory: any)
			if
				not ctx.CheckRateLimit(player, "GraftOrgan")
				or type(seedKey) ~= "string"
				or type(organSlot) ~= "string"
				or type(sourceSpecies) ~= "string"
			then
				return
			end

			if not GeneticsSystem.IsValidOrganSpecies(sourceSpecies) then
				return
			end

			local profile = ProfileStore.GetProfile(player)
			if not profile then
				return
			end

			local seedSpec, isCustom = GeneticsService.ResolveSeedSpec(profile, seedKey)
			if not seedSpec then
				return
			end

			local fromInventory = (useInventory == true)
			local inventoryTable = (profile :: any).organInventory
			local invKey = organSlot .. ":" .. sourceSpecies
			local usedInvKey: string? = nil

			if fromInventory then
				if type(inventoryTable) ~= "table" then
					VisualFXRemote:FireClient(player, "Toast", {
						message = "⚠️ Aucun organe découpé en stock pour le moment.",
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
				if (tonumber(inventoryTable[invKey]) or 0) > 0 then
					usedInvKey = invKey
				elseif (tonumber(inventoryTable[sourceSpecies]) or 0) > 0 then
					usedInvKey = sourceSpecies
				else
					VisualFXRemote:FireClient(player, "Toast", {
						message = "⚠️ Tu ne possèdes plus cet organe en stock.",
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
			else
				-- Mode standard : greffe depuis une espèce de plante déjà débloquée
				if GameConfig.PLANTS[sourceSpecies] == nil or profile.unlockedPlants[sourceSpecies] ~= true then
					VisualFXRemote:FireClient(player, "Toast", {
						message = "🔒 Débloque d'abord cette espèce dans la Boutique pour greffer ses organes !",
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
			end

			local costInfo = GeneticsSystem.GetOrganGraftCost(organSlot, sourceSpecies, fromInventory)
			local rawCashCost = math.max(0, math.floor(tonumber(costInfo.cash) or 55))
			local wp = (profile :: any).weedProgress
			local hasLabVoucher = type(wp) == "table" and (tonumber(wp.labDiscountVouchers) or 0) > 0
			local cashCost = if hasLabVoucher then math.max(1, math.floor(rawCashCost * 0.5)) else rawCashCost
			local partsCost = math.max(0, math.floor(tonumber(costInfo.organParts) or 0))
			if profile.cash < cashCost then
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format("💸 %d $ requis pour greffer cet organe !", cashCost),
					color = Color3.fromRGB(228, 72, 82),
					sound = "Error",
				})
				return
			end
			if partsCost > 0 and (tonumber((profile :: any).organParts) or 0) < partsCost then
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format("⚙️ %d Pièce(s) d'Organe requise(s) !", partsCost),
					color = Color3.fromRGB(245, 150, 60),
					sound = "Error",
				})
				return
			end

			-- Règle Graine Unique : si déjà custom, on édite SUR PLACE sans créer de nouvelle graine
			local targetSeed: CustomSeed
			if isCustom then
				targetSeed = seedSpec
			else
				local maxCustomSeeds = getMaxCustomSeeds(profile)
				if #profile.customSeeds >= maxCustomSeeds then
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format(
							"⚠️ Inventaire graines custom plein (%d/%d) ! Recycle une graine.",
							maxCustomSeeds,
							maxCustomSeeds
						),
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
				targetSeed = GeneticsSystem.CreateSeedInstance(
					seedSpec.primaryId,
					seedSpec.dna,
					seedSpec.secondaryId,
					nil,
					seedSpec.category,
					seedSpec.organs
				) :: CustomSeed
			end

			-- Capture impérative de l'état des 6 organes AVANT la greffe pour l'animation vue explosée client
			local beforeOrgans = table.clone(GeneticsSystem.NormalizeOrgans(targetSeed.primaryId, targetSeed.organs))
			local wasAlreadyHybrid = type(targetSeed.secondaryId) == "string"
				and targetSeed.secondaryId ~= ""
				and targetSeed.secondaryId ~= targetSeed.primaryId
			if not wasAlreadyHybrid then
				for _, sp in pairs(beforeOrgans) do
					if type(sp) == "string" and sp ~= "" and sp ~= targetSeed.primaryId then
						wasAlreadyHybrid = true
						break
					end
				end
			end

			local graftOk, errMsg = GeneticsSystem.GraftOrganInPlace(targetSeed, organSlot, sourceSpecies)
			if not graftOk then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "ℹ️ " .. tostring(errMsg or "Greffe impossible sur cet organe."),
					color = Color3.fromRGB(245, 180, 65),
					sound = "Error",
				})
				return
			end
			local afterOrgans = table.clone(GeneticsSystem.NormalizeOrgans(targetSeed.primaryId, targetSeed.organs))

			if not isCustom then
				table.insert(profile.customSeeds, targetSeed)
			end

			profile.cash -= cashCost
			if hasLabVoucher and type(wp) == "table" then
				wp.labDiscountVouchers = math.max(0, math.floor(tonumber(wp.labDiscountVouchers) or 0) - 1)
			end
			if partsCost > 0 then
				local pAny: any = profile
				pAny.organParts = math.max(0, math.floor(tonumber(pAny.organParts) or 0) - partsCost)
			end
			if fromInventory and usedInvKey and type(inventoryTable) == "table" then
				inventoryTable[usedInvKey] = math.max(0, math.floor(tonumber(inventoryTable[usedInvKey]) or 1) - 1)
				if inventoryTable[usedInvKey] <= 0 then
					inventoryTable[usedInvKey] = nil
				end
			end

			if sourceSpecies ~= targetSeed.primaryId and not wasAlreadyHybrid then
				profile.stats.hybridsCreated = (tonumber(profile.stats.hybridsCreated) or 0) + 1
			end
			QuestService.RecordQuestProgress(player, "MutateOrHybrid", 1)
			QuestService.RecordCodexDiscovery(player, profile, {
				plantId = targetSeed.primaryId,
				secondaryId = targetSeed.secondaryId,
				category = targetSeed.category,
				element = targetSeed.dna and targetSeed.dna.Element,
				trait = targetSeed.dna and targetSeed.dna.TraitSpecial,
			})
			-- Débloque également la Recette Secrète si la greffe d'organes vient de la former
			local discoveredNewRecipe = false
			local recipeObj: any = nil
			if targetSeed.recipeId then
				local recipe = GeneticsSystem.GetSpecialRecipeById(targetSeed.recipeId)
				recipeObj = recipe
				if recipe and profile.discoveredRecipes[recipe.id] ~= true then
					discoveredNewRecipe = true
					profile.discoveredRecipes[recipe.id] = true
					if type(QuestService.InvalidateCodexCache) == "function" then
						QuestService.InvalidateCodexCache(profile)
					end
					local reward = math.max(0, math.floor(tonumber(recipe.discoveryReward) or 75))
					profile.cash += reward
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format(
							"🌟 RECETTE SECRÈTE DÉCOUVERTE : %s (+%d $) !",
							tostring(recipe.name),
							reward
						),
						color = Color3.fromRGB(255, 215, 65),
						sound = "SecretRecipe",
					})
				end
			end
			ctx.UpdatePlayerPlotSign(player)

			local plantDef = GameConfig.PLANTS[sourceSpecies]
			local sourceName = if plantDef then tostring(plantDef.name) else sourceSpecies
			local uiInfo = GeneticsSystem.ORGAN_UI_INFO and GeneticsSystem.ORGAN_UI_INFO[organSlot]
			local slotLabel = if uiInfo then tostring(uiInfo.shortLabel) else organSlot
			VisualFXRemote:FireClient(player, "Toast", {
				message = if hasLabVoucher
					then string.format(
						"⚙️ Organe %s greffé (%s) — Bon Labo -50 %% cash utilisé !",
						slotLabel,
						sourceName
					)
					else string.format(
						"⚙️ Organe %s greffé (%s) sur la même graine !",
						slotLabel,
						sourceName
					),
				color = Color3.fromRGB(145, 240, 95),
			})
			VisualFXRemote:FireClient(player, "LabFusion", {
				action = "Graft",
				seedUid = targetSeed.uid,
				primaryId = targetSeed.primaryId,
				organSlot = organSlot,
				sourceSpecies = sourceSpecies,
				beforeOrgans = beforeOrgans,
				afterOrgans = afterOrgans,
				isSecretRecipe = discoveredNewRecipe,
				recipeName = if recipeObj then tostring(recipeObj.name) else nil,
				element = targetSeed.dna and targetSeed.dna.Element or nil,
				category = targetSeed.category,
			})
			if type(ctx.OnTutorialEvent) == "function" then
				ctx.OnTutorialEvent(player, "FirstGraft", { seedUid = targetSeed.uid })
			end
			ctx.PushGameState(player)
			if not isCustom then
				VisualFXRemote:FireClient(player, "SelectMachineSeed", { seedKey = targetSeed.uid })
			end
		end
	)

	-- ------------------------------------------------------------------------
	-- 4) Gestion des graines custom, File de Loot & Titres Codex (ManageCustomSeedRemote)
	-- ------------------------------------------------------------------------
	Remotes.ManageCustomSeed.OnServerEvent:Connect(function(player: Player, action: any, seedUid: any, payload: any)
		if not ctx.CheckRateLimit(player, "ManageCustomSeed") or type(action) ~= "string" then
			return
		end

		local profile = ProfileStore.GetProfile(player)
		if not profile then
			return
		end

		-- Changement du titre Codex affiché sur le panneau de parcelle
		if action == "SetCodexTitle" then
			local titleId = if type(seedUid) == "string" then seedUid else ""
			if titleId == "" then
				profile.codex.activeTitleId = nil
				if type(QuestService.InvalidateCodexCache) == "function" then
					QuestService.InvalidateCodexCache(profile)
				end
				ctx.UpdatePlayerPlotSign(player)
				VisualFXRemote:FireClient(player, "Toast", {
					message = "🏷️ Titre Codex retiré.",
				})
				ctx.PushGameState(player)
				return
			end
			if CODEX_TITLE_LABELS[titleId] == nil or profile.codex.unlockedTitles[titleId] ~= true then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "🔒 Titre Codex non débloqué !",
					color = Color3.fromRGB(245, 150, 60),
					sound = "Error",
				})
				return
			end
			profile.codex.activeTitleId = titleId
			if type(QuestService.InvalidateCodexCache) == "function" then
				QuestService.InvalidateCodexCache(profile)
			end
			ctx.UpdatePlayerPlotSign(player)
			VisualFXRemote:FireClient(player, "Toast", {
				message = "👑 Titre équipé : " .. tostring(CODEX_TITLE_LABELS[titleId]),
				color = Color3.fromRGB(255, 215, 65),
			})
			ctx.PushGameState(player)
			return
		end

		-- Traitement d'une entrée dans la File de Loot (récupérer / extraire / convertir en cash)
		if action == "ClaimPendingLoot" then
			if type(payload) ~= "string" or #profile.pendingSeedLoot == 0 then
				return
			end
			local targetIdx = 1
			if type(seedUid) == "string" and seedUid ~= "" then
				local found: number? = nil
				for i, entry in ipairs(profile.pendingSeedLoot) do
					if entry.uid == seedUid then
						found = i
						break
					end
				end
				if not found then
					return
				end
				targetIdx = found
			end

			if payload == "Claim" then
				local maxCustomSeeds = getMaxCustomSeeds(profile)
				if #profile.customSeeds >= maxCustomSeeds then
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format(
							"⚠️ Inventaire %d/%d plein ! Recycle une graine d'abord.",
							maxCustomSeeds,
							maxCustomSeeds
						),
						color = Color3.fromRGB(245, 150, 60),
						sound = "Error",
					})
					return
				end
				local claimed = table.remove(profile.pendingSeedLoot, targetIdx)
				if claimed then
					table.insert(profile.customSeeds, claimed)
					VisualFXRemote:FireClient(player, "Toast", {
						message = "📥 Graine récupérée depuis la File de Loot !",
						color = Color3.fromRGB(115, 220, 255),
						sound = "QuestClaim",
					})
				end
			elseif payload == "ExtractGene" then
				local removed = table.remove(profile.pendingSeedLoot, targetIdx)
				if removed then
					local outcome, detail = GeneticsService.AutoExtractSeedToBankOrCash(player, profile, removed)
					if outcome == "auto_extracted" then
						VisualFXRemote:FireClient(player, "Toast", {
							message = "🧬 Gène extrait en Banque : " .. detail,
							color = Color3.fromRGB(168, 95, 245),
						})
					else
						VisualFXRemote:FireClient(player, "Toast", {
							message = string.format("♻️ Banque pleine → Graine convertie (+%s $) !", detail),
							color = Color3.fromRGB(95, 220, 130),
							sound = "ShopSell",
						})
					end
				end
			elseif payload == "ConvertCash" then
				local removed = table.remove(profile.pendingSeedLoot, targetIdx)
				if removed then
					local refund = GeneticsSystem.GetRecycleRefund(removed)
					profile.cash += refund
					VisualFXRemote:FireClient(player, "Toast", {
						message = string.format("♻️ Graine en file recyclée : +%d $ !", refund),
						color = Color3.fromRGB(95, 220, 130),
						sound = "ShopSell",
					})
				end
			else
				return
			end

			ctx.PushGameState(player)
			return
		end

		-- Les actions suivantes (Favori, Renommage, Recyclage) ciblent une graine custom précise
		if type(seedUid) ~= "string" or seedUid == "" then
			return
		end

		local seedSpec, isCustom, customIndex = GeneticsService.ResolveSeedSpec(profile, seedUid)
		if not seedSpec or not isCustom or not customIndex then
			return
		end

		if action == "ToggleFavorite" then
			seedSpec.isFavorite = not (seedSpec.isFavorite == true)
			VisualFXRemote:FireClient(player, "Toast", {
				message = if seedSpec.isFavorite
					then "⭐ Épinglée en favori en tête de Hotbar !"
					else "☆ Retirée des favoris.",
				color = Color3.fromRGB(255, 210, 65),
			})
			ctx.PushGameState(player)
		elseif action == "Rename" then
			if type(payload) ~= "string" then
				return
			end
			local cleaned = ProfileStore.TrimAndSingleLine(payload)
			if cleaned == "" then
				seedSpec.customName = nil
				VisualFXRemote:FireClient(player, "Toast", {
					message = "✏️ Nom réinitialisé.",
				})
				ctx.PushGameState(player)
				return
			end

			if #cleaned > MAX_CUSTOM_NAME_LENGTH then
				cleaned = string.sub(cleaned, 1, MAX_CUSTOM_NAME_LENGTH)
			end

			-- Cooldown anti-spam TextService
			local now = os.clock()
			local lastRename = renameTimestamps[player]
			if lastRename and (now - lastRename) < RENAME_COOLDOWN then
				local left = math.max(1, math.ceil(RENAME_COOLDOWN - (now - lastRename)))
				VisualFXRemote:FireClient(player, "Toast", {
					message = string.format("⏳ Attends encore %ds avant de renommer une graine.", left),
					color = Color3.fromRGB(245, 150, 60),
					sound = "Error",
				})
				return
			end

			-- Verrouille le cooldown AVANT le yield TextService pour bloquer les requêtes concurrentes
			renameTimestamps[player] = now

			-- Filtrage Roblox TextService via ProfileStore
			local filterOk, filtered = ProfileStore.FilterCustomSeedName(player, cleaned)
			if not filterOk or not filtered then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "⚠️ Nom refusé ou filtrage indisponible.",
					color = Color3.fromRGB(228, 72, 82),
					sound = "Error",
				})
				return
			end

			-- Re-vérifie après le yield TextService que le joueur et la graine existent toujours
			if not player.Parent or ProfileStore.GetProfile(player) ~= profile then
				return
			end
			local liveSeedSpec, liveIsCustom = GeneticsService.ResolveSeedSpec(profile, seedUid)
			if not liveSeedSpec or not liveIsCustom or liveSeedSpec ~= seedSpec then
				return
			end

			seedSpec.customName = filtered
			VisualFXRemote:FireClient(player, "Toast", {
				message = "✏️ Graine renommée : " .. filtered,
				color = Color3.fromRGB(115, 220, 255),
			})
			ctx.PushGameState(player)
		elseif action == "Recycle" then
			-- Protection contre le recyclage accidentel d'une graine favorite
			if seedSpec.isFavorite == true then
				VisualFXRemote:FireClient(player, "Toast", {
					message = "⭐ Retire d'abord le favori avant de recycler cette graine !",
					color = Color3.fromRGB(255, 200, 60),
					sound = "Error",
				})
				return
			end
			-- Bloque la faille d'organe gratuit à 5 $ : +1 ⚙️ uniquement si la graine est hybride,
			-- possède au moins 1 organe greffé étranger, ou est de rareté supérieure à "Commun"
			local isHybridSeed = type(seedSpec.secondaryId) == "string"
				and seedSpec.secondaryId ~= ""
				and seedSpec.secondaryId ~= seedSpec.primaryId
			local hasForeignOrgan = false
			if type(seedSpec.organs) == "table" then
				for _, sp in pairs(seedSpec.organs) do
					if type(sp) == "string" and sp ~= "" and sp ~= seedSpec.primaryId then
						hasForeignOrgan = true
						break
					end
				end
			end
			local isRareOrAbove = type(seedSpec.rarity) == "string"
				and seedSpec.rarity ~= ""
				and seedSpec.rarity ~= "Commun"
			local grantsOrganPart = isHybridSeed or hasForeignOrgan or isRareOrAbove

			local refund = GeneticsSystem.GetRecycleRefund(seedSpec)
			table.remove(profile.customSeeds, customIndex)
			profile.cash += refund
			if grantsOrganPart then
				profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + 1
			end
			GeneticsService.DrainPendingSeedLoot(player, profile)
			VisualFXRemote:FireClient(player, "Toast", {
				message = if grantsOrganPart
					then string.format("♻️ Graine recyclée : +%d $ & +1 ⚙️ !", refund)
					else string.format("♻️ Graine recyclée : +%d $ !", refund),
				color = Color3.fromRGB(95, 220, 130),
				sound = "ShopSell",
			})
			ctx.PushGameState(player)
		end
	end)

	-- ------------------------------------------------------------------------
	-- 5) BindableEvent de test Studio (_TestGrantSeedLoot)
	-- ------------------------------------------------------------------------
	local existingTestLoot = ServerScriptService:FindFirstChild("_TestGrantSeedLoot")
	if existingTestLoot then
		existingTestLoot:Destroy()
	end
	if RunService:IsStudio() then
		local testLootBindable = Instance.new("BindableEvent")
		testLootBindable.Name = "_TestGrantSeedLoot"
		testLootBindable.Parent = ServerScriptService
		testLootBindable.Event:Connect(
			function(
				player: Player,
				plantId: string?,
				count: number?,
				categoryOverride: string?,
				traitOverride: string?
			)
				local profile = ProfileStore.GetProfile(player)
				if not profile then
					return
				end
				local species = if type(plantId) == "string" and GameConfig.PLANTS[plantId] ~= nil
					then plantId
					else "PistoSigma"
				local total = math.clamp(math.floor(tonumber(count) or 1), 1, 25)
				local activeElems = GeneticsSystem.ACTIVE_ELEMENTS
				local chosenCat = if ProfileStore.IsValidCodexCategory(categoryOverride)
					then categoryOverride
					else "BrainrotCore"
				for i = 1, total do
					local elem = activeElems[((i - 1) % #activeElems) + 1]
					local seed = GeneticsSystem.CreateSeedInstance(species, {
						Degats = 2,
						Cadence = 2,
						Element = elem,
						TraitSpecial = if type(traitOverride) == "string" then traitOverride else nil,
					}, nil, nil, chosenCat) :: CustomSeed
					GeneticsService.GrantCustomSeedOrQueue(player, profile, seed, "BossLoot")
				end
				ctx.PushGameState(player)
			end
		)
	end
end

return GeneticsService
