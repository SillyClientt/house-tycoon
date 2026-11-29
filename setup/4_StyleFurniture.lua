local RPS = game:GetService('ReplicatedStorage')

local folder = RPS.Assets.Furniture

local WOOD = Enum.Material.Wood
local PLASTIC = Enum.Material.SmoothPlastic
local FABRIC = Enum.Material.Fabric
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local METAL = Enum.Material.Metal
local LEATHER = Enum.Material.Leather
local CERAMIC = Enum.Material.CeramicTiles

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

local function disc(Diameter: number, Thickness: number, Y: number, Color: Color3, Material: Enum.Material?, X: number?, Z: number?): Part
	return add(Vector3.new(Thickness, Diameter, Diameter), Vector3.new(X or 0, Y, Z or 0), Color, Material, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
end

local function ball(Diameter: number, Position: Vector3, Color: Color3, Material: Enum.Material?): Part
	return add(Vector3.one * Diameter, Position, Color, Material, Enum.PartType.Ball)
end

local function glow(Part: BasePart, Color: Color3, Range: number)
	local light = Instance.new('PointLight')
	light.Range = Range
	light.Brightness = 1.4
	light.Color = Color
	light.Parent = Part
end

local function legs(Width: number, Depth: number, Height: number, Color: Color3, Thickness: number?)
	local size = Thickness or 0.3

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(size, Height, size), Vector3.new(x * (Width / 2 - size), Height / 2, z * (Depth / 2 - size)), Color, WOOD)
		end
	end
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

local dark = Color3.fromRGB(40, 40, 50)
local white = Color3.fromRGB(245, 245, 250)
local gold = Color3.fromRGB(215, 170, 60)
local darkWood = Color3.fromRGB(80, 50, 35)
local wood = Color3.fromRGB(150, 100, 60)
local clay = Color3.fromRGB(200, 100, 60)
local leaf = Color3.fromRGB(70, 170, 70)

item('Kotatsu', 4, 4, 1.8, function()
	add(Vector3.new(4.4, 1.2, 4.4), Vector3.new(0, 0.7, 0), Color3.fromRGB(200, 70, 80), FABRIC)
	add(Vector3.new(4, 0.3, 4), Vector3.new(0, 1.45, 0), darkWood, WOOD)
	ball(0.9, Vector3.new(0.6, 1.9, 0.3), Color3.fromRGB(255, 150, 40))
	ball(0.8, Vector3.new(-0.5, 1.85, -0.4), Color3.fromRGB(255, 160, 50))

	for _, z in {-1, 1} do
		add(Vector3.new(1.6, 0.3, 1.4), Vector3.new(0, 0.15, z * 2.9), Color3.fromRGB(60, 80, 140), FABRIC)
	end
end)

item('Futon', 4, 7, 0.9, function()
	add(Vector3.new(3.6, 0.5, 6.6), Vector3.new(0, 0.25, 0), white, FABRIC)
	add(Vector3.new(3.7, 0.2, 4.2), Vector3.new(0, 0.6, -1.1), Color3.fromRGB(60, 80, 150), FABRIC)
	add(Vector3.new(2, 0.4, 1.1), Vector3.new(0, 0.7, 2.6), Color3.fromRGB(240, 220, 180), FABRIC)
end)

item('Bonsai', 2, 2, 3, function()
	add(Vector3.new(1.8, 0.6, 1.2), Vector3.new(0, 0.3, 0), Color3.fromRGB(60, 90, 140), CERAMIC)
	add(Vector3.new(0.3, 1.6, 0.3), Vector3.new(0.1, 1.3, 0), darkWood, WOOD, nil, CFrame.Angles(0, 0, math.rad(-20)))
	ball(1.2, Vector3.new(0.5, 2.3, 0), leaf)
	ball(0.9, Vector3.new(-0.4, 2, 0.1), leaf)
	ball(0.8, Vector3.new(0.1, 2.7, -0.1), Color3.fromRGB(90, 190, 80))
end)

