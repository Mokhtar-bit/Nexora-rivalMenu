--!strict
--[=[
	Theme — Colors, fonts, sizes for WindUI consistency
]=]

local Theme = {}

export type ThemeData = {
	-- Colors
	background: Color3,
	surface: Color3,
	surfaceHover: Color3,
	border: Color3,
	primary: Color3,
	primaryHover: Color3,
	secondary: Color3,
	accent: Color3,
	text: Color3,
	textMuted: Color3,
	textDisabled: Color3,
	success: Color3,
	warning: Color3,
	error: Color3,
	-- ESP Colors
	espEnemy: Color3,
	espTeam: Color3,
	espVisible: Color3,
	espOccluded: Color3,
	-- Sizes
	cornerRadius: number,
	strokeThickness: number,
	font: Enum.Font,
	fontSize: number,
	-- Animation
	tweenSpeed: number,
}

const DEFAULT_THEME: ThemeData = {
	background = Color3.fromRGB(18, 18, 22),
	surface = Color3.fromRGB(24, 24, 30),
	surfaceHover = Color3.fromRGB(32, 32, 40),
	border = Color3.fromRGB(48, 48, 56),
	primary = Color3.fromRGB(120, 90, 255),
	primaryHover = Color3.fromRGB(140, 115, 255),
	secondary = Color3.fromRGB(60, 60, 72),
	accent = Color3.fromRGB(255, 100, 150),
	text = Color3.fromRGB(235, 235, 240),
	textMuted = Color3.fromRGB(140, 140, 155),
	textDisabled = Color3.fromRGB(80, 80, 95),
	success = Color3.fromRGB(50, 200, 100),
	warning = Color3.fromRGB(255, 180, 50),
	error = Color3.fromRGB(255, 70, 70),
	espEnemy = Color3.fromRGB(255, 50, 50),
	espTeam = Color3.fromRGB(50, 200, 50),
	espVisible = Color3.fromRGB(255, 255, 255),
	espOccluded = Color3.fromRGB(150, 150, 150),
	cornerRadius = 8,
	strokeThickness = 1,
	font = Enum.Font.GothamMedium,
	fontSize = 14,
	tweenSpeed = 0.15,
}

function Theme.Init(state: any): ThemeData
	state.Theme = DEFAULT_THEME
	return DEFAULT_THEME
end

function Theme.Get(state: any): ThemeData
	return state.Theme or DEFAULT_THEME
end

function Theme.SetColor(state: any, key: string, color: Color3): ()
	if state.Theme and state.Theme[key] ~= nil then
		state.Theme[key] = color
	end
end

function Theme.Unload(state: any): ()
	state.Theme = nil
end

return Theme