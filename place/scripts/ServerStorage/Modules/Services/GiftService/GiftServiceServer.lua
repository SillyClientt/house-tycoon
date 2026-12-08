--!strict
local GiftServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local STR_Server = require(SSG.Modules.Services.StoreService.StoreServiceServer)
local GFT_CONFIGS = require(RPS.Modules.Configs.GiftConfigs)
local STR_CONFIGS = require(RPS.Modules.Configs.StoreConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local ready: {[Player]: boolean} = {}
local lastTick: {[Player]: number} = {}

local function today(): number
	return math.floor(os.time() / 86400)
end

local function getData(Player: Player): {[string]: any}
	local data = DAT_Server:get(Player, 'Gifts') or {}

	if data.Day ~= today() then
		data = {Day = today(), Played = 0, Claimed = {}}
	end

	return data
end

local function publish(Player: Player, Data: {[string]: any})
	local claimed = {}

	for index in Data.Claimed do
		table.insert(claimed, index)
	end

	Player:SetAttribute('GiftDay', Data.Day % #GFT_CONFIGS.Days + 1)
	Player:SetAttribute('GiftPlayed', Data.Played)
	Player:SetAttribute('GiftSync', WKS:GetServerTimeNow())
	Player:SetAttribute('GiftClaimed', table.concat(claimed, ','))
end

local function sync(Player: Player): {[string]: any}
	local data = getData(Player)
	local now = os.clock()

	data.Played += now - (lastTick[Player] or now)
	lastTick[Player] = now

	DAT_Server:set(Player, 'Gifts', data)
	publish(Player, data)

	return data
end

local function claim(Player: Player, Index: any)
	if typeof(Index) ~= 'number' or not GFT_CONFIGS.Minutes[Index] then
		return
	end

	local data = sync(Player)
	local key = tostring(Index)

	if data.Claimed[key] or data.Played < GFT_CONFIGS.Minutes[Index] * 60 then
		return
	end

	local reward = GFT_CONFIGS.Days[data.Day % #GFT_CONFIGS.Days + 1][Index]

	data.Claimed[key] = true
	DAT_Server:set(Player, 'Gifts', data)
	publish(Player, data)

	if reward.Dirhams then
		local amount = if Player:GetAttribute('PassBigGift') == true then reward.Dirhams * STR_CONFIGS.BigGift else reward.Dirhams

		ECN_SSignals.Reward:Fire(Player, {Dirhams = amount, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Gift')
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'FREE GIFT!', '+'..INT_UTILS.FormatNumber(amount)..' DIRHAMS')
	elseif reward.Boost then
		STR_Server:AddBoost(Player, reward.Boost)
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'FREE GIFT!', '2X CASH FOR '..reward.Boost..' MINUTES')
	end
end

function GiftServiceServer:Init()
	local function added(Player: Player)
		DAT_Server:waitForData(Player)

		if Player.Parent == PLS then
			lastTick[Player] = os.clock()
			ready[Player] = true
			sync(Player)
		end
	end

	PLS.PlayerAdded:Connect(added)

	for _, player in PLS:GetPlayers() do
		task.spawn(added, player)
	end

	DAT_Server:addPlayerRemovingCallback(function(Player, Data)
		local gifts = Data.Gifts

		if ready[Player] and typeof(gifts) == 'table' and gifts.Day == today() then
			gifts.Played += os.clock() - (lastTick[Player] or os.clock())
		end

		ready[Player] = nil
		lastTick[Player] = nil
	end)

	RPS.Remotes.GiftService.Claim.OnServerEvent:Connect(function(Player, Index)
		if ready[Player] then
			claim(Player, Index)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(GFT_CONFIGS.SyncEvery)

			for player in ready do
				sync(player)
			end
		end
	end)
end

return GiftServiceServer
