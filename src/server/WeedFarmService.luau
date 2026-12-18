--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = (require :: any)(Shared:WaitForChild("GameConfig"))
local AssetRegistry = (require :: any)(Shared:WaitForChild("AssetRegistry"))

export type WeedPullMeta = {
	weedId: string,
	rarity: string,
	baseReward: number,
	comboCount: number,
	comboMultiplier: number,
	color: Color3?,
	organPartChance: number?,
	bonusTwoPartsChance: number?,
	dewChance: number?,
	compostChance: number?,
	guaranteedDew: number?,
	speedBuffPct: number?,
	speedBuffSec: number?,
	comboWindowBonusSec: number?,
	fireRateBuffPct: number?,
	fireRateBuffSec: number?,
	fertilizerChance: number?,
	questPullCount: number?,
	dnaFragments: number?,
	capsuleFragments: number?,
	unlocksTitle: string?,
	unlocksPorchDeco: string?,
}

export type WeedPullCallback = (Player, number, Vector3, string, WeedPullMeta?) -> ()

type WeedConfig = {
	name: string,
	reward: number?,
	cashReward: number?,
	weight: number?,
	spawnWeight: number?,
	rarity: string?,
	color: Color3?,
	organPartChance: number?,
	organChance: number?,
	bonusTwoPartsChance: number?,
	comboGraceBonus: number?,
	holdDuration: number?,
	dewChance: number?,
	compostChance: number?,
	guaranteedDew: number?,
	speedBuffPct: number?,
	speedBuffSec: number?,
	comboWindowBonusSec: number?,
	fireRateBuffPct: number?,
	fireRateBuffSec: number?,
	fertilizerChance: number?,
	questPullCount: number?,
	dnaFragments: number?,
	capsuleFragments: number?,
	unlocksTitle: string?,
	unlocksPorchDeco: string?,
}

type WeedEntry = {
	id: string,
	cfg: WeedConfig,
	weight: number,
}

local MAX_WEEDS = 16
local BOUNDS_X = 18
local BOUNDS_Z = 14
local WEED_Y_OFFSET = 1
local MAX_PULL_DISTANCE = 35
local WEED_PULL_COOLDOWN = 0.18
local MIN_WEED_SPACING = 5.1
local BORDER_MARGIN = 2.5

local WeedFarmService = {}

local initialized = false
local weedsContainer: Instance? = nil
local weedFloor: BasePart? = nil
local fallbackCFrame = CFrame.new()
local pullCallback: WeedPullCallback? = nil
local activeWeedCount = 0
local weedEntries: { WeedEntry } = {}
local totalWeight = 0
local lastPullByPlayer: { [Player]: number } = {}
local comboByPlayer: {
	[Player]: { count: number, lastPullTime: number, graceBonus: number, windowUntil: number? },
} =
	{}

Players.PlayerRemoving:Connect(function(player: Player)
	lastPullByPlayer[player] = nil
	comboByPlayer[player] = nil
end)

local function buildWeedEntries()
	table.clear(weedEntries)
	totalWeight = 0

	local weedsTable = GameConfig.WEED_TYPES or GameConfig.WEEDS
	if type(weedsTable) ~= "table" then
		return
	end

	for key, cfg in pairs(weedsTable) do
		if type(cfg) == "table" then
			local id = if type(key) == "string" then key else tostring((cfg :: any).id or key)
			local weight = tonumber((cfg :: any).weight or (cfg :: any).spawnWeight) or 1
			if weight <= 0 then
				weight = 1
			end
			table.insert(weedEntries, {
				id = id,
				cfg = cfg :: WeedConfig,
				weight = weight,
			})
			totalWeight += weight
		end
	end
end

local function countActiveByRarity(): { [string]: number }
	local counts: { [string]: number } = {}
	if not weedsContainer then
		return counts
	end
	for _, child in ipairs(weedsContainer:GetChildren()) do
		local r = tostring(child:GetAttribute("WeedRarity") or "Commun")
		counts[r] = (counts[r] or 0) + 1
	end
	return counts
end

