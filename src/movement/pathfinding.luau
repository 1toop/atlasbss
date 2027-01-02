return function(getNodes, getLinks)
	return function(from, to, useCannon, nodes, links)
		local nodePositions = nodes or getNodes()
		local nodeLinks = links or getLinks()
		local startNode = nil
		local goalNode = nil
		local huge = math.huge
		local huge2 = math.huge
		local giftBoxes = {}

		if not nodes then
			for _, toy in ipairs(workspace.Toys:GetChildren()) do
				if string.find(toy.Name, "Gift Box", 1, true) then
					local present = toy:FindFirstChild("Present")
					local box = present and present:FindFirstChild("CollisionBox")

					if box and box.CanCollide then
						table.insert(giftBoxes, box)
					end
				end
			end
		end

		local giftParams = RaycastParams.new()
		giftParams.FilterType = Enum.RaycastFilterType.Include
		giftParams.FilterDescendantsInstances = giftBoxes
		giftParams.RespectCanCollide = true
		local giftOffset = Vector3.new(0, 2, 0)

		local function insideGift(point, box)
			local offset = box.CFrame:PointToObjectSpace(point + giftOffset)
			local half = box.Size / 2 + Vector3.new(2, 2, 2)
			return math.abs(offset.X) < half.X and math.abs(offset.Y) < half.Y and math.abs(offset.Z) < half.Z
		end

		local function giftBlocked(a, b)
			if #giftBoxes == 0 then
				return false
			end

			local direction = b - a
			local distance = direction.Magnitude

			if distance < 0.001 then
				return false
			end

			for _, box in ipairs(giftBoxes) do
				local fromInside = insideGift(a, box)
				local toInside = insideGift(b, box)

				if toInside and not fromInside or fromInside and (a + giftOffset - box.Position):Dot(direction) < 0 then
					return true
				end
			end

			local origin = a + giftOffset
			local unit = direction.Unit

			while distance > 0 do
				local step = math.min(distance, 1000)

				if workspace:Blockcast(CFrame.new(origin), Vector3.new(3, 4, 3), unit * step, giftParams) then
					return true
				end

				origin += unit * step
				distance -= step
			end

			return false
		end

		local function insideAnyGift(point)
			for _, box in ipairs(giftBoxes) do
				if insideGift(point, box) then
					return true
				end
			end

			return false
		end

		local insideGiftAtStart = false

		for _, box in ipairs(giftBoxes) do
			if insideGift(from, box) then
				insideGiftAtStart = true
			end

			if insideGift(to, box) then
				return nil, "gift_goal"
			end
		end

		local filterList = {}
		local Leaderboards = workspace:FindFirstChild("Leaderboards")

		if Leaderboards then
			table.insert(filterList, Leaderboards)
		end

		for _, descendant in pairs(workspace.Decorations:GetDescendants()) do
			if descendant:IsA("Model") then
				table.insert(filterList, descendant)
			end
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterDescendantsInstances = { workspace.Map, filterList, workspace.Gates }
		raycastParams.FilterType = Enum.RaycastFilterType.Include

		for k, nodePosition in pairs(nodePositions) do
			local magnitude = (from - nodePosition).magnitude
			local magnitude2 = (to - nodePosition).magnitude

			if
				not (
					not (magnitude < huge)
					or not (magnitude < 100)
					or insideGiftAtStart and insideAnyGift(nodePosition)
					or workspace:Raycast(from, nodePosition - from, raycastParams)
					or giftBlocked(from, nodePosition)
				)
			then
				huge = magnitude
				startNode = k
			end

			if magnitude2 < huge2 and not giftBlocked(nodePosition, to) then
				huge2 = magnitude2
				goalNode = k
			end
		end

		if not startNode or not goalNode then
			return nil, insideGiftAtStart and "gift_start" or nil
		end
		local magnitude = (to - from).magnitude
		local goalPosition = nodePositions[goalNode]
		local openSet = { [startNode] = { 0, magnitude, magnitude } }
		local closedSet = {}
		local cameFrom = {}
		local huge3 = math.huge

		while true do
			local currentNode = nil
			local currentG = nil
			local currentH = nil
			local huge4 = math.huge

			for k, openEntry in pairs(openSet) do
				local entryG = openEntry[1]
				local entryH = openEntry[2]
				local entryF = openEntry[3]

				if entryF < huge4 then
					currentNode = k
					currentG = entryG
					currentH = entryH
					huge4 = entryF
				end
			end

			if not currentNode then
				return nil, insideGiftAtStart and "gift_start" or nil
			end

			if currentH < huge3 then
				huge3 = currentH
			end

			openSet[currentNode] = nil
			closedSet[currentNode] = true
			if currentNode == goalNode then
				break
			end
			local currentPosition = nodePositions[currentNode]

			for k, link in pairs(nodeLinks[currentNode]) do
				local neighborPosition = nodePositions[k]

				if not closedSet[k] and (link.label ~= "" or not giftBlocked(currentPosition, neighborPosition)) then
					local baseCost = currentG
					local newCost

					if
						not useCannon
						or link.label == ""
						or link.label == "Jump"
						or link.label == "Jump1"
						or link.label == "CoconutJump"
						or link.label == "MultiJump"
						or link.label == "Drop"
						or link.label == "Wait"
						or (from - to).magnitude < 300
					then
						newCost = baseCost + (neighborPosition - currentPosition).magnitude
					else
						newCost = baseCost + (from - currentPosition).magnitude * 0.7
					end

					if not openSet[k] then
						local v92 = newCost
						local magnitude2 = useCannon and 0 or (neighborPosition - goalPosition).magnitude
						openSet[k] = { v92, magnitude2, v92 + magnitude2 }
						cameFrom[k] = { parent = currentNode, connection = link }
					elseif newCost < openSet[k][1] then
						openSet[k][1] = newCost
						openSet[k][3] = newCost + openSet[k][2]
						cameFrom[k] = { parent = currentNode, connection = link }
					end
				end
			end
		end

		local pathPoints = {}
		local parent = goalNode

		while true do
			local cameFromEntry = cameFrom[parent]

			if not cameFromEntry then
				break
			else
				table.insert(
					pathPoints,
					1,
					{ Position = nodePositions[parent], Label = cameFromEntry.connection.label }
				)
				parent = cameFromEntry.parent
			end
		end

		table.insert(pathPoints, { Position = to, Label = "" })

		if pathPoints[1].Label == "" and (insideGiftAtStart or giftBlocked(from, pathPoints[1].Position)) then
			table.insert(pathPoints, 1, { Position = nodePositions[startNode], Label = "" })
		end

		return pathPoints
	end
end
