--!strict
local PathfindingUtils = {}

type WaypointGraph = {
	[Vector3Value]: {Vector3Value}
}

-- create a graph of waypoints from a folder of waypoints
function PathfindingUtils.GenerateWaypointGraph(WaypointsFolder: Folder): WaypointGraph
	local graph: WaypointGraph = {}
	local grid: {
		[number]: {
			[number]: Vector3Value
		}
	} = {}

	-- Build X/Z lookup table once.
	for _, xFolder in WaypointsFolder:GetChildren() do
		if not xFolder:IsA("Folder") then
			continue
		end

		local x = tonumber(xFolder.Name:match("^X(%-?%d+)$"))

		if not x then
			continue
		end

		grid[x] = {}

		for _, point in xFolder:GetChildren() do
			if not point:IsA("Vector3Value") then
				continue
			end

			local z = tonumber(point.Name:match("^Spawn(%-?%d+)$"))

			if not z then
				continue
			end

			grid[x][z] = point
			graph[point] = {}
		end
	end


	local function getWaypoint(
		x: number,
		z: number
	): Vector3Value?

		local column = grid[x]

		if not column then
			return nil
		end

		return column[z]
	end


	local function addConnection(
		a: Vector3Value,
		b: Vector3Value?
	)
		if not b then
			return
		end

		table.insert(graph[a], b)
	end


	-- Compile connections once.
	for x, column in grid do
		for z, point in column do

			-- Horizontal roads.
			addConnection(point, getWaypoint(x - 1, z))
			addConnection(point, getWaypoint(x + 1, z))

			-- Vertical roads.
			--
			-- A missing Z means there is a gap in the road,
			-- so we DO NOT skip over it.
			addConnection(point, getWaypoint(x, z - 1))
			addConnection(point, getWaypoint(x, z + 1))
		end
	end
	
	return graph
end

-- get the path from a to b using a graph of waypoints
function PathfindingUtils.GetPath(
	Origin: Vector3Value,
	Destination: Vector3Value,
	Waypoints: WaypointGraph
): {Vector3Value}

	if Origin == Destination then
		return {}
	end

	-- Array queue + head index is substantially better than
	-- repeatedly calling table.remove(queue, 1).
	local queue: {Vector3Value} = {Origin}
	local head = 1

	local visited: {[Vector3Value]: boolean} = {
		[Origin] = true
	}

	local previous: {[Vector3Value]: Vector3Value} = {}

	while head <= #queue do
		local current = queue[head]
		head += 1

		local neighbors = Waypoints[current]

		if not neighbors then
			continue
		end

		for _, neighbor in neighbors do
			if visited[neighbor] then
				continue
			end

			visited[neighbor] = true
			previous[neighbor] = current

			-- Target found.
			if neighbor == Destination then
				local reversePath: {Vector3Value} = {}

				local node = Destination

				while node ~= Origin do
					table.insert(reversePath, node)

					local previousNode = previous[node]

					if not previousNode then
						warn("Failed to reconstruct NPC path")
						return {}
					end

					node = previousNode
				end

				-- Reverse without table.insert(path, 1, ...)
				-- because inserting at index 1 repeatedly shifts
				-- the entire array.
				local path: {Vector3Value} = {}

				for i = #reversePath, 1, -1 do
					table.insert(path, reversePath[i])
				end

				return path
			end

			table.insert(queue, neighbor)
		end
	end

	warn(
		`No NPC path from {Origin:GetFullName()} to {Destination:GetFullName()}`
	)

	return {}
end

-- get a random position for a positions folder
function PathfindingUtils.GetRandomPos(Positions: Folder): (Vector3, Vector3Value)
	local folders = Positions:GetChildren() :: {Folder}
	local xFolder = folders[math.random(1, #folders)]:GetChildren() :: {Vector3Value}
	local posV = xFolder[math.random(1, #xFolder)]
	return posV.Value, posV
end

return PathfindingUtils
