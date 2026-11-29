local WKS = game:GetService('Workspace')
local SSG = game:GetService('ServerStorage')

local M = Enum.Material
local spawn = WKS.Map.Spawn
local archive = SSG:FindFirstChild('Archive') or Instance.new('Folder')
archive.Name = 'Archive'
archive.Parent = SSG

local CREAM = Color3.fromRGB(246, 236, 214)
local PEACH = Color3.fromRGB(244, 206, 178)
local PINK = Color3.fromRGB(240, 150, 180)
local ROSE = Color3.fromRGB(226, 120, 150)
local GOLD = Color3.fromRGB(255, 214, 90)
local BRICK = Color3.fromRGB(214, 140, 112)
local STONE = Color3.fromRGB(196, 208, 228)
local WATER = Color3.fromRGB(56, 150, 235)
local IRON = Color3.fromRGB(52, 48, 66)
local WARM = Color3.fromRGB(255, 226, 170)
local INK = Color3.fromRGB(42, 30, 63)
local TOP = 1

local old = spawn:FindFirstChild('SpawnLocation')

if old then
	old.Parent = archive
end

local oldPlaza = spawn:FindFirstChild('Plaza')

if oldPlaza then
	oldPlaza:Destroy()
end

local plaza = Instance.new('Model')
plaza.Name = 'Plaza'
plaza.Parent = spawn

local function part(Parent: Instance, Props: {[string]: any}): Part
	local new = Instance.new('Part')
	new.Anchored = true
	new.CanTouch = false
	new.TopSurface = Enum.SurfaceType.Smooth
	new.BottomSurface = Enum.SurfaceType.Smooth
	new.Material = M.SmoothPlastic

	for key, value in Props do
		(new :: any)[key] = value
	end

	new.Parent = Parent

	return new
end

local function disc(Parent: Instance, Name: string, Diameter: number, Height: number, Y: number, Color: Color3, Material: Enum.Material?, X: number?, Z: number?): Part
	return part(Parent, {
		Name = Name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(Height, Diameter, Diameter),
		CFrame = CFrame.new(X or 0, Y + Height / 2, Z or 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color,
		Material = Material or M.SmoothPlastic
	})
end

local ground = Instance.new('Model')
ground.Name = 'Ground'
ground.Parent = plaza

disc(ground, 'Rim', 33, 0.16, TOP, ROSE)
disc(ground, 'Circle', 30, 0.2, TOP, PEACH)

for index = 0, 7 do
	local angle = index * math.pi / 4
	local tile = part(ground, {
		Name = 'Ray',
		Size = Vector3.new(1.2, 0.22, 7),
		CFrame = CFrame.new(0, TOP + 0.11, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -11.5),
		Color = PINK
	})
	tile.Material = M.SmoothPlastic
end

for index = 0, 3 do
	local angle = index * math.pi / 2

	part(ground, {
		Name = 'Path',
		Size = Vector3.new(12, 0.18, 17.5),
		CFrame = CFrame.new(0, TOP + 0.09, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -23.5),
		Color = BRICK,
		Material = M.Brick
	})

	for _, side in {-1, 1} do
		part(ground, {
			Name = 'Edge',
			Size = Vector3.new(0.8, 0.24, 17.5),
			CFrame = CFrame.new(0, TOP + 0.12, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(side * 6.4, 0, -23.5),
			Color = CREAM
		})
	end
end

local fountain = Instance.new('Model')
fountain.Name = 'Fountain'
fountain.Parent = plaza

disc(fountain, 'Step', 17, 0.6, TOP, STONE, M.Slate)
disc(fountain, 'Basin', 14, 2, TOP + 0.6, STONE, M.Slate)
disc(fountain, 'Water', 12.6, 0.4, TOP + 2.3, WATER, M.Glass).Transparency = 0.1
disc(fountain, 'Column', 2.4, 4.2, TOP + 2.6, STONE, M.Slate)
disc(fountain, 'Bowl', 6.4, 0.8, TOP + 6.4, PINK)
disc(fountain, 'BowlRim', 6.8, 0.3, TOP + 6.8, GOLD)
disc(fountain, 'BowlWater', 5.8, 0.3, TOP + 7.25, WATER, M.Glass).Transparency = 0.1

for index = 0, 23 do
	part(fountain, {
		Name = 'Lip',
		Size = Vector3.new(0.8, 0.45, 1.95),
		CFrame = CFrame.new(0, TOP + 2.82, 0) * CFrame.Angles(0, index * math.pi / 12, 0) * CFrame.new(0, 0, -6.95) * CFrame.Angles(0, math.pi / 2, 0),
		Color = PINK
	})
end
disc(fountain, 'Spout', 1, 1.6, TOP + 7.2, STONE, M.Slate)

local tip = part(fountain, {
	Name = 'Tip',
	Shape = Enum.PartType.Ball,
	Size = Vector3.one * 1.6,
	Position = Vector3.new(0, TOP + 9.2, 0),
	Color = GOLD,
	Material = M.SmoothPlastic
})

local spray = Instance.new('Attachment')
spray.Name = 'Spray'
spray.Position = Vector3.new(0, 0.6, 0)
spray.Parent = tip

local jet = Instance.new('ParticleEmitter')
jet.Name = 'Jet'
jet.Texture = 'rbxasset://textures/particles/sparkles_main.dds'
jet.Color = ColorSequence.new(Color3.fromRGB(200, 235, 255))
jet.LightEmission = 0.4
jet.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
jet.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.25)})
jet.Lifetime = NumberRange.new(1, 1.3)
jet.Speed = NumberRange.new(9, 11)
jet.SpreadAngle = Vector2.new(22, 22)
jet.Acceleration = Vector3.new(0, -22, 0)
jet.Rate = 70
jet.Parent = spray

