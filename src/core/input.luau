return function(
	input,
	getSecureCall,
	getGameApi,
	getLogger,
	getConfig,
	localPlayer,
	ScreenGui,
	RunService,
	UserInputService,
	waitForLanding,
	getHumanoid,
	gameGui
)
	input.getButtonPosition = function(button)
		local absolutePos = button.AbsolutePosition
			+ (localPlayer.PlayerGui.ScreenGui.AbsolutePosition - ScreenGui.AbsolutePosition)
			+ button.AbsoluteSize / 2
		return absolutePos.X, absolutePos.Y
	end

	input.pressButton = function(owner, button, v63, v64, useActivated)
		if not useActivated then
			getSecureCall()(firesignal, button.MouseButton1Click)
		else
			getSecureCall()(firesignal, button.Activated)
		end

		RunService.Heartbeat:Wait()
	end

	input.pressActivateButton = function(owner, shouldPress, throwIfBlocked)
		waitForLanding()
		local activateButton = gameGui.ActivateButton
		local now = os.clock()

		while not (not (activateButton.Position.Y.Offset < 0) or not (os.clock() - now < 2)) do
			RunService.Heartbeat:Wait()
		end

		if activateButton.Position.Y.Offset < 0 then
			if not throwIfBlocked then
				return
			end
			error("return", 0)
		end

		if not shouldPress then
			return activateButton.TextBox.Text
		end
		owner.prepareInput()
		owner.pressKey(Enum.KeyCode.E)
		return true
	end

	input.open = function(owner, menu, menuName, apiName, apiArg)
		for i = 1, 2 do
			if not menu.Visible then
				owner:pressActivateButton()
				getSecureCall()(getGameApi()[apiName], localPlayer, apiArg)
				local now = os.clock()

				while not menu.Visible do
					if not (os.clock() - now < 2) then
						break
					end
					RunService.Heartbeat:Wait()
				end
			end
		end

		if not menu.Visible then
			getLogger().warn("Failed to open", menuName)
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
			error("return", 0)
		end
	end

	input.questionBox = function(owner, answerYes, timeout)
		local questionBox = localPlayer.PlayerGui.ScreenGui.QuestionBox
		local now = os.clock()

		while not questionBox.Visible and os.clock() - now < timeout do
			RunService.Heartbeat:Wait()
		end

		if not questionBox.Visible then
			return
		end
		local yesButton = answerYes and questionBox.Box.YesButton or questionBox.Box.NoButton
		local now2 = os.clock()

		while not (not questionBox.Visible or not (os.clock() - now2 < 2)) do
			owner:pressButton(yesButton, true, true)
		end

		return true
	end

	input.handleShiftLock = function(owner)
		if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
			owner.prepareInput()
			owner.pressKey(Enum.KeyCode.LeftShift)
			local sldirection = getConfig().face.sldirection
			local vector2 = sldirection == "North" and Vector2.new(1, 0)
				or sldirection == "South" and Vector2.new(-1, 0)
				or sldirection == "East" and Vector2.new(0, 1)
				or sldirection == "West" and Vector2.new(0, -1)
				or Vector2.new(1, 0)
			local currentCamera = workspace.CurrentCamera
			local cframe = CFrame.Angles
			currentCamera.CFrame = CFrame.new(currentCamera.CFrame.Position)
				* cframe(0, math.atan2(vector2.X, vector2.Y), 0)
				* CFrame.Angles(-0.52359877559829882, 0, 0)
		end
	end

	input.closeEggMenu = function(owner)
		local menus = localPlayer.PlayerGui.ScreenGui.Menus
		local content = menus.Children.Eggs.Content

		if content:FindFirstChild("EggRows") then
			owner:pressButton(menus.ChildTabs["Eggs Tab"])
			local now = os.clock()

			while not (not content:FindFirstChild("EggRows") or not (os.clock() - now < 2)) do
				RunService.Heartbeat:Wait()
			end
		end
	end
end
