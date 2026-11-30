--!strict
local InterfaceConfigs = {}

InterfaceConfigs.Titles = {
	{Houses = 0, Name = 'ROOKIE BUILDER', Color = Color3.fromRGB(170, 170, 190)},
	{Houses = 2, Name = 'HAMMER HERO', Color = Color3.fromRGB(110, 220, 90)},
	{Houses = 5, Name = 'HOUSE WIZARD', Color = Color3.fromRGB(70, 180, 255)},
	{Houses = 10, Name = 'STREET BOSS', Color = Color3.fromRGB(170, 110, 255)},
	{Houses = 20, Name = 'MEGA MAYOR', Color = Color3.fromRGB(255, 150, 50)},
	{Houses = 35, Name = 'LEGEND OF BRICKS', Color = Color3.fromRGB(255, 210, 40)}
}

InterfaceConfigs.ToolKeys = {
	[Enum.KeyCode.One] = 'Wall',
	[Enum.KeyCode.Two] = 'Floor',
	[Enum.KeyCode.Three] = 'Door',
	[Enum.KeyCode.Four] = 'Window',
	[Enum.KeyCode.Five] = 'Roof',
	[Enum.KeyCode.Six] = 'Paint',
	[Enum.KeyCode.Seven] = 'Colour',
	[Enum.KeyCode.Eight] = 'Bulldoze'
}

InterfaceConfigs.Cheers = {'WOOHOO!', 'YIPPEE!', 'AWESOME!', 'SO COOL!', 'NICE ONE!', 'BOOM!'}

return InterfaceConfigs
