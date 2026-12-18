--!strict
--[[
	================================================================================
	PlantAdditiveStatesV2.luau — Offsets Additifs Motor6D.C0 par Espèce (11+ États)
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Ne modifie aucun fichier de production (`src/`).

	Rôle du module :
	  - Fournir des fonctions pures calculant les offsets `Motor6D.C0` spécialisés
	    pour chacune des 6 plantes pilotes sans jamais utiliser `ScaleTo` à 60 FPS :
	      1. Idle          (respiration complémentaire neutre)
	      2. Appear        (durées dédiées 0.34–0.48 s par espèce après GrowDone)
	      3. Move          (durées dédiées 0.28–0.40 s par espèce ; N/A en ligne)
	      4. Anticipation  (0.055 s ou 0.07425 s selon espèce)
	      5. Attack        (recDur = 0.34 s — claquement + recul + retour strict)
	      6. Special       (recDur = 0.34 s — variante signature par espèce)
	      7. Hit           (0.26 s — sursaut défensif après impact)
	      8. Slow          (IsSlowed — profil frigorifié distinct par espèce)
	      9. Heal          (0.45 s — posture de soin dédiée par espèce)
	     10. JB            (4.00 s — Coup de Jus / Survoltage dédié par espèce)
	     11. Victory       (1.60 s — célébration signature en fin de vague)
	     +   Chew          (4.45 s — séquence 3 actes DioneeCroqueuse : fente 0.52 s
	                        + 6 mâchonnements asymétriques 3.23 s + déglutition 0.70 s)
	     +   Stun          (onde Boss — tremblement borné jusqu'à stunUntil)
	     +   PDeath        (0.42 s — flétrissement sur clone client détaché sans
	                        Motor6D actif ni ScaleTo, nettoyé par Trove/Debris)
	  - Garantir un retour EXACT à `CFrame.identity` (`0` effet résiduel) à la fin
	    de chaque état fini.
	================================================================================
]]

local PlantAnimProfilesV2 = require("./PlantAnimProfilesV2")

export type MathEnv = {
	CFrame: any?,
	Vector3: any?,
	TweenInfo: any?,
}

export type OrganSlot = "Base" | "Stem" | "Limbs" | "Core" | "Head" | "Hat"

export type PlantStateSnapshot = {
	speciesId: string,
	seedPhase: number?,
	now: number,
	appearUntil: number?,
	moveUntil: number?,
	isSlowed: boolean?,
	healUntil: number?,
	juiceBoostUntil: number?,
	chewUntil: number?,
	stunUntil: number?,
	victoryUntil: number?,
	hitUntil: number?,
	actionKind: string?, -- "Attack" | "Special" | "None"
	actionElapsed: number?,
	shotIndex: number?,
	lockHeadToCore: boolean?,
}

export type PDeathPoseFrame = {
	organOffsets: { [OrganSlot]: any },
	fadeTransparency: number,
	cleanupReady: boolean,
}

local PlantAdditiveStatesV2 = {}

PlantAdditiveStatesV2.DURATIONS = {
	Appear = 0.34,
	Move = 0.32,
	Heal = 0.45,
	JB = 4.00,
	Chew = 4.45,
	ChewAct1 = 0.52,
	ChewAct2 = 3.23,
	ChewAct3 = 0.70,
	Victory = 1.60,
	Hit = 0.26,
	Recovery = 0.34,
	PDeath = 0.42,
	PDeathCleanup = 0.48,
}

-- Durées dédiées par espèce pilote (alignées sur les fiches concurrence M1A/M1B)
PlantAdditiveStatesV2.APPEAR_DURATIONS = {
	RafflesiaToxique = 0.48,
	PimentTurbo = 0.34,
	BambouSniper = 0.38,
	DioneeCroqueuse = 0.42,
	MaisPopcorn = 0.38,
	LotusCristal = 0.46,
} :: { [string]: number }

PlantAdditiveStatesV2.MOVE_DURATIONS = {
	RafflesiaToxique = 0.40,
	PimentTurbo = 0.28,
	BambouSniper = 0.30,
	DioneeCroqueuse = 0.36,
	MaisPopcorn = 0.34,
	LotusCristal = 0.40,
} :: { [string]: number }

PlantAdditiveStatesV2.SUPPORTED_STATES = {
	"Idle",
	"Appear",
	"Move",
	"Anticipation",
	"Attack",
	"Special",
	"Hit",
	"Slow",
	"Heal",
	"JB",
	"Chew",
	"PDeath",
	"Victory",
	"Stun",
} :: { string }

local activeCFrameLib: any = nil

function PlantAdditiveStatesV2.ConfigureEnv(env: MathEnv?): ()
	if env and env.CFrame then
		activeCFrameLib = env.CFrame
	else
		activeCFrameLib = nil
	end
	PlantAnimProfilesV2.ConfigureEnv(env)
end

local function getCF(): any
	return activeCFrameLib or CFrame
end

function PlantAdditiveStatesV2.GetAppearDuration(speciesId: string?): number
	if type(speciesId) == "string" then
		local dur = PlantAdditiveStatesV2.APPEAR_DURATIONS[speciesId]
		if dur then
			return dur
		end
	end
	return PlantAdditiveStatesV2.DURATIONS.Appear
end

function PlantAdditiveStatesV2.GetMoveDuration(speciesId: string?): number
	if type(speciesId) == "string" then
		local dur = PlantAdditiveStatesV2.MOVE_DURATIONS[speciesId]
		if dur then
			return dur
		end
	end
	return PlantAdditiveStatesV2.DURATIONS.Move
end

--- Retourne la liste officielle des états supportés par le module.
function PlantAdditiveStatesV2.GetSupportedStates(): { string }
	return table.clone(PlantAdditiveStatesV2.SUPPORTED_STATES)
end

--- 1) Idle : offset complémentaire nul (la respiration principale vient de SampleIdlePose).
function PlantAdditiveStatesV2.ComputeIdleOverlay(_slot: OrganSlot): any
	return getCF().identity
