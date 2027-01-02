return function(context)
	do
		local TextService = context.getService("TextService")

		if context.ScreenGui:FindFirstChild("Console") then
			context.ScreenGui.Console:Destroy()
		end

		context.logger().visible = false
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Console"
		Frame8.Active = true
		Frame8.BackgroundColor3 = context.color_
		Frame8.BackgroundTransparency = 0.05
		Frame8.BorderSizePixel = 0
		Frame8.ClipsDescendants = true
		Frame8.Position = UDim2.new(0, context.isDesktop and 775 or 475, 0, 100)
		Frame8.Size = UDim2.new(0, context.vector24().X, 0, context.vector24().Y)
		Frame8.Visible = false
		Frame8.Parent = context.ScreenGui
		local ScrollingFrame = Instance.new("ScrollingFrame")
		ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.XY
		ScrollingFrame.BackgroundTransparency = 1
		ScrollingFrame.BorderSizePixel = 0
		ScrollingFrame.CanvasSize = UDim2.new()
		ScrollingFrame.ElasticBehavior = Enum.ElasticBehavior.Never
		ScrollingFrame.ScrollBarThickness = 6
		ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.XY
		ScrollingFrame.Position = UDim2.new(0, 5, 0, 30)
		ScrollingFrame.Size = UDim2.new(1, -10, 1, -35)
		ScrollingFrame.Parent = Frame8
		local UIListLayout3 = Instance.new("UIListLayout")
		UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout3.Padding = UDim.new(0, 4)
		UIListLayout3.Parent = ScrollingFrame
		local Frame9 = Instance.new("Frame")
		Frame9.Name = "Resize"
		Frame9.BackgroundTransparency = 1
		Frame9.BorderSizePixel = 0
		Frame9.Position = UDim2.new(1, -20, 1, -20)
		Frame9.Size = UDim2.new(0, 20, 0, 20)
		Frame9.Parent = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.CornerRadius = UDim.new(0, 5)
		UICorner5.Parent = Frame8

		Frame9.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not context.dragState() then
					context.setDragState({})
				end

				context.dragState()[Frame8] = "resize2"
			end
		end)

		local clone = context.uiParts.bar:Clone()
		local indicator = clone.Indicator
		clone.Title.Text = "Ratlas Console"
		clone.Parent = Frame8

		clone.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not context.dragState() then
					context.setDragState({})
				end

				context.dragState()[Frame8] = { n.Position, Frame8.Position }
			end
		end)

		indicator.MouseButton1Click:Connect(function()
			context.setVisible(not context.visible())
			clone.Frame.Visible = context.visible()
			context.TweenService
				:Create(Frame8, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
					Size = context.visible() and UDim2.new(0, context.vector24().X, 0, context.vector24().Y)
						or UDim2.new(0, context.vector24().X, 0, 25),
				})
				:Play()
			context.TweenService
				:Create(
					indicator,
					TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ Rotation = context.visible() and 90 or 180 }
				)
				:Play()
		end)

		context.logger().toggle = function(visible2)
			context.logger().visible = visible2
			Frame8.Visible = visible2
		end

		context.logger().size = function()
			return Frame8.AbsoluteSize, Frame8.AbsolutePosition
		end

		local now = os.clock()
		local pendingLogs = {}
		local consoleLines = {}
		local consoleLabels = {}

		context.logger().print = function(level, textColor3, ...)
			local args = { ... }
			local message

			if level ~= "Table" then
				for i = 1, #args do
					args[i] = tostring(args[i])
				end

				message = table.concat(args, " ")
			else
				local formattedArgs = table.create(#args)

				for i = 1, #args do
					local argValue = args[i]

					if type(argValue) ~= "table" then
						argValue = { argValue }
					end

					formattedArgs[i] = context.serializeTable(argValue)
				end

				message = table.concat(formattedArgs, "\n")
			end

			local prefix = "[" .. os.date("%X") .. "] [" .. level .. "] "
			local atBottom = ScrollingFrame.CanvasPosition.Y
				>= ScrollingFrame.AbsoluteCanvasSize.Y - ScrollingFrame.AbsoluteWindowSize.Y - 5

			for match in string.gmatch(message, "([^\n]+)") do
				local text = prefix .. match
				local textSize = TextService:GetTextSize(text, 14, Enum.Font.Ubuntu, Vector2.new(math.huge, 0))
				prefix = ""
				local TextLabel3 = Instance.new("TextLabel")
				TextLabel3.BackgroundTransparency = 1
				TextLabel3.Font = Enum.Font.Ubuntu
				TextLabel3.Text = text
				TextLabel3.TextSize = 14
				TextLabel3.TextColor3 = textColor3
				TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
				TextLabel3.Size = UDim2.new(0, textSize.X, 0, 15)
				TextLabel3.Parent = ScrollingFrame
				table.insert(consoleLabels, TextLabel3)

				if
					not context.state().disconnect
					and not (not context.cfg().webhook.dashboard or context.cfg().webhook.key == "")
				then
					local insert = table.insert
					local v77 = pendingLogs
					local logEntry = {}
					local timestamp = DateTime.now()

					do
						local values = table.pack(match, level, timestamp:ToIsoDate())
						table.move(values, 1, values.n, 1, logEntry)
					end

					insert(v77, logEntry)

					if not now or os.clock() - now >= 40 then
						local batch = table.clone(pendingLogs)
						table.clear(pendingLogs)
						now = os.clock()
						local payloadLogs = {}

						for _, batchEntry in ipairs(batch) do
							table.insert(payloadLogs, {
								timestamp = batchEntry[3],
								log_level = batchEntry[2] == "Warn" and "warning"
									or batchEntry[2] == "Error" and "error"
									or "info",
								content = batchEntry[1],
							})
						end

						context.setThreadCount(context.threadCount() + 1)

						context.threads:Add(context.threadCount(), function()
							httprequest({
								Headers = {
									["Content-Type"] = "application/json",
									["X-API-Key"] = context.cfg().webhook.key,
								},
								Method = "POST",
								Url = "https://api.gumtune.net/logs/batch_new",
								Body = context.HttpService:JSONEncode({
									roblox_account_id = tostring(context.localPlayer.UserId),
									logs = payloadLogs,
								}),
							}, "Failed to send logs to dashboard:")
						end)
					end
				end

				if #consoleLabels > 30 then
					local oldestLabel = table.remove(consoleLabels, 1)

					if
						not context.state().disconnect
						and not (
							not context.cfg().webhook.enabled
							or not context.cfg().webhook.console
							or context.cfg().webhook.url == ""
						)
					then
						table.insert(consoleLines, oldestLabel.Text)

						if #consoleLines >= 20 then
							local linesCopy = table.clone(consoleLines)
							table.clear(consoleLines)
							context.setThreadCount(context.threadCount() + 1)

							context.threads:Add(context.threadCount(), function()
								context.discord.Send(
									"Ratlas Console",
									"```" .. table.concat(linesCopy, "\n") .. "```",
									true
								)
							end)
						end
					end

					oldestLabel:Destroy()
				end
			end

			if atBottom then
				ScrollingFrame.CanvasPosition = Vector2.new(0, ScrollingFrame.AbsoluteCanvasSize.Y)
			end
		end
	end

	context.logger().log = function(...)
		context.logger().print("Info", Color3.fromRGB(255, 255, 255), ...)
	end

	context.logger().debug = function(...)
		context.logger().print("Debug", Color3.fromRGB(255, 255, 255), ...)
	end

	context.logger().warn = function(...)
		context.logger().print("Warn", Color3.fromRGB(255, 230, 30), ...)
	end

	context.logger().error = function(...)
		context.logger().print("Error", Color3.fromRGB(255, 0, 0), ...)
	end

	context.logger().table = function(...)
		context.logger().print("Table", Color3.fromRGB(255, 255, 255), ...)
	end
end
