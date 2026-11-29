local RPS = game:GetService('ReplicatedStorage')

local folder = RPS.Assets.Furniture

local WOOD = Enum.Material.Wood
local PLASTIC = Enum.Material.SmoothPlastic
local FABRIC = Enum.Material.Fabric
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local METAL = Enum.Material.Metal
local MARBLE = Enum.Material.Marble
local GRASS = Enum.Material.Grass
local BRICK = Enum.Material.Brick

local current: Model

local function add(Size: Vector3, Position: Vector3, Color: Color3, Material: Enum.Material?, Shape: Enum.PartType?, Angles: CFrame?): Part
	local part = Instance.new('Part')
	part.Anchored = true
	part.Size = Size
	part.CFrame = CFrame.new(Position) * (Angles or CFrame.new())
	part.Color = Color
	part.Material = Material or PLASTIC
	part.Shape = Shape or Enum.PartType.Block
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = current

	return part
end

local function cyl(Diameter: number, Height: number, Position: Vector3, Color: Color3, Material: Enum.Material?): Part
	return add(Vector3.new(Height, Diameter, Diameter), Position, Color, Material, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
end

local function rod(Length: number, Diameter: number, Position: Vector3, Color: Color3, Material: Enum.Material?, Angles: CFrame?): Part
	return add(Vector3.new(Length, Diameter, Diameter), Position, Color, Material, Enum.PartType.Cylinder, Angles)
end

local function ball(Diameter: number, Position: Vector3, Color: Color3, Material: Enum.Material?): Part
	return add(Vector3.one * Diameter, Position, Color, Material, Enum.PartType.Ball)
end

local function blob(Size: Vector3, Position: Vector3, Color: Color3, Material: Enum.Material?, Angles: CFrame?): Part
	local part = add(Size, Position, Color, Material, Enum.PartType.Block, Angles)
	local mesh = Instance.new('SpecialMesh')
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part

	return part
end

local function wedge(Size: Vector3, Position: Vector3, Color: Color3, Material: Enum.Material?, Angles: CFrame?): WedgePart
	local part = Instance.new('WedgePart')
	part.Anchored = true
	part.Size = Size
	part.CFrame = CFrame.new(Position) * (Angles or CFrame.new())
	part.Color = Color
	part.Material = Material or PLASTIC
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = current

	return part
end

local function glow(Part: BasePart, Color: Color3, Range: number)
	local light = Instance.new('PointLight')
	light.Range = Range
	light.Brightness = 1.4
	light.Color = Color
	light.Parent = Part
end

local function legs(Width: number, Depth: number, Height: number, Color: Color3, Thickness: number?, Material: Enum.Material?)
	local size = Thickness or 0.3

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(size, Height, size), Vector3.new(x * (Width / 2 - size), Height / 2, z * (Depth / 2 - size)), Color, Material or WOOD)
		end
	end
end

local function knob(Position: Vector3, Color: Color3?)
	ball(0.25, Position, Color or Color3.fromRGB(215, 170, 60), METAL)
end

local function item(Id: string, Width: number, Depth: number, Height: number, Build: () -> ())
	local old = folder:FindFirstChild(Id)

	if old then
		old:Destroy()
	end

	current = Instance.new('Model')
	current.Name = Id

	local hitbox = add(Vector3.new(Width, Height, Depth), Vector3.new(0, Height / 2, 0), Color3.new(1, 1, 1))
	hitbox.Name = 'Hitbox'
	hitbox.Transparency = 1
	hitbox.CanCollide = false
	hitbox.CanTouch = false

	Build()

	current.PrimaryPart = hitbox
	current.WorldPivot = CFrame.new()
	current.Parent = folder
end

local white = Color3.fromRGB(245, 245, 250)
local cream = Color3.fromRGB(255, 240, 215)
local white = Color3.fromRGB(245, 245, 250)
local cream = Color3.fromRGB(255, 240, 215)
local dark = Color3.fromRGB(40, 40, 50)
local grey = Color3.fromRGB(150, 155, 165)
local steel = Color3.fromRGB(200, 205, 215)
local wood = Color3.fromRGB(165, 110, 65)
local lightWood = Color3.fromRGB(215, 170, 115)
local darkWood = Color3.fromRGB(90, 55, 35)
local red = Color3.fromRGB(240, 70, 70)
local orange = Color3.fromRGB(255, 150, 50)
local yellow = Color3.fromRGB(255, 214, 64)
local green = Color3.fromRGB(110, 200, 90)
local leaf = Color3.fromRGB(70, 165, 70)
local teal = Color3.fromRGB(70, 190, 190)
local mint = Color3.fromRGB(150, 230, 210)
local blue = Color3.fromRGB(80, 160, 255)
local navy = Color3.fromRGB(50, 70, 150)
local pink = Color3.fromRGB(255, 130, 180)
local purple = Color3.fromRGB(160, 110, 255)
local water = Color3.fromRGB(90, 190, 255)
local clay = Color3.fromRGB(205, 105, 65)
local gold = Color3.fromRGB(215, 170, 60)
local rope = Color3.fromRGB(215, 190, 145)
local fur = Color3.fromRGB(255, 165, 70)

