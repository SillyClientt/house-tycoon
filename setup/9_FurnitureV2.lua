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
local skin = Color3.fromRGB(255, 220, 180)

local rainbow = {red, orange, yellow, green, blue, purple, pink, teal}

item('Sofa', 7, 3, 3.5, function()
	add(Vector3.new(7, 0.9, 3), Vector3.new(0, 0.75, 0), teal, FABRIC)
	add(Vector3.new(7, 2.2, 0.8), Vector3.new(0, 2.2, 1.1), teal, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.8, 1.4, 3), Vector3.new(x * 3.1, 1.6, 0), teal, FABRIC)
		rod(3, 0.9, Vector3.new(x * 3.1, 2.3, 0), teal, FABRIC, CFrame.Angles(0, math.rad(90), 0))

		for _, z in {-1, 1} do
			add(Vector3.new(0.3, 0.3, 0.3), Vector3.new(x * 3.2, 0.15, z * 1.2), darkWood, WOOD)
		end
	end

	for index = -1, 1 do
		add(Vector3.new(1.75, 0.55, 2.1), Vector3.new(index * 1.8, 1.45, -0.3), mint, FABRIC)
		add(Vector3.new(1.75, 1.5, 0.5), Vector3.new(index * 1.8, 2.35, 0.55), mint, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-8), 0, 0))
	end

	add(Vector3.new(1, 1, 0.4), Vector3.new(-2.3, 2.1, 0.2), yellow, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-15), 0, math.rad(20)))
	add(Vector3.new(1, 1, 0.4), Vector3.new(2.3, 2.1, 0.2), pink, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-15), 0, math.rad(-20)))
end)

item('Armchair', 3, 3, 3.5, function()
	add(Vector3.new(3, 0.9, 3), Vector3.new(0, 0.75, 0), pink, FABRIC)
	add(Vector3.new(1.6, 0.55, 2.1), Vector3.new(0, 1.45, -0.3), Color3.fromRGB(255, 180, 210), FABRIC)
	add(Vector3.new(3, 2.3, 0.7), Vector3.new(0, 2.25, 1.15), pink, FABRIC)
	rod(3, 0.8, Vector3.new(0, 3.4, 1.15), pink, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.7, 1.3, 3), Vector3.new(x * 1.15, 1.6, 0), pink, FABRIC)
		rod(3, 0.75, Vector3.new(x * 1.15, 2.25, 0), pink, FABRIC, CFrame.Angles(0, math.rad(90), 0))

		for _, z in {-1, 1} do
			add(Vector3.new(0.25, 0.3, 0.25), Vector3.new(x * 1.2, 0.15, z * 1.2), darkWood, WOOD)
		end
	end

	add(Vector3.new(0.9, 0.9, 0.35), Vector3.new(0, 2.1, 0.6), yellow, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-12), 0, math.rad(45)))
end)

item('CoffeeTable', 4, 2, 1.6, function()
	add(Vector3.new(4, 0.25, 2), Vector3.new(0, 1.47, 0), lightWood, WOOD)
	add(Vector3.new(3.6, 0.15, 1.6), Vector3.new(0, 0.4, 0), lightWood, WOOD)
	legs(4, 2, 1.35, darkWood, 0.25)
	add(Vector3.new(1, 0.08, 0.8), Vector3.new(-0.9, 1.63, 0.1), red, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(12), 0))
	add(Vector3.new(1, 0.08, 0.8), Vector3.new(-0.85, 1.71, 0.05), blue, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(-6), 0))
	cyl(0.35, 0.4, Vector3.new(1, 1.8, -0.2), white, PLASTIC)
	cyl(0.25, 0.05, Vector3.new(1, 1.98, -0.2), darkWood, PLASTIC)
end)

item('TV', 5, 2, 4.5, function()
	add(Vector3.new(5, 1.3, 1.6), Vector3.new(0, 0.75, -0.1), wood, WOOD)
	add(Vector3.new(5.1, 0.12, 1.7), Vector3.new(0, 1.45, -0.1), darkWood, WOOD)

	for _, x in {-1, 1} do
		add(Vector3.new(2.3, 1, 0.08), Vector3.new(x * 1.2, 0.75, -0.92), lightWood, WOOD)
		knob(Vector3.new(x * 0.3, 0.75, -1))
		add(Vector3.new(0.2, 0.1, 0.2), Vector3.new(x * 2.3, 0.05, 0.4), dark, METAL)
	end

	add(Vector3.new(0.4, 0.8, 0.4), Vector3.new(0, 1.9, 0.3), dark, METAL)
	add(Vector3.new(4.8, 2.8, 0.25), Vector3.new(0, 3.2, 0.3), dark)
	add(Vector3.new(4.5, 2.5, 0.05), Vector3.new(0, 3.2, 0.15), Color3.fromRGB(120, 210, 255), NEON)
	add(Vector3.new(4.5, 0.7, 0.05), Vector3.new(0, 2.3, 0.13), Color3.fromRGB(120, 220, 90), NEON)
	add(Vector3.new(0.7, 0.7, 0.05), Vector3.new(1.4, 3.9, 0.12), yellow, NEON, Enum.PartType.Cylinder, CFrame.Angles(0, math.rad(90), 0))
	add(Vector3.new(0.6, 0.6, 0.05), Vector3.new(-1, 2.95, 0.11), pink, NEON)
	add(Vector3.new(1.3, 0.25, 0.4), Vector3.new(-1.5, 1.65, -0.4), dark)
	add(Vector3.new(0.9, 0.35, 0.7), Vector3.new(1.5, 1.7, -0.3), white)
	add(Vector3.new(0.5, 0.04, 0.04), Vector3.new(1.5, 1.88, -0.66), Color3.fromRGB(90, 255, 200), NEON)
end)

item('Bookshelf', 4, 2, 6, function()
	add(Vector3.new(4, 6, 0.2), Vector3.new(0, 3, 0.9), darkWood, WOOD)

	for _, x in {-1, 1} do
		add(Vector3.new(0.3, 6, 2), Vector3.new(x * 1.85, 3, 0), wood, WOOD)
	end

	add(Vector3.new(4.2, 0.3, 2.2), Vector3.new(0, 6.05, 0), wood, WOOD)

	local random = Random.new(7)

	for shelf = 0, 3 do
		local y = 0.15 + shelf * 1.9

		add(Vector3.new(3.4, 0.2, 1.9), Vector3.new(0, y, 0), wood, WOOD)

		if shelf < 3 then
			local x = -1.55

			while x < 1.3 do
				local width = random:NextNumber(0.2, 0.35)
				local height = random:NextNumber(0.9, 1.5)
				local tilt = if random:NextNumber() < 0.15 then math.rad(12) else 0

				add(Vector3.new(width, height, 1.2), Vector3.new(x + width / 2, y + 0.1 + height / 2, 0.1), rainbow[random:NextInteger(1, #rainbow)], PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, tilt))
				x += width + 0.04
			end
		end
	end

	ball(0.9, Vector3.new(-1, 6.65, 0), blue, PLASTIC)
	add(Vector3.new(0.1, 0.4, 0.1), Vector3.new(-1, 6.25, 0), gold, METAL)
	cyl(0.6, 0.5, Vector3.new(1, 6.45, 0), clay, PLASTIC)
	ball(0.8, Vector3.new(1, 6.95, 0), leaf, GRASS)
end)

item('Rug', 6, 6, 0.2, function()
	local colors = {Color3.fromRGB(255, 160, 90), cream, Color3.fromRGB(255, 120, 150), cream, Color3.fromRGB(120, 200, 255)}

	for index, color in colors do
		local size = 6 - (index - 1) * 1.1

		cyl(size, 0.06 + index * 0.02, Vector3.new(0, 0.03 + index * 0.01, 0), color, FABRIC)
	end
end)

item('FloorLamp', 2, 2, 6, function()
	cyl(1.5, 0.2, Vector3.new(0, 0.1, 0), dark, METAL)
	cyl(0.18, 4.6, Vector3.new(0, 2.4, 0), gold, METAL)
	cyl(1.7, 1.3, Vector3.new(0, 5.15, 0), cream, FABRIC)
	cyl(1.75, 0.1, Vector3.new(0, 4.5, 0), gold, METAL)
	cyl(1.75, 0.1, Vector3.new(0, 5.8, 0), gold, METAL)
	glow(ball(0.6, Vector3.new(0, 4.6, 0), Color3.fromRGB(255, 240, 180), NEON), Color3.fromRGB(255, 220, 160), 14)
	add(Vector3.new(0.06, 0.8, 0.06), Vector3.new(0.35, 4.1, 0), dark)
	ball(0.15, Vector3.new(0.35, 3.65, 0), gold, METAL)
end)

item('Plant', 2, 2, 3.5, function()
	cyl(1.3, 1.2, Vector3.new(0, 0.6, 0), clay, PLASTIC)
	cyl(1.5, 0.25, Vector3.new(0, 1.25, 0), Color3.fromRGB(225, 125, 80), PLASTIC)
	cyl(1.2, 0.1, Vector3.new(0, 1.3, 0), darkWood, GRASS)
	cyl(0.15, 1, Vector3.new(0, 1.8, 0), Color3.fromRGB(90, 130, 60), WOOD)

	for index = 1, 6 do
		local angle = index / 6 * math.pi * 2

		add(Vector3.new(0.9, 0.12, 0.45), Vector3.new(math.cos(angle) * 0.45, 2 + (index % 2) * 0.4, math.sin(angle) * 0.45), leaf, GRASS, Enum.PartType.Block, CFrame.Angles(0, -angle, math.rad(25)))
	end

	ball(1.1, Vector3.new(0, 2.9, 0), Color3.fromRGB(90, 190, 80), GRASS)
end)

item('Bed', 4, 7, 3.5, function()
	add(Vector3.new(4, 1, 7), Vector3.new(0, 0.7, 0), wood, WOOD)
	add(Vector3.new(3.7, 0.7, 6.6), Vector3.new(0, 1.55, 0.05), white, FABRIC)
	add(Vector3.new(3.85, 0.35, 4.6), Vector3.new(0, 1.95, -1), blue, FABRIC)
	add(Vector3.new(3.85, 0.25, 0.6), Vector3.new(0, 2.15, 1.3), white, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.1, 0.7, 4.6), Vector3.new(x * 1.92, 1.65, -1), blue, FABRIC)
		add(Vector3.new(1.5, 0.45, 1), Vector3.new(x * 0.85, 2.15, 2.55), cream, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-12), 0, 0))

		for _, z in {-1, 1} do
			add(Vector3.new(0.35, 0.3, 0.35), Vector3.new(x * 1.8, 0.15, z * 3.3), darkWood, WOOD)
		end
	end

	add(Vector3.new(4, 2.4, 0.35), Vector3.new(0, 2.2, 3.35), wood, WOOD)
	rod(4, 0.9, Vector3.new(0, 3.4, 3.35), wood, WOOD)
	add(Vector3.new(4, 1.3, 0.3), Vector3.new(0, 1.3, -3.35), wood, WOOD)

	for index = -1, 1 do
		ball(0.35, Vector3.new(index * 1.1, 2, -1.8 + index * 0.6), yellow, FABRIC)
	end
end)

