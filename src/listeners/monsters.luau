return function(context)
	do
		local bossMobKeys = {
			["Coconut Crab (Lvl 12)"] = "cococrab",
			["King Beetle (Lvl 7)"] = "kingbeetle",
			["Stump Snail (Lvl 6)"] = "stumpsnail",
			["Tunnel Bear (Lvl 9)"] = "tunnelbear",
		}

		local mobTrackers = {
			Aphid = context.tracked().aphids,
			Stick = context.tracked().stickbug,
			Snowbear = context.tracked().snowbear,
			["Windy Bee"] = context.tracked().windymob,
			["Commando Chick"] = context.tracked().commando,
			["Gifted Vicious"] = context.tracked().giftedvicious,
			Vicious = context.tracked().vicious,
		}

		context.connections:Add(
			"monsters",
			workspace.Monsters.ChildAdded:Connect(function(child)
				local name = child.Name
				local bossKey = bossMobKeys[name]

				if not bossKey then
					if name ~= "Mondo Chick (Lvl 8)" then
						for k, mobTable in pairs(mobTrackers) do
							if not string.find(name, k, 1, true) then
								continue
							end
							mobTable[child] = true
							return
						end

						context.tracked().mobs[child] = true
					else
						context.tracked().mondo = child
					end
				else
					context.tracked()[bossKey][child] = true
				end
			end)
		)

		context.connections:Add(
			"monsters2",
			workspace.Monsters.ChildRemoved:Connect(function(child)
				local name = child.Name
				local bossKey = bossMobKeys[name]

				if not bossKey then
					if name ~= "Mondo Chick (Lvl 8)" then
						for k, mobTable in pairs(mobTrackers) do
							if not string.find(name, k, 1, true) then
								continue
							end
							mobTable[child] = nil
							return
						end

						context.tracked().mobs[child] = nil
					else
						context.tracked().mondo = nil
					end
				else
					context.tracked()[bossKey][child] = nil
				end
			end)
		)

		for _, child in ipairs(workspace.Monsters:GetChildren()) do
			local name = child.Name
			local bossKey = bossMobKeys[name]

			if not bossKey then
				if name ~= "Mondo Chick (Lvl 8)" then
					local matched = nil

					for k, mobTable in pairs(mobTrackers) do
						if string.find(name, k, 1, true) then
							mobTable[child] = true
							matched = true
							break
						end
					end

					if not matched then
						context.tracked().mobs[child] = true
					end
				else
					context.tracked().mondo = child
				end
			else
				context.tracked()[bossKey][child] = true
			end
		end
	end
end
