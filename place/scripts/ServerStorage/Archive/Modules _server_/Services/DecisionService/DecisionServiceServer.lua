--!strict
local DecisionServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local PPS = game:GetService('ProximityPromptService')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')
local HTP = game:GetService('HttpService')
local ANS = game:GetService('AnalyticsService')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local DCS_CONFIGS = require(RPS.Modules.Configs.DecisionConfigs)
local DRS_UTILS = require(RPS.Modules.Utils.DressUtils)
local DAT_TYPES = require(RPS.Modules.Types.DataTypes)
local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)

-- initialize plot service server-side
function DecisionServiceServer:Init()
	RPS.Remotes.DecisionService.ChoiceMade.OnServerEvent:Connect(function(Player, Choice: CFG_TYPES.Choice, NPCs: {[number]: DAT_TYPES.NPCData})
		local decision = DAT_Server:get(Player, {'Decisions', 'Current', 'Name'})
		local choice = DAT_Server:get(Player, {'Decisions', 'Current', 'Choice'})
		
		if choice == Choice then
			return
		end
		
		local config = DCS_CONFIGS.Decisions[decision]
		local choiceConfig = config.Choices[Choice]
		if not choiceConfig then
			return
		end

		local rewarded = false
		if choiceConfig.Reward and choiceConfig.Reward.When == 'Direct' then
			ECN_SSignals.Reward:Fire(Player, choiceConfig.Reward.Dispense)
			rewarded = true
		end
		
		local deducted = false
		if choiceConfig.Deduction and choiceConfig.Deduction.When == 'Direct' then
			ECN_SSignals.Deduct:Fire(Player, choiceConfig.Deduction.Dispense)
			deducted = true
		end
		
		DAT_Server:update(Player, {'Decisions', 'Current', 'Choice'}, function()
			return {
				Current = Choice,
				NPCs = NPCs
			}
		end)
		
		DAT_Server:update(Player, {'Decisions', 'Current', 'RewardDispensed'}, function()
			return rewarded
		end)
		
		DAT_Server:update(Player, {'Decisions', 'Current', 'DeductionDispensed'}, function()
			return deducted
		end)
	end)
		RPS.Remotes.DecisionService.OutcomePlayed.OnServerEvent:Connect(function(Player)
		local decision = DAT_Server:get(Player, {'Decisions', 'Current', 'Name'})
		local decisionConfig = DCS_CONFIGS.Decisions[decision]
		
		if not decisionConfig then
			return
		end
		
		local choice = DAT_Server:get(Player, {'Decisions', 'Current', 'Choice'})
		local choiceConfig = decisionConfig.Choices[choice]
		if not choiceConfig then
			return
		end
		
		if not DAT_Server:get(Player, {'Decisions', 'Current', 'RewardDispensed'}) then
			local reward = choiceConfig.Reward
			if reward then
				ECN_SSignals.Reward:Fire(Player, reward.Dispense)
				
				DAT_Server:update(Player, {'Decisions', 'Current', 'RewardDispensed'}, function()
					return true
				end)
			end
		end
		
		if not DAT_Server:get(Player, {'Decisions', 'Current', 'DeductionDispensed'}) then
			local deduction = choiceConfig.Deduction
			if deduction then
				ECN_SSignals.Deduct:Fire(Player, deduction.Dispense)
				
				DAT_Server:update(Player, {'Decisions', 'Current', 'DeductionDispensed'}, function()
					return true
				end)
			end
		end
	end)
end

return DecisionServiceServer
