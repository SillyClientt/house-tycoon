--!strict
-- Sends a Roblox notification ("your tenants paid X DH") a few hours after a player leaves with
-- rented houses. Players who left are kept in a MemoryStore list, so any running server can send it.
-- Does nothing until SocialConfigs.RentNotify.MessageId is set (see the setup note there).
local RentNotify = {}

local HTP = game:GetService('HttpService')
local MSS = game:GetService('MemoryStoreService')
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)

local RULES = SOC_CONFIGS.RentNotify
local KEEP = 2 * 86400

local waiting = MSS:GetSortedMap('RentNotify v1')
local rentOf: {[Player]: number} = {}

local function try<T...>(Callback: (T...) -> (), ...: T...)
	local ok, err = pcall(Callback, ...)

	if not ok then
		warn('RentNotify:', err)
	end
end

local function rentNow(Player: Player): number
	local plot = PLT_Server:GetPlot(Player)
	local total = 0

	if plot then
		for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
			if lot:GetAttribute('State') == 'Rented' then
				total += lot:GetAttribute('Rent') or 0
			end
		end
	end

	return total
end

local function send(UserId: number, Amount: number)
	local body = {
		source = {universe = 'universes/'..RULES.UniverseId},
		payload = {
			message_id = RULES.MessageId,
			type = 'MOVEMENT',
			parameters = {amount = {string_value = tostring(Amount)}},
			join_experience = {launch_data = 'rent'}
		},
		analytics_data = {category = 'Rent'}
	}

	local result = HTP:RequestAsync({
		Url = 'https://apis.roblox.com/cloud/v2/users/'..UserId..'/notifications',
		Method = 'POST',
		Headers = {
			['Content-Type'] = 'application/json',
			['x-api-key'] = HTP:GetSecret(RULES.SecretName) :: any
		},
		Body = HTP:JSONEncode(body)
	})

	if not result.Success then
		warn('RentNotify: send failed', result.StatusCode, result.Body)
	end
end

local function sendDue()
	local due = waiting:GetRangeAsync(Enum.SortDirection.Ascending, 20, nil, {sortKey = os.time()})

	for _, entry in due do
		-- remove first, so two servers never send the same one
		local removed = pcall(waiting.RemoveAsync, waiting, entry.key)

		if removed and typeof(entry.value) == 'table' then
			local rent = tonumber(entry.value.Rent) or 0
			local ticks = RULES.AfterHours * 3600 / JOB_CONFIGS.RentInterval * JOB_CONFIGS.OfflineRent.Share
			try(send, tonumber(entry.key) :: number, math.floor(rent * ticks))
		end
	end
end

function RentNotify:Init()
	if RULES.MessageId == '' then
		return
	end

	PLS.PlayerAdded:Connect(function(Player)
		-- back already: no need to call them
		try(waiting.RemoveAsync, waiting, tostring(Player.UserId))
	end)

	PLS.PlayerRemoving:Connect(function(Player)
		local rent = rentOf[Player] or 0
		rentOf[Player] = nil

		if rent > 0 then
			try(waiting.SetAsync, waiting, tostring(Player.UserId), {Rent = rent}, KEEP, os.time() + RULES.AfterHours * 3600)
		end
	end)

	task.spawn(function()
		while true do
			try(sendDue)
			task.wait(RULES.CheckEvery)
		end
	end)

	-- remember each player's rent while they play (their street is cleared as they leave)
	task.spawn(function()
		while true do
			task.wait(20)

			for _, player in PLS:GetPlayers() do
				rentOf[player] = rentNow(player)
			end
		end
	end)
end

return RentNotify
