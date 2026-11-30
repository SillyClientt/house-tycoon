--!strict
local WorldServiceClient = {}

local RPS = game:GetService('ReplicatedStorage')
local PLS = game:GetService('Players')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local ANM_UTILS = require(RPS.Modules.Utils.AnimationUtils)
local CHR_UTILS = require(RPS.Modules.Utils.CharacterUtils)

local snapshots: {
	[string]: {
		[string]: {
			Category: string,
			Color: string,
			Hair: string,
			Name: string,
			State: string
		}
	}
} = {}

local ambientNPCs: {[string]: Model} = {}
local playerNPCs: {[string]: Model} = {}

local MAX_NPCS = 20
local MAX_AMBIENT_NPCS = 30

-- initialize world service client-side
function WorldServiceClient:Init()
	RPS.Remotes.WorldService.Ready.OnClientEvent:Connect(function(Snapshots: any)
		snapshots = Snapshots
	end)
	
	RPS.Remotes.WorldService.Ready:FireServer()
	
	RPS.Remotes.WorldService.AddNPC.OnClientEvent:Connect(function(Data: {
			Id: string,
			Category: string,
			Color: string,
			Hair: string,
			Name: string,
			State: string,
			Player: string
		})
		
		WorldServiceClient:AddNPC(Data)
	end)
	
	RPS.Remotes.WorldService.UpdateState.OnClientEvent:Connect(function(Id: string, State: string, Player: string)
		WorldServiceClient:UpdateState(Id, State, Player)
	end)
end

-- rebuild snapshot
function WorldServiceClient:RebuildSnapshots()
	for i = 1, MAX_NPCS do
		
	end
end

-- update state
function WorldServiceClient:UpdateState(Id: string, State: string, Player: string)
	if not snapshots[Player] or not snapshots[Player][Id] then
		return
	end
	
end

-- add npc
function WorldServiceClient:AddNPC(Data: {
	Id: string,
	Category: string,
	Color: string,
	Hair: string,
	Name: string,
	State: string,
	Player: string
	})

	local data = {
		Category = Data.Category,
		Color = Data.Color,
		Hair = Data.Hair,
		Name = Data.Name,
		State = Data.State
	}

	snapshots[Data.Player] = snapshots[Data.Player] or {}
	snapshots[Data.Player][Data.Id] = data
end

-- add ambient npcs
function WorldServiceClient:AddAmbientNPCs()
	
end

return WorldServiceClient
