return function(context)
	return function(bubble, distance)
		if bubble.Name ~= true or not bubble.End then
			return true
		end

		local remaining = bubble.End - os.clock()
		local travel = math.max(distance - 8.5, 0)
		if travel == 0 then
			return remaining >= 0
		end

		local speed = context.getHumanoid().WalkSpeed
		return speed > 0 and remaining >= travel / speed
	end
end
