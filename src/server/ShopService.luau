--!strict
--[[
	================================================================================
	ShopService.luau — Boutique à Stock Tournant (180 s), Paliers & Déblocages
	================================================================================
	Rôle dans Brainrot Garden :
	  - Gère le cycle de rotation boutique toutes les 180 s (`RotateStock`), les
	    achats par joueur indexés par UserId (`shopPurchasedByUserId`, anti-bypass
	    reconnexion) et la projection d'offres personnalisées (`BuildOffersForPlayer`).
	  - Connecte et sécurise les 3 RemoteEvents d'achat : `BuyParcelTier`,
	    `UnlockPlant` et `BuyShopOffer` (outils, graines tournantes, packs organes).
	================================================================================
]]

local Players = game:GetService("Players")

local ShopService = {}

local ctx: any = nil
local SHOP_RESTOCK_INTERVAL = 180
local shopCycleId = 1
local shopOffers: { any } = {}
local shopNextRestockTime = os.time() + SHOP_RESTOCK_INTERVAL
local shopPurchasedByUserId: { [number]: { [string]: number } } = {}

function ShopService.BuildOffersForPlayer(player: Player): { any }
	local purchasedMap = shopPurchasedByUserId[player.UserId] or {}
	local list: { any } = {}
	for _, offer in ipairs(shopOffers) do
		local copy = table.clone(offer)
		local bought = tonumber(purchasedMap[offer.id]) or 0
		local maxStock = tonumber(offer.maxStock) or 1
		copy.remainingStock = math.max(0, maxStock - bought)
		table.insert(list, copy)
	end
	return list
end

function ShopService.GetCycleId(): number
	return shopCycleId
end

function ShopService.GetNextRestockTime(): number
	return shopNextRestockTime
end

function ShopService.RotateStock()
	shopCycleId += 1
	local featuredCategory = if ctx.WeatherEventService then ctx.WeatherEventService.GetActiveGlobalCategory() else nil
	shopOffers = if type(ctx.GameConfig.GenerateRotatingShopOffers) == "function"
		then ctx.GameConfig.GenerateRotatingShopOffers(shopCycleId, featuredCategory)
		else {}
	table.clear(shopPurchasedByUserId)
	shopNextRestockTime = os.time() + SHOP_RESTOCK_INTERVAL
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Parent and ctx.ProfileStore.GetProfile(p) and ctx.PlayerPlots[p] then
			ctx.Remotes.VisualFX:FireClient(p, "Toast", {
				message = "🔄 Stock de la Boutique renouvelé !",
			})
			ctx.PushGameState(p)
		end
	end
end

