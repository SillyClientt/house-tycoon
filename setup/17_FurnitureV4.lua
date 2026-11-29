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
local rope = Color3.fromRGB(215, 190, 145)
local fur = Color3.fromRGB(255, 165, 70)

local rainbow = {red, orange, yellow, green, blue, purple}
local stone = Color3.fromRGB(175, 170, 165)
local glassBlue = Color3.fromRGB(190, 225, 255)
local warm = Color3.fromRGB(255, 220, 150)
local STORY = 10

local function steps(Count: number, Width: number, Depth: number, Color: Color3, Material: Enum.Material, Trim: Color3?)
	local rise = STORY / Count
	local run = Depth / Count

	for index = 1, Count do
		local height = rise * index
		local z = -Depth / 2 + run * (index - 0.5)

		add(Vector3.new(Width, height, run), Vector3.new(0, height / 2, z), Color, Material)

		if Trim then
			add(Vector3.new(Width, 0.12, run + 0.05), Vector3.new(0, height - 0.06, z), Trim, PLASTIC)
		end
	end
end

local function rail(Width: number, Depth: number, Color: Color3, Material: Enum.Material?)
	for _, x in {-1, 1} do
		local angle = math.atan2(STORY, Depth)
		local length = math.sqrt(STORY ^ 2 + Depth ^ 2)

		add(Vector3.new(0.25, 0.25, length), Vector3.new(x * (Width / 2 - 0.15), STORY / 2 + 3, 0), Color, Material or METAL, Enum.PartType.Block, CFrame.Angles(-angle, 0, 0))

		for post = 0, 3 do
			local z = -Depth / 2 + Depth * (post + 0.5) / 4
			local floor = STORY * (z + Depth / 2) / Depth

			add(Vector3.new(0.2, 3, 0.2), Vector3.new(x * (Width / 2 - 0.15), floor + 1.5, z), Color, Material or METAL)
		end
	end
end

item('WoodStairs', 4, 12, STORY, function()
	steps(12, 4, 12, wood, WOOD, lightWood)
	rail(4, 12, darkWood, WOOD)
end)

item('StoneStairs', 4, 12, STORY, function()
	steps(12, 4, 12, stone, Enum.Material.Slate, Color3.fromRGB(140, 135, 130))
	rail(4, 12, Color3.fromRGB(60, 60, 70), METAL)
end)

item('GlassStairs', 4, 12, STORY, function()
	local rise = STORY / 12
	local run = 1

	for index = 1, 12 do
		local tread = add(Vector3.new(4, 0.3, run), Vector3.new(0, rise * index - 0.15, -6 + run * (index - 0.5)), glassBlue, GLASS)
		tread.Transparency = 0.25
		add(Vector3.new(0.3, 0.3, run), Vector3.new(0, rise * index - 0.3, -6 + run * (index - 0.5)), steel, METAL)
	end

	add(Vector3.new(0.4, 0.4, 15.6), Vector3.new(0, STORY / 2 - 0.3, 0), steel, METAL, Enum.PartType.Block, CFrame.Angles(-math.atan2(STORY, 12), 0, 0))

	for _, x in {-1, 1} do
		local panel = add(Vector3.new(0.15, 3, 15.6), Vector3.new(x * 1.9, STORY / 2 + 1.5, 0), glassBlue, GLASS, Enum.PartType.Block, CFrame.Angles(-math.atan2(STORY, 12), 0, 0))
		panel.Transparency = 0.5
		panel.CanCollide = false
	end
end)

