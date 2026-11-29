local SG = game:GetService('StarterGui')

local SCREEN = Vector2.new(1100, 662)

local hud = SG.HUD
local source = hud.BuildBar.ColourPanel
local old = hud:FindFirstChild('PlaceColour')

if old then
	old.Parent = game:GetService('ServerStorage')
end

local panel = source:Clone()
local ref = source:GetAttribute('RefSize') :: Vector2

panel.Name = 'PlaceColour'
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.fromScale(0.5, 0.985)
panel.Size = UDim2.fromScale(ref.X / SCREEN.X, ref.Y / SCREEN.Y)
panel.Visible = false

local shape = panel:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
shape.AspectRatio = ref.X / ref.Y
shape.Parent = panel

local inner = panel.Inner
inner.Main.Modes.Visible = false
inner.Title.Text = 'PICK A COLOUR!'

for _, child in inner.Main.Palette:GetChildren() do
	if child:IsA('GuiObject') and child.Name ~= 'Swatch' then
		child:Destroy()
	end
end

panel.Parent = hud
