return function(context)
	local function findFirefly(recentlySeen)
		local closestFirefly = nil

		for k in pairs(context.tracked().fireflies) do
			local seenClock = recentlySeen and recentlySeen[k]

			if not seenClock or os.clock() - seenClock > 2 then
				local BodyVelocity = k:FindFirstChild("BodyVelocity")

				if not (not BodyVelocity or BodyVelocity.Velocity ~= Vector3.new(0, 0, 0)) then
					local distance = context.distanceTo(k.Position)

					if not closestFirefly or distance < closestFirefly.d then
						closestFirefly = { d = distance, v = k }
					end
				end
			end
		end

		return closestFirefly and closestFirefly.v
	end

	local farmFireflies = function()
		if
			not (
				not context.cfg().toys.enabled
				or not context.cfg().memorymatch.night
				or not (
					not not (context.state().bees >= 30)
					and not not (context.localPlayer.CoreStats.Honey.Value > 5000000)
				)
			)
		then
			local ok = not context.getTimer("Night Memory Match")

			if not ok then
				local now = os.time()
				ok = context.getTimer("Night Memory Match") < now
			end

			if not (not ok or not (context.cfg().vars.movement == "Tween" or context.getHumanoid().WalkSpeed < 50)) then
				return
			end
		end

		local firefly = findFirefly()

		if firefly then
			local field2 = context.getFieldAt(firefly.Position)

			if not (not field2 or not context.availableFields()[field2.Name]) then
				local now = os.clock()
				local seenFireflies = {}
				context.reportStatus(3)
				context.logger().log("Fireflies: Found in", field2.Name)
				context.setField(field2.Name)

				while
					not (
						not context.cfg().autofarm.farmfireflies
						or not (
							(context.Lighting.ClockTime >= 19 or not not (context.Lighting.ClockTime <= 5))
							and os.clock() - now < 120
						)
					)
				do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					local ok, result = pcall(function()
						if
							not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
							or not context.shouldConvert(true)
						then
							local v126 = nil

							if firefly then
								local field = context.getFieldAt(firefly.Position)

								if not (not field or not context.availableFields()[field.Name]) then
									if field2.Name ~= field.Name then
										context.logger().log("Fireflies: Found in", field.Name)
									end

									field2 = field
									context.setField(field.Name)
									context.goToField()

									if context.cfg().combat.avoidmobs then
										context.getAggroMobs()
									end

									context.walkTo(firefly.Position, true, 5)
									now = os.clock()
									seenFireflies[firefly] = now
									firefly = findFirefly(seenFireflies)
									v126 = true
								end
							end

							if not v126 then
								context.goToField()

								if context.cfg().combat.avoidmobs then
									context.getAggroMobs()
								end

								context.farmStep({ loot = true })
								firefly = findFirefly(seenFireflies)
							end
						elseif context.shouldConvert() then
							context.convertHoney()
						end
					end)

					if not ok and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
						task.wait()
						context.logger().warn(result)
						task.wait(1)
					end
				end
			end
		end
	end

	return farmFireflies
end