local function face(Position: Vector3, Size: number, Forward: number)
	ball(Size * 0.16, Position + Vector3.new(-Size * 0.18, Size * 0.08, Forward * Size * 0.42), dark, PLASTIC)
	ball(Size * 0.16, Position + Vector3.new(Size * 0.18, Size * 0.08, Forward * Size * 0.42), dark, PLASTIC)
	ball(Size * 0.12, Position + Vector3.new(0, -Size * 0.08, Forward * Size * 0.47), pink, PLASTIC)
end

item('CatTree', 3, 3, 7, function()
	add(Vector3.new(3, 0.4, 3), Vector3.new(0, 0.2, 0), Color3.fromRGB(200, 185, 160), FABRIC)
	cyl(0.7, 6, Vector3.new(-0.7, 3.4, -0.7), rope, FABRIC)
	cyl(0.6, 3.2, Vector3.new(0.8, 2, 0.8), rope, FABRIC)
	add(Vector3.new(2, 0.3, 2), Vector3.new(0.6, 3.7, 0.6), Color3.fromRGB(200, 185, 160), FABRIC)
	add(Vector3.new(2.2, 0.3, 2.2), Vector3.new(-0.4, 6.4, -0.4), Color3.fromRGB(200, 185, 160), FABRIC)
	add(Vector3.new(1.6, 1.2, 1.6), Vector3.new(0.6, 4.4, 0.6), Color3.fromRGB(200, 185, 160), FABRIC)
	rod(0.05, 0.9, Vector3.new(0.6, 4.4, -0.21), dark, PLASTIC, CFrame.Angles(0, math.rad(90), 0))
	blob(Vector3.new(1.4, 0.8, 0.9), Vector3.new(-0.4, 6.95, -0.4), fur, FABRIC)
	ball(0.8, Vector3.new(0.2, 7.2, -0.4), fur, FABRIC)
	wedge(Vector3.new(0.1, 0.3, 0.25), Vector3.new(0.05, 7.6, -0.45), fur, FABRIC)
	wedge(Vector3.new(0.1, 0.3, 0.25), Vector3.new(0.35, 7.6, -0.45), fur, FABRIC)
	ball(0.12, Vector3.new(0.55, 7.25, -0.55), dark, PLASTIC)
	ball(0.12, Vector3.new(0.55, 7.25, -0.25), dark, PLASTIC)
	rod(1, 0.15, Vector3.new(-1.1, 6.9, -0.4), fur, FABRIC, CFrame.Angles(0, 0, math.rad(-30)))
	rod(1.2, 0.05, Vector3.new(1.3, 3.2, 0.6), dark, PLASTIC, CFrame.Angles(0, 0, math.rad(90)))
	ball(0.4, Vector3.new(1.3, 2.5, 0.6), pink, FABRIC)
end)

item('LavaLamp', 1, 1, 3, function()
	cyl(1, 0.8, Vector3.new(0, 0.4, 0), purple, METAL)
	cyl(0.7, 1.7, Vector3.new(0, 1.65, 0), Color3.fromRGB(255, 120, 200), GLASS).Transparency = 0.45
	cyl(0.5, 0.3, Vector3.new(0, 2.65, 0), purple, METAL)
	ball(0.35, Vector3.new(0.05, 1.1, 0), orange, NEON)
	ball(0.25, Vector3.new(-0.1, 1.7, 0.05), yellow, NEON)
	local top = ball(0.3, Vector3.new(0.08, 2.2, -0.05), orange, NEON)
	glow(top, Color3.fromRGB(255, 140, 200), 10)
end)

item('Globe', 2, 2, 4, function()
	for index = 1, 3 do
		local angle = index / 3 * math.pi * 2

		add(Vector3.new(0.2, 1.6, 0.2), Vector3.new(math.cos(angle) * 0.6, 0.75, math.sin(angle) * 0.6), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(math.sin(angle) * 0.3, 0, -math.cos(angle) * 0.3))
	end

	cyl(0.6, 0.3, Vector3.new(0, 1.6, 0), darkWood, WOOD)
	rod(2.3, 0.08, Vector3.new(0, 2.85, 0), gold, METAL, CFrame.Angles(0, 0, math.rad(90 - 23)))
	ball(2, Vector3.new(0, 2.85, 0), blue, PLASTIC)
	blob(Vector3.new(0.9, 0.8, 0.5), Vector3.new(0.3, 3.2, 0.8), green, PLASTIC)
	blob(Vector3.new(0.6, 0.9, 0.5), Vector3.new(-0.6, 2.6, 0.75), green, PLASTIC)
	blob(Vector3.new(0.7, 0.5, 0.6), Vector3.new(-0.3, 3.3, -0.8), green, PLASTIC)
	blob(Vector3.new(0.8, 0.3, 0.8), Vector3.new(0, 3.82, 0), white, PLASTIC)
end)

