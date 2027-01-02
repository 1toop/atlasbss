return function(folderApi, uiParts, box, fieldClones, clone, threads, nextThreadId, localPlayer, TweenService)
	folderApi.AddHorizontalAlignment = function(n)
		local H = uiParts.ha:Clone()

		if n then
			H.Size = UDim2.new(1, 0, 0, n)
		end

		H.Parent = box
	end

	folderApi.AddLabel = function(n)
		local L = uiParts.label:Clone()
		L.Text = n
		L.Size = UDim2.new(1, 0, 0, 17)
		L.Parent = box
		table.insert(fieldClones, { n, clone })
		return L
	end

	folderApi.AddButton = function(text, callback, width)
		table.insert(fieldClones, { text, clone })
		local clone5 = uiParts.button:Clone()

		if width then
			clone5.Size = UDim2.new(0, width, 0, 20)
		end

		clone5.Text = text
		clone5.Parent = box

		clone5.MouseButton1Click:Connect(function()
			local threadId = nextThreadId()

			threads:Add(threadId, function()
				local ImageLabel5 = Instance.new("ImageLabel")
				ImageLabel5.Name = "Circle"
				ImageLabel5.BackgroundTransparency = 1
				ImageLabel5.Image = "rbxassetid://266543268"
				ImageLabel5.ImageTransparency = 0.5
				ImageLabel5.Parent = clone5
				local mouse = localPlayer:GetMouse()
				ImageLabel5.Position =
					UDim2.new(0, mouse.X - ImageLabel5.AbsolutePosition.X, 0, mouse.Y - ImageLabel5.AbsolutePosition.Y)
				local circleSize = clone5.AbsoluteSize.X > clone5.AbsoluteSize.Y and clone5.AbsoluteSize.X * 1.5
					or clone5.AbsoluteSize.X < clone5.AbsoluteSize.Y and clone5.AbsoluteSize.Y * 1.5
					or clone5.AbsoluteSize.X == clone5.AbsoluteSize.Y and clone5.AbsoluteSize.X * 1.5
					or 0
				ImageLabel5:TweenSizeAndPosition(
					UDim2.new(0, circleSize, 0, circleSize),
					UDim2.new(0.5, -circleSize / 2, 0.5, -circleSize / 2),
					"Out",
					"Quad",
					0.5,
					false,
					nil
				)
				local tween = TweenService:Create(
					ImageLabel5,
					TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ ImageTransparency = 1 }
				)
				tween:Play()
				tween.Completed:Wait()
				ImageLabel5:Destroy()
			end)

			callback()
		end)
	end
end
