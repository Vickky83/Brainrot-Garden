--!strict
--[[
	================================================================================
	TutorialService.luau — Tutoriel Interactif 60 s Autoritaire Serveur (Étape 30)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Construit le bloc `tutorial` envoyé dans `GameStateUpdate` (`BuildPayload`).
	  - Valide côté serveur les 4 jalons du parcours 60 s (`OnEvent`) avec primes
	    one-shot anti-blocage (+60 $, +50 $/+1 ⚙️, +45 $, +50 $) et journalisation
	    d'entonnoir via `PlaytestTelemetryService`.
	  - Gère le Remote `TutorialAction` (`Skip` joueur + `Reset` réservé Studio).
	================================================================================
]]

local RunService = game:GetService("RunService")

local TutorialService = {}

local ctx: any = nil

-- Construit le bloc tutoriel envoyé dans GameStateUpdate (Étape 30)
function TutorialService.BuildPayload(profile: any): { [string]: any }
	local t = if type(profile) == "table" and type(profile.tutorial) == "table" then profile.tutorial else nil
	local completed = if t then (t.completed == true) else true
	local step = if completed then 5 elseif t then math.clamp(math.floor(tonumber(t.step) or 1), 1, 5) else 5
	return {
		completed = completed,
		step = step,
		plantedSunflower = if t then (t.plantedSunflower == true) else false,
		plantedPisto = if t then (t.plantedPisto == true) else false,
	}
end

-- Progression autoritaire serveur du Tutoriel 60 s (anti-exploit : chaque prime n'est versée qu'une fois)
function TutorialService.OnEvent(player: Player, eventKind: string, payload: { [string]: any }?)
	local profile = ctx.ProfileStore.GetProfile(player)
	if not profile then
		return
	end
	local data = payload or {}

	-- Télémétrie entonnoir (Étape 31) : suit les vagues et jalons même après la fin du tutoriel
	if eventKind == "WaveCleared" then
		local clearedWave = tonumber(data.wave) or 0
		if clearedWave >= 1 then
			ctx.PlaytestTelemetryService.RecordWaveCleared(player, clearedWave, profile)
		end
	elseif eventKind == "FirstGraft" then
		ctx.PlaytestTelemetryService.RecordStep(player, 5, profile)
	elseif eventKind == "PlantPlaced" then
		local primaryId = tostring(data.primaryId or "")
		if primaryId == "TournesolSkibidi" then
			ctx.PlaytestTelemetryService.RecordStep(player, 2, profile)
		elseif primaryId == "PistoSigma" then
			ctx.PlaytestTelemetryService.RecordStep(player, 3, profile)
		end
		if data.isCustom == true then
			ctx.PlaytestTelemetryService.RecordStep(player, 6, profile)
		end
	end

	if type(profile.tutorial) ~= "table" then
		return
	end
	local t = profile.tutorial
	if t.completed == true then
		return
	end

	if eventKind == "PlantPlaced" then
		local primaryId = tostring(data.primaryId or "")
		local isCustom = data.isCustom == true
		local plotPlantCount = tonumber(data.plotPlantCount) or 0

		if t.step <= 1 then
			if primaryId == "TournesolSkibidi" then
				t.plantedSunflower = true
				if not t.bonus1Given then
					t.bonus1Given = true
					profile.cash += 60
					ctx.Remotes.VisualFX:FireClient(player, "Toast", {
						message = "🎓 Bien joué ! +60 $ offerts — pose maintenant un Pisto-Sigma devant !",
						color = Color3.fromRGB(255, 218, 88),
					})
				end
			elseif primaryId == "PistoSigma" then
				t.plantedPisto = true
			end

			if (t.plantedSunflower and t.plantedPisto) or plotPlantCount >= 2 then
				t.step = 2
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "⚔️ Jardin prêt ! Clique sur LANCER VAGUE pour défendre ta parcelle !",
					color = Color3.fromRGB(116, 236, 118),
				})
			end
		elseif t.step == 4 and isCustom then
			t.step = 5
			t.completed = true
			if not t.bonus4Given then
				t.bonus4Given = true
				profile.cash += 50
			end
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🏆 Tutoriel terminé ! +50 $ — Boutique, Bonus & Menu débloqués !",
				color = Color3.fromRGB(255, 218, 88),
			})
		end
	elseif eventKind == "WaveCleared" then
		local clearedWave = tonumber(data.wave) or 0
		if t.step <= 2 and clearedWave >= 1 then
			t.step = 3
			if not t.bonus2Given then
				t.bonus2Given = true
				profile.cash += 50
			end
			-- Garantit au moins 1 Pièce d'Organe pour permettre la 1re greffe immédiate
			if (tonumber(profile.organParts) or 0) < 1 then
				profile.organParts = 1
			end
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🧬 Vague 1 vaincue ! +50 $ — ouvre le Labo à gauche pour greffer ton 1er organe !",
				color = Color3.fromRGB(118, 228, 255),
			})
		end
	elseif eventKind == "FirstGraft" then
		if t.step <= 3 then
			t.step = 4
			-- Petit coup de pouce (+45 $) afin que le joueur puisse poser immédiatement sa 1re hybride sans attendre
			profile.cash += 45
			ctx.Remotes.VisualFX:FireClient(player, "Toast", {
				message = "🌱 Plante monstre créée ! +45 $ — ferme le Labo et pose ton hybride sur ton jardin !",
				color = Color3.fromRGB(116, 236, 118),
			})
		end
	end
end

function TutorialService.Init(context: any)
	ctx = context
	-- Action client du Tutoriel 60 s (`Skip` pour passer, `Reset` réservé à Studio pour les tests QA)
	ctx.Remotes.TutorialAction.OnServerEvent:Connect(function(player: Player, actionName: any)
		if not ctx.CheckRateLimit(player, "TutorialAction") or type(actionName) ~= "string" then
			return
		end
		local profile = ctx.ProfileStore.GetProfile(player)
		if not profile or type(profile.tutorial) ~= "table" then
			return
		end
		if actionName == "Skip" then
			if not profile.tutorial.completed then
				profile.tutorial.completed = true
				profile.tutorial.step = 5
				ctx.PlaytestTelemetryService.RecordTutorialSkipped(player, profile)
				ctx.Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🎓 Tutoriel passé — tous les menus sont débloqués !",
					color = Color3.fromRGB(182, 202, 222),
				})
				ctx.PushGameState(player, "full")
			end
		elseif actionName == "Reset" and RunService:IsStudio() then
			profile.tutorial = {
				completed = false,
				step = 1,
				plantedSunflower = false,
				plantedPisto = false,
				bonus1Given = false,
				bonus2Given = false,
				bonus4Given = false,
			}
			ctx.PushGameState(player, "full")
		end
	end)
end

return TutorialService
