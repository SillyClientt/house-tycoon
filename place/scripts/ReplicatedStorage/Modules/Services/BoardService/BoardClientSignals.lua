--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local BoardClientSignals = {
	Focused = Signal() :: Signal.Signal<Instance?>,
	ExitRequested = Signal() :: Signal.Signal<>
}

return BoardClientSignals