item('BunkBed', 4, 7, 7.5, function()
	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.35, 7.5, 0.35), Vector3.new(x * 1.8, 3.75, z * 3.3), wood, WOOD)
		end
	end

	for index, level in {0.9, 4.6} do
		local blanket = if index == 1 then green else orange

		add(Vector3.new(3.4, 0.4, 6.4), Vector3.new(0, level, 0), lightWood, WOOD)
		add(Vector3.new(3.3, 0.5, 6.3), Vector3.new(0, level + 0.45, 0), white, FABRIC)
		add(Vector3.new(3.4, 0.25, 4.2), Vector3.new(0, level + 0.8, -1), blanket, FABRIC)
		add(Vector3.new(1.6, 0.4, 0.9), Vector3.new(0, level + 0.9, 2.4), cream, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
	end

	for _, z in {-1, 1} do
		add(Vector3.new(3.4, 0.25, 0.2), Vector3.new(0, 6.3, z * 3.3), lightWood, WOOD)
	end

	add(Vector3.new(0.2, 0.25, 5), Vector3.new(-1.8, 6.1, 0.5), lightWood, WOOD)
	add(Vector3.new(0.2, 0.25, 5), Vector3.new(-1.8, 5.6, 0.5), lightWood, WOOD)

	for rung = 1, 5 do
		add(Vector3.new(0.15, 0.15, 1.1), Vector3.new(1.95, rung * 1.1, -2.4), red, PLASTIC)
	end

	for _, z in {-2.9, -1.9} do
		add(Vector3.new(0.15, 6, 0.15), Vector3.new(1.95, 3.2, z), red, PLASTIC)
	end

	add(Vector3.new(1, 0.7, 0.1), Vector3.new(0, 7.2, 3.4), yellow, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(5)))
end)

item('Nightstand', 2, 2, 2, function()
	add(Vector3.new(1.8, 1.7, 1.8), Vector3.new(0, 0.95, 0), lightWood, WOOD)
	legs(1.8, 1.8, 0.2, darkWood, 0.2)
	add(Vector3.new(1.6, 0.6, 0.08), Vector3.new(0, 1.35, -0.92), wood, WOOD)
	add(Vector3.new(1.6, 0.6, 0.08), Vector3.new(0, 0.6, -0.92), wood, WOOD)
	knob(Vector3.new(0, 1.35, -1))
	knob(Vector3.new(0, 0.6, -1))
	cyl(0.5, 0.15, Vector3.new(-0.4, 1.87, 0.3), dark, METAL)
	cyl(0.08, 0.6, Vector3.new(-0.4, 2.2, 0.3), dark, METAL)
	glow(cyl(0.7, 0.5, Vector3.new(-0.4, 2.65, 0.3), Color3.fromRGB(255, 230, 170), NEON), Color3.fromRGB(255, 210, 150), 10)
	add(Vector3.new(0.55, 0.45, 0.25), Vector3.new(0.45, 2.05, -0.2), red, PLASTIC)
	add(Vector3.new(0.4, 0.3, 0.02), Vector3.new(0.45, 2.05, -0.33), Color3.fromRGB(120, 255, 140), NEON)
	ball(0.2, Vector3.new(0.3, 2.35, -0.2), steel, METAL)
	ball(0.2, Vector3.new(0.6, 2.35, -0.2), steel, METAL)
end)

item('Dresser', 4, 2, 3.5, function()
	add(Vector3.new(4, 2.9, 1.8), Vector3.new(0, 1.75, 0.05), Color3.fromRGB(250, 220, 230), WOOD)
	add(Vector3.new(4.2, 0.15, 2), Vector3.new(0, 3.25, 0.05), white, WOOD)
	legs(3.8, 1.6, 0.3, darkWood, 0.25)

	for row = 0, 2 do
		for _, x in {-1, 1} do
			add(Vector3.new(1.8, 0.8, 0.08), Vector3.new(x * 0.95, 0.75 + row * 0.95, -0.88), Color3.fromRGB(255, 190, 215), WOOD)
			knob(Vector3.new(x * 0.95, 0.75 + row * 0.95, -0.96))
		end
	end

	add(Vector3.new(0.8, 0.5, 0.6), Vector3.new(-1.2, 3.58, 0.1), purple, PLASTIC)
	add(Vector3.new(0.85, 0.12, 0.65), Vector3.new(-1.2, 3.9, 0.1), gold, METAL)
	cyl(0.4, 0.7, Vector3.new(1.2, 3.67, 0.2), white, GLASS).Transparency = 0.3
	ball(0.35, Vector3.new(1.2, 4.15, 0.2), pink, FABRIC)
end)

item('Wardrobe', 4, 2, 7, function()
	add(Vector3.new(4, 6.4, 1.9), Vector3.new(0, 3.5, 0), wood, WOOD)
	add(Vector3.new(4.3, 0.35, 2.1), Vector3.new(0, 6.85, 0), darkWood, WOOD)
	legs(3.8, 1.7, 0.3, darkWood, 0.3)

	for _, x in {-1, 1} do
		add(Vector3.new(1.9, 5.8, 0.08), Vector3.new(x * 0.97, 3.6, -0.97), lightWood, WOOD)
		add(Vector3.new(1.4, 2.2, 0.06), Vector3.new(x * 0.97, 4.7, -1.02), wood, WOOD)
		add(Vector3.new(1.4, 2.2, 0.06), Vector3.new(x * 0.97, 2.2, -1.02), wood, WOOD)
		add(Vector3.new(0.12, 0.9, 0.12), Vector3.new(x * 0.18, 3.6, -1.1), gold, METAL)
	end

	add(Vector3.new(0.9, 0.6, 0.9), Vector3.new(-1, 7.33, 0), red, PLASTIC)
	add(Vector3.new(0.8, 0.5, 0.8), Vector3.new(1, 7.28, 0.1), blue, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(15), 0))
end)

item('Fridge', 3, 3, 7, function()
	add(Vector3.new(3, 6.8, 2.8), Vector3.new(0, 3.5, 0.1), white, PLASTIC)
	add(Vector3.new(2.9, 2.2, 0.2), Vector3.new(0, 5.6, -1.35), Color3.fromRGB(235, 240, 248), PLASTIC)
	add(Vector3.new(2.9, 4.2, 0.2), Vector3.new(0, 2.3, -1.35), Color3.fromRGB(235, 240, 248), PLASTIC)
	add(Vector3.new(0.15, 1.4, 0.2), Vector3.new(1.2, 5.5, -1.55), steel, METAL)
	add(Vector3.new(0.15, 2.4, 0.2), Vector3.new(1.2, 3.3, -1.55), steel, METAL)
	add(Vector3.new(0.8, 1, 0.08), Vector3.new(-0.8, 3.9, -1.48), Color3.fromRGB(70, 80, 100), PLASTIC)
	add(Vector3.new(0.5, 0.6, 0.04), Vector3.new(-0.8, 3.95, -1.53), water, NEON)
	add(Vector3.new(0.7, 0.9, 0.04), Vector3.new(0.3, 2.6, -1.47), white, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(6)))
	add(Vector3.new(0.5, 0.3, 0.04), Vector3.new(0.3, 2.8, -1.5), red, PLASTIC)

	for index, color in {red, yellow, blue, green} do
		ball(0.25, Vector3.new(-1 + index * 0.4, 6.1 - (index % 2) * 0.25, -1.47), color, PLASTIC)
	end

	add(Vector3.new(3, 0.25, 2.8), Vector3.new(0, 0.12, 0.1), grey, PLASTIC)
end)

