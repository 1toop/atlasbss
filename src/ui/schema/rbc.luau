return function(context)
	do
		local rbcFolder = context.controls.rbc.AddFolder("Robo Bear Challenge")
		local rbcQuestFolder = context.controls.rbc.AddFolder("Quest Settings", true)
		local rbcUpgradeFolder = context.controls.rbc.AddFolder("Upgrade Settings", true)
		local rbcEquipmentFolder = context.controls.rbc.AddFolder("Equipment Settings", true)
		local rbcAmuletFolder = context.controls.rbc.AddFolder("Amulet Settings", true)

		context.controls["Auto RBC"] = rbcFolder.AddSwitch("Auto RBC", function(n)
			context.watchRbcMobs(n)
		end, "rbc", "enabled")

		rbcFolder.AddDropdown("Preset", { "Blue", "Red", "White" }, nil, nil, "rbc", "preset")

		if not context.cfg().rbc.buydrives then
			context.cfg().rbc.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
		end

		rbcFolder.AddDropdown(
			"Drives To Buy",
			{ "Blue", "Red", "White", "Glitched" },
			nil,
			nil,
			"rbc",
			"buydrives",
			{ Multiple = true }
		)

		if not context.cfg().rbc.usedrives then
			context.cfg().rbc.usedrives = { Blue = true, Red = true, White = true, Glitched = true }
		end

		rbcFolder.AddDropdown(
			"Drives To Use",
			{ "Blue", "Red", "White", "Glitched" },
			nil,
			nil,
			"rbc",
			"usedrives",
			{ Multiple = true }
		)
		rbcFolder.AddSwitch("Quit After Round", nil, "rbc", "stoproundend")
		rbcFolder.AddSwitch(
			"Disable RBC After Round",
			nil,
			"rbc",
			"disableroundend",
			{ Tooltip = "This is useful for when you want to do\nthe next round manually" }
		)
		rbcFolder.AddSlider("Maximum Round", nil, 4, 25, "rbc", "maxround", { Left = true })
		rbcFolder.AddSwitch("Auto Buy Robo Pass", nil, "rbc", "buypass")
		rbcFolder.AddSlider("Purchase Cooldown (mins)", nil, 0, 120, "rbc", "passcooldown", { Left = true })
		rbcFolder.AddSwitch("Maintain 10x Precision", nil, "rbc", "precise")
		rbcFolder.AddSlider("Minimum Round", nil, 1, 15, "rbc", "precisemin", { Left = true })
		rbcFolder.AddSwitch("Reroll Bees For Digital", nil, "rbc", "rerollbees")
		rbcFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollbeesmax", { Left = true })
		rbcFolder.AddSwitch("Kill Gold Cogmowers", nil, "rbc", "goldcogmowers")

		rbcFolder.AddSwitch(
			"Track Mobs",
			function(n)
				if n then
					local n, q = pcall(context.watchLocalFX)

					if not n then
						context.ui().Notify("Track Mobs", "Failed to hook function:\n" .. tostring(q))
					end
				end
			end,
			"rbc",
			"trackmobs",
			{
				Hook = true,
				Tooltip = [[This tracks where the starting and ending
positions of mobs are using remotes for
more accurate dodging]],
			}
		)

		context.controls["Auto Use Materials"] =
			rbcFolder.AddSwitch("Auto Use Materials", nil, "rbc", "materialsenabled")

		rbcFolder.AddModal("Configure Materials", {
			"Gumdrops",
			"Stinger",
			"Enzymes",
			"Glue",
			"Oil",
			"Snowflake",
			"Blue Extract",
			"Red Extract",
			"Jelly Beans",
			"Tropical Drink",
			"Purple Potion",
			"Super Smoothie",
		}, 135, "RBC Materials")

		rbcFolder.Toggle(true)
		rbcQuestFolder.AddDropdown(
			"Best Blue Field",
			context.state().bluefields,
			true,
			nil,
			"rbc",
			"bestbluefield",
			{ Field = true, Width = 250 }
		)
		rbcQuestFolder.AddDropdown(
			"Best Red Field",
			context.state().redfields,
			true,
			nil,
			"rbc",
			"bestredfield",
			{ Field = true, Width = 250 }
		)
		rbcQuestFolder.AddDropdown(
			"Best White Field",
			context.state().whitefields,
			true,
			nil,
			"rbc",
			"bestwhitefield",
			{ Field = true, Width = 250 }
		)
		rbcQuestFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "rbc", "goomethod")
		rbcQuestFolder.AddSwitch("Auto Homepage", nil, "rbc", "homepage")
		rbcQuestFolder.AddSlider("Minimum Level", nil, 1, 10, "rbc", "homepagemin", { Left = true })
		rbcQuestFolder.AddSwitch("Choose Highest Cog Quest", nil, "rbc", "highestcog")
		rbcQuestFolder.AddSwitch("Allow Convert For Cogs", nil, "rbc", "cogconvert")
		rbcQuestFolder.AddSlider("Maximum Round For Cog Quest", nil, 1, 15, "rbc", "highestcogmax", { Left = true })
		rbcQuestFolder.AddSwitch("Reroll If Hive Color Not Met", nil, "rbc", "rerollquests")
		rbcQuestFolder.AddSlider("Minimum Round For Reroll", nil, 4, 25, "rbc", "rerollmin", { Left = true })
		rbcQuestFolder.Toggle(true, true)
		rbcUpgradeFolder.AddSwitch("Buy Cog Upgrades", nil, "rbc", "cogupgrades")
		context.controls["Auto Buy Upgrades"] =
			rbcUpgradeFolder.AddSwitch("Auto Buy Upgrades", nil, "rbc", "upgradesenabled")
		rbcUpgradeFolder.AddSwitch("Reroll After Buying", nil, "rbc", "rerollupgrades")
		rbcUpgradeFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollupgmax", { Left = true })

		rbcUpgradeFolder.AddModal("Configure Upgrades", {
			"Botnet",
			"Credit",
			"Defragment",
			"Homepage",
			"Iterate",
			"Overfit: Blue",
			"Overfit: Red",
			"Overfit: White",
			"Sharpen",
			"APM",
			"Blue Screen",
			"Commit",
			"Crypto",
			"Dynamo",
			"Equalize",
			"Expansion",
			"GPU",
			"Multithread",
			"Nullify",
			"Outsource",
			"RAM",
			"Router",
			"Saturate",
			"SSD: Blue",
			"SSD: Red",
			"SSD: White",
			"Subscribe",
			"Virus",
			"VPN",
			"Bandwidth",
			"Base-15",
			"beeBay",
			"Client-Side",
			"Demarcate",
			"F5",
			"Fission",
			"FOV",
			"Furnace",
			"HDD",
			"Inject",
			"Invert",
			"Malware",
			"Network",
			"NFT",
			"Normalize",
			"Pop-Up",
			"Proxy",
			"Refactor",
			"Respec: Blue",
			"Respec: Red",
			"Respec: White",
			"RGB",
			"Synchronize",
			"Torrent",
			"Trojan",
			"Virtual Pet",
			"White Noise",
			"Bluetooth",
			"Bruteforce",
			"Codec",
			"Corrupt",
			"Fluid Simulation",
			"Optimize",
			"Overclock",
			"Pseudo-RNG",
			"Reboot",
			"Stack Overflow",
			"The Cloud",
			"Wifi",
		}, 135, "RBC Upgrades")

		rbcUpgradeFolder.Toggle(true, true)
		context.controls["Auto RBC Mask"] = rbcEquipmentFolder.AddSwitch("Auto Equip Mask", nil, "rbc", "mask")
		rbcEquipmentFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "maskround", { Left = true })

		local maskNames = {
			"Diamond Mask",
			"Bubble Mask",
			"Demon Mask",
			"Fire Mask",
			"Gummy Mask",
			"Honey Mask",
		}

		local toolNames = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }
		rbcEquipmentFolder.AddDropdown("Best Blue Mask", maskNames, nil, nil, "rbc", "bluemask", { Width = 250 })
		rbcEquipmentFolder.AddDropdown("Best Red Mask", maskNames, nil, nil, "rbc", "redmask", { Width = 250 })
		rbcEquipmentFolder.AddDropdown("Best White Mask", maskNames, nil, nil, "rbc", "whitemask", { Width = 250 })
		context.controls["Auto RBC Tool"] = rbcEquipmentFolder.AddSwitch("Auto Equip Tool", nil, "rbc", "tool")
		rbcEquipmentFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "toolround", { Left = true })
		rbcEquipmentFolder.AddDropdown("Best Blue Tool", toolNames, nil, nil, "rbc", "bluetool", { Width = 250 })
		rbcEquipmentFolder.AddDropdown("Best Red Tool", toolNames, nil, nil, "rbc", "redtool", { Width = 250 })
		rbcEquipmentFolder.AddDropdown("Best White Tool", toolNames, nil, nil, "rbc", "whitetool", { Width = 250 })
		rbcEquipmentFolder.Toggle(true, true)
		rbcAmuletFolder.AddSwitch("Auto Cog Amulet", nil, "amulet", "rbc")
		rbcAmuletFolder.AddSwitch("Auto Keep Old", nil, "amulet", "rbc2")
		rbcAmuletFolder.AddAmuletModal("Cog Amulet", "rbc")
		rbcAmuletFolder.Toggle(true, true)
	end
end
