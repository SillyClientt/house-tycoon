--!strict
local ProfessionUtils = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)

function ProfessionUtils.GetTrack(TypeId: string): {[string]: any}?
	for _, track in PRO_CONFIGS.Tracks do
		if table.find(track.Types, TypeId) then
			return track
		end
	end

	return nil
end

function ProfessionUtils.GetTrackById(TrackId: string): {[string]: any}?
	for _, track in PRO_CONFIGS.Tracks do
		if track.Id == TrackId then
			return track
		end
	end

	return nil
end

function ProfessionUtils.GetXP(Player: Player, TrackId: string): number
	local xp = Player:GetAttribute('Pro'..TrackId)

	return if typeof(xp) == 'number' then xp else 0
end

function ProfessionUtils.GetLevel(Player: Player, TrackId: string): number
	local xp = ProfessionUtils.GetXP(Player, TrackId)
	local level = 1

	for index, need in PRO_CONFIGS.Levels do
		if xp >= need then
			level = index
		end
	end

	return level
end

function ProfessionUtils.GetProgress(Player: Player, TrackId: string): (number, number, number)
	local level = ProfessionUtils.GetLevel(Player, TrackId)
	local xp = ProfessionUtils.GetXP(Player, TrackId)
	local start = PRO_CONFIGS.Levels[level]
	local nextNeed = PRO_CONFIGS.Levels[level + 1]

	if not nextNeed then
		return level, 1, 1
	end

	return level, xp - start, nextNeed - start
end

function ProfessionUtils.GetTier(Player: Player?, TypeId: string): number
	local track = ProfessionUtils.GetTrack(TypeId)

	if not Player or not track then
		return 1
	end

	local level = ProfessionUtils.GetLevel(Player, track.Id)
	local tier = 1

	for index, config in PRO_CONFIGS.Tiers do
		if level >= config.Level then
			tier = index
		end
	end

	return tier
end

function ProfessionUtils.GetOwner(Lot: Instance): Player?
	local root = GRD_UTILS.GetRoot(Lot)
	local plot = root.Parent and root.Parent.Parent
	local owner = plot and plot:GetAttribute('Owner')

	return if typeof(owner) == 'number' then PLS:GetPlayerByUserId(owner) else nil
end

function ProfessionUtils.GetSeasonName(SeasonId: string): string
	for _, season in EVT_CONFIGS.Seasons do
		if season.Id == SeasonId then
			return season.Name
		end
	end

	return string.upper(SeasonId)
end

function ProfessionUtils.InSeason(SeasonId: string): boolean
	local seasons = RPS:GetAttribute('Seasons')

	return typeof(seasons) == 'string' and string.find(','..seasons..',', ','..SeasonId..',', 1, true) ~= nil
end

function ProfessionUtils.GetLock(Player: Player, Id: string): string?
	local config = FRN_CONFIGS.Items[Id]

	if not config or config.Hidden then
		return 'NOT FOR SALE'
	end

	if config.Prize and Player:GetAttribute('Prize'..Id) ~= true then
		return config.PrizeText or 'WIN AN OPEN HOUSE'
	end

	if config.Pass and Player:GetAttribute('Pass'..config.Pass) ~= true then
		return if config.Pass == 'VIP' then 'VIP PASS' else 'ROYAL PASS'
	end

	if config.Season and not ProfessionUtils.InSeason(config.Season) then
		return 'BACK IN '..ProfessionUtils.GetSeasonName(config.Season)
	end

	if config.Pro and config.ProLevel then
		local track = ProfessionUtils.GetTrackById(config.Pro)

		if track and ProfessionUtils.GetLevel(Player, track.Id) < config.ProLevel then
			return string.upper(track.Name)..' LV '..config.ProLevel
		end
	end

	return nil
end

return ProfessionUtils
