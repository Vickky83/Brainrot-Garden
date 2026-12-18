--!strict
--[[
	================================================================================
	VFXAssets.luau — Registre Central des Assets VFX Blender 5.3 (Étape 32)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Centralise les `rbxassetid://` générés dans Blender 5.3 et uploadés via
	    Open Cloud :
	      * 8 Flipbooks 4×4 (512×512 PNG RGBA blanc pur `#FFFFFF` tintable)
	      * 3 Textures de traînées / faisceaux (256×256 PNG RGBA `#FFFFFF`)
	      * 4 Sets PBR sans couture pour `MaterialVariant` (Color, Normal, Roughness)
	      * 4 Noms de templates `MeshPart` stockés dans `ReplicatedStorage.Assets.VFX`
	  - Les entrées encore vides (`""`) sont ignorées par `GetAllAssetIds()` afin
	    que `ContentProvider:PreloadAsync` ne reçoive jamais d'ID vide.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type MaterialMapSet = {
	ColorMap: string,
	NormalMap: string,
	RoughnessMap: string,
}

local VFXAssets = {}

-- 8 Flipbooks 4×4 (16 frames, 128×128 par cellule, blanc pur #FFFFFF tintable en Luau)
VFXAssets.Flipbooks = {
	AcidSplash = "rbxassetid://74209040249174",
	CartoonImpact = "rbxassetid://83671019198571",
	MuzzlePop = "rbxassetid://90741652529636",
	CartoonFireBlast = "rbxassetid://118784538002514",
	IceShatter = "rbxassetid://93782731296182",
	GlitchPixel = "rbxassetid://71403811673936",
	ShockRing = "rbxassetid://74775203589412",
	SparkleBubble = "rbxassetid://136678549452106",
} :: { [string]: string }

-- 3 Textures de Trail / Beam (256×256 PNG RGBA blanc pur #FFFFFF)
VFXAssets.Trails = {
	CleanStreak = "rbxassetid://132253152176737",
	AcidDrip = "rbxassetid://102458535116534",
	EnergyRibbon = "rbxassetid://127796042509462",
} :: { [string]: string }

-- 4 Sets PBR sans couture pour MaterialVariant dans MaterialService (Tier 2)
VFXAssets.Materials = {
	BrainrotCore = {
		ColorMap = "rbxassetid://111341390036983",
		NormalMap = "rbxassetid://119706519072165",
		RoughnessMap = "rbxassetid://106360577492627",
	},
	FrutigerAero = {
		ColorMap = "rbxassetid://84140746073867",
		NormalMap = "rbxassetid://120056568731084",
		RoughnessMap = "rbxassetid://116539070932364",
	},
	Cyberpunk = {
		ColorMap = "rbxassetid://130241804368285",
		NormalMap = "rbxassetid://128640754530107",
		RoughnessMap = "rbxassetid://123083962694491",
	},
	Cristal = {
		ColorMap = "rbxassetid://106489535058157",
		NormalMap = "rbxassetid://126285151848594",
		RoughnessMap = "rbxassetid://125491101310717",
	},
} :: { [string]: MaterialMapSet }

-- Noms des 3 MeshParts low-poly (< 250 tris) placés dans ReplicatedStorage.Assets.VFX
VFXAssets.MeshNames = {
	ShockRing = "VFXMesh_ShockRing",
	ImpactBurst = "VFXMesh_ImpactBurst",
	DNAHelix = "VFXMesh_DNAHelix",
}

-- Récupère un template MeshPart VFX dans ReplicatedStorage.Assets.VFX sans bloquer
function VFXAssets.GetMeshTemplate(meshName: string): MeshPart?
	if type(meshName) ~= "string" or meshName == "" then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if not assets then
		return nil
	end
	local vfxFolder = assets:FindFirstChild("VFX")
	if not vfxFolder then
		return nil
	end
	local found = vfxFolder:FindFirstChild(meshName)
	if found and found:IsA("MeshPart") then
		return found
	end
	return nil
end

-- Retourne tous les rbxassetid:// non vides pour le préchargement client sécurisé
function VFXAssets.GetAllAssetIds(): { string }
	local seen: { [string]: boolean } = {}
	local result: { string } = {}

	local function pushIfValid(id: unknown)
		if type(id) == "string" and id ~= "" and not seen[id] then
			seen[id] = true
			table.insert(result, id)
		end
	end

	for _, id in pairs(VFXAssets.Flipbooks) do
		pushIfValid(id)
	end
	for _, id in pairs(VFXAssets.Trails) do
		pushIfValid(id)
	end
	for _, matSet in pairs(VFXAssets.Materials) do
		pushIfValid(matSet.ColorMap)
		pushIfValid(matSet.NormalMap)
		pushIfValid(matSet.RoughnessMap)
	end

	return result
end

return VFXAssets
