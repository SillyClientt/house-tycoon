--!strict
local Banner = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local PLT_CSignals = require(RPS.Modules.Services.PlotService.PlotClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local BRD_Client = require(RPS.Modules.Services.BoardService.BoardServiceClient)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local banner = hud:WaitForChild('Banner') :: Frame
local label = banner:WaitForChild('Label') :: TextLabel
local catalogue = hud:WaitForChild('Catalogue') :: Frame
local jobs = hud:WaitForChild('Jobs') :: Frame

local placing: string? = nil
local building = false

local function countBuilds(): number
	local count = 0

	for _, lot in PLT_Client:GetAllLots() do
		local builds = lot:FindFirstChild('Builds')

		if builds then
			for _, folder in builds:GetChildren() do
				count += #folder:GetChildren()
			end
		end
	end

	return count
end

local function hasFinished(): boolean
	for _, lot in PLT_Client:GetAllLots() do
		if lot:GetAttribute('Complete') == true and lot:GetAttribute('State') ~= 'Rented' then
			return true
		end
	end

	return false
end

local function needsClient(): boolean
	local lots = PLT_Client:GetLots()

	for _, lot in lots do
		if JOB_UTILS.GetStyle(lot) then
			return false
		end
	end

	return #lots > 0
end

-- new players get hints until they have finished a few houses
local function stillLearning(): boolean
	local stats = plr:FindFirstChild('leaderstats')
	local houses = stats and stats:FindFirstChild('Houses') :: IntValue?

	return houses == nil or houses.Value < TUT_CONFIGS.GuideHouses
end

local function refresh()
	local text: string? = nil

	if not PLT_Client:GetPlot() then
		text = 'HOP ON A CONVEYOR AND CLAIM A STREET!'
	elseif placing then
		text = if INP_UTILS.IsTouch() then 'TAP TWICE TO PLACE IT!' else 'CLICK TO PLACE!   [R] SPIN   [Q] STOP'
	elseif not stillLearning() then
		text = nil
	elseif hasFinished() then
		text = 'A HOUSE IS DONE! GO TO ITS BOARD TO SELL OR RENT IT!'
	elseif not building and countBuilds() == 0 and needsClient() then
		text = 'HOLD E AT THE JOB BOARD AND PICK A CLIENT!'
	elseif not building and countBuilds() == 0 then
		text = 'READ THE JOB BOARD BY YOUR YARD, THEN PRESS BUILD!'
	end

	local step = plr:GetAttribute('TutorialStep')
	local learning = typeof(step) == 'number' and step ~= TUT_CONFIGS.Done

	banner.Visible = text ~= nil and not learning and not catalogue.Visible and not jobs.Visible and BRD_Client:GetFocused() == nil

	if text and label.Text ~= text then
		label.Text = text
		INT_UTILS.Pop(banner)
	end
end

function Banner:Init()
	INT_UTILS.Wobble(banner, 1.5, 2)

	PLT_CSignals.PlotChanged:Connect(refresh)
	catalogue:GetPropertyChangedSignal('Visible'):Connect(refresh)
	jobs:GetPropertyChangedSignal('Visible'):Connect(refresh)
	plr:GetAttributeChangedSignal('TutorialStep'):Connect(refresh)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		placing = Id
		refresh()
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		building = Mode ~= 'None'
		refresh()
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			refresh()
		end
	end)

	refresh()
end

return Banner
