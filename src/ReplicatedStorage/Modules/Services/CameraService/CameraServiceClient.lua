--!strict
local CameraServiceClient = {}

local PLS = game:GetService('Players')
local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local CAS = game:GetService('ContextActionService')
local UIS = game:GetService('UserInputService')

local CAM_CSignals = require(script.Parent.CameraClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)

local MIN_HEIGHT = 16
local MAX_HEIGHT = 70
local ZOOM_STEP = 4
local ZOOM_LEVELS = {20, 34, 52, 70}
local LOOK_AHEAD = 6

local plr = PLS.LocalPlayer

local building = false
local placing = false
local wanted = true
local enabled = false
local height = 30
local facing = Vector3.new(0, 0, -1)
local pinch: RBXScriptConnection? = nil
local pinchStart = height
local shopping = false
local refreshQueued = false
-- the player's own camera before top view (kept relative to the character), so leaving top view puts it back
local normalSpot: CFrame? = nil
-- when top view last turned off; coming back soon after keeps the same angle
local offAt = -math.huge
local KEEP_ANGLE = 20

local function getRoot(): BasePart?
	local char = plr.Character

	return char and char:FindFirstChild('HumanoidRootPart') :: BasePart?
end

local function findFacing()
	local root = getRoot()
	local best: Model? = nil
	local bestDistance = math.huge

	if not root then
		return
	end

	for _, lot in PLT_Client:GetAllLots() do
		local distance = (GRD_UTILS.GetArea(lot).Position - root.Position).Magnitude

		if distance < bestDistance then
			best = lot
			bestDistance = distance
		end
	end

	if best then
		facing = -GRD_UTILS.GetArea(best).CFrame.LookVector
	end
end

local function render()
	local root = getRoot()

	if not root then
		return
	end

	local flat = Vector3.new(facing.X, 0, facing.Z).Unit
	local target = root.Position + flat * LOOK_AHEAD
	local position = target - flat * height * 0.6 + Vector3.new(0, height, 0)

	WKS.CurrentCamera.CFrame = CFrame.lookAt(position, target)
end

local function setEnabled(On: boolean)
	if On == enabled then
		return
	end

	enabled = On

	local camera = WKS.CurrentCamera

	if On then
		if os.clock() - offAt > KEEP_ANGLE then
			findFacing()
		end

		local start = getRoot()

		normalSpot = if start then camera.CFrame - start.Position else nil
		camera.CameraType = Enum.CameraType.Scriptable

		RNS:BindToRenderStep('Top View', Enum.RenderPriority.Camera.Value + 1, render)

		CAS:BindAction('Top View Zoom', function(Action: string, State: Enum.UserInputState, Input: InputObject)
			if State == Enum.UserInputState.Change then
				height = math.clamp(height - Input.Position.Z * ZOOM_STEP, MIN_HEIGHT, MAX_HEIGHT)
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.UserInputType.MouseWheel)

		CAS:BindAction('Top View Steps', function(Action: string, State: Enum.UserInputState)
			if State == Enum.UserInputState.Begin then
				local index = 1

				for step, level in ZOOM_LEVELS do
					if height >= level - 1 then
						index = step
					end
				end

				height = ZOOM_LEVELS[index % #ZOOM_LEVELS + 1]
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonR3)

		pinch = UIS.TouchPinch:Connect(function(Touches, Scale, Velocity, State, Processed)
			if Processed then
				return
			end

			if State == Enum.UserInputState.Begin then
				pinchStart = height
			elseif State == Enum.UserInputState.Change and Scale > 0 then
				height = math.clamp(pinchStart / Scale, MIN_HEIGHT, MAX_HEIGHT)
			end
		end)
	else
		RNS:UnbindFromRenderStep('Top View')
		CAS:UnbindAction('Top View Zoom')
		CAS:UnbindAction('Top View Steps')

		if pinch then
			pinch:Disconnect()
			pinch = nil
		end

		offAt = os.clock()
		camera.CameraType = Enum.CameraType.Custom

		local root = getRoot()
		local saved = normalSpot

		normalSpot = nil

		if saved and root then
			-- same angle and distance as before, wherever the character is now
			camera.CFrame = saved + root.Position
		elseif root then
			camera.CFrame = CFrame.lookAt((root.CFrame * CFrame.new(0, 6, 16)).Position, root.Position + Vector3.new(0, 2, 0))
		end
	end

	CAM_CSignals.ViewChanged:Fire(On)
end

local function refresh()
	-- wait for the frame to end: picking a new item stops and starts placing in one go,
	-- and that must not flick the camera out of top view and back
	if refreshQueued then
		return
	end

	refreshQueued = true

	task.defer(function()
		refreshQueued = false

		local busy = building or placing

		-- opening the shop ends build mode, but the camera stays put until the shop closes
		if not busy and shopping and enabled then
			return
		end

		setEnabled(busy and wanted)
	end)
end

function CameraServiceClient:Init()
	BLD_CSignals.ModeChanged:Connect(function(Mode)
		building = Mode ~= 'None'
		refresh()
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		placing = Id ~= nil
		refresh()
	end)

	task.spawn(function()
		local catalogue = plr:WaitForChild('PlayerGui'):WaitForChild('HUD'):WaitForChild('Catalogue') :: GuiObject

		catalogue:GetPropertyChangedSignal('Visible'):Connect(function()
			shopping = catalogue.Visible
			refresh()
		end)
	end)

	CAM_CSignals.ViewToggled:Connect(function()
		wanted = not wanted
		refresh()
	end)

	CAM_CSignals.Turned:Connect(function()
		facing = CFrame.Angles(0, math.rad(90), 0):VectorToWorldSpace(facing)

		-- normal view: swing the player's own camera a quarter turn around the character.
		-- Roblox's camera ignores a new CFrame, so it is set while Scriptable and handed back a frame later.
		if not enabled then
			local camera = WKS.CurrentCamera
			local root = getRoot()
			local centre = if root then root.Position else camera.Focus.Position
			local pivot = CFrame.new(centre)
			local goal = pivot * CFrame.Angles(0, math.rad(90), 0) * pivot:Inverse() * camera.CFrame

			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = goal

			task.spawn(function()
				RNS.RenderStepped:Wait()

				if not enabled then
					camera.CameraType = Enum.CameraType.Custom
					camera.CFrame = goal
				end
			end)
		end
	end)

	plr.CharacterRemoving:Connect(function()
		building = false
		placing = false
		refresh()
	end)
end

function CameraServiceClient:IsTopView(): boolean
	return enabled
end

return CameraServiceClient
