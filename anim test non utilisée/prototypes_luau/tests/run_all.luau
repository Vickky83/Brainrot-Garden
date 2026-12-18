--!strict
--[[
	================================================================================
	run_all.luau — Suite de Tests Unitaires & Invariants Mathématiques (Lune 0.11.2)
	================================================================================
	PROTOTYPE ISOLÉ (Jalon M2B — Brainrot Garden)
	Exécutable hors Roblox Studio grâce au shim déterministe `Vector3` / `CFrame` /
	`TweenInfo` injecté dans les 6 prototypes de `prototypes_luau/`.

	Couvre obligatoirement les 7 familles d'invariants (a) à (g) :
	  (a) Zéro `ScaleTo` dans les contrôleurs plantes
	  (b) Retour exact à `CFrame.identity` en fin d'action (< 1e-4) + contrat PDeath
	  (c) Continuité de boucle `Idle`/`Walk` (`seam < 0.1°`, cible `< 0.05°`) + 17 os
	  (d) Restauration exacte `0.0000 st` sur annulation herbe + 6 états
	  (e) Invariants `LOCKED_HEAD_SPECIES` & priorité hybride `Limbs > Core` (+35% Stem)
	  (f) Limites Charte Juice Niv. 4 & budgets Labo/Boss/Orbes/Réseau
	  (g) Modulation `FrutigerAeroAnimMod` bornée et réversible
	================================================================================
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

-- ============================================================================
-- 1. SHIM MATHÉMATIQUE DÉTERMINISTE (Vector3 / CFrame / TweenInfo)
-- ============================================================================

local Vector3Shim: any = {}
Vector3Shim.__index = Vector3Shim

local function isVector3(v: any): boolean
	return type(v) == "table" and getmetatable(v) == Vector3Shim
end

function Vector3Shim.new(x: number?, y: number?, z: number?): any
	local vx = x or 0
	local vy = y or 0
	local vz = z or 0
	local mag = math.sqrt(vx * vx + vy * vy + vz * vz)
	local unit = if mag > 1e-12
		then setmetatable({ X = vx / mag, Y = vy / mag, Z = vz / mag, Magnitude = 1 }, Vector3Shim)
		else nil
	local self = setmetatable({
		X = vx,
		Y = vy,
		Z = vz,
		Magnitude = mag,
		Unit = unit,
	}, Vector3Shim)
	if not self.Unit then
		self.Unit = self
	end
	return self
end

Vector3Shim.zero = Vector3Shim.new(0, 0, 0)
Vector3Shim.one = Vector3Shim.new(1, 1, 1)

function Vector3Shim.__add(a: any, b: any): any
	return Vector3Shim.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end

function Vector3Shim.__sub(a: any, b: any): any
	return Vector3Shim.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end

function Vector3Shim.__unm(a: any): any
	return Vector3Shim.new(-a.X, -a.Y, -a.Z)
end

function Vector3Shim.__mul(a: any, b: any): any
	if type(a) == "number" then
		return Vector3Shim.new(a * b.X, a * b.Y, a * b.Z)
	elseif type(b) == "number" then
		return Vector3Shim.new(a.X * b, a.Y * b, a.Z * b)
	end
	return Vector3Shim.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end

function Vector3Shim:Lerp(goal: any, alpha: number): any
	return Vector3Shim.new(
		self.X + (goal.X - self.X) * alpha,
		self.Y + (goal.Y - self.Y) * alpha,
		self.Z + (goal.Z - self.Z) * alpha
	)
end

local CFrameShim: any = {}
CFrameShim.__index = CFrameShim

local function makeCFrameFromMatrix(
	px: number,
	py: number,
	pz: number,
	r00: number,
	r01: number,
	r02: number,
	r10: number,
	r11: number,
	r12: number,
	r20: number,
	r21: number,
	r22: number
): any
	return setmetatable({
		X = px,
		Y = py,
		Z = pz,
		Position = Vector3Shim.new(px, py, pz),
		m = { r00, r01, r02, r10, r11, r12, r20, r21, r22 },
	}, CFrameShim)
end

function CFrameShim.new(x: any, y: number?, z: number?): any
	if isVector3(x) then
		return makeCFrameFromMatrix(x.X, x.Y, x.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	end
	return makeCFrameFromMatrix(x or 0, y or 0, z or 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
end

CFrameShim.identity = CFrameShim.new(0, 0, 0)

function CFrameShim.fromAxisAngle(axis: any, angle: number): any
	local u = axis.Unit
	local x, y, z = u.X, u.Y, u.Z
	local c = math.cos(angle)
	local s = math.sin(angle)
	local t = 1 - c
	return makeCFrameFromMatrix(
		0,
		0,
		0,
		t * x * x + c,
		t * x * y - s * z,
		t * x * z + s * y,
		t * x * y + s * z,
		t * y * y + c,
		t * y * z - s * x,
		t * x * z - s * y,
		t * y * z + s * x,
		t * z * z + c
	)
end

function CFrameShim.Angles(rx: number, ry: number, rz: number): any
	local cx, sx = math.cos(rx), math.sin(rx)
	local cy, sy = math.cos(ry), math.sin(ry)
	local cz, sz = math.cos(rz), math.sin(rz)
	-- Ordre Roblox Rx * Ry * Rz
	local r00 = cy * cz
	local r01 = -cy * sz
	local r02 = sy
	local r10 = cx * sz + sx * sy * cz
	local r11 = cx * cz - sx * sy * sz
	local r12 = -sx * cy
	local r20 = sx * sz - cx * sy * cz
	local r21 = sx * cz + cx * sy * sz
	local r22 = cx * cy
	return makeCFrameFromMatrix(0, 0, 0, r00, r01, r02, r10, r11, r12, r20, r21, r22)
end

function CFrameShim.__mul(a: any, b: any): any
	local am = a.m
	if isVector3(b) then
		return Vector3Shim.new(
			a.X + am[1] * b.X + am[2] * b.Y + am[3] * b.Z,
			a.Y + am[4] * b.X + am[5] * b.Y + am[6] * b.Z,
			a.Z + am[7] * b.X + am[8] * b.Y + am[9] * b.Z
		)
	end
	local bm = b.m
	local px = a.X + am[1] * b.X + am[2] * b.Y + am[3] * b.Z
	local py = a.Y + am[4] * b.X + am[5] * b.Y + am[6] * b.Z
	local pz = a.Z + am[7] * b.X + am[8] * b.Y + am[9] * b.Z
	return makeCFrameFromMatrix(
		px,
		py,
		pz,
		am[1] * bm[1] + am[2] * bm[4] + am[3] * bm[7],
		am[1] * bm[2] + am[2] * bm[5] + am[3] * bm[8],
		am[1] * bm[3] + am[2] * bm[6] + am[3] * bm[9],
		am[4] * bm[1] + am[5] * bm[4] + am[6] * bm[7],
		am[4] * bm[2] + am[5] * bm[5] + am[6] * bm[8],
		am[4] * bm[3] + am[5] * bm[6] + am[6] * bm[9],
		am[7] * bm[1] + am[8] * bm[4] + am[9] * bm[7],
		am[7] * bm[2] + am[8] * bm[5] + am[9] * bm[8],
		am[7] * bm[3] + am[8] * bm[6] + am[9] * bm[9]
	)
end

function CFrameShim.__add(a: any, v: any): any
	local am = a.m
	return makeCFrameFromMatrix(
		a.X + v.X,
		a.Y + v.Y,
		a.Z + v.Z,
		am[1],
		am[2],
		am[3],
		am[4],
		am[5],
		am[6],
		am[7],
		am[8],
		am[9]
	)
end

function CFrameShim:Inverse(): any
	local m = self.m
	local px = -(m[1] * self.X + m[4] * self.Y + m[7] * self.Z)
	local py = -(m[2] * self.X + m[5] * self.Y + m[8] * self.Z)
	local pz = -(m[3] * self.X + m[6] * self.Y + m[9] * self.Z)
	return makeCFrameFromMatrix(px, py, pz, m[1], m[4], m[7], m[2], m[5], m[8], m[3], m[6], m[9])
end

function CFrameShim:VectorToObjectSpace(v: any): any
	local m = self.m
	return Vector3Shim.new(
		m[1] * v.X + m[4] * v.Y + m[7] * v.Z,
		m[2] * v.X + m[5] * v.Y + m[8] * v.Z,
		m[3] * v.X + m[6] * v.Y + m[9] * v.Z
	)
end

function CFrameShim:VectorToWorldSpace(v: any): any
	local m = self.m
	return Vector3Shim.new(
		m[1] * v.X + m[2] * v.Y + m[3] * v.Z,
		m[4] * v.X + m[5] * v.Y + m[6] * v.Z,
		m[7] * v.X + m[8] * v.Y + m[9] * v.Z
	)
end

function CFrameShim:ToAxisAngle(): (any, number)
	local m = self.m
	local trace = m[1] + m[5] + m[9]
	local cosTheta = math.clamp((trace - 1) * 0.5, -1, 1)
	local angle = math.acos(cosTheta)
	if angle < 1e-8 then
		return Vector3Shim.new(0, 1, 0), 0
	end
	local denom = 2 * math.sin(angle)
	if math.abs(denom) < 1e-6 then
		return Vector3Shim.new(0, 1, 0), angle
	end
	local ax = (m[8] - m[6]) / denom
	local ay = (m[3] - m[7]) / denom
	local az = (m[4] - m[2]) / denom
	return Vector3Shim.new(ax, ay, az).Unit, angle
end

local function matrixToQuat(m: { number }): (number, number, number, number)
	local trace = m[1] + m[5] + m[9]
	local qw, qx, qy, qz
	if trace > 0 then
		local s = math.sqrt(trace + 1) * 2
		qw = 0.25 * s
		qx = (m[8] - m[6]) / s
		qy = (m[3] - m[7]) / s
		qz = (m[4] - m[2]) / s
	elseif m[1] > m[5] and m[1] > m[9] then
		local s = math.sqrt(1 + m[1] - m[5] - m[9]) * 2
		qw = (m[8] - m[6]) / s
		qx = 0.25 * s
		qy = (m[2] + m[4]) / s
		qz = (m[3] + m[7]) / s
	elseif m[5] > m[9] then
		local s = math.sqrt(1 + m[5] - m[1] - m[9]) * 2
		qw = (m[3] - m[7]) / s
		qx = (m[2] + m[4]) / s
		qy = 0.25 * s
		qz = (m[6] + m[8]) / s
	else
		local s = math.sqrt(1 + m[9] - m[1] - m[5]) * 2
		qw = (m[4] - m[2]) / s
		qx = (m[3] + m[7]) / s
		qy = (m[6] + m[8]) / s
		qz = 0.25 * s
	end
	local norm = math.sqrt(qw * qw + qx * qx + qy * qy + qz * qz)
	return qw / norm, qx / norm, qy / norm, qz / norm
end

local function quatToMatrix(qw: number, qx: number, qy: number, qz: number): { number }
	return {
		1 - 2 * (qy * qy + qz * qz),
		2 * (qx * qy - qz * qw),
		2 * (qx * qz + qy * qw),
		2 * (qx * qy + qz * qw),
		1 - 2 * (qx * qx + qz * qz),
		2 * (qy * qz - qx * qw),
		2 * (qx * qz - qy * qw),
		2 * (qy * qz + qx * qw),
		1 - 2 * (qx * qx + qy * qy),
	}
end

function CFrameShim:Lerp(goal: any, alpha: number): any
	local px = self.X + (goal.X - self.X) * alpha
	local py = self.Y + (goal.Y - self.Y) * alpha
	local pz = self.Z + (goal.Z - self.Z) * alpha

	local aw, ax, ay, az = matrixToQuat(self.m)
	local bw, bx, by, bz = matrixToQuat(goal.m)
	local dot = aw * bw + ax * bx + ay * by + az * bz
	if dot < 0 then
		bw, bx, by, bz = -bw, -bx, -by, -bz
		dot = -dot
	end

	local rw, rx, ry, rz
	if dot > 0.9995 then
		rw = aw + (bw - aw) * alpha
		rx = ax + (bx - ax) * alpha
		ry = ay + (by - ay) * alpha
		rz = az + (bz - az) * alpha
		local n = math.sqrt(rw * rw + rx * rx + ry * ry + rz * rz)
		rw, rx, ry, rz = rw / n, rx / n, ry / n, rz / n
	else
		local theta0 = math.acos(math.clamp(dot, -1, 1))
		local theta = theta0 * alpha
		local sin0 = math.sin(theta0)
		local s0 = math.cos(theta) - dot * math.sin(theta) / sin0
		local s1 = math.sin(theta) / sin0
		rw = s0 * aw + s1 * bw
		rx = s0 * ax + s1 * bx
		ry = s0 * ay + s1 * by
		rz = s0 * az + s1 * bz
	end

	local m = quatToMatrix(rw, rx, ry, rz)
	return makeCFrameFromMatrix(px, py, pz, m[1], m[2], m[3], m[4], m[5], m[6], m[7], m[8], m[9])
end

local TweenInfoShim = {}
function TweenInfoShim.new(duration: number, style: any, direction: any): any
	return {
		Time = duration,
		EasingStyle = style,
		EasingDirection = direction,
	}
end

local SHIM_ENV = {
	CFrame = CFrameShim,
	Vector3 = Vector3Shim,
	TweenInfo = TweenInfoShim,
}

-- ============================================================================
-- 2. CHARGEMENT ET INJECTION DANS LES 6 PROTOTYPES
-- ============================================================================

local PlantAnimProfilesV2 = require("../PlantAnimProfilesV2")
local PlantAdditiveStatesV2 = require("../PlantAdditiveStatesV2")
local ZombieAnimClipsV2 = require("../ZombieAnimClipsV2")
local WeedScreamAnimV2 = require("../WeedScreamAnimV2")
local LabSpecialMomentsV2 = require("../LabSpecialMomentsV2")
local FrutigerAeroAnimMod = require("../FrutigerAeroAnimMod")

PlantAnimProfilesV2.ConfigureEnv(SHIM_ENV)
PlantAdditiveStatesV2.ConfigureEnv(SHIM_ENV)
ZombieAnimClipsV2.ConfigureEnv(SHIM_ENV)
WeedScreamAnimV2.ConfigureEnv(SHIM_ENV)
LabSpecialMomentsV2.ConfigureEnv(SHIM_ENV)
FrutigerAeroAnimMod.ConfigureEnv(SHIM_ENV)

-- ============================================================================
-- 3. HARNAIS DE TESTS & UTILITAIRES DE MESURE
-- ============================================================================

local totalChecks = 0
local failedChecks = 0

local function assertTrue(cond: boolean, label: string, detail: string?): ()
	totalChecks += 1
	if not cond then
		failedChecks += 1
		print(string.format("[FAIL] %s%s", label, if detail then (" -> " .. detail) else ""))
	end
end

local function assertNear(a: number, b: number, eps: number, label: string): ()
	totalChecks += 1
	local diff = math.abs(a - b)
	if diff > eps then
		failedChecks += 1
		print(string.format("[FAIL] %s -> %.8f vs %.8f (diff=%.8f > eps=%.8f)", label, a, b, diff, eps))
	end
end

local function cframeDistanceToIdentity(cf: any): (number, number)
	local posMag = cf.Position.Magnitude
	local _, angleRad = cf:ToAxisAngle()
	return posMag, math.deg(math.abs(angleRad))
end

local function cframeDelta(cfA: any, cfB: any): (number, number)
	local posDiff = (cfA.Position - cfB.Position).Magnitude
	local rel = cfA:Inverse() * cfB
	local _, angleRad = rel:ToAxisAngle()
	return posDiff, math.deg(math.abs(angleRad))
end

local function stripLuauComments(src: string): string
	local noBlocks = string.gsub(src, "%-%-%[%[.-%]%]", "")
	local noLines = string.gsub(noBlocks, "%-%-[^\n]*", "")
	return noLines
end

-- ============================================================================
-- (a) ZÉRO ScaleTo DANS LES CONTRÔLEURS PLANTES
-- ============================================================================
print("--- (a) Verification zero ScaleTo dans les controleurs plantes ---")
local plantFiles = {
	"c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/PlantAnimProfilesV2.luau",
	"c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/PlantAdditiveStatesV2.luau",
	"c:/Users/steve/Desktop/Roblox/docs/preparation_animations_belles/prototypes_luau/FrutigerAeroAnimMod.luau",
}
for _, path in ipairs(plantFiles) do
	local raw = fs.readFile(path)
	local codeOnly = stripLuauComments(raw)
	local hasScaleTo = string.find(codeOnly, "ScaleTo", 1, true) ~= nil
	assertTrue(not hasScaleTo, "0 ScaleTo dans code executable: " .. path)
end
assertTrue(FrutigerAeroAnimMod.USES_SCALE_TO == false, "FrutigerAeroAnimMod.USES_SCALE_TO == false")
print("[OK] (a) 0 ScaleTo verifie sur tous les modules plantes")

-- ============================================================================
-- (b) RETOUR EXACT A CFrame.identity EN FIN D'ACTION (< 1e-4) + PDeath
-- ============================================================================
print("--- (b) Verification retour strict CFrame.identity (< 1e-4) & PDeath ---")
local slots = PlantAnimProfilesV2.ORGAN_SLOTS
for _, sp in ipairs(PlantAnimProfilesV2.PILOT_SPECIES) do
	local prof = PlantAnimProfilesV2.GetProfile(sp)
	local totalDur = PlantAnimProfilesV2.BASE_ANTICIPATION_SEC * prof.anticipationScale
		+ PlantAnimProfilesV2.RECOIL_DURATION_SEC

	-- Vérifie qu'en pleine action il y a bien du mouvement (pas de statue)
	local midCore = PlantAnimProfilesV2.SampleAttackEnvelope(sp, "Core", totalDur * 0.35, 1, true)
	local midPos, midDeg = cframeDistanceToIdentity(midCore)
	assertTrue(midPos > 0.005 or midDeg > 0.2, sp .. " bouge en action")

	-- Vérifie retour EXACT à CFrame.identity à t = 0 et t >= totalDur
	for _, slot in ipairs(slots) do
		local cfStart = PlantAnimProfilesV2.SampleAttackEnvelope(sp, slot, 0, 1, true)
		local p0, a0 = cframeDistanceToIdentity(cfStart)
		assertTrue(p0 < 1e-4 and a0 < 1e-4, sp .. "." .. slot .. " t=0 == identity")

		local cfEnd = PlantAnimProfilesV2.SampleAttackEnvelope(sp, slot, totalDur, 1, true)
		local p1, a1 = cframeDistanceToIdentity(cfEnd)
		assertTrue(p1 < 1e-4 and a1 < 1e-4, sp .. "." .. slot .. " fin action == identity")
	end

	-- Vérifie la continuité C0 du Hat aux bornes [antSec, antSec + hatLagSec] et juste avant totalDur
	local antSec = PlantAnimProfilesV2.BASE_ANTICIPATION_SEC * prof.anticipationScale
	local hatAtAnt = PlantAnimProfilesV2.SampleAttackEnvelope(sp, "Hat", antSec, 1, true)
	local hatAtLag = PlantAnimProfilesV2.SampleAttackEnvelope(sp, "Hat", antSec + prof.hatLagSec, 1, true)
	local hatBeforeEnd = PlantAnimProfilesV2.SampleAttackEnvelope(sp, "Hat", totalDur - 1e-4, 1, true)
	local hatPeak = PlantAnimProfilesV2.SampleAttackEnvelope(
		sp,
		"Hat",
		antSec + prof.hatLagSec + (PlantAnimProfilesV2.RECOIL_DURATION_SEC - prof.hatLagSec) * 0.45,
		1,
		true
	)
	local pAnt, aAnt = cframeDistanceToIdentity(hatAtAnt)
	local pLag, aLag = cframeDistanceToIdentity(hatAtLag)
	local pBefore, aBefore = cframeDistanceToIdentity(hatBeforeEnd)
	local pPeak, aPeak = cframeDistanceToIdentity(hatPeak)
	assertTrue(pAnt < 1e-6 and aAnt < 1e-6, sp .. ".Hat t=antSec == identity (0 saut)")
	assertTrue(pLag < 1e-6 and aLag < 1e-6, sp .. ".Hat t=antSec+lag == identity (0 saut)")
	assertTrue(pBefore < 1e-3 and aBefore < 0.25, sp .. ".Hat t=totalDur-1e-4 continu vers 0")
	assertTrue(pPeak > 0.005 or aPeak > 0.2, sp .. ".Hat oscille bien en milieu de phase")
end

-- Vérifie les 11 états additifs expirés -> exactement CFrame.identity
local supportedStates = PlantAdditiveStatesV2.GetSupportedStates()
assertTrue(#supportedStates >= 11, "PlantAdditiveStatesV2 couvre >= 11 etats")
local expiredSnap = {
	speciesId = "RafflesiaToxique",
	seedPhase = 1.2,
	now = 100.0,
	appearUntil = 99.0,
	moveUntil = 99.0,
	isSlowed = false,
	healUntil = 99.0,
	juiceBoostUntil = 99.0,
	stunUntil = 99.0,
	victoryUntil = 99.0,
	hitUntil = 99.0,
	actionKind = "Attack",
	actionElapsed = 5.0,
	shotIndex = 1,
	lockHeadToCore = true,
}
for _, slot in ipairs(slots) do
	local totalCF = PlantAdditiveStatesV2.ComputeTotalAdditiveOffset(expiredSnap, slot)
	local p, a = cframeDistanceToIdentity(totalCF)
	assertTrue(p < 1e-4 and a < 1e-4, "Etat expire total == identity sur " .. slot)
end

-- Vérifie chaque état fini individuellement (actif en milieu d'action, identity à expiration)
local midAppear = PlantAdditiveStatesV2.ComputeAppearOffset("Core", 10.17, 10.34)
local endAppear = PlantAdditiveStatesV2.ComputeAppearOffset("Core", 10.34, 10.34)
assertTrue(cframeDistanceToIdentity(midAppear) > 0.005, "Appear actif bouge Core")
assertTrue(cframeDistanceToIdentity(endAppear) < 1e-4, "Appear expire == identity")

local midMove = PlantAdditiveStatesV2.ComputeMoveOffset("Base", 10.16, 10.32)
local endMove = PlantAdditiveStatesV2.ComputeMoveOffset("Base", 10.32, 10.32)
assertTrue(cframeDistanceToIdentity(midMove) > 0.05, "Move actif bouge Base")
assertTrue(cframeDistanceToIdentity(endMove) < 1e-4, "Move expire == identity")

local midHeal = PlantAdditiveStatesV2.ComputeHealOffset("Core", 10.22, 10.45)
local endHeal = PlantAdditiveStatesV2.ComputeHealOffset("Core", 10.45, 10.45)
assertTrue(cframeDistanceToIdentity(midHeal) > 0.01, "Heal actif bouge Core")
assertTrue(cframeDistanceToIdentity(endHeal) < 1e-4, "Heal expire == identity")

local midJB = PlantAdditiveStatesV2.ComputeJBOffset("Stem", 11.50, 0.3, 14.00)
local endJB = PlantAdditiveStatesV2.ComputeJBOffset("Stem", 14.00, 0.3, 14.00)
assertTrue(cframeDistanceToIdentity(midJB) > 0.01, "JB 4s actif bouge Stem")
assertTrue(cframeDistanceToIdentity(endJB) < 1e-4, "JB 4s expire == identity")

local midStun = PlantAdditiveStatesV2.ComputeStunOffset("Stem", 10.50, 0.1, 12.00)
local endStun = PlantAdditiveStatesV2.ComputeStunOffset("Stem", 12.00, 0.1, 12.00)
assertTrue(cframeDistanceToIdentity(midStun) > 0.005, "Stun actif bouge Stem")
assertTrue(cframeDistanceToIdentity(endStun) < 1e-4, "Stun expire == identity")

local midHit = PlantAdditiveStatesV2.ComputeHitOffset("Core", 10.05, 10.26)
local endHit = PlantAdditiveStatesV2.ComputeHitOffset("Core", 10.26, 10.26)
assertTrue(cframeDistanceToIdentity(midHit) > 0.01, "Hit actif bouge Core")
assertTrue(cframeDistanceToIdentity(endHit) < 1e-4, "Hit expire == identity")

local midVic = PlantAdditiveStatesV2.ComputeVictoryOffset("MaisPopcorn", "Base", 10.40, 0.2, 11.60)
local endVic = PlantAdditiveStatesV2.ComputeVictoryOffset("MaisPopcorn", "Base", 11.60, 0.2, 11.60)
assertTrue(cframeDistanceToIdentity(midVic) > 0.005, "Victory actif bouge Base")
assertTrue(cframeDistanceToIdentity(endVic) < 1e-4, "Victory expire == identity")

local endSpec = PlantAdditiveStatesV2.ComputeActionOffset("DioneeCroqueuse", "Core", "Special", 0.50, 1, true)
assertTrue(cframeDistanceToIdentity(endSpec) < 1e-4, "Special expire == identity")

-- Vérifie les durées Appear / Move dédiées par espèce et la différenciation Slow / Heal / JB
local expectedAppear = {
	RafflesiaToxique = 0.48,
	PimentTurbo = 0.34,
	BambouSniper = 0.38,
	DioneeCroqueuse = 0.42,
	MaisPopcorn = 0.38,
	LotusCristal = 0.46,
}
local expectedMove = {
	RafflesiaToxique = 0.40,
	PimentTurbo = 0.28,
	BambouSniper = 0.30,
	DioneeCroqueuse = 0.36,
	MaisPopcorn = 0.34,
	LotusCristal = 0.40,
}
for sp, expA in pairs(expectedAppear) do
	assertNear(PlantAdditiveStatesV2.GetAppearDuration(sp), expA, 1e-6, sp .. " Appear duration")
	assertNear(PlantAdditiveStatesV2.GetMoveDuration(sp), expectedMove[sp], 1e-6, sp .. " Move duration")
end

local jbLotus = PlantAdditiveStatesV2.ComputeJBOffset("Core", 11.2, 0, 14.0, "LotusCristal", true)
local jbBambou = PlantAdditiveStatesV2.ComputeJBOffset("Core", 11.2, 0, 14.0, "BambouSniper", true)
local jbRaff = PlantAdditiveStatesV2.ComputeJBOffset("Stem", 11.2, 0, 14.0, "RafflesiaToxique", true)
local jbPiment = PlantAdditiveStatesV2.ComputeJBOffset("Stem", 11.2, 0, 14.0, "PimentTurbo", true)
assertTrue(cframeDelta(jbLotus, jbBambou) > 0.02, "JB LotusCristal != BambouSniper (specialise)")
assertTrue(select(2, cframeDelta(jbRaff, jbPiment)) > 1.0, "JB RafflesiaToxique != PimentTurbo (specialise)")

local slowDionee = PlantAdditiveStatesV2.ComputeSlowOffset("Core", 2.1, 0, true, "DioneeCroqueuse", true)
local slowBambou = PlantAdditiveStatesV2.ComputeSlowOffset("Core", 2.1, 0, true, "BambouSniper", true)
assertTrue(select(2, cframeDelta(slowDionee, slowBambou)) > 0.1, "Slow Dionee != Bambou (specialise)")

-- Vérifie la séquence 3 actes Chew de DioneeCroqueuse (4.45 s)
local chewAct1 = PlantAdditiveStatesV2.ComputeChewOffset("DioneeCroqueuse", 10.22, 14.45, true)
local chewAct2 = PlantAdditiveStatesV2.ComputeChewOffset("DioneeCroqueuse", 11.80, 14.45, true)
local chewAct3 = PlantAdditiveStatesV2.ComputeChewOffset("DioneeCroqueuse", 14.12, 14.45, true)
local chewDone = PlantAdditiveStatesV2.ComputeChewOffset("DioneeCroqueuse", 14.45, 14.45, true)
local chewOtherSp = PlantAdditiveStatesV2.ComputeChewOffset("MaisPopcorn", 11.80, 14.45, true)
assertTrue(cframeDistanceToIdentity(chewAct1.Core) > 0.01, "Chew Acte I fente active sur Core")
assertTrue(select(2, cframeDistanceToIdentity(chewAct2.Core)) > 1.0, "Chew Acte II machonnement actif sur Core")
assertTrue(select(2, cframeDistanceToIdentity(chewAct2.Stem)) > 0.5, "Chew Acte II actif sur Stem")
assertTrue(select(2, cframeDistanceToIdentity(chewAct2.Hat)) > 0.5, "Chew Acte II actif sur Hat")
assertTrue(select(2, cframeDistanceToIdentity(chewAct3.Core)) > 0.5, "Chew Acte III deglutition active sur Core")
for _, slot in ipairs(slots) do
	local pD, aD = cframeDistanceToIdentity(chewDone[slot])
	local pO, aO = cframeDistanceToIdentity(chewOtherSp[slot])
	assertTrue(pD < 1e-6 and aD < 1e-6, "Chew expire (now >= chewUntil) == identity sur " .. slot)
	assertTrue(pO < 1e-6 and aO < 1e-6, "Chew ignore hors DioneeCroqueuse sur " .. slot)
end

-- Vérifie le nouveau contrat PDeath (0.42 s sur clone détaché sans ScaleTo)
local pDeathStart = PlantAdditiveStatesV2.ComputePDeathDetachPose(0.0, "DioneeCroqueuse", true)
local pDeathMid = PlantAdditiveStatesV2.ComputePDeathDetachPose(0.21, "DioneeCroqueuse", true)
local pDeathEnd = PlantAdditiveStatesV2.ComputePDeathDetachPose(0.42, "DioneeCroqueuse", true)
local pDeathCleanup = PlantAdditiveStatesV2.ComputePDeathDetachPose(0.48, "DioneeCroqueuse", true)
assertNear(pDeathStart.fadeTransparency, 0, 1e-6, "PDeath debut opaque")
assertTrue(pDeathMid.organOffsets.Core.Position.Y < -0.1, "PDeath milieu s'affaisse en Y sans ScaleTo")
assertNear(pDeathEnd.fadeTransparency, 1.0, 1e-6, "PDeath fin a 0.42 s fondu a 1.0")
assertTrue(pDeathCleanup.cleanupReady == true, "PDeath pret au nettoyage Trove/Debris a 0.48 s")
print("[OK] (b) Retour strict CFrame.identity (< 1e-4) et contrat PDeath valides")

-- ============================================================================
-- (c) CONTINUITÉ DE BOUCLE Idle/Walk (< 0.1°, cible < 0.05°) & 17 OS
-- ============================================================================
print("--- (c) Verification continuite boucles Idle/Walk & Zombie 17 os ---")
assertTrue(ZombieAnimClipsV2.MESH_STRUCTURE.continuousSingleMesh == "Mesh_Body", "Maillage continu Mesh_Body")
assertTrue(ZombieAnimClipsV2.MESH_STRUCTURE.mannequinSplitCount == 0, "0 decoupage mannequin")
assertTrue(ZombieAnimClipsV2.MESH_STRUCTURE.totalBones == 17, "Armature 17 os")
assertTrue(#ZombieAnimClipsV2.DEFORM_BONES == 16, "16 os de deformation")

for _, loopClipName in ipairs({ "Idle", "Walk" }) do
	local res = ZombieAnimClipsV2.VerifyLoopContinuity(loopClipName)
	assertTrue(res.isLoop, loopClipName .. " est une boucle")
	assertTrue(res.seamDeg < 0.05, loopClipName .. " seam < 0.05 deg", string.format("seam=%.5f", res.seamDeg))
	assertTrue(
		res.maxWrapJumpDeg <= res.maxIntraStepDeg * 1.15,
		loopClipName .. " wrap step lisse",
		string.format("wrap=%.3f vs intra=%.3f", res.maxWrapJumpDeg, res.maxIntraStepDeg)
	)
	assertTrue(res.passed, loopClipName .. " continuité validee")
end

-- Vérifie les états enrichis ZombieBasique
for _, clipName in ipairs({ "Idle", "Walk", "ZSpawn", "ZAnticipate", "Bite", "ZTaunt", "Hit", "Death", "ZReact" }) do
	assertTrue(ZombieAnimClipsV2.CLIPS[clipName] ~= nil, "Clip zombie present: " .. clipName)
end
local qRest = CFrameShim.Angles(0.2, -0.4, 0.15)
local bt = ZombieAnimClipsV2.ComputeBoneTransform(qRest, qRest:Inverse(), 0.25, -0.1, 0.08, 0.1, 0.2, -0.05)
assertTrue(bt.Position.Magnitude > 0.05, "ComputeBoneTransform produit translation Model-Space")

local _, _, _, _, _, alphaHit = ZombieAnimClipsV2.ComputeHitFlinchAdditive("Head", 0.02, 1.0, 1, 0.2)
assertTrue(alphaHit >= 0.72, "Hit flinch effectiveAlpha >= 0.72")
local flashRGB = ZombieAnimClipsV2.ComputeHitFlashRGB({ 0.4, 0.6, 0.3 }, "Normal", 0.62)
assertTrue(not (flashRGB[1] > 0.99 and flashRGB[2] > 0.99 and flashRGB[3] > 0.99), "Flash jamis lerp vers (1,1,1)")
local frozenMult = ZombieAnimClipsV2.ComputeFrozenModifiers("Spine", 1.0, 0, true)
assertNear(frozenMult, 0.48, 1e-6, "IsFrozen ralentit locomotion a 0.48x")
local shrinkMid = ZombieAnimClipsV2.ComputeDeathShrinkPopScale(0.62 + 0.09)
local shrinkEnd = ZombieAnimClipsV2.ComputeDeathShrinkPopScale(0.80)
assertTrue(shrinkMid < 1.0 and shrinkEnd <= 0.06, "Death shrink-pop actif sur 0.18 s a t+0.62 s")
local buffPitch, buffUp = ZombieAnimClipsV2.ComputeBuffReactModifiers("Pelvis", 0.23)
assertTrue(buffUp > 0.1 and buffPitch == 0, "BuffReact Pelvis rebond actif a 0.23 s")
assertNear(ZombieAnimClipsV2.BUFF_REACT_SEC, 0.38, 1e-6, "BuffReact duration == 0.38 s")
assertNear(ZombieAnimClipsV2.CLIPS.Idle.duration, 1.20, 1e-6, "Zombie Idle duration == 1.20 s")
assertNear(ZombieAnimClipsV2.CLIPS.Walk.duration, 1.1333, 1e-4, "Zombie Walk_V2 duration == 1.1333 s")
assertNear(ZombieAnimClipsV2.CLIPS.ZSpawn.duration, 0.50, 1e-6, "Zombie ZSpawn duration == 0.50 s")
assertNear(ZombieAnimClipsV2.CLIPS.ZAnticipate.duration, 0.32, 1e-6, "Zombie ZAnticipate duration == 0.32 s")
assertNear(ZombieAnimClipsV2.CLIPS.Bite.duration, 0.70, 1e-6, "Zombie Bite duration == 0.70 s")
assertNear(ZombieAnimClipsV2.CLIPS.ZTaunt.duration, 0.60, 1e-6, "Zombie ZTaunt duration == 0.60 s")
assertNear(ZombieAnimClipsV2.CLIPS.ZReact.duration, 0.72, 1e-6, "Zombie ZReact duration == 0.72 s")
local kneeCheck = ZombieAnimClipsV2.VerifyZeroKneeHyperextension()
assertTrue(
	kneeCheck.passed == true,
	"0 hyperextension genou (Shin.L/R <= 0) sur tous les clips",
	table.concat(kneeCheck.violations, "; ")
)
assertTrue(ZombieAnimClipsV2.CLIPS.ZTaunt.gameplayStatus ~= nil, "ZTaunt documente N/A gameplay pour ZombieBasique")
print("[OK] (c) Continuite boucles < 0.05 deg et etats Zombie 17 os valides")

-- ============================================================================
-- (d) RESTAURATION EXACTE 0.0000 st SUR ANNULATION HERBE + 6 ÉTATS
-- ============================================================================
print("--- (d) Verification Herbes Criardes (6 etats & restauration 0.0000 st) ---")
local weedBase = CFrameShim.new(12.5, 1.15, -8.25) * CFrameShim.Angles(0, 0.4, 0)
local partARel = CFrameShim.new(-0.4, 0.8, 0)
local partBRel = CFrameShim.new(0.4, 0.8, 0)
local weedCtrl = WeedScreamAnimV2.CreateState("Paniquille", weedBase, {
	rarity = "Epique",
	partARel = partARel,
	partBRel = partBRel,
	holdDuration = 0.35,
})

-- Idle (<= 90 st) et Panique (<= 14 st)
local idleRes = WeedScreamAnimV2.StepProximity(weedCtrl, 1.0, 30.0, "Eleve", true)
assertTrue(idleRes.state == "Idle", "Etat 1 Idle actif a 30 st")
local panicRes = WeedScreamAnimV2.StepProximity(weedCtrl, 1.0, 6.0, "Eleve", true)
assertTrue(panicRes.state == "Panique", "Etat 2 Panique actif a 6 st")

-- Arrachage (hold 0.35 s) puis Annulation -> restauration stricte 0.0000 st
WeedScreamAnimV2.BeginHold(weedCtrl, 10.0)
local holdMid = WeedScreamAnimV2.StepHold(weedCtrl, 10.20)
local holdEnd = WeedScreamAnimV2.StepHold(weedCtrl, 10.35)
local holdDisp, _ = cframeDelta(weedBase, holdMid.pivotCF)
local holdRelEnd = weedBase:Inverse() * holdEnd.pivotCF
local _, holdEndTiltRad = holdRelEnd:ToAxisAngle()
assertTrue(holdDisp > 0.02, "Etat 3 Arrachage deplace bien le pivot pendant le hold")
assertTrue(holdRelEnd.Position.Y <= 0.15 + 1e-6, "StepHold u=1 pullLift <= 0.15 st")
assertTrue(
	math.abs(holdRelEnd.Position.X) <= 0.085 + 1e-6 and math.abs(holdRelEnd.Position.Z) <= 0.085 + 1e-6,
	"StepHold u=1 vibAmp <= 0.085 st"
)
assertTrue(math.abs(holdEndTiltRad) <= 0.09 + 1e-6, "StepHold u=1 tilt <= 0.09 rad")

local cancelRes = WeedScreamAnimV2.CancelHold(weedCtrl)
local restorePosErr, restoreRotErr = cframeDelta(weedBase, cancelRes.pivotCF)
local partAErr, _ = cframeDelta(weedBase * partARel, cancelRes.partACF)
local partBErr, _ = cframeDelta(weedBase * partBRel, cancelRes.partBCF)
assertTrue(restorePosErr < 1e-6 and restoreRotErr < 1e-6, "Annulation hold restaure pivot a 0.0000 st")
assertTrue(partAErr < 1e-6 and partBErr < 1e-6, "Annulation hold restaure partA/partB a 0.0000 st")

-- Complétion arrachage -> Cri (0.38 s) -> Recompense -> Disparition
WeedScreamAnimV2.BeginHold(weedCtrl, 20.0)
WeedScreamAnimV2.CompleteHoldAndTriggerCri(weedCtrl, 20.35)
local criRes = WeedScreamAnimV2.StepEjection(weedCtrl, 0.18, "Eleve", 1.5)
assertTrue(criRes.state == "Cri" and criRes.hiddenLocally == true, "Etat 4 Cri cache serveur & anime clone")
assertTrue(criRes.sparkleEmitCount <= 10, "SparkleBubble borne <= 10 particules")
local recRes = WeedScreamAnimV2.StepEjection(weedCtrl, 0.25, "Eleve", 1.5)
assertTrue(recRes.state == "Recompense" and recRes.hudBounceScale <= 1.26, "Etat 5 Recompense HUD <= 1.26x")
local dispRes = WeedScreamAnimV2.StepEjection(weedCtrl, 0.20, "Eleve", 1.5)
assertTrue(dispRes.state == "Disparition" and dispRes.cleanedUp == true, "Etat 6 Disparition nettoye")
local legerWeed = WeedScreamAnimV2.CreateState("Paniquille", weedBase, { holdDuration = 0.35 })
local legerRes = WeedScreamAnimV2.StepProximity(legerWeed, 5.0, 4.0, "Leger", true)
local legerErr, _ = cframeDelta(weedBase, legerRes.pivotCF)
assertTrue(legerErr < 1e-6, "Qualite Leger coupe reaction herbe et garde basePivot exact")
print("[OK] (d) Restauration exacte 0.0000 st et 6 etats Herbes valides")

-- ============================================================================
-- (e) INVARIANTS LOCKED_HEAD_SPECIES & PRIORITÉ HYBRIDE Limbs > Core (+35% Stem)
-- ============================================================================
print("--- (e) Verification LOCKED_HEAD_SPECIES & priorite hybride Limbs > Core ---")
-- MaisPopcorn doit rester strictement verrouillé même si allowTargetedUnlock = true
local lockPopDefault, _ = PlantAnimProfilesV2.ResolveHeadLock("MaisPopcorn", nil, false)
local lockPopUnlockReq, _ = PlantAnimProfilesV2.ResolveHeadLock("MaisPopcorn", nil, true)
assertTrue(lockPopDefault == true and lockPopUnlockReq == true, "MaisPopcorn lunettes 3D toujours verrouillees")

-- RafflesiaToxique / LotusCristal / DioneeCroqueuse : verrouillées par défaut, déverrouillables en pure si demandé
for _, candSp in ipairs({ "RafflesiaToxique", "LotusCristal", "DioneeCroqueuse" }) do
	local defLock, _ = PlantAnimProfilesV2.ResolveHeadLock(candSp, { Core = candSp, Head = candSp }, false)
	local optUnlock, _ = PlantAnimProfilesV2.ResolveHeadLock(candSp, { Core = candSp, Head = candSp }, true)
	local hybLock, _ = PlantAnimProfilesV2.ResolveHeadLock(candSp, { Core = candSp, Head = "PistoSigma" }, true)
	assertTrue(defLock == true, candSp .. " verrouillee par defaut")
	assertTrue(optUnlock == false, candSp .. " deverrouillable en plante pure sur option")
	assertTrue(hybLock == true, candSp .. " hybride (Core != Head) strictement verrouille")
end

-- Alignement PlantAssembler : MaisPopcorn (isArmedLimbs=true, burstCount=1) & RafflesiaToxique (isArmedLimbs=false, Muzzle_Core)
local maisProf = PlantAnimProfilesV2.GetProfile("MaisPopcorn")
assertTrue(maisProf.isArmedLimbs == true, "MaisPopcorn isArmedLimbs == true")
assertTrue(maisProf.burstCount == 1 and maisProf.burstDelay == 0, "MaisPopcorn burstCount == 1 (0 hausse DPS)")
assertTrue(
	#maisProf.sockets == 2 and maisProf.sockets[1] == "Muzzle_L" and maisProf.sockets[2] == "Muzzle_R",
	"MaisPopcorn sockets == { Muzzle_L, Muzzle_R }"
)

local raffProf = PlantAnimProfilesV2.GetProfile("RafflesiaToxique")
assertTrue(
	raffProf.isArmedLimbs == false and raffProf.attachTarget == "Core",
	"RafflesiaToxique isArmedLimbs == false / Core"
)
assertTrue(raffProf.burstCount == 1 and raffProf.burstDelay == 0, "RafflesiaToxique burstCount == 1")
assertTrue(
	#raffProf.sockets == 1 and raffProf.sockets[1] == "Muzzle_Core",
	"RafflesiaToxique sockets == { Muzzle_Core }"
)
local raffHyb = PlantAnimProfilesV2.ResolveHybridFireAndRig("RafflesiaToxique", nil, false)
assertTrue(
	raffHyb.sourceSlot == "Core" and raffHyb.isLimbsArmed == false,
	"ResolveHybridFireAndRig(RafflesiaToxique) -> Core"
)
assertTrue(
	PlantAnimProfilesV2.SelectMuzzleSocket(raffHyb, 1) == "Muzzle_Core",
	"RafflesiaToxique SelectMuzzleSocket -> Muzzle_Core"
)

-- Priorité hybride Limbs armés > Core + 35 % sur Stem
local hybRes = PlantAnimProfilesV2.ResolveHybridFireAndRig("PimentTurbo", {
	Base = "PimentTurbo",
	Stem = "PimentTurbo",
	Core = "PimentTurbo",
	Limbs = "BambouSniper",
	Head = "PimentTurbo",
	Hat = "PimentTurbo",
}, false)
assertTrue(hybRes.sourceSlot == "Limbs" and hybRes.sourceSpecies == "BambouSniper", "Priorite hybride Limbs > Core")
assertTrue(hybRes.hasArmedHybridLimbs == true, "hasArmedHybridLimbs == true")
assertNear(hybRes.stemCarryoverAlpha, 0.35, 1e-6, "Report Stem hybride == 35%")
assertTrue(hybRes.sockets[1] == "Muzzle_R", "Socket Muzzle_R selectionne depuis BambouSniper Limbs")

local headPoseHyb, _ = PlantAnimProfilesV2.SampleHybridActionPose("PimentTurbo", {
	Core = "PimentTurbo",
	Limbs = "BambouSniper",
	Head = "PimentTurbo",
}, "Head", 0.5, 0.12, 1, false)
local hpPos, hpDeg = cframeDistanceToIdentity(headPoseHyb)
assertTrue(hpPos < 1e-6 and hpDeg < 1e-6, "Head hybride reste strictement CFrame.identity")

local stemPoseHyb, _ = PlantAnimProfilesV2.SampleHybridActionPose("PimentTurbo", {
	Core = "PimentTurbo",
	Limbs = "BambouSniper",
	Head = "PimentTurbo",
}, "Stem", 0.5, 0.12, 1, false)
assertTrue(cframeDistanceToIdentity(stemPoseHyb) > 0.005, "Stem hybride recoit bien le report 35% d'elan")

local popHyb = PlantAnimProfilesV2.ResolveHybridFireAndRig("MaisPopcorn", nil, false)
assertTrue(PlantAnimProfilesV2.SelectMuzzleSocket(popHyb, 1) == "Muzzle_L", "MaisPopcorn tir 1 -> Muzzle_L")
assertTrue(PlantAnimProfilesV2.SelectMuzzleSocket(popHyb, 2) == "Muzzle_R", "MaisPopcorn tir 2 -> Muzzle_R")
print("[OK] (e) Contrats LOCKED_HEAD_SPECIES & Limbs > Core (+35% Stem) valides")

-- ============================================================================
-- (f) LIMITES CHARTE JUICE NIV. 4 (Labo, Boss, Orbes, Réseau 20 joueurs)
-- ============================================================================
print("--- (f) Verification limites Charte Juice Niv. 4 & Moments Speciaux ---")
local expState = LabSpecialMomentsV2.EvaluateExplodedView("Core", CFrameShim.identity, 0.38)
assertTrue(expState.particleEmittersUsed == 0, "Labo vue eclatee: 0 ParticleEmitter")
assertTrue(expState.phase == "Exploded", "Labo vue eclatee ouverte apres 0.06 + 0.32 s")

local pillsOut = LabSpecialMomentsV2.ResolvePillCollisions2D({
	{ slot = "Stem", x = 0.50, y = 0.50 },
	{ slot = "Limbs", x = 0.50, y = 0.51 },
})
assertTrue(math.abs(pillsOut[2].y - pillsOut[1].y) >= 0.06, "Pilules ExplodedLabel_* separees anti-chevauchement")

local graftAborted = LabSpecialMomentsV2.EvaluateGraftSequence("Core", 3, "Core", CFrameShim.identity, 0.25, true)
assertTrue(graftAborted.resetClean == true and graftAborted.dnaRingsActive == 0, "Fermeture Labo < 0.4 s reset propre")
local graftCascade = LabSpecialMomentsV2.EvaluateGraftSequence("Core", 3, "Core", CFrameShim.identity, 1.15, false)
local graftDone = LabSpecialMomentsV2.EvaluateGraftSequence("Core", 3, "Core", CFrameShim.identity, 1.80, false)
assertTrue(
	graftCascade.phase == "6_CascadeReassemble" and graftCascade.dnaRingsActive == 3,
	"Greffe cascade triple ADN"
)
assertTrue(graftDone.phase == "Complete" and graftDone.resetClean == true, "Greffe complete revenue a baseCF")

local birthMid = LabSpecialMomentsV2.EvaluateHybridBirth("Hat", 6, CFrameShim.identity, 0.72)
local birthEnd = LabSpecialMomentsV2.EvaluateHybridBirth("Hat", 6, CFrameShim.identity, 1.20)
assertTrue(
	birthMid.dnaGoldRings == 3 and birthMid.particleEmittersUsed == 0,
	"Naissance hybride: 3 anneaux or, 0 ParticleEmitter"
)
assertTrue(
	birthEnd.completed == true and cframeDistanceToIdentity(birthEnd.organCF) < 1e-6,
	"Naissance hybride terminee sur baseCF"
)

local bossEleve = LabSpecialMomentsV2.EvaluateBossStompMoment("Eleve", 0.09)
local bossLeger = LabSpecialMomentsV2.EvaluateBossStompMoment("Leger", 0.09)
assertTrue(bossEleve.vignetteTransparency >= 0.76, "Boss vignette Eleve Transparency >= 0.76")
assertTrue(bossLeger.vignetteTransparency >= 0.86, "Boss vignette Leger Transparency >= 0.86")
assertNear(bossLeger.cameraShakeOffset, 0, 1e-6, "Boss shake coupe a 0 en Leger")

local orbNotOwner = LabSpecialMomentsV2.EvaluateOrbFlightAndHudPulse(
	Vector3Shim.new(0, 1, 0),
	Vector3Shim.new(10, 2, 0),
	1.0,
	false,
	0.05
)
local orbOwner = LabSpecialMomentsV2.EvaluateOrbFlightAndHudPulse(
	Vector3Shim.new(0, 1, 0),
	Vector3Shim.new(10, 2, 0),
	1.0,
	true,
	0.11
)
assertTrue(
	orbNotOwner.shouldTriggerHudPulse == false and orbNotOwner.hudPulseScale == 1.0,
	"Filtre isOwner bloque pulse voisin"
)
assertTrue(orbOwner.shouldTriggerHudPulse == true and orbOwner.hudPulseScale <= 1.26, "Pulse HUD proprietaire <= 1.26x")

local validReportEleve = LabSpecialMomentsV2.ValidateJuiceNiv4Limits({
	allowGroundRingNormalShot = false,
	hudBadgePulseScale = 1.26,
	bossVignettePeakAlpha = 0.24,
	cullDistanceStuds = 90,
	networkProximityStuds = 95,
	microBatchIntervalSec = 0.06,
	remoteEventType = "UnreliableRemoteEvent",
	maxConcurrentVFX = 120,
	maxFloatingBillboards = 28,
	viewportParticleEmitters = 0,
}, "Eleve")
assertTrue(validReportEleve.passed == true, "Validation Charte Juice Niv. 4 Eleve OK")

local rejectN5 = LabSpecialMomentsV2.ValidateJuiceNiv4Limits({
	allowGroundRingNormalShot = true,
	hudBadgePulseScale = 1.42,
	bossVignettePeakAlpha = 0.40,
	cullDistanceStuds = 90,
	networkProximityStuds = 95,
	microBatchIntervalSec = 0.06,
	remoteEventType = "UnreliableRemoteEvent",
	maxConcurrentVFX = 120,
	maxFloatingBillboards = 28,
	viewportParticleEmitters = 0,
}, "Eleve")
assertTrue(rejectN5.passed == false and #rejectN5.violations >= 3, "Bornes N5 correctement rejetees")
print("[OK] (f) Limites Charte Juice Niv. 4 & Moments Speciaux valides")

-- ============================================================================
-- (g) MODULATION FrutigerAeroAnimMod BORNÉE & RÉVERSIBLE
-- ============================================================================
print("--- (g) Verification FrutigerAeroAnimMod bornee & reversible ---")
local samplePose = CFrameShim.new(0.1, 0.2, -0.05) * CFrameShim.Angles(0.05, 0.1, -0.08)
local revOff = FrutigerAeroAnimMod.ModulatePlantPose(samplePose, "Core", { enabled = false, blendWeight = 1.0 }, true)
local revW0 = FrutigerAeroAnimMod.ModulatePlantPose(samplePose, "Core", { enabled = true, blendWeight = 0 }, true)
local errDisabledPos, errDisabledDeg = cframeDelta(samplePose, revOff)
local errW0Pos, errW0Deg = cframeDelta(samplePose, revW0)
assertTrue(errDisabledPos < 1e-6 and errDisabledDeg < 1e-6, "FrutigerAeroAnimMod disabled == identique entree")
assertTrue(errW0Pos < 1e-6 and errW0Deg < 1e-6, "FrutigerAeroAnimMod weight=0 == identique entree")

local aeroEnd = FrutigerAeroAnimMod.ComputePlantBubbleOffset("Core", {
	enabled = true,
	blendWeight = 1.0,
	isActionActive = true,
	actionProgressU = 1.0,
}, true)
local endP, endA = cframeDistanceToIdentity(aeroEnd)
assertTrue(endP < 1e-6 and endA < 1e-6, "FrutigerAeroAnimMod u=1.0 revient exactement a CFrame.identity")

local aeroPeak = FrutigerAeroAnimMod.ComputePlantBubbleOffset("Hat", {
	enabled = true,
	blendWeight = 1.0,
	isActionActive = true,
	actionProgressU = 0.45,
}, true)
local peakPos, peakDeg = cframeDistanceToIdentity(aeroPeak)
assertTrue(peakPos <= FrutigerAeroAnimMod.MAX_TRANSLATION_STUDS + 1e-5, "FrutigerAeroAnimMod translation <= 0.14 st")
assertTrue(math.rad(peakDeg) <= FrutigerAeroAnimMod.MAX_ROTATION_RAD + 1e-5, "FrutigerAeroAnimMod rotation <= 0.18 rad")

local aeroHead = FrutigerAeroAnimMod.ComputePlantBubbleOffset("Head", {
	enabled = true,
	blendWeight = 1.0,
	isActionActive = true,
	actionProgressU = 0.45,
}, true)
local ahP, ahA = cframeDistanceToIdentity(aeroHead)
assertTrue(ahP < 1e-6 and ahA < 1e-6, "FrutigerAeroAnimMod respecte lockHeadToCore sur Head")

local aeroBudget = FrutigerAeroAnimMod.GetBubbleAndHudBudget("Leger", 1.50)
assertTrue(aeroBudget.hudPulseScale <= 1.26, "FrutigerAeroAnimMod HUD pulse plafonne a 1.26x")
assertTrue(aeroBudget.maxBubbles <= 2, "FrutigerAeroAnimMod bulles bornees a <= 2 en Leger")
print("[OK] (g) FrutigerAeroAnimMod bornee et reversible validee")

-- ============================================================================
-- BILAN FINAL
-- ============================================================================
print("================================================================================")
print(
	string.format(
		"BILAN SUITE DE TESTS M2B : %d / %d assertions reussies (%d echecs)",
		totalChecks - failedChecks,
		totalChecks,
		failedChecks
	)
)
print("================================================================================")
if failedChecks > 0 then
	process.exit(1)
end
