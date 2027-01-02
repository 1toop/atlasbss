return function(context)
	return function(progression)
		if progression.time then
			local time = progression.time
			if os.clock() - time < 3 then
				return
			end
		end

		progression.time = os.clock()
		local playerData = context.gameApi():Cache()
		local honeycomb = playerData.Honeycomb
		local cellCount = 0
		local data = nil
		local hasEmptyCell = nil
		local blenderQueue = {}
		local ipairs_ = ipairs
		local route = context.cfg().toys.route or progression.default

		for _, routeStep in ipairs_(route) do
			if not (routeStep.Type ~= "Bees" or type(routeStep.Data) ~= "number") then
				data = routeStep.Data
				break
			end
		end

		for k in pairs(honeycomb) do
			for k2 in pairs(honeycomb[k]) do
				cellCount += 1
			end
		end

		if not data or cellCount < data then
			for i = 1, 5 do
				if not hasEmptyCell then
					for i2 = 1, 10 do
						local hiveCell = context.state().hive.Cells["C" .. i .. "," .. i2]
						if not hiveCell.CellLocked.Value and not hiveCell:FindFirstChild("Faceplate") then
							hasEmptyCell = true
							break
						end
					end
				end
			end

			if
				context.state().bees >= 25
				and (not playerData.Totals.Purchases.HiveSlots or playerData.Totals.Purchases.HiveSlots < 25)
			then
				local slotPackage = { Category = "HiveSlot", Amount = 1 }
				local amount =
					context.secureCall()(context.gameApi().ItemPackages.GetCost, slotPackage, playerData).Amount

				if context.controls["Hive Slot"] then
					context.controls["Hive Slot"].Text = "Next hive slot: " .. context.formatNumber(amount)
				end

				if amount <= context.localPlayer.CoreStats.Honey.Value then
					context.logger().log("Purchasing hive slot")
					context.goTo(context.locations.Mountaintop, "Mountaintop")
					task.wait(0.25)

					if context.gameApi():Event("ItemPackageEvent", "Purchase", slotPackage) then
						progression.time = nil
						context.gameApi():CacheUpdate()
						progression:Handle()
						return
					end
				end
			elseif context.state().bees >= 25 and context.controls["Hive Slot"] then
				context.controls["Hive Slot"].Text = "Next hive slot: 0?"
			end

			if hasEmptyCell then
				local ipairs_2 = ipairs
				local route2 = context.cfg().toys.route or progression.default

				for _, eventStep in ipairs_2(route2) do
					if eventStep.Type == "Event Bee" then
						local ipairs_3 = ipairs
						local data2 = type(eventStep.Data) == "table" and eventStep.Data or { eventStep.Data }

						for _, eventBeeName in ipairs_3(data2) do
							if
								not (
									not context.remoteData().event[eventBeeName]
									or playerData.Eggs[eventBeeName .. "Bee"] ~= 1
								)
							then
								progression:HatchEgg(honeycomb, eventBeeName)
							end
						end
					end
				end
			end

			if hasEmptyCell then
				if not context.inventory():Has({ ["Basic Egg"] = 1 }) then
					local eggPackage = { Category = "Eggs", Type = "Basic", Amount = 1 }

					if context.gameApi():CanBuy(playerData, nil, eggPackage) then
						context.logger().log("Buying basic eggs")
						context.goTo(context.locations.BasicEggShop, "Basic Egg Shop")
						task.wait(0.25)

						if context.gameApi():Event("ItemPackageEvent", "Purchase", eggPackage) then
							progression.time = nil
							context.inventory().time["Basic Egg"] = nil
							context.gameApi():CacheUpdate()
							progression:Handle()
							return
						end
					end
				else
					progression:HatchEgg(honeycomb, "Basic")
				end
			end

			for k in pairs(honeycomb) do
				for k2 in pairs(honeycomb[k]) do
					local beeData = honeycomb[k][k2]
					local isGifted = false
					if beeData.Type ~= "Basic" then
						continue
					end

					for _, trait in ipairs(beeData.Traits) do
						if trait == "Gifted" then
							isGifted = true
							break
						end
					end

					if not isGifted and context.inventory():Has({ ["Royal Jelly"] = 1 }) then
						context.logger().log("Applying royal jelly to cell", k .. ",", k2)
						context.gameApi():Event("PlayerSettingsEvent", "RollToLegendary", false)
						context.gameApi():Event("PlayerSettingsEvent", "RollToMythic", false)
						context.gameApi():Event("PlayerSettingsEvent", "RollToMutation", false)
						context.gameApi():Event("PlayerSettingsEvent", "RollToGifted", false)

						if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
							context.goTo(context.localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end

						local ConstructHiveCellFromEgg, jellyOk, newHoneycomb, discoveredBees, eggUses =
							context.gameApi():Event(
								"ConstructHiveCellFromEgg",
								tonumber(string.sub(k, 2)),
								tonumber(string.sub(k2, 2)),
								"RoyalJelly",
								1,
								false
							)

						if not jellyOk then
							context.logger().warn("Failed to use royal jelly")
							task.wait(1)
							return
						end

						context.gameApi():CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
						context.gameApi():CacheSet("Honeycomb", newHoneycomb)
						context.gameApi():CacheSet("DiscoveredBees", discoveredBees)
						context.gameApi():CacheSet({ "Totals", "EggUses" }, eggUses)
						progression.time = nil
						task.wait(0.25)
						error("return", 0)
					end
				end
			end
		end

		local gooBadgeUnlocked = context.state().bees >= 15
			and playerData.Badges
			and playerData.Badges.Goo
			and playerData.Badges.Goo >= 2
		local badgeGateOpen = context.state().bees >= 15 and not workspace.Gates["Badge Build Gate"].Door.CanCollide
		local masterRoomOpen = context.state().bees >= 15 and not workspace.Gates["Master Room Gate"].Door.CanCollide
		local dapperShopOpen = context.state().bees >= 10 and not workspace.Gates["Dapper Shop"].Door.CanCollide
		local ipairs_2 = ipairs
		local route2 = context.cfg().toys.route or progression.default

		for _, routeItem in ipairs_2(route2) do
			if routeItem.Type == "Present" then
				if (playerData.Eggs.Present or 0) <= 0 then
					continue
				end

				local npcs = require(context.ReplicatedStorage.NPCs)
				local npcTree = require(context.ReplicatedStorage.NPCTree)
				local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }
				local dialog = context.gameGui.Dialog
				local camera = context.localPlayer.PlayerGui.Camera
				local controller = camera.Controllers.NPC

				local function presentMenu(target)
					local ok, menu, present = pcall(function()
						if not npcTree.TREE_ENABLED then
							return
						end

						local snapshot = context.gameApi():Cache()
						local npcName = target.NPC.Value
						local npc = context.secureCall()(npcs.Get, npcName)
						local index, phase = context.secureCall()(npcs.GetNextEventPhase, npcName, snapshot)
						local selected = context.secureCall()(npcTree.Pick, npc, snapshot, index, phase, {})

						if
							not selected
							or not selected.OverrideEvent
							or selected.OverrideEvent.Type ~= "Options"
							or selected.OnComplete
							or selected.ActionTag
							or type(selected.Options) ~= "table"
						then
							return
						end

						for _, option in ipairs(selected.Options) do
							if
								type(option.ActionTag) == "string"
								and string.sub(option.ActionTag, 1, 11) == "GivePresent"
								and type(option.Text) == "string"
								and not option.SafeSelectionText
								and option.Response
								and (
									not option.Requirements
									or context.secureCall()(context.gameApi().StatReqs, snapshot, option.Requirements)
								)
							then
								return selected, option
							end
						end
					end)

					if ok then
						return menu, present
					end
				end

				for _, label in ipairs(data2) do
					local accessible = label == "Brown Bear"
						or label == "Black Bear"
						or label == "Mother Bear"
						or label == "Spirit Bear" and cellCount >= 35
						or (label == "Onett" or label == "Robo Bear") and cellCount >= 30
						or (label == "Polar Bear" or label == "Honey Bee") and cellCount >= 15
						or label == "Dapper Bear" and cellCount >= 10 and not workspace.Gates["Dapper Shop"].Door.CanCollide
						or label == "Riley Bee" and cellCount >= 15 and not workspace.Gates["Red HQ Gate"].Door.CanCollide
						or label == "Bucko Bee" and not workspace.Gates["Blue HQ Gate"].Door.CanCollide
						or label == "Science Bear" and cellCount >= 10
						or label == "Panda Bear" and cellCount >= 5

					local target = workspace.NPCs:FindFirstChild(label)
					if label == "Onett" then
						target = workspace.NPCs:FindFirstChild("Onett With Stickers") or target
					end

					if not accessible or not target or not target:FindFirstChild("NPC") or dialog.Visible then
						continue
					end

					local menu, present = presentMenu(target)
					if not present then
						continue
					end

					context.goTo(target.Platform.Position, label)
					context.input:pressActivateButton(nil, true)
					local current, currentPresent = presentMenu(target)
					if
						dialog.Visible
						or not currentPresent
						or current.OverrideEvent ~= menu.OverrideEvent
						or currentPresent.ActionTag ~= present.ActionTag
					then
						continue
					end

					local function cancelDialog()
						if controller.ActiveNPC.Value == target then
							controller.ActiveNPC.Value = nil
							camera.CamState.Value = "Default"
							local now = os.clock()
							while dialog.Visible and os.clock() - now < 2 do
								context.RunService.Heartbeat:Wait()
							end
							if dialog.Visible then
								context.secureCall()(function()
									if not controller.ActiveNPC.Value and camera.CamState.Value == "Default" then
										controller.Close:Invoke(context.localPlayer, workspace.CurrentCamera)
									end
								end)
							end
						end
					end

					context.logger().log("Auto Progression: Delivering Present to", label)
					context.secureCall()(context.gameApi().NPCs, context.localPlayer, target)
					local now = os.clock()
					while not dialog.Visible and os.clock() - now < 2 do
						context.RunService.Heartbeat:Wait()
					end

					local opened, openedPresent = presentMenu(target)
					if
						not dialog.Visible
						or controller.ActiveNPC.Value ~= target
						or not openedPresent
						or opened.OverrideEvent ~= current.OverrideEvent
						or openedPresent.ActionTag ~= currentPresent.ActionTag
					then
						cancelDialog()
						return
					end

					local options = dialog.OptionFrame
					now = os.clock()
					while
						dialog.Visible
						and controller.ActiveNPC.Value == target
						and not options.Visible
						and os.clock() - now < 5
					do
						context.secureCall()(controller.IncrementDialogue.Invoke, controller.IncrementDialogue)
						context.RunService.Heartbeat:Wait()
					end

					local button
					if options.Visible and controller.ActiveNPC.Value == target then
						for i = 1, 3 do
							local candidate = options["Option" .. i]
							if
								candidate.Visible
								and candidate.AutoButtonColor
								and candidate.Text == "   • " .. currentPresent.Text
							then
								button = candidate
								break
							end
						end
					end

					if not button then
						cancelDialog()
						return
					end

					now = os.clock()
					while
						dialog.Visible
						and controller.ActiveNPC.Value == target
						and options.Visible
						and button.Visible
						and button.AutoButtonColor
						and button.Text == "   • " .. currentPresent.Text
						and os.clock() - now < 2
					do
						context.input:pressButton(button, true, true)
					end

					if options.Visible then
						cancelDialog()
						return
					end

					now = os.clock()
					while
						dialog.Visible
						and controller.ActiveNPC.Value == target
						and not options.Visible
						and os.clock() - now < 20
					do
						context.secureCall()(controller.IncrementDialogue.Invoke, controller.IncrementDialogue)
						context.RunService.Heartbeat:Wait()
					end

					if not dialog.Visible then
						task.wait(1)
						context.gameApi():CacheUpdate()
					end
					return
				end

				continue
			end

			if routeItem.Type == "Field" then
				local bestField = nil

				for i = #routeItem.Data, 1, -1 do
					local candidateField = routeItem.Data[i]
					if context.availableFields[candidateField] then
						bestField = candidateField
						break
					end
				end

				if bestField then
					context.state().progfields = context.state().progfields or {}

					if context.state().progfields[routeItem] ~= bestField then
						context.state().progfields[routeItem] = bestField

						if context.cfg().autofarm.field1 ~= bestField then
							context.cfg().autofarm.field1 = bestField
							context.controls.Field.SetValue(bestField)
							context.saveConfig()
						end
					end
				end
			elseif
				not (
					routeItem.Type ~= "Codes"
					or game.PlaceId ~= 1537690962
					or not (not routeItem.Bees or not not (routeItem.Bees <= context.state().bees))
				)
			then
				local ipairs_3 = ipairs
				local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

				for _, promoCode in ipairs_3(data2) do
					if promoCode ~= "777" then
						local alreadyRedeemed = nil

						if playerData.Codes then
							for _, code in ipairs(playerData.Codes) do
								if string.lower(code) == string.lower(promoCode) then
									alreadyRedeemed = true
									break
								end
							end
						end

						if not (not routeItem.Group or context.state().group) then
							context.state().group = context.localPlayer:IsInGroup(3982592)
						end

						if not alreadyRedeemed and (not routeItem.Group or context.state().group) then
							context.logger().log("Redeeming code:", promoCode)
							context.gameApi():Event("PromoCodeEvent", promoCode)
							context.gameApi():CacheUpdate("Codes")
							task.wait(0.5)
						end
					end
				end
			elseif routeItem.Type ~= "Event Bee" then
				if
					not (
						routeItem.Type ~= "Purchase"
						or not (not routeItem.Bees or not not (routeItem.Bees <= context.state().bees))
					)
				then
					local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

					for i = #data2, 1, -1 do
						local nextItem = data2[i]
						local itemCategory = nil
						local itemList = nil

						for k, item in pairs(progression.items) do
							for _, listItem in ipairs(item) do
								if listItem == nextItem then
									if k == "tools" then
										itemCategory = "Collector"
									elseif k == "sprinklers" then
										itemCategory = "Sprinkler"
									elseif k ~= "gliders" then
										if k ~= "planters" then
											itemCategory = "Accessory"
										else
											itemCategory = "Eggs"
										end
									else
										itemCategory = "Parachute"
									end

									itemList = item
									break
								end
							end
						end

						if not itemList then
							context.logger().warn("Unknown progression item:", nextItem)
							context.controls["Auto Progression"].Set(false)
							error("return", 0)
						end

						local itemIndex = table.find(itemList, nextItem)
						local ownedIndex = nil
						local name = nil
						local hasPetalBelt = nextItem == "Petal Wand"
							and table.find(playerData.Accessories or {}, "Petal Belt")

						if itemCategory ~= "Eggs" then
							local ipairs_3 = ipairs
							local inventoryKey = itemCategory == "Accessory" and "Accessories" or itemCategory .. "s"

							for _, ownedItem in ipairs_3(playerData[inventoryKey] or {}) do
								local ownedItemIndex = table.find(itemList, ownedItem)

								if not (not ownedItemIndex or not (not ownedIndex or ownedIndex < ownedItemIndex)) then
									ownedIndex = ownedItemIndex
								end
							end
						else
							for i2, eggType in ipairs(itemList) do
								if
									not (
										not playerData.Totals.Purchases.Eggs[eggType]
										and not playerData.Totals.EggsReceived[eggType]
									)
								then
									ownedIndex = i2
								end
							end
						end

						if nextItem ~= "HydroponicPlanter" then
							if nextItem ~= "PetalPlanter" then
								for _, child in ipairs(workspace.Shops:GetChildren()) do
									for _, child2 in ipairs(child.Items:GetChildren()) do
										if child2.Name == nextItem then
											name = child.Name
											break
										end
									end
								end
							else
								name = "Petal Shop"
							end
						else
							name = "BlueHQ"
						end

						if
							not (
								not name
								or not (
									(not ownedIndex or ownedIndex < itemIndex)
									and (nextItem ~= "Petal Wand" or hasPetalBelt)
									and (
										name == "BasicShop"
										or not (
											(name ~= "ProShop" or not (context.state().bees >= 10))
											and (name ~= "DiamondMaskShop" or not (context.state().bees >= 15))
											and (name ~= "Mountaintop" or not (context.state().bees >= 25))
											and (name ~= "Petal Shop" or not (context.state().bees >= 35))
											and (name ~= "BlueHQ" or not context.state().bluehq)
											and (name ~= "RedHQ" or not context.state().redhq)
											and (name ~= "GummyBearShop" or not gooBadgeUnlocked)
											and (name ~= "LavaShop" or context.cfg().vars.movement ~= "Tween")
											and (name ~= "CoconutShop" or not context.mobCooldown(
												context.monsterSpawners().CoconutCrab
											))
											and (name ~= "DapperPlanterShop" or not dapperShopOpen)
											and (name ~= "BadgeBearersGuild" or not badgeGateOpen)
											and (name ~= "MasterRoomShop" or not masterRoomOpen)
										)
									)
								)
							)
						then
							local itemPackage = { Type = nextItem, Category = itemCategory }

							if itemCategory == "Eggs" then
								itemPackage.Amount = 1
							end

							local itemCost =
								context.secureCall()(context.gameApi().ItemPackages.GetCost, itemPackage, playerData)
							local value = context.localPlayer.CoreStats.Honey.Value
							local canAfford = true
							local ipairs_3 = ipairs
							local costList = not itemCost[1] and { itemCost } or itemCost

							for _, costPart in ipairs_3(costList) do
								if costPart.Category ~= "Honey" or not (value < costPart.Amount) then
									if
										not (
											costPart.Category == "Honey"
											or context.secureCall()(
												context.gameApi().ItemPackages.PlayerHas,
												costPart,
												playerData
											)
										)
									then
										canAfford = false

										if not (itemCategory == "Sprinkler" or not routeItem.Craft) then
											table.insert(
												blenderQueue,
												{ Cost = costPart, Item = nextItem, Tickets = routeItem.BlenderTickets }
											)
										end
									end
								else
									canAfford = false
								end
							end

							if
								not (
									itemCategory ~= "Sprinkler"
									or context.secureCall()(
										context.gameApi().StatReqs,
										playerData,
										{ Type = "Earn Badges", Amount = 10, Tier = itemIndex }
									)
								)
							then
								canAfford = false
							end

							if
								not canAfford
								or not (
									itemCategory == "Eggs"
									or itemCategory == "Parachute"
									or context.secureCall()(
										context.gameApi().ItemPackages.CanPurchase,
										itemPackage,
										playerData
									)
								)
							then
								if context.controls["Next Item"] then
									context.controls["Next Item"].Text = "Next item: " .. nextItem
								end
							else
								context.logger().log("Purchasing", nextItem)
								local ok = nil

								for i2 = 1, 4 do
									ok = ok
										or pcall(function()
											if name ~= "GummyBearShop" then
												context.goTo(
													context.locations[name == "MasterRoomShop" and "Ace" or name],
													name
												)
											else
												context.handlers()["Glue Dispenser"](context.locations.GummyBearShop)
											end
										end)
								end

								if not ok then
									task.wait(1)
									error("return", 0)
								end

								if
									not context.state().disconnect
									and not (not context.cfg().webhook.enabled or context.cfg().webhook.url == "")
								then
									context.discord.Send(
										"Ratlas Progression",
										"Purchasing " .. nextItem .. "\nTimestamp: <t:" .. os.time() .. ":R>"
									)
								end

								task.wait(0.25)
								context.gameApi():Event("ItemPackageEvent", "Purchase", itemPackage)
								playerData = context.gameApi():CacheUpdate()

								if name == "DapperPlanterShop" then
									context.inventory().planters = nil
								end

								if not (itemCategory ~= "Collector" or not context.cfg().autoquest.oldtool) then
									context.cfg().autoquest.oldtool = nextItem
									context.saveConfig()
								end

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
			else
				local ipairs_3 = ipairs
				local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

				for _, eventBee in ipairs_3(data2) do
					if
						not playerData.Totals.Purchases.Eggs[eventBee .. "Bee"]
						and not playerData.Totals.EggsReceived[eventBee .. "Bee"]
						and context.remoteData().event[eventBee]
					then
						local purchasePackage, stinger, label, claimerToy, claimerText, claimerStatus, now, activateButton

						if eventBee ~= "Gummy" then
							if eventBee ~= "Vicious" then
								if eventBee == "Gummy" or eventBee == "Vicious" then
									continue
								else
									purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

									if context.gameApi():CanBuy(playerData, nil, purchasePackage) then
										context.logger().log("Buying", eventBee, "Bee Egg")
										context.goTo(context.locations.EventShop, "Event Egg Shop")
										task.wait(0.25)

										if context.gameApi():Event("ItemPackageEvent", "Purchase", purchasePackage) then
											playerData = context.gameApi():CacheUpdate()
										end

										continue
									end
								end
							else
								stinger = playerData.Eggs.Stinger or 0

								if stinger >= 250 then
									label = eventBee .. " Bee Claimer"
									claimerToy = workspace.Toys[label]
									claimerText, claimerStatus = context.secureCall()(
										context.gameApi().ToysText,
										context.localPlayer,
										claimerToy
									)

									if not (not claimerText or claimerStatus == "Red") then
										context.logger().log("Claiming", eventBee, "Bee")
										context.goTo(claimerToy.Platform.Position, label)

										if not context.input:pressActivateButton() then
											context.logger().warn("Failed to activate", label)
										else
											context.secureCall()(
												context.gameApi().Toys,
												context.localPlayer,
												claimerToy
											)
											now = os.clock()
											activateButton = context.gameGui.ActivateButton

											while
												not (
													activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
													or not (os.clock() - now < 2)
												)
											do
												context.RunService.Heartbeat:Wait()
											end
										end
									end

									continue
								else
									if eventBee == "Gummy" or eventBee == "Vicious" then
										continue
									else
										purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

										if context.gameApi():CanBuy(playerData, nil, purchasePackage) then
											context.logger().log("Buying", eventBee, "Bee Egg")
											context.goTo(context.locations.EventShop, "Event Egg Shop")
											task.wait(0.25)

											if
												context.gameApi():Event("ItemPackageEvent", "Purchase", purchasePackage)
											then
												playerData = context.gameApi():CacheUpdate()
											end

											continue
										end
									end

									break
								end
							end
						elseif (playerData.Eggs.Gumdrops or 0) >= 2500 then
							label = eventBee .. " Bee Claimer"
							claimerToy = workspace.Toys[label]
							claimerText, claimerStatus =
								context.secureCall()(context.gameApi().ToysText, context.localPlayer, claimerToy)

							if not (not claimerText or claimerStatus == "Red") then
								context.logger().log("Claiming", eventBee, "Bee")
								context.goTo(claimerToy.Platform.Position, label)

								if not context.input:pressActivateButton() then
									context.logger().warn("Failed to activate", label)
								else
									context.secureCall()(context.gameApi().Toys, context.localPlayer, claimerToy)
									now = os.clock()
									activateButton = context.gameGui.ActivateButton

									while
										not (
											activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
											or not (os.clock() - now < 2)
										)
									do
										context.RunService.Heartbeat:Wait()
									end
								end
							end

							continue
						elseif eventBee ~= "Vicious" then
							if eventBee == "Gummy" or eventBee == "Vicious" then
								continue
							else
								purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

								if context.gameApi():CanBuy(playerData, nil, purchasePackage) then
									context.logger().log("Buying", eventBee, "Bee Egg")
									context.goTo(context.locations.EventShop, "Event Egg Shop")
									task.wait(0.25)

									if context.gameApi():Event("ItemPackageEvent", "Purchase", purchasePackage) then
										playerData = context.gameApi():CacheUpdate()
									end

									continue
								end
							end
						else
							stinger = playerData.Eggs.Stinger or 0

							if stinger >= 250 then
								label = eventBee .. " Bee Claimer"
								claimerToy = workspace.Toys[label]
								claimerText, claimerStatus =
									context.secureCall()(context.gameApi().ToysText, context.localPlayer, claimerToy)

								if not (not claimerText or claimerStatus == "Red") then
									context.logger().log("Claiming", eventBee, "Bee")
									context.goTo(claimerToy.Platform.Position, label)

									if not context.input:pressActivateButton() then
										context.logger().warn("Failed to activate", label)
									else
										context.secureCall()(context.gameApi().Toys, context.localPlayer, claimerToy)
										now = os.clock()
										activateButton = context.gameGui.ActivateButton

										while
											not (
												activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
												or not (os.clock() - now < 2)
											)
										do
											context.RunService.Heartbeat:Wait()
										end
									end
								end

								continue
							else
								if eventBee == "Gummy" or eventBee == "Vicious" then
									continue
								else
									purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

									if context.gameApi():CanBuy(playerData, nil, purchasePackage) then
										context.logger().log("Buying", eventBee, "Bee Egg")
										context.goTo(context.locations.EventShop, "Event Egg Shop")
										task.wait(0.25)

										if context.gameApi():Event("ItemPackageEvent", "Purchase", purchasePackage) then
											playerData = context.gameApi():CacheUpdate()
										end

										continue
									end
								end

								break
							end
						end
					else
						continue
					end

					break
				end
			end
		end

		if not badgeGateOpen then
		else
			local ok = not context.getTimer("Blender")

			if not ok then
				local now = os.time()
				ok = context.getTimer("Blender") < now
			end

			if ok then
				for i = #blenderQueue, 1, -1 do
					if not (not context.getTimer("Blender") or not (os.time() < context.getTimer("Blender"))) then
						return
					end
					local blenderItem = blenderQueue[i]
					local type_ = blenderItem.Cost.Type

					if not context.locations.blender[type_] then
						if context.cfg().toys.progblender then
							context.logger().log(
								"Auto Progression (" .. blenderItem.Item .. "):",
								"Missing x" .. blenderItem.Cost.Amount - (playerData.Eggs[type_] or 0),
								type_
							)
						end
					else
						context.useBlender(
							type_,
							blenderItem.Cost.Amount - (playerData.Eggs[type_] or 0),
							blenderItem.Tickets,
							blenderItem.Item .. ":"
						)
					end
				end
			else
				context.useBlender(nil, nil, nil, nil, true)
			end
		end
	end
end
