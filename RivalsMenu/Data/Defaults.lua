--!strict
--[=[
	Defaults — Default configuration values for Config schema validation
]=]

local Defaults = {}

const DEFAULTS = {
	-- Aim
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

	-- Visuals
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

	-- Movement
	walkSpeedEnabled = false,
	walkSpeedValue = 16,
	jumpPowerEnabled = false,
	jumpPowerValue = 50,
	flyEnabled = false,
	flySpeed = 50,
	flyKeyUp = "Space",
	flyKeyDown = "LeftControl",
	noclipEnabled = false,

	-- Weapon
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

	-- Misc
	fpsBoostEnabled = false,
	caseFarmEnabled = false,
	antiAFKEnabled = false,
}

function Defaults.GetAll(): { [string]: any }
	return DEFAULTS
end

function Defaults.Get(key: string): any
	return DEFAULTS[key]
end

function Defaults.GetCategory(category: string): { [string]: any }
	local out = {}
	local prefix = category .. "_"
	for k, v in pairs(DEFAULTS) do
		if string.sub(k, 1, #prefix) == prefix or (category == "aim" and (string.find(k, "aimbot") or string.find(k, "silentAim") or string.find(k, "triggerbot"))) then
			out[k] = v
		elseif category == "visuals" and (string.find(k, "esp") or string.find(k, "chams") or string.find(k, "hitbox")) then
			out[k] = v
		elseif category == "movement" and (string.find(k, "walkSpeed") or string.find(k, "jumpPower") or string.find(k, "fly") or string.find(k, "noclip")) then
			out[k] = v
		elseif category == "weapon" and (string.find(k, "noRecoil") or string.find(k, "noSpread") or string.find(k, "rapidFire") or string.find(k, "infiniteAmmo") or string.find(k, "autoReload") or string.find(k, "autoParry") or string.find(k, "skin") or string.find(k, "unlockAll")) then
			out[k] = v
		elseif category == "misc" and (string.find(k, "fpsBoost") or string.find(k, "caseFarm") or string.find(k, "antiAFK")) then
			out[k] = v
		end
	end
	return out
end

return Defaults