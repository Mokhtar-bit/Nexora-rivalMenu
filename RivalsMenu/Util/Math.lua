--!strict
--[=[
	Math — Shared math utilities (Exunys Aimbot-V3 adapted)
]=]

local Math = {}

function Math.Clamp(value: number, min: number, max: number): number
	return math.max(min, math.min(max, value))
end

function Math.Lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Math.LerpVector3(a: Vector3, b: Vector3, t: number): Vector3
	return a + (b - a) * t
end

function Math.LerpCFrame(a: CFrame, b: CFrame, t: number): CFrame
	return a:Lerp(b, t)
end

-- Exponential smoothing: alpha = 1 - exp(-smooth * dt)
function Math.CalcSmoothingAlpha(smooth: number, dt: number): number
	if smooth <= 0 then return 1 end
	return 1 - math.exp(-smooth * dt)
end

function Math.SmoothCFrame(current: CFrame, target: CFrame, smooth: number, dt: number): CFrame
	local alpha = Math.CalcSmoothingAlpha(smooth, dt)
	return current:Lerp(target, alpha)
end

-- Screen-space distance (pixels)
function Math.ScreenDistance(a: Vector2, b: Vector2): number
	return (a - b).Magnitude
end

-- World-to-screen with visibility check
function Math.WorldToScreen(camera: Camera, worldPos: Vector3): (Vector2, boolean)
	local viewportPos, onScreen = camera:WorldToViewportPoint(worldPos)
	return Vector2.new(viewportPos.X, viewportPos.Y), onScreen
end

-- Get mouse location (Exunys pattern)
function Math.GetMouseLocation(userInputService: UserInputService): Vector2
	return userInputService:GetMouseLocation()
end

-- FOV in pixels to degrees (approximate)
function Math.FOVToDegrees(fovPixels: number, viewportSize: Vector2): number
	local rad = 2 * math.atan((fovPixels / 2) / (viewportSize.Y / 2))
	return math.deg(rad)
end

-- Degrees to FOV pixels
function Math.DegreesToFOV(degrees: number, viewportSize: Vector2): number
	local rad = math.rad(degrees)
	return 2 * (viewportSize.Y / 2) * math.tan(rad / 2)
end

-- Prediction: targetPos + velocity * (distance / bulletSpeed)
function Math.PredictPosition(targetPos: Vector3, targetVelocity: Vector3, bulletSpeed: number, localPos: Vector3): Vector3
	if bulletSpeed <= 0 then return targetPos end
	local distance = (targetPos - localPos).Magnitude
	local timeToTarget = distance / bulletSpeed
	return targetPos + targetVelocity * timeToTarget
end

-- Check if position is visible (wall check)
function Math.IsVisible(camera: Camera, origin: Vector3, targetPos: Vector3, ignoreList: { Instance }): boolean
	local direction = (targetPos - origin).Unit
	local distance = (targetPos - origin).Magnitude
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = ignoreList
	raycastParams.IgnoreWater = true
	local result = workspace:Raycast(origin, direction * distance, raycastParams)
	return result == nil
end

-- Get closest point on ray to point (for prediction visualization)
function Math.ClosestPointOnRay(rayOrigin: Vector3, rayDirection: Vector3, point: Vector3): Vector3
	local t = (point - rayOrigin):Dot(rayDirection)
	return rayOrigin + rayDirection * math.max(0, t)
end

return Math