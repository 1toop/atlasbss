return function(context)
	local function findSprout()
		local v123 = {}

		for k in pairs(context.tracked().sprouts) do
			local name = k.BrickColor.Name
			local field = context.getFieldAt(k.Position)
			local sproutType = name == "Sage green" and "Basic"
				or name == "Light grey metallic" and "Rare"
				or name == "Medium blue" and "Moon"
				or name == "Alder" and "Gummy"
				or "Epic+"

			if
				not field
				or not context.availableFields[field.Name]
				or field.Name ~= context.cfg().autofarm.field1
					and not (not context.cfg().sprouts.fieldsblacklist or not context.cfg().sprouts.fieldsblacklist[field.Name])
			then
				context.tracked().sprouts[k] = nil
			elseif
				not (field.Name ~= "Coconut Field" or context.mobCooldown(context.monsterSpawners().CoconutCrab))
			then
				context.logger().log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
				context.tracked().sprouts[k] = nil
			elseif
				not (
					field.Name ~= context.cfg().autofarm.field1
					and not (
						not context.cfg().sprouts.rarity3
						or not (
							(sproutType ~= "Basic" or context.cfg().sprouts.rarity3.Basic)
							and (sproutType ~= "Rare" or context.cfg().sprouts.rarity3.Rare)
							and (sproutType ~= "Moon" or context.cfg().sprouts.rarity3.Moon)
							and (sproutType ~= "Gummy" or context.cfg().sprouts.rarity3.Gummy)
							and (sproutType ~= "Epic+" or context.cfg().sprouts.rarity3["Epic+"])
						)
					)
				)
			then
				if not v123.rarity then
					v123 = { rarity = sproutType, v = k, field = field }
				elseif not (sproutType ~= "Rare" or v123.rarity ~= "Basic") then
					v123 = { rarity = sproutType, v = k, field = field }
				elseif sproutType ~= "Moon" or not (v123.rarity == "Basic" or v123.rarity == "Rare") then
					if
						not (
							sproutType ~= "Epic"
							or not (v123.rarity == "Basic" or v123.rarity == "Rare" or v123.rarity == "Moon")
						)
					then
						v123 = { rarity = sproutType, v = k, field = field }
					end
				else
					v123 = { rarity = sproutType, v = k, field = field }
				end
			end
		end

		return v123.v, v123.rarity, v123.field
	end

	local farmSprouts

	farmSprouts = function()
		local sprout, sproutType, sproutField = findSprout()

		if
			not sprout
			and not (
				not context.cfg().sprouts.plant
				or not context.cfg().sprouts.amount
				or not (
					not not (context.cfg().sprouts.left > 0)
					and (context.cfg().autofarm.field1 ~= "Mountain Top Field" or not context.tracked().mondo)
					and (context.cfg().autofarm.field1 ~= "Coconut Field" or context.mobCooldown(
						context.monsterSpawners().CoconutCrab
					))
					and (
						not context.cfg().sprouts.plantday and not context.cfg().sprouts.plantnight
						or not (
							(
								not context.cfg().sprouts.plantnight
								or not (context.Lighting.ClockTime >= 19 or context.Lighting.ClockTime <= 5)
							)
							and (
								not context.cfg().sprouts.plantday
								or not (context.Lighting.ClockTime < 19)
								or not (context.Lighting.ClockTime > 5)
							)
						)
					)
				)
			)
		then
			local sproutCount = 0

			for k in pairs(context.tracked().sprouts) do
				sproutCount += 1
			end

			local field = context.getFieldAt(context.getRootPart().Position)
			local inFarmField = field and field.Name == context.cfg().autofarm.field1

			if context.inventory():Has({ ["Magic Bean"] = 1 }, inFarmField, inFarmField) then
				context.reportStatus(1, context.cfg().autofarm.field1)
				context.logger().log("Planting sprout in", context.cfg().autofarm.field1)
				context.setField(context.cfg().autofarm.field1)
				context.goToField()

				if context.inventory():Use("Magic Bean") then
					local sprouts = context.cfg().sprouts
					sprouts.left = sprouts.left - 1
					context.controls["Sprouts Left"].Text = "Amount Left: " .. context.cfg().sprouts.left
					context.inventory().time["Magic Bean"] = os.clock() - 24
					context.saveConfig()

					local function countSprouts()
						local sproutTotal = 0

						for k in pairs(context.tracked().sprouts) do
							sproutTotal += 1
						end

						return sproutTotal
					end

					local now = os.clock()

					while countSprouts() <= sproutCount and os.clock() - now < 2 do
						context.RunService.Heartbeat:Wait()
					end

					if sproutCount < countSprouts() then
						farmSprouts()
					end
				end
			end
		elseif sprout then
			local stats = context.discord.stats
			stats["Total Sprouts"] = stats["Total Sprouts"] + 1
			context.logger().log("Sprout: Found in", sproutField.Name, "(" .. sproutType .. ")")
			context.setField(sproutField.Name)
			local now = os.clock()

			while not (not sprout.Parent or not (os.clock() - now < 300)) do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if
					not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
					or not context.shouldConvert(true)
				then
					local newSprout, newSproutType = findSprout()

					if
						not (
							not newSprout
							or not (
								newSprout ~= sprout
								and not (
									(newSproutType ~= "Rare" or sproutType ~= "Basic")
									and (newSproutType ~= "Moon" or not (sproutType == "Basic" or sproutType == "Rare"))
									and (
										newSproutType ~= "Epic"
										or not (sproutType == "Basic" or sproutType == "Rare" or sproutType == "Moon")
									)
								)
							)
						)
					then
						error("return", 0)
					end

					context.reportStatus(1, sproutField.Name)
					context.goToField()

					if sproutField.Name ~= "Mountain Top Field" or not context.tracked().mondo then
						if context.cfg().combat.avoidmobs then
							context.getAggroMobs()
						end

						if
							not (
								not context.cfg().autofarm.autosprinkler
								or context.farmState.field == sproutField.Name
							)
						then
							context.farmState:Handle()
						end

						context.farmStep({})
					else
						local avoidList = { [context.tracked().mondo.HumanoidRootPart.Position] = 40 }

						for k, avoidRadius in pairs(context.tracked().avoid) do
							avoidList[k] = avoidRadius
						end

						context.farmStep({ avoid = avoidList, skipoverlap = true })
					end
				elseif context.shouldConvert() then
					context.convertHoney()
				end
			end

			if os.clock() - now >= 300 then
				context.tracked().sprouts[sprout] = nil
				error("return", 0)
			end

			if
				not context.cfg().sprouts.plant
				or context.cfg().autofarm.field1 ~= sproutField.Name
				or not context.cfg().sprouts.amount
				or not (
					not not (context.cfg().sprouts.left > 0)
					and (sproutField.Name ~= "Mountain Top Field" or not context.tracked().mondo)
					and (sproutField.Name ~= "Coconut Field" or context.mobCooldown(
						context.monsterSpawners().CoconutCrab
					))
					and (
						not context.cfg().sprouts.plantday and not context.cfg().sprouts.plantnight
						or not (
							(
								not context.cfg().sprouts.plantnight
								or not (context.Lighting.ClockTime >= 19 or context.Lighting.ClockTime <= 5)
							)
							and (
								not context.cfg().sprouts.plantday
								or not (context.Lighting.ClockTime < 19)
								or not (context.Lighting.ClockTime > 5)
							)
						)
					)
				)
			then
				local now2 = os.clock()

				while os.clock() - now2 < 20 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end
					context.goToField()
					context.farmStep({ loot = true })
				end
			else
				local now2 = os.clock()

				while os.clock() - now2 < 20 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end
					context.goToField()

					if context.cfg().sprouts.collect then
						context.farmStep({ loot = true })
					end

					if
						not (
							not context.cfg().sprouts.plant
							or not (
								not not (context.cfg().sprouts.left > 0)
								and (sproutField.Name ~= "Mountain Top Field" or not context.tracked().mondo)
								and (sproutField.Name ~= "Coconut Field" or context.mobCooldown(
									context.monsterSpawners().CoconutCrab
								))
								and (
									not context.cfg().sprouts.plantday and not context.cfg().sprouts.plantnight
									or not (
										(
											not context.cfg().sprouts.plantnight
											or not (context.Lighting.ClockTime >= 19 or context.Lighting.ClockTime <= 5)
										)
										and (
											not context.cfg().sprouts.plantday
											or not (context.Lighting.ClockTime < 19)
											or not (context.Lighting.ClockTime > 5)
										)
									)
								)
							)
						)
					then
						local sproutInField = nil

						for k in pairs(context.tracked().sprouts) do
							if context.getFieldAt(k.Position) == sproutField then
								sproutInField = true
							end
						end

						if not sproutInField and context.inventory():Use("Magic Bean") then
							local sprouts = context.cfg().sprouts
							sprouts.left = sprouts.left - 1
							context.controls["Sprouts Left"].Text = "Amount Left: " .. context.cfg().sprouts.left
							context.inventory().time["Magic Bean"] = os.clock() - 24
							context.saveConfig()
							local stats2 = context.discord.stats
							stats2["Total Sprouts"] = stats2["Total Sprouts"] + 1
							context.logger().log("Planting sprout in", sproutField.Name)
							now2 = os.clock()
						end
					end
				end
			end
		end
	end
	return findSprout, farmSprouts
end