item('MassageChair', 3, 4, 5, function()
	add(Vector3.new(3, 1.2, 3.4), Vector3.new(0, 0.6, 0.2), dark, PLASTIC)
	add(Vector3.new(2.2, 0.6, 2.4), Vector3.new(0, 1.5, 0.1), Color3.fromRGB(120, 70, 50), FABRIC)
	add(Vector3.new(2.4, 3.4, 0.8), Vector3.new(0, 2.9, 1.5), Color3.fromRGB(120, 70, 50), FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-12), 0, 0))
	blob(Vector3.new(1.6, 0.8, 0.6), Vector3.new(0, 4.5, 1.65), Color3.fromRGB(140, 85, 60), FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.4, 1.4, 2.6), Vector3.new(x * 1.3, 2, 0.2), dark, PLASTIC)
		add(Vector3.new(0.6, 0.15, 0.6), Vector3.new(x * 1.3, 2.75, -0.7), blue, NEON)
	end

	add(Vector3.new(1.8, 1.1, 0.8), Vector3.new(0, 0.7, -1.55), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, 0))
	add(Vector3.new(0.8, 0.5, 0.1), Vector3.new(1.3, 2.9, -0.2), Color3.fromRGB(30, 30, 40), GLASS)
end)

item('RobotVacuum', 2, 2, 1, function()
	cyl(1.9, 0.4, Vector3.new(0, 0.25, 0), dark, PLASTIC)
	cyl(1.5, 0.05, Vector3.new(0, 0.47, 0), Color3.fromRGB(80, 80, 95), PLASTIC)
	cyl(0.4, 0.1, Vector3.new(0, 0.5, -0.3), green, NEON)
	add(Vector3.new(1.2, 0.2, 0.15), Vector3.new(0, 0.25, -0.9), grey, METAL)
	ball(0.35, Vector3.new(-0.25, 0.65, 0.3), white, PLASTIC)
	ball(0.35, Vector3.new(0.25, 0.65, 0.3), white, PLASTIC)
	ball(0.15, Vector3.new(-0.25, 0.68, 0.15), dark, PLASTIC)
	ball(0.15, Vector3.new(0.25, 0.68, 0.15), dark, PLASTIC)
end)

item('PrayerMat', 2, 4, 1, function()
	add(Vector3.new(2, 0.1, 4), Vector3.new(0, 0.05, 0), Color3.fromRGB(30, 120, 80), Enum.Material.Carpet)
	add(Vector3.new(1.6, 0.11, 3.6), Vector3.new(0, 0.055, 0), Color3.fromRGB(180, 40, 50), Enum.Material.Carpet)
	add(Vector3.new(1.2, 0.12, 2.6), Vector3.new(0, 0.06, 0.3), Color3.fromRGB(30, 120, 80), Enum.Material.Carpet)
	blob(Vector3.new(1.2, 0.13, 1.2), Vector3.new(0, 0.065, -1), Color3.fromRGB(30, 120, 80), Enum.Material.Carpet)
	cyl(0.3, 0.14, Vector3.new(0, 0.07, -1.2), gold, FABRIC)

	for _, z in {-2.05, 2.05} do
		for x = -0.8, 0.8, 0.4 do
			add(Vector3.new(0.05, 0.05, 0.15), Vector3.new(x, 0.03, z), cream, FABRIC)
		end
	end
end)

item('PopcornMachine', 2, 2, 5, function()
	add(Vector3.new(2, 2, 2), Vector3.new(0, 1.2, 0), red, PLASTIC)
	add(Vector3.new(2.1, 0.2, 2.1), Vector3.new(0, 2.3, 0), yellow, PLASTIC)

	for _, x in {-1, 1} do
		rod(0.2, 0.6, Vector3.new(x * 1.05, 0.3, -0.7), dark, PLASTIC)
	end

	add(Vector3.new(1.9, 1.8, 1.9), Vector3.new(0, 3.3, 0), Color3.fromRGB(230, 245, 255), GLASS).Transparency = 0.6

	for index = 1, 18 do
		ball(0.35, Vector3.new(math.sin(index * 2.1) * 0.6, 2.6 + (index % 3) * 0.25, math.cos(index * 1.7) * 0.6), if index % 4 == 0 then yellow else cream, FABRIC)
	end

	add(Vector3.new(2.1, 0.5, 2.1), Vector3.new(0, 4.45, 0), red, PLASTIC)
	wedge(Vector3.new(2.1, 0.5, 1.05), Vector3.new(0, 4.95, -0.525), yellow, PLASTIC)
	wedge(Vector3.new(2.1, 0.5, 1.05), Vector3.new(0, 4.95, 0.525), yellow, PLASTIC, CFrame.Angles(0, math.rad(180), 0))
end)

