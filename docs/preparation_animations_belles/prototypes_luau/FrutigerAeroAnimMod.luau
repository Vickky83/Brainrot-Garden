--!strict
--[[
	================================================================================
	FrutigerAeroAnimMod.luau — Modulateur Aquatique/Glossy Réversible (M2B)
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Ne modifie aucun fichier de production (`src/`).

	Rôle du module :
	  - Appliquer une couche optionnelle d'élasticité aquatique/glossy (« rebond
	    bulle amorti ») compatible à 100 % avec :
	      * les rigs Plantes 6 organes `Motor6D.C0` (sans aucun `ScaleTo`),
	      * les rigs Zombies 17 os `Bone.Transform`,
	      * les vignettes & HUD (`<= 1.26x` pulse max, 0 saturation `800×360`).
	  - Garantir deux invariants stricts :
	      1. Bornage Charte Juice Niveau 4 :
	         - Translation additionnelle <= 0.14 st
	         - Rotation additionnelle    <= 0.18 rad
	         - Pulse HUD                 <= 1.26x
	         - Micro-bulles glossy       <= 4 (Élevé) / <= 2 (Léger), transp. >= 0.42
	      2. Réversibilité totale :
	         - Si `enabled == false` ou `blendWeight <= 0`, restitue exactement
	           le CFrame d'entrée (`0` dérive).
	         - En fin d'action (`u >= 1`), s'annule exactement pour préserver le
	           retour strict à `CFrame.identity`.
	================================================================================
]]

export type MathEnv = {
	CFrame: any?,
	Vector3: any?,
	TweenInfo: any?,
}

export type AeroModOptions = {
	enabled: boolean?,
	blendWeight: number?, -- 0..1
	quality: ("Eleve" | "Leger")?,
	isActionActive: boolean?,
	actionProgressU: number?, -- 0..1
	timeSec: number?,
	seedPhase: number?,
}

export type AeroBubbleBudget = {
	maxBubbles: number,
	minTransparency: number,
	maxLifetimeSec: number,
	hudPulseScale: number,
}

local FrutigerAeroAnimMod = {}

-- Bornes strictes Charte Juice Niveau 4 & Lisibilité Mobile 800×360
FrutigerAeroAnimMod.USES_SCALE_TO = false
FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS = 0.14
FrutigerAeroAnimMod.MAX_ROTATION_RAD = 0.18
FrutigerAeroAnimMod.MAX_HUD_PULSE_SCALE = 1.26
FrutigerAeroAnimMod.MIN_BUBBLE_TRANSPARENCY = 0.42
FrutigerAeroAnimMod.MAX_BUBBLES_ELEVE = 4
FrutigerAeroAnimMod.MAX_BUBBLES_LEGER = 2

local activeCFrameLib: any = nil

function FrutigerAeroAnimMod.ConfigureEnv(env: MathEnv?): ()
	if env and env.CFrame then
		activeCFrameLib = env.CFrame
	else
		activeCFrameLib = nil
	end
end

local function getCF(): any
	return activeCFrameLib or CFrame
end

-- Enveloppe « rebond bulle amorti » s'annulant exactement en u=0 et u=1
local function bubbleSpringEnvelope(u: number): number
	local c = math.clamp(u, 0, 1)
	if c <= 0 or c >= 1 then
		return 0
	end
	local env = math.sin(c * math.pi)
	local ripple = math.sin(c * math.pi * 2.5) * math.exp(-c * 2.6)
	return math.clamp((env * 0.72 + ripple * 0.48), -1, 1)
end

