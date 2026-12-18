--!strict
--[[
	================================================================================
	VFXCombatImpacts.luau — Impacts, Flashs Bouche, Traînées, Boucliers & Poussière
	================================================================================
	Rôle dans Brainrot Garden :
	  - Gère tous les effets de projectiles et de contact direct en combat :
	      * impacts acides, standards, critiques, élémentaires (`PlayImpact`),
	      * flashs de bouche multi-sockets (`PlayMuzzleFlash`),
	      * traînées `Trail` & flèches de projectiles (`attachProjectileTrail`),
	      * blocage/bris de bouclier (`playShieldBlockOrShatter`), morsure/épines
	        (`playBiteOrThornsFX`), glitch VR (`playGlitchBurstAt`), invocation
	        (`playZombieSummonFX`),
	      * poussières de sprint & saut joueur (`PlaySprintDust`, `PlayJumpDust`).
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SharedFolder = ReplicatedStorage:WaitForChild("Shared")
local VFXAssets = (require :: any)(SharedFolder:WaitForChild("VFXAssets"))
local VFXConfig = (require :: any)(SharedFolder:WaitForChild("VFXConfig"))
local VFXCore = (require :: any)(script.Parent:WaitForChild("VFXCore"))

local S = VFXCore.State
local VFXCombatImpacts = {}

function VFXCombatImpacts.playAcidImpact(worldPos: Vector3, style: any, speciesId: string?, kind: string?)
	local profile = VFXCore.getJuiceProfile()
	local acidPrimary: Color3 = style.primary or Color3.fromRGB(165, 255, 55)
	local acidCore: Color3 = style.core or Color3.fromRGB(245, 255, 170)

	-- 1) Noyau lumineux instantané (#F5FFAA)
	VFXCore.spawnCoreFlash(worldPos, acidCore, VFXCore.scaleSize(0.55), VFXCore.scaleSize(1.85), 0.18)

	-- 2) Flaque/anneau acide translucide réservé à ChampiAcide (B/N5), Crit/X ou N5 (0 anneau sur tir normal "H" d'une autre espèce)
	local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 1.15), worldPos.Z)
	local isChampiAcid = (speciesId == "ChampiAcide")
	local isCritOrBlast = (kind == "Crit" or kind == "X" or kind == "Explosion")
	if isChampiAcid and profile.mode ~= "A" then
		VFXCore.spawnAcidGroundPuddle(ringPos, acidPrimary, 0.38)
		VFXCore.spawnShockRingMesh(ringPos + Vector3.new(0, 0.02, 0), acidPrimary, 0.85, 4.4, 0.34)
	elseif isCritOrBlast or profile.allowGroundRingNormalShot == true then
		VFXCore.spawnShockRingMesh(ringPos, acidPrimary, 0.85, 4.1, 0.34)
	end

	-- 3) Ancre de particules (<= 0.45 s de durée totale)
	local _, att = VFXCore.createVFXAnchor("VFXImpact_Acide", worldPos, 0.45)

	-- 3a) Éclaboussure flipbook 4×4 (OneShot)
	local splash = Instance.new("ParticleEmitter")
	splash.Name = "AcidSplashFlipbook"
	splash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, acidCore),
		ColorSequenceKeypoint.new(0.35, acidPrimary),
		ColorSequenceKeypoint.new(1, acidPrimary),
	})
	splash.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, VFXCore.scaleSize(1.35)),
		NumberSequenceKeypoint.new(0.55, VFXCore.scaleSize(2.25)),
		NumberSequenceKeypoint.new(1, VFXCore.scaleSize(2.65)),
	})
	splash.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(0.65, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	splash.Lifetime = NumberRange.new(0.24, 0.36)
	splash.Speed = NumberRange.new(0, 0.6)
	splash.RotSpeed = NumberRange.new(-40, 40)
	splash.Rotation = NumberRange.new(0, 360)
	splash.LightEmission = 0.7
	splash.LightInfluence = 0.1
	splash.ZOffset = 0.4
	splash.Enabled = false
	VFXCore.applyFlipbookIfAvailable(splash, "AcidSplash")
	splash.Parent = att
	splash:Emit(VFXCore.scaleCount(2))

	-- 3b) Micro-bulles acides pétillantes qui rapetissent à 0 en fin de vie
	local bubbles = Instance.new("ParticleEmitter")
	bubbles.Name = "AcidMicroBubbles"
	bubbles.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, acidCore),
		ColorSequenceKeypoint.new(0.4, acidPrimary),
		ColorSequenceKeypoint.new(1, acidPrimary),
	})
	bubbles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, VFXCore.scaleSize(0.26)),
		NumberSequenceKeypoint.new(0.55, VFXCore.scaleSize(0.38)),
		NumberSequenceKeypoint.new(0.88, VFXCore.scaleSize(0.22)),
		NumberSequenceKeypoint.new(1, 0),
	})
	bubbles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.75, 0.22),
		NumberSequenceKeypoint.new(1, 1),
	})
	bubbles.Lifetime = NumberRange.new(0.20, 0.38)
	bubbles.Speed = NumberRange.new(3.5, 7.8)
	bubbles.SpreadAngle = Vector2.new(180, 180)
	bubbles.Drag = 4.5
	bubbles.Acceleration = Vector3.new(0, 5.5, 0)
	bubbles.LightEmission = 0.75
	bubbles.LightInfluence = 0.1
	bubbles.ZOffset = 0.6
	bubbles.Enabled = false
	bubbles.Parent = att
	bubbles:Emit(VFXCore.scaleCount(7))
