return function(context)
	local farmStep, walkPattern, farmFor

	farmStep = function(options, allowBoostTravel)
		if not options.rbc then
			local action = context.maintainBoostQuick()
			local previousField = context.currentFieldName()
			if action == "travel" and allowBoostTravel and previousField then
				local ok, result = pcall(context.maintainBoostNow)
				context.setField(previousField)
				if not ok then
					error(result, 0)
				end
				if context.cfg().autofarm.enabled and not context.state().stop then
					context.goToField()
				end
			end
		end
		if
			not context.collectTarget()(options)
			and not options.ignoreflower
			and (not context.nextMoveTime() or context.nextMoveTime() < os.clock())
		then
			local target = context.randomFieldPosition(options)

			if
				not target
				or not options.loot
					and not options.skipoverlap
					and not (not context.cfg().autofarm.farmballoons2 and not context.cfg().autofarm.farmmarks or context.questTasks:check(
						target
					))
			then
				context.setNextMoveTime(os.clock() + 0.2)
			else
				local distance = context.distanceTo(target, true)

				if distance > 5 then
					local travelTime = distance / context.getHumanoid().WalkSpeed
					context.setNextMoveTime(os.clock() + (travelTime > 1 and 1 or travelTime))
					context.getHumanoid():MoveTo(target)
				else
					context.setNextMoveTime(os.clock() + 0.2)
				end
			end
		end
	end

	walkPattern = function()
		local x = context.vector().X
		local z = context.vector().Z
		local pattern = context.patterns[context.cfg().autofarm.pattern]
		local startCorner = context.cfg().autofarm.patternstart == "Top Left" and 1
			or context.cfg().autofarm.patternstart == "Top Right" and 2
			or context.cfg().autofarm.patternstart == "Bottom Left" and 3
			or context.cfg().autofarm.patternstart == "Bottom Right" and 4
			or 5
		local target = startCorner == 1

		if target then
			local v138 = context.position().Z - z / 2 + pattern[4]
			target = Vector3.new(context.position().X - x / 2 + pattern[3], context.getRootPart().Position.Y, v138)
		end

		if not target then
			target = startCorner == 2

			if target then
				local v138 = context.position().Z - z / 2 + pattern[4]
				target = Vector3.new(context.position().X + x / 2 - pattern[3], context.getRootPart().Position.Y, v138)
			end
		end

		if not target then
			target = startCorner == 3

			if target then
				local v138 = context.position().Z + z / 2 - pattern[4]
				target = Vector3.new(context.position().X - x / 2 + pattern[3], context.getRootPart().Position.Y, v138)
			end
		end

		if not target then
			target = startCorner == 4

			if target then
				local v138 = context.position().Z + z / 2 - pattern[4]
				target = Vector3.new(context.position().X + x / 2 - pattern[3], context.getRootPart().Position.Y, v138)
			end
		end

		if not target then
			local v138 = context.position().Z - pattern[2]
			target = Vector3.new(context.position().X - pattern[1], context.getRootPart().Position.Y, v138)
		end

		local function applyMoves(moveString)
			local directions = string.match(moveString, "%a+") or ""
			local stepSize = (directions == "NW" or directions == "NE" or directions == "SW" or directions == "SE")
					and 5
				or 10
			local stepCount = string.match(moveString, "%d+%.?%d*") or 1

			string.gsub(directions, ".", function(direction)
				if startCorner == 2 then
					target += Vector3.new(
						(direction == "E" and -stepCount or direction == "W" and stepCount or 0) * stepSize,
						0,
						(direction == "N" and -stepCount or direction == "S" and stepCount or 0) * stepSize
					)
				elseif startCorner ~= 3 then
					if startCorner ~= 4 then
						target += Vector3.new(
							(direction == "E" and stepCount or direction == "W" and -stepCount or 0) * stepSize,
							0,
							(direction == "N" and -stepCount or direction == "S" and stepCount or 0) * stepSize
						)
					else
						target += Vector3.new(
							(direction == "E" and -stepCount or direction == "W" and stepCount or 0) * stepSize,
							0,
							(direction == "N" and stepCount or direction == "S" and -stepCount or 0) * stepSize
						)
					end
				else
					target += Vector3.new(
						(direction == "E" and stepCount or direction == "W" and -stepCount or 0) * stepSize,
						0,
						(direction == "N" and stepCount or direction == "S" and -stepCount or 0) * stepSize
					)
				end
			end)

			return target
		end

		for i, move in ipairs(pattern) do
			if context.getHumanoid().Health == 0 then
				error("return", 0)
			elseif i ~= 1 then
				if i > 4 then
					context.walkTo(applyMoves(move), true, 0)
				end
			else
				context.walkTo(target, true, 0)
			end
		end
	end

	farmFor = function(options, maxCount, interval)
		local now = os.clock()
		local stepsDone = 0

		while stepsDone <= maxCount do
			if not context.RunService.Heartbeat:Wait() then
				break
			end

			if not ((interval or 1.2) < os.clock() - now) then
				if context.getHumanoid().Health == 0 then
					error("return", 0)
				end
			else
				stepsDone += 1
			end

			context.farmStep()(options)
		end
	end

	return farmStep, walkPattern, farmFor
end