item('PaperLantern', 2, 2, 5, function()
	add(Vector3.new(1.6, 0.3, 1.6), Vector3.new(0, 0.15, 0), darkWood, WOOD)

	local shade = add(Vector3.new(1.4, 3, 1.4), Vector3.new(0, 2.6, 0), Color3.fromRGB(255, 245, 215), NEON)
	shade.Transparency = 0.15
	glow(shade, Color3.fromRGB(255, 225, 170), 16)

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.15, 3.4, 0.15), Vector3.new(x * 0.72, 2.6, z * 0.72), darkWood, WOOD)
		end
	end

	add(Vector3.new(1.6, 0.2, 1.6), Vector3.new(0, 4.3, 0), darkWood, WOOD)
end)

item('Divan', 7, 3, 3, function()
	add(Vector3.new(7, 1, 3), Vector3.new(0, 0.5, 0), Color3.fromRGB(150, 30, 40), FABRIC)
	add(Vector3.new(6.8, 0.4, 2.6), Vector3.new(0, 1.2, -0.1), Color3.fromRGB(190, 50, 50), FABRIC)

	local colors = {Color3.fromRGB(40, 110, 200), gold, Color3.fromRGB(40, 110, 200)}

	for index, x in {-2.2, 0, 2.2} do
		add(Vector3.new(2, 1.6, 0.6), Vector3.new(x, 2.1, 1.1), colors[index], FABRIC)
	end

	for _, x in {-1, 1} do
		add(Vector3.new(2.6, 1, 1), Vector3.new(x * 3.1, 1.8, -0.1), gold, FABRIC, Enum.PartType.Cylinder, CFrame.Angles(0, math.rad(90), 0))
	end
end)

item('TeaSet', 2, 2, 2.4, function()
	disc(1.9, 0.15, 1.3, gold, METAL)
	add(Vector3.new(0.2, 1.2, 0.2), Vector3.new(0, 0.6, 0), gold, METAL)
	disc(1, 0.1, 0.05, gold, METAL)
	disc(0.8, 0.5, 1.65, Color3.fromRGB(200, 40, 40), METAL)
	disc(0.6, 0.45, 2.1, white, METAL)
	ball(0.3, Vector3.new(0, 2.4, 0), dark)

	for _, angle in {0, 120, 240} do
		local x = math.cos(math.rad(angle)) * 0.7
		local z = math.sin(math.rad(angle)) * 0.7

		disc(0.25, 0.4, 1.55, Color3.fromRGB(180, 60, 40), GLASS, x, z).Transparency = 0.3
	end
end)

