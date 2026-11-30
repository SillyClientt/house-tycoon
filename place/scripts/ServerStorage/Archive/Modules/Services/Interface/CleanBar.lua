--!strict
local CleanBar = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local cleanBar = gui:WaitForChild('CleanBar')
local fill = cleanBar:WaitForChild('Fill')
local title = cleanBar:WaitForChild('Title')
local description = cleanBar:WaitForChild('Description')

local tween: Tween
local toggle = false
local lastToggleOn = 0

-- toggle clean bar
local function toggleBar(Toggle: boolean?)
	local last = toggle
	
	if Toggle == nil then
		toggle = not toggle
	else
		toggle = Toggle
	end
	
	if toggle then
		lastToggleOn = os.clock()
	end
	
	if last == toggle then
		return
	end
	
	local size = toggle and UDim2.fromScale(.2, .1) or UDim2.new()
	
	if tween then
		tween:Destroy()
	end
	
	tween = TWS:Create(cleanBar, TweenInfo.new(.3, Enum.EasingStyle.Back), {
		Size = size
	})
	tween:Play()
end

-- initialize clean bar ui
function CleanBar:Init()
	RPS.Remotes.CleanService.UpdateCleanBar.OnClientEvent:Connect(function(Obstacle: string, Percent: number)
		toggleBar(true)
		
		fill.Size = UDim2.fromScale(Percent, 1)
		description.Text = Obstacle == 'Dirt' and 'HOLD OVER DIRT!' or Obstacle == 'Barnacle' and 'CLICK TO REMOVE!' or 'TAP THE LIMBS!'
		title.Text = Obstacle:upper()
		
		if Percent >= 1 then
			toggleBar(false)
		end
	end)
	
	task.spawn(function()
		while true do
			task.wait(1)
			if os.clock() - lastToggleOn > 5 then
				toggleBar(false)
			end
		end
	end)
end

return CleanBar
