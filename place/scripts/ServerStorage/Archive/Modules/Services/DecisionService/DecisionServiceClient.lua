--!strict
local DecisionServiceClient = {}

type DialogueData = {[number]: {PlaintiffNo: number, Subject: Model, Object: Model, DialogueConfig: CFG_TYPES.DialogueConfig, Mumble: Sound}}
	
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService("Workspace")
local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local CTP = game:GetService('ContentProvider')
local SDS = game:GetService('SoundService')
local RPF = game:GetService('ReplicatedFirst')
local PPS = game:GetService('ProximityPromptService')

local CAM_UTILS = require(RPS.Modules.Utils.CameraUtils)
local PRP_UTILS = require(RPS.Modules.Utils.PropUtils)
local LGT_UTILS = require(RPS.Modules.Utils.LightUtils)
local ANM_UTILS = require(RPS.Modules.Utils.AnimationUtils)
local AUD_UTILS = require(RPS.Modules.Utils.AudioUtils)
local CHR_UTILS = require(RPS.Modules.Utils.CharacterUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local DCS_CONFIGS = require(RPS.Modules.Configs.DecisionConfigs)
local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local DAT_Client = require(RPS.Modules.Packages.DataService).client
local DCS_CSignals = require(script.Parent.DecisionClientSignals)
local DAT_TYPES = require(RPS.Modules.Types.DataTypes)

local plr = PLS.LocalPlayer :: Player

local plot: Model
local court: Model
local seat: Seat

local rightGuard: Animator
local leftGuard: Animator

local playingDecision = false
local state = 'Inactive'
local plaintiffs: {[number]: Model} = {}
local plaintiffsData: {[number]: DAT_TYPES.NPCData} = {}

-- initialize cutscene service client-side
function DecisionServiceClient:Init()
	DCS_CSignals.DecisionMade:Connect(function(Choice)
		DecisionServiceClient:PlayChoiceCutscenes(Choice :: CFG_TYPES.Choice)
		RPS.Remotes.DecisionService.ChoiceMade:FireServer(Choice, plaintiffsData)
		table.clear(plaintiffsData)
	end)
	
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if not Prompt:HasTag('DecisionPrompt') then
			return
		end
		
		if Prompt:GetAttribute('Player') ~= plr.Name then
			return
		end
		
		local config = DCS_CONFIGS.Decisions[Prompt:GetAttribute('Decision')]
		if not config then
			return
		end
		
		local choiceConfig = config.Choices[Prompt:GetAttribute('Choice')]
		if not choiceConfig then
			return
		end
		
		local outcomeConfig = choiceConfig.Outcome and choiceConfig.Outcome[Prompt:GetAttribute('Outcome')]
		if not outcomeConfig then
			return
		end
		
		local spawnConfig = outcomeConfig.Spawn and outcomeConfig.Spawn[Prompt:GetAttribute('Spawn')]
		if not spawnConfig then
			return
		end
		
		if not spawnConfig.Prompt then
			return
		end
		
		Prompt.Enabled = false
		
		local root = (Prompt.Parent :: Attachment).Parent :: BasePart
		local focusCF = root.CFrame * CFrame.new(0, 5.5, -10) * CFrame.Angles(0, math.rad(180), 0)
		--CAM_UTILS.SetCameraToCFrame(focusCF, 50)
		--CAM_UTILS.TweenFOV(45, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1, true))
		
		local char = root.Parent :: Model
		local mumble = AUD_UTILS.AddMumble(char, char:GetAttribute('Gender'))
		
		for _, dialogue in spawnConfig.Prompt.Dialogue do
			local subject: Model
			if typeof(dialogue.Subject) == 'string' then
				subject = CHR_UTILS.Create(dialogue.Subject, dialogue.Gender, dialogue.WithoutHair)
			elseif typeof(dialogue.Subject) == 'Instance' and dialogue.Subject:IsA('Model') then
				subject = dialogue.Subject:Clone()
			end
			
			subject = subject or char:Clone()
			
			INT_UTILS.PlayDialogue(char, subject or char:Clone(), mumble, dialogue.Animation, dialogue.CFrame)
			task.wait(2.25)
		end

		if spawnConfig.Prompt.Gift then
			local giftModel = (Prompt:FindFirstChild('Gift') :: ObjectValue).Value :: Model
			local top = giftModel:FindFirstChild('Top') :: Model
			local pivotCF = top:GetPivot()
			local offsetCF = giftModel:GetPivot() * CFrame.new(0,4,-7)
			focusCF = CFrame.lookAt(offsetCF.Position, pivotCF.Position)
			
			CAM_UTILS.SetCameraToCFrame(focusCF, 45)
			--CAM_UTILS.TweenFOV(35, TweenInfo.new(2, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1, true))
			
			PRP_UTILS.OpenGiftBox(giftModel)
		end

		RPS.Remotes.DecisionService.OutcomePlayed:FireServer()
		
		INT_UTILS.HideDialogueInstances(TweenInfo.new(1, Enum.EasingStyle.Cubic))
		
		CAM_UTILS.ResetCamera(70)
	end)
	
	task.spawn(function()
		while not plot do
			task.wait()

			for _, plotModel in WKS.Plots:GetChildren() :: {Model} do
				if plotModel:GetAttribute('Player') == plr.Name then
					plot = plotModel
					break
				end
			end
		end

		while not court do
			task.wait()

			local structures = plot:FindFirstChild('Structures') :: Folder?
			if structures then
				local models = structures:FindFirstChild('Models') :: Folder?
				if models then
					court = models:FindFirstChild('Court') :: Model
				end
			end
		end
		
		while not seat do
			task.wait()
			
			seat = court:FindFirstChild('ThroneSeat') :: Seat
		end
		
		DecisionServiceClient:PlayDecision()
		
		seat:GetPropertyChangedSignal('Occupant'):Connect(function()
			DecisionServiceClient:PlayDecision()
		end)
		
		DAT_Client:getChangedSignal({'Decisions', 'Current', 'Name'}):Connect(function()
			DecisionServiceClient:PlayDecision()
		end)
		
		while not rightGuard or not leftGuard do
			task.wait()
			
			local guards = court:FindFirstChild('Guards') :: Folder
			local rGuard = guards:FindFirstChild('RightGuard')
			local lGuard = guards:FindFirstChild('LeftGuard')

			if rGuard then
				rightGuard = rGuard:FindFirstChildWhichIsA('Animator', true) :: Animator
			end
			
			if lGuard then
				leftGuard = lGuard:FindFirstChildWhichIsA('Animator', true) :: Animator
			end
		end
		
		ANM_UTILS.PlayAnimation(leftGuard, RPS.Animations.Weapons.LeftSpearHold)
		ANM_UTILS.PlayAnimation(rightGuard, RPS.Animations.Weapons.RightSpearHold)
	end)