item('Stove', 3, 3, 3.5, function()
	add(Vector3.new(3, 3, 2.8), Vector3.new(0, 1.5, 0.1), white, PLASTIC)
	add(Vector3.new(3.05, 0.12, 2.85), Vector3.new(0, 3.05, 0.1), dark, METAL)
	add(Vector3.new(3, 0.9, 0.25), Vector3.new(0, 3.5, 1.4), steel, METAL)

	for index = -2, 2 do
		rod(0.2, 0.25, Vector3.new(index * 0.5, 3.5, 1.24), dark, PLASTIC, CFrame.Angles(0, math.rad(90), 0))
	end

	add(Vector3.new(2.4, 1.5, 0.1), Vector3.new(0, 1.45, -1.3), dark, PLASTIC)
	add(Vector3.new(1.9, 1, 0.05), Vector3.new(0, 1.45, -1.36), Color3.fromRGB(255, 140, 50), NEON)
	add(Vector3.new(2.2, 0.15, 0.25), Vector3.new(0, 2.5, -1.45), steel, METAL)

	for _, x in {-0.7, 0.7} do
		for _, z in {-0.5, 0.6} do
			cyl(0.9, 0.06, Vector3.new(x, 3.13, z), Color3.fromRGB(25, 25, 30), METAL)
		end
	end

	cyl(1, 0.7, Vector3.new(-0.7, 3.5, -0.5), red, METAL)
	cyl(1.05, 0.1, Vector3.new(-0.7, 3.9, -0.5), Color3.fromRGB(200, 50, 50), METAL)
	ball(0.2, Vector3.new(-0.7, 4, -0.5), dark, PLASTIC)
	add(Vector3.new(0.8, 0.1, 0.15), Vector3.new(-1.3, 3.65, -0.5), dark, PLASTIC)
end)

item('Counter', 4, 3, 3.5, function()
	add(Vector3.new(4, 2.9, 2.6), Vector3.new(0, 1.6, 0.15), Color3.fromRGB(120, 190, 230), WOOD)
	add(Vector3.new(4.1, 0.3, 3), Vector3.new(0, 3.2, 0), white, MARBLE)
	add(Vector3.new(4, 0.2, 2.4), Vector3.new(0, 0.1, 0.25), dark, PLASTIC)

	for _, x in {-1, 1} do
		add(Vector3.new(1.85, 2.3, 0.08), Vector3.new(x * 0.98, 1.65, -1.18), Color3.fromRGB(160, 215, 245), WOOD)
		add(Vector3.new(0.1, 0.6, 0.12), Vector3.new(x * 0.2, 2.2, -1.27), steel, METAL)
	end

	add(Vector3.new(1.6, 0.12, 1.1), Vector3.new(-0.6, 3.41, -0.2), lightWood, WOOD)
	rod(0.8, 0.22, Vector3.new(-0.8, 3.6, -0.2), orange, PLASTIC)
	ball(0.45, Vector3.new(-0.1, 3.68, 0), red, PLASTIC)
	ball(0.4, Vector3.new(-0.3, 3.62, -0.5), green, PLASTIC)
	add(Vector3.new(0.7, 0.06, 0.18), Vector3.new(-0.6, 3.5, 0.15), steel, METAL)
	cyl(0.5, 0.8, Vector3.new(1.4, 3.75, 0.6), yellow, PLASTIC)
	rod(0.5, 0.06, Vector3.new(1.45, 4.3, 0.6), lightWood, WOOD, CFrame.Angles(0, 0, math.rad(70)))
end)

item('DiningTable', 6, 4, 3, function()
	add(Vector3.new(6, 0.3, 4), Vector3.new(0, 2.85, 0), wood, WOOD)
	add(Vector3.new(5.6, 0.3, 3.6), Vector3.new(0, 2.6, 0), darkWood, WOOD)
	legs(6, 4, 2.7, darkWood, 0.4)
	add(Vector3.new(6.05, 0.04, 1.3), Vector3.new(0, 3.02, 0), red, FABRIC)

	for _, x in {-1.8, 1.8} do
		for _, z in {-1.3, 1.3} do
			cyl(1, 0.06, Vector3.new(x, 3.05, z), white, PLASTIC)
			blob(Vector3.new(0.5, 0.2, 0.5), Vector3.new(x, 3.12, z), Color3.fromRGB(255, 200, 120), PLASTIC)
			cyl(0.3, 0.45, Vector3.new(x + 0.6, 3.25, z * 0.7), Color3.fromRGB(200, 235, 255), GLASS).Transparency = 0.3
		end
	end

	cyl(1.1, 0.35, Vector3.new(0, 3.2, 0), white, PLASTIC)
	ball(0.45, Vector3.new(-0.2, 3.5, 0.1), red, PLASTIC)
	ball(0.4, Vector3.new(0.25, 3.45, -0.1), orange, PLASTIC)
	ball(0.4, Vector3.new(0, 3.55, -0.25), green, PLASTIC)
	add(Vector3.new(0.3, 0.6, 0.25), Vector3.new(0.15, 3.65, 0.25), yellow, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(30)))
end)

item('Chair', 2, 2, 4, function()
	add(Vector3.new(1.8, 0.25, 1.8), Vector3.new(0, 1.9, 0), wood, WOOD)
	add(Vector3.new(1.6, 0.15, 1.6), Vector3.new(0, 2.08, -0.05), red, FABRIC)
	legs(1.8, 1.8, 1.8, darkWood, 0.22)

	for _, x in {-1, 1} do
		add(Vector3.new(0.22, 2, 0.22), Vector3.new(x * 0.79, 3, 0.79), darkWood, WOOD)
	end

	add(Vector3.new(1.8, 0.4, 0.2), Vector3.new(0, 3.85, 0.79), wood, WOOD)

	for index = -1, 1 do
		add(Vector3.new(0.18, 1.5, 0.12), Vector3.new(index * 0.42, 2.95, 0.79), wood, WOOD)
	end
end)

