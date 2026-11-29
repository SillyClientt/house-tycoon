--!strict
local EventConfigs = {}

EventConfigs.Gap = {300, 720}
EventConfigs.FirstDelay = {60, 240}

EventConfigs.Timed = {
	ThemeRush = {Name = 'THEME RUSH', Text = 'BUILD IN THE %s STYLE FOR x1.5 CASH!', Bonus = 1.5, Duration = 300, Icon = 'Paint', Color = Color3.fromRGB(217, 76, 122)},
	Celebrity = {Name = 'CELEBRITY CLIENT', Text = 'A STAR WANTS A HOUSE! CHECK THE JOB BOARD FOR x2 CASH!', Bonus = 2, Duration = 300, Icon = 'Star', Color = Color3.fromRGB(226, 160, 40)},
	SpeedBuild = {Name = 'SPEED BUILD', Text = 'TAKE A JOB NOW AND FINISH IN 4 MINUTES FOR +50%!', Bonus = 1.5, Limit = 240, Duration = 300, Icon = 'Turn', Color = Color3.fromRGB(242, 115, 75)},
	OpenHouse = {Name = 'OPEN HOUSE', Text = 'VISIT HOUSES AND PRESS LIKE ON THE BEST ONES!', Duration = 240, Prizes = {3000, 1500, 750}, Trophies = {'GoldTrophy', 'SilverTrophy', 'BronzeTrophy'}, Icon = 'House', Color = Color3.fromRGB(46, 158, 99)},
	Rain = {Name = 'RAINY DAY', Text = 'HOUSES WITH A GREAT ROOF SELL FOR +30%!', Bonus = 1.3, Aspect = 'Roof', Need = 8, Duration = 300, Icon = 'Rain', Color = Color3.fromRGB(62, 142, 222)},
	Heatwave = {Name = 'HEATWAVE', Text = 'HOUSES WITH LOTS OF DOORS & WINDOWS SELL FOR +30%!', Bonus = 1.3, Aspect = 'Openings', Need = 8, Duration = 300, Icon = 'Sun', Color = Color3.fromRGB(226, 110, 50)}
}

EventConfigs.Order = {'ThemeRush', 'Rain', 'Celebrity', 'SpeedBuild', 'Heatwave', 'OpenHouse'}

EventConfigs.Surprises = {
	Twins = {Short = 'ONE MORE BEDROOM', Text = 'TWINS ARE ON THE WAY! ADD ONE MORE BEDROOM'},
	Pet = {Short = 'A SPOT FOR THE PET', Text = 'THEY GOT A PUPPY! ADD A SPOT FOR THE PET'},
	Office = {Short = 'A HOME OFFICE', Text = 'NEW JOB FROM HOME! ADD A HOME OFFICE'},
	Garden = {Short = 'A GARDEN', Text = 'THEY LOVE FLOWERS! ADD 3 YARD ITEMS'},
	Bright = {Short = 'A BRIGHT HOME', Text = 'THEY HATE DARK ROOMS! MAKE IT BRIGHT'},
	Plants = {Short = '4 PLANTS', Text = 'THEY WANT IT GREEN! ADD 4 PLANTS'}
}

EventConfigs.SurpriseBonus = 1.3
EventConfigs.SurpriseDelay = {60, 150}
EventConfigs.SurpriseChance = 0.6

EventConfigs.InspectorDelay = 150
EventConfigs.InspectorBonus = 1.1
EventConfigs.InspectorNeeds = {Lighting = 6, Rooms = 5, Openings = 5}
EventConfigs.InspectorTiles = 8

EventConfigs.Challenges = {
	{Id = 'Stars', Text = 'SELL OR RENT 12 HOUSES WITH 4+ STARS', Goal = 12, Reward = 2500},
	{Id = 'Gym', Text = 'FINISH 8 HOUSES WITH A HOME GYM', Goal = 8, Reward = 2000},
	{Id = 'Playroom', Text = 'FINISH 8 HOUSES WITH A PLAYROOM', Goal = 8, Reward = 2000},
	{Id = 'Floors', Text = 'FINISH 6 HOUSES WITH 2+ FLOORS', Goal = 6, Reward = 3000},
	{Id = 'Fixer', Text = 'FIX UP 5 OLD HOUSES', Goal = 5, Reward = 2500},
	{Id = 'Free', Text = 'SELL 8 FREE BUILD DREAM HOUSES', Goal = 8, Reward = 2000}
}

EventConfigs.Seasons = {
	{Id = 'Ramadan', Name = 'RAMADAN & EID', Dates = {{2026, 2, 17, 2026, 3, 23}, {2027, 2, 7, 2027, 3, 13}, {2028, 1, 27, 2028, 3, 2}, {2029, 1, 15, 2029, 2, 19}}},
	{Id = 'Winter', Name = 'WINTER', Months = {12, 1, 2}},
	{Id = 'Spring', Name = 'SPRING', Months = {3, 4, 5}},
	{Id = 'Summer', Name = 'SUMMER', Months = {6, 7, 8}},
	{Id = 'Autumn', Name = 'AUTUMN', Months = {9, 10, 11}}
}

EventConfigs.RenovationChance = 0.3

return EventConfigs
