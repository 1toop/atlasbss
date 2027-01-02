return function(gameApi, getSecureCall, setSecureCall, nextThreadId, threads, ReplicatedStorage, gameGui, localPlayer)
	gameApi.SetupSecureCall = function()
		if not getSecureCall() then
			setSecureCall(newcclosure(function(n, ...)
				local Z, p
				local q
				local threadId = nextThreadId()

				threads.list[threadId] = task.spawn(function(...)
					setthreadidentity(5)

					Z, p = pcall(function(...)
						return table.pack(n(...))
					end, ...)

					q = true
				end, ...)

				while not q do
					task.wait()
				end

				if not Z then
					error(p)
				end

				return table.unpack(p)
			end))
		end
	end

	gameApi.Setup = function(api)
		api.Events = ReplicatedStorage.Events
		api.Badges = require(ReplicatedStorage.Badges)
		api.ItemPackages = require(ReplicatedStorage.ItemPackages)
		api.ClientStatCache = require(ReplicatedStorage.ClientStatCache)
		api.CyclingShopTools = require(ReplicatedStorage.ShopTools.CyclingShopTools)
		api.StickerStack = require(ReplicatedStorage.StickerStack)
		api.Quests = require(ReplicatedStorage.Quests)
		local buffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile)
		api.BuffTile = buffTile.GetBuffTile
		api.BuffInfo = buffTile.GetBuffInfo
		api.MemoryMatch = require(ReplicatedStorage.Gui.MemoryMatch).RegisterTileSelected
		api.LocalCollect = require(ReplicatedStorage.Collectors.LocalCollect).Run
		api.LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
		api.MemoryMatchManager = require(ReplicatedStorage.MemoryMatchManager).SetActiveGame
		api.ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools).GetSpawnerCooldown
		api.RoboBearGuiClose = require(ReplicatedStorage.Gui.RoboBearGui).ClosePromptBox
		api.GateManager = require(ReplicatedStorage.GateManager).UpdateGateColors
		api.Blender = require(ReplicatedStorage.BlenderRecipes).Get
		api.EggTypes = require(ReplicatedStorage.EggTypes).GetTypes
		api.StatReqs = require(ReplicatedStorage.StatReqs).Check
		api.BeeMutations = require(ReplicatedStorage.BeeStats.BeeMutations)
		api.Amulets = require(game.ReplicatedStorage.Amulets).ModsDescription
		api.StatModifiers = require(ReplicatedStorage.StatModifiers).Description
		api.BeeStatMods = require(ReplicatedStorage.BeeStats.BeeStatMods).GetType
		api.WaxTypes = require(game.ReplicatedStorage.WaxTypes).ByID
		local activatables = ReplicatedStorage.Activatables
		api.Hives = require(activatables.Hives).ButtonEffect
		api.NPCs = require(activatables.NPCs).ButtonEffect
		api.Shops = require(activatables.Shops).ButtonEffect
		api.Toys = require(activatables.Toys).ButtonEffect
		api.ToysText = require(activatables.Toys).ButtonText
		getSecureCall()(api.LocalCollect)

		if type(debug.getupvalue(api.LocalPlanters, 1)) ~= "table" then
			error("debug.getupvalue failed")
		end

		if not getconnections(gameGui.Dialog.ButtonOverlay.MouseButton1Click)[1].Function then
			error("getconnections failed")
		end
	end

	gameApi.Cache = function(api, ...)
		return getSecureCall()(api.ClientStatCache.Get, nil, ...)
	end

	gameApi.IsRbcRoundRunning = function(api)
		local stats = debug.getupvalue(api.ClientStatCache.Get, 1)
		local challenges = stats and stats.RoboChallenges
		local challenge = challenges and challenges.ActiveChallenge
		local roundState = challenge and challenge.RoundState
		return roundState and roundState ~= "Complete" and roundState ~= "Lost"
	end

	gameApi.CacheUpdate = function(api, ...)
		return getSecureCall()(api.ClientStatCache.Update, nil, ...)
	end

	gameApi.CacheSet = function(api, ...)
		return getSecureCall()(api.ClientStatCache.Set, nil, ...)
	end

	gameApi.Event = function(api, eventName, ...)
		local remote = api.Events[eventName]
		if not remote:IsA("RemoteEvent") then
			return remote:InvokeServer(...)
		end
		return remote:FireServer(...)
	end

	gameApi.CanBuy = function(api, item, costs, v29)
		if not costs then
			costs = getSecureCall()(api.ItemPackages.GetCost, v29, item)
			if not costs then
				return false
			end
		end

		local ipairs_ = ipairs
		local costList = not costs[1] and { costs } or costs

		for _, cost in ipairs_(costList) do
			if not (cost.Category ~= "Honey" or not (localPlayer.CoreStats.Honey.Value < cost.Amount)) then
				return false
			end

			if cost.Category == "Honey" then
				continue
			end

			if not getSecureCall()(api.ItemPackages.PlayerHas, cost, item) then
				return false
			end
		end

		return true
	end
end
