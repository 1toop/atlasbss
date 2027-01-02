return function(context)
	local runAutoQuest
	runAutoQuest = function(options)
		local popStarAura = context.cfg().autofarm.autopopstar
				and (context.buffs()["Pop Star Aura"] or context.buffs()["Tidal Surge"])
			or context.cfg().autofarm.autoscorchingstar and context.buffs()["Scorching Star Aura"]
			or context.cfg().autofarm.autogummystar and context.buffs()["Gummy Star Aura"]

		if not popStarAura and context.cfg().autoquest.claim2 then
			for k in pairs(context.cfg().autoquest.claim2) do
				if k ~= "Bee Bear" then
					if
						k == "Brown Bear"
						or k == "Black Bear"
						or k == "Mother Bear"
						or not (
							(k ~= "Spirit Bear" or context.state().bees ~= 35)
							and (k ~= "Onett" or not (context.state().bees >= 30))
							and not (
								(k == "Polar Bear" or k == "Honey Bee") and context.state().bees >= 15
								or not (
									(
										k ~= "Dapper Bear"
										or not (not not (context.state().bees >= 10) and context.state().dapper)
									)
									and (k ~= "Riley Bee" or not (not not (context.state().bees >= 15) and context.state().redhq))
									and (k ~= "Bucko Bee" or not context.state().bluehq)
									and (k ~= "Science Bear" or not (context.state().bees >= 10))
									and (k ~= "Panda Bear" or not (context.state().bees >= 5))
								)
							)
						)
					then
						context.claimNpcQuest(k)
					end
				else
					if not context.questData().beebear then
						for _, child in ipairs(workspace.NPCs:GetChildren()) do
							if string.find(child.Name, "Bee Bear") then
								context.questData().beebear = child.Name
								break
							end
						end
					end

					if not context.questData().beebear then
						context.cfg().autoquest.claim2[k] = nil
					else
						context.claimNpcQuest(context.questData().beebear)
					end
				end
			end
		end

		if context.cfg().autoquest.enabled then
			local data = {}
			local data2 = {}
			local autoquest = context.cfg().autoquest
			local ok14 = not context.questData().data

			if not ok14 then
				local time = context.questData().time
				ok14 = not not (os.clock() - time > 3)
			end

			if ok14 then
				local v134 = context.gameApi():Cache()

				for _, v135 in ipairs(v134.Quests.Active) do
					local v136 = context.secureCall()(context.gameApi().Quests.Get, nil, v135.Name)

					if
						not (
							not v136
							or not (
								not v136.Hidden
								and not ((not autoquest.xmas or v136.Theme ~= "Xmas") and v136.Theme == "Xmas")
							)
						)
					then
						local npc = v136.NPC

						if
							not (
								not npc
								or (npc ~= "Black Bear" or not (not v136.Repeatable and autoquest.blackbear))
									and (npc ~= "Mother Bear" or not autoquest.motherbear)
									and (npc ~= "Panda Bear" or not autoquest.pandabear)
									and (npc ~= "Science Bear" or not autoquest.sciencebear)
									and (npc ~= "Dapper Bear" or not autoquest.dapperbear)
									and (npc ~= "Onett" or not autoquest.onett)
									and (npc ~= "Spirit Bear" or not autoquest.spiritbear)
									and (npc ~= "Black Bear" or not v136.Repeatable or not autoquest.blackbear2)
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
							local v137 = context.secureCall()(context.gameApi().Quests.Progress, nil, v136.Name, v134)

							if not (not v137 or type(v137) ~= "table") then
								for k, v138 in pairs(v137) do
									if v138[1] < 1 then
										local v139 = v136.Tasks[k]
										local v140 = {}

										if not (v139.Type ~= "Collect Pollen" or not autoquest.pollen) then
											v140.Type = "Farm"
										elseif not (v139.Type ~= "Collect Goo" or not autoquest.goo) then
											v140.Type = "Goo"
										elseif
											not (
												v139.Type ~= "Defeat Monsters"
												or not autoquest.ants
												or not (
													not not (context.state().bees >= 15)
													and string.find(v139.MonsterType, "Ant")
												)
											)
										then
											v140.Type = "Ant"
										elseif not (v139.Type ~= "Defeat Monsters" or not autoquest.mobs) then
											v140.Type = "Mob"
										elseif
											not (
												v139.Type ~= "Collect Tokens"
												or not autoquest.dupedtokens
												or v139.Tag ~= "Duped Ability"
											)
										then
											v140.Type = "Duped"
										elseif
											not (
												v139.Type ~= "Collect Tokens"
												or not autoquest.ragetokens
												or v139.Tag ~= "Rage"
											)
										then
											v140.Type = "Rage"
										elseif not (v139.Type ~= "Match Pairs" or not autoquest.memorymatch) then
											v140.Type = "Match"
										elseif
											not (not string.find(v139.Type, "Puffshrooms") or not autoquest.puffshrooms)
										then
											v140.Type = "Puffshrooms"
										elseif
											not (
												v139.Type ~= "Donate To Wind Shrine"
												or not autoquest.windshrine
												or context.state().bees ~= 35
											)
										then
											v140.Type = "Donate"
										elseif
											not (
												v139.Type ~= "Use Toy"
												or not autoquest.toys
												or not string.find(v139.Toy, "Field Booster")
													and not string.find(v139.Toy, "Portal")
											)
										then
											v140.Type = "Toy"
										elseif not (v139.Type ~= "Share Jelly Beans" or not autoquest.sharebeans) then
											v140.Type = "Share"
										elseif not (v139.Type ~= "Craft Ingredients" or not autoquest.craft) then
											v140.Type = "Craft"
										elseif
											not (
												v139.Type ~= "Have Total"
												or not autoquest.blooms
												or type(v139.Tag) ~= "table"
												or v139.Tag[1] ~= "Petals"
												or not (not v139.Tag[4] or context.availableFields[v139.Tag[4]])
											)
										then
											v140.Type = "Blooms"
										elseif
											not (
												v139.Type ~= "Use Items"
												or not autoquest.rj
												or v139.Item ~= "RoyalJelly"
											)
										then
											v140.Type = "RJ"
										elseif
											v139.Type ~= "Use Items"
											or not autoquest.feedbees
											or v139.Item == "RoyalJelly"
										then
											if
												not (
													v139.Type ~= "Have Bees"
													or not autoquest.levelbees
													or not v139.Level
												)
											then
												v140.Type = "Level"
											end
										else
											v140.Type = "Items"
										end

										if v140.Type then
											local description = v139.Description

											if type(description) ~= "string" then
												description = context.secureCall()(description, v134)
											end

											if type(description) == "string" then
												v140.Theme = v136.Theme
												v140.Description = description
												v140.Title = v136.Name

												if
													not (
														v140.Type ~= "Farm"
														or not autoquest.ants
														or not (
															not not (context.state().bees >= 15)
															and v139.Zone == "Ant Field"
														)
													)
												then
													v140.Type = "Ant"
													table.insert(data2, v140)
												elseif v140.Type == "Farm" or v140.Type == "Goo" then
													if
														not (not v139.Zone or not context.availableFields[v139.Zone])
													then
														v140.Type2 = "Field"
														v140.Field = v139.Zone
														table.insert(data, v140)
													elseif not v139.Color then
														if
															not (
																not autoquest.tools
																or not v139.Tag
																or not table.find(context.questData().tools, v139.Tag)
															)
														then
															v140.Type = "Tool"
															v140.Tool = v139.Tag
															table.insert(data2, v140)
														end
													else
														v140.Type2 = "Color"
														v140.Color = v139.Color
														table.insert(data, v140)
													end
												elseif
													not (v140.Type ~= "Duped" or not context.tracked().corruptedfield)
												then
													v140.Field = context.tracked().corruptedfield
													table.insert(data, v140)
												elseif
													not (
														v140.Type ~= "Items"
														or not string.find(v140.Description, "Feed")
													)
												then
													v140.Type = "Feed"
													v140.Progress = v138
													table.insert(data2, v140)
												elseif v140.Type ~= "Blooms" then
													if
														v140.Type == "Craft"
														or v140.Type == "Share"
														or v140.Type == "RJ"
														or v140.Type == "Donate"
													then
														v140.Progress = v138
														table.insert(data2, v140)
													elseif
														v140.Type == "Ant"
														or v140.Type == "Mob"
														or v140.Type == "Rage"
														or v140.Type == "Puffshrooms"
														or v140.Type == "Toy"
														or v140.Type == "Match"
													then
														table.insert(data2, v140)
													end
												elseif not v139.Tag[4] then
													local match = context.findMatch(
														context.questData().petaltypes,
														v140.Description
													)

													if match then
														v140.Color = match
														table.insert(data, v140)
													end
												else
													v140.Field = v139.Tag[4]
													table.insert(data, v140)
												end
											end
										end
									end
								end
							end
						end
					end
				end

				context.questData().time = os.clock()
				context.questData().data = data
				context.questData().data2 = data2
			else
				data = context.questData().data
				data2 = context.questData().data2
			end

			if not popStarAura then
				local tool_ = nil

				table.sort(data2, function(v134, v135)
					return v134.Type == "Ant" and v135.Type == "Rage"
				end)

				for _, v134 in ipairs(data2) do
					if v134.Type == "Ant" then
						context.doAntChallenge()
						continue
					end

					if v134.Type == "Mob" or v134.Type == "Rage" then
						if
							not (
								v134.Type ~= "Rage"
								or not (
									not not (context.state().bees >= 15)
									and not context.mobCooldown(context.monsterSpawners().StumpSnail)
								)
							)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Stump Snail"
									or "Auto Quest: Collecting rage tokens from Stump Snail",
								"(" .. v134.Title .. ")"
							)
							context.killStumpSnail(true)
						end

						if
							context.state().bees >= 15
							and (v134.Type == "Rage" or string.find(v134.Description, "Werewolf"))
							and not context.mobCooldown(context.monsterSpawners().WerewolfCave)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Werewolf"
									or "Auto Quest: Collecting rage tokens from Werewolf",
								"(" .. v134.Title .. ")"
							)
							if context.fightFieldMobs("WerewolfCave") then
								return
							end
						end

						if
							context.state().bees >= 15
							and (v134.Type == "Rage" or string.find(v134.Description, "Mantis"))
							and not context.mobCooldown(context.monsterSpawners().ForestMantis1)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Mantis"
									or "Auto Quest: Collecting rage tokens from Mantis",
								"(" .. v134.Title .. ")"
							)
							if context.fightFieldMobs("ForestMantis1", "ForestMantis2") then
								return
							end
						end

						if
							context.state().bees >= 15
							and (v134.Type == "Rage" or string.find(v134.Description, "Scorpion"))
							and not context.mobCooldown(context.monsterSpawners().RoseBush)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Scorpion"
									or "Auto Quest: Collecting rage tokens from Scorpion",
								"(" .. v134.Title .. ")"
							)
							if context.fightFieldMobs("RoseBush", "RoseBush2") then
								return
							end
						end

						if
							(v134.Type == "Rage" or string.find(v134.Description, "Ladybug"))
							and (
								not context.mobCooldown(context.monsterSpawners().MushroomBush)
								or not context.mobCooldown(context.monsterSpawners()["Ladybug Bush"])
							)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Ladybug"
									or "Auto Quest: Collecting rage tokens from Ladybug",
								"(" .. v134.Title .. ")"
							)
							local MushroomBush = context.fightFieldMobs("MushroomBush")
							local ladybugBush = context.fightFieldMobs("Ladybug Bush", "Rhino Bush")
							if not (not MushroomBush and not ladybugBush) then
								return
							end
						end

						if
							(v134.Type == "Rage" or string.find(v134.Description, "Rhino Beetle"))
							and (
								not context.mobCooldown(context.monsterSpawners()["Rhino Bush"])
								or not context.mobCooldown(context.monsterSpawners()["Rhino Cave 1"])
								or context.state().bees >= 5 and not context.mobCooldown(
									context.monsterSpawners()["Rhino Cave 2"]
								)
								or context.state().bees >= 10
									and not context.mobCooldown(context.monsterSpawners().PineappleBeetle)
							)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Rhino Beetle"
									or "Auto Quest: Collecting rage tokens from Rhino Beetle",
								"(" .. v134.Title .. ")"
							)
							local rhinoBush = context.fightFieldMobs("Rhino Bush", "Ladybug Bush")
							local rhinoCave1 = context.fightFieldMobs("Rhino Cave 1")
							local rhinoCave2 = context.state().bees >= 5
								and context.fightFieldMobs("Rhino Cave 2", "Rhino Cave 3")
							local PineappleBeetle = context.state().bees >= 10
								and context.fightFieldMobs("PineappleBeetle", "PineappleMantis1")
							if not (not rhinoBush and not rhinoCave1 and not rhinoCave2 and not PineappleBeetle) then
								return
							end
						end

						if
							context.state().bees >= 10
							and (v134.Type == "Rage" or string.find(v134.Description, "Mantis"))
							and not context.mobCooldown(context.monsterSpawners().PineappleMantis1)
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Mantis"
									or "Auto Quest: Collecting rage tokens from Mantis",
								"(" .. v134.Title .. ")"
							)
							if context.fightFieldMobs("PineappleMantis1", "PineappleBeetle") then
								return
							end
						end

						if
							context.state().bees >= 5
							and (v134.Type == "Rage" or string.find(v134.Description, "Spider"))
							and not context.mobCooldown(context.monsterSpawners()["Spider Cave"])
						then
							context.questData():Status(
								v134.Type == "Mob" and "Auto Quest: Defeating Spider"
									or "Auto Quest: Collecting rage tokens from Spider",
								"(" .. v134.Title .. ")"
							)
							if context.fightFieldMobs("Spider Cave") then
								return
							end
						end

						if
							not (
								not not (context.state().bees >= 5)
								and (v134.Type == "Rage" or string.find(v134.Description, "Ladybug"))
								and not context.mobCooldown(context.monsterSpawners()["Ladybug Bush 2"])
							)
						then
							continue
						end
						context.questData():Status(
							v134.Type == "Mob" and "Auto Quest: Defeating Ladybug"
								or "Auto Quest: Collecting rage tokens from Ladybug",
							"(" .. v134.Title .. ")"
						)
						if not context.fightFieldMobs("Ladybug Bush 2", "Ladybug Bush 3") then
							continue
						end
						return
					end

					if v134.Type == "Feed" then
						local ok15 = not context.questData().feedtime

						if not ok15 then
							local feedtime = context.questData().feedtime
							ok15 = not not (os.clock() - feedtime > 3)
						end

						if ok15 then
							local match = context.findMatch(context.questData().feeditems, v134.Description)
							local v136, v137

							if not v134.Progress then
								v136, v137 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
							else
								v136 = v134.Progress[2]
								v137 = v134.Progress[3]
							end

							context.questData().feedtime = os.clock()
							if not match or not v136 or not v137 then
								continue
							end
							local v138 = tonumber(v136)
							local v139 = tonumber(v137)
							local v140 = v139 - v138

							if match ~= "Strawberries" then
								if match == "Blueberries" then
									match = "Blueberry"
								end
							else
								match = "Strawberry"
							end

							if not context.inventory():Has({ [match] = v140 }) then
								continue
							end
							local Honeycomb = context.gameApi():Cache("Honeycomb")
							local v141 = nil

							for k in pairs(Honeycomb) do
								for k2 in pairs(Honeycomb[k]) do
									local v142 = Honeycomb[k][k2]

									if not v141 or v142.Bond < v141.Bond then
										v141 = { Col = k, Row = k2, Bond = v142.Bond }
									end
								end
							end

							if not v141 then
								continue
							end

							if not v134.Progress then
								context.questData():Status("Debug:", v138 .. " / " .. v139, desc)
							end

							context
								.questData()
								:Status("Auto Quest: Feeding x" .. v140, match, "to bee at", v141.Col, v141.Row)

							if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
								context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local v142 = string.gsub(match, " ", "")
							local ConstructHiveCellFromEgg, v143, v144, v145, v146 = context.gameApi():Event(
								"ConstructHiveCellFromEgg",
								tonumber(string.sub(v141.Col, 2)),
								tonumber(string.sub(v141.Row, 2)),
								v142,
								v140,
								false
							)

							if not v143 then
								context.logger().warn("Failed to feed bee")
								task.wait(1)
							else
								context.gameApi():CacheSet({ "Eggs", v142 }, ConstructHiveCellFromEgg)
								context.gameApi():CacheSet("Honeycomb", v144)
								context.gameApi():CacheSet("DiscoveredBees", v145)
								context.gameApi():CacheSet({ "Totals", "EggUses" }, v146)
								task.wait(0.25)
								error("return", 0)
							end

							continue
						end
					end

					if v134.Type == "Level" then
						local ok16 = not context.questData().feedtime

						if not ok16 then
							local feedtime = context.questData().feedtime
							ok16 = not not (os.clock() - feedtime > 3)
						end

						if ok16 then
							local v135, v136

							if not v134.Progress then
								v135, v136 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
							else
								v135 = v134.Progress[2]
								v136 = v134.Progress[3]
							end

							context.questData().feedtime = os.clock()
							local level = v134.Level or string.match(v134.Description, "Level (%d+)")
							if not v135 or not v136 or not level then
								continue
							end
							local v137 = tonumber(v135)
							local v138 = tonumber(v136)
							local v139 = tonumber(level)
							local Honeycomb = context.gameApi():Cache("Honeycomb")
							local v140 = nil

							while not v140 and v139 > 0 do
								for k in pairs(Honeycomb) do
									for k2 in pairs(Honeycomb[k]) do
										local v141 = Honeycomb[k][k2]
										local v142 = context.questData().bond[v141.Lvl] - v141.Bond

										if not (v141.Lvl + 1 ~= v139 or not (not v140 or v142 < v140.Needed)) then
											v140 = { Col = k, Row = k2, Needed = v142 }
										end
									end
								end

								if not v140 then
									v139 -= 1
								end
							end

							if not v140 or not context.inventory():Has({ Treat = math.ceil(v140.Needed / 10) }) then
								continue
							end

							if not v134.Progress or not v134.Level then
								context.questData():Status("Debug:", "lvl", v139, v137 .. " / " .. v138, desc)
							end

							local col = v140.Col
							local row = v140.Row
							context.questData():Status(
								"Auto Quest: Feeding x" .. math.ceil(v140.Needed / 10),
								"Treats to bee at",
								col,
								row
							)

							if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
								context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local ConstructHiveCellFromEgg, v141, v142, v143, v144 = context.gameApi():Event(
								"ConstructHiveCellFromEgg",
								tonumber(string.sub(v140.Col, 2)),
								tonumber(string.sub(v140.Row, 2)),
								"Treat",
								math.ceil(v140.Needed / 10),
								false
							)

							if not v141 then
								context.logger().warn("Failed to feed bee")
								task.wait(1)
							else
								context.gameApi():CacheSet({ "Eggs", "Treat" }, ConstructHiveCellFromEgg)
								context.gameApi():CacheSet("Honeycomb", v142)
								context.gameApi():CacheSet("DiscoveredBees", v143)
								context.gameApi():CacheSet({ "Totals", "EggUses" }, v144)
								task.wait(0.25)
								error("return", 0)
							end

							continue
						end
					end

					if v134.Type == "RJ" then
						local ok17 = not context.questData().feedtime

						if not ok17 then
							local feedtime = context.questData().feedtime
							ok17 = not not (os.clock() - feedtime > 3)
						end

						if ok17 then
							local v135, v136

							if not v134.Progress then
								v135, v136 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
							else
								v135 = v134.Progress[2]
								v136 = v134.Progress[3]
							end

							context.questData().feedtime = os.clock()
							if not v135 or not v136 then
								continue
							end
							local v137 = tonumber(v135)
							local v138 = tonumber(v136)
							local Honeycomb = context.gameApi():Cache("Honeycomb")
							local v139 = nil

							for k in pairs(Honeycomb) do
								for k2 in pairs(Honeycomb[k]) do
									local v140 = Honeycomb[k][k2]
									local v141 = false
									local type_ = v140.Type

									for _, trait in ipairs(v140.Traits) do
										if trait == "Gifted" then
											v141 = true
											break
										end
									end

									if
										not v141
										and (not autoquest.rjbl or not autoquest.rjbl[type_])
										and (
											type_ == "Basic"
											or type_ == "Bomber"
											or type_ == "Brave"
											or type_ == "Bumble"
											or type_ == "Cool"
											or type_ == "Hasty"
											or type_ == "Looker"
											or type_ == "Rad"
											or type_ == "Rascal"
											or type_ == "Stubborn"
										)
									then
										v139 = { Col = k, Row = k2 }
										break
									end
								end

								if not v139 then
									continue
								end
								break
							end

							if not v139 or not context.inventory():Has({ ["Royal Jelly"] = 1 }) then
								continue
							end

							if not v134.Progress then
								context.questData():Status("Debug:", v137 .. " / " .. v138, desc)
							end

							context.questData():Status("Auto Quest: Using Royal Jelly on bee at", v139.Col, v139.Row)
							context.gameApi():Event("PlayerSettingsEvent", "RollToLegendary", false)
							context.gameApi():Event("PlayerSettingsEvent", "RollToMythic", false)
							context.gameApi():Event("PlayerSettingsEvent", "RollToMutation", false)
							context.gameApi():Event("PlayerSettingsEvent", "RollToGifted", false)

							if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
								context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local ConstructHiveCellFromEgg, v140, v141, v142, v143 = context.gameApi():Event(
								"ConstructHiveCellFromEgg",
								tonumber(string.sub(v139.Col, 2)),
								tonumber(string.sub(v139.Row, 2)),
								"RoyalJelly",
								1,
								false
							)

							if not v140 then
								context.logger().warn("Failed to use royal jelly")
								task.wait(1)
							else
								context.gameApi():CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
								context.gameApi():CacheSet("Honeycomb", v141)
								context.gameApi():CacheSet("DiscoveredBees", v142)
								context.gameApi():CacheSet({ "Totals", "EggUses" }, v143)
								task.wait(0.25)
								error("return", 0)
							end

							continue
						end
					end

					if v134.Type == "Donate" then
						if not context.getTimer("Wind Shrine") then
							local v135 = context.gameApi():Cache({ "SystemTimes", "WindShrine" })

							if not (not v135 or not (workspace:GetServerTimeNow() - v135 < 3600)) then
								context.setTimer(
									"Wind Shrine",
									os.time() + (3600 - (workspace:GetServerTimeNow() - v135))
								)
							end
						end

						if context.getTimer("Wind Shrine") then
							local now = os.time()
							if not (context.getTimer("Wind Shrine") < now) then
								continue
							end
						end

						local forcedItem = context.findMatch(context.questData().shrineitems, v134.Description)
						local currentText, targetText

						if not v134.Progress then
							currentText, targetText =
								string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
						else
							currentText = v134.Progress[2]
							targetText = v134.Progress[3]
						end

						if not (not forcedItem or not currentText or not targetText) then
							local v138 = tonumber(currentText)
							local forcedAmount = tonumber(targetText) - v138

							if forcedItem == "Strawberries" then
								forcedItem = "Strawberry"
							elseif forcedItem == "Blueberries" then
								forcedItem = "Blueberry"
							elseif forcedItem ~= "Pineapples" then
								if forcedItem == "Royal Jellies" then
									forcedItem = "Royal Jelly"
								end
							else
								forcedItem = "Pineapple"
							end

							if context.inventory():Has({ [forcedItem] = forcedAmount }) then
								context.windShrine(forcedItem, forcedAmount)
							end
						end
					elseif v134.Type ~= "Toy" then
						if v134.Type ~= "Match" then
							if v134.Type ~= "Puffshrooms" then
								local character, name, tool_2, ok, v135, v136, v137, v138, v139, v140, time, v141, v142, v143, now, v144, v145, heartbeat, ok18, jellyBeans, position2, v146, currentCamera, v147, gyro, jellyBeans2, v148, v149, v150, v151

								if not (v134.Type ~= "Craft" or not (context.state().bees >= 15)) then
									if context.getTimer("Blender") then
										local now2 = os.time()

										if not (context.getTimer("Blender") < now2) then
											if
												v134.Type ~= "Share"
												or not context.inventory():Has({ ["Jelly Beans"] = 1 })
											then
												if v134.Type == "Tool" then
													tool_ = v134.Tool
													character = context.localPlayer.Character

													if
														not character:FindFirstChild(v134.Tool)
														and not autoquest.oldtool
													then
														name = nil
														tool_2 = v134.Tool

														if table.find(context.gameApi():Cache().Collectors, tool_2) then
															for _, child in ipairs(workspace.Shops:GetChildren()) do
																for _, child2 in ipairs(child.Items:GetChildren()) do
																	if child2.Name == v134.Tool then
																		name = child.Name
																		break
																	end
																end
															end

															if
																not (
																	not name
																	or not (
																		name == "BasicShop"
																		or not (
																			(
																				name ~= "ProShop"
																				or not (context.state().bees >= 10)
																			)
																			and (name ~= "Mountaintop" or not (context.state().bees >= 25))
																			and (name ~= "BlueHQ" or not context.state().bluehq)
																			and (
																				name ~= "RedHQ"
																				or not context.state().redhq
																			)
																		)
																	)
																)
															then
																context
																	.questData()
																	:Status("Auto Quest: Equipping", v134.Tool)
																ok = nil

																for i = 1, 4 do
																	ok = ok
																		or pcall(
																			context.goTo,
																			context.locations[name],
																			name
																		)
																end

																if not ok then
																	task.wait(1)
																	error("return", 0)
																end

																task.wait(0.25)
																context.gameApi():Event(
																	"ItemPackageEvent",
																	"Equip",
																	{ Type = v134.Tool, Category = "Collector" }
																)
																context.gameApi():CacheUpdate()

																if not autoquest.oldtool then
																	autoquest.oldtool =
																		context.gameApi():Cache("EquippedCollector")
																	context.saveConfig()
																end
															end
														end
													end
												end
											else
												if not v134.Progress then
													v135, v136 = string.match(
														string.gsub(v134.Description, ",", ""),
														"(%d+%a?)/(%d+%a?)"
													)
													v137 = v135
													v138 = v136
												else
													v137 = v134.Progress[2]
													v138 = v134.Progress[3]
												end

												if not (not v137 or not v138) then
													v139 = tonumber(v137)
													v140 = tonumber(v138) - v139

													if not context.questData().players then
														context.questData().players = {}
													end

													for _, v152 in game.Players:GetPlayers() do
														if v152 ~= context.localPlayer then
															if context.questData().players[v152.Name] then
																time = context.questData().players[v152.Name].time
																if not (os.clock() - time > 3) then
																	continue
																end
															end

															v141 = workspace:FindFirstChild(v152.Name)

															if v141 then
																context.questData().players[v152.Name] = {
																	time = os.clock(),
																	pos = v141.HumanoidRootPart.Position,
																}
															end
														end
													end

													for k, player in pairs(context.questData().players) do
														v142 = workspace:FindFirstChild(k)

														if
															not (
																not v142
																or not (
																	(v142.HumanoidRootPart.Position - player.pos).magnitude
																	> 5
																)
															)
														then
															v143 = context.getFieldAt(v142.HumanoidRootPart.Position)

															if
																not (not v143 or not context.availableFields[v143.Name])
															then
																context.questData():Status(
																	"Auto Quest: Sharing jelly beans with",
																	k,
																	"in",
																	v143.Name
																)
																now, v144, v145 = os.clock()

																while
																	not v144
																	and v140 > 0
																	and os.clock() - now < 300
																do
																	heartbeat = context.RunService.Heartbeat

																	if heartbeat:Wait() then
																		context.setField(v143.Name)
																		context.goToField()
																		ok18 =
																			not context.cache().Materials["Jelly Beans"]

																		if not ok18 then
																			jellyBeans =
																				context.cache().Materials["Jelly Beans"]
																			ok18 = not not (os.time() - jellyBeans > 30)
																		end

																		if ok18 then
																			position2 = v143.Position
																			v146 = v143.Size / 2
																			context.walkTo(
																				Vector3.new(
																					position2.X + v146.X,
																					position2.Y,
																					position2.Z + v146.Z
																				),
																				true,
																				8
																			)

																			if
																				context.cfg().face.method ~= "BodyGyro"
																			then
																				if
																					context.UserInputService.MouseIcon
																					~= "rbxasset://textures/MouseLockedCursor.png"
																				then
																					context.input.prepareInput()
																					context.input.pressKey(
																						Enum.KeyCode.LeftShift
																					)
																				end

																				currentCamera = workspace.CurrentCamera
																				currentCamera.CFrame = CFrame.lookAt(
																					currentCamera.CFrame.Position,
																					Vector3.new(
																						position2.X,
																						currentCamera.CFrame.Position.Y
																							- 30,
																						position2.Z
																					)
																				)
																				task.wait(0.2)

																				if
																					context.UserInputService.MouseIcon
																					== "rbxasset://textures/MouseLockedCursor.png"
																				then
																					context.input.prepareInput()
																					context.input.pressKey(
																						Enum.KeyCode.LeftShift
																					)
																				end
																			else
																				context.state().stopface = true
																				context.state().questgyro = true
																				v147 = context.getRootPart()
																				gyro = context.state().gyro

																				if not gyro then
																					gyro = Instance.new("BodyGyro")
																					context.state().gyro = gyro
																					gyro.D = 0
																					gyro.P = 5000
																					gyro.Parent = v147
																				end

																				gyro.MaxTorque =
																					Vector3.new(0, math.huge, 0)
																				gyro.CFrame =
																					CFrame.new(v147.Position, position2)
																				task.wait(0.5)
																				gyro:Destroy()
																				context.state().gyro = nil
																				context.state().stopface = nil
																				context.state().questgyro = nil
																			end

																			v145 = true
																			context
																				.logger()
																				.log("Jelly beans left to share:", v140)
																			context.inventory():Use("Jelly Beans", 1)
																			context.cache().Materials["Jelly Beans"] =
																				os.time()
																			context.saveConfig(true)
																			task.wait(6)

																			if
																				context
																					.inventory()
																					:Has({ ["Jelly Beans"] = 1 })
																			then
																				if context.cfg().combat.avoidmobs then
																					context.getAggroMobs()
																				end

																				if context.cfg().face.shiftlock then
																					context.input:handleShiftLock(true)
																				end

																				context.reportStatus(3)
																				context.farmStep(options)
																				continue
																			end
																		else
																			if v145 then
																				jellyBeans2 =
																					context.cache().Materials["Jelly Beans"]

																				if os.time() - jellyBeans2 > 15 then
																					v148 = context.gameApi():Cache()

																					for _, v152 in
																						ipairs(v148.Quests.Active)
																					do
																						v149 = context.secureCall()(
																							context.gameApi().Quests.Get,
																							nil,
																							v152.Name
																						)

																						if
																							not (
																								not v149
																								or not (
																									not v149.Hidden
																									and v149.Name
																										== v134.Title
																								)
																							)
																						then
																							v150 = context.secureCall()(
																								context.gameApi().Quests.Progress,
																								nil,
																								v149.Name,
																								v148
																							)

																							if
																								not (
																									not v150
																									or type(v150)
																										~= "table"
																								)
																							then
																								for k2, v153 in
																									pairs(v150)
																								do
																									if
																										not (
																											v149.Tasks[k2].Type
																												~= "Share Jelly Beans"
																											or not v153[2]
																											or not v153[3]
																										)
																									then
																										v151 = v153[3]
																											- v153[2]

																										if
																											v140 ~= v151
																										then
																											context
																												.logger()
																												.log(
																													"Amount shared:",
																													v140
																														- v151
																												)
																											v140 = v151
																										else
																											context
																												.logger()
																												.log(
																													"Amount shared: 0"
																												)
																											v144 = true
																										end
																									end
																								end
																							end
																						end
																					end

																					v145 = false
																				end
																			end

																			if context.cfg().combat.avoidmobs then
																				context.getAggroMobs()
																			end

																			if context.cfg().face.shiftlock then
																				context.input:handleShiftLock(true)
																			end

																			context.reportStatus(3)
																			context.farmStep(options)
																			continue
																		end
																	end

																	break
																end

																error("return", 0)
															end
														end
													end
												end
											end

											continue
										end
									end

									if not workspace.Gates["Badge Build Gate"].Door.CanCollide then
										context.useBlender(
											"Gumdrops",
											v134.Progress[3] - v134.Progress[2],
											true,
											"Auto Quest:"
										)
									elseif
										v134.Type ~= "Share" or not context.inventory():Has({ ["Jelly Beans"] = 1 })
									then
										if v134.Type == "Tool" then
											tool_ = v134.Tool
											character = context.localPlayer.Character

											if not character:FindFirstChild(v134.Tool) and not autoquest.oldtool then
												name = nil
												tool_2 = v134.Tool

												if table.find(context.gameApi():Cache().Collectors, tool_2) then
													for _, child in ipairs(workspace.Shops:GetChildren()) do
														for _, child2 in ipairs(child.Items:GetChildren()) do
															if child2.Name == v134.Tool then
																name = child.Name
																break
															end
														end
													end

													if
														not (
															not name
															or not (
																name == "BasicShop"
																or not (
																	(
																		name ~= "ProShop"
																		or not (context.state().bees >= 10)
																	)
																	and (name ~= "Mountaintop" or not (context.state().bees >= 25))
																	and (name ~= "BlueHQ" or not context.state().bluehq)
																	and (name ~= "RedHQ" or not context.state().redhq)
																)
															)
														)
													then
														context.questData():Status("Auto Quest: Equipping", v134.Tool)
														ok = nil

														for i = 1, 4 do
															ok = ok
																or pcall(context.goTo, context.locations[name], name)
														end

														if not ok then
															task.wait(1)
															error("return", 0)
														end

														task.wait(0.25)
														context.gameApi():Event(
															"ItemPackageEvent",
															"Equip",
															{ Type = v134.Tool, Category = "Collector" }
														)
														context.gameApi():CacheUpdate()

														if not autoquest.oldtool then
															autoquest.oldtool =
																context.gameApi():Cache("EquippedCollector")
															context.saveConfig()
														end
													end
												end
											end
										end
									else
										if not v134.Progress then
											v135, v136 = string.match(
												string.gsub(v134.Description, ",", ""),
												"(%d+%a?)/(%d+%a?)"
											)
											v137 = v135
											v138 = v136
										else
											v137 = v134.Progress[2]
											v138 = v134.Progress[3]
										end

										if not (not v137 or not v138) then
											v139 = tonumber(v137)
											v140 = tonumber(v138) - v139

											if not context.questData().players then
												context.questData().players = {}
											end

											for _, v152 in game.Players:GetPlayers() do
												if v152 ~= context.localPlayer then
													if context.questData().players[v152.Name] then
														time = context.questData().players[v152.Name].time
														if not (os.clock() - time > 3) then
															continue
														end
													end

													v141 = workspace:FindFirstChild(v152.Name)

													if v141 then
														context.questData().players[v152.Name] = {
															time = os.clock(),
															pos = v141.HumanoidRootPart.Position,
														}
													end
												end
											end

											for k, player in pairs(context.questData().players) do
												v142 = workspace:FindFirstChild(k)

												if
													not (
														not v142
														or not (
															(v142.HumanoidRootPart.Position - player.pos).magnitude > 5
														)
													)
												then
													v143 = context.getFieldAt(v142.HumanoidRootPart.Position)

													if not (not v143 or not context.availableFields[v143.Name]) then
														context.questData():Status(
															"Auto Quest: Sharing jelly beans with",
															k,
															"in",
															v143.Name
														)
														now, v144, v145 = os.clock()

														while not v144 and v140 > 0 and os.clock() - now < 300 do
															heartbeat = context.RunService.Heartbeat

															if heartbeat:Wait() then
																context.setField(v143.Name)
																context.goToField()
																ok18 = not context.cache().Materials["Jelly Beans"]

																if not ok18 then
																	jellyBeans =
																		context.cache().Materials["Jelly Beans"]
																	ok18 = not not (os.time() - jellyBeans > 30)
																end

																if ok18 then
																	position2 = v143.Position
																	v146 = v143.Size / 2
																	context.walkTo(
																		Vector3.new(
																			position2.X + v146.X,
																			position2.Y,
																			position2.Z + v146.Z
																		),
																		true,
																		8
																	)

																	if context.cfg().face.method ~= "BodyGyro" then
																		if
																			context.UserInputService.MouseIcon
																			~= "rbxasset://textures/MouseLockedCursor.png"
																		then
																			context.input.prepareInput()
																			context.input.pressKey(
																				Enum.KeyCode.LeftShift
																			)
																		end

																		currentCamera = workspace.CurrentCamera
																		currentCamera.CFrame = CFrame.lookAt(
																			currentCamera.CFrame.Position,
																			Vector3.new(
																				position2.X,
																				currentCamera.CFrame.Position.Y - 30,
																				position2.Z
																			)
																		)
																		task.wait(0.2)

																		if
																			context.UserInputService.MouseIcon
																			== "rbxasset://textures/MouseLockedCursor.png"
																		then
																			context.input.prepareInput()
																			context.input.pressKey(
																				Enum.KeyCode.LeftShift
																			)
																		end
																	else
																		context.state().stopface = true
																		context.state().questgyro = true
																		v147 = context.getRootPart()
																		gyro = context.state().gyro

																		if not gyro then
																			gyro = Instance.new("BodyGyro")
																			context.state().gyro = gyro
																			gyro.D = 0
																			gyro.P = 5000
																			gyro.Parent = v147
																		end

																		gyro.MaxTorque = Vector3.new(0, math.huge, 0)
																		gyro.CFrame =
																			CFrame.new(v147.Position, position2)
																		task.wait(0.5)
																		gyro:Destroy()
																		context.state().gyro = nil
																		context.state().stopface = nil
																		context.state().questgyro = nil
																	end

																	v145 = true
																	context
																		.logger()
																		.log("Jelly beans left to share:", v140)
																	context.inventory():Use("Jelly Beans", 1)
																	context.cache().Materials["Jelly Beans"] = os.time()
																	context.saveConfig(true)
																	task.wait(6)

																	if
																		context.inventory():Has({ ["Jelly Beans"] = 1 })
																	then
																		if context.cfg().combat.avoidmobs then
																			context.getAggroMobs()
																		end

																		if context.cfg().face.shiftlock then
																			context.input:handleShiftLock(true)
																		end

																		context.reportStatus(3)
																		context.farmStep(options)
																		continue
																	end
																else
																	if v145 then
																		jellyBeans2 =
																			context.cache().Materials["Jelly Beans"]

																		if os.time() - jellyBeans2 > 15 then
																			v148 = context.gameApi():Cache()

																			for _, v152 in ipairs(v148.Quests.Active) do
																				v149 = context.secureCall()(
																					context.gameApi().Quests.Get,
																					nil,
																					v152.Name
																				)

																				if
																					not (
																						not v149
																						or not (
																							not v149.Hidden
																							and v149.Name
																								== v134.Title
																						)
																					)
																				then
																					v150 = context.secureCall()(
																						context.gameApi().Quests.Progress,
																						nil,
																						v149.Name,
																						v148
																					)

																					if
																						not (
																							not v150
																							or type(v150) ~= "table"
																						)
																					then
																						for k2, v153 in pairs(v150) do
																							if
																								not (
																									v149.Tasks[k2].Type
																										~= "Share Jelly Beans"
																									or not v153[2]
																									or not v153[3]
																								)
																							then
																								v151 = v153[3] - v153[2]

																								if v140 ~= v151 then
																									context
																										.logger()
																										.log(
																											"Amount shared:",
																											v140 - v151
																										)
																									v140 = v151
																								else
																									context
																										.logger()
																										.log(
																											"Amount shared: 0"
																										)
																									v144 = true
																								end
																							end
																						end
																					end
																				end
																			end

																			v145 = false
																		end
																	end

																	if context.cfg().combat.avoidmobs then
																		context.getAggroMobs()
																	end

																	if context.cfg().face.shiftlock then
																		context.input:handleShiftLock(true)
																	end

																	context.reportStatus(3)
																	context.farmStep(options)
																	continue
																end
															end

															break
														end

														error("return", 0)
													end
												end
											end
										end
									end
								elseif v134.Type ~= "Share" or not context.inventory():Has({ ["Jelly Beans"] = 1 }) then
									if v134.Type == "Tool" then
										tool_ = v134.Tool
										character = context.localPlayer.Character

										if not character:FindFirstChild(v134.Tool) and not autoquest.oldtool then
											name = nil
											tool_2 = v134.Tool

											if table.find(context.gameApi():Cache().Collectors, tool_2) then
												for _, child in ipairs(workspace.Shops:GetChildren()) do
													for _, child2 in ipairs(child.Items:GetChildren()) do
														if child2.Name == v134.Tool then
															name = child.Name
															break
														end
													end
												end

												if
													not (
														not name
														or not (
															name == "BasicShop"
															or not (
																(name ~= "ProShop" or not (context.state().bees >= 10))
																and (name ~= "Mountaintop" or not (context.state().bees >= 25))
																and (name ~= "BlueHQ" or not context.state().bluehq)
																and (name ~= "RedHQ" or not context.state().redhq)
															)
														)
													)
												then
													context.questData():Status("Auto Quest: Equipping", v134.Tool)
													ok = nil

													for i = 1, 4 do
														ok = ok or pcall(context.goTo, context.locations[name], name)
													end

													if not ok then
														task.wait(1)
														error("return", 0)
													end

													task.wait(0.25)
													context.gameApi():Event(
														"ItemPackageEvent",
														"Equip",
														{ Type = v134.Tool, Category = "Collector" }
													)
													context.gameApi():CacheUpdate()

													if not autoquest.oldtool then
														autoquest.oldtool = context.gameApi():Cache("EquippedCollector")
														context.saveConfig()
													end
												end
											end
										end
									end
								else
									if not v134.Progress then
										v135, v136 =
											string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
										v137 = v135
										v138 = v136
									else
										v137 = v134.Progress[2]
										v138 = v134.Progress[3]
									end

									if not (not v137 or not v138) then
										v139 = tonumber(v137)
										v140 = tonumber(v138) - v139

										if not context.questData().players then
											context.questData().players = {}
										end

										for _, otherPlayer in game.Players:GetPlayers() do
											if otherPlayer ~= context.localPlayer then
												if context.questData().players[otherPlayer.Name] then
													time = context.questData().players[otherPlayer.Name].time
													if not (os.clock() - time > 3) then
														continue
													end
												end

												v141 = workspace:FindFirstChild(otherPlayer.Name)

												if v141 then
													context.questData().players[otherPlayer.Name] =
														{ time = os.clock(), pos = v141.HumanoidRootPart.Position }
												end
											end
										end

										for k, player in pairs(context.questData().players) do
											v142 = workspace:FindFirstChild(k)

											if
												not (
													not v142
													or not ((v142.HumanoidRootPart.Position - player.pos).magnitude > 5)
												)
											then
												v143 = context.getFieldAt(v142.HumanoidRootPart.Position)

												if not (not v143 or not context.availableFields[v143.Name]) then
													context
														.questData()
														:Status(
															"Auto Quest: Sharing jelly beans with",
															k,
															"in",
															v143.Name
														)
													now, v144, v145 = os.clock()

													while not v144 and v140 > 0 and os.clock() - now < 300 do
														heartbeat = context.RunService.Heartbeat

														if heartbeat:Wait() then
															context.setField(v143.Name)
															context.goToField()
															ok18 = not context.cache().Materials["Jelly Beans"]

															if not ok18 then
																jellyBeans = context.cache().Materials["Jelly Beans"]
																ok18 = not not (os.time() - jellyBeans > 30)
															end

															if ok18 then
																position2 = v143.Position
																v146 = v143.Size / 2
																context.walkTo(
																	Vector3.new(
																		position2.X + v146.X,
																		position2.Y,
																		position2.Z + v146.Z
																	),
																	true,
																	8
																)

																if context.cfg().face.method ~= "BodyGyro" then
																	if
																		context.UserInputService.MouseIcon
																		~= "rbxasset://textures/MouseLockedCursor.png"
																	then
																		context.input.prepareInput()
																		context.input.pressKey(Enum.KeyCode.LeftShift)
																	end

																	currentCamera = workspace.CurrentCamera
																	currentCamera.CFrame = CFrame.lookAt(
																		currentCamera.CFrame.Position,
																		Vector3.new(
																			position2.X,
																			currentCamera.CFrame.Position.Y - 30,
																			position2.Z
																		)
																	)
																	task.wait(0.2)

																	if
																		context.UserInputService.MouseIcon
																		== "rbxasset://textures/MouseLockedCursor.png"
																	then
																		context.input.prepareInput()
																		context.input.pressKey(Enum.KeyCode.LeftShift)
																	end
																else
																	context.state().stopface = true
																	context.state().questgyro = true
																	v147 = context.getRootPart()
																	gyro = context.state().gyro

																	if not gyro then
																		gyro = Instance.new("BodyGyro")
																		context.state().gyro = gyro
																		gyro.D = 0
																		gyro.P = 5000
																		gyro.Parent = v147
																	end

																	gyro.MaxTorque = Vector3.new(0, math.huge, 0)
																	gyro.CFrame = CFrame.new(v147.Position, position2)
																	task.wait(0.5)
																	gyro:Destroy()
																	context.state().gyro = nil
																	context.state().stopface = nil
																	context.state().questgyro = nil
																end

																v145 = true
																context.logger().log("Jelly beans left to share:", v140)
																context.inventory():Use("Jelly Beans", 1)
																context.cache().Materials["Jelly Beans"] = os.time()
																context.saveConfig(true)
																task.wait(6)

																if context.inventory():Has({ ["Jelly Beans"] = 1 }) then
																	if context.cfg().combat.avoidmobs then
																		context.getAggroMobs()
																	end

																	if context.cfg().face.shiftlock then
																		context.input:handleShiftLock(true)
																	end

																	context.reportStatus(3)
																	context.farmStep(options)
																	continue
																end
															else
																if v145 then
																	jellyBeans2 =
																		context.cache().Materials["Jelly Beans"]

																	if os.time() - jellyBeans2 > 15 then
																		v148 = context.gameApi():Cache()

																		for _, activeQuest in ipairs(v148.Quests.Active) do
																			v149 = context.secureCall()(
																				context.gameApi().Quests.Get,
																				nil,
																				activeQuest.Name
																			)

																			if
																				not (
																					not v149
																					or not (
																						not v149.Hidden
																						and v149.Name == v134.Title
																					)
																				)
																			then
																				v150 = context.secureCall()(
																					context.gameApi().Quests.Progress,
																					nil,
																					v149.Name,
																					v148
																				)

																				if
																					not (
																						not v150
																						or type(v150) ~= "table"
																					)
																				then
																					for k2, taskProgress in pairs(v150) do
																						if
																							not (
																								v149.Tasks[k2].Type
																									~= "Share Jelly Beans"
																								or not taskProgress[2]
																								or not taskProgress[3]
																							)
																						then
																							v151 = taskProgress[3]
																								- taskProgress[2]

																							if v140 ~= v151 then
																								context.logger().log(
																									"Amount shared:",
																									v140 - v151
																								)
																								v140 = v151
																							else
																								context
																									.logger()
																									.log("Amount shared: 0")
																								v144 = true
																							end
																						end
																					end
																				end
																			end
																		end

																		v145 = false
																	end
																end

																if context.cfg().combat.avoidmobs then
																	context.getAggroMobs()
																end

																if context.cfg().face.shiftlock then
																	context.input:handleShiftLock(true)
																end

																context.reportStatus(3)
																context.farmStep(options)
																continue
															end
														end

														break
													end

													error("return", 0)
												end
											end
										end
									end
								end
							else
								local match = context.findMatch(context.availableFields, v134.Description, true)

								if not match then
									context.farmPuffshroom(true)
								else
									context.farmPuffshroom(match)
								end
							end
						else
							local value = context.localPlayer.CoreStats.Honey.Value
							local bees = context.state().bees

							if
								bees >= 30
								and value > 5000000
								and (context.Lighting.ClockTime >= 19 or context.Lighting.ClockTime <= 5)
								and (context.cfg().vars.movement == "Tween" or context.getHumanoid().WalkSpeed < 50)
							then
								context.toyUse():Do("Night Memory Match")
							end

							if bees >= 10 and value > 25000 then
								context.toyUse():Do("Memory Match")
							end

							if bees >= 15 and value > 500000 then
								context.toyUse():Do("Mega Memory Match")
							end

							if not (bees ~= 35 or not (value > 25000000)) then
								context.toyUse():Do("Extreme Memory Match")
							end
						end
					elseif
						not (not string.find(v134.Description, "Blue Field Booster") or not context.state().bluehq)
					then
						local v135, v136 = context.secureCall()(
							context.gameApi().ToysText,
							context.localPlayer,
							workspace.Toys["Blue Field Booster"]
						)

						if not (not v135 or v136 == "Red") then
							context.toyUse():Do("Blue Field Booster")
						end
					elseif
						not (
							not string.find(v134.Description, "Red Field Booster")
							or not (not not (context.state().bees >= 15) and context.state().redhq)
						)
					then
						local v135, v136 = context.secureCall()(
							context.gameApi().ToysText,
							context.localPlayer,
							workspace.Toys["Red Field Booster"]
						)

						if not (not v135 or v136 == "Red") then
							context.toyUse():Do("Red Field Booster")
						end
					elseif
						not (not string.find(v134.Description, "Field Booster") or not (context.state().bees >= 25))
					then
						local v135, v136 = context.secureCall()(
							context.gameApi().ToysText,
							context.localPlayer,
							workspace.Toys["Field Booster"]
						)

						if not (not v135 or v136 == "Red") then
							context.toyUse():Do("Field Booster")
						end
					elseif not string.find(v134.Description, "Blue Portal") or not context.state().bluehq then
						if
							not (
								not string.find(v134.Description, "Red Portal")
								or not (not not (context.state().bees >= 15) and context.state().redhq)
							)
						then
							local v135, v136 = context.secureCall()(
								context.gameApi().ToysText,
								context.localPlayer,
								workspace.Toys["Red Portal"]
							)

							if not (not v135 or v136 == "Red") then
								context.toyUse():Do("Red Portal")
								error("return", 0)
							end
						end
					else
						local v135, v136 = context.secureCall()(
							context.gameApi().ToysText,
							context.localPlayer,
							workspace.Toys["Blue Portal"]
						)

						if not (not v135 or v136 == "Red") then
							context.toyUse():Do("Blue Portal")
							error("return", 0)
						end
					end
				end

				if not tool_ and autoquest.oldtool then
					if not context.localPlayer.Character:FindFirstChild(autoquest.oldtool) then
						local name = nil
						local oldtool = autoquest.oldtool
						local playerData = context.gameApi():Cache()

						if table.find(playerData.Collectors, oldtool) then
							for _, child in ipairs(workspace.Shops:GetChildren()) do
								for _, child2 in ipairs(child.Items:GetChildren()) do
									if child2.Name == autoquest.oldtool then
										name = child.Name
										break
									end
								end
							end

							local gummyLair = name == "GummyBearShop"
								and context.state().bees >= 15
								and playerData.Badges
								and playerData.Badges.Goo
								and playerData.Badges.Goo >= 2

							if
								not (
									not name
									or not (
										name == "BasicShop"
										or not (
											(name ~= "ProShop" or not (context.state().bees >= 10))
											and (name ~= "Mountaintop" or not (context.state().bees >= 25))
											and (name ~= "Petal Shop" or not (context.state().bees >= 35))
											and (name ~= "BlueHQ" or not context.state().bluehq)
											and (name ~= "RedHQ" or not context.state().redhq)
											and (name ~= "GummyBearShop" or not gummyLair)
										)
									)
								)
							then
								context.questData():Status("Auto Quest: Equipping", autoquest.oldtool, "(Last Tool)")
								local ok = nil

								for i = 1, 4 do
									ok = ok
										or pcall(function()
											if name ~= "GummyBearShop" then
												context.goTo(context.locations[name], name)
											else
												context.handlers()["Glue Dispenser"](context.locations.GummyBearShop)
											end
										end)
								end

								if not ok then
									task.wait(1)
									error("return", 0)
								end

								task.wait(0.25)
								context.gameApi():Event(
									"ItemPackageEvent",
									"Equip",
									{ Type = autoquest.oldtool, Category = "Collector" }
								)
								context.gameApi():CacheUpdate()
								autoquest.oldtool = false
								context.saveConfig()

								if name == "GummyBearShop" then
									task.wait(0.5)
									context.getHumanoid().Health = 0
									context.localPlayer.CharacterAdded:Wait()
									task.wait(1)
								end
							end
						end
					end
				end
			end

			table.sort(data, function(v134, v135)
				if context.questData().Current then
					if
						not (
							v134.Title ~= context.questData().Current.Title
							or v134.Description ~= context.questData().Current.Description
						)
					then
						return true
					end

					if
						not (
							v135.Title ~= context.questData().Current.Title
							or v135.Description ~= context.questData().Current.Description
						)
					then
						return false
					end
				end

				local v136 = 0
				local v137 = 0

				if v134.Type == "Duped" then
					v136 += 10
				elseif v134.Type2 ~= "Field" then
					if v134.Type2 == "Color" then
						v136 += 1
					end
				else
					v136 += 2
				end

				if v135.Type == "Duped" then
					v137 += 10
				elseif v135.Type2 ~= "Field" then
					if v135.Type2 == "Color" then
						v137 += 1
					end
				else
					v137 += 2
				end

				if v134.Type == "Goo" then
					v136 += 5
				end

				if v135.Type == "Goo" then
					v137 += 5
				end

				if v134.Theme == "Xmas" then
					v136 += 3
				end

				if v135.Theme == "Xmas" then
					v137 += 3
				end

				if v137 < v136 then
					return true
				end

				if v136 ~= v137 then
					return false
				end
				local v138 = string.gsub(v134.Description, ",", "")
				local v139 = string.gsub(v135.Description, ",", "")
				return (tonumber(string.match(v138, "%d+")) or string.len(v138))
					< (tonumber(string.match(v139, "%d+")) or string.len(v139))
			end)

			for _, v134 in ipairs(data) do
				if not (v134.Type == "Farm" or v134.Type == "Goo") then
					if
						v134.Type ~= "Duped"
						or not (
							(v134.Field ~= "Mountain Top Field" or not context.tracked().mondo)
							and (
								v134.Field ~= "Coconut Field"
								or context.mobCooldown(context.monsterSpawners().CoconutCrab)
							)
						)
					then
						if v134.Type ~= "Blooms" then
							continue
						end

						if v134.Field then
							context
								.questData()
								:Status("Auto Quest: Collecting petals in", v134.Field, "(" .. v134.Title .. ")")
							options.petals = true
							context.questData().Current = v134
							context.setField(v134.Field)
							return
						end

						if not v134.Color then
							continue
						end
						local fieldName = nil
						local ipairs_ = ipairs
						local v136 = context.questData().petalfields[string.gsub(v134.Color, " Bloom", "")] or {}

						for _, v137 in ipairs_(v136) do
							if
								not (
									not context.availableFields[v137]
									or not (
										(
											v137 ~= "Stump Field"
											or context.mobCooldown(context.monsterSpawners().StumpSnail)
										)
										and (v137 ~= "Coconut Field" or context.mobCooldown(
											context.monsterSpawners().CoconutCrab
										))
										and (v137 ~= "Mountain Top Field" or not context.tracked().mondo)
									)
								)
							then
								fieldName = v137
								break
							end
						end

						if not fieldName then
							continue
						end
						local v137 = "(" .. v134.Title .. ")"
						context
							.questData()
							:Status("Auto Quest: Collecting", string.lower(v134.Color) .. " petals in", fieldName, v137)
						options.petals = true
						context.questData().Current = v134
						context.setField(fieldName)
						return
					end

					context
						.questData()
						:Status("Auto Quest: Collecting duped tokens in " .. v134.Field .. " (" .. v134.Title .. ")")
					options.dupedtokensquest = true
					context.setField(v134.Field)
					return
				end

				if
					not (
						not v134.Field
						or not (
							(v134.Field ~= "Mountain Top Field" or not context.tracked().mondo)
							and (
								v134.Field ~= "Coconut Field"
								or context.mobCooldown(context.monsterSpawners().CoconutCrab)
							)
						)
					)
				then
					context.questData():Status(
						"Auto Quest: Collecting",
						v134.Type == "Goo" and "goo" or "pollen",
						"in",
						v134.Field,
						"(" .. v134.Title .. ")"
					)

					if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
						options.gooquest = true
					end

					context.questData().Current = v134
					context.setField(v134.Field)
					return
				end

				if v134.Color == "Blue" then
					if
						not (
							autoquest.bestbluefield ~= "Stump Field"
							or context.mobCooldown(context.monsterSpawners().StumpSnail)
						)
					then
						if not context.availableFields["Pine Tree Forest"] then
							context.controls.bestbluefield.Set("Bamboo Field")
						else
							context.controls.bestbluefield.Set("Pine Tree Forest")
						end
					end

					context.questData():Status(
						"Auto Quest: Collecting",
						v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen",
						"in",
						autoquest.bestbluefield,
						"(" .. v134.Title .. ")"
					)

					if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
						options.gooquest = true
					end

					context.questData().Current = v134
					context.setField(autoquest.bestbluefield)
					return
				end

				if v134.Color == "Red" then
					context.questData():Status(
						"Auto Quest: Collecting",
						v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen",
						"in",
						autoquest.bestredfield,
						"(" .. v134.Title .. ")"
					)

					if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
						options.gooquest = true
					end

					context.questData().Current = v134
					context.setField(autoquest.bestredfield)
					return
				end

				if v134.Color ~= "White" then
					if not v134.Field and not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
						options.gooquest = true
					end

					continue
				end

				if
					not (
						autoquest.bestwhitefield ~= "Coconut Field"
						or context.mobCooldown(context.monsterSpawners().CoconutCrab)
					)
				then
					autoquest.bestwhitefield = "Spider Field"
				end

				context.questData():Status(
					"Auto Quest: Collecting",
					v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen",
					"in",
					autoquest.bestwhitefield,
					"(" .. v134.Title .. ")"
				)

				if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
					options.gooquest = true
				end

				context.questData().Current = v134
				context.setField(autoquest.bestwhitefield)
				return
			end
		end
	end
	return runAutoQuest
end
