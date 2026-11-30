--!strict
local Shells = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local INT_UTILS = require(RPS.Modules.Services.InterfaceService.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local currency = gui:WaitForChild('Shells')

local buyTxtrTween: Tween
local buyBtnTween: Tween
local shellsNumTween: Tween

-- get shells number to string
local function getShellsString(Money: number)
	local split = tostring(math.floor(Money)):split('')
	local newText = ''
	
	for i = 1, #split do
		local char = split[i]
		
		if (#split - i) % 3 == 0 and i ~= #split then
			newText ..= char .. ' '
		else
			newText ..= char
		end
	end
	
	return newText
end

-- update logs ui
local function updateShells(NewMoney: number)
	local newText = getShellsString(NewMoney)
	
	if not currency.AdditionSound.IsPlaying then
		currency.AdditionSound:Play()
	end
	
	currency.Inner.Shells.Amount.Text = newText
end

-- initialize shells interface
function Shells:Init()
	local shells = DAT_Client:get('Shells')
	local shellsRush = DAT_Client:get('ShellsRush')
	
	local shellsFrame = currency.Inner.Shells

	shellsFrame.Amount.NumValue.Value = shells or 0
	currency.ShellsRush.Visible = shellsRush.Active
	updateShells(shells)
	
	DAT_Client:getChangedSignal('Shells'):Connect(function(NewMoney: number, OldMoney: number)
		if shellsNumTween then
			shellsNumTween:Destroy()
		end
		
		if NewMoney < OldMoney then
			shellsNumTween = TWS:Create(shellsFrame.Amount.NumValue, TweenInfo.new(.5, Enum.EasingStyle.Cubic), {Value = NewMoney})
			shellsNumTween:Play()
			
			currency.CoinSound:Play()
		elseif NewMoney > OldMoney then
			local diff = NewMoney - OldMoney
			local addition = script.Addition
			local clone = addition:Clone()
			local additions = shellsFrame.Amount.Additions
			local children = additions:GetChildren()
			local sizeY = 1/(additions.Size.Y.Scale)
			
			clone.Text = '+' .. getShellsString(diff)
			clone.Position = UDim2.new(0, 0, 0.06 + #children * sizeY, 0)
			clone.Size = UDim2.new(1, 0, sizeY, 0)
			clone.Parent = additions
			
			currency.CoinSound:Play()
			
			task.delay(.5, function()
				local tween = TWS:Create(clone, TweenInfo.new(.5), {Position = UDim2.new(0,0,0,0), TextTransparency = 1})
				tween:Play()
				
				tween.Completed:Wait()
				clone:Destroy()

				if shellsNumTween then
					shellsNumTween:Destroy()
				end

				shellsNumTween = TWS:Create(shellsFrame.Amount.NumValue, TweenInfo.new(.5, Enum.EasingStyle.Cubic), {Value = NewMoney})
				shellsNumTween:Play()
			end)
			
			INT_UTILS.PopUpCurrency('Shells', diff)
		end
	end)
	
	--[[currency.Inner.Buy.MouseEnter:Connect(function()
		if buyTxtrTween then
			buyTxtrTween:Destroy()
		end
		if buyBtnTween then
			buyBtnTween:Destroy()
		end
		
		buyTxtrTween = TWS:Create(currency.Inner.Buy.Texture, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {ImageColor3 = Color3.fromRGB(255,255,255)})
		buyBtnTween = TWS:Create(currency.Inner.Buy, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(.7,.7)})
		
		buyTxtrTween:Play()
		buyBtnTween:Play()
	end)

	currency.Inner.Buy.MouseLeave:Connect(function()
		if buyTxtrTween then
			buyTxtrTween:Destroy()
		end
		if buyBtnTween then
			buyBtnTween:Destroy()
		end

		buyTxtrTween = TWS:Create(currency.Inner.Buy.Texture, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {ImageColor3 = Color3.fromRGB(190,190,190)})
		buyBtnTween = TWS:Create(currency.Inner.Buy, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(.5,.5)})

		buyTxtrTween:Play()
		buyBtnTween:Play()
	end)]]
	
	currency.Inner.Shells.Amount.NumValue.Changed:Connect(updateShells)
	
	RPS.Remotes.RewardService.ActivatedShellRush.OnClientEvent:Connect(function()
		currency.ShellsRush.Visible = true
	end)
	RPS.Remotes.RewardService.StoppedShellRush.OnClientEvent:Connect(function()
		currency.ShellsRush.Visible = false
	end)
end

return Shells
