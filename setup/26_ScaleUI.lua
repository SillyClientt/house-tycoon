local SGI = game:GetService('StarterGui')
local SSG = game:GetService('ServerStorage')
local TXS = game:GetService('TextService')

local BASE = Vector2.new(1100, 720)
local INSET = 58
local MAX_GROW = 1.6
local SKIP = {Pointer = true}
local TEXT = {TextLabel = true, TextButton = true, TextBox = true}

local backup = SSG:FindFirstChild('UIBackup') or Instance.new('Folder')
backup.Name = 'UIBackup'
backup.Parent = SSG

local counts = {objects = 0, text = 0, strokes = 0, corners = 0}

local function absolute(Value: UDim2, Parent: Vector2): Vector2
	return Vector2.new(Parent.X * Value.X.Scale + Value.X.Offset, Parent.Y * Value.Y.Scale + Value.Y.Offset)
end

local function ratio(A: number, B: number): number
	return if B == 0 then 0 else A / B
end

local function pickAnchor(Middle: number, Length: number): number
	local spot = ratio(Middle, Length)

	if spot > 0.4 and spot < 0.6 then
		return 0.5
	end

	return if spot < 0.5 then 0 else 1
end

local function fontSize(Object: GuiObject, Size: Vector2): number
	if not TEXT[Object.ClassName] then
		return 0
	end

	local text = Object :: TextLabel

	if not text.TextScaled then
		return text.TextSize
	end

	local limit = text:FindFirstChildOfClass('UITextSizeConstraint')
	local guess = Size.Y * 0.8

	return if limit then math.min(guess, limit.MaxTextSize) else guess
end

local function convertModifiers(Object: GuiObject, Size: Vector2)
	local short = math.max(math.min(Size.X, Size.Y), 1)
	local font = fontSize(Object, Size)

	for _, child in Object:GetChildren() do
		if child:IsA('UICorner') and child.CornerRadius.Offset ~= 0 then
			child.CornerRadius = UDim.new(child.CornerRadius.Scale + child.CornerRadius.Offset / short, 0)
			counts.corners += 1
		elseif child:IsA('UIStroke') and child.StrokeSizingMode == Enum.StrokeSizingMode.FixedSize then
			local onText = font > 0 and child.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual
			child.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			child.Thickness = child.Thickness / (if onText then math.max(font, 1) else short)
			counts.strokes += 1
		elseif child:IsA('UIPadding') then
			child.PaddingLeft = UDim.new(child.PaddingLeft.Scale + ratio(child.PaddingLeft.Offset, Size.X), 0)
			child.PaddingRight = UDim.new(child.PaddingRight.Scale + ratio(child.PaddingRight.Offset, Size.X), 0)
			child.PaddingTop = UDim.new(child.PaddingTop.Scale + ratio(child.PaddingTop.Offset, Size.Y), 0)
			child.PaddingBottom = UDim.new(child.PaddingBottom.Scale + ratio(child.PaddingBottom.Offset, Size.Y), 0)
		elseif child:IsA('UIScale') and child.Name ~= 'ScreenScale' then
			child.Scale = 1
		end
	end

end

local function convertLayouts(Object: GuiObject, Size: Vector2, Scrolling: boolean)
	for _, child in Object:GetChildren() do
		if child:IsA('UIListLayout') and not Scrolling then
			local along = if child.FillDirection == Enum.FillDirection.Vertical then Size.Y else Size.X
			child.Padding = UDim.new(child.Padding.Scale + ratio(child.Padding.Offset, along), 0)
		elseif child:IsA('UIGridLayout') then
			local cell = absolute(child.CellSize, Size)
			local gap = absolute(child.CellPadding, Size)

			if Scrolling and cell.X > 0 and cell.Y > 0 then
				child.CellSize = UDim2.new(ratio(cell.X, Size.X), 0, 0, 9999)
				child.CellPadding = UDim2.new(ratio(gap.X, Size.X), 0, 0, gap.Y)

				local shape = child:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
				shape.AspectRatio = ratio(cell.X, cell.Y)
				shape.Parent = child
			else
				child.CellSize = UDim2.fromScale(ratio(cell.X, Size.X), ratio(cell.Y, Size.Y))
				child.CellPadding = UDim2.fromScale(ratio(gap.X, Size.X), ratio(gap.Y, Size.Y))
			end
		end
	end

	if Object:IsA('ScrollingFrame') and Object.AutomaticCanvasSize == Enum.AutomaticSize.None then
		local canvas = absolute(Object.CanvasSize, Size)
		Object.CanvasSize = UDim2.fromScale(ratio(canvas.X, Size.X), ratio(canvas.Y, Size.Y))
	end
