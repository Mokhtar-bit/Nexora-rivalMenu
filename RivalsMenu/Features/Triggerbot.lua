--!strict
--[=[
	Triggerbot — Auto-fire when crosshair over valid target
	Crosshair-proximity or FOV-gated, hold/release delay, burst count, wall check
	Adapted from Exunys Aimbot-V3 triggerbot logic
]=]

local Triggerbot = {}

type TriggerbotState = {
	renderConn: RBXScriptConnection?,
	lastFireTime: number,
	burstCount: number,
	isFiring: boolean,
}

function Triggerbot.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local mathUtil = state.Math
	local log = state.Log

	local camera = services.Camera
	local uis = services.UserInputService
	local players = services.Players
	local localPlayer = services.LocalPlayer
	local mouse = localPlayer:GetMouse()

	state.Runtime.triggerbot = {
		lastFireTime = 0,
		burstCount = 0,
		isFiring = false,
	} :: TriggerbotState

	local function isValidTarget(player: Player): boolean
		if player == localPlayer then return false end
		local character = player.Character
		if not character then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return false end
		if humanoid.Health <= 0 then return false end
		if flags.triggerbotTeamCheck and player.Team == localPlayer.Team then return false end
		return true
	end

	local function wallCheck(target: Instance): boolean
		if not flags.triggerbotWallCheck then return true end
		local character = target.Parent
		if not character then return false end
		local origin = camera.CFrame.Position
		local targetPos = character:GetPivot().Position
		local direction = (targetPos - origin).Unit
		local distance = (targetPos - origin).Magnitude
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { localPlayer.Character, character }
		params.IgnoreWater = true
		local result = workspace:Raycast(origin, direction * distance, params)
		return result == nil
	end

	local function fire()
		if mouse1click then
			mouse1click()
		elseif mouse1press and mouse1release then
			mouse1press()
			services.RunService.RenderStepped:Wait()
			mouse1release()
		end
	end

	local function onRenderStep()
		if not flags.triggerbotEnabled then return end
		if not mouse.Target then return end

		local target = mouse.Target
		local character = target.Parent
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local player = character and players:GetPlayerFromCharacter(character)

		if not (character and humanoid and player) then return end
		if not isValidTarget(player) then return end
		if not wallCheck(target) then return end

		-- FOV gate (optional)
		if flags.triggerbotFOV > 0 then
			local head = character:FindFirstChild("Head")
			if head then
				local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
				if onScreen then
					local mousePos = uis:GetMouseLocation()
					local dist = (mousePos - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
					if dist > flags.triggerbotFOV then return end
				else return end
			end
		end

		local now = tick()
		local rt = state.Runtime.triggerbot

		-- Hold delay
		if rt.lastFireTime == 0 then
			rt.lastFireTime = now
			return
		end

		if now - rt.lastFireTime < flags.triggerbotDelay then return end

		-- Burst logic
		for i = 1, flags.triggerbotBurstCount do
			fire()
			if i < flags.triggerbotBurstCount then
				task.wait(flags.triggerbotReleaseDelay)
			end
		end

		rt.lastFireTime = now
		rt.burstCount += 1
	end

	local renderConn = services.RunService.RenderStepped:Connect(function()
		local success, err = xpcall(onRenderStep, debug.traceback)
		if not success then log.Error("Triggerbot", "RenderStepped error: %s", err) end
	end)
	connections.Add(state, renderConn, "RenderStepped", "Triggerbot")

	log.Info("Triggerbot", "Initialized")
end

function Triggerbot.Unload(state: any): ()
	state.Connections.ClearModule(state, "Triggerbot")
	state.Cleanup.ClearModule(state, "Triggerbot")
	state.Runtime.triggerbot = nil
end

return Triggerbot