end

--- 2) Appear : durée et atterrissage personnalisés par espèce, retour exact à CFrame.identity.
function PlantAdditiveStatesV2.ComputeAppearOffset(
	slot: OrganSlot,
	now: number,
	appearUntil: number,
	speciesId: string?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end
	if now >= appearUntil or appearUntil <= 0 then
		return CF.identity
	end
	local dur = PlantAdditiveStatesV2.GetAppearDuration(speciesId)
	local u = math.clamp(1 - (appearUntil - now) / dur, 0, 1)
	if u <= 0 or u >= 1 then
		return CF.identity
	end

	local env = math.sin(u * math.pi)
	local bob = math.sin(u * math.pi * 2) * (1 - u)
	local sp = speciesId or "PistoSigma"

	if sp == "RafflesiaToxique" then
		-- Impact tellurique lourd + déploiement corolle/bio-canons
		if slot == "Base" then
			return CF.new(0, -0.08 * env, 0)
		elseif slot == "Stem" then
			return CF.new(0, -0.10 * bob, 0) * CF.Angles(0, 0, 0.10 * bob)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, -0.20 * env)
		elseif slot == "Core" then
			return CF.new(0, 0.08 * env, 0)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.15 * env)
		elseif slot == "Hat" then
			return CF.new(0, 0.11 * bob, 0) * CF.Angles(0, 0, -0.14 * bob)
		end
	elseif sp == "PimentTurbo" then
		-- Vrille nerveuse d'entrée F1
		if slot == "Base" then
			return CF.new(0, 0.09 * env, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.05 * env, 0) * CF.Angles(0, 0.24 * bob, -0.12 * env)
		elseif slot == "Limbs" then
			return CF.Angles(0.22 * bob, 0, -0.20 * env)
		elseif slot == "Hat" then
			return CF.new(0, 0.11 * bob, 0) * CF.Angles(0, 0, 0.16 * bob)
		end
	elseif sp == "BambouSniper" then
		-- Atterrissage zen + mise en joue du canon
		if slot == "Base" then
			return CF.new(0, -0.04 * env, 0)
		elseif slot == "Limbs" then
			return CF.new(0.06 * env, 0, 0) * CF.Angles(0, 0, -0.08 * bob)
		elseif slot == "Hat" then
			return CF.new(0, 0.06 * bob, 0) * CF.Angles(0, 0, 0.09 * bob)
		end
	elseif sp == "DioneeCroqueuse" then
		-- Jaillissement carnassier + mini-claquement à vide
		if slot == "Base" then
			return CF.new(0, -0.08 * bob, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.06 * env, 0) * CF.Angles(0, 0, -0.22 * bob)
		elseif slot == "Core" then
			return CF.new(0.06 * env, 0.08 * env, 0) * CF.Angles(0, 0, 0.24 * bob)
		elseif slot == "Limbs" then
			return CF.Angles(0.20 * env, 0, 0.20 * env)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.08 * env)
		elseif slot == "Hat" then
			return CF.new(0, 0.12 * bob, 0) * CF.Angles(0, 0, -0.22 * bob)
		end
	elseif sp == "MaisPopcorn" then
		-- Entrée star Pop-Out + moulinet akimbo
		if slot == "Base" then
			return CF.new(0, 0.10 * env, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.08 * env, 0) * CF.Angles(0, 0.14 * bob, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0.24 * bob, 0, 0.22 * env)
		elseif slot == "Core" then
			return CF.Angles(0, 0, -0.10 * bob)
		elseif slot == "Hat" then
			return CF.new(0, 0.13 * bob, 0) * CF.Angles(0, 0, 0.16 * bob)
		end
	elseif sp == "LotusCristal" then
		-- Éclosion calme en lévitation
		if slot == "Stem" or slot == "Core" then
			return CF.new(0, 0.10 * env, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.20 * env)
		elseif slot == "Head" then
			return CF.new(0, 0.03 * env, 0) * CF.Angles(0, 0, 0.06 * env)
		elseif slot == "Hat" then
			return CF.new(0, 0.12 * env, 0) * CF.Angles(0, 0.22 * env, 0)
		end
	end

	-- Repli générique
	if slot == "Base" or slot == "Core" then
		return CF.new(0, 0.08 * env * (1 - u * 0.45), 0)
	elseif slot == "Stem" then
		return CF.new(0, -0.06 * bob, 0) * CF.Angles(0, 0, 0.08 * bob)
	elseif slot == "Hat" then
		return CF.new(0, 0.10 * bob, 0) * CF.Angles(0, 0, -0.14 * bob)
	end
	return CF.identity
end

