return function(context)
	local function claimHiveSlot(slotIndex)
		local hive = workspace.Honeycombs:FindFirstChild("Hive" .. slotIndex)

		if not (not hive or hive.Owner.Value) then
			for i = 1, 4 do
				if pcall(context.goTo, hive.patharrow.Base.Position, "Hive") then
					break
				end

				if i ~= 4 then
					continue
				end
				return
			end

			if context.input:pressActivateButton() == "Claim Hive" then
				context.input:pressActivateButton(true)
				local now = os.clock()

				while not context.localPlayer:FindFirstChild("Honeycomb") and os.clock() - now < 2 do
					context.RunService.Heartbeat:Wait()
				end
			end
		end
	end

	local claimHive = function()
		if _G.disablehive then
			context.state().bees = 35
			return
		end

		while not context.localPlayer:FindFirstChild("Honeycomb") and context.cfg() do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			if not _G.hive then
				for i = 6, 1, -1 do
					if not context.localPlayer:FindFirstChild("Honeycomb") then
						claimHiveSlot(i)
						continue
					end
					break
				end
			else
				claimHiveSlot(_G.hive)

				if not context.localPlayer:FindFirstChild("Honeycomb") then
					for i = 1, 6 do
						if not context.localPlayer:FindFirstChild("Honeycomb") then
							claimHiveSlot(i)
							continue
						end
						break
					end
				end
			end
		end

		while context.localPlayer.SpawnPos.Value.Position.Y < 0 do
			context.RunService.Heartbeat:Wait()
		end

		if not context.cfg() then
			return
		end
		context.state().hive = context.localPlayer.Honeycomb.Value
		local gates = workspace.Gates
		local gate35 = gates:FindFirstChild("35 Bee Gate")
		local gate30 = gates:FindFirstChild("30 Bee Gate")
		local gate25 = gates:FindFirstChild("25 Bee Gate")
		local gate20 = gates:FindFirstChild("20 Bee Gate")
		local gate15 = gates:FindFirstChild("15 Bee Gate")
		local gate10 = gates:FindFirstChild("10 Bee Gate")
		local gate5 = gates:FindFirstChild("5 Bee Gate")
		local DapperShop = gates:FindFirstChild("Dapper Shop")
		local BlueHQGate = gates:FindFirstChild("Blue HQ Gate")
		local RedHQGate = gates:FindFirstChild("Red HQ Gate")

		if not (not DapperShop or DapperShop.Door.CanCollide) then
			context.state().dapper = true
		end

		if not (not BlueHQGate or BlueHQGate.Door.CanCollide) then
			context.state().bluehq = true
		end

		if not (not RedHQGate or RedHQGate.Door.CanCollide) then
			context.state().redhq = true
		end

		if not (not gate35 or gate35.Door.CanCollide) then
			context.state().bees = 35
		elseif not (not gate30 or gate30.Door.CanCollide) then
			context.state().bees = 30
		elseif not (not gate25 or gate25.Door.CanCollide) then
			context.state().bees = 25
		elseif not (not gate20 or gate20.Door.CanCollide) then
			context.state().bees = 20
		elseif not (not gate15 or gate15.Door.CanCollide) then
			context.state().bees = 15
		elseif not gate10 or gate10.Door.CanCollide then
			if not gate5 or gate5.Door.CanCollide then
				context.state().bees = 0
			else
				context.state().bees = 5
			end
		else
			context.state().bees = 10
		end
	end

	return claimHive
end
