--!strict
--[[
	================================================================================
	LabSpecialMomentsV2.luau — Séquences TweenInfo, Moments Spéciaux & Budgets Niv. 4
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Ne modifie aucun fichier de production (`src/`).

	Rôle du module :
	  1. Modéliser en Luau pur les séquences `TweenInfo` / cascades client pour :
	       - Labo vue éclatée : micro-tremble 0.06 s + ouverture 0.32 s Back.Out
	         + 6 pilules ExplodedLabel_* anti-chevauchement + 0 ParticleEmitter.
	       - Greffe : 0.28 s + 0.07 s + 0.26 s + 0.28 s + 0.14 s + réassemblage
	         cascade (0.04 s d'écart) + triple anneau ADN 3D (+ reset si < 0.4 s).
	       - Naissance hybride : convergence spirale en cascade (0.46 s + 0.05 s
	         stagger) + triple anneau ADN or + éclats 3D.
	       - Boss Arrivée / Stomp : ZBossStomp + double ShockRing + vignette
	         (Transparency >= 0.76 en Élevé, >= 0.86 en Léger) + shake coupé en Léger.
	       - Orbes BrainCash & ⚙️ Organes : pop 0.14 s + arc >= 2.20 st + filtre
	         strict isOwner == true + pulse HUD unifié <= 1.26x.
	       - Coup de Jus / Survoltage (4.0 s) : enveloppe VFX sans flash plein écran.
	  2. Centraliser et valider les bornes Charte Juice Niveau 4 et les budgets
	     réseau 20 joueurs (<= 95 st, micro-batch 0.06 s, UnreliableRemoteEvent).
	================================================================================
]]

export type MathEnv = {
	CFrame: any?,
	Vector3: any?,
	TweenInfo: any?,
}

export type OrganSlot = "Base" | "Stem" | "Core" | "Limbs" | "Head" | "Hat"

export type Pill2D = {
	slot: string,
	x: number,
	y: number,
}

export type JuiceLimitsReport = {
	passed: boolean,
	violations: { string },
}

local LabSpecialMomentsV2 = {}

LabSpecialMomentsV2.ORGAN_SLOTS = { "Base", "Stem", "Core", "Limbs", "Head", "Hat" } :: { OrganSlot }

-- Offsets calibrés de la vue éclatée Labo (identiques à OrganViewportPreview.luau)
LabSpecialMomentsV2.EXPLODE_OFFSETS = {
	Base = { 0, -0.55, -0.35 },
	Stem = { -0.45, 0.05, -0.65 },
	Core = { 1.45, 0.45, 0 },
	Limbs = { 0.25, 0.25, 1.75 },
	Head = { -0.35, 1.20, 0 },
	Hat = { 0, 1.95, 0 },
} :: { [OrganSlot]: { number } }

-- Contrats ViewportFrame & Labo 3D
LabSpecialMomentsV2.VIEWPORT_PARTICLE_EMITTERS = 0
LabSpecialMomentsV2.EARLY_CLOSE_ABORT_SEC = 0.40

-- Timings exacts des séquences Labo
LabSpecialMomentsV2.EXPLODE_TIMINGS = {
	trembleTotalSec = 0.06,
	trembleStepSec = 0.02,
	trembleSteps = 3,
	openSec = 0.32,
	reassembleSec = 0.30,
	pillStaggerSec = 0.032,
	pillBounceSec = 0.20,
}

LabSpecialMomentsV2.GRAFT_TIMINGS = {
	explodeSec = 0.28,
	pullbackSec = 0.07,
	oldExitSec = 0.26,
	newEnterSec = 0.28,
	squashPopSec = 0.14,
	reassemblePieceSec = 0.30,
	reassembleStaggerSec = 0.04,
	dnaRingSec = 0.45,
}

LabSpecialMomentsV2.HYBRID_BIRTH_TIMINGS = {
	scatterMult = 1.65,
	spiralPieceSec = 0.46,
	staggerSec = 0.05,
	dnaGoldRingSec = 0.45,
	postBirthSettleSec = 0.32,
}

-- Bornes Charte Juice Niveau 4 & Budgets Réseau 20 joueurs
LabSpecialMomentsV2.JUICE_LIMITS_NIV4 = {
	allowGroundRingNormalShot = false,
	maxHudBadgePulseScale = 1.26,
	minBossVignetteTransparencyEleve = 0.76,
	minBossVignetteTransparencyLeger = 0.86,
	maxBossVignettePeakAlphaEleve = 0.24,
	maxBossVignettePeakAlphaLeger = 0.14,
	orbArcPopHeightStuds = 2.20,
	orbInitialPopSec = 0.14,
	juiceBoostDurationSec = 4.00,
	clientCullDistanceStuds = 90,
	networkProximityStuds = 95,
	microBatchIntervalSec = 0.06,
	remoteEventType = "UnreliableRemoteEvent",
	maxNetworkBytesPerSec = 2048,
	maxConcurrentVFXEleve = 120,
	maxConcurrentVFXLeger = 60,
	maxBillboardsEleve = 28,
	maxBillboardsLeger = 14,
}

local activeCFrameLib: any = nil
local activeVector3Lib: any = nil
local activeTweenInfoLib: any = nil

function LabSpecialMomentsV2.ConfigureEnv(env: MathEnv?): ()
	if env then
		activeCFrameLib = env.CFrame
		activeVector3Lib = env.Vector3
		activeTweenInfoLib = env.TweenInfo
	else
		activeCFrameLib = nil
		activeVector3Lib = nil
		activeTweenInfoLib = nil
	end
end

local function getCF(): any
	return activeCFrameLib or CFrame
end

local function getV3(): any
	return activeVector3Lib or Vector3
end

local function getTI(): any
	return activeTweenInfoLib or TweenInfo
end

-- Courbes d'easing déterministes pour simuler TweenInfo hors Studio
local function easeBackOut(t: number): number
	local s = 1.70158
	local u = math.clamp(t, 0, 1) - 1
	return 1 + (s + 1) * (u * u * u) + s * (u * u)
end

local function easeBackIn(t: number): number
	local s = 1.70158
	local u = math.clamp(t, 0, 1)
	return (s + 1) * (u * u * u) - s * (u * u)
end

local function easeQuadOut(t: number): number
	local u = math.clamp(t, 0, 1)
	return 1 - (1 - u) * (1 - u)
end

--- Retourne les descripteurs `TweenInfo` exacts pour le Labo 3D.
function LabSpecialMomentsV2.GetLabTweenInfos(): { [string]: any }
	local TI = getTI()
	return {
		ExplodeOpen = TI.new(0.32, "Back", "Out"),
		ExplodeReassemble = TI.new(0.30, "Back", "Out"),
		PillReveal = TI.new(0.20, "Back", "Out"),
		GraftExplode = TI.new(0.28, "Back", "Out"),
		GraftPullback = TI.new(0.07, "Quad", "Out"),
		GraftOldExit = TI.new(0.26, "Back", "In"),
		GraftNewEnter = TI.new(0.28, "Back", "Out"),
		GraftSquashPop = TI.new(0.14, "Quad", "Out"),
		GraftReassemble = TI.new(0.30, "Back", "Out"),
		HybridSpiral = TI.new(0.46, "Back", "Out"),
		DnaRingFlash = TI.new(0.45, "Quad", "Out"),
	}
end

--- 1) Labo Vue Éclatée : micro-tremble 0.06 s -> ouverture 0.32 s Back.Out (0 ParticleEmitter).
function LabSpecialMomentsV2.EvaluateExplodedView(
	slot: OrganSlot,
	baseCF: any,
	elapsedSec: number
): {
	organCF: any,
	particleEmittersUsed: number,
	meshParts3D: number,
	phase: string,
}
	local CF = getCF()
	local tTremble = LabSpecialMomentsV2.EXPLODE_TIMINGS.trembleTotalSec
	local tOpen = LabSpecialMomentsV2.EXPLODE_TIMINGS.openSec
	local offArr = LabSpecialMomentsV2.EXPLODE_OFFSETS[slot] or { 0, 0, 0 }

	if elapsedSec < tTremble then
		local stepIdx = math.min(3, math.floor(elapsedSec / 0.02) + 1)
		local sign = if stepIdx % 2 == 1 then 1 else -1
		local jitter = CF.new(sign * 0.055, -0.0275, 0)
		return {
			organCF = baseCF * jitter,
			particleEmittersUsed = 0,
			meshParts3D = 0,
			phase = "TrembleAnticipation",
		}
	end

	local openU = math.clamp((elapsedSec - tTremble) / tOpen, 0, 1)
	local k = easeBackOut(openU)
	local offsetCF = CF.new(offArr[1] * k, offArr[2] * k, offArr[3] * k)
	return {
		organCF = baseCF * offsetCF,
		particleEmittersUsed = 0, -- Strictement 0 ParticleEmitter dans ViewportFrame
		meshParts3D = 6,
		phase = if openU >= 1 then "Exploded" else "Exploding",
	}
