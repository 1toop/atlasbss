return function(context)
	local watchBalloons, watchClouds, watchDupedTokens, watchStations

	watchBalloons = function(enable)
		if not enable or context.connections:Get("balloons") then
			if
				not enable
				and not context.cfg().autofarm.farmballoons2
				and not context.cfg().face.balloons
				and not context.cfg().face.gballoons
			then
				context.connections:Cancel("balloons")
				context.connections:Cancel("balloons2")
			end
		else
			local FieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
			if not FieldBalloons then
				return
			end

			context.connections:Add(
				"balloons",
				FieldBalloons.ChildAdded:Connect(function(child)
					context.tracked().balloons[child] = true
				end)
			)

			context.connections:Add(
				"balloons2",
				FieldBalloons.ChildRemoved:Connect(function(child)
					context.tracked().balloons[child] = nil
				end)
			)

			for _, child in ipairs(FieldBalloons:GetChildren()) do
				context.tracked().balloons[child] = true
			end
		end
	end

	watchClouds = function(enable)
		if not enable or context.connections:Get("clouds") then
			if not enable and not context.cfg().combat.killwindy and not context.cfg().autofarm.farmclouds then
				context.connections:Cancel("clouds")
				context.connections:Cancel("clouds2")
			end
		else
			context.connections:Add(
				"clouds",
				workspace.Clouds.ChildAdded:Connect(function(child)
					context.tracked().clouds[child] = true
				end)
			)

			context.connections:Add(
				"clouds2",
				workspace.Clouds.ChildRemoved:Connect(function(child)
					context.tracked().clouds[child] = nil
				end)
			)

			for _, child in ipairs(workspace.Clouds:GetChildren()) do
				context.tracked().clouds[child] = true
			end
		end
	end

	watchDupedTokens = function(enable)
		if not enable or context.connections:Get("dupedtokens") then
			if
				not enable
				and not context.cfg().autoquest.dupedtokens
				and not context.cfg().autofarm.farmdupedtokens
			then
				context.connections:Cancel("dupedtokens")
				context.connections:Cancel("dupedtokens2")
			end
		else
			local DupedTokens = workspace.Camera:FindFirstChild("DupedTokens")
			if not DupedTokens then
				return
			end

			context.connections:Add(
				"dupedtokens",
				DupedTokens.ChildAdded:Connect(function(child)
					local FrontDecal = child:FindFirstChild("FrontDecal")

					if
						not FrontDecal
						or not (
							FrontDecal.Texture == "rbxassetid://1472425802"
							or FrontDecal.Texture == "rbxassetid://1472580249"
							or FrontDecal.Texture == "rbxassetid://1472532912"
							or FrontDecal.Texture == "rbxassetid://2032949183"
							or FrontDecal.Texture == "rbxassetid://1472491940"
							or FrontDecal.Texture == "rbxassetid://1489734171"
							or FrontDecal.Texture == "rbxassetid://1837410537"
						)
					then
						if not FrontDecal or FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=5877939956" then
							context.tracked().dupedtokens[child] = { decal = FrontDecal, time = os.clock() }
						else
							context.tracked().dupedsmiley[child] = os.clock()
						end
					else
						context.tracked().dupedbear[child] = os.clock()
					end
				end)
			)

			context.connections:Add(
				"dupedtokens2",
				DupedTokens.ChildRemoved:Connect(function(child)
					context.tracked().dupedbear[child] = nil
					context.tracked().dupedsmiley[child] = nil
					context.tracked().dupedtokens[child] = nil
				end)
			)
		end
	end

	watchStations = function(enable)
		if not enable or context.connections:Get("stations") then
			if
				not enable
				and not context.cfg().autofarm.farmprecise
				and not context.cfg().autofarm.farmprecisemark
				and not context.cfg().convert.standInPrecise
			then
				context.connections:Cancel("stations")
				context.connections:Cancel("stations2")
			end
		else
			local Stations = workspace:FindFirstChild("Stations")
			if not Stations then
				return
			end

			context.connections:Add(
				"stations",
				Stations.ChildAdded:Connect(function(child)
					local Sign = child:FindFirstChild("Sign")

					if not Sign then
						local connection = nil

						connection = child.ChildAdded:Connect(function(child2)
							if child2.Name == "Sign" then
								local FrontDecal = child2:FindFirstChild("FrontDecal")

								if
									not FrontDecal
									or FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=8173559749"
								then
									local connection2 = nil

									connection2 = child2.ChildAdded:Connect(function(child3)
										if child3.Name == "FrontDecal" then
											if child3.Texture == "http://www.roblox.com/asset/?id=8173559749" then
												context.tracked().precisemark[child] = true
											end

											connection2:Disconnect()
										end
									end)
								else
									context.tracked().precisemark[child] = true
								end

								connection:Disconnect()
							end
						end)
					else
						local FrontDecal = Sign:FindFirstChild("FrontDecal")

						if
							not (not FrontDecal or FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=8173559749")
						then
							context.tracked().precisemark[child] = true
						end
					end
				end)
			)

			context.connections:Add(
				"stations2",
				Stations.ChildRemoved:Connect(function(child)
					context.tracked().precisemark[child] = nil
				end)
			)
		end
	end

	return watchBalloons, watchClouds, watchDupedTokens, watchStations
end