item('SpiralStairs', 8, 8, STORY, function()
	cyl(0.8, STORY, Vector3.new(0, STORY / 2, 0), steel, METAL)

	for index = 1, 16 do
		local angle = math.rad(index * 22.5)
		local height = STORY / 16 * index

		add(Vector3.new(3.4, 0.35, 1.7), Vector3.new(math.cos(angle) * 2, height - 0.175, math.sin(angle) * 2), if index % 2 == 0 then wood else lightWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
		add(Vector3.new(0.15, 2.8, 0.15), Vector3.new(math.cos(angle) * 3.6, height + 1.4, math.sin(angle) * 3.6), dark, METAL)
	end

	add(Vector3.new(8, 0.3, 8), Vector3.new(0, 0.15, 0), Color3.fromRGB(120, 120, 130), METAL).Transparency = 0.6
end)

item('Ladder', 4, 4, STORY, function()
	local truss = Instance.new('TrussPart')
	truss.Anchored = true
	truss.Size = Vector3.new(2, STORY, 2)
	truss.CFrame = CFrame.new(0, STORY / 2, 1)
	truss.Color = orange
	truss.Material = METAL
	truss.Style = Enum.Style.AlternatingSupports
	truss.Parent = current

	for _, x in {-1, 1} do
		add(Vector3.new(0.3, STORY, 0.3), Vector3.new(x * 1.2, STORY / 2, 0), yellow, METAL)
	end
end)

item('Elevator', 4, 4, STORY, function()
	add(Vector3.new(4, 0.3, 4), Vector3.new(0, 0.15, 0), steel, METAL)
	add(Vector3.new(4, 0.3, 4), Vector3.new(0, 9.35, 0), steel, METAL)
	add(Vector3.new(4, 9, 0.2), Vector3.new(0, 4.8, 1.9), Color3.fromRGB(230, 230, 240), METAL)

	for _, x in {-1, 1} do
		local side = add(Vector3.new(0.2, 9, 4), Vector3.new(x * 1.9, 4.8, 0), glassBlue, GLASS)
		side.Transparency = 0.45
	end

	add(Vector3.new(0.6, 1.2, 0.1), Vector3.new(1.2, 4, 1.75), dark, PLASTIC)
	ball(0.25, Vector3.new(1.2, 4.3, 1.68), green, NEON)
	ball(0.25, Vector3.new(1.2, 3.7, 1.68), red, NEON)
	glow(add(Vector3.new(2, 0.1, 2), Vector3.new(0, 9.15, 0), warm, NEON), warm, 12)
	add(Vector3.new(4.2, 0.6, 0.3), Vector3.new(0, 9.7, -2), gold, METAL)
end)

item('TableLamp', 2, 2, 3, function()
	cyl(1, 0.3, Vector3.new(0, 0.15, 0), gold, METAL)
	cyl(0.2, 1.6, Vector3.new(0, 1.1, 0), gold, METAL)
	local shade = cyl(1.6, 1.1, Vector3.new(0, 2.35, 0), cream, FABRIC)
	glow(shade, warm, 14)
end)

item('DeskLamp', 2, 2, 3, function()
	cyl(1.2, 0.2, Vector3.new(0, 0.1, 0), dark, METAL)
	rod(1.6, 0.15, Vector3.new(0, 0.9, 0.2), dark, METAL, CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(0, 0, math.rad(15)))
	rod(1.2, 0.15, Vector3.new(0, 1.9, -0.2), dark, METAL, CFrame.Angles(math.rad(-50), 0, 0) * CFrame.Angles(0, 0, math.rad(90)))
	local head = blob(Vector3.new(0.9, 0.6, 0.9), Vector3.new(0, 2.3, -0.6), green, PLASTIC)
	glow(head, Color3.fromRGB(255, 245, 220), 12)
end)

item('Chandelier', 4, 4, STORY, function()
	rod(2.6, 0.12, Vector3.new(0, STORY - 1.3, 0), gold, METAL, CFrame.Angles(0, 0, math.rad(90)))
	cyl(1.2, 0.5, Vector3.new(0, STORY - 2.8, 0), gold, METAL)

	for index = 1, 6 do
		local angle = index / 6 * math.pi * 2
		local x, z = math.cos(angle) * 1.4, math.sin(angle) * 1.4

		rod(1.5, 0.1, Vector3.new(x / 2, STORY - 3, z / 2), gold, METAL, CFrame.Angles(0, -angle, 0))
		ball(0.35, Vector3.new(x, STORY - 2.75, z), warm, NEON)

		for drop = 1, 2 do
			ball(0.25, Vector3.new(x * 0.8, STORY - 3.2 - drop * 0.35, z * 0.8), glassBlue, GLASS)
		end
	end

	glow(ball(0.6, Vector3.new(0, STORY - 3.3, 0), warm, NEON), warm, 26)
end)

item('CeilingLight', 2, 2, STORY, function()
	rod(2, 0.1, Vector3.new(0, STORY - 1, 0), dark, METAL, CFrame.Angles(0, 0, math.rad(90)))
	local shade = add(Vector3.new(1.8, 1, 1.8), Vector3.new(0, STORY - 2.4, 0), teal, PLASTIC)
	local mesh = Instance.new('SpecialMesh')
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.new(1, 0.6, 1)
	mesh.Parent = shade
	glow(ball(0.6, Vector3.new(0, STORY - 2.8, 0), warm, NEON), warm, 22)
end)

item('NeonSign', 4, 1, 5, function()
	add(Vector3.new(3.6, 3.4, 0.2), Vector3.new(0, 2.9, 0.35), Color3.fromRGB(30, 25, 45), PLASTIC)

	for index = 0, 5 do
		local angle = math.rad(index * 30)
		ball(0.45, Vector3.new(math.sin(angle) * 0.8 - 0.55, 3.2 - (1 - math.cos(angle)) * 0.8, 0.2), pink, NEON)
		ball(0.45, Vector3.new(-math.sin(angle) * 0.8 + 0.55, 3.2 - (1 - math.cos(angle)) * 0.8, 0.2), pink, NEON)
	end

	glow(ball(0.45, Vector3.new(0, 1.7, 0.2), pink, NEON), pink, 14)
	add(Vector3.new(0.3, 1.2, 0.3), Vector3.new(0, 0.6, 0.35), dark, METAL)
end)

item('StringLights', 4, 1, 6, function()
	for _, x in {-1.8, 1.8} do
		add(Vector3.new(0.2, 6, 0.2), Vector3.new(x, 3, 0), darkWood, WOOD)
	end

	for index = 0, 10 do
		local x = -1.8 + index * 0.36
		local sag = math.sin(index / 10 * math.pi) * 0.8

		ball(0.3, Vector3.new(x, 5.6 - sag, 0), rainbow[index % #rainbow + 1], NEON)
		ball(0.3, Vector3.new(x, 4.2 - sag * 0.7, 0), rainbow[(index + 3) % #rainbow + 1], NEON)
	end

	glow(add(Vector3.new(0.1, 0.1, 0.1), Vector3.new(0, 5, 0), warm, NEON), warm, 14)
end)

item('StarLamp', 2, 2, 2, function()
	cyl(1.2, 0.3, Vector3.new(0, 0.15, 0), navy, PLASTIC)
	local star = add(Vector3.new(1.4, 1.4, 0.4), Vector3.new(0, 1.1, 0), yellow, NEON, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(45)))
	add(Vector3.new(1.4, 1.4, 0.4), Vector3.new(0, 1.1, 0), yellow, NEON)
	glow(star, Color3.fromRGB(255, 230, 120), 10)
end)

item('MushroomLamp', 2, 2, 3, function()
	cyl(0.7, 1.6, Vector3.new(0, 0.8, 0), cream, PLASTIC)
	local cap = blob(Vector3.new(2, 1.2, 2), Vector3.new(0, 1.9, 0), red, NEON)

	for index = 1, 5 do
		local angle = index * 1.25
		ball(0.3, Vector3.new(math.cos(angle) * 0.6, 2.4, math.sin(angle) * 0.6), white, PLASTIC)
	end

	glow(cap, Color3.fromRGB(255, 150, 140), 12)
end)

item('ArcLamp', 4, 2, 8, function()
	add(Vector3.new(1.2, 0.4, 1.2), Vector3.new(-1.4, 0.2, 0), Color3.fromRGB(240, 240, 245), MARBLE)
	rod(5, 0.2, Vector3.new(-1.4, 2.9, 0), steel, METAL, CFrame.Angles(0, 0, math.rad(90)))

	for index = 1, 6 do
		local angle = math.rad(index * 15)
		add(Vector3.new(0.2, 0.7, 0.2), Vector3.new(-1.4 + math.sin(angle) * 2.2, 5.3 + math.cos(angle) * 1.6, 0), steel, METAL, Enum.PartType.Block, CFrame.Angles(0, 0, -angle))
	end

	local shade = blob(Vector3.new(1.6, 1, 1.6), Vector3.new(1.2, 6.3, 0), Color3.fromRGB(230, 230, 235), METAL)
	glow(shade, warm, 18)
end)

item('GardenLamp', 2, 2, 6, function()
	cyl(0.9, 0.4, Vector3.new(0, 0.2, 0), dark, METAL)
	cyl(0.3, 4.6, Vector3.new(0, 2.6, 0), dark, METAL)
	local lantern = add(Vector3.new(1, 1.1, 1), Vector3.new(0, 5.3, 0), warm, NEON)
	add(Vector3.new(1.3, 0.25, 1.3), Vector3.new(0, 5.95, 0), dark, METAL)
	glow(lantern, warm, 18)
end)

item('Spotlight', 2, 2, 4, function()
	for index = 1, 3 do
		local angle = index / 3 * math.pi * 2
		add(Vector3.new(0.15, 2.4, 0.15), Vector3.new(math.cos(angle) * 0.5, 1.1, math.sin(angle) * 0.5), dark, METAL, Enum.PartType.Block, CFrame.Angles(math.sin(angle) * 0.3, 0, -math.cos(angle) * 0.3))
	end

	local head = cyl(1.2, 1.4, Vector3.new(0, 2.8, 0), dark, METAL)
	head.CFrame = CFrame.new(0, 2.8, 0) * CFrame.Angles(math.rad(-30), 0, 0) * CFrame.Angles(0, 0, math.rad(90))
	local lens = cyl(1, 0.1, Vector3.new(0, 3.2, -0.6), Color3.fromRGB(255, 255, 230), NEON)
	glow(lens, Color3.fromRGB(255, 255, 230), 20)
end)

item('CampLantern', 2, 2, 2, function()
	cyl(1, 0.3, Vector3.new(0, 0.15, 0), green, METAL)
	local glass = cyl(0.8, 1, Vector3.new(0, 0.8, 0), warm, NEON)
	cyl(1, 0.2, Vector3.new(0, 1.4, 0), green, METAL)
	rod(0.8, 0.1, Vector3.new(0, 1.75, 0), dark, METAL)
	glow(glass, warm, 12)
end)

local function cushion(Size: Vector3, Position: Vector3, Color: Color3, Angles: CFrame?)
	return add(Size, Position, Color, FABRIC, Enum.PartType.Block, Angles)
end

local function sofaBlock(Width: number, Depth: number, Position: Vector3, Color: Color3, Turn: number)
	local turn = CFrame.Angles(0, math.rad(Turn), 0)
	local base = CFrame.new(Position) * turn

	local function put(Size: Vector3, Offset: Vector3, Shade: Color3)
		local part = add(Size, Vector3.zero, Shade, FABRIC)
		part.CFrame = base * CFrame.new(Offset)
	end

	put(Vector3.new(Width, 1.2, Depth), Vector3.new(0, 0.9, 0), Color)
	put(Vector3.new(Width, 2, 0.8), Vector3.new(0, 2, Depth / 2 - 0.4), Color:Lerp(Color3.new(0, 0, 0), 0.15))
	put(Vector3.new(Width - 0.4, 0.4, Depth - 1), Vector3.new(0, 1.7, -0.3), Color:Lerp(Color3.new(1, 1, 1), 0.2))
end

item('CornerSofa', 8, 8, 4, function()
	sofaBlock(8, 3, Vector3.new(0, 0, 2.5), teal, 0)
	sofaBlock(5, 3, Vector3.new(2.5, 0, -1.5), teal, 90)

	for _, x in {-3.6, 3.6} do
		add(Vector3.new(0.8, 0.3, 0.8), Vector3.new(x, 0.15, 3.6), darkWood, WOOD)
	end

	cushion(Vector3.new(1.2, 1.2, 0.4), Vector3.new(-2, 2.4, 3.3), yellow, CFrame.Angles(math.rad(-15), 0, 0))
	cushion(Vector3.new(1.2, 1.2, 0.4), Vector3.new(3.3, 2.4, -1), pink, CFrame.Angles(0, math.rad(90), math.rad(15)))
end)

item('LoveSeat', 6, 3, 4, function()
	sofaBlock(6, 3, Vector3.new(0, 0, 0), pink, 0)

	for _, x in {-1, 1} do
		add(Vector3.new(0.7, 2, 3), Vector3.new(x * 2.65, 1.3, 0), Color3.fromRGB(230, 110, 160), FABRIC)
	end

	cushion(Vector3.new(1.1, 1.1, 0.4), Vector3.new(-1.2, 2.3, 0.8), white)
end)

item('Sectional', 12, 4, 4, function()
	sofaBlock(12, 4, Vector3.new(0, 0, 0), Color3.fromRGB(110, 120, 140), 0)

	for index = -1, 1 do
		cushion(Vector3.new(3.4, 1.8, 0.5), Vector3.new(index * 3.8, 2.4, 1.1), Color3.fromRGB(130, 140, 160), CFrame.Angles(math.rad(-12), 0, 0))
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.8, 2.2, 4), Vector3.new(x * 5.6, 1.4, 0), Color3.fromRGB(95, 105, 125), FABRIC)
	end
end)

item('TVStand', 8, 2, 6, function()
	add(Vector3.new(8, 1.8, 2), Vector3.new(0, 0.9, 0), darkWood, WOOD)

	for _, x in {-2, 2} do
		add(Vector3.new(3.6, 1.2, 0.1), Vector3.new(x, 0.9, -1), wood, WOOD)
		knob(Vector3.new(x, 0.9, -1.1))
	end

	add(Vector3.new(6.4, 3.6, 0.3), Vector3.new(0, 4, 0.3), dark, PLASTIC)
	add(Vector3.new(6, 3.2, 0.1), Vector3.new(0, 4, 0.12), Color3.fromRGB(70, 140, 220), NEON).Transparency = 0.2
	add(Vector3.new(1, 0.4, 0.6), Vector3.new(0, 2, 0.3), dark, PLASTIC)
end)

item('RockingChair', 3, 4, 5, function()
	for _, x in {-1.2, 1.2} do
		for index = 0, 5 do
			local angle = math.rad(-40 + index * 16)
			add(Vector3.new(0.25, 0.25, 0.75), Vector3.new(x, 0.3 + (1 - math.cos(angle)) * 1.5, math.sin(angle) * 2.1), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(angle, 0, 0))
		end

		add(Vector3.new(0.25, 1.4, 0.25), Vector3.new(x, 1.1, -0.9), wood, WOOD)
		add(Vector3.new(0.25, 4.2, 0.25), Vector3.new(x, 2.4, 1.1), wood, WOOD)
	end

	add(Vector3.new(2.6, 0.3, 2.2), Vector3.new(0, 1.8, 0.1), wood, WOOD)
	add(Vector3.new(2.6, 2.6, 0.25), Vector3.new(0, 3.4, 1.2), wood, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
	cushion(Vector3.new(2.2, 0.3, 2), Vector3.new(0, 2.05, 0.1), red)
end)

item('Ottoman', 2, 2, 2, function()
	cyl(1.9, 1.2, Vector3.new(0, 0.8, 0), purple, FABRIC)
	cyl(1.7, 0.2, Vector3.new(0, 1.5, 0), Color3.fromRGB(190, 150, 255), FABRIC)

	for index = 1, 4 do
		local angle = index * math.pi / 2 + 0.78
		add(Vector3.new(0.2, 0.3, 0.2), Vector3.new(math.cos(angle) * 0.6, 0.15, math.sin(angle) * 0.6), gold, METAL)
	end
end)

item('Fishbowl', 2, 2, 2, function()
	cyl(1.4, 0.4, Vector3.new(0, 0.2, 0), darkWood, WOOD)
	ball(1.5, Vector3.new(0, 1.15, 0), water, GLASS).Transparency = 0.5
	blob(Vector3.new(0.5, 0.3, 0.2), Vector3.new(0.1, 1.1, 0), orange, PLASTIC)
	wedge(Vector3.new(0.05, 0.3, 0.2), Vector3.new(-0.25, 1.1, 0), orange, PLASTIC, CFrame.Angles(0, math.rad(90), 0))
	add(Vector3.new(0.6, 0.15, 0.6), Vector3.new(0, 0.5, 0), yellow, Enum.Material.Sand)
end)

item('TallPlant', 2, 2, 7, function()
	cyl(1.6, 1.6, Vector3.new(0, 0.8, 0), white, Enum.Material.SmoothPlastic)
	cyl(0.25, 3, Vector3.new(0, 3, 0), darkWood, WOOD)

	for index = 1, 9 do
		local angle = index * 2.4
		local height = 3 + index * 0.4

		blob(Vector3.new(1.4, 0.2, 0.9), Vector3.new(math.cos(angle) * 0.7, height, math.sin(angle) * 0.7), if index % 2 == 0 then leaf else green, GRASS, CFrame.Angles(0, -angle, math.rad(20)))
	end
end)

item('HangingPlant', 2, 2, STORY, function()
	for index = 1, 3 do
		local angle = index / 3 * math.pi * 2
		add(Vector3.new(0.08, 3, 0.08), Vector3.new(math.cos(angle) * 0.4, STORY - 1.6, math.sin(angle) * 0.4), rope, FABRIC)
	end

	cyl(1.2, 0.8, Vector3.new(0, STORY - 3.4, 0), clay, Enum.Material.Brick)

	for index = 1, 8 do
		local angle = index * 0.8
		add(Vector3.new(0.2, 1.6 + (index % 3) * 0.5, 0.2), Vector3.new(math.cos(angle) * 0.55, STORY - 4.2 - (index % 3) * 0.25, math.sin(angle) * 0.55), green, GRASS)
		ball(0.5, Vector3.new(math.cos(angle) * 0.5, STORY - 3, math.sin(angle) * 0.5), leaf, GRASS)
	end
end)

item('SquareRug', 8, 8, 1, function()
	add(Vector3.new(8, 0.1, 8), Vector3.new(0, 0.05, 0), navy, Enum.Material.Carpet)
	add(Vector3.new(7, 0.11, 7), Vector3.new(0, 0.055, 0), cream, Enum.Material.Carpet)
	add(Vector3.new(5, 0.12, 5), Vector3.new(0, 0.06, 0), Color3.fromRGB(200, 90, 90), Enum.Material.Carpet)
	add(Vector3.new(2, 0.13, 2), Vector3.new(0, 0.065, 0), gold, Enum.Material.Carpet, Enum.PartType.Block, CFrame.Angles(0, math.rad(45), 0))
end)

item('FloorCushions', 4, 4, 1, function()
	for index, color in {orange, teal, pink, yellow} do
		local angle = index * math.pi / 2
		cushion(Vector3.new(1.7, 0.6, 1.7), Vector3.new(math.cos(angle) * 1, 0.3, math.sin(angle) * 1), color, CFrame.Angles(0, angle + 0.3, 0))
	end
end)

item('Bookcase', 6, 2, 8, function()
	add(Vector3.new(6, 8, 0.2), Vector3.new(0, 4, 0.9), darkWood, WOOD)

	for _, x in {-2.9, 0, 2.9} do
		add(Vector3.new(0.2, 8, 2), Vector3.new(x, 4, 0), wood, WOOD)
	end

	for row = 0, 4 do
		add(Vector3.new(6, 0.2, 2), Vector3.new(0, 0.1 + row * 1.95, 0), wood, WOOD)

		if row < 4 then
			for slot = 0, 9 do
				local x = -2.6 + slot * 0.55 + (if slot >= 5 then 0.25 else 0)
				local height = 1.1 + (slot * 7 % 5) * 0.12

				add(Vector3.new(0.4, height, 1.4), Vector3.new(x, 0.2 + row * 1.95 + height / 2, 0.1), rainbow[(row + slot) % #rainbow + 1], PLASTIC)
			end
		end
	end
end)

local function bedFrame(Width: number, Depth: number, Frame: Color3, Sheet: Color3, Height: number)
	add(Vector3.new(Width, Height, Depth), Vector3.new(0, Height / 2, 0), Frame, WOOD)
	add(Vector3.new(Width - 0.3, 0.8, Depth - 0.3), Vector3.new(0, Height + 0.4, 0), white, FABRIC)
	add(Vector3.new(Width - 0.2, 0.3, Depth * 0.65), Vector3.new(0, Height + 0.9, -Depth * 0.15), Sheet, FABRIC)
	add(Vector3.new(Width, 2.6, 0.4), Vector3.new(0, 1.3 + Height / 2, Depth / 2 - 0.2), Frame, WOOD)
end

item('KingBed', 8, 8, 4, function()
	bedFrame(8, 8, darkWood, navy, 1)
	add(Vector3.new(8, 3.6, 0.5), Vector3.new(0, 2.3, 3.75), Color3.fromRGB(70, 50, 80), FABRIC)

	for _, x in {-2, 2} do
		cushion(Vector3.new(3, 0.7, 1.4), Vector3.new(x, 2.25, 2.7), white)
	end

	cushion(Vector3.new(7.8, 0.15, 1.2), Vector3.new(0, 2.25, -2.6), gold)
end)

item('SingleBed', 4, 8, 3, function()
	bedFrame(4, 8, lightWood, green, 1)
	cushion(Vector3.new(2.6, 0.6, 1.2), Vector3.new(0, 2.15, 2.8), white)
	ball(0.8, Vector3.new(1, 2.3, 1.5), Color3.fromRGB(200, 150, 100), FABRIC)
end)

item('WaterBed', 8, 8, 3, function()
	add(Vector3.new(8, 1, 8), Vector3.new(0, 0.5, 0), white, PLASTIC)
	local mattress = add(Vector3.new(7.4, 1.2, 7.4), Vector3.new(0, 1.5, 0), water, GLASS)
	mattress.Transparency = 0.3
	cushion(Vector3.new(3, 0.6, 1.2), Vector3.new(-1.8, 2.4, 2.9), teal)
	cushion(Vector3.new(3, 0.6, 1.2), Vector3.new(1.8, 2.4, 2.9), teal)

	for index = 1, 3 do
		blob(Vector3.new(0.6, 0.15, 0.3), Vector3.new(-2 + index, 2.15, -1 + index * 0.6), orange, PLASTIC)
	end
end)

item('LoftBed', 4, 8, 8, function()
	for _, x in {-1.8, 1.8} do
		for _, z in {-3.8, 3.8} do
			add(Vector3.new(0.4, 8, 0.4), Vector3.new(x, 4, z), white, WOOD)
		end
	end

	add(Vector3.new(4, 0.5, 8), Vector3.new(0, 5.25, 0), white, WOOD)
	add(Vector3.new(3.6, 0.6, 7.6), Vector3.new(0, 5.8, 0), blue, FABRIC)
	add(Vector3.new(4, 0.9, 0.2), Vector3.new(0, 6.5, -3.9), white, WOOD)
	add(Vector3.new(3.6, 0.2, 2), Vector3.new(0, 2.6, 2.6), lightWood, WOOD)
	add(Vector3.new(0.6, 2.5, 0.6), Vector3.new(0, 1.25, 2.6), lightWood, WOOD)

	for step = 1, 5 do
		add(Vector3.new(0.15, 0.15, 1.2), Vector3.new(-2, step * 1, -2.6), yellow, METAL)
	end
end)

item('RocketBed', 4, 8, 8, function()
	add(Vector3.new(3.6, 1.6, 6.4), Vector3.new(0, 0.8, 0.4), white, PLASTIC)
	add(Vector3.new(3.2, 0.6, 6), Vector3.new(0, 1.9, 0.4), blue, FABRIC)
	wedge(Vector3.new(3.6, 2.5, 1.6), Vector3.new(0, 1.25, -3.2), red, PLASTIC)

	for _, x in {-1, 1} do
		wedge(Vector3.new(0.3, 2, 1.6), Vector3.new(x * 2, 1, 3.2), red, PLASTIC, CFrame.Angles(0, math.rad(180), 0))
	end

	cyl(3, 5.5, Vector3.new(0, 5.2, 3.2), white, PLASTIC)
	wedge(Vector3.new(3, 1.6, 1.5), Vector3.new(0, 8, 3.2), red, PLASTIC)
	cyl(1.2, 0.2, Vector3.new(0, 5.5, 1.7), water, GLASS).CFrame = CFrame.new(0, 5.5, 1.68) * CFrame.Angles(0, math.rad(90), 0)
	glow(ball(1, Vector3.new(0, 0.5, 4.2), orange, NEON), orange, 12)
end)

item('ClothesRack', 4, 2, 6, function()
	for _, x in {-1.8, 1.8} do
		add(Vector3.new(0.2, 5.6, 0.2), Vector3.new(x, 2.8, 0), steel, METAL)
		add(Vector3.new(0.2, 0.2, 1.8), Vector3.new(x, 0.1, 0), steel, METAL)
	end

	rod(3.8, 0.15, Vector3.new(0, 5.5, 0), steel, METAL)

	for index = 0, 5 do
		add(Vector3.new(0.5, 2.6, 1.4), Vector3.new(-1.4 + index * 0.56, 3.9, 0), rainbow[index + 1], FABRIC)
	end
end)

item('TreasureChest', 4, 2, 3, function()
	add(Vector3.new(3.6, 1.6, 2), Vector3.new(0, 0.8, 0), wood, WOOD)
	rod(3.6, 2, Vector3.new(0, 1.6, 0), darkWood, WOOD)

	for _, x in {-1.4, 0, 1.4} do
		add(Vector3.new(0.25, 2.8, 2.1), Vector3.new(x, 1.3, 0), gold, METAL)
	end

	add(Vector3.new(0.5, 0.6, 0.2), Vector3.new(0, 1.4, -1.05), gold, METAL)
end)

item('Dollhouse', 4, 2, 5, function()
	add(Vector3.new(4, 3.2, 2), Vector3.new(0, 1.6, 0), pink, WOOD)
	wedge(Vector3.new(4, 1.6, 1), Vector3.new(0, 4, -0.5), purple, WOOD)
	wedge(Vector3.new(4, 1.6, 1), Vector3.new(0, 4, 0.5), purple, WOOD, CFrame.Angles(0, math.rad(180), 0))

	for _, pos in {Vector3.new(-1, 0.9, -1.01), Vector3.new(1, 0.9, -1.01), Vector3.new(-1, 2.4, -1.01), Vector3.new(1, 2.4, -1.01)} do
		add(Vector3.new(1.4, 1, 0.05), pos, Color3.fromRGB(255, 240, 200), NEON).Transparency = 0.3
	end

	add(Vector3.new(4, 0.15, 2), Vector3.new(0, 1.6, 0), white, WOOD)
end)

item('Dino', 2, 4, 4, function()
	blob(Vector3.new(1.8, 1.8, 2.6), Vector3.new(0, 1.2, 0.3), green, FABRIC)
	blob(Vector3.new(1, 2, 1), Vector3.new(0, 2.6, -0.8), green, FABRIC)
	blob(Vector3.new(1.2, 1, 1.4), Vector3.new(0, 3.6, -1.2), green, FABRIC)
	ball(0.25, Vector3.new(-0.35, 3.8, -1.75), dark, PLASTIC)
	ball(0.25, Vector3.new(0.35, 3.8, -1.75), dark, PLASTIC)
	blob(Vector3.new(0.7, 0.6, 1.8), Vector3.new(0, 0.8, 1.8), green, FABRIC, CFrame.Angles(math.rad(-20), 0, 0))

	for index = 0, 3 do
		wedge(Vector3.new(0.15, 0.5, 0.5), Vector3.new(0, 2.2 + (3 - index) * 0.35, 0.9 - index * 0.5), yellow, FABRIC)
	end

	for _, x in {-0.6, 0.6} do
		cyl(0.6, 0.6, Vector3.new(x, 0.3, 0.6), green, FABRIC)
		cyl(0.6, 0.6, Vector3.new(x, 0.3, -0.4), green, FABRIC)
	end
end)

item('RockingHorse', 2, 4, 4, function()
	for _, x in {-0.7, 0.7} do
		for index = 0, 6 do
			local angle = math.rad(-45 + index * 15)
			add(Vector3.new(0.2, 0.2, 0.7), Vector3.new(x, 0.25 + (1 - math.cos(angle)) * 1.6, math.sin(angle) * 2), red, WOOD, Enum.PartType.Block, CFrame.Angles(angle, 0, 0))
		end

		add(Vector3.new(0.2, 1, 0.2), Vector3.new(x, 0.9, -0.8), lightWood, WOOD)
		add(Vector3.new(0.2, 1, 0.2), Vector3.new(x, 0.9, 0.8), lightWood, WOOD)
	end

	blob(Vector3.new(1.2, 1.1, 2.4), Vector3.new(0, 1.9, 0), Color3.fromRGB(240, 230, 220), WOOD)
	add(Vector3.new(0.7, 1.4, 0.7), Vector3.new(0, 2.8, -1), Color3.fromRGB(240, 230, 220), WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, 0))
	blob(Vector3.new(0.7, 0.7, 1.1), Vector3.new(0, 3.4, -1.4), Color3.fromRGB(240, 230, 220), WOOD)
	add(Vector3.new(0.2, 1.4, 0.5), Vector3.new(0, 3.2, -0.8), orange, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, 0))
	add(Vector3.new(1.3, 0.2, 0.9), Vector3.new(0, 2.45, 0.1), red, FABRIC)
end)

item('Oven', 4, 4, 4, function()
	add(Vector3.new(4, 3.6, 4), Vector3.new(0, 1.8, 0), steel, METAL)
	add(Vector3.new(3.4, 1.8, 0.1), Vector3.new(0, 1.5, -2), dark, GLASS)
	glow(add(Vector3.new(3, 1.4, 0.05), Vector3.new(0, 1.5, -1.98), orange, NEON), orange, 8)
	rod(3, 0.2, Vector3.new(0, 2.7, -2.15), dark, METAL)

	for x = -1.2, 1.2, 0.8 do
		cyl(0.4, 0.2, Vector3.new(x, 3.3, -2.05), dark, PLASTIC).CFrame = CFrame.new(x, 3.3, -2.05) * CFrame.Angles(0, math.rad(90), 0)
	end

	for _, pos in {Vector3.new(-1, 3.65, -0.8), Vector3.new(1, 3.65, -0.8), Vector3.new(-1, 3.65, 0.8), Vector3.new(1, 3.65, 0.8)} do
		cyl(1.2, 0.1, pos, dark, METAL)
	end
end)

item('DoubleFridge', 4, 4, 8, function()
	add(Vector3.new(4, 8, 4), Vector3.new(0, 4, 0), Color3.fromRGB(225, 230, 235), METAL)
	add(Vector3.new(0.05, 7.8, 0.1), Vector3.new(0, 4, -2), dark, PLASTIC)

	for _, x in {-0.3, 0.3} do
		add(Vector3.new(0.15, 3, 0.25), Vector3.new(x, 4.5, -2.15), steel, METAL)
	end

	add(Vector3.new(1.2, 1.6, 0.1), Vector3.new(-1, 5.5, -2.02), Color3.fromRGB(40, 60, 90), GLASS)
	glow(add(Vector3.new(0.9, 0.2, 0.05), Vector3.new(-1, 6, -2.05), teal, NEON), teal, 4)

	for index, color in {red, yellow, blue} do
		add(Vector3.new(0.5, 0.5, 0.05), Vector3.new(1 + (index - 2) * 0.55, 6 - index * 0.4, -2.04), color, PLASTIC)
	end
end)

item('KitchenSink', 4, 4, 4, function()
	add(Vector3.new(4, 3.4, 4), Vector3.new(0, 1.7, 0), white, WOOD)
	add(Vector3.new(4.1, 0.3, 4.1), Vector3.new(0, 3.55, 0), Color3.fromRGB(60, 60, 70), MARBLE)
	add(Vector3.new(2.6, 0.32, 2.2), Vector3.new(0, 3.56, -0.3), steel, METAL)
	add(Vector3.new(2.3, 0.1, 1.9), Vector3.new(0, 3.62, -0.3), water, GLASS).Transparency = 0.3
	rod(1.4, 0.2, Vector3.new(0, 4.3, 1.2), steel, METAL, CFrame.Angles(0, 0, math.rad(90)))
	rod(1, 0.18, Vector3.new(0, 4.95, 0.75), steel, METAL, CFrame.Angles(0, math.rad(90), 0))

	for _, x in {-1, 1} do
		add(Vector3.new(1.8, 2.8, 0.1), Vector3.new(x, 1.6, -2.02), lightWood, WOOD)
		knob(Vector3.new(x * 0.3, 2.4, -2.1))
	end
end)

item('Toaster', 2, 2, 2, function()
	add(Vector3.new(1.6, 1.1, 1), Vector3.new(0, 0.55, 0), red, METAL)

	for _, x in {-0.3, 0.3} do
		add(Vector3.new(0.2, 0.05, 0.7), Vector3.new(x, 1.12, 0), dark, PLASTIC)
		add(Vector3.new(0.15, 0.5, 0.6), Vector3.new(x, 1.3, 0), Color3.fromRGB(220, 170, 100), FABRIC)
	end

	add(Vector3.new(0.15, 0.3, 0.2), Vector3.new(0.85, 0.7, 0), dark, PLASTIC)
end)

item('Blender', 2, 2, 2, function()
	add(Vector3.new(0.9, 0.6, 0.9), Vector3.new(0, 0.3, 0), dark, PLASTIC)
	cyl(0.8, 1.1, Vector3.new(0, 1.15, 0), glassBlue, GLASS).Transparency = 0.4
	cyl(0.7, 0.6, Vector3.new(0, 0.95, 0), pink, PLASTIC)
	cyl(0.85, 0.15, Vector3.new(0, 1.75, 0), dark, PLASTIC)
end)

item('CakeStand', 2, 2, 2, function()
	cyl(1.6, 0.1, Vector3.new(0, 0.6, 0), white, Enum.Material.SmoothPlastic)
	cyl(0.3, 0.6, Vector3.new(0, 0.3, 0), white, Enum.Material.SmoothPlastic)
	cyl(1.3, 0.5, Vector3.new(0, 0.9, 0), pink, FABRIC)
	cyl(1, 0.4, Vector3.new(0, 1.35, 0), cream, FABRIC)
	ball(0.3, Vector3.new(0, 1.7, 0), red, PLASTIC)
	glow(cyl(0.08, 0.3, Vector3.new(0.3, 1.7, 0.2), yellow, NEON), warm, 4)
end)

item('Pantry', 4, 2, 8, function()
	add(Vector3.new(4, 8, 2), Vector3.new(0, 4, 0), lightWood, WOOD)

	for _, x in {-1, 1} do
		add(Vector3.new(1.9, 7.6, 0.1), Vector3.new(x, 4, -1.02), wood, WOOD)
		knob(Vector3.new(x * 0.2, 4, -1.1))
	end

	add(Vector3.new(1.4, 0.6, 0.05), Vector3.new(0, 6.8, -1.08), white, PLASTIC)
end)

item('RoundTable', 6, 6, 3, function()
	cyl(5.6, 0.3, Vector3.new(0, 2.85, 0), lightWood, WOOD)
	cyl(0.6, 2.6, Vector3.new(0, 1.4, 0), wood, WOOD)
	cyl(2, 0.2, Vector3.new(0, 0.1, 0), wood, WOOD)
	cyl(2, 0.08, Vector3.new(0, 3.04, 0), white, FABRIC)
	ball(0.6, Vector3.new(0, 3.3, 0), orange, PLASTIC)
end)

item('LongTable', 4, 10, 3, function()
	add(Vector3.new(4, 0.3, 10), Vector3.new(0, 2.85, 0), darkWood, WOOD)
	legs(4, 10, 2.7, darkWood, 0.4)
	add(Vector3.new(1.4, 0.05, 9.4), Vector3.new(0, 3.02, 0), red, FABRIC)

	for _, z in {-3, 0, 3} do
		cyl(0.3, 0.8, Vector3.new(0, 3.4, z), gold, METAL)
		glow(ball(0.2, Vector3.new(0, 3.9, z), warm, NEON), warm, 6)
	end
end)

item('HighChair', 2, 2, 4, function()
	for _, x in {-0.7, 0.7} do
		for _, z in {-0.7, 0.7} do
			add(Vector3.new(0.15, 2.6, 0.15), Vector3.new(x, 1.3, z), white, PLASTIC, Enum.PartType.Block, CFrame.Angles(z * 0.15, 0, -x * 0.15))
		end
	end

	add(Vector3.new(1.4, 0.3, 1.4), Vector3.new(0, 2.6, 0), yellow, PLASTIC)
	add(Vector3.new(1.4, 1.4, 0.2), Vector3.new(0, 3.3, 0.65), yellow, PLASTIC)
	add(Vector3.new(1.6, 0.15, 0.8), Vector3.new(0, 3.1, -0.8), white, PLASTIC)
end)

item('ClawTub', 4, 8, 3, function()
	blob(Vector3.new(3.6, 2.4, 7.4), Vector3.new(0, 1.8, 0), white, Enum.Material.SmoothPlastic)
	add(Vector3.new(3, 0.2, 6.6), Vector3.new(0, 2.6, 0), water, GLASS).Transparency = 0.3

	for _, x in {-1.3, 1.3} do
		for _, z in {-2.8, 2.8} do
			ball(0.6, Vector3.new(x, 0.3, z), gold, METAL)
		end
	end

	rod(1.2, 0.2, Vector3.new(0, 3.4, 3.4), gold, METAL, CFrame.Angles(0, 0, math.rad(90)))

	for index = 1, 6 do
		ball(0.5, Vector3.new(math.sin(index) * 1, 2.8, math.cos(index * 1.3) * 2.5), white, FABRIC)
	end
end)

item('CornerShower', 4, 4, 8, function()
	add(Vector3.new(4, 0.3, 4), Vector3.new(0, 0.15, 0), white, Enum.Material.SmoothPlastic)

	for _, side in {{Vector3.new(4, 7.5, 0.15), Vector3.new(0, 4, 1.9)}, {Vector3.new(0.15, 7.5, 4), Vector3.new(1.9, 4, 0)}} do
		add(side[1], side[2], Color3.fromRGB(150, 210, 230), Enum.Material.SmoothPlastic)
	end

	for _, side in {{Vector3.new(4, 7, 0.1), Vector3.new(0, 3.8, -1.95)}, {Vector3.new(0.1, 7, 4), Vector3.new(-1.95, 3.8, 0)}} do
		local glass = add(side[1], side[2], glassBlue, GLASS)
		glass.Transparency = 0.6
		glass.CanCollide = false
	end

	rod(1.6, 0.15, Vector3.new(1.2, 7, 1.2), steel, METAL, CFrame.Angles(0, math.rad(45), 0))
	cyl(1, 0.15, Vector3.new(0.5, 6.9, 0.5), steel, METAL)
end)

item('DoubleSink', 8, 2, 4, function()
	add(Vector3.new(8, 3, 2), Vector3.new(0, 1.5, 0), white, WOOD)
	add(Vector3.new(8.1, 0.3, 2.1), Vector3.new(0, 3.15, 0), Color3.fromRGB(235, 235, 240), MARBLE)

	for _, x in {-2, 2} do
		cyl(1.4, 0.32, Vector3.new(x, 3.16, -0.1), white, Enum.Material.SmoothPlastic)
		add(Vector3.new(0.2, 0.7, 0.2), Vector3.new(x, 3.6, 0.6), steel, METAL)
		add(Vector3.new(3.4, 2.4, 0.1), Vector3.new(x, 1.5, -1.02), lightWood, WOOD)
		knob(Vector3.new(x, 2.4, -1.1))
	end
end)

item('Dryer', 4, 4, 4, function()
	add(Vector3.new(4, 4, 4), Vector3.new(0, 2, 0), white, METAL)
	cyl(2.4, 0.2, Vector3.new(0, 1.9, -2), steel, METAL).CFrame = CFrame.new(0, 1.9, -2) * CFrame.Angles(0, math.rad(90), 0)
	cyl(1.9, 0.22, Vector3.new(0, 1.9, -2.02), Color3.fromRGB(60, 70, 90), GLASS).CFrame = CFrame.new(0, 1.9, -2.02) * CFrame.Angles(0, math.rad(90), 0)
	add(Vector3.new(4, 0.8, 0.1), Vector3.new(0, 3.5, -2.02), Color3.fromRGB(220, 225, 235), PLASTIC)
	ball(0.4, Vector3.new(1.2, 3.5, -2.05), orange, PLASTIC)
	glow(ball(0.2, Vector3.new(-1.2, 3.5, -2.05), green, NEON), green, 3)
end)

item('IroningBoard', 4, 2, 3, function()
	blob(Vector3.new(3.8, 0.15, 1.2), Vector3.new(0, 2.8, 0), Color3.fromRGB(150, 200, 255), FABRIC)

	for _, angle in {-25, 25} do
		add(Vector3.new(0.12, 2.9, 0.12), Vector3.new(0, 1.4, 0), steel, METAL, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(angle)))
	end

	add(Vector3.new(0.7, 0.4, 0.5), Vector3.new(1, 3.05, 0), white, PLASTIC)
end)

item('BathMat', 4, 2, 1, function()
	blob(Vector3.new(3.6, 0.15, 1.8), Vector3.new(0, 0.07, 0), mint, Enum.Material.Carpet)
	blob(Vector3.new(2.8, 0.16, 1.2), Vector3.new(0, 0.08, 0), white, Enum.Material.Carpet)
end)

item('MirrorCabinet', 4, 1, 7, function()
	add(Vector3.new(3.6, 3, 0.6), Vector3.new(0, 5, 0.2), white, WOOD)
	add(Vector3.new(3.2, 2.6, 0.05), Vector3.new(0, 5, -0.12), Color3.fromRGB(210, 230, 240), Enum.Material.Glass).Reflectance = 0.4
	add(Vector3.new(0.3, 3.4, 0.3), Vector3.new(0, 1.7, 0.3), white, WOOD)
	glow(add(Vector3.new(3, 0.2, 0.2), Vector3.new(0, 6.6, -0.05), warm, NEON), warm, 10)
end)

item('RubberDucks', 2, 2, 1, function()
	for index = 0, 2 do
		local x = -0.6 + index * 0.6
		blob(Vector3.new(0.5, 0.4, 0.6), Vector3.new(x, 0.2, 0), yellow, PLASTIC)
		ball(0.35, Vector3.new(x, 0.5, -0.15), yellow, PLASTIC)
		add(Vector3.new(0.15, 0.06, 0.15), Vector3.new(x, 0.47, -0.35), orange, PLASTIC)
	end
end)

item('OfficeDesk', 6, 4, 3, function()
	add(Vector3.new(6, 0.3, 3.6), Vector3.new(0, 2.85, 0), darkWood, WOOD)
	add(Vector3.new(2, 2.7, 3.4), Vector3.new(2, 1.35, 0), wood, WOOD)
	add(Vector3.new(0.3, 2.7, 3.4), Vector3.new(-2.85, 1.35, 0), wood, WOOD)

	for row = 0, 2 do
		knob(Vector3.new(2, 0.5 + row * 0.85, -1.75))
	end

	add(Vector3.new(1.6, 1, 0.1), Vector3.new(-0.8, 3.5, 0.6), dark, PLASTIC)
	add(Vector3.new(1.4, 0.8, 0.05), Vector3.new(-0.8, 3.5, 0.54), blue, NEON)
	add(Vector3.new(1.2, 0.05, 0.6), Vector3.new(-0.8, 3.03, -0.6), dark, PLASTIC)
	cyl(0.4, 0.5, Vector3.new(1.8, 3.25, 0.8), white, Enum.Material.SmoothPlastic)
end)

item('OfficeChair', 2, 2, 4, function()
	for index = 1, 5 do
		local angle = index / 5 * math.pi * 2
		add(Vector3.new(0.9, 0.12, 0.2), Vector3.new(math.cos(angle) * 0.45, 0.25, math.sin(angle) * 0.45), dark, METAL, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
	end

	cyl(0.25, 1.3, Vector3.new(0, 0.9, 0), steel, METAL)
	add(Vector3.new(1.8, 0.4, 1.7), Vector3.new(0, 1.7, 0), dark, FABRIC)
	add(Vector3.new(1.7, 2, 0.3), Vector3.new(0, 2.9, 0.75), dark, FABRIC)
end)

item('ComputerDesk', 6, 4, 5, function()
	add(Vector3.new(6, 0.3, 3.6), Vector3.new(0, 2.85, 0), white, WOOD)
	legs(6, 3.6, 2.7, dark, 0.3, METAL)

	for _, x in {-1.3, 1.3} do
		add(Vector3.new(2.4, 1.5, 0.15), Vector3.new(x, 4.1, 0.9), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, math.rad(-x * 8), 0))
		add(Vector3.new(2.2, 1.3, 0.05), Vector3.new(x, 4.1, 0.8), if x < 0 then purple else teal, NEON, Enum.PartType.Block, CFrame.Angles(0, math.rad(-x * 8), 0))
	end

	add(Vector3.new(2.4, 0.1, 0.8), Vector3.new(0, 3.05, -0.6), dark, PLASTIC)
	add(Vector3.new(2.3, 0.05, 0.7), Vector3.new(0, 3.11, -0.6), pink, NEON).Transparency = 0.5
	add(Vector3.new(0.9, 2.4, 2), Vector3.new(2.4, 1.3, 0), dark, METAL)
end)

item('FilingCabinet', 2, 2, 4, function()
	add(Vector3.new(2, 4, 2), Vector3.new(0, 2, 0), grey, METAL)

	for row = 0, 2 do
		add(Vector3.new(1.8, 1.1, 0.05), Vector3.new(0, 0.7 + row * 1.25, -1.01), steel, METAL)
		add(Vector3.new(0.8, 0.12, 0.15), Vector3.new(0, 0.9 + row * 1.25, -1.08), dark, METAL)
	end
end)

item('Printer', 2, 2, 3, function()
	add(Vector3.new(1.6, 1.2, 1.4), Vector3.new(0, 1.6, 0), white, PLASTIC)
	add(Vector3.new(1.8, 1, 1.8), Vector3.new(0, 0.5, 0), dark, PLASTIC)
	add(Vector3.new(1.1, 0.05, 0.9), Vector3.new(0, 2.25, 0.1), white, FABRIC)
	add(Vector3.new(1, 0.05, 0.8), Vector3.new(0, 1.05, -0.9), white, FABRIC)
	glow(ball(0.15, Vector3.new(0.6, 2, -0.72), green, NEON), green, 3)
end)

item('Whiteboard', 6, 1, 6, function()
	add(Vector3.new(5.8, 3.4, 0.15), Vector3.new(0, 4, 0), white, PLASTIC)
	add(Vector3.new(6, 3.6, 0.1), Vector3.new(0, 4, 0.08), steel, METAL)

	for index, color in {red, blue, green} do
		add(Vector3.new(1.4, 0.12, 0.05), Vector3.new(-1.5 + index * 0.6, 3.4 + index * 0.5, -0.09), color, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(index * 12 - 20)))
	end

	for _, x in {-2.6, 2.6} do
		add(Vector3.new(0.2, 4, 0.2), Vector3.new(x, 2, 0.2), steel, METAL)
		add(Vector3.new(0.2, 0.2, 1), Vector3.new(x, 0.1, 0.2), steel, METAL)
	end
end)

item('DrawingTable', 4, 4, 4, function()
	add(Vector3.new(3.8, 0.2, 3), Vector3.new(0, 3.2, 0), white, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(-20), 0, 0))
	legs(3.4, 2.8, 3, steel, 0.2, METAL)
	add(Vector3.new(2.4, 0.05, 1.8), Vector3.new(0, 3.33, 0), cream, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-20), 0, 0))
	add(Vector3.new(0.1, 0.1, 1.2), Vector3.new(0.6, 3.45, -0.2), red, PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(-20), 0.5, 0))