end

--- Passe anti-chevauchement des 6 pilules `ExplodedLabel_*` (identique à OrganViewportPreview.luau).
function LabSpecialMomentsV2.ResolvePillCollisions2D(pills: { Pill2D }): { Pill2D }
	local out: { Pill2D } = {}
	for _, p in ipairs(pills) do
		table.insert(out, {
			slot = p.slot,
			x = math.clamp(p.x, 0.12, 0.88),
			y = math.clamp(p.y, 0.08, 0.92),
		})
	end

	table.sort(out, function(a: Pill2D, b: Pill2D): boolean
		if math.abs(a.y - b.y) > 0.002 then
			return a.y < b.y
		end
		return a.slot < b.slot
	end)

	for _ = 1, 3 do
		for i = 1, #out - 1 do
			for j = i + 1, #out do
				local a = out[i]
				local b = out[j]
				local dx = b.x - a.x
				local dy = b.y - a.y
				if math.abs(dx) < 0.20 and math.abs(dy) < 0.068 then
					local pushY = (0.068 - math.abs(dy)) * 0.55 + 0.003
					if dy >= 0 then
						a.y -= pushY
						b.y += pushY
					else
						a.y += pushY
						b.y -= pushY
					end
					if math.abs(dx) < 0.12 then
						local pushX = (0.12 - math.abs(dx)) * 0.30
						if dx >= 0 then
							a.x -= pushX
							b.x += pushX
						else
							a.x += pushX
							b.x -= pushX
						end
					end
					a.x = math.clamp(a.x, 0.12, 0.88)
					a.y = math.clamp(a.y, 0.08, 0.92)
					b.x = math.clamp(b.x, 0.12, 0.88)
					b.y = math.clamp(b.y, 0.08, 0.92)
				end
			end
		end
	end

	return out
