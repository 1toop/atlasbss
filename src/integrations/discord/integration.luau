return function(context)
	local discord = context.discord
	local reportStatus
	discord.Send = function(title, message, showExecutor)
		httprequest({
			Method = "POST",
			Url = context.cfg().webhook.url,
			Headers = { ["Content-Type"] = "application/json" },
			Body = context.HttpService:JSONEncode({
				username = "Ratlas",
				avatar_url = context.getUrl("icon.png"),
				embeds = {
					{
						description = message,
						author = {
							name = title .. (showExecutor and identifyexecutor and " - " .. identifyexecutor() or ""),
							icon_url = context.getUrl("icon.png"),
						},
					},
				},
			}),
		}, "Failed to send webhook:")
	end

	discord.Split = function(payload, extraEmbeds, text, title)
		local charCount = 0
		local existingLength = 0

		for _, embed in ipairs(payload.embeds) do
			if embed.description then
				existingLength += #embed.description
			end
		end

		for _, embed in ipairs(payload.embeds) do
			for _, field in ipairs(embed.fields) do
				existingLength += #field.value
			end
		end

		local parts = text:split("\n")
		local embedIndex = #payload.embeds + 1
		local partIndex = 1
		local chunk = {}

		while partIndex <= #parts do
			if not (existingLength + charCount + #parts[partIndex] + 1 < 3800) then
				table.insert(extraEmbeds, {
					description = "```" .. table.concat(chunk, "\n") .. "```",
					author = { name = title, icon_url = context.getUrl("icon.png") },
				})

				return
			end

			table.insert(chunk, parts[partIndex])
			charCount += #parts[partIndex]
			partIndex += 1
		end

		if #chunk > 0 then
			payload.embeds[embedIndex] = {
				description = "```" .. table.concat(chunk, "\n") .. "```",
				author = { name = title, icon_url = context.getUrl("icon.png") },
			}
		end
	end

	discord.SendHoney = function(v121, isTest)
		if not context.cfg().webhook.enabled or context.cfg().webhook.url == "" or context.state().disconnect then
			return
		end
		local honeyStats = context.honeyStats().snapshot(os.clock())

		local statsPayload = {
			honey = math.floor(context.localPlayer.CoreStats.Honey.Value),
			pollen = math.floor(context.localPlayer.CoreStats.Pollen.Value),
			backpack = math.floor(context.localPlayer.CoreStats.Capacity.Value),
			honeypersec = context.localPlayer.PlayerGui.ScreenGui.MeterHUD.HoneyMeter.Bar.PerSecLabel.Text,
			pollenpersec = context.localPlayer.PlayerGui.ScreenGui.MeterHUD.PollenMeter.Bar.PerSecLabel.Text,
		}

		local identifyexecutor_ = identifyexecutor and identifyexecutor()
		local honeyImage = nil

		if
			not (
				not identifyexecutor_
				or not string.find(identifyexecutor_, "Delta")
					and not string.find(identifyexecutor_, "VegaX")
					and not string.find(identifyexecutor_, "Codex")
					and not string.find(identifyexecutor_, "Volt")
					and not string.find(identifyexecutor_, "Velocity")
					and not string.find(identifyexecutor_, "Swift")
			)
		then
			honeyImage = httprequest({
				Method = "POST",
				Url = context.getUrl("honey", true),
				Headers = { ["Content-Type"] = "application/json" },
				Body = context.HttpService:JSONEncode(statsPayload),
			}, "Failed to get honey image:")
		end

		local message =
			{ username = "Ratlas", avatar_url = context.getUrl("icon.png"), webhook = context.cfg().webhook.url }
		local embeds = {}
		local embed = {}
		local fields = {}
		local fieldHoneyPerHour =
			{ name = "Honey Per Hour:", value = context.formatNumber(honeyStats.perHour), inline = true }
		local fieldSessionHoney =
			{ name = "Session Honey:", value = context.formatNumber(honeyStats.sessionGain), inline = true }
		local fieldUptime = { name = "Uptime:", value = context.formatTime(honeyStats.elapsed), inline = true }
		local fieldLastHour =
			{ name = "Honey Last Hour:", value = context.formatNumber(honeyStats.lastHour), inline = true }
		fields[1] = fieldHoneyPerHour
		fields[2] = fieldSessionHoney
		fields[3] = fieldUptime
		fields[4] = fieldLastHour
		embed.fields = fields

		embed.author = {
			name = (isTest and "Webhook Test" or "Honey Update")
				.. (identifyexecutor_ and " - " .. identifyexecutor_ or ""),
			icon_url = context.getUrl("icon.png"),
		}

		embed.image = { url = "attachment://image.png" }
		embeds[1] = embed
		message.embeds = embeds
		local fields2 = message.embeds[1].fields
		local extraEmbeds = {}
		local response = nil

		if context.cfg().webhook.nectars then
			local nectarLines = {}
			local nectars = v121.emojis.nectars

			pcall(function()
				for k, nectarBuff in pairs(context.buffs().Nectar) do
					table.insert(
						nectarLines,
						(nectars[k] or k) .. " " .. context.formatTime(nectarBuff.Size.Y.Scale * 24 * 60 * 60)
					)
				end
			end)

			if #nectarLines > 0 then
				table.insert(fields2, { name = "Nectars:", value = table.concat(nectarLines, "\n"), inline = true })
			end
		end

		if context.cfg().webhook.planters then
			local planterLines = {}
			local emojis = v121.emojis
			local fields3 = emojis.fields
			local planters = emojis.planters
			local nectars = emojis.nectars

			pcall(function()
				for _, planter in ipairs(context.tracked().planters) do
					local planterLine = fields3[planter.field] or planter.field .. " "

					if context.cfg().planters.method == "Nectar" then
						for _, nectarName in ipairs({
							"Comforting",
							"Motivating",
							"Satisfying",
							"Refreshing",
							"Invigorating",
						}) do
							local field = planter.field

							if table.find(context.planterInfo[string.lower(nectarName)], field) then
								local nectarEmoji = nectars[nectarName]

								if nectarEmoji then
									planterLine ..= nectarEmoji
								end

								break
							end
						end
					end

					table.insert(
						planterLines,
						planterLine
							.. (planters[planter.name] or " " .. planter.name)
							.. " "
							.. context.planterTimeLeft(planter)
					)
				end
			end)

			if #planterLines > 0 then
				table.insert(fields2, { name = "Planters:", value = table.concat(planterLines, "\n"), inline = true })
			end
		end

		if context.cfg().webhook.balloon then
			local number = 0

			pcall(function()
				for n, n in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
					if n.BalloonRoot.Position.X == context.localPlayer.SpawnPos.Value.Position.X then
						number = tonumber((string.gsub(n.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", ""))) or 0
					end
				end
			end)

			table.insert(fields2, {
				name = "Balloon:",
				value = "Pollen: "
					.. (number and context.formatNumber(number) or "0")
					.. "\nBlessing: "
					.. (context.buffs().Balloon and context.buffs().Balloon.Text.Text or "x0"),
				inline = true,
			})
		end

		if context.cfg().webhook.drives then
			local driveLines = {}
			local drives = v121.emojis.drives

			pcall(function()
				for k, driveCount in pairs(context.gameApi():Cache({ "MiscInfo", "DBDrives", "Counts" })) do
					table.insert(driveLines, drives[k] .. " x" .. (driveCount > 500 and 500 or driveCount))
				end
			end)

			if #driveLines > 0 then
				table.insert(fields2, { name = "Drives:", value = table.concat(driveLines, "\n"), inline = true })
			end
		end

		if not context.mobCooldown(context.monsterSpawners().StumpSnail) then
			local ok, result = pcall(function()
				for k in pairs(context.tracked().stumpsnail) do
					local Target = k:FindFirstChild("Target")
					if not Target then
						continue
					end

					if not Target.Value then
						continue
					end

					if Target.Value.Name ~= context.localPlayer.Name then
						continue
					end
					return context.formatNumber(k.Humanoid.Health)
				end
			end)

			if not (not ok or not result) then
				table.insert(fields2, { name = "Stump Snail:", value = result, inline = true })
			end
		end

		if context.cfg().webhook.dappershop then
			local shopLines = {}
			local nextUpdate = nil
			local bq = v121.emojis.bq

			pcall(function()
				for k, shopItem in pairs(context.secureCall()(context.gameApi().CyclingShopTools.GetCache)) do
					if string.match(k, "%d") == "1" then
						nextUpdate = shopItem.NextUpdate
					end

					local displayName = shopItem.DisplayName
					local quality = shopItem.Packs[1].Quality
					local qualityEmoji = bq[displayName]
					shopLines[tonumber(string.match(k, "%d"))] = (qualityEmoji and qualityEmoji .. " " or "")
						.. displayName
						.. " - "
						.. math.round(quality * 5 * 10) / 10
						.. " potential"
				end
			end)

			if #shopLines > 0 then
				table.insert(fields2, {
					name = "Dapper Shop:",
					value = nextUpdate and "Resets in <t:" .. nextUpdate .. ":R>\n" .. table.concat(shopLines, "\n")
						or table.concat(shopLines, "\n"),
					inline = true,
				})
			end
		end

		if #fields2 == 5 or #fields2 == 8 then
			table.insert(fields2, { name = utf8.char(8203), value = utf8.char(8203), inline = true })
		end

		if context.cfg().webhook.items then
			local ok, result = pcall(function()
				local itemsText = v121.Items(true)

				if not itemsText or not (#itemsText > 1000) then
					if itemsText then
						table.insert(fields2, { name = "Items:", value = "```" .. itemsText .. "```", inline = false })
					end
				else
					discord.Split(message, extraEmbeds, itemsText, "Items")
				end
			end)

			if not ok then
				task.wait()
				context.logger().warn(result)
			end
		end

		local ok, result = pcall(function()
			if not honeyImage then
				for k, payloadValue in pairs(statsPayload) do
					message[k] = payloadValue
				end

				response = http_request({
					Method = "POST",
					Url = context.getUrl("honey/message", true),
					Headers = { ["Content-Type"] = "application/json" },
					Body = context.HttpService:JSONEncode(message),
				})
			else
				local bodyTail = "\n"
					.. [[--boundary
Content-Disposition: form-data; name="file[0]"; filename="image.png"
]]
					.. "Content-Type: image/png\n\n"
					.. honeyImage
					.. "\n--boundary--"

				response = http_request({
					Method = "POST",
					Url = context.cfg().webhook.url,
					Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
					Body = [[--boundary
Content-Disposition: form-data; name="payload_json"

]] .. context.HttpService:JSONEncode({
						username = message.username,
						avatar_url = message.avatar_url,
						embeds = message.embeds,
					}) .. bodyTail,
				})
			end

			if not response.Success or not (response.StatusCode == 200 or response.StatusCode == 204) then
				response = httprequest({
					Method = "POST",
					Url = context.cfg().webhook.url,
					Headers = { ["Content-Type"] = "application/json" },
					Body = context.HttpService:JSONEncode({
						username = message.username,
						avatar_url = message.avatar_url,
						embeds = message.embeds,
					}),
				}, "Failed to send webhook:")
			end

			if response then
				for _, extraEmbed in ipairs(extraEmbeds) do
					httprequest({
						Method = "POST",
						Url = context.cfg().webhook.url,
						Headers = { ["Content-Type"] = "application/json" },
						Body = context.HttpService:JSONEncode({
							username = message.username,
							avatar_url = message.avatar_url,
							embeds = { extraEmbed },
						}),
					}, "Failed to send webhook2:")
				end
			end
		end)

		if not ok then
			task.wait()
			context.logger().warn(result)
		end
	end

	discord.SendGraph = function(v121, isTest)
		if
			not (
				not context.state().disconnect
				and not (
					(not context.cfg().webhook.graph or context.cfg().webhook.graphurl == "")
					and (not context.cfg().webhook.dashboard or context.cfg().webhook.key == "")
				)
			)
		then
			return
		end
		local graph = v121.graph
		local value = context.localPlayer.CoreStats.Honey.Value

		if not graph.honey_values["0"] then
			graph.honey_values["0"] = value
		end

		if not graph.status_changes["0"] then
			graph.status_changes["0"] = 3
		end

		local honeyStats = context.honeyStats().snapshot(os.clock())
		local sessionSeconds = math.max(1, math.floor(honeyStats.elapsed))
		local sessionHoney = honeyStats.sessionGain
		local periodHoney = math.max(0, sessionHoney - (v121.hourStartSessionGain or sessionHoney))
		local improved = periodHoney > (context.state().honey_earned or 0)
		local previousAverage = context.state().honey_average
		local averageDelta = previousAverage and honeyStats.perHour - previousAverage or 0
		local changeText = "(+0%)"
		if previousAverage and previousAverage ~= 0 and averageDelta ~= 0 then
			local percent = math.floor(averageDelta * 100 / math.abs(previousAverage))
			changeText = averageDelta > 0 and "(+" .. percent .. "%)" or "(" .. percent .. "%)"
		end
		context.state().honey_earned = periodHoney
		context.state().honey_average = honeyStats.perHour
		local planterList = {}

		for _, planter in ipairs(context.tracked().planters) do
			local nectarType = nil

			for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
				local field = planter.field
				if table.find(context.planterInfo[string.lower(nectarName)], field) then
					nectarType = nectarName
					break
				end
			end

			table.insert(planterList, {
				name = planter.name,
				field = planter.field,
				nectar = nectarType or "Unknown",
				time = string.gsub(context.planterTimeLeft(planter, nil, context.cfg().webhook.natro), " left", ""),
			})
		end

		local payload = {
			time = os.time(),
			status_changes = graph.status_changes,
			hidebranding = context.cfg().webhook.natro,
			honey_12h = graph.honey_12h,
			honey_values = graph.honey_values,
			backpack_values = graph.backpack_values,
			static_buff_values = graph.static_buff_values,
			buff_values = graph.buff_values,
			gatherTime = graph.gatherTime,
			convertTime = graph.convertTime,
			otherTime = graph.otherTime,
			hourGatherTime = graph.hourGatherTime,
			hourConvertTime = graph.hourConvertTime,
			hourOtherTime = graph.hourOtherTime,
			session_total = sessionHoney,
			session_time = sessionSeconds,
			hour_increase = improved,
			honey_change = changeText,
			honey_earned = context.state().honey_earned,
			honey_average = context.state().honey_average,
			statsold = discord.statsold,
			stats = discord.stats,
			planters = planterList,
		}

		local passive = "popstar"

		for _, starName in ipairs({ "scorchingstar", "gummystar" }) do
			if passive == "popstar" then
				for _, starValue in pairs(payload.buff_values[starName]) do
					if starValue > 0 then
						passive = starName
						break
					end
				end
			end
		end

		if passive ~= "scorchingstar" then
			if passive ~= "gummystar" then
				payload.buff_values.scorchingstar = nil
				payload.buff_values.gummystar = nil
			else
				payload.buff_values.popstar = nil
				payload.buff_values.scorchingstar = nil
			end
		else
			payload.buff_values.popstar = nil
			payload.buff_values.gummystar = nil
		end

		payload.passive = passive
		local statusTimes = {}

		for k in pairs(payload.status_changes) do
			table.insert(statusTimes, tonumber(k))
		end

		table.sort(statusTimes)

		for i, statusTime in ipairs(statusTimes) do
			local status = payload.status_changes[tostring(statusTime)]
			local nextTime = statusTimes[i + 1] or 3600

			if status ~= 1 then
				if status ~= 2 then
					payload.hourOtherTime = payload.hourOtherTime + (nextTime - statusTime)
					payload.otherTime = payload.otherTime + (nextTime - statusTime)
				else
					payload.hourConvertTime = payload.hourConvertTime + (nextTime - statusTime)
					payload.convertTime = payload.convertTime + (nextTime - statusTime)
				end
			else
				payload.hourGatherTime = payload.hourGatherTime + (nextTime - statusTime)
				payload.gatherTime = payload.gatherTime + (nextTime - statusTime)
			end
		end

		if not isTest then
			graph.hourGatherTime = payload.hourGatherTime
			graph.hourConvertTime = payload.hourConvertTime
			graph.hourOtherTime = payload.hourOtherTime
			graph.gatherTime = payload.gatherTime
			graph.convertTime = payload.convertTime
			graph.otherTime = payload.otherTime
		end

		if not (not context.cfg().webhook.dashboard or context.cfg().webhook.key == "") then
			local ok, result = pcall(function()
				local copy = context.deepCopy(payload)
				copy.roblox_account_id = tostring(context.localPlayer.UserId)
				copy.hidebranding = nil

				if not copy.statsold then
					copy.statsold = discord.stats
				end

				local hasField

				for k in pairs(graph.field) do
					hasField = true
					break
				end

				if hasField then
					copy.field = graph.field
				end

				for _, buffName in ipairs({
					"balloonpollen",
					"fieldcorruption",
					"flameheat",
					"precision",
					"precisemark",
				}) do
					copy.buff_values[buffName] = graph.buff_values2[buffName]
				end

				for k, buffValue in pairs(copy.buff_values) do
					local hasValue = nil

					for k2, sampleValue in pairs(buffValue) do
						if sampleValue ~= 0 then
							hasValue = true
						else
							buffValue[k2] = nil
						end
					end

					if not hasValue then
						copy.buff_values[k] = nil
					end
				end

				httprequest({
					Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
					Method = "POST",
					Url = "https://api.gumtune.net/graph",
					Body = context.HttpService:JSONEncode(copy),
				}, "Failed to send graph to dashboard:")
			end)

			if not ok then
				task.wait()
				context.logger().warn(result)
			end
		end

		if not (not context.cfg().webhook.graph or context.cfg().webhook.graphurl == "") then
			local identifyexecutor_ = identifyexecutor and identifyexecutor()
			local graphImage = nil

			if
				not (
					not identifyexecutor_
					or not string.find(identifyexecutor_, "Delta")
						and not string.find(identifyexecutor_, "VegaX")
						and not string.find(identifyexecutor_, "Codex")
						and not string.find(identifyexecutor_, "Volt")
						and not string.find(identifyexecutor_, "Velocity")
						and not string.find(identifyexecutor_, "Swift")
				)
			then
				graphImage = httprequest({
					Method = "POST",
					Url = context.getUrl("graph", true),
					Headers = { ["Content-Type"] = "application/json" },
					Body = context.HttpService:JSONEncode(payload),
				}, "Failed to get graph image:")
			end

			local message = {
				username = "Ratlas",
				avatar_url = context.getUrl("icon.png"),
				webhook = context.cfg().webhook.graphurl,
				embeds = {
					{
						author = {
							name = (isTest and "Webhook Test" or "Ratlas")
								.. (identifyexecutor_ and " - " .. identifyexecutor_ or ""),
							icon_url = context.getUrl("icon.png"),
						},
						image = { url = "attachment://image.png" },
					},
				},
			}

			if not graphImage then
				for k, fieldValue in pairs(payload) do
					message[k] = fieldValue
				end

				httprequest({
					Method = "POST",
					Url = context.getUrl("graph/message", true),
					Headers = { ["Content-Type"] = "application/json" },
					Body = context.HttpService:JSONEncode(message),
				}, "Failed to send graph:")
			else
				httprequest({
					Method = "POST",
					Url = context.cfg().webhook.graphurl,
					Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
					Body = [[--boundary
Content-Disposition: form-data; name="payload_json"

]] .. context.HttpService:JSONEncode({
						username = message.username,
						avatar_url = message.avatar_url,
						embeds = message.embeds,
					}) .. "\n" .. [[--boundary
Content-Disposition: form-data; name="file[0]"; filename="image.png"
]] .. "Content-Type: image/png\n\n" .. graphImage .. "\n--boundary--",
				}, "Failed to send graph:")
			end
		end

		if isTest then
			if not payload.buff_values.scorchingstar then
				payload.buff_values.scorchingstar = {}
			end

			if not payload.buff_values.gummystar then
				payload.buff_values.gummystar = {}
			end

			if not payload.buff_values.popstar then
				payload.buff_values.popstar = {}
			end

			context.state().honey_earned = nil
			context.state().honey_average = nil
		end
	end

	discord.GraphStart = function(v121, enabled)
		if not enabled or context.threads:Get("webhookgraph") then
			if not enabled then
				context.threads:Cancel("webhookgraph")
			end
		else
			v121.graph = context.deepCopy(v121.default_graph)

			context.threads:Add("webhookgraph", function()
				v121.hourstart = os.time()
				v121.hourStartSessionGain = context.honeyStats().snapshot(os.clock()).sessionGain
				local lastBucket = -1

				while true do
					local hourstart = v121.hourstart
					local elapsedSeconds = os.time() - hourstart
					local elapsedMinutes = math.floor(elapsedSeconds / 60)
					local graph = v121.graph
					local value = context.localPlayer.CoreStats.Honey.Value
					local pollenPercent = math.floor(
						context.localPlayer.CoreStats.Pollen.Value / context.localPlayer.CoreStats.Capacity.Value * 100
					)

					if pollenPercent > 100 then
						pollenPercent = 100
					end

					graph.honey_values[tostring(elapsedMinutes)] = value
					graph.backpack_values[tostring(elapsedSeconds)] = pollenPercent
					local bucket = math.floor(elapsedMinutes / 4)

					if math.floor(lastBucket / 4) < bucket then
						lastBucket = elapsedMinutes

						for i = 1, 180 do
							local honey12h = graph.honey_12h
							graph.honey_12h[tostring(i - 1)] = honey12h[tostring(i)]
						end
					end

					graph.honey_12h["180"] = value
					local bucketKey = tostring(math.floor(elapsedSeconds / 6))

					for k, buffValue in pairs(graph.buff_values) do
						local buffTile = context.buffs().Graph[k]
						if not buffTile then
							buffValue[bucketKey] = 0
							continue
						end
						local tonumber_ = tonumber
						local buffText = string.gsub(buffTile.Text, "x", "")
						buffValue[bucketKey] = tonumber_(buffText) or 1
					end

					for k, buffValues in pairs(graph.buff_values2) do
						local buffTile = context.buffs().Graph[k]
						if not buffTile then
							buffValues[bucketKey] = 0
							continue
						end
						local tonumber_ = tonumber
						local buffText = string.gsub(buffTile.Text, "x", "")
						buffValues[bucketKey] = tonumber_(buffText) or 1
					end

					pcall(function()
						local n = context.secureCall()(context.gameApi().BuffTile, "Field Corruption")
						graph.buff_values2.fieldcorruption[bucketKey] = n
								and math.floor((n.Mods[1].MinValue + n.Mods[1].ValuePerStack * (n.Combo - 1)) * 1000) / 10
							or nil

						for n, n in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
							if n.BalloonRoot.Position.X == context.localPlayer.SpawnPos.Value.Position.X then
								graph.buff_values2.balloonpollen[bucketKey] = tonumber(
									(string.gsub(n.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", ""))
								) or nil
							end
						end
					end)

					for _, buffName in ipairs({ "clock", "blessing", "bloat", "tideblessing", "mondo" }) do
						local buffTile = context.buffs().Graph[buffName]
						local staticBuffValues = graph.static_buff_values
						local buffNumber = buffTile

						if buffNumber then
							local tonumber_ = tonumber
							local buffText = string.gsub(buffTile.Text, "x", "")
							buffNumber = tonumber_(buffText)
						end

						staticBuffValues[buffName] = buffNumber or 0
					end

					for _, nectarName in ipairs({
						"Comforting",
						"Motivating",
						"Satisfying",
						"Refreshing",
						"Invigorating",
					}) do
						local nectarBuff = context.buffs().Nectar[nectarName]
						graph.static_buff_values[string.lower(nectarName)] = nectarBuff
								and math.floor(nectarBuff.Size.Y.Scale * 100)
							or 0
					end

					if not (elapsedMinutes > 59) then
						task.wait(1)
						continue
					end
					local periodEndSessionGain = context.honeyStats().snapshot(os.clock()).sessionGain
					v121:SendGraph()
					v121.hourstart = os.time()
					v121.hourStartSessionGain = periodEndSessionGain
					v121.statsold = {}
					lastBucket = -1

					for k, stat in pairs(discord.stats) do
						v121.statsold[k] = stat
					end

					local copy = context.deepCopy(v121.default_graph)
					copy.honey_12h = graph.honey_12h
					copy.gatherTime = graph.gatherTime
					copy.convertTime = graph.convertTime
					copy.otherTime = graph.otherTime
					v121.graph = copy
				end
			end)
		end
	end

	discord.SendDashboard = function()
		if context.cfg().webhook.key == "" or context.state().disconnect then
			return
		end

		local ok, result = pcall(function()
			local response = http_request({
				Method = "GET",
				Url = "https://api.gumtune.net/accounts/" .. tostring(context.localPlayer.UserId),
				Headers = { ["X-API-Key"] = context.cfg().webhook.key },
			})

			if not (not response.Success or not (response.StatusCode == 200 or response.StatusCode == 204)) then
				return true
			end

			if
				not httprequest({
					Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
					Method = "POST",
					Url = "https://api.gumtune.net/accounts",
					Body = context.HttpService:JSONEncode({
						roblox_account_id = tostring(context.localPlayer.UserId),
						roblox_account_name = context.localPlayer.Name,
					}),
				}, "Failed to create account in dashboard:")
			then
				return
			end

			return true
		end)

		if not ok then
			task.wait()
			context.logger().warn(result)
		end

		if not result then
			return
		end

		local ok2, result2 = pcall(function()
			local honeyStats = context.honeyStats().snapshot(os.clock())

			local payload = {
				dapper_bear_shop = { items = {} },
				roblox_account_id = tostring(context.localPlayer.UserId),
				honey = context.localPlayer.CoreStats.Honey.Value,
				honey_per_hour = math.floor(honeyStats.perHour),
				macro_uptime_seconds = math.floor(honeyStats.elapsed),
				planter_states = {},
				badges = {},
			}

			for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
				local nectarBuff = context.buffs().Nectar[nectarName]
				payload["nectar_" .. string.lower(nectarName) .. "_seconds"] = nectarBuff
						and math.floor(nectarBuff.Size.Y.Scale * 24 * 60 * 60)
					or 0
			end

			for _, planter in ipairs(context.tracked().planters) do
				local timeLeft = nil
				local rewardPending = nil

				if context.cfg().planters.rewards.enabled then
					local swirledInfo = context.planterInfo.swirled[planter.name]

					if not (not swirledInfo or swirledInfo.field ~= planter.field) then
						local swirled = context.planterInfo.timers.swirled
						swirled = swirled and swirled[planter.name]

						if not swirled or swirledInfo.cooldown < os.time() - swirled then
							rewardPending = true
						end
					end

					if not rewardPending then
						local causticInfo = context.planterInfo.caustic[planter.name]

						if not (not causticInfo or causticInfo.field ~= planter.field) then
							local caustic = context.planterInfo.timers.caustic
							caustic = caustic and caustic[planter.name]

							if not caustic or causticInfo.cooldown < os.time() - caustic then
								rewardPending = true
							end
						end
					end
				end

				if
					not (
						not context.cfg().autoquest.enabled
						or not context.cfg().autoquest.planters
						or not context.planterInfo.data
					)
				then
					for _, questEntry in ipairs(context.planterInfo.data) do
						if
							not (
								(
									questEntry.Type ~= "Planter Items"
									or not context.isPlanterItemConflict(planter.name, planter.field, questEntry.Item)
								)
								and (
									questEntry.Type ~= "Planter Tokens"
									or not (not questEntry.Field or questEntry.Field == planter.field)
								)
							)
						then
							rewardPending = true
						end
					end
				end

				if
					not rewardPending
					and not (
						context.cfg().planters.method ~= "Nectar"
						or not context.cfg().planters.nectar.harvestaftertime
						or not context.planterInfo[planter.name]
					)
				then
					local hoursLeft = context.cfg().planters.nectar.timetoharvest
						- planter.percent.Value * context.planterInfo[planter.name]

					if not (hoursLeft < 0) then
						timeLeft = hoursLeft * 3600
					else
						timeLeft = 0
					end
				elseif
					not rewardPending
					and not (context.cfg().planters.method ~= "Cycles" or not context.cfg().planters.cycles.lastcycle)
				then
					local cycleCfg = context.cfg().planters.cycles["cycle" .. context.cfg().planters.cycles.lastcycle]

					if not (not cycleCfg.harvestaftertime or not context.cfg().planters.cycles.started) then
						local started = context.cfg().planters.cycles.started
						timeLeft = cycleCfg.timetoharvest * 3600 - (os.time() - started)

						if timeLeft < 0 then
							timeLeft = 0
						end
					end
				end

				if not timeLeft then
					table.insert(payload.planter_states, {
						field = planter.field,
						name = planter.name,
						percent_complete = math.floor(planter.percent.Value * 100),
					})
				else
					table.insert(
						payload.planter_states,
						{ field = planter.field, name = planter.name, time_left_seconds = math.floor(timeLeft) }
					)
				end
			end

			local playerCache = context.gameApi():Cache()
			local amulets = {}
			local hasAmulets = nil

			for k, amulet in pairs(playerCache.Amulets) do
				local passives = {}
				local stats = {}
				hasAmulets = true
				local modIndex = 1

				for match in string.gmatch(context.secureCall()(context.gameApi().Amulets, amulet), "[^\r\n]+") do
					if not string.find(match, "Passive:") then
						local amuletMod = amulet.Mods[modIndex]
						modIndex += 1
						local isPercent = string.find(match, "%", 1, true) ~= nil
						local modifier = "+"
						local value = amuletMod.Value

						if not (not isPercent or not string.find(match, "%-%d")) then
							if value < 1 then
								value = 1 - value
							end

							modifier = "-%"
							value *= 100
						elseif not isPercent then
							if amuletMod.Op == "Mul" then
								modifier = "x"
							end
						else
							if value > 1 then
								value -= 1
							end

							modifier = "+%"
							value *= 100
						end

						table.insert(stats, {
							name = string.match(match, "%s(.+)"),
							value = math.round(value * 1000) / 1000,
							modifier = modifier,
						})
					else
						table.insert(passives, string.match(match, "Passive:%s(.+)"))
					end
				end

				amulets[string.gsub(string.lower(k), " ", "_")] = {
					tier = string.find(amulet.Type, "Silver") and "Silver"
						or string.find(amulet.Type, "Gold") and "Gold"
						or string.find(amulet.Type, "Diamond") and "Diamond"
						or string.find(amulet.Type, "Supreme") and "Supreme"
						or "Bronze",
					passives = passives,
					stats = stats,
				}
			end

			if hasAmulets then
				payload.amulets = amulets
			end

			local badgeSets = context.secureCall()(context.gameApi().Badges.GetSets)

			if badgeSets then
				local tierNames = { "Cadet", "Hotshot", "Ace", "Master", "Grandmaster" }

				for k in pairs(badgeSets) do
					local setData = context.secureCall()(context.gameApi().Badges.GetSetData, k, playerCache)

					table.insert(payload.badges, {
						name = k,
						tier = setData.LastTier and tierNames[setData.LastTier] or "Junior",
						value = math.floor(setData.CurrentAmount),
						goal = setData.GoalAmount,
					})
				end
			end

			local beequips = { case = {}, storage = {}, inbox = {} }
			local hasBeequips = nil

			for _, category in ipairs({ "Case", "Storage", "Inbox" }) do
				for _, beequipSlot in ipairs(playerCache.Beequips[category]) do
					local beequip = category == "Case"
							and context.secureCall()(beequipSlot.FetchBeequip, beequipSlot, playerCache)
						or beequipSlot
					local typeDef = context.secureCall()(beequip.GetTypeDef, beequip)
					hasBeequips = true
					local mods, hiveMods, abilities = context.secureCall()(beequip.GenerateModifiers, beequip)
					local waxes = {}
					local stats = {}
					local potential = math.round(beequip.Q * 5 * 1000) / 1000

					if beequip.W then
						for _, waxEntry in ipairs(beequip.W) do
							table.insert(waxes, {
								wax_type = context.secureCall()(context.gameApi().WaxTypes, waxEntry[1]).Name .. " Wax",
								success = waxEntry[2],
							})
						end
					end

					for _, mod in pairs(mods) do
						local statDef = context.secureCall()(context.gameApi().BeeStatMods, mod.Stat)
						local modText = context.secureCall()(statDef.Desc, mod)
						local isPercent = string.find(modText, "%", 1, true) ~= nil
						local value = mod.Value
						local modifier = "+"

						if not (not isPercent or not string.find(modText, "%-%d")) then
							if value < 1 then
								value = 1 - value
							end

							modifier = "-%"
							value *= 100
						elseif not isPercent then
							if statDef.Op == "Mul" then
								modifier = "x"
							end
						else
							if value > 1 then
								value -= 1
							end

							modifier = "+%"
							value *= 100
						end

						table.insert(stats, {
							stat_name = string.match(modText, "%s(.+)"),
							value = math.round(value * 1000) / 1000,
							modifier = modifier,
						})
					end

					for _, ability in ipairs(abilities) do
						table.insert(stats, { stat_name = "+Ability: " .. ability[1], value = 0, modifier = "+" })
					end

					if hiveMods then
						for _, hiveMod in ipairs(hiveMods) do
							local modText = context.secureCall()(context.gameApi().StatModifiers, hiveMod)
							local isPercent = string.find(modText, "%", 1, true) ~= nil
							local value = hiveMod.Value
							local modifier = "+"

							if not (not isPercent or not string.find(modText, "%-%d")) then
								if value < 1 then
									value = 1 - value
								end

								modifier = "-%"
								value *= 100
							elseif not isPercent then
								if hiveMod.Op == "Mul" then
									modifier = "x"
								end
							else
								if value > 1 then
									value -= 1
								end

								modifier = "+%"
								value *= 100
							end

							table.insert(stats, {
								hive_bonus = true,
								stat_name = string.match(modText, "%s(.+)"),
								value = math.round(value * 1000) / 1000,
								modifier = modifier,
							})
						end
					end

					table.insert(beequips[category:lower()], {
						name = typeDef.DisplayName,
						level = typeDef.Requirements.Lvl or 1,
						limit = typeDef.EquipLimit or 1,
						potential = potential > 5 and 5 or potential,
						stats = stats,
						waxes = waxes,
					})
				end
			end

			if hasBeequips then
				payload.beequips = beequips
			end

			local blenderState = playerCache.BlenderState

			if blenderState then
				local recipeInfo = context.secureCall()(context.gameApi().Blender, blenderState.Recipe)
				local blenderData = { amount = blenderState.Count, item = blenderState.Recipe }
				local floor = math.floor
				local clamp = math.clamp
				local playtime = playerCache.PlaytimeAtLoad + (playerCache.OfflineProgressTime or 0)
				local loadTime = playerCache.LoadTime
				local startTime = blenderState.StartTime
				blenderData.ready = floor(
					clamp(
						(playtime + (workspace:GetServerTimeNow() - loadTime) - startTime)
							/ (blenderState.Count * recipeInfo.Time),
						0,
						1
					) * blenderState.Count
				)
				payload.blender_data = blenderData
			end

			for k, shopTool in pairs(context.secureCall()(context.gameApi().CyclingShopTools.GetCache)) do
				table.insert(payload.dapper_bear_shop.items, {
					index = tonumber(string.match(k, "%d")),
					name = shopTool.DisplayName,
					potential = math.round(shopTool.Packs[1].Quality * 5 * 100) / 100,
					quest_requirement = shopTool.Requirements and shopTool.Requirements[1].Amount or 0,
					resets_at = shopTool.NextUpdate,
				})
			end

			local stickers = { book = {}, inbox = {} }
			local hasStickers = nil

			for _, stickerCategory in ipairs({ "Book", "Inbox" }) do
				for _, sticker in ipairs(playerCache.Stickers[stickerCategory]) do
					local stickerDef = context.secureCall()(sticker.GetTypeDef, sticker)
					local isStacked = false
					hasStickers = true

					for _, stackedId in ipairs(playerCache.Stickers.Stack.IDs) do
						if stickerDef.ID == stackedId then
							isStacked = true
							break
						end
					end

					local stickerEntry = { name = stickerDef.Name, stacked = isStacked }
					table.insert(stickers[stickerCategory:lower()], stickerEntry)
				end
			end

			if hasStickers then
				payload.stickers = stickers
			end

			local questsCompleted = {}
			local hasQuestCounts = nil

			for k, questPoolCount in pairs(playerCache.Totals.QuestPoolCounts) do
				if k ~= "Sticker-Seeker" then
					hasQuestCounts = true
					questsCompleted[string.gsub(k, " 2", " ")] = questPoolCount + (k == "Polar Bear" and 1 or 0)
				end
			end

			if playerCache.Totals.DBQuests then
				hasQuestCounts = true
				questsCompleted["Dapper Bear"] = playerCache.Totals.DBQuests
			end

			if hasQuestCounts then
				payload.quests_completed = questsCompleted
			end

			local serverTimeNow = workspace:GetServerTimeNow()
			local questList = {}

			for _, activeQuest in ipairs(playerCache.Quests.Active) do
				local questDef = context.secureCall()(context.gameApi().Quests.Get, nil, activeQuest.Name)

				if
					not (
						not questDef
						or not (
							not questDef.Hidden and (not questDef.Expiration or serverTimeNow < questDef.Expiration)
						)
					)
				then
					local nodes = {}
					local dbQuests = nil
					local questProgress =
						context.secureCall()(context.gameApi().Quests.Progress, nil, questDef.Name, playerCache)

					if type(questProgress) == "table" then
						local displayName = questDef.DisplayName or questDef.Name

						if type(displayName) == "function" then
							displayName = context.secureCall()(displayName, playerCache)
						end

						local tasks = questDef.Tasks

						if type(tasks) == "function" then
							tasks = context.secureCall()(tasks, playerCache)
						end

						if questDef.Theme ~= "Xmas" then
							if questDef.NPC == "Dapper Bear" then
								dbQuests = playerCache.Totals.DBQuests
							elseif not (questDef.NPC ~= "Black Bear" or not questDef.Repeatable) then
								dbQuests = playerCache.Totals.QuestPoolCounts["Black Bear 2"]
							elseif questDef.NPC ~= "Brown Bear" or not questDef.Repeatable then
								if questDef.Theme ~= "Xmas" then
									dbQuests = playerCache.Totals.QuestPoolCounts[questDef.NPC]

									if not (questDef.NPC ~= "Polar Bear" or not dbQuests) then
										dbQuests += 1
									end
								end
							else
								dbQuests = playerCache.Totals.QuestPoolCounts["Brown Bear 2"]
							end

							if not dbQuests then
								local npcKeys = {
									["Black Bear"] = "blackbear",
									["Mother Bear"] = "motherbear",
									["Panda Bear"] = "pandabear",
									["Science Bear"] = "sciencebear",
									["Dapper Bear"] = "dapperbear",
									["Spirit Bear"] = "spiritbear",
								}

								if npcKeys[questDef.NPC] then
									local questChain = context.questData()[npcKeys[questDef.NPC]]

									for i = #questChain, 1, -1 do
										if dbQuests then
											break
										end
										local chainQuest = questChain[i]

										for _, completedQuest in ipairs(playerCache.Quests.Completed) do
											if completedQuest == chainQuest then
												dbQuests = i
												break
											end
										end
									end
								end
							end
						end

						for i, task_ in ipairs(tasks) do
							local taskProgress = questProgress[i]
							local description = task_.Description

							if type(description) == "function" then
								description = context.secureCall()(description, playerCache)
							end

							table.insert(nodes, {
								index = i,
								description = description or task_.Type,
								completed = taskProgress[1] >= 1,
								progress = math.floor(taskProgress[2]),
								goal = math.floor(taskProgress[3]),
							})
						end

						table.insert(questList, {
							name = displayName,
							giver = string.gsub(questDef.NPC, "%s*%d+$", ""),
							previous_completed_quests = dbQuests,
							is_main_questline = not questDef.Repeatable,
							is_beesmas = questDef.Theme == "Xmas",
							nodes = nodes,
						})
					end
				end
			end

			payload.quests = { quests_list = questList, current_quest = nil, current_node_index = nil }
			local ticketCost = context.secureCall()(
				context.gameApi().ItemPackages.GetCost,
				{ Category = "Eggs", Type = "Ticket", Amount = 1 },
				playerCache
			)

			if ticketCost then
				payload.next_ticket_price = ticketCost.Amount
			end

			local boughtItems = {}

			for _, itemCategory in ipairs({ "Accessories", "Backpacks", "Parachutes", "Collectors", "Sprinklers" }) do
				for _, boughtItem in ipairs(playerCache[itemCategory]) do
					if boughtItem ~= "" then
						table.insert(boughtItems, boughtItem)
					end
				end
			end

			for k in pairs(playerCache.Totals.Purchases.Eggs) do
				if string.find(k, "Planter") then
					for _, planter in ipairs(context.remoteData().items.planters) do
						if planter == k then
							table.insert(boughtItems, k)
							break
						end
					end
				end
			end

			payload.bought_items = boughtItems
			local routeList = {}
			local v133 = nil
			local stopSearching = nil
			local hiveSlots = 26 + math.floor(playerCache.Totals.Purchases.HiveSlots or 0)

			if hiveSlots == 51 then
				hiveSlots = nil
			end

			if context.state().bees >= 15 and playerCache.Badges and playerCache.Badges.Goo then
			end

			if context.state().bees >= 15 then
			end

			if context.state().bees >= 15 then
			end

			if context.state().bees >= 10 then
			end

			local ipairs_ = ipairs
			local route = context.cfg().toys.route or context.remoteData().default

			for _, routeStep in ipairs_(route) do
				table.insert(routeList, routeStep)

				if
					not stopSearching
					and not (
						routeStep.Type ~= "Purchase"
						or not (not routeStep.Bees or not not (routeStep.Bees <= context.state().bees))
					)
				then
					local data = type(routeStep.Data) == "table" and routeStep.Data or { routeStep.Data }

					for i = #data, 1, -1 do
						local purchaseItem = data[i]
						local itemKind = nil
						local itemList = nil

						for k, item in pairs(context.remoteData().items) do
							for _, listItem in ipairs(item) do
								if listItem == purchaseItem then
									if k == "tools" then
										itemKind = "Collector"
									elseif k == "sprinklers" then
										itemKind = "Sprinkler"
									elseif k ~= "gliders" then
										if k ~= "planters" then
											itemKind = "Accessory"
										else
											itemKind = "Eggs"
										end
									else
										itemKind = "Parachute"
									end

									itemList = item
									break
								end
							end
						end

						if not itemList then
							stopSearching = true
							break
						else
							local itemIndex = table.find(itemList, purchaseItem)
							local ownedIndex = nil
							local name = nil
							local v142 = nil

							if itemKind ~= "Eggs" then
								local ipairs_2 = ipairs
								local inventoryKey = itemKind == "Accessory" and "Accessories" or itemKind .. "s"

								for _, ownedItem in ipairs_2(playerCache[inventoryKey]) do
									local ownedItemIndex = table.find(itemList, ownedItem)

									if
										not (not ownedItemIndex or not (not ownedIndex or ownedIndex < ownedItemIndex))
									then
										ownedIndex = ownedItemIndex
									end

									if ownedItem == "Petal Belt" then
										v142 = true
									end
								end
							else
								for i2, eggName in ipairs(itemList) do
									if
										not (
											not playerCache.Totals.Purchases.Eggs[eggName]
											and not playerCache.Totals.EggsReceived[eggName]
										)
									then
										ownedIndex = i2
									end
								end
							end

							if purchaseItem ~= "HydroponicPlanter" then
								if purchaseItem ~= "PetalPlanter" then
									for _, child in ipairs(workspace.Shops:GetChildren()) do
										for _, child2 in ipairs(child.Items:GetChildren()) do
											if child2.Name == purchaseItem then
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
										and (purchaseItem ~= "Petal Wand" or v142)
									)
								)
							then
								v133 = purchaseItem
							end
						end
					end
				end
			end

			payload.auto_progression = {
				enabled = context.cfg().toys.prog,
				next_item = v133,
				next_hive_slot = hiveSlots,
				auto_progression_route = routeList,
			}

			httprequest({
				Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
				Method = "POST",
				Url = "https://api.gumtune.net/macro-stats",
				Body = context.HttpService:JSONEncode(payload),
			}, "Failed to send macro stats to dashboard:")

			local currentInventory = context.inventory():Fetch()
			if not currentInventory then
				return
			end

			if not context.inventory().start then
				context.inventory().start = context.inventory():Fetch()
			end

			local changes = {}
			local inventorySnapshot = {}
			local unchanged = true

			for k, amount in pairs(currentInventory) do
				if
					not string.find(k, "Planter")
					and not string.find(k, "Token")
					and not string.find(k, "Beequip")
					and not string.find(k, "Quest Tracker")
					and not string.find(k, "The Games")
					and not string.find(k, "Xmas")
					and not string.find(k, "Cheater Flag")
					and not string.find(string.lower(k), "roblox")
					and not string.find(string.lower(k), "plastic egg")
				then
					if context.inventory().start[k] ~= amount then
						changes[k] = amount - (context.inventory().start[k] or 0)
						unchanged = nil
					end

					inventorySnapshot[k] = amount
				end
			end

			for k, amount in pairs(context.inventory().start) do
				if
					not currentInventory[k]
					and not string.find(k, "Planter")
					and not string.find(k, "Token")
					and not string.find(k, "Beequip")
					and not string.find(k, "Quest Tracker")
					and not string.find(k, "The Games")
					and not string.find(k, "Xmas")
					and not string.find(k, "Cheater Flag")
					and not string.find(string.lower(k), "roblox")
					and not string.find(string.lower(k), "plastic egg")
				then
					changes[k] = -amount
					unchanged = nil
				end
			end

			local inventoryPayload =
				{ roblox_account_id = tostring(context.localPlayer.UserId), inventory = inventorySnapshot }

			if not unchanged then
				inventoryPayload.changes = changes
			end

			httprequest({
				Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
				Method = "POST",
				Url = "https://api.gumtune.net/inventory",
				Body = context.HttpService:JSONEncode(inventoryPayload),
			}, "Failed to send inventory to dashboard:")

			local hivePayload = { roblox_account_id = tostring(context.localPlayer.UserId), slots = {} }
			local Honeycomb = context.gameApi():Cache("Honeycomb")
			local driveCounts = context.gameApi():Cache({ "MiscInfo", "DBDrives", "Counts" })

			for k in pairs(Honeycomb) do
				for k2 in pairs(Honeycomb[k]) do
					local hiveBee = Honeycomb[k][k2]
					local beequipInfo = nil
					local mutationInfo = nil
					local driveInfo = nil

					if hiveBee.Equips then
						for _, equip in ipairs(hiveBee.Equips) do
							local typeDef = context.secureCall()(equip.GetTypeDef, equip)
							local modifiers, hiveModifiers, abilities =
								context.secureCall()(equip.GenerateModifiers, equip)
							local waxes = {}
							local stats = {}
							local potential = math.round(equip.Q * 5 * 1000) / 1000

							if equip.W then
								for _, wax in ipairs(equip.W) do
									table.insert(waxes, {
										wax_type = context.secureCall()(context.gameApi().WaxTypes, wax[1]).Name
											.. " Wax",
										success = wax[2],
									})
								end
							end

							for _, modifier in pairs(modifiers) do
								local statMod = context.secureCall()(context.gameApi().BeeStatMods, modifier.Stat)
								local modDescription = context.secureCall()(statMod.Desc, modifier)
								local isPercent = string.find(modDescription, "%", 1, true) ~= nil
								local value = modifier.Value
								local sign = "+"

								if not (not isPercent or not string.find(modDescription, "%-%d")) then
									if value < 1 then
										value = 1 - value
									end

									sign = "-%"
									value *= 100
								elseif not isPercent then
									if statMod.Op == "Mul" then
										sign = "x"
									end
								else
									if value > 1 then
										value -= 1
									end

									sign = "+%"
									value *= 100
								end

								table.insert(stats, {
									stat_name = string.match(modDescription, "%s(.+)"),
									value = math.round(value * 1000) / 1000,
									modifier = sign,
								})
							end

							for _, ability in ipairs(abilities) do
								table.insert(
									stats,
									{ stat_name = "+Ability: " .. ability[1], value = 0, modifier = "+" }
								)
							end

							if hiveModifiers then
								for _, hiveModifier in ipairs(hiveModifiers) do
									local hiveModText =
										context.secureCall()(context.gameApi().StatModifiers, hiveModifier)
									local hiveIsPercent = string.find(hiveModText, "%", 1, true) ~= nil
									local value = hiveModifier.Value
									local hiveSign = "+"

									if not (not hiveIsPercent or not string.find(hiveModText, "%-%d")) then
										if value < 1 then
											value = 1 - value
										end

										hiveSign = "-%"
										value *= 100
									elseif not hiveIsPercent then
										if hiveModifier.Op == "Mul" then
											hiveSign = "x"
										end
									else
										if value > 1 then
											value -= 1
										end

										hiveSign = "+%"
										value *= 100
									end

									table.insert(stats, {
										hive_bonus = true,
										stat_name = string.match(hiveModText, "%s(.+)"),
										value = math.round(value * 1000) / 1000,
										modifier = hiveSign,
									})
								end
							end

							beequipInfo = {
								name = typeDef.DisplayName,
								level = typeDef.Requirements.Lvl or 1,
								limit = typeDef.EquipLimit or 1,
								potential = potential > 5 and 5 or potential,
								stats = stats,
								waxes = waxes,
							}
						end
					end

					if hiveBee.Mutas then
						for k3, muta in pairs(hiveBee.Mutas) do
							local mutationType = context.secureCall()(context.gameApi().BeeMutations.GetType, k3)
							local mutationDesc =
								context.secureCall()(context.gameApi().BeeMutations.Description, k3, muta)
							local mutationIsPercent = string.find(mutationDesc, "%", 1, true) ~= nil
							local mutationSign = "+"
							local mutationValue = muta

							if not (not mutationIsPercent or not string.find(mutationDesc, "%-%d")) then
								if mutationValue < 1 then
									mutationValue = 1 - mutationValue
								end

								mutationSign = "-%"
								mutationValue *= 100
							elseif not mutationIsPercent then
								if mutationType.Op == "Mul" then
									mutationSign = "x"
								end
							else
								if mutationValue > 1 then
									mutationValue -= 1
								end

								mutationSign = "+%"
								mutationValue *= 100
							end

							mutationInfo = {
								stat_name = string.match(mutationDesc, "%s(.+)"),
								value = math.round(mutationValue * 1000) / 1000,
								modifier = mutationSign,
							}
						end
					end

					if not (not driveCounts or hiveBee.Type ~= "Digital") then
						driveInfo = {}

						for i, driveCount in ipairs(driveCounts) do
							driveInfo[i] = {
								name = i == 1 and "Red Drive"
									or i == 2 and "White Drive"
									or i == 3 and "Blue Drive"
									or i == 4 and "Glitched Drive",
								count = driveCount > 500 and 500 or driveCount,
							}
						end
					end

					table.insert(hivePayload.slots, {
						bee_type = hiveBee.Type .. " Bee",
						is_gifted = hiveBee.Traits[1] == "Gifted",
						mutation = mutationInfo,
						beequip = beequipInfo,
						drives = driveInfo,
						level = hiveBee.Lvl,
						x = tonumber(string.sub(k, 2)),
						y = tonumber(string.sub(k2, 2)),
					})
				end
			end

			httprequest({
				Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
				Method = "POST",
				Url = "https://api.gumtune.net/hive-state",
				Body = context.HttpService:JSONEncode(hivePayload),
			}, "Failed to send hive state to dashboard:")

			local stickerPayload = { roblox_account_id = tostring(context.localPlayer.UserId), stickers = {} }
			local stickerCache = context.gameApi():Cache()
			local stickerMap = context.secureCall()(context.gameApi().StickerStack.GetStickerStackMap, stickerCache)
			local stickerTypes = context.secureCall()(require(context.ReplicatedStorage.Stickers.StickerTypes).GetTypes)

			for k, stickerType in pairs(stickerTypes) do
				table.insert(stickerPayload.stickers, {
					name = k,
					stacked = stickerMap[k] ~= nil,
					category = stickerType.CosmeticType == "Sticker" and "Hive Stickers"
						or stickerType.CosmeticType .. "s",
				})
			end

			httprequest({
				Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = context.cfg().webhook.key },
				Method = "POST",
				Url = "https://api.gumtune.net/sticker-index",
				Body = context.HttpService:JSONEncode(stickerPayload),
			}, "Failed to send sticker index to dashboard:")
		end)

		if not ok2 then
			task.wait()
			context.logger().warn(result2)
		end
	end

	discord.Items = function(reportChanges)
		if not context.inventory().start then
			context.inventory().start = context.inventory():Fetch()
		elseif reportChanges then
			local currentInventory = context.inventory():Fetch()
			if not currentInventory then
				return
			end
			local eggLines = {}
			local treatLines = {}
			local waxLines = {}
			local rareLines = {}
			local otherLines = {}
			local sections = {}

			local treatNames = {
				"Treat",
				"Sunflower Seed",
				"Strawberry",
				"Pineapple",
				"Blueberry",
				"Bitterberry",
				"Neonberry",
				"Moon Charm",
			}

			local rareNames = {
				"Gingerbread Bear",
				"Tropical Drink",
				"Marshmallow Bee",
				"Super Smoothie",
				"Purple Potion",
				"Loaded Dice",
				"Blue Extract",
				"Red Extract",
				"Atomic Treat",
				"Star Treat",
				"Magic Bean",
				"Enzymes",
				"Glitter",
				"Glue",
				"Oil",
			}

			for k, count in pairs(currentInventory) do
				if
					context.inventory().start[k] ~= count
					and not string.find(k, "Planter")
					and not string.find(k, "Token")
					and not string.find(k, "Beequip")
					and not string.find(k, "Quest Tracker")
					and not string.find(k, "The Games")
					and not string.find(k, "Xmas")
					and not string.find(k, "Cheater Flag")
					and not string.find(string.lower(k), "roblox")
					and not string.find(string.lower(k), "plastic egg")
				then
					if not (not string.find(k, "Egg") and (not string.find(k, "Jelly") or string.find(k, "Bean"))) then
						table.insert(eggLines, k .. ": " .. count - (context.inventory().start[k] or 0))
					elseif table.find(treatNames, k) then
						table.insert(treatLines, k .. ": " .. count - (context.inventory().start[k] or 0))
					elseif not string.find(k, "Wax") and not string.find(k, "Turpentine") then
						if not table.find(rareNames, k) then
							table.insert(otherLines, k .. ": " .. count - (context.inventory().start[k] or 0))
						else
							table.insert(rareLines, k .. ": " .. count - (context.inventory().start[k] or 0))
						end
					else
						table.insert(waxLines, k .. ": " .. count - (context.inventory().start[k] or 0))
					end
				end
			end

			for k, count in pairs(context.inventory().start) do
				if
					not currentInventory[k]
					and not string.find(k, "Planter")
					and not string.find(k, "Token")
					and not string.find(k, "Beequip")
					and not string.find(k, "Quest Tracker")
					and not string.find(k, "The Games")
					and not string.find(k, "Xmas")
					and not string.find(k, "Cheater Flag")
					and not string.find(string.lower(k), "roblox")
					and not string.find(string.lower(k), "plastic egg")
				then
					if not (not string.find(k, "Egg") and (not string.find(k, "Jelly") or string.find(k, "Bean"))) then
						table.insert(eggLines, k .. ": -" .. count)
					elseif table.find(treatNames, k) then
						table.insert(treatLines, k .. ": -" .. count)
					elseif not string.find(k, "Wax") and not string.find(k, "Turpentine") then
						if not table.find(rareNames, k) then
							table.insert(otherLines, k .. ": -" .. count)
						else
							table.insert(rareLines, k .. ": -" .. count)
						end
					else
						table.insert(waxLines, k .. ": -" .. count)
					end
				end
			end

			if #eggLines > 0 then
				table.sort(eggLines)
				table.insert(sections, "Eggs:\n" .. table.concat(eggLines, "\n"))
			end

			if #treatLines > 0 then
				table.sort(treatLines)
				table.insert(sections, "Treats:\n" .. table.concat(treatLines, "\n"))
			end

			if #waxLines > 0 then
				table.sort(waxLines)
				table.insert(sections, "Waxes:\n" .. table.concat(waxLines, "\n"))
			end

			if #rareLines > 0 then
				table.sort(rareLines)
				table.insert(sections, "Rares:\n" .. table.concat(rareLines, "\n"))
			end

			if #otherLines > 0 then
				table.sort(otherLines)
				table.insert(sections, "Others:\n" .. table.concat(otherLines, "\n"))
			end

			if #sections > 0 then
				return table.concat(sections, "\n\n")
			end
		end
	end

	reportStatus = function(laststatus, lastfield)
		if not (not context.cfg().webhook.graph and not context.cfg().webhook.dashboard or not discord.hourstart) then
			if not (not laststatus or discord.laststatus == laststatus) then
				local hourstart = discord.hourstart
				discord.graph.status_changes[tostring(os.time() - hourstart)] = laststatus
				discord.laststatus = laststatus
			end

			if not (not lastfield or discord.lastfield == lastfield) then
				local hourstart = discord.hourstart
				discord.graph.field[tostring(os.time() - hourstart)] = lastfield
				discord.lastfield = lastfield
			end
		end
	end
	return reportStatus
end
