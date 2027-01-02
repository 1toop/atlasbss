return function(getConfig, farmPriorityNames)
	return function()
		local order = {}
		local seen = {}
		local saved = getConfig().autofarm.farmpriorities

		if type(saved) == "string" then
			for name in string.gmatch(saved, "[^,]+") do
				if table.find(farmPriorityNames, name) and not seen[name] then
					table.insert(order, name)
					seen[name] = true
				end
			end
		end

		for index, name in ipairs(farmPriorityNames) do
			if not seen[name] then
				local previous = index > 1 and table.find(order, farmPriorityNames[index - 1]) or nil
				table.insert(order, (previous or 0) + 1, name)
			end
		end
		return order
	end
end
