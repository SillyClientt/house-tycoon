--!strict
local Leaderboards = {}

--// Services
local HTP = game:GetService('HttpService')
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

--// Modules
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plrGui = (PLS.LocalPlayer :: Player).PlayerGui

local SIZE = Vector2.new(640, 680)
local PAD = 30
local ROWS_TOP = 196
local ROW_HEIGHT = 48
local MEDALS = {Color3.fromRGB(255, 215, 80), Color3.fromRGB(220, 225, 240), Color3.fromRGB(240, 160, 100)}

local function frame(Parent: Instance, Name: string, Position: Vector2, Size: Vector2): Frame
	local new = Instance.new('Frame')
	new.Name = Name
	new.Position = UDim2.fromScale(Position.X / SIZE.X, Position.Y / SIZE.Y)
	new.Size = UDim2.fromScale(Size.X / SIZE.X, Size.Y / SIZE.Y)
	new:SetAttribute('RefSize', Size)
	new.Parent = Parent

	return new
end

local function text(Parent: Instance, Value: string, Position: UDim2, Size: UDim2, Align: Enum.TextXAlignment, Color: Color3?): TextLabel
	local label = Instance.new('TextLabel')
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.LuckiestGuy
	label.TextScaled = true
	label.Text = Value
	label.TextXAlignment = Align
	label.TextColor3 = Color or Color3.new(1, 1, 1)
	label.Position = Position
	label.Size = Size
	label.ZIndex = 6
	label.Parent = Parent

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 3
	stroke.Color = THEME.Ink
	stroke.Parent = label

	return label
end

local function build(Config: {[string]: any}, Screen: BasePart)
	local gui = Instance.new('SurfaceGui')
	gui.Name = 'Board'..Config.Id
	gui.Adornee = Screen
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = SIZE.X / Screen.Size.X
	gui.LightInfluence = 0
	gui.MaxDistance = 120
	gui.ResetOnSpawn = false
	gui.Parent = plrGui

	local back = frame(gui, 'Back', Vector2.zero, SIZE)
	INT_UTILS.Skin(back, THEME.Colors.Night, 40, 20)

	local header = frame(back, 'Header', Vector2.new(PAD, 20), Vector2.new(SIZE.X - PAD * 2, 90))
	header.ZIndex = 3
	INT_UTILS.Skin(header, THEME.Colors[Config.Color], 30, 18)
	INT_UTILS.Icon(header, Config.Icon, UDim2.fromScale(0.2, 1.4), UDim2.fromScale(-0.04, -0.2), -10).ZIndex = 7
	text(header, Config.Name, UDim2.fromScale(0.2, 0.12), UDim2.fromScale(0.76, 0.66), Enum.TextXAlignment.Center)

	local tabs: {[string]: Frame} = {}
	local rows: {{Name: TextLabel, Value: TextLabel}} = {}
	local current = SOC_CONFIGS.Periods[1].Id
	local width = (SIZE.X - PAD * 2 - 24) / #SOC_CONFIGS.Periods

	local function show()
		local ok, list = pcall(HTP.JSONDecode, HTP, Screen:GetAttribute(current) or '[]')
		local entries = if ok and typeof(list) == 'table' then list else {}

		for index, row in rows do
			local entry = entries[index]

			row.Name.Text = '#'..index..'  '..(if entry then string.upper(tostring(entry[1])) else '...')
			row.Value.Text = if entry then INT_UTILS.FormatNumber(tonumber(entry[2]) or 0) else ''
		end

		for id, tab in tabs do
			tab.BackgroundColor3 = if id == current then THEME.Colors[Config.Color] else THEME.Colors.Plum
		end
	end

	for index, period in SOC_CONFIGS.Periods do
		local tab = frame(back, period.Id, Vector2.new(PAD + (index - 1) * (width + 12), 124), Vector2.new(width, 56))
		tab.ZIndex = 3
		INT_UTILS.Skin(tab, THEME.Colors.Plum, 20, 10)
		text(tab, period.Name, UDim2.fromScale(0.08, 0.16), UDim2.fromScale(0.84, 0.6), Enum.TextXAlignment.Center)
		tabs[period.Id] = tab

		local button = Instance.new('TextButton')
		button.Name = 'Hit'
		button.BackgroundTransparency = 1
		button.Text = ''
		button.Size = UDim2.fromScale(1, 1)
		button.ZIndex = 9
		button.Parent = tab

		button.Activated:Connect(function()
			current = period.Id
			show()
			INT_UTILS.Sound('Click')
		end)

		Screen:GetAttributeChangedSignal(period.Id):Connect(function()
			if current == period.Id then
				show()
			end
		end)
	end

	for index = 1, SOC_CONFIGS.BoardSize do
		local row = frame(back, 'Row'..index, Vector2.new(PAD + 10, ROWS_TOP + (index - 1) * ROW_HEIGHT), Vector2.new(SIZE.X - PAD * 2 - 20, ROW_HEIGHT - 6))
		row.BackgroundTransparency = 1
		row.ZIndex = 4

		local color = MEDALS[index]

		table.insert(rows, {
			Name = text(row, '', UDim2.fromScale(0, 0), UDim2.fromScale(0.68, 1), Enum.TextXAlignment.Left, color),
			Value = text(row, '', UDim2.fromScale(0.68, 0), UDim2.fromScale(0.32, 1), Enum.TextXAlignment.Right, color)
		})
	end

	show()
end

function Leaderboards:Init()
	local holder = WKS:WaitForChild('Map'):WaitForChild('Leaderboards')

	for _, config in SOC_CONFIGS.Boards do
		task.spawn(function()
			local model = holder:WaitForChild(config.Id)
			build(config, model:WaitForChild('Screen') :: BasePart)
		end)
	end
end

return Leaderboards
