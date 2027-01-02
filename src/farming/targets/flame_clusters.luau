return function(context)
	return function(opts, tracked)
		local flameClusters = {}
		local bestCluster

		for k, flame in pairs(tracked.flames) do
			local flameIsObject = type(flame) ~= "number"

			if flameIsObject then
				k = flame
			end

			if
				(
					not flameIsObject
						and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4))
					or not (not flameIsObject or not (k.Size > 1.4))
				)
				and (not opts.range or (opts.origin - k.Position).magnitude < opts.range)
				and not (
					(not opts.ignorefield or context.getFieldAt(k.Position))
						and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
					or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
				)
			then
				local joinedCluster

				for k2, cluster in pairs(flameClusters) do
					if (cluster[1].Position - k.Position).magnitude < 15 then
						table.insert(flameClusters[k2], k)
						joinedCluster = true
						break
					end
				end

				if not joinedCluster then
					table.insert(flameClusters, { k })
				end
			else
				tracked.flames[k] = nil
				tracked.flames[k.Position] = nil
			end
		end

		for _, cluster in pairs(flameClusters) do
			if not bestCluster or bestCluster[2] < #cluster then
				bestCluster = { cluster[1], #cluster }
			end
		end

		if bestCluster then
			return "Flame", bestCluster[1]
		end
	end
end
