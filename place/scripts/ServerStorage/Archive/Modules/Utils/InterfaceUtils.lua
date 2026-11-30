--!strict
local InterfaceUtils = {}

local PLS = game:GetService('Players')
local GUI = game:GetService('GuiService')
local TWS = game:GetService('TweenService')
local RPS = game:GetService('ReplicatedStorage')
local STG = game:GetService('StarterGui')
local SDS = game:GetService('SoundService')

local IMG_CONFIGS = require(RPS.Modules.Configs.ImageConfigs)
local ANM_UTILS = require(script.Parent.AnimationUtils)
local CHR_UTILS = require(script.Parent.CharacterUtils)
local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local DCS_CSignals = require(RPS.Modules.Services.DecisionService.DecisionClientSignals)
local AUD_UTILS = require(script.Parent.AudioUtils)

local plr = PLS.LocalPlayer :: Player
local mouse = plr:GetMouse()
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(STG.HUD))
local decisionGui = plr.PlayerGui:WaitForChild('DecisionGui', 100) :: typeof(STG.DecisionGui)
local personGui = plr.PlayerGui:WaitForChild('Person')

local tweens: {[GuiObject]: Tween} = {}
local hoverConns: {[GuiButton]: {Enter: RBXScriptConnection, Leave: RBXScriptConnection}} = {}

local dialogueInstances: {BillboardGui | Attachment} = {}

-- change amount to spaced between every 3 digits
function InterfaceUtils.GetSpacedAmount(Amount: number): string
	local split = tostring(math.floor(Amount)):split('')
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

-- add stats gui to character
function InterfaceUtils.AddStats(Model: Model, Level: number, Name: {Title: string, Color: Color3}?): (BillboardGui, Frame, Frame)
	local head = Model:FindFirstChild('Head') :: BasePart

	local gui = script.Stats:Clone()
	gui.Parent = head
	gui.Enabled = true
	gui.Health.Visible = false

	local bar = gui.Health.Fill
	bar.Size = UDim2.new(1, 0, 1, 0)

	if Name then
		gui.Title.Text = Name.Title
		gui.Title.TextColor3 = Name.Color
		gui.Title.Visible = true
	end

	for i = 1, Level do 
		local imgL = gui.Levels:FindFirstChild('Lvl'..i) :: ImageLabel
		if not imgL then
			continue
		end

		imgL.Visible = true
	end

	return gui, bar, gui.Levels
end

-- tween gui object
function InterfaceUtils.TweenGuiObject(GuiObject: GuiObject, TweenInfo: TweenInfo, Properties: {[string]: any}): Tween
	if tweens[GuiObject] then
		tweens[GuiObject]:Destroy()
	end

	local tween = TWS:Create(GuiObject, TweenInfo, Properties)
	tween:Play()

	tweens[GuiObject] = tween

	return tween
end

-- return if gui object is tweening is tweening
function InterfaceUtils.IsTweening(GuiObject: GuiObject): (boolean, Tween?)
	local tween = tweens[GuiObject]
	return tween and tween.PlaybackState == Enum.PlaybackState.Playing or false, tween
end


-- add button hover effect
function InterfaceUtils.AddButtonEffect(Button: GuiButton, Hover: {[string]: any}?, Leave: {[string]: any}?, TInfo: TweenInfo?, HoverSound: Sound?): {Enter: RBXScriptConnection, Leave: RBXScriptConnection}
	local size = Button.Size

	if hoverConns[Button] then
		hoverConns[Button].Enter:Disconnect()
		hoverConns[Button].Leave:Disconnect()
	end

	local info = TInfo or TweenInfo.new(.15, Enum.EasingStyle.Cubic)

	local enter: RBXScriptConnection; enter = Button.MouseEnter:Connect(function()
		InterfaceUtils.TweenGuiObject(Button, info, Hover or {
			Rotation = 5,
			Size = UDim2.fromScale(size.X.Scale * 1.1,size.Y.Scale * 1.1)
		})
		
		if HoverSound then
			HoverSound:Play()
		else
			SDS.UI.Hover:Play()
		end
	end)
	local leave: RBXScriptConnection; leave = Button.MouseLeave:Connect(function()
		InterfaceUtils.TweenGuiObject(Button, info, Leave or {
			Rotation = 0,
			Size = size
		})
	end)

	hoverConns[Button] = {
		Enter = enter,
		Leave = leave
	}

	return hoverConns[Button]
end


