return function(context)
	local autoGiftedBasic, autoMutations, autoRoyalJelly

	autoGiftedBasic = function()
		local finished = nil

		while not finished do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local cellX = tonumber(string.match(context.cfg().hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(context.cfg().hive.bee, ",(%d+)"))
				local cell = context.state().hive.Cells:FindFirstChild("C" .. context.cfg().hive.bee)

				if not cell or not cellX or not cellY then
					context.controls["Auto Gifted Basic"].Set(false)
					context.ui().Notify("Auto Gifted Basic Bee", "No bee selected")
					context.cfg().hive.bee = false
					finished = true
					return
				end

				context.gameApi():Event("PlayerSettingsEvent", "RollToLegendary", false)
				context.gameApi():Event("PlayerSettingsEvent", "RollToMythic", false)
				context.gameApi():Event("PlayerSettingsEvent", "RollToMutation", false)
				context.gameApi():Event("PlayerSettingsEvent", "RollToGifted", false)
				if not (cell.CellType.Value ~= "BasicBee" or not cell:FindFirstChild("GiftedCell")) then
					finished = true
					return
				end
				context.inventory().time["Royal Jelly"] = nil
				context.inventory().time["Basic Egg"] = nil

				while true do
					if not context.inventory():Has({ ["Basic Egg"] = 1, ["Royal Jelly"] = 1 }) then
						if
							not context.inventory():Has({ ["Royal Jelly"] = 10 })
							or not (context.localPlayer.CoreStats.Honey.Value > 10000000)
						then
							finished = true
						else
							context.logger().log("Buying basic eggs")
							context.goTo(context.locations.BasicEggShop, "Basic Egg Shop")

							for i = 1, 10 do
								if context.localPlayer.CoreStats.Honey.Value < 10000000 then
									break
								end
								task.wait(0.25)
								context.gameApi():Event(
									"ItemPackageEvent",
									"Purchase",
									{ Type = "Basic", Category = "Eggs", Amount = 1 }
								)
								context.gameApi():CacheUpdate()
							end
						end

						return
					else
						if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
							context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end

						local eggType = cell.CellType.Value == "BasicBee" and "RoyalJelly" or "Basic"
						local ConstructHiveCellFromEgg, success, honeycombData, discoveredBees, eggUses =
							context.gameApi():Event("ConstructHiveCellFromEgg", cellX, cellY, eggType, 1, false)

						if not success then
							context.logger().warn(
								cell.CellType.Value == "BasicBee" and "Failed to use royal jelly"
									or "Failed to use basic egg"
							)
							finished = true
							return
						end

						context.gameApi():CacheSet({ "Eggs", eggType }, ConstructHiveCellFromEgg)
						context.gameApi():CacheSet("Honeycomb", honeycombData)
						context.gameApi():CacheSet("DiscoveredBees", discoveredBees)
						context.gameApi():CacheSet({ "Totals", "EggUses" }, eggUses)
						task.wait(0.3)
						if cell.CellType.Value ~= "BasicBee" or not cell:FindFirstChild("GiftedCell") then
							continue
						end
						break
					end
				end

				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				context.logger().warn(result)
				task.wait(1)
			end
		end
	end

	autoMutations = function()
		local finished = nil

		while not finished do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local selectedMutaCount = 0

				if context.cfg().hive.mutas3 then
					for _, mutaEntry in pairs(context.cfg().hive.mutas3) do
						if not (not mutaEntry[1] or not mutaEntry[2]) then
							selectedMutaCount += 1
						end
					end
				end

				if selectedMutaCount == 0 then
					context.controls["Auto Mutations"].Set(false)
					context.ui().Notify("Auto Mutations", "No mutations selected")
					finished = true
					return
				end

				if context.cfg().hive.feedtype == "Royal Jelly" then
					context.gameApi():Event("PlayerSettingsEvent", "RollToMutation", true)
				end

				if context.cfg().hive.feedtype == "Royal Jelly" then
					local beeTypeCount = 0

					if context.cfg().hive.beetypes then
						for k in pairs(context.cfg().hive.beetypes) do
							beeTypeCount += 1
						end
					end

					if beeTypeCount == 0 then
						context.controls["Auto Mutations"].Set(false)
						context.ui().Notify("Auto Mutations", "No bees selected")
						finished = true
						return
					end
				end

				local cellX = tonumber(string.match(context.cfg().hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(context.cfg().hive.bee, ",(%d+)"))
				local Honeycomb = context.gameApi():Cache("Honeycomb")

				if not cellX or not cellY then
					context.controls["Auto Mutations"].Set(false)
					context.ui().Notify("Auto Mutations", "No bee selected")
					context.cfg().hive.bee = false
					finished = true
					return
				end

				if Honeycomb["x" .. cellX] then
					if Honeycomb["x" .. cellX]["y" .. cellY] then
						context.inventory().time.Neonberry = nil
						context.inventory().time.Bitterberry = nil
						context.inventory().time["Royal Jelly"] = nil
						local beeData = Honeycomb["x" .. cellX]["y" .. cellY]
						local inventoryRef = context.inventory()
						local has = context.inventory().Has
						local requiredItems = {}
						requiredItems[context.cfg().hive.feedtype] = context.cfg().hive.feedtype == "Bitterberry"
								and context.cfg().hive.amount
							or 10

						if not has(inventoryRef, requiredItems) then
							context.controls["Auto Mutations"].Set(false)
							context.ui().Notify("Auto Mutations", "Not enough " .. context.cfg().hive.feedtype)
							finished = true
							return
						end

						if
							not (
								not beeData.Mutas
								or not (
									context.cfg().hive.feedtype == "Bitterberry"
									or context.cfg().hive.beetypes[beeData.Type]
								)
							)
						then
							for k, muta in pairs(beeData.Mutas) do
								local mutaCfg = context.cfg().hive.mutas3[k]
								if not mutaCfg or not mutaCfg[1] then
									continue
								end
								local mutaDescription =
									context.secureCall()(context.gameApi().BeeMutations.Description, k, muta)
								local isPercent = string.find(mutaDescription, "%", 1, true) ~= nil
								local effectiveValue = muta

								if not isPercent or not string.find(mutaDescription, "%-%d") then
									if not (not isPercent or not (effectiveValue > 1)) then
										effectiveValue -= 1
									end
								elseif effectiveValue < 1 then
									effectiveValue = 1 - effectiveValue
								end

								if mutaCfg[2] <= effectiveValue then
									finished = true
									return
								end
							end
						end

						if not beeData.Radiation then
							if not context.cfg().hive.neonberry then
								context.controls["Auto Mutations"].Set(false)
								context.ui().Notify("Auto Mutations", "Bee is not radioactive")
								finished = true
								return
							end

							if not context.inventory():Has({ Neonberry = 1 }) then
								context.controls["Auto Mutations"].Set(false)
								context.ui().Notify("Auto Mutations", "Bee is not radioactive and no neonberries")
								finished = true
								return
							end

							if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
								context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local ConstructHiveCellFromEgg, neonSuccess, neonHoneycomb, neonDiscovered, neonEggUses =
								context.gameApi():Event("ConstructHiveCellFromEgg", cellX, cellY, "Neonberry", 1, false)

							if not neonSuccess then
								context.logger().warn("Failed to feed bee")
								finished = true
								return
							end

							context.gameApi():CacheSet({ "Eggs", "Neonberry" }, ConstructHiveCellFromEgg)
							context.gameApi():CacheSet("Honeycomb", neonHoneycomb)
							context.gameApi():CacheSet("DiscoveredBees", neonDiscovered)
							context.gameApi():CacheSet({ "Totals", "EggUses" }, neonEggUses)
							task.wait(0.3)
							return
						end

						while true do
							local inventoryRef2 = context.inventory()
							local has2 = context.inventory().Has
							local requiredItems2 = {}
							requiredItems2[context.cfg().hive.feedtype] = context.cfg().hive.feedtype == "Bitterberry"
									and context.cfg().hive.amount
								or 1

							if not has2(inventoryRef2, requiredItems2) then
								context.ui().Notify("Auto Mutations", "Not enough " .. context.cfg().hive.feedtype)
								finished = true
								return
							end

							if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
								context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							if
								not (
									not beeData.Mutas
									or not (
										context.cfg().hive.feedtype == "Bitterberry"
										or context.cfg().hive.beetypes[beeData.Type]
									)
								)
							then
								for k, muta in pairs(beeData.Mutas) do
									local mutaCfg2 = context.cfg().hive.mutas3[k]
									if not mutaCfg2 then
										continue
									end

									if not mutaCfg2[1] then
										continue
									end
									local mutaDescription2 =
										context.secureCall()(context.gameApi().BeeMutations.Description, k, muta)
									local isPercent2 = string.find(mutaDescription2, "%", 1, true) ~= nil
									local effectiveValue2 = muta

									if not isPercent2 or not string.find(mutaDescription2, "%-%d") then
										if not (not isPercent2 or not (effectiveValue2 > 1)) then
											effectiveValue2 -= 1
										end
									elseif effectiveValue2 < 1 then
										effectiveValue2 = 1 - effectiveValue2
									end

									if mutaCfg2[2] <= effectiveValue2 then
										finished = true
										return
									end
								end
							end

							if not beeData.Radiation then
								if
									not context.cfg().hive.neonberry or not context.inventory():Has({ Neonberry = 1 })
								then
									finished = true
									return
								end
								local ConstructHiveCellFromEgg, neonSuccess, neonHoneycomb, neonDiscovered, neonEggUses =
									context
										.gameApi()
										:Event("ConstructHiveCellFromEgg", cellX, cellY, "Neonberry", 1, false)

								if not neonSuccess then
									context.logger().warn("Failed to feed bee")
									finished = true
									return
								end

								context.gameApi():CacheSet({ "Eggs", "Neonberry" }, ConstructHiveCellFromEgg)
								context.gameApi():CacheSet("Honeycomb", neonHoneycomb)
								context.gameApi():CacheSet("DiscoveredBees", neonDiscovered)
								context.gameApi():CacheSet({ "Totals", "EggUses" }, neonEggUses)
								task.wait(0.3)
								return
							end

							local feedItem = string.gsub(context.cfg().hive.feedtype, " ", "")
							local ConstructHiveCellFromEgg, feedSuccess, feedHoneycomb, feedDiscovered, feedEggUses =
								context.gameApi():Event(
									"ConstructHiveCellFromEgg",
									cellX,
									cellY,
									feedItem,
									context.cfg().hive.feedtype == "Bitterberry" and context.cfg().hive.amount or 1,
									false
								)

							if not feedSuccess then
								context.logger().warn("Failed to feed bee")
								finished = true
								return
							end

							context.gameApi():CacheSet({ "Eggs", feedItem }, ConstructHiveCellFromEgg)
							context.gameApi():CacheSet("Honeycomb", feedHoneycomb)
							context.gameApi():CacheSet("DiscoveredBees", feedDiscovered)
							context.gameApi():CacheSet({ "Totals", "EggUses" }, feedEggUses)
							beeData = feedHoneycomb["x" .. cellX]["y" .. cellY]
							task.wait(0.3)
						end
					end
				end

				context.controls["Auto Mutations"].Set(false)
				context.logger().warn("Hive data is nil")
				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				context.logger().warn(result)
				task.wait(1)
			end
		end
	end

	local function rarityMatches(cellType, rarities)
		for k in pairs(rarities) do
			if
				(k ~= "Any Common" or cellType ~= "BasicBee")
				and (k ~= "Any Rare" or not (cellType == "BomberBee" or cellType == "BraveBee" or cellType == "BumbleBee" or cellType == "CoolBee" or cellType == "HastyBee" or cellType == "LookerBee" or cellType == "RadBee" or cellType == "RascalBee" or cellType == "StubbornBee"))
				and (k ~= "Any Epic" or not (cellType == "BubbleBee" or cellType == "BuckoBee" or cellType == "CommanderBee" or cellType == "DemoBee" or cellType == "ExhaustedBee" or cellType == "FireBee" or cellType == "FrostyBee" or cellType == "HoneyBee" or cellType == "RageBee" or cellType == "RileyBee" or cellType == "ShockedBee"))
				and (k ~= "Any Legendary" or not (cellType == "BabyBee" or cellType == "CarpenterBee" or cellType == "DemonBee" or cellType == "DiamondBee" or cellType == "LionBee" or cellType == "MusicBee" or cellType == "NinjaBee" or cellType == "ShyBee"))
				and (
					k ~= "Any Mythic"
					or not (
						cellType == "BuoyantBee"
						or cellType == "FuzzyBee"
						or cellType == "PreciseBee"
						or cellType == "SpicyBee"
						or cellType == "TadpoleBee"
						or cellType == "VectorBee"
					)
				)
			then
				continue
			end
			return true
		end
	end

	autoRoyalJelly = function()
		local finished = nil

		while not finished do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local selectionCount = 0

				if context.cfg().hive.rjbeetypes then
					for k in pairs(context.cfg().hive.rjbeetypes) do
						selectionCount += 1
					end
				end

				if context.cfg().hive.rjrarity then
					for k in pairs(context.cfg().hive.rjrarity) do
						selectionCount += 1
					end
				end

				if selectionCount == 0 then
					context.controls["Auto Royal Jelly"].Set(false)
					context.ui().Notify("Auto Royal Jelly", "No bees or rarities selected")
					finished = true
					return
				end

				local cellX = tonumber(string.match(context.cfg().hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(context.cfg().hive.bee, ",(%d+)"))
				local cell = context.state().hive.Cells:FindFirstChild("C" .. context.cfg().hive.bee)

				if not cell or not cellX or not cellY then
					context.controls["Auto Royal Jelly"].Set(false)
					context.ui().Notify("Auto Royal Jelly", "No bee selected")
					context.cfg().hive.bee = false
					finished = true
					return
				end

				if not (not context.cfg().hive.stoprjgifted or not cell:FindFirstChild("GiftedCell")) then
					finished = true
					return
				end
				local value = cell.CellType.Value

				if context.cfg().hive.rjbeetypes then
					for k in pairs(context.cfg().hive.rjbeetypes) do
						if value ~= k .. "Bee" then
							continue
						end
						finished = true
						return
					end
				end

				if
					not (
						not context.cfg().hive.rjrarity
						or not rarityMatches(cell.CellType.Value, context.cfg().hive.rjrarity)
					)
				then
					finished = true
					return
				end
				context.inventory().time["Royal Jelly"] = nil
				if not context.inventory():Has({ ["Royal Jelly"] = 1 }) then
					finished = true
					return
				end

				while true do
					if not context.inventory():Has({ ["Royal Jelly"] = 1 }) then
						return
					else
						if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
							context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end

						local ConstructHiveCellFromEgg, success, honeycombData, discoveredBees, eggUses =
							context.gameApi():Event("ConstructHiveCellFromEgg", cellX, cellY, "RoyalJelly", 1, false)

						if not success then
							context.logger().warn("Failed to hatch bee")
							finished = true
							return
						end

						context.gameApi():CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
						context.gameApi():CacheSet("Honeycomb", honeycombData)
						context.gameApi():CacheSet("DiscoveredBees", discoveredBees)
						context.gameApi():CacheSet({ "Totals", "EggUses" }, eggUses)
						task.wait(0.3)
						if not (not context.cfg().hive.stoprjgifted or not cell:FindFirstChild("GiftedCell")) then
							break
						end
						local value2 = cell.CellType.Value

						if context.cfg().hive.rjbeetypes then
							for k in pairs(context.cfg().hive.rjbeetypes) do
								if value2 ~= k .. "Bee" then
									continue
								end
								finished = true
								return
							end
						end

						if
							not context.cfg().hive.rjrarity
							or not rarityMatches(cell.CellType.Value, context.cfg().hive.rjrarity)
						then
							continue
						end
						finished = true
						return
					end
				end

				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				context.logger().warn(result)
				task.wait(1)
			end
		end
	end

	return autoGiftedBasic, autoMutations, autoRoyalJelly
end
