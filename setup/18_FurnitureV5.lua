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


local STORY = 10
local Y90 = CFrame.Angles(0, math.rad(90), 0)
local black = Color3.new(0, 0, 0)
local whiteC = Color3.new(1, 1, 1)

local function shade(Color: Color3, Amount: number): Color3
	return if Amount > 0 then Color:Lerp(whiteC, Amount) else Color:Lerp(black, -Amount)
end

local function cushion(Size: Vector3, Position: Vector3, Color: Color3)
	return add(Size, Position, Color, FABRIC)
end

local F = {}

F.sofa = function(W: number, D: number, H: number, C: Color3, K: number)
	local base = if K == 5 then 0.5 else 1.2
	local dark2 = shade(C, -0.18)

	add(Vector3.new(W, base, D), Vector3.new(0, base / 2 + (if K == 5 then 0 else 0.3), 0), C, FABRIC)
	add(Vector3.new(W, if K == 4 then 1.2 else 2.2, 0.8), Vector3.new(0, base + (if K == 4 then 0.9 else 1.4), D / 2 - 0.4), dark2, FABRIC)

	local seats = math.max(1, math.floor(W / 2.5))
	local inner = if K == 4 or K == 5 then W - 0.2 else W - 1.6

	for index = 1, seats do
		local size = inner / seats
		cushion(Vector3.new(size - 0.1, 0.45, D - 1.1), Vector3.new(-inner / 2 + size * (index - 0.5), base + 0.55, -0.35), shade(C, 0.15))
	end

	if K <= 3 then
		for _, x in {-1, 1} do
			if K == 1 then
				rod(D, 1.1, Vector3.new(x * (W / 2 - 0.45), base + 0.9, 0), dark2, FABRIC, Y90)
			else
				add(Vector3.new(0.7, 1.8, D), Vector3.new(x * (W / 2 - 0.35), base + 0.6, 0), dark2, FABRIC)
			end

			for _, z in {-1, 1} do
				add(Vector3.new(0.3, 0.3, 0.3), Vector3.new(x * (W / 2 - 0.4), 0.15, z * (D / 2 - 0.4)), darkWood, WOOD)
			end
		end
	end

	if K == 3 then
		for index = 1, math.floor(W) - 1 do
			ball(0.2, Vector3.new(-W / 2 + index, base + 1.9, D / 2 - 0.82), gold, METAL)
		end
	end

	if K == 5 then
		for index = -1, 1, 2 do
			cushion(Vector3.new(1.1, 1.1, 0.4), Vector3.new(index * W / 4, base + 1.2, D / 2 - 1), gold)
		end
	end
end

F.chair = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		add(Vector3.new(W - 0.4, 1, D - 0.4), Vector3.new(0, 1.2, 0), C, FABRIC)
		add(Vector3.new(W - 0.4, 3, 0.6), Vector3.new(0, 2.6, D / 2 - 0.5), shade(C, -0.15), FABRIC)
		for _, x in {-1, 1} do
			add(Vector3.new(0.5, 1.4, D - 0.6), Vector3.new(x * (W / 2 - 0.45), 2, 0), shade(C, -0.15), FABRIC)
			add(Vector3.new(0.6, 1.6, 0.5), Vector3.new(x * (W / 2 - 0.5), 3.4, D / 2 - 0.6), shade(C, -0.15), FABRIC)
		end
		legs(W - 0.6, D - 0.6, 0.7, darkWood, 0.25)
	elseif K == 2 then
		cyl(1.6, 0.3, Vector3.new(0, 0.15, 0), steel, METAL)
		add(Vector3.new(0.25, 5.4, 0.25), Vector3.new(0, 2.7, D / 2 - 0.3), steel, METAL)
		add(Vector3.new(0.25, 0.25, D / 2), Vector3.new(0, 5.3, D / 4 - 0.2), steel, METAL)
		blob(Vector3.new(W - 0.6, 2.8, D - 0.6), Vector3.new(0, 2.8, -0.2), C, PLASTIC)
		cushion(Vector3.new(W - 1.4, 0.4, D - 1.4), Vector3.new(0, 2.2, -0.3), shade(C, 0.3))
	elseif K == 3 then
		blob(Vector3.new(W, H * 0.7, D), Vector3.new(0, H * 0.35, 0), C, FABRIC)
		blob(Vector3.new(W * 0.8, H * 0.6, D * 0.5), Vector3.new(0, H * 0.6, D * 0.25), shade(C, -0.1), FABRIC)
	elseif K == 4 then
		add(Vector3.new(W - 0.4, 0.25, D - 0.4), Vector3.new(0, 1.6, 0), C, WOOD)
		add(Vector3.new(W - 0.4, 1.8, 0.2), Vector3.new(0, 2.6, D / 2 - 0.3), C, WOOD)
		legs(W - 0.5, D - 0.5, 1.5, shade(C, -0.2), 0.2)
	elseif K == 5 then
		cyl(1.3, 0.3, Vector3.new(0, H - 0.4, 0), C, FABRIC)
		cyl(0.25, H - 0.6, Vector3.new(0, (H - 0.6) / 2, 0), steel, METAL)
		cyl(1, 0.15, Vector3.new(0, 0.08, 0), steel, METAL)
		cyl(1, 0.08, Vector3.new(0, 1.2, 0), steel, METAL)
	else
		cyl(1.4, 0.2, Vector3.new(0, 0.2, 0), dark, METAL)
		cyl(0.25, 1.2, Vector3.new(0, 0.9, 0), steel, METAL)
		add(Vector3.new(W - 0.4, 0.5, D - 0.5), Vector3.new(0, 1.7, 0), dark, FABRIC)
		add(Vector3.new(W - 0.6, 3, 0.4), Vector3.new(0, 3.3, D / 2 - 0.4), dark, FABRIC)
		add(Vector3.new(0.3, 2.8, 0.42), Vector3.new(0, 3.3, D / 2 - 0.41), C, FABRIC)
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 2.6, 0.45), Vector3.new(x * (W / 2 - 0.5), 3.2, D / 2 - 0.42), C, FABRIC)
		end
	end
end

F.tbl = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		add(Vector3.new(W, 0.3, D), Vector3.new(0, H - 0.15, 0), C, WOOD)
		legs(W, D, H - 0.3, shade(C, -0.2), 0.35)
	elseif K == 2 then
		cyl(math.min(W, D) - 0.2, 0.3, Vector3.new(0, H - 0.15, 0), C, WOOD)
		cyl(0.5, H - 0.4, Vector3.new(0, H / 2, 0), shade(C, -0.2), WOOD)
		cyl(1.6, 0.2, Vector3.new(0, 0.1, 0), shade(C, -0.2), WOOD)
	elseif K == 3 then
		local top = add(Vector3.new(W, 0.2, D), Vector3.new(0, H - 0.1, 0), glassBlue, GLASS)
		top.Transparency = 0.35
		legs(W - 0.2, D - 0.2, H - 0.2, C, 0.15, METAL)
	elseif K == 4 then
		add(Vector3.new(W, H, D), Vector3.new(0, H / 2, 0), C, MARBLE)
		add(Vector3.new(W + 0.1, 0.15, D + 0.1), Vector3.new(0, H - 0.07, 0), gold, METAL)
	elseif K == 5 then
		add(Vector3.new(W, 0.3, D - 2.4), Vector3.new(0, 2.6, 0), C, WOOD)
		for _, z in {-1, 1} do
			add(Vector3.new(W, 0.25, 0.9), Vector3.new(0, 1.5, z * (D / 2 - 0.45)), C, WOOD)
		end
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 2.5, D - 0.4), Vector3.new(x * (W / 2 - 0.5), 1.25, 0), shade(C, -0.2), WOOD, Enum.PartType.Block, CFrame.Angles(0, 0, 0))
		end
	elseif K == 6 then
		add(Vector3.new(W, 0.3, D), Vector3.new(0, H - 0.15, 0), C, WOOD)
		add(Vector3.new(1.6, H - 0.3, D - 0.2), Vector3.new(W / 2 - 0.8, (H - 0.3) / 2, 0), shade(C, -0.15), WOOD)
		add(Vector3.new(0.3, H - 0.3, D - 0.2), Vector3.new(-W / 2 + 0.15, (H - 0.3) / 2, 0), shade(C, -0.15), WOOD)
		for row = 0, 2 do
			knob(Vector3.new(W / 2 - 0.8, 0.5 + row * 0.8, -D / 2 - 0.05))
		end
	elseif K == 7 then
		add(Vector3.new(W, 0.25, D), Vector3.new(0, 3.6, 0), C, WOOD)
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 3.5, 0.3), Vector3.new(x * (W / 2 - 0.4), 1.75, 0), dark, METAL)
			add(Vector3.new(0.3, 0.2, D - 0.2), Vector3.new(x * (W / 2 - 0.4), 0.1, 0), dark, METAL)
		end
		add(Vector3.new(2.2, 1.3, 0.15), Vector3.new(0, 4.6, D / 2 - 0.4), dark, PLASTIC)
		add(Vector3.new(2, 1.1, 0.05), Vector3.new(0, 4.6, D / 2 - 0.5), teal, NEON)
	else
		add(Vector3.new(W, H - 0.3, D), Vector3.new(0, (H - 0.3) / 2, 0), C, WOOD)
		add(Vector3.new(W + 0.3, 0.3, D + 0.3), Vector3.new(0, H - 0.15, 0), white, MARBLE)
		for x = -W / 2 + 1, W / 2 - 1, 2 do
			add(Vector3.new(1.8, H - 0.8, 0.1), Vector3.new(x, (H - 0.3) / 2, -D / 2 - 0.02), shade(C, 0.15), WOOD)
			knob(Vector3.new(x + 0.6, H - 0.9, -D / 2 - 0.12))
		end
	end
end

