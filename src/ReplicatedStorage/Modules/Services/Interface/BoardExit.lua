--!strict
local BoardExit = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local BRD_CSignals = require(RPS.Modules.Services.BoardService.BoardClientSignals)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local exitBtn = hud:WaitForChild('BoardExit') :: TextButton

local HIDDEN = {'Menu', 'Profile', 'Money', 'Chips', 'Banner'}

function BoardExit:Init()
	exitBtn.Visible = false

	INT_UTILS.Bounce(exitBtn)

	exitBtn.Activated:Connect(function()
		BRD_CSignals.ExitRequested:Fire()
	end)

	BRD_CSignals.Focused:Connect(function(Lot)
		local reading = Lot ~= nil

		exitBtn.Visible = reading

		if reading then
			INT_UTILS.Pop(exitBtn)
		end

		for _, name in HIDDEN do
			local object = hud:FindFirstChild(name) :: GuiObject?

			if object then
				object.Visible = not reading
			end
		end

		-- the jump button sat on top of the board's bottom row
		local touch = plrGui:FindFirstChild('TouchGui') :: ScreenGui?

		if touch then
			touch.Enabled = not reading
		end

		for _, name in {'Events', 'Career', 'HouseTools'} do
			local gui = plrGui:FindFirstChild(name) :: ScreenGui?

			if gui then
				gui.Enabled = not reading
			end
		end
	end)
end

return BoardExit
