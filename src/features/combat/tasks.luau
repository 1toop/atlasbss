return function(context)
	local runCombatTasks
	runCombatTasks = function()
		local combat = context.cfg().combat
		local bees = context.state().bees

		if context.cfg().stickbug.destroytotems then
			context.destroyTotems()
		end

		if not (not combat.killkingbeetle or not (not combat.babylove or context.buffs().BabyLove)) then
			local ok5 = not context.toyUse().time.kingbeetle

			if not ok5 then
				local kingbeetle = context.toyUse().time.kingbeetle
				ok5 = not not (os.clock() - kingbeetle > 600)
			end

			if not (not ok5 or context.mobCooldown(context.monsterSpawners()["King Beetle Cave"])) then
				if
					not (
						not context.cfg().combat.demonmask
						or not context.cfg().combat.dmwhitelist
						or not context.cfg().combat.dmwhitelist["King Beetle"]
					)
				then
					if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
						context.equipAccessory("Demon Mask")
					end
				end

				context.logger().log("Killing King Beetle")
				context.goTo(Vector3.new(182, 9, 150), "King Beetle")
				local now, v131 = os.clock()

				while not v131 and os.clock() - now < 2 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					for k in pairs(context.tracked().kingbeetle) do
						local Target = k:FindFirstChild("Target")
						if not (not Target or not Target.Value or Target.Value.Name ~= context.localPlayer.Name) then
							v131 = k
							break
						end
					end
				end

				if not v131 then
					context.toyUse().time.kingbeetle = os.clock()
					runCombatTasks()
					return
				end

				local vector2 = Vector3.new(132, 5, 160)
				local vector3 = Vector3.new(232, 5, 160)
				local vector4 = Vector3.new(132, 5, 220)
				local vector5 = Vector3.new(232, 5, 220)
				local vector6 = Vector3.new(122, 5, 180)
				local vector7 = Vector3.new(242, 5, 180)
				local vector8 = Vector3.new(182, 5, 240)
				local vector9 = Vector3.new(182, 5, 150)
				local v132 = "down"
				local now2 = os.clock()
				context.reportStatus(3)

				while not (not v131.Parent or context.getHumanoid().Health == 0 or not (os.clock() - now2 < 300)) do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					local ok, result = pcall(function()
						if v132 == "down" then
							v132 = "right"
							context.walkTo(vector2, true, 8)
							context.walkTo(vector6, true, 8)
							task.wait(1)
						elseif v132 == "right" then
							v132 = "up"
							context.walkTo(vector4, true, 8)
							context.walkTo(vector8, true, 8)
							task.wait(1)
						elseif v132 ~= "up" then
							if v132 == "left" then
								v132 = "down"
								context.walkTo(vector3, true, 8)
								context.walkTo(vector9, true, 8)
								task.wait(1)
							end
						else
							v132 = "left"
							context.walkTo(vector5, true, 8)
							context.walkTo(vector7, true, 8)
							task.wait(1)
						end
					end)

					if not ok and result ~= "return" then
						task.wait()
						context.logger().warn(result)
					end
				end

				if context.getHumanoid().Health == 0 or os.clock() - now2 >= 300 then
					context.toyUse().time.kingbeetle = os.clock()
					runCombatTasks()
					return
				end

				local options = {
					ignorefield = true,
					ignoreflower = true,
					origin = Vector3.new(178, 5, 188),
					ignoreprio = true,
					loot2 = true,
					loot = true,
					range = 50,
				}

				local now3 = os.clock()
				local stats = context.discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

				while os.clock() - now3 < 5 do
					if context.RunService.Heartbeat:Wait() then
						context.farmStep(options)
						continue
					end
					break
				end
			end
		end

		if
			not (
				not combat.killtunnelbear
				or not (not not (bees >= 15) and (not combat.babylove or context.buffs().BabyLove))
			)
		then
			local ok3 = not context.toyUse().time.tunnelbear

			if not ok3 then
				local tunnelbear = context.toyUse().time.tunnelbear
				ok3 = not not (os.clock() - tunnelbear > 600)
			end

			if not (not ok3 or context.mobCooldown(context.monsterSpawners().TunnelBear)) then
				if
					not (
						not context.cfg().combat.demonmask
						or not context.cfg().combat.dmwhitelist
						or not context.cfg().combat.dmwhitelist["Tunnel Bear"]
					)
				then
					if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
						context.equipAccessory("Demon Mask")
					end
				end

				if context.cfg().vars.movement == "Walk" then
					local platform = context.state().platform

					if not platform then
						local Part = Instance.new("Part")
						context.state().platform = Part
						Part.Anchored = true
						Part.CanCollide = true
						Part.Transparency = 1
						Part.Position = Vector3.new(284.25, 75, -61)
						Part.Orientation = Vector3.new(135, 0, 0)
						Part.Size = Vector3.new(10, 1, 30)
						Part.Parent = workspace
					else
						platform.Position = Vector3.new(284.25, 75, -61)
						platform.Orientation = Vector3.new(135, 0, 0)
						platform.Size = Vector3.new(10, 1, 30)
					end
				end

				context.reportStatus(3)
				context.logger().log("Killing Tunnel Bear")
				local vector2 = Vector3.new(403, 7, -37)
				context.goTo(vector2, "Tunnel Bear")
				local now = os.clock()
				local v131 = nil
				local v132 = nil
				local v133 = nil

				while not v131 and os.clock() - now < 2 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					for k in pairs(context.tracked().tunnelbear) do
						local Target = k:FindFirstChild("Target")
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						if
							not (
								not HumanoidRootPart
								or not Target
								or not Target.Value
								or Target.Value.Name ~= context.localPlayer.Name
							)
						then
							v131 = k
							v132 = HumanoidRootPart
							break
						end
					end
				end

				if not v131 then
					if context.cfg().vars.movement == "Walk" then
						context.getHumanoid().Health = 0
						context.localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end

					context.toyUse().time.tunnelbear = os.clock()
					runCombatTasks()
					return
				end

				while not (not v131.Parent or context.getHumanoid().Health == 0 or not (os.clock() - now < 150)) do
					if context.RunService.Heartbeat:Wait() then
						local ok, result = pcall(function()
							if not v133 or v133 == 8 then
								context.walkTo(vector2, true, 8)
								v133 = 0
							elseif v133 == 1 then
								context.walkTo(vector2 + Vector3.new(50, 0, 0), true, 8)
							elseif v133 == 2 then
								context.walkTo(vector2 + Vector3.new(100, 0, 0), true, 8)
							elseif v133 == 3 then
								context.walkTo(vector2 + Vector3.new(150, 0, 0), true, 8)
							elseif v133 == 4 then
								context.walkTo(vector2 + Vector3.new(150, 0, -22), true, 8)
								context.walkTo(vector2 + Vector3.new(100, 0, -22), true, 8)
							elseif v133 == 5 then
								context.walkTo(vector2 + Vector3.new(50, 0, -22), true, 8)
							elseif v133 ~= 6 then
								if v133 == 7 then
									context.walkTo(vector2, true, 8)
									context.walkTo(vector2 + Vector3.new(50, 0, 0), true, 8)
									v133 = 1
								end
							else
								context.walkTo(vector2 + Vector3.new(0, 0, -22), true, 8)
							end
						end)

						if not ok and result ~= "return" then
							task.wait()
							context.logger().warn(result)
						end

						while
							v131.Parent
							and context.getHumanoid().Health > 0
							and os.clock() - now < 150
							and context.distanceTo(v132.Position, true) > 25
						do
							context.RunService.Heartbeat:Wait()
						end

						v133 += 1
						if v131.Parent then
							continue
						end
					end

					break
				end

				if not (context.cfg().vars.movement ~= "Walk" or not (os.clock() - now >= 150)) then
					context.getHumanoid().Health = 0
					context.localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end

				if context.getHumanoid().Health == 0 or os.clock() - now >= 150 then
					context.toyUse().time.tunnelbear = os.clock()
					runCombatTasks()
					return
				end

				local options = {
					origin = Vector3.new(550, 5, -50),
					ignoreprio = true,
					loot2 = true,
					loot = true,
					range = 200,
					ignorefield = true,
					ignoreflower = true,
					checkheight = true,
				}

				local now2 = os.clock()
				local stats = context.discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

				while os.clock() - now2 < 10 do
					if context.RunService.Heartbeat:Wait() then
						context.farmStep(options)
						continue
					end
					break
				end

				if context.cfg().vars.movement == "Walk" then
					context.getHumanoid().Health = 0
					context.localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end
			end
		end

		if not (not combat.killcrab or bees ~= 35) then
			local ok = not context.toyUse().time.crab

			if not ok then
				local crab = context.toyUse().time.crab
				ok = not not (os.clock() - crab > 600)
			end

			if not (not ok or context.mobCooldown(context.monsterSpawners().CoconutCrab)) then
				if
					not (
						not context.cfg().combat.demonmask
						or not context.cfg().combat.dmwhitelist
						or not context.cfg().combat.dmwhitelist["Coconut Crab"]
					)
				then
					if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
						context.equipAccessory("Demon Mask")
					end
				end

				context.logger().log("Killing Coconut Crab")
				context.setField("Coconut Field")

				if context.cfg().combat.crabmethod ~= "Tween" then
					context.goToField()
					local now, v131, v132 = os.clock()
					context.state().coconuts = 0

					while not v131 and os.clock() - now < 6 do
						if not context.RunService.Heartbeat:Wait() then
							break
						end

						for k in pairs(context.tracked().cococrab) do
							local Target = k:FindFirstChild("Target")
							local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

							if
								not (
									not HumanoidRootPart
									or not Target
									or not Target.Value
									or Target.Value.Name ~= context.localPlayer.Name
								)
							then
								v132 = HumanoidRootPart
								v131 = k
								break
							end
						end
					end

					if not v131 then
						context.toyUse().time.crab = os.clock()
						runCombatTasks()
						return
					end

					local v133 = nil
					local target2 = nil
					context.reportStatus(3)

					while not (not v131.Parent or context.getHumanoid().Health == 0) do
						if not context.RunService.Heartbeat:Wait() then
							break
						end

						local ok2, result = pcall(function()
							context.goToField()
							local coconutCrab = context.cfg().combat.stingers
								and context.cfg().combat.wlstingers
								and context.cfg().combat.wlstingers["Coconut Crab"]
							local coconutCrab2 = context.cfg().combat.starsaw
								and context.cfg().combat.wlstarsaw
								and context.cfg().combat.wlstarsaw["Coconut Crab"]

							if not (not coconutCrab and not coconutCrab2 and not context.cfg().combat.craboil) then
								context.useItems({
									Skip = true,
									Stingers = coconutCrab,
									Starsaw = coconutCrab2,
									Oil = context.cfg().combat.craboil,
								})
							end

							local v135 = { [v132.Position] = 50 }

							for k, crabcoconut in pairs(context.tracked().crabcoconuts) do
								v135[k] = crabcoconut
							end

							for i = 1, 5 do
								v135[v132.Position + Vector3.new(30 * i, 0, 0)] = 30
								v135[v132.Position + Vector3.new(30 * -i, 0, 0)] = 30
							end

							if context.state().coconuts == 0 or context.state().coconuts >= 8 then
								context.state().coconuts = 0

								for i = 1, 4 do
									v135[v132.Position + Vector3.new(0, 0, 40 * i)] = 40
									v135[v132.Position + Vector3.new(0, 0, 40 * -i)] = 40
								end
							end

							local constraints = { nowait = true, avoid = v135, skipoverlap = true }

							if
								not (
									not context.collectTarget(constraints)
									and (not target2 or not (context.distanceTo(target2, true) < 4))
								)
							then
								v133 = nil
							end

							if
								(not v133 or os.clock() - context.nextMoveTime() > 2)
								and not context.collectTarget(constraints)
							then
								local target = context.randomFieldPosition(constraints, nil, true)

								if not target then
									context.setNextMoveTime(os.clock() + 2.1)
								elseif context.distanceTo(target, true) > 5 then
									target2 = target
									v133 = true
									context.setNextMoveTime(os.clock())
									context.getHumanoid():MoveTo(target)
								else
									context.setNextMoveTime(os.clock() + 1.9)
								end
							end
						end)

						if not ok2 and result ~= "return" then
							task.wait()
							context.logger().warn(result)
						end
					end

					if context.getHumanoid().Health == 0 then
						context.toyUse().time.crab = os.clock()
						runCombatTasks()
						return
					end
				else
					local vector2 = Vector3.new(-258, 106, 483)
					local platform = context.state().platform

					if not platform then
						platform = Instance.new("Part")
						context.state().platform = platform
						platform.Anchored = true
						platform.CanCollide = true
						platform.Transparency = 1
						platform.Size = context.vector() + Vector3.new(10, 1, 10)
						platform.Position = vector2
						platform.Parent = workspace
					else
						platform.Orientation = Vector3.new(0, 0, 0)
						platform.Size = context.vector() + Vector3.new(10, 1, 10)
						platform.Position = vector2
					end

					if context.distanceTo(vector2) > 50 then
						context.goTo(Vector3.new(-450, 123, 483), "Crab Wait")
						task.wait(8)
					end

					context.goTo(vector2 + Vector3.new(0, 10, 0), "Crab Platform")
					local now, v131 = os.clock()

					while not v131 and os.clock() - now < 6 do
						if not context.RunService.Heartbeat:Wait() then
							break
						end

						for k in pairs(context.tracked().cococrab) do
							local Target = k:FindFirstChild("Target")
							if
								not (not Target or not Target.Value or Target.Value.Name ~= context.localPlayer.Name)
							then
								v131 = k
								break
							end
						end
					end

					if not v131 then
						context.toyUse().time.crab = os.clock()
						runCombatTasks()
						return
					end

					context.reportStatus(3)

					while not (not v131.Parent or context.getHumanoid().Health == 0) do
						if not context.RunService.Heartbeat:Wait() then
							break
						end

						local ok2, result = pcall(function()
							local y = vector2.Y

							if math.abs(context.getRootPart().Position.Y - y) > 10 then
								context.goTo(vector2 + Vector3.new(0, 5, 0), "Crab Platform")
							end

							local coconutCrab = context.cfg().combat.stingers
								and context.cfg().combat.wlstingers
								and context.cfg().combat.wlstingers["Coconut Crab"]
							local coconutCrab2 = context.cfg().combat.starsaw
								and context.cfg().combat.wlstarsaw
								and context.cfg().combat.wlstarsaw["Coconut Crab"]

							if not (not coconutCrab and not coconutCrab2 and not context.cfg().combat.craboil) then
								context.useItems({
									Skip = true,
									Stingers = coconutCrab,
									Starsaw = coconutCrab2,
									Oil = context.cfg().combat.craboil,
								})
							end

							context.farmStep({
								origin = vector2,
								loot = true,
								range = 30,
								ignorefield = true,
								ignoreflower = true,
								checkheight = true,
							})
						end)

						if not ok2 and result ~= "return" then
							task.wait()
							context.logger().warn(result)
						end
					end

					platform:Destroy()
					local ok2 = nil

					for i = 1, 4 do
						ok2 = ok2 or pcall(context.goToField)
					end

					if not ok2 then
						context.toyUse().time.crab = os.clock()
						runCombatTasks()
						return
					end
				end

				local now = os.clock()
				local stats = context.discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

				while os.clock() - now < 40 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end
					context.goToField()
					context.farmStep({ loot = true })
				end
			end
		end

		if not (not combat.killcommando and not combat.commandohelp or context.cfg().vars.movement ~= "Tween") then
			context.killCommando()
		end

		if not (not context.cfg().beesmas.snowbear or not (bees >= 5)) then
			local v131 = nil
			local v132 = nil

			for k in pairs(context.tracked().snowbear) do
				local Target = k:FindFirstChild("Target")

				if not (not Target or not Target.Value or Target.Value.Name ~= context.localPlayer.Name) then
					local now = os.clock()
					local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

					while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
						HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
						context.RunService.Heartbeat:Wait()
					end

					if not (not HumanoidRootPart or not k.Parent) then
						v131 = k
						v132 = HumanoidRootPart
						break
					end
				end
			end

			if not v131 then
				if context.toyUse():Do("Snowbear", true) then
					if
						not (
							not context.cfg().combat.demonmask
							or not context.cfg().combat.dmwhitelist
							or not context.cfg().combat.dmwhitelist.Snowbear
						)
					then
						if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
							context.equipAccessory("Demon Mask")
						end
					end

					if context.toyUse():Do("Snowbear") then
						local now = os.clock()
						local exitTo = nil

						while true do
							if not (os.clock() - now < 4) then
								exitTo = 1
								break
							else
								if not context.RunService.Heartbeat:Wait() then
									exitTo = 1
									break
								else
									local exitTo2 = nil

									for k in pairs(context.tracked().snowbear) do
										local Target = k:FindFirstChild("Target")
										if
											not (
												not Target
												or not Target.Value
												or Target.Value.Name ~= context.localPlayer.Name
											)
										then
											exitTo2 = 1
											break
										end
									end

									if exitTo2 ~= 1 then
										continue
									end
								end

								break
							end
						end

						if exitTo ~= 1 then
							runCombatTasks()
							return
						end
					end
				end
			else
				if
					not (
						not context.cfg().combat.demonmask
						or not context.cfg().combat.dmwhitelist
						or not context.cfg().combat.dmwhitelist.Snowbear
					)
				then
					if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
						context.equipAccessory("Demon Mask")
					end
				end

				context.reportStatus(3)
				context.logger().log("Killing Snowbear")
				local stats = context.discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
				context.setField("Spider Field")
				local now = os.clock()

				while not (not v131.Parent or not (os.clock() - now < 60)) do
					if not context.RunService.Heartbeat:Wait() then
						break
					end
					context.goToField()
					local snowbear = context.cfg().combat.stingers
						and context.cfg().combat.wlstingers
						and context.cfg().combat.wlstingers.Snowbear
					local snowbear2 = context.cfg().combat.starsaw
						and context.cfg().combat.wlstarsaw
						and context.cfg().combat.wlstarsaw.Snowbear

					if not (not snowbear and not snowbear2) then
						context.useItems({ Skip = true, Stingers = snowbear, Starsaw = snowbear2 })
					end

					context.farmStep({ loot = true, avoid = { [v132.Position] = v132.Size.X + 20 } })
				end

				local options = { ignoreprio = true, loot = true }
				local now2 = os.clock()

				while os.clock() - now2 < 8 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end
					context.goToField()
					context.farmStep(options)
				end
			end
		end

		if not (not context.cfg().ant.enabled or not (bees >= 20)) then
			context.doAntChallenge()
		end

		if not (not combat.killmondochick or not (bees >= 25)) then
			context.killMondo()
		end

		if combat.killvicious then
			for _, v131 in ipairs({ "vicious", "giftedvicious" }) do
				if v131 == "giftedvicious" or not context.cfg().combat.giftedvicious then
					for k in pairs(context.tracked()[v131]) do
						local v132 = tonumber(string.match(k.Name, "%d+"))
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
						if
							not HumanoidRootPart
							or not v132
							or not (
								not not (context.cfg().combat.viciousmin <= v132)
								and not not (v132 <= context.cfg().combat.viciousmax)
							)
						then
							continue
						end
						local WaitingThorn = workspace.Particles.WTs:FindFirstChild("WaitingThorn")
						local field = context.getFieldAt(HumanoidRootPart.Position)

						if not field or not context.availableFields[field.Name] then
							context.tracked()[v131][k] = nil
							runCombatTasks()
							return
						end

						context.reportStatus(3)
						context.setField(field.Name)
						context.logger().log(
							(v131 == "giftedvicious" and "Gifted " or "") .. "Vicious Bee (lvl",
							v132 .. "): Found in",
							field.Name
						)
						context.goToField()
						task.wait(0.2)

						if not (not WaitingThorn or not WaitingThorn.Parent) then
							context.tracked().avoid[WaitingThorn] = 8
						end

						while k.Parent do
							if not context.RunService.Heartbeat:Wait() then
								break
							end
							context.goToField()

							if not (not WaitingThorn or not WaitingThorn.Parent) then
								context.walkTo(WaitingThorn.Position + Vector3.new(0, 0, 5), true, 6)
							end

							if field.Name ~= "Mountain Top Field" or not context.tracked().mondo then
								context.farmStep({
									avoid = context.tracked().avoid,
									origin = HumanoidRootPart.Position + Vector3.new(0, -15, 0),
									skipoverlap = true,
									range = 30,
								})
							else
								local v134 = { [context.tracked().mondo.HumanoidRootPart.Position] = 40 }

								for k2, v135 in pairs(context.tracked().avoid) do
									v134[k2] = v135
								end

								context.farmStep({
									avoid = v134,
									origin = HumanoidRootPart.Position + Vector3.new(0, -15, 0),
									skipoverlap = true,
									range = 58,
								})
							end
						end

						local stats = context.discord.stats
						stats["Total Vicious Kills"] = stats["Total Vicious Kills"] + 1

						if WaitingThorn then
							context.tracked().avoid[WaitingThorn] = nil
						end
					end
				end
			end
		end

		if combat.killwindy then
			for k in pairs(context.tracked().windy) do
				local field2 = context.getFieldAt(k.Position)
				local v132 = false
				local v133 = 0

				while not field2 and v133 < 25 do
					task.wait(1)
					v133 += 1
					field2 = context.getFieldAt(k.Position)
				end

				if not field2 then
					context.tracked().windy[k] = nil
				elseif
					not (
						not context.availableFields[field2.Name]
						or not (
							(
								field2.Name ~= "Coconut Field"
								or context.mobCooldown(context.monsterSpawners().CoconutCrab)
							) and context.hasWindyBeeOrCloud(field2, k.Position)
						)
					)
				then
					context.reportStatus(3)
					context.logger().log("Windy Bee: Found in", field2.Name)
					context.setField(field2.Name)
					context.goToField()
					local now = os.clock()
					local stats = context.discord.stats
					stats["Total Windy Kills"] = stats["Total Windy Kills"] + 1
					local exitTo3 = nil

					while true do
						if not context.hasWindyBeeOrCloud(nil, k.Position, true) then
							exitTo3 = 1
							break
						else
							if not context.RunService.Heartbeat:Wait() then
								exitTo3 = 1
								break
							elseif os.clock() - now > 6 then
								exitTo3 = 2
								break
							else
								local z = k.Position.Z
								local vector2 = Vector3.new(k.Position.X, context.getRootPart().Position.Y, z)
								local now2 = os.clock()
								local now3 = os.clock()
								context.getHumanoid():MoveTo(vector2)

								while context.RunService.Heartbeat:Wait() do
									local now4 = os.clock()

									if
										now4 - now2 > 3
										or not (
											not (context.distanceTo(vector2, true) < 10)
											and not (context.distanceTo(vector2) > 200)
										)
									then
										context.getHumanoid():MoveTo(context.getRootPart().Position)
										break
									else
										if now4 - now3 > 0.1 then
											context.getHumanoid():MoveTo(vector2)
											now3 = now4
										end

										local z2 = k.Position.Z
										vector2 = Vector3.new(k.Position.X, context.getRootPart().Position.Y, z2)
									end
								end

								if not (context.distanceTo(vector2) > 200) then
									context.disableJumpRequests()
									continue
								end
							end

							break
						end
					end

					if exitTo3 ~= 1 then
						if exitTo3 == 2 then
							context.tracked().windy[k] = nil
							runCombatTasks()
							return
						end

						runCombatTasks()
						return
					end

					if context.hasWindyBeeOrCloud(field2) then
						context.threads:Cancel("windyfield")

						context.threads:Add("windyfield", function()
							while true do
								if not k.Parent then
									return
								else
									if not context.RunService.Heartbeat:Wait() then
										return
									end
									local field = context.getFieldAt(k.Position)
									v133 = 0

									while not field and v133 < 25 do
										if not context.hasWindyBeeOrCloud() then
											field2 = nil
											return
										end
										v132 = true
										context.tokenPriority.sprout["3030569073"] = true
										v133 += 1
										task.wait(1)
										field = context.getFieldAt(k.Position)
									end

									if not field then
										context.tracked().windy[k] = nil
										field2 = nil
										return
									end

									if
										not context.availableFields[field.Name]
										or not (
											field.Name ~= "Coconut Field"
											or context.mobCooldown(context.monsterSpawners().CoconutCrab)
										)
									then
										field2 = nil
										return
									end

									if field.Name ~= field2.Name then
										if not context.hasWindyBeeOrCloud(field) then
											break
										end
										context.logger().log("Windy Bee: Found in", field.Name)
										local stats2 = context.discord.stats
										stats2["Total Windy Kills"] = stats2["Total Windy Kills"] + 1
									end

									task.wait(5)
									field2 = field
									v132 = false
									context.setField(field2.Name)
								end
							end

							field2 = nil
						end)

						while not (not context.cfg().combat.killwindy or not k.Parent or not field2) do
							if not context.RunService.Heartbeat:Wait() then
								break
							end
							context.goToField()

							if not field2 or field2.Name ~= "Mountain Top Field" or not context.tracked().mondo then
								if not v132 then
									context.farmStep({
										loot = true,
										avoid = context.tracked().avoid,
										origin = k.Position + Vector3.new(0, -15, 0),
										range = 50,
									})
								else
									context.farmStep({ loot = true })
								end
							else
								local v134 = { [context.tracked().mondo.HumanoidRootPart.Position] = 40 }

								for k2, v135 in pairs(context.tracked().avoid) do
									v134[k2] = v135
								end

								context.farmStep({
									avoid = v134,
									origin = k.Position + Vector3.new(0, -15, 0),
									skipoverlap = true,
									range = 58,
								})
							end
						end

						context.threads:Cancel("windyfield")
					end
				end
			end
		end
	end
	return runCombatTasks
end
