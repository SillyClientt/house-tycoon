--!strict
local RPS = game:GetService('ReplicatedStorage')

local data = {
	Dirhams = 800, -- was 500; raised with the 30 Nov price rise so the tutorial house stays affordable
	Furniture = {},
	LastLogin = 0,
	TotalTimePlayed = 0,
	Houses = 0,
	Career = {},
	Prizes = {},
	Street = {},
	Passes = {},
	Receipts = {},
	Store = {},
	Daily = {},
	Gifts = {},
	Quests = {},
	Liked = {},
	Likes = 0,
	Earned = 0,
	Settings = {},
	Onboarding = 0,
	Tutorial = 0,
	Group = false,
	Invited = {},
	Boards = {}
}

return data