--- 3) Move : durée et bond dédiés par espèce (locomotion continue = N/A).
function PlantAdditiveStatesV2.ComputeMoveOffset(
	slot: OrganSlot,
	now: number,
	moveUntil: number,
	speciesId: string?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end
	if now >= moveUntil or moveUntil <= 0 then
		return CF.identity
	end
	local dur = PlantAdditiveStatesV2.GetMoveDuration(speciesId)
	local u = math.clamp(1 - (moveUntil - now) / dur, 0, 1)
	if u <= 0 or u >= 1 then
		return CF.identity
	end
	local arc = math.sin(u * math.pi)
	local settle = math.sin(u * math.pi * 2) * (1 - u)
	local sp = speciesId or "PistoSigma"

	if sp == "RafflesiaToxique" then
		if slot == "Base" then
			return CF.new(0, 0.22 * arc, 0)
		elseif slot == "Stem" then
			return CF.Angles(0, 0, -0.14 * arc + 0.10 * settle)
		elseif slot == "Limbs" then
			return CF.Angles(0.14 * arc, 0, 0.17 * arc)
		elseif slot == "Head" then
			return CF.Angles(0, 0, -0.08 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.09 * arc, 0) * CF.Angles(0, 0, -0.16 * settle)
		end
	elseif sp == "PimentTurbo" then
		if slot == "Base" then
			return CF.new(0, 0.26 * arc, 0)
		elseif slot == "Stem" then
			return CF.new(0.06 * arc, 0.08 * arc, 0) * CF.Angles(0, 0.20 * arc, -0.22 * arc)
		elseif slot == "Limbs" then
			return CF.Angles(0.18 * arc, 0, 0.20 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.10 * arc, 0) * CF.Angles(0, 0, 0.18 * settle)
		end
	elseif sp == "BambouSniper" then
		if slot == "Base" then
			return CF.new(0, 0.22 * arc, 0)
		elseif slot == "Limbs" then
			-- Canon relevé pour ne pas heurter le sol
			return CF.Angles(0, 0, 0.28 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.07 * arc, 0) * CF.Angles(0, 0, 0.10 * settle)
		end
	elseif sp == "DioneeCroqueuse" then
		if slot == "Base" then
			return CF.new(0, 0.30 * arc, 0)
		elseif slot == "Stem" then
			return CF.Angles(0, 0, -0.18 * settle)
		elseif slot == "Limbs" then
			return CF.Angles(0.16 * arc, 0, 0.24 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.10 * arc, 0) * CF.Angles(0, 0, 0.24 * settle)
		end
	elseif sp == "MaisPopcorn" then
		if slot == "Base" then
			return CF.new(0, 0.26 * arc, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.08 * arc, 0) * CF.Angles(0, 0.17 * arc, -0.14 * settle)
		elseif slot == "Limbs" then
			return CF.Angles(0.14 * arc, 0, 0.26 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.12 * arc, 0) * CF.Angles(0, 0, 0.20 * settle)
		end
	elseif sp == "LotusCristal" then
		if slot == "Base" then
			return CF.new(0, 0.18 * arc, 0)
		elseif slot == "Stem" or slot == "Core" then
			return CF.new(0, 0.12 * arc, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.18 * arc)
		elseif slot == "Hat" then
			return CF.new(0, 0.14 * arc, 0) * CF.Angles(0, 0.28 * arc, 0)
		end
	end

	if slot == "Base" then
		return CF.new(0, 0.24 * arc, 0)
	elseif slot == "Stem" then
		return CF.new(0, 0.08 * arc, 0) * CF.Angles(0, 0, -0.12 * settle)
	elseif slot == "Limbs" then
		return CF.Angles(0.14 * arc, 0, 0.16 * arc)
	elseif slot == "Hat" then
		return CF.new(0, 0.08 * arc, 0) * CF.Angles(0, 0, 0.14 * settle)
	end
	return CF.identity
end

--- 4) Slow (IsSlowed) : comportement frigorifié distinct par espèce.
function PlantAdditiveStatesV2.ComputeSlowOffset(
	slot: OrganSlot,
	now: number,
	seedPhase: number,
	isSlowed: boolean,
	speciesId: string?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if not isSlowed then
		return CF.identity
	end
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end

	local sp = speciesId or "PistoSigma"
	if sp == "RafflesiaToxique" then
		-- Frisson grave 20 Hz + pétales recroquevillés
		local shiv = math.sin(now * 20 + seedPhase) * 0.052
		if slot == "Stem" then
			return CF.new(0, -0.07, 0) * CF.Angles(shiv, 0, -0.09)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.15)
		elseif slot == "Head" then
			return CF.Angles(shiv * 0.9, 0, -0.12)
		elseif slot == "Hat" then
			return CF.Angles(shiv, 0, -0.10 - shiv)
		end
	elseif sp == "PimentTurbo" then
		-- Hoquets cycliques de moteur calé (32 Hz modulés par ratés)
		local sputter = math.max(0, math.sin(now * 4.5 + seedPhase))
		local shiv = math.sin(now * 32 + seedPhase) * 0.060 * sputter
		if slot == "Stem" then
			return CF.new(0, -0.06, 0) * CF.Angles(shiv * 0.6, 0, -0.10 + shiv)
		elseif slot == "Limbs" then
			return CF.Angles(-0.14, 0, 0.24)
		elseif slot == "Hat" then
			return CF.Angles(shiv, 0, -0.14 - shiv)
		end
	elseif sp == "BambouSniper" then
		-- Tremblement fin sur le canon (26 Hz) + chapeau baissé
		local shiv = math.sin(now * 26 + seedPhase) * 0.055
		if slot == "Stem" then
			return CF.new(0, -0.05, 0) * CF.Angles(0, 0, -0.085)
		elseif slot == "Limbs" then
			return CF.Angles(shiv, 0, shiv * 0.9)
		elseif slot == "Core" then
			return CF.Angles(0, shiv * 0.4, -0.03)
		elseif slot == "Hat" then
			return CF.Angles(0, 0, -0.12)
		end
	elseif sp == "DioneeCroqueuse" then
		-- Claquements de dents à 34 rad/s + griffes rentrées
		local chatter = math.sin(now * 34 + seedPhase) * 0.061
		if slot == "Stem" then
			return CF.new(0, -0.06, 0) * CF.Angles(0, 0, -0.14)
		elseif slot == "Limbs" then
			return CF.Angles(0, -0.17, -0.14)
		elseif slot == "Core" then
			return CF.Angles(chatter * 0.7, 0, chatter)
		elseif slot == "Head" then
			return CF.Angles(-chatter * 0.8, 0, 0)
		elseif slot == "Hat" then
			return CF.Angles(0, 0, -0.16 - chatter * 0.6)
		end
	elseif sp == "MaisPopcorn" then
		-- Maïs refroidi : akimbo pendants + frisson 28 rad/s
		local shiv = math.sin(now * 28 + seedPhase) * 0.044
		if slot == "Stem" then
			return CF.new(0, -0.05, 0) * CF.Angles(0, 0, -0.10)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.28)
		elseif slot == "Core" then
			return CF.new(0, -0.04, 0) * CF.Angles(shiv, 0, -0.04)
		elseif slot == "Hat" then
			return CF.new(0, -0.03, 0) * CF.Angles(shiv, 0, -0.09)
		end
	elseif sp == "LotusCristal" then
		-- Cristal figé en bouton + micro-tintement 22 rad/s sur Hat
		local chime = math.sin(now * 22 + seedPhase) * 0.044
		if slot == "Stem" then
			return CF.new(0, -0.03, 0) * CF.Angles(0, 0, -0.07)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0.14, -0.17)
		elseif slot == "Core" then
			return CF.Angles(0, 0, -0.05)
		elseif slot == "Hat" then
			return CF.Angles(chime, 0, -0.05)
		end
	end

	local shiver = math.sin(now * 28 + seedPhase) * 0.045
	if slot == "Stem" then
		return CF.new(0, -0.05, 0) * CF.Angles(shiver * 0.5, 0, -0.07 + shiver)
	elseif slot == "Core" then
		return CF.Angles(0, shiver * 0.6, -0.06)
	elseif slot == "Hat" then
		return CF.Angles(shiver, 0, -0.08 - shiver)
	end
	return CF.identity
