--!strict
local InvasionServiceClient = {}
	
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService("Workspace")
local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local CTP = game:GetService('ContentProvider')
local SDS = game:GetService('SoundService')
local RPF = game:GetService('ReplicatedFirst')
local PPS = game:GetService('ProximityPromptService')
local PLS = game:GetService('Players')
local TWS = game:GetService('TweenService')

local plr = PLS.LocalPlayer :: Player

local CAM_UTILS = require(RPS.Modules.Utils.CameraUtils)
local PRP_UTILS = require(RPS.Modules.Utils.PropUtils)
local LGT_UTILS = require(RPS.Modules.Utils.LightUtils)
local ANM_UTILS = require(RPS.Modules.Utils.AnimationUtils)
local AUD_UTILS = require(RPS.Modules.Utils.AudioUtils)
local CHR_UTILS = require(RPS.Modules.Utils.CharacterUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local EFX_UTILS = require(RPS.Modules.Utils.EffectsUtils)
local DAT_TYPES = require(RPS.Modules.Types.DataTypes)
local INV_CONFIGS = require(RPS.Modules.Configs.InvasionConfigs)
local NPC_CSignals = require(RPS.Modules.Services.NPCService.NPCClientSignals)
local INV_CSignals =require(script.Parent.InvasionClientSignals)

local INV_CONTAINER = require(script.Parent.InvasionContainer)
local NPC_CONTAINER = require(RPS.Modules.Services.NPCService.NPCContainer)

-- update health bar
local function updateHealth(npc: DAT_TYPES.ActiveTrooperData)
	local bar = npc.HealthBar;

	(bar.Parent :: Frame).Visible = npc.Health > 0;
	((bar.Parent :: Frame).Parent :: BillboardGui).Enabled = npc.Health > 0
	bar.Size = UDim2.new(math.max(npc.Health / npc.MaxHealth, 0), 0, 1, 0)
end

-- play damage ui effect
local function damageIndicator(npc: DAT_TYPES.ActiveTrooperData, Damage: number)
	local head = npc.Model:FindFirstChild('Head') :: BasePart
	
	local gui = script.Damage:Clone()
	gui.Amount.Text = tostring(math.floor(Damage))
	gui.Parent = head
	
	local info = TweenInfo.new(1, Enum.EasingStyle.Cubic)
	local tween = TWS:Create(gui, info, {StudsOffset = Vector3.new(math.random(-150, 150)/100, math.random(750, 850)/100, 0)})
	
	tween:Play()
	tween.Completed:Once(function()
		info = TweenInfo.new(.3, Enum.EasingStyle.Sine)
		tween = INT_UTILS.TweenGuiObject(gui.Amount, info, {TextTransparency = 1})
		TWS:Create(gui.Amount.UIStroke, info, {Transparency = 1}):Play()
		
		tween.Completed:Wait()
		gui:Destroy()
	end)
end

-- update troopers movment
local function updateMovement(TroopersData: {[string | number]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}})
	for troopIndex, trooperData in TroopersData do
		local trooper = trooperData.Data
		
		if trooper.Health <= 0 then
			continue
		end

		if not trooper.Target then
			trooper.Humanoid:Move(Vector3.zero)
			continue
		end
		
		if trooper.Target then
			local config = INV_CONFIGS.Units[trooper.ConfigKey][trooper.Level]
			local diff = trooper.Target.RootPart.Position - trooper.RootPart.Position

			if diff.Magnitude > config.Range then
				trooper.Humanoid:Move(diff.Unit)
			else
				trooper.Humanoid:Move(Vector3.zero)
			end
		end
	end
end

