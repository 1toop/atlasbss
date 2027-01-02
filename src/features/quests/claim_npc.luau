return function(context)
	local function claimNpcQuest(label)
		local v134 = 0
		local dialog = context.gameGui.Dialog
		local OnettWithStickers, imageLabel

		if label ~= "Onett" then
			OnettWithStickers = workspace.NPCs[label]
			imageLabel = OnettWithStickers.Platform.AlertPos.AlertGui.ImageLabel
		else
			OnettWithStickers = workspace.NPCs:FindFirstChild("Onett With Stickers") or workspace.NPCs.Onett
			imageLabel = OnettWithStickers.Platform.AlertPos.AlertGui.ImageLabel
		end

		if
			imageLabel.ImageTransparency == 0
			or not (label ~= "Polar Bear" or context.gameApi():Cache({ "NPCs", label }))
		then
			context.logger().log("Auto Quest: Claiming", label)
			local exitTo = nil

			while true do
				if
					not (v134 < 3)
					or not (
						imageLabel.ImageTransparency == 0
						or not (label ~= "Polar Bear" or context.gameApi():Cache({ "NPCs", label }))
					)
				then
					exitTo = 1
					break
				else
					if not context.RunService.Heartbeat:Wait() then
						exitTo = 1
						break
					else
						v134 += 1
						context.goTo(OnettWithStickers.Platform.Position, label)
						context.secureCall()(context.gameApi().NPCs, context.localPlayer, OnettWithStickers)
						local now = os.clock()

						while not dialog.Visible and os.clock() - now < 2 do
							context.RunService.Heartbeat:Wait()
						end

						if dialog.Visible then
							context.questData().data = nil
							context.skipDialog(dialog, true)
							task.wait(0.5)
							continue
						end
					end

					break
				end
			end

			if exitTo ~= 1 then
				context.logger().warn("Failed to open", label, "dialog")
				return
			end
			context.questData().data = nil
			context.questData().data2 = nil
			context.questData().time = nil

			if
				v134 > 1
				and (
					not context.cfg().webhook.enabled
					or not context.cfg().webhook.questdone2
					or context.cfg().webhook.url == ""
				)
			then
				local stats = context.discord.stats
				stats["Quests Done"] = stats["Quests Done"] + 1
			end
		end
	end

	return claimNpcQuest
end