end

-- Impact générique (Feu, Gel, Brainrot, Neutre, Crit, Explosion)
-- Règle stricte : 0 ShockRing au sol sur tir normal "H" lorsque allowGroundRingNormalShot == false
function VFXCombatImpacts.playStandardOrElementalImpact(
	worldPos: Vector3,
	style: any,
	kind: string?,
	splashRadius: number?
)
	local profile = VFXCore.getJuiceProfile()
	local isExplosion = (kind == "X" or kind == "Explosion")
	local isCrit = (kind == "Crit")
	local isNormalHit = (kind == "H" or kind == nil or kind == "")

	local coreStart = if isExplosion then 1.0 elseif isCrit then 0.7 else 0.45
	local coreEnd = if isExplosion then 3.8 elseif isCrit then 2.3 else 1.55
	local coreDur = if isExplosion then 0.24 else 0.18
	VFXCore.spawnCoreFlash(worldPos, style.core, VFXCore.scaleSize(coreStart), VFXCore.scaleSize(coreEnd), coreDur)

	-- Anneau au sol filtré : coupé sur tir normal "H" en Mode A/B ; autorisé sur Crit / X / N5
	local allowRing = isExplosion
		or isCrit
		or (not isNormalHit and profile.allowGroundRingNormalShot)
		or (isNormalHit and profile.allowGroundRingNormalShot == true)
	if allowRing then
		local ringEnd = if isExplosion then math.max(5.5, (splashRadius or 6) * 1.15) elseif isCrit then 4.6 else 3.1
		local ringPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 1.1), worldPos.Z)
		VFXCore.spawnShockRingMesh(
			ringPos,
			style.primary,
			if isExplosion then 1.2 else 0.7,
			ringEnd,
			if isExplosion then 0.38 else 0.30
		)
		if isExplosion and profile.mode ~= "A" then
			-- Double anneau interne doré/chaud pour distinguer nettement l'explosion BombaBrainrot
			VFXCore.spawnShockRingMesh(ringPos + Vector3.new(0, 0.04, 0), style.core, 0.75, ringEnd * 0.72, 0.28)
		end
	end

	if isExplosion then
		local burstScaleEnd = if profile.mode == "L5" then 3.4 else 2.35
		VFXCore.spawnImpactBurstMesh(worldPos, style.primary, 0.65, burstScaleEnd, 0.28)
		if profile.allowBigExplosionShake == true then
			local shakeInt = if profile.mode == "L5" then 0.60 else 0.28
			local shakeDur = if profile.mode == "L5" then 0.22 else 0.18
			VFXCore.triggerCameraMicroShake(worldPos, shakeDur, shakeInt)
		end
	elseif isCrit then
		VFXCore.spawnImpactBurstMesh(worldPos, style.primary, 0.42, VFXCore.scaleSize(1.45), 0.22)
	end

	local _, att = VFXCore.createVFXAnchor("VFXImpact_" .. tostring(kind or "Hit"), worldPos, 0.45)

	local burst = Instance.new("ParticleEmitter")
	burst.Name = "ImpactFlipbook"
	burst.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, style.core),
		ColorSequenceKeypoint.new(0.45, style.primary),
		ColorSequenceKeypoint.new(1, style.primary),
	})
	burst.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, VFXCore.scaleSize(if isExplosion then 2.2 else 1.1)),
		NumberSequenceKeypoint.new(0.6, VFXCore.scaleSize(if isExplosion then 3.6 else 1.85)),
		NumberSequenceKeypoint.new(1, VFXCore.scaleSize(if isExplosion then 4.1 else 2.1)),
	})
	burst.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(0.65, 0.32),
		NumberSequenceKeypoint.new(1, 1),
	})
	burst.Lifetime = NumberRange.new(0.20, if isExplosion then 0.38 else 0.30)
	burst.Speed = NumberRange.new(0, 0.5)
	burst.Rotation = NumberRange.new(0, 360)
	burst.LightEmission = 0.78
	burst.Enabled = false
	VFXCore.applyFlipbookIfAvailable(burst, if isExplosion then "CartoonFireBlast" else style.flipbook)
	burst.Parent = att
	-- En Mode B, plafonne CartoonFireBlast à <= 5 particules propres (aucune fumée opaque)
	local burstCount = if isExplosion
		then math.min(if profile.mode == "L5" then 10 else 5, VFXCore.scaleCount(4))
		else VFXCore.scaleCount(2)
	burst:Emit(burstCount)

	if isExplosion then
		local shockWave = Instance.new("ParticleEmitter")
		shockWave.Name = "ExplosionShockRingFlipbook"
		shockWave.Color = ColorSequence.new(style.core, style.primary)
		shockWave.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, VFXCore.scaleSize(1.6)),
			NumberSequenceKeypoint.new(0.7, VFXCore.scaleSize(4.4)),
			NumberSequenceKeypoint.new(1, VFXCore.scaleSize(5.2)),
		})
		shockWave.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.75, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		shockWave.Lifetime = NumberRange.new(0.24, 0.34)
		shockWave.Speed = NumberRange.new(0, 0)
		shockWave.LightEmission = 0.75
		shockWave.Enabled = false
		VFXCore.applyFlipbookIfAvailable(shockWave, "ShockRing")
		shockWave.Parent = att
		shockWave:Emit(1)
	end

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "ImpactSparks"
	sparks.Color = ColorSequence.new(style.core, style.primary)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, VFXCore.scaleSize(if isCrit then 0.32 else 0.24)),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Transparency = NumberSequence.new(0, 1)
	sparks.Lifetime = NumberRange.new(0.18, 0.32)
	sparks.Speed = NumberRange.new(4, if isExplosion then 12 else 8)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag = 4
	sparks.LightEmission = 0.8
	sparks.Enabled = false
	sparks.Parent = att
	sparks:Emit(VFXCore.scaleCount(if isExplosion then 8 elseif isCrit then 7 else 4))
