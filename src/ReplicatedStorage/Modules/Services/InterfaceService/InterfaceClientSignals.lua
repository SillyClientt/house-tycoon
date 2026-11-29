--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local InterfaceClientSignals = {
	Notify = Signal() :: Signal.Signal<string, Color3, string?>,
	Celebrate = Signal() :: Signal.Signal<string, string, Color3?>,
	JobsToggled = Signal() :: Signal.Signal<>
}

return InterfaceClientSignals
