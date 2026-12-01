--!strict
local AnalyticsServiceServer = {}

local ANS = game:GetService('AnalyticsService')
local HTP = game:GetService('HttpService')
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ANL_SSignals = require(script.Parent.AnalyticsServerSignals)
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local ANL_CONFIGS = require(RPS.Modules.Configs.AnalyticsConfigs)

type Pending = {Currency: string, Flow: Enum.AnalyticsEconomyFlowType, Amount: number, Transaction: string, Sku: string}

type Session = {
	Started: number,
	Playtime: number,
	PlaytimeId: string,
	Counts: {[string]: number},
	Funnels: {[string]: {Id: string, Step: number}},
	Economy: {[string]: Pending},
	LastClient: number,
	Device: string
}

local sessions: {[Player]: Session} = {}

-- extra columns on funnel/custom events, so the dashboard can split by device and game version
local DEVICES = {Touch = true, PC = true, Console = true}
local FIELD_DEVICE = Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local FIELD_VERSION = Enum.AnalyticsCustomFieldKeys.CustomField02.Name

local function fields(Player: Player): {[string]: string}
	local session = sessions[Player]

	return {
		[FIELD_DEVICE] = if session then session.Device else 'Unknown',
		[FIELD_VERSION] = 'v'..game.PlaceVersion
	}
end
local stepOf: {[string]: {[string]: number}} = {}

for funnel, steps in ANL_CONFIGS.Funnels do
	stepOf[funnel] = {}

	for index, name in steps do
		stepOf[funnel][name] = index
	end
end

local function try(Callback: () -> ())
	local ok, err = pcall(Callback)

	if not ok then
		warn('Analytics:', err)
	end
end

local function onboard(Player: Player, Name: string)
	local step = table.find(ANL_CONFIGS.Onboarding, Name)

	if not step or not DAT_Server:hasProfile(Player) then
		return
	end

	local reached = DAT_Server:get(Player, 'Onboarding') or 0

	if step <= reached then
		return
	end

	for index = reached + 1, step do
		local stepName = ANL_CONFIGS.Onboarding[index]

		try(function()
			ANS:LogOnboardingFunnelStepEvent(Player, index, stepName, fields(Player))
		end)
	end

	DAT_Server:set(Player, 'Onboarding', step, true)
end

local function funnel(Player: Player, Session: Session, Name: string, Key: string?)
	for funnelName, steps in stepOf do
		local step = steps[Name]

		if not step then
			continue
		end

		local slot = funnelName..'|'..(if funnelName == 'House' then Key or '' else '')
		local current = Session.Funnels[slot]

		if step == 1 then
			current = {Id = HTP:GenerateGUID(false), Step = 0}
			Session.Funnels[slot] = current
		end

		if not current or step <= current.Step then
			continue
		end

		for index = current.Step + 1, step do
			try(function()
				ANS:LogFunnelStepEvent(Player, funnelName, current.Id, index, ANL_CONFIGS.Funnels[funnelName][index], fields(Player))
			end)
		end

		current.Step = step
	end
end

local function track(Player: Player, Name: string, Value: number?, Key: string?)
	local session = sessions[Player]

	if not session then
		return
	end

	onboard(Player, Name)
	funnel(Player, session, Name, Key)

	local counter = ANL_CONFIGS.Counted[Name]

	if counter then
		session.Counts[counter] = (session.Counts[counter] or 0) + 1
	end

	if Name == 'CareerLevel' and Key and Value then
		try(function()
			ANS:LogProgressionCompleteEvent(Player, 'Career'..Key, Value, 'Level '..Value)
		end)
	elseif ANL_CONFIGS.Custom[Name] then
		try(function()
			ANS:LogCustomEvent(Player, Name, Value or 1, fields(Player))
		end)
	end
end

local function flush(Player: Player, Session: Session)
	for key, pending in Session.Economy do
		Session.Economy[key] = nil

		local balance = if DAT_Server:hasProfile(Player) then DAT_Server:get(Player, pending.Currency) else nil

		if typeof(balance) ~= 'number' then
			continue
		end

		try(function()
			ANS:LogEconomyEvent(Player, pending.Flow, pending.Currency, pending.Amount, balance, pending.Transaction, pending.Sku)
		end)
	end
end

local function economy(Player: Player, Currency: string, Flow: Enum.AnalyticsEconomyFlowType, Amount: number, Transaction: string, Sku: string)
	local session = sessions[Player]

	if not session or Amount <= 0 then
		return
	end

	local key = table.concat({Currency, Flow.Name, Transaction, Sku}, '|')
	local pending = session.Economy[key]

	if pending then
		pending.Amount += Amount
	else
		session.Economy[key] = {Currency = Currency, Flow = Flow, Amount = Amount, Transaction = Transaction, Sku = Sku}
	end

	local event = ANL_CONFIGS.RewardEvents[Sku]

	if event and Flow == Enum.AnalyticsEconomyFlowType.Source then
		track(Player, event, Amount)
	end
end

local function playtime(Player: Player, Session: Session)
	local played = os.clock() - Session.Started

	for index, step in ANL_CONFIGS.Playtime do
		if index > Session.Playtime and played >= step.Seconds then
			Session.Playtime = index

			try(function()
				ANS:LogFunnelStepEvent(Player, 'Playtime', Session.PlaytimeId, index, step.Name, fields(Player))
			end)
		end
	end
end

local function start(Player: Player)
	if sessions[Player] then
		return
	end

	local session = {
		Started = os.clock(),
		Playtime = 0,
		PlaytimeId = HTP:GenerateGUID(false),
		Counts = {},
		Funnels = {},
		Economy = {},
		LastClient = 0,
		Device = 'Unknown'
	}

	sessions[Player] = session
	playtime(Player, session)

	task.spawn(function()
		DAT_Server:waitForData(Player)

		if sessions[Player] == session then
			track(Player, 'Joined')
		end
	end)
end

local function finish(Player: Player)
	local session = sessions[Player]

	if not session then
		return
	end

	flush(Player, session)

	try(function()
		ANS:LogCustomEvent(Player, 'SessionMinutes', math.floor((os.clock() - session.Started) / 60))
	end)

	for name, count in session.Counts do
		try(function()
			ANS:LogCustomEvent(Player, name, count)
		end)
	end

	sessions[Player] = nil
end

function AnalyticsServiceServer:Init()
	ANL_SSignals.Track:Connect(track)
	ANL_SSignals.Economy:Connect(economy)

	PLT_SSignals.Claimed:Connect(function(Player)
		track(Player, 'StreetClaimed')
	end)

	RPS.Remotes.AnalyticsService.Track.OnServerEvent:Connect(function(Player, Name: any, Extra: any)
		local session = sessions[Player]

		-- the client says once what device it is on
		if session and Name == 'Device' and typeof(Extra) == 'string' and DEVICES[Extra] and session.Device == 'Unknown' then
			session.Device = Extra
			return
		end

		if not session or typeof(Name) ~= 'string' or not ANL_CONFIGS.ClientEvents[Name] or os.clock() - session.LastClient < 0.5 then
			return
		end

		session.LastClient = os.clock()
		track(Player, Name)
	end)

	PLS.PlayerAdded:Connect(start)
	PLS.PlayerRemoving:Connect(finish)

	for _, player in PLS:GetPlayers() do
		start(player)
	end

	task.spawn(function()
		while true do
			task.wait(ANL_CONFIGS.FlushEvery)

			for player, session in sessions do
				flush(player, session)
				playtime(player, session)
			end
		end
	end)
end

return AnalyticsServiceServer