end

-- Attache une traînée propre sur un projectile côté client (0 paquet réseau supplémentaire)
function VFXCombatImpacts.attachProjectileTrail(projInst: Instance)
	if not projInst:IsA("BasePart") then
		return
	end
	local preset = VFXCore.getPreset()
	if not preset.allowTrails then
		return
	end
	if not VFXCore.isWithinDistance(projInst.Position, VFXConfig.CULL_DISTANCE_STUDS) then
		return
	end
	if projInst:FindFirstChild("_VFXTrail") then
		return
	end

	local projKind = tostring(projInst:GetAttribute("ProjKind") or "Pea")
	local element = projInst:GetAttribute("Element")
	local species = projInst:GetAttribute("Species")
	local attrColor = projInst:GetAttribute("ProjColor")
	local explicitColor = if typeof(attrColor) == "Color3" then attrColor :: Color3 else projInst.Color
	local style = VFXCore.resolveElementStyle(
		if type(element) == "string" then element else nil,
		if type(species) == "string" then species else nil,
		explicitColor
	)
	local socketSpec = VFXConfig.MUZZLE_SOCKETS[projKind] or VFXConfig.MUZZLE_SOCKETS.Pea

	local att0 = Instance.new("Attachment")
	att0.Name = "_TrailAtt0"
	att0.Position = Vector3.new(0, 0.22, 0)
	att0.Parent = projInst

	local att1 = Instance.new("Attachment")
	att1.Name = "_TrailAtt1"
	att1.Position = Vector3.new(0, -0.22, 0)
	att1.Parent = projInst

	local trail = Instance.new("Trail")
	trail.Name = "_VFXTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.FaceCamera = true
	trail.Lifetime = math.min(0.22, socketSpec.trailLifetime)
	trail.MinLength = 0.08
	trail.LightEmission = 0.65
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, style.core),
		ColorSequenceKeypoint.new(0.4, style.primary),
		ColorSequenceKeypoint.new(1, style.primary),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, if species == "BambouSniper" then 0.65 else 1),
		NumberSequenceKeypoint.new(1, 0),
	})
	if species == "BambouSniper" then
		trail.Lifetime = 0.16
		trail.LightEmission = 0.85
	end
	local trailTex = VFXAssets.Trails[socketSpec.trailKey]
	if type(trailTex) == "string" and trailTex ~= "" then
		trail.Texture = trailTex
		trail.TextureMode = Enum.TextureMode.Stretch
	end
	trail.Parent = projInst

	-- Étincelles ardentes de PimentTurbo (mode Élevé/Léger, 0 fumée opaque)
	if species == "PimentTurbo" then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "_PimentTurboSparkFX"
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 240, 175), Color3.fromRGB(255, 108, 42))
		sparks.Size = NumberSequence.new(0.28, 0)
		sparks.Transparency = NumberSequence.new(0.08, 1)
		sparks.Lifetime = NumberRange.new(0.12, 0.22)
		sparks.Rate = if S.currentQuality == "Leger" then 4 else 10
		sparks.Speed = NumberRange.new(1.5, 3.6)
		sparks.SpreadAngle = Vector2.new(80, 80)
		sparks.LightEmission = 0.85
		VFXCore.applyFlipbookIfAvailable(sparks, "CartoonFireBlast")
		sparks.Parent = att0
	end

	-- Étincelles de mèche pour la dynamite de BombaBrainrot
	if projKind == "Dynamite" then
		local fuse = Instance.new("ParticleEmitter")
		fuse.Name = "_DynamiteFuseFX"
		fuse.Color = ColorSequence.new(Color3.fromRGB(255, 240, 168), Color3.fromRGB(255, 105, 40))
		fuse.Size = NumberSequence.new(0.36, 0)
		fuse.Transparency = NumberSequence.new(0.05, 1)
		fuse.Lifetime = NumberRange.new(0.14, 0.24)
		fuse.Rate = if S.currentQuality == "Leger" then 8 else 16
		fuse.Speed = NumberRange.new(1.8, 4.2)
		fuse.SpreadAngle = Vector2.new(95, 95)
		fuse.LightEmission = 0.85
		VFXCore.applyFlipbookIfAvailable(fuse, "CartoonFireBlast")
		fuse.Parent = att0
	end
