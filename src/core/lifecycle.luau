return function(threads, connections)
	threads.Add = function(manager, threadId, callback)
		local thread = task.spawn(callback)

		if thread then
			manager.list[threadId] = thread
		end
	end

	threads.Get = function(manager, threadId)
		return manager.list[threadId]
	end

	threads.Cancel = function(manager, threadId)
		local thread = manager.list[threadId]

		if thread then
			pcall(function()
				task.cancel(thread)
			end)

			manager.list[threadId] = nil
		end
	end

	threads.CancelAll = function(manager)
		for k, thread in pairs(manager.list) do
			pcall(function()
				task.cancel(thread)
			end)

			manager.list[k] = nil
		end
	end

	connections.Add = function(manager, connectionId, connection)
		manager.list[connectionId] = connection
	end

	connections.Get = function(manager, connectionId)
		return manager.list[connectionId]
	end

	connections.Cancel = function(manager, connectionId)
		local connection = manager.list[connectionId]

		if connection then
			pcall(function()
				connection:Disconnect()
			end)

			manager.list[connectionId] = nil
		end
	end

	connections.CancelAll = function(manager)
		for k, connection in pairs(connections.list) do
			pcall(function()
				connection:Disconnect()
			end)

			manager.list[k] = nil
		end
	end
end
