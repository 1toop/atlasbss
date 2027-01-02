return function(context)
	local setFacing

	setFacing = function(enabled)
		if not enabled or context.threads:Get("face") then
			if
				not enabled
				and not context.cfg().face.balloons
				and not context.cfg().face.gballoons
				and not context.cfg().face.bubbles
				and not context.cfg().face.gbubbles
				and not context.cfg().face.blooms
				and not context.cfg().face.center
				and not context.cfg().face.fires
			then
				context.threads:Cancel("face")
				context.state().stopdig = nil

				if not context.state().questgyro and context.state().gyro then
					context.state().gyro:Destroy()
					context.state().gyro = nil
				end
			end
		else
			context.threads:Add("face", function()
				while context.RunService.Heartbeat:Wait() do
					if
						not context.cfg().autofarm.enabled
						or not (not context.state().stop and not context.state().stopface)
					then
						if not context.state().questgyro and context.state().gyro then
							context.state().gyro:Destroy()
							context.state().gyro = nil
						else
							context.state().stopdig = nil
						end
					else
						local faceTarget = nil
						local field = context.getFieldAt(context.getRootPart().Position)

						if field then
							if context.cfg().face.bubbles then
								for k, bubble in pairs(context.tracked().bubbles) do
									if type(k) == "number" then
										k = bubble
									end

									if context.distanceTo(k.Position, true) > 6 then
										if context.getFieldAt(k.Position) == field then
											local distance = context.distanceTo(k.Position, true)

											if not faceTarget or faceTarget.d < distance then
												faceTarget = { d = distance, v = k }
											end
										end
									end
								end
							end

							if context.cfg().face.gbubbles then
								for k, bubble in pairs(context.tracked().bubbles) do
									if type(k) == "number" then
										k = bubble
									end

									if
										not (
											(k.Name ~= true or not k.Gold)
												and (k.Name == true or k.BrickColor.Name ~= "Fire Yellow")
											or not (
												not not (context.distanceTo(k.Position, true) > 6)
												and context.getFieldAt(k.Position) == field
											)
										)
									then
										local distance = context.distanceTo(k.Position, true)

										if not faceTarget or faceTarget.d < distance then
											faceTarget = { d = distance, v = k }
										end
									end
								end
							end

							if not (not context.cfg().face.balloons or not context.buffs()["Tidal Surge"]) then
								for k in pairs(context.tracked().balloons) do
									if
										not (
											not k:FindFirstChild("BalloonBody")
											or not k:FindFirstChild("PlayerName")
											or k.PlayerName.Value ~= context.localPlayer.Name
											or not (
												not not (context.distanceTo(k.BalloonBody.Position, true) > 6)
												and context.getFieldAt(k.BalloonBody.Position) == field
											)
										)
									then
										local distance = context.distanceTo(k.BalloonBody.Position, true)

										if not faceTarget or faceTarget.d < distance then
											faceTarget = { d = distance, v = k.BalloonBody }
										end
									end
								end
							end

							if not (not context.cfg().face.gballoons or not context.buffs()["Tidal Surge"]) then
								for k in pairs(context.tracked().balloons) do
									if
										not (
											not k:FindFirstChild("BalloonBody")
											or not k:FindFirstChild("PlayerName")
											or k.PlayerName.Value ~= context.localPlayer.Name
										)
									then
										if
											not (
												k.BalloonBody.BrickColor.Name ~= "Gold"
												or not (
													not not (context.distanceTo(k.BalloonBody.Position, true) > 6)
													and context.getFieldAt(k.BalloonBody.Position) == field
												)
											)
										then
											local distance = context.distanceTo(k.BalloonBody.Position, true)

											if not faceTarget or faceTarget.d < distance then
												faceTarget = { d = distance, v = k.BalloonBody }
											end
										end
									end
								end
							end

							if context.cfg().face.blooms then
								for k in pairs(context.tracked().blooms) do
									local Stem = k:FindFirstChild("Stem")

									if
										not (
											not Stem
											or not (
												not not (context.distanceTo(Stem.Position, true) > 6)
												and context.getFieldAt(Stem.Position) == field
											)
										)
									then
										local distance = context.distanceTo(Stem.Position, true)

										if not faceTarget or faceTarget.d < distance then
											faceTarget = { d = distance, v = Stem }
										end
									end
								end
							end

							if not context.cfg().face.fires or not context.cfg().face.refresh then
								if context.cfg().face.fires then
									for k, flame in pairs(context.tracked().flames) do
										local flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if
											(
												not flameIsObject
													and not (not k:FindFirstChild("PF") or not (not not (k.PF.Size.Keypoints[1].Value > 1.4) and k.PF.Color.Keypoints[1].Value.G > 0.2))
												or not (
													not flameIsObject
													or not (not not (k.Size > 1.4) and not k.Dark)
												)
											) and context.getFieldAt(k.Position) == field
										then
											local distance = context.distanceTo(k.Position, true)

											if distance > 4 and (not faceTarget or distance < faceTarget.d) then
												faceTarget = { d = distance, v = k }
											end
										end
									end
								end
							else
								local stopdig = nil

								for k, flame in pairs(context.tracked().flames) do
									local flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if
										not (
											not flameIsObject
											and not (
												not k:FindFirstChild("PF")
												or not (
													not not (k.PF.Size.Keypoints[1].Value > 1.4)
													and k.PF.Color.Keypoints[1].Value.G > 0.2
												)
											)
										)
									then
										if not flameIsObject then
											continue
										end

										if not (not not (k.Size > 1.4) and not k.Dark) then
											continue
										end
									end

									if context.getFieldAt(k.Position) == field then
										local distance = context.distanceTo(k.Position, true)

										if
											not (
												(not flameIsObject or not (not not (k.T > 3) and distance < 30))
												and not (
													not flameIsObject
													and not (not (os.clock() - flame < 3) or not (distance < 30))
												)
											)
										then
											stopdig = true
										end

										if
											(
													not flameIsObject
													or not (k.T < 3)
													or not (not not (distance > 4) and distance < 30)
												)
												and not (not flameIsObject and not not (os.clock() - flame > 3) and not not (distance > 4) and distance < 30)
											or not (not faceTarget or not faceTarget.flame or distance < faceTarget.d)
										then
											if
												distance > 4
												and (not faceTarget or not faceTarget.flame and distance < faceTarget.d)
											then
												faceTarget = { d = distance, v = k }
											end
										else
											faceTarget = { flame = true, d = distance, v = k }
										end
									end
								end

								if not faceTarget or not faceTarget.flame then
									context.state().stopdig = stopdig
								else
									context.state().stopdig = nil
								end
							end

							if
								not faceTarget
								and not (
									not context.cfg().face.center
									or not (context.distanceTo(context.position(), true) > 6)
								)
							then
								faceTarget = { v = field }
							end
						end

						if context.cfg().face.method ~= "BodyGyro" then
							if faceTarget then
								if
									context.UserInputService.MouseIcon
									~= "rbxasset://textures/MouseLockedCursor.png"
								then
									context.input.prepareInput()
									context.input.pressKey(Enum.KeyCode.LeftShift)
								end

								local position2 = faceTarget.v.Position
								local currentCamera = workspace.CurrentCamera
								currentCamera.CFrame = CFrame.lookAt(
									currentCamera.CFrame.Position,
									Vector3.new(position2.X, currentCamera.CFrame.Position.Y - 30, position2.Z)
								)
							end
						else
							local rootPart = context.getRootPart()
							local gyro = context.state().gyro

							if not gyro then
								gyro = Instance.new("BodyGyro")
								context.state().gyro = gyro
								gyro.D = 0
								gyro.P = 5000
								gyro.Parent = rootPart
							end

							if not faceTarget then
								gyro.MaxTorque = Vector3.new(0, 0, 0)
							else
								gyro.MaxTorque = Vector3.new(0, math.huge, 0)
								gyro.CFrame = CFrame.new(rootPart.Position, faceTarget.v.Position)
							end
						end
					end
				end
			end)
		end
	end

	return setFacing
end
