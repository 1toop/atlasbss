local chooseItem = require("@s/features/boosted_fields/choose_item")

local boosterFields = {
	["Field Booster"] = {
		["Sunflower Field"] = true,
		["Dandelion Field"] = true,
		["Spider Field"] = true,
		["Clover Field"] = true,
		["Pineapple Patch"] = true,
		["Pumpkin Patch"] = true,
		["Cactus Field"] = true,
	},
	["Blue Field Booster"] = {
		["Blue Flower Field"] = true,
		["Bamboo Field"] = true,
		["Pine Tree Forest"] = true,
		["Stump Field"] = true,
	},
	["Red Field Booster"] = {
		["Mushroom Field"] = true,
		["Strawberry Field"] = true,
		["Rose Field"] = true,
		["Pepper Patch"] = true,
	},
}

local boosters = { "Field Booster", "Blue Field Booster", "Red Field Booster" }
local sources = {
	"Field Booster",
	"Blue Field Booster",
	"Red Field Booster",
	"Loaded Dice",
	"Smooth Dice",
	"Field Dice",
	"Glitter",
}
local fieldPriority = {
	["Pepper Patch"] = 3,
	["Coconut Field"] = 3,
	["Pine Tree Forest"] = 3,
	["Rose Field"] = 2,
	["Strawberry Field"] = 1,
}

