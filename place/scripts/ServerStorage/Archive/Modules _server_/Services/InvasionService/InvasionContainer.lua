--!strict
local RPS = game:GetService('ReplicatedStorage')

local DAT_TYPES = require(RPS.Modules.Types.DataTypes)

local InvasionContainer: {[Player]: {Defenders: {Tag: string, Data: {DAT_TYPES.TroopData}}, Invaders: {Tag: string, Data: {DAT_TYPES.TroopData}}}} = {}

return InvasionContainer
