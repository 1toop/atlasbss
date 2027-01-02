return function(folderApi, uiParts, box, fieldClones, clone, getConfig, getUi, saveConfig, localPlayer)
	folderApi.AddSwitch = function(text, callback, configSource, configKey, options)
		local switchApi = {}
		local clone5 = uiParts.switch:Clone()
		local switch = clone5.Switch
		local title2 = switch.Title
		title2.Text = text
		clone5.Parent = box

		if not (not options or not options.Tooltip) then
			local ImageButton2 = Instance.new("ImageButton")
			ImageButton2.Name = "Indicator"
			ImageButton2.AutoButtonColor = false
			ImageButton2.BackgroundTransparency = 1
			ImageButton2.Image = "rbxassetid://10723415903"
			ImageButton2.ImageTransparency = 0.5
			ImageButton2.Position = UDim2.new(1, -15, 0, 2.5)
			ImageButton2.Size = UDim2.new(0, 15, 0, 15)
			ImageButton2.Parent = clone5

			ImageButton2.MouseButton1Click:Connect(function()
				getUi().Notify(text, options.Tooltip)
			end)
		end

		local isOn = false
		local configTable = configSource and type(configSource) == "string" and getConfig()[configSource]
			or configSource

		if not (not configTable or not configTable[configKey]) then
			if not (not options or not options.Tween or getConfig().vars.movement ~= "Walk") then
				getUi().Notify(text, "This feature requires Tween, which is unavailable")
				configTable[configKey] = false
				saveConfig()

				if callback then
					callback(false)
				end
			elseif
				not (
					not options
					or not options.Hook
					or not (
						not isfunctionhooked
						or not restorefunction
						or not setthreadidentity
						or not getthreadidentity
						or getthreadidentity() < 8
					)
				)
			then
				getUi().Notify(text, "Your exploit does not support hooking functions")
				configTable[configKey] = false
				saveConfig()

				if callback then
					callback(false)
				end
			elseif not (not options or not options.FaceFires or getConfig().face.fires) then
				getUi().Notify(text, "Face fires must be enabled")
				configTable[configKey] = false
				saveConfig()
			elseif
				not options
				or not options.Cannon
				or getConfig().vars.movement ~= "Walk"
				or getConfig().vars.cannon
			then
				if not options or not options.Group or localPlayer:IsInGroup(3982592) then
					isOn = true
					switch.Text = utf8.char(10003)

					if callback then
						callback(true)
					end
				else
					getUi().Notify(text, "You must join the bss group")
					configTable[configKey] = false
					saveConfig()
				end
			else
				getUi().Notify(text, "You must enable the red cannon")
				configTable[configKey] = false
				saveConfig()
			end
		end

		switch.MouseButton1Click:Connect(function()
			if not isOn and options and options.Tween and getConfig().vars.movement == "Walk" then
				getUi().Notify(text, "This feature requires Tween, which is unavailable")
			elseif
				not isOn
				and options
				and options.Hook
				and (
					not isfunctionhooked
					or not restorefunction
					or not setthreadidentity
					or not getthreadidentity
					or getthreadidentity() < 8
				)
			then
				getUi().Notify(text, "Your exploit does not support hooking functions")
			elseif not isOn and options and options.FaceFires and not getConfig().face.fires then
				getUi().Notify(text, "Face fires must be enabled")
			elseif
				not isOn
				and options
				and options.Cannon
				and getConfig().vars.movement == "Walk"
				and not getConfig().vars.cannon
			then
				getUi().Notify(text, "You must enable the red cannon")
			elseif not isOn and options and options.Group and not localPlayer:IsInGroup(3982592) then
				getUi().Notify(text, "You must join the bss group")
			elseif not isOn and options and options.Bee and not getConfig().hive.bee then
				getUi().Notify(text, "No bee selected")
			else
				isOn = not isOn
				switch.Text = isOn and utf8.char(10003) or ""

				if configSource then
					configTable[configKey] = isOn
					saveConfig()
				end

				if callback then
					callback(isOn)
				end
			end
		end)

		switchApi.Set = function(newState)
			isOn = newState
			switch.Text = isOn and utf8.char(10003) or ""

			if configSource then
				configTable[configKey] = isOn
				saveConfig()
			end

			if callback then
				callback(isOn)
			end
		end

		switchApi.SetTitle = function(text2)
			title2.Text = text2
		end

		switchApi.IsVisible = function()
			return clone5.Visible
		end

		switchApi.SetVisible = function(visible2)
			clone5.Visible = visible2
		end

		table.insert(fieldClones, { text, clone })
		return switchApi
	end
end