item('Toilet', 2, 3, 3.5, function()
	cyl(1, 0.9, Vector3.new(0, 0.45, -0.1), white, PLASTIC)
	add(Vector3.new(1.4, 0.7, 1.7), Vector3.new(0, 1.15, -0.35), white, PLASTIC)
	cyl(1.5, 0.12, Vector3.new(0, 1.55, -0.5), Color3.fromRGB(230, 235, 245), PLASTIC)
	cyl(1.1, 0.13, Vector3.new(0, 1.56, -0.5), water, GLASS)
	add(Vector3.new(1.5, 1.4, 0.15), Vector3.new(0, 2.25, 0.4), Color3.fromRGB(230, 235, 245), PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
	add(Vector3.new(1.8, 1.9, 0.8), Vector3.new(0, 2.4, 1.05), white, PLASTIC)
	add(Vector3.new(1.9, 0.15, 0.9), Vector3.new(0, 3.4, 1.05), Color3.fromRGB(230, 235, 245), PLASTIC)
	cyl(0.35, 0.1, Vector3.new(0, 3.5, 1.05), steel, METAL)
	rod(0.6, 0.55, Vector3.new(0.75, 1.5, -1.2), white, FABRIC)
	add(Vector3.new(0.6, 0.08, 0.08), Vector3.new(0.75, 1.5, -0.88), grey, METAL)
end)

item('Bathtub', 4, 7, 2.5, function()
	add(Vector3.new(4, 2, 7), Vector3.new(0, 1.3, 0), white, PLASTIC)
	add(Vector3.new(4.1, 0.25, 7.1), Vector3.new(0, 2.35, 0), Color3.fromRGB(235, 240, 250), PLASTIC)
	add(Vector3.new(3.3, 0.2, 6.3), Vector3.new(0, 2.2, 0), water, GLASS).Transparency = 0.15

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			ball(0.6, Vector3.new(x * 1.6, 0.3, z * 3.1), gold, METAL)
		end
	end

	local random = Random.new(3)

	for _ = 1, 14 do
		ball(random:NextNumber(0.4, 0.9), Vector3.new(random:NextNumber(-1.4, 1.4), 2.35, random:NextNumber(-2.8, 2.2)), white, PLASTIC)
	end

	add(Vector3.new(0.3, 1, 0.3), Vector3.new(0, 2.9, 3.2), steel, METAL)
	add(Vector3.new(0.25, 0.25, 0.8), Vector3.new(0, 3.35, 2.9), steel, METAL)

	for _, x in {-0.5, 0.5} do
		ball(0.3, Vector3.new(x, 2.75, 3.3), if x < 0 then red else blue, PLASTIC)
	end

	ball(0.7, Vector3.new(0.8, 2.6, -1), yellow, PLASTIC)
	ball(0.45, Vector3.new(0.8, 3.05, -1.25), yellow, PLASTIC)
	add(Vector3.new(0.25, 0.12, 0.25), Vector3.new(0.8, 3, -1.5), orange, PLASTIC)
end)

item('Sink', 2, 2, 3.5, function()
	cyl(0.6, 2.4, Vector3.new(0, 1.2, 0.2), white, PLASTIC)
	cyl(0.9, 0.15, Vector3.new(0, 0.07, 0.2), white, PLASTIC)
	add(Vector3.new(1.9, 0.6, 1.6), Vector3.new(0, 2.65, 0), white, PLASTIC)
	add(Vector3.new(1.4, 0.1, 1), Vector3.new(0, 2.92, -0.1), water, GLASS)
	add(Vector3.new(0.2, 0.6, 0.2), Vector3.new(0, 3.2, 0.6), steel, METAL)
	add(Vector3.new(0.18, 0.18, 0.55), Vector3.new(0, 3.45, 0.4), steel, METAL)

	for _, x in {-0.45, 0.45} do
		ball(0.25, Vector3.new(x, 3.05, 0.6), if x < 0 then red else blue, PLASTIC)
	end

	add(Vector3.new(0.4, 0.25, 0.3), Vector3.new(-0.65, 3.08, 0.3), pink, PLASTIC)
	cyl(0.25, 0.5, Vector3.new(0.65, 3.2, 0.4), mint, PLASTIC)
end)

item('Duck', 6, 6, 7, function()
	ball(5.2, Vector3.new(0, 2.6, 0.3), yellow, PLASTIC)
	ball(3.4, Vector3.new(0, 5.4, -1), yellow, PLASTIC)

	for _, x in {-1, 1} do
		blob(Vector3.new(1, 2, 2.6), Vector3.new(x * 2.3, 2.9, 0.6), Color3.fromRGB(255, 200, 50), PLASTIC)
		ball(0.9, Vector3.new(x * 0.8, 5.9, -2.45), white, PLASTIC)
		ball(0.5, Vector3.new(x * 0.8, 5.95, -2.8), dark, PLASTIC)
		ball(0.15, Vector3.new(x * 0.7, 6.1, -3.03), white, NEON)
		blob(Vector3.new(0.7, 0.35, 0.3), Vector3.new(x * 1.3, 5.1, -2.4), pink, PLASTIC)
	end

	add(Vector3.new(1.6, 0.45, 1.4), Vector3.new(0, 5.2, -3.1), orange, PLASTIC)
	add(Vector3.new(1.4, 0.3, 1.1), Vector3.new(0, 4.85, -2.95), Color3.fromRGB(240, 120, 30), PLASTIC)
	ball(1.4, Vector3.new(0, 3.9, 2.6), yellow, PLASTIC)
	ball(0.6, Vector3.new(0, 7.2, -1), yellow, PLASTIC)
end)

item('Trampoline', 6, 6, 1.6, function()
	for index = 1, 6 do
		local angle = index / 6 * math.pi * 2

		add(Vector3.new(0.3, 1.3, 0.3), Vector3.new(math.cos(angle) * 2.6, 0.65, math.sin(angle) * 2.6), dark, METAL)
	end

	cyl(6, 0.3, Vector3.new(0, 1.4, 0), blue, PLASTIC)
	cyl(4.6, 0.32, Vector3.new(0, 1.42, 0), dark, FABRIC)

	for index = 1, 16 do
		local angle = index / 16 * math.pi * 2

		add(Vector3.new(0.5, 0.12, 0.12), Vector3.new(math.cos(angle) * 2.55, 1.58, math.sin(angle) * 2.55), steel, METAL, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
	end

	cyl(1.4, 0.34, Vector3.new(0, 1.43, 0), yellow, FABRIC)
end)

item('GamingPC', 4, 2, 4.5, function()
	add(Vector3.new(4, 0.25, 2), Vector3.new(0, 2.6, 0), dark)
	legs(4, 2, 2.45, dark, 0.25, METAL)
	add(Vector3.new(4, 0.08, 0.08), Vector3.new(0, 2.5, -0.96), Color3.fromRGB(255, 60, 200), NEON)

	for index, angle in {-20, 0, 20} do
		local x = (index - 2) * 1.05

		add(Vector3.new(1.1, 1.3, 0.12), Vector3.new(x, 3.75, 0.5 + math.abs(angle) / 60), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(angle), 0))
		add(Vector3.new(1, 1.15, 0.05), Vector3.new(x, 3.75, 0.43 + math.abs(angle) / 60), Color3.fromRGB(120, 90, 255), NEON, Enum.PartType.Block, CFrame.Angles(0, math.rad(angle), 0))
	end

	add(Vector3.new(0.3, 0.6, 0.3), Vector3.new(0, 3, 0.6), dark, METAL)
	add(Vector3.new(1.7, 0.1, 0.55), Vector3.new(-0.2, 2.78, -0.35), dark)
	add(Vector3.new(1.6, 0.04, 0.5), Vector3.new(-0.2, 2.84, -0.35), Color3.fromRGB(90, 255, 200), NEON)
	blob(Vector3.new(0.3, 0.15, 0.45), Vector3.new(1, 2.8, -0.35), white, PLASTIC)
	add(Vector3.new(0.6, 0.02, 0.6), Vector3.new(1, 2.73, -0.35), purple, FABRIC)
	add(Vector3.new(0.8, 1.7, 1.6), Vector3.new(1.55, 1.05, 0), dark)
	add(Vector3.new(0.05, 1.5, 0.08), Vector3.new(1.13, 1.05, -0.5), Color3.fromRGB(255, 60, 200), NEON)
	add(Vector3.new(0.05, 1.5, 0.08), Vector3.new(1.13, 1.05, 0.5), Color3.fromRGB(60, 200, 255), NEON)
	rod(0.9, 0.15, Vector3.new(-1.5, 2.95, 0.2), red, PLASTIC)
	ball(0.35, Vector3.new(-1.95, 2.85, 0.2), dark, PLASTIC)
	ball(0.35, Vector3.new(-1.05, 2.85, 0.2), dark, PLASTIC)
end)

item('Aquarium', 5, 2, 4.5, function()
	add(Vector3.new(5, 2, 2), Vector3.new(0, 1, 0), darkWood, WOOD)

	for _, x in {-1, 1} do
		add(Vector3.new(2.3, 1.6, 0.06), Vector3.new(x * 1.2, 1, -1), wood, WOOD)
		knob(Vector3.new(x * 0.3, 1, -1.06))
	end

	add(Vector3.new(4.8, 2.4, 1.8), Vector3.new(0, 3.2, 0), Color3.fromRGB(180, 230, 255), GLASS).Transparency = 0.75
	add(Vector3.new(4.6, 1.9, 1.6), Vector3.new(0, 3.0, 0), water, GLASS).Transparency = 0.5
	add(Vector3.new(4.6, 0.3, 1.6), Vector3.new(0, 2.15, 0), Color3.fromRGB(240, 215, 150), Enum.Material.Sand)
	add(Vector3.new(4.9, 0.25, 1.9), Vector3.new(0, 4.5, 0), dark, PLASTIC)
	add(Vector3.new(4, 0.05, 0.3), Vector3.new(0, 4.36, 0), Color3.fromRGB(200, 240, 255), NEON)

	for index, x in {-1.8, -1.3, 1.6} do
		add(Vector3.new(0.15, 0.8 + index * 0.25, 0.15), Vector3.new(x, 2.6 + index * 0.12, 0.3), leaf, GRASS, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(8 * index)))
	end

	ball(0.5, Vector3.new(0.6, 2.4, 0.2), Color3.fromRGB(255, 150, 170), PLASTIC)

	for fish = 1, 5 do
		local color = if fish % 2 == 0 then orange else (if fish == 3 then blue else pink)
		local position = Vector3.new(-1.9 + fish * 0.65, 2.8 + (fish % 3) * 0.4, -0.2 + (fish % 2) * 0.3)

		blob(Vector3.new(0.55, 0.35, 0.18), position, color, NEON)
		wedge(Vector3.new(0.05, 0.3, 0.2), position + Vector3.new(0.35, 0, 0), color, NEON, CFrame.Angles(0, math.rad(90), 0))
	end

	for bubble = 1, 4 do
		ball(0.15, Vector3.new(1.9, 2.6 + bubble * 0.38, -0.3), white, GLASS).Transparency = 0.3
	end
end)

item('Fan', 2, 2, 5, function()
	cyl(1.5, 0.2, Vector3.new(0, 0.1, 0), white, PLASTIC)
	cyl(0.2, 3, Vector3.new(0, 1.7, 0), white, PLASTIC)
	add(Vector3.new(0.8, 0.6, 0.8), Vector3.new(0, 3.4, 0.2), white, PLASTIC)
	cyl(1.95, 0.1, Vector3.new(0, 4, -0.3), mint, PLASTIC).CFrame = CFrame.new(0, 4, -0.3) * CFrame.Angles(0, math.rad(90), 0)

	for blade = 1, 3 do
		local angle = blade / 3 * math.pi * 2

		add(Vector3.new(0.7, 0.35, 0.05), Vector3.new(math.cos(angle) * 0.45, 4 + math.sin(angle) * 0.45, -0.38), teal, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, angle))
	end

	ball(0.3, Vector3.new(0, 4, -0.42), white, PLASTIC)
end)

item('BeanBag', 3, 3, 2.2, function()
	blob(Vector3.new(3, 1.9, 3), Vector3.new(0, 1, 0), orange, FABRIC)
	blob(Vector3.new(2.4, 1.6, 1.3), Vector3.new(0, 1.6, 0.6), orange, FABRIC)
	blob(Vector3.new(1.8, 0.6, 1.4), Vector3.new(0, 1.55, -0.4), Color3.fromRGB(255, 180, 90), FABRIC)
end)

