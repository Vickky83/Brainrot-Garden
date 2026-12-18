--!strict
--[[
	================================================================================
	JuiceConfig.luau — Profils Comparatifs VFX & Animations ("Juice") A / B / N5
	================================================================================
	NOTE : Module partagé lu exclusivement côté client (0 trafic réseau).

	Rôle dans Brainrot Garden :
	  - Centralise les 3 profils comparatifs du test VFX & animations :
	      * "A"  : Version A (baseline actuelle améliorée, propre et lisible).
	      * "B"  : Version B (cible Niveau 4 : « abusé contrôlé », vivant, drôle
	               et lisible sur mobile sans saturation).
	      * "L5" : Aperçu Niveau 5 (« chaos total », référence haute pour valider
	               que le Niveau 4 reste optimal en jeu réel).
	  - Compose proprement chaque profil avec le réglage de qualité VFX
	    ("Eleve" | "Leger") via `JuiceConfig.GetEffectiveProfile(mode, quality)`,
	    tout en conservant l'identité de la Version B même en mode "Leger".
	  - Notifie les modules abonnés (`OnModeChanged`) lors d'un basculement à la volée.
	================================================================================
]]

export type JuiceMode = "A" | "B" | "L5"
export type VFXQualityMode = "Eleve" | "Leger"

export type JuiceProfile = {
	mode: JuiceMode,
	displayName: string,
	shortLabel: string,
	-- Plantes (Motor6D.C0 additif + projectiles)
	plantAnticipationSec: number,
	plantSquashIntensity: number,
	plantRecoilIntensity: number,
	hatFollowThroughLag: number,
	-- Zombies (Armature additif + tint SurfaceAppearance.Color court sans Highlight)
	zombieFlinchIntensity: number,
	zombieHitFlashAlpha: number,
	zombieHitFlashSec: number,
	zombieDeathPopScale: number,
	-- Particules, anneaux, popups & shake
	particleCountMult: number,
	particleSizeMult: number,
	allowGroundRingNormalShot: boolean,
	damagePopScale: number,
	rewardPopBounceMult: number,
	orbArcPopHeight: number,
	hudBadgePulseScale: number,
	maxConcurrentVFX: number,
	maxFloatingBillboards: number,
	-- Shake & Vignette UNIQUEMENT sur très gros impacts (Boss / Bomba X)
	bossShakeMult: number,
	allowBigExplosionShake: boolean,
	bossVignettePeakAlpha: number,
	-- Herbes & Labo 3D
	weedHoldAnticipation: boolean,
	weedEjectSpinIntensity: number,
	labSquashAndBurst: number,
	-- Audio Étape 34 (variation dynamique dans les limites du pool 24 3D / 8 2D)
	audioPitchJitter: number,
	audioJuiceGainMult: number,
}

type ModeListener = (newMode: JuiceMode, profile: JuiceProfile) -> ()

local JuiceConfig = {}

-- Mode initial par défaut verrouillé sur Niveau 4 (« abusé contrôlé » = Version B ★)
-- Le basculeur comparatif A / B ★ / N5 (et F8) reste disponible pour comparaison si besoin
JuiceConfig.DEFAULT_MODE = "B" :: JuiceMode

-- Ordre de cyclage du basculeur UI et du raccourci F8
JuiceConfig.MODE_ORDER = { "A", "B", "L5" } :: { JuiceMode }

