--!strict
local Daily = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local MPS = game:GetService('MarketplaceService')
local WKS = game:GetService('Workspace')

local DAY_CONFIGS = require(RPS.Modules.Services.DailyService.DailyConfigs)
local DAT_Client = require(RPS.Modules.Packages.DataService).client
local IMG_CONFIGS = require(RPS.Modules.Services.ImageService.ImageConfigs)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui
local hud = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local sidebar = hud:WaitForChild('Sidebar')
local daily = hud:WaitForChild('Daily')
local dailySidebar = daily:WaitForChild('Sidebar')
local dailyB = sidebar:WaitForChild('Daily')
local scroller = daily:WaitForChild('Scroller')
local closeB = daily:WaitForChild('Close')
local claimB = daily:WaitForChild('Claim')
local nextDaily = daily:WaitForChild('NextDaily')

local tweens: {[Instance]: Tween} = {}

local dayTemplate = script.DayTemplate
local lastReward = 0

-- initialize scroller buttons
local function initButtons()
	local dailyData = DAT_Client:get('Daily')
	
	local lastClaimed = dailyData.LastClaimed :: number
	local dayReached = dailyData.DayReached :: number
	local fishCleaned = dailyData.FishCleaned :: boolean
	
	local currentMonth = math.floor(dayReached / 30) % 5 + 1
	local currentDay = dayReached % 30 + 1
	
	for day, rewards in DAY_CONFIGS[currentMonth] do
		local button = dayTemplate:Clone()
		button.Name = 'Day'..day
		
		local colors = {
			Hover = button:GetAttribute('Hover'),
			Natural = button:GetAttribute('Neutral')
		}
		
		button.MouseEnter:Connect(function()
			if tweens[button] then
				tweens[button]:Destroy()
			end

			tweens[button] = TWS:Create(button, TweenInfo.new(0.15, Enum.EasingStyle.Cubic), {
				BackgroundColor3 = colors.Hover
			})
			tweens[button]:Play()
		end)
		button.MouseLeave:Connect(function()
			if tweens[button] then
				tweens[button]:Destroy()
			end

			tweens[button] = TWS:Create(button, TweenInfo.new(0.1, Enum.EasingStyle.Cubic), {
				BackgroundColor3 = colors.Natural
			})
			tweens[button]:Play()
		end)
		
		button.Title.Text = 'DAY '..day
		
		if day <= dayReached then
			button.Check.Visible = true
		end
		
		local rewardsNo = 0
		
		local shells = rewards.Shells
		local mutationCurrency = rewards.MutationCurrency
		local item = rewards.Item
		
		rewardsNo += shells and 1 or 0
		rewardsNo += mutationCurrency and 1 or 0
		rewardsNo += item and 1 or 0
		
		local withItem = item and 'WithItem' or 'Default'
		
		local frame = button:FindFirstChild('Rewards'..rewardsNo) :: typeof(button.Rewards3)
		frame.Visible = true;
		
		local innerFrame = frame:FindFirstChild(withItem) :: typeof(frame.WithItem)
		innerFrame.Visible = true

		if rewardsNo == 1 then
			if item then
				innerFrame.Item.Image = IMG_CONFIGS[item] 
			elseif mutationCurrency then
				innerFrame.Reward1.Icon.Image = IMG_CONFIGS[mutationCurrency.Currency]
				innerFrame.Reward1.Amount.Text = tostring(mutationCurrency.Amount)
			elseif shells then
				innerFrame.Reward1.Icon.Image = IMG_CONFIGS.Shells
				innerFrame.Reward1.Amount.Text = tostring(shells)
			end
		elseif rewardsNo == 2 then
			if item then
				innerFrame.Item.Image = IMG_CONFIGS[item]
				
				if mutationCurrency then
					innerFrame.Reward1.Icon.Image = IMG_CONFIGS[mutationCurrency.Currency]
					innerFrame.Reward1.Amount.Text = tostring(mutationCurrency.Amount)
				elseif shells then
					innerFrame.Reward1.Icon.Image = IMG_CONFIGS.Shells
					innerFrame.Reward1.Amount.Text = tostring(shells)
				end
			else
				if shells then
					innerFrame.Reward1.Icon.Image = IMG_CONFIGS.Shells
					innerFrame.Reward1.Amount.Text = tostring(shells)
				end
				
				if mutationCurrency then
					innerFrame.Reward2.Icon.Image = IMG_CONFIGS[mutationCurrency.Currency]
					innerFrame.Reward2.Amount.Text = tostring(mutationCurrency.Amount)
				end
			end
		elseif rewardsNo == 3 then
			if item then
				innerFrame.Item.Image = IMG_CONFIGS[item]
			end
			
			if shells then
				innerFrame.Reward1.Icon.Image = IMG_CONFIGS.Shells
				innerFrame.Reward1.Amount.Text = tostring(shells)
			end
			
			if mutationCurrency then
				innerFrame.Reward2.Icon.Image = IMG_CONFIGS[mutationCurrency.Currency]
				innerFrame.Reward2.Amount.Text = tostring(mutationCurrency.Amount)
			end
		end
		
		button.Featured.Visible = day == currentDay
		button.Parent = scroller
	end