end

--- 5) Heal (0.45 s) : posture de régénération propre à chaque espèce.
function PlantAdditiveStatesV2.ComputeHealOffset(
	slot: OrganSlot,
	now: number,
	healUntil: number,
	speciesId: string?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end
	if now >= healUntil or healUntil <= 0 then
		return CF.identity
	end
	local dur = PlantAdditiveStatesV2.DURATIONS.Heal
	local u = math.clamp(1 - (healUntil - now) / dur, 0, 1)
	if u <= 0 or u >= 1 then
		return CF.identity
	end
	local wave = math.sin(u * math.pi)
	local doubleClap = math.abs(math.sin(u * math.pi * 2))
	local sp = speciesId or "PistoSigma"

	if sp == "RafflesiaToxique" then
		if slot == "Stem" then
			return CF.new(0, 0.07 * wave, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.17 * wave)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.12 * wave)
		elseif slot == "Hat" then
			return CF.new(0, 0.09 * wave, 0)
		end
	elseif sp == "PimentTurbo" then
		if slot == "Stem" then
			return CF.new(0, 0.08 * wave, 0) * CF.Angles(0, 0, 0.14 * wave)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.24 * doubleClap)
		elseif slot == "Hat" then
			return CF.new(0, 0.09 * doubleClap, 0)
		end
	elseif sp == "BambouSniper" then
		if slot == "Stem" then
			return CF.new(0, 0.07 * wave, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0, 0.10 * wave)
		elseif slot == "Hat" then
			return CF.new(0, 0.06 * wave, 0) * CF.Angles(0, 0, 0.09 * wave)
		end
	elseif sp == "LotusCristal" then
		if slot == "Stem" or slot == "Core" then
			return CF.new(0, 0.11 * wave, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0.12 * wave, 0.22 * wave)
		elseif slot == "Hat" then
			return CF.new(0, 0.14 * wave, 0) * CF.Angles(0, 0.25 * wave, 0)
		end
	end

	if slot == "Stem" or slot == "Core" then
		return CF.new(0, 0.07 * wave, 0)
	elseif slot == "Limbs" then
		return CF.Angles(0, 0, 0.16 * wave)
	elseif slot == "Hat" then
		return CF.new(0, 0.09 * wave, 0)
	end
	return CF.identity
end