end)

item('Safe', 2, 2, 3, function()
	add(Vector3.new(2, 2.6, 2), Vector3.new(0, 1.3, 0), dark, METAL)
	cyl(0.9, 0.15, Vector3.new(0, 1.4, -1.05), steel, METAL).CFrame = CFrame.new(0, 1.4, -1.05) * CFrame.Angles(0, math.rad(90), 0)
	add(Vector3.new(0.2, 0.7, 0.2), Vector3.new(0.65, 1.4, -1.1), gold, METAL)
end)

item('Treadmill', 4, 8, 5, function()
	add(Vector3.new(3, 0.6, 7), Vector3.new(0, 0.3, 0.4), dark, PLASTIC)
	add(Vector3.new(2.4, 0.1, 6.6), Vector3.new(0, 0.62, 0.4), Color3.fromRGB(60, 60, 70), FABRIC)

	for _, x in {-1.4, 1.4} do
		add(Vector3.new(0.25, 4, 0.25), Vector3.new(x, 2.4, -3), steel, METAL, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
		add(Vector3.new(0.2, 0.2, 1.6), Vector3.new(x, 3.6, -2.2), steel, METAL)
	end

	add(Vector3.new(3, 1, 0.5), Vector3.new(0, 4.4, -3.3), dark, PLASTIC)
	add(Vector3.new(1.4, 0.6, 0.05), Vector3.new(0, 4.4, -3.05), teal, NEON)
end)

item('ExerciseBike', 2, 4, 4, function()
	add(Vector3.new(1.6, 0.3, 3.4), Vector3.new(0, 0.15, 0), dark, METAL)
	add(Vector3.new(0.4, 3, 0.4), Vector3.new(0, 1.6, 0.8), red, METAL, Enum.PartType.Block, CFrame.Angles(math.rad(15), 0, 0))
	blob(Vector3.new(1, 0.4, 1.4), Vector3.new(0, 3.1, 1.1), dark, FABRIC)
	add(Vector3.new(0.4, 3, 0.4), Vector3.new(0, 1.7, -1.1), red, METAL, Enum.PartType.Block, CFrame.Angles(math.rad(-15), 0, 0))
	rod(1.6, 0.2, Vector3.new(0, 3.2, -1.5), dark, METAL)
	cyl(1.6, 0.4, Vector3.new(0, 1, -0.3), steel, METAL).CFrame = CFrame.new(0, 1, -0.3)
end)

item('WeightBench', 4, 6, 4, function()
	add(Vector3.new(1.4, 0.5, 4.6), Vector3.new(0, 1.8, 0.6), red, FABRIC)
	legs(1.2, 4.4, 1.6, dark, 0.25, METAL)

	for _, x in {-1.6, 1.6} do
		add(Vector3.new(0.3, 3.6, 0.3), Vector3.new(x, 1.8, -1.6), steel, METAL)
	end

	rod(5, 0.2, Vector3.new(0, 3.5, -1.6), steel, METAL)

	for _, x in {-2.2, 2.2} do
		cyl(1.6, 0.4, Vector3.new(x, 3.5, -1.6), dark, METAL).CFrame = CFrame.new(x, 3.5, -1.6)
	end
end)

item('DumbbellRack', 4, 2, 3, function()
	add(Vector3.new(3.8, 0.2, 1.6), Vector3.new(0, 1, 0), dark, METAL)
	add(Vector3.new(3.8, 0.2, 1.6), Vector3.new(0, 2.2, 0), dark, METAL)
	legs(3.6, 1.4, 2.3, dark, 0.2, METAL)

	for row, y in {1.35, 2.55} do
		for index = 0, 3 do
			local x = -1.35 + index * 0.9
			rod(0.8, 0.15, Vector3.new(x, y, 0), steel, METAL, CFrame.Angles(0, math.rad(90), 0))

			for _, z in {-0.4, 0.4} do
				cyl(0.5, 0.2, Vector3.new(x, y, z), rainbow[(row + index) % #rainbow + 1], PLASTIC).CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(90), 0)
			end
		end
	end
end)

item('PunchingBag', 2, 2, 8, function()
	add(Vector3.new(1.6, 0.3, 1.6), Vector3.new(0, 0.15, 0), dark, METAL)
	add(Vector3.new(0.3, 7.6, 0.3), Vector3.new(0.6, 3.8, 0.6), dark, METAL)
	add(Vector3.new(0.2, 0.2, 1.2), Vector3.new(0.6, 7.5, 0), dark, METAL)
	rod(0.8, 0.05, Vector3.new(0, 7, 0), steel, METAL, CFrame.Angles(0, 0, math.rad(90)))
	cyl(1.3, 3.4, Vector3.new(0, 4.8, 0), red, Enum.Material.Leather)
	cyl(1.35, 0.3, Vector3.new(0, 6.4, 0), dark, Enum.Material.Leather)
end)

item('YogaMat', 2, 6, 1, function()
	add(Vector3.new(1.8, 0.12, 5.2), Vector3.new(0, 0.06, -0.3), purple, FABRIC)
	cyl(0.6, 1.8, Vector3.new(0, 0.3, 2.6), purple, FABRIC).CFrame = CFrame.new(0, 0.3, 2.6)
	ball(0.9, Vector3.new(0.4, 0.45, 2.4), teal, PLASTIC)
end)

item('Foosball', 4, 6, 3, function()
	add(Vector3.new(3.4, 1, 5.4), Vector3.new(0, 2.3, 0), darkWood, WOOD)
	add(Vector3.new(3, 0.05, 5), Vector3.new(0, 2.81, 0), green, GRASS)
	legs(3.2, 5.2, 1.8, darkWood, 0.35)

	for index = 0, 5 do
		local z = -2 + index * 0.8
		rod(4.6, 0.12, Vector3.new(0, 2.95, z), steel, METAL)

		for _, x in {-0.8, 0, 0.8} do
			add(Vector3.new(0.2, 0.5, 0.15), Vector3.new(x, 2.95, z), if index % 2 == 0 then red else blue, PLASTIC)
		end
	end

	ball(0.25, Vector3.new(0.3, 2.95, 0.4), white, PLASTIC)
end)

item('AirHockey', 4, 8, 3, function()
	add(Vector3.new(3.6, 1, 7.4), Vector3.new(0, 2.3, 0), blue, PLASTIC)
	add(Vector3.new(3.2, 0.05, 7), Vector3.new(0, 2.81, 0), white, PLASTIC)
	add(Vector3.new(3.2, 0.06, 0.1), Vector3.new(0, 2.82, 0), red, NEON)
	legs(3.4, 7.2, 1.8, dark, 0.4, METAL)

	for _, z in {-2.5, 2.5} do
		cyl(0.6, 0.3, Vector3.new(0, 2.95, z), if z < 0 then red else yellow, PLASTIC)
	end

	cyl(0.4, 0.08, Vector3.new(0.5, 2.85, 0.6), dark, PLASTIC)
end)

item('ToyTrain', 6, 6, 2, function()
	for index = 0, 23 do
		local angle = index / 24 * math.pi * 2
		add(Vector3.new(0.9, 0.1, 0.4), Vector3.new(math.cos(angle) * 2.5, 0.05, math.sin(angle) * 2.5), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, -angle + math.pi / 2, 0))
	end

	for index, color in {red, blue, yellow} do
		local angle = index * 0.45
		local base = CFrame.new(math.cos(angle) * 2.5, 0.45, math.sin(angle) * 2.5) * CFrame.Angles(0, -angle, 0)
		local car = add(Vector3.new(0.7, 0.6, 0.6), Vector3.zero, color, PLASTIC)
		car.CFrame = base

		if index == 1 then
			local chimney = cyl(0.25, 0.5, Vector3.zero, dark, PLASTIC)
			chimney.CFrame = base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
		end
	end
end)

item('PlayKitchen', 4, 2, 4, function()
	add(Vector3.new(4, 2.8, 2), Vector3.new(0, 1.4, 0), pink, WOOD)
	add(Vector3.new(4, 2, 0.3), Vector3.new(0, 3.8, 0.85), white, WOOD)

	for _, x in {-1, 0.2} do
		cyl(0.6, 0.1, Vector3.new(x, 2.85, -0.2), dark, PLASTIC)
	end

	add(Vector3.new(1.2, 0.3, 1), Vector3.new(1.2, 2.85, -0.2), steel, METAL)
	add(Vector3.new(1.6, 1.4, 0.05), Vector3.new(-0.8, 1.3, -1.02), Color3.fromRGB(60, 60, 80), GLASS)
	knob(Vector3.new(1.2, 1.4, -1.1))
	cyl(0.4, 0.5, Vector3.new(-1, 3.15, -0.2), red, PLASTIC)
end)

item('ArtTable', 4, 4, 3, function()
	add(Vector3.new(3.8, 0.25, 3.8), Vector3.new(0, 1.9, 0), white, WOOD)
	legs(3.6, 3.6, 1.8, rainbow[1], 0.3)

	for index, color in {red, yellow, blue, green} do
		cyl(0.35, 0.5, Vector3.new(-1.2 + index * 0.4, 2.25, -1.3), color, PLASTIC)
	end

	add(Vector3.new(1.6, 0.05, 1.2), Vector3.new(0.4, 2.04, 0.4), cream, FABRIC, Enum.PartType.Block, CFrame.Angles(0, 0.3, 0))
	blob(Vector3.new(0.6, 0.06, 0.5), Vector3.new(0.3, 2.07, 0.3), pink, PLASTIC)
end)

item('Easel', 2, 2, 5, function()
	add(Vector3.new(0.2, 5, 0.2), Vector3.new(-0.6, 2.4, 0), lightWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(-8)))
	add(Vector3.new(0.2, 5, 0.2), Vector3.new(0.6, 2.4, 0), lightWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(8)))
	add(Vector3.new(0.2, 4.6, 0.2), Vector3.new(0, 2.2, 0.8), lightWood, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(15), 0, 0))
	add(Vector3.new(1.8, 1.6, 0.1), Vector3.new(0, 3.4, -0.15), white, FABRIC)
	blob(Vector3.new(0.8, 0.6, 0.05), Vector3.new(-0.3, 3.5, -0.21), yellow, PLASTIC)
	blob(Vector3.new(0.6, 0.6, 0.05), Vector3.new(0.4, 3.2, -0.21), blue, PLASTIC)
	add(Vector3.new(1.6, 0.15, 0.4), Vector3.new(0, 2.5, -0.15), lightWood, WOOD)
