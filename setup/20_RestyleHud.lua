local RPS = game:GetService('ReplicatedStorage')
local INT = require(RPS.Modules.Utils.InterfaceUtils:Clone())
local THEME = require(RPS.Modules.Configs.ThemeConfigs:Clone())
local ICONS = require(RPS.Modules.Configs.IconConfigs:Clone())
local hud = game.StarterGui.HUD

local EMOJI = {
	[0x1F528] = 'Hammer', [0x1F6CB] = 'Sofa', [0x1F4CB] = 'Clipboard', [0x1F3E0] = 'House', [0x1F511] = 'Key', [0x1F4B5] = 'Cash',
	[0x1F4A1] = 'Bulb', [0x1F3A5] = 'Camera', [0x1F504] = 'Turn', [0x21AA] = 'Spin', [0x270B] = 'Hand', [0x2B50] = 'Star',
	[0x1F9F1] = 'Wall', [0x1F7EB] = 'Floor', [0x1F6AA] = 'Door', [0x1F5BC] = 'Window', [0x1F3A8] = 'Paint', [0x1F4A5] = 'Bulldoze',
	[0x1F50D] = 'Search', [0x1F381] = 'Gift'
}

local function emoji(Text: string): string?
	if Text == '' or string.byte(Text, 1) < 128 then
		return nil
	end

	local ok, code = pcall(utf8.codepoint, Text, 1)

	return if ok then EMOJI[code] else nil
end

local function remap(Color)
	local best, dist = nil, 0.12

	for _, entry in THEME.Remap do
		local d = math.abs(entry.From.R - Color.R) + math.abs(entry.From.G - Color.G) + math.abs(entry.From.B - Color.B)

		if d < dist then
			best, dist = THEME.Colors[entry.To], d
		end
	end

	return best or Color
end

local skinned, icons, panels = 0, 0, 0

for _, object in hud:GetDescendants() do
	if object:IsA('GuiObject') and object:FindFirstChild('Lip') and object:FindFirstChild('Gloss') then
		local corner = object:FindFirstChildOfClass('UICorner')
		local radius = if corner and corner.CornerRadius.Scale == 0 then corner.CornerRadius.Offset else 20
		local lip = (object :: any).Lip.Size.Y.Offset

		INT.Skin(object, remap(object.BackgroundColor3), radius, math.clamp(lip, 6, 20))
		skinned += 1
	end
end

for _, object in hud:GetDescendants() do
	if object:IsA('TextLabel') then
		local name = emoji(object.Text)

		if object.Parent and object.Parent.Name == 'Roof' and name then
			name = 'Roof'
		end

		if name then
			object.Text = ''

			local old = object:FindFirstChild('Art')

			if old then
				old:Destroy()
			end

			INT.Icon(object, name, UDim2.fromScale(1.15, 1.15), UDim2.fromScale(-0.075, -0.075))
			icons += 1
		elseif object.Text == 'X' and object.Parent and object.Parent.Name == 'Close' then
			object.Text = ''
			INT.Icon(object, 'Close', UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.19, 0.17))
			icons += 1
		end
	end
end

for _, name in {'Catalogue', 'Jobs'} do
	local panel = hud:FindFirstChild(name)

	if panel then
		panel.BackgroundColor3 = THEME.Cream

		local gradient = panel:FindFirstChildOfClass('UIGradient') or Instance.new('UIGradient')
		gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(236, 222, 200))
		gradient.Rotation = 90
		gradient.Parent = panel

		local pattern = panel:FindFirstChild('Pattern') or Instance.new('ImageLabel')
		pattern.Name = 'Pattern'
		pattern.AnchorPoint = Vector2.new(0.5, 0.5)
		pattern.Position = UDim2.fromScale(0.5, 0.5)
		pattern.Size = UDim2.new(1, -40, 1, -40)
		pattern.BackgroundTransparency = 1
		pattern.Image = ICONS.Dots
		pattern.ImageColor3 = THEME.Colors.Plum
		pattern.ImageTransparency = 0.93
		pattern.ScaleType = Enum.ScaleType.Tile
		pattern.TileSize = UDim2.fromOffset(28, 28)
		pattern.ZIndex = panel.ZIndex
		pattern.Parent = panel

		for _, child in panel:GetChildren() do
			if child:IsA('GuiObject') and child ~= pattern and child.ZIndex <= panel.ZIndex then
				child.ZIndex = panel.ZIndex + 1
			end
		end

		panels += 1
	end
end

print('RESTYLE', skinned, icons, panels)
