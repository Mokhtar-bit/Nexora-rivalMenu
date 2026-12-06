--!strict
--[=[
	RivalsMenu — Main Entry Point (Executor-Compatible Loader) - DEBUG VERSION
	Version: 1.0.0
	Loads all modules via HttpGet, initializes state, exposes Unload()
	Toggle Key: Insert
]=]

local VERSION = "1.0.0"

-- Version guard
if getgenv().RivalsMenu and getgenv().RivalsMenu._loaded then
	warn("[RV] Bootstrap: RivalsMenu already loaded. Call Unload() first.")
	return
end

-- Executor check
local executor = identifyexecutor and identifyexecutor() or "Unknown"
local SUPPORTED_EXECUTORS = { "Solara", "Delta", "Wave", "ScriptWare", "Electron", "Fluxus", "Codex" }
local isSupported = false
for _, name in ipairs(SUPPORTED_EXECUTORS) do
	if string.find(string.lower(executor), string.lower(name)) then
		isSupported = true
		break
	end
end
if not isSupported then
	warn(string.format("[RV] Bootstrap: Executor '%s' may not be fully supported. Continuing...", executor))
end

-- ============================================================
-- CONFIGURATION: Set your GitHub raw base URL here
-- ============================================================
local BASE_URL = "https://raw.githubusercontent.com/Mokhtar-bit/Nexora-rivalMenu/main/RivalsMenu"
-- ============================================================

local HttpService = game:GetService("HttpService")

-- Module loader via HttpGet WITH DEBUG
local function loadModule(path: string)
	local url = BASE_URL .. "/" .. path .. ".lua"
	print("[RV] Fetching: " .. url)
	local success, content = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not success then
		error(string.format("[RV] Bootstrap: Failed to fetch %s: %s", url, content))
	end
	print("[RV] Fetched " .. path .. " (" .. #content .. " chars)")
	print("[RV] First 200 chars: " .. string.sub(content, 1, 200))
	
	local loadSuccess, module = pcall(loadstring(content))
	if not loadSuccess then
		error(string.format("[RV] Bootstrap: loadstring failed for %s: %s", path, module))
	end
	print("[RV] loadstring returned: " .. type(module))
	
	local callSuccess, result = pcall(module)
	if not callSuccess then
		error(string.format("[RV] Bootstrap: Module %s error: %s", path, result))
	end
	print("[RV] Module " .. path .. " returned: " .. type(result))
	return result
end

-- Load all modules in dependency order
print("[RV] Loading modules from: " .. BASE_URL)

local Bootstrap = loadModule("Core/Bootstrap")
local State = loadModule("Core/State")
local Services = loadModule("Core/Services")
local Connections = loadModule("Core/Connections")
local Config = loadModule("Core/Config")
local Keybind = loadModule("Core/Keybind")
local Theme = loadModule("Core/Theme")
local Log = loadModule("Util/Log")
local Math = loadModule("Util/Math")
local Draw = loadModule("Util/Draw")
local Table = loadModule("Util/Table")
local Cleanup = loadModule("Util/Cleanup")
local GameData = loadModule("Data/GameData")
local Defaults = loadModule("Data/Defaults")

local Aimbot = loadModule("Features/Aimbot")
local SilentAim = loadModule("Features/SilentAim")
local Triggerbot = loadModule("Features/Triggerbot")
local ESP = loadModule("Features/ESP")
local Chams = loadModule("Features/Chams")
local Hitbox = loadModule("Features/Hitbox")
local Movement = loadModule("Features/Movement")
local Misc = loadModule("Features/Misc")
local Weapon = loadModule("Features/Weapon")

local UIWindow = loadModule("UI/Window")
local UIPages = loadModule("UI/Pages")
local UITabs = loadModule("UI/Tabs")

print("[RV] All modules loaded successfully")

local featureModules = {
	{ name = "Aimbot", module = Aimbot },
	{ name = "SilentAim", module = SilentAim },
	{ name = "Triggerbot", module = Triggerbot },
	{ name = "ESP", module = ESP },
	{ name = "Chams", module = Chams },
	{ name = "Hitbox", module = Hitbox },
	{ name = "Movement", module = Movement },
	{ name = "Misc", module = Misc },
	{ name = "Weapon", module = Weapon },
}

-- Initialize State first
local flags, runtime = State.Init(Defaults.GetAll())

-- Master state table
local masterState = {
	Flags = flags,
	Runtime = runtime,
	Bootstrap = Bootstrap,
	State = State,
	Services = Services,
	Connections = Connections,
	Config = Config,
	Keybind = Keybind,
	Theme = Theme,
	Log = Log,
	Math = Math,
	Draw = Draw,
	Table = Table,
	Cleanup = Cleanup,
	GameData = GameData,
	Defaults = Defaults,
	Aimbot = Aimbot,
	SilentAim = SilentAim,
	Triggerbot = Triggerbot,
	ESP = ESP,
	Chams = Chams,
	Hitbox = Hitbox,
	Movement = Movement,
	Misc = Misc,
	Weapon = Weapon,
	Window = UIWindow,
	Pages = UIPages,
	Tabs = UITabs,
}

-- Initialize core services
Services.Init(masterState)
Connections.Init(masterState)
Log.Init(masterState)
Config.Init(masterState)
Cleanup.Init(masterState)
Keybind.Init(masterState)
Theme.Init(masterState)
Bootstrap.Init(masterState)

-- Load config
Config.LoadProfileList(masterState)
Config.Load(masterState)

-- Initialize features
for _, feat in ipairs(featureModules) do
	if feat.module and feat.module.Init then
		local success, err = xpcall(feat.module.Init, debug.traceback, masterState)
		if not success then
			Log.Error("Bootstrap", "Failed to init Features.%s: %s", feat.name, err)
		else
			Log.Info("Bootstrap", "Features.%s initialized", feat.name)
		end
	end
end

-- Initialize UI
UIWindow.Init(masterState)
UIPages.Init(masterState)
UITabs.Init(masterState)

-- Expose public API
getgenv().RivalsMenu = {
	Version = VERSION,
	State = masterState,
	Services = Services,
	Connections = Connections,
	Config = Config,
	Log = Log,
	Cleanup = Cleanup,
	Window = UIWindow,
	Pages = UIPages,
	Tabs = UITabs,
	Unload = function()
		UITabs.Unload(masterState)
		UIPages.Unload(masterState)
		UIWindow.Unload(masterState)

		for _, feat in ipairs(featureModules) do
			if feat.module and feat.module.Unload then
				local success, err = xpcall(feat.module.Unload, debug.traceback, masterState)
				if not success then
					Log.Error("Bootstrap", "Error unloading Features.%s: %s", feat.name, err)
				end
			end
		end

		Keybind.Unload(masterState)
		Theme.Unload(masterState)
		Bootstrap.Unload(masterState)
		Cleanup.Unload(masterState)
		Config.Unload(masterState)
		Connections.Unload(masterState)
		Services.Unload(masterState)
		Log.Unload(masterState)
		State.Unload(masterState)

		getgenv().RivalsMenu = nil
		Log.Info("Bootstrap", "RivalsMenu unloaded cleanly")
	end,
	_loaded = true,
}

Log.Info("Bootstrap", "RivalsMenu v%s loaded on %s", VERSION, executor)
print("[RV] RivalsMenu v" .. VERSION .. " loaded! Press INSERT to open menu.")
