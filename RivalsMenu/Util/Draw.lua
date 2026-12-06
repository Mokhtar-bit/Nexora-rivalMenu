--!strict
--[=[
	Draw — Drawing API wrapper with pooling, cleanup
]=]

local Draw = {}

type DrawingPool = {
	[Drawing]: { lines: { Drawing }, quads: { Drawing }, circles: { Drawing }, texts: { Drawing }, triangles: { Drawing }, images: { Drawing } },
}

function Draw.Init(state: any): ()
	state.Runtime.drawings = state.Runtime.drawings or {}
	Draw._pools = {
		Line = {} :: { Drawing },
		Quad = {} :: { Drawing },
		Circle = {} :: { Drawing },
		Text = {} :: { Drawing },
		Triangle = {} :: { Drawing },
		Image = {} :: { Drawing },
	}
	Draw._active = {} :: { [string]: Drawing }
end

function Draw.Acquire(state: any, className: "Line" | "Quad" | "Circle" | "Text" | "Triangle" | "Image", key: string): Drawing
	local pool = Draw._pools[className]
	local drawing: Drawing
	if #pool > 0 then
		drawing = table.remove(pool)
	else
		drawing = Drawing.new(className)
	end
	drawing.Visible = false
	Draw._active[key] = drawing
	state.Runtime.drawings[key] = drawing
	return drawing
end

function Draw.Release(state: any, key: string): ()
	local drawing = Draw._active[key]
	if drawing then
		drawing.Visible = false
		drawing:Remove()
		Draw._active[key] = nil
		state.Runtime.drawings[key] = nil
	end
end

function Draw.ReleaseAll(state: any): ()
	for key, drawing in pairs(Draw._active) do
		drawing.Visible = false
		drawing:Remove()
		state.Runtime.drawings[key] = nil
	end
	Draw._active = {}
	-- Return to pools
	for className, pool in pairs(Draw._pools) do
		for _, drawing in ipairs(pool) do
			drawing:Remove()
		end
		table.clear(pool)
	end
end

function Draw.Hide(state: any, key: string): ()
	local drawing = Draw._active[key]
	if drawing then drawing.Visible = false end
end

function Draw.Show(state: any, key: string): ()
	local drawing = Draw._active[key]
	if drawing then drawing.Visible = true end
end

function Draw.SetProperty(state: any, key: string, property: string, value: any): ()
	local drawing = Draw._active[key]
	if drawing then drawing[property] = value end
end

function Draw.Get(state: any, key: string): Drawing?
	return Draw._active[key]
end

function Draw.Unload(state: any): ()
	Draw.ReleaseAll(state)
	Draw._pools = nil
	Draw._active = nil
end

return Draw