for index = 0, 3 do
	local angle = index * math.pi / 2 + math.pi / 4
	local spout = Instance.new('Attachment')
	spout.Name = 'Fall'
	spout.CFrame = CFrame.Angles(0, angle, 0) * CFrame.new(0, -1.9, -2.9)
	spout.Parent = tip

	local fall = jet:Clone()
	fall.Name = 'Fall'
	fall.Rate = 30
	fall.Speed = NumberRange.new(1, 2)
	fall.SpreadAngle = Vector2.new(10, 10)
	fall.Lifetime = NumberRange.new(0.4, 0.5)
	fall.EmissionDirection = Enum.NormalId.Bottom
	fall.Parent = spout
end

local mist = Instance.new('Attachment')
mist.Name = 'Mist'
mist.Parent = fountain:FindFirstChild('Water')

local ripple = jet:Clone()
ripple.Name = 'Ripple'
ripple.Rate = 14
ripple.Speed = NumberRange.new(0.5, 1)
ripple.SpreadAngle = Vector2.new(180, 180)
ripple.Acceleration = Vector3.zero
ripple.Lifetime = NumberRange.new(1.2, 1.6)
ripple.Size = NumberSequence.new(0.35)
ripple.Parent = mist

local glow = Instance.new('PointLight')
glow.Color = WATER
glow.Range = 14
glow.Brightness = 0.25
glow.Parent = tip

local title = part(fountain, {
	Name = 'Title',
	Size = Vector3.new(1, 1, 1),
	Position = Vector3.new(0, TOP + 18, 0),
	Transparency = 1,
	CanCollide = false,
	CanQuery = false
})

local board = Instance.new('BillboardGui')
board.Name = 'Board'
board.Size = UDim2.fromScale(26, 7)
board.LightInfluence = 0
board.MaxDistance = 160
board.Parent = title

local function word(Text: string, Y: number, Height: number, Color: Color3, Stroke: number)
	local label = Instance.new('TextLabel')
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, Y)
	label.Size = UDim2.fromScale(1, Height)
	label.Font = Enum.Font.LuckiestGuy
	label.TextScaled = true
	label.Text = Text
	label.TextColor3 = Color

	local line = Instance.new('UIStroke')
	line.Color = INK
	line.Thickness = Stroke
	line.Parent = label

	label.Parent = board
end

