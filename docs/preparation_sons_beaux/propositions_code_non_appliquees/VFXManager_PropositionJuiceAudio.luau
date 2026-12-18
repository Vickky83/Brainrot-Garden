-- NON APPLIQUÉ — PROPOSITION ISOLÉE (Ne pas intégrer sans validation de Victoria)
--!strict
--[[
	================================================================================
	VFXManager_PropositionJuiceAudio.luau — Synchronisation Coup de Jus 4.0 s
	================================================================================
	ATTENTION : FICHIER DE PROPOSITION NON APPLIQUÉ AU JEU.
	Ce module vit exclusivement dans `docs/preparation_sons_beaux/propositions_code_non_appliquees/`
	et montre la synchronisation exacte des 4 clés audio `F07_Coup_De_Jus_4s` :
	  1. `Juice_GaugeFull` : front montant `gauge >= 100` (`HudLayoutController.luau:2595`).
	  2. `Juice_Activate`  : déclenchement immédiat dans `playJuiceBoostAuraFX`
	                         (corrige le repli involontaire sur `Plant_Fertilize` à
	                         `VFXManager.luau:3430`).
	  3. `Juice_Loop4s`    : boucle exacte `4.000 s` démarrée à `+0.12 s` sous `Trove`
	                         et attachée au cycle de vie de `plantModel` (`SOURCES.md #44`).
	  4. `Juice_End`       : retour au calme synchronisé avec `aura.Enabled = false`
	                         (`VFXManager.luau:3471`, Charte Juice §3.12).

	Références sources :
	  - `src/client/modules/VFXManager.luau` lignes 3422–3476 (`playJuiceBoostAuraFX`)
	  - `CombatVFXBatch` événement `"JB"` (`GameConfig.JUICE_BOOST_CONFIG.durationSec = 4.0`)
	================================================================================
]]

export type CombatVFXEvent = {
	k: string?, -- "JB" pour Coup de Jus / Survoltage
	x: number?,
	y: number?,
	z: number?,
	dur: number?, -- défaut 4.0 s (`GameConfig.JUICE_BOOST_CONFIG.durationSec`)
	id: string?, -- identifiant plante (ou généré depuis worldPos)
	e: string?, -- élément génétique ("Neutre" | "Feu" | "Gel" | "Acide" | "Brainrot")
	sp: string?, -- espèce plante
	c: Color3?,
	m: Instance?, -- `plantModel`
	pModel: Instance?,
}

export type JuiceVFXCallbacks = {
	AudioConfig: any,
	AudioManager: any,
	AudioHooks: any?,
	Trove: any,
	triggerPlantJuiceAnimSafe: (worldPos: Vector3, plantModel: Model?, dur: number) -> (),
	tryAcquireBudget: (isImportant: boolean) -> boolean,
	resolveElementColor: (elem: string?, species: string?, customColor: Color3?) -> Color3,
	spawnShockRingMesh: (pos: Vector3, color: Color3, startR: number, endR: number, dur: number) -> (),
	spawnCoreFlash: (pos: Vector3, color: Color3, startS: number, endS: number, dur: number) -> (),
	createSparkleAura: (pos: Vector3, coreColor: Color3, auraColor: Color3, dur: number) -> ParticleEmitter?,
}

local VFXJuiceProposition = {}

--- Synchronisation HUD (`HudLayoutController.luau:2595`) : annonce une seule fois `100 %`.
function VFXJuiceProposition.NotifyGaugeTransition(prevGauge: number, newGauge: number, audioManager: any)
	if prevGauge < 100 and newGauge >= 100 then
		if audioManager and audioManager.Play2D then
			audioManager.Play2D("Juice_GaugeFull", "SFX", {
				priority = 4,
				cooldownKey = "JuiceGaugeFull",
				minIntervalSec = 1.500,
			})
		end
	end
end