end

-- Synchronise les émetteurs légers Brûlure (`IsBurning`) et Gel (`IsFrozen`) sur un zombie

function VFXCombatImpacts.PlayImpact(
	worldPos: Vector3,
	element: string?,
	speciesId: string?,
	color: Color3?,
	kind: string?
)
	if not VFXCore.isWithinDistance(worldPos) then
		return
	end
	local isPriority = (kind == "X" or kind == "Explosion" or kind == "Crit")
	if not VFXCore.tryAcquireBudget(isPriority) then
		return
	end

	local style = VFXCore.resolveElementStyle(element, speciesId, color)
	if kind == "P" then
		-- Mort / flétrissement express de plante : éclats de feuilles translucides + pop discret (0 fumée opaque)
		local wiltCol = Color3.fromRGB(115, 225, 88)
		local wiltCore = Color3.fromRGB(230, 255, 195)
		VFXCore.spawnCoreFlash(
			worldPos + Vector3.new(0, 1.4, 0),
			wiltCore,
			VFXCore.scaleSize(0.36),
			VFXCore.scaleSize(1.25),
			0.16
		)
		local _, popAtt = VFXCore.createVFXAnchor("VFXPlantDeath", worldPos + Vector3.new(0, 1.5, 0), 0.36)
		local petals = Instance.new("ParticleEmitter")
		petals.Name = "PlantWiltScatter"
		petals.Color = ColorSequence.new(wiltCore, style.primary or wiltCol)
		petals.Size = NumberSequence.new(VFXCore.scaleSize(0.45), 0.05)
		petals.Transparency = NumberSequence.new(0.10, 1)
		petals.Lifetime = NumberRange.new(0.20, 0.32)
		petals.Speed = NumberRange.new(3.2, 6.4)
		petals.SpreadAngle = Vector2.new(120, 120)
		petals.Acceleration = Vector3.new(0, -14, 0)
		petals.LightEmission = 0.55
		petals.Enabled = false
		VFXCore.applyFlipbookIfAvailable(petals, "SparkleBubble")
		petals.Parent = popAtt
		petals:Emit(math.min(6, VFXCore.scaleCount(5)))
		return
	end
	if element == "Acide" or speciesId == "ChampiAcide" or kind == "Acid" then
		VFXCombatImpacts.playAcidImpact(worldPos, style, speciesId, kind)
		return
	end

	VFXCombatImpacts.playStandardOrElementalImpact(worldPos, style, kind, nil)
