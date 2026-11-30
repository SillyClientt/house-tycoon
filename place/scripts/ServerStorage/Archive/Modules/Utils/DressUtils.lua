--!strict
local DressUtils = {}

local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService("TweenService")
local PLS = game:GetService('Players')
local GUI = game:GetService('GuiService')

local tweens: {[Instance]: Tween} = {}
local initCF: {[Instance]: CFrame} = {}

-- wear accessories on character
function DressUtils.DressUp(Character: Model, Accessories: {Accessory | Pants | Shirt}, Tag: string?, WithoutHair: boolean?)
	local clothed = {} :: {Accessory | Pants | Shirt}
	
	for _, accessory in Accessories do
		local att = accessory:FindFirstChildWhichIsA('Attachment', true) :: Attachment?
		
		for _, worn in Character:GetChildren() do
			if not worn:IsA('Accessory') and not worn:IsA('Shirt') and not worn:IsA('Pants') then
				continue
			end
			
			if worn:GetAttribute('Hair') then
				local basePart = worn:FindFirstChildWhichIsA('BasePart') :: BasePart
				basePart.Transparency = WithoutHair and 1 or 0
				continue
			end
			
			if table.find(clothed, worn) then
				continue
			end
			
			if worn:IsA("Accessory") and att and worn:FindFirstChild(att.Name, true) then
				worn:Destroy()
			elseif worn:IsA('Pants') or worn:IsA('Shirt') then
				worn:Destroy()
			elseif Tag and worn:GetAttribute(Tag) then
				worn:Destroy()
			end
		end
		
		local clone = accessory:Clone()
		
		if Tag then
			clone:SetAttribute(Tag, true)
		end
		
		clone.Parent = Character

		if clone:IsA('Accessory') then
			local part = clone:FindFirstChildWhichIsA('BasePart') :: BasePart
			local att = part:FindFirstChildWhichIsA('Attachment') :: Attachment
			local constraint = part:FindFirstChildOfClass('RigidConstraint') :: RigidConstraint

			if not constraint then
				local newConstraint = Instance.new('RigidConstraint')
				newConstraint.Attachment0 = att
				newConstraint.Parent = att.Parent
				newConstraint.Name = 'AccessoryRigidConstraint'

				constraint = newConstraint
			end

			local att1: Attachment
			for _, child in Character:GetChildren() do
				if not child:IsA('BasePart') then
					continue
				end

				local charAtt = child:FindFirstChild(att.Name) :: Attachment?

				if charAtt then
					att1 = charAtt
					break
				end
			end
			
			part.CanCollide = false
			part.Anchored = false
			part.Massless = true
			part.Position = att1.WorldPosition
			constraint.Attachment1 = att1
		end
		
		table.insert(clothed, clone)
	end
end

-- wear clothes on character
function DressUtils.DressClothes(Character: Model, Shirt: Shirt?, Pants: Pants?)
	for _, child in Character:GetChildren() do
		if child:IsA("Shirt") and Shirt then
			child:Destroy()
		elseif child:IsA('Pants') and Pants then
			child:Destroy()
		end
	end
	
	if Shirt then
		local clone = Shirt:Clone()
		clone.Parent = Character
	end
	
	if Pants then
		local clone = Pants:Clone()
		clone.Parent = Character
	end
end

-- wear player crown
function DressUtils.WearCrown(Character: Model, Type: string): Accessory
	local crown = RPS.Assets.Accessories.Crowns:FindFirstChild(Type) :: Accessory?
	if not crown then
		error('crown not found '..Type)
	end
	
	local clone = crown:Clone()
	clone.Parent = Character
	
	return clone
end

return DressUtils
