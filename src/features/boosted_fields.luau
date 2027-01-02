local createMaintainer = require("@s/features/boosted_fields/maintain")

return function(context)
	local maintain = createMaintainer(context)

	local function pickBoostedField(checkOnly, maintainBoost)
		if checkOnly then
			for k, field in pairs(table.clone(context.buffs().Fields)) do
				local tonumber_ = tonumber
				local amountText = string.gsub(field.Text.Text, "x", "")
				if
					context.cfg().boosters.wanted <= (tonumber_(amountText) or 1)
					and (not context.cfg().boosters.fieldsblacklist or not context.cfg().boosters.fieldsblacklist[k])
					and (k ~= "Coconut Field" or context.mobCooldown(context.monsterSpawners().CoconutCrab))
				then
					return true
				end
			end
		elseif maintainBoost then
			maintain(false)
		else
			local candidates = {}

			if context.cfg().toys.farmwinds then
				for k, wind in pairs(context.buffs().Winds) do
					if not context.cfg().toys.windsblacklist or not context.cfg().toys.windsblacklist[k] then
						table.insert(candidates, { field = k, amount = wind, wind = true })
					end
				end
			end

			if context.cfg().boosters.enabled2 then
				for k, field in pairs(table.clone(context.buffs().Fields)) do
					local tonumber_ = tonumber
					local amountText = string.gsub(field.Text.Text, "x", "")
					local boostAmount = tonumber_(amountText) or 1

					if
						context.cfg().boosters.min <= boostAmount
						and (not context.cfg().boosters.fieldsblacklist or not context.cfg().boosters.fieldsblacklist[k])
						and (k ~= "Coconut Field" or context.mobCooldown(context.monsterSpawners().CoconutCrab))
					then
						table.insert(candidates, { field = k, amount = boostAmount })
					end
				end
			end

			table.sort(candidates, function(entryA, entryB)
				local amount = entryA.amount
				local amount2 = entryB.amount

				if not entryA.wind then
					amount += 10
				end

				if not entryB.wind then
					amount2 += 10
				end

				if amount == amount2 then
					if
						entryA.field == "Pepper Patch"
						or entryA.field == "Coconut Field"
						or entryA.field == "Pine Tree Forest"
					then
						amount += 3
					elseif entryA.field ~= "Rose Field" then
						if entryA.field == "Strawberry Field" then
							amount += 1
						end
					else
						amount += 2
					end

					if
						entryB.field == "Pepper Patch"
						or entryB.field == "Coconut Field"
						or entryB.field == "Pine Tree Forest"
					then
						amount2 += 3
					elseif entryB.field ~= "Rose Field" then
						if entryB.field == "Strawberry Field" then
							amount2 += 1
						end
					else
						amount2 += 2
					end
				end

				return amount > amount2
			end)

			local bestCandidate = candidates[1]

			if bestCandidate then
				context.setField(bestCandidate.field)
			end
		end
	end

	return pickBoostedField, function()
		return maintain(true)
	end, function()
		return maintain(false, true)
	end
end
