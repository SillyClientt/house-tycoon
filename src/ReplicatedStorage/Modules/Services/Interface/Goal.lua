--!strict
-- The "next goal" pill in the top bar: the cheapest thing the player can buy next (a new road or a
-- bigger yard), how close they are, and one tap to buy it when they have the money.
local Goal = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)

local plr = PLS.LocalPlayer :: Player

local READY_COLOR = Color3.fromRGB(90, 230, 110)
local FILL_COLOR = Color3.fromRGB(255, 215, 70)

type Target = {Name: string, Cost: number, Icon: string, Lot: Instance?}

local pill: TextButton
local label: TextLabel
local amount: TextLabel
local fill: Frame
local current: Target? = nil
local wasReady = false

local function findTarget(): Target?
	local plot = PLT_Client:GetPlot()

	if not plot then
		return nil
	end

	local best: Target? = nil
	local road = PLT_CONFIGS.Roads[(plot:GetAttribute('RoadLevel') or 1) + 1]

	if road then
		best = {Name = 'NEW ROAD', Cost = road.Cost, Icon = 'Key'}
	end

	for _, lot in PLT_Client:GetLots() do
		local nextLot = PLT_CONFIGS.Lots[(lot:GetAttribute('Level') or 1) + 1]

		if nextLot and (not best or nextLot.Cost < best.Cost) then
			best = {Name = 'BIGGER YARD', Cost = nextLot.Cost, Icon = 'House', Lot = lot}
		end
	end

	return best
end

local function refresh()
	local target = findTarget()
	local step = plr:GetAttribute('TutorialStep')
	local learning = typeof(step) == 'number' and step ~= TUT_CONFIGS.Done

	current = target
	pill.Visible = target ~= nil and not learning

	if not target then
		return
	end

	local money = DAT_Client:get('Dirhams') or 0
	local ready = money >= target.Cost
	local share = math.clamp(money / math.max(target.Cost, 1), 0, 1)

	label.Text = target.Name
	amount.Text = if ready then 'TAP TO BUY!' else INT_UTILS.FormatNumber(money)..' / '..INT_UTILS.FormatNumber(target.Cost)
	fill.Size = UDim2.fromScale(share, 1)
	fill.BackgroundColor3 = if ready then READY_COLOR else FILL_COLOR

	local art = pill:FindFirstChild('Art', true) :: ImageLabel?

	if art then
		art.Image = ICN_CONFIGS[target.Icon] or art.Image
	end

	if ready and not wasReady then
		INT_UTILS.Pop(pill)
	end

	wasReady = ready
end

function Goal:Init()
	local bar = plr.PlayerGui:WaitForChild('TopPills'):WaitForChild('TopBar')
	local template = bar:WaitForChild('Group') :: TextButton

	pill = template:Clone()
	pill.Name = 'Goal'
	pill.LayoutOrder = -1
	pill.Visible = false

	label = pill:WaitForChild('Label') :: TextLabel
	amount = pill:WaitForChild('Timer') :: TextLabel
	amount.Visible = true

	fill = Instance.new('Frame')
	fill.Name = 'Fill'
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.ZIndex = 6
	Instance.new('UICorner', fill).CornerRadius = UDim.new(1, 0)

	local track = Instance.new('Frame')
	track.Name = 'Track'
	track.AnchorPoint = Vector2.new(0.5, 1)
	track.Position = UDim2.new(0.5, 0, 1, -2)
	track.Size = UDim2.new(0.86, 0, 0.12, 0)
	track.BackgroundColor3 = Color3.new(0, 0, 0)
	track.BackgroundTransparency = 0.6
	track.BorderSizePixel = 0
	track.ZIndex = 5
	Instance.new('UICorner', track).CornerRadius = UDim.new(1, 0)
	fill.Parent = track
	track.Parent = pill

	pill.Parent = bar
	INT_UTILS.Bounce(pill)

	pill.Activated:Connect(function()
		local target = current

		if not target then
			return
		end

		if (DAT_Client:get('Dirhams') or 0) < target.Cost then
			INT_UTILS.Pop(pill)
			return
		end

		if target.Lot then
			RPS.Remotes.PlotService.UpgradeLot:FireServer(target.Lot.Name)
		else
			RPS.Remotes.PlotService.UpgradeRoad:FireServer()
		end
	end)

	DAT_Client:getChangedSignal('Dirhams'):Connect(refresh)
	plr:GetAttributeChangedSignal('TutorialStep'):Connect(refresh)

	task.spawn(function()
		while true do
			refresh()
			task.wait(1)
		end
	end)
end

return Goal
