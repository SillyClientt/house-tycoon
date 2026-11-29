--!strict
local SocialConfigs = {}

SocialConfigs.Boards = {
	{Id = 'Houses', Name = 'TOP BUILDERS', Store = 'TopHouses v1', Stat = 'Houses', Color = 'Coral', Icon = 'House'},
	{Id = 'Earned', Name = 'RICHEST BUILDERS', Store = 'TopEarned v1', Stat = 'Earned', Color = 'Leaf', Icon = 'Cash'},
	{Id = 'Likes', Name = 'MOST LIKED STREETS', Store = 'TopLikes v1', Stat = 'Likes', Color = 'Berry', Icon = 'Star'}
}

SocialConfigs.BoardSize = 10
SocialConfigs.RefreshEvery = 120
SocialConfigs.LikeReward = 150
SocialConfigs.LikeOwnerReward = 300

return SocialConfigs
