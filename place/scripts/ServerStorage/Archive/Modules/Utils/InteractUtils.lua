--!strict
local InteractUtils = {}

-- add a prompt to parent
function InteractUtils.AddPrompt(Parent: Instance, Action: string, Distance: number?): ProximityPrompt
	local prompt = Parent:FindFirstChild('Prompt', true) :: ProximityPrompt?
	
	if prompt then
		prompt.ActionText = Action
		prompt.MaxActivationDistance = Distance or prompt.MaxActivationDistance
		return prompt
	end

	local newAtt = script.PromptAttachment:Clone()
	local newPrompt = newAtt.Prompt
	
	newPrompt.ActionText = Action
	newPrompt.MaxActivationDistance = Distance or newPrompt.MaxActivationDistance
	newPrompt.Style = Enum.ProximityPromptStyle.Custom
	newAtt.Parent = Parent

	return newPrompt
end

return InteractUtils
