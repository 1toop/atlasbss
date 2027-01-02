return function(context)
	local function findPartyMob(targetField)
		local partyMobTrackers = {
			["Party Cogmower"] = "partycog",
			["Party Cogturret"] = "partycogturret",
			["Party Mechsquito"] = "partymech",
			["Party Mega Mechsquito"] = "partymegamech",
		}

		local closestMob = nil

		for _, mobName in ipairs({
			"Party Cogmower",
			"Party Cogturret",
			"Party Mechsquito",
			"Party Mega Mechsquito",
		}) do
			if not context.cfg().beesmas.partymobsbl2 or not context.cfg().beesmas.partymobsbl2[mobName] then
				for k in pairs(context.tracked()[partyMobTrackers[mobName]]) do
					local Body = k:FindFirstChild("Body")

					if Body then
						local field = context.getFieldAt(Body.Position)

						if
							not (
								not field
								or not (
									not targetField and context.availableFields()[field.Name]
									or field.Name == targetField
								)
							)
						then
							local distance = context.distanceTo(Body.Position)

							if not closestMob or distance < closestMob.d then
								closestMob = { name = mobName, d = distance, v = Body, field = field.Name }
							end
						end
					end
				end

				if not closestMob then
					continue
				end
				return closestMob
			end
		end
	end

	local doRoboParty

	doRoboParty = function()
		local partyMob = findPartyMob()

		if partyMob then
			if
				not (
					not context.cfg().combat.demonmask
					or not context.cfg().combat.dmwhitelist
					or not context.cfg().combat.dmwhitelist["Robo Party"]
				)
			then
				if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
					context.equipAccessory("Demon Mask")
				end
			end

			local now = os.clock()
			local field = partyMob.field
			local name = partyMob.name
			context.logger().log("Robo Party: Killing", partyMob.name, "in", field)
			context.reportStatus(3)
			context.setField(field)

			while os.clock() - now < 4 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if partyMob then
					now = os.clock()
				end

				partyMob = findPartyMob(field)

				if not (not partyMob or partyMob.name == name) then
					context.logger().log("Robo Party: Killing", partyMob.name, "in", field)
					name = partyMob.name
				end

				if field ~= "Mountain Top Field" or not context.tracked().mondo then
					local avoidMap = {}
					context.goToField()

					if not (not context.cfg().autofarm.autosprinkler or context.farmState.field == field) then
						context.farmState:Handle()
					end

					for _, trackerKey in ipairs({ "partymech", "partycog", "partycogturret", "partymegamech" }) do
						for k in pairs(context.tracked()[trackerKey]) do
							local Body = k:FindFirstChild("Body")

							if Body then
								avoidMap[Body.Position] = 20
							end
						end
					end

					local roboParty = context.cfg().combat.stingers
						and context.cfg().combat.wlstingers
						and context.cfg().combat.wlstingers["Robo Party"]
					local roboParty2 = context.cfg().combat.starsaw
						and context.cfg().combat.wlstarsaw
						and context.cfg().combat.wlstarsaw["Robo Party"]

					if not (not roboParty and not roboParty2) then
						context.useItems({ Skip = true, Stingers = roboParty, Starsaw = roboParty2 })
					end

					context.farmStep({
						loot = true,
						avoid = avoidMap,
						origin = partyMob and partyMob.v.Position or nil,
						range = partyMob and 34 or nil,
					})
				else
					context.killMondo(true, true)
				end
			end

			error("return", 0)
		end

		if not (not context.cfg().beesmas.partyspawn or not context.toyUse():Do("Robo Party Cake", true)) then
			if
				not (
					not context.cfg().combat.demonmask
					or not context.cfg().combat.dmwhitelist
					or not context.cfg().combat.dmwhitelist["Robo Party"]
				)
			then
				if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
					context.equipAccessory("Demon Mask")
				end
			end

			if context.toyUse():Do("Robo Party Cake") then
				local now = os.clock()

				while not findPartyMob() and os.clock() - now < 8 do
					context.RunService.Heartbeat:Wait()
				end

				doRoboParty()
			end
		end
	end

	return doRoboParty
end
