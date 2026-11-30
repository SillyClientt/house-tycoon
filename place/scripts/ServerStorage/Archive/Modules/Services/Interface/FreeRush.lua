--!strict
local FreeRush = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')

local FSH_CONFIGS = require(RPS.Modules.Services.FishService.FishConfigs)
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)
local DAT_Client = require(RPS.Modules.Packages.DataService).client

local plr = PLS.LocalPlayer :: Player
local mouse = plr:GetMouse()

local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local freeRush = gui:WaitForChild('FreeRush')
local timer = freeRush:WaitForChild('Timer'):WaitForChild('Amount')

local initSize = freeRush.Size

local tweens: {[Instance]: Tween} = {}

-- rotate button on hover
local function addButtonEffect(Button: TextButton)
	local colors = {
		Hover = Button:GetAttribute('Hover'),
		Neutral = Button:GetAttribute('Neutral')
	}

	local size = Button.Size

	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
			Rotation = -3,
			Size = UDim2.fromScale(size.X.Scale * 1.1,size.Y.Scale * 1.1),
			BackgroundColor3 = colors.Hover
		})
		tweens[Button] = tween
		tween:Play()
	end)
	Button.MouseLeave:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {
			Rotation = 0,
			Size = size,
			BackgroundColor3 = colors.Neutral
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- show free rush frane
local function show()
	freeRush.Size = UDim2.new()
	freeRush.Visible = true

	local tween = TWS:Create(freeRush, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {Size = initSize})
	tween:Play()
end

-- initialize free rush interface
function FreeRush:Init()
	local onboardingTutorial = DAT_Client:get('OnboardingTutorial')
	if onboardingTutorial.Finished then
		show()
	end

	DAT_Client:getChangedSignal('OnboardingTutorial'):Connect(function(NewData)
		if NewData.Finished then
			show()
		end
	end)
	
	addButtonEffect(freeRush)
	
	if DAT_Client:get('ClaimedFreeShellRush') then
		freeRush.Size = UDim2.fromScale(0,0)
		freeRush.Visible = false
	end
	
	RPS.Remotes.RewardService.UpdateFreeRushTimer.OnClientEvent:Connect(function(Timer)
		timer.Text = 'PLAY FOR '..RWD_UTILS.ToTimer2(Timer)
		
		if Timer <= 0 then
			local tween = TWS:Create(freeRush, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(0,0)})
			tween:Play()
			
			freeRush.Interactable = false
			
			tween.Completed:Wait()
			freeRush.Visible = false
		end
	end)
end

return FreeRush
