return function(context)
	local function buildAvoidGrid(v128)
		local nodePositions = {}
		local nodeEdges = {}
		local nextNodeId = 1

		local function addNode(point)
			local nodeId = nextNodeId
			nextNodeId += 1
			local z = point.Z
			nodePositions[nodeId] = Vector3.new(math.floor(point.X), math.floor(point.Y), math.floor(z))
			nodeEdges[nodeId] = {}
			return nodeId
		end

		local function removeNode(nodeToRemove)
			nodePositions[nodeToRemove] = nil

			for k in pairs(nodeEdges[nodeToRemove]) do
				nodeEdges[nodeToRemove][k] = nil
				nodeEdges[k][nodeToRemove] = nil
			end

			nodeEdges[nodeToRemove] = nil
		end

		local function addLink(fromId, toId, bidirectional)
			nodeEdges[fromId][toId] = { bidirectional = bidirectional, label = "" }

			if bidirectional then
				nodeEdges[toId][fromId] = { bidirectional = true, label = "" }
			end
		end

		local edgeNodes = {}
		local edgeSet = {}
		local minX

		if context.vector().X > 3 then
			minX = context.position().X - context.vector().X / 2 + 1.5
		else
			minX = context.position().X - context.vector().X / 2
		end

		local maxX

		if context.vector().X > 3 then
			maxX = context.position().X + context.vector().X / 2 - 1.5
		else
			maxX = context.position().X + context.vector().X / 2
		end

		local minZ

		if context.vector().Z > 3 then
			minZ = context.position().Z - context.vector().Z / 2 + 1.5
		else
			minZ = context.position().Z - context.vector().Z / 2
		end

		local maxZ

		if context.vector().Z > 3 then
			maxZ = context.position().Z + context.vector().Z / 2 - 1.5
		else
			maxZ = context.position().Z + context.vector().Z / 2
		end

		local gridY = context.position().Y - context.vector().Y / 2 + 1
		local gridColumns = {}
		local countX = math.floor((maxX - minX) / 3)
		local countZ = math.floor((maxZ - minZ) / 3)
		local startX = context.position().X - countX * 3 / 2
		local startZ = context.position().Z - countZ * 3 / 2

		for i = 0, countX do
			local cellX = startX + 3 * i
			local column = {}

			for i2 = 0, countZ do
				local newNodeId = addNode(Vector3.new(cellX, gridY, startZ + 3 * i2))

				if i == 0 or not (i ~= countX and not (i2 == 0 or i2 == countZ)) then
					edgeSet[newNodeId] = 1
					table.insert(edgeNodes, newNodeId)
				end

				table.insert(column, newNodeId)
			end

			table.insert(gridColumns, column)
		end

		for k, gridColumn in pairs(gridColumns) do
			for k2, cellNode in pairs(gridColumn) do
				local nextColumnNode

				if not gridColumns[k + 1] then
					nextColumnNode = nil
				else
					nextColumnNode = gridColumns[k + 1][k2]
				end

				local nextRowNode = gridColumns[k][k2 + 1]
				local nextDiagNode

				if not gridColumns[k + 1] then
					nextDiagNode = nil
				else
					nextDiagNode = gridColumns[k + 1][k2 + 1]
				end

				local prevDiagNode

				if not gridColumns[k - 1] then
					prevDiagNode = nil
				else
					prevDiagNode = gridColumns[k - 1][k2 + 1]
				end

				if nextColumnNode then
					addLink(cellNode, nextColumnNode, true)
				end

				if nextRowNode then
					addLink(cellNode, nextRowNode, true)
				end

				if nextDiagNode then
					addLink(cellNode, nextDiagNode, true)
				end

				if prevDiagNode then
					addLink(cellNode, prevDiagNode, true)
				end
			end
		end

		for _, gridColumn in pairs(gridColumns) do
			for _, cellNode in pairs(gridColumn) do
				local hasLinks = false
				local v150, v151, v152 = pairs(nodeEdges[cellNode])
				local v153 = table.pack(v150(v151, v152))

				if v153[1] then
					hasLinks = true
				end

				if not hasLinks then
					removeNode(cellNode)
					local edgeIndex = table.find(edgeNodes, cellNode)

					if edgeIndex then
						edgeSet[cellNode] = nil
						table.remove(edgeNodes, edgeIndex)
					end
				end
			end
		end

		for _, edgeId in ipairs(edgeNodes) do
			local edgePosition = nodePositions[edgeId]

			for _, otherEdgeId in ipairs(edgeNodes) do
				if
					otherEdgeId ~= edgeId
					and not nodeEdges[edgeId][otherEdgeId]
					and (nodePositions[otherEdgeId] - edgePosition).magnitude < 6
				then
					addLink(edgeId, otherEdgeId, true)
				end
			end
		end

		for k, nodePosition in pairs(nodePositions) do
			for k2, avoidRadius in pairs(v128) do
				if
					(
						type(k2) == "vector" and k2
						or k2.Name ~= true and k2:FindFirstChild("Plane") and k2.Plane.Position
						or k2.Position - nodePosition
					).magnitude < avoidRadius
				then
					removeNode(k)
					break
				end
			end
		end

		return nodePositions, nodeEdges
	end

	local function dodgePrecise(preciseMark, options)
		if not options.avoid then
			options.avoid = {}
		end

		local avoid = options.avoid

		for k in pairs(context.tracked().precise) do
			if k.BrickColor.Name == "Red flip/flop" then
				avoid[k] = 10
			end
		end

		context.state().break1 = nil
		local nodes, links = buildAvoidGrid(avoid)
		local position2 = preciseMark.Position
		local path = context.findPath(context.getRootPart().Position, position2, false, nodes, links)
		local now = os.clock()

		if not path then
			context.logger().warn("No path to precise found")
			context.touchedMarks[preciseMark] = true
			return true
		end

		for _, waypoint in ipairs(path) do
			if not (not context.state().break1 and context.getHumanoid().Health ~= 0) then
				break
			end
			context.getHumanoid():MoveTo(waypoint.Position)

			while context.distanceTo(waypoint.Position, true) > 6 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if not preciseMark.Parent or os.clock() - now > 4 then
					context.touchedMarks[preciseMark] = true

					task.delay(3, function()
						context.touchedMarks[preciseMark] = nil
					end)

					return true
				end
			end
		end

		context.touchedMarks[preciseMark] = true

		task.delay(3, function()
			context.touchedMarks[preciseMark] = nil
		end)

		return true
	end

	local function followPrecise(startMark, options)
		local now = os.clock()
		local v132 = { v = startMark }
		local now2

		while true do
			if not v132 or not (os.clock() - now < 4) then
				return
			else
				if not context.RunService.Heartbeat:Wait() then
					return
				end
				now2 = os.clock()

				if context.distanceTo(v132.v.Position, true) > 6 then
					context.getHumanoid():MoveTo(v132.v.Position)
				end

				while
					not (
						not v132.v.Parent
						or not (not not (context.distanceTo(v132.v.Position, true) > 6) and os.clock() - now2 < 4)
					)
				do
					context.RunService.Heartbeat:Wait()
				end

				local mark = v132.v
				local matchCount = 0
				local totalCount = 0
				local best = nil
				context.touchedMarks[mark] = true

				task.delay(3, function()
					context.touchedMarks[mark] = nil
				end)

				for k in pairs(context.tracked().precise) do
					totalCount += 1

					if
						not (
							k.BrickColor.Name == "Flint"
							or not (
								not context.touchedMarks[k]
								and not (
									(not options.ignorefield or context.getFieldAt(k.Position))
										and not (not options.ignorefield and context.getFieldAt(k.Position) == context.currentField())
									or not (not options.avoid or not context.isPathClear(k.Position, options.avoid))
								)
							)
						)
					then
						matchCount += 1
						local distance = context.distanceTo(k.Position, true)

						if not best or distance < best.d then
							best = { d = distance, v = k }
						end
					end
				end

				if totalCount > 2 and matchCount == 0 then
					break
				end
				v132 = best
			end
		end

		while not (not v132.v.Parent or not (os.clock() - now2 < 4)) do
			context.RunService.Heartbeat:Wait()
		end
	end

	local function dodgeMarks(mark, options)
		if not options.avoid then
			options.avoid = {}
		end

		local avoid = options.avoid

		for _, preciseMark in pairs(context.tracked().precise2) do
			if not preciseMark.Mark and not preciseMark.Touched and not context.touchedMarks[preciseMark] then
				avoid[preciseMark.Position] = 10
			end
		end

		context.state().break1 = nil
		local nodes, links = buildAvoidGrid(avoid)
		local position2 = mark.Position
		local path = context.findPath(context.getRootPart().Position, position2, false, nodes, links)
		local now = os.clock()

		if not path then
			context.logger().warn("No path to precise found")
			context.touchedMarks[mark] = true
			return true
		end

		for _, waypoint in ipairs(path) do
			if not (not context.state().break1 and context.getHumanoid().Health ~= 0) then
				break
			end
			context.getHumanoid():MoveTo(waypoint.Position)

			while context.distanceTo(waypoint.Position, true) > 6 do
				if not context.RunService.Heartbeat:Wait() then
					break
				end

				if not context.tracked().precise2[mark.ID] or os.clock() - now > 4 then
					context.touchedMarks[mark] = true

					task.delay(3, function()
						context.touchedMarks[mark] = nil
					end)

					return true
				end
			end
		end

		context.touchedMarks[mark] = true

		task.delay(3, function()
			context.touchedMarks[mark] = nil
		end)

		return true
	end

	local function followMarks(startMark, options)
		local now = os.clock()
		local v134 = { v = startMark }
		local now2

		while true do
			if not v134 or not (os.clock() - now < 4) then
				return
			else
				if not context.RunService.Heartbeat:Wait() then
					return
				end
				now2 = os.clock()

				if context.distanceTo(v134.v.Position, true) > 6 then
					context.getHumanoid():MoveTo(v134.v.Position)
				end

				while
					not (
						not context.tracked().precise2[v134.v.ID]
						or not (not not (context.distanceTo(v134.v.Position, true) > 6) and os.clock() - now2 < 4)
					)
				do
					context.RunService.Heartbeat:Wait()
				end

				local mark = v134.v
				local matchCount = 0
				local totalCount = 0
				local best = nil
				context.touchedMarks[mark] = true

				task.delay(3, function()
					context.touchedMarks[mark] = nil
				end)

				for _, candidate in pairs(context.tracked().precise2) do
					totalCount += 1

					if
						not candidate.Touched
						and not context.touchedMarks[candidate]
						and not (
							(not options.ignorefield or context.getFieldAt(candidate.Position))
								and not (not options.ignorefield and context.getFieldAt(candidate.Position) == context.currentField())
							or not (not options.avoid or not context.isPathClear(candidate.Position, options.avoid))
						)
					then
						matchCount += 1
						local distance = context.distanceTo(candidate.Position, true)

						if not best or distance < best.d then
							best = { d = distance, v = candidate }
						end
					end
				end

				if totalCount > 2 and matchCount == 0 then
					break
				end
				v134 = best
			end
		end

		while not (not context.tracked().precise2[v134.v.ID] or not (os.clock() - now2 < 4)) do
			context.RunService.Heartbeat:Wait()
		end
	end

	return dodgePrecise, followPrecise, dodgeMarks, followMarks
end
