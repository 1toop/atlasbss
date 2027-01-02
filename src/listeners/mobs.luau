return function(context)
	local watchNpcBees, watchRbcMobs

	watchNpcBees = function(enable)
		if not enable or context.connections:Get("npcbees") then
			if not enable and not context.cfg().combat.killwindy and not context.cfg().autofarm.farmfireflies then
				context.connections:Cancel("npcbees")
				context.connections:Cancel("npcbees2")
			end
		else
			context.connections:Add(
				"npcbees",
				workspace.NPCBees.ChildAdded:Connect(function(child)
					if child.Name ~= "Windy" or not context.cfg().combat.killwindy then
						if not (child.Name ~= "Firefly" or not context.cfg().autofarm.farmfireflies) then
							context.tracked().fireflies[child] = true
						end
					else
						context.tracked().windy[child] = true
					end
				end)
			)

			context.connections:Add(
				"npcbees2",
				workspace.NPCBees.ChildRemoved:Connect(function(child)
					if child.Name ~= "Windy" or not context.cfg().combat.killwindy then
						if not (child.Name ~= "Firefly" or not context.cfg().autofarm.farmfireflies) then
							context.tracked().fireflies[child] = nil
						end
					else
						context.tracked().windy[child] = nil
					end
				end)
			)

			for _, child in ipairs(workspace.NPCBees:GetChildren()) do
				if child.Name ~= "Windy" or not context.cfg().combat.killwindy then
					if not (child.Name ~= "Firefly" or not context.cfg().autofarm.farmfireflies) then
						context.tracked().fireflies[child] = true
					end
				else
					context.tracked().windy[child] = true
				end
			end
		end
	end

	watchRbcMobs = function(enable)
		if not enable or context.connections:Get("rbcmobs") then
			if not enable and not context.cfg().rbc.enabled and not context.cfg().beesmas.roboparty then
				context.connections:Cancel("rbcmobs")
				context.connections:Cancel("rbcmobs2")
			end
		else
			local mobKeys = {
				["Gold Cogmower"] = "goldcogs",
				Cogturret = "cogturrets",
				["Party Mechsquito"] = "partymech",
				["Party Cogmower"] = "partycog",
				["Party Cogturret"] = "partycogturret",
				["Party Mega Mechsquito"] = "partymegamech",
				["Mega Mechsquito"] = "megamech",
				Mechsquito = "mech",
				Cogmower = "cogs",
			}

			context.connections:Add(
				"rbcmobs",
				workspace.ChildAdded:Connect(function(n)
					local l = mobKeys[n.Name]

					if l then
						context.tracked()[l][n] = true
					end
				end)
			)

			context.connections:Add(
				"rbcmobs2",
				workspace.ChildRemoved:Connect(function(n)
					local l = mobKeys[n.Name]

					if l then
						context.tracked()[l][n] = nil
					end
				end)
			)

			for _, child in ipairs(workspace:GetChildren()) do
				local mobKey = mobKeys[child.Name]

				if mobKey then
					context.tracked()[mobKey][child] = true
				end
			end
		end
	end

	return watchNpcBees, watchRbcMobs
end
