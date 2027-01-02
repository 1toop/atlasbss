return function(context)
	local progression = require("@s/features/progression/data")()
	progression.HatchEgg = require("@s/features/progression/hatch_egg")(context)
	progression.Handle = require("@s/features/progression/handle")(context)
	return progression
end
