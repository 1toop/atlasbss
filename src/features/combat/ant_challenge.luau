return function(context)
	return function()
		local antChallenge = workspace.Toys["Ant Challenge"]
		if antChallenge.Busy.Value then
			return
		end

		if not context.inventory():Has({ ["Ant Pass"] = 1 }) then
			if not (not context.cfg().ant.antpass or not (context.state().bees >= 20)) then
				while true do
					local heartbeat

					if not context.toyUse().time["Ant Pass Dispenser"] then
						if
							not (
								not context.inventory():Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true)
								or not context.toyUse():Do("Ant Pass Dispenser")
							)
						then
							heartbeat = context.RunService.Heartbeat

							if heartbeat:Wait() then
								context.inventory().time["Ant Pass"] = nil
								context.inventory().time.Ticket = nil
								continue
							end
						end

						break
					end

					local antPassDispenser = context.toyUse().time["Ant Pass Dispenser"]

					if os.clock() - antPassDispenser > 300 then
						if
							not (
								not context.inventory():Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true)
								or not context.toyUse():Do("Ant Pass Dispenser")
							)
						then
							heartbeat = context.RunService.Heartbeat

							if heartbeat:Wait() then
								context.inventory().time["Ant Pass"] = nil
								context.inventory().time.Ticket = nil
								continue
							end
						end
					elseif not context.getTimer("Ant Pass Dispenser") then
						if
							not (
								not context.inventory():Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true)
								or not context.toyUse():Do("Ant Pass Dispenser")
							)
						then
							heartbeat = context.RunService.Heartbeat

							if heartbeat:Wait() then
								context.inventory().time["Ant Pass"] = nil
								context.inventory().time.Ticket = nil
								continue
							end
						end

						break
					else
						local now = os.time()

						if context.getTimer("Ant Pass Dispenser") < now then
							if
								not (
									not context.inventory():Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true)
									or not context.toyUse():Do("Ant Pass Dispenser")
								)
							then
								heartbeat = context.RunService.Heartbeat

								if heartbeat:Wait() then
									context.inventory().time["Ant Pass"] = nil
									context.inventory().time.Ticket = nil
									continue
								end
							end

							break
						end
					end

					break
				end
			end
		else
			context.reportStatus(3, "Ant Field")
			context.logger().log("Doing Ant Challenge")

			if
				not (
					not context.cfg().combat.demonmask
					or not context.cfg().combat.dmwhitelist
					or not context.cfg().combat.dmwhitelist["Ant Challenge"]
				)
			then
				if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
					context.equipAccessory("Demon Mask")
				end
			end

			context.goTo(antChallenge.Platform.Position, "Ant Challenge")
			task.wait(2)
			if antChallenge.Busy.Value then
				return
			end
			context.secureCall()(context.gameApi().Toys, context.localPlayer, antChallenge)
			local now = os.clock()

			while not context.buffs().AntChallenge and os.clock() - now < 4 do
				context.RunService.Heartbeat:Wait()
			end

			if not context.buffs().AntChallenge then
				context.logger().warn("Failed to activate Ant Challenge")
				context.inventory().time["Ant Pass"] = os.clock()
				return
			end

			local now2 = os.clock()
			local field = context.getFieldAt(context.getRootPart().Position)

			while (not field or field.Name ~= "Ant Field") and os.clock() - now2 < 2 do
				field = context.getFieldAt(context.getRootPart().Position)
				context.RunService.Heartbeat:Wait()
			end

			if not field or field.Name ~= "Ant Field" then
				context.logger().warn("Failed to activate Ant Challenge")
				context.inventory().time["Ant Pass"] = os.clock()
				return
			end

			context.setField("Ant Field")
			context.inventory().time["Ant Pass"] = os.clock()

			if not (not context.cfg().autofarm.autosprinkler or context.farmState.field == "Ant Field") then
				if context.farmState:Place({ context.position() }) then
					context.farmState.field = "Ant Field"
				end
			end

			local mowerLane = nil
			local now3 = os.clock()

			context.threads:Add("Lawnmower", function()
				local wallLeft = antChallenge.Walls.WallLeft
				local wallRight = antChallenge.Walls.WallRight

				while antChallenge.Busy.Value do
					if
						wallLeft.Door1.BrickColor.Name == "Really red"
						or wallRight.Door1.BrickColor.Name == "Really red"
					then
						mowerLane = "front"
					elseif
						wallLeft.Door2.BrickColor.Name == "Really red"
						or wallRight.Door2.BrickColor.Name == "Really red"
					then
						mowerLane = "middle"
					end

					context.RunService.Heartbeat:Wait()
				end
			end)

			context.connections:Add(
				"LawnmowerRemove",
				antChallenge.Obstacles.ChildRemoved:Connect(function()
					mowerLane = nil
				end)
			)

			while not (not antChallenge.Busy.Value or not (os.clock() - now3 < 300)) do
				if not context.RunService.Heartbeat:Wait() then
					break
				end
				local antChallenge2 = context.cfg().combat.stingers
					and context.cfg().combat.wlstingers
					and context.cfg().combat.wlstingers["Ant Challenge"]
				local antChallenge3 = context.cfg().combat.starsaw
					and context.cfg().combat.wlstarsaw
					and context.cfg().combat.wlstarsaw["Ant Challenge"]

				if not (not antChallenge2 and not antChallenge3) then
					context.useItems({ Skip = true, Stingers = antChallenge2, Starsaw = antChallenge3 })
				end

				local avoidMap = {}

				for k in pairs(context.tracked().mobs) do
					if not string.find(k.Name, "Ant") then
						if string.find(k.Name, "Giant Ant") then
							local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

							if HumanoidRootPart then
								avoidMap[HumanoidRootPart.Position] = 25
							end
						end
					else
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						if HumanoidRootPart then
							avoidMap[HumanoidRootPart.Position] = 15
						end
					end
				end

				for k in pairs(context.tracked().antfire) do
					avoidMap[k.Position] = 8
				end

				for i = 20, 160, 20 do
					avoidMap[Vector3.new(i, 39, 612)] = 20
				end

				if mowerLane ~= "front" then
					if mowerLane == "middle" then
						for i = 20, 160, 20 do
							avoidMap[Vector3.new(i, 39, 593)] = 20
						end
					end
				else
					for i = 20, 160, 20 do
						avoidMap[Vector3.new(i, 39, 574)] = 20
					end
				end

				local farmOptions = { loot = true, avoid = avoidMap }

				if
					not context.collectTarget(farmOptions)
					and (not context.nextMoveTime() or context.nextMoveTime() < os.clock())
				then
					local target = context.randomFieldPosition(farmOptions, true)

					if not target then
						context.setNextMoveTime(os.clock() + 0.2)
					else
						local distance = context.distanceTo(target, true)

						if distance > 5 then
							local travelTime = distance / context.getHumanoid().WalkSpeed
							context.setNextMoveTime(os.clock() + (travelTime > 1 and 1 or travelTime))
							context.getHumanoid():MoveTo(target)
						else
							context.setNextMoveTime(os.clock() + 0.2)
						end
					end
				end
			end

			context.threads:Cancel("Lawnmower")
			context.connections:Cancel("LawnmowerRemove")
			context.inventory().time["Ant Pass"] = os.clock()
		end
	end
end
