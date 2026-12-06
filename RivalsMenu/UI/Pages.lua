--!strict
--[=[
	UI.Pages — Creates main tabs: Aim, Visuals, Movement, Misc, Config
]=]

local Pages = {}

type PagesState = {
	tabs: { [string]: any },
}

function Pages.Init(state: any): ()
	local window = state.Window.GetWindow(state)
	local windUI = state.Window.GetWindUI(state)
	local flags = state.Flags
	local config = state.Config
	local log = state.Log

	if not window then
		log.Error("UI.Pages", "Window not initialized")
		return
	end

	local tabs = {}

	-- Aim Tab
	tabs.Aim = window:Tab({
		Title = "Aim",
		Icon = "crosshair",
		IconColor = Color3.fromRGB(255, 100, 100),
		IconShape = "Square",
		Border = true,
	})

	-- Visuals Tab
	tabs.Visuals = window:Tab({
		Title = "Visuals",
		Icon = "eye",
		IconColor = Color3.fromRGB(100, 200, 255),
		IconShape = "Square",
		Border = true,
	})

	-- Movement Tab
	tabs.Movement = window:Tab({
		Title = "Movement",
		Icon = "move",
		IconColor = Color3.fromRGB(100, 255, 150),
		IconShape = "Square",
		Border = true,
	})

	-- Misc Tab
	tabs.Misc = window:Tab({
		Title = "Misc",
		Icon = "settings",
		IconColor = Color3.fromRGB(255, 200, 100),
		IconShape = "Square",
		Border = true,
	})

	-- Config Tab
	tabs.Config = window:Tab({
		Title = "Config",
		Icon = "file-cog",
		IconColor = Color3.fromRGB(180, 180, 180),
		IconShape = "Square",
		Border = true,
	})

	state.Runtime.ui.tabs = tabs

	-- Store for Tabs.lua to populate
	state.Runtime.pages = tabs

	log.Info("UI.Pages", "Main tabs created")
end

function Pages.GetTab(state: any, name: string): any
	return state.Runtime.pages and state.Runtime.pages[name]
end

function Pages.Unload(state: any): ()
	state.Runtime.pages = nil
end

return Pages