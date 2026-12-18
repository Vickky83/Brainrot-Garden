--!strict
--[[
	================================================================================
	LootCapsuleService.luau — Capsules de Butin & Graines Rares (Étape 17)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle et sa structure de manière claire.

	Rôle du module :
	  - Centraliser les probabilités de drop de **Capsules Graines Rares** lorsqu'un
	    zombie élite (`ZombieBouclier`, `ZombieConeTriple`, `ZombieVRGlitch`,
	    `ZombieInvoqueur`), un `ZombieTresor` ou un `ZombieBoss` est éliminé.
	  - Générer côté serveur des graines custom (`CustomSeed`) avec des gènes
	    avantageux, des catégories esthétiques V1.0 (FrutigerAero, Cyberpunk, Cristal)
	    et parfois un trait spécial pour les récompenses de Boss / Trésor.
	  - Créditer de façon sécurisée le joueur via `GeneticsService.GrantCustomSeedOrQueue`
	    et déclencher l'effet visuel `LootCapsule` côté client.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = (require :: any)(Shared:WaitForChild("GameConfig"))
local GeneticsSystem = (require :: any)(Shared:WaitForChild("GeneticsSystem"))

export type CapsuleLootResult = {
	seed: any,
	displayName: string,
	rarity: string,
	category: string,
	categoryLabel: string,
	color: Color3,
	source: string,
}

export type LootDeps = {
	GeneticsService: any,
	VisualFXRemote: RemoteEvent?,
	PushGameState: ((player: Player, mode: ("full" | "fast")?) -> ())?,
}

local LootCapsuleService = {}

-- Catégories esthétiques mises en avant pour les capsules rares V1.0
local EXOTIC_CATEGORIES_V1: { string } = {
	"FrutigerAero",
	"Cyberpunk",
	"Cristal",
}

-- Traits spéciaux possibles sur les capsules Trésor / Boss
local BONUS_TRAITS: { string } = {
	"Perforant",
	"DoubleTir",
	"Epines",
	"Magnetique",
}

-- Probabilité de chute d'une capsule selon l'archétype, la vague et le bonus météo
function LootCapsuleService.GetCapsuleDropChance(
	zombieTypeId: string,
	waveNumber: number,
	weatherBonusChance: number?
): number
	local cfg = GameConfig.ZOMBIES[zombieTypeId]
	local baseChance = if cfg and cfg.capsuleChance ~= nil then (tonumber(cfg.capsuleChance) or 0) else 0
	if baseChance <= 0 then
		return 0
	end
	if zombieTypeId == "ZombieBoss" then
		return 1.0
	end
	-- Sur les vagues 1 et 2, seuls Trésor/Boss ou élites peuvent droper ; léger bonus dès vague 3+
	local wave = math.max(1, math.floor(waveNumber or 1))
	local waveBonus = if wave >= 3 then math.min(0.12, (wave - 2) * 0.015) else 0
	local weatherExtra = math.max(0, tonumber(weatherBonusChance) or 0)
	return math.clamp(baseChance + waveBonus + weatherExtra, 0, 0.95)
end

-- Choisit une espèce débloquée par le joueur (ou PistoSigma par défaut)
local function pickUnlockedSpecies(profile: { [string]: any }?): string
	local unlockedList: { string } = {}
	if type(profile) == "table" and type(profile.unlockedPlants) == "table" then
		for plantId, isUnlocked in pairs(profile.unlockedPlants) do
			if isUnlocked == true and GameConfig.PLANTS[plantId] ~= nil then
				table.insert(unlockedList, plantId)
			end
		end
	end
	if #unlockedList == 0 then
		table.insert(unlockedList, "PistoSigma")
	end
	return unlockedList[math.random(1, #unlockedList)]
end

-- Choisit une catégorie V1.0 avec forte chance d'obtenir une variante exotique ou météo
local function pickCapsuleCategory(zombieTypeId: string, boostCategory: string?): string
	if
		type(boostCategory) == "string"
		and GameConfig.CATEGORY_META
		and GameConfig.CATEGORY_META[boostCategory] ~= nil
	then
		if math.random() < 0.70 then
			return boostCategory
		end
	end
	local exoticChance = if zombieTypeId == "ZombieBoss"
		then 0.75
		elseif zombieTypeId == "ZombieTresor" then 0.65
		else 0.45
	if math.random() < exoticChance then
		return EXOTIC_CATEGORIES_V1[math.random(1, #EXOTIC_CATEGORIES_V1)]
	end
	local allCats = GameConfig.AESTHETIC_CATEGORIES_V1
	if type(allCats) == "table" and #allCats > 0 then
		return allCats[math.random(1, #allCats)]
	end
	return "BrainrotCore"
end

--[[
	Effectue le tirage aléatoire et construit l'instance `CustomSeed` de la capsule.
	Retourne `nil` si le tirage échoue (sauf si `forceDrop == true`).
]]
function LootCapsuleService.RollAndCreateCapsuleSeed(
	profile: { [string]: any }?,
	zombieTypeId: string,
	waveNumber: number,
	forceDrop: boolean?,
	weatherBonus: { capsuleBonus: number?, boostCategory: string? }?
): CapsuleLootResult?
	local bonusChance = if type(weatherBonus) == "table" then weatherBonus.capsuleBonus else nil
	local boostCat = if type(weatherBonus) == "table" then weatherBonus.boostCategory else nil
	local chance = if forceDrop == true
		then 1.0
		else LootCapsuleService.GetCapsuleDropChance(zombieTypeId, waveNumber, bonusChance)
	if chance <= 0 then
		return nil
	end
	if forceDrop ~= true and math.random() > chance then
		return nil
	end

	local wave = math.max(1, math.floor(waveNumber or 1))
	local species = pickUnlockedSpecies(profile)
	local activeElems = GeneticsSystem.ACTIVE_ELEMENTS
	local chosenElem = activeElems[math.random(1, #activeElems)]
	local chosenCat = pickCapsuleCategory(zombieTypeId, boostCat)

	-- Qualité des gènes selon l'archétype et la progression de vague
	local minAttack = if zombieTypeId == "ZombieBoss" or wave >= 5 then 2 else 1
	local maxAttack = if zombieTypeId == "ZombieBoss" or zombieTypeId == "ZombieTresor" then 3 else 2
	local trait: string? = nil
	local traitChance = if zombieTypeId == "ZombieBoss"
		then 1.0
		elseif zombieTypeId == "ZombieTresor" then 0.45
		else 0.20
	if math.random() < traitChance then
		trait = BONUS_TRAITS[math.random(1, #BONUS_TRAITS)]
	end

	local dnaInput = {
		Degats = math.random(minAttack, maxAttack),
		Cadence = math.random(minAttack, maxAttack),
		Vitalite = math.random(1, 2),
		Rendement = math.random(1, 2),
		Element = chosenElem,
		TraitSpecial = trait,
	}

	local seed = GeneticsSystem.CreateSeedInstance(species, dnaInput, nil, nil, chosenCat)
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
	local rarityColor = (GameConfig.SHOP_RARITY_COLORS and GameConfig.SHOP_RARITY_COLORS[rarity])
		or (catMeta and catMeta.color)
		or Color3.fromRGB(255, 208, 64)

	local sourceTag = if zombieTypeId == "ZombieBoss"
		then "Boss"
		elseif zombieTypeId == "ZombieTresor" then "Tresor"
		else "Capsule"

	return {
		seed = seed,
		displayName = tostring(stats.displayName or species),
		rarity = rarity,
		category = chosenCat,
		categoryLabel = catLabel,
		color = rarityColor,
		source = sourceTag,
	}
end

--[[
	Tente de faire tomber une Capsule Graine Rare à la mort d'un zombie et
	crédite le joueur côté serveur via `GeneticsService.GrantCustomSeedOrQueue`.
]]
function LootCapsuleService.TryDropCapsule(
	player: Player,
	profile: { [string]: any }?,
	zombieTypeId: string,
	waveNumber: number,
	worldPos: Vector3,
	deps: LootDeps,
	forceDrop: boolean?,
	weatherBonus: { capsuleBonus: number?, boostCategory: string? }?
): (boolean, CapsuleLootResult?, string?)
	if not player or not player.Parent or not profile or not deps or not deps.GeneticsService then
		return false, nil, nil
	end

	local capsule =
		LootCapsuleService.RollAndCreateCapsuleSeed(profile, zombieTypeId, waveNumber, forceDrop, weatherBonus)
	if not capsule then
		return false, nil, nil
	end

	local outcome = deps.GeneticsService.GrantCustomSeedOrQueue(player, profile, capsule.seed, capsule.source)
	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireClient(player, "LootCapsule", {
			position = worldPos,
			displayName = capsule.displayName,
			rarity = capsule.rarity,
			category = capsule.category,
			categoryLabel = capsule.categoryLabel,
			color = capsule.color,
			source = capsule.source,
			outcome = outcome,
		})
	end
	if deps.PushGameState then
		deps.PushGameState(player, "full")
	end

	return true, capsule, outcome
end

return LootCapsuleService