item('VendingMachine', 3, 2, 7, function()
	add(Vector3.new(3, 7, 2), Vector3.new(0, 3.5, 0), blue, PLASTIC)
	add(Vector3.new(1.9, 4.6, 0.1), Vector3.new(-0.4, 4.2, -1), Color3.fromRGB(220, 240, 255), GLASS).Transparency = 0.4

	for row = 0, 3 do
		add(Vector3.new(1.8, 0.08, 0.6), Vector3.new(-0.4, 2.3 + row * 1.1, -0.7), steel, METAL)

		for slot = 0, 3 do
			add(Vector3.new(0.3, 0.6, 0.3), Vector3.new(-1.1 + slot * 0.45, 2.65 + row * 1.1, -0.7), rainbow[(row * 4 + slot) % #rainbow + 1], PLASTIC)
		end
	end

	add(Vector3.new(0.7, 2, 0.1), Vector3.new(1.1, 4.5, -1), dark, PLASTIC)

	for key = 0, 5 do
		add(Vector3.new(0.15, 0.15, 0.05), Vector3.new(0.95 + (key % 2) * 0.3, 4.9 - math.floor(key / 2) * 0.3, -1.06), white, PLASTIC)
	end

	add(Vector3.new(1.9, 0.7, 0.1), Vector3.new(-0.4, 1, -1.01), dark, PLASTIC)
	add(Vector3.new(3.05, 0.6, 2.05), Vector3.new(0, 6.7, 0), red, PLASTIC)
end)

item('CampingTent', 5, 5, 4, function()
	wedge(Vector3.new(4.6, 3.6, 2.3), Vector3.new(0, 1.8, -1.15), orange, FABRIC, CFrame.Angles(0, math.rad(180), 0))
	wedge(Vector3.new(4.6, 3.6, 2.3), Vector3.new(0, 1.8, 1.15), orange, FABRIC)
	add(Vector3.new(0.1, 3.4, 3.6), Vector3.new(2.3, 1.6, 0), Color3.fromRGB(255, 190, 110), FABRIC).Transparency = 0.2
	wedge(Vector3.new(0.12, 1.6, 0.9), Vector3.new(-2.35, 0.8, -0.45), Color3.fromRGB(255, 190, 110), FABRIC, CFrame.Angles(0, math.rad(180), 0))
	wedge(Vector3.new(0.12, 1.6, 0.9), Vector3.new(-2.35, 0.8, 0.45), Color3.fromRGB(255, 190, 110), FABRIC)
	add(Vector3.new(0.15, 3.8, 0.15), Vector3.new(-2.4, 1.9, 0), grey, METAL)
	add(Vector3.new(0.15, 3.8, 0.15), Vector3.new(2.4, 1.9, 0), grey, METAL)
	add(Vector3.new(4.8, 0.15, 0.15), Vector3.new(0, 3.65, 0), grey, METAL)
	blob(Vector3.new(1.4, 0.5, 2.4), Vector3.new(0, 0.25, 0), blue, FABRIC)
	add(Vector3.new(0.8, 0.8, 0.1), Vector3.new(2.36, 3.2, 0), yellow, FABRIC)
end)

item('CarBed', 4, 7, 3, function()
	add(Vector3.new(4, 1.4, 7), Vector3.new(0, 0.9, 0), red, PLASTIC)
	add(Vector3.new(3.4, 0.7, 5), Vector3.new(0, 1.75, 0.4), white, FABRIC)
	blob(Vector3.new(2.4, 0.5, 1.2), Vector3.new(0, 2.25, 2.3), white, FABRIC)
	add(Vector3.new(3.3, 0.3, 3.4), Vector3.new(0, 2.15, -0.3), blue, FABRIC)
	wedge(Vector3.new(4, 0.9, 1.4), Vector3.new(0, 2.05, -2.8), red, PLASTIC)
	add(Vector3.new(3.4, 0.9, 0.1), Vector3.new(0, 2.25, -2.15), Color3.fromRGB(170, 220, 255), GLASS, Enum.PartType.Block, CFrame.Angles(math.rad(-40), 0, 0)).Transparency = 0.3
	add(Vector3.new(4.4, 0.25, 1), Vector3.new(0, 2.6, 3.3), dark, PLASTIC)

	for _, z in {-2.4, 2.1} do
		for _, x in {-1, 1} do
			rod(0.5, 1.6, Vector3.new(x * 2.05, 0.8, z), dark, PLASTIC)
			rod(0.52, 0.8, Vector3.new(x * 2.05, 0.8, z), steel, METAL)
		end
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.6, 0.35, 0.1), Vector3.new(x * 1.3, 1.2, -3.51), yellow, NEON)
	end

	add(Vector3.new(0.1, 0.9, 0.9), Vector3.new(2.01, 1.1, 0), white, PLASTIC)
	add(Vector3.new(0.1, 0.9, 0.9), Vector3.new(-2.01, 1.1, 0), white, PLASTIC)
end)