local PROFILES: { [JuiceMode]: JuiceProfile } = {
	A = {
		mode = "A",
		displayName = "Version A — Propre",
		shortLabel = "A",
		plantAnticipationSec = 0.00,
		plantSquashIntensity = 0.20,
		plantRecoilIntensity = 0.35,
		hatFollowThroughLag = 0.25,
		zombieFlinchIntensity = 0.25,
		zombieHitFlashAlpha = 0.00,
		zombieHitFlashSec = 0.00,
		zombieDeathPopScale = 0.35,
		particleCountMult = 0.65,
		particleSizeMult = 0.85,
		allowGroundRingNormalShot = false,
		damagePopScale = 0.00,
		rewardPopBounceMult = 0.60,
		orbArcPopHeight = 0.60,
		hudBadgePulseScale = 1.14,
		maxConcurrentVFX = 120,
		maxFloatingBillboards = 28,
		bossShakeMult = 0.65,
		allowBigExplosionShake = false,
		bossVignettePeakAlpha = 0.00,
		weedHoldAnticipation = false,
		weedEjectSpinIntensity = 0.00,
		labSquashAndBurst = 0.25,
		audioPitchJitter = 0.03,
		audioJuiceGainMult = 0.95,
	},
	B = {
		mode = "B",
		displayName = "Version B ★ (Niv. 4)",
		shortLabel = "B ★",
		plantAnticipationSec = 0.055,
		plantSquashIntensity = 1.00,
		plantRecoilIntensity = 1.00,
		hatFollowThroughLag = 1.00,
		zombieFlinchIntensity = 1.00,
		zombieHitFlashAlpha = 0.62,
		zombieHitFlashSec = 0.075,
		zombieDeathPopScale = 1.00,
		particleCountMult = 1.00,
		particleSizeMult = 1.05,
		allowGroundRingNormalShot = false,
		damagePopScale = 1.00,
		rewardPopBounceMult = 1.00,
		orbArcPopHeight = 2.20,
		hudBadgePulseScale = 1.26,
		maxConcurrentVFX = 120,
		maxFloatingBillboards = 28,
		bossShakeMult = 1.00,
		allowBigExplosionShake = true,
		bossVignettePeakAlpha = 0.24,
		weedHoldAnticipation = true,
		weedEjectSpinIntensity = 1.00,
		labSquashAndBurst = 1.00,
		audioPitchJitter = 0.08,
		audioJuiceGainMult = 1.05,
	},
	L5 = {
		mode = "L5",
		displayName = "N5 (Niv. 5 Chaos)",
		shortLabel = "N5",
		plantAnticipationSec = 0.08,
		plantSquashIntensity = 1.75,
		plantRecoilIntensity = 1.80,
		hatFollowThroughLag = 1.65,
		zombieFlinchIntensity = 1.80,
		zombieHitFlashAlpha = 0.88,
		zombieHitFlashSec = 0.11,
		zombieDeathPopScale = 1.65,
		particleCountMult = 2.10,
		particleSizeMult = 1.45,
		allowGroundRingNormalShot = true,
		damagePopScale = 1.45,
		rewardPopBounceMult = 1.55,
		orbArcPopHeight = 3.60,
		hudBadgePulseScale = 1.42,
		maxConcurrentVFX = 120,
		maxFloatingBillboards = 28,
		bossShakeMult = 1.85,
		allowBigExplosionShake = true,
		bossVignettePeakAlpha = 0.40,
		weedHoldAnticipation = true,
		weedEjectSpinIntensity = 1.90,
		labSquashAndBurst = 1.80,
		audioPitchJitter = 0.16,
		audioJuiceGainMult = 1.15,
	},
}

local _currentMode: JuiceMode = JuiceConfig.DEFAULT_MODE
local _listeners: { ModeListener } = {}

-- Valide et normalise un mode JuiceMode avec repli sur DEFAULT_MODE
local function normalizeMode(mode: any): JuiceMode
	if mode == "A" or mode == "B" or mode == "L5" then
		return mode
	end
	return JuiceConfig.DEFAULT_MODE
end

--- Retourne le mode Juice actuellement sélectionné ("A" | "B" | "L5").
function JuiceConfig.GetMode(): JuiceMode
	return _currentMode
end

--- Change le mode Juice actif côté client et notifie tous les contrôleurs abonnés.
function JuiceConfig.SetMode(mode: JuiceMode): ()
	if mode ~= "A" and mode ~= "B" and mode ~= "L5" then
		return
	end
	if _currentMode == mode then
		return
	end
	_currentMode = mode
	local snapshot = JuiceConfig.GetProfile(mode)
	for _, listener in ipairs(table.clone(_listeners)) do
		pcall(listener, mode, table.clone(snapshot))
	end
end

--- Fait tourner le mode actif dans l'ordre A -> B -> L5 -> A et retourne le nouveau mode.
function JuiceConfig.CycleMode(): JuiceMode
	local nextMode: JuiceMode
	if _currentMode == "A" then
		nextMode = "B"
	elseif _currentMode == "B" then
		nextMode = "L5"
	else
		nextMode = "A"
	end
	JuiceConfig.SetMode(nextMode)
	return nextMode
end

--- Retourne une copie du profil brut demandé (ou du mode actif si `mode == nil`).
function JuiceConfig.GetProfile(mode: JuiceMode?): JuiceProfile
	local resolved = normalizeMode(mode or _currentMode)
	return table.clone(PROFILES[resolved])
end

--- Compose le profil Juice demandé avec la qualité VFX ("Eleve" | "Leger") pour mobile.
--- En mode "Leger", l'identité B (anticipation, recul, sursaut, chiffres pop, anneau Boss,
--- audio sync) est préservée tout en réduisant particules, billboards et en coupant le shake.
function JuiceConfig.GetEffectiveProfile(mode: JuiceMode?, quality: VFXQualityMode?): JuiceProfile
	local profile = JuiceConfig.GetProfile(mode)
	if quality == "Leger" then
		profile.particleCountMult *= 0.48
		profile.particleSizeMult *= 0.90
		profile.bossShakeMult = 0
		profile.allowBigExplosionShake = false
		profile.bossVignettePeakAlpha = math.min(profile.bossVignettePeakAlpha, 0.14)
		profile.maxConcurrentVFX = 60
		profile.maxFloatingBillboards = 14
	else
		profile.maxConcurrentVFX = 120
		profile.maxFloatingBillboards = 28
	end
	return profile
end

--- Abonne un callback au changement de mode Juice. Retourne une fonction de désabonnement.
function JuiceConfig.OnModeChanged(cb: ModeListener): () -> ()
	table.insert(_listeners, cb)
	local disconnected = false
	return function()
		if disconnected then
			return
		end
		disconnected = true
		local idx = table.find(_listeners, cb)
		if idx then
			table.remove(_listeners, idx)
		end
	end
end

return JuiceConfig
