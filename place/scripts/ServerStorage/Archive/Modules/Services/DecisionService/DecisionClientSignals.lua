--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local DecisionClientSignals = {
	DecisionMade = Signal() :: Signal.Signal<string>
}

return DecisionClientSignals
