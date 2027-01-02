return function(context)
	return function()
		local previous = context.ScreenGui:FindFirstChild("Modal")
		if previous then
			local same = previous:GetAttribute("LobPriorities")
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
		modal:SetAttribute("LobPriorities", true)
		local box = modal.Box
		local header = box.Search
		header.TextBox:Destroy()
		header.Title.Text = "Lob Priorities"
		header.Position = UDim2.new(0, 10, 0, 10)
		header.Size = UDim2.new(1, -20, 0, 20)
		header.Parent = modal
		local hint = context.uiParts.label:Clone()
		hint.Text = "Higher number = higher priority"
		hint.TextColor3 = Color3.fromRGB(180, 180, 180)
		hint.Position = UDim2.new(0, 10, 0, 34)
		hint.Size = UDim2.new(1, -20, 0, 17)
		hint.Parent = modal
		box.Position = UDim2.new(0, 0, 0, 58)
		box.Size = UDim2.new(1, 0, 1, -98)
		box.UIPadding.PaddingTop = UDim.new(0, 0)
		box.UIListLayout.Padding = UDim.new(0, 6)
		modal.Parent = context.ScreenGui

		if not context.cfg().autofarm.lobpriorities then
			context.cfg().autofarm.lobpriorities = {}
		end
		local sliders = {}
		local activeName, pendingPriority

		local function render(name, priority)
			local slider = sliders[name]
			slider.Value.Text = tostring(priority)
			slider.Indicator.Size = UDim2.new((priority - 1) / (#context.lobNames - 1), 0, 1, 0)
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
			pendingPriority = math.floor(ratio * (#context.lobNames - 1) + 1.5)
			render(activeName, pendingPriority)
		end

		for index, name in ipairs(context.lobNames) do
			local enabled = not context.cfg().autofarm.lobsblacklist or not context.cfg().autofarm.lobsblacklist[name]
			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, enabled and 46 or 20)
			row.LayoutOrder = index
			row.Parent = box

			local switchFrame = context.uiParts.switch:Clone()
			switchFrame.Size = UDim2.new(1, 0, 0, 20)
			switchFrame.Parent = row
			local switch = switchFrame.Switch
			switch.Title.Text = name
			switch.Text = enabled and utf8.char(10003) or ""

			local slider = context.uiParts.slider:Clone()
			slider.Position = UDim2.new(0, 24, 0, 26)
			slider.Size = UDim2.new(1, -24, 0, 20)
			slider.Title.Text = "   Priority"
			slider.Title.TextXAlignment = Enum.TextXAlignment.Left
			slider.Title.Position = UDim2.new(0, 0, 0.5, -10)
			slider.Button.Text = ""
			slider.Visible = enabled
			slider.Parent = row
			sliders[name] = slider
			render(name, context.cfg().autofarm.lobpriorities[name] or 1)

			switch.MouseButton1Click:Connect(function()
				enabled = not enabled
				if not context.cfg().autofarm.lobsblacklist then
					context.cfg().autofarm.lobsblacklist = {}
				end
				if enabled then
					context.cfg().autofarm.lobsblacklist[name] = nil
				else
					context.cfg().autofarm.lobsblacklist[name] = true
				end
				switch.Text = enabled and utf8.char(10003) or ""
				slider.Visible = enabled
				row.Size = UDim2.new(1, 0, 0, enabled and 46 or 20)
				context.saveConfig()
			end)

			slider.Button.InputBegan:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					activeName = name
					pendingPriority = context.cfg().autofarm.lobpriorities[name] or 1
					context.setDragState(context.getDragState() or {})
					context.getDragState()[drag] = "slider"
					drag(input)
				end
			end)
		end

		local released = context.UserInputService.InputEnded:Connect(function(input)
			if
				activeName
				and (
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				)
			then
				context.cfg().autofarm.lobpriorities[activeName] = pendingPriority
				context.saveConfig()
				activeName = nil
				pendingPriority = nil
			end
		end)

		modal.Close.MouseButton1Click:Connect(function()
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