end

-- API Publique : flash de bouche de canon (0 paquet réseau supplémentaire, Tier 3+)
function VFXCombatImpacts.PlayMuzzleFlash(model: Model, socketTag: string?, element: string?, speciesId: string?)
	if not model or not model.Parent then
		return
	end
	local worldPos = VFXCore.getCachedFireSocketPosition(model, socketTag)
	if not VFXCore.isWithinDistance(worldPos) or not VFXCore.tryAcquireBudget(false) then
		return
	end
	local style = VFXCore.resolveElementStyle(element, speciesId, nil)
	local spec = VFXConfig.MUZZLE_SOCKETS[socketTag or "Muzzle"] or VFXConfig.MUZZLE_SOCKETS.Muzzle
	local flashSize = VFXCore.scaleSize(spec.flashSize)
	VFXCore.spawnCoreFlash(worldPos, style.core, 0.35 * flashSize, 1.15 * flashSize, 0.12)

	local _, att = VFXCore.createVFXAnchor("VFXMuzzle", worldPos, 0.22)
	local muzzle = Instance.new("ParticleEmitter")
	muzzle.Name = "MuzzlePop"
	muzzle.Color = ColorSequence.new(style.core, style.primary)
	muzzle.Size = NumberSequence.new(0.70 * flashSize, 1.25 * flashSize)
	muzzle.Transparency = NumberSequence.new(0.04, 1)
	muzzle.Lifetime = NumberRange.new(0.10, 0.16)
	muzzle.Speed = NumberRange.new(0.6, 2.2)
	muzzle.Rotation = NumberRange.new(0, 360)
	muzzle.LightEmission = 0.85
	muzzle.ZOffset = 0.5
	muzzle.Enabled = false
	VFXCore.applyFlipbookIfAvailable(muzzle, "MuzzlePop")
	muzzle.Parent = att
	muzzle:Emit(VFXCore.scaleCount(2))

	local muzzleSparks = Instance.new("ParticleEmitter")
	muzzleSparks.Name = "MuzzleSparks"
	muzzleSparks.Color = ColorSequence.new(style.core, style.primary)
	muzzleSparks.Size = NumberSequence.new(0.18 * flashSize, 0)
	muzzleSparks.Transparency = NumberSequence.new(0.05, 1)
	muzzleSparks.Lifetime = NumberRange.new(0.09, 0.16)
	muzzleSparks.Speed = NumberRange.new(3.5, 6.5)
	muzzleSparks.SpreadAngle = Vector2.new(55, 55)
	muzzleSparks.LightEmission = 0.85
	muzzleSparks.Enabled = false
	muzzleSparks.Parent = att
	muzzleSparks:Emit(VFXCore.scaleCount(4))
