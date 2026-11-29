--!strict
local EffectsUtils = {}

local DBS = game:GetService('Debris')
local WKS = game:GetService('Workspace')

function EffectsUtils.PlaySound(Sound: Sound, Position: Vector3)
	local anchor = Instance.new('Part')
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = Position
	anchor.Parent = WKS

	local sound = Sound:Clone()
	sound.Parent = anchor
	sound:Play()

	DBS:AddItem(anchor, math.max(sound.TimeLength, 2) + 1)
end

return EffectsUtils
