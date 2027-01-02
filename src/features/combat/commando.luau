return function(context)
	local killCommando

	killCommando = function()
		if context.toyUse().time.commando then
			local commando = context.toyUse().time.commando
			if os.clock() - commando < 600 then
				return
			end
		end

		local shouldKillCommando = context.cfg().combat.killcommando
			and not context.mobCooldown(context.monsterSpawners()["Commando Chick"])
		local commando = nil
		local commandoRoot = nil
		local helpingCommando = nil

		if not shouldKillCommando and context.cfg().combat.commandohelp then
			for k in pairs(context.tracked().commando) do
				local now = os.clock()
				local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

				while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
					HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
					context.RunService.Heartbeat:Wait()
				end

				if not (not HumanoidRootPart or not k.Parent) then
					helpingCommando = true
					commando = k
					commandoRoot = HumanoidRootPart
					break
				end
			end
		end

		if not shouldKillCommando and not helpingCommando then
			return
		end

		if
			not (
				not context.cfg().combat.demonmask
				or not context.cfg().combat.dmwhitelist
				or not context.cfg().combat.dmwhitelist["Commando Chick"]
			)
		then
			if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
				context.equipAccessory("Demon Mask")
			end
		end

		if helpingCommando then
			context.goTo(Vector3.new(470, 49, 165))

			while not (not commando.Parent or context.getHumanoid().Health == 0) do
				context.RunService.Heartbeat:Wait()
			end

			local canKillCommando = context.cfg().combat.killcommando
				and not context.mobCooldown(context.monsterSpawners()["Commando Chick"])
			local v130 = nil
			local v131 = nil

			if context.getHumanoid().Health ~= 0 then
				if canKillCommando then
					killCommando()
					return
				end
				local now = os.clock()

				while not v130 and os.clock() - now < 4 do
					if not context.RunService.Heartbeat:Wait() then
						break
					end

					for k in pairs(context.tracked().commando) do
						local now2 = os.clock()
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now2 < 4)) do
							HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							context.RunService.Heartbeat:Wait()
						end

						if not (not HumanoidRootPart or not k.Parent) then
							v131 = true
							v130 = k
							break
						end
					end
				end

				if v131 then
					killCommando()
				end

				return
			end

			context.toyUse().time.commando = os.clock()
			return
		end

		context.reportStatus(3)
		context.logger().log("Killing Commando Chick")
		context.setPosition(Vector3.new(530, 48, 160))
		context.setVector(Vector3.new(75, 0, 75))
		context.setCurrentFieldName(nil)

		if context.cfg().combat.commandomethod ~= "Tween" then
			context.goTo(context.position())
			local now = os.clock()

			while not commando and os.clock() - now < 2 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				for k in pairs(context.tracked().commando) do
					local Target = k:FindFirstChild("Target")
					local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

					if
						not (
							not HumanoidRootPart
							or not Target
							or not Target.Value
							or Target.Value.Name ~= context.localPlayer.Name
						)
					then
						commando = k
						commandoRoot = HumanoidRootPart
						break
					end
				end
			end

			if not commando then
				context.toyUse().time.commando = os.clock()
				return
			end

			while not (not commando.Parent or context.getHumanoid().Health == 0) do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if context.cfg().combat.commandoshell then
					local Emote = commando:FindFirstChild("Emote")

					if not (not Emote or Emote.Value ~= "Hide") then
						context.goTo(Vector3.new(465, 60, 160))
						local now2 = os.clock()

						while not (not commando.Parent or not (os.clock() - now2 < 4)) do
							context.RunService.Heartbeat:Wait()
						end

						context.goTo(context.position())
						local now3 = os.clock()
						commando = nil

						while not commando and os.clock() - now3 < 4 do
							if not context.RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(context.tracked().commando) do
								local Target = k:FindFirstChild("Target")
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if
									not (
										not HumanoidRootPart
										or not Target
										or not Target.Value
										or Target.Value.Name ~= context.localPlayer.Name
									)
								then
									commando = k
									commandoRoot = HumanoidRootPart
									break
								end
							end
						end

						commando = commando or {}
					end
				end

				local avoidList = { [commandoRoot.Position] = 20 }

				for k in pairs(context.tracked().grenades) do
					avoidList[k] = 15
				end

				local commandoChick = context.cfg().combat.stingers
					and context.cfg().combat.wlstingers
					and context.cfg().combat.wlstingers["Commando Chick"]
				local commandoChick2 = context.cfg().combat.starsaw
					and context.cfg().combat.wlstarsaw
					and context.cfg().combat.wlstarsaw["Commando Chick"]

				if not (not commandoChick and not commandoChick2) then
					context.useItems({ Skip = true, Stingers = commandoChick, Starsaw = commandoChick2 })
				end

				context.farmStep({ loot = true, avoid = avoidList, ignorefield = true })
			end

			if context.getHumanoid().Health == 0 then
				context.toyUse().time.commando = os.clock()
				return
			end
		else
			local vector2 = Vector3.new(530, 68, 160)
			local platform = context.state().platform

			if not platform then
				platform = Instance.new("Part")
				context.state().platform = platform
				platform.Anchored = true
				platform.CanCollide = true
				platform.Transparency = 1
				platform.Size = context.vector() + Vector3.new(125, 1, 10)
				platform.Position = vector2
				platform.Parent = workspace
			else
				platform.Orientation = Vector3.new(0, 0, 0)
				platform.Size = context.vector() + Vector3.new(125, 1, 10)
				platform.Position = vector2
			end

			if context.distanceTo(vector2) > 50 then
				context.goTo(Vector3.new(345, 87, 191))
				task.wait(8)
			end

			context.goTo(vector2 + Vector3.new(0, 5, 0))
			local now = os.clock()

			while not commando and os.clock() - now < 2 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				for k in pairs(context.tracked().commando) do
					local Target = k:FindFirstChild("Target")
					local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

					if
						not (
							not HumanoidRootPart
							or not Target
							or not Target.Value
							or Target.Value.Name ~= context.localPlayer.Name
						)
					then
						commando = k
						commandoRoot = HumanoidRootPart
						break
					end
				end
			end

			if not commando then
				context.toyUse().time.commando = os.clock()
				return
			end

			while not (not commando.Parent or context.getHumanoid().Health == 0) do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if context.cfg().combat.commandoshell then
					local Emote = commando:FindFirstChild("Emote")

					if not (not Emote or Emote.Value ~= "Hide") then
						context.goTo(Vector3.new(455, 73, 160))
						local now2 = os.clock()

						while not (not commando.Parent or not (os.clock() - now2 < 4)) do
							context.RunService.Heartbeat:Wait()
						end

						context.goTo(vector2 + Vector3.new(0, 5, 0))
						local now3 = os.clock()
						commando = nil

						while not commando and os.clock() - now3 < 4 do
							if not context.RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(context.tracked().commando) do
								local Target = k:FindFirstChild("Target")
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if
									not (
										not HumanoidRootPart
										or not Target
										or not Target.Value
										or Target.Value.Name ~= context.localPlayer.Name
									)
								then
									commando = k
									commandoRoot = HumanoidRootPart
									break
								end
							end
						end

						commando = commando or {}
					end
				end

				local y = vector2.Y

				if math.abs(context.getRootPart().Position.Y - y) > 10 then
					context.goTo(vector2 + Vector3.new(0, 5, 0))
				end

				local avoidList = {}

				for k in pairs(context.tracked().grenades) do
					avoidList[k] = 15
				end

				local commandoChick = context.cfg().combat.stingers
					and context.cfg().combat.wlstingers
					and context.cfg().combat.wlstingers["Commando Chick"]
				local commandoChick2 = context.cfg().combat.starsaw
					and context.cfg().combat.wlstarsaw
					and context.cfg().combat.wlstarsaw["Commando Chick"]

				if not (not commandoChick and not commandoChick2) then
					context.useItems({ Skip = true, Stingers = commandoChick, Starsaw = commandoChick2 })
				end

				context.farmStep({
					origin = commandoRoot.Position,
					loot = true,
					range = 30,
					avoid = avoidList,
					ignorefield = true,
					checkheight = true,
				})
			end

			platform:Destroy()
			local ok = nil

			for i = 1, 4 do
				ok = ok or pcall(context.goTo, context.position())
			end

			if not ok then
				context.toyUse().time.commando = os.clock()
				return
			end
		end

		local lootOptions = {
			ignorefield = true,
			ignoreflower = true,
			origin = context.position(),
			ignoreprio = true,
			loot2 = true,
			loot = true,
			range = 30,
		}

		local now = os.clock()
		local stats = context.discord.stats
		stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

		while os.clock() - now < 4 do
			if context.RunService.Heartbeat:Wait() then
				context.farmStep(lootOptions)
				continue
			end
			break
		end
	end

	return killCommando
end
