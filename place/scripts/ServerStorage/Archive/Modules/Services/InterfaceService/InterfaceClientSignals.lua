--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local DecisionClientSignals = {
	Notify = Signal() :: Signal.Signal<string, Color3?>
}

return DecisionClientSignals