item('GrandfatherClock', 2, 2, 7, function()
	add(Vector3.new(1.6, 6, 1.2), Vector3.new(0, 3.1, 0.1), darkWood, WOOD)
	add(Vector3.new(1.9, 0.3, 1.5), Vector3.new(0, 0.15, 0.1), darkWood, WOOD)
	add(Vector3.new(1.9, 0.3, 1.5), Vector3.new(0, 6.15, 0.1), darkWood, WOOD)
	wedge(Vector3.new(1.4, 0.6, 0.8), Vector3.new(-0.4, 6.6, 0.1), wood, WOOD, CFrame.Angles(0, math.rad(90), 0))
	wedge(Vector3.new(1.4, 0.6, 0.8), Vector3.new(0.4, 6.6, 0.1), wood, WOOD, CFrame.Angles(0, math.rad(-90), 0))
	cyl(1.2, 0.08, Vector3.new(0, 5.2, -0.5), cream, PLASTIC).CFrame = CFrame.new(0, 5.2, -0.52) * CFrame.Angles(0, math.rad(90), 0)
	add(Vector3.new(0.06, 0.45, 0.04), Vector3.new(0, 5.35, -0.58), dark, PLASTIC)
	add(Vector3.new(0.06, 0.35, 0.04), Vector3.new(0.12, 5.15, -0.58), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(70)))
	add(Vector3.new(1.1, 2.8, 0.05), Vector3.new(0, 2.8, -0.5), Color3.fromRGB(150, 200, 230), GLASS).Transparency = 0.5
	add(Vector3.new(0.06, 1.8, 0.06), Vector3.new(0, 3.1, -0.3), gold, METAL)
	cyl(0.6, 0.1, Vector3.new(0, 2.1, -0.3), gold, METAL).CFrame = CFrame.new(0, 2.1, -0.3) * CFrame.Angles(0, math.rad(90), 0)
end)

item('SideTable', 2, 2, 2.2, function()
	cyl(1.8, 0.2, Vector3.new(0, 1.9, 0), white, MARBLE)
	cyl(0.25, 1.7, Vector3.new(0, 0.95, 0), gold, METAL)
	cyl(1, 0.15, Vector3.new(0, 0.08, 0), gold, METAL)
	cyl(0.4, 0.5, Vector3.new(-0.3, 2.25, 0.2), teal, PLASTIC)
	ball(0.5, Vector3.new(-0.3, 2.65, 0.2), pink, FABRIC)
	add(Vector3.new(0.6, 0.1, 0.45), Vector3.new(0.35, 2.05, -0.2), navy, PLASTIC)
end)

item('Crib', 3, 5, 3.5, function()
	add(Vector3.new(2.8, 0.3, 4.6), Vector3.new(0, 1, 0), white, WOOD)
	add(Vector3.new(2.6, 0.4, 4.4), Vector3.new(0, 1.3, 0), mint, FABRIC)

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.3, 3.4, 0.3), Vector3.new(x * 1.3, 1.7, z * 2.2), white, WOOD)
		end
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.15, 0.2, 4.4), Vector3.new(x * 1.3, 3.1, 0), white, WOOD)

		for z = -2, 2, 0.5 do
			add(Vector3.new(0.1, 1.8, 0.1), Vector3.new(x * 1.3, 2.1, z), white, WOOD)
		end
	end

	for _, z in {-1, 1} do
		add(Vector3.new(2.6, 2.2, 0.15), Vector3.new(0, 2.2, z * 2.2), white, WOOD)
	end

	add(Vector3.new(1.2, 0.3, 0.8), Vector3.new(0, 1.65, 1.5), white, FABRIC)
	add(Vector3.new(2.3, 0.15, 2.4), Vector3.new(0, 1.55, -0.6), pink, FABRIC)
	ball(0.6, Vector3.new(0.6, 1.8, -1.3), yellow, FABRIC)
	add(Vector3.new(0.08, 1.2, 0.08), Vector3.new(0, 4, 2.2), grey, METAL)

	for index, color in {red, blue, yellow} do
		local angle = index / 3 * math.pi * 2

		ball(0.35, Vector3.new(math.cos(angle) * 0.5, 3.3, 1.6 + math.sin(angle) * 0.4), color, PLASTIC)
	end
end)

item('Desk', 4, 2, 3, function()
	add(Vector3.new(4, 0.2, 2), Vector3.new(0, 2.8, 0), lightWood, WOOD)
	add(Vector3.new(1.2, 2.7, 1.9), Vector3.new(1.35, 1.35, 0), white, WOOD)

	for row = 0, 2 do
		add(Vector3.new(1.1, 0.75, 0.06), Vector3.new(1.35, 0.5 + row * 0.85, -0.96), Color3.fromRGB(255, 200, 120), WOOD)
		knob(Vector3.new(1.35, 0.5 + row * 0.85, -1))
	end

	add(Vector3.new(0.2, 2.7, 1.8), Vector3.new(-1.85, 1.35, 0), white, WOOD)
	add(Vector3.new(1.4, 0.08, 1), Vector3.new(-0.6, 2.94, -0.2), white, PLASTIC)

	for line = 1, 4 do
		add(Vector3.new(1, 0.02, 0.04), Vector3.new(-0.6, 2.99, -0.5 + line * 0.15), blue, PLASTIC)
	end

	rod(0.8, 0.08, Vector3.new(0.3, 2.95, -0.3), yellow, PLASTIC, CFrame.Angles(0, math.rad(30), 0))
	cyl(0.4, 0.5, Vector3.new(-1.5, 3.15, 0.6), red, PLASTIC)

	for index, color in {blue, green, orange} do
		add(Vector3.new(0.05, 0.6, 0.05), Vector3.new(-1.6 + index * 0.1, 3.5, 0.6), color, PLASTIC)
	end

	cyl(0.4, 0.1, Vector3.new(0.8, 2.95, 0.6), dark, METAL)
	rod(1.1, 0.08, Vector3.new(0.8, 3.45, 0.55), dark, METAL, CFrame.Angles(0, 0, math.rad(80)))
	glow(cyl(0.5, 0.3, Vector3.new(0.6, 3.95, 0.4), Color3.fromRGB(255, 240, 180), NEON), Color3.fromRGB(255, 230, 170), 8)
end)

item('DeskChair', 2, 2, 4, function()
	for leg = 1, 5 do
		local angle = leg / 5 * math.pi * 2

		add(Vector3.new(0.9, 0.12, 0.15), Vector3.new(math.cos(angle) * 0.45, 0.3, math.sin(angle) * 0.45), dark, METAL, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
		ball(0.25, Vector3.new(math.cos(angle) * 0.85, 0.13, math.sin(angle) * 0.85), dark, PLASTIC)
	end

	cyl(0.25, 1.3, Vector3.new(0, 1, 0), grey, METAL)
	add(Vector3.new(1.8, 0.4, 1.7), Vector3.new(0, 1.85, -0.05), purple, FABRIC)
	add(Vector3.new(1.7, 1.9, 0.35), Vector3.new(0, 3.05, 0.75), purple, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-6), 0, 0))
	add(Vector3.new(1.4, 0.5, 0.36), Vector3.new(0, 3.5, 0.72), Color3.fromRGB(255, 220, 90), FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-6), 0, 0))

	for _, x in {-1, 1} do
		add(Vector3.new(0.15, 0.6, 0.15), Vector3.new(x * 0.9, 2.3, 0), dark, METAL)
		add(Vector3.new(0.25, 0.15, 1), Vector3.new(x * 0.9, 2.62, -0.1), dark, PLASTIC)
	end
end)

item('ToyBox', 3, 2, 2, function()
	add(Vector3.new(2.8, 1.5, 1.8), Vector3.new(0, 0.8, 0), Color3.fromRGB(120, 190, 255), WOOD)
	add(Vector3.new(2.9, 0.2, 1.9), Vector3.new(0, 1.65, 0.45), Color3.fromRGB(255, 120, 120), WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(-50), 0, 0))
	ball(0.8, Vector3.new(-0.7, 1.7, -0.1), red, PLASTIC)
	add(Vector3.new(0.6, 0.6, 0.6), Vector3.new(0.3, 1.75, 0), yellow, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(20), math.rad(15)))
	add(Vector3.new(0.5, 0.5, 0.5), Vector3.new(0.9, 1.65, -0.3), green, PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(10), math.rad(40), 0))

	for index, color in {red, yellow, green} do
		add(Vector3.new(0.5, 0.45, 0.05), Vector3.new(-1.4 + index * 0.75, 0.85, -0.92), color, PLASTIC)
	end
end)

item('TeddyBear', 2, 2, 2.6, function()
	local fur = Color3.fromRGB(190, 130, 80)
	local light = Color3.fromRGB(235, 195, 150)

	ball(1.5, Vector3.new(0, 0.85, 0.1), fur, FABRIC)
	blob(Vector3.new(1, 1.1, 0.8), Vector3.new(0, 0.85, -0.2), light, FABRIC)
	ball(1.2, Vector3.new(0, 1.95, 0), fur, FABRIC)
	ball(0.55, Vector3.new(0, 1.8, -0.5), light, FABRIC)
	ball(0.18, Vector3.new(0, 1.88, -0.75), dark, PLASTIC)

	for _, x in {-1, 1} do
		ball(0.45, Vector3.new(x * 0.45, 2.5, 0), fur, FABRIC)
		ball(0.25, Vector3.new(x * 0.45, 2.5, -0.12), light, FABRIC)
		ball(0.15, Vector3.new(x * 0.25, 2.1, -0.55), dark, PLASTIC)
		blob(Vector3.new(0.45, 0.8, 0.45), Vector3.new(x * 0.8, 1.05, -0.1), fur, FABRIC)
		blob(Vector3.new(0.5, 0.5, 0.8), Vector3.new(x * 0.45, 0.3, -0.45), fur, FABRIC)
	end

	add(Vector3.new(0.8, 0.25, 0.1), Vector3.new(0, 1.45, -0.55), red, FABRIC)
end)

item('Mirror', 2, 2, 6, function()
	add(Vector3.new(1.8, 0.2, 1), Vector3.new(0, 0.1, 0.3), gold, METAL)
	add(Vector3.new(0.15, 1.2, 0.15), Vector3.new(0, 0.7, 0.3), gold, METAL)
	blob(Vector3.new(1.9, 4.6, 0.25), Vector3.new(0, 3.6, 0.3), gold, METAL)
	blob(Vector3.new(1.6, 4.3, 0.1), Vector3.new(0, 3.6, 0.2), Color3.fromRGB(200, 230, 255), GLASS)
	add(Vector3.new(0.12, 3, 0.02), Vector3.new(-0.35, 3.8, 0.14), white, NEON, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(15))).Transparency = 0.4
