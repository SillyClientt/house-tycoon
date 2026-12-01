--!strict
-- When a house is finished, a popup offers SELL or RENT right away,
-- so the player does not have to walk back to the job board.
local HouseDone = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')

local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr:WaitForChild('PlayerGui')
local remotes = RPS:WaitForChild('Remotes'):WaitForChild('HouseService')

local CHECK_EVERY = 1.5

-- jobs the player already answered (by the time the job started), so the popup shows once per house
local answered: {[string]: boolean} = {}
local current: Instance? = nil

local window: Frame
local title: TextLabel
local info: TextLabel
local sellButton: TextButton
local rentButton: TextButton
local laterButton: TextButton

local function jobKey(Lot: Instance): string
	return Lot:GetFullName()..'@'..tostring(Lot:GetAttribute('JobStart'))
end

local function makeButton(Text: string, Color: Color3, Size: UDim2, Position: UDim2): TextButton
	local button = Instance.new('TextButton')
	button.Text = ''
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Size = Size
	button.Position = Position
	button.ZIndex = 3
	button.Parent = window
	INT_UTILS.Skin(button, Color, 14, 6)
	INT_UTILS.Bounce(button)

	local label = INT_UTILS.Label(button, Text, UDim2.new(1, -16, 0.8, 0), UDim2.fromScale(0.5, 0.45), 34, nil, true)
	label.Name = 'Text'
	label.AnchorPoint = Vector2.new(0.5, 0.5)

	return button
end

local function setText(Button: TextButton, Text: string)
	(Button:FindFirstChild('Text') :: TextLabel).Text = Text
end

local function close()
	if current then
		answered[jobKey(current)] = true
	end

	current = nil
	window.Visible = false
end

local function build()
	local gui = Instance.new('ScreenGui')
	gui.Name = 'HouseDone'
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = plrGui

	-- sized like the other windows on the 1280x720 design page; Layout fits it to the screen
	window = Instance.new('Frame')
	window.Name = 'Window'
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromScale(0.4, 0.5)
	window.Visible = false
	window.Parent = gui
	INT_UTILS.Skin(window, THEME.Cream, 22, 8)

	local ratio = Instance.new('UIAspectRatioConstraint')
	ratio.AspectRatio = 1.42
	ratio.Parent = window

	title = INT_UTILS.Label(window, 'HOUSE FINISHED!', UDim2.new(0.9, 0, 0.2, 0), UDim2.fromScale(0.5, 0.13), 56, nil, true)
	title.AnchorPoint = Vector2.new(0.5, 0.5)

	info = INT_UTILS.Label(window, '', UDim2.new(0.9, 0, 0.14, 0), UDim2.fromScale(0.5, 0.31), 30, Color3.fromRGB(108, 84, 214), true)
	info.AnchorPoint = Vector2.new(0.5, 0.5)
	info.RichText = true

	sellButton = makeButton('SELL', THEME.Colors.Leaf, UDim2.fromScale(0.42, 0.24), UDim2.fromScale(0.27, 0.44))
	rentButton = makeButton('RENT', THEME.Colors.Sky, UDim2.fromScale(0.42, 0.24), UDim2.fromScale(0.73, 0.44))
	laterButton = makeButton('KEEP DECORATING', THEME.Colors.Violet, UDim2.fromScale(0.6, 0.16), UDim2.fromScale(0.5, 0.76))

	sellButton.Activated:Connect(function()
		if current then
			remotes.Sell:FireServer(current.Name)
			SDS.Notification.ClaimReward:Play()
		end

		close()
	end)

	rentButton.Activated:Connect(function()
		if current then
			remotes.Rent:FireServer(current.Name)
			SDS.Notification.ClaimReward:Play()
		end

		close()
	end)

	laterButton.Activated:Connect(close)
end

local function check()
	if window.Visible then
		-- the house changed (sold from the board, smashed, ...): close the popup
		if not current or not current:GetAttribute('JobType') or current:GetAttribute('State') == 'Rented' then
			close()
		end

		return
	end

	-- the tutorial has its own sell step, so stay quiet until it is over
	local step = plr:GetAttribute('TutorialStep')

	if typeof(step) == 'number' and step ~= TUT_CONFIGS.Done then
		return
	end

	for _, lot in PLT_Client:GetLots() do
		if not lot:GetAttribute('JobType') or lot:GetAttribute('State') == 'Rented' or answered[jobKey(lot)] then
			continue
		end

		local ok, _, complete, value, _, _, stars = pcall(JOB_UTILS.Evaluate, lot)

		if ok and complete then
			current = lot
			info.Text = '<font color="#FFC828">'..string.rep('\u{2605}', stars)..'</font><font color="#D2CDDC">'..string.rep('\u{2605}', 5 - stars)..'</font>  WORTH '..INT_UTILS.FormatNumber(value)..' DH'
			setText(sellButton, 'SELL +'..INT_UTILS.FormatNumber(value))
			setText(rentButton, 'RENT +'..INT_UTILS.FormatNumber(JOB_UTILS.GetRent(value))..'/'..JOB_CONFIGS.RentInterval..'S')
			INT_UTILS.Open(window)
			return
		end
	end
end

function HouseDone:Init()
	build()

	task.spawn(function()
		while true do
			task.wait(CHECK_EVERY)
			check()
		end
	end)
end

return HouseDone
