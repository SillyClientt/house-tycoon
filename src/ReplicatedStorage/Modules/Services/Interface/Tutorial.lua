--!strict
local Tutorial = {}

local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local RPS = game:GetService('ReplicatedStorage')

local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local DONE = TUT_CONFIGS.Done
local TOOLS = {'Wall', 'Floor', 'Door', 'Window', 'Roof', 'Paint', 'Colour', 'Bulldoze'}
local PAD = 6

local gui: ScreenGui
local card: Frame
local focus: Frame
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
local target: GuiObject? = nil
local touring = false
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

	if Step == DONE then
		for _, name in TOOLS do
			allowed[name] = true
		end

		return allowed
	end

	for index = 1, math.min(Step, #TUT_CONFIGS.Steps) do
		for _, name in TUT_CONFIGS.Tools[TUT_CONFIGS.Steps[index].Id] or {} do
			allowed[name] = true
		end
	end

	return allowed
end

local function applyLocks()
	local step = getStep()

	if not step then
		return
	end

	local done = step == DONE

	for name, stepId in TUT_CONFIGS.Menu do
		local button = menu:FindFirstChild(name)

		if button and button:IsA('GuiObject') then
			setLocked(button, not done and step < stepIndex(stepId))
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

	local allowed = allowedTools(step)

	for _, name in TOOLS do
		local tool = getTool(name)

		if tool then
			setLocked(tool, not allowed[name])
		end
	end

	pills.Enabled = done

	for _, name in TUT_CONFIGS.Windows do
		local holder = plrGui:FindFirstChild(name)
		local window = holder and holder:FindFirstChild('Window')

		if window and window:IsA('GuiObject') then
			setLocked(window, not done)
		end
	end
end

local function getFocus(Step: number): GuiObject?
	local config = TUT_CONFIGS.Steps[Step]

	if not config or not config.Focus then
		return nil
	end

	if config.Focus == 'Furnish' then
		if catalogue.Visible then
			local box = catalogue:FindFirstChild('Box', true)

			if box and box:IsA('TextBox') and box.Text == '' and not box:IsFocused() then
				box.Text = TUT_CONFIGS.Search
			end

			local items = catalogue:FindFirstChild('Items')
			local bed = items and items:FindFirstChild('Bed')

			return if bed and bed:IsA('GuiObject') and bed.Visible then bed else nil
		end

		return menu:FindFirstChild('Furnish') :: GuiObject?
	end

	if not buildBar.Visible then
		return menu:FindFirstChild('Build') :: GuiObject?
	end

	local tool = getTool(config.Focus)

	if tool and BLD_Client:GetMode() ~= config.Focus then
		return tool
	end

	return nil
end

local function placeCard()
	local profile = hud:FindFirstChild('Profile') :: GuiObject?
	local screen = gui.AbsoluteSize
	local shape = card:FindFirstChildOfClass('UIAspectRatioConstraint')
	local aspect = if shape then shape.AspectRatio else 4.5

	local width = cardSize.X.Scale * screen.X
	local edge = if profile then profile.AbsolutePosition.X + profile.AbsoluteSize.X - gui.AbsolutePosition.X + 12 else 0
	local room = screen.X - edge * 2

	if room > 0 and width > room then
		card.Size = UDim2.fromOffset(room, room / aspect)
	else
		card.Size = cardSize
	end
end

local function showCard(Step: number?)
	local index = Step

	if index and index ~= DONE and index > 1 and not PLT_Client:GetPlot() then
		index = 1
	end

	local config = if index then TUT_CONFIGS.Steps[index] else nil

	card.Visible = config ~= nil and not touring

	if not config or not index then
		return
	end

	(card:WaitForChild('Icon') :: ImageLabel).Image = ICN_CONFIGS[config.Icon] or '';
	(card:WaitForChild('Step') :: TextLabel).Text = 'STEP '..index..' OF '..#TUT_CONFIGS.Steps;
	(card:WaitForChild('Title') :: TextLabel).Text = config.Title;
	(card:WaitForChild('Body') :: TextLabel).Text = config.Text;
	(card:WaitForChild('Skip') :: GuiObject).Visible = (Step or 0) >= TUT_CONFIGS.SkipFrom
end

local function isShown(Object: GuiObject): boolean
	local current: Instance? = Object

	while current and current ~= plrGui do
		if current:IsA('GuiObject') and not current.Visible then
			return false
		elseif current:IsA('LayerCollector') and not current.Enabled then
			return false
		end

		current = current.Parent
	end

	return true
end

local function render()
	local goal = target

	if not goal or not isShown(goal) or goal.AbsoluteSize.Magnitude < 1 then
		focus.Visible = false
		finger.Visible = false
		return
	end

	local origin = gui.AbsolutePosition
	local at = goal.AbsolutePosition - origin
	local size = goal.AbsoluteSize
	local bob = math.sin(os.clock() * 6) * 6

	focus.Position = UDim2.fromOffset(at.X - PAD, at.Y - PAD)
	focus.Size = UDim2.fromOffset(size.X + PAD * 2, size.Y + PAD * 2)
	focus.Visible = true

	finger.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y - PAD - 4 + bob)
	finger.Visible = true
