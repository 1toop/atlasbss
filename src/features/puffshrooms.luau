return function(context)
	local function findPuffshroom(v118, v119, v120)
		if
			not v118
			and not (
				not context.cfg().puffshrooms.maintain
				or not context.buffs().PuffBlessing
				or context.buffs().PuffBlessing.Text.Text ~= "x100"
				or not (context.buffs().PuffBlessing.Percent.Size.Y.Scale > 0.3)
			)
		then
			return
		end
		local bestPuffshroom = nil

		for k in pairs(context.tracked().puffshrooms) do
			local PuffballTop = k:FindFirstChild("Puffball Top")
			if not PuffballTop or not PuffballTop:FindFirstChild("Attachment") then
				continue
			end

			if not PuffballTop.Attachment:FindFirstChild("Gui") then
				continue
			end

			if not PuffballTop.Attachment.Gui:FindFirstChild("NameRow") then
				continue
			end
			local remainingSeconds = 0

			for _, child in pairs(PuffballTop.Attachment.Gui:GetChildren()) do
				if not (child.Name ~= "BarRow" or not child:FindFirstChild("Bar")) then
					local NumberLabel = child.Bar:FindFirstChild("NumberLabel")

					if NumberLabel then
						local text = NumberLabel.Text
						local v123, colonCount = string.gsub(text, ":", "")

						if colonCount > 0 or string.find(text, "s") then
							local minutesPart = nil
							local secondsPart

							if colonCount ~= 1 then
								secondsPart = string.match(text, "%d+")
							else
								minutesPart, secondsPart = string.match(text, "(%d+):(%d+)")
							end

							if minutesPart then
								remainingSeconds += tonumber(minutesPart) * 60
							end

							if secondsPart then
								remainingSeconds += tonumber(secondsPart)
							end

							break
						end
					end
				end
			end

			if not (context.cfg().puffshrooms.mintime < remainingSeconds) then
				context.tracked().puffshrooms[k] = nil
				continue
			end
			local text = PuffballTop.Attachment.Gui.NameRow.TextLabel.Text
			local puffRarity = string.match(text, "(%a*)%s+Puffshroom") or "Common"
			local puffLevel = tonumber(string.match(text, "Lvl (%d+)")) or 1

			if
				puffLevel <= context.cfg().puffshrooms.max
				and context.cfg().puffshrooms.min <= puffLevel
				and k:FindFirstChild("Puffball Stem")
			then
				local field = context.getFieldAt(k["Puffball Stem"].Position)
				if
					not field
					or not context.availableFields[field.Name]
					or not (
						(
							not context.cfg().puffshrooms.blacklistedfields
							or not context.cfg().puffshrooms.blacklistedfields[field.Name]
						) and (field.Name ~= "Mountain Top Field" or not context.tracked().mondo)
					)
				then
					continue
				end

				if
					not (
						not v120
						and (
							context.cfg().puffshrooms.rarity == "Common"
							or not (
								(context.cfg().puffshrooms.rarity ~= "Rare" or puffRarity == "Common")
								and (
									context.cfg().puffshrooms.rarity ~= "Epic"
									or puffRarity == "Common"
									or puffRarity == "Rare"
								)
							)
						)
					)
				then
					if
						not v120
						or not (
							v119 ~= k
							and not (
								(v120 ~= "Common" or puffRarity == "Common")
								and (v120 ~= "Rare" or puffRarity == "Common" or puffRarity == "Rare")
								and (v120 ~= "Epic" or puffRarity == "Common" or puffRarity == "Rare" or puffRarity == "Epic")
								and (
									v120 ~= "Legendary"
									or puffRarity == "Common"
									or puffRarity == "Rare"
									or puffRarity == "Epic"
									or puffRarity == "Legendary"
								)
							)
						)
					then
						continue
					end
					return true
				end

				local distance = context.distanceTo(PuffballTop.Position)

				if not bestPuffshroom then
					bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
				elseif not (puffRarity ~= "Rare" or bestPuffshroom.rarity ~= "Common") then
					bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
				elseif
					not (
						puffRarity ~= "Epic"
						or not (bestPuffshroom.rarity == "Common" or bestPuffshroom.rarity == "Rare")
					)
				then
					bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
				elseif
					not (
						puffRarity ~= "Legendary"
						or not (
							bestPuffshroom.rarity == "Common"
							or bestPuffshroom.rarity == "Rare"
							or bestPuffshroom.rarity == "Epic"
						)
					)
				then
					bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
				elseif
					puffRarity ~= "Mythic"
					or not (
						bestPuffshroom.rarity == "Common"
						or bestPuffshroom.rarity == "Rare"
						or bestPuffshroom.rarity == "Epic"
						or bestPuffshroom.rarity == "Legendary"
					)
				then
					if puffRarity == bestPuffshroom.rarity then
						local priorityfields = v118 == field.Name
							or context.cfg().puffshrooms.priorityfields
								and context.cfg().puffshrooms.priorityfields[field.Name]

						if
							not (
								(
									not priorityfields
									or not (
										not bestPuffshroom.priofield
										or not context.cfg().puffshrooms.highlvlpriority and distance < bestPuffshroom.d
										or not (
											not context.cfg().puffshrooms.highlvlpriority
											or not (bestPuffshroom.lvl < puffLevel)
												and (puffLevel ~= bestPuffshroom.lvl or not (distance < bestPuffshroom.d))
										)
									)
								)
								and not (
									not priorityfields
									and not bestPuffshroom.priofield
									and (
										not context.cfg().puffshrooms.highlvlpriority
											and distance < bestPuffshroom.d
										or not (
											not context.cfg().puffshrooms.highlvlpriority
											or not (bestPuffshroom.lvl < puffLevel)
												and (puffLevel ~= bestPuffshroom.lvl or not (distance < bestPuffshroom.d))
										)
									)
								)
							)
						then
							bestPuffshroom = {
								d = distance,
								rarity = puffRarity,
								lvl = puffLevel,
								v = k,
								priofield = priorityfields,
							}
						end
					end
				else
					bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
				end
			end
		end

		if not bestPuffshroom then
			return
		end
		return bestPuffshroom.v, bestPuffshroom.rarity, bestPuffshroom.lvl
	end

	local farmPuffshroom

	farmPuffshroom = function(v119)
		local puffshroom, puffRarity, puffLevel = findPuffshroom(v119)
		if not puffshroom then
			return
		end
		local position2 = puffshroom["Puffball Stem"].Position
		local field = context.getFieldAt(position2)

		if not field or not context.availableFields[field.Name] then
			context.tracked().puffshrooms[puffshroom] = nil
		else
			if not (field.Name ~= "Coconut Field" or context.mobCooldown(context.monsterSpawners().CoconutCrab)) then
				context.logger().log("Puffshroom: Cannot farm in Coconut Field: Coconut Crab is alive")
				context.tracked().puffshrooms[puffshroom] = nil
				error("return", 0)
			end

			if
				not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
				or not context.shouldConvert(true)
			then
				context.logger().log(puffRarity, "Puffshroom (lvl:", puffLevel .. "): Found in", field.Name)
				context.setField(field.Name)

				if
					not (
						not context.cfg().convert.autoHoneyMask and not context.cfg().combat.demonmask
						or not (
							context.cfg().vars.movement == "Tween"
							or context.cfg().convert.defaultMask ~= "Demon Mask"
						)
					)
				then
					if not context.localPlayer.Character:FindFirstChild(context.cfg().convert.defaultMask) then
						context.equipAccessory(context.cfg().convert.defaultMask)
					end
				end

				if context.getFieldAt(context.getRootPart().Position) ~= field then
					context.goTo(position2, field.Name)
				end

				context.walkTo(position2, true, 10)

				local function placePuffshroomSprinkler()
					if context.cfg().autofarm.autosprinkler and context.farmState.puffshroom ~= puffshroom then
						if not context.farmState:Place({ position2 }) then
							error("return", 0)
						end

						context.farmState.puffshroom = puffshroom
					end
				end

				placePuffshroomSprinkler()

				local farmOptions = { loot = true, origin = position2, range = 25 }
				local now = os.clock()
				local exitTo = nil

				while true do
					if not puffshroom.Parent or not (os.clock() - now < 300) then
						exitTo = 1
						break
					else
						if not context.RunService.Heartbeat:Wait() then
							exitTo = 1
							break
						elseif
							not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
							or not context.shouldConvert(true)
						then
							if not findPuffshroom(v119, puffshroom, puffRarity) then
								if
									not (
										not context.cfg().convert.autoHoneyMask
											and not context.cfg().combat.demonmask
										or not (
											context.cfg().vars.movement == "Tween"
											or context.cfg().convert.defaultMask ~= "Demon Mask"
										)
									)
								then
									if
										not context.localPlayer.Character:FindFirstChild(
											context.cfg().convert.defaultMask
										)
									then
										context.equipAccessory(context.cfg().convert.defaultMask)
									end
								end

								if context.getFieldAt(context.getRootPart().Position) ~= field then
									context.farmState.puffshroom = nil
									context.goTo(position2, field.Name)
								end

								placePuffshroomSprinkler()

								if context.cfg().combat.avoidmobs then
									context.getAggroMobs()
								end

								if context.cfg().face.shiftlock then
									context.input:handleShiftLock(true)
								end

								context.reportStatus(3)
								context.farmStep(farmOptions)
								continue
							end
						else
							if context.shouldConvert() then
								context.convertHoney()
							end

							continue
						end

						break
					end
				end

				if exitTo ~= 1 then
					farmPuffshroom(v119)
					return
				end

				if os.clock() - now >= 300 then
					context.tracked().puffshrooms[puffshroom] = nil
				else
					context.farmFor(
						farmOptions,
						puffRarity ~= "Common" and puffRarity ~= "Rare" and 14 or 8,
						puffRarity ~= "Common" and puffRarity ~= "Rare" and 6 or 2
					)
				end
			elseif context.shouldConvert() then
				context.convertHoney()
			end
		end

		error("return", 0)
	end

	return findPuffshroom, farmPuffshroom
end
