--!strict
local Jobs = {}

--// Services
local PLS = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local jobs = hud:WaitForChild('Jobs') :: Frame
local closeBtn = jobs:WaitForChild('Close') :: TextButton
local list = jobs:WaitForChild('List') :: ScrollingFrame
local template = list:WaitForChild('Template') :: Frame
local empty = jobs:WaitForChild('Empty') :: TextLabel

local EMPTY_STREET = empty.Text
local EMPTY_BOARD = 'NO JOBS YET! READ YOUR JOB BOARD AND PICK A CLIENT!'

local function setOpen(Open: boolean)
	jobs.Visible = Open

	if Open then
		INT_UTILS.Pop(jobs)
		task.defer(INT_UTILS.SelectFirst, jobs)
	else
		INT_UTILS.ClearSelection(jobs)
	end
end

local function getStatus(Lot: Instance, Done: number, Total: number): (string, Color3)
	if Lot:GetAttribute('State') == 'Rented' then
		return 'THE '..string.upper(Lot:GetAttribute('Family') or '')..' FAMILY LIVES HERE! +'..INT_UTILS.FormatNumber(Lot:GetAttribute('Rent') or 0)..' / '..JOB_CONFIGS.RentInterval..'s', Color3.fromRGB(110, 230, 110)
	elseif Done >= Total then
		return 'ALL DONE! SELL IT OR RENT IT OUT!', Color3.fromRGB(255, 214, 64)
	end

	return Done..' / '..Total..' THINGS DONE', Color3.fromRGB(255, 255, 255)
end

local function refresh()
	for _, child in list:GetChildren() do
		if child:IsA('Frame') and child ~= template then
			child:Destroy()
		end
	end

	local shown = 0

	for index, lot in PLT_Client:GetAllLots() do
		local style = JOB_UTILS.GetStyle(lot)
		local jobType = JOB_UTILS.GetType(lot)
		local colors = {Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 255, 255)}
		local titleText = 'NEW CLIENTS WAITING!'
		local text, color = 'HOLD E AT THE JOB BOARD TO PICK ONE!', Color3.fromRGB(255, 214, 64)
		local progress = 0
		local finished = false

		if style and jobType then
			local lines = JOB_UTILS.Evaluate(lot)
			local done = 0

			for _, line in lines do
				if line.Done then
					done += 1
				end
			end

			colors = style.Colors
			titleText = string.upper(style.Name..' '..jobType.Name)
			text, color = getStatus(lot, done, #lines)
			progress = done / math.max(#lines, 1)
			finished = done >= #lines
		end

		local card = template:Clone()
		local flag = card:WaitForChild('Flag') :: Frame
		local half = flag:WaitForChild('Half') :: Frame
		local title = card:WaitForChild('JobTitle') :: TextLabel
		local status = card:WaitForChild('Status') :: TextLabel
		local bar = card:WaitForChild('Bar') :: Frame
		local fill = bar:WaitForChild('Fill') :: Frame
		local goBtn = card:WaitForChild('Go') :: TextButton

		card.Name = lot.Name
		card.LayoutOrder = index
		card.Visible = true
		flag.BackgroundColor3 = colors[1]
		half.BackgroundColor3 = colors[2]
		title.Text = titleText
		status.Text = text
		status.TextColor3 = color
		fill.Size = UDim2.fromScale(math.max(progress, 0.04), 1)
		fill.BackgroundColor3 = if finished then Color3.fromRGB(255, 214, 64) else Color3.fromRGB(110, 220, 90)
		card.Parent = list

		INT_UTILS.Bounce(goBtn)

		goBtn.Activated:Connect(function()
			setOpen(false)
			PLT_Client:GoToLot(lot)
		end)

		shown += 1
	end

	empty.Text = if PLT_Client:GetPlot() then EMPTY_BOARD else EMPTY_STREET
	empty.Visible = shown == 0
end

function Jobs:Init()
	UIS.InputBegan:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.ButtonB and jobs.Visible then
			setOpen(false)
		end
	end)

	template.Visible = false
	jobs.Visible = false

	INT_UTILS.Bounce(closeBtn)

	closeBtn.Activated:Connect(function()
		setOpen(false)
	end)

	INT_CSignals.JobsToggled:Connect(function()
		setOpen(not jobs.Visible)

		if jobs.Visible then
			refresh()
		end
	end)

	FRN_CSignals.CatalogueToggled:Connect(function()
		setOpen(false)
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		if Mode ~= 'None' then
			setOpen(false)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(1)

			if jobs.Visible then
				refresh()
			end
		end
	end)
end

return Jobs
