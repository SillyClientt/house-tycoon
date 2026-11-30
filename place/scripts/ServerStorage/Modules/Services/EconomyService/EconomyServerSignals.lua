--!strict
local RPS = game:GetService('ReplicatedStorage')

local Signal = require(RPS.Modules.Packages.Signal)

export type Payment = {
	Dirhams: number?,
	Reputation: number?,
	Prestige: number?,
	Transaction: Enum.AnalyticsEconomyTransactionType?,
}

local EconomyServerSignals = {
	Reward = Signal() :: Signal.Signal<Player, Payment, string?>,
	Deduct = Signal() :: Signal.Signal<Player, Payment, string?>,
}

return EconomyServerSignals
