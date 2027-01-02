return function(context)
	local farmPriorityMasks = {
		["Combo Coconuts"] = { combococonuts = true, comboamount = true },
		["Showers"] = { showers = true },
		["Precise"] = { precise = true, precise2 = true, precisegroup = true, precisemark = true },
		["Digital Smiley"] = { dupedsmiley = true },
		["Digital Bear Morphs"] = { dupedbear = true },
		["Petals"] = { petals = true },
		["Digital Tokens"] = { dupedtokens = true },
		["Puppy Ball"] = { puppyball = true },
		["Coconuts"] = { coconuts = true },
		["Token Link"] = { tokenlink = true },
		["Priority Tokens"] = { tokens = true },
		["Clouds"] = { clouds = true },
		["Fuzz Bombs"] = { fuzzbombs = true },
		["Bubbles"] = { bubbles = true },
		["Fires"] = { flames = true },
		["Triangulate"] = { triangulate = true },
		["Other Tokens"] = { tokens = true },
		["Leaves"] = { leaves = true },
	}

	local prioritySetting, priorityOrder

	local function selectFarmCategory(opts, name)
		local mask = farmPriorityMasks[name]
		local buckets = {}
		local hasTargets = false

		for key in pairs(mask) do
			if key == "comboamount" or key == "precisegroup" or key == "precisemark" then
				buckets[key] = context.tracked()[key]
			else
				local entries = {}
				for item, value in pairs(context.tracked()[key]) do
					local allowed = true
					if key == "tokens" then
						local cached = item.Name == true
						local icon = cached and item.Icon or item.FrontDecal.Texture
						local priority = cached and item.Rainbow
							or not cached and item:FindFirstChild("Spots")
							or context.tokenPriority.autofarm[string.match(icon, "%d+")]
						allowed = not not priority == (name == "Priority Tokens")
					end

					if allowed and opts.range then
						local object = item
						if
							key == "precise2"
							or type(item) == "number"
							or key == "flames" and type(value) ~= "number"
						then
							object = value
						elseif key == "clouds" or key == "fuzzbombs" then
							object = item:FindFirstChild("Plane")
						end
						allowed = object and (opts.origin - object.Position).magnitude < opts.range
					end

					if allowed then
						entries[item] = value
						hasTargets = true
					end
				end
				buckets[key] = entries
			end
		end

		if not hasTargets then
			return
		end

		local empty = {}
		local view = setmetatable({}, {
			__index = function(_, key)
				if mask[key] then
					return buckets[key]
				elseif key ~= "comboamount" then
					return empty
				end
			end,
			__newindex = function(self, key, value)
				if mask[key] then
					rawset(self, key, value)
				end
			end,
		})
		local probe = table.clone(opts)
		probe.blooms = false
		if opts.avoid then
			probe.avoid = table.clone(opts.avoid)
		end
		local kind, target = context.pickBaseTarget(probe, view)
		return kind, target, probe, rawget(view, "comboamount")
	end

	local pickTarget = function(opts)
		local autofarm = context.cfg().autofarm
		if
			not opts.farmpriorities
			or type(autofarm.farmpriorities) ~= "string"
			or opts.loot
			or opts.avoid
			or opts.rbc
			or opts.nowait
			or opts.range and not opts.origin
			or opts.origin and not opts.range
			or opts.ignorefield
			or opts.petals
			or opts.dupedtokens
			or opts.dupedtokensquest
			or opts.combo
		then
			return context.pickBaseTarget(opts)
		end

		if autofarm.autoxflame and not opts.origin and not opts.range then
			for _, child in ipairs(context.state().passivesgrid:GetChildren()) do
				local background = child:FindFirstChild("BG")
				local icon = background and background:FindFirstChild("Icon")
				if icon and icon.Image == "rbxassetid://2594637519" then
					if icon.ImageTransparency == 0 and tonumber(background.Text.Text) >= 18 then
						return context.pickBaseTarget(opts)
					end
					break
				end
			end
		end

		if prioritySetting ~= autofarm.farmpriorities then
			prioritySetting = autofarm.farmpriorities
			priorityOrder = context.getFarmPriorities()
		end

		local preciseProbe = table.clone(opts)
		preciseProbe.origin = nil
		preciseProbe.range = nil
		local preciseKind, preciseTarget, preciseOptions = selectFarmCategory(preciseProbe, "Precise")
		if preciseOptions and preciseOptions.avoid then
			opts.avoid = preciseOptions.avoid
		end

		local areaLimited = opts.origin and opts.range
		for _, name in ipairs(priorityOrder) do
			if name == "Flowers" then
				return
			elseif name == "Lobs" then
				local lob = context.pickLob(opts)
				if lob then
					return "Lob", lob
				end
			elseif name == "Blooms" then
				if
					opts.blooms
					and not opts.origin
					and not opts.range
					and (not autofarm.autoscorchingstar or not context.buffs()["Scorching Star Aura"])
				then
					local bestBloom
					for bloom in pairs(context.tracked().blooms) do
						local stem = bloom:FindFirstChild("Stem")
						if
							stem
							and context.getFieldAt(stem.Position) == context.currentField()
							and (not opts.avoid or not context.isPathClear(stem.Position, opts.avoid))
						then
							local distance = context.distanceTo(stem.Position, true)
							if not bestBloom or distance < bestBloom.distance then
								bestBloom = { position = stem.Position, distance = distance }
							end
						end
					end
					if bestBloom then
						opts.origin = bestBloom.position
						opts.range = 25
						areaLimited = true
					end
				end
			else
				local kind, target, probe, comboamount
				if name == "Precise" and not areaLimited then
					kind, target, probe = preciseKind, preciseTarget, preciseOptions
				else
					kind, target, probe, comboamount = selectFarmCategory(opts, name)
				end

				if
					kind
					and (
						not areaLimited
						or kind == "Triangulate"
						or target and (opts.origin - target.Position).magnitude < opts.range
					)
				then
					if comboamount then
						context.tracked().comboamount = comboamount
					end
					if probe.avoid then
						opts.avoid = probe.avoid
					end
					return kind, target
				end
			end
		end
	end

	return pickTarget
end
