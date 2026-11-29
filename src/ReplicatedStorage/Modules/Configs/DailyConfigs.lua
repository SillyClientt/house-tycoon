--!strict
local DailyConfigs = {}

DailyConfigs.Streak = {
	{Dirhams = 500},
	{Dirhams = 1000},
	{Dirhams = 1500},
	{Dirhams = 2500},
	{Dirhams = 3500},
	{Dirhams = 5000},
	{Dirhams = 8000, Prize = 'StreakTrophy'}
}

DailyConfigs.QuestCount = 3

DailyConfigs.Quests = {
	{Id = 'Sell', Text = 'FINISH %d HOUSES', Goal = 2, Reward = 1500, Watch = 'Completed'},
	{Id = 'Stars', Text = 'FINISH A HOUSE WITH 4+ STARS', Goal = 1, Reward = 2000, Watch = 'Stars'},
	{Id = 'Furnish', Text = 'PLACE %d PIECES OF FURNITURE', Goal = 15, Reward = 1200, Watch = 'Furniture'},
	{Id = 'Build', Text = 'BUILD %d TIMES (WALLS, FLOORS, ROOFS)', Goal = 25, Reward = 1000, Watch = 'Build'},
	{Id = 'Earn', Text = 'EARN %d DIRHAMS', Goal = 8000, Reward = 1500, Watch = 'Earn'},
	{Id = 'Rent', Text = 'COLLECT RENT %d TIMES', Goal = 5, Reward = 1200, Watch = 'Rent'},
	{Id = 'Like', Text = 'LIKE %d OTHER STREETS', Goal = 2, Reward = 800, Watch = 'Like'},
	{Id = 'Paint', Text = 'PAINT %d WALLS OR FLOORS', Goal = 10, Reward = 800, Watch = 'Paint'}
}

DailyConfigs.AllDoneBonus = 3000

return DailyConfigs