-- play dialogue
function InterfaceUtils.PlayDialogue(Character: Model, Object: Model | string, Mumble: Sound, Animation: {string}?, PCFrame: CFrame?): (Attachment, BillboardGui)
	local root = Character:FindFirstChild('HumanoidRootPart') :: BasePart
	local pictureAtt = root:FindFirstChild('PictureAtt') :: typeof(script.PictureAtt)
	
	local gui: typeof(script.PictureAtt.SpeechGui)
	
	if not pictureAtt then
		pictureAtt = script.PictureAtt:Clone()
		gui = pictureAtt.SpeechGui
		
		gui.Frame.Bubble1.Size = UDim2.new()
		gui.Frame.Bubble2.Size = UDim2.new()
		gui.Frame.Main.Size = UDim2.new()
		
		pictureAtt.Parent = root

		local info = TweenInfo.new(.3, Enum.EasingStyle.Cubic)

		local bubble1T = InterfaceUtils.TweenGuiObject(gui.Frame.Bubble1, info, {Size = UDim2.fromScale(.9,.1)})
		bubble1T.Completed:Wait()
		
		local bubble2T = InterfaceUtils.TweenGuiObject(gui.Frame.Bubble2, info, {Size = UDim2.fromScale(.9,.15)})
		bubble2T.Completed:Wait()
		
		local mainT = InterfaceUtils.TweenGuiObject(gui.Frame.Main, info, {Size = UDim2.fromScale(.9,.6)})
		mainT.Completed:Wait()
	end
	
	gui = pictureAtt.Gui.Value
	gui.Parent = plr.PlayerGui

	local info = TweenInfo.new(.225, Enum.EasingStyle.Cubic)
	local view = gui.Frame.Main.View
	local icon = gui.Frame.Main.Icon

	if view.Size.X.Scale > 0 and view.Visible then
		local closeT = InterfaceUtils.TweenGuiObject(view, info, {Size = UDim2.new()})
		closeT.Completed:Wait()
	elseif icon.Size.X.Scale > 0 and icon.Visible then
		local closeT = InterfaceUtils.TweenGuiObject(icon, info, {Size = UDim2.new()})
		closeT.Completed:Wait()
	end
	
	local openT: Tween
	
	if typeof(Object) == 'Instance' and Object:IsA('Model') then
		Object:PivotTo(PCFrame or Object:GetAttribute('ViewCF') or CFrame.new(0,-3,0))
		
		local existingModel = view.WorldModel:FindFirstChildOfClass('Model')

		if existingModel then
			existingModel:Destroy()
		end
		
		Object.Parent = view.WorldModel
		view.Visible = true

		local animator = Object:FindFirstChildWhichIsA('Animator', true)
		if animator and Animation then
			ANM_UTILS.PlayAnimation(animator, ANM_UTILS.GetAnimationFromPath(Animation))
		end
		
		openT = InterfaceUtils.TweenGuiObject(view, info, {Size = UDim2.fromScale(.6,.6)})
	elseif typeof(Object) == 'string' then
		icon.Image = Object
		openT = InterfaceUtils.TweenGuiObject(icon, info, {Size = UDim2.fromScale(.5,.5)})
	end
	
	openT.Completed:Wait()
	Mumble:Play()
	
	if not table.find(dialogueInstances :: {Attachment}, pictureAtt) then
		table.insert(dialogueInstances, pictureAtt :: Attachment)
	end
	
	if not table.find(dialogueInstances, gui) then
		table.insert(dialogueInstances, gui)
	end
	
	return pictureAtt, gui
end

-- hide and destroy dialogue instances
function InterfaceUtils.HideDialogueInstances(Info: TweenInfo?)
	local tween: Tween?
	if Info then
		for _, instance in dialogueInstances :: {typeof(script.PictureAtt.SpeechGui)} do
			if not instance:IsA('BillboardGui') then
				continue
			end
			
			tween = InterfaceUtils.TweenGuiObject(instance.Frame, Info, {GroupTransparency = 1})
		end
	end
	
	task.spawn(function()
		if tween then
			tween.Completed:Wait()
		end

		for _, instance in dialogueInstances do
			instance:Destroy()
		end
		
		table.clear(dialogueInstances)
	end)
end

