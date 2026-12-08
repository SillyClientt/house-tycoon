--!strict
local StaffServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local RNS = game:GetService('RunService')

--// Modules
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local STF_CONFIGS = require(RPS.Modules.Configs.StaffConfigs)

local lastGive: {[Player]: number} = {}

local function isStaff(Player: Player): boolean
	if RNS:IsStudio() or table.find(STF_CONFIGS.UserIds, Player.UserId) then
		return true
	end

	if game.CreatorType == Enum.CreatorType.User then
		return Player.UserId == game.CreatorId
	end

	local success, rank = pcall(function()
		return Player:GetRankInGroup(game.CreatorId)
	end)

	return success and rank >= 254
end

local function setup(Player: Player)
	Player:SetAttribute('Staff', isStaff(Player))
end

function StaffServiceServer:Init()
	for _, player in PLS:GetPlayers() do
		task.spawn(setup, player)
	end

	PLS.PlayerAdded:Connect(setup)

	PLS.PlayerRemoving:Connect(function(Player: Player)
		lastGive[Player] = nil
	end)

	RPS.Remotes.StaffService.GiveMoney.OnServerEvent:Connect(function(Player)
		if Player:GetAttribute('Staff') ~= true or os.clock() - (lastGive[Player] or 0) < 0.5 then
			return
		end

		lastGive[Player] = os.clock()

		ECN_SSignals.Reward:Fire(Player, {Dirhams = STF_CONFIGS.Amount, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Staff')
	end)
end

return StaffServiceServer
