return function(context)
	do
		local planters = context.controls.planters
		local Planters = planters.AddFolder("Planters")
		local planterTimersFolder = planters.AddFolder("Planter Timers", true)
		local planterFolders = {}
		local cycleFolders = {}
		local Nectar = nil
		context.controls["Auto Planters"] = Planters.AddSwitch("Auto Planters", nil, "planters", "enabled")

		Planters.AddDropdown("Method", { "Manual", "Nectar", "Cycles" }, nil, function(n)
			if Nectar then
				if n == "Manual" then
					for G, G in ipairs(cycleFolders) do
						G.SetVisible(false)
					end

					for G, G in ipairs(planterFolders) do
						G.SetVisible(true)
					end

					Nectar.SetVisible(false)
				elseif n == "Nectar" then
					for G, G in ipairs(cycleFolders) do
						G.SetVisible(false)
					end

					for G, G in ipairs(planterFolders) do
						G.SetVisible(false)
					end

					Nectar.SetVisible(true)
				elseif n == "Cycles" then
					for n, n in ipairs(cycleFolders) do
						n.SetVisible(true)
					end

					for n, n in ipairs(planterFolders) do
						n.SetVisible(false)
					end

					Nectar.SetVisible(false)
				end
			end
		end, "planters", "method", { Width = 250 })

		Planters.Toggle(true)
		local planter1Label = planterTimersFolder.AddLabel("Planter 1: 0?")
		local planter2Label = planterTimersFolder.AddLabel("Planter 2: 0?")
		local planter3Label = planterTimersFolder.AddLabel("Planter 3: 0?")
		planterTimersFolder.Toggle(true, true)

		context.threads:Add("PlanterStats", function()
			while task.wait(3) do
				for i = 1, 3 do
					local text = context.planterTimeLeft(context.tracked().planters[i], true)
						or "Planter " .. i .. ": 0?"

					if i == 1 then
						planter1Label.Text = text
					elseif i ~= 2 then
						if i == 3 then
							planter3Label.Text = text
						end
					else
						planter2Label.Text = text
					end
				end
			end
		end)

		local planterNames = {
			"Paper Planter",
			"Ticket Planter",
			"Sticker Planter",
			"Festive Planter",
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
		}

		for i = 1, 3 do
			local planterFolder = context.controls.planters.AddFolder("Planter " .. i)
			local planterConfig = context.cfg().planters.manual["planter" .. i]
			planterFolders[i] = planterFolder

			if context.cfg().planters.method ~= "Manual" then
				planterFolder.SetVisible(false)
			end

			context.controls["Auto Harvest" .. i] =
				planterFolder.AddSwitch("Auto Harvest", nil, planterConfig, "harvest")
			context.controls["Auto Plant" .. i] = planterFolder.AddSwitch("Auto Plant", nil, planterConfig, "plant")

			if i == 1 then
				planterFolder.AddSwitch("Farm In Field", nil, context.cfg().planters.manual, "farmfield")
			end

			planterFolder.AddSwitch("Don't Harvest Smoking", nil, planterConfig, "ignoresmoking")
			planterFolder.AddDropdown(
				"Planter",
				planterNames,
				nil,
				nil,
				planterConfig,
				"planter",
				{ Planter = true, Width = 250 }
			)
			planterFolder.AddDropdown(
				"Field 1",
				context.availableFields,
				true,
				nil,
				planterConfig,
				"field1",
				{ Field = true, Width = 250 }
			)

			for i2 = 2, 4 do
				planterFolder.AddDropdown(
					"Field " .. i2,
					context.availableFields,
					true,
					nil,
					planterConfig,
					"field" .. i2,
					{ Field = true, Start = "None", Width = 250 }
				)
			end

			planterFolder.AddSwitch("Harvest At Percentage", nil, planterConfig, "harvestatpercentage")
			planterFolder.AddSlider("Harvest At", nil, 1, 100, planterConfig, "harvestat", { Left = true })
			planterFolder.AddSwitch("Harvest After Time", nil, planterConfig, "harvestaftertime")
			planterFolder.AddSlider(
				"Time To Harvest (hours)",
				nil,
				1,
				16,
				planterConfig,
				"timetoharvest",
				{ Left = true }
			)
		end

		Nectar = planters.AddFolder("Nectar")
		local nectar = context.cfg().planters.nectar
		local nectarControls = {}
		local applyingPreset = nil
		local presetReady = nil

		if context.cfg().planters.method ~= "Nectar" then
			Nectar.SetVisible(false)
		end

		Nectar.AddSwitch("Farm In Field", nil, nectar, "farmfield")
		Nectar.AddSwitch("Don't Harvest Smoking", nil, nectar, "ignoresmoking")
		Nectar.AddSwitch("Ignore Field Degradation", nil, nectar, "ignorefielddeg")

		local Preset = Nectar.AddDropdown("Preset", { "Blue", "Red", "White", "Custom" }, nil, function(presetName)
			if presetReady then
				applyingPreset = true

				if presetName == "Blue" then
					for i, nectarType in ipairs({
						"Comforting",
						"Motivating",
						"Satisfying",
						"Refreshing",
						"Invigorating",
					}) do
						nectarControls[nectarType].Set(true)
						nectarControls[nectarType .. "p"].Set(i)
						nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
					end
				elseif presetName ~= "Red" then
					if presetName == "White" then
						for i, nectarType in ipairs({
							"Satisfying",
							"Motivating",
							"Refreshing",
							"Comforting",
							"Invigorating",
						}) do
							nectarControls[nectarType].Set(true)
							nectarControls[nectarType .. "p"].Set(i)
							nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
						end
					end
				else
					for i, nectarType in ipairs({
						"Invigorating",
						"Refreshing",
						"Motivating",
						"Satisfying",
						"Comforting",
					}) do
						nectarControls[nectarType].Set(true)
						nectarControls[nectarType .. "p"].Set(i)
						nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
					end
				end

				applyingPreset = nil
			end
		end, nectar, "preset", { Width = 250 })

		context.controls["Allowed Planters"] = Nectar.AddDropdown(
			"Allowed Planters",
			planterNames,
			nil,
			nil,
			nectar,
			"allowedplanters",
			{ Planter = true, Multiple = true, Width = 250 }
		)
		Nectar.AddDropdown(
			"Allowed Fields",
			context.availableFields,
			true,
			nil,
			nectar,
			"blacklistedfields",
			{ Field = true, Multiple = true, Blacklist = true, Width = 250 }
		)
		Nectar.AddSwitch("Harvest At Percentage", nil, nectar, "harvestatpercentage")
		Nectar.AddSlider("Harvest At", nil, 1, 100, nectar, "harvestat", { Left = true })
		Nectar.AddSwitch("Harvest After Time", nil, nectar, "harvestaftertime")
		Nectar.AddSlider("Time To Harvest (hours)", nil, 1, 6, nectar, "timetoharvest", { Left = true })

		for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
			if type(nectar[string.lower(nectarName)]) ~= "boolean" then
				nectar[string.lower(nectarName)] = false
			end

			nectarControls[nectarName] = Nectar.AddSwitch("Farm " .. nectarName .. " Nectar", function()
				if not (not presetReady or applyingPreset) then
					Preset.Set("Custom")
				end
			end, nectar, string.lower(nectarName))

			nectarControls[nectarName .. "p"] = Nectar.AddSlider("Priority", function()
				if not (not presetReady or applyingPreset) then
					Preset.Set("Custom")
				end
			end, 1, 5, nectar, string.lower(nectarName) .. "p", { Left = true })

			nectarControls[nectarName .. "min"] = Nectar.AddSlider("Minimum (hours)", function()
				if not (not presetReady or applyingPreset) then
					Preset.Set("Custom")
				end
			end, 1, 24, nectar, string.lower(nectarName) .. "min2", { Left = true })
		end

		presetReady = true
		Nectar.AddLabel("Priority 1 is more important")
		Nectar.Toggle(true, true)
		local planterOptions = {}
		table.insert(planterOptions, "None")

		for _, planterName in ipairs(planterNames) do
			table.insert(planterOptions, planterName)
		end

		for i = 1, 5 do
			local cycleFolder = planters.AddFolder("Cycle " .. i)
			local cycleConfig = context.cfg().planters.cycles["cycle" .. i]
			cycleFolders[i] = cycleFolder

			if context.cfg().planters.method ~= "Cycles" then
				cycleFolder.SetVisible(false)
			end

			cycleFolder.AddSwitch("Harvest At Percentage", nil, cycleConfig, "harvestatpercentage")
			cycleFolder.AddSlider("Harvest At", nil, 1, 100, cycleConfig, "harvestat", { Left = true })
			cycleFolder.AddSwitch("Harvest After Time", nil, cycleConfig, "harvestaftertime")
			cycleFolder.AddSlider("Time To Harvest (hours)", nil, 1, 6, cycleConfig, "timetoharvest", { Left = true })
			cycleFolder.AddSwitch("Don't Harvest Smoking", nil, cycleConfig, "ignoresmoking")

			for i2 = 1, 3 do
				local slotConfig = cycleConfig["planter" .. i2]
				cycleFolder.AddHorizontalAlignment(5)
				cycleFolder.AddLabel("Planter " .. i2)
				cycleFolder.AddDropdown(
					"Planter",
					planterOptions,
					nil,
					nil,
					slotConfig,
					"planter",
					{ Planter = true, Width = 250 }
				)
				cycleFolder.AddDropdown(
					"Field",
					context.availableFields,
					true,
					nil,
					slotConfig,
					"field",
					{ Field = true, Width = 250 }
				)
			end
		end

		local monthlyFolder = planters.AddFolder("Monthly Rewards", true)
		local rewards = context.cfg().planters.rewards
		monthlyFolder.AddLabel("Warning: Deleting atlasplanters.json will reset all timers.")
		context.controls["Auto Monthly Rewards"] =
			monthlyFolder.AddSwitch("Auto Monthly Rewards", nil, rewards, "enabled")
		monthlyFolder.AddSwitch(
			"Farm Super Smoothie",
			nil,
			rewards,
			"smoothie",
			{ Tooltip = "This will plant POP in Bamboo Field" }
		)
		monthlyFolder.AddSwitch("Farm Swirled Wax", nil, rewards, "swirledwax")

		context.controls["Swirled Wax Planters"] = monthlyFolder.AddDropdown("Swirled Wax Planters", {
			"Plastic Planter",
			"Candy Planter",
			"Red Clay Planter",
			"Blue Clay Planter",
			"Tacky Planter",
			"Pesticide Planter",
			"Heat-Treated Planter",
			"Hydroponic Planter",
			"Petal Planter",
		}, nil, nil, rewards, "swirledwaxp", { Planter = true, Multiple = true })

		monthlyFolder.AddSwitch("Farm Caustic Wax", nil, rewards, "causticwax")

		context.controls["Caustic Wax Planters"] = monthlyFolder.AddDropdown("Caustic Wax Planters", {
			"Plastic Planter",
			"Candy Planter",
			"Red Clay Planter",
			"Blue Clay Planter",
			"Tacky Planter",
			"Heat-Treated Planter",
			"Hydroponic Planter",
			"Petal Planter",
		}, nil, nil, rewards, "causticwaxp", { Planter = true, Multiple = true })

		monthlyFolder.AddButton("Print Timers", function()
			local printedAny = nil

			if context.planterInfo.timers.swirled then
				for k, plantedTime in pairs(context.planterInfo.timers.swirled) do
					local remaining = context.planterInfo.swirled[k].cooldown - (os.time() - plantedTime)
					local remainingText

					if remaining >= 86400 then
						remainingText = string.format(
							"%02i:%02i:%02i:%02i",
							math.floor(remaining / 86400),
							math.floor(remaining % 86400 / 3600),
							math.floor(remaining % 3600 / 60),
							math.floor(remaining % 60)
						)
					elseif remaining >= 3600 then
						remainingText = string.format(
							"%02i:%02i:%02i",
							math.floor(remaining / 3600),
							math.floor(remaining % 3600 / 60),
							math.floor(remaining % 60)
						)
					elseif remaining > 60 then
						remainingText =
							string.format("%02i:%02i", math.floor(remaining / 60), math.floor(remaining % 60))
					else
						remainingText = math.floor(remaining) .. "s"
					end

					context.logger().log(k, context.planterInfo.swirled[k].field, "(Swirled):", remainingText)
					printedAny = true
				end
			end

			if context.planterInfo.timers.caustic then
				for k, plantedTime in pairs(context.planterInfo.timers.caustic) do
					local remaining = context.planterInfo.caustic[k].cooldown - (os.time() - plantedTime)
					local remainingText

					if remaining >= 86400 then
						remainingText = string.format(
							"%02i:%02i:%02i:%02i",
							math.floor(remaining / 86400),
							math.floor(remaining % 86400 / 3600),
							math.floor(remaining % 3600 / 60),
							math.floor(remaining % 60)
						)
					elseif remaining >= 3600 then
						remainingText = string.format(
							"%02i:%02i:%02i",
							math.floor(remaining / 3600),
							math.floor(remaining % 3600 / 60),
							math.floor(remaining % 60)
						)
					elseif remaining > 60 then
						remainingText =
							string.format("%02i:%02i", math.floor(remaining / 60), math.floor(remaining % 60))
					else
						remainingText = math.floor(remaining) .. "s"
					end

					context.logger().log(k, context.planterInfo.caustic[k].field, "(Caustic):", remainingText)
					printedAny = true
				end
			end

			if not printedAny then
				context.logger().log("No planter timers found.")
			end
		end, 96)

		monthlyFolder.Toggle(true, true)
	end
end