item('MosaicLamp', 2, 2, 5, function()
	disc(1.4, 0.3, 0.15, gold, METAL)
	add(Vector3.new(0.2, 3, 0.2), Vector3.new(0, 1.8, 0), gold, METAL)

	local globe = ball(1.8, Vector3.new(0, 3.9, 0), Color3.fromRGB(255, 200, 120), NEON)
	globe.Transparency = 0.2
	glow(globe, Color3.fromRGB(255, 190, 120), 18)

	local colors = {Color3.fromRGB(40, 120, 220), Color3.fromRGB(220, 40, 60), Color3.fromRGB(40, 180, 120), gold}

	for index = 1, 8 do
		local angle = math.rad(index * 45)

		add(Vector3.new(0.35, 0.35, 0.1), Vector3.new(math.cos(angle) * 0.88, 3.9 + (index % 2) * 0.4 - 0.2, math.sin(angle) * 0.88), colors[index % #colors + 1], GLASS, nil, CFrame.Angles(0, -angle + math.rad(90), 0))
	end
end)

item('Majlis', 7, 3, 2.6, function()
	add(Vector3.new(7, 0.8, 3), Vector3.new(0, 0.4, 0), Color3.fromRGB(140, 30, 40), FABRIC)
	add(Vector3.new(7, 1.6, 0.7), Vector3.new(0, 1.6, 1.15), Color3.fromRGB(170, 40, 45), FABRIC)
	add(Vector3.new(7.05, 0.15, 3.05), Vector3.new(0, 0.82, 0), gold, FABRIC)

	for _, x in {-1, 1} do
		add(Vector3.new(0.7, 1.1, 2.2), Vector3.new(x * 3.15, 1.3, -0.2), Color3.fromRGB(200, 150, 60), FABRIC)
	end
end)

item('Dallah', 2, 2, 2.2, function()
	disc(1.8, 0.15, 0.08, gold, METAL)
	disc(0.9, 0.9, 0.6, gold, METAL)
	disc(0.5, 0.6, 1.3, gold, METAL)
	ball(0.5, Vector3.new(0, 1.8, 0), gold, METAL)
	add(Vector3.new(0.18, 0.18, 0.9), Vector3.new(0, 1.2, -0.55), gold, METAL, nil, CFrame.Angles(math.rad(-35), 0, 0))

	for _, x in {-0.6, 0.6} do
		disc(0.3, 0.25, 0.28, white, PLASTIC, x, 0.5)
	end
end)

item('Mabkhara', 2, 2, 2.4, function()
	add(Vector3.new(1.1, 0.2, 1.1), Vector3.new(0, 0.1, 0), gold, METAL)
	add(Vector3.new(0.8, 1.4, 0.8), Vector3.new(0, 0.9, 0), darkWood, WOOD)

	for _, y in {0.5, 1.4} do
		add(Vector3.new(0.9, 0.15, 0.9), Vector3.new(0, y, 0), gold, METAL)
	end

	disc(1, 0.3, 1.75, gold, METAL)

	local smoke = ball(0.6, Vector3.new(0, 2.15, 0), Color3.fromRGB(230, 230, 240))
	smoke.Transparency = 0.5
end)

item('Fanoos', 2, 2, 4, function()
	add(Vector3.new(1.4, 0.3, 1.4), Vector3.new(0, 0.15, 0), gold, METAL)

	local body = add(Vector3.new(1.2, 2.2, 1.2), Vector3.new(0, 1.4, 0), Color3.fromRGB(255, 170, 60), NEON)
	body.Transparency = 0.25
	glow(body, Color3.fromRGB(255, 180, 90), 18)

	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.12, 2.3, 0.12), Vector3.new(x * 0.62, 1.4, z * 0.62), gold, METAL)
		end
	end

	add(Vector3.new(1.2, 0.5, 1.2), Vector3.new(0, 2.75, 0), gold, METAL)
	ball(0.6, Vector3.new(0, 3.2, 0), gold, METAL)
	add(Vector3.new(0.1, 0.5, 0.1), Vector3.new(0, 3.7, 0), gold, METAL)
end)

item('Recliner', 3, 4, 3.6, function()
	local brown = Color3.fromRGB(110, 70, 45)

	add(Vector3.new(3, 1.3, 3), Vector3.new(0, 0.65, 0.5), brown, LEATHER)
	add(Vector3.new(2.2, 0.5, 2.4), Vector3.new(0, 1.5, 0.2), Color3.fromRGB(130, 85, 55), LEATHER)
	add(Vector3.new(3, 2.6, 0.8), Vector3.new(0, 2.3, 1.6), brown, LEATHER, nil, CFrame.Angles(math.rad(-12), 0, 0))
	add(Vector3.new(2.2, 0.4, 1.2), Vector3.new(0, 1, -1.4), Color3.fromRGB(130, 85, 55), LEATHER)

	for _, x in {-1, 1} do
		add(Vector3.new(0.4, 1.9, 3), Vector3.new(x * 1.3, 1.25, 0.5), brown, LEATHER)
	end
end)

