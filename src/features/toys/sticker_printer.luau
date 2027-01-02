return function(context)
	local getTimer = context.getTimer
	local setTimer = context.setTimer
	local controls = context.controls
	local reportStatus = context.reportStatus
	local goTo = context.goTo
	local input = context.input

	local function stickerPrinter(name)
		if not getTimer(name) then
			local printerTime = context.gameApi():Cache({ "SystemTimes", "StickerPrinter" })
			if not (not printerTime or not (workspace:GetServerTimeNow() - printerTime <= 3600)) then
				setTimer(name, os.time() + (3600 - (workspace:GetServerTimeNow() - printerTime)))
				return
			end
		end

		local selectedCount = 0
		local eggType = nil

		if context.cfg().toys.printereggs then
			for k in pairs(context.cfg().toys.printereggs) do
				selectedCount += 1
			end
		end

		if selectedCount == 0 then
			controls["Auto Sticker Printer"].Set(false)
			context.ui().Notify("Auto Sticker Printer", "No egg types selected")
			return
		end

		local inventoryItems = context.inventory():Fetch()

		for k in pairs(context.cfg().toys.printereggs) do
			if inventoryItems[k] then
				eggType = k
				break
			end
		end

		if not eggType then
			setTimer(name, os.time() + 300)
			return
		end
		reportStatus(3)
		context.logger().log("Doing Sticker Printer (" .. eggType .. ")")
		goTo(workspace.Toys[name].Platform.Position, name)
		context.gameApi():Event("StickerPrinterActivate", eggType)
		task.wait(0.5)
		setTimer(name, os.time() + 3608)
		task.wait(8)
		input:closeEggMenu()
	end

	return stickerPrinter
end
