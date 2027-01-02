return function(
	folderApi,
	uiParts,
	box,
	fieldClones,
	clone,
	getConfig,
	saveConfig,
	nextThreadId,
	threads,
	connections,
	getService,
	localPlayer,
	fieldImages,
	planterImages,
	uicolor,
	openDropdownBoxes,
	dropdowns,
	getFolderHeight,
	clone4,
	TweenService
)
	folderApi.AddDropdown = function(dropdownTitle, items, itemsAreKeyed, callback, configSource, configKey, options)
		local isOpen = false
		local selected = {}
		local dropdownApi = {}
		local clone5 = uiParts.dropdown:Clone()

		if not (not options or not options.Width) then
			clone5.Size = UDim2.new(0, options.Width, 0, 20)
		end

		local box2 = clone5.Box
		local objects = box2.Objects
		local textButton2 = clone5.TextButton
		local indicator = textButton2.Indicator
		textButton2.Text = "   " .. dropdownTitle
		clone5.Parent = box
		local blacklist = options and options.Blacklist
		local multiple = options and options.Multiple
		local field = options and options.Field
		local planter = options and options.Planter
		local configTable = configSource and type(configSource) == "string" and getConfig()[configSource]
			or configSource

		if not multiple and not (not configTable or not configTable[configKey]) then
			local currentValue = configTable[configKey]
			textButton2.Text = "   " .. dropdownTitle .. ": " .. currentValue

			if callback then
				callback(currentValue, currentValue)
			end
		end

		dropdownApi.Set = function(newValue)
			if newValue then
				if not multiple or not itemsAreKeyed then
					if not multiple then
						textButton2.Text = "   " .. dropdownTitle .. ": " .. newValue
					else
						for _, itemName in ipairs(items) do
							local itemValue = newValue[itemName]
							selected[itemName] = itemValue

							if itemValue then
								for _, child in ipairs(objects:GetChildren()) do
									if child.ClassName == "TextButton" then
										if child.Text == "   " .. itemName then
											child.Text = "   " .. utf8.char(10003) .. " " .. itemName
										end
									end
								end
							end
						end
					end
				else
					for k in pairs(items) do
						local entryValue = newValue[k]
						selected[k] = entryValue

						if entryValue then
							for _, child in ipairs(objects:GetChildren()) do
								if child.ClassName == "TextButton" then
									if child.Text == "   " .. k then
										child.Text = "   " .. utf8.char(10003) .. " " .. k
									end
								end
							end
						end
					end
				end

				local previousValue = nil

				if configTable then
					previousValue = configTable[configKey]
					configTable[configKey] = newValue
					saveConfig()
				end

				if callback then
					callback(newValue, previousValue)
				end
			end
		end

		dropdownApi.Add = function(itemName, isSelected)
			local indentPrefix = "   "
			local selectedIndent = " "
			local TextButton3, ImageLabel5 = Instance.new("TextButton")

			if not field then
				if planter then
					indentPrefix = "       "
					selectedIndent = "      "
					ImageLabel5 = Instance.new("ImageLabel")
					ImageLabel5.BackgroundTransparency = 1
					ImageLabel5.Image = planterImages[itemName]
					ImageLabel5.Position = UDim2.new(0, isSelected and multiple and 20 or 5, 0.5, -7.5)
					ImageLabel5.Size = UDim2.new(0, 15, 0, 15)
					ImageLabel5.Parent = TextButton3
					ImageLabel5.ZIndex = 2
				end
			else
				indentPrefix = "       "
				selectedIndent = "      "
				ImageLabel5 = Instance.new("ImageLabel")
				ImageLabel5.BackgroundTransparency = 1
				ImageLabel5.Image = fieldImages[itemName]
				ImageLabel5.Position = UDim2.new(0, isSelected and multiple and 20 or 5, 0.5, -7.5)
				ImageLabel5.Size = UDim2.new(0, 15, 0, 15)
				ImageLabel5.Parent = TextButton3
				ImageLabel5.ZIndex = 2
			end

			TextButton3.Name = "DropdownButton"
			TextButton3.AutoButtonColor = false
			TextButton3.BackgroundTransparency = 1
			TextButton3.BackgroundColor3 = uicolor
			TextButton3.BorderSizePixel = 0
			TextButton3.Font = Enum.Font.GothamBold
			TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. selectedIndent .. itemName
				or indentPrefix .. itemName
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

			if not multiple then
				TextButton3.MouseButton1Click:Connect(function()
					if not options or not options.Noupdate then
						textButton2.Text = "   " .. dropdownTitle .. ": " .. itemName
					end

					isOpen = false
					objects.CanvasSize = UDim2.new()
					TweenService:Create(
						clone5,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Size = UDim2.new(0, options and options.Width or 200, 0, 20) }
					):Play()
					TweenService:Create(
						indicator,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Rotation = isOpen and 90 or -90 }
					):Play()

					if not isOpen then
						if not isOpen then
							openDropdownBoxes[objects] = nil
						end
					else
						openDropdownBoxes[objects] = true
					end

					box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
					local totalHeight = 0

					for k in pairs(openDropdownBoxes) do
						local contentHeight = (#k:GetChildren() - 2) * 20 + 5
						totalHeight += contentHeight > 160 and 160 or contentHeight
					end

					TweenService:Create(
						clone4,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Size = UDim2.new(1, 0, 0, getFolderHeight() + totalHeight) }
					):Play()
					local previousValue = nil

					if configTable then
						previousValue = configTable[configKey]
						configTable[configKey] = itemName
						saveConfig()
					end

					if callback then
						callback(itemName, previousValue)
					end
				end)
			else
				TextButton3.MouseButton1Click:Connect(function()
					selected[itemName] = not selected[itemName]
					local text = selected[itemName]

					if text then
						local selectedLabel = selectedIndent .. itemName
						text = "   " .. utf8.char(10003) .. selectedLabel
					end

					TextButton3.Text = text or indentPrefix .. itemName

					if ImageLabel5 then
						ImageLabel5.Position = UDim2.new(0, selected[itemName] and 20 or 5, 0.5, -7.5)
					end

					local newSelection = {}

					for k, enabled in pairs(selected) do
						if not ((not blacklist or enabled) and not (not blacklist and enabled)) then
							newSelection[k] = true
						end
					end

					local previousValue = configTable[configKey]
					configTable[configKey] = newSelection
					saveConfig()

					if callback then
						callback(newSelection, previousValue)
					end
				end)
			end
		end

		dropdownApi.Remove = function(itemName)
			for _, child in ipairs(objects:GetChildren()) do
				if not (child.ClassName ~= "TextButton" or child.Text ~= "   " .. itemName) then
					child:Destroy()
					break
				end
			end
		end

		dropdownApi.SetTitle = function(newTitle)
			textButton2.Text = "   " .. newTitle
			dropdownTitle = newTitle
		end

		dropdownApi.SetValue = function(newValue)
			textButton2.Text = "   " .. dropdownTitle .. ": " .. newValue
		end

		dropdownApi.IsVisible = function()
			return clone5.Visible
		end

		dropdownApi.SetVisible = function(visible2)
			clone5.Visible = visible2
		end

		dropdownApi.Toggle = function(open)
			if #objects:GetChildren() - 2 > 0 then
				isOpen = open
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

				TweenService:Create(
					clone5,
					TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ Size = UDim2.new(0, options and options.Width or 200, 0, contentHeight + 20) }
				):Play()
				TweenService:Create(
					indicator,
					TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ Rotation = isOpen and 90 or -90 }
				):Play()

				if not isOpen then
					if not isOpen then
						openDropdownBoxes[objects] = nil
					end
				else
					openDropdownBoxes[objects] = true
				end

				local totalHeight = 0

				for k in pairs(openDropdownBoxes) do
					local itemHeight = (#k:GetChildren() - 2) * 20 + 5

					if itemHeight > 160 then
						itemHeight = 160
					end

					totalHeight += itemHeight
				end

				box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
				TweenService:Create(
					clone4,
					TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ Size = UDim2.new(1, 0, 0, getFolderHeight() + totalHeight) }
				):Play()
			end
		end

		textButton2.MouseButton1Click:Connect(function()
			dropdownApi.Toggle(not isOpen)
		end)

		local threadId1 = nextThreadId()

		threads:Add(threadId1, function()
			if not (not options or not options.Start) then
				dropdownApi.Add(options.Start)
			end

			if items == "Players" then
				local Players = getService("Players")

				for _, player in Players:GetPlayers() do
					if player ~= localPlayer then
						dropdownApi.Add(player.Name)
					end
				end

				local threadId2 = nextThreadId()

				connections:Add(
					threadId2,
					Players.PlayerAdded:Connect(function(n)
						dropdownApi.Add(n.Name)
					end)
				)

				local threadId3 = nextThreadId()

				connections:Add(
					threadId3,
					Players.PlayerRemoving:Connect(function(n)
						dropdownApi.Remove(n.Name)
					end)
				)
			elseif not multiple then
				if not items or not itemsAreKeyed then
					if items then
						for _, item in ipairs(items) do
							dropdownApi.Add(item)
							task.wait(0.01)
						end
					end
				else
					local keys = {}

					for k in pairs(items) do
						table.insert(keys, k)
					end

					table.sort(keys)

					for _, key in ipairs(keys) do
						dropdownApi.Add(key)
						task.wait(0.01)
					end
				end
			elseif not blacklist and not (not configTable or not configTable[configKey]) then
				local savedSelection = configTable[configKey]

				if not itemsAreKeyed then
					for _, itemKey in ipairs(items) do
						local itemValue = savedSelection[itemKey]
						selected[itemKey] = itemValue
						dropdownApi.Add(itemKey, itemValue)
						task.wait(0.01)
					end
				else
					local keys = {}

					for k in pairs(items) do
						table.insert(keys, k)
					end

					table.sort(keys)

					for _, key in ipairs(keys) do
						local itemValue = savedSelection[key]
						selected[key] = itemValue
						dropdownApi.Add(key, itemValue)
						task.wait(0.01)
					end
				end

				if callback then
					callback(savedSelection)
				end
			elseif not blacklist then
				if not itemsAreKeyed then
					for _, item in ipairs(items) do
						selected[item] = false
						dropdownApi.Add(item)
						task.wait(0.01)
					end
				else
					local keys = {}

					for k in pairs(items) do
						table.insert(keys, k)
					end

					table.sort(keys)

					for _, key in ipairs(keys) do
						selected[key] = false
						dropdownApi.Add(key)
						task.wait(0.01)
					end
				end
			elseif not (not blacklist or not configTable or not configTable[configKey]) then
				local savedSelection = configTable[configKey]

				if not itemsAreKeyed then
					for _, itemKey in ipairs(items) do
						local itemValue = savedSelection[itemKey]
						selected[itemKey] = not itemValue
						dropdownApi.Add(itemKey, not itemValue)
						task.wait(0.01)
					end
				else
					local keys = {}

					for k in pairs(items) do
						table.insert(keys, k)
					end

					table.sort(keys)

					for _, key in ipairs(keys) do
						local itemValue = savedSelection[key]
						selected[key] = not itemValue
						dropdownApi.Add(key, not itemValue)
						task.wait(0.01)
					end
				end
			elseif blacklist then
				if not itemsAreKeyed then
					for _, item in ipairs(items) do
						selected[item] = true
						dropdownApi.Add(item, true)
						task.wait(0.01)
					end
				else
					local keys = {}

					for k in pairs(items) do
						table.insert(keys, k)
					end

					table.sort(keys)

					for _, key in ipairs(keys) do
						selected[key] = true
						dropdownApi.Add(key, true)
						task.wait(0.01)
					end
				end
			end
		end)

		dropdowns[dropdownApi] = true
		table.insert(fieldClones, { dropdownTitle, clone })
		return dropdownApi
	end
end
