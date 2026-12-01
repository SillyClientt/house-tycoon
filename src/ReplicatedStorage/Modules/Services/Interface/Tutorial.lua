--!strict
local Tutorial = {}

local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local BRD_Client = require(RPS.Modules.Services.BoardService.BoardServiceClient)
local FRN_Client = require(RPS.Modules.Services.FurnitureService.FurnitureServiceClient)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local LAYOUT = require(script.Parent.Layout)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local DONE = TUT_CONFIGS.Done
local TOOLS = {'Wall', 'Floor', 'Door', 'Window', 'Roof', 'Paint', 'Colour', 'Bulldoze'}
local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
local PAD = 6
local GHOST = Color3.fromRGB(255, 214, 50)

type Plan = {
	Hint: string,
	Gui: GuiObject?,
	Surface: GuiObject?,
	Tap: Vector3?,
	Drag: {Vector3}?,
	Ghosts: {{CFrame: CFrame, Size: Vector3}}?
}

local gui: ScreenGui
local card: Frame
local focus: Frame
local focusCorner: UICorner
local finger: ImageLabel
local tour: Frame
local hud: ScreenGui
local menu: Instance
local tools: Instance
local buildBar: GuiObject
local catalogue: GuiObject
local pills: ScreenGui

local wanted: {[GuiObject]: boolean} = {}
local locked: {[GuiObject]: boolean} = {}
local ghosts: {BasePart} = {}
local current: Plan? = nil
local touring = false
local cardWanted = false
local cardSize: UDim2

local function getStep(): number?
	local step = plr:GetAttribute('TutorialStep')

	return if typeof(step) == 'number' then step else nil
end

local function stepIndex(Id: string): number
	for index, step in TUT_CONFIGS.Steps do
		if step.Id == Id then
			return index
		end
	end

	return DONE
end

local function setLocked(Object: GuiObject, Locked: boolean)
	if wanted[Object] == nil then
		wanted[Object] = Object.Visible

		Object:GetPropertyChangedSignal('Visible'):Connect(function()
			if locked[Object] then
				if Object.Visible then
					wanted[Object] = true
					Object.Visible = false
				end
			else
				wanted[Object] = Object.Visible
			end
		end)
	end

	if locked[Object] == Locked then
		return
	end

	locked[Object] = Locked

	if Locked then
		local was = Object.Visible
		Object.Visible = false
		wanted[Object] = was
	else
		Object.Visible = wanted[Object] == true
		INT_UTILS.Pop(Object)
	end
end

local function getTool(Name: string): GuiObject?
	return tools:FindFirstChild(Name) :: GuiObject?
end

local function allowedTools(Step: number): {[string]: boolean}
	local allowed = {}

	for index = 1, math.min(Step, #TUT_CONFIGS.Steps) do
		for _, name in TUT_CONFIGS.Tools[TUT_CONFIGS.Steps[index].Id] or {} do
			allowed[name] = true
		end
	end

	if Step == DONE then
		for _, name in TOOLS do
			allowed[name] = true
		end
	end

	return allowed
end

local function applyLocks(Step: number)
	local done = Step == DONE

	for name, stepId in TUT_CONFIGS.Menu do
		local button = menu:FindFirstChild(name)

		if button and button:IsA('GuiObject') then
			setLocked(button, not done and Step < stepIndex(stepId))
		end
	end

	local jobs = menu:FindFirstChild('Jobs')

	if jobs and jobs:IsA('GuiObject') then
		setLocked(jobs, not done)
	end

	for _, child in INT_UTILS.GetColumn():GetChildren() do
		if child:IsA('GuiObject') then
			setLocked(child, not done)
		end
	end

	local allowed = allowedTools(Step)

	for _, name in TOOLS do
		local tool = getTool(name)

		if tool then
			setLocked(tool, not allowed[name])
		end
	end

	for _, name in TUT_CONFIGS.Windows do
		local holder = plrGui:FindFirstChild(name)
		local window = holder and holder:FindFirstChild('Window')

		if window and window:IsA('GuiObject') then
			setLocked(window, not done or touring)
		end
	end
end

local function getLot(): Instance?
	local lots = PLT_Client:GetLots()

	for _, lot in lots do
		if lot:GetAttribute('JobType') then
			return lot
		end
	end

	return lots[1]
end

local function point(Lot: Instance, X: number, Z: number, Y: number): Vector3
	return GRD_UTILS.ToWorld(Lot, Vector3.new(X * CELL - HALF, Y, Z * CELL - HALF)).Position
end

local rooms: {[Instance]: Vector2} = {}
local buildSince = 0

local function screenRect(Camera: Camera, Root: BasePart): (Vector2, Vector2)
	local low = Vector2.new(math.huge, math.huge)
	local high = Vector2.new(-math.huge, -math.huge)
	local parts: {Instance} = Root:GetDescendants()

	table.insert(parts, Root)

	for _, part in parts do
		if part:IsA('BasePart') then
			local half = part.Size / 2

			for _, sign in {Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1), Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1)} do
				local spot = Camera:WorldToViewportPoint(part.CFrame * (half * sign))

				low = Vector2.new(math.min(low.X, spot.X), math.min(low.Y, spot.Y))
				high = Vector2.new(math.max(high.X, spot.X), math.max(high.Y, spot.Y))
			end
		end
	end

	return low - Vector2.new(30, 30), high + Vector2.new(30, 30)
