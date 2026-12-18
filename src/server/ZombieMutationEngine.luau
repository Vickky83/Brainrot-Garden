--!strict
--[[
	================================================================================
	ZombieMutationEngine.luau — Moteur de Mutation Adaptative v2 & Aperçu Vague
	================================================================================
	Analyse la défense de la parcelle (y compris l'élément Brainrot et les tirs
	Perforants), applique une pondération glissante sur les 2 dernières vagues
	et sélectionne de manière déterministe 1 mutation sur les Vagues 2–3 puis
	2 mutations cohérentes dès la Vague 4 (+ SurchargeBrainrot toutes les 5 vagues).
	Fournit également l'aperçu complet de la prochaine vague et les contre-faiblesses
	claires (ex. Carapace faible contre Acide ×1.25 et Perforant ×1.15).
	================================================================================
]]

export type DefenseProfile = {
	fireCount: number,
	frostCount: number,
	acidCount: number,
	brainrotCount: number,
	pierceCount: number,
	shooterCount: number,
	tankCount: number,
	farmCount: number,
	totalPlants: number,
}

export type WaveMutationResult = {
	mutations: { string },
	summary: string,
	counterTip: string,
	dominantThreat: string,
	defenseProfile: DefenseProfile,
}

export type ZombieState = {
	speed: number,
	maxHp: number,
	hp: number,
	tankMultiplier: number?,
	regenRate: number?,
	fireResist: number?,
	brainrotResist: number?,
	immuneBurn: boolean?,
	immuneSlow: boolean?,
	armorMultiplier: number?,
	canJumpTank: boolean?,
	mutations: { string }?,
	[string]: any,
}

local MUTATION_DESCRIPTIONS: { [string]: string } = {
	Ignifuge = "Ignifuge (résiste au Feu)",
	Antigivre = "Antigivre (immunisé au Gel)",
	Sauteur = "Sauteur (saute par-dessus les Tanks)",
	Carapace = "Carapace (armure renforcée)",
	Regenerant = "Régénérant (+2% PV/s)",
	SurchargeBrainrot = "Surcharge Brainrot (Élite)",
}

local MUTATION_COUNTER_TIPS: { [string]: string } = {
	Ignifuge = "❄️ Gel ou 🧪 Acide (100 % efficace)",
	Antigivre = "🔥 Feu ou 🧪 Acide",
	Sauteur = "❄️ Gel ou ⚡ Double Tir",
	Carapace = "🧪 Acide (×1.25) ou 🗡️ Perforant (×1.15)",
	Regenerant = "🔥 Feu (coupe le soin /2) ou fort DPS",
	SurchargeBrainrot = "❄️ Gel, 🧪 Acide ou 🗡️ Perforant",
}

local MUTATION_TIE_ORDER: { [string]: number } = {
	Ignifuge = 6,
	Antigivre = 5,
	SurchargeBrainrot = 4,
	Sauteur = 3,
	Carapace = 2,
	Regenerant = 1,
}

