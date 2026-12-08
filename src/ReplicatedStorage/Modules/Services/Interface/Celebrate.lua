--!strict
local Celebrate = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')
local TWS = game:GetService('TweenService')

local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local INK = Color3.fromRGB(40, 30, 60)
local GOLD = Color3.fromRGB(255, 205, 40)
local GREEN = Color3.fromRGB(90, 230, 110)

local COLORS = {
	Color3.fromRGB(255, 90, 120),
	Color3.fromRGB(255, 170, 60),
	Color3.fromRGB(255, 220, 70),
	Color3.fromRGB(110, 220, 90),
	Color3.fromRGB(80, 180, 255),
	Color3.fromRGB(170, 110, 255)
}

local random = Random.new()
local layer: ScreenGui
local queue: {{Title: string, Subtitle: string, Color: Color3}} = {}
local playing = false

local function getLayer(): ScreenGui
	if not layer or not layer.Parent then
		layer = Instance.new('ScreenGui')
		layer.Name = 'Celebrate'
		layer.ResetOnSpawn = false
		layer.IgnoreGuiInset = true
		layer.DisplayOrder = 20
		layer.Parent = plrGui
	end

	return layer
end

local function confetti()
	for _ = 1, 70 do
		local x = random:NextNumber(0.05, 0.95)
		local piece = Instance.new('Frame')
		local fall = TweenInfo.new(random:NextNumber(1.6, 2.8), Enum.EasingStyle.Quad, Enum.EasingDirection.In)

		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.Position = UDim2.new(x, 0, random:NextNumber(-0.25, -0.02), 0)
		piece.Size = UDim2.fromOffset(random:NextInteger(10, 18), random:NextInteger(6, 10))
		piece.Rotation = random:NextInteger(0, 360)
		piece.BackgroundColor3 = COLORS[random:NextInteger(1, #COLORS)]
		piece.BorderSizePixel = 0
		piece.Parent = getLayer()

		TWS:Create(piece, fall, {Position = UDim2.new(x + random:NextNumber(-0.12, 0.12), 0, 1.1, 0), Rotation = piece.Rotation + random:NextInteger(-540, 540)}):Play()

		task.delay(3, function()
			piece:Destroy()
		end)
	end
end

local function label(Text: string, Size: UDim2, Position: UDim2, Color: Color3, Stroke: number): TextLabel
	local new = Instance.new('TextLabel')
	new.AnchorPoint = Vector2.new(0.5, 0.5)
	new.Size = Size
	new.Position = Position
	new.BackgroundTransparency = 1
	new.Font = Enum.Font.LuckiestGuy
	new.TextScaled = true
	new.Text = Text
	new.TextColor3 = Color

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = Stroke
	stroke.Color = INK
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = new

	return new
end

local function popup(Title: string, Subtitle: string, Color: Color3)
	local holder = Instance.new('Frame')
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.36)
	holder.Size = UDim2.fromScale(0.6, 0.26)
	holder.BackgroundTransparency = 1
	holder.Rotation = random:NextInteger(-4, 4)
	holder.Parent = getLayer()

	local scale = Instance.new('UIScale')
	scale.Scale = 0
	scale.Parent = holder

	label(Title, UDim2.fromScale(1, 0.62), UDim2.fromScale(0.5, 0.31), Color, 6).Parent = holder
	label(Subtitle, UDim2.fromScale(0.9, 0.3), UDim2.fromScale(0.5, 0.82), GREEN, 4).Parent = holder

	TWS:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

	task.delay(2.2, function()
		TWS:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale = 0}):Play()
		task.wait(0.35)
		holder:Destroy()
	end)
end

local function play(Title: string, Subtitle: string, Color: Color3)
	confetti()
	popup(Title, Subtitle, Color)

	local sound = SDS:FindFirstChild('Purchase') and SDS.Purchase:FindFirstChild('Kaching') :: Sound?

	if sound then
		sound:Play()
	end
end

function Celebrate:Show(Title: string, Subtitle: string, Color: Color3?)
	table.insert(queue, {Title = Title, Subtitle = Subtitle, Color = Color or GOLD})

	if playing then
		return
	end

	playing = true

	task.spawn(function()
		while #queue > 0 do
			local nextUp = table.remove(queue, 1) :: {Title: string, Subtitle: string, Color: Color3}

			play(nextUp.Title, nextUp.Subtitle, nextUp.Color)
			task.wait(2.7)
		end

		playing = false
	end)
end

function Celebrate:Init()
	RPS.Remotes.InterfaceService.Celebrate.OnClientEvent:Connect(function(Title: string, Subtitle: string)
		Celebrate:Show(Title, Subtitle)
	end)

	INT_CSignals.Celebrate:Connect(function(Title, Subtitle, Color)
		Celebrate:Show(Title, Subtitle, Color)
	end)
end

return Celebrate
