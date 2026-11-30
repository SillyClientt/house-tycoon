--!strict
local AnimationUtils = {}

local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService("TweenService")

local anims: {[Animator]: AnimationTrack} = {}
local secondary: {[Animator]: AnimationTrack} = {}

-- play animation on character model
function AnimationUtils.PlayAnimation(Animator: Animator, Animation: Animation, FadeIn: number?): AnimationTrack
	if anims[Animator] then
		if anims[Animator].Animation == Animation and anims[Animator].IsPlaying then
			return anims[Animator]
		end
		
		anims[Animator]:Stop()
		anims[Animator]:Destroy()
	end
	
	local track = Animator:LoadAnimation(Animation)
	track.Priority = Enum.AnimationPriority.Action
	anims[Animator] = track
	
	track:Play(FadeIn)
	
	return track
end

-- play secondary animation
function AnimationUtils.PlaySecondaryAnimation(Animator: Animator, Animation: Animation, FadeIn: number?): AnimationTrack
	if secondary[Animator] then
		if secondary[Animator].Animation == Animation and secondary[Animator].IsPlaying then
			return secondary[Animator]
		end
		
		secondary[Animator]:Stop()
		secondary[Animator]:Destroy()
	end
	
	local track = Animator:LoadAnimation(Animation)
	track.Priority = Enum.AnimationPriority.Action2
	secondary[Animator] = track
	
	track:Play(FadeIn)
	
	return track
end

-- stop all animations
function AnimationUtils.StopAll(Animator: Animator)
	if anims[Animator] then
		anims[Animator]:Stop()
		anims[Animator]:Destroy()
	end
	
	if secondary[Animator] then
		secondary[Animator]:Stop()
		secondary[Animator]:Destroy()
	end
end

-- get animation from path
function AnimationUtils.GetAnimationFromPath(Path: {string}): Animation
	local current = RPS.Assets.Animations
	for _, name in Path do
		current = current:FindFirstChild(name)
		
		if not current then
			break
		end
		
		if current:IsA('Animation') then
			return current
		end
	end
	
	error('Animation not found')
end

-- play in parallel
function AnimationUtils.PlayInParallel(Animator: Animator, Animation: Animation, FadeIn: number?, Priority: Enum.AnimationPriority?): AnimationTrack
	local track = Animator:LoadAnimation(Animation)
	track.Priority = Priority or Enum.AnimationPriority.Action4
	track:Play(FadeIn)
	
	return track
end

return AnimationUtils
