return function(context)
	local windShrine

	windShrine = function(forcedItem, forcedAmount)
		if not context.getTimer("Wind Shrine") then
			local lastDonation = context.gameApi():Cache({ "SystemTimes", "WindShrine" })
			if not (not lastDonation or not (workspace:GetServerTimeNow() - lastDonation < 3600)) then
				context.setTimer("Wind Shrine", os.time() + (3600 - (workspace:GetServerTimeNow() - lastDonation)))
				return
			end
		end

		local ok = not context.getTimer("Wind Shrine")

		if not ok then
			local now = os.time()
			ok = context.getTimer("Wind Shrine") < now
		end

		if ok then
			local donateItem = forcedItem
			local shrineamount = forcedAmount
			local eggType = nil

			if not donateItem and context.cfg().combat.donatevials then
				shrineamount = context.inventory():Get("Cloud Vial")

				if not (not shrineamount or not (shrineamount >= 3)) then
					donateItem = "Cloud Vial"
				end
			end

			if not donateItem and context.cfg().toys.windshrine then
				shrineamount = context.inventory():Get(context.cfg().toys.shrineitem)

				if shrineamount then
					donateItem = context.cfg().toys.shrineitem
					shrineamount = context.cfg().toys.shrineamount
				end
			end

			if not donateItem then
				return
			end

			if not context.inventory().names then
				local eggTypes = context.secureCall()(context.gameApi().EggTypes)
				context.inventory().names = {}

				for k, eggInfo in pairs(eggTypes) do
					context.inventory().names[k] = eggInfo.DisplayName

					if eggInfo.DisplayName == donateItem then
						eggType = k
					end
				end
			else
				for k, name in pairs(context.inventory().names) do
					if name == donateItem then
						eggType = k
						break
					end
				end
			end

			if not eggType then
				context.logger().warn("Failed to find egg type for", donateItem)
				context.setTimer("Wind Shrine", os.time() + 60)
				return
			end

			local position2 = workspace.NPCs["Wind Shrine"].Platform.Position
			context.reportStatus(3)
			context.logger().log("Donating x" .. shrineamount, donateItem)
			context.goTo(position2 + Vector3.new(0, 10, 0), "Wind Shrine")
			context.setTimer("Wind Shrine", os.time() + 3600)
			context.gameApi():Event("WindShrineDonation", eggType, shrineamount)
			task.wait(0.5)
			context.gameApi():Event("WindShrineTrigger")
			task.wait(0.5)

			context.farmFor({
				ignoreflower = true,
				ignorefield = true,
				ignoreprio = true,
				origin = position2,
				range = 50,
				loot2 = true,
				loot = true,
			}, 20)
		end
	end

	return windShrine
end
