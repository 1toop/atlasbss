return function(context)
	if workspace:FindFirstChild("Collectibles") then
		context.connections:Add(
			"collectibles",
			workspace.Collectibles.ChildAdded:Connect(function(n)
				local u = n.FrontDecal.Texture

				if u == "rbxassetid://1629547638" then
					context.tracked().tokenlink[n] = true
				else
					context.tracked().tokens[n] = true
				end
			end)
		)

		context.connections:Add(
			"collectibles2",
			workspace.Collectibles.ChildRemoved:Connect(function(n)
				context.tracked().tokenlink[n] = nil
				context.tracked().tokens[n] = nil
			end)
		)
	end
end
