--!strict
local TPHome = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')

local DAT_Client = require(RPS.Modules.Packages.DataService).client

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local tPHome = gui:WaitForChild('TPHome')
local tPLeaderboards = gui:WaitForChild('TPLeaderboards')

local tweens: {[Instance]: Tween} = {}

-- rotate button on hover
local function addButtonEffect(Button: ImageButton)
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
			Rotation = 5,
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

-- initialize home teleport ui
function TPHome:Init()
	local onboardingTutorial = DAT_Client:get('OnboardingTutorial')
	if onboardingTutorial.Finished then
		tPHome.Visible = true
		tPLeaderboards.Visible = true
	end
	
	DAT_Client:getChangedSignal('OnboardingTutorial'):Connect(function(NewData)
		if NewData.Finished then
			tPHome.Visible = true
			tPLeaderboards.Visible = true
		end
	end)

	addButtonEffect(tPHome)
	tPHome.MouseButton1Click:Connect(function()
		local char = plr.Character
		local spawnCF = RPS.Remotes.StationService.GetPlotSpawnCFrame:InvokeServer(plr) :: CFrame?
		if char and spawnCF then
			char:PivotTo(spawnCF)
		end
	end)

	addButtonEffect(tPLeaderboards)
	tPLeaderboards.MouseButton1Click:Connect(function()
		local char = plr.Character
		local leaderboardCF = RPS.Remotes.StationService.GetLeaderboardsCFrame:InvokeServer(plr) :: CFrame?
		if char and leaderboardCF then
			char:PivotTo(leaderboardCF)
		end
	end)
end

return TPHome
