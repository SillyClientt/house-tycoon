local WKS = game:GetService('Workspace')
local LGT = game:GetService('Lighting')

local terrain = WKS.Terrain
local map = WKS.Map
local M = Enum.Material
local rng = Random.new(2611)

local GREENS = {Color3.fromRGB(92, 170, 74), Color3.fromRGB(70, 150, 66), Color3.fromRGB(118, 188, 84), Color3.fromRGB(60, 132, 70)}
local BLOSSOM = {Color3.fromRGB(255, 170, 200), Color3.fromRGB(250, 140, 180), Color3.fromRGB(255, 200, 220)}
local PINES = {Color3.fromRGB(46, 120, 80), Color3.fromRGB(38, 104, 72), Color3.fromRGB(58, 136, 88)}
local PETALS = {Color3.fromRGB(255, 90, 110), Color3.fromRGB(255, 205, 60), Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 120, 255), Color3.fromRGB(255, 140, 200), Color3.fromRGB(90, 170, 255)}
local BARK = Color3.fromRGB(118, 78, 50)
local QUADS = {{1, 1}, {-1, 1}, {-1, -1}, {1, -1}}

local old = map:FindFirstChild('Scenery')

if old then
	old:Destroy()
end

local scenery = Instance.new('Folder')
scenery.Name = 'Scenery'
scenery.Parent = map

local folders = {}

for _, name in {'Trees', 'Bushes', 'Flowers', 'Rocks', 'Lakes', 'Landmarks'} do
	local folder = Instance.new('Folder')
	folder.Name = name
	folder.Parent = scenery
	folders[name] = folder
end

local function part(Parent: Instance, Props: {[string]: any}): Part
	local new = Instance.new('Part')
	new.Anchored = true
	new.CanTouch = false
	new.CanQuery = false
	new.TopSurface = Enum.SurfaceType.Smooth
	new.BottomSurface = Enum.SurfaceType.Smooth
	new.Material = M.SmoothPlastic

	for key, value in Props do
		(new :: any)[key] = value
	end

	new.Parent = Parent

	return new
end

