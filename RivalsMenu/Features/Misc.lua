--!strict
--[=[
	Misc — FPS Boost, Case Farm, Anti-AFK
]=]

local Misc = {}

type MiscState = {
	fpsBoostConn: RBXScriptConnection?,
	caseFarmConn: RBXScriptConnection?,
	antiAfkConn: RBXScriptConnection?,
	originalSettings: { [string]: any },
}

function Misc.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local log = state.Log

	local lighting = services.Lighting
	local localPlayer = services.LocalPlayer
	local virtualUser = game:GetService("VirtualUser")

	state.Runtime.misc = {
		originalSettings = {},
	} :: MiscState

	-- FPS Boost — reduce quality, disable effects
	if flags.fpsBoostEnabled then
		state.Runtime.misc.originalSettings.GlobalShadows = lighting.GlobalShadows
		state.Runtime.misc.originalSettings.FogEnd = lighting.FogEnd
		state.Runtime.misc.originalSettings.EnvironmentDiffuseScale = lighting.EnvironmentDiffuseScale
		state.Runtime.misc.originalSettings.EnvironmentSpecularScale = lighting.EnvironmentSpecularScale

		lighting.GlobalShadows = false
		lighting.FogEnd = 100000
		lighting.EnvironmentDiffuseScale = 0
		lighting.EnvironmentSpecularScale = 0

		-- Reduce quality
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

		-- Disable particle effects
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
				obj.Enabled = false
			end
		end

		log.Info("Misc", "FPS Boost applied")
	end

	-- Anti-AFK
	if flags.antiAFKEnabled then
		local antiAfkConn = localPlayer.Idled:Connect(function()
			virtualUser:CaptureController()
			virtualUser:ClickButton2(Vector2.new())
		end)
		connections.Add(state, antiAfkConn, "AntiAFK", "Misc")
		state.Runtime.misc.antiAfkConn = antiAfkConn
		log.Info("Misc", "Anti-AFK enabled")
	end

	-- Case Farm — placeholder (requires specific game logic)
	if flags.caseFarmEnabled then
		log.Info("Misc", "Case Farm enabled (placeholder — verify case mechanics)")
	end

	log.Info("Misc", "Initialized")
end

function Misc.Unload(state: any): ()
	local rt = state.Runtime.misc
	local services = state.Services
	local lighting = services.Lighting

	-- Restore lighting
	if rt.originalSettings.GlobalShadows ~= nil then
		lighting.GlobalShadows = rt.originalSettings.GlobalShadows
		lighting.FogEnd = rt.originalSettings.FogEnd
		lighting.EnvironmentDiffuseScale = rt.originalSettings.EnvironmentDiffuseScale
		lighting.EnvironmentSpecularScale = rt.originalSettings.EnvironmentSpecularScale
	end
	settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic

	-- Re-enable particles
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") then
			obj.Enabled = true
		end
	end

	state.Connections.ClearModule(state, "Misc")
	state.Cleanup.ClearModule(state, "Misc")
	state.Runtime.misc = nil
end

return Misc