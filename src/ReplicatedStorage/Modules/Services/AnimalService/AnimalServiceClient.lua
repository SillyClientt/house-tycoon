--!strict
local AnimalServiceClient = {}

--// Services
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')

--// Modules
local ANM_CONFIGS = require(RPS.Modules.Configs.AnimalConfigs)
local SET_Client = require(RPS.Modules.Services.SettingsService.SettingsServiceClient)

type Bone = {Part: BasePart, Offset: CFrame, Swing: number?, Head: boolean?, Wag: number?}
type Animal = {
	Species: string,
	Bones: {Bone},
	Body: BasePart,
	Position: Vector3,
	Target: Vector3,
	Yaw: number,
	Ground: number,
	Floor: number,
	Neck: Vector3,
	Pitch: number,
	Graze: boolean,
	State: string,
	Timer: number,
	Clock: number,
	NextSound: number,
	NextGround: number,
	Speed: number,
	Placed: boolean,
	Sound: Sound?,
	Extra: Sound?,
	Pick: () -> Vector3?
}

local WHITE = Color3.fromRGB(250, 250, 245)
local BLACK = Color3.fromRGB(45, 42, 48)
local PINK = Color3.fromRGB(250, 170, 185)
local ORANGE = Color3.fromRGB(255, 150, 40)
local RED = Color3.fromRGB(220, 50, 50)
local EYE = Color3.fromRGB(25, 22, 30)

local HEAD_PARTS = {Head = true, Snout = true, Horn = true, Ear = true, Beak = true, Comb = true, Wattle = true, Nose = true, Eye = true, Pupil = true, Shine = true}

local random = Random.new()
local folder: Folder
local animals: {Animal} = {}
local swimmers: {{Bones: {Bone}, Center: Vector3, Radius: number, Angle: number, Speed: number, Sound: Sound?, NextSound: number}} = {}
local birds: {{Bones: {Bone}, Center: Vector3, Radius: number, Height: number, Angle: number, Speed: number}} = {}
local blocked: {{CFrame: CFrame, Size: Vector3}} = {}
local params = RaycastParams.new()

local function rand(Range: {number}): number
	return random:NextNumber(Range[1], Range[2])
end

local function bone(Model: Model, Bones: {Bone}, Name: string, Size: Vector3, Offset: CFrame, Color: Color3, Shape: Enum.PartType?, Swing: number?): BasePart
	local part = Instance.new('Part')
	part.Name = Name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = Size
	part.Color = Color

	if Shape then
		part.Shape = Shape
	end

	part.Parent = Model
	table.insert(Bones, {Part = part, Offset = Offset, Swing = Swing, Head = HEAD_PARTS[Name], Wag = if Name == 'Tail' then 1 elseif Name == 'Swish' then -1 else nil})

	return part
end

local function at(X: number, Y: number, Z: number): CFrame
	return CFrame.new(X, Y, Z)
end

local function legs(Model: Model, Bones: {Bone}, Size: Vector3, X: number, Z: number, Color: Color3)
	local y = Size.Y / 2

	bone(Model, Bones, 'Leg', Size, at(X, y, -Z), Color, nil, 0)
	bone(Model, Bones, 'Leg', Size, at(-X, y, -Z), Color, nil, math.pi)
	bone(Model, Bones, 'Leg', Size, at(X, y, Z), Color, nil, math.pi)
	bone(Model, Bones, 'Leg', Size, at(-X, y, Z), Color, nil, 0)
end

local function addEyes(Model: Model, Bones: {Bone}): Bone?
	local head: Bone? = nil

	for _, item in Bones do
		if item.Part.Name == 'Head' then
			head = item
			break
		end
	end

	if not head then
		return nil
	end

	local size = head.Part.Size
	local center = head.Offset.Position
	local x, y, z, eye

	if head.Part.Shape == Enum.PartType.Ball then
		local radius = size.X / 2
		x, y, z = radius * 0.42, center.Y + radius * 0.22, center.Z - radius * 0.84
		eye = size.X * 0.24
	else
		x, y, z = size.X * 0.27, center.Y + size.Y * 0.18, center.Z - size.Z / 2
		eye = math.min(size.X, size.Y) * 0.24
	end

	for _, side in {-1, 1} do
		bone(Model, Bones, 'Eye', Vector3.one * eye, at(side * x, y, z), WHITE, Enum.PartType.Ball)
		bone(Model, Bones, 'Pupil', Vector3.one * eye * 0.62, at(side * x, y - eye * 0.04, z - eye * 0.3), EYE, Enum.PartType.Ball)
		bone(Model, Bones, 'Shine', Vector3.one * eye * 0.2, at(side * x + eye * 0.1, y + eye * 0.14, z - eye * 0.58), WHITE, Enum.PartType.Ball)
	end

	return head
