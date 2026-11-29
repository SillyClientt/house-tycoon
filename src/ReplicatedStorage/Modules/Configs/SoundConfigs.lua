--!strict
local SoundConfigs = {}

SoundConfigs.Ambience = {
	{Id = 'rbxassetid://9118752742', Volume = 0.05},
	{Id = 'rbxassetid://9119383684', Volume = 0.05}
}

SoundConfigs.Wind = {Id = 'rbxassetid://101209469977806', Volume = 0.05}
SoundConfigs.Water = {Id = 'rbxassetid://137086424700822', Volume = 0.6, Range = 140}

SoundConfigs.Interface = {
	Click = {Id = 'rbxassetid://15675059323', Volume = 0.5},
	Open = {Id = 'rbxassetid://137081214744553', Volume = 0.35},
	Reward = {Id = 'rbxassetid://80854650043151', Volume = 0.6},
	Success = {Id = 'rbxassetid://99465753537158', Volume = 0.6},
	Coins = {Id = 'rbxassetid://1169806635', Volume = 0.5},
	LevelUp = {Id = 'rbxassetid://112485797063762', Volume = 0.6}
}

return SoundConfigs
