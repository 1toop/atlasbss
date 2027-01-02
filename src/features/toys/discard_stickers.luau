return function(context)
	local controls = context.controls

	local function discardStickers()
		local selectedCount = 0

		if context.cfg().toys.discardselect then
			for k in pairs(context.cfg().toys.discardselect) do
				selectedCount += 1
			end
		end

		if selectedCount == 0 then
			controls["Auto Delete Stickers"].Set(false)
			context.ui().Notify("Auto Delete Stickers", "No stickers selected")
			return
		end

		context.inventory().time.discardstickers = os.clock()
		local Stickers = context.gameApi():Cache("Stickers")

		for _, sticker in ipairs(Stickers.Book) do
			local stickerName = context.secureCall()(sticker.GetTypeName, sticker)

			if
				not (
					not stickerName
					or not (
						not string.find(stickerName, "Star Sign")
						and not string.find(stickerName, "Cub Skin")
						and context.cfg().toys.discardselect[stickerName]
					)
				)
			then
				context.logger().log("Discarding", stickerName)
				context.gameApi():Event("StickerDiscard", sticker)
				task.wait(0.25)
			end
		end

		for _, sticker in ipairs(Stickers.Inbox) do
			local stickerName = context.secureCall()(sticker.GetTypeName, sticker)

			if
				not (
					not stickerName
					or not (
						not string.find(stickerName, "Star Sign")
						and not string.find(stickerName, "Cub Skin")
						and context.cfg().toys.discardselect[stickerName]
					)
				)
			then
				context.logger().log("Discarding", stickerName)
				context.gameApi():Event("StickerDiscard", sticker)
				task.wait(0.25)
			end
		end
	end

	return discardStickers
end
