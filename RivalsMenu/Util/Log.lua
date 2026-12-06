--!strict
--[=[
	Log — Centralized logging with [RV] prefix, module name, levels
]=]

local Log = {}

export type LogLevel = "Debug" | "Info" | "Warn" | "Error"

const LOG_LEVELS: { [LogLevel]: number } = { Debug = 1, Info = 2, Warn = 3, Error = 4 }
const CURRENT_LEVEL: LogLevel = "Debug"

local function formatTime(): string
	return os.date("%H:%M:%S")
end

local function log(level: LogLevel, moduleName: string, message: string, ...: any)
	if LOG_LEVELS[level] < LOG_LEVELS[CURRENT_LEVEL] then return end
	local args = { ... }
	local formatted = #args > 0 and string.format(message, table.unpack(args)) or message
	local prefix = string.format("[%s] [RV] [%s] [%s]: ", formatTime(), level:upper(), moduleName)
	print(prefix .. formatted)
end

function Log.Debug(moduleName: string, message: string, ...: any): ()
	log("Debug", moduleName, message, ...)
end

function Log.Info(moduleName: string, message: string, ...: any): ()
	log("Info", moduleName, message, ...)
end

function Log.Warn(moduleName: string, message: string, ...: any): ()
	log("Warn", moduleName, message, ...)
end

function Log.Error(moduleName: string, message: string, ...: any): ()
	log("Error", moduleName, message, ...)
end

function Log.Init(state: any): ()
	state.Log = Log
end

function Log.Unload(state: any): ()
	state.Log = nil
end

return Log