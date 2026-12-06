--!strict
--[=[
	Config — JSON persistence with schema validation, named profiles, writefile/readfile
]=]

local Config = {}

local HttpService = game:GetService("HttpService")

export type ConfigSchema = {
	version: number,
	profile: string,
	flags: { [string]: any },
}

const CONFIG_FOLDER = "RivalsMenu"
const CONFIG_FILE = "config.json"
const PROFILES_FOLDER = "profiles"
const CURRENT_SCHEMA_VERSION = 1

const REQUIRED_FLAGS: { [string]: any } = {
	aimbotEnabled = false,
	aimbotMode = "Camera",
	aimbotLockPart = "Head",
	aimbotFOV = 180,
	aimbotSmoothing = 0.15,
	aimbotTeamCheck = true,
	aimbotAliveCheck = true,
	aimbotWallCheck = true,
	aimbotTargetMode = "ClosestToCrosshair",
	silentAimEnabled = false,
	silentAimFOV = 120,
	silentAimLockPart = "Head",
	silentAimTeamCheck = true,
	silentAimAliveCheck = true,
	silentAimWallCheck = true,
	silentAimHitChance = 100,
	silentAimMode = "Remote",
	triggerbotEnabled = false,
	triggerbotDelay = 0.05,
	triggerbotReleaseDelay = 0.02,
	triggerbotBurstCount = 1,
	triggerbotFOV = 5,
	triggerbotWallCheck = true,
	triggerbotTeamCheck = true,
	espEnabled = false,
	espBox = true,
	espName = true,
	espDistance = true,
	espHealthBar = true,
	espHealthText = false,
	espSkeleton = false,
	espHeadDot = false,
	espWeapon = true,
	espTeamCheck = true,
	espAliveCheck = true,
	espMaxDistance = 1000,
	espColorEnemy = { r = 255, g = 50, b = 50 },
	espColorTeam = { r = 50, g = 200, b = 50 },
	espColorVisible = { r = 255, g = 255, b = 255 },
	espColorOccluded = { r = 150, g = 150, b = 150 },
	chamsEnabled = false,
	chamsFillColor = { r = 255, g = 50, b = 50 },
	chamsOutlineColor = { r = 0, g = 0, b = 0 },
	chamsFillTransparency = 0.5,
	chamsOutlineTransparency = 0,
	chamsTeamCheck = true,
	chamsVisibleOnly = false,
	hitboxEnabled = false,
	hitboxHeadScale = 2.5,
	hitboxBodyScale = 1.5,
	hitboxTeamCheck = true,
	walkSpeedEnabled = false,
	walkSpeedValue = 16,
	jumpPowerEnabled = false,
	jumpPowerValue = 50,
	flyEnabled = false,
	flySpeed = 50,
	flyKeyUp = "Space",
	flyKeyDown = "LeftControl",
	noclipEnabled = false,
	noRecoilEnabled = false,
	noSpreadEnabled = false,
	rapidFireEnabled = false,
	infiniteAmmoEnabled = false,
	autoReloadEnabled = false,
	autoParryEnabled = false,
	autoParryWindow = 0.3,
	skinChangerEnabled = false,
	skinId = "",
	unlockAllEnabled = false,
	fpsBoostEnabled = false,
	caseFarmEnabled = false,
	antiAFKEnabled = false,
}

local function ensureFolders()
	if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
	if not isfolder(CONFIG_FOLDER .. "/" .. PROFILES_FOLDER) then makefolder(CONFIG_FOLDER .. "/" .. PROFILES_FOLDER) end
end

local function color3ToTable(c: Color3): { r: number, g: number, b: number }
	return { r = math.floor(c.R * 255), g = math.floor(c.G * 255), b = math.floor(c.B * 255) }
end

local function tableToColor3(t: { r: number, g: number, b: number }): Color3
	return Color3.fromRGB(t.r, t.g, t.b)
end

local function serializeFlags(flags: { [string]: any }): { [string]: any }
	local out = {}
	for k, v in pairs(flags) do
		if typeof(v) == "Color3" then
			out[k] = color3ToTable(v)
		elseif typeof(v) == "EnumItem" then
			out[k] = v.Name
		else
			out[k] = v
		end
	end
	return out
end

