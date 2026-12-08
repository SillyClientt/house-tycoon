--!strict
local SocialServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

--// Modules
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local remotes = RPS.Remotes.SocialService

local window: Frame
local list: ScrollingFrame
local rowTemplate: Frame
local empty: TextLabel

local function render()
	for _, child in list:GetChildren() do
		if child:IsA('Frame') and child ~= rowTemplate then
			child:Destroy()
		end
	end

	local count = 0

	for _, plot in WKS.Plots:GetChildren() do
		local ownerId = plot:GetAttribute('Owner')
		local owner = if typeof(ownerId) == 'number' then PLS:GetPlayerByUserId(ownerId) else nil

		if owner then
			count += 1

			local mine = owner == plr
			local row = rowTemplate:Clone()
			local avatar = row:WaitForChild('Avatar') :: ImageLabel
			local go = row:WaitForChild('Go') :: TextButton
			local stats = owner:FindFirstChild('leaderstats')
			local houses = stats and stats:FindFirstChild('Houses') :: IntValue?

			row.Name = owner.Name
			row.LayoutOrder = if mine then 0 else count
			row.Visible = true;
			(row:WaitForChild('Owner') :: TextLabel).Text = string.upper(owner.DisplayName)..(if mine then ' (YOU)' else '');
			(row:WaitForChild('Info') :: TextLabel).Text = (if houses then houses.Value else 0)..' HOUSES BUILT'
			INT_UTILS.Skin(go, if mine then THEME.Colors.Sky else THEME.Colors.Berry, 16, 10);
			(go:WaitForChild('Label') :: TextLabel).Text = if mine then 'GO HOME' else 'VISIT'
			row.Parent = list

			task.spawn(function()
				local ok, image = pcall(PLS.GetUserThumbnailAsync, PLS, owner.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)

				if ok then
					avatar.Image = image
				end
			end)

			INT_UTILS.Bounce(go)

			go.Activated:Connect(function()
				remotes.Visit:FireServer(owner.UserId)
				window.Visible = false
			end)
		end
	end

	empty.Visible = count == 0
end

function SocialServiceClient:Init()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('Streets')
	local button = INT_UTILS.GetSideButton('Streets')

	window = gui:WaitForChild('Window') :: Frame
	list = INT_UTILS.HookWindow(window):WaitForChild('List') :: ScrollingFrame
	rowTemplate = list:WaitForChild('Row') :: Frame
	empty = list:WaitForChild('Empty') :: TextLabel

	button.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			INT_UTILS.Open(window)
			render()
		end
	end)
end

return SocialServiceClient
