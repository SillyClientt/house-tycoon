--!strict
local Gold = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local SDS = game:GetService('SoundService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local currency = gui:WaitForChild('Gold')

local tween: Tween
local increase: TextLabel?

local sum = 0
local lastUpdate = 0

-- add change to sum
local function addToSum(Amount: number, Total: number)
	lastUpdate = os.clock()
	sum += Amount
	
	local label = increase or currency.Amount.Increase:Clone()
	label.Text = '+'..INT_UTILS.GetSpacedAmount(sum)
	label.Parent = currency.Amount
	label.Visible = true
	increase = label
	
	task.delay(1, function()
		if os.clock() - lastUpdate < 1 then
			return
		end
		
		local gold = currency.Amount.NumValue.Value
		
		if tween then
			tween:Destroy()
		end
		
		local timer = sum > 1000 and 1 or sum > 100 and 0.6 or 0.3

		local increaseTween = INT_UTILS.TweenGuiObject(label, TweenInfo.new(timer, Enum.EasingStyle.Linear), {TextTransparency = 1, Position = UDim2.fromScale(0,.5)})
		
		tween = TWS:Create(currency.Amount.NumValue, TweenInfo.new(timer, Enum.EasingStyle.Linear), {Value = Total})
		tween:Play()
		
		increaseTween.Completed:Once(function()
			label:Destroy()
		end)
		
		increase = nil
		sum = 0
	end)
	
end

-- initialize gold interface
function Gold:Init()
	local gold = DAT_Client:get('Gold')

	currency.Amount.NumValue.Value = gold or 0
	currency.Amount.Text = INT_UTILS.GetSpacedAmount(gold)

	currency.Amount.NumValue.Changed:Connect(function(NewAmount)
		currency.Amount.Text = INT_UTILS.GetSpacedAmount(NewAmount)
	end)

	RPS.Remotes.EconomyService.Rewarded.OnClientEvent:Connect(function(Currency: string, Amount: number, NewAmount: number, Tag: string?)
		if Currency ~= 'Gold' then
			return
		end
		
		if Tag == 'Kill' then
			addToSum(Amount, NewAmount)
		elseif Tag == 'Tax' then
			addToSum(Amount, NewAmount)
		end
	end)
	RPS.Remotes.EconomyService.Deducted.OnClientEvent:Connect(function(Currency: string, Amount: number, NewAmount: number, Tag: string?)
		if Currency ~= 'Gold' then
			return
		end
		
		if Tag == 'Purchase' then
			SDS.UI.Kaching:Play()
		else
			SDS.UI.Loss:Play()
		end
		
		currency.Amount.NumValue.Value = NewAmount
	end)
end

return Gold
