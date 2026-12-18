--!strict
--[[
	================================================================================
	PlantGridAndInspect.luau — Grille de Parcelle, Récolte, Inspection & Déplacement
	================================================================================
	Rôle dans Brainrot Garden :
	  - Valide les coordonnées de tuile joueur (`validatePlayerPlotTile`), retire
	    les plantes proprement (`removePlantFromPlot`) et gère la récolte manuelle
	    (`performHarvest`).
	  - Construit les payloads d'inspection 3D/gènes (`buildPlantInspectPayload`),
	    les cooldowns de graines (`GetSeedCooldownsPayload`) et les instantanés
	    d'armée pour la récolte hors-ligne (`BuildPlotArmySnapshot`, `notifyPlotArmyChanged`).
	  - Permet le déplacement gratuit d'une plante entre deux vagues (`MovePlantOnPlot`).
	================================================================================
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local CombatVFXBatcher = require(script.Parent:WaitForChild("CombatVFXBatcher"))
local PlantVisualsAndTools = require(script.Parent:WaitForChild("PlantVisualsAndTools"))

type PlotRuntimeState = CombatTypes.PlotRuntimeState
type PlantRuntime = CombatTypes.PlantRuntime

local S = CombatTypes.State
local PlantGridAndInspect = {}

function PlantGridAndInspect.removePlantFromPlot(
	state: PlotRuntimeState,
	row: number,
	col: number,
	killedInCombat: boolean?
)
	local rowTable = state.plants[row]
	if not rowTable then
		return
	end
	local plant = rowTable[col]
	if not plant then
		return
	end

	if killedInCombat == true then
		CombatVFXBatcher.queueCombatVFX(state, "P", plant.worldPos, nil, nil, { sp = plant.plantId })
		if S.PlantAbilities and type(S.PlantAbilities.OnPlantDestroyed) == "function" then
			S.PlantAbilities.OnPlantDestroyed(S.abilityHelpers, state, plant, nil)
		end
	end

	plant.juiceBoostUntil = 0
	plant.isJuiceBoostAttr = false
	rowTable[col] = nil
	if state.rowPlantCount then
		state.rowPlantCount[row] = math.max(0, (state.rowPlantCount[row] or 0) - 1)
	end
	if plant.model and plant.model.Parent then
		plant.model:Destroy()
	end
	-- Fermer le panneau d'inspection côté client si la plante vient d'être retirée/détruite
	if state.owner and state.owner.Parent then
		S.ctx.Remotes.InspectPlant:FireClient(state.owner, {
			closed = true,
			plotId = state.plotId,
			row = row,
			col = col,
		})
	end

	local tile = CombatTypes.getPlotTileInstance(state.plot, row, col)
	if tile then
		tile:SetAttribute("Occupied", false)
		tile:SetAttribute("PlantId", "")
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("Watered", false)
		tile:SetAttribute("Stunned", false)
		tile:SetAttribute("FertilizerCharges", 0)
		tile:SetAttribute("HarvestProgress", 0)
		local prompt = tile:FindFirstChild("HarvestPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt:Destroy()
		end
	end
end

function PlantGridAndInspect.validatePlayerPlotTile(
	player: Player,
	plotId: any,
	row: any,
	col: any,
	requireUnlocked: boolean
): (any, PlotRuntimeState?, number?, number?)
	if not S.ctx.IsFiniteInt(row) or not S.ctx.IsFiniteInt(col) then
		return nil, nil, nil, nil
	end
	local r = math.floor(row)
	local c = math.floor(col)
	if r < 1 or r > CombatTypes.getGridRows() or c < 1 or c > CombatTypes.getGridCols() then
		return nil, nil, nil, nil
	end

	local profile = S.ctx.ProfileStore.GetProfile(player)
	local plot = S.ctx.GetPlayerPlot(player)
	if not profile or not plot then
		return nil, nil, nil, nil
	end
	if plot.ownerUserId ~= player.UserId then
		return nil, nil, nil, nil
	end
	if plotId ~= nil and (not S.ctx.IsFiniteInt(plotId) or plotId ~= plot.id) then
		return nil, nil, nil, nil
	end
	if not S.ctx.IsPlayerNearPlot(player, plot) then
		return nil, nil, nil, nil
	end

	local state = S.plotStates[plot.id]
	if not state then
		return nil, nil, nil, nil
	end

	if requireUnlocked then
		if S.ctx.GameConfig.GRID.IsRowUnlocked(r, profile.unlockedParcelTier) ~= true then
			return nil, nil, nil, nil
		end
		local tile = CombatTypes.getPlotTileInstance(plot, r, c)
		if tile and tile:GetAttribute("Unlocked") ~= true then
			return nil, nil, nil, nil
		end
	end

	return profile, state, r, c
end

function PlantGridAndInspect.performHarvest(player: Player, plotId: any, row: any, col: any)
	local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, true)
	if not profile or not state or not r or not c or state.gameOver then
		return
	end

	local plant = state.plants[r][c]
	if not plant or plant.harvestValue <= 0 or not plant.harvestReady then
		return
	end

	local now = os.clock()
	plant.harvestReady = false
	plant.harvestTimer = 0
	plant.harvestGraceTimer = 0
	plant.waterBoostAppliedThisCycle = false
	plant.lastProgressAttr = 0
	if plant.harvestPrompt then
		plant.harvestPrompt.Enabled = false
	end

	local payout = plant.harvestValue
	if S.PlantAbilities and type(S.PlantAbilities.OnHarvest) == "function" then
		local boostedPayout, bonusOrb = S.PlantAbilities.OnHarvest(S.abilityHelpers, state, plant, payout, now)
		payout = boostedPayout
		if bonusOrb and type(S.abilityHelpers.SpawnCashOrb) == "function" then
			S.abilityHelpers.SpawnCashOrb(
				state,
				plant.localX + (math.random() - 0.5) * 3.0,
				plant.localZ + (math.random() - 0.5) * 3.0,
				math.max(5, math.round(plant.harvestValue * 0.65)),
				false,
				true,
				false
			)
		end
	end
	local isGoldenHarvest = false
	local _, laneGoldenBonus =
		if S.PlantAbilities and type(S.PlantAbilities.GetLaneEconomyAura) == "function"
			then S.PlantAbilities.GetLaneEconomyAura(state, r)
			else 0,
		0
	if plant.fertilizerCharges > 0 then
		local fertCfg = CombatTypes.getToolConfig("Fertilizer")
		local yieldBonus = tonumber(fertCfg and fertCfg.yieldBonus) or 0.15
		local goldenChance = (tonumber(fertCfg and fertCfg.goldenChance) or 0.25) + laneGoldenBonus
		local goldenMult = tonumber(fertCfg and fertCfg.goldenMultiplier) or 2.0

		payout = math.max(1, math.round(payout * (1 + yieldBonus)))
		if math.random() < goldenChance then
			isGoldenHarvest = true
			payout = math.max(1, math.round(payout * goldenMult))
		end

		plant.fertilizerCharges = math.max(0, plant.fertilizerCharges - 1)
		PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
	elseif laneGoldenBonus > 0 and math.random() < laneGoldenBonus then
		isGoldenHarvest = true
		payout = math.max(1, math.round(payout * 2.0))
	end

	local tile = CombatTypes.getPlotTileInstance(state.plot, r, c)
	if tile then
		tile:SetAttribute("HarvestReady", false)
		tile:SetAttribute("HarvestProgress", 0)
		tile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	end
	if plant.model and plant.model.Parent then
		plant.model:SetAttribute("HarvestReady", false)
	end
	PlantVisualsAndTools.updatePlantStatusGui(plant, now)

	payout = S.ctx.QuestService.ApplyCodexCashBonus(profile, payout)
	profile.cash += payout
	profile.stats.plantsHarvested += 1
	S.ctx.QuestService.RecordQuestProgress(player, "HarvestPlant", 1)
	if isGoldenHarvest then
		S.ctx.Remotes.VisualFX:FireClient(player, "GoldenHarvest", {
			amount = payout,
			position = plant.worldPos,
			remainingCharges = plant.fertilizerCharges,
		})
	else
		S.ctx.Remotes.VisualFX:FireClient(player, "CashPop", {
			amount = payout,
			position = plant.worldPos,
		})
	end
	S.ctx.PushGameState(player, "fast")
end

function PlantGridAndInspect.buildPlantInspectPayload(state: PlotRuntimeState, plant: PlantRuntime): { [string]: any }
	local now = os.clock()
	local wateredRemaining = if now < plant.wateredUntil then math.max(0, math.ceil(plant.wateredUntil - now)) else 0
	local dps = if plant.canShoot and plant.attackInterval > 0
		then math.round(((plant.damage * math.max(1, plant.shotsPerVolley)) / plant.attackInterval) * 10) / 10
		else 0

	local upgrades: { [string]: any } = {}
	for _, slotKey in ipairs(CombatTypes.INSPECT_UPGRADE_SLOTS) do
		local preview = S.ctx.GeneticsSystem.PreviewGeneUpgrade(
			plant.plantId,
			plant.secondaryId,
			plant.dna,
			slotKey,
			plant.rarity,
			plant.organs
		)
		local diffText = "Max"
		if not preview.isMaxed and preview.beforeStats and preview.afterStats then
			local b = preview.beforeStats
			local a = preview.afterStats
			if slotKey == "Degats" then
				if b.canShoot or a.canShoot then
					diffText = string.format("⚔️ %d → %d", b.damage or 0, a.damage or 0)
				else
					diffText = string.format("❤️ %d → %d", b.maxHp or 0, a.maxHp or 0)
				end
			elseif slotKey == "Cadence" then
				if b.canShoot or a.canShoot then
					diffText = string.format("⏱️ %.2fs → %.2fs", b.fireRate or 1.45, a.fireRate or 1.45)
				elseif b.canFarm then
					diffText = string.format("☀️ %.1fs → %.1fs", b.sunInterval or 10, a.sunInterval or 10)
				else
					diffText = "+15 % Cadence"
				end
			elseif slotKey == "Vitalite" then
				diffText = string.format("❤️ PV %d → %d", b.maxHp or 0, a.maxHp or 0)
			elseif slotKey == "Rendement" then
				if b.canFarm and (b.sunProduction or 0) > 0 then
					diffText = string.format("☀️ +%d$ → +%d$", b.sunProduction or 0, a.sunProduction or 0)
				else
					local bPct = math.round(((b.harvestBonusMultiplier or 1) - 1) * 100)
					local aPct = math.round(((a.harvestBonusMultiplier or 1) - 1) * 100)
					diffText = string.format("🌾 +%d%% → +%d%%", bPct, aPct)
				end
			end
		end
		upgrades[slotKey] = {
			level = tonumber(preview.currentValue) or 1,
			cost = preview.cost,
			diffText = diffText,
			isMaxed = preview.isMaxed == true,
		}
	end

	return {
		closed = false,
		plotId = state.plotId,
		row = plant.row,
		col = plant.col,
		plantId = plant.plantId,
		secondaryId = plant.secondaryId,
		displayName = plant.displayName,
		rarity = plant.rarity,
		category = plant.category,
		role = plant.role,
		hp = math.max(0, math.round(plant.hp)),
		maxHp = math.max(1, math.round(plant.maxHp)),
		canShoot = plant.canShoot,
		canFarm = plant.stats and plant.stats.canFarm == true,
		damage = math.round(plant.damage),
		fireRate = math.round(plant.attackInterval * 100) / 100,
		shotsPerVolley = plant.shotsPerVolley,
		dps = dps,
		harvestValue = plant.harvestValue,
		harvestInterval = math.round(plant.harvestInterval * 10) / 10,
		harvestReady = plant.harvestReady,
		wateredRemaining = wateredRemaining,
		fertilizerCharges = plant.fertilizerCharges,
		element = plant.element,
		trait = plant.trait,
		localUpgrades = plant.localUpgrades,
		dna = table.clone(plant.dna),
		organs = table.clone(plant.organs),
		synergies = plant.synergies,
		juiceBoostRemaining = math.max(0, math.round(((tonumber(plant.juiceBoostUntil) or 0) - now) * 10) / 10),
		upgrades = upgrades,
	}
end

function PlantGridAndInspect.GetSeedCooldownsPayload(state: PlotRuntimeState): { [string]: number }
	local result: { [string]: number } = {}
	if not state or type(state.seedCooldownUntil) ~= "table" then
		return result
	end
	local nowServer = Workspace:GetServerTimeNow()
	for k, expiry in pairs(state.seedCooldownUntil) do
		if type(expiry) == "number" and expiry > nowServer then
			result[k] = expiry
		else
			state.seedCooldownUntil[k] = nil
		end
	end
	return result
end

--[[
	Construit le snapshot compact de l'armée vivante posée sur une parcelle (cap 45)
	pour alimenter `ProfileStore.savedPlotArmy` et la Récolte Hors-Ligne.
]]
function PlantGridAndInspect.BuildPlotArmySnapshot(state: PlotRuntimeState?): { any }
	local out: { any } = {}
	if not state or type(state.plants) ~= "table" then
		return out
	end
	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	for r = 1, rows do
		local rowList = state.plants[r]
		if type(rowList) == "table" then
			for c = 1, cols do
				local plant = rowList[c]
				if plant and plant.hp > 0 then
					local organsCopy: { [string]: string } = {}
					if type(plant.organs) == "table" then
						for slot, sp in pairs(plant.organs) do
							organsCopy[slot] = sp
						end
					end
					table.insert(out, {
						p = plant.plantId,
						s = plant.secondaryId,
						o = organsCopy,
						r = plant.rarity or "Commun",
						e = plant.element or "Neutre",
						c = plant.category or "BrainrotCore",
						u = math.max(0, math.floor(tonumber(plant.localUpgrades) or 0)),
					})
					if #out >= 45 then
						return out
					end
				end
			end
		end
	end
	return out
end

function PlantGridAndInspect.notifyPlotArmyChanged(state: PlotRuntimeState?)
	if not state or not state.owner or not S.ctx or type(S.ctx.OnPlotArmyChanged) ~= "function" then
		return
	end
	S.ctx.OnPlotArmyChanged(state.owner, PlantGridAndInspect.BuildPlotArmySnapshot(state))
end

--[[
	Déclenche le « Coup de Jus / Survoltage » (4,0 s) sur une plante vivante.
	Exige `state.juiceGauge >= 100`, une vague en cours, et une plante non déjà survoltée.
]]

function PlantGridAndInspect.MovePlantOnPlot(
	plot: { [string]: any },
	fromRow: number,
	fromCol: number,
	toRow: number,
	toCol: number
): (boolean, string)
	if type(plot) ~= "table" or type(plot.id) ~= "number" then
		return false, "Parcelle introuvable."
	end
	local state = S.plotStates[plot.id]
	if not state or state.gameOver then
		return false, "Impossible de déplacer une plante maintenant."
	end
	if state.waveActive then
		return false, "⚔️ Déplacement disponible uniquement entre les vagues !"
	end
	if (state.freeMovesUsedThisInterwave or 0) >= CombatTypes.MAX_FREE_MOVES_PER_INTERWAVE then
		return false, "🔄 Tu as déjà utilisé ton déplacement gratuit pour cet inter-vague !"
	end

	local rows = CombatTypes.getGridRows()
	local cols = CombatTypes.getGridCols()
	if
		fromRow < 1
		or fromRow > rows
		or fromCol < 1
		or fromCol > cols
		or toRow < 1
		or toRow > rows
		or toCol < 1
		or toCol > cols
	then
		return false, "Coordonnées de case invalides."
	end
	if fromRow == toRow and fromCol == toCol then
		return false, "Sélectionne une autre case libre."
	end

	local profile = S.ctx.ProfileStore.GetProfile(state.owner)
	if not profile then
		return false, "Profil introuvable."
	end

	local plant = state.plants[fromRow] and state.plants[fromRow][fromCol]
	if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
		return false, "Aucune plante vivante sur la case source."
	end
	if state.plants[toRow][toCol] ~= nil then
		return false, "La case de destination est déjà occupée !"
	end

	local unlockedTier = tonumber(profile.unlockedParcelTier) or 1
	if
		S.ctx.GameConfig.GRID.IsRowUnlocked(toRow, unlockedTier) ~= true
		or S.ctx.GameConfig.GRID.GetZoneTier(toRow, toCol) > unlockedTier
	then
		return false, "🔒 Cette case n'est pas encore débloquée !"
	end

	local destTile = CombatTypes.getPlotTileInstance(state.plot, toRow, toCol)
	if not destTile or destTile:GetAttribute("Unlocked") ~= true then
		return false, "🔒 Cette case n'est pas encore débloquée !"
	end

	local destTileCF = S.ctx.GameConfig.GRID.GetTileWorldCFrame(state.plot.originCFrame, toRow, toCol)
	local newLocalPos = state.plot.originCFrame:ToObjectSpace(destTileCF).Position
	local newWorldPos = destTileCF.Position

	-- Interrompt proprement un éventuel tween de pousse en cours sans réinitialiser la croissance
	local nextMoveSeq = (tonumber(plant.model:GetAttribute("MoveSeq")) or 0) + 1
	plant.model:SetAttribute("MoveSeq", nextMoveSeq)
	plant.model:SetAttribute("GrowDone", true)
	if math.abs(plant.model:GetScale() - 1.0) > 0.005 then
		plant.model:ScaleTo(1.0)
	end

	-- Déplacement exact via PivotTo (minY = 0 sur la surface de la tuile cible)
	plant.model:PivotTo(destTileCF)
	plant.model:SetAttribute("WorldPos", newWorldPos)

	-- Mise à jour des références grille et des champs d'exécution (préserve PV, ADN, organes, upgrades, outils)
	state.plants[fromRow][fromCol] = nil
	state.plants[toRow][toCol] = plant
	if fromRow ~= toRow and state.rowPlantCount then
		state.rowPlantCount[fromRow] = math.max(0, (state.rowPlantCount[fromRow] or 0) - 1)
		state.rowPlantCount[toRow] = (state.rowPlantCount[toRow] or 0) + 1
	end
	plant.row = toRow
	plant.col = toCol
	plant.localX = newLocalPos.X
	plant.localZ = newLocalPos.Z
	plant.worldPos = newWorldPos
	plant.cachedFireProfile = nil
	plant.cachedMuzzleOffsets = nil
	plant.cachedMuzzleGrowVerified = false
	-- Réinitialise la flaque glissante (BananeGlissade) afin qu'elle ne reste pas sur l'ancienne case
	plant.hasSlipPuddle = false
	plant.slipLocalX = nil

	local fromTile = CombatTypes.getPlotTileInstance(state.plot, fromRow, fromCol)
	if fromTile then
		fromTile:SetAttribute("Occupied", false)
		fromTile:SetAttribute("PlantId", "")
		fromTile:SetAttribute("HarvestReady", false)
		fromTile:SetAttribute("Watered", false)
		fromTile:SetAttribute("Stunned", false)
		fromTile:SetAttribute("FertilizerCharges", 0)
		fromTile:SetAttribute("HarvestProgress", 0)
	end

	local nowClock = os.clock()
	destTile:SetAttribute("Occupied", true)
	destTile:SetAttribute("PlantId", plant.plantId)
	destTile:SetAttribute("HarvestReady", plant.harvestReady)
	destTile:SetAttribute("Watered", nowClock < plant.wateredUntil)
	destTile:SetAttribute("Stunned", plant.stunTimer > 0)
	destTile:SetAttribute("FertilizerCharges", plant.fertilizerCharges)
	destTile:SetAttribute("HarvestProgress", plant.lastProgressAttr)

	if plant.harvestPrompt and plant.harvestPrompt.Parent then
		local strayPrompt = destTile:FindFirstChild("HarvestPrompt")
		if strayPrompt and strayPrompt ~= plant.harvestPrompt and strayPrompt:IsA("ProximityPrompt") then
			strayPrompt:Destroy()
		end
		plant.harvestPrompt.Parent = destTile
	end

	if state.owner and state.owner.Parent then
		S.ctx.Remotes.InspectPlant:FireClient(state.owner, {
			closed = true,
			plotId = state.plotId,
			row = fromRow,
			col = fromCol,
		})
	end

	state.freeMovesUsedThisInterwave = (state.freeMovesUsedThisInterwave or 0) + 1
	PlantGridAndInspect.notifyPlotArmyChanged(state)
	CombatVFXBatcher.queuePlantAnimAction(state, plant, "Move", 1)

	-- Diffuse l'événement aux clients à proximité (<= 95 st) pour rafraîchir le cache worldPos & l'AudioEmitter
	local originPos = state.plot.originCFrame.Position
	for _, p in ipairs(Players:GetPlayers()) do
		local char = p.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local inRange = hrp
			and hrp:IsA("BasePart")
			and (hrp.Position - originPos).Magnitude <= CombatTypes.ANIM_PROXIMITY_STUDS
		if p == state.owner or inRange then
			S.ctx.Remotes.VisualFX:FireClient(p, "PlantMoved", {
				model = plant.model,
				worldPos = newWorldPos,
				position = newWorldPos,
				plotId = state.plotId,
				fromRow = fromRow,
				fromCol = fromCol,
				toRow = toRow,
				toCol = toCol,
			})
		end
	end

	return true, string.format("🔄 %s déplacée !", plant.displayName)
end

--[[
	Démarre la boucle Heartbeat sur l'ensemble des 20 parcelles actives.
	Chaque parcelle est exécutée dans un `pcall` afin qu'une erreur isolée
	ne bloque jamais les autres joueurs.
]]

return PlantGridAndInspect
