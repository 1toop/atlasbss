return function(context)
	return function(opts, tracked, autofarm, bestTarget)
		local coconutWalkTime, start6, coconutArrival, coconutScore

		if
			not opts.nowait and autofarm.farmcoconuts
			or not (
				not context.cfg().convert.coconut
				or not (
					context.cfg().convert.coconutAt
					<= context.localPlayer.CoreStats.Pollen.Value
						/ context.localPlayer.CoreStats.Capacity.Value
						* 100
				)
			)
		then
			for k, coconut in pairs(tracked.coconuts) do
				coconutWalkTime = context.distanceTo(k.Position, true) / context.getHumanoid().WalkSpeed
				start6 = k.Name == true and k.Start or coconut
				coconutArrival = os.time() + coconutWalkTime

				if coconutArrival < start6 + 2.4 then
					coconutScore = start6 + coconutWalkTime + (start6 + 2.4 - coconutArrival)

					if
						(not bestTarget or coconutScore < bestTarget.score)
						and not (
							(not opts.ignorefield or context.getFieldAt(k.Position))
								and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
						)
					then
						bestTarget = { v = k, score = coconutScore }
					end
				end
			end

			if bestTarget then
				return "Coconut", bestTarget.v
			end
		end

		return nil, nil, bestTarget
	end
end
