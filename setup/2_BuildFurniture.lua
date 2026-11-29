local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local old = SSG:FindFirstChild('OldMap') or Instance.new('Folder', SSG)
old.Name = 'OldMap'

local existing = RPS.Assets:FindFirstChild('Furniture')

if existing then
	existing.Name = 'OldFurniture'
	existing.Parent = old
end

local folder = Instance.new('Folder')
folder.Name = 'Furniture'
folder.Parent = RPS.Assets

local WOOD = Enum.Material.Wood
local PLASTIC = Enum.Material.SmoothPlastic
local FABRIC = Enum.Material.Fabric
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local METAL = Enum.Material.Metal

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

local function disc(Diameter: number, Thickness: number, Y: number, Color: Color3, Material: Enum.Material?): Part
	return add(Vector3.new(Thickness, Diameter, Diameter), Vector3.new(0, Y, 0), Color, Material, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
end

local function legs(Width: number, Depth: number, Height: number, Color: Color3)
	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.3, Height, 0.3), Vector3.new(x * (Width / 2 - 0.3), Height / 2, z * (Depth / 2 - 0.3)), Color, WOOD)
		end
	end
end

local function item(Id: string, Width: number, Depth: number, Height: number, Build: () -> ())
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

local teal = Color3.fromRGB(70, 190, 190)
local brown = Color3.fromRGB(150, 100, 60)
local white = Color3.fromRGB(245, 245, 250)
local pink = Color3.fromRGB(255, 130, 180)
local yellow = Color3.fromRGB(255, 214, 64)
local dark = Color3.fromRGB(40, 40, 50)
local blue = Color3.fromRGB(90, 170, 255)

item('Sofa', 7, 3, 3.5, function()
	add(Vector3.new(7, 1.2, 3), Vector3.new(0, 0.6, 0), teal, FABRIC)
	add(Vector3.new(5.4, 0.6, 2.2), Vector3.new(0, 1.5, -0.3), Color3.fromRGB(110, 215, 215), FABRIC)
	add(Vector3.new(7, 2.3, 0.8), Vector3.new(0, 2.3, 1.1), teal, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.8, 2, 3), Vector3.new(x * 3.1, 1.4, 0), teal, FABRIC)
	end
end)

item('Armchair', 3, 3, 3.5, function()
	add(Vector3.new(3, 1.2, 3), Vector3.new(0, 0.6, 0), pink, FABRIC)
	add(Vector3.new(1.6, 0.5, 2.2), Vector3.new(0, 1.45, -0.3), Color3.fromRGB(255, 170, 205), FABRIC)
	add(Vector3.new(3, 2.3, 0.7), Vector3.new(0, 2.3, 1.15), pink, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.7, 1.9, 3), Vector3.new(x * 1.15, 1.35, 0), pink, FABRIC)
	end
end)

item('CoffeeTable', 4, 2, 1.6, function()
	add(Vector3.new(4, 0.3, 2), Vector3.new(0, 1.45, 0), brown, WOOD)
	legs(4, 2, 1.3, brown)
end)

item('TV', 5, 2, 4.5, function()
	add(Vector3.new(5, 1.4, 1.6), Vector3.new(0, 0.7, 0), brown, WOOD)
	add(Vector3.new(4.8, 2.8, 0.3), Vector3.new(0, 3, 0.3), dark)
	add(Vector3.new(4.4, 2.4, 0.1), Vector3.new(0, 3, 0.12), Color3.fromRGB(80, 200, 255), NEON)
end)

