--!strict
-- Friend invites: when someone joins from a player's invite, the inviter gets a reward (once per friend).
local Invites = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)

local GOOD = Color3.fromRGB(90, 255, 120)

local function notify(Player: Player, Text: string)
	RPS.Remotes.InterfaceService.Notify:FireClient(Player, Text, GOOD, 'ClaimReward')
end

-- call once the new player's data has loaded
function Invites.Joined(Player: Player)
	local ok, data = pcall(Player.GetJoinData, Player)
	local inviterId = if ok and typeof(data) == 'table' then data.ReferredByPlayerId else nil

	if typeof(inviterId) ~= 'number' or inviterId <= 0 or inviterId == Player.UserId then
		return
	end

	local inviter = PLS:GetPlayerByUserId(inviterId)

	if not inviter or not DAT_Server:hasProfile(inviter) then
		return
	end

	local key = tostring(Player.UserId)
	local list = DAT_Server:get(inviter, 'Invited')

	if typeof(list) == 'table' and list[key] then
		return
	end

	local count = 0

	if typeof(list) == 'table' then
		for _ in list do
			count += 1
		end
	end

	if count >= SOC_CONFIGS.InviteMax then
		return
	end

	DAT_Server:update(inviter, 'Invited', function(Old)
		local new = if typeof(Old) == 'table' then table.clone(Old) else {}
		new[key] = true
		return new
	end)

	ECN_SSignals.Reward:Fire(inviter, {Dirhams = SOC_CONFIGS.InviteReward, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Invite')
	ANL_SSignals.Track:Fire(inviter, 'FriendInvited')

	notify(inviter, string.upper(Player.DisplayName)..' JOINED FROM YOUR INVITE! +'..SOC_CONFIGS.InviteReward..' DIRHAMS')
	notify(Player, 'YOU JOINED '..string.upper(inviter.DisplayName)..'! BUILD TOGETHER!')
end

return Invites
