--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local HouseServerSignals = {
	RentStarted = Signal() :: Signal.Signal<Model, number>,
	RentEnded = Signal() :: Signal.Signal<Model>,
	Completed = Signal() :: Signal.Signal<Player, {[string]: any}>
}

return HouseServerSignals