local ZOMBIE_DISPLAY_ORDER: { { id: string, icon: string, label: string } } = {
	{ id = "ZombieBasique", icon = "🧟", label = "Basique" },
	{ id = "ZombieCone", icon = "🚧", label = "Cône" },
	{ id = "ZombieConeTriple", icon = "🗼", label = "Cône ×3" },
	{ id = "ZombieBouclier", icon = "🛡️", label = "Bouclier" },
	{ id = "ZombieSprinter", icon = "⚡", label = "Sprinter" },
	{ id = "ZombieVRGlitch", icon = "🕶️", label = "VR Glitch" },
	{ id = "ZombieInvoqueur", icon = "🔮", label = "Invoqueur" },
	{ id = "ZombieTresor", icon = "💰", label = "Trésor" },
	{ id = "ZombieMini", icon = "👾", label = "Mini-Zombie" },
	{ id = "ZombieInfirmier", icon = "🩺", label = "Infirmier Patch" },
	{ id = "ZombieParkour", icon = "🏃", label = "Perche Parkour" },
	{ id = "ZombieCatapulte", icon = "🍕", label = "Catapulte Pizza" },
	{ id = "ZombieChefMetal", icon = "🍳", label = "Chef Métal" },
	{ id = "ZombieBelier", icon = "🧊", label = "Bélier Frigo" },
	{ id = "ZombieBarilTox", icon = "☢️", label = "Baril Toxique" },
	{ id = "ZombieCryo", icon = "❄️", label = "Cryo-Spray" },
	{ id = "ZombieRoller", icon = "🛼", label = "Roller" },
	{ id = "ZombieAspiCash", icon = "🧲", label = "Aspi-Cash" },
	{ id = "ZombieTambour", icon = "🥁", label = "Tambour" },
	{ id = "ZombieRuche", icon = "🐝", label = "Ruche" },
	{ id = "ZombieMiroir", icon = "🪞", label = "Miroir" },
	{ id = "ZombieFumee", icon = "💨", label = "Fumée" },
	{ id = "ZombieGigogne", icon = "🪆", label = "Gigogne" },
	{ id = "ZombieTitanChantier", icon = "🏗️", label = "Titan Chantier" },
	{ id = "ZombieBoss", icon = "👑", label = "Boss" },
}

local ZombieMutationEngine = {}
ZombieMutationEngine.MUTATION_DESCRIPTIONS = MUTATION_DESCRIPTIONS
ZombieMutationEngine.MUTATION_COUNTER_TIPS = MUTATION_COUNTER_TIPS

local function isPlantRecord(entry: any): boolean
	if type(entry) ~= "table" then
		return false
	end
	return entry.plantId ~= nil or entry.stats ~= nil or entry.cfg ~= nil or entry.element ~= nil or entry.role ~= nil
end

local function countPlantRecord(profile: DefenseProfile, plant: { [string]: any })
	local stats = if type(plant.stats) == "table" then plant.stats else plant
	local cfg = if type(plant.cfg) == "table" then plant.cfg else plant

	local element = stats.element or plant.element or cfg.element or cfg.defaultElement
	local trait = stats.traitSpecial or plant.trait or plant.traitSpecial or cfg.traitSpecial
	local pierceVal = tonumber(stats.pierceCount or plant.pierceCount or cfg.pierceCount) or 0
	local role = stats.role or plant.role or cfg.role
	local damage = tonumber(stats.damage or plant.damage or cfg.damage) or 0
	local harvestValue = tonumber(
		stats.harvestValue or stats.sunProduction or plant.harvestValue or cfg.harvestValue or cfg.sunProduction
	) or 0

	profile.totalPlants += 1

	if element == "Feu" or element == "Fire" then
		profile.fireCount += 1
	elseif element == "Gel" or element == "Frost" or element == "Glace" then
		profile.frostCount += 1
	elseif element == "Acide" or element == "Acid" then
		profile.acidCount += 1
	elseif element == "Brainrot" then
		profile.brainrotCount += 1
	end

	if trait == "Perforant" or pierceVal > 0 then
		profile.pierceCount += 1
	end

	if stats.isTank == true or role == "TANK" or role == "Tank" or role == "Defense" or role == "Mur" then
		profile.tankCount += 1
	end
	if
		stats.isFarm == true
		or stats.canFarm == true
		or role == "FARM"
		or role == "Farm"
		or role == "Economy"
		or (harvestValue > 0 and damage <= 0)
	then
		profile.farmCount += 1
	end
	if
		stats.isShooter == true
		or stats.canShoot == true
		or role == "SHOOTER"
		or role == "RAPID"
		or role == "Shooter"
		or role == "Tireur"
		or role == "DPS"
		or (damage > 0 and role ~= "Bomb")
	then
		profile.shooterCount += 1
	end
end

