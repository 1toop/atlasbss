local deepCopy

deepCopy = function(source)
	local copy = {}

	for k, value in pairs(source) do
		if type(value) ~= "table" then
			copy[k] = value
		else
			copy[k] = deepCopy(value)
		end
	end

	return copy
end

return deepCopy
