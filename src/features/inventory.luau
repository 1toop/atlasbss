return function(inventory, getGameApi, getSecureCall)
	inventory.GetName = function(owner, eggKey)
		if not owner.names then
			local eggTypes = getSecureCall()(getGameApi().EggTypes)
			owner.names = {}

			for k, eggType in pairs(eggTypes) do
				owner.names[k] = eggType.DisplayName
			end
		end

		return owner.names[eggKey]
	end

	inventory.Fetch = function(owner)
		local Eggs = getGameApi():Cache("Eggs")
		local owned = {}

		for k, Egg in pairs(Eggs) do
			local name = owner:GetName(k)

			if name then
				if Egg > 0 then
					owned[name] = Egg
				end
			end
		end

		return owned
	end

	inventory.Has = function(owner, required, v63, v64)
		for k, requirement in pairs(required) do
			local timeKey = requirement == "lessthan10" and k .. "lessthan10" or k
			if not owner.time[timeKey] then
				continue
			end
			local lastCheck = owner.time[timeKey]
			if not (os.clock() - lastCheck < 30) then
				continue
			end
			return
		end

		local ownedItems = owner:Fetch(v63, v64)

		if not ownedItems then
			for k in pairs(required) do
				owner.time[k] = os.clock()
			end

			return
		end

		local hasAll = true

		for k, neededAmount in pairs(required) do
			if neededAmount == "lessthan10" then
				if (ownedItems[k] or 0) >= 10 then
					owner.time[k .. "lessthan10"] = os.clock()
					hasAll = nil
					continue
				end
			end

			if neededAmount ~= "lessthan10" then
				if (ownedItems[k] or 0) < neededAmount then
					owner.time[k] = os.clock()
					hasAll = nil
				end
			end
		end

		return hasAll
	end

	inventory.Get = function(owner, itemName, v63)
		if owner.time[itemName] then
			local lastChecked = owner.time[itemName]
			if os.clock() - lastChecked < 30 then
				return
			end
		end

		local ownedItems = owner:Fetch(v63)
		if not ownedItems then
			owner.time[itemName] = os.clock()
			return
		end
		local itemCount = ownedItems[itemName]
		if not itemCount then
			owner.time[itemName] = os.clock()
			return
		end
		return itemCount
	end

	inventory.Use = function(owner, itemName)
		if owner.time[itemName] then
			local lastChecked = owner.time[itemName]
			if os.clock() - lastChecked < 30 then
				return
			end
		end

		local ownedItems, v64 = owner:Fetch(true, true)
		if not ownedItems then
			owner.time[itemName] = os.clock()
			return
		end

		if not ownedItems[itemName] then
			owner.time[itemName] = os.clock()
			return
		end
		getGameApi():Event("PlayerActivesCommand", { Name = itemName })
		return true
	end
end
