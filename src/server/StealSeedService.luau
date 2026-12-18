--!strict
--[[
	================================================================================
	StealSeedService.luau — Arène PvP-lite « Steal a Seed » dans le Hub (Étape 20 bis)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle, son architecture et ses protections anti-duplication.

	Rôle du module :
	  - Faire apparaître périodiquement une Capsule de Graine Ultra-Rare au centre
	    du Hub (`GameWorld.Hub.StealArena`) sans jamais toucher aux plantes déjà
	    farmées sur les parcelles privées des joueurs.
	  - Gérer le ramassage via `ProximityPrompt`, le transport sur le dos du
	    porteur (vitesse légèrement réduite + blocage téléportation), le bouclier
	    temporaire (automatique à la prise + activable manuellement) et le vol /
	    interception par bousculade (`Shove`) validé côté serveur.
	  - Créditer de façon atomique et anti-duplication (`claimed` + registre
	    `deliveredEventIds`) la Graine Ultra-Rare et le bonus de BrainCash dès
	    que le porteur atteint physiquement sa propre parcelle.
	  - Répliquer l'état en temps réel sur `Workspace` via des attributs pour le
	    HUD client (`StealSeedUI`) et mettre à jour le panneau de l'arène.
	================================================================================
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type StealEventState = {
	eventId: string,
	seed: any,
	displayName: string,
	rarity: string,
	category: string,
	categoryLabel: string,
	color: Color3,
	seedLabel: string,
	state: "Available" | "Carried",
	carrier: Player?,
	shieldUntil: number,
	expiresAt: number,
	stealCount: number,
	claimed: boolean,
	worldCapsule: Model?,
	carriedVisual: BasePart?,
	shieldVisual: BasePart?,
	diedConn: RBXScriptConnection?,
	charRemovingConn: RBXScriptConnection?,
	pickedAtClock: number,
	pickupPos: Vector3?,
	lastCarrierPos: Vector3?,
	lastCarrierClock: number,
}

export type StealDeps = {
	GameConfig: any,
	GeneticsSystem: any,
	PlotManager: any,
	ProfileStore: any,
	GeneticsService: any,
	WeatherEventService: any?,
	LeaderboardService: any?,
	VisualFXRemote: RemoteEvent?,
	PushGameState: ((player: Player, mode: ("full" | "fast")?) -> ())?,
}

local StealSeedService = {}

local initialized = false
local arenaModel: Model? = nil
local deps: StealDeps = nil :: any

local activeEvent: StealEventState? = nil
local deliveredEventIds: { [string]: boolean } = {}
local deliveredEventOrder: { string } = {}
local MAX_DELIVERED_HISTORY = 128
local deliveredCount = 0
local eventCounter = 0

local LOCAL_FX_PROXIMITY_STUDS = 125

-- Envoie un VisualFX local uniquement aux joueurs proches de l'arène / de l'action (budget réseau 20 joueurs)
local function fireNearbyVisualFX(kind: string, payload: { [string]: any }, originPos: Vector3)
	if not deps.VisualFXRemote then
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			if (hrp.Position - originPos).Magnitude <= LOCAL_FX_PROXIMITY_STUDS then
				deps.VisualFXRemote:FireClient(p, kind, payload)
			end
		end
	end
end

local shoveCooldowns: { [number]: number } = {}
local shieldCooldowns: { [number]: number } = {}
local nextSpawnTime = 0
local lastBoardUpdate = 0
local loopStarted = false

-- Lecture centralisée des constantes STEAL_ARENA avec valeurs de repli sûres
local function getCfg(): { [string]: any }
	local raw = if deps
			and deps.GameConfig
			and type(deps.GameConfig.STEAL_ARENA) == "table"
		then deps.GameConfig.STEAL_ARENA
		else {}
	return {
		ARENA_CENTER = raw.ARENA_CENTER or Vector3.new(0, 0, -58),
		SPAWN_INTERVAL = tonumber(raw.SPAWN_INTERVAL) or 180,
		EVENT_DURATION = tonumber(raw.EVENT_DURATION) or 120,
		STEAL_EXTENSION_MIN_TIME = tonumber(raw.STEAL_EXTENSION_MIN_TIME) or 25,
		PICKUP_HOLD_DURATION = tonumber(raw.PICKUP_HOLD_DURATION) or 0.6,
		PICKUP_MAX_DISTANCE = tonumber(raw.PICKUP_MAX_DISTANCE) or 11,
		SHOVE_RANGE = tonumber(raw.SHOVE_RANGE) or 11,
		SHOVE_COOLDOWN = tonumber(raw.SHOVE_COOLDOWN) or 3.0,
		SHOVE_KNOCKBACK = tonumber(raw.SHOVE_KNOCKBACK) or 42,
		PICKUP_SHIELD_DURATION = tonumber(raw.PICKUP_SHIELD_DURATION) or 3.5,
		MANUAL_SHIELD_DURATION = tonumber(raw.MANUAL_SHIELD_DURATION) or 3.0,
		MANUAL_SHIELD_COOLDOWN = tonumber(raw.MANUAL_SHIELD_COOLDOWN) or 14.0,
		CARRIER_WALK_SPEED = tonumber(raw.CARRIER_WALK_SPEED) or 14.5,
		DEFAULT_WALK_SPEED = tonumber(raw.DEFAULT_WALK_SPEED) or 16,
		DELIVERY_CASH_BONUS = tonumber(raw.DELIVERY_CASH_BONUS) or 150,
		EXOTIC_CATEGORIES = raw.EXOTIC_CATEGORIES or { "FrutigerAero", "Cyberpunk", "Cristal" },
		BONUS_TRAITS = raw.BONUS_TRAITS or { "Perforant", "DoubleTir", "Epines", "Magnetique" },
	}
end

local function formatMMSS(seconds: number): string
	local secs = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", math.floor(secs / 60), secs % 60)
end

-- Synchronise les attributs globaux sur Workspace pour le HUD client
local function syncWorkspaceAttributes()
	local ev = activeEvent
	if ev and not ev.claimed then
		local nowClock = os.clock()
		local shieldRem = math.max(0, ev.shieldUntil - nowClock)
		local serverNow = Workspace:GetServerTimeNow()
		Workspace:SetAttribute("StealEventState", ev.state)
		Workspace:SetAttribute("StealNextSpawnTime", 0)
		Workspace:SetAttribute("StealEventEndTime", ev.expiresAt)
		Workspace:SetAttribute("StealCarrierUserId", if ev.carrier then ev.carrier.UserId else 0)
		Workspace:SetAttribute("StealCarrierName", if ev.carrier then ev.carrier.DisplayName else "")
		Workspace:SetAttribute("StealSeedLabel", ev.seedLabel)
		Workspace:SetAttribute("StealSeedRarity", ev.rarity)
		Workspace:SetAttribute("StealSeedCategory", ev.category)
		Workspace:SetAttribute("StealShieldRemaining", shieldRem)
		Workspace:SetAttribute("StealShieldEndTime", if shieldRem > 0 then serverNow + shieldRem else 0)
	else
		Workspace:SetAttribute("StealEventState", "Idle")
		Workspace:SetAttribute("StealNextSpawnTime", nextSpawnTime)
		Workspace:SetAttribute("StealEventEndTime", 0)
		Workspace:SetAttribute("StealCarrierUserId", 0)
		Workspace:SetAttribute("StealCarrierName", "")
		Workspace:SetAttribute("StealSeedLabel", "")
		Workspace:SetAttribute("StealSeedRarity", "")
		Workspace:SetAttribute("StealSeedCategory", "")
		Workspace:SetAttribute("StealShieldRemaining", 0)
		Workspace:SetAttribute("StealShieldEndTime", 0)
	end
end

-- Allume ou éteint le faisceau vertical doré de l'arène
local function setBeaconActive(active: boolean, color: Color3?)
	if not arenaModel then
		return
	end
	local beacon = arenaModel:FindFirstChild("BeaconBeam")
	if beacon and beacon:IsA("BasePart") then
		beacon.Transparency = if active then 0.7 else 1
		if color then
			beacon.Color = color
		end
	end
end

-- Met à jour le texte des panneaux StatusBoard de l'arène physique
local function updateArenaStatusBoard()
	if not arenaModel then
		return
	end
	local statusBoard = arenaModel:FindFirstChild("StatusBoard")
	if not statusBoard then
		return
	end

	local ev = activeEvent
	local msg = ""
	if ev and not ev.claimed then
		local rem = math.max(0, ev.expiresAt - os.time())
		if ev.state == "Available" then
			msg = string.format("💎 CAPSULE DISPONIBLE !\n%s • %s", ev.seedLabel, formatMMSS(rem))
		elseif ev.carrier then
			msg = string.format("🚨 PORTEUR : %s\n%s • %s", ev.carrier.DisplayName, ev.seedLabel, formatMMSS(rem))
		end
	else
		local untilSpawn = math.max(0, nextSpawnTime - os.time())
		msg = string.format("💎 ARÈNE STEAL A SEED\nProchaine Capsule : %s", formatMMSS(untilSpawn))
	end

	for _, desc in ipairs(statusBoard:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Name == "StatusLabel" then
			desc.Text = msg
		end
	end
end

-- Nettoie les visuels portés, la connexion Humanoid.Died et remet la vitesse normale
local function cleanupCarrierAttachments(ev: StealEventState, restorePlayer: Player?)
	if ev.diedConn then
		ev.diedConn:Disconnect()
		ev.diedConn = nil
	end
	if ev.charRemovingConn then
		ev.charRemovingConn:Disconnect()
		ev.charRemovingConn = nil
	end
	ev.lastCarrierPos = nil
	ev.lastCarrierClock = 0
	if ev.carriedVisual and ev.carriedVisual.Parent then
		ev.carriedVisual:Destroy()
	end
	ev.carriedVisual = nil
	if ev.shieldVisual and ev.shieldVisual.Parent then
		ev.shieldVisual:Destroy()
	end
	ev.shieldVisual = nil

	local target = restorePlayer or ev.carrier
	if target and target.Character then
		local hum = target.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = getCfg().DEFAULT_WALK_SPEED
		end
	end
end

-- Détruit complètement l'événement en cours (sans accorder aucune récompense)
local function destroyEventVisuals(ev: StealEventState)
	cleanupCarrierAttachments(ev, ev.carrier)
	if ev.worldCapsule and ev.worldCapsule.Parent then
		ev.worldCapsule:Destroy()
	end
	ev.worldCapsule = nil
	setBeaconActive(false, nil)
end

-- Calcule la position de spawn par défaut sur le piédestal de l'arène
local function getPedestalPosition(): Vector3
	if arenaModel then
		local anchor = arenaModel:FindFirstChild("PedestalAnchor")
		if anchor and anchor:IsA("BasePart") then
			return anchor.Position
		end
	end
	return getCfg().ARENA_CENTER + Vector3.new(0, 3.8, 0)
end

-- Tire une graine Ultra-Rare boostée pour l'arène (priorité aux espèces avancées + catégorie météo)
local function rollUltraRareSeed(forceCategory: string?): {
	seed: any,
	displayName: string,
	rarity: string,
	category: string,
	categoryLabel: string,
	color: Color3,
	seedLabel: string,
}
	local cfg = getCfg()
	local gc = deps.GameConfig
	local gs = deps.GeneticsSystem

	-- Choix d'espèce (80 % de chance d'espèce non-starter pour un vrai enjeu)
	local advancedPool: { string } = {}
	local allPool: { string } = {}
	for _, plantId in ipairs(gc.PLANT_ORDER or {}) do
		if gc.PLANTS[plantId] ~= nil then
			table.insert(allPool, plantId)
			if plantId ~= "TournesolSkibidi" and plantId ~= "PistoSigma" then
				table.insert(advancedPool, plantId)
			end
		end
	end
	local chosenSpecies = "PistoSigma"
	if #advancedPool > 0 and math.random() < 0.8 then
		chosenSpecies = advancedPool[math.random(1, #advancedPool)]
	elseif #allPool > 0 then
		chosenSpecies = allPool[math.random(1, #allPool)]
	end

	-- Choix catégorie V1.0 (orientée météo globale si active, sinon exotique)
	local chosenCat = "Cyberpunk"
	if type(forceCategory) == "string" and gc.CATEGORY_META and gc.CATEGORY_META[forceCategory] ~= nil then
		chosenCat = forceCategory
	else
		local globalCat = if deps.WeatherEventService and deps.WeatherEventService.GetActiveGlobalCategory
			then deps.WeatherEventService.GetActiveGlobalCategory()
			else nil
		if
			type(globalCat) == "string"
			and gc.CATEGORY_META
			and gc.CATEGORY_META[globalCat] ~= nil
			and math.random() < 0.75
		then
			chosenCat = globalCat
		else
			local exotics = cfg.EXOTIC_CATEGORIES
			chosenCat = exotics[math.random(1, #exotics)]
		end
	end

	local activeElems = gs.ACTIVE_ELEMENTS
	local chosenElem = activeElems[math.random(1, #activeElems)]
	local traits = cfg.BONUS_TRAITS
	local chosenTrait = traits[math.random(1, #traits)]

	local dnaInput = {
		Degats = math.random(3, 4),
		Cadence = math.random(2, 4),
		Vitalite = math.random(2, 3),
		Rendement = math.random(2, 3),
		Element = chosenElem,
		TraitSpecial = chosenTrait,
	}

	local seed = gs.CreateSeedInstance(chosenSpecies, dnaInput, nil, nil, chosenCat)
	local stats = gs.ComputeStats(seed.primaryId, seed.secondaryId, seed.dna, seed.rarity, seed.customName, seed.organs)

	local catMeta = gc.CATEGORY_META and gc.CATEGORY_META[chosenCat]
	local catLabel = if catMeta and catMeta.label then tostring(catMeta.label) else chosenCat
	local rarity = tostring(seed.rarity or "Epique")
	local color = (gc.SHOP_RARITY_COLORS and gc.SHOP_RARITY_COLORS[rarity])
		or (catMeta and catMeta.color)
		or Color3.fromRGB(255, 205, 65)
	local displayName = tostring(stats.displayName or chosenSpecies)
	local seedLabel = string.format("💎 %s [%s • %s]", displayName, rarity, catLabel)

	return {
		seed = seed,
		displayName = displayName,
		rarity = rarity,
		category = chosenCat,
		categoryLabel = catLabel,
		color = color,
		seedLabel = seedLabel,
	}
end

-- Crée ou affiche la bulle ForceField sur le porteur quand le bouclier est actif
local function ensureShieldVisual(ev: StealEventState)
	local carrier = ev.carrier
	local char = if carrier then carrier.Character else nil
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	if ev.shieldVisual and ev.shieldVisual.Parent == char then
		return
	end
	if ev.shieldVisual then
		ev.shieldVisual:Destroy()
		ev.shieldVisual = nil
	end

	local bubble = Instance.new("Part")
	bubble.Name = "StealShieldBubble"
	bubble.Shape = Enum.PartType.Ball
	bubble.Size = Vector3.new(7.5, 7.5, 7.5)
	bubble.CFrame = hrp.CFrame
	bubble.Color = Color3.fromRGB(72, 225, 255)
	bubble.Material = Enum.Material.ForceField
	bubble.Transparency = 0.25
	bubble.Anchored = false
	bubble.CanCollide = false
	bubble.CanQuery = false
	bubble.CanTouch = false
	bubble.Massless = true
	bubble.Parent = char

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = bubble
	weld.Parent = bubble

	ev.shieldVisual = bubble
end

local attachCarrierVisuals: (ev: StealEventState, player: Player) -> ()
local spawnWorldCapsuleAt: (ev: StealEventState, pos: Vector3) -> ()

-- Fait tomber la capsule au sol si le porteur meurt ou quitte la partie
local function dropCapsuleAt(ev: StealEventState, worldPos: Vector3, reason: string)
	if ev.claimed or activeEvent ~= ev then
		return
	end

	local oldCarrier = ev.carrier
	cleanupCarrierAttachments(ev, oldCarrier)
	ev.carrier = nil
	ev.state = "Available"
	ev.shieldUntil = 0

	-- Sécurité anti-hors-carte : si le joueur est tombé dans le vide, retour au piédestal
	local safePos = worldPos
	if safePos.Y < -5 or safePos.Y > 120 or safePos.Magnitude > 500 then
		safePos = getPedestalPosition()
	else
		safePos = Vector3.new(safePos.X, math.max(3.2, safePos.Y), safePos.Z)
	end

	spawnWorldCapsuleAt(ev, safePos)
	setBeaconActive(true, ev.color)
	syncWorkspaceAttributes()
	updateArenaStatusBoard()

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireAllClients("StealDropped", {
			position = safePos,
			reason = reason,
			seedLabel = ev.seedLabel,
		})
	end
end

-- Attache la capsule 3D + étiquette PORTEUR + suivi mort sur le porteur
attachCarrierVisuals = function(ev: StealEventState, player: Player)
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not char or not hrp or not hrp:IsA("BasePart") then
		return
	end

	if hum then
		hum.WalkSpeed = getCfg().CARRIER_WALK_SPEED
		ev.diedConn = hum.Died:Connect(function()
			if activeEvent == ev and ev.carrier == player and not ev.claimed then
				dropCapsuleAt(ev, hrp.Position, "died")
			end
		end)
	end
	-- Sécurité anti-exploit : fait tomber la capsule si le personnage est détruit/réinitialisé sans Humanoid.Died
	ev.charRemovingConn = player.CharacterRemoving:Connect(function()
		if activeEvent == ev and ev.carrier == player and not ev.claimed then
			local dropPos = if hrp and hrp.Parent then hrp.Position else (ev.lastCarrierPos or getPedestalPosition())
			dropCapsuleAt(ev, dropPos, "reset")
		end
	end)
	ev.pickedAtClock = os.clock()
	ev.pickupPos = hrp.Position
	ev.lastCarrierPos = hrp.Position
	ev.lastCarrierClock = os.clock()

	-- Utilise la Capsule Prix ADN 3D Blender GW2 si disponible
	local assetsF = ReplicatedStorage:FindFirstChild("Assets")
	local propsF = if assetsF then assetsF:FindFirstChild("Props") else nil
	local customCap = if propsF then propsF:FindFirstChild("StealArenaCapsule") else nil
	local orb: BasePart
	if customCap and customCap:IsA("BasePart") and customCap:GetAttribute("IsCustomBlenderAsset") == true then
		orb = customCap:Clone()
		orb.Name = "CarriedStealCapsule"
		orb.Size = customCap.Size * 0.78
	else
		local fallbackOrb = Instance.new("Part")
		fallbackOrb.Name = "CarriedStealCapsule"
		fallbackOrb.Shape = Enum.PartType.Ball
		fallbackOrb.Size = Vector3.new(2.6, 2.6, 2.6)
		fallbackOrb.Color = ev.color
		fallbackOrb.Material = Enum.Material.Neon
		orb = fallbackOrb
	end
	orb.CFrame = hrp.CFrame * CFrame.new(0, 1.4, 1.8)
	orb.Anchored = false
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.Massless = true
	orb.Parent = char

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = orb
	weld.Parent = orb

	local hl = Instance.new("Highlight")
	hl.Name = "CarrierCapsuleHighlight"
	hl.FillColor = ev.color
	hl.FillTransparency = 0.35
	hl.OutlineColor = Color3.new(1, 1, 1)
	hl.OutlineTransparency = 0
	hl.Parent = orb

	local bb = Instance.new("BillboardGui")
	bb.Name = "CarrierBillboard"
	bb.Adornee = orb
	bb.Size = UDim2.fromOffset(220, 48)
	bb.StudsOffset = Vector3.new(0, 3.2, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 360
	bb.Parent = orb

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(22, 16, 36)
	lbl.BackgroundTransparency = 0.15
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 15
	lbl.TextColor3 = Color3.fromRGB(255, 224, 72)
	lbl.TextStrokeTransparency = 0.2
	lbl.Text = "💎 PORTEUR • BOUSCULE (F) !"
	lbl.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = lbl

	ev.carriedVisual = orb
	if os.clock() < ev.shieldUntil then
		ensureShieldVisual(ev)
	end
end

-- Donne la capsule au joueur (ramassage sur piédestal ou au sol)
local function pickupEventForPlayer(ev: StealEventState, player: Player): boolean
	if ev.claimed or activeEvent ~= ev or ev.state ~= "Available" then
		return false
	end
	if not player.Parent or not deps.PlotManager.GetPlayerPlot(player) then
		return false
	end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hrp or not hrp:IsA("BasePart") or not hum or hum.Health <= 0 then
		return false
	end

	local cfg = getCfg()
	ev.state = "Carried"
	ev.carrier = player
	ev.shieldUntil = os.clock() + cfg.PICKUP_SHIELD_DURATION

	if ev.worldCapsule and ev.worldCapsule.Parent then
		ev.worldCapsule:Destroy()
	end
	ev.worldCapsule = nil
	setBeaconActive(false, nil)

	attachCarrierVisuals(ev, player)
	syncWorkspaceAttributes()
	updateArenaStatusBoard()

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireAllClients("StealPickedUp", {
			position = hrp.Position,
			carrierName = player.DisplayName,
			carrierUserId = player.UserId,
			seedLabel = ev.seedLabel,
			color = ev.color,
		})
	end

	return true
end

-- Crée le modèle physique de Capsule ramassable à une position donnée
spawnWorldCapsuleAt = function(ev: StealEventState, pos: Vector3)
	if ev.worldCapsule and ev.worldCapsule.Parent then
		ev.worldCapsule:Destroy()
	end

	local model = Instance.new("Model")
	model.Name = "StealArenaCapsule"

	local assetsF = ReplicatedStorage:FindFirstChild("Assets")
	local propsF = if assetsF then assetsF:FindFirstChild("Props") else nil
	local customCap = if propsF then propsF:FindFirstChild("StealArenaCapsule") else nil
	local core: BasePart
	if customCap and customCap:IsA("BasePart") and customCap:GetAttribute("IsCustomBlenderAsset") == true then
		core = customCap:Clone()
		core.Name = "CapsuleCore"
		core.CFrame = CFrame.new(pos)
		core.Anchored = true
		core.CanCollide = false
		core.Parent = model
	else
		local fallbackCore = Instance.new("Part")
		fallbackCore.Name = "CapsuleCore"
		fallbackCore.Shape = Enum.PartType.Ball
		fallbackCore.Size = Vector3.new(3.2, 3.2, 3.2)
		fallbackCore.CFrame = CFrame.new(pos)
		fallbackCore.Color = ev.color
		fallbackCore.Material = Enum.Material.Neon
		fallbackCore.Anchored = true
		fallbackCore.CanCollide = false
		fallbackCore.Parent = model
		core = fallbackCore

		local ring = Instance.new("Part")
		ring.Name = "OrbitRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.4, 4.4, 4.4)
		ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi * 0.5)
		ring.Color = Color3.fromRGB(255, 232, 96)
		ring.Material = Enum.Material.Neon
		ring.Anchored = true
		ring.CanCollide = false
		ring.Parent = model
	end

	local hl = Instance.new("Highlight")
	hl.Name = "CapsuleHighlight"
	hl.FillColor = ev.color
	hl.FillTransparency = 0.25
	hl.OutlineColor = Color3.new(1, 1, 1)
	hl.OutlineTransparency = 0
	hl.Parent = model

	local bb = Instance.new("BillboardGui")
	bb.Name = "CapsuleBillboard"
	bb.Adornee = core
	bb.Size = UDim2.fromOffset(250, 56)
	bb.StudsOffset = Vector3.new(0, 3.4, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 260
	bb.Parent = core

	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 1)
	title.BackgroundColor3 = Color3.fromRGB(20, 16, 36)
	title.BackgroundTransparency = 0.15
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 15
	title.TextWrapped = true
	title.TextColor3 = ev.color
	title.Text = ev.seedLabel
	title.Parent = bb

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = title

	local cfg = getCfg()
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "StealCapsulePrompt"
	prompt.ActionText = "Prendre la Capsule !"
	prompt.ObjectText = ev.seedLabel
	prompt.HoldDuration = cfg.PICKUP_HOLD_DURATION
	prompt.MaxActivationDistance = cfg.PICKUP_MAX_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Parent = core

	prompt.Triggered:Connect(function(playerWhoTriggered: Player)
		if activeEvent ~= ev or ev.claimed or ev.state ~= "Available" then
			return
		end
		local char = playerWhoTriggered.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if not hrp or not hrp:IsA("BasePart") then
			return
		end
		if (hrp.Position - core.Position).Magnitude > (cfg.PICKUP_MAX_DISTANCE + 4) then
			return
		end
		pickupEventForPlayer(ev, playerWhoTriggered)
	end)

	model.PrimaryPart = core
	model.Parent = arenaModel or Workspace
	ev.worldCapsule = model
end

-- Vérifie si le porteur est physiquement revenu dans sa propre parcelle pour livrer la capsule
local function checkCarrierDelivery(ev: StealEventState): boolean
	if ev.claimed or activeEvent ~= ev or ev.state ~= "Carried" or not ev.carrier then
		return false
	end
	if deliveredEventIds[ev.eventId] == true then
		return false
	end

	local player = ev.carrier
	if not player.Parent then
		return false
	end
	local plot = deps.PlotManager.GetPlayerPlot(player)
	if not plot then
		return false
	end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		-- Personnage manquant en cours de transport : fait tomber la capsule plutôt que bloquer l'arène
		dropCapsuleAt(ev, ev.lastCarrierPos or getPedestalPosition(), "reset")
		return false
	end

	-- Contrôle anti-téléportation / speed-hack serveur sur le déplacement du porteur
	local nowClock = os.clock()
	local cfgCheck = getCfg()
	local maxAllowedSpeed = math.max(cfgCheck.CARRIER_WALK_SPEED, cfgCheck.DEFAULT_WALK_SPEED) * 2.4
	if ev.lastCarrierPos and ev.lastCarrierClock > 0 then
		local dtMove = math.max(0.05, nowClock - ev.lastCarrierClock)
		local moved = (hrp.Position - ev.lastCarrierPos).Magnitude
		if moved > (maxAllowedSpeed * dtMove + 18) then
			dropCapsuleAt(ev, ev.lastCarrierPos, "teleport_blocked")
			return false
		end
	end
	ev.lastCarrierPos = hrp.Position
	ev.lastCarrierClock = nowClock

	local localPos = plot.originCFrame:PointToObjectSpace(hrp.Position)
	local insidePlot = (localPos.X >= -64 and localPos.X <= 42)
		and (math.abs(localPos.Z) <= 28)
		and (localPos.Y >= -4 and localPos.Y <= 25)
	if not insidePlot then
		return false
	end

	-- Vérification temps minimal réaliste depuis le ramassage (bloque les TP en 0.15 s)
	if ev.pickupPos then
		local distFromPickup = (hrp.Position - ev.pickupPos).Magnitude
		local minTransitSec = math.max(0, (distFromPickup - 22) / maxAllowedSpeed)
		if (nowClock - ev.pickedAtClock) < minTransitSec then
			dropCapsuleAt(ev, ev.pickupPos, "teleport_blocked")
			return false
		end
	end

	local profile = deps.ProfileStore.GetProfile(player)
	if not profile then
		return false
	end

	-- VERROU ATOMIQUE ANTI-DUPLICATION : marquer réclamé avant tout crédit de récompense
	ev.claimed = true
	deliveredEventIds[ev.eventId] = true
	table.insert(deliveredEventOrder, ev.eventId)
	while #deliveredEventOrder > MAX_DELIVERED_HISTORY do
		local oldest = table.remove(deliveredEventOrder, 1)
		if oldest then
			deliveredEventIds[oldest] = nil
		end
	end
	deliveredCount += 1
	activeEvent = nil

	cleanupCarrierAttachments(ev, player)
	setBeaconActive(false, nil)

	local cfg = getCfg()
	local outcome = deps.GeneticsService.GrantCustomSeedOrQueue(player, profile, ev.seed, "StealArena")
	local rebirthCount = math.max(0, math.floor(tonumber(profile.rebirthCount) or 0))
	local rebirthMult = if deps.GameConfig and type(deps.GameConfig.GetRebirthCashMultiplier) == "function"
		then (tonumber(deps.GameConfig.GetRebirthCashMultiplier(rebirthCount)) or 1)
		else 1
	local cashBonus = math.max(0, math.round(cfg.DELIVERY_CASH_BONUS * rebirthMult))
	local dropsCfg = if deps.GameConfig and type(deps.GameConfig.ORGAN_PARTS_DROPS) == "table"
		then deps.GameConfig.ORGAN_PARTS_DROPS
		else nil
	local partsBonus = math.max(0, math.floor(tonumber(dropsCfg and dropsCfg.STEAL_DELIVERY_BONUS) or 2))

	profile.cash += cashBonus
	if partsBonus > 0 then
		profile.organParts = math.max(0, math.floor(tonumber(profile.organParts) or 0)) + partsBonus
	end

	if deps.LeaderboardService and deps.LeaderboardService.OnPlayerScoreChanged then
		deps.LeaderboardService.OnPlayerScoreChanged(player, profile.bestWave, profile.cash, false)
	end
	if deps.PushGameState then
		deps.PushGameState(player, "full")
	end

	nextSpawnTime = os.time() + cfg.SPAWN_INTERVAL
	syncWorkspaceAttributes()
	updateArenaStatusBoard()

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireAllClients("StealDelivered", {
			position = hrp.Position,
			carrierName = player.DisplayName,
			carrierUserId = player.UserId,
			seedLabel = ev.seedLabel,
			cashBonus = cashBonus,
			organPartsBonus = partsBonus,
			outcome = outcome,
			color = ev.color,
		})
		if partsBonus > 0 then
			deps.VisualFXRemote:FireClient(player, "Toast", {
				message = string.format(
					"💎 Capsule livrée : +%d $ et +%d ⚙️ Pièces d'Organes !",
					cashBonus,
					partsBonus
				),
				color = Color3.fromRGB(115, 240, 175),
			})
		end
	end

	return true
end

function StealSeedService.Init(arena: Model?, serviceDeps: StealDeps)
	arenaModel = arena
	deps = serviceDeps
	initialized = true
	activeEvent = nil
	table.clear(deliveredEventIds)
	table.clear(deliveredEventOrder)
	table.clear(shoveCooldowns)
	table.clear(shieldCooldowns)
	deliveredCount = 0
	nextSpawnTime = os.time() + getCfg().SPAWN_INTERVAL
	syncWorkspaceAttributes()
	updateArenaStatusBoard()
end

-- Fait apparaître immédiatement une Capsule Ultra-Rare sur le piédestal du Hub
function StealSeedService.SpawnCapsule(categoryOverride: string?): StealEventState?
	if not initialized then
		return nil
	end
	if activeEvent then
		destroyEventVisuals(activeEvent)
		activeEvent = nil
	end

	local cfg = getCfg()
	eventCounter += 1
	local rolled = rollUltraRareSeed(categoryOverride)
	local ev: StealEventState = {
		eventId = string.format("steal_%d_%d", os.time(), eventCounter),
		seed = rolled.seed,
		displayName = rolled.displayName,
		rarity = rolled.rarity,
		category = rolled.category,
		categoryLabel = rolled.categoryLabel,
		color = rolled.color,
		seedLabel = rolled.seedLabel,
		state = "Available",
		carrier = nil,
		shieldUntil = 0,
		expiresAt = os.time() + cfg.EVENT_DURATION,
		stealCount = 0,
		claimed = false,
		worldCapsule = nil,
		carriedVisual = nil,
		shieldVisual = nil,
		diedConn = nil,
		charRemovingConn = nil,
		pickedAtClock = 0,
		pickupPos = nil,
		lastCarrierPos = nil,
		lastCarrierClock = 0,
	}

	activeEvent = ev
	local spawnPos = getPedestalPosition()
	spawnWorldCapsuleAt(ev, spawnPos)
	setBeaconActive(true, ev.color)
	syncWorkspaceAttributes()
	updateArenaStatusBoard()

	if deps.VisualFXRemote then
		deps.VisualFXRemote:FireAllClients("StealSpawned", {
			position = spawnPos,
			seedLabel = ev.seedLabel,
			rarity = ev.rarity,
			categoryLabel = ev.categoryLabel,
			color = ev.color,
		})
	end

	return ev
end

-- Annule proprement l'événement actif et programme le prochain cycle
function StealSeedService.ClearActiveEvent()
	if activeEvent then
		destroyEventVisuals(activeEvent)
		activeEvent = nil
	end
	nextSpawnTime = os.time() + getCfg().SPAWN_INTERVAL
	syncWorkspaceAttributes()
	updateArenaStatusBoard()
end

function StealSeedService.IsCarrier(player: Player): boolean
	return activeEvent ~= nil
		and not (activeEvent :: StealEventState).claimed
		and (activeEvent :: StealEventState).carrier == player
end

-- Gère les actions client ("Shove" pour voler/bousculer, "Shield" pour bouclier manuel)
function StealSeedService.HandleAction(player: Player, action: string): (boolean, string)
	if not initialized or not activeEvent then
		return false, "no_event"
	end
	local ev = activeEvent
	if ev.claimed or ev.state ~= "Carried" or not ev.carrier then
		return false, "not_carried"
	end
	if not deps.PlotManager.GetPlayerPlot(player) then
		return false, "no_plot"
	end

	local cfg = getCfg()
	local nowClock = os.clock()

	if action == "Shield" then
		if ev.carrier ~= player then
			return false, "not_carrier"
		end
		local lastUse = shieldCooldowns[player.UserId] or -math.huge
		if nowClock - lastUse < cfg.MANUAL_SHIELD_COOLDOWN then
			return false, "cooldown"
		end
		shieldCooldowns[player.UserId] = nowClock
		ev.shieldUntil = math.max(ev.shieldUntil, nowClock + cfg.MANUAL_SHIELD_DURATION)
		ensureShieldVisual(ev)
		syncWorkspaceAttributes()

		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			fireNearbyVisualFX("StealShield", {
				position = hrp.Position,
				carrierName = player.DisplayName,
			}, hrp.Position)
		end
		return true, "shield_activated"
	elseif action == "Shove" then
		local oldCarrier = ev.carrier
		if not oldCarrier or oldCarrier == player then
			return false, "invalid_target"
		end
		local lastShove = shoveCooldowns[player.UserId] or -math.huge
		if nowClock - lastShove < cfg.SHOVE_COOLDOWN then
			return false, "cooldown"
		end

		local attackerChar = player.Character
		local carrierChar = oldCarrier.Character
		local attackerHrp = if attackerChar then attackerChar:FindFirstChild("HumanoidRootPart") else nil
		local carrierHrp = if carrierChar then carrierChar:FindFirstChild("HumanoidRootPart") else nil
		local attackerHum = if attackerChar then attackerChar:FindFirstChildOfClass("Humanoid") else nil
		if not attackerHrp or not attackerHrp:IsA("BasePart") or not carrierHrp or not carrierHrp:IsA("BasePart") then
			return false, "missing_character"
		end
		if not attackerHum or attackerHum.Health <= 0 then
			return false, "dead"
		end

		if (attackerHrp.Position - carrierHrp.Position).Magnitude > cfg.SHOVE_RANGE then
			return false, "out_of_range"
		end

		shoveCooldowns[player.UserId] = nowClock

		-- Le bouclier bloque toute interception pendant sa fenêtre active
		if nowClock < ev.shieldUntil then
			fireNearbyVisualFX("StealBlocked", {
				position = carrierHrp.Position,
				attackerUserId = player.UserId,
				attackerName = player.DisplayName,
				carrierName = oldCarrier.DisplayName,
			}, carrierHrp.Position)
			return false, "shielded"
		end

		-- Transfert atomique du porteur + léger recul physique + bouclier de prise
		local pushDir = carrierHrp.Position - attackerHrp.Position
		if pushDir.Magnitude > 0.05 then
			local flatDir = Vector3.new(pushDir.X, 0.35, pushDir.Z).Unit
			carrierHrp.AssemblyLinearVelocity = flatDir * cfg.SHOVE_KNOCKBACK
		end

		cleanupCarrierAttachments(ev, oldCarrier)
		ev.carrier = player
		ev.shieldUntil = nowClock + cfg.PICKUP_SHIELD_DURATION
		ev.stealCount += 1
		ev.expiresAt = math.max(ev.expiresAt, os.time() + cfg.STEAL_EXTENSION_MIN_TIME)

		attachCarrierVisuals(ev, player)
		syncWorkspaceAttributes()
		updateArenaStatusBoard()

		fireNearbyVisualFX("StealIntercept", {
			position = attackerHrp.Position,
			oldCarrierName = oldCarrier.DisplayName,
			newCarrierName = player.DisplayName,
			newCarrierUserId = player.UserId,
			seedLabel = ev.seedLabel,
			color = ev.color,
		}, attackerHrp.Position)
		return true, "stolen"
	end

	return false, "unknown_action"
end

-- Libère proprement la capsule si le porteur quitte le serveur
function StealSeedService.OnPlayerRemoving(player: Player)
	shoveCooldowns[player.UserId] = nil
	shieldCooldowns[player.UserId] = nil
	local ev = activeEvent
	if not ev or ev.claimed or ev.carrier ~= player then
		return
	end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local dropPos = if hrp and hrp:IsA("BasePart") then hrp.Position else getPedestalPosition()
	dropCapsuleAt(ev, dropPos, "left")
end

-- Boucle de fond serveur (spawn périodique, expiration bouclier/événement, livraison parcelle)
function StealSeedService.StartLoop()
	if loopStarted then
		return
	end
	loopStarted = true

	task.spawn(function()
		while true do
			task.wait(0.15)
			if not initialized then
				continue
			end

			local nowOs = os.time()
			local nowClock = os.clock()
			local ev = activeEvent

			if not ev then
				if nowOs >= nextSpawnTime and #Players:GetPlayers() > 0 then
					StealSeedService.SpawnCapsule()
				elseif nowOs - lastBoardUpdate >= 1 then
					lastBoardUpdate = nowOs
					updateArenaStatusBoard()
				end
				continue
			end

			if nowOs >= ev.expiresAt then
				destroyEventVisuals(ev)
				activeEvent = nil
				nextSpawnTime = nowOs + getCfg().SPAWN_INTERVAL
				syncWorkspaceAttributes()
				updateArenaStatusBoard()
				if deps.VisualFXRemote then
					deps.VisualFXRemote:FireAllClients("StealExpired", {})
				end
				continue
			end

			-- Extinction visuelle du bouclier dès la fin de la protection
			if ev.shieldVisual and nowClock >= ev.shieldUntil then
				ev.shieldVisual:Destroy()
				ev.shieldVisual = nil
				syncWorkspaceAttributes()
			end

			-- Vérification de livraison sur la parcelle du porteur
			if ev.state == "Carried" and ev.carrier then
				if not ev.carrier.Parent then
					dropCapsuleAt(ev, getPedestalPosition(), "left")
				elseif checkCarrierDelivery(ev) then
					continue
				end
			end

			if nowOs - lastBoardUpdate >= 1 then
				lastBoardUpdate = nowOs
				updateArenaStatusBoard()
			end
		end
	end)
end

-- Hooks de test réservés exclusivement à Roblox Studio (`RunService:IsStudio()`)
function StealSeedService.GetDebugState(): { [string]: any }
	local ev = activeEvent
	return {
		state = if ev and not ev.claimed then ev.state else "Idle",
		eventId = if ev then ev.eventId else nil,
		carrierUserId = if ev and ev.carrier then ev.carrier.UserId else 0,
		stealCount = if ev then ev.stealCount else 0,
		shieldActive = ev ~= nil and os.clock() < ev.shieldUntil,
		deliveredCount = deliveredCount,
		seedLabel = if ev then ev.seedLabel else "",
	}
end

function StealSeedService.ForcePickupForTest(player: Player): boolean
	if not RunService:IsStudio() or not activeEvent then
		return false
	end
	return pickupEventForPlayer(activeEvent, player)
end

function StealSeedService.ForceDeliveryCheckForTest(): boolean
	if not RunService:IsStudio() or not activeEvent then
		return false
	end
	return checkCarrierDelivery(activeEvent)
end

-- Simule une interception en Studio pour tester bouclier et transfert même avec 1 joueur connecté
function StealSeedService.SimulateShoveForTest(attacker: Player, bypassShield: boolean?): (boolean, string)
	if not RunService:IsStudio() or not activeEvent then
		return false, "no_event"
	end
	local ev = activeEvent
	if ev.claimed or ev.state ~= "Carried" then
		return false, "not_carried"
	end
	if bypassShield == true then
		ev.shieldUntil = 0
		if ev.shieldVisual then
			ev.shieldVisual:Destroy()
			ev.shieldVisual = nil
		end
	end
	local cfg = getCfg()
	local nowClock = os.clock()
	if nowClock < ev.shieldUntil then
		return false, "shielded"
	end
	local oldCarrier = ev.carrier
	cleanupCarrierAttachments(ev, oldCarrier)
	ev.carrier = attacker
	ev.shieldUntil = nowClock + cfg.PICKUP_SHIELD_DURATION
	ev.stealCount += 1
	attachCarrierVisuals(ev, attacker)
	syncWorkspaceAttributes()
	updateArenaStatusBoard()
	return true, "stolen"
end

return StealSeedService
