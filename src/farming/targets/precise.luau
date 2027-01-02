return function(context)
	return function(opts, tracked, autofarm, preciseCount, bestPrecise, scorchingStarAura, standInPrecise)
		local precision, preciseMarkActive, preciseMarkCount, name, isPurpleMark, preciseKind, preciseDistance, precise2Kind, ownGroup, otherMark, sameGroupMark, precise2Distance

		if not (not standInPrecise and not autofarm.farmprecise and not autofarm.farmprecisemark) then
			precision = context.buffs().Precision
			preciseMarkActive = autofarm.farmprecisemark
				and precision
				and precision.Text.Text == "x10"
				and precision.Percent.Size.Y.Scale > 0.5
			preciseMarkCount = 0

			if scorchingStarAura then
				for k in pairs(tracked.precisemark) do
					preciseMarkCount += 1
				end

				if preciseMarkCount < 3 then
					scorchingStarAura = false
				end
			end

			if not context.state().precise then
				for k in pairs(tracked.precise) do
					preciseCount += 1
					name = k.BrickColor.Name

					if not (name == "Flint" or context.touchedMarks[k]) then
						isPurpleMark = name == "Alder"
						preciseKind = standInPrecise and "Precise Convert"
							or isPurpleMark and preciseMarkActive and not scorchingStarAura and "Precise Purple"
							or (not preciseMarkActive or scorchingStarAura) and "Precise"

						if
							(not preciseKind or preciseKind == "Precise")
							and not isPurpleMark
							and not (not preciseMarkActive or scorchingStarAura)
						then
							if not opts.avoid then
								opts.avoid = {}
							end

							opts.avoid[k] = 7
						end

						if preciseKind then
							if
								not (
									(not opts.ignorefield or context.getFieldAt(k.Position))
										and not (not opts.ignorefield and context.getFieldAt(k.Position) == context.currentField())
									or not (not opts.avoid or not context.isPathClear(k.Position, opts.avoid))
								)
							then
								preciseDistance = context.distanceTo(k.Position, true)

								if not bestPrecise or preciseDistance < bestPrecise.d then
									bestPrecise = { name = preciseKind, d = preciseDistance, v = k }
								end
							end
						end
					end
				end
			else
				for k, preciseMark in pairs(tracked.precise2) do
					preciseCount += 1

					if not preciseMark.Touched and not context.touchedMarks[preciseMark] then
						precise2Kind = standInPrecise and "Precise2Convert"
							or preciseMark.Mark and preciseMarkActive and not scorchingStarAura and "Precise2Purple"
							or (not preciseMarkActive or scorchingStarAura) and "Precise2"

						if precise2Kind ~= "Precise2Convert" then
							ownGroup = tracked.precisegroup[k]

							for k2, groupValue in pairs(tracked.precisegroup) do
								if ownGroup ~= groupValue then
									if not (not preciseMarkActive or scorchingStarAura) then
										otherMark = tracked.precise2[k2]

										if
											not (
												not otherMark
												or not (
													not otherMark.Mark
													and not otherMark.Touched
													and not context.touchedMarks[otherMark]
												)
											)
										then
											if not opts.avoid then
												opts.avoid = {}
											end

											opts.avoid[otherMark] = 7
										end
									end
								else
									sameGroupMark = tracked.precise2[k2]

									if
										not (
											not sameGroupMark
											or not (not sameGroupMark.Mark and sameGroupMark.Touched)
										)
									then
										precise2Kind = "Precise2All"
									end
								end
							end
						end

						if
							(not precise2Kind or precise2Kind == "Precise2")
							and not preciseMark.Mark
							and not (not preciseMarkActive or scorchingStarAura)
						then
							if not opts.avoid then
								opts.avoid = {}
							end

							opts.avoid[preciseMark] = 7
						end

						if precise2Kind then
							if
								not (
									(not opts.ignorefield or context.getFieldAt(preciseMark.Position))
										and not (not opts.ignorefield and context.getFieldAt(preciseMark.Position) == context.currentField())
									or not (not opts.avoid or not context.isPathClear(preciseMark.Position, opts.avoid))
								)
							then
								precise2Distance = context.distanceTo(preciseMark.Position, true)

								if not bestPrecise or precise2Distance < bestPrecise.d then
									bestPrecise = { name = precise2Kind, d = precise2Distance, v = preciseMark }
								end
							end
						end
					end
				end
			end
		end

		return preciseCount, bestPrecise, scorchingStarAura
	end
end
