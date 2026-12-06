--!strict
--[=[
	GameData — Rivals-specific data. EVERY VALUE MUST BE VERIFIED IN-GAME.
	Source format: { value, source = "how verified", confidence = "HIGH|MEDIUM|LOW" }
	-- VERIFY tags mark values that need in-game confirmation.
]=]

local GameData = {}

export type RemoteData = { path: string, args: { any }?, source: string, confidence: string }
export type WeaponData = { hitscan: boolean, velocity: number?, firerate: number?, spread: number?, recoil: number?, source: string, confidence: string }
export type CharacterData = { lockParts: { string }, hitboxParts: { string }, forceFieldDuration: number, source: string, confidence: string }
export type MeleeData = { parryWindow: number, parryRemote: string?, source: string, confidence: string }
export type ExecutorData = { drawing: boolean, hookmetamethod: boolean, cloneref: boolean, identifyexecutor: boolean }

--[[
	REMOTES
	From LuhAim.lua:36 and RSA.lua:40 — both fire ReplicatedStorage.Remotes.Attack with targetHead
	-- VERIFY: Exact remote path, argument structure, rate limits, server validation
]]
const Remotes: { [string]: RemoteData } = {
	Attack = {
		path = "ReplicatedStorage.Remotes.Attack", -- VERIFY
		args = { "targetPart" }, -- VERIFY: expects BasePart (Head/HumanoidRootPart)
		source = "LuhAim.lua:36, RSA.lua:40",
		confidence = "LOW",
	},
	-- Reload = { path = "VERIFY", args = {}, source = "", confidence = "UNKNOWN" },
	-- WeaponSwitch = { path = "VERIFY", args = {}, source = "", confidence = "UNKNOWN" },
	-- Parry = { path = "VERIFY", args = {}, source = "", confidence = "UNKNOWN" },
}

--[[
	WEAPONS
	LuhAim/RSA assume hitscan (no velocity compensation). Exunys Aimbot-V3 has configurable bullet speed.
	-- VERIFY: Per-weapon hitscan vs projectile, bullet velocity, fire rate, spread, recoil
]]
const Weapons: { [string]: WeaponData } = {
	-- Example structure — fill after verification
	-- ["AK47"] = { hitscan = true, velocity = nil, firerate = 600, spread = 0, recoil = 0, source = "", confidence = "UNKNOWN" },
	-- ["M4A1"] = { hitscan = true, velocity = nil, firerate = 750, spread = 0, recoil = 0, source = "", confidence = "UNKNOWN" },
	-- ["AWP"] = { hitscan = true, velocity = nil, firerate = 40, spread = 0, recoil = 0, source = "", confidence = "UNKNOWN" },
	-- ["Deagle"] = { hitscan = true, velocity = nil, firerate = 250, spread = 0, recoil = 0, source = "", confidence = "UNKNOWN" },
	-- ["Katana"] = { hitscan = false, velocity = 0, firerate = 0, spread = 0, recoil = 0, source = "", confidence = "UNKNOWN" },
}

--[[
	CHARACTER
	Standard R15 rig. LuhAim/RSA use HumanoidRootPart for distance, Head for aim.
	Exunys uses configurable LockPart (default "Head").
	-- VERIFY: Exact part names in Rivals (may have custom hitboxes)
]]
const Character: CharacterData = {
	lockParts = { "Head", "HumanoidRootPart", "UpperTorso" }, -- VERIFY
	hitboxParts = {
		"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso",
		"LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
		"LeftHand", "RightHand",
		"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
		"LeftFoot", "RightFoot",
	}, -- VERIFY
	forceFieldDuration = 3, -- VERIFY: Spawn forcefield duration in seconds
	source = "Standard R15 + LuhAim/RSA/Exunys patterns",
	confidence = "MEDIUM",
}

--[[
	MELEE / KATANA
	No public data exists. All values are placeholders.
	-- VERIFY: Parry window (animation frame), parry remote, katana hitbox, lunge distance
]]
const Melee: MeleeData = {
	parryWindow = 0.3, -- VERIFY: Seconds
	parryRemote = "VERIFY", -- VERIFY: Remote path
	source = "Unknown — no public scripts implement auto-parry",
	confidence = "UNKNOWN",
}

--[[
	ANTI-CHEAT
	No public bypasses documented.
	-- VERIFY: Client checks (WalkSpeed, JumpPower, Camera manipulation), server validation, remote rate limits
]]
const AntiCheat = {
	knownChecks = {
		-- "WalkSpeed", "JumpPower", "CameraManipulation", "RemoteSpam"
	}, -- VERIFY
	hookedFunctions = { "hookmetamethod", "getrawmetatable", "Drawing", "cloneref" },
}

--[[
	EXECUTOR CAPABILITIES
	Target: Solara, Delta, Wave. All support required APIs.
]]
const Executors: { [string]: ExecutorData } = {
	Solara = { drawing = true, hookmetamethod = true, cloneref = true, identifyexecutor = true },
	Delta = { drawing = true, hookmetamethod = true, cloneref = true, identifyexecutor = true },
	Wave = { drawing = true, hookmetamethod = true, cloneref = true, identifyexecutor = true },
}

function GameData.GetRemotes(): { [string]: RemoteData }
	return Remotes
end

function GameData.GetWeapon(name: string): WeaponData?
	return Weapons[name]
end

function GameData.GetAllWeapons(): { [string]: WeaponData }
	return Weapons
end

function GameData.GetCharacterData(): CharacterData
	return Character
end

function GameData.GetMeleeData(): MeleeData
	return Melee
end

function GameData.GetAntiCheatData(): { knownChecks: { string }, hookedFunctions: { string } }
	return AntiCheat
end

function GameData.GetExecutorData(name: string): ExecutorData?
	return Executors[name]
end

return GameData