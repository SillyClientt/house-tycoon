--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local AnalyticsServerSignals = {
	Track = Signal() :: Signal.Signal<Player, string, number?, string?>,
	Economy = Signal() :: Signal.Signal<Player, string, Enum.AnalyticsEconomyFlowType, number, string, string>
}

return AnalyticsServerSignals