end

--- 2) Greffe (0.28 + 0.07 + 0.26 + 0.28 + 0.14 + cascade 0.04 s) + reset strict si fermeture < 0.4 s.
function LabSpecialMomentsV2.EvaluateGraftSequence(
	slot: OrganSlot,
	slotIndex: number, -- 1..6
	changedSlot: OrganSlot,
	baseCF: any,
	elapsedSec: number,
	abortedEarly: boolean?
): {
	organCF: any,
	phase: string,
	dnaRingsActive: number,
	particleEmittersUsed: number,
	resetClean: boolean,
}
	local CF = getCF()
	if abortedEarly == true then
		-- Fermeture prématurée (< 0.4 s) : nettoyage Trove immédiat et retour exact à baseCF
		return {
			organCF = baseCF,
			phase = "AbortedReset",
			dnaRingsActive = 0,
			particleEmittersUsed = 0,
			resetClean = true,
		}
	end

	local T = LabSpecialMomentsV2.GRAFT_TIMINGS
	local offArr = LabSpecialMomentsV2.EXPLODE_OFFSETS[slot] or { 0, 0, 0 }
	local explodedCF = baseCF * CF.new(offArr[1], offArr[2], offArr[3])

	local t1 = T.explodeSec -- 0.28
	local t2 = t1 + T.pullbackSec -- 0.35
	local t3 = t2 + T.oldExitSec -- 0.61
	local t4 = t3 + T.newEnterSec -- 0.89
	local t5 = t4 + T.squashPopSec -- 1.03
	local stagger = (slotIndex - 1) * T.reassembleStaggerSec
	local t6End = t5 + (#LabSpecialMomentsV2.ORGAN_SLOTS - 1) * T.reassembleStaggerSec + T.reassemblePieceSec

	if elapsedSec < t1 then
		local k = easeBackOut(elapsedSec / T.explodeSec)
		return {
			organCF = baseCF * CF.new(offArr[1] * k, offArr[2] * k, offArr[3] * k),
			phase = "1_Explode",
			dnaRingsActive = 0,
			particleEmittersUsed = 0,
			resetClean = false,
		}
	elseif elapsedSec < t2 then
		if slot == changedSlot then
			local k = easeQuadOut((elapsedSec - t1) / T.pullbackSec)
			return {
				organCF = explodedCF * CF.new(0, -0.15 * k, -0.35 * k),
				phase = "2_Pullback",
				dnaRingsActive = 0,
				particleEmittersUsed = 0,
				resetClean = false,
			}
		end
		return {
			organCF = explodedCF,
			phase = "2_Pullback",
			dnaRingsActive = 0,
			particleEmittersUsed = 0,
			resetClean = false,
		}
	elseif elapsedSec < t3 then
		if slot == changedSlot then
			local k = easeBackIn((elapsedSec - t2) / T.oldExitSec)
			return {
				organCF = explodedCF
					* CF.new(0, 1.25 * k, 3.2 * k)
					* CF.Angles(math.rad(16 * k), math.rad(135 * k), math.rad(32 * k)),
				phase = "3_OldOrganExit",
				dnaRingsActive = 1,
				particleEmittersUsed = 0,
				resetClean = false,
			}
		end
		return {
			organCF = explodedCF,
			phase = "3_OldOrganExit",
			dnaRingsActive = 1,
			particleEmittersUsed = 0,
			resetClean = false,
		}
	elseif elapsedSec < t4 then
		if slot == changedSlot then
			local k = 1 - easeBackOut((elapsedSec - t3) / T.newEnterSec)
			return {
				organCF = explodedCF
					* CF.new(0, 1.25 * k, -3.2 * k)
					* CF.Angles(math.rad(-14 * k), math.rad(-110 * k), math.rad(-26 * k)),
				phase = "4_NewOrganEnter",
				dnaRingsActive = 1,
				particleEmittersUsed = 0,
				resetClean = false,
			}
		end
		return {
			organCF = explodedCF,
			phase = "4_NewOrganEnter",
			dnaRingsActive = 1,
			particleEmittersUsed = 0,
			resetClean = false,
		}
	elseif elapsedSec < t5 then
		return {
			organCF = explodedCF,
			phase = "5_SquashPop",
			dnaRingsActive = 1,
			particleEmittersUsed = 0,
			resetClean = false,
		}
	elseif elapsedSec < t6End then
		local localT = math.max(0, elapsedSec - t5 - stagger)
		local k = easeBackOut(math.clamp(localT / T.reassemblePieceSec, 0, 1))
		local inv = 1 - k
		return {
			organCF = baseCF * CF.new(offArr[1] * inv, offArr[2] * inv, offArr[3] * inv),
			phase = "6_CascadeReassemble",
			dnaRingsActive = 3, -- Triple anneau ADN 3D
			particleEmittersUsed = 0,
			resetClean = false,
		}
	end

	return {
		organCF = baseCF,
		phase = "Complete",
		dnaRingsActive = 0,
		particleEmittersUsed = 0,
		resetClean = true,
	}
end

--- 3) Naissance hybride : convergence spirale en cascade (0.46 s + 0.05 s stagger) + triple anneau ADN or.
function LabSpecialMomentsV2.EvaluateHybridBirth(
	slot: OrganSlot,
	slotIndex: number, -- 1..6
	baseCF: any,
	elapsedSec: number
): {
	organCF: any,
	dnaGoldRings: number,
	burstShards3D: number,
	particleEmittersUsed: number,
	completed: boolean,
}
	local CF = getCF()
	local V3 = getV3()
	local T = LabSpecialMomentsV2.HYBRID_BIRTH_TIMINGS
	local rawOff = LabSpecialMomentsV2.EXPLODE_OFFSETS[slot] or { 0, 0, 0 }
	local scatterV = if slot == "Stem"
		then V3.new(-1.35, 0.75, -1.2)
		else V3.new(rawOff[1] * T.scatterMult, rawOff[2] * T.scatterMult, rawOff[3] * T.scatterMult)

	local stagger = (slotIndex - 1) * T.staggerSec
	local localT = math.max(0, elapsedSec - stagger)
	local u = math.clamp(localT / T.spiralPieceSec, 0, 1)
	local prog = easeBackOut(u)
	local invT = 1 - prog

	local rotSign = if slotIndex % 2 == 0 then 1 else -1
	local yawSpin = rotSign * math.rad(115) * invT
	local rotatedOff = CF.Angles(0, yawSpin, 0):VectorToWorldSpace(scatterV * invT)
	local tiltCF = CF.Angles(math.rad(12 * rotSign * invT), yawSpin * 0.55, math.rad(-12 * rotSign * invT))

	local totalPieceFinish = (#LabSpecialMomentsV2.ORGAN_SLOTS - 1) * T.staggerSec + T.spiralPieceSec
	local inBurst = elapsedSec >= totalPieceFinish and elapsedSec < (totalPieceFinish + T.postBirthSettleSec)
	local finished = elapsedSec >= (totalPieceFinish + T.postBirthSettleSec)

	return {
		organCF = if finished then baseCF else (baseCF + rotatedOff) * tiltCF,
		dnaGoldRings = if inBurst then 3 else 0,
		burstShards3D = if inBurst then 10 else 0,
		particleEmittersUsed = 0,
		completed = finished,
	}
end

--- 4) Boss Arrivée / Stomp : garantit Vignette >= 0.76 (Élevé) / >= 0.86 (Léger) & 0 shake en Léger.
function LabSpecialMomentsV2.EvaluateBossStompMoment(
	quality: "Eleve" | "Leger",
	elapsedSec: number
): {
	clipName: string,
	shockRingsCount: number,
	vignetteTransparency: number,
	cameraShakeOffset: number,
	stunDurationSec: number,
}
	local L = LabSpecialMomentsV2.JUICE_LIMITS_NIV4
	local peakAlpha = if quality == "Leger" then L.maxBossVignettePeakAlphaLeger else L.maxBossVignettePeakAlphaEleve
	local vignetteDuration = 0.18
	local activeAlpha = 0
	if elapsedSec >= 0 and elapsedSec < vignetteDuration then
		local u = elapsedSec / vignetteDuration
		activeAlpha = peakAlpha * math.sin(u * math.pi)
	end
	local vignetteTransparency = math.clamp(1 - activeAlpha, 0, 1)
	local shake = if quality == "Leger" then 0 else (if elapsedSec < 0.22 then 0.40 * (1 - elapsedSec / 0.22) else 0)

	return {
		clipName = "ZBossStomp",
		shockRingsCount = 2,
		vignetteTransparency = vignetteTransparency,
		cameraShakeOffset = shake,
		stunDurationSec = 2.0,
	}
