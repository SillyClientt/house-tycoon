--!strict
local BuildServiceClient = {}

local PLS = game:GetService('Players')
local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local UIS = game:GetService('UserInputService')
local CAS = game:GetService('ContextActionService')
local RNS = game:GetService('RunService')

local BLD_CSignals = require(script.Parent.BuildClientSignals)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)

local plr = PLS.LocalPlayer
local mouse = plr:GetMouse()
local camera = WKS.CurrentCamera

local pivot: Vector3?
local drag: Vector3?
local wall: Part?

-- initialize build service client-side
function BuildServiceClient:Init()
	BLD_CSignals.BuildActivated:Connect(function()
		BuildServiceClient:StartTrackingWallBuild()
	end)
end

-- start tracking wall build
function BuildServiceClient:StartTrackingWallBuild()
	pivot = nil
	
	CAS:BindAction('Wall Build', function(Action: string, State: Enum.UserInputState, Input: InputObject)
		if State == Enum.UserInputState.Begin and Input.UserInputType == Enum.UserInputType.MouseButton1 then
			if wall then
				RNS:UnbindFromRenderStep('Wall Building')
			else
				wall = BLD_CONFIGS.Walls.Brick.Placeholder:Clone()
				wall.Anchored = true
				
				pivot = BLD_UTILS.BindToGrid(mouse.Hit.Position, 1)
				drag = pivot
				
				RNS:BindToRenderStep('Wall Building', Enum.RenderPriority.Input.Value + 1, function()
					drag = BLD_UTILS.BindToGrid(mouse.Hit.Position, 1)
					
					local pos = (drag + pivot :: Vector3)/2
					local lookAt = pos + (drag - pivot :: Vector3).Unit
					
					wall.CFrame = CFrame.new(pos, lookAt)
					wall.Size = Vector3.new(1, 9, (drag - pivot :: Vector3).Magnitude)
				end)
			end
		end
	end, false, Enum.UserInputType.MouseButton1)
end

function BuildServiceClient:Click()
	local start = camera.CFrame.Position
	local endPoint = mouse.Hit.Position
	
	local result = WKS:Raycast(start, (endPoint - start)*1.5)
	if result then
		print('fired')
		RPS.Remotes.BuildService.RegisterPoint:FireServer('Wall', result.Position)
	end
end

return BuildServiceClient
