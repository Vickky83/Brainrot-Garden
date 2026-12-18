--!strict
--[[
	================================================================================
	RetentionService.luau — Connexion 7j, Récolte Hors-Ligne, Prestige & Paramètres
	================================================================================
	Rôle dans Brainrot Garden :
	  - Traite les 3 systèmes de rétention autoritaires serveur :
	      1. Calendrier 7 jours (`HandleClaimDailyLogin` / `ClaimDailyLogin`),
	      2. Récolte hors-ligne basée sur l'armée réelle (`HandleClaimOfflineHarvest`
	         / `ClaimOfflineHarvest`),
	      3. Prestige / Rebirth avec bonus permanents (`HandleTriggerRebirth` /
	         `TriggerRebirth`).
	  - Valide et sauvegarde également les réglages Audio 3D / Qualité VFX
	    (`UpdateSettings`).
	================================================================================
]]

local RetentionService = {}

local ctx: any = nil

function RetentionService.HandleClaimDailyLogin(player: Player): (boolean, string?)
	local profile = ctx.ProfileStore.GetProfile(player)
	if not profile then
		return false, "Profil introuvable."
	end
	local ok, msg = ctx.QuestService.ClaimDailyLoginReward(player, profile, ctx.GeneticsService)
	if ok then
		ctx.LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = msg or "🎁 Récompense journalière réclamée !",
			color = Color3.fromRGB(95, 230, 130),
			sound = "DailyLogin",
		})
		ctx.PushGameState(player)
		return true, msg
	elseif type(msg) == "string" and msg ~= "" then
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = msg,
			color = Color3.fromRGB(245, 165, 65),
			sound = "Error",
		})
	end
	return false, msg
end

function RetentionService.HandleClaimOfflineHarvest(player: Player): (boolean, string)
	local profile = ctx.ProfileStore.GetProfile(player)
	if not profile then
		return false, "no_profile"
	end
	local offlineCash = math.max(0, math.floor(tonumber(profile.pendingOfflineCash) or 0))
	local offlineParts = math.max(0, math.floor(tonumber(profile.pendingOfflineOrganParts) or 0))
	if offlineCash <= 0 and offlineParts <= 0 then
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = "💤 Aucune récolte hors-ligne en attente pour le moment.",
			color = Color3.fromRGB(185, 195, 215),
			sound = "Error",
		})
		return false, "empty"
	end

	-- Anti-duplication strict : remise à zéro AVANT de créditer les gains
	profile.pendingOfflineCash = 0
	profile.pendingOfflineOrganParts = 0
	profile.pendingOfflineSeconds = 0
	ctx.QuestService.MarkDirty(player, "retention")

	if offlineCash > 0 then
		profile.cash += offlineCash
	end
	if offlineParts > 0 then
		profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + offlineParts
	end

	ctx.LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
	ctx.Remotes.VisualFX:FireClient(player, "Toast", {
		message = if offlineParts > 0
			then string.format(
				"💤 Récolte hors-ligne récupérée : +%d $ et +%d ⚙️ !",
				offlineCash,
				offlineParts
			)
			else string.format("💤 Récolte hors-ligne récupérée : +%d $ !", offlineCash),
		color = Color3.fromRGB(95, 230, 145),
		sound = "OfflineClaim",
	})
	ctx.PushGameState(player)
	return true, "claimed"
end

