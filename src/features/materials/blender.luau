return function(context)
	local useBlender

	useBlender = function(recipe, count, speedUp, logPrefix, checkOnly)
		local playerCache = context.gameApi():Cache()
		local blenderState = playerCache.BlenderState

		if blenderState then
			local recipeInfo = context.secureCall()(context.gameApi().Blender, blenderState.Recipe)
			local floor = math.floor
			local clamp = math.clamp
			local baseElapsed = playerCache.PlaytimeAtLoad + (playerCache.OfflineProgressTime or 0)
			local loadTime = playerCache.LoadTime
			local startTime = blenderState.StartTime

			if
				not (
					blenderState.Count
					<= floor(
						clamp(
							(baseElapsed + (workspace:GetServerTimeNow() - loadTime) - startTime)
								/ (blenderState.Count * recipeInfo.Time),
							0,
							1
						) * blenderState.Count
					)
				)
			then
				local totalTime = blenderState.Count * recipeInfo.Time
				local baseElapsed2 = playerCache.PlaytimeAtLoad + (playerCache.OfflineProgressTime or 0)
				local loadTime2 = playerCache.LoadTime
				local startTime2 = blenderState.StartTime
				local remainingTime = totalTime
					- (baseElapsed2 + (workspace:GetServerTimeNow() - loadTime2) - startTime2)
				context.setTimer("Blender", os.time() + remainingTime)
				return
			end

			context.logger().log("Claiming x" .. blenderState.Count, blenderState.Recipe, "from Blender")
			context.goTo(workspace.Toys.Blender.Platform.Position, "Blender")
			context.gameApi():Event("BlenderCommand", "StopOrder")
			context.gameApi():CacheSet("BlenderState", nil)
			task.wait(1)
			error("return", 0)
		end

		if checkOnly then
			return
		end
		local recipeInfo = context.secureCall()(context.gameApi().Blender, recipe)
		local requiredIngredients = {}
		local missingIngredients = {}

		for _, ingredient in ipairs(recipeInfo.Ingredients) do
			table.insert(requiredIngredients, {
				Category = ingredient.Category,
				Type = ingredient.Type,
				Amount = ingredient.Amount * count,
			})
		end

		for _, requiredIngredient in ipairs(requiredIngredients) do
			if not context.secureCall()(context.gameApi().ItemPackages.PlayerHas, requiredIngredient, playerCache) then
				table.insert(missingIngredients, requiredIngredient)
			end
		end

		for _, missingIngredient in ipairs(missingIngredients) do
			local missingAmount = missingIngredient.Amount - (playerCache.Eggs[missingIngredient.Type] or 0)

			if context.cfg().toys.progblender then
				context.logger().log(logPrefix, "Crafting x" .. count, recipe)
				context.logger().log(logPrefix, "Missing x" .. missingAmount, missingIngredient.Type)
			end

			if context.locations.blender[missingIngredient.Type] then
				useBlender(missingIngredient.Type, missingAmount, speedUp, logPrefix)
			end

			context.setTimer("Blender", os.time() + 15)
			return
		end

		context.logger().log(logPrefix, "Crafting x" .. count, recipe)
		context.goTo(workspace.Toys.Blender.Platform.Position, "Blender")
		local BlenderCommand =
			context.gameApi():Event("BlenderCommand", "PlaceOrder", { Recipe = recipe, Count = count })

		if BlenderCommand then
			local craftTime = recipeInfo.Time * count
			context.setTimer("Blender", os.time() + craftTime)
			context.gameApi():CacheSet("BlenderState", BlenderCommand)

			if
				not (not speedUp or not context.inventory():Has({ Ticket = count / recipeInfo.AutoCompletePerTicket }))
			then
				context.gameApi():Event("BlenderCommand", "SpeedUpOrder")
			end
		end
	end

	return useBlender
end
