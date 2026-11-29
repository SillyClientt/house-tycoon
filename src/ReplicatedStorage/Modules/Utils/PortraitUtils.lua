--!strict
local PortraitUtils = {}

local RPS = game:GetService('ReplicatedStorage')

local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CHEEK = Color3.fromRGB(255, 130, 150)

local HAIR_COLORS = {
	Color3.fromRGB(40, 30, 25),
	Color3.fromRGB(90, 55, 30),
	Color3.fromRGB(150, 95, 45),
	Color3.fromRGB(230, 190, 100),
	Color3.fromRGB(200, 80, 40),
	Color3.fromRGB(30, 30, 35)
}

local HAIRDOS = {'Short', 'Bun', 'Long', 'Spiky'}

local function getSeed(Name: string): number
	local seed = 7

	for index = 1, #Name do
		seed = (seed * 31 + string.byte(Name, index)) % 1000003
	end

	return seed
end

local function shape(Parent: Instance, Name: string, Size: UDim2, Position: UDim2, Color: Color3, Z: number, Round: boolean?, Stroke: number?): Frame
	local frame = Instance.new('Frame')
	frame.Name = Name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = Size
	frame.Position = Position
	frame.BackgroundColor3 = Color
	frame.BorderSizePixel = 0
	frame.ZIndex = Z
	frame.Parent = Parent

	local corner = Instance.new('UICorner')
	corner.CornerRadius = if Round then UDim.new(1, 0) else UDim.new(0.35, 0)
	corner.Parent = frame

	if Stroke then
		local stroke = Instance.new('UIStroke')
		stroke.Thickness = Stroke
		stroke.Color = INK
		stroke.Parent = frame
	end

	return frame
end

local function drawHair(Parent: Frame, Hairdo: string, Color: Color3, Z: number, Line: number)
	if Hairdo == 'Long' then
		shape(Parent, 'HairBack', UDim2.fromScale(0.58, 0.56), UDim2.fromScale(0.5, 0.52), Color, Z - 2, false, Line)
	end

	shape(Parent, 'HairTop', UDim2.fromScale(0.52, 0.22), UDim2.fromScale(0.5, 0.27), Color, Z, false, Line)

	if Hairdo == 'Bun' then
		shape(Parent, 'Bun', UDim2.fromScale(0.2, 0.2), UDim2.fromScale(0.5, 0.12), Color, Z - 1, true, Line)
	elseif Hairdo == 'Spiky' then
		for index, x in {0.36, 0.5, 0.64} do
			local spike = shape(Parent, 'Spike', UDim2.fromScale(0.14, 0.14), UDim2.fromScale(x, 0.17 - (index % 2) * 0.03), Color, Z - 1, false, Line)
			spike.Rotation = 45
		end
	end
end

function PortraitUtils.Draw(Parent: Instance, Name: string, StyleId: string?, Line: number?): Frame
	local random = Random.new(getSeed(Name))
	local style = StyleId and STL_CONFIGS.Styles[StyleId]
	local outfits = if style then style.Outfits else {Color3.fromRGB(90, 170, 255)}
	local skin = STL_CONFIGS.SkinTones[random:NextInteger(1, #STL_CONFIGS.SkinTones)]
	local hair = HAIR_COLORS[random:NextInteger(1, #HAIR_COLORS)]
	local hairdo = HAIRDOS[random:NextInteger(1, #HAIRDOS)]
	local shirt = outfits[random:NextInteger(1, #outfits)]
	local line = Line or 3

	local portrait = Instance.new('Frame')
	portrait.Name = 'Portrait'
	portrait.BackgroundColor3 = if style then style.Colors[1]:Lerp(WHITE, 0.55) else Color3.fromRGB(200, 230, 255)
	portrait.BorderSizePixel = 0
	portrait.ClipsDescendants = true
	portrait.Parent = Parent

	local corner = Instance.new('UICorner')
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = portrait

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = line + 1
	stroke.Color = INK
	stroke.Parent = portrait

	local ratio = Instance.new('UIAspectRatioConstraint')
	ratio.AspectRatio = 1
	ratio.Parent = portrait

	shape(portrait, 'Body', UDim2.fromScale(0.74, 0.42), UDim2.fromScale(0.5, 0.94), shirt, 2, false, line)
	shape(portrait, 'Neck', UDim2.fromScale(0.16, 0.12), UDim2.fromScale(0.5, 0.71), skin, 3, false)

	if StyleId == 'Arab' and random:NextNumber() < 0.6 then
		shape(portrait, 'Scarf', UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.5, 0.5), WHITE, 3, false, line)
		shape(portrait, 'Head', UDim2.fromScale(0.42, 0.44), UDim2.fromScale(0.5, 0.48), skin, 4, true, line)
		shape(portrait, 'Band', UDim2.fromScale(0.6, 0.07), UDim2.fromScale(0.5, 0.23), INK, 6, true)
	else
		shape(portrait, 'Head', UDim2.fromScale(0.48, 0.48), UDim2.fromScale(0.5, 0.45), skin, 4, true, line)
		drawHair(portrait, hairdo, hair, 6, line)
	end

	if StyleId == 'Mexican' and random:NextNumber() < 0.5 then
		shape(portrait, 'HatBrim', UDim2.fromScale(0.86, 0.1), UDim2.fromScale(0.5, 0.24), Color3.fromRGB(235, 200, 110), 8, true, line)
		shape(portrait, 'HatTop', UDim2.fromScale(0.36, 0.2), UDim2.fromScale(0.5, 0.15), Color3.fromRGB(235, 200, 110), 7, false, line)
	end

	for _, x in {0.41, 0.59} do
		shape(portrait, 'Eye', UDim2.fromScale(0.07, 0.09), UDim2.fromScale(x, 0.45), INK, 9, true)
		shape(portrait, 'Glint', UDim2.fromScale(0.025, 0.03), UDim2.fromScale(x + 0.012, 0.435), WHITE, 10, true)
		shape(portrait, 'Cheek', UDim2.fromScale(0.08, 0.05), UDim2.fromScale(x < 0.5 and 0.34 or 0.66, 0.54), CHEEK, 9, true).BackgroundTransparency = 0.25
	end

	local mouth = Instance.new('Frame')
	mouth.Name = 'Mouth'
	mouth.AnchorPoint = Vector2.new(0.5, 0.5)
	mouth.Size = UDim2.fromScale(0.16, 0.06)
	mouth.Position = UDim2.fromScale(0.5, 0.57)
	mouth.BackgroundTransparency = 1
	mouth.ClipsDescendants = true
	mouth.ZIndex = 9
	mouth.Parent = portrait

	local smile = shape(mouth, 'Smile', UDim2.fromScale(1, 2), UDim2.fromScale(0.5, 0), INK, 9, true, line)
	smile.BackgroundTransparency = 1

	return portrait
end

return PortraitUtils
