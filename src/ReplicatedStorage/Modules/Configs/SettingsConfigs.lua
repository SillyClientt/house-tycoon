--!strict
local SettingsConfigs = {}

SettingsConfigs.Master = 1

SettingsConfigs.Groups = {
	{Id = 'Ambience', Name = 'LEAVES & WIND', Default = 0.05, Color = 'Leaf'},
	-- Preview: a short sample played while the slider moves (lakes and animals are far from most streets)
	{Id = 'Water', Name = 'LAKES & WATER', Default = 0.7, Color = 'Sky', Preview = 'rbxassetid://137086424700822'},
	{Id = 'Animals', Name = 'ANIMAL SOUNDS', Default = 0.7, Color = 'Coral', Preview = 'rbxassetid://135016436724006'},
	{Id = 'Building', Name = 'BUILDING SOUNDS', Default = 0.5, Color = 'Sun'},
	{Id = 'Interface', Name = 'BUTTONS & ALERTS', Default = 0.5, Color = 'Violet'}
}

SettingsConfigs.Folders = {
	Construction = 'Building',
	Notification = 'Interface',
	Purchase = 'Interface',
	Interface = 'Interface'
}

SettingsConfigs.Toggles = {
	{Id = 'Snap', Name = 'SNAP FURNITURE TO GRID', Default = true},
	{Id = 'Grid', Name = 'SHOW GRID LINES', Default = true},
	{Id = 'ShowAnimals', Name = 'SHOW ANIMALS', Default = true}
}

SettingsConfigs.SaveDelay = 2

return SettingsConfigs
