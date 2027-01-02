return function(context)
	return function(v139)
		local value = context.localPlayer.CoreStats.Honey.Value
		local bees = context.state().bees

		if context.cfg().dispensers.honey then
			context.toyUse():Do("Honey Dispenser")
		end

		if bees >= 20 and context.cfg().dispensers.antpass then
			context.toyUse():Do("Free Ant Pass Dispenser")
		end

		if bees >= 20 and context.cfg().dispensers.glue then
			context.toyUse():Do("Glue Dispenser")
		end

		if
			not (
				not context.cfg().beesmas.gummybeacon
				or not context.cfg().beesmas.gummybeacon2
				or not context.cfg().vars.cannon and context.cfg().vars.movement ~= "Tween"
			)
		then
			context.toyUse():Do("Gummy Beacon")
		end

		if
			not (
				not context.cfg().dispensers.royaljelly
				or not context.cfg().vars.cannon and context.cfg().vars.movement ~= "Tween"
			)
		then
			context.toyUse():Do("Free Royal Jelly Dispenser")
		end

		if context.cfg().beesmas.gingerbreadhouse then
			context.toyUse():Do("Gingerbread House")
		end

		if context.cfg().toys.wealthclock then
			context.toyUse():Do("Wealth Clock")
		end

		if context.cfg().beesmas.stockings then
			context.toyUse():Do("Stockings")
		end

		if context.cfg().toys.honeystorm then
			context.toyUse():Do("Honeystorm")
		end

		if bees >= 15 and context.cfg().beesmas.snowmachine then
			context.toyUse():Do("Snow Machine")
		end

		if not (not context.cfg().dispensers.blueberry or not context.state().bluehq) then
			context.toyUse():Do("Blueberry Dispenser")
		end

		if bees >= 15 and context.cfg().beesmas.beesmasfeast then
			context.toyUse():Do("Beesmas Feast")
		end

		if bees >= 30 and context.cfg().beesmas.onettlidart then
			context.toyUse():Do("Onett's Lid Art")
		end

		if bees >= 25 and not (not context.cfg().toys.stickerprinter or not context.cfg().toys.printereggs) then
			local ok = not context.getTimer("Sticker Printer")

			if not ok then
				local now = os.time()
				ok = context.getTimer("Sticker Printer") < now
			end

			if ok then
				context.stickerPrinter("Sticker Printer")
			end
		end

		if not (not context.cfg().toys.hiddenstickers or context.cfg().vars.movement ~= "Tween") then
			local closestSticker = nil

			for k in pairs(context.tracked().stickers) do
				if not ((k.Position - Vector3.new(96, 30, 595)).magnitude < 300) then
					if k.ClickDetector.MaxActivationDistance > 0 then
						local distance = context.distanceTo(k.Position)

						if not closestSticker or distance < closestSticker.d then
							closestSticker = { d = distance, v = k }
						end
					end
				else
					context.tracked().stickers[k] = nil
				end
			end

			if closestSticker then
				local stickerPart = closestSticker.v
				context.logger().log("Collecting hidden sticker")
				local reachedSticker = false

				for i = 1, 4 do
					if not reachedSticker then
						pcall(context.goTo(), stickerPart.Position, "Hidden Sticker")
						reachedSticker = context.distanceTo(stickerPart.Position) < 5
					end
				end

				if not reachedSticker then
					context.tracked().stickers[stickerPart] = nil
					error("return", 0)
				end

				local now = os.clock()
				fireclickdetector(stickerPart.ClickDetector, 5)

				while not (not stickerPart.Parent or not (os.clock() - now < 2)) do
					context.RunService.Heartbeat:Wait()
				end

				task.wait(1)
				context.tracked().stickers[stickerPart] = nil
				error("return", 0)
			end
		end

		if
			bees >= 30
			and not (
				not context.cfg().memorymatch.night and v139 ~= "Match"
				or not (
					not not (value > 5000000)
					and (context.Lighting.ClockTime >= 19 or not not (context.Lighting.ClockTime <= 5))
					and (context.cfg().vars.movement == "Tween" or not not (context.getHumanoid().WalkSpeed <= 50))
				)
			)
		then
			context.toyUse():Do("Night Memory Match")
		end

		if bees >= 30 and context.cfg().dispensers.robopass then
			context.toyUse():Do("Free Robo Pass Dispenser")
		end

		if bees >= 10 and not (not context.cfg().memorymatch.basic and v139 ~= "Match" or not (value > 25000)) then
			context.toyUse():Do("Memory Match")
		end

		if bees >= 10 and context.cfg().dispensers.treat then
			context.toyUse():Do("Treat Dispenser")
		end

		if bees >= 15 and context.cfg().beesmas.samovar then
			context.toyUse():Do("Samovar")
		end

		if bees >= 15 and not (not context.cfg().misc.bqbuy and not context.cfg().misc.bqdel2) then
			if
				not (
					not context.cfg().misc.bqbuy
					or not (not context.toyUse().time.BQShop or context.toyUse().time.BQShop < os.clock())
				)
			then
				local buyConfigCount = 0

				if context.cfg().misc.bqbuyconf then
					for k in pairs(context.cfg().misc.bqbuyconf) do
						buyConfigCount += 1
					end
				end

				if buyConfigCount ~= 0 then
					local value2 = context.localPlayer.CoreStats.Honey.Value
					local playerCache = context.gameApi():Cache()

					for k, shopTool in pairs(context.secureCall()(context.gameApi().CyclingShopTools.GetCache)) do
						local buyConfig = context.cfg().misc.bqbuyconf[shopTool.DisplayName]
						local canAfford = true

						if string.match(k, "%d+") == "1" then
							local nextUpdate = shopTool.NextUpdate
							context.toyUse().time.BQShop = os.clock() + nextUpdate - workspace:GetServerTimeNow()
						end

						if
							not (
								not buyConfig
								or not buyConfig[1]
								or not (shopTool.CycleCount < shopTool.CycleLimit)
								or not (buyConfig[2] < shopTool.Packs[1].Quality * 5)
							)
						then
							local dapperslots = context.cfg().misc.dapperslots

							if tonumber(string.match(k, "%d+")) <= dapperslots then
								for _, costEntry in ipairs(shopTool.Cost) do
									if
										not (
											(costEntry.Category ~= "Honey" or not (value2 < costEntry.Amount))
											and (
												costEntry.Category == "Honey"
												or context.secureCall()(
													context.gameApi().ItemPackages.PlayerHas,
													costEntry,
													playerCache
												)
											)
										)
									then
										canAfford = false
										break
									end
								end

								if not (not canAfford or not shopTool.Requirements) then
									for _, requirement in ipairs(shopTool.Requirements) do
										if
											not context.secureCall()(
												context.gameApi().StatReqs,
												playerCache,
												requirement
											)
										then
											canAfford = false
											break
										end
									end
								end

								if canAfford then
									context.logger().log("Buying", shopTool.DisplayName, "from Dapper Bear Shop")
									context.goTo()(Vector3.new(504, 139, -366), "Dapper Bear")
									task.wait(0.25)

									if
										not context.gameApi():Event(
											"ItemPackageEvent",
											"Purchase",
											{ Type = k, Category = "Bundle", Amount = 1 }
										)
									then
										context.logger().warn("Failed to buy", shopTool.DisplayName)
									else
										context.logger().log(
											"Purchased",
											shopTool.DisplayName,
											"with",
											math.round(shopTool.Packs[1].Quality * 5 * 100) / 100,
											"potential"
										)
										playerCache = context.gameApi():CacheUpdate()
									end
								end
							end
						end
					end
				else
					context.controls["Auto Beequips"].Set(false)
					ui.Notify("Auto Beequips", "No beequips selected")
				end
			end

			if context.cfg().misc.bqdel2 then
				local ok2 = not context.toyUse().time.BQDel

				if not ok2 then
					local bqDel = context.toyUse().time.BQDel
					ok2 = not not (os.clock() - bqDel > 60)
				end

				if ok2 then
					local deleteConfigCount = 0

					if context.cfg().misc.bqdelconf then
						for k in pairs(context.cfg().misc.bqdelconf) do
							deleteConfigCount += 1
						end
					end

					if deleteConfigCount ~= 0 then
						context.toyUse().time.BQDel = os.clock()
						local Beequips = context.gameApi():Cache("Beequips")

						for _, storageName in ipairs({ "Storage", "Inbox" }) do
							for _, beequip in ipairs(Beequips[storageName]) do
								local beequipTypeDef = context.secureCall()(beequip.GetTypeDef, beequip)
								local deleteConfig = context.cfg().misc.bqdelconf[beequipTypeDef.DisplayName]
								local potential = beequip.Q * 5

								if not (not deleteConfig or not deleteConfig[1]) then
									if not deleteConfig[3] then
										local minPotential = deleteConfig[2]
										if not (math.floor(potential) < minPotential) then
											continue
										end
									end

									context.logger().log(
										"Discarding",
										beequipTypeDef.DisplayName,
										"with",
										math.round(potential * 10) / 10,
										"potential"
									)
									context.gameApi():Event("BeequipEvent", "Discard", { BeequipIDs = beequip.IDs })
									task.wait(0.25)
								end
							end
						end
					else
						context.controls["Auto BQ Delete"].Set(false)
						ui.Notify("Auto Beequips", "No beequips to delete selected")
					end
				end
			end
		end

		if bees >= 15 and context.cfg().beesmas.wintermm then
			context.toyUse():Do("Winter Memory Match")
		end

		if bees >= 15 and not (not context.cfg().toys.stickerstacker or context.buffs()["Sticker Stacker"]) then
			local ok3 = not context.toyUse().time["Sticker Stacker"]

			if not ok3 then
				local stickerStacker = context.toyUse().time["Sticker Stacker"]
				ok3 = not not (os.clock() - stickerStacker > 60)
			end

			if ok3 then
				context.useToyTimed()("Sticker Stack")
			end
		end

		if context.cfg().toys.discardstickers then
			local ok4 = not context.inventory().time.discardstickers

			if not ok4 then
				local discardstickers = context.inventory().time.discardstickers
				ok4 = not not (os.clock() - discardstickers > 120)
			end

			if ok4 then
				context.discardStickers()
			end
		end

		if bees >= 15 and not (not context.cfg().memorymatch.mega and v139 ~= "Match" or not (value > 500000)) then
			context.toyUse():Do("Mega Memory Match")
		end

		if bees >= 15 and not (not context.cfg().beesmas.candles or not context.state().redhq) then
			context.toyUse():Do("Honeyday Candles")
		end

		if bees >= 15 and not (not context.cfg().dispensers.strawberry or not context.state().redhq) then
			context.toyUse():Do("Strawberry Dispenser")
		end

		if bees >= 15 and context.cfg().toys.sproutsummoner then
			context.toyUse():Do("Sprout Summoner")
		end

		if not (bees ~= 35 or not context.cfg().toys.nectarcondenser) then
			context.nectarCondenser("Nectar Condenser")
		end

		if not (bees ~= 35 or not context.cfg().memorymatch.extreme and v139 ~= "Match" or not (value > 25000000)) then
			context.toyUse():Do("Extreme Memory Match")
		end

		if not (bees ~= 35 or not context.cfg().toys.windshrine and not context.cfg().combat.donatevials) then
			context.windShrine()()
		end

		if
			not (
				bees ~= 35
				or not context.cfg().dispensers.coconut
				or not context.mobCooldown(context.monsterSpawners().CoconutCrab)
			)
		then
			context.toyUse():Do("Coconut Dispenser")
		end

		if
			bees >= 15
			and not (
				not context.cfg().toys.meteor
				or not context.cfg().vars.cannon and context.cfg().vars.movement ~= "Tween"
			)
		then
			context.toyUse():Do("Mythic Meteor Shower")
		end
	end
end
