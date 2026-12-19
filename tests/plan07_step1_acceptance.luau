--!strict
--[[
	================================================================================
	plan07_step1_acceptance.luau — Tests Boîte Noire & Régression (PLAN_07 Étape 1)
	================================================================================
	Exécutable en CLI via `lune run tests/plan07_step1_acceptance.luau` (avec stubs
	Roblox minimaux) ET/OU dans Roblox Studio (`execute_luau`).
	Ne modifie aucun fichier sous `src/`.

	Invariants vérifiés (SPEC.md §2–§3) :
	  1. ConfigEconomyAndRetention.ECONOMY : NEXT_WAVE_GOLD_BONUS_RATE == 0.10,
	     JUICE_WAVE_START_MIN == 35 et constantes existantes préservées.
	  2. EconomySimulator.RunAll() : 0 échec.
	  3. CombatSimulation.startNextWaveForState : Coup de Jus >= 35 % (0 -> 35,
	     18 -> 35, 60 -> 60 conservé) et gardes waveActive / gameOver.
	  4. Bonus +10 % non cumulable : waveReadyForNextBonus (false -> true après
	     victoire vague >= 1 -> consommé en 1.10 au lancement manuel, jamais 1.20),
	     collectOrb (x1.10), bonus de fin de vague (x1.10 puis reset 1.0).
	  5. Reset sur gameOver : waveReadyForNextBonus = false, waveGoldBonusMult = 1.0.
	  6. CombatRemoteHandlers + isClientMenuOpen :
	     - Anti double-clic StartWave (jamais +20 %).
	     - SetMenuOpen(true) gèle autoWaveCountdown sans effacer autoWaveEnabled ;
	       validation booléenne stricte ; auto-wave hors menu démarre sans bonus +10 %.
	     - RestartPlot ("RetryWave" et "ResetRun") remet waveReadyForNextBonus = false
	       et waveGoldBonusMult = 1.0 SANS effacer isClientMenuOpen.
	================================================================================
]]

type CheckResult = {
	name: string,
	ok: boolean,
	detail: string,
}

local isLune = (game :: any) == nil

-- ============================================================================
-- 1. BOOTSTRAP RUNTIME (LUNE CLI OU ROBLOX STUDIO)
-- ============================================================================

local luneProcess: any = nil
local fakeGame: any = nil
local sharedFolder: any = nil
local serverModulesFolder: any = nil

