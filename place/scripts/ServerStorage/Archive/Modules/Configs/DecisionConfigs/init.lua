--!strict
local RPS = game:GetService('ReplicatedStorage')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)

local DecisionConfigs: {Decisions: {[string]: CFG_TYPES.DecisionConfig}} = {
	Decisions = {}
}

for _, child in script:GetChildren() do
	if child:IsA('ModuleScript') then
		DecisionConfigs.Decisions[child.Name] = require(child) :: CFG_TYPES.DecisionConfig
	end
end

return DecisionConfigs
