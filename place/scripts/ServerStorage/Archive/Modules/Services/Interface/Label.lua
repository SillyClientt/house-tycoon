--!strict
local Label = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local RNS = game:GetService('RunService')
local GUI = game:GetService('GuiService')

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local label = gui:WaitForChild('Label')

local tweens: {[Instance]: Tween} = {}

local toggle = false
local tween: Tween

-- toggle label
local function toggleLabel(Toggle: boolean?)
	local last = toggle

	if Toggle == nil then
		toggle = not toggle
	else
		toggle = Toggle
	end

	if last == toggle then
		return
	end

	local size = toggle and UDim2.fromScale(.2, .05) or UDim2.new()

	if tween then
		tween:Destroy()
	end

	tween = TWS:Create(label, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
		Size = size
	})
	tween:Play()
end

-- update label text
local function updateLabel(Text: string)
	label.TextLabel.Text = Text
end

-- update label position
local function updateLabelPos(X: number, Y: number)
	local inset = GUI:GetGuiInset()
	label.Position = UDim2.fromOffset(X + inset.X, Y + inset.Y)
end

-- initialize label ui
function Label:Init()
	RNS.RenderStepped:Connect(function()
		local mouse = plr:GetMouse()
		updateLabelPos(mouse.X, mouse.Y)
	end)
	
	local function addConn(GuiObject: GuiObject, Text: string)
		GuiObject.MouseEnter:Connect(function()
			updateLabel(Text)
			toggleLabel(true)
		end)

		GuiObject.MouseLeave:Connect(function()
			toggleLabel(false)
		end)
	end
	
	for _, child in gui.Sidebar:GetChildren() do
		if not child:IsA('GuiButton') then
			continue
		end
		
		addConn(child, child.Name:upper())
	end

	--addConn(gui.Daily.Close, 'CLOSE')
	--addConn(gui.Home.Close, 'CLOSE')
	--addConn(gui.Store.Close, 'CLOSE')
	--addConn(gui.Fishclopedia.Close, 'CLOSE')
	
	--addConn(gui.Objective.Close, 'TOGGLE')
	--addConn(gui.ToggleCurrency, 'TOGGLE')
	
	--addConn(gui.TPHome, 'TELEPORT')
	--addConn(gui.TPLeaderboards, 'TELEPORT')
end

return Label
