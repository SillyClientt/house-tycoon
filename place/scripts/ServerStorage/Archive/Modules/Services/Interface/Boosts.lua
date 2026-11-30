--!strict
local Boosts = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui
local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local boostsFrame = gui:WaitForChild('Boosts')

-- initialize boosts interface
function Boosts:Init()
	task.spawn(function()
		while true do
			task.wait(5)
			
			local activeBoosts = RPS.Remotes.FishService.GetBoosts:InvokeServer()
			
			for _, child in boostsFrame:GetChildren() do
				if not child:IsA('ImageButton') then
					continue
				end
				
				child.Visible = table.find(activeBoosts, child.Name) ~= nil
			end
		end
	end)
end

return Boosts
