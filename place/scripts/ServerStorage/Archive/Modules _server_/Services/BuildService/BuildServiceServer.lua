--!strict
local BuildServiceService = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local registeredPoints: {[Player]: Vector3} = {}

function BuildServiceService:Init()
	PLS.PlayerRemoving:Connect(function(Player: Player)
		registeredPoints[Player] = nil
	end)
	
	RPS.Remotes.BuildService.RegisterPoint.OnServerEvent:Connect(function(Player, Type: string, Position: Vector3)
		print('received')
		BuildServiceService:RegisterPoint(Player, Type, Position)
	end)
end

-- register a building structure (wall, floor, roof)
function BuildServiceService:RegisterPoint(Player: Player, Type: string, Position: Vector3)
	local start = registeredPoints[Player]
	local endPoint: Vector3? = start and Position
	print(start, endPoint, Position, Type)

	if endPoint then
		local part = Instance.new('Part')
		part.Parent = workspace
		
		local distance = start + endPoint
		part.Position = (distance)/2
		part.Size = Vector3.new((start - endPoint).Magnitude, 10, (start - endPoint).Magnitude)
		
		part.Anchored = true
		
		print(part)
		registeredPoints[Player] = nil
	else
		registeredPoints[Player] = Position
	end
end

return BuildServiceService
