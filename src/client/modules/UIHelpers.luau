--!strict
-- Helpers UI, palette partagée et utilitaires de données graines/gènes pour GardenClient et ses modules

local UIHelpers = {}

UIHelpers.GENE_SLOTS = {
	{ key = "Degats", label = "Dégâts", icon = "⚔️" },
	{ key = "Cadence", label = "Cadence", icon = "⚡" },
	{ key = "Vitalite", label = "Vitalité", icon = "💚" },
	{ key = "Rendement", label = "Rendement", icon = "🌾" },
	{ key = "Element", label = "Élément", icon = "🔥" },
	{ key = "TraitSpecial", label = "Trait Spécial", icon = "✨" },
}

UIHelpers.COLORS = {
	PanelBg = Color3.fromRGB(22, 26, 36),
	PanelBgAlt = Color3.fromRGB(32, 37, 50),
	CardBg = Color3.fromRGB(40, 47, 64),
	Border = Color3.fromRGB(72, 84, 112),
	TextPrimary = Color3.fromRGB(245, 247, 255),
	TextMuted = Color3.fromRGB(172, 182, 206),
	AccentGreen = Color3.fromRGB(68, 198, 108),
	AccentLime = Color3.fromRGB(145, 240, 95),
	AccentGold = Color3.fromRGB(255, 208, 64),
	AccentBlue = Color3.fromRGB(70, 152, 245),
	AccentPurple = Color3.fromRGB(168, 95, 245),
	AccentRed = Color3.fromRGB(228, 72, 82),
	AccentOrange = Color3.fromRGB(242, 148, 56),
}

UIHelpers.PLANT_TIPS = {
	TournesolSkibidi = "💡 Conseil : Place 2 à 3 Tournesols à l'arrière dès le début pour financer tes défenses et tes mutations.",
	PistoSigma = "💡 Conseil : Polyvalent à 80 $ — améliore ses gènes Dégâts/Cadence ou passe-le en Feu/Gel à la Machine ADN.",
	NoixGigaChad = "💡 Conseil : Pose-le devant tes tireurs pour bloquer les Zombies Cônes et Sprinters ; excellent avec le trait Épines.",
	CactusTungTung = "💡 Conseil : Achever des zombies avec lui rapporte +15 $ bonus par kill — idéal pour accélérer ton économie.",
	ChampiAcide = "💡 Conseil : Ses spores Acide percent la mutation Carapace Blindée des vagues avancées.",
	BombaBrainrot = "💡 Conseil : Explose en zone (9 studs) en Feu — redoutable contre les groupes serrés de zombies et les Boss.",
} :: { [string]: string }

UIHelpers.ZOMBIE_MUTATION_COUNTERS = {
	Carapace = "🛡️ Contre : Utilise Champi Acide (élément Acide) ou le trait Perforant.",
	Sauteur = "🛡️ Contre : Doubler tes tireurs ou poser une plante de soutien derrière le Tank.",
	Ignifuge = "🛡️ Contre : Remplace ou hybride tes plantes Feu vers Gel, Acide ou Brainrot.",
	Antigivre = "🛡️ Contre : Mise sur les dégâts bruts (Cactus TungTung, Bomba Brainrot, gène Dégâts).",
	Regenerant = "🛡️ Contre : Concentre la puissance de feu (Double tir / Cadence élevée) pour l'abattre vite.",
	SurchargeBrainrot = "🛡️ Contre : Bloque avec Noix GigaChad + ralentissement Gel pour casser son rush.",
} :: { [string]: string }

UIHelpers.ELEMENT_CODEX_INFO = {
	{
		id = "Neutre",
		title = "⚪ Neutre (Base)",
		desc = "Aucun modificateur élémentaire. Dégâts bruts standards sur tous les zombies.",
		color = UIHelpers.COLORS.TextMuted,
	},
	{
		id = "Feu",
		title = "🔥 Feu",
		desc = "Inflige des dégâts de brûlure supplémentaires dans le temps (moins efficace contre Peau Ignifugée).",
		color = UIHelpers.COLORS.AccentOrange,
	},
	{
		id = "Gel",
		title = "❄️ Gel",
		desc = "Ralentit fortement les zombies touchés pour laisser plus de temps à tes tireurs.",
		color = Color3.fromRGB(115, 225, 255),
	},
	{
		id = "Acide",
		title = "🧪 Acide",
		desc = "Corrode l'armure et traverse mieux la mutation Carapace Blindée des zombies.",
		color = UIHelpers.COLORS.AccentLime,
	},
	{
		id = "Brainrot",
		title = "🟣 Brainrot",
		desc = "Énergie chaotique violette à bonus de dégâts élevés contre les zombies non préparés.",
		color = UIHelpers.COLORS.AccentPurple,
	},
}

