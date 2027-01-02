return function(farmState, context)
	local function clearSprinklers()
		farmState.field = nil
		farmState.puffshroom = nil
	end

	context.connections:Add("died", context.getHumanoid().Died:Connect(clearSprinklers))

	context.connections:Add(
		"char",
		context.localPlayer.CharacterAdded:Connect(function()
			clearSprinklers()
			context.setThreadCount(context.threadCount() + 1)

			context.connections:Add(context.threadCount(), context.getHumanoid().Died:Connect(clearSprinklers))
		end)
	)

	farmState.Place = function(farm, positions, sprinklerName)
		farm.field = nil
		farm.puffshroom = nil
		local field = context.currentField()
		local humanoid = context.getHumanoid()

		local function onField()
			return field
				and humanoid.Health > 0
				and context.currentField() == field
				and context.getFieldAt(context.getRootPart().Position) == field
		end

		if sprinklerName then
			for k in pairs(context.tracked().sprinklers) do
				if
					not (
						k.Name ~= sprinklerName
						or not k:FindFirstChild("Base")
						or context.getFieldAt(k.Base.Position) ~= context.currentField()
					)
				then
					break
				end
			end
		end

		for i, spot in ipairs(positions) do
			if not onField() then
				return false
			end
			local ok = nil

			for i2 = 1, 4 do
				ok = ok or pcall(context.walkTo, spot, true)
			end

			if not ok then
				error("return", 0)
			end

			if i > 1 then
				task.wait(0.1)
				context.disableJumpRequests()
				task.wait(0.2)
			else
				task.wait(0.1)
			end

			if not onField() then
				return false
			end

			context.gameApi():Event("PlayerActivesCommand", { Name = "Sprinkler Builder" })

			if #positions > 1 and i < #positions then
				task.wait(0.8)
			end
		end

		return not not onField()
	end

	farmState.Handle = function(farm)
		farm.puffshroom = nil
		local EquippedSprinkler = context.gameApi():Cache("EquippedSprinkler")
		local placed = nil

		if EquippedSprinkler == "The Supreme Saturator" or EquippedSprinkler == "Basic Sprinkler" then
			placed = farm:Place({
				context.cfg().autofarm.sprinklerpos == "Top"
						and context.position() + Vector3.new(0, 0, -context.vector().Z / 4)
					or context.cfg().autofarm.sprinklerpos == "Bottom" and context.position() + Vector3.new(
						0,
						0,
						context.vector().Z / 4
					)
					or context.position(),
			}, EquippedSprinkler)
		elseif EquippedSprinkler == "Silver Soakers" then
			local place = farm.Place
			local spots = {}
			local spotA = context.position() + Vector3.new(-12, 0, -12)
			local spotB = context.position() + Vector3.new(12, 0, 12)
			spots[1] = spotA
			spots[2] = spotB
			placed = place(farm, spots, EquippedSprinkler)
		elseif EquippedSprinkler ~= "Golden Gushers" then
			if EquippedSprinkler == "Diamond Drenchers" then
				local place = farm.Place
				local spots = {}
				local spotA = context.position() + Vector3.new(-16, 0, 0)
				local spotB = context.position() + Vector3.new(16, 0, 0)
				local spotC = context.position() + Vector3.new(0, 0, 16)
				local spotD = context.position() + Vector3.new(0, 0, -16)
				spots[1] = spotA
				spots[2] = spotB
				spots[3] = spotC
				spots[4] = spotD
				placed = place(farm, spots, EquippedSprinkler)
			end
		else
			local place = farm.Place
			local spots = {}
			local spotA = context.position() + Vector3.new(12, 0, -12)
			local spotB = context.position() + Vector3.new(-16, 0, -12)
			local spotC = context.position() + Vector3.new(0, 0, 12)
			spots[1] = spotA
			spots[2] = spotB
			spots[3] = spotC
			placed = place(farm, spots, EquippedSprinkler)
		end

		if placed then
			farm.field = context.currentFieldName()
		end
	end
end
