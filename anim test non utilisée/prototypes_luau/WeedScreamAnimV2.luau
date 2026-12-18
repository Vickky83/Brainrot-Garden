--!strict
--[[
	================================================================================
	WeedScreamAnimV2.luau — Machine à États Client des Herbes Criardes (6 États)
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Ne modifie aucun fichier de production (`src/`).

	Rôle du module :
	  1. Gérer les 6 états client des Mauvaises Herbes Criardes (`Paniquille` et
	     les 10 espèces évoluées) sans aucun trafic réseau client -> serveur :
	       1. Idle        (<= 90 st, coupé en Qualité "Leger")
	       2. Panique     (approche joueur <= 14 st, intensité 0.35..1.0)
	       3. Arrachage   (hold 0.35 s, restauration EXACTE 0.0000 st à l'annulation)
	       4. Cri         (masquage local + clone client vrille 0.38 s + SparkleBubble)
	       5. Recompense  (pop orbe + UIScale bounce borné <= 1.26x)
	       6. Disparition (éclatement final + nettoyage Trove/Debris complet)
	  2. Garantir l'invariant critique Charte Juice Niv. 4 :
	     si le joueur annule pendant le hold (`PromptButtonHoldEnded`), le pivot
	     de l'herbe et ses sous-parties (`partA`/`partB`) sont restaurés à
	     `0.0000 st` exacts (`savedPivot` / `partARel` / `partBRel`).
	================================================================================
]]

export type MathEnv = {
	CFrame: any?,
	Vector3: any?,
	TweenInfo: any?,
}

export type WeedState = "Idle" | "Panique" | "Arrachage" | "Cri" | "Recompense" | "Disparition"

export type WeedPoseResult = {
	state: WeedState,
	pivotCF: any,
	partACF: any?,
	partBCF: any?,
	hiddenLocally: boolean,
	clonePivotCF: any?,
	cloneScale: number,
	sparkleEmitCount: number,
	hudBounceScale: number,
	screamPitchMult: number,
	cleanedUp: boolean,
}

export type WeedControllerState = {
	weedId: string,
	rarity: string,
	basePivot: any,
	partARel: any?,
	partBRel: any?,
	seed: number,
	holdDuration: number,
	state: WeedState,
	holdActive: boolean,
	holdStartSec: number,
	hiddenByPull: boolean,
	ejectStartSec: number,
	ejectElapsedSec: number,
	currentPivot: any,
	currentPartACF: any?,
	currentPartBCF: any?,
	cleanedUp: boolean,
}

local WeedScreamAnimV2 = {}

WeedScreamAnimV2.STATES = {
	"Idle",
	"Panique",
	"Arrachage",
	"Cri",
	"Recompense",
	"Disparition",
} :: { WeedState }

WeedScreamAnimV2.CULL_DISTANCE_STUDS = 90
WeedScreamAnimV2.PANIC_RADIUS_STUDS = 14
WeedScreamAnimV2.DEFAULT_HOLD_DURATION_SEC = 0.35
WeedScreamAnimV2.HOLD_MAX_LIFT_STUDS = 0.15
WeedScreamAnimV2.HOLD_MAX_VIB_STUDS = 0.085
WeedScreamAnimV2.HOLD_MAX_TILT_RAD = 0.09
WeedScreamAnimV2.EJECT_FLIGHT_DURATION_SEC = 0.38
WeedScreamAnimV2.MAX_SPARKLE_PARTICLES = 10
WeedScreamAnimV2.CAPPED_WEED_SPARKLES = 7
WeedScreamAnimV2.MAX_HUD_BOUNCE_SCALE = 1.26

WeedScreamAnimV2.RARITY_PITCH_MULTS = {
	Commun = 1.00,
	Rare = 1.12,
	Epique = 1.24,
	Brainrot = 1.38,
} :: { [string]: number }

local activeCFrameLib: any = nil

function WeedScreamAnimV2.ConfigureEnv(env: MathEnv?): ()
	if env and env.CFrame then
		activeCFrameLib = env.CFrame
	else
		activeCFrameLib = nil
	end
end

local function getCF(): any
	return activeCFrameLib or CFrame
end

--- Crée l'état initial d'une instance d'herbe criarde côté client.
function WeedScreamAnimV2.CreateState(
	weedId: string,
	basePivot: any,
	options: {
		rarity: string?,
		partARel: any?,
		partBRel: any?,
		seed: number?,
		holdDuration: number?,
	}?
): WeedControllerState
	local opts = options or {}
	local pos = basePivot.Position
	local defaultSeed = math.abs((pos.X or 0) * 0.71 + (pos.Z or 0) * 1.13) % 6.28
	return {
		weedId = weedId,
		rarity = opts.rarity or "Commun",
		basePivot = basePivot,
		partARel = opts.partARel,
		partBRel = opts.partBRel,
		seed = opts.seed or defaultSeed,
		holdDuration = math.max(0.08, opts.holdDuration or WeedScreamAnimV2.DEFAULT_HOLD_DURATION_SEC),
		state = "Idle",
		holdActive = false,
		holdStartSec = 0,
		hiddenByPull = false,
		ejectStartSec = 0,
		ejectElapsedSec = 0,
		currentPivot = basePivot,
		currentPartACF = if opts.partARel then basePivot * opts.partARel else nil,
		currentPartBCF = if opts.partBRel then basePivot * opts.partBRel else nil,
		cleanedUp = false,
	}
end

--- Restaure strictement à 0.0000 st le pivot et les sous-parties de l'herbe.
function WeedScreamAnimV2.RestoreExactBasePose(ctrl: WeedControllerState): ()
	ctrl.currentPivot = ctrl.basePivot
	ctrl.currentPartACF = if ctrl.partARel then ctrl.basePivot * ctrl.partARel else nil
	ctrl.currentPartBCF = if ctrl.partBRel then ctrl.basePivot * ctrl.partBRel else nil
end

--- État 1 & 2 : Met à jour `Idle` (<= 90 st) ou `Panique` (<= 14 st) selon distance et qualité.
function WeedScreamAnimV2.StepProximity(
	ctrl: WeedControllerState,
	nowSec: number,
	distanceStuds: number,
	quality: "Eleve" | "Leger",
	weedHoldAnticipation: boolean?
): WeedPoseResult
	local CF = getCF()
	if ctrl.holdActive then
		return WeedScreamAnimV2.StepHold(ctrl, nowSec)
	end
	if ctrl.state == "Cri" or ctrl.state == "Recompense" or ctrl.state == "Disparition" then
		return WeedScreamAnimV2.StepEjection(ctrl, 0, quality)
	end

	-- Coupure stricte en Qualité "Leger" ou au-delà de 90 st : restauration exacte
	if quality == "Leger" or weedHoldAnticipation == false or distanceStuds > WeedScreamAnimV2.CULL_DISTANCE_STUDS then
		ctrl.state = "Idle"
		WeedScreamAnimV2.RestoreExactBasePose(ctrl)
		return {
			state = "Idle",
			pivotCF = ctrl.currentPivot,
			partACF = ctrl.currentPartACF,
			partBCF = ctrl.currentPartBCF,
			hiddenLocally = false,
			clonePivotCF = nil,
			cloneScale = 1.0,
			sparkleEmitCount = 0,
			hudBounceScale = 1.0,
			screamPitchMult = 1.0,
			cleanedUp = false,
		}
	end

	if distanceStuds > WeedScreamAnimV2.PANIC_RADIUS_STUDS then
		-- État 1 : Idle doux (respiration et balancement <= 90 st)
		ctrl.state = "Idle"
		local idleSway = math.sin(nowSec * 1.9 + ctrl.seed) * 0.045
		local idleBob = (0.5 + 0.5 * math.sin(nowSec * 1.9 + ctrl.seed)) * 0.025
		local idleCF = ctrl.basePivot * CF.new(0, idleBob, 0) * CF.Angles(0, idleSway * 0.5, idleSway)
		ctrl.currentPivot = idleCF
		ctrl.currentPartACF = if ctrl.partARel then idleCF * ctrl.partARel else nil
		ctrl.currentPartBCF = if ctrl.partBRel then idleCF * ctrl.partBRel else nil
	else
		-- État 2 : Panique à l'approche (<= 14 st)
		ctrl.state = "Panique"
		local intensity = math.clamp(1 - (distanceStuds / WeedScreamAnimV2.PANIC_RADIUS_STUDS), 0.35, 1.0)
		local nextPivot = ctrl.basePivot
		if ctrl.weedId == "Paniquille" or ctrl.weedId == "RonceRage" then
			local tx = math.sin(nowSec * 36 + ctrl.seed) * 0.06 * intensity
			local tz = math.cos(nowSec * 29 + ctrl.seed) * 0.06 * intensity
			local hopY = math.abs(math.sin(nowSec * 14 + ctrl.seed)) * 0.14 * intensity
			local tiltZ = math.sin(nowSec * 32 + ctrl.seed) * 0.11 * intensity
			local yawOsc = math.sin(nowSec * 18 + ctrl.seed) * 0.16 * intensity
			nextPivot = ctrl.basePivot * CF.new(tx, hopY, tz) * CF.Angles(0, yawOsc, tiltZ)
			local armWave = math.sin(nowSec * 28 + ctrl.seed) * 0.25 * intensity
			ctrl.currentPartACF = if ctrl.partARel
				then nextPivot * ctrl.partARel * CF.Angles(0, 0, -0.65 * intensity + armWave)
				else nil
			ctrl.currentPartBCF = if ctrl.partBRel
				then nextPivot * ctrl.partBRel * CF.Angles(0, 0, 0.65 * intensity - armWave)
				else nil
		elseif ctrl.weedId == "RonflHerbe" then
			local breathe = math.sin(nowSec * 2.2 + ctrl.seed)
			local breatheY = math.max(0, breathe) * 0.055 * intensity
			local snoreRoll = breathe * 0.045 * intensity
			nextPivot = ctrl.basePivot * CF.new(0, breatheY, 0) * CF.Angles(snoreRoll * 0.6, 0, snoreRoll)
			ctrl.currentPartACF = if ctrl.partARel
				then nextPivot * ctrl.partARel * CF.Angles(0, 0, breathe * 0.10 * intensity)
				else nil
			ctrl.currentPartBCF = if ctrl.partBRel
				then nextPivot * ctrl.partBRel * CF.new(0, (0.5 + 0.5 * breathe) * 0.08 * intensity, 0)
				else nil
		else
			local springY = math.abs(math.sin(nowSec * 11.0 + ctrl.seed)) * 0.12 * intensity
			local osc = math.sin(nowSec * 20.0 + ctrl.seed) * 0.09 * intensity
			nextPivot = ctrl.basePivot * CF.new(0, springY, 0) * CF.Angles(0, osc, osc * 0.6)
			ctrl.currentPartACF = if ctrl.partARel
				then nextPivot * ctrl.partARel * CF.Angles(0, 0, 0.20 * intensity)
				else nil
			ctrl.currentPartBCF = if ctrl.partBRel
				then nextPivot * ctrl.partBRel * CF.Angles(0, 0, -0.20 * intensity)
				else nil
		end
		ctrl.currentPivot = nextPivot
	end

	return {
		state = ctrl.state,
		pivotCF = ctrl.currentPivot,
		partACF = ctrl.currentPartACF,
		partBCF = ctrl.currentPartBCF,
		hiddenLocally = false,
		clonePivotCF = nil,
		cloneScale = 1.0,
		sparkleEmitCount = 0,
		hudBounceScale = 1.0,
		screamPitchMult = 1.0,
		cleanedUp = false,
	}
end

--- État 3 : Démarre le hold d'arrachage (`HoldDuration = 0.35 s`).
function WeedScreamAnimV2.BeginHold(ctrl: WeedControllerState, nowSec: number): ()
	WeedScreamAnimV2.RestoreExactBasePose(ctrl)
	ctrl.state = "Arrachage"
	ctrl.holdActive = true
	ctrl.holdStartSec = nowSec
	ctrl.hiddenByPull = false
end

--- État 3 : Fait vibrer et monter progressivement l'herbe pendant le hold `0.35 s`.
function WeedScreamAnimV2.StepHold(ctrl: WeedControllerState, nowSec: number): WeedPoseResult
	local CF = getCF()
	if not ctrl.holdActive then
		return {
			state = ctrl.state,
			pivotCF = ctrl.currentPivot,
			partACF = ctrl.currentPartACF,
			partBCF = ctrl.currentPartBCF,
			hiddenLocally = ctrl.hiddenByPull,
			clonePivotCF = nil,
			cloneScale = 1.0,
			sparkleEmitCount = 0,
			hudBounceScale = 1.0,
			screamPitchMult = 1.0,
			cleanedUp = ctrl.cleanedUp,
		}
	end

	local elapsed = math.max(0, nowSec - ctrl.holdStartSec)
	local u = math.clamp(elapsed / ctrl.holdDuration, 0, 1)
	-- Conforme 08_HerbesCriardes_6Etats.md : tassement initial <= 0.08 s puis traction <= 0.15 st,
	-- vibration horizontale <= 0.085 st, inclinaison <= 0.09 rad (confort tactile mobile 800x360)
	local pullLift: number
	if elapsed < 0.08 and ctrl.holdDuration >= 0.16 then
		local dipU = elapsed / 0.08
		pullLift = -0.05 * math.sin(dipU * math.pi)
	else
		local rampU = math.clamp(
			(elapsed - math.min(0.08, ctrl.holdDuration * 0.25))
				/ math.max(0.05, ctrl.holdDuration - math.min(0.08, ctrl.holdDuration * 0.25)),
			0,
			1
		)
		pullLift = math.min(WeedScreamAnimV2.HOLD_MAX_LIFT_STUDS, rampU * WeedScreamAnimV2.HOLD_MAX_LIFT_STUDS)
	end
	local vibFreq = 32 + 28 * u
	local vibAmp = math.min(WeedScreamAnimV2.HOLD_MAX_VIB_STUDS, 0.035 + 0.050 * u)
	local tx = math.clamp(
		math.sin(elapsed * vibFreq) * vibAmp,
		-WeedScreamAnimV2.HOLD_MAX_VIB_STUDS,
		WeedScreamAnimV2.HOLD_MAX_VIB_STUDS
	)
	local tz = math.clamp(
		math.cos(elapsed * vibFreq * 0.87) * vibAmp,
		-WeedScreamAnimV2.HOLD_MAX_VIB_STUDS,
		WeedScreamAnimV2.HOLD_MAX_VIB_STUDS
	)
	local tilt = math.clamp(
		math.sin(elapsed * vibFreq * 1.1) * (0.04 + 0.05 * u),
		-WeedScreamAnimV2.HOLD_MAX_TILT_RAD,
		WeedScreamAnimV2.HOLD_MAX_TILT_RAD
	)

	local holdCF = ctrl.basePivot * CF.new(tx, pullLift, tz) * CF.Angles(0, 0, tilt)
	ctrl.currentPivot = holdCF
	ctrl.currentPartACF = if ctrl.partARel then holdCF * ctrl.partARel * CF.Angles(0, 0, -0.35 * u) else nil
	ctrl.currentPartBCF = if ctrl.partBRel then holdCF * ctrl.partBRel * CF.Angles(0, 0, 0.35 * u) else nil

	return {
		state = "Arrachage",
		pivotCF = ctrl.currentPivot,
		partACF = ctrl.currentPartACF,
		partBCF = ctrl.currentPartBCF,
		hiddenLocally = false,
		clonePivotCF = nil,
		cloneScale = 1.0,
		sparkleEmitCount = 0,
		hudBounceScale = 1.0,
		screamPitchMult = 1.0,
		cleanedUp = false,
	}
end

--- Annule le hold (`PromptButtonHoldEnded`) et garantit la restauration EXACTE `0.0000 st`.
function WeedScreamAnimV2.CancelHold(ctrl: WeedControllerState): WeedPoseResult
	ctrl.holdActive = false
	if not ctrl.hiddenByPull then
		WeedScreamAnimV2.RestoreExactBasePose(ctrl)
	end
	ctrl.state = "Idle"
	return {
		state = "Idle",
		pivotCF = ctrl.currentPivot,
		partACF = ctrl.currentPartACF,
		partBCF = ctrl.currentPartBCF,
		hiddenLocally = ctrl.hiddenByPull,
		clonePivotCF = nil,
		cloneScale = 1.0,
		sparkleEmitCount = 0,
		hudBounceScale = 1.0,
		screamPitchMult = 1.0,
		cleanedUp = false,
	}
end

--- État 4 : Déclenche l'arrachage validé -> masquage local + clone en vrille `0.38 s`.
function WeedScreamAnimV2.CompleteHoldAndTriggerCri(ctrl: WeedControllerState, nowSec: number): ()
	ctrl.holdActive = false
	ctrl.hiddenByPull = true
	ctrl.state = "Cri"
	ctrl.ejectStartSec = nowSec
	ctrl.ejectElapsedSec = 0
	-- Restaure également la basePose sous-jacente pour que l'instance serveur masquée soit intacte
	WeedScreamAnimV2.RestoreExactBasePose(ctrl)
end

--- États 4, 5 & 6 : Avance l'éjection vrille (0.38 s), la récompense HUD et la disparition.
function WeedScreamAnimV2.StepEjection(
	ctrl: WeedControllerState,
	dtSec: number,
	quality: "Eleve" | "Leger",
	comboMultiplier: number?
): WeedPoseResult
	local CF = getCF()
	local flightDur = WeedScreamAnimV2.EJECT_FLIGHT_DURATION_SEC
	ctrl.ejectElapsedSec += math.max(0, dtSec)
	local u = math.clamp(ctrl.ejectElapsedSec / flightDur, 0, 1)

	local spinMult = 1.0
	local riseY = (u * (6.2 + 2.2 * spinMult)) + math.sin(u * math.pi) * 1.4
	local spinAngle = u * (13.0 * spinMult)
	local stretch = if u < 0.25
		then 1 + 0.32 * math.sin((u / 0.25) * math.pi)
		elseif u > 0.72 then math.max(0.12, 1 - ((u - 0.72) / 0.28) * 0.88)
		else 1.0

	local cloneCF = ctrl.basePivot
		* CF.new(0, riseY, 0)
		* CF.Angles(u * 2.2 * spinMult, spinAngle, math.sin(u * 9) * 0.35)

	local isCombo = (comboMultiplier or 1.0) > 1.0
	local baseParticles = if isCombo then 7 else 5
	local particleCount = if quality == "Leger"
		then math.max(1, math.floor(baseParticles * 0.48 + 0.5))
		else math.min(WeedScreamAnimV2.MAX_SPARKLE_PARTICLES, baseParticles)

	local pitchMult = WeedScreamAnimV2.RARITY_PITCH_MULTS[ctrl.rarity] or 1.00
	if isCombo then
		pitchMult = math.min(1.45, pitchMult + 0.06)
	end

	local hudBounce = 1.0
	if u >= 1 then
		-- Transition Cri -> Recompense -> Disparition complète
		if ctrl.ejectElapsedSec < (flightDur + 0.14) then
			ctrl.state = "Recompense"
			local rU = math.clamp((ctrl.ejectElapsedSec - flightDur) / 0.14, 0, 1)
			hudBounce = 1.0 + 0.26 * math.sin(rU * math.pi)
		else
			ctrl.state = "Disparition"
			ctrl.cleanedUp = true
			hudBounce = 1.0
		end
	else
		ctrl.state = "Cri"
	end

	return {
		state = ctrl.state,
		pivotCF = ctrl.currentPivot,
		partACF = ctrl.currentPartACF,
		partBCF = ctrl.currentPartBCF,
		hiddenLocally = ctrl.hiddenByPull,
		clonePivotCF = if ctrl.cleanedUp then nil else cloneCF,
		cloneScale = stretch,
		sparkleEmitCount = particleCount,
		hudBounceScale = math.min(WeedScreamAnimV2.MAX_HUD_BOUNCE_SCALE, hudBounce),
		screamPitchMult = pitchMult,
		cleanedUp = ctrl.cleanedUp,
	}
end

return WeedScreamAnimV2
