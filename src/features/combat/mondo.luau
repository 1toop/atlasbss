return function(context)
	local function killMondo(v126, v127)
		local mondo = context.tracked().mondo

		if not mondo and context.cfg().combat.mondoprep then
			local text = workspace.Clock.SurfaceGui.TextLabel.Text
			local minutesText, secondsText = string.match(text, "(%d+):(%d+)")

			if not minutesText and not secondsText then
				secondsText = string.match(text, "%d+")
			end

			local secondsRemaining

			if not minutesText then
				secondsRemaining = tonumber(secondsText)
			else
				secondsRemaining = tonumber(minutesText) * 60 + tonumber(secondsText)
			end

			if not secondsRemaining or context.cfg().combat.mondopreptime < secondsRemaining then
				return
			end
			context.logger().log("Preparing to kill Mondo Chick")

			if
				not (
					not context.cfg().combat.demonmask
					or not context.cfg().combat.dmwhitelist
					or not context.cfg().combat.dmwhitelist["Mondo Chick"]
				)
			then
				if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
					context.equipAccessory("Demon Mask")
				end
			end

			context.setField("Mountain Top Field")
			local now = os.clock()

			while not context.tracked().mondo and os.clock() - now < 60 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end
				context.reportStatus(1, "Mountain Top Field")
				context.goToField()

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

				context.farmStep({})
			end

			if not context.tracked().mondo then
				return
			end
			mondo = context.tracked().mondo
		elseif not mondo then
			return
		end

		local HumanoidRootPart = mondo:FindFirstChild("HumanoidRootPart")
		if not HumanoidRootPart then
			return
		end

		if not v126 and context.cfg().combat.mondochicktime < 15 then
			local scale = nil

			for _, child in ipairs(mondo.Head.GuiAttachment.MonsterGui:GetChildren()) do
				if
					not (
						child.Name ~= "BarRow"
						or not child:FindFirstChild("Bar")
						or not string.find(child.Bar.NumberLabel.Text, "Time")
					)
				then
					scale = child.Bar.FillBar.Size.X.Scale
					break
				end
			end

			if not scale or context.cfg().combat.mondochicktime < scale * 15 then
				return
			end

			if
				not (
					not context.cfg().combat.demonmask
					or not context.cfg().combat.dmwhitelist
					or not context.cfg().combat.dmwhitelist["Mondo Chick"]
				)
			then
				if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
					context.equipAccessory("Demon Mask")
				end
			end
		end

		context.reportStatus(3)
		context.setField("Mountain Top Field")

		if not v126 then
			context.logger().log("Killing Mondo Chick")
		end

		local exitTo = nil

		while true do
			if not mondo.Parent then
				exitTo = 1
				break
			else
				if not context.RunService.Heartbeat:Wait() then
					exitTo = 1
					break
				else
					if context.getFieldAt(context.getRootPart().Position) ~= context.currentField() then
						local position2 = context.getRootPart().Position
						local fieldCenter = context.position() + Vector3.new(0, 3, 0)
						local clampedX = math.clamp(
							position2.X,
							fieldCenter.X - context.vector().X / 2,
							fieldCenter.X + context.vector().X / 2
						)
						local clampedZ = math.clamp(
							position2.Z,
							fieldCenter.Z - context.vector().Z / 2,
							fieldCenter.Z + context.vector().Z / 2
						)
						context.goTo(Vector3.new(clampedX, fieldCenter.Y, clampedZ), "Mountain Top Field")
					end

					local mondoChick = context.cfg().combat.stingers
						and context.cfg().combat.wlstingers
						and context.cfg().combat.wlstingers["Mondo Chick"]
					local mondoChick2 = context.cfg().combat.starsaw
						and context.cfg().combat.wlstarsaw
						and context.cfg().combat.wlstarsaw["Mondo Chick"]

					if not (not mondoChick and not mondoChick2) then
						context.useItems({ Skip = true, Stingers = mondoChick, Starsaw = mondoChick2 })
					end

					local avoidList = { [HumanoidRootPart.Position] = 40 }

					for k, avoidRadius in pairs(context.tracked().avoid) do
						avoidList[k] = avoidRadius
					end

					if v127 then
						for k in pairs(context.tracked().cogs) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(context.tracked().goldcogs) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(context.tracked().cogturrets) do
							local Body = k:FindFirstChild("Body")

							if Body then
								avoidList[Body.Position] = 20
							end
						end

						for k in pairs(context.tracked().partycog) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(context.tracked().partycogturret) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end
					end

					context.farmStep({ avoid = avoidList, skipoverlap = true })
					if not v126 then
						continue
					end
				end

				break
			end
		end

		if exitTo ~= 1 then
			return
		end

		if not context.cfg().combat.lootmondo then
			if not v126 then
				local stats = context.discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
			end
		else
			local now = os.clock()

			while os.clock() - now < 60 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end
				context.goToField()
				context.farmStep({ loot = true })
			end
		end
	end

	return killMondo
end
