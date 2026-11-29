--!strict
local Scale = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')

local CONTAINED = {Catalogue = Vector2.new(700, 566), Jobs = Vector2.new(600, 450)}

local scales: {UIScale} = {}

local function refresh()
	local value = INT_UTILS.GetScreenScale()

	for _, scale in scales do
		scale.Scale = value
	end
end

local function watch(Gui: Instance)
	local scale = Gui:FindFirstChild('ScreenScale')

	if Gui:IsA('ScreenGui') and scale and scale:IsA('UIScale') then
		table.insert(scales, scale)
		scale.Scale = INT_UTILS.GetScreenScale()
	end
end

function Scale:Init()
	for _, gui in plrGui:GetChildren() do
		watch(gui)
	end

	plrGui.ChildAdded:Connect(watch)
	WKS.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(refresh)
	refresh()

	for name, size in CONTAINED do
		local object = hud:WaitForChild(name, 10)

		if object and object:IsA('GuiObject') then
			INT_UTILS.Contain(object, size)
		end
	end
end

return Scale