end)

item('Dishwasher', 3, 3, 3.5, function()
	add(Vector3.new(3, 3.2, 2.8), Vector3.new(0, 1.6, 0.1), steel, METAL)
	add(Vector3.new(3.1, 0.25, 3), Vector3.new(0, 3.3, 0), white, MARBLE)
	add(Vector3.new(2.9, 2.6, 0.08), Vector3.new(0, 1.4, -1.32), Color3.fromRGB(225, 230, 240), METAL)
	add(Vector3.new(2.6, 0.5, 0.08), Vector3.new(0, 3, -1.32), dark, PLASTIC)
	add(Vector3.new(2.3, 0.15, 0.2), Vector3.new(0, 2.55, -1.45), grey, METAL)

	for index = 1, 4 do
		add(Vector3.new(0.18, 0.18, 0.04), Vector3.new(-0.9 + index * 0.35, 3, -1.38), if index == 4 then green else white, NEON)
	end
end)

item('BarStool', 2, 2, 3.5, function()
	cyl(1.2, 0.15, Vector3.new(0, 0.08, 0), steel, METAL)
	cyl(0.2, 2.8, Vector3.new(0, 1.5, 0), steel, METAL)
	cyl(1, 0.1, Vector3.new(0, 1, 0), steel, METAL)
	cyl(1.5, 0.45, Vector3.new(0, 3.1, 0), red, FABRIC)
	cyl(1.55, 0.1, Vector3.new(0, 2.85, 0), steel, METAL)
end)

item('KitchenIsland', 6, 3, 3.5, function()
	add(Vector3.new(5.6, 2.9, 2.4), Vector3.new(0, 1.6, 0), Color3.fromRGB(255, 205, 140), WOOD)
	add(Vector3.new(6, 0.3, 3), Vector3.new(0, 3.2, 0), white, MARBLE)
	add(Vector3.new(5.6, 0.2, 2.2), Vector3.new(0, 0.1, 0), dark, PLASTIC)

	for index = -1, 1 do
		add(Vector3.new(1.7, 2.3, 0.08), Vector3.new(index * 1.85, 1.65, -1.22), Color3.fromRGB(255, 225, 175), WOOD)
		add(Vector3.new(0.6, 0.1, 0.12), Vector3.new(index * 1.85, 2.5, -1.3), steel, METAL)
	end

	cyl(1.4, 0.15, Vector3.new(-1.5, 3.42, 0), steel, METAL)

	for index = 0, 2 do
		cyl(1 - index * 0.06, 0.12, Vector3.new(-1.5, 3.55 + index * 0.13, 0), Color3.fromRGB(240, 190, 110), PLASTIC)
	end

	cyl(0.5, 0.1, Vector3.new(-1.5, 3.96, 0), Color3.fromRGB(255, 240, 200), PLASTIC)
	ball(0.2, Vector3.new(-1.35, 4.03, 0.1), Color3.fromRGB(200, 50, 80), PLASTIC)
	cyl(1, 0.6, Vector3.new(1.4, 3.65, 0.3), white, PLASTIC)
	ball(0.35, Vector3.new(1.3, 3.95, 0.3), Color3.fromRGB(255, 240, 210), PLASTIC)
	rod(1.2, 0.08, Vector3.new(1.6, 4.2, 0.3), steel, METAL, CFrame.Angles(0, 0, math.rad(60)))
	add(Vector3.new(0.6, 0.9, 0.4), Vector3.new(2.4, 3.8, -0.6), white, PLASTIC)
	add(Vector3.new(0.5, 0.25, 0.05), Vector3.new(2.4, 3.85, -0.81), blue, PLASTIC)
end)

item('Microwave', 3, 2, 4.5, function()
	add(Vector3.new(2.8, 2.6, 1.8), Vector3.new(0, 1.4, 0), white, WOOD)
	legs(2.8, 1.8, 0.2, dark, 0.2, METAL)
	add(Vector3.new(2.6, 1, 0.06), Vector3.new(0, 2, -0.92), Color3.fromRGB(240, 235, 225), WOOD)
	add(Vector3.new(2.6, 1, 0.06), Vector3.new(0, 0.8, -0.92), Color3.fromRGB(240, 235, 225), WOOD)
	knob(Vector3.new(0, 2, -0.98))
	knob(Vector3.new(0, 0.8, -0.98))
	add(Vector3.new(2.4, 1.3, 1.5), Vector3.new(0, 3.37, 0.05), steel, METAL)
	add(Vector3.new(1.5, 0.9, 0.06), Vector3.new(-0.3, 3.37, -0.72), dark, GLASS)
	add(Vector3.new(1.2, 0.7, 0.04), Vector3.new(-0.3, 3.37, -0.75), Color3.fromRGB(255, 220, 120), NEON)
	add(Vector3.new(0.5, 0.25, 0.04), Vector3.new(0.85, 3.65, -0.74), Color3.fromRGB(120, 255, 140), NEON)

	for row = 0, 2 do
		ball(0.18, Vector3.new(0.85, 3.3 - row * 0.22, -0.74), grey, PLASTIC)
	end
end)

item('WashingMachine', 3, 3, 3.5, function()
	add(Vector3.new(3, 3.4, 2.8), Vector3.new(0, 1.7, 0.1), white, PLASTIC)
	add(Vector3.new(3, 0.5, 0.1), Vector3.new(0, 3.1, -1.32), Color3.fromRGB(225, 230, 240), PLASTIC)
	cyl(0.45, 0.12, Vector3.new(1, 3.1, -1.38), grey, PLASTIC).CFrame = CFrame.new(1, 3.1, -1.38) * CFrame.Angles(0, math.rad(90), 0)

	for index = 1, 3 do
		ball(0.18, Vector3.new(-1.2 + index * 0.35, 3.1, -1.38), rainbow[index], NEON)
	end

	cyl(2.1, 0.15, Vector3.new(0, 1.5, -1.35), steel, METAL).CFrame = CFrame.new(0, 1.5, -1.35) * CFrame.Angles(0, math.rad(90), 0)
	cyl(1.7, 0.1, Vector3.new(0, 1.5, -1.4), Color3.fromRGB(160, 210, 255), GLASS).CFrame = CFrame.new(0, 1.5, -1.42) * CFrame.Angles(0, math.rad(90), 0)

	for sock = 1, 3 do
		ball(0.4, Vector3.new(-0.4 + sock * 0.25, 1.2 + (sock % 2) * 0.4, -1.2), rainbow[sock + 3], FABRIC)
	end

	for index, x in {-0.4, 0.1, 0.45} do
		ball(0.25, Vector3.new(x, 1.75 + index * 0.08, -1.3), white, PLASTIC)
	end
end)

item('Shower', 3, 3, 7.5, function()
	add(Vector3.new(3, 0.3, 3), Vector3.new(0, 0.15, 0), white, PLASTIC)
	add(Vector3.new(2.6, 0.05, 2.6), Vector3.new(0, 0.32, 0), Color3.fromRGB(200, 230, 255), Enum.Material.Slate)
	cyl(0.3, 0.06, Vector3.new(0, 0.35, 0), steel, METAL)
	add(Vector3.new(3, 7.2, 0.2), Vector3.new(0, 3.9, 1.4), Color3.fromRGB(180, 225, 240), Enum.Material.CeramicTiles)
	add(Vector3.new(0.2, 7.2, 3), Vector3.new(1.4, 3.9, 0), Color3.fromRGB(180, 225, 240), Enum.Material.CeramicTiles)
	add(Vector3.new(0.1, 6.6, 2.8), Vector3.new(-1.45, 3.6, 0), Color3.fromRGB(200, 240, 255), GLASS).Transparency = 0.7
	add(Vector3.new(2.8, 6.6, 0.1), Vector3.new(0, 3.6, -1.45), Color3.fromRGB(200, 240, 255), GLASS).Transparency = 0.7
	add(Vector3.new(0.15, 6.6, 0.15), Vector3.new(-1.45, 3.6, -1.45), steel, METAL)
	add(Vector3.new(0.12, 0.12, 1.2), Vector3.new(0, 6.6, 0.9), steel, METAL)
	cyl(0.8, 0.15, Vector3.new(0, 6.5, 0.3), steel, METAL)

	for drop = 1, 6 do
		add(Vector3.new(0.05, 0.4, 0.05), Vector3.new(math.cos(drop) * 0.3, 5.6 - (drop % 3) * 0.8, 0.3 + math.sin(drop) * 0.3), water, NEON).Transparency = 0.3
	end

	add(Vector3.new(0.3, 0.6, 0.3), Vector3.new(1, 3.5, 1), pink, PLASTIC)
	add(Vector3.new(0.3, 0.5, 0.3), Vector3.new(0.6, 3.45, 1.1), green, PLASTIC)
end)

item('TowelRack', 2, 2, 5, function()
	for _, x in {-0.7, 0.7} do
		add(Vector3.new(0.15, 4.6, 0.15), Vector3.new(x, 2.4, 0.3), steel, METAL)
		add(Vector3.new(0.4, 0.15, 1.2), Vector3.new(x, 0.08, 0.3), steel, METAL)
	end

	for index, y in {2.4, 3.6, 4.6} do
		rod(1.6, 0.12, Vector3.new(0, y, 0.3), steel, METAL)
		add(Vector3.new(1.2, 0.9, 0.1), Vector3.new(0, y - 0.45, 0.2 - index * 0.04), rainbow[index * 2], FABRIC)
		add(Vector3.new(1.2, 0.08, 0.12), Vector3.new(0, y - 0.7, 0.2 - index * 0.04), white, FABRIC)
	end
end)