--- 6) JB (Coup de Jus 4.0 s) : signatures distinctes par espèce (zéro rebond uniforme).
function PlantAdditiveStatesV2.ComputeJBOffset(
	slot: OrganSlot,
	now: number,
	seedPhase: number,
	juiceBoostUntil: number,
	speciesId: string?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end
	if now >= juiceBoostUntil or juiceBoostUntil <= 0 then
		return CF.identity
	end
	local rem = math.clamp(juiceBoostUntil - now, 0, PlantAdditiveStatesV2.DURATIONS.JB)
	if rem <= 0 then
		return CF.identity
	end
	local fadeOut = math.min(1, rem / 0.35)
	local sp = speciesId or "PistoSigma"

	if sp == "RafflesiaToxique" then
		-- Pompe V8 toxique à 2.4 Hz (15.08 rad/s) : pistons lourds sans sautiller comme un ressort léger
		local w = now * (2 * math.pi * 2.4) + seedPhase
		local s = math.sin(w) * fadeOut
		local c = math.cos(w) * fadeOut
		if slot == "Base" then
			return CF.new(0, 0.025 * s, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.06 * (0.5 + 0.5 * s), 0) * CF.Angles(0, 0, -0.095 * s)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0.17 * c, -0.12 * s)
		elseif slot == "Core" then
			return CF.new(0.05 * fadeOut, 0.04 * c, 0)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.10 * fadeOut + 0.05 * s)
		elseif slot == "Hat" then
			return CF.new(0, 0.08 * (0.5 + 0.5 * math.sin(w - 0.5)), 0) * CF.Angles(0, 0, 0.12 * c)
		end
	elseif sp == "PimentTurbo" then
		-- Mode Nitro F1 (18 rad/s) penché -10° vers +X + drapeaux alternés
		local w = now * 18 + seedPhase
		local s = math.sin(w) * fadeOut
		local d = math.sin(w * 2) * fadeOut
		if slot == "Base" then
			return CF.new(0, 0.05 * (0.5 + 0.5 * s), 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.04 * fadeOut, 0) * CF.Angles(0, 0, -0.175 * fadeOut + 0.05 * d)
		elseif slot == "Limbs" then
			return CF.Angles(0.28 * s, 0.21 * math.cos(w), 0.14 * fadeOut)
		elseif slot == "Core" then
			return CF.new(0.06 * fadeOut, 0, 0) * CF.Angles(0, 0, -0.07 * fadeOut)
		elseif slot == "Hat" then
			return CF.new(0, 0.05 * fadeOut, 0) * CF.Angles(0, 0, 0.09 * s)
		end
	elseif sp == "BambouSniper" then
		-- Mode Ballistique Froid : ZERO sautillement ! Ancrage bas + micro-réarmement rythmique
		local w = now * 8.2 + seedPhase
		local pulse = (0.5 + 0.5 * math.sin(w * 2)) * fadeOut
		if slot == "Base" then
			return CF.new(0, -0.03 * fadeOut, 0)
		elseif slot == "Stem" then
			return CF.Angles(0, 0, -0.07 * fadeOut + 0.035 * math.sin(w) * fadeOut)
		elseif slot == "Limbs" then
			return CF.new(0.05 * fadeOut + 0.03 * pulse, 0, 0)
		elseif slot == "Core" then
			return CF.Angles(0, 0, -0.05 * fadeOut)
		elseif slot == "Hat" then
			return CF.new(0, 0.04 * pulse, 0)
		end
	elseif sp == "DioneeCroqueuse" then
		-- Frénésie hyper-prédatrice (18 rad/s) : posture offensive +7° avant
		local w = now * 18 + seedPhase
		local bounce = math.abs(math.sin(w)) * fadeOut
		local sway = math.sin(w * 0.5) * fadeOut
		if slot == "Base" then
			return CF.new(0, 0.05 * bounce, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.09 * bounce, 0) * CF.Angles(0, sway * 0.10, -0.12 * fadeOut)
		elseif slot == "Limbs" then
			return CF.Angles(sway * 0.16, 0, 0.24 * bounce)
		elseif slot == "Core" then
			return CF.new(0.04 * bounce, 0.05 * bounce, 0) * CF.Angles(0, sway * 0.09, -0.14 * bounce)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.10 * bounce)
		elseif slot == "Hat" then
			return CF.new(0, 0.08 * bounce, 0) * CF.Angles(0, 0, 0.17 * sway)
		end
	elseif sp == "MaisPopcorn" then
		-- Micro-ondes Turbo Pop-Pop (19 rad/s) : crépitement Hat + akimbo
		local w = now * 19 + seedPhase
		local pop = math.abs(math.sin(w)) * fadeOut
		local hatPop = math.abs(math.sin(w * 1.5)) * fadeOut
		local sway = math.sin(w * 0.5) * fadeOut
		if slot == "Base" then
			return CF.new(0, 0.05 * pop, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.08 * pop, 0) * CF.Angles(0, 0.10 * sway, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0.21 * math.sin(w), 0, 0.14 * pop)
		elseif slot == "Core" then
			return CF.Angles(0, 0.08 * sway, -0.05 * pop)
		elseif slot == "Hat" then
			return CF.new(0, 0.09 * hatPop, 0) * CF.Angles(0, 0, 0.11 * sway)
		end
	elseif sp == "LotusCristal" then
		-- Harmonie Prismatique : lévitation soutenue fluide 10 rad/s (zéro abs(sin) saccadé)
		local w = now * 10 + seedPhase
		local wave = math.sin(w) * fadeOut
		local cosW = math.cos(w) * fadeOut
		if slot == "Base" then
			return CF.new(0, 0.02 * (0.5 + 0.5 * wave), 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.08 * fadeOut, 0) * CF.Angles(0, 0, 0.06 * wave)
		elseif slot == "Limbs" then
			return CF.Angles(0.10 * cosW, 0, 0.28 * fadeOut + 0.06 * wave)
		elseif slot == "Core" then
			return CF.new(0, 0.06 * fadeOut + 0.02 * wave, 0) * CF.Angles(0, 0.14 * wave, 0)
		elseif slot == "Head" then
			return CF.new(0, 0.04 * fadeOut, 0)
		elseif slot == "Hat" then
			return CF.new(0, 0.12 * fadeOut + 0.03 * cosW, 0) * CF.Angles(0, 0.31 * wave, 0)
		end
	end

	-- Repli propre
	local phase = now * 14 + seedPhase
	local bounce = math.abs(math.sin(phase)) * fadeOut
	if slot == "Stem" or slot == "Core" then
		return CF.new(0, 0.07 * bounce, 0)
	elseif slot == "Hat" then
		return CF.new(0, 0.07 * bounce, 0)
	end
	return CF.identity
end