end

-- play new daily reward
local function newReward()
	if dailyB:GetAttribute('Notification') then
		return
	end
	
	dailyB:SetAttribute('Notification', true)
	
	local frame = dailyB.NewReward.Frame
	local oldTween = tweens[frame]
	
	if oldTween then
		oldTween:Destroy()
	end
	
	dailyB.NewReward.Visible = true
	
	frame.Position = UDim2.fromScale(1,0)
	
	tweens[frame] = TWS:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
		Position = UDim2.fromScale(1,1)
	})
	tweens[frame]:Play()
	
	daily.NewDaily:Play()
	lastReward = tick()
	
	task.spawn(function()
		task.wait(1.5)
		
		if tick() - lastReward >= 1.45 then
			tweens[frame] = TWS:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Position = UDim2.fromScale(0,1)
			})
			tweens[frame]:Play()

			tweens[frame].Completed:Wait()
			if frame.Position == UDim2.fromScale(0,1) then
				dailyB.NewReward.Visible = false
			end
		end
	end)
end

-- update timer
local function updateDaily()
	local dailyData = DAT_Client:get('Daily')
	local dayReached = dailyData.DayReached
	local currentMonth = math.floor(dayReached / 30) % 5 + 1
	
	local lastClaimed = dailyData.LastClaimed
	
	local timer = DateTime.now().UnixTimestamp - lastClaimed
	local timeLeft = math.max(3600 * 24 - timer, 0)
	
	local hours = math.floor(timeLeft / 3600)
	local minutes = math.floor((timeLeft - hours * 3600) / 60)
	
	daily.Sidebar.Chapter.Title.Text = `CHAPTER {currentMonth}/5`
	
	nextDaily.Amount.Text = `{(hours < 10 and '0'..hours or hours)}h {(minutes < 10 and '0'..minutes or minutes)}m`
	
	if timeLeft == 0 then
		nextDaily.TextLabel.Visible = false
		nextDaily.Amount.Visible = false
		
		if dailyData.FishCleaned then
			nextDaily.Clean.Visible = false
			nextDaily.Claim.Visible = true

			claimB.Interactable = true
			claimB.BackgroundColor3 = Color3.fromRGB(92, 209, 62)
			claimB.UIStroke.Color = Color3.fromRGB(17, 255, 0)

			newReward()
		else
			nextDaily.Clean.Visible = true
			nextDaily.Claim.Visible = false

			claimB.Interactable = false
			claimB.BackgroundColor3 = Color3.new(.7, .7, .7)
			claimB.UIStroke.Color = Color3.new(1,1,1)
		end
	else
		nextDaily.Clean.Visible = false
		nextDaily.Claim.Visible = false
		
		nextDaily.TextLabel.Visible = true
		nextDaily.Amount.Visible = true

		claimB.Interactable = false
		claimB.BackgroundColor3 = Color3.new(.7, .7, .7)
		claimB.UIStroke.Color = Color3.new(1,1,1)
	end
end

-- rotate button on hover
local function addButtonEffect(Button: TextButton)
	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
			Rotation = 5,
			Size = UDim2.fromScale(1,.11),
			BackgroundColor3 = Color3.fromRGB(120, 255, 76)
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
			Size = UDim2.fromScale(1,.1),
			BackgroundColor3 = Color3.fromRGB(39, 234, 0)
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- initialize daily interface
function Daily:Init()
	initButtons()
	
	DAT_Client:getChangedSignal('Daily'):Connect(function(New)
		local dayReached = New.DayReached
		local oldDay = dayReached % 30
		local currentDay = oldDay + 1

		local oldButton = scroller:FindFirstChild('Day'..oldDay) :: typeof(dayTemplate)?
		local button = scroller:FindFirstChild('Day'..currentDay) :: typeof(dayTemplate)
		
		button.Featured.Visible = true
		
		if oldButton then
			oldButton.Check.Visible = true
			oldButton.Featured.Visible = false
		end
		
		dailyB:SetAttribute('Notification', nil)
	end)
	
	closeB.MouseEnter:Connect(function()
		if tweens[closeB] then
			tweens[closeB]:Destroy()
		end
		
		local tween = TWS:Create(closeB, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
			Rotation = 15,
			Size = UDim2.fromScale(.175,.175)
		})
		tweens[closeB] = tween
		tween:Play()
	end)
	closeB.MouseLeave:Connect(function()
		if tweens[closeB] then
			tweens[closeB]:Destroy()
		end

		local tween = TWS:Create(closeB, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {
			Rotation = 0,
			Size = UDim2.fromScale(.15,.15)
		})
		tweens[closeB] = tween
		tween:Play()
	end)
	
	closeB.MouseButton1Click:Connect(function()
		daily.Visible = false
	end)
	
	claimB.MouseButton1Click:Connect(function()
		RPS.Remotes.DailyService.ClaimDaily:FireServer()
	end)
	
	addButtonEffect(claimB)
	
	task.spawn(function()
		while true do
			task.wait(0.3)
			updateDaily()
		end
	end)
end

return Daily
