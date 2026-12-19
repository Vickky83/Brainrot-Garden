--!strict
--[[
	================================================================================
	PlantVisualsAndTools.luau — Pousse, HUD Plante, Outils (Arrosage/Rosée) & Jus 4s
	================================================================================
	Rôle dans Brainrot Garden :
	  - Anime l'apparition/pousse des plantes (`animatePlantGrow`, pose `GrowDone = true`
	    pour déverrouiller les animations `Motor6D.C0` client).
	  - Construit et met à jour le `BillboardGui` d'état (`attachPlantStatusGui`,
	    `updatePlantStatusGui` avec diff anti-réplication), les PV (`updatePlantHpVisuals`)
	    et les outils (`updatePlantToolVisuals`, `ApplyFreeWateringToPlot`,
	    `ApplyDewBetweenWaves`).
	  - Pilote la jauge et le déclenchement du Coup de Jus `4 s` (`getJuiceConfig`,
	    `addJuiceGauge`, `addJuiceDamage`, `resetAllPlantsJuiceBoost`, `TriggerJuiceBoost`).
	================================================================================
]]

local TweenService = game:GetService("TweenService")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local CombatVFXBatcher = require(script.Parent:WaitForChild("CombatVFXBatcher"))

type PlotRuntimeState = CombatTypes.PlotRuntimeState
type PlantRuntime = CombatTypes.PlantRuntime

local S = CombatTypes.State
local PlantVisualsAndTools = {}

