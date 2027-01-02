return function()
	local folder
	local pathColor = Color3.fromRGB(170, 195, 235)
	local waypointSize = Vector3.new(1.6, 1.6, 1.6)
	local endpointSize = Vector3.new(2.2, 2.2, 2.2)

	local function clear(route)
		route = route or folder
		if route then
			if route == folder then
				folder = nil
			end
			route:Destroy()
		end
	end

	local function part(parent, name, frame, size)
		local value = Instance.new("Part")
		value.Name = name
		value.Anchored = true
		value.CanCollide = false
		value.CanTouch = false
		value.CanQuery = false
		value.CastShadow = false
		value.Material = Enum.Material.Neon
		value.CFrame = frame
		value.Size = size
		value.Color = pathColor
		value.Parent = parent
		return value
	end

	local function label(parent, position, text)
		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(100, 20)
		billboard.StudsOffsetWorldSpace = Vector3.new(0, 1.8, 0)
		billboard.MaxDistance = 90
		billboard.AlwaysOnTop = true
		billboard.Parent = part(parent, text, CFrame.new(position), endpointSize)

		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextColor3 = pathColor
		textLabel.TextStrokeTransparency = 0
		textLabel.TextSize = 14
		textLabel.Text = text
		textLabel.Parent = billboard
	end

	local function draw(start, path)
		clear()
		local last = path[#path]
		if not last then
			return nil
		end

		local route = Instance.new("Folder")
		route.Name = "RatlasRoute"
		folder = route

		local goal = last.Position
		local from = start
		for _, point in ipairs(path) do
			local to = point.Position
			local oldFrom = from
			from = to

			if to ~= start and to ~= goal and to ~= oldFrom then
				local marker = part(route, "Waypoint", CFrame.new(to), waypointSize)
				marker.Shape = Enum.PartType.Ball
			end

			local delta = to - oldFrom
			local length = delta.Magnitude
			if length > 0 then
				local direction = delta / length
				local axis = math.abs(direction.Y) > 0.95 and Vector3.zAxis or Vector3.yAxis
				local right = direction:Cross(axis).Unit
				local up = right:Cross(direction)
				local frame = CFrame.fromMatrix((oldFrom + to) / 2, right, up, -direction)
				part(route, "Segment", frame, Vector3.new(0.32, 0.32, length))
			end
		end

		if start == goal then
			label(route, start, "Start / End")
		else
			label(route, start, "Start")
			label(route, goal, "End")
		end

		route.Parent = workspace
		return route
	end

	return { Draw = draw, Clear = clear }
end