--[[
	Analyse toutes les plantes actuellement posées sur une parcelle pour construire
	le profil défensif (compatible tableau plat ou grille 2D row/col).
]]
function ZombieMutationEngine.AnalyzePlotDefense(plotPlants: { { any } }): DefenseProfile
	local profile: DefenseProfile = {
		fireCount = 0,
		frostCount = 0,
		acidCount = 0,
		brainrotCount = 0,
		pierceCount = 0,
		shooterCount = 0,
		tankCount = 0,
		farmCount = 0,
		totalPlants = 0,
	}

	if type(plotPlants) ~= "table" then
		return profile
	end

	for _, entry in pairs(plotPlants) do
		if type(entry) == "table" then
			if isPlantRecord(entry) then
				countPlantRecord(profile, entry :: { [string]: any })
			else
				for _, subEntry in pairs(entry) do
					if isPlantRecord(subEntry) then
						countPlantRecord(profile, subEntry :: { [string]: any })
					end
				end
			end
		end
	end

	return profile
end

--[[
	Applique une pondération glissante entre la défense actuelle et les
	2 dernières vagues (`history[1]` = vague N-1, `history[2]` = vague N-2).
]]
function ZombieMutationEngine.BlendDefenseProfiles(
	currentProfile: DefenseProfile,
	history: { DefenseProfile }?
): DefenseProfile
	local prev1 = if type(history) == "table" then history[1] else nil
	local prev2 = if type(history) == "table" then history[2] else nil

	local w0, w1, w2 = 1.0, 0.0, 0.0
	if prev1 and prev2 then
		w0, w1, w2 = 0.55, 0.30, 0.15
	elseif prev1 then
		w0, w1, w2 = 0.65, 0.35, 0.0
	end

	local function blendField(key: string): number
		local v0 = tonumber((currentProfile :: any)[key]) or 0
		local v1 = if prev1 then (tonumber((prev1 :: any)[key]) or 0) else 0
		local v2 = if prev2 then (tonumber((prev2 :: any)[key]) or 0) else 0
		return math.round((v0 * w0 + v1 * w1 + v2 * w2) * 100) / 100
	end

	return {
		fireCount = blendField("fireCount"),
		frostCount = blendField("frostCount"),
		acidCount = blendField("acidCount"),
		brainrotCount = blendField("brainrotCount"),
		pierceCount = blendField("pierceCount"),
		shooterCount = blendField("shooterCount"),
		tankCount = blendField("tankCount"),
		farmCount = blendField("farmCount"),
		totalPlants = blendField("totalPlants"),
	}
end

local function containsMutation(list: { string }, name: string): boolean
	for _, m in ipairs(list) do
		if m == name then
			return true
		end
	end
	return false
end

--[[
	Construit une recommandation de contre-stratégie claire en français
	à partir des mutations actives de la vague.
]]
function ZombieMutationEngine.GetCounterTip(mutations: { string }): string
	if type(mutations) ~= "table" or #mutations == 0 then
		return "Pose tes plantes de base pour préparer la Vague 2."
	end

	local tips: { string } = {}
	for _, mutId in ipairs(mutations) do
		local tip = MUTATION_COUNTER_TIPS[mutId]
		if tip and not containsMutation(tips, tip) then
			table.insert(tips, tip)
		end
	end

	if #tips == 0 then
		return "Mixe les éléments pour éviter l'adaptation."
	end
	return table.concat(tips, " • ")
end

local function computeDominantThreatLabel(blended: DefenseProfile): string
	local candidates = {
		{ label = "🔥 Build Feu", count = blended.fireCount },
		{ label = "❄️ Build Gel", count = blended.frostCount },
		{ label = "🟣 Build Brainrot", count = blended.brainrotCount },
		{ label = "🛡️ Défense Tank", count = blended.tankCount },
		{ label = "🧪 Build Acide", count = blended.acidCount },
		{ label = "🔫 Tireurs", count = blended.shooterCount },
	}
	table.sort(candidates, function(a, b)
		return a.count > b.count
	end)
	if candidates[1].count >= 1 then
		return candidates[1].label
	end
	if blended.farmCount >= 1 then
		return "🌻 Ferme Solaire"
	end
	return "🌱 Parcelle Mixte"
