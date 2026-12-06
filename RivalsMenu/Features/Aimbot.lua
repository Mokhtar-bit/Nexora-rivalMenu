--!strict
--[=[
	Aimbot — Camera-based aim assist with smoothing, FOV, prediction, wall check
	Adapted from Exunys Aimbot-V3 math (FOV, target selection, wall check, smoothing)
]=]

local Aimbot = {}

type AimbotState = {
	fovCircle: Drawing?,
	fovOutline: Drawing?,
	tracer: Drawing?,
	renderConn: RBXScriptConnection?,
	lockMode: number, -- 1=Camera, 2=MouseMoveRel, 3=MouseMoveAbs
	lockedTarget: Player?,
	animation: Tween?,
	originalSensitivity: number,
}

function Aimbot.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local mathUtil = state.Math
	local drawUtil = state.Draw
	local cleanup = state.Cleanup
	local log = state.Log

	local camera = services.Camera
	local uis = services.UserInputService
	local players = services.Players
	local localPlayer = services.LocalPlayer
	local tweenService = services.TweenService

	-- FOV Circle (Exunys pattern)
	local fovCircle = Drawing.new("Circle")
	fovCircle.Visible = false
	fovCircle.Radius = flags.aimbotFOV
	fovCircle.NumSides = 60
	fovCircle.Thickness = 1
	fovCircle.Transparency = 1
	fovCircle.Filled = false
	fovCircle.Color = Color3.fromRGB(255, 255, 255)
	fovCircle.Position = Vector2.zero

	local fovOutline = Drawing.new("Circle")
	fovOutline.Visible = false
	fovOutline.Radius = flags.aimbotFOV
	fovOutline.NumSides = 60
	fovOutline.Thickness = 2
	fovOutline.Transparency = 1
	fovOutline.Filled = false
	fovOutline.Color = Color3.fromRGB(0, 0, 0)
	fovOutline.Position = Vector2.zero

	-- Tracer
	local tracer = Drawing.new("Line")
	tracer.Visible = false
	tracer.Thickness = 1
	tracer.Transparency = 0.5
	tracer.Color = Color3.fromRGB(150, 150, 255)

	drawUtil.Acquire(state, "Circle", "AimbotFOV")
	drawUtil.Acquire(state, "Circle", "AimbotFOVOutline")
	drawUtil.Acquire(state, "Line", "AimbotTracer")

	state.Runtime.aimbot = {
		fovCircle = fovCircle,
		fovOutline = fovOutline,
		tracer = tracer,
		lockMode = 1,
		lockedTarget = nil,
		originalSensitivity = uis.MouseDeltaSensitivity,
	} :: AimbotState

	local function getLockPart(character: Model): BasePart?
		local lockPartName = flags.aimbotLockPart
		return character:FindFirstChild(lockPartName)
	end

	local function isValidTarget(player: Player): boolean
		if player == localPlayer then return false end
		local character = player.Character
		if not character then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return false end
		if flags.aimbotAliveCheck and humanoid.Health <= 0 then return false end
		if flags.aimbotTeamCheck and player.Team == localPlayer.Team then return false end
		if not getLockPart(character) then return false end
		return true
	end

	local function wallCheck(origin: Vector3, targetPos: Vector3, ignore: { Instance }): boolean
		if not flags.aimbotWallCheck then return true end
		local direction = (targetPos - origin).Unit
		local distance = (targetPos - origin).Magnitude
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.IgnoreWater = true
		local result = workspace:Raycast(origin, direction * distance, params)
		return result == nil
	end

	-- Exunys target selection: closest to crosshair (screen-space) + 3D distance tiebreaker
	local function getClosestPlayer(): Player?
		local mousePos = uis:GetMouseLocation()
		local requiredDist = flags.aimbotFOV
		local required3DDist = 10000
		local bestPlayer: Player? = nil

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
			local dist3D = (camera.CFrame.Position - partPos).Magnitude

			if dist < requiredDist and dist3D < required3DDist then
				requiredDist = dist
				required3DDist = dist3D
				bestPlayer = player
			end
		end
		return bestPlayer
	end

	local function cancelLock()
		local rt = state.Runtime.aimbot
		rt.lockedTarget = nil
		fovCircle.Color = Color3.fromRGB(255, 255, 255)
		uis.MouseDeltaSensitivity = rt.originalSensitivity
		if rt.animation then rt.animation:Cancel() rt.animation = nil end
		tracer.Visible = false
	end

	local function updateFOV(dt: number)
		if not flags.aimbotEnabled then
			fovCircle.Visible = false
			fovOutline.Visible = false
			tracer.Visible = false
			return
		end

		local mousePos = uis:GetMouseLocation()
		fovCircle.Position = mousePos
		fovOutline.Position = mousePos
		fovCircle.Radius = flags.aimbotFOV
		fovOutline.Radius = flags.aimbotFOV
		fovCircle.Visible = true
		fovOutline.Visible = true

		-- Tracer to closest (even if not locked)
		local closest = getClosestPlayer()
		if closest and closest.Character then
			local lockPart = getLockPart(closest.Character)
			if lockPart then
				local screenPos = camera:WorldToViewportPoint(lockPart.Position)
				tracer.From = mousePos
				tracer.To = Vector2.new(screenPos.X, screenPos.Y)
				tracer.Visible = true
			else
				tracer.Visible = false
			end
		else
			tracer.Visible = false
		end
	end

	local function onRenderStep(dt: number)
		if not flags.aimbotEnabled then
			if state.Runtime.aimbot.lockedTarget then cancelLock() end
			return
		end

		updateFOV(dt)

		local rt = state.Runtime.aimbot
		local mousePos = uis:GetMouseLocation()

		-- Maintain lock or acquire new
		if rt.lockedTarget then
			local character = rt.lockedTarget.Character
			local lockPart = character and getLockPart(character)
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not lockPart or not humanoid or humanoid.Health <= 0 or (flags.aimbotTeamCheck and rt.lockedTarget.Team == localPlayer.Team) then
				cancelLock()
			elseif (mousePos - Vector2.new(camera:WorldToViewportPoint(lockPart.Position).X, camera:WorldToViewportPoint(lockPart.Position).Y)).Magnitude > flags.aimbotFOV then
				cancelLock()
			end
		end

		if not rt.lockedTarget then
			rt.lockedTarget = getClosestPlayer()
		end

		if rt.lockedTarget and rt.lockedTarget.Character then
			local character = rt.lockedTarget.Character
			local lockPart = getLockPart(character)
			if not lockPart then return end

			local targetPos = lockPart.Position

			-- Prediction
			local gameData = state.GameData
			local weaponData = gameData.GetWeapon("Default") -- TODO: detect current weapon
			local bulletSpeed = weaponData and weaponData.velocity or 0
			if bulletSpeed and bulletSpeed > 0 then
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					targetPos = mathUtil.PredictPosition(targetPos, humanoid.MoveDirection * humanoid.WalkSpeed, bulletSpeed, camera.CFrame.Position)
				end
			end

			-- Wall check
			if flags.aimbotWallCheck then
				local ignoreList = { localPlayer.Character, character }
				if not wallCheck(camera.CFrame.Position, targetPos, ignoreList) then
					cancelLock()
					return
				end
			end

			-- Aim
			local targetCFrame = CFrame.new(camera.CFrame.Position, targetPos)
			rt.lockMode = flags.aimbotMode == "Camera" and 1 or (flags.aimbotMode == "MouseMoveRel" and 2 or 3)

			if rt.lockMode == 1 then
				-- Camera CFrame smoothing (Exunys pattern)
				if flags.aimbotSmoothing > 0 then
					rt.animation = tweenService:Create(camera, TweenInfo.new(flags.aimbotSmoothing, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = targetCFrame })
					rt.animation:Play()
				else
					camera.CFrame = targetCFrame
				end
				uis.MouseDeltaSensitivity = 0
			elseif rt.lockMode == 2 then
				-- mousemoverel
				local screenPos = camera:WorldToViewportPoint(targetPos)
				local delta = Vector2.new(screenPos.X - mousePos.X, screenPos.Y - mousePos.Y)
				if mousemoverel then mousemoverel(delta.X, delta.Y) end
			elseif rt.lockMode == 3 then
				-- mousemoveabs
				local screenPos = camera:WorldToViewportPoint(targetPos)
				if mousemoveabs then mousemoveabs(screenPos.X, screenPos.Y) end
			end

			fovCircle.Color = Color3.fromRGB(255, 150, 150)
			tracer.Visible = false
		else
			fovCircle.Color = Color3.fromRGB(255, 255, 255)
			uis.MouseDeltaSensitivity = rt.originalSensitivity
		end
	end

	-- Bind to RenderStepped at priority 201 (after camera update)
	local renderConn = services.RunService.RenderStepped:Connect(function(dt)
		local success, err = xpcall(onRenderStep, debug.traceback, dt)
		if not success then log.Error("Aimbot", "RenderStepped error: %s", err) end
	end)
	connections.Add(state, renderConn, "RenderStepped", "Aimbot")

	-- Input handling (toggle/hold)
	local function onInputBegan(input: InputObject, processed: boolean)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then -- Right click default
			if flags.aimbotEnabled then
				-- Hold mode: lock while held
			end
		end
	end
	local inputConn = uis.InputBegan:Connect(onInputBegan)
	connections.Add(state, inputConn, "InputBegan", "Aimbot")

	log.Info("Aimbot", "Initialized")
end

function Aimbot.Unload(state: any): ()
	local rt = state.Runtime.aimbot
	if rt then
		if rt.fovCircle then rt.fovCircle:Remove() end
		if rt.fovOutline then rt.fovOutline:Remove() end
		if rt.tracer then rt.tracer:Remove() end
		if rt.animation then rt.animation:Cancel() end
		if state.Services.UserInputService then
			state.Services.UserInputService.MouseDeltaSensitivity = rt.originalSensitivity
		end
	end
	state.Connections.ClearModule(state, "Aimbot")
	state.Cleanup.ClearModule(state, "Aimbot")
	state.Runtime.aimbot = nil
end

return Aimbot