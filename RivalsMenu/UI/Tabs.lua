--!strict
--[=[
	UI.Tabs — Populates all tabs with controls bound to State.Flags
	Each control flips the flag and calls feature callbacks
]=]

local Tabs = {}

function Tabs.Init(state: any): ()
	local pages = state.Pages.GetTab
	local flags = state.Flags
	local config = state.Config
	local keybind = state.Keybind
	local log = state.Log

	-- Helper to create bound toggle
	local function bindToggle(tab, flagName, title, desc, section, callback)
		local toggle = tab:Toggle({
			Title = title,
			Desc = desc,
			Value = flags[flagName],
			Callback = function(value)
				flags[flagName] = value
				if callback then callback(value) end
				config.Save(state)
			end,
		})
		return toggle
	end

	local function bindSlider(tab, flagName, title, desc, min, max, default, step, callback)
		local slider = tab:Slider({
			Title = title,
			Desc = desc,
			Step = step,
			Value = { Min = min, Max = max, Default = flags[flagName] or default },
			Callback = function(value)
				flags[flagName] = value
				if callback then callback(value) end
				config.Save(state)
			end,
		})
		return slider
	end

	local function bindDropdown(tab, flagName, title, desc, values, callback)
		local dropdown = tab:Dropdown({
			Title = title,
			Desc = desc,
			Values = values,
			Value = flags[flagName],
			Callback = function(value)
				flags[flagName] = value
				if callback then callback(value) end
				config.Save(state)
			end,
		})
		return dropdown
	end

	local function bindColorpicker(tab, flagName, title, desc, callback)
	local picker = tab:Colorpicker({
		Title = title,
		Desc = desc,
		Default = { Color = flags[flagName], Transparency = 0 },
		Callback = function(color)
			flags[flagName] = color.Color or color
			if callback then callback(flags[flagName]) end
			config.Save(state)
		end,
	})
	return picker
