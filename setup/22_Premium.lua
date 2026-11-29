local RPS = game:GetService('ReplicatedStorage')

local assets = RPS.Assets.Furniture

local GOLD = Color3.fromRGB(232, 182, 52)
local VELVET = Color3.fromRGB(112, 40, 150)
local MARBLE = Color3.fromRGB(245, 242, 236)
local HAT = Color3.fromRGB(255, 196, 40)

local ITEMS = {
	{'RoyalSofa', 'Sofa', 'Royal'},
	{'RoyalThrone', 'Armchair', 'Royal'},
	{'RoyalBed', 'CanopyBed', 'Royal'},
	{'RoyalChandelier', 'Chandelier', 'Gold'},
	{'RoyalDining', 'DiningTable', 'Marble'},
	{'RoyalRug', 'Rug', 'Royal'},
	{'RoyalTub', 'ClawTub', 'Marble'},
	{'RoyalFountain', 'Fountain', 'Marble'},
	{'RoyalWardrobe', 'MirrorWardrobe', 'Royal'},
	{'RoyalVase', 'GoldVase', 'Royal'},
	{'GoldenDuck', 'Duck', 'Gold'},
	{'VipHotTub', 'HotTub', 'Gold'},
	{'GoldenBunny', 'BunnyStatue', 'Gold'},
	{'VipPoolTable', 'PoolTable', 'Royal'},
	{'BuilderGnome', 'GardenGnome', 'Builder'},
	{'StreakTrophy', 'GoldTrophy', 'Royal'}
}

local function paint(Part: BasePart, Color: Color3, Material: Enum.Material, Shine: number)
	Part.Color = Color
	Part.Material = Material
	Part.Reflectance = Shine

	for _, child in Part:GetChildren() do
		if child:IsA('SurfaceAppearance') or child:IsA('Texture') or child:IsA('Decal') then
			child:Destroy()
		end
	end
end

local made, missing = 0, {}

for _, entry in ITEMS do
	local id, base, mode = entry[1], entry[2], entry[3]
	local source = assets:FindFirstChild(base)

	if not source then
		table.insert(missing, base)
		continue
	end

	local old = assets:FindFirstChild(id)

	if old then
		old:Destroy()
	end

	local model = source:Clone()
	model.Name = id

	local parts = {}

	for _, part in model:GetDescendants() do
		if part:IsA('BasePart') and part.Name ~= 'Hitbox' and part.Transparency < 0.5 and part.Material ~= Enum.Material.Glass and part.Material ~= Enum.Material.Neon and part.Material ~= Enum.Material.ForceField then
			table.insert(parts, part)
		end
	end

	table.sort(parts, function(A, B)
		return A.Size.X * A.Size.Y * A.Size.Z > B.Size.X * B.Size.Y * B.Size.Z
	end)

	local half = math.ceil(#parts / 2)
	local top: BasePart? = nil

	for index, part in parts do
		if mode == 'Gold' then
			paint(part, GOLD, Enum.Material.SmoothPlastic, 0.22)
		elseif mode == 'Royal' then
			if index <= half then
				paint(part, VELVET, Enum.Material.Fabric, 0)
			else
				paint(part, GOLD, Enum.Material.SmoothPlastic, 0.22)
			end
		elseif mode == 'Marble' then
			if index <= half then
				paint(part, MARBLE, Enum.Material.Marble, 0.05)
			else
				paint(part, GOLD, Enum.Material.SmoothPlastic, 0.22)
			end
		end

		if not top or part.Position.Y > top.Position.Y then
			top = part
		end
	end

	if mode == 'Builder' and top then
		paint(top, HAT, Enum.Material.SmoothPlastic, 0.1)
	end

	model.Parent = assets
	made += 1
end

print('PREMIUM', made, table.concat(missing, ' '))
