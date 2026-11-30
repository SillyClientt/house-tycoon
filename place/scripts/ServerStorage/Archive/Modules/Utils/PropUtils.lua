--!strict
local PropUtils = {}

local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService("TweenService")
local WKS = game:GetService('Workspace')
local RNS = game:GetService('RunService')

local EFX_UTILS = require(RPS.Modules.Utils.EffectsUtils)

local tweens: {[Instance]: Tween} = {}
local initCF: {[Instance]: CFrame} = {}

-- open door double sided
function PropUtils.OpenDoor(Door: Model, Info: TweenInfo?, Outward: boolean?): (Tween, Tween)
	local right = Door:FindFirstChild('Right') :: Model
	local left = Door:FindFirstChild('Left') :: Model
	
	return PropUtils.OpenDoorSingle(right, Info, Outward), PropUtils.OpenDoorSingle(left, Info, not Outward)
end

-- open door single sided
function PropUtils.OpenDoorSingle(Door: Model, Info: TweenInfo?, Outward: boolean?): Tween
	local info = Info or TweenInfo.new(.4, Enum.EasingStyle.Cubic)

	initCF[Door] = initCF[Door] or Door:GetPivot()

	local pivot = Door.PrimaryPart :: BasePart

	local cFV = pivot:FindFirstChildOfClass('CFrameValue') :: CFrameValue
	if not cFV then
		local newCFV = Instance.new('CFrameValue')
		newCFV = Instance.new('CFrameValue')
		newCFV.Value = Door:GetPivot()
		newCFV.Parent = pivot

		newCFV.Changed:Connect(function()
			Door:PivotTo(newCFV.Value)
		end)

		cFV = newCFV
	end

	if tweens[Door] then
		tweens[Door]:Destroy()
	end

	tweens[Door] = TWS:Create(cFV, info, {Value = initCF[Door] * CFrame.Angles(0, math.rad(Outward and -90 or 90), 0)})
	tweens[Door]:Play()
	
	return tweens[Door]
end

-- close door
function PropUtils.CloseDoor(Door: Model, Info: TweenInfo?): (Tween, Tween)
	local right = Door:FindFirstChild('Right') :: Model
	local left = Door:FindFirstChild('Left') :: Model

	return PropUtils.CloseDoorSingle(right, Info), PropUtils.CloseDoorSingle(left, Info)
end

-- close door single
function PropUtils.CloseDoorSingle(Door: Model, Info: TweenInfo?): Tween
	local info = Info or TweenInfo.new(.4, Enum.EasingStyle.Cubic)

	initCF[Door] = initCF[Door] or Door:GetPivot()

	local pivot = Door.PrimaryPart :: BasePart

	local cFV = pivot:FindFirstChildOfClass('CFrameValue') :: CFrameValue
	if not cFV then
		local newCFV = Instance.new('CFrameValue')
		newCFV = Instance.new('CFrameValue')
		newCFV.Value = Door:GetPivot()
		newCFV.Parent = pivot

		newCFV.Changed:Connect(function()
			Door:PivotTo(newCFV.Value)
		end)

		cFV = newCFV
	end

	if tweens[Door] then
		tweens[Door]:Destroy()
	end

	tweens[Door] = TWS:Create(cFV, info, {Value = initCF[Door]})
	tweens[Door]:Play()

	return tweens[Door]
end

-- add cframe value
function PropUtils.AddBoundCFrameValue(Prop: Model): CFrameValue
	local cFV = Prop:FindFirstChildOfClass('CFrameValue') :: CFrameValue
	
	if not cFV then
		local newCFV = Instance.new('CFrameValue')
		newCFV.Value = Prop:GetPivot()
		newCFV.Parent = Prop.PrimaryPart
		
		newCFV.Changed:Connect(function()
			Prop:PivotTo(newCFV.Value)
		end)
		
		cFV = newCFV
	end
	
	return cFV
end

