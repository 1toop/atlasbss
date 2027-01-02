return function(context)
	local controls = context.controls
	local reportStatus = context.reportStatus
	local goTo = context.goTo

	local useToyTimed

	useToyTimed = function(label)
		local ok = not context.toyUse().time[label]

		if not ok then
			local lastUse = context.toyUse().time[label]
			ok = not (os.clock() - lastUse < 300)
		end

		if ok then
			if context.cfg().toys.stackmethod ~= "Tickets" or context.inventory():Has({ Ticket = 25 }) then
				if context.cfg().toys.stackmethod ~= "Stickers" then
					reportStatus(3)
					context.logger().log("Doing Sticker Stacker")
					goTo(workspace.Toys[label].Platform.Position, label)
					context.toyUse().time[label] = os.clock()
					context.gameApi():Event("StickerStackActivate", "Tickets")
				else
					local selectedCount = 0

					if context.cfg().toys.stackselect then
						for k in pairs(context.cfg().toys.stackselect) do
							selectedCount += 1
						end
					end

					if selectedCount == 0 then
						controls["Auto Sticker Stacker"].Set(false)
						context.ui().Notify("Auto Sticker Stacker", "No stickers selected")
						return
					end

					local stickerFile = nil
					local stickerName = nil
					local donatableFiles = context.secureCall()(
						context.gameApi().StickerStack.GetDonatableStickerFiles,
						context.gameApi():Cache()
					)
					if not donatableFiles then
						context.toyUse().time[label] = os.clock()
						return
					end

					for _, file in ipairs(donatableFiles) do
						local typeName = context.secureCall()(file.GetTypeName, file)

						if typeName then
							if not string.find(typeName, "Star Sign") then
								if not string.find(typeName, "Cub Skin") then
									if context.cfg().toys.stackselect[typeName] then
										stickerName = typeName
										stickerFile = file
										break
									end
								end
							end
						end
					end

					if not stickerFile then
						context.toyUse().time[label] = os.clock()
						return
					end
					reportStatus(3)
					context.logger().log("Doing Sticker Stacker (" .. stickerName .. ")")
					goTo(workspace.Toys[label].Platform.Position, label)
					context.toyUse().time[label] = os.clock()
					context.gameApi():Event("StickerStackActivate", stickerFile)
				end

				return
			end
		end
	end

	return useToyTimed
end
