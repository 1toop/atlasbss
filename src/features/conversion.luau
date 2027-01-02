return function(context)
	local shouldConvert
	local convertHoney
	shouldConvert = function(v124, v125)
		local bagFill = context.bagPercent()

		if
			not (
				not v124
				or not context.cfg().convert.convertHoney
				or not (
					not context.buffs().FestiveBlessing and not not (context.cfg().convert.convertHoneyAt <= bagFill)
				)
			)
		then
			local ok25 = not context.cache().Materials.coconut

			if not ok25 then
				local coconut = context.cache().Materials.coconut
				ok25 = not not (os.time() - coconut > 10)
			end

			if ok25 then
				local ok24 = not context.cache().Materials.microconverter

				if not ok24 then
					local microconverter = context.cache().Materials.microconverter
					ok24 = not not (os.time() - microconverter > 5)
				end

				if ok24 then
					if
						not (
							not context.cfg().beesmas.snowflake
							or not (
								not context.buffs().CoolBreeze
								and not not (context.cfg().beesmas.snowflakeAt <= bagFill)
							)
						)
					then
						local ok23 = not context.cache().Materials.snowflake

						if not ok23 then
							local snowflake = context.cache().Materials.snowflake
							ok23 = not not (os.time() - snowflake > 3)
						end

						if ok23 then
							if
								not (
									not context.currentField()
									or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
									or not context.inventory():Use("Snowflake", true)
								)
							then
								context.cache().Materials.snowflake = os.time()
								return
							end
						end
					end

					if not (not context.cfg().convert.coconut or not (context.cfg().convert.coconutAt <= bagFill)) then
						local ok22 = not context.cache().Materials.coconut

						if not ok22 then
							local coconut = context.cache().Materials.coconut
							ok22 = not not (os.time() - coconut > 10)
						end

						if ok22 then
							if
								not (
									not context.currentField()
									or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
									or not context.inventory():Use("Coconut", true)
								)
							then
								context.cache().Materials.coconut = os.time()
								return
							end
						end
					end
				end
			end
		end

		local ok19, coconut, ok18, microconverter, v127, ok15, whirligig, lastfullbag, character, ok16, whirligig2, lastfullbag2

		if not v124 then
			if
				not (
					not v124
					or not context.cfg().convert.convertHoney
					or not context.cfg().convert.instantToggle
					or not context.cfg().convert.instantType
					or not (
						not context.buffs().FestiveBlessing
						and not not (context.cfg().convert.convertHoneyAt <= bagFill)
					)
				)
			then
				ok19 = not context.cache().Materials.coconut

				if not ok19 then
					coconut = context.cache().Materials.coconut
					ok19 = not not (os.time() - coconut > 10)
				end

				if ok19 then
					ok18 = not context.cache().Materials.microconverter

					if not ok18 then
						microconverter = context.cache().Materials.microconverter
						ok18 = not not (os.time() - microconverter > 5)
					end

					if ok18 then
						v127 = context.instantConvert()
						if v127 then
							return shouldConvert(true)
						end

						if v127 == "continue" then
							return
						end
					end
				end
			end

			if
				not (
					not v125
					or not (
						bagFill > 0
						or not (
							not context.cfg().convert.convertHiveBalloon
							or not context.getHiveBalloon()
							or not context.cfg().convert.alwaysConvertBalloon
								and (not context.cfg().convert.convert6xBubbleBloat or not context.buffs().BubbleBloat or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8))
						)
					)
				)
			then
				return true
			end

			if not (not context.cfg().convert.convertHiveBalloon or not context.getHiveBalloon()) then
				local balloonPercent = context.buffs().Balloon and context.buffs().Balloon.Percent.Size.Y.Scale * 60
					or 0

				if balloonPercent <= context.cfg().convert.convertHiveBalloonAt then
					if
						not (
							not context.cfg().convert.resetWhenConverting
							or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
						)
					then
						context.getHumanoid().Health = 0
						context.localPlayer.CharacterAdded:Wait()
						task.wait(1)
						return true
					end

					if not (not v124 or not context.cfg().convert.autoHoneyMask) then
						local character2 = context.localPlayer.Character

						if not character2:FindFirstChild("Honey Mask") then
							context.equipAccessory("Honey Mask")
						end
					end

					if
						not (
							not v124
							or not context.cfg().convert.instantToggle
							or not context.cfg().convert.instantType
						)
					then
						if context.cfg().convert.instantType.Whirligig then
							ok15 = not context.cache().Materials.whirligig

							if not ok15 then
								whirligig = context.cache().Materials.whirligig
								ok15 = not not (os.time() - whirligig > 180)
							end

							if ok15 then
								if
									context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
									and context.inventory():Use("Whirligig")
								then
									context.cache().Materials.whirligig = os.time()
									task.wait(1)
								end
							end
						end
					end

					return true
				end
			end

			if
				not (
					not context.cfg().convert.convertHiveBalloon
					or not context.getHiveBalloon()
					or not (context.cfg().convert.convertHoneyAt <= bagFill)
				)
			then
				if not context.cfg().convert.convertField then
					if
						not (
							not context.cfg().convert.alwaysConvertBalloon
							and (
								not context.cfg().convert.convert6xBubbleBloat
								or not context.buffs().BubbleBloat
								or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
							)
						)
					then
						if context.cfg().convert.waitBeforeConverting then
							lastfullbag = context.state().lastfullbag
							if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
								return
							end
						end

						if
							not (
								not context.cfg().convert.resetWhenConverting
								or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
							)
						then
							context.getHumanoid().Health = 0
							context.localPlayer.CharacterAdded:Wait()
							task.wait(1)
							return true
						end

						if not (not v124 or not context.cfg().convert.autoHoneyMask) then
							character = context.localPlayer.Character

							if not character:FindFirstChild("Honey Mask") then
								context.equipAccessory("Honey Mask")
							end
						end

						if
							not (
								not v124
								or not context.cfg().convert.instantToggle
								or not context.cfg().convert.instantType
								or not context.cfg().convert.instantType.Whirligig
							)
						then
							ok16 = not context.cache().Materials.whirligig

							if not ok16 then
								whirligig2 = context.cache().Materials.whirligig
								ok16 = not not (os.time() - whirligig2 > 180)
							end

							if ok16 then
								if
									context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
									and context.inventory():Use("Whirligig")
								then
									context.cache().Materials.whirligig = os.time()
									task.wait(1)
								end
							end
						end

						return true
					end
				else
					local ok17 = not context.currentField()
						or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()

					if ok17 then
						if context.distanceTo(context.locations.Ace) < 20 then
							if
								not (
									not context.cfg().convert.alwaysConvertBalloon
									and (
										not context.cfg().convert.convert6xBubbleBloat
										or not context.buffs().BubbleBloat
										or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
									)
								)
							then
								if context.cfg().convert.waitBeforeConverting then
									lastfullbag = context.state().lastfullbag
									if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
										return
									end
								end

								if
									not (
										not context.cfg().convert.resetWhenConverting
										or not (
											context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
										)
									)
								then
									context.getHumanoid().Health = 0
									context.localPlayer.CharacterAdded:Wait()
									task.wait(1)
									return true
								end

								if not (not v124 or not context.cfg().convert.autoHoneyMask) then
									character = context.localPlayer.Character

									if not character:FindFirstChild("Honey Mask") then
										context.equipAccessory("Honey Mask")
									end
								end

								if
									not (
										not v124
										or not context.cfg().convert.instantToggle
										or not context.cfg().convert.instantType
										or not context.cfg().convert.instantType.Whirligig
									)
								then
									ok16 = not context.cache().Materials.whirligig

									if not ok16 then
										whirligig2 = context.cache().Materials.whirligig
										ok16 = not not (os.time() - whirligig2 > 180)
									end

									if ok16 then
										if
											context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true)
												> 9
											and context.inventory():Use("Whirligig")
										then
											context.cache().Materials.whirligig = os.time()
											task.wait(1)
										end
									end
								end

								return true
							end
						end
					elseif
						not (
							not context.cfg().convert.alwaysConvertBalloon
							and (
								not context.cfg().convert.convert6xBubbleBloat
								or not context.buffs().BubbleBloat
								or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
							)
						)
					then
						if context.cfg().convert.waitBeforeConverting then
							lastfullbag = context.state().lastfullbag
							if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
								return
							end
						end

						if
							not (
								not context.cfg().convert.resetWhenConverting
								or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
							)
						then
							context.getHumanoid().Health = 0
							context.localPlayer.CharacterAdded:Wait()
							task.wait(1)
							return true
						end

						if not (not v124 or not context.cfg().convert.autoHoneyMask) then
							character = context.localPlayer.Character

							if not character:FindFirstChild("Honey Mask") then
								context.equipAccessory("Honey Mask")
							end
						end

						if
							not (
								not v124
								or not context.cfg().convert.instantToggle
								or not context.cfg().convert.instantType
								or not context.cfg().convert.instantType.Whirligig
							)
						then
							ok16 = not context.cache().Materials.whirligig

							if not ok16 then
								whirligig2 = context.cache().Materials.whirligig
								ok16 = not not (os.time() - whirligig2 > 180)
							end

							if ok16 then
								if
									context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
									and context.inventory():Use("Whirligig")
								then
									context.cache().Materials.whirligig = os.time()
									task.wait(1)
								end
							end
						end

						return true
					end
				end
			end

			if
				not (
					not context.cfg().convert.convertHoney
					or not (
						not not (context.cfg().convert.convertHoneyAt <= bagFill)
						and not context.buffs().FestiveBlessing
					)
				)
			then
				if
					not context.cfg().convert.convertField
					or not (
						(
							not context.currentField()
							or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
						) and not (context.distanceTo(context.locations.Ace) < 20)
					)
				then
					if context.cfg().convert.waitBeforeConverting then
						lastfullbag2 = context.state().lastfullbag
						if os.clock() - lastfullbag2 < context.cfg().convert.timeToWait then
							return
						end
					end

					if
						not context.cfg().convert.resetWhenConverting
						or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
					then
						return true
					end
					context.getHumanoid().Health = 0
					context.localPlayer.CharacterAdded:Wait()
					task.wait(1)
					return
				end
			end

			return
		end

		local ok21 = not context.cache().Materials.coconut

		if not ok21 then
			local coconut2 = context.cache().Materials.coconut
			ok21 = not (os.time() - coconut2 < 10)
		end

		if ok21 then
			local ok20 = not context.cache().Materials.microconverter

			if not ok20 then
				local microconverter2 = context.cache().Materials.microconverter
				ok20 = not (os.time() - microconverter2 < 5)
			end

			if ok20 then
				if
					not context.buffs().FestiveBlessing
					and (
						not context.cfg().autofarm.autopopstar
						or not context.buffs()["Pop Star Aura"] and not context.buffs()["Tidal Surge"]
					)
				then
					if
						(not context.cfg().autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"])
						and (not context.cfg().autofarm.autogummystar or not context.buffs()["Gummy Star Aura"])
					then
						if
							not (
								not v124
								or not context.cfg().convert.convertHoney
								or not context.cfg().convert.instantToggle
								or not context.cfg().convert.instantType
								or not (
									not context.buffs().FestiveBlessing
									and not not (context.cfg().convert.convertHoneyAt <= bagFill)
								)
							)
						then
							ok19 = not context.cache().Materials.coconut

							if not ok19 then
								coconut = context.cache().Materials.coconut
								ok19 = not not (os.time() - coconut > 10)
							end

							if ok19 then
								ok18 = not context.cache().Materials.microconverter

								if not ok18 then
									microconverter = context.cache().Materials.microconverter
									ok18 = not not (os.time() - microconverter > 5)
								end

								if ok18 then
									v127 = context.instantConvert()
									if v127 then
										return shouldConvert(true)
									end

									if v127 == "continue" then
										return
									end
								end
							end
						end

						if
							not (
								not v125
								or not (
									bagFill > 0
									or not (
										not context.cfg().convert.convertHiveBalloon
										or not context.getHiveBalloon()
										or not context.cfg().convert.alwaysConvertBalloon
											and (not context.cfg().convert.convert6xBubbleBloat or not context.buffs().BubbleBloat or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8))
									)
								)
							)
						then
							return true
						end

						if not (not context.cfg().convert.convertHiveBalloon or not context.getHiveBalloon()) then
							if
								(context.buffs().Balloon and context.buffs().Balloon.Percent.Size.Y.Scale * 60 or 0)
								<= context.cfg().convert.convertHiveBalloonAt
							then
								if
									not (
										not context.cfg().convert.resetWhenConverting
										or not (
											context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
										)
									)
								then
									context.getHumanoid().Health = 0
									context.localPlayer.CharacterAdded:Wait()
									task.wait(1)
									return true
								end

								if not (not v124 or not context.cfg().convert.autoHoneyMask) then
									if not context.localPlayer.Character:FindFirstChild("Honey Mask") then
										context.equipAccessory("Honey Mask")
									end
								end

								if
									not (
										not v124
										or not context.cfg().convert.instantToggle
										or not context.cfg().convert.instantType
									)
								then
									if context.cfg().convert.instantType.Whirligig then
										ok15 = not context.cache().Materials.whirligig

										if not ok15 then
											whirligig = context.cache().Materials.whirligig
											ok15 = not not (os.time() - whirligig > 180)
										end

										if ok15 then
											if
												context.distanceTo(
														context.localPlayer.SpawnPos.Value.Position,
														true
													)
													> 9
												and context.inventory():Use("Whirligig")
											then
												context.cache().Materials.whirligig = os.time()
												task.wait(1)
											end
										end
									end
								end

								return true
							end
						end

						if
							not (
								not context.cfg().convert.convertHiveBalloon
								or not context.getHiveBalloon()
								or not (context.cfg().convert.convertHoneyAt <= bagFill)
							)
						then
							if not context.cfg().convert.convertField then
								if
									not (
										not context.cfg().convert.alwaysConvertBalloon
										and (
											not context.cfg().convert.convert6xBubbleBloat
											or not context.buffs().BubbleBloat
											or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
										)
									)
								then
									if context.cfg().convert.waitBeforeConverting then
										lastfullbag = context.state().lastfullbag
										if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
											return
										end
									end

									if
										not (
											not context.cfg().convert.resetWhenConverting
											or not (
												context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true)
												> 9
											)
										)
									then
										context.getHumanoid().Health = 0
										context.localPlayer.CharacterAdded:Wait()
										task.wait(1)
										return true
									end

									if not (not v124 or not context.cfg().convert.autoHoneyMask) then
										character = context.localPlayer.Character

										if not character:FindFirstChild("Honey Mask") then
											context.equipAccessory("Honey Mask")
										end
									end

									if
										not (
											not v124
											or not context.cfg().convert.instantToggle
											or not context.cfg().convert.instantType
											or not context.cfg().convert.instantType.Whirligig
										)
									then
										ok16 = not context.cache().Materials.whirligig

										if not ok16 then
											whirligig2 = context.cache().Materials.whirligig
											ok16 = not not (os.time() - whirligig2 > 180)
										end

										if ok16 then
											if
												context.distanceTo(
														context.localPlayer.SpawnPos.Value.Position,
														true
													)
													> 9
												and context.inventory():Use("Whirligig")
											then
												context.cache().Materials.whirligig = os.time()
												task.wait(1)
											end
										end
									end

									return true
								end
							elseif
								not context.currentField()
								or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
							then
								if context.distanceTo(context.locations.Ace) < 20 then
									if
										not (
											not context.cfg().convert.alwaysConvertBalloon
											and (
												not context.cfg().convert.convert6xBubbleBloat
												or not context.buffs().BubbleBloat
												or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
											)
										)
									then
										if context.cfg().convert.waitBeforeConverting then
											lastfullbag = context.state().lastfullbag
											if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
												return
											end
										end

										if
											not (
												not context.cfg().convert.resetWhenConverting
												or not (
													context.distanceTo(
														context.localPlayer.SpawnPos.Value.Position,
														true
													) > 9
												)
											)
										then
											context.getHumanoid().Health = 0
											context.localPlayer.CharacterAdded:Wait()
											task.wait(1)
											return true
										end

										if not (not v124 or not context.cfg().convert.autoHoneyMask) then
											character = context.localPlayer.Character

											if not character:FindFirstChild("Honey Mask") then
												context.equipAccessory("Honey Mask")
											end
										end

										if
											not (
												not v124
												or not context.cfg().convert.instantToggle
												or not context.cfg().convert.instantType
												or not context.cfg().convert.instantType.Whirligig
											)
										then
											ok16 = not context.cache().Materials.whirligig

											if not ok16 then
												whirligig2 = context.cache().Materials.whirligig
												ok16 = not not (os.time() - whirligig2 > 180)
											end

											if ok16 then
												if
													context.distanceTo(
															context.localPlayer.SpawnPos.Value.Position,
															true
														)
														> 9
													and context.inventory():Use("Whirligig")
												then
													context.cache().Materials.whirligig = os.time()
													task.wait(1)
												end
											end
										end

										return true
									end
								end
							elseif
								not (
									not context.cfg().convert.alwaysConvertBalloon
									and (
										not context.cfg().convert.convert6xBubbleBloat
										or not context.buffs().BubbleBloat
										or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
									)
								)
							then
								if context.cfg().convert.waitBeforeConverting then
									lastfullbag = context.state().lastfullbag
									if os.clock() - lastfullbag < context.cfg().convert.timeToWait then
										return
									end
								end

								if
									not (
										not context.cfg().convert.resetWhenConverting
										or not (
											context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9
										)
									)
								then
									context.getHumanoid().Health = 0
									context.localPlayer.CharacterAdded:Wait()
									task.wait(1)
									return true
								end

								if not (not v124 or not context.cfg().convert.autoHoneyMask) then
									if not context.localPlayer.Character:FindFirstChild("Honey Mask") then
										context.equipAccessory("Honey Mask")
									end
								end

								if
									not (
										not v124
										or not context.cfg().convert.instantToggle
										or not context.cfg().convert.instantType
										or not context.cfg().convert.instantType.Whirligig
									)
								then
									ok16 = not context.cache().Materials.whirligig

									if not ok16 then
										whirligig2 = context.cache().Materials.whirligig
										ok16 = not not (os.time() - whirligig2 > 180)
									end

									if ok16 then
										if
											context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true)
												> 9
											and context.inventory():Use("Whirligig")
										then
											context.cache().Materials.whirligig = os.time()
											task.wait(1)
										end
									end
								end

								return true
							end
						end

						if
							not (
								not context.cfg().convert.convertHoney
								or not (
									not not (context.cfg().convert.convertHoneyAt <= bagFill)
									and not context.buffs().FestiveBlessing
								)
							)
						then
							if
								not context.cfg().convert.convertField
								or not (
									(
										not context.currentField()
										or context.getFieldAt(context.getRootPart().Position)
											~= context.currentField()
									) and not (context.distanceTo(context.locations.Ace) < 20)
								)
							then
								if context.cfg().convert.waitBeforeConverting then
									lastfullbag2 = context.state().lastfullbag
									if os.clock() - lastfullbag2 < context.cfg().convert.timeToWait then
										return
									end
								end

								if
									not context.cfg().convert.resetWhenConverting
									or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
								then
									return true
								end
								context.getHumanoid().Health = 0
								context.localPlayer.CharacterAdded:Wait()
								task.wait(1)
								return
							end
						end

						return
					end
				end
			end
		end
	end

	convertHoney = function()
		local ok = not context.cfg().convert.convertHiveBalloon or not context.getHiveBalloon()

		if ok then
			context.logger().log("Converting honey")
		elseif not context.cfg().convert.alwaysConvertBalloon then
			if
				(context.buffs().Balloon and context.buffs().Balloon.Percent.Size.Y.Scale * 60 or 0)
					<= context.cfg().convert.convertHiveBalloonAt
				or not (
					not context.cfg().convert.convert6xBubbleBloat
					or not context.buffs().BubbleBloat
					or not (context.buffs().BubbleBloat.Size.Y.Scale > 0.8)
				)
			then
				context.logger().log("Converting hive balloon")
			else
				context.logger().log("Converting honey")
			end
		else
			context.logger().log("Converting hive balloon")
		end

		while
			not (
				not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
				or not shouldConvert(nil, true)
			)
		do
			if not context.RunService.Heartbeat:Wait() then
				break
			end
			local v124 = false

			local ok2, result = pcall(function()
				context.closePopups()

				if
					not (
						not context.cfg().toys.enabled
						or not context.cfg().boosters.enabled2
						or not context.cfg().boosters.allowed
					)
				then
					context.pickBoostedField(nil, true)
				end

				if context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
					context.goTo(
						context.localPlayer.SpawnPos.Value.Position
							+ Vector3.new(0, 0, context.cfg().vars.movement == "Tween" and 8 or 0),
						"Hive"
					)

					if
						not (
							context.cfg().vars.movement ~= "Tween"
							or not (context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9)
						)
					then
						context.getHumanoid():MoveTo(context.localPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, 8))
						task.wait(0.5)
					end
				end

				if
					not (
						not context.cfg().convert.convertHiveBalloon
						or not context.cfg().convert.useEnzymesBalloon
						or not context.getHiveBalloon()
					)
				then
					context.useItems({ Skip = true, Enzymes = true })
				end

				if not (not context.cfg().beesmas.coolbreeze or context.buffs().CoolBreeze) then
					local ok = not context.cache().Materials.snowflake

					if not ok then
						local snowflake = context.cache().Materials.snowflake
						ok = not not (os.time() - snowflake > 3)
					end

					if ok then
						if context.inventory():Use("Snowflake", true) then
							context.cache().Materials.snowflake = os.time()
						end
					end
				end

				context.reportStatus(2)
				local activateResult = context.input:pressActivateButton()

				if activateResult == "To Make Honey, Collect Pollen From Flower Fields" then
					v124 = true
				elseif activateResult == "Stop Making Honey" then
					if context.cfg().convert.festivegift then
						for k in pairs(context.tracked().tokens) do
							if
								not (
									(k.Name ~= true or k.Icon ~= "rbxassetid://2652424740")
										and (k.Name == true or k.FrontDecal.Texture ~= "rbxassetid://2652424740")
									or not ((context.localPlayer.SpawnPos.Value.Position - k.Position).magnitude < 25)
								)
							then
								context.farmFor({
									ignoreflower = true,
									ignorefield = true,
									ignoreprio = true,
									origin = context.localPlayer.SpawnPos.Value.Position,
									range = 25,
									loot2 = true,
									loot = true,
								}, 12)

								break
							end
						end
					end
				else
					context.secureCall()(
						context.gameApi().Hives,
						context.localPlayer,
						context.state().hive.Platform.Value
					)
					local now = os.clock()

					while
						not (context.input:pressActivateButton() == "Stop Making Honey" or not (os.clock() - now < 2))
					do
						context.RunService.Heartbeat:Wait()
					end

					if context.input:pressActivateButton() ~= "Stop Making Honey" then
						context.logger().warn("Failed to press convert button")
						context.logger().warn("Debug:", context.input:pressActivateButton())
					end
				end
			end)

			if not ok2 and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
				task.wait()
				context.logger().warn(result)
				task.wait(1)
				task.wait(1)
				context.reportStatus(2)
			elseif not v124 then
				task.wait(1)
				context.reportStatus(2)
			else
				break
			end
		end

		task.wait(5)
		context.state().conversions = context.state().conversions + 1
	end
	return shouldConvert, convertHoney
end
