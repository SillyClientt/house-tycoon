--!strict
local ResidentServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local PFS = game:GetService('PathfindingService')
local TWS = game:GetService('TweenService')

local HSE_SSignals = require(SSG.Modules.Services.HouseService.HouseServerSignals)
local RES_CONFIGS = require(RPS.Modules.Configs.ResidentConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)

local random = Random.new()
local tokens: {[Instance]: number} = {}
local claimed: {[Instance]: {[Instance]: boolean}} = {}

local function pick<T>(List: {T}): T
	return List[random:NextInteger(1, #List)]
end

local function alive(Lot: Instance, Token: number, Rig: Model): boolean
	return tokens[Lot] == Token and Rig.Parent ~= nil
end

local function getFolder(Lot: Instance): Folder
	local folder = Lot:FindFirstChild('Residents') :: Folder?

	if not folder then
		local new = Instance.new('Folder')
		new.Name = 'Residents'
		new.Parent = Lot
		folder = new
	end

	return folder :: Folder
end

local function getFloorPoint(Lot: Instance): Vector3?
	local floors = BLD_UTILS.GetFolder(Lot, 'Floors'):GetChildren()

	if #floors == 0 then
		return nil
	end

	local x, z = GRD_UTILS.ParseCellKey(pick(floors).Name)

	return GRD_UTILS.GetCellCFrame(Lot, x :: number, z, BLD_CONFIGS.FloorThickness).Position
end

local function nearestFloor(Lot: Instance, Point: Vector3): Vector3?
	local best: Vector3? = nil
	local bestDistance = math.huge

	for _, floor in BLD_UTILS.GetFolder(Lot, 'Floors'):GetChildren() do
		if floor:IsA('BasePart') then
			local distance = (floor.Position - Point).Magnitude

			if distance < bestDistance then
				best = floor.Position
				bestDistance = distance
			end
		end
	end

	return best
end

local function makeLabel(Rig: Model, Name: string, Offset: number, Size: number): TextLabel
	local gui = Instance.new('BillboardGui')
	gui.Name = Name
	gui.Size = UDim2.fromOffset(Size * 9, Size)
	gui.StudsOffset = Vector3.new(0, Offset, 0)
	gui.MaxDistance = 45
	gui.LightInfluence = 0
	gui.Adornee = Rig:FindFirstChild('Head') :: BasePart
	gui.Parent = Rig

	local label = Instance.new('TextLabel')
	label.Name = 'Label'
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Text = ''
	label.Parent = gui

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 2.5
	stroke.Color = Color3.fromRGB(40, 30, 60)
	stroke.Parent = label

	return label
end

local function makeRig(Role: string, Style: {[string]: any}): Model?
	local description = Instance.new('HumanoidDescription')
	local skin = pick(STL_CONFIGS.SkinTones)
	local outfit = pick(Style.Outfits)
	local small = RES_CONFIGS.Small[Role] == true

	description.HeadColor = skin
	description.LeftArmColor = skin
	description.RightArmColor = skin
	description.TorsoColor = outfit
	description.LeftLegColor = Color3.fromRGB(50, 55, 75)
	description.RightLegColor = Color3.fromRGB(50, 55, 75)
	description.HeightScale = if small then 0.75 else 1
	description.WidthScale = if small then 0.85 else 1

	local success, rig = pcall(function()
		return PLS:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)

	if not success or not rig then
		warn('Resident rig failed: '..tostring(rig))
		return nil
	end

	local model = rig :: Model
	local humanoid = model:FindFirstChildOfClass('Humanoid') :: Humanoid

	model.Name = Role
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.WalkSpeed = if small then 10 else 8

	makeLabel(model, 'Role', 3.2, 24).Text = Role
	makeLabel(model, 'Bubble', 4.6, 30)

	return model
end

local function loadTracks(Rig: Model): {[string]: AnimationTrack}
	local humanoid = Rig:FindFirstChildOfClass('Humanoid') :: Humanoid
	local animator = humanoid:FindFirstChildOfClass('Animator') or Instance.new('Animator', humanoid)
	local tracks = {}

	for name, id in RES_CONFIGS.Animations do
		local animation = Instance.new('Animation')
		animation.AnimationId = id

		local success, track = pcall(function()
			return (animator :: Animator):LoadAnimation(animation)
		end)

		if success then
			tracks[name] = track
		end
	end

	return tracks
end

local function playOnly(Tracks: {[string]: AnimationTrack}, Name: string?)
	for trackName, track in Tracks do
		if trackName == Name then
			if not track.IsPlaying then
				track:Play(0.2)
			end
		elseif track.IsPlaying then
			track:Stop(0.2)
		end
	end
end

local function setBubble(Rig: Model, Text: string)
	local bubble = Rig:FindFirstChild('Bubble')
	local label = bubble and bubble:FindFirstChild('Label') :: TextLabel?

	if label then
		label.Text = Text
	end
end

local function walkTo(Lot: Instance, Token: number, Rig: Model, Target: Vector3, Tracks: {[string]: AnimationTrack})
	local humanoid = Rig:FindFirstChildOfClass('Humanoid') :: Humanoid
	local root = Rig.PrimaryPart :: BasePart
	local path = PFS:CreatePath({AgentRadius = 1.2, AgentHeight = 5, AgentCanJump = false})
	local success = pcall(function()
		path:ComputeAsync(root.Position, Target)
	end)

	playOnly(Tracks, 'Walk')

	if success and path.Status == Enum.PathStatus.Success then
		for _, waypoint in path:GetWaypoints() do
			if not alive(Lot, Token, Rig) then
				return
			end

			humanoid:MoveTo(waypoint.Position)

			local reached = false
			local connection = humanoid.MoveToFinished:Connect(function(Reached)
				reached = Reached
			end)
			local start = os.clock()

			while not reached and os.clock() - start < 3 and alive(Lot, Token, Rig) do
				task.wait(0.1)
			end

			connection:Disconnect()

			if not reached then
				break
			end
		end
	end

	if alive(Lot, Token, Rig) and (root.Position - Target).Magnitude > 4 then
		Rig:PivotTo(CFrame.new(Target + Vector3.new(0, 3, 0)) * root.CFrame.Rotation)
	end

	playOnly(Tracks, 'Idle')
end

local function chooseActivity(Lot: Instance): (Instance?, {[string]: any}?)
	local options = {}
	local taken = claimed[Lot] or {}

	for _, furniture in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
		local activity = RES_CONFIGS.Activities[furniture:GetAttribute('Id') :: any]

		if activity and not taken[furniture] then
			table.insert(options, furniture)
		end
	end

	if #options == 0 or random:NextNumber() < 0.15 then
		return nil, nil
	end

	local furniture = pick(options)

	return furniture, RES_CONFIGS.Activities[furniture:GetAttribute('Id') :: any]
end

local function doPose(Lot: Instance, Token: number, Rig: Model, Furniture: Instance, Activity: {[string]: any}, Tracks: {[string]: AnimationTrack}, Duration: number)
	local root = Rig.PrimaryPart :: BasePart
	local base = FRN_UTILS.GetBase(Furniture :: Model)

	root.Anchored = true

	if Activity.Pose == 'Sit' then
		Rig:PivotTo(base * CFrame.new(0, Activity.Height, 0))
		playOnly(Tracks, 'Sit')
		task.wait(Duration)
	elseif Activity.Pose == 'Lie' then
		Rig:PivotTo(base * CFrame.new(0, Activity.Height, 0) * CFrame.Angles(math.rad(90), 0, 0))
		playOnly(Tracks, nil)
		task.wait(Duration)
	elseif Activity.Pose == 'Bounce' then
		local low = base * CFrame.new(0, Activity.Height, 0)
		local high = low * CFrame.new(0, 5, 0)
		local start = os.clock()

		playOnly(Tracks, nil)

		while os.clock() - start < Duration and alive(Lot, Token, Rig) do
			Rig:PivotTo(low)
			TWS:Create(root, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), {CFrame = high}):Play()
			task.wait(0.75)
		end
	end

	if alive(Lot, Token, Rig) then
		root.Anchored = false
	end
end

local function live(Lot: Instance, Token: number, Rig: Model)
	local root = Rig.PrimaryPart :: BasePart
	local tracks = loadTracks(Rig)

	root:SetNetworkOwner(nil)
	playOnly(tracks, 'Idle')

	while alive(Lot, Token, Rig) do
		local furniture, activity = chooseActivity(Lot)
		local duration = random:NextNumber(RES_CONFIGS.Duration[1], RES_CONFIGS.Duration[2])

		if furniture and activity then
			local taken = claimed[Lot]
			local pivot = (furniture :: Model):GetPivot()
			local depth = (furniture:GetAttribute('SizeZ') or 2) :: number
			local inFront = (pivot * CFrame.new(0, 0, -(depth / 2 + 1.5))).Position
			local front = nearestFloor(Lot, inFront) or inFront

			if taken then
				taken[furniture] = true
			end

			setBubble(Rig, RES_CONFIGS.Stroll)
			walkTo(Lot, Token, Rig, front, tracks)

			if alive(Lot, Token, Rig) and furniture.Parent then
				Rig:PivotTo(CFrame.lookAt(root.Position, Vector3.new(pivot.Position.X, root.Position.Y, pivot.Position.Z)))
				setBubble(Rig, activity.Text)

				if activity.Pose then
					doPose(Lot, Token, Rig, furniture, activity, tracks, duration)
				else
					playOnly(tracks, 'Idle')
					task.wait(duration)
				end
			end

			if taken then
				taken[furniture] = nil
			end

			if alive(Lot, Token, Rig) then
				Rig:PivotTo(CFrame.new(front + Vector3.new(0, 3, 0)))
			end
		else
			local point = getFloorPoint(Lot)

			if point then
				setBubble(Rig, RES_CONFIGS.Stroll)
				walkTo(Lot, Token, Rig, point, tracks)
			end

			setBubble(Rig, '')
			task.wait(random:NextNumber(1.5, 3))
		end

		setBubble(Rig, '')
		task.wait(random:NextNumber(0.5, 1.5))
	end
end

function ResidentServiceServer:Init()
	HSE_SSignals.RentStarted:Connect(function(Lot, Count)
		ResidentServiceServer:MoveIn(Lot, Count)
	end)

	HSE_SSignals.RentEnded:Connect(function(Lot)
		ResidentServiceServer:MoveOut(Lot)
	end)
end

function ResidentServiceServer:MoveIn(Lot: Model, Count: number)
	ResidentServiceServer:MoveOut(Lot)

	local token = (tokens[Lot] or 0) + 1
	local style = STL_CONFIGS.Styles[Lot:GetAttribute('JobStyle') :: any]
	local roles = RES_CONFIGS.Roles[math.clamp(Count, 1, #RES_CONFIGS.Roles)]
	local folder = getFolder(Lot)

	tokens[Lot] = token
	claimed[Lot] = {}

	if not style then
		return
	end

	for _, role in roles do
		task.spawn(function()
			local rig = makeRig(role, style)
			local point = getFloorPoint(Lot)

			if not rig or not point or tokens[Lot] ~= token then
				if rig then
					rig:Destroy()
				end

				return
			end

			rig:PivotTo(CFrame.new(point + Vector3.new(0, 3, 0)))
			rig.Parent = folder

			live(Lot, token, rig)
		end)
	end
end

function ResidentServiceServer:MoveOut(Lot: Model)
	tokens[Lot] = (tokens[Lot] or 0) + 1
	claimed[Lot] = nil

	local folder = Lot:FindFirstChild('Residents')

	if folder then
		folder:ClearAllChildren()
	end
end

return ResidentServiceServer