item('Fireplace', 5, 2, 7, function()
	local brick = Color3.fromRGB(170, 75, 60)

	add(Vector3.new(5, 4.5, 2), Vector3.new(0, 2.25, 0), brick, Enum.Material.Brick)
	add(Vector3.new(2.8, 2.4, 0.3), Vector3.new(0, 1.2, -0.9), dark, PLASTIC)
	add(Vector3.new(5.6, 0.4, 2.4), Vector3.new(0, 4.7, -0.1), wood, WOOD)
	add(Vector3.new(2.4, 2.1, 1.8), Vector3.new(0, 5.95, 0.1), brick, Enum.Material.Brick)

	local fire = add(Vector3.new(1.8, 1.1, 0.4), Vector3.new(0, 0.65, -0.7), Color3.fromRGB(255, 120, 30), NEON)
	glow(fire, Color3.fromRGB(255, 140, 60), 20)

	add(Vector3.new(1.2, 0.8, 0.3), Vector3.new(0, 0.9, -0.75), Color3.fromRGB(255, 210, 60), NEON)

	for _, x in {-1.2, 0, 1.2} do
		disc(0.5, 0.6, 5.1, Color3.fromRGB(220, 60, 60), PLASTIC, x, 0)
	end
end)

item('Grill', 3, 2, 4, function()
	for _, x in {-1, 1} do
		add(Vector3.new(0.2, 2.4, 0.2), Vector3.new(x * 0.9, 1.2, 0), dark, METAL)
	end

	add(Vector3.new(2.6, 1, 1.6), Vector3.new(0, 2.7, 0), dark, METAL)
	add(Vector3.new(2.4, 0.2, 1.4), Vector3.new(0, 3.25, 0), Color3.fromRGB(255, 110, 30), NEON)
	add(Vector3.new(2.6, 0.9, 0.2), Vector3.new(0, 3.75, 0.75), dark, METAL)

	for _, x in {-0.7, 0, 0.7} do
		add(Vector3.new(0.5, 0.25, 0.5), Vector3.new(x, 3.45, -0.2), Color3.fromRGB(120, 60, 30), PLASTIC)
	end

	add(Vector3.new(3, 0.2, 1.8), Vector3.new(0, 1, 0), Color3.fromRGB(200, 40, 40), METAL)
end)

item('Hammock', 7, 3, 4.5, function()
	for _, x in {-1, 1} do
		add(Vector3.new(0.4, 4.5, 0.4), Vector3.new(x * 3.3, 2.25, 0), wood, WOOD)
		add(Vector3.new(0.4, 0.4, 2), Vector3.new(x * 3.3, 0.2, 0), wood, WOOD)
	end

	local stripes = {Color3.fromRGB(240, 90, 60), Color3.fromRGB(250, 200, 60), Color3.fromRGB(60, 170, 150), Color3.fromRGB(230, 60, 130)}

	for index = 1, 4 do
		add(Vector3.new(5.6, 0.2, 0.6), Vector3.new(0, 2.4, -0.9 + (index - 1) * 0.6), stripes[index], FABRIC)
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.6, 0.1, 0.1), Vector3.new(x * 3, 2.9, 0), Color3.fromRGB(230, 220, 200), FABRIC, nil, CFrame.Angles(0, 0, math.rad(x * -35)))
	end
end)

item('Cactus', 2, 2, 4.5, function()
	disc(1.6, 1, 0.5, clay, CERAMIC)
	disc(0.9, 3.4, 2.6, Color3.fromRGB(60, 150, 70), PLASTIC)
	ball(0.9, Vector3.new(0, 4.3, 0), Color3.fromRGB(60, 150, 70))
	add(Vector3.new(0.6, 0.6, 0.6), Vector3.new(0.7, 2.6, 0), Color3.fromRGB(60, 150, 70))
	disc(0.6, 1.2, 3.2, Color3.fromRGB(60, 150, 70), PLASTIC, 0.95, 0)
	add(Vector3.new(0.6, 0.6, 0.6), Vector3.new(-0.7, 3.1, 0), Color3.fromRGB(60, 150, 70))
	disc(0.6, 1, 3.6, Color3.fromRGB(60, 150, 70), PLASTIC, -0.95, 0)
	ball(0.4, Vector3.new(0, 4.75, 0), Color3.fromRGB(255, 90, 140))
end)

