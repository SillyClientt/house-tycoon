--!strict
local Feedback = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local MPS = game:GetService('MarketplaceService')

local FSH_CONFIGS = require(RPS.Modules.Services.FishService.FishConfigs)

local plr = PLS.LocalPlayer :: Player
local mouse = plr:GetMouse()

local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local feedback = gui:WaitForChild('Feedback')

local tween: Tween
local initSize = feedback.Size

-- initialize feedback interface
function Feedback:Init()
	RPS.Remotes.FishService.Feedback.OnClientEvent:Connect(function(Completion)
		if MPS:UserOwnsGamePassAsync(plr.UserId, 1955911642) then
			Completion += 0.1
		end
		
		local least = -1
		local chosen: {Texts: {string}, Color: Color3, Sound: string}
		
		for threshold, data in FSH_CONFIGS.CompletionThresholds do
			if Completion >= threshold and least < threshold then
				chosen = data
				least = threshold
			end
		end
		
		if not chosen then
			return
		end
		
		local msg = chosen.Texts[math.random(1, #chosen.Texts)]
		feedback.Text = msg
		feedback.TextColor3 = chosen.Color
		feedback.Position = UDim2.fromOffset(mouse.X, mouse.Y)
		
		feedback.Size = initSize
		feedback.TextTransparency = 1
		
		if tween then
			tween:Destroy()
		end

		feedback.Visible = true
		
		tween = TWS:Create(feedback, TweenInfo.new(.35, Enum.EasingStyle.Bounce), {Size = UDim2.fromScale(initSize.X.Scale * 1.2, initSize.Y.Scale * 1.2), TextTransparency = 0})
		tween:Play()
		
		local sound = feedback:FindFirstChild(chosen.Sound) :: Sound?
		if sound then
			sound:Play()
		end
		
		tween.Completed:Wait()
		task.wait(1)
		
		feedback.Visible = false
	end)
end

return Feedback
