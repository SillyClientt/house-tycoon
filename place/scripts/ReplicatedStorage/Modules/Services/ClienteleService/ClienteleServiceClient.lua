--!strict
local ClienteleServiceClient = {}

--// Services
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

--// Modules
local CHR_UTILS = require(RPS.Modules.Utils.CharacterUtils)
local ANM_UTILS = require(RPS.Modules.Utils.AnimationUtils)

-- initialize clientele service client-side
function ClienteleServiceClient:Init()
	local client, animator = CHR_UTILS.Create('Male')
	client.Parent = WKS
	client:PivotTo(WKS:WaitForChild('Spawn').CFrame)

	local human = animator.Parent :: Humanoid
	human:MoveTo(WKS.Target.Position)

	ANM_UTILS.PlayAnimation(animator, RPS.Assets.Animations.Walk)
	human.MoveToFinished:Wait()
	ANM_UTILS.PlayAnimation(animator, RPS.Assets.Animations.Wait)

	local proxPrompt = Instance.new('ProximityPrompt')
	proxPrompt.Parent = client:FindFirstChild('HumanoidRootPart') :: BasePart

	proxPrompt.RequiresLineOfSight = false

	proxPrompt.Style = Enum.ProximityPromptStyle.Custom
	proxPrompt.ActionText = 'Talk'
	proxPrompt.ObjectText = ''
end

return ClienteleServiceClient