item('Bookshelf', 4, 2, 6, function()
	add(Vector3.new(4, 6, 0.3), Vector3.new(0, 3, 0.85), brown, WOOD)

	for _, x in {-1, 1} do
		add(Vector3.new(0.3, 6, 2), Vector3.new(x * 1.85, 3, 0), brown, WOOD)
	end

	local bookColors = {Color3.fromRGB(255, 90, 90), blue, yellow, Color3.fromRGB(130, 230, 90), pink}

	for shelf = 0, 3 do
		add(Vector3.new(3.4, 0.25, 2), Vector3.new(0, 0.15 + shelf * 1.9, 0), brown, WOOD)

		if shelf < 3 then
			for book = 0, 5 do
				add(Vector3.new(0.4, 1.3, 1.3), Vector3.new(-1.3 + book * 0.5, 0.95 + shelf * 1.9, 0.2), bookColors[(book + shelf) % #bookColors + 1])
			end
		end
	end
end)

item('Rug', 6, 6, 0.2, function()
	disc(6, 0.1, 0.05, Color3.fromRGB(255, 160, 80), FABRIC)
	disc(4, 0.12, 0.06, Color3.fromRGB(255, 220, 120), FABRIC)
end)

item('FloorLamp', 2, 2, 6, function()
	disc(1.6, 0.3, 0.15, dark, METAL)
	add(Vector3.new(0.3, 4.6, 0.3), Vector3.new(0, 2.6, 0), dark, METAL)

	local shade = disc(2, 1.4, 5.2, Color3.fromRGB(255, 235, 170), FABRIC)
	local light = Instance.new('PointLight')
	light.Range = 16
	light.Brightness = 1.5
	light.Color = Color3.fromRGB(255, 225, 160)
	light.Parent = shade
end)

item('Plant', 2, 2, 3.5, function()
	disc(1.8, 1.4, 0.7, Color3.fromRGB(220, 110, 70))
	add(Vector3.new(1.8, 1.8, 1.8), Vector3.new(0, 2.2, 0), Color3.fromRGB(80, 190, 80), PLASTIC, Enum.PartType.Ball)
	add(Vector3.new(1.3, 1.3, 1.3), Vector3.new(0.3, 3, 0.2), Color3.fromRGB(100, 210, 90), PLASTIC, Enum.PartType.Ball)
end)

item('Bed', 4, 7, 3.5, function()
	add(Vector3.new(4, 1, 7), Vector3.new(0, 0.5, 0), brown, WOOD)
	add(Vector3.new(3.8, 0.8, 6.6), Vector3.new(0, 1.4, -0.1), white, FABRIC)
	add(Vector3.new(3.9, 0.3, 4.4), Vector3.new(0, 1.9, -1.2), pink, FABRIC)
	add(Vector3.new(2.8, 0.6, 1.3), Vector3.new(0, 2.1, 2.3), white, FABRIC)
	add(Vector3.new(4, 3.5, 0.5), Vector3.new(0, 1.75, 3.25), brown, WOOD)
end)

item('BunkBed', 4, 7, 7.5, function()
	for _, level in {0, 3.8} do
		add(Vector3.new(4, 0.6, 7), Vector3.new(0, 0.9 + level, 0), brown, WOOD)
		add(Vector3.new(3.8, 0.7, 6.6), Vector3.new(0, 1.5 + level, 0), white, FABRIC)
		add(Vector3.new(3.9, 0.3, 4.4), Vector3.new(0, 1.95 + level, -1.2), level == 0 and blue or Color3.fromRGB(130, 230, 90), FABRIC)
	end

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.4, 7.5, 0.4), Vector3.new(x * 1.8, 3.75, z * 3.3), brown, WOOD)
		end
	end

	for rung = 1, 5 do
		add(Vector3.new(0.2, 0.2, 1.2), Vector3.new(-2.05, rung * 1.1, -2.6), brown, WOOD)
	end
end)

item('Nightstand', 2, 2, 2, function()
	add(Vector3.new(2, 2, 2), Vector3.new(0, 1, 0), brown, WOOD)
	add(Vector3.new(0.3, 0.3, 0.2), Vector3.new(0, 1.3, -1.05), yellow, METAL)
end)

item('Dresser', 4, 2, 3.5, function()
	add(Vector3.new(4, 3.5, 2), Vector3.new(0, 1.75, 0), Color3.fromRGB(240, 200, 160), WOOD)

	for row = 0, 2 do
		add(Vector3.new(3.6, 0.9, 0.1), Vector3.new(0, 0.7 + row * 1.05, -1.02), Color3.fromRGB(220, 175, 130), WOOD)
		add(Vector3.new(0.6, 0.2, 0.2), Vector3.new(0, 0.7 + row * 1.05, -1.1), yellow, METAL)
	end
end)

