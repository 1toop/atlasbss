return function(context)
	return function(opts, tracked, bestBloom)
		local Stem, bloomDistance

		for k in pairs(tracked.blooms) do
			Stem = k:FindFirstChild("Stem")

			if
				not (
					not Stem
					or (not opts.ignorefield or context.getFieldAt(Stem.Position)) and not (not opts.ignorefield and context.getFieldAt(
						Stem.Position
					) == context.currentField())
					or not (not opts.avoid or not context.isPathClear(Stem.Position, opts.avoid))
				)
			then
				bloomDistance = context.distanceTo(Stem.Position, true)

				if not bestBloom or bloomDistance < bestBloom.d then
					bestBloom = { d = bloomDistance, v = Stem }
				end
			end
		end

		return bestBloom
	end
end
