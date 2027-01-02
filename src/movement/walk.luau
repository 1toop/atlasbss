return function(getHumanoid, distanceTo, connections, RunService)
	return function(target, timeout, range)
		if getHumanoid().Health == 0 then
			error("return", 0)
		end

		if range ~= 0 then
			if distanceTo(target, true) < (range or 5) then
				return
			end
		end

		getHumanoid():MoveTo(target)
		local now, finished = os.clock()

		connections:Add(
			"movetofinished",
			getHumanoid().MoveToFinished:Connect(function()
				finished = true
				connections:Cancel("movetofinished")
			end)
		)

		if timeout == true then
			timeout = 2 + distanceTo(target, true) / getHumanoid().WalkSpeed
		end

		while not finished do
			if not (not (os.clock() - now < (timeout or 5)) or not (getHumanoid().Health > 0)) then
				if range == 0 then
					RunService.Heartbeat:Wait()
					continue
				elseif (range or 5) < distanceTo(target, true) then
					RunService.Heartbeat:Wait()
					continue
				end
			end

			break
		end

		if range == 0 then
			local elapsed = os.clock() - now
			local timeLimit = timeout or 5

			if timeLimit <= elapsed then
				error("return", 0)
			end
		elseif not ((range or 5) < distanceTo(target, true)) then
			if (timeout or 5) <= os.clock() - now then
				error("return", 0)
				return
			end
		else
			error("return", 0)
			return
		end
	end
end
