return function(context)
	local patternFolder, faceFolder, Puffshrooms, followFolder, Badges

	local function watchBubbles(enabled)
		if enabled and isfunctionhooked and hookfunction and newcclosure and restorefunction then
			local ok, err = pcall(context.watchLocalFX)
			if not ok then
				context.ui().Notify("Bubble tracking", "Failed to track bubble time:\n" .. tostring(err))
			end
		end
	end

	do
		local farming = context.controls.farming
		local Farming = farming.AddFolder("Farming")
		local farmFolder = farming.AddFolder("Farm Settings")
		local convertFolder = farming.AddFolder("Convert Settings")
		local guidingStarFolder = farming.AddFolder("Guiding Star Settings")
		local sproutFolder = farming.AddFolder("Sprout Settings", true)
		patternFolder = farming.AddFolder("Natro Patterns")
		faceFolder = farming.AddFolder("Face Settings")
		Puffshrooms = farming.AddFolder("Puffshrooms", true)
		followFolder = farming.AddFolder("Follow Player", true)
		Badges = farming.AddFolder("Badges", true)

		context.controls.Field = Farming.AddDropdown("Field", context.availableFields, true, function(n, l)
			if l ~= n and context.threads:Get("Autofarm") then
				context.threads:Cancel("Autofarm")
				context.stopMovement()
				context.threads:Add("Autofarm", context.autofarmLoop)
			end
		end, "autofarm", "field1", { Field = true })

		local field2Dropdown = Farming.AddDropdown("Field 2", context.availableFields, true, function(n, l)
			if l ~= n and context.threads:Get("Autofarm") then
				context.threads:Cancel("Autofarm")
				context.stopMovement()
				context.threads:Add("Autofarm", context.autofarmLoop)
			end
		end, "autofarm", "field2", { Field = true, Start = "None" })

		field2Dropdown.SetVisible(false)
		context.controls["Field 2"] = field2Dropdown

		local field3Dropdown = Farming.AddDropdown("Field 3", context.availableFields, true, function(n, l)
			if l ~= n and context.threads:Get("Autofarm") then
				context.threads:Cancel("Autofarm")
				context.stopMovement()
				context.threads:Add("Autofarm", context.autofarmLoop)
			end
		end, "autofarm", "field3", { Field = true, Start = "None" })

		field3Dropdown.SetVisible(false)
		context.controls["Field 3"] = field3Dropdown
		local fieldIntervalSlider =
			Farming.AddSlider("Field Interval (minutes)", nil, 1, 60, "autofarm", "fieldinterval", { Left = true })
		context.controls["Field Interval"] = fieldIntervalSlider
		fieldIntervalSlider.SetVisible(false)

		context.controls.Autofarm = Farming.AddSwitch("Autofarm", function(n)
			if n then
				context.stopWaypoint()
			end

			if n and not context.state().stop and not context.threads:Get("Autofarm") then
				context.threads:Add("Autofarm", context.autofarmLoop)
			elseif not n and context.threads:Get("Autofarm") then
				context.threads:Cancel("Autofarm")
				context.stopMovement()
			end
		end, "autofarm", "enabled")

		context.controls["Auto Sprinkler"] = Farming.AddSwitch("Auto Sprinkler", function(n)
			if n and not context.connections:Get("sprinklers") then
				context.connections:Add(
					"sprinklers",
					workspace.Gadgets.ChildAdded:Connect(function(G)
						context.tracked().sprinklers[G] = true
					end)
				)

				context.connections:Add(
					"sprinklers2",
					workspace.Gadgets.ChildRemoved:Connect(function(G)
						context.tracked().sprinklers[G] = nil
					end)
				)

				for G, G in ipairs(workspace.Gadgets:GetChildren()) do
					context.tracked().sprinklers[G] = true
				end
			elseif not n then
				context.connections:Cancel("sprinklers")
				context.connections:Cancel("sprinklers2")
			end
		end, "autofarm", "autosprinkler")

		Farming.AddSwitch("Auto Dig", function(n)
			if n and not context.threads:Get("autodig") then
				context.threads:Add("autodig", function()
					while context.RunService.Heartbeat:Wait() do
						if not context.state().stop and not context.state().stopdig then
							context.secureCall()(context.gameApi().LocalCollect)
							task.wait(0.1)
						end
					end
				end)
			elseif not n then
				context.threads:Cancel("autodig")
			end
		end, "autofarm", "autodig")

		Farming.Toggle(true)
		context.controls.Farming = Farming
		farmFolder.AddButton("Farming Priorities", context.ui().FarmPrioritiesModal, 150)
		farmFolder.AddSwitch("Auto Pop Star", watchBubbles, "autofarm", "autopopstar")

		farmFolder.AddSwitch("Auto Scorching Star", function(n)
			context.watchFlames(n)
		end, "autofarm", "autoscorchingstar")

		farmFolder.AddSlider("Maximum Scorching Score", nil, 0, 250, "autofarm", "scorchingscore", { Left = true })
		farmFolder.AddSwitch("Auto Line Up X-Flame", nil, "autofarm", "autoxflame")
		farmFolder.AddSwitch("Auto Gummy Star", nil, "autofarm", "autogummystar")

		farmFolder.AddSwitch("Farm Blooms", function(n)
			context.watchBlooms(n)
		end, "autofarm", "farmblooms")

		farmFolder.AddSwitch("Farm Petals", nil, "autofarm", "farmpetals")
		farmFolder.AddSwitch("Farm Lobs", function(enabled)
			if enabled then
				local ok, err = pcall(context.watchLocalFX)
				if not ok then
					context.ui().Notify("Farm Lobs", "Failed to hook function:\n" .. tostring(err))
				end
			else
				table.clear(context.tracked().lobs)
			end
		end, "autofarm", "farmlobs", { Hook = true })

		farmFolder.AddButton("Configure Lobs", context.ui().LobPrioritiesModal, 120)

		farmFolder.AddSwitch("Farm Bubbles", watchBubbles, "autofarm", "farmbubbles")
		farmFolder.AddSwitch("Farm Coconuts", nil, "autofarm", "farmcoconuts")
		farmFolder.AddSwitch(
			"Farm Combo Coconuts",
			nil,
			"autofarm",
			"farmcombococonuts",
			{ Tooltip = "Maximum Combo 0 = No Limit" }
		)
		farmFolder.AddSlider("Maximum Combo Amount", nil, 0, 20, "autofarm", "comboamount", { Left = true })
		farmFolder.AddSwitch("Change Field During Combo (Alt)", nil, "autofarm", "combofield")

		farmFolder.AddSwitch("Farm Duped Tokens", function(n)
			context.watchDupedTokens(n)
		end, "autofarm", "farmdupedtokens")

		farmFolder.AddSlider("Smiley Token Wait Duration (secs)", nil, 0, 8, "autofarm", "smileytime", { Left = true })

		farmFolder.AddSwitch("Farm Fires", function(n)
			context.watchFlames(n)
		end, "autofarm", "farmfires")

		farmFolder.AddSwitch("Farm Fireflies", function(n)
			context.watchNpcBees(n)
		end, "autofarm", "farmfireflies")

		farmFolder.AddSwitch("Farm Fuzz Bombs", nil, "autofarm", "farmfuzzbombs")

		farmFolder.AddSwitch("Farm Leaves", function(n)
			context.watchFlowers(n)
		end, "autofarm", "farmleaves")

		farmFolder.AddSwitch("Farm Marks", function(n)
			context.questTasks:task(n)
		end, "autofarm", "farmmarks")

		farmFolder.AddSwitch("Farm Meteor Showers", nil, "autofarm", "farmmeteorshowers")

		farmFolder.AddSwitch("Farm Precise", function(n)
			context.watchStations(n)
		end, "autofarm", "farmprecise")

		farmFolder.AddSwitch("Farm Precise Mark", function(n)
			context.watchStations(n)
		end, "autofarm", "farmprecisemark")

		farmFolder.AddSwitch(
			"Track Precise",
			function(n)
				if n then
					local n, q = pcall(context.watchLocalFX)

					if not n then
						context.ui().Notify("Track Precise", "Failed to hook function:\n" .. tostring(q))
					end
				end
			end,
			"autofarm",
			"trackprecise",
			{
				Hook = true,
				Tooltip = [[This will detect which targets are from
	which bees and get all 3 targets if
	2 were hit by mistake while getting mark]],
			}
		)

		farmFolder.AddSlider(
			"Minimum Time Left To Farm Precise (secs)",
			nil,
			0,
			60,
			"autofarm",
			"precisemin",
			{ Left = true }
		)

		farmFolder.AddSwitch("Farm Puppy Ball", function(n)
			if n and not context.connections:Get("puppyball") then
				context.connections:Add(
					"puppyball",
					workspace.ChildAdded:Connect(function(H)
						if H.Name == "ReindeerBall" or H.Name == "TennisBall" then
							context.tracked().puppyball[H] = true
						end
					end)
				)

				context.connections:Add(
					"puppyball2",
					workspace.ChildRemoved:Connect(function(P)
						if P.Name == "ReindeerBall" or P.Name == "TennisBall" then
							context.tracked().puppyball[P] = nil
						end
					end)
				)
			elseif not n then
				context.connections:Cancel("puppyball")
				context.connections:Cancel("puppyball2")
			end
		end, "autofarm", "farmpuppyball")

		farmFolder.AddSwitch("Farm Showers", nil, "autofarm", "farmshowers")
		farmFolder.AddSwitch("Farm Triangulate", nil, "autofarm", "farmtriangulate")

		farmFolder.AddSwitch("Farm Under Clouds", function(n)
			context.watchClouds(n)
		end, "autofarm", "farmclouds")

		farmFolder.AddSwitch("Farm Under Balloons", function(n)
			context.watchBalloons(n)
			context.questTasks:task(n)
		end, "autofarm", "farmballoons2")

		farmFolder.AddSwitch("Ignore Honey Tokens", nil, "autofarm", "ignorehoneytokens")
		farmFolder.AddSwitch("Farm Near Position", nil, "autofarm", "farmposenabled")
		farmFolder.AddDropdown("Field Position", { "Left", "Right", "Center" }, nil, nil, "autofarm", "farmposition")

		local buffIconIds = {
			["Blue Boost"] = "1442863423",
			["Red Boost"] = "1442859163",
			Haste = "65867881",
			Focus = "1629649299",
			["Baby Love"] = "1472256444",
			Melody = "253828517",
			["Inflate Balloon"] = "8083436978",
			["Surprise Party"] = "8083943936",
			["Fuzz Bombs"] = "4889322534",
			["Pollen Haze"] = "4889470194",
			["Target Practice"] = "8173559749",
			Inferno = "4519549299",
			["Flame Fuel"] = "4528208186",
			["Summon Frog"] = "4528414666",
			Triangulate = "4519523935",
			["Pollen Mark"] = "2499540966",
			["Honey Mark"] = "2499514197",
			["Mark Surge"] = "4528379338",
			["Festive Gift"] = "1874564120",
			Tornado = "3582519526",
		}

		local treatIconIds = {
			Snowflake = "6087969886",
			["Gingerbread Bear"] = "6077173317",
			["Sunflower Seed"] = "1952682401",
			Strawberry = "1952679735",
			Pineapple = "1952681305",
			Blueberry = "1952680613",
			Coconut = "1952681863",
			Neonberry = "6087992633",
			Bitterberry = "6087985073",
			Honey = "1952683491",
		}

		local combinedIconIds = {}

		for k, iconId in pairs(buffIconIds) do
			combinedIconIds[k] = iconId
		end

		for k, iconId in pairs(treatIconIds) do
			combinedIconIds[k] = iconId
		end

		farmFolder.AddDropdown("Priority Tokens", combinedIconIds, true, function(n)
			for G, u in pairs(buffIconIds) do
				context.tokenPriority.autofarm[u] = n[G] and true or nil
			end

			for P, G in pairs(treatIconIds) do
				if P == "Neonberry" or P == "Bitterberry" then
					context.tokenPriority.autofarm[G] = n[P] and true or nil
				elseif n[P] then
					context.tokenPriority.autofarm[G] = true
					context.tokenPriority.sprout[G] = true
				else
					context.tokenPriority.autofarm[G] = nil
					context.tokenPriority.sprout[G] = nil
				end
			end
		end, "autofarm", "prioritytokens", { Multiple = true })

		farmFolder.AddDropdown("Allowed Duped Tokens", buffIconIds, true, function(n)
			for H, G in pairs(buffIconIds) do
				context.tokenPriority.duped[G] = n[H] and true or nil
			end
		end, "autofarm", "dupedtokens", { Multiple = true })

		convertFolder.AddSwitch("Convert Honey", nil, "convert", "convertHoney")
		convertFolder.AddSlider("Convert Honey At", nil, 1, 100, "convert", "convertHoneyAt")
		convertFolder.AddSwitch("Convert Hive Balloon", nil, "convert", "convertHiveBalloon")
		convertFolder.AddSlider("Convert Balloon At (blessing minutes)", nil, 5, 55, "convert", "convertHiveBalloonAt")
		convertFolder.AddSwitch("Wait Before Converting", nil, "convert", "waitBeforeConverting")
		convertFolder.AddSlider("Time To Wait (seconds)", nil, 1, 60, "convert", "timeToWait")

		convertFolder.AddSwitch("Stand In Precise Crosshair", function(n)
			context.watchStations(n)
		end, "convert", "standInPrecise")

		convertFolder.AddSlider("Stand In Precise Crosshair At", nil, 1, 100, "convert", "standInPreciseAt")
		context.controls["Coconut Convert"] =
			convertFolder.AddSwitch("Use Coconut To Convert", nil, "convert", "coconut")
		convertFolder.AddSlider("Use Coconut At Percentage", nil, 1, 100, "convert", "coconutAt")

		if context.state().beesmas then
			convertFolder.AddSwitch("Use Snowflake To Convert", nil, "beesmas", "snowflake")
			convertFolder.AddSlider("Use Snowflake At Percentage", nil, 1, 100, "beesmas", "snowflakeAt")
		end

		convertFolder.AddSwitch("Instant Convert", nil, "convert", "instantToggle")
		local instantConvertTypes = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }

		if not context.state().beesmas then
			if context.cfg().convert.instantType then
				context.cfg().convert.instantType["Honey Wreath"] = nil
			end

			table.remove(instantConvertTypes, 1)
		end

		context.controls["Instant Convert Type"] = convertFolder.AddDropdown(
			"Instant Convert Type",
			instantConvertTypes,
			nil,
			nil,
			"convert",
			"instantType",
			{ Multiple = true, Width = 250 }
		)
		context.controls["Auto Honey Mask"] =
			convertFolder.AddSwitch("Auto Honey Mask For Balloon", nil, "convert", "autoHoneyMask")
		convertFolder.AddDropdown(
			"Default Mask",
			{ "Demon Mask", "Diamond Mask", "Gummy Mask", "Bubble Mask", "Fire Mask" },
			nil,
			nil,
			"convert",
			"defaultMask",
			{ Width = 250 }
		)

		if context.state().beesmas then
			convertFolder.AddSwitch("Auto Honey Mask For Honey Wreath", nil, "beesmas", "honeymaskforwreath")
		end

		convertFolder.AddSwitch("Collect Festive Blessing", nil, "convert", "festivegift")
		convertFolder.AddSwitch("Convert Only When In Field", nil, "convert", "convertField")
		convertFolder.AddSwitch("Convert Balloon When Bag Full", nil, "convert", "alwaysConvertBalloon")
		convertFolder.AddSwitch(
			"Convert Balloon When Bag Full + 6x Bubble Bloat",
			nil,
			"convert",
			"convert6xBubbleBloat"
		)

		if context.state().beesmas then
			convertFolder.AddSwitch("Maintain Cool Breeze When Converting", nil, "beesmas", "coolbreeze")
		end

		convertFolder.AddSwitch("Use Enzymes For Converting Balloon", nil, "convert", "useEnzymesBalloon")
		convertFolder.AddSwitch("Reset When Converting", nil, "convert", "resetWhenConverting")
		guidingStarFolder.AddSwitch("Auto Guiding Star", nil, "autofarm", "autoguidingstar")
		guidingStarFolder.AddDropdown(
			"Allowed Fields",
			context.availableFields,
			true,
			nil,
			"autofarm",
			"guidingfieldblacklist",
			{ Field = true, Multiple = true, Blacklist = true }
		)

		context.controls["Farm Sprouts"] = sproutFolder.AddSwitch("Farm Sprouts", function(n)
			if n and not context.connections:Get("sprouts") then
				context.connections:Add(
					"sprouts",
					workspace.Sprouts.ChildAdded:Connect(function(G)
						if G.Name == "Sprout" then
							context.tracked().sprouts[G] = true
						end
					end)
				)

				context.connections:Add(
					"sprouts2",
					workspace.Sprouts.ChildRemoved:Connect(function(G)
						if G.Name == "Sprout" then
							context.tracked().sprouts[G] = nil
						end
					end)
				)

				for G, G in ipairs(workspace.Sprouts:GetChildren()) do
					if G.Name == "Sprout" then
						context.tracked().sprouts[G] = true
					end
				end
			elseif not n then
				context.connections:Cancel("sprouts")
				context.connections:Cancel("sprouts2")
			end
		end, "sprouts", "enabled")

		sproutFolder.AddDropdown(
			"Allowed Fields",
			context.availableFields,
			true,
			nil,
			"sprouts",
			"fieldsblacklist",
			{ Field = true, Multiple = true, Blacklist = true }
		)
		sproutFolder.AddDropdown(
			"Sprout Rarity",
			{ "Basic", "Rare", "Moon", "Gummy", "Epic+" },
			nil,
			nil,
			"sprouts",
			"rarity3",
			{ Multiple = true, Blacklist = true }
		)
		sproutFolder.AddSwitch("Auto Plant Sprouts", nil, "sprouts", "plant")
		sproutFolder.AddSwitch("Collect Tokens", nil, "sprouts", "collect")
		sproutFolder.AddSwitch("Plant During Day Only", nil, "sprouts", "plantday")
		sproutFolder.AddSwitch("Plant During Night Only", nil, "sprouts", "plantnight")

		sproutFolder.AddTextBox("Amount To Plant", function(n)
			local G = tonumber(n)

			if G and G > 0 then
				context.controls["Sprouts Left"].Text = "Amount Left: " .. G
				context.cfg().sprouts.amount = G
				context.cfg().sprouts.left = G
				context.saveConfig()
			else
				context.controls["Sprouts Left"].Text = "Amount Left: ?"
				context.cfg().sprouts.amount = false
				context.cfg().sprouts.left = 0
				context.saveConfig()
			end
		end, context.cfg().sprouts.amount, true)

		context.controls["Sprouts Left"] = sproutFolder.AddLabel(
			"Amount Left: " .. (context.cfg().sprouts.amount and context.cfg().sprouts.left or "?")
		)
		sproutFolder.Toggle(true, true)
	end

	patternFolder.AddSwitch("Use Pattern", nil, "autofarm", "patternenabled")
	local Pattern = patternFolder.AddDropdown(
		"Pattern",
		{ "CornerXSnake", "Tideshift", "Diamond", "Square", "E_lol" },
		nil,
		nil,
		"autofarm",
		"pattern"
	)

	if context.cfg().misc.custompatterns then
		for k, custompattern in pairs(context.cfg().misc.custompatterns) do
			Pattern.Add(k)
			context.patterns[k] = custompattern
		end
	end

	patternFolder.AddDropdown(
		"Pattern Start",
		{ "Top Left", "Top Right", "Center", "Bottom Left", "Bottom Right" },
		nil,
		nil,
		"autofarm",
		"patternstart"
	)
	patternFolder.AddDropdown("Sprinkler Position", { "Top", "Center", "Bottom" }, nil, nil, "autofarm", "sprinklerpos")
	patternFolder.AddDropdown(
		"Allowed Fields",
		context.availableFields,
		true,
		nil,
		"autofarm",
		"patternblacklist",
		{ Field = true, Multiple = true, Blacklist = true }
	)

	patternFolder.AddTextBox("Import Pattern", function(importedText)
		if importedText ~= "" then
			local ok, result = pcall(context.HttpService.JSONDecode, context.HttpService, importedText)

			if not ok then
				warn(result)
				context.ui().Notify("Custom Pattern", "Failed to import custom pattern")
				return
			end

			local patternName = result[1]
			if
				type(patternName) ~= "string"
				or type(result[2]) ~= "number"
				or type(result[3]) ~= "number"
				or type(result[4]) ~= "number"
				or type(result[5]) ~= "number"
			then
				context.ui().Notify("Custom Pattern", "Failed to import custom pattern")
				return
			end

			if not context.cfg().misc.custompatterns then
				context.cfg().misc.custompatterns = {}
			end

			if not context.patterns[patternName] then
				local patternData = {}

				for i, patternValue in ipairs(result) do
					if i > 1 then
						patternData[i - 1] = patternValue
					end
				end

				context.patterns[patternName] = patternData
				context.cfg().misc.custompatterns[patternName] = patternData
				Pattern.Add(patternName)
				context.ui().Notify("Custom Pattern", "Loaded custom pattern " .. patternName)
				context.saveConfig()
			else
				context.ui().Notify("Custom Pattern", "Pattern with name " .. patternName .. " already exists")
			end
		end
	end, nil, nil, { Clear = true, Size = 200 })

	patternFolder.AddTextBox("Delete Pattern", function(deleteName)
		if
			deleteName == ""
			or deleteName == "CornerXSnake"
			or deleteName == "Diamond"
			or deleteName == "Square"
			or deleteName == "E_lol"
			or deleteName == "Tideshift"
			or not context.patterns[deleteName]
		then
			context.ui().Notify("Custom Pattern", "Pattern not found")
		else
			context.cfg().misc.custompatterns[deleteName] = nil
			context.saveConfig()
			context.patterns[deleteName] = nil
			Pattern.Remove(deleteName)
			context.ui().Notify("Custom Pattern", "Deleted custom pattern " .. deleteName)
		end
	end, nil, nil, { Clear = true, Size = 200 })

	patternFolder.AddButton("Export Pattern", function()
		local pattern = context.cfg().autofarm.pattern
		local patternPoints = context.patterns[pattern]

		if patternPoints then
			local exportData = { pattern }

			for _, patternValue in ipairs(patternPoints) do
				table.insert(exportData, patternValue)
			end

			setclipboard(context.HttpService:JSONEncode(exportData))
			context.ui().Notify("Custom Pattern", "Copied custom pattern " .. pattern)
		end
	end, 100)

	faceFolder.AddSwitch("Face Balloons During Tidal Surge", function(n)
		context.watchBalloons(n)
		context.setFacing(n)
	end, "face", "balloons")

	faceFolder.AddSwitch("Face Golden Balloons During Tidal Surge", function(n)
		context.watchBalloons(n)
		context.setFacing(n)
	end, "face", "gballoons")

	faceFolder.AddSwitch("Face Bubbles", function(n)
		context.setFacing(n)
	end, "face", "bubbles")

	faceFolder.AddSwitch("Face Golden Bubbles", function(n)
		context.setFacing(n)
	end, "face", "gbubbles")

	faceFolder.AddSwitch("Face Blooms", function(n)
		context.setFacing(n)
		context.watchBlooms(n)
	end, "face", "blooms")

	faceFolder.AddSwitch("Face Center", function(n)
		context.setFacing(n)
	end, "face", "center")

	faceFolder.AddSwitch("Face Fires", function(n)
		context.watchFlames(n)
		context.setFacing(n)
	end, "face", "fires")

	faceFolder.AddSwitch("Refresh Flames", nil, "face", "refresh", { FaceFires = true })
	faceFolder.AddSwitch("Farm With Shift Lock", nil, "face", "shiftlock")
	faceFolder.AddDropdown("Face Method", { "Shift Lock", "BodyGyro" }, nil, nil, "face", "method")
	faceFolder.AddDropdown(
		"Shift Lock Direction",
		{ "North", "East", "South", "West" },
		nil,
		nil,
		"face",
		"sldirection"
	)

	Puffshrooms.AddSwitch("Farm Puffshrooms", function(n)
		if n and not context.connections:Get("puffshrooms") then
			context.connections:Add(
				"puffshrooms",
				workspace.Happenings.Puffshrooms.ChildAdded:Connect(function(G)
					context.tracked().puffshrooms[G] = true
				end)
			)

			context.connections:Add(
				"puffshrooms2",
				workspace.Happenings.Puffshrooms.ChildRemoved:Connect(function(G)
					context.tracked().puffshrooms[G] = nil
				end)
			)

			for G, G in ipairs(workspace.Happenings.Puffshrooms:GetChildren()) do
				context.tracked().puffshrooms[G] = true
			end
		elseif not n then
			context.connections:Cancel("puffshrooms")
			context.connections:Cancel("puffshrooms2")
		end
	end, "puffshrooms", "enabled")

	Puffshrooms.AddSwitch("High Level Priority", nil, "puffshrooms", "highlvlpriority")
	Puffshrooms.AddSwitch("Maintain 100x Blessing", nil, "puffshrooms", "maintain")
	Puffshrooms.AddSlider("Minimum Level", nil, 1, 30, "puffshrooms", "min", { Left = true })
	Puffshrooms.AddSlider("Maximum Level", nil, 1, 30, "puffshrooms", "max", { Left = true })
	Puffshrooms.AddSlider("Minimum Time (seconds)", nil, 1, 60, "puffshrooms", "mintime", { Left = true })
	Puffshrooms.AddDropdown("Minimum Rarity", { "Common", "Rare", "Epic" }, nil, nil, "puffshrooms", "rarity")
	Puffshrooms.AddDropdown(
		"Allowed Fields",
		context.availableFields,
		true,
		nil,
		"puffshrooms",
		"blacklistedfields",
		{ Field = true, Multiple = true, Blacklist = true }
	)
	Puffshrooms.AddDropdown(
		"Priority Fields",
		context.availableFields,
		true,
		nil,
		"puffshrooms",
		"priorityfields",
		{ Field = true, Multiple = true }
	)
	followFolder.AddLabel("This will not work if hide other players is enabled")
	followFolder.AddDropdown("Follow Player", "Players", nil, nil, "misc", "follow", { Start = "None" })
	followFolder.AddDropdown(
		"Allowed Fields",
		context.availableFields,
		true,
		nil,
		"misc",
		"followfieldblacklist",
		{ Field = true, Multiple = true, Blacklist = true }
	)
	context.controls["Farm Badges"] = Badges.AddSwitch("Farm Badges", nil, "autofarm", "farmbadges")
	Badges.AddSwitch("Auto Claim Badges", nil, "autofarm", "badgesclaim")
	Badges.AddDropdown(
		"Allowed Badges",
		context.availableFields,
		true,
		nil,
		"autofarm",
		"badgebl",
		{ Field = true, Multiple = true, Blacklist = true }
	)
	Badges.AddDropdown(
		"Priority",
		{ "Highest Level", "Lowest Level", "Lowest Pollen Needed" },
		nil,
		nil,
		"autofarm",
		"badgep"
	)
end
