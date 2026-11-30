--!strict
local AnalyticsServiceServer = {}

local ANS = game:GetService('AnalyticsService')
local RPS = game:GetService('ReplicatedStorage')
local PLS = game:GetService('Players')
local HTP = game:GetService('HttpService')
local PPS = game:GetService('ProximityPromptService')

local ATC_SSignals = require(script.Parent.AnalyticsServerSignals)
local DAT_Server = require(RPS.Modules.Packages.DataService).server

local journeyName = 'PlayerInteraction'

local pendingEconomyLogs: {[Player]: {
	[string]: {
		CustomData: {[string]: string | number}?,
		FlowType: Enum.AnalyticsEconomyFlowType,
		Amount: number,
		TransactionType: string
	}?
}} = {}

local sessionIds: {[Player]: string} = {}
local nodesCompleted: {[Player]: {[string]: boolean}} = {}
local fishCleaned: {[Player]: number} = {}

-- initialize analytics service server-side
function AnalyticsServiceServer:Init()
	ATC_SSignals.LogEconomy:Connect(function(Player, Economy, FlowType, TransactionType, Amount, CustomData)
		AnalyticsServiceServer:AddToPending(Player, Economy, FlowType, TransactionType, Amount, CustomData)
	end)
	
	ATC_SSignals.FlushEconomy:Connect(function(Player, Economy)
		AnalyticsServiceServer:Flush(Player, Economy)
	end)
	
	ATC_SSignals.LogJourney:Connect(function(Player, Node)
		AnalyticsServiceServer:LogJourney(Player, Node)
	end)
	
	PLS.PlayerAdded:Connect(function(Player)
		sessionIds[Player] = HTP:GenerateGUID(false)
		nodesCompleted[Player] = {}
		fishCleaned[Player] = 0
	end)
	
	PLS.PlayerRemoving:Connect(function(Player)
		pendingEconomyLogs[Player] = nil
		sessionIds[Player] = nil
		nodesCompleted[Player] = nil
		fishCleaned[Player] = nil
	end)
	
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		local node: string?
		
		if Prompt:HasTag('ZapperPrompt') then
			node = 'ZappedFish'
		elseif Prompt:HasTag('ViewOrderPrompt') then
			node = 'ViewedAnOrder'
		elseif Prompt:HasTag('JoinGroupPrompt') then
			node = 'ViewedGroupPrompt'
		elseif Prompt:HasTag('HankPrompt') then
			node = 'TalkedToHank'
		elseif Prompt:HasTag('GizmoPrompt') then
			node = 'TalkedToGizmoGill'
		elseif Prompt:HasTag('VelvetPrompt') then
			node = 'TalkedToVelvet'
		elseif Prompt:HasTag('FishclopediaPrompt') then
			node = 'InteractedWithFishclopedia'
		end
		
		if not node then
			return
		end
		
		AnalyticsServiceServer:LogJourney(Player, node)
	end)
end

-- add to player pending economy log
function AnalyticsServiceServer:AddToPending(Player: Player, Economy: string, FlowType: Enum.AnalyticsEconomyFlowType, TransactionType: string, Amount: number, CustomData: {[string]: number | string}?)
	local plrLogs = pendingEconomyLogs[Player]
	
	if not plrLogs then
		pendingEconomyLogs[Player] = {
			[Economy] = {
				FlowType = FlowType,
				TransactionType = TransactionType,
				Amount = Amount,
				CustomData = CustomData
			}
		}
		
		return
	end

	local oldLog = plrLogs[Economy]
	
	if not oldLog then
		pendingEconomyLogs[Player][Economy] = {
			FlowType = FlowType,
			TransactionType = TransactionType,
			Amount = Amount,
			CustomData = CustomData
		}

		return
	end

	local changedCustom = false

	if oldLog.CustomData and CustomData then
		for key, value in oldLog.CustomData do
			if not CustomData[key] or CustomData[key] ~= value then
				changedCustom = true
				break
			end
		end
	elseif CustomData then
		changedCustom = true
	end
	
	if oldLog.FlowType ~= FlowType then
		AnalyticsServiceServer:Flush(Player, Economy)
	elseif oldLog.TransactionType ~= TransactionType then
		AnalyticsServiceServer:Flush(Player, Economy)
	elseif changedCustom then
		AnalyticsServiceServer:Flush(Player, Economy)
	end

	local flushed = pendingEconomyLogs[Player][Economy]
	
	if flushed then
		flushed.Amount += Amount
	else
		pendingEconomyLogs[Player][Economy] = {
			FlowType = FlowType,
			TransactionType = TransactionType,
			Amount = Amount,
			CustomData = CustomData
		}
	end
end

-- flush player economy log
function AnalyticsServiceServer:Flush(Player: Player, Economy: string)
	local plrLogs = pendingEconomyLogs[Player]
	local pendingLog = plrLogs and plrLogs[Economy]
	if not pendingLog then
		return
	end

	pendingEconomyLogs[Player][Economy] = nil
	
	local endingBalance = DAT_Server:get(Player, 'Shells')
	local mutation = pendingLog.CustomData and pendingLog.CustomData.Mutation
	
	if Economy == 'Station Coins' then
		endingBalance = DAT_Server:get(Player, 'StationCoins')
	elseif Economy == 'Mutation Currency' and typeof(mutation) == 'string' then
		endingBalance = DAT_Server:get(Player, {'MutationCurrencies', mutation})
	end
	
	ANS:LogEconomyEvent(Player, pendingLog.FlowType, Economy, pendingLog.Amount, endingBalance, pendingLog.TransactionType, nil, pendingLog.CustomData)
end

-- log player journey
function AnalyticsServiceServer:LogJourney(Player: Player, Node: string)
	local completed = nodesCompleted[Player]
	if not completed then
		return
	end
	
	if Node == 'CleanedFish' then
		local cleaned = fishCleaned[Player]

		if cleaned >= 10 then
			return
		end
		
		cleaned += 1
		
		Node = 'CleanedFish'..cleaned
		
		fishCleaned[Player] = cleaned
	end
	
	if completed[Node] then
		return
	end
	
	nodesCompleted[Player][Node] = true
	
	ANS:LogJourneyEvent(Player, journeyName, Node, sessionIds[Player])
end

return AnalyticsServiceServer