--- 6b) Chew (DioneeCroqueuse 4.45 s en 3 actes : 0.52 s fente + 3.23 s 6 mâchonnements + 0.70 s déglutition).
--- Retourne la table complète des 6 organes, exactement `CFrame.identity` dès `now >= chewUntil`.
function PlantAdditiveStatesV2.ComputeChewOffset(
	speciesId: string,
	now: number,
	chewUntil: number,
	lockHeadToCore: boolean?
): { [OrganSlot]: any }
	local CF = getCF()
	local result: { [OrganSlot]: any } = {}
	for _, slot in ipairs(PlantAnimProfilesV2.ORGAN_SLOTS) do
		result[slot] = CF.identity
	end

	if speciesId ~= "DioneeCroqueuse" or chewUntil <= 0 or now >= chewUntil then
		return result
	end

	local totalDur = PlantAdditiveStatesV2.DURATIONS.Chew -- 4.45 s
	local elapsed = totalDur - (chewUntil - now)
	if elapsed <= 0 or elapsed >= totalDur then
		return result
	end

	local tAct1 = PlantAdditiveStatesV2.DURATIONS.ChewAct1 -- 0.52 s
	local tAct2End = tAct1 + PlantAdditiveStatesV2.DURATIONS.ChewAct2 -- 3.75 s

	if elapsed < tAct1 then
		-- Acte I (0.00 -> 0.52 s) : anticipation C-curve (0..0.074 s) -> fente +22°/+24° -> fermeture vers mastication
		local u = elapsed / tAct1
		if elapsed < 0.074 then
			local w = math.sin((elapsed / 0.074) * math.pi * 0.5)
			result.Base = CF.new(0, -0.07 * w, 0)
			result.Stem = CF.new(-0.08 * w, -0.06 * w, 0) * CF.Angles(0, 0, 0.26 * w)
			result.Limbs = CF.Angles(0, 0, 0.30 * w)
			result.Core = CF.new(-0.08 * w, 0, 0) * CF.Angles(0, 0, 0.24 * w)
			result.Hat = CF.Angles(0, 0, 0.20 * w)
		else
			local strikeU = math.clamp((elapsed - 0.074) / (tAct1 - 0.074), 0, 1)
			local snap = math.sin(strikeU * math.pi)
			local settle = strikeU
			result.Base = CF.new(0, 0.04 * snap - 0.02 * settle, 0)
			result.Stem = CF.new(0.18 * snap, 0, 0) * CF.Angles(0, 0, -0.38 * snap - 0.10 * settle)
			result.Limbs = CF.Angles(0, -0.17 * settle, -0.24 * snap + 0.10 * settle)
			result.Core = CF.new(0.10 * snap, 0, 0) * CF.Angles(0, 0, -0.42 * snap)
			result.Hat = CF.Angles(0, 0, 0.28 * snap * math.sin(u * math.pi))
			if lockHeadToCore == false then
				result.Head = CF.Angles(0, 0, -0.10 * snap)
			end
		end
	elseif elapsed < tAct2End then
		-- Acte II (0.52 -> 3.75 s, 3.23 s) : 6 mâchonnements asymétriques décroissants (100 % -> 55 %)
		local actElapsed = elapsed - tAct1
		local actU = math.clamp(actElapsed / PlantAdditiveStatesV2.DURATIONS.ChewAct2, 0, 1)
		-- Enveloppe d'amplitude décroissante de 1.00 à 0.55 avec fondu doux aux extrémités
		local edgeFade = math.sin(math.min(1, actU / 0.08) * math.pi * 0.5)
			* math.sin(math.min(1, (1 - actU) / 0.08) * math.pi * 0.5)
		local amp = (1.0 - 0.45 * actU) * edgeFade
		-- 6 cycles asymétriques sur 3.23 s
		local phase = actU * 6 * (2 * math.pi)
		local chewWave = math.sin(phase) * amp
		local latWave = math.sin(phase * 0.5) * amp
		local hatLagPhase = math.max(0, (actElapsed - 0.035) / PlantAdditiveStatesV2.DURATIONS.ChewAct2)
			* 6
			* (2 * math.pi)
		local hatWave = math.sin(hatLagPhase) * amp

		result.Base = CF.new(0, -0.025 * math.abs(chewWave), 0)
		result.Stem = CF.new(0, -0.035 * chewWave, 0)
			* CF.Angles(0.05 * latWave, 0.06 * latWave, -0.10 * amp - 0.07 * chewWave)
		result.Limbs = CF.Angles(0.06 * chewWave, -0.14 * amp, 0.10 * latWave)
		result.Core = CF.Angles(0.14 * latWave, 0.10 * latWave, -0.15 * chewWave)
		result.Hat = CF.new(0, 0.04 * math.abs(hatWave), 0) * CF.Angles(-0.10 * latWave, 0, 0.16 * hatWave)
		if lockHeadToCore == false then
			-- Vibration collerette bornée <= 6° en contre-phase (0 clipping avec Limbs)
			result.Head = CF.Angles(-0.075 * latWave, 0, 0.06 * chewWave)
		end
	else
		-- Acte III (3.75 -> 4.45 s, 0.70 s) : compression ventrale -> soulèvement déglutition -> retour exact 0
		local actElapsed = elapsed - tAct2End
		local actU = math.clamp(actElapsed / PlantAdditiveStatesV2.DURATIONS.ChewAct3, 0, 1)
		local endZero = math.sin((1 - math.clamp((actU - 0.72) / 0.28, 0, 1)) * math.pi * 0.5)
		local gulp = math.sin(actU * math.pi) * endZero
		local throatLift = if actU > 0.35 then math.sin(((actU - 0.35) / 0.65) * math.pi) * endZero else 0

		result.Base = CF.new(0, -0.04 * gulp, 0)
		result.Stem = CF.new(0, 0.05 * throatLift - 0.04 * gulp, 0) * CF.Angles(0, 0, 0.09 * throatLift)
		result.Limbs = CF.Angles(0, 0, 0.12 * gulp)
		result.Core = CF.new(0, 0.04 * throatLift, 0) * CF.Angles(0, 0, 0.16 * throatLift - 0.08 * gulp)
		result.Hat = CF.new(0, 0.08 * throatLift, 0) * CF.Angles(0, 0, -0.18 * throatLift)
		if lockHeadToCore == false then
			result.Head = CF.Angles(0, 0, 0.06 * throatLift)
		end
	end

	return result
end

--- Helper interne retournant l'offset Chew d'un seul organe.
function PlantAdditiveStatesV2.ComputeChewSlotOffset(
	speciesId: string,
	slot: OrganSlot,
	now: number,
	chewUntil: number,
	lockHeadToCore: boolean?
): any
	local poses = PlantAdditiveStatesV2.ComputeChewOffset(speciesId, now, chewUntil, lockHeadToCore)
	return poses[slot] or getCF().identity
end

--- 7) Stun (onde Boss) : tremblement sous les 3 étoiles, retour strict à CFrame.identity à stunUntil.
function PlantAdditiveStatesV2.ComputeStunOffset(
	slot: OrganSlot,
	now: number,
	seedPhase: number,
	stunUntil: number
): any
	local CF = getCF()
	if now >= stunUntil or stunUntil <= 0 then
		return CF.identity
	end
	local rem = math.clamp(stunUntil - now, 0, 2.5)
	if rem <= 0 then
		return CF.identity
	end
	local env = math.min(1, rem / 0.25)
	local vibA = math.sin(now * 44 + seedPhase) * 0.085 * env
	local vibB = math.cos(now * 31 + seedPhase) * 0.055 * env
	if slot == "Stem" then
		return CF.new(0, -0.05 * env, 0) * CF.Angles(vibB, vibA * 0.5, vibA)
	elseif slot == "Core" then
		return CF.Angles(vibA * 0.7, -vibB, vibA * 0.8)
	elseif slot == "Limbs" then
		return CF.Angles(-vibA, vibB, vibB)
	elseif slot == "Hat" then
		return CF.new(0, math.abs(vibB) * 0.8, 0) * CF.Angles(-vibB * 1.4, vibA, -vibA * 1.2)
	end
	return CF.identity
