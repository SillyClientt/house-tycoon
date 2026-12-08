--!strict
local Staff = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local STF_CONFIGS = require(RPS.Modules.Configs.StaffConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local giveBtn = hud:WaitForChild('StaffMoney') :: TextButton
local label = giveBtn:WaitForChild('Label') :: TextLabel

local function refresh()
	giveBtn.Visible = plr:GetAttribute('Staff') == true
end

function Staff:Init()
	label.Text = '+'..INT_UTILS.FormatNumber(STF_CONFIGS.Amount)..' DH'

	INT_UTILS.Bounce(giveBtn)

	giveBtn.Activated:Connect(function()
		RPS.Remotes.StaffService.GiveMoney:FireServer()
	end)

	plr:GetAttributeChangedSignal('Staff'):Connect(refresh)
	refresh()
end

return Staff
