--!strict
local FurnitureServiceClient = {}

local PLS = game:GetService('Players')
local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local CAS = game:GetService('ContextActionService')
local RNS = game:GetService('RunService')
local SDS = game:GetService('SoundService')
local UIS = game:GetService('UserInputService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local FRN_CSignals = require(script.Parent.FurnitureClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local SET_Client = require(RPS.Modules.Services.SettingsService.SettingsServiceClient)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)
local EFX_UTILS = require(RPS.Modules.Utils.EffectsUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local plr = PLS.LocalPlayer

local placing: string? = nil
local tint: Color3? = nil
local rotation = 0
local preview: Model? = nil
local highlight: Highlight? = nil
local priceLabel: TextLabel? = nil
local target: {Lot: Model, X: number, Z: number, Free: boolean, Fits: boolean}? = nil
local tapped: {Lot: Model, X: number, Z: number, Free: boolean, Fits: boolean}? = nil
local touchHook: RBXScriptConnection? = nil

-- how far (in studs) a second tap may land from the first and still count as "tap it again"
local TAP_SLACK = 2

local function nearTap(Spot: {X: number, Z: number}, Last: {X: number, Z: number}): boolean
	local sx, sz = FRN_UTILS.GetFootprint(placing :: string, rotation)

	return math.abs(Spot.X - Last.X) <= sx / 2 + TAP_SLACK and math.abs(Spot.Z - Last.Z) <= sz / 2 + TAP_SLACK
end

local function makePreview(Id: string): Model
	local model = (FRN_UTILS.GetAsset(Id) :: Model):Clone()

	for _, part in model:GetDescendants() do
		if part:IsA('BasePart') then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end

	model:SetAttribute('Tint', tint)
	BLD_UTILS.ApplyLook(model)

	highlight = Instance.new('Highlight')
	highlight.FillTransparency = 0.6
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.Parent = model

	local gui = Instance.new('BillboardGui')
	gui.Size = UDim2.fromOffset(240, 56)
	gui.StudsOffset = Vector3.new(0, 4, 0)
	gui.AlwaysOnTop = true
	gui.Adornee = model:FindFirstChild('Hitbox') :: BasePart
	gui.Parent = model

	local label = Instance.new('TextLabel')
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = ''
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Parent = gui

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(40, 30, 60)
	stroke.Parent = label

	priceLabel = label
	model.Parent = WKS.Temp

	return model
end

function FurnitureServiceClient:Init()
	FRN_CSignals.ItemSelected:Connect(function(Id)
		FurnitureServiceClient:StartPlacing(Id)
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		if Mode ~= 'None' then
			FurnitureServiceClient:StopPlacing()
		end
	end)

	plr.CharacterRemoving:Connect(function()
		FurnitureServiceClient:StopPlacing()
	end)
end

function FurnitureServiceClient:SetTint(Color: Color3?)
	tint = Color

	if preview then
		preview:SetAttribute('Tint', tint)
		BLD_UTILS.ApplyLook(preview)
	end
end

function FurnitureServiceClient:GetTint(): Color3?
	return tint
end

function FurnitureServiceClient:GetPlacing(): string?
	return placing
end

function FurnitureServiceClient:StartPlacing(Id: string)
	FurnitureServiceClient:StopPlacing()

	if not PLT_Client:GetPlot() then
		INT_CSignals.Notify:Fire('CLAIM A STREET FIRST! RIDE A CONVEYOR!', Color3.fromRGB(255, 90, 90), 'Error')
		return
	end

	if not FRN_CONFIGS.Items[Id] or not FRN_UTILS.GetAsset(Id) then
		return
	end

	PLT_Client:BringHome()

	placing = Id
	preview = makePreview(Id)

	CAS:BindAction('Furniture Input', function(Action: string, State: Enum.UserInputState, Input: InputObject)
		if State ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end

		if Input.KeyCode == Enum.KeyCode.Q or Input.KeyCode == Enum.KeyCode.ButtonB then
			FurnitureServiceClient:StopPlacing()
		elseif Input.KeyCode == Enum.KeyCode.R or Input.KeyCode == Enum.KeyCode.ButtonY then
			FurnitureServiceClient:Spin()
		else
			FurnitureServiceClient:Update()
			FurnitureServiceClient:Place()
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.UserInputType.MouseButton1, Enum.KeyCode.R, Enum.KeyCode.Q, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonB)

	touchHook = UIS.TouchStarted:Connect(function(Input: InputObject, Processed: boolean)
		if Processed or INP_UTILS.IsControlTouch(Input) or INP_UTILS.HasOtherTouch(Input) then
			return
		end

		INP_UTILS.SetTouch(Input)
		FurnitureServiceClient:Update()

		local spot = target

		-- a finger is never exact, so a second tap on or near the preview places it where it already is
		-- (only when it fits there; otherwise the tap just moves the preview)
		if spot and tapped and tapped.Fits and tapped.Lot == spot.Lot and nearTap(spot, tapped) then
			target = tapped
			tapped = nil
			FurnitureServiceClient:Place()
		else
			tapped = spot
		end
	end)

	RNS:BindToRenderStep('Furniture Update', Enum.RenderPriority.Input.Value + 1, function()
		FurnitureServiceClient:Update()
	end)

	FRN_CSignals.PlacingChanged:Fire(Id)
end

function FurnitureServiceClient:Spin()
	rotation = (rotation + 1) % 4
end

function FurnitureServiceClient:StopPlacing()
	CAS:UnbindAction('Furniture Input')

	if touchHook then
		touchHook:Disconnect()
		touchHook = nil
	end

	RNS:UnbindFromRenderStep('Furniture Update')

	if preview then
		preview:Destroy()
	end

	preview = nil
	highlight = nil
	priceLabel = nil
	target = nil
	tapped = nil

	if placing then
		placing = nil
		FRN_CSignals.PlacingChanged:Fire(nil)
	end
end

function FurnitureServiceClient:Update()
	local id = placing
	local model = preview

	if not id or not model then
		return
	end

	local lot, point = PLT_Client:PickLot()

	if not point or not lot then
		target = nil
		model:PivotTo(CFrame.new(0, -500, 0))
		return
	end

	local pos = GRD_UTILS.ToLocal(lot, point)
	local sx, sz = FRN_UTILS.GetFootprint(id, rotation)
	local free = SET_Client:Get('Snap') == false
	local x, z = FRN_UTILS.Place(lot, pos.X, pos.Z, sx, sz, free, id)
	local cost = FRN_CONFIGS.Items[id].Cost
	local fits = FRN_UTILS.CanPlace(lot, id, x, z, rotation)
	local good = fits and (DAT_Client:get('Dirhams') or 0) >= cost

	local placement = FRN_UTILS.GetCFrame(lot, id, x, z, rotation)

	if FRN_CONFIGS.Items[id].Hole then
		placement *= CFrame.new(0, (FRN_UTILS.GetHeight(id) - BLD_UTILS.GetCeiling(lot)) / 2, 0)
	end

	model:PivotTo(placement)
	target = {Lot = lot, X = if free then x else FRN_UTILS.Snap(pos.X, sx), Z = if free then z else FRN_UTILS.Snap(pos.Z, sz), Free = free, Fits = fits}

	if highlight then
		highlight.FillColor = good and Color3.fromRGB(90, 255, 120) or Color3.fromRGB(255, 70, 70)
	end

	if priceLabel then
		priceLabel.Text = fits and INT_UTILS.FormatNumber(cost)..' DIRHAMS' or 'NO ROOM!'
		priceLabel.TextColor3 = good and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 90, 90)
	end
end

function FurnitureServiceClient:Place()
	local id = placing
	local spot = target

	if not id or not spot then
		return
	end

	EFX_UTILS.PlaySound(SDS.Construction.Pop, GRD_UTILS.ToWorld(spot.Lot, Vector3.new(spot.X, 0, spot.Z)).Position)
	RPS.Remotes.FurnitureService.Place:FireServer(GRD_UTILS.GetLotKey(spot.Lot), id, spot.X, spot.Z, rotation, spot.Free, tint)
end

return FurnitureServiceClient
