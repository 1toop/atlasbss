return function(context)
	return function(text, amuletKey, v70)
		local Modal = context.ScreenGui:FindFirstChild("Modal")

		if Modal then
			Modal:Destroy()
		end

		local clone = context.uiParts.modal:Clone()
		clone.Parent = context.ScreenGui
		local box = clone.Box
		local close = clone.Close
		local search = box.Search
		search.Title.Text = text
		search.TextBox:Destroy()

		close.MouseButton1Click:Connect(function()
			clone:Destroy()
		end)

		local tierList = { "Bronze", "Silver", "Gold", "Diamond" }

		if not context.cfg().amulet[amuletKey .. "4"] then
			context.cfg().amulet[amuletKey .. "4"] = {}
		end

		if not context.cfg().amulet[amuletKey .. "3"] then
			context.cfg().amulet[amuletKey .. "3"] = "Bronze"
		end

		local tierEntries = context.cfg().amulet[amuletKey .. "4"]
		local selectedTier = context.cfg().amulet[amuletKey .. "3"]

		if not context.state().amulets then
			context.state().amulets = context.HttpService:JSONDecode(game:HttpGet(context.getUrl("amulets.json")))
		end

		if text ~= "Stick Bug Amulet" then
			table.insert(tierList, "Supreme")
		end

		local amuletData = context.state().amulets[v70 and text or selectedTier .. " " .. text]
		local statRows = {}

		local function getStatSuffix(statText, v78)
			if string.find(statText, "+Passive:") then
				return "+Passive:"
			end

			if string.find(statText, "-%d*%%") then
				return "-%"
			end

			if string.find(statText, "%%") then
				return "+%"
			end
			return v78 == "Mul" and "x" or "+"
		end

		local function addStatRow(parent, v78, statConfig, text2, minValue, maxValue, stepSize, hasRequired, v84)
			local statEntry = statConfig[text2]
			local isPassive = string.find(text2, "Passive") ~= nil
			local clone2 = context.uiParts.switch:Clone()
			clone2.Name = "Frame"
			local uDim2New = UDim2.new
			local v87 = 1
			local v88 = 0
			local v89 = 0
			clone2.Size =
				uDim2New(v87, v88, v89, (isPassive and 20 or 45) + (hasRequired and 25 or 0) + (v84 and 25 or 0))
			clone2.Position = UDim2.new(0, 0, 0, v78)
			clone2.Parent = parent
			local isEnabled = false
			local switch = clone2.Switch
			switch.Title.Text = text2

			if not (not statEntry or not statEntry[1]) then
				switch.Text = utf8.char(10003)
				isEnabled = true
			end

			switch.MouseButton1Click:Connect(function()
				isEnabled = not isEnabled
				switch.Text = isEnabled and utf8.char(10003) or ""

				if not statEntry then
					local v91 = text2
					local newEntry = {}
					local v93 = isEnabled
					local v94 = false
					local v95 = not isPassive and minValue or nil
					newEntry[1] = v93
					newEntry[2] = v94
					newEntry[3] = v95
					statConfig[v91] = newEntry
					statEntry = statConfig[text2]
				else
					statEntry[1] = isEnabled
				end

				context.saveConfig()
			end)

			if hasRequired then
				local isRequired = false
				local switch2 = context.uiParts.switch:Clone().Switch
				switch2.Title.Text = "Required"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not statEntry or not statEntry[2]) then
					switch2.Text = utf8.char(10003)
					isRequired = true
				end

				switch2.MouseButton1Click:Connect(function()
					isRequired = not isRequired
					switch2.Text = isRequired and utf8.char(10003) or ""

					if not statEntry then
						statConfig[text2] = { false, isRequired, not isPassive and minValue or nil }
						statEntry = statConfig[text2]
					else
						statEntry[2] = isRequired
					end

					context.saveConfig()
				end)
			end

			if not isPassive then
				local clone3 = context.uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, v89, 0, (hasRequired or v84) and 50 or 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v91(v92)
					local v93 = math.clamp(v92.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					context.TweenService
						:Create(
							indicator,
							TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = UDim2.new(0, v93, 0, 20) }
						)
						:Play()
					local text3 = math.floor(
						math.floor((minValue + v93 / clone3.AbsoluteSize.X * (maxValue - minValue)) / stepSize)
							* stepSize
							* 100
					) / 100
					value.Text = text3

					if not statEntry then
						statConfig[text2] = { false, false, text3 }
						statEntry = statConfig[text2]
					else
						statEntry[3] = text3
					end

					context.saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not context.getDragState() then
						context.setDragState({})
					end

					context.getDragState()[v91] = "slider"
				end)

				local sliderValue = statEntry and statEntry[3] or minValue
				value.Text = sliderValue
				context.TweenService
					:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
						Size = UDim2.new(
							0,
							(math.clamp(tonumber(sliderValue) or 0, minValue, maxValue) - minValue)
								/ (maxValue - minValue)
								* clone3.AbsoluteSize.X,
							0,
							20
						),
					})
					:Play()
			end

			if v84 then
				local clone3 = context.uiParts.label:Clone()
				clone3.Text = "Chance: " .. v84 .. "%"
				clone3.Position = UDim2.new(0, 0, 0, isPassive and 50 or 75)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
			end
		end

		local function buildPoolRows()
			for i, pool in ipairs(amuletData) do
				local Frame12 = Instance.new("Frame")
				Frame12.Name = "Frame"
				Frame12.BackgroundTransparency = 1
				Frame12.BorderSizePixel = 0
				local uDim2New = UDim2.new
				local v80 = 1
				local v81 = 0
				local v82 = 0
				Frame12.Size = uDim2New(v80, v81, v82, i == 1 and 60 or 80)
				Frame12.Parent = box
				table.insert(statRows, Frame12)
				local clone2 = context.uiParts.label:Clone()
				clone2.TextSize = 14
				local uDim2New2 = UDim2.new
				local v83 = 0
				clone2.Position = uDim2New2(v81, v82, v83, i == 1 and 0 or 20)
				clone2.Parent = Frame12

				if not pool.Pool then
					clone2.Text = "Pool " .. i
					local rowOffset = i == 1 and 15 or 35
					local chancePercent = pool.Chance and pool.Chance ~= 1 and math.floor(pool.Chance * 100 * 10) / 10

					if chancePercent then
						Frame12.Size = UDim2.new(1, 0, 0, i == 1 and 110 or 130)
					end

					local savedValues = tierEntries["P" .. i] or {}
					tierEntries["P" .. i] = savedValues
					local descSuffix = string.match(pool.Desc, "%s(.+)")
					addStatRow(
						Frame12,
						rowOffset,
						savedValues,
						getStatSuffix(pool.Desc, pool.Op) .. " " .. descSuffix,
						pool.Value[1],
						pool.Value[2] or pool.Value[1],
						pool.Resolution or 0.01,
						chancePercent and true,
						chancePercent
					)
					task.wait(0.01)
				else
					local rowOffset = i == 1 and 15 or 35

					for _, poolEntry in ipairs(pool.Pool) do
						if not pool.Chance and (not poolEntry.Chance or poolEntry.Chance == 1) then
							if pool.Select > 1 then
								v82 += 1
							end
						else
							v81 += 1
							v82 += 1
						end

						v83 += poolEntry.Type == "PlayerAbility" and 25 or 50
					end

					Frame12.Size = UDim2.new(1, 0, 0, (i == 1 and 15 or 35) + v83 + v81 * 25 + v82 * 25)

					if pool.Select > 1 then
						clone2.Text = "Pool " .. i .. ": " .. pool.Select .. " Mod(s)"
					else
						clone2.Text = "Pool " .. i
					end

					for _, poolEntry in ipairs(pool.Pool) do
						local savedValues = tierEntries["P" .. i] or {}
						tierEntries["P" .. i] = savedValues
						local descSuffix = string.match(poolEntry.Desc, "%s(.+)")
						local entryChance = poolEntry.Chance
								and poolEntry.Chance ~= 1
								and math.floor(poolEntry.Chance * 100 * 10) / 10
							or pool.Chance and math.floor(pool.Chance * 100 * 10) / 10
						addStatRow(
							Frame12,
							rowOffset,
							savedValues,
							getStatSuffix(poolEntry.Desc, poolEntry.Op) .. " " .. descSuffix,
							poolEntry.Value[1],
							poolEntry.Value[2] or poolEntry.Value[1],
							poolEntry.Resolution or 0.01,
							entryChance or pool.Select > 1,
							entryChance
						)
						rowOffset = rowOffset
							+ (poolEntry.Type == "PlayerAbility" and 25 or 50)
							+ ((entryChance or pool.Select > 1) and 25 or 0)
							+ (entryChance and 25 or 0)
						task.wait(0.01)
					end
				end
			end

			local clone2 = context.uiParts.ha:Clone()
			clone2.Size = UDim2.new(1, 0, 0, 15)
			clone2.Parent = box
			table.insert(statRows, clone2)
		end

		if not v70 then
			local clone2 = context.uiParts.dropdown:Clone()
			clone2.Size = UDim2.new(1, 0, 0, 20)
			clone2.Parent = box
			local textButton = clone2.TextButton
			textButton.Text = "   Amulet Type: " .. selectedTier
			local box2 = clone2.Box
			local objects = box2.Objects
			local indicator = textButton.Indicator
			local isOpen = false

			local function toggleDropdown()
				isOpen = not isOpen
				local dropdownHeight = 0

				if not isOpen then
					objects.CanvasSize = UDim2.new()
				else
					dropdownHeight = (#objects:GetChildren() - 2) * 20 + 5

					if dropdownHeight > 160 then
						objects.CanvasSize = UDim2.new(1, 0, 1, dropdownHeight - 160)
						dropdownHeight = 160
					end
				end

				context.TweenService
					:Create(
						clone2,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Size = UDim2.new(1, 0, 0, dropdownHeight + 20) }
					)
					:Play()
				context.TweenService
					:Create(
						indicator,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Rotation = isOpen and 90 or -90 }
					)
					:Play()
				box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
			end

			local function addOption(optionName)
				local TextButton3 = Instance.new("TextButton")
				TextButton3.Name = "DropdownButton"
				TextButton3.AutoButtonColor = false
				TextButton3.BackgroundTransparency = 1
				TextButton3.BackgroundColor3 = context.uicolor
				TextButton3.BorderSizePixel = 0
				TextButton3.Font = Enum.Font.GothamBold
				TextButton3.Text = "   " .. optionName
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
					textButton.Text = "   Amulet Type: " .. optionName
					toggleDropdown()
					selectedTier = optionName
					amuletData = context.state().amulets[selectedTier .. " " .. text]

					for n = 1, #statRows do
						local n = table.remove(statRows)
						n:Destroy()
					end

					context.cfg().amulet[amuletKey .. "4"] = {}
					context.cfg().amulet[amuletKey .. "3"] = optionName
					context.saveConfig()
					tierEntries = context.cfg().amulet[amuletKey .. "4"]
					buildPoolRows()
				end)
			end

			textButton.MouseButton1Click:Connect(toggleDropdown)

			for _, optionName in ipairs(tierList) do
				addOption(optionName)
			end
		end

		buildPoolRows()
	end
end
