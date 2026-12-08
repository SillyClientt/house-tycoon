--!strict
local Controls = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local UIS = game:GetService('UserInputService')

--// Modules
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local CAM_CSignals = require(RPS.Modules.Services.CameraService.CameraClientSignals)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local FRN_Client = require(RPS.Modules.Services.FurnitureService.FurnitureServiceClient)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local controls = hud:WaitForChild('Controls') :: Frame
local stopBtn = controls:WaitForChild('Stop') :: TextButton
local spinBtn = controls:WaitForChild('Spin') :: TextButton
local viewBtn = controls:WaitForChild('View') :: TextButton
local turnBtn = controls:WaitForChild('Turn') :: TextButton
local giftBtn = plrGui:WaitForChild('TopPills'):WaitForChild('TopBar'):WaitForChild('Gift') :: GuiObject
local staffBtn = hud:WaitForChild('StaffMoney') :: GuiObject

local building = false
local placing = false
local topView = false

local function refresh()
	local busy = building or placing

	controls.Visible = busy
	stopBtn.Visible = busy
	spinBtn.Visible = placing
	viewBtn.Visible = busy
	turnBtn.Visible = busy and topView
	giftBtn.Visible = not busy
	staffBtn.Visible = not busy and plr:GetAttribute('Staff') == true
end

function Controls:Init()
	for _, button in {stopBtn, spinBtn, viewBtn, turnBtn} do
		INT_UTILS.Bounce(button)
	end

	stopBtn.Activated:Connect(function()
		if FRN_Client:GetPlacing() then
			FRN_Client:StopPlacing()
		end

		if BLD_Client:GetMode() ~= 'None' then
			BLD_Client:SetMode('None')
		end
	end)

	spinBtn.Activated:Connect(function()
		FRN_Client:Spin()
	end)

	viewBtn.Activated:Connect(function()
		CAM_CSignals.ViewToggled:Fire()
	end)

	turnBtn.Activated:Connect(function()
		CAM_CSignals.Turned:Fire()
	end)

	UIS.InputBegan:Connect(function(Input, Processed)
		if Processed or not (building or placing) then
			return
		end

		if Input.KeyCode == Enum.KeyCode.ButtonX then
			CAM_CSignals.ViewToggled:Fire()
		elseif Input.KeyCode == Enum.KeyCode.DPadLeft and topView then
			CAM_CSignals.Turned:Fire()
		end
	end)

	CAM_CSignals.ViewChanged:Connect(function(On)
		local label = viewBtn:FindFirstChild('Label') :: TextLabel

		topView = On
		label.Text = if On then 'NORMAL' else 'TOP VIEW'
		refresh()
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		building = Mode ~= 'None'
		refresh()
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		placing = Id ~= nil
		refresh()
	end)

	refresh()
end

return Controls
