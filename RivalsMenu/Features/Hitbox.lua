--!strict
--[=[
	Hitbox Expander — Scales HumanoidRootPart/Head, CanCollide = false
	Restores original size on toggle-off and unload. Per-target-size control.
]=]

local Hitbox = {}

type HitboxState = {
	originalSizes: { [Player]: { [string]: Vector3 } },
	renderConn: RBXScriptConnection?,
}

const TARGET_PARTS = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" }

function Hitbox.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local log = state.Log

	local players = services.Players
	local localPlayer = services.LocalPlayer
	local runService = services.RunService

	state.Runtime.hitbox = {
		originalSizes = {},
	} :: HitboxState

	local function getCharacterParts(character: Model): { BasePart }
		local parts = {}
		for _, name in ipairs(TARGET_PARTS) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				table.insert(parts, part)
			end
		end
		return parts
	end

	local function saveOriginalSizes(player: Player)
		local character = player.Character
		if not character then return end
		local parts = getCharacterParts(character)
		local sizes = {}
		for _, part in ipairs(parts) do
			sizes[part.Name] = part.Size
		end
		state.Runtime.hitbox.originalSizes[player] = sizes
	end

	local function applyHitbox(player: Player)
		if not flags.hitboxEnabled then return end
		if flags.hitboxTeamCheck and player.Team == localPlayer.Team then return end
		if player == localPlayer then return end

		local character = player.Character
		if not character then return end

		saveOriginalSizes(player)

		local parts = getCharacterParts(character)
		for _, part in ipairs(parts) do
			if part.Name == "Head" then
				part.Size = part.Size * flags.hitboxHeadScale
			else
				part.Size = part.Size * flags.hitboxBodyScale
			end
			part.CanCollide = false
			part.Massless = true
		end
	end

	local function restoreHitbox(player: Player)
		local originalSizes = state.Runtime.hitbox.originalSizes[player]
		if not originalSizes then return end

		local character = player.Character
		if not character then return end

		for _, partName in ipairs(TARGET_PARTS) do
			local part = character:FindFirstChild(partName)
			if part and part:IsA("BasePart") and originalSizes[partName] then
				part.Size = originalSizes[partName]
				part.CanCollide = true
				part.Massless = false
			end
		end
	end

	local function onCharacterAdded(player: Player, character: Model)
		task.wait(0.5)
		if flags.hitboxEnabled then
			applyHitbox(player)
		end
	end

	-- Initial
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
		connections.Add(state, charConn, "CharacterAdded_" .. player.Name, "Hitbox")
	end)
	connections.Add(state, playerAddedConn, "PlayerAdded", "Hitbox")

	local playerRemovingConn = players.PlayerRemoving:Connect(function(player)
		restoreHitbox(player)
		state.Runtime.hitbox.originalSizes[player] = nil
	end)
	connections.Add(state, playerRemovingConn, "PlayerRemoving", "Hitbox")

	-- Update loop (re-apply if character respawns or scale changes)
	local renderConn = runService.RenderStepped:Connect(function()
		if not flags.hitboxEnabled then
			for player, _ in pairs(state.Runtime.hitbox.originalSizes) do
				restoreHitbox(player)
			end
			return
		end
		for _, player in ipairs(players:GetPlayers()) do
			if player ~= localPlayer and player.Character then
				applyHitbox(player)
			end
		end
	end)
	connections.Add(state, renderConn, "RenderStepped", "Hitbox")

	log.Info("Hitbox", "Initialized")
end

function Hitbox.Unload(state: any): ()
	local rt = state.Runtime.hitbox
	if rt then
		for player, _ in pairs(rt.originalSizes) do
			-- Restore for all tracked players
			pcall(function()
				local character = player.Character
				if character then
					for partName, originalSize in pairs(rt.originalSizes[player]) do
						local part = character:FindFirstChild(partName)
						if part and part:IsA("BasePart") then
							part.Size = originalSize
							part.CanCollide = true
							part.Massless = false
						end
					end
				end
			end)
		end
	end
	state.Connections.ClearModule(state, "Hitbox")
	state.Cleanup.ClearModule(state, "Hitbox")
	state.Runtime.hitbox = nil
end

return Hitbox