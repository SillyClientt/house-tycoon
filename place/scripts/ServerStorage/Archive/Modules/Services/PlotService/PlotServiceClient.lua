--!strict
local PlotServiceClient = {}
	
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService("Workspace")
local PLS = game:GetService('Players')
local CLS = game:GetService('CollectionService')

local plr = PLS.LocalPlayer :: Player

-- initialize plot service client-side
function PlotServiceClient:Init()
	
end

return PlotServiceClient
