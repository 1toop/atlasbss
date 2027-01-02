return function(context)
	local rbc
	rbc = {
		all = {
			"Blue Flower Field",
			"Clover Field",
			"Dandelion Field",
			"Sunflower Field",
			"Mushroom Field",
			"Bamboo Field",
			"Spider Field",
			"Strawberry Field",
			"Pineapple Patch",
			"Stump Field",
			"Pine Tree Forest",
			"Rose Field",
			"Cactus Field",
			"Pumpkin Patch",
			"Mountain Top Field",
			"Coconut Field",
			"Pepper Patch",
			"Blue Pollen",
			"Blue Flowers",
			"Red Pollen",
			"Red Flowers",
			"White Pollen",
			"White Flowers",
		},
		blue = {
			"Blue Flower Field",
			"Bamboo Field",
			"Stump Field",
			"Pine Tree Forest",
			"Mountain Top Field",
		},
		red = { "Mushroom Field", "Strawberry Field", "Rose Field", "Mountain Top Field", "Pepper Patch" },
		white = { "Sunflower Field", "Dandelion Field", "Spider Field", "Pineapple Patch", "Coconut Field" },
		bluebees = {
			Digital = 1,
			Windy = 2,
			Bear = 3,
			Tabby = 4,
			Vicious = 5,
			Cobalt = 6,
			Basic = 7,
			Cool = 8,
			Fuzzy = 9,
			Music = 10,
			Rage = 11,
			Commander = 12,
			Frosty = 13,
			Bubble = 14,
			Tadpole = 15,
			Looker = 16,
			Ninja = 17,
			Bomber = 18,
			Buoyant = 19,
			Bucko = 20,
			Bumble = 21,
			Shocked = 22,
			Gummy = 23,
			Puppy = 24,
		},
		redbees = {
			Digital = 1,
			Vicious = 2,
			Bear = 3,
			Tabby = 4,
			Photon = 5,
			Festive = 6,
			Crimson = 7,
			Basic = 8,
			Riley = 9,
			Rad = 10,
			Brave = 11,
			Commander = 12,
			Carpenter = 13,
			Precise = 14,
			Spicy = 15,
			Vector = 16,
			Fuzzy = 17,
		},
		whitebees = { Digital = 1, Tabby = 2, Bear = 3, Photon = 4, Gummy = 5, Vector = 6 },
		cogupgrades = { "Botnet", "Credit", "RAM", "Subscribe", "beeBay", "Stack Overflow" },
		upgrades = {},
		bluepollen = { "Blue Pollen", "Blue Flowers" },
		redpollen = { "Red Pollen", "Red Flowers" },
		whitepollen = { "White Pollen", "White Flowers" },
		frame = context.localPlayer.PlayerGui.ScreenGui.RoboBearPrompt,
		challenge = context.localPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
		HandleCogmowers = function(v131, allowNormalCogs)
			local goldcogs = nil
			local cogField = nil
			local cogType = nil

			if context.cfg().rbc.goldcogmowers then
				goldcogs, cogField = v131.Mob("goldcogs", true)
				cogType = "goldcogs"
			end

			if not goldcogs and allowNormalCogs then
				goldcogs, cogField = v131.Mob("cogs", true)
				cogType = "cogs"
			end

			if goldcogs then
				if context.cfg().rbc.mask then
					if not context.localPlayer.Character:FindFirstChild(context.cfg().rbc.redmask) then
						context.equipAccessory(context.cfg().rbc.redmask)
					end
				end

				if cogType ~= "goldcogs" then
					context.logger().log("RBC: Killing cogmowers in", cogField.Name)
				else
					context.tokenPriority.autofarm["11804999942"] = true
					context.logger().log("RBC: Killing gold cogmowers in", cogField.Name)
				end

				local now = os.clock()
				context.setField(cogField.Name)
				context.reportStatus(3)

				while true do
					if os.clock() - now < (cogType == "goldcogs" and 6 or 1) then
						if context.RunService.Heartbeat:Wait() then
							if goldcogs then
								now = os.clock()
							end

							goldcogs = v131.Mob(cogType)

							if cogField.Name ~= "Mountain Top Field" or not context.tracked().mondo then
								local farmOptions = {}
								context.goToField()

								if context.cfg().combat.avoidmobs then
									context.getAggroMobs()
								end

								if
									not (
										not context.cfg().autofarm.autosprinkler
										or context.farmState.field == cogField.Name
									)
								then
									context.farmState:Handle()
								end

								if context.cfg().rbc.materialsenabled then
									local v136 = context.useItems

									local materialOptions = {
										RBC = true,
										Round = "Round "
											.. (
												tonumber(string.match(v131.challenge.MainFrame.RoundLabel.Text, "%d+"))
												or 99
											),
									}

									local mobs = {}
									mobs[cogType == "goldcogs" and "Golden Cogmowers" or "Field Cogmowers"] = true
									materialOptions.Mobs = mobs
									v136(materialOptions)
								end

								if context.cfg().face.shiftlock then
									context.input:handleShiftLock(true)
								end

								if not context.cfg().rbc.trackmobs then
									for k in pairs(context.tracked().cogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											farmOptions[Body.Position] = 20
										end
									end

									for k in pairs(context.tracked().goldcogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											farmOptions[Body.Position] = 20
										end
									end

									for k in pairs(context.tracked().cogturrets) do
										local Body = k:FindFirstChild("Body")

										if Body then
											farmOptions[Body.Position] = 20
										end
									end
								else
									for k, entitySet in
										pairs(
											getupvalue(require(context.ReplicatedStorage.LocalFlyingEntity).Destroy, 3)
										)
									do
										if not (k == "Bee" or k == "Mechsquito") then
											for k2 in pairs(entitySet) do
												if k2.Alive then
													local field = context.getFieldAt(k2.Pos)

													if not (not field or field.Name ~= cogField.Name) then
														farmOptions[k2.Pos] = 15

														if not mob then
															mob = k2.Pos
														end

														if not (not k2.Moving or not k2.PosNext) then
															rbc.Avoid(farmOptions, k2.Pos, k2.PosNext, 10)
														end
													end
												end
											end
										end
									end
								end

								for k in pairs(context.tracked().cogsaws) do
									rbc.Avoid(farmOptions, k.Start, k.End, 10)
								end

								context.farmStep({
									rbc = true,
									avoid = farmOptions,
									origin = goldcogs and goldcogs.Position or nil,
									range = goldcogs and 44 or nil,
									skipoverlap = true,
								})
							else
								context.killMondo(true, true)
							end

							continue
						end
					end

					break
				end

				if
					(not allowNormalCogs or string.find(allowNormalCogs.Text, "Complete"))
					and (not context.cfg().rbc.goldcogmowers or not v131.Mob("goldcogs", true))
				then
					return true
				end
				v131:HandleCogmowers(allowNormalCogs)
			end
		end,
		Mob = function(mobType, v132)
			local v133 = nil

			for k in pairs(context.tracked()[mobType]) do
				local Body = k:FindFirstChild("Body")

				if Body then
					local field = context.getFieldAt(Body.Position)

					if
						not (
							not field
							or (not v132 or not context.availableFields[field.Name])
								and field ~= context.currentField()
						)
					then
						local distance = context.distanceTo(Body.Position)

						if not v133 or distance < v133.d then
							v133 = { d = distance, v = Body, field = field }
						end
					end
				end
			end

			if not v133 then
				return
			end
			return v133.v, v133.field
		end,
		DefaultMask = function()
			if not (not context.cfg().rbc.mask and not context.cfg().rbc.tool) then
				if context.cfg().rbc.mask then
					if
						not context.localPlayer.Character:FindFirstChild(
							context.cfg().rbc[string.lower(context.cfg().rbc.preset) .. "mask"]
						)
					then
						context.equipAccessory(
							context.cfg().rbc[string.lower(context.cfg().rbc.preset) .. "mask"],
							true
						)
					end
				end

				if context.cfg().rbc.tool then
					if
						not context.localPlayer.Character:FindFirstChild(
							context.cfg().rbc[string.lower(context.cfg().rbc.preset) .. "tool"]
						)
					then
						context.equipCollector(
							context.cfg().rbc[string.lower(context.cfg().rbc.preset) .. "tool"],
							true
						)
					end
				end

				if context.distanceTo(context.locations.GummyBearShop) < 500 then
					context.getHumanoid().Health = 0
					context.localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end
			end
		end,
		Avoid = function(avoidTable, startPosition, endPosition, spacing)
			local offset = endPosition - startPosition
			local magnitude = offset.magnitude
			if magnitude < spacing then
				return
			end
			local unit = offset.unit

			for i = 1, math.floor(magnitude / spacing) - 1 do
				avoidTable[startPosition + unit * (i * spacing)] = 15
			end
		end,
		Priority = function(v131, targetPollen)
			if not v131.Pollen and not v131.Field then
				return 100
			end

			if v131.Pollen ~= targetPollen then
				local text = v131.Text.Text

				if not context.findMatch(rbc[string.lower(targetPollen)], text) then
					if v131.Pollen == "White" or context.findMatch(rbc.white, v131.Text.Text) then
						return 2
					end
					return 10
				end
			end

			return 1
		end,
	}
	return rbc
end
