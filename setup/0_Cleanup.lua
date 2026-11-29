for _, path in {{'ReplicatedStorage', 'Modules', 'Services', 'Interface', 'Build'}, {'ServerStorage', 'Modules', 'Services', 'PlotService', 'PlotContainer'}} do
	local object = game:GetService(path[1])
	for i = 2, #path do
		object = object and object:FindFirstChild(path[i])
	end
	if object then
		object:Destroy()
		print('Removed '..path[#path])
	end
end