local function pickRandomWeed(): WeedEntry?
	if #weedEntries == 0 then
		return nil
	end

	-- Respecte les quotas simultanés PLAN_10 (Commun 9-11, PeuCommun 2-4, Rare 1-2, Epique max 1, Brainrot max 1)
	local caps = GameConfig.WEED_RESOURCE_CAPS
	local quotas = if type(caps) == "table" then caps.rarityQuotas else nil
	local activeCounts = countActiveByRarity()
	local eligible: { WeedEntry } = {}
	local eligibleWeight = 0

	for _, entry in ipairs(weedEntries) do
		local r = tostring(entry.cfg.rarity or "Commun")
		local q = if type(quotas) == "table" then quotas[r] else nil
		local maxAllowed = if type(q) == "table" and tonumber(q.max) then tonumber(q.max) :: number else 99
		if (activeCounts[r] or 0) < maxAllowed then
			table.insert(eligible, entry)
			eligibleWeight += entry.weight
		end
	end

	local pool = if #eligible > 0 then eligible else weedEntries
	local wTotal = if #eligible > 0 then eligibleWeight else totalWeight

	local roll = math.random() * wTotal
	local cumulative = 0
	for _, entry in ipairs(pool) do
		cumulative += entry.weight
		if roll <= cumulative then
			return entry
		end
	end

	return pool[#pool]
end

local function getComboWindow(): number
	local cfgWindow = GameConfig.WEED_COMBO and tonumber(GameConfig.WEED_COMBO.WINDOW_SECONDS)
	return if cfgWindow and cfgWindow > 0 then cfgWindow else 4.0
end

local function getComboMultiplier(count: number): number
	if type(GameConfig.GetWeedComboMultiplier) == "function" then
		return GameConfig.GetWeedComboMultiplier(count)
	end
	if count >= 10 then
		return 1.5
	elseif count >= 6 then
		return 1.3
	elseif count >= 3 then
		return 1.15
	end
	return 1.0
end

function WeedFarmService.GetPlayerCombo(player: Player): (number, number)
	local entry = comboByPlayer[player]
	if not entry then
		return 0, 1.0
	end
	if (os.clock() - entry.lastPullTime) > (getComboWindow() + (entry.graceBonus or 0)) then
		return 0, 1.0
	end
	return entry.count, getComboMultiplier(entry.count)
end

local function pickRandomPhrase(rarity: string?): string
	local byRarity = GameConfig.WEED_SCREAM_PHRASES_BY_RARITY
	if rarity and type(byRarity) == "table" and type(byRarity[rarity]) == "table" and #byRarity[rarity] > 0 then
		local list = byRarity[rarity]
		return tostring(list[math.random(1, #list)])
	end
	local phrases = GameConfig.WEED_SCREAM_PHRASES
	if type(phrases) == "table" and #phrases > 0 then
		return tostring(phrases[math.random(1, #phrases)])
	end
	return "AAAHHH!"
end

local function getAttachPart(instance: Instance): BasePart?
	if instance:IsA("BasePart") then
		return instance
	end
	if instance:IsA("Model") then
		if instance.PrimaryPart then
			return instance.PrimaryPart
		end
		return instance:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

-- Nettoie défensivement tout adornment/bloc debug jaune parasite sur le clone d'herbe
-- (sans jamais toucher aux modèles originaux de ReplicatedStorage.Assets.Weeds)
local function sanitizeSpawnedWeed(weedInstance: Instance)
	local function sanitizeNode(inst: Instance)
		if inst:IsA("SelectionBox") or inst:IsA("Highlight") or inst:IsA("HandleAdornment") then
			inst:Destroy()
			return
		end
		if inst:IsA("BasePart") then
			local nameLower = string.lower(inst.Name)
			if inst.Name == "Root" or inst.Name == "RootPart" or inst.Name == "OriginPart" then
				inst.Transparency = 1
				inst.CanCollide = false
				inst.CanQuery = false
				inst.CanTouch = false
			elseif
				string.find(nameLower, "debug", 1, true)
				or string.find(nameLower, "selection", 1, true)
				or string.find(nameLower, "bounds", 1, true)
				or string.find(nameLower, "hitbox", 1, true)
				or string.find(nameLower, "centerdash", 1, true)
			then
				inst:Destroy()
			else
				-- Garantit que toute partie visible d'herbe reste cliquable / raycastable sur mobile
				inst.CanQuery = true
			end
		end
	end

	sanitizeNode(weedInstance)
	for _, desc in ipairs(weedInstance:GetDescendants()) do
		sanitizeNode(desc)
	end
end

-- Nettoie défensivement la zone WeedZone au démarrage (adornments debug + CenterDash chevauchant)
local function sanitizeWeedZoneEnvironment(weedZoneModel: Model)
	for _, desc in ipairs(weedZoneModel:GetDescendants()) do
		if
			desc:IsA("SelectionBox")
			or desc:IsA("Highlight")
			or desc:IsA("HandleAdornment")
			or (desc:IsA("BasePart") and desc.Name == "CenterDash")
		then
			desc:Destroy()
		end
	end

	local hub = weedZoneModel.Parent
	local avenue = if hub then hub:FindFirstChild("CentralAvenue") else nil
	if avenue then
		for _, child in ipairs(avenue:GetChildren()) do
			if child:IsA("BasePart") and child.Name == "CenterDash" then
				local halfZ = math.max(4.0, child.Size.Z * 0.5)
				local posZ = child.Position.Z
				local overlapsWeedZone = (posZ + halfZ) >= -24.5 and (posZ - halfZ) <= 24.5
				local overlapsPlaza = (posZ + halfZ) >= 17.0 and (posZ - halfZ) <= 43.0
				if math.abs(child.Position.X) <= 24 and (overlapsWeedZone or overlapsPlaza) then
					child:Destroy()
				end
			end
		end
	end
end

local function getSpawnCFrame(): CFrame
	local baseCFrame = if weedFloor then weedFloor.CFrame else fallbackCFrame
	-- Aligne exactement le pivot de l'herbe (minY = 0) sur la face supérieure de WeedFloor
	local topOffset = if weedFloor then weedFloor.Size.Y * 0.5 else WEED_Y_OFFSET
	local maxRx = math.max(4, BOUNDS_X - BORDER_MARGIN)
	local maxRz = math.max(4, BOUNDS_Z - BORDER_MARGIN)
	local minSq = MIN_WEED_SPACING * MIN_WEED_SPACING

	local existingPositions: { Vector3 } = {}
	if weedsContainer then
		for _, child in ipairs(weedsContainer:GetChildren()) do
			if child:IsA("Model") then
				table.insert(existingPositions, child:GetPivot().Position)
			elseif child:IsA("BasePart") then
				table.insert(existingPositions, child.Position)
			end
		end
	end

	-- 64 candidats + repli max-min pour éviter tout chevauchement avec les herbes agrandies (M5)
	local chosenCF: CFrame? = nil
	local bestCandCF: CFrame? = nil
	local bestMinDistSq = -1
	for _ = 1, 64 do
		local rx = (math.random() * 2 - 1) * maxRx
		local rz = (math.random() * 2 - 1) * maxRz
		local yaw = math.random() * math.pi * 2
		local candCF = baseCFrame * CFrame.new(rx, topOffset, rz) * CFrame.Angles(0, yaw, 0)
		local candPos = candCF.Position
		local candMinSq = math.huge
		local ok = true
		for _, exPos in ipairs(existingPositions) do
			local dx = candPos.X - exPos.X
			local dz = candPos.Z - exPos.Z
			local dSq = dx * dx + dz * dz
			if dSq < candMinSq then
				candMinSq = dSq
			end
			if dSq < minSq then
				ok = false
			end
		end
		if candMinSq > bestMinDistSq then
			bestMinDistSq = candMinSq
			bestCandCF = candCF
		end
		if ok then
			chosenCF = candCF
			break
		end
	end

	if chosenCF then
		return chosenCF
	end
	if bestCandCF then
		return bestCandCF
	end
	local rx = (math.random() * 2 - 1) * maxRx
	local rz = (math.random() * 2 - 1) * maxRz
	return baseCFrame * CFrame.new(rx, topOffset, rz) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
end

local function spawnSingleWeed()
	if not initialized or not weedsContainer then
		return
	end
	if activeWeedCount >= MAX_WEEDS then
		return
	end

	local entry = pickRandomWeed()
	if not entry then
		return
	end

	local weedInstance: Instance? = AssetRegistry.CloneWeed(entry.id)
	if not weedInstance then
		task.delay(5, function()
			if initialized and activeWeedCount < MAX_WEEDS then
				spawnSingleWeed()
			end
		end)
		return
	end

	-- Garde-fou : supprime tout SelectionBox/Highlight/adornment/bloc debug parasite sur le clone
	sanitizeSpawnedWeed(weedInstance)

	local randomScale = 0.85 + math.random() * 0.40
	local targetCFrame = getSpawnCFrame()
	if weedInstance:IsA("Model") then
		-- Multiplie par l'échelle calibrée du modèle (préserve ~2.95 st sur RougiPousse Scale=1 ou autres 3.5714x)
		weedInstance:ScaleTo(math.max(0.2, weedInstance:GetScale() * randomScale))
		weedInstance:PivotTo(targetCFrame)
	elseif weedInstance:IsA("BasePart") then
		weedInstance.Size = weedInstance.Size * randomScale
		weedInstance.CFrame = targetCFrame
	end
	weedInstance:SetAttribute("WeedId", entry.id)
	-- Attribue explicitement `WeedType` et `WeedRarity` pour VFXManager et quotas PLAN_10
	weedInstance:SetAttribute("WeedType", entry.id)
	weedInstance:SetAttribute("WeedRarity", tostring(entry.cfg.rarity or "Commun"))
	local finalScale = if weedInstance:IsA("Model") then weedInstance:GetScale() else randomScale
	weedInstance:SetAttribute("WeedScale", finalScale)

	local attachPart = getAttachPart(weedInstance)
	if not attachPart then
		weedInstance:Destroy()
		task.delay(5, function()
			if initialized and activeWeedCount < MAX_WEEDS then
				spawnSingleWeed()
			end
		end)
		return
	end

	local cfg = entry.cfg
	local holdDuration = math.max(0.05, tonumber(cfg.holdDuration) or 0.35)
	weedInstance:SetAttribute("HoldDuration", holdDuration)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PullWeedPrompt"
	prompt.HoldDuration = holdDuration
	prompt.ActionText = "Arracher"
	prompt.ObjectText = cfg.name or entry.id
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachPart

	local clickDetector = Instance.new("ClickDetector")
	clickDetector.Name = "PullWeedClick"
	clickDetector.MaxActivationDistance = 14
	clickDetector.Parent = weedInstance

	weedInstance.Parent = weedsContainer
	activeWeedCount += 1

	local pulled = false

	local function handlePull(player: Player, fromClick: boolean?)
		if pulled or not initialized then
			return
		end
		if not player or not player:IsA("Player") or not player.Parent then
			return
		end

		local now = os.clock()
		local lastPull = lastPullByPlayer[player]
		-- Alignement anti-bypass : un clic instantané respecte le vrai holdDuration de l'herbe
		local requiredCooldown = if fromClick then math.max(WEED_PULL_COOLDOWN, holdDuration) else WEED_PULL_COOLDOWN
		if lastPull and (now - lastPull) < requiredCooldown then
			return
		end

		local pos = attachPart.Position
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if humanoid and humanoid.Health <= 0 then
			return
		end
		local rootPart = if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		local maxDist = if fromClick then 16 else MAX_PULL_DISTANCE
		if not rootPart or (rootPart.Position - pos).Magnitude > maxDist then
			return
		end
		lastPullByPlayer[player] = now

		pulled = true
		prompt.Enabled = false
		clickDetector.MaxActivationDistance = 0

		local rarity = tostring(cfg.rarity or "Commun")
		local baseWindow = getComboWindow()
		local comboEntry = comboByPlayer[player]
		local rigolBoost = if comboEntry and comboEntry.windowUntil and now < comboEntry.windowUntil then 2.0 else 0
		local comboWindow = baseWindow + rigolBoost
		local comboCount = 1
		local prevGrace = if comboEntry then (comboEntry.graceBonus or 0) else 0
		if comboEntry and (now - comboEntry.lastPullTime) <= (comboWindow + prevGrace) then
			comboCount = comboEntry.count + 1
		end
		-- Bonus de fenêtre combo accordé par Paniquille (+0.5 s) ou Rigol'Herbe (fenêtre élargie à 6 s pendant 15 s)
		local nextGrace = math.max(0, tonumber(cfg.comboGraceBonus) or 0)
		local nextWindowUntil = if (tonumber(cfg.comboWindowBonusSec) or 0) > 0
			then now + math.max(10, tonumber(cfg.speedBuffSec) or 15)
			elseif comboEntry and comboEntry.windowUntil and now < comboEntry.windowUntil then comboEntry.windowUntil
			else nil
		comboByPlayer[player] = {
			count = comboCount,
			lastPullTime = now,
			graceBonus = nextGrace,
			windowUntil = nextWindowUntil,
		}
		local comboMultiplier = getComboMultiplier(comboCount)

		local phrase = pickRandomPhrase(rarity)
		local baseReward = tonumber(cfg.cashReward or cfg.reward) or 5
		local reward = math.max(1, math.round(baseReward * comboMultiplier))
		if pullCallback then
			local okCb, errCb = pcall(pullCallback, player, reward, pos, phrase, {
				weedId = entry.id,
				rarity = rarity,
				baseReward = baseReward,
				comboCount = comboCount,
				comboMultiplier = comboMultiplier,
				color = cfg.color,
				organPartChance = tonumber(cfg.organPartChance or cfg.organChance) or 0,
				bonusTwoPartsChance = tonumber(cfg.bonusTwoPartsChance) or 0,
				dewChance = tonumber(cfg.dewChance) or 0,
				compostChance = tonumber(cfg.compostChance) or 0,
				guaranteedDew = tonumber(cfg.guaranteedDew) or 0,
				speedBuffPct = tonumber(cfg.speedBuffPct) or 0,
				speedBuffSec = tonumber(cfg.speedBuffSec) or 0,
				comboWindowBonusSec = tonumber(cfg.comboWindowBonusSec) or 0,
				fireRateBuffPct = tonumber(cfg.fireRateBuffPct) or 0,
				fireRateBuffSec = tonumber(cfg.fireRateBuffSec) or 0,
				fertilizerChance = tonumber(cfg.fertilizerChance) or 0,
				questPullCount = tonumber(cfg.questPullCount) or 1,
				dnaFragments = tonumber(cfg.dnaFragments) or 0,
				capsuleFragments = tonumber(cfg.capsuleFragments) or 0,
				unlocksTitle = if type(cfg.unlocksTitle) == "string" then cfg.unlocksTitle else nil,
				unlocksPorchDeco = if type(cfg.unlocksPorchDeco) == "string" then cfg.unlocksPorchDeco else nil,
			})
			if not okCb then
				warn("[WeedFarmService] pullCallback error:", errCb)
			end
		end

		activeWeedCount = math.max(0, activeWeedCount - 1)
		task.spawn(function()
			if weedInstance.Parent then
				local startCF = if weedInstance:IsA("Model")
					then weedInstance:GetPivot()
					elseif weedInstance:IsA("BasePart") then weedInstance.CFrame
					else nil
				if startCF then
					local offsets = { -0.22, 0.22, -0.18, 0.18 }
					for i, dx in ipairs(offsets) do
						if not weedInstance.Parent then
							break
						end
						local animCF = startCF * CFrame.new(dx, i * 0.14, (i % 2 == 0 and 0.15 or -0.15))
						if weedInstance:IsA("Model") then
							weedInstance:PivotTo(animCF)
						elseif weedInstance:IsA("BasePart") then
							weedInstance.CFrame = animCF
						end
						task.wait(0.04)
					end
				end
			end
			if weedInstance.Parent then
				weedInstance:Destroy()
			end
		end)

		local regrowDelay = 3 + math.random() * 3
		task.delay(regrowDelay, function()
			if initialized then
				spawnSingleWeed()
			end
		end)
	end

	prompt.Triggered:Connect(function(player: Player)
		handlePull(player, false)
	end)
	clickDetector.MouseClick:Connect(function(player: Player)
		handlePull(player, true)
	end)
end

--[[
	Initializes the screaming weed farm inside the given WeedZone model.
]]
function WeedFarmService.Init(weedZoneModel: Model, onWeedPulled: WeedPullCallback)
	assert(weedZoneModel and weedZoneModel:IsA("Model"), "WeedFarmService.Init requires a valid WeedZone Model")
	assert(type(onWeedPulled) == "function", "WeedFarmService.Init requires an onWeedPulled callback")

	pullCallback = onWeedPulled
	fallbackCFrame = weedZoneModel:GetPivot()
	sanitizeWeedZoneEnvironment(weedZoneModel)

	local floorInst = weedZoneModel:FindFirstChild("WeedFloor", true)
	weedFloor = if floorInst and floorInst:IsA("BasePart") then floorInst else nil

	local container = weedZoneModel:FindFirstChild("WeedsContainer")
	if not container then
		local newFolder = Instance.new("Folder")
		newFolder.Name = "WeedsContainer"
		newFolder.Parent = weedZoneModel
		container = newFolder
	end
	weedsContainer = container

	for _, child in ipairs((container :: Instance):GetChildren()) do
		child:Destroy()
	end
	activeWeedCount = 0

	buildWeedEntries()
	initialized = true

	for _ = 1, MAX_WEEDS do
		spawnSingleWeed()
	end
end

return WeedFarmService
