return function(context)
	context.toyUse().Do = function(toySelf, name, v141)
		local toyObject, position2, toyText, toyColor, text2, matchedKey, timeText, timeDigits, hours, minutes, strippedText, colonCount, seconds, now, ok2, ok3, activateButton, text, v155, v156, v157, v158, v159, v160, v161, v162, v163, now2, v164, now3, options, now4, v166, v167, v168, minigameLayer, now5, GuiGrid, v169, now6, now7, ok4, result, now8, ok5, result2

		if name == "Ant Pass Dispenser" or name == "Robo Pass Dispenser" then
			toyObject = workspace.Toys[name]
			position2 = toyObject.Platform.Position
			if
				not (
					(name ~= "Free Ant Pass Dispenser" or not context.inventory():Has({ ["Ant Pass"] = 10 }))
					and (name ~= "Free Robo Pass Dispenser" or not context.inventory():Has({ ["Robo Pass"] = 10 }))
				)
			then
				toySelf.time[name] = os.clock()
				return
			end

			if name ~= "Free Ant Pass Dispenser" then
				if name == "Free Robo Pass Dispenser" then
					context.inventory().time["Robo Pass"] = nil
				end
			else
				context.inventory().time["Ant Pass"] = nil
			end

			if
				not context.getTimer(name)
				and not (
					name == "Ant Pass Dispenser"
					or name == "Robo Pass Dispenser"
					or name == "Blue Portal"
					or name == "Red Portal"
				)
			then
				toyText, toyColor = context.secureCall()(context.gameApi().ToysText, context.localPlayer, toyObject)
				if not toyText then
					context.setTimer(name, os.time() + 30)
					return
				end

				if toyColor == "Red" then
					text2 = string.gsub(string.gsub(string.lower(toyText), "%(%d+ royal jellies%)", ""), "%(rank", "")
					if string.find(text2, "this wreath looks frankly uninspired") then
						return "error"
					end

					if string.find(text2, "discover 5 blue bee types") then
						context.cfg().boosters.allowed["Blue Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						return
					end

					if string.find(text2, "discover 5 red bee types") then
						context.cfg().boosters.allowed["Red Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						return
					end

					if string.find(text2, "discover 20 bee types") then
						context.cfg().boosters.allowed["Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						return
					end

					if string.find(text2, "a gummy siege is in progress") then
						context.setTimer(name, os.time() + 300)
						return
					end

					if string.find(text2, "a meteor shower is in progress") then
						context.setTimer(name, os.time() + 180)
						return
					end

					if string.find(text2, "you need pollen") then
						context.setTimer(name, os.time() + 30)
						return
					end
					matchedKey = context.findMatch(toySelf.messages, text2, true)
					if matchedKey then
						context.controls[toySelf.messages[matchedKey]].Set(false)
						return
					end
					timeText = string.match(text2, "%(([^)]+)%)")
					if not timeText then
						context.logger().warn(text2, toyColor)
						return
					end
					timeDigits = string.gsub(timeText, "s", "")
					hours = nil
					minutes = nil
					strippedText, colonCount = string.gsub(timeDigits, ":", "")

					if colonCount ~= 2 then
						if colonCount ~= 1 then
							seconds = string.match(timeDigits, "%d+")
						else
							local parsedMinutes, parsedSeconds = string.match(timeDigits, "(%d+):(%d+)")
							minutes = parsedMinutes
							seconds = parsedSeconds
						end
					else
						local timeHours, timeMinutes, timeSeconds = string.match(timeDigits, "(%d+):(%d+):(%d+)")
						hours = timeHours
						minutes = timeMinutes
						seconds = timeSeconds
					end

					now = os.time()

					if hours then
						now += tonumber(hours) * 3600
					end

					if minutes then
						now += tonumber(minutes) * 60
					end

					if seconds then
						now += tonumber(seconds)
					end

					context.setTimer(name, now)
					return
				end
			end

			if v141 then
				return true
			end

			if
				not (
					name ~= "Honey Wreath"
					or not context.cfg().convert.autoHoneyMask
					or not context.cfg().beesmas.honeymaskforwreath
				)
			then
				local character = context.localPlayer.Character

				if not character:FindFirstChild("Honey Mask") then
					context.equipAccessory()("Honey Mask")
				end
			end

			context.reportStatus()(3)
			context.logger().log("Doing", name)

			if name == "Glue Dispenser" then
				ok3 = nil

				for i = 1, 4 do
					ok3 = ok3 or pcall(context.handlers()["Glue Dispenser"], position2)
				end

				if not ok3 then
					toySelf.time[name] = os.clock()
					return
				end
			elseif name ~= "Night Memory Match" or context.cfg().vars.movement ~= "Tween" then
				if name == "Night Memory Match" or name == "Free Royal Jelly Dispenser" then
					ok2 = nil

					for i = 1, 4 do
						ok2 = ok2 or pcall(context.goTo(), position2, name)
					end

					if not ok2 then
						toySelf.time[name] = os.clock()
						return
					end
				else
					context.goTo()(position2, name)
				end
			else
				context.goTo()(position2 + Vector3.new(0, 10, 0))
			end

			if not context.input:pressActivateButton() then
				context.logger().warn("Failed to activate", name)
				toySelf.time[name] = os.clock()
			else
				activateButton = context.gameGui.ActivateButton

				if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
					text = string.lower(activateButton.TextBox.Text)
					if string.find(text, "this wreath looks frankly uninspired") then
						context.setTimer(name, nil)
						return "error"
					end

					if string.find(text, "discover 5 blue bee types") then
						context.cfg().boosters.allowed["Blue Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						context.setTimer(name, nil)
						return
					end

					if string.find(text, "discover 5 red bee types") then
						context.cfg().boosters.allowed["Red Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						context.setTimer(name, nil)
						return
					end

					if string.find(text, "discover 20 bee types") then
						context.cfg().boosters.allowed["Field Booster"] = nil
						context.controls.Boosters.Set(context.cfg().boosters.allowed)
						context.setTimer(name, nil)
						return
					end

					if string.find(text, "a gummy siege is in progress") then
						context.setTimer(name, os.time() + 300)
						return
					end

					if string.find(text, "a meteor shower is in progress") then
						context.setTimer(name, os.time() + 180)
						return
					end

					if string.find(text, "you need pollen") then
						context.setTimer(name, os.time() + 30)
						return
					end
					v155 = context.findMatch(toySelf.messages, text, true)

					if v155 then
						context.controls[toySelf.messages[v155]].Set(false)
						context.setTimer(name, nil)
						return
					end

					v156 = string.gsub(string.gsub(text, "%(%d+ royal jell", ""), "%(rank", "")
					v157 = string.match(v156, "%(([^)]+)%)")
					if not v157 then
						context.logger().warn(v156, color)
						return
					end
					v158 = string.gsub(v157, "s", "")
					v159 = nil
					v160 = nil
					v161, v162 = string.gsub(v158, ":", "")

					if v162 ~= 2 then
						if v162 ~= 1 then
							v163 = string.match(v158, "%d+")
						else
							local timeMinutes, timeSeconds = string.match(v158, "(%d+):(%d+)")
							v160 = timeMinutes
							v163 = timeSeconds
						end
					else
						local timeHours, timeMinutes, timeSeconds = string.match(v158, "(%d+):(%d+):(%d+)")
						v159 = timeHours
						v160 = timeMinutes
						v163 = timeSeconds
					end

					now2 = os.time()

					if v159 then
						now2 += tonumber(v159) * 3600
					end

					if v160 then
						now2 += tonumber(v160) * 60
					end

					if v163 then
						now2 += tonumber(v163)
					end

					context.setTimer(name, now2)
				else
					context.setTimer(name, nil)
					v164 = 0

					if not (name ~= "Sprout Summoner" or not context.cfg().sprouts.enabled) then
						for k in pairs(context.tracked().sprouts) do
							v164 += 1
						end
					end

					context.secureCall()(context.gameApi().Toys, context.localPlayer, toyObject)
					now3 = os.clock()

					while
						not (
							activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
							or not (os.clock() - now3 < 2)
						)
					do
						context.RunService.Heartbeat:Wait()
					end

					if
						name == "Snowbear"
						or name == "Robo Party Cake"
						or name == "Robo Pass Dispenser"
						or name == "Ant Pass Dispenser"
					then
						return true
					end

					if
						name == "Honey Wreath"
						or name == "Beesmas Feast"
						or name == "Honeyday Candles"
						or name == "Samovar"
						or name == "Stockings"
						or name == "Onett's Lid Art"
					then
						options = {
							ignoreflower = true,
							ignorefield = true,
							ignoreprio = true,
							origin = position2,
							range = 25,
							loot2 = true,
							loot = true,
						}

						now4 = os.clock()

						while not context.pickTarget()(options) and os.clock() - now4 < 4 do
							context.RunService.Heartbeat:Wait()
						end

						if name == "Stockings" then
							context.farmFor()(options, 1)
							task.wait(0.2)
						end

						v166 = context.farmFor()
						v167 = options
						v168 = name == "Beesmas Feast" and 10 or name == "Honeyday Candles" and 1
						v168 = v168 or name == "Samovar" and 16 or name == "Stockings" and 5 or 12
						v166(v167, v168)
						if name == "Honey Wreath" then
							return true
						end
					elseif name == "Honeystorm" then
						now8 = os.clock()
						context.setField()("Clover Field")
						context.tokenPriority().sprout["1472135114"] = true

						while os.clock() - now8 < 35 do
							local heartbeat = context.RunService.Heartbeat
							if not heartbeat:Wait() then
								break
							end

							ok5, result2 = pcall(function()
								context.goToField()()
								context.farmStep()({ loot = true, loot2 = true })
							end)

							if
								not ok5
								and not (result2 == "return" or string.find(result2, "invalid key to 'next'", 1, true))
							then
								task.wait()
								context.logger().warn(result2)
								task.wait(1)
							end
						end

						if
							not (
								not context.cfg().autofarm.prioritytokens
								or context.cfg().autofarm.prioritytokens["1472135114"]
							)
						then
							context.tokenPriority().sprout["1472135114"] = nil
						end
					elseif name ~= "Snow Machine" then
						if name ~= "Sprout Summoner" or not context.cfg().sprouts.enabled then
							if string.find(name, "Instant Converter") then
								task.wait(1)
								return true
							end

							if string.find(name, "Memory Match") then
								minigameLayer = context.gameGui.MinigameLayer
								now5 = os.clock()

								while os.clock() - now5 < 2 do
									if minigameLayer.Visible then
										for _, child in ipairs(minigameLayer:GetChildren()) do
											GuiGrid = child:FindFirstChild("GuiGrid")

											if
												not (
													not GuiGrid
													or child.Position.Y.Scale == 1
													or not child:FindFirstChild("ChancesFrame")
													or child.ChancesFrame.CountLabel.Text == "0"
												)
											then
												for _, child2 in ipairs(GuiGrid:GetChildren()) do
													if child2:FindFirstChild("MemoryMatchGuiSlot") then
														context.memoryMatch():Do(child, child2, child2:GetChildren())
														break
													end
												end
											end
										end
									end
								end
							elseif string.find(name, "Field Booster") then
								task.wait(1.5)
							elseif name ~= "Free Ant Pass Dispenser" then
								if name == "Free Robo Pass Dispenser" then
									context.inventory().time["Robo Pass"] = nil
								end
							else
								context.inventory().time["Ant Pass"] = nil
							end
						else
							v169 = function()
								local sproutCount = 0

								for k in pairs(context.tracked().sprouts) do
									sproutCount += 1
								end

								return sproutCount
							end

							now6 = os.clock()

							while v169() <= v164 and os.clock() - now6 < 2 do
								context.RunService.Heartbeat:Wait()
							end

							if v164 < v169() then
								error("return", 0)
							end
						end
					else
						now7 = os.clock()
						context.setField()("Blue Flower Field")
						context.tokenPriority().sprout["6087969886"] = true

						while os.clock() - now7 < 35 do
							local heartbeat = context.RunService.Heartbeat
							if not heartbeat:Wait() then
								break
							end

							ok4, result = pcall(function()
								context.goToField()()
								context.farmStep()({ loot = true })
							end)

							if
								not ok4
								and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true))
							then
								task.wait()
								context.logger().warn(result)
								task.wait(1)
							end
						end

						if
							not (
								not context.cfg().autofarm.prioritytokens
								or context.cfg().autofarm.prioritytokens["6087969886"]
							)
						then
							context.tokenPriority().sprout["6087969886"] = nil
						end
					end
				end
			end

			if name == "Glue Dispenser" then
				context.getHumanoid().Health = 0
				context.localPlayer.CharacterAdded:Wait()
				task.wait(1)
			end

			return
		end

		local ok = not toySelf.time[name]

		if not ok then
			local lastUsedClock = toySelf.time[name]
			ok = not (os.clock() - lastUsedClock < 300)
		end

		if ok then
			if not context.getTimer(name) or not (os.time() < context.getTimer(name)) then
				toyObject = workspace.Toys[name]
				position2 = toyObject.Platform.Position
				if
					not (
						(name ~= "Free Ant Pass Dispenser" or not context.inventory():Has({ ["Ant Pass"] = 10 }))
						and (name ~= "Free Robo Pass Dispenser" or not context.inventory():Has({ ["Robo Pass"] = 10 }))
					)
				then
					toySelf.time[name] = os.clock()
					return
				end

				if name ~= "Free Ant Pass Dispenser" then
					if name == "Free Robo Pass Dispenser" then
						context.inventory().time["Robo Pass"] = nil
					end
				else
					context.inventory().time["Ant Pass"] = nil
				end

				if
					not context.getTimer(name)
					and not (
						name == "Ant Pass Dispenser"
						or name == "Robo Pass Dispenser"
						or name == "Blue Portal"
						or name == "Red Portal"
					)
				then
					toyText, toyColor = context.secureCall()(context.gameApi().ToysText, context.localPlayer, toyObject)
					if not toyText then
						context.setTimer(name, os.time() + 30)
						return
					end

					if toyColor == "Red" then
						text2 =
							string.gsub(string.gsub(string.lower(toyText), "%(%d+ royal jellies%)", ""), "%(rank", "")
						if string.find(text2, "this wreath looks frankly uninspired") then
							return "error"
						end

						if string.find(text2, "discover 5 blue bee types") then
							context.cfg().boosters.allowed["Blue Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							return
						end

						if string.find(text2, "discover 5 red bee types") then
							context.cfg().boosters.allowed["Red Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							return
						end

						if string.find(text2, "discover 20 bee types") then
							context.cfg().boosters.allowed["Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							return
						end

						if string.find(text2, "a gummy siege is in progress") then
							context.setTimer(name, os.time() + 300)
							return
						end

						if string.find(text2, "a meteor shower is in progress") then
							context.setTimer(name, os.time() + 180)
							return
						end

						if string.find(text2, "you need pollen") then
							context.setTimer(name, os.time() + 30)
							return
						end
						matchedKey = context.findMatch(toySelf.messages, text2, true)
						if matchedKey then
							context.controls[toySelf.messages[matchedKey]].Set(false)
							return
						end
						timeText = string.match(text2, "%(([^)]+)%)")
						if not timeText then
							context.logger().warn(text2, toyColor)
							return
						end
						timeDigits = string.gsub(timeText, "s", "")
						hours = nil
						minutes = nil
						strippedText, colonCount = string.gsub(timeDigits, ":", "")

						if colonCount ~= 2 then
							if colonCount ~= 1 then
								seconds = string.match(timeDigits, "%d+")
							else
								minutes, seconds = string.match(timeDigits, "(%d+):(%d+)")
							end
						else
							hours, minutes, seconds = string.match(timeDigits, "(%d+):(%d+):(%d+)")
						end

						now = os.time()

						if hours then
							now += tonumber(hours) * 3600
						end

						if minutes then
							now += tonumber(minutes) * 60
						end

						if seconds then
							now += tonumber(seconds)
						end

						context.setTimer(name, now)
						return
					end
				end

				if v141 then
					return true
				end

				if
					not (
						name ~= "Honey Wreath"
						or not context.cfg().convert.autoHoneyMask
						or not context.cfg().beesmas.honeymaskforwreath
					)
				then
					if not context.localPlayer.Character:FindFirstChild("Honey Mask") then
						context.equipAccessory()("Honey Mask")
					end
				end

				context.reportStatus()(3)
				context.logger().log("Doing", name)

				if name == "Glue Dispenser" then
					ok3 = nil

					for i = 1, 4 do
						ok3 = ok3 or pcall(context.handlers()["Glue Dispenser"], position2)
					end

					if not ok3 then
						toySelf.time[name] = os.clock()
						return
					end
				elseif name ~= "Night Memory Match" or context.cfg().vars.movement ~= "Tween" then
					if name == "Night Memory Match" or name == "Free Royal Jelly Dispenser" then
						ok2 = nil

						for i = 1, 4 do
							ok2 = ok2 or pcall(context.goTo(), position2, name)
						end

						if not ok2 then
							toySelf.time[name] = os.clock()
							return
						end
					else
						context.goTo()(position2, name)
					end
				else
					context.goTo()(position2 + Vector3.new(0, 10, 0))
				end

				if not context.input:pressActivateButton() then
					context.logger().warn("Failed to activate", name)
					toySelf.time[name] = os.clock()
				else
					activateButton = context.gameGui.ActivateButton

					if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
						text = string.lower(activateButton.TextBox.Text)
						if string.find(text, "this wreath looks frankly uninspired") then
							context.setTimer(name, nil)
							return "error"
						end

						if string.find(text, "discover 5 blue bee types") then
							context.cfg().boosters.allowed["Blue Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							context.setTimer(name, nil)
							return
						end

						if string.find(text, "discover 5 red bee types") then
							context.cfg().boosters.allowed["Red Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							context.setTimer(name, nil)
							return
						end

						if string.find(text, "discover 20 bee types") then
							context.cfg().boosters.allowed["Field Booster"] = nil
							context.controls.Boosters.Set(context.cfg().boosters.allowed)
							context.setTimer(name, nil)
							return
						end

						if string.find(text, "a gummy siege is in progress") then
							context.setTimer(name, os.time() + 300)
							return
						end

						if string.find(text, "a meteor shower is in progress") then
							context.setTimer(name, os.time() + 180)
							return
						end

						if string.find(text, "you need pollen") then
							context.setTimer(name, os.time() + 30)
							return
						end
						v155 = context.findMatch(toySelf.messages, text, true)

						if v155 then
							context.controls[toySelf.messages[v155]].Set(false)
							context.setTimer(name, nil)
							return
						end

						v156 = string.gsub(string.gsub(text, "%(%d+ royal jell", ""), "%(rank", "")
						v157 = string.match(v156, "%(([^)]+)%)")
						if not v157 then
							context.logger().warn(v156, color)
							return
						end
						v158 = string.gsub(v157, "s", "")
						v159 = nil
						v160 = nil
						v161, v162 = string.gsub(v158, ":", "")

						if v162 ~= 2 then
							if v162 ~= 1 then
								v163 = string.match(v158, "%d+")
							else
								v160, v163 = string.match(v158, "(%d+):(%d+)")
							end
						else
							v159, v160, v163 = string.match(v158, "(%d+):(%d+):(%d+)")
						end

						now2 = os.time()

						if v159 then
							now2 += tonumber(v159) * 3600
						end

						if v160 then
							now2 += tonumber(v160) * 60
						end

						if v163 then
							now2 += tonumber(v163)
						end

						context.setTimer(name, now2)
					else
						context.setTimer(name, nil)
						v164 = 0

						if not (name ~= "Sprout Summoner" or not context.cfg().sprouts.enabled) then
							for k in pairs(context.tracked().sprouts) do
								v164 += 1
							end
						end

						context.secureCall()(context.gameApi().Toys, context.localPlayer, toyObject)
						now3 = os.clock()

						while
							not (
								activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
								or not (os.clock() - now3 < 2)
							)
						do
							context.RunService.Heartbeat:Wait()
						end

						if
							name == "Snowbear"
							or name == "Robo Party Cake"
							or name == "Robo Pass Dispenser"
							or name == "Ant Pass Dispenser"
						then
							return true
						end

						if
							name == "Honey Wreath"
							or name == "Beesmas Feast"
							or name == "Honeyday Candles"
							or name == "Samovar"
							or name == "Stockings"
							or name == "Onett's Lid Art"
						then
							options = {
								ignoreflower = true,
								ignorefield = true,
								ignoreprio = true,
								origin = position2,
								range = 25,
								loot2 = true,
								loot = true,
							}

							now4 = os.clock()

							while not context.pickTarget()(options) and os.clock() - now4 < 4 do
								context.RunService.Heartbeat:Wait()
							end

							if name == "Stockings" then
								context.farmFor()(options, 1)
								task.wait(0.2)
							end

							v166 = context.farmFor()
							v167 = options
							v168 = name == "Beesmas Feast" and 10 or name == "Honeyday Candles" and 1
							v166(v167, v168 or name == "Samovar" and 16 or name == "Stockings" and 5 or 12)
							if name == "Honey Wreath" then
								return true
							end
						elseif name == "Honeystorm" then
							now8 = os.clock()
							context.setField()("Clover Field")
							context.tokenPriority().sprout["1472135114"] = true

							while os.clock() - now8 < 35 do
								if not context.RunService.Heartbeat:Wait() then
									break
								end

								ok5, result2 = pcall(function()
									context.goToField()()
									context.farmStep()({ loot = true, loot2 = true })
								end)

								if
									not ok5
									and not (
										result2 == "return" or string.find(result2, "invalid key to 'next'", 1, true)
									)
								then
									task.wait()
									context.logger().warn(result2)
									task.wait(1)
								end
							end

							if
								not (
									not context.cfg().autofarm.prioritytokens
									or context.cfg().autofarm.prioritytokens["1472135114"]
								)
							then
								context.tokenPriority().sprout["1472135114"] = nil
							end
						elseif name ~= "Snow Machine" then
							if name ~= "Sprout Summoner" or not context.cfg().sprouts.enabled then
								if string.find(name, "Instant Converter") then
									task.wait(1)
									return true
								end

								if string.find(name, "Memory Match") then
									minigameLayer = context.gameGui.MinigameLayer
									now5 = os.clock()

									while os.clock() - now5 < 2 do
										if minigameLayer.Visible then
											for _, child in ipairs(minigameLayer:GetChildren()) do
												GuiGrid = child:FindFirstChild("GuiGrid")

												if
													not (
														not GuiGrid
														or child.Position.Y.Scale == 1
														or not child:FindFirstChild("ChancesFrame")
														or child.ChancesFrame.CountLabel.Text == "0"
													)
												then
													for _, child2 in ipairs(GuiGrid:GetChildren()) do
														if child2:FindFirstChild("MemoryMatchGuiSlot") then
															context
																.memoryMatch()
																:Do(child, child2, child2:GetChildren())
															break
														end
													end
												end
											end
										end
									end
								elseif string.find(name, "Field Booster") then
									task.wait(1.5)
								elseif name ~= "Free Ant Pass Dispenser" then
									if name == "Free Robo Pass Dispenser" then
										context.inventory().time["Robo Pass"] = nil
									end
								else
									context.inventory().time["Ant Pass"] = nil
								end
							else
								v169 = function()
									local sproutCount = 0

									for k in pairs(context.tracked().sprouts) do
										sproutCount += 1
									end

									return sproutCount
								end

								now6 = os.clock()

								while v169() <= v164 and os.clock() - now6 < 2 do
									context.RunService.Heartbeat:Wait()
								end

								if v164 < v169() then
									error("return", 0)
								end
							end
						else
							now7 = os.clock()
							context.setField()("Blue Flower Field")
							context.tokenPriority().sprout["6087969886"] = true

							while os.clock() - now7 < 35 do
								if not context.RunService.Heartbeat:Wait() then
									break
								end

								ok4, result = pcall(function()
									context.goToField()()
									context.farmStep()({ loot = true })
								end)

								if
									not ok4
									and not (
										result == "return" or string.find(result, "invalid key to 'next'", 1, true)
									)
								then
									task.wait()
									context.logger().warn(result)
									task.wait(1)
								end
							end

							if
								not (
									not context.cfg().autofarm.prioritytokens
									or context.cfg().autofarm.prioritytokens["6087969886"]
								)
							then
								context.tokenPriority().sprout["6087969886"] = nil
							end
						end
					end
				end

				if name == "Glue Dispenser" then
					context.getHumanoid().Health = 0
					context.localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end

				return
			end
		end
	end
end
