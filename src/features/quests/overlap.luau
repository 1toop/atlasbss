return function(context)
	local questTasks = context.questTasks
	local threads = context.threads
	local localPlayer = context.localPlayer
	local getFieldAt = context.getFieldAt
	local distanceTo = context.distanceTo

	questTasks.check = function(quest, queryPosition)
		if not quest.items then
			return true
		end

		for _, item in ipairs(quest.items) do
			local radius = quest.itemtype == "marks" and item.Size.X / 2 - 2 or 10
			if not (math.abs(queryPosition.X - item.Position.X) < radius) then
				continue
			end

			if not (math.abs(queryPosition.Z - item.Position.Z) < radius) then
				continue
			end
			return true
		end
	end

	questTasks.task = function(quest, enable)
		if not enable or threads:Get("overlap") then
			if not enable and not context.cfg().autofarm.farmballoons2 and not context.cfg().autofarm.farmmarks then
				threads:Cancel("overlap")
			end
		else
			threads:Add("overlap", function()
				while task.wait(1) do
					local items = {}

					if context.cfg().autofarm.farmballoons2 then
						for k in pairs(context.tracked().balloons) do
							local BalloonBody = k:FindFirstChild("BalloonBody")
							local PlayerName = k:FindFirstChild("PlayerName")

							if BalloonBody then
								if PlayerName then
									if PlayerName.Value == localPlayer.Name then
										if getFieldAt(BalloonBody.Position) == context.currentField() then
											local group = {}

											for k2 in pairs(context.tracked().balloons) do
												local BalloonBody2 = k2:FindFirstChild("BalloonBody")
												local PlayerName2 = k2:FindFirstChild("PlayerName")

												if
													not (
														not BalloonBody2
														or not PlayerName2
														or PlayerName2.Value ~= localPlayer.Name
														or getFieldAt(BalloonBody2.Position)
															~= context.currentField()
													)
												then
													if
														(BalloonBody.Position - BalloonBody2.Position).magnitude < 10
													then
														table.insert(group, BalloonBody2)
													end
												end
											end

											if not (#items < #group) then
												if #group == #items then
													local nearestNew = nil
													local nearestOverlap = nil

													for _, candidate in ipairs(group) do
														local distance = distanceTo(candidate.Position, true)

														if not nearestNew or distance < nearestNew.d then
															nearestNew = { d = distance, v = candidate }
														end
													end

													for _, item in ipairs(items) do
														local distance = distanceTo(item.Position, true)

														if not nearestOverlap or distance < nearestOverlap.d then
															nearestOverlap = { d = distance, v = item }
														end
													end

													if nearestNew then
														if nearestOverlap then
															if nearestNew.d < nearestOverlap.d then
																items = group
															end
														end
													end
												end
											else
												items = group
											end
										end
									end
								end
							end
						end
					end

					if #items > 0 then
						quest.items = items
						quest.itemtype = "balloons"
					elseif not context.cfg().autofarm.farmmarks then
						quest.items = nil
					else
						for k, mark in pairs(context.tracked().marks) do
							if type(k) == "number" then
								k = mark
							end

							if getFieldAt(k.Position) == context.currentField() then
								local group = {}

								for k2, mark2 in pairs(context.tracked().marks) do
									if type(k2) == "number" then
										k2 = mark2
									end

									if getFieldAt(k2.Position) == context.currentField() then
										if (k.Position - k2.Position).magnitude < k.Size.X / 2 + k2.Size.X / 2 then
											table.insert(group, k2)
										end
									end
								end

								if not (#items < #group) then
									if #group == #items then
										local nearestNew = nil
										local nearestOverlap = nil

										for _, candidate in ipairs(group) do
											local distance = distanceTo(candidate.Position, true)

											if not nearestNew or distance < nearestNew.d then
												nearestNew = { d = distance, v = candidate }
											end
										end

										for _, item in ipairs(items) do
											local distance = distanceTo(item.Position, true)

											if not nearestOverlap or distance < nearestOverlap.d then
												nearestOverlap = { d = distance, v = item }
											end
										end

										if nearestNew and nearestOverlap and nearestNew.d < nearestOverlap.d then
											items = group
										end
									end
								else
									items = group
								end
							end
						end

						if #items > 0 then
							quest.items = items
							quest.itemtype = "marks"
						else
							quest.items = nil
						end
					end
				end
			end)
		end
	end
end
