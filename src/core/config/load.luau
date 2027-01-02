return function(context)
	if not isfolder("atlas") then
		makefolder("atlas")
	end

	writefile("atlas/default.json", context.HttpService:JSONEncode(context.cfg()))

	if context.selectedConfig then
		context.state().config = context.selectedConfigName
		context.mergeTable(context.cfg(), context.selectedConfig)
	elseif isfile("atlas-" .. context.localPlayer.Name .. ".json") then
		local lastConfigName = readfile("atlas-" .. context.localPlayer.Name .. ".json")

		if isfile("atlas/" .. lastConfigName) then
			local ok, result =
				pcall(context.HttpService.JSONDecode, context.HttpService, readfile("atlas/" .. lastConfigName))

			if not ok then
				warn(result)
				context.ui().Notify("Config Error", "Failed to load config")
			else
				context.state().config = string.gsub(lastConfigName, "%.json$", "")
				context.mergeTable(context.cfg(), result)
			end
		end
	end

	if not context.state().config then
		context.state().config = "Preset 1"

		if not isfile("atlas/Preset 1.json") then
			context.saveConfig()
		else
			local ok, result =
				pcall(context.HttpService.JSONDecode, context.HttpService, readfile("atlas/Preset 1.json"))

			if not ok then
				warn(result)
				context.ui().Notify("Config Error", "Failed to load config")
			else
				context.mergeTable(context.cfg(), result)
			end
		end
	end

	if isfile("atlascache-" .. context.localPlayer.Name .. ".json") then
		local ok, result = pcall(
			context.HttpService.JSONDecode,
			context.HttpService,
			readfile("atlascache-" .. context.localPlayer.Name .. ".json")
		)

		if not ok then
			warn(result)
			context.ui().Notify("Timers Error", "Failed to load timers")
		else
			context.setCache(result)
			result.WealthClock = nil
		end
	end

	if isfile("atlasplanters-" .. context.localPlayer.Name .. ".json") then
		local ok, timers = pcall(
			context.HttpService.JSONDecode,
			context.HttpService,
			readfile("atlasplanters-" .. context.localPlayer.Name .. ".json")
		)

		if not ok then
			warn(timers)
			context.ui().Notify("Timers Error", "Failed to load planter monthly timers")
		else
			context.planterInfo.timers = timers
		end
	end

	context.cfg().vars.movement = "Walk"
	context.cfg().combat.crabmethod = "Walk"
	context.cfg().combat.commandomethod = "Walk"
end
