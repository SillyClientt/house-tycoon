--!strict
local SocialConfigs = {}

SocialConfigs.Boards = {
	{Id = 'Houses', Name = 'TOP BUILDERS', Store = 'TopHouses v1', Stat = 'Houses', Color = 'Coral', Icon = 'House'},
	{Id = 'Earned', Name = 'RICHEST BUILDERS', Store = 'TopEarned v1', Stat = 'Earned', Color = 'Leaf', Icon = 'Cash'},
	{Id = 'Likes', Name = 'MOST LIKED STREETS', Store = 'TopLikes v1', Stat = 'Likes', Color = 'Berry', Icon = 'Star'}
}

SocialConfigs.Periods = {
	{Id = 'All', Name = 'ALL TIME'},
	{Id = 'Week', Name = 'WEEKLY'},
	{Id = 'Day', Name = 'TODAY'}
}

SocialConfigs.BoardSize = 10
SocialConfigs.GroupId = 348279
SocialConfigs.GroupBonus = 0.1
SocialConfigs.RefreshEvery = 120
SocialConfigs.LikeReward = 150
SocialConfigs.LikeOwnerReward = 300

-- inviting friends: the inviter gets this when a friend joins from their invite (once per friend)
SocialConfigs.InviteReward = 250
SocialConfigs.InviteMax = 20

-- Roblox notification when the tenants have paid a lot of rent while the player is away.
-- Off until MessageId is filled in. Setup (Creator Hub): Engagement > Notifications > make a string
-- with the {amount} parameter, copy its id here; make an Open Cloud API key with user notifications
-- write for this experience, add it to the experience Secrets as SecretName; turn on HTTP requests.
SocialConfigs.RentNotify = {
	MessageId = '',
	SecretName = 'notify_key',
	UniverseId = 10777985939,
	AfterHours = 4,
	CheckEvery = 120
}

return SocialConfigs
