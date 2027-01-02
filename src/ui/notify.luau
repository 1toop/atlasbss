return function(context)
	return function(text, text2)
		if context.ScreenGui:FindFirstChild("Tooltip") then
			context.ScreenGui.Tooltip:Destroy()
		end

		local flatText, newlineCount = string.gsub(text2, "\n", " ")
		context.logger().log(text .. ":", flatText)
		local ImageLabel5 = Instance.new("ImageLabel")
		ImageLabel5.Name = "Tooltip"
		ImageLabel5.BackgroundTransparency = 1
		ImageLabel5.Image = "rbxassetid://11942813307"
		ImageLabel5.ImageColor3 = Color3.fromRGB(1, 1, 1)
		ImageLabel5.ImageTransparency = 0.3
		ImageLabel5.ScaleType = Enum.ScaleType.Slice
		ImageLabel5.SliceCenter = Rect.new(512, 512, 512, 512)
		ImageLabel5.AnchorPoint = Vector2.new(1, 1)
		ImageLabel5.Position = UDim2.new(1, -8, 1, -8)
		local uDim2New = UDim2.new
		local v71 = 0
		local tooltipWidth = newlineCount == 2 and 270 or 250
		local v73 = 0
		ImageLabel5.Size = uDim2New(v71, tooltipWidth, v73, newlineCount == 2 and 80 or 60)
		ImageLabel5.Parent = context.ScreenGui
		local UIPadding3 = Instance.new("UIPadding")
		UIPadding3.PaddingLeft = UDim.new(0, 7)
		UIPadding3.Parent = ImageLabel5
		local TextLabel3 = Instance.new("TextLabel")
		TextLabel3.Name = "Title"
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Font = Enum.Font.GothamBold
		TextLabel3.Text = text
		TextLabel3.TextColor3 = Color3.new(1, 1, 1)
		TextLabel3.TextSize = 14
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
		TextLabel3.Position = UDim2.new(v73, 10, 0, newlineCount > 0 and 7.5 or 10)
		TextLabel3.Size = UDim2.new(0, 230, 0, 20)
		TextLabel3.Parent = ImageLabel5
		local TextLabel4 = Instance.new("TextLabel")
		TextLabel4.Name = "Description"
		TextLabel4.BackgroundTransparency = 1
		TextLabel4.Font = Enum.Font.GothamSemibold
		TextLabel4.Text = text2
		TextLabel4.TextColor3 = Color3.new(1, 1, 1)
		TextLabel4.TextSize = 13
		TextLabel4.TextXAlignment = Enum.TextXAlignment.Left
		TextLabel4.Position = UDim2.new(0, 10, 0, newlineCount == 2 and 37.5 or newlineCount == 1 and 27.5 or 30)
		TextLabel4.Size = UDim2.new(0, 230, 0, 20)
		TextLabel4.Parent = ImageLabel5

		context.threads:Add("Tooltip", function()
			task.wait(4)
			ImageLabel5:Destroy()
		end)
	end
end
