--!strict
local FurnitureServiceClient = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local UIS = game:GetService('UserInputService')
local RNS = game:GetService('RunService')

local FUR_UTILS = require(RPS.Modules.Utils.FurnitureUtils)

local plr = PLS.LocalPlayer
local mouse = plr:GetMouse()

local templates = RPS:WaitForChild('Furniture')
local remotes = RPS.Remotes.FurnitureService

local preview: Model?
local selected: Model?
local position: Vector3?
local selection: Highlight?

-- clear selection
local function clearSelection()
	selected = nil

	if selection then
		selection:Destroy()
		selection = nil
	end
end

-- stop placing
function FurnitureServiceClient:StopPlacement()
	if preview then
		preview:Destroy()
		preview = nil
	end

	position = nil
end

-- update preview
function FurnitureServiceClient:UpdatePreview()
	local model = preview
	local camera = WKS.CurrentCamera

	position = nil

	if not model or not camera then
		return
	end

	local excluded: {Instance} = {model}

	if plr.Character then
		table.insert(excluded, plr.Character)
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = excluded

	local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
	local result = WKS:Raycast(
		ray.Origin,
		ray.Direction * 1000,
		params
	)

	if result then
		position = result.Position
		FUR_UTILS.PlaceFurniture(model, result.Position, 0)
	end
end

-- start placing
function FurnitureServiceClient:StartPlacement()
	FurnitureServiceClient:StopPlacement()
	clearSelection()

	local template = templates:FindFirstChild('Chair')

	if not template or not template:IsA('Model') then
		warn('Put a Chair model inside ReplicatedStorage.Furniture')
		return
	end

	local model = template:Clone()

	for _, child in model:GetDescendants() do
		if child:IsA('BasePart') then
			child.Anchored = true
			child.CanCollide = false
			child.CanTouch = false
			child.CanQuery = false
			child.Transparency = math.max(child.Transparency, 0.5)
		end

		if child:IsA('Seat') or child:IsA('VehicleSeat') then
			child.Disabled = true
		end
	end

	preview = model
	model.Parent = WKS

	FurnitureServiceClient:UpdatePreview()
end

-- select furniture
function FurnitureServiceClient:SelectFurniture()
	clearSelection()

	local folder = WKS:FindFirstChild(`Furniture_{plr.UserId}`)
	local target: Instance? = mouse.Target

	if not folder then
		return
	end

	while target and target ~= WKS do
		if target:IsA('Model') and target.Parent == folder then
			selected = target

			local highlight = Instance.new('Highlight')
			highlight.FillTransparency = 1
			highlight.Adornee = target
			highlight.Parent = target

			selection = highlight
			return
		end

		target = target.Parent
	end
end

-- initialize furniture service client-side
function FurnitureServiceClient:Init()
	RNS.RenderStepped:Connect(function()
		if preview then
			FurnitureServiceClient:UpdatePreview()
		end
	end)

	UIS.InputBegan:Connect(function(Input, Processed)
		if Processed then
			return
		end

		if Input.KeyCode == Enum.KeyCode.B then
			FurnitureServiceClient:StartPlacement()

		elseif Input.KeyCode == Enum.KeyCode.Q then
			FurnitureServiceClient:StopPlacement()
			clearSelection()

		elseif Input.KeyCode == Enum.KeyCode.R then
			if selected then
				remotes.RotateFurniture:FireServer(selected.Name)
			end

		elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
			if preview then
				FurnitureServiceClient:UpdatePreview()

				if position then
					remotes.PlaceFurniture:FireServer('Chair', position)
					FurnitureServiceClient:StopPlacement()
				end
			else
				FurnitureServiceClient:SelectFurniture()
			end
		end
	end)

	plr.CharacterRemoving:Connect(function()
		FurnitureServiceClient:StopPlacement()
		clearSelection()
	end)
end

return FurnitureServiceClient