item('CanopyBed', 5, 7, 8, function()
	add(Vector3.new(5, 1, 7), Vector3.new(0, 0.9, 0), white, WOOD)
	add(Vector3.new(4.6, 0.8, 6.6), Vector3.new(0, 1.8, 0), Color3.fromRGB(255, 220, 235), FABRIC)
	add(Vector3.new(4.7, 0.3, 4.2), Vector3.new(0, 2.25, -1), pink, FABRIC)

	for _, x in {-1, 1} do
		blob(Vector3.new(1.6, 0.6, 1), Vector3.new(x * 1.1, 2.45, 2.6), white, FABRIC)
	end

	add(Vector3.new(5, 2.4, 0.4), Vector3.new(0, 2.6, 3.3), white, WOOD)

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.35, 7.6, 0.35), Vector3.new(x * 2.3, 3.8, z * 3.3), white, WOOD)
			ball(0.5, Vector3.new(x * 2.3, 7.75, z * 3.3), gold, METAL)
			add(Vector3.new(0.6, 5, 0.3), Vector3.new(x * 2.2, 5, z * 3.1), Color3.fromRGB(255, 190, 220), FABRIC).Transparency = 0.25
		end
	end

	add(Vector3.new(5, 0.25, 7), Vector3.new(0, 7.5, 0), pink, FABRIC).Transparency = 0.15

	for x = -2, 2 do
		ball(0.4, Vector3.new(x, 7.2, -3.45), if x % 2 == 0 then yellow else white, NEON)
	end
end)

item('HamsterCage', 3, 2, 3, function()
	add(Vector3.new(3, 0.6, 2), Vector3.new(0, 0.3, 0), teal, PLASTIC)
	add(Vector3.new(2.8, 0.2, 1.8), Vector3.new(0, 0.62, 0), Color3.fromRGB(240, 220, 160), FABRIC)

	for x = -1.4, 1.4, 0.35 do
		for _, z in {-0.95, 0.95} do
			add(Vector3.new(0.05, 2, 0.05), Vector3.new(x, 1.6, z), steel, METAL)
		end
	end

	for z = -0.95, 0.95, 0.38 do
		for _, x in {-1.45, 1.45} do
			add(Vector3.new(0.05, 2, 0.05), Vector3.new(x, 1.6, z), steel, METAL)
		end
	end

	add(Vector3.new(3, 0.3, 2), Vector3.new(0, 2.7, 0), teal, PLASTIC)
	rod(0.3, 1.5, Vector3.new(-0.6, 1.5, 0), yellow, PLASTIC, CFrame.Angles(0, math.rad(90), 0))
	rod(0.32, 1.2, Vector3.new(-0.6, 1.5, 0), Color3.fromRGB(255, 240, 180), PLASTIC, CFrame.Angles(0, math.rad(90), 0))
	blob(Vector3.new(0.6, 0.45, 0.45), Vector3.new(0.8, 0.95, 0.2), fur, FABRIC)
	ball(0.1, Vector3.new(1.05, 1.05, 0.1), dark, PLASTIC)
	ball(0.1, Vector3.new(1.05, 1.05, 0.3), dark, PLASTIC)
	cyl(0.3, 0.15, Vector3.new(0.6, 0.78, -0.6), blue, PLASTIC)
end)

item('CoffeeMachine', 2, 2, 2, function()
	add(Vector3.new(1.4, 1.8, 1.4), Vector3.new(0, 0.9, 0.2), dark, METAL)
	add(Vector3.new(1.4, 0.4, 1.6), Vector3.new(0, 1.6, -0.1), steel, METAL)
	add(Vector3.new(1, 0.1, 0.6), Vector3.new(0, 0.1, -0.6), steel, METAL)
	cyl(0.35, 0.4, Vector3.new(0, 0.35, -0.6), white, PLASTIC)
	cyl(0.25, 0.4, Vector3.new(0, 1.2, -0.6), dark, METAL)
	add(Vector3.new(0.4, 0.2, 0.05), Vector3.new(0.3, 1.6, -0.91), green, NEON)
	add(Vector3.new(0.1, 0.4, 0.1), Vector3.new(-0.45, 1.5, -0.95), red, PLASTIC)
end)

