--!strict
--[=[
	Movement — Walkspeed, JumpPower, Fly (CFrame), Noclip
	All toggleable independently, clean restore on unload
]=]

local Movement = {}

type MovementState = {
	walkSpeedConn: RBXScriptConnection?,
	jumpPowerConn: RBXScriptConnection?,
	flyConn: RBXScriptConnection?,
	noclipConn: RBXScriptConnection?,
	originalWalkSpeed: number,
	originalJumpPower: number,
	flyVelocity: Vector3,
}

function Movement.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local log = state.Log

	local localPlayer = services.LocalPlayer
	local runService = services.RunService
	local uis = services.UserInputService

	state.Runtime.movement = {
		originalWalkSpeed = 16,
		originalJumpPower = 50,
		flyVelocity = Vector3.zero,
	} :: MovementState

	-- Walkspeed
	local function updateWalkSpeed()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if flags.walkSpeedEnabled then
				humanoid.WalkSpeed = flags.walkSpeedValue
			else
				humanoid.WalkSpeed = state.Runtime.movement.originalWalkSpeed
			end
		end
	end

	local walkSpeedConn = runService.RenderStepped:Connect(updateWalkSpeed)
	connections.Add(state, walkSpeedConn, "WalkSpeed", "Movement")

	-- JumpPower
	local function updateJumpPower()
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if flags.jumpPowerEnabled then
				humanoid.JumpPower = flags.jumpPowerValue
			else
				humanoid.JumpPower = state.Runtime.movement.originalJumpPower
			end
		end
	end

	local jumpPowerConn = runService.RenderStepped:Connect(updateJumpPower)
	connections.Add(state, jumpPowerConn, "JumpPower", "Movement")

	-- Save originals on character spawn
	local function onCharacterAdded(character: Model)
		task.wait(0.5)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			state.Runtime.movement.originalWalkSpeed = humanoid.WalkSpeed
			state.Runtime.movement.originalJumpPower = humanoid.JumpPower
		end
	end

	if localPlayer.Character then onCharacterAdded(localPlayer.Character) end
	local charAddedConn = localPlayer.CharacterAdded:Connect(onCharacterAdded)
	connections.Add(state, charAddedConn, "CharacterAdded", "Movement")

	-- Fly (CFrame-based, WASD + Space/Ctrl)
	local function updateFly(dt: number)
		if not flags.flyEnabled then return end
		local character = localPlayer.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (rootPart and humanoid) then return end

		humanoid.PlatformStand = true

		local moveDir = Vector3.zero
		local camera = services.Camera

		if uis:IsKeyDown(Enum.KeyCode.W) then moveDir += camera.CFrame.LookVector end
		if uis:IsKeyDown(Enum.KeyCode.S) then moveDir -= camera.CFrame.LookVector end
		if uis:IsKeyDown(Enum.KeyCode.A) then moveDir -= camera.CFrame.RightVector end
		if uis:IsKeyDown(Enum.KeyCode.D) then moveDir += camera.CFrame.RightVector end
		if uis:IsKeyDown(flags.flyKeyUp) then moveDir += Vector3.yAxis end
		if uis:IsKeyDown(flags.flyKeyDown) then moveDir -= Vector3.yAxis end

		if moveDir.Magnitude > 0 then
			moveDir = moveDir.Unit * flags.flySpeed * dt
			rootPart.CFrame = rootPart.CFrame + moveDir
			rootPart.Velocity = Vector3.zero
			rootPart.RotVelocity = Vector3.zero
		else
			rootPart.Velocity = Vector3.zero
			rootPart.RotVelocity = Vector3.zero
		end
	end

	local flyConn = runService.RenderStepped:Connect(updateFly)
	connections.Add(state, flyConn, "Fly", "Movement")

	-- Noclip
	local function updateNoclip()
		if not flags.noclipEnabled then return end
		local character = localPlayer.Character
		if not character then return end
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end

	local noclipConn = runService.Stepped:Connect(updateNoclip)
	connections.Add(state, noclipConn, "Noclip", "Movement")

	-- Keybinds for toggles (handled by UI, but we expose functions)
	Movement._updateWalkSpeed = updateWalkSpeed
	Movement._updateJumpPower = updateJumpPower

	log.Info("Movement", "Initialized")
end

function Movement.Unload(state: any): ()
	local rt = state.Runtime.movement
	local services = state.Services
	local localPlayer = services.LocalPlayer

	-- Restore walkspeed/jumppower
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = rt.originalWalkSpeed
		humanoid.JumpPower = rt.originalJumpPower
		humanoid.PlatformStand = false
	end

	-- Restore collisions
	if character then
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end
	end

	state.Connections.ClearModule(state, "Movement")
	state.Cleanup.ClearModule(state, "Movement")
	state.Runtime.movement = nil
end

return Movement