local serializeTable

serializeTable = function(value, depth)
	local currentDepth = depth or 0
	local indent = string.rep("\t", currentDepth + 1)
	if type(value) ~= "table" or not (currentDepth < 5) then
		return
	end
	local lines = { "{" }

	for k, entry in pairs(value) do
		table.insert(
			lines,
			indent
				.. k
				.. " = "
				.. (
					type(entry) == "table" and (serializeTable(entry, currentDepth + 1) or "")
					or type(entry) == "string" and '"' .. string.gsub(entry, "\n", "\\n") .. '"'
					or tostring(entry)
				)
		)
	end

	table.insert(lines, string.sub(indent, 2) .. "}")
	return table.concat(lines, "\n")
end

return serializeTable