end

local function fitText(Object: GuiObject, Size: Vector2): Vector2
	if not TEXT[Object.ClassName] then
		return Size
	end

	local text = Object :: TextLabel
	local limit = text:FindFirstChildOfClass('UITextSizeConstraint')
	local font = if text.TextScaled then (if limit then limit.MaxTextSize else 0) else text.TextSize

	if not limit then
		limit = Instance.new('UITextSizeConstraint')
		limit.Parent = text
	end

	if not text.TextScaled then
		counts.text += 1
	end

	text.TextScaled = true

	if font <= 0 or font >= 100 then
		font = math.min(Size.Y * 0.8, 100)
		limit.MaxTextSize = 100
		limit.MinTextSize = 1
		return Size
	end

	limit.MinTextSize = 1

	local parent = text.Parent
	local loose = text:IsA('TextLabel') and text.AutomaticSize == Enum.AutomaticSize.None and not text:FindFirstChildWhichIsA('GuiObject')
		and not (parent and (parent:FindFirstChildOfClass('UIListLayout') or parent:FindFirstChildOfClass('UIGridLayout')))
	local ok, bounds = pcall(TXS.GetTextSize, TXS, text.Text, font, text.Font, Vector2.new(math.max(Size.X, 1), 10000))
	local single = ok and bounds.Y <= font * 1.4

	if single and loose and Size.Y > font * 1.3 and Size.Y < font * 2.1 then
		limit.MaxTextSize = math.ceil(font * MAX_GROW)
		return Vector2.new(Size.X, font * 1.15)
	elseif single and Size.Y <= font * 1.3 then
		limit.MaxTextSize = math.ceil(font * MAX_GROW)
	else
		limit.MaxTextSize = math.ceil(font * 1.25)
	end

	return Size
end

local function gridCell(Parent: Instance, ParentSize: Vector2): Vector2?
	local grid = Parent:FindFirstChildOfClass('UIGridLayout')

	if grid and Parent:GetAttribute('CellRef') then
		return Parent:GetAttribute('CellRef')
	end

	return nil
end