item('Wardrobe', 4, 2, 7, function()
	add(Vector3.new(4, 7, 2), Vector3.new(0, 3.5, 0), Color3.fromRGB(170, 120, 230), WOOD)
	add(Vector3.new(0.1, 6.6, 0.1), Vector3.new(0, 3.5, -1.02), dark)

	for _, x in {-1, 1} do
		add(Vector3.new(0.2, 0.8, 0.2), Vector3.new(x * 0.4, 3.5, -1.1), yellow, METAL)
	end
end)

item('Fridge', 3, 3, 7, function()
	add(Vector3.new(3, 7, 3), Vector3.new(0, 3.5, 0), white)
	add(Vector3.new(2.9, 0.1, 0.1), Vector3.new(0, 4.8, -1.52), Color3.fromRGB(180, 180, 190))
	add(Vector3.new(0.2, 1.2, 0.3), Vector3.new(1.1, 5.6, -1.6), Color3.fromRGB(180, 180, 190), METAL)
	add(Vector3.new(0.2, 2, 0.3), Vector3.new(1.1, 3.4, -1.6), Color3.fromRGB(180, 180, 190), METAL)
	add(Vector3.new(0.5, 0.5, 0.1), Vector3.new(-0.6, 5.5, -1.52), pink)
	add(Vector3.new(0.5, 0.5, 0.1), Vector3.new(-0.2, 3.5, -1.52), yellow)
end)

item('Stove', 3, 3, 3.5, function()
	add(Vector3.new(3, 3.3, 3), Vector3.new(0, 1.65, 0), white)
	add(Vector3.new(3, 0.2, 3), Vector3.new(0, 3.4, 0), dark)

	for _, x in {-0.7, 0.7} do
		for _, z in {-0.7, 0.7} do
			add(Vector3.new(0.1, 1, 1), Vector3.new(x, 3.52, z), Color3.fromRGB(255, 80, 60), NEON, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
		end
	end

	add(Vector3.new(2.4, 1.6, 0.1), Vector3.new(0, 1.4, -1.52), Color3.fromRGB(60, 60, 70), GLASS)
end)

item('Counter', 4, 3, 3.5, function()
	add(Vector3.new(4, 3.2, 3), Vector3.new(0, 1.6, 0), Color3.fromRGB(130, 200, 230), WOOD)
	add(Vector3.new(4.1, 0.3, 3.1), Vector3.new(0, 3.35, 0), white, Enum.Material.Marble)

	for _, x in {-1, 1} do
		add(Vector3.new(0.6, 0.2, 0.2), Vector3.new(x, 2.6, -1.55), yellow, METAL)
	end
end)

item('DiningTable', 6, 4, 3, function()
	add(Vector3.new(6, 0.3, 4), Vector3.new(0, 2.85, 0), brown, WOOD)
	legs(6, 4, 2.7, brown)
	add(Vector3.new(1, 0.6, 1), Vector3.new(0, 3.3, 0), Color3.fromRGB(255, 90, 90), PLASTIC, Enum.PartType.Ball)
end)

item('Chair', 2, 2, 4, function()
	add(Vector3.new(2, 0.3, 2), Vector3.new(0, 1.8, 0), Color3.fromRGB(255, 170, 60), WOOD)
	legs(2, 2, 1.65, brown)
	add(Vector3.new(2, 2.2, 0.3), Vector3.new(0, 3, 0.85), Color3.fromRGB(255, 170, 60), WOOD)
end)

item('Toilet', 2, 3, 3.5, function()
	add(Vector3.new(1.4, 1.2, 1.8), Vector3.new(0, 0.6, -0.4), white)
	add(Vector3.new(1.8, 0.3, 2), Vector3.new(0, 1.35, -0.4), white)
	add(Vector3.new(1.9, 2, 0.9), Vector3.new(0, 2, 1.05), white)
	add(Vector3.new(0.4, 0.2, 0.2), Vector3.new(0.6, 2.7, 0.55), Color3.fromRGB(180, 180, 190), METAL)
end)

item('Bathtub', 4, 7, 2.5, function()
	add(Vector3.new(4, 2.5, 7), Vector3.new(0, 1.25, 0), white)
	add(Vector3.new(3.2, 0.2, 6.2), Vector3.new(0, 2.4, 0), Color3.fromRGB(120, 200, 255), GLASS)

	for bubble = 1, 8 do
		local x = (bubble % 3 - 1) * 0.9
		local z = (bubble - 4.5) * 0.7

		add(Vector3.one * (0.7 + (bubble % 2) * 0.4), Vector3.new(x, 2.7, z), white, PLASTIC, Enum.PartType.Ball)
	end

	add(Vector3.new(0.4, 0.8, 0.4), Vector3.new(0, 2.9, 3.2), Color3.fromRGB(180, 180, 190), METAL)
end)

item('Sink', 2, 2, 3.5, function()
	add(Vector3.new(0.8, 2.6, 0.8), Vector3.new(0, 1.3, 0.2), white)
	add(Vector3.new(2, 0.7, 2), Vector3.new(0, 2.95, 0), white)
	add(Vector3.new(1.4, 0.1, 1.2), Vector3.new(0, 3.31, -0.1), Color3.fromRGB(120, 200, 255), GLASS)
	add(Vector3.new(0.2, 0.6, 0.2), Vector3.new(0, 3.5, 0.75), Color3.fromRGB(180, 180, 190), METAL)
end)

item('Duck', 6, 6, 7, function()
	add(Vector3.one * 5.5, Vector3.new(0, 2.75, 0.3), yellow, PLASTIC, Enum.PartType.Ball)
	add(Vector3.one * 3.4, Vector3.new(0, 5.3, -1.3), yellow, PLASTIC, Enum.PartType.Ball)
	add(Vector3.new(1.6, 0.6, 1.4), Vector3.new(0, 5.1, -3), Color3.fromRGB(255, 140, 40))

	for _, x in {-0.7, 0.7} do
		add(Vector3.one * 0.6, Vector3.new(x, 5.9, -2.8), dark, PLASTIC, Enum.PartType.Ball)
	end

	add(Vector3.new(1.5, 1.5, 1.5), Vector3.new(0, 3.6, 2.7), yellow, PLASTIC, Enum.PartType.Ball)
end)

item('Trampoline', 6, 6, 1.6, function()
	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.3, 1.3, 0.3), Vector3.new(x * 2, 0.65, z * 2), dark, METAL)
		end
	end

	disc(6, 0.3, 1.45, blue)
	disc(5, 0.32, 1.46, dark, FABRIC)
