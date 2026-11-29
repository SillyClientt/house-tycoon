--!strict
local ThemeConfigs = {}

ThemeConfigs.Ink = Color3.fromRGB(42, 30, 63)
ThemeConfigs.Cream = Color3.fromRGB(255, 244, 224)
ThemeConfigs.Paper = Color3.fromRGB(250, 236, 210)

ThemeConfigs.Shade = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(238, 234, 246)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 178, 218))
})

ThemeConfigs.Colors = {
	Coral = Color3.fromRGB(242, 115, 75),
	Berry = Color3.fromRGB(217, 76, 122),
	Violet = Color3.fromRGB(108, 84, 214),
	Sky = Color3.fromRGB(62, 142, 222),
	Plum = Color3.fromRGB(66, 50, 128),
	Leaf = Color3.fromRGB(46, 158, 99),
	Sun = Color3.fromRGB(247, 183, 49),
	Cherry = Color3.fromRGB(226, 74, 74),
	Teal = Color3.fromRGB(35, 168, 158),
	Night = Color3.fromRGB(45, 36, 88)
}

ThemeConfigs.Remap = {
	{From = Color3.fromRGB(255, 140, 40), To = 'Coral'},
	{From = Color3.fromRGB(255, 95, 180), To = 'Berry'},
	{From = Color3.fromRGB(150, 90, 255), To = 'Violet'},
	{From = Color3.fromRGB(60, 170, 255), To = 'Sky'},
	{From = Color3.fromRGB(70, 150, 255), To = 'Sky'},
	{From = Color3.fromRGB(95, 75, 215), To = 'Plum'},
	{From = Color3.fromRGB(80, 210, 80), To = 'Leaf'},
	{From = Color3.fromRGB(255, 205, 40), To = 'Sun'},
	{From = Color3.fromRGB(255, 70, 90), To = 'Cherry'},
	{From = Color3.fromRGB(45, 35, 100), To = 'Night'}
}

return ThemeConfigs