end

-- play decision cutscenes
function DecisionServiceClient:PlayChoiceCutscenes(Choice: CFG_TYPES.Choice)
	local decision = DAT_Client:get({'Decisions', 'Current', 'Name'})
	local config = DCS_CONFIGS.Decisions[decision]

	local cutscenes = config.Choices[Choice :: CFG_TYPES.Choice].Cutscene
	local npcs: {Model} = {}

	if cutscenes then
		for _, cutscene in cutscenes do
			local dur = INT_UTILS.PlayBlackScreen(1.5)
			task.wait(dur)
			
			local startTime = os.clock()
			
			if cutscene.Music then
				AUD_UTILS.PlayMusic(cutscene.Music)
			end
			
			if cutscene.WipePreviousCutscene then
				for _, npc in npcs do
					npc:Destroy()
				end
			end

			local folder = (court:FindFirstChild('Cutscenes') :: Folder):FindFirstChild(cutscene.Folder) :: Folder

			local start = folder:FindFirstChild('Start') :: BasePart
			local move = folder:FindFirstChild('End') :: BasePart?
			local pivot = folder:FindFirstChild('Pivot') :: BasePart?
			local target = folder:FindFirstChild('Target') :: BasePart?
			local pivotsF = folder:FindFirstChild('Pivots') :: Folder?

			local tween: Tween?

			if move then
				tween = CAM_UTILS.PlayCutscene(start.CFrame, move.CFrame, cutscene.Info, cutscene.FOV and cutscene.FOV.Start, cutscene.FOV and cutscene.FOV.End)
			else
				CAM_UTILS.SetCameraToCFrame(start.CFrame, cutscene.FOV and cutscene.FOV.Start)
			end

			if cutscene.Wipe then
				for _, num in cutscene.Wipe do
					if plaintiffs[num] then
						plaintiffs[num]:Destroy()
					end
				end
			end

			if cutscene.Spawn then
				for _, spawnConfig in cutscene.Spawn do
					for i = 1, spawnConfig.Amount do
						local char: Model, animator: Animator
						if typeof(spawnConfig.Subject) == 'number' then
							char = plaintiffs[spawnConfig.Subject]
							animator = char:FindFirstChildWhichIsA('Animator', true) :: Animator
						else
							char, animator = CHR_UTILS.Create(spawnConfig.Subject, nil, spawnConfig.WithoutHair)
						end

						if spawnConfig.Animation then
							ANM_UTILS.PlayAnimation(animator, ANM_UTILS.GetAnimationFromPath(spawnConfig.Animation))
						end

						if pivotsF and spawnConfig.Pivot then
							char:PivotTo((pivotsF:FindFirstChild(spawnConfig.Pivot) :: BasePart).CFrame)
						elseif pivot then
							if spawnConfig.Offset == 'Consistent' then
								char:PivotTo(pivot.CFrame)
							elseif spawnConfig.Offset == 'Random' then
								char:PivotTo(pivot.CFrame * CFrame.new(math.random(-3,3), 0, math.random(-3,3)))
							end
						end

						char.Parent = WKS.Temp

						if target then
							local human = char:FindFirstChildOfClass('Humanoid') :: Humanoid
							human:MoveTo(target.Position)
							human.WalkSpeed = spawnConfig.WalkSpeed or human.WalkSpeed

							--if not table.find(plaintiffs, char) then
								human.MoveToFinished:Once(function()
									char:Destroy()
								end)
							--end
						end

						if not table.find(plaintiffs, char) and not table.find(npcs, char) then
							table.insert(npcs, char)
						end

						task.wait(spawnConfig.Interval)
					end
				end
			end

			if tween and tween.PlaybackState ~= Enum.PlaybackState.Completed then
				tween.Completed:Wait()
			else
				task.wait(cutscene.Info.Time - (os.clock() - startTime))
			end
		end
	end

	task.wait(1)

	local dur = INT_UTILS.PlayBlackScreen(1.5)
	task.wait(dur)
	CAM_UTILS.ResetCamera(70)

	for _, npc in npcs do
		npc:Destroy()
	end
	
	for _, plaintiff in plaintiffs do
		plaintiff:Destroy()
	end
	
	table.clear(plaintiffs)
	
	AUD_UTILS.PlayMusic(SDS.Ambience.Court)
