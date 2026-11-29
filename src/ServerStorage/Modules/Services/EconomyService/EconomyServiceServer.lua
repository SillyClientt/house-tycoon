--!strict
local EconomyServiceServer = {}

local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)

local function change(Player: Player, Payment: ECN_SSignals.Payment, Tag: string, sign: number, remote: RemoteEvent)
	local amount = Payment.Dirhams

	if not amount or amount <= 0 or not DAT_Server:hasProfile(Player) then
		return
	end

	local new = 0

	DAT_Server:update(Player, 'Dirhams', function(Old: number)
		new = math.max(0, Old + amount * sign)
		return new
	end)

	remote:FireClient(Player, 'Dirhams', amount, new, Tag)
end

function EconomyServiceServer:Init()
	ECN_SSignals.Reward:Connect(function(Player, Payment, Tag)
		change(Player, Payment, Tag, 1, RPS.Remotes.EconomyService.Rewarded)
	end)

	ECN_SSignals.Deduct:Connect(function(Player, Payment, Tag)
		change(Player, Payment, Tag, -1, RPS.Remotes.EconomyService.Deducted)
	end)
end

return EconomyServiceServer
