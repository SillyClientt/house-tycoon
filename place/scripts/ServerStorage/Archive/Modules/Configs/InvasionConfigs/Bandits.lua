--!strict
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)

local Bandits: CFG_TYPES.InvasionConfig = {
	Name = 'Bandits',
	MinThreatTier = 1,
	UnitPool = {'Bandit', 'Brute', 'Reaver'},
}

return Bandits
