--!strict
local AnimalConfigs = {}

AnimalConfigs.Species = {
	Cow = {Zone = 'Farm', Count = 3, Speed = 3.5, Graze = true, Wag = 3, Sound = 'rbxassetid://124453455193367', Volume = 0.5},
	Sheep = {Zone = 'Farm', Count = 4, Speed = 3.5, Graze = true, Sound = 'rbxassetid://97263108343290', Volume = 0.45},
	Pig = {Zone = 'Farm', Count = 2, Speed = 3, Graze = true, Wag = 6, Sound = 'rbxassetid://81530162179665', Volume = 0.4},
	Chicken = {Zone = 'Farm', Count = 5, Speed = 4, Graze = true, Sound = 'rbxassetid://77584650945481', Volume = 0.4, Extra = 'rbxassetid://117258272952237'},
	Rabbit = {Zone = 'Meadow', Count = 8, Speed = 7, Hop = true, Graze = true},
	Squirrel = {Zone = 'Trees', Count = 6, Speed = 9, Hop = true},
	Duck = {Zone = 'Shore', Count = 3, Speed = 2.5, Sound = 'rbxassetid://140601322851309', Volume = 0.35},
	Cat = {Zone = 'Hub', Count = 3, Speed = 4, Wag = 2, Sound = 'rbxassetid://134699420140804', Volume = 0.35},
	Dog = {Zone = 'Hub', Count = 3, Speed = 6, Wag = 10, Sound = 'rbxassetid://135016436724006', Volume = 0.35}
}

AnimalConfigs.Farm = {Center = Vector3.new(330, 0, -330), Radius = 75}
AnimalConfigs.Hub = {Radius = 92}
AnimalConfigs.Meadow = {Min = 175, Max = 620}

AnimalConfigs.Swimmers = 4
AnimalConfigs.Birds = 6

AnimalConfigs.SoundRange = 110
AnimalConfigs.SoundEvery = {12, 35}
AnimalConfigs.AnimateRange = 220
AnimalConfigs.PlotMargin = 6

return AnimalConfigs