-- Dimensions canoniques du BillboardGui 3D (réinitialisées après Model:ScaleTo pour éviter l'agrandissement ×2,857)
local STATUS_GUI_SIZE = UDim2.fromScale(1.85, 0.62)
local STATUS_GUI_OFFSET = Vector3.new(0, 3.5, 0)
local STATUS_GUI_MAX_DIST = 30

local function normalizePlantStatusGui(gui: BillboardGui)
	gui.Size = STATUS_GUI_SIZE
	gui.StudsOffset = STATUS_GUI_OFFSET
	gui.MaxDistance = STATUS_GUI_MAX_DIST
	gui.Enabled = true
end

function PlantVisualsAndTools.animatePlantGrow(plantModel: Model, targetCFrame: CFrame)
	local growSeq = tonumber(plantModel:GetAttribute("MoveSeq")) or 0
	plantModel:PivotTo(targetCFrame)
	plantModel:ScaleTo(0.35)

	local scaleValue = Instance.new("NumberValue")
	scaleValue.Value = 0.35

	local conn: RBXScriptConnection? = nil
	conn = scaleValue.Changed:Connect(function(newScale: number)
		if
			not plantModel.Parent
			or (tonumber(plantModel:GetAttribute("MoveSeq")) or 0) ~= growSeq
			or plantModel:GetAttribute("GrowDone") == true
		then
			if conn then
				conn:Disconnect()
			end
			scaleValue:Destroy()
			return
		end
		plantModel:ScaleTo(math.max(0.05, newScale))
		plantModel:PivotTo(targetCFrame)
	end)

	local tween = TweenService:Create(
		scaleValue,
		TweenInfo.new(CombatTypes.PLANT_GROW_DURATION_SEC, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Value = 1.0 }
	)
	tween.Completed:Connect(function()
		if conn then
			conn:Disconnect()
		end
		if
			plantModel.Parent
			and (tonumber(plantModel:GetAttribute("MoveSeq")) or 0) == growSeq
			and plantModel:GetAttribute("GrowDone") ~= true
		then
			plantModel:ScaleTo(1.0)
			plantModel:PivotTo(targetCFrame)
			plantModel:SetAttribute("GrowDone", true)
			local attachPart = CombatTypes.getAttachPart(plantModel)
			local statusGui = if attachPart then attachPart:FindFirstChild("PlantStatusGui") else nil
			if not statusGui then
				statusGui = plantModel:FindFirstChild("PlantStatusGui", true)
			end
			if statusGui and statusGui:IsA("BillboardGui") then
				normalizePlantStatusGui(statusGui)
			end
		end
		scaleValue:Destroy()
	end)
	tween:Play()
end

function PlantVisualsAndTools.attachPlantStatusGui(
	plantModel: Model
): (BillboardGui?, Frame?, TextLabel?, Frame?, Frame?)
	local attachPart = CombatTypes.getAttachPart(plantModel)
	if not attachPart then
		return nil, nil, nil, nil, nil
	end

	local existing = attachPart:FindFirstChild("PlantStatusGui")
	if existing then
		existing:Destroy()
	end

	-- BillboardGui dimensionné en studs 3D (Scale) et masqué jusqu'à la fin de la pousse
	local gui = Instance.new("BillboardGui")
	gui.Name = "PlantStatusGui"
	gui.StudsOffset = STATUS_GUI_OFFSET
	gui.Size = STATUS_GUI_SIZE
	gui.MaxDistance = STATUS_GUI_MAX_DIST
	gui.AlwaysOnTop = false
	gui.LightInfluence = 0
	gui.Enabled = plantModel:GetAttribute("GrowDone") == true
	gui.Parent = attachPart

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
	container.BackgroundTransparency = 0.22
	container.BorderSizePixel = 0
	container.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.22, 0)
	corner.Parent = container

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 90, 120)
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Parent = container

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.BackgroundTransparency = 1
	statusLabel.Position = UDim2.fromScale(0.05, 0.06)
	statusLabel.Size = UDim2.fromScale(0.90, 0.44)
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.TextScaled = true
	statusLabel.TextColor3 = Color3.new(1, 1, 1)
	statusLabel.Text = "⏱️ --"
	statusLabel.Parent = container

	local textConstraint = Instance.new("UITextSizeConstraint")
	textConstraint.MinTextSize = 8
	textConstraint.MaxTextSize = 16
	textConstraint.Parent = statusLabel

	local barBg = Instance.new("Frame")
	barBg.Name = "BarBg"
	barBg.Position = UDim2.fromScale(0.06, 0.56)
	barBg.Size = UDim2.fromScale(0.88, 0.17)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 46, 62)
	barBg.BorderSizePixel = 0
	barBg.Parent = container

	local barBgCorner = Instance.new("UICorner")
	barBgCorner.CornerRadius = UDim.new(0.5, 0)
	barBgCorner.Parent = barBg

	local barFill = Instance.new("Frame")
	barFill.Name = "BarFill"
	barFill.Size = UDim2.fromScale(0, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(95, 225, 120)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBg

	local barFillCorner = Instance.new("UICorner")
	barFillCorner.CornerRadius = UDim.new(0.5, 0)
	barFillCorner.Parent = barFill

	-- Mini-barre de PV des plantes (masquée tant que PV >= maxHp, visible dès que la plante subit des dégâts)
	local hpBarBg = Instance.new("Frame")
	hpBarBg.Name = "HpBarBg"
	hpBarBg.Position = UDim2.fromScale(0.06, 0.78)
	hpBarBg.Size = UDim2.fromScale(0.88, 0.14)
	hpBarBg.BackgroundColor3 = Color3.fromRGB(22, 30, 40)
	hpBarBg.BorderSizePixel = 0
	hpBarBg.Visible = false
	hpBarBg.Parent = container

	local hpBarBgCorner = Instance.new("UICorner")
	hpBarBgCorner.CornerRadius = UDim.new(0.5, 0)
	hpBarBgCorner.Parent = hpBarBg

	local hpBarStroke = Instance.new("UIStroke")
	hpBarStroke.Color = Color3.fromRGB(52, 68, 88)
	hpBarStroke.Thickness = 1
	hpBarStroke.Transparency = 0.2
	hpBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	hpBarStroke.Parent = hpBarBg

	local hpBarFill = Instance.new("Frame")
	hpBarFill.Name = "HpBarFill"
	hpBarFill.Size = UDim2.fromScale(1, 1)
	hpBarFill.BackgroundColor3 = Color3.fromRGB(73, 198, 82)
	hpBarFill.BorderSizePixel = 0
	hpBarFill.Parent = hpBarBg

	local hpBarFillCorner = Instance.new("UICorner")
	hpBarFillCorner.CornerRadius = UDim.new(0.5, 0)
	hpBarFillCorner.Parent = hpBarFill

	return gui, barFill, statusLabel, hpBarBg, hpBarFill
end

-- Met à jour immédiatement la mini-barre de PV et l'attribut `PlantHpRatio` sur le modèle
-- Helpers Coup de Jus / Survoltage (jauge parcelle 0..100 + réplication bridée)
function PlantVisualsAndTools.getJuiceConfig(): { [string]: number }
	local cfg = if S.ctx
			and S.ctx.GameConfig
			and type(S.ctx.GameConfig.JUICE_BOOST_CONFIG) == "table"
		then S.ctx.GameConfig.JUICE_BOOST_CONFIG
		else nil
	return {
		durationSec = if cfg and tonumber(cfg.durationSec) then tonumber(cfg.durationSec) :: number else 4.0,
		gaugeMax = if cfg and tonumber(cfg.gaugeMax) then tonumber(cfg.gaugeMax) :: number else 100,
		gainPerKill = if cfg and tonumber(cfg.gainPerKill) then tonumber(cfg.gainPerKill) :: number else 5,
		damagePerGaugePoint = if cfg and tonumber(cfg.damagePerGaugePoint)
			then tonumber(cfg.damagePerGaugePoint) :: number
			else 40,
		gainPerWaveClear = if cfg and tonumber(cfg.gainPerWaveClear)
			then tonumber(cfg.gainPerWaveClear) :: number
			else 25,
		syncIntervalSec = if cfg and tonumber(cfg.syncIntervalSec)
			then tonumber(cfg.syncIntervalSec) :: number
			else 0.5,
		syncDeltaThreshold = if cfg and tonumber(cfg.syncDeltaThreshold)
			then tonumber(cfg.syncDeltaThreshold) :: number
			else 5,
	}
end

function PlantVisualsAndTools.addJuiceGauge(state: PlotRuntimeState, delta: number, forceSync: boolean?)
	if not state or state.isBenchmarkPlot or delta <= 0 then
		return
	end
	local jc = PlantVisualsAndTools.getJuiceConfig()
	local maxGauge = jc.gaugeMax
	local prev = math.clamp(state.juiceGauge or 0, 0, maxGauge)
	local nextVal = math.clamp(prev + delta, 0, maxGauge)
	if nextVal == prev and not forceSync then
		return
	end
	state.juiceGauge = nextVal

	if not state.owner or not state.owner.Parent or not S.ctx or type(S.ctx.PushGameState) ~= "function" then
		return
	end
	local now = os.clock()
	local lastVal = state.lastSyncedJuiceGauge or 0
	local lastClock = state.lastJuiceGaugeSyncClock or 0
	if
		forceSync == true
		or nextVal >= maxGauge
		or math.abs(nextVal - lastVal) >= jc.syncDeltaThreshold
		or (now - lastClock) >= jc.syncIntervalSec
	then
		state.lastSyncedJuiceGauge = nextVal
		state.lastJuiceGaugeSyncClock = now
		S.ctx.PushGameState(state.owner, "fast")
	end
end

function PlantVisualsAndTools.addJuiceDamage(state: PlotRuntimeState, damageDealt: number)
	if not state or state.isBenchmarkPlot or damageDealt <= 0 then
		return
	end
	local jc = PlantVisualsAndTools.getJuiceConfig()
	local perPt = math.max(1, jc.damagePerGaugePoint)
	state.juiceDmgAccum = (state.juiceDmgAccum or 0) + damageDealt
	if state.juiceDmgAccum >= perPt then
		local pts = math.floor(state.juiceDmgAccum / perPt)
		state.juiceDmgAccum -= pts * perPt
		PlantVisualsAndTools.addJuiceGauge(state, pts, false)
	end
end

function PlantVisualsAndTools.resetAllPlantsJuiceBoost(state: PlotRuntimeState)
	if not state or not state.plants then
		return
	end
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	for r = 1, rows do
		local rowT = state.plants[r]
		if rowT then
			for c = 1, cols do
				local plant = rowT[c]
				if plant then
					plant.juiceBoostUntil = 0
					plant.isJuiceBoostAttr = false
					if plant.model and plant.model.Parent then
						plant.model:SetAttribute("IsJuiceBoosted", false)
					end
				end
			end
		end
	end
end

-- Réplication VFX Brûlure/Gel et autres utilitaires HP plantes
function PlantVisualsAndTools.updatePlantHpVisuals(plant: PlantRuntime)
	local maxHp = math.max(1, plant.maxHp)
	local ratio = math.clamp(plant.hp / maxHp, 0, 1)
	local roundedRatio = math.floor(ratio * 100 + 0.5) / 100
	if plant.model and plant.model.Parent and plant.lastHpRatio ~= roundedRatio then
		plant.model:SetAttribute("PlantHpRatio", roundedRatio)
	end
	plant.lastHpRatio = roundedRatio

	local hpBg = plant.statusHpBarBg
	local hpFill = plant.statusHpBarFill
	if not hpBg or not hpBg.Parent or not hpFill or not hpFill.Parent then
		return
	end

	local isDamaged = plant.hp < maxHp and plant.hp > 0
	hpBg.Visible = isDamaged
	if isDamaged then
		hpFill.Size = UDim2.fromScale(ratio, 1)
		local nextColor: Color3
		if ratio > 0.60 then
			nextColor = Color3.fromRGB(73, 198, 82)
		elseif ratio >= 0.25 then
			nextColor = Color3.fromRGB(255, 216, 89)
		else
			nextColor = Color3.fromRGB(230, 72, 78)
		end
		if plant.lastHpColor ~= nextColor then
			plant.lastHpColor = nextColor
			hpFill.BackgroundColor3 = nextColor
		end
	end
end

function PlantVisualsAndTools.updatePlantStatusGui(plant: PlantRuntime, now: number)
	PlantVisualsAndTools.updatePlantHpVisuals(plant)
	if not plant.statusGui or not plant.statusGui.Parent then
		return
	end
	-- Filet de sécurité : ré-applique la taille canonique après Model:ScaleTo une fois la pousse terminée
	if plant.model ~= nil and plant.model:GetAttribute("GrowDone") == true then
		if
			plant.statusGui.MaxDistance > STATUS_GUI_MAX_DIST + 0.5
			or plant.statusGui.Size ~= STATUS_GUI_SIZE
			or not plant.statusGui.Enabled
		then
			normalizePlantStatusGui(plant.statusGui)
		end
	end
	local interval = math.max(0.1, plant.harvestInterval)
	local progress = if plant.harvestReady then 1 else math.clamp(plant.harvestTimer / interval, 0, 1)
	local quantizedRatio = math.floor(progress * 20 + 0.5) / 20
	local isWatered = now < plant.wateredUntil
	local hasFert = plant.fertilizerCharges > 0

	if plant.statusBarFill then
		if plant.lastBarRatio ~= quantizedRatio then
			plant.lastBarRatio = quantizedRatio
			plant.statusBarFill.Size = UDim2.fromScale(quantizedRatio, 1)
		end
		local nextBarColor: Color3
		if plant.harvestReady then
			nextBarColor = Color3.fromRGB(255, 215, 65)
		elseif isWatered then
			nextBarColor = Color3.fromRGB(75, 195, 255)
		elseif hasFert then
			nextBarColor = Color3.fromRGB(255, 190, 55)
		else
			nextBarColor = Color3.fromRGB(95, 225, 120)
		end
		if plant.lastBarColor ~= nextBarColor then
			plant.lastBarColor = nextBarColor
			plant.statusBarFill.BackgroundColor3 = nextBarColor
		end
	end

	if plant.statusLabel then
		local nextText: string
		local nextTextColor: Color3
		-- Libellés compacts pour garder le BillboardGui 3D lisible sans encombrer l'écran
		if plant.harvestReady then
			nextText = if hasFert then string.format("✨ PRÊTE! x%d", plant.fertilizerCharges) else "✨ PRÊTE!"
			nextTextColor = Color3.fromRGB(255, 225, 90)
		else
			local remainingSec = math.max(0, math.ceil(interval - plant.harvestTimer))
			if isWatered and hasFert then
				nextText = string.format("💧✨%d %ds", plant.fertilizerCharges, remainingSec)
				nextTextColor = Color3.fromRGB(130, 230, 255)
			elseif isWatered then
				nextText = string.format("💧 %ds", remainingSec)
				nextTextColor = Color3.fromRGB(115, 220, 255)
			elseif hasFert then
				nextText = string.format("✨ x%d %ds", plant.fertilizerCharges, remainingSec)
				nextTextColor = Color3.fromRGB(255, 215, 85)
			else
				nextText = string.format("⏱️ %ds", remainingSec)
				nextTextColor = Color3.new(1, 1, 1)
			end
		end
		if plant.lastStatusText ~= nextText then
			plant.lastStatusText = nextText
			plant.statusLabel.Text = nextText
		end
		if plant.lastTextColor ~= nextTextColor then
			plant.lastTextColor = nextTextColor
			plant.statusLabel.TextColor3 = nextTextColor
		end
	end
end

-- Les VFX d'arrosage et d'engrais sont rendus côté client par `VFXManager` via les attributs
-- de tuile (`Watered`, `FertilizerCharges`) et les événements `PlantWatered` / `PlantFertilized`.
function PlantVisualsAndTools.updatePlantToolVisuals(plant: PlantRuntime, now: number)
	if not plant.model or not plant.model.Parent then
		return
	end
	local isWatered = now < plant.wateredUntil
	if plant.model:GetAttribute("Watered") ~= isWatered then
		plant.model:SetAttribute("Watered", isWatered)
	end
	if plant.model:GetAttribute("FertilizerCharges") ~= plant.fertilizerCharges then
		plant.model:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
end

function PlantVisualsAndTools.ApplyFreeWateringToPlot(state: PlotRuntimeState, duration: number?): number
	local dur = tonumber(duration) or 60
	local now = os.clock()
	local count = 0
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	for r = 1, rows do
		for c = 1, cols do
			local plant = state.plants[r][c]
			if plant then
				plant.wateredUntil = math.max(plant.wateredUntil, now + dur)
				plant.waterBoostAppliedThisCycle = false
				plant.isWateredVisual = true
				PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
				local tile = CombatTypes.getPlotTileInstance(state.plot, r, c)
				if tile then
					tile:SetAttribute("Watered", true)
				end
				count += 1
			end
		end
	end
	return count
end

--[[
	Applique automatiquement la Rosée stockée (`profile.weedProgress.dew`, max 3)
	entre les vagues sur les plantes ayant besoin d'eau ou de soin léger.
]]
function PlantVisualsAndTools.ApplyDewBetweenWaves(state: PlotRuntimeState?, profile: { [string]: any }?): number
	if not state or state.waveActive or state.gameOver or type(profile) ~= "table" then
		return 0
	end
	local wp = profile.weedProgress
	if type(wp) ~= "table" or (tonumber(wp.dew) or 0) <= 0 then
		return 0
	end

	local now = os.clock()
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	local applied = 0
	while (tonumber(wp.dew) or 0) > 0 do
		local bestPlant: PlantRuntime? = nil
		local bestScore = -1
		for r = 1, rows do
			for c = 1, cols do
				local plant = state.plants[r][c]
				if plant and plant.hp > 0 then
					local needWater = now >= plant.wateredUntil
					local missingRatio = (plant.maxHp - plant.hp) / math.max(1, plant.maxHp)
					if needWater or missingRatio > 0 then
						local score = (if missingRatio > 0 then 2 + missingRatio else 0) + (if needWater then 1 else 0)
						if score > bestScore then
							bestScore = score
							bestPlant = plant
						end
					end
				end
			end
		end

		if not bestPlant then
			break
		end
		wp.dew = math.max(0, math.floor(tonumber(wp.dew) or 0) - 1)
		bestPlant.wateredUntil = math.max(bestPlant.wateredUntil, now + 20)
		bestPlant.waterBoostAppliedThisCycle = false
		bestPlant.isWateredVisual = true
		bestPlant.hp = math.min(bestPlant.maxHp, bestPlant.hp + math.max(8, math.round(bestPlant.maxHp * 0.12)))
		PlantVisualsAndTools.updatePlantToolVisuals(bestPlant, now)
		PlantVisualsAndTools.updatePlantStatusGui(bestPlant, now)
		local tile = CombatTypes.getPlotTileInstance(state.plot, bestPlant.row, bestPlant.col)
		if tile then
			tile:SetAttribute("Watered", true)
		end
		applied += 1
	end

	if applied > 0 and state.owner and state.owner.Parent then
		S.ctx.Remotes.VisualFX:FireClient(state.owner, "Toast", {
			message = string.format("💧 %d× Rosée appliquée : plantes arrosées (20 s) & soignées !", applied),
			color = Color3.fromRGB(106, 230, 255),
			sound = "Water",
		})
	end
	return applied
end

--[[
	Déclenche le « Coup de Jus / Survoltage » (4,0 s) sur une plante vivante.
	Exige `state.juiceGauge >= 100`, une vague en cours, et une plante non déjà survoltée.
]]
function PlantVisualsAndTools.TriggerJuiceBoost(
	player: Player,
	plot: { [string]: any },
	row: number,
	col: number
): (boolean, string?)
	local state = if plot then S.plotStates[plot.id] else nil
	if not state or state.owner ~= player or state.gameOver then
		return false, "Parcelle indisponible."
	end
	if not state.waveActive then
		return false, "⚡ Lance une vague pour activer le Coup de Jus !"
	end
	local jc = PlantVisualsAndTools.getJuiceConfig()
	if (state.juiceGauge or 0) < jc.gaugeMax then
		return false, "⚡ Jauge de Coup de Jus pas encore pleine !"
	end

	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	if row < 1 or row > rows or col < 1 or col > cols then
		return false, "Tuile invalide."
	end
	local plant = state.plants[row][col]
	if not plant or plant.hp <= 0 then
		return false, "Aucune plante vivante sur cette tuile !"
	end

	local now = os.clock()
	if S.PlantAbilities and type(S.PlantAbilities.IsJuiceBoostActive) == "function" then
		if S.PlantAbilities.IsJuiceBoostActive(plant, now) then
			return false, "⚡ Cette plante est déjà en Survoltage !"
		end
	elseif (tonumber(plant.juiceBoostUntil) or 0) > now then
		return false, "⚡ Cette plante est déjà en Survoltage !"
	end

	local dur = jc.durationSec
	state.juiceGauge = 0
	state.juiceDmgAccum = 0
	state.lastSyncedJuiceGauge = 0
	state.lastJuiceGaugeSyncClock = now
	plant.juiceBoostUntil = now + dur
	plant.isJuiceBoostAttr = true
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("IsJuiceBoosted", true)
	end

	local pos = plant.worldPos or (state.plot.originCFrame * CFrame.new(plant.localX, 2.5, plant.localZ)).Position
	CombatVFXBatcher.queueCombatVFX(state, "JB", pos, Color3.fromRGB(255, 224, 70), nil, {
		t = "JB",
		x = pos.X,
		y = pos.Y,
		zNum = pos.Z,
		species = plant.plantId,
		elem = plant.element,
		pModel = plant.model,
	})
	CombatVFXBatcher.queuePlantAnimAction(state, plant, "JB", 1)

	local profile = if S.ctx and S.ctx.ProfileStore then S.ctx.ProfileStore.GetProfile(player) else nil
	if profile and type(profile.stats) == "table" then
		profile.stats.juiceBoostsUsed = (tonumber(profile.stats.juiceBoostsUsed) or 0) + 1
	end
	if S.ctx and S.ctx.QuestService and type(S.ctx.QuestService.RecordQuestProgress) == "function" then
		S.ctx.QuestService.RecordQuestProgress(player, "JuiceBoost", 1)
	end

	if S.ctx and type(S.ctx.PushGameState) == "function" then
		S.ctx.PushGameState(player, "fast")
	end
	return true, nil
end

return PlantVisualsAndTools
