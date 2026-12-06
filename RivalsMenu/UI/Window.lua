--!strict
--[=[
	UI.Window — WindUI window creation, theme, unload button
]=]

local Window = {}

type WindowState = {
	windUI: any,
	window: any,
	tabs: { [string]: any },
}

function Window.Init(state: any): ()
	local flags = state.Flags
	local theme = state.Theme
	local log = state.Log

	-- Load WindUI
	local WindUI
	local success, result = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
	end)
	if not success then
		log.Error("UI.Window", "Failed to load WindUI: %s", result)
		return
	end
	WindUI = result

	state.WindUI = WindUI

	-- Create window
	local window = WindUI:CreateWindow({
		Title = "RivalsMenu",
		Icon = "crosshair",
		Author = "by Void",
		Folder = "RivalsMenu",
		Size = UDim2.fromOffset(600, 480),
		MinSize = Vector2.new(560, 350),
		MaxSize = Vector2.new(900, 600),
		ToggleKey = Enum.KeyCode.Insert,
		Transparent = false,
		Theme = "Dark",
		Resizable = true,
		SideBarWidth = 200,
		BackgroundImageTransparency = 0.42,
		HideSearchBar = true,
		ScrollBarEnabled = true,
	})

	-- Version tag
	window:Tag({
		Title = "v1.0.0",
		Icon = "github",
		Color = Color3.fromHex("#1c1c1c"),
		Border = true,
	})

	-- Unload button in topbar (custom)
	-- WindUI doesn't expose topbar button API directly, so we'll add a tab for config with unload

	state.Runtime.ui = {
		windUI = WindUI,
		window = window,
		tabs = {},
	} :: WindowState

	log.Info("UI.Window", "WindUI window created")
end

function Window.GetWindow(state: any): any
	return state.Runtime.ui and state.Runtime.ui.window
end

function Window.GetWindUI(state: any): any
	return state.Runtime.ui and state.Runtime.ui.windUI
end

function Window.Unload(state: any): ()
	local rt = state.Runtime.ui
	if rt and rt.window then
		rt.window:Destroy()
	end
	state.Runtime.ui = nil
end

return Window