end

local BUILDERS: {[string]: (Model, {Bone}) -> BasePart} = {
	Cow = function(Model, Bones)
		local body = bone(Model, Bones, 'Body', Vector3.new(3.2, 2, 5), at(0, 2.6, 0), WHITE)

		bone(Model, Bones, 'Spot', Vector3.new(0.15, 1.2, 1.4), at(1.62, 2.8, 0.7), BLACK)
		bone(Model, Bones, 'Spot', Vector3.new(0.15, 1, 1.2), at(-1.62, 2.6, -0.9), BLACK)
		bone(Model, Bones, 'Spot', Vector3.new(1.4, 0.15, 1.6), at(0.3, 3.62, 1.2), BLACK)
		bone(Model, Bones, 'Head', Vector3.new(1.8, 1.6, 1.8), at(0, 3.2, -3), WHITE)
		bone(Model, Bones, 'Snout', Vector3.new(1.6, 0.8, 0.5), at(0, 2.8, -3.95), PINK)
		bone(Model, Bones, 'Horn', Vector3.new(0.3, 0.6, 0.3), at(0.6, 4.2, -3), Color3.fromRGB(240, 230, 200))
		bone(Model, Bones, 'Horn', Vector3.new(0.3, 0.6, 0.3), at(-0.6, 4.2, -3), Color3.fromRGB(240, 230, 200))
		bone(Model, Bones, 'Ear', Vector3.new(0.7, 0.3, 0.4), at(1.15, 3.6, -2.9), BLACK)
		bone(Model, Bones, 'Ear', Vector3.new(0.7, 0.3, 0.4), at(-1.15, 3.6, -2.9), BLACK)
		bone(Model, Bones, 'Swish', Vector3.new(0.2, 1.4, 0.2), at(0, 2.6, 2.6), WHITE)
		legs(Model, Bones, Vector3.new(0.7, 1.8, 0.7), 1.1, 1.8, WHITE)

		return body
	end,

	Sheep = function(Model, Bones)
		local wool = Color3.fromRGB(245, 242, 232)
		local face = Color3.fromRGB(70, 64, 70)
		local body = bone(Model, Bones, 'Body', Vector3.new(2.4, 1.8, 3), at(0, 2, 0), wool)

		for _, x in {-0.8, 0.8} do
			for _, z in {-0.8, 0.8} do
				bone(Model, Bones, 'Wool', Vector3.one * 1.4, at(x, 2.6, z), wool, Enum.PartType.Ball)
			end
		end

		bone(Model, Bones, 'Head', Vector3.new(1, 1.1, 1.1), at(0, 2.5, -1.9), face)
		bone(Model, Bones, 'Ear', Vector3.new(0.5, 0.2, 0.3), at(0.7, 2.7, -1.8), face)
		bone(Model, Bones, 'Ear', Vector3.new(0.5, 0.2, 0.3), at(-0.7, 2.7, -1.8), face)
		legs(Model, Bones, Vector3.new(0.45, 1.2, 0.45), 0.7, 1, face)

		return body
	end,

	Pig = function(Model, Bones)
		local body = bone(Model, Bones, 'Body', Vector3.new(2.2, 1.7, 3.2), at(0, 1.65, 0), PINK)

		bone(Model, Bones, 'Head', Vector3.new(1.6, 1.4, 1.2), at(0, 1.95, -2), PINK)
		bone(Model, Bones, 'Snout', Vector3.new(0.9, 0.6, 0.3), at(0, 1.75, -2.7), Color3.fromRGB(235, 130, 150))
		bone(Model, Bones, 'Ear', Vector3.new(0.5, 0.4, 0.2), at(0.5, 2.8, -1.9), Color3.fromRGB(235, 130, 150))
		bone(Model, Bones, 'Ear', Vector3.new(0.5, 0.4, 0.2), at(-0.5, 2.8, -1.9), Color3.fromRGB(235, 130, 150))
		bone(Model, Bones, 'Tail', Vector3.one * 0.4, at(0, 2, 1.7), Color3.fromRGB(235, 130, 150), Enum.PartType.Ball)
		legs(Model, Bones, Vector3.new(0.5, 0.8, 0.5), 0.7, 1.1, PINK)

		return body
	end,

	Chicken = function(Model, Bones)
		local body = bone(Model, Bones, 'Body', Vector3.one * 1.4, at(0, 1.1, 0), WHITE, Enum.PartType.Ball)

		bone(Model, Bones, 'Head', Vector3.one * 0.8, at(0, 1.9, -0.5), WHITE, Enum.PartType.Ball)
		bone(Model, Bones, 'Comb', Vector3.new(0.15, 0.4, 0.5), at(0, 2.35, -0.5), RED)
		bone(Model, Bones, 'Beak', Vector3.new(0.25, 0.2, 0.35), at(0, 1.85, -1), ORANGE)
		bone(Model, Bones, 'Wattle', Vector3.new(0.15, 0.25, 0.15), at(0, 1.6, -0.85), RED)
		bone(Model, Bones, 'Tail', Vector3.new(0.2, 0.7, 0.5), at(0, 1.5, 0.7), WHITE)
		bone(Model, Bones, 'Leg', Vector3.new(0.15, 0.6, 0.15), at(0.25, 0.3, 0), ORANGE, nil, 0)
		bone(Model, Bones, 'Leg', Vector3.new(0.15, 0.6, 0.15), at(-0.25, 0.3, 0), ORANGE, nil, math.pi)

		return body
	end,

	Rabbit = function(Model, Bones)
		local fur = if random:NextNumber() < 0.5 then Color3.fromRGB(170, 130, 95) else Color3.fromRGB(190, 186, 190)
		local body = bone(Model, Bones, 'Body', Vector3.new(1.2, 1.1, 1.5), at(0, 0.65, 0), fur, Enum.PartType.Ball)

		bone(Model, Bones, 'Head', Vector3.one * 0.9, at(0, 1.2, -0.7), fur, Enum.PartType.Ball)
		bone(Model, Bones, 'Ear', Vector3.new(0.25, 0.9, 0.15), at(0.2, 1.9, -0.65), fur)
		bone(Model, Bones, 'Ear', Vector3.new(0.25, 0.9, 0.15), at(-0.2, 1.9, -0.65), fur)
		bone(Model, Bones, 'Tail', Vector3.one * 0.45, at(0, 0.8, 0.8), WHITE, Enum.PartType.Ball)

		return body
	end,

	Squirrel = function(Model, Bones)
		local fur = Color3.fromRGB(196, 110, 50)
		local body = bone(Model, Bones, 'Body', Vector3.new(0.6, 0.6, 1), at(0, 0.45, 0), fur)

		bone(Model, Bones, 'Head', Vector3.one * 0.6, at(0, 0.8, -0.55), fur, Enum.PartType.Ball)
		bone(Model, Bones, 'Ear', Vector3.new(0.15, 0.25, 0.1), at(0.18, 1.15, -0.55), fur)
		bone(Model, Bones, 'Ear', Vector3.new(0.15, 0.25, 0.1), at(-0.18, 1.15, -0.55), fur)
		bone(Model, Bones, 'Tail', Vector3.new(0.5, 1.3, 0.5), at(0, 1, 0.65) * CFrame.Angles(-0.4, 0, 0), Color3.fromRGB(210, 130, 70))

		return body
	end,

	Duck = function(Model, Bones)
		local body = bone(Model, Bones, 'Body', Vector3.new(1.3, 1.1, 1.6), at(0, 0.9, 0), WHITE, Enum.PartType.Ball)

		bone(Model, Bones, 'Head', Vector3.one * 0.8, at(0, 1.65, -0.6), WHITE, Enum.PartType.Ball)
		bone(Model, Bones, 'Beak', Vector3.new(0.35, 0.15, 0.5), at(0, 1.6, -1.1), ORANGE)
		bone(Model, Bones, 'Leg', Vector3.new(0.15, 0.5, 0.15), at(0.25, 0.25, 0.1), ORANGE, nil, 0)
		bone(Model, Bones, 'Leg', Vector3.new(0.15, 0.5, 0.15), at(-0.25, 0.25, 0.1), ORANGE, nil, math.pi)

		return body
	end,

	Cat = function(Model, Bones)
		local colors = {Color3.fromRGB(240, 150, 60), Color3.fromRGB(140, 140, 150), Color3.fromRGB(50, 48, 55)}
		local fur = colors[random:NextInteger(1, #colors)]
		local body = bone(Model, Bones, 'Body', Vector3.new(0.9, 0.9, 1.8), at(0, 1, 0), fur)

		bone(Model, Bones, 'Head', Vector3.new(1, 0.9, 0.9), at(0, 1.5, -1.1), fur)
		bone(Model, Bones, 'Ear', Vector3.new(0.3, 0.35, 0.3), at(0.3, 2.1, -1.1), fur)
		bone(Model, Bones, 'Ear', Vector3.new(0.3, 0.35, 0.3), at(-0.3, 2.1, -1.1), fur)
		bone(Model, Bones, 'Nose', Vector3.new(0.2, 0.15, 0.1), at(0, 1.4, -1.6), PINK)
		bone(Model, Bones, 'Tail', Vector3.new(0.2, 1.2, 0.2), at(0, 1.7, 1) * CFrame.Angles(0.3, 0, 0), fur)
		legs(Model, Bones, Vector3.new(0.3, 0.6, 0.3), 0.3, 0.6, fur)

		return body
	end,

	Dog = function(Model, Bones)
		local colors = {Color3.fromRGB(210, 170, 110), Color3.fromRGB(130, 80, 45), Color3.fromRGB(240, 236, 226)}
		local fur = colors[random:NextInteger(1, #colors)]
		local dark = fur:Lerp(BLACK, 0.4)
		local body = bone(Model, Bones, 'Body', Vector3.new(1.2, 1.1, 2.2), at(0, 1.3, 0), fur)

		bone(Model, Bones, 'Head', Vector3.new(1.1, 1, 1.1), at(0, 1.95, -1.4), fur)
		bone(Model, Bones, 'Snout', Vector3.new(0.6, 0.5, 0.6), at(0, 1.7, -2.1), fur)
		bone(Model, Bones, 'Nose', Vector3.new(0.3, 0.2, 0.1), at(0, 1.85, -2.42), BLACK)
		bone(Model, Bones, 'Ear', Vector3.new(0.25, 0.7, 0.4), at(0.6, 1.9, -1.3), dark)
		bone(Model, Bones, 'Ear', Vector3.new(0.25, 0.7, 0.4), at(-0.6, 1.9, -1.3), dark)
		bone(Model, Bones, 'Tail', Vector3.new(0.2, 0.9, 0.2), at(0, 1.85, 1.2) * CFrame.Angles(0.5, 0, 0), fur)
		legs(Model, Bones, Vector3.new(0.35, 0.8, 0.35), 0.4, 0.7, fur)

		return body
	end
}

local function isBlocked(Point: Vector3): boolean
	for _, box in blocked do
		local relative = box.CFrame:PointToObjectSpace(Point)

		if math.abs(relative.X) < box.Size.X / 2 and math.abs(relative.Z) < box.Size.Z / 2 then
			return true
		end
	end

	return false
end

local function ground(X: number, Z: number): (number?, boolean)
	local hit = WKS:Raycast(Vector3.new(X, 300, Z), Vector3.new(0, -600, 0), params)

	if not hit then
		return nil, false
	end

	if hit.Instance == WKS.Terrain then
		return hit.Position.Y, hit.Material ~= Enum.Material.Water
	end

	return hit.Position.Y, hit.Normal.Y > 0.9 and hit.Position.Y < 5
end

local function clear(From: Vector3, To: Vector3): boolean
	local offset = Vector3.new(To.X - From.X, 0, To.Z - From.Z)
	local steps = math.floor(offset.Magnitude / 5)
	local last = From.Y

	for index = 1, steps do
		local point = From + offset * (index / (steps + 1))

		if isBlocked(point) then
			return false
		end

		local y, walkable = ground(point.X, point.Z)

		if not y or not walkable or math.abs(y - last) > 3 then
			return false
		end

		last = y
	end

	return true
end

local function valid(Point: Vector3): Vector3?
	if isBlocked(Point) then
		return nil
	end

	local y, walkable = ground(Point.X, Point.Z)

	if not y or not walkable then
		return nil
	end

	return Vector3.new(Point.X, y, Point.Z)
end

local function search(Make: () -> Vector3): () -> Vector3?
	return function()
		for _ = 1, 12 do
			local point = valid(Make())

			if point then
				return point
			end
		end

		return nil
	end
end

local function getPickers(): {[string]: {() -> Vector3?}}
	local scenery = WKS:WaitForChild('Map'):WaitForChild('Scenery')
	local pickers: {[string]: {() -> Vector3?}} = {Farm = {}, Hub = {}, Meadow = {}, Trees = {}, Shore = {}}
	local farm = ANM_CONFIGS.Farm

	table.insert(pickers.Farm, search(function()
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = math.sqrt(random:NextNumber()) * farm.Radius

		return farm.Center + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	end))

	table.insert(pickers.Hub, search(function()
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = random:NextNumber(20, ANM_CONFIGS.Hub.Radius)

		return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	end))

	table.insert(pickers.Meadow, search(function()
		local meadow = ANM_CONFIGS.Meadow

		return Vector3.new(random:NextNumber(meadow.Min, meadow.Max) * (if random:NextNumber() < 0.5 then 1 else -1), 0, random:NextNumber(meadow.Min, meadow.Max) * (if random:NextNumber() < 0.5 then 1 else -1))
	end))

	local trees = scenery:FindFirstChild('Trees')
	local list = if trees then trees:GetChildren() else {}

	for _ = 1, 6 do
		local tree = list[random:NextInteger(1, math.max(#list, 1))]

		if tree then
			local center = if tree:IsA('Model') then tree:GetPivot().Position elseif tree:IsA('BasePart') then tree.Position else Vector3.zero

			table.insert(pickers.Trees, search(function()
				local angle = random:NextNumber(0, math.pi * 2)
				local distance = random:NextNumber(3, 10)

				return center + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			end))
		end
	end

	local lakes = scenery:FindFirstChild('Lakes')

	for _, lake in if lakes then lakes:GetChildren() else {} do
		if lake:IsA('Model') then
			local cf, size = lake:GetBoundingBox()
			local center = Vector3.new(cf.Position.X, 0, cf.Position.Z)
			local radius = math.min(size.X, size.Z) / 2

			table.insert(pickers.Shore, search(function()
				local angle = random:NextNumber(0, math.pi * 2)
				local distance = random:NextNumber(radius * 0.7, radius + 12)

				return center + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			end))
		end
	end

	return pickers
end

local function makeSound(Parent: Instance, Id: string, Volume: number): Sound
	local sound = Instance.new('Sound')
	sound.SoundId = Id
	sound.Volume = Volume
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 8
	sound.RollOffMaxDistance = ANM_CONFIGS.SoundRange
	sound.SoundGroup = SET_Client:GetGroup('Animals')
	sound.Parent = Parent

	return sound
end

local function spawnAnimal(Species: string, Pick: () -> Vector3?)
	local start = Pick()

	if not start then
		return
	end

	local config = ANM_CONFIGS.Species[Species]
	local model = Instance.new('Model')
	model.Name = Species

	local bones = {}
	local body = BUILDERS[Species](model, bones)
	local head = addEyes(model, bones)
	local scale = random:NextNumber(0.85, 1.1)
	local neck = if head then head.Offset.Position + Vector3.new(0, -head.Part.Size.Y * 0.3, head.Part.Size.Z * 0.45) else Vector3.zero

	for _, item in bones do
		item.Part.Size *= scale
		item.Offset = CFrame.new(item.Offset.Position * scale) * item.Offset.Rotation
	end

	model.Parent = folder

	local animal: Animal = {
		Species = Species,
		Bones = bones,
		Body = body,
		Position = start,
		Target = start,
		Yaw = random:NextNumber(0, math.pi * 2),
		Ground = start.Y,
		Floor = start.Y,
		Neck = neck * scale,
		Pitch = 0,
		Graze = false,
		State = 'Idle',
		Timer = random:NextNumber(0.5, 4),
		Clock = random:NextNumber(0, 10),
		NextSound = os.clock() + rand(ANM_CONFIGS.SoundEvery),
		NextGround = 0,
		Speed = config.Speed * random:NextNumber(0.8, 1.2),
		Placed = false,
		Pick = Pick
	}

	if config.Sound then
		animal.Sound = makeSound(body, config.Sound, config.Volume)
	end

	if config.Extra then
		animal.Extra = makeSound(body, config.Extra, config.Volume)
	end

	table.insert(animals, animal)
end

local function place(Bones: {Bone}, Root: CFrame, Swing: number, Parts: {BasePart}, Frames: {CFrame}, Head: CFrame?, Wag: number?)
	for _, item in Bones do
		table.insert(Parts, item.Part)

		if item.Head and Head then
			table.insert(Frames, Root * Head * item.Offset)
		elseif item.Wag and Wag then
			local reach = item.Wag * item.Part.Size.Y / 2
			local base = Root * item.Offset * CFrame.new(0, -reach, 0)

			table.insert(Frames, base * CFrame.Angles(0, 0, Wag) * CFrame.new(0, reach, 0))
		elseif item.Swing then
			local pivot = Root * CFrame.new(item.Offset.Position + Vector3.new(0, item.Part.Size.Y / 2, 0))

			table.insert(Frames, pivot * CFrame.Angles(math.sin(Swing + item.Swing) * 0.5, 0, 0) * CFrame.new(0, -item.Part.Size.Y / 2, 0) * item.Offset.Rotation)
		else
			table.insert(Frames, Root * item.Offset)
		end
	end
end

local function step(Animal: Animal, Delta: number, Focus: Vector3, Parts: {BasePart}, Frames: {CFrame})
	local config = ANM_CONFIGS.Species[Animal.Species]
	local now = os.clock()

	Animal.Timer -= Delta

	if Animal.State == 'Idle' then
		if Animal.Timer <= 0 then
			local target = Animal.Pick()

			if target and (target - Animal.Position).Magnitude < 90 and clear(Vector3.new(Animal.Position.X, Animal.Floor, Animal.Position.Z), target) then
				Animal.Target = target
				Animal.State = 'Walk'
				Animal.Graze = false
				Animal.Timer = 30
			else
				Animal.Timer = random:NextNumber(1, 3)
			end
		end
	else
		local offset = Vector3.new(Animal.Target.X - Animal.Position.X, 0, Animal.Target.Z - Animal.Position.Z)
		local distance = offset.Magnitude

		if distance < 0.5 or Animal.Timer <= 0 then
			Animal.State = 'Idle'
			Animal.Graze = config.Graze == true and random:NextNumber() < 0.7
			Animal.Timer = random:NextNumber(2, 7)
		else
			local direction = offset / distance
			local wanted = math.atan2(-direction.X, -direction.Z)
			local turn = (wanted - Animal.Yaw + math.pi) % (math.pi * 2) - math.pi

			Animal.Yaw += turn * math.min(Delta * 5, 1)
			Animal.Position += direction * math.min(Animal.Speed * Delta, distance)
			Animal.Clock += Delta * Animal.Speed * 1.6
		end
	end

	local near = (Animal.Position - Focus).Magnitude < ANM_CONFIGS.AnimateRange

	if now >= Animal.NextGround then
		Animal.NextGround = now + (if near then 0.15 else 1.5)

		local y, walkable = ground(Animal.Position.X, Animal.Position.Z)

		if y and walkable and math.abs(y - Animal.Floor) < 4 then
			Animal.Floor = y
		elseif Animal.State == 'Walk' then
			Animal.Target = Animal.Position
		end
	end

	Animal.Ground += (Animal.Floor - Animal.Ground) * math.min(Delta * 12, 1)

	if Animal.Sound and now >= Animal.NextSound then
		Animal.NextSound = now + rand(ANM_CONFIGS.SoundEvery)

		if (Animal.Position - Focus).Magnitude < ANM_CONFIGS.SoundRange then
			local sound = if Animal.Extra and random:NextNumber() < 0.2 then Animal.Extra else Animal.Sound
			sound.PlaybackSpeed = random:NextNumber(0.9, 1.12)
			sound:Play()
		end
	end

	if not near and Animal.State == 'Idle' and Animal.Placed then
		return
	end

	Animal.Placed = true

	local walking = Animal.State == 'Walk'
	local lift = if config.Hop and walking then math.abs(math.sin(Animal.Clock * 1.2)) * 1.2 elseif walking then math.abs(math.sin(Animal.Clock)) * 0.12 else 0
	local root = CFrame.new(Animal.Position.X, Animal.Ground + lift, Animal.Position.Z) * CFrame.Angles(0, Animal.Yaw, 0)
	local pitch = if Animal.Graze then -0.55 + math.sin(now * 3 + Animal.Clock) * 0.06 elseif walking then math.sin(Animal.Clock * 2) * 0.05 else math.sin(now * 0.8 + Animal.Clock) * 0.04

	Animal.Pitch += (pitch - Animal.Pitch) * math.min(Delta * 4, 1)

	local head = CFrame.new(Animal.Neck) * CFrame.Angles(Animal.Pitch, 0, 0) * CFrame.new(-Animal.Neck)
	local wag = math.sin(now * (config.Wag or 2) + Animal.Clock) * 0.3

	place(Animal.Bones, root, if walking then Animal.Clock else 0, Parts, Frames, head, wag)
end

local function makeSwimmer(Baby: boolean): {Bone}
	local model = Instance.new('Model')
	model.Name = 'Duck'

	local bones = {}
	local scale = if Baby then 0.55 else 1
	local color = if Baby then Color3.fromRGB(255, 224, 90) else WHITE

	bone(model, bones, 'Body', Vector3.new(2.4, 2.4, 2.4) * scale, CFrame.new(), color, Enum.PartType.Ball)
	bone(model, bones, 'Head', Vector3.one * 1.4 * scale, at(0, 1 * scale, -1.1 * scale), color, Enum.PartType.Ball)
	bone(model, bones, 'Beak', Vector3.new(0.5, 0.25, 0.7) * scale, at(0, 0.9 * scale, -1.9 * scale), ORANGE)
	addEyes(model, bones)
	model.Parent = folder

	return bones
end

local function makeBird(): {Bone}
	local model = Instance.new('Model')
	model.Name = 'Bird'

	local bones = {}
	local color = Color3.fromRGB(60, 55, 70)

	bone(model, bones, 'Body', Vector3.new(0.5, 0.4, 1.2), CFrame.new(), color)
	bone(model, bones, 'Left', Vector3.new(2.2, 0.15, 0.8), at(-1.1, 0, 0), color)
	bone(model, bones, 'Right', Vector3.new(2.2, 0.15, 0.8), at(1.1, 0, 0), color)
	model.Parent = folder

	return bones
end

local function setupWater(Scenery: Instance)
	local lakes = Scenery:WaitForChild('Lakes', 30)

	for _, lake in if lakes then lakes:GetChildren() else {} do
		if lake:IsA('Model') then
			local cf, size = lake:GetBoundingBox()
			local center = Vector3.new(cf.Position.X, 0.6, cf.Position.Z)
			local radius = math.min(size.X, size.Z) * 0.3

			for index = 1, ANM_CONFIGS.Swimmers do
				local bones = makeSwimmer(index > 1)
				local swimmer = {Bones = bones, Center = center, Radius = radius * (if index == 1 then 1 else 1 - index * 0.04), Angle = -index * 0.18, Speed = 0.12, Sound = nil :: Sound?, NextSound = os.clock() + rand(ANM_CONFIGS.SoundEvery)}

				if index == 1 then
					swimmer.Sound = makeSound(bones[1].Part, ANM_CONFIGS.Species.Duck.Sound :: string, ANM_CONFIGS.Species.Duck.Volume)
				end

				table.insert(swimmers, swimmer)
			end
		end
	end

	for _ = 1, ANM_CONFIGS.Birds do
		table.insert(birds, {
			Bones = makeBird(),
			Center = Vector3.new(random:NextNumber(-500, 500), 0, random:NextNumber(-500, 500)),
			Radius = random:NextNumber(60, 160),
			Height = random:NextNumber(70, 120),
			Angle = random:NextNumber(0, math.pi * 2),
			Speed = random:NextNumber(0.08, 0.16) * (if random:NextNumber() < 0.5 then 1 else -1)
		})
	end
end

local function collectBlocked()
	local margin = Vector3.new(ANM_CONFIGS.PlotMargin * 2, 0, ANM_CONFIGS.PlotMargin * 2)
	local map = WKS:WaitForChild('Map')

	for _, plot in WKS:WaitForChild('Plots'):GetChildren() do
		if plot:IsA('Model') then
			local cf, size = plot:GetBoundingBox()
			table.insert(blocked, {CFrame = cf, Size = size + margin})
		end
	end

	for _, child in map:GetChildren() do
		if string.sub(child.Name, 1, 8) == 'Conveyor' or child.Name == 'Spawn' or child.Name == 'Leaderboards' then
			local ok, cf, size = pcall(function()
				return (child :: Model):GetBoundingBox()
			end)

			if ok then
				table.insert(blocked, {CFrame = cf, Size = size + margin})
			end
		end
	end
end

function AnimalServiceClient:Init()
	folder = Instance.new('Folder')
	folder.Name = 'Animals'
	folder.Parent = WKS

	params.FilterType = Enum.RaycastFilterType.Include

	task.spawn(function()
		local map = WKS:WaitForChild('Map')
		local scenery = map:WaitForChild('Scenery')

		params.FilterDescendantsInstances = {WKS.Terrain, map, WKS:WaitForChild('Plots')}

		collectBlocked()
		setupWater(scenery)

		local pickers = getPickers()

		for species, config in ANM_CONFIGS.Species do
			local zone = pickers[config.Zone] or {}

			if config.Zone == 'Shore' then
				for _, pick in zone do
					for _ = 1, config.Count do
						spawnAnimal(species, pick)
					end
				end
			else
				for index = 1, config.Count do
					local pick = zone[(index - 1) % math.max(#zone, 1) + 1]

					if pick then
						spawnAnimal(species, pick)
					end
				end
			end
		end
	end)

	local function refreshShown()
		folder.Parent = if SET_Client:Get('ShowAnimals') == false then nil else WKS
	end

	SET_Client.Changed:Connect(function(Key)
		if Key == 'ShowAnimals' then
			refreshShown()
		end
	end)

	refreshShown()

	local clock = 0

	RNS.RenderStepped:Connect(function(Delta)
		if not folder.Parent then
			return
		end

		clock += Delta

		local camera = WKS.CurrentCamera
		local focus = if camera then camera.CFrame.Position else Vector3.zero
		local parts: {BasePart} = {}
		local frames: {CFrame} = {}
		local now = os.clock()

		for _, animal in animals do
			step(animal, Delta, focus, parts, frames)
		end

		for _, swimmer in swimmers do
			swimmer.Angle += swimmer.Speed * Delta

			local position = swimmer.Center + Vector3.new(math.cos(swimmer.Angle) * swimmer.Radius, math.sin(clock * 2 + swimmer.Angle * 5) * 0.08, math.sin(swimmer.Angle) * swimmer.Radius)

			if (position - focus).Magnitude < 400 then
				local ahead = swimmer.Center + Vector3.new(math.cos(swimmer.Angle + 0.05) * swimmer.Radius, position.Y, math.sin(swimmer.Angle + 0.05) * swimmer.Radius)
				place(swimmer.Bones, CFrame.lookAt(position, Vector3.new(ahead.X, position.Y, ahead.Z)), 0, parts, frames)
			end

			if swimmer.Sound and now >= swimmer.NextSound then
				swimmer.NextSound = now + rand(ANM_CONFIGS.SoundEvery)

				if (position - focus).Magnitude < ANM_CONFIGS.SoundRange then
					swimmer.Sound:Play()
				end
			end
		end

		for _, bird in birds do
			bird.Angle += bird.Speed * Delta

			local position = bird.Center + Vector3.new(math.cos(bird.Angle) * bird.Radius, bird.Height + math.sin(clock + bird.Angle * 3) * 4, math.sin(bird.Angle) * bird.Radius)
			local angle = bird.Angle + bird.Speed * 0.5
			local ahead = bird.Center + Vector3.new(math.cos(angle) * bird.Radius, position.Y, math.sin(angle) * bird.Radius)
			local root = CFrame.lookAt(position, ahead)
			local flap = math.sin(clock * 9 + bird.Angle * 7) * 0.5

			table.insert(parts, bird.Bones[1].Part)
			table.insert(frames, root)
			table.insert(parts, bird.Bones[2].Part)
			table.insert(frames, root * CFrame.Angles(0, 0, flap) * CFrame.new(-1.1, 0, 0))
			table.insert(parts, bird.Bones[3].Part)
			table.insert(frames, root * CFrame.Angles(0, 0, -flap) * CFrame.new(1.1, 0, 0))
		end

		if #parts > 0 then
			WKS:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return AnimalServiceClient