local function pick(List: {any}): any
	return List[rng:NextInteger(1, #List)]
end

local function blocked(X: number, Z: number, Margin: number): boolean
	local ax, az = math.abs(X), math.abs(Z)

	return (ax < 150 + Margin and az < 800 + Margin) or (az < 150 + Margin and ax < 800 + Margin) or ax > 1010 or az > 1010
end

local lakes = {}

local function wet(X: number, Z: number, Margin: number): boolean
	for _, lake in lakes do
		if (Vector2.new(X, Z) - lake.At).Magnitude < lake.Radius + Margin then
			return true
		end
	end

	return false
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {terrain}

local function ground(X: number, Z: number): (number, Enum.Material?)
	local hit = WKS:Raycast(Vector3.new(X, 400, Z), Vector3.new(0, -500, 0), params)

	if hit then
		return hit.Position.Y, hit.Material
	end

	return 0, nil
end

local function spot(Sx: number, Sz: number, Min: number, Max: number): (number, number)
	return Sx * rng:NextNumber(Min, Max), Sz * rng:NextNumber(Min, Max)
end

terrain.Decoration = true
terrain.WaterColor = Color3.fromRGB(38, 150, 190)
terrain.WaterTransparency = 0.55
terrain.WaterReflectance = 0.6
terrain.WaterWaveSize = 0.12
terrain.WaterWaveSpeed = 8
terrain:SetMaterialColor(M.Grass, Color3.fromRGB(108, 182, 78))
terrain:SetMaterialColor(M.LeafyGrass, Color3.fromRGB(88, 160, 70))
terrain:SetMaterialColor(M.Sand, Color3.fromRGB(236, 212, 156))
terrain:SetMaterialColor(M.Ground, Color3.fromRGB(160, 122, 86))
terrain:SetMaterialColor(M.Rock, Color3.fromRGB(128, 122, 134))
terrain:SetMaterialColor(M.Snow, Color3.fromRGB(248, 250, 255))

local baseplate = WKS:FindFirstChild('Baseplate') :: BasePart?

terrain:Clear()
terrain:FillBlock(CFrame.new(0, -8.2, 0), Vector3.new(2600, 16, 2600), M.Grass)

if baseplate then
	baseplate.Transparency = 1
	baseplate.CanCollide = false
	baseplate.CastShadow = false
end

local streets = Instance.new('Folder')
streets.Name = 'Ground'
streets.Parent = scenery

for _, size in {Vector3.new(304, 16, 1608), Vector3.new(1608, 16, 304)} do
	terrain:FillBlock(CFrame.new(0, 4, 0), size + Vector3.new(0, 8, 0), M.Air)
	part(streets, {Name = 'StreetGround', Size = size, CFrame = CFrame.new(0, -8, 0), Material = M.Grass, Color = Color3.fromRGB(104, 176, 76), CanQuery = true})
end

for index, q in QUADS do
	local at = Vector2.new(q[1] * rng:NextNumber(470, 600), q[2] * rng:NextNumber(470, 600))
	local radius = rng:NextNumber(75, 115)

	table.insert(lakes, {At = at, Radius = radius, Quad = q})

	local blobs = {}

	for i = 1, 4 do
		local angle = i / 4 * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		table.insert(blobs, Vector2.new(at.X + math.cos(angle) * radius * 0.25, at.Y + math.sin(angle) * radius * 0.25))
	end

	for _, blob in blobs do
		terrain:FillCylinder(CFrame.new(blob.X, -2, blob.Y), 4, radius * 0.75 + 12, M.Sand)
	end

	for _, blob in blobs do
		terrain:FillCylinder(CFrame.new(blob.X, -10, blob.Y), 4, radius * 0.75, M.Sand)
		terrain:FillCylinder(CFrame.new(blob.X, -4, blob.Y), 8, radius * 0.75, M.Air)
	end

	for _, blob in blobs do
		terrain:FillCylinder(CFrame.new(blob.X, -4, blob.Y), 8, radius * 0.75, M.Water)
	end

	local start = Vector2.new(q[1] * 165, at.Y)
	local finish = at - Vector2.new(q[1] * (radius + 10), 0)
	local steps = math.floor((finish - start).Magnitude / 6)

	for s = 0, steps do
		local t = s / steps
		local point = start:Lerp(finish, t) + Vector2.new(0, math.sin(t * math.pi * 2 + index) * 18)

		terrain:FillBall(Vector3.new(point.X, -6.6, point.Y), 7, M.Ground)
	end
end

for _, q in QUADS do
	for _ = 1, 18 do
		local x, z = spot(q[1], q[2], 240, 980)
		local radius = rng:NextNumber(55, 150)

		if not blocked(x, z, radius * 0.8 + 20) and not wet(x, z, radius + 30) then

			terrain:FillBall(Vector3.new(x, -radius * 0.66, z), radius, M.Grass)

			if rng:NextNumber() < 0.4 then
				terrain:FillBall(Vector3.new(x + rng:NextNumber(-20, 20), -radius * 0.7 + 2, z + rng:NextNumber(-20, 20)), radius * 0.6, M.LeafyGrass)
			end
		end
	end
end

for side = 0, 3 do
	for step = -1200, 1200, 130 do
		local along = step + rng:NextNumber(-30, 30)
		local out = rng:NextNumber(1080, 1180)
		local x, z = along, out

		if side == 1 then
			x, z = out, along
		elseif side == 2 then
			x, z = along, -out
		elseif side == 3 then
			x, z = -out, along
		end

		local radius = rng:NextNumber(100, 170)
		local lift = rng:NextNumber(0.25, 0.45)

		terrain:FillBall(Vector3.new(x, -radius * 0.6, z), radius * 1.2, M.Grass)
		terrain:FillBall(Vector3.new(x, -radius * lift, z), radius, M.Rock)

		if radius > 145 then
			terrain:FillBall(Vector3.new(x, radius * (1 - lift) - 22, z), 34, M.Snow)
		end

		if rng:NextNumber() < 0.3 then
			local back = Vector3.new(x, 0, z).Unit * 150

			terrain:FillBall(Vector3.new(x + back.X, -radius * 0.2, z + back.Z), radius * 0.9, M.Rock)
		end
	end
end

local function roundTree(At: Vector3, Scale: number, Palette: {Color3})
	local model = Instance.new('Model')
	model.Name = 'Tree'

	local height = 9 * Scale
	part(model, {Name = 'Trunk', Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, 1.6 * Scale, 1.6 * Scale), CFrame = CFrame.new(At + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = BARK, Material = M.Wood})

	local top = At + Vector3.new(0, height + 2 * Scale, 0)
	local main = pick(Palette)
	local size = 8 * Scale

	part(model, {Name = 'Leaves', Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(top), Color = main, Material = M.Grass, CanCollide = false})

	for i = 1, 4 do
		local angle = i / 4 * math.pi * 2 + rng:NextNumber(-0.5, 0.5)
		local offset = Vector3.new(math.cos(angle) * size * 0.38, rng:NextNumber(-0.35, 0.1) * size, math.sin(angle) * size * 0.38)

		part(model, {Name = 'Leaves', Shape = Enum.PartType.Ball, Size = Vector3.one * size * rng:NextNumber(0.55, 0.75), CFrame = CFrame.new(top + offset), Color = main:Lerp(pick(Palette), 0.5), Material = M.Grass, CanCollide = false})
	end

	model.Parent = folders.Trees
end

local function pineTree(At: Vector3, Scale: number)
	local model = Instance.new('Model')
	model.Name = 'Pine'

	part(model, {Name = 'Trunk', Shape = Enum.PartType.Cylinder, Size = Vector3.new(5 * Scale, 1.4 * Scale, 1.4 * Scale), CFrame = CFrame.new(At + Vector3.new(0, 2.5 * Scale, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = BARK, Material = M.Wood})

	local color = pick(PINES)
	local spin = rng:NextNumber(0, math.pi)

	for tier = 0, 3 do
		local width = (9 - tier * 2) * Scale
		local y = At.Y + (5 + tier * 3.6) * Scale

		for twist = 0, 1 do
			part(model, {Name = 'Needles', Size = Vector3.new(width, 3.4 * Scale, width), CFrame = CFrame.new(At.X, y, At.Z) * CFrame.Angles(0, spin + twist * math.pi / 4, 0), Color = color:Lerp(Color3.new(1, 1, 1), tier * 0.04), Material = M.Grass, CanCollide = tier == 0})
		end
	end

	model.Parent = folders.Trees
end

local function bush(At: Vector3, Scale: number)
	local model = Instance.new('Model')
	model.Name = 'Bush'
	local color = pick(GREENS)

	for i = 1, 3 do
		local offset = Vector3.new(rng:NextNumber(-1.6, 1.6), 0, rng:NextNumber(-1.6, 1.6)) * Scale
		local size = rng:NextNumber(3, 4.6) * Scale

		part(model, {Name = 'Leaves', Shape = Enum.PartType.Ball, Size = Vector3.one * size, CFrame = CFrame.new(At + offset + Vector3.new(0, size * 0.32, 0)), Color = color:Lerp(pick(GREENS), 0.4), Material = M.Grass, CanCollide = false})
	end

	if rng:NextNumber() < 0.45 then
		local petal = pick(PETALS)

		for _ = 1, 5 do
			part(model, {Name = 'Berry', Shape = Enum.PartType.Ball, Size = Vector3.one * 0.8 * Scale, CFrame = CFrame.new(At + Vector3.new(rng:NextNumber(-2, 2) * Scale, rng:NextNumber(1.6, 3.2) * Scale, rng:NextNumber(-2, 2) * Scale)), Color = petal, CanCollide = false})
		end
	end

	model.Parent = folders.Bushes
end

local function rock(At: Vector3, Scale: number)
	local grey = rng:NextNumber(0.42, 0.62)

	part(folders.Rocks, {Name = 'Rock', Size = Vector3.new(rng:NextNumber(3, 6), rng:NextNumber(2, 4), rng:NextNumber(3, 6)) * Scale, CFrame = CFrame.new(At) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6.28), rng:NextNumber(-0.4, 0.4)), Color = Color3.new(grey, grey * 0.97, grey * 1.05), Material = M.Slate})
end

local function flowers(At: Vector3, Count: number)
	local model = Instance.new('Model')
	model.Name = 'Flowers'
	local main = pick(PETALS)

	for _ = 1, Count do
		local offset = Vector3.new(rng:NextNumber(-7, 7), 0, rng:NextNumber(-7, 7))
		local y, _ = ground(At.X + offset.X, At.Z + offset.Z)
		local base = Vector3.new(At.X + offset.X, y, At.Z + offset.Z)

		part(model, {Name = 'Stem', Size = Vector3.new(0.2, 1.4, 0.2), CFrame = CFrame.new(base + Vector3.new(0, 0.7, 0)), Color = Color3.fromRGB(70, 140, 60), CanCollide = false})
		part(model, {Name = 'Petals', Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(0.8, 1.2), CFrame = CFrame.new(base + Vector3.new(0, 1.5, 0)), Color = if rng:NextNumber() < 0.7 then main else pick(PETALS), CanCollide = false})
	end

	model.Parent = folders.Flowers
end

for _, q in QUADS do
	local centers = {}

	for _ = 1, 6 do
		local x, z = spot(q[1], q[2], 240, 960)
		table.insert(centers, Vector2.new(x, z))
	end

	for _, center in centers do
		for _ = 1, 20 do
			local x = center.X + rng:NextNumber(-80, 80)
			local z = center.Y + rng:NextNumber(-80, 80)

			if not blocked(x, z, 25) and not wet(x, z, 16) then
				local y, material = ground(x, z)

				if material ~= M.Water and material ~= M.Rock and material ~= M.Snow then
					local roll = rng:NextNumber()
					local scale = rng:NextNumber(1.1, 2.1)

					if roll < 0.55 then
						roundTree(Vector3.new(x, y - 0.3, z), scale, GREENS)
					elseif roll < 0.9 then
						pineTree(Vector3.new(x, y - 0.3, z), scale)
					else
						roundTree(Vector3.new(x, y - 0.3, z), scale, BLOSSOM)
					end
				end
			end
		end
	end

	for _ = 1, 24 do
		local x, z = spot(q[1], q[2], 170, 980)

		if not blocked(x, z, 22) and not wet(x, z, 16) then
			local y, material = ground(x, z)

			if material == M.Grass or material == M.LeafyGrass then
				roundTree(Vector3.new(x, y - 0.3, z), rng:NextNumber(1.1, 1.9), if rng:NextNumber() < 0.2 then BLOSSOM else GREENS)
			end
		end
	end

	for _ = 1, 30 do
		local x, z = spot(q[1], q[2], 170, 980)

		if not blocked(x, z, 18) and not wet(x, z, 10) then
			local y = ground(x, z)
			bush(Vector3.new(x, y - 0.4, z), rng:NextNumber(0.9, 1.5))
		end
	end

	for _ = 1, 16 do
		local x, z = spot(q[1], q[2], 170, 990)

		if not blocked(x, z, 12) and not wet(x, z, 4) then
			local y = ground(x, z)
			rock(Vector3.new(x, y + 0.3, z), rng:NextNumber(0.8, 2.4))
		end
	end

	for _ = 1, 12 do
		local x, z = spot(q[1], q[2], 175, 900)

		if not blocked(x, z, 16) and not wet(x, z, 14) then
			local y = ground(x, z)
			flowers(Vector3.new(x, y, z), 14)
		end
	end
end

for _, lake in lakes do
	local model = Instance.new('Model')
	model.Name = 'Lake'
	local center = Vector3.new(lake.At.X, 0, lake.At.Y)
	local surface = 0.1

	for _ = 1, 14 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(0.2, 0.62) * lake.Radius
		local pad = center + Vector3.new(math.cos(angle) * distance, surface, math.sin(angle) * distance)

		part(model, {Name = 'LilyPad', Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, rng:NextNumber(2.5, 4.5), rng:NextNumber(2.5, 4.5)), CFrame = CFrame.new(pad) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(80, 160, 70), CanCollide = false})

		if rng:NextNumber() < 0.35 then
			part(model, {Name = 'Lily', Shape = Enum.PartType.Ball, Size = Vector3.one * 1, CFrame = CFrame.new(pad + Vector3.new(0.6, 0.4, 0)), Color = Color3.fromRGB(255, 190, 220), CanCollide = false})
		end
	end

	for _ = 1, 26 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local distance = lake.Radius * rng:NextNumber(0.8, 0.95)
		local base = center + Vector3.new(math.cos(angle) * distance, -1, math.sin(angle) * distance)

		for k = 1, 3 do
			local h = rng:NextNumber(3, 6)

			part(model, {Name = 'Reed', Size = Vector3.new(0.3, h, 0.3), CFrame = CFrame.new(base + Vector3.new(k * 0.5, h / 2, rng:NextNumber(-0.5, 0.5))) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), 0, rng:NextNumber(-0.15, 0.15)), Color = Color3.fromRGB(70, 120, 50), CanCollide = false})
		end
	end

	local toward = (Vector3.new(0, 0, 0) - center).Unit
	local shore = center + toward * (lake.Radius * 1.04)
	local dock = CFrame.lookAt(shore + Vector3.new(0, surface + 0.8, 0), center + Vector3.new(0, surface + 0.8, 0))

	for i = 0, 9 do
		part(model, {Name = 'Plank', Size = Vector3.new(9, 0.5, 1.8), CFrame = dock * CFrame.new(0, 0, -i * 2), Color = Color3.fromRGB(150, 104, 68), Material = M.WoodPlanks})
	end

	for _, side in {-4, 4} do
		for _, depth in {0, -9, -18} do
			part(model, {Name = 'Post', Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 0.9, 0.9), CFrame = dock * CFrame.new(side, -1.2, depth) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(110, 76, 50), Material = M.Wood})
		end
	end

	model.Parent = folders.Lakes
