return function(boost, settings, times, have, now)
	local allowed = settings.allowed
	local loaded = allowed["Loaded Dice"]
	local smooth = allowed["Smooth Dice"]
	local field = allowed["Field Dice"]
	local glitter = allowed.Glitter
	local wanted = settings.wanted - (boost and boost.amount or 0)
	local source = boost and boost.source
	local diceSource = source == "Field Dice" or source == "Smooth Dice" or source == "Loaded Dice"

	local function ready(name, delay)
		return not times[name] or now - times[name] > delay
	end

	local function canUse(name, delay)
		return allowed[name] and ready(name, delay) and have(name)
	end

	if wanted == 0 and boost and (field or glitter) then
		local minutes = boost.percent * 15
		local seconds = minutes * 60
		local fast = loaded or smooth
		local late = fast and minutes < 0.5 or not fast and seconds < settings.dicetime
		local fieldWindow = fast and minutes > 0.5 and minutes < 2
			or not fast and boost.percent < 0.3 and settings.dicetime < seconds
		local canGlitter = canUse("Glitter", 905)

		if canGlitter and diceSource then
			return late and "Glitter" or nil
		end

		local canField = canUse("Field Dice", 1)
		local safeField = not diceSource or ready("Field Dice", 720)

		if canField and fieldWindow and safeField then
			return "Field Dice"
		end

		if canGlitter and late then
			return "Glitter"
		end

		if canField and late and safeField then
			return "Field Dice"
		end

		return
	end

	if wanted <= 0 or settings.required and wanted >= settings.wanted then
		return
	end

	if loaded and not smooth and not field and not glitter and settings.wanted <= 3 and canUse("Loaded Dice", 2) then
		return "Loaded Dice"
	end

	if not loaded and smooth and not field and not glitter and settings.wanted <= 2 and canUse("Smooth Dice", 2) then
		return "Smooth Dice"
	end

	if
		not loaded
		and not smooth
		and field
		and not glitter
		and canUse("Field Dice", 1)
		and (settings.wanted == 1 or boost and boost.percent < 0.3)
	then
		return "Field Dice"
	end

	local safeDice = not diceSource
		or ready("Field Dice", 720) and ready("Smooth Dice", 780) and ready("Loaded Dice", 780)

	if loaded and wanted >= 3 and canUse("Loaded Dice", 2) and safeDice then
		return "Loaded Dice"
	end

	if smooth and wanted >= 2 and canUse("Smooth Dice", 2) and safeDice then
		return "Smooth Dice"
	end

	if not loaded and not smooth and not field and glitter and canUse("Glitter", 905) then
		return "Glitter"
	end

	if
		canUse("Glitter", 905)
		and ready("Field Dice", 1)
		and ready("Smooth Dice", 120)
		and ready("Loaded Dice", 120)
	then
		return "Glitter"
	end

	if canUse("Field Dice", 1) and safeDice then
		return "Field Dice"
	end
end