end

local function pickCorner(Lot: Instance): Vector2?
	local camera = WKS.CurrentCamera
	local board = Lot:FindFirstChild('Board') :: BasePart?

	if BLD_Client:GetMode() == 'None' then
		buildSince = 0

		return nil
	elseif buildSince == 0 then
		buildSince = os.clock()
	end

	if not camera or not board or os.clock() - buildSince < 1.5 then
		return nil
	end

	local view = camera.ViewportSize
	local top = view.Y * 0.12
	local bottom = if buildBar.Visible then buildBar.AbsolutePosition.Y - 40 else view.Y * 0.7
	local low, high = screenRect(camera, board)
	local bounds = GRD_UTILS.GetBounds(Lot)
	local best: Vector2? = nil
	local bestScore = -math.huge

	for x = bounds.X0 + 1, bounds.X1 - 3 do
		for z = bounds.Z0 + 1, bounds.Z1 - 3 do
			local miss = 0
			local middle = Vector2.zero

			for _, offset in {Vector2.new(0, 0), Vector2.new(2, 0), Vector2.new(0, 2), Vector2.new(2, 2)} do
				local spot = camera:WorldToViewportPoint(point(Lot, x + offset.X, z + offset.Y, 0))
				local inside = math.min(spot.X - low.X, high.X - spot.X, spot.Y - low.Y, high.Y - spot.Y)

				miss += math.max(0, inside) * 2 + math.max(0, top - spot.Y) + math.max(0, spot.Y - bottom)
				miss += math.max(0, 40 - spot.X) + math.max(0, spot.X - (view.X - 40))
				middle += Vector2.new(spot.X, spot.Y) / 4
			end

			local score = -miss * 10 - (middle - Vector2.new(view.X / 2, (top + bottom) / 2)).Magnitude

			if score > bestScore then
				bestScore = score
				best = Vector2.new(x, z)
			end
		end
	end

	return best
end

local function getRoomCorner(Lot: Instance): (number, number)
	local saved = rooms[Lot]

	if not saved then
		saved = pickCorner(Lot)

		if saved then
			rooms[Lot] = saved
		end
	end

	if saved then
		return saved.X, saved.Y
	end

	local bounds = GRD_UTILS.GetBounds(Lot)

	return bounds.X0 + 2, bounds.Z0 + (bounds.Z1 - bounds.Z0) // 2 - 1
end

local function getSides(Lot: Instance): {{Edges: {string}, From: Vector2, To: Vector2}}
	local x, z = getRoomCorner(Lot)
	local sides = {
		{Edges = {'H_'..x..'_'..z, 'H_'..(x + 1)..'_'..z}, From = Vector2.new(x, z), To = Vector2.new(x + 2, z)},
		{Edges = {'V_'..(x + 2)..'_'..z, 'V_'..(x + 2)..'_'..(z + 1)}, From = Vector2.new(x + 2, z), To = Vector2.new(x + 2, z + 2)},
		{Edges = {'H_'..x..'_'..(z + 2), 'H_'..(x + 1)..'_'..(z + 2)}, From = Vector2.new(x + 2, z + 2), To = Vector2.new(x, z + 2)},
		{Edges = {'V_'..x..'_'..z, 'V_'..x..'_'..(z + 1)}, From = Vector2.new(x, z + 2), To = Vector2.new(x, z)}
	}
	local camera = WKS.CurrentCamera

	if camera then
		local eye = camera.CFrame.Position
		local far: {[any]: number} = {}

		for _, side in sides do
			local middle = (side.From + side.To) / 2

			far[side] = (point(Lot, middle.X, middle.Y, 0) - eye).Magnitude
		end

		table.sort(sides, function(A, B)
			return far[A] > far[B]
		end)
	end

	return sides
