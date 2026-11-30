--!strict
local BuildConfigs = {}

local RPS = game:GetService('ReplicatedStorage')

BuildConfigs.Walls = {
	Brick = {
		CostPerStud = 5,
		Placeholder = RPS.Assets.Walls.Brick
	}
}

return BuildConfigs
