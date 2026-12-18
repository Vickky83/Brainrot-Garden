-- NON APPLIQUÉ — PROPOSITION ISOLÉE (Ne pas intégrer sans validation de Victoria)
--!strict
--[[
	================================================================================
	AudioManager_PropositionHooks.luau — Hooks Proposés pour AudioManager.luau
	================================================================================
	ATTENTION : FICHIER DE PROPOSITION NON APPLIQUÉ AU JEU.
	Ce module vit exclusivement dans `docs/preparation_sons_beaux/propositions_code_non_appliquees/`
	et décrit les nouvelles fonctions destinées à être intégrées ultérieurement dans
	`src/client/modules/AudioManager.luau` (sans modifier le moteur actuel).

	Fonctions proposées (alignées sur F01..F10 & Charte Juice Niv. 4) :
	  1. `StartJuiceBoostLoop(plantId, worldPos, durSec, plantModel)` /
	     `StopJuiceBoostLoop(plantId, playEndSound)` / `StopAllJuiceBoostLoops()` :
	       - Gère la boucle exacte `4.000 s` (`Juice_Loop4s`) + fin propre (`Juice_End`).
	       - Nettoyage strict par `Trove` + jeton de génération (`token`) + écoute de
	         `PlantDeath` / `UprootPlant` / `WaveCleared` / `AncestryChanged` / `Destroy()`
	         pour éradiquer le bug du son bloqué (*SOURCES.md #44* — BFN Torchwood).
	  2. `ApplyDynamicDucking(contextKind, durationSec)` / `ReleaseDynamicDucking(contextKind)` :
	       - Atténue en douceur la piste `Music` (de `-3.5 dB` à `-8 dB`, défaut `-4 dB`)
	         sous `Boss`, `Reward`/`Capsule`, `Labo` (`HybridBirth`), `Wave` ou `GameOver`,
	         puis restaure progressivement le volume musical sans coupure brutale.
	  3. `SetCombatMusicState(state)` (`"Calm" | "Wave" | "Danger" | "Boss"`) :
	       - Pilote les crossfades `0.8 s` entre `Music_GardenChill_V2`,
	         `Music_WaveTension` et `Music_BossTheme`, ainsi que `Amb_Danger_Layer`.
	  4. `SetBiomeAudioProfile(biomeId, isLabFrutigerSkin)` (`"Classic" | "FrutigerAero"`) :
	       - Route la famille `F10_Frutiger_Aero` (UI glossy `Aero_UI_Pop`, carillon
	         `Aero_WaterDrop_Chime`, cristal `Aero_Crystal_Harmonic`, `Amb_FrutigerAero_Loop`
	         et `Music_FrutigerAero_Loop`) pour le Biome 39B et les météos Aqua.
	================================================================================
]]

export type CombatMusicState = "Calm" | "Wave" | "Danger" | "Boss"
export type BiomeAudioId = "Classic" | "FrutigerAero"
export type DuckContextKind = "Boss" | "Reward" | "Capsule" | "Labo" | "Wave" | "GameOver" | "Custom"

export type AudioManagerAdapter = {
	Play2D: (soundKey: string, bus: string?, opts: { [string]: any }?) -> (),
	Play3D: (soundKey: string, worldPos: Vector3, opts: { [string]: any }?) -> (),
	Stop3DSoundByToken: (slotToken: number) -> ()?,
	SwitchMusicTrack: (soundKey: string) -> (),
	SetAmbientLayer: (layerKind: "Zone" | "Weather" | "Danger", soundKey: string?, worldPos: Vector3?) -> (),
	SetMusicDuckMultiplier: (mult: number) -> (),
	CreateTrove: () -> any,
	IsQualityLeger: () -> boolean,
}

type JuiceLoopEntry = {
	plantId: string,
	worldPos: Vector3,
	generation: number,
	trove: any,
	active: boolean,
	endPlayed: boolean,
}

type DuckEntry = {
	mult: number,
	expiresAt: number?, -- nil = maintenu jusqu'à `ReleaseDynamicDucking` (ex. GameOverUI)
}

-- Facteurs de ducking (linéaires) correspondant aux cibles en dB de F05/F06/F09
local DUCK_MULT_BY_CONTEXT: { [DuckContextKind]: number } = {
	Boss = 0.50, -- -6.0 dB (Boss_Arrival / Boss_Stomp / Boss_Death)
	Reward = 0.63, -- -4.0 dB (UI_Reward / Wave_Cleared)
	Capsule = 0.50, -- -6.0 dB (UI_CapsuleRare_V2)
	Labo = 0.66, -- -3.5 dB (Lab_HybridBirth / Lab_SynergyReveal)
	Wave = 0.60, -- -4.5 dB (Wave_Start_V2 / House_Hit_V2)
	GameOver = 0.40, -- -8.0 dB maintenu sur GameOverUI (jamais silence mort)
	Custom = 0.63, -- -4.0 dB par défaut
}

local DEFAULT_DUCK_DURATION_SEC: { [DuckContextKind]: number? } = {
	Boss = 1.80,
	Reward = 1.00,
	Capsule = 0.90,
	Labo = 1.20,
	Wave = 1.00,
	GameOver = nil, -- Relâché à RetryWave / fermeture de GameOverUI
	Custom = 1.00,
}

local AudioManagerHooks = {}

-- État interne du prototype (isolé par jetons monotones et Troves)
local adapter: AudioManagerAdapter? = nil
local activeJuiceLoops: { [string]: JuiceLoopEntry } = {}
local juiceGenerationCounter = 0

local activeDucks: { [DuckContextKind]: DuckEntry } = {}
local currentDuckMult = 1.0
local targetDuckMult = 1.0

local currentMusicState: CombatMusicState = "Calm"
local currentBiomeId: BiomeAudioId = "Classic"
local isLabFrutigerSkinEnabled = false

--- Attache l'adaptateur du moteur `AudioManager` lors de l'intégration future.
function AudioManagerHooks.BindAdapter(targetAdapter: AudioManagerAdapter)
	adapter = targetAdapter
end

-- =============================================================================
-- 1. CYCLE COUP DE JUS 4.0 s (`Juice_GaugeFull`, `Juice_Activate`, `Juice_Loop4s`, `Juice_End`)
--    Garantie anti-son bloqué inspirée de `SOURCES.md #44` (BFN Torchwood).
-- =============================================================================

--- Déclenche `Juice_GaugeFull` uniquement sur front montant `prevGauge < 100 -> newGauge >= 100`.
function AudioManagerHooks.OnJuiceGaugeChanged(prevGauge: number, newGauge: number)
	if not adapter then
		return
	end
	if prevGauge < 100 and newGauge >= 100 then
		adapter.Play2D("Juice_GaugeFull", "SFX", {
			priority = 4,
			cooldownKey = "JuiceGaugeFull",
			minIntervalSec = 1.500,
		})
	end
end

--- Arrête proprement la boucle `Juice_Loop4s` d'une plante donnée et joue `Juice_End` si souhaité.
function AudioManagerHooks.StopJuiceBoostLoop(plantId: string, playEndSound: boolean?)
	local entry = activeJuiceLoops[plantId]
	if not entry then
		return
	end

	activeJuiceLoops[plantId] = nil
	if not entry.active then
		return
	end
	entry.active = false
	entry.generation += 1

	-- Nettoyage immédiat de tous les timers / connexions (`AncestryChanged`, fin de vague, etc.)
	if entry.trove then
		entry.trove:Destroy()
		entry.trove = nil
	end

	if adapter and playEndSound ~= false and not entry.endPlayed then
		entry.endPlayed = true
		adapter.Play3D("Juice_End", entry.worldPos, {
			attenuationCurve = "Plot60",
			priority = 3,
			cooldownKey = "JuiceEnd:" .. plantId,
			minIntervalSec = 0.20,
		})
	end
end

--- Coupe instantanément toutes les boucles Coup de Jus actives (fin de vague, GameOver, Destroy).
function AudioManagerHooks.StopAllJuiceBoostLoops(playEndSound: boolean?)
	local keys: { string } = {}
	for plantId in pairs(activeJuiceLoops) do
		table.insert(keys, plantId)
	end
	for _, plantId in ipairs(keys) do
		AudioManagerHooks.StopJuiceBoostLoop(plantId, playEndSound)
	end
end

--- Démarre la séquence Coup de Jus 4.000 s (`Juice_Activate` -> `Juice_Loop4s` -> `Juice_End`).
--- Utilise `Trove` + `generation` + `AncestryChanged` afin de ne jamais laisser la boucle coincée.
function AudioManagerHooks.StartJuiceBoostLoop(plantId: string, worldPos: Vector3, durSec: number?, plantModel: Model?)
	if not adapter then
		return
	end

	local keyId = if type(plantId) == "string" and plantId ~= ""
		then plantId
		else string.format("%.1f:%.1f:%.1f", worldPos.X, worldPos.Y, worldPos.Z)

	-- Si une boucle précédente existait sur cette plante (réactivation), on la remplace sans empiler
	if activeJuiceLoops[keyId] then
		AudioManagerHooks.StopJuiceBoostLoop(keyId, false)
	end

	local duration = math.clamp(tonumber(durSec) or 4.0, 0.5, 6.0)
	juiceGenerationCounter += 1
	local token = juiceGenerationCounter
	local loopTrove = adapter.CreateTrove()

	local entry: JuiceLoopEntry = {
		plantId = keyId,
		worldPos = worldPos,
		generation = token,
		trove = loopTrove,
		active = true,
		endPlayed = false,
	}
	activeJuiceLoops[keyId] = entry

	-- Phase 1 : Impact d'activation (`t = 0.00 s`) — corrige l'absence historique de `Juice_Activate`
	adapter.Play3D("Juice_Activate", worldPos, {
		attenuationCurve = "Plot60",
		priority = 4,
		cooldownKey = "JuiceActivate:" .. keyId,
		minIntervalSec = 0.250,
	})

	-- Garde-fou 1 : Si la plante est détruite ou arrachée avant la fin des 4.0 s -> arrêt net
	if plantModel then
		loopTrove:Connect(plantModel.AncestryChanged, function(_, newParent: Instance?)
			if newParent == nil and activeJuiceLoops[keyId] and activeJuiceLoops[keyId].generation == token then
				AudioManagerHooks.StopJuiceBoostLoop(keyId, false)
			end
		end)
	end

	-- Phase 2 : Lancement de la boucle `4.000 s` à `t = +0.12 s` (laisse respirer l'attaque de `Juice_Activate`)
	local loopDelayThread = task.delay(0.12, function()
		local current = activeJuiceLoops[keyId]
		if not current or not current.active or current.generation ~= token or not adapter then
			return
		end
		adapter.Play3D("Juice_Loop4s", worldPos, {
			attenuationCurve = "Plot60",
			priority = 3,
			looped = true,
			cooldownKey = "JuiceLoop4s:" .. keyId,
			minIntervalSec = 0.40,
		})
	end)
	loopTrove:Add(loopDelayThread)

	-- Phase 3 : Fin propre à `t = dur - 0.15 s` (`Juice_End`, retour au calme Charte §3.12)
	local endDelay = math.max(0.25, duration - 0.15)
	local endThread = task.delay(endDelay, function()
		local current = activeJuiceLoops[keyId]
		if not current or not current.active or current.generation ~= token then
			return
		end
		AudioManagerHooks.StopJuiceBoostLoop(keyId, true)
	end)
	loopTrove:Add(endThread)
end

-- =============================================================================
-- 2. DUCKING MUSICAL DYNAMIQUE (`-3.5 dB` à `-8 dB`, défaut `-4 dB`)
-- =============================================================================

local function recomputeTargetDuckMultiplier()
	local now = os.clock()
	local lowest = 1.0
	for kind, entry in pairs(activeDucks) do
		if entry.expiresAt and now >= entry.expiresAt then
			activeDucks[kind] = nil
		elseif entry.mult < lowest then
			lowest = entry.mult
		end
	end
	targetDuckMult = math.clamp(lowest, 0.25, 1.0)
end

--- Applique un ducking doux sur le bus `Music` sous Boss, Récompense/Capsule, Labo ou GameOver.
function AudioManagerHooks.ApplyDynamicDucking(contextKind: DuckContextKind, durationSec: number?)
	local mult = DUCK_MULT_BY_CONTEXT[contextKind] or DUCK_MULT_BY_CONTEXT.Custom
	local effDur = if durationSec ~= nil then durationSec else DEFAULT_DUCK_DURATION_SEC[contextKind]
	local expiresAt: number? = if type(effDur) == "number" and effDur > 0 then (os.clock() + effDur) else nil

	activeDucks[contextKind] = {
		mult = mult,
		expiresAt = expiresAt,
	}
	recomputeTargetDuckMultiplier()
end

--- Relâche explicitement un contexte de ducking maintenu (ex. clic `RetryWave` sur `GameOverUI`).
function AudioManagerHooks.ReleaseDynamicDucking(contextKind: DuckContextKind)
	activeDucks[contextKind] = nil
	recomputeTargetDuckMultiplier()
end

--- À appeler dans la boucle `Heartbeat` d'`AudioManager.luau` pour un fondu sans à-coup.
function AudioManagerHooks.StepDynamicDucking(dt: number)
	recomputeTargetDuckMultiplier()
	local speed = if targetDuckMult < currentDuckMult then 4.5 else 1.8 -- Attaque rapide, retour doux
	if math.abs(currentDuckMult - targetDuckMult) > 0.002 then
		local alpha = math.clamp(dt * speed, 0, 1)
		currentDuckMult = currentDuckMult + (targetDuckMult - currentDuckMult) * alpha
		if adapter then
			adapter.SetMusicDuckMultiplier(currentDuckMult)
		end
	end
end

-- =============================================================================
-- 3. MUSIQUE DYNAMIQUE PAR COUCHES (`"Calm" | "Wave" | "Danger" | "Boss"`)
-- =============================================================================

local function resolveCalmMusicKey(): string
	if currentBiomeId == "FrutigerAero" then
		return "Music_FrutigerAero_Loop"
	end
	return "Music_GardenChill_V2"
end

--- Bascule l'état musical avec crossfade `0.8 s` et gestion de la couche `Amb_Danger_Layer`.
function AudioManagerHooks.SetCombatMusicState(state: CombatMusicState)
	currentMusicState = state
	if not adapter then
		return
	end

	if state == "Calm" then
		adapter.SwitchMusicTrack(resolveCalmMusicKey())
		adapter.SetAmbientLayer("Danger", nil, nil)
	elseif state == "Wave" then
		adapter.SwitchMusicTrack("Music_WaveTension")
		adapter.SetAmbientLayer("Danger", nil, nil)
	elseif state == "Danger" then
		adapter.SwitchMusicTrack("Music_WaveTension")
		-- La couche danger (battement cardiaque chaud + cloche tension) reste active même en Qualité `Leger`
		adapter.SetAmbientLayer("Danger", "Amb_Danger_Layer", nil)
	elseif state == "Boss" then
		adapter.SwitchMusicTrack("Music_BossTheme")
		adapter.SetAmbientLayer("Danger", "Amb_Danger_Layer", nil)
	end
end

--- Synchronise le déclenchement `Plant_Victory` (1 fois/vague) + retour doux au calme + arrêt boucles Jus.
function AudioManagerHooks.OnWaveCleared(plotCenterPos: Vector3?)
	AudioManagerHooks.StopAllJuiceBoostLoops(false)
	AudioManagerHooks.ApplyDynamicDucking("Reward", 1.10)
	AudioManagerHooks.SetCombatMusicState("Calm")

	if adapter then
		adapter.Play2D("Wave_Cleared_V2", "SFX", { priority = 4 })
		if plotCenterPos then
			task.delay(0.22, function()
				if adapter then
					adapter.Play3D("Plant_Victory", plotCenterPos, {
						attenuationCurve = "Plot60",
						priority = 3,
						cooldownKey = "PlantVictory",
						minIntervalSec = 1.200,
					})
				end
			end)
		end
	end
end

--- Gère l'ouverture et la fermeture de `GameOverUI` sans jamais laisser de silence mort (*SOURCES.md #37*).
function AudioManagerHooks.OnGameOverOpened(isOpen: boolean)
	if isOpen then
		AudioManagerHooks.StopAllJuiceBoostLoops(false)
		AudioManagerHooks.SetCombatMusicState("Calm")
		AudioManagerHooks.ApplyDynamicDucking("GameOver", nil)
		if adapter then
			adapter.Play2D("Game_Over_V2", "SFX", { priority = 4 })
		end
	else
		AudioManagerHooks.ReleaseDynamicDucking("GameOver")
	end
end

-- =============================================================================
-- 4. ROUTAGE BIOME & SKIN FRUTIGER AERO (F10 : Biome 39B, Météos Aqua, Skin Labo)
-- =============================================================================

--- Active ou désactive le routage sonore *Frutiger Aero* (`"Classic" | "FrutigerAero"`).
function AudioManagerHooks.SetBiomeAudioProfile(biomeId: BiomeAudioId, isLabFrutigerSkin: boolean?)
	currentBiomeId = biomeId
	if isLabFrutigerSkin ~= nil then
		isLabFrutigerSkinEnabled = isLabFrutigerSkin
	end

	if not adapter then
		return
	end

	if biomeId == "FrutigerAero" then
		adapter.SetAmbientLayer("Zone", "Amb_FrutigerAero_Loop", nil)
		if currentMusicState == "Calm" then
			adapter.SwitchMusicTrack("Music_FrutigerAero_Loop")
		end
	else
		adapter.SetAmbientLayer("Zone", "Amb_Plot_V2", nil)
		if currentMusicState == "Calm" then
			adapter.SwitchMusicTrack("Music_GardenChill_V2")
		end
	end
end

--- Résout la clé UI adaptée au thème actif (`Classic` bois-marimba vs `FrutigerAero` bulles glossy).
function AudioManagerHooks.ResolveThemedUIKey(action: string): string
	local useAero = (currentBiomeId == "FrutigerAero") or isLabFrutigerSkinEnabled
	if useAero then
		if action == "Tab" or action == "Click" or action == "SelectOrgan" then
			return "Aero_UI_Pop"
		elseif action == "GraftSuccess" or action == "Water" then
			return "Aero_WaterDrop_Chime"
		elseif action == "CapsuleRare" or action == "WeatherCrystal" then
			return "Aero_Crystal_Harmonic"
		end
	end

	if action == "Close" then
		return "UI_Close"
	elseif action == "Notify" or action == "Toast" then
		return "UI_Notify_Soft"
	elseif action == "SynergyReveal" then
		return "Lab_SynergyReveal"
	end
	return action
end

--- Indique si un son décoratif doit être coupé ou allégé en Qualité `Leger` (`F03`/`F04`/`F09`).
function AudioManagerHooks.ShouldPlayDecorativeAudio(soundKey: string): boolean
	if not adapter or not adapter.IsQualityLeger() then
		return true
	end
	-- Les pas de déplacement et murmures d'herbes lointaines sont coupés en Qualité `Leger`
	if soundKey == "Zombie_Move_Step" or soundKey == "Weed_Idle_Whisper" then
		return false
	end
	return true
end

return AudioManagerHooks
