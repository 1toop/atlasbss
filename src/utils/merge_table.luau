local mergeTable
mergeTable = function(target, source)
	for k, value in pairs(target) do
		if type(value) ~= "table" or type(source[k]) ~= "table" then
			if source[k] ~= nil then
				target[k] = source[k]
			end
		elseif next(source[k]) ~= nil then
			mergeTable(value, source[k])
		end
	end
end
return mergeTable