end

	local function bindKeybind(tab, flagName, title, desc, defaultKey, callback)
		local kb = tab:Keybind({
			Title = title,
			Desc = desc,
			Value = flags[flagName] or defaultKey,
			Callback = function(key)
				flags[flagName] = key
				if callback then callback(key) end
				config.Save(state)
			end,
		})
		return kb
	end

	local function bindInput(tab, flagName, title, desc, placeholder, callback)
		local input = tab:Input({
			Title = title,
			Desc = desc,
			Value = flags[flagName] or "",
			Placeholder = placeholder,
			Callback = function(value)
				flags[flagName] = value
				if callback then callback(value) end
				config.Save(state)
			end,
		})
		return input
	end

	-- ==================== AIM TAB ====================
	local aimTab = pages(state, "Aim")
	if aimTab then
		-- Aimbot Section
		local aimbotSec = aimTab:Section({ Title = "Aimbot", TextSize = 18 })
		aimbotSec:Space()

		bindToggle(aimTab, "aimbotEnabled", "Enabled", "Master toggle for aimbot", nil, function(v)
			log.Info("UI", "Aimbot %s", v and "enabled" or "disabled")
		end)

		bindDropdown(aimTab, "aimbotMode", "Lock Mode", "How aimbot moves camera", { "Camera", "MouseMoveRel", "MouseMoveAbs" })
		bindDropdown(aimTab, "aimbotLockPart", "Lock Part", "Body part to aim at", { "Head", "HumanoidRootPart", "UpperTorso" })
		bindDropdown(aimTab, "aimbotTargetMode", "Target Priority", "How to select target", { "ClosestToCrosshair", "ClosestDistance", "LowestHP", "Threat" })

		bindSlider(aimTab, "aimbotFOV", "FOV (pixels)", "Field of view radius", 10, 500, 180, 5)
		bindSlider(aimTab, "aimbotSmoothing", "Smoothing", "Smoothing factor (0 = instant)", 0, 1, 0.15, 0.01)

		aimbotSec:Space()
		bindToggle(aimTab, "aimbotTeamCheck", "Team Check", "Ignore teammates")
		bindToggle(aimTab, "aimbotAliveCheck", "Alive Check", "Ignore dead players")
		bindToggle(aimTab, "aimbotWallCheck", "Wall Check", "Only aim at visible targets")

		aimTab:Space()

		-- Silent Aim Section
		local silentSec = aimTab:Section({ Title = "Silent Aim", TextSize = 18 })
		silentSec:Space()

		bindToggle(aimTab, "silentAimEnabled", "Enabled", "Master toggle for silent aim")
		bindDropdown(aimTab, "silentAimMode", "Mode", "Remote (fire Attack) or MouseHook (hook Mouse.Hit)", { "Remote", "MouseHook" })
		bindDropdown(aimTab, "silentAimLockPart", "Lock Part", "Body part to target", { "Head", "HumanoidRootPart", "UpperTorso" })

		bindSlider(aimTab, "silentAimFOV", "FOV (pixels)", "Silent aim FOV radius", 10, 500, 120, 5)
		bindSlider(aimTab, "silentAimHitChance", "Hit Chance (%)", "Probability to redirect shot", 1, 100, 100, 1)

		silentSec:Space()
		bindToggle(aimTab, "silentAimTeamCheck", "Team Check", "Ignore teammates")
		bindToggle(aimTab, "silentAimAliveCheck", "Alive Check", "Ignore dead players")
		bindToggle(aimTab, "silentAimWallCheck", "Wall Check", "Only target visible players")

		aimTab:Space()

		-- Triggerbot Section
		local triggerSec = aimTab:Section({ Title = "Triggerbot", TextSize = 18 })
		triggerSec:Space()

		bindToggle(aimTab, "triggerbotEnabled", "Enabled", "Auto-fire when crosshair on target")
		bindSlider(aimTab, "triggerbotDelay", "Hold Delay (s)", "Delay before firing", 0, 1, 0.05, 0.01)
		bindSlider(aimTab, "triggerbotReleaseDelay", "Release Delay (s)", "Delay between burst shots", 0, 1, 0.02, 0.01)
		bindSlider(aimTab, "triggerbotBurstCount", "Burst Count", "Shots per trigger", 1, 10, 1, 1)
		bindSlider(aimTab, "triggerbotFOV", "FOV (pixels)", "Crosshair proximity radius (0 = disabled)", 0, 50, 5, 1)

		triggerSec:Space()
		bindToggle(aimTab, "triggerbotTeamCheck", "Team Check", "Ignore teammates")
		bindToggle(aimTab, "triggerbotWallCheck", "Wall Check", "Only fire at visible targets")
	end

	-- ==================== VISUALS TAB ====================
	local visTab = pages(state, "Visuals")
	if visTab then
		-- ESP Section
		local espSec = visTab:Section({ Title = "ESP", TextSize = 18 })
		espSec:Space()

		bindToggle(visTab, "espEnabled", "Enabled", "Master ESP toggle")
		bindToggle(visTab, "espBox", "Box", "Draw 3D box around players")
		bindToggle(visTab, "espName", "Name", "Show player name")
		bindToggle(visTab, "espDistance", "Distance", "Show distance in meters")
		bindToggle(visTab, "espHealthBar", "Health Bar", "Vertical health bar")
		bindToggle(visTab, "espHealthText", "Health Text", "Show numeric HP")
		bindToggle(visTab, "espSkeleton", "Skeleton", "Draw bone connections")
		bindToggle(visTab, "espHeadDot", "Head Dot", "Dot on head position")
		bindToggle(visTab, "espWeapon", "Weapon", "Show held weapon name")

		espSec:Space()
		bindToggle(visTab, "espTeamCheck", "Team Check", "Color by team")
		bindToggle(visTab, "espAliveCheck", "Alive Check", "Hide dead players")
		bindSlider(visTab, "espMaxDistance", "Max Distance", "Maximum render distance", 100, 5000, 1000, 50)

		visTab:Space()
		bindColorpicker(visTab, "espColorEnemy", "Enemy Color", "Color for enemy players")
		bindColorpicker(visTab, "espColorTeam", "Team Color", "Color for teammates")
		bindColorpicker(visTab, "espColorVisible", "Visible Color", "Color when visible")
		bindColorpicker(visTab, "espColorOccluded", "Occluded Color", "Color when behind wall")

		visTab:Space()

		-- Chams Section
		local chamsSec = visTab:Section({ Title = "Chams", TextSize = 18 })
		chamsSec:Space()

		bindToggle(visTab, "chamsEnabled", "Enabled", "Highlight-based chams")
		bindColorpicker(visTab, "chamsFillColor", "Fill Color", "Inner color")
		bindColorpicker(visTab, "chamsOutlineColor", "Outline Color", "Outer color")
		bindSlider(visTab, "chamsFillTransparency", "Fill Transparency", "0 = opaque, 1 = invisible", 0, 1, 0.5, 0.05)
		bindSlider(visTab, "chamsOutlineTransparency", "Outline Transparency", "0 = opaque, 1 = invisible", 0, 1, 0, 0.05)

		chamsSec:Space()
		bindToggle(visTab, "chamsTeamCheck", "Team Check", "Ignore teammates")
		bindToggle(visTab, "chamsVisibleOnly", "Visible Only", "Only show when visible (WIP)")

		visTab:Space()

		-- Hitbox Section
		local hbSec = visTab:Section({ Title = "Hitbox Expander", TextSize = 18 })
		hbSec:Space()

		bindToggle(visTab, "hitboxEnabled", "Enabled", "Expand enemy hitboxes")
		bindSlider(visTab, "hitboxHeadScale", "Head Scale", "Head hitbox multiplier", 1, 5, 2.5, 0.1)
		bindSlider(visTab, "hitboxBodyScale", "Body Scale", "Body hitbox multiplier", 1, 3, 1.5, 0.1)
		bindToggle(visTab, "hitboxTeamCheck", "Team Check", "Don't expand teammates")
	end

	-- ==================== MOVEMENT TAB ====================
	local moveTab = pages(state, "Movement")
	if moveTab then
		local moveSec = moveTab:Section({ Title = "Movement", TextSize = 18 })
		moveSec:Space()

		bindToggle(moveTab, "walkSpeedEnabled", "WalkSpeed", "Custom walk speed")
		bindSlider(moveTab, "walkSpeedValue", "Speed", "Walk speed value", 16, 200, 16, 1)

		moveTab:Space()
		bindToggle(moveTab, "jumpPowerEnabled", "JumpPower", "Custom jump power")
		bindSlider(moveTab, "jumpPowerValue", "Power", "Jump power value", 50, 300, 50, 5)

		moveTab:Space()
		bindToggle(moveTab, "flyEnabled", "Fly", "CFrame-based fly (WASD + Space/Ctrl)")
		bindSlider(moveTab, "flySpeed", "Fly Speed", "Flight speed", 10, 300, 50, 5)
		bindKeybind(moveTab, "flyKeyUp", "Fly Up Key", "Key to fly up", "Space")
		bindKeybind(moveTab, "flyKeyDown", "Fly Down Key", "Key to fly down", "LeftControl")

		moveTab:Space()
		bindToggle(moveTab, "noclipEnabled", "Noclip", "Walk through walls")
	end

	-- ==================== MISC TAB ====================
	local miscTab = pages(state, "Misc")
	if miscTab then
		-- Weapon Section
		local weapSec = miscTab:Section({ Title = "Weapon Mods", TextSize = 18 })
		weapSec:Space()

		bindToggle(miscTab, "noRecoilEnabled", "No Recoil", "Remove weapon recoil")
		bindToggle(miscTab, "noSpreadEnabled", "No Spread", "Remove bullet spread")
		bindToggle(miscTab, "rapidFireEnabled", "Rapid Fire", "Increase fire rate")
		bindToggle(miscTab, "infiniteAmmoEnabled", "Infinite Ammo", "Never run out of ammo")
		bindToggle(miscTab, "autoReloadEnabled", "Auto Reload", "Automatically reload when empty")
		bindToggle(miscTab, "autoParryEnabled", "Auto Parry", "Auto-parry katana attacks (WIP)")
		bindSlider(miscTab, "autoParryWindow", "Parry Window (s)", "Timing window for auto-parry", 0.1, 1, 0.3, 0.05)

		miscTab:Space()
		bindToggle(miscTab, "skinChangerEnabled", "Skin Changer", "Apply custom skin")
		bindInput(miscTab, "skinId", "Skin ID", "Asset ID of skin to apply", "Enter skin asset ID")
		bindToggle(miscTab, "unlockAllEnabled", "Unlock All", "Unlock all weapons/skins (WIP)")

		miscTab:Space()

		-- Misc Section
		local miscSec = miscTab:Section({ Title = "Miscellaneous", TextSize = 18 })
		miscSec:Space()

		bindToggle(miscTab, "fpsBoostEnabled", "FPS Boost", "Disable shadows, particles, reduce quality")
		bindToggle(miscTab, "caseFarmEnabled", "Case Farm", "Auto-open cases (WIP)")
		bindToggle(miscTab, "antiAFKEnabled", "Anti-AFK", "Prevent idle kick")
	end

	-- ==================== CONFIG TAB ====================
	local cfgTab = pages(state, "Config")
	if cfgTab then
		local cfgSec = cfgTab:Section({ Title = "Configuration", TextSize = 18 })
		cfgSec:Space()

		-- Profile management
		local profiles = config.GetProfiles(state)
		local currentProfile = config.GetCurrentProfile(state)

		local profileDropdown = cfgTab:Dropdown({
			Title = "Profile",
			Desc = "Select configuration profile",
			Values = profiles,
			Value = currentProfile,
			Callback = function(value)
				config.SetCurrentProfile(state, value)
				config.Load(state, value)
				-- UI refresh would need re-creation; user can re-execute
			end,
		})

		cfgTab:Space()

		local newProfileInput = cfgTab:Input({
			Title = "New Profile Name",
			Placeholder = "Enter profile name",
			Callback = function(value)
				if value and value ~= "" then
					-- Save current as new profile
					config.Save(state, value)
					profileDropdown:Refresh(config.GetProfiles(state))
				end
			end,
		})

		cfgTab:Space()

		cfgTab:Button({
			Title = "Save Current Profile",
			Icon = "save",
			Callback = function()
				config.Save(state)
				Window.GetWindUI(state):Notify({ Title = "Config", Content = "Profile saved", Duration = 3 })
			end,
		})

		cfgTab:Space()

		cfgTab:Button({
			Title = "Load Current Profile",
			Icon = "folder-open",
			Callback = function()
				config.Load(state)
				Window.GetWindUI(state):Notify({ Title = "Config", Content = "Profile loaded", Duration = 3 })
			end,
		})

		cfgTab:Space()

		cfgTab:Button({
			Title = "Delete Current Profile",
			Icon = "trash",
			Color = Color3.fromRGB(255, 70, 70),
			Callback = function()
				if currentProfile ~= "default" then
					config.DeleteProfile(state, currentProfile)
					profileDropdown:Refresh(config.GetProfiles(state))
					Window.GetWindUI(state):Notify({ Title = "Config", Content = "Profile deleted", Duration = 3 })
				end
			end,
		})

		cfgTab:Space()

		-- Unload button
		cfgTab:Button({
			Title = "Unload RivalsMenu",
			Icon = "power",
			Color = Color3.fromRGB(255, 70, 70),
			Justify = "Center",
			Callback = function()
				getgenv().RivalsMenu.Unload()
			end,
		})

		cfgTab:Space()

		cfgTab:Button({
			Title = "Copy Loadstring",
			Icon = "copy",
			Callback = function()
				if setclipboard then
					setclipboard('loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_REPO/RivalsMenu/main/main.lua"))()')
					Window.GetWindUI(state):Notify({ Title = "Config", Content = "Loadstring copied to clipboard", Duration = 3 })
				end
			end,
		})
	end

	log.Info("UI.Tabs", "All tabs populated with controls")
end

function Tabs.Unload(state: any): ()
	-- WindUI handles cleanup on window destroy
end

return Tabs
