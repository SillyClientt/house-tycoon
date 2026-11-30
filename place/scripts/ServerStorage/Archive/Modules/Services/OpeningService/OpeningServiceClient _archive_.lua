--!strict
local OpeningServiceClient = {}

local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService("Workspace")
local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local CTP = game:GetService('ContentProvider')
local SDS = game:GetService('SoundService')
local RPF = game:GetService('ReplicatedFirst')

local CAM_UTILS = require(RPS.Modules.Utils.CameraUtils)
local PRP_UTILS = require(RPS.Modules.Utils.PropUtils)
local LGT_UTILS = require(RPS.Modules.Utils.LightUtils)
local ANM_UTILS = require(RPS.Modules.Utils.AnimationUtils)
local AUD_UTILS = require(RPS.Modules.Utils.AudioUtils)
local DRS_UTILS = require(RPS.Modules.Utils.DressUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local DAT_Client = require(RPS.Modules.Packages.DataService).client

local plr = PLS.LocalPlayer :: Player
local openingGui = plr.PlayerGui:WaitForChild('Opening')
local mouse = plr:GetMouse()

local kneeling: {[Model]: AnimationTrack} = {}

local armsTemplate = RPS.Assets.OpeningService.Arms
local camSpeed = 8

local start = RPF.Start

-- initialize cutscene service client-side
function OpeningServiceClient:Init()
	if DAT_Client:get('Onboarding') ~= 'Coronation' then
		return
	end
	
	local plot: Model
	
	while not plot do
		task.wait()
		
		for _, plotModel in WKS.Plots:GetChildren() :: {Model} do
			if plotModel:GetAttribute('Player') == plr.Name then
				plot = plotModel
				break
			end
		end
	end

	start:PivotTo(plot:GetPivot())
	start.Parent = WKS.Temp
	
	local arms = armsTemplate:Clone()
	local startCF = start.Spawn.CFrame
	arms:PivotTo(startCF)
	arms.Parent = WKS.Temp
	
	RNS:BindToRenderStep('Arms Follow Mouse', Enum.RenderPriority.Input.Value + 1, function()
		arms:PivotTo(CFrame.new(startCF.Position, mouse.Hit.Position))
	end)
	
	CAM_UTILS.SetCameraToCFrame(startCF)
	
	local origChar = (plr.Character or plr.CharacterAdded:Wait())
	origChar.Archivable = true
	
	local priest = start.NPCs.Priest
	local priestAnimator = priest.Humanoid.Animator
	
	ANM_UTILS.PlayAnimation(priestAnimator, RPS.Assets.OpeningService.HoldCrown)
	
	task.wait(3)
	
	local open = start.Open.Attachment.Open
	open.Enabled = true
	
	open.Triggered:Wait()
	
	open.Enabled = false
	
	local armsAnimator = arms.Humanoid.Animator
	local track = armsAnimator:LoadAnimation(arms.OpenGate)
	
	track:Play()
	
	local doorTween: Tween
	
	track:GetMarkerReachedSignal('OpenGate'):Once(function()
		start.Gate.Pivot.Open:Play()
		doorTween = PRP_UTILS.OpenDoor(start.Gate, TweenInfo.new(3, Enum.EasingStyle.Linear))
		local tween = LGT_UTILS.TweenLighting({ExposureCompensation = -1}, TweenInfo.new(.7, Enum.EasingStyle.Linear))
		tween.Completed:Once(function()
			LGT_UTILS.TweenLighting({ExposureCompensation = 0}, TweenInfo.new(1, Enum.EasingStyle.Linear))
		end)
		
		CAM_UTILS.TweenFOV(40, TweenInfo.new(3, Enum.EasingStyle.Linear))
	end)
	
	task.wait(1.7)

	local char = origChar:Clone()
	char.Parent = script

	local step1 = RPS.Assets.OpeningService.Step1:Clone()
	step1.Parent = char:FindFirstChild('RightFoot') :: BasePart

	local step2 = RPS.Assets.OpeningService.Step2:Clone()
	step2.Parent = char:FindFirstChild('LeftFoot') :: BasePart

	local human = char:FindFirstChild('Humanoid') :: Humanoid
	local animator = human:FindFirstChildOfClass('Animator') :: Animator

	RNS:BindToRenderStep('Kneel Once Passed', Enum.RenderPriority.Input.Value + 1, function()
		for _, knight in start.NPCs.Knights:GetChildren() :: {Model} do
			if knight:GetPivot().Z < char:GetPivot().Z then
				continue
			end

			if kneeling[knight] then
				continue
			end

			local human = knight:FindFirstChildOfClass('Humanoid') :: Humanoid
			local animator = human:FindFirstChildOfClass('Animator') :: Animator

			kneeling[knight] = ANM_UTILS.PlayAnimation(animator, RPS.Assets.OpeningService.Kneel, .65)
		end
	end)

	local clothing: {Accessory} = {RPS.Assets.OpeningService.Shirt, RPS.Assets.OpeningService.Pants, RPS.Assets.OpeningService.Cape}
	
	local walkTrack = ANM_UTILS.PlayAnimation(animator, RPS.Assets.OpeningService.Walk)

	DRS_UTILS.DressUp(char, clothing)
	
	RNS:UnbindFromRenderStep('Arms Follow Mouse')
	arms:Destroy()
	
	doorTween.Completed:Wait()

	AUD_UTILS.PlayMusic(SDS.Cathedral)

	local camTweening = true
	local bStep1 = RPS.Assets.OpeningService.Step1:Clone()
	local bStep2 = RPS.Assets.OpeningService.Step2:Clone()
	bStep1.Parent = SDS
	bStep2.Parent = SDS
	
	local step: Sound = bStep1

	task.spawn(function()
		while camTweening do
			step:Play()
			step = step == bStep2 and bStep1 or bStep2
			task.wait(1)
		end
	end)
	
	local moveCF = start.Move.CFrame
	local moveTween = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new((startCF.Position - moveCF.Position).Magnitude/camSpeed, Enum.EasingStyle.Linear), 40)
	
	moveTween.Completed:Wait()
	
	camTweening = false
	
	local cutscene1F = start.Cutscene1
	startCF = cutscene1F.Start.CFrame
	moveCF = cutscene1F.End.CFrame

	char.Parent = WKS.Temp
	char:PivotTo(cutscene1F.Pivot:GetPivot())

	human.WalkSpeed = camSpeed
	human:MoveTo(cutscene1F.Target.CFrame.Position)

	local moving = true
	local step: Sound = step1

	task.spawn(function()
		while moving do
			step:Play()
			step = step == step2 and step1 or step2
			task.wait(1.065)
		end
	end)
	
	local timeForTween = (startCF.Position - moveCF.Position).Magnitude/camSpeed
	local cutscene1T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35)
	
	cutscene1T.Completed:Wait()
	
	local cutscene2F = start.Cutscene2
	startCF = cutscene2F.Start.CFrame
	moveCF = cutscene2F.End.CFrame

	local pivotCF = cutscene2F.Pivot.CFrame
	local targetCF = cutscene2F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene2T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 25,35)

	human:MoveTo(targetCF.Position)
	
	cutscene2T.Completed:Wait()

	local cutscene3F = start.Cutscene3
	startCF = cutscene3F.Start.CFrame
	moveCF = cutscene3F.End.CFrame

	pivotCF = cutscene3F.Pivot.CFrame
	targetCF = cutscene3F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene3T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 25)

	human:MoveTo(targetCF.Position)
	
	cutscene3T.Completed:Wait()

	local cutscene4F = start.Cutscene4
	startCF = cutscene4F.Start.CFrame
	moveCF = cutscene4F.End.CFrame

	pivotCF = cutscene4F.Pivot.CFrame
	targetCF = cutscene4F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene4T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 25)

	human:MoveTo(targetCF.Position)
	
	cutscene4T.Completed:Wait()

	task.spawn(function()
		task.wait(.5)
		local tween = INT_UTILS.TweenGuiObject(openingGui.Presents, TweenInfo.new(.4, Enum.EasingStyle.Cubic), {GroupTransparency = 0})
		tween.Completed:Wait()
		
		task.wait(4.5)
		INT_UTILS.TweenGuiObject(openingGui.Presents, TweenInfo.new(.4, Enum.EasingStyle.Cubic), {GroupTransparency = 1})
	end)

	local cutscene5F = start.Cutscene5
	startCF = cutscene5F.Start.CFrame
	moveCF = cutscene5F.End.CFrame

	pivotCF = cutscene5F.Pivot.CFrame
	targetCF = cutscene5F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene5T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 25)

	human:MoveTo(targetCF.Position)
	
	cutscene5T.Completed:Wait()

	local cutscene6F = start.Cutscene6
	startCF = cutscene6F.Start.CFrame
	moveCF = cutscene6F.End.CFrame

	pivotCF = cutscene6F.Pivot.CFrame
	targetCF = cutscene6F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene6T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 25)

	human:MoveTo(targetCF.Position)
	
	cutscene6T.Completed:Wait()
	
	walkTrack:Stop(1)
	moving = false
	
	task.wait(1)
	
	--local tween = AUD_UTILS.TweenMusic(TweenInfo.new(5, Enum.EasingStyle.Linear), {Volume = 0})
	
	local crown = start.Crown
	
	CAM_UTILS.SetCameraToCFrame(start.Cutscene7.Start.CFrame, 30)
	
	local crownTrack = ANM_UTILS.PlayAnimation(priestAnimator, RPS.Assets.OpeningService.Crown)

	local root = (char:FindFirstChild('HumanoidRootPart') :: BasePart)
	root.Anchored = true
	
	crownTrack:GetMarkerReachedSignal('CrownGiven'):Once(function()
		local weld = crown.Weld
		weld.Part0 = char:FindFirstChild('Head') :: BasePart
		weld.C0 = CFrame.new(0, 0.7, 0)
		crown.Parent = char
		SDS.Murmur.Volume = 0
	end)
	
	crownTrack.Ended:Wait()
	
	root.Anchored = false

	local cutscene8F = start.Cutscene8
	startCF = cutscene8F.Start.CFrame
	moveCF = cutscene8F.End.CFrame

	priest:PivotTo(cutscene8F.PriestPivot.CFrame)
	ANM_UTILS.PlayAnimation(priestAnimator, RPS.Assets.OpeningService.Kneel)
	
	pivotCF = cutscene8F.Pivot.CFrame
	targetCF = cutscene8F.Target.CFrame

	timeForTween = (targetCF.Position - pivotCF.Position).Magnitude/camSpeed
	local cutscene8T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 35)

	human:MoveTo(targetCF.Position)

	walkTrack = ANM_UTILS.PlayAnimation(animator, RPS.Assets.OpeningService.Walk)
	moving = true

	task.spawn(function()
		task.wait(.2)
		while moving do
			step:Play()
			step = step == step2 and step1 or step2
			task.wait(1.08)
		end
	end)
	
	cutscene8T.Completed:Wait()
	moving = false
	walkTrack:Stop(1)
	
	task.wait(1)
	
	char.Parent = script
	
	local cutscene9F = start.Cutscene9
	startCF = cutscene9F.Start.CFrame
	moveCF = cutscene9F.End.CFrame

	local cutscene9T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(3, Enum.EasingStyle.Linear), 35)

	cutscene9T.Completed:Wait()
	
	local throneSit = ANM_UTILS.PlayAnimation(animator, RPS.Assets.OpeningService.ThroneSit)

	char.Parent = WKS.Temp
	root.Anchored = true

	char:PivotTo(start.ThroneSeat.CFrame)
	
	for _, char in start.NPCs.Audience:GetChildren() do
		local animator = char:FindFirstChildWhichIsA('Animator', true) :: Animator
		
		task.delay(math.random(1,30)/100, function()
			ANM_UTILS.PlayAnimation(animator, RPS.Assets.OpeningService.Kneel, 1)
		end)
	end
	
	task.wait(2)

	--CAM_UTILS.SetCameraToCFrame(startCF, 35)
	
	local cutscene10F = start.Cutscene10
	startCF = cutscene10F.Start.CFrame
	moveCF = cutscene10F.End.CFrame
	
	timeForTween = (moveCF.Position - startCF.Position).Magnitude/16
	local cutscene10T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(timeForTween, Enum.EasingStyle.Linear), 35, 15)

	cutscene10T.Completed:Wait()
	
	RNS:UnbindFromRenderStep('Kneel Once Passed')
	
	task.wait(1)
	
	local logoTween = INT_UTILS.TweenGuiObject(openingGui.Logo, TweenInfo.new(2, Enum.EasingStyle.Cubic), {ImageTransparency = 0})

	logoTween.Completed:Wait()
	
	task.wait(2)
	
	local cutscene11F = start.Cutscene11
	startCF = cutscene11F.Start.CFrame
	moveCF = cutscene11F.End.CFrame

	pivotCF = cutscene11F.Pivot.CFrame
	targetCF = cutscene11F.Target.CFrame
	
	local cutscene11T = CAM_UTILS.PlayCutscene(startCF, moveCF, TweenInfo.new(2, Enum.EasingStyle.Linear), 15, 35)

	local chicken = RPS.Assets.OpeningService.Chicken:Clone()
	chicken:PivotTo(pivotCF)
	
	INT_UTILS.TweenGuiObject(openingGui.Logo, TweenInfo.new(.5, Enum.EasingStyle.Cubic), {ImageTransparency = 1})
	
	local chickenHuman = chicken.Humanoid
	local chickenAnimator = chickenHuman.Animator
	chicken.Parent = WKS.Temp
	
	ANM_UTILS.PlayAnimation(chickenAnimator, RPS.Animations.Chicken.Walk)
	
	local musicTween = AUD_UTILS.TweenMusic(TweenInfo.new(.6), {Volume = 0})
	
	task.spawn(function()
		musicTween.Completed:Wait()

		local cluck = chicken.Head.Cluck
		cluck:Play()
	end)
	
	chickenHuman.WalkSpeed = (targetCF.Position - pivotCF.Position).Magnitude / 6
	chickenHuman:MoveTo(targetCF.Position)
	
	chickenHuman.MoveToFinished:Wait()
	
	local bSTween = INT_UTILS.TweenGuiObject(openingGui.Blackscreen, TweenInfo.new(1, Enum.EasingStyle.Linear), {BackgroundTransparency = 0})
	bSTween.Completed:Wait()
	
	-- remove everything
	start:Destroy()
	chicken:Destroy()
	char:Destroy()
	
	local plrChar = plr.Character or plr.CharacterAdded:Wait()
	plrChar:PivotTo(plot:GetPivot())

	RPS.Remotes.OnboardingService.FinishedScene:FireServer()
		
	task.wait(1)
	--CAM_UTILS.ResetCamera()
	
	bSTween = INT_UTILS.TweenGuiObject(openingGui.Blackscreen, TweenInfo.new(1, Enum.EasingStyle.Linear), {BackgroundTransparency = 1})
	bSTween.Completed:Wait()
end

return OpeningServiceClient