item('Talavera', 2, 2, 3.2, function()
	ball(1.6, Vector3.new(0, 0.9, 0), Color3.fromRGB(245, 245, 255), CERAMIC)
	disc(1.7, 0.3, 0.9, Color3.fromRGB(30, 70, 170), CERAMIC)
	disc(0.8, 0.8, 1.9, Color3.fromRGB(30, 70, 170), CERAMIC)

	local colors = {Color3.fromRGB(255, 80, 120), Color3.fromRGB(255, 200, 40), Color3.fromRGB(255, 120, 40)}

	for index, offset in {Vector3.new(0, 2.8, 0), Vector3.new(0.5, 2.6, 0.2), Vector3.new(-0.5, 2.6, -0.2)} do
		add(Vector3.new(0.1, 0.8, 0.1), offset - Vector3.new(0, 0.5, 0), leaf)
		ball(0.6, offset, colors[index])
	end
end)

item('EggChair', 3, 3, 4.6, function()
	disc(2.2, 0.3, 0.15, Color3.fromRGB(180, 180, 190), METAL)
	add(Vector3.new(0.3, 0.8, 0.3), Vector3.new(0, 0.6, 0), Color3.fromRGB(180, 180, 190), METAL)
	ball(3, Vector3.new(0, 2.8, 0.1), white)
	ball(2.2, Vector3.new(0, 2.6, -0.35), Color3.fromRGB(120, 130, 150), FABRIC)

	add(Vector3.new(2.6, 0.5, 1.6), Vector3.new(0, 1.9, -0.6), Color3.fromRGB(140, 150, 170), FABRIC)
end)

item('FurRug', 6, 4, 0.3, function()
	add(Vector3.new(6, 0.25, 4), Vector3.new(0, 0.125, 0), Color3.fromRGB(245, 242, 235), FABRIC)

	for _, x in {-2.6, 2.6} do
		for _, z in {-1.6, 0, 1.6} do
			ball(0.7, Vector3.new(x, 0.2, z), Color3.fromRGB(240, 236, 228), FABRIC)
		end
	end
end)

item('Candles', 2, 2, 1.6, function()
	disc(1.8, 0.15, 0.08, wood, WOOD)

	for index, offset in {Vector3.new(-0.5, 0, 0.3), Vector3.new(0.4, 0, 0.4), Vector3.new(0, 0, -0.45)} do
		local height = 0.5 + index * 0.25

		disc(0.4, height, 0.15 + height / 2, white, PLASTIC, offset.X, offset.Z)

		local flame = ball(0.25, Vector3.new(offset.X, 0.3 + height, offset.Z), Color3.fromRGB(255, 190, 60), NEON)

		if index == 2 then
			glow(flame, Color3.fromRGB(255, 190, 110), 12)
		end
	end
end)

item('FoldingScreen', 6, 2, 6, function()
	local red = Color3.fromRGB(170, 25, 30)

	for index, x in {-2, 0, 2} do
		local angle = if index == 2 then 0 else math.rad(index == 1 and 20 or -20)
		local cf = CFrame.new(x, 3, if index == 2 then 0.3 else 0) * CFrame.Angles(0, angle, 0)

		add(Vector3.new(2, 6, 0.25), Vector3.zero, red, PLASTIC).CFrame = cf

		local paper = add(Vector3.new(1.6, 4.8, 0.3), Vector3.zero, Color3.fromRGB(250, 240, 215), PLASTIC)
		paper.CFrame = cf

		ball(0.6, Vector3.zero, Color3.fromRGB(230, 120, 160)).CFrame = cf * CFrame.new(0.2, 0.8, -0.2)
		ball(0.4, Vector3.zero, Color3.fromRGB(230, 120, 160)).CFrame = cf * CFrame.new(-0.3, 1.3, -0.2)
	end
end)