end

--[[
	Sélectionne de manière déterministe :
	  - Vague 1 : 0 mutation (vague d'échauffement).
	  - Vagues 2 et 3 : max 1 mutation adaptée au profil pondéré (lissage V3).
	  - Vague 4+ : jusqu'à 2 mutations cohérentes.
	  - Toutes les 5 vagues : ajoute `SurchargeBrainrot`.
]]
function ZombieMutationEngine.SelectWaveMutations(
	waveNumber: number,
	defenseProfile: DefenseProfile,
	history: { DefenseProfile }?
): WaveMutationResult
	local blended = ZombieMutationEngine.BlendDefenseProfiles(defenseProfile, history)

	if waveNumber <= 1 then
		return {
			mutations = {},
			summary = "Aucune mutation (vague d'échauffement)",
			counterTip = "Pose tes plantes de base pour préparer la Vague 2.",
			dominantThreat = "🌱 Échauffement",
			defenseProfile = blended,
		}
	end

	local scored: { { id: string, score: number } } = {}
	if blended.fireCount >= 2 then
		table.insert(scored, { id = "Ignifuge", score = blended.fireCount * 10 + 4 })
	end
	if blended.frostCount >= 2 then
		table.insert(scored, { id = "Antigivre", score = blended.frostCount * 10 + 3 })
	end
	if blended.brainrotCount >= 2 then
		table.insert(scored, { id = "SurchargeBrainrot", score = blended.brainrotCount * 10 + 2.5 })
	end
	if blended.tankCount >= 2 then
		table.insert(scored, { id = "Sauteur", score = blended.tankCount * 10 + 2 })
	end
	if blended.shooterCount >= 3 and blended.acidCount < 1 and blended.pierceCount < 1 then
		table.insert(scored, { id = "Carapace", score = blended.shooterCount * 6 + 1 })
	end

	table.sort(scored, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		end
		return (MUTATION_TIE_ORDER[a.id] or 0) > (MUTATION_TIE_ORDER[b.id] or 0)
	end)

	local selected: { string } = {}
	if waveNumber <= 3 then
		-- Vagues 2 et 3 : maximum 1 mutation (aucune 2e mutation en fallback)
		if #scored > 0 then
			table.insert(selected, scored[1].id)
		elseif blended.shooterCount >= 2 and blended.acidCount < 1 and blended.pierceCount < 1 then
			table.insert(selected, "Carapace")
		else
			table.insert(selected, "Regenerant")
		end
	else
		-- Vague 4+ : jusqu'à 2 mutations cohérentes
		for i = 1, math.min(2, #scored) do
			table.insert(selected, scored[i].id)
		end

		if #selected == 1 then
			if not containsMutation(selected, "Carapace") and blended.acidCount < 1 and blended.pierceCount < 1 then
				table.insert(selected, "Carapace")
			elseif not containsMutation(selected, "Regenerant") then
				table.insert(selected, "Regenerant")
			end
		elseif #selected == 0 then
			table.insert(selected, "Carapace")
			table.insert(selected, "Regenerant")
		end
	end

	if waveNumber % 5 == 0 and not containsMutation(selected, "SurchargeBrainrot") then
		table.insert(selected, "SurchargeBrainrot")
	end

	local labels: { string } = {}
	for _, mutation in ipairs(selected) do
		table.insert(labels, MUTATION_DESCRIPTIONS[mutation] or mutation)
	end

	return {
		mutations = selected,
		summary = table.concat(labels, " + "),
		counterTip = ZombieMutationEngine.GetCounterTip(selected),
		dominantThreat = computeDominantThreatLabel(blended),
		defenseProfile = blended,
	}
end

--[[
	Construit le résumé complet d'aperçu de la prochaine vague envoyé au client
	dans `GameStateUpdate` entre deux vagues.
]]
function ZombieMutationEngine.BuildNextWavePreview(
	nextWaveNumber: number,
	plotPlants: { { any } },
	history: { DefenseProfile }?,
	gameConfig: any
): { [string]: any }
	local wave = math.max(1, math.floor(nextWaveNumber))
	local waveDef = if type(gameConfig) == "table" and type(gameConfig.GetWaveDefinition) == "function"
		then gameConfig.GetWaveDefinition(wave)
		else { zombies = {}, clearBonus = 35 + wave * 15, hpMultiplier = 1 + (wave - 1) * 0.12 }

	local countsByType: { [string]: number } = {}
	local totalZombies = 0
	for _, zId in ipairs(waveDef.zombies or {}) do
		countsByType[zId] = (countsByType[zId] or 0) + 1
		totalZombies += 1
	end

	local composition: { { id: string, icon: string, label: string, count: number } } = {}
	local seenTypes: { [string]: boolean } = {}
	for _, entry in ipairs(ZOMBIE_DISPLAY_ORDER) do
		local count = countsByType[entry.id]
		if count and count > 0 then
			seenTypes[entry.id] = true
			table.insert(composition, {
				id = entry.id,
				icon = entry.icon,
				label = entry.label,
				count = count,
			})
		end
	end
	local zombieCfgTable = if type(gameConfig) == "table" and type(gameConfig.ZOMBIES) == "table"
		then gameConfig.ZOMBIES
		else nil
	for zId, count in pairs(countsByType) do
		if not seenTypes[zId] and count > 0 then
			local zCfg = if zombieCfgTable then zombieCfgTable[zId] else nil
			local fallbackLabel = if type(zCfg) == "table" and type(zCfg.name) == "string"
				then string.gsub(zCfg.name, "^Zombie%s+", "")
				else zId
			local fallbackIcon = if type(zCfg) == "table" and type(zCfg.icon) == "string" then zCfg.icon else "🧟"
			table.insert(composition, {
				id = zId,
				icon = fallbackIcon,
				label = fallbackLabel,
				count = count,
			})
		end
	end

	local currentProfile = ZombieMutationEngine.AnalyzePlotDefense(plotPlants)
	local mutResult = ZombieMutationEngine.SelectWaveMutations(wave, currentProfile, history)

	return {
		wave = wave,
		totalZombies = totalZombies,
		isBossWave = (countsByType.ZombieBoss or 0) > 0,
		isMiniBossWave = (countsByType.ZombieTitanChantier or 0) > 0,
		clearBonus = tonumber(waveDef.clearBonus) or (35 + wave * 15),
		hpMultiplier = tonumber(waveDef.hpMultiplier) or 1,
		composition = composition,
		mutations = mutResult.mutations,
		mutationSummary = mutResult.summary,
		counterTip = mutResult.counterTip,
		dominantThreat = mutResult.dominantThreat,
		defenseCounts = mutResult.defenseProfile,
	}
end

--[[
	Applique les modificateurs des mutations sélectionnées sur un zombie.
]]
function ZombieMutationEngine.ApplyMutationEffectsToZombie(zombieObj: ZombieState, mutations: { string })
	zombieObj.tankMultiplier = zombieObj.tankMultiplier or 1
	zombieObj.regenRate = zombieObj.regenRate or 0
	zombieObj.fireResist = zombieObj.fireResist or 0
	zombieObj.brainrotResist = zombieObj.brainrotResist or 0
	zombieObj.immuneBurn = zombieObj.immuneBurn == true
	zombieObj.immuneSlow = zombieObj.immuneSlow == true
	zombieObj.armorMultiplier = zombieObj.armorMultiplier or 1
	zombieObj.canJumpTank = zombieObj.canJumpTank == true
	zombieObj.mutations = mutations

	if type(mutations) ~= "table" then
		return
	end

	for _, mutation in ipairs(mutations) do
		if mutation == "Ignifuge" then
			zombieObj.fireResist = math.max(zombieObj.fireResist :: number, 0.75)
			zombieObj.immuneBurn = true
		elseif mutation == "Antigivre" then
			zombieObj.immuneSlow = true
			zombieObj.speed = zombieObj.speed * 1.1
		elseif mutation == "Sauteur" then
			zombieObj.canJumpTank = true
			zombieObj.speed = zombieObj.speed * 1.15
		elseif mutation == "Carapace" then
			zombieObj.armorMultiplier = (zombieObj.armorMultiplier :: number) * 0.72
			zombieObj.tankMultiplier = (zombieObj.tankMultiplier :: number) * 1.2
		elseif mutation == "Regenerant" then
			zombieObj.regenRate = (zombieObj.regenRate :: number) + 0.02
		elseif mutation == "SurchargeBrainrot" then
			zombieObj.maxHp = math.round(zombieObj.maxHp * 1.12)
			zombieObj.hp = zombieObj.maxHp
			zombieObj.speed = zombieObj.speed * 1.12
			zombieObj.tankMultiplier = (zombieObj.tankMultiplier :: number) * 1.15
			-- Pas de bonus regenRate ici pour éviter un cumul explosif avec Régénérant
			zombieObj.brainrotResist = math.max(zombieObj.brainrotResist :: number, 0.25)
		end
	end
end

--[[
	Calcule les dégâts effectifs contre un zombie muté selon l'armure, la
	perforation et les résistances/contres élémentaires :
	  - Acide contre Carapace : ignore l'armure + bonus ×1.25.
	  - Perforant contre Carapace : ignore l'armure + bonus ×1.15.
	  - Feu contre Ignifuge : réduit par fireResist (0.75).
	  - Brainrot contre SurchargeBrainrot : réduit par brainrotResist (0.35).
]]
function ZombieMutationEngine.ComputeIncomingDamage(
	zombieObj: ZombieState,
	rawDamage: number,
	element: string?,
	isArmorPiercing: boolean?
): number
	if rawDamage <= 0 then
		return 0
	end

	local dmg = rawDamage
	local hasArmor = (zombieObj.armorMultiplier or 1) < 1

	if element == "Acide" and hasArmor then
		dmg *= 1.25
	elseif isArmorPiercing == true and hasArmor then
		dmg *= 1.15
	elseif not isArmorPiercing and element ~= "Acide" then
		local armorMult = zombieObj.armorMultiplier or 1
		dmg *= armorMult
	end

	if element == "Feu" then
		local fireResist = math.clamp(zombieObj.fireResist or 0, 0, 0.95)
		dmg *= (1 - fireResist)
	elseif element == "Brainrot" then
		local brainrotResist = math.clamp(zombieObj.brainrotResist or 0, 0, 0.95)
		dmg *= (1 - brainrotResist)
	end

	return math.max(1, math.round(dmg))
end

--[[
	Mise à jour par frame des mutations (Régénérant +2% PV/s avec plafond strict :
	10 PV/s max pour le Boss, 18 PV/s max pour les autres zombies ; réduit de 50 %
	tant que le zombie brûle et n'est pas Ignifuge).
]]
function ZombieMutationEngine.TickZombieMutation(zombieObj: ZombieState, dt: number)
	if zombieObj.hp <= 0 or zombieObj.maxHp <= 0 then
		return
	end

	local regenRate = zombieObj.regenRate or 0
	if
		regenRate <= 0
		and type(zombieObj.mutations) == "table"
		and containsMutation(zombieObj.mutations, "Regenerant")
	then
		regenRate = 0.02
	end

	if regenRate > 0 and zombieObj.hp < zombieObj.maxHp then
		-- La brûlure de Feu réduit de moitié la régénération (contre-stratégie)
		if (zombieObj.burnTimer or 0) > 0 and zombieObj.immuneBurn ~= true then
			regenRate *= 0.5
		end
		local regenCap = if zombieObj.typeId == "ZombieBoss" then 10 else 18
		local heal = math.min(regenCap * dt, zombieObj.maxHp * regenRate * dt)
		zombieObj.hp = math.min(zombieObj.maxHp, zombieObj.hp + heal)
	end
end

return ZombieMutationEngine