--- Remplacement proposé pour `playJuiceBoostAuraFX(worldPos, ev)` (`VFXManager.luau:3422–3476`).
--- Synchronise : `Juice_Activate` (t = 0) -> `Juice_Loop4s` (t = 0.12s) -> `Juice_End` (t = dur - 0.15s).
function VFXJuiceProposition.PlayJuiceBoostAuraFX(worldPos: Vector3, ev: CombatVFXEvent, deps: JuiceVFXCallbacks)
	-- 1. Durée verrouillée à 4.0 s (`GameConfig.JUICE_BOOST_CONFIG.durationSec`)
	local dur = math.clamp(tonumber(ev.dur) or 4.0, 0.5, 6.0)
	local plantModel: Model? = if typeof(ev.m) == "Instance" and ev.m:IsA("Model")
		then ev.m
		elseif typeof(ev.pModel) == "Instance" and ev.pModel:IsA("Model") then ev.pModel
		else nil

	local plantId = if type(ev.id) == "string" and ev.id ~= ""
		then ev.id
		elseif plantModel then plantModel:GetFullName()
		else string.format("JB_%.1f_%.1f_%.1f", worldPos.X, worldPos.Y, worldPos.Z)

	-- 2. Animation Motor6D.C0 survoltée côté plante
	deps.triggerPlantJuiceAnimSafe(worldPos, plantModel, dur)

	-- 3. Orchestration audio 4 temps sous `Trove` (anti-boucle collée `SOURCES.md #44`)
	local fxTrove = deps.Trove.new()
	local loopStopped = false

	local function stopBoostAudio(playEndCue: boolean)
		if loopStopped then
			return
		end
		loopStopped = true
		if deps.AudioHooks and deps.AudioHooks.StopJuiceBoostLoop then
			deps.AudioHooks.StopJuiceBoostLoop(plantId, playEndCue)
		elseif playEndCue and deps.AudioConfig.GetSound("Juice_End") then
			deps.AudioManager.Play3D("Juice_End", worldPos, {
				attenuationCurve = "Plot60",
				priority = 3,
			})
		end
		fxTrove:Destroy()
	end

	-- Démarre `Juice_Activate` (t=0) + `Juice_Loop4s` (t=+0.12s) ou repli propre
	if deps.AudioHooks and deps.AudioHooks.StartJuiceBoostLoop then
		deps.AudioHooks.StartJuiceBoostLoop(plantId, worldPos, dur, plantModel)
	else
		if deps.AudioConfig.GetSound("Juice_Activate") then
			deps.AudioManager.Play3D("Juice_Activate", worldPos, {
				attenuationCurve = "Plot60",
				priority = 4,
			})
		elseif deps.AudioConfig.GetSound("Plant_Fertilize") then
			deps.AudioManager.Play3D("Plant_Fertilize", worldPos)
		end

		if deps.AudioConfig.GetSound("Juice_Loop4s") then
			fxTrove:Add(task.delay(0.12, function()
				if not loopStopped then
					deps.AudioManager.Play3D("Juice_Loop4s", worldPos, {
						attenuationCurve = "Plot60",
						priority = 3,
						looped = true,
					})
				end
			end))
		end
	end

	-- Arrêt immédiat sans son de queue si la plante est arrachée ou meurt avant la fin des 4.0 s
	if plantModel then
		fxTrove:Connect(plantModel.AncestryChanged, function(_, newParent: Instance?)
			if newParent == nil then
				stopBoostAudio(false)
			end
		end)
	end

	-- 4. VFX visuels Charte Juice Niv. 4 (anneau sol + étincelles non opaques, 0 Highlight)
	if not deps.tryAcquireBudget(true) then
		fxTrove:Add(task.delay(math.max(0.25, dur - 0.15), function()
			stopBoostAudio(true)
		end))
		return
	end

	local auraColor = deps.resolveElementColor(ev.e, ev.sp, ev.c)
	local auraCore = Color3.fromRGB(255, 250, 210)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.1), worldPos.Z)

	deps.spawnShockRingMesh(groundPos, auraColor, 0.85, 4.8, 0.38)
	deps.spawnCoreFlash(worldPos + Vector3.new(0, 1.3, 0), auraCore, 0.40, 1.65, 0.18)

	local aura = deps.createSparkleAura(worldPos + Vector3.new(0, 1.35, 0), auraCore, auraColor, dur + 0.45)

	-- 5. Fin synchronisée VFX + Audio (`dur - 0.15 s`)
	fxTrove:Add(task.delay(math.max(0.25, dur - 0.15), function()
		if aura and aura.Parent then
			aura.Enabled = false
		end
		stopBoostAudio(true)
	end))
end

--- Routeur proposé dans le dispatch `CombatVFXBatch` (`VFXManager.luau`) pour l'événement `"JB"`.
function VFXJuiceProposition.HandleCombatVFXBatchEvent(ev: CombatVFXEvent, deps: JuiceVFXCallbacks): boolean
	if ev.k ~= "JB" then
		return false
	end
	local x = tonumber(ev.x)
	local y = tonumber(ev.y)
	local z = tonumber(ev.z)
	if not x or not y or not z then
		return false
	end
	local worldPos = Vector3.new(x, y, z)
	VFXJuiceProposition.PlayJuiceBoostAuraFX(worldPos, ev, deps)
	return true
end

return VFXJuiceProposition
