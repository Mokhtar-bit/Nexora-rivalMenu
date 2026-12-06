--!strict
--[=[
	Services — cloneref'd service accessors with retry for LocalPlayer
]=]

local Services = {}

local cloneref = cloneref or clonereference or function(inst) return inst end

type ServiceTable = {
	Players: Players,
	RunService: RunService,
	UserInputService: UserInputService,
	Workspace: Workspace,
	ReplicatedStorage: ReplicatedStorage,
	Camera: Camera,
	HttpService: HttpService,
	TweenService: TweenService,
	Lighting: Lighting,
	SoundService: SoundService,
	CoreGui: Instance,
	LocalPlayer: Player,
	Mouse: Mouse,
}

function Services.Init(state: any): ServiceTable
	local players = cloneref(game:GetService("Players"))
	local runService = cloneref(game:GetService("RunService"))
	local uis = cloneref(game:GetService("UserInputService"))
	local workspace = cloneref(game:GetService("Workspace"))
	local replicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
	local httpService = cloneref(game:GetService("HttpService"))
	local tweenService = cloneref(game:GetService("TweenService"))
	local lighting = cloneref(game:GetService("Lighting"))
	local soundService = cloneref(game:GetService("SoundService"))
	local coreGui = cloneref(game:GetService("CoreGui"))

	-- LocalPlayer with retry (character may not exist yet)
	local localPlayer: Player
	local attempts = 0
	repeat
		localPlayer = players.LocalPlayer
		if not localPlayer then
			task.wait(0.1)
			attempts += 1
		end
	until localPlayer or attempts > 100

	if not localPlayer then
		error("[RV] Services: LocalPlayer not found after 10s")
	end

	local camera = workspace.CurrentCamera
	local mouse = localPlayer:GetMouse()

	local services: ServiceTable = {
		Players = players,
		RunService = runService,
		UserInputService = uis,
		Workspace = workspace,
		ReplicatedStorage = replicatedStorage,
		Camera = camera,
		HttpService = httpService,
		TweenService = tweenService,
		Lighting = lighting,
		SoundService = soundService,
		CoreGui = coreGui,
		LocalPlayer = localPlayer,
		Mouse = mouse,
	}

	state.Services = services
	state.Runtime.localPlayer = localPlayer
	state.Runtime.camera = camera

	-- Character tracking
	local function onCharacterAdded(char: Model)
		state.Runtime.character = char
		state.Runtime.humanoid = char:FindFirstChildOfClass("Humanoid")
		state.Runtime.rootPart = char:FindFirstChild("HumanoidRootPart")
	end

	local function onCharacterRemoving()
		state.Runtime.character = nil
		state.Runtime.humanoid = nil
		state.Runtime.rootPart = nil
	end

	if localPlayer.Character then
		onCharacterAdded(localPlayer.Character)
	end

	Services._charConn = localPlayer.CharacterAdded:Connect(onCharacterAdded)
	Services._charRemConn = localPlayer.CharacterRemoving:Connect(onCharacterRemoving)

	return services
end

function Services.Get(state: any): ServiceTable
	return state.Services
end

function Services.GetLocalPlayer(state: any): Player
	return state.Services.LocalPlayer
end

function Services.GetCharacter(state: any): Model?
	return state.Runtime.character
end

function Services.GetHumanoid(state: any): Humanoid?
	return state.Runtime.humanoid
end

function Services.GetRootPart(state: any): BasePart?
	return state.Runtime.rootPart
end

function Services.GetCamera(state: any): Camera
	return state.Services.Camera
end

function Services.Unload(state: any): ()
	if Services._charConn then Services._charConn:Disconnect() end
	if Services._charRemConn then Services._charRemConn:Disconnect() end
	state.Services = nil
end

return Services