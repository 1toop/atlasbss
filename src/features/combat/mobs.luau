return function(getConfig, getState, findPuffshroom, findSprout, runSpawner)
	return function()
		if
			not (
				(not getConfig().puffshrooms.enabled or not findPuffshroom())
				and (not getConfig().sprouts.enabled or not findSprout())
			)
		then
			return
		end
		local combat = getConfig().combat
		local bees = getState().bees

		if not (not combat.killWerewolf or not (bees >= 15)) then
			runSpawner("WerewolfCave")
		end

		if not (not combat.killMantis or not (bees >= 15)) then
			runSpawner("ForestMantis1", "ForestMantis2")
		end

		if not (not combat.killScorpion or not (bees >= 15)) then
			runSpawner("RoseBush", "RoseBush2")
		end

		if combat.killLadybug then
			runSpawner("MushroomBush")
			runSpawner("Ladybug Bush", "Rhino Bush")
		end

		if combat.killRhinoBeetle then
			runSpawner("Rhino Bush", "Ladybug Bush")
			runSpawner("Rhino Cave 1")

			if bees >= 5 then
				runSpawner("Rhino Cave 2", "Rhino Cave 3")
			end

			if bees >= 10 then
				runSpawner("PineappleBeetle", "PineappleMantis1")
			end
		end

		if not (not combat.killMantis or not (bees >= 10)) then
			runSpawner("PineappleMantis1", "PineappleBeetle")
		end

		if not (not combat.killSpider or not (bees >= 5)) then
			runSpawner("Spider Cave")
		end

		if not (not combat.killLadybug or not (bees >= 5)) then
			runSpawner("Ladybug Bush 2", "Ladybug Bush 3")
		end
	end
end