item('RedLantern', 2, 2, 6, function()
	disc(1.4, 0.3, 0.15, darkWood, WOOD)
	add(Vector3.new(0.2, 3.4, 0.2), Vector3.new(0, 1.9, 0), darkWood, WOOD)

	local lantern = ball(2, Vector3.new(0, 4.5, 0), Color3.fromRGB(230, 30, 30), NEON)
	glow(lantern, Color3.fromRGB(255, 90, 70), 18)

	disc(1.1, 0.25, 3.55, gold, METAL)
	disc(1.1, 0.25, 5.45, gold, METAL)
	add(Vector3.new(0.12, 0.7, 0.12), Vector3.new(0, 3.1, 0), gold, FABRIC)
end)

item('TeaTable', 4, 4, 2.2, function()
	add(Vector3.new(4, 0.3, 4), Vector3.new(0, 1.45, 0), Color3.fromRGB(70, 35, 25), WOOD)
	legs(4, 4, 1.3, Color3.fromRGB(70, 35, 25), 0.4)
	ball(0.8, Vector3.new(0, 1.95, 0), Color3.fromRGB(240, 240, 245), CERAMIC)
	add(Vector3.new(0.12, 0.12, 0.5), Vector3.new(0, 2, -0.5), Color3.fromRGB(240, 240, 245), CERAMIC)

	for _, offset in {Vector3.new(1.1, 0, 1.1), Vector3.new(-1.1, 0, 1.1), Vector3.new(1.1, 0, -1.1)} do
		disc(0.4, 0.3, 1.75, Color3.fromRGB(240, 240, 245), CERAMIC, offset.X, offset.Z)
	end
end)

item('Pouf', 2, 2, 1.5, function()
	disc(2, 1.4, 0.7, Color3.fromRGB(200, 120, 50), LEATHER)
	disc(1.4, 0.08, 1.43, gold, FABRIC)
	disc(2.04, 0.15, 0.7, Color3.fromRGB(120, 60, 30), LEATHER)
end)

item('BrassLantern', 2, 2, 3.4, function()
	add(Vector3.new(1.4, 0.2, 1.4), Vector3.new(0, 0.1, 0), gold, METAL)

	local body = add(Vector3.new(1.2, 1.8, 1.2), Vector3.new(0, 1.1, 0), Color3.fromRGB(255, 190, 90), NEON)
	body.Transparency = 0.35
	glow(body, Color3.fromRGB(255, 190, 110), 16)

	for _, face in {CFrame.new(0, 0, -0.62), CFrame.new(0, 0, 0.62), CFrame.new(0.62, 0, 0) * CFrame.Angles(0, math.rad(90), 0), CFrame.new(-0.62, 0, 0) * CFrame.Angles(0, math.rad(90), 0)} do
		add(Vector3.new(1.2, 1.8, 0.08), Vector3.zero, gold, METAL).CFrame = CFrame.new(0, 1.1, 0) * face
	end

	for _, face in {CFrame.new(0, 0, -0.68), CFrame.new(0.68, 0, 0)} do
		for _, y in {-0.4, 0.2} do
			ball(0.3, Vector3.zero, Color3.fromRGB(255, 220, 140), NEON).CFrame = CFrame.new(0, 1.1 + y, 0) * face
		end
	end

	ball(1.2, Vector3.new(0, 2.2, 0), gold, METAL)
	add(Vector3.new(0.1, 0.6, 0.1), Vector3.new(0, 3, 0), gold, METAL)
end)

item('Tagine', 2, 2, 2.6, function()
	add(Vector3.new(1.8, 0.2, 1.8), Vector3.new(0, 1.2, 0), wood, WOOD)
	legs(1.8, 1.8, 1.1, wood, 0.2)
	disc(1.6, 0.25, 1.42, clay, CERAMIC)

	for index, size in {1.2, 0.9, 0.6, 0.35} do
		disc(size, 0.3, 1.6 + index * 0.25, Color3.fromRGB(190, 70, 40), CERAMIC)
	end

	ball(0.3, Vector3.new(0, 2.7, 0), Color3.fromRGB(190, 70, 40), CERAMIC)
end)

print('Style furniture built!', #folder:GetChildren())
