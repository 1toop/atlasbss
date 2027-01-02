return function(context)
	local function followPath(path)
		for _, waypoint in ipairs(path) do
			if not (not context.state().break1 and context.getHumanoid().Health ~= 0) then
				break
			end

			if not (waypoint.Label == "" or waypoint.Label == "Jump" or waypoint.Label == "Jump1") then
				context.handlers()[waypoint.Label](waypoint.Position)
				continue
			end
			local position2 = context.getRootPart().Position
			local stuckTime = 0

			if not (waypoint.Label ~= "Jump1" or not (context.getHumanoid().WalkSpeed > 55)) then
				task.wait(0.1)
			end

			if waypoint.Label == "Jump" or waypoint.Label == "Jump1" then
				local now = os.clock()

				while context.distanceTo(waypoint.Position, true) > 4 do
					if context.getHumanoid().Jump then
						if os.clock() - now < 4 then
							context.RunService.Heartbeat:Wait()
							continue
						end
						break
					elseif context.getHumanoid():GetState() == Enum.HumanoidStateType.Freefall then
						if os.clock() - now < 4 then
							context.RunService.Heartbeat:Wait()
							continue
						end
						break
					elseif context.getHumanoid():GetState() == Enum.HumanoidStateType.Landed then
						if os.clock() - now < 4 then
							context.RunService.Heartbeat:Wait()
							continue
						end
						break
					elseif context.localPlayer.Character:FindFirstChild("Glider") then
						if os.clock() - now < 4 then
							context.RunService.Heartbeat:Wait()
							continue
						end
					end

					break
				end

				if
					context.distanceTo(waypoint.Position, true) > 4
					or math.abs(position2.Y - waypoint.Position.Y) > 2
				then
					context.disableJumpRequests()
				end
			end

			context.getHumanoid():MoveTo(waypoint.Position)

			while context.distanceTo(waypoint.Position, true) > 4 do
				local dt = context.RunService.Heartbeat:Wait()
				if not dt then
					break
				end

				if context.state().break1 or context.getHumanoid().Health == 0 then
					return
				end

				if context.distanceTo(position2) >= 0.1 then
					stuckTime = 0
					position2 = context.getRootPart().Position
				else
					stuckTime += dt
					if stuckTime > 1 then
						context.stopMovement()
						return
					end
				end
			end
		end
	end

	local function travelTo(to, stepLabel)
		if context.getHumanoid().Health == 0 then
			error("return", 0)
		end

		context.waitForLanding()
		context.state().break1 = nil
		local cannon = context.cfg().vars.cannon
		local path, reason = context.findPath(context.getRootPart().Position, to, cannon)

		if reason == "gift_goal" or reason == "gift_start" then
			context.logger().warn("Path blocked by a gift", stepLabel and "(" .. stepLabel .. ")" or nil)
			task.wait(1)
			return
		end

		if not path and context.distanceTo(context.localPlayer.SpawnPos.Value.Position, true) > 9 then
			context.logger().warn("No path found", stepLabel and "(" .. stepLabel .. ")" or nil)
			context.getHumanoid().Health = 0
			context.localPlayer.CharacterAdded:Wait()
			task.wait(1)
			error("return", 0)
		elseif not path then
			context.logger().warn("No path found", stepLabel and "(" .. stepLabel .. ")" or nil)
			task.wait(1)
			error("return", 0)
		end

		local route
		if context.cfg().dev.drawpaths then
			route = context.drawRoute.Draw(context.getRootPart().Position, path)
		end

		if not route then
			followPath(path)
			return
		end

		local ok, err = pcall(followPath, path)
		context.drawRoute.Clear(route)
		if not ok then
			error(err, 0)
		end
	end

	local goTo = function(target, label)
		if context.distanceTo(target) > 10 then
			context.state().stopface = true

			if context.UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
				context.input.prepareInput()
				context.input.pressKey(Enum.KeyCode.LeftShift)
			end

			travelTo(target, label)

			if context.distanceTo(target) > 10 then
				error("return", 0)
			else
				context.state().stopface = nil
			end
		end
	end

	local goToField = function()
		if context.getFieldAt(context.getRootPart().Position) ~= context.currentField() then
			context.state().stopface = true

			if context.UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
				context.input.prepareInput()
				context.input.pressKey(Enum.KeyCode.LeftShift)
			end

			travelTo(
				context.position() + Vector3.new(0, 0, context.currentFieldName() == "Coconut Field" and -10 or 0),
				context.currentFieldName()
			)

			if context.getFieldAt(context.getRootPart().Position) ~= context.currentField() then
				local field = context.getFieldAt(context.getRootPart().Position)
				context.logger().warn("Failed to move to", context.currentFieldName())
				context.logger().warn("Player field", field and field.Name or "nil")
				error("return", 0)
			else
				context.state().stopface = nil
			end
		end
	end
	return goTo, goToField
end
