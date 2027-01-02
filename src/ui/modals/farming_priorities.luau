return function(context)
	return function()
		local previous = context.ScreenGui:FindFirstChild("Modal")
		if previous then
			local same = previous:GetAttribute("FarmPriorities")
			previous:Destroy()
			if same then
				return
			end
		end

		local modal = context.uiParts.modal:Clone()
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.Position = UDim2.fromScale(0.5, 0.5)
		local sizeConstraint = Instance.new("UISizeConstraint")
		sizeConstraint.MaxSize = Vector2.new(300, 520)
		sizeConstraint.Parent = modal
		modal:SetAttribute("FarmPriorities", true)
		local box = modal.Box
		local header = box.Search
		header.TextBox:Destroy()
		header.Title.Text = "Farming Priorities"
		header.Position = UDim2.new(0, 10, 0, 10)
		header.Size = UDim2.new(1, -20, 0, 20)
		header.Parent = modal
		local hint = context.uiParts.label:Clone()
		hint.Text = "1 = highest priority"
		hint.Position = UDim2.new(0, 10, 0, 32)
		hint.Size = UDim2.new(1, -20, 0, 18)
		hint.Parent = modal
		box.Position = UDim2.new(0, 0, 0, 55)
		box.Size = UDim2.new(1, 0, 1, -95)
		box.UIPadding.PaddingTop = UDim.new(0, 0)
		box.UIListLayout.Padding = UDim.new(0, 4)
		local close = modal.Close
		close.Position = UDim2.new(0.5, 5, 1, -30)
		local reset = context.uiParts.button:Clone()
		reset.Text = "Reset"
		reset.Position = UDim2.new(0.5, -85, 1, -30)
		reset.Size = UDim2.new(0, 80, 0, 20)
		reset.Parent = modal
		modal.Parent = context.ScreenGui

		local order = context.getFarmPriorities()
		local sliders = {}
		local rows = {}
		local activeName, pendingPosition

		local function render()
			for index, name in ipairs(order) do
				local slider = sliders[name]
				local row = rows[name]
				row.Frame.LayoutOrder = index
				row.Up.TextTransparency = index == 1 and 0.6 or 0
				row.Down.TextTransparency = index == #order and 0.6 or 0
				slider.Value.Text = tostring(index)
				slider.Indicator.Size = UDim2.new((index - 1) / (#order - 1), 0, 1, 0)
			end
		end

		local function move(name, position)
			local previousPosition = table.find(order, name)
			position = math.clamp(position, 1, #order)
			if previousPosition ~= position then
				table.remove(order, previousPosition)
				table.insert(order, position, name)
				context.cfg().autofarm.farmpriorities = table.concat(order, ",")
				context.saveConfig()
			end
			render()
		end

		local function drag(input)
			if not activeName then
				return
			end
			local slider = sliders[activeName]
			local width = slider.AbsoluteSize.X
			if width <= 0 then
				return
			end
			local ratio = math.clamp((input.Position.X - slider.AbsolutePosition.X) / width, 0, 1)
			pendingPosition = math.floor(ratio * (#order - 1) + 1.5)
			slider.Value.Text = tostring(pendingPosition)
			slider.Indicator.Size = UDim2.new((pendingPosition - 1) / (#order - 1), 0, 1, 0)
		end

		for _, name in ipairs(order) do
			local frame = Instance.new("Frame")
			frame.Name = "PriorityRow"
			frame.BackgroundTransparency = 1
			frame.Size = UDim2.new(1, -20, 0, 20)
			frame.Parent = box
			local slider = context.uiParts.slider:Clone()
			slider.Size = UDim2.new(1, -56, 1, 0)
			slider.Button.Text = ""
			slider.Title.Text = "   " .. name
			slider.Title.TextXAlignment = Enum.TextXAlignment.Left
			slider.Title.TextTruncate = Enum.TextTruncate.AtEnd
			slider.Title.Position = UDim2.new(0, 0, 0, 0)
			slider.Title.Size = UDim2.new(1, -38, 1, 0)
			slider.Value.Position = UDim2.new(1, -38, 0, 0)
			slider.Value.Size = UDim2.new(0, 38, 1, 0)
			slider.Parent = frame
			sliders[name] = slider
			local up = context.uiParts.button:Clone()
			up.Name = "Up"
			up.Text = "↑"
			up.TextSize = 16
			up.Size = UDim2.new(0, 24, 1, 0)
			up.Position = UDim2.new(1, -50, 0, 0)
			up.Parent = frame
			local down = context.uiParts.button:Clone()
			down.Name = "Down"
			down.Text = "↓"
			down.TextSize = 16
			down.Size = UDim2.new(0, 24, 1, 0)
			down.Position = UDim2.new(1, -24, 0, 0)
			down.Parent = frame
			rows[name] = { Frame = frame, Up = up, Down = down }
			up.MouseButton1Click:Connect(function()
				move(name, table.find(order, name) - 1)
			end)
			down.MouseButton1Click:Connect(function()
				move(name, table.find(order, name) + 1)
			end)
			slider.Button.InputBegan:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					activeName = name
					pendingPosition = table.find(order, name)
					context.setDragState(context.getDragState() or {})
					context.getDragState()[drag] = "slider"
					drag(input)
				end
			end)
		end
		render()

		local released = context.UserInputService.InputEnded:Connect(function(input)
			if
				activeName
				and (
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				)
			then
				local name, position = activeName, pendingPosition
				activeName = nil
				pendingPosition = nil
				move(name, position)
			end
		end)

		reset.MouseButton1Click:Connect(function()
			context.cfg().autofarm.farmpriorities = false
			order = context.getFarmPriorities()
			context.saveConfig()
			render()
		end)
		close.MouseButton1Click:Connect(function()
			modal:Destroy()
		end)
		modal.Destroying:Connect(function()
			released:Disconnect()
			if context.getDragState() then
				context.getDragState()[drag] = nil
			end
		end)
	end
end