-- initialize cutscene service client-side
function InvasionServiceClient:Init()
	local defenderAnims = RPS.Animations.Character.Stances:GetChildren() :: {Animation}
	local invaderAnims = RPS.Animations.Character.Taunts:GetChildren() :: {Animation}
	
	NPC_CSignals.TroopStationed:Connect(function(Player, NPC, Index)
		if INV_CONTAINER[Player].Battling then
			return
		end
		
		local invasion = INV_CONTAINER[Player]
		local configKey = NPC.Model:GetAttribute('Type') or NPC.Model.Name
		local pivot: CFrame
		
		if configKey == 'Guard' then
			local guardData = invasion.Guards[Index :: number]
			pivot = guardData.Pivot
		else
			local knightData = invasion.Knights[Index :: string]
			pivot = knightData.Pivot
		end
		
		local pos = NPC.RootPart.Position
		local trg = pivot.Position
		local diff = Vector3.new(trg.X, 0, trg.Z) - Vector3.new(pos.X, 0, pos.Z)
		
		NPC.Track = ANM_UTILS.PlayAnimation(NPC.Animator, NPC.MoveAnimation)

		while diff.Magnitude > 1 do
			if INV_CONTAINER[Player].Battling then
				return
			end
			
			NPC.Humanoid:Move(diff.Unit)
			pos = NPC.RootPart.Position
			diff = Vector3.new(trg.X, 0, trg.Z) - Vector3.new(pos.X, 0, pos.Z)
			task.wait(0.005)
		end

		NPC.Humanoid:Move(Vector3.zero)
		NPC.Model:PivotTo(pivot)
		NPC.Track = ANM_UTILS.PlayAnimation(NPC.Animator, defenderAnims[math.random(1, #defenderAnims)])
		
		local animationsF = RPS.Animations.Combat:FindFirstChild(configKey) :: Folder?
		local statsTable = NPC.Stats :: {Gui: BillboardGui, HealthBar: Frame}

		local config = INV_CONFIGS.Units[configKey][NPC.Level :: number]
	end)
	
	RPS.Remotes.InvasionService.Station.OnClientEvent:Connect(function(Player: Player, Invasion: {Defenders: {Tag: string, Data: {DAT_TYPES.TroopData}}, Invaders: {Tag: string, Data: {DAT_TYPES.TroopData}}}, ConfigKey: string)
		local npcsList = NPC_CONTAINER[Player]
		
		local musicF = SDS.Invasion:FindFirstChild(ConfigKey) :: Folder
		local sound = musicF:FindFirstChild('Horn') :: Sound
		AUD_UTILS.PlayMusic(sound)
		
		local plot: typeof(WKS.Plots.Plot)
		
		while not plot do
			for _, model in WKS.Plots:GetChildren() :: {typeof(WKS.Plots.Plot)} do
				if model:GetAttribute('Player') == Player.Name then
					plot = model
					break
				end
			end
		end
		
		local container = {
			Battling = false,
			Invasion = ConfigKey,
			Knights = {},
			Guards = {},
			Invaders = {}
		}
		
		for _, data in Invasion.Defenders.Data do
			local animationsF: Folder? = RPS.Animations.Combat:FindFirstChild(data.ConfigKey) :: Folder?
			
			if data.ConfigKey == 'Guard' then
				local npcData = npcsList.Guards[data.Index :: number]
				local statsTable = npcData.Stats :: {Gui: BillboardGui, HealthBar: Frame}

				local config = INV_CONFIGS.Units[data.ConfigKey][data.Level]
				npcData.Humanoid.WalkSpeed = config.WalkSpeed
				
				container.Guards[data.Index :: number] = {
					Pivot = data.RelCFrame :: CFrame,

					Data = {
						Index = data.Index,
						ConfigKey = data.ConfigKey,
						Level = data.Level,
						Model = npcData.Model,
						Track = npcData.Track,

						RootPart = npcData.RootPart,
						Humanoid = npcData.Humanoid,
						Animator = npcData.Animator,

						State = data.State,
						LastState = data.LastState,
						Health = data.Health,
						MaxHealth = data.Health,

						Stats = statsTable.Gui,
						HealthBar = statsTable.HealthBar,

						Animations = {
							Idle = animationsF and animationsF:FindFirstChild('Idle') ::Animation? or RPS.Animations.Character.Idle,
							Run = animationsF and animationsF:FindFirstChild('Run') ::Animation? or RPS.Animations.Character.Run,
							Attack = animationsF and animationsF:FindFirstChild('Attack') ::Animation? or RPS.Animations.Combat.Guard.Attack,
						}
					}
				}
			else
				local npcData = npcsList.Knights[data.Index :: string]
				local statsTable = npcData.Stats :: {Gui: BillboardGui, HealthBar: Frame}

				local config = INV_CONFIGS.Units[data.ConfigKey][data.Level]
				npcData.Humanoid.WalkSpeed = config.WalkSpeed
				
				container.Knights[data.Index :: string] = {
					Pivot = data.RelCFrame :: CFrame,

					Data = {
						Index = data.Index,
						ConfigKey = data.ConfigKey,
						Level = data.Level,
						Model = npcData.Model,
						Track = npcData.Track,

						RootPart = npcData.RootPart,
						Humanoid = npcData.Humanoid,
						Animator = npcData.Animator,

						State = data.State,
						LastState = data.LastState,
						Health = data.Health,
						MaxHealth = data.Health,

						Stats = statsTable.Gui,
						HealthBar = statsTable.HealthBar,

						Animations = {
							Idle = animationsF and animationsF:FindFirstChild('Idle') ::Animation? or RPS.Animations.Character.Idle,
							Run = animationsF and animationsF:FindFirstChild('Run') ::Animation? or RPS.Animations.Character.Run,
							Attack = animationsF and animationsF:FindFirstChild('Attack') ::Animation? or RPS.Animations.Combat.Guard.Attack,
						}
					}
				}
			end
		end
		
		for _, data in Invasion.Invaders.Data do
			container.Invaders[data.Index :: number] = {
				Pivot = data.RelCFrame :: CFrame,
				Data = InvasionServiceClient:CreateTrooperData(data, invaderAnims[math.random(1, #invaderAnims)], plot.NPCs.Invasion.Invaders)
			}
		end
		
		INV_CONTAINER[Player] = container
		
		sound.Ended:Wait()
		AUD_UTILS.PlayMusic(SDS.Invasion.Arms)

		--[[
		local ang = CFrame.Angles(math.rad(35), math.rad(180), 0)
		local xOffset = math.min(#defenderModels / 2, 6) * 5
		local startCF = spawnPivot * CFrame.new(xOffset, 15, -15) * ang
		local endCF = spawnPivot * CFrame.new(-xOffset, 15, -15) * ang

		local tween = CAM_UTILS.PlayCutscene(startCF, endCF, TweenInfo.new(6, Enum.EasingStyle.Linear), 35)
		tween.Completed:Wait()
		
		task.wait(1)
		
		spawnPivot = invaders.Spawn1.Value
		xOffset = math.min(#invaderModels / 2, 6) * 5
		startCF = spawnPivot * CFrame.new(xOffset, 15, -15) * ang
		endCF = spawnPivot * CFrame.new(-xOffset, 15, -15) * ang

		tween = CAM_UTILS.PlayCutscene(startCF, endCF, TweenInfo.new(6, Enum.EasingStyle.Linear), 35)
		tween.Completed:Wait()
		]]
	end)
	
	RPS.Remotes.InvasionService.Battle.OnClientEvent:Connect(function(Player: Player)
		local invasion = INV_CONTAINER[Player]
		
		if not invasion then
			return
		end
		
		invasion.Battling = true
		
		CAM_UTILS.ResetCamera(70)
		local musicF = SDS.Invasion:FindFirstChild(invasion.Invasion) :: Folder
		AUD_UTILS.PlayMusic(musicF:FindFirstChild('Music') :: Sound)
		
		for _, npc in NPC_CONTAINER[Player].Guards do
			npc.Position = NPC_CONTAINER[Player].SignificantPositions.GateEntrance
		end
		for _, npc in NPC_CONTAINER[Player].Knights do
			npc.Position = NPC_CONTAINER[Player].SignificantPositions.GateEntrance
		end
		
		for _, trooperData in invasion.Knights :: {[string]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}} do
			local data = trooperData.Data
			data.Humanoid.WalkSpeed = INV_CONFIGS.Units[data.ConfigKey][data.Level].WalkSpeed
			trooperData.Data.Model:PivotTo(trooperData.Pivot)
		end
		for _, trooperData in invasion.Guards :: {[number]: {Pivot: CFrame, Data: DAT_TYPES.ActiveTrooperData}} do
			local data = trooperData.Data
			data.Humanoid.WalkSpeed = INV_CONFIGS.Units[data.ConfigKey][data.Level].WalkSpeed
			trooperData.Data.Model:PivotTo(trooperData.Pivot)
		end

		while invasion.Battling do
			updateMovement(invasion.Knights)
			updateMovement(invasion.Guards)
			updateMovement(invasion.Invaders)
			task.wait(.1)
		end
	end)
	
	RPS.Remotes.InvasionService.Aftermath.OnClientEvent:Connect(function(Player: Player, Outcome: string)
		local invasion = INV_CONTAINER[Player]

		if not invasion then
			return
		end

		invasion.Battling = false

		local celebrations = {
			RPS.Animations.Character.Flex,
			RPS.Animations.Character.Celebrate,
			RPS.Animations.Character.Dance
		}

		local alive = {} :: {DAT_TYPES.ActiveTrooperData}
		local troopsData = {} :: {DAT_TYPES.ActiveTrooperData}
		
		for _, trooperData in invasion.Knights :: {[string]: {Data: DAT_TYPES.ActiveTrooperData}} do
			local data = trooperData.Data
			table.insert(troopsData, data)
		end

		for _, trooperData in invasion.Guards :: {[number]: {Data: DAT_TYPES.ActiveTrooperData}} do
			local data = trooperData.Data
			table.insert(troopsData, data)
		end
		
		if Outcome == 'Victory' then
			AUD_UTILS.PlayMusic(SDS.Invasion.Victory)
			
			local i = 1
			for _, trooperData in invasion.Knights :: {[string]: {Data: DAT_TYPES.ActiveTrooperData}} do
				local data = trooperData.Data

				if data.Health <= 0 then
					continue
				end
				
				data.Humanoid:Move(Vector3.zero)
				data.Track = ANM_UTILS.PlayAnimation(data.Animator, celebrations[i])
				i += 1

				if not celebrations[i] then
					i = 1
				end
				
				table.insert(alive, data)
			end

			for _, trooperData in invasion.Guards :: {[number]: {Data: DAT_TYPES.ActiveTrooperData}} do
				local data = trooperData.Data

				if data.Health <= 0 then
					continue
				end

				data.Humanoid:Move(Vector3.zero)
				data.Track = ANM_UTILS.PlayAnimation(data.Animator, celebrations[i])
				i += 1

				if not celebrations[i] then
					i = 1
				end

				table.insert(alive, data)
			end
		elseif Outcome == 'Defeat' then
			AUD_UTILS.PlayMusic(SDS.Invasion.Defeat)
			
			local i = 1
			for _, trooperData in invasion.Invaders :: {[number]: {Data: DAT_TYPES.ActiveTrooperData}} do
				local data = trooperData.Data
				table.insert(troopsData, data)

				if data.Health <= 0 then
					continue
				end

				data.Humanoid:Move(Vector3.zero)
				data.Track = ANM_UTILS.PlayAnimation(data.Animator, celebrations[i])
				i += 1

				if not celebrations[i] then
					i = 1
				end
				
				table.insert(alive, data)
			end
		end
		
		local start = os.clock()
		
		while true do
			if os.clock() - start > 20 then
				break
			end
			
			task.wait(math.random(80,160)/100)

			local trooper = alive[math.random(1, #alive)]
			local pos = trooper.RootPart.Position

			EFX_UTILS.PlaySoundAtRandom(SDS.Combat.Celebrate:FindFirstChild( trooper.Model:GetAttribute('Gender')) :: Folder, trooper.RootPart.Position)
		end
		
		for _, data in troopsData do
			(data.HealthBar.Parent :: Frame).Visible = false
			data.Stats.Enabled = true
		end
		
		AUD_UTILS.PlayMusic(SDS.Ambience.Ambient)
		INV_CSignals.Aftermath:Fire(Player, Outcome, troopsData)
		
		for _, trooperData in invasion.Invaders :: {[number]: {Data: DAT_TYPES.ActiveTrooperData}} do
			local data = trooperData.Data
			data.Model:Destroy()
		end
		
		INV_CONTAINER[Player] = nil
	end)
	
	RPS.Remotes.InvasionService.UpdateTarget.OnClientEvent:Connect(function(Player: Player, Index: string | number, TargetIndex: (string | number)?, Group: string, TargetGroup: string?)
		local invasion = INV_CONTAINER[Player]
		
		if not invasion then
			return
		end

		local group = invasion[Group] :: {[string | number]: {Data: DAT_TYPES.ActiveTrooperData}}
		local targetGroup = TargetGroup and invasion[TargetGroup] :: {[string | number]: {Data: DAT_TYPES.ActiveTrooperData}}

		if not group then
			warn('No group to update')
			return
		end
		
		local trooper = group[Index].Data
		local oldTarget = trooper.Target
		local newTarget = TargetIndex and targetGroup and targetGroup[TargetIndex].Data

		if oldTarget == newTarget then
			return
		end

		trooper.Target = newTarget
	end)
	
	RPS.Remotes.InvasionService.UpdateState.OnClientEvent:Connect(function(Player: Player, Index: number, NewState: string, Group: string)
		local invasion = INV_CONTAINER[Player]
		
		if not invasion then
			return
		end
		
		local group = invasion[Group] :: {[string | number]: {Data: DAT_TYPES.ActiveTrooperData}}
		
		if not group then
			warn('No group to update')
			return
		end
		
		local trooper = group[Index].Data
		local oldState = trooper.State
		
		if oldState == NewState then
			return
		end
		
		if NewState == 'Attacking' then
			local soundsF: Folder
			local target = trooper.Target :: DAT_TYPES.ActiveTrooperData
			
			if Group == 'Invaders' then
				soundsF = SDS.Combat.EnemyAttacks
			else
				soundsF = SDS.Combat.SwordHits
			end
			
			EFX_UTILS.HighlightInstance(target.Model, Color3.new(1,0,0), .4)
			EFX_UTILS.PlaySoundAtRandom(soundsF, target.RootPart.Position)
			ANM_UTILS.PlaySecondaryAnimation(trooper.Animator, trooper.Animations.Attack)
		elseif NewState == 'Idle' then
			trooper.Track = ANM_UTILS.PlayAnimation(trooper.Animator, trooper.Animations.Idle)
		elseif NewState == 'Moving' then
			trooper.Track = ANM_UTILS.PlayAnimation(trooper.Animator, trooper.Animations.Run)
		end
		
		trooper.State = NewState
	end)
	
	RPS.Remotes.InvasionService.UpdateHealth.OnClientEvent:Connect(function(Player: Player, Index: number, NewHealth: number, Group: string)
		local invasion = INV_CONTAINER[Player]

		if not invasion then
			return
		end

		local group = invasion[Group] :: {[string | number]: {Data: DAT_TYPES.ActiveTrooperData}}

		if not group then
			warn('No group to update')
			return
		end

		local trooper = group[Index].Data
		
		local oldHealth = trooper.Health
		trooper.Health = NewHealth
		
		local diff = oldHealth - NewHealth
		
		updateHealth(trooper)
		damageIndicator(trooper, math.floor(diff))

		if oldHealth <= 0 then
			return
		end
		
		local trgModel = trooper.Model

		if trooper.Health <= 0 then
			if Group == 'Invaders' then
				local reward = INV_CONFIGS.Units[trooper.ConfigKey][trooper.Level].Reward
				
				if reward and reward.Gold then
					INT_UTILS.GoldBillboardGuiPopup(trgModel, reward.Gold)
					EFX_UTILS.PlaySound(SDS.UI.Gold, trgModel:GetPivot().Position)
				end
			end
			
			EFX_UTILS.PlaySoundAtRandom(SDS.Combat.Deaths:FindFirstChild( trooper.Model:GetAttribute('Gender')) :: Folder, trooper.RootPart.Position)

			for _, track in trooper.Animator:GetPlayingAnimationTracks() do
				track:Stop()
			end

			for _, desc in trgModel:GetDescendants() do
				if desc:IsA('AnimationConstraint') then
					desc.Enabled = false
				end
			end

			for _, trooperData in invasion.Guards do
				local data = trooperData.Data :: DAT_TYPES.ActiveTrooperData

				if data.Target and data.Target.Model == trgModel then
					data.Target = nil
				end
			end
			
			for _, trooperData in invasion.Knights do
				local data = trooperData.Data :: DAT_TYPES.ActiveTrooperData
				
				if data.Target and data.Target.Model == trgModel then
					data.Target = nil
				end
			end
			
			for _, trooperData in invasion.Invaders do
				local data = trooperData.Data :: DAT_TYPES.ActiveTrooperData

				if data.Target and data.Target.Model == trgModel then
					data.Target = nil
				end
			end

			for _, child in trgModel:GetChildren() do
				if child:IsA('BasePart') then
					child.CanCollide = true
				end
			end
		end
	end)
end

-- create trooper data
function InvasionServiceClient:CreateTrooperData(Data: DAT_TYPES.TroopData,  StartingAnimation: Animation, Parent: Folder): DAT_TYPES.ActiveTrooperData
	local trooperConfig = INV_CONFIGS.Units[Data.ConfigKey][Data.Level]

	local model = trooperConfig.Model
	local troop: Model, animator: Animator
	local animationsF: Folder? = RPS.Animations.Combat:FindFirstChild(Data.ConfigKey) :: Folder?
	
	if typeof(model) == 'string' then
		troop, animator = CHR_UTILS.Create(model, nil, nil, trooperConfig.Scale)
	else
		troop = model:Clone()
		animator = troop:FindFirstChildWhichIsA('Animator', true) :: Animator
	end
	
	troop:PivotTo(Data.RelCFrame :: CFrame)
	troop.Parent = Parent

	local statsGui, bar = INT_UTILS.AddStats(troop, Data.Level, trooperConfig.Name)
	local human = animator.Parent :: Humanoid

	human.WalkSpeed = trooperConfig.WalkSpeed
	ANM_UTILS.PlayAnimation(animator, StartingAnimation)
	
	return {
		Index = Data.Index,
		ConfigKey = Data.ConfigKey,
		Level = Data.Level,
		Model = troop,
		
		RootPart = troop:FindFirstChild('HumanoidRootPart') :: BasePart,
		Humanoid = human,
		Animator = animator,
		
		State = Data.State,
		LastState = Data.LastState,
		Health = Data.Health,
		MaxHealth = Data.Health,
		
		Stats = statsGui,
		HealthBar = bar,
		
		Animations = {
			Idle = animationsF and animationsF:FindFirstChild('Idle') ::Animation? or RPS.Animations.Character.Idle,
			Run = animationsF and animationsF:FindFirstChild('Run') ::Animation? or RPS.Animations.Character.Run,
			Attack = animationsF and animationsF:FindFirstChild('Attack') ::Animation? or RPS.Animations.Combat.Guard.Attack,
		}
	}
end


return InvasionServiceClient
