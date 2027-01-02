return function(context)
	local function instantConvert()
		if context.cfg().convert.instantType["Honey Wreath"] then
			if
				not context.gameApi():IsRbcRoundRunning()
				and not (
					not context.toyUse():Do("Honey Wreath", true)
					or not (
						not context.cfg().convert.convertField
						or not (
							(
								not context.currentField()
								or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
							)
							and not (context.distanceTo(workspace.Toys["Honey Wreath"].Platform.Position) < 20)
						)
					)
				)
			then
				local v123 = context.toyUse():Do("Honey Wreath")

				if v123 ~= "error" then
					if v123 then
						return true
					end
				else
					context.cfg().convert.instantType["Honey Wreath"] = nil
					context.controls["Instant Convert Type"].Set(context.cfg().convert.instantType)
				end
			end
		end

		if
			not context.cfg().convert.instantType["Micro Converter"]
			or not context.currentField()
			or context.getFieldAt(context.getRootPart().Position) ~= context.currentField()
			or not context.inventory():Use("Micro-Converter", true)
		then
			if
				not context.cfg().convert.instantType["Ticket Converters"]
				or not context.inventory():Has({ Ticket = 1 })
				or (
						not context.toyUse():Do("Instant Converter", true)
						or not (
							(
								not context.cfg().convert.convertField
								or not (
									(
										not context.currentField()
										or context.getFieldAt(context.getRootPart().Position)
											~= context.currentField()
									)
									and not (
										context.distanceTo(workspace.Toys["Instant Converter"].Platform.Position)
										< 20
									)
								)
							) and context.toyUse():Do("Instant Converter")
						)
					)
					and not (not not (context.state().bees >= 10) and not (not context
						.toyUse()
						:Do("Instant Converter B", true) or not ((not context.cfg().convert.convertField or not ((not context.currentField() or context.getFieldAt(
						context.getRootPart().Position
					) ~= context.currentField()) and not (context.distanceTo(
						workspace.Toys["Instant Converter B"].Platform.Position
					) < 20))) and context.toyUse():Do("Instant Converter B"))) or not not (context.state().bees >= 25) and not (not context
						.toyUse()
						:Do("Instant Converter C", true) or not ((not context.cfg().convert.convertField or not ((not context.currentField() or context.getFieldAt(
						context.getRootPart().Position
					) ~= context.currentField()) and not (context.distanceTo(
						workspace.Toys["Instant Converter C"].Platform.Position
					) < 20))) and context.toyUse():Do("Instant Converter C"))))
			then
				return
			end
			return true
		end

		context.cache().Materials.microconverter = os.time()
		return true
	end

	local bagPercent = function()
		local bagFillPercent = context.localPlayer.CoreStats.Pollen.Value
			/ context.localPlayer.CoreStats.Capacity.Value
			* 100

		if context.cfg().convert.waitBeforeConverting then
			if not context.state().lastfullbag and context.cfg().convert.convertHoneyAt <= bagFillPercent then
				context.state().lastfullbag = os.clock()
			elseif bagFillPercent < context.cfg().convert.convertHoneyAt then
				context.state().lastfullbag = nil
			end
		end

		return bagFillPercent
	end

	local function getHiveBalloon()
		for _, child in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
			local BalloonRoot = child:FindFirstChild("BalloonRoot")
			if not BalloonRoot then
				continue
			end

			if BalloonRoot.Position.X ~= context.localPlayer.SpawnPos.Value.Position.X then
				continue
			end
			return true
		end
	end

	return instantConvert, bagPercent, getHiveBalloon
end
