--!strict
--[[
	================================================================================
	PlaytestTelemetryService.luau — Entonnoir Onboarding & Playtest 5 Inconnus
	================================================================================
	NOTE : Module serveur commenté en français pour faciliter la lecture.

	Rôle du module (Étape 31) :
	  - Mesurer automatiquement les 7 jalons de l'entonnoir joueur :
	      1. Joined             (t = 0 s)
	      2. FirstSunflower     (1re plante posée)
	      3. FirstShooter       (1er tireur posé)
	      4. Wave1Cleared       (1re vague vaincue)
	      5. FirstOrganGraft    (métrique reine : temps vers la 1re greffe)
	      6. FirstHybridPlanted (hybride posé sur la parcelle)
	      7. Wave3Reached       (rétention début de partie)
	  - Transmettre les étapes vers `AnalyticsService:LogOnboardingFunnelStepEvent`
	    (actif sur les serveurs publiés Roblox, sans jamais lever d'erreur en Studio).
	  - Conserver en mémoire un rapport léger par session (temps écoulé, solde
	    `BrainCash` et `⚙️ Organes` à chaque vague V1→V5, skip tutoriel) consultable
	    en Playtest et nettoyé proprement dans `PlayerRemoving`.
	================================================================================
]]

local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")

export type SessionRecord = {
	userId: number,
	playerName: string,
	joinedAt: number,
	skippedTutorial: boolean,
	steps: { [number]: { name: string, elapsedSec: number, cash: number, organParts: number } },
	waveSnapshots: { [number]: { elapsedSec: number, cash: number, organParts: number } },
}

local PlaytestTelemetryService = {}

local STEP_NAMES: { [number]: string } = {
	[1] = "Joined",
	[2] = "FirstSunflower",
	[3] = "FirstShooter",
	[4] = "Wave1Cleared",
	[5] = "FirstOrganGraft",
	[6] = "FirstHybridPlanted",
	[7] = "Wave3Reached",
}

local sessions: { [Player]: SessionRecord } = {}

local function safeLogOnboardingStep(player: Player, stepNum: number, stepName: string)
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, stepNum, stepName)
	end)
end

function PlaytestTelemetryService.OnPlayerAdded(player: Player, profile: { [string]: any }?)
	local rec: SessionRecord = {
		userId = player.UserId,
		playerName = player.Name,
		joinedAt = os.clock(),
		skippedTutorial = false,
		steps = {},
		waveSnapshots = {},
	}
	sessions[player] = rec

	local cash = if profile then (tonumber(profile.cash) or 0) else 0
	local parts = if profile then (tonumber(profile.organParts) or 0) else 0
	rec.steps[1] = {
		name = STEP_NAMES[1],
		elapsedSec = 0,
		cash = math.round(cash),
		organParts = math.floor(parts),
	}
	safeLogOnboardingStep(player, 1, STEP_NAMES[1])
end

function PlaytestTelemetryService.RecordStep(player: Player, stepNum: number, profile: { [string]: any }?)
	local rec = sessions[player]
	if not rec then
		return
	end
	local stepName = STEP_NAMES[stepNum]
	if not stepName or rec.steps[stepNum] ~= nil then
		return
	end

	local elapsed = math.floor((os.clock() - rec.joinedAt) * 10 + 0.5) / 10
	local cash = if profile then math.round(tonumber(profile.cash) or 0) else 0
	local parts = if profile then math.floor(tonumber(profile.organParts) or 0) else 0
	rec.steps[stepNum] = {
		name = stepName,
		elapsedSec = elapsed,
		cash = cash,
		organParts = parts,
	}

	safeLogOnboardingStep(player, stepNum, stepName)
	if RunService:IsStudio() then
		print(
			string.format(
				"[Telemetry] %s step=%d:%s t=%.1fs cash=%d$ parts=%d",
				rec.playerName,
				stepNum,
				stepName,
				elapsed,
				cash,
				parts
			)
		)
	end
end

function PlaytestTelemetryService.RecordTutorialSkipped(player: Player, profile: { [string]: any }?)
	local rec = sessions[player]
	if not rec then
		return
	end
	rec.skippedTutorial = true
	local elapsed = math.floor((os.clock() - rec.joinedAt) * 10 + 0.5) / 10
	local cash = if profile then math.round(tonumber(profile.cash) or 0) else 0
	if RunService:IsStudio() then
		print(string.format("[Telemetry] %s TutorialSkipped t=%.1fs cash=%d$", rec.playerName, elapsed, cash))
	end
end

function PlaytestTelemetryService.RecordWaveCleared(player: Player, waveNum: number, profile: { [string]: any }?)
	local rec = sessions[player]
	if not rec then
		return
	end
	local elapsed = math.floor((os.clock() - rec.joinedAt) * 10 + 0.5) / 10
	local cash = if profile then math.round(tonumber(profile.cash) or 0) else 0
	local parts = if profile then math.floor(tonumber(profile.organParts) or 0) else 0
	rec.waveSnapshots[waveNum] = {
		elapsedSec = elapsed,
		cash = cash,
		organParts = parts,
	}

	if waveNum >= 1 then
		PlaytestTelemetryService.RecordStep(player, 4, profile)
	end
	if waveNum >= 3 then
		PlaytestTelemetryService.RecordStep(player, 7, profile)
	end
end

function PlaytestTelemetryService.GetSessionReport(player: Player): SessionRecord?
	return sessions[player]
end

function PlaytestTelemetryService.GetAllReports(): { [string]: SessionRecord }
	local out: { [string]: SessionRecord } = {}
	for p, rec in pairs(sessions) do
		out[p.Name] = rec
	end
	return out
end

function PlaytestTelemetryService.OnPlayerRemoving(player: Player)
	sessions[player] = nil
end

return PlaytestTelemetryService
