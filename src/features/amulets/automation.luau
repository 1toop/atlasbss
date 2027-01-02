return function(context)
	local handleAmuletPopup, autoStarAmulet, autoMoonAmulet

	do
		local function amuletStatKind(statText)
			if string.find(statText, "+Passive:") then
				return "+Passive:"
			end

			if string.find(statText, "-%d*%%") then
				return "-%"
			end

			if string.find(statText, "%%") then
				return "+%"
			end

			if not string.find(statText, "+") then
				return "x"
			end
			return "+"
		end

		local function amuletMatches(modConfig, amuletTitle)
			local popupLines = {}

			for match in
				string.gmatch(context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp.AmuletFrame.InfoNew.Text, "[^\r\n]+")
			do
				table.insert(popupLines, match)
			end

			if not context.state().amulets then
				context.state().amulets = context.HttpService:JSONDecode(game:HttpGet(context.getUrl("amulets.json")))
			end

			local amuletPools = context.state().amulets[amuletTitle]
			local hasMods = nil

			for _, modGroup in pairs(modConfig) do
				for k, modEntry in pairs(modGroup) do
					if not (k == "Amount" or not modEntry[1]) then
						hasMods = true
						break
					end
				end
			end

			if not hasMods then
				context.ui().Notify("Auto " .. amuletPools, "No mods configured")
				return
			end

			for k, groupMods in pairs(modConfig) do
				local poolInfo = amuletPools[tonumber(string.match(k, "%d+"))]
				local select = poolInfo and poolInfo.Select or 1
				local wantedCount = 0
				local requiredCount = 0
				local matchedCount = 0

				for k2, modOption in pairs(groupMods) do
					if not (k2 == "Amount" or not modOption[1]) then
						wantedCount += 1

						if modOption[2] then
							requiredCount += 1
						end
					end
				end

				if select < requiredCount then
					context.ui().Notify("Auto " .. amuletPools, "Required mods exceed pool amount")
					return
				end

				if not (wantedCount > 0) then
					continue
				end
				local neededMatches = wantedCount

				if select < neededMatches then
					neededMatches = select
				end

				for k2, wantedMod in pairs(groupMods) do
					if not (k2 == "Amount" or not wantedMod[1]) then
						for _, popupLine in ipairs(popupLines) do
							if
								string.match(popupLine, "%s(.+)") ~= string.match(k2, "%s(.+)")
								or amuletStatKind(popupLine) ~= amuletStatKind(k2)
							then
								continue
							end
							local amountText, percentSign, statName =
								string.match(string.gsub(popupLine, ",", ""), "([x+%-]?%d+%.?%d*)(%%?) (.+)")

							if not amountText then
								if not string.match(popupLine, "%+Passive: (.+)") then
									continue
								end
								matchedCount += 1
								break
							end

							local lineValue = tonumber(string.sub(amountText, 2)) or tonumber(amountText)

							if string.find(popupLine, "%", 1, true) then
								lineValue /= 100
							end

							if wantedMod[3] <= lineValue then
								matchedCount += 1
								break
							end

							if not wantedMod[2] then
								continue
							end
							return
						end
					end

					if matchedCount ~= neededMatches then
						continue
					end
					break
				end

				if matchedCount ~= neededMatches then
					return
				end
			end

			return true
		end

		handleAmuletPopup = function(blockingGui)
			local rewardsPopUp = context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp
			local text = rewardsPopUp.AmuletFrame.Title.Text
			local amuletKind = context.cfg().amulet.ant and string.find(text, "Ant Amulet") ~= nil and "ant"
				or context.cfg().amulet.kb and string.find(text, "King Beetle Amulet") ~= nil and "kb"
				or context.cfg().amulet.rbc and string.find(text, "Cog Amulet") ~= nil and "rbc"
				or context.cfg().amulet.sb and string.find(text, "Stick Bug Amulet") ~= nil and "sb"
				or context.cfg().amulet.snail and string.find(text, "Shell Amulet") ~= nil and "snail"

			if
				not (
					not amuletKind
					or not context.cfg().amulet[amuletKind .. "2"]
						and not (not context.cfg().amulet[amuletKind .. "4"] or not string.find(
							text,
							context.cfg().amulet[amuletKind .. "3"]
						))
				)
			then
				local noButton = rewardsPopUp.NoButton

				while (not blockingGui or not blockingGui.Visible) and rewardsPopUp.Visible do
					context.input:pressButton(noButton, true, true)
				end
			elseif amuletKind then
				if not amuletMatches(context.cfg().amulet[amuletKind .. "4"], text) then
					local noButton = rewardsPopUp.NoButton

					while (not blockingGui or not blockingGui.Visible) and rewardsPopUp.Visible do
						context.input:pressButton(noButton, true, true)
					end
				else
					local questionBox = context.localPlayer.PlayerGui.ScreenGui.QuestionBox
					local yesButton = rewardsPopUp.YesButton
					local now = os.clock()

					while not questionBox.Visible and os.clock() - now < 2 do
						context.input:pressButton(yesButton, true, true)
					end

					if questionBox.Visible then
						local yesButton2 = questionBox.Box.YesButton

						while questionBox.Visible do
							context.input:pressButton(yesButton2, true, true)
						end
					end
				end
			end
		end

		autoStarAmulet = function()
			local finished = nil

			while not (not context.RunService.Heartbeat:Wait() or finished) do
				local ok, result = pcall(function()
					if not context.cfg().amulet.star3 or not context.cfg().amulet.star4 then
						context.ui().Notify("Auto Star Amulet", "No amulet config set")
						context.controls["Auto Star Amulet"].Set(false)
						finished = true
						return
					end

					context.logger().log("Doing", context.cfg().amulet.star3, "Star Amulet Generator")
					local label = context.cfg().amulet.star3 .. " Star Amulet Generator"
					local generator = workspace.Toys[label]
					context.goTo(generator.Platform.Position, label)
					local rewardsPopUp = context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp
					local activateButton = context.gameGui.ActivateButton

					while true do
						if context.localPlayer.CoreStats.Honey.Value > 1e10 then
							if not context.RunService.Heartbeat:Wait() then
								return
							end

							if
								not rewardsPopUp.Visible
								or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Supreme Star Amulet")
							then
								local now = os.clock()

								while
									activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
									and os.clock() - now < 2
								do
									context.RunService.Heartbeat:Wait()
								end

								context.secureCall()(context.gameApi().Toys, context.localPlayer, generator)

								if
									not (
										context.cfg().amulet.star3 ~= "Supreme"
										or not (context.localPlayer.CoreStats.Honey.Value > 5e11)
									)
								then
									context.input:questionBox(context.cfg().misc.rolldouble, 2)
								end
							end

							local now = os.clock()

							while not rewardsPopUp.Visible and os.clock() - now < 2 do
								context.RunService.Heartbeat:Wait()
							end

							task.wait(0.5)
							if not rewardsPopUp.Visible then
								break
							end

							if
								not (
									not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Star Amulet")
									or not amuletMatches(
										context.cfg().amulet.star4,
										rewardsPopUp.AmuletFrame.Title.Text
									)
								)
							then
								context.logger().log("Found", context.cfg().amulet.star4, "Star Amulet")

								while rewardsPopUp.Visible do
									task.wait(1)
								end
							end

							if rewardsPopUp.Visible then
								local noButton = rewardsPopUp.NoButton

								while rewardsPopUp.Visible do
									context.input:pressButton(noButton, true, true)
								end
							end
						else
							return
						end
					end

					context.logger().warn("Failed to get info for Star Amulet")
				end)

				if not ok and result ~= "return" then
					task.wait()
					context.logger().warn(result)
					task.wait(1)
				end
			end
		end

		autoMoonAmulet = function()
			local finished = nil

			while not (not context.RunService.Heartbeat:Wait() or finished) do
				local ok, result = pcall(function()
					if not context.cfg().amulet.moon4 then
						context.ui().Notify("Auto Moon Amulet", "No amulet config set")
						context.controls["Auto Moon Amulet"].Set(false)
						finished = true
						return
					end

					context.logger().log("Doing", "Moon Amulet Generator")
					local moonAmuletGenerator = workspace.Toys["Moon Amulet Generator"]
					context.goTo(moonAmuletGenerator.Platform.Position, "Moon Amulet Generator")
					local rewardsPopUp = context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp
					local activateButton = context.gameGui.ActivateButton

					while true do
						if not string.find(context.input:pressActivateButton(), "You need") then
							if not context.RunService.Heartbeat:Wait() then
								return
							end

							if
								not rewardsPopUp.Visible
								or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet")
							then
								local now = os.clock()

								while
									activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
									and os.clock() - now < 2
								do
									context.RunService.Heartbeat:Wait()
								end

								context.secureCall()(context.gameApi().Toys, context.localPlayer, moonAmuletGenerator)
							end

							local now = os.clock()

							while not rewardsPopUp.Visible and os.clock() - now < 2 do
								context.RunService.Heartbeat:Wait()
							end

							task.wait(0.5)
							if not rewardsPopUp.Visible then
								break
							end

							if
								not (
									not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet")
									or not amuletMatches(context.cfg().amulet.moon4, "Moon Amulet")
								)
							then
								context.logger().log("Found Moon Amulet")

								while rewardsPopUp.Visible do
									task.wait(1)
								end
							end

							if rewardsPopUp.Visible then
								local noButton = rewardsPopUp.NoButton

								while rewardsPopUp.Visible do
									context.input:pressButton(noButton, true, true)
								end
							end
						else
							return
						end
					end

					context.logger().warn("Failed to get info for Moon Amulet")
				end)

				if not ok and result ~= "return" then
					task.wait()
					context.logger().warn(result)
					task.wait(1)
				end
			end
		end
	end

	return handleAmuletPopup, autoStarAmulet, autoMoonAmulet
end
