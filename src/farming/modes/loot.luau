return function(context, pickOrdinary, pickFlameCluster, canReachBubble)
	return function(opts, tracked, autofarm, bestToken, fallbackToken, bestTarget)
		local linkDistance, tokenIsCached, icon, tokenDistance, buffName, buffTimeLeft, buffTile, timerStart, timerDur, scale, cloudDistance, fuzzDistance, bubbleDistance, scorchingStacks, scale2, leafDistance

		if not opts.combo then
			return pickOrdinary(opts, tracked, autofarm, bestToken, fallbackToken, bestTarget)
		end

		local comboamount = autofarm.comboamount
		local comboamount2 = tracked.comboamount

		if not (comboamount == 0 or not comboamount2) then
			local time = comboamount2.time

			if not (os.clock() - time > 30 or comboamount2.amount < comboamount) then
				for k in pairs(tracked.tokenlink) do
					if not opts.checkheight or math.abs(k.Position.Y - context.getRootPart().Position.Y) < 6 then
						if not opts.ignorefield or context.getFieldAt(k.Position) then
							if opts.ignorefield then
								continue
							end

							if context.getFieldAt(k.Position) ~= context.currentField() then
								continue
							end
						end

						if not opts.avoid or not context.isPathClear(k.Position, opts.avoid) then
							linkDistance = context.distanceTo(k.Position, true)

							if not bestToken or linkDistance < bestToken.d then
								bestToken = { d = linkDistance, v = k }
							end
						end
					end
				end

				if bestToken then
					return "Token", bestToken.v
				end

				for k in pairs(tracked.tokens) do
					tokenIsCached = k.Name == true
					icon = tokenIsCached and k.Icon or k.FrontDecal.Texture

					if
						not (
							not opts.loot2
								and not (not autofarm.ignorehoneytokens and not opts.loot or not (icon == "rbxassetid://1472135114" or icon == "rbxassetid://2028574353"))
							or not (
								(not opts.checkheight or math.abs(k.Position.Y - context.getRootPart().Position.Y) < 6)
								and not (
									(not opts.ignorefield or context.getFieldAt(k.Position))
										and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
									or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
								)
							)
						)
					then
						tokenDistance = context.distanceTo(k.Position, true)

						if
							not opts.ignoreprio
							and (not bestToken or tokenDistance < bestToken.d)
							and not (
								(not tokenIsCached or not k.Rainbow)
								and not (
									not tokenIsCached and k:FindFirstChild("Spots")
									or not (
										(not opts.loot or not context.tokenPriority.sprout[string.match(icon, "%d+")])
										and not (
											not opts.loot
											and context.tokenPriority.autofarm[string.match(icon, "%d+")]
										)
									)
								)
							)
						then
							bestToken = { d = tokenDistance, v = k }
						elseif not opts.range or (opts.origin - k.Position).magnitude < opts.range then
							buffName = context.buffNames[icon]
							buffTimeLeft = nil

							if buffName then
								buffTile = context.secureCall()(context.gameApi().BuffTile, buffName)

								if buffTile then
									timerStart = buffTile.TimerStart
									timerDur = buffTile.TimerDur
									buffTimeLeft = (buffTile.TimerDur - (os.time() - timerStart)) / timerDur
								end
							end

							if
								(
									not fallbackToken
									or not (
										(
											not buffTimeLeft
											or not (not fallbackToken.timeleft or buffTimeLeft < fallbackToken.timeleft)
										)
										and not (not fallbackToken.timeleft and tokenDistance < fallbackToken.d)
									)
								)
								and not (
									not opts.loot
									and not opts.skipoverlap
									and not (
										not context.cfg().autofarm.farmballoons2
											and not context.cfg().autofarm.farmmarks
										or context.questTasks:check(k.Position)
									)
								)
							then
								fallbackToken = { d = tokenDistance, v = k, timeleft = buffTimeLeft }
							end
						end
					end
				end

				if bestToken then
					return "Token", bestToken.v
				end

				if not opts.loot then
					if autofarm.farmclouds then
						scale = context.buffs().Cloud and context.buffs().Cloud.Size.Y.Scale or 0

						if scale < 0.25 then
							for k in pairs(tracked.clouds) do
								if
									not (
										(not opts.ignorefield or context.getFieldAt(k.Plane.Position))
											and not (not opts.ignorefield and context.getFieldAt(k.Plane.Position) == context.currentField())
										or not (not opts.avoid or not context.isPathClear(k.Plane.Position, opts.avoid))
									)
								then
									cloudDistance = context.distanceTo(k.Plane.Position, true)

									if not bestTarget or cloudDistance < bestTarget.d then
										bestTarget = { d = cloudDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Cloud", bestTarget.v
							end
						end
					end

					if autofarm.farmfuzzbombs then
						for k in pairs(tracked.fuzzbombs) do
							if
								not (
									not k:FindFirstChild("Plane")
									or not (
										(not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range)
										and not (
											(not opts.ignorefield or context.getFieldAt(k.Plane.Position))
												and not (not opts.ignorefield and context.getFieldAt(k.Plane.Position) == context.currentField())
											or not (
												not opts.avoid
												or not context.isPathClear(k.Plane.Position, opts.avoid)
											)
										)
									)
								)
							then
								fuzzDistance = context.distanceTo(k.Plane.Position, true)

								if not bestTarget or fuzzDistance < bestTarget.d then
									bestTarget = { d = fuzzDistance, v = k.Plane }
								end
							end
						end

						if bestTarget then
							return "Fuzz", bestTarget.v
						end
					end

					if
						not (
							not autofarm.farmbubbles
							and (
								not autofarm.autopopstar
								or not context.buffs()["Pop Star Aura"] and not context.buffs()["Tidal Surge"]
							)
						)
					then
						for k, bubble in pairs(tracked.bubbles) do
							if type(k) == "number" then
								k = bubble
							end

							if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
								if not opts.ignorefield or context.getFieldAt(k.Position) then
									if opts.ignorefield then
										continue
									end

									if context.getFieldAt(k.Position) ~= context.currentField() then
										continue
									end
								end

								if not opts.avoid or not context.isPathClear(k.Position, opts.avoid) then
									bubbleDistance = context.distanceTo(k.Position, true)

									if
										canReachBubble(k, bubbleDistance)
										and (not bestTarget or bubbleDistance < bestTarget.d)
									then
										bestTarget = { d = bubbleDistance, v = k }
									end
								end
							end
						end

						if bestTarget then
							return "Bubble", bestTarget.v
						end
					end

					if autofarm.farmfires then
						scale2 = context.buffs().Flame and context.buffs().Flame.Size.Y.Scale or 0

						if scale2 < 0.85 then
							local flameKind, flameTarget = pickFlameCluster(opts, tracked)
							if flameKind then
								return flameKind, flameTarget
							end
						elseif not (not autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"]) then
							if context.cfg().autofarm.scorchingscore == 0 then
								local flameKind, flameTarget = pickFlameCluster(opts, tracked)
								if flameKind then
									return flameKind, flameTarget
								end
							else
								scorchingStacks = tonumber(
									string.match(context.buffs()["Scorching Star Aura"].Text, "%d+")
								) or 0

								if scorchingStacks < context.cfg().autofarm.scorchingscore then
									local flameKind, flameTarget = pickFlameCluster(opts, tracked)
									if flameKind then
										return flameKind, flameTarget
									end
								end
							end
						end
					elseif not (not autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"]) then
						if context.cfg().autofarm.scorchingscore == 0 then
							local flameKind, flameTarget = pickFlameCluster(opts, tracked)
							if flameKind then
								return flameKind, flameTarget
							end
						else
							scorchingStacks = tonumber(string.match(context.buffs()["Scorching Star Aura"].Text, "%d+"))
								or 0

							if scorchingStacks < context.cfg().autofarm.scorchingscore then
								local flameKind, flameTarget = pickFlameCluster(opts, tracked)
								if flameKind then
									return flameKind, flameTarget
								end
							end
						end
					end

					if autofarm.farmtriangulate then
						for k in pairs(tracked.triangulate) do
							if
								(not opts.range or (opts.origin - k.Position).magnitude < opts.range)
								and not (
									(not opts.ignorefield or context.getFieldAt(k.Position))
										and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
									or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
								)
							then
								return "Triangulate"
							end
						end
					end
				end

				if fallbackToken then
					return "Token", fallbackToken.v
				end

				if not opts.loot and autofarm.farmleaves then
					for k in pairs(tracked.leaves) do
						if
							(not opts.range or (opts.origin - k.Position).magnitude < opts.range)
							and not (
								(not opts.ignorefield or context.getFieldAt(k.Position))
									and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
								or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
							)
						then
							leafDistance = context.distanceTo(k.Position, true)

							if not bestTarget or leafDistance < bestTarget.d then
								bestTarget = { d = leafDistance, v = k }
							end
						end
					end

					if bestTarget then
						return "Leaf", bestTarget.v
					end
				end

				return
			end
		end

		for k in pairs(tracked.combococonuts) do
			local comboDistance

			if opts.ignorefield then
				if not context.getFieldAt(k.Position) then
					if not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid)) then
						continue
					end
					comboDistance = context.distanceTo(k.Position, true)
					if not (not bestTarget or comboDistance < bestTarget.d) then
						continue
					end
					bestTarget = { d = comboDistance, v = k }
					continue
				end
			end

			if not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField() then
				if not opts.avoid or not context.isPathClear(k.Position, opts.avoid) then
					comboDistance = context.distanceTo(k.Position, true)

					if not bestTarget or comboDistance < bestTarget.d then
						bestTarget = { d = comboDistance, v = k }
					end
				end
			end
		end

		if not bestTarget then
			return pickOrdinary(opts, tracked, autofarm, bestToken, fallbackToken, bestTarget)
		end

		local comboCoconut = bestTarget.v

		if comboamount ~= 0 then
			tracked.comboamount = {
				time = os.clock(),
				amount = comboCoconut.Name == true and comboCoconut.Points or tonumber(
					string.match(comboCoconut.GuiAttach.Gui.TextLabel.Text, "%d+")
				) or 1,
			}
		end

		return "Combo Coconut", comboCoconut
	end
end