return function(context)
	local lastUsed = {}
	local activeThread
	local nextCheck = 0
	local pending

	local function enabled()
		local cfg = context.cfg()
		local rbcTask = context.state().rbcTask
		return cfg.autofarm.enabled
			and cfg.toys.enabled
			and cfg.boosters.enabled2
			and cfg.boosters.allowed
			and not context.state().stop
			and (not rbcTask or coroutine.status(rbcTask) == "dead")
			and not context.gameApi():IsRbcRoundRunning()
	end

	local function allowedField(name)
		local blacklist = context.cfg().boosters.fieldsblacklist
		return context.availableFields()[name]
			and (not blacklist or not blacklist[name])
			and (name ~= "Coconut Field" or context.mobCooldown(context.monsterSpawners().CoconutCrab))
	end

	local function readBoosts()
		local list = {}
		local all = {}
		local api = context.gameApi()

		for field, tile in pairs(table.clone(context.buffs().Fields)) do
			local start, amount = context.secureCall()(api.BuffInfo, field .. " Boost")
			if not start or not amount then
				return
			end

			local boost = { field = field, start = start, amount = amount, percent = tile.Percent.Size.Y.Scale }
			all[field] = boost
			if allowedField(field) then
				table.insert(list, boost)
			end
		end

		local mainField = context.cfg().autofarm.field1
		table.sort(list, function(a, b)
			if a.amount ~= b.amount then
				return a.amount > b.amount
			end
			local aPriority = if a.field == mainField then 4 else fieldPriority[a.field] or 0
			local bPriority = if b.field == mainField then 4 else fieldPriority[b.field] or 0
			return aPriority > bPriority
		end)

		return all, list[1]
	end

	local function boostChanged(previous, current)
		for field, boost in pairs(current) do
			local old = previous[field]
			if not old or boost.start > old.start or boost.amount > old.amount then
				return true
			end
		end
	end

	local function waitForBoost(previous)
		local deadline = os.clock() + 5
		repeat
			task.wait(0.1)
			if not enabled() then
				return
			end
			local current = readBoosts()
			if current and boostChanged(previous, current) then
				return
			end
		until os.clock() >= deadline
	end

	local function boostSource(boost, times, toyTimes)
		local source
		local latest
		for _, name in ipairs(sources) do
			local isBooster = boosterFields[name] ~= nil
			local time = if isBooster then toyTimes[name] else times[name]
			if
				time
				and math.abs(boost.start - time) < (if isBooster then 4 else 1)
				and (not latest or time > latest)
			then
				source = name
				latest = time
			end
		end
		return source
	end

	local function chooseBooster(boost, instantOnly)
		local cfg = context.cfg()
		local origin = context.getRootPart().Position
		local chosen
		local bestDistance

		for _, name in ipairs(boosters) do
			local available = cfg.boosters.allowed[name]
				and (name ~= "Field Booster" or context.state().bees >= 25)
				and (name ~= "Blue Field Booster" or context.state().bluehq)
				and (name ~= "Red Field Booster" or context.state().redhq and context.state().bees >= 15)
			local matches = boost and boosterFields[name][boost.field]
			if available and not boost then
				for field in pairs(boosterFields[name]) do
					if allowedField(field) then
						matches = true
						break
					end
				end
			end

			if available and matches and context.toyUse():Do(name, true) then
				if instantOnly then
					return name
				end
				local target = workspace.Toys[name].Platform.Position
				local path = context.findPath(origin, target, cfg.vars.cannon)
				if path then
					local distance = 0
					local previous = origin
					for _, step in ipairs(path) do
						distance += (step.Position - previous).Magnitude
						previous = step.Position
					end
					if not bestDistance or distance < bestDistance then
						chosen = name
						bestDistance = distance
					end
				end
			end
		end

		return chosen
	end

	local function chooseForBoost(boost)
		local stats = context.gameApi():Cache()
		local times = table.clone(stats.PlayerActiveTimes or {})
		for name, used in pairs(lastUsed) do
			if not times[name] or times[name] < used then
				times[name] = used
			end
		end
		if boost then
			boost.source = boostSource(boost, times, stats.ToyTimes or {})
		end

		return chooseItem(boost, context.cfg().boosters, times, function(name)
			return context.inventory():Has({ [name] = 1 }, true, true)
		end, os.time())
	end

	local function maintain(instantOnly)
		local all, boost = readBoosts()
		if not all then
			return
		end
		if pending then
			if os.clock() < pending.deadline and not boostChanged(pending.boosts, all) then
				return
			end
			pending = nil
		end

		local settings = context.cfg().boosters
		local missing = settings.wanted - (boost and boost.amount or 0)
		if missing > 0 then
			local booster = chooseBooster(boost, instantOnly)
			if booster then
				if instantOnly then
					return "travel"
				elseif enabled() and context.cfg().boosters.allowed[booster] then
					context.toyUse():Do(booster)
					waitForBoost(all)
				end
				return
			end
		end

		local item = chooseForBoost(boost)
		if not item then
			return
		end
		if instantOnly and (item == "Loaded Dice" or item == "Glitter") then
			return "travel"
		end

		if not enabled() or not context.cfg().boosters.allowed[item] then
			return
		end
		local targetField
		if item == "Loaded Dice" or item == "Glitter" then
			targetField = boost and boost.field or context.cfg().autofarm.field1
			if not allowedField(targetField) then
				return
			end
			context.setField(targetField)
			context.goToField()
			if not enabled() then
				return
			end
			local current, currentBoost = readBoosts()
			if
				not current
				or not enabled()
				or boost and (not currentBoost or currentBoost.field ~= boost.field or currentBoost.start ~= boost.start or currentBoost.amount ~= boost.amount)
				or not boost and currentBoost
				or chooseForBoost(currentBoost) ~= item
			then
				return
			end
			all = current
		end

		if not enabled() or not context.cfg().boosters.allowed[item] then
			return
		end
		if targetField and not allowedField(targetField) then
			return
		end
		context.logger().log("Using item:", item)
		if context.inventory():Use(item) then
			lastUsed[item] = os.time()
			if instantOnly then
				pending = { boosts = all, deadline = os.clock() + 5 }
			else
				waitForBoost(all)
			end
		end
	end

	return function(instantOnly, force)
		if not force and os.clock() < nextCheck or not enabled() then
			return
		end
		if activeThread and coroutine.status(activeThread) ~= "dead" then
			return
		end
		nextCheck = os.clock() + 1
		activeThread = coroutine.running()
		local ok, result = pcall(maintain, instantOnly)
		activeThread = nil
		if not ok then
			error(result, 0)
		end
		return result
	end
end
