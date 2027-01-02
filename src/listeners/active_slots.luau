return function(context)
	local slotIcons = {
		["rbxassetid://3690982763"] = "sprinkler",
		["rbxassetid://3012679515"] = "coconut",
		["rbxassetid://2863122826"] = "microconverter",
		["rbxassetid://2863468407"] = "fielddice",
		["rbxassetid://1838129169"] = "gumdrops",
		["rbxassetid://2314214749"] = "stinger",
	}

	for _, child in ipairs(context.localPlayer.PlayerGui.ScreenGui.PlayerActivesGui:GetChildren()) do
		context.setThreadCount(context.threadCount() + 1)

		context.connections:Add(
			context.threadCount(),
			child.ChildAdded:Connect(function(n)
				if n.Name == "ProtoTile" then
					local H = slotIcons[n.Stage.IconLabel.Image]

					if H then
						context.tracked().slots[H] = child
					end
				end
			end)
		)

		context.setThreadCount(context.threadCount() + 1)

		context.connections:Add(
			context.threadCount(),
			child.ChildRemoved:Connect(function(n)
				if n.Name == "ProtoTile" then
					local l = slotIcons[n.Stage.IconLabel.Image]

					if l then
						context.tracked().slots[l] = nil
					end
				end
			end)
		)

		local ProtoTile = child:FindFirstChild("ProtoTile")

		if ProtoTile then
			local slotName = slotIcons[ProtoTile.Stage.IconLabel.Image]

			if slotName then
				context.tracked().slots[slotName] = child
			end
		end
	end
end
