return function(context)
	local function pickDigitalMorphs(opts, tracked, autofarm)
		local target3, now, start3, target2, now2, start4

		if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
			for k, smileyEntry in pairs(tracked.dupedsmiley) do
				if type(k) == "number" then
					k = smileyEntry
				end

				target3 = k.Position - Vector3.new(0, 10, 0)
				now = os.clock()
				start3 = k.Name == true and k.Start or smileyEntry
				if
					not (context.cfg().autofarm.smileytime < now - start3)
					or (not opts.ignorefield or context.getFieldAt(target3)) and not (not opts.ignorefield and context.getFieldAt(
						target3
					) == context.currentField())
					or not (not opts.avoid or not context.isPathClear(target3, opts.avoid))
				then
					continue
				end
				return "Duped Smiley", k
			end

			if not context.buffs().Bear then
				for k, bearEntry in pairs(tracked.dupedbear) do
					if type(k) == "number" then
						k = bearEntry
					end

					target2 = k.Position - Vector3.new(0, 10, 0)
					now2 = os.clock()
					start4 = k.Name == true and k.Start or bearEntry
					if
						now2 - start4 > 10
						and not (
							(not opts.ignorefield or context.getFieldAt(target2))
								and not (not opts.ignorefield and context.getFieldAt(target2) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(target2, opts.avoid))
						)
					then
						return "Duped Bear", k
					end
				end
			end
		end
	end

	local function pickDigitalMorphsFinal(opts, tracked, autofarm)
		local target3, target2

		if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
			for k, smileyEntry in pairs(tracked.dupedsmiley) do
				if type(k) == "number" then
					k = smileyEntry
				end

				target3 = k.Position - Vector3.new(0, 10, 0)
				if
					not (context.cfg().autofarm.smileytime < os.clock() - (k.Name == true and k.Start or smileyEntry))
					or (not opts.ignorefield or context.getFieldAt(target3)) and not (not opts.ignorefield and context.getFieldAt(
						target3
					) == context.currentField())
					or not (not opts.avoid or not context.isPathClear(target3, opts.avoid))
				then
					continue
				end
				return "Duped Smiley", k
			end

			if not context.buffs().Bear then
				for k, bearEntry in pairs(tracked.dupedbear) do
					if type(k) == "number" then
						k = bearEntry
					end

					target2 = k.Position - Vector3.new(0, 10, 0)
					if
						os.clock() - (k.Name == true and k.Start or bearEntry) > 10
						and not (
							(not opts.ignorefield or context.getFieldAt(target2))
								and not (not opts.ignorefield and context.getFieldAt(target2) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(target2, opts.avoid))
						)
					then
						return "Duped Bear", k
					end
				end
			end
		end
	end

	return pickDigitalMorphs, pickDigitalMorphsFinal
end
