return function(context)
	local tokenFilter = {
		ignored = {
			AquaWave = true,
			BeamShot = true,
			BeesmasLightsFallingStar = true,
			Bubble = true,
			BubbleBloatCollect = true,
			CCRocket = true,
			CCRocketCrosshairs = true,
			CCRocketCrosshairsOld = true,
			DiamondDrain = true,
			EggShield = true,
			FallingCoal = true,
			FallingCoconut = true,
			FallingSnowflake = true,
			FallingStar = true,
			FieldRectPulses = true,
			FieldStar = true,
			GoldenRake = true,
			GummyStar = true,
			Gummyball = true,
			HoneyHammer = true,
			InspireStar = true,
			JellyBeanToss = true,
			KickableCoconut = true,
			KickedComboCoconut = true,
			LocalFlames = true,
			MechsquitoShot = true,
			MythicMeteor = true,
			OrbExplode = true,
			PartyPopper = true,
			PetalShuriken = true,
			PluckedPetal = true,
			PopStar = true,
			PorcelainDipperAbility = true,
			PuffshroomSporeThrow = true,
			RectPulse = true,
			RingPulse = true,
			ScorchingStar = true,
			SnowballThrow = true,
			SnowflakeBreeze = true,
			SpotlightBeam = true,
			StarSaw = true,
			StarShowerGuide = true,
			StickerTokenBeam = true,
			SweepArch = true,
			Triangulate = true,
			WaterRipple = true,
		},
		dupedmap = {
			["rbxassetid://1472425802"] = "dupedbear",
			["rbxassetid://1472580249"] = "dupedbear",
			["rbxassetid://1472532912"] = "dupedbear",
			["rbxassetid://2032949183"] = "dupedbear",
			["rbxassetid://1472491940"] = "dupedbear",
			["rbxassetid://1489734171"] = "dupedbear",
			["rbxassetid://1837410537"] = "dupedbear",
			["http://www.roblox.com/asset/?id=5877939956"] = "dupedsmiley",
		},
		list = {},
		LocalFX = function(owner, effectName, effectData)
			if effectName == "Lob" then
				if effectData.Caught then
					context.tracked().lobs[effectData.Caught] = nil
				elseif
					context.cfg().autofarm.farmlobs
					and not effectData.Bounce
					and effectData.ID
					and effectData.Start
					and effectData.Goal
					and effectData.Icon
				then
					local now = os.clock()
					local serverTime = workspace:GetServerTimeNow()
					local remaining = (effectData.StartTime or serverTime) + (effectData.FlightTime or 2) - serverTime

					for id, lob in pairs(context.tracked().lobs) do
						if lob.End <= now then
							context.tracked().lobs[id] = nil
						end
					end

					if remaining > 0 then
						context.tracked().lobs[effectData.ID] = {
							ID = effectData.ID,
							Position = effectData.Goal,
							Icon = effectData.Icon,
							End = now + remaining,
						}
					end
				end
			end

			if effectName == "Bubble" then
				local action = effectData.Action or "Spawn"
				local id = effectData.ID
				local cfg = context.cfg()

				if action == "Pop" then
					context.tracked().bubbles[id] = nil
				elseif action == "TurnGold" then
					local bubble = context.tracked().bubbles[id]
					if bubble then
						bubble.Gold = true
					end
				elseif
					action == "Spawn"
					and (
						cfg.antilag.particles
						or cfg.autofarm.farmbubbles
						or cfg.autofarm.autopopstar
						or cfg.face.bubbles
						or cfg.face.gbubbles
					)
				then
					local duration = effectData.Dur or 4
					local bubble = {
						Name = true,
						ID = id,
						Position = effectData.Pos,
						Gold = effectData.Gold,
						End = os.clock() + duration,
					}
					context.tracked().bubbles[id] = bubble
					context.setThreadCount(context.threadCount() + 1)
					local threadId = context.threadCount()
					context.threads.list[threadId] = task.delay(duration, function()
						if context.tracked() and context.tracked().bubbles[id] == bubble then
							context.tracked().bubbles[id] = nil
						end
						context.threads.list[threadId] = nil
					end)
				end

				return not cfg.antilag.particles
			end

			if
				effectName ~= "LocalTargetPracticeBeam"
				or effectData.Action ~= "Make"
				or effectData.Player ~= context.localPlayer
			then
				if effectName ~= "LocalTargetPracticeBeam" or effectData.Action ~= "Touch" then
					if
						not (
							(effectName ~= "LocalTargetPracticeBeam" or effectData.Action ~= "TurnPurple")
								and (effectName ~= "PrecisionPopUp" or effectData.Player ~= context.localPlayer)
							or context.cfg().antilag.precise
						)
					then
						return true
					end

					if effectName == "CogSawProjectile" then
						local sawEntry = { Start = effectData.Pos1, End = effectData.Pos2 }
						context.setThreadCount(context.threadCount() + 1)
						context.tracked().cogsaws[sawEntry] = true

						context.threads.list[context.threadCount()] = task.delay(
							effectData.EndTime - workspace.ServerTime.Value,
							function()
								if context.tracked() then
									context.tracked().cogsaws[sawEntry] = nil
								end
							end
						)

						return true
					end

					if
						not (
							effectName == "LocalTargetPracticeBeam"
							or effectName == "Precise Shot"
							or effectName == "PrecisionPopUp"
						)
					then
						if not context.cfg().antilag.particles then
							return true
						end

						if
							effectName ~= "FallingCoconut"
							or effectData.Target ~= context.localPlayer and not effectData.Combo
						then
							if
								(effectName == "FallingStar" or effectName == "BeesmasLightsFallingStar")
								and effectData.Target == context.localPlayer
							then
								local showerEntry = { Name = true, Position = effectData.Pos, Start = os.time() }
								context.setThreadCount(context.threadCount() + 1)
								context.tracked().showers[showerEntry] = true

								context.threads.list[context.threadCount()] = task.delay(2, function()
									if context.tracked() then
										context.tracked().showers[showerEntry] = nil
									end
								end)
							elseif
								not (
									effectName ~= "LocalFlames"
									or effectData.A ~= "N"
									or effectData.PID ~= context.localPlayer.UserId
								)
							then
								local flameEntry = context.tracked().flames[effectData.P]

								if not flameEntry then
									local flameData = {
										Name = true,
										Position = effectData.P,
										Size = 1.4 + 0.35 * (math.min(effectData.T, 6) - 1) / 5,
										T = math.min(effectData.T, 6),
										Dark = effectData.D,
									}

									context.tracked().flames[effectData.P] = flameData
									context.setThreadCount(context.threadCount() + 1)

									context.threads.list[context.threadCount()] = task.delay(flameData.T, function()
										if not (not context.tracked() or flameData.Dark) then
											context.tracked().flames[effectData.P] = nil
										end
									end)

									context.setThreadCount(context.threadCount() + 1)

									context.threads:Add(context.threadCount(), function()
										while not (not task.wait(1) or not context.tracked()) do
											if not context.tracked().flames[effectData.P] then
												break
											end
											flameData.T = flameData.T - 1
											flameData.Size = 1.4 + 0.35 * (flameData.T - 1) / 5
										end
									end)
								else
									context.setThreadCount(context.threadCount() + 1)
									flameEntry.Dark = effectData.D
									flameEntry.T = math.min(effectData.T, 6)

									context.threads.list[context.threadCount()] = task.delay(flameEntry.T, function()
										if context.tracked() then
											context.tracked().flames[effectData.P] = nil
										end
									end)
								end
							elseif effectName == "MythicMeteor" then
								local meteorEntry =
									{ Name = true, Position = effectData.Pos, Size = Vector2.new(effectData.Radius, 0) }
								context.setThreadCount(context.threadCount() + 1)
								context.tracked().meteors[meteorEntry] = true

								context.threads.list[context.threadCount()] = task.delay(
									effectData.FallDuration,
									function()
										if context.tracked() then
											context.tracked().meteors[meteorEntry] = nil
										end
									end
								)
							elseif
								not (
									effectName ~= "FieldStar"
									or not (
										(effectData.Action == "Make" or effectData.Action == "Destroy")
										and effectData.Type == "Guiding Star"
									)
								)
							then
								context.tracked().guiding[effectData.Zone] = effectData.Action == "Make" and 1 or nil
							elseif effectName ~= "PluckedPetal" then
								if not owner.ignored[effectName] then
									return true
								end
							else
								local petalEntry = {
									Name = true,
									ID = effectData.ID,
									ZoneName = effectData.ZoneName,
									Position = effectData.GoalPos,
								}
								context.setThreadCount(context.threadCount() + 1)
								context.tracked().petals[petalEntry] = true

								context.threads.list[context.threadCount()] = task.delay(
									effectData.Duration or 2,
									function()
										if context.tracked() then
											context.tracked().petals[petalEntry] = nil
										end
									end
								)
							end
						elseif effectData.Radius == 20 then
							local trackedEntry = { Name = true, Position = effectData.Pos }

							if context.state().coconuts then
								context.state().coconuts = context.state().coconuts + 1
							end

							context.setThreadCount(context.threadCount() + 1)
							context.tracked().crabcoconuts[trackedEntry] = os.time()

							context.threads.list[context.threadCount()] = task.delay(2.6, function()
								if context.tracked() then
									context.tracked().crabcoconuts[trackedEntry] = nil
								end
							end)
						elseif
							effectData.Radius ~= 13
							or not effectData.Friendly
							or not effectData.Combo
							or not context.cfg().autofarm.farmcombococonuts
						then
							if not (effectData.Radius ~= 13 or not effectData.Friendly) then
								local coconutEntry = { Name = true, Position = effectData.Pos, Start = os.time() }
								context.setThreadCount(context.threadCount() + 1)
								context.tracked().coconuts[coconutEntry] = true

								context.threads.list[context.threadCount()] = task.delay(effectData.Dur, function()
									if context.tracked() then
										context.tracked().coconuts[coconutEntry] = nil
									end
								end)
							end
						else
							local comboCoconutEntry =
								{ Name = true, Position = effectData.Pos, Points = effectData.Points }
							context.setThreadCount(context.threadCount() + 1)
							context.tracked().combococonuts[comboCoconutEntry] = true

							context.threads.list[context.threadCount()] = task.delay(effectData.Dur, function()
								if context.tracked() then
									context.tracked().combococonuts[comboCoconutEntry] = nil
								end
							end)
						end
					end
				else
					local preciseEntry = context.tracked().precise2[effectData.ID]

					if preciseEntry then
						preciseEntry.Touched = true
					end

					if not context.cfg().antilag.precise then
						return true
					end
				end
			else
				context.tracked().precise2[effectData.ID] =
					{ Name = true, ID = effectData.ID, Position = effectData.Pos, Mark = effectData.Mark }
				context.tracked().precisegroup[effectData.ID] = effectData.FEID
				context.setThreadCount(context.threadCount() + 1)

				context.threads.list[context.threadCount()] = task.delay(2.5, function()
					if context.tracked() then
						context.tracked().precise2[effectData.ID] = nil
						context.tracked().precisegroup[effectData.ID] = nil
					end
				end)

				if not context.cfg().antilag.precise then
					return true
				end
			end
		end,
		ClientCall = function(callName, callArg)
			if callName == "CompleteQuest" or callName == "CompleteQuestFromPool" then
				setthreadidentity(8)
				local stats = context.discord.stats
				stats["Quests Done"] = stats["Quests Done"] + 1
				local questInfo = callName == "CompleteQuest"
					and context.secureCall()(context.gameApi().Quests.Get, nil, callArg)
				local displayName = callName == "CompleteQuest" and questInfo and questInfo.DisplayName or callArg
				local npc = callName == "CompleteQuest" and questInfo and questInfo.NPC or callArg
				local v122 = callName == "CompleteQuestFromPool"
						and context.gameApi():Cache({ "Totals", "QuestPoolCounts", npc })
					or npc == "Black Bear" and table.find(context.questData().blackbear, displayName)
					or npc == "Mother Bear" and table.find(context.questData().motherbear, displayName)
					or npc == "Panda Bear" and table.find(context.questData().pandabear, displayName)
					or npc == "Science Bear" and table.find(context.questData().sciencebear, displayName)
					or npc == "Dapper Bear" and table.find(context.questData().dapperbear, displayName)
					or npc == "Spirit Bear" and table.find(context.questData().spiritbear, displayName)
					or 0

				if callName == "CompleteQuestFromPool" then
					local lastQuestName = context.gameApi():Cache({ "Quests", "PoolLastQuests", npc })
					local lastQuest = context.secureCall()(context.gameApi().Quests.Get, nil, lastQuestName)
					displayName = lastQuest.DisplayName or lastQuest.Name
				end

				context.discord.Send(
					string.gsub(string.gsub(displayName, npc .. ": ", ""), "Bear 2", "Bear"),
					(
						npc == "Polar Bear"
							and "Polar Power: " .. string.gsub(context.buffs().PolarBear.Text, "x", "") .. " <:PolarPower:1290695100439072798>"
						or "Total " .. string.gsub(npc, "Bear 2", "Bear") .. " Quests: " .. v122
					)
						.. "\nTimestamp: <t:"
						.. os.time()
						.. ":R>"
				)
			end
		end,
		StationSpawn = function(stationData)
			context.tracked().marks[stationData.Id] =
				{ Position = stationData.Model.Base.Position, Size = Vector2.new(stationData.Radius, 0) }
			local now = os.clock()

			while not stationData.Model:FindFirstChild("Sign") and os.clock() - now < 1 do
				context.RunService.Heartbeat:Wait()
			end

			if
				not (
					not context.tracked()
					or stationData.Model.Sign.FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=8173559749"
				)
			then
				context.tracked().precisemark[stationData.Id] = true
			end
		end,
		TokenSpawn = function(tokenData)
			if tokenData.Icon ~= "rbxassetid://1629547638" then
				local tokenEntry =
					{ Name = true, Position = tokenData.Pos, Rainbow = tokenData.Rainbow, Icon = tokenData.Icon }
				context.setThreadCount(context.threadCount() + 1)
				context.tracked().tokens[tokenEntry] = true

				context.threads.list[context.threadCount()] = task.delay(tokenData.Dur, function()
					if context.tracked() then
						context.tracked().tokens[tokenEntry] = nil
					end
				end)
			else
				local tokenEntry =
					{ Name = true, Position = tokenData.Pos, Rainbow = tokenData.Rainbow, Icon = tokenData.Icon }
				context.setThreadCount(context.threadCount() + 1)
				context.tracked().tokenlink[tokenEntry] = true

				context.threads.list[context.threadCount()] = task.delay(tokenData.Dur, function()
					if context.tracked() then
						context.tracked().tokenlink[tokenEntry] = nil
					end
				end)
			end
		end,
		DupedTokenSpawn = function(owner, tokenData)
			local tokenEntry =
				{ Name = true, ID = tokenData.ID, Position = tokenData.Pos, Icon = tokenData.Icon, Start = os.clock() }
			local listName = owner.dupedmap[tokenData.Icon] or "dupedtokens"
			context.tracked()[listName][tokenData.ID] = tokenEntry
			context.setThreadCount(context.threadCount() + 1)

			context.threads.list[context.threadCount()] = task.delay(
				tokenData.EndTime - workspace.ServerTime.Value,
				function()
					if context.tracked() then
						context.tracked()[listName][tokenData.ID] = nil
					end
				end
			)
		end,
		DupedTokenDestroy = function(tokenId)
			context.tracked().dupedbear[tokenId] = nil
			context.tracked().dupedsmiley[tokenId] = nil
			context.tracked().dupedtokens[tokenId] = nil
		end,
		DupedTokenCharge = function(tokenId)
			local tokenEntry = context.tracked().dupedbear[tokenId]
				or context.tracked().dupedsmiley[tokenId]
				or context.tracked().dupedtokens[tokenId]

			if tokenEntry then
				tokenEntry.ChargeStart = os.clock()
			end
		end,
		DupedTokenUncharge = function(tokenId)
			local tokenEntry = context.tracked().dupedbear[tokenId]
				or context.tracked().dupedsmiley[tokenId]
				or context.tracked().dupedtokens[tokenId]

			if tokenEntry then
				tokenEntry.ChargeStart = nil
			end
		end,
	}

	local watchLocalFX = function()
		local fx = require(context.ReplicatedStorage.LocalFX).ClientRun

		if not isfunctionhooked(fx) then
			local original

			original = hookfunction(
				fx,
				newcclosure(function(...)
					local args = { ... }
					if not args[1] or not args[2] or not context.tracked() or tokenFilter:LocalFX(args[1], args[2]) then
						return original(...)
					end
				end)
			)

			tokenFilter.list[fx] = true
			context.state().precise = true
			context.state().bubbleHook = true
		end
	end

	return tokenFilter, watchLocalFX
end