end)

item('PuppetTheater', 4, 2, 6, function()
	add(Vector3.new(4, 3, 1.6), Vector3.new(0, 1.5, 0), red, WOOD)
	add(Vector3.new(4, 0.6, 1.8), Vector3.new(0, 5.6, 0), yellow, WOOD)

	for _, x in {-1.7, 1.7} do
		add(Vector3.new(0.6, 3, 1.6), Vector3.new(x, 4.3, 0), red, WOOD)
		add(Vector3.new(0.5, 2.6, 0.1), Vector3.new(x * 0.82, 4.2, -0.8), purple, FABRIC)
	end

	ball(0.7, Vector3.new(-0.4, 3.5, 0), orange, FABRIC)
	ball(0.7, Vector3.new(0.5, 3.5, 0), green, FABRIC)
end)

item('Racetrack', 8, 8, 1, function()
	add(Vector3.new(8, 0.1, 8), Vector3.new(0, 0.05, 0), green, PLASTIC)

	for index = 0, 31 do
		local angle = index / 32 * math.pi * 2
		add(Vector3.new(0.9, 0.12, 1.2), Vector3.new(math.cos(angle) * 3, 0.06, math.sin(angle) * 2.4), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, -angle, 0))
	end

	for index, color in {red, blue} do
		add(Vector3.new(0.4, 0.3, 0.7), Vector3.new(math.cos(index) * 3, 0.25, math.sin(index) * 2.4), color, PLASTIC)
	end
