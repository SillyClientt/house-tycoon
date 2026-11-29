--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

local FurnitureClientSignals = {
	CatalogueToggled = Signal() :: Signal.Signal<>,
	ItemSelected = Signal() :: Signal.Signal<string>,
	PlacingChanged = Signal() :: Signal.Signal<string?>
}

return FurnitureClientSignals