end

-- Effet Bouclier ZombieBouclier (Blocage cyan métallique ou Bris radial IceShatter + éclats cyan-blanc)
function VFXCombatImpacts.playShieldBlockOrShatter(worldPos: Vector3, broken: boolean)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z)
	local cyan = Color3.fromRGB(80, 215, 255)
	local iceCyan = Color3.fromRGB(145, 238, 255)
	local ringCol = if broken then iceCyan else cyan
	VFXCore.spawnShockRingMesh(groundPos, ringCol, 0.7, if broken then 4.8 else 2.8, if broken then 0.34 else 0.28)
	VFXCore.spawnCoreFlash(worldPos, Color3.fromRGB(235, 252, 255), 0.42, if broken then 2.0 else 1.25, 0.18)

	if broken then
		VFXCore.spawnImpactBurstMesh(worldPos, iceCyan, 0.38, 1.45, 0.24)
	end

	local _, att = VFXCore.createVFXAnchor(if broken then "VFXShieldBreak" else "VFXShieldBlock", worldPos, 0.42)
	if broken then
		local shatter = Instance.new("ParticleEmitter")
		shatter.Name = "ShieldShatterFlipbook"
		shatter.Color = ColorSequence.new(Color3.new(1, 1, 1), iceCyan)
		shatter.Size = NumberSequence.new(1.3, 2.7)
		shatter.Transparency = NumberSequence.new(0.05, 1)
		shatter.Lifetime = NumberRange.new(0.22, 0.35)
		shatter.Speed = NumberRange.new(0, 0.6)
		shatter.Rotation = NumberRange.new(0, 360)
		shatter.LightEmission = 0.85
		shatter.Enabled = false
		VFXCore.applyFlipbookIfAvailable(shatter, "IceShatter")
		shatter.Parent = att
		shatter:Emit(VFXCore.scaleCount(3))
	end

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = if broken then "ShieldShatterShards" else "ShieldSparks"
	sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), ringCol)
	sparks.Size = NumberSequence.new(if broken then 0.34 else 0.22, 0)
	sparks.Transparency = NumberSequence.new(0.04, 1)
	sparks.Lifetime = NumberRange.new(0.16, if broken then 0.35 else 0.24)
	sparks.Speed = NumberRange.new(if broken then 7 else 4, if broken then 13 else 7.5)
	sparks.SpreadAngle = Vector2.new(if broken then 115 else 150, if broken then 115 else 150)
	sparks.Drag = 4
	sparks.LightEmission = 0.85
	sparks.Enabled = false
	if broken then
		VFXCore.applyFlipbookIfAvailable(sparks, "IceShatter")
	end
	sparks.Parent = att
	sparks:Emit(VFXCore.scaleCount(if broken then 12 else 5))
