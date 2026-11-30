--!strict
local Decorate = {}

local PPS = game:GetService('ProximityPromptService')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local PLS = game:GetService('Players')
local STG = game:GetService('StarterGui')

local INT_UTILS = require(RPS.Modules.Services.InterfaceService.InterfaceUtils)
local STT_CONFIGS = require(RPS.Modules.Services.StationService.StationConfigs)
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local DAT_Client = require(RPS.Modules.Packages.DataService).client

local plr = PLS.LocalPlayer :: Player
local hud = plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(STG.HUD)
local decorate = hud:WaitForChild('Decorate')
local scroller = decorate:WaitForChild('Scroller')
local itemTemplate = scroller:WaitForChild('Empty')

local activeType = 'Bed'
local selected = itemTemplate
local activePrompt: ProximityPrompt?

local preview: Model?

local prevTransparencies: {[BasePart]: number} = {}

-- select new item
local function selectNew(ItemButton: typeof(selected))
	if selected and selected.Parent then
		selected.UIStroke.Transparency = .5
		selected.More.Visible = false
	end

	selected = ItemButton
	ItemButton.UIStroke.Transparency = 0
end

-- show holo
local function showHolo(Decoration: string, Pivot: BasePart)
	if preview then
		preview:Destroy()
		preview = nil
	end
	
	local hoverModel = Decoration and RPS.Assets.Models.Decorations:FindFirstChild(Decoration) :: Model

	if not hoverModel then
		return
	end

	local clone = hoverModel:Clone()
	local human = clone:FindFirstChildOfClass('Humanoid')

	if not human then
		Instance.new('Humanoid', clone)
	end

	for _, child in clone:GetChildren() :: {BasePart} do
		if not child:IsA('BasePart') or child == clone.PrimaryPart then
			continue
		end

		child.Transparency = 0.99
	end
	
	local highlight = Instance.new('Highlight')
	
	highlight.FillColor = Color3.new(0.240909, 0.874708, 1)
	highlight.FillTransparency = 0.5

	highlight.Parent = clone

	clone:PivotTo(Pivot:GetPivot())
	clone.Parent = WKS.Temp
	
	preview = clone
end

-- hide model
local function hide(Model: Model)
	for _, child in Model:GetChildren() do
		if not child:IsA('BasePart') then
			continue
		end
		
		if prevTransparencies[child] then
			continue
		end
		
		prevTransparencies[child] = child.Transparency
		child.Transparency = 1
	end
end

-- show saved models
local function showSaved()
	for child, trans in prevTransparencies do
		child.Transparency = trans
		prevTransparencies[child] = nil
	end
end

-- preview model
local function previewModel(Decoration: string, Pivot: BasePart)
	local oldModel = (Pivot.Parent :: Folder):FindFirstChildOfClass('Model')
	
	if oldModel then
		hide(oldModel)
	end
	
	if preview then
		preview:Destroy()
		preview = nil
	end
	
	local decorConfig = STT_CONFIGS.Decorations[Decoration]
	
	if not decorConfig then
		return
	end
	
	local decorModel =	decorConfig.Model

	local clone = decorModel:Clone()

	local purchased = DAT_Client:get('DecorationsPurchased')
	
	if not table.find(purchased, Decoration) then
		local highlight = Instance.new('Highlight')
		highlight.FillColor = Color3.new(0.986572, 0.0886244, 0.188876)
		highlight.FillTransparency = 0.75

		highlight.Parent = clone
	end

	clone:PivotTo(Pivot:GetPivot())
	clone.Parent = WKS.Temp

	preview = clone
end