end)

item('ClimbingWall', 6, 2, 9, function()
	add(Vector3.new(6, 9, 0.4), Vector3.new(0, 4.5, 0.6), Color3.fromRGB(230, 225, 215), WOOD)

	for index = 1, 22 do
		ball(0.5, Vector3.new(math.sin(index * 2.3) * 2.4, 0.8 + index * 0.36, 0.35), rainbow[index % #rainbow + 1], PLASTIC)
	end

	add(Vector3.new(6, 0.6, 2), Vector3.new(0, 0.3, -0.2), blue, FABRIC)
end)

item('WallArt', 4, 1, 4, function()
	add(Vector3.new(3.6, 2.8, 0.2), Vector3.new(0, 2.6, 0.3), gold, WOOD)
	add(Vector3.new(3.2, 2.4, 0.05), Vector3.new(0, 2.6, 0.18), Color3.fromRGB(120, 190, 255), FABRIC)
	blob(Vector3.new(1.2, 0.9, 0.05), Vector3.new(-0.6, 2.1, 0.14), green, FABRIC)
	blob(Vector3.new(1.6, 1.1, 0.05), Vector3.new(0.6, 2, 0.14), leaf, FABRIC)
	ball(0.6, Vector3.new(0.9, 3.2, 0.14), yellow, FABRIC)
	add(Vector3.new(0.3, 1.2, 0.3), Vector3.new(0, 0.6, 0.35), darkWood, WOOD)
end)

item('CuckooClock', 2, 1, 4, function()
	add(Vector3.new(1.6, 1.8, 0.6), Vector3.new(0, 2.8, 0.2), darkWood, WOOD)
	wedge(Vector3.new(1.8, 0.6, 0.4), Vector3.new(0, 4, 0), wood, WOOD)
	wedge(Vector3.new(1.8, 0.6, 0.4), Vector3.new(0, 4, 0.4), wood, WOOD, CFrame.Angles(0, math.rad(180), 0))
	cyl(1, 0.05, Vector3.new(0, 2.7, -0.12), cream, PLASTIC).CFrame = CFrame.new(0, 2.7, -0.12) * CFrame.Angles(0, math.rad(90), 0)
	add(Vector3.new(0.05, 0.35, 0.05), Vector3.new(0, 2.85, -0.16), dark, PLASTIC)
	add(Vector3.new(0.25, 0.05, 0.05), Vector3.new(0.1, 2.7, -0.16), dark, PLASTIC)
	ball(0.3, Vector3.new(0, 3.55, -0.15), yellow, PLASTIC)

	for _, x in {-0.3, 0.3} do
		add(Vector3.new(0.04, 1.2, 0.04), Vector3.new(x, 1.3, 0.1), gold, METAL)
		cyl(0.25, 0.4, Vector3.new(x, 0.6, 0.1), gold, METAL)
	end
end)

item('BigVase', 2, 2, 4, function()
	blob(Vector3.new(1.6, 2.4, 1.6), Vector3.new(0, 1.3, 0), blue, Enum.Material.SmoothPlastic)
	cyl(0.8, 1.2, Vector3.new(0, 2.8, 0), blue, Enum.Material.SmoothPlastic)
	cyl(1.1, 0.2, Vector3.new(0, 3.4, 0), white, Enum.Material.SmoothPlastic)
	blob(Vector3.new(1.62, 0.3, 1.62), Vector3.new(0, 1.5, 0), white, Enum.Material.SmoothPlastic)

	for index = 1, 3 do
		rod(1.4, 0.06, Vector3.new(math.cos(index) * 0.2, 3.9, math.sin(index) * 0.2), green, GRASS, CFrame.Angles(0, index, math.rad(80)))
		ball(0.4, Vector3.new(math.cos(index) * 0.35, 4.55, math.sin(index) * 0.35), pink, PLASTIC)
	end
end)

item('Sculpture', 2, 2, 5, function()
	add(Vector3.new(1.6, 2, 1.6), Vector3.new(0, 1, 0), white, MARBLE)
	ball(1.2, Vector3.new(0, 2.6, 0), gold, METAL)
	add(Vector3.new(0.4, 1.6, 0.4), Vector3.new(0.2, 3.6, 0), gold, METAL, Enum.PartType.Block, CFrame.Angles(0, 0, math.rad(-25)))
	ball(0.8, Vector3.new(0.6, 4.5, 0), gold, METAL)
end)

item('TrophyCase', 4, 2, 7, function()
	add(Vector3.new(4, 7, 2), Vector3.new(0, 3.5, 0.2), darkWood, WOOD)
	add(Vector3.new(3.6, 6.4, 0.05), Vector3.new(0, 3.6, -0.82), glassBlue, GLASS).Transparency = 0.6

	for row = 0, 2 do
		add(Vector3.new(3.6, 0.15, 1.6), Vector3.new(0, 1 + row * 2, 0.2), wood, WOOD)

		for slot = -1, 1 do
			cyl(0.5, 0.6, Vector3.new(slot * 1.1, 1.4 + row * 2, 0), gold, METAL)
			ball(0.6, Vector3.new(slot * 1.1, 1.9 + row * 2, 0), if row == 0 then gold elseif row == 1 then steel else orange, METAL)
		end
	end

	glow(add(Vector3.new(3, 0.1, 0.1), Vector3.new(0, 6.8, 0), warm, NEON), warm, 8)
end)

item('CoatRack', 2, 2, 6, function()
	cyl(1.2, 0.2, Vector3.new(0, 0.1, 0), darkWood, WOOD)
	cyl(0.25, 5.6, Vector3.new(0, 2.9, 0), darkWood, WOOD)

	for index = 1, 4 do
		local angle = index * math.pi / 2
		add(Vector3.new(0.6, 0.12, 0.12), Vector3.new(math.cos(angle) * 0.3, 5.3, math.sin(angle) * 0.3), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, -angle, math.rad(25)))
	end

	add(Vector3.new(0.9, 2.2, 0.4), Vector3.new(0.45, 4.2, 0), red, FABRIC)
	cyl(0.9, 0.3, Vector3.new(-0.4, 5.6, 0), blue, FABRIC)
end)

item('ShoeRack', 4, 2, 2, function()
	add(Vector3.new(3.8, 0.15, 1.4), Vector3.new(0, 0.5, 0), lightWood, WOOD)
	add(Vector3.new(3.8, 0.15, 1.4), Vector3.new(0, 1.4, 0), lightWood, WOOD)
	legs(3.6, 1.2, 1.5, lightWood, 0.2)

	for index = 0, 5 do
		blob(Vector3.new(0.5, 0.4, 1.1), Vector3.new(-1.5 + index * 0.6, if index < 3 then 0.75 else 1.65, 0), rainbow[index + 1], FABRIC)
	end
end)

item('UmbrellaStand', 2, 2, 3, function()
	cyl(1.1, 1.8, Vector3.new(0, 0.9, 0), steel, METAL)

	for index, color in {red, yellow, blue} do
		rod(2.6, 0.12, Vector3.new(math.cos(index * 2) * 0.25, 2.1, math.sin(index * 2) * 0.25), dark, METAL, CFrame.Angles(0, 0, math.rad(85)))
		blob(Vector3.new(0.4, 1.4, 0.4), Vector3.new(math.cos(index * 2) * 0.25, 2.2, math.sin(index * 2) * 0.25), color, FABRIC)
	end
end)

item('Terrarium', 2, 2, 3, function()
	cyl(1.6, 0.3, Vector3.new(0, 0.15, 0), darkWood, WOOD)
	ball(1.7, Vector3.new(0, 1.2, 0), glassBlue, GLASS).Transparency = 0.6
	blob(Vector3.new(1.3, 0.4, 1.3), Vector3.new(0, 0.55, 0), Color3.fromRGB(120, 80, 50), GRASS)
	cyl(0.3, 0.6, Vector3.new(0.2, 1, 0), green, GRASS)
	ball(0.5, Vector3.new(-0.3, 0.9, 0.2), leaf, GRASS)
end)

item('BirdCage', 2, 2, 6, function()
	cyl(1.2, 0.3, Vector3.new(0, 0.15, 0), gold, METAL)
	cyl(0.2, 2.6, Vector3.new(0, 1.4, 0), gold, METAL)
	cyl(1.8, 0.2, Vector3.new(0, 2.8, 0), gold, METAL)

	for index = 0, 9 do
		local angle = index / 10 * math.pi * 2
		add(Vector3.new(0.06, 2.4, 0.06), Vector3.new(math.cos(angle) * 0.85, 4, math.sin(angle) * 0.85), gold, METAL)
	end

	blob(Vector3.new(1.9, 0.6, 1.9), Vector3.new(0, 5.3, 0), gold, METAL)
	rod(1.4, 0.08, Vector3.new(0, 3.6, 0), darkWood, WOOD)
	blob(Vector3.new(0.4, 0.5, 0.6), Vector3.new(0, 4, 0), teal, FABRIC)
	ball(0.3, Vector3.new(0, 4.35, -0.2), teal, FABRIC)
	add(Vector3.new(0.1, 0.08, 0.15), Vector3.new(0, 4.35, -0.38), orange, PLASTIC)
end)

item('PhotoFrames', 2, 1, 2, function()
	for index, color in {pink, blue, yellow} do
		local x = -0.6 + (index - 1) * 0.6
		add(Vector3.new(0.5, 0.65, 0.08), Vector3.new(x, 0.4 + (index % 2) * 0.3, 0), gold, METAL, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
		add(Vector3.new(0.38, 0.5, 0.02), Vector3.new(x, 0.4 + (index % 2) * 0.3, -0.05), color, FABRIC, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
	end
end)

item('WallShelf', 4, 1, 5, function()
	add(Vector3.new(0.3, 5, 0.3), Vector3.new(0, 2.5, 0.3), darkWood, WOOD)

	for row = 0, 2 do
		add(Vector3.new(3.6, 0.15, 0.8), Vector3.new(0, 2 + row * 1.1, 0), lightWood, WOOD)
	end

	cyl(0.5, 0.6, Vector3.new(-1.2, 2.4, 0), clay, Enum.Material.SmoothPlastic)
	ball(0.5, Vector3.new(-1.2, 2.85, 0), green, GRASS)
	add(Vector3.new(1, 0.6, 0.5), Vector3.new(0.8, 3.4, 0), blue, PLASTIC)
	ball(0.6, Vector3.new(0.6, 4.5, 0), pink, PLASTIC)
end)

item('Car', 8, 12, 5, function()
	add(Vector3.new(7, 2, 11), Vector3.new(0, 1.8, 0), red, Enum.Material.SmoothPlastic)
	add(Vector3.new(6, 1.8, 6), Vector3.new(0, 3.7, 0.6), red, Enum.Material.SmoothPlastic)
	add(Vector3.new(5.8, 1.5, 0.1), Vector3.new(0, 3.7, -2.42), glassBlue, GLASS).Transparency = 0.3
	add(Vector3.new(5.8, 1.5, 0.1), Vector3.new(0, 3.7, 3.62), glassBlue, GLASS).Transparency = 0.3

	for _, x in {-1, 1} do
		add(Vector3.new(0.1, 1.4, 5.4), Vector3.new(x * 3.02, 3.7, 0.6), glassBlue, GLASS).Transparency = 0.3

		for _, z in {-3.6, 3.6} do
			cyl(2.2, 1, Vector3.new(x * 3.3, 1.1, z), dark, Enum.Material.Rubber).CFrame = CFrame.new(x * 3.3, 1.1, z)
			cyl(1.1, 1.05, Vector3.new(x * 3.3, 1.1, z), steel, METAL).CFrame = CFrame.new(x * 3.3, 1.1, z)
		end

		glow(add(Vector3.new(1.2, 0.6, 0.1), Vector3.new(x * 2.3, 2.2, -5.52), Color3.fromRGB(255, 255, 220), NEON), Color3.fromRGB(255, 255, 220), 10)
		add(Vector3.new(1.2, 0.5, 0.1), Vector3.new(x * 2.3, 2.2, 5.52), red, NEON)
	end

	add(Vector3.new(3, 0.6, 0.1), Vector3.new(0, 1.4, -5.52), steel, METAL)
end)

item('Bicycle', 2, 4, 3, function()
	for _, z in {-1.3, 1.3} do
		cyl(2, 0.15, Vector3.new(0, 1, z), dark, Enum.Material.Rubber).CFrame = CFrame.new(0, 1, z)
	end

	add(Vector3.new(0.15, 0.15, 2.4), Vector3.new(0, 1.6, 0), teal, METAL, Enum.PartType.Block, CFrame.Angles(math.rad(-12), 0, 0))
	add(Vector3.new(0.15, 1.4, 0.15), Vector3.new(0, 1.6, 0.4), teal, METAL)
	blob(Vector3.new(0.4, 0.2, 0.7), Vector3.new(0, 2.35, 0.5), dark, Enum.Material.Leather)
	add(Vector3.new(0.15, 1.4, 0.15), Vector3.new(0, 1.8, -1.2), teal, METAL)
	rod(1.2, 0.12, Vector3.new(0, 2.5, -1.2), dark, METAL)
	add(Vector3.new(0.6, 0.5, 0.5), Vector3.new(0, 2.2, -1.6), white, PLASTIC)
end)

item('Workbench', 6, 2, 4, function()
	add(Vector3.new(6, 0.4, 2), Vector3.new(0, 2.8, 0), wood, WOOD)
	legs(5.8, 1.8, 2.6, darkWood, 0.35)
	add(Vector3.new(5.6, 0.2, 1.6), Vector3.new(0, 0.8, 0), darkWood, WOOD)
	add(Vector3.new(0.8, 0.5, 0.6), Vector3.new(-2, 3.25, 0), Color3.fromRGB(40, 90, 200), METAL)
	add(Vector3.new(0.2, 0.2, 1.2), Vector3.new(0.5, 3.1, 0), steel, METAL)
	add(Vector3.new(0.5, 0.3, 0.3), Vector3.new(0.5, 3.15, -0.6), orange, PLASTIC)
	add(Vector3.new(1.2, 0.5, 0.8), Vector3.new(2, 1.15, 0), red, METAL)
end)

item('ToolRack', 4, 1, 6, function()
	add(Vector3.new(3.8, 3.6, 0.2), Vector3.new(0, 4, 0.3), Color3.fromRGB(150, 120, 90), WOOD)

	for index = 0, 6 do
		ball(0.08, Vector3.new(-1.5 + index * 0.5, 5.3, 0.15), steel, METAL)
	end

	add(Vector3.new(0.2, 1.4, 0.1), Vector3.new(-1.2, 4.4, 0.1), steel, METAL)
	add(Vector3.new(0.6, 0.3, 0.12), Vector3.new(-1.2, 5.1, 0.1), dark, METAL)
	add(Vector3.new(0.15, 1.2, 0.1), Vector3.new(-0.2, 4.5, 0.1), wood, WOOD)
	add(Vector3.new(0.7, 0.2, 0.12), Vector3.new(-0.2, 5.1, 0.1), steel, METAL)
	add(Vector3.new(0.9, 0.5, 0.15), Vector3.new(1, 4.6, 0.1), orange, PLASTIC)
	add(Vector3.new(0.3, 3.4, 0.3), Vector3.new(0, 1.7, 0.3), wood, WOOD)
end)

item('PatioSet', 6, 6, 4, function()
	cyl(2.6, 0.2, Vector3.new(0, 2.6, 0), white, METAL)
	cyl(0.3, 2.5, Vector3.new(0, 1.3, 0), white, METAL)

	for index = 1, 4 do
		local angle = index * math.pi / 2
		local x, z = math.cos(angle) * 2.3, math.sin(angle) * 2.3

		add(Vector3.new(1.2, 0.2, 1.2), Vector3.new(x, 1.6, z), teal, FABRIC)
		add(Vector3.new(1.2, 1.2, 0.15), Vector3.new(x + math.cos(angle) * 0.55, 2.2, z + math.sin(angle) * 0.55), white, METAL, Enum.PartType.Block, CFrame.Angles(0, -angle + math.pi / 2, 0))

		for _, corner in {{-0.45, -0.45}, {0.45, -0.45}, {-0.45, 0.45}, {0.45, 0.45}} do
			add(Vector3.new(0.12, 1.5, 0.12), Vector3.new(x + corner[1], 0.75, z + corner[2]), white, METAL)
		end
	end
end)

item('Parasol', 4, 4, 7, function()
	cyl(1.2, 0.4, Vector3.new(0, 0.2, 0), dark, METAL)
	cyl(0.2, 6, Vector3.new(0, 3.3, 0), white, METAL)
	blob(Vector3.new(4, 1.4, 4), Vector3.new(0, 6.2, 0), red, FABRIC)
	blob(Vector3.new(3.2, 1.2, 3.2), Vector3.new(0, 6.35, 0), white, FABRIC)
	blob(Vector3.new(2, 1, 2), Vector3.new(0, 6.5, 0), red, FABRIC)
	ball(0.4, Vector3.new(0, 7, 0), white, PLASTIC)
end)

item('SunLounger', 2, 6, 2, function()
	add(Vector3.new(1.8, 0.3, 4), Vector3.new(0, 1, 0.8), white, PLASTIC)
	add(Vector3.new(1.8, 0.3, 2), Vector3.new(0, 1.6, -1.9), white, PLASTIC, Enum.PartType.Block, CFrame.Angles(math.rad(-35), 0, 0))
	add(Vector3.new(1.6, 0.15, 3.8), Vector3.new(0, 1.2, 0.8), teal, FABRIC)
	legs(1.6, 5, 0.9, white, 0.2, PLASTIC)
end)

item('Fountain', 6, 6, 6, function()
	cyl(5.8, 1.2, Vector3.new(0, 0.6, 0), stone, Enum.Material.Slate)
	cyl(5.2, 0.3, Vector3.new(0, 1.1, 0), water, GLASS).Transparency = 0.2
	cyl(1, 2.4, Vector3.new(0, 2.4, 0), stone, Enum.Material.Slate)
	cyl(3, 0.5, Vector3.new(0, 3.6, 0), stone, Enum.Material.Slate)
	cyl(2.6, 0.2, Vector3.new(0, 3.9, 0), water, GLASS).Transparency = 0.2
	cyl(0.5, 1.4, Vector3.new(0, 4.6, 0), stone, Enum.Material.Slate)
	ball(1, Vector3.new(0, 5.5, 0), water, GLASS).Transparency = 0.3

	for index = 1, 6 do
		local angle = index / 6 * math.pi * 2
		ball(0.35, Vector3.new(math.cos(angle) * 1.6, 3.2, math.sin(angle) * 1.6), water, GLASS).Transparency = 0.3
	end
end)

item('Pond', 8, 8, 1, function()
	blob(Vector3.new(7.6, 0.4, 7), Vector3.new(0, 0.2, 0), stone, Enum.Material.Slate)
	blob(Vector3.new(6.8, 0.42, 6.2), Vector3.new(0, 0.21, 0), water, GLASS)

	for index = 1, 3 do
		cyl(1, 0.06, Vector3.new(math.cos(index * 2) * 2, 0.44, math.sin(index * 2) * 2), green, GRASS)
	end

	blob(Vector3.new(0.6, 0.5, 0.8), Vector3.new(1, 0.6, -0.5), yellow, PLASTIC)
	ball(0.45, Vector3.new(1, 0.95, -0.85), yellow, PLASTIC)
	ball(0.5, Vector3.new(-1.5, 0.45, 1.2), pink, PLASTIC)
end)

item('VegetablePatch', 4, 6, 1, function()
	add(Vector3.new(4, 0.6, 6), Vector3.new(0, 0.3, 0), darkWood, WOOD)
	add(Vector3.new(3.6, 0.62, 5.6), Vector3.new(0, 0.31, 0), Color3.fromRGB(110, 75, 50), GRASS)

	for row = 0, 2 do
		for slot = 0, 3 do
			local pos = Vector3.new(-1.2 + row * 1.2, 0.8, -2 + slot * 1.3)

			if row == 1 then
				blob(Vector3.new(0.5, 0.5, 0.5), pos, red, PLASTIC)
			elseif row == 0 then
				wedge(Vector3.new(0.3, 0.6, 0.3), pos + Vector3.new(0, -0.1, 0), orange, PLASTIC, CFrame.Angles(math.rad(180), 0, 0))
			else
				blob(Vector3.new(0.7, 0.5, 0.7), pos, green, GRASS)
			end

			ball(0.3, pos + Vector3.new(0, 0.35, 0), leaf, GRASS)
		end
	end
end)

item('Hedge', 4, 2, 4, function()
	add(Vector3.new(4, 3.6, 1.8), Vector3.new(0, 1.8, 0), leaf, GRASS)

	for index = 0, 4 do
		ball(1.2, Vector3.new(-1.6 + index * 0.8, 3.6, (index % 2) * 0.4 - 0.2), green, GRASS)
	end
end)

item('Playhouse', 8, 8, 8, function()
	add(Vector3.new(7, 0.4, 7), Vector3.new(0, 0.2, 0), lightWood, WOOD)

	for _, side in {{Vector3.new(7, 4.6, 0.3), Vector3.new(0, 2.7, 3.35)}, {Vector3.new(0.3, 4.6, 7), Vector3.new(-3.35, 2.7, 0)}, {Vector3.new(0.3, 4.6, 7), Vector3.new(3.35, 2.7, 0)}} do
		add(side[1], side[2], yellow, WOOD)
	end

	for _, x in {-2.3, 2.3} do
		add(Vector3.new(2.4, 4.6, 0.3), Vector3.new(x, 2.7, -3.35), yellow, WOOD)
	end

	add(Vector3.new(2.2, 1, 0.3), Vector3.new(0, 4.5, -3.35), yellow, WOOD)
	wedge(Vector3.new(7.6, 2.8, 3.9), Vector3.new(0, 6.4, -1.9), red, WOOD)
	wedge(Vector3.new(7.6, 2.8, 3.9), Vector3.new(0, 6.4, 1.9), red, WOOD, CFrame.Angles(0, math.rad(180), 0))

	for _, x in {-3.4, 3.4} do
		add(Vector3.new(0.1, 1.4, 1.4), Vector3.new(x, 3.2, 0), Color3.fromRGB(200, 235, 255), GLASS).Transparency = 0.4
	end
end)

item('BouncyCastle', 10, 10, 8, function()
	add(Vector3.new(10, 1.4, 10), Vector3.new(0, 0.7, 0), blue, FABRIC)

	for _, x in {-4.4, 4.4} do
		for _, z in {-4.4, 4.4} do
			cyl(1.6, 6.6, Vector3.new(x, 3.3, z), red, FABRIC)
			ball(1.8, Vector3.new(x, 6.9, z), yellow, FABRIC)
		end
	end

	for _, side in {{Vector3.new(8, 3.2, 0.6), Vector3.new(0, 3, 4.4)}, {Vector3.new(0.6, 3.2, 8), Vector3.new(4.4, 3, 0)}, {Vector3.new(0.6, 3.2, 8), Vector3.new(-4.4, 3, 0)}} do
		add(side[1], side[2], yellow, FABRIC)
	end

	for x = -3, 3, 2 do
		add(Vector3.new(1.2, 1, 0.6), Vector3.new(x, 5, 4.4), red, FABRIC)
	end
end)

item('PalmTree', 4, 4, 14, function()
	for index = 0, 8 do
		cyl(1.3 - index * 0.06, 1.4, Vector3.new(math.sin(index * 0.25) * 0.5, 0.7 + index * 1.35, 0), Color3.fromRGB(160, 120, 80), WOOD)
	end

	for index = 1, 7 do
		local angle = index / 7 * math.pi * 2
		blob(Vector3.new(5, 0.3, 1.2), Vector3.new(math.cos(angle) * 2.2 + 0.8, 12.4, math.sin(angle) * 2.2), green, GRASS, CFrame.Angles(0, -angle, math.rad(-20)))
	end

	for index = 1, 3 do
		ball(0.6, Vector3.new(0.8 + math.cos(index * 2) * 0.4, 12, math.sin(index * 2) * 0.4), darkWood, WOOD)
	end
end)

item('Firepit', 4, 4, 2, function()
	for index = 0, 9 do
		local angle = index / 10 * math.pi * 2
		blob(Vector3.new(1, 0.8, 0.8), Vector3.new(math.cos(angle) * 1.5, 0.4, math.sin(angle) * 1.5), stone, Enum.Material.Slate, CFrame.Angles(0, -angle, 0))
	end

	for index = 0, 2 do
		rod(1.8, 0.35, Vector3.new(0, 0.35, 0), darkWood, WOOD, CFrame.Angles(0, index, 0))
	end

	local fire = blob(Vector3.new(1, 1.4, 1), Vector3.new(0, 1, 0), orange, NEON)
	blob(Vector3.new(0.6, 1, 0.6), Vector3.new(0, 1.2, 0), yellow, NEON)
	glow(fire, Color3.fromRGB(255, 160, 70), 18)

	local flames = Instance.new('Fire')
	flames.Size = 3
	flames.Heat = 4
	flames.Parent = fire
end)

item('SoccerGoal', 8, 4, 5, function()
	for _, x in {-3.8, 3.8} do
		add(Vector3.new(0.3, 4.6, 0.3), Vector3.new(x, 2.3, -1.6), white, METAL)
		add(Vector3.new(0.2, 0.2, 3.2), Vector3.new(x, 0.1, 0), white, METAL)
		add(Vector3.new(0.1, 4.4, 3.2), Vector3.new(x, 2.3, 0), white, FABRIC).Transparency = 0.6
	end

	add(Vector3.new(7.9, 0.3, 0.3), Vector3.new(0, 4.6, -1.6), white, METAL)
	add(Vector3.new(7.6, 4.4, 0.1), Vector3.new(0, 2.3, 1.6), white, FABRIC).Transparency = 0.6
	add(Vector3.new(7.6, 0.1, 3.2), Vector3.new(0, 4.5, 0), white, FABRIC).Transparency = 0.6
	ball(1, Vector3.new(1.5, 0.5, -2.2), white, PLASTIC)
end)

print('Furniture v4 built!', #folder:GetChildren())