item('PizzaOven', 4, 3, 5, function()
	add(Vector3.new(4, 2, 3), Vector3.new(0, 1, 0), Color3.fromRGB(150, 150, 155), Enum.Material.Cobblestone)
	blob(Vector3.new(3.8, 3, 2.8), Vector3.new(0, 2, 0), clay, BRICK)
	add(Vector3.new(1.4, 1, 0.4), Vector3.new(0, 2.5, -1.3), dark, PLASTIC)
	local fire = blob(Vector3.new(1, 0.5, 0.2), Vector3.new(0, 2.25, -1.2), orange, NEON)
	glow(fire, orange, 8)
	cyl(0.6, 1.4, Vector3.new(0.9, 4, 0.4), grey, METAL)
	add(Vector3.new(0.3, 0.1, 2), Vector3.new(1.6, 2.1, -1.4), lightWood, WOOD)
	cyl(0.9, 0.08, Vector3.new(1.6, 2.15, -2.2), Color3.fromRGB(240, 200, 120), PLASTIC)
	ball(0.15, Vector3.new(1.4, 2.2, -2.2), red, PLASTIC)
	ball(0.15, Vector3.new(1.75, 2.2, -2.1), red, PLASTIC)
end)

item('WaterCooler', 1, 1, 4, function()
	add(Vector3.new(1, 2.6, 1), Vector3.new(0, 1.3, 0), white, PLASTIC)
	cyl(0.9, 1.3, Vector3.new(0, 3.25, 0), water, GLASS).Transparency = 0.35
	cyl(0.5, 0.15, Vector3.new(0, 3.95, 0), blue, PLASTIC)
	add(Vector3.new(0.15, 0.15, 0.2), Vector3.new(-0.2, 2, -0.55), blue, PLASTIC)
	add(Vector3.new(0.15, 0.15, 0.2), Vector3.new(0.2, 2, -0.55), red, PLASTIC)
	add(Vector3.new(0.7, 0.1, 0.4), Vector3.new(0, 1.55, -0.6), grey, PLASTIC)
end)

item('FruitBowl', 2, 2, 1, function()
	cyl(1.6, 0.15, Vector3.new(0, 0.1, 0), lightWood, WOOD)
	blob(Vector3.new(1.8, 0.7, 1.8), Vector3.new(0, 0.35, 0), lightWood, WOOD)
	ball(0.5, Vector3.new(-0.35, 0.7, 0), red, PLASTIC)
	ball(0.5, Vector3.new(0.3, 0.7, 0.25), orange, PLASTIC)
	ball(0.45, Vector3.new(0.1, 0.75, -0.35), green, PLASTIC)
	blob(Vector3.new(1, 0.3, 0.35), Vector3.new(0, 0.95, 0.1), yellow, PLASTIC, CFrame.Angles(0, math.rad(30), math.rad(15)))

	for index = 0, 4 do
		ball(0.18, Vector3.new(-0.5 + index * 0.06, 0.8 + (index % 2) * 0.12, -0.45 + index * 0.05), purple, PLASTIC)
	end
end)

item('Vanity', 4, 2, 7, function()
	add(Vector3.new(4, 2.8, 2), Vector3.new(0, 1.4, 0), white, WOOD)
	add(Vector3.new(4.2, 0.2, 2.2), Vector3.new(0, 2.9, 0), Color3.fromRGB(230, 230, 235), MARBLE)
	blob(Vector3.new(1.6, 0.3, 1.1), Vector3.new(0, 2.92, -0.1), water, GLASS)
	rod(0.6, 0.12, Vector3.new(0, 3.3, 0.55), steel, METAL, CFrame.Angles(0, math.rad(90), 0))

	for _, x in {-1, 1} do
		add(Vector3.new(1.8, 2.4, 0.1), Vector3.new(x * 1, 1.4, -1.01), Color3.fromRGB(235, 235, 240), WOOD)
		knob(Vector3.new(x * 0.25, 1.6, -1.1))
	end

	add(Vector3.new(3, 3.2, 0.2), Vector3.new(0, 4.9, 0.8), Color3.fromRGB(215, 240, 255), GLASS).Reflectance = 0.4
	add(Vector3.new(3.3, 3.5, 0.15), Vector3.new(0, 4.9, 0.92), gold, METAL)

	for x = -1.2, 1.2, 0.8 do
		local bulb = ball(0.35, Vector3.new(x, 6.75, 0.75), Color3.fromRGB(255, 245, 200), NEON)

		if x == 0.4 then
			glow(bulb, Color3.fromRGB(255, 240, 200), 8)
		end
	end

	cyl(0.3, 0.6, Vector3.new(1.5, 3.3, 0.4), pink, PLASTIC)
end)

