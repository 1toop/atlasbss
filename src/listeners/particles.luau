return function(context)
	context.connections:Add(
		"particles",
		workspace.Particles.ChildAdded:Connect(function(n)
			local L = n.Name

			if L == "WarningDisk" then
				if
					context.cfg().autofarm.farmmeteorshowers
					and context.RunService.Heartbeat:Wait()
					and n.BrickColor.Name == "Royal purple"
				then
					context.tracked().meteors[n] = true
				end

				if n.Size.X < 10 and context.cfg().autofarm.farmshowers then
					context.tracked().showers[n] = os.time()
				elseif n.Size.X > 38 then
					context.tracked().crabcoconuts[n] = os.time()

					if context.state().coconuts then
						context.state().coconuts += 1
					end
				elseif
					n.Size.X > 20
					and n.Size.X < 40
					and (
						context.cfg().autofarm.farmcoconuts
						or context.cfg().autofarm.farmcombococonuts
						or context.cfg().convert.coconut
					)
				then
					if n:FindFirstChild("GuiAttach") then
						context.tracked().combococonuts[n] = true
					else
						context.tracked().coconuts[n] = os.time()
						local P

						P = n.ChildAdded:Connect(function(l)
							if l.Name == "GuiAttach" then
								context.tracked().coconuts[n] = nil
								context.tracked().combococonuts[n] = true
								P:Disconnect()
							end
						end)

						task.wait(0.25)

						if P then
							P:Disconnect()
						end
					end
				elseif n.Size.X == 10 and context.cfg().combat.killvicious then
					context.tracked().avoid[n] = 8
				end
			elseif L == "AreaRing" and context.cfg().autofarm.farmmarks then
				context.tracked().marks[n] = true
			elseif
				L == "Bubble"
				and not context.state().bubbleHook
				and (
					context.cfg().autofarm.farmbubbles
					or context.cfg().autofarm.autopopstar
					or context.cfg().face.bubbles
					or context.cfg().face.gbubbles
				)
			then
				context.tracked().bubbles[n] = true
			elseif
				L == "Crosshair"
				and not context.state().precise
				and (
					context.cfg().autofarm.farmprecise
					or context.cfg().autofarm.farmprecisemark
					or context.cfg().convert.standInPrecise
				)
			then
				context.tracked().precise[n] = true
			elseif L == "DustBunnyInstance" and context.cfg().autofarm.farmfuzzbombs then
				context.tracked().fuzzbombs[n] = true
			elseif L == "Guiding Star" and context.cfg().autofarm.autoguidingstar then
				context.tracked().guiding[n] = true
			elseif L == "Grenade" and (context.cfg().combat.killcommando or context.cfg().combat.commandohelp) then
				context.tracked().grenades[n] = true
			elseif L == "Triangle" and context.cfg().autofarm.farmtriangulate then
				context.tracked().triangulate[n] = true
			elseif L == "StickBugTotem" and context.cfg().stickbug.destroytotems then
				context.tracked().totems[n] = true
			elseif (L == "Gust" or L == "TornadoInstance") and context.cfg().combat.killwindy then
				context.tracked().avoid[n] = 22
			elseif
				L == "PetalPart"
				and (
					context.cfg().autofarm.farmblooms
					or context.cfg().autofarm.farmpetals
					or context.cfg().autoquest.blooms
				)
			then
				context.tracked().petals[n] = true
			end
		end)
	)

	context.connections:Add(
		"particles2",
		workspace.Particles.ChildRemoved:Connect(function(n)
			local H = n.Name

			if H == "WarningDisk" then
				if n.BrickColor.Name == "Royal purple" then
					context.tracked().meteors[n] = nil
				end

				if n.Size.X < 10 then
					context.tracked().showers[n] = nil
				elseif n.Size.X > 38 then
					context.tracked().crabcoconuts[n] = nil
				elseif n.Size.X > 20 and n.Size.X < 40 then
					context.tracked().combococonuts[n] = nil
					context.tracked().coconuts[n] = nil
				elseif n.Size.X == 10 then
					task.wait(2)

					if context.tracked() then
						context.tracked().avoid[n] = nil
					end
				end
			elseif H == "AreaRing" then
				context.tracked().marks[n] = nil
			elseif H == "Bubble" then
				context.tracked().bubbles[n] = nil
			elseif H == "Crosshair" and not context.state().precise then
				context.tracked().precise[n] = nil
			elseif H == "DustBunnyInstance" then
				context.tracked().fuzzbombs[n] = nil
			elseif H == "Guiding Star" then
				context.tracked().guiding[n] = nil
			elseif H == "Grenade" then
				context.tracked().grenades[n] = nil
			elseif H == "Triangle" then
				context.tracked().triangulate[n] = nil
			elseif H == "StickBugTotem" then
				context.tracked().totems[n] = nil
			elseif H == "Gust" or H == "TornadoInstance" then
				context.tracked().avoid[n] = nil
			elseif H == "PetalPart" then
				context.tracked().petals[n] = nil
			end
		end)
	)

	context.connections:Add(
		"petalCollected",
		context.ReplicatedStorage.Events.PetalCollected.OnClientEvent:Connect(function(id)
			if id == nil then
				return
			end

			for petal in pairs(context.tracked().petals) do
				if petal.Name == true and petal.ID == id then
					context.tracked().petals[petal] = nil
				end
			end
		end)
	)
end