-- create viewport from view config
function InterfaceUtils.CreateViewportFromViewConfig(ViewConfig: CFG_TYPES.ViewConfig, Parent: Instance, Plaintiffs: {[number]: Model}): ViewportFrame
	local view = script.View:Clone()
	view.Parent = Parent
	view.Position = ViewConfig.Position
	view.Size = ViewConfig.Size
	view.ZIndex = ViewConfig.ZIndex or view.ZIndex

	local object = ViewConfig.Subject

	local clone: Model
	local animator: Animator
	if typeof(object) == 'Instance' and object:IsA('Model') then
		clone = object:Clone()
	elseif typeof(object) == 'number' then
		clone = Plaintiffs[object]:Clone()
	elseif typeof(object) == 'string' then
		clone, animator = CHR_UTILS.Create(object)
	elseif object == nil then
		local char = plr.Character or plr.CharacterAdded:Wait()
		clone = char
	end

	animator = animator or clone:FindFirstChildWhichIsA('Animator', true) :: Animator

	local animPath = ViewConfig.Animation

	if animPath then
		ANM_UTILS.PlayAnimation(animator, ANM_UTILS.GetAnimationFromPath(animPath))
	end

	clone:PivotTo(ViewConfig.CFrame)
	clone.Parent = view.WorldModel
	
	return view
end

-- play decision
function InterfaceUtils.PlayDecision(Parent: Instance, DecisionConfig: CFG_TYPES.DecisionConfig, Plaintiffs: {[number]: Model}): Attachment
	local decisionAtt = Parent:FindFirstChild('DecisionAtt') :: Attachment
	
	if not decisionAtt then
		decisionAtt = script.DecisionAtt:Clone()
	end
	
	decisionGui.Adornee = decisionAtt
	decisionAtt.Parent = Parent
	
	local num = 0
	
	for _, child in decisionGui.Frame.Choices:GetChildren() do
		if child.Name ~= 'Choice' then
			child:Destroy()
		end
	end
	
	for _, choice in DecisionConfig.Choices do
		num += 1
	end
	
	local choiceBs: {GuiButton} = {}
	
	local added = 0
	for choiceIndex, choice in DecisionConfig.Choices do
		local choiceB = decisionGui.Frame.Choices.Choice:Clone()
		choiceB.Title.Text = choice.Title
		choiceB.Parent = decisionGui.Frame.Choices
		choiceB.Name = 'Choice'..added
		choiceB.Visible = true
		
		if num == 1 then
			choiceB.Position = UDim2.fromScale(1.5, .5)
		elseif num == 2 then
			choiceB.Position = UDim2.fromScale(1.5, .25 + .5 * added)
		elseif num == 3 then
			choiceB.Position = UDim2.fromScale(1.5, .165 + .33 * added)
		end
		
		for _, subject in choice.Subjects do
			InterfaceUtils.CreateViewportFromViewConfig(subject, choiceB, Plaintiffs)
		end
		
		table.insert(choiceBs, choiceB)
		
		InterfaceUtils.AddButtonEffect(choiceB, {ImageColor3 = Color3.fromRGB(255, 239, 149), Size = UDim2.fromScale(choiceB.Size.X.Scale * 1.1, choiceB.Size.Y.Scale * 1.1)}, {ImageColor3 = Color3.new(1,1,1), Size = UDim2.fromScale(choiceB.Size.X.Scale, choiceB.Size.Y.Scale)}, TweenInfo.new(.15, Enum.EasingStyle.Cubic))
		
		choiceB.Activated:Connect(function()
			SDS.UI.Choice:Play()
			DCS_CSignals.DecisionMade:Fire(choiceIndex)
			InterfaceUtils.HideDecision()
		end)
		
		if DecisionConfig.Name == 'Wolves' then
			InterfaceUtils.TweenGuiObject(choiceB, TweenInfo.new(.25, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1, true), {ImageColor3 = Color3.fromRGB(255, 239, 149)})
		end
		
		added += 1
	end
	
	decisionGui.Frame.Scene.Position = UDim2.fromScale(-1.05, .5)
	decisionGui.Frame.Scene.Portrait.Title.TextLabel.Text = DecisionConfig.Portrait.Title
	decisionGui.Enabled = true
	
	for _, subject in DecisionConfig.Portrait.Subjects do
		InterfaceUtils.CreateViewportFromViewConfig(subject, decisionGui.Frame.Scene, Plaintiffs)
	end
	
	local info = TweenInfo.new(.45, Enum.EasingStyle.Cubic)
	
	local sceneTween = InterfaceUtils.TweenGuiObject(decisionGui.Frame.Scene, info, {Position = UDim2.fromScale(.05, .5)})
	sceneTween.Completed:Wait()
	
	for _, choiceB in choiceBs do
		local tween = InterfaceUtils.TweenGuiObject(choiceB, info, {Position = UDim2.fromScale(0.5, choiceB.Position.Y.Scale)})
		tween.Completed:Once(function()
			choiceB.Active = true
		end)
		
		task.wait(.25)
	end
	
	return decisionAtt
