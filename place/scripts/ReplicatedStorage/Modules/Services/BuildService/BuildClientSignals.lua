--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local BuildClientSignals = {
	BuildToggled = Signal() :: Signal.Signal<>,
	ToolSelected = Signal() :: Signal.Signal<string>,
	MaterialSelected = Signal() :: Signal.Signal<string, string>,
	ModeChanged = Signal() :: Signal.Signal<string>,
	PaintTabChanged = Signal() :: Signal.Signal<string>,
	MirrorChanged = Signal() :: Signal.Signal<boolean>,
	RiseChanged = Signal() :: Signal.Signal<number>,
	RoofsHiddenChanged = Signal() :: Signal.Signal<boolean>,
	ColourPicked = Signal() :: Signal.Signal<Instance?, number?>,
	ColourModeChanged = Signal() :: Signal.Signal<string>
}

return BuildClientSignals