item('LaundryBasket', 2, 2, 2, function()
	cyl(1.7, 1.6, Vector3.new(0, 0.8, 0), Color3.fromRGB(230, 210, 170), FABRIC)
	cyl(1.5, 1.62, Vector3.new(0, 0.82, 0), Color3.fromRGB(205, 180, 135), FABRIC)
	blob(Vector3.new(1.2, 0.6, 1.2), Vector3.new(0, 1.6, 0), blue, FABRIC)
	blob(Vector3.new(0.8, 0.4, 0.5), Vector3.new(0.3, 1.85, -0.2), pink, FABRIC)
	blob(Vector3.new(0.6, 0.3, 0.9), Vector3.new(-0.4, 1.8, 0.3), yellow, FABRIC)
	add(Vector3.new(0.25, 0.9, 0.15), Vector3.new(0.75, 1.6, -0.5), green, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, math.rad(-20)))
end)

item('HotTub', 6, 6, 2, function()
	add(Vector3.new(6, 1.8, 6), Vector3.new(0, 0.9, 0), wood, WOOD)
	add(Vector3.new(5.2, 0.2, 5.2), Vector3.new(0, 1.55, 0), water, GLASS).Transparency = 0.15
	add(Vector3.new(5.2, 0.05, 5.2), Vector3.new(0, 1.68, 0), Color3.fromRGB(200, 245, 255), NEON).Transparency = 0.7

	for index = 1, 14 do
		ball(0.25 + (index % 3) * 0.1, Vector3.new(math.sin(index * 1.9) * 2, 1.75, math.cos(index * 2.7) * 2), white, GLASS).Transparency = 0.4
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.4, 0.1, 6), Vector3.new(x * 2.8, 1.82, 0), darkWood, WOOD)
		add(Vector3.new(6, 0.1, 0.4), Vector3.new(0, 1.82, x * 2.8), darkWood, WOOD)
	end

	add(Vector3.new(1.5, 0.6, 1), Vector3.new(0, 0.3, -3.4), darkWood, WOOD)
	blob(Vector3.new(0.6, 0.5, 0.6), Vector3.new(1.6, 1.85, 1.4), yellow, PLASTIC)
	ball(0.35, Vector3.new(1.75, 2.15, 1.25), yellow, PLASTIC)
	add(Vector3.new(0.15, 0.08, 0.2), Vector3.new(1.85, 2.13, 1.1), orange, PLASTIC)
end)

item('BunnyHutch', 4, 3, 3, function()
	legs(4, 3, 0.8, darkWood, 0.3)
	add(Vector3.new(4, 1.8, 3), Vector3.new(0, 1.7, 0), wood, WOOD)
	add(Vector3.new(2.2, 1.4, 0.1), Vector3.new(-0.7, 1.7, -1.51), steel, METAL).Transparency = 0.5
	add(Vector3.new(1.2, 1.4, 0.1), Vector3.new(1.3, 1.7, -1.51), lightWood, WOOD)
	wedge(Vector3.new(4.4, 0.8, 1.7), Vector3.new(0, 3, -0.85), red, WOOD, CFrame.Angles(0, math.rad(180), 0))
	wedge(Vector3.new(4.4, 0.8, 1.7), Vector3.new(0, 3, 0.85), red, WOOD)
	blob(Vector3.new(0.9, 0.7, 0.8), Vector3.new(-0.9, 1.25, -1), white, FABRIC)
	ball(0.55, Vector3.new(-0.9, 1.65, -1.25), white, FABRIC)
	blob(Vector3.new(0.18, 0.6, 0.12), Vector3.new(-1, 2.1, -1.25), white, FABRIC)
	blob(Vector3.new(0.18, 0.6, 0.12), Vector3.new(-0.8, 2.1, -1.25), white, FABRIC)
	ball(0.1, Vector3.new(-1, 1.7, -1.5), dark, PLASTIC)
	ball(0.1, Vector3.new(-0.8, 1.7, -1.5), dark, PLASTIC)
	ball(0.1, Vector3.new(-0.9, 1.6, -1.53), pink, PLASTIC)
	add(Vector3.new(0.12, 0.5, 0.12), Vector3.new(0.2, 1.05, -1.2), orange, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(70)))
end)

item('BirdBath', 2, 2, 3, function()
	cyl(1.4, 0.4, Vector3.new(0, 0.2, 0), Color3.fromRGB(205, 205, 200), Enum.Material.Concrete)
	cyl(0.5, 1.8, Vector3.new(0, 1.3, 0), Color3.fromRGB(205, 205, 200), Enum.Material.Concrete)
	cyl(2, 0.4, Vector3.new(0, 2.35, 0), Color3.fromRGB(205, 205, 200), Enum.Material.Concrete)
	cyl(1.6, 0.1, Vector3.new(0, 2.56, 0), water, GLASS)
	blob(Vector3.new(0.5, 0.35, 0.3), Vector3.new(0.65, 2.75, 0), blue, PLASTIC)
	ball(0.25, Vector3.new(0.9, 2.9, 0), blue, PLASTIC)
	wedge(Vector3.new(0.05, 0.08, 0.15), Vector3.new(1.05, 2.9, 0), orange, PLASTIC, CFrame.Angles(0, math.rad(-90), 0))
	ball(0.06, Vector3.new(0.95, 2.95, -0.1), dark, PLASTIC)
end)