function RetentionService.HandleTriggerRebirth(player: Player): (boolean, string)
	local profile = ctx.ProfileStore.GetProfile(player)
	local plot = ctx.PlayerPlots[player]
	if not profile or not plot or plot.ownerUserId ~= player.UserId then
		return false, "no_plot"
	end
	local state = if ctx.CombatEngine then ctx.CombatEngine.GetPlotState(plot.id) else nil
	if not state then
		return false, "no_state"
	end
	if state.waveActive == true then
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = "⚠️ Termine la vague en cours avant de lancer un Rebirth !",
			color = Color3.fromRGB(245, 160, 65),
			sound = "Error",
		})
		return false, "wave_active"
	end

	local rebirthCfg = ctx.GameConfig.REBIRTH_CONFIG or {}
	local maxRebirth = math.max(1, math.floor(tonumber(rebirthCfg.MAX_REBIRTH) or 10))
	local currentRebirth = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
	if currentRebirth >= maxRebirth then
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = string.format("👑 Tu as déjà atteint le rang maximum (Rebirth %d) !", maxRebirth),
			color = Color3.fromRGB(255, 205, 65),
			sound = "Error",
		})
		return false, "max_rebirth"
	end

	local req = ctx.GameConfig.GetRebirthRequirements(currentRebirth)
	local reqTier = math.max(1, math.floor(tonumber(req and req.reqParcelTier) or 5))
	local reqWave = math.max(1, math.floor(tonumber(req and req.reqBestWave) or 5))
	if (tonumber(profile.unlockedParcelTier) or 1) < reqTier or (tonumber(profile.bestWave) or 0) < reqWave then
		ctx.Remotes.VisualFX:FireClient(player, "Toast", {
			message = string.format(
				"🔒 Prérequis Rebirth : Parcelle %d/%d et Record Vague %d.",
				tonumber(profile.unlockedParcelTier) or 1,
				reqTier,
				reqWave
			),
			color = Color3.fromRGB(245, 150, 60),
			sound = "Error",
		})
		return false, "requirements_not_met"
	end

	local newRebirth = currentRebirth + 1
	local startingCash = math.max(0, math.floor(tonumber(rebirthCfg.STARTING_CASH_ON_REBIRTH) or 100))
	local rewardParts = math.max(0, math.floor(tonumber(rebirthCfg.REWARD_ORGAN_PARTS) or 4))

	-- Reset sélectif : Cash & Parcelle remis à zéro ; Plantes, Graines Custom,
	-- File de Loot, Codex, Succès, Outils, Organes et ADN Zombie conservés.
	profile.rebirthCount = newRebirth
	profile.cash = startingCash
	profile.unlockedParcelTier = 1
	profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + rewardParts
	ctx.QuestService.MarkDirty(player, "both")

	ctx.CombatEngine.ResetPlotForRebirth(plot.id)
	ctx.ProfileStore.UpdatePlotArmySnapshot(player, {})
	ctx.PlotManager.ApplyParcelTierVisuals(plot, 1)
	ctx.UpdatePlayerPlotSign(player)
	ctx.LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)

	local newMult = ctx.GameConfig.GetRebirthCashMultiplier(newRebirth)
	ctx.Remotes.VisualFX:FireClient(player, "Toast", {
		message = string.format(
			"⭐ REBIRTH %d RÉUSSI ! ×%.2f Cash permanent + %d ⚙️ Pièces d'Organes !",
			newRebirth,
			newMult,
			rewardParts
		),
		color = Color3.fromRGB(255, 210, 65),
		sound = "Rebirth",
	})
	ctx.Remotes.VisualFX:FireClient(player, "RebirthSuccess", {
		rebirthCount = newRebirth,
		cashMultiplier = newMult,
		rewardOrganParts = rewardParts,
		position = plot.originCFrame.Position,
	})
	ctx.PushGameState(player, "full")
	return true, "rebirth_ok"
end

function RetentionService.Init(context: any)
	ctx = context
	ctx.Remotes.ClaimDailyLogin.OnServerEvent:Connect(function(player: Player)
		if not ctx.CheckRateLimit(player, "ClaimDailyLogin") then
			return
		end
		RetentionService.HandleClaimDailyLogin(player)
	end)

	ctx.Remotes.ClaimOfflineHarvest.OnServerEvent:Connect(function(player: Player)
		if not ctx.CheckRateLimit(player, "ClaimOfflineHarvest") then
			return
		end
		RetentionService.HandleClaimOfflineHarvest(player)
	end)

	ctx.Remotes.TriggerRebirth.OnServerEvent:Connect(function(player: Player)
		if not ctx.CheckRateLimit(player, "TriggerRebirth") then
			return
		end
		RetentionService.HandleTriggerRebirth(player)
	end)

	-- Mise à jour sécurisée des paramètres audio et qualité VFX du joueur (Étape 34)
	local ALLOWED_SETTING_KEYS: { [string]: boolean } = {
		musicVolume = true,
		sfxVolume = true,
		uiVolume = true,
		muted = true,
		vfxQuality = true,
		lowPerfPromptDismissed = true,
	}

	ctx.Remotes.UpdateSettings.OnServerEvent:Connect(function(player: Player, payload: any)
		if not ctx.CheckRateLimit(player, "UpdateSettings") or type(payload) ~= "table" then
			return
		end
		local profile = ctx.ProfileStore.GetProfile(player)
		if not profile then
			return
		end
		if type(profile.settings) ~= "table" then
			profile.settings = {
				musicVolume = 0.50,
				sfxVolume = 0.80,
				uiVolume = 0.80,
				muted = false,
				vfxQuality = "Eleve",
				lowPerfPromptDismissed = false,
			}
		end

		local settings: { [string]: any } = profile.settings
		local updated = false
		for key in pairs(ALLOWED_SETTING_KEYS) do
			local val = payload[key]
			if val ~= nil then
				if key == "musicVolume" or key == "sfxVolume" or key == "uiVolume" then
					if ctx.IsFiniteNumber(val) then
						local clamped = math.clamp(val :: number, 0, 1)
						settings[key] = math.round(clamped * 100) / 100
						updated = true
					end
				elseif key == "muted" or key == "lowPerfPromptDismissed" then
					if type(val) == "boolean" then
						settings[key] = val
						updated = true
					end
				elseif key == "vfxQuality" then
					if val == "Eleve" or val == "Leger" then
						settings[key] = val
						updated = true
					end
				end
			end
		end

		if updated then
			ctx.PushGameState(player, "fast")
		end
	end)
end

return RetentionService