end

local function edgeGhost(Lot: Instance, Key: string): {CFrame: CFrame, Size: Vector3}
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)
	local height = 1.5

	return {
		CFrame = GRD_UTILS.GetEdgeCFrame(Lot, dir :: string, x, z, height),
		Size = Vector3.new(CELL, height, BLD_CONFIGS.WallThickness + 0.3)
	}
end

local function findRoom(Lot: Instance): {string}?
	local x, z = getRoomCorner(Lot)
	local room = BLD_UTILS.FindRoom(Lot, x, z)

	if room then
		return room
	end

	local bounds = GRD_UTILS.GetBounds(Lot)

	for cx = bounds.X0, bounds.X1 - 1 do
		for cz = bounds.Z0, bounds.Z1 - 1 do
			if BLD_UTILS.HasWall(Lot, 'H_'..cx..'_'..cz) then
				local found = BLD_UTILS.FindRoom(Lot, cx, cz)

				if found then
					return found
				end
			end
		end
	end

	return nil
end

local function roomCenter(Lot: Instance, Y: number): Vector3
	local room = findRoom(Lot)

	if room and #room > 0 then
		local sum = Vector2.zero

		for _, key in room do
			local cx, cz = GRD_UTILS.ParseCellKey(key)
			sum += Vector2.new((cx :: number) + 0.5, cz + 0.5)
		end

		local middle = sum / #room

		return point(Lot, middle.X, middle.Y, Y)
	end

	local x, z = getRoomCorner(Lot)

	return point(Lot, x + 1, z + 1, Y)
end

local function pickWall(Lot: Instance, Avoid: string?): BasePart?
	local x, z = getRoomCorner(Lot)
	local walls = BLD_UTILS.GetFolder(Lot, 'Walls')

	for _, key in {'H_'..x..'_'..z, 'H_'..(x + 1)..'_'..(z + 2), 'V_'..x..'_'..z, 'V_'..(x + 2)..'_'..(z + 1)} do
		local wall = walls:FindFirstChild(key)

		if wall and wall:IsA('BasePart') and key ~= Avoid then
			return wall
		end
	end

	for _, wall in walls:GetChildren() do
		if wall:IsA('BasePart') and wall.Name ~= Avoid then
			return wall
		end
	end

	return nil
end

local function findTagged(Tag: string, Board: Instance?): GuiObject?
	local boards = plrGui:FindFirstChild('Boards')

	for _, object in if boards then boards:GetDescendants() else {} do
		if object:IsA('GuiObject') and object:GetAttribute('Tutorial') == Tag and object.Visible then
			local surface = object:FindFirstAncestorOfClass('SurfaceGui')

			if surface and surface.Adornee == Board then
				return object
			end
		end
	end

	return nil
end

local function nearestPad(): BasePart?
	local root = plr.Character and plr.Character:FindFirstChild('HumanoidRootPart') :: BasePart?
	local best: BasePart?, distance = nil, math.huge

	for _, plot in WKS:WaitForChild('Plots'):GetChildren() do
		local pad = plot:FindFirstChild('ClaimPad') :: BasePart?

		if pad and plot:GetAttribute('Owner') == nil and root then
			local gap = (pad.Position - root.Position).Magnitude

			if gap < distance then
				best, distance = pad, gap
			end
		end
	end

	return best
end

local function isNear(Part: BasePart): boolean
	local root = plr.Character and plr.Character:FindFirstChild('HumanoidRootPart') :: BasePart?

	return root ~= nil and (root.Position - Part.Position).Magnitude < TUT_CONFIGS.NearBoard
end

