--!strict
local CollisionUtils = {}

-- open collision group for instance
function CollisionUtils.SetCollisionGroup(Object: Instance, Group: string)
	if Object:IsA('BasePart') then
		Object.CollisionGroup = Group
	end
	
	for _, desc in Object:GetDescendants() do
		if not desc:IsA('BasePart') then
			continue
		end

		desc.CollisionGroup = Group
	end
end

return CollisionUtils
