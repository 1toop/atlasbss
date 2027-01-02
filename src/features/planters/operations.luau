return function(context)
	local findPlanter

	findPlanter = function(planterName)
		for _, planter in ipairs(context.tracked().planters) do
			if planter.name ~= planterName then
				continue
			end
			return planter
		end
	end

	local function harvestPlanter(planterData)
		context.reportStatus(3)
		context.logger().log("Harvesting", planterData.name, "in", planterData.field)
		context.setField(planterData.field)
		context.goToField()
		context.walkTo(planterData.position, true, 5)
		local planterTypes, actorID = context.secureCall()(require(context.ReplicatedStorage.PlanterTypes).GetTypes)

		for _, localPlanter in pairs(debug.getupvalue(context.gameApi().LocalPlanters, 1)) do
			if localPlanter.IsMine then
				if planterTypes[localPlanter.Type].DisplayName == planterData.name then
					actorID = localPlanter.ActorID
					break
				end
			end
		end

		if not actorID then
			context.logger().warn("Failed to find planter ID for", planterData.name)
			error("return", 0)
		end

		for i = 1, 2 do
			if context.findPlanter()(planterData.name) then
				context.input:pressActivateButton()
				context.gameApi():Event("PlanterModelCollect", actorID)
				local now = os.clock()

				while not (not context.findPlanter()(planterData.name) or not (os.clock() - now < 2)) do
					context.RunService.Heartbeat:Wait()
				end
			end
		end

		if context.findPlanter()(planterData.name) then
			context.logger().warn("Failed to harvest", planterData.name)
			error("return", 0)
		end

		local stats = context.discord.stats
		stats["Total Planters"] = stats["Total Planters"] + 1
		context.farmFor({ loot = true }, planterData.name == "The Planter Of Plenty" and 50 or 40, 4)
	end

	local function plantMonthly(planterName, fieldName, suffix)
		local ok = not context.inventory().time[planterName]

		if not ok then
			local plantedTime = context.inventory().time[planterName]
			ok = not not (os.clock() - plantedTime > 30)
		end

		if ok then
			context.reportStatus(3)
			context.logger().log("Planting", planterName, "in", fieldName, suffix and "(" .. suffix .. ")" or "")
			context.setField(fieldName)
			context.goToField()
			context.walkTo(context.position(), true)

			if context.inventory():Use(planterName) then
				local now = os.clock()

				while not context.findPlanter()(planterName) and os.clock() - now < 2 do
					context.RunService.Heartbeat:Wait()
				end

				return true
			end
		end
	end

	local function pickPlanterField(candidateFields, planterName)
		local bestGrowth = 0
		local bestPlanter = nil
		local bestField = nil
		local allowedplanters = context.cfg().autoquest.allowedplanters

		if not (not candidateFields or not planterName or not context.inventory().planters[planterName]) then
			for _, candidateField in ipairs(candidateFields) do
				if context.availableFields()[candidateField] then
					local growth = context.planterInfo.planters[planterName].GrowthFields[candidateField] or 0

					if bestGrowth < growth then
						local occupied = nil

						for _, planter in ipairs(context.tracked().planters) do
							if planter.field == candidateField then
								occupied = true
								break
							end
						end

						if not occupied then
							bestGrowth = growth
							bestPlanter = planterName
							bestField = candidateField
						end
					end
				end
			end
		elseif not planterName or not context.inventory().planters[planterName] then
			if not candidateFields then
				for k in pairs(context.availableFields()) do
					local occupied = nil

					for _, planter in ipairs(context.tracked().planters) do
						if planter.field == k then
							occupied = true
							break
						end
					end

					if not occupied then
						for k2, planter in pairs(context.planterInfo.planters) do
							if
								not (
									not allowedplanters[k2]
									or not (not context.findPlanter()(k2) and context.inventory().planters[k2])
								)
							then
								local growth = planter.GrowthFields[k] or 0

								if bestGrowth < growth then
									bestGrowth = growth
									bestPlanter = k2
									bestField = k
								end
							end
						end
					end
				end
			else
				for _, candidateField in ipairs(candidateFields) do
					if context.availableFields()[candidateField] then
						local occupied = nil

						for _, planter in ipairs(context.tracked().planters) do
							if planter.field == candidateField then
								occupied = true
								break
							end
						end

						if not occupied then
							for k, planter in pairs(context.planterInfo.planters) do
								if
									not (
										not allowedplanters[k]
										or not (not context.findPlanter()(k) and context.inventory().planters[k])
									)
								then
									local growth = planter.GrowthFields[candidateField] or 0

									if bestGrowth < growth then
										bestGrowth = growth
										bestPlanter = k
										bestField = candidateField
									end
								end
							end
						end
					end
				end
			end
		else
			for k in pairs(context.availableFields()) do
				local growth = context.planterInfo.planters[planterName].GrowthFields[k] or 0

				if bestGrowth < growth then
					local occupied = nil

					for _, planter in ipairs(context.tracked().planters) do
						if planter.field == k then
							occupied = true
							break
						end
					end

					if not occupied then
						bestGrowth = growth
						bestPlanter = planterName
						bestField = k
					end
				end
			end
		end

		return bestPlanter, bestField
	end

	return findPlanter, harvestPlanter, plantMonthly, pickPlanterField
end
