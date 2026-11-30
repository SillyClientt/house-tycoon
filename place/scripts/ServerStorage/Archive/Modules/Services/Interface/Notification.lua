--!strict
local Notification = {}

local RPS = game:GetService('ReplicatedStorage')
local PLS = game:GetService('Players')
local TWS = game:GetService("TweenService")

local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui
local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local notification = gui:WaitForChild('Notification')

local tween: Tween
local lastNotif = 0

-- show a notification with the input text
local function notify(Text: string)
	notification.Text = Text
	
	if tween then
		tween:Destroy()
	end
	
	tween = TWS:Create(notification, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
		TextTransparency = 0
	})
	tween:Play()
	
	task.delay(2.5, function()
		if os.clock() - lastNotif < 2.5 then
			return
		end
		
		tween = TWS:Create(notification, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
			TextTransparency = 1
		})
		tween:Play()
	end)
	
	notification.NotificationSound:Play()
	lastNotif = os.clock()
end

-- initialize notification ui
function Notification:Init()
	RPS.Remotes.TutorialService.Notify.OnClientEvent:Connect(notify)
	INT_CSignals.Notify:Connect(notify)
end

return Notification
