--!strict
local NPCServiceServer = {}

local RPS = game:GetService('ReplicatedStorage')
local PLS = game:GetService('Players')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildingConfigs)

local plr = PLS.LocalPlayer :: Player

-- initialize npc service server-side
function NPCServiceServer:Init()
	RPS.Remotes.NPCService.RequestData.OnServerEvent:Connect(function(Player, Target: Player)
		local data = NPCServiceServer:CompileData(Target)
		RPS.Remotes.NPCService.RequestData:FireClient(Player, Target, data)
	end)
end

-- compile data
function NPCServiceServer:CompileData(Player: Player)
	local data = DAT_Server:waitForData(Player)
	local guards = data:get({'PersistentNPCs', 'Guards'}) :: {[number]: any}
	local buildings = data:get('Buildings') :: {[string]: {Level: number}}
	local knights = data:get({'PersistentNPCs', 'Knights'}) :: {[string]: any}

	local barracksConfig = BLD_CONFIGS.Buildings.Barracks[buildings.Barracks.Level]
	local now = DateTime.now().UnixTimestamp

	if #guards < barracksConfig.Guards then
		for i = #guards + 1, barracksConfig.Guards do
			local guard = {
				Level = 1,
				Created = now
			}

			guards[i] = guard
		end

		data:update({'PersistentNPCs', 'Guards'}, function()
			return guards
		end)
	end

	return {
		Knights = knights,
		Guards = guards,
		Buildings = buildings
	}
end

return NPCServiceServer
