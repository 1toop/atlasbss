return function(context)
	local collectObject, collectTarget

	collectObject = function(object, trackedKey, reachDistance, longTimeout, keepMoving, _, cloudMode, hasId)
		if (reachDistance or 5) < context.distanceTo(object.Position, true) then
			context.getHumanoid():MoveTo(object.Position)
		end

		local now = os.clock()

		while true do
			if cloudMode then
				if not ((context.buffs().Cloud and context.buffs().Cloud.Size.Y.Scale or 0) < 0.8) then
					return
				end
			end

			if not context.RunService.Heartbeat:Wait() then
				return
			end

			if
				not (
					(object.Name == true or object.Parent)
					and (
						object.Name ~= true
						or not trackedKey
						or not (
							not hasId and not context.tracked()[trackedKey][object]
							or not (not hasId or context.tracked()[trackedKey][object.ID])
						)
					)
				)
			then
				break
			end

			if (longTimeout and 5 or 3) < os.clock() - now then
				break
			end

			if not longTimeout then
				if context.distanceTo(object.Position, true) < (reachDistance or 5) then
					break
				end
			end

			if
				not (not keepMoving or not (not cloudMode or not not (context.distanceTo(object.Position, true) > 6)))
			then
				context.getHumanoid():MoveTo(object.Position)
			end
		end

		if not trackedKey then
			context.touchedMarks[object] = true

			task.delay(3, function()
				context.touchedMarks[object] = nil
			end)
		elseif trackedKey ~= "flames" then
			context.tracked()[trackedKey][object.Name == true and hasId and object.ID or object] = nil
		end

		return true
	end

	local function waitUntilNear(part)
		local now = os.clock()

		while true do
			if not context.RunService.Heartbeat:Wait() then
				return
			else
				if not part.Parent or os.clock() - now > 3 or context.distanceTo(part.Position, true) < 2 then
					break
				end
				context.getHumanoid():MoveTo(part.Position)
			end
		end

		context.touchedMarks[part] = true

		task.delay(1, function()
			context.touchedMarks[part] = nil
		end)

		return true
	end

	local dodgePrecise, followPrecise, dodgeMarks, followMarks = require("@s/farming/collector/precise")(context)

	local function fieldCorners()
		local x = context.vector().X
		local z = context.vector().Z
		local v133 = context.position().Z - z / 2
		local vector2 = Vector3.new(context.position().X - x / 2, context.getRootPart().Position.Y, v133)
		local v134 = context.position().Z + z / 2
		local vector3 = Vector3.new(context.position().X + x / 2, context.getRootPart().Position.Y, v134)
		local v135 = context.position().Z + z / 2
		local vector4 = Vector3.new(context.position().X - x / 2, context.getRootPart().Position.Y, v135)
		local v136 = context.position().Z - z / 2
		local vector5 = Vector3.new(context.position().X + x / 2, context.getRootPart().Position.Y, v136)
		local target3 = context.distanceTo(vector2) > context.distanceTo(vector3) and vector2 or vector3
		local target2 = context.distanceTo(vector4) > context.distanceTo(target3) and vector4 or target3
		local target = context.distanceTo(vector5) > context.distanceTo(target2) and vector5 or target2

		if context.distanceTo(target) > 4 then
			context.getHumanoid():MoveTo(target)
		end

		local triangulating = true
		local now = os.clock()

		while not (not triangulating or not (os.clock() - now < 3)) do
			if not context.RunService.Heartbeat:Wait() then
				break
			end
			task.wait(0.2)
			triangulating = nil

			for k in pairs(context.tracked().triangulate) do
				triangulating = true
			end
		end

		return true
	end

	local function walkOnto(targetObject, trackedKey)
		if context.distanceTo(targetObject.Position, true) > 4 then
			context.getHumanoid():MoveTo(targetObject.Position)
		end

		local now = os.clock()

		while true do
			if not context.RunService.Heartbeat:Wait() then
				return
			else
				if
					os.clock() - now > 6
					or not (
						(targetObject.Name == true or targetObject.Parent)
						and (targetObject.Name ~= true or context.tracked()[trackedKey][targetObject.ID])
						and (
							targetObject.Name == true
							or not (targetObject.Attachment.BillboardGuiBack.FrontCircle1.Rotation < 90)
						)
					)
				then
					break
				end

				if targetObject.Name ~= true or not targetObject.ChargeStart then
					continue
				end
				local chargeStart = targetObject.ChargeStart
				if os.clock() - chargeStart > 1 then
					break
				end
			end
		end

		context.tracked()[trackedKey][targetObject] = nil
		return true
	end

	local function collectToken(token)
		context.getHumanoid():MoveTo(token.Position)
		local deadline = os.clock() + 1 + context.distanceTo(token.Position, true) / context.getHumanoid().WalkSpeed
		local now = os.clock()

		while true do
			if
				not context.RunService.Heartbeat:Wait()
				or not ((token.Name == true or token.Parent) and not (context.distanceTo(token.Position) > 200))
			then
				return
			elseif
				not (
					not (context.distanceTo(token.Position, true) < 4)
					and not (deadline < os.clock())
					and not (os.clock() - now > 4)
				)
			then
				break
			end
		end

		context.tracked().tokenlink[token] = nil
		context.tracked().tokens[token] = nil
		return true
	end

	local function collectLob(lob)
		local moving = nil

		while
			context.cfg().autofarm.farmlobs
			and context.tracked().lobs[lob.ID] == lob
			and os.clock() < lob.End
			and context.getHumanoid().Health > 0
		do
			if context.distanceTo(lob.Position, true) >= 4 then
				if not moving then
					context.getHumanoid():MoveTo(lob.Position)
					moving = true
				end
			elseif moving ~= false then
				context.getHumanoid():MoveTo(context.getRootPart().Position)
				moving = false
			end

			if not context.RunService.Heartbeat:Wait() then
				break
			end
		end

		if context.getHumanoid().Health > 0 then
			context.getHumanoid():MoveTo(context.getRootPart().Position)
		end
		return true
	end

	collectTarget = function(options)
		local targetKind, targetObject = context.pickTarget()(options)
		if targetKind == "Lob" then
			return collectLob(targetObject)
		end

		if targetKind == "Token" then
			return collectToken(targetObject)
		end

		if targetKind == "Shower" then
			return context.collectObject()(targetObject, "showers", 5, true)
		end

		if targetKind == "Combo Coconut" then
			return context.collectObject()(targetObject, "combococonuts", 10, true)
		end

		if targetKind == "Coconut" then
			return context.collectObject()(targetObject, "coconuts", 10, true)
		end

		if targetKind == "Precise Convert" then
			return followPrecise(targetObject, options)
		end

		if targetKind == "Precise Purple" then
			return dodgePrecise(targetObject, options)
		end

		if targetKind == "Precise" then
			return context.collectObject()(targetObject, "precise", 6)
		end

		if targetKind == "Precise2Convert" then
			return followMarks(targetObject, options)
		end

		if targetKind == "Precise2Purple" then
			return dodgeMarks(targetObject, options)
		end

		if targetKind == "Precise2" or targetKind == "Precise2All" then
			return context.collectObject()(targetObject, nil, 6, nil, nil, nil, nil, true)
		end

		if targetKind == "Puppy Ball" then
			return waitUntilNear(targetObject)
		end

		if targetKind == "Duped Smiley" then
			return walkOnto(targetObject, "dupedsmiley")
		end

		if targetKind == "Duped Bear" then
			return walkOnto(targetObject, "dupedbear")
		end

		if targetKind == "Duped" then
			return walkOnto(targetObject, "dupedtokens")
		end

		if targetKind == "Petal" then
			context.getHumanoid():MoveTo(targetObject.Position)
			return true
		end

		if targetKind == "Cloud" then
			return context.collectObject()(targetObject, nil, 10, true, true, nil, true)
		end

		if targetKind == "Fuzz" then
			return context.collectObject()(targetObject, "fuzzbombs", 2, nil, true)
		end

		if targetKind == "Bubble" then
			return context.collectObject()(targetObject, "bubbles", 8.5, nil, nil, nil, nil, true)
		end

		if targetKind == "Flame" then
			return context.collectObject()(targetObject, "flames")
		end

		if targetKind == "Triangulate" then
			return fieldCorners()
		end

		if not targetKind then
			return
		end
		return context.collectObject()(targetObject)
	end

	return collectObject, collectTarget
end