--- Calcule l'offset additionnel borné sur un organe plante (`Motor6D.C0`) sans jamais casser les pivots.
--- Si `lockHeadToCore` vaut `true` sur `Head`, retourne exactement `CFrame.identity`.
function FrutigerAeroAnimMod.ComputePlantBubbleOffset(
	slot: string,
	options: AeroModOptions?,
	lockHeadToCore: boolean?
): any
	local CF = getCF()
	local opts = options or {}
	if opts.enabled == false then
		return CF.identity
	end
	local weight = math.clamp(opts.blendWeight or 1.0, 0, 1)
	if weight <= 0 then
		return CF.identity
	end
	if slot == "Head" and lockHeadToCore ~= false then
		return CF.identity
	end

	local amp = 0
	if opts.isActionActive then
		local u = opts.actionProgressU or 0
		if u <= 0 or u >= 1 then
			return CF.identity
		end
		amp = bubbleSpringEnvelope(u) * weight
	else
		local t = opts.timeSec or 0
		local seed = opts.seedPhase or 0
		amp = math.sin(t * 2.6 + seed) * 0.45 * weight
	end

	-- Plafonnement dur pour respecter les bornes mobiles (<= 0.14 st, <= 0.18 rad)
	local ty = 0
	local tx = 0
	local pitch = 0
	local roll = 0

	if slot == "Base" then
		ty = -math.abs(amp) * 0.045
	elseif slot == "Stem" then
		ty = amp * 0.075
		roll = -amp * 0.095
	elseif slot == "Core" then
		ty = amp * 0.095
		tx = amp * 0.035
		roll = -amp * 0.065
	elseif slot == "Limbs" then
		ty = amp * 0.050
		pitch = amp * 0.11
		roll = amp * 0.12
	elseif slot == "Head" then
		roll = -amp * 0.055
	elseif slot == "Hat" then
		-- Déphasage liquide doux sur le chapeau / halo
		ty = amp * 0.115
		roll = amp * 0.145
	end

	tx = math.clamp(tx, -FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS, FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS)
	ty = math.clamp(ty, -FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS, FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS)
	pitch = math.clamp(pitch, -FrutigerAeroAnimMod.MAX_ROTATION_RAD, FrutigerAeroAnimMod.MAX_ROTATION_RAD)
	roll = math.clamp(roll, -FrutigerAeroAnimMod.MAX_ROTATION_RAD, FrutigerAeroAnimMod.MAX_ROTATION_RAD)

	return CF.new(tx, ty, 0) * CF.Angles(pitch, 0, roll)
end

--- Applique la modulation sur une pose `Motor6D.C0` existante (100 % réversible si weight=0 ou disabled).
function FrutigerAeroAnimMod.ModulatePlantPose(
	basePoseCF: any,
	slot: string,
	options: AeroModOptions?,
	lockHeadToCore: boolean?
): any
	local offset = FrutigerAeroAnimMod.ComputePlantBubbleOffset(slot, options, lockHeadToCore)
	return basePoseCF * offset
end

--- Calcule la modulation aquatique compatible avec `Bone.Transform` des zombies 17 os.
function FrutigerAeroAnimMod.ComputeZombieBoneMod(
	boneName: string,
	options: AeroModOptions?
): { pitch: number, yaw: number, roll: number, upStuds: number }
	local opts = options or {}
	if opts.enabled == false then
		return { pitch = 0, yaw = 0, roll = 0, upStuds = 0 }
	end
	local weight = math.clamp(opts.blendWeight or 1.0, 0, 1)
	if weight <= 0 then
		return { pitch = 0, yaw = 0, roll = 0, upStuds = 0 }
	end

	local amp = 0
	if opts.isActionActive then
		local u = opts.actionProgressU or 0
		if u <= 0 or u >= 1 then
			return { pitch = 0, yaw = 0, roll = 0, upStuds = 0 }
		end
		amp = bubbleSpringEnvelope(u) * weight
	else
		local t = opts.timeSec or 0
		local seed = opts.seedPhase or 0
		amp = math.sin(t * 2.4 + seed) * 0.42 * weight
	end

	local pitch = 0
	local roll = 0
	local upStuds = 0
	if boneName == "Pelvis" then
		upStuds = math.clamp(
			amp * 0.08,
			-FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS,
			FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS
		)
	elseif boneName == "Spine" or boneName == "Chest" then
		pitch = math.clamp(amp * 0.07, -FrutigerAeroAnimMod.MAX_ROTATION_RAD, FrutigerAeroAnimMod.MAX_ROTATION_RAD)
	elseif boneName == "Hat" then
		roll = math.clamp(amp * 0.12, -FrutigerAeroAnimMod.MAX_ROTATION_RAD, FrutigerAeroAnimMod.MAX_ROTATION_RAD)
	end

	return {
		pitch = pitch,
		yaw = 0,
		roll = roll,
		upStuds = upStuds,
	}
end

--- Calcule le budget glossy / micro-bulles et pulse HUD borné <= 1.26x pour mobile 800×360.
function FrutigerAeroAnimMod.GetBubbleAndHudBudget(
	quality: "Eleve" | "Leger",
	requestedHudPulse: number?
): AeroBubbleBudget
	local rawPulse = requestedHudPulse or 1.20
	return {
		maxBubbles = if quality == "Leger"
			then FrutigerAeroAnimMod.MAX_BUBBLES_LEGER
			else FrutigerAeroAnimMod.MAX_BUBBLES_ELEVE,
		minTransparency = FrutigerAeroAnimMod.MIN_BUBBLE_TRANSPARENCY,
		maxLifetimeSec = 0.36,
		hudPulseScale = math.clamp(rawPulse, 1.0, FrutigerAeroAnimMod.MAX_HUD_PULSE_SCALE),
	}
end

return FrutigerAeroAnimMod
