return function(context)
	local planterRewards

	planterRewards = function()
		local busyPlanters = {}
		local lastcycle = nil

		if not (not context.cfg().planters.rewards.enabled or context.cfg().planters.rewards.smoothie) then
			local rewards = context.cfg().planters.rewards
			local selectedCount = 0

			if not (not rewards.swirledwax or not rewards.swirledwaxp) then
				for k in pairs(rewards.swirledwaxp) do
					selectedCount += 1
				end
			end

			if not (not rewards.causticwax or not rewards.causticwaxp) then
				for k in pairs(rewards.causticwaxp) do
					selectedCount += 1
				end
			end

			if selectedCount == 0 then
				context.controls["Auto Monthly Rewards"].Set(false)
				context.ui().Notify("Auto Monthly Rewards", "You must select at least one planter")
			end
		end

		if context.cfg().planters.method == "Nectar" then
			local nectar = context.cfg().planters.nectar
			local selectedCount = 0

			if nectar.allowedplanters then
				for k in pairs(nectar.allowedplanters) do
					selectedCount += 1
				end
			end

			if selectedCount == 0 then
				context.controls["Auto Planters"].Set(false)
				context.ui().Notify("Auto Planters", "You must select at least one planter")
				return
			end

			if
				not nectar.comforting
				and not nectar.motivating
				and not nectar.satisfying
				and not nectar.refreshing
				and not nectar.invigorating
			then
				context.controls["Auto Planters"].Set(false)
				context.ui().Notify("Auto Planters", "You must select at least one nectar type")
				return
			end

			if not nectar.harvestatpercentage and not nectar.harvestaftertime then
				context.controls["Auto Planters"].Set(false)
				context.ui().Notify("Auto Planters", "You must select a harvest condition")
				return
			end
		end

		if context.cfg().planters.method == "Cycles" then
			local cycles = context.cfg().planters.cycles

			if not cycles.lastcycle or not cycles.started then
				lastcycle = 1
			else
				local cycleCfg = cycles["cycle" .. cycles.lastcycle]

				if not cycleCfg.harvestatpercentage and not cycleCfg.harvestaftertime then
					context.ui().Notify("Auto Planters", "You must select a harvest condition")
					context.controls["Auto Planters"].Set(false)
					return
				end

				local ok = not cycleCfg.harvestaftertime

				if not ok then
					local started = cycles.started
					ok = not (cycleCfg.timetoharvest * 3600 < os.time() - started)
				end

				if ok then
					if cycleCfg.harvestatpercentage then
						local anyBelowThreshold = nil

						for _, planter in ipairs(context.tracked().planters) do
							if planter.percent.Value * 100 < cycleCfg.harvestat then
								anyBelowThreshold = true
								break
							end
						end

						if not anyBelowThreshold and cycles.lastcycle == 5 then
							lastcycle = 1
						elseif not anyBelowThreshold then
							lastcycle = cycles.lastcycle + 1
						end
					end
				elseif cycles.lastcycle ~= 5 then
					lastcycle = cycles.lastcycle + 1
				else
					lastcycle = 1
				end
			end

			if lastcycle then
				local emptyCount = 0
				local nextCycle = cycles["cycle" .. lastcycle]

				for i = 1, 3 do
					if nextCycle["planter" .. i].planter == "None" then
						emptyCount += 1
					end
				end

				if not (emptyCount ~= 3 or lastcycle ~= 1) then
					context.controls["Auto Planters"].Set(false)
					context.ui().Notify("Auto Planters", "You must select at least one planter\nfor cycle 1")
					return
				end

				if emptyCount == 3 then
					cycles.lastcycle = lastcycle
					context.saveConfig()
					planterRewards()
					return
				end

				if not nextCycle.harvestatpercentage and not nextCycle.harvestaftertime then
					context.ui().Notify("Auto Planters", "You must select a harvest condition")
					context.controls["Auto Planters"].Set(false)
					return
				end
			end
		end

		if context.cfg().planters.method == "Manual" then
			local anyHarvest = false
			local anyPlant = false

			for i = 1, 3 do
				local slotCfg = context.cfg().planters.manual["planter" .. i]

				if slotCfg.plant then
					anyPlant = true
				end

				if not slotCfg.harvest then
					continue
				end

				if not (not slotCfg.harvestatpercentage and not slotCfg.harvestaftertime) then
					anyHarvest = true
					continue
				end
				context.controls["Auto Harvest" .. i].Set(false)
				context.ui().Notify("Auto Planters", "You must select a harvest condition")
				return
			end

			if not anyHarvest then
				context.controls["Auto Planters"].Set(false)
				context.ui().Notify("Auto Planters", "You must enable at least one planter to harvest")
				return
			end

			if not anyPlant then
				context.controls["Auto Planters"].Set(false)
				context.ui().Notify("Auto Planters", "You must enable at least one planter to plant")
				return
			end
		end

		if not (not context.cfg().autoquest.enabled or not context.cfg().autoquest.planters) then
			local allowedplanters = context.cfg().autoquest.allowedplanters
			local allowedCount = 0

			if allowedplanters then
				for k in pairs(allowedplanters) do
					allowedCount += 1
				end
			end

			if allowedCount == 0 then
				context.controls["Auto Quest Planters"].Set(false)
				context.ui().Notify("Auto Quest Planters", "You must select at least one planter")
				return
			end
		end

		if context.cfg().planters.rewards.enabled then
			for i = #context.tracked().planters, 1, -1 do
				local trackedPlanter = context.tracked().planters[i]
				local swirledInfo = context.planterInfo.swirled[trackedPlanter.name]
				local causticInfo = context.planterInfo.caustic[trackedPlanter.name]

				if not (not swirledInfo and not causticInfo) then
					local waxType = swirledInfo and swirledInfo.field == trackedPlanter.field and "swirled"
						or causticInfo and causticInfo.field == trackedPlanter.field and "caustic"

					if not waxType or trackedPlanter.percent.Value ~= 1 then
						if waxType then
							busyPlanters[trackedPlanter.name] = true
						end
					else
						local lastHarvestTime = context.planterInfo.timers[waxType]
						lastHarvestTime = lastHarvestTime and lastHarvestTime[trackedPlanter.name]

						if lastHarvestTime then
							if
								not (
									context.planterInfo[waxType][trackedPlanter.name].cooldown
									< os.time() - lastHarvestTime
								)
							then
								continue
							end
						end

						if not context.planterInfo.timers[waxType] then
							context.planterInfo.timers[waxType] = {}
						end

						context.planterInfo.timers[waxType][trackedPlanter.name] = os.time()
						writefile(
							"atlasplanters-" .. context.localPlayer.Name .. ".json",
							context.HttpService:JSONEncode(context.planterInfo.timers)
						)
						context.harvestPlanter(trackedPlanter)
					end
				end
			end
		end

		if not (not context.cfg().autoquest.enabled or not context.cfg().autoquest.planters) then
			local ok2 = not context.planterInfo.data

			if not ok2 then
				local time = context.planterInfo.time
				ok2 = not not (os.clock() - time > 5)
			end

			if ok2 then
				local autoquest = context.cfg().autoquest
				local questCache = context.gameApi():Cache()
				local data = {}

				for _, activeQuest in ipairs(questCache.Quests.Active) do
					local quest = context.secureCall()(context.gameApi().Quests.Get, nil, activeQuest.Name)

					if
						not (
							not quest
							or not (
								not quest.Hidden
								and not ((not autoquest.xmas or quest.Theme ~= "Xmas") and quest.Theme == "Xmas")
							)
						)
					then
						local npc = quest.NPC

						if
							not (
								not npc
								or (npc ~= "Black Bear" or not (not quest.Repeatable and autoquest.blackbear))
									and (npc ~= "Mother Bear" or not autoquest.motherbear)
									and (npc ~= "Panda Bear" or not autoquest.pandabear)
									and (npc ~= "Science Bear" or not autoquest.sciencebear)
									and (npc ~= "Dapper Bear" or not autoquest.dapperbear)
									and (npc ~= "Onett" or not autoquest.onett)
									and (npc ~= "Spirit Bear" or not autoquest.spiritbear)
									and (npc ~= "Black Bear" or not quest.Repeatable or not autoquest.blackbear2)
									and (npc ~= "Brown Bear" or not autoquest.brownbear)
									and (npc ~= "Bucko Bee" or not autoquest.buckobee)
									and (npc ~= "Riley Bee" or not autoquest.rileybee)
									and (npc ~= "Honey Bee" or not autoquest.honeybee)
									and (npc ~= "Polar Bear" or not autoquest.polarbear)
									and (npc ~= "Stick Bug" or not autoquest.stickbug)
									and (not string.find(npc, "Gummy Bear") or not autoquest.gummybear)
									and (not string.find(npc, "Bee Bear") or not autoquest.beebear)
							)
						then
							local progress =
								context.secureCall()(context.gameApi().Quests.Progress, nil, quest.Name, questCache)

							if not (not progress or type(progress) ~= "table") then
								for k, taskProgress in pairs(progress) do
									if taskProgress[1] < 1 then
										local questTask = quest.Tasks[k]
										local entry = {}

										if
											not (
												questTask.Type ~= "Collect Tokens"
												or not string.find(questTask.Tag, "Planter")
											)
										then
											entry.Type = "Planter Tokens"
										elseif questTask.Type ~= "Collect Items" or questTask.Source ~= "Planter" then
											if questTask.Type == "Collect Nectar" then
												entry.Type = "Planter Nectar"
											end
										else
											entry.Type = "Planter Items"
										end

										if entry.Type then
											local description = questTask.Description

											if type(description) ~= "string" then
												description = context.secureCall()(description, questCache)
											end

											if type(description) == "string" then
												entry.Description = description
												entry.Title = quest.Name

												if entry.Type == "Planter Tokens" then
													local match2 = context.findMatch(
														context.availableFields,
														entry.Description,
														true
													)
													local match = context.findMatch(
														context.planterInfo.planters,
														entry.Description,
														true
													)

													if match2 then
														entry.Field = match2
													end

													if match then
														entry.Planter = match
													end

													table.insert(data, entry)
												elseif entry.Type ~= "Planter Items" then
													if entry.Type == "Planter Nectar" then
														entry.NectarType = questTask.NectarType
														entry.Progress = taskProgress
														table.insert(data, entry)
													end
												else
													entry.Item = questTask.Item
													table.insert(data, entry)
												end
											end
										end
									end
								end
							end
						end
					end
				end

				context.planterInfo.time = os.clock()
				context.planterInfo.data = data
			end

			local data = context.planterInfo.data

			if data[1] then
				for _, questEntry in ipairs(data) do
					if questEntry.Type ~= "Planter Items" then
						if questEntry.Type == "Planter Tokens" then
							for _, planter in ipairs(context.tracked().planters) do
								if planter.percent.Value ~= 1 then
									if not questEntry.Field or questEntry.Field == planter.field then
										busyPlanters[planter.name] = true
									end
								else
									context.harvestPlanter(planter)
								end
							end
						end
					else
						for _, planter in ipairs(context.tracked().planters) do
							if context.isPlanterItemConflict(planter.name, planter.field, questEntry.Item) then
								if planter.percent.Value ~= 1 then
									busyPlanters[planter.name] = true
								else
									context.harvestPlanter(planter)
								end
							end
						end
					end
				end
			end
		end

		if context.cfg().planters.method == "Nectar" then
			local nectar = context.cfg().planters.nectar

			for i = #context.tracked().planters, 1, -1 do
				local currentPlanter = context.tracked().planters[i]

				if
					not busyPlanters[currentPlanter.name]
					and (not nectar.ignoresmoking or not currentPlanter.puffshrooms.Enabled)
					and not (
						(
								currentPlanter.name == "Ticket Planter"
								or currentPlanter.name == "Sticker Planter"
								or currentPlanter.name == "Festive Planter"
							)
							and currentPlanter.percent.Value ~= 1
						or not (
							currentPlanter.percent.Value == 1
							or not (
								(
									not nectar.harvestatpercentage
									or not (nectar.harvestat <= currentPlanter.percent.Value * 100)
								)
								and (
									not nectar.harvestaftertime
									or not context.planterInfo[currentPlanter.name]
									or not (
										nectar.timetoharvest
										<= currentPlanter.percent.Value * context.planterInfo[currentPlanter.name]
									)
								)
							)
						)
					)
				then
					local nectarType = nil

					for _, nectarName in ipairs({
						"comforting",
						"motivating",
						"satisfying",
						"refreshing",
						"invigorating",
					}) do
						if table.find(context.planterInfo[nectarName], currentPlanter.field) then
							nectarType = nectarName
							break
						end
					end

					if nectarType then
						nectar[nectarType .. "lastfield"] = currentPlanter.field
						context.saveConfig()
					end

					context.harvestPlanter(currentPlanter)
				end
			end
		end

		if not (context.cfg().planters.method ~= "Cycles" or not lastcycle) then
			local cycles = context.cfg().planters.cycles
			local cycleCfg = cycles["cycle" .. lastcycle]

			for i = #context.tracked().planters, 1, -1 do
				local currentPlanter = context.tracked().planters[i]

				if
					not busyPlanters[currentPlanter.name]
					and (not cycleCfg.ignoresmoking or not currentPlanter.puffshrooms.Enabled)
					and not (
						(
							currentPlanter.name == "Ticket Planter"
							or currentPlanter.name == "Sticker Planter"
							or currentPlanter.name == "Festive Planter"
						) and currentPlanter.percent.Value ~= 1
					)
				then
					if
						not (
							currentPlanter.percent.Value == 1
							or not (
								not cycleCfg.harvestatpercentage
								or not (cycleCfg.harvestat <= currentPlanter.percent.Value * 100)
							)
						)
					then
						if
							not cycleCfg.harvestaftertime
							or not cycles.started
							or not context.planterInfo[currentPlanter.name]
						then
							continue
						end
						local started = cycles.started
						if not (cycleCfg.timetoharvest * 3600 < os.time() - started) then
							continue
						end
					end

					context.harvestPlanter(currentPlanter)
				end
			end
		end

		if context.cfg().planters.method == "Manual" then
			for i = 1, 3 do
				local slotCfg = context.cfg().planters.manual["planter" .. i]

				if slotCfg.harvest then
					local planterData = context.findPlanter(slotCfg.planter)

					if
						not (
							not planterData
							or not (
								not busyPlanters[planterData.name]
								and (not slotCfg.ignoresmoking or not planterData.puffshrooms.Enabled)
								and not (
									(
											slotCfg.planter == "Ticket Planter"
											or slotCfg.planter == "Sticker Planter"
											or slotCfg.planter == "Festive Planter"
										)
										and planterData.percent.Value ~= 1
									or not (
										planterData.percent.Value == 1
										or not (
											(
												not slotCfg.harvestatpercentage
												or not (slotCfg.harvestat <= planterData.percent.Value * 100)
											)
											and (
												not slotCfg.harvestaftertime
												or not context.planterInfo[slotCfg.planter]
												or not (
													slotCfg.timetoharvest
													<= planterData.percent.Value
														* context.planterInfo[slotCfg.planter]
												)
											)
										)
									)
								)
							)
						)
					then
						context.cfg().planters.manual["planter" .. i].lastfield = planterData.field
						context.saveConfig()
						context.harvestPlanter(planterData)
					end
				end
			end
		end

		if not (not (#context.tracked().planters < 3) or context.inventory().planters) then
			local inventoryItems = context.inventory():Fetch()
			if not inventoryItems then
				return
			end
			local planters = {}

			for k in pairs(inventoryItems) do
				if string.find(k, "Planter") then
					planters[k] = true
				end
			end

			for _, planter in ipairs(context.tracked().planters) do
				planters[planter.name] = true
			end

			context.inventory().planters = planters
		end

		if #context.tracked().planters < 3 then
			if context.cfg().planters.rewards.enabled then
				local rewards = context.cfg().planters.rewards

				if not (not rewards.swirledwax or not rewards.swirledwaxp) then
					for k in pairs(rewards.swirledwaxp) do
						if #context.tracked().planters > 2 then
							break
						end

						if
							not context.findPlanter(k)
							and not (not rewards.swirledwaxp[k] or not context.inventory().planters[k])
						then
							local swirled = context.planterInfo.timers.swirled
							swirled = swirled and swirled[k]

							if not swirled or context.planterInfo.swirled[k].cooldown < os.time() - swirled then
								context.plantMonthly(k, context.planterInfo.swirled[k].field, "swirled monthly")
							end
						end
					end
				end

				if not (not rewards.causticwax or not rewards.causticwaxp) then
					for k in pairs(rewards.causticwaxp) do
						if #context.tracked().planters > 2 then
							break
						end

						if
							not context.findPlanter(k)
							and not (not rewards.causticwaxp[k] or not context.inventory().planters[k])
						then
							local caustic = context.planterInfo.timers.caustic
							caustic = caustic and caustic[k]

							if not caustic or context.planterInfo.caustic[k].cooldown < os.time() - caustic then
								context.plantMonthly(k, context.planterInfo.caustic[k].field, "caustic monthly")
							end
						end
					end
				end

				if
					not (
						not rewards.smoothie
						or not (#context.tracked().planters < 3)
						or not (
							not context.findPlanter("The Planter Of Plenty")
							and context.inventory().planters["The Planter Of Plenty"]
						)
					)
				then
					context.plantMonthly("The Planter Of Plenty", "Bamboo Field", "super smoothie monthly")
				end
			end

			if not (not context.cfg().autoquest.enabled or not context.cfg().autoquest.planters) then
				local ok3 = not context.planterInfo.data

				if not ok3 then
					local time = context.planterInfo.time
					ok3 = not not (os.clock() - time > 5)
				end

				if ok3 then
					local autoquest = context.cfg().autoquest
					local questCache = context.gameApi():Cache()
					local data = {}

					for _, activeQuest in ipairs(questCache.Quests.Active) do
						local quest = context.secureCall()(context.gameApi().Quests.Get, nil, activeQuest.Name)

						if
							not (
								not quest
								or not (
									not quest.Hidden
									and not ((not autoquest.xmas or quest.Theme ~= "Xmas") and quest.Theme == "Xmas")
								)
							)
						then
							local npc = quest.NPC

							if
								not (
									not npc
									or (npc ~= "Black Bear" or not (not quest.Repeatable and autoquest.blackbear))
										and (npc ~= "Mother Bear" or not autoquest.motherbear)
										and (npc ~= "Panda Bear" or not autoquest.pandabear)
										and (npc ~= "Science Bear" or not autoquest.sciencebear)
										and (npc ~= "Dapper Bear" or not autoquest.dapperbear)
										and (npc ~= "Onett" or not autoquest.onett)
										and (npc ~= "Spirit Bear" or not autoquest.spiritbear)
										and (npc ~= "Black Bear" or not quest.Repeatable or not autoquest.blackbear2)
										and (npc ~= "Brown Bear" or not autoquest.brownbear)
										and (npc ~= "Bucko Bee" or not autoquest.buckobee)
										and (npc ~= "Riley Bee" or not autoquest.rileybee)
										and (npc ~= "Honey Bee" or not autoquest.honeybee)
										and (npc ~= "Polar Bear" or not autoquest.polarbear)
										and (npc ~= "Stick Bug" or not autoquest.stickbug)
										and (not string.find(npc, "Gummy Bear") or not autoquest.gummybear)
										and (not string.find(npc, "Bee Bear") or not autoquest.beebear)
								)
							then
								local progress =
									context.secureCall()(context.gameApi().Quests.Progress, nil, quest.Name, questCache)

								if not (not progress or type(progress) ~= "table") then
									for k, taskProgress in pairs(progress) do
										if taskProgress[1] < 1 then
											local questTask = quest.Tasks[k]
											local entry = {}

											if
												not (
													questTask.Type ~= "Collect Tokens"
													or not string.find(questTask.Tag, "Planter")
												)
											then
												entry.Type = "Planter Tokens"
											elseif
												questTask.Type ~= "Collect Items" or questTask.Source ~= "Planter"
											then
												if questTask.Type == "Collect Nectar" then
													entry.Type = "Planter Nectar"
												end
											else
												entry.Type = "Planter Items"
											end

											if entry.Type then
												local description = questTask.Description

												if type(description) ~= "string" then
													description = context.secureCall()(description, questCache)
												end

												if type(description) == "string" then
													entry.Description = description
													entry.Title = quest.Name

													if entry.Type == "Planter Tokens" then
														local match2 = context.findMatch(
															context.availableFields,
															entry.Description,
															true
														)
														local match = context.findMatch(
															context.planterInfo.planters,
															entry.Description,
															true
														)

														if match2 then
															entry.Field = match2
														end

														if match then
															entry.Planter = match
														end

														table.insert(data, entry)
													elseif entry.Type ~= "Planter Items" then
														if entry.Type == "Planter Nectar" then
															entry.NectarType = questTask.NectarType
															entry.Progress = taskProgress
															table.insert(data, entry)
														end
													else
														entry.Item = questTask.Item
														table.insert(data, entry)
													end
												end
											end
										end
									end
								end
							end
						end
					end

					context.planterInfo.time = os.clock()
					context.planterInfo.data = data
				end

				for _, questEntry in ipairs(context.planterInfo.data) do
					if #context.tracked().planters > 2 then
						return
					end

					if questEntry.Type == "Planter Items" then
						local hasConflict = nil

						for _, planter in ipairs(context.tracked().planters) do
							if context.isPlanterItemConflict(planter.name, planter.field, questEntry.Item) then
								hasConflict = true
								break
							end
						end

						if not hasConflict then
							local allowedplanters = context.cfg().autoquest.allowedplanters
							local candyPlanter = nil
							local fieldName = nil

							if questEntry.Item == "Gumdrops" then
								if
									not (
										not allowedplanters["Candy Planter"]
										or not (
											not context.findPlanter("Candy Planter")
											and context.inventory().planters["Candy Planter"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(
										{ "Blue Flower Field", "Strawberry Field", "Pineapple Patch" },
										"Candy Planter"
									)
								end

								if
									not candyPlanter
									and not (
										not allowedplanters["The Planter Of Plenty"]
										or not (
											not context.findPlanter("The Planter Of Plenty")
											and context.inventory().planters["The Planter Of Plenty"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "The Planter Of Plenty")
								end

								if not candyPlanter then
									candyPlanter, fieldName = context.pickPlanterField({ "Stump Field" })
								end
							elseif questEntry.Item == "Blueberry" then
								candyPlanter, fieldName = context.pickPlanterField({
									"Blue Flower Field",
									"Bamboo Field",
									"Stump Field",
									"Pine Tree Forest",
								})
							elseif questEntry.Item == "Strawberry" then
								candyPlanter, fieldName = context.pickPlanterField({
									"Mushroom Field",
									"Strawberry Field",
									"Rose Field",
									"Pepper Patch",
								})
							elseif questEntry.Item == "Pineapple" then
								candyPlanter, fieldName = context.pickPlanterField({ "Pineapple Patch" })
							elseif questEntry.Item == "SunflowerSeed" then
								if
									not (
										not allowedplanters["Tacky Planter"]
										or not (
											not context.findPlanter("Tacky Planter")
											and context.inventory().planters["Tacky Planter"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "Tacky Planter")
								end

								if not candyPlanter then
									candyPlanter, fieldName = context.pickPlanterField({ "Sunflower Field" })
								end
							elseif questEntry.Item == "Honeysuckle" then
								if
									not (
										not allowedplanters["Blue Clay Planter"]
										or not (
											not context.findPlanter("Blue Clay Planter")
											and context.inventory().planters["Blue Clay Planter"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "Blue Clay Planter")
								end

								if not candyPlanter then
									candyPlanter, fieldName = context.pickPlanterField({
										"Sunflower Field",
										"Blue Flower Field",
										"Rose Field",
									})
								end
							elseif questEntry.Item == "Stinger" then
								if
									not (
										not allowedplanters["Heat-Treated Planter"]
										or not (
											not context.findPlanter("Heat-Treated Planter")
											and context.inventory().planters["Heat-Treated Planter"]
										)
									)
								then
									candyPlanter, fieldName =
										context.pickPlanterField({ "Cactus Field" }, "Heat-Treated Planter")
								end

								if not candyPlanter then
									candyPlanter, fieldName = context.pickPlanterField({ "Cactus Field", "Rose Field" })
								end
							elseif questEntry.Item == "Whirligig" then
								candyPlanter, fieldName = context.pickPlanterField({ "Pine Tree Forest" })
							elseif questEntry.Item == "Micro-Converter" then
								if
									not (
										not allowedplanters["The Planter Of Plenty"]
										or not (
											not context.findPlanter("The Planter Of Plenty")
											and context.inventory().planters["The Planter Of Plenty"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "The Planter Of Plenty")
								end

								if
									not candyPlanter
									and not (
										not allowedplanters["Blue Clay Planter"]
										or not (
											not context.findPlanter("Blue Clay Planter")
											and context.inventory().planters["Blue Clay Planter"]
										)
									)
								then
									candyPlanter, fieldName =
										context.pickPlanterField({ "Spider Field" }, "Blue Clay Planter")
								end
							elseif questEntry.Item == "JellyBeans" then
								if
									not (
										not allowedplanters["The Planter Of Plenty"]
										or not (
											not context.findPlanter("The Planter Of Plenty")
											and context.inventory().planters["The Planter Of Plenty"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "The Planter Of Plenty")
								end

								if
									not candyPlanter
									and not (
										not allowedplanters["Petal Planter"]
										or not (
											not context.findPlanter("Petal Planter")
											and context.inventory().planters["Petal Planter"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "Petal Planter")
								end

								if
									not candyPlanter
									and not (
										not allowedplanters["Candy Planter"]
										or not (
											not context.findPlanter("Candy Planter")
											and context.inventory().planters["Candy Planter"]
										)
									)
								then
									candyPlanter, fieldName = context.pickPlanterField(nil, "Candy Planter")
								end
							elseif questEntry.Item ~= "BlueExtract" then
								if questEntry.Item == "RedExtract" then
									if
										not (
											not allowedplanters["Heat-Treated Planter"]
											or not (
												not context.findPlanter("Heat-Treated Planter")
												and context.inventory().planters["Heat-Treated Planter"]
											)
										)
									then
										candyPlanter, fieldName = context.pickPlanterField(nil, "Heat-Treated Planter")
									end

									if
										not candyPlanter
										and not (
											not allowedplanters["Red Clay Planter"]
											or not (
												not context.findPlanter("Red Clay Planter")
												and context.inventory().planters["Red Clay Planter"]
											)
										)
									then
										candyPlanter, fieldName = context.pickPlanterField(nil, "Red Clay Planter")
									end
								elseif questEntry.Item ~= "Glue" then
									if questEntry.Item == "Oil" then
										if
											not (
												not allowedplanters["Hydroponic Planter"]
												or not (
													not context.findPlanter("Hydroponic Planter")
													and context.inventory().planters["Hydroponic Planter"]
												)
											)
										then
											candyPlanter, fieldName =
												context.pickPlanterField({ "Sunflower Field" }, "Hydroponic Planter")

											if not candyPlanter then
												candyPlanter, fieldName =
													context.pickPlanterField(nil, "Hydroponic Planter")
											end
										end

										if not fieldName then
											candyPlanter, fieldName = context.pickPlanterField({ "Sunflower Field" })
										end
									elseif questEntry.Item ~= "Enzymes" then
										if questEntry.Item == "Neonberry" then
											if
												not (
													not allowedplanters["The Planter Of Plenty"]
													or not (
														not context.findPlanter("The Planter Of Plenty")
														and context.inventory().planters["The Planter Of Plenty"]
													)
												)
											then
												candyPlanter, fieldName =
													context.pickPlanterField(nil, "The Planter Of Plenty")
											end

											if
												not candyPlanter
												and not (
													not allowedplanters["Pesticide Planter"]
													or not (
														not context.findPlanter("Pesticide Planter")
														and context.inventory().planters["Pesticide Planter"]
													)
												)
											then
												candyPlanter, fieldName =
													context.pickPlanterField(nil, "Pesticide Planter")
											end
										end
									else
										if
											not (
												not allowedplanters["Heat-Treated Planter"]
												or not (
													not context.findPlanter("Heat-Treated Planter")
													and context.inventory().planters["Heat-Treated Planter"]
												)
											)
										then
											candyPlanter, fieldName =
												context.pickPlanterField({ "Pineapple Patch" }, "Heat-Treated Planter")

											if not candyPlanter then
												candyPlanter, fieldName =
													context.pickPlanterField(nil, "Heat-Treated Planter")
											end
										end

										if not fieldName then
											candyPlanter, fieldName = context.pickPlanterField({ "Pineapple Patch" })
										end
									end
								elseif
									not (
										not allowedplanters["Candy Planter"]
										or not (
											not context.findPlanter("Candy Planter")
											and context.inventory().planters["Candy Planter"]
										)
									)
								then
									candyPlanter, fieldName =
										context.pickPlanterField({ "Stump Field" }, "Candy Planter")
								end
							elseif
								not (
									not allowedplanters["Hydroponic Planter"]
									or not (
										not context.findPlanter("Hydroponic Planter")
										and context.inventory().planters["Hydroponic Planter"]
									)
								)
							then
								candyPlanter, fieldName = context.pickPlanterField(nil, "Hydroponic Planter")
							end

							if candyPlanter then
								context.plantMonthly(
									candyPlanter,
									fieldName,
									questEntry.Title .. ": " .. questEntry.Item
								)
							end
						end
					end
				end

				for _, questEntry in ipairs(context.planterInfo.data) do
					if #context.tracked().planters > 2 then
						return
					end

					if questEntry.Type ~= "Planter Tokens" then
						if not (questEntry.Type ~= "Planter Nectar" or not questEntry.NectarType) then
							local nectarNeeded = questEntry.Progress[3] - questEntry.Progress[2]
							local attempts = 0
							local plantedHours = 0

							for _, planter in ipairs(context.tracked().planters) do
								local field = planter.field

								if table.find(context.planterInfo[string.lower(questEntry.NectarType)], field) then
									plantedHours += context.planterInfo[planter.name] or 0
								end
							end

							while attempts <= 3 and plantedHours * 3600 < nectarNeeded do
								attempts += 1
								local allowedplanters = context.cfg().autoquest.allowedplanters
								local nectarKey = string.lower(questEntry.NectarType)
								local bestScore = 0
								local bestPlanter = nil
								local fieldName = nil

								for _, candidateField in ipairs(context.planterInfo[nectarKey]) do
									local occupied = nil

									for _, planter in ipairs(context.tracked().planters) do
										if planter.field == candidateField then
											occupied = true
											break
										end
									end

									if not occupied and context.availableFields[candidateField] then
										for k, planter in pairs(context.planterInfo.planters) do
											if
												not (
													not allowedplanters[k]
													or not (
														not context.findPlanter(k) and context.inventory().planters[k]
													)
												)
											then
												local nectarBonus = planter.NectarTypes[nectarKey] or 0
												local growthBonus = planter.GrowthFields[candidateField] or 0

												if bestScore < nectarBonus + growthBonus then
													bestScore = nectarBonus + growthBonus
													bestPlanter = k
													fieldName = candidateField
												end
											end
										end
									end
								end

								if bestPlanter then
									context.plantMonthly(
										bestPlanter,
										fieldName,
										questEntry.Title .. ": " .. questEntry.NectarType
									)
								end
							end
						end
					else
						local hasPlanter = nil

						for _, planter in ipairs(context.tracked().planters) do
							if not questEntry.Field or questEntry.Field == planter.field then
								hasPlanter = true
								break
							end
						end

						if not hasPlanter then
							local planterToPlant, fieldName =
								context.pickPlanterField(questEntry.Field and { questEntry.Field }, questEntry.Planter)

							if planterToPlant then
								context.plantMonthly(planterToPlant, fieldName, questEntry.Title .. ": Tokens")
							end
						end
					end
				end
			end

			if context.cfg().planters.method == "Nectar" then
				local nectar = context.cfg().planters.nectar
				local allowedplanters = nectar.allowedplanters
				local attempts = 0
				local exitTo = nil

				while true do
					if not (attempts < 4) or not (#context.tracked().planters < 3) then
						exitTo = 1
						break
					else
						local nectarCandidates = {}
						attempts += 1

						for _, nectarLabel in ipairs({
							"Comforting",
							"Motivating",
							"Satisfying",
							"Refreshing",
							"Invigorating",
						}) do
							local nectarKey = string.lower(nectarLabel)

							if nectar[nectarKey] then
								local planterCount = 0

								for _, planter in ipairs(context.tracked().planters) do
									if table.find(context.planterInfo[nectarKey], planter.field) then
										planterCount += 1
									end
								end

								local buffBar = context.buffs().Nectar[nectarLabel]
								local nectarLevel = buffBar and buffBar.Size.Y.Scale * 24 or 0

								if
									planterCount == 0
									or not (planterCount ~= 1 or not (nectarLevel < nectar[nectarKey .. "min2"]))
								then
									table.insert(
										nectarCandidates,
										{ name = nectarKey, nectar = nectarLevel, p = nectar[nectarKey .. "p"] }
									)

									if nectarLevel < nectar[nectarKey .. "min2"] then
										table.insert(
											nectarCandidates,
											{ name = nectarKey, nectar = nectarLevel, p = nectar[nectarKey .. "p"] }
										)
									end
								end
							end
						end

						table.sort(nectarCandidates, function(entryA, entryB)
							local scoreA = 0
							local scoreB = 0

							if not (entryA.nectar < entryB.nectar) then
								scoreB += 1
							else
								scoreA += 1
							end

							if entryA.nectar < nectar[entryA.name .. "min2"] then
								if not (entryA.p < entryB.p) then
									scoreB += 1
								else
									scoreA += 1
								end

								scoreA += 2
							end

							if entryB.nectar < nectar[entryB.name .. "min2"] then
								if not (entryA.p < entryB.p) then
									scoreB += 1
								else
									scoreA += 1
								end

								scoreB += 2
							end

							return scoreA > scoreB
						end)

						local exitTo2 = nil

						for _, candidate in ipairs(nectarCandidates) do
							if #context.tracked().planters > 2 then
								exitTo2 = 1
								break
							else
								local bestScore = 0
								local bestPlanter = nil
								local fieldName = nil
								local name = candidate.name

								for _, candidateField in ipairs(context.planterInfo[name]) do
									local occupied = nil

									for _, planter in ipairs(context.tracked().planters) do
										if planter.field == candidateField then
											occupied = true
											break
										end
									end

									if
										not occupied
										and not (
											not context.availableFields[candidateField]
											or not nectar.ignorefielddeg and nectar[name .. "lastfield"] == candidateField
											or not (
												not nectar.blacklistedfields
												or not nectar.blacklistedfields[candidateField]
											)
										)
									then
										for k, planter in pairs(context.planterInfo.planters) do
											if
												not (
													not allowedplanters[k]
													or not (
														not context.findPlanter(k) and context.inventory().planters[k]
													)
												)
											then
												local nectarBonus = planter.NectarTypes[name] or 0
												local growthBonus = planter.GrowthFields[candidateField] or 0

												if bestScore < nectarBonus + growthBonus then
													bestScore = nectarBonus + growthBonus
													bestPlanter = k
													fieldName = candidateField
												end
											end
										end
									end
								end

								if not bestPlanter or not context.plantMonthly(bestPlanter, fieldName, name) then
									continue
								end
							end

							break
						end

						if exitTo2 ~= 1 then
							continue
						end
						break
					end
				end

				if exitTo ~= 1 then
					return
				end
			end

			if
				not (
					context.cfg().planters.method ~= "Cycles"
					or not lastcycle and not (#context.tracked().planters < 3)
				)
			then
				local cycles = context.cfg().planters.cycles
				local cycleCfg = lastcycle and cycles["cycle" .. lastcycle] or cycles["cycle" .. cycles.lastcycle]

				for i = 1, 3 do
					local slot = cycleCfg["planter" .. i]

					if
						not (
							slot.planter == "None"
							or not (#context.tracked().planters < 3)
							or not (
								not context.findPlanter(slot.planter) and context.inventory().planters[slot.planter]
							)
						)
					then
						local field = slot.field
						local occupied = nil

						for _, planter in ipairs(context.tracked().planters) do
							if planter.field == field then
								occupied = true
								break
							end
						end

						if not occupied and context.plantMonthly(slot.planter, field) then
							if lastcycle then
								cycles.lastcycle = lastcycle
							end

							cycles.started = os.time()
							context.saveConfig()
						end
					end
				end
			end

			if context.cfg().planters.method == "Manual" then
				for i = 1, 3 do
					local slotCfg = context.cfg().planters.manual["planter" .. i]

					if
						not (
							not slotCfg.plant
							or not (#context.tracked().planters < 3)
							or not (
								not context.findPlanter(slotCfg.planter)
								and context.inventory().planters[slotCfg.planter]
							)
						)
					then
						local field1 = slotCfg.field1
						local occupied = nil

						if not (slotCfg.lastfield ~= slotCfg.field1 or slotCfg.field2 == "None") then
							field1 = slotCfg.field2
						elseif slotCfg.lastfield ~= slotCfg.field2 or slotCfg.field3 == "None" then
							if not (slotCfg.lastfield ~= slotCfg.field3 or slotCfg.field4 == "None") then
								field1 = slotCfg.field4
							end
						else
							field1 = slotCfg.field3
						end

						for _, planter in ipairs(context.tracked().planters) do
							if planter.field == field1 then
								context.controls["Auto Plant" .. i].Set(false)
								occupied = true
								break
							end
						end

						if not occupied then
							context.plantMonthly(slotCfg.planter, field1)
						end
					end
				end
			end
		end
	end

	return planterRewards
end
