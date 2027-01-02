return function(context)
	local function fightFieldMobs(v132, v133)
		local spawner = context.monsterSpawners()[v132]
		local v135 = context.monsterSpawners()[v133]
		if not spawner or context.mobCooldown(spawner) then
			return
		end
		local cactusField = spawner.Name == "WerewolfCave" and workspace.FlowerZones["Cactus Field"]
			or context.getFieldAt(spawner.Position)

		if not cactusField or not context.availableFields()[cactusField.Name] then
			context
				.logger()
				.log("No field found for", cactusField and cactusField.Name or spawner.Name, "or field not unlocked")
			context.monsterSpawners()[spawner.Name] = nil

			if v135 then
				context.monsterSpawners()[v135.Name] = nil
			end

			return
		end

		local v136 = {}
		local v137 = 0
		local v138 = 0
		local v139 = string.find(spawner.Name, "ForestMantis") ~= nil
		local now, v140, v141 = os.clock()
		local v142 = {}

		for _, v143 in ipairs({ spawner, v135 }) do
			table.insert(v142, v143.MonsterType)
			v138 += 1

			context.threads:Add(v143.Name, function()
				while context.tracked() do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					if not v143.timer.Visible then
						for k in pairs(context.tracked().mobs) do
							if string.find(k.Name, v143.MonsterType) then
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if HumanoidRootPart then
									if not v141 and context.getFieldAt(HumanoidRootPart.Position) == cactusField then
										v141 = true
									end

									v136[k] = HumanoidRootPart.Position
								end
							end
						end
					else
						v137 += 1
						break
					end
				end
			end)
		end

		context.reportStatus(3)
		context.setField(cactusField.Name)
		context.logger().log("Killing", table.concat(v142, ", "))

		while context.getFieldAt(context.getRootPart().Position) ~= context.currentField() and os.clock() - now < 30 do
			if not context.RunService.Heartbeat:Wait() then
				break
			end
			local ok, result = pcall(context.goToField)

			if not ok and result ~= "return" then
				task.wait()
				context.logger().warn(result)
			end
		end

		local now2 = os.clock()

		while not v141 and os.clock() - now2 < 2 do
			context.RunService.Heartbeat:Wait()
		end

		if not v141 then
			context.setTimer(spawner.Name, os.time() + 300)
			return
		end
		local exitTo = nil

		while true do
			if v137 ~= v138 and os.clock() - now2 < 30 then
				if not context.RunService.Heartbeat:Wait() then
					exitTo = 1
					break
				elseif context.getFieldAt(context.getRootPart().Position) == cactusField then
					if v139 then
						if not v140 or v140 == "left" then
							context.walkTo(cactusField.Position - Vector3.new(0, 0, 15), true, 8)
							v140 = "right"
						else
							context.walkTo(cactusField.Position + Vector3.new(0, 0, 15), true, 8)
							v140 = "left"
						end
					end

					task.wait(0.5)
					context.disableJumpRequests()
					task.wait(1)
					continue
				end

				break
			else
				exitTo = 1
				break
			end
		end

		if exitTo ~= 1 then
			return
		end

		for _, v143 in pairs({ spawner, v135 }) do
			context.threads:Cancel(v143.Name .. "pos")
			context.threads:Cancel(v143.Name .. "timer")
		end

		for _, v143 in pairs(v136) do
			local stats = context.discord.stats
			stats["Total Bug Kills"] = stats["Total Bug Kills"] + 1
			context.farmFor({ ignoreprio = true, loot2 = true, loot = true, origin = v143, range = 25 }, 9)
		end

		return true
	end

	return fightFieldMobs
end