end

-- play current decision
function DecisionServiceClient:PlayDecision()
	local char = plr.Character
	local human = char and char:FindFirstChild('Humanoid') :: Humanoid

	if seat.Occupant ~= human then
		return
	end
	
	local decision = DAT_Client:get({'Decisions', 'Current', 'Name'})
	
	if not decision or playingDecision then
		return
	end
	
	playingDecision = true
	
	local cutscenes = court:FindFirstChild('Cutscenes') :: typeof(RPS.Assets.Models.Courts.Court.Cutscenes)
	
	local start: BasePart
	
	while not start do
		task.wait()
		
		start = cutscenes.Waiting:FindFirstChild('Start')
	end
	
	
	CAM_UTILS.SetCameraToCFrame(start.CFrame)
	CAM_UTILS.ResetCamera(70)
	--CAM_UTILS.SetCameraToCFrame(start.CFrame, 60)
	--CAM_UTILS.TweenFOV(50, TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))
	AUD_UTILS.PlayMusic(SDS.Ambience.Court)
	
	state = 'Waiting'
	
	task.spawn(function()
		while state == 'Waiting' do
			task.wait(math.random(200,500)/100)
			
			local duration = INT_UTILS.Blink()
			task.wait(duration)
			
			if state == 'Active' then
				local dialogues = DecisionServiceClient:AddPlaintiffs()
				
				task.delay(4, function()
					DecisionServiceClient:PlayDialogue(dialogues)
				end)
				
				break
			end
		end
	end)
	
	task.wait(3)
	
	if state == 'Waiting' then
		state = 'Active'
	end
end

