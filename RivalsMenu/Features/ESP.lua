--!strict
--[=[
	ESP — Drawing API only (no BillboardGuis). Box, name, distance, health bar, skeleton, head dot, held weapon.
	Team check, alive check, distance cap, RenderStepped throttled ~60Hz with accumulator, pooled drawings.
	Adapted from LuhAim/RSA/Exunys patterns.
]=]

local ESP = {}

type ESPObject = {
	box: Drawing?,
	boxOutline: Drawing?,
	nameText: Drawing?,
	distanceText: Drawing?,
	healthBar: Drawing?,
	healthBarOutline: Drawing?,
	healthText: Drawing?,
	headDot: Drawing?,
	weaponText: Drawing?,
	skeletonLines: { Drawing },
	player: Player,
}

type ESPState = {
	objects: { [Player]: ESPObject },
	renderConn: RBXScriptConnection?,
	accumulator: number,
	tickRate: number, -- 1/60 = ~0.01666
}

const SKELETON_CONNECTIONS = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

function ESP.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local drawUtil = state.Draw
	local mathUtil = state.Math
	local tableUtil = state.Table
	local log = state.Log

	local camera = services.Camera
	local players = services.Players
	local localPlayer = services.LocalPlayer

	state.Runtime.esp = {
		objects = {},
		accumulator = 0,
		tickRate = 1/60,
	} :: ESPState

	local function createESPObject(player: Player): ESPObject
		-- Box (Quad for 3D box projection)
		local box = Drawing.new("Quad")
		box.Thickness = 2
		box.Transparency = 1
		box.Filled = false
		box.Visible = false

		local boxOutline = Drawing.new("Quad")
		boxOutline.Thickness = 4
		boxOutline.Transparency = 0.5
		boxOutline.Filled = false
		boxOutline.Visible = false
		boxOutline.Color = Color3.new(0, 0, 0)

		-- Name
		local nameText = Drawing.new("Text")
		nameText.Size = 14
		nameText.Center = true
		nameText.Outline = true
		nameText.OutlineColor = Color3.new(0, 0, 0)
		nameText.Visible = false

		-- Distance
		local distanceText = Drawing.new("Text")
		distanceText.Size = 12
		distanceText.Center = true
		distanceText.Outline = true
		distanceText.OutlineColor = Color3.new(0, 0, 0)
		distanceText.Visible = false

		-- Health bar
		local healthBar = Drawing.new("Line")
		healthBar.Thickness = 3
		healthBar.Transparency = 1
		healthBar.Visible = false

		local healthBarOutline = Drawing.new("Line")
		healthBarOutline.Thickness = 5
		healthBarOutline.Transparency = 0.5
		healthBarOutline.Color = Color3.new(0, 0, 0)
		healthBarOutline.Visible = false

		-- Health text
		local healthText = Drawing.new("Text")
		healthText.Size = 11
		healthText.Center = false
		healthText.Outline = true
		healthText.OutlineColor = Color3.new(0, 0, 0)
		healthText.Visible = false

		-- Head dot
		local headDot = Drawing.new("Circle")
		headDot.Radius = 4
		headDot.Thickness = 1
		headDot.Filled = true
		headDot.Transparency = 1
		headDot.Visible = false

		-- Weapon
		local weaponText = Drawing.new("Text")
		weaponText.Size = 12
		weaponText.Center = true
		weaponText.Outline = true
		weaponText.OutlineColor = Color3.new(0, 0, 0)
		weaponText.Visible = false

		-- Skeleton lines
		local skeletonLines = {}
		for _ in ipairs(SKELETON_CONNECTIONS) do
			local line = Drawing.new("Line")
			line.Thickness = 1.5
			line.Transparency = 1
			line.Visible = false
			table.insert(skeletonLines, line)
		end

		return {
			box = box,
			boxOutline = boxOutline,
			nameText = nameText,
			distanceText = distanceText,
			healthBar = healthBar,
			healthBarOutline = healthBarOutline,
			healthText = healthText,
			headDot = headDot,
			weaponText = weaponText,
			skeletonLines = skeletonLines,
			player = player,
		}
	end

	local function destroyESPObject(obj: ESPObject)
		for _, drawing in pairs(obj) do
			if typeof(drawing) == "table" then
				for _, d in ipairs(drawing) do
					if d and d.Remove then d:Remove() end
				end
			elseif drawing and drawing.Remove then
				drawing:Remove()
			end
		end
	end

	local function getTeamColor(player: Player): Color3
		if player.Team == localPlayer.Team then
			return flags.espColorTeam
		else
			return flags.espColorEnemy
		end
	end

	local function getVisibilityColor(visible: boolean): Color3
		return visible and flags.espColorVisible or flags.espColorOccluded
	end

	local function isValidTarget(player: Player): boolean
		if player == localPlayer then return false end
		local character = player.Character
		if not character then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return false end
		if flags.espAliveCheck and humanoid.Health <= 0 then return false end
		if flags.espTeamCheck and player.Team == localPlayer.Team then return false end
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if not rootPart then return false end
		if flags.espMaxDistance > 0 then
			local dist = (rootPart.Position - localPlayer.Character.HumanoidRootPart.Position).Magnitude
			if dist > flags.espMaxDistance then return false end
		end
		return true
	end

	local function getHeldWeapon(character: Model): string?
		local tool = character:FindFirstChildOfClass("Tool")
		if tool then return tool.Name end
		return nil
	end

	local function updateESPObject(obj: ESPObject, dt: number)
		if not flags.espEnabled then
			-- Hide all
			for _, drawing in pairs(obj) do
				if typeof(drawing) == "table" then
					for _, d in ipairs(drawing) do if d then d.Visible = false end end
				elseif drawing and drawing.Visible ~= nil then
					drawing.Visible = false
				end
			end
			return
		end

		local player = obj.player
		if not isValidTarget(player) then
			for _, drawing in pairs(obj) do
				if typeof(drawing) == "table" then
					for _, d in ipairs(drawing) do if d then d.Visible = false end end
				elseif drawing and drawing.Visible ~= nil then
					drawing.Visible = false
				end
			end
			return
		end

		local character = player.Character
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		local head = character:FindFirstChild("Head")
		if not (character and humanoid and rootPart and head) then return end

		local teamColor = getTeamColor(player)
		local rootPos, rootVis = camera:WorldToViewportPoint(rootPart.Position)
		local headPos, headVis = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
		local legPos, legVis = camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

		if not (rootVis and headVis and legVis) then
			for _, drawing in pairs(obj) do
				if typeof(drawing) == "table" then
					for _, d in ipairs(drawing) do if d then d.Visible = false end end
				elseif drawing and drawing.Visible ~= nil then
					drawing.Visible = false
				end
			end
			return
		end

		-- Box dimensions
		local boxHeight = math.abs(headPos.Y - legPos.Y)
		local boxWidth = boxHeight * 0.5
		local boxX = rootPos.X
		local boxY = (headPos.Y + legPos.Y) / 2

		local visible = rootVis and headVis
		local visColor = getVisibilityColor(visible)

		-- Box
		if flags.espBox then
			obj.box.PointA = Vector2.new(boxX - boxWidth/2, boxY - boxHeight/2)
			obj.box.PointB = Vector2.new(boxX + boxWidth/2, boxY - boxHeight/2)
			obj.box.PointC = Vector2.new(boxX + boxWidth/2, boxY + boxHeight/2)
			obj.box.PointD = Vector2.new(boxX - boxWidth/2, boxY + boxHeight/2)
			obj.box.Color = visColor
			obj.box.Visible = true

			obj.boxOutline.PointA = obj.box.PointA
			obj.boxOutline.PointB = obj.box.PointB
			obj.boxOutline.PointC = obj.box.PointC
			obj.boxOutline.PointD = obj.box.PointD
			obj.boxOutline.Visible = true
		else
			obj.box.Visible = false
			obj.boxOutline.Visible = false
		end

		-- Name
		if flags.espName then
			obj.nameText.Text = player.Name
			obj.nameText.Position = Vector2.new(boxX, boxY - boxHeight/2 - 16)
			obj.nameText.Color = teamColor
			obj.nameText.Visible = true
		else
			obj.nameText.Visible = false
		end

		-- Distance
		if flags.espDistance and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
			local dist = (rootPart.Position - localPlayer.Character.HumanoidRootPart.Position).Magnitude
			obj.distanceText.Text = string.format("%.0fm", dist)
			obj.distanceText.Position = Vector2.new(boxX, boxY + boxHeight/2 + 2)
			obj.distanceText.Color = teamColor
			obj.distanceText.Visible = true
		else
			obj.distanceText.Visible = false
		end

		-- Health bar
		if flags.espHealthBar then
			local healthPct = humanoid.Health / humanoid.MaxHealth
			local barHeight = boxHeight * healthPct
			local barX = boxX - boxWidth/2 - 6
			local barYTop = boxY - boxHeight/2
			local barYBottom = boxY + boxHeight/2

			obj.healthBar.From = Vector2.new(barX, barYBottom)
			obj.healthBar.To = Vector2.new(barX, barYBottom - barHeight)
			obj.healthBar.Color = Color3.fromRGB(255 * (1 - healthPct), 255 * healthPct, 0)
			obj.healthBar.Visible = true

			obj.healthBarOutline.From = Vector2.new(barX, barYTop - 1)
			obj.healthBarOutline.To = Vector2.new(barX, barYBottom + 1)
			obj.healthBarOutline.Visible = true
		else
			obj.healthBar.Visible = false
			obj.healthBarOutline.Visible = false
		end

		-- Health text
		if flags.espHealthText then
			obj.healthText.Text = string.format("%d/%d", humanoid.Health, humanoid.MaxHealth)
			obj.healthText.Position = Vector2.new(boxX + boxWidth/2 + 4, boxY - boxHeight/2)
			obj.healthText.Color = Color3.fromRGB(255, 255, 255)
			obj.healthText.Visible = true
		else
			obj.healthText.Visible = false
		end

		-- Head dot
		if flags.espHeadDot then
			obj.headDot.Position = Vector2.new(headPos.X, headPos.Y)
			obj.headDot.Color = visColor
			obj.headDot.Visible = true
		else
			obj.headDot.Visible = false
		end

		-- Weapon
		if flags.espWeapon then
			local weapon = getHeldWeapon(character)
			if weapon then
				obj.weaponText.Text = weapon
				obj.weaponText.Position = Vector2.new(boxX, boxY + boxHeight/2 + 16)
				obj.weaponText.Color = teamColor
				obj.weaponText.Visible = true
			else
				obj.weaponText.Visible = false
			end
		else
			obj.weaponText.Visible = false
		end

		-- Skeleton
		if flags.espSkeleton then
			for i, conn in ipairs(SKELETON_CONNECTIONS) do
				local part1 = character:FindFirstChild(conn[1])
				local part2 = character:FindFirstChild(conn[2])
				local line = obj.skeletonLines[i]
				if part1 and part2 and line then
					local pos1, vis1 = camera:WorldToViewportPoint(part1.Position)
					local pos2, vis2 = camera:WorldToViewportPoint(part2.Position)
					if vis1 and vis2 then
						line.From = Vector2.new(pos1.X, pos1.Y)
						line.To = Vector2.new(pos2.X, pos2.Y)
						line.Color = visColor
						line.Visible = true
					else
						line.Visible = false
					end
				elseif line then
					line.Visible = false
				end
			end
		else
			for _, line in ipairs(obj.skeletonLines) do
				line.Visible = false
			end
		end
	end

	-- Throttled render loop (~60Hz)
	local renderConn = services.RunService.RenderStepped:Connect(function(dt)
		local rt = state.Runtime.esp
		rt.accumulator += dt
		if rt.accumulator < rt.tickRate then return end
		rt.accumulator = rt.accumulator - rt.tickRate

		-- Update existing
		for player, obj in pairs(rt.objects) do
			if player.Parent == players then
				updateESPObject(obj, dt)
			else
				destroyESPObject(obj)
				rt.objects[player] = nil
			end
		end

		-- Add new players
		for _, player in ipairs(players:GetPlayers()) do
			if player ~= localPlayer and not rt.objects[player] then
				rt.objects[player] = createESPObject(player)
			end
		end
	end)
	connections.Add(state, renderConn, "RenderStepped", "ESP")

	-- Player lifecycle
	local playerAddedConn = players.PlayerAdded:Connect(function(player)
		if player ~= localPlayer then
			state.Runtime.esp.objects[player] = createESPObject(player)
		end
	end)
	connections.Add(state, playerAddedConn, "PlayerAdded", "ESP")

	local playerRemovingConn = players.PlayerRemoving:Connect(function(player)
		local obj = state.Runtime.esp.objects[player]
		if obj then
			destroyESPObject(obj)
			state.Runtime.esp.objects[player] = nil
		end
	end)
	connections.Add(state, playerRemovingConn, "PlayerRemoving", "ESP")

	log.Info("ESP", "Initialized")
end

function ESP.Unload(state: any): ()
	local rt = state.Runtime.esp
	if rt then
		for _, obj in pairs(rt.objects) do
			for _, drawing in pairs(obj) do
				if typeof(drawing) == "table" then
					for _, d in ipairs(drawing) do if d then d:Remove() end end
				elseif drawing and drawing.Remove then
					drawing:Remove()
				end
			end
		end
	end
	state.Connections.ClearModule(state, "ESP")
	state.Cleanup.ClearModule(state, "ESP")
	state.Runtime.esp = nil
end

return ESP