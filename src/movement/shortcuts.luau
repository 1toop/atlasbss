return function(getState, getPathLinks, getCannonLinks, getJumpLinks)
	local function setCannonPaths(enable)
		if not enable or getState().cannon then
			if not enable and getState().cannon then
				getState().cannon = nil

				for k, linkSet in pairs(getCannonLinks()) do
					for k2 in pairs(linkSet) do
						getPathLinks()[k][k2] = nil
					end
				end
			end
		else
			getState().cannon = true

			for k, linkSet in pairs(getCannonLinks()) do
				for k2, linkLabel in pairs(linkSet) do
					getPathLinks()[k][k2] = { bidirectional = false, label = linkLabel }
				end
			end
		end
	end

	local function setJumpPaths(enable)
		if not enable or getState().jump then
			if not enable and getState().jump then
				getState().jump = nil

				for k, linkSet in pairs(getJumpLinks()) do
					for k2 in pairs(linkSet) do
						getPathLinks()[k][k2] = nil
					end
				end
			end
		else
			getState().jump = true

			for k, linkSet in pairs(getJumpLinks()) do
				for k2, linkLabel in pairs(linkSet) do
					getPathLinks()[k][k2] = { bidirectional = false, label = linkLabel }
				end
			end
		end
	end

	return setCannonPaths, setJumpPaths
end
