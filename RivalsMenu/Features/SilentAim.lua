--!strict
--[=[
	Silent Aim — Hooks aim path, redirects to nearest visible bone
	Two modes: Remote (fire Attack remote with target) / MouseHook (hook Mouse.Hit/Target)
	Adapted from LuhAim/RSA (Remote mode) + Exunys (target selection)
	Safe version: checks for API availability
]=]

local SilentAim = {}

type SilentAimState = {
	fovCircle: Drawing?,
	fovOutline: Drawing?,
	hookConn: RBXScriptConnection?,
	originalMouseIndex: any?,
	originalNamecall: any?,
	hasDrawing: boolean,
	hasHookMetamethod: boolean,
	hasGetRawMetatable: boolean,
}

-- API availability checks
local HAS_DRAWING = type(Drawing) == "table" and type(Drawing.new) == "function"
local HAS_HOOK_METAMETHOD = type(hookmetamethod) == "function"
local HAS_GET_RAW_METATABLE = type(getrawmetatable) == "function"

function SilentAim.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local mathUtil = state.Math
	local drawUtil = state.Draw
	local cleanup = state.Cleanup
	local log = state.Log
	local gameData = state.GameData

	local camera = services.Camera
	local uis = services.UserInputService
	local players = services.Players
	local localPlayer = services.LocalPlayer
	local replicatedStorage = services.ReplicatedStorage

	state.Runtime.silentAim = {
		fovCircle = nil,
		fovOutline = nil,
		hasDrawing = HAS_DRAWING,
		hasHookMetamethod = HAS_HOOK_METAMETHOD,
		hasGetRawMetatable = HAS_GET_RAW_METATABLE,
	} :: SilentAimState

	local rt = state.Runtime.silentAim

	-- Create FOV circles only if Drawing API available
	if HAS_DRAWING then
		local fovCircle = Drawing.new("Circle")
		fovCircle.Visible = false
		fovCircle.Radius = flags.silentAimFOV
		fovCircle.NumSides = 60
		fovCircle.Thickness = 1
		fovCircle.Transparency = 1
		fovCircle.Filled = false
		fovCircle.Color = Color3.fromRGB(255, 100, 100)
		fovCircle.Position = Vector2.zero

		local fovOutline = Drawing.new("Circle")
		fovOutline.Visible = false
		fovOutline.Radius = flags.silentAimFOV
		fovOutline.NumSides = 60
		fovOutline.Thickness = 2
		fovOutline.Transparency = 1
		fovOutline.Filled = false
		fovOutline.Color = Color3.fromRGB(0, 0, 0)
		fovOutline.Position = Vector2.zero

		rt.fovCircle = fovCircle
		rt.fovOutline = fovOutline

		drawUtil.Acquire(state, "Circle", "SilentAimFOV")
		drawUtil.Acquire(state, "Circle", "SilentAimFOVOutline")
	else
		log.Warn("SilentAim", "Drawing API not available - FOV circles disabled")
	end

	local function getLockPart(character: Model): BasePart?
		return character:FindFirstChild(flags.silentAimLockPart)
	end

	local function isValidTarget(player: Player): boolean
		if player == localPlayer then return false end
		local character = player.Character
		if not character then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return false end
		if flags.silentAimAliveCheck and humanoid.Health <= 0 then return false end
		if flags.silentAimTeamCheck and player.Team == localPlayer.Team then return false end
		if not getLockPart(character) then return false end
		return true
	end

	local function wallCheck(origin: Vector3, targetPos: Vector3, ignore: { Instance }): boolean
		if not flags.silentAimWallCheck then return true end
		local direction = (targetPos - origin).Unit
		local distance = (targetPos - origin).Magnitude
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.IgnoreWater = true
		local result = workspace:Raycast(origin, direction * distance, params)
		return result == nil
	end

	local function getTarget(): (Player?, BasePart?)?
		local mousePos = uis:GetMouseLocation()
		local requiredDist = flags.silentAimFOV
		local bestPlayer: Player? = nil
		local bestPart: BasePart? = nil

		for _, player in ipairs(players:GetPlayers()) do
			if not isValidTarget(player) then continue end
			local character = player.Character
			local lockPart = getLockPart(character)
			if not lockPart then continue end

			local partPos = lockPart.Position
			local screenPos, onScreen = camera:WorldToViewportPoint(partPos)
			if not onScreen then continue end

			local screenVec = Vector2.new(screenPos.X, screenPos.Y)
			local dist = (mousePos - screenVec).Magnitude

			if dist < requiredDist then
				if flags.silentAimWallCheck then
					local ignoreList = { localPlayer.Character, character }
					if not wallCheck(camera.CFrame.Position, partPos, ignoreList) then continue end
				end

				requiredDist = dist
				bestPlayer = player
				bestPart = lockPart
			end
		end
		if bestPlayer and bestPart then return bestPlayer, bestPart end
		return nil
	end

	local function rollHitChance(): boolean
		return math.random(1, 100) <= flags.silentAimHitChance
	end

	-- Mode: Remote (LuhAim/RSA pattern) — fire Attack remote with target part
	local function onRemoteMode(input: InputObject, processed: boolean)
		if processed then return end
		if not flags.silentAimEnabled then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

		if not rollHitChance() then return end

		local targetData = getTarget()
		if not targetData then return end
		local targetPlayer, targetPart = targetData[1], targetData[2]

		local attackRemote = replicatedStorage:FindFirstChild("Remotes") and replicatedStorage.Remotes:FindFirstChild("Attack")
		if attackRemote and attackRemote:IsA("RemoteEvent") then
			pcall(function()
				attackRemote:FireServer(targetPart)
			end)
		else
			log.Warn("SilentAim", "Attack remote not found at ReplicatedStorage.Remotes.Attack")
		end
	end

	-- Mode: MouseHook — hook Mouse.__index for Hit/Target
	local function setupMouseHook()
		if not (HAS_HOOK_METAMETHOD and HAS_GET_RAW_METATABLE) then
			log.Warn("SilentAim", "hookmetamethod/getrawmetatable not available - MouseHook disabled")
			return
		end

		local mouse = localPlayer:GetMouse()
		local mt = getrawmetatable(mouse)
		if not mt then return end

		local oldIndex = mt.__index
		rt.originalMouseIndex = oldIndex

		local function hookedIndex(self, key)
			if not flags.silentAimEnabled then return oldIndex(self, key) end
			if key == "Hit" or key == "Target" or key == "UnitRay" then
				local targetData = getTarget()
				if targetData then
					local _, targetPart = targetData[1], targetData[2]
					if key == "Hit" then
						return targetPart.CFrame
					elseif key == "Target" then
						return targetPart
					elseif key == "UnitRay" then
						local origin = camera.CFrame.Position
						local direction = (targetPart.Position - origin).Unit
						return Ray.new(origin, direction * 1000)
					end
				end
			end
			return oldIndex(self, key)
		end

		hookmetamethod(mouse, "__index", hookedIndex)
		log.Info("SilentAim", "Mouse.__index hooked")
	end

	local function removeMouseHook()
		if rt.originalMouseIndex and HAS_HOOK_METAMETHOD and HAS_GET_RAW_METATABLE then
			local mouse = localPlayer:GetMouse()
			pcall(function() hookmetamethod(mouse, "__index", rt.originalMouseIndex) end)
			rt.originalMouseIndex = nil
			log.Info("SilentAim", "Mouse.__index restored")
		end
	end

	-- Initialize based on mode
	if flags.silentAimMode == "Remote" then
		local inputConn = uis.InputBegan:Connect(function(input, processed)
			local success, err = xpcall(onRemoteMode, debug.traceback, input, processed)
			if not success then log.Error("SilentAim", "Input error: %s", err) end
		end)
		connections.Add(state, inputConn, "InputBegan", "SilentAim")
	elseif flags.silentAimMode == "MouseHook" then
		setupMouseHook()
	end

	-- FOV visual update
	local renderConn = services.RunService.RenderStepped:Connect(function()
		if not flags.silentAimEnabled then
			if rt.fovCircle then rt.fovCircle.Visible = false end
			if rt.fovOutline then rt.fovOutline.Visible = false end
			return
		end
		if not rt.fovCircle then return end
		local mousePos = uis:GetMouseLocation()
		rt.fovCircle.Position = mousePos
		rt.fovOutline.Position = mousePos
		rt.fovCircle.Radius = flags.silentAimFOV
		rt.fovOutline.Radius = flags.silentAimFOV
		rt.fovCircle.Visible = true
		rt.fovOutline.Visible = true
	end)
	connections.Add(state, renderConn, "RenderStepped", "SilentAim")

	log.Info("SilentAim", "Initialized (mode: %s, Drawing: %s, Hook: %s)", flags.silentAimMode, tostring(HAS_DRAWING), tostring(HAS_HOOK_METAMETHOD))
end

function SilentAim.Unload(state: any): ()
	local rt = state.Runtime.silentAim
	if rt then
		if rt.fovCircle then rt.fovCircle:Remove() end
		if rt.fovOutline then rt.fovOutline:Remove() end
		if rt.originalMouseIndex and HAS_HOOK_METAMETHOD and HAS_GET_RAW_METATABLE then
			local mouse = state.Services.LocalPlayer:GetMouse()
			pcall(function() hookmetamethod(mouse, "__index", rt.originalMouseIndex) end)
		end
	end
	state.Connections.ClearModule(state, "SilentAim")
	state.Cleanup.ClearModule(state, "SilentAim")
	state.Runtime.silentAim = nil
end

return SilentAim
