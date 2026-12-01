--!strict
-- INVITE pill in the top bar: opens Roblox's invite friends prompt. The reward is given on the
-- server when a friend joins from the invite (SocialService/Invites).
local Invite = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SCS = game:GetService('SocialService')

local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)

local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player

function Invite:Prompt()
	local ok, can = pcall(SCS.CanSendGameInviteAsync, SCS, plr)

	if ok and can then
		RPS.Remotes.AnalyticsService.Track:FireServer('InvitePrompted')
		pcall(SCS.PromptGameInvite, SCS, plr)
	end
end

function Invite:Init()
	local bar = plr.PlayerGui:WaitForChild('TopPills'):WaitForChild('TopBar')
	local template = bar:WaitForChild('Group') :: TextButton

	local pill = template:Clone()
	pill.Name = 'Invite'
	pill.LayoutOrder = 10
	pill.Visible = false;

	(pill:WaitForChild('Label') :: TextLabel).Text = 'INVITE'
	local reward = pill:WaitForChild('Timer') :: TextLabel
	reward.Text = '+'..SOC_CONFIGS.InviteReward..' DH'
	reward.Visible = true

	local art = pill:FindFirstChild('Art', true) :: ImageLabel?

	if art then
		art.Image = ICN_CONFIGS.Hand
	end

	pill.Parent = bar
	INT_UTILS.Bounce(pill)

	pill.Activated:Connect(function()
		Invite:Prompt()
	end)

	-- only shown when this player can send invites, and not during the step tutorial
	local canInvite = false

	local function refresh()
		local step = plr:GetAttribute('TutorialStep')
		pill.Visible = canInvite and not (typeof(step) == 'number' and step ~= TUT_CONFIGS.Done)
	end

	plr:GetAttributeChangedSignal('TutorialStep'):Connect(refresh)

	task.spawn(function()
		local ok, can = pcall(SCS.CanSendGameInviteAsync, SCS, plr)
		canInvite = ok and can == true
		refresh()
	end)
end

return Invite
