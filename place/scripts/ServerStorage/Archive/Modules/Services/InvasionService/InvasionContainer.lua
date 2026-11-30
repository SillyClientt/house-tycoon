--!strict
local RPS = game:GetService('ReplicatedStorage')

local DAT_TYPES = require(RPS.Modules.Types.DataTypes)

local InvasionContainer: {[Player]: {Battling: boolean, Invasion: string, Knights: {[string]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}}, Guards: {[number]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}}, Invaders: {[number]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}}}} = {}

return InvasionContainer
