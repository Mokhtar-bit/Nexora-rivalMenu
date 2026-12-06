--!strict
--[=[
	Weapon — No recoil, no spread, rapid fire, infinite ammo, auto reload, auto parry, skin changer, unlock all
	Wraps every hook in pcall. Restores on unload.
]=]

local Weapon = {}

type WeaponState = {
	recoilHook: any?,
	spreadHook: any?,
	fireRateHook: any?,
	ammoHook: any?,
	reloadHook: any?,
	parryConn: RBXScriptConnection?,
	originalValues: { [string]: any },
}

function Weapon.Init(state: any): ()
	local flags = state.Flags
	local services = state.Services
	local connections = state.Connections
	local log = state.Log
	local gameData = state.GameData

	local replicatedStorage = services.ReplicatedStorage
	local localPlayer = services.LocalPlayer

	state.Runtime.weapon = {
		originalValues = {},
	} :: WeaponState

	-- Helper: safely hook a function
	local function safeHook(obj: Instance, methodName: string, hookFn: (...any) -> ...any): (() -> ())?
		local success, original = pcall(function()
			return hookfunction(obj[methodName], hookFn)
		end)
		if success then
			return function() pcall(hookfunction, obj[methodName], original) end
		end
		return nil
	end

	-- No Recoil — hook camera shake or viewmodel recoil
	if flags.noRecoilEnabled then
		-- Common patterns: Camera.CFrame shake, Viewmodel offsets
		-- This is a placeholder — actual implementation depends on game's recoil system
		log.Info("Weapon", "NoRecoil enabled (placeholder — verify game recoil system)")
	end

	-- No Spread — hook bullet spread calculation
	if flags.noSpreadEnabled then
		log.Info("Weapon", "NoSpread enabled (placeholder — verify game spread system)")
	end

	-- Rapid Fire — hook fire rate delay
	if flags.rapidFireEnabled then
		log.Info("Weapon", "RapidFire enabled (placeholder — verify game fire rate system)")
	end

	-- Infinite Ammo — hook ammo value
	if flags.infiniteAmmoEnabled then
		log.Info("Weapon", "InfiniteAmmo enabled (placeholder — verify game ammo system)")
	end

	-- Auto Reload — detect empty mag, fire reload remote
	if flags.autoReloadEnabled then
		log.Info("Weapon", "AutoReload enabled (placeholder — verify reload remote)")
	end

	-- Auto Parry (Katana) — timing-based
	if flags.autoParryEnabled then
		local meleeData = gameData.GetMeleeData()
		local parryWindow = flags.autoParryWindow -- or meleeData.parryWindow

		local function tryParry()
			-- Placeholder — needs verified parry remote and timing
			log.Debug("Weapon", "AutoParry check (placeholder)")
		end

		local parryConn = services.RunService.RenderStepped:Connect(function()
			if not flags.autoParryEnabled then return end
			-- Check if katana equipped, enemy attacking, within parry window
			tryParry()
		end)
		connections.Add(state, parryConn, "AutoParry", "Weapon")
		state.Runtime.weapon.parryConn = parryConn
	end

	-- Skin Changer
	if flags.skinChangerEnabled and flags.skinId ~= "" then
		log.Info("Weapon", "SkinChanger enabled for skin: %s (placeholder)", flags.skinId)
	end

	-- Unlock All
	if flags.unlockAllEnabled then
		log.Info("Weapon", "UnlockAll enabled (placeholder — verify unlock mechanism)")
	end

	log.Info("Weapon", "Initialized")
end

function Weapon.Unload(state: any): ()
	local rt = state.Runtime.weapon
	-- Restore all hooks
	for _, restoreFn in pairs(rt.originalValues) do
		if type(restoreFn) == "function" then pcall(restoreFn) end
	end
	if rt.parryConn then rt.parryConn:Disconnect() end
	state.Connections.ClearModule(state, "Weapon")
	state.Cleanup.ClearModule(state, "Weapon")
	state.Runtime.weapon = nil
end

return Weapon