end

--- 5) Orbes (BrainCash & ⚙️ Organes) : arc 2.20 st, filtre strict isOwner, pulse HUD <= 1.26x.
function LabSpecialMomentsV2.EvaluateOrbFlightAndHudPulse(
	startPos: any,
	targetPos: any,
	uFlight: number,
	isOwner: boolean,
	arrivalElapsedSec: number?
): {
	orbPos: any,
	stretchY: number,
	hudPulseScale: number,
	shouldTriggerHudPulse: boolean,
}
	local V3 = getV3()
	local L = LabSpecialMomentsV2.JUICE_LIMITS_NIV4
	local u = math.clamp(uFlight, 0, 1)
	local eased = u * u * (2.2 - 1.2 * u)
	local bell = math.sin(u * math.pi)
	local popImpulse = if u < 0.24 then math.sin((u / 0.24) * math.pi) * (L.orbArcPopHeightStuds * 0.45) else 0
	local pos = startPos:Lerp(targetPos, eased) + V3.new(0, bell * L.orbArcPopHeightStuds + popImpulse, 0)
	local stretchY = if u < 0.24 then 1 + 0.38 * math.sin((u / 0.24) * math.pi) else 1

	local shouldPulse = isOwner and (u >= 1)
	local pulseScale = 1.0
	if shouldPulse then
		local tArr = math.max(0, arrivalElapsedSec or 0)
		if tArr < 0.22 then
			local pU = tArr / 0.22
			pulseScale = 1.0 + 0.26 * math.sin(pU * math.pi)
		end
	end
	pulseScale = math.min(L.maxHudBadgePulseScale, pulseScale)

	return {
		orbPos = pos,
		stretchY = stretchY,
		hudPulseScale = pulseScale,
		shouldTriggerHudPulse = shouldPulse,
	}
