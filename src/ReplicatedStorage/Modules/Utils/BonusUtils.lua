--!strict
local BonusUtils = {}

local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)

export type Bonus = {
	Text: string,
	Value: number
}

function BonusUtils.GetEvent(): string?
	local event = RPS:GetAttribute('Event')
	local ends = RPS:GetAttribute('EventEnds')

	if typeof(event) == 'string' and typeof(ends) == 'number' and ends > WKS:GetServerTimeNow() then
		return event
	end

	return nil
end

function BonusUtils.Get(Lot: Instance, Aspects: {{Id: string, Score: number}}, SurpriseDone: boolean): {Bonus}
	local list: {Bonus} = {}
	local typeId = Lot:GetAttribute('JobType')
	local owner = PRO_UTILS.GetOwner(Lot)
	local event = BonusUtils.GetEvent()

	local function push(Text: string, Value: number)
		table.insert(list, {Text = Text, Value = Value})
	end

	local function score(Id: string): number
		for _, aspect in Aspects do
			if aspect.Id == Id then
				return aspect.Score
			end
		end

		return 0
	end

	if owner and typeof(typeId) == 'string' then
		local track = PRO_UTILS.GetTrack(typeId)

		if track then
			local level = PRO_UTILS.GetLevel(owner, track.Id)

			if level > 1 then
				push(string.upper(track.Name)..' LV '..level, 1 + (level - 1) * PRO_CONFIGS.SellBonus)
			end
		end
	end

	-- yards further down the street pay more, because the player paid to open that road
	local road = PLT_CONFIGS.Roads[Lot:GetAttribute('Segment') or 1]

	if road and road.Bonus and road.Bonus > 0 then
		push('FURTHER DOWN THE STREET', 1 + road.Bonus)
	end

	local tier = PRO_CONFIGS.Tiers[Lot:GetAttribute('JobTier') or 1]

	if tier and tier.Bonus > 1 then
		push(tier.Name, tier.Bonus)
	end

	if Lot:GetAttribute('JobVip') == true then
		push('CELEBRITY CLIENT', EVT_CONFIGS.Timed.Celebrity.Bonus)
	end

	if event == 'ThemeRush' and Lot:GetAttribute('JobStyle') == RPS:GetAttribute('EventTheme') then
		push('THEME RUSH', EVT_CONFIGS.Timed.ThemeRush.Bonus)
	end

	if event == 'Rain' or event == 'Heatwave' then
		local config = EVT_CONFIGS.Timed[event]

		if score(config.Aspect) >= config.Need then
			push(config.Name, config.Bonus)
		end
	end

	local speed = Lot:GetAttribute('JobSpeedEnds')

	if typeof(speed) == 'number' and WKS:GetServerTimeNow() <= speed then
		push('SPEED BUILD', EVT_CONFIGS.Timed.SpeedBuild.Bonus)
	end

	if SurpriseDone then
		push('SURPRISE DONE', EVT_CONFIGS.SurpriseBonus)
	end

	if Lot:GetAttribute('Inspected') == 'Pass' then
		push('INSPECTOR APPROVED', EVT_CONFIGS.InspectorBonus)
	end

	return list
end

return BonusUtils
