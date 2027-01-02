return function(context)
	return function(text, entryNames, entryInfo)
		local Modal = context.ScreenGui:FindFirstChild("Modal")

		if Modal then
			Modal:Destroy()
		end

		local clone = context.uiParts.modal:Clone()
		local close = clone.Close
		local box = clone.Box
		local search = box.Search
		search.Title.Text = text
		local textBox = search.TextBox
		clone.Parent = context.ScreenGui

		close.MouseButton1Click:Connect(function()
			clone:Destroy()
		end)

		textBox.Changed:Connect(function()
			for _, child in ipairs(box:GetChildren()) do
				if child.Name == "Frame" then
					if not string.find(string.lower(child.Switch.Title.Text), string.lower(textBox.Text), 1, true) then
						child.Visible = false
					else
						child.Visible = true
					end
				end
			end
		end)

		local bqbuyconf = nil

		if not (text ~= "BQs To Buy" or context.cfg().misc.bqbuyconf) then
			context.cfg().misc.bqbuyconf = {}
		elseif not (text ~= "BQs To Delete" or context.cfg().misc.bqdelconf) then
			context.cfg().misc.bqdelconf = {}
		elseif not (text ~= "Mutations" or context.cfg().hive.mutas3) then
			context.cfg().hive.mutas3 = {}
		elseif not (text ~= "RBC Materials" or context.cfg().rbc.materials) then
			context.cfg().rbc.materials = {}
		elseif text ~= "RBC Upgrades" or context.cfg().rbc.upgrades then
			if not (text ~= "Materials" or context.cfg().toys.materials2) then
				context.cfg().toys.materials2 = {}
			end
		else
			context.cfg().rbc.upgrades = {}
		end

		if text == "BQs To Buy" then
			bqbuyconf = context.cfg().misc.bqbuyconf
		elseif text == "BQs To Delete" then
			bqbuyconf = context.cfg().misc.bqdelconf
		elseif text == "Mutations" then
			bqbuyconf = context.cfg().hive.mutas3
		elseif text == "RBC Materials" then
			bqbuyconf = context.cfg().rbc.materials
		elseif text ~= "RBC Upgrades" then
			if text == "Materials" then
				bqbuyconf = context.cfg().toys.materials2
			end
		else
			bqbuyconf = context.cfg().rbc.upgrades
		end

		local function addEntry(itemName, itemConfig)
			local defaultInterval = itemName == "Cloud Vial" and 3 or 15
			local clone2 = context.uiParts.switch:Clone()
			clone2.Name = "Frame"
			local rowHeight = 45

			if text == "BQs To Delete" then
				rowHeight = 70
			elseif text == "RBC Upgrades" then
				rowHeight = 95
			elseif not (text ~= "RBC Materials" or itemName ~= "Stinger") then
				rowHeight = 120
			elseif text == "RBC Materials" then
				rowHeight = 70
			elseif text ~= "Materials" or itemName ~= "Stinger" then
				if text == "Materials" then
					rowHeight = 150
				end
			else
				rowHeight = 175
			end

			local itemInfo = entryInfo and entryInfo[itemName]
			clone2.Size = UDim2.new(1, 0, 0, rowHeight)
			clone2.Parent = box
			local isEnabled = false
			local switch = clone2.Switch
			switch.Title.Text = itemInfo and itemInfo[1] or itemName

			if not (not itemConfig or not itemConfig[1]) then
				switch.Text = utf8.char(10003)
				isEnabled = true
			end

			switch.MouseButton1Click:Connect(function()
				isEnabled = not isEnabled
				switch.Text = isEnabled and utf8.char(10003) or ""

				if not itemConfig and text == "Mutations" then
					bqbuyconf[itemName] = { isEnabled, itemInfo[2] }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and (text == "BQs To Buy" or text == "BQs To Delete") then
					local entryKey = itemName
					local newEntry = {}
					local enabledValue = isEnabled
					local deleteFlag = text == "BQs To Delete" and 1 or 0

					if text == "BQs To Delete" then
					end

					newEntry[1] = enabledValue
					newEntry[2] = deleteFlag
					newEntry[3] = nil
					bqbuyconf[entryKey] = newEntry
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and not (text ~= "RBC Materials" or itemName ~= "Stinger") then
					bqbuyconf[itemName] = { isEnabled, 15, {}, {}, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "RBC Materials" then
					bqbuyconf[itemName] = { isEnabled, 15, {} }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "RBC Upgrades" then
					bqbuyconf[itemName] = { isEnabled, false, 100, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and not (text ~= "Materials" or itemName ~= "Stinger") then
					bqbuyconf[itemName] = { isEnabled, 15, false, false, false, false, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "Materials" then
					bqbuyconf[itemName] = { isEnabled, defaultInterval, false, false, false, false }
					itemConfig = bqbuyconf[itemName]
				else
					itemConfig[1] = isEnabled
				end

				context.saveConfig()
			end)

			if text == "Mutations" then
				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)
				local sliderMin = itemInfo[2]
				local sliderMax = itemInfo[3]

				local function v79(v80)
					local v81 = math.clamp(v80.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v81, 0, 20) }
						)
						:Play()
					local text2

					if not (itemInfo[2] < 1) then
						text2 = math.floor(sliderMin + v81 / clone3.AbsoluteSize.X * (sliderMax - sliderMin))
					else
						text2 = math.floor((sliderMin + v81 / clone3.AbsoluteSize.X * (sliderMax - sliderMin)) * 100)
							/ 100
					end

					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2 }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v79] = "slider"
				end)

				local initialValue = itemConfig and itemConfig[2] or sliderMin
				value.Text = initialValue

				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(initialValue) or 0, sliderMin, sliderMax) - sliderMin)
								/ (sliderMax - sliderMin)
								* clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
			elseif text == "BQs To Buy" then
				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum Potential To Buy"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v77(v78)
					local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v79, 0, 20) }
						)
						:Play()
					local text2 = math.floor(0 + v79 / clone3.AbsoluteSize.X * 5) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2 }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v77] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 0
				value.Text = text2
				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(text2) or 0, 0, 5) - 0) / 5 * clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
			elseif text == "BQs To Delete" then
				local alwaysDelete = false
				local switch2 = context.uiParts.switch:Clone().Switch
				switch2.Title.Text = "Always Delete"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not itemConfig or not itemConfig[3]) then
					switch2.Text = utf8.char(10003)
					alwaysDelete = true
				end

				switch2.MouseButton1Click:Connect(function()
					alwaysDelete = not alwaysDelete
					switch2.Text = alwaysDelete and utf8.char(10003) or ""

					if not itemConfig then
						bqbuyconf[itemName] = { false, current, alwaysDelete }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[3] = alwaysDelete
					end

					context.saveConfig()
				end)

				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 50)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum Potential To Keep"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v78(v79)
					local v80 = math.clamp(v79.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v80, 0, 20) }
						)
						:Play()
					local text2 = math.floor(1 + v80 / clone3.AbsoluteSize.X * 4) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v78] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 1
				value.Text = text2
				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(text2) or 0, 1, 5) - 1) / 4 * clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
			elseif text == "RBC Materials" then
				if itemName == "Stinger" then
					local autoStarSaw = false
					local switch2 = context.uiParts.switch:Clone().Switch
					switch2.Title.Text = "Auto Star Saw"
					switch2.Position = UDim2.new(0, 0, 0, 25)
					switch2.Parent = clone2

					if not (not itemConfig or not itemConfig[5]) then
						switch2.Text = utf8.char(10003)
						autoStarSaw = true
					end

					switch2.MouseButton1Click:Connect(function()
						autoStarSaw = not autoStarSaw
						switch2.Text = autoStarSaw and utf8.char(10003) or ""

						if not itemConfig then
							bqbuyconf[itemName] = { false, 15, false, false, autoStarSaw }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[5] = autoStarSaw
						end

						context.saveConfig()
					end)
				end

				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, itemName == "Stinger" and 50 or 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Interval ("
					.. (
						(itemName == "Gumdrops" or itemName == "Stinger" or itemName == "Snowflake") and "secs)"
						or "mins)"
					)
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v77(v78)
					local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v79, 0, 20) }
						)
						:Play()
					local text2 = math.floor(1 + v79 / clone3.AbsoluteSize.X * 59) or 0
					value.Text = text2

					if not itemConfig and itemName == "Stinger" then
						bqbuyconf[itemName] = { false, text2, false, false, false }
						itemConfig = bqbuyconf[itemName]
					elseif not itemConfig then
						bqbuyconf[itemName] = { false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v77] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 15
				value.Text = text2
				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(text2) or 0, 1, 60) - 1) / 59 * clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
				local roundsDropdown = nil

				if itemName == "Stinger" then
					local clone4 = context.uiParts.dropdown:Clone()
					clone4.Position = UDim2.new(0, 0, 0, 75)
					clone4.Parent = clone2
					local textButton = clone4.TextButton
					textButton.Text = "   Mobs To Use For"
					local box2 = clone4.Box
					local objects = box2.Objects
					local indicator2 = textButton.Indicator
					local savedMobs = itemConfig and itemConfig[4] or nil
					local isOpen = false
					local selected = {}

					local function addOption(optionName, isSelected)
						local TextButton3 = Instance.new("TextButton")
						TextButton3.Name = "DropdownButton"
						TextButton3.AutoButtonColor = false
						TextButton3.BackgroundTransparency = 1
						TextButton3.BackgroundColor3 = context.uicolor
						TextButton3.BorderSizePixel = 0
						TextButton3.Font = Enum.Font.GothamBold
						TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName
							or "   " .. optionName
						TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
						TextButton3.TextSize = 14
						TextButton3.TextXAlignment = Enum.TextXAlignment.Left
						TextButton3.Size = UDim2.new(1, 0, 0, 20)
						TextButton3.Parent = objects
						TextButton3.ZIndex = 2
						local UICorner7 = Instance.new("UICorner")
						UICorner7.Name = "UICorner"
						UICorner7.CornerRadius = UDim.new(0, 4)
						UICorner7.Parent = TextButton3

						TextButton3.MouseEnter:Connect(function()
							TextButton3.BackgroundTransparency = 0
						end)

						TextButton3.MouseLeave:Connect(function()
							TextButton3.BackgroundTransparency = 1
						end)

						TextButton3.MouseButton1Click:Connect(function()
							selected[optionName] = not selected[optionName] or nil
							TextButton3.Text = "   "
								.. (selected[optionName] and utf8.char(10003) .. " " or "")
								.. optionName

							if not itemConfig then
								bqbuyconf[itemName] =
									{ false, 15, false, { [optionName] = not selected[optionName] or nil }, false }
								itemConfig = bqbuyconf[itemName]
								savedMobs = itemConfig[4]
							elseif not savedMobs then
								itemConfig[4] = { [optionName] = not selected[optionName] or nil }
								savedMobs = itemConfig[4]
							else
								savedMobs[optionName] = not selected[optionName] or nil
							end

							context.saveConfig()
						end)
					end

					textButton.MouseButton1Click:Connect(function()
						if #objects:GetChildren() - 2 > 0 then
							isOpen = not isOpen
							local contentHeight = 0

							if not isOpen then
								objects.CanvasSize = UDim2.new()
							else
								contentHeight = (#objects:GetChildren() - 2) * 20 + 5

								if contentHeight > 160 then
									objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
									contentHeight = 160
								end
							end

							context.TweenService
								:Create(
									clone4,
									TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
									{ Size = UDim2.new(0, 200, 0, contentHeight + 20) }
								)
								:Play()
							context.TweenService
								:Create(
									roundsDropdown,
									TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
									{ Position = UDim2.new(0, 0, 0, isOpen and 100 + contentHeight or 100) }
								)
								:Play()
							context.TweenService
								:Create(
									indicator2,
									TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
									{ Rotation = isOpen and 90 or -90 }
								)
								:Play()
							box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
							context.TweenService
								:Create(
									clone2,
									TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
									{ Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }
								)
								:Play()
						end
					end)

					for _, optionLabel in ipairs({
						"Field Cogmowers",
						"Quest Cogmowers",
						"Golden Cogmowers",
						"Field Mechsquitoes",
						"Quest Mechsquitoes",
						"Field Mega Mechsquitoes",
						"Quest Mega Mechsquitoes",
						"Cogturrets",
					}) do
						local wasSelected = savedMobs and savedMobs[optionLabel]
						selected[optionLabel] = not wasSelected
						addOption(optionLabel, not wasSelected)
					end
				end

				local clone4 = context.uiParts.dropdown:Clone()
				clone4.Position = UDim2.new(0, 0, 0, itemName == "Stinger" and 100 or 50)
				clone4.Parent = clone2
				roundsDropdown = clone4
				local textButton = clone4.TextButton
				textButton.Text = "   Rounds To Use At"
				local box2 = clone4.Box
				local objects = box2.Objects
				local indicator2 = textButton.Indicator
				local savedRounds = itemConfig and itemConfig[3] or nil
				local isOpen = false
				local selected = {}

				local function addOption(optionName, isSelected)
					local TextButton3 = Instance.new("TextButton")
					TextButton3.Name = "DropdownButton"
					TextButton3.AutoButtonColor = false
					TextButton3.BackgroundTransparency = 1
					TextButton3.BackgroundColor3 = context.uicolor
					TextButton3.BorderSizePixel = 0
					TextButton3.Font = Enum.Font.GothamBold
					TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName
						or "   " .. optionName
					TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
					TextButton3.TextSize = 14
					TextButton3.TextXAlignment = Enum.TextXAlignment.Left
					TextButton3.Size = UDim2.new(1, 0, 0, 20)
					TextButton3.Parent = objects
					TextButton3.ZIndex = 2
					local UICorner7 = Instance.new("UICorner")
					UICorner7.Name = "UICorner"
					UICorner7.CornerRadius = UDim.new(0, 4)
					UICorner7.Parent = TextButton3

					TextButton3.MouseEnter:Connect(function()
						TextButton3.BackgroundTransparency = 0
					end)

					TextButton3.MouseLeave:Connect(function()
						TextButton3.BackgroundTransparency = 1
					end)

					TextButton3.MouseButton1Click:Connect(function()
						selected[optionName] = not selected[optionName] or nil
						TextButton3.Text = "   "
							.. (selected[optionName] and utf8.char(10003) .. " " or "")
							.. optionName

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] =
								{ false, 15, { [optionName] = not selected[optionName] or nil }, false, false }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[3]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, { [optionName] = not selected[optionName] or nil } }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[3]
						elseif not savedRounds then
							itemConfig[3] = { [optionName] = not selected[optionName] or nil }
							savedRounds = itemConfig[3]
						else
							savedRounds[optionName] = not selected[optionName] or nil
						end

						context.saveConfig()
					end)
				end

				textButton.MouseButton1Click:Connect(function()
					if #objects:GetChildren() - 2 > 0 then
						isOpen = not isOpen
						local contentHeight = 0

						if not isOpen then
							objects.CanvasSize = UDim2.new()
						else
							contentHeight = (#objects:GetChildren() - 2) * 20 + 5

							if contentHeight > 160 then
								objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
								contentHeight = 160
							end
						end

						context.TweenService
							:Create(
								clone4,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Size = UDim2.new(0, 200, 0, contentHeight + 20) }
							)
							:Play()
						context.TweenService
							:Create(
								indicator2,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Rotation = isOpen and 90 or -90 }
							)
							:Play()
						box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
						context.TweenService
							:Create(
								clone2,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }
							)
							:Play()
					end
				end)

				for i = 1, 25 do
					local optionLabel = "Round " .. i
					local wasSelected = savedRounds and savedRounds[optionLabel]
					selected[optionLabel] = not wasSelected
					addOption(optionLabel, not wasSelected)
				end
			elseif text ~= "RBC Upgrades" then
				if text == "Materials" then
					local clone3 = context.uiParts.slider:Clone()
					clone3.Position = UDim2.new(0, 0, 0, 25)
					clone3.Size = UDim2.new(1, 0, 0, 20)
					clone3.Parent = clone2
					local button = clone3.Button
					local indicator = clone3.Indicator
					local value = clone3.Value
					local title2 = clone3.Title
					title2.Text = "   Interval ("
						.. (
							(itemName == "Gumdrops" or itemName == "Stinger" or itemName == "Snowflake") and "secs)"
							or "mins)"
						)
					title2.TextXAlignment = Enum.TextXAlignment.Left
					title2.Position = UDim2.new(0, 0, 0.5, -10)

					local function v77(v78)
						local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
						context.TweenService
							:Create(
								indicator,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Size = UDim2.new(0, v79, 0, 20) }
							)
							:Play()
						local text2 = math.floor(1 + v79 / clone3.AbsoluteSize.X * 59) or 0
						value.Text = text2

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, text2, false, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, text2, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[2] = text2
						end

						context.saveConfig()
					end

					button.MouseButton1Down:Connect(function(n)
						if not context.getDragState() then
							context.setDragState({})
						end

						context.getDragState()[v77] = "slider"
					end)

					local text2 = itemConfig and itemConfig[2] or defaultInterval
					value.Text = text2
					local v78 = context.TweenService
					local create = context.TweenService.Create
					local v79 = indicator
					local tweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
					local v80 = {}
					local uDim2New = UDim2.new
					local v81 = 0
					v80.Size =
						uDim2New(v81, (math.clamp(tonumber(text2) or 0, 1, 60) - 1) / 59 * clone3.AbsoluteSize.X, 0, 20)
					create(v78, v79, tweenInfo, v80):Play()
					local useAfterInterval = false
					local switch2 = context.uiParts.switch:Clone().Switch
					switch2.Title.Text = "Use After Interval"
					switch2.Position = UDim2.new(0, 0, 0, 50)
					switch2.Parent = clone2

					if not (not itemConfig or not itemConfig[3]) then
						switch2.Text = utf8.char(10003)
						useAfterInterval = true
					end

					switch2.MouseButton1Click:Connect(function()
						useAfterInterval = not useAfterInterval
						switch2.Text = useAfterInterval and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, useAfterInterval, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, defaultInterval, useAfterInterval, false, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[3] = useAfterInterval
						end

						context.saveConfig()
					end)

					if itemName == "Stinger" then
						local useUntilStarSaw = false
						local switch3 = context.uiParts.switch:Clone().Switch
						switch3.Title.Text = "Use Until Star Saw"
						switch3.Position = UDim2.new(0, 0, 0, 75)
						switch3.Parent = clone2

						if not (not itemConfig or not itemConfig[7]) then
							switch3.Text = utf8.char(10003)
							useUntilStarSaw = true
						end

						switch3.MouseButton1Click:Connect(function()
							useUntilStarSaw = not useUntilStarSaw
							switch3.Text = useUntilStarSaw and utf8.char(10003) or ""

							if not itemConfig then
								bqbuyconf[itemName] = { false, 15, false, false, false, false, useUntilStarSaw }
								itemConfig = bqbuyconf[itemName]
							else
								itemConfig[7] = useUntilStarSaw
							end

							context.saveConfig()
						end)

						local ImageButton2 = Instance.new("ImageButton")
						ImageButton2.Name = "Indicator"
						ImageButton2.AutoButtonColor = false
						ImageButton2.BackgroundTransparency = 1
						ImageButton2.Image = "rbxassetid://10723415903"
						ImageButton2.ImageTransparency = 0.5
						ImageButton2.Position = UDim2.new(1, -20, 0, 75)
						ImageButton2.Size = UDim2.new(0, 15, 0, 15)
						ImageButton2.Parent = clone2

						ImageButton2.MouseButton1Click:Connect(function()
							context.ui().Notify("Auto Star Saw", "This is only when 2nd SSA ability is active")
						end)
					end

					local usePopStar = false
					local switch3 = context.uiParts.switch:Clone().Switch
					switch3.Title.Text = "Use When Pop Star"
					local uDim2New2 = UDim2.new
					local v84 = 0
					switch3.Position = uDim2New2(v84, 0, 0, itemName == "Stinger" and 100 or 75)
					switch3.Parent = clone2

					if not (not itemConfig or not itemConfig[4]) then
						switch3.Text = utf8.char(10003)
						usePopStar = true
					end

					switch3.MouseButton1Click:Connect(function()
						usePopStar = not usePopStar
						switch3.Text = usePopStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, usePopStar, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, defaultInterval, false, usePopStar, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[4] = usePopStar
						end

						context.saveConfig()
					end)

					local useScorchingStar = false
					local switch4 = context.uiParts.switch:Clone().Switch
					switch4.Title.Text = "Use When Scorching Star"
					switch4.Position = UDim2.new(v84, 0, 0, itemName == "Stinger" and 125 or 100)
					switch4.Parent = clone2

					if not (not itemConfig or not itemConfig[5]) then
						switch4.Text = utf8.char(10003)
						useScorchingStar = true
					end

					switch4.MouseButton1Click:Connect(function()
						useScorchingStar = not useScorchingStar
						switch4.Text = useScorchingStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, false, useScorchingStar, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, defaultInterval, false, false, useScorchingStar, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[5] = useScorchingStar
						end

						context.saveConfig()
					end)

					local useGummyStar = false
					local switch5 = context.uiParts.switch:Clone().Switch
					switch5.Title.Text = "Use When Gummy Star"
					switch5.Position = UDim2.new(v84, 0, 0, itemName == "Stinger" and 150 or 125)
					switch5.Parent = clone2

					if not (not itemConfig or not itemConfig[6]) then
						switch5.Text = utf8.char(10003)
						useGummyStar = true
					end

					switch5.MouseButton1Click:Connect(function()
						useGummyStar = not useGummyStar
						switch5.Text = useGummyStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, false, false, useGummyStar, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, defaultInterval, false, false, false, useGummyStar }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[6] = useGummyStar
						end

						context.saveConfig()
					end)
				end
			else
				local lockUpgrade = false
				local switch2 = context.uiParts.switch:Clone().Switch
				switch2.Title.Text = "Lock Upgrade"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not itemConfig or not itemConfig[2]) then
					switch2.Text = utf8.char(10003)
					lockUpgrade = true
				end

				switch2.MouseButton1Click:Connect(function()
					lockUpgrade = not lockUpgrade
					switch2.Text = lockUpgrade and utf8.char(10003) or ""

					if not itemConfig then
						bqbuyconf[itemName] = { false, lockUpgrade, 100, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = lockUpgrade
					end

					context.saveConfig()
				end)

				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 50)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Maximum Level"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v78(v79)
					local v80 = math.clamp(v79.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v80, 0, 20) }
						)
						:Play()
					local text2 = math.floor(1 + v80 / clone3.AbsoluteSize.X * 99) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[3] = text2
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v78] = "slider"
				end)

				local text2 = itemConfig and itemConfig[3] or 100
				value.Text = text2
				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(text2) or 0, 1, 100) - 1) / 99 * clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
				local clone4 = context.uiParts.dropdown:Clone()
				clone4.Position = UDim2.new(0, 0, 0, 75)
				clone4.Parent = clone2
				local textButton = clone4.TextButton
				textButton.Text = "   Rounds To Buy At"
				local box2 = clone4.Box
				local objects = box2.Objects
				local indicator2 = textButton.Indicator
				local savedRounds = itemConfig and itemConfig[4] or nil
				local isOpen = false
				local selected = {}

				local function addOption(optionName, isSelected)
					local TextButton3 = Instance.new("TextButton")
					TextButton3.Name = "DropdownButton"
					TextButton3.AutoButtonColor = false
					TextButton3.BackgroundTransparency = 1
					TextButton3.BackgroundColor3 = context.uicolor
					TextButton3.BorderSizePixel = 0
					TextButton3.Font = Enum.Font.GothamBold
					TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName
						or "   " .. optionName
					TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
					TextButton3.TextSize = 14
					TextButton3.TextXAlignment = Enum.TextXAlignment.Left
					TextButton3.Size = UDim2.new(1, 0, 0, 20)
					TextButton3.Parent = objects
					TextButton3.ZIndex = 2
					local UICorner7 = Instance.new("UICorner")
					UICorner7.Name = "UICorner"
					UICorner7.CornerRadius = UDim.new(0, 4)
					UICorner7.Parent = TextButton3

					TextButton3.MouseEnter:Connect(function()
						TextButton3.BackgroundTransparency = 0
					end)

					TextButton3.MouseLeave:Connect(function()
						TextButton3.BackgroundTransparency = 1
					end)

					TextButton3.MouseButton1Click:Connect(function()
						selected[optionName] = not selected[optionName] or nil
						TextButton3.Text = "   "
							.. (selected[optionName] and utf8.char(10003) .. " " or "")
							.. optionName

						if not itemConfig then
							bqbuyconf[itemName] =
								{ false, false, 100, { [optionName] = not selected[optionName] or nil } }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[4]
						elseif not savedRounds then
							itemConfig[4] = { [optionName] = not selected[optionName] or nil }
							savedRounds = itemConfig[4]
						else
							savedRounds[optionName] = not selected[optionName] or nil
						end

						context.saveConfig()
					end)
				end

				textButton.MouseButton1Click:Connect(function()
					if #objects:GetChildren() - 2 > 0 then
						isOpen = not isOpen
						local contentHeight = 0

						if not isOpen then
							objects.CanvasSize = UDim2.new()
						else
							contentHeight = (#objects:GetChildren() - 2) * 20 + 5

							if contentHeight > 160 then
								objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
								contentHeight = 160
							end
						end

						context.TweenService
							:Create(
								clone4,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Size = UDim2.new(0, 200, 0, contentHeight + 20) }
							)
							:Play()
						context.TweenService
							:Create(
								indicator2,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Rotation = isOpen and 90 or -90 }
							)
							:Play()
						box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
						context.TweenService
							:Create(
								clone2,
								TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
								{ Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }
							)
							:Play()
					end
				end)

				for i = 1, 25 do
					local optionLabel = "Round " .. i
					local wasSelected = savedRounds and savedRounds[optionLabel]
					selected[optionLabel] = not wasSelected
					addOption(optionLabel, not wasSelected)
				end
			end
		end

		for _, entryName in ipairs(entryNames) do
			addEntry(entryName, bqbuyconf[entryName])
			task.wait(0.01)
		end

		local clone2 = context.uiParts.ha:Clone()
		clone2.Size = UDim2.new(1, 0, 0, 15)
		clone2.Parent = box
	end
end
