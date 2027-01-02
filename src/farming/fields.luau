return function(context)
	local setField = function(fieldName)
		if context.currentFieldName() ~= fieldName then
			context.setCurrentField(workspace.FlowerZones[fieldName])
			context.setPosition(context.currentField().Position)
			context.setCurrentFieldName(fieldName)
			local x = context.currentField().Size.X
			local z = context.currentField().Size.Z

			if fieldName == "Bamboo Field" then
				x -= 6
				z -= 8
			elseif fieldName == "Clover Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Coconut Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Dandelion Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Mountain Top Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Mushroom Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Pine Tree Forest" then
				x -= 5
				z -= 5
			elseif fieldName == "Pineapple Patch" then
				x -= 5
				z -= 5
			elseif fieldName == "Pumpkin Patch" then
				x -= 5
				z -= 5
			elseif fieldName == "Rose Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Spider Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Strawberry Field" then
				x -= 5
				z -= 5
			elseif fieldName ~= "Stump Field" then
				if fieldName == "Sunflower Field" then
					x -= 5
					z -= 5
				end
			else
				x -= 20
				z -= 20
			end

			context.setVector(Vector3.new(x - 5, nil, z - 5))
		end
	end

	local getFieldAt = function(point)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterDescendantsInstances = { workspace.FlowerZones }
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		local hit = workspace:Raycast(point - Vector3.new(0, 35, 0), Vector3.new(0, 50, 0), raycastParams)
		if not hit or hit.Instance.Parent.Name ~= "FlowerZones" then
			return
		end
		return hit.Instance
	end

	local isPathClear = function(target, avoid, v71, v72, v73)
		local position2 = context.getRootPart().Position
		local offset = target - position2
		local magnitude = offset.magnitude
		local unit = offset.unit

		for k, radius in pairs(avoid) do
			local timestamp = nil

			if radius > 100 then
				timestamp = radius
				radius = 24
			end

			local position3

			if type(k) ~= "vector" then
				if k.Name == true then
					position3 = k.Position
				else
					local Plane = k:FindFirstChild("Plane")

					if not Plane then
						position3 = k.Position
					else
						position3 = Plane.Position
					end
				end
			else
				position3 = k
			end

			if (target - position3).magnitude < radius then
				return true
			end

			if
				not v72
				and not (
					radius ~= 24 or not (2.2 - (os.time() - timestamp) < magnitude / context.getHumanoid().WalkSpeed)
				)
			then
				return true
			end

			if v71 then
				if not ((v73 and radius - 6 or radius) < (position2 - position3).magnitude) then
					continue
				end
			end

			if
				not (
					(position3 - (position2 + offset * math.clamp((position3 - position2):Dot(unit) / magnitude, 0, 1))).magnitude
					< radius
				)
			then
				continue
			end
			return true
		end
	end

	local randomFieldPosition = function(constraints, widen, v71)
		local x = context.vector().X
		local z = context.vector().Z

		if not constraints.avoid and not constraints.range then
			local y = context.position().Y
			local z2 = context.position().Z
			return Vector3.new(context.position().X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
		end

		if widen then
			x += 20
			z += 20
		end

		local attempts = 0
		local vector3, vector4, vector5

		while true do
			if not (attempts < 100) then
				if not constraints.avoid or not constraints.range then
					if v71 then
						local attempts2 = 0

						while true do
							if not (attempts2 < 100) then
								task.wait(0.1)
								return
							else
								local y = context.position().Y
								local z2 = context.position().Z
								vector3 = Vector3.new(
									context.position().X + math.random(-x / 2, x / 2),
									y,
									z2 + math.random(-z / 2, z / 2)
								)
								attempts2 += 1
								if not isPathClear(vector3, constraints.avoid, true, true) then
									break
								end
							end
						end

						return vector3
					end
				else
					local attempts2 = 0

					while true do
						if not (attempts2 < 100) then
							task.wait(0.1)
							return
						else
							local y = context.position().Y
							local z2 = context.position().Z
							vector4 = Vector3.new(
								context.position().X + math.random(-x / 2, x / 2),
								y,
								z2 + math.random(-z / 2, z / 2)
							)
							attempts2 += 1
							if not isPathClear(vector4, constraints.avoid, true, constraints.rbc) then
								break
							end
						end
					end

					return vector4
				end

				task.wait(0.1)
				return
			else
				local y = context.position().Y
				local z2 = context.position().Z
				vector5 =
					Vector3.new(context.position().X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
				attempts += 1

				if not constraints.avoid then
					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					continue
				end

				if not constraints.range then
					if not isPathClear(vector5, constraints.avoid, true, constraints.rbc) then
						return vector5
					end

					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					continue
				end

				if not ((constraints.origin - vector5).magnitude < constraints.range) then
					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					continue
				end

				if not isPathClear(vector5, constraints.avoid, true, constraints.rbc) then
					return vector5
				end

				if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
					break
				end
			end
		end

		return vector5
	end

	local updateAvailableFields = function(forceUpdate)
		local autoquest = context.cfg().autoquest
		local bees = context.state().bees
		local rbc = context.cfg().rbc

		for _, fieldName in ipairs({
			"Blue Flower Field",
			"Clover Field",
			"Dandelion Field",
			"Sunflower Field",
			"Mushroom Field",
		}) do
			context.availableFields()[fieldName] = true

			if fieldName ~= "Clover Field" then
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						context.state().whitefields[fieldName] = 0
					else
						context.state().redfields[fieldName] = 0
					end
				else
					context.state().bluefields[fieldName] = 0
				end
			end
		end

		if bees >= 5 then
			for _, fieldName in ipairs({ "Bamboo Field", "Spider Field", "Strawberry Field" }) do
				context.availableFields()[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						context.state().whitefields[fieldName] = 5
					else
						context.state().redfields[fieldName] = 5
					end
				else
					context.state().bluefields[fieldName] = 5
				end
			end
		end

		if bees >= 10 then
			for _, fieldName in ipairs({ "Pineapple Patch", "Stump Field" }) do
				context.availableFields()[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						context.state().whitefields[fieldName] = 10
					else
						context.state().redfields[fieldName] = 10
					end
				else
					context.state().bluefields[fieldName] = 10
				end
			end
		end

		if bees >= 15 then
			for _, fieldName in ipairs({ "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" }) do
				context.availableFields()[fieldName] = true

				if fieldName ~= "Cactus Field" then
					local flowerZone = workspace.FlowerZones[fieldName]

					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
						if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
							context.state().whitefields[fieldName] = 15
						else
							context.state().redfields[fieldName] = 15
						end
					else
						context.state().bluefields[fieldName] = 15
					end
				end
			end
		end

		if bees >= 25 then
			for _, fieldName in ipairs({ "Mountain Top Field" }) do
				context.availableFields()[fieldName] = true
			end
		end

		if bees == 35 then
			for _, fieldName in ipairs({ "Coconut Field", "Pepper Patch" }) do
				context.availableFields()[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						context.state().whitefields[fieldName] = 35
					else
						context.state().redfields[fieldName] = 35
					end
				else
					context.state().bluefields[fieldName] = 35
				end
			end
		end

		for _, colorName in ipairs({ "blue", "red", "white" }) do
			if
				not (
					not forceUpdate
					and not (
						not autoquest["best" .. colorName .. "field"]
						or not context.availableFields()[autoquest["best" .. colorName .. "field"]]
					)
				)
			then
				local fieldList = {}

				for k, beeCount in pairs(context.state()[colorName .. "fields"]) do
					table.insert(fieldList, { name = k, bees = beeCount })
				end

				table.sort(fieldList, function(fieldA, fieldB)
					return fieldA.bees > fieldB.bees
				end)

				autoquest["best" .. colorName .. "field"] = fieldList[1].name
			end

			if
				not (
					not forceUpdate
					and not (
						not rbc["best" .. colorName .. "field"]
						or not context.availableFields()[rbc["best" .. colorName .. "field"]]
					)
				)
			then
				local fieldList = {}

				for k, beeCount in pairs(context.state()[colorName .. "fields"]) do
					table.insert(fieldList, { name = k, bees = beeCount })
				end

				table.sort(fieldList, function(fieldA, fieldB)
					return fieldA.bees > fieldB.bees
				end)

				rbc["best" .. colorName .. "field"] = fieldList[1].name
			end
		end
	end

	return setField, getFieldAt, isPathClear, randomFieldPosition, updateAvailableFields
end