end)

item('GamingPC', 4, 2, 4.5, function()
	add(Vector3.new(4, 0.3, 2), Vector3.new(0, 2.6, 0), dark)
	legs(4, 2, 2.45, dark)
	add(Vector3.new(2.6, 1.6, 0.2), Vector3.new(0, 3.75, 0.5), dark)
	add(Vector3.new(2.4, 1.4, 0.1), Vector3.new(0, 3.75, 0.38), Color3.fromRGB(120, 90, 255), NEON)
	add(Vector3.new(1.6, 0.1, 0.5), Vector3.new(0, 2.8, -0.4), Color3.fromRGB(255, 90, 200), NEON)
	add(Vector3.new(0.8, 1.6, 1.6), Vector3.new(1.4, 3.55, 0.1), dark)
	add(Vector3.new(0.1, 1.4, 0.1), Vector3.new(1.0, 3.55, -0.7), Color3.fromRGB(90, 255, 200), NEON)
end)

item('Aquarium', 5, 2, 4.5, function()
	add(Vector3.new(5, 2, 2), Vector3.new(0, 1, 0), brown, WOOD)

	local tank = add(Vector3.new(4.8, 2.4, 1.8), Vector3.new(0, 3.2, 0), Color3.fromRGB(150, 220, 255), GLASS)
	tank.Transparency = 0.6

	add(Vector3.new(4.6, 1.8, 1.6), Vector3.new(0, 3, 0), Color3.fromRGB(70, 160, 255), GLASS).Transparency = 0.5

	for fish = 1, 4 do
		add(Vector3.new(0.6, 0.35, 0.15), Vector3.new(-1.6 + fish * 0.7, 2.6 + (fish % 2) * 0.6, 0), fish % 2 == 0 and Color3.fromRGB(255, 150, 40) or pink, NEON)
	end
end)

print('Furniture built!', #folder:GetChildren())
