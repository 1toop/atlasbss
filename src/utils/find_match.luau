return function(list, text, byKey)
	if not byKey then
		for _, item in ipairs(list) do
			if not string.find(text, item, 1, true) then
				continue
			end
			return item
		end
	else
		for k in pairs(list) do
			if not string.find(text, k, 1, true) then
				continue
			end
			return k
		end
	end
end
