return function(context)
	local canReachBubble = require("@s/farming/targets/bubbles")(context)
	local pickFlameCluster = require("@s/farming/targets/flame_clusters")(context)
	local pickOrdinary = require("@s/farming/targets/ordinary")(context, pickFlameCluster, canReachBubble)
	local pickPrecise = require("@s/farming/targets/precise")(context)
	local pickShower = require("@s/farming/targets/showers")(context)
	local pickPetal = require("@s/farming/targets/petals")(context)
	local pickBloom = require("@s/farming/targets/blooms")(context)
	local pickCoconut = require("@s/farming/targets/coconuts")(context)
	local pickPuppyBall = require("@s/farming/targets/puppy_ball")(context)
	local pickDigitalMorphs, pickDigitalMorphsFinal = require("@s/farming/targets/digital_morphs")(context)
	local pickDigitalTokens, pickDigitalTokensFinal = require("@s/farming/targets/digital_tokens")(context)
	local pickLootMode = require("@s/farming/modes/loot")(context, pickOrdinary, pickFlameCluster, canReachBubble)
	local targets = {
		precise = pickPrecise,
		shower = pickShower,
		petal = pickPetal,
		bloom = pickBloom,
		coconut = pickCoconut,
		puppyBall = pickPuppyBall,
		digitalMorphs = pickDigitalMorphs,
		digitalTokens = pickDigitalTokens,
		digitalMorphsFinal = pickDigitalMorphsFinal,
		digitalTokensFinal = pickDigitalTokensFinal,
	}
	local pickActiveCombo = require("@s/farming/modes/active_combo")(context, targets, pickFlameCluster, canReachBubble)
	local pickRegular =
		require("@s/farming/modes/regular")(context, targets, pickOrdinary, pickFlameCluster, canReachBubble)
	local pickComboSearch = require("@s/farming/modes/combo_search")(context, targets, pickFlameCluster, canReachBubble)

	local function pickBaseTarget(opts, view)
		local tracked = view or context.tracked()
		local fallbackToken = nil
		local bestToken = nil
		local bestTarget = nil
		local flameOverride = nil
		local autofarm = context.cfg().autofarm

		if
			not (
				not autofarm.autoxflame
				or not (
					not opts.rbc
					and not opts.nowait
					and not opts.avoid
					and not opts.petals
					and not opts.dupedtokens
					and not opts.ignorefield
					and not opts.range
					and not opts.origin
				)
			)
		then
			for _, child in ipairs(context.state().passivesgrid:GetChildren()) do
				local BG = child:FindFirstChild("BG")
				local Icon = BG and BG:FindFirstChild("Icon")

				if not (not Icon or Icon.Image ~= "rbxassetid://2594637519") then
					if Icon.ImageTransparency == 0 then
						local passiveCount = tonumber(BG.Text.Text)

						if passiveCount >= 18 then
							opts.origin = context.position()
							opts.range = passiveCount >= 22 and 30 or 40
							flameOverride = true
						end
					end

					break
				end
			end
		end

		if not (not flameOverride and not opts.loot) then
			return pickLootMode(opts, tracked, autofarm, bestToken, fallbackToken, bestTarget)
		end

		local preciseCount = 0
		local bestPrecise = nil
		local scorchingStarAura = autofarm.autoscorchingstar and context.buffs()["Scorching Star Aura"]
		local standInPrecise = context.cfg().convert.standInPrecise
			and context.localPlayer.CoreStats.Pollen.Value / context.localPlayer.CoreStats.Capacity.Value * 100
				>= context.cfg().convert.standInPreciseAt
		local bestBloom

		if not autofarm.farmcombococonuts then
			return pickRegular(
				opts,
				view,
				tracked,
				autofarm,
				bestToken,
				fallbackToken,
				bestTarget,
				preciseCount,
				bestPrecise,
				scorchingStarAura,
				standInPrecise,
				bestBloom
			)
		end

		local comboamount = autofarm.comboamount
		local comboamount2 = tracked.comboamount

		if comboamount ~= 0 then
			if comboamount2 then
				local time = comboamount2.time

				if not (os.clock() - time > 30 or comboamount2.amount < comboamount) then
					return pickActiveCombo(
						opts,
						view,
						tracked,
						autofarm,
						bestToken,
						fallbackToken,
						bestTarget,
						preciseCount,
						bestPrecise,
						scorchingStarAura,
						standInPrecise,
						bestBloom
					)
				end
			end
		end

		return pickComboSearch(
			opts,
			view,
			tracked,
			autofarm,
			bestToken,
			fallbackToken,
			bestTarget,
			preciseCount,
			bestPrecise,
			scorchingStarAura,
			standInPrecise,
			bestBloom,
			comboamount
		)
	end
	return pickBaseTarget
end
