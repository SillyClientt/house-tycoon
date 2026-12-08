--!strict
local Money = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')
local TWS = game:GetService('TweenService')

--// Modules
local DAT_Client = require(RPS.Modules.Packages.DataService).client
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local money = hud:WaitForChild('Money') :: Frame
local amount = money:WaitForChild('Amount') :: TextLabel
local rate = money:WaitForChild('Rate') :: TextLabel
local icon = money:WaitForChild('Icon') :: TextLabel
local chips = hud:WaitForChild('Chips') :: Frame
local soldChip = chips:WaitForChild('Sold') :: Frame
local rentedChip = chips:WaitForChild('Rented') :: Frame
local soldValue = soldChip:WaitForChild('Value') :: TextLabel
local rentedValue = rentedChip:WaitForChild('Value') :: TextLabel

local counter = Instance.new('NumberValue')

local function floatText(Text: string, Color: Color3)
	local label = rate:Clone()
	label.Name = 'Float'
	label.Text = Text
	label.TextColor3 = Color
	local size = INT_UTILS.GetRefSize(money)

	label.Position = UDim2.fromScale(96 / size.X, -10 / size.Y)
	label.Size = UDim2.fromScale(200 / size.X, 30 / size.Y)
	label.Parent = money

	local stroke = label:FindFirstChildOfClass('UIStroke')
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	TWS:Create(label, info, {Position = UDim2.fromScale(96 / size.X, -50 / size.Y), TextTransparency = 1}):Play()

	if stroke then
		TWS:Create(stroke, info, {Transparency = 1}):Play()
	end

	task.delay(1.2, function()
		label:Destroy()
	end)
end

local function refreshRent()
	local perTick = 0
	local rented = 0

	for _, lot in PLT_Client:GetAllLots() do
		if lot:GetAttribute('State') == 'Rented' then
			perTick += lot:GetAttribute('Rent') or 0
			rented += 1
		end
	end

	rate.Text = '+'..INT_UTILS.FormatNumber(perTick)..' RENT / '..JOB_CONFIGS.RentInterval..'s'
	rentedValue.Text = rented..' RENTED'
end

function Money:Init()
	counter.Changed:Connect(function(Value)
		amount.Text = INT_UTILS.FormatNumber(Value)
	end)

	counter.Value = DAT_Client:get('Dirhams') or 0

	DAT_Client:getChangedSignal('Dirhams'):Connect(function(NewAmount)
		local difference = NewAmount - counter.Value

		TWS:Create(counter, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {Value = NewAmount}):Play()
		INT_UTILS.Pop(money)

		if difference > 0 then
			floatText('+'..INT_UTILS.FormatNumber(difference), Color3.fromRGB(255, 240, 120))
		elseif difference < 0 then
			floatText('-'..INT_UTILS.FormatNumber(-difference), Color3.fromRGB(255, 120, 120))
		end
	end)

	INT_UTILS.Wobble(icon, 10, 3)

	RPS.Remotes.EconomyService.Deducted.OnClientEvent:Connect(function(Currency, Amount, New, Tag)
		if Currency == 'Dirhams' then
			SDS.Purchase.Kaching:Play()
		end
	end)

	RPS.Remotes.EconomyService.Rewarded.OnClientEvent:Connect(function(Currency, Amount, New, Tag)
		if Currency == 'Dirhams' then
			SDS.Purchase.Pop:Play()
		end
	end)

	local leaderstats = plr:WaitForChild('leaderstats')
	local houses = leaderstats:WaitForChild('Houses') :: IntValue

	local function refreshSold()
		soldValue.Text = houses.Value..' BUILT'
	end

	houses.Changed:Connect(function()
		refreshSold()
		INT_UTILS.Pop(soldChip)
	end)

	refreshSold()

	task.spawn(function()
		while true do
			refreshRent()
			task.wait(1)
		end
	end)
end

return Money
