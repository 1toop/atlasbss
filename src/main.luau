local executorIdentity = getthreadidentity and getthreadidentity()

local function notifyRatlasError(message)
	warn("Ratlas:", message)
	pcall(function()
		local starterGui = cloneref and cloneref(game:GetService("StarterGui")) or game:GetService("StarterGui")
		starterGui:SetCore("SendNotification", { Title = "Ratlas", Text = message, Duration = 10 })
	end)
end

local function runRatlas(selectedConfigName, selectedConfig)
	if _G.loading then
		return
	end
	_G.loading = true
	local ok, result = pcall(function()
		if not getthreadidentity or getthreadidentity() < 8 then
			return (cloneref and cloneref(game:GetService("StarterGui")) or game:GetService("StarterGui")):SetCore(
				"SendNotification",
				{ Title = "Warning", Text = "Your executor is not supported.", Duration = 10 }
			)
		end

		while not game:IsLoaded() do
			task.wait()
		end

		local function getService(serviceName)
			return cloneref and cloneref(game:GetService(serviceName)) or game:GetService(serviceName)
		end

		local VirtualInputManager = getService("VirtualInputManager")
		local ReplicatedStorage = getService("ReplicatedStorage")
		local UserInputService = getService("UserInputService")
		local TeleportService = getService("TeleportService")
		local localPlayer = getService("Players").LocalPlayer
		local TweenService = getService("TweenService")
		local HttpService = getService("HttpService")
		local VirtualUser = getService("VirtualUser")
		local RunService = getService("RunService")
		local Lighting = getService("Lighting")

		while
			not localPlayer.PlayerGui:FindFirstChild("LoadingScreenGui")
			or localPlayer.PlayerGui.LoadingScreenGui.LoadingMessage.Visible
		do
			RunService.Heartbeat:Wait()
		end

		local function getUrl(fileName, v5)
			if fileName == "script.lua" then
			end

			if fileName == "script.lua" or fileName == "hivehub.lua" then
				return _G.githuburl and _G.githuburl .. "/" .. fileName
					or "https://raw.githubusercontent.com/Chris12089/atlasbss/main/" .. fileName
			end

			if not v5 then
				return _G.weburl and _G.weburl .. "/" .. fileName or "https://chris12089.github.io/atlas/" .. fileName
			end
			return _G.serverurl and _G.serverurl .. "/" .. fileName or "http://88.99.190.15/" .. fileName
		end

		if game.PlaceId == 15579077077 then
			return loadstring(game:HttpGet(getUrl("hivehub.lua")))()
		end

		if game.PlaceId ~= 1537690962 then
			local StarterGui = getService("StarterGui")
			return StarterGui:SetCore(
				"SendNotification",
				{ Title = "Warning", Text = "You're not in Bee Swarm Simulator.", Duration = 5 }
			)
		end

		if identifyexecutor then
			print(identifyexecutor())
		end

		local cfg = require("@s/core/config/defaults")()
		local drawRoute = require("@s/movement/draw_route")()

		local farmPriorityNames = require("@s/farming/priorities/defaults")()

		local getFarmPriorities = require("@s/farming/priorities/order")(function()
			return cfg
		end, farmPriorityNames)

		local lobTypes = require("@s/farming/lobs/types")()
		local lobNames = {}
		local lobByIcon = {}

		for _, lob in ipairs(lobTypes) do
			table.insert(lobNames, lob.name)
			lobByIcon[lob.icon] = lob.name
		end

		local cache = {}

		local state = {
			hooks = {},
			bluefields = {},
			redfields = {},
			whitefields = {},
			conversions = 0,
			beesmas = workspace.Toys:FindFirstChild("Beesmas Tree") ~= nil,
			start = os.clock(),
		}
		local honeyStats = require("@s/statistics/honey")()

		local function getRootPart()
			return localPlayer.Character:WaitForChild("HumanoidRootPart")
		end

		local function getHumanoid()
			return localPlayer.Character:WaitForChild("Humanoid")
		end

		local threadCount = 0
		local secureCall = nil
		local remoteData = nil
		local questData = nil
		local questTasks = {}
		local input = {}
		local logger = {}
		local monsterSpawners = {}
		local gameApi = {}

		for _, child in ipairs(workspace.MonsterSpawners:GetChildren()) do
			monsterSpawners[child.Name] =
				{ MonsterType = child.MonsterType.Value, Position = child.Position, Name = child.Name }

			if not child:FindFirstChild("Attachment") then
				monsterSpawners[child.Name].timer = child.TimerAttachment.TimerGui.TimerLabel
			else
				monsterSpawners[child.Name].timer = child.Attachment.TimerGui.TimerLabel
			end
		end

		local gameGui = {
			RBChallenge = localPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
			ActivateButton = localPlayer.PlayerGui.ScreenGui.ActivateButton,
			MinigameLayer = localPlayer.PlayerGui.ScreenGui.MinigameLayer,
			Dialog = localPlayer.PlayerGui.ScreenGui.NPC,
		}

		local planterInfo = require("@s/features/planters/data")()

		local discord = require("@s/integrations/discord/state")()

		local toyUse = { time = {} }
		local inventory = { time = {} }

		local locations = require("@s/data/locations")()

		httprequest = function(requestOptions, v25)
			local ok, result = pcall(http_request, requestOptions)

			if not ok or not (not result.Success or not (result.StatusCode == 200 or result.StatusCode == 204)) then
				if ok then
					return result.Body
				end
				task.wait()
				logger.warn(result)
			elseif
				not result.Headers
				or not result.Headers["Content-Type"]
				or not string.find(result.Headers["Content-Type"], "text/html")
			then
				logger.warn(v25, result.StatusCode, "-", result.Body or result.StatusMessage)
			else
				logger.warn(v25, result.StatusCode)
			end
		end

		stopMovement = function()
			drawRoute.Clear()
			local humanoid = getHumanoid()

			if humanoid.health ~= 0 then
				local rootPart = getRootPart()
				humanoid:MoveTo(rootPart.Position)

				state.break1 = true

				if state.gyro then
					state.gyro:Destroy()
					state.gyro = nil
				end
			end
		end

		local threads = { list = {} }
		local connections = { list = {} }

		require("@s/core/game_api")(gameApi, function()
			return secureCall
		end, function(value)
			secureCall = value
		end, function()
			threadCount += 1
			return threadCount
		end, threads, ReplicatedStorage, gameGui, localPlayer)

		local mergeTable

		mergeTable = require("@s/utils/merge_table")

		local function saveConfig(cacheOnly)
			if not cacheOnly then
				writefile("atlas/" .. state.config .. ".json", HttpService:JSONEncode(cfg))
			else
				writefile("atlascache-" .. localPlayer.Name .. ".json", HttpService:JSONEncode(cache))
			end
		end

		local function waitForLanding()
			local now = os.clock()

			while true do
				if getHumanoid().Jump then
					if os.clock() - now < 4 then
						RunService.Heartbeat:Wait()
						continue
					end
					break
				end

				if getHumanoid():GetState() == Enum.HumanoidStateType.Freefall then
					if os.clock() - now < 4 then
						RunService.Heartbeat:Wait()
						continue
					end
					break
				elseif getHumanoid():GetState() == Enum.HumanoidStateType.Landed then
					if os.clock() - now < 4 then
						RunService.Heartbeat:Wait()
						continue
					end
					break
				elseif localPlayer.Character:FindFirstChild("Glider") then
					if os.clock() - now < 4 then
						RunService.Heartbeat:Wait()
						continue
					end
				end

				break
			end
		end

		local function disableJumpRequests()
			local disabledConnections = {}

			pcall(function()
				for _, connection in pairs(getconnections(UserInputService.JumpRequest)) do
					table.insert(disabledConnections, connection)
					connection:Disable()
				end
			end)

			getHumanoid().Jump = true

			for _, connection in ipairs(disabledConnections) do
				connection:Enable()
			end
		end

		local function distanceTo(target, flat)
			local position = getRootPart().Position
			local vector = flat

			if vector then
				local z = target.Z
				vector = Vector3.new(target.X, getRootPart().Position.Y, z)
			end

			return (position - (vector or target)).magnitude
		end

		local findMatch = require("@s/utils/find_match")

		local formatNumber = require("@s/utils/format_number")

		local formatTime = require("@s/utils/format_time")

		local deepCopy = require("@s/utils/deep_copy")

		local isPlanterItemConflict = require("@s/utils/planter_item_conflict")

		local serializeTable = require("@s/utils/serialize_table")

		require("@s/core/lifecycle")(threads, connections)

		local ui = {}
		local uiParts = {}

		if _G.atlas then
			_G.atlas:Destroy()
			local now = os.clock()

			while not (not _G.atlas or not (os.clock() - now < 3)) do
				RunService.Heartbeat:Wait()
			end
		end

		local ScreenGui = Instance.new("ScreenGui")
		local cleanupFinished = false
		local mobileToggleButton, controls, currentField, position, currentFieldName, vector, availableFields, setField, getFieldAt, isPathClear
		local randomFieldPosition, updateAvailableFields, tracked, watchBalloons, watchClouds, watchDupedTokens, watchStations, watchAlerts, watchFlames, watchFlowers
		local watchBlooms, watchNpcBees, watchRbcMobs, findMeteor
		local live = {
			cache = function()
				return cache
			end,
			cfg = function()
				return cfg
			end,
			currentField = function()
				return currentField
			end,
			gameApi = function()
				return gameApi
			end,
			inventory = function()
				return inventory
			end,
			logger = function()
				return logger
			end,
			monsterSpawners = function()
				return monsterSpawners
			end,
			secureCall = function()
				return secureCall
			end,
			state = function()
				return state
			end,
			tracked = function()
				return tracked
			end,
		}

		do
			ScreenGui.ScreenInsets = Enum.ScreenInsets.None
			ScreenGui.Parent = gethui and gethui() or getService("CoreGui")
			_G.atlas = ScreenGui
			local visible = true
			local fieldClones = {}
			local vector2 = Vector2.new(450, 280)
			local vector22 = Vector2.new(450, 280)
			local vector23 = Vector2.new(450, 280)
			local vector24 = Vector2.new(450, 280)
			local color_ = Color3.fromRGB(21, 22, 23)
			local color_2 = Color3.fromRGB(30, 30, 30)
			local color_3 = Color3.fromRGB(42, 42, 42)
			local color_4 = Color3.fromRGB(52, 53, 56)
			local color_5 = Color3.fromRGB(65, 67, 71)
			local ImageLabel = Instance.new("Frame")
			ImageLabel.Name = "Window"
			ImageLabel.Active = true
			ImageLabel.BackgroundColor3 = color_
			ImageLabel.BorderSizePixel = 0
			ImageLabel.ClipsDescendants = true
			ImageLabel.Position = UDim2.new(0, 5, 0, 100)
			ImageLabel.Size = UDim2.new(0, vector22.X, 0, vector22.Y)
			ImageLabel.Parent = ScreenGui
			mobileToggleButton = ImageLabel

			local fieldImages = {
				["Dandelion Field"] = "rbxassetid://2908769047",
				["Sunflower Field"] = "rbxassetid://2908769405",
				["Mushroom Field"] = "rbxassetid://2908769124",
				["Clover Field"] = "rbxassetid://2908768973",
				["Blue Flower Field"] = "rbxassetid://2908768899",
				["Bamboo Field"] = "rbxassetid://2908768829",
				["Spider Field"] = "rbxassetid://2908769301",
				["Strawberry Field"] = "rbxassetid://2908769330",
				["Pineapple Patch"] = "rbxassetid://2908769153",
				["Stump Field"] = "rbxassetid://2908769372",
				["Cactus Field"] = "rbxassetid://2908768937",
				["Pumpkin Patch"] = "rbxassetid://2908769220",
				["Pine Tree Forest"] = "rbxassetid://2908769190",
				["Rose Field"] = "rbxassetid://2908818982",
				["Mountain Top Field"] = "rbxassetid://2908769086",
				["Coconut Field"] = "rbxassetid://2908769010",
				["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
				None = "rbxassetid://10747384394",
			}

			local planterImages = {
				["Paper Planter"] = "rbxassetid://8310368347",
				["Ticket Planter"] = "rbxassetid://8346910600",
				["Sticker Planter"] = "rbxassetid://15742519363",
				["Festive Planter"] = "rbxassetid://8310370747",
				["Plastic Planter"] = "rbxassetid://8284642158",
				["Candy Planter"] = "rbxassetid://8284643507",
				["Red Clay Planter"] = "rbxassetid://8284644329",
				["Blue Clay Planter"] = "rbxassetid://8284645953",
				["Tacky Planter"] = "rbxassetid://8284648621",
				["Pesticide Planter"] = "rbxassetid://8284650236",
				["Petal Planter"] = "rbxassetid://8284657454",
				["Heat-Treated Planter"] = "rbxassetid://8284652694",
				["Hydroponic Planter"] = "rbxassetid://8284655951",
				["The Planter Of Plenty"] = "rbxassetid://8310373847",
				None = "rbxassetid://10747384394",
			}

			local activeTabFrame = nil
			local activeTabFrame2 = nil
			local activeTabButton = nil
			local dragState = nil

			connections:Add(
				"drag",
				UserInputService.InputChanged:Connect(function(n)
					if
						dragState
						and (
							n.UserInputType == Enum.UserInputType.MouseMovement
							or n.UserInputType == Enum.UserInputType.Touch
						)
					then
						for P, Z in pairs(dragState) do
							if Z == "resize" or Z == "resize2" then
								local l = n.Position.X - P.AbsolutePosition.X
								local o = n.Position.Y - P.AbsolutePosition.Y
								local p = Z == "resize" and vector2 or vector23

								if l >= p.X and o >= p.Y then
									P.Size = UDim2.new(0, l, 0, o)

									if Z == "resize" then
										vector22 = Vector2.new(l, o)
									else
										vector24 = Vector2.new(l, o)
									end
								elseif l >= p.X then
									P.Size = UDim2.new(0, l, 0, p.Y)

									if Z == "resize" then
										vector22 = Vector2.new(l, p.Y)
									else
										vector24 = Vector2.new(l, p.Y)
									end
								elseif o >= p.Y then
									P.Size = UDim2.new(0, p.X, 0, o)

									if Z == "resize" then
										vector22 = Vector2.new(p.X, o)
									else
										vector24 = Vector2.new(p.X, o)
									end
								else
									P.Size = UDim2.new(0, p.X, 0, p.Y)

									if Z == "resize" then
										vector22 = Vector2.new(p.X, p.Y)
									else
										vector24 = Vector2.new(p.X, p.Y)
									end
								end
							elseif Z == "slider" then
								P(n)
							else
								local O = Z[2]
								local l = n.Position - Z[1]
								P.Position = UDim2.new(O.X.Scale, O.X.Offset + l.X, O.Y.Scale, O.Y.Offset + l.Y)
							end
						end
					end
				end)
			)

			connections:Add(
				"stopdrag",
				UserInputService.InputEnded:Connect(function(n)
					if
						n.UserInputType == Enum.UserInputType.MouseButton1
						or n.UserInputType == Enum.UserInputType.Touch
					then
						dragState = nil
					end
				end)
			)

			local title = "Ratlas"
			local uicolor = Color3.fromRGB(125, 21, 21)
			local isDesktop = ScreenGui.AbsoluteSize.X >= 850 and ScreenGui.AbsoluteSize.Y >= 500

			isDesktop = _G.desktop or isDesktop
			require("@s/ui/prefabs")(uiParts, uicolor, color_3, color_4, color_5)

			require("@s/ui/console")({
				cfg = live.cfg,
				dragState = function()
					return dragState
				end,
				logger = live.logger,
				state = live.state,
				threadCount = function()
					return threadCount
				end,
				vector24 = function()
					return vector24
				end,
				visible = function()
					return visible
				end,
				setDragState = function(value)
					dragState = value
				end,
				setThreadCount = function(value)
					threadCount = value
				end,
				setVisible = function(value)
					visible = value
				end,
				HttpService = HttpService,
				ScreenGui = ScreenGui,
				TweenService = TweenService,
				color_ = color_,
				discord = discord,
				getService = getService,
				isDesktop = isDesktop,
				localPlayer = localPlayer,
				serializeTable = serializeTable,
				threads = threads,
				uiParts = uiParts,
			})

			local ScrollingFrame = require("@s/ui/window")({
				cfg = live.cfg,
				dragState = function()
					return dragState
				end,
				logger = live.logger,
				mobileToggleButton = function()
					return mobileToggleButton
				end,
				state = live.state,
				vector22 = function()
					return vector22
				end,
				visible = function()
					return visible
				end,
				setDragState = function(value)
					dragState = value
				end,
				setVector2 = function(value)
					vector2 = value
				end,
				setVector22 = function(value)
					vector22 = value
				end,
				setVisible = function(value)
					visible = value
				end,
				ImageLabel = ImageLabel,
				ScreenGui = ScreenGui,
				TweenService = TweenService,
				color_2 = color_2,
				fieldClones = fieldClones,
				isDesktop = isDesktop,
				title = title,
				uiParts = uiParts,
			})

			ui.AddTab = require("@s/ui/tabs")({
				uiParts = uiParts,
				ScrollingFrame = ScrollingFrame,
				isDesktop = isDesktop,
				TweenService = TweenService,
				ImageLabel = ImageLabel,
				fieldClones = fieldClones,
				threads = threads,
				localPlayer = localPlayer,
				saveConfig = saveConfig,
				connections = connections,
				getService = getService,
				fieldImages = fieldImages,
				planterImages = planterImages,
				uicolor = uicolor,
				ReplicatedStorage = ReplicatedStorage,
				ScreenGui = ScreenGui,
				color_4 = color_4,
				cfg = live.cfg,
				ui = function()
					return ui
				end,
				state = live.state,
				getActiveTabButton = function()
					return activeTabButton
				end,
				setActiveTabButton = function(value)
					activeTabButton = value
				end,
				getActiveTabFrame = function()
					return activeTabFrame
				end,
				setActiveTabFrame = function(value)
					activeTabFrame = value
				end,
				getActiveTabFrame2 = function()
					return activeTabFrame2
				end,
				setActiveTabFrame2 = function(value)
					activeTabFrame2 = value
				end,
				getDragState = function()
					return dragState
				end,
				setDragState = function(value)
					dragState = value
				end,
				nextThreadId = function()
					threadCount += 1
					return threadCount
				end,
			})

			ui.FarmPrioritiesModal = require("@s/ui/modals/farming_priorities")({
				ScreenGui = ScreenGui,
				uiParts = uiParts,
				cfg = live.cfg,
				getFarmPriorities = getFarmPriorities,
				saveConfig = saveConfig,
				UserInputService = UserInputService,
				getDragState = function()
					return dragState
				end,
				setDragState = function(value)
					dragState = value
				end,
			})

			ui.LobPrioritiesModal = require("@s/ui/modals/lob_priorities")({
				ScreenGui = ScreenGui,
				uiParts = uiParts,
				cfg = live.cfg,
				lobNames = lobNames,
				saveConfig = saveConfig,
				UserInputService = UserInputService,
				getDragState = function()
					return dragState
				end,
				setDragState = function(value)
					dragState = value
				end,
			})

			ui.Modal = require("@s/ui/modals/settings")({
				ScreenGui = ScreenGui,
				uiParts = uiParts,
				cfg = live.cfg,
				ui = function()
					return ui
				end,
				saveConfig = saveConfig,
				TweenService = TweenService,
				uicolor = uicolor,
				getDragState = function()
					return dragState
				end,
				setDragState = function(value)
					dragState = value
				end,
			})

			ui.AmuletModal = require("@s/ui/modals/amulet")({
				ScreenGui = ScreenGui,
				uiParts = uiParts,
				cfg = live.cfg,
				state = live.state,
				HttpService = HttpService,
				getUrl = getUrl,
				saveConfig = saveConfig,
				TweenService = TweenService,
				uicolor = uicolor,
				getDragState = function()
					return dragState
				end,
				setDragState = function(value)
					dragState = value
				end,
			})

			ui.Notify = require("@s/ui/notify")({
				ScreenGui = ScreenGui,
				logger = live.logger,
				threads = threads,
			})

			controls = {
				home = ui.AddTab("Home", "rbxassetid://10723415903", nil, true),
				farming = ui.AddTab("Farming", "rbxassetid://10723407389", true),
				combat = ui.AddTab("Combat", "rbxassetid://10734975692", true),
				quests = ui.AddTab("Quests", "rbxassetid://10709781824", true),
				planters = ui.AddTab("Planters", "rbxassetid://10747362748", true),
				toys = ui.AddTab("Toys", "rbxassetid://10747361919", true),
				rbc = ui.AddTab("RBC", "http://www.roblox.com/asset/?id=113324128574355", true),
				webhook = ui.AddTab("Webhook", "rbxassetid://10723426722", true),
				config = ui.AddTab("Config", "rbxassetid://10734950309", true),
				debug = ui.AddTab("Debug", "rbxassetid://10709782845", true),
				dev = ui.AddTab("Dev", "rbxassetid://10709807111", true),
			}

			currentField = nil
			position = nil
			currentFieldName = nil
			vector = nil
			availableFields = {}

			setField, getFieldAt, isPathClear, randomFieldPosition, updateAvailableFields =
				require("@s/farming/fields")({
					availableFields = function()
						return availableFields
					end,
					cfg = live.cfg,
					currentField = live.currentField,
					currentFieldName = function()
						return currentFieldName
					end,
					position = function()
						return position
					end,
					state = live.state,
					vector = function()
						return vector
					end,
					setCurrentField = function(value)
						currentField = value
					end,
					setCurrentFieldName = function(value)
						currentFieldName = value
					end,
					setPosition = function(value)
						position = value
					end,
					setVector = function(value)
						vector = value
					end,
					getHumanoid = getHumanoid,
					getRootPart = getRootPart,
				})

			tracked = require("@s/core/tracked")()

			require("@s/listeners/collectibles")({
				tracked = live.tracked,
				connections = connections,
			})

			require("@s/listeners/active_slots")({
				tracked = live.tracked,
				threadCount = function()
					return threadCount
				end,
				setThreadCount = function(value)
					threadCount = value
				end,
				connections = connections,
				localPlayer = localPlayer,
			})

			require("@s/listeners/planters")({
				tracked = live.tracked,
				connections = connections,
				getFieldAt = getFieldAt,
			})

			require("@s/listeners/monsters")({
				tracked = live.tracked,
				connections = connections,
			})

			connections:Add(
				"disconnect",
				getService("GuiService").ErrorMessageChanged:Connect(function(kickMessage)
					if not state.disconnect then
						if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
							threadCount += 1

							threads:Add(threadCount, function()
								if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
									httprequest({
										Method = "POST",
										Url = cfg.webhook.url,
										Headers = { ["Content-Type"] = "application/json" },
										Body = HttpService:JSONEncode({
											username = "Ratlas",
											avatar_url = getUrl("icon.png"),
											content = cfg.webhook.disconnectid ~= ""
													and "<@!" .. cfg.webhook.disconnectid .. "> " .. kickMessage
												or kickMessage,
										}),
									}, "Failed to send webhook:")
								end

								if not (not cfg.webhook.dashboard or cfg.webhook.key == "") then
									local logEntries = {}
									table.insert(
										logEntries,
										{ log_level = "error", content = "Kick message: " .. kickMessage }
									)

									httprequest({
										Headers = {
											["Content-Type"] = "application/json",
											["X-API-Key"] = cfg.webhook.key,
										},
										Method = "POST",
										Url = "https://api.gumtune.net/logs/batch_new",
										Body = HttpService:JSONEncode({
											roblox_account_id = tostring(localPlayer.UserId),
											logs = logEntries,
										}),
									}, "Failed to send logs to dashboard:")
								end
							end)
						elseif cfg.webhook.dashboard then
							if cfg.webhook.key ~= "" then
								threadCount += 1

								threads:Add(threadCount, function()
									if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
										httprequest({
											Method = "POST",
											Url = cfg.webhook.url,
											Headers = { ["Content-Type"] = "application/json" },
											Body = HttpService:JSONEncode({
												username = "Ratlas",
												avatar_url = getUrl("icon.png"),
												content = cfg.webhook.disconnectid ~= ""
														and "<@!" .. cfg.webhook.disconnectid .. "> " .. kickMessage
													or kickMessage,
											}),
										}, "Failed to send webhook:")
									end

									if not (not cfg.webhook.dashboard or cfg.webhook.key == "") then
										local logEntries = {}
										table.insert(
											logEntries,
											{ log_level = "error", content = "Kick message: " .. kickMessage }
										)

										httprequest({
											Headers = {
												["Content-Type"] = "application/json",
												["X-API-Key"] = cfg.webhook.key,
											},
											Method = "POST",
											Url = "https://api.gumtune.net/logs/batch_new",
											Body = HttpService:JSONEncode({
												roblox_account_id = tostring(localPlayer.UserId),
												logs = logEntries,
											}),
										}, "Failed to send logs to dashboard:")
									end
								end)
							end
						end
					end

					local stats = discord.stats
					stats.Disconnects = stats.Disconnects + 1
					state.disconnect = true

					if cfg.misc.autorejoin2 then
						task.wait(3)
						TeleportService:TeleportCancel()
						TeleportService:Teleport(game.PlaceId, localPlayer)
					end
				end)
			)

			connections:Add(
				"reconnect",
				TeleportService.TeleportInitFailed:Connect(function()
					task.wait(3)
					TeleportService:TeleportCancel()
					TeleportService:Teleport(game.PlaceId, localPlayer)
				end)
			)

			require("@s/listeners/particles")({
				cfg = live.cfg,
				state = live.state,
				tracked = live.tracked,
				connections = connections,
				RunService = RunService,
				ReplicatedStorage = ReplicatedStorage,
			})

			watchBalloons, watchClouds, watchDupedTokens, watchStations = require("@s/listeners/field_objects")({
				cfg = live.cfg,
				tracked = live.tracked,
				connections = connections,
			})

			watchAlerts = require("@s/features/watchers/alerts")({
				cache = live.cache,
				cfg = live.cfg,
				state = live.state,
				tracked = live.tracked,
				RunService = RunService,
				availableFields = availableFields,
				connections = connections,
				discord = discord,
				findMatch = findMatch,
				localPlayer = localPlayer,
				saveConfig = saveConfig,
			})

			watchFlames = function(enable)
				if not enable or connections:Get("flames") then
					if
						not enable
						and not cfg.face.fires
						and not cfg.autofarm.farmfires
						and not cfg.autofarm.autoscorchingstar
					then
						connections:Cancel("flames")
						connections:Cancel("flames2")
					end
				else
					connections:Add(
						"flames",
						workspace.PlayerFlames.ChildAdded:Connect(function(child)
							tracked.flames[child] = os.clock()
						end)
					)

					connections:Add(
						"flames2",
						workspace.PlayerFlames.ChildRemoved:Connect(function(child)
							tracked.flames[child] = nil
						end)
					)
				end
			end

			watchFlowers, watchBlooms = require("@s/listeners/flowers")({
				cfg = live.cfg,
				tracked = live.tracked,
				connections = connections,
			})

			watchNpcBees, watchRbcMobs = require("@s/listeners/mobs")({
				cfg = live.cfg,
				tracked = live.tracked,
				connections = connections,
			})

			findMeteor = require("@s/listeners/meteors")({
				tracked = live.tracked,
				currentField = live.currentField,
				availableFields = function()
					return availableFields
				end,
				getFieldAt = getFieldAt,
			})

			input.prepareInput = function()
				VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, localPlayer, 1)
				VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, localPlayer, 1)
				RunService.Heartbeat:Wait()
			end

			input.pressKey = function(key, hold)
				VirtualInputManager:SendKeyEvent(true, key, false, localPlayer)

				if hold then
					RunService.Heartbeat:Wait()
					RunService.Heartbeat:Wait()
				end

				VirtualInputManager:SendKeyEvent(false, key, false, localPlayer)
				RunService.Heartbeat:Wait()
			end
		end

		require("@s/core/input")(input, function()
			return secureCall
		end, function()
			return gameApi
		end, function()
			return logger
		end, function()
			return cfg
		end, localPlayer, ScreenGui, RunService, UserInputService, waitForLanding, getHumanoid, gameGui)

		require("@s/features/inventory")(inventory, function()
			return gameApi
		end, function()
			return secureCall
		end)

		local function getTimer(name)
			return cache[string.gsub(string.gsub(name, " ", ""), "'", "")]
		end

		local function setTimer(name, value)
			cache[string.gsub(string.gsub(name, " ", ""), "'", "")] = value
			saveConfig(true)
		end

		local mobCooldown

		mobCooldown = require("@s/features/combat/mob_cooldown")(getTimer, setTimer, function()
			return gameApi
		end, function()
			return secureCall
		end)

		local planterTimeLeft = require("@s/features/planters/time_left")(function()
			return cfg
		end, planterInfo, isPlanterItemConflict)

		local pathNodes = nil
		local pathLinks = nil
		local cannonLinks = nil
		local jumpLinks = nil
		local handlers = {}

		local findPath = require("@s/movement/pathfinding")(function()
			return pathNodes
		end, function()
			return pathLinks
		end)

		local walkTo = require("@s/movement/walk")(getHumanoid, distanceTo, connections, RunService)

		local useToyAt

		useToyAt = function(toyName, expectedPrompt, retried)
			local toy = workspace.Toys[toyName]

			if not (distanceTo(toy.Platform.Position) < 12) then
				if not retried then
					walkTo(toy.Platform.Position, true, 8)
					useToyAt(toyName, expectedPrompt, true)
				else
					task.wait(0.5)
					error("return", 0)
				end
			elseif input:pressActivateButton() ~= expectedPrompt then
				controls["Use Red Cannon"].Set(false)
				error("return", 0)
			else
				secureCall(gameApi.Toys, localPlayer, toy)
				task.wait(toyName == "Red Cannon" and 0.1 or 1)
			end
		end

		local setCannonPaths, setJumpPaths = require("@s/movement/shortcuts")(function()
			return state
		end, function()
			return pathLinks
		end, function()
			return cannonLinks
		end, function()
			return jumpLinks
		end)

		local goTo, goToField, buffs, pickBoostedField, tokenFilter, watchLocalFX, memoryMatch, handleAmuletPopup, autoStarAmulet, autoMoonAmulet, skipDialog
		local closePopups, claimHive, autoGiftedBasic, autoMutations, autoRoyalJelly, reportStatus, useToyTimed, farmState, nextMoveTime, tokenPriority
		local patterns, pickTarget, collectObject, collectTarget, farmStep, walkPattern, farmFor, setFacing, equipAccessory, equipCollector
		local getAggroMobs, findPlanter, planterRewards, useItems, doAntChallenge, windShrine, useBlender, useDispensers, bagPercent, shouldConvert
		local convertHoney, farmFireflies, maintainBoostQuick, maintainBoostNow
		live.buffs = function()
			return buffs
		end

		do
			goTo, goToField = require("@s/movement/travel")({
				cfg = live.cfg,
				drawRoute = drawRoute,
				currentField = live.currentField,
				currentFieldName = function()
					return currentFieldName
				end,
				handlers = function()
					return handlers
				end,
				logger = live.logger,
				position = function()
					return position
				end,
				state = live.state,
				RunService = RunService,
				UserInputService = UserInputService,
				disableJumpRequests = disableJumpRequests,
				distanceTo = distanceTo,
				findPath = findPath,
				getFieldAt = getFieldAt,
				getHumanoid = getHumanoid,
				getRootPart = getRootPart,
				input = input,
				localPlayer = localPlayer,
				stopMovement = stopMovement,
				waitForLanding = waitForLanding,
			})

			local finishHandlers = require("@s/movement/handlers")({
				cfg = live.cfg,
				goTo = function()
					return goTo
				end,
				handlers = function()
					return handlers
				end,
				inventory = live.inventory,
				RunService = RunService,
				disableJumpRequests = disableJumpRequests,
				distanceTo = distanceTo,
				getHumanoid = getHumanoid,
				getRootPart = getRootPart,
				input = input,
				useToyAt = useToyAt,
				waitForLanding = waitForLanding,
				walkTo = walkTo,
			})

			cannonLinks = require("@s/movement/mesh_data/cannon_links")()

			pathLinks = require("@s/movement/mesh_data/path_links")()

			jumpLinks = require("@s/movement/mesh_data/jump_links")()

			removelinks = require("@s/movement/mesh_data/remove_links")()

			pathNodes = require("@s/movement/mesh_data/path_nodes")()

			finishHandlers()

			require("@s/listeners/buffs")({
				buffs = live.buffs,
				state = live.state,
				setBuffs = function(value)
					buffs = value
				end,
				connections = connections,
				localPlayer = localPlayer,
			})

			pickBoostedField, maintainBoostQuick, maintainBoostNow = require("@s/features/boosted_fields")({
				buffs = live.buffs,
				cfg = live.cfg,
				gameApi = live.gameApi,
				inventory = live.inventory,
				logger = live.logger,
				monsterSpawners = live.monsterSpawners,
				secureCall = live.secureCall,
				state = live.state,
				availableFields = function()
					return availableFields
				end,
				toyUse = function()
					return toyUse
				end,
				findPath = findPath,
				getRootPart = getRootPart,
				goToField = goToField,
				mobCooldown = mobCooldown,
				setField = setField,
			})

			tokenFilter, watchLocalFX = require("@s/listeners/local_fx")({
				tracked = live.tracked,
				cfg = live.cfg,
				state = live.state,
				gameApi = live.gameApi,
				secureCall = live.secureCall,
				questData = function()
					return questData
				end,
				buffs = live.buffs,
				discord = discord,
				threads = threads,
				ReplicatedStorage = ReplicatedStorage,
				localPlayer = localPlayer,
				RunService = RunService,
				threadCount = function()
					return threadCount
				end,
				setThreadCount = function(value)
					threadCount = value
				end,
			})

			memoryMatch = require("@s/features/memory_match")(function()
				return gameApi
			end, function()
				return logger
			end, function()
				return secureCall
			end, RunService, gameGui)

			handleAmuletPopup, autoStarAmulet, autoMoonAmulet = require("@s/features/amulets/automation")({
				cfg = live.cfg,
				gameApi = live.gameApi,
				logger = live.logger,
				secureCall = live.secureCall,
				state = live.state,
				ui = function()
					return ui
				end,
				HttpService = HttpService,
				RunService = RunService,
				controls = controls,
				gameGui = gameGui,
				getUrl = getUrl,
				goTo = goTo,
				input = input,
				localPlayer = localPlayer,
			})

			skipDialog, closePopups = require("@s/features/dialogs")({
				buffs = live.buffs,
				secureCall = live.secureCall,
				ReplicatedStorage = ReplicatedStorage,
				RunService = RunService,
				gameGui = gameGui,
				getHumanoid = getHumanoid,
				handleAmuletPopup = handleAmuletPopup,
				input = input,
				localPlayer = localPlayer,
				memoryMatch = memoryMatch,
			})

			claimHive = require("@s/features/hive/claim")({
				cfg = live.cfg,
				state = live.state,
				RunService = RunService,
				goTo = goTo,
				input = input,
				localPlayer = localPlayer,
			})

			autoGiftedBasic, autoMutations, autoRoyalJelly = require("@s/features/hive/auto_bees")({
				cfg = live.cfg,
				state = live.state,
				ui = function()
					return ui
				end,
				gameApi = live.gameApi,
				inventory = live.inventory,
				logger = live.logger,
				secureCall = live.secureCall,
				RunService = RunService,
				controls = controls,
				distanceTo = distanceTo,
				goTo = goTo,
				localPlayer = localPlayer,
				locations = locations,
			})

			reportStatus = require("@s/integrations/discord/integration")({
				honeyStats = function()
					return honeyStats
				end,
				cfg = live.cfg,
				state = live.state,
				buffs = live.buffs,
				tracked = live.tracked,
				gameApi = live.gameApi,
				logger = live.logger,
				monsterSpawners = live.monsterSpawners,
				secureCall = live.secureCall,
				inventory = live.inventory,
				remoteData = function()
					return remoteData
				end,
				questData = function()
					return questData
				end,
				discord = discord,
				getUrl = getUrl,
				HttpService = HttpService,
				localPlayer = localPlayer,
				formatNumber = formatNumber,
				formatTime = formatTime,
				planterInfo = planterInfo,
				planterTimeLeft = planterTimeLeft,
				mobCooldown = mobCooldown,
				deepCopy = deepCopy,
				threads = threads,
				isPlanterItemConflict = isPlanterItemConflict,
				ReplicatedStorage = ReplicatedStorage,
			})

			do
				local stickerPrinter = require("@s/features/toys/sticker_printer")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					ui = function()
						return ui
					end,
					inventory = live.inventory,
					logger = live.logger,
					getTimer = getTimer,
					setTimer = setTimer,
					controls = controls,
					reportStatus = reportStatus,
					goTo = goTo,
					input = input,
				})

				useToyTimed = require("@s/features/toys/sticker_stacker")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					ui = function()
						return ui
					end,
					inventory = live.inventory,
					logger = live.logger,
					secureCall = live.secureCall,
					toyUse = function()
						return toyUse
					end,
					controls = controls,
					reportStatus = reportStatus,
					goTo = goTo,
				})

				local discardStickers = require("@s/features/toys/discard_stickers")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					ui = function()
						return ui
					end,
					inventory = live.inventory,
					logger = live.logger,
					secureCall = live.secureCall,
					controls = controls,
				})

				farmState = {}
				require("@s/farming/sprinklers")(farmState, {
					cfg = live.cfg,
					currentField = live.currentField,
					currentFieldName = function()
						return currentFieldName
					end,
					gameApi = live.gameApi,
					position = function()
						return position
					end,
					threadCount = function()
						return threadCount
					end,
					tracked = live.tracked,
					vector = function()
						return vector
					end,
					setThreadCount = function(value)
						threadCount = value
					end,
					connections = connections,
					disableJumpRequests = disableJumpRequests,
					getFieldAt = getFieldAt,
					getHumanoid = getHumanoid,
					getRootPart = getRootPart,
					localPlayer = localPlayer,
					walkTo = walkTo,
				})

				require("@s/features/quests/overlap")({
					cfg = live.cfg,
					currentField = live.currentField,
					tracked = live.tracked,
					distanceTo = distanceTo,
					getFieldAt = getFieldAt,
					localPlayer = localPlayer,
					questTasks = questTasks,
					threads = threads,
				})

				nextMoveTime = nil
				local touchedMarks = {}

				local buffNames
				tokenPriority, patterns, buffNames = require("@s/farming/data")()

				local pickLob = require("@s/farming/lobs/pick")(function()
					return cfg
				end, function()
					return tracked
				end, function()
					return currentField
				end, getHumanoid, getFieldAt, isPathClear, distanceTo, lobByIcon)

				local pickBaseTarget = require("@s/farming/select_target")({
					cfg = live.cfg,
					tracked = live.tracked,
					state = live.state,
					currentField = live.currentField,
					currentFieldName = function()
						return currentFieldName
					end,
					position = function()
						return position
					end,
					buffs = live.buffs,
					gameApi = live.gameApi,
					secureCall = live.secureCall,
					getFieldAt = getFieldAt,
					isPathClear = isPathClear,
					distanceTo = distanceTo,
					tokenPriority = tokenPriority,
					getRootPart = getRootPart,
					touchedMarks = touchedMarks,
					buffNames = buffNames,
					questTasks = questTasks,
					localPlayer = localPlayer,
					getHumanoid = getHumanoid,
					pickLob = pickLob,
				})

				pickTarget = require("@s/farming/priorities/select")({
					cfg = live.cfg,
					state = live.state,
					tracked = live.tracked,
					buffs = live.buffs,
					currentField = live.currentField,
					distanceTo = distanceTo,
					getFarmPriorities = getFarmPriorities,
					getFieldAt = getFieldAt,
					isPathClear = isPathClear,
					pickLob = pickLob,
					pickBaseTarget = pickBaseTarget,
					tokenPriority = tokenPriority,
				})

				collectObject, collectTarget = require("@s/farming/collector/targets")({
					buffs = live.buffs,
					cfg = live.cfg,
					collectObject = function()
						return collectObject
					end,
					currentField = live.currentField,
					logger = live.logger,
					pickTarget = function()
						return pickTarget
					end,
					position = function()
						return position
					end,
					state = live.state,
					tracked = live.tracked,
					vector = function()
						return vector
					end,
					RunService = RunService,
					distanceTo = distanceTo,
					findPath = findPath,
					getFieldAt = getFieldAt,
					getHumanoid = getHumanoid,
					getRootPart = getRootPart,
					isPathClear = isPathClear,
					touchedMarks = touchedMarks,
				})

				farmStep, walkPattern, farmFor = require("@s/farming/steps")({
					cfg = live.cfg,
					state = live.state,
					currentFieldName = function()
						return currentFieldName
					end,
					collectTarget = function()
						return collectTarget
					end,
					farmStep = function()
						return farmStep
					end,
					nextMoveTime = function()
						return nextMoveTime
					end,
					position = function()
						return position
					end,
					vector = function()
						return vector
					end,
					setNextMoveTime = function(value)
						nextMoveTime = value
					end,
					RunService = RunService,
					distanceTo = distanceTo,
					getHumanoid = getHumanoid,
					getRootPart = getRootPart,
					goToField = goToField,
					maintainBoostNow = maintainBoostNow,
					maintainBoostQuick = maintainBoostQuick,
					patterns = patterns,
					questTasks = questTasks,
					randomFieldPosition = randomFieldPosition,
					setField = setField,
					walkTo = walkTo,
				})

				setFacing = require("@s/farming/facing")({
					buffs = live.buffs,
					cfg = live.cfg,
					position = function()
						return position
					end,
					state = live.state,
					tracked = live.tracked,
					RunService = RunService,
					UserInputService = UserInputService,
					distanceTo = distanceTo,
					getFieldAt = getFieldAt,
					getRootPart = getRootPart,
					input = input,
					localPlayer = localPlayer,
					threads = threads,
				})

				equipAccessory, equipCollector = require("@s/features/equipment")({
					gameApi = live.gameApi,
					logger = live.logger,
					handlers = function()
						return handlers
					end,
					controls = controls,
					reportStatus = reportStatus,
					goTo = goTo,
					locations = locations,
					getHumanoid = getHumanoid,
					localPlayer = localPlayer,
				})

				getAggroMobs = require("@s/features/combat/aggro")({
					tracked = live.tracked,
					position = function()
						return position
					end,
					localPlayer = localPlayer,
					RunService = RunService,
					getFieldAt = getFieldAt,
					getRootPart = getRootPart,
					walkTo = walkTo,
					disableJumpRequests = disableJumpRequests,
					discord = discord,
					farmFor = farmFor,
				})

				local harvestPlanter, plantMonthly, pickPlanterField
				findPlanter, harvestPlanter, plantMonthly, pickPlanterField =
					require("@s/features/planters/operations")({
						availableFields = function()
							return availableFields
						end,
						cfg = live.cfg,
						findPlanter = function()
							return findPlanter
						end,
						gameApi = live.gameApi,
						inventory = live.inventory,
						logger = live.logger,
						position = function()
							return position
						end,
						secureCall = live.secureCall,
						tracked = live.tracked,
						ReplicatedStorage = ReplicatedStorage,
						RunService = RunService,
						discord = discord,
						farmFor = farmFor,
						goToField = goToField,
						input = input,
						planterInfo = planterInfo,
						reportStatus = reportStatus,
						setField = setField,
						walkTo = walkTo,
					})

				planterRewards = require("@s/features/planters/rewards")({
					cfg = live.cfg,
					tracked = live.tracked,
					inventory = live.inventory,
					buffs = live.buffs,
					gameApi = live.gameApi,
					secureCall = live.secureCall,
					ui = function()
						return ui
					end,
					HttpService = HttpService,
					availableFields = availableFields,
					controls = controls,
					findMatch = findMatch,
					findPlanter = findPlanter,
					harvestPlanter = harvestPlanter,
					isPlanterItemConflict = isPlanterItemConflict,
					localPlayer = localPlayer,
					pickPlanterField = pickPlanterField,
					plantMonthly = plantMonthly,
					planterInfo = planterInfo,
					saveConfig = saveConfig,
				})

				useItems = require("@s/features/materials/use_items")({
					buffs = live.buffs,
					cache = live.cache,
					cfg = live.cfg,
					inventory = live.inventory,
					logger = live.logger,
					state = live.state,
					saveConfig = saveConfig,
				})

				doAntChallenge = require("@s/features/combat/ant_challenge")({
					buffs = live.buffs,
					cfg = live.cfg,
					gameApi = live.gameApi,
					inventory = live.inventory,
					logger = live.logger,
					nextMoveTime = function()
						return nextMoveTime
					end,
					position = function()
						return position
					end,
					secureCall = live.secureCall,
					state = live.state,
					toyUse = function()
						return toyUse
					end,
					tracked = live.tracked,
					setNextMoveTime = function(value)
						nextMoveTime = value
					end,
					RunService = RunService,
					collectTarget = collectTarget,
					connections = connections,
					distanceTo = distanceTo,
					equipAccessory = equipAccessory,
					farmState = farmState,
					getFieldAt = getFieldAt,
					getHumanoid = getHumanoid,
					getRootPart = getRootPart,
					getTimer = getTimer,
					goTo = goTo,
					localPlayer = localPlayer,
					randomFieldPosition = randomFieldPosition,
					reportStatus = reportStatus,
					setField = setField,
					threads = threads,
					useItems = useItems,
				})

				windShrine = require("@s/features/toys/wind_shrine")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					inventory = live.inventory,
					logger = live.logger,
					secureCall = live.secureCall,
					farmFor = farmFor,
					getTimer = getTimer,
					goTo = goTo,
					reportStatus = reportStatus,
					setTimer = setTimer,
				})

				useBlender = require("@s/features/materials/blender")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					inventory = live.inventory,
					logger = live.logger,
					secureCall = live.secureCall,
					goTo = goTo,
					locations = locations,
					setTimer = setTimer,
				})

				local function nectarCondenser(label)
					local selectedCount = 0

					if cfg.toys.nectars then
						for k in pairs(cfg.toys.nectars) do
							selectedCount += 1
						end
					end

					if selectedCount ~= 0 then
						if
							not inventory.time.condenser
							or inventory.time.condenser == 0
							or inventory.time.condenser + 60 < os.clock()
						then
							inventory.time.condenser = os.clock()

							for k, nectarBuff in pairs(buffs.Nectar) do
								if
									nectarBuff.Size.Y.Scale > 0.5
									and not (
										not cfg.toys.nectars[k] or not inventory:Has({ [k .. " Vial"] = "lessthan10" })
									)
								then
									logger.log("Condensing", k, "Nectar")
									goTo(workspace.Toys[label].Platform.Position, label)

									if not input:pressActivateButton() then
										logger.warn("Failed to activate", label)
										inventory.time[k .. " Viallessthan10"] = os.clock()
										continue
									end

									local activateButton = gameGui.ActivateButton
									local now = os.clock()

									while
										activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255)
										and os.clock() - now < 8
									do
										RunService.Heartbeat:Wait()
									end

									if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
										inventory.time[k .. " Viallessthan10"] = os.clock()
										return
									end
									gameApi:Event("NectarCondenser", k)
									task.wait(0.5)
								end
							end
						end
					else
						controls["Auto Condenser"].Set(false)
						ui.Notify("Auto Nectar Condenser", "You must select at least one nectar")
					end
				end

				toyUse.messages = {
					["discover 3 mythic bee types"] = "Auto Meteor Shower",
					["discover 4 legendary bee types"] = "Auto Honeystorm",
					["discover 5 bee types"] = "Auto Wealth Clock",
					["discover 8 legendary bee types"] = "Auto Sprout Summoner",
					["an empty plate"] = "Auto Beesmas Feast",
					["the red bees are having trouble lighting the candles"] = "Auto Candles",
					["this gingerbread house is far from complete"] = "Auto Gingerbread House",
					["this art is missing something"] = "Auto Onett's Lid Art",
					["this strange thing is looking a little rusty"] = "Auto Samovar",
					["this mantle looks so barren without stockings on the hooks"] = "Auto Stockings",
					["the snow machine is missing some integral parts"] = "Auto Snow Machine",
					["this satellite dish isn't working"] = "Auto Gummy Beacon",
					["have 1 gifted bee"] = "Auto Royal Jelly Dispenser",
					["looks like you need a membership of some sort to play winter memory match"] = "Auto Winter Memory Match",
					["you need 100 snowflakes"] = "Auto Winter Memory Match",
					["is this unsightly scaffolding"] = "Auto Robo Party",
					["last year's snowbear is already complete"] = "Auto Snowbear",
					["earn 2 goo badges to use the glue dispenser"] = "Auto Glue Dispenser",
				}

				local toyContext = {
					buffs = live.buffs,
					cfg = live.cfg,
					equipAccessory = function()
						return equipAccessory
					end,
					farmFor = function()
						return farmFor
					end,
					farmStep = function()
						return farmStep
					end,
					gameApi = live.gameApi,
					goTo = function()
						return goTo
					end,
					goToField = function()
						return goToField
					end,
					handlers = function()
						return handlers
					end,
					inventory = live.inventory,
					logger = live.logger,
					memoryMatch = function()
						return memoryMatch
					end,
					monsterSpawners = live.monsterSpawners,
					pickTarget = function()
						return pickTarget
					end,
					reportStatus = function()
						return reportStatus
					end,
					secureCall = live.secureCall,
					setField = function()
						return setField
					end,
					state = live.state,
					tokenPriority = function()
						return tokenPriority
					end,
					toyUse = function()
						return toyUse
					end,
					tracked = live.tracked,
					useToyTimed = function()
						return useToyTimed
					end,
					windShrine = function()
						return windShrine
					end,
					Lighting = Lighting,
					RunService = RunService,
					controls = controls,
					discardStickers = discardStickers,
					distanceTo = distanceTo,
					findMatch = findMatch,
					gameGui = gameGui,
					getHumanoid = getHumanoid,
					getTimer = getTimer,
					input = input,
					localPlayer = localPlayer,
					mobCooldown = mobCooldown,
					nectarCondenser = nectarCondenser,
					setTimer = setTimer,
					stickerPrinter = stickerPrinter,
				}

				require("@s/features/toys/use_toy")(toyContext)
				useDispensers = require("@s/features/toys/dispensers")(toyContext)
			end

			do
				local instantConvert, getHiveBalloon
				instantConvert, bagPercent, getHiveBalloon = require("@s/features/conversion_helpers")({
					cache = live.cache,
					cfg = live.cfg,
					currentField = live.currentField,
					gameApi = live.gameApi,
					inventory = live.inventory,
					state = live.state,
					toyUse = function()
						return toyUse
					end,
					controls = controls,
					distanceTo = distanceTo,
					getFieldAt = getFieldAt,
					getRootPart = getRootPart,
					localPlayer = localPlayer,
				})

				shouldConvert, convertHoney = require("@s/features/conversion")({
					cfg = live.cfg,
					cache = live.cache,
					buffs = live.buffs,
					currentField = live.currentField,
					inventory = live.inventory,
					state = live.state,
					logger = live.logger,
					tracked = live.tracked,
					secureCall = live.secureCall,
					gameApi = live.gameApi,
					localPlayer = localPlayer,
					distanceTo = distanceTo,
					getHumanoid = getHumanoid,
					equipAccessory = equipAccessory,
					getFieldAt = getFieldAt,
					getRootPart = getRootPart,
					getHiveBalloon = getHiveBalloon,
					locations = locations,
					instantConvert = instantConvert,
					bagPercent = bagPercent,
					input = input,
					reportStatus = reportStatus,
					RunService = RunService,
					closePopups = closePopups,
					pickBoostedField = pickBoostedField,
					goTo = goTo,
					useItems = useItems,
					farmFor = farmFor,
				})
			end

			farmFireflies = require("@s/features/fireflies")({
				availableFields = function()
					return availableFields
				end,
				cfg = live.cfg,
				logger = live.logger,
				state = live.state,
				tracked = live.tracked,
				Lighting = Lighting,
				RunService = RunService,
				convertHoney = convertHoney,
				distanceTo = distanceTo,
				farmStep = farmStep,
				getAggroMobs = getAggroMobs,
				getFieldAt = getFieldAt,
				getHumanoid = getHumanoid,
				getTimer = getTimer,
				goToField = goToField,
				localPlayer = localPlayer,
				reportStatus = reportStatus,
				setField = setField,
				shouldConvert = shouldConvert,
				walkTo = walkTo,
			})
		end

		local findPuffshroom, farmPuffshroom = require("@s/features/puffshrooms")({
			cfg = live.cfg,
			tracked = live.tracked,
			buffs = live.buffs,
			logger = live.logger,
			monsterSpawners = live.monsterSpawners,
			RunService = RunService,
			availableFields = availableFields,
			distanceTo = distanceTo,
			getFieldAt = getFieldAt,
			getRootPart = getRootPart,
			mobCooldown = mobCooldown,
			shouldConvert = shouldConvert,
			setField = setField,
			localPlayer = localPlayer,
			equipAccessory = equipAccessory,
			goTo = goTo,
			walkTo = walkTo,
			farmState = farmState,
			getAggroMobs = getAggroMobs,
			input = input,
			reportStatus = reportStatus,
			farmStep = farmStep,
			convertHoney = convertHoney,
			farmFor = farmFor,
		})

		local destroyTotems = require("@s/features/stickbug_totems")({
			cfg = live.cfg,
			tracked = live.tracked,
			RunService = RunService,
			availableFields = availableFields,
			getFieldAt = getFieldAt,
			getHumanoid = getHumanoid,
			setField = setField,
			shouldConvert = shouldConvert,
			goToField = goToField,
			getAggroMobs = getAggroMobs,
			farmState = farmState,
			input = input,
			farmStep = farmStep,
			handleMondoChick = function(...)
				return handleMondoChick(...)
			end,
			convertHoney = convertHoney,
		})

		local autofarmLoop

		do
			local findSprout, farmSprouts = require("@s/features/sprouts")({
				cfg = live.cfg,
				inventory = live.inventory,
				logger = live.logger,
				monsterSpawners = live.monsterSpawners,
				tracked = live.tracked,
				Lighting = Lighting,
				RunService = RunService,
				availableFields = availableFields,
				controls = controls,
				convertHoney = convertHoney,
				discord = discord,
				farmState = farmState,
				farmStep = farmStep,
				getAggroMobs = getAggroMobs,
				getFieldAt = getFieldAt,
				getRootPart = getRootPart,
				goToField = goToField,
				mobCooldown = mobCooldown,
				reportStatus = reportStatus,
				saveConfig = saveConfig,
				setField = setField,
				shouldConvert = shouldConvert,
			})

			local killCommando

			killCommando = require("@s/features/combat/commando")({
				cfg = live.cfg,
				logger = live.logger,
				monsterSpawners = live.monsterSpawners,
				position = function()
					return position
				end,
				state = live.state,
				toyUse = function()
					return toyUse
				end,
				tracked = live.tracked,
				vector = function()
					return vector
				end,
				setCurrentFieldName = function(value)
					currentFieldName = value
				end,
				setPosition = function(value)
					position = value
				end,
				setVector = function(value)
					vector = value
				end,
				RunService = RunService,
				discord = discord,
				distanceTo = distanceTo,
				equipAccessory = equipAccessory,
				farmStep = farmStep,
				getHumanoid = getHumanoid,
				getRootPart = getRootPart,
				goTo = goTo,
				localPlayer = localPlayer,
				mobCooldown = mobCooldown,
				reportStatus = reportStatus,
				useItems = useItems,
			})

			local killMondo = require("@s/features/combat/mondo")({
				cfg = live.cfg,
				currentField = live.currentField,
				logger = live.logger,
				position = function()
					return position
				end,
				tracked = live.tracked,
				vector = function()
					return vector
				end,
				RunService = RunService,
				discord = discord,
				equipAccessory = equipAccessory,
				farmState = farmState,
				farmStep = farmStep,
				getFieldAt = getFieldAt,
				getRootPart = getRootPart,
				goTo = goTo,
				goToField = goToField,
				input = input,
				localPlayer = localPlayer,
				reportStatus = reportStatus,
				setField = setField,
				useItems = useItems,
			})

			local killStumpSnail = require("@s/features/combat/stump_snail")({
				cfg = live.cfg,
				monsterSpawners = live.monsterSpawners,
				state = live.state,
				tracked = live.tracked,
				equipAccessory = equipAccessory,
				farmState = farmState,
				farmStep = farmStep,
				findPuffshroom = findPuffshroom,
				findSprout = findSprout,
				goToField = goToField,
				input = input,
				localPlayer = localPlayer,
				mobCooldown = mobCooldown,
				setField = setField,
				useItems = useItems,
			})

			local runCombatTasks, runMobTasks, runAutoQuest

			do
				local hasWindyBeeOrCloud = require("@s/features/combat/windy_tracking")({
					cfg = live.cfg,
					tracked = live.tracked,
					getFieldAt = getFieldAt,
				})

				runCombatTasks = require("@s/features/combat/tasks")({
					cfg = live.cfg,
					tracked = live.tracked,
					toyUse = function()
						return toyUse
					end,
					logger = live.logger,
					state = live.state,
					monsterSpawners = live.monsterSpawners,
					buffs = live.buffs,
					vector = function()
						return vector
					end,
					nextMoveTime = function()
						return nextMoveTime
					end,
					setNextMoveTime = function(value)
						nextMoveTime = value
					end,
					RunService = RunService,
					walkTo = walkTo,
					getHumanoid = getHumanoid,
					localPlayer = localPlayer,
					farmStep = farmStep,
					goToField = goToField,
					reportStatus = reportStatus,
					discord = discord,
					distanceTo = distanceTo,
					mobCooldown = mobCooldown,
					equipAccessory = equipAccessory,
					goTo = goTo,
					setField = setField,
					getFieldAt = getFieldAt,
					hasWindyBeeOrCloud = hasWindyBeeOrCloud,
					getRootPart = getRootPart,
					useItems = useItems,
					availableFields = availableFields,
					threads = threads,
					collectTarget = collectTarget,
					destroyTotems = destroyTotems,
					randomFieldPosition = randomFieldPosition,
					killCommando = killCommando,
					doAntChallenge = doAntChallenge,
					killMondo = killMondo,
					disableJumpRequests = disableJumpRequests,
					tokenPriority = tokenPriority,
				})

				local fightFieldMobs = require("@s/features/combat/field_mobs")({
					availableFields = function()
						return availableFields
					end,
					currentField = live.currentField,
					logger = live.logger,
					monsterSpawners = live.monsterSpawners,
					tracked = live.tracked,
					RunService = RunService,
					disableJumpRequests = disableJumpRequests,
					discord = discord,
					farmFor = farmFor,
					getFieldAt = getFieldAt,
					getRootPart = getRootPart,
					goToField = goToField,
					mobCooldown = mobCooldown,
					reportStatus = reportStatus,
					setField = setField,
					setTimer = setTimer,
					threads = threads,
					walkTo = walkTo,
				})

				runMobTasks = require("@s/features/combat/mobs")(function()
					return cfg
				end, function()
					return state
				end, findPuffshroom, findSprout, fightFieldMobs)

				questData = require("@s/features/quests/data")(function()
					return logger
				end)

				local claimNpcQuest = require("@s/features/quests/claim_npc")({
					cfg = live.cfg,
					gameApi = live.gameApi,
					logger = live.logger,
					questData = function()
						return questData
					end,
					secureCall = live.secureCall,
					RunService = RunService,
					discord = discord,
					gameGui = gameGui,
					goTo = goTo,
					localPlayer = localPlayer,
					skipDialog = skipDialog,
				})

				runAutoQuest = require("@s/features/quests/auto_quest")({
					questData = function()
						return questData
					end,
					state = live.state,
					gameApi = live.gameApi,
					cfg = live.cfg,
					monsterSpawners = live.monsterSpawners,
					secureCall = live.secureCall,
					inventory = live.inventory,
					logger = live.logger,
					cache = live.cache,
					toyUse = function()
						return toyUse
					end,
					tracked = live.tracked,
					buffs = live.buffs,
					handlers = function()
						return handlers
					end,
					localPlayer = localPlayer,
					mobCooldown = mobCooldown,
					input = input,
					fightFieldMobs = fightFieldMobs,
					setField = setField,
					availableFields = availableFields,
					goTo = goTo,
					saveConfig = saveConfig,
					UserInputService = UserInputService,
					getAggroMobs = getAggroMobs,
					reportStatus = reportStatus,
					farmStep = farmStep,
					getTimer = getTimer,
					locations = locations,
					findMatch = findMatch,
					distanceTo = distanceTo,
					getFieldAt = getFieldAt,
					RunService = RunService,
					goToField = goToField,
					walkTo = walkTo,
					getRootPart = getRootPart,
					claimNpcQuest = claimNpcQuest,
					farmPuffshroom = farmPuffshroom,
					Lighting = Lighting,
					getHumanoid = getHumanoid,
					controls = controls,
					doAntChallenge = doAntChallenge,
					killStumpSnail = killStumpSnail,
					setTimer = setTimer,
					windShrine = windShrine,
					useBlender = useBlender,
				})
			end

			local rbc = require("@s/features/rbc/challenge")({
				cfg = live.cfg,
				currentField = live.currentField,
				logger = live.logger,
				tracked = live.tracked,
				ReplicatedStorage = ReplicatedStorage,
				RunService = RunService,
				availableFields = availableFields,
				distanceTo = distanceTo,
				equipAccessory = equipAccessory,
				equipCollector = equipCollector,
				farmState = farmState,
				farmStep = farmStep,
				findMatch = findMatch,
				getAggroMobs = getAggroMobs,
				getFieldAt = getFieldAt,
				getHumanoid = getHumanoid,
				goToField = goToField,
				input = input,
				killMondo = killMondo,
				localPlayer = localPlayer,
				locations = locations,
				reportStatus = reportStatus,
				setField = setField,
				tokenPriority = tokenPriority,
				useItems = useItems,
			})

			local rbcAmuletCheck

			rbcAmuletCheck = require("@s/features/rbc/amulet_check")({
				cfg = live.cfg,
				inventory = live.inventory,
				toyUse = function()
					return toyUse
				end,
				buffs = live.buffs,
				tracked = live.tracked,
				gameApi = live.gameApi,
				state = live.state,
				logger = live.logger,
				ui = function()
					return ui
				end,
				monsterSpawners = live.monsterSpawners,
				secureCall = live.secureCall,
				currentField = live.currentField,
				rbc = rbc,
				findMatch = findMatch,
				RunService = RunService,
				getFieldAt = getFieldAt,
				localPlayer = localPlayer,
				input = input,
				controls = controls,
				convertHoney = convertHoney,
				shouldConvert = shouldConvert,
				farmState = farmState,
				mobCooldown = mobCooldown,
				useItems = useItems,
				farmStep = farmStep,
				handleAmuletPopup = handleAmuletPopup,
				getHumanoid = getHumanoid,
				useToyTimed = useToyTimed,
				questData = questData,
				availableFields = availableFields,
				distanceTo = distanceTo,
				reportStatus = reportStatus,
				setField = setField,
				goToField = goToField,
				getAggroMobs = getAggroMobs,
				Lighting = Lighting,
				goTo = goTo,
				bagPercent = bagPercent,
				equipAccessory = equipAccessory,
				equipCollector = equipCollector,
				locations = locations,
				killMondo = killMondo,
				ReplicatedStorage = ReplicatedStorage,
				runCombatTasks = runCombatTasks,
				farmPuffshroom = farmPuffshroom,
				farmFireflies = farmFireflies,
				farmSprouts = farmSprouts,
				runMobTasks = runMobTasks,
				planterRewards = planterRewards,
				useDispensers = useDispensers,
				gameGui = gameGui,
				skipDialog = skipDialog,
			})

			local doRoboParty = require("@s/features/combat/robo_party")({
				availableFields = function()
					return availableFields
				end,
				cfg = live.cfg,
				logger = live.logger,
				toyUse = function()
					return toyUse
				end,
				tracked = live.tracked,
				RunService = RunService,
				distanceTo = distanceTo,
				equipAccessory = equipAccessory,
				farmState = farmState,
				farmStep = farmStep,
				getFieldAt = getFieldAt,
				goToField = goToField,
				killMondo = killMondo,
				localPlayer = localPlayer,
				reportStatus = reportStatus,
				setField = setField,
				useItems = useItems,
			})

			remoteData = require("@s/features/progression/init")({
				cfg = live.cfg,
				gameApi = live.gameApi,
				handlers = function()
					return handlers
				end,
				inventory = live.inventory,
				logger = live.logger,
				monsterSpawners = live.monsterSpawners,
				remoteData = function()
					return remoteData
				end,
				secureCall = live.secureCall,
				state = live.state,
				ReplicatedStorage = ReplicatedStorage,
				RunService = RunService,
				availableFields = availableFields,
				claimHive = claimHive,
				controls = controls,
				discord = discord,
				distanceTo = distanceTo,
				formatNumber = formatNumber,
				gameGui = gameGui,
				getHumanoid = getHumanoid,
				getTimer = getTimer,
				goTo = goTo,
				input = input,
				localPlayer = localPlayer,
				locations = locations,
				mobCooldown = mobCooldown,
				saveConfig = saveConfig,
				updateAvailableFields = updateAvailableFields,
				useBlender = useBlender,
			})

			local runFarmTasks = require("@s/tasks/farm_loop")({
				cfg = live.cfg,
				state = live.state,
				tracked = live.tracked,
				position = function()
					return position
				end,
				gameApi = live.gameApi,
				currentFieldName = function()
					return currentFieldName
				end,
				buffs = live.buffs,
				toyUse = function()
					return toyUse
				end,
				secureCall = live.secureCall,
				logger = live.logger,
				remoteData = function()
					return remoteData
				end,
				vector = function()
					return vector
				end,
				monsterSpawners = live.monsterSpawners,
				currentField = live.currentField,
				ui = function()
					return ui
				end,
				setField = setField,
				getRootPart = getRootPart,
				farmStep = farmStep,
				availableFields = availableFields,
				RunService = RunService,
				getFieldAt = getFieldAt,
				findMeteor = findMeteor,
				reportStatus = reportStatus,
				goToField = goToField,
				getAggroMobs = getAggroMobs,
				distanceTo = distanceTo,
				pickBoostedField = pickBoostedField,
				Lighting = Lighting,
				shouldConvert = shouldConvert,
				killStumpSnail = killStumpSnail,
				runAutoQuest = runAutoQuest,
				farmState = farmState,
				doRoboParty = doRoboParty,
				collectObject = function()
					return collectObject
				end,
				farmPuffshroom = farmPuffshroom,
				farmFireflies = farmFireflies,
				farmSprouts = farmSprouts,
				runMobTasks = runMobTasks,
				planterRewards = planterRewards,
				useDispensers = useDispensers,
				localPlayer = localPlayer,
				equipAccessory = equipAccessory,
				controls = controls,
				findPlanter = findPlanter,
				mobCooldown = mobCooldown,
				farmFor = farmFor,
				useItems = useItems,
				input = input,
				walkPattern = walkPattern,
				convertHoney = convertHoney,
			})

			autofarmLoop = function()
				while RunService.Heartbeat:Wait() do
					if not state.stop then
						if getHumanoid().Health == 0 then
							localPlayer.CharacterAdded:Wait()
							task.wait(1)
							state.stopface = nil
						else
							state.stopface = nil
						end

						local n, O = pcall(function()
							if cfg.rbc.enabled then
								state.rbcTask = coroutine.running()
								rbcAmuletCheck()
								state.rbcTask = nil
							end

							pickBoostedField(nil, true)
							closePopups()
							runCombatTasks()
							runFarmTasks()
						end)
						state.rbcTask = nil

						if not n and O ~= "return" and not string.find(O, "invalid key to 'next'", 1, true) then
							task.wait()
							logger.warn(O)
							task.wait(1)
						end
					end
				end
			end
		end

		ScreenGui.Destroying:Connect(function()
			drawRoute.Clear()
			local character = localPlayer.Character
			if character and character:FindFirstChild("Humanoid") and character:FindFirstChild("HumanoidRootPart") then
				stopMovement()
			end
			connections:CancelAll()
			threads:CancelAll()

			for k in pairs(tokenFilter.list) do
				restorefunction(k)
			end

			for _, uiPart in pairs(uiParts) do
				uiPart:Destroy()
			end

			if state.platform then
				state.platform:Destroy()
			end

			monsterSpawners = nil
			inventory = nil
			gameApi = nil
			buffs = nil
			tracked = nil
			cfg = nil
			state = nil
			toyUse = nil
			pathNodes = nil
			pathLinks = nil
			cannonLinks = nil
			jumpLinks = nil
			handlers = nil
			ui = nil
			logger = nil
			mobileToggleButton = nil
			if _G.atlas == ScreenGui then
				_G.atlas = nil
			end
			cleanupFinished = true
		end)

		connections:Add(
			"robloxmenu",
			getService("GuiService").MenuOpened:Connect(function()
				ScreenGui.Enabled = false
			end)
		)

		connections:Add(
			"robloxmenu2",
			getService("GuiService").MenuClosed:Connect(function()
				ScreenGui.Enabled = true
			end)
		)

		do
			local function onMacrowareAdded(descendant)
				if descendant.Name == "Macroware" then
					collectObject = nil
					ScreenGui:Destroy()
				end
			end

			local CoreGui = getService("CoreGui")
			connections:Add("scripts", CoreGui.DescendantAdded:Connect(onMacrowareAdded))
			local guiParents = { CoreGui }

			if gethui then
				local hui = gethui()
				table.insert(guiParents, hui)
				connections:Add("scripts2", hui.ChildAdded:Connect(onMacrowareAdded))
			end

			for _, guiParent in ipairs(guiParents) do
				if guiParent:FindFirstChild("Macroware") then
					collectObject = nil
					ScreenGui:Destroy()
				end
			end
		end

		coroutine.running()

		connections:Add(
			"antiafk",
			localPlayer.Idled:Connect(function()
				VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				task.wait(1)
				VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			end)
		)

		threads:Add("antistuck", function()
			local position2 = nil

			while task.wait(60) do
				if
					not cfg.autofarm.enabled
					or not (
						not state.stop
						and not not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)
						and not getFieldAt(getRootPart().Position)
						and (not cfg.combat.killcrab or not not (distanceTo(Vector3.new(-258, 106, 483)) > 30))
						and (not cfg.combat.killcommando or not not (distanceTo(Vector3.new(530, 68, 160)) > 50))
						and (not cfg.toys.windshrine and not cfg.combat.donatevials and not cfg.autoquest.windshrine or not not (distanceTo(
							workspace.NPCs["Wind Shrine"].Platform.Position
						) > 15))
						and (not cfg.toys.enabled or not gameGui.MinigameLayer.Visible)
						and (not cfg.combat.commandohelp or not not (distanceTo(Vector3.new(470, 49, 165)) > 15))
					)
				then
					position2 = nil
				elseif not position2 or not (distanceTo(position2) < 8) then
					position2 = getRootPart().Position
				else
					logger.warn("Character is stuck, resetting")
					getHumanoid().Health = 0
					position2 = nil

					if threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
						stopMovement()

						if not state.stop and not (not cfg.autofarm.enabled or threads:Get("Autofarm")) then
							threads:Add("Autofarm", autofarmLoop)
						end
					end
				end
			end
		end)

		require("@s/ui/schema/home")(
			controls,
			threads,
			localPlayer,
			formatTime,
			formatNumber,
			autofarmLoop,
			stopMovement,
			function()
				return state
			end,
			function()
				return cfg
			end,
			function()
				return ui
			end,
			function()
				return honeyStats
			end
		)

		logger.log("Started")

		require("@s/core/config/load")({
			cfg = live.cfg,
			state = live.state,
			ui = function()
				return ui
			end,
			setCache = function(value)
				cache = value
			end,
			selectedConfig = selectedConfig,
			selectedConfigName = selectedConfigName,
			HttpService = HttpService,
			localPlayer = localPlayer,
			mergeTable = mergeTable,
			planterInfo = planterInfo,
			saveConfig = saveConfig,
		})

		local setupAttempts = 0

		while
			not (
				not (setupAttempts < 5)
				or not (not pcall(gameApi.SetupSecureCall) or not pcall(gameApi.Setup, gameApi))
			)
		do
			task.wait(0.1)
			setupAttempts += 1
		end

		if setupAttempts == 5 then
			local StarterGui = getService("StarterGui")
			return StarterGui:SetCore(
				"SendNotification",
				{ Title = "Warning", Text = "Your executor is not supported.", Duration = 10 }
			)
		end

		do
			local playerStats = gameApi:Cache()
			local userId = playerStats.UserId
			local loadTime = playerStats.LoadTime
			if
				not userId
				or tonumber(tostring(userId)) ~= userId
				or not (
					not (userId <= 0)
					and not (
						not loadTime
						or tonumber(tostring(loadTime)) ~= loadTime
						or not (
							not (loadTime < 1.7e9)
							and not (
								loadTime > 2e9
								or not (
									not isfunctionhooked(os.time)
									and not isfunctionhooked(os.date)
									and not isfunctionhooked(gameApi.ClientStatCache.Get)
								)
							)
						)
					)
				)
			then
				return
			end
			if localPlayer.UserId and localPlayer.UserId > 0 and userId == localPlayer.UserId then
				local userId2 = localPlayer.UserId

				if tonumber(tostring(localPlayer.UserId)) == userId2 then
					local totals = playerStats.Totals
					local honeyStarted = totals and type(totals.Honey) == "number"
					if honeyStarted then
						honeyStats.start(totals.Honey, totals.ChallengeHoney or 0, state.start)
					end
					threads:Add("Honey Stats", function()
						setthreadidentity(5)
						while task.wait(1) do
							local current = gameApi.ClientStatCache.Get(nil, "Totals")
							if current and type(current.Honey) == "number" then
								if honeyStarted then
									honeyStats.sample(current.Honey, current.ChallengeHoney or 0, os.clock())
								else
									honeyStats.start(current.Honey, current.ChallengeHoney or 0, state.start)
									honeyStarted = true
								end
							end
						end
					end)

					if not cache.Materials then
						cache.Materials = {}
					end

					if not state.beesmas then
						cfg.autoquest.beebear = false
						cfg.autoquest.gummybear = false
						cfg.autoquest.stickbug = false
						cfg.autoquest.xmas = false
						cfg.beesmas = {}
						saveConfig()
					end

					claimHive()
					if not cfg then
						return
					end
					updateAvailableFields()
					local waypoints = require("@s/features/dev/waypoints")({
						controls = controls,
						threads = threads,
						state = live.state,
						logger = live.logger,
						goTo = goTo,
						stopMovement = stopMovement,
					})

					require("@s/ui/schema/farming")({
						cfg = live.cfg,
						state = live.state,
						tracked = live.tracked,
						gameApi = live.gameApi,
						ui = function()
							return ui
						end,
						secureCall = live.secureCall,
						HttpService = HttpService,
						RunService = RunService,
						autofarmLoop = autofarmLoop,
						availableFields = availableFields,
						connections = connections,
						controls = controls,
						patterns = patterns,
						questTasks = questTasks,
						saveConfig = saveConfig,
						setFacing = setFacing,
						stopMovement = stopMovement,
						stopWaypoint = waypoints.stop,
						threads = threads,
						tokenPriority = tokenPriority,
						watchBalloons = watchBalloons,
						watchBlooms = watchBlooms,
						watchClouds = watchClouds,
						watchDupedTokens = watchDupedTokens,
						watchFlames = watchFlames,
						watchFlowers = watchFlowers,
						watchLocalFX = watchLocalFX,
						watchNpcBees = watchNpcBees,
						watchStations = watchStations,
					})

					require("@s/ui/schema/combat")({
						controls = controls,
						threads = threads,
						mobCooldown = mobCooldown,
						watchNpcBees = watchNpcBees,
						watchClouds = watchClouds,
						watchRbcMobs = watchRbcMobs,
						state = live.state,
						tracked = live.tracked,
						monsterSpawners = live.monsterSpawners,
					})

					require("@s/ui/schema/quests")({
						controls = controls,
						state = live.state,
						watchFlowers = watchFlowers,
						watchDupedTokens = watchDupedTokens,
						watchAlerts = watchAlerts,
					})

					require("@s/ui/schema/planters")({
						controls = controls,
						cfg = live.cfg,
						tracked = live.tracked,
						logger = live.logger,
						threads = threads,
						planterInfo = planterInfo,
						availableFields = availableFields,
						planterTimeLeft = planterTimeLeft,
					})

					require("@s/ui/schema/toys")({
						cfg = live.cfg,
						state = live.state,
						tracked = live.tracked,
						gameApi = live.gameApi,
						ui = function()
							return ui
						end,
						inventory = live.inventory,
						toyUse = function()
							return toyUse
						end,
						remoteData = function()
							return remoteData
						end,
						secureCall = live.secureCall,
						setCache = function(value)
							cache = value
						end,
						HttpService = HttpService,
						ReplicatedStorage = ReplicatedStorage,
						controls = controls,
						availableFields = availableFields,
						connections = connections,
						threads = threads,
						tokenFilter = tokenFilter,
						saveConfig = saveConfig,
						stopMovement = stopMovement,
						autoGiftedBasic = autoGiftedBasic,
						autoMoonAmulet = autoMoonAmulet,
						autoMutations = autoMutations,
						autoRoyalJelly = autoRoyalJelly,
						autoStarAmulet = autoStarAmulet,
						formatNumber = formatNumber,
						memoryMatch = memoryMatch,
						watchAlerts = watchAlerts,
					})

					require("@s/ui/schema/rbc")({
						cfg = live.cfg,
						state = live.state,
						ui = function()
							return ui
						end,
						controls = controls,
						watchRbcMobs = watchRbcMobs,
						watchLocalFX = watchLocalFX,
					})

					require("@s/ui/schema/webhook")({
						cfg = live.cfg,
						inventory = live.inventory,
						state = live.state,
						ui = function()
							return ui
						end,
						gameApi = live.gameApi,
						secureCall = live.secureCall,
						controls = controls,
						discord = discord,
						threads = threads,
						watchAlerts = watchAlerts,
						saveConfig = saveConfig,
						tokenFilter = tokenFilter,
						nextThreadId = function()
							threadCount += 1
							return threadCount
						end,
					})

					require("@s/ui/schema/config")({
						cfg = live.cfg,
						state = live.state,
						ui = function()
							return ui
						end,
						cleanupFinished = function()
							return cleanupFinished
						end,
						controls = controls,
						setCannonPaths = setCannonPaths,
						setJumpPaths = setJumpPaths,
						HttpService = HttpService,
						localPlayer = localPlayer,
						RunService = RunService,
						ScreenGui = ScreenGui,
						executorIdentity = executorIdentity,
						runRatlas = runRatlas,
						notifyRatlasError = notifyRatlasError,
						getUrl = getUrl,
					})

					require("@s/ui/schema/debug")({
						cfg = live.cfg,
						state = live.state,
						tracked = live.tracked,
						ui = function()
							return ui
						end,
						logger = live.logger,
						gameApi = live.gameApi,
						pathNodes = function()
							return pathNodes
						end,
						pathLinks = function()
							return pathLinks
						end,
						controls = controls,
						connections = connections,
						tokenFilter = tokenFilter,
						saveConfig = saveConfig,
						watchLocalFX = watchLocalFX,
						ScreenGui = ScreenGui,
						localPlayer = localPlayer,
						RunService = RunService,
						ReplicatedStorage = ReplicatedStorage,
						Lighting = Lighting,
						nextThreadId = function()
							threadCount += 1
							return threadCount
						end,
					})

					require("@s/ui/schema/dev")({
						controls = controls,
						drawRoute = drawRoute,
						StarterGui = getService("StarterGui"),
						TeleportService = TeleportService,
						localPlayer = localPlayer,
						getRootPart = getRootPart,
						ui = function()
							return ui
						end,
						waypoints = waypoints,
					})

					return true
				end
			end
		end
	end)
	_G.loading = nil

	if not ok then
		notifyRatlasError("Failed to start: " .. tostring(result))
	elseif selectedConfig and result ~= true then
		notifyRatlasError("Failed to load the selected config")
	end
end

runRatlas()
