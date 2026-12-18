--!strict
--[[
	================================================================================
	PlantAnimProfilesV2.luau — Profils & Enveloppes Motor6D.C0 des 6 Plantes Pilotes
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Ne modifie aucun fichier de production (`src/`).

	Rôle du module :
	  1. Définir les profils de personnalité et enveloppes `Motor6D.C0` pour les
	     6 plantes pilotes de la refonte animations :
	       - RafflesiaToxique  (lourde, souffle & bio-canons toxiques)
	       - PimentTurbo       (nerveuse, casque racing, micro-vibrations)
	       - BambouSniper      (calme, visée chirurgicale, recul sec Muzzle_R)
	       - DioneeCroqueuse   (prédatrice, morsure 4.5 s en arc C, crête punk)
	       - MaisPopcorn       (showbiz cinéma, lunettes 3D verrouillées, akimbo)
	       - LotusCristal      (sereine, lévitation fluide, ouverture radiale)
	  2. Appliquer le contrat `LOCKED_HEAD_SPECIES` :
	       - Verrouillage strict et non négociable pour `MaisPopcorn` (lunettes 3D
	         indissociables du `Core`, `Joint_Head = CFrame.identity`).
	       - Verrouillage par défaut pour toutes les plantes, avec option de
	         déverrouillage ciblé documentée (`TARGETED_UNLOCK_HEAD_SPECIES`)
	         pour `RafflesiaToxique`, `LotusCristal` et `DioneeCroqueuse` (uniquement
	         sur plante pure où `organs.Core == organs.Head`).
	  3. Résoudre la priorité hybride officielle : `Limbs` armés > `Core` +
	     report de `35 %` sur `Stem` (`HYBRID_STEM_CARRYOVER = 0.35`), tout en
	     alignant `MaisPopcorn` (`isArmedLimbs = true`, `burstCount = 1`,
	     alternance `Muzzle_L`/`Muzzle_R`) et `RafflesiaToxique` (`isArmedLimbs
	     = false`, `Muzzle_Core` en `Shoot` + `specialSockets` en `Special`).
	  4. Garantir le suivi retardé du `Hat` (`0.035 s` de déphasage), le retour
	     strict à `CFrame.identity` en fin d'action (`recDur = 0.34 s`), et
	     ZÉRO appel à `ScaleTo` sur les rigs `Motor6D`.
	================================================================================
]]

export type MathEnv = {
	CFrame: any?,
	Vector3: any?,
	TweenInfo: any?,
}

export type OrganSlot = "Base" | "Stem" | "Limbs" | "Core" | "Head" | "Hat"

export type PilotSpeciesProfile = {
	speciesId: string,
	archetype: string,
	style: string,
	sockets: { string },
	burstCount: number,
	burstDelay: number,
	arcDuration: number,
	projectileKind: string,
	isArmedLimbs: boolean,
	hasCoreFallbackMuzzle: boolean,
	attachTarget: "Core" | "Limbs" | "Head",
	specialSockets: { string }?,
	muzzleOffset: { number },
	-- Paramètres cinétiques de personnalité
	idleFreqHz: number,
	idleSwayRad: number,
	idleBobStuds: number,
	idleTiltPitchRad: number,
	anticipationScale: number, -- 1.00 = 0.055 s, 1.35 = 0.07425 s
	squashWeight: number,
	recoilWeight: number,
	leanForwardRad: number,
	hatLagSec: number,
	hatTiltScale: number,
	biteCooldownSec: number?,
	stunEveryNthShot: number?,
	-- Contrat tête/lunettes
	headLockMandatory: boolean,
	headUnlockCandidate: boolean,
	maxSafeHeadDriftDeg: number,
	-- Références GW1/GW2/BfN transposées (zéro copie)
	gwPrinciples: { string },
}

export type HybridResolution = {
	bodySpecies: string,
	limbsSpecies: string,
	sourceSlot: "Limbs" | "Core",
	sourceSpecies: string,
	hasArmedHybridLimbs: boolean,
	isLimbsArmed: boolean,
	stemCarryoverAlpha: number,
	sockets: { string },
	lockHeadToCore: boolean,
	headUnlockReason: string,
}

local PlantAnimProfilesV2 = {}