UIHelpers.TRAIT_CODEX_INFO = {
	{
		id = "Perforant",
		title = "🗡️ Perforant",
		desc = "Chaque projectile traverse jusqu'à 2 cibles sur la ligne et contourne mieux les protections.",
		color = Color3.fromRGB(120, 210, 255),
	},
	{
		id = "DoubleTir",
		title = "⚡ Double tir",
		desc = "Ajoute +1 projectile supplémentaire à chaque salve tirée par la plante.",
		color = UIHelpers.COLORS.AccentGold,
	},
	{
		id = "Epines",
		title = "🌵 Épines",
		desc = "Renvoie automatiquement des dégâts aux zombies qui mordent la plante (redoutable sur Tank).",
		color = UIHelpers.COLORS.AccentOrange,
	},
	{
		id = "Magnetique",
		title = "🧲 Magnétique",
		desc = "Attire les orbes solaires générés dans un rayon de 24 studs autour de la plante.",
		color = UIHelpers.COLORS.AccentPurple,
	},
}

UIHelpers.GENE_CODEX_INFO = {
	{
		slot = "Degats",
		title = "⚔️ Gène Dégâts (Nv. 1 → 5)",
		desc = "Augmente la puissance des tirs et des épines : +0% / +25% / +55% / +90% / +135%.",
		costText = "Amélioration : 55 $ → 120 $ → 240 $ → 420 $",
	},
	{
		slot = "Cadence",
		title = "⚡ Gène Cadence (Nv. 1 → 5)",
		desc = "Accélère les tirs et la fréquence solaire : +0% / +15% / +32% / +52% / +75%.",
		costText = "Amélioration : 55 $ → 120 $ → 240 $ → 420 $",
	},
	{
		slot = "Vitalite",
		title = "💚 Gène Vitalité (Nv. 1 → 5)",
		desc = "Multiplie les points de vie max de la plante : +0% / +30% / +65% / +110% / +170%.",
		costText = "Amélioration : 55 $ → 120 $ → 240 $ → 420 $",
	},
	{
		slot = "Rendement",
		title = "🌾 Gène Rendement (Nv. 1 → 5)",
		desc = "Augmente l'argent produit (orbes solaires & récoltes) : +0% / +30% / +65% / +110% / +160%.",
		costText = "Amélioration : 55 $ → 120 $ → 240 $ → 420 $",
	},
	{
		slot = "Element",
		title = "🔥 Gène Élément",
		desc = "Tire au sort ou injecte un élément actif (Feu, Gel, Acide, Brainrot) sur les projectiles.",
		costText = "Mutation : 130 $ • Extraction : 55 $",
	},
	{
		slot = "TraitSpecial",
		title = "✨ Gène Trait Spécial",
		desc = "Ajoute un pouvoir passif unique (Perforant, Double tir, Épines ou Magnétique).",
		costText = "Mutation : 190 $ • Extraction : 55 $",
	},
}

function UIHelpers.addCorner(parent: GuiObject, radius: number): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

function UIHelpers.addStroke(parent: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

function UIHelpers.addPadding(parent: GuiObject, top: number, right: number, bottom: number, left: number): UIPadding
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, top)
	padding.PaddingRight = UDim.new(0, right)
	padding.PaddingBottom = UDim.new(0, bottom)
	padding.PaddingLeft = UDim.new(0, left)
	padding.Parent = parent
	return padding
end

function UIHelpers.formatCash(amount: number): string
	return string.format("%d $", math.floor(amount))
end

function UIHelpers.getPlantOrder(GameConfig: any): { string }
	if typeof(GameConfig) == "table" and typeof(GameConfig.PLANT_ORDER) == "table" then
		return GameConfig.PLANT_ORDER :: { string }
	end
	return { "TournesolSkibidi", "PistoSigma" }
end

function UIHelpers.getPlantDef(GameConfig: any, plantId: string): { [string]: any }?
	if typeof(GameConfig) == "table" and typeof(GameConfig.PLANTS) == "table" then
		local def = GameConfig.PLANTS[plantId]
		if typeof(def) == "table" then
			return def
		end
	end
	return nil
end

