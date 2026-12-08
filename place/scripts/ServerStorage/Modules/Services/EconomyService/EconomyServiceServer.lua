--!strict
local EconomyServiceServer = {}

--// Services
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(script.Parent.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)

local CURRENCIES = {'Dirhams', 'Prestige', 'Reputation'}

local function change(Player: Player, Payment: ECN_SSignals.Payment, Tag: string?, Sign: number)
	if not DAT_Server:hasProfile(Player) then
		return
	end

	local transaction = (Payment.Transaction or Enum.AnalyticsEconomyTransactionType.Gameplay).Name
	local flow = if Sign > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink
	local remote = if Sign > 0 then RPS.Remotes.EconomyService.Rewarded else RPS.Remotes.EconomyService.Deducted

	for _, currency in CURRENCIES do
		local amount = (Payment :: any)[currency]
		local old = DAT_Server:get(Player, currency)

		if typeof(amount) ~= 'number' or amount <= 0 or typeof(old) ~= 'number' then
			continue
		end

		local new = math.max(0, old + amount * Sign)

		DAT_Server:update(Player, currency, function()
			return new
		end)

		ANL_SSignals.Economy:Fire(Player, currency, flow, amount, transaction, Tag or 'Other')
		remote:FireClient(Player, currency, amount, new, Tag)
	end
end

function EconomyServiceServer:Init()
	ECN_SSignals.Reward:Connect(function(Player, Payment, Tag)
		change(Player, Payment, Tag, 1)
	end)

	ECN_SSignals.Deduct:Connect(function(Player, Payment, Tag)
		change(Player, Payment, Tag, -1)
	end)
end

return EconomyServiceServer
