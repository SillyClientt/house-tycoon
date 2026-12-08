--!strict
local ProfessionServiceServer = {}

--// Services
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

--// Modules
local HSE_SSignals = require(SSG.Modules.Services.HouseService.HouseServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)

local function countUnlocks(TrackId: string, Level: number): number
	local count = 0

	for _, item in FRN_CONFIGS.Items do
		if item.Pro == TrackId and item.ProLevel == Level then
			count += 1
		end
	end

	return count
end

function ProfessionServiceServer:Init()
	HSE_SSignals.Completed:Connect(function(Player, Info)
		local typeId = Info.Type

		if typeof(typeId) ~= 'string' then
			return
		end

		ProfessionServiceServer:AddXP(Player, typeId, 1 + math.floor((Info.Stars or 0) / 2))
	end)
end

function ProfessionServiceServer:AddXP(Player: Player, TypeId: string, Amount: number)
	local track = PRO_UTILS.GetTrack(TypeId)

	if not track then
		return
	end

	local before = PRO_UTILS.GetLevel(Player, track.Id)

	Player:SetAttribute('Pro'..track.Id, PRO_UTILS.GetXP(Player, track.Id) + Amount)

	local after = PRO_UTILS.GetLevel(Player, track.Id)

	RPS.Remotes.InterfaceService.Notify:FireClient(Player, '+'..Amount..' '..string.upper(track.Name)..' XP', track.Color)

	if after > before then
		ANL_SSignals.Track:Fire(Player, 'CareerLevel', after, track.Id)

		local unlocks = countUnlocks(track.Id, after)
		local perk = ''

		for _, config in PRO_CONFIGS.Perks do
			if config.Level == after then
				perk = config.Text
			end
		end

		local text = if unlocks > 0 then unlocks..' NEW ITEMS UNLOCKED! ' else ''

		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, string.upper(track.Name)..' LEVEL '..after..'!', text..perk)
	end
end

return ProfessionServiceServer
