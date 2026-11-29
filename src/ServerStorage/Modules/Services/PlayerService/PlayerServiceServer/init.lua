--!strict
local PlayerServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local DEFAULT_DATA = require(script.DefaultData)

local testing = RNS:IsStudio() and WKS:GetAttribute('Testing') == true

function PlayerServiceServer:Init()
	DAT_Server:init({
		template = DEFAULT_DATA,
		profileStoreIndex = 'Public v0',
		resetData = if RNS:IsStudio() and WKS:GetAttribute('ResetData') == true then true else nil,
		useMock = if testing then true else nil,
	})

	local function load(Player: Player)
		DAT_Server:waitForData(Player)
	end

	PLS.PlayerAdded:Connect(load)

	for _, player in PLS:GetPlayers() do
		task.spawn(load, player)
	end

	task.spawn(function()
		while true do
			local waited = task.wait(1)

			for _, player in PLS:GetPlayers() do
				if DAT_Server:hasProfile(player) then
					DAT_Server:update(player, 'TotalTimePlayed', function(Old: number?)
						return (Old or 0) + waited
					end)
				end
			end
		end
	end)
end

return PlayerServiceServer
