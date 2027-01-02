return function(context)
	return function(progression, honeycomb, eggType)
		if next(honeycomb) then
			local emptyCell

			for i = 1, 10 do
				for i2 = 1, 5 do
					local hiveColumn = honeycomb["x" .. i2]

					if
						(not hiveColumn or not hiveColumn["y" .. i])
						and not context.state().hive.Cells["C" .. i2 .. "," .. i].CellLocked.Value
					then
						local leftColumn = i2 > 1 and honeycomb["x" .. (i2 - 1)]
						local rightColumn = i2 < 5 and honeycomb["x" .. (i2 + 1)]
						local diagonal = i + (i2 % 2 == 0 and 1 or -1)
						local isAdjacent = i == 1
							or hiveColumn and (hiveColumn["y" .. (i - 1)] or hiveColumn["y" .. (i + 1)])
							or leftColumn and (leftColumn["y" .. i] or leftColumn["y" .. diagonal])
							or rightColumn and (rightColumn["y" .. i] or rightColumn["y" .. diagonal])

						if isAdjacent then
							emptyCell = { i2, i }
							break
						end
					end
				end

				if emptyCell then
					context.logger().log("Hatching", eggType, "Bee at cell", emptyCell[1] .. ",", emptyCell[2])

					if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
						context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
						task.wait(0.5)
					end

					local eggName = eggType == "Basic" and eggType or eggType .. "Bee"
					local ConstructHiveCellFromEgg, hatchOk, newHoneycomb, discoveredBees, eggUses = context
						.gameApi()
						:Event("ConstructHiveCellFromEgg", emptyCell[1], emptyCell[2], eggName, 1, false)

					if not hatchOk then
						context.logger().warn("Failed to hatch", eggType, "Bee Egg")
						error("return", 0)
					else
						context.gameApi():CacheSet({ "Eggs", eggName }, ConstructHiveCellFromEgg)
						context.gameApi():CacheSet("Honeycomb", newHoneycomb)
						context.gameApi():CacheSet("DiscoveredBees", discoveredBees)
						context.gameApi():CacheSet({ "Totals", "EggUses" }, eggUses)
						context.secureCall()(context.gameApi().GateManager)
						local bees = context.state().bees
						context.claimHive()
						context.updateAvailableFields(true)

						if not (bees < 15) or not (context.state().bees >= 15) then
							if not (not (bees < 5) or not (context.state().bees >= 5)) then
								context.controls.bestbluefield.Set("Bamboo Field")
								context.controls.bestredfield.Set("Strawberry Field")
								context.controls.bestwhitefield.Set("Spider Field")
							end
						else
							context.controls.bestbluefield.Set("Pine Tree Forest")
							context.controls.bestredfield.Set("Rose Field")
						end

						progression.time = nil
						task.wait(0.25)
						error("return", 0)
					end
				end
			end
		else
			local firstColumn
			for i = 1, 5 do
				if not context.state().hive.Cells["C" .. i .. ",1"].CellLocked.Value then
					firstColumn = i
					break
				end
			end

			if not firstColumn then
				return
			end

			context.logger().log("Hatching", eggType, "Bee at cell", firstColumn .. ", 1")

			if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
				context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
				task.wait(0.5)
			end

			local eggName = eggType == "Basic" and eggType or eggType .. "Bee"
			local ConstructHiveCellFromEgg, hatchOk, newHoneycomb, discoveredBees, eggUses =
				context.gameApi():Event("ConstructHiveCellFromEgg", firstColumn, 1, eggName, 1, false)

			if not hatchOk then
				context.logger().warn("Failed to hatch", eggType, "Bee Egg")
				error("return", 0)
			else
				context.gameApi():CacheSet({ "Eggs", eggName }, ConstructHiveCellFromEgg)
				context.gameApi():CacheSet("Honeycomb", newHoneycomb)
				context.gameApi():CacheSet("DiscoveredBees", discoveredBees)
				context.gameApi():CacheSet({ "Totals", "EggUses" }, eggUses)
				progression.time = nil
				task.wait(0.25)
				error("return", 0)
			end
		end
	end
end