PlantAnimProfilesV2.ORGAN_SLOTS = { "Base", "Stem", "Limbs", "Core", "Head", "Hat" } :: { OrganSlot }
PlantAnimProfilesV2.PILOT_SPECIES = {
	"RafflesiaToxique",
	"PimentTurbo",
	"BambouSniper",
	"DioneeCroqueuse",
	"MaisPopcorn",
	"LotusCristal",
} :: { string }

-- Constantes verrouillées de la Charte Juice Niveau 4
PlantAnimProfilesV2.BASE_ANTICIPATION_SEC = 0.055
PlantAnimProfilesV2.HEAVY_ANTICIPATION_MULT = 1.35
PlantAnimProfilesV2.RECOIL_DURATION_SEC = 0.34
PlantAnimProfilesV2.HAT_LAG_DELAY_SEC = 0.035
PlantAnimProfilesV2.CROSSFADE_SEC = 0.12
PlantAnimProfilesV2.HYBRID_STEM_CARRYOVER = 0.35

-- Contrat LOCKED_HEAD_SPECIES : toutes verrouillées par défaut pour compatibilité hybride maximale
PlantAnimProfilesV2.LOCKED_HEAD_SPECIES = {
	RafflesiaToxique = true,
	PimentTurbo = true,
	BambouSniper = true,
	DioneeCroqueuse = true,
	MaisPopcorn = true,
	LotusCristal = true,
} :: { [string]: boolean }

-- Verrouillage non négociable (lunettes 3D / visages solidaires du Core)
PlantAnimProfilesV2.NON_NEGOTIABLE_LOCKED_HEAD = {
	MaisPopcorn = true,
	PimentTurbo = true,
	BambouSniper = true,
} :: { [string]: boolean }

-- Espèces candidates au déverrouillage ciblé sur plante pure uniquement (si validé visuellement 0 drift)
PlantAnimProfilesV2.TARGETED_UNLOCK_HEAD_SPECIES = {
	RafflesiaToxique = true,
	DioneeCroqueuse = true,
	LotusCristal = true,
} :: { [string]: boolean }

-- Environnement mathématique injectable (Roblox natif par défaut, shim déterministe sous Lune)
local activeCFrameLib: any = nil

function PlantAnimProfilesV2.ConfigureEnv(env: MathEnv?): ()
	if env and env.CFrame then
		activeCFrameLib = env.CFrame
	else
		activeCFrameLib = nil
	end
end

local function getCF(): any
	return activeCFrameLib or CFrame
end

