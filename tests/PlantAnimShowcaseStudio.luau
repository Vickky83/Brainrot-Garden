--!strict
--[[
	================================================================================
	PlantAnimShowcaseStudio.luau — Scène Showcase A/B & Benchmark FPS 20 Plantes
	================================================================================
	Hors client mobile (`tests/`, non synchronisé dans `StarterPlayerScripts`) :
	  - Extrait les ~495 lignes de démonstration Studio-only autrefois embarquées
	    dans `PlantAnimationController.luau` (`spawnSignatureVisualProjectile`,
	    `buildSign`, `SetupABShowcase`, `SetABPhase`, `RunFPSBenchmark`,
	    `CleanupABShowcase`) afin d'alléger le bundle client mobile.
	  - S'attache à la volée en mode Studio via `PlantAnimShowcaseStudio.Attach(PlantAnimationController)`.
	================================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetRegistry = (require :: any)(Shared:WaitForChild("AssetRegistry"))

local PlantAnimShowcaseStudio = {}

function PlantAnimShowcaseStudio.Attach(controller: any, rootScreenGui: ScreenGui?)
	if not RunService:IsStudio() then
		return nil
	end

	type RigHandle = any
	local PlantAnimationController = controller

	-- État de la scène Showcase 6 Espèces + 2 Hybrides
	local showcaseState: {
		folder: Folder?,
		phaseBanner: Frame?,
		phaseLabel: TextLabel?,
		hiddenHudFrames: { { gui: GuiObject, prev: boolean } },
		prevCameraType: Enum.CameraType?,
		prevCameraCF: CFrame?,
		lockedCamCF: CFrame?,
		lockedCamFov: number,
		entries: { { kind: string, handle: RigHandle, dummy: BasePart, actionType: string } },
		currentPhase: string,
	} =
		{
			folder = nil,
			phaseBanner = nil,
			phaseLabel = nil,
			hiddenHudFrames = {},
			prevCameraType = nil,
			prevCameraCF = nil,
			lockedCamCF = nil,
			lockedCamFov = 46,
			entries = {},
			currentPhase = "Idle",
		}

	-- ============================================================================
	-- DÉCLENCHEMENT D'ACTIONS & PROJECTILES VISUELS SIGNATURES
	-- ============================================================================

	local function spawnSignatureVisualProjectile(handle: RigHandle, socketTag: string?, targetWorldPos: Vector3)
		local model = handle.model
		local profile = handle.fireProfile
		local kind = if profile then tostring(profile.projectileKind) else "Pea"
		local fallback = model:GetPivot() * CFrame.new(1.4, 3.0, 0)
		local startPos = AssetRegistry.GetFireSocketWorldPosition(model, socketTag, fallback)
		local travelTime = if kind == "Dynamite"
			then 0.45
			elseif kind == "SunOrb" then 0.42
			elseif kind == "AcidGlob" then 0.30
			elseif kind == "DeagleBullet" then 0.20
			else 0.28

		local proj = Instance.new("Part")
		proj.Name = "Step27FinalProj_" .. kind
		proj.Anchored = true
		proj.CanCollide = false
		proj.CanQuery = false
		proj.CanTouch = false

		local sparkPart: Part? = nil
		if kind == "Dynamite" then
			proj.Shape = Enum.PartType.Cylinder
			proj.Size = Vector3.new(1.35, 0.38, 0.38)
			proj.Color = Color3.fromRGB(228, 38, 38)
			proj.Material = Enum.Material.SmoothPlastic
			local spark = Instance.new("Part")
			spark.Name = "FuseSpark"
			spark.Shape = Enum.PartType.Ball
			spark.Size = Vector3.new(0.42, 0.42, 0.42)
			spark.Color = Color3.fromRGB(255, 200, 50)
			spark.Material = Enum.Material.Neon
			spark.Anchored = true
			spark.CanCollide = false
			spark.CanQuery = false
			spark.Parent = proj
			sparkPart = spark
		elseif kind == "DeagleBullet" then
			proj.Shape = Enum.PartType.Block
			proj.Size = Vector3.new(1.35, 0.22, 0.22)
			proj.Color = Color3.fromRGB(255, 215, 70)
			proj.Material = Enum.Material.Neon
		elseif kind == "AcidGlob" then
			proj.Shape = Enum.PartType.Ball
			proj.Size = Vector3.new(0.85, 0.85, 0.85)
			proj.Color = Color3.fromRGB(165, 255, 55)
			proj.Material = Enum.Material.Neon
		elseif kind == "SunOrb" then
			proj.Shape = Enum.PartType.Ball
			proj.Size = Vector3.new(0.92, 0.92, 0.92)
			proj.Color = Color3.fromRGB(255, 232, 85)
			proj.Material = Enum.Material.Neon
		else
			proj.Shape = Enum.PartType.Ball
			proj.Size = Vector3.new(0.88, 0.88, 0.88)
			proj.Color = Color3.fromRGB(115, 255, 110)
			proj.Material = Enum.Material.Neon
		end

		proj.CFrame = CFrame.new(startPos)
		proj.Parent = showcaseState.folder or Workspace

		local arcHeight = if kind == "Dynamite"
			then 5.5
			elseif kind == "SunOrb" then 3.2
			elseif kind == "AcidGlob" then 2.1
			else 0.0

		task.spawn(function()
			local elapsed = 0
			while elapsed < travelTime and proj.Parent do
				local dt = RunService.RenderStepped:Wait()
				elapsed += dt
				local alpha = math.clamp(elapsed / travelTime, 0, 1)
				local linear = startPos:Lerp(targetWorldPos, alpha)
				local arcY = 4 * arcHeight * alpha * (1 - alpha)
				local pos = Vector3.new(linear.X, linear.Y + arcY, linear.Z)
				if kind == "Dynamite" then
					local rotCF = CFrame.new(pos) * CFrame.Angles(alpha * 7, alpha * 4.5, alpha * 10)
					proj.CFrame = rotCF
					if sparkPart then
						sparkPart.CFrame = rotCF * CFrame.new(0.75, 0.2, 0)
					end
				else
					proj.CFrame = CFrame.lookAt(pos, targetWorldPos)
				end
			end

			if proj.Parent then
				local pop = Instance.new("Part")
				pop.Name = "ImpactPop"
				pop.Shape = Enum.PartType.Ball
				pop.Anchored = true
				pop.CanCollide = false
				pop.CanQuery = false
				pop.Material = Enum.Material.Neon
				pop.Color = if kind == "Dynamite"
					then Color3.fromRGB(255, 130, 35)
					elseif kind == "SunOrb" then Color3.fromRGB(255, 235, 95)
					elseif kind == "AcidGlob" then Color3.fromRGB(165, 255, 55)
					else Color3.fromRGB(130, 255, 120)
				pop.Size = if kind == "Dynamite" then Vector3.new(2.0, 2.0, 2.0) else Vector3.new(1.0, 1.0, 1.0)
				pop.CFrame = CFrame.new(targetWorldPos)
				pop.Parent = showcaseState.folder or Workspace
				proj:Destroy()

				local targetSize = if kind == "Dynamite" then Vector3.new(5.0, 5.0, 5.0) else Vector3.new(2.0, 2.0, 2.0)
				local tw =
					TweenService:Create(pop, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = targetSize,
						Transparency = 1,
					})
				tw:Play()
				tw.Completed:Connect(function()
					if pop.Parent then
						pop:Destroy()
					end
				end)
			end
		end)
	end

	-- ============================================================================
	-- SCÈNE SHOWCASE FINAL (6 ESPÈCES PURES + 2 HYBRIDES) & BENCHMARK FPS 20 PLANTES
	-- ============================================================================

	local function buildSign(parent: Instance, text: string, color: Color3, cf: CFrame)
		local p = Instance.new("Part")
		p.Name = "ShowcaseSign"
		p.Size = Vector3.new(0.35, 1.8, 7.6)
		p.Anchored = true
		p.CanCollide = false
		p.Color = Color3.fromRGB(22, 26, 38)
		p.Material = Enum.Material.SmoothPlastic
		p.CFrame = cf
		p.Parent = parent

		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Right
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 36
		gui.Parent = p

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextColor3 = color
		lbl.Text = text
		lbl.Parent = gui
	end

	local function cleanupABShowcase()
		if showcaseState.folder then
			showcaseState.folder:Destroy()
			showcaseState.folder = nil
		end
		if showcaseState.phaseBanner then
			showcaseState.phaseBanner:Destroy()
			showcaseState.phaseBanner = nil
			showcaseState.phaseLabel = nil
		end
		for _, entry in ipairs(showcaseState.entries) do
			local m = entry.handle.model
			if type(PlantAnimationController.UnregisterPlantModel) == "function" then
				PlantAnimationController.UnregisterPlantModel(m)
			end
		end
		showcaseState.entries = {}

		for _, rec in ipairs(showcaseState.hiddenHudFrames) do
			if rec.gui and rec.gui.Parent then
				rec.gui.Visible = rec.prev
			end
		end
		showcaseState.hiddenHudFrames = {}

		local cam = Workspace.CurrentCamera
		if cam and showcaseState.prevCameraType then
			cam.CameraType = showcaseState.prevCameraType
			if showcaseState.prevCameraCF then
				cam.CFrame = showcaseState.prevCameraCF
			end
		end
		showcaseState.prevCameraType = nil
		showcaseState.prevCameraCF = nil
		showcaseState.lockedCamCF = nil
	end

	local function setABPhase(phaseName: string, triggerBurst: boolean?)
		showcaseState.currentPhase = phaseName
		if showcaseState.phaseLabel then
			if phaseName == "Idle" then
				showcaseState.phaseLabel.Text =
					"BLENDER « GW2 VELOUTÉ » — 1/3 IDLE (6 Espèces + 2 Hybrides Auto-Fit)"
				showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(165, 240, 255)
			elseif phaseName == "Shoot" then
				showcaseState.phaseLabel.Text = "BLENDER « GW2 VELOUTÉ » — 2/3 TIRS MULTI-SOCKETS & ACTIONS"
				showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(255, 225, 95)
			elseif phaseName == "Hit" then
				showcaseState.phaseLabel.Text =
					"BLENDER « GW2 VELOUTÉ » — 3/3 RÉACTION MORSURE (Zéro clipping MLG)"
				showcaseState.phaseLabel.TextColor3 = Color3.fromRGB(255, 130, 130)
			end
		end

		if triggerBurst then
			for _, item in ipairs(showcaseState.entries) do
				if phaseName == "Shoot" then
					local targetPos = item.dummy.Position + Vector3.new(0, 0.8, 0)
					PlantAnimationController.TriggerAction(item.handle, item.actionType, nil, targetPos)
				elseif phaseName == "Hit" then
					PlantAnimationController.TriggerAction(item.handle, "Hit", 1, nil)
				end
			end
		end
	end

	local function setupABShowcase(): { [string]: any }
		cleanupABShowcase()

		local folder = Instance.new("Folder")
		folder.Name = "Step27_Final_ShowcaseStage"
		folder.Parent = Workspace
		showcaseState.folder = folder

		if rootScreenGui then
			for _, child in ipairs(rootScreenGui:GetChildren()) do
				if child:IsA("GuiObject") then
					table.insert(showcaseState.hiddenHudFrames, { gui = child, prev = child.Visible })
					child.Visible = false
				end
			end

			local banner = Instance.new("Frame")
			banner.Name = "FinalPhaseBanner"
			banner.AnchorPoint = Vector2.new(0.5, 0)
			banner.Position = UDim2.new(0.5, 0, 0, 12)
			banner.Size = UDim2.new(0.76, 0, 0, 46)
			banner.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
			banner.BackgroundTransparency = 0.10
			banner.ZIndex = 50
			banner.Parent = rootScreenGui
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 12)
			c.Parent = banner
			local s = Instance.new("UIStroke")
			s.Color = Color3.fromRGB(95, 205, 255)
			s.Thickness = 2
			s.Parent = banner

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBlack
			lbl.TextSize = 19
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			lbl.Text = "BLENDER 5.3 « GW2 VELOUTÉ » — 6 ESPÈCES + 2 HYBRIDES"
			lbl.ZIndex = 51
			lbl.Parent = banner

			showcaseState.phaseBanner = banner
			showcaseState.phaseLabel = lbl
		end

		local stageCenter = Vector3.new(0, 46, -150)

		local deck = Instance.new("Part")
		deck.Name = "StageDeck"
		deck.Size = Vector3.new(26, 1.2, 46)
		deck.CFrame = CFrame.new(stageCenter + Vector3.new(6, -0.6, 0))
		deck.Anchored = true
		deck.Color = Color3.fromRGB(28, 34, 48)
		deck.Material = Enum.Material.SmoothPlastic
		deck.Parent = folder

		local divider = Instance.new("Part")
		divider.Name = "HybridDivider"
		divider.Size = Vector3.new(24, 0.16, 0.30)
		divider.CFrame = CFrame.new(stageCenter + Vector3.new(6, 0.08, 9.4))
		divider.Anchored = true
		divider.Color = Color3.fromRGB(255, 195, 70)
		divider.Material = Enum.Material.Neon
		divider.Parent = folder

		buildSign(
			folder,
			"6 ESPÈCES PURES (Blender Slerp 60 FPS)",
			Color3.fromRGB(110, 235, 255),
			CFrame.new(stageCenter + Vector3.new(-2.4, 7.2, -5.2)) * CFrame.Angles(0, 0, 0)
		)
		buildSign(
			folder,
			"HYBRIDES AUTO-FIT + PONTS ADN",
			Color3.fromRGB(255, 200, 90),
			CFrame.new(stageCenter + Vector3.new(-2.4, 7.2, 14.8))
		)

		-- 6 espèces pures + 2 hybrides alignés en Z (-16.5 à +17.5)
		local zCoords = { -16.5, -11.5, -6.5, -1.5, 3.5, 8.0, 13.0, 18.0 }
		local specs = {
			{ kind = "TournesolSkibidi", plantId = "TournesolSkibidi", organs = nil, action = "Shoot" },
			{ kind = "PistoSigma", plantId = "PistoSigma", organs = nil, action = "Shoot" },
			{ kind = "NoixGigaChad", plantId = "NoixGigaChad", organs = nil, action = "Shoot" },
			{ kind = "CactusTungTung", plantId = "CactusTungTung", organs = nil, action = "Shoot" },
			{ kind = "ChampiAcide", plantId = "ChampiAcide", organs = nil, action = "Shoot" },
			{ kind = "BombaBrainrot", plantId = "BombaBrainrot", organs = nil, action = "Shoot" },
			{
				kind = "Hybride_TournesolBomba",
				plantId = "TournesolSkibidi",
				organs = {
					Base = "TournesolSkibidi",
					Stem = "TournesolSkibidi",
					Core = "TournesolSkibidi",
					Head = "TournesolSkibidi",
					Hat = "TournesolSkibidi",
					Limbs = "BombaBrainrot",
				},
				action = "Shoot",
			},
			{
				kind = "Hybride_NoixCactus",
				plantId = "NoixGigaChad",
				organs = {
					Base = "NoixGigaChad",
					Stem = "NoixGigaChad",
					Core = "NoixGigaChad",
					Head = "NoixGigaChad",
					Hat = "TournesolSkibidi",
					Limbs = "CactusTungTung",
				},
				action = "Shoot",
			},
		}

		local summary: { [string]: any } = {}
		for idx, sp in ipairs(specs) do
			local zPos = zCoords[idx]
			local pPos = stageCenter + Vector3.new(0, 0, zPos)
			local dummyPos = stageCenter + Vector3.new(14.5, 1.5, zPos)

			local model = AssetRegistry.CloneModularPlant(sp.plantId, nil, nil, nil, sp.organs)
			model.Name = "Showcase_" .. sp.kind
			model:SetAttribute("PlantId", sp.plantId)
			model:PivotTo(CFrame.new(pPos))
			model.Parent = folder

			local dummy = Instance.new("Part")
			dummy.Name = "TargetDummy_" .. tostring(idx)
			dummy.Size = Vector3.new(1.3, 3.0, 1.3)
			dummy.CFrame = CFrame.new(dummyPos)
			dummy.Anchored = true
			dummy.Color = Color3.fromRGB(105, 145, 88)
			dummy.Material = Enum.Material.SmoothPlastic
			dummy.Parent = folder

			local dHead = Instance.new("Part")
			dHead.Size = Vector3.new(1.1, 1.1, 1.1)
			dHead.CFrame = CFrame.new(dummyPos + Vector3.new(0, 2.05, 0))
			dHead.Anchored = true
			dHead.Color = Color3.fromRGB(145, 195, 115)
			dHead.Material = Enum.Material.SmoothPlastic
			dHead.Parent = dummy

			local handle = PlantAnimationController.RegisterPlantModel(model, "BlenderSlerp")
			if handle then
				table.insert(showcaseState.entries, {
					kind = sp.kind,
					handle = handle,
					dummy = dummy,
					actionType = sp.action,
				})
				local bridges = 0
				for _, desc in ipairs(model:GetDescendants()) do
					if desc:IsA("BasePart") and string.sub(desc.Name, 1, 12) == "GraftBridge_" then
						bridges += 1
					end
				end
				summary[sp.kind] = {
					body = handle.bodySpecies,
					limbs = handle.limbsSpecies,
					armedHybrid = handle.hasArmedHybridLimbs,
					lockHead = handle.lockHeadToCore,
					graftBridges = bridges,
				}
			end
		end

		local targetCamCF =
			CFrame.lookAt(stageCenter + Vector3.new(23.5, 14.5, 29.0), stageCenter + Vector3.new(4.5, 2.4, 0.8))
		showcaseState.lockedCamFov = 48
		showcaseState.lockedCamCF = targetCamCF
		local cam = Workspace.CurrentCamera
		if cam then
			showcaseState.prevCameraType = cam.CameraType
			showcaseState.prevCameraCF = cam.CFrame
			cam.CameraType = Enum.CameraType.Scriptable
			cam.FieldOfView = showcaseState.lockedCamFov
			cam.CFrame = targetCamCF
		end

		setABPhase("Idle", false)
		return {
			ok = #showcaseState.entries == 8,
			count = #showcaseState.entries,
			rigs = summary,
		}
	end

	-- Mesure réelle des FPS et du frametime RenderStepped sur 20 plantes (6 espèces + hybrides)
	local function runFPSBenchmark(): { [string]: any }
		local benchFolder = Instance.new("Folder")
		benchFolder.Name = "Step27_FPS_20Plants_Final"
		benchFolder.Parent = Workspace

		local origin = Vector3.new(0, 56, -210)
		local roster =
			{ "TournesolSkibidi", "PistoSigma", "NoixGigaChad", "CactusTungTung", "ChampiAcide", "BombaBrainrot" }
		local hybridOrgans = {
			Base = "TournesolSkibidi",
			Stem = "TournesolSkibidi",
			Core = "TournesolSkibidi",
			Head = "TournesolSkibidi",
			Hat = "TournesolSkibidi",
			Limbs = "BombaBrainrot",
		}

		local handles: { RigHandle } = {}
		local models: { Model } = {}
		for i = 1, 20 do
			local row = math.floor((i - 1) / 5)
			local col = (i - 1) % 5
			local isHybrid = (i % 4 == 0)
			local pId = if isHybrid then "TournesolSkibidi" else roster[((i - 1) % #roster) + 1]
			local org = if isHybrid then hybridOrgans else nil
			local m = AssetRegistry.CloneModularPlant(pId, nil, nil, nil, org)
			m:SetAttribute("PlantId", pId)
			m:PivotTo(CFrame.new(origin + Vector3.new(col * 5.0, 0, (row - 1.5) * 5.0)))
			m.Parent = benchFolder
			table.insert(models, m)
			local h = PlantAnimationController.RegisterPlantModel(m, "BlenderSlerp")
			if h then
				table.insert(handles, h)
			end
		end

		task.wait(0.5)
		local samples: { number } = {}
		local shootTick = 0
		local done = false
		local conn = RunService.RenderStepped:Connect(function(dt: number)
			if done then
				return
			end
			table.insert(samples, dt)
			shootTick += dt
			if shootTick >= 0.85 then
				shootTick = 0
				for idx, h in ipairs(handles) do
					if idx % 3 == 1 then
						PlantAnimationController.TriggerAction(h, "Shoot", nil, nil)
					end
				end
			end
		end)
		task.wait(2.5)
		done = true
		conn:Disconnect()

		for _, m in ipairs(models) do
			if type(PlantAnimationController.UnregisterPlantModel) == "function" then
				PlantAnimationController.UnregisterPlantModel(m)
			end
			m:Destroy()
		end
		benchFolder:Destroy()

		table.sort(samples)
		local n = #samples
		local sum = 0
		for _, v in ipairs(samples) do
			sum += v
		end
		local avgDt = if n > 0 then sum / n else 0.0166
		local p95Dt = if n > 0 then samples[math.max(1, math.floor(n * 0.95))] else 0.0166
		return {
			BlenderSlerp_20Plants = {
				plants = #handles,
				frames = n,
				avgMs = math.floor(avgDt * 100000) / 100,
				p95Ms = math.floor(p95Dt * 100000) / 100,
				avgFps = math.floor((1 / math.max(0.0001, avgDt)) * 10) / 10,
			},
		}
	end

	if type(controller.SetShowcaseHooks) == "function" then
		controller.SetShowcaseHooks({
			SetupABShowcase = setupABShowcase,
			SetABPhase = setABPhase,
			RunFPSBenchmark = runFPSBenchmark,
			CleanupABShowcase = cleanupABShowcase,
			GetShowcaseFolder = function()
				return showcaseState.folder
			end,
			StepShowcaseCamera = function(cam: Camera?)
				if showcaseState.folder ~= nil and showcaseState.lockedCamCF ~= nil and cam then
					if cam.CameraType ~= Enum.CameraType.Scriptable then
						cam.CameraType = Enum.CameraType.Scriptable
					end
					cam.FieldOfView = showcaseState.lockedCamFov
					cam.CFrame = showcaseState.lockedCamCF
				end
			end,
			SpawnShowcaseProjectile = spawnSignatureVisualProjectile,
		})
	end

	return showcaseState
end

return PlantAnimShowcaseStudio
