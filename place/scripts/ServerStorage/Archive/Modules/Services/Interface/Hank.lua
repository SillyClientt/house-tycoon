--!strict
local Hank = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local PPS = game:GetService('ProximityPromptService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)
local TOL_CONFIGS = require(RPS.Modules.Services.ToolService.ToolConfigs)
local IMG_CONFIGS = require(RPS.Modules.Services.ImageService.ImageConfigs)
local INT_UTILS = require(RPS.Modules.Services.InterfaceService.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local hank = gui:WaitForChild('Hank')
local details = hank:WaitForChild('Details')
local sidebar = hank:WaitForChild('Sidebar'):WaitForChild('Tools')

local initPos = hank.Position
local hiddenPos = UDim2.fromScale(initPos.X.Scale, initPos.Y.Scale + 1)

local tweens: {[Instance]: Tween} = {}

local toggle = false
local newStock = false
local lastSound: Sound?
local selected = 'Sponge'

-- rotate button on hover
local function addButtonEffect(Button: GuiButton, Hover: {[string]: any}?, Leave: {[string]: any}?)
	local size = Button.Size

	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), Hover or {
			Rotation = 5,
			Size = UDim2.fromScale(size.X.Scale * 1.1,size.Y.Scale * 1.1)
		})
		tweens[Button] = tween
		tween:Play()
	end)
	Button.MouseLeave:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), Leave or {
			Rotation = 0,
			Size = size
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- toggle store
local function toggleStore(Toggle: boolean)
	local old = toggle
	
	if not hank.Visible then
		old = false
	end
	
	if Toggle == nil then
		toggle = not toggle
	else
		toggle = Toggle
	end
	
	if toggle == old then
		return
	end
	
	if toggle and not hank.Visible then
		hank.Position = hiddenPos
		hank.Visible = true
	end
	
	if toggle then
		if lastSound then
			lastSound:Stop()
		end
		
		local sound = script.NewStock
		
		if not newStock then
			local greetings = script.Greetings:GetChildren() :: {Sound}
			sound = greetings[math.random(1, #greetings)]
		end
		
		sound:Play()
		lastSound = sound
	end

	local finalHankPos = toggle and initPos or hiddenPos

	INT_UTILS.TweenGuiObject(hank, TweenInfo.new(.25, Enum.EasingStyle.Cubic), {
		Position = finalHankPos
	})
end

-- update details frame to match selected tool
local function updateDetails(Tool: string?)
	selected = Tool or selected
	
	local upgradesData = DAT_Client:get('ToolUpgrades')

	local level = upgradesData[selected]
	local toolConfig = TOL_CONFIGS.Upgrades[selected :: 'Sponge' | 'Scraper']
	local config = toolConfig[level]
	local baseConfig = toolConfig[0]
	
	if not toolConfig then
		return
	end
	
	for _, child in sidebar:GetChildren() :: {typeof(sidebar.Sponge)} do
		if not child:IsA('GuiButton') then
			continue
		end
		
		local name = child.Name :: 'Sponge' | 'Scraper'

		child.Highlight.Visible = child.Name == selected
		child.Level.Text = 'Level '..upgradesData[name]
		
		for _, frame in child.Levels:GetChildren() :: {typeof(child.Levels['1'])} do
			if not frame:IsA('Frame') then
				continue
			end
			
			local num = tonumber(frame.Name)
			frame.Fill.Visible = num <= upgradesData[name]
		end
	end
	
	local nextConfig = toolConfig[level + 1]
	
	details.Efficiency.Change.Current.Text = '+'..math.floor((math.floor(config.Damage/baseConfig.Damage * 100)/100 - 1)*100)..'%'
	details.Efficiency.Change.Next.Text = nextConfig and '+'..math.floor((math.floor(nextConfig.Damage/baseConfig.Damage * 100)/100 - 1)*100)..'%' or 'MAX'
	
	details.Level.Current.Text = 'Level '..level
	details.Level.Next.Text = nextConfig and 'Level '..(level + 1) or 'MAX'
	
	details.Upgrade.Cost.Amount.Text = nextConfig and tostring(nextConfig.Cost) or 'MAX'
	details.Back.Icon.Image = IMG_CONFIGS[selected]
	
	details.Description.Text = config.Description
	details.Title.Text = selected:upper()
end

-- initialize hank ui
function Hank:Init()
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Prompt:HasTag('HankPrompt') and Player == plr then
			toggleStore(true)

			Prompt.PromptHidden:Once(function()
				if lastSound then
					lastSound:Stop()
				end
				toggleStore(false)
			end)
		end
	end)
	
	updateDetails(selected)
	
	addButtonEffect(hank.Close)
	hank.Close.Activated:Connect(function()
		toggleStore(false)
	end)
	
	-- init sidebar buttons
	for _, button in sidebar:GetChildren() do
		if not button:IsA('GuiButton') then
			continue
		end
		
		button.Activated:Connect(function()
			updateDetails(button.Name)
		end)
	end
	
	addButtonEffect(details.Upgrade)
	details.Upgrade.Activated:Connect(function()
		RPS.Remotes.ToolService.UpgradeTool:FireServer(selected)
	end)
	
	DAT_Client:getChangedSignal('ToolUpgrades'):Connect(function()
		updateDetails()
	end)
end

return Hank
