import json
import os
import sys

ROOT = r"c:\Users\steve\Desktop\Roblox"
PILOT_DIR = os.path.join(ROOT, "blender", "assets", "rework_v228", "pilot")
SOCKETS_JSON = os.path.join(PILOT_DIR, "pilot_sockets_all6.json")
OUT_LUA = os.path.join(PILOT_DIR, "studio_calibrate_batch.luau")

ASSET_IDS = {
    "RafflesiaToxique": "115651536507925",
    "PimentTurbo": "136018748963712",
    "BambouSniper": "122810849233220",
    "MaisPopcorn": "106500282142981",
    "ZombieBasique": "114809751046818",
}

SLOTS = ["Base", "Stem", "Limbs", "Core", "Head", "Hat"]


def v3(arr):
    return f"Vector3.new({arr[0]:.5f}, {arr[1]:.5f}, {arr[2]:.5f})"


def pick_socket(organs, slot, name, fallback):
    s = organs.get(slot, {}).get("sockets", {}).get(name)
    if s:
        return s["robloxWorld"]
    return fallback


def emit_luau(species_list, include_zombie=True, extra_ids=None):
    with open(SOCKETS_JSON, "r", encoding="utf-8") as f:
        data = json.load(f)

    ids = dict(ASSET_IDS)
    if extra_ids:
        ids.update(extra_ids)

    lines = [
        "local ReplicatedStorage = game:GetService('ReplicatedStorage')",
        "local Assets = ReplicatedStorage:WaitForChild('Assets')",
        "local PlantsFolder = Assets:WaitForChild('Plants')",
        "local ZombiesFolder = Assets:WaitForChild('Zombies')",
        "local stg = workspace:WaitForChild('__ReworkStaging')",
        "local log = {}",
        "",
        "local function makeJoint(parentPart, name, p0, p1, pivotWorldPos)",
        "	local j = Instance.new('Motor6D')",
        "	j.Name = name",
        "	j.Part0 = p0",
        "	j.Part1 = p1",
        "	local pivotCF = CFrame.new(pivotWorldPos)",
        "	j.C0 = p0.CFrame:ToObjectSpace(pivotCF)",
        "	j.C1 = p1.CFrame:ToObjectSpace(pivotCF)",
        "	j.Parent = parentPart",
        "	return j",
        "end",
        "",
        "local PLANT_SPECS = {",
    ]

    for sp in species_list:
        if sp not in data or sp not in ids:
            continue
        organs = data[sp]["organs"]
        # Pivots anatomiques en studs monde
        p_base = [0.0, 0.0, 0.0]
        p_stem = pick_socket(organs, "Base", "Attach_Top", [0.0, 1.0, 0.0])
        p_limbs = pick_socket(organs, "Stem", "Attach_Limbs", [0.0, 1.8, 0.0])
        p_core = pick_socket(organs, "Core", "Attach_Bottom", pick_socket(organs, "Stem", "Attach_Core", [0.0, 2.8, 0.0]))
        p_head = pick_socket(organs, "Head", "Attach_Bottom", pick_socket(organs, "Core", "Attach_Top", [0.0, 2.4, 0.0]))
        p_hat = pick_socket(organs, "Head", "Attach_Hat", pick_socket(organs, "Head", "Attach_Top", [0.0, 3.6, 0.0]))
        pivots = {
            "Base": p_base,
            "Stem": p_stem,
            "Limbs": p_limbs,
            "Core": p_core,
            "Head": p_head,
            "Hat": p_hat,
        }
        lines.append(f"	['{sp}'] = {{")
        lines.append(f"		assetId = '{ids[sp]}',")
        lines.append("		pivots = {")
        for sl in SLOTS:
            lines.append(f"			{sl} = {v3(pivots[sl])},")
        lines.append("		},")
        lines.append("		organs = {")
        for sl in SLOTS:
            od = organs[sl]
            lines.append(f"			{sl} = {{")
            lines.append(f"				center = {v3(od['robloxCenter'])},")
            lines.append(f"				size = {v3(od['robloxSize'])},")
            lines.append("				sockets = {")
            for sname, sdata in od["sockets"].items():
                lines.append(f"					['{sname}'] = {v3(sdata['robloxLocalInMeshPart'])},")
            lines.append("				},")
            lines.append("			},")
        lines.append("		},")
        lines.append("	},")

    lines.extend([
        "}",
        "",
        "for sp, spec in pairs(PLANT_SPECS) do",
        "	local src = stg:FindFirstChild(sp)",
        "	if not src then error('Missing staging plant: ' .. sp) end",
        "	for _, d in ipairs(src:GetDescendants()) do",
        "		if d:IsA('PackageLink') then d:Destroy() end",
        "	end",
        "	local mdl = Instance.new('Model')",
        "	mdl.Name = sp",
        "	local root = Instance.new('Part')",
        "	root.Name = 'Root'",
        "	root.Size = Vector3.new(1.5, 0.5, 1.5)",
        "	root.Transparency = 1",
        "	root.Anchored = true",
        "	root.Massless = false",
        "	root.CanCollide = false",
        "	root.CFrame = CFrame.new(0, 0.25, 0)",
        "	root.PivotOffset = CFrame.new(0, -0.25, 0)",
        "	root.Parent = mdl",
        "	mdl.PrimaryPart = root",
        "	local muzzleRoot = Instance.new('Attachment')",
        "	muzzleRoot.Name = 'Muzzle'",
        "	muzzleRoot.Position = Vector3.new(0.8, 1.5, 0)",
        "	muzzleRoot.Parent = root",
        "",
        "	local partsBySlot = {}",
        "	for slot, ospec in pairs(spec.organs) do",
        "		local rawPart = src:FindFirstChild('Organ_' .. slot, true)",
        "		if not rawPart or not rawPart:IsA('BasePart') then error('Missing MeshPart Organ_' .. slot .. ' in ' .. sp) end",
        "		local mp = rawPart:Clone()",
        "		mp.Name = slot",
        "		mp.Anchored = false",
        "		mp.Massless = true",
        "		mp.CanCollide = false",
        "		mp.Size = ospec.size",
        "		mp.CFrame = CFrame.new(ospec.center) * CFrame.Angles(0, math.pi, 0)",
        "		for _, ch in ipairs(mp:GetChildren()) do",
        "			if ch:IsA('Attachment') then ch:Destroy() end",
        "			if ch:IsA('SurfaceAppearance') then ch.AlphaMode = Enum.AlphaMode.Opaque end",
        "		end",
        "		for sname, lpos in pairs(ospec.sockets) do",
        "			local att = Instance.new('Attachment')",
        "			att.Name = sname",
        "			att.Position = lpos",
        "			att.Parent = mp",
        "		end",
        "		local g = Instance.new('Model')",
        "		g.Name = 'Organ_' .. slot",
        "		mp.Parent = g",
        "		g.PrimaryPart = mp",
        "		g:SetAttribute('IsCustomBlenderAsset', true)",
        "		g:SetAttribute('OpenCloudAssetId', spec.assetId)",
        "		g:SetAttribute('OrganSlot', slot)",
        "		g:SetAttribute('OrganSpecies', sp)",
        "		g:SetAttribute('ReworkVersion', 'v6_Rework228')",
        "		g:SetAttribute('UsedFallback', false)",
        "		if slot == 'Core' or slot == 'Limbs' or slot == 'Head' then",
        "			g:SetAttribute('PreserveAuthoredSockets', true)",
        "		end",
        "		g.Parent = mdl",
        "		partsBySlot[slot] = mp",
        "	end",
        "",
        "	makeJoint(root, 'Joint_Base', root, partsBySlot.Base, spec.pivots.Base)",
        "	makeJoint(partsBySlot.Base, 'Joint_Stem', partsBySlot.Base, partsBySlot.Stem, spec.pivots.Stem)",
        "	makeJoint(partsBySlot.Stem, 'Joint_Limbs', partsBySlot.Stem, partsBySlot.Limbs, spec.pivots.Limbs)",
        "	makeJoint(partsBySlot.Stem, 'Joint_Core', partsBySlot.Stem, partsBySlot.Core, spec.pivots.Core)",
        "	makeJoint(partsBySlot.Core, 'Joint_Head', partsBySlot.Core, partsBySlot.Head, spec.pivots.Head)",
        "	makeJoint(partsBySlot.Head, 'Joint_Hat', partsBySlot.Head, partsBySlot.Hat, spec.pivots.Hat)",
        "",
        "	-- Aligne Stem.Attach_Core exactement avec Core.Attach_Bottom (zéro écart de cou dans PlantAssembler)",
        "	if partsBySlot.Stem and partsBySlot.Core then",
        "		local sCoreAtt = partsBySlot.Stem:FindFirstChild('Attach_Core')",
        "		local cBotAtt = partsBySlot.Core:FindFirstChild('Attach_Bottom')",
        "		if sCoreAtt and cBotAtt then",
        "			local cBotWorld = partsBySlot.Core.CFrame:PointToWorldSpace(cBotAtt.Position)",
        "			sCoreAtt.Position = partsBySlot.Stem.CFrame:PointToObjectSpace(cBotWorld)",
        "		end",
        "	end",
        "	mdl:SetAttribute('AssembledModular', true)",
        "	mdl:SetAttribute('IsMotor6DRigged', true)",
        "	mdl:SetAttribute('OpenCloudAssetId', spec.assetId)",
        "	mdl:SetAttribute('ReworkVersion', 'v6_Rework228')",
        "	for sl, pv in pairs(spec.pivots) do",
        "		mdl:SetAttribute('SocketPos_' .. sl, pv)",
        "	end",
        "	mdl:PivotTo(CFrame.identity)",
        "	local old = PlantsFolder:FindFirstChild(sp)",
        "	if old then old:Destroy() end",
        "	mdl.Parent = PlantsFolder",
        "	table.insert(log, 'PLANT_OK:' .. sp .. ' id=' .. spec.assetId)",
        "end",
    ])

    if include_zombie and "ZombieBasique" in ids:
        lines.extend([
            "",
            "-- Calibration ZombieBasique (17 os, face -X, minY = 0, échelle 3.57142857x)",
            "do",
            "	local sz = stg:FindFirstChild('ZombieBasique')",
            "	if not sz then error('Missing staging ZombieBasique') end",
            "	local zc = sz:Clone()",
            "	for _, d in ipairs(zc:GetDescendants()) do",
            "		if d:IsA('PackageLink') then d:Destroy() end",
            "	end",
            "	local thighL = zc:FindFirstChild('Thigh.L', true)",
            "	local thighR = zc:FindFirstChild('Thigh.R', true)",
            "	local rootBone = zc:FindFirstChild('Root', true)",
            "	local meshPart = zc:FindFirstChild('Mesh_Body_Data', true) or zc:FindFirstChildWhichIsA('MeshPart', true)",
            "	if not (thighL and thighR and rootBone and meshPart) then error('Missing bones/MeshPart in ZombieBasique') end",
            "	local rtl = Vector3.new(thighL.WorldPosition.X - thighR.WorldPosition.X, 0, thighL.WorldPosition.Z - thighR.WorldPosition.Z).Unit",
            "	local xAxis = (-rtl):Cross(Vector3.yAxis).Unit",
            "	local curCF = CFrame.fromMatrix(rootBone.WorldPosition, xAxis, Vector3.yAxis, rtl)",
            "	zc:PivotTo(curCF:Inverse() * zc:GetPivot())",
            "	zc:ScaleTo(1 / 0.28)",
            "	local rootPart = Instance.new('Part')",
            "	rootPart.Name = 'RootPart'",
            "	rootPart.Size = Vector3.new(1.8, 1.0, 1.4)",
            "	rootPart.Transparency = 1",
            "	rootPart.Anchored = true",
            "	rootPart.Massless = false",
            "	rootPart.CanCollide = false",
            "	rootPart.CFrame = CFrame.new(0, 0.5, 0)",
            "	rootPart.Parent = zc",
            "	local rootWorldCF = rootBone.WorldCFrame",
            "	rootBone.Parent = rootPart",
            "	rootBone.CFrame = rootPart.CFrame:ToObjectSpace(rootWorldCF)",
            "	meshPart.Name = 'Mesh_Body'",
            "	meshPart.Anchored = false",
            "	meshPart.Massless = true",
            "	meshPart.CanCollide = false",
            "	for _, ch in ipairs(meshPart:GetChildren()) do",
            "		if ch:IsA('SurfaceAppearance') then ch.AlphaMode = Enum.AlphaMode.Opaque end",
            "	end",
            "	local m6 = Instance.new('Motor6D')",
            "	m6.Name = 'Mesh_BodyMotor6D'",
            "	m6.Part0 = rootPart",
            "	m6.Part1 = meshPart",
            "	m6.C0 = rootPart.CFrame:ToObjectSpace(meshPart.CFrame)",
            "	m6.C1 = CFrame.identity",
            "	m6.Parent = meshPart",
            "	zc.PrimaryPart = rootPart",
            "	local bbCF, bbSize = zc:GetBoundingBox()",
            "	local zMinY = bbCF.Position.Y - bbSize.Y * 0.5",
            "	rootPart.PivotOffset = CFrame.new(0, zMinY - rootPart.Position.Y, 0)",
            "	zc:PivotTo(CFrame.identity)",
            "	zc:SetAttribute('IsArmatureRigged', true)",
            "	zc:SetAttribute('IsCustomBlenderAsset', true)",
            f"	zc:SetAttribute('OpenCloudAssetId', '{ids['ZombieBasique']}')",
            "	zc:SetAttribute('ReworkVersion', 'v6_Rework228')",
            "	local oldZ = ZombiesFolder:FindFirstChild('ZombieBasique')",
            "	if oldZ then oldZ:Destroy() end",
            "	zc.Parent = ZombiesFolder",
            "	local tl2 = zc:FindFirstChild('Thigh.L', true).WorldPosition",
            "	local tr2 = zc:FindFirstChild('Thigh.R', true).WorldPosition",
            f"	table.insert(log, string.format('ZOMBIE_OK:ZombieBasique id=%s ThighL=(%.2f,%.2f,%.2f) ThighR=(%.2f,%.2f,%.2f)', '{ids['ZombieBasique']}', tl2.X, tl2.Y, tl2.Z, tr2.X, tr2.Y, tr2.Z))",
            "end",
        ])

    lines.append("return table.concat(log, '\\n')")
    with open(OUT_LUA, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"WROTE {OUT_LUA} ({len(lines)} lines)")


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args:
        emit_luau(["RafflesiaToxique", "PimentTurbo", "BambouSniper", "MaisPopcorn"], include_zombie=True)
    else:
        # Format: sp=assetId ...
        extra = {}
        sps = []
        inc_z = False
        for a in args:
            if "=" in a:
                sp, aid = a.split("=", 1)
                extra[sp] = aid
                if sp == "ZombieBasique":
                    inc_z = True
                else:
                    sps.append(sp)
        emit_luau(sps, include_zombie=inc_z, extra_ids=extra)
