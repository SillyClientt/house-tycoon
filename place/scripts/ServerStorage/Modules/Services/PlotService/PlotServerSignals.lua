--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local PlotServerSignals = {
	Released = Signal() :: Signal.Signal<Model, Player?>,
	Claimed = Signal() :: Signal.Signal<Player, Model>
}

return PlotServerSignals
