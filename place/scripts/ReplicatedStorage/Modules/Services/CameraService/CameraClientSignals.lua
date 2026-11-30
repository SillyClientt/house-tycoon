--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local CameraClientSignals = {
	ViewToggled = Signal() :: Signal.Signal<>,
	Turned = Signal() :: Signal.Signal<>,
	ViewChanged = Signal() :: Signal.Signal<boolean>
}

return CameraClientSignals