item('ArcadeMachine', 3, 3, 6.5, function()
	add(Vector3.new(2.8, 6, 2.4), Vector3.new(0, 3, 0.2), purple, PLASTIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.15, 6.2, 2.6), Vector3.new(x * 1.45, 3.1, 0.2), Color3.fromRGB(255, 80, 200), PLASTIC)
		add(Vector3.new(0.05, 5.8, 0.1), Vector3.new(x * 1.53, 3.1, -1.05), Color3.fromRGB(90, 255, 230), NEON)
	end

	add(Vector3.new(2.6, 0.8, 0.2), Vector3.new(0, 5.9, -1), yellow, NEON)
	add(Vector3.new(2.4, 1.9, 0.1), Vector3.new(0, 4.4, -0.95), dark, PLASTIC)
	add(Vector3.new(2.1, 1.6, 0.05), Vector3.new(0, 4.4, -1.02), Color3.fromRGB(40, 20, 90), NEON)

	for block = 1, 5 do
		add(Vector3.new(0.25, 0.25, 0.04), Vector3.new(-0.8 + block * 0.27, 4.0 + (block % 3) * 0.3, -1.06), rainbow[block], NEON)
	end

	add(Vector3.new(2.6, 0.3, 1.1), Vector3.new(0, 3.2, -1.2), Color3.fromRGB(60, 40, 120), PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(15), 0, 0))
	add(Vector3.new(0.1, 0.5, 0.1), Vector3.new(-0.6, 3.55, -1.25), dark, METAL)
	ball(0.35, Vector3.new(-0.6, 3.85, -1.25), red, PLASTIC)

	for index, color in {yellow, blue, green} do
		blob(Vector3.new(0.3, 0.15, 0.3), Vector3.new(0.1 + index * 0.35, 3.45, -1.35), color, NEON)
	end

	add(Vector3.new(0.6, 0.5, 0.05), Vector3.new(0, 1.6, -1.02), dark, PLASTIC)
	add(Vector3.new(0.1, 0.3, 0.02), Vector3.new(0, 1.6, -1.05), orange, NEON)
end)

item('PoolTable', 6, 4, 3, function()
	add(Vector3.new(6, 0.6, 4), Vector3.new(0, 2.3, 0), darkWood, WOOD)
	add(Vector3.new(5.2, 0.1, 3.2), Vector3.new(0, 2.65, 0), Color3.fromRGB(30, 140, 70), FABRIC)

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.6, 2, 0.6), Vector3.new(x * 2.6, 1, z * 1.6), darkWood, WOOD)
			ball(0.4, Vector3.new(x * 2.6, 2.7, z * 1.6), dark, PLASTIC)
		end

		ball(0.4, Vector3.new(0, 2.7, x * 1.6), dark, PLASTIC)
	end

	add(Vector3.new(6, 0.35, 0.4), Vector3.new(0, 2.78, 1.8), wood, WOOD)
	add(Vector3.new(6, 0.35, 0.4), Vector3.new(0, 2.78, -1.8), wood, WOOD)
	add(Vector3.new(0.4, 0.35, 4), Vector3.new(2.8, 2.78, 0), wood, WOOD)
	add(Vector3.new(0.4, 0.35, 4), Vector3.new(-2.8, 2.78, 0), wood, WOOD)

	local row = 0

	for line = 1, 3 do
		for index = 1, line do
			row += 1
			ball(0.32, Vector3.new(1 + line * 0.28, 2.86, (index - (line + 1) / 2) * 0.33), rainbow[row], PLASTIC)
		end
	end

	ball(0.32, Vector3.new(-1.5, 2.86, 0), white, PLASTIC)
	rod(4, 0.1, Vector3.new(-1.3, 3, 0.8), lightWood, WOOD, CFrame.Angles(0, math.rad(15), math.rad(3)))
end)

