--!optimize 2

-- types
export type Signal<Parameters...> = {
	Connect: typeof(
		-- connects a function
		function(signal: Signal<Parameters...>, callback: (Parameters...) -> ()): Connection end
	),
	Once: typeof(
		function(signal: Signal<Parameters...>, callback: (Parameters...) -> ()): Connection end
	),
	Wait: typeof(
		function(signal: Signal<Parameters...>): Parameters... end
	),

	Fire: typeof(
		function(signal: Signal<Parameters...>, ...: Parameters...) end
	),

	DisconnectAll: typeof(
		-- erases all connections
		function(signal: Signal<Parameters...>) end
	),
	Destroy: typeof(
		-- erases all connections and methods
		function(signal: Signal<Parameters...>) end
	)
}
export type Connection = {
	Signal: Signal,
	Connected: boolean,
	Disconnect: typeof(
		-- removes the connection from the signal
		-- <strong>The connection’s data remains.</strong>
		function(connection: Connection) end
	)
}
type CreateSignal = typeof(
	-- creates a new signal
	function(): Signal end
)

-- spawn function
local spawnThread = if script:GetAttribute("Deferred") then task.defer else task.spawn

-- setup reusable callback threads
local threads = {}

local function reusableThreadCall(callback, thread, ...)
	callback(...)
	table.insert(threads, thread)
end
local function reusableThread()
	while true do
		reusableThreadCall(coroutine.yield())
	end
end

-- connection methods
local function disconnect(connection)
	-- verify connection
	if not connection.Connected then return end

	-- remove connection
	connection.Connected = nil

	local signal = connection.Signal
	local previous = connection.Previous
	local next = connection.Next
	if previous then
		previous.Next = next
	else
		signal.Tail = next
	end
	if next then
		next.Previous = previous
	else
		signal.Head = previous
	end
end

-- signal methods
local Signal = {}
Signal.__index = Signal

Signal.Connect = function(signal, callback)
	-- linked list head
	local head = signal.Head

	-- create connection
	local connection = {
		Signal = signal,
		Previous = head,

		Callback = callback,

		Connected = true,
		Disconnect = disconnect
	}

	-- add connection
	if head then
		head.Next = connection
	else
		signal.Tail = connection
	end
	signal.Head = connection

	-- return connection
	return connection
end
Signal.Once = function(signal, callback)
	-- linked list head
	local head = signal.Head

	-- create connection
	local connection
	connection = {
		Signal = signal,
		Previous = head,

		Callback = function(...)
			-- verify connection
			if not connection.Connected then return end

			-- remove connection
			connection.Connected = false

			local previous = connection.Previous
			local next = connection.Next
			if previous then
				previous.Next = next
			else
				signal.Tail = next
			end
			if next then
				next.Previous = previous
			else
				signal.Head = previous
			end

			-- fire callback
			callback(...)
		end,

		Connected = true,
		Disconnect = disconnect
	}

	-- add connection
	if head then
		head.Next = connection
	else
		signal.Tail = connection
	end
	signal.Head = connection

	-- return connection
	return connection
end
Signal.Wait = function(signal)
	-- save this thread to resume later
	local thread = coroutine.running()

	-- linked list head
	local head = signal.Head

	-- create connection
	local connection
	connection = {
		Previous = head,

		Callback = function(...)
			-- remove connection
			connection.Connected = false

			local previous = connection.Previous
			local next = connection.Next
			if previous then
				previous.Next = next
			else
				signal.Tail = next
			end
			if next then
				next.Previous = previous
			else
				signal.Head = previous
			end

			-- resume the thread
			if coroutine.status(thread) == "suspended" then -- to avoid creating new threads
				task.spawn(thread, ...)
			end
		end
	}

	-- add connection
	if head then
		head.Next = connection
	else
		signal.Tail = connection
	end
	signal.Head = connection

	return coroutine.yield()
end

Signal.Fire = function(signal, ...)
	local connection = signal.Tail
	while connection do
		local length = #threads
		if length == 0 then
			local thread = coroutine.create(reusableThread)
			coroutine.resume(thread) -- initialize
			spawnThread(thread, connection.Callback, thread, ...)
		else
			local thread = threads[length]
			threads[length] = nil -- remove from free threads list
			spawnThread(thread, connection.Callback, thread, ...)
		end
		-- traverse
		connection = connection.Next
	end
end

Signal.DisconnectAll = function(signal)
	-- remove all connections
	local connection = signal.Tail
	while connection do
		-- save next connection
		local nextConnection = connection.Next
		-- remove data and pointers
		connection.Connected = nil
		connection.Next = nil
		connection.Previous = nil
		-- traverse
		connection = nextConnection
	end
	-- remove signal’s references
	signal.Tail = nil
	signal.Head = nil
end
Signal.Destroy = function(signal)
	-- remove all connections
	local connection = signal.Tail
	while connection do
		-- save next connection
		local nextConnection = connection.Next
		-- remove data and pointers
		connection.Connected = nil
		connection.Next = nil
		connection.Previous = nil
		-- traverse
		connection = nextConnection
	end
	-- remove signal’s references
	signal.Tail = nil
	signal.Head = nil

	-- unlink signal methods
	setmetatable(signal, nil)
end

-- signal creation function
return function()
	return setmetatable({}, Signal)
end :: CreateSignal
