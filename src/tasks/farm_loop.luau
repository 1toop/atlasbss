return function(context)
	local function runFarmTasks()
		if context.cfg().beesmas.roboparty then
			context.doRoboParty()
		end

		if context.cfg().autofarm.farmmeteorshowers then
			local object, v136 = context.findMeteor(true)
			local now = os.clock()

			while not (not object or not (os.clock() - now < 180)) do
				if not context.RunService.Heartbeat:Wait() then
					break
				end
				context.logger().log("Meteor Shower: Found in", v136.Name)
				local now2 = os.clock()
				context.reportStatus(1, v136.Name)
				context.setField(v136.Name)
				context.goToField()

				while os.clock() - now2 < 10 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					if context.cfg().combat.avoidmobs then
						context.getAggroMobs()
					end

					if object then
						now2 = os.clock()

						if context.distanceTo(object.Position, true) > 5 then
							context.collectObject()(object, "meteors", 5, true)
						end
					end

					for i = 1, 2 do
						context.farmStep({ loot = true })
					end

					object = context.findMeteor()
				end

				object, v136 = context.findMeteor(true)
			end
		end

		if
			not (
				not context.cfg().toys.enabled
				or not context.cfg().boosters.enabled2
				or not context.cfg().boosters.allowed
			)
		then
			context.pickBoostedField(nil, true)
		end

		if context.cfg().puffshrooms.enabled then
			context.farmPuffshroom()
		end

		local autofarm = context.cfg().autofarm
		local toys = context.cfg().toys

		if
			(not autofarm.autopopstar or not context.buffs()["Pop Star Aura"] and not context.buffs()["Tidal Surge"])
			and (not autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"])
			and (not autofarm.autogummystar or not context.buffs()["Gummy Star Aura"])
		then
			if
				not (
					not autofarm.farmfireflies
					or not (context.Lighting.ClockTime >= 19 or not not (context.Lighting.ClockTime <= 5))
				)
			then
				context.farmFireflies()
			end

			if context.cfg().sprouts.enabled then
				context.farmSprouts()
			end

			local interrupt = toys.interrupt or context.state().conversions >= toys.conversions
			local intwhitelist = toys.intwhitelist

			if not interrupt and not intwhitelist then
				if toys.enabled then
					if toys.prog then
						context.remoteData():Handle()
					end

					if toys.wealthclock then
						context.toyUse():Do("Wealth Clock")
					end
				end
			else
				if not (not interrupt and not intwhitelist.Combat) then
					context.runMobTasks()
				end

				if not (not toys.enabled or not toys.prog) then
					context.remoteData():Handle()
				end

				if not (not context.cfg().planters.enabled or not interrupt and not intwhitelist.Planters) then
					context.planterRewards()
				end

				if not (not toys.enabled or not interrupt and not intwhitelist.Toys) then
					context.useDispensers()
				end

				if interrupt then
					context.state().conversions = 0
				end
			end
		end

		if
			not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
			or not context.shouldConvert(true)
		then
			context.reportStatus(1)

			if not (not context.cfg().combat.snail or not (context.state().bees >= 15)) then
				context.killStumpSnail()
			end

			if
				not (
					not context.cfg().convert.autoHoneyMask and not context.cfg().combat.demonmask
					or not (context.cfg().vars.movement == "Tween" or context.cfg().convert.defaultMask ~= "Demon Mask")
				)
			then
				if not context.localPlayer.Character:FindFirstChild(context.cfg().convert.defaultMask) then
					context.equipAccessory(context.cfg().convert.defaultMask)
				end
			end

			context.setField(autofarm.field1)
			local options = { blooms = autofarm.farmblooms, farmpriorities = true }

			if not context.cfg().misc.follow or context.cfg().misc.follow == "None" then
				if context.cfg().misc.farmmultiplefields then
					local v136 = nil

					if not context.state().field1start then
						context.state().field1start = os.clock()
					end

					local field1start = context.state().field1start

					if os.clock() - field1start < autofarm.fieldinterval * 60 then
						context.setField(autofarm.field1)
						v136 = true
					end

					if not v136 and autofarm.field2 ~= "None" then
						if not context.state().field2start then
							context.state().field2start = os.clock()
						end

						local field2start = context.state().field2start

						if os.clock() - field2start < autofarm.fieldinterval * 60 then
							context.setField(autofarm.field2)
							v136 = true
						end
					end

					if not v136 and autofarm.field3 ~= "None" then
						if not context.state().field3start then
							context.state().field3start = os.clock()
						end

						local field3start = context.state().field3start

						if not (os.clock() - field3start < autofarm.fieldinterval * 60) then
							context.state().field1start = os.clock()
							context.state().field2start = nil
							context.state().field3start = nil
							context.setField(autofarm.field1)
						else
							context.setField(autofarm.field3)
						end
					end
				end

				if autofarm.farmbadges then
					local badge = context.state().badge

					if badge then
						local time = badge.time

						if os.clock() - time > 3 then
							local v136 = context.secureCall()(
								context.gameApi().Badges.GetSetData,
								badge.name,
								context.gameApi():Cache()
							)

							if not v136 or not (v136.PercentProgress < 1) then
								badge = nil
							elseif (v136.LastTier or 0) ~= badge.Tier then
								badge = nil
							else
								badge.time = os.clock()
							end
						end
					end

					if not badge then
						local v136 = nil
						local v137 = context.gameApi():Cache()

						for k in pairs(context.availableFields) do
							if not autofarm.badgebl or not autofarm.badgebl[k] then
								local v138 =
									string.gsub(string.gsub(string.gsub(k, " Field", ""), " Patch", ""), " Forest", "")
								local v139 = context.secureCall()(context.gameApi().Badges.GetSetData, v138, v137)

								if not (not v139 or not (v139.PercentProgress < 1)) then
									local v140, lastTier

									if v136 then
										if autofarm.badgep == "Highest Level" then
											if v136.Tier < (v139.LastTier or 0) then
												v140 = {}
												lastTier = v139.LastTier or 0
												v140.Tier = lastTier
												v140.Current = v139.CurrentAmount
												v140.Goal = v139.GoalAmount
												v140.field = k
												v140.name = v138
												v136 = v140
												continue
											end
										end

										if autofarm.badgep == "Lowest Level" then
											if (v139.LastTier or 0) < v136.Tier then
												v140 = {}
												lastTier = v139.LastTier or 0
												v140.Tier = lastTier
												v140.Current = v139.CurrentAmount
												v140.Goal = v139.GoalAmount
												v140.field = k
												v140.name = v138
												v136 = v140
												continue
											end
										end

										if
											autofarm.badgep ~= "Lowest Pollen Needed"
											or not (v139.GoalAmount - v139.CurrentAmount < v136.Goal - v136.Current)
										then
											continue
										end
									end

									v140 = {}
									lastTier = v139.LastTier or 0
									v140.Tier = lastTier
									v140.Current = v139.CurrentAmount
									v140.Goal = v139.GoalAmount
									v140.field = k
									v140.name = v138
									v136 = v140
								end
							end
						end

						if not v136 then
							context.controls["Farm Badges"].Set(false)
							context.ui().Notify("Farm Badges", "No badges found")
						else
							context.logger().log("Farming badge in", v136.field)
							context.setField(v136.field)
							v136.time = os.clock()
							context.state().badge = v136
						end
					else
						context.setField(badge.field)
					end
				end

				if autofarm.badgesclaim then
					local ok = not context.toyUse().time.Badges

					if not ok then
						local badges = context.toyUse().time.Badges
						ok = not not (os.clock() - badges > 10)
					end

					if ok then
						context.toyUse().time.Badges = os.clock()
						local v136 = context.gameApi():Cache()
						local v137 = context.secureCall()(context.gameApi().Badges.GetSets)

						if v137 then
							for k in pairs(v137) do
								local v138 = context.secureCall()(context.gameApi().Badges.GetSetData, k, v136)

								if not (not v138 or not v138.NextTier or v138.PercentProgress ~= 1) then
									context.logger().log("Claiming", v138.TierName)
									context.gameApi():Event("BadgeEvent", "Collect", k)
									task.wait(0.5)
								end
							end
						end
					end
				end

				if
					not (
						not context.cfg().planters.enabled
						or context.cfg().planters.method ~= "Nectar"
						or not context.cfg().planters.nectar.farmfield
					)
				then
					local v136, v137, v138

					for _, v139 in v136, v137, v138 do
						context.setField(v139.field)
						break
					end
				end

				if
					not (
						not context.cfg().planters.enabled
						or context.cfg().planters.method ~= "Manual"
						or not context.cfg().planters.manual.farmfield
					)
				then
					local planter = context.findPlanter(context.cfg().planters.manual.planter1.planter)

					if planter then
						context.setField(planter.field)
					end
				end

				if context.cfg().autoquest.enabled then
					context.runAutoQuest(options)
				end

				if
					not (
						not context.cfg().beesmas.gummybeacon
						or not context.tracked().gummybeacon
						or not (
							not context.cfg().beesmas.gummybeacon3
							or not context.cfg().beesmas.gummybeacon3[context.tracked().gummybeacon]
						)
					)
				then
					context.setField(context.tracked().gummybeacon)
				end

				if not options.gooquest then
					if autofarm.autoguidingstar then
						local exitTo = nil
						local guidingKey = nil
						local v136, v137

						for k, v138 in pairs(context.tracked().guiding) do
							v136 = v138 ~= true
							v137 = not v136 and context.getFieldAt(k.Position)

							if
								(not v136 or not context.availableFields[k])
									and not (not v136 and not (not v137 or not context.availableFields[v137.Name]))
								or (not v136 or k == "Coconut Field")
									and not (not v136 and v137.Name ~= "Coconut Field" or context.mobCooldown(
										context.monsterSpawners().CoconutCrab
									))
							then
								context.tracked().guiding[k] = nil
							elseif not autofarm.guidingfieldblacklist then
								exitTo = 1
								guidingKey = k
								break
							elseif not autofarm.guidingfieldblacklist[v136 and k or v137.Name] then
								exitTo = 1
								guidingKey = k
								break
							else
								context.tracked().guiding[k] = nil
							end
						end

						if exitTo == 1 then
							context.setField(v136 and guidingKey or v137.Name)
						end
					end

					if
						not (
							(
								not toys.enabled
								or not context.cfg().boosters.enabled2
								or not context.cfg().boosters.allowed
							) and not toys.farmwinds
						)
					then
						context.pickBoostedField()
					end
				end
			else
				local v136 = workspace:FindFirstChild(context.cfg().misc.follow)

				if v136 then
					local field = context.getFieldAt(v136.HumanoidRootPart.Position)

					if
						not (
							not field
							or not (
								field ~= context.state().followfield
								and not (
									not context.availableFields[field.Name]
									or not (
										not context.cfg().misc.followfieldblacklist
										or not context.cfg().misc.followfieldblacklist[field.Name]
									)
								)
							)
						)
					then
						context.state().followfield = field
					end
				end

				if context.state().followfield then
					context.setField(context.state().followfield.Name)
				end

				if context.cfg().autoquest.enabled then
					context.runAutoQuest(options)
				end
			end

			if not (not autofarm.farmcombococonuts or not autofarm.combofield) then
				for k in pairs(context.tracked().combococonuts) do
					if
						(
							k.Name == true and k.Points
							or tonumber(string.match(k.GuiAttach.Gui.TextLabel.Text, "%d+"))
							or 0
						) > 0
					then
						context.state().combococonut = os.clock()
						break
					end
				end

				local ok2 = not context.state().combococonut

				if not ok2 then
					local combococonut = context.state().combococonut
					ok2 = not (os.clock() - combococonut > 5)
				end

				if ok2 then
					if context.state().combococonut then
						if not context.state().combofield then
							local v136 = nil

							for k in pairs(context.availableFields) do
								if k ~= context.currentFieldName() then
									local distance = context.distanceTo(workspace.FlowerZones[k].Position, true)

									if not v136 or distance < v136.d then
										v136 = { d = distance, v = k }
									end
								end
							end

							if v136 then
								context.state().combofield = v136.v
							end
						end

						if context.state().combofield then
							options.loot = true
							options.combo = true
							context.setField(context.state().combofield)
						end
					end
				else
					context.state().combofield = nil
				end
			end

			if context.currentFieldName() == "Stump Field" then
				context.killStumpSnail(true)
			end

			context.reportStatus(1, context.currentFieldName())
			context.goToField()

			if context.currentFieldName() ~= "Mountain Top Field" or not context.tracked().mondo then
				if context.cfg().combat.avoidmobs then
					context.getAggroMobs()
				end

				if context.cfg().combat.killAphid then
					for k in pairs(context.tracked().aphids) do
						local now = os.clock()
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
							HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							context.RunService.Heartbeat:Wait()
						end

						if not (not HumanoidRootPart or not k.Parent) then
							local field = context.getFieldAt(HumanoidRootPart.Position)
							local now2 = os.clock()

							if field == context.currentField() then
								while not (not k.Parent or not (os.clock() - now2 < 30)) do
									if not context.RunService.Heartbeat:Wait() then
										break
									end

									if context.getFieldAt(context.getRootPart().Position) ~= field then
										error("return", 0)
									end

									context.farmStep({ avoid = { [HumanoidRootPart.Position] = 20 }, loot = true })
								end

								context.farmFor({
									ignoreprio = true,
									loot2 = true,
									loot = true,
									origin = HumanoidRootPart.Position,
									range = 25,
								}, 9)
							end
						end
					end
				end

				if not (not autofarm.autosprinkler or context.farmState.field == context.currentFieldName()) then
					context.farmState:Handle()
				end

				if not (not context.cfg().toys.materials and not options.gooquest) then
					context.useItems({ Gumdrops = options.gooquest })
				end

				if context.cfg().face.shiftlock then
					context.input:handleShiftLock(true)
				end

				if
					not autofarm.patternenabled
					or not (not autofarm.patternblacklist or not autofarm.patternblacklist[context.currentFieldName()])
				then
					if not autofarm.farmposenabled then
						context.farmStep(options, true)
					else
						local farmposition = autofarm.farmposition
						local x = context.vector().X
						local z = context.vector().Z
						local v136 = x > z
						local origin = farmposition == "Left" and v136

						if origin then
							local z2 = context.position().Z
							origin = Vector3.new(context.position().X - x / 2, context.getRootPart().Position.Y, z2)
						end

						if not origin then
							origin = farmposition == "Left" and not v136

							if origin then
								local v137 = context.position().Z - z / 2
								origin = Vector3.new(context.position().X, context.getRootPart().Position.Y, v137)
							end
						end

						if not origin then
							origin = farmposition == "Right" and v136

							if origin then
								local z2 = context.position().Z
								origin = Vector3.new(context.position().X + x / 2, context.getRootPart().Position.Y, z2)
							end
						end

						if not origin then
							origin = farmposition == "Right" and not v136

							if origin then
								local v137 = context.position().Z + z / 2
								origin = Vector3.new(context.position().X, context.getRootPart().Position.Y, v137)
							end
						end

						if not origin then
							local z2 = context.position().Z
							origin = Vector3.new(context.position().X, context.getRootPart().Position.Y, z2)
						end

						options.origin = origin
						options.range = 40
						context.farmStep(options, true)
					end
				else
					context.walkPattern()
				end
			else
				local v136 = { [context.tracked().mondo.HumanoidRootPart.Position] = 40 }

				for k, v137 in pairs(context.tracked().avoid) do
					v136[k] = v137
				end

				context.farmStep({ avoid = v136, skipoverlap = true })
			end
		elseif context.shouldConvert() then
			context.convertHoney()
		end
	end
	return runFarmTasks
end