item('BallPit', 6, 6, 2, function()
	for _, side in {-1, 1} do
		add(Vector3.new(6, 1.8, 0.4), Vector3.new(0, 0.9, side * 2.8), blue, FABRIC)
		add(Vector3.new(0.4, 1.8, 5.2), Vector3.new(side * 2.8, 0.9, 0), red, FABRIC)
		rod(6, 0.5, Vector3.new(0, 1.85, side * 2.8), yellow, FABRIC)
		rod(5.2, 0.5, Vector3.new(side * 2.8, 1.85, 0), green, FABRIC, CFrame.Angles(0, math.rad(90), 0))
	end

	add(Vector3.new(5.2, 0.2, 5.2), Vector3.new(0, 0.1, 0), blue, FABRIC)

	local random = Random.new(11)

	for _ = 1, 70 do
		ball(0.55, Vector3.new(random:NextNumber(-2.3, 2.3), random:NextNumber(0.4, 1.4), random:NextNumber(-2.3, 2.3)), rainbow[random:NextInteger(1, #rainbow)], PLASTIC)
	end
end)

item('Slide', 3, 7, 6, function()
	for _, x in {-1, 1} do
		for _, z in {2.1, 3.3} do
			add(Vector3.new(0.3, 5, 0.3), Vector3.new(x * 1.2, 2.5, z), red, PLASTIC)
		end

		add(Vector3.new(0.2, 1, 1.4), Vector3.new(x * 1.2, 5.6, 2.7), red, PLASTIC)
	end

	add(Vector3.new(2.7, 0.3, 1.5), Vector3.new(0, 4.6, 2.7), yellow, PLASTIC)

	for rung = 1, 4 do
		add(Vector3.new(2.4, 0.15, 0.2), Vector3.new(0, rung * 1.05, 3.4), blue, PLASTIC)
	end

	local slope = math.atan2(4.4, 5.2)
	local length = math.sqrt(4.4 ^ 2 + 5.2 ^ 2)

	add(Vector3.new(2, 0.2, length), Vector3.new(0, 2.35, -0.6), green, PLASTIC, Enum.PartType.Block, CFrame.Angles(-slope, 0, 0))

	for _, x in {-1, 1} do
		add(Vector3.new(0.25, 0.6, length), Vector3.new(x * 1.05, 2.6, -0.6), Color3.fromRGB(90, 180, 70), PLASTIC, Enum.PartType.Block, CFrame.Angles(-slope, 0, 0))
	end

	add(Vector3.new(2, 0.2, 0.8), Vector3.new(0, 0.2, -3.3), green, PLASTIC)
end)

item('Telescope', 2, 2, 4.5, function()
	for leg = 1, 3 do
		local angle = leg / 3 * math.pi * 2

		add(Vector3.new(0.12, 3.2, 0.12), Vector3.new(math.cos(angle) * 0.45, 1.5, math.sin(angle) * 0.45), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(math.sin(angle) * 0.28, 0, -math.cos(angle) * 0.28))
	end

	ball(0.4, Vector3.new(0, 3.1, 0), gold, METAL)
	rod(2.6, 0.5, Vector3.new(0, 3.6, -0.3), navy, METAL, CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(0, 0, math.rad(30)))
	rod(0.3, 0.65, Vector3.new(0, 4.25, -1.4), gold, METAL, CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(0, 0, math.rad(30)))
	rod(0.5, 0.25, Vector3.new(0, 3, 0.8), gold, METAL, CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(0, 0, math.rad(30)))

	for star = 1, 3 do
		ball(0.15, Vector3.new(star * 0.3 - 0.6, 4.6, -1.6), yellow, NEON)
	end
end)

item('Mailbox', 2, 2, 4, function()
	add(Vector3.new(0.4, 3, 0.4), Vector3.new(0, 1.5, 0), wood, WOOD)
	add(Vector3.new(1, 0.9, 1.8), Vector3.new(0, 3.3, 0), Color3.fromRGB(70, 120, 220), METAL)
	rod(1.8, 1, Vector3.new(0, 3.75, 0), Color3.fromRGB(70, 120, 220), METAL, CFrame.Angles(0, math.rad(90), 0))
	add(Vector3.new(0.1, 1, 0.12), Vector3.new(0.55, 4.1, 0.3), red, METAL)
	add(Vector3.new(0.12, 0.4, 0.5), Vector3.new(0.6, 4.6, 0.3), red, METAL)
	add(Vector3.new(0.9, 1, 0.08), Vector3.new(0, 3.5, -0.92), Color3.fromRGB(60, 100, 200), METAL)
	add(Vector3.new(0.7, 0.45, 0.05), Vector3.new(0, 3.95, -0.85), white, PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, 0))
end)

item('PicketFence', 6, 1, 2.5, function()
	for _, y in {0.7, 1.7} do
		add(Vector3.new(6, 0.25, 0.12), Vector3.new(0, y, 0.12), white, WOOD)
	end

	for post = 0, 9 do
		local x = -2.7 + post * 0.6

		add(Vector3.new(0.4, 2.1, 0.12), Vector3.new(x, 1.05, -0.02), white, WOOD)
		wedge(Vector3.new(0.12, 0.3, 0.2), Vector3.new(x - 0.1, 2.25, -0.02), white, WOOD, CFrame.Angles(0, math.rad(90), 0))
		wedge(Vector3.new(0.12, 0.3, 0.2), Vector3.new(x + 0.1, 2.25, -0.02), white, WOOD, CFrame.Angles(0, math.rad(-90), 0))
	end
end)

item('FlowerBed', 4, 2, 1.5, function()
	add(Vector3.new(4, 0.6, 2), Vector3.new(0, 0.3, 0), lightWood, WOOD)
	add(Vector3.new(3.7, 0.1, 1.7), Vector3.new(0, 0.62, 0), darkWood, GRASS)

	local colors = {red, yellow, pink, purple, orange, white}

	for index = 0, 11 do
		local x = -1.5 + (index % 6) * 0.6
		local z = if index < 6 then -0.4 else 0.4
		local height = 0.4 + (index % 3) * 0.15

		add(Vector3.new(0.08, height, 0.08), Vector3.new(x, 0.65 + height / 2, z), leaf, GRASS)
		ball(0.35, Vector3.new(x, 0.75 + height, z), colors[index % #colors + 1], PLASTIC)
		ball(0.15, Vector3.new(x, 0.78 + height, z - 0.12), yellow, NEON)
	end
end)

item('GardenGnome', 2, 2, 2.6, function()
	cyl(0.8, 0.9, Vector3.new(0, 0.45, 0), blue, PLASTIC)
	ball(0.7, Vector3.new(0, 1.2, 0), skin, PLASTIC)
	ball(0.25, Vector3.new(0, 1.15, -0.36), Color3.fromRGB(255, 160, 150), PLASTIC)
	wedge(Vector3.new(0.7, 0.6, 0.35), Vector3.new(0, 0.85, -0.28), white, PLASTIC, CFrame.Angles(math.rad(180), 0, 0))
	cyl(0.85, 0.2, Vector3.new(0, 1.7, 0), red, PLASTIC)
	wedge(Vector3.new(0.7, 0.9, 0.35), Vector3.new(0, 2.2, 0.17), red, PLASTIC)
	wedge(Vector3.new(0.7, 0.9, 0.35), Vector3.new(0, 2.2, -0.17), red, PLASTIC, CFrame.Angles(0, math.rad(180), 0))

	for _, x in {-1, 1} do
		ball(0.12, Vector3.new(x * 0.15, 1.3, -0.33), dark, PLASTIC)
		ball(0.3, Vector3.new(x * 0.25, 0.08, -0.15), darkWood, PLASTIC)
	end

	ball(0.25, Vector3.new(0.45, 0.8, -0.1), skin, PLASTIC)
	add(Vector3.new(0.08, 0.6, 0.08), Vector3.new(0.5, 1.05, -0.1), wood, WOOD)
end)

item('Doghouse', 4, 4, 4.5, function()
	add(Vector3.new(3.6, 2.6, 3.6), Vector3.new(0, 1.3, 0), Color3.fromRGB(230, 90, 80), WOOD)
	wedge(Vector3.new(3.6, 1.4, 1.8), Vector3.new(0, 3.3, -0.9), Color3.fromRGB(230, 90, 80), WOOD, CFrame.Angles(0, math.rad(180), 0))
	wedge(Vector3.new(3.6, 1.4, 1.8), Vector3.new(0, 3.3, 0.9), Color3.fromRGB(230, 90, 80), WOOD)

	for _, side in {-1, 1} do
		add(Vector3.new(4, 0.25, 2.6), Vector3.new(0, 3.3, side * 1.05), Color3.fromRGB(80, 60, 70), WOOD, Enum.PartType.Block, CFrame.Angles(side * math.rad(38), 0, 0))
	end

	add(Vector3.new(1.4, 1.7, 0.1), Vector3.new(0, 0.85, -1.81), dark, PLASTIC)
	blob(Vector3.new(1.4, 1.4, 0.1), Vector3.new(0, 1.7, -1.81), dark, PLASTIC)
	add(Vector3.new(1.6, 0.5, 0.1), Vector3.new(0, 2.85, -1.85), white, WOOD)
	add(Vector3.new(0.4, 0.15, 0.05), Vector3.new(0, 2.85, -1.91), Color3.fromRGB(230, 90, 80), PLASTIC)
	blob(Vector3.new(0.8, 0.3, 0.8), Vector3.new(1.3, 0.15, -1.95), steel, METAL)
	add(Vector3.new(0.6, 0.15, 0.2), Vector3.new(-1.3, 0.1, -1.95), cream, PLASTIC)
	ball(0.3, Vector3.new(-1.6, 0.12, -1.95), cream, PLASTIC)
	ball(0.3, Vector3.new(-1, 0.12, -1.95), cream, PLASTIC)
end)

item('Swing', 6, 4, 7, function()
	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.35, 7.2, 0.35), Vector3.new(x * 2.7, 3.4, z * 0.9), red, METAL, Enum.PartType.Block, CFrame.Angles(z * math.rad(-14), 0, 0))
		end
	end

	rod(6, 0.4, Vector3.new(0, 6.9, 0), blue, METAL)

	for index, x in {-1.2, 1.2} do
		for _, side in {-0.5, 0.5} do
			add(Vector3.new(0.06, 4.6, 0.06), Vector3.new(x + side, 4.55, 0), grey, METAL)
		end

		add(Vector3.new(1.3, 0.2, 0.7), Vector3.new(x, 2.2, 0), if index == 1 then yellow else green, PLASTIC)
	end
end)

item('SwimmingPool', 8, 6, 1.4, function()
	add(Vector3.new(8, 1, 6), Vector3.new(0, 0.5, 0), Color3.fromRGB(240, 240, 245), Enum.Material.CeramicTiles)
	add(Vector3.new(7, 0.3, 5), Vector3.new(0, 0.88, 0), water, GLASS).Transparency = 0.1
	add(Vector3.new(7, 0.05, 5), Vector3.new(0, 1.04, 0), Color3.fromRGB(180, 235, 255), NEON).Transparency = 0.75

	for _, x in {-1, 1} do
		add(Vector3.new(0.12, 1.4, 0.12), Vector3.new(3.3, 1.1, x * 0.35), steel, METAL)
	end

	add(Vector3.new(0.1, 0.1, 0.8), Vector3.new(3.3, 1.8, 0), steel, METAL)
	cyl(1.4, 0.35, Vector3.new(-1.5, 1.1, 0.8), Color3.fromRGB(255, 120, 160), PLASTIC)
	cyl(0.7, 0.37, Vector3.new(-1.5, 1.1, 0.8), water, GLASS)
	ball(0.9, Vector3.new(1, 1.35, -1.2), white, PLASTIC)
	blob(Vector3.new(0.95, 0.2, 0.95), Vector3.new(1, 1.35, -1.2), red, PLASTIC)
	ball(0.7, Vector3.new(-2.6, 1.25, -1.6), yellow, PLASTIC)
	ball(0.4, Vector3.new(-2.6, 1.65, -1.85), yellow, PLASTIC)
end)

item('Bench', 5, 2, 3, function()
	for _, x in {-1, 1} do
		add(Vector3.new(0.3, 1.6, 1.6), Vector3.new(x * 2.2, 0.8, 0), dark, METAL)
		add(Vector3.new(0.3, 1.3, 0.3), Vector3.new(x * 2.2, 2.2, 0.65), dark, METAL)
		add(Vector3.new(0.35, 0.2, 1.4), Vector3.new(x * 2.25, 1.75, -0.1), dark, METAL)
	end

	for slat = 0, 3 do
		add(Vector3.new(5, 0.15, 0.32), Vector3.new(0, 1.55, -0.55 + slat * 0.38), lightWood, WOOD)
	end

	for slat = 0, 2 do
		add(Vector3.new(5, 0.3, 0.12), Vector3.new(0, 2.05 + slat * 0.4, 0.7), lightWood, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
	end

	blob(Vector3.new(0.4, 0.4, 0.55), Vector3.new(1.4, 1.85, 0), white, PLASTIC)
	ball(0.25, Vector3.new(1.4, 2.1, -0.2), white, PLASTIC)
	add(Vector3.new(0.12, 0.08, 0.15), Vector3.new(1.4, 2.08, -0.35), orange, PLASTIC)
end)

item('Tree', 4, 4, 12, function()
	cyl(1.2, 6.5, Vector3.new(0, 3.25, 0), Color3.fromRGB(120, 80, 50), WOOD)
	rod(2.2, 0.5, Vector3.new(0.8, 5.5, 0), Color3.fromRGB(120, 80, 50), WOOD, CFrame.Angles(0, 0, math.rad(45)))
	ball(5.5, Vector3.new(0, 8.3, 0), leaf, GRASS)
	ball(3.6, Vector3.new(1.8, 7.6, 0.8), Color3.fromRGB(90, 185, 80), GRASS)
	ball(3.4, Vector3.new(-1.7, 7.8, -0.6), Color3.fromRGB(80, 175, 75), GRASS)
	ball(3.2, Vector3.new(0.3, 10.4, 0.2), Color3.fromRGB(100, 195, 85), GRASS)

	for index = 1, 7 do
		local angle = index / 7 * math.pi * 2

		ball(0.45, Vector3.new(math.cos(angle) * 2.6, 8 + math.sin(index) * 1.2, math.sin(angle) * 2.6), red, PLASTIC)
	end

	for root = 1, 4 do
		local angle = root / 4 * math.pi * 2

		add(Vector3.new(1.2, 0.35, 0.4), Vector3.new(math.cos(angle) * 0.7, 0.15, math.sin(angle) * 0.7), Color3.fromRGB(120, 80, 50), WOOD, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
	end
end)

print('Furniture v2 built!', #folder:GetChildren())
