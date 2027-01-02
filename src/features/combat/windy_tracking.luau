return function(context)
	return function(field, cloudPosition, skipWindy)
		if cloudPosition then
			for cloud in pairs(context.tracked().clouds) do
				local plane = cloud:FindFirstChild("Plane")
				if plane and (cloudPosition - plane.Position).magnitude < 10 then
					return true
				end
			end
		end

		if not skipWindy then
			for bee in pairs(context.tracked().windymob) do
				local level = bee.Level.Value
				if
					context.cfg().combat.windymin <= level
					and level <= context.cfg().combat.windymax
					and (not field or context.getFieldAt(bee.HumanoidRootPart.Position) == field)
				then
					return true
				end
			end
		end
	end
end
