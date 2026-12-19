--!strict
--[[
	================================================================================
	CombatRemoteHandlers.luau — Gestionnaires RemoteEvents Combat, Outils & Vagues
	================================================================================
	Rôle dans Brainrot Garden :
	  - Connecte tous les RemoteEvents de gameplay parcelle (plantation, récolte,
	    pelle, arrosoir, engrais, inspection, upgrade gène, lancement/reprise de
	    vague, auto-vague, collecte d'orbe, Coup de Jus et déplacement de plante)
	    avec validation anti-exploit et rate-limiting par joueur.
	================================================================================
]]

local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local CombatTypes = require(script.Parent:WaitForChild("CombatTypes"))
local CombatVFXBatcher = require(script.Parent:WaitForChild("CombatVFXBatcher"))
local PlantVisualsAndTools = require(script.Parent:WaitForChild("PlantVisualsAndTools"))
local PlantGridAndInspect = require(script.Parent:WaitForChild("PlantGridAndInspect"))
local CombatSimulation = require(script.Parent:WaitForChild("CombatSimulation"))

type PlantRuntime = CombatTypes.PlantRuntime
type PlotRuntimeState = CombatTypes.PlotRuntimeState

local S = CombatTypes.State
local CombatRemoteHandlers = {}

-- Connecte l'ensemble des RemoteEvents de la boucle combat / parcelle
function CombatRemoteHandlers.BindAll(hooks: { ClearPlotRuntime: (state: PlotRuntimeState) -> () })
	for _, conn in ipairs(S.remoteConnections) do
		conn:Disconnect()
	end
	table.clear(S.remoteConnections)

	local Remotes = S.ctx.Remotes
	local GameConfig = S.ctx.GameConfig
	local GeneticsSystem = S.ctx.GeneticsSystem
	local AssetRegistry = S.ctx.AssetRegistry

	-- 1. Plantation d'une graine sur une tuile débloquée
	table.insert(
		S.remoteConnections,
		Remotes.PlantSeed.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any, seedKey: any)
			if not S.ctx.CheckRateLimit(player, "PlantSeed") or type(seedKey) ~= "string" then
				return
			end
			local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, true)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			if state.plants[r][c] ~= nil then
				return
			end

			-- Cooldown serveur par graine/espèce (0.80 s) pour synchroniser la Hotbar
			local nowServer = Workspace:GetServerTimeNow()
			for k, expiry in pairs(state.seedCooldownUntil) do
				if type(expiry) ~= "number" or expiry <= nowServer then
					state.seedCooldownUntil[k] = nil
				end
			end
			local cdUntil = state.seedCooldownUntil[seedKey]
			if type(cdUntil) == "number" and nowServer < cdUntil then
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = "⏳ Graine en rechargement...",
					color = Color3.fromRGB(255, 195, 75),
					sound = "Error",
				})
				return
			end

			local seedSpec, isCustomSeed = S.ctx.GeneticsService.ResolveSeedSpec(profile, seedKey)
			if not seedSpec then
				return
			end

			local cfg = GameConfig.PLANTS[seedSpec.primaryId]
			if not cfg then
				return
			end

			local stats = GeneticsSystem.ComputeStats(
				seedSpec.primaryId,
				seedSpec.secondaryId,
				seedSpec.dna,
				seedSpec.rarity,
				seedSpec.customName,
				seedSpec.organs
			)
			local cost = math.max(0, math.round(tonumber(stats.cost or cfg.cost) or 25))
			if profile.cash < cost then
				return
			end

			profile.cash -= cost
			state.seedCooldownUntil[seedKey] = nowServer + CombatTypes.PLANT_COOLDOWN_SEC

			local plantModel = AssetRegistry.ClonePlant(
				seedSpec.primaryId,
				seedSpec.dna,
				seedSpec.rarity,
				seedSpec.category,
				seedSpec.organs
			)
			if stats.recipeId then
				plantModel:SetAttribute("RecipeId", stats.recipeId)
			end
			local copiedDna = table.clone(seedSpec.dna)
			local normOrgans = GeneticsSystem.NormalizeOrgans(seedSpec.primaryId, seedSpec.organs)
			plantModel:SetAttribute("Rarity", tostring(seedSpec.rarity or "Commun"))
			plantModel:SetAttribute("LocalDamage", tonumber(stats.damage) or 0)
			plantModel:SetAttribute("LocalFireRate", math.max(0.22, tonumber(stats.fireRate) or 1.45))
			plantModel:SetAttribute("LocalMaxHp", stats.maxHp)
			plantModel:SetAttribute("LocalLevel_Degats", tonumber(copiedDna.Degats) or 1)
			plantModel:SetAttribute("LocalLevel_Cadence", tonumber(copiedDna.Cadence) or 1)
			plantModel:SetAttribute("LocalLevel_Vitalite", tonumber(copiedDna.Vitalite) or 1)
			plantModel:SetAttribute("LocalLevel_Rendement", tonumber(copiedDna.Rendement) or 1)
			plantModel:SetAttribute("LocalUpgrades", 0)
			local tileCFrame = GameConfig.GRID.GetTileWorldCFrame(state.plot.originCFrame, r, c)
			local localPos = state.plot.originCFrame:ToObjectSpace(tileCFrame).Position

			plantModel:SetAttribute("GrowDone", false)
			plantModel:SetAttribute("MoveSeq", 0)
			plantModel:SetAttribute("WorldPos", tileCFrame.Position)
			plantModel:SetAttribute("HarvestReady", false)
			plantModel:SetAttribute("PlantHpRatio", 1)
			plantModel.Parent = CombatTypes.getPlantsParent(state.plot)
			PlantVisualsAndTools.animatePlantGrow(plantModel, tileCFrame)

			local tile = CombatTypes.getPlotTileInstance(state.plot, r, c)
			if tile then
				tile:SetAttribute("Occupied", true)
				tile:SetAttribute("PlantId", seedSpec.primaryId)
				tile:SetAttribute("HarvestReady", false)
				tile:SetAttribute("Watered", false)
				tile:SetAttribute("Stunned", false)
				tile:SetAttribute("FertilizerCharges", 0)
				tile:SetAttribute("HarvestProgress", 0)
			end

			local statusGui, statusBarFill, statusLabel, statusHpBarBg, statusHpBarFill =
				PlantVisualsAndTools.attachPlantStatusGui(plantModel)

			local harvestValue = if stats.canFarm and (tonumber(stats.sunProduction) or 0) > 0
				then math.round(tonumber(stats.sunProduction) :: number)
				else math.round(
					(tonumber(GameConfig.PLANT_HARVEST_VALUE) or 15) * (tonumber(stats.harvestBonusMultiplier) or 1)
				)
			local harvestInterval = if stats.canFarm and (tonumber(stats.sunInterval) or 0) > 0
				then tonumber(stats.sunInterval) :: number
				else (tonumber(GameConfig.PLANT_HARVEST_INTERVAL) or 15)

			local plantObj: PlantRuntime
			local harvestPrompt: ProximityPrompt? = nil
			local attachPart = tile or CombatTypes.getAttachPart(plantModel)
			if attachPart and harvestValue > 0 then
				local existingPrompt = attachPart:FindFirstChild("HarvestPrompt")
				if existingPrompt then
					existingPrompt:Destroy()
				end
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "HarvestPrompt"
				prompt.ActionText = "Récolter"
				prompt.ObjectText = tostring(stats.displayName or cfg.name or seedSpec.primaryId)
				prompt.HoldDuration = 0
				prompt.MaxActivationDistance = 12
				prompt.RequiresLineOfSight = false
				prompt.ClickablePrompt = false
				prompt.Enabled = false
				prompt.Parent = attachPart

				prompt.Triggered:Connect(function(triggerPlayer: Player)
					if triggerPlayer == player and plantObj then
						PlantGridAndInspect.performHarvest(triggerPlayer, state.plotId, plantObj.row, plantObj.col)
					end
				end)
				harvestPrompt = prompt
			end

			local elem = tostring(stats.element or "Neutre")
			local projColor = stats.projectileColor
				or CombatTypes.ELEMENT_COLORS[elem]
				or CombatTypes.ELEMENT_COLORS.Neutre

			plantObj = {
				id = HttpService:GenerateGUID(false),
				plantId = seedSpec.primaryId,
				seedKey = seedKey,
				secondaryId = seedSpec.secondaryId,
				customName = seedSpec.customName,
				displayName = tostring(stats.displayName or cfg.name or seedSpec.primaryId),
				dna = copiedDna,
				rarity = tostring(seedSpec.rarity or "Commun"),
				category = tostring(seedSpec.category or "BrainrotCore"),
				organs = normOrgans,
				localUpgrades = 0,
				row = r,
				col = c,
				localX = localPos.X,
				localZ = localPos.Z,
				worldPos = tileCFrame.Position,
				cost = cost,
				hp = stats.maxHp,
				maxHp = stats.maxHp,
				role = stats.role,
				isTank = stats.isTank == true,
				canShoot = stats.canShoot == true and (tonumber(stats.damage) or 0) > 0,
				element = elem,
				trait = tostring(stats.traitSpecial or "Aucun"),
				damage = tonumber(stats.damage) or 0,
				attackInterval = math.max(0.25, tonumber(stats.fireRate) or 1.45),
				projectileSpeed = tonumber(stats.projectileSpeed) or 44,
				shotsPerVolley = math.max(1, tonumber(stats.shotsPerVolley) or 1),
				volleyDelay = tonumber(stats.volleyDelay) or 0.16,
				projectileColor = projColor,
				pierceCount = tonumber(stats.pierceCount) or 0,
				thornsDamage = tonumber(stats.thornsDamage) or 0,
				magnetRange = tonumber(stats.magnetRange) or 0,
				killBonus = tonumber(stats.killBonus) or 0,
				splashRadius = tonumber(stats.splashRadius) or 0,
				slowFactor = tonumber(stats.slowFactor or cfg.slowFactor) or nil,
				slowDuration = tonumber(stats.slowDuration or cfg.slowDuration) or nil,
				harvestValue = harvestValue,
				harvestInterval = math.max(1, harvestInterval),
				harvestTimer = 0,
				harvestReady = false,
				harvestGraceTimer = 0,
				fireTimer = 0,
				wateredUntil = 0,
				waterCooldownUntil = 0,
				waterBoostAppliedThisCycle = false,
				isWateredVisual = false,
				fertilizerCharges = 0,
				stunTimer = 0,
				statusUiTimer = 0,
				lastProgressAttr = 0,
				statusGui = statusGui,
				statusBarFill = statusBarFill,
				statusLabel = statusLabel,
				statusHpBarBg = statusHpBarBg,
				statusHpBarFill = statusHpBarFill,
				stats = stats,
				cfg = cfg,
				model = plantModel,
				harvestPrompt = harvestPrompt,
				synergies = stats.synergies,
				synergyIds = stats.synergyIds,
				synergyModifiers = stats.synergyModifiers,
				juiceBoostUntil = 0,
				isJuiceBoostAttr = false,
				synVfxCooldownUntil = 0,
				bioHealTimer = 0,
				aloeHealTimer = 0,
				antiHealUntil = 0,
			}

			PlantVisualsAndTools.updatePlantStatusGui(plantObj, os.clock())
			state.plants[r][c] = plantObj
			state.rowPlantCount[r] = (state.rowPlantCount[r] or 0) + 1
			-- Synergie pluie en cours : toute plante posée sous PluieFrutigerAero est arrosée
			if state.activeWeatherId == "PluieFrutigerAero" then
				plantObj.wateredUntil = os.clock() + 60
				plantObj.isWateredVisual = true
				PlantVisualsAndTools.updatePlantToolVisuals(plantObj, os.clock())
				if tile then
					tile:SetAttribute("Watered", true)
				end
			end
			profile.stats.plantsPlanted += 1
			S.ctx.QuestService.RecordQuestProgress(player, "PlantSeed", 1)
			if plantObj.synergyIds and #plantObj.synergyIds > 0 then
				profile.stats.synergiesDeployed = (tonumber(profile.stats.synergiesDeployed) or 0) + 1
				S.ctx.QuestService.RecordQuestProgress(player, "SynergyGraft", 1)
			end
			PlantGridAndInspect.notifyPlotArmyChanged(state)
			if type(S.ctx.OnTutorialEvent) == "function" then
				local plotPlantCount = 0
				for _, rowMap in pairs(state.plants) do
					for _ in pairs(rowMap) do
						plotPlantCount += 1
					end
				end
				S.ctx.OnTutorialEvent(player, "PlantPlaced", {
					primaryId = seedSpec.primaryId,
					isCustom = isCustomSeed == true,
					plotPlantCount = plotPlantCount,
				})
			end

			Remotes.VisualFX:FireClient(player, "PlantPlaced", {
				plotId = state.plotId,
				row = r,
				col = c,
				plantId = seedSpec.primaryId,
				position = tileCFrame.Position,
			})
			S.ctx.PushGameState(player, "fast")
		end)
	)

	-- 2. Déracinage d'une plante (pelle avec remboursement partiel)
	table.insert(
		S.remoteConnections,
		Remotes.UprootPlant.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not S.ctx.CheckRateLimit(player, "UprootPlant") then
				return
			end
			local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, false)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			local plant = state.plants[r][c]
			if not plant then
				return
			end

			local refundRatio = tonumber(GameConfig.SHOVEL_REFUND_RATIO) or 0.5
			local refund = math.floor(plant.cost * refundRatio)
			profile.cash += refund
			local pos = plant.worldPos
			PlantGridAndInspect.removePlantFromPlot(state, r, c)
			PlantGridAndInspect.notifyPlotArmyChanged(state)

			Remotes.VisualFX:FireClient(player, "UprootPlant", {
				position = pos,
				refund = refund,
			})
			if refund > 0 then
				Remotes.VisualFX:FireClient(player, "CashPop", {
					amount = refund,
					position = pos,
				})
			end
			S.ctx.PushGameState(player, "fast")
		end)
	)

	-- 3. Récolte manuelle d'une plante prête
	table.insert(
		S.remoteConnections,
		Remotes.HarvestPlot.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not S.ctx.CheckRateLimit(player, "HarvestPlot") then
				return
			end
			PlantGridAndInspect.performHarvest(player, plotId, row, col)
		end)
	)

	-- 4. Utilisation des outils de jardinage (Arrosoir & Engrais)
	table.insert(
		S.remoteConnections,
		Remotes.UseGardenTool.OnServerEvent:Connect(
			function(player: Player, toolId: any, plotId: any, row: any, col: any)
				if not S.ctx.CheckRateLimit(player, "UseGardenTool") or type(toolId) ~= "string" then
					return
				end

				local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, true)
				if not profile or not state or not r or not c or state.gameOver then
					return
				end

				local plant = state.plants[r][c]
				if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
					return
				end

				local now = os.clock()
				local tile = CombatTypes.getPlotTileInstance(state.plot, r, c)

				if toolId == "WateringCan" then
					if profile.tools.WateringCan ~= true then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = "🔒 Achète d'abord l'Arrosoir en Boutique !",
							sound = "Error",
						})
						return
					end

					if now < plant.waterCooldownUntil then
						local cdLeft = math.max(1, math.ceil(plant.waterCooldownUntil - now))
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = string.format("🚿 Arrosoir en recharge sur cette plante (%ds)", cdLeft),
							sound = "Error",
						})
						return
					end

					local waterCfg = CombatTypes.getToolConfig("WateringCan")
					local duration = tonumber(waterCfg and waterCfg.duration) or 60
					local cooldown = tonumber(waterCfg and waterCfg.cooldown) or 15
					local reduction = math.clamp(tonumber(waterCfg and waterCfg.harvestReduction) or 0.35, 0.05, 0.85)

					local wasAlreadyWatered = now < plant.wateredUntil
					plant.wateredUntil = now + duration
					plant.waterCooldownUntil = now + cooldown

					if not plant.harvestReady then
						if not wasAlreadyWatered and not plant.waterBoostAppliedThisCycle then
							local remaining = math.max(0, plant.harvestInterval - plant.harvestTimer)
							plant.harvestTimer =
								math.min(plant.harvestInterval, plant.harvestTimer + remaining * reduction)
							plant.waterBoostAppliedThisCycle = true
						end
					else
						plant.waterBoostAppliedThisCycle = false
					end

					plant.isWateredVisual = true
					PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
					PlantVisualsAndTools.updatePlantStatusGui(plant, now)

					local progress = if plant.harvestReady
						then 1
						else math.clamp(plant.harvestTimer / math.max(0.1, plant.harvestInterval), 0, 1)
					local rounded = math.floor(progress * 100 + 0.5) / 100
					plant.lastProgressAttr = rounded

					if tile then
						tile:SetAttribute("Watered", true)
						tile:SetAttribute("HarvestProgress", rounded)
					end

					if
						plant.harvestValue > 0
						and not plant.harvestReady
						and plant.harvestTimer >= plant.harvestInterval
					then
						plant.harvestTimer = plant.harvestInterval
						plant.harvestReady = true
						plant.harvestGraceTimer = CombatTypes.SOFT_HARVEST_GRACE_SEC
						if plant.harvestPrompt then
							plant.harvestPrompt.Enabled = true
						end
						if tile then
							tile:SetAttribute("HarvestReady", true)
							tile:SetAttribute("HarvestProgress", 1)
						end
						if plant.model and plant.model.Parent then
							plant.model:SetAttribute("HarvestReady", true)
						end
						plant.lastProgressAttr = 1
						PlantVisualsAndTools.updatePlantStatusGui(plant, now)
						CombatVFXBatcher.queuePlantAnimAction(state, plant, "Harvest", 1)
						Remotes.VisualFX:FireClient(player, "PlantGrown", {
							plotId = state.plotId,
							row = r,
							col = c,
							position = plant.worldPos,
						})
					end

					Remotes.VisualFX:FireClient(player, "PlantWatered", {
						plotId = state.plotId,
						row = r,
						col = c,
						position = plant.worldPos,
						duration = duration,
					})
					profile.stats.plantsWatered += 1
					S.ctx.QuestService.RecordQuestProgress(player, "WaterPlant", 1)
					S.ctx.PushGameState(player, "fast")
				elseif toolId == "Fertilizer" then
					local count = profile.inventory.fertilizer or 0
					if count < 1 then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = "✨ Plus d'Engrais en stock ! Achètes-en en Boutique.",
							sound = "Error",
						})
						return
					end

					if plant.fertilizerCharges > 0 then
						Remotes.VisualFX:FireClient(player, "Toast", {
							message = string.format(
								"✨ Plante déjà fertilisée (%d récoltes restantes) !",
								plant.fertilizerCharges
							),
							sound = "Error",
						})
						return
					end

					local fertCfg = CombatTypes.getToolConfig("Fertilizer")
					local charges = math.max(1, math.floor(tonumber(fertCfg and fertCfg.charges) or 3))

					profile.inventory.fertilizer = count - 1
					plant.fertilizerCharges = charges
					PlantVisualsAndTools.updatePlantToolVisuals(plant, now)
					PlantVisualsAndTools.updatePlantStatusGui(plant, now)

					if tile then
						tile:SetAttribute("FertilizerCharges", charges)
					end

					Remotes.VisualFX:FireClient(player, "PlantFertilized", {
						plotId = state.plotId,
						row = r,
						col = c,
						position = plant.worldPos,
						charges = charges,
					})
					S.ctx.PushGameState(player)
				end
			end
		)
	)

	-- 5. Inspection d'une plante placée sur la grille
	table.insert(
		S.remoteConnections,
		Remotes.InspectPlant.OnServerEvent:Connect(function(player: Player, plotId: any, row: any, col: any)
			if not S.ctx.CheckRateLimit(player, "InspectPlant") then
				return
			end
			local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, false)
			if not profile or not state or not r or not c or state.gameOver then
				return
			end

			local plant = state.plants[r][c]
			if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
				Remotes.InspectPlant:FireClient(player, {
					closed = true,
					plotId = state.plotId,
					row = r,
					col = c,
				})
				return
			end

			Remotes.InspectPlant:FireClient(player, PlantGridAndInspect.buildPlantInspectPayload(state, plant))
		end)
	)

	-- 6. Amélioration génétique locale d'une plante déjà posée
	table.insert(
		S.remoteConnections,
		Remotes.UpgradePlacedPlant.OnServerEvent:Connect(
			function(player: Player, plotId: any, row: any, col: any, geneSlot: any)
				if not S.ctx.CheckRateLimit(player, "UpgradePlacedPlant") or type(geneSlot) ~= "string" then
					return
				end
				if not table.find(CombatTypes.INSPECT_UPGRADE_SLOTS, geneSlot) then
					return
				end

				local profile, state, r, c = PlantGridAndInspect.validatePlayerPlotTile(player, plotId, row, col, false)
				if not profile or not state or not r or not c or state.gameOver then
					return
				end

				local plant = state.plants[r][c]
				if not plant or plant.hp <= 0 or not plant.model or not plant.model.Parent then
					Remotes.InspectPlant:FireClient(player, {
						closed = true,
						plotId = state.plotId,
						row = r,
						col = c,
					})
					return
				end

				local currentLevel = math.clamp(math.floor(tonumber(plant.dna[geneSlot]) or 1), 1, 5)
				if currentLevel >= 5 then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = "✅ Ce gène local est déjà au niveau maximum (5/5) !",
						color = Color3.fromRGB(95, 225, 120),
					})
					return
				end

				local cost = GeneticsSystem.GetUpgradeCost(geneSlot, currentLevel)
				if not cost then
					return
				end
				if profile.cash < cost then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = string.format("💸 Pas assez de BrainCash (%d $ requis) !", cost),
						color = Color3.fromRGB(228, 72, 82),
						sound = "Error",
					})
					return
				end

				local nextLevel = currentLevel + 1
				profile.cash -= cost
				plant.dna[geneSlot] = nextLevel
				plant.localUpgrades += 1
				plant.cost += cost

				-- Recalculer l'ensemble des stats locales via GeneticsSystem
				local seedShadow = GeneticsSystem.CreateSeedInstance(
					plant.plantId,
					plant.dna,
					plant.secondaryId,
					nil,
					plant.category,
					plant.organs,
					{ customName = plant.customName }
				)
				local newStats = GeneticsSystem.ComputeStats(
					plant.plantId,
					plant.secondaryId,
					seedShadow.dna,
					seedShadow.rarity,
					plant.customName,
					plant.organs
				)
				local prevMaxHp = plant.maxHp
				local hpGain = math.max(0, newStats.maxHp - prevMaxHp)

				plant.rarity = seedShadow.rarity
				plant.maxHp = newStats.maxHp
				plant.hp = math.min(plant.maxHp, plant.hp + hpGain)
				plant.canShoot = newStats.canShoot == true and (tonumber(newStats.damage) or 0) > 0
				plant.damage = tonumber(newStats.damage) or 0
				plant.attackInterval = math.max(0.22, tonumber(newStats.fireRate) or 1.45)
				plant.projectileSpeed = tonumber(newStats.projectileSpeed) or 44
				plant.shotsPerVolley = math.max(1, tonumber(newStats.shotsPerVolley) or 1)
				plant.volleyDelay = tonumber(newStats.volleyDelay) or 0.16
				plant.projectileColor = newStats.projectileColor or plant.projectileColor
				plant.thornsDamage = tonumber(newStats.thornsDamage) or 0
				plant.killBonus = tonumber(newStats.killBonus) or 0
				plant.splashRadius = tonumber(newStats.splashRadius) or 0
				local baseCfg = GameConfig.PLANTS[plant.plantId]
				plant.slowFactor = tonumber(newStats.slowFactor or (baseCfg and baseCfg.slowFactor)) or plant.slowFactor
				plant.slowDuration = tonumber(newStats.slowDuration or (baseCfg and baseCfg.slowDuration))
					or plant.slowDuration
				plant.synergies = newStats.synergies
				plant.synergyIds = newStats.synergyIds
				plant.synergyModifiers = newStats.synergyModifiers
				plant.stats = newStats
				plant.cachedFireProfile = nil
				plant.cachedMuzzleOffsets = nil
				plant.cachedMuzzleGrowVerified = false

				if newStats.canFarm and (tonumber(newStats.sunProduction) or 0) > 0 then
					plant.harvestValue = math.round(tonumber(newStats.sunProduction) :: number)
					plant.harvestInterval = math.max(1, tonumber(newStats.sunInterval) :: number)
				else
					plant.harvestValue = math.round(
						(tonumber(GameConfig.PLANT_HARVEST_VALUE) or 15)
							* (tonumber(newStats.harvestBonusMultiplier) or 1)
					)
				end

				AssetRegistry.ApplyGeneVisuals(plant.model, seedShadow.dna, plant.rarity)
				plant.model:SetAttribute("Rarity", tostring(plant.rarity or "Commun"))
				plant.model:SetAttribute("LocalDamage", math.round(plant.damage))
				plant.model:SetAttribute("LocalFireRate", math.round(plant.attackInterval * 100) / 100)
				plant.model:SetAttribute("LocalMaxHp", math.round(plant.maxHp))
				plant.model:SetAttribute("LocalLevel_" .. geneSlot, nextLevel)
				plant.model:SetAttribute("LocalUpgrades", plant.localUpgrades)

				local now = os.clock()
				PlantVisualsAndTools.updatePlantStatusGui(plant, now)
				PlantGridAndInspect.notifyPlotArmyChanged(state)

				Remotes.VisualFX:FireClient(player, "PlantUpgraded", {
					position = plant.worldPos,
					slot = geneSlot,
					newLevel = nextLevel,
					damage = plant.damage,
				})
				Remotes.InspectPlant:FireClient(player, PlantGridAndInspect.buildPlantInspectPayload(state, plant))
				S.ctx.PushGameState(player, "fast")
			end
		)
	)

	-- 7. Lancement d'une vague de zombies avec mutations adaptatives
	table.insert(
		S.remoteConnections,
		Remotes.StartWave.OnServerEvent:Connect(function(player: Player)
			if not S.ctx.CheckRateLimit(player, "StartWave") then
				return
			end
			local profile = S.ctx.ProfileStore.GetProfile(player)
			local plot = S.ctx.GetPlayerPlot(player)
			if not profile or not plot or plot.ownerUserId ~= player.UserId then
				return
			end

			local state = S.plotStates[plot.id]
			if not state or state.waveActive or state.gameOver then
				return
			end

			-- Accorde le bonus +10 % uniquement si au moins 1 vague est achevée sans Game Over (bloque toute fuite post-Rebirth)
			CombatSimulation.startNextWaveForState(
				state,
				profile,
				((state.wave or 0) >= 1 and state.waveReadyForNextBonus == true)
			)
		end)
	)

	-- 7b. Réclamation du Coffre de Boss « 1 parmi 3 »
	if Remotes.ClaimBossChest then
		table.insert(
			S.remoteConnections,
			Remotes.ClaimBossChest.OnServerEvent:Connect(function(player: Player, choiceIndex: any)
				if not S.ctx.CheckRateLimit(player, "ClaimBossChest") or not S.ctx.BossService then
					return
				end
				local profile = S.ctx.ProfileStore.GetProfile(player)
				local plot = S.ctx.GetPlayerPlot(player)
				if not profile or not plot or plot.ownerUserId ~= player.UserId then
					return
				end
				local state = S.plotStates[plot.id]
				if not state then
					return
				end
				local ok = S.ctx.BossService.ClaimBossChestChoice(player, profile, choiceIndex)
				if
					ok
					and profile.autoWaveEnabled == true
					and profile.bestWave >= 3
					and not state.waveActive
					and not state.gameOver
				then
					state.autoWaveCountdown = 3.0
				end
			end)
		)
	end

	-- 7c. Activation / désactivation du Mode Auto-Vague (débloqué après la Vague 3)
	if Remotes.ToggleAutoWave then
		table.insert(
			S.remoteConnections,
			Remotes.ToggleAutoWave.OnServerEvent:Connect(function(player: Player)
				if not S.ctx.CheckRateLimit(player, "ToggleAutoWave") then
					return
				end
				local profile = S.ctx.ProfileStore.GetProfile(player)
				local plot = S.ctx.GetPlayerPlot(player)
				if not profile or not plot or plot.ownerUserId ~= player.UserId then
					return
				end
				local state = S.plotStates[plot.id]
				if not state then
					return
				end
				if (tonumber(profile.bestWave) or 0) < 3 then
					Remotes.VisualFX:FireClient(player, "Toast", {
						message = "🔒 Mode Auto-Vague débloqué après la Vague 3 !",
						color = Color3.fromRGB(255, 190, 65),
						sound = "Error",
					})
					return
				end
				profile.autoWaveEnabled = not (profile.autoWaveEnabled == true)
				if
					profile.autoWaveEnabled
					and not state.waveActive
					and not state.gameOver
					and (not S.ctx.BossService or not S.ctx.BossService.HasPendingChest(player))
				then
					state.autoWaveCountdown = 2.0
				else
					state.autoWaveCountdown = 0
				end
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = if profile.autoWaveEnabled
						then "🔁 Mode Auto-Vague activé !"
						else "⏸️ Mode Auto-Vague désactivé.",
					color = if profile.autoWaveEnabled
						then Color3.fromRGB(90, 235, 130)
						else Color3.fromRGB(185, 195, 215),
				})
				S.ctx.PushGameState(player, "fast")
			end)
		)
	end

	-- 8. Réinitialisation / Retry de la vague après Game Over
	table.insert(
		S.remoteConnections,
		Remotes.RestartPlot.OnServerEvent:Connect(function(player: Player, mode: any)
			if not S.ctx.CheckRateLimit(player, "RestartPlot") then
				return
			end
			local profile = S.ctx.ProfileStore.GetProfile(player)
			local plot = S.ctx.GetPlayerPlot(player)
			if not profile or not plot or plot.ownerUserId ~= player.UserId then
				return
			end

			local state = S.plotStates[plot.id]
			if not state or (not state.gameOver and state.houseHp > 0) then
				return
			end

			local floorCash = tonumber(GameConfig.ECONOMY and GameConfig.ECONOMY.STARTING_CASH)
				or tonumber(GameConfig.STARTING_CASH)
				or 75

			if mode == "ResetRun" then
				hooks.ClearPlotRuntime(state)
				table.clear(state.defenseHistory)
				state.wave = 0
				state.gameOver = false
				state.freeMovesUsedThisInterwave = 0
				state.juiceGauge = 0
				state.juiceDmgAccum = 0
				state.lastSyncedJuiceGauge = 0
				state.lastJuiceGaugeSyncClock = 0
				PlantVisualsAndTools.resetAllPlantsJuiceBoost(state)
				state.lastDefeatInfo = nil
				state.lostPlantValueThisWave = 0
				state.autoWaveCountdown = 0
				state.bossBarSyncTimer = 0
				-- Nettoie l'éligibilité au bonus inter-vagues sans toucher à `isClientMenuOpen`
				state.waveReadyForNextBonus = false
				state.waveGoldBonusMult = 1.0
				state.houseHp = state.maxHouseHp
				profile.cash = math.max(profile.cash, floorCash)

				if (Remotes :: any).BossBarUpdate then
					(Remotes :: any).BossBarUpdate:FireClient(player, { active = false })
				end
				Remotes.VisualFX:FireClient(player, "BossBarUpdate", { active = false })
				S.ctx.ProfileStore.SyncLeaderstats(player, 0)
				PlantGridAndInspect.notifyPlotArmyChanged(state)
				Remotes.VisualFX:FireClient(player, "Toast", {
					message = "🔄 Parcelle réinitialisée !",
				})
				S.ctx.PushGameState(player)
				return
			end

			-- Mode "RetryWave" (par défaut) : préserve et soigne les plantes survivantes,
			-- rembourse 50 % de la valeur des plantes perdues et garantit >= 75 $
			local failedWave = math.max(1, state.wave)
			local lostPlantValue = math.max(0, math.round(state.lostPlantValueThisWave or 0))
			local refundCash = math.round(lostPlantValue * 0.5)

			if S.ctx.WeatherEventService then
				S.ctx.WeatherEventService.ClearPlotWeather(state)
			end
			for _, zombie in ipairs(state.zombies) do
				if zombie.model and zombie.model.Parent then
					zombie.model:Destroy()
				end
			end
			table.clear(state.zombies)
			for _, proj in ipairs(state.projectiles) do
				if proj.part and proj.part.Parent then
					proj.part:Destroy()
				end
			end
			table.clear(state.projectiles)
			for _, orb in ipairs(state.orbs) do
				if orb.part and orb.part.Parent then
					orb.part:Destroy()
				end
			end
			table.clear(state.orbs)
			table.clear(state.spawnQueue)

			local rows = CombatTypes.getGridRows()
			local cols = CombatTypes.getGridCols()
			for r = 1, rows do
				for c = 1, cols do
					local plant = state.plants[r][c]
					if plant then
						plant.hp = plant.maxHp
						plant.stunTimer = 0
						plant.fireTimer = 0
						plant.juiceBoostUntil = 0
						plant.isJuiceBoostAttr = false
						plant.hasSlipPuddle = false
						plant.slipLocalX = nil
						local maxBunkerShield = tonumber(plant.cfg and plant.cfg.rearShieldHp) or 0
						plant.bunkerShieldHp = maxBunkerShield
						if plant.model and plant.model.Parent then
							plant.model:SetAttribute("IsJuiceBoosted", false)
							if maxBunkerShield > 0 then
								plant.model:SetAttribute("BunkerShieldHp", math.round(maxBunkerShield))
							end
						end
						PlantVisualsAndTools.updatePlantHpVisuals(plant)
						PlantVisualsAndTools.updatePlantStatusGui(plant, os.clock())
						local tile = CombatTypes.getPlotTileInstance(state.plot, r, c)
						if tile then
							tile:SetAttribute("Stunned", false)
						end
					end
				end
			end

			state.juiceGauge = 0
			state.juiceDmgAccum = 0
			state.lastSyncedJuiceGauge = 0
			state.lastJuiceGaugeSyncClock = os.clock()
			state.wave = math.max(0, failedWave - 1)
			state.waveActive = false
			state.freeMovesUsedThisInterwave = 0
			CombatTypes.setPlotWaveActiveAttr(state, false)
			state.spawnTimer = 0
			state.activeMutations = {}
			state.mutationSummary = ""
			state.houseHp = state.maxHouseHp
			state.gameOver = false
			state.lastDefeatInfo = nil
			state.lostPlantValueThisWave = 0
			state.autoWaveCountdown = 0
			state.bossBarSyncTimer = 0
			-- Après défaite/RetryWave, on repart sans bonus inter-vagues tout en préservant `isClientMenuOpen`
			state.waveReadyForNextBonus = false
			state.waveGoldBonusMult = 1.0

			local cashBefore = profile.cash
			profile.cash = math.max(profile.cash + refundCash, floorCash)
			local recoveredCash = math.max(0, math.round(profile.cash - cashBefore))

			if (Remotes :: any).BossBarUpdate then
				(Remotes :: any).BossBarUpdate:FireClient(player, { active = false })
			end
			Remotes.VisualFX:FireClient(player, "BossBarUpdate", { active = false })
			S.ctx.ProfileStore.SyncLeaderstats(player, state.wave)
			CombatSimulation.BuildNextWavePreview(state)

			Remotes.VisualFX:FireClient(player, "Toast", {
				message = string.format(
					"🔄 Prêt pour réessayer la Vague %d ! (+%d $ récupérés)",
					failedWave,
					recoveredCash
				),
				color = Color3.fromRGB(116, 236, 118),
			})
			S.ctx.PushGameState(player)
		end)
	)

	-- 9. Synchronisation de l'état d'ouverture des menus client (gèle l'auto-vague côté serveur)
	if Remotes.SetMenuOpen then
		table.insert(
			S.remoteConnections,
			Remotes.SetMenuOpen.OnServerEvent:Connect(function(player: Player, isOpen: any)
				if typeof(isOpen) ~= "boolean" then
					return
				end
				if not S.ctx.CheckRateLimit(player, "SetMenuOpen") then
					return
				end
				local plot = S.ctx.GetPlayerPlot(player)
				if not plot or plot.ownerUserId ~= player.UserId then
					return
				end
				local state = S.plotStates[plot.id]
				if not state then
					return
				end
				state.isClientMenuOpen = isOpen
			end)
		)
	end
end

return CombatRemoteHandlers