local function scrollTo(Object: GuiObject?)
	local list = Object and Object:FindFirstAncestorOfClass('ScrollingFrame')

	if not Object or not list then
		return
	end

	local top = Object.AbsolutePosition.Y - list.AbsolutePosition.Y
	local bottom = top + Object.AbsoluteSize.Y

	if top < 0 or bottom > list.AbsoluteWindowSize.Y then
		list.CanvasPosition = Vector2.new(list.CanvasPosition.X, math.max(0, list.CanvasPosition.Y + bottom - list.AbsoluteWindowSize.Y + 10))
	end
end

local function boardPlan(Lot: Instance, Tag: string): Plan
	local focused = BRD_Client:GetFocused()

	if focused then
		local target = findTagged(Tag, focused:FindFirstChild('Board'))

		scrollTo(target)

		return {Hint = Tag, Surface = target}
	end

	local board = Lot:FindFirstChild('Board') :: BasePart?

	if not board then
		return {Hint = 'Board'}
	end

	local look = board:FindFirstChild('LookPoint')
	local spot = if look and look:IsA('BasePart') then look.Position else board.Position + Vector3.new(0, board.Size.Y / 2 + 1, 0)

	return {Hint = if isNear(board) then 'Read' else 'Board', Tap = spot}
end

local function makePlan(Step: number): Plan?
	local config = TUT_CONFIGS.Steps[Step]

	if not config then
		return nil
	end

	if not PLT_Client:GetPlot() then
		local pad = nearestPad()

		return {Hint = 'Pad', Tap = if pad then pad.Position + Vector3.new(0, 2, 0) else nil}
	end

	local lot = getLot()

	if not lot then
		return nil
	end

	if (config.Id == 'Client' or config.Id == 'Sell') and (BLD_Client:GetMode() ~= 'None' or FRN_Client:GetPlacing()) then
		local controls = hud:FindFirstChild('Controls')

		return {Hint = 'Stop', Gui = if controls then controls:FindFirstChild('Stop') :: GuiObject? else nil}
	end

	if config.Id == 'Client' then
		return boardPlan(lot, 'Go')
	elseif config.Id == 'Sell' then
		return boardPlan(lot, 'Sell')
	end

	if BRD_Client:GetFocused() then
		return {Hint = 'Back', Gui = hud:FindFirstChild('BoardExit') :: GuiObject?}
	end

	if config.Id == 'Furnish' then
		if FRN_Client:GetPlacing() then
			return {Hint = 'Place', Tap = roomCenter(lot, 0.5)}
		end

		if catalogue.Visible then
			local box = catalogue:FindFirstChild('Box', true)

			if box and box:IsA('TextBox') and box.Text == '' and not box:IsFocused() then
				box.Text = TUT_CONFIGS.Search
			end

			local items = catalogue:FindFirstChild('Items')
			local bed = if items then items:FindFirstChild('Bed') :: GuiObject? else nil

			scrollTo(bed)

			return {Hint = 'Bed', Gui = bed}
		end

		return {Hint = 'Shop', Gui = menu:FindFirstChild('Furnish') :: GuiObject?}
	end

	local tool = config.Tool :: string
	local mode = BLD_Client:GetMode()

	if mode == 'None' then
		return {Hint = 'Build', Gui = menu:FindFirstChild('Build') :: GuiObject?}
	elseif mode ~= tool then
		return {Hint = tool, Gui = getTool(tool)}
	end

	if config.Id == 'Walls' then
		-- nothing built yet: one corner-to-corner drag builds the whole room
		local all = {}

		for _, side in getSides(lot) do
			for _, key in side.Edges do
				if not BLD_UTILS.HasWall(lot, key) then
					table.insert(all, edgeGhost(lot, key))
				end
			end
		end

		if #all == 8 then
			local x, z = getRoomCorner(lot)

			return {Hint = 'Room', Drag = {point(lot, x, z, 0.5), point(lot, x + 2, z + 2, 0.5)}, Ghosts = all}
		end

		-- some walls are there: guide the missing sides one by one
		for _, side in getSides(lot) do
			local missing = {}

			for _, key in side.Edges do
				if not BLD_UTILS.HasWall(lot, key) then
					table.insert(missing, edgeGhost(lot, key))
				end
			end

			if #missing > 0 then
				local list = {}

				for _, other in getSides(lot) do
					for _, key in other.Edges do
						if not BLD_UTILS.HasWall(lot, key) then
							table.insert(list, edgeGhost(lot, key))
						end
					end
				end

				return {Hint = 'Drag', Drag = {point(lot, side.From.X, side.From.Y, 0.5), point(lot, side.To.X, side.To.Y, 0.5)}, Ghosts = list}
			end
		end

		return {Hint = 'Drag'}
	elseif config.Id == 'Floor' then
		return {Hint = 'Inside', Tap = roomCenter(lot, 0.5)}
	elseif config.Id == 'Roof' then
		return {Hint = 'Inside', Tap = roomCenter(lot, BLD_UTILS.GetCeiling(lot))}
	end

	local wall = pickWall(lot, nil)

	if config.Id == 'Window' then
		local walls = BLD_UTILS.GetFolder(lot, 'Walls')
		local doors = {}

		for _, child in walls:GetChildren() do
			if child:IsA('Model') then
				table.insert(doors, child:GetPivot().Position)
			end
		end

		local best = -math.huge
		local camera = WKS.CurrentCamera
		local params = RaycastParams.new()

		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = if plr.Character then {plr.Character} else {}

		for _, child in walls:GetChildren() do
			if child:IsA('BasePart') then
				local gap = math.huge

				for _, spot in doors do
					gap = math.min(gap, (child.Position - spot).Magnitude)
				end

				if camera then
					local eye = camera.CFrame.Position
					local hit = WKS:Raycast(eye, (child.Position - eye) * 1.05, params)
					local board = lot:FindFirstChild('Board') :: BasePart?
					local spot = camera:WorldToViewportPoint(child.Position)

					if not hit or hit.Instance ~= child then
						gap -= 1000
					end

					if board then
						local low, high = screenRect(camera, board)

						if spot.X > low.X - 40 and spot.X < high.X + 40 and spot.Y > low.Y and spot.Y < high.Y then
							gap -= 500
						end
					end
				end

				if gap > best then
					best = gap
					wall = child
				end
			end
		end
	end

	if not wall then
		return {Hint = 'OnWall'}
	end

	return {Hint = 'OnWall', Tap = wall.Position, Ghosts = {{CFrame = wall.CFrame, Size = wall.Size + Vector3.new(0.2, 0.2, 0.4)}}}
