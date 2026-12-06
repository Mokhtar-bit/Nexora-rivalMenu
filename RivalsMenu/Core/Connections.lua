--!strict
--[=[
	Connections — Tracked connection registry. Add() returns the connection. ClearAll() disconnects everything.
]=]

local Connections = {}

type ConnectionEntry = {
	connection: RBXScriptConnection,
	name: string,
	module: string,
}

function Connections.Init(state: any): ()
	state.Runtime.connections = state.Runtime.connections or {}
	Connections._registry = {} :: { [string]: ConnectionEntry }
end

function Connections.Add(state: any, connection: RBXScriptConnection, name: string, module: string): RBXScriptConnection
	if not connection then
		error("[RV] Connections: Attempted to add nil connection")
	end
	local key = module .. "." .. name
	if Connections._registry[key] then
		Connections._registry[key].connection:Disconnect()
	end
	Connections._registry[key] = { connection = connection, name = name, module = module }
	return connection
end

function Connections.Remove(state: any, name: string, module: string): ()
	local key = module .. "." .. name
	local entry = Connections._registry[key]
	if entry then
		entry.connection:Disconnect()
		Connections._registry[key] = nil
	end
end

function Connections.ClearModule(state: any, module: string): ()
	for key, entry in pairs(Connections._registry) do
		if entry.module == module then
			entry.connection:Disconnect()
			Connections._registry[key] = nil
		end
	end
end

function Connections.ClearAll(state: any): ()
	for _, entry in pairs(Connections._registry) do
		entry.connection:Disconnect()
	end
	Connections._registry = {}
end

function Connections.GetCount(state: any): number
	local count = 0
	for _ in pairs(Connections._registry) do count += 1 end
	return count
end

function Connections.Unload(state: any): ()
	Connections.ClearAll(state)
	Connections._registry = nil
end

return Connections