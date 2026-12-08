--!strict
local Notifications = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')
local TWS = game:GetService('TweenService')

--// Modules
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local notifs = hud:WaitForChild('Notifications')
local template = notifs:WaitForChild('Notif') :: TextLabel

local function show(Message: string, Color: Color3, NotifSoundName: string?)
	local new = template:Clone()
	new.Text = Message
	new.TextColor3 = Color
	new.Visible = true
	new.Rotation = math.random(-3, 3)
	new.Parent = notifs

	INT_UTILS.Pop(new)

	local sound = NotifSoundName and SDS.Notification:FindFirstChild(NotifSoundName) :: Sound?

	if sound then
		sound:Play()
	end

	task.delay(2.5, function()
		TWS:Create(new, TweenInfo.new(0.4), {TextTransparency = 1}):Play()

		local stroke = new:FindFirstChildOfClass('UIStroke')

		if stroke then
			TWS:Create(stroke, TweenInfo.new(0.4), {Transparency = 1}):Play()
		end

		task.wait(0.4)
		new:Destroy()
	end)
end

function Notifications:Init()
	RPS.Remotes.InterfaceService.Notify.OnClientEvent:Connect(show)
	INT_CSignals.Notify:Connect(show)
end

return Notifications