F.bed = function(W: number, D: number, H: number, C: Color3, S: Color3, K: number)
	local low = if K == 8 then 0.4 else 1
	local function frame()
		add(Vector3.new(W, low, D), Vector3.new(0, low / 2, 0), C, WOOD)
		add(Vector3.new(W - 0.3, 0.8, D - 0.3), Vector3.new(0, low + 0.4, 0), white, FABRIC)
		add(Vector3.new(W - 0.2, 0.3, D * 0.62), Vector3.new(0, low + 0.9, -D * 0.17), S, FABRIC)
		for x = -1, 1, 2 do
			if W >= 6 or x == 1 then
				cushion(Vector3.new(math.min(2.6, W - 1), 0.6, 1.2), Vector3.new(if W >= 6 then x * W / 4 else 0, low + 1.1, D / 2 - 1.1), white)
			end
		end
	end

	if K == 5 then
		for _, y in {0, 4.2} do
			add(Vector3.new(W, 0.6, D), Vector3.new(0, y + 0.8, 0), C, WOOD)
			add(Vector3.new(W - 0.3, 0.6, D - 0.3), Vector3.new(0, y + 1.4, 0), S, FABRIC)
		end
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.35, 7, 0.35), Vector3.new(x * (W / 2 - 0.2), 3.5, z * (D / 2 - 0.2)), C, WOOD)
			end
		end
		for step = 1, 4 do
			add(Vector3.new(0.12, 0.12, 1), Vector3.new(-W / 2 - 0.1, step * 1.3, -D / 2 + 1), yellow, METAL)
		end
		return
	end

	if K == 7 then
		add(Vector3.new(W, 0.4, D), Vector3.new(0, 1.2, 0), white, FABRIC)
		add(Vector3.new(W, 0.3, D), Vector3.new(0, 0.8, 0), C, WOOD)
		for x = -W / 2 + 0.2, W / 2 - 0.2, 0.6 do
			for _, z in {-1, 1} do
				add(Vector3.new(0.15, 2.6, 0.15), Vector3.new(x, 1.3, z * (D / 2 - 0.1)), C, WOOD)
			end
		end
		for z = -D / 2 + 0.2, D / 2 - 0.2, 0.6 do
			for _, x in {-1, 1} do
				add(Vector3.new(0.15, 2.6, 0.15), Vector3.new(x * (W / 2 - 0.1), 1.3, z), C, WOOD)
			end
		end
		ball(0.6, Vector3.new(0.4, 1.7, 0), S, FABRIC)
		return
	end

	if K == 4 then
		for index = 1, 7 do
			blob(Vector3.new(W * 0.5, 1.4, D * 0.45), Vector3.new(math.sin(index * 2.1) * W * 0.25, 0.9 + (index % 2) * 0.3, math.cos(index * 1.7) * D * 0.28), white, FABRIC)
		end
		add(Vector3.new(W - 1, 0.4, D - 1.5), Vector3.new(0, 1.6, -0.2), S, FABRIC)
		blob(Vector3.new(W, 3, 1.2), Vector3.new(0, 2.6, D / 2 - 0.6), white, FABRIC)
		glow(ball(0.6, Vector3.new(W / 2 - 0.6, 3.6, D / 2 - 0.6), yellow, NEON), warm, 8)
		return
	end

	frame()
	add(Vector3.new(W, 2.8, 0.4), Vector3.new(0, low + 1.4, D / 2 - 0.2), shade(C, -0.1), WOOD)

	if K == 2 or K == 3 then
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.3, 7, 0.3), Vector3.new(x * (W / 2 - 0.15), 3.5, z * (D / 2 - 0.15)), if K == 3 then white else C, WOOD)
			end
			local curtain = add(Vector3.new(0.1, 5.6, D * 0.3), Vector3.new(x * (W / 2 - 0.15), 4.2, D / 2 - D * 0.15), if K == 3 then pink else S, FABRIC)
			curtain.Transparency = 0.3
		end
		add(Vector3.new(W, 0.3, D), Vector3.new(0, 7.1, 0), if K == 3 then pink else S, FABRIC)
		if K == 3 then
			for index = 0, 4 do
				ball(0.35, Vector3.new(-1 + index * 0.5, 7.5, D / 2 - 0.2), gold, METAL)
			end
		end
	elseif K == 6 then
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.4, 6, 0.4), Vector3.new(x * (W / 2 - 0.2), 3, z * (D / 2 - 0.2)), darkWood, WOOD)
			end
		end
		wedge(Vector3.new(W + 0.6, 2, D / 2 + 0.3), Vector3.new(0, 7, -D / 4), green, GRASS)
		wedge(Vector3.new(W + 0.6, 2, D / 2 + 0.3), Vector3.new(0, 7, D / 4), green, GRASS, CFrame.Angles(0, math.rad(180), 0))
		glow(ball(0.5, Vector3.new(0, 5.6, 0), yellow, NEON), warm, 10)
	end
end

