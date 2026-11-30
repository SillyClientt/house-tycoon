--!strict
local PlayerServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local PPS = game:GetService('ProximityPromptService')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')
local HTP = game:GetService('HttpService')
local ANS = game:GetService('AnalyticsService')

local DRS_UTILS = require(RPS.Modules.Utils.DressUtils)
local CLN_UTILS = require(RPS.Modules.Utils.CollisionUtils)
local DAT_Server = require(RPS.Modules.Packages.DataService).server

local now = DateTime.now().UnixTimestampMillis/1000

local testOwned = true

local playtimeStepNames = {
	[1] = 'Joined',
	[2] = 'Played 1 minute',
	[3] = 'Played 3 minutes',
	[4] = 'Played 5 minutes',
	[5] = 'Played 10 minutes',
	[6] = 'Played 15 minutes',
	[7] = 'Played 20 minutes',
	[8] = 'Played 30 minutes'
}

local testData = require(script.TestData)
local initialData = require(script.DefaultData)

local sessionIds: {[Player]: string} = {}
local stepReached: {[Player]: number} = {}
local stepThresholds = {
	[1] = 0,
	[2] = 60,
	[3] = 180,
	[4] = 300,
	[5] = 600,
	[6] = 900,
	[7] = 1200,
	[8] = 1800
}

-- initialize player service server-side
function PlayerServiceServer:Init()
	DAT_Server:init({
		template = WKS:GetAttribute('Testing') and RNS:IsStudio() and testData or initialData,
		
		profileStoreIndex = 'Public v0',
		resetData = RNS:IsStudio() and WKS:GetAttribute('ResetData') or nil,
		useMock = RNS:IsStudio() and WKS:GetAttribute('Testing') or nil
		--overridenUserId = 11244616138
	})

	PLS.PlayerAdded:Connect(function(Player)
		sessionIds[Player] = HTP:GenerateGUID(false)
		stepReached[Player] = 1
		
		ANS:LogFunnelStepEvent(Player, 'Playtime', sessionIds[Player], 1, playtimeStepNames[1])
		
		local data = DAT_Server:waitForData(Player)
		
		local char = Player.Character
		
		if char then
			if DAT_Server:get(Player, 'Onboarding') ~= 'Coronation' then
				DRS_UTILS.WearCrown(char, 'Normal')
			end
			
			CLN_UTILS.SetCollisionGroup(char, 'Player')
		end
		
		Player.CharacterAdded:Connect(function(Character)
			if DAT_Server:get(Player, 'Onboarding') ~= 'Coronation' then
				DRS_UTILS.WearCrown(Character, 'Normal')
			end
			
			CLN_UTILS.SetCollisionGroup(Character, 'Player')
		end)
	end)
	
	PLS.PlayerRemoving:Connect(function(Player)
		sessionIds[Player] = nil
		stepReached[Player] = nil
	end)
	
	--[[task.spawn(function()
		while true do
			local waited = task.wait(1)
			
			for _, plr in PLS:GetPlayers() do
				local data = DAT_Server:waitForData(plr)
				local newTime = data:get('TotalTimePlayed') + waited
				
				data:update('TotalTimePlayed', function(Old)
					return Old + waited
				end)
								
				local sessionId = sessionIds[plr]
				
				if not sessionId then
					continue
				end
				
				local reached = stepReached[plr]
				local newStep: number?
				
				for step, threshold in stepThresholds do
					if reached >= step then
						continue
					end
					
					if newTime >= threshold and step > reached then
						newStep = step
					end
				end
				
				if not newStep then
					continue
				end
				
				stepReached[plr] = newStep
				
				ANS:LogFunnelStepEvent(plr, 'Playtime', sessionId, newStep, playtimeStepNames[newStep])
			end
		end
	end)]]
end

return PlayerServiceServer
