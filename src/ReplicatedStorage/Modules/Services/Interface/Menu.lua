--!strict
local Menu = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local menu = hud:WaitForChild('Menu')
local buildBtn = menu:WaitForChild('Build') :: TextButton
local furnishBtn = menu:WaitForChild('Furnish') :: TextButton
local jobsBtn = menu:WaitForChild('Jobs') :: TextButton
local homeBtn = menu:WaitForChild('Home') :: TextButton
local badge = jobsBtn:WaitForChild('Badge') :: Frame
local badgeCount = badge:WaitForChild('Count') :: TextLabel

local function needsPlot(): boolean
	if PLT_Client:GetPlot() then
		return true
	end

	INT_CSignals.Notify:Fire('CLAIM A STREET FIRST! RIDE A CONVEYOR!', Color3.fromRGB(255, 90, 90), 'Error')

	return false
end

local function refreshBadge()
	local finished = 0

	for _, lot in PLT_Client:GetAllLots() do
		if lot:GetAttribute('Complete') == true and lot:GetAttribute('State') ~= 'Rented' then
			finished += 1
		end
	end

	if finished > 0 and not badge.Visible then
		INT_UTILS.Pop(badge)
	end

	badge.Visible = finished > 0
	badgeCount.Text = tostring(finished)
end

function Menu:Init()
	for _, button in {buildBtn, furnishBtn, jobsBtn, homeBtn} do
		INT_UTILS.Bounce(button)
		INT_UTILS.Wobble(button:WaitForChild('Icon') :: GuiObject, 8, 2.5)
	end

	buildBtn.Activated:Connect(function()
		BLD_CSignals.BuildToggled:Fire()
	end)

	furnishBtn.Activated:Connect(function()
		FRN_CSignals.CatalogueToggled:Fire()
	end)

	jobsBtn.Activated:Connect(function()
		if needsPlot() then
			INT_CSignals.JobsToggled:Fire()
		end
	end)

	homeBtn.Activated:Connect(function()
		if needsPlot() then
			local lot = PLT_Client:GetAllLots()[1]

			if lot then
				PLT_Client:GoToLot(lot)
			end
		end
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		INT_UTILS.SetPicked(buildBtn, Mode ~= 'None')
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		INT_UTILS.SetPicked(furnishBtn, Id ~= nil)
	end)

	task.spawn(function()
		while true do
			refreshBadge()
			task.wait(1)
		end
	end)
end

return Menu