local function settle(Object: GuiObject)
	if Object.AutomaticSize == Enum.AutomaticSize.None then
		return
	end

	local height = 0

	if TEXT[Object.ClassName] then
		local text = Object :: TextLabel
		local ok, bounds = pcall(TXS.GetTextSize, TXS, text.Text, text.TextSize, text.Font, Vector2.new(math.max(text.Size.X.Offset, 50), 10000))
		height = if ok then bounds.Y + 4 else text.TextSize * 1.2
	else
		local layout = Object:FindFirstChildOfClass('UIListLayout')
		local padding = Object:FindFirstChildOfClass('UIPadding')
		local kids = {}

		for _, child in Object:GetChildren() do
			if child:IsA('GuiObject') and child.Visible then
				table.insert(kids, child)
			end
		end

		if #kids == 0 then
			for _, child in Object:GetChildren() do
				if child:IsA('GuiObject') then
					table.insert(kids, child)
				end
			end
		end

		for _, child in kids do
			settle(child)
		end

		if layout and layout.FillDirection == Enum.FillDirection.Vertical then
			for _, child in kids do
				height += child.Size.Y.Offset
			end

			height += layout.Padding.Offset * math.max(#kids - 1, 0)
		else
			for _, child in kids do
				height = math.max(height, child.Position.Y.Offset + child.Size.Y.Offset * (1 - child.AnchorPoint.Y))
			end
		end

		if padding then
			height += padding.PaddingTop.Offset + padding.PaddingBottom.Offset
		end
	end

	if height > 0 then
		Object.Size = UDim2.new(Object.Size.X.Scale, Object.Size.X.Offset, 0, math.max(Object.Size.Y.Offset, height))
		Object.AutomaticSize = Enum.AutomaticSize.None
	end
end

local function convert(Object: GuiObject, ParentSize: Vector2, Top: boolean, InScroll: boolean)
	settle(Object)

	local size = absolute(Object.Size, ParentSize)
	local cell = gridCell(Object.Parent :: Instance, ParentSize)

	if cell then
		size = cell
	end

	local fitted = if cell then size else fitText(Object, size)
	local shift = Vector2.new(0, (size.Y - fitted.Y) / 2)

	if cell then
		fitText(Object, size)
	end

	Object:SetAttribute('RefSize', fitted)
	counts.objects += 1

	if not cell then
		local original = size
		size = fitted
		if Top then
			local corner = absolute(Object.Position, ParentSize) - Object.AnchorPoint * original + shift
			local middle = corner + size / 2
			local anchor = Vector2.new(pickAnchor(middle.X, ParentSize.X), pickAnchor(middle.Y, ParentSize.Y))
			local spot = corner + anchor * size
			local fills = (size.X >= ParentSize.X * 0.9 and size.Y >= ParentSize.Y * 0.9) or size.X <= 0 or size.Y <= 0

			Object.AnchorPoint = anchor
			Object.Position = UDim2.fromScale(ratio(spot.X, ParentSize.X), ratio(spot.Y, ParentSize.Y))
			Object.Size = UDim2.fromScale(ratio(size.X, ParentSize.X), ratio(size.Y, ParentSize.Y))

			if not fills and not Object:FindFirstChildOfClass('UIAspectRatioConstraint') then
				local shape = Instance.new('UIAspectRatioConstraint')
				shape.AspectRatio = ratio(size.X, size.Y)
				shape.Parent = Object
			end
		elseif InScroll and size.X > 0 and size.Y > 0 then
			local spot = absolute(Object.Position, ParentSize)
			Object.Position = UDim2.fromScale(ratio(spot.X, ParentSize.X), ratio(spot.Y, ParentSize.Y))
			Object.Size = UDim2.new(ratio(size.X, ParentSize.X), 0, 0, 0)

			local shape = Object:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
			shape.AspectRatio = ratio(size.X, size.Y)
			shape.AspectType = Enum.AspectType.ScaleWithParentSize
			shape.DominantAxis = Enum.DominantAxis.Width
			shape.Parent = Object
		else
			local spot = absolute(Object.Position, ParentSize) - Object.AnchorPoint * original + shift + Object.AnchorPoint * size
			Object.Position = UDim2.fromScale(ratio(spot.X, ParentSize.X), ratio(spot.Y, ParentSize.Y))
			Object.Size = UDim2.fromScale(ratio(size.X, ParentSize.X), ratio(size.Y, ParentSize.Y))
		end
	end

	local grid = Object:FindFirstChildOfClass('UIGridLayout')

	if grid then
		Object:SetAttribute('CellRef', absolute(grid.CellSize, size))
	end

	local scrolling = Object:IsA('ScrollingFrame')

	convertLayouts(Object, size, scrolling)
	convertModifiers(Object, size)

	for _, child in Object:GetChildren() do
		if child:IsA('GuiObject') then
			convert(child, size, false, scrolling)
		end
	end

	Object:SetAttribute('CellRef', nil)
end

for _, gui in SGI:GetChildren() do
	if gui:IsA('ScreenGui') and not SKIP[gui.Name] and not gui:GetAttribute('Scaled') then
		if not backup:FindFirstChild(gui.Name) then
			gui:Clone().Parent = backup
		end

		local screen = Vector2.new(BASE.X, BASE.Y - (if gui.IgnoreGuiInset then 0 else INSET))
		local old = gui:FindFirstChild('ScreenScale')

		if old then
			old:Destroy()
		end

		for _, child in gui:GetChildren() do
			if child:IsA('GuiObject') then
				convert(child, screen, true, false)
			end
		end

		gui:SetAttribute('Scaled', true)
	end
end

print('SCALEUI', counts.objects, counts.text, counts.strokes, counts.corners)
