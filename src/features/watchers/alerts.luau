return function(context)
	return function(enable)
		if not (not enable or context.connections:Get("alert")) then
			context.connections:Add(
				"alert",
				context.localPlayer.PlayerGui.ScreenGui.Alerts.ChildAdded:Connect(function(child)
					context.RunService.Heartbeat:Wait()
					local text = child.Text

					if
						not (not context.state().disconnect and context.cfg().webhook.enabled)
						or not context.cfg().webhook.stickers
						or context.cfg().webhook.url == ""
						or not string.find(text, "Sticker")
						or not (
							not string.find(text, "Sticker Sprout")
							and not string.find(text, "Sticker Stacker")
							and not string.find(text, "Ticket (from Hidden Sticker)")
							and not string.find(text, "Badge")
							and not string.find(text, "Oh!")
							and not string.find(text, "🖨️")
						)
					then
						if not context.cfg().beesmas.gummybeacon or not string.find(text, "Sights set on") then
							local now, now2, text2, ticketAmount, stats, secondDiceField, time, firstDiceField

							if not context.cfg().autoquest.dupedtokens or not string.find(text, "Science Bear") then
								if string.find(text, "The dice boosted") then
									firstDiceField = context.findMatch(context.availableFields, text, true)

									if firstDiceField then
										context.cache().Materials.dice1field =
											{ field = firstDiceField, time = os.time() }
										context.saveConfig(true)
									end
								elseif not string.find(text, "...and") then
									if
										not (
											not context.cfg().webhook.graph and not context.cfg().webhook.dashboard
											or not string.find(text, " Tickets ")
											or not string.find(text, "+")
										)
									then
										now = os.clock()
										now2 = os.clock()
										text2 = text

										while not (not (os.clock() - now < 6) or not (os.clock() - now2 < 2)) do
											local heartbeat = context.RunService.Heartbeat
											if not heartbeat:Wait() then
												break
											end

											if child.Text ~= text2 then
												now2 = os.clock()
												text2 = child.Text
											end
										end

										ticketAmount = tonumber(string.match(child.Text, "%d+"))

										if ticketAmount then
											stats = context.discord.stats
											stats["Collected Tickets"] = stats["Collected Tickets"] + ticketAmount
										end
									end
								else
									secondDiceField = context.findMatch(context.availableFields, text, true)
									local ok = not secondDiceField or not context.cache().Materials.dice2field

									if ok then
										if secondDiceField then
											context.cache().Materials.dice2field =
												{ field1 = secondDiceField, time = os.time() }
											context.saveConfig(true)
										end
									else
										time = context.cache().Materials.dice2field.time
										ok = not (os.time() - time < 5)

										if ok then
											if secondDiceField then
												context.cache().Materials.dice2field =
													{ field1 = secondDiceField, time = os.time() }
												context.saveConfig(true)
											end
										else
											context.cache().Materials.dice2field.field2 = secondDiceField
											context.saveConfig(true)
										end
									end
								end
							elseif
								string.find(text, "I've managed to corrupt")
								or not (
									not string.find(text, "It seems I was able to corrupt")
									and not string.find(text, "Ah ha! My device is glitching out")
								)
							then
								local match = context.findMatch(context.availableFields, text, true)

								if match then
									context.tracked().corruptedfield = match
									task.wait(240)

									if context.tracked() then
										context.tracked().corruptedfield = nil
									end
								end
							elseif string.find(text, "The dice boosted") then
								firstDiceField = context.findMatch(context.availableFields, text, true)

								if firstDiceField then
									context.cache().Materials.dice1field = { field = firstDiceField, time = os.time() }
									context.saveConfig(true)
								end
							elseif not string.find(text, "...and") then
								if
									not (
										not context.cfg().webhook.graph and not context.cfg().webhook.dashboard
										or not string.find(text, " Tickets ")
										or not string.find(text, "+")
									)
								then
									now = os.clock()
									now2 = os.clock()
									text2 = text

									while not (not (os.clock() - now < 6) or not (os.clock() - now2 < 2)) do
										if not context.RunService.Heartbeat:Wait() then
											break
										end

										if child.Text ~= text2 then
											now2 = os.clock()
											text2 = child.Text
										end
									end

									ticketAmount = tonumber(string.match(child.Text, "%d+"))

									if ticketAmount then
										stats = context.discord.stats
										stats["Collected Tickets"] = stats["Collected Tickets"] + ticketAmount
									end
								end
							else
								secondDiceField = context.findMatch(context.availableFields, text, true)

								if not secondDiceField or not context.cache().Materials.dice2field then
									if secondDiceField then
										context.cache().Materials.dice2field =
											{ field1 = secondDiceField, time = os.time() }
										context.saveConfig(true)
									end
								else
									time = context.cache().Materials.dice2field.time

									if not (os.time() - time < 5) then
										if secondDiceField then
											context.cache().Materials.dice2field =
												{ field1 = secondDiceField, time = os.time() }
											context.saveConfig(true)
										end
									else
										context.cache().Materials.dice2field.field2 = secondDiceField
										context.saveConfig(true)
									end
								end
							end
						else
							local match = context.findMatch(context.availableFields, text, true)

							if match then
								context.tracked().gummybeacon = match
								task.wait(62)

								if not (not context.tracked() or context.tracked().gummybeacon ~= match) then
									context.tracked().gummybeacon = nil
								end
							end
						end
					else
						context.discord.Send(
							"Collected Sticker",
							string.gsub(string.gsub(text, "%(Sent To Sticker Inbox%)", ""), "%(from Sprout%)", "")
								.. "\nTimestamp: <t:"
								.. os.time()
								.. ":R>"
						)
					end
				end)
			)
		elseif not enable and not context.cfg().beesmas.gummybeacon and not context.cfg().autoquest.dupedtokens then
			if
				not context.cfg().boosters.enabled2
				and not context.cfg().webhook.stickers
				and not context.cfg().webhook.graph
				and not context.cfg().webhook.dashboard
			then
				context.connections:Cancel("alert")
			end
		end
	end
end
