local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local line = assert(tonumber(process.args[1]), "provide a line from ratlas.lua")
local path = process.args[2] or "ratlas.lua.map.json"
local source_map = serde.decode("json", fs.readFile(path))

for _, source in ipairs(source_map) do
	if line >= source.first and line <= source.last then
		print(source.file .. ":" .. (line - source.first + 1))
		return
	end
end

error("line is in generated build code")
