return function(folderApi, uiParts, box, fieldClones, clone)
	folderApi.AddTextBox = function(placeholderText, callback, text, skipInitialCallback, options)
		local textBoxApi = {}
		local clone5 = uiParts.textbox:Clone()
		local textBox = clone5.TextBox

		if not (not options or not options.Size) then
			clone5.Size = UDim2.new(0, options.Size, 0, 20)
		end

		textBox.PlaceholderText = placeholderText
		clone5.Parent = box

		textBox.FocusLost:Connect(function()
			if not options or not options.Number then
				callback(textBox.Text)
			else
				local numberValue = tonumber(textBox.Text)
				if not numberValue then
					textBox.Text = ""
					return
				end
				callback(numberValue)
			end

			if not (not options or not options.Clear) then
				textBox.Text = ""
			end
		end)

		if text then
			textBox.Text = text

			if not skipInitialCallback then
				callback(text)
			end
		end

		textBoxApi.Set = function(text2)
			if text2 then
				textBox.Text = text2
				callback(text2)
			end
		end

		table.insert(fieldClones, { placeholderText, clone })
		return textBoxApi
	end
end
