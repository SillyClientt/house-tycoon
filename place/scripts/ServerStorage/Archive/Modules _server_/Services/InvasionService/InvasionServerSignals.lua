--!strict
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local Signal = require(RPS.Modules.Packages.Signal)

local InvasionServerSignals = {
	BeginInvasion = Signal() :: Signal.Signal<Player, typeof(WKS.Plots.Plot)>,
}

return InvasionServerSignals
