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

SocialConfigs.InviteReward = 250
SocialConfigs.InviteMax = 20

SocialConfigs.RentNotify = {
	MessageId = '',
	SecretName = 'notify_key',
	UniverseId = 10777985939,
	AfterHours = 4,
	CheckEvery = 120
}

return SocialConfigs