-- open gift box
function PropUtils.OpenGiftBox(GiftBox: Model)
	local body = GiftBox:FindFirstChild('Body') :: Model
	local top = GiftBox:FindFirstChild('Top') :: Model

	local giftV = GiftBox:FindFirstChildOfClass('CFrameValue') or PropUtils.AddBoundCFrameValue(GiftBox)
	local topV = top:FindFirstChildOfClass('CFrameValue') or PropUtils.AddBoundCFrameValue(top)
	local bodyV = body:FindFirstChildOfClass('CFrameValue') or PropUtils.AddBoundCFrameValue(body)

	local initG = GiftBox:GetPivot()
	local initT = top:GetPivot()
	local initB = body:GetPivot()

	local t: Tween

	for i = 1, 2 do
		local timer = math.random(10,25)/100
		t = TWS:Create(giftV, TweenInfo.new(timer, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {Value = initG * CFrame.new(0.3,.7,0) * CFrame.Angles(0,0,math.rad(-5))})
		t:Play()
		t.Completed:Wait()

		t = TWS:Create(giftV, TweenInfo.new(timer, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Value = initG})
		t:Play()
		t.Completed:Wait()

		timer = math.random(10,25)/100
		t = TWS:Create(giftV, TweenInfo.new(timer, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {Value = initG * CFrame.new(-0.3,.7,0) * CFrame.Angles(0,0,math.rad(5))})
		t:Play()
		t.Completed:Wait()

		t = TWS:Create(giftV, TweenInfo.new(timer, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {Value = initG})
		t:Play()
		t.Completed:Wait()
	end

	local sound = GiftBox:FindFirstChildWhichIsA('Sound', true)
	if sound then
		sound:Play()
	end

	t = TWS:Create(topV, TweenInfo.new(.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {Value = initT * CFrame.new(3,.7,0) * CFrame.Angles(0,0,math.rad(-135))})
	t:Play()
	t.Completed:Wait()

	local bT = TWS:Create(bodyV, TweenInfo.new(.6, Enum.EasingStyle.Cubic), {Value = initB * CFrame.new(0,.25,.3) * CFrame.Angles(math.rad(-30), 0, 0)})
	bT:Play()
	bT.Completed:Wait()
end

-- open treasure chest
function PropUtils.OpenTreasureChest(TreasureChest: Model, Amount: number?)
	local top = TreasureChest:FindFirstChild('Top') :: Model
	local bottom = TreasureChest:FindFirstChild('Bottom') :: Model
	local topV = top:FindFirstChildOfClass('CFrameValue') or PropUtils.AddBoundCFrameValue(top)
	
	initCF[top] = initCF[top] or top:GetPivot()
	
	if tweens[TreasureChest] then
		tweens[TreasureChest]:Destroy()
	end
	
	local infoOut = TweenInfo.new(.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
	local infoIn = TweenInfo.new(.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
	local tween = TWS:Create(topV, infoOut, {Value = initCF[top] * CFrame.Angles(math.rad(-90),0,0)})
	tween:Play()
	
	tweens[TreasureChest] = tween

	local amount = Amount and (Amount <= 10 and Amount or Amount <= 50 and 15 or Amount <= 100 and 20 or math.clamp(Amount/10, 20, 50)) or 10
	
	print(Amount, amount)

	tween.Completed:Once(function()
		for i = 1, amount do
			task.delay(math.random(50, 1000)/1000, function()
				local coin = RPS.Assets.BaseParts.Props.Coin:Clone()
				coin.CFrame = bottom:GetPivot() * CFrame.new(0,3,0) * CFrame.Angles(0,0,math.rad(90))
				EFX_UTILS.AddTrail(coin, RPS.Assets.BaseParts.Trails.Coin)
				coin.Parent = WKS.Temp
				
				local pos = coin.Position
				local targetPos = (bottom:GetPivot() * CFrame.new(math.random(-100, 100)/10, 0, math.random(35, 155)/10)).Position
				local bezierPos = (pos + targetPos)/2 + Vector3.new(0,5,0)
				
				local timer = 24 / (targetPos - pos).Magnitude
				local t = 0
				
				local conn: RBXScriptConnection; conn = RNS.Heartbeat:Connect(function(DT)
					if t > 1 then
						conn:Disconnect()
						
						task.delay(2, function()
							coin:Destroy()
						end)
						
						return
					end

					t += DT * timer
					coin.Position = EFX_UTILS.BezierCurve(t, pos, bezierPos, targetPos)
				end)
			end)
		end
	end)

	task.delay(2.3, function()
		tweens[TreasureChest] = TWS:Create(topV, infoIn, {Value = initCF[top]})
		tweens[TreasureChest]:Play()
	end)
end

return PropUtils
