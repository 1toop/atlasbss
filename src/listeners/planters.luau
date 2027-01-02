return function(context)
	context.connections:Add(
		"planters",
		workspace.Planters.ChildAdded:Connect(function(child)
			if child.Name == "PlanterBulb" then
				if child:FindFirstChild("Gui Attach") then
					local textLabel = child["Gui Attach"]["Planter Gui"].Bar.TextLabel

					table.insert(context.tracked().planters, {
						field = context.getFieldAt(child.Position).Name,
						position = child.Position,
						name = string.match(textLabel.Text, "(.+)%s%("),
						puffshrooms = child.PuffshroomSpores,
						percent = child.GrowthPercent,
						textLabel = textLabel,
					})
				end
			end
		end)
	)

	context.connections:Add(
		"planters2",
		workspace.Planters.ChildRemoved:Connect(function(child)
			if child.Name == "PlanterBulb" then
				if child:FindFirstChild("Gui Attach") then
					local planterName = string.match(child["Gui Attach"]["Planter Gui"].Bar.TextLabel.Text, "(.+)%s%(")

					for i, planter in ipairs(context.tracked().planters) do
						if planter.name == planterName then
							table.remove(context.tracked().planters, i)
							break
						end
					end
				end
			end
		end)
	)

	for _, child in ipairs(workspace.Planters:GetChildren()) do
		if not (child.Name ~= "PlanterBulb" or not child:FindFirstChild("Gui Attach")) then
			local textLabel = child["Gui Attach"]["Planter Gui"].Bar.TextLabel
			local field = context.getFieldAt(child.Position)

			if field then
				table.insert(context.tracked().planters, {
					field = field.Name,
					position = child.Position,
					name = string.match(textLabel.Text, "(.+)%s%("),
					puffshrooms = child.PuffshroomSpores,
					percent = child.GrowthPercent,
					textLabel = textLabel,
				})
			end
		end
	end
end