end

--- 8) Hit (0.26 s) : sursaut défensif vers l'arrière (-X) lors d'un coup subi par la plante.
function PlantAdditiveStatesV2.ComputeHitOffset(slot: OrganSlot, now: number, hitUntil: number): any
	local CF = getCF()
	if now >= hitUntil or hitUntil <= 0 then
		return CF.identity
	end
	local dur = PlantAdditiveStatesV2.DURATIONS.Hit
	local u = math.clamp(1 - (hitUntil - now) / dur, 0, 1)
	if u <= 0 or u >= 1 then
		return CF.identity
	end
	local decay = math.exp(-u * 6.5) * (1 - u)
	local vib = math.sin(u * math.pi * 4) * decay
	if slot == "Stem" then
		return CF.new(-0.10 * decay, -0.04 * decay, 0) * CF.Angles(0, vib * 0.06, 0.16 * decay)
	elseif slot == "Core" then
		return CF.new(-0.14 * decay, 0, 0) * CF.Angles(0, -vib * 0.08, 0.18 * decay)
	elseif slot == "Limbs" then
		return CF.Angles(vib * 0.14, 0, 0.22 * decay)
	elseif slot == "Hat" then
		return CF.new(-0.08 * decay, 0.05 * decay, 0) * CF.Angles(0, 0, -0.24 * vib)
	end
	return CF.identity
end

--- 9) Victory (1.60 s) : 6 célébrations distinctes par espèce pilote.
function PlantAdditiveStatesV2.ComputeVictoryOffset(
	speciesId: string,
	slot: OrganSlot,
	now: number,
	seedPhase: number,
	victoryUntil: number,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end
	if now >= victoryUntil or victoryUntil <= 0 then
		return CF.identity
	end
	local rem = math.clamp(victoryUntil - now, 0, PlantAdditiveStatesV2.DURATIONS.Victory)
	if rem <= 0 then
		return CF.identity
	end
	local fade = math.min(1, rem / 0.35)
	local jump = math.abs(math.sin(now * 10.5 + seedPhase)) * fade
	local sway = math.sin(now * 5.25 + seedPhase) * fade

	if speciesId == "RafflesiaToxique" then
		-- Double flex de caïd sans sautillement léger
		local flex = math.sin(math.min(1, (1.60 - rem) / 0.55) * math.pi * 0.5) * fade
		if slot == "Base" then
			return CF.new(0, -0.03 * flex, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.05 * flex, 0) * CF.Angles(0, 0, -0.07 * flex)
		elseif slot == "Limbs" then
			return CF.Angles(0.20 * sway, 0.24 * flex, 0.28 * flex)
		elseif slot == "Core" then
			return CF.Angles(0, 0.14 * sway, -0.10 * flex)
		elseif slot == "Head" then
			return CF.Angles(0, 0, 0.17 * flex)
		elseif slot == "Hat" then
			return CF.new(0, 0.04 * flex, 0) * CF.Angles(0, 0, -0.10 * sway)
		end
	elseif speciesId == "LotusCristal" then
		-- Révérence royale en lévitation
		local bow = math.sin(math.clamp((1.60 - rem) / 1.60, 0, 1) * math.pi) * fade
		if slot == "Base" then
			return CF.new(0, 0.04 * bow, 0)
		elseif slot == "Stem" then
			return CF.new(0, 0.10 * bow, 0) * CF.Angles(0, 0.10 * sway, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, 0.20 * bow, 0.34 * bow)
		elseif slot == "Core" then
			return CF.Angles(0, 0, -0.17 * bow)
		elseif slot == "Hat" then
			return CF.new(0, 0.14 * bow, 0) * CF.Angles(0, 0.38 * sway, 0)
		end
	elseif speciesId == "BambouSniper" then
		-- Repos d'arme + salut du chapeau
		local salute = math.sin(math.clamp((1.60 - rem) / 1.60, 0, 1) * math.pi) * fade
		if slot == "Stem" then
			return CF.new(0, 0.05 * salute, 0) * CF.Angles(0, -0.31 * salute, 0)
		elseif slot == "Limbs" then
			return CF.Angles(0, -0.17 * salute, 0.55 * salute)
		elseif slot == "Hat" then
			return CF.new(0, 0.04 * salute, 0) * CF.Angles(0, 0, 0.21 * salute)
		end
	end

	local spinBoost = if speciesId == "PimentTurbo" or speciesId == "MaisPopcorn" then 1.45 else 1.0
	if slot == "Base" then
		return CF.new(0, 0.12 * jump, 0)
	elseif slot == "Stem" then
		return CF.new(0, 0.08 * jump, 0) * CF.Angles(0, sway * 0.14 * spinBoost, 0.06 * sway)
	elseif slot == "Core" then
		local prideTilt = if speciesId == "DioneeCroqueuse" then -0.18 else -0.06
		return CF.new(0, 0.05 * jump, 0) * CF.Angles(0, sway * 0.12 * spinBoost, prideTilt * jump)
	elseif slot == "Limbs" then
		return CF.Angles(sway * 0.18 * spinBoost, 0, 0.26 * jump)
	elseif slot == "Hat" then
		return CF.new(0, 0.11 * jump, 0) * CF.Angles(0, 0, -0.16 * sway * spinBoost)
	end
	return CF.identity
end

--- 10) Attack / Special / Anticipation : délégation directe à l'enveloppe avec retour exact.
function PlantAdditiveStatesV2.ComputeActionOffset(
	speciesId: string,
	slot: OrganSlot,
	actionKind: string?,
	elapsedSec: number,
	shotIndex: number?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	if actionKind ~= "Attack" and actionKind ~= "Special" and actionKind ~= "Anticipation" then
		return CF.identity
	end
	if actionKind == "Anticipation" then
		local prof = PlantAnimProfilesV2.GetProfile(speciesId)
		local antSec = PlantAnimProfilesV2.BASE_ANTICIPATION_SEC * prof.anticipationScale
		if elapsedSec >= antSec then
			return CF.identity
		end
	end
	local baseCF = PlantAnimProfilesV2.SampleAttackEnvelope(speciesId, slot, elapsedSec, shotIndex, lockHeadToCore)
	if actionKind == "Special" and elapsedSec > 0 then
		local prof = PlantAnimProfilesV2.GetProfile(speciesId)
		local totalDur = (PlantAnimProfilesV2.BASE_ANTICIPATION_SEC * prof.anticipationScale)
			+ PlantAnimProfilesV2.RECOIL_DURATION_SEC
		if elapsedSec < totalDur then
			return CF.identity:Lerp(baseCF, 1.18)
		end
	end
	return baseCF
end

--- 11) PDeath (NOUVEAU contrat 0.42 s) : flétrissement + tassement squash-wilt sur clone détaché.
--- Compatible avec `:Destroy()` serveur immédiat : 0 Motor6D actif, 0 ScaleTo.
function PlantAdditiveStatesV2.ComputePDeathDetachPose(
	elapsedSec: number,
	speciesId: string,
	lockHeadToCore: boolean?
): PDeathPoseFrame
	local CF = getCF()
	local dur = PlantAdditiveStatesV2.DURATIONS.PDeath
	local u = math.clamp(elapsedSec / dur, 0, 1)
	local slump = u * u
	local wiltSpin = math.sin(u * math.pi * 0.75) * 0.28
	local heavyMult = if speciesId == "RafflesiaToxique" or speciesId == "DioneeCroqueuse" then 1.15 else 1.0

	local offsets: { [OrganSlot]: any } = {
		Base = CF.new(0, -0.08 * slump, 0) * CF.Angles(0, 0, 0.08 * slump),
		Stem = CF.new(-0.08 * slump, -0.42 * slump * heavyMult, 0) * CF.Angles(0, wiltSpin * 0.5, 0.45 * slump),
		Limbs = CF.new(0, -0.52 * slump, 0) * CF.Angles(0.35 * slump, wiltSpin, 0.55 * slump),
		Core = CF.new(-0.14 * slump, -0.68 * slump * heavyMult, 0)
			* CF.Angles(0.18 * slump, -wiltSpin * 0.4, 0.62 * slump),
		Head = if lockHeadToCore ~= false
			then CF.identity
			else CF.new(0, -0.10 * slump, 0) * CF.Angles(0, 0, 0.22 * slump),
		Hat = CF.new(-0.18 * slump, -0.48 * slump + math.sin(u * math.pi) * 0.14, 0)
			* CF.Angles(0.28 * slump, wiltSpin * 1.4, -0.52 * slump),
	}

	local fade = if u < 0.60 then 0 else math.clamp((u - 0.60) / 0.40, 0, 1)

	return {
		organOffsets = offsets,
		fadeTransparency = fade,
		cleanupReady = elapsedSec >= PlantAdditiveStatesV2.DURATIONS.PDeathCleanup,
	}