end

local function windmill(At: Vector3)
	local model = Instance.new('Model')
	model.Name = 'Windmill'
	local face = CFrame.lookAt(At, Vector3.new(0, At.Y, 0))
	local look = face.LookVector

	local tower = part(model, {Name = 'Tower', Shape = Enum.PartType.Cylinder, Size = Vector3.new(40, 22, 22), CFrame = CFrame.new(At + Vector3.new(0, 20, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(246, 236, 214), Material = M.Plaster})
	part(model, {Name = 'Base', Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 26, 26), CFrame = CFrame.new(At + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(150, 140, 150), Material = M.Cobblestone})
	part(model, {Name = 'Roof', Shape = Enum.PartType.Ball, Size = Vector3.one * 25, CFrame = CFrame.new(At + Vector3.new(0, 40, 0)), Color = Color3.fromRGB(205, 70, 70), Material = M.Plaster})
	part(model, {Name = 'Door', Size = Vector3.new(6, 10, 1), CFrame = face * CFrame.new(0, 5, -11), Color = Color3.fromRGB(120, 80, 52), Material = M.WoodPlanks})

	local axle = At + Vector3.new(0, 32, 0) + look * 13
	local frame = CFrame.fromMatrix(axle, look, Vector3.yAxis)

	local hold = Instance.new('Attachment')
	hold.Parent = tower
	hold.WorldCFrame = frame

	local hub = part(model, {Name = 'Hub', Shape = Enum.PartType.Ball, Size = Vector3.one * 4, CFrame = frame, Color = Color3.fromRGB(120, 80, 52), Anchored = false, CanCollide = false})
	local spin = Instance.new('Attachment')
	spin.Parent = hub
	spin.WorldCFrame = frame

	for i = 0, 3 do
		local arm = frame * CFrame.Angles(i * math.pi / 2, 0, 0)
		local pole = part(model, {Name = 'Pole', Size = Vector3.new(0.8, 30, 0.8), CFrame = arm * CFrame.new(0, 15, 0), Color = Color3.fromRGB(120, 80, 52), Material = M.Wood, Anchored = false, CanCollide = false})
		local sail = part(model, {Name = 'Sail', Size = Vector3.new(0.3, 22, 6), CFrame = arm * CFrame.new(0, 18, 3.4), Color = Color3.fromRGB(250, 246, 236), Material = M.Fabric, Anchored = false, CanCollide = false})

		for _, piece in {pole, sail} do
			local weld = Instance.new('WeldConstraint')
			weld.Part0 = hub
			weld.Part1 = piece
			weld.Parent = piece
		end
	end

	local hinge = Instance.new('HingeConstraint')
	hinge.Attachment0 = hold
	hinge.Attachment1 = spin
	hinge.ActuatorType = Enum.ActuatorType.Motor
	hinge.AngularVelocity = 0.7
	hinge.MotorMaxTorque = 1e9
	hinge.MotorMaxAcceleration = 1e9
	hinge.Parent = tower

	model.Parent = folders.Landmarks
end

local function balloon(At: Vector3, Color: Color3, Stripe: Color3)
	local model = Instance.new('Model')
	model.Name = 'Balloon'

	part(model, {Name = 'Envelope', Shape = Enum.PartType.Ball, Size = Vector3.one * 26, CFrame = CFrame.new(At), Color = Color, CanCollide = false})
	part(model, {Name = 'Band', Shape = Enum.PartType.Cylinder, Size = Vector3.new(6, 26.4, 26.4), CFrame = CFrame.new(At) * CFrame.Angles(0, 0, math.pi / 2), Color = Stripe, CanCollide = false})
	part(model, {Name = 'Neck', Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 8, 8), CFrame = CFrame.new(At - Vector3.new(0, 13, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = Color, CanCollide = false})
	part(model, {Name = 'Basket', Size = Vector3.new(6, 4, 6), CFrame = CFrame.new(At - Vector3.new(0, 23, 0)), Color = Color3.fromRGB(160, 112, 66), Material = M.WoodPlanks, CanCollide = false})

	for _, corner in {Vector3.new(2.6, 0, 2.6), Vector3.new(-2.6, 0, 2.6), Vector3.new(2.6, 0, -2.6), Vector3.new(-2.6, 0, -2.6)} do
		local from = At - Vector3.new(0, 21, 0) + corner
		local to = At - Vector3.new(0, 14, 0) + corner * 1.2

		part(model, {Name = 'Rope', Size = Vector3.new(0.2, 0.2, (to - from).Magnitude), CFrame = CFrame.lookAt((from + to) / 2, to), Color = Color3.fromRGB(80, 60, 40), CanCollide = false})
	end

	model.Parent = folders.Landmarks
end

local function fence(From: Vector3, To: Vector3)
	local model = Instance.new('Model')
	model.Name = 'Fence'
	local length = (To - From).Magnitude
	local dir = (To - From).Unit
	local face = CFrame.lookAt(From, To)
	local gaps = {}

	for _, lake in lakes do
		table.insert(gaps, Vector3.new(math.sign(lake.At.X) * 165, 0, lake.At.Y))
		table.insert(gaps, Vector3.new(lake.At.X, 0, math.sign(lake.At.Y) * 165))
	end

	local open = false
	local runStart = 0

	for d = 0, length, 8 do
		local at = From + dir * d
		local gap = false

		for _, point in gaps do
			if (Vector3.new(at.X, 0, at.Z) - point).Magnitude < 14 then
				gap = true
			end
		end

		if not gap then
			part(model, {Name = 'Post', Size = Vector3.new(0.8, 4, 0.8), CFrame = CFrame.new(at + Vector3.new(0, 2, 0)) * face.Rotation, Color = Color3.fromRGB(255, 255, 255)})
			part(model, {Name = 'Cap', Size = Vector3.new(0.9, 0.9, 0.9), CFrame = CFrame.new(at + Vector3.new(0, 4.2, 0)) * face.Rotation * CFrame.Angles(0, 0, math.pi / 4), Color = Color3.fromRGB(255, 255, 255)})
		end

		if gap or d + 8 > length then
			if open and (if gap then d - 8 else d) > runStart then
				local stop = if gap then d - 8 else d
				local mid = From + dir * ((runStart + stop) / 2)

				for _, h in {1.4, 3} do
					part(model, {Name = 'Rail', Size = Vector3.new(0.3, 0.6, stop - runStart), CFrame = CFrame.new(mid + Vector3.new(0, h, 0)) * face.Rotation, Color = Color3.fromRGB(250, 250, 246)})
				end
			end

			open = false
		elseif not open then
			open = true
			runStart = d
		end
	end

	model.Parent = folders.Landmarks
end

for _, side in {-1, 1} do
	for _, dir in {-1, 1} do
		fence(Vector3.new(side * 152, -0.2, dir * 152), Vector3.new(side * 152, -0.2, dir * 790))
		fence(Vector3.new(dir * 152, -0.2, side * 152), Vector3.new(dir * 790, -0.2, side * 152))
	end
end

local windmillQuad = QUADS[3]
local wx, wz = windmillQuad[1] * 300, windmillQuad[2] * 330
windmill(Vector3.new(wx, ground(wx, wz) - 1, wz))

local balloonColors = {{Color3.fromRGB(242, 115, 75), Color3.fromRGB(255, 220, 90)}, {Color3.fromRGB(62, 142, 222), Color3.fromRGB(255, 255, 255)}, {Color3.fromRGB(217, 76, 122), Color3.fromRGB(255, 200, 230)}, {Color3.fromRGB(108, 84, 214), Color3.fromRGB(247, 183, 49)}}

for index, q in QUADS do
	balloon(Vector3.new(q[1] * rng:NextNumber(260, 520), rng:NextNumber(120, 190), q[2] * rng:NextNumber(260, 520)), balloonColors[index][1], balloonColors[index][2])
end

local clouds = terrain:FindFirstChildOfClass('Clouds') or Instance.new('Clouds')
clouds.Cover = 0.55
clouds.Density = 0.65
clouds.Color = Color3.fromRGB(255, 255, 255)
clouds.Parent = terrain

LGT.ClockTime = 14.5
LGT.GeographicLatitude = 28
LGT.Brightness = 3
LGT.OutdoorAmbient = Color3.fromRGB(150, 140, 160)
LGT.Ambient = Color3.fromRGB(90, 90, 110)
LGT.ShadowSoftness = 0.12
LGT.EnvironmentDiffuseScale = 1
LGT.EnvironmentSpecularScale = 1

local atmosphere = LGT:FindFirstChildOfClass('Atmosphere') or Instance.new('Atmosphere')
atmosphere.Density = 0.28
atmosphere.Offset = 0.25
atmosphere.Color = Color3.fromRGB(205, 225, 245)
atmosphere.Decay = Color3.fromRGB(110, 140, 190)
atmosphere.Glare = 0.35
atmosphere.Haze = 1.4
atmosphere.Parent = LGT

local grade = LGT:FindFirstChild('Grade') or Instance.new('ColorCorrectionEffect')
grade.Name = 'Grade'
grade.Saturation = 0.12
grade.Contrast = 0.08
grade.Brightness = 0.01
grade.TintColor = Color3.fromRGB(255, 251, 244)
grade.Parent = LGT

local bloom = LGT:FindFirstChildOfClass('BloomEffect')

if bloom then
	bloom.Intensity = 0.6
	bloom.Size = 26
	bloom.Threshold = 1.6
end

local rays = LGT:FindFirstChildOfClass('SunRaysEffect')

if rays then
	rays.Intensity = 0.06
	rays.Spread = 0.6
end

local count = 0

for _, folder in folders do
	count += #folder:GetDescendants()
end

print('SCENERY', count, #folders.Trees:GetChildren(), #lakes)
