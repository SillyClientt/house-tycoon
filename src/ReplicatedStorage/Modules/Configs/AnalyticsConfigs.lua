--!strict
local AnalyticsConfigs = {}

AnalyticsConfigs.FlushEvery = 30

AnalyticsConfigs.Onboarding = {
	'Joined',
	'StreetClaimed',
	'TutorialStarted',
	'JobTaken',
	'WallPlaced',
	'FloorPlaced',
	'DoorPlaced',
	'RoofPlaced',
	'FurniturePlaced',
	'HouseFinished',
	'HouseCashedIn',
	'TutorialDone'
}

AnalyticsConfigs.Funnels = {
	House = {'JobTaken', 'WallPlaced', 'FloorPlaced', 'DoorPlaced', 'RoofPlaced', 'FurniturePlaced', 'HouseFinished', 'HouseCashedIn'},
	Store = {'StoreOpened', 'PurchasePrompted', 'PurchaseDone'}
}

AnalyticsConfigs.Playtime = {
	{Seconds = 0, Name = 'Joined'},
	{Seconds = 60, Name = 'Played 1 minute'},
	{Seconds = 180, Name = 'Played 3 minutes'},
	{Seconds = 300, Name = 'Played 5 minutes'},
	{Seconds = 600, Name = 'Played 10 minutes'},
	{Seconds = 900, Name = 'Played 15 minutes'},
	{Seconds = 1200, Name = 'Played 20 minutes'},
	{Seconds = 1800, Name = 'Played 30 minutes'},
	{Seconds = 2700, Name = 'Played 45 minutes'},
	{Seconds = 3600, Name = 'Played 60 minutes'}
}

AnalyticsConfigs.Custom = {
	HouseSold = true,
	HouseRented = true,
	LotUpgraded = true,
	RoadUpgraded = true,
	CareerLevel = true,
	PurchaseDone = true,
	GroupJoined = true,
	TutorialSkipped = true,
	TutorialDone = true,
	FavoritePrompted = true,
	InvitePrompted = true,
	NotifyPrompted = true,
	FriendInvited = true
}

AnalyticsConfigs.Counted = {
	WallPlaced = 'SessionWalls',
	FloorPlaced = 'SessionFloors',
	RoofPlaced = 'SessionRoofs',
	DoorPlaced = 'SessionDoors',
	WindowPlaced = 'SessionWindows',
	FurniturePlaced = 'SessionFurniture',
	HouseCashedIn = 'SessionHouses',
	JobTaken = 'SessionJobs'
}

AnalyticsConfigs.RewardEvents = {
	Daily = 'DailyClaimed',
	Quest = 'QuestClaimed',
	Gift = 'GiftClaimed',
	Like = 'StreetLiked',
	Liked = 'StreetGotLiked',
	Group = 'GroupJoined'
}

AnalyticsConfigs.ClientEvents = {
	StoreOpened = true,
	PurchasePrompted = true,
	ShopOpened = true,
	JobsOpened = true,
	CareerOpened = true,
	DailyOpened = true,
	StreetsOpened = true,
	SettingsOpened = true,
	TutorialStarted = true,
	TutorialSkipped = true,
	FavoritePrompted = true,
	InvitePrompted = true,
	NotifyPrompted = true
}

return AnalyticsConfigs