F.box = function(W: number, D: number, H: number, C: Color3, K: number)
	add(Vector3.new(W, H, D), Vector3.new(0, H / 2, 0), C, if K == 6 or K == 7 then METAL else WOOD)
	local front = -D / 2 - 0.03

	if K == 1 then
		local rows = math.max(2, math.floor(H / 1.1))
		for row = 1, rows do
			local y = (row - 0.5) * H / rows
			add(Vector3.new(W - 0.3, H / rows - 0.15, 0.08), Vector3.new(0, y, front), shade(C, 0.12), WOOD)
			knob(Vector3.new(0, y, front - 0.1))
		end
	elseif K == 2 then
		for _, x in {-1, 1} do
			add(Vector3.new(W / 2 - 0.15, H - 0.3, 0.08), Vector3.new(x * W / 4, H / 2, front), shade(C, 0.12), WOOD)
			knob(Vector3.new(x * 0.25, H / 2, front - 0.1))
		end
		add(Vector3.new(W + 0.2, 0.3, D + 0.2), Vector3.new(0, H + 0.15, 0), shade(C, -0.15), WOOD)
	elseif K == 3 or K == 4 then
		local back = add(Vector3.new(W - 0.3, H - 0.3, D - 0.3), Vector3.new(0, H / 2, -0.15), shade(C, -0.25), WOOD)
		back.CFrame = CFrame.new(0, H / 2, -0.2)
		local rows = math.max(2, math.floor(H / 1.8))
		for row = 1, rows - 1 do
			add(Vector3.new(W - 0.2, 0.15, D - 0.1), Vector3.new(0, row * H / rows, -0.05), C, WOOD)
			for slot = 0, math.floor(W / 0.7) - 2 do
				local x = -W / 2 + 0.6 + slot * 0.7
				if K == 3 then
					add(Vector3.new(0.45, 1.1, D - 0.6), Vector3.new(x, row * H / rows + 0.62, -0.1), rainbow[(row + slot) % #rainbow + 1], PLASTIC)
				elseif slot % 2 == 0 then
					ball(0.5, Vector3.new(x, row * H / rows + 0.35, -0.1), rainbow[(row + slot) % #rainbow + 1], GLASS)
				end
			end
		end
		if K == 4 then
			local glass = add(Vector3.new(W - 0.1, H - 0.1, 0.05), Vector3.new(0, H / 2, front), glassBlue, GLASS)
			glass.Transparency = 0.6
		end
	elseif K == 5 then
		add(Vector3.new(W + 0.2, 0.3, D + 0.2), Vector3.new(0, H + 0.15, 0), white, MARBLE)
		for x = -W / 2 + 1, W / 2 - 1, 2 do
			add(Vector3.new(1.8, H - 0.5, 0.08), Vector3.new(x, H / 2, front), shade(C, 0.12), WOOD)
			knob(Vector3.new(x + 0.6, H - 0.6, front - 0.1))
		end
	elseif K == 6 then
		cyl(math.min(W, H) * 0.6, 0.15, Vector3.new(0, H * 0.45, front), steel, METAL).CFrame = CFrame.new(0, H * 0.45, front) * Y90
		cyl(math.min(W, H) * 0.45, 0.18, Vector3.new(0, H * 0.45, front - 0.02), Color3.fromRGB(60, 80, 110), GLASS).CFrame = CFrame.new(0, H * 0.45, front - 0.02) * Y90
		add(Vector3.new(W, 0.5, 0.08), Vector3.new(0, H - 0.3, front), grey, PLASTIC)
		glow(ball(0.2, Vector3.new(W / 2 - 0.4, H - 0.3, front - 0.05), green, NEON), green, 3)
	elseif K == 7 then
		add(Vector3.new(0.05, H - 0.2, 0.1), Vector3.new(0, H / 2, front), dark, PLASTIC)
		for _, x in {-0.3, 0.3} do
			add(Vector3.new(0.15, H * 0.35, 0.2), Vector3.new(x, H * 0.55, front - 0.1), steel, METAL)
		end
	elseif K == 8 then
		local count = math.max(2, math.floor(W / 1.2))
		for index = 1, count do
			local x = -W / 2 + (index - 0.5) * W / count
			add(Vector3.new(W / count - 0.1, H - 0.2, 0.08), Vector3.new(x, H / 2, front), shade(C, 0.1), METAL)
			for vent = 0, 2 do
				add(Vector3.new(W / count - 0.5, 0.06, 0.05), Vector3.new(x, H - 0.6 - vent * 0.2, front - 0.06), shade(C, -0.3), METAL)
			end
			glow(ball(0.15, Vector3.new(x, H * 0.4, front - 0.06), if index % 2 == 0 then green else teal, NEON), teal, 2)
		end
	end
end

F.lamp = function(W: number, D: number, H: number, C: Color3, K: number)
	local light = warm
	local bulb: BasePart

	if K == 1 then
		cyl(1.2, 0.25, Vector3.new(0, 0.12, 0), dark, METAL)
		cyl(0.2, H - 1.4, Vector3.new(0, (H - 1.4) / 2, 0), dark, METAL)
		bulb = cyl(1.6, 1.2, Vector3.new(0, H - 0.8, 0), C, FABRIC)
	elseif K == 2 then
		for index = -1, 1 do
			local length = 2 + math.abs(index) * 0.8
			rod(length, 0.08, Vector3.new(index * 0.9, STORY - length / 2, 0), dark, METAL, CFrame.Angles(0, 0, math.rad(90)))
			local shadePart = blob(Vector3.new(0.9, 0.8, 0.9), Vector3.new(index * 0.9, STORY - length - 0.3, 0), C, GLASS)
			if index == 0 then
				bulb = shadePart
			end
		end
	elseif K == 3 then
		cyl(1, 0.3, Vector3.new(0, 0.15, 0), gold, METAL)
		bulb = add(Vector3.new(1.3, H * 0.45, 1.3), Vector3.new(0, 0.3 + H * 0.225, 0), C, NEON)
		bulb.Transparency = 0.15
		for _, x in {-1, 1} do
			add(Vector3.new(0.1, H * 0.45, 1.4), Vector3.new(x * 0.66, 0.3 + H * 0.225, 0), gold, METAL)
			add(Vector3.new(1.4, H * 0.45, 0.1), Vector3.new(0, 0.3 + H * 0.225, x * 0.66), gold, METAL)
		end
		wedge(Vector3.new(1.4, H * 0.3, 0.7), Vector3.new(0, 0.3 + H * 0.6, -0.35), gold, METAL)
		wedge(Vector3.new(1.4, H * 0.3, 0.7), Vector3.new(0, 0.3 + H * 0.6, 0.35), gold, METAL, CFrame.Angles(0, math.rad(180), 0))
		ball(0.35, Vector3.new(0, 0.3 + H * 0.78, 0), gold, METAL)
		light = C
	elseif K == 4 then
		cyl(0.9, 0.6, Vector3.new(0, 0.3, 0), dark, METAL)
		bulb = cyl(0.7, 1.6, Vector3.new(0, 1.4, 0), C, NEON)
		bulb.Transparency = 0.3
		for index = 1, 3 do
			ball(0.35, Vector3.new(0, 0.9 + index * 0.4, 0), shade(C, 0.4), NEON)
		end
		cyl(0.9, 0.4, Vector3.new(0, 2.4, 0), dark, METAL)
		light = C
	elseif K == 5 then
		for index = 0, 10 do
			local angle = math.rad(-100 + index * 20)
			add(Vector3.new(0.5, 0.6, 0.4), Vector3.new(math.cos(angle) * 1.2, H / 2 + math.sin(angle) * 1.2, 0), C, NEON, Enum.PartType.Block, CFrame.Angles(0, 0, angle))
		end
		bulb = ball(0.4, Vector3.new(0.6, H / 2 + 0.4, 0), yellow, NEON)
		add(Vector3.new(0.2, H / 2 - 1, 0.2), Vector3.new(-0.6, (H / 2 - 1) / 2, 0), gold, METAL)
		light = C
	elseif K == 6 then
		cyl(0.25, H - 1, Vector3.new(0, (H - 1) / 2, 0), wood, WOOD)
		bulb = cyl(0.6, 0.8, Vector3.new(0, H - 0.6, 0), darkWood, WOOD)
		local fire = Instance.new('Fire')
		fire.Size = 2
		fire.Heat = 3
		fire.Parent = bulb
		light = orange
	elseif K == 7 then
		rod(2.5, 0.06, Vector3.new(0, STORY - 1.25, 0), dark, METAL, CFrame.Angles(0, 0, math.rad(90)))
		bulb = ball(2, Vector3.new(0, STORY - 3.3, 0), C, FABRIC)
	elseif K == 8 then
		add(Vector3.new(0.5, 0.3, 0.5), Vector3.new(0, 0.15, 0), dark, METAL)
		bulb = add(Vector3.new(0.3, H - 0.4, 0.3), Vector3.new(0, H / 2, 0), C, NEON)
		light = C
	elseif K == 9 then
		cyl(0.8, 0.3, Vector3.new(0, 0.15, 0), darkWood, WOOD)
		bulb = ball(math.min(W, H) - 0.4, Vector3.new(0, 0.3 + (math.min(W, H) - 0.4) / 2, 0), C, NEON)
		light = C
	else
		for column = 0, 7 do
			local x = -W / 2 + 0.3 + column * (W - 0.6) / 7
			for row = 0, 5 do
				local part = ball(0.22, Vector3.new(x, H - 0.4 - row * 0.7 - (column % 2) * 0.35, 0), if K == 11 then rainbow[(column + row) % #rainbow + 1] else C, NEON)
				if column == 3 and row == 2 then
					bulb = part
				end
			end
		end
		add(Vector3.new(W, 0.15, 0.15), Vector3.new(0, H - 0.1, 0), dark, METAL)
		light = C
	end

	glow(bulb, light, math.max(12, H * 2.2))
end

F.plant = function(W: number, D: number, H: number, Pot: Color3, Leaf: Color3, K: number)
	local potH = if K == 4 or K == 7 then 0 else math.min(1.4, H * 0.3)

	if potH > 0 then
		cyl(math.min(W, D) * 0.7, potH, Vector3.new(0, potH / 2, 0), Pot, PLASTIC)
		cyl(math.min(W, D) * 0.6, 0.1, Vector3.new(0, potH - 0.02, 0), Color3.fromRGB(110, 75, 50), GRASS)
	end

	if K == 1 then
		ball(math.min(W, H) * 0.85, Vector3.new(0, potH + math.min(W, H) * 0.4, 0), Leaf, GRASS)
	elseif K == 2 then
		cyl(0.9, H - potH - 0.3, Vector3.new(0, potH + (H - potH) / 2, 0), Leaf, GRASS)
		for _, x in {-1, 1} do
			cyl(0.5, 1, Vector3.new(x * 0.55, potH + (H - potH) * 0.55, 0), Leaf, GRASS)
			rod(0.6, 0.5, Vector3.new(x * 0.4, potH + (H - potH) * 0.42, 0), Leaf, GRASS)
		end
		ball(0.35, Vector3.new(0, H - 0.2, 0), pink, PLASTIC)
	elseif K == 3 then
		for index = 1, 7 do
			local angle = index * 0.9
			cyl(0.1, 1.2, Vector3.new(math.cos(angle) * 0.4, potH + 0.6, math.sin(angle) * 0.4), green, GRASS)
			ball(0.55, Vector3.new(math.cos(angle) * 0.4, potH + 1.25, math.sin(angle) * 0.4), if index % 2 == 0 then Leaf else yellow, PLASTIC)
		end
	elseif K == 4 then
		cyl(0.8, H * 0.5, Vector3.new(0, H * 0.25, 0), darkWood, WOOD)
		for index = 1, 5 do
			blob(Vector3.new(W * 0.6, H * 0.35, D * 0.6), Vector3.new(math.cos(index * 1.3) * W * 0.2, H * 0.6 + (index % 2) * H * 0.12, math.sin(index * 1.3) * D * 0.2), shade(Leaf, (index % 3) * 0.08), GRASS)
		end
	elseif K == 5 then
		for index = 1, 6 do
			local x, z = math.cos(index) * 0.4, math.sin(index) * 0.4
			local tall = H - potH - (index % 3) * 0.8
			cyl(0.2, tall, Vector3.new(x, potH + tall / 2, z), Leaf, WOOD)
			blob(Vector3.new(0.8, 0.15, 0.3), Vector3.new(x + 0.3, potH + tall - 0.3, z), green, GRASS)
		end
	elseif K == 6 then
		for index = 1, 7 do
			local angle = index * 0.9
			blob(Vector3.new(1.8, 0.15, 1.2), Vector3.new(math.cos(angle) * 0.8, potH + 0.8 + (index % 3) * 0.5, math.sin(angle) * 0.8), Leaf, GRASS, CFrame.Angles(0, -angle, math.rad(25)))
		end
	elseif K == 7 then
		add(Vector3.new(W, 0.5, D), Vector3.new(0, 0.25, 0), Pot, WOOD)
		add(Vector3.new(W - 0.3, 0.52, D - 0.3), Vector3.new(0, 0.26, 0), Color3.fromRGB(110, 75, 50), GRASS)
		for x = -W / 2 + 0.5, W / 2 - 0.5, 0.7 do
			for z = -D / 2 + 0.5, D / 2 - 0.5, 0.7 do
				cyl(0.08, 0.7, Vector3.new(x, 0.85, z), green, GRASS)
				ball(0.4, Vector3.new(x, 1.25, z), Leaf, PLASTIC)
			end
		end
	else
		for index = 0, 3 do
			ball(math.min(W, D) * (0.8 - index * 0.15), Vector3.new(0, potH + 0.5 + index * (H - potH) / 4.2, 0), Leaf, GRASS)
		end
	end
end

F.rug = function(W: number, D: number, H: number, A: Color3, B: Color3, K: number)
	local carpet = Enum.Material.Carpet

	if K == 2 then
		cyl(math.min(W, D), 0.1, Vector3.new(0, 0.05, 0), A, carpet)
		cyl(math.min(W, D) * 0.7, 0.11, Vector3.new(0, 0.055, 0), B, carpet)
		cyl(math.min(W, D) * 0.35, 0.12, Vector3.new(0, 0.06, 0), A, carpet)
	elseif K == 3 then
		local count = math.floor(W / 0.8)
		for index = 1, count do
			add(Vector3.new(W / count, 0.1, D), Vector3.new(-W / 2 + (index - 0.5) * W / count, 0.05, 0), if index % 2 == 0 then A else B, carpet)
		end
	elseif K == 4 then
		for x = 0, math.floor(W) - 1 do
			for z = 0, math.floor(D) - 1 do
				add(Vector3.new(1, 0.1, 1), Vector3.new(-W / 2 + x + 0.5, 0.05, -D / 2 + z + 0.5), if (x + z) % 2 == 0 then A else B, carpet)
			end
		end
	else
		add(Vector3.new(W, 0.1, D), Vector3.new(0, 0.05, 0), A, carpet)
		add(Vector3.new(W - 0.8, 0.11, D - 0.8), Vector3.new(0, 0.055, 0), B, carpet)
		add(Vector3.new(W - 2, 0.12, D - 2), Vector3.new(0, 0.06, 0), A, carpet)
	end
end

F.deco = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 or K == 12 then
		add(Vector3.new(W - 0.4, H - 1.8, 0.2), Vector3.new(0, H / 2 + 0.6, 0.3), gold, WOOD)
		add(Vector3.new(W - 0.8, H - 2.2, 0.05), Vector3.new(0, H / 2 + 0.6, 0.18), if K == 12 then cream else C, FABRIC)
		if K == 12 then
			for index = 0, 5 do
				add(Vector3.new(0.5, 0.12, 0.04), Vector3.new(-1 + index * 0.4, H / 2 + 0.6 + math.sin(index) * 0.4, 0.14), dark, PLASTIC, Enum.PartType.Block, CFrame.Angles(0, 0, index * 0.6))
			end
		else
			blob(Vector3.new(W * 0.3, H * 0.15, 0.05), Vector3.new(-0.4, H / 2 + 0.3, 0.14), shade(C, 0.4), FABRIC)
			ball(0.6, Vector3.new(W * 0.2, H / 2 + 1, 0.14), yellow, FABRIC)
		end
		add(Vector3.new(0.3, 1.2, 0.3), Vector3.new(0, 0.6, 0.35), darkWood, WOOD)
	elseif K == 2 then
		add(Vector3.new(0.3, H - 1.6, 0.3), Vector3.new(0, (H - 1.6) / 2, 0.3), darkWood, WOOD)
		cyl(1.6, 0.2, Vector3.new(0, H - 1, 0.3), C, PLASTIC).CFrame = CFrame.new(0, H - 1, 0.2) * Y90
		cyl(1.3, 0.22, Vector3.new(0, H - 1, 0.18), white, PLASTIC).CFrame = CFrame.new(0, H - 1, 0.18) * Y90
		add(Vector3.new(0.06, 0.5, 0.05), Vector3.new(0, H - 0.8, 0.05), dark, PLASTIC)
		add(Vector3.new(0.4, 0.06, 0.05), Vector3.new(0.15, H - 1, 0.05), dark, PLASTIC)
	elseif K == 3 then
		blob(Vector3.new(W * 0.7, H * 0.6, D * 0.7), Vector3.new(0, H * 0.3, 0), C, PLASTIC)
		cyl(W * 0.35, H * 0.35, Vector3.new(0, H * 0.75, 0), C, PLASTIC)
		cyl(W * 0.45, 0.15, Vector3.new(0, H * 0.92, 0), gold, METAL)
	elseif K == 4 then
		add(Vector3.new(W * 0.7, H * 0.45, D * 0.7), Vector3.new(0, H * 0.225, 0), white, MARBLE)
		blob(Vector3.new(W * 0.6, H * 0.25, D * 0.4), Vector3.new(0, H * 0.55, 0), C, MARBLE)
		ball(W * 0.4, Vector3.new(0, H * 0.8, 0), C, MARBLE)
	elseif K == 5 then
		add(Vector3.new(W - 0.4, H - 0.4, 0.2), Vector3.new(0, H / 2, 0), C, WOOD)
		add(Vector3.new(W - 0.8, H - 0.8, 0.05), Vector3.new(0, H / 2, -0.12), Color3.fromRGB(210, 230, 240), GLASS).Reflectance = 0.5
		add(Vector3.new(0.2, 1.4, 1), Vector3.new(0, 0.7, 0.5), C, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(20), 0, 0))
	elseif K == 6 then
		for index = 0, 5 do
			add(Vector3.new(1.4 - (index % 2) * 0.2, 0.3, 1), Vector3.new((index % 3) * 0.05, 0.15 + index * 0.3, 0), rainbow[index + 1], PLASTIC, Enum.PartType.Block, CFrame.Angles(0, index * 0.3, 0))
		end
	elseif K == 7 then
		for index = 1, 6 do
			local angle = index * 1.05
			local top = Vector3.new(math.cos(angle) * 0.7, H - 1 + (index % 2) * 0.5, math.sin(angle) * 0.7)
			blob(Vector3.new(1, 1.2, 1), top, rainbow[index], PLASTIC)
			add(Vector3.new(0.04, top.Y - 0.5, 0.04), Vector3.new(top.X / 2, (top.Y - 0.5) / 2, top.Z / 2), white, FABRIC)
		end
		add(Vector3.new(0.5, 0.3, 0.5), Vector3.new(0, 0.15, 0), C, PLASTIC)
	elseif K == 8 then
		for index, size in {1.4, 1, 0.7} do
			local y = ({0.7, 1.9, 2.75})[index]
			add(Vector3.new(size, size, size), Vector3.new((index - 2) * 0.2, y - (1.4 - size) * 0.2 - 0.0, 0), rainbow[index * 2 - 1], PLASTIC)
			add(Vector3.new(size + 0.02, size + 0.02, 0.15), Vector3.new((index - 2) * 0.2, y, 0), C, FABRIC)
		end
	elseif K == 9 then
		for index = 1, 5 do
			local tall = 0.6 + (index % 3) * 0.5
			local x, z = math.cos(index * 1.3) * 0.5, math.sin(index * 1.3) * 0.5
			cyl(0.4, tall, Vector3.new(x, tall / 2, z), cream, PLASTIC)
			ball(0.2, Vector3.new(x, tall + 0.1, z), orange, NEON)
		end
		glow(add(Vector3.new(0.1, 0.1, 0.1), Vector3.new(0, 1.2, 0), orange, NEON), orange, 8)
	elseif K == 10 then
		add(Vector3.new(0.3, H, 0.3), Vector3.new(0, H / 2, 0.3), darkWood, WOOD)
		add(Vector3.new(W - 0.2, 1.6, 0.2), Vector3.new(0, H - 1, 0.1), C, WOOD)
		add(Vector3.new(W - 0.6, 1.2, 0.05), Vector3.new(0, H - 1, -0.02), white, PLASTIC)
	else
		add(Vector3.new(1.4, 0.6, 1.4), Vector3.new(0, 0.3, 0), dark, MARBLE)
		cyl(0.4, 1, Vector3.new(0, 1.1, 0), C, METAL)
		blob(Vector3.new(1.4, 1.3, 1.4), Vector3.new(0, 2.1, 0), C, METAL)
		for _, x in {-1, 1} do
			rod(0.6, 0.15, Vector3.new(x * 0.8, 2.2, 0), C, METAL, CFrame.Angles(0, 0, math.rad(90)))
		end
		ball(0.6, Vector3.new(0, 3, 0), C, NEON)
	end
end

F.toy = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		blob(Vector3.new(W * 0.7, H * 0.45, D * 0.6), Vector3.new(0, H * 0.25, 0), C, FABRIC)
		ball(W * 0.55, Vector3.new(0, H * 0.65, 0), C, FABRIC)
		for _, x in {-1, 1} do
			ball(W * 0.2, Vector3.new(x * W * 0.2, H * 0.88, 0), C, FABRIC)
			ball(W * 0.22, Vector3.new(x * W * 0.32, H * 0.3, -D * 0.15), C, FABRIC)
			ball(0.2, Vector3.new(x * 0.25, H * 0.7, -W * 0.27), dark, PLASTIC)
		end
		ball(W * 0.18, Vector3.new(0, H * 0.6, -W * 0.27), shade(C, 0.4), FABRIC)
	elseif K == 2 then
		for index = 0, math.floor(H / 0.8) - 1 do
			add(Vector3.new(0.8, 0.8, 0.8), Vector3.new(math.sin(index) * 0.3, 0.4 + index * 0.8, math.cos(index) * 0.2), rainbow[index % #rainbow + 1], WOOD, Enum.PartType.Block, CFrame.Angles(0, index * 0.4, 0))
		end
	elseif K == 3 then
		cyl(W * 0.55, H * 0.55, Vector3.new(0, H * 0.4, 0), C, PLASTIC)
		wedge(Vector3.new(W * 0.55, H * 0.25, W * 0.28), Vector3.new(0, H * 0.8, -W * 0.14), red, PLASTIC)
		wedge(Vector3.new(W * 0.55, H * 0.25, W * 0.28), Vector3.new(0, H * 0.8, W * 0.14), red, PLASTIC, CFrame.Angles(0, math.rad(180), 0))
		for _, x in {-1, 1} do
			wedge(Vector3.new(0.2, H * 0.3, 1), Vector3.new(x * W * 0.32, H * 0.15, 0), red, PLASTIC)
		end
		cyl(W * 0.25, 0.1, Vector3.new(0, H * 0.5, -W * 0.28), glassBlue, GLASS).CFrame = CFrame.new(0, H * 0.5, -W * 0.28) * Y90
	elseif K == 4 then
		wedge(Vector3.new(W, H, D / 2), Vector3.new(0, H / 2, -D / 4), C, FABRIC)
		wedge(Vector3.new(W, H, D / 2), Vector3.new(0, H / 2, D / 4), shade(C, -0.15), FABRIC, CFrame.Angles(0, math.rad(180), 0))
		add(Vector3.new(W, 0.1, D), Vector3.new(0, 0.05, 0), shade(C, 0.3), FABRIC)
	elseif K == 5 then
		add(Vector3.new(W - 1, H * 0.45, D - 1), Vector3.new(0, H * 0.225, 0), C, PLASTIC)
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				cyl(1, H * 0.7, Vector3.new(x * (W / 2 - 0.6), H * 0.35, z * (D / 2 - 0.6)), C, PLASTIC)
				wedge(Vector3.new(1, H * 0.3, 0.5), Vector3.new(x * (W / 2 - 0.6), H * 0.85, z * (D / 2 - 0.6)), pink, PLASTIC)
			end
		end
		add(Vector3.new(1, 1.4, 0.1), Vector3.new(0, 0.7, -D / 2 + 0.45), darkWood, WOOD)
	elseif K == 6 then
		add(Vector3.new(W * 0.6, H * 0.4, D * 0.5), Vector3.new(0, H * 0.45, 0), C, METAL)
		add(Vector3.new(W * 0.45, H * 0.25, D * 0.45), Vector3.new(0, H * 0.78, 0), C, METAL)
		for _, x in {-1, 1} do
			ball(0.3, Vector3.new(x * W * 0.1, H * 0.8, -D * 0.23), teal, NEON)
			add(Vector3.new(0.3, H * 0.3, 0.3), Vector3.new(x * W * 0.35, H * 0.45, 0), steel, METAL)
			add(Vector3.new(0.45, H * 0.25, 0.45), Vector3.new(x * W * 0.15, H * 0.12, 0), steel, METAL)
		end
		rod(0.6, 0.08, Vector3.new(0, H * 0.95, 0), steel, METAL, CFrame.Angles(0, 0, math.rad(90)))
		ball(0.25, Vector3.new(0, H, 0), red, NEON)
	else
		ball(math.min(W, D, H) - 0.2, Vector3.new(0, (math.min(W, D, H) - 0.2) / 2, 0), C, PLASTIC)
		ball(math.min(W, D, H) * 0.4, Vector3.new(0, (math.min(W, D, H) - 0.2) / 2, -(math.min(W, D, H) - 0.2) * 0.32), white, PLASTIC)
	end
end

F.play = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		add(Vector3.new(W, 0.25, D), Vector3.new(0, 2.6, 0), C, WOOD)
		add(Vector3.new(W, 0.05, 0.05), Vector3.new(0, 2.76, 0), white, PLASTIC)
		add(Vector3.new(W + 0.2, 0.5, 0.05), Vector3.new(0, 2.95, 0), white, FABRIC).Transparency = 0.4
		legs(W - 0.4, D - 0.4, 2.5, dark, 0.25, METAL)
		ball(0.2, Vector3.new(0.5, 2.85, -1), orange, PLASTIC)
	elseif K == 2 then
		add(Vector3.new(W, 0.2, D), Vector3.new(0, 0.1, 0), green, GRASS)
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 0.5, D), Vector3.new(x * (W / 2 - 0.15), 0.25, 0), C, WOOD)
		end
		cyl(0.6, 0.22, Vector3.new(0, 0.12, D / 2 - 1.2), dark, PLASTIC)
		add(Vector3.new(0.08, 2, 0.08), Vector3.new(0, 1, D / 2 - 1.2), white, METAL)
		wedge(Vector3.new(0.05, 0.6, 0.8), Vector3.new(0, 1.7, D / 2 - 0.8), red, FABRIC)
		ball(0.3, Vector3.new(0.3, 0.35, -D / 2 + 1), white, PLASTIC)
	elseif K == 3 then
		add(Vector3.new(0.8, 1.6, 0.8), Vector3.new(0, 0.8, 0), C, METAL)
		add(Vector3.new(1, 0.25, D), Vector3.new(0, 1.7, 0), shade(C, 0.2), WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(10), 0, 0))
		for _, z in {-1, 1} do
			add(Vector3.new(1, 0.3, 0.8), Vector3.new(0, 1.7 + z * -0.6, z * (D / 2 - 0.5)), red, PLASTIC)
		end
	elseif K == 4 then
		cyl(W - 0.4, 0.3, Vector3.new(0, 0.6, 0), C, METAL)
		cyl(0.5, 3, Vector3.new(0, 1.8, 0), steel, METAL)
		for index = 0, 5 do
			local angle = index / 6 * math.pi * 2
			add(Vector3.new(0.15, 1.6, 0.15), Vector3.new(math.cos(angle) * (W / 2 - 0.5), 1.55, math.sin(angle) * (W / 2 - 0.5)), rainbow[index + 1], METAL)
			rod(W / 2 - 0.5, 0.12, Vector3.new(math.cos(angle) * (W / 4 - 0.25), 2.35, math.sin(angle) * (W / 4 - 0.25)), steel, METAL, CFrame.Angles(0, -angle, 0))
		end
	elseif K == 5 then
		for x = -W / 2 + 0.3, W / 2 - 0.3, (W - 0.6) / 3 do
			for z = -D / 2 + 0.3, D / 2 - 0.3, (D - 0.6) / 3 do
				add(Vector3.new(0.2, H, 0.2), Vector3.new(x, H / 2, z), C, METAL)
			end
		end
		for y = 1.5, H, 1.5 do
			add(Vector3.new(W - 0.4, 0.15, 0.15), Vector3.new(0, y, -D / 2 + 0.3), yellow, METAL)
			add(Vector3.new(W - 0.4, 0.15, 0.15), Vector3.new(0, y, D / 2 - 0.3), yellow, METAL)
			add(Vector3.new(0.15, 0.15, D - 0.4), Vector3.new(-W / 2 + 0.3, y, 0), blue, METAL)
			add(Vector3.new(0.15, 0.15, D - 0.4), Vector3.new(W / 2 - 0.3, y, 0), blue, METAL)
		end
	elseif K == 6 then
		add(Vector3.new(W, 0.3, D), Vector3.new(0, 0.15, 0), lightWood, WOOD)
		for index = 0, 9 do
			local row = if index < 1 then 0 elseif index < 3 then 1 elseif index < 6 then 2 else 3
			local col = index - ({0, 1, 3, 6})[row + 1]
			cyl(0.3, 0.9, Vector3.new((col - row / 2) * 0.5, 0.75, D / 2 - 1 - row * 0.45), white, PLASTIC)
		end
		ball(0.8, Vector3.new(0, 0.7, -D / 2 + 1), C, PLASTIC)
	else
		add(Vector3.new(W, 0.4, D), Vector3.new(0, 0.2, 0), C, PLASTIC)
		add(Vector3.new(0.3, H, 0.3), Vector3.new(0, H / 2, D / 2 - 0.3), white, METAL)
		add(Vector3.new(2, 1.4, 0.15), Vector3.new(0, H - 0.6, D / 2 - 0.5), white, PLASTIC)
		cyl(1, 0.12, Vector3.new(0, H - 1.4, D / 2 - 1.1), orange, METAL)
		ball(0.7, Vector3.new(0.6, 0.8, 0), orange, PLASTIC)
	end
end

F.yard = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		add(Vector3.new(W, 0.25, D - 0.6), Vector3.new(0, 1.5, -0.2), C, WOOD)
		add(Vector3.new(W, 1.2, 0.2), Vector3.new(0, 2.4, D / 2 - 0.4), C, WOOD, Enum.PartType.Block, CFrame.Angles(math.rad(-10), 0, 0))
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 1.5, D - 0.6), Vector3.new(x * (W / 2 - 0.3), 0.75, -0.2), dark, METAL)
		end
	elseif K == 2 then
		for x = -W / 2 + 0.3, W / 2 - 0.3, 0.6 do
			add(Vector3.new(0.4, H - 0.4, 0.2), Vector3.new(x, (H - 0.4) / 2, 0), C, WOOD)
			wedge(Vector3.new(0.4, 0.4, 0.2), Vector3.new(x, H - 0.2, 0), C, WOOD, CFrame.Angles(0, math.rad(90), 0))
		end
		for _, y in {H * 0.3, H * 0.7} do
			add(Vector3.new(W, 0.3, 0.1), Vector3.new(0, y, 0.15), shade(C, -0.1), WOOD)
		end
	elseif K == 3 then
		add(Vector3.new(W - 0.6, 0.4, D - 0.6), Vector3.new(0, 2.8, 0), dark, METAL)
		add(Vector3.new(W - 0.8, 0.1, D - 0.8), Vector3.new(0, 3.05, 0), grey, METAL)
		add(Vector3.new(W - 0.6, 1, 0.2), Vector3.new(0, 3.4, D / 2 - 0.4), dark, METAL)
		legs(W - 0.8, D - 0.8, 2.6, dark, 0.2, METAL)
		for index = 0, 2 do
			glow(blob(Vector3.new(0.6, 0.2, 0.3), Vector3.new(-0.8 + index * 0.8, 3.2, 0), orange, NEON), orange, 6)
		end
	elseif K == 4 then
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, H, 0.3), Vector3.new(x * (W / 2 - 0.2), H / 2, 0), C, WOOD)
			add(Vector3.new(0.05, H - 2.6, 0.05), Vector3.new(x * (W / 2 - 0.8), H / 2 + 1, 0), rope, FABRIC)
		end
		add(Vector3.new(W, 0.3, 0.3), Vector3.new(0, H - 0.15, 0), C, WOOD)
		add(Vector3.new(W - 1.2, 0.3, 1.6), Vector3.new(0, 1.8, 0), shade(C, 0.2), WOOD)
		add(Vector3.new(W - 1.2, 1.4, 0.2), Vector3.new(0, 2.6, 0.7), shade(C, 0.2), WOOD)
		cushion(Vector3.new(W - 1.6, 0.3, 1.4), Vector3.new(0, 2.05, 0), teal)
	elseif K == 5 then
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.4, H - 1.5, 0.4), Vector3.new(x * (W / 2 - 0.4), (H - 1.5) / 2, z * (D / 2 - 0.4)), white, WOOD)
			end
		end
		wedge(Vector3.new(W, 1.5, D / 2), Vector3.new(0, H - 0.75, -D / 4), C, WOOD)
		wedge(Vector3.new(W, 1.5, D / 2), Vector3.new(0, H - 0.75, D / 4), C, WOOD, CFrame.Angles(0, math.rad(180), 0))
		add(Vector3.new(W - 0.6, 0.3, D - 0.6), Vector3.new(0, 0.15, 0), lightWood, WOOD)
	elseif K == 6 then
		cyl(W - 0.4, 2, Vector3.new(0, 1, 0), stone, Enum.Material.Slate)
		cyl(W - 1.2, 0.1, Vector3.new(0, 1.8, 0), water, GLASS)
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, 3, 0.3), Vector3.new(x * (W / 2 - 0.6), 3.3, 0), darkWood, WOOD)
		end
		wedge(Vector3.new(W, 1.2, D / 2), Vector3.new(0, 5.2, -D / 4), red, WOOD)
		wedge(Vector3.new(W, 1.2, D / 2), Vector3.new(0, 5.2, D / 4), red, WOOD, CFrame.Angles(0, math.rad(180), 0))
	elseif K == 7 then
		for index = 1, 5 do
			blob(Vector3.new(1 + (index % 3) * 0.5, 0.8 + (index % 2) * 0.6, 1.2), Vector3.new(math.cos(index * 1.6) * W * 0.3, 0.4, math.sin(index * 1.6) * D * 0.3), shade(stone, (index % 3) * -0.08), Enum.Material.Slate)
		end
	elseif K == 8 then
		for index = 0, math.floor(D / 1.4) - 1 do
			cyl(1.2, 0.15, Vector3.new(math.sin(index) * 0.4, 0.08, -D / 2 + 0.7 + index * 1.4), stone, Enum.Material.Slate)
		end
	elseif K == 9 then
		add(Vector3.new(1.6, H * 0.6, 1.6), Vector3.new(0, H * 0.3, 0), C, WOOD)
		wedge(Vector3.new(1.6, H * 0.15, 0.8), Vector3.new(0, H * 0.675, -0.4), red, WOOD)
		wedge(Vector3.new(1.6, H * 0.15, 0.8), Vector3.new(0, H * 0.675, 0.4), red, WOOD, CFrame.Angles(0, math.rad(180), 0))
		for index = 0, 3 do
			add(Vector3.new(0.3, H * 0.4, 1.4), Vector3.new(0, H * 0.75, 0), white, WOOD, Enum.PartType.Block, CFrame.Angles(index * math.pi / 4, 0, 0) * CFrame.new(0, H * 0.2, 0))
		end
	elseif K == 10 then
		add(Vector3.new(0.3, H, 0.3), Vector3.new(0, H / 2, 0), steel, METAL)
		add(Vector3.new(0.05, 1.6, 2.4), Vector3.new(0, H - 1, -1.2), C, FABRIC)
		ball(0.4, Vector3.new(0, H + 0.1, 0), gold, METAL)
		cyl(1.2, 0.3, Vector3.new(0, 0.15, 0), stone, Enum.Material.Slate)
	elseif K == 11 then
		for _, x in {-1, 1} do
			add(Vector3.new(0.4, H - 1, 0.4), Vector3.new(x * (W / 2 - 0.3), (H - 1) / 2, 0), C, WOOD)
			for index = 0, 5 do
				ball(0.5, Vector3.new(x * (W / 2 - 0.3) + 0.15 * x, 0.8 + index * 0.85, 0), rainbow[index + 1], PLASTIC)
			end
		end
		for index = 0, 6 do
			local angle = math.pi * index / 6
			ball(0.6, Vector3.new(-math.cos(angle) * (W / 2 - 0.3), H - 1 + math.sin(angle) * 1, 0), if index % 2 == 0 then pink else green, GRASS)
		end
	elseif K == 12 then
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.4, H, 0.4), Vector3.new(x * (W / 2 - 0.3), H / 2, z * (D / 2 - 0.3)), C, WOOD)
			end
		end
		for x = -W / 2 + 0.3, W / 2 - 0.3, 0.9 do
			add(Vector3.new(0.25, 0.4, D), Vector3.new(x, H + 0.2, 0), C, WOOD)
		end
		for index = 1, 6 do
			ball(0.8, Vector3.new(math.cos(index) * (W / 2 - 0.5), H + 0.4, math.sin(index * 1.7) * (D / 2 - 0.5)), green, GRASS)
		end
	elseif K == 13 then
		cyl(W - 0.2, 1.2, Vector3.new(0, 0.6, 0), C, PLASTIC)
		cyl(W - 1, 0.1, Vector3.new(0, 1, 0), water, GLASS).Transparency = 0.2
		cyl(W - 0.1, 0.4, Vector3.new(0, 1.2, 0), shade(C, 0.3), PLASTIC)
		ball(0.8, Vector3.new(0.6, 1.4, 0.4), yellow, PLASTIC)
	elseif K == 14 then
		add(Vector3.new(0.3, H - 1.5, 0.3), Vector3.new(0, (H - 1.5) / 2, 0), C, WOOD)
		add(Vector3.new(1.2, 1, 1.2), Vector3.new(0, H - 1, 0), shade(C, 0.2), WOOD)
		wedge(Vector3.new(1.5, 0.6, 0.75), Vector3.new(0, H - 0.2, -0.375), red, WOOD)
		wedge(Vector3.new(1.5, 0.6, 0.75), Vector3.new(0, H - 0.2, 0.375), red, WOOD, CFrame.Angles(0, math.rad(180), 0))
		cyl(0.4, 0.1, Vector3.new(0, H - 1, -0.6), dark, PLASTIC).CFrame = CFrame.new(0, H - 1, -0.62) * Y90
	elseif K == 15 then
		ball(2.6, Vector3.new(0, 1.2, 0), white, Enum.Material.Snow)
		ball(1.9, Vector3.new(0, 3, 0), white, Enum.Material.Snow)
		ball(1.4, Vector3.new(0, 4.4, 0), white, Enum.Material.Snow)
		wedge(Vector3.new(0.2, 0.2, 0.7), Vector3.new(0, 4.4, -0.95), orange, PLASTIC)
		for _, x in {-1, 1} do
			ball(0.15, Vector3.new(x * 0.25, 4.6, -0.62), dark, PLASTIC)
			rod(1.4, 0.1, Vector3.new(x * 1.3, 3.2, 0), darkWood, WOOD, CFrame.Angles(0, 0, math.rad(x * 25)))
		end
		cyl(1.5, 0.3, Vector3.new(0, 3.7, 0), C, FABRIC)
		cyl(1, 0.8, Vector3.new(0, 5.3, 0), dark, FABRIC)
	elseif K == 16 then
		blob(Vector3.new(W * 0.8, H * 0.8, D * 0.8), Vector3.new(0, H * 0.4, 0), C, PLASTIC)
		for index = 0, 5 do
			blob(Vector3.new(0.3, H * 0.8, D * 0.82), Vector3.new(-W * 0.3 + index * W * 0.12, H * 0.4, 0), shade(C, -0.15), PLASTIC)
		end
		cyl(0.25, 0.6, Vector3.new(0, H * 0.85, 0), darkWood, WOOD)
		blob(Vector3.new(0.6, 0.1, 0.3), Vector3.new(0.3, H * 0.88, 0), green, GRASS)
	elseif K == 17 then
		for index = 1, 12 do
			blob(Vector3.new(0.7, 0.15, 0.5), Vector3.new(math.cos(index * 2.4) * W * 0.3, 0.1 + (index % 4) * 0.12, math.sin(index * 2.4) * D * 0.3), ({orange, red, yellow, clay})[index % 4 + 1], FABRIC, CFrame.Angles(0, index, 0))
		end
		blob(Vector3.new(W * 0.7, 0.6, D * 0.7), Vector3.new(0, 0.3, 0), orange, FABRIC)
	elseif K == 18 then
		add(Vector3.new(0.3, H, 0.3), Vector3.new(0, H / 2, 0.3), darkWood, WOOD)
		add(Vector3.new(W - 0.4, 0.3, 0.3), Vector3.new(0, H * 0.7, 0.3), darkWood, WOOD)
		add(Vector3.new(1.4, 2, 0.8), Vector3.new(0, H * 0.55, 0.3), C, FABRIC)
		ball(1, Vector3.new(0, H * 0.85, 0.3), Color3.fromRGB(230, 200, 140), FABRIC)
		cyl(1.6, 0.15, Vector3.new(0, H * 0.95, 0.3), yellow, FABRIC)
		cyl(0.8, 0.5, Vector3.new(0, H * 1.0, 0.3), yellow, FABRIC)
	elseif K == 19 then
		add(Vector3.new(W, H, D), Vector3.new(0, H / 2, 0), Color3.fromRGB(230, 200, 110), GRASS)
		for _, x in {-1, 1} do
			add(Vector3.new(0.1, H + 0.02, D + 0.02), Vector3.new(x * W * 0.25, H / 2, 0), C, FABRIC)
		end
	elseif K == 20 then
		add(Vector3.new(W * 0.9, 0.3, D * 0.9), Vector3.new(0, 0.4, 0), C, WOOD)
		for _, x in {-1, 1} do
			rod(D, 0.2, Vector3.new(x * W * 0.35, 0.15, 0), steel, METAL, Y90)
		end
		wedge(Vector3.new(W * 0.9, 0.6, 0.6), Vector3.new(0, 0.85, -D / 2 + 0.3), C, WOOD, CFrame.Angles(0, math.rad(180), 0))
	elseif K == 21 then
		add(Vector3.new(W - 0.4, 2.2, D - 0.6), Vector3.new(0, 1.6, 0), white, METAL)
		for _, x in {-1, 1} do
			cyl(1, 0.3, Vector3.new(x * (W / 2 - 0.6), 0.5, -D / 2 + 0.6), dark, Enum.Material.Rubber).CFrame = CFrame.new(x * (W / 2 - 0.6), 0.5, -D / 2 + 0.6)
		end
		add(Vector3.new(0.2, 2.5, 0.2), Vector3.new(0, 4, 0), white, METAL)
		blob(Vector3.new(W, 1, D), Vector3.new(0, 5.4, 0), C, FABRIC)
		for index = 0, 2 do
			ball(0.6, Vector3.new(-0.8 + index * 0.8, 2.9, -0.2), ({pink, cream, Color3.fromRGB(140, 90, 60)})[index + 1], PLASTIC)
		end
	elseif K == 22 then
		for index = 0, 2 do
			blob(Vector3.new(0.8, H, 0.25), Vector3.new(-0.9 + index * 0.9, H / 2, 0), rainbow[index * 2 + 1], PLASTIC, CFrame.Angles(0, 0, math.rad(-5 + index * 5)))
		end
		add(Vector3.new(W, 0.3, 0.8), Vector3.new(0, 0.15, 0.3), darkWood, WOOD)
	elseif K == 23 then
		add(Vector3.new(W, 0.5, D), Vector3.new(0, 0.25, 0), Color3.fromRGB(240, 220, 160), Enum.Material.Sand)
		add(Vector3.new(W * 0.5, 1, D * 0.5), Vector3.new(0, 1, 0), Color3.fromRGB(235, 210, 150), Enum.Material.Sand)
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				cyl(0.6, 1.6, Vector3.new(x * W * 0.25, 1.3, z * D * 0.25), Color3.fromRGB(235, 210, 150), Enum.Material.Sand)
			end
		end
		add(Vector3.new(0.05, 0.6, 0.6), Vector3.new(0, 2.1, 0), red, FABRIC)
	else
		ball(math.min(W, D, H) - 0.3, Vector3.new(0, (math.min(W, D, H) - 0.3) / 2, 0), C, PLASTIC)
		for index = 0, 2 do
			blob(Vector3.new(math.min(W, D, H) - 0.25, 0.4, math.min(W, D, H) - 0.25), Vector3.new(0, (math.min(W, D, H) - 0.3) / 2, 0), rainbow[index * 2 + 1], PLASTIC, CFrame.Angles(index * 1.05, 0, math.rad(90)))
		end
	end
