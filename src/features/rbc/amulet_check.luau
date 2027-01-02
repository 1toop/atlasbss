return function(context)
	local rbcAmuletCheck
	rbcAmuletCheck = function()
		local rewardsPopUp = context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp

		if not context.rbc.frame.Visible and rewardsPopUp.Visible then
			context.handleAmuletPopup(context.rbc.frame)
		end

		if context.cfg().rbc.materialsenabled then
			local v132 = 0

			if context.cfg().rbc.materials then
				for _, material in pairs(context.cfg().rbc.materials) do
					if material[1] then
						v132 += 1
					end
				end
			end

			if v132 == 0 then
				context.controls["Auto Use Materials"].Set(false)
				context.ui().Notify("Auto Use Materials", "No materials selected")
			end
		end

		if context.cfg().rbc.upgradesenabled then
			local v132 = 0

			if context.cfg().rbc.upgrades then
				for _, upgrade in pairs(context.cfg().rbc.upgrades) do
					if upgrade[1] then
						v132 += 1
					end
				end
			end

			if v132 == 0 then
				context.controls["Auto Buy Upgrades"].Set(false)
				context.ui().Notify("Auto Buy Upgrades", "No upgrades selected")
			end
		end

		if context.rbc.frame.Visible then
			local box = context.rbc.frame.MainFrame.Box
			local startRoundButton = box.StartRoundButton
			local questSelectScreen = box.QuestSelectScreen
			local beeSelectScreen = box.BeeSelectScreen
			local upgradeSelectScreen = box.UpgradeSelectScreen
			local visible = box.EndScreen.Visible
			local v132 = 25

			while context.rbc.frame.Visible do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if questSelectScreen.Visible then
					local questButtons = {}
					local v134 = nil

					for _, child in ipairs(questSelectScreen.ButtonFrame:GetChildren()) do
						if string.find(child.Name, "Button") then
							local rewardText = string.match(child.RewardLbl.Text, "%d+")
							local taskTexts = {}

							for _, child2 in ipairs(child:GetChildren()) do
								if not (not string.find(child2.Name, "TaskLbl") or not child2.Visible) then
									table.insert(taskTexts, child2.Text)
								end
							end

							if #taskTexts > 0 then
								context.logger().log(rewardText, "cogs", table.concat(taskTexts, ", "))

								table.insert(questButtons, {
									button = child,
									index = tonumber(string.match(child.Name, "%d+")) or 1,
									reward = rewardText,
									tasks = taskTexts,
								})
							end
						end
					end

					table.sort(questButtons, function(buttonA, buttonB)
						if context.cfg().rbc.highestcog then
							local highestcogmax = context.cfg().rbc.highestcogmax

							if
								tonumber(string.match(context.rbc.challenge.MainFrame.RoundLabel.Text, "%d+"))
								<= highestcogmax
							then
								local hasConvertTask = nil

								if not context.cfg().rbc.cogconvert then
									for _, task_ in ipairs(buttonA.tasks) do
										if string.find(task_, "Convert") then
											hasConvertTask = true
										end
									end

									for _, task_ in ipairs(buttonB.tasks) do
										if string.find(task_, "Convert") then
											hasConvertTask = true
										end
									end
								end

								if
									(not hasConvertTask or context.cfg().rbc.cogconvert)
									and buttonA.reward ~= buttonB.reward
								then
									return buttonA.reward > buttonB.reward
								end
							end
						end

						local scoreA = 0
						local scoreB = 0

						for _, task_ in ipairs(buttonA.tasks) do
							if string.find(task_, "Convert") then
								scoreA -= 25
							elseif
								not (
									not context.findMatch(context.rbc[string.lower(context.cfg().rbc.preset)], task_)
									and not context.findMatch(
										context.rbc[string.lower(context.cfg().rbc.preset) .. "pollen"],
										task_
									)
								)
							then
								scoreA += 2
							elseif
								not (
									not context.findMatch(context.rbc.white, task_)
									and not context.findMatch(context.rbc.whitepollen, task_)
								)
							then
								scoreA += 1
							elseif
								not (
									context.cfg().rbc.preset ~= "Blue"
									or not context.findMatch(context.rbc.red, task_)
										and not context.findMatch(context.rbc.redpollen, task_)
								)
							then
								scoreA -= 1
							elseif
								not (
									context.cfg().rbc.preset ~= "Red"
									or not context.findMatch(context.rbc.blue, task_)
										and not context.findMatch(context.rbc.bluepollen, task_)
								)
							then
								scoreA -= 1
							elseif
								not context.findMatch(context.rbc.all, task_)
								and not (
									not string.find(task_, "Make") and not string.find(task_, "Collect")
									or not string.find(task_, "Goo")
								)
							then
								scoreA += 3
							elseif
								not context.findMatch(context.rbc.all, task_)
								and not (
									not string.find(task_, "Make") and not string.find(task_, "Collect")
									or not string.find(task_, "Honey") and not string.find(task_, "Pollen")
								)
							then
								scoreA += 8
							end
						end

						for _, task_ in ipairs(buttonB.tasks) do
							if string.find(task_, "Convert") then
								scoreB -= 25
							elseif
								not (
									not context.findMatch(context.rbc[string.lower(context.cfg().rbc.preset)], task_)
									and not context.findMatch(
										context.rbc[string.lower(context.cfg().rbc.preset) .. "pollen"],
										task_
									)
								)
							then
								scoreB += 2
							elseif
								not (
									not context.findMatch(context.rbc.white, task_)
									and not context.findMatch(context.rbc.whitepollen, task_)
								)
							then
								scoreB += 1
							elseif
								not (
									context.cfg().rbc.preset ~= "Blue"
									or not context.findMatch(context.rbc.red, task_)
										and not context.findMatch(context.rbc.redpollen, task_)
								)
							then
								scoreB -= 1
							elseif
								not (
									context.cfg().rbc.preset ~= "Red"
									or not context.findMatch(context.rbc.blue, task_)
										and not context.findMatch(context.rbc.bluepollen, task_)
								)
							then
								scoreB -= 1
							elseif
								not context.findMatch(context.rbc.all, task_)
								and not (
									not string.find(task_, "Make") and not string.find(task_, "Collect")
									or not string.find(task_, "Goo")
								)
							then
								scoreB += 3
							elseif
								not context.findMatch(context.rbc.all, task_)
								and not (
									not string.find(task_, "Make") and not string.find(task_, "Collect")
									or not string.find(task_, "Honey") and not string.find(task_, "Pollen")
								)
							then
								scoreB += 8
							end
						end

						if not (not (scoreA < -14) or not (scoreB < -14)) then
							v134 = true
						end

						return scoreA > scoreB or scoreA == scoreB and buttonA.reward > buttonB.reward
					end)

					if
						not v134
						and not (
							not context.cfg().rbc.rerollquests
							or not (
								context.cfg().rbc.rerollmin
								<= tonumber(string.match(context.rbc.challenge.MainFrame.RoundLabel.Text, "%d+"))
							)
						)
					then
						v134 = true

						for _, task_ in ipairs(questButtons[1].tasks) do
							if
								not (
									not context.findMatch(context.rbc[string.lower(context.cfg().rbc.preset)], task_)
									and not context.findMatch(
										context.rbc[string.lower(context.cfg().rbc.preset) .. "pollen"],
										task_
									)
									and not context.findMatch(context.rbc.white, task_)
									and not context.findMatch(context.rbc.whitepollen, task_)
									and not (
										not context.findMatch(context.rbc.all, task_)
											and not (not string.find(task_, "Make") and not string.find(
												task_,
												"Collect"
											) or not string.find(task_, "Goo"))
										or not context.findMatch(context.rbc.all, task_)
											and not (not string.find(task_, "Make") and not string.find(
												task_,
												"Collect"
											) or not string.find(task_, "Honey") and not string.find(
												task_,
												"Pollen"
											))
									)
								)
							then
								v134 = nil
								break
							end
						end
					end

					if
						not (not v134 or not box.RerollButton.Visible or box.RerollButton.BackgroundTransparency ~= 0)
					then
						if context.rbc.reroll then
							local reroll = context.rbc.reroll
							local elapsed = os.clock() - reroll

							if elapsed < 0.25 then
								task.wait(0.25 - elapsed)
							end
						end

						context.logger().log("Rerolling quests")
						local rerollButton = box.RerollButton
						local text = rerollButton.Text1.Text
						local now = os.clock()
						context.rbc.reroll = now
						context.gameApi():Event("RoboBearReroll")

						while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
							context.RunService.Heartbeat:Wait()
						end

						task.wait(0.25)
						error("return", 0)
					end

					if context.rbc.questselect then
						local questselect = context.rbc.questselect
						local elapsed = os.clock() - questselect

						if elapsed < 0.3 then
							task.wait(0.3 - elapsed)
						end
					end

					local now = os.clock()
					context.rbc.questselect = now
					context.gameApi():Event("RoboBearQuestSelect", questButtons[1].index)

					while not (not questSelectScreen.Visible or not (os.clock() - now < 2)) do
						context.RunService.Heartbeat:Wait()
					end
				end

				local attempts = 0

				while not (not (attempts < 5) or not beeSelectScreen.Visible) do
					local v134 = nil
					attempts += 1

					for _, child in ipairs(beeSelectScreen.ButtonFrame:GetChildren()) do
						if not (not string.find(child.Name, "Button") or not child.Visible) then
							local text = child.Text1.Text
							local beeLevel = tonumber(string.match(text, "%d+")) or 1
							local isGifted = string.find(text, "★", 1, true) ~= nil
							local beeName =
								string.gsub(string.gsub(string.gsub(text, "★ ", ""), " %(Lvl %d+%)", ""), " Bee", "")
							local v138 = context.rbc[string.lower(context.cfg().rbc.preset) .. "bees"][beeName]
							local hasBeequip = string.find(child.Text2.Text, "Beequip: None") == nil
							local hasMutation = string.find(child.Text2.Text, "Mutation: None") == nil

							if
								not v134
								or not (
									not v138
									or not (v138 < v134.priority)
										and (v138 ~= v134.priority or not (not v134.gifted and isGifted or not v134.beequip and hasMutation or not v134.mutated and not v134.beequip and hasBeequip or not v134.mutated and not v134.beequip and not (v134.gifted ~= isGifted or not (v134.lvl < beeLevel))))
								)
							then
								v134 = {
									button = child,
									index = tonumber(string.match(child.Name, "%d+")) or 1,
									priority = v138 or 51,
									beequip = hasMutation,
									mutated = hasBeequip,
									gifted = isGifted,
									lvl = beeLevel,
								}
							end
						end
					end

					if
						not (
							not context.cfg().rbc.rerollbees
							or not box.RerollButton.Visible
							or box.RerollButton.BackgroundTransparency ~= 0
							or not (
								context.rbc.rerollbeesround ~= box.TitleBar.Title.Text
								or context.rbc.rerollbees < context.cfg().rbc.rerollbeesmax
							)
						)
					then
						local foundBeeIcon = nil

						for _, child in ipairs(context.rbc.frame.MainFrame.BeeLog:GetChildren()) do
							if not (child.Name ~= "BIcon" or child.Image ~= "rbxassetid://11871422222") then
								foundBeeIcon = true
								break
							end
						end

						if not foundBeeIcon then
							if context.rbc.reroll then
								local reroll = context.rbc.reroll
								local sinceReroll = os.clock() - reroll

								if sinceReroll < 0.25 then
									task.wait(0.25 - sinceReroll)
								end
							end

							context.logger().log("Rerolling bees")
							local rerollButton = box.RerollButton
							local text = rerollButton.Text1.Text
							local now = os.clock()
							context.rbc.reroll = now

							if context.rbc.rerollbeesround ~= box.TitleBar.Title.Text then
								context.rbc.rerollbees = 1
							else
								context.rbc.rerollbees = context.rbc.rerollbees and context.rbc.rerollbees + 1 or 1
							end

							context.rbc.rerollbeesround = box.TitleBar.Title.Text
							context.gameApi():Event("RoboBearReroll")

							while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
								context.RunService.Heartbeat:Wait()
							end

							task.wait(0.25)
							error("return", 0)
						end
					end

					if context.rbc.beeselect then
						local beeselect = context.rbc.beeselect
						local sinceBeeSelect = os.clock() - beeselect

						if sinceBeeSelect < 0.3 then
							task.wait(0.3 - sinceBeeSelect)
						end
					end

					local text = context.rbc.frame.MainFrame.ActiveBeesTxt.Text
					local now = os.clock()
					context.rbc.beeselect = now
					context.gameApi():Event("RoboBearBeeSelect", v134 and v134.index or 1)

					while not (text ~= context.rbc.frame.MainFrame.ActiveBeesTxt.Text or not (os.clock() - now < 2)) do
						context.RunService.Heartbeat:Wait()
					end
				end

				if
					not (
						not upgradeSelectScreen.Visible
						or not context.cfg().rbc.cogupgrades and not context.cfg().rbc.upgradesenabled
					)
				then
					local canRerollUpgrades = true

					for _, child in ipairs(upgradeSelectScreen.ButtonFrame:GetChildren()) do
						if
							not (
								not string.find(child.Name, "Button")
								or not child.Visible
								or not child.TextTitle.Visible
							)
						then
							local pickUpgrade = context.cfg().rbc.cogupgrades
								and not child.FadeOut.Visible
								and context.findMatch(context.rbc.cogupgrades, child.TextTitle.Text)

							if
								not pickUpgrade
								and not (not context.cfg().rbc.upgradesenabled or not context.cfg().rbc.upgrades)
							then
								local roundNumber = tonumber(string.match(box.TitleBar.Title.Text, "%d+"))
								local upgradeLevel = tonumber(string.match(child.TextTitle.Text, "LVL (%d+)"))
								local upgradeName = string.gsub(
									string.gsub(string.match(child.TextTitle.Text, "%[.-%]") or "", "%[", ""),
									"%]",
									""
								)
								local upgradeSettings = context.cfg().rbc.upgrades[upgradeName]

								if not upgradeLevel or not roundNumber then
									context.logger().warn(
										"Failed to get info for",
										upgradeName,
										"Level:",
										upgradeLevel,
										"Round:",
										roundNumber
									)
								elseif
									not (
										not upgradeSettings
										or not upgradeSettings[1]
										or not (
											not not (upgradeLevel <= upgradeSettings[3])
											and (
												not upgradeSettings[4]
												or not upgradeSettings[4]["Round " .. roundNumber]
											)
										)
									)
								then
									if not child.FadeOut.Visible then
										context.logger().log("Upgrading", upgradeName, "to level", upgradeLevel)
										pickUpgrade = true
									else
										local lockButton = upgradeSelectScreen.LockFrame["Button" .. (tonumber(
											string.match(child.Name, "%d+")
										) or 1)]
										canRerollUpgrades = nil

										if not (lockButton.ImageTransparency == 0 or not upgradeSettings[2]) then
											context.logger().log("Locking upgrade", upgradeName)
											local now = os.clock()

											while
												not (lockButton.ImageTransparency == 0 or not (os.clock() - now < 2))
											do
												context.input:pressButton(lockButton, true, true)
											end
										end
									end
								end
							end

							if pickUpgrade then
								if context.rbc.upgrade then
									local upgrade = context.rbc.upgrade
									local sinceUpgrade = os.clock() - upgrade

									if sinceUpgrade < 0.3 then
										task.wait(0.3 - sinceUpgrade)
									end
								end

								local now = os.clock()
								context.rbc.upgrade = now
								context
									.gameApi()
									:Event("RoboBearUpgradeSelect", tonumber(string.match(child.Name, "%d+")) or 1)

								while
									not (not child.Visible or not child.TextTitle.Visible or not (os.clock() - now < 2))
								do
									context.RunService.Heartbeat:Wait()
								end
							end
						end
					end

					if
						not (
							not canRerollUpgrades
							or not context.cfg().rbc.rerollupgrades
							or not box.RerollButton.Visible
							or box.RerollButton.BackgroundTransparency ~= 0
							or not (
								context.rbc.rerollupground ~= box.TitleBar.Title.Text
								or context.rbc.rerollupg < context.cfg().rbc.rerollupgmax
							)
						)
					then
						if context.rbc.reroll then
							local reroll = context.rbc.reroll
							local sinceUpgradeReroll = os.clock() - reroll

							if sinceUpgradeReroll < 0.25 then
								task.wait(0.25 - sinceUpgradeReroll)
							end
						end

						context.logger().log("Rerolling upgrades")
						local rerollButton = box.RerollButton
						local text = rerollButton.Text1.Text
						local now = os.clock()
						context.rbc.reroll = now

						if context.rbc.rerollupground ~= box.TitleBar.Title.Text then
							context.rbc.rerollupg = 1
						else
							context.rbc.rerollupg = context.rbc.rerollupg and context.rbc.rerollupg + 1 or 1
						end

						context.rbc.rerollupground = box.TitleBar.Title.Text
						context.gameApi():Event("RoboBearReroll")

						while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
							context.RunService.Heartbeat:Wait()
						end

						task.wait(0.25)
						error("return", 0)
					end
				end

				if startRoundButton.Visible then
					if context.rbc.starttime then
						local starttime = context.rbc.starttime
						local sinceStartRound = os.clock() - starttime

						if sinceStartRound < 0.25 then
							task.wait(0.25 - sinceStartRound)
						end
					end

					local now = os.clock()
					context.rbc.starttime = now

					if visible then
						v132 = tonumber(string.match(box.EndScreen.InfoLbl.Text, "Rounds Completed: (%d+)")) or 25

						if context.rbc.disableroundend then
							context.controls["Auto RBC"].Set(false)
							context.rbc.disableroundend = nil
						end
					end

					context.gameApi():Event(visible and "RoboBearClaimRewards" or "RoboBearRoundStart")

					if visible then
						context.secureCall()(context.gameApi().RoboBearGuiClose)
					end

					while not (not context.rbc.frame.Visible or not (os.clock() - now < 2)) do
						if context.RunService.Heartbeat:Wait() then
							context.RunService.Heartbeat:Wait()
							continue
						end
						break
					end
				end
			end

			local now = os.clock()

			if not visible then
				while not context.gameApi():IsRbcRoundRunning() and os.clock() - now < 2 do
					context.RunService.Heartbeat:Wait()
				end
			elseif v132 > 4 then
				while not rewardsPopUp.Visible and os.clock() - now < 2 do
					context.RunService.Heartbeat:Wait()
				end
			end

			if context.cfg().rbc.enabled or not visible and context.gameApi():IsRbcRoundRunning() then
				rbcAmuletCheck()
			end
		elseif context.gameApi():IsRbcRoundRunning() then
			if
				not context.rbc.disableusedrives
				and not (
					not context.cfg().rbc.usedrives.Blue
					and not context.cfg().rbc.usedrives.Red
					and not context.cfg().rbc.usedrives.White
					and not context.cfg().rbc.usedrives.Glitched
				)
			then
				local exitTo = nil

				for _, child in ipairs(context.rbc.frame.MainFrame.BeeLog:GetChildren()) do
					if not (child.Name ~= "BIcon" or child.Image ~= "rbxassetid://11871422222") then
						exitTo = 1
						break
					end
				end

				if exitTo == 1 then
					local now = os.clock()

					while context.gameApi():IsRbcRoundRunning() and os.clock() - now < 300 do
						if context.RunService.Heartbeat:Wait() then
							local hasSpareDrive = nil

							for k in pairs(context.cfg().rbc.usedrives) do
								local driveCount = context.inventory():Get(k .. " Drive", true) or 0
								context.inventory().time[k .. " Drive"] = nil

								if driveCount > 1 then
									hasSpareDrive = true
								end

								if driveCount > 0 and context.inventory():Use(k .. " Drive", true) then
									task.wait(0.25)
								end
							end

							if hasSpareDrive then
								task.wait(0.5)
								context.getHumanoid().Health = 0
								context.localPlayer.CharacterAdded:Wait()
								task.wait(1)
								continue
							end
						end

						break
					end
				end

				context.rbc.disableusedrives = true
			end

			local mainFrame = context.rbc.challenge.MainFrame
			local currentRound = tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")) or 25
			context.rbc.disableroundend = nil

			if not context.cfg().rbc.disableroundend or not (context.cfg().rbc.maxround <= currentRound) then
				if not (not context.cfg().rbc.stoproundend or not (context.cfg().rbc.maxround < currentRound)) then
					if context.rbc.starttime then
						local starttime = context.rbc.starttime
						local sinceStartClick = os.clock() - starttime

						if sinceStartClick < 0.25 then
							task.wait(0.25 - sinceStartClick)
						end
					end

					local now = os.clock()
					context.gameApi():Event("RoboBearRoundEnd", true)

					while context.gameApi():IsRbcRoundRunning() and os.clock() - now < 2 do
						context.RunService.Heartbeat:Wait()
					end

					error("return", 0)
				end
			else
				context.rbc.disableroundend = true
			end

			if
				not (
					not context.cfg().toys.stickerstacker
					or not (not not (context.state().bees >= 15) and not context.buffs()["Sticker Stacker"])
				)
			then
				local ok3 = not context.toyUse().time["Sticker Stacker"]

				if not ok3 then
					local stickerStacker = context.toyUse().time["Sticker Stacker"]
					ok3 = not not (os.clock() - stickerStacker > 30)
				end

				if ok3 then
					context.useToyTimed("Sticker Stack")
				end
			end

			local now = os.clock()
			local incompleteLabels = {}
			local convertTasks = {}
			local cogmowerTasks = {}
			local megaMechsquitoTasks = {}
			local mechsquitoTasks = {}
			local gooTasks = {}
			local pollenTasks = {}

			for _, child in ipairs(mainFrame.TaskFrame:GetChildren()) do
				if not (not string.find(child.Name, "ProgressBar") or not child.Visible) then
					local textLabel = child.TextLabel
					local text = textLabel.Text

					if not string.find(text, "Complete") then
						table.insert(incompleteLabels, textLabel)

						if
							not (
								not string.find(text, "Collect") and not string.find(text, "Make")
								or not string.find(text, "Pollen") and not string.find(text, "Honey")
							)
						then
							local text2 = context.findMatch(context.questData.pollentypes, text)

							table.insert(pollenTasks, {
								Text = textLabel,
								Pollen = text2 and context.findMatch({ "Blue", "Red", "White" }, text2) or nil,
								Field = context.findMatch(context.availableFields, text, true),
							})
						elseif not (not string.find(text, "Collect") or not string.find(text, "Goo")) then
							local text2 = context.findMatch(context.questData.pollentypes, text)

							table.insert(gooTasks, {
								Text = textLabel,
								Pollen = text2 and context.findMatch({ "Blue", "Red", "White" }, text2) or nil,
								Field = context.findMatch(context.availableFields, text, true),
							})
						elseif string.find(text, "Convert") then
							table.insert(convertTasks, textLabel)
						elseif string.find(text, "Defeat") then
							if string.find(text, "Cogmower") then
								table.insert(cogmowerTasks, textLabel)
							elseif not string.find(text, "Mega Mechsquito") then
								if string.find(text, "Mechsquito") then
									table.insert(mechsquitoTasks, textLabel)
								end
							else
								table.insert(megaMechsquitoTasks, textLabel)
							end
						end
					end
				end
			end

			table.sort(pollenTasks, function(taskA, taskB)
				return context.rbc.Priority(taskA, context.cfg().rbc.preset)
					< context.rbc.Priority(taskB, context.cfg().rbc.preset)
			end)

			local exitTo2 = nil

			while true do
				if not context.gameApi():IsRbcRoundRunning() or not (os.clock() - now < 300) then
					exitTo2 = 1
					break
				else
					if not context.RunService.Heartbeat:Wait() then
						exitTo2 = 1
						break
					else
						local v140 = nil
						local needGumdrops = nil
						local hasPollenQuest = nil

						for _, convertTask in ipairs(convertTasks) do
							if not string.find(convertTask.Text, "Complete") then
								if context.bagPercent() > 50 then
									context.convertHoney()
									break
								else
									local value = context.localPlayer.CoreStats.Pollen.Value
									if
										tonumber(string.match(string.gsub(convertTask.Text, ",", ""), "%d+")) < value
									then
										context.convertHoney()
										break
									end
								end
							end
						end

						local cogmowerTask = nil

						for _, cogTaskEntry in ipairs(cogmowerTasks) do
							if not string.find(cogTaskEntry.Text, "Complete") then
								cogmowerTask = cogTaskEntry
								break
							end
						end

						if
							not cogmowerTask and (not context.cfg().rbc.goldcogmowers or not (currentRound < 20))
							or not context.rbc:HandleCogmowers(cogmowerTask)
						then
							if
								not context.cfg().convert.convertHoney
									and not context.cfg().convert.convertHiveBalloon
								or not context.shouldConvert(true)
							then
								if
									not (
										not context.cfg().toys.stickerstacker
										or not (
											not not (context.state().bees >= 15)
											and not context.buffs()["Sticker Stacker"]
										)
									)
								then
									local ok4 = not context.toyUse().time["Sticker Stacker"]

									if not ok4 then
										local stickerStacker = context.toyUse().time["Sticker Stacker"]
										ok4 = not not (os.clock() - stickerStacker > 30)
									end

									if ok4 then
										context.useToyTimed("Sticker Stack")
									end
								end

								for _, pollenTask in ipairs(pollenTasks) do
									if not string.find(pollenTask.Text.Text, "Complete") then
										if not (not pollenTask.Field and not pollenTask.Pollen) then
											v140 = { Field = pollenTask.Field, Pollen = pollenTask.Pollen }
										end

										hasPollenQuest = true
										break
									end
								end

								if
									not v140 and context.cfg().rbc.preset == "Red"
									or not (not v140 or v140.Pollen ~= "Red")
								then
									local homepageMatched = nil

									if context.cfg().rbc.homepage then
										for _, child in ipairs(context.rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if
													not (
														not string.find(text, "Homepage")
														or not (
															context.cfg().rbc.homepagemin
															<= tonumber(string.match(text, "%d+"))
														)
													)
												then
													homepageMatched = true
													v140 = { Field = "Mushroom Field", Pollen = "Red" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										v140 = { Field = context.cfg().rbc.bestredfield, Pollen = "Red" }
									end
								elseif
									not v140 and context.cfg().rbc.preset == "Blue"
									or not (not v140 or v140.Pollen ~= "Blue")
								then
									local homepageMatched = nil

									if context.cfg().rbc.homepage then
										for _, child in ipairs(context.rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if
													not (
														not string.find(text, "Homepage")
														or not (
															context.cfg().rbc.homepagemin
															<= tonumber(string.match(text, "%d+"))
														)
													)
												then
													homepageMatched = true
													v140 = { Field = "Blue Flower Field", Pollen = "Blue" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										if
											not (
												context.cfg().rbc.bestbluefield ~= "Stump Field"
												or context.mobCooldown(context.monsterSpawners().StumpSnail)
											)
										then
											context.cfg().rbc.bestbluefield = "Pine Tree Forest"
										end

										v140 = { Field = context.cfg().rbc.bestbluefield, Pollen = "Blue" }
									end
								elseif
									not v140 and context.cfg().rbc.preset == "White"
									or not (not v140 or v140.Pollen ~= "White")
								then
									local homepageMatched = nil

									if context.cfg().rbc.homepage then
										for _, child in ipairs(context.rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if
													not (
														not string.find(text, "Homepage")
														or not (
															context.cfg().rbc.homepagemin
															<= tonumber(string.match(text, "%d+"))
														)
													)
												then
													homepageMatched = true
													v140 = { Field = "Dandelion Field", Pollen = "White" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										if
											not (
												context.cfg().rbc.bestwhitefield ~= "Coconut Field"
												or context.mobCooldown(context.monsterSpawners().CoconutCrab)
											)
										then
											context.cfg().rbc.bestwhitefield = "Spider Field"
										end

										v140 = { Field = context.cfg().rbc.bestwhitefield, Pollen = "White" }
									end
								end

								if not (not context.cfg().rbc.mask and not context.cfg().rbc.tool) then
									local pollen = v140.Pollen and string.lower(v140.Pollen)
										or v140.Field == "Mountain Top Field" and (context.cfg().rbc.preset == "Red" or context.cfg().rbc.preset == "Blue") and string.lower(
											context.cfg().rbc.preset
										)
										or context.findMatch(context.rbc.red, v140.Field) and "red"
										or context.findMatch(context.rbc.blue, v140.Field) and "blue"
										or context.findMatch(context.rbc.white, v140.Field) and "white"

									if not (not pollen or not context.cfg().rbc.mask) then
										if
											not context.localPlayer.Character:FindFirstChild(
												context.cfg().rbc[pollen .. "mask"]
											)
										then
											context.equipAccessory(context.cfg().rbc[pollen .. "mask"], true)
										end
									end

									if not (not pollen or not context.cfg().rbc.tool) then
										if
											not context.localPlayer.Character:FindFirstChild(
												context.cfg().rbc[pollen .. "tool"]
											)
										then
											context.equipCollector(context.cfg().rbc[pollen .. "tool"], true)
										end
									end

									if context.distanceTo(context.locations.GummyBearShop) < 500 then
										context.getHumanoid().Health = 0
										context.localPlayer.CharacterAdded:Wait()
										task.wait(1)
									end
								end

								if context.cfg().rbc.goomethod == "Gumdrops" then
									for _, gooTask in ipairs(gooTasks) do
										if
											not string.find(gooTask.Text.Text, "Complete")
											and (
												not gooTask.Pollen and not gooTask.Field
												or not (
													gooTask.Field ~= v140.Field
													and (not gooTask.Pollen or gooTask.Pollen ~= v140.Pollen)
												)
											)
										then
											needGumdrops = true
										end
									end
								end

								context.reportStatus(1, v140.Field)
								context.setField(v140.Field)
								context.goToField()

								if not (v140.Field ~= "Mountain Top Field" or not context.tracked().mondo) then
									context.killMondo(true, true)
								end

								if context.cfg().combat.avoidmobs then
									context.getAggroMobs()
								end

								if
									not (
										not context.cfg().autofarm.autosprinkler
										or context.farmState.field == v140.Field
									)
								then
									context.farmState:Handle()
								end

								if
									not context.cfg().rbc.materialsenabled
									or not context.cfg().rbc.materials.Stinger
									or not context.cfg().rbc.materials.Stinger[1]
								then
									if context.cfg().rbc.materialsenabled then
										context.useItems({
											RBC = true,
											Field = hasPollenQuest,
											Round = "Round "
												.. tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")),
										})
									end
								else
									local mobFlags = {}

									for _, cogTaskItem in ipairs(cogmowerTasks) do
										if not string.find(cogTaskItem.Text, "Complete") then
											mobFlags["Quest Cogmowers"] = true
											break
										end
									end

									for _, megaTaskItem in ipairs(megaMechsquitoTasks) do
										if not string.find(megaTaskItem.Text, "Complete") then
											mobFlags["Quest Mega Mechsquitoes"] = true
											break
										end
									end

									for _, mechTaskItem in ipairs(mechsquitoTasks) do
										if not string.find(mechTaskItem.Text, "Complete") then
											mobFlags["Quest Mechsquitoes"] = true
											break
										end
									end

									for k in pairs(context.tracked().cogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Cogmowers"] = true
												break
											end
										end
									end

									for k in pairs(context.tracked().mech) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Mechsquitoes"] = true
												break
											end
										end
									end

									for k in pairs(context.tracked().megamech) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Mega Mechsquitoes"] = true
												break
											end
										end
									end

									for k in pairs(context.tracked().cogturrets) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags.Cogturrets = true
												break
											end
										end
									end

									context.useItems({
										RBC = true,
										Mobs = mobFlags,
										Field = hasPollenQuest,
										Round = "Round " .. tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")),
									})
								end

								if needGumdrops then
									context.useItems({ Skip = true, Gumdrops = true })
								end

								if context.cfg().face.shiftlock then
									context.input:handleShiftLock(true)
								end

								local avoidMap = {}
								local position2 = nil

								if not context.cfg().rbc.trackmobs then
									for k in pairs(context.tracked().cogturrets) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)

											if not (not field or field.Name ~= v140.Field) then
												avoidMap[Body.Position] = 15
												position2 = position2 or Body.Position
											end
										end
									end

									for k in pairs(context.tracked().goldcogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)

											if not (not field or field.Name ~= v140.Field) then
												avoidMap[Body.Position] = 20
												position2 = position2 or Body.Position
											end
										end
									end

									for k in pairs(context.tracked().cogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = context.getFieldAt(Body.Position)

											if not (not field or field.Name ~= v140.Field) then
												avoidMap[Body.Position] = 20
												position2 = position2 or Body.Position
											end
										end
									end
								else
									for k, entityGroup in
										pairs(
											getupvalue(require(context.ReplicatedStorage.LocalFlyingEntity).Destroy, 3)
										)
									do
										if not (k == "Bee" or k == "Mechsquito") then
											for k2 in pairs(entityGroup) do
												if k2.Alive then
													local field = context.getFieldAt(k2.Pos)

													if not (not field or field.Name ~= v140.Field) then
														avoidMap[k2.Pos] = 20
														position2 = position2 or k2.Pos

														if not (not k2.Moving or not k2.PosNext) then
															context.rbc.Avoid(avoidMap, k2.Pos, k2.PosNext, 10)
														end
													end
												end
											end
										end
									end
								end

								for k in pairs(context.tracked().cogsaws) do
									context.rbc.Avoid(avoidMap, k.Start, k.End, 10)
								end

								if not position2 then
									context.farmStep({ rbc = true })
								else
									context.farmStep({
										rbc = true,
										avoid = avoidMap,
										skipoverlap = true,
										origin = position2,
										range = 50,
									})
								end
							elseif context.shouldConvert() then
								context.convertHoney()
							end

							continue
						end
					end

					break
				end
			end

			if exitTo2 ~= 1 then
				rbcAmuletCheck()
				return
			end

			if context.cfg().rbc.enabled then
				task.wait(0.2)
				rbcAmuletCheck()
			end
		elseif
			not (not context.inventory():Has({ ["Robo Pass"] = 1 }, true) and not context.inventory():Has({ Cog = 1 }))
		then
			if context.rbc.disableroundend then
				context.controls["Auto RBC"].Set(false)
				context.rbc.disableroundend = nil
				context.rbc.DefaultMask()
				return
			end

			if not (not context.cfg().combat.killcrab or context.state().bees ~= 35) then
				local ok2 = not context.toyUse().time.crab

				if not ok2 then
					local crab = context.toyUse().time.crab
					ok2 = not not (os.clock() - crab > 600)
				end

				if ok2 then
					if not context.mobCooldown(context.monsterSpawners().CoconutCrab) then
						context.runCombatTasks()
					end
				end
			end

			if context.cfg().puffshrooms.enabled then
				context.farmPuffshroom()
			end

			if
				(
					not context.cfg().autofarm.autopopstar
					or not context.buffs()["Pop Star Aura"] and not context.buffs()["Tidal Surge"]
				)
				and (not context.cfg().autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"])
				and (not context.cfg().autofarm.autogummystar or not context.buffs()["Gummy Star Aura"])
			then
				if
					not (
						not context.cfg().autofarm.farmfireflies
						or not (context.Lighting.ClockTime >= 19 or not not (context.Lighting.ClockTime <= 5))
					)
				then
					context.farmFireflies()
				end

				if context.cfg().sprouts.enabled then
					context.farmSprouts()
				end

				local interrupt = context.cfg().toys.interrupt
					or context.state().conversions >= context.cfg().toys.conversions
				local intwhitelist = context.cfg().toys.intwhitelist

				if not interrupt and not intwhitelist then
					if not (not context.cfg().toys.enabled or not context.cfg().toys.wealthclock) then
						context.toyUse():Do("Wealth Clock")
					end
				else
					if not (not interrupt and not intwhitelist.Combat) then
						context.runMobTasks()
					end

					if not (not context.cfg().planters.enabled or not interrupt and not intwhitelist.Planters) then
						context.planterRewards()
					end

					if not (not context.cfg().toys.enabled or not interrupt and not intwhitelist.Toys) then
						context.useDispensers()
					end

					if interrupt then
						context.state().conversions = 0
					end
				end
			end

			if context.cfg().rbc.precise then
				local activeChallenge = context.gameApi():Cache({ "RoboChallenges", "ActiveChallenge" })
				local precision = context.buffs().Precision

				if
					(
						context.cfg().rbc.precisemin == 1
						or not (not activeChallenge or not (context.cfg().rbc.precisemin <= activeChallenge.Round))
					) and (not precision or precision.Text.Text ~= "x10" or precision.Percent.Size.Y.Scale < 0.5)
				then
					context.logger().log("Maintaining 10x Precision")
					context.setField("Rose Field")
					local now = os.clock()

					while
						not (
							not (os.clock() - now < 90)
							or not (
								not context.buffs().Precision
								or context.buffs().Precision.Text.Text ~= "x10"
								or context.buffs().Precision.Percent.Size.Y.Scale < 0.5
							)
						)
					do
						if not context.RunService.Heartbeat:Wait() then
							break
						end

						if
							not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
							or not context.shouldConvert(true)
						then
							context.reportStatus(1, "Rose Field")
							context.goToField()

							if context.cfg().combat.avoidmobs then
								context.getAggroMobs()
							end

							if
								not (
									not context.cfg().autofarm.autosprinkler
									or context.farmState.field == context.currentField().Name
								)
							then
								context.farmState:Handle()
							end

							if context.cfg().face.shiftlock then
								context.input:handleShiftLock(true)
							end

							context.farmStep({ nowait = true })
						elseif context.shouldConvert() then
							context.convertHoney()
						end
					end
				end
			end

			local buyAttempts = 0
			local cacheData = context.gameApi():Cache()
			local Cog = context.inventory():Get("Cog", true) or 0
			context.inventory().time.Cog = nil

			while Cog >= 50 and buyAttempts < 5 do
				if context.RunService.Heartbeat:Wait() then
					buyAttempts += 1
					local bestDrive = nil

					for k in pairs(context.cfg().rbc.buydrives) do
						local driveCount = context.inventory():Get(k .. " Drive", true) or 0
						context.inventory().time[k .. " Drive"] = nil

						if
							not (
								not (driveCount < 5)
								or not (
									(
										not bestDrive
										or not (
											(not (driveCount < bestDrive.amount) or k == "Glitched")
											and (bestDrive.drive ~= "Glitched" or k == "Glitched")
										)
									) and (k ~= "Glitched" or not (Cog < 100))
								)
							)
						then
							bestDrive = { drive = k, amount = driveCount }
						end
					end

					if bestDrive then
						local drivePurchase =
							{ Category = "Bundle", Type = "Robo Bear " .. bestDrive.drive .. " Drive", Amount = 1 }

						if
							(bestDrive.drive ~= "Glitched" or cacheData.RoboChallenges.HighestRound > 14)
							and context.gameApi():CanBuy(cacheData, nil, drivePurchase)
						then
							local vector2 = Vector3.new(-473, 61, 111)
							context.logger().log("Buying", bestDrive.drive, "Drive")

							if context.distanceTo(vector2) > 10 then
								context.goTo(vector2, "Digital Bee Shop")
							end

							task.wait(0.25)
							context.gameApi():Event("ItemPackageEvent", "Purchase", drivePurchase)
							cacheData = context.gameApi():CacheUpdate()
							Cog = context.inventory():Get("Cog") or 0
							context.inventory().time.Cog = nil
						end

						continue
					end
				end

				break
			end

			local dialog = context.gameGui.Dialog
			local roboBear = workspace.NPCs["Robo Bear"]
			context.goTo(roboBear.Platform.Position, "Robo Bear")

			if
				not (
					not context.rbc.frame.Visible
					and (not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Cog Amulet"))
				)
			then
				context.handleAmuletPopup(context.rbc.frame)
			end

			context.input:open(dialog, "Robo Bear", "NPCs", roboBear)
			local optionFrame = dialog.OptionFrame

			if not (not optionFrame.Visible or not optionFrame.Option2.Visible) then
				context.input:pressButton(optionFrame.Option2, true, true)
				local now = os.clock()

				while
					not string.find(dialog.TextBox.Text, "BEEP")
					and not string.find(dialog.TextBox.Text, "Welcome User")
					and os.clock() - now < 2
				do
					context.RunService.Heartbeat:Wait()
				end
			end

			if
				not string.find(dialog.TextBox.Text, "BEEP") and not string.find(dialog.TextBox.Text, "Welcome User")
			then
				context.controls["Auto RBC"].Set(false)
				context.skipDialog(dialog, true)
				context.rbc.DefaultMask()
			else
				local optionFrame2 = dialog.OptionFrame
				local now = os.clock()

				while not (not dialog.Visible or not (os.clock() - now < 10)) do
					if not optionFrame2.Visible then
						local incrementDialogue = context.localPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
						context.secureCall()(incrementDialogue.Invoke, incrementDialogue)
						context.RunService.Heartbeat:Wait()
					else
						context.input:pressButton(
							string.find(optionFrame2.Option1.Text, "Give Present") and optionFrame2.Option2
								or optionFrame2.Option1,
							true,
							true
						)
					end
				end

				local now2 = os.clock()

				while not context.rbc.frame.Visible and os.clock() - now2 < 2 do
					context.RunService.Heartbeat:Wait()
				end

				if context.rbc.frame.Visible then
					context.rbc.disableusedrives = nil
					rbcAmuletCheck()
				end
			end
		elseif not context.cfg().rbc.buypass or not (context.state().bees >= 30) then
			if not (not context.cfg().rbc.mask and not context.cfg().rbc.tool) then
				context.rbc.DefaultMask()
			end
		else
			local ok = context.cfg().rbc.passcooldown == 0 or not context.rbc.pass

			if not ok then
				local pass = context.rbc.pass
				ok = context.cfg().rbc.passcooldown * 60 < os.clock() - pass
			end

			if ok then
				if
					not context.inventory():Has({ Ticket = 50, ["Robo Pass"] = "lessthan10" })
					or not context.toyUse():Do("Robo Pass Dispenser")
				then
					if not (not context.cfg().rbc.mask and not context.cfg().rbc.tool) then
						context.rbc.DefaultMask()
					end
				else
					context.inventory().time["Robo Pass"] = nil
					context.inventory().time.Ticket = nil
					context.rbc.pass = os.clock()
					task.wait(0.2)
					rbcAmuletCheck()
				end
			elseif not (not context.cfg().rbc.mask and not context.cfg().rbc.tool) then
				context.rbc.DefaultMask()
			end
		end
	end
	return rbcAmuletCheck
end