-- update decoration buttons
local function updateDecorationsUI(Pivot: BasePart)
	for _, child in scroller:GetChildren() do
		if child == itemTemplate or not child:IsA('TextButton') then
			continue
		end
		
		child:Destroy()
	end

	decorate.Title.Text = activeType:upper()

	local equippedData = DAT_Client:get('EquippedDecorations')
	
	for decor, decorConfig in STT_CONFIGS.Decorations do
		if decorConfig.Type ~= activeType then
			continue
		end
		
		local clone = itemTemplate:Clone()
		clone.Name = decor
		clone.Empty.Visible = false
		clone.Details.Visible = true
		clone.Details.Title.Text = decorConfig.Name
		clone.Details.Icon.Image = decorConfig.Icon
		
		clone.ZIndex = -decorConfig.Cost
		clone.LayoutOrder = decorConfig.Cost
		
		clone.More.Buy.Amount.Text = RWD_UTILS.ToString(decorConfig.Cost)
		clone.More.Icon.Image = decorConfig.Bonus and decorConfig.Bonus.Icon or ''
		clone.More.Amount.Text = decorConfig.Bonus and decorConfig.Bonus.Text or 'NO BONUS'
		clone.More.Description.Text = decorConfig.Description
		clone.UIStroke.Transparency = .5
		
		clone.More.Buy.Visible = not table.find(DAT_Client:get('DecorationsPurchased'), decor)
		clone.More.Visible = DAT_Client:get('EquippedDecorations')[decorConfig.Type] == decor

		clone.MouseEnter:Connect(function()
			clone.UIStroke.Transparency = 0
		end)
		
		clone.MouseLeave:Connect(function()
			if selected == clone then
				return
			end
			
			clone.UIStroke.Transparency = .5
		end)
		
		clone.Activated:Connect(function()
			selectNew(clone)
			
			clone.More.Visible = true
			
			local decorData = DAT_Client:get('DecorationsPurchased')
			local equippedData = DAT_Client:get('EquippedDecorations')
			
			if equippedData[decorConfig.Type] == decor then
				if preview then
					preview:Destroy()
					preview = nil
				end
				
				showSaved()
				return
			end
			
			if table.find(decorData, decor) then
				RPS.Remotes.StationService.EquipDecoration:FireServer(decor)
			else
				previewModel(decor, Pivot)
			end
		end)
		
		clone.More.Buy.Activated:Connect(function()
			RPS.Remotes.StationService.BuyDecoration:FireServer(decor)
		end)
		
		clone.Parent = scroller
		
		if equippedData[decorConfig.Type] == decor then
			selectNew(clone)
		end
	end
end

-- update current
local function updateCurrentUI()
	local decorData = DAT_Client:get('DecorationsPurchased')
	
	for _, button in scroller:GetChildren() :: {typeof(itemTemplate)} do
		if button == itemTemplate or not button:IsA('TextButton') then
			continue
		end
		
		local config = STT_CONFIGS.Decorations[button.Name]
		button.More.Buy.Visible = not table.find(decorData, button.Name)

		if not preview then
			continue
		end

		if selected == button and preview.Name == button.Name then
			preview:Destroy()
			preview = nil
		end
	end
end

-- initialize decorate ui
function Decorate:Init()
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Player ~= plr then
			return
		end
		
		if decorate.Visible then
			return
		end
		
		if not Prompt:HasTag('DecorationPrompt') then
			return
		end
		
		local station = Prompt:FindFirstAncestorWhichIsA('Model') :: Model
		
		if station:GetAttribute('Player') ~= plr.Name then
			INT_CSignals.Notify:Fire('This is not your station!')
			return
		end
		
		local config = STT_CONFIGS.Decorations[Prompt:GetAttribute('HoverDecor') :: string]
		activeType = config.Type
		
		local pivot = Prompt:FindFirstAncestorWhichIsA('BasePart') :: BasePart
		updateDecorationsUI(pivot)
		
		decorate.Visible = true
	end)

	PPS.PromptShown:Connect(function(Prompt)
		if not Prompt:HasTag('DecorationPrompt') then
			return
		end
		
		local station = Prompt:FindFirstAncestorWhichIsA('Model') :: typeof(RPS.Assets.Models.Stations.Normal)
		
		activePrompt = Prompt
		
		if station:GetAttribute('Player') ~= plr.Name then
			return
		end
		
		local hoverModelName = Prompt:GetAttribute('HoverDecor') :: string?
		
		if not hoverModelName then
			return
		end

		local config = STT_CONFIGS.Decorations[hoverModelName]
		local folder = station.Decorations:FindFirstChild(config.Type) :: Folder

		if folder:FindFirstChildOfClass('Model') then
			return
		end
		
		local pivot = Prompt:FindFirstAncestorWhichIsA('BasePart') :: BasePart
		
		showHolo(hoverModelName, pivot)
	end)
	
	PPS.PromptHidden:Connect(function(Prompt: ProximityPrompt)
		if not Prompt:HasTag('DecorationPrompt') then
			return
		end
		
		if preview then
			preview:Destroy()
			preview = nil
		end
		
		activePrompt = nil
		
		decorate.Visible = false
		
		showSaved()
	end)
	
	itemTemplate.Activated:Connect(function()
		RPS.Remotes.StationService.UnequipDecoration:FireServer(activeType)
		
		selectNew(itemTemplate)
		
		if activePrompt then
			showHolo(activePrompt:GetAttribute('HoverDecor') :: string, activePrompt:FindFirstAncestorWhichIsA('BasePart') :: BasePart)
		end
	end)
	
	DAT_Client:getChangedSignal('DecorationsPurchased'):Connect(function()
		updateCurrentUI()
	end)
	DAT_Client:getChangedSignal('EquippedDecorations'):Connect(function()
		updateCurrentUI()
	end)
end

return Decorate