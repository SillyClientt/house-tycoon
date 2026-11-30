--!strict
local BuildUtils = {}

-- bind position to grid
function BuildUtils.BindToGrid(pos: Vector3, gridSize: number): Vector3
	return Vector3.new(
		math.floor(pos.X / gridSize + 0.5) * gridSize,
		pos.Y,
		math.floor(pos.Z / gridSize + 0.5) * gridSize
	)
end

return BuildUtils
