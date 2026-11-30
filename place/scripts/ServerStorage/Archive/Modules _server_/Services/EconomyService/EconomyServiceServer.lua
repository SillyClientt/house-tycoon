--!strict
local EconomyServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local PPS = game:GetService('ProximityPromptService')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')
local HTP = game:GetService('HttpService')
local ANS = game:GetService('AnalyticsService')
local SSG = game:GetService('ServerStorage')

local ECN_SSignals = require(script.Parent.EconomyServerSignals)
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ANS_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)

-- initialize plot service server-side
function EconomyServiceServer:Init()
	ECN_SSignals.Reward:Connect(function(Player, Reward, Tag)
		EconomyServiceServer:Reward(Player, Reward, Tag)
	end)
	
	ECN_SSignals.Deduct:Connect(function(Player, Deduction, Tag)
		EconomyServiceServer:Deduct(Player, Deduction, Tag)
	end)
end

-- reward using reward config
function EconomyServiceServer:Reward(Player: Player, RewardConfig: CFG_TYPES.RewardConfig, Tag: string?)
	local transaction = RewardConfig.Transaction or Enum.AnalyticsEconomyTransactionType.Gameplay

	if RewardConfig.Gold then
		local new = DAT_Server:get(Player, 'Gold') + RewardConfig.Gold
		
		DAT_Server:update(Player, 'Gold', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Gold', Enum.AnalyticsEconomyFlowType.Source, transaction.Name, RewardConfig.Gold)
		RPS.Remotes.EconomyService.Rewarded:FireClient(Player, 'Gold', RewardConfig.Gold, new, Tag)
	end

	if RewardConfig.Prestige then
		local new = DAT_Server:get(Player, 'Prestige') + RewardConfig.Prestige
		
		DAT_Server:update(Player, 'Prestige', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Prestige', Enum.AnalyticsEconomyFlowType.Source, transaction.Name, RewardConfig.Prestige)
		RPS.Remotes.EconomyService.Rewarded:FireClient(Player, 'Prestige', RewardConfig.Prestige, new, Tag)
	end

	if RewardConfig.Reputation then
		local new = DAT_Server:get(Player, 'Reputation') + RewardConfig.Reputation
		
		DAT_Server:update(Player, 'Reputation', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Reputation', Enum.AnalyticsEconomyFlowType.Source, transaction.Name, RewardConfig.Reputation)
		RPS.Remotes.EconomyService.Rewarded:FireClient(Player, 'Reputation', RewardConfig.Reputation, new, Tag)
	end
end

-- deduct using deduction config
function EconomyServiceServer:Deduct(Player: Player, DeductionConfig: CFG_TYPES.DeductionConfig, Tag: string?)
	local transaction = DeductionConfig.Transaction or Enum.AnalyticsEconomyTransactionType.Gameplay

	if DeductionConfig.Gold then
		local amount = DeductionConfig.Gold
		local new = DAT_Server:get(Player, 'Gold') - amount
		
		DAT_Server:update(Player, 'Gold', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Gold', Enum.AnalyticsEconomyFlowType.Sink, transaction.Name, amount)
		RPS.Remotes.EconomyService.Deducted:FireClient(Player, 'Gold', amount, new, Tag)
	end

	if DeductionConfig.Prestige then
		local amount = DeductionConfig.Prestige
		local new = DAT_Server:get(Player, 'Prestige') + amount
		
		DAT_Server:update(Player, 'Prestige', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Prestige', Enum.AnalyticsEconomyFlowType.Sink, transaction.Name, amount)
		RPS.Remotes.EconomyService.Deducted:FireClient(Player, 'Prestige', amount, new, Tag)
	end

	if DeductionConfig.Reputation then
		local amount = DeductionConfig.Reputation
		local new = DAT_Server:get(Player, 'Reputation') - amount
		
		DAT_Server:update(Player, 'Reputation', function(Old)
			return new
		end)

		ANS_SSignals.LogEconomy:Fire(Player, 'Reputation', Enum.AnalyticsEconomyFlowType.Sink, transaction.Name, amount)
		RPS.Remotes.EconomyService.Deducted:FireClient(Player, 'Reputation', amount, new, Tag)
	end
end


return EconomyServiceServer