function UIHelpers.getParcelTierDef(GameConfig: any, tier: number): { [string]: any }?
	if typeof(GameConfig) ~= "table" or typeof(GameConfig.PARCEL_TIERS) ~= "table" then
		return nil
	end
	local tiers = GameConfig.PARCEL_TIERS
	if typeof(tiers[tier]) == "table" then
		return tiers[tier]
	end
	for _, entry in ipairs(tiers) do
		if typeof(entry) == "table" and (entry.tier == tier or entry.id == tier or entry.zoneTier == tier) then
			return entry
		end
	end
	return nil
end

function UIHelpers.getParcelTierCount(GameConfig: any): number
	if typeof(GameConfig) == "table" and typeof(GameConfig.PARCEL_TIERS) == "table" then
		return #GameConfig.PARCEL_TIERS
	end
	return 1
end

function UIHelpers.getTierPrice(GameConfig: any, tier: number): number?
	local def = UIHelpers.getParcelTierDef(GameConfig, tier)
	if def then
		local p = def.price or def.cost or def.unlockCost
		if typeof(p) == "number" then
			return p
		end
	end
	return nil
end

function UIHelpers.getHybridCost(GameConfig: any): number
	if typeof(GameConfig) == "table" then
		local c = GameConfig.HYBRIDIZE_COST
			or GameConfig.HYBRID_COST
			or GameConfig.HYBRIDIZATION_COST
			or GameConfig.HYBRID_PRICE
		if typeof(c) == "number" then
			return c
		end
	end
	return 120
end

function UIHelpers.getCategoryLabel(GameConfig: any, catId: string?): string
	if not catId or catId == "" then
		return ""
	end
	if
		typeof(GameConfig) == "table"
		and typeof(GameConfig.CATEGORY_META) == "table"
		and typeof(GameConfig.CATEGORY_META[catId]) == "table"
	then
		return tostring(GameConfig.CATEGORY_META[catId].label or catId)
	end
	return catId
end

function UIHelpers.getRarityBadgeColor(GameConfig: any, rarity: string): Color3
	if typeof(GameConfig) == "table" and typeof(GameConfig.SHOP_RARITY_COLORS) == "table" then
		local col = GameConfig.SHOP_RARITY_COLORS[rarity]
		if typeof(col) == "Color3" then
			return col
		end
	end
	return UIHelpers.COLORS.AccentBlue
end

function UIHelpers.getCategoryBadgeColor(GameConfig: any, catId: string): Color3
	if
		typeof(GameConfig) == "table"
		and typeof(GameConfig.CATEGORY_META) == "table"
		and typeof(GameConfig.CATEGORY_META[catId]) == "table"
	then
		local col = GameConfig.CATEGORY_META[catId].color
		if typeof(col) == "Color3" then
			return col
		end
	end
	return UIHelpers.COLORS.AccentPurple
end

function UIHelpers.isPlantUnlocked(state: any, plantId: string): boolean
	local list = if typeof(state) == "table" then state.unlockedPlants else nil
	if typeof(list) ~= "table" then
		return false
	end
	for key, val in pairs(list) do
		if typeof(key) == "number" and val == plantId then
			return true
		elseif key == plantId and val == true then
			return true
		end
	end
	return false
end

function UIHelpers.getSeedDisplayName(state: any, GameConfig: any, seedKey: string): string
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local custom = customSeeds[seedKey]
		if type(custom.customName) == "string" and custom.customName ~= "" then
			return custom.customName
		end
		return tostring(custom.displayName or custom.name or seedKey)
	end
	local def = UIHelpers.getPlantDef(GameConfig, seedKey)
	if def then
		return tostring(def.displayName or def.name or seedKey)
	end
	return seedKey
end

function UIHelpers.getSeedPlantCost(state: any, GameConfig: any, seedKey: string): number
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local custom = customSeeds[seedKey]
		local c = custom.plantCost or custom.cost
		if typeof(c) == "number" then
			return c
		end
		local baseId = custom.basePlantId or custom.plantId
		if typeof(baseId) == "string" then
			local baseDef = UIHelpers.getPlantDef(GameConfig, baseId)
			if baseDef and typeof(baseDef.cost or baseDef.plantCost or baseDef.seedCost) == "number" then
				return (baseDef.cost or baseDef.plantCost or baseDef.seedCost) :: number
			end
		end
	end
	local def = UIHelpers.getPlantDef(GameConfig, seedKey)
	if def then
		local c = def.cost or def.plantCost or def.seedCost
		if typeof(c) == "number" then
			return c
		end
	end
	return 0
end

function UIHelpers.getSeedGenes(state: any, GameConfig: any, GeneticsSystem: any, seedKey: string): { [string]: any }
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local custom = customSeeds[seedKey] :: any
		if typeof(custom.dna) == "table" then
			return custom.dna :: { [string]: any }
		end
		if typeof(custom.genes) == "table" then
			return custom.genes :: { [string]: any }
		end
	end
	local def = UIHelpers.getPlantDef(GameConfig, seedKey)
	if def then
		if typeof(def.genes) == "table" then
			return def.genes :: { [string]: any }
		end
		if typeof(def.baseGenes) == "table" then
			return def.baseGenes :: { [string]: any }
		end
	end
	if typeof(GeneticsSystem) == "table" and typeof(GeneticsSystem.CreateBaseDNA) == "function" then
		local ok, result = pcall(GeneticsSystem.CreateBaseDNA, seedKey)
		if ok and typeof(result) == "table" then
			return result
		end
	end
	return {}
end

function UIHelpers.formatGeneValue(GeneticsSystem: any, slot: string, value: any): string
	if typeof(GeneticsSystem) == "table" and typeof(GeneticsSystem.GetGeneLabel) == "function" then
		local ok, formatted = pcall(GeneticsSystem.GetGeneLabel, slot, value)
		if ok and typeof(formatted) == "string" then
			return formatted
		end
	end
	if value == nil then
		return "Standard (Niv. 1)"
	elseif typeof(value) == "table" then
		local label = value.label or value.name or value.displayName
		local lvl = value.level or value.tier or value.rank
		local mult = value.multiplier or value.value or value.bonus
		if label and lvl then
			return string.format("%s (Niv. %s)", tostring(label), tostring(lvl))
		elseif label then
			return tostring(label)
		elseif mult and lvl then
			return string.format("Niv. %s (x%.2f)", tostring(lvl), tonumber(mult) or 1)
		elseif lvl then
			return string.format("Niveau %s", tostring(lvl))
		elseif mult then
			return tostring(mult)
		end
		return "Personnalisé"
	elseif typeof(value) == "number" then
		if slot == "Degats" or slot == "Cadence" or slot == "Vitalite" or slot == "Rendement" then
			return string.format("Niv. %s", tostring(value))
		end
		return tostring(value)
	end
	return tostring(value)
end

function UIHelpers.formatPlantStatsLine(stats: any, baseDef: any?): string
	local parts: { string } = {}
	table.insert(parts, string.format("❤️ %d PV", math.round(stats.maxHp or 100)))
	table.insert(parts, string.format("⏱️ Pousse %.1fs", stats.growTime or 4))

	if stats.canFarm and (stats.sunProduction or 0) > 0 then
		table.insert(parts, string.format("☀️ +%d$/%.1fs", math.round(stats.sunProduction), stats.sunInterval or 6))
	end

	if stats.canShoot and (stats.damage or 0) > 0 then
		local shots = math.max(1, math.round(stats.shotsPerVolley or 1))
		local dmgStr = if shots > 1
			then string.format("%dx%d", shots, math.round(stats.damage))
			else tostring(math.round(stats.damage))
		table.insert(parts, string.format("⚔️ %s / %.2fs", dmgStr, stats.fireRate or 1.4))
	end

	if (stats.splashRadius or 0) > 0 then
		table.insert(parts, string.format("💥 Zone %d st", math.round(stats.splashRadius)))
	end

	local killBonus = stats.killBonus or (if baseDef then baseDef.killBonus else 0) or 0
	if killBonus > 0 then
		table.insert(parts, string.format("💰 +%d$/kill", math.round(killBonus)))
	end

	if stats.element and stats.element ~= "Neutre" then
		table.insert(parts, "🧪 " .. tostring(stats.element))
	end
	if stats.traitSpecial and stats.traitSpecial ~= "Aucun" then
		table.insert(parts, "✨ " .. tostring(stats.traitSpecial))
	end

	return table.concat(parts, "  •  ")
end

function UIHelpers.computeSeedStatsSafe(
	state: any,
	GameConfig: any,
	GeneticsSystem: any,
	seedKey: string
): (any?, any?, boolean, string?, string?)
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	if typeof(customSeeds) == "table" and typeof(customSeeds[seedKey]) == "table" then
		local custom = customSeeds[seedKey] :: any
		local primaryId = tostring(custom.primaryId or custom.basePlantId or custom.plantId or "PistoSigma")
		local secondaryId = if typeof(custom.secondaryId) == "string" and custom.secondaryId ~= ""
			then custom.secondaryId
			else nil
		local genes = UIHelpers.getSeedGenes(state, GameConfig, GeneticsSystem, seedKey)
		local rarity = if typeof(custom.rarity) == "string" then custom.rarity else nil
		local category = if typeof(custom.category) == "string" and custom.category ~= "" then custom.category else nil
		local baseDef = UIHelpers.getPlantDef(GameConfig, primaryId)
		local customName = if type(custom.customName) == "string" and custom.customName ~= ""
			then custom.customName
			else nil
		if typeof(GeneticsSystem) == "table" and typeof(GeneticsSystem.ComputeStats) == "function" then
			local ok, stats =
				pcall(GeneticsSystem.ComputeStats, primaryId, secondaryId, genes, rarity, customName, custom.organs)
			if ok and typeof(stats) == "table" then
				return stats, baseDef, true, rarity, category
			end
		end
		return nil, baseDef, true, rarity, category
	end

	local def = UIHelpers.getPlantDef(GameConfig, seedKey)
	if not def then
		return nil, nil, false, nil, nil
	end
	local genes = UIHelpers.getSeedGenes(state, GameConfig, GeneticsSystem, seedKey)
	if typeof(GeneticsSystem) == "table" and typeof(GeneticsSystem.ComputeStats) == "function" then
		local ok, stats = pcall(GeneticsSystem.ComputeStats, seedKey, nil, genes, nil)
		if ok and typeof(stats) == "table" then
			return stats, def, false, nil, nil
		end
	end
	return def, def, false, nil, nil
end

function UIHelpers.getSeedSummaryData(
	state: any,
	GameConfig: any,
	GeneticsSystem: any,
	seedKey: string
): {
	title: string,
	costText: string,
	description: string,
	statsLine: string,
	accentColor: Color3,
}
	if seedKey == "Shovel" then
		return {
			title = "🪓 Pelle de Jardinier  [OUTIL]",
			costText = "Rembourse 50%",
			description = "Clique sur une plante de ta parcelle pour la déterrer et libérer la case.",
			statsLine = "💰 Récupère 50% du coût de pose • Idéal pour réorganiser ta défense ou faire place à un hybride",
			accentColor = UIHelpers.COLORS.AccentRed,
		}
	elseif seedKey == "WateringCan" then
		return {
			title = "🚿 Arrosoir Brainrot  [OUTIL PERMANENT]",
			costText = "Gratuit (CD 15s)",
			description = "Clique sur une plante de ta parcelle pour l'arroser pendant 60 s.",
			statsLine = "💧 -35 % temps de récolte pendant 60 s • Cooldown 15 s par plante",
			accentColor = UIHelpers.COLORS.AccentBlue,
		}
	elseif seedKey == "Inspect" then
		return {
			title = "🔍 Mode Inspecter  [OUTIL]",
			costText = "Stats & +1 local",
			description = "Clique sur une plante posée (ou Clic Droit / appui long) pour voir ses stats et l'améliorer en direct.",
			statsLine = "⬆️ Booste Dégâts, Cadence, Vitalité ou Rendement directement sur sa case pendant la vague !",
			accentColor = UIHelpers.COLORS.AccentBlue,
		}
	elseif seedKey == "Fertilizer" then
		local fertCount = if typeof(state) == "table" and typeof(state.inventory) == "table"
			then math.max(0, math.floor(tonumber(state.inventory.fertilizer) or 0))
			else 0
		return {
			title = string.format("✨ Engrais Brainrot  [CONSOMMABLE • x%d]", fertCount),
			costText = "1 charge / plante",
			description = "Clique sur une plante pour booster ses 3 prochaines récoltes.",
			statsLine = "✨ +15 % rendement de base • +25 % chance de Récolte Dorée (x2 $)",
			accentColor = UIHelpers.COLORS.AccentGold,
		}
	end

	local stats, baseDef, isCustom, rarity, category =
		UIHelpers.computeSeedStatsSafe(state, GameConfig, GeneticsSystem, seedKey)
	local customSeeds = if typeof(state) == "table" then state.customSeeds else nil
	local customEntry = if isCustom and typeof(customSeeds) == "table" then customSeeds[seedKey] else nil
	local isFavorite = typeof(customEntry) == "table" and customEntry.isFavorite == true
	local name = UIHelpers.getSeedDisplayName(state, GameConfig, seedKey)
	local icon = if isFavorite
		then "⭐"
		elseif isCustom and stats and stats.recipeIcon then tostring(stats.recipeIcon)
		elseif isCustom then "🧬"
		elseif baseDef and baseDef.icon then tostring(baseDef.icon)
		else "🌱"
	local cost = UIHelpers.getSeedPlantCost(state, GameConfig, seedKey)

	if stats then
		local roleTag = tostring(stats.role or (if baseDef then baseDef.shortTag else "PLANTE"))
		local badgeParts = { roleTag }
		if isCustom and stats.recipeName then
			table.insert(badgeParts, "Recette Spéciale")
		end
		if isCustom and rarity then
			table.insert(badgeParts, tostring(rarity))
		end
		if isCustom and category and category ~= "" then
			table.insert(badgeParts, UIHelpers.getCategoryLabel(GameConfig, category))
		end
		local badge = table.concat(badgeParts, " • ")

		local desc = if isCustom and stats.recipeName
			then string.format(
				"🌟 %s : %s",
				tostring(stats.recipeName),
				tostring(stats.recipeBonusLabel or "Bonus passif actif.")
			)
			elseif
				isCustom
			then "Graine modifiée/hybride issue de la Machine Génétique (stats calculées avec tes gènes)."
			elseif baseDef and baseDef.description then tostring(baseDef.description)
			else "Plante défensive du jardin."

		local accent = if isFavorite or (isCustom and stats.recipeName)
			then UIHelpers.COLORS.AccentGold
			elseif isCustom then UIHelpers.COLORS.AccentPurple
			elseif baseDef and typeof(baseDef.accentColor) == "Color3" then baseDef.accentColor :: Color3
			else UIHelpers.COLORS.AccentGreen

		return {
			title = string.format("%s %s  [%s]", icon, name, badge),
			costText = string.format("Pose : %s", UIHelpers.formatCash(cost)),
			description = desc,
			statsLine = UIHelpers.formatPlantStatsLine(stats, baseDef),
			accentColor = accent,
		}
	end

	return {
		title = string.format("%s %s", icon, name),
		costText = string.format("Pose : %s", UIHelpers.formatCash(cost)),
		description = "Sélectionne une case verte de ta parcelle pour planter.",
		statsLine = "Clique sur une tuile débloquée pour placer cette graine.",
		accentColor = UIHelpers.COLORS.AccentGreen,
	}
end

function UIHelpers.getAllOwnedSeedKeys(state: any, GameConfig: any): { string }
	local keys: { string } = {}
	local seen: { [string]: boolean } = {}

	for _, plantId in ipairs(UIHelpers.getPlantOrder(GameConfig)) do
		if UIHelpers.isPlantUnlocked(state, plantId) and not seen[plantId] then
			seen[plantId] = true
			table.insert(keys, plantId)
		end
	end

	if typeof(state) == "table" and typeof(state.unlockedPlants) == "table" then
		for k, v in pairs(state.unlockedPlants) do
			local plantId = if typeof(k) == "number" and typeof(v) == "string"
				then v
				elseif typeof(k) == "string" and v == true then k
				else nil
			if plantId and not seen[plantId] then
				seen[plantId] = true
				table.insert(keys, plantId)
			end
		end
	end

	if typeof(state) == "table" and typeof(state.customSeeds) == "table" then
		local customMap = state.customSeeds :: { [string]: any }
		local customKeys: { string } = {}
		for seedKey, _ in pairs(customMap) do
			if not seen[seedKey] then
				table.insert(customKeys, seedKey)
			end
		end
		table.sort(customKeys, function(a, b)
			local ca = customMap[a]
			local cb = customMap[b]
			local fa = typeof(ca) == "table" and ca.isFavorite == true
			local fb = typeof(cb) == "table" and cb.isFavorite == true
			if fa ~= fb then
				return fa
			end
			local ta = if typeof(ca) == "table" and typeof(ca.createdAt) == "number" then ca.createdAt else 0
			local tb = if typeof(cb) == "table" and typeof(cb.createdAt) == "number" then cb.createdAt else 0
			if ta ~= tb then
				return ta > tb
			end
			return a < b
		end)
		for _, seedKey in ipairs(customKeys) do
			seen[seedKey] = true
			table.insert(keys, seedKey)
		end
	end

	return keys
end

return UIHelpers
