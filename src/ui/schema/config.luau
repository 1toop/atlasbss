return function(context)
	do
		local config = context.controls.config
		local Movement = config.AddFolder("Movement")
		local Settings = config.AddFolder("Settings", true)
		local cannonSwitch = Movement.AddSwitch("Use Red Cannon", function(n)
			context.setCannonPaths(n)
		end, "vars", "cannon")

		Movement.AddSwitch("Use Jump Shortcuts", function(n)
			context.setJumpPaths(n)
		end, "vars", "jumpshortcuts")

		context.controls["Use Red Cannon"] = cannonSwitch
		local beeGate = workspace.Gates:FindFirstChild("15 Bee Gate")

		if beeGate then
			beeGate.Frame.CanCollide = false
		end

		pcall(function()
			UserSettings().GameSettings.TouchCameraMovementMode = 1
		end)

		Movement.Toggle(true)
		local config2 = context.state().config
		local now = nil

		local configDropdown = Settings.AddDropdown("Selected Config", nil, nil, function(n)
			config2 = n
		end)

		configDropdown.SetValue(config2)

		for _, configPath in ipairs(listfiles("atlas")) do
			local configName = string.match(configPath, "([^/\\]+)%.json$")

			if configName and configName ~= "default" then
				configDropdown.Add(configName)
			end
		end

		Settings.AddTextBox("Autoload For Username", function(username)
			if username ~= "" then
				writefile("atlas-" .. username .. ".json", config2 .. ".json")
				context.ui().Notify("Config", "Set autoload for " .. username .. " to " .. config2)
			else
				context.ui().Notify("Config", "Invalid username")
			end
		end, nil, nil, { Clear = true, Size = 200 })

		Settings.AddTextBox("Rename Config", function(config3)
			if config3 == "" or string.lower(config3) == "default" then
				context.ui().Notify("Config", "Invalid config name")
			elseif string.len(config3) > 50 then
				context.ui().Notify("Config", "Config name too long")
			elseif not isfile("atlas/" .. config2 .. ".json") then
				context.ui().Notify("Config", "Config not found")
			else
				configDropdown.Remove(config2)
				configDropdown.Add(config3)
				writefile("atlas/" .. config3 .. ".json", readfile("atlas/" .. config2 .. ".json"))
				delfile("atlas/" .. config2 .. ".json")

				if context.state().config == config2 then
					context.state().config = config3
					writefile("atlas-" .. context.localPlayer.Name .. ".json", config3 .. ".json")
				end

				config2 = config3
				configDropdown.SetValue(config3)
				context.ui().Notify("Config", "Renamed config to " .. config3)
			end
		end, nil, nil, { Clear = true, Size = 200 })

		Settings.AddButton("Export Config To Clipboard", function()
			if not isfile("atlas/" .. config2 .. ".json") then
				context.ui().Notify("Config", "Config not found")
			else
				local ok, result =
					pcall(context.HttpService.JSONDecode, context.HttpService, readfile("atlas/" .. config2 .. ".json"))

				if not ok then
					warn(result)
					context.ui().Notify("Config Error", "Failed to load config")
				else
					result.webhook = {}
					result.detected = {}
					result.toys.stackselect = false
					result.toys.discardselect = false
					setclipboard(context.HttpService:JSONEncode(result))
					context.ui().Notify("Config", "Exported config " .. config2 .. " to clipboard")
				end
			end
		end, 175)

		Settings.AddButton("Delete Config", function()
			if not isfile("atlas/" .. config2 .. ".json") then
				context.ui().Notify("Config", "Config not found")
			elseif context.state().config ~= config2 then
				if not now or os.clock() - now > 5 then
					now = os.clock()
					context.ui().Notify("Config Warning", "Are you sure you want to delete\nconfig " .. config2 .. "?")
				else
					local deletedConfig = config2
					configDropdown.Remove(config2)
					configDropdown.SetValue(context.state().config)
					delfile("atlas/" .. deletedConfig .. ".json")
					config2 = context.state().config
					context.ui().Notify("Config", "Deleted config " .. deletedConfig)
				end
			else
				context.ui().Notify("Config", "Cannot delete currently loaded config")
			end
		end, 96)

		local reloadingConfig = false

		Settings.AddButton("Load Config", function()
			if reloadingConfig or _G.loading then
				return
			end

			reloadingConfig = true
			local configName = config2
			local ok, result, problem = pcall(function()
				local path = "atlas/" .. configName .. ".json"
				if not isfile(path) then
					return nil, "Config not found"
				end

				local contents = readfile(path)
				if not string.match(contents, "^%s*{") then
					return nil, "Invalid config data"
				end

				local data = context.HttpService:JSONDecode(contents)
				if type(data) ~= "table" then
					return nil, "Invalid config data"
				end

				for key, value in pairs(context.cfg()) do
					if type(value) == "table" and data[key] ~= nil and type(data[key]) ~= "table" then
						return nil, "Invalid config data"
					end
				end
				return data
			end)

			if not ok or not result then
				reloadingConfig = false
				context.ui().Notify("Config", problem or "Invalid config data")
				return
			end

			local saved = pcall(writefile, "atlas-" .. context.localPlayer.Name .. ".json", configName .. ".json")
			if not saved then
				reloadingConfig = false
				context.ui().Notify("Config", "Failed to save autoload")
				return
			end

			local antiLag = result.antilag or {}
			local enableRendering = context.cfg().antilag.norender and not antiLag.norender
			local showGameUi = context.cfg().antilag.bssui and not antiLag.bssui
			_G.loading = true

			local scheduled = pcall(task.defer, function()
				local restarted, err = pcall(function()
					setthreadidentity(context.executorIdentity)
					context.ScreenGui:Destroy()
					local started = os.clock()

					while not context.cleanupFinished() and os.clock() - started < 5 do
						context.RunService.Heartbeat:Wait()
					end

					if not context.cleanupFinished() or _G.atlas then
						error("Failed to close the previous Ratlas", 0)
					end

					if enableRendering then
						context.RunService:Set3dRenderingEnabled(true)
					end
					if showGameUi then
						local gameScreen = context.localPlayer.PlayerGui:FindFirstChild("ScreenGui")
						if gameScreen then
							gameScreen.Enabled = true
						end
					end

					_G.loading = nil
					context.runRatlas(configName, result)
				end)

				if not restarted then
					_G.loading = nil
					reloadingConfig = false
					context.notifyRatlasError("Failed to reload config: " .. tostring(err))
				end
			end)

			if not scheduled then
				_G.loading = nil
				reloadingConfig = false
				context.ui().Notify("Config", "Failed to reload config")
			end
		end, 86)

		Settings.AddHorizontalAlignment(10)

		Settings.AddDropdown("Create Config", { "Default", "Blue", "Red" }, nil, function(presetType)
			local fileName = "Preset 1.json"

			while isfile("atlas/" .. fileName) do
				fileName = string.gsub(fileName, "%d", function(n)
					return tonumber(n) + 1
				end)
			end

			if presetType == "Default" then
				writefile("atlas/" .. fileName, readfile("atlas/default.json"))
			elseif presetType ~= "Blue" then
				if presetType == "Red" then
					writefile("atlas/" .. fileName, game:HttpGet(context.getUrl("configred.json")))
				end
			else
				writefile("atlas/" .. fileName, game:HttpGet(context.getUrl("configblue.json")))
			end

			context.ui().Notify("Config", "Created config " .. string.gsub(fileName, "%.json$", ""))
			local add = configDropdown.Add
			local baseName = string.gsub(fileName, "%.json$", "")
			add(baseName)
		end)

		Settings.AddTextBox("Import Config", function(configJson)
			if configJson == "" or not string.find(configJson, "{") or not string.find(configJson, "}") then
				context.ui().Notify("Config", "Invalid config data")
			else
				local ok, result = pcall(context.HttpService.JSONDecode, context.HttpService, configJson)

				if not ok then
					warn(result)
					context.ui().Notify("Config Error", "Failed to import config")
					return
				end

				local fileName = "Preset 1.json"

				while isfile("atlas/" .. fileName) do
					fileName = string.gsub(fileName, "%d", function(n)
						return tonumber(n) + 1
					end)
				end

				result.webhook = nil
				result.detected = nil

				if result.toys then
					result.toys.stackselect = nil
				end

				if result.toys then
					result.toys.discardselect = nil
				end

				local add = configDropdown.Add
				local baseName = string.gsub(fileName, "%.json$", "")
				add(baseName)
				writefile("atlas/" .. fileName, context.HttpService:JSONEncode(result))
				context.ui().Notify("Config", "Imported config as " .. string.gsub(fileName, "%.json$", ""))
			end
		end, nil, nil, { Clear = true, Size = 200 })

		Settings.Toggle(true, true)
	end
end
