return function(context)
	local toys = context.controls.toys

	do
		local Toys = toys.AddFolder("Toys")
		local Beesmas = context.state().beesmas and toys.AddFolder("Beesmas", true)
		local beesmas = context.state().beesmas and toys.AddFolder("Gummy Beacon", true)
		local Miscellaneous = toys.AddFolder("Miscellaneous", true)
		local Boosters = toys.AddFolder("Boosters")
		local Dispensers = toys.AddFolder("Dispensers")
		local memoryMatchFolder = toys.AddFolder("Memory Match")
		local windShrineFolder = toys.AddFolder("Wind Shrine")
		local Materials = toys.AddFolder("Materials")
		local Stickers = toys.AddFolder("Stickers")
		local conversionsSlider = nil
		local whitelistDropdown = nil
		local autoToys = Toys.AddSwitch("Auto Toys", nil, "toys", "enabled")

		Toys.AddSwitch("Allow Gather Interrupt", function(n)
			if conversionsSlider then
				conversionsSlider.SetVisible(not n)
				whitelistDropdown.SetVisible(not n)
				Toys.Refresh()
			end
		end, "toys", "interrupt", { Tooltip = "If to stop farming when planters\nor other things are ready" })

		conversionsSlider = Toys.AddSlider("Amount Of Conversions", nil, 1, 10, "toys", "conversions", { Left = true })
		whitelistDropdown = Toys.AddDropdown(
			"Gather Interrupt Whitelist",
			{ "Combat", "Planters", "Toys" },
			nil,
			nil,
			"toys",
			"intwhitelist",
			{ Multiple = true, Width = 250 }
		)

		Toys.AddButton("Reset Timers", function()
			context.setCache({ Materials = {} })
			context.toyUse().time = {}
			context.inventory().time = {}
			context.saveConfig(true)
		end, 96)

		if context.cfg().toys.interrupt then
			conversionsSlider.SetVisible(false)
			whitelistDropdown.SetVisible(false)
		end

		Toys.Toggle(true)

		if Beesmas then
			for _, beesmasToy in ipairs({
				{ "Auto Beesmas Feast", "beesmasfeast" },
				{ "Auto Candles", "candles" },
				{ "Auto Gingerbread House", "gingerbreadhouse" },
				{ "Auto Onett's Lid Art", "onettlidart" },
				{ "Auto Samovar", "samovar" },
				{ "Auto Stockings", "stockings" },
				{ "Auto Snow Machine", "snowmachine" },
			}) do
				context.controls[beesmasToy[1]] = Beesmas.AddSwitch(beesmasToy[1], nil, "beesmas", beesmasToy[2])
			end

			Beesmas.Toggle(true, true)

			beesmas.AddSwitch("Auto Gummy Beacon", function(n)
				context.watchAlerts(n)
			end, "beesmas", "gummybeacon")

			context.controls["Auto Gummy Beacon"] =
				beesmas.AddSwitch("Auto Activate", nil, "beesmas", "gummybeacon2", { Cannon = true })
			beesmas.AddDropdown(
				"Allowed Fields",
				context.availableFields,
				true,
				nil,
				"beesmas",
				"gummybeacon3",
				{ Field = true, Multiple = true, Blacklist = true }
			)
		end

		for _, miscToy in ipairs({
			{ "Auto Honeystorm", "honeystorm" },
			{ "Auto Wealth Clock", "wealthclock" },
			{ "Auto Sprout Summoner", "sproutsummoner" },
			{ "Auto Meteor Shower", "meteor" },
		}) do
			context.controls[miscToy[1]] = Miscellaneous.AddSwitch(
				miscToy[1],
				nil,
				"toys",
				miscToy[2],
				miscToy[1] == "Auto Meteor Shower" and { Cannon = true } or nil
			)
		end

		if not context.state().beesmas then
			Miscellaneous.Toggle(true, true)
		end

		Boosters.AddSwitch("Auto Boosters", function(n)
			context.watchAlerts(n)
			if n and not context.cfg().toys.enabled then
				autoToys.Set(true)
			end
		end, "boosters", "enabled2")

		Boosters.AddSwitch(
			"Require Field Booster",
			nil,
			"boosters",
			"required",
			{ Tooltip = "Requires a field booster before using\nany other boosters" }
		)
		Boosters.AddDropdown(
			"Allowed Fields",
			context.availableFields,
			true,
			nil,
			"boosters",
			"fieldsblacklist",
			{ Field = true, Multiple = true, Blacklist = true }
		)

		context.controls.Boosters = Boosters.AddDropdown("Allowed Boosters", {
			"Field Booster",
			"Blue Field Booster",
			"Red Field Booster",
			"Loaded Dice",
			"Smooth Dice",
			"Field Dice",
			"Glitter",
		}, nil, nil, "boosters", "allowed", { Multiple = true })

		Boosters.AddSlider("Minimum Field Boost To Farm", nil, 1, 4, "boosters", "min", { Left = true })
		Boosters.AddSlider("Wanted Field Boost", nil, 1, 4, "boosters", "wanted", { Left = true })
		Boosters.AddSlider("Min Time Left To Roll Dice", nil, 0, 120, "boosters", "dicetime", { Left = true })
		Dispensers.AddSwitch("Auto Blueberry Dispenser", nil, "dispensers", "blueberry", { Group = true })
		Dispensers.AddSwitch("Auto Honey Dispenser", nil, "dispensers", "honey", { Group = true })
		Dispensers.AddSwitch("Auto Strawberry Dispenser", nil, "dispensers", "strawberry", { Group = true })
		Dispensers.AddSwitch("Auto Treat Dispenser", nil, "dispensers", "treat", { Group = true })
		Dispensers.AddSwitch("Auto Coconut Dispenser", nil, "dispensers", "coconut")
		context.controls["Auto Ant Pass Dispenser"] =
			Dispensers.AddSwitch("Auto Ant Pass Dispenser", nil, "dispensers", "antpass")
		context.controls["Auto Robo Pass Dispenser"] =
			Dispensers.AddSwitch("Auto Robo Pass Dispenser", nil, "dispensers", "robopass")
		context.controls["Auto Royal Jelly Dispenser"] =
			Dispensers.AddSwitch("Auto Royal Jelly Dispenser", nil, "dispensers", "royaljelly", { Cannon = true })
		context.controls["Auto Glue Dispenser"] = Dispensers.AddSwitch("Auto Glue Dispenser", nil, "dispensers", "glue")

		local donateIconIds = {
			Treat = "2028574353",
			["Sunflower Seed"] = "1952682401",
			Strawberry = "1952740625",
			Pineapple = "1952796032",
			Blueberry = "2028453802",
			Coconut = "3012679515",
			Gumdrops = "1838129169",
			["Field Dice"] = "2863468407",
			["Jelly Beans"] = "3080740120",
			["Moon Charm"] = "2306224708",
			["Royal Jelly"] = "1471882621",
		}

		memoryMatchFolder.AddDropdown("Blacklisted Items", donateIconIds, true, function(n)
			local H = context.memoryMatch.blacklist

			for l, G in pairs(donateIconIds) do
				H[G] = n[l] and true or nil
			end
		end, "memorymatch", "blacklist", { Multiple = true, Width = 250 })

		memoryMatchFolder.AddSwitch("Auto Memory Match", nil, "memorymatch", "basic")
		memoryMatchFolder.AddSwitch("Auto Mega Memory Match", nil, "memorymatch", "mega")
		memoryMatchFolder.AddSwitch(
			"Auto Night Memory Match",
			nil,
			"memorymatch",
			"night",
			{ Tooltip = "Requires walk speed below 50" }
		)
		memoryMatchFolder.AddSwitch("Auto Extreme Memory Match", nil, "memorymatch", "extreme")

		if context.state().beesmas then
			context.controls["Auto Winter Memory Match"] =
				memoryMatchFolder.AddSwitch("Auto Winter Memory Match", nil, "beesmas", "wintermm")
		end

		context.controls["Auto Wind Shrine"] = windShrineFolder.AddSwitch("Auto Wind Shrine", nil, "toys", "windshrine")
		windShrineFolder.AddSwitch("Farm Winds", nil, "toys", "farmwinds")
		windShrineFolder.AddDropdown(
			"Allowed Fields",
			context.availableFields,
			true,
			nil,
			"toys",
			"windsblacklist",
			{ Field = true, Multiple = true, Blacklist = true }
		)

		windShrineFolder.AddTextBox("Item Name", function(n)
			context.cfg().toys.shrineitem = n
			context.saveConfig()
		end, context.cfg().toys.shrineitem, true, { Size = 200 })

		local Amount = nil

		Amount = windShrineFolder.AddTextBox("Amount", function(n)
			if n > 500 then
				Amount.Set(500)
				context.cfg().toys.shrineamount = 500
				context.saveConfig()
			else
				context.cfg().toys.shrineamount = n
				context.saveConfig()
			end
		end, context.cfg().toys.shrineamount, true, { Size = 200, Number = true })

		windShrineFolder.AddButton("Check Favour", function()
			local number = context.gameApi():Cache({ "WindShrine", "WindyFavor" })

			if number then
				context.ui().Notify("Wind Shrine Favour", "Favour: " .. context.formatNumber(number))
			end
		end, 100)

		Materials.AddSwitch(
			"Auto Use Materials",
			nil,
			"toys",
			"materials",
			{ Tooltip = "Enable to use gumdrops during\ninfinite gumdrop ability" }
		)

		Materials.AddModal("Configure Materials", {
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
		}, 135, "Materials")

		context.controls["Auto Sticker Stacker"] =
			Stickers.AddSwitch("Auto Sticker Stacker", nil, "toys", "stickerstacker")
		Stickers.AddDropdown("Stack Method", { "Tickets", "Stickers" }, nil, nil, "toys", "stackmethod")
		local stackDropdown = nil

		stackDropdown = Stickers.AddDropdown("Manage Stacker Stickers", nil, nil, function(n)
			stackDropdown.Remove(n)
			context.cfg().toys.stackselect[n] = nil
			context.saveConfig()
		end, nil, nil, { Noupdate = true })

		if context.cfg().toys.stackselect then
			for k in pairs(context.cfg().toys.stackselect) do
				stackDropdown.Add(k)
			end
		end

		Stickers.AddTextBox("Add Sticker", function(stickerInput)
			if not context.cfg().toys.stackselect then
				context.cfg().toys.stackselect = {}
			end

			if stickerInput == "" then
				return
			end
			local stickerName = string.gsub(stickerInput, "\n", "")
			context.cfg().toys.stackselect[stickerName] = true
			stackDropdown.Add(stickerName)
			context.saveConfig()
		end, nil, true, { Clear = true, Size = 200 })

		Stickers.AddButton("Add Stickers In Inventory", function()
			if not context.cfg().toys.stackselect then
				context.cfg().toys.stackselect = {}
			end

			local foundAny = false
			local stickerFiles =
				context.secureCall()(context.gameApi().StickerStack.GetDonatableStickerFiles, context.gameApi():Cache())

			for _, stickerFile in ipairs(stickerFiles) do
				local stickerType = context.secureCall()(stickerFile.GetTypeName, stickerFile)

				if
					not (
						not stickerType
						or not (not string.find(stickerType, "Star Sign") and not string.find(stickerType, "Cub Skin"))
					)
				then
					context.cfg().toys.stackselect[stickerType] = true
					context.saveConfig()
					foundAny = true
					stackDropdown.Add(stickerType)
				end
			end

			if not foundAny then
				context.ui().Notify("Auto Sticker Stacker", "No donatable stickers found")
			else
				context.ui().Notify("Auto Sticker Stacker", "Donatable stickers added to list")
			end
		end, 165)

		context.controls["Auto Delete Stickers"] =
			Stickers.AddSwitch("Auto Delete Stickers", nil, "toys", "discardstickers")
		local discardDropdown = nil

		discardDropdown = Stickers.AddDropdown("Manage Discard Stickers", nil, nil, function(n)
			context.cfg().toys.discardselect[n] = nil
			discardDropdown.Remove(n)
			context.saveConfig()
		end, nil, nil, { Noupdate = true })

		if context.cfg().toys.discardselect then
			for k in pairs(context.cfg().toys.discardselect) do
				discardDropdown.Add(k)
			end
		end

		Stickers.AddTextBox("Add Sticker", function(discardInput)
			if not context.cfg().toys.discardselect then
				context.cfg().toys.discardselect = {}
			end

			if discardInput == "" then
				return
			end
			local discardName = string.gsub(discardInput, "\n", "")
			context.cfg().toys.discardselect[discardName] = true
			discardDropdown.Add(discardName)
			context.saveConfig()
		end, nil, true, { Clear = true, Size = 200 })

		Stickers.AddButton("Add Leaves Stickers", function()
			if not context.cfg().toys.discardselect then
				context.cfg().toys.discardselect = {}
			end

			for _, leafSticker in ipairs({
				"Blowing Leaf",
				"Cordate Leaf",
				"Cunate Leaf",
				"Elliptic Leaf",
				"Hastate Leaf",
				"Lanceolate Leaf",
				"Lyrate Leaf",
				"Oblique Leaf",
				"Rhomboid Leaf",
				"Reniform Leaf",
				"Spatulate Leaf",
			}) do
				context.cfg().toys.discardselect[leafSticker] = true
				discardDropdown.Add(leafSticker)
			end

			context.saveConfig()
			context.ui().Notify("Auto Delete Stickers", "Leaves added to list")
		end, 140)

		context.controls["Auto Sticker Printer"] =
			Stickers.AddSwitch("Auto Sticker Printer", nil, "toys", "stickerprinter")

		Stickers.AddDropdown("Egg Types", {
			"Basic Egg",
			"Silver Egg",
			"Gold Egg",
			"Diamond Egg",
			"Mythic Egg",
			"Star Egg",
			"Gifted Silver Egg",
			"Gifted Gold Egg",
			"Gifted Diamond Egg",
			"Gifted Mythic Egg",
		}, nil, nil, "toys", "printereggs", { Multiple = true })

		Stickers.AddSwitch("Auto Collect Hidden Stickers", function(n)
			if n and not context.connections:Get("stickers") then
				context.connections:Add(
					"stickers",
					workspace.HiddenStickers.ChildAdded:Connect(function(G)
						context.tracked().stickers[G] = true
					end)
				)

				context.connections:Add(
					"stickers2",
					workspace.HiddenStickers.ChildRemoved:Connect(function(G)
						context.tracked().stickers[G] = nil
					end)
				)

				for G, G in ipairs(workspace.HiddenStickers:GetChildren()) do
					context.tracked().stickers[G] = true
				end
			elseif not n then
				context.connections:Cancel("stickers")
				context.connections:Cancel("stickers2")
			end
		end, "toys", "hiddenstickers", { Tween = true })
	end

	local Progression = toys.AddFolder("Progression")
	Progression.AddLabel("Default route is blue.")
	context.controls["Next Item"] = Progression.AddLabel("Next item: ?")
	context.controls["Hive Slot"] = Progression.AddLabel("Next hive slot: 0?")
	context.controls["Auto Progression"] = Progression.AddSwitch(
		"Auto Progression",
		nil,
		"toys",
		"prog",
		{ Tooltip = "Lava Shop items are skipped in Walk mode" }
	)
	Progression.AddSwitch("Show Blender Messages", nil, "toys", "progblender")

	Progression.AddTextBox("Import Route", function(routeText)
		if routeText == "" or not string.find(routeText, "{") or not string.find(routeText, "}") then
			context.ui().Notify("Auto Progression", "Invalid route data")
		else
			local ok, route = pcall(context.HttpService.JSONDecode, context.HttpService, routeText)

			if not ok then
				warn(route)
				context.ui().Notify("Auto Progression", "Failed to import route")
				return
			end

			context.remoteData().time = nil
			context.state().progfields = nil
			context.ui().Notify("Auto Progression", "Route imported")
			context.cfg().toys.route = route
			context.saveConfig()
		end
	end, nil, nil, { Clear = true, Size = 200 })

	Progression.AddButton("Export Route", function()
		setclipboard(context.HttpService:JSONEncode(context.cfg().toys.route or context.remoteData().default))
		context.ui().Notify("Auto Progression", "Exported route to clipboard")
	end, 95)

	Progression.AddButton("Reset Route", function()
		context.cfg().toys.route = false
		context.state().progfields = nil
		context.saveConfig()
	end, 90)

	local dapperShopFolder = toys.AddFolder("Dapper Bear Shop", true)
	context.controls["Auto Beequips"] = dapperShopFolder.AddSwitch("Auto Buy Beequips", nil, "misc", "bqbuy")

	dapperShopFolder.AddModal("Beequips To Buy", {
		"Bandage",
		"Bottle Cap",
		"Sweatband",
		"Paperclip",
		"Thumbtack",
		"Smiley Sticker",
		"Thimble",
		"Camo Bandana",
		"Bang Snap",
		"Pink Eraser",
		"Whistle",
		"Charm Bracelet",
		"Beret",
		"Bead Lizard",
		"Kazoo",
		"Camphor Lip Balm",
		"Candy Ring",
		"Rose Headband",
		"Demon Talisman",
		"Autumn Sunhat",
	}, 120, "BQs To Buy")

	context.controls["Dapper Slots"] =
		dapperShopFolder.AddSlider("Allowed Slots", nil, 1, 5, "misc", "dapperslots", { Left = true })
	context.controls["Auto BQ Delete"] = dapperShopFolder.AddSwitch("Auto Delete Beequips", nil, "misc", "bqdel2")

	dapperShopFolder.AddModal("Configure Delete", {
		"Thimble",
		"Sweatband",
		"Paperclip",
		"Bandage",
		"Thumbtack",
		"Bottle Cap",
		"Camo Bandana",
		"Smiley Sticker",
		"Charm Bracelet",
		"Kazoo",
		"Whistle",
		"Beret",
		"Bang Snap",
		"Bead Lizard",
		"Pink Shades",
		"Lei",
		"Demon Talisman",
		"Camphor Lip Balm",
		"Autumn Sunhat",
		"Rose Headband",
		"Pink Eraser",
		"Candy Ring",
		"Elf Cap",
		"Single Mitten",
		"Warm Scarf",
		"Peppermint Antennas",
		"Beesmas Top",
		"Pinecone",
		"Icicles",
		"Beesmas Tree Hat",
		"Bubble Light",
		"Snow Tiara",
		"Snowglobe",
		"Reindeer Antlers",
		"Toy Horn",
		"Paper Angel",
		"Toy Drum",
		"Lump Of Coal",
		"Poinsettia",
		"Electric Candle",
		"Festive Wreath",
	}, 120, "BQs To Delete")

	dapperShopFolder.AddSwitch("Show Real Potential", function(enabled)
		if not enabled then
			local updateAppearance = require(context.ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance

			if isfunctionhooked(updateAppearance) then
				restorefunction(updateAppearance)
				context.tokenFilter.list[updateAppearance] = nil
			end

			local setBeequipFile = require(context.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile

			if isfunctionhooked(setBeequipFile) then
				restorefunction(setBeequipFile)
				context.tokenFilter.list[setBeequipFile] = nil
			end

			local description = require(context.ReplicatedStorage.ItemPackages.Bundle).Description

			if isfunctionhooked(description) then
				restorefunction(description)
				context.tokenFilter.list[description] = nil
			end

			if context.state().box then
				context.state().box.Text = " Potential: "
				context.state().box = nil
			end
		else
			local ok, result = pcall(function()
				local updateAppearance = require(context.ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance

				if not isfunctionhooked(updateAppearance) then
					local originalUpdateAppearance = nil

					originalUpdateAppearance = hookfunction(
						updateAppearance,
						newcclosure(function(row)
							originalUpdateAppearance(row)

							if not (not row.Gui or not row.Gui.Parent or not row.File) then
								row.Gui.TypeName.Text = row.File:GetTypeDef().DisplayName
									.. " [⭐"
									.. math.round(row.File.Q * 5 * 100) / 100
									.. "]"
							end
						end)
					)

					context.tokenFilter.list[updateAppearance] = true
				end

				local setBeequipFile =
					require(context.ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile

				if not isfunctionhooked(setBeequipFile) then
					local originalSetBeequipFile = nil

					originalSetBeequipFile = hookfunction(setBeequipFile, function(inspector, beequipFile)
						originalSetBeequipFile(inspector, beequipFile)
						local boxQuality = inspector.GeneralInfoGuiBox.BoxQuality
						boxQuality.Text = " Potential: " .. math.round(beequipFile.Q * 5 * 100) / 100
						boxQuality.TextLabel.Text = ""
						context.state().box = boxQuality
					end)

					context.tokenFilter.list[setBeequipFile] = true
				end

				local description = require(context.ReplicatedStorage.ItemPackages.Bundle).Description

				if not isfunctionhooked(description) then
					local originalDescription = nil

					originalDescription = hookfunction(
						description,
						newcclosure(function(bundle)
							local bundleInfo =
								context.secureCall()(context.gameApi().CyclingShopTools.GetBundleInfo, bundle.Type)
							return (
								string.gsub(
									originalDescription(bundle),
									"Potential:[^\n]*",
									"Potential: " .. math.round(bundleInfo.Packs[1].Quality * 5 * 100) / 100
								)
							)
						end)
					)

					context.tokenFilter.list[description] = true
				end
			end)

			if not ok then
				context.ui().Notify("Show Real Potential", "Failed to hook function:\n" .. tostring(result))
			end
		end
	end, "misc", "realpot", { Hook = true })

	local nectarCondenserFolder = toys.AddFolder("Nectar Condenser", true)
	context.controls["Auto Condenser"] =
		nectarCondenserFolder.AddSwitch("Auto Nectar Condenser", nil, "toys", "nectarcondenser")
	nectarCondenserFolder.AddDropdown(
		"Nectars",
		{ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" },
		nil,
		nil,
		"toys",
		"nectars",
		{ Multiple = true }
	)
	local moonAmuletFolder = toys.AddFolder("Auto Moon Amulet", true)

	context.controls["Auto Moon Amulet"] = moonAmuletFolder.AddSwitch("Auto Moon Amulet", function(enabled)
		if not enabled or context.threads:Get("Auto Moon Amulet") then
			if not enabled and context.threads:Get("Auto Moon Amulet") then
				context.threads:Cancel("Auto Moon Amulet")
				context.stopMovement()
				context.controls["Stop Everything"].Set(false)
			end
		else
			for _, otherName in ipairs({ "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
				if not context.threads:Get("Auto " .. otherName) then
					continue
				end
				context.ui().Notify("Warning", "Auto " .. otherName .. " is still running")
				context.controls["Auto Moon Amulet"].Set(false)
				return
			end

			context.threads:Add("Auto Moon Amulet", context.autoMoonAmulet)
			context.controls["Stop Everything"].Set(true)
		end
	end, nil, nil, { Tween = true, Tooltip = "This will stop after finding an amulet\nto replace" })

	moonAmuletFolder.AddAmuletModal("Moon Amulet", "moon", true)
	local starAmuletFolder = toys.AddFolder("Auto Star Amulet", true)

	context.controls["Auto Star Amulet"] = starAmuletFolder.AddSwitch("Auto Star Amulet", function(enabled)
		if not enabled or context.threads:Get("Auto Star Amulet") then
			if not enabled and context.threads:Get("Auto Star Amulet") then
				context.threads:Cancel("Auto Star Amulet")
				context.stopMovement()
				context.controls["Stop Everything"].Set(false)
			end
		else
			for _, otherName in ipairs({ "Moon Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
				if not context.threads:Get("Auto " .. otherName) then
					continue
				end
				context.ui().Notify("Warning", "Auto " .. otherName .. " is still running")
				context.controls["Auto Star Amulet"].Set(false)
				return
			end

			context.threads:Add("Auto Star Amulet", context.autoStarAmulet)
			context.controls["Stop Everything"].Set(true)
		end
	end, nil, nil, { Cannon = true, Tooltip = "This will stop after finding an amulet\nto replace" })

	starAmuletFolder.AddSwitch("Roll Double Passive", nil, "misc", "rolldouble")
	starAmuletFolder.AddAmuletModal("Star Amulet", "star")

	do
		local hive = context.cfg().hive
		local Hive = toys.AddFolder("Hive", true)
		Hive.AddBeeModal("Select Position", "hive", "bee")

		local beeTypes = {
			"Basic",
			"Bomber",
			"Brave",
			"Bumble",
			"Cool",
			"Hasty",
			"Looker",
			"Rad",
			"Rascal",
			"Stubborn",
			"Bubble",
			"Bucko",
			"Commander",
			"Demo",
			"Exhausted",
			"Fire",
			"Frosty",
			"Honey",
			"Rage",
			"Riley",
			"Shocked",
			"Baby",
			"Carpenter",
			"Demon",
			"Diamond",
			"Lion",
			"Music",
			"Ninja",
			"Shy",
			"Buoyant",
			"Fuzzy",
			"Precise",
			"Spicy",
			"Tadpole",
			"Vector",
		}

		context.controls["Auto Royal Jelly"] = Hive.AddSwitch("Auto Royal Jelly", function(enabled)
			if not enabled or context.threads:Get("Auto Royal Jelly") then
				if not enabled and context.threads:Get("Auto Royal Jelly") then
					context.threads:Cancel("Auto Royal Jelly")
					context.stopMovement()
					context.controls["Stop Everything"].Set(false)
				end
			else
				for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Gifted Basic" }) do
					if not context.threads:Get("Auto " .. otherName) then
						continue
					end
					context.ui().Notify("Warning", "Auto " .. otherName .. " is still running")
					context.controls["Auto Royal Jelly"].Set(false)
					return
				end

				context.threads:Add("Auto Royal Jelly", context.autoRoyalJelly)
				context.controls["Stop Everything"].Set(true)
			end
		end, nil, nil, { Bee = true })

		Hive.AddSwitch("Stop On Any Gifted", nil, "hive", "stoprjgifted")
		Hive.AddDropdown("Bee Types", beeTypes, nil, nil, "hive", "rjbeetypes", { Multiple = true })
		Hive.AddDropdown(
			"Stop On Bee Rarity",
			{ "Any Common", "Any Rare", "Any Epic", "Any Legendary", "Any Mythic" },
			nil,
			nil,
			"hive",
			"rjrarity",
			{ Multiple = true }
		)

		context.controls["Auto Gifted Basic"] = Hive.AddSwitch("Auto Gifted Basic Bee", function(enabled)
			if not enabled or context.threads:Get("Auto Gifted Basic") then
				if not enabled and context.threads:Get("Auto Gifted Basic") then
					context.threads:Cancel("Auto Gifted Basic")
					context.stopMovement()
					context.controls["Stop Everything"].Set(false)
				end
			else
				for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly" }) do
					if not context.threads:Get("Auto " .. otherName) then
						continue
					end
					context.ui().Notify("Warning", "Auto " .. otherName .. " is still running")
					context.controls["Auto Gifted Basic"].Set(false)
					return
				end

				context.threads:Add("Auto Gifted Basic", context.autoGiftedBasic)
				context.controls["Stop Everything"].Set(true)
			end
		end, nil, nil, { Bee = true })

		context.controls["Auto Mutations"] = Hive.AddSwitch("Auto Mutations", function(enabled)
			if not enabled or context.threads:Get("Auto Mutations") then
				if not enabled and context.threads:Get("Auto Mutations") then
					context.threads:Cancel("Auto Mutations")
					context.stopMovement()
					context.controls["Stop Everything"].Set(false)
				end
			else
				for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Royal Jelly", "Gifted Basic" }) do
					if not context.threads:Get("Auto " .. otherName) then
						continue
					end
					context.ui().Notify("Warning", "Auto " .. otherName .. " is still running")
					context.controls["Auto Mutations"].Set(false)
					return
				end

				context.threads:Add("Auto Mutations", context.autoMutations)
				context.controls["Stop Everything"].Set(true)
			end
		end, nil, nil, { Bee = true })

		local bitterberrySlider = nil
		local beeTypesDropdown = nil
		Hive.AddSwitch("Feed Neonberry", nil, "hive", "neonberry")

		Hive.AddDropdown("Feed Type", { "Bitterberry", "Royal Jelly" }, nil, function(n)
			if bitterberrySlider and n == "Royal Jelly" then
				beeTypesDropdown.SetVisible(true)
				bitterberrySlider.SetVisible(false)
			elseif bitterberrySlider then
				beeTypesDropdown.SetVisible(false)
				bitterberrySlider.SetVisible(true)
			end
		end, "hive", "feedtype")

		bitterberrySlider = Hive.AddSlider("Bitterberry Feed Amount", nil, 1, 200, "hive", "amount", { Left = true })
		beeTypesDropdown = Hive.AddDropdown("Bee Types", beeTypes, nil, nil, "hive", "beetypes", { Multiple = true })

		if hive.feedtype ~= "Royal Jelly" then
			beeTypesDropdown.SetVisible(false)
		else
			bitterberrySlider.SetVisible(false)
		end

		Hive.AddModal(
			"Configure Mutations",
			{
				"AbilityRate",
				"AttackAdd",
				"AttackMul",
				"ConvRateAdd",
				"ConvRateMul",
				"CriticalChance",
				"Energy",
				"GatherAdd",
				"GatherMul",
				"InstantConversion",
				"Movespeed",
			},
			135,
			"Mutations",
			{
				AbilityRate = { "+% Bee Ability Rate", 0.01, 0.05 },
				AttackAdd = { "+ Attack", 1, 2 },
				AttackMul = { "+% Attack", 0.05, 0.2 },
				ConvRateAdd = { "+ Convert Amount", 20, 80 },
				ConvRateMul = { "+% Convert Amount", 0.1, 0.3 },
				CriticalChance = { "+% Critical Chance", 0.01, 0.03 },
				Energy = { "+% Energy", 0.1, 0.4 },
				GatherAdd = { "+ Gather Amount", 2, 10 },
				GatherMul = { "+% Gather Amount", 0.1, 0.3 },
				InstantConversion = { "+% Instant Conversion", 0.08, 0.2 },
				Movespeed = { "+ Movespeed", 2, 6 },
			}
		)
	end
end
