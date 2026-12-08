--!strict
local Group = {}

--// Services
local GPS = game:GetService('GroupService')
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player

local function refresh(Button: GuiObject, Gift: GuiObject)
	Button.Visible = Gift.Visible and plr:GetAttribute('GroupMember') ~= true
end

function Group:Init()
	local bar = plr.PlayerGui:WaitForChild('TopPills'):WaitForChild('TopBar')
	local button = bar:WaitForChild('Group') :: TextButton
	local gift = bar:WaitForChild('Gift') :: GuiObject

	INT_UTILS.Bounce(button)
	refresh(button, gift)

	plr:GetAttributeChangedSignal('GroupMember'):Connect(function()
		refresh(button, gift)
	end)

	gift:GetPropertyChangedSignal('Visible'):Connect(function()
		refresh(button, gift)
	end)

	button.Activated:Connect(function()
		local ok, status = pcall(GPS.PromptJoinAsync, GPS, SOC_CONFIGS.GroupId)

		if ok and status ~= Enum.GroupMembershipStatus.None then
			RPS.Remotes.SocialService.GroupCheck:FireServer()
		end
	end)
end

return Group