end

F.gym = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		add(Vector3.new(0.6, 0.4, D - 0.4), Vector3.new(0, 0.5, 0), dark, METAL)
		add(Vector3.new(1.2, 0.3, 1), Vector3.new(0, 0.9, 0.4), C, FABRIC)
		cyl(1.6, 0.6, Vector3.new(0, 1, -D / 2 + 0.8), C, PLASTIC).CFrame = CFrame.new(0, 1, -D / 2 + 0.8)
		rod(1.6, 0.15, Vector3.new(0, 1.6, -D / 2 + 1.8), dark, METAL)
	elseif K == 2 then
		for _, x in {-1, 1} do
			add(Vector3.new(0.3, H, 0.3), Vector3.new(x * (W / 2 - 0.4), H / 2, 0), C, METAL)
			add(Vector3.new(0.3, 0.2, D - 0.4), Vector3.new(x * (W / 2 - 0.4), 0.1, 0), C, METAL)
			cyl(1.4, 0.3, Vector3.new(x * (W / 2 + 0.2), 4.5, 0), dark, METAL).CFrame = CFrame.new(x * (W / 2 + 0.05), 4.5, 0)
		end
		rod(W + 0.4, 0.15, Vector3.new(0, 4.5, 0), steel, METAL)
		add(Vector3.new(W, 0.25, 0.25), Vector3.new(0, H - 0.1, 0), C, METAL)
	elseif K == 3 then
		for index = 0, 3 do
			local x = -W / 2 + 0.6 + index * (W - 1.2) / 3
			ball(0.5 + index * 0.15, Vector3.new(x, 0.3 + index * 0.07, 0), dark, METAL)
			rod(0.4, 0.1, Vector3.new(x, 0.75 + index * 0.13, 0), C, METAL, CFrame.Angles(0, 0, 0))
		end
	elseif K == 4 then
		ball(math.min(W, H) - 0.2, Vector3.new(0, (math.min(W, H) - 0.2) / 2, 0), C, PLASTIC)
	elseif K == 5 then
		for _, x in {-1, 1} do
			add(Vector3.new(0.25, H, 0.25), Vector3.new(x * (W / 2 - 0.3), H / 2, 0), C, METAL)
		end
		rod(W, 0.15, Vector3.new(0, H - 0.4, 0), steel, METAL)
		add(Vector3.new(W, 0.2, 1.6), Vector3.new(0, 0.1, 0), dark, Enum.Material.Rubber)
	elseif K == 6 then
		add(Vector3.new(W, 1, D), Vector3.new(0, 0.5, 0), C, FABRIC)
		for _, x in {-1, 1} do
			for _, z in {-1, 1} do
				add(Vector3.new(0.3, 3, 0.3), Vector3.new(x * (W / 2 - 0.2), 2.5, z * (D / 2 - 0.2)), white, METAL)
			end
			for _, y in {2, 2.8, 3.6} do
				add(Vector3.new(0.12, 0.12, D), Vector3.new(x * (W / 2 - 0.2), y, 0), red, FABRIC)
				add(Vector3.new(W, 0.12, 0.12), Vector3.new(0, y, x * (D / 2 - 0.2)), blue, FABRIC)
			end
		end
	elseif K == 7 then
		add(Vector3.new(W, 0.6, D), Vector3.new(0, 0.3, 0), C, PLASTIC)
		add(Vector3.new(W - 0.2, 0.1, D - 0.2), Vector3.new(0, 0.62, 0), dark, Enum.Material.Rubber)
	else
		for index = 0, 4 do
			cyl(0.9, D - 0.2, Vector3.new(-W / 2 + 0.5 + index * 0.75, 0.45, 0), rainbow[index + 1], FABRIC).CFrame = CFrame.new(-W / 2 + 0.5 + index * 0.75, 0.45, 0) * Y90
		end
	end
