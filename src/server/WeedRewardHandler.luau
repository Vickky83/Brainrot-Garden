--!strict
--[[
	================================================================================
	WeedRewardHandler.luau — Récompenses, Pity Organes & Combo des 10 Herbes Criardes
	================================================================================
	Rôle dans Brainrot Garden :
	  - Traite le callback `OnWeedPulled` déclenché par `WeedFarmService` :
	      * gains BrainCash avec multiplicateurs combo, météo et Rebirth,
	      * système de garantie (pity) de pièces d'organes ⚙️ (`pullSinceOrganByUserId`),
	      * récompenses spéciales (Rosée, Compost, Bons ADN, Capsules rares,
	        arrosage gratuit) et progression des quêtes / Codex Herbier.
	  - Nettoie le compteur de pity sur `ClearPlayer(userId)` au départ du joueur.
	================================================================================
]]

local HttpService = game:GetService("HttpService")

local WeedRewardHandler = {}

local ctx: any = nil
local pullSinceOrganByUserId: { [number]: number } = {}

function WeedRewardHandler.ClearPlayer(userId: number)
	pullSinceOrganByUserId[userId] = nil
end

function WeedRewardHandler.Init(context: any)
	ctx = context
end

function WeedRewardHandler.OnWeedPulled(
	player: Player,
	reward: number,
	pos: Vector3,
	phrase: string,
	meta: { [string]: any }?
)
	local profile = ctx.ProfileStore.GetProfile(player)
	if not profile then
		return
	end

	local finalReward = ctx.QuestService.ApplyCodexCashBonus(profile, reward)
	profile.cash += finalReward
	profile.stats.weedsPulled += 1

	-- Tirage de Pièce d'Organe ⚙️ avec garantie pity (tous les 6 arrachages sans drop)
	local weedId = if meta then meta.weedId else nil
	local weedCfg = if type(weedId) == "string" and ctx.GameConfig.WEED_TYPES
		then ctx.GameConfig.WEED_TYPES[weedId]
		else nil
	local organChance = if meta and meta.organPartChance ~= nil
		then (tonumber(meta.organPartChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.organPartChance) or 0)
		else 0
	local bonusTwoChance = if meta and meta.bonusTwoPartsChance ~= nil
		then (tonumber(meta.bonusTwoPartsChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.bonusTwoPartsChance) or 0)
		else 0
	local pityThreshold = math.max(1, math.floor(tonumber(ctx.GameConfig.WEED_ORGAN_PITY_PULLS) or 6))

	local pullsSince = (pullSinceOrganByUserId[player.UserId] or 0) + 1
	local rolledOrgan = organChance > 0 and math.random() < organChance
	local organPartsGranted = 0
	if rolledOrgan or pullsSince >= pityThreshold then
		organPartsGranted = 1
		if rolledOrgan and bonusTwoChance > 0 and math.random() < bonusTwoChance then
			organPartsGranted = 2
		end
		pullSinceOrganByUserId[player.UserId] = 0
	else
		pullSinceOrganByUserId[player.UserId] = pullsSince
	end

	if type(profile.weedProgress) ~= "table" then
		profile.weedProgress = {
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
		}
	end
	local wp = profile.weedProgress
	local caps = if type(ctx.GameConfig.WEED_RESOURCE_CAPS) == "table"
		then ctx.GameConfig.WEED_RESOURCE_CAPS
		else {
			dew = 3,
			compostPerFertilizer = 4,
			fertilizerCap15m = 3,
			organCap15m = 12,
			window15mSec = 900,
			dnaPerVoucher = 4,
			capsuleFragmentsPerCapsule = 5,
			capsuleCap1h = 1,
			window1hSec = 3600,
		}
	local nowUnix = os.time()
	local win15m = tonumber(caps.window15mSec) or 900
	local win1h = tonumber(caps.window1hSec) or 3600
	if (tonumber(wp.organ15mResetAt) or 0) <= nowUnix then
		wp.organ15mCount = 0
		wp.organ15mResetAt = nowUnix + win15m
	end
	if (tonumber(wp.fert15mResetAt) or 0) <= nowUnix then
		wp.fert15mCount = 0
		wp.fert15mResetAt = nowUnix + win15m
	end
	if (tonumber(wp.capsule1hResetAt) or 0) <= nowUnix then
		wp.capsule1hCount = 0
		wp.capsule1hResetAt = nowUnix + win1h
	end

	local organCap15m = tonumber(caps.organCap15m) or 12
	if organPartsGranted > 0 then
		if (wp.organ15mCount or 0) >= organCap15m then
			organPartsGranted = 0
		else
			local room = organCap15m - (wp.organ15mCount or 0)
			organPartsGranted = math.min(organPartsGranted, room)
			wp.organ15mCount = (wp.organ15mCount or 0) + organPartsGranted
			profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + organPartsGranted
		end
	end

	-- Mécaniques des 10 Herbes Criardes (PLAN_10_HERBES_CRIARDES.md) :
	-- 1) Rosée (PitiePousse 35 % / RougiPousse garantie, stock max 3)
	local guaranteedDew = if meta and meta.guaranteedDew ~= nil
		then math.max(0, math.floor(tonumber(meta.guaranteedDew) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.guaranteedDew) or 0))
		else 0
	local dewChance = if meta and meta.dewChance ~= nil
		then (tonumber(meta.dewChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.dewChance) or 0)
		else 0
	local dewGain = guaranteedDew
	if dewGain == 0 and dewChance > 0 and math.random() < dewChance then
		dewGain = 1
	end
	if dewGain > 0 then
		local dewCap = tonumber(caps.dew) or 3
		if (wp.dew or 0) < dewCap then
			wp.dew = math.min(dewCap, (wp.dew or 0) + dewGain)
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("💧 +1 Rosée (%d/%d) — appliquée entre les vagues !", wp.dew, dewCap),
				color = Color3.fromRGB(106, 230, 255),
			})
		end
	end

	-- 2) Compost (RonflHerbe 40 %, 4/4 -> +1 Engrais, cap 3 / 15 min)
	local compostChance = if meta and meta.compostChance ~= nil
		then (tonumber(meta.compostChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.compostChance) or 0)
		else 0
	if compostChance > 0 and math.random() < compostChance then
		local perFert = tonumber(caps.compostPerFertilizer) or 4
		local fertCap = tonumber(caps.fertilizerCap15m) or 3
		wp.compost = (wp.compost or 0) + 1
		if wp.compost >= perFert then
			if (wp.fert15mCount or 0) < fertCap then
				wp.compost -= perFert
				wp.fert15mCount = (wp.fert15mCount or 0) + 1
				profile.inventory.fertilizer = (profile.inventory.fertilizer or 0) + 1
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "✨ Compost 4/4 → +1 Engrais Brainrot ajouté !",
					color = Color3.fromRGB(132, 236, 86),
					sound = "Buy",
				})
			else
				wp.compost = perFert - 1
			end
		else
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("🌱 +1 Éclat de Compost (%d/%d)", wp.compost, perFert),
				color = Color3.fromRGB(145, 224, 122),
			})
		end
	end

	-- 3) Drop direct d'Engrais (RonceRage 20 % / CramponPousse 30 %, cap 3 / 15 min partagé)
	local fertChance = if meta and meta.fertilizerChance ~= nil
		then (tonumber(meta.fertilizerChance) or 0)
		elseif weedCfg then (tonumber(weedCfg.fertilizerChance) or 0)
		else 0
	if fertChance > 0 and math.random() < fertChance then
		local fertCap = tonumber(caps.fertilizerCap15m) or 3
		if (wp.fert15mCount or 0) < fertCap then
			wp.fert15mCount = (wp.fert15mCount or 0) + 1
			profile.inventory.fertilizer = (profile.inventory.fertilizer or 0) + 1
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "✨ +1 Engrais Brainrot trouvé !",
				color = Color3.fromRGB(132, 236, 86),
				sound = "Buy",
			})
		end
	end

	-- 4) Rigol'Herbe : boost « Fou Rire » (+18 % vitesse Hub pendant 15 s, non cumulable)
	local speedPct = if meta and meta.speedBuffPct ~= nil
		then (tonumber(meta.speedBuffPct) or 0)
		elseif weedCfg then (tonumber(weedCfg.speedBuffPct) or 0)
		else 0
	if speedPct > 0 then
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local dur = math.max(5, tonumber(meta and meta.speedBuffSec or (weedCfg and weedCfg.speedBuffSec)) or 15)
		if hum then
			local baseWalk = tonumber(hum:GetAttribute("BaseWalkSpeed")) or 16
			if hum:GetAttribute("BaseWalkSpeed") == nil then
				hum:SetAttribute("BaseWalkSpeed", hum.WalkSpeed)
				baseWalk = hum.WalkSpeed
			end
			hum.WalkSpeed = math.round(baseWalk * (1 + speedPct))
			local token = HttpService:GenerateGUID(false)
			hum:SetAttribute("RigolBoostToken", token)
			task.delay(dur, function()
				if hum.Parent and hum:GetAttribute("RigolBoostToken") == token then
					hum.WalkSpeed = baseWalk
				end
			end)
		end
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = string.format("😂 Fou Rire ! +18 %% vitesse & combo 6 s (%ds) !", math.round(dur)),
			color = Color3.fromRGB(244, 232, 68),
		})
	end

	-- 5) Ronce-Rage : prépare le boost « Rage Verte » (+10 % cadence 20 s sur la prochaine vague)
	local fireRatePct = if meta and meta.fireRateBuffPct ~= nil
		then (tonumber(meta.fireRateBuffPct) or 0)
		elseif weedCfg then (tonumber(weedCfg.fireRateBuffPct) or 0)
		else 0
	if fireRatePct > 0 then
		wp.ronceRageReady = true
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = "😡 Rage Verte prête ! +10 % cadence (20 s) à la prochaine vague !",
			color = Color3.fromRGB(255, 118, 168),
		})
	end

	-- 6) Choc-Racine / Truffe-Roi : Fragments ADN (4/4 -> Bon Labo -50 % cash, jamais sur ⚙️)
	local dnaGain = if meta and meta.dnaFragments ~= nil
		then math.max(0, math.floor(tonumber(meta.dnaFragments) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.dnaFragments) or 0))
		else 0
	if dnaGain > 0 then
		local perVoucher = tonumber(caps.dnaPerVoucher) or 4
		wp.dnaFragments = (wp.dnaFragments or 0) + dnaGain
		if wp.dnaFragments >= perVoucher then
			wp.dnaFragments -= perVoucher
			wp.labDiscountVouchers = math.min(10, (wp.labDiscountVouchers or 0) + 1)
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🧬 ADN 4/4 → Bon Labo -50 % cash prêt pour ta prochaine greffe !",
				color = Color3.fromRGB(82, 224, 255),
				sound = "QuestClaim",
			})
		else
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("🧬 +%d Fragment ADN (%d/%d)", dnaGain, wp.dnaFragments, perVoucher),
				color = Color3.fromRGB(82, 224, 255),
			})
		end
	end

	-- 7) Diva-Fleur / Truffe-Roi : Fragments Capsule Rare (5/5 -> Capsule Rare, cap 1 / heure)
	local capGain = if meta and meta.capsuleFragments ~= nil
		then math.max(0, math.floor(tonumber(meta.capsuleFragments) or 0))
		elseif weedCfg then math.max(0, math.floor(tonumber(weedCfg.capsuleFragments) or 0))
		else 0
	if capGain > 0 then
		local perCapsule = tonumber(caps.capsuleFragmentsPerCapsule) or 5
		local cap1h = tonumber(caps.capsuleCap1h) or 1
		wp.capsuleFragments = (wp.capsuleFragments or 0) + capGain
		if wp.capsuleFragments >= perCapsule then
			if (wp.capsule1hCount or 0) < cap1h then
				wp.capsuleFragments -= perCapsule
				wp.capsule1hCount = (wp.capsule1hCount or 0) + 1
				local unlockedPool: { string } = {}
				for pid, ok in pairs(profile.unlockedPlants) do
					if ok == true and ctx.GameConfig.PLANTS[pid] ~= nil then
						table.insert(unlockedPool, pid)
					end
				end
				local sp = if #unlockedPool > 0 then unlockedPool[math.random(1, #unlockedPool)] else "PistoSigma"
				local cats = ctx.GameConfig.AESTHETIC_CATEGORIES_V1 or { "FrutigerAero", "Cyberpunk", "Cristal" }
				local cat = cats[math.random(1, #cats)]
				local elems = ctx.GeneticsSystem.ACTIVE_ELEMENTS
				local rareSeed = ctx.GeneticsSystem.CreateSeedInstance(sp, {
					Degats = 3,
					Cadence = 3,
					Vitalite = 2,
					Rendement = 2,
					Element = elems[math.random(1, #elems)],
					TraitSpecial = "Aucun",
				}, nil, nil, cat)
				ctx.GeneticsService.GrantCustomSeedOrQueue(player, profile, rareSeed, "Capsule Herbe")
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🎁 Capsule 5/5 → 1 Capsule Graine Rare reçue !",
					color = Color3.fromRGB(255, 205, 65),
					sound = "QuestClaim",
				})
			else
				wp.capsuleFragments = perCapsule - 1
			end
		else
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("🎁 +%d Fragment Capsule (%d/%d)", capGain, wp.capsuleFragments, perCapsule),
				color = Color3.fromRGB(255, 198, 68),
			})
		end
	end

	-- 8) Diva-Fleur / Truffe-Roi : Titres Codex & Déco Porche prestige (0 pay-to-win)
	local titleUnlock = if meta and type(meta.unlocksTitle) == "string"
		then meta.unlocksTitle
		elseif weedCfg and type(weedCfg.unlocksTitle) == "string" then weedCfg.unlocksTitle
		else nil
	if titleUnlock and profile.codex and type(profile.codex.unlockedTitles) == "table" then
		if profile.codex.unlockedTitles[titleUnlock] ~= true then
			profile.codex.unlockedTitles[titleUnlock] = true
			ctx.QuestService.InvalidateCodexCache(profile)
			local titleLabel = (
				ctx.ProfileStore.CODEX_TITLE_LABELS and ctx.ProfileStore.CODEX_TITLE_LABELS[titleUnlock]
			) or titleUnlock
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format("👑 Nouveau Titre débloqué : %s !", tostring(titleLabel)),
				color = Color3.fromRGB(255, 215, 65),
				sound = "SecretRecipe",
			})
		end
	end
	local decoUnlock = if meta and type(meta.unlocksPorchDeco) == "string"
		then meta.unlocksPorchDeco
		elseif weedCfg and type(weedCfg.unlocksPorchDeco) == "string" then weedCfg.unlocksPorchDeco
		else nil
	if decoUnlock then
		if type(wp.unlockedPorchDecos) ~= "table" then
			wp.unlockedPorchDecos = {}
		end
		wp.unlockedPorchDecos[decoUnlock] = true
	end

	local questPullCount = if meta and meta.questPullCount ~= nil
		then math.max(1, math.floor(tonumber(meta.questPullCount) or 1))
		elseif weedCfg and weedCfg.questPullCount ~= nil then math.max(
			1,
			math.floor(tonumber(weedCfg.questPullCount) or 1)
		)
		else 1
	ctx.QuestService.RecordQuestProgress(player, "PullWeed", questPullCount)
	ctx.Remotes.VisualFX:FireClient(player, "WeedScream", {
		amount = finalReward,
		baseReward = if meta then meta.baseReward else reward,
		organParts = organPartsGranted,
		position = pos,
		phrase = phrase,
		weedId = weedId,
		rarity = if meta then meta.rarity else "Commun",
		comboCount = if meta then meta.comboCount else 1,
		comboMultiplier = if meta then meta.comboMultiplier else 1.0,
		color = if meta then meta.color else nil,
	})
	-- Diffuse le cri d'herbe aux joueurs voisins <= 65 studs via UnreliableRemoteEvent (sans doublon pour l'arracheur)
	local weedIdStr = if type(weedId) == "string" then weedId else nil
	local rarityStr = if meta and type(meta.rarity) == "string" then meta.rarity else "Commun"
	ctx.CombatEngine.QueueWorldCombatEvent(pos, "W", weedIdStr, rarityStr, 65, player)
	ctx.PushGameState(player, "fast")
end

return WeedRewardHandler
