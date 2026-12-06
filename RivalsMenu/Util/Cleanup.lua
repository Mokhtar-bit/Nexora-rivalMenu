--!strict
--[=[
	Cleanup — Centralized cleanup tracker for connections, drawings, hooks, instances
]=]

local Cleanup = {}

type CleanupEntry = {
	type: "Connection" | "Drawing" | "Hook" | "Instance" | "Function",
	object: any,
	name: string,
	module: string,
}

function Cleanup.Init(state: any): ()
	state.Runtime.cleanup = state.Runtime.cleanup or {}
	Cleanup._registry = {} :: { [string]: CleanupEntry }
end

function Cleanup.Track(state: any, object: any, name: string, module: string, type_: "Connection" | "Drawing" | "Hook" | "Instance" | "Function"): ()
	local key = module .. "." .. name
	if Cleanup._registry[key] then
		Cleanup.Remove(state, name, module)
	end
	Cleanup._registry[key] = { object = object, name = name, module = module, type = type_ }
end

function Cleanup.Remove(state: any, name: string, module: string): ()
	local key = module .. "." .. name
	local entry = Cleanup._registry[key]
	if entry then
		Cleanup._destroy(entry)
		Cleanup._registry[key] = nil
	end
end

function Cleanup.ClearModule(state: any, module: string): ()
	for key, entry in pairs(Cleanup._registry) do
		if entry.module == module then
			Cleanup._destroy(entry)
			Cleanup._registry[key] = nil
		end
	end
end

function Cleanup.ClearAll(state: any): ()
	for _, entry in pairs(Cleanup._registry) do
		Cleanup._destroy(entry)
	end
	Cleanup._registry = {}
end

function Cleanup._destroy(entry: CleanupEntry): ()
	local obj = entry.object
	if not obj then return end
	local ok, err = pcall(function()
		if entry.type == "Connection" then
			obj:Disconnect()
		elseif entry.type == "Drawing" then
			obj.Visible = false
			obj:Remove()
		elseif entry.type == "Hook" then
			-- Hook restoration handled by feature module
		elseif entry.type == "Instance" then
			obj:Destroy()
		elseif entry.type == "Function" then
			obj()
		end
	end)
	if not ok then
		warn("[RV] Cleanup: Failed to destroy " .. entry.module .. "." .. entry.name .. ": " .. tostring(err))
	end
end

function Cleanup.GetCount(state: any): number
	local count = 0
	for _ in pairs(Cleanup._registry) do count += 1 end
	return count
end

function Cleanup.Unload(state: any): ()
	Cleanup.ClearAll(state)
	Cleanup._registry = nil
end

return Cleanup