end

--- 6) Valide l'ensemble des bornes Charte Juice Niveau 4 et budgets réseau 20 joueurs.
function LabSpecialMomentsV2.ValidateJuiceNiv4Limits(
	candidate: {
		allowGroundRingNormalShot: boolean,
		hudBadgePulseScale: number,
		bossVignettePeakAlpha: number,
		cullDistanceStuds: number,
		networkProximityStuds: number,
		microBatchIntervalSec: number,
		remoteEventType: string,
		maxConcurrentVFX: number,
		maxFloatingBillboards: number,
		viewportParticleEmitters: number?,
	},
	quality: "Eleve" | "Leger"
): JuiceLimitsReport
	local L = LabSpecialMomentsV2.JUICE_LIMITS_NIV4
	local violations: { string } = {}

	if candidate.allowGroundRingNormalShot ~= false then
		table.insert(violations, "allowGroundRingNormalShot doit etre false sur tir normal")
	end
	if candidate.hudBadgePulseScale > L.maxHudBadgePulseScale + 1e-6 then
		table.insert(violations, "hudBadgePulseScale depasse 1.26x")
	end
	local vignetteTransparency = 1 - candidate.bossVignettePeakAlpha
	local minTrans = if quality == "Leger"
		then L.minBossVignetteTransparencyLeger
		else L.minBossVignetteTransparencyEleve
	if vignetteTransparency < minTrans - 1e-6 then
		table.insert(violations, "vignetteTransparency sous la borne Charte Niv. 4")
	end
	if candidate.cullDistanceStuds > L.networkProximityStuds then
		table.insert(violations, "cullDistanceStuds depasse 95 st")
	end
	if candidate.networkProximityStuds > L.networkProximityStuds then
		table.insert(violations, "networkProximityStuds depasse 95 st")
	end
	if candidate.microBatchIntervalSec < L.microBatchIntervalSec - 1e-6 then
		table.insert(violations, "microBatchIntervalSec inferieur a 0.06 s")
	end
	if candidate.remoteEventType ~= L.remoteEventType then
		table.insert(violations, "Canal visuel doit etre UnreliableRemoteEvent")
	end
	local maxVFX = if quality == "Leger" then L.maxConcurrentVFXLeger else L.maxConcurrentVFXEleve
	if candidate.maxConcurrentVFX > maxVFX then
		table.insert(violations, "maxConcurrentVFX depasse le budget mobile")
	end
	local maxBB = if quality == "Leger" then L.maxBillboardsLeger else L.maxBillboardsEleve
	if candidate.maxFloatingBillboards > maxBB then
		table.insert(violations, "maxFloatingBillboards depasse le budget mobile")
	end
	if (candidate.viewportParticleEmitters or 0) > 0 then
		table.insert(violations, "ViewportFrame doit contenir 0 ParticleEmitter")
	end

	return {
		passed = #violations == 0,
		violations = violations,
	}
end

return LabSpecialMomentsV2
