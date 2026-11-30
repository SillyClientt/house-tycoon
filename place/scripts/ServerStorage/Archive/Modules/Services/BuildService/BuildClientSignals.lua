--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local BuildClientSignals = {
	BuildActivated = Signal() :: Signal.Signal<>
}

return BuildClientSignals
