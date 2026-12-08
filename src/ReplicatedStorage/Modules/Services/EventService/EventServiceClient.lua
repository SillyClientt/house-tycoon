--!strict
local EventServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local LGT = game:GetService('Lighting')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')

--// Modules
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local BNS_UTILS = require(RPS.Modules.Utils.BonusUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)

local plr = PLS.LocalPlayer :: Player

local WHITE = Color3.new(1, 1, 1)
local AUTO_CLOSE = 2

local pill: TextButton
local title: TextLabel
local timer: TextLabel
local bubble: Frame
local info: TextLabel
local close: GuiButton
local icon: ImageLabel
local look: string? = nil
local rain: Part
local tint: ColorCorrectionEffect
local expanded = false
local current: string? = nil
local showUntil = 0

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	object.Parent = Parent

	return object
end

local function clock(Seconds: number): string
	local total = math.max(0, math.floor(Seconds))

	return string.format('%d:%02d', total // 60, total % 60)
end

local function hookGui()
	local hud = plr:WaitForChild('PlayerGui'):WaitForChild('HUD')

	pill = plr.PlayerGui:WaitForChild('TopPills'):WaitForChild('TopBar'):WaitForChild('EventPill') :: TextButton
	icon = pill:WaitForChild('Art') :: ImageLabel
	title = pill:WaitForChild('Title') :: TextLabel
	timer = pill:WaitForChild('Timer') :: TextLabel
	bubble = pill:WaitForChild('Info') :: Frame
	info = bubble:WaitForChild('Text') :: TextLabel
	close = bubble:WaitForChild('Close') :: GuiButton

	INT_UTILS.Bounce(pill)
	INT_UTILS.Bounce(close)

	local function hide()
		expanded = false
		showUntil = 0
		bubble.Visible = false
	end

	pill.Activated:Connect(function()
		expanded = not expanded
		showUntil = 0
	end)

	close.Activated:Connect(hide)

	bubble.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			hide()
		end
	end)

	rain = make('Part', {Name = 'Rain', Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(120, 1, 120)}, nil)
	make('ParticleEmitter', {
		Texture = 'rbxasset://textures/particles/sparkles_main.dds',
		Rate = 0,
		Speed = NumberRange.new(70, 90),
		Lifetime = NumberRange.new(0.8, 1),
		EmissionDirection = Enum.NormalId.Bottom,
		Size = NumberSequence.new(0.18),
		Color = ColorSequence.new(Color3.fromRGB(170, 200, 255)),
		Transparency = NumberSequence.new(0.3),
		LightEmission = 0.2,
		Orientation = Enum.ParticleOrientation.VelocityParallel
	}, rain)

	tint = make('ColorCorrectionEffect', {Name = 'EventTint', Enabled = false}, LGT)
end

local function setWeather(Event: string?)
	local emitter = rain:FindFirstChildOfClass('ParticleEmitter') :: ParticleEmitter

	emitter.Rate = if Event == 'Rain' then 900 else 0
	rain.Parent = if Event == 'Rain' then WKS else nil

	if Event == 'Rain' then
		tint.Enabled = true
		TWS:Create(tint, TweenInfo.new(2), {Brightness = -0.05, Saturation = -0.25, TintColor = Color3.fromRGB(215, 225, 255)}):Play()
	elseif Event == 'Heatwave' then
		tint.Enabled = true
		TWS:Create(tint, TweenInfo.new(2), {Brightness = 0.04, Saturation = 0.15, TintColor = Color3.fromRGB(255, 228, 190)}):Play()
	else
		TWS:Create(tint, TweenInfo.new(2), {Brightness = 0, Saturation = 0, TintColor = WHITE}):Play()
	end
end

local function setLook(Color: Color3, Icon: string)
	if look == Icon then
		return
	end

	look = Icon
	INT_UTILS.Skin(pill, Color, 16, 9)
	icon.Image = ICN_CONFIGS[Icon] or ''
	INT_UTILS.Pop(icon)
end

local function update()
	local event = BNS_UTILS.GetEvent()
	local now = WKS:GetServerTimeNow()

	if event ~= current then
		current = event
		expanded = false
		showUntil = if event then os.clock() + AUTO_CLOSE else 0
	end

	pill.Visible = event ~= nil

	if not event then
		bubble.Visible = false
		return
	end

	local config = EVT_CONFIGS.Timed[event]

	title.Text = config.Name
	timer.Text = 'ENDS IN '..clock((RPS:GetAttribute('EventEnds') or now) - now)
	setLook(config.Color, config.Icon)
	info.Text = RPS:GetAttribute('EventText') or config.Text

	local challengeId = RPS:GetAttribute('Challenge')

	for _, challenge in EVT_CONFIGS.Challenges do
		if challenge.Id == challengeId then
			info.Text ..= '\nTEAM GOAL: '..challenge.Text..' ('..(RPS:GetAttribute('ChallengeCount') or 0)..'/'..challenge.Goal..')'
		end
	end

	bubble.Visible = expanded or os.clock() < showUntil

	local camera = WKS.CurrentCamera

	if rain.Parent and camera then
		rain.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 40, 0))
	end
end

function EventServiceClient:Init()
	hookGui()

	RPS:GetAttributeChangedSignal('Event'):Connect(function()
		setWeather(BNS_UTILS.GetEvent())
	end)

	setWeather(BNS_UTILS.GetEvent())

	local elapsed = 0

	RNS.Heartbeat:Connect(function(Delta)
		elapsed += Delta

		if elapsed >= 0.25 then
			elapsed = 0
			update()
		end
	end)
end

return EventServiceClient