item('LemonadeStand', 4, 2, 6, function()
	add(Vector3.new(4, 2.6, 2), Vector3.new(0, 1.3, 0), white, WOOD)

	for x = -1.5, 1.5, 1 do
		add(Vector3.new(0.9, 2.5, 0.05), Vector3.new(x, 1.3, -1.01), if x % 2 == 0.5 then yellow else white, WOOD)
	end

	add(Vector3.new(4.2, 0.2, 2.2), Vector3.new(0, 2.7, 0), lightWood, WOOD)
	cyl(0.9, 1.1, Vector3.new(-1, 3.35, 0), Color3.fromRGB(255, 240, 150), GLASS).Transparency = 0.3
	ball(0.4, Vector3.new(-1, 3.6, 0), yellow, PLASTIC)

	for index = 0, 2 do
		cyl(0.4, 0.5, Vector3.new(0.3 + index * 0.5, 3.05, -0.4), yellow, GLASS).Transparency = 0.2
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.2, 3.2, 0.2), Vector3.new(x * 1.9, 4.2, 0.9), white, WOOD)
	end

	add(Vector3.new(4.2, 0.8, 0.2), Vector3.new(0, 5.5, 0.9), yellow, WOOD)
	add(Vector3.new(4.4, 0.3, 2.4), Vector3.new(0, 5.95, 0.1), red, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-15), 0, 0))
	add(Vector3.new(4.4, 0.31, 0.5), Vector3.new(0, 5.96, -0.5), white, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-15), 0, 0))
end)

item('Sandbox', 5, 5, 1, function()
	for _, x in {-1, 1} do
		add(Vector3.new(0.4, 0.8, 5), Vector3.new(x * 2.3, 0.4, 0), red, WOOD)
		add(Vector3.new(5, 0.8, 0.4), Vector3.new(0, 0.4, x * 2.3), blue, WOOD)
	end

	add(Vector3.new(4.2, 0.5, 4.2), Vector3.new(0, 0.3, 0), Color3.fromRGB(240, 215, 150), Enum.Material.Sand)
	blob(Vector3.new(1.6, 0.8, 1.6), Vector3.new(-0.8, 0.6, 0.7), Color3.fromRGB(240, 215, 150), Enum.Material.Sand)
	cyl(0.6, 0.7, Vector3.new(1, 0.9, -0.8), yellow, PLASTIC)
	add(Vector3.new(0.1, 0.5, 0.1), Vector3.new(1, 1.4, -0.8), yellow, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(60)))
	add(Vector3.new(0.4, 0.05, 0.5), Vector3.new(0.4, 0.58, 0.5), green, PLASTIC)
	add(Vector3.new(0.08, 0.08, 0.8), Vector3.new(0.4, 0.65, 0.05), green, PLASTIC)
	add(Vector3.new(0.4, 0.9, 0.4), Vector3.new(-0.8, 1.3, 0.7), Color3.fromRGB(225, 195, 130), Enum.Material.Sand)
end)

item('BasketballHoop', 3, 3, 10, function()
	cyl(2.4, 0.6, Vector3.new(0, 0.3, 0.6), dark, PLASTIC)
	add(Vector3.new(0.35, 8.8, 0.35), Vector3.new(0, 4.6, 0.8), grey, METAL)
	add(Vector3.new(0.3, 0.3, 1.2), Vector3.new(0, 8.6, 0.2), grey, METAL)
	add(Vector3.new(3, 2, 0.15), Vector3.new(0, 9, -0.4), white, GLASS).Transparency = 0.2
	add(Vector3.new(1.2, 0.9, 0.16), Vector3.new(0, 8.6, -0.41), red, PLASTIC)
	add(Vector3.new(1, 0.7, 0.17), Vector3.new(0, 8.6, -0.42), white, PLASTIC)
	cyl(1.1, 0.08, Vector3.new(0, 8.1, -1), orange, METAL)

	for index = 1, 8 do
		local angle = index / 8 * math.pi * 2

		add(Vector3.new(0.04, 0.8, 0.04), Vector3.new(math.cos(angle) * 0.45, 7.7, -1 + math.sin(angle) * 0.45), white, FABRIC)
	end

	ball(1, Vector3.new(0.8, 0.5, -0.9), orange, FABRIC)
end)

print('Furniture v3 built!', #folder:GetChildren())