end

-- Collecte une seule fois les BaseParts visibles d'un zombie (hors Root / RootPart)

function VFXCombatImpacts.playBiteOrThornsFX(worldPos: Vector3, kind: string)
	local isThorns = (kind == "T")
	local fxPos = if isThorns then worldPos else (worldPos + Vector3.new(0, 1.35, 0))
	local primary = if isThorns then Color3.fromRGB(120, 255, 110) else Color3.fromRGB(255, 95, 95)
	local core = if isThorns then Color3.fromRGB(235, 255, 200) else Color3.fromRGB(255, 225, 180)
	VFXCore.spawnCoreFlash(fxPos, primary, 0.42, 1.5, 0.18)

	local _, att = VFXCore.createVFXAnchor(if isThorns then "VFXThorns" else "VFXBite", fxPos, 0.30)
	local pop = Instance.new("ParticleEmitter")
	pop.Name = if isThorns then "ThornsImpact" else "BiteImpact"
	pop.Color = ColorSequence.new(core, primary)
	pop.Size = NumberSequence.new(0.7, 1.45)
	pop.Transparency = NumberSequence.new(0.08, 1)
	pop.Lifetime = NumberRange.new(0.14, 0.24)
	pop.Speed = NumberRange.new(0, 0.5)
	pop.Rotation = NumberRange.new(0, 360)
	pop.LightEmission = 0.75
	pop.Enabled = false
	VFXCore.applyFlipbookIfAvailable(pop, "CartoonImpact")
	pop.Parent = att
	pop:Emit(1)

	if isThorns then
		local spikes = Instance.new("ParticleEmitter")
		spikes.Name = "ThornsSparks"
		spikes.Color = ColorSequence.new(core, primary)
		spikes.Size = NumberSequence.new(0.24, 0)
		spikes.Transparency = NumberSequence.new(0.05, 1)
		spikes.Lifetime = NumberRange.new(0.15, 0.25)
		spikes.Speed = NumberRange.new(4, 8)
		spikes.SpreadAngle = Vector2.new(140, 140)
		spikes.LightEmission = 0.8
		spikes.Enabled = false
		spikes.Parent = att
		spikes:Emit(VFXCore.scaleCount(4))
	end
end

-- Téléportation ZombieVRGlitch : burst rose/cyan à la position donnée (départ ou arrivée)
function VFXCombatImpacts.playGlitchBurstAt(worldPos: Vector3)
	local pink = Color3.fromRGB(255, 55, 195)
	local cyan = Color3.fromRGB(39, 215, 255)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z)
	VFXCore.spawnShockRingMesh(groundPos, cyan, 0.7, 3.6, 0.28)
	VFXCore.spawnCoreFlash(worldPos, pink, 0.5, 1.85, 0.20)

	local _, att = VFXCore.createVFXAnchor("VFXGlitch", worldPos, 0.38)
	local pixels = Instance.new("ParticleEmitter")
	pixels.Name = "GlitchPixelBurst"
	pixels.Color = ColorSequence.new(cyan, pink)
	pixels.Size = NumberSequence.new(1.1, 2.2)
	pixels.Transparency = NumberSequence.new(0.05, 1)
	pixels.Lifetime = NumberRange.new(0.18, 0.30)
	pixels.Speed = NumberRange.new(0.5, 2.2)
	pixels.Rotation = NumberRange.new(0, 360)
	pixels.LightEmission = 0.85
	pixels.Enabled = false
	VFXCore.applyFlipbookIfAvailable(pixels, "GlitchPixel")
	pixels.Parent = att
	pixels:Emit(VFXCore.scaleCount(3))
end

