--!strict
local Sidebar = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')

local FSH_CONFIGS = require(RPS.Modules.Services.FishService.FishConfigs)

local plr = PLS.LocalPlayer :: Player
local mouse = plr:GetMouse()

local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local sidebar = gui:WaitForChild('Sidebar')

local tweens: {[Instance]: Tween} = {}

local instances = {
	gui:WaitForChild('Store'),
	gui:WaitForChild('Fishclopedia'),
	gui:WaitForChild('Home'),
	gui:WaitForChild('Daily'),
	gui:WaitForChild('Gizmo'),
	gui:WaitForChild('Backpack'),
	gui:WaitForChild('Velvet'),
	gui:WaitForChild('LikeGame'),
	gui:WaitForChild('Order'),
	gui:WaitForChild('Hank')
}

-- initialize sidebar interface
function Sidebar:Init()
	for _, frame in instances do
		frame:GetPropertyChangedSignal('Visible'):Connect(function()
			if frame.Visible then
				for _, child in instances do
					child.Visible = frame == child
				end
			end
		end)
	end
	
	for _, child: typeof(sidebar:WaitForChild('Daily')) in sidebar:GetChildren() do
		if not child:IsA('ImageButton') then
			continue
		end

		local frame = gui:FindFirstChild(child.Name) :: ImageLabel

		child.MouseEnter:Connect(function()
			if tweens[child] then
				tweens[child]:Destroy()
			end

			if tweens[child.Icon] then
				tweens[child.Icon]:Destroy()
			end

			tweens[child] = TWS:Create(child, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Size = UDim2.fromScale(.85,.85)
			})

			tweens[child.Icon] = TWS:Create(child.Icon, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {
				Rotation = 15,
				Size = UDim2.fromScale(.8,.8)
			})

			tweens[child]:Play()
			tweens[child.Icon]:Play()
		end)

		child.MouseLeave:Connect(function()
			if tweens[child] then
				tweens[child]:Destroy()
			end

			if tweens[child.Icon] then
				tweens[child.Icon]:Destroy()
			end

			tweens[child] = TWS:Create(child, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Size = UDim2.fromScale(.7,.7)
			})

			tweens[child.Icon] = TWS:Create(child.Icon, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), {
				Rotation = 0,
				Size = UDim2.fromScale(.6,.6)
			})

			tweens[child]:Play()
			tweens[child.Icon]:Play()
		end)

		child.MouseButton1Click:Connect(function()
			frame.Visible = not frame.Visible
		end)
	end
end

return Sidebar
