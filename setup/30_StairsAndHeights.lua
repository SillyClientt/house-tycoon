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
local steel = Color3.fromRGB(200, 205, 215)
local wood = Color3.fromRGB(165, 110, 65)
local lightWood = Color3.fromRGB(215, 170, 115)
local darkWood = Color3.fromRGB(90, 55, 35)
local stone = Color3.fromRGB(175, 170, 165)
local glassBlue = Color3.fromRGB(190, 225, 255)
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

local hud = game:GetService('StarterGui').HUD
local bar = hud.BuildBar
local mirror = bar.Mirror

if not bar:FindFirstChild('Height') then
	local height = mirror:Clone()
	height.Name = 'Height'
	height.Position = UDim2.new(1 - mirror.Size.X.Scale - 0.012, 0, mirror.Position.Y.Scale, 0)
	height.Visible = false;
	(height:FindFirstChild('Label') :: TextLabel).Text = 'HEIGHT: FULL'
	height.Parent = bar
end

local panel = game:GetService('StarterGui').HouseTools.Panel

if not panel:FindFirstChild('Ceiling') then
	local grow = 5 / 4
	local ratio = panel:FindFirstChildOfClass('UIAspectRatioConstraint')

	panel.Size = UDim2.new(panel.Size.X.Scale * grow, 0, panel.Size.Y.Scale, 0)

	if ratio then
		ratio.AspectRatio *= grow
	end

	for _, child in panel:GetChildren() do
		if child:IsA('GuiObject') then
			child.Size = UDim2.new(child.Size.X.Scale / grow, 0, child.Size.Y.Scale, 0)
		end
	end

	local ceiling = panel.Light:Clone()
	ceiling.Name = 'Ceiling'
	ceiling.LayoutOrder = 4;
	(ceiling:FindFirstChild('Label') :: TextLabel).Text = 'CEILING: 10'
	ceiling.Parent = panel
	panel.Legend.LayoutOrder = 5
end
