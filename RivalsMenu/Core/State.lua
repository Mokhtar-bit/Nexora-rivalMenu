--!strict
--[=[
	State — Single source of truth for all feature flags and tunables
	NOTHING reads config directly. UI binds to this. Features read from this.
]=]

local State = {}

export type FeatureFlags = {
	-- Aim
	aimbotEnabled: boolean,
	aimbotMode: "Camera" | "MouseMoveRel" | "MouseMoveAbs",
	aimbotLockPart: string,
	aimbotFOV: number,
	aimbotSmoothing: number,
	aimbotTeamCheck: boolean,
	aimbotAliveCheck: boolean,
	aimbotWallCheck: boolean,
	aimbotTargetMode: "ClosestToCrosshair" | "ClosestDistance" | "LowestHP" | "Threat",

	silentAimEnabled: boolean,
	silentAimFOV: number,
	silentAimLockPart: string,
	silentAimTeamCheck: boolean,
	silentAimAliveCheck: boolean,
	silentAimWallCheck: boolean,
	silentAimHitChance: number,
	silentAimMode: "Remote" | "MouseHook",

	triggerbotEnabled: boolean,
	triggerbotDelay: number,
	triggerbotReleaseDelay: number,
	triggerbotBurstCount: number,
	triggerbotFOV: number,
	triggerbotWallCheck: boolean,
	triggerbotTeamCheck: boolean,

	-- Visuals
	espEnabled: boolean,
	espBox: boolean,
	espName: boolean,
	espDistance: boolean,
	espHealthBar: boolean,
	espHealthText: boolean,
	espSkeleton: boolean,
	espHeadDot: boolean,
	espWeapon: boolean,
	espTeamCheck: boolean,
	espAliveCheck: boolean,
	espMaxDistance: number,
	espColorEnemy: Color3,
	espColorTeam: Color3,
	espColorVisible: Color3,
	espColorOccluded: Color3,

	chamsEnabled: boolean,
	chamsFillColor: Color3,
	chamsOutlineColor: Color3,
	chamsFillTransparency: number,
	chamsOutlineTransparency: number,
	chamsTeamCheck: boolean,
	chamsVisibleOnly: boolean,

	hitboxEnabled: boolean,
	hitboxHeadScale: number,
	hitboxBodyScale: number,
	hitboxTeamCheck: boolean,

	-- Movement
	walkSpeedEnabled: boolean,
	walkSpeedValue: number,
	jumpPowerEnabled: boolean,
	jumpPowerValue: number,
	flyEnabled: boolean,
	flySpeed: number,
	flyKeyUp: Enum.KeyCode,
	flyKeyDown: Enum.KeyCode,
	noclipEnabled: boolean,

	-- Weapon
	noRecoilEnabled: boolean,
	noSpreadEnabled: boolean,
	rapidFireEnabled: boolean,
	infiniteAmmoEnabled: boolean,
	autoReloadEnabled: boolean,
	autoParryEnabled: boolean,
	autoParryWindow: number,
	skinChangerEnabled: boolean,
	skinId: string,
	unlockAllEnabled: boolean,

	-- Misc
	fpsBoostEnabled: boolean,
	caseFarmEnabled: boolean,
	antiAFKEnabled: boolean,
}

export type RuntimeState = {
	localPlayer: Player?,
	character: Model?,
	humanoid: Humanoid?,
	rootPart: BasePart?,
	camera: Camera?,
	mouseLocation: Vector2,
	targetPlayer: Player?,
	targetPart: BasePart?,
	connections: { [string]: RBXScriptConnection },
	drawings: { [string]: Drawing },
	hooks: { [string]: any },
}

function State.Init(config: any?): (FeatureFlags, RuntimeState)
	local flags: FeatureFlags = {
		-- Aim defaults (from Exunys Aimbot-V3 + LuhAim/RSA patterns)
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
		espColorEnemy = Color3.fromRGB(255, 50, 50),
		espColorTeam = Color3.fromRGB(50, 200, 50),
		espColorVisible = Color3.fromRGB(255, 255, 255),
		espColorOccluded = Color3.fromRGB(150, 150, 150),

		chamsEnabled = false,
		chamsFillColor = Color3.fromRGB(255, 50, 50),
		chamsOutlineColor = Color3.fromRGB(0, 0, 0),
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
		flyKeyUp = Enum.KeyCode.Space,
		flyKeyDown = Enum.KeyCode.LeftControl,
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

	local runtime: RuntimeState = {
		localPlayer = nil,
		character = nil,
		humanoid = nil,
		rootPart = nil,
		camera = nil,
		mouseLocation = Vector2.zero,
		targetPlayer = nil,
		targetPart = nil,
		connections = {},
		drawings = {},
		hooks = {},
	}

	-- Merge saved config if provided
	if config then
		for k, v in pairs(config) do
			if flags[k] ~= nil then
				flags[k] = v
			end
		end
	end

	state.Flags = flags
	state.Runtime = runtime
	return flags, runtime
end

function State.Unload(state: any): ()
	state.Flags = nil
	state.Runtime = nil
end

return State