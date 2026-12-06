--!strict
--[=[
	Table — Table utilities
]=]

local Table = {}

function Table.DeepCopy<T>(original: T): T
	local copy
	if type(original) == "table" then
		copy = {}
		for k, v in pairs(original) do
			copy[Table.DeepCopy(k)] = Table.DeepCopy(v)
		end
		setmetatable(copy, getmetatable(original))
	else
		copy = original
	end
	return copy
end

function Table.Merge<T>(target: T, source: T): T
	for k, v in pairs(source) do
		if type(v) == "table" and type(target[k]) == "table" then
			Table.Merge(target[k], v)
		else
			target[k] = v
		end
	end
	return target
end

function Table.Find<T>(tbl: { T }, predicate: (T) -> boolean): (T?, number?)
	for i, v in ipairs(tbl) do
		if predicate(v) then return v, i end
	end
	return nil, nil
end

function Table.Filter<T>(tbl: { T }, predicate: (T) -> boolean): { T }
	local out = {}
	for _, v in ipairs(tbl) do
		if predicate(v) then table.insert(out, v) end
	end
	return out
end

function Table.Map<T, U>(tbl: { T }, mapper: (T) -> U): { U }
	local out = {}
	for _, v in ipairs(tbl) do
		table.insert(out, mapper(v))
	end
	return out
end

function Table.Clear(tbl: { [any]: any }): ()
	for k in pairs(tbl) do tbl[k] = nil end
end

function Table.Count(tbl: { [any]: any }): number
	local count = 0
	for _ in pairs(tbl) do count += 1 end
	return count
end

function Table.Keys(tbl: { [any]: any }): { any }
	local keys = {}
	for k in pairs(tbl) do table.insert(keys, k) end
	return keys
end

function Table.Values(tbl: { [any]: any }): { any }
	local values = {}
	for _, v in pairs(tbl) do table.insert(values, v) end
	return values
end

return Table