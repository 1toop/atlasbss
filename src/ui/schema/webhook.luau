return function(context)
	do
		local webhook = context.controls.webhook
		local Webhook = webhook.AddFolder("Webhook")
		local webhookFolder = webhook.AddFolder("Webhook Settings", true)
		local graphFolder = webhook.AddFolder("Graph Settings")
		local dashboardFolder = webhook.AddFolder("Dashboard Settings")
		local webhook2 = context.cfg().webhook

		Webhook.AddSwitch("Enable Webhook", function(enabled)
			if not (not enabled or not webhook2.items or context.inventory().start) then
				pcall(context.discord.Items)
			end

			if not enabled or context.threads:Get("webhook") then
				if not enabled then
					context.threads:Cancel("webhook")
				end
			else
				context.threads:Add("webhook", function()
					while true do
						context.discord:SendHoney()
						task.wait(webhook2.interval * 60)
					end
				end)
			end
		end, "webhook", "enabled")

		local webhookUrlBox = nil

		webhookUrlBox = Webhook.AddTextBox("Webhook URL", function(url)
			if
				url == ""
				or not (
					not string.find(url, "discord.com/api/webhooks/")
					and not string.find(url, "discordapp.com/api/webhooks/")
				)
			then
				webhook2.url = url
				context.saveConfig()
			else
				webhookUrlBox.Set("")
				context.ui().Notify("Webhook", "Invalid webhook URL")
			end
		end, webhook2.url, true)

		webhookUrlBox.Set(webhook2.url)

		Webhook.AddSlider("Webhook Interval (minutes)", function(intervalMinutes)
			if context.threads:Get("webhook") then
				context.threads:Cancel("webhook")

				if webhook2.enabled then
					context.threads:Add("webhook", function()
						while task.wait(intervalMinutes * 60) do
							context.discord:SendHoney()
						end
					end)
				end
			end
		end, 1, 60, "webhook", "interval", { Left = true })

		Webhook.AddButton("Send Test", function()
			context.discord:SendHoney(true)
		end, 86)

		Webhook.Toggle(true)
		webhookFolder.AddSwitch("Send Balloon Pollen", nil, "webhook", "balloon")
		webhookFolder.AddSwitch("Send Nectars", nil, "webhook", "nectars")
		webhookFolder.AddSwitch("Send Planters", nil, "webhook", "planters")

		webhookFolder.AddSwitch("Send Items", function(n)
			if n and webhook2.enabled and not context.inventory().start then
				pcall(context.discord.Items)
			end
		end, "webhook", "items")

		webhookFolder.AddSwitch("Send Console", nil, "webhook", "console")

		webhookFolder.AddSwitch("Send Stickers", function(n)
			context.watchAlerts(n)
		end, "webhook", "stickers")

		webhookFolder.AddSwitch("Send Beequips", function(enabled)
			if not enabled or context.threads:Get("beequips") then
				if not enabled then
					context.threads:Cancel("beequips")
				end
			else
				context.threads:Add("beequips", function()
					local previousCache = context.gameApi():Cache()

					while task.wait(30) do
						if not (not webhook2.enabled or webhook2.url == "" or context.state().disconnect) then
							local currentCache = context.gameApi():Cache()
							local newBeequipLines = {}

							for _, beequipLocation in ipairs({ "Case", "Storage", "Inbox" }) do
								for _, beequip in ipairs(currentCache.Beequips[beequipLocation]) do
									if beequip.IDs then
										local alreadyKnown = nil

										for _, oldLocation in ipairs({ "Case", "Storage", "Inbox" }) do
											for _, oldBeequip in ipairs(previousCache.Beequips[oldLocation]) do
												if oldBeequip.IDs then
													local idsMatch = true

													for i, idPart in ipairs(beequip.IDs) do
														if idPart ~= oldBeequip.IDs[i] then
															idsMatch = false
															break
														end
													end

													if idsMatch then
														alreadyKnown = true
														break
													end
												end
											end

											if not alreadyKnown then
												continue
											end
											break
										end

										if not alreadyKnown then
											local resolvedBeequip = beequipLocation == "Case"
													and context.secureCall()(
														beequip.FetchBeequip,
														beequip,
														currentCache
													)
												or beequip
											table.insert(
												newBeequipLines,
												context.secureCall()(resolvedBeequip.GetTypeDef, resolvedBeequip).DisplayName
													.. " - "
													.. math.round(beequip.Q * 5 * 10) / 10
													.. " potential"
											)
										end
									end
								end
							end

							previousCache = currentCache

							if #newBeequipLines > 0 then
								context.discord.Send(
									"Collected Beequip(s)",
									table.concat(newBeequipLines, "\n") .. "\nTimestamp: <t:" .. os.time() .. ":R>"
								)
							end
						end
					end
				end)
			end
		end, "webhook", "beequips")

		webhookFolder.AddSwitch("Send Quest Done", function(n)
			if n then
				local n, z = pcall(function()
					local y = require(context.gameApi().Events).ClientCall

					if not isfunctionhooked(y) then
						local O

						O = hookfunction(y, function(...)
							local H = { ... }
							local G = H[1]

							if
								(G == "CompleteQuest" or G == "CompleteQuestFromPool")
								and context.state()
								and not context.state().disconnect
								and context.cfg().webhook.enabled
								and context.cfg().webhook.questdone2
								and context.cfg().webhook.url ~= ""
							then
								local threadId = context.nextThreadId()

								context.threads:Add(threadId, function()
									context.tokenFilter.ClientCall(G, H[2])
								end)
							end

							return O(...)
						end)

						context.tokenFilter.list[y] = true
					end
				end)

				if not n then
					context.ui().Notify("Send Quest Done", "Failed to hook function:\n" .. tostring(z))
				end
			end
		end, "webhook", "questdone2", { Hook = true })

		webhookFolder.AddSwitch("Send Digital Bee Drives", nil, "webhook", "drives")
		webhookFolder.AddSwitch("Send Dapper Bear Shop", nil, "webhook", "dappershop")
		webhookFolder.AddSwitch("Send Disconnect", nil, "webhook", "disconnect")

		webhookFolder.AddTextBox("Disconnect Ping ID", function(n)
			webhook2.disconnectid = n
			context.saveConfig()
		end, "webhook", "disconnectid")

		webhookFolder.Toggle(true, true)

		graphFolder.AddSwitch("Enabled", function(n)
			context.discord:GraphStart(n)
			context.watchAlerts(n)
		end, "webhook", "graph")

		graphFolder.AddSwitch("Natro Macro Branding", nil, "webhook", "natro")
		local graphUrlBox = nil

		graphUrlBox = graphFolder.AddTextBox("Webhook URL", function(graphurl)
			if
				graphurl == ""
				or not (
					not string.find(graphurl, "discord.com/api/webhooks/")
					and not string.find(graphurl, "discordapp.com/api/webhooks/")
				)
			then
				webhook2.graphurl = graphurl
				context.saveConfig()
			else
				graphUrlBox.Set("")
				context.ui().Notify("Webhook", "Invalid webhook URL")
			end
		end, webhook2.graphurl, true)

		graphUrlBox.Set(webhook2.graphurl)

		graphFolder.AddButton("Send Test", function()
			context.discord:SendGraph(true)
		end, 86)

		graphFolder.Toggle(true, true)

		dashboardFolder.AddSwitch("Enabled", function(enabled)
			context.discord:GraphStart(enabled)
			context.watchAlerts(enabled)

			if not (not enabled or context.inventory().start) then
				pcall(context.discord.Items)
			end

			if not enabled or context.threads:Get("dashboard") then
				if not enabled then
					context.threads:Cancel("dashboard")
				end
			else
				context.threads:Add("dashboard", function()
					while true do
						context.discord:SendDashboard()
						task.wait(240)
					end
				end)
			end
		end, "webhook", "dashboard")

		dashboardFolder.AddTextBox("API Key", function(n)
			webhook2.key = n
			context.saveConfig()
		end, webhook2.key, true)

		dashboardFolder.AddLabel("Made by rosegoldisntgay")

		dashboardFolder.AddButton("Copy Link", function()
			setclipboard("https://gumtune.net")
			context.ui().Notify("Dashboard", "Copied dashboard link to clipboard")
		end, 86)

		dashboardFolder.Toggle(true, true)
	end
end