word('DESIGN A HOUSE', 0, 0.68, Color3.fromRGB(255, 214, 72), 4)
word('BUILD IT. SELL IT. RENT IT.', 0.68, 0.32, Color3.new(1, 1, 1), 2.5)

local lamps = Instance.new('Model')
lamps.Name = 'Lamps'
lamps.Parent = plaza

for index = 0, 3 do
	local angle = index * math.pi / 2

	for _, side in {-1, 1} do
		local base = CFrame.new(0, TOP, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(side * 8, 0, -17)
		local lamp = Instance.new('Model')
		lamp.Name = 'Lamp'
		lamp.Parent = lamps

		part(lamp, {Name = 'Foot', Size = Vector3.new(1.4, 0.6, 1.4), CFrame = base * CFrame.new(0, 0.3, 0), Color = IRON, Material = M.Metal})
		part(lamp, {Name = 'Pole', Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, 0.5, 0.5), CFrame = base * CFrame.new(0, 4.6, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = IRON, Material = M.Metal})
		part(lamp, {Name = 'Cap', Size = Vector3.new(1.6, 0.3, 1.6), CFrame = base * CFrame.new(0, 10.1, 0), Color = IRON, Material = M.Metal})

		local bulb = part(lamp, {Name = 'Bulb', Shape = Enum.PartType.Ball, Size = Vector3.one * 1.5, CFrame = base * CFrame.new(0, 9.2, 0), Color = WARM, Material = M.Neon})
		local light = Instance.new('PointLight')
		light.Color = WARM
		light.Range = 16
		light.Brightness = 0.4
		light.Shadows = false
		light.Parent = bulb
	end
end

local beds = Instance.new('Model')
beds.Name = 'Beds'
beds.Parent = plaza

local FLOWERS = {Color3.fromRGB(255, 110, 150), Color3.fromRGB(255, 200, 70), Color3.fromRGB(180, 120, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 140, 80)}
local rng = Random.new(28)

for index = 0, 3 do
	local angle = index * math.pi / 2 + math.pi / 4
	local center = CFrame.new(0, TOP, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -11.8)
	local bed = Instance.new('Model')
	bed.Name = 'Bed'
	bed.Parent = beds

	part(bed, {Name = 'Border', Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.7, 5.6, 5.6), CFrame = center * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = STONE, Material = M.Slate})
	part(bed, {Name = 'Soil', Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.75, 4.8, 4.8), CFrame = center * CFrame.new(0, 0.38, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(96, 168, 74), Material = M.Grass})

	for _ = 1, 9 do
		local spin = rng:NextNumber(0, math.pi * 2)
		local distance = rng:NextNumber(0, 1.8)
		local spot = center * CFrame.new(math.cos(spin) * distance, 0, math.sin(spin) * distance)
		local height = rng:NextNumber(0.9, 1.5)

		part(bed, {Name = 'Stem', Size = Vector3.new(0.15, height, 0.15), CFrame = spot * CFrame.new(0, 0.75 + height / 2, 0), Color = Color3.fromRGB(70, 150, 60), CanCollide = false})
		part(bed, {Name = 'Bloom', Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(0.6, 0.85), CFrame = spot * CFrame.new(0, 0.75 + height, 0), Color = FLOWERS[rng:NextInteger(1, #FLOWERS)], CanCollide = false})
	end
end

local points = Instance.new('Model')
points.Name = 'SpawnPoints'
points.Parent = plaza

for index = 0, 3 do
	local angle = index * math.pi / 2
	local point = Instance.new('SpawnLocation')
	point.Name = 'SpawnPoint'
	point.Anchored = true
	point.CanCollide = false
	point.CanQuery = false
	point.CanTouch = true
	point.Transparency = 1
	point.Neutral = true
	point.Duration = 0
	point.Size = Vector3.new(5, 1, 5)
	point.CFrame = CFrame.new(0, TOP - 0.4, 0) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -12)
	point.Parent = points

	for _, decal in point:GetChildren() do
		if decal:IsA('Decal') then
			decal:Destroy()
		end
	end
end

print('plaza done', #plaza:GetDescendants())
