--!strict
--[=[
	Bootstrap — Early initialization, executor capability detection
]=]

local Bootstrap = {}

type BootstrapState = {
	executor: string,
	capabilities: {
		drawing: boolean,
		hookmetamethod: boolean,
		getrawmetatable: boolean,
		cloneref: boolean,
		identifyexecutor: boolean,
		writefile: boolean,
		readfile: boolean,
		makefolder: boolean,
		isfile: boolean,
		setclipboard: boolean,
		request: boolean,
	},
}

function Bootstrap.Init(state: any): ()
	local caps = {
		drawing = type(Drawing) == "table" and type(Drawing.new) == "function",
		hookmetamethod = type(hookmetamethod) == "function",
		getrawmetatable = type(getrawmetatable) == "function",
		cloneref = type(cloneref) == "function" or type(clonereference) == "function",
		identifyexecutor = type(identifyexecutor) == "function",
		writefile = type(writefile) == "function",
		readfile = type(readfile) == "function",
		makefolder = type(makefolder) == "function",
		isfile = type(isfile) == "function",
		setclipboard = type(setclipboard) == "function",
		request = type(request) == "function" or type(http_request) == "function" or type(syn and syn.request) == "function",
	}

	state.Bootstrap = {
		executor = identifyexecutor and identifyexecutor() or "Unknown",
		capabilities = caps,
	} :: BootstrapState

	for name, ok in pairs(caps) do
		if not ok then
			warn(string.format("[RV] Bootstrap: Missing capability: %s", name))
		end
	end
end

function Bootstrap.Unload(state: any): ()
	state.Bootstrap = nil
end

return Bootstrap