local function smoothstep(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

-- Profils détaillés des 6 plantes pilotes (corrigés sur `isArmedLimbs` pour MaisPopcorn & RafflesiaToxique)
PlantAnimProfilesV2.PROFILES = {
	RafflesiaToxique = {
		speciesId = "RafflesiaToxique",
		archetype = "Shooter",
		style = "toxic_breath",
		-- Souffle central depuis la gueule en tir normal (isArmedLimbs = false),
		-- bio-canons Limbs Muzzle_L/Muzzle_R reserves comme soupapes sur Special
		sockets = { "Muzzle_Core" },
		specialSockets = { "Muzzle_L", "Muzzle_R", "Muzzle_Core" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "AcidGlob",
		isArmedLimbs = false,
		hasCoreFallbackMuzzle = true,
		attachTarget = "Core",
		muzzleOffset = { 0.85, 0.15, 0 },
		idleFreqHz = 0.52,
		idleSwayRad = 0.055,
		idleBobStuds = 0.032,
		idleTiltPitchRad = 0.045,
		anticipationScale = 1.35, -- 0.07425 s (lourdeur charnue)
		squashWeight = 1.15,
		recoilWeight = 1.08,
		leanForwardRad = 0.19,
		hatLagSec = 0.035,
		hatTiltScale = 1.15,
		headLockMandatory = false,
		headUnlockCandidate = true,
		maxSafeHeadDriftDeg = 4.5,
		gwPrinciples = { "bfn-37-snapdragon", "bfn-38-counterweight", "bfn-46-dreadroot", "bfn-51-heavy-stance" },
	},
	PimentTurbo = {
		speciesId = "PimentTurbo",
		archetype = "Aura",
		style = "shooter_single",
		sockets = { "Muzzle_Core" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		hasCoreFallbackMuzzle = true,
		attachTarget = "Core",
		muzzleOffset = { 0.75, 0.12, 0 },
		idleFreqHz = 1.45,
		idleSwayRad = 0.075,
		idleBobStuds = 0.045,
		idleTiltPitchRad = 0.11, -- Posture aérodynamique penchée vers +X
		anticipationScale = 1.00, -- 0.055 s nerveux
		squashWeight = 1.05,
		recoilWeight = 1.12,
		leanForwardRad = 0.24,
		hatLagSec = 0.035,
		hatTiltScale = 1.25,
		headLockMandatory = true,
		headUnlockCandidate = false,
		maxSafeHeadDriftDeg = 0,
		gwPrinciples = { "gw2-17-spin", "gw2-19-citron-ball", "gw2-21-trail-dash", "bfn-40-low-ninja-dash" },
	},
	BambouSniper = {
		speciesId = "BambouSniper",
		archetype = "Shooter",
		style = "sniper_pierce",
		sockets = { "Muzzle_R" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "DeagleBullet",
		isArmedLimbs = true,
		hasCoreFallbackMuzzle = false,
		attachTarget = "Limbs",
		muzzleOffset = { 0.83, 0.04, 0.11 },
		idleFreqHz = 0.42,
		idleSwayRad = 0.028, -- Posture zen très maîtrisée
		idleBobStuds = 0.018,
		idleTiltPitchRad = 0.035,
		anticipationScale = 1.00, -- 0.055 s verrouillage visée
		squashWeight = 0.78,
		recoilWeight = 1.18, -- Recul sec du canon Muzzle_R
		leanForwardRad = 0.08,
		hatLagSec = 0.035,
		hatTiltScale = 0.90,
		headLockMandatory = true,
		headUnlockCandidate = false,
		maxSafeHeadDriftDeg = 0,
		gwPrinciples = { "gw1-03-asym-limbs", "gw2-26-cannon-counterbalance", "bfn-42-straw-hat-focus" },
	},
	DioneeCroqueuse = {
		speciesId = "DioneeCroqueuse",
		archetype = "Melee",
		style = "melee_bite",
		sockets = { "Muzzle_Core" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		hasCoreFallbackMuzzle = true,
		attachTarget = "Core",
		muzzleOffset = { 0.95, 0.14, 0 },
		idleFreqHz = 0.88,
		idleSwayRad = 0.068,
		idleBobStuds = 0.038,
		idleTiltPitchRad = 0.08,
		anticipationScale = 1.35, -- 0.07425 s repli en C avant claquement mâchoire
		squashWeight = 1.20,
		recoilWeight = 1.16,
		leanForwardRad = 0.32, -- Morsure 4.5 s fouettée vers +X
		hatLagSec = 0.035,
		hatTiltScale = 1.30,
		biteCooldownSec = 4.5,
		headLockMandatory = false,
		headUnlockCandidate = true,
		maxSafeHeadDriftDeg = 6.0,
		gwPrinciples = { "gw1-07-bite-lunge", "gw1-09-c-curve", "gw2-18-wide-jaw", "gw1-03-punk-crest-lag" },
	},
	MaisPopcorn = {
		speciesId = "MaisPopcorn",
		archetype = "Shooter",
		style = "popcorn_stun",
		-- Correction PlantAssembler.luau (l.250/562) : alternance G/D 1 projectile par tir (0 hausse DPS)
		sockets = { "Muzzle_L", "Muzzle_R" },
		specialSockets = { "Muzzle_L", "Muzzle_R", "Muzzle_Core" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = true,
		hasCoreFallbackMuzzle = true,
		attachTarget = "Limbs",
		muzzleOffset = { 0.75, 0.14, 0 },
		idleFreqHz = 1.12,
		idleSwayRad = 0.062,
		idleBobStuds = 0.042, -- Rebonds rythmiques « pop-pop »
		idleTiltPitchRad = 0.095,
		anticipationScale = 1.00, -- 0.055 s
		squashWeight = 1.05,
		recoilWeight = 1.04,
		leanForwardRad = 0.14,
		hatLagSec = 0.035,
		hatTiltScale = 1.10,
		stunEveryNthShot = 4,
		headLockMandatory = true, -- Lunettes 3D strictement verrouillées sur Core
		headUnlockCandidate = false,
		maxSafeHeadDriftDeg = 0,
		gwPrinciples = { "gw1-02-line-of-action", "gw2-20-glasses-readability", "gw2-29-booth-hat", "bfn-34-showbiz" },
	},
	LotusCristal = {
		speciesId = "LotusCristal",
		archetype = "Support",
		style = "gel_zone_shooter",
		sockets = { "Muzzle_Core", "Orb_Top" },
		burstCount = 1,
		burstDelay = 0,
		arcDuration = 0,
		projectileKind = "Pea",
		isArmedLimbs = false,
		hasCoreFallbackMuzzle = true,
		attachTarget = "Core",
		muzzleOffset = { 0.75, 0.10, 0 },
		idleFreqHz = 0.48,
		idleSwayRad = 0.050,
		idleBobStuds = 0.052, -- Lévitation douce & fluide
		idleTiltPitchRad = 0.030,
		anticipationScale = 1.00,
		squashWeight = 0.85,
		recoilWeight = 0.82,
		leanForwardRad = 0.10,
		hatLagSec = 0.035,
		hatTiltScale = 1.05,
		headLockMandatory = false,
		headUnlockCandidate = true,
		maxSafeHeadDriftDeg = 5.0,
		gwPrinciples = { "gw1-04-cute-bounce", "gw1-05-radial-open", "gw2-22-s-curve-float", "bfn-47-gem-tilt" },
	},
} :: { [string]: PilotSpeciesProfile }

--- Retourne le profil de personnalité d'une espèce pilote (repli propre sur RafflesiaToxique si inconnue).
function PlantAnimProfilesV2.GetProfile(speciesId: string): PilotSpeciesProfile
	local prof = PlantAnimProfilesV2.PROFILES[speciesId]
	if prof then
		return prof
	end
	return PlantAnimProfilesV2.PROFILES.RafflesiaToxique
end

--- Résout le verrouillage `LOCKED_HEAD_SPECIES` pour une plante pure ou hybride.
--- Garantit que `MaisPopcorn` (lunettes 3D) et tout hybride hétérogène restent verrouillés.
function PlantAnimProfilesV2.ResolveHeadLock(
	speciesId: string,
	organs: { [string]: string }?,
	allowTargetedUnlock: boolean?
): (boolean, string)
	local coreSp = if organs and type(organs.Core) == "string" and organs.Core ~= "" then organs.Core else speciesId
	local headSp = if organs and type(organs.Head) == "string" and organs.Head ~= "" then organs.Head else speciesId

	-- Règle 1 : si Core != Head (hybride), on garde Head verrouillé sur Core pour éviter tout glissement
	if coreSp ~= headSp then
		return true, "Hybride_CoreDiffHead_Verrouille"
	end

	-- Règle 2 : verrouillage non négociable (ex. MaisPopcorn lunettes 3D)
	if PlantAnimProfilesV2.NON_NEGOTIABLE_LOCKED_HEAD[headSp] then
		return true, "Verrou_Obligatoire_LunettesOuVisage"
	end

	-- Règle 3 : déverrouillage ciblé uniquement si explicitement activé sur plante pure candidate
	if allowTargetedUnlock == true and PlantAnimProfilesV2.TARGETED_UNLOCK_HEAD_SPECIES[headSp] then
		return false, "Deverrouillage_Cible_PlantePure_Valide"
	end

	-- Par défaut : verrouillage conservateur aligné sur PlantAnimationClips.LOCKED_HEAD_SPECIES
	return PlantAnimProfilesV2.LOCKED_HEAD_SPECIES[headSp] == true, "Defaut_LOCKED_HEAD_SPECIES"
end

--- Résout la priorité hybride `Limbs armés > Core` + 35 % d'élan sur `Stem`.
function PlantAnimProfilesV2.ResolveHybridFireAndRig(
	plantId: string,
	rawOrgans: { [string]: string }?,
	allowTargetedUnlock: boolean?
): HybridResolution
	local coreSp = if rawOrgans
			and type(rawOrgans.Core) == "string"
			and rawOrgans.Core ~= ""
		then rawOrgans.Core
		else plantId
	local limbsSp = if rawOrgans
			and type(rawOrgans.Limbs) == "string"
			and rawOrgans.Limbs ~= ""
		then rawOrgans.Limbs
		else plantId
	local headSp = if rawOrgans
			and type(rawOrgans.Head) == "string"
			and rawOrgans.Head ~= ""
		then rawOrgans.Head
		else plantId

	local limbsProf = PlantAnimProfilesV2.PROFILES[limbsSp]
	local coreProf = PlantAnimProfilesV2.PROFILES[coreSp]
	local isLimbsArmed = if limbsProf then limbsProf.isArmedLimbs else false
	local hasArmedHybridLimbs = isLimbsArmed and (limbsSp ~= coreSp)

	local sourceSlot: "Limbs" | "Core" = if isLimbsArmed then "Limbs" else "Core"
	local sourceSpecies = if isLimbsArmed then limbsSp else coreSp
	local chosenProf = if isLimbsArmed then limbsProf else (coreProf or PlantAnimProfilesV2.GetProfile(plantId))

	local lockHead, reason = PlantAnimProfilesV2.ResolveHeadLock(plantId, {
		Core = coreSp,
		Head = headSp,
	}, allowTargetedUnlock)

	return {
		bodySpecies = coreSp,
		limbsSpecies = limbsSp,
		sourceSlot = sourceSlot,
		sourceSpecies = sourceSpecies,
		hasArmedHybridLimbs = hasArmedHybridLimbs,
		isLimbsArmed = isLimbsArmed,
		stemCarryoverAlpha = if hasArmedHybridLimbs then PlantAnimProfilesV2.HYBRID_STEM_CARRYOVER else 0,
		sockets = table.clone(chosenProf.sockets),
		lockHeadToCore = lockHead,
		headUnlockReason = reason,
	}
end

--- Calcule la pose d'Idle vivante (asymétrie, respiration, zéro statue) pour un organe.
function PlantAnimProfilesV2.SampleIdlePose(
	speciesId: string,
	slot: OrganSlot,
	timeSec: number,
	seedPhase: number?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end

	local prof = PlantAnimProfilesV2.GetProfile(speciesId)
	local omega = 2 * math.pi * prof.idleFreqHz
	local phase = timeSec * omega + (seedPhase or 0)
	local s = math.sin(phase)
	local c = math.cos(phase)
	local s2 = math.sin(phase * 2)

	if slot == "Base" then
		-- Base ancrée au sol : micro-compression verticale opposée à la respiration
		local py = -math.abs(s) * (prof.idleBobStuds * 0.25)
		return CF.new(0, py, 0) * CF.Angles(0, 0, s * prof.idleSwayRad * 0.18)
	elseif slot == "Stem" then
		-- Ligne d'action en S léger (jamais figée à 0°)
		local leanZ = -prof.idleTiltPitchRad + s * prof.idleSwayRad
		local yaw = c * (prof.idleSwayRad * 0.35)
		return CF.new(0, prof.idleBobStuds * 0.35 * (0.5 + 0.5 * s), 0) * CF.Angles(s * 0.025, yaw, leanZ)
	elseif slot == "Limbs" then
		-- Asymétrie et contre-balancier des membres
		local armSwing = if speciesId == "BambouSniper"
			then s * 0.022
			elseif speciesId == "PimentTurbo" then s2 * 0.085
			else s * 0.065
		return CF.new(0, prof.idleBobStuds * 0.25 * c, 0) * CF.Angles(armSwing, c * 0.045, -prof.idleSwayRad * 0.65 * s)
	elseif slot == "Core" then
		-- Respiration et maintien du focus vers +X
		local floatY = if speciesId == "LotusCristal"
			then prof.idleBobStuds * s
			else prof.idleBobStuds * 0.55 * (0.5 + 0.5 * s)
		local pitchZ = prof.idleTiltPitchRad * 0.45 - s * (prof.idleSwayRad * 0.55)
		return CF.new(c * 0.015, floatY, 0) * CF.Angles(0, -c * 0.035, pitchZ)
	elseif slot == "Head" then
		-- Atteint uniquement si déverrouillage ciblé autorisé sur plante pure
		local maxRad = math.rad(prof.maxSafeHeadDriftDeg)
		return CF.Angles(0, s * maxRad * 0.5, c * maxRad * 0.6)
	elseif slot == "Hat" then
		-- Suivi secondaire déphasé de 0.035 s sur le Hat
		local lagPhase = (timeSec - prof.hatLagSec) * omega + (seedPhase or 0)
		local lagS = math.sin(lagPhase)
		local lagC = math.cos(lagPhase)
		return CF.new(0, prof.idleBobStuds * 0.45 * lagC, 0)
			* CF.Angles(lagS * 0.03 * prof.hatTiltScale, 0, -lagS * prof.idleSwayRad * 0.85 * prof.hatTiltScale)
	end

	return CF.identity
end

--- Calcule l'enveloppe d'Anticipation -> Action/Recul -> Retour strict à `CFrame.identity`.
--- À `t >= antSec + recDur`, retourne exactement `CFrame.identity`.
function PlantAnimProfilesV2.SampleAttackEnvelope(
	speciesId: string,
	slot: OrganSlot,
	elapsedSec: number,
	shotIndex: number?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end

	local prof = PlantAnimProfilesV2.GetProfile(speciesId)
	local antSec = PlantAnimProfilesV2.BASE_ANTICIPATION_SEC * prof.anticipationScale
	local recDur = PlantAnimProfilesV2.RECOIL_DURATION_SEC
	local totalDur = antSec + recDur

	if elapsedSec <= 0 or elapsedSec >= totalDur then
		return CF.identity
	end

	local idx = shotIndex or 1
	local twistSign = if (idx % 2) == 1 then 1 else -1

	-- Phase A : Anticipation (tassement en arrière / compression)
	if elapsedSec < antSec then
		local u = math.clamp(elapsedSec / antSec, 0, 1)
		local bell = math.sin(u * math.pi)
		local sq = prof.squashWeight

		if slot == "Base" then
			return CF.new(0, -0.042 * sq * bell, 0)
		elseif slot == "Stem" then
			return CF.new(-0.075 * sq * bell, -0.095 * sq * bell, 0) * CF.Angles(0, 0, 0.13 * sq * bell)
		elseif slot == "Core" then
			return CF.new(-0.095 * sq * bell, -0.055 * sq * bell, 0) * CF.Angles(0, 0, 0.08 * sq * bell)
		elseif slot == "Limbs" then
			return CF.new(-0.05 * sq * bell, 0, 0) * CF.Angles(0, twistSign * 0.08 * sq * bell, 0.12 * sq * bell)
		elseif slot == "Head" then
			local maxRad = math.rad(prof.maxSafeHeadDriftDeg)
			return CF.Angles(0, 0, maxRad * 0.5 * bell)
		elseif slot == "Hat" then
			return CF.new(0, -0.09 * sq * bell, 0) * CF.Angles(0, 0, 0.14 * prof.hatTiltScale * bell)
		end
		return CF.identity
	end

	-- Phase B : Claquement + recul élastique amorti + suivi retardé Hat (`0.035 s`)
	local tr = elapsedSec - antSec
	local env = math.max(0, 1 - (tr / recDur))
	local damp = math.exp(-tr * 11) * env
	local spring = math.sin(tr * 22) * math.exp(-tr * 9) * env
	local rec = prof.recoilWeight
	local sq = prof.squashWeight

	if slot == "Base" then
		return CF.new(0, -0.03 * sq * damp, 0)
	elseif slot == "Stem" then
		local yaw = if prof.isArmedLimbs then twistSign * 0.15 * rec * damp else 0
		return CF.new(-0.08 * rec * damp + prof.leanForwardRad * 0.35 * spring, -0.045 * sq * damp, 0)
			* CF.Angles(0, yaw, (0.14 * rec * damp) - (prof.leanForwardRad * 0.55 * spring))
	elseif slot == "Core" then
		local yaw = if prof.isArmedLimbs then twistSign * 0.11 * rec * damp else 0
		local fwdSnap = if speciesId == "DioneeCroqueuse" or speciesId == "RafflesiaToxique"
			then prof.leanForwardRad * 0.65 * spring
			else 0
		return CF.new(-0.16 * rec * damp + fwdSnap, 0.04 * sq * spring, 0)
			* CF.Angles(0, yaw, (0.14 * rec * damp) - (fwdSnap * 0.4))
	elseif slot == "Limbs" then
		-- Mise en avant du recul sur Limbs armés (BambouSniper Muzzle_R, MaisPopcorn/Rafflesia dual)
		local limbKickX = if prof.isArmedLimbs then -0.22 else -0.14
		local limbYaw = if prof.isArmedLimbs then twistSign * 0.24 else 0.12
		return CF.new(limbKickX * rec * damp, 0, 0) * CF.Angles(0, limbYaw * rec * damp, 0.18 * rec * damp)
	elseif slot == "Head" then
		local maxRad = math.rad(prof.maxSafeHeadDriftDeg)
		return CF.Angles(0, 0, -maxRad * 0.7 * spring)
	elseif slot == "Hat" then
		-- Suivi retardé C0-continu du Hat : nul sur [antSec, antSec + hatLagSec] et retour exact à 0 à totalDur
		local lag = prof.hatLagSec
		if tr <= lag then
			return CF.identity
		end
		local activeSpan = math.max(0.05, recDur - lag)
		local w = math.clamp((tr - lag) / activeSpan, 0, 1)
		local hatBell = math.sin(w * math.pi)
		local hatEnv = hatBell * (1 - w * 0.35)
		local hatSpring = math.sin(w * math.pi * 2.5) * hatBell * math.exp(-w * 2.2)
		return CF.new(-0.05 * prof.hatTiltScale * hatEnv, 0.065 * prof.hatTiltScale * hatSpring, 0)
			* CF.Angles(0, 0, -0.18 * prof.hatTiltScale * hatSpring)
	end

	return CF.identity
end

--- Compose la pose finale d'un hybride (Limbs armés prioritaires + 35 % report sur Stem).
function PlantAnimProfilesV2.SampleHybridActionPose(
	plantId: string,
	rawOrgans: { [string]: string }?,
	slot: OrganSlot,
	idleSec: number,
	actionElapsedSec: number,
	shotIndex: number?,
	allowTargetedUnlock: boolean?
): (any, HybridResolution)
	local res = PlantAnimProfilesV2.ResolveHybridFireAndRig(plantId, rawOrgans, allowTargetedUnlock)
	local idlePose = PlantAnimProfilesV2.SampleIdlePose(res.bodySpecies, slot, idleSec, 0, res.lockHeadToCore)

	if slot == "Head" and res.lockHeadToCore then
		return getCF().identity, res
	end

	local bodyAction =
		PlantAnimProfilesV2.SampleAttackEnvelope(res.bodySpecies, slot, actionElapsedSec, shotIndex, res.lockHeadToCore)

	if slot == "Limbs" then
		local limbsAction = PlantAnimProfilesV2.SampleAttackEnvelope(
			res.limbsSpecies,
			"Limbs",
			actionElapsedSec,
			shotIndex,
			res.lockHeadToCore
		)
		return idlePose * limbsAction, res
	elseif slot == "Stem" and res.hasArmedHybridLimbs then
		local limbsStem = PlantAnimProfilesV2.SampleAttackEnvelope(
			res.limbsSpecies,
			"Stem",
			actionElapsedSec,
			shotIndex,
			res.lockHeadToCore
		)
		local blendedStem = bodyAction:Lerp(limbsStem, smoothstep(res.stemCarryoverAlpha))
		return idlePose * blendedStem, res
	end

	return idlePose * bodyAction, res
end

--- Retourne le socket actif pour le tir courant (alternance L/R pour dual akimbo/canons).
function PlantAnimProfilesV2.SelectMuzzleSocket(resolution: HybridResolution, shotIndex: number?): string
	local sockets = resolution.sockets
	if #sockets == 0 then
		return "Muzzle_Core"
	end
	if #sockets >= 2 and (sockets[1] == "Muzzle_L" and sockets[2] == "Muzzle_R") then
		local idx = ((shotIndex or 1) - 1) % 2 + 1
		return sockets[idx]
	end
	return sockets[1]
end

return PlantAnimProfilesV2