local function deserializeFlags(data: { [string]: any }, defaults: { [string]: any }): { [string]: any }
	local out = {}
	for k, defaultVal in pairs(defaults) do
		local v = data[k]
		if v == nil then
			out[k] = defaultVal
		elseif typeof(defaultVal) == "Color3" and type(v) == "table" and v.r and v.g and v.b then
			out[k] = tableToColor3(v)
		elseif typeof(defaultVal) == "EnumItem" and type(v) == "string" then
			out[k] = Enum.KeyCode[v] or Enum.UserInputType[v] or defaultVal
		else
			out[k] = v
		end
	end
	return out
end

function Config.Init(state: any): ()
	ensureFolders()
	state.Config = {
		currentProfile = "default",
		profiles = { "default" },
	}
end

function Config.Save(state: any, profileName: string?): boolean
	local profile = profileName or state.Config.currentProfile
	local flags = state.Flags
	local data: ConfigSchema = {
		version = CURRENT_SCHEMA_VERSION,
		profile = profile,
		flags = serializeFlags(flags),
	}
	local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not success then
		warn("[RV] Config: Failed to encode: " .. tostring(encoded))
		return false
	end
	local path = CONFIG_FOLDER .. "/" .. PROFILES_FOLDER .. "/" .. profile .. ".json"
	local writeSuccess, err = pcall(writefile, path, encoded)
	if not writeSuccess then
		warn("[RV] Config: Failed to write " .. path .. ": " .. tostring(err))
		return false
	end
	-- Update profile list
	if not table.find(state.Config.profiles, profile) then
		table.insert(state.Config.profiles, profile)
	end
	Config.SaveProfileList(state)
	return true
end

function Config.Load(state: any, profileName: string?): boolean
	local profile = profileName or state.Config.currentProfile
	local path = CONFIG_FOLDER .. "/" .. PROFILES_FOLDER .. "/" .. profile .. ".json"
	if not isfile(path) then
		warn("[RV] Config: Profile not found: " .. profile)
		return false
	end
	local success, content = pcall(readfile, path)
	if not success then
		warn("[RV] Config: Failed to read: " .. tostring(content))
		return false
	end
	local decodeSuccess, data = pcall(HttpService.JSONDecode, HttpService, content)
	if not decodeSuccess then
		warn("[RV] Config: Failed to decode: " .. tostring(data))
		return false
	end
	if data.version ~= CURRENT_SCHEMA_VERSION then
		warn("[RV] Config: Schema version mismatch (expected " .. CURRENT_SCHEMA_VERSION .. ", got " .. tostring(data.version) .. ")")
	end
	local flags = deserializeFlags(data.flags or {}, REQUIRED_FLAGS)
	for k, v in pairs(flags) do
		if state.Flags[k] ~= nil then
			state.Flags[k] = v
		end
	end
	state.Config.currentProfile = profile
	return true
end

function Config.SaveProfileList(state: any): ()
	local path = CONFIG_FOLDER .. "/profiles.json"
	local data = { profiles = state.Config.profiles, current = state.Config.currentProfile }
	local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if success then pcall(writefile, path, encoded) end
end

function Config.LoadProfileList(state: any): ()
	local path = CONFIG_FOLDER .. "/profiles.json"
	if isfile(path) then
		local success, content = pcall(readfile, path)
		if success then
			local decodeSuccess, data = pcall(HttpService.JSONDecode, HttpService, content)
			if decodeSuccess and data.profiles then
				state.Config.profiles = data.profiles
				state.Config.currentProfile = data.current or "default"
			end
		end
	end
end

function Config.DeleteProfile(state: any, profileName: string): boolean
	if profileName == "default" then return false end
	local path = CONFIG_FOLDER .. "/" .. PROFILES_FOLDER .. "/" .. profileName .. ".json"
	if isfile(path) then
		local success = pcall(delfile, path)
		if success then
			local idx = table.find(state.Config.profiles, profileName)
			if idx then table.remove(state.Config.profiles, idx) end
			if state.Config.currentProfile == profileName then
				state.Config.currentProfile = "default"
			end
			Config.SaveProfileList(state)
			return true
		end
	end
	return false
end

function Config.GetProfiles(state: any): { string }
	return state.Config.profiles
end

function Config.GetCurrentProfile(state: any): string
	return state.Config.currentProfile
end

function Config.SetCurrentProfile(state: any, profileName: string): boolean
	if table.find(state.Config.profiles, profileName) then
		state.Config.currentProfile = profileName
		Config.SaveProfileList(state)
		return true
	end
	return false
end

function Config.Unload(state: any): ()
	Config.Save(state)
	state.Config = nil
end

return Config