-- play dialogue
function DecisionServiceClient:PlayDialogue(Dialogues: DialogueData)
	if state ~= 'Active' then
		return
	end
	
	local decision = DAT_Client:get({'Decisions', 'Current', 'Name'})
	local config = DCS_CONFIGS.Decisions[decision]

	local folder: Folder = ((court:FindFirstChild('Cutscenes') :: Folder):FindFirstChild('Plaintiff') :: Folder):FindFirstChild(tostring(#config.Plaintiffs)) :: Folder
	
	local current: BasePart
	
	for _, dialogue in Dialogues do
		local focus = folder:FindFirstChild('Plaintiff'..dialogue.PlaintiffNo) :: BasePart
		
		local human = dialogue.Subject:FindFirstChildOfClass('Humanoid') :: Humanoid
		local focusCF = focus.CFrame * CFrame.new(0, -2 + human.HipHeight, 0)
		
		local focusTween: Tween?
		
		if current ~= focus then
			local cam = CAM_UTILS.GetCamera()
			focusTween = CAM_UTILS.PlayCutscene(cam.CFrame, focusCF, TweenInfo.new(1, Enum.EasingStyle.Cubic), nil, 70)

			task.spawn(function()
				(focusTween :: Tween).Completed:Wait()
				CAM_UTILS.PlayCutscene(focusCF, focusCF * CFrame.new(0,1.5,0), TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), 70, 60)
			end)
		end
		
		current = focus
		
		local att, gui = INT_UTILS.PlayDialogue(dialogue.Subject, dialogue.Object, dialogue.Mumble, dialogue.DialogueConfig.Animation, dialogue.DialogueConfig.CFrame)
		
		plaintiffs[dialogue.PlaintiffNo] = dialogue.Subject
		
		task.wait(2.25)
	end
	
	INT_UTILS.HideDialogueInstances(TweenInfo.new(1, Enum.EasingStyle.Cubic))
	
	local subject: Model
	
	for _, dialogue in Dialogues do
		if dialogue.PlaintiffNo == config.DecisionPlaintiff then
			subject = dialogue.Subject
		end
	end
	
	local human = subject:FindFirstChildOfClass('Humanoid') :: Humanoid
	
	local focus = folder:FindFirstChild('Plaintiff'..config.DecisionPlaintiff) :: BasePart
	local focusCF = focus.CFrame --* CFrame.new(0, -2 + human.HipHeight, 0)
	
	local cam = CAM_UTILS.GetCamera()
	local camTween = CAM_UTILS.PlayCutscene(cam.CFrame, focusCF, TweenInfo.new(1, Enum.EasingStyle.Sine), nil, 70)
	
	camTween.Completed:Wait()
	
	INT_UTILS.PlayDecision(subject:FindFirstChild('HumanoidRootPart') :: BasePart, config, plaintiffs)
end

-- add plaintiffs
function DecisionServiceClient:AddPlaintiffs(): DialogueData
	local decision = DAT_Client:get({'Decisions', 'Current', 'Name'})
	
	local config = DCS_CONFIGS.Decisions[decision]
	
	local num = #config.Plaintiffs
	local pivotsF = ((court:FindFirstChild('Pivots') :: Folder):FindFirstChild('Plaintiffs') :: Folder)
	local numF = pivotsF:FindFirstChild(tostring(num)) :: Folder
	
	local dialogues: DialogueData = {}
	local mumbles: {[number]: Sound} = {}

	for i = 1, num do
		local plaintiffData = config.Plaintiffs[i]
		
		local cat = plaintiffData.Category
		local char: Model, animator: Animator
		local mumble: Sound
		
		if typeof(cat) == 'Instance' and cat:IsA('Model') then
			char = cat:Clone()
			animator = char:FindFirstChildWhichIsA('Animator', true) :: Animator
		else
			char, animator = CHR_UTILS.Create(cat, plaintiffData.Gender, plaintiffData.WithoutHair)
		end

		local configMumble = plaintiffData.Mumble

		if configMumble then
			mumble = configMumble:Clone()
			mumble.Parent = char:FindFirstChild('Head') or char:FindFirstChildWhichIsA('BasePart') :: BasePart
		end

		mumble = mumble or AUD_UTILS.AddMumble(char, char.Name)

		local pivot = numF:FindFirstChild('Plaintiff'..i) :: BasePart

		char:PivotTo(pivot.CFrame)
		char.Parent = WKS.Temp
		
		task.delay(1, function()
			local kneelAnim = ANM_UTILS.PlayAnimation(animator, RPS.Animations.Character.Kneel, .6)
			task.wait(1.6)
			kneelAnim:Stop(.6)

			local path = plaintiffData.Animation
			local track: AnimationTrack?

			if path then
				track = ANM_UTILS.PlayAnimation(animator, ANM_UTILS.GetAnimationFromPath(path), .6)
			end
		end)
		
		plaintiffs[i] = char
		plaintiffsData[i] = CHR_UTILS.ToData(char)
		mumbles[i] = mumble
	end
	
	for i = 1, num do
		local plaintiffData = config.Plaintiffs[i]
		
		if plaintiffData.Dialogue then
			for _, config in plaintiffData.Dialogue do
				local object = config.Subject
				local clone: Model
				
				if typeof(object) == 'Instance' and object:IsA('Model') then
					clone = object:Clone()
				elseif typeof(object) == 'string' then
					clone = CHR_UTILS.Create(object, nil, config.WithoutHair)
				elseif typeof(object) == 'number' then
					clone = plaintiffs[object]:Clone()
				end
				
				dialogues[config.Order] = {
					PlaintiffNo = i,
					Subject = plaintiffs[i],
					Object = clone,
					DialogueConfig = config,
					Mumble = mumbles[i]
				}
			end
		end
	end
	
	return dialogues
end

return DecisionServiceClient
