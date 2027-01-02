return function(context)
	local function killStumpSnail(v127)
		if
			not (
				(not context.cfg().puffshrooms.enabled or not context.findPuffshroom())
				and (not context.cfg().sprouts.enabled or not context.findSprout())
				and not context.mobCooldown(context.monsterSpawners().StumpSnail)
			)
		then
			return
		end
		local stumpSnail = not v127
			and context.cfg().combat.demonmask
			and context.cfg().combat.dmwhitelist
			and context.cfg().combat.dmwhitelist["Stump Snail"]

		if stumpSnail then
			if not context.localPlayer.Character:FindFirstChild("Demon Mask") then
				context.equipAccessory("Demon Mask")
			end
		end

		if
			not stumpSnail
			and not (
				not context.cfg().convert.autoHoneyMask and not context.cfg().combat.demonmask
				or not (context.cfg().vars.movement == "Tween" or context.cfg().convert.defaultMask ~= "Demon Mask")
			)
		then
			if not context.localPlayer.Character:FindFirstChild(context.cfg().convert.defaultMask) then
				context.equipAccessory(context.cfg().convert.defaultMask)
			end
		end

		context.setField("Stump Field")
		context.goToField()

		if
			not context.state().stumpsnail
			or not context.state().stumpsnail.Parent
			or not context.state().stumpsnail.Parent.Parent
		then
			for k in pairs(context.tracked().stumpsnail) do
				local Target = k:FindFirstChild("Target")
				if not (not Target or not Target.Value or Target.Value.Name ~= context.localPlayer.Name) then
					context.state().stumpsnail = k.HumanoidRootPart
					break
				end
			end
		end

		if not context.state().stumpsnail then
			error("return", 0)
		end

		if not (not context.cfg().autofarm.autosprinkler or context.farmState.field == "Stump Field") then
			context.farmState:Handle()
		end

		local stumpSnail2 = context.cfg().combat.stingers
			and context.cfg().combat.wlstingers
			and context.cfg().combat.wlstingers["Stump Snail"]
		local stumpSnail3 = context.cfg().combat.starsaw
			and context.cfg().combat.wlstarsaw
			and context.cfg().combat.wlstarsaw["Stump Snail"]

		if not (not stumpSnail2 and not stumpSnail3) then
			context.useItems({ Skip = true, Stingers = stumpSnail2, Starsaw = stumpSnail3 })
		end

		if context.cfg().face.shiftlock then
			context.input:handleShiftLock(true)
		end

		context.farmStep({ avoid = { [context.state().stumpsnail.Position] = 25 }, skipoverlap = true })
		error("return", 0)
	end

	return killStumpSnail
end
