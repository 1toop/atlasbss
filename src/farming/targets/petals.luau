return function(context)
	return function(opts, tracked, autofarm, bestTarget)
		local petalDistance

		if not (not autofarm.farmblooms and not autofarm.farmpetals and not opts.petals) then
			for k in pairs(tracked.petals) do
				if not context.touchedMarks[k] and (k.Name == true or not k:FindFirstChild("CollectSound")) then
					if
						(not opts.ignorefield or context.getFieldAt(k.Position))
						and (k.Name ~= true or k.ZoneName ~= context.currentFieldName())
					then
						if
							k.Name == true
							or not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
						then
							continue
						end
					end

					if not opts.avoid or not context.isPathClear(k.Position, opts.avoid) then
						petalDistance = context.distanceTo(k.Position, true)

						if not bestTarget or petalDistance < bestTarget.d then
							bestTarget = { d = petalDistance, v = k }
						end
					end
				end
			end

			if bestTarget then
				return "Petal", bestTarget.v
			end
		end

		return nil, nil, bestTarget
	end
end
