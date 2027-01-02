return function(context)
	local development = context.controls.dev.AddFolder("Development")
	local waypoints = context.controls.dev.AddFolder("Waypoints", true)

	development.AddSwitch("Draw Pathfinding Routes", function(enabled)
		if not enabled then
			context.drawRoute.Clear()
		end
	end, "dev", "drawpaths")

	development.AddButton("Open Roblox Console", function()
		context.StarterGui:SetCore("DevConsoleVisible", true)
	end, 160)

	development.AddButton("Rejoin Server", function()
		context.TeleportService:TeleportCancel()
		context.TeleportService:Teleport(game.PlaceId, context.localPlayer)
	end, 160)

	development.AddButton("Copy Pos", function()
		setclipboard(tostring(context.getRootPart().Position))
	end, 160)

	development.AddHorizontalAlignment(8)
	development.AddLabel("External Tools:")

	development.AddButton("Open Mesh Editor", function()
		local ok, source = pcall(function()
			return game:HttpGet("http://localhost:5501/dist/mesh_editor.luau")
		end)

		if not ok then
			context.ui().Notify("Mesh Editor", "Cannot reach localhost:5501")
			return
		end

		loadstring(source)()
	end, 160)

	development.AddButton("Open Remote Spy", function()
		loadstring(game:HttpGet("https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau"))()
	end, 160)

	development.AddButton("Open Dex", function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/Vezise/2026/main/Vez/VexExplorer/VEXExplorer.lua"))()
	end, 160)

	for _, category in ipairs({ "Fields", "NPCs", "Shops", "Toys" }) do
		waypoints.AddDropdown(category, context.waypoints.options(category), false, function(name)
			context.waypoints.move(category, name)
		end)
	end

	waypoints.AddButton("Stop", context.waypoints.stop, 160)
	development.Toggle(true)
	waypoints.Toggle(true, true)
end
