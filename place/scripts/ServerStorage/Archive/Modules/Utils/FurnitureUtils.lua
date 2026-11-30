--!strict
local FurnitureUtils = {}

function FurnitureUtils.GetPosition(
	Position: Vector3,
	Rotation: number
): CFrame
	return CFrame.new(Position)
		* CFrame.Angles(0, math.rad(Rotation), 0)
end

function FurnitureUtils.PlaceFurniture(
	Furniture: Model,
	Position: Vector3,
	Rotation: number
)
	Furniture:PivotTo(
		FurnitureUtils.GetPosition(Position, Rotation)
	)
end

return FurnitureUtils