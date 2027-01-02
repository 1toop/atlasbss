return function(context)
	local skipDialog = function(dialog, v120, pickFirstOption)
		local optionFrame = dialog.OptionFrame
		local now = os.clock()

		while not (not dialog.Visible or not (os.clock() - now < 20)) do
			if not optionFrame.Visible then
				local incrementDialogue = context.localPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
				context.secureCall()(incrementDialogue.Invoke, incrementDialogue)
				context.RunService.Heartbeat:Wait()
			else
				context.input:pressButton(
					pickFirstOption and optionFrame.Option1
						or optionFrame.Option3.Visible and optionFrame.Option3
						or optionFrame.Option2.Visible and optionFrame.Option2
						or optionFrame.Option1,
					true,
					true
				)
			end
		end
	end

	local closePopups = function()
		local dialog = context.gameGui.Dialog
		local beeStats = context.localPlayer.PlayerGui.ScreenGui.BeeStats
		local beePopUp = context.localPlayer.PlayerGui.ScreenGui.BeePopUp
		local windShrineGui = context.localPlayer.PlayerGui.ScreenGui.WindShrineGui
		local questionBox = context.localPlayer.PlayerGui.ScreenGui.QuestionBox
		local quantityBox = context.localPlayer.PlayerGui.ScreenGui.QuantityBox

		if dialog.Visible then
			skipDialog(dialog)
		end

		if windShrineGui.Visible then
			local cancelButton = windShrineGui.Box.CancelButton

			while windShrineGui.Visible do
				context.input:pressButton(cancelButton, true, true)
			end

			local now = os.clock()

			while not dialog.Visible and os.clock() - now < 2 do
				context.RunService.Heartbeat:Wait()
			end

			if dialog.Visible then
				skipDialog(dialog)
			end
		end

		if questionBox.Visible then
			local noButton = questionBox.Box.NoButton

			while questionBox.Visible do
				context.input:pressButton(noButton, true, true)
			end
		end

		if quantityBox.Visible then
			local cancelButton = quantityBox.Box.CancelButton

			while quantityBox.Visible do
				context.input:pressButton(cancelButton, true, true)
			end
		end

		if beeStats.Visible then
			context.secureCall()(require(context.ReplicatedStorage.Gui.BeeInspector).Close)

			while not (not beeStats.Visible or not (beeStats.AbsoluteSize.X > 10)) do
				context.RunService.Heartbeat:Wait()
			end
		end

		if beePopUp.Visible then
			context.secureCall()(require(context.ReplicatedStorage.Gui.BeePopUp).Close)

			while not (not beePopUp.Visible or not (beePopUp.AbsoluteSize.X > 10)) do
				context.RunService.Heartbeat:Wait()
			end
		end

		if context.localPlayer.PlayerGui.ScreenGui.RewardsPopUp.Visible then
			context.handleAmuletPopup()
		end

		local minigameLayer = context.gameGui.MinigameLayer

		if context.buffs().AntChallenge then
			context.getHumanoid().Health = 0
			context.localPlayer.CharacterAdded:Wait()
			task.wait(1)
		end

		if minigameLayer.Visible then
			for _, child in ipairs(minigameLayer:GetChildren()) do
				local GuiGrid = child:FindFirstChild("GuiGrid")

				if
					not (
						not GuiGrid
						or child.Position.Y.Scale == 1
						or not child:FindFirstChild("ChancesFrame")
						or child.ChancesFrame.CountLabel.Text == "0"
					)
				then
					for _, child2 in ipairs(GuiGrid:GetChildren()) do
						if child2:FindFirstChild("MemoryMatchGuiSlot") then
							context.memoryMatch:Do(child, child2, child2:GetChildren())
							break
						end
					end
				end
			end
		end
	end

	return skipDialog, closePopups
end
