return function(context)
	return function(opts, tracked, autofarm, bestTarget)
		local showerWalkTime, start, showerArrival, showerScore

		if not opts.nowait and autofarm.farmshowers then
			for k, shower in pairs(tracked.showers) do
				showerWalkTime = context.distanceTo(k.Position, true) / context.getHumanoid().WalkSpeed
				start = k.Name == true and k.Start or shower
				showerArrival = os.time() + showerWalkTime

				if showerArrival < start + 1.9 then
					showerScore = start + showerWalkTime + (start + 1.9 - showerArrival)

					if
						(not bestTarget or showerScore < bestTarget.score)
						and not (
							(not opts.ignorefield or context.getFieldAt(k.Position))
								and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
						)
					then
						bestTarget = { v = k, score = showerScore }
					end
				end
			end

			if bestTarget then
				return "Shower", bestTarget.v
			end
		end

		return nil, nil, bestTarget
	end
end
