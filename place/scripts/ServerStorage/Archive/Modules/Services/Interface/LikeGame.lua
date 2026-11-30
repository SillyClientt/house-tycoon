--!strict
local TPHome = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local GRP = game:GetService('GroupService')
local PPS = game:GetService('ProximityPromptService')

local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local likeGame = gui:WaitForChild('LikeGame')

local tweens: {[Instance]: Tween} = {}

-- rotate button on hover
local function addButtonEffect(Button: ImageButton)
	local size = Button.Size

	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
			Rotation = 5,
			Size = UDim2.fromScale(size.X.Scale * 1.1,size.Y.Scale * 1.1)
		})
		tweens[Button] = tween
		tween:Play()
	end)
	Button.MouseLeave:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {
			Rotation = 0,
			Size = size
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- initialize home teleport ui
function TPHome:Init()
	addButtonEffect(likeGame.Close)
	addButtonEffect(likeGame.Objective.Like)
	
	likeGame.Close.Activated:Connect(function()
		likeGame.Visible = false
	end)

	likeGame.Objective.Like.Activated:Connect(function()
		local status = GRP:PromptJoinAsync(348279)
		
		if status == Enum.GroupMembershipStatus.Joined then
			INT_CSignals.Notify:Fire('Like and join again for the reward!')
			likeGame.Visible = false
		end
	end)
	
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Player ~= plr then
			return
		end
		
		if Prompt:HasTag('JoinGroupPrompt') then
			if likeGame.Visible then
				return
			end
			
			likeGame.Visible = true
			
			Prompt.PromptHidden:Once(function()
				likeGame.Visible = false
			end)
		end
	end)
end

return TPHome
