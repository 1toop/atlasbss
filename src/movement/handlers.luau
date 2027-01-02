return function(context)
	context.handlers()["Pineapple Patch"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(1.85)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint + Vector3.new(0, 0, 20))
		task.wait(3)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Stump Field"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(1.85)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(5.4)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Treat Dispenser"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(1.6)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(2.3)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Badge Guild"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.95)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(4.7)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Cactus Field"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.95)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(2.7)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Honey Bee"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(1.15)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(6)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Mythic Meteor Shower"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.95)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		context.waitForLanding()
	end

	context.handlers()["Pine Tree Forest"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.925)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(5)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Polar Bear"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(1.2)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(1.4)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Pumpkin Patch"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.95)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(3.5)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers()["Rose Field"] = function(waypoint)
		context.useToyAt("Red Cannon", "Fire the Red Cannon")
		task.wait(0.55)
		context.input.pressKey(Enum.KeyCode.Space)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(3)
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers().DiamondGlider = function(waypoint)
		task.wait(0.3)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.3)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(2.8)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.getHumanoid():MoveTo(context.getRootPart().Position)
		context.waitForLanding()
	end

	context.handlers().Diamond1 = function()
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.45)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Diamond2 = function()
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.5)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Diamond3 = function()
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Diamond4 = function()
		context.walkTo(Vector3.new(-340, 132, -378), true, 5)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Diamond5 = function()
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.5)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Diamond6 = function()
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame =
			CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.45)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		context.input.prepareInput()
		context.input.pressKey(Enum.KeyCode.Space)
		context.waitForLanding()
	end

	context.handlers().Drop = function()
		task.wait(0.5)
		context.waitForLanding()
	end

	context.handlers().Wait = function(waypoint)
		task.wait(0.2)
		context.getHumanoid():MoveTo(waypoint)
		task.wait(0.2)
		context.getHumanoid():MoveTo(waypoint + Vector3.new(0, 0, 2))
		task.wait(0.2)
	end

	context.handlers()["Glue Dispenser"] = function(target)
		if context.distanceTo(target) > 500 then
			context.goTo()(
				workspace.Toys["Gummy Bee Claimer"].Platform.Position + Vector3.new(-2, 0, 8),
				"Gummy Bee Claimer"
			)

			if context.cfg().vars.movement == "Tween" then
				task.wait(0.2)
			end

			context.waitForLanding()
			context.disableJumpRequests()
			task.wait(1)
			context.inventory():Use("Gumdrops")
			local now = os.clock()

			while context.distanceTo(target) > 500 and os.clock() - now < 4 do
				context.RunService.Heartbeat:Wait()
			end

			if context.distanceTo(target) > 500 then
				error("return", 0)
			end
		end

		context.walkTo(target, true, 10)
	end

	context.handlers().MultiJump = function(target)
		local now = os.clock()

		while context.distanceTo(target, true) > 8 do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			if os.clock() - now > 2 or context.getHumanoid().Health == 0 then
				error("return", 0)
			else
				context.getHumanoid():MoveTo(target)
				local y = target.Y

				if math.abs(context.getRootPart().Position.Y - y) > 2 then
					context.disableJumpRequests()
				end
			end
		end
	end

	context.handlers().CoconutJump = function(target)
		local now = os.clock()

		while true do
			local heartbeat

			if context.distanceTo(target, true) > 4 then
				heartbeat = context.RunService.Heartbeat

				if heartbeat:Wait() then
					if os.clock() - now > 2 or context.getHumanoid().Health == 0 then
						error("return", 0)
					else
						context.getHumanoid():MoveTo(target)
						context.disableJumpRequests()
					end

					continue
				end

				break
			end

			local y = target.Y

			if math.abs(context.getRootPart().Position.Y - y) > 2 then
				heartbeat = context.RunService.Heartbeat

				if heartbeat:Wait() then
					if os.clock() - now > 2 or context.getHumanoid().Health == 0 then
						error("return", 0)
					else
						context.getHumanoid():MoveTo(target)
						context.disableJumpRequests()
					end

					continue
				end
			end

			break
		end
	end

	context.handlers().KingBeetle = function()
		if not workspace.Decorations.Misc:FindFirstChild("Blue Flower 5") then
			context.walkTo(Vector3.new(219, 2, 125), true, 0)
			task.wait(0.35)
			context.disableJumpRequests()
			context.walkTo(Vector3.new(219, 2, 150), true)
		else
			context.walkTo(Vector3.new(227, 2, 120), true, 0)
			task.wait(0.35)
			context.disableJumpRequests()
			context.walkTo(Vector3.new(219, 18, 132), true)
			context.walkTo(Vector3.new(219, 2, 150), true)
		end
	end

	context.handlers().Night = function(waypoint)
		task.wait(0.25)
		context.disableJumpRequests()
		context.getHumanoid():MoveTo(waypoint)
		task.wait(1)
	end

	context.handlers().BluePortal = function()
		context.useToyAt("Blue Portal", "Enter the Portal")
	end

	context.handlers().RedPortal = function()
		context.useToyAt("Red Portal", "Enter the Portal")
	end

	context.handlers().BlueCannon = function()
		context.useToyAt("Blue Cannon", "Fire the Blue Cannon")
	end

	context.handlers().YellowCannon = function()
		context.useToyAt("Yellow Cannon", "Fire the Yellow Cannon")
	end

	context.handlers().Slingshot = function()
		context.useToyAt("Slingshot", "Use the Slingshot")
	end
	return function()
		context.handlers()["20BeeGate"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.6)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(5)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Bamboo Field"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(1.25)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(2)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Blue Flower Field"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.7)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(3.3)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Blue HQ"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.7)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(4.4)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Brown Bear"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(1.4)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(6)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Clover Field"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.5)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(4)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Mountain Top Field"] = function()
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(2.25)
		end

		context.handlers()["Spider Field"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.9)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(0.3)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Star Hall"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.75)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(4.15)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end

		context.handlers()["Strawberry Field"] = function(waypoint)
			context.useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(0.7)
			context.input.pressKey(Enum.KeyCode.Space)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(waypoint)
			task.wait(1.8)
			context.input.pressKey(Enum.KeyCode.Space)
			context.getHumanoid():MoveTo(context.getRootPart().Position)
			context.waitForLanding()
		end
	end
end
