return function(context)
	local folders = {
		Fields = "FlowerZones",
		NPCs = "NPCs",
		Shops = "Shops",
		Toys = "Toys",
	}
	local active

	local function options(category)
		local names = {}
		local folderName = folders[category]
		local folder = folderName and workspace:FindFirstChild(folderName)

		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				table.insert(names, child.Name)
			end
		end

		table.sort(names)
		return names
	end

	local function stop()
		if not active then
			return
		end

		active = nil
		context.threads:Cancel("Dev Waypoint")
		context.stopMovement()
		context.state().stopface = nil
	end

	local function move(category, name)
		local folderName = folders[category]
		local folder = folderName and workspace:FindFirstChild(folderName)
		local object = folder and type(name) == "string" and folder:FindFirstChild(name)
		if not object then
			return false
		end

		local part
		if category == "Fields" then
			part = object
		elseif category == "Shops" then
			local items = object:FindFirstChild("Items")
			part = items and items:FindFirstChildWhichIsA("BasePart")
		else
			part = object:FindFirstChild("Platform")
		end

		if not part or not part:IsA("BasePart") then
			return false
		end

		local position = part.Position
		stop()
		context.controls.Autofarm.Set(false)
		local ticket = {}
		active = ticket
		context.threads:Add("Dev Waypoint", function()
			task.wait()
			local ok, err = pcall(context.goTo, position, name)
			if active == ticket then
				active = nil
				context.threads.list["Dev Waypoint"] = nil
				context.state().stopface = nil
				if not ok and err ~= "return" then
					context.logger().warn("Waypoint:", err)
				end
			end
		end)
		return true
	end

	return {
		options = options,
		move = move,
		stop = stop,
	}
end
