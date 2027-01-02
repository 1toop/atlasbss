return function(getConfig, getTracked, getCurrentField, getHumanoid, getFieldAt, isPathClear, distanceTo, lobByIcon)
	return function(opts)
		if
			not getConfig().autofarm.farmlobs
			or opts.loot
			or opts.loot2
			or opts.petals
			or opts.dupedtokens
			or opts.dupedtokensquest
			or opts.combo
			or opts.ignorefield
			or opts.ignoreflower
			or opts.rbc
			or opts.nowait
		then
			return
		end

		local best, bestPriority, bestArrival
		local now = os.clock()
		local speed = getHumanoid().WalkSpeed

		for id, lob in pairs(getTracked().lobs) do
			if lob.End <= now then
				getTracked().lobs[id] = nil
				continue
			end

			local name = lobByIcon[string.match(lob.Icon, "%d+")]
			if not name or getConfig().autofarm.lobsblacklist and getConfig().autofarm.lobsblacklist[name] then
				continue
			end

			if
				getFieldAt(lob.Position) ~= getCurrentField()
				or opts.range and (opts.origin - lob.Position).magnitude > opts.range
				or opts.avoid and isPathClear(lob.Position, opts.avoid)
			then
				continue
			end

			local distance = distanceTo(lob.Position, true)
			local arrival = distance < 4 and now or speed > 0 and now + (distance - 4 + 0.1) / speed or math.huge
			local priority = getConfig().autofarm.lobpriorities and getConfig().autofarm.lobpriorities[name] or 1

			if
				arrival < lob.End
				and (
					not best
					or priority > bestPriority
					or priority == bestPriority
						and (lob.End < best.End or lob.End == best.End and arrival < bestArrival)
				)
			then
				best = lob
				bestPriority = priority
				bestArrival = arrival
			end
		end

		return best
	end
end
