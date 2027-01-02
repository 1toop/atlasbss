return function(context)
	local function pickDigitalTokens(opts, tracked, autofarm, bestTarget)
		local target, now3, start5, duped, match, icon2, dupedDistance

		if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
			for k, dupedtoken in pairs(tracked.dupedtokens) do
				if type(k) == "number" then
					k = dupedtoken
				end

				target = k.Position - Vector3.new(0, 10, 0)
				now3 = os.clock()
				start5 = k.Name == true and k.Start or dupedtoken.time

				if now3 - start5 > 2 then
					if not opts.dupedtokensquest then
						duped = context.tokenPriority.duped
						match = string.match
						icon2 = k.Name == true and k.Icon or dupedtoken.decal.Texture
						if not duped[match(icon2, "%d+")] then
							continue
						end
					end

					if
						not (
							(not opts.ignorefield or context.getFieldAt(target))
								and not (not opts.ignorefield and context.getFieldAt(target) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(target, opts.avoid))
						)
					then
						dupedDistance = context.distanceTo(target, true)

						if not bestTarget or dupedDistance < bestTarget.d then
							bestTarget = { d = dupedDistance, v = k }
						end
					end
				end
			end

			if bestTarget then
				return "Duped", bestTarget.v
			end
		end

		return nil, nil, bestTarget
	end

	local function pickDigitalTokensFinal(opts, tracked, autofarm, bestTarget)
		local target, dupedDistance

		if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
			for k, dupedtoken in pairs(tracked.dupedtokens) do
				if type(k) == "number" then
					k = dupedtoken
				end

				target = k.Position - Vector3.new(0, 10, 0)

				if os.clock() - (k.Name == true and k.Start or dupedtoken.time) > 2 then
					if not opts.dupedtokensquest then
						if
							not context.tokenPriority.duped[string.match(
								k.Name == true and k.Icon or dupedtoken.decal.Texture,
								"%d+"
							)]
						then
							continue
						end
					end

					if
						not (
							(not opts.ignorefield or context.getFieldAt(target))
								and not (not opts.ignorefield and context.getFieldAt(target) == context.currentField())
							or not (not opts.avoid or not context.isPathClear(target, opts.avoid))
						)
					then
						dupedDistance = context.distanceTo(target, true)

						if not bestTarget or dupedDistance < bestTarget.d then
							bestTarget = { d = dupedDistance, v = k }
						end
					end
				end
			end

			if bestTarget then
				return "Duped", bestTarget.v
			end
		end

		return nil, nil, bestTarget
	end

	return pickDigitalTokens, pickDigitalTokensFinal
end
