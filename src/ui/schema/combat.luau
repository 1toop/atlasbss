return function(context)
	do
		local combat = context.controls.combat
		local Combat = combat.AddFolder("Combat")
		local bossTimersFolder = combat.AddFolder("Boss Timers", true)
		local Bosses = combat.AddFolder("Bosses")
		local Monsters = combat.AddFolder("Monsters")
		local viciousFolder = combat.AddFolder("Vicious Bee")
		local windyFolder = combat.AddFolder("Windy Bee", true)
		local crabFolder = combat.AddFolder("Coconut Crab")
		local mondoFolder = combat.AddFolder("Mondo Chick")
		local antFolder = combat.AddFolder("Ant Challenge", true)
		local snailFolder = combat.AddFolder("Stump Snail", true)
		local commandoFolder = combat.AddFolder("Commando Chick", true)
		context.controls["Auto Demon Mask"] = Combat.AddSwitch(
			"Auto Demon Mask",
			nil,
			"combat",
			"demonmask",
			{ Tween = true, Tooltip = "Default mask is located in\nconvert settings" }
		)

		Combat.AddDropdown("Demon Mask Whitelist", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, nil, "combat", "dmwhitelist", { Multiple = true })

		Combat.AddSwitch("Auto Stingers", nil, "combat", "stingers")

		Combat.AddDropdown("Stingers Whitelist", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
		}, nil, nil, "combat", "wlstingers", { Multiple = true })

		Combat.AddSwitch("Auto Star Saw", nil, "combat", "starsaw")

		Combat.AddDropdown("Star Saw Whitelist", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
		}, nil, nil, "combat", "wlstarsaw", { Multiple = true })

		Combat.Toggle(true)
		local commandoLabel = bossTimersFolder.AddLabel("Commando Chick: 0?")
		local crabLabel = bossTimersFolder.AddLabel("Coconut Crab: 0?")
		local tunnelBearLabel = bossTimersFolder.AddLabel("Tunnel Bear: 0?")
		local kingBeetleLabel = bossTimersFolder.AddLabel("King Beetle: 0?")
		local snailLabel = bossTimersFolder.AddLabel("Stump Snail: 0?")
		bossTimersFolder.Toggle(true, true)

		context.threads:Add("Boss Stats", function()
			task.wait(5)

			while task.wait(1) do
				commandoLabel.Text = "Commando Chick: "
					.. (context.mobCooldown(context.monsterSpawners()["Commando Chick"], true) or "✅")
				crabLabel.Text = "Coconut Crab: "
					.. (context.mobCooldown(context.monsterSpawners().CoconutCrab, true) or "✅")
				tunnelBearLabel.Text = "Tunnel Bear: "
					.. (context.mobCooldown(context.monsterSpawners().TunnelBear, true) or "✅")
				kingBeetleLabel.Text = "King Beetle: "
					.. (context.mobCooldown(context.monsterSpawners()["King Beetle Cave"], true) or "✅")
				snailLabel.Text = "Stump Snail: "
					.. (context.mobCooldown(context.monsterSpawners().StumpSnail, true) or "✅")
			end
		end)

		Bosses.AddSwitch("Wait For Baby Love", nil, "combat", "babylove")
		Bosses.AddSwitch("Auto Kill Tunnel Bear", nil, "combat", "killtunnelbear")
		Bosses.AddSwitch("Auto Kill King Beetle", nil, "combat", "killkingbeetle")
		Bosses.AddSwitch("Auto King Beetle Amulet", nil, "amulet", "kb")
		Bosses.AddSwitch("Auto Keep Old", nil, "amulet", "kb2")
		Bosses.AddAmuletModal("King Beetle Amulet", "kb", true)
		Monsters.AddSwitch("Auto Avoid Mobs", nil, "combat", "avoidmobs")
		Monsters.AddSwitch("Auto Kill Aphid", nil, "combat", "killAphid")
		Monsters.AddSwitch("Auto Kill Ladybug", nil, "combat", "killLadybug")
		Monsters.AddSwitch("Auto Kill Rhino Beetle", nil, "combat", "killRhinoBeetle")
		Monsters.AddSwitch("Auto Kill Spider", nil, "combat", "killSpider")
		Monsters.AddSwitch("Auto Kill Mantis", nil, "combat", "killMantis")
		Monsters.AddSwitch("Auto Kill Scorpion", nil, "combat", "killScorpion")
		Monsters.AddSwitch("Auto Kill Werewolf", nil, "combat", "killWerewolf")
		viciousFolder.AddSwitch("Auto Kill Vicious Bee", nil, "combat", "killvicious")
		viciousFolder.AddSwitch("Gifted Vicious Only", nil, "combat", "giftedvicious")
		viciousFolder.AddSlider("Min Level", nil, 1, 12, "combat", "viciousmin", { Left = true })
		viciousFolder.AddSlider("Max Level", nil, 1, 12, "combat", "viciousmax", { Left = true })

		windyFolder.AddSwitch("Auto Kill Windy Bee", function(n)
			context.watchNpcBees(n)
			context.watchClouds(n)

			if not n then
				context.threads:Cancel("windyfield")
			end
		end, "combat", "killwindy")

		context.controls["Auto Donate Cloud Vials"] = windyFolder.AddSwitch(
			"Auto Donate Cloud Vials",
			nil,
			"combat",
			"donatevials",
			{ Tooltip = "Auto toys also needs to be enabled" }
		)
		windyFolder.AddSlider("Min Level", nil, 1, 25, "combat", "windymin", { Left = true })
		windyFolder.AddSlider("Max Level", nil, 1, 25, "combat", "windymax", { Left = true })
		context.controls["Auto Coconut Crab"] =
			crabFolder.AddSwitch("Auto Kill Coconut Crab", nil, "combat", "killcrab")
		crabFolder.AddSwitch("Auto Oil", nil, "combat", "craboil")
		mondoFolder.AddSwitch("Auto Kill Mondo Chick", nil, "combat", "killmondochick")
		mondoFolder.AddSwitch("Collect Mondo Chick Loot", nil, "combat", "lootmondo")
		mondoFolder.AddSlider(
			"Time To Kill Mondo Chick At (minutes)",
			nil,
			1,
			15,
			"combat",
			"mondochicktime",
			{ Left = true }
		)
		mondoFolder.AddSwitch("Prepare To Kill Mondo Chick", nil, "combat", "mondoprep")
		mondoFolder.AddSlider("Time Before Spawning (seconds)", nil, 1, 60, "combat", "mondopreptime", { Left = true })
		antFolder.AddLabel("Fire cannot be dodged if hide flowers is enabled")
		antFolder.AddSwitch("Auto Ant Challenge", nil, "ant", "enabled")
		antFolder.AddSwitch("Auto Buy Ant Pass", nil, "ant", "antpass")
		antFolder.AddSwitch("Auto Ant Amulet", nil, "amulet", "ant")
		antFolder.AddSwitch("Auto Keep Old", nil, "amulet", "ant2")
		antFolder.AddAmuletModal("Ant Amulet", "ant")
		commandoFolder.AddSwitch("Auto Kill Commando Chick", nil, "combat", "killcommando", { Tween = true })
		commandoFolder.AddSwitch("Respawn When Shell", nil, "combat", "commandoshell")
		commandoFolder.AddSwitch("Help Alt", nil, "combat", "commandohelp", { Tween = true })
		snailFolder.AddSwitch("Train Stump Snail", nil, "combat", "snail")
		snailFolder.AddSwitch("Auto Shell Amulet", nil, "amulet", "snail")
		snailFolder.AddSwitch("Auto Keep Old", nil, "amulet", "snail2")
		snailFolder.AddAmuletModal("Shell Amulet", "snail")
		local stickBugFolder = combat.AddFolder("Stick Bug Challenge", true)
		stickBugFolder.AddSwitch("Destroy Totems", function(enabled)
			if enabled then
				for _, particle in ipairs(workspace.Particles:GetChildren()) do
					if particle.Name == "StickBugTotem" then
						context.tracked().totems[particle] = true
					end
				end
			end
		end, "stickbug", "destroytotems", { Tooltip = "Autofarm also needs to be enabled" })
		stickBugFolder.AddSwitch("Collect Loot", nil, "stickbug", "loot")
		stickBugFolder.AddSwitch("Auto Stick Bug Amulet", nil, "amulet", "sb")
		stickBugFolder.AddSwitch("Auto Keep Old", nil, "amulet", "sb2")
		stickBugFolder.AddAmuletModal("Stick Bug Amulet", "sb")

		if context.state().beesmas then
			local Beesmas = combat.AddFolder("Beesmas", true)
			context.controls["Auto Snowbear"] = Beesmas.AddSwitch("Auto Snowbear", nil, "beesmas", "snowbear")

			context.controls["Auto Robo Party"] = Beesmas.AddSwitch("Auto Robo Party", function(n)
				context.watchRbcMobs(n)
			end, "beesmas", "roboparty")

			Beesmas.AddSwitch("Auto Spawn Robo Party", nil, "beesmas", "partyspawn")

			Beesmas.AddDropdown("Mobs To Kill", {
				"Party Cogmower",
				"Party Cogturret",
				"Party Mechsquito",
				"Party Mega Mechsquito",
			}, nil, nil, "beesmas", "partymobsbl2", { Multiple = true, Blacklist = true })
		end
	end
end
