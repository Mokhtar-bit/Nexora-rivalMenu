--!strict
--[=[
	RivalsMenu — Main Entry Point (Executor-Compatible Loader)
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

-- Module loader via HttpGet (executor executes code, returns module table directly)
local function loadModule(path: string)
	local url = BASE_URL .. "/" .. path .. ".lua"
	local success, content = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not success then
		error(string.format("[RV] Bootstrap: Failed to fetch %s: %s", url, content))
	end
	
	local loadSuccess, module = pcall(loadstring(content))
	if not loadSuccess then
		error(string.format("[RV] Bootstrap: loadstring failed for %s: %s", path, module))
	end
	
	return module
end

-- Load all modules in dependency order
print("[RV] Loading modules from: " .. BASE_URL)

local modulesToLoad = {
	"Core/Bootstrap", "Core/State", "Core/Services", "Core/Connections", "Core/Config", "Core/Keybind", "Core/Theme",
	"Util/Log", "Util/Math", "Util/Draw", "Util/Table", "Util/Cleanup",
	"Data/GameData", "Data/Defaults",
	"Features/Aimbot", "Features/SilentAim", "Features/Triggerbot", "Features/ESP", "Features/Chams", "Features/Hitbox", "Features/Movement", "Features/Misc", "Features/Weapon",
	"UI/Window", "UI/Pages", "UI/Tabs",
}

local loaded = {}
for _, path in ipairs(modulesToLoad) do
	local success, result = pcall(loadModule, path)
	if not success then
		print("[RV] FATAL ERROR loading " .. path .. ": " .. tostring(result))
		error(result)
	end
	loaded[path] = result
	print("[RV] Loaded: " .. path)
end

local Bootstrap = loaded["Core/Bootstrap"]
local State = loaded["Core/State"]
local Services = loaded["Core/Services"]
local Connections = loaded["Core/Connections"]
local Config = loaded["Core/Config"]
local Keybind = loaded["Core/Keybind"]
local Theme = loaded["Core/Theme"]
local Log = loaded["Util/Log"]
local Math = loaded["Util/Math"]
local Draw = loaded["Util/Draw"]
local Table = loaded["Util/Table"]
local Cleanup = loaded["Util/Cleanup"]
local GameData = loaded["Data/GameData"]
local Defaults = loaded["Data/Defaults"]

local Aimbot = loaded["Features/Aimbot"]
local SilentAim = loaded["Features/SilentAim"]
local Triggerbot = loaded["Features/Triggerbot"]
local ESP = loaded["Features/ESP"]
local Chams = loaded["Features/Chams"]
local Hitbox = loaded["Features/Hitbox"]
local Movement = loaded["Features/Movement"]
local Misc = loaded["Features/Misc"]
local Weapon = loaded["Features/Weapon"]

local UIWindow = loaded["UI/Window"]
local UIPages = loaded["UI/Pages"]
local UITabs = loaded["UI/Tabs"]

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