end

F.bath = function(W: number, D: number, H: number, C: Color3, K: number)
	if K == 1 then
		cyl(math.min(W, D), 2, Vector3.new(0, 1, 0), C, PLASTIC)
		cyl(math.min(W, D) - 0.8, 0.1, Vector3.new(0, 1.9, 0), water, GLASS).Transparency = 0.3
		for index = 1, 8 do
			ball(0.5, Vector3.new(math.cos(index) * (W / 2 - 1), 2, math.sin(index) * (D / 2 - 1)), white, FABRIC)
		end
		glow(ball(0.3, Vector3.new(0, 1.5, W / 2 - 0.5), teal, NEON), teal, 8)
	elseif K == 2 then
		cyl(0.7, 2.4, Vector3.new(0, 1.2, 0.2), C, PLASTIC)
		blob(Vector3.new(1.8, 0.6, 1.4), Vector3.new(0, 2.6, 0), C, PLASTIC)
		add(Vector3.new(0.15, 0.6, 0.15), Vector3.new(0, 3.1, 0.55), steel, METAL)
	elseif K == 3 then
		add(Vector3.new(1.4, 1.4, 1), Vector3.new(0, 1.6, 0.4), C, PLASTIC)
		blob(Vector3.new(1.3, 0.6, 1.7), Vector3.new(0, 1.3, -0.3), C, PLASTIC)
		add(Vector3.new(1.6, 2.4, 0.3), Vector3.new(0, 2.2, 0.85), grey, PLASTIC)
		add(Vector3.new(0.5, 0.3, 0.05), Vector3.new(0, 3, 0.68), steel, METAL)
	elseif K == 4 then
		add(Vector3.new(W, 0.3, D), Vector3.new(0, 0.15, 0), white, PLASTIC)
		for _, side in {{Vector3.new(W, H - 0.4, 0.1), Vector3.new(0, H / 2, -D / 2 + 0.05)}, {Vector3.new(0.1, H - 0.4, D), Vector3.new(-W / 2 + 0.05, H / 2, 0)}, {Vector3.new(0.1, H - 0.4, D), Vector3.new(W / 2 - 0.05, H / 2, 0)}} do
			local glass = add(side[1], side[2], glassBlue, GLASS)
			glass.Transparency = 0.6
			glass.CanCollide = false
		end
		add(Vector3.new(W, H - 0.4, 0.1), Vector3.new(0, H / 2, D / 2 - 0.05), C, PLASTIC)
		cyl(1, 0.15, Vector3.new(0, H - 1, D / 2 - 0.6), steel, METAL)
	elseif K == 5 then
		for index = 0, 1 do
			add(Vector3.new(W, 0.3, 1.2), Vector3.new(0, 1.2 + index * 1.4, -D / 2 + 0.6 + index * 1.2), C, WOOD)
			add(Vector3.new(W, 1.2 + index * 1.4, 0.2), Vector3.new(0, (1.2 + index * 1.4) / 2, -D / 2 + 1.2 + index * 1.2), shade(C, -0.15), WOOD)
		end
		add(Vector3.new(0.8, 0.8, 0.8), Vector3.new(W / 2 - 0.6, 0.4, D / 2 - 0.6), dark, Enum.Material.Slate)
		glow(ball(0.4, Vector3.new(W / 2 - 0.6, 1, D / 2 - 0.6), orange, NEON), orange, 8)
	elseif K == 6 then
		for index = 0, 3 do
			add(Vector3.new(1.4, 0.4, 1), Vector3.new(0, 0.2 + index * 0.4, 0), rainbow[index + 1], FABRIC)
		end
	else
		add(Vector3.new(W - 0.4, 2.6, 0.2), Vector3.new(0, 4.8, 0.3), C, WOOD)
		add(Vector3.new(W - 0.8, 2.2, 0.05), Vector3.new(0, 4.8, 0.18), Color3.fromRGB(210, 230, 240), GLASS).Reflectance = 0.5
		for index = 0, 4 do
			glow(ball(0.3, Vector3.new(-W / 2 + 0.4 + index * (W - 0.8) / 4, 6.2, 0.15), warm, NEON), warm, 6)
		end
		add(Vector3.new(W, 3, D - 0.4), Vector3.new(0, 1.5, 0), white, WOOD)
		add(Vector3.new(W + 0.1, 0.2, D - 0.3), Vector3.new(0, 3.1, 0), white, MARBLE)
	end
