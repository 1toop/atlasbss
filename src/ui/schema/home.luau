return function(
	controls,
	threads,
	localPlayer,
	formatTime,
	formatNumber,
	autofarmLoop,
	stopMovement,
	getState,
	getConfig,
	getUi,
	getHoneyStats
)
	do
		local Home = controls.home.AddFolder("Home")
		local uptimeLabel = Home.AddLabel("Uptime: 00:00:00")
		local serverUptimeLabel = Home.AddLabel("Server Uptime: " .. formatTime(workspace.ServerTime.Value))
		Home.AddHorizontalAlignment()
		local sessionHoneyLabel = Home.AddLabel("Session Honey: 0?")
		local honeyPerHourLabel = Home.AddLabel("Honey per Hour: 0?")
		local honeyLastHourLabel = Home.AddLabel("Honey Last Hour: 0?")

		threads:Add("Stats", function()
			while task.wait(1) do
				local stats = getHoneyStats().snapshot(os.clock())
				uptimeLabel.Text = "Uptime: " .. formatTime(stats.elapsed)
				serverUptimeLabel.Text = "Server Uptime: " .. formatTime(workspace.ServerTime.Value)
				sessionHoneyLabel.Text = "Session Honey: " .. formatNumber(stats.sessionGain)
				honeyPerHourLabel.Text = "Honey per Hour: " .. formatNumber(stats.perHour)
				honeyLastHourLabel.Text = "Honey Last Hour: " .. formatNumber(stats.lastHour)
			end
		end)

		controls["Stop Everything"] = Home.AddSwitch("Stop Everything", function(stop)
			if not stop or not threads:Get("Autofarm") then
				if not stop then
					for _, amuletName in ipairs({
						"Moon Amulet",
						"Star Amulet",
						"Mutations",
						"Royal Jelly",
						"Gifted Basic",
					}) do
						if not threads:Get("Auto " .. amuletName) then
							continue
						end
						getUi().Notify("Warning", "Auto " .. amuletName .. " is still running")
						controls["Stop Everything"].Set(true)
						return
					end

					if not (not getConfig().autofarm.enabled or threads:Get("Autofarm")) then
						threads:Add("Autofarm", autofarmLoop)
					end
				end
			else
				threads:Cancel("Autofarm")
				stopMovement()
			end

			getState().stop = stop or nil
		end)

		Home.Toggle(true)

		local Credits = controls.home.AddFolder("Credits")
		Credits.AddLabel("Atlas by Chris12089")
		Credits.AddLabel("Ratlas by toop")
		Credits.AddLabel("Discord: discord.gg/BcnxDQa32N")
		Credits.AddButton("Copy Discord Invite", function()
			setclipboard("https://discord.gg/BcnxDQa32N")
			getUi().Notify("Discord", "Invite copied to clipboard")
		end, 150)
		Credits.Toggle(true)
	end
end
