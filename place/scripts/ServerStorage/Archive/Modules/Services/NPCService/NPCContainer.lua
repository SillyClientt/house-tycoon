--!strict
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local DAT_TYPES = require(RPS.Modules.Types.DataTypes)

local NPCContainer: {[Player]: {
	Plot: typeof(WKS.Plots.Plot),
	Positions: Folder,
	Graph: {[Vector3Value]: {Vector3Value}},
	KingdomState: 'Peace' | 'War',
	SignificantPositions: {
		GateEntrance: Vector3Value,
	},

	Knights: {[string]: DAT_TYPES.AmbientNPCData},
	Farm1: {DAT_TYPES.AmbientNPCData},
	Farm2: {DAT_TYPES.AmbientNPCData},
	Housing1: {DAT_TYPES.AmbientNPCData},
	Housing2: {DAT_TYPES.AmbientNPCData},
	Housing3: {DAT_TYPES.AmbientNPCData},
	Nobles: {DAT_TYPES.AmbientNPCData},
	Guards: {DAT_TYPES.AmbientNPCData}
}} = {}

return NPCContainer