local function buildLuneEnvironment()
	local req: any = require
	local fs = req("@lune/fs")
	local luau = req("@lune/luau")
	local taskLib = req("@lune/task")
	luneProcess = req("@lune/process")

	-- Stubs mathématiques / types Roblox minimaux
	local function makeColor3(r: number, g: number, b: number): any
		return { R = r, G = g, B = b }
	end
	local Color3Stub = {
		new = function(r: number?, g: number?, b: number?)
			return makeColor3(r or 0, g or 0, b or 0)
		end,
		fromRGB = function(r: number, g: number, b: number)
			return makeColor3(r / 255, g / 255, b / 255)
		end,
		fromHSV = function(h: number, s: number, v: number)
			return makeColor3(h, s, v)
		end,
	}

	local Vector2Stub: any = {}
	local v2Mt: any = {
		__add = function(a: any, b: any)
			return Vector2Stub.new(a.X + b.X, a.Y + b.Y)
		end,
		__sub = function(a: any, b: any)
			return Vector2Stub.new(a.X - b.X, a.Y - b.Y)
		end,
		__mul = function(a: any, b: any)
			if type(b) == "number" then
				return Vector2Stub.new(a.X * b, a.Y * b)
			elseif type(a) == "number" then
				return Vector2Stub.new(b.X * a, b.Y * a)
			end
			return Vector2Stub.new(a.X * b.X, a.Y * b.Y)
		end,
	}
	function Vector2Stub.new(x: number?, y: number?): any
		return setmetatable({ X = x or 0, Y = y or 0 }, v2Mt)
	end
	Vector2Stub.zero = Vector2Stub.new(0, 0)

	local Vector3Stub: any = {}
	local vecMt: any
	vecMt = {
		__add = function(a: any, b: any)
			return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y, Z = a.Z + b.Z }, vecMt)
		end,
		__sub = function(a: any, b: any)
			return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, vecMt)
		end,
		__mul = function(a: any, b: any)
			if type(b) == "number" then
				return setmetatable({ X = a.X * b, Y = a.Y * b, Z = a.Z * b }, vecMt)
			elseif type(a) == "number" then
				return setmetatable({ X = b.X * a, Y = b.Y * a, Z = b.Z * a }, vecMt)
			end
			return setmetatable({ X = a.X * b.X, Y = a.Y * b.Y, Z = a.Z * b.Z }, vecMt)
		end,
		__index = function(t: any, k: string)
			if k == "Magnitude" then
				return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
			elseif k == "Unit" then
				local m = math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
				if m > 0 then
					return setmetatable({ X = t.X / m, Y = t.Y / m, Z = t.Z / m }, vecMt)
				end
				return setmetatable({ X = 0, Y = 0, Z = 0 }, vecMt)
			end
			return nil
		end,
	}
	function Vector3Stub.new(x: number?, y: number?, z: number?): any
		return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, vecMt)
	end
	Vector3Stub.zero = Vector3Stub.new(0, 0, 0)
	Vector3Stub.one = Vector3Stub.new(1, 1, 1)

	local CFrameStub: any = {}
	local cfMt: any
	cfMt = {
		__mul = function(a: any, b: any)
			local ap = a.Position
			local bp = b.Position
			return CFrameStub.new(ap.X + bp.X, ap.Y + bp.Y, ap.Z + bp.Z)
		end,
		__index = {
			ToObjectSpace = function(self: any, other: any)
				local p = other.Position - self.Position
				return CFrameStub.new(p.X, p.Y, p.Z)
			end,
			PointToObjectSpace = function(self: any, point: any)
				return point - self.Position
			end,
			Inverse = function(self: any)
				return CFrameStub.new(-self.Position.X, -self.Position.Y, -self.Position.Z)
			end,
		},
	}
	function CFrameStub.new(x: number?, y: number?, z: number?): any
		local pos = Vector3Stub.new(x or 0, y or 0, z or 0)
		return setmetatable({ Position = pos, X = pos.X, Y = pos.Y, Z = pos.Z }, cfMt)
	end
	function CFrameStub.Angles(_rx: number?, _ry: number?, _rz: number?): any
		return CFrameStub.new(0, 0, 0)
	end
	CFrameStub.identity = CFrameStub.new(0, 0, 0)

	local UDimStub = {
		new = function(s: number?, o: number?)
			return { Scale = s or 0, Offset = o or 0 }
		end,
	}
	local UDim2Stub = {
		new = function(xs: number?, xo: number?, ys: number?, yo: number?)
			return { X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }
		end,
		fromScale = function(xs: number?, ys: number?)
			return { X = { Scale = xs or 0, Offset = 0 }, Y = { Scale = ys or 0, Offset = 0 } }
		end,
		fromOffset = function(xo: number?, yo: number?)
			return { X = { Scale = 0, Offset = xo or 0 }, Y = { Scale = 0, Offset = yo or 0 } }
		end,
	}
	local RectStub = {
		new = function(minX: number?, minY: number?, maxX: number?, maxY: number?)
			return { Min = Vector2Stub.new(minX or 0, minY or 0), Max = Vector2Stub.new(maxX or 0, maxY or 0) }
		end,
	}
	local NumberRangeStub = {
		new = function(a: number, b: number?)
			return { Min = a, Max = b or a }
		end,
	}
	local TweenInfoStub = {
		new = function(...: any)
			return { ... }
		end,
	}
	local NumberSequenceKeypointStub = {
		new = function(t: number, v: number)
			return { Time = t, Value = v }
		end,
	}
	local NumberSequenceStub = {
		new = function(v: any)
			return { Keypoints = if type(v) == "table" then v else { { Time = 0, Value = v }, { Time = 1, Value = v } } }
		end,
	}
	local ColorSequenceKeypointStub = {
		new = function(t: number, v: any)
			return { Time = t, Value = v }
		end,
	}
	local ColorSequenceStub = {
		new = function(v: any)
			return { Keypoints = if type(v) == "table" then v else { { Time = 0, Value = v }, { Time = 1, Value = v } } }
		end,
	}

	local RandomStub = {
		new = function(seed: number?)
			local stateVal = seed or 123456
			return {
				NextNumber = function(_self: any, a: number?, b: number?)
					stateVal = (stateVal * 1103515245 + 12345) % 2147483648
					local r = stateVal / 2147483648
					if a and b then
						return a + (b - a) * r
					end
					return r
				end,
				NextInteger = function(self: any, a: number, b: number)
					return math.floor(self:NextNumber(a, b + 0.999999))
				end,
			}
		end,
	}

	local EnumStub = setmetatable({
		PartType = { Ball = "Ball", Block = "Block", Cylinder = "Cylinder" },
		Material = { Neon = "Neon", SmoothPlastic = "SmoothPlastic" },
		BulkMoveMode = { FireCFrameChanged = "FireCFrameChanged" },
		EasingStyle = { Back = "Back", Quad = "Quad", Linear = "Linear" },
		EasingDirection = { Out = "Out", In = "In" },
		Font = setmetatable({}, {
			__index = function(_t: any, k: string)
				return k
			end,
		}),
		TextXAlignment = { Left = "Left", Center = "Center", Right = "Right" },
		TextYAlignment = { Top = "Top", Center = "Center", Bottom = "Bottom" },
		TextTruncate = { None = "None", AtEnd = "AtEnd" },
		AutomaticSize = { None = "None", X = "X", Y = "Y", XY = "XY" },
		FillDirection = { Horizontal = "Horizontal", Vertical = "Vertical" },
		SortOrder = { LayoutOrder = "LayoutOrder", Name = "Name" },
		HorizontalAlignment = { Left = "Left", Center = "Center", Right = "Right" },
		VerticalAlignment = { Top = "Top", Center = "Center", Bottom = "Bottom" },
		ScrollingDirection = { X = "X", Y = "Y", XY = "XY" },
		ElasticBehavior = { WhenScrollable = "WhenScrollable" },
		ScaleType = { Fit = "Fit", Stretch = "Stretch", Slice = "Slice" },
		ApplyStrokeMode = { Contextual = "Contextual", Border = "Border" },
		DominantAxis = { Width = "Width", Height = "Height" },
	}, {
		__index = function(_t: any, key: string)
			return setmetatable({}, {
				__index = function(_t2: any, val: string)
					return key .. "." .. val
				end,
			})
		end,
	})

	local function makeSignal(): any
		local listeners: { (...any) -> () } = {}
		local sig: any = {}
		sig.Connect = function(_self: any, fn: (...any) -> ())
			table.insert(listeners, fn)
			return {
				Connected = true,
				Disconnect = function(conn: any)
					conn.Connected = false
					local idx = table.find(listeners, fn)
					if idx then
						table.remove(listeners, idx)
					end
				end,
			}
		end
		sig.Once = function(self: any, fn: (...any) -> ())
			local conn: any
			conn = self:Connect(function(...: any)
				if conn then
					conn:Disconnect()
				end
				fn(...)
			end)
			return conn
		end
		sig.Fire = function(_self: any, ...: any)
			for _, fn in ipairs(table.clone(listeners)) do
				fn(...)
			end
		end
		return sig
	end

	local simClock: number? = nil
	local function clockNow(): number
		return if simClock ~= nil then simClock else os.clock()
	end

	local InstanceStub: any = {}
	local makeInstance: (className: string, name: string?) -> any
	makeInstance = function(className: string, name: string?): any
		local children: { any } = {}
		local attrs: { [string]: any } = {}
		local propSignals: { [string]: any } = {}
		local attrSignals: { [string]: any } = {}
		local childAddedSig = makeSignal()
		local childRemovedSig = makeSignal()
		local destroyingSig = makeSignal()
		local inst: any = {
			_isStubInstance = true,
			_children = children,
			_parent = nil :: any,
			_props = {
				ClassName = className,
				Name = name or className,
				Position = if className == "Part" or className == "MeshPart"
					then Vector3Stub.new(0, 0, 0)
					else UDim2Stub.new(0, 0, 0, 0),
				CFrame = CFrameStub.identity,
				Size = if className == "Part" or className == "MeshPart"
					then Vector3Stub.new(1, 1, 1)
					else UDim2Stub.new(0, 0, 0, 0),
				AnchorPoint = Vector2Stub.new(0, 0),
				AbsoluteSize = Vector2Stub.new(0, 0),
				AbsolutePosition = Vector2Stub.new(0, 0),
				ViewportSize = Vector2Stub.new(1920, 1080),
				Scale = 1,
				MinSize = Vector2Stub.new(0, 0),
				MaxSize = Vector2Stub.new(math.huge, math.huge),
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				PrimaryPart = nil :: any,
				Enabled = if className == "ProximityPrompt" then false else true,
				Visible = if className == "Frame"
						or className == "TextButton"
						or className == "TextLabel"
						or className == "ScrollingFrame"
						or className == "ImageLabel"
					then true
					else false,
				Active = true,
				Text = "",
				TextSize = 14,
				TextWrapped = false,
				TextScaled = false,
				BackgroundColor3 = Color3Stub.new(1, 1, 1),
				TextColor3 = Color3Stub.new(1, 1, 1),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 1,
				LayoutOrder = 0,
				CanvasPosition = Vector2Stub.new(0, 0),
				CanvasSize = UDim2Stub.new(0, 0, 0, 0),
				ScrollingEnabled = true,
				Value = 0,
			},
			Triggered = makeSignal(),
			Changed = makeSignal(),
			Completed = makeSignal(),
			Activated = makeSignal(),
			MouseButton1Click = makeSignal(),
			MouseEnter = makeSignal(),
			MouseLeave = makeSignal(),
			OnServerEvent = makeSignal(),
			OnClientEvent = makeSignal(),
			ChildAdded = childAddedSig,
			ChildRemoved = childRemovedSig,
			Destroying = destroyingSig,
		}

		local mt: any = {}
		mt.__index = function(self: any, k: string): any
			if k == "Parent" then
				return rawget(self, "_parent")
			end
			local pVal = rawget(self, "_props")[k]
			if pVal ~= nil then
				return pVal
			end
			return rawget(self, k)
		end
		mt.__newindex = function(self: any, k: string, v: any)
			if k == "Parent" then
				local oldParent = rawget(self, "_parent")
				if oldParent and oldParent._children then
					local idx = table.find(oldParent._children, self)
					if idx then
						table.remove(oldParent._children, idx)
						if oldParent.ChildRemoved then
							oldParent.ChildRemoved:Fire(self)
						end
					end
				end
				rawset(self, "_parent", v)
				if v and v._children and not table.find(v._children, self) then
					table.insert(v._children, self)
					if v.ChildAdded then
						v.ChildAdded:Fire(self)
					end
				end
				if propSignals["Parent"] then
					propSignals["Parent"]:Fire()
				end
			elseif type(v) == "function" then
				rawset(self, k, v)
			else
				local propsTbl = rawget(self, "_props")
				local oldVal = propsTbl[k]
				propsTbl[k] = v
				if oldVal ~= v and propSignals[k] then
					propSignals[k]:Fire()
				end
			end
		end

		function inst:GetPropertyChangedSignal(propName: string): any
			if not propSignals[propName] then
				propSignals[propName] = makeSignal()
			end
			return propSignals[propName]
		end

		function inst:GetAttributeChangedSignal(attrName: string): any
			if not attrSignals[attrName] then
				attrSignals[attrName] = makeSignal()
			end
			return attrSignals[attrName]
		end

		function inst:IsA(targetClass: string): boolean
			if self.ClassName == targetClass then
				return true
			end
			if targetClass == "BasePart" and (self.ClassName == "Part" or self.ClassName == "MeshPart") then
				return true
			end
			if
				targetClass == "GuiObject"
				and (
					self.ClassName == "Frame"
					or self.ClassName == "TextButton"
					or self.ClassName == "TextLabel"
					or self.ClassName == "ScrollingFrame"
					or self.ClassName == "ImageLabel"
				)
			then
				return true
			end
			if
				targetClass == "BaseRemoteEvent"
				and (self.ClassName == "RemoteEvent" or self.ClassName == "UnreliableRemoteEvent")
			then
				return true
			end
			return false
		end

		function inst:FindFirstChild(childName: string, recursive: boolean?): any
			for _, child in ipairs(self._children) do
				if child.Name == childName then
					return child
				end
				if recursive then
					local found = child:FindFirstChild(childName, true)
					if found then
						return found
					end
				end
			end
			return nil
		end

		function inst:WaitForChild(childName: string, timeoutSec: number?): any
			local found = self:FindFirstChild(childName)
			if not found then
				if timeoutSec ~= nil then
					return nil
				end
				error(string.format("WaitForChild('%s') introuvable dans %s", childName, tostring(self.Name)))
			end
			return found
		end

		function inst:FindFirstChildOfClass(targetClass: string): any
			for _, child in ipairs(self._children) do
				if child.ClassName == targetClass then
					return child
				end
			end
			return nil
		end

		function inst:FindFirstChildWhichIsA(targetClass: string, recursive: boolean?): any
			for _, child in ipairs(self._children) do
				if child:IsA(targetClass) then
					return child
				end
				if recursive then
					local found = child:FindFirstChildWhichIsA(targetClass, true)
					if found then
						return found
					end
				end
			end
			return nil
		end

		function inst:GetChildren(): { any }
			return table.clone(self._children)
		end

		function inst:GetDescendants(): { any }
			local out = {}
			local function walk(node: any)
				for _, child in ipairs(node._children) do
					table.insert(out, child)
					walk(child)
				end
			end
			walk(self)
			return out
		end

		function inst:SetAttribute(key: string, val: any)
			local old = attrs[key]
			attrs[key] = val
			if old ~= val and attrSignals[key] then
				attrSignals[key]:Fire()
			end
		end

		function inst:GetAttribute(key: string): any
			return attrs[key]
		end

		function inst:PivotTo(cf: any)
			self.CFrame = cf
			self.Position = cf.Position
		end

		function inst:GetPivot(): any
			return self.CFrame or CFrameStub.identity
		end

		function inst:ScaleTo(_s: number) end

		function inst:Clone(): any
			return makeInstance(self.ClassName, self.Name)
		end

		function inst:Destroy()
			destroyingSig:Fire()
			self.Parent = nil
			table.clear(self._children)
		end

		function inst:FireClient(_player: any, ...: any)
			self.OnClientEvent:Fire(...)
		end

		function inst:FireAllClients(...: any)
			self.OnClientEvent:Fire(...)
		end

		function inst:FireServer(player: any, ...: any)
			self.OnServerEvent:Fire(player, ...)
		end

		setmetatable(inst, mt)
		return inst
	end

	function InstanceStub.new(className: string, parent: any?): any
		local obj = makeInstance(className, className)
		if parent ~= nil then
			obj.Parent = parent
		end
		return obj
	end

	local workspaceInst = makeInstance("Workspace", "Workspace")
	local currentCam = makeInstance("Camera", "CurrentCamera")
	currentCam.ViewportSize = Vector2Stub.new(1920, 1080)
	workspaceInst.CurrentCamera = currentCam
	function workspaceInst:BulkMoveTo(_parts: { any }, _cframes: { any }, _mode: any) end
	function workspaceInst:GetServerTimeNow(): number
		return clockNow()
	end

	local replicatedStorageInst = makeInstance("ReplicatedStorage", "ReplicatedStorage")
	local serverScriptServiceInst = makeInstance("ServerScriptService", "ServerScriptService")
	local playersInst = makeInstance("Players", "Players")
	local localPlayerInst = makeInstance("Player", "LocalPlayer")
	localPlayerInst.UserId = 1001
	localPlayerInst.CharacterAdded = makeSignal()
	localPlayerInst.CharacterRemoving = makeSignal()
	localPlayerInst.Parent = playersInst
	local localPlayerGuiInst = makeInstance("PlayerGui", "PlayerGui")
	localPlayerGuiInst.Parent = localPlayerInst
	playersInst.LocalPlayer = localPlayerInst
	function playersInst:GetPlayers(): { any }
		return {}
	end

	local guidSeq = 0
	local httpServiceInst = makeInstance("HttpService", "HttpService")
	function httpServiceInst:GenerateGUID(_wrap: boolean?): string
		guidSeq += 1
		return "guid-" .. tostring(guidSeq)
	end

	local debrisInst = makeInstance("Debris", "Debris")
	function debrisInst:AddItem(_item: any, _life: number?) end

	local tweenServiceInst = makeInstance("TweenService", "TweenService")
	function tweenServiceInst:Create(obj: any, _info: any, props: any): any
		local sig = makeSignal()
		return {
			Completed = sig,
			Play = function()
				if type(props) == "table" and obj ~= nil then
					for k, v in pairs(props) do
						obj[k] = v
					end
				end
				sig:Fire()
			end,
			Cancel = function() end,
		}
	end

	local runServiceInst = makeInstance("RunService", "RunService")
	runServiceInst.RenderStepped = makeSignal()
	runServiceInst.Heartbeat = makeSignal()
	function runServiceInst:IsStudio(): boolean
		return false
	end

	local collectionServiceInst = makeInstance("CollectionService", "CollectionService")
	function collectionServiceInst:GetTagged(_tag: string): { any }
		return {}
	end
	function collectionServiceInst:GetInstanceAddedSignal(_tag: string): any
		return makeSignal()
	end
	function collectionServiceInst:GetInstanceRemovedSignal(_tag: string): any
		return makeSignal()
	end

	local services: { [string]: any } = {
		Workspace = workspaceInst,
		ReplicatedStorage = replicatedStorageInst,
		ServerScriptService = serverScriptServiceInst,
		Players = playersInst,
		HttpService = httpServiceInst,
		Debris = debrisInst,
		TweenService = tweenServiceInst,
		RunService = runServiceInst,
		CollectionService = collectionServiceInst,
	}

	fakeGame = {
		GetService = function(_self: any, name: string): any
			local svc = services[name]
			if not svc then
				svc = makeInstance(name, name)
				services[name] = svc
			end
			return svc
		end,
	}

	-- Arborescence virtuelle alignée sur default.project.json
	sharedFolder = makeInstance("Folder", "Shared")
	sharedFolder.Parent = replicatedStorageInst

	serverModulesFolder = makeInstance("Folder", "Modules")
	serverModulesFolder.Parent = serverScriptServiceInst

	local moduleCache: { [any]: any } = {}
	local loadingModules: { [any]: boolean } = {}

	local function registerTree(folderInst: any, dirPath: string)
		for _, entry in ipairs(fs.readDir(dirPath)) do
			local fullPath = dirPath .. "/" .. entry
			if fs.isFile(fullPath) and string.sub(entry, -5) == ".luau" then
				local modName = string.sub(entry, 1, #entry - 5)
				local modInst = makeInstance("ModuleScript", modName)
				modInst._sourcePath = fullPath
				modInst.Parent = folderInst
			end
		end
	end

	registerTree(sharedFolder, "src/shared")
	registerTree(serverModulesFolder, "src/server")
	local clientModulesFolder = makeInstance("Folder", "ClientModules")
	registerTree(clientModulesFolder, "src/client/modules")

	local customRequire: (target: any) -> any
	customRequire = function(target: any): any
		if type(target) == "string" then
			return req(target)
		end
		if moduleCache[target] ~= nil then
			return moduleCache[target]
		end
		if loadingModules[target] then
			error("Cycle de require détecté sur " .. tostring(target.Name))
		end
		local srcPath = target._sourcePath
		if type(srcPath) ~= "string" then
			error("ModuleScript sans _sourcePath: " .. tostring(target.Name))
		end
		loadingModules[target] = true
		local sourceCode = fs.readFile(srcPath)
		local origTypeof = typeof
		local function stubTypeof(val: any): string
			if type(val) == "table" and rawget(val, "_isStubInstance") == true then
				return "Instance"
			end
			return origTypeof(val)
		end
		local customOs = table.clone(os)
		customOs.clock = clockNow
		local baseGlobals: { [string]: any } = {
			assert = assert,
			error = error,
			getmetatable = getmetatable,
			ipairs = ipairs,
			next = next,
			pairs = pairs,
			pcall = pcall,
			print = print,
			select = select,
			setmetatable = setmetatable,
			tonumber = tonumber,
			tostring = tostring,
			type = type,
			typeof = stubTypeof,
			unpack = unpack,
			xpcall = xpcall,
			math = math,
			string = string,
			table = table,
			os = customOs,
			coroutine = coroutine,
			bit32 = bit32,
			utf8 = utf8,
			buffer = buffer,
			warn = warn or print,
			tick = clockNow,
			game = fakeGame,
			workspace = workspaceInst,
			script = target,
			require = customRequire,
			Instance = InstanceStub,
			Color3 = Color3Stub,
			Vector2 = Vector2Stub,
			Vector3 = Vector3Stub,
			CFrame = CFrameStub,
			UDim = UDimStub,
			UDim2 = UDim2Stub,
			Rect = RectStub,
			Random = RandomStub,
			Enum = EnumStub,
			TweenInfo = TweenInfoStub,
			NumberRange = NumberRangeStub,
			NumberSequence = NumberSequenceStub,
			NumberSequenceKeypoint = NumberSequenceKeypointStub,
			ColorSequence = ColorSequenceStub,
			ColorSequenceKeypoint = ColorSequenceKeypointStub,
			task = taskLib,
		}
		local env = setmetatable(baseGlobals, {
			__index = function(_t: any, _k: string): any
				return nil
			end,
		})
		local loadedFn = luau.load(sourceCode, {
			debugName = srcPath,
			environment = env,
		})
		local res = loadedFn()
		moduleCache[target] = res
		loadingModules[target] = nil
		return res
	end

	-- Expose les stubs sur l'environnement courant pour nos tests boîte noire
	return {
		requireMod = customRequire,
		Instance = InstanceStub,
		CFrame = CFrameStub,
		Vector2 = Vector2Stub,
		Vector3 = Vector3Stub,
		Color3 = Color3Stub,
		ReplicatedStorage = replicatedStorageInst,
		Shared = sharedFolder,
		ServerModules = serverModulesFolder,
		ClientModules = clientModulesFolder,
		Workspace = workspaceInst,
		LocalPlayer = localPlayerInst,
		PlayerGui = localPlayerGuiInst,
		SetSimClock = function(t: number?)
			simClock = t
		end,
		AdvanceSimClock = function(dt: number)
			simClock = (simClock or os.clock()) + dt
		end,
	}
end

local envCtx: any
if isLune then
	envCtx = buildLuneEnvironment()
else
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ServerScriptService = game:GetService("ServerScriptService")
	sharedFolder = ReplicatedStorage:WaitForChild("Shared")
	serverModulesFolder = ServerScriptService:WaitForChild("Modules")
	local studioReq: any = require
	envCtx = {
		requireMod = function(mod: any)
			return studioReq(mod)
		end,
		Instance = Instance,
		CFrame = CFrame,
		Vector3 = Vector3,
		Color3 = Color3,
		ReplicatedStorage = ReplicatedStorage,
		Shared = sharedFolder,
		ServerModules = serverModulesFolder,
	}
end

-- ============================================================================
-- 2. OUTILS D'ASSERTION & CHARGEMENT DES MODULES SOUS TEST
-- ============================================================================

local results: { CheckResult } = {}

local function record(name: string, ok: boolean, detail: string)
	table.insert(results, { name = name, ok = ok, detail = detail })
	print(string.format("[%s] %s -- %s", if ok then "PASS" else "FAIL", name, detail))
end

local ConfigEconomyAndRetention = envCtx.requireMod(envCtx.Shared:WaitForChild("ConfigEconomyAndRetention"))
local GameConfig = envCtx.requireMod(envCtx.Shared:WaitForChild("GameConfig"))
local EconomySimulator = envCtx.requireMod(envCtx.Shared:WaitForChild("EconomySimulator"))
local CombatTypes = envCtx.requireMod(envCtx.ServerModules:WaitForChild("CombatTypes"))
local CombatSimulation = envCtx.requireMod(envCtx.ServerModules:WaitForChild("CombatSimulation"))
local CombatRemoteHandlers = envCtx.requireMod(envCtx.ServerModules:WaitForChild("CombatRemoteHandlers"))

-- Sauvegarde de l'état global CombatTypes.State (utile si exécuté dans Studio Edit/Play)
local S = CombatTypes.State
local savedCtx = S.ctx
local savedPlotStates = S.plotStates
local savedRemoteConnections = table.clone(S.remoteConnections)

local function makeMockRemote(name: string): any
	if isLune then
		return envCtx.Instance.new("RemoteEvent")
	end
	local listeners: { (...any) -> () } = {}
	local clientEvents: { { player: any, args: { any } } } = {}
	local remoteObj: any = {
		Name = name,
		_clientEvents = clientEvents,
		OnServerEvent = {
			Connect = function(_self: any, fn: (...any) -> ())
				table.insert(listeners, fn)
				return {
					Disconnect = function()
						local idx = table.find(listeners, fn)
						if idx then
							table.remove(listeners, idx)
						end
					end,
				}
			end,
		},
		FireClient = function(_self: any, player: any, ...: any)
			table.insert(clientEvents, { player = player, args = { ... } })
		end,
		FireAllClients = function(_self: any, ...: any)
			table.insert(clientEvents, { player = nil, args = { ... } })
		end,
		FireServer = function(_self: any, player: any, ...: any)
			for _, fn in ipairs(table.clone(listeners)) do
				fn(player, ...)
			end
		end,
	}
	return remoteObj
end

-- Construit un harnais serveur isolé pour tester CombatSimulation & CombatRemoteHandlers
local function createIsolatedHarness()
	local firedVisualFX: { { kind: string, payload: any } } = {}
	local pushCalls: { string } = {}

	local fakePlayer: any = if isLune
		then (function()
			local p = envCtx.Instance.new("Player")
			p.Name = "TestPlayer"
			p.DisplayName = "TestPlayer"
			p.UserId = 424242
			p.Parent = envCtx.ReplicatedStorage
			return p
		end)()
		else {
			Name = "TestPlayer",
			DisplayName = "TestPlayer",
			UserId = 424242,
			Parent = envCtx.ReplicatedStorage,
			Character = nil,
		}

	local plotModel = envCtx.Instance.new("Model")
	plotModel.Name = "TestPlot_999"
	local zombiesFolder = envCtx.Instance.new("Folder", plotModel)
	zombiesFolder.Name = "Zombies"
	local projectilesFolder = envCtx.Instance.new("Folder", plotModel)
	projectilesFolder.Name = "Projectiles"
	local orbsFolder = envCtx.Instance.new("Folder", plotModel)
	orbsFolder.Name = "Orbs"
	local plantsFolder = envCtx.Instance.new("Folder", plotModel)
	plantsFolder.Name = "Plants"

	local fakePlot: { [string]: any } = {
		id = 999,
		ownerUserId = 424242,
		originCFrame = envCtx.CFrame.new(0, 0, 0),
		model = plotModel,
		zombiesFolder = zombiesFolder,
		projectilesFolder = projectilesFolder,
		orbsFolder = orbsFolder,
		plantsFolder = plantsFolder,
	}

	local profile: { [string]: any } = {
		cash = 100,
		organParts = 0,
		bestWave = 0,
		unlockedParcelTier = 1,
		autoWaveEnabled = false,
		weedProgress = {},
		inventory = { fertilizer = 0 },
		tools = {},
		stats = { plantsPlanted = 0, plantsWatered = 0, juiceBoostsUsed = 0 },
	}

	local visualFXRemote = makeMockRemote("VisualFX")
	local origFireClient = visualFXRemote.FireClient
	visualFXRemote.FireClient = function(self: any, player: any, kind: string, payload: any)
		table.insert(firedVisualFX, { kind = kind, payload = payload })
		if origFireClient then
			origFireClient(self, player, kind, payload)
		end
	end

	local mockRemotes = {
		PlantSeed = makeMockRemote("PlantSeed"),
		UprootPlant = makeMockRemote("UprootPlant"),
		HarvestPlot = makeMockRemote("HarvestPlot"),
		UseGardenTool = makeMockRemote("UseGardenTool"),
		InspectPlant = makeMockRemote("InspectPlant"),
		UpgradePlacedPlant = makeMockRemote("UpgradePlacedPlant"),
		StartWave = makeMockRemote("StartWave"),
		RestartPlot = makeMockRemote("RestartPlot"),
		TriggerJuiceBoost = makeMockRemote("TriggerJuiceBoost"),
		ClaimBossChest = makeMockRemote("ClaimBossChest"),
		ToggleAutoWave = makeMockRemote("ToggleAutoWave"),
		SetMenuOpen = makeMockRemote("SetMenuOpen"),
		VisualFX = visualFXRemote,
	}

	local rateLimitAllowed = true
	S.plotStates = {}
	S.ctx = {
		GameConfig = GameConfig,
		GeneticsSystem = envCtx.requireMod(envCtx.Shared:WaitForChild("GeneticsSystem")),
		AssetRegistry = {
			CloneZombie = function(_typeId: string)
				local m = envCtx.Instance.new("Model")
				local p = envCtx.Instance.new("Part", m)
				p.Name = "RootPart"
				m.PrimaryPart = p
				return m
			end,
			ClonePlant = function(_plantId: string)
				return envCtx.Instance.new("Model")
			end,
			ApplyGeneVisuals = function() end,
		},
		PlotManager = {
			GetTile = function()
				return nil
			end,
		},
		ZombieMutationEngine = {
			AnalyzePlotDefense = function()
				return {}
			end,
			SelectWaveMutations = function()
				return { mutations = {}, summary = "" }
			end,
			BuildNextWavePreview = function()
				return {}
			end,
			GetCounterTip = function()
				return "Astuce test"
			end,
			ComputeIncomingDamage = function(_z: any, dmg: number)
				return dmg
			end,
			TickZombieMutation = function() end,
		},
		ProfileStore = {
			GetProfile = function(player: any)
				return if player == fakePlayer then profile else nil
			end,
			SyncLeaderstats = function() end,
		},
		QuestService = {
			ApplyCodexCashBonus = function(_prof: any, rawAmount: number)
				return rawAmount
			end,
			RecordQuestProgress = function() end,
			MarkDirty = function() end,
		},
		GeneticsService = {
			ResolveSeedSpec = function()
				return nil, false
			end,
		},
		LootCapsuleService = nil,
		BossService = {
			HasPendingChest = function()
				return false
			end,
			BuildBossBarPayload = function()
				return nil
			end,
			ClaimBossChestChoice = function()
				return false
			end,
		},
		LeaderboardService = nil,
		WeatherEventService = nil,
		Remotes = mockRemotes,
		CheckRateLimit = function()
			return rateLimitAllowed
		end,
		IsFiniteInt = function(v: any)
			return type(v) == "number" and v == v and math.abs(v) ~= math.huge and math.floor(v) == v
		end,
		IsPlayerNearPlot = function()
			return true
		end,
		GetPlayerPlot = function(player: any)
			return if player == fakePlayer then fakePlot else nil
		end,
		PushGameState = function(_player: any, mode: ("full" | "fast")?)
			table.insert(pushCalls, tostring(mode or "full"))
		end,
		UpdatePlayerPlotSign = function() end,
		OnTutorialEvent = nil,
		OnPlotArmyChanged = nil,
	} :: any

	local plantsGrid: { { any } } = {}
	local rowPlantCount: { number } = {}
	local rowZombieCount: { number } = {}
	for r = 1, 5 do
		plantsGrid[r] = {}
		rowPlantCount[r] = 0
		rowZombieCount[r] = 0
	end

	local state: any = {
		plotId = 999,
		plot = fakePlot,
		owner = fakePlayer,
		plants = plantsGrid,
		rowPlantCount = rowPlantCount,
		rowZombieCount = rowZombieCount,
		zombies = {},
		projectiles = {},
		orbs = {},
		houseHp = 5,
		maxHouseHp = 5,
		wave = 0,
		waveActive = false,
		gameOver = false,
		clearBonus = 0,
		hpMultiplier = 1,
		spawnQueue = {},
		spawnTimer = 0,
		activeMutations = {},
		mutationSummary = "",
		defenseHistory = {},
		ambientOrbTimer = 0,
		autoWaveCountdown = 0,
		bossBarSyncTimer = 0,
		lostPlantValueThisWave = 0,
		lastDefeatInfo = nil,
		activeWeatherId = nil,
		pendingWeatherId = nil,
		lastWaveActiveAttr = false,
		freeMovesUsedThisInterwave = 0,
		seedCooldownUntil = {},
		juiceGauge = 0,
		juiceDmgAccum = 0,
		lastJuiceGaugeSyncClock = 0,
		lastSyncedJuiceGauge = 0,
		ronceRageUntil = 0,
	}
	S.plotStates[999] = state

	local clearPlotCalls = 0
	local function clearPlotRuntime(st: any)
		clearPlotCalls += 1
		table.clear(st.zombies)
		table.clear(st.projectiles)
		table.clear(st.orbs)
		table.clear(st.spawnQueue)
		st.waveActive = false
		st.juiceGauge = 0
	end

	return {
		player = fakePlayer,
		profile = profile,
		state = state,
		remotes = mockRemotes,
		firedVisualFX = firedVisualFX,
		pushCalls = pushCalls,
		clearPlotRuntime = clearPlotRuntime,
		getClearPlotCalls = function()
			return clearPlotCalls
		end,
		setRateLimitAllowed = function(v: boolean)
			rateLimitAllowed = v
		end,
		cleanup = function()
			for _, conn in ipairs(S.remoteConnections) do
				conn:Disconnect()
			end
			table.clear(S.remoteConnections)
			plotModel:Destroy()
		end,
	}
end

-- ============================================================================
-- 3. EXÉCUTION DES TESTS BOÎTE NOIRE & RÉGRESSION (ÉTAPE 1)
-- ============================================================================

-- T1 : Constantes économiques Étape 1 dans ConfigEconomyAndRetention
do
	local econ = ConfigEconomyAndRetention.ECONOMY
	local hasBonusRate = type(econ) == "table" and econ.NEXT_WAVE_GOLD_BONUS_RATE == 0.10
	local hasJuiceMin = type(econ) == "table" and econ.JUICE_WAVE_START_MIN == 35
	local existingIntact = type(econ) == "table"
		and econ.ORGAN_GRAFT_COST == 65
		and econ.ORGAN_GRAFT_PARTS_COST == 1
		and econ.ORGAN_GRAFT_INVENTORY_COST == 30
	record(
		"T1: ConfigEconomyAndRetention.ECONOMY (0.10, 35 & constantes existantes)",
		hasBonusRate and hasJuiceMin and existingIntact,
		string.format(
			"NEXT_WAVE_GOLD_BONUS_RATE=%s, JUICE_WAVE_START_MIN=%s, GRAFT=%s/%s/%s",
			tostring(econ and econ.NEXT_WAVE_GOLD_BONUS_RATE),
			tostring(econ and econ.JUICE_WAVE_START_MIN),
			tostring(econ and econ.ORGAN_GRAFT_COST),
			tostring(econ and econ.ORGAN_GRAFT_PARTS_COST),
			tostring(econ and econ.ORGAN_GRAFT_INVENTORY_COST)
		)
	)
end

-- T2 : EconomySimulator.RunAll() -> 0 échec
do
	local simOk, simRes = pcall(function()
		return EconomySimulator.RunAll()
	end)
	local passed = simOk and type(simRes) == "table" and simRes.ok == true and #simRes.failedChecks == 0
	local detail = if not simOk
		then ("pcall err: " .. tostring(simRes))
		elseif type(simRes) ~= "table" then "result not table"
		else string.format("ok=%s, failedChecks=%d", tostring(simRes.ok), #(simRes.failedChecks or {}))
	record("T2: EconomySimulator.RunAll() (0 échec)", passed, detail)
end

-- T3 : Coup de Jus >= 35 % au démarrage de vague + gardes waveActive / gameOver
do
	local h = createIsolatedHarness()
	local st = h.state
	local prof = h.profile

	-- 3a : depuis 0 -> 35
	st.juiceGauge = 0
	CombatSimulation.startNextWaveForState(st, prof)
	local jFrom0 = st.juiceGauge
	local wAfter1 = st.wave

	-- 3b : garde waveActive == true -> ne doit rien lancer ni modifier
	st.juiceGauge = 12
	CombatSimulation.startNextWaveForState(st, prof)
	local guardedWhileActive = (st.wave == wAfter1) and (st.juiceGauge == 12)

	-- 3c : depuis 18 (< 35) -> 35
	st.waveActive = false
	st.juiceGauge = 18
	CombatSimulation.startNextWaveForState(st, prof)
	local jFrom18 = st.juiceGauge

	-- 3d : depuis 60 (> 35) -> reste 60
	st.waveActive = false
	st.juiceGauge = 60
	CombatSimulation.startNextWaveForState(st, prof)
	local jFrom60 = st.juiceGauge

	-- 3e : garde gameOver == true -> ne doit rien lancer ni modifier
	st.waveActive = false
	st.gameOver = true
	st.juiceGauge = 5
	local waveBeforeGO = st.wave
	CombatSimulation.startNextWaveForState(st, prof)
	local guardedOnGameOver = (st.wave == waveBeforeGO) and (st.waveActive == false) and (st.juiceGauge == 5)

	h.cleanup()
	local ok = (jFrom0 == 35) and (jFrom18 == 35) and (jFrom60 == 60) and guardedWhileActive and guardedOnGameOver
	record(
		"T3: startNextWaveForState Coup de Jus >= 35% & gardes waveActive/gameOver",
		ok,
		string.format(
			"from0=%s, from18=%s, from60=%s, guardActive=%s, guardGameOver=%s",
			tostring(jFrom0),
			tostring(jFrom18),
			tostring(jFrom60),
			tostring(guardedWhileActive),
			tostring(guardedOnGameOver)
		)
	)
end

-- T4 : Bonus +10 % non cumulable, collectOrb & clearBonus fin de vague
do
	local h = createIsolatedHarness()
	local st = h.state
	local prof = h.profile

	-- État initial : waveReadyForNextBonus doit être falsy (nil ou false)
	local initialReadyFalse = (st.waveReadyForNextBonus ~= true)

	-- Vague 1 avec grantNextWaveBonus = true quand pas prêt -> pas de +10 %
	CombatSimulation.startNextWaveForState(st, prof, true)
	local multWave1 = st.waveGoldBonusMult or 1.0
	local noBonusOnWave1 = math.abs(multWave1 - 1.0) < 0.0001

	-- Orbe sans bonus -> exactement 100
	local orbPartNoBonus = envCtx.Instance.new("Part")
	table.insert(st.orbs, {
		localX = 0,
		localZ = 0,
		value = 100,
		lifeTimer = 10,
		part = orbPartNoBonus,
	})
	prof.cash = 0
	local orbNormalAmt = CombatSimulation.collectOrb(st, 1, true)
	local orbNormalOk = (orbNormalAmt == 100) and (prof.cash == 100)

	-- Victoire de la Vague 1 via tickPlot (spawnQueue vide et zombies vide)
	table.clear(st.spawnQueue)
	table.clear(st.zombies)
	CombatSimulation.tickPlot(st, 0.016)
	local readyAfterW1 = (st.waveActive == false) and (st.waveReadyForNextBonus == true)

	-- Lancement manuel Vague 2 avec grantNextWaveBonus = true -> 1.10 et consommé
	CombatSimulation.startNextWaveForState(st, prof, true)
	local multWave2 = st.waveGoldBonusMult
	local consumedFlag = (st.waveReadyForNextBonus == false)
	local hasBonus110 = (type(multWave2) == "number") and math.abs((multWave2 :: number) - 1.10) < 0.0001

	-- Tentative de cumul immédiat (même en forçant waveActive = false sans repasser par victoire)
	CombatSimulation.startNextWaveForState(st, prof, true)
	local noStackWhileActive = (type(st.waveGoldBonusMult) == "number")
		and math.abs((st.waveGoldBonusMult :: number) - 1.10) < 0.0001
	st.waveActive = false
	CombatSimulation.startNextWaveForState(st, prof, true)
	local noStackAfterConsume = (st.waveGoldBonusMult or 1.0) <= 1.10
		and math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001

	-- Réactive proprement le bonus 1.10 pour vérifier collectOrb + clearBonus fin de vague
	st.waveReadyForNextBonus = true
	st.waveActive = false
	CombatSimulation.startNextWaveForState(st, prof, true)

	local orbPartBonus = envCtx.Instance.new("Part")
	table.insert(st.orbs, {
		localX = 0,
		localZ = 0,
		value = 100,
		lifeTimer = 10,
		part = orbPartBonus,
	})
	prof.cash = 0
	local orbBonusAmt = CombatSimulation.collectOrb(st, 1, true)
	local orbBonusOk = (orbBonusAmt == 110) and (prof.cash == 110)

	-- Fin de Vague avec clearBonus = 100 -> doit créditer +110, émettre WaveCleared(bonus=110), reset mult=1.0 et ready=true
	table.clear(st.spawnQueue)
	table.clear(st.zombies)
	table.clear(h.firedVisualFX)
	st.clearBonus = 100
	prof.cash = 0
	CombatSimulation.tickPlot(st, 0.016)
	local clearCashOk = (prof.cash == 110)
	local fxBonusVal: any = nil
	for _, fx in ipairs(h.firedVisualFX) do
		if fx.kind == "WaveCleared" and type(fx.payload) == "table" then
			fxBonusVal = fx.payload.bonus
		end
	end
	local fxBonusOk = (fxBonusVal == 110)
	local resetMultAfterClear = math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001
	local readyAgainAfterClear = (st.waveReadyForNextBonus == true)

	h.cleanup()
	local ok = initialReadyFalse
		and noBonusOnWave1
		and orbNormalOk
		and readyAfterW1
		and hasBonus110
		and consumedFlag
		and noStackWhileActive
		and noStackAfterConsume
		and orbBonusOk
		and clearCashOk
		and fxBonusOk
		and resetMultAfterClear
		and readyAgainAfterClear
	record(
		"T4: Bonus +10% non cumulable, collectOrb & clearBonus fin de vague",
		ok,
		string.format(
			"init=%s w1NoB=%s orb100=%s readyW1=%s mult110=%s noStack=(%s,%s) orb110=%s clr110=%s fx=%s rst=%s",
			tostring(initialReadyFalse),
			tostring(noBonusOnWave1),
			tostring(orbNormalAmt),
			tostring(readyAfterW1),
			tostring(multWave2),
			tostring(noStackWhileActive),
			tostring(noStackAfterConsume),
			tostring(orbBonusAmt),
			tostring(prof.cash),
			tostring(fxBonusVal),
			tostring(resetMultAfterClear and readyAgainAfterClear)
		)
	)
end

-- T5 : Reset du bonus +10 % sur gameOver
do
	local h = createIsolatedHarness()
	local st = h.state
	st.wave = 2
	st.waveActive = true
	st.houseHp = 1
	st.waveReadyForNextBonus = true
	st.waveGoldBonusMult = 1.10

	local zModel = envCtx.Instance.new("Model")
	table.insert(st.zombies, {
		id = "z-breach",
		typeId = "ZombieBasique",
		row = 2,
		localX = -40,
		localZ = 0,
		yOffset = 1,
		speed = 3,
		hp = 100,
		maxHp = 100,
		biteDamage = 10,
		attackInterval = 1,
		attackTimer = 0,
		reward = 10,
		tankMultiplier = 1,
		regenRate = 0,
		fireResist = 0,
		brainrotResist = 0,
		immuneBurn = false,
		immuneSlow = false,
		armorMultiplier = 1,
		canJumpTank = false,
		hasJumped = false,
		shieldHp = 0,
		maxShieldHp = 0,
		summonThreshold = 0,
		summonCount = 0,
		hasSummoned = false,
		isTreasure = false,
		glitchInterval = 0,
		glitchTimer = 0,
		glitchJump = 0,
		isMini = false,
		bossShockwaveTimer = 0,
		burnTimer = 0,
		burnDps = 0,
		burnAccum = 0,
		slowTimer = 0,
		slowFactor = 1,
		mutations = {},
		model = zModel,
	})

	CombatSimulation.tickPlot(st, 0.1)
	local goOk = (st.gameOver == true)
		and (st.waveActive == false)
		and (st.waveReadyForNextBonus == false)
		and math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001
	h.cleanup()
	record(
		"T5: Reset waveReadyForNextBonus & waveGoldBonusMult sur gameOver",
		goOk,
		string.format(
			"gameOver=%s, ready=%s, mult=%s",
			tostring(st.gameOver),
			tostring(st.waveReadyForNextBonus),
			tostring(st.waveGoldBonusMult)
		)
	)
end

-- T6 : CombatRemoteHandlers (StartWave anti double-clic, SetMenuOpen gel autoWave, RestartPlot préserve isClientMenuOpen)
do
	local canRunRemoteHandlers = isLune or (#savedRemoteConnections == 0)
	if not canRunRemoteHandlers then
		record(
			"T6: CombatRemoteHandlers (StartWave / SetMenuOpen / RestartPlot)",
			true,
			"Ignoré en Studio Play actif pour ne pas débrancher GardenServer (vérifié en Lune CLI)"
		)
	else
		local h = createIsolatedHarness()
		local st = h.state
		local prof = h.profile

		CombatRemoteHandlers.BindAll({
			ClearPlotRuntime = h.clearPlotRuntime,
		})

		-- 6a : Simule fin de Vague 1 puis double-clic rapide sur StartWave
		st.wave = 1
		st.waveActive = false
		st.gameOver = false
		st.waveReadyForNextBonus = true
		st.waveGoldBonusMult = 1.0

		h.remotes.StartWave:FireServer(h.player)
		h.remotes.StartWave:FireServer(h.player)
		local afterDoubleStartOk = (st.wave == 2)
			and (st.waveActive == true)
			and (st.waveReadyForNextBonus == false)
			and (type(st.waveGoldBonusMult) == "number")
			and math.abs((st.waveGoldBonusMult :: number) - 1.10) < 0.0001

		-- 6b : SetMenuOpen(true) gèle autoWaveCountdown et ignore les non-booléens
		st.waveActive = false
		st.gameOver = false
		prof.autoWaveEnabled = true
		prof.bestWave = 3
		st.autoWaveCountdown = 2.0
		st.waveReadyForNextBonus = true

		h.remotes.SetMenuOpen:FireServer(h.player, true)
		local menuOpened = (st.isClientMenuOpen == true)
		h.remotes.SetMenuOpen:FireServer(h.player, "invalid_string")
		local invalidIgnored = (st.isClientMenuOpen == true)

		CombatSimulation.tickPlot(st, 5.0)
		local frozenCountdown = (st.autoWaveCountdown == 2.0)
			and (st.waveActive == false)
			and (prof.autoWaveEnabled == true)

		-- Fermeture du menu -> autoWaveCountdown reprend et lance SANS bonus +10 %
		h.remotes.SetMenuOpen:FireServer(h.player, false)
		local menuClosed = (st.isClientMenuOpen == false)
		CombatSimulation.tickPlot(st, 2.5)
		local resumedNoBonus = (st.waveActive == true)
			and (st.wave == 3)
			and math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001

		-- 6c : RestartPlot ("RetryWave" puis "ResetRun") reset le bonus mais préserve isClientMenuOpen
		h.remotes.SetMenuOpen:FireServer(h.player, true)
		st.gameOver = true
		st.houseHp = 0
		st.waveActive = false
		st.waveReadyForNextBonus = true
		st.waveGoldBonusMult = 1.10
		h.remotes.RestartPlot:FireServer(h.player, "RetryWave")
		local retryResetOk = (st.gameOver == false)
			and (st.waveReadyForNextBonus == false)
			and math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001
			and (st.isClientMenuOpen == true)

		st.gameOver = true
		st.houseHp = 0
		st.waveReadyForNextBonus = true
		st.waveGoldBonusMult = 1.10
		h.remotes.RestartPlot:FireServer(h.player, "ResetRun")
		local fullResetOk = (st.gameOver == false)
			and (st.wave == 0)
			and (st.waveReadyForNextBonus == false)
			and math.abs((st.waveGoldBonusMult or 1.0) - 1.0) < 0.0001
			and (st.isClientMenuOpen == true)

		h.cleanup()
		local ok = afterDoubleStartOk
			and menuOpened
			and invalidIgnored
			and frozenCountdown
			and menuClosed
			and resumedNoBonus
			and retryResetOk
			and fullResetOk
		record(
			"T6: CombatRemoteHandlers (StartWave / SetMenuOpen / RestartPlot)",
			ok,
			string.format(
				"dblStart=%s open=%s badIgn=%s frozen=%s resumeNoB=%s retry=%s resetRun=%s",
				tostring(afterDoubleStartOk),
				tostring(menuOpened),
				tostring(invalidIgnored),
				tostring(frozenCountdown),
				tostring(resumedNoBonus),
				tostring(retryResetOk),
				tostring(fullResetOk)
			)
		)
	end
end

-- T7 : Régression Rebirth -> Vague 0 / Vague 1 ne doit jamais hériter du bonus +10 % d'avant Rebirth
do
	local CombatEngineMod = envCtx.requireMod(envCtx.ServerModules:WaitForChild("CombatEngine"))
	local h = createIsolatedHarness()
	local st = h.state
	local prof = h.profile

	-- Simule la fin de la Vague 5 avant Rebirth (arme waveReadyForNextBonus = true)
	st.wave = 5
	st.waveActive = false
	st.gameOver = false
	st.waveReadyForNextBonus = true

	-- Exécute le vrai ResetPlotForRebirth (remise à vague 0)
	CombatEngineMod.ResetPlotForRebirth(st.plotId)
	local waveAfterRebirth = st.wave

	-- Relance Vague 1 post-Rebirth comme le fait CombatRemoteHandlers.StartWave
	CombatSimulation.startNextWaveForState(st, prof, st.waveReadyForNextBonus == true)
	local multPostRebirthWave1 = st.waveGoldBonusMult or 1.0
	local noBonusAfterRebirth = (waveAfterRebirth == 0)
		and math.abs(multPostRebirthWave1 - 1.0) < 0.0001
		and (st.waveReadyForNextBonus ~= true)

	h.cleanup()
	record(
		"T7: Rebirth ResetPlotForRebirth ne laisse jamais de bonus +10% sur Vague 1",
		noBonusAfterRebirth,
		string.format(
			"waveAfterRebirth=%s, postRebirthW1Mult=%s, ready=%s",
			tostring(waveAfterRebirth),
			tostring(multPostRebirthWave1),
			tostring(st.waveReadyForNextBonus)
		)
	)
end

-- T8 : Régression SetMenuOpen (bascule MenuDrawer -> QuestsPanel et GameOver -> Labo dans la même frame)
if isLune then
	local reqAny: any = require
	local taskLib = reqAny("@lune/task")
	local UIThemeAssets = envCtx.requireMod(envCtx.Shared:WaitForChild("UIThemeAssets"))
	local GeneticsSystem = envCtx.requireMod(envCtx.Shared:WaitForChild("GeneticsSystem"))
	local UIHelpers = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UIHelpers"))
	local UISkinHelper = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UISkinHelper"))
	local HudLayoutController = envCtx.requireMod(envCtx.ClientModules:WaitForChild("HudLayoutController"))
	local GameOverUI = envCtx.requireMod(envCtx.ClientModules:WaitForChild("GameOverUI"))

	local h = createIsolatedHarness()
	local st = h.state
	local prof = h.profile
	envCtx.SetSimClock(500.0)

	local lastMenuOpenAt = 0
	h.setRateLimitAllowed(true)
	S.ctx.CheckRateLimit = function(_plr: any, action: string): boolean
		if action == "SetMenuOpen" then
			local now = os.clock()
			if (now - lastMenuOpenAt) < 0.05 then
				return false
			end
			lastMenuOpenAt = now
		end
		return true
	end

	local remotesFolder = envCtx.ReplicatedStorage:FindFirstChild("Remotes")
	if not remotesFolder then
		remotesFolder = envCtx.Instance.new("Folder")
		remotesFolder.Name = "Remotes"
		remotesFolder.Parent = envCtx.ReplicatedStorage
	end
	h.remotes.SetMenuOpen.Name = "SetMenuOpen"
	h.remotes.SetMenuOpen.Parent = remotesFolder
	h.remotes.RestartPlot.Name = "RestartPlot"
	h.remotes.RestartPlot.Parent = remotesFolder
	h.remotes.SetMenuOpen.FireServer = function(self: any, ...: any)
		self.OnServerEvent:Fire(h.player, ...)
	end
	h.remotes.RestartPlot.FireServer = function(self: any, ...: any)
		self.OnServerEvent:Fire(h.player, ...)
	end

	CombatRemoteHandlers.BindAll({
		ClearPlotRuntime = h.clearPlotRuntime,
	})

	local ScreenGui = envCtx.Instance.new("ScreenGui")
	ScreenGui.Name = "BrainrotGardenHUD"
	ScreenGui.Parent = envCtx.PlayerGui
	ScreenGui.AbsoluteSize = envCtx.Vector2.new(1920, 1080)

	local machinePanel = envCtx.Instance.new("Frame")
	machinePanel.Name = "MachinePanel"
	machinePanel.Visible = false
	machinePanel.Parent = ScreenGui
	local questsPanel = envCtx.Instance.new("Frame")
	questsPanel.Name = "QuestsPanel"
	questsPanel.Visible = false
	questsPanel.Parent = ScreenGui

	local clientState: any = {
		plotId = st.plotId,
		cash = 100,
		organParts = 2,
		houseHp = 5,
		maxHouseHp = 5,
		wave = 3,
		waveActive = false,
		gameOver = false,
		canClaimNextWaveBonus = true,
		unlockedPlants = { "TournesolSkibidi", "PistoSigma" },
		customSeeds = {},
		tools = {},
		inventory = { fertilizer = 0 },
		bestWave = 5,
		autoWaveEnabled = true,
	}

	local gameOverCtrl: any = nil
	local function isModalOpen(): boolean
		return machinePanel.Visible or questsPanel.Visible or (gameOverCtrl ~= nil and gameOverCtrl.IsOpen())
	end

	local hudCtrl = HudLayoutController.Init({
		ScreenGui = ScreenGui,
		GameConfig = GameConfig,
		GeneticsSystem = GeneticsSystem,
		UIHelpers = UIHelpers,
		UISkinHelper = UISkinHelper,
		UIThemeAssets = UIThemeAssets,
		GetState = function()
			return clientState
		end,
		IsAnyModalOpen = isModalOpen,
		IsTutorialActive = function()
			return false
		end,
		Callbacks = {
			OnToggleMachine = function()
				machinePanel.Visible = not machinePanel.Visible
			end,
			OnToggleShop = function() end,
			OnToggleRetention = function() end,
			OnToggleQuests = function()
				questsPanel.Visible = true
				machinePanel.Visible = false
			end,
			OnToggleCodex = function() end,
			OnToggleLeaderboard = function() end,
			OnTeleportStealArena = function() end,
			OnTeleportWeeds = function() end,
			OnTeleportGarden = function() end,
			OnStartOrRestartWave = function() end,
			OnToggleAutoWave = function() end,
			OnSelectionChanged = function() end,
		},
	})

	gameOverCtrl = GameOverUI.Init({
		ScreenGui = ScreenGui,
		GameConfig = GameConfig,
		UIHelpers = UIHelpers,
		UISkinHelper = UISkinHelper,
		UIThemeAssets = UIThemeAssets,
		Remotes = h.remotes,
		GetState = function()
			return clientState
		end,
		OpenMachinePanel = function()
			machinePanel.Visible = true
		end,
	})

	taskLib.wait(0.05)
	envCtx.AdvanceSimClock(0.2)
	st.wave = 3
	st.waveActive = false
	st.gameOver = false
	prof.autoWaveEnabled = true
	prof.bestWave = 5
	st.autoWaveCountdown = 1.5

	hudCtrl.MenuButton.MouseButton1Click:Fire()
	taskLib.wait(0.08)
	envCtx.AdvanceSimClock(0.5)
	local questsBtn = hudCtrl.MenuDrawer:FindFirstChild("QuestsButton", true)
	questsBtn.MouseButton1Click:Fire()
	taskLib.wait(0.08)
	envCtx.AdvanceSimClock(0.1)
	local srvOpenDuringQuests = st.isClientMenuOpen
	CombatSimulation.tickPlot(st, 2.0)
	local autoStartedInQuests = st.waveActive

	questsPanel.Visible = false
	taskLib.wait(0.08)
	envCtx.AdvanceSimClock(0.5)
	st.gameOver = true
	st.houseHp = 0
	clientState.gameOver = true
	clientState.houseHp = 0
	gameOverCtrl.Show({ wave = 3, killerName = "ZombieBasique" })
	taskLib.wait(0.08)
	envCtx.AdvanceSimClock(0.5)
	local labBtn = gameOverCtrl.Panel:FindFirstChild("GoToLabButton", true)
	labBtn.Activated:Fire()
	taskLib.wait(0.08)
	envCtx.AdvanceSimClock(0.1)
	local srvOpenAfterGoLab = st.isClientMenuOpen

	hudCtrl.Destroy()
	ScreenGui:Destroy()
	remotesFolder:Destroy()
	envCtx.SetSimClock(nil)
	h.cleanup()

	local ok = (srvOpenDuringQuests == true) and (autoStartedInQuests == false) and (srvOpenAfterGoLab == true)
	record(
		"T8: SetMenuOpen reste synchronisé lors d'une bascule MenuDrawer->Quests & GameOver->Labo",
		ok,
		string.format(
			"srvQuests=%s, autoStarted=%s, srvGoLab=%s",
			tostring(srvOpenDuringQuests),
			tostring(autoStartedInQuests),
			tostring(srvOpenAfterGoLab)
		)
	)
else
	record("T8: SetMenuOpen bascule même frame", true, "Ignoré hors Lune CLI (couvert en Lune)")
end

-- T9 : Régression UI Mobile 800×360 (705×280) — WaveBanner / Toast ne chevauchent pas HotbarFilterBar avec BossBar
if isLune then
	local UIThemeAssets = envCtx.requireMod(envCtx.Shared:WaitForChild("UIThemeAssets"))
	local GeneticsSystem = envCtx.requireMod(envCtx.Shared:WaitForChild("GeneticsSystem"))
	local UIHelpers = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UIHelpers"))
	local UISkinHelper = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UISkinHelper"))
	local HudLayoutController = envCtx.requireMod(envCtx.ClientModules:WaitForChild("HudLayoutController"))
	local BossUI = envCtx.requireMod(envCtx.ClientModules:WaitForChild("BossUI"))
	local VisualFXController = envCtx.requireMod(envCtx.ClientModules:WaitForChild("VisualFXController"))

	envCtx.Workspace.CurrentCamera.ViewportSize = envCtx.Vector2.new(800, 360)
	local ScreenGui = envCtx.Instance.new("ScreenGui")
	ScreenGui.Name = "BrainrotGardenHUD"
	ScreenGui.Parent = envCtx.PlayerGui
	ScreenGui.AbsoluteSize = envCtx.Vector2.new(705, 280)

	local clientState: any = {
		plotId = 1,
		cash = 100,
		organParts = 2,
		houseHp = 5,
		maxHouseHp = 5,
		wave = 5,
		waveActive = true,
		gameOver = false,
		canClaimNextWaveBonus = false,
		unlockedPlants = { "TournesolSkibidi", "PistoSigma", "NoixGigaChad" },
		customSeeds = {},
		tools = {},
		inventory = { fertilizer = 0 },
	}

	local hudCtrl = HudLayoutController.Init({
		ScreenGui = ScreenGui,
		GameConfig = GameConfig,
		GeneticsSystem = GeneticsSystem,
		UIHelpers = UIHelpers,
		UISkinHelper = UISkinHelper,
		UIThemeAssets = UIThemeAssets,
		GetState = function()
			return clientState
		end,
		IsAnyModalOpen = function()
			return false
		end,
		IsTutorialActive = function()
			return false
		end,
		Callbacks = {
			OnToggleMachine = function() end,
			OnToggleShop = function() end,
			OnToggleRetention = function() end,
			OnToggleQuests = function() end,
			OnToggleCodex = function() end,
			OnToggleLeaderboard = function() end,
			OnTeleportStealArena = function() end,
			OnTeleportWeeds = function() end,
			OnTeleportGarden = function() end,
			OnStartOrRestartWave = function() end,
			OnToggleAutoWave = function() end,
			OnSelectionChanged = function() end,
		},
	})
	local vfxCtrl = VisualFXController.Init({
		LocalPlayer = envCtx.LocalPlayer,
		ScreenGui = ScreenGui,
		HpBadge = hudCtrl.HpBadge,
		UIHelpers = UIHelpers,
		Remotes = {},
		GetState = function()
			return clientState
		end,
	})
	local bossCtrl = BossUI.Init({
		ScreenGui = ScreenGui,
		UIHelpers = UIHelpers,
		GameConfig = GameConfig,
		Remotes = {},
	})

	hudCtrl.RebuildHotbarIfNeeded(clientState, true)
	hudCtrl.RefreshTopBar(clientState)
	bossCtrl.UpdateBossBar({ active = true, name = "Boss", hp = 500, maxHp = 1000 })
	vfxCtrl.ShowBanner("VAGUE 5 • BOSS", "Titan du Chantier", envCtx.Color3.fromRGB(255, 100, 100))

	local filterBar = ScreenGui:FindFirstChild("HotbarFilterBar")
	local filterScale = if filterBar and filterBar:FindFirstChild("ResponsiveScale")
		then filterBar:FindFirstChild("ResponsiveScale").Scale
		else 1
	local filterY2 = 280 + filterBar.Position.Y.Offset
	local filterY1 = filterY2 - (filterBar.Size.Y.Offset * filterScale)

	local bannerFrame = ScreenGui:FindFirstChild("BannerFrame")
	local waveBanner = if bannerFrame then bannerFrame:FindFirstChild("WaveBanner") else nil
	local bannerOverlapsFilter = false
	local bannerInfo = "fallbackToast"
	if waveBanner and waveBanner.Visible then
		local bScale = if waveBanner:FindFirstChild("ResponsiveScale")
			then waveBanner:FindFirstChild("ResponsiveScale").Scale
			else 1
		local bY1 = waveBanner.Position.Y.Offset
		local bY2 = bY1 + (waveBanner.Size.Y.Offset * bScale)
		bannerInfo = string.format("%.1f..%.1f", bY1, bY2)
		bannerOverlapsFilter = (bY1 < filterY2 and bY2 > filterY1)
	end

	hudCtrl.Destroy()
	bossCtrl.BossBarFrame:Destroy()
	vfxCtrl.Destroy()
	ScreenGui:Destroy()
	envCtx.Workspace.CurrentCamera.ViewportSize = envCtx.Vector2.new(1920, 1080)

	record(
		"T9: Mobile 800x360 (705x280) BossBar + WaveBanner ne chevauche pas HotbarFilterBar",
		not bannerOverlapsFilter,
		string.format(
			"bannerY=%s, filterY=%.1f..%.1f, overlap=%s",
			bannerInfo,
			filterY1,
			filterY2,
			tostring(bannerOverlapsFilter)
		)
	)
else
	record(
		"T9: Mobile 800x360 BossBar + WaveBanner vs HotbarFilterBar",
		true,
		"Ignoré hors Lune CLI (couvert en Lune)"
	)
end

-- T10 : Régression HUD Mobile 800×360 & Desktop 1920×1080 (Météo vs JuiceBoostBtn, cible tactile >= 44 px, TopBar vs WaveBadge)
if isLune then
	local UIThemeAssets = envCtx.requireMod(envCtx.Shared:WaitForChild("UIThemeAssets"))
	local GeneticsSystem = envCtx.requireMod(envCtx.Shared:WaitForChild("GeneticsSystem"))
	local UIHelpers = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UIHelpers"))
	local UISkinHelper = envCtx.requireMod(envCtx.ClientModules:WaitForChild("UISkinHelper"))
	local HudLayoutController = envCtx.requireMod(envCtx.ClientModules:WaitForChild("HudLayoutController"))
	local WavePreviewUI = envCtx.requireMod(envCtx.ClientModules:WaitForChild("WavePreviewUI"))
	local WeatherVisuals = envCtx.requireMod(envCtx.ClientModules:WaitForChild("WeatherVisuals"))

	local gameWorld = envCtx.Workspace:FindFirstChild("GameWorld") or envCtx.Instance.new("Folder", envCtx.Workspace)
	gameWorld.Name = "GameWorld"
	local plotsFolder = gameWorld:FindFirstChild("Plots") or envCtx.Instance.new("Folder", gameWorld)
	plotsFolder.Name = "Plots"
	local plot1 = envCtx.Instance.new("Model", plotsFolder)
	plot1.Name = "Plot_1"
	plot1:SetAttribute("PlotId", 1)
	local originPart = envCtx.Instance.new("Part", plot1)
	originPart.Name = "OriginPart"
	originPart.CFrame = envCtx.CFrame.new(0, 0, 0)

	local charModel = envCtx.Instance.new("Model", envCtx.Workspace)
	charModel.Name = "LocalPlayer"
	local hrp = envCtx.Instance.new("Part", charModel)
	hrp.Name = "HumanoidRootPart"
	hrp.Position = envCtx.Vector3.new(0, 3, 0)
	envCtx.LocalPlayer.Character = charModel

	local firstGlobalId = next(GameConfig.GLOBAL_WEATHERS or {}) or "SoleilAero"
	local firstLocalId = next(GameConfig.LOCAL_WEATHERS or {}) or "Overdrive"
	local nowT = envCtx.Workspace:GetServerTimeNow()
	envCtx.Workspace:SetAttribute("GlobalWeatherId", firstGlobalId)
	envCtx.Workspace:SetAttribute("GlobalWeatherEndsAt", nowT + 125)
	plot1:SetAttribute("LocalWeatherId", firstLocalId)
	plot1:SetAttribute("LocalWeatherEndsAt", nowT + 85)

	envCtx.Workspace.CurrentCamera.ViewportSize = envCtx.Vector2.new(800, 360)
	local ScreenGui = envCtx.Instance.new("ScreenGui")
	ScreenGui.Name = "BrainrotGardenHUD"
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.Parent = envCtx.PlayerGui
	ScreenGui.AbsoluteSize = envCtx.Vector2.new(800, 360)

	local clientState: any = {
		plotId = 1,
		cash = 250,
		organParts = 1,
		houseHp = 5,
		maxHouseHp = 5,
		wave = 5,
		waveActive = false,
		gameOver = false,
		canClaimNextWaveBonus = true,
		juiceGauge = 50,
		juiceMax = 100,
		freeMovesRemaining = 1,
		unlockedPlants = { "TournesolSkibidi", "PistoSigma", "NoixGigaChad" },
		customSeeds = {},
		tools = {},
		inventory = { fertilizer = 0 },
		nextWavePreview = {
			wave = 6,
			totalZombies = 9,
			clearBonus = 180,
			isBossWave = true,
			composition = { { id = "ZombieBoss", count = 1 }, { id = "ZombieBlinde", count = 8 } },
			mutations = { "Blinde", "Rapide" },
			counterTip = "PistoSigma",
		},
	}

	local hudCtrl = HudLayoutController.Init({
		LocalPlayer = envCtx.LocalPlayer,
		ScreenGui = ScreenGui,
		GameConfig = GameConfig,
		GeneticsSystem = GeneticsSystem,
		UIHelpers = UIHelpers,
		UISkinHelper = UISkinHelper,
		UIThemeAssets = UIThemeAssets,
		GetState = function()
			return clientState
		end,
		IsAnyModalOpen = function()
			return false
		end,
		Callbacks = {
			OnToggleMachine = function() end,
			OnToggleShop = function() end,
			OnToggleRetention = function() end,
			OnToggleQuests = function() end,
			OnToggleCodex = function() end,
			OnToggleLeaderboard = function() end,
			OnTeleportStealArena = function() end,
			OnTeleportWeeds = function() end,
			OnTeleportGarden = function() end,
			OnStartOrRestartWave = function() end,
			OnToggleAutoWave = function() end,
			OnSelectionChanged = function() end,
		},
	})
	local wpCtrl = WavePreviewUI.Init({
		ScreenGui = ScreenGui,
		GameConfig = GameConfig,
		UIHelpers = UIHelpers,
		UISkinHelper = UISkinHelper,
		UIThemeAssets = UIThemeAssets,
		GetState = function()
			return clientState
		end,
		IsAnyModalOpen = function()
			return false
		end,
		IsMenuDrawerOpen = hudCtrl.IsMenuDrawerOpen,
		OnMenuDrawerToggled = hudCtrl.OnMenuDrawerToggled,
	})
	local weatherCtrl = WeatherVisuals.Init({
		LocalPlayer = envCtx.LocalPlayer,
		ScreenGui = ScreenGui,
		UIHelpers = UIHelpers,
		GameConfig = GameConfig,
		IsAnyModalOpen = function()
			return false
		end,
	})

	hudCtrl.RefreshTopBar(clientState)
	hudCtrl.RebuildHotbarIfNeeded(clientState, true)
	wpCtrl.Refresh()
	weatherCtrl.Refresh()

	-- Vérification style flottant transparent Pet Simulator 99 (Mobile `800×360` & PC `1920×1080`) :
	-- 1) TopBar transparente centrée tout en haut (horizontal, Temps/Vague + Argent uniquement ; Organes masqués ; Vies masquées à plein PV)
	-- 2) MiniCompass transparent en haut à droite (`AnchorPoint == (1, 0)`, `Position.Y.Offset <= 14`)
	-- 3) LeftNavColumn horizontale milieu-gauche, boutons transparents (`MachineButton.BackgroundTransparency == 1`)
	-- 4) MenuButton transparent collé à gauche de HotbarWrapper, HotbarDock transparent, MenuDrawer vers le haut
	-- 5) RightHudStack en bas à droite avec exclusivité stricte (NextWave XOR StartWave XOR JuiceBoost, >= 44 px)
	-- 6) WeatherHudContainer indicateur unique transparent sous MiniCompass en haut à droite (`Position.Y.Offset >= 34`)
	local rightStack = ScreenGui:FindFirstChild("RightHudStack")
	local weatherCont = weatherCtrl.WeatherHudContainer
	local juiceBtn = hudCtrl.JuiceBoostBtn
	local nextWaveBtn = hudCtrl.NextWaveButton
	local startWaveBtn = hudCtrl.StartWaveButton
	local miniCompass = hudCtrl.MiniCompass
	local topBar = hudCtrl.TopBar
	local topContent = topBar:FindFirstChild("Content")
	local topLayout = if topContent then topContent:FindFirstChildOfClass("UIListLayout") else nil
	local waveTimeStat = if topContent then topContent:FindFirstChild("WaveTimeStat") else nil
	local cashBadge = if topContent then topContent:FindFirstChild("CashBadge") else nil
	local organBadge = if topContent then topContent:FindFirstChild("OrganPartsBadge") else nil
	local hpBadge = hudCtrl.HpBadge
	local leftNav = ScreenGui:FindFirstChild("LeftNavColumn")
	local leftLayout = if leftNav then leftNav:FindFirstChildOfClass("UIListLayout") else nil
	local hotbarWrapper = ScreenGui:FindFirstChild("HotbarWrapper")
	local hotbarDock = if hotbarWrapper then hotbarWrapper:FindFirstChild("HotbarDock") else nil
	local menuBtn = hudCtrl.MenuButton
	local menuDrawer = hudCtrl.MenuDrawer

	local previewHiddenByDefault = (wpCtrl.Card.Visible == false)
	local topBarSketchOk = (topBar.BackgroundTransparency == 1)
		and (topBar.AnchorPoint.X == 0.5)
		and (topBar.Position.Y.Offset <= 12)
		and (topLayout ~= nil and (topLayout.FillDirection == "Horizontal" or string.find(
			tostring(topLayout.FillDirection),
			"Horizontal"
		) ~= nil))
		and (waveTimeStat ~= nil and waveTimeStat.Visible == true)
		and (cashBadge ~= nil and cashBadge.Visible == true)
		and (organBadge ~= nil and organBadge.Visible == false)
		and (hpBadge.Visible == false)
	local compassTopRightFloating = (miniCompass.BackgroundTransparency == 1)
		and (miniCompass.AnchorPoint.X == 1)
		and (miniCompass.AnchorPoint.Y == 0)
		and (miniCompass.Position.Y.Offset <= 14)
	local leftNavHorizontalOk = (leftNav ~= nil)
		and (leftNav.AnchorPoint.X == 0)
		and (leftNav.AnchorPoint.Y == 0.5)
		and (hudCtrl.MachineButton.BackgroundTransparency == 1)
		and (
			leftLayout ~= nil
			and (
				leftLayout.FillDirection == "Horizontal"
				or string.find(tostring(leftLayout.FillDirection), "Horizontal") ~= nil
			)
		)
	local menuBesideHotbarOk = (menuBtn.BackgroundTransparency == 1)
		and (hotbarDock ~= nil and hotbarDock.BackgroundTransparency == 1)
		and (menuBtn.AnchorPoint.X == 1)
		and (menuBtn.AnchorPoint.Y == 1)
		and (menuBtn.Position.X.Scale == 0.5)
		and (menuBtn.Position.X.Offset < 0)
		and (menuDrawer.AnchorPoint.Y == 1)
	local rightBottomOk = (rightStack ~= nil) and (rightStack.AnchorPoint.X == 1) and (rightStack.AnchorPoint.Y == 1)
	local weatherTopRightSingle = (weatherCont.Parent == ScreenGui)
		and (weatherCont.AnchorPoint.X == 1)
		and (weatherCont.AnchorPoint.Y == 0)
		and (weatherCont.Position.Y.Offset >= 34)
		and (weatherCtrl.LocalWeatherBadge.Visible == true)
		and (weatherCtrl.LocalWeatherBadge.BackgroundTransparency == 1)
		and (weatherCtrl.GlobalWeatherBadge.Visible == false)

	local function countVisibleRightActions(): number
		local count = 0
		if startWaveBtn.Visible then
			count += 1
		end
		if nextWaveBtn.Visible then
			count += 1
		end
		if juiceBtn.Visible then
			count += 1
		end
		return count
	end

	-- État A : fin de vague avec bonus +10 % -> UNIQUEMENT NextWaveButton (>= 44 px)
	local interWaveOnlyNextOk = (countVisibleRightActions() == 1)
		and (nextWaveBtn.Visible == true)
		and (startWaveBtn.Visible == false)
		and (juiceBtn.Visible == false)
		and (nextWaveBtn.Parent == rightStack)
		and (nextWaveBtn.Size.Y.Offset >= 44)

	-- État B : vague active -> UNIQUEMENT JuiceBoostBtn (>= 44 px)
	clientState.waveActive = true
	clientState.canClaimNextWaveBonus = false
	hudCtrl.RefreshTopBar(clientState)
	local inWaveOnlyJuiceOk = (countVisibleRightActions() == 1)
		and (juiceBtn.Visible == true)
		and (startWaveBtn.Visible == false)
		and (nextWaveBtn.Visible == false)
		and (juiceBtn.Parent == rightStack)
		and (juiceBtn.Size.Y.Offset >= 44)

	-- État C : début de partie (vague 0) -> UNIQUEMENT StartWaveButton (>= 44 px)
	clientState.wave = 0
	clientState.waveActive = false
	clientState.canClaimNextWaveBonus = false
	hudCtrl.RefreshTopBar(clientState)
	local preWaveOnlyStartOk = (countVisibleRightActions() == 1)
		and (startWaveBtn.Visible == true)
		and (nextWaveBtn.Visible == false)
		and (juiceBtn.Visible == false)
		and (startWaveBtn.Parent == rightStack)
		and (startWaveBtn.Size.Y.Offset >= 44)

	-- État D : clic Aperçu Vague via Menu -> WavePreviewCard s'ouvre sur demande puis se referme
	local openOnDemandOk = false
	if type(wpCtrl.Open) == "function" and type(wpCtrl.Close) == "function" then
		wpCtrl.Open()
		local opened = (wpCtrl.Card.Visible == true) and (wpCtrl.IsOpen() == true)
		wpCtrl.Close()
		local closed = (wpCtrl.Card.Visible == false) and (wpCtrl.IsOpen() == false)
		openOnDemandOk = opened and closed
	end

	-- Helpers R1 : alignement exact des 3 tuiles LeftNavColumn (Labo, Shop, Bonus) + LaboProgressTrack
	local function isVec2Eq(v: any, x: number, y: number): boolean
		return v ~= nil and v.X == x and v.Y == y
	end

	local function isUDim2Eq(u: any, xs: number, xo: number, ys: number, yo: number): boolean
		return u ~= nil
			and u.X ~= nil
			and u.Y ~= nil
			and u.X.Scale == xs
			and u.X.Offset == xo
			and u.Y.Scale == ys
			and u.Y.Offset == yo
	end

	local machineBtn = hudCtrl.MachineButton
	local shopBtn = if leftNav then leftNav:FindFirstChild("ShopButton") else nil
	local retentionBtn = if leftNav then leftNav:FindFirstChild("RetentionButton") else nil
	local laboTrack = if machineBtn then machineBtn:FindFirstChild("LaboProgressTrack") else nil
	local laboFill = if laboTrack then laboTrack:FindFirstChild("LaboProgressFill") else nil

	local function verifyLeftNavR1(isCompactViewport: boolean, expectAffordGraft: boolean): (boolean, string)
		local expectedIconSize = if isCompactViewport then 40 else 44
		local expectedLabelText = if expectAffordGraft then "Labo Prêt" else "Labo"
		local clipsOk = (leftNav ~= nil and leftNav.ClipsDescendants == false)
			and (machineBtn ~= nil and machineBtn.ClipsDescendants == false)

		local buttonsOk = true
		local badBtnDetail = ""
		for _, spec in ipairs({
			{ name = "MachineButton", btn = machineBtn },
			{ name = "ShopButton", btn = shopBtn },
			{ name = "RetentionButton", btn = retentionBtn },
		}) do
			local btn = spec.btn
			local icon = if btn then btn:FindFirstChild("ActionIcon") else nil
			local lbl = if btn then btn:FindFirstChild("ActionLabel") else nil
			local iconOk = icon ~= nil
				and isUDim2Eq(icon.Size, 0, expectedIconSize, 0, expectedIconSize)
				and isUDim2Eq(icon.Position, 0.5, 0, 0, 4)
			local lblOk = lbl ~= nil and isUDim2Eq(lbl.Position, 0.5, 0, 1, -3) and isUDim2Eq(lbl.Size, 1, 10, 0, 17)
			if spec.name == "MachineButton" and (lbl == nil or lbl.Text ~= expectedLabelText) then
				lblOk = false
			end
			if not (iconOk and lblOk) then
				buttonsOk = false
				badBtnDetail = string.format(
					"%s(icon=%s,lbl=%s,txt=%s)",
					spec.name,
					tostring(iconOk),
					tostring(lblOk),
					tostring(lbl and lbl.Text)
				)
				break
			end
		end

		local trackOk = laboTrack ~= nil
			and isVec2Eq(laboTrack.AnchorPoint, 0.5, 0)
			and isUDim2Eq(laboTrack.Position, 0.5, 0, 1, 1)
			and laboTrack.Size.Y.Offset == 5
			and laboTrack.ClipsDescendants == false
		local fillCorner = if laboFill then laboFill:FindFirstChildOfClass("UICorner") else nil
		local fillOk = laboFill ~= nil
			and fillCorner ~= nil
			and laboFill.Size.X.Scale >= 0
			and laboFill.Size.X.Scale <= 1
			and laboFill.Size.X.Offset >= 0

		local allOk = clipsOk and buttonsOk and trackOk and fillOk
		local detail = string.format(
			"clips=%s,btns=%s(%s),track=%s,fill=%s",
			tostring(clipsOk),
			tostring(buttonsOk),
			badBtnDetail,
			tostring(trackOk),
			tostring(fillOk)
		)
		return allOk, detail
	end

	-- État D2 (Mobile 800×360) : alignement R1 avec canAffordGraft == true ("Labo Prêt") et false ("Labo")
	clientState.cash = 250
	clientState.organParts = 1
	hudCtrl.RefreshTopBar(clientState)
	local mobR1TrueOk, mobR1TrueDetail = verifyLeftNavR1(true, true)

	clientState.organParts = 0
	hudCtrl.RefreshTopBar(clientState)
	local mobR1NoPartsOk, mobR1NoPartsDetail = verifyLeftNavR1(true, false)

	clientState.organParts = 1
	clientState.cash = 250
	hudCtrl.RefreshTopBar(clientState)
	local mobR1BounceOk, mobR1BounceDetail = verifyLeftNavR1(true, true)

	clientState.cash = 10
	hudCtrl.RefreshTopBar(clientState)
	local mobR1LowCashOk, mobR1LowCashDetail = verifyLeftNavR1(true, false)

	-- Restaure clientState avant la vérification Desktop
	clientState.cash = 250
	clientState.organParts = 1
	hudCtrl.RefreshTopBar(clientState)
	local mobR1RestoredOk, mobR1RestoredDetail = verifyLeftNavR1(true, true)
	local leftNavR1MobileOk = mobR1TrueOk and mobR1NoPartsOk and mobR1BounceOk and mobR1LowCashOk and mobR1RestoredOk

	-- État E : Desktop 1920×1080 -> même style flottant transparent Pet Sim 99
	envCtx.Workspace.CurrentCamera.ViewportSize = envCtx.Vector2.new(1920, 1080)
	ScreenGui.AbsoluteSize = envCtx.Vector2.new(1920, 1080)
	ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Fire()
	wpCtrl.Refresh()
	weatherCtrl.Refresh()
	local waveBadge = ScreenGui:FindFirstChild("WaveBadge")
	local desktopCleanOk = (waveBadge == nil or waveBadge.Visible == false)
		and (topBar.BackgroundTransparency == 1 and topBar.AnchorPoint.X == 0.5 and topBar.Position.Y.Offset <= 12)
		and (miniCompass.BackgroundTransparency == 1 and miniCompass.AnchorPoint.X == 1 and miniCompass.AnchorPoint.Y == 0 and miniCompass.Position.Y.Offset <= 14)
		and (menuBtn.BackgroundTransparency == 1 and menuBtn.AnchorPoint.X == 1 and menuBtn.AnchorPoint.Y == 1 and menuBtn.Position.X.Scale == 0.5)
		and (hotbarDock ~= nil and hotbarDock.BackgroundTransparency == 1)
		and (rightStack ~= nil and rightStack.AnchorPoint.X == 1 and rightStack.AnchorPoint.Y == 1)
		and (weatherCont.Parent == ScreenGui and weatherCont.AnchorPoint.X == 1 and weatherCont.Position.Y.Offset >= 34)
		and (wpCtrl.Card.Visible == false)

	-- État E2 (Desktop 1920×1080) : alignement R1 avec canAffordGraft == true ("Labo Prêt") et false ("Labo")
	hudCtrl.RefreshTopBar(clientState)
	local pcR1TrueOk, pcR1TrueDetail = verifyLeftNavR1(false, true)

	clientState.organParts = 0
	hudCtrl.RefreshTopBar(clientState)
	local pcR1NoPartsOk, pcR1NoPartsDetail = verifyLeftNavR1(false, false)

	clientState.organParts = 1
	clientState.cash = 250
	hudCtrl.RefreshTopBar(clientState)
	local pcR1BounceOk, pcR1BounceDetail = verifyLeftNavR1(false, true)

	clientState.cash = 10
	hudCtrl.RefreshTopBar(clientState)
	local pcR1LowCashOk, pcR1LowCashDetail = verifyLeftNavR1(false, false)

	clientState.cash = 250
	clientState.organParts = 1
	hudCtrl.RefreshTopBar(clientState)
	local pcR1RestoredOk, pcR1RestoredDetail = verifyLeftNavR1(false, true)
	local leftNavR1DesktopOk = pcR1TrueOk and pcR1NoPartsOk and pcR1BounceOk and pcR1LowCashOk and pcR1RestoredOk

	hudCtrl.Destroy()
	ScreenGui:Destroy()
	plot1:Destroy()
	charModel:Destroy()
	envCtx.Workspace:SetAttribute("GlobalWeatherId", nil)
	envCtx.Workspace:SetAttribute("GlobalWeatherEndsAt", nil)
	envCtx.Workspace.CurrentCamera.ViewportSize = envCtx.Vector2.new(1920, 1080)

	local t10Ok = previewHiddenByDefault
		and topBarSketchOk
		and compassTopRightFloating
		and leftNavHorizontalOk
		and menuBesideHotbarOk
		and rightBottomOk
		and weatherTopRightSingle
		and interWaveOnlyNextOk
		and inWaveOnlyJuiceOk
		and preWaveOnlyStartOk
		and openOnDemandOk
		and desktopCleanOk
		and leftNavR1MobileOk
		and leftNavR1DesktopOk
	record(
		"T10: HUD flottant transparent Pet Sim 99 (Mobile 800x360 & PC 1920x1080)",
		t10Ok,
		string.format(
			"topBar=%s, compassTR=%s, leftH=%s, menu=%s, rightBR=%s, wxTR=%s, onlyNext=%s, onlyJuice=%s, onlyStart=%s, onDemand=%s, desktop=%s, r1Mob=%s[%s|%s|%s|%s|%s], r1PC=%s[%s|%s|%s|%s|%s]",
			tostring(topBarSketchOk),
			tostring(compassTopRightFloating),
			tostring(leftNavHorizontalOk),
			tostring(menuBesideHotbarOk),
			tostring(rightBottomOk),
			tostring(weatherTopRightSingle),
			tostring(interWaveOnlyNextOk),
			tostring(inWaveOnlyJuiceOk),
			tostring(preWaveOnlyStartOk),
			tostring(openOnDemandOk),
			tostring(desktopCleanOk),
			tostring(leftNavR1MobileOk),
			mobR1TrueDetail,
			mobR1NoPartsDetail,
			mobR1BounceDetail,
			mobR1LowCashDetail,
			mobR1RestoredDetail,
			tostring(leftNavR1DesktopOk),
			pcR1TrueDetail,
			pcR1NoPartsDetail,
			pcR1BounceDetail,
			pcR1LowCashDetail,
			pcR1RestoredDetail
		)
	)
else
	record(
		"T10: Mobile 800x360 Météo/JuiceBoostBtn & Desktop TopBar/WaveBadge",
		true,
		"Ignoré hors Lune CLI (couvert en Lune)"
	)
end

-- Restaure CombatTypes.State d'origine (utile dans Studio)
S.ctx = savedCtx
S.plotStates = savedPlotStates
S.remoteConnections = savedRemoteConnections

local passedCount = 0
for _, r in ipairs(results) do
	if r.ok then
		passedCount += 1
	end
end
local failedCount = #results - passedCount
print(string.format("=== PLAN_07 STEP 1 ACCEPTANCE: %d/%d PASS (%d FAIL) ===", passedCount, #results, failedCount))

if isLune and luneProcess then
	luneProcess.exit(if failedCount == 0 then 0 else 1)
end

return {
	ok = failedCount == 0,
	passed = passedCount,
	failed = failedCount,
	results = results,
}
