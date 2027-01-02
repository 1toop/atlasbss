return function(context)
	local watchFlowers, watchBlooms

	watchFlowers = function(enable)
		if not enable or context.connections:Get("flowers") then
			if not enable and not context.cfg().autofarm.farmleaves and not context.cfg().autoquest.ants then
				context.connections:Cancel("flowers")
				context.connections:Cancel("flowers2")
			end
		else
			local Flowers = workspace:FindFirstChild("Flowers")
			if not Flowers then
				return
			end

			context.connections:Add(
				"flowers",
				Flowers.DescendantAdded:Connect(function(descendant)
					if descendant.Name == "LeafBurst" or descendant.Name == "Sparkles" then
						context.tracked().leaves[descendant.Parent] = true
					elseif descendant.Name == "FireParticles" then
						context.tracked().antfire[descendant.Parent] = true
					end
				end)
			)

			context.connections:Add(
				"flowers2",
				Flowers.DescendantRemoving:Connect(function(descendant)
					if descendant.Name == "LeafBurst" or descendant.Name == "Sparkles" then
						context.tracked().leaves[descendant.Parent] = nil
					elseif descendant.Name == "FireParticles" then
						context.tracked().antfire[descendant.Parent] = nil
					end
				end)
			)
		end
	end

	watchBlooms = function(enable)
		if not enable or context.connections:Get("blooms") then
			if not enable and not context.cfg().autofarm.farmblooms and not context.cfg().face.blooms then
				context.connections:Cancel("blooms")
				context.connections:Cancel("blooms2")
				table.clear(context.tracked().blooms)
			end
		else
			context.connections:Add(
				"blooms",
				workspace.Happenings.PoppablePlants.ChildAdded:Connect(function(child)
					context.tracked().blooms[child] = true
				end)
			)

			context.connections:Add(
				"blooms2",
				workspace.Happenings.PoppablePlants.ChildRemoved:Connect(function(child)
					context.tracked().blooms[child] = nil
				end)
			)

			for _, child in ipairs(workspace.Happenings.PoppablePlants:GetChildren()) do
				context.tracked().blooms[child] = true
			end
		end
	end

	return watchFlowers, watchBlooms
end
