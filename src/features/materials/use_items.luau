return function(context)
	return function(useOptions)
		for _, materialName in ipairs({
			"Gumdrops",
			"Stinger",
			"Enzymes",
			"Glue",
			"Oil",
			"Snowflake",
			"Blue Extract",
			"Red Extract",
			"Jelly Beans",
			"Cloud Vial",
			"Tropical Drink",
			"Purple Potion",
			"Super Smoothie",
		}) do
			if not useOptions.RBC then
				local materials2 = context.cfg().toys.materials2 and context.cfg().toys.materials2[materialName]

				if
					not (
						materialName ~= "Stinger"
						or not useOptions.Starsaw
							and (not context.cfg().toys.materials or not materials2 or not materials2[1] or not materials2[7] or not context.buffs()["Pop Star Aura"] and not context.buffs()["Scorching Star Aura"] and not context.buffs()["Gummy Star Aura"])
					)
				then
					local ok = not context.cache().Materials[materialName]

					if not ok then
						local lastUsed = context.cache().Materials[materialName]
						ok = not not (os.time() - lastUsed > 10)
					end

					if ok then
						local hasStarsawIcon = nil

						for _, child in ipairs(context.state().passivesgrid:GetChildren()) do
							local BG = child:FindFirstChild("BG")
							local Icon = BG and BG:FindFirstChild("Icon")
							if not (not Icon or Icon.Image ~= "http://www.roblox.com/asset/?id=5101566678") then
								hasStarsawIcon = true
								break
							end
						end

						if not hasStarsawIcon or not context.inventory():Use(materialName, true) then
							continue
						end
						context.logger().log("Using material:", materialName)
						context.cache().Materials[materialName] = os.time()
						context.saveConfig(true)
						continue
					end
				end

				if
					not (
						materialName ~= "Gumdrops"
						or not useOptions.Gumdrops and not context.buffs().UnlimitedGumdrops
					)
				then
					if not context.cache().Materials[materialName] then
						if not context.inventory():Use(materialName, true) then
							continue
						end
						context.logger().log("Using material:", materialName)
						context.cache().Materials[materialName] = os.time()
						context.saveConfig(true)
						continue
					end

					local lastUsed = context.cache().Materials[materialName]

					if os.time() - lastUsed > 2.5 then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end
				end

				if not (materialName ~= "Stinger" or not useOptions.Stingers) then
					if not context.cache().Materials[materialName] then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end

					local lastUsed = context.cache().Materials[materialName]

					if os.time() - lastUsed > 29 then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end
				end

				if not (materialName ~= "Enzymes" or not useOptions.Enzymes) then
					if not context.cache().Materials[materialName] then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end

					local lastUsed = context.cache().Materials[materialName]

					if os.time() - lastUsed > 600 then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end
				end

				if not (materialName ~= "Oil" or not useOptions.Oil) then
					if not context.cache().Materials[materialName] then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end

					local lastUsed = context.cache().Materials[materialName]

					if os.time() - lastUsed > 600 then
						if context.inventory():Use(materialName, true) then
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
						end

						continue
					end
				end

				if
					not useOptions.Skip
					and not (not context.cfg().toys.materials or not materials2 or not materials2[1])
				then
					if materials2[3] then
						if not context.cache().Materials[materialName] then
							if context.inventory():Use(materialName, true) then
								context.logger().log("Using material:", materialName)
								context.cache().Materials[materialName] = os.time()
								context.saveConfig(true)
							end

							continue
						end

						local lastUsed = context.cache().Materials[materialName]

						if
							(materials2[2] or 15)
								* ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1 or 60)
							< os.time() - lastUsed
						then
							if context.inventory():Use(materialName, true) then
								context.logger().log("Using material:", materialName)
								context.cache().Materials[materialName] = os.time()
								context.saveConfig(true)
							end

							continue
						end
					end

					if
						not (
							materialName == "Cloud Vial" and context.buffs().Cloud
							or context.buffs().Materials[string.gsub(materialName, " ", "")]
						)
						and not (
							(not materials2[4] or not context.buffs()["Pop Star Aura"])
							and (not materials2[5] or not context.buffs()["Scorching Star Aura"])
							and (not materials2[6] or not context.buffs()["Gummy Star Aura"])
						)
					then
						if not context.cache().Materials[materialName] then
							if context.inventory():Use(materialName, true) then
								context.logger().log("Using material:", materialName)
								context.cache().Materials[materialName] = os.time()
								context.saveConfig(true)
							end
						else
							local lastUsed = context.cache().Materials[materialName]

							if
								(materials2[2] or 15)
									* ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1 or 60)
								< os.time() - lastUsed
							then
								if context.inventory():Use(materialName, true) then
									context.logger().log("Using material:", materialName)
									context.cache().Materials[materialName] = os.time()
									context.saveConfig(true)
								end
							end
						end
					end
				end
			elseif useOptions.RBC then
				local rbcMaterial = context.cfg().rbc.materials[materialName]

				if
					not (
						materialName ~= "Stinger"
						or not rbcMaterial
						or not rbcMaterial[1]
						or not (not rbcMaterial[3] or not rbcMaterial[3][useOptions.Round])
					)
				then
					local allowedMobs, hasDisallowedMob

					if not context.cache().Materials[materialName] then
						allowedMobs = rbcMaterial[4]
						hasDisallowedMob = nil

						if allowedMobs then
							for k in pairs(useOptions.Mobs) do
								if not allowedMobs[k] then
									hasDisallowedMob = true
									break
								end
							end
						end

						if not hasDisallowedMob or not context.inventory():Use(materialName, true) then
							continue
						end
						context.logger().log("Using material:", materialName)
						context.cache().Materials[materialName] = os.time()
						context.saveConfig(true)
						continue
					end

					local lastUsed = context.cache().Materials[materialName]

					if (rbcMaterial[5] and 10 or 29) < os.time() - lastUsed then
						allowedMobs = rbcMaterial[4]
						hasDisallowedMob = nil

						if allowedMobs then
							for k in pairs(useOptions.Mobs) do
								if not allowedMobs[k] then
									hasDisallowedMob = true
									break
								end
							end
						end

						if not hasDisallowedMob or not context.inventory():Use(materialName, true) then
							continue
						end
						context.logger().log("Using material:", materialName)
						context.cache().Materials[materialName] = os.time()
						context.saveConfig(true)
						continue
					end
				end

				if useOptions.Field then
					if not (materialName ~= "Gumdrops" or not context.buffs().UnlimitedGumdrops) then
						if not context.cache().Materials[materialName] then
							if not context.inventory():Use(materialName, true) then
								continue
							end
							context.logger().log("Using material:", materialName)
							context.cache().Materials[materialName] = os.time()
							context.saveConfig(true)
							continue
						end

						local lastUsed = context.cache().Materials[materialName]

						if os.time() - lastUsed > 2.5 then
							if context.inventory():Use(materialName, true) then
								context.logger().log("Using material:", materialName)
								context.cache().Materials[materialName] = os.time()
								context.saveConfig(true)
							end

							continue
						end
					end

					if
						not (
							not useOptions.Field
							or materialName == "Stinger"
							or not rbcMaterial
							or not rbcMaterial[1]
							or not (not rbcMaterial[3] or not rbcMaterial[3][useOptions.Round])
						)
					then
						if not context.cache().Materials[materialName] then
							if context.inventory():Use(materialName, true) then
								context.logger().log("Using material:", materialName)
								context.cache().Materials[materialName] = os.time()
								context.saveConfig(true)
							end
						else
							local lastUsed = context.cache().Materials[materialName]

							if
								rbcMaterial[2]
									* ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1 or 60)
								< os.time() - lastUsed
							then
								if context.inventory():Use(materialName, true) then
									context.logger().log("Using material:", materialName)
									context.cache().Materials[materialName] = os.time()
									context.saveConfig(true)
								end
							end
						end
					end
				end
			end
		end
	end
end