end

-- hide decision
function InterfaceUtils.HideDecision()
	local dur = .4
	local info = TweenInfo.new(dur, Enum.EasingStyle.Cubic)
	InterfaceUtils.TweenGuiObject(decisionGui.Frame.Scene, info, {Position = UDim2.fromScale(-1.05, .5)})
	
	for _, choiceB in decisionGui.Frame.Choices:GetChildren() :: {GuiButton} do
		choiceB.Active = false
		InterfaceUtils.TweenGuiObject(choiceB, info, {Position = UDim2.fromScale(1.5, choiceB.Position.Y.Scale)})
	end
	
	task.delay(dur, function()
		decisionGui.Enabled = false
	end)
end

-- blink
function InterfaceUtils.Blink(Duration: number?): number
	local duration = Duration and Duration/2 or 0.165
	
	local info = TweenInfo.new(.165, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, 0, true)

	InterfaceUtils.TweenGuiObject(personGui.UpperLid, info, {Position = UDim2.fromScale(.5, .5)})
	InterfaceUtils.TweenGuiObject(personGui.LowerLid, info, {Position = UDim2.fromScale(.5, .5)})
	
	return duration
end


-- play blackscreen
function InterfaceUtils.PlayBlackScreen(Duration: number?)
	local duration = Duration and Duration/2 or 0.165

	local info = TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, 0, true)

	InterfaceUtils.TweenGuiObject(gui.Blackscreen, info, {BackgroundTransparency = 0})

	return duration
end


-- pop up currency
function InterfaceUtils.PopUpCurrency(Currency: string, Amount: number)
	if Amount <= 0 then
		return
	end

	local imageL = gui.Popups.Icon

	if not imageL then
		return
	end

	local popups = math.ceil(Amount > 50 and math.max(50, Amount/10) or Amount)
	popups = math.clamp(popups, 1, 100)

	local inset = GUI:GetGuiInset()
	local initSize = UDim2.new()
	local mousePos = UDim2.fromOffset(mouse.X + inset.X, mouse.Y + inset.Y)
	local newSize = UDim2.fromScale(0.05, 0.06)

	for i = 1, popups do
		local clone = imageL:Clone()
		clone.Image = IMG_CONFIGS.Currency[Currency]
		clone.Size = initSize
		clone.Position = mousePos
		clone.Parent = gui.Popups.Temp
		clone.Rotation = math.random(0, 360)
		clone.Visible = true

		--local newPos = UDim2.fromOffset(mouse.X + inset.X + math.random(-100, 100), mouse.Y + inset.Y + math.random(-100, 100))

		local sizeInfo = TweenInfo.new(math.random(10,15)/100, Enum.EasingStyle.Back)
		local sizeTween = TWS:Create(clone, sizeInfo, {
			Size = newSize
		})
		sizeTween:Play()

		local newRot = math.random(0, 360)
		local timeToPos = math.random(30,40)/100
		local posInfo = TweenInfo.new(timeToPos, Enum.EasingStyle.Cubic)
		local posTween = TWS:Create(clone, posInfo, {
			Position = UDim2.new(math.random(-175, 175)/1000, mouse.X + inset.X, math.random(-300, 300)/1000, mouse.Y + inset.Y),
		})
		posTween:Play()

		local rotTween = TWS:Create(clone, TweenInfo.new(timeToPos + timeToPos/3, Enum.EasingStyle.Back), {
			Rotation = newRot
		})
		rotTween:Play()

		posTween.Completed:Once(function()
			task.wait(.35)
			sizeTween:Destroy()
			sizeTween = TWS:Create(clone, sizeInfo, {
				Size = initSize
			})
			sizeTween:Play()

			sizeTween.Completed:Once(function()
				clone:Destroy()
			end)
		end)
	end
end

