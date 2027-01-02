return function(context)
	context.setBuffs({})

	do
		local fieldByImage = {
			["rbxassetid://2908769047"] = "Dandelion Field",
			["rbxassetid://2908769405"] = "Sunflower Field",
			["rbxassetid://2908769124"] = "Mushroom Field",
			["rbxassetid://2908768973"] = "Clover Field",
			["rbxassetid://2908768899"] = "Blue Flower Field",
			["rbxassetid://2908768829"] = "Bamboo Field",
			["rbxassetid://2908769301"] = "Spider Field",
			["rbxassetid://2908769330"] = "Strawberry Field",
			["rbxassetid://2908769153"] = "Pineapple Patch",
			["rbxassetid://2908769372"] = "Stump Field",
			["rbxassetid://2908768937"] = "Cactus Field",
			["rbxassetid://2908769220"] = "Pumpkin Patch",
			["rbxassetid://2908769190"] = "Pine Tree Forest",
			["rbxassetid://2908818982"] = "Rose Field",
			["rbxassetid://2908769086"] = "Mountain Top Field",
			["rbxassetid://2908769010"] = "Coconut Field",
			["http://www.roblox.com/asset/?id=3835712489"] = "Pepper Patch",
		}

		local buffIcons = {}

		for _, child in ipairs(context.localPlayer.PlayerGui.ScreenGui:GetChildren()) do
			if child.Name == "TileGrid" then
				table.insert(buffIcons, child)
			end
		end

		table.sort(buffIcons, function(entryA, entryB)
			return entryA.AbsolutePosition.Y < entryB.AbsolutePosition.Y
		end)

		context.state().boostsgrid = buffIcons[1]
		context.state().passivesgrid = buffIcons[3] or buffIcons[2]
		context.buffs().Materials = {}
		context.buffs().Fields = {}
		context.buffs().Nectar = {}
		context.buffs().Graph = {}
		context.buffs().Winds = {}

		local buffKeys = {
			["1442863423"] = "blueboost",
			["1442859163"] = "redboost",
			["65867881"] = "haste",
			["1629649299"] = "focus",
			["1442725244"] = "bombcombo",
			["8083447646"] = "balloonaura",
			["2000457501"] = "inspire",
			["2499514197"] = "honeymark",
			["2499540966"] = "pollenmark",
			["6077288982"] = "festivemark",
			["253828517"] = "melody",
			["3080919019"] = "jbshare",
			["5101691186"] = "guiding",
			["247421299"] = "clock",
			["7052520309"] = "tideblessing",
			["4866023853"] = "mondo",
			["8173559749"] = "precisemark",
		}

		local materialKeys = {
			["3835877932"] = "TropicalDrink",
			["2495936060"] = "BlueExtract",
			["2495935291"] = "RedExtract",
			["2314214749"] = "Stinger",
			["2584584968"] = "Enzymes",
			["2504978518"] = "Glue",
			["2545746569"] = "Oil",
		}

		local nectarKeys = {
			["8137322789"] = "Comforting",
			["8137317537"] = "Motivating",
			["8137320184"] = "Satisfying",
			["8137318809"] = "Refreshing",
			["8137321630"] = "Invigorating",
		}

		local ignoredBuffIds = {
			"1472425802",
			"1472580249",
			"1472532912",
			"1472491940",
			"1837410537",
			"2032949183",
			"1489734171",
		}

		context.connections:Add(
			"boosts",
			context.state().boostsgrid.ChildAdded:Connect(function(child)
				if child:FindFirstChild("BG") then
					if child.BG:FindFirstChild("Icon") then
						local image = child.BG.Icon.Image
						local iconId = string.match(image, "%d+")
						local buffKey = buffKeys[iconId]
						local materialKey = materialKeys[iconId]
						local nectarKey = nectarKeys[iconId]

						if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
							context.buffs()["Tidal Surge"] = true
						elseif iconId == "5144723635" then
							context.buffs().BubbleBloat = child.BG.Bar
							context.buffs().Graph.bloat = child.BG.Text
						elseif table.find(ignoredBuffIds, iconId) then
							context.buffs().Bear = true
							context.buffs().Graph.bear = child.BG.Text
						elseif iconId == "5101328809" then
							context.buffs()["Pop Star Aura"] = true
							context.buffs().Graph.popstar = child.BG.Text
						elseif iconId == "5101329167" then
							context.buffs()["Scorching Star Aura"] = child.BG.Text
							context.buffs().Graph.scorchingstar = child.BG.Text
						elseif iconId == "5101329457" then
							context.buffs()["Gummy Star Aura"] = true
							context.buffs().Graph.gummystar = child.BG.Text
						elseif iconId == "1472256444" then
							context.buffs().BabyLove = true
							context.buffs().Graph.babylove = child.BG.Text
						elseif iconId == "8172818074" then
							context.buffs().Precision = { Text = child.BG.Text, Percent = child.BG.Bar }
							context.buffs().Graph.precision = child.BG.Text
						elseif iconId == "15460474729" then
							context.buffs().PuffBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
						elseif iconId == "6299503651" then
							context.buffs().NymphBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
						elseif iconId == "8083443467" then
							context.buffs().Balloon = { Text = child.BG.Text, Percent = child.BG.Bar }
							context.buffs().Graph.blessing = child.BG.Text
						elseif iconId == "6077286858" then
							context.buffs().ReindeerFetch = { Text = child.BG.Text, Percent = child.BG.Bar }
							context.buffs().Graph.reindeerfetch = child.BG.Text
						elseif iconId == "247422112" then
							context.buffs().PolarBear = child.BG.Text
						elseif iconId == "3809516302" or iconId == "3582501342" then
							context.buffs().Cloud = child.BG.Bar
						elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
							context.buffs().Flame = child.BG.Bar
							context.buffs().Graph.flameheat = child.BG.Text
						elseif iconId == "15943639398" then
							context.buffs()["Sticker Stacker"] = true
						elseif iconId == "1838129169" then
							context.buffs().UnlimitedGumdrops = true
						elseif iconId == "2652424740" then
							context.buffs().FestiveBlessing = true
						elseif iconId == "2060626811" then
							context.buffs().AntChallenge = true
						elseif iconId == "6087969886" then
							context.buffs().CoolBreeze = true
						elseif buffKey then
							context.buffs().Graph[buffKey] = child.BG.Text
						elseif materialKey then
							context.buffs().Materials[materialKey] = true
						elseif nectarKey then
							context.buffs().Nectar[nectarKey] = child.BG.Bar
						elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
							if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
								local winds = context.buffs().Winds
								local windField = fieldByImage[image]
								local tonumber_ = tonumber
								local amountText = string.gsub(child.BG.Text.Text, "x", "")
								winds[windField] = tonumber_(amountText) or 1
							end
						else
							context.buffs().Fields[fieldByImage[image]] =
								{ Text = child.BG.Text, Percent = child.BG.Bar }
						end
					end
				end
			end)
		)

		context.connections:Add(
			"boosts2",
			context.state().boostsgrid.ChildRemoved:Connect(function(child)
				if child:FindFirstChild("BG") then
					if child.BG:FindFirstChild("Icon") then
						local image = child.BG.Icon.Image
						local iconId = string.match(image, "%d+")
						local buffKey = buffKeys[iconId]
						local materialKey = materialKeys[iconId]
						local nectarKey = nectarKeys[iconId]

						if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
							context.buffs()["Tidal Surge"] = nil
						elseif iconId == "5144723635" then
							context.buffs().BubbleBloat = nil
							context.buffs().Graph.bloat = nil
						elseif table.find(ignoredBuffIds, iconId) then
							context.buffs().Bear = nil
							context.buffs().Graph.bear = nil
						elseif iconId == "5101328809" then
							context.buffs()["Pop Star Aura"] = nil
							context.buffs().Graph.popstar = nil
						elseif iconId == "5101329167" then
							context.buffs()["Scorching Star Aura"] = nil
							context.buffs().Graph.scorchingstar = nil
						elseif iconId == "5101329457" then
							context.buffs()["Gummy Star Aura"] = nil
							context.buffs().Graph.gummystar = nil
						elseif iconId == "1472256444" then
							context.buffs().BabyLove = nil
							context.buffs().Graph.babylove = nil
						elseif iconId == "8172818074" then
							context.buffs().Precision = nil
							context.buffs().Graph.precision = nil
						elseif iconId == "15460474729" then
							context.buffs().PuffBlessing = nil
						elseif iconId == "6299503651" then
							context.buffs().NymphBlessing = nil
						elseif iconId == "8083443467" then
							context.buffs().Balloon = nil
							context.buffs().Graph.blessing = nil
						elseif iconId == "6077286858" then
							context.buffs().ReindeerFetch = nil
							context.buffs().Graph.reindeerfetch = nil
						elseif iconId == "247422112" then
							context.buffs().PolarBear = nil
						elseif iconId == "3809516302" or iconId == "3582501342" then
							context.buffs().Cloud = nil
						elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
							context.buffs().Flame = nil
							context.buffs().Graph.flameheat = nil
						elseif iconId == "15943639398" then
							context.buffs()["Sticker Stacker"] = nil
						elseif iconId == "1838129169" then
							context.buffs().UnlimitedGumdrops = nil
						elseif iconId == "2652424740" then
							context.buffs().FestiveBlessing = nil
						elseif iconId == "2060626811" then
							context.buffs().AntChallenge = nil
						elseif iconId == "6087969886" then
							context.buffs().CoolBreeze = nil
						elseif buffKey then
							context.buffs().Graph[buffKey] = nil
						elseif materialKey then
							context.buffs().Materials[materialKey] = nil
						elseif nectarKey then
							context.buffs().Nectar[nectarKey] = nil
						elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
							if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
								context.buffs().Winds[fieldByImage[image]] = nil
							end
						else
							context.buffs().Fields[fieldByImage[image]] = nil
						end
					end
				end
			end)
		)

		for _, child in ipairs(context.state().boostsgrid:GetChildren()) do
			if child:FindFirstChild("BG") then
				if child.BG:FindFirstChild("Icon") then
					local image = child.BG.Icon.Image
					local iconId = string.match(image, "%d+")
					local buffKey = buffKeys[iconId]
					local materialKey = materialKeys[iconId]
					local nectarKey = nectarKeys[iconId]

					if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
						context.buffs()["Tidal Surge"] = true
					elseif iconId == "5144723635" then
						context.buffs().BubbleBloat = child.BG.Bar
						context.buffs().Graph.bloat = child.BG.Text
					elseif table.find(ignoredBuffIds, iconId) then
						context.buffs().Bear = true
						context.buffs().Graph.bear = child.BG.Text
					elseif iconId == "5101328809" then
						context.buffs()["Pop Star Aura"] = true
						context.buffs().Graph.popstar = child.BG.Text
					elseif iconId == "5101329167" then
						context.buffs()["Scorching Star Aura"] = child.BG.Text
						context.buffs().Graph.scorchingstar = child.BG.Text
					elseif iconId == "5101329457" then
						context.buffs()["Gummy Star Aura"] = true
						context.buffs().Graph.gummystar = child.BG.Text
					elseif iconId == "1472256444" then
						context.buffs().BabyLove = true
						context.buffs().Graph.babylove = child.BG.Text
					elseif iconId == "8172818074" then
						context.buffs().Precision = { Text = child.BG.Text, Percent = child.BG.Bar }
						context.buffs().Graph.precision = child.BG.Text
					elseif iconId == "15460474729" then
						context.buffs().PuffBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "6299503651" then
						context.buffs().NymphBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "8083443467" then
						context.buffs().Balloon = { Text = child.BG.Text, Percent = child.BG.Bar }
						context.buffs().Graph.blessing = child.BG.Text
					elseif iconId == "6077286858" then
						context.buffs().ReindeerFetch = { Text = child.BG.Text, Percent = child.BG.Bar }
						context.buffs().Graph.reindeerfetch = child.BG.Text
					elseif iconId == "247422112" then
						context.buffs().PolarBear = child.BG.Text
					elseif iconId == "3809516302" or iconId == "3582501342" then
						context.buffs().Cloud = child.BG.Bar
					elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
						context.buffs().Flame = child.BG.Bar
						context.buffs().Graph.flameheat = child.BG.Text
					elseif iconId == "15943639398" then
						context.buffs()["Sticker Stacker"] = true
					elseif iconId == "1838129169" then
						context.buffs().UnlimitedGumdrops = true
					elseif iconId == "2652424740" then
						context.buffs().FestiveBlessing = true
					elseif iconId == "2060626811" then
						context.buffs().AntChallenge = true
					elseif iconId == "6087969886" then
						context.buffs().CoolBreeze = true
					elseif buffKey then
						context.buffs().Graph[buffKey] = child.BG.Text
					elseif materialKey then
						context.buffs().Materials[materialKey] = true
					elseif nectarKey then
						context.buffs().Nectar[nectarKey] = child.BG.Bar
					elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
						if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
							local imageField = fieldByImage[image]

							if imageField then
								local winds = context.buffs().Winds
								local amountText = string.gsub(child.BG.Text.Text, "x", "")
								winds[imageField] = tonumber(amountText) or 1
							end
						end
					else
						local imageField = fieldByImage[image]

						if imageField then
							context.buffs().Fields[imageField] = { Text = child.BG.Text, Percent = child.BG.Bar }
						end
					end
				end
			end
		end
	end
end
