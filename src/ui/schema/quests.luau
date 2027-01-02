return function(context)
	do
		local quests = context.controls.quests
		local Quests = quests.AddFolder("Quests")
		local questSettingsFolder = quests.AddFolder("Quest Settings", true)
		local mainQuestFolder = quests.AddFolder("Main Quest Toggles")
		local repeatQuestFolder = quests.AddFolder("Repeatable Quest Toggles")
		local feedFolder = quests.AddFolder("Feed Settings", true)
		Quests.AddSwitch("Auto Quest", nil, "autoquest", "enabled")

		local questNpcs = {
			"Bee Bear",
			"Black Bear",
			"Brown Bear",
			"Bucko Bee",
			"Dapper Bear",
			"Honey Bee",
			"Mother Bear",
			"Onett",
			"Panda Bear",
			"Polar Bear",
			"Riley Bee",
			"Science Bear",
			"Spirit Bear",
		}

		if not context.state().beesmas then
			table.remove(questNpcs, 1)
		end

		Quests.AddDropdown("Auto Claim Quests", questNpcs, nil, nil, "autoquest", "claim2", { Multiple = true })
		Quests.Toggle(true)
		context.controls.bestbluefield = questSettingsFolder.AddDropdown(
			"Best Blue Field",
			context.state().bluefields,
			true,
			nil,
			"autoquest",
			"bestbluefield",
			{ Field = true, Width = 250 }
		)
		context.controls.bestredfield = questSettingsFolder.AddDropdown(
			"Best Red Field",
			context.state().redfields,
			true,
			nil,
			"autoquest",
			"bestredfield",
			{ Field = true, Width = 250 }
		)
		context.controls.bestwhitefield = questSettingsFolder.AddDropdown(
			"Best White Field",
			context.state().whitefields,
			true,
			nil,
			"autoquest",
			"bestwhitefield",
			{ Field = true, Width = 250 }
		)
		questSettingsFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "autoquest", "goomethod")

		if context.state().beesmas then
			questSettingsFolder.AddSwitch("Do Xmas Quests", nil, "autoquest", "xmas")
		end

		questSettingsFolder.AddSwitch("Farm Pollen", nil, "autoquest", "pollen")
		questSettingsFolder.AddSwitch("Farm Goo", nil, "autoquest", "goo")
		questSettingsFolder.AddSwitch("Farm Mobs", nil, "autoquest", "mobs")

		context.controls["Farm Ants"] = questSettingsFolder.AddSwitch("Farm Ants", function(n)
			context.watchFlowers(n)
		end, "autoquest", "ants")

		questSettingsFolder.AddSwitch("Farm Rage Tokens", nil, "autoquest", "ragetokens")
		questSettingsFolder.AddSwitch("Farm Puffshrooms", nil, "autoquest", "puffshrooms")
		questSettingsFolder.AddSwitch("Farm Blooms", nil, "autoquest", "blooms")

		questSettingsFolder.AddSwitch("Do Duped Tokens", function(n)
			context.watchDupedTokens(n)
			context.watchAlerts(n)
		end, "autoquest", "dupedtokens")

		questSettingsFolder.AddSwitch("Do Wind Shrine", nil, "autoquest", "windshrine")
		questSettingsFolder.AddSwitch("Do Memory Match", nil, "autoquest", "memorymatch")
		questSettingsFolder.AddSwitch("Share Jelly Beans", nil, "autoquest", "sharebeans")
		questSettingsFolder.AddSwitch("Craft Items", nil, "autoquest", "craft")
		questSettingsFolder.AddSwitch("Use Toys", nil, "autoquest", "toys")
		questSettingsFolder.AddSwitch("Use Tools", nil, "autoquest", "tools")
		context.controls["Auto Quest Planters"] =
			questSettingsFolder.AddSwitch("Plant Planters", nil, "autoquest", "planters")

		questSettingsFolder.AddDropdown("Allowed Planters", {
			"Paper Planter",
			"Plastic Planter",
			"Candy Planter",
			"Red Clay Planter",
			"Blue Clay Planter",
			"Tacky Planter",
			"Pesticide Planter",
			"Petal Planter",
			"Heat-Treated Planter",
			"Hydroponic Planter",
			"The Planter Of Plenty",
		}, nil, nil, "autoquest", "allowedplanters", { Planter = true, Multiple = true, Width = 250 })

		questSettingsFolder.Toggle(true, true)

		if context.state().beesmas then
			mainQuestFolder.AddSwitch("Auto Bee Bear", nil, "autoquest", "beebear")
			mainQuestFolder.AddSwitch("Auto Gummy Bear", nil, "autoquest", "gummybear")
			mainQuestFolder.AddSwitch("Auto Stick Bug", nil, "autoquest", "stickbug", { Tween = true })
		end

		for _, questEntry in ipairs({
			{ "Auto Black Bear", "blackbear" },
			{ "Auto Mother Bear", "motherbear" },
			{ "Auto Panda Bear", "pandabear" },
			{ "Auto Science Bear", "sciencebear" },
			{ "Auto Dapper Bear", "dapperbear" },
			{ "Auto Onett", "onett" },
			{ "Auto Spirit Bear", "spiritbear" },
		}) do
			mainQuestFolder.AddSwitch(questEntry[1], nil, "autoquest", questEntry[2])
		end

		mainQuestFolder.Toggle(true, true)

		for _, repeatQuestEntry in ipairs({
			{ "Auto Black Bear", "blackbear2" },
			{ "Auto Brown Bear", "brownbear" },
			{ "Auto Bucko Bee", "buckobee" },
			{ "Auto Riley Bee", "rileybee" },
			{ "Auto Honey Bee", "honeybee" },
			{ "Auto Polar Bear", "polarbear" },
		}) do
			repeatQuestFolder.AddSwitch(repeatQuestEntry[1], nil, "autoquest", repeatQuestEntry[2])
		end

		repeatQuestFolder.Toggle(true, true)
		feedFolder.AddSwitch("Feed Bees", nil, "autoquest", "feedbees")
		feedFolder.AddSwitch("Level Up Bees", nil, "autoquest", "levelbees")
		feedFolder.AddSwitch("Purchase Treats To Level Up", nil, "autoquest", "treats")
		feedFolder.AddSwitch("Use Royal Jelly", nil, "autoquest", "rj")

		feedFolder.AddDropdown("Allowed Bees To RJ", {
			"BasicBee",
			"BomberBee",
			"BraveBee",
			"BumbleBee",
			"CoolBee",
			"HastyBee",
			"LookerBee",
			"RadBee",
			"RascalBee",
			"StubbornBee",
		}, nil, nil, "autoquest", "rjbl", { Multiple = true, Blacklist = true })

		feedFolder.Toggle(true, true)
	end
end