-- gold billboard gui popup
function InterfaceUtils.GoldBillboardGuiPopup(Character: Model | BasePart, Amount: number | string)
	local num = typeof(Amount) == 'string' and tonumber(Amount)
	if typeof(Amount) == 'number' and Amount <= 0 or num and num <= 0 then
		return
	end
	
	local head = Character:IsA('BasePart') and Character or Character:FindFirstChild('Head') :: BasePart

	local gui = script.Gold:Clone()
	gui.Amount.Text = typeof(Amount) == 'string' and Amount or tostring(math.floor(Amount))
	gui.Parent = head

	local info = TweenInfo.new(1, Enum.EasingStyle.Cubic)
	local tween = TWS:Create(gui, info, {StudsOffset = Vector3.new(math.random(-150, 150)/100, math.random(1050, 1150)/100, 0)})

	tween:Play()
	tween.Completed:Once(function()
		info = TweenInfo.new(.3, Enum.EasingStyle.Sine)
		tween = InterfaceUtils.TweenGuiObject(gui.Amount, info, {TextTransparency = 1})
		InterfaceUtils.TweenGuiObject(gui.Icon, info, {ImageTransparency = 1})
		TWS:Create(gui.Amount.UIStroke, info, {Transparency = 1}):Play()

		tween.Completed:Wait()
		gui:Destroy()
	end)
end

-- tax billboard gui popup
function InterfaceUtils.TaxBillboardGuiPopup(Character: Model, Amount: number)
	if Amount <= 0 then
		return
	end

	local head = Character:FindFirstChild('Head') :: BasePart

	local gui = script.Tax:Clone()
	gui.Amount.Text = tostring(math.floor(Amount))
	gui.Parent = head

	local info = TweenInfo.new(1, Enum.EasingStyle.Cubic)
	local tween = TWS:Create(gui, info, {StudsOffset = Vector3.new(math.random(-150, 150)/100, math.random(650, 750)/100, 0)})

	tween:Play()
	tween.Completed:Once(function()
		info = TweenInfo.new(.3, Enum.EasingStyle.Sine)
		tween = InterfaceUtils.TweenGuiObject(gui.Amount, info, {TextTransparency = 1})
		InterfaceUtils.TweenGuiObject(gui.Icon, info, {ImageTransparency = 1})
		TWS:Create(gui.Amount.UIStroke, info, {Transparency = 1}):Play()

		tween.Completed:Wait()
		gui:Destroy()
	end)
end

--[[
-- slide currency to holder
function InterfaceUtils.SlideCurrency(Currency: string, Amount: number)
	if Amount <= 0 then
		return
	end

	local imageL = gui.Popups:FindFirstChild(Currency) :: ImageLabel?

	if not imageL then
		return
	end

	local popups = math.ceil(Amount > 50 and math.max(50, Amount/10) or Amount)
	popups = math.clamp(popups, 1, 100)

	local inset = GUI:GetGuiInset()
	local initSize = UDim2.new()
	local mousePos = UDim2.fromOffset(mouse.X + inset.X, mouse.Y + inset.Y)
	local newSize = UDim2.fromScale(0.05, 0.06)

	for i = 1, popups do
		local clone = imageL:Clone()
		clone.Size = initSize
		clone.Position = mousePos
		clone.Parent = gui.Popups.Temp
		clone.Rotation = math.random(0, 360)
		clone.Visible = true

		--local newPos = UDim2.fromOffset(mouse.X + inset.X + math.random(-100, 100), mouse.Y + inset.Y + math.random(-100, 100))

		local sizeInfo = TweenInfo.new(math.random(10,15)/100, Enum.EasingStyle.Back)
		local sizeTween = TWS:Create(clone, sizeInfo, {
			Size = newSize
		})
		sizeTween:Play()

		local newRot = math.random(0, 360)
		local timeToPos = math.random(30,40)/100
		local posInfo = TweenInfo.new(timeToPos, Enum.EasingStyle.Cubic)
		local posTween = TWS:Create(clone, posInfo, {
			Position = UDim2.new(math.random(-175, 175)/1000, mouse.X + inset.X, math.random(-300, 300)/1000, mouse.Y + inset.Y),
		})
		posTween:Play()

		local rotTween = TWS:Create(clone, TweenInfo.new(timeToPos + timeToPos/3, Enum.EasingStyle.Back), {
			Rotation = newRot
		})
		rotTween:Play()

		posTween.Completed:Once(function()
			task.wait(.35)
			sizeTween:Destroy()
			sizeTween = TWS:Create(clone, sizeInfo, {
				Size = initSize
			})
			sizeTween:Play()

			sizeTween.Completed:Once(function()
				clone:Destroy()
			end)
		end)
	end
end
]]

return InterfaceUtils