-- Invocation ZombieInvoqueur : anneau violet foncé au sol + mini anneaux montants
function VFXCombatImpacts.playZombieSummonFX(worldPos: Vector3)
	local darkViolet = Color3.fromRGB(145, 70, 235)
	local brightPink = Color3.fromRGB(210, 75, 255)
	local groundPos = Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.9), worldPos.Z)
	VFXCore.spawnShockRingMesh(groundPos, darkViolet, 0.9, 5.4, 0.45)
	VFXCore.spawnCoreFlash(worldPos, brightPink, 0.6, 2.1, 0.24)

	local _, att = VFXCore.createVFXAnchor("VFXZombieSummon", worldPos, 0.48)
	local rising = Instance.new("ParticleEmitter")
	rising.Name = "SummonRisingRings"
	rising.Color = ColorSequence.new(brightPink, darkViolet)
	rising.Size = NumberSequence.new(0.65, 1.75)
	rising.Transparency = NumberSequence.new(0.08, 1)
	rising.Lifetime = NumberRange.new(0.28, 0.42)
	rising.Speed = NumberRange.new(4.0, 7.5)
	rising.EmissionDirection = Enum.NormalId.Top
	rising.SpreadAngle = Vector2.new(18, 18)
	rising.LightEmission = 0.8
	rising.Enabled = false
	VFXCore.applyFlipbookIfAvailable(rising, "ShockRing")
	rising.Parent = att
	rising:Emit(VFXCore.scaleCount(3))
end

-- Onde de choc du Boss + propagation vers la plante + 2.0 s d'étoiles jaunes tournoyantes + vignette & tremblement plante

function VFXCombatImpacts.PlaySprintDust(worldPos: Vector3)
	if VFXCore.getPreset().allowSprintJumpDust ~= true then
		return
	end
	local now = os.clock()
	if (now - S.lastDustClock) < 0.08 then
		return
	end
	S.lastDustClock = now
	if not VFXCore.isWithinDistance(worldPos) or not VFXCore.tryAcquireBudget(false) then
		return
	end
	local _, att = VFXCore.createVFXAnchor("VFXSprintDust", worldPos, 0.35)
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "SprintDust"
	dust.Color = ColorSequence.new(Color3.fromRGB(190, 210, 175))
	dust.Size = NumberSequence.new(0.28, 0.05)
	dust.Transparency = NumberSequence.new(0.35, 1)
	dust.Lifetime = NumberRange.new(0.18, 0.30)
	dust.Speed = NumberRange.new(1.2, 2.6)
	dust.SpreadAngle = Vector2.new(45, 45)
	dust.Enabled = false
	dust.Parent = att
	dust:Emit(2)
end

-- API Publique : poussière de saut zombie ("Eleve" uniquement)
function VFXCombatImpacts.PlayJumpDust(worldPos: Vector3)
	if VFXCore.getPreset().allowSprintJumpDust ~= true then
		return
	end
	if not VFXCore.isWithinDistance(worldPos) or not VFXCore.tryAcquireBudget(false) then
		return
	end
	VFXCore.spawnShockRingMesh(
		Vector3.new(worldPos.X, math.max(1.12, worldPos.Y - 0.85), worldPos.Z),
		Color3.fromRGB(165, 235, 255),
		0.6,
		2.6,
		0.25
	)
	local _, att = VFXCore.createVFXAnchor("VFXJumpDust", worldPos, 0.34)
	local dust = Instance.new("ParticleEmitter")
	dust.Name = "JumpDust"
	dust.Color = ColorSequence.new(Color3.fromRGB(215, 240, 255), Color3.fromRGB(165, 235, 255))
	dust.Size = NumberSequence.new(0.32, 0.05)
	dust.Transparency = NumberSequence.new(0.28, 1)
	dust.Lifetime = NumberRange.new(0.18, 0.28)
	dust.Speed = NumberRange.new(2.0, 4.2)
	dust.SpreadAngle = Vector2.new(75, 75)
	dust.Enabled = false
	dust.Parent = att
	dust:Emit(4)
end

-- Pas de animations RenderStepped des herbes réactives (<= 14 st, <= 90 st, coupé en Léger)

return VFXCombatImpacts
