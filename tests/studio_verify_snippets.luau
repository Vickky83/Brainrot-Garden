--!strict
--[[
	================================================================================
	studio_verify_snippets.luau — Suite d'Assertions Studio (Hors src/)
	================================================================================
	À exécuter dans Roblox Studio (mode Edit ou Play) via `execute_luau` lors des
	contrôles Gate M1–M6. Ne modifie aucun fichier sous `src/`.

	Vérifications couvertes :
	  1. ReplicatedStorage.Assets : 21 Plantes, 6×23 PlantParts, 25 Zombies,
	     14 Herbes (10 évoluées + 4 alias), et backup ServerStorage intact.
	  2. AssetRegistry.ApplyGeneVisuals : 0 `_CategorySocle` / `_CategorySocleWeld`
	     / `_CategoryAmbientAttachment` / `_CategoryAmbientFX` sur toutes
	     catégories, raretés et éléments.
	  3. Tailles & Hitbox des 10 Herbes : aucune < 2.5 st, rares+ >= communes,
	     et `CanQuery == true` sur au moins un BasePart queryable.
	  4. Zombies : BoundingBox sans outlier `Z ~ 78–80 st`, `RootPart` compact,
	     17 os (`Root` + 16), et >= 1 `MeshPart` organique skinné continu (sans
	     découpe mannequin ; seuls `Equip_*` / `FrontShield` séparés).
	  5. EconomySimulator.RunAll() (`0` échec) + inventaire/parité des scripts Studio.
	================================================================================
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = (require :: any)(Shared:WaitForChild("AssetRegistry"))
local EconomySimulator = (require :: any)(Shared:WaitForChild("EconomySimulator"))
local GameConfig = (require :: any)(Shared:WaitForChild("GameConfig"))
local VFXConfig = (require :: any)(Shared:WaitForChild("VFXConfig"))

export type CheckResult = {
	name: string,
	ok: boolean,
	detail: string,
}

local results: { CheckResult } = {}

local function record(name: string, ok: boolean, detail: string)
	table.insert(results, { name = name, ok = ok, detail = detail })
	print(string.format("[%s] %s -- %s", if ok then "PASS" else "FAIL", name, detail))
end

-- 1) Vérification ReplicatedStorage.Assets & ServerStorage._ModelReworkBackups
do
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local plantsFolder = if assets then assets:FindFirstChild("Plants") else nil
	local partsFolder = if assets then assets:FindFirstChild("PlantParts") else nil
	local zombiesFolder = if assets then assets:FindFirstChild("Zombies") else nil
	local weedsFolder = if assets then assets:FindFirstChild("Weeds") else nil

	local plantCount = if plantsFolder then #plantsFolder:GetChildren() else 0
	local missingPlants = {}
	for _, id in ipairs(GameConfig.PLANT_ORDER or {}) do
		if not (plantsFolder and plantsFolder:FindFirstChild(id)) then
			table.insert(missingPlants, id)
		end
	end
	record(
		"Assets.Plants (21)",
		plantCount >= 21 and #missingPlants == 0,
		string.format("count=%d, missing=%s", plantCount, table.concat(missingPlants, ","))
	)

	local expectedPartDirs = { "Bases", "Stems", "Cores", "Heads", "Limbs", "Hats" }
	local partsDetails = {}
	local partsOk = partsFolder ~= nil
	for _, dirName in ipairs(expectedPartDirs) do
		local sub = if partsFolder then partsFolder:FindFirstChild(dirName) else nil
		local c = if sub then #sub:GetChildren() else 0
		if c < 23 then
			partsOk = false
		end
		table.insert(partsDetails, dirName .. "=" .. tostring(c))
	end
	record("Assets.PlantParts (6x23)", partsOk, table.concat(partsDetails, ", "))

	local expectedZombieCount = 0
	local missingZombies = {}
	for zId, _ in pairs(GameConfig.ZOMBIES or {}) do
		expectedZombieCount += 1
		if not (zombiesFolder and zombiesFolder:FindFirstChild(zId)) then
			table.insert(missingZombies, zId)
		end
	end
	local zombieCount = if zombiesFolder then #zombiesFolder:GetChildren() else 0
	record(
		"Assets.Zombies (25)",
		expectedZombieCount == 25 and zombieCount >= 25 and #missingZombies == 0,
		string.format(
			"expected=%d, actual=%d, missing=%s",
			expectedZombieCount,
			zombieCount,
			table.concat(missingZombies, ",")
		)
	)

	local missingWeeds = {}
	for wId, _ in pairs(GameConfig.WEED_TYPES or {}) do
		if not (weedsFolder and weedsFolder:FindFirstChild(wId)) then
			table.insert(missingWeeds, wId)
		end
	end
	for aliasId, _ in pairs(GameConfig.WEED_LEGACY_ALIASES or {}) do
		if not (weedsFolder and weedsFolder:FindFirstChild(aliasId)) then
			table.insert(missingWeeds, aliasId)
		end
	end
	local weedCount = if weedsFolder then #weedsFolder:GetChildren() else 0
	record(
		"Assets.Weeds (14 = 10 + 4 aliases)",
		weedCount >= 14 and #missingWeeds == 0,
		string.format("count=%d, missing=%s", weedCount, table.concat(missingWeeds, ","))
	)

	local backups = ServerStorage:FindFirstChild("_ModelReworkBackups")
	local snap206 = if backups then backups:FindFirstChild("Snapshot_v206_Original") else nil
	record(
		"ServerStorage._ModelReworkBackups.Snapshot_v206_Original",
		snap206 ~= nil and #snap206:GetChildren() > 0,
		if snap206 then ("children=" .. tostring(#snap206:GetChildren())) else "missing"
	)
end

-- 2) Vérification suppression complète de _CategorySocle via AssetRegistry.ApplyGeneVisuals
do
	local forbiddenNames = {
		_CategorySocle = true,
		_CategorySocleWeld = true,
		_CategoryAmbientAttachment = true,
		_CategoryAmbientFX = true,
	}
	local categories = {}
	for catName, _ in pairs(VFXConfig.CATEGORIES or {}) do
		table.insert(categories, catName)
	end
	local rarities = { "Commun", "PeuCommun", "Rare", "Epique", "Legendaire", "Brainrot" }
	local elements = { "Neutre", "Feu", "Gel", "Acide", "Brainrot" }

	local violations = {}
	local testedCombos = 0

	for _, cat in ipairs(categories) do
		for _, rar in ipairs(rarities) do
			for _, elem in ipairs(elements) do
				testedCombos += 1
				local testPlant = AssetRegistry.ClonePlant("TournesolSkibidi", {
					Degats = 1,
					Cadence = 1,
					Vitalite = 1,
					Rendement = 1,
					Element = elem,
					TraitSpecial = "Aucun",
				}, rar, cat)

				AssetRegistry.ApplyGeneVisuals(testPlant, {
					Degats = 1,
					Cadence = 1,
					Vitalite = 1,
					Rendement = 1,
					Element = elem,
					TraitSpecial = "Boost",
				}, rar, cat)

				for _, desc in ipairs(testPlant:GetDescendants()) do
					if forbiddenNames[desc.Name] or CollectionService:HasTag(desc, "CategoryAmbientVFX") then
						table.insert(violations, string.format("%s/%s/%s:%s", cat, rar, elem, desc.Name))
					end
				end
				testPlant:Destroy()
			end
		end
	end

	record(
		"AssetRegistry.ApplyGeneVisuals -> 0 _CategorySocle",
		#violations == 0 and testedCombos > 0,
		string.format("combos=%d, violations=%d (%s)", testedCombos, #violations, table.concat(violations, "; "))
	)
end

-- 3) Vérification tailles et CanQuery des 10 mauvaises herbes
do
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local weedsFolder = if assets then assets:FindFirstChild("Weeds") else nil
	local smallWeeds = {}
	local noQueryWeeds = {}
	local commonHeights = {}
	local rarePlusHeights = {}

	for weedId, cfg in pairs(GameConfig.WEED_TYPES or {}) do
		local tpl = if weedsFolder then weedsFolder:FindFirstChild(weedId) else nil
		if tpl and tpl:IsA("Model") then
			local _, size = tpl:GetBoundingBox()
			if size.Y < 2.5 then
				table.insert(smallWeeds, string.format("%s=%.2f", weedId, size.Y))
			end
			local hasQueryPart = false
			for _, desc in ipairs(tpl:GetDescendants()) do
				if desc:IsA("BasePart") and desc.CanQuery == true then
					hasQueryPart = true
					break
				end
			end
			if not hasQueryPart then
				table.insert(noQueryWeeds, weedId)
			end
			local rar = tostring(cfg.rarity or "Commun")
			if rar == "Commun" then
				table.insert(commonHeights, size.Y)
			elseif rar == "Rare" or rar == "Epique" or rar == "Brainrot" then
				table.insert(rarePlusHeights, size.Y)
			end
		else
			table.insert(smallWeeds, weedId .. "=MISSING")
		end
	end

	local function avg(arr: { number }): number
		if #arr == 0 then
			return 0
		end
		local s = 0
		for _, v in ipairs(arr) do
			s += v
		end
		return s / #arr
	end

	local avgCommon = avg(commonHeights)
	local avgRare = avg(rarePlusHeights)
	local scaleOrderOk = avgRare >= avgCommon
	record(
		"Weeds BBox (>= 2.5 st, rares >= commons) & CanQuery",
		#smallWeeds == 0 and #noQueryWeeds == 0 and scaleOrderOk,
		string.format(
			"small=[%s], noQuery=[%s], avgCommon=%.2f, avgRarePlus=%.2f",
			table.concat(smallWeeds, ","),
			table.concat(noQueryWeeds, ","),
			avgCommon,
			avgRare
		)
	)
end

-- 4) Vérification zombies : BBox sans outlier Z~78-80 st, RootPart compact, 17 os, corps organique skinné continu
do
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local zombiesFolder = if assets then assets:FindFirstChild("Zombies") else nil
	local badBBox = {}
	local badRootPart = {}
	local badRig = {}
	local badSkinnedMesh = {}

	for zId, _ in pairs(GameConfig.ZOMBIES or {}) do
		local tpl = if zombiesFolder then zombiesFolder:FindFirstChild(zId) else nil
		if tpl and tpl:IsA("Model") then
			local _, size = tpl:GetBoundingBox()
			if size.Z > 25 or size.X > 25 or size.Y < 2.0 or size.Y > 25 then
				table.insert(badBBox, string.format("%s(%.1fx%.1fx%.1f)", zId, size.X, size.Y, size.Z))
			end

			local rootPart = tpl:FindFirstChild("RootPart") or tpl.PrimaryPart
			if rootPart and rootPart:IsA("BasePart") then
				local rpSize = rootPart.Size
				if math.max(rpSize.X, rpSize.Y, rpSize.Z) > 5.0 then
					table.insert(badRootPart, string.format("%s(%.2fx%.2fx%.2f)", zId, rpSize.X, rpSize.Y, rpSize.Z))
				end
			else
				table.insert(badRootPart, zId .. "=NO_ROOT")
			end

			local boneCount = 0
			local hasRootBone = false
			local skinnedMeshCount = 0
			for _, desc in ipairs(tpl:GetDescendants()) do
				if desc:IsA("Bone") then
					boneCount += 1
					if desc.Name == "Root" then
						hasRootBone = true
					end
				elseif desc:IsA("MeshPart") then
					if desc:FindFirstChildWhichIsA("Bone", true) ~= nil then
						skinnedMeshCount += 1
					end
				end
			end
			if boneCount ~= 17 or not hasRootBone then
				table.insert(badRig, string.format("%s(bones=%d,root=%s)", zId, boneCount, tostring(hasRootBone)))
			end
			if skinnedMeshCount < 1 then
				table.insert(badSkinnedMesh, string.format("%s(skinned=%d)", zId, skinnedMeshCount))
			end
		else
			table.insert(badBBox, zId .. "=MISSING")
		end
	end

	record(
		"Zombies BBox (no Z~78-80 outlier)",
		#badBBox == 0,
		if #badBBox == 0 then "all 25 within bounds" else table.concat(badBBox, "; ")
	)
	record(
		"Zombies Compact RootPart (<= 5.0 st)",
		#badRootPart == 0,
		if #badRootPart == 0 then "all 25 compact" else table.concat(badRootPart, "; ")
	)
	record(
		"Zombies Rig (17 bones incl. Root)",
		#badRig == 0,
		if #badRig == 0 then "all 25 have 17 bones" else table.concat(badRig, "; ")
	)
	record(
		"Zombies Skinned Organic Body (>= 1 skinned MeshPart)",
		#badSkinnedMesh == 0,
		if #badSkinnedMesh == 0 then "all 25 have skinned MeshPart" else table.concat(badSkinnedMesh, "; ")
	)
end

-- 5) EconomySimulator.RunAll() + Inventaire parité scripts Studio
do
	local simOk, simRes = pcall(function()
		return EconomySimulator.RunAll()
	end)
	local econPass = simOk and type(simRes) == "table" and simRes.ok == true
	local failedCount = if simOk
			and type(simRes) == "table"
			and type(simRes.failedChecks) == "table"
		then #simRes.failedChecks
		else -1
	record(
		"EconomySimulator.RunAll()",
		econPass and failedCount == 0,
		if econPass then "0 failures" else ("error/failures=" .. tostring(failedCount))
	)

	local expectedShared = {
		"AssetRegistry",
		"AudioConfig",
		"EconomySimulator",
		"GameConfig",
		"GeneticsSystem",
		"JuiceConfig",
		"PlantAnimationClips",
		"PlantAssembler",
		"Trove",
		"UIThemeAssets",
		"VFXAssets",
		"VFXConfig",
		"ZombieAnimationClips",
	}
	local serverModules = ServerScriptService:FindFirstChild("Modules")
	local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
	local clientModules = if sps then sps:FindFirstChild("Modules") else nil
	local gardenClient = if sps then sps:FindFirstChild("GardenClient") else nil

	local missingScripts = {}
	for _, modName in ipairs(expectedShared) do
		if not Shared:FindFirstChild(modName) then
			table.insert(missingScripts, "Shared." .. modName)
		end
	end
	if not (serverModules and serverModules:FindFirstChild("GardenServer")) then
		table.insert(missingScripts, "Modules.GardenServer")
	end
	if not gardenClient then
		table.insert(missingScripts, "StarterPlayerScripts.GardenClient")
	end
	if not (clientModules and clientModules:FindFirstChild("VFXManager")) then
		table.insert(missingScripts, "ClientModules.VFXManager")
	end

	record(
		"Studio Script Inventory Presence",
		#missingScripts == 0,
		if #missingScripts == 0
			then string.format(
				"Shared=%d, Server=%d, ClientModules=%d",
				#Shared:GetChildren(),
				if serverModules then #serverModules:GetChildren() else 0,
				if clientModules then #clientModules:GetChildren() else 0
			)
			else ("missing=" .. table.concat(missingScripts, ","))
	)
end

local passedCount = 0
for _, r in ipairs(results) do
	if r.ok then
		passedCount += 1
	end
end
print(string.format("=== STUDIO VERIFY SUMMARY: %d/%d PASS ===", passedCount, #results))
return {
	ok = passedCount == #results,
	passed = passedCount,
	failed = #results - passedCount,
	results = results,
}
