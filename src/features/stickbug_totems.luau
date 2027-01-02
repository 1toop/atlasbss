return function(context)
	local function destroyTotems()
		for totem, pending in pairs(context.tracked().totems) do
			if not context.cfg().stickbug.destroytotems then
				return
			end

			if not pending or type(pending) == "number" and os.clock() < pending then
				continue
			end

			local part = totem:FindFirstChild("Part")
			local field = part and context.getFieldAt(part.Position)

			if field and context.availableFields[field.Name] then
				context.setField(field.Name)
				local now = os.clock()

				while
					context.cfg().stickbug.destroytotems
					and part.Parent
					and part.Parent.Parent
					and context.getHumanoid().Health > 0
					and os.clock() - now < 180
				do
					if
						not context.RunService.Heartbeat:Wait()
						or not context.cfg().stickbug.destroytotems
						or not part.Parent
						or not part.Parent.Parent
						or context.getHumanoid().Health == 0
					then
						break
					end

					if
						not context.cfg().convert.convertHoney and not context.cfg().convert.convertHiveBalloon
						or not context.shouldConvert(true)
					then
						context.setField(field.Name)
						local ok, err = pcall(context.goToField)

						if not ok then
							if err ~= "return" then
								error(err, 0)
							end

							if
								context.cfg().stickbug.destroytotems
								and context.tracked().totems[totem]
								and part.Parent
								and part.Parent.Parent
							then
								context.tracked().totems[totem] = os.clock() + 15
							end
							return
						end

						if not context.cfg().stickbug.destroytotems then
							return
						end

						if not part.Parent or not part.Parent.Parent or context.getHumanoid().Health == 0 then
							break
						end

						if context.cfg().combat.avoidmobs then
							context.getAggroMobs()
						end

						if not (not context.cfg().autofarm.autosprinkler or context.farmState.field == field.Name) then
							context.farmState:Handle()
						end

						if context.cfg().face.shiftlock then
							context.input:handleShiftLock(true)
						end

						if field.Name ~= "Mountain Top Field" or not context.tracked().mondo then
							context.farmStep({ skipoverlap = true })
						else
							context.handleMondoChick(true)
						end
					elseif context.shouldConvert() then
						context.convertHoney()
					end
				end

				if context.getHumanoid().Health == 0 then
					return
				end

				if context.tracked().totems[totem] then
					if not part.Parent or not part.Parent.Parent then
						context.tracked().totems[totem] = false
					elseif os.clock() - now >= 180 then
						context.tracked().totems[totem] = os.clock() + 15
					end
				end

				if
					context.cfg().stickbug.destroytotems
					and context.cfg().stickbug.loot
					and (not part.Parent or not part.Parent.Parent)
				then
					local now2 = os.clock()

					while
						context.cfg().stickbug.destroytotems
						and context.getHumanoid().Health > 0
						and os.clock() - now2 < 6
					do
						if not context.RunService.Heartbeat:Wait() or not context.cfg().stickbug.destroytotems then
							break
						end
						context.setField(field.Name)
						context.goToField()

						if not context.cfg().stickbug.destroytotems then
							return
						end
						context.farmStep({ loot = true, loot2 = true })
					end
				end
				return
			end
		end
	end

	return destroyTotems
end
