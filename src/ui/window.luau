return function(context)
	do
		local ImageButton2 = Instance.new("ImageButton")
		ImageButton2.Name = "Button"
		ImageButton2.BackgroundTransparency = 1
		ImageButton2.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
		ImageButton2.Position = UDim2.new(0.5, -22, 0, 12)
		ImageButton2.Size = UDim2.new(0, 44, 0, 44)
		ImageButton2.Parent = context.ScreenGui
		ImageButton2.Visible = false
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 6)
		UICorner5.Parent = ImageButton2
		local ImageLabel4 = Instance.new("ImageLabel")
		ImageLabel4.Name = "Image"
		ImageLabel4.BackgroundTransparency = 1
		ImageLabel4.Image = "rbxassetid://120901539385431"
		ImageLabel4.Position = UDim2.new(0, 8, 0, 8)
		ImageLabel4.Size = UDim2.new(0, 28, 0, 28)
		ImageLabel4.Parent = ImageButton2

		ImageButton2.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not context.dragState() then
					context.setDragState({})
				end

				context.dragState()[ImageButton2] = { n.Position, ImageButton2.Position }
			end
		end)

		ImageButton2.MouseButton1Click:Connect(function()
			context.state().mobiletoggle = context.mobileToggleButton().Visible
			context.mobileToggleButton().Visible = not context.mobileToggleButton().Visible

			if context.cfg().misc.console then
				context.logger().toggle(context.mobileToggleButton().Visible)
			end
		end)
	end

	local UICorner5 = Instance.new("UICorner")
	UICorner5.CornerRadius = UDim.new(0, 5)
	UICorner5.Parent = context.ImageLabel

	do
		local clone = context.uiParts.bar:Clone()
		local indicator = clone.Indicator
		clone.Title.Text = context.title
		clone.Parent = context.ImageLabel

		clone.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not context.dragState() then
					context.setDragState({})
				end

				context.dragState()[context.ImageLabel] = { n.Position, context.ImageLabel.Position }
			end
		end)

		indicator.MouseButton1Click:Connect(function()
			context.setVisible(not context.visible())
			clone.Frame.Visible = context.visible()
			context.TweenService
				:Create(context.ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
					Size = context.visible() and UDim2.new(0, context.vector22().X, 0, context.vector22().Y)
						or UDim2.new(0, context.vector22().X, 0, 25),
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
	end

	local Frame8 = Instance.new("Frame")
	Frame8.Name = "TabButtons"
	Frame8.BackgroundColor3 = context.color_2
	Frame8.BackgroundTransparency = 1
	Frame8.BorderSizePixel = 0
	Frame8.Position = UDim2.new(0, 0, 0, 25)
	Frame8.Size = UDim2.new(0, 90, 1, -25)
	Frame8.Parent = context.ImageLabel
	local ScrollingFrame = Instance.new("ScrollingFrame")
	ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ScrollingFrame.BackgroundTransparency = 1
	ScrollingFrame.BorderSizePixel = 0
	ScrollingFrame.CanvasSize = UDim2.new()
	ScrollingFrame.ScrollBarThickness = 0
	ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	ScrollingFrame.Position = UDim2.new(0, 5, 0, 5)
	ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
	ScrollingFrame.Parent = Frame8
	local UIPadding2 = Instance.new("UIPadding")
	UIPadding2.PaddingRight = UDim.new(0, 10)
	UIPadding2.PaddingBottom = UDim.new(0, 10)
	UIPadding2.Parent = ScrollingFrame
	local UIListLayout3 = Instance.new("UIListLayout")
	UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout3.Padding = UDim.new(0, 4)
	UIListLayout3.Parent = ScrollingFrame

	if context.isDesktop then
		Frame8.BackgroundTransparency = 0
		context.ImageLabel.Size = UDim2.new(0, 750, 0, 400)
		context.setVector2(Vector2.new(750, 400))
		context.setVector22(Vector2.new(750, 400))
		local UICorner6 = Instance.new("UICorner")
		UICorner6.CornerRadius = UDim.new(0, 5)
		UICorner6.Parent = Frame8
	end

	local Frame9 = Instance.new("Frame")
	Frame9.Name = "Resize"
	Frame9.BackgroundTransparency = 1
	Frame9.BorderSizePixel = 0
	Frame9.Position = UDim2.new(1, -20, 1, -20)
	Frame9.Size = UDim2.new(0, 20, 0, 20)
	Frame9.Parent = context.ImageLabel
	Frame9.ZIndex = 2

	Frame9.InputBegan:Connect(function(n)
		if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
			if not context.dragState() then
				context.setDragState({})
			end

			context.dragState()[context.ImageLabel] = "resize"
		end
	end)

	local Frame10 = Instance.new("Frame")
	Frame10.Name = "SearchBox"
	Frame10.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Frame10.BackgroundTransparency = 0.96
	Frame10.BorderSizePixel = 0
	Frame10.Size = UDim2.new(1, 0, 0, 23)
	Frame10.Parent = ScrollingFrame
	local Frame11 = Instance.new("Frame")
	Frame11.Name = "Divider"
	Frame11.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
	Frame11.BorderSizePixel = 0
	Frame11.Position = UDim2.new(0, 0, 0, 28)
	Frame11.Size = UDim2.new(1, 0, 0, 2)
	Frame11.Parent = ScrollingFrame
	local UICorner6 = Instance.new("UICorner")
	UICorner6.CornerRadius = UDim.new(0, 4)
	UICorner6.Parent = Frame10
	local TextBox = Instance.new("TextBox")
	TextBox.BackgroundTransparency = 1
	TextBox.Font = Enum.Font.GothamBold
	TextBox.PlaceholderText = "Search"
	TextBox.PlaceholderColor3 = Color3.fromRGB(237, 237, 237)
	TextBox.Text = ""
	TextBox.TextColor3 = Color3.fromRGB(237, 237, 237)
	TextBox.TextSize = 11.5
	TextBox.Position = UDim2.new(0, 0, 0, 0)
	TextBox.Size = UDim2.new(1, 0, 0, 23)
	TextBox.Parent = Frame10
	local ImageLabel4 = Instance.new("ImageLabel")
	ImageLabel4.Name = "SearchIcon"
	ImageLabel4.BackgroundTransparency = 1
	ImageLabel4.Image = "rbxassetid://10734943674"
	ImageLabel4.Position = UDim2.new(0, 5, 0, 5)
	ImageLabel4.Size = UDim2.new(0, 12, 0, 12)
	ImageLabel4.Parent = Frame10

	TextBox.Changed:Connect(function()
		if #TextBox.Text > 0 and TextBox.Text ~= "Search" then
			for _, child in ipairs(ScrollingFrame:GetChildren()) do
				if child.Name == "TextButton" then
					child.Visible = string.find(string.lower(child.Text), string.lower(TextBox.Text), 1, true) ~= nil
				end
			end

			for _, fieldClone in pairs(context.fieldClones) do
				if string.find(string.lower(fieldClone[1]), string.lower(TextBox.Text), 1, true) then
					fieldClone[2].Visible = true
				end
			end
		else
			for _, child in ipairs(ScrollingFrame:GetChildren()) do
				if child.Name == "TextButton" then
					child.Visible = true
				end
			end
		end
	end)

	return ScrollingFrame
end