end

--- Combine proprement tous les offsets additifs actifs pour un organe donné.
--- Lorsque tous les minuteurs sont expirés (`now >= until`), retourne EXACTEMENT `CFrame.identity`.
function PlantAdditiveStatesV2.ComputeTotalAdditiveOffset(snapshot: PlantStateSnapshot, slot: OrganSlot): any
	local CF = getCF()
	local lockHead = snapshot.lockHeadToCore ~= false
	if slot == "Head" and lockHead then
		return CF.identity
	end

	local now = snapshot.now
	local seed = snapshot.seedPhase or 0
	local sp = snapshot.speciesId
	local total = CF.identity

	if snapshot.appearUntil then
		total = total * PlantAdditiveStatesV2.ComputeAppearOffset(slot, now, snapshot.appearUntil, sp, lockHead)
	end
	if snapshot.moveUntil then
		total = total * PlantAdditiveStatesV2.ComputeMoveOffset(slot, now, snapshot.moveUntil, sp, lockHead)
	end
	if snapshot.isSlowed == true then
		total = total * PlantAdditiveStatesV2.ComputeSlowOffset(slot, now, seed, true, sp, lockHead)
	end
	if snapshot.healUntil then
		total = total * PlantAdditiveStatesV2.ComputeHealOffset(slot, now, snapshot.healUntil, sp, lockHead)
	end
	if snapshot.juiceBoostUntil then
		total = total * PlantAdditiveStatesV2.ComputeJBOffset(slot, now, seed, snapshot.juiceBoostUntil, sp, lockHead)
	end
	if snapshot.chewUntil then
		total = total * PlantAdditiveStatesV2.ComputeChewSlotOffset(sp, slot, now, snapshot.chewUntil, lockHead)
	end
	if snapshot.stunUntil then
		total = total * PlantAdditiveStatesV2.ComputeStunOffset(slot, now, seed, snapshot.stunUntil)
	end
	if snapshot.hitUntil then
		total = total * PlantAdditiveStatesV2.ComputeHitOffset(slot, now, snapshot.hitUntil)
	end
	if snapshot.victoryUntil then
		total = total * PlantAdditiveStatesV2.ComputeVictoryOffset(sp, slot, now, seed, snapshot.victoryUntil, lockHead)
	end
	if snapshot.actionKind and snapshot.actionKind ~= "None" then
		total = total
			* PlantAdditiveStatesV2.ComputeActionOffset(
				sp,
				slot,
				snapshot.actionKind,
				snapshot.actionElapsed or 0,
				snapshot.shotIndex,
				lockHead
			)
	end

	return total
end

return PlantAdditiveStatesV2
