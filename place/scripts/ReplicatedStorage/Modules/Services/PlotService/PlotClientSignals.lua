--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local PlotClientSignals = {
	PlotChanged = Signal() :: Signal.Signal<Model?>,
	StoryChanged = Signal() :: Signal.Signal<number>
}

return PlotClientSignals