end

local function findTourButton(Name: string): GuiObject?
	if Name == 'Gift' then
		return pills:FindFirstChild('Gift', true) :: GuiObject?
	end

	return (menu:FindFirstChild(Name) or INT_UTILS.GetColumn():FindFirstChild(Name)) :: GuiObject?
end

local function runTour()
	touring = true
	card.Visible = false

	task.wait(3.5)
	BLD_Client:SetMode('None')
	catalogue.Visible = false
	task.wait(0.3)

	local nextBtn = tour:WaitForChild('Next') :: TextButton

	for _, item in TUT_CONFIGS.Tour do
		(tour:WaitForChild('Icon') :: ImageLabel).Image = ICN_CONFIGS[item.Icon] or '';
		(tour:WaitForChild('Title') :: TextLabel).Text = item.Title;
		(tour:WaitForChild('Body') :: TextLabel).Text = item.Text

		target = findTourButton(item.Button)
		tour.Visible = true
		INT_UTILS.Pop(tour)
		nextBtn.Activated:Wait()
		INT_UTILS.Sound('Click')
	end

	tour.Visible = false
	target = nil
	touring = false
end

local function refresh()
	local step = getStep()

	applyLocks()
	placeCard()
	showCard(if step and step ~= DONE then step else nil)

	if not touring then
		target = if step and step ~= DONE and PLT_Client:GetPlot() then getFocus(step) else nil
	end
end

function Tutorial:Init()
	gui = plrGui:WaitForChild('Tutorial') :: ScreenGui
	card = gui:WaitForChild('Card') :: Frame
	cardSize = card.Size
	focus = gui:WaitForChild('Focus') :: Frame
	finger = gui:WaitForChild('Finger') :: ImageLabel
	tour = gui:WaitForChild('Tour') :: Frame
	hud = plrGui:WaitForChild('HUD') :: ScreenGui
	menu = hud:WaitForChild('Menu')
	buildBar = hud:WaitForChild('BuildBar') :: GuiObject
	tools = buildBar:WaitForChild('Tools')
	catalogue = hud:WaitForChild('Catalogue') :: GuiObject
	pills = plrGui:WaitForChild('TopPills') :: ScreenGui

	local skip = card:WaitForChild('Skip') :: TextButton

	INT_UTILS.Bounce(skip)
	INT_UTILS.Bounce(tour:WaitForChild('Next') :: TextButton)

	skip.Activated:Connect(function()
		RPS.Remotes.TutorialService.Skip:FireServer()
	end)

	local last = getStep()

	plr:GetAttributeChangedSignal('TutorialStep'):Connect(function()
		local step = getStep()

		refresh()

		if step == DONE and last and last ~= DONE then
			task.spawn(runTour)
		elseif step and last and step > last then
			INT_UTILS.Sound('Success')
			INT_UTILS.Pop(card)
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
	end)

	RNS.RenderStepped:Connect(render)

	task.spawn(function()
		while true do
			refresh()
			task.wait(0.25)
		end
	end)
end

return Tutorial
