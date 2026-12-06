--!strict
--[=[
	Keybind — UserInputService.InputBegan handler, per-feature binds, no double-fire
]=]

local Keybind = {}

type KeybindEntry = {
	key: Enum.KeyCode | Enum.UserInputType,
	callback: (inputObject: InputObject, gameProcessed: boolean) -> (),
	name: string,
	module: string,
	hold: boolean,
}

function Keybind.Init(state: any): ()
	state.Runtime.keybinds = state.Runtime.keybinds or {}
	Keybind._registry = {} :: { [string]: KeybindEntry }
	Keybind._pressed = {} :: { [Enum.KeyCode | Enum.UserInputType]: boolean }

	local uis = state.Services.UserInputService

	Keybind._inputBeganConn = uis.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		local key = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
		for _, entry in pairs(Keybind._registry) do
			if entry.key == key then
				if entry.hold then
					if not Keybind._pressed[key] then
						Keybind._pressed[key] = true
						entry.callback(input, gameProcessed)
					end
				else
					entry.callback(input, gameProcessed)
				end
			end
		end
	end)

	Keybind._inputEndedConn = uis.InputEnded:Connect(function(input, _)
		local key = input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode or input.UserInputType
		Keybind._pressed[key] = false
	end)
end

function Keybind.Bind(state: any, name: string, key: Enum.KeyCode | Enum.UserInputType, callback: (inputObject: InputObject, gameProcessed: boolean) -> (), module: string, hold: boolean?): ()
	local fullName = module .. "." .. name
	if Keybind._registry[fullName] then
		warn("[RV] Keybind: Overwriting existing bind " .. fullName)
	end
	Keybind._registry[fullName] = { key = key, callback = callback, name = name, module = module, hold = hold or false }
end

function Keybind.Unbind(state: any, name: string, module: string): ()
	local fullName = module .. "." .. name
	Keybind._registry[fullName] = nil
end

function Keybind.ClearModule(state: any, module: string): ()
	for fullName, entry in pairs(Keybind._registry) do
		if entry.module == module then
			Keybind._registry[fullName] = nil
		end
	end
end

function Keybind.GetKey(state: any, name: string, module: string): Enum.KeyCode | Enum.UserInputType?
	local entry = Keybind._registry[module .. "." .. name]
	return entry and entry.key
end

function Keybind.SetKey(state: any, name: string, module: string, newKey: Enum.KeyCode | Enum.UserInputType): ()
	local entry = Keybind._registry[module .. "." .. name]
	if entry then entry.key = newKey end
end

function Keybind.Unload(state: any): ()
	if Keybind._inputBeganConn then Keybind._inputBeganConn:Disconnect() end
	if Keybind._inputEndedConn then Keybind._inputEndedConn:Disconnect() end
	Keybind._registry = nil
	Keybind._pressed = nil
end

return Keybind