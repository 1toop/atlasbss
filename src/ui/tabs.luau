return function(context)
	return function(tabName, image, twoColumn, v71)
		local clone = context.uiParts.tabbutton:Clone()
		clone.Text = "        " .. tabName
		clone.Parent = context.ScrollingFrame
		clone.TabIcon.Image = image
		local ScrollingFrame2 = Instance.new("ScrollingFrame")
		ScrollingFrame2.Name = "Tab"
		ScrollingFrame2.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ScrollingFrame2.BackgroundTransparency = 1
		ScrollingFrame2.BorderSizePixel = 0
		ScrollingFrame2.CanvasSize = UDim2.new()
		ScrollingFrame2.ScrollBarThickness = 5
		ScrollingFrame2.ScrollBarImageTransparency = 1
		ScrollingFrame2.ScrollingDirection = Enum.ScrollingDirection.Y
		ScrollingFrame2.VerticalScrollBarInset = Enum.ScrollBarInset.None
		ScrollingFrame2.Position = UDim2.new(0, 95, 0, 30)
		ScrollingFrame2.Size = UDim2.new(1, -95, 1, -30)
		context.uiParts[tabName] = ScrollingFrame2
		local UIPadding3 = Instance.new("UIPadding")
		UIPadding3.PaddingBottom = UDim.new(0, 5)
		UIPadding3.Parent = ScrollingFrame2
		local tabApi = {}
		local ScrollingFrame3 = nil
		local clone2 = nil
		local clone3 = context.uiParts.tab:Clone()
		clone3.Parent = ScrollingFrame2

		if not (not context.isDesktop or not twoColumn) then
			ScrollingFrame3 = Instance.new("ScrollingFrame")
			ScrollingFrame3.Name = "Tab"
			ScrollingFrame3.AutomaticCanvasSize = Enum.AutomaticSize.Y
			ScrollingFrame3.BackgroundTransparency = 1
			ScrollingFrame3.BorderSizePixel = 0
			ScrollingFrame3.CanvasSize = UDim2.new()
			ScrollingFrame3.ScrollBarThickness = 5
			ScrollingFrame3.ScrollBarImageTransparency = 1
			ScrollingFrame3.ScrollingDirection = Enum.ScrollingDirection.Y
			ScrollingFrame3.VerticalScrollBarInset = Enum.ScrollBarInset.None
			ScrollingFrame3.Position = UDim2.new(0.5, 47.5, 0, 30)
			ScrollingFrame2.Size = UDim2.new(0.5, -47.5, 1, -30)
			ScrollingFrame3.Size = ScrollingFrame2.Size
			local UIPadding4 = Instance.new("UIPadding")
			UIPadding4.PaddingBottom = UDim.new(0, 5)
			UIPadding4.Parent = ScrollingFrame3
			clone2 = context.uiParts.tab:Clone()
			clone2.Parent = ScrollingFrame3
			context.uiParts[tabName .. "2"] = ScrollingFrame3
		end

		clone.MouseEnter:Connect(function()
			if context.getActiveTabButton() ~= clone then
				context.TweenService
					:Create(
						clone,
						TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ BackgroundTransparency = 0.93 }
					)
					:Play()
			end
		end)

		clone.MouseLeave:Connect(function()
			if context.getActiveTabButton() ~= clone then
				context.TweenService
					:Create(
						clone,
						TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ BackgroundTransparency = 0.96 }
					)
					:Play()
			end
		end)

		clone.MouseButton1Click:Connect(function()
			if context.getActiveTabFrame() and context.getActiveTabButton() ~= clone then
				context.getActiveTabFrame().Parent = nil

				if context.getActiveTabFrame2() then
					context.getActiveTabFrame2().Parent = nil
				end

				context.TweenService
					:Create(
						context.getActiveTabButton(),
						TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ BackgroundTransparency = 0.96 }
					)
					:Play()
				context.TweenService
					:Create(
						clone,
						TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ BackgroundTransparency = 0.85 }
					)
					:Play()
				ScrollingFrame2.Parent = context.ImageLabel
				context.setActiveTabButton(clone)
				context.setActiveTabFrame(ScrollingFrame2)

				if context.isDesktop and twoColumn then
					context.setActiveTabFrame2(ScrollingFrame3)
					ScrollingFrame3.Parent = context.ImageLabel
				end
			end
		end)

		if v71 then
			context.TweenService
				:Create(
					clone,
					TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
					{ BackgroundTransparency = 0.85 }
				)
				:Play()
			ScrollingFrame2.Parent = context.ImageLabel
			context.setActiveTabButton(clone)
			context.setActiveTabFrame(ScrollingFrame2)
		end

		tabApi.AddFolder = function(folderName, useRightColumn)
			local folderApi = {}
			local v76 = false
			local dropdowns = {}
			local openDropdownBoxes = {}
			local v79 = nil
			local clone4 = context.uiParts.folder:Clone()
			local textButton = clone4.TextButton
			local box = clone4.Box

			textButton.Text = "   " .. folderName
			clone4.Parent = context.isDesktop and useRightColumn and clone2 or clone3

			local function nextThreadId()
				return context.nextThreadId()
			end

			require("@s/ui/elements/basic")(
				folderApi,
				context.uiParts,
				box,
				context.fieldClones,
				clone,
				context.threads,
				nextThreadId,
				context.localPlayer,
				context.TweenService
			)

			require("@s/ui/elements/switch")(folderApi, context.uiParts, box, context.fieldClones, clone, function()
				return context.cfg()
			end, function()
				return context.ui()
			end, context.saveConfig, context.localPlayer)

			require("@s/ui/elements/text_box")(folderApi, context.uiParts, box, context.fieldClones, clone)

			require("@s/ui/elements/dropdown")(
				folderApi,
				context.uiParts,
				box,
				context.fieldClones,
				clone,
				function()
					return context.cfg()
				end,
				context.saveConfig,
				nextThreadId,
				context.threads,
				context.connections,
				context.getService,
				context.localPlayer,
				context.fieldImages,
				context.planterImages,
				context.uicolor,
				openDropdownBoxes,
				dropdowns,
				function()
					return v79
				end,
				clone4,
				context.TweenService
			)

			local function startSliderDrag(callback)
				if not context.getDragState() then
					context.setDragState({})
				end
				context.getDragState()[callback] = "slider"
			end

			require("@s/ui/elements/slider")(
				folderApi,
				context.uiParts,
				box,
				context.fieldClones,
				clone,
				function()
					return context.cfg()
				end,
				context.saveConfig,
				startSliderDrag,
				context.isDesktop,
				twoColumn,
				context.ImageLabel,
				context.TweenService
			)

			folderApi.AddModal = function(n, y, o, Z, p)
				table.insert(context.fieldClones, { n, clone })
				local P = context.uiParts.button:Clone()
				P.Size = UDim2.new(0, o, 0, 20)
				P.Text = n
				P.Parent = box

				P.MouseButton1Click:Connect(function()
					context.ui().Modal(Z, y, p)
				end)
			end

			folderApi.AddAmuletModal = function(n, y, o)
				table.insert(context.fieldClones, { n, clone })
				local H = context.uiParts.button:Clone()
				H.Size = UDim2.new(0, 130, 0, 20)
				H.Text = "Configure Amulet"
				H.Parent = box

				H.MouseButton1Click:Connect(function()
					context.ui().AmuletModal(n, y, o)
				end)
			end

			folderApi.AddBeeModal = function(text, configKey, v81)
				local TextButton3 = Instance.new("TextButton")
				TextButton3.Name = "Button"
				TextButton3.AutoButtonColor = false
				TextButton3.BackgroundColor3 = context.uicolor
				TextButton3.ClipsDescendants = true
				TextButton3.Font = Enum.Font.GothamBold
				TextButton3.Text = text
				TextButton3.TextColor3 = Color3.new(1, 1, 1)
				TextButton3.TextSize = 13
				TextButton3.Size = UDim2.new(0, 110, 0, 20)
				TextButton3.Parent = box
				local UICorner7 = Instance.new("UICorner")
				UICorner7.Name = "UICorner"
				UICorner7.CornerRadius = UDim.new(0, 4)
				UICorner7.Parent = TextButton3

				TextButton3.MouseButton1Click:Connect(function()
					local beeSelection = configKey and context.cfg()[configKey]
					local beeModels = context.ReplicatedStorage.BeeModels
					local Modal = context.ScreenGui:FindFirstChild("Modal")

					if Modal then
						Modal:Destroy()
					end

					local Frame12 = Instance.new("Frame")
					Frame12.Name = "Modal"
					Frame12.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
					Frame12.BorderSizePixel = 0
					Frame12.Position = UDim2.new(0.5, -125, 0.125, 0)
					Frame12.Size = UDim2.new(0, 250, 0.75, 0)
					Frame12.Parent = context.ScreenGui
					local UICorner8 = Instance.new("UICorner")
					UICorner8.Name = "UICorner"
					UICorner8.CornerRadius = UDim.new(0, 4)
					UICorner8.Parent = Frame12
					local ScrollingFrame4 = Instance.new("ScrollingFrame")
					ScrollingFrame4.Name = "Box"
					ScrollingFrame4.AutomaticCanvasSize = Enum.AutomaticSize.Y
					ScrollingFrame4.BackgroundTransparency = 1
					ScrollingFrame4.BorderSizePixel = 0
					ScrollingFrame4.CanvasSize = UDim2.new()
					ScrollingFrame4.ScrollBarThickness = 6
					ScrollingFrame4.ScrollingDirection = Enum.ScrollingDirection.Y
					ScrollingFrame4.Size = UDim2.new(1, 0, 1, 0)
					ScrollingFrame4.Parent = Frame12
					local UIPadding4 = Instance.new("UIPadding")
					UIPadding4.Name = "UIPadding"
					UIPadding4.PaddingBottom = UDim.new(0, 5)
					UIPadding4.Parent = ScrollingFrame4
					local TextButton4 = Instance.new("TextButton")
					TextButton4.Name = "Close"
					TextButton4.AutoButtonColor = false
					TextButton4.BackgroundColor3 = context.color_4
					TextButton4.BorderSizePixel = 0
					TextButton4.Font = Enum.Font.GothamBold
					TextButton4.Text = "Close"
					TextButton4.TextColor3 = Color3.new(1, 1, 1)
					TextButton4.TextSize = 13
					TextButton4.Position = UDim2.new(0.5, -40, 1, -30)
					TextButton4.Size = UDim2.new(0, 80, 0, 20)
					TextButton4.Parent = Frame12
					local UICorner9 = Instance.new("UICorner")
					UICorner9.Name = "UICorner"
					UICorner9.CornerRadius = UDim.new(0, 4)
					UICorner9.Parent = TextButton4

					TextButton4.MouseButton1Click:Connect(function()
						Frame12:Destroy()
					end)

					local teamColors = {
						None = Color3.fromRGB(27, 42, 53),
						Red = Color3.fromRGB(234, 75, 71),
						Blue = Color3.fromRGB(91, 159, 237),
					}

					local beeTeams = {
						Rascal = "Red",
						Bumble = "Blue",
						Cool = "Blue",
						Rad = "Red",
						Looker = "Skip",
						Bubble = "Blue",
						Rage = "Red",
						Frosty = "Blue",
						Bucko = "Blue",
						Riley = "Red",
						Fire = "Red",
						Diamond = "Blue",
						Shy = "Red",
						Demon = "Red",
						Ninja = "Blue",
						Carpenter = "Skip",
						Cobalt = "Blue",
						Crimson = "Red",
						Vicious = "Blue",
						Festive = "Red",
						Tadpole = "Blue",
						Spicy = "Red",
						Buoyant = "Blue",
						Precise = "Red",
					}

					for i = 1, 5 do
						for i2 = 1, 10 do
							local cell = context.state().hive.Cells["C" .. i .. "," .. i2]

							if cell:FindFirstChild("Faceplate") then
								local team = beeTeams[string.gsub(cell.CellType.Value, "Bee", "")]
								local ImageButton2 = Instance.new("ImageButton")
								ImageButton2.Name = "Bee"
								ImageButton2.AutoButtonColor = false
								ImageButton2.BackgroundColor3 = cell.Backplate.Color
								ImageButton2.BorderSizePixel = 0
								ImageButton2.Image =
									beeModels[string.gsub(cell.CellType.Value, "Bee", "")].FaceTexture.Texture

								if team ~= "Skip" then
									ImageButton2.ImageColor3 = teamColors[team and team or "None"]
								end

								ImageButton2.Position = UDim2.new(0, 5 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
								ImageButton2.Size = UDim2.new(0, 30, 0, 30)
								ImageButton2.Parent = ScrollingFrame4
								local text2 = nil
								local textColor3 = nil

								for _, child in ipairs(cell:GetChildren()) do
									if
										not (child.Name ~= "LevelPart" or child.SurfaceGui.TextLabel.Text == "☢️")
									then
										local textLabel = child.SurfaceGui.TextLabel
										text2 = textLabel.Text
										textColor3 = textLabel.TextColor3
										break
									end
								end

								local TextLabel3 = Instance.new("TextLabel")
								TextLabel3.Name = "Level"
								TextLabel3.BackgroundTransparency = 1
								TextLabel3.Font = Enum.Font.GothamBold
								TextLabel3.Text = text2 or "1"
								TextLabel3.TextColor3 = textColor3 or Color3.new(1, 1, 1)
								TextLabel3.TextSize = 10
								TextLabel3.TextStrokeTransparency = 0
								TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
								TextLabel3.TextYAlignment = Enum.TextYAlignment.Bottom
								TextLabel3.Position = UDim2.new(0, 6 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
								TextLabel3.Size = UDim2.new(0, 10, 0, 30)
								TextLabel3.Parent = ScrollingFrame4

								if cell:FindFirstChild("GiftedCell") then
									local TextLabel4 = Instance.new("TextLabel")
									TextLabel4.Name = "Gifted"
									TextLabel4.BackgroundTransparency = 1
									TextLabel4.Font = Enum.Font.GothamBold
									TextLabel4.Text = "★"
									TextLabel4.TextColor3 = Color3.fromRGB(255, 229, 0)
									TextLabel4.TextSize = 15
									TextLabel4.TextStrokeTransparency = 0
									TextLabel4.Position = UDim2.new(0, 5 + (i - 1) * 35, 0, 310 - (i2 - 1) * 35)
									TextLabel4.Size = UDim2.new(0, 10, 0, 30)
									TextLabel4.Parent = ScrollingFrame4
								end

								if not (not beeSelection or beeSelection[v81] ~= i .. "," .. i2) then
									local TextLabel4 = Instance.new("TextLabel")
									TextLabel4.Name = "Selected"
									TextLabel4.BackgroundTransparency = 1
									TextLabel4.Font = Enum.Font.GothamBold
									TextLabel4.Text = "Sel"
									TextLabel4.TextColor3 = textColor3 or Color3.new(1, 1, 1)
									TextLabel4.TextSize = 10
									TextLabel4.TextStrokeTransparency = 0
									TextLabel4.TextXAlignment = Enum.TextXAlignment.Right
									TextLabel4.TextYAlignment = Enum.TextYAlignment.Bottom
									TextLabel4.Position = UDim2.new(0, 24 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
									TextLabel4.Size = UDim2.new(0, 10, 0, 30)
									TextLabel4.Parent = ScrollingFrame4
								end

								ImageButton2.MouseButton1Click:Connect(function()
									beeSelection[v81] = i .. "," .. i2
									context.saveConfig()
									Frame12:Destroy()
								end)
							end
						end
					end
				end)

				table.insert(context.fieldClones, { text, clone })
			end

			folderApi.Toggle = function(visible2, v80)
				if not (not v80 or context.isDesktop) then
					return
				end
				local measuredHeight = 37

				for _, child in ipairs(box:GetChildren()) do
					if child.ClassName ~= "UIPadding" then
						if child.ClassName ~= "UIListLayout" then
							if child.ClassName ~= "UICorner" then
								if child.Visible then
									measuredHeight += child.Size.Y.Offset + 4
								end
							end
						end
					end
				end

				if not v79 then
					v79 = measuredHeight
				end

				clone4.Frame.Visible = visible2
				box.BackgroundTransparency = visible2 and 0.96 or 1
				box.ClipsDescendants = not visible2
				v76 = visible2
				context.TweenService
					:Create(
						clone4,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Size = visible2 and UDim2.new(1, 0, 0, measuredHeight) or UDim2.new(1, 0, 0, 23) }
					)
					:Play()
				context.TweenService
					:Create(
						textButton.Indicator,
						TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
						{ Rotation = visible2 and 90 or 180 }
					)
					:Play()
			end

			folderApi.Refresh = function()
				if v79 then
					for k in pairs(dropdowns) do
						k.Toggle(false)
					end

					local measuredHeight = 37

					for _, child in ipairs(box:GetChildren()) do
						if child.ClassName ~= "UIPadding" then
							if child.ClassName ~= "UIListLayout" then
								if child.ClassName ~= "UICorner" then
									if child.Visible then
										if child.Name ~= "Dropdown" then
											measuredHeight += child.Size.Y.Offset + 4
										else
											measuredHeight += 24
										end
									end
								end
							end
						end
					end

					v79 = measuredHeight
					context.TweenService
						:Create(
							clone4,
							TweenInfo.new(0, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
							{ Size = v76 and UDim2.new(1, 0, 0, measuredHeight) or v }
						)
						:Play()
				end
			end

			folderApi.SetVisible = function(visible2)
				clone4.Visible = visible2
			end

			textButton.MouseButton1Click:Connect(function()
				folderApi.Toggle(not v76)
			end)

			table.insert(context.fieldClones, { folderName, clone })
			return folderApi
		end

		return tabApi
	end
end
