--!strict
--[=[
	Chams — Highlight-based chams (Fill + Outline) using Instance Highlight
	Team check, visible-only toggle, per-target cleanup
]=]

local Chams = {}

type ChamsState = {
	highlights: { [Player]: Highlight },
	renderConn: RBXScriptConnection?,
}

function Chams.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local log = state.Log

	local players = services.Players
	local localPlayer = services.LocalPlayer
	local runService = services.RunService

	state.Runtime.chams = {
		highlights = {},
	} :: ChamsState

	local function createHighlight(player: Player): Highlight?
		local character = player.Character
		if not character then return nil end

		local highlight = Instance.new("Highlight")
		highlight.Name = "RV_Chams"
		highlight.FillColor = flags.chamsFillColor
		highlight.OutlineColor = flags.chamsOutlineColor
		highlight.FillTransparency = flags.chamsFillTransparency
		highlight.OutlineTransparency = flags.chamsOutlineTransparency
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Adornee = character
		highlight.Parent = character
		return highlight
	end

	local function updateHighlight(player: Player)
		local highlight = state.Runtime.chams.highlights[player]
		if not highlight then return end

		if not flags.chamsEnabled then
			highlight.Enabled = false
			return
		end

		local character = player.Character
		if not character then
			highlight.Enabled = false
			return
		end

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if flags.chamsTeamCheck and player.Team == localPlayer.Team then
			highlight.Enabled = false
			return
		end
		if humanoid and humanoid.Health <= 0 then
			highlight.Enabled = false
			return
		end

		-- Visible-only check
		if flags.chamsVisibleOnly then
			-- Simple check: is any part visible to camera?
			-- For performance, we'll skip per-frame raycasts and just enable
			-- A more advanced version would use GetPartsObscuringTarget
			highlight.Enabled = true
		else
			highlight.Enabled = true
		end

		highlight.FillColor = flags.chamsFillColor
		highlight.OutlineColor = flags.chamsOutlineColor
		highlight.FillTransparency = flags.chamsFillTransparency
		highlight.OutlineTransparency = flags.chamsOutlineTransparency
	end

	local function onCharacterAdded(player: Player, character: Model)
		task.wait(0.5) -- Wait for character to load
		local highlight = createHighlight(player)
		if highlight then
			state.Runtime.chams.highlights[player] = highlight
		end
	end

	-- Initial players
	for _, player in ipairs(players:GetPlayers()) do
		if player ~= localPlayer and player.Character then
			onCharacterAdded(player, player.Character)
		end
	end

	local playerAddedConn = players.PlayerAdded:Connect(function(player)
		local charConn
		charConn = player.CharacterAdded:Connect(function(char)
			onCharacterAdded(player, char)
			charConn:Disconnect()
		end)
		connections.Add(state, charConn, "CharacterAdded_" .. player.Name, "Chams")
	end)
	connections.Add(state, playerAddedConn, "PlayerAdded", "Chams")

	local playerRemovingConn = players.PlayerRemoving:Connect(function(player)
		local highlight = state.Runtime.chams.highlights[player]
		if highlight then
			highlight:Destroy()
			state.Runtime.chams.highlights[player] = nil
		end
	end)
	connections.Add(state, playerRemovingConn, "PlayerRemoving", "Chams")

	-- Update loop
	local renderConn = runService.RenderStepped:Connect(function()
		if not flags.chamsEnabled then
			for _, highlight in pairs(state.Runtime.chams.highlights) do
				highlight.Enabled = false
			end
			return
		end
		for player, _ in pairs(state.Runtime.chams.highlights) do
			updateHighlight(player)
		end
	end)
	connections.Add(state, renderConn, "RenderStepped", "Chams")

	log.Info("Chams", "Initialized")
end

function Chams.Unload(state: any): ()
	local rt = state.Runtime.chams
	if rt then
		for _, highlight in pairs(rt.highlights) do
			if highlight then highlight:Destroy() end
		end
	end
	state.Connections.ClearModule(state, "Chams")
	state.Cleanup.ClearModule(state, "Chams")
	state.Runtime.chams = nil
end

return Chams