function ShopService.Init(context: any)
	ctx = context
	SHOP_RESTOCK_INTERVAL = ctx.GameConfig.SHOP_RESTOCK_INTERVAL or 180
	shopCycleId = 1
	shopOffers = if type(ctx.GameConfig.GenerateRotatingShopOffers) == "function"
		then ctx.GameConfig.GenerateRotatingShopOffers(1)
		else {}
	shopNextRestockTime = os.time() + SHOP_RESTOCK_INTERVAL
	table.clear(shopPurchasedByUserId)

	ctx.Remotes.BuyParcelTier.OnServerEvent:Connect(function(player: Player, tierIndex: any)
		if not ctx.CheckRateLimit(player, "BuyParcelTier") or not ctx.IsFiniteInt(tierIndex) then
			return
		end
		local profile = ctx.ProfileStore.GetProfile(player)
		local plot = ctx.PlayerPlots[player]
		if not profile or not plot or plot.ownerUserId ~= player.UserId then
			return
		end

		if tierIndex ~= profile.unlockedParcelTier + 1 then
			return
		end

		local tiers = ctx.GameConfig.PARCEL_TIERS
		if type(tiers) ~= "table" or not tiers[tierIndex] then
			return
		end

		local tierCfg = tiers[tierIndex]
		local cost = tonumber(tierCfg.cost) or 0
		if profile.cash < cost then
			return
		end

		profile.cash -= cost
		profile.unlockedParcelTier = tierIndex
		ctx.QuestService.MarkDirty(player, "both")
		ctx.PlotManager.ApplyParcelTierVisuals(plot, tierIndex)
		ctx.UpdatePlayerPlotSign(player)
		ctx.QuestService.RecordQuestProgress(player, "ParcelTier", tierIndex)

		ctx.Remotes.VisualFX:FireClient(player, "ParcelUnlocked", {
			plotId = plot.id,
			tier = tierIndex,
			position = plot.originCFrame.Position,
			sound = "ParcelUpgrade",
		})
		ctx.PushGameState(player)
	end)

	ctx.Remotes.UnlockPlant.OnServerEvent:Connect(function(player: Player, plantId: any)
		if not ctx.CheckRateLimit(player, "UnlockPlant") or type(plantId) ~= "string" or #plantId > 48 then
			return
		end
		local profile = ctx.ProfileStore.GetProfile(player)
		if not profile then
			return
		end

		local plantCfg = ctx.GameConfig.PLANTS[plantId]
		if not plantCfg or profile.unlockedPlants[plantId] == true then
			return
		end

		local reqRebirth = math.max(0, math.floor(tonumber(plantCfg.requiresRebirth) or 0))
		if reqRebirth > 0 and (tonumber(profile.rebirthCount) or 0) < reqRebirth then
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format(
					"🔒 Rebirth %d requis pour débloquer %s !",
					reqRebirth,
					tostring(plantCfg.name or plantId)
				),
				color = Color3.fromRGB(255, 195, 70),
				sound = "Error",
			})
			return
		end

		local unlockCost = tonumber(plantCfg.unlockCost) or 0
		if profile.cash < unlockCost then
			return
		end

		profile.cash -= unlockCost
		profile.unlockedPlants[plantId] = true
		ctx.QuestService.MarkDirty(player, "quests")
		ctx.QuestService.RecordCodexDiscovery(player, profile, {
			plantId = plantId,
			category = "BrainrotCore",
		})
		ctx.UpdatePlayerPlotSign(player)

		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = "🌱 Débloqué : " .. tostring(plantCfg.name or plantId),
			sound = "UnlockPlant",
		})
		ctx.PushGameState(player)
	end)

	ctx.Remotes.BuyShopOffer.OnServerEvent:Connect(function(player: Player, offerId: any)
		if not ctx.CheckRateLimit(player, "BuyShopOffer") or type(offerId) ~= "string" or #offerId > 64 then
			return
		end
		local profile = ctx.ProfileStore.GetProfile(player)
		if not profile then
			return
		end

		local waterToolCfg = ctx.GetToolConfig("WateringCan")
		local fertToolCfg = ctx.GetToolConfig("Fertilizer")
		local waterOfferId = if waterToolCfg
			then tostring(waterToolCfg.offerId or "perm_watering_can")
			else "perm_watering_can"
		local fertOfferId = if fertToolCfg
			then tostring(fertToolCfg.offerId or "perm_fertilizer_1")
			else "perm_fertilizer_1"

		if offerId == waterOfferId or offerId == "WateringCan" then
			if profile.tools.WateringCan == true then
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🚿 Tu possèdes déjà l'Arrosoir Brainrot !",
					sound = "Error",
				})
				return
			end
			local price = tonumber(waterToolCfg and waterToolCfg.price) or 120
			if profile.cash < price then
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", price),
					sound = "Error",
				})
				return
			end
			profile.cash -= price
			profile.tools.WateringCan = true
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🚿 Arrosoir Brainrot acheté ! Ajouté à ta Hotbar.",
				sound = "ShopBuy",
			})
			ctx.PushGameState(player)
			return
		elseif offerId == fertOfferId or offerId == "Fertilizer" then
			local price = tonumber(fertToolCfg and fertToolCfg.price) or 60
			if profile.cash < price then
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", price),
					sound = "Error",
				})
				return
			end
			profile.cash -= price
			profile.inventory.fertilizer = math.min(999, (profile.inventory.fertilizer or 0) + 1)
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "✨ +1 Engrais Brainrot acheté !",
				sound = "ShopBuy",
			})
			ctx.PushGameState(player)
			return
		end

		local targetOffer: any = nil
		for _, offer in ipairs(shopOffers) do
			if offer.id == offerId then
				targetOffer = offer
				break
			end
		end

		if not targetOffer then
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🔄 Offre expirée, stock actualisé !",
				sound = "Error",
			})
			ctx.PushGameState(player)
			return
		end

		local purchasedMap = shopPurchasedByUserId[player.UserId]
		if not purchasedMap then
			purchasedMap = {}
			shopPurchasedByUserId[player.UserId] = purchasedMap
		end
		local bought = tonumber(purchasedMap[offerId]) or 0
		local maxStock = tonumber(targetOffer.maxStock) or 1
		if maxStock <= 0 then
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "👑 Offre Mythique en rupture ! Patiente jusqu'au restock.",
				color = Color3.fromRGB(255, 165, 65),
				sound = "Error",
			})
			return
		end
		if bought >= maxStock then
			return
		end

		local price = tonumber(targetOffer.price) or 0
		if price <= 0 or profile.cash < price then
			return
		end

		if targetOffer.kind == "PreMutatedSeed" then
			local maxCustomSeeds = ctx.ProfileStore.GetMaxCustomSeeds(profile)
			if
				#profile.customSeeds >= maxCustomSeeds
				and #profile.pendingSeedLoot >= ctx.ProfileStore.MAX_PENDING_LOOT
			then
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = string.format(
						"⚠️ Inventaire (%d/%d) et File de Loot (%d/%d) pleins !",
						maxCustomSeeds,
						maxCustomSeeds,
						ctx.ProfileStore.MAX_PENDING_LOOT,
						ctx.ProfileStore.MAX_PENDING_LOOT
					),
					sound = "Error",
				})
				return
			end
			if type(targetOffer.plantId) ~= "string" or ctx.GameConfig.PLANTS[targetOffer.plantId] == nil then
				return
			end
			local newSeed = ctx.GeneticsSystem.CreateSeedInstance(
				targetOffer.plantId,
				targetOffer.dna,
				nil,
				nil,
				targetOffer.category
			)
			profile.cash -= price
			purchasedMap[offerId] = bought + 1
			local outcome = ctx.GeneticsService.GrantCustomSeedOrQueue(player, profile, newSeed, "Boutique")
			if outcome == "added" then
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🧬 Achat réussi : " .. tostring(targetOffer.title),
					sound = "ShopBuy",
				})
			end
		elseif targetOffer.kind == "Fertilizer" then
			local qty = math.max(1, math.floor(tonumber(targetOffer.quantity) or 1))
			profile.cash -= price
			purchasedMap[offerId] = bought + 1
			profile.inventory.fertilizer = math.min(999, (profile.inventory.fertilizer or 0) + qty)
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("✨ +%d Engrais Brainrot reçu !", qty),
				sound = "ShopBuy",
			})
		elseif targetOffer.kind == "OrganParts" then
			local qty = math.max(1, math.floor(tonumber(targetOffer.quantity) or 1))
			profile.cash -= price
			purchasedMap[offerId] = bought + 1
			profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + qty
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("⚙️ +%d Pièce(s) d'Organes obtenue(s) !", qty),
				color = Color3.fromRGB(115, 225, 255),
				sound = "ShopBuy",
			})
		else
			return
		end

		ctx.PushGameState(player)
	end)

	-- Rotation automatique du stock de la boutique toutes les 180 secondes
	task.spawn(function()
		while true do
			task.wait(SHOP_RESTOCK_INTERVAL)
			ShopService.RotateStock()
		end
	end)
end

return ShopService
