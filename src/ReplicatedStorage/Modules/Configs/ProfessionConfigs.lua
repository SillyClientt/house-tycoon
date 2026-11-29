--!strict
local ProfessionConfigs = {}

ProfessionConfigs.Tracks = {
	{Id = 'Hut', Name = 'Hut Maker', Types = {'Hut', 'Tiny'}, Color = Color3.fromRGB(255, 170, 70)},
	{Id = 'Cottage', Name = 'Cottage Crafter', Types = {'Cottage'}, Color = Color3.fromRGB(120, 200, 110)},
	{Id = 'Family', Name = 'Family Builder', Types = {'Family'}, Color = Color3.fromRGB(90, 170, 255)},
	{Id = 'Villa', Name = 'Villa Designer', Types = {'Villa'}, Color = Color3.fromRGB(60, 200, 200)},
	{Id = 'Mansion', Name = 'Mansion Master', Types = {'Mansion'}, Color = Color3.fromRGB(170, 120, 255)},
	{Id = 'Palace', Name = 'Palace Architect', Types = {'Palace'}, Color = Color3.fromRGB(255, 200, 60)},
	{Id = 'Renovation', Name = 'Fixer Upper', Types = {'Renovation'}, Color = Color3.fromRGB(230, 120, 80)},
	{Id = 'Free', Name = 'Dream Architect', Types = {'Free'}, Color = Color3.fromRGB(255, 120, 190)}
}

ProfessionConfigs.Levels = {0, 2, 5, 9, 14, 20, 28, 38, 50, 65}

ProfessionConfigs.SellBonus = 0.05

ProfessionConfigs.Tiers = {
	{Level = 1, Name = 'NORMAL CLIENT', Bonus = 1},
	{Level = 3, Name = 'RICH CLIENT', Bonus = 1.2},
	{Level = 6, Name = 'VIP CLIENT', Bonus = 1.45},
	{Level = 9, Name = 'ROYAL CLIENT', Bonus = 1.75}
}

ProfessionConfigs.Perks = {
	{Level = 2, Text = '+5% SELL VALUE PER LEVEL'},
	{Level = 3, Text = 'RICH CLIENTS START SHOWING UP'},
	{Level = 6, Text = 'VIP CLIENTS PAY EVEN MORE'},
	{Level = 9, Text = 'ROYAL CLIENTS!'},
	{Level = 10, Text = 'LEGEND OF THE TRADE'}
}

return ProfessionConfigs
