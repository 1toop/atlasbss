return function(context)
	local controls = context.controls
	local reportStatus = context.reportStatus
	local goTo = context.goTo
	local locations = context.locations
	local getHumanoid = context.getHumanoid
	local localPlayer = context.localPlayer

	local equipAccessory, equipCollector

	equipAccessory = function(label, skipRespawn)
		local isOwned = nil

		for _, ownedItem in ipairs(context.gameApi():Cache("Accessories")) do
			if ownedItem == label then
				isOwned = true
				break
			end
		end

		if not isOwned then
			controls["Auto Honey Mask"].Set(false)
			controls["Auto RBC Mask"].Set(false)

			if label == "Demon Mask" then
				controls["Auto Demon Mask"].Set(false)
			end

			context.logger().warn(label, "is not owned")
			return
		end

		reportStatus(3)
		context.logger().log("Getting", label)
		local succeeded = false

		for i = 1, 4 do
			succeeded = succeeded
				or pcall(function()
					if label == "Bubble Mask" then
						goTo(locations.BlueHQ, tool)
					elseif label == "Diamond Mask" then
						goTo(locations.DiamondMaskShop, label)
					elseif label == "Fire Mask" then
						goTo(locations.RedHQ, label)
					elseif label == "Demon Mask" then
						goTo(locations.LavaShop, label)
					elseif label ~= "Honey Mask" then
						if label == "Gummy Mask" then
							context.handlers()["Glue Dispenser"](locations.GummyBearShop)
						end
					else
						goTo(locations.Ace, label)
					end
				end)
		end

		if not succeeded then
			task.wait(1)
			error("return", 0)
		end

		task.wait(0.25)
		context.gameApi():Event("ItemPackageEvent", "Equip", { Type = label, Category = "Accessory" })

		if not skipRespawn and label == "Gummy Mask" then
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
		end
	end

	equipCollector = function(label, skipRespawn)
		local isOwned = nil

		for _, ownedItem in ipairs(context.gameApi():Cache("Collectors")) do
			if ownedItem == label then
				isOwned = true
				break
			end
		end

		if not isOwned then
			context.logger().warn(label, "is not owned")
			controls["Auto RBC Tool"].Set(false)
			return
		end

		reportStatus(3)
		context.logger().log("Getting", label)
		local succeeded = false

		for i = 1, 4 do
			succeeded = succeeded
				or pcall(function()
					if label == "Tide Popper" then
						goTo(locations.BlueHQ, label)
					elseif label == "Dark Scythe" then
						goTo(locations.RedHQ, label)
					elseif label ~= "Petal Wand" then
						if label == "Gummyballer" then
							context.handlers()["Glue Dispenser"](locations.GummyBearShop)
						end
					else
						goTo(locations["Petal Shop"], label)
					end
				end)
		end

		if not succeeded then
			task.wait(1)
			error("return", 0)
		end

		task.wait(0.25)
		context.gameApi():Event("ItemPackageEvent", "Equip", { Type = label, Category = "Collector" })

		if not skipRespawn and label == "Gummyballer" then
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
		end
	end

	return equipAccessory, equipCollector
end
