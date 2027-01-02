return function(context)
	local findMeteor

	findMeteor = function(anyField)
		local bestMeteor = nil

		for k in pairs(context.tracked().meteors) do
			local field = context.getFieldAt(k.Position)

			if field then
				if context.availableFields()[field.Name] then
					if not (not anyField and field ~= context.currentField()) then
						if not bestMeteor or k.Size.X < bestMeteor.s then
							bestMeteor = { s = k.Size.X, v = k, field = field }
						end
					end
				end
			end
		end

		if not bestMeteor then
			return
		end
		return bestMeteor.v, bestMeteor.field
	end

	return findMeteor
end