end

local function setGhosts(List: {{CFrame: CFrame, Size: Vector3}}?)
	local count = if List then #List else 0

	for index = 1, math.max(count, #ghosts) do
		local info = List and List[index]
		local ghost = ghosts[index]

		if info and not ghost then
			ghost = Instance.new('Part')
			ghost.Anchored = true
			ghost.CanCollide = false
			ghost.CanQuery = false
			ghost.CanTouch = false
			ghost.CastShadow = false
			ghost.Material = Enum.Material.Neon
			ghost.Color = GHOST
			ghost.Transparency = 0.55
			ghost.Parent = WKS:FindFirstChild('Temp') or WKS
			ghosts[index] = ghost
		end

		if ghost then
			if info then
				ghost.CFrame = info.CFrame
				ghost.Size = info.Size
				ghost.Transparency = 0.45 + math.sin(os.clock() * 5) * 0.1
			else
				ghost.Transparency = 1
				ghost.CFrame = CFrame.new(0, -500, 0)
			end
		end
	end
end

local function isShown(Object: GuiObject): boolean
	local object: Instance? = Object

	while object and object ~= plrGui do
		if object:IsA('GuiObject') and not object.Visible then
			return false
		elseif object:IsA('LayerCollector') then
			return object.Enabled
		end

		object = object.Parent
	end

	return true
end

local function toScreen(Position: Vector3): Vector2?
	local camera = WKS.CurrentCamera
	local spot, visible = camera:WorldToViewportPoint(Position)

	return if visible then Vector2.new(spot.X, spot.Y) else nil
end

local function surfaceRect(Object: GuiObject): (Vector2?, Vector2?)
	local surface = Object:FindFirstAncestorOfClass('SurfaceGui')
	local part = surface and surface.Adornee :: BasePart?

	if not surface or not part or not part:IsA('BasePart') then
		return nil, nil
	end

	local scale = surface.PixelsPerStud
	local size = part.Size
	local corner = Object.AbsolutePosition
	local far = corner + Object.AbsoluteSize

	local function world(Pixel: Vector2): Vector3
		return (part.CFrame * CFrame.new(size.X / 2 - Pixel.X / scale, size.Y / 2 - Pixel.Y / scale, -size.Z / 2)).Position
	end

	local a, b = toScreen(world(corner)), toScreen(world(far))

	if not a or not b then
		return nil, nil
	end

	return Vector2.new(math.min(a.X, b.X), math.min(a.Y, b.Y)), Vector2.new(math.abs(b.X - a.X), math.abs(b.Y - a.Y))
end

local function showRect(At: Vector2, Size: Vector2, Round: boolean)
	focusCorner.CornerRadius = if Round then UDim.new(0.5, 0) else UDim.new(0, 18)
	focus.Position = UDim2.fromOffset(At.X - PAD, At.Y - PAD)
	focus.Size = UDim2.fromOffset(Size.X + PAD * 2, Size.Y + PAD * 2)
	focus.Visible = true
end

local function showHand(At: Vector2, Press: boolean)
	local bob = math.sin(os.clock() * 6) * 8
	local squash = if Press then 1 - math.max(math.sin(os.clock() * 6), 0) * 0.12 else 1

	finger.Position = UDim2.fromOffset(At.X, At.Y + bob)
	finger.Size = UDim2.fromOffset(76 * squash, 76 * squash)
	finger.Visible = true
end

local function render()
	local plan = current

	focus.Visible = false
	finger.Visible = false
	card.Visible = cardWanted and not (plan and plan.Drag)

	if not plan then
		setGhosts(nil)
		return
	end

	setGhosts(plan.Ghosts)

	local origin = gui.AbsolutePosition

	if plan.Gui and isShown(plan.Gui) and plan.Gui.AbsoluteSize.Magnitude > 1 then
		local at = plan.Gui.AbsolutePosition - origin
		local size = plan.Gui.AbsoluteSize

		showRect(at, size, false)
		showHand(Vector2.new(at.X + size.X / 2, at.Y - PAD - 2), true)
	elseif plan.Surface and isShown(plan.Surface) then
		local at, size = surfaceRect(plan.Surface)

		if at and size then
			showRect(at, size, false)
			showHand(Vector2.new(at.X + size.X / 2, at.Y - PAD - 2), true)
		end
	elseif plan.Drag then
		local a, b = toScreen(plan.Drag[1]), toScreen(plan.Drag[2])

		if a and b then
			local t = math.clamp(((os.clock() % 1.8) - 0.3) / 1.2, 0, 1)
			local spot = a:Lerp(b, t)

			showRect(a - Vector2.new(18, 18), Vector2.new(36, 36), true)
			finger.Position = UDim2.fromOffset(spot.X, spot.Y)
			finger.Size = UDim2.fromOffset(76, 76)
			finger.Visible = true
		end
	elseif plan.Tap then
		local spot = toScreen(plan.Tap)

		if spot then
			local pulse = 50 + math.sin(os.clock() * 6) * 10
			local low = card.AbsolutePosition - origin - Vector2.new(90, 40)
			local high = low + card.AbsoluteSize + Vector2.new(180, 140)

			if spot.X > low.X and spot.X < high.X and spot.Y > low.Y and spot.Y < high.Y then
				card.Visible = false
			end

			showRect(spot - Vector2.new(pulse / 2, pulse / 2), Vector2.new(pulse, pulse), true)
			showHand(spot, true)
		end
	end
end

local function placeCard()
	local profile = hud:FindFirstChild('Profile') :: GuiObject?
	local screen = gui.AbsoluteSize
	local shape = card:FindFirstChildOfClass('UIAspectRatioConstraint')
	local aspect = if shape then shape.AspectRatio else 4.5
	local width = cardSize.X.Scale * 1280 * LAYOUT.GetUnit()
	local edge = if profile then profile.AbsolutePosition.X + profile.AbsoluteSize.X - gui.AbsolutePosition.X + 12 else 0
	local room = screen.X - edge * 2

	local busy = buildBar.Visible or FRN_Client:GetPlacing() ~= nil
	local wanted = width * (if busy then 0.72 else 1)

	if room > 0 and wanted > room then
		wanted = room
	end

	card.Size = UDim2.fromOffset(wanted, wanted / aspect)
end

local function showCard(Step: number?, Plan: Plan?)
	cardWanted = Step ~= nil and Plan ~= nil and not touring

	if not Step or not Plan then
		return
	end

	local hint = TUT_CONFIGS.Hints[Plan.Hint]
	local title = card:WaitForChild('Title') :: TextLabel
	local text = if hint then hint.Text else ''

	if title.Text ~= text then
		title.Text = text
		INT_UTILS.Pop(card)
	end

	(card:WaitForChild('Icon') :: ImageLabel).Image = ICN_CONFIGS[if hint then hint.Icon else 'Hand'] or '';
	(card:WaitForChild('Step') :: TextLabel).Text = math.min(Step, #TUT_CONFIGS.Steps)..' / '..#TUT_CONFIGS.Steps;
	(card:WaitForChild('Skip') :: GuiObject).Visible = Step >= TUT_CONFIGS.SkipFrom
end

local function findTourButton(Name: string): GuiObject?
	if Name == 'Gift' then
		return pills:FindFirstChild('Gift', true) :: GuiObject?
	end

	return (menu:FindFirstChild(Name) or INT_UTILS.GetColumn():FindFirstChild(Name)) :: GuiObject?
end

local function runTour()
	touring = true
	current = nil
	cardWanted = false
	card.Visible = false

	task.wait(3.5)
	BLD_Client:SetMode('None')
	FRN_Client:StopPlacing()
	catalogue.Visible = false

	if BRD_Client:GetFocused() then
		BRD_Client:Unfocus()
	end

	task.wait(0.6)

	local nextBtn = tour:WaitForChild('Next') :: TextButton

	for _, item in TUT_CONFIGS.Tour do
		(tour:WaitForChild('Icon') :: ImageLabel).Image = ICN_CONFIGS[item.Icon] or '';
		(tour:WaitForChild('Title') :: TextLabel).Text = item.Title

		current = {Hint = 'Tour', Gui = findTourButton(item.Button)}
		tour.Visible = true
		INT_UTILS.Pop(tour)
		nextBtn.Activated:Wait()
		INT_UTILS.Sound('Click')
	end

	tour.Visible = false
	current = nil
	touring = false
	applyLocks(DONE)
end

local function refresh()
	local step = getStep()

	if not step then
		return
	end

	applyLocks(step)
	placeCard()

	if touring then
		return
	end

	current = if step ~= DONE then makePlan(step) else nil
	showCard(if step ~= DONE then step else nil, current)
end

function Tutorial:Init()
	gui = plrGui:WaitForChild('Tutorial') :: ScreenGui
	card = gui:WaitForChild('Card') :: Frame
	cardSize = card.Size
	focus = gui:WaitForChild('Focus') :: Frame
	focusCorner = focus:FindFirstChildOfClass('UICorner') :: UICorner
	finger = gui:WaitForChild('Finger') :: ImageLabel
	focus.Interactable = false
	finger.Interactable = false
	tour = gui:WaitForChild('Tour') :: Frame
	hud = plrGui:WaitForChild('HUD') :: ScreenGui
	menu = hud:WaitForChild('Menu')
	buildBar = hud:WaitForChild('BuildBar') :: GuiObject
	tools = buildBar:WaitForChild('Tools')
	catalogue = hud:WaitForChild('Catalogue') :: GuiObject
	pills = plrGui:WaitForChild('TopPills') :: ScreenGui
	pills.Enabled = true

	local skip = card:WaitForChild('Skip') :: TextButton

	INT_UTILS.Bounce(skip)
	INT_UTILS.Bounce(tour:WaitForChild('Next') :: TextButton)

	skip.Activated:Connect(function()
		RPS.Remotes.TutorialService.Skip:FireServer()
	end)

	local last = getStep()

	plr:GetAttributeChangedSignal('TutorialStep'):Connect(function()
		local step = getStep()

		if step == DONE and last and last ~= DONE then
			touring = true
		end

		refresh()

		if step == DONE and last and last ~= DONE then
			task.spawn(runTour)
		elseif step and last and step > last then
			INT_UTILS.Sound('Success')
		end

		last = step
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		local step = getStep()
		local tool = getTool(Mode)

		if step and step ~= DONE and tool and locked[tool] then
			local config = TUT_CONFIGS.Steps[step]
			local fallback = config and TUT_CONFIGS.Tools[config.Id]

			BLD_CSignals.ToolSelected:Fire(if fallback then fallback[1] else 'Wall')
		end

		task.defer(refresh)
	end)

	RNS.RenderStepped:Connect(render)

	task.spawn(function()
		while true do
			refresh()
			task.wait(0.2)
		end
	end)
end

return Tutorial