end

F.stairs = function(W: number, D: number, H: number, C: Color3, K: number)
	local count = 12
	local rise, run = STORY / count, D / count

	for index = 1, count do
		local z = -D / 2 + run * (index - 0.5)
		if K == 1 then
			add(Vector3.new(W, rise * index, run), Vector3.new(0, rise * index / 2, z), C, MARBLE)
			add(Vector3.new(W, 0.12, run + 0.05), Vector3.new(0, rise * index - 0.06, z), gold, METAL)
		elseif K == 2 then
			add(Vector3.new(W, rise * index, run), Vector3.new(0, rise * index / 2, z), rainbow[index % #rainbow + 1], PLASTIC)
		else
			add(Vector3.new(W, 0.3, run + 0.05), Vector3.new(0, rise * index - 0.15, z), C, WOOD)
		end
	end

	if K == 3 then
		for _, x in {-1, 1} do
			add(Vector3.new(0.25, 0.25, math.sqrt(STORY ^ 2 + D ^ 2)), Vector3.new(x * (W / 2 - 0.15), STORY / 2 - 0.3, 0), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(-math.atan2(STORY, D), 0, 0))
		end
	end

	for _, x in {-1, 1} do
		add(Vector3.new(0.25, 0.25, math.sqrt(STORY ^ 2 + D ^ 2)), Vector3.new(x * (W / 2 - 0.15), STORY / 2 + 3, 0), if K == 1 then gold else dark, METAL, Enum.PartType.Block, CFrame.Angles(-math.atan2(STORY, D), 0, 0))
	end
end

F.lift = function(W: number, D: number, H: number, C: Color3, K: number)
	add(Vector3.new(W, 0.3, D), Vector3.new(0, 0.15, 0), C, METAL)
	add(Vector3.new(W, 0.3, D), Vector3.new(0, STORY - 0.65, 0), C, METAL)
	for _, x in {-1, 1} do
		for _, z in {-1, 1} do
			add(Vector3.new(0.3, STORY - 0.5, 0.3), Vector3.new(x * (W / 2 - 0.15), STORY / 2 - 0.25, z * (D / 2 - 0.15)), C, METAL)
		end
	end
	for _, side in {{Vector3.new(W, STORY - 1, 0.1), Vector3.new(0, STORY / 2, D / 2 - 0.1)}, {Vector3.new(0.1, STORY - 1, D), Vector3.new(-W / 2 + 0.1, STORY / 2, 0)}, {Vector3.new(0.1, STORY - 1, D), Vector3.new(W / 2 - 0.1, STORY / 2, 0)}} do
		local glass = add(side[1], side[2], glassBlue, GLASS)
		glass.Transparency = 0.55
	end
	glow(add(Vector3.new(W - 1, 0.1, D - 1), Vector3.new(0, STORY - 0.85, 0), warm, NEON), warm, 12)
	add(Vector3.new(0.6, 1, 0.1), Vector3.new(W / 2 - 0.5, 4, -D / 2 + 0.15), dark, PLASTIC)
	ball(0.25, Vector3.new(W / 2 - 0.5, 4.2, -D / 2 + 0.08), green, NEON)
end

F.rope = function(W: number, D: number, H: number, C: Color3, K: number)
	for _, x in {-0.8, 0.8} do
		add(Vector3.new(0.15, STORY, 0.15), Vector3.new(x, STORY / 2, 0), rope, FABRIC)
	end
	for y = 0.8, STORY - 0.4, 0.9 do
		add(Vector3.new(1.8, 0.2, 0.3), Vector3.new(0, y, 0), C, WOOD)
	end
	local truss = Instance.new('TrussPart')
	truss.Anchored = true
	truss.Size = Vector3.new(2, STORY, 2)
	truss.CFrame = CFrame.new(0, STORY / 2, 0.4)
	truss.Transparency = 1
	truss.Parent = current
end

F.junk = function(W: number, D: number, H: number, C: Color3, K: number)
	for index = 1, 6 do
		add(Vector3.new(0.8 + (index % 3) * 0.4, 0.6 + (index % 2) * 0.5, 0.9), Vector3.new(math.cos(index * 2) * 0.9, 0.4 + (index % 3) * 0.3, math.sin(index * 2) * 0.9), ({Color3.fromRGB(150, 120, 90), grey, Color3.fromRGB(120, 110, 100)})[index % 3 + 1], Enum.Material.Cardboard, Enum.PartType.Block, CFrame.Angles(0, index * 0.7, (index % 2) * 0.2))
	end
	blob(Vector3.new(1.6, 0.8, 1.2), Vector3.new(0.4, 1.6, 0), Color3.fromRGB(90, 90, 90), FABRIC)
	add(Vector3.new(1.8, 0.1, 0.1), Vector3.new(-0.2, 1.4, 0.3), darkWood, WOOD, Enum.PartType.Block, CFrame.Angles(0, 0.5, 0.6))
end

local function make(Id: string, W: number, D: number, H: number, Family: string, ...)
	local args = {...}
	item(Id, W, D, H, function()
		F[Family](W, D, H, table.unpack(args))
	end)
end

make('VelvetSofa', 8, 3, 4, 'sofa', purple, 3)
make('LeatherSofa', 8, 3, 4, 'sofa', Color3.fromRGB(120, 70, 40), 2)
make('ModernSofa', 8, 3, 4, 'sofa', grey, 2)
make('CandySofa', 6, 3, 4, 'sofa', pink, 1)
make('ChesterSofa', 8, 3, 4, 'sofa', Color3.fromRGB(40, 110, 80), 3)
make('Daybed', 8, 3, 4, 'sofa', cream, 4)
make('MiniSofa', 4, 3, 4, 'sofa', orange, 1)
make('RoyalSofa', 12, 4, 4, 'sofa', Color3.fromRGB(150, 30, 50), 3)
make('MajlisSet', 8, 4, 3, 'sofa', red, 5)
make('WingChair', 3, 3, 4, 'chair', navy, 1)
make('PodChair', 4, 4, 6, 'chair', white, 2)
make('BigBeanBag', 3, 3, 3, 'chair', teal, 3)
make('LoungeChair', 3, 3, 4, 'chair', mint, 1)
make('GlassCoffeeTable', 4, 2, 2, 'tbl', steel, 3)
make('RoundCoffeeTable', 4, 4, 2, 'tbl', lightWood, 2)
make('MarbleCoffeeTable', 4, 2, 2, 'tbl', white, 4)
make('LowTable', 4, 2, 1, 'tbl', wood, 1)
make('Sideboard', 6, 2, 3, 'box', darkWood, 5)
make('DisplayCabinet', 4, 2, 7, 'box', wood, 4)
make('TallShelf', 4, 2, 8, 'box', white, 3)
make('MediaWall', 8, 2, 7, 'tbl', darkWood, 7)
make('LivingRug', 8, 6, 1, 'rug', Color3.fromRGB(120, 90, 160), cream, 1)
make('StripeRug', 6, 4, 1, 'rug', teal, white, 3)
make('PersianRug', 8, 8, 1, 'rug', Color3.fromRGB(140, 30, 40), gold, 1)
make('DoubleBed', 8, 8, 4, 'bed', wood, blue, 1)
make('RoyalCanopyBed', 8, 8, 8, 'bed', darkWood, Color3.fromRGB(150, 30, 50), 2)
make('PrincessBed', 8, 8, 8, 'bed', white, pink, 3)
make('CloudBed', 8, 8, 4, 'bed', white, Color3.fromRGB(170, 210, 255), 4)
make('TripleBunk', 4, 8, 8, 'bed', lightWood, green, 5)
make('TreehouseBed', 4, 8, 8, 'bed', wood, leaf, 6)
make('BabyCrib', 4, 4, 3, 'bed', white, mint, 7)
make('PlatformBed', 8, 8, 3, 'bed', darkWood, grey, 8)
make('CampBed', 4, 8, 3, 'bed', green, orange, 8)
make('MirrorWardrobe', 6, 2, 8, 'box', white, 2)
make('KidsDresser', 4, 2, 3, 'box', pink, 1)
make('ChestOfDrawers', 4, 2, 5, 'box', wood, 1)
make('VanityDesk', 4, 2, 7, 'bath', pink, 7)
make('StandMirror', 2, 2, 6, 'deco', gold, 5)
make('BedsideCabinet', 2, 2, 2, 'box', lightWood, 1)
make('GiantTeddy', 4, 4, 6, 'toy', Color3.fromRGB(200, 150, 100), 1)
make('KidsTent', 4, 4, 4, 'toy', yellow, 4)
make('StarRug', 6, 6, 1, 'rug', navy, yellow, 2)
make('BedroomRug', 6, 4, 1, 'rug', pink, white, 1)
make('KitchenCounter2', 4, 2, 4, 'box', white, 5)
make('WoodCounter', 4, 2, 4, 'box', wood, 5)
make('LongCounter', 8, 2, 4, 'box', navy, 5)
make('MarbleIsland', 8, 4, 4, 'tbl', darkWood, 8)
make('TallFridge', 4, 4, 8, 'box', steel, 7)
make('RetroFridge', 4, 4, 7, 'box', mint, 7)
make('Dishwasher2', 4, 2, 4, 'box', white, 6)
make('PantryShelf', 4, 2, 7, 'box', lightWood, 4)
make('KitchenTable', 6, 4, 3, 'tbl', lightWood, 1)
make('BistroTable', 4, 4, 3, 'tbl', dark, 2)
make('GlassDiningTable', 8, 4, 3, 'tbl', steel, 3)
make('BanquetTable', 6, 12, 3, 'tbl', darkWood, 1)
make('DiningChair', 2, 2, 4, 'chair', wood, 4)
make('WhiteChair', 2, 2, 4, 'chair', white, 4)
make('BarStool2', 2, 2, 4, 'chair', red, 5)
make('SpiceShelf', 4, 1, 3, 'box', wood, 3)
make('Jacuzzi', 8, 8, 3, 'bath', white, 1)
make('PedestalSink', 2, 2, 4, 'bath', white, 2)
make('ModernToilet', 2, 4, 4, 'bath', white, 3)
make('GoldToilet', 2, 4, 4, 'bath', gold, 3)
make('GlassShower', 4, 4, 8, 'bath', white, 4)
make('TiledShower', 4, 4, 8, 'bath', Color3.fromRGB(90, 170, 200), 4)
make('Sauna', 6, 6, 4, 'bath', Color3.fromRGB(200, 150, 100), 5)
make('TowelStack', 2, 2, 2, 'bath', white, 6)
make('BathVanity', 4, 2, 7, 'bath', white, 7)
make('RoundBath', 6, 6, 2, 'bath', Color3.fromRGB(200, 230, 255), 1)
make('BathRug', 4, 2, 1, 'rug', teal, white, 3)
make('StandingDesk', 6, 4, 5, 'tbl', white, 7)
make('WoodDesk', 6, 4, 3, 'tbl', wood, 6)
make('ExecutiveDesk', 8, 4, 3, 'tbl', darkWood, 6)
make('KidsDesk', 4, 2, 3, 'tbl', yellow, 6)
make('GamingChair', 2, 2, 5, 'chair', red, 6)
make('BlueGamingChair', 2, 2, 5, 'chair', blue, 6)
make('ServerRack', 2, 2, 7, 'box', dark, 8)
make('Noticeboard', 4, 1, 5, 'deco', clay, 10)
make('Bookcase2', 4, 2, 8, 'box', darkWood, 3)
make('LibraryWall', 8, 2, 8, 'box', wood, 3)
make('ReadingChair', 3, 3, 4, 'chair', Color3.fromRGB(130, 80, 50), 1)
make('OfficeRug', 6, 4, 1, 'rug', grey, navy, 1)
make('RowingMachine', 2, 6, 2, 'gym', blue, 1)
make('SquatRack', 6, 4, 7, 'gym', red, 2)
make('Kettlebells', 4, 2, 1, 'gym', orange, 3)
make('BalanceBall', 2, 2, 2, 'gym', pink, 4)
make('PullUpBar', 4, 2, 8, 'gym', dark, 5)
make('BoxingRing', 12, 12, 4, 'gym', blue, 6)
make('GymFloor', 8, 8, 1, 'gym', grey, 7)
make('FoamRollers', 4, 2, 1, 'gym', teal, 8)
make('GymLockers', 4, 2, 7, 'box', blue, 8)
make('PendantTrio', 4, 2, 10, 'lamp', teal, 2)
make('GoldPendants', 4, 2, 10, 'lamp', gold, 2)
make('FanousLamp', 2, 2, 4, 'lamp', Color3.fromRGB(255, 170, 60), 3)
make('BlueFanous', 2, 2, 4, 'lamp', Color3.fromRGB(80, 150, 255), 3)
make('LavaLamp2', 2, 2, 3, 'lamp', purple, 4)
make('MoonLight', 4, 1, 6, 'lamp', yellow, 5)
make('TikiTorch', 2, 2, 6, 'lamp', orange, 6)
make('PaperBall', 4, 4, 10, 'lamp', cream, 7)
make('NeonTube', 2, 2, 6, 'lamp', pink, 8)
make('BlueNeonTube', 2, 2, 6, 'lamp', blue, 8)
make('MoonOrb', 2, 2, 3, 'lamp', Color3.fromRGB(240, 240, 220), 9)
make('FairyCurtain', 4, 1, 6, 'lamp', warm, 10)
make('RainbowCurtain', 4, 1, 6, 'lamp', white, 11)
make('FloorShadeLamp', 2, 2, 6, 'lamp', white, 1)
make('TealFloorLamp', 2, 2, 6, 'lamp', teal, 1)
make('SunsetArt', 4, 1, 5, 'deco', orange, 1)
make('OceanArt', 4, 1, 5, 'deco', blue, 1)
make('Calligraphy', 4, 1, 5, 'deco', cream, 12)
make('WallClock', 2, 1, 6, 'deco', red, 2)
make('TallVase', 2, 2, 4, 'deco', teal, 3)
make('GoldVase', 2, 2, 4, 'deco', gold, 3)
make('Bust', 2, 2, 4, 'deco', white, 4)
make('BookPile', 2, 2, 2, 'deco', red, 6)
make('BalloonBunch', 2, 2, 6, 'deco', pink, 7)
make('GiftPile', 2, 2, 4, 'deco', gold, 8)
make('CandleSet', 2, 2, 2, 'deco', cream, 9)
make('WelcomeSign', 4, 1, 5, 'deco', wood, 10)
make('FloorVase', 2, 2, 4, 'deco', navy, 3)
make('Topiary', 2, 2, 5, 'plant', white, leaf, 8)
make('RoundBush', 2, 2, 3, 'plant', clay, green, 1)
make('PotCactus', 2, 2, 4, 'plant', clay, leaf, 2)
make('FlowerPot', 2, 2, 2, 'plant', white, pink, 3)
make('Bamboo', 2, 2, 6, 'plant', dark, lightWood, 5)
make('Monstera', 2, 2, 4, 'plant', white, leaf, 6)
make('IndoorTree', 2, 2, 8, 'plant', white, green, 4)
make('BlueVase', 2, 2, 3, 'deco', blue, 3)
make('WallMirror', 4, 1, 6, 'deco', gold, 5)
make('GoldTrophy', 2, 2, 4, 'deco', gold, 11)
make('SilverTrophy', 2, 2, 4, 'deco', steel, 11)
make('BronzeTrophy', 2, 2, 4, 'deco', clay, 11)
make('PingPong', 6, 10, 3, 'play', blue, 1)
make('MiniGolf', 4, 10, 2, 'play', wood, 2)
make('Seesaw', 2, 8, 3, 'play', red, 3)
make('MerryGoRound', 8, 8, 4, 'play', yellow, 4)
make('JungleGym', 6, 6, 6, 'play', red, 5)
make('MiniBowling', 4, 12, 2, 'play', red, 6)
make('HoopGame', 4, 6, 6, 'play', blue, 7)
make('BlockTower', 2, 2, 4, 'toy', red, 2)
make('RocketRide', 4, 4, 5, 'toy', white, 3)
make('ToyCastle', 6, 6, 4, 'toy', purple, 5)
make('ToyRobot', 2, 2, 4, 'toy', steel, 6)
make('BigBall', 2, 2, 2, 'toy', red, 7)
make('BlueTeddy', 2, 2, 3, 'toy', Color3.fromRGB(120, 170, 255), 1)
make('PinkTeddy', 2, 2, 3, 'toy', pink, 1)
make('Hopscotch', 4, 8, 1, 'rug', yellow, blue, 4)
make('PlayMat', 6, 6, 1, 'rug', red, green, 4)
make('BeachBall', 2, 2, 2, 'yard', white, 24)
make('ParkBench', 4, 2, 3, 'yard', wood, 1)
make('WhiteFence', 4, 1, 3, 'yard', white, 2)
make('WoodFence', 4, 1, 3, 'yard', wood, 2)
make('BBQGrill', 4, 2, 4, 'yard', dark, 3)
make('PorchSwing', 6, 2, 7, 'yard', white, 4)
make('Gazebo', 8, 8, 9, 'yard', white, 5)
make('WishingWell', 4, 4, 7, 'yard', stone, 6)
make('RockGarden', 4, 4, 2, 'yard', stone, 7)
make('SteppingStones', 2, 8, 1, 'yard', stone, 8)
make('Windmill', 4, 4, 8, 'yard', wood, 9)
make('FlagPole', 2, 2, 12, 'yard', green, 10)
make('FlowerArch', 6, 2, 8, 'yard', white, 11)
make('Pergola', 8, 8, 7, 'yard', wood, 12)
make('KiddiePool', 6, 6, 2, 'yard', blue, 13)
make('BirdHouse', 2, 2, 6, 'yard', lightWood, 14)
make('PicnicTable', 4, 6, 3, 'tbl', wood, 5)
make('OakTree', 6, 6, 12, 'plant', white, leaf, 4)
make('CherryTree', 6, 6, 12, 'plant', white, Color3.fromRGB(255, 180, 210), 4)
make('BigBush', 4, 4, 3, 'plant', white, green, 1)
make('TulipBed', 4, 4, 1, 'plant', darkWood, red, 7)
make('SunflowerBed', 4, 4, 1, 'plant', darkWood, yellow, 7)
make('GardenRug', 6, 6, 1, 'rug', green, white, 3)
make('Ramp', 6, 6, 2, 'yard', blue, 20)
make('MarbleStairs', 4, 12, 10, 'stairs', white, 1)
make('RainbowStairs', 4, 12, 10, 'stairs', white, 2)
make('FloatingStairs', 4, 12, 10, 'stairs', lightWood, 3)
make('RopeLadder', 4, 4, 10, 'rope', wood, 1)
make('GlassLift', 4, 4, 10, 'lift', white, 1)
make('GoldLift', 4, 4, 10, 'lift', gold, 1)
make('JunkPile', 4, 4, 3, 'junk', grey, 1)
make('IftarTable', 6, 4, 3, 'tbl', wood, 1)
make('RamadanFanous', 2, 2, 4, 'lamp', Color3.fromRGB(255, 200, 80), 3)
make('CrescentGlow', 4, 1, 6, 'lamp', Color3.fromRGB(255, 230, 140), 5)
make('StarGarland', 4, 1, 6, 'lamp', gold, 10)
make('EidBalloons', 2, 2, 6, 'deco', gold, 7)
make('EidGifts', 2, 2, 4, 'deco', teal, 8)
make('RamadanMajlis', 8, 4, 3, 'sofa', Color3.fromRGB(30, 90, 70), 5)
make('Snowman', 4, 4, 6, 'yard', red, 15)
make('Sled', 2, 4, 2, 'yard', red, 20)
make('SnowTree', 6, 6, 12, 'plant', white, Color3.fromRGB(235, 245, 255), 4)
make('IceLamp', 2, 2, 3, 'lamp', Color3.fromRGB(170, 230, 255), 9)
make('CocoaCart', 4, 4, 6, 'yard', Color3.fromRGB(140, 90, 60), 21)
make('WinterRug', 6, 6, 1, 'rug', Color3.fromRGB(170, 210, 255), white, 2)
make('Pumpkin', 2, 2, 2, 'yard', orange, 16)
make('BigPumpkin', 4, 4, 4, 'yard', orange, 16)
make('LeafPile', 4, 4, 1, 'yard', orange, 17)
make('Scarecrow', 4, 2, 6, 'yard', blue, 18)
make('HayBale', 4, 2, 2, 'yard', red, 19)
make('MapleTree', 6, 6, 12, 'plant', white, Color3.fromRGB(230, 110, 40), 4)
make('KiteDisplay', 4, 1, 6, 'deco', red, 7)
make('TulipArch', 6, 2, 8, 'yard', white, 11)
make('SpringBed', 4, 4, 1, 'plant', darkWood, Color3.fromRGB(255, 150, 220), 7)
make('BlossomPot', 2, 2, 2, 'plant', white, Color3.fromRGB(255, 190, 220), 3)
make('BunnyStatue', 2, 2, 3, 'toy', white, 1)
make('NestBox', 2, 2, 6, 'yard', mint, 14)
make('PoolFloat', 4, 4, 1, 'yard', pink, 13)
make('Surfboards', 4, 2, 6, 'yard', blue, 22)
make('Sandcastle', 4, 4, 3, 'yard', yellow, 23)
make('IceCreamCart', 4, 4, 6, 'yard', pink, 21)
make('BeachChair', 2, 4, 3, 'chair', yellow, 1)
make('SummerBall', 4, 4, 4, 'yard', white, 24)
print('Furniture v5 built!', #folder:GetChildren())
