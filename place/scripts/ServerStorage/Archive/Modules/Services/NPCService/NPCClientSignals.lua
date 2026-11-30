--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)
local DAT_TYPES = require(RPS.Modules.Types.DataTypes)

local DecisionClientSignals = {
	TroopStationed = Signal() :: Signal.Signal<Player, DAT_TYPES.AmbientNPCData, number | string>
}

return DecisionClientSignals
