local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local serde = require("@lune/serde")

local root = process.args[1] or "."
local destination = process.args[2] or root .. "/ratlas.lua"
local source_root = root .. "/src/"

local function find_imports(source)
	local imports = {}
	local pending = {}
	local previous
	local position = 1
	local length = #source

	local function process_token()
		local first = pending[1]
		local second = pending[2]
		local third = pending[3]
		local fourth = pending[4]

		if first and first.kind == "name" and first.value == "require" and previous ~= "." and previous ~= ":" then
			local argument = second and second.kind == "string" and second or nil
			local last = second

			if second and second.value == "(" then
				argument = third and third.kind == "string" and third or nil
				last = fourth
			end

			if argument and argument.value:sub(1, 3) == "@s/" then
				assert(
					last and (second.value ~= "(" or last.value == ")"),
					"project imports must use a single literal path"
				)
				table.insert(imports, { start = first.start, finish = last.finish, path = argument.value })
			end
		end

		previous = first and first.value
		table.remove(pending, 1)
	end

	local function emit(kind, value, first, last)
		table.insert(pending, { kind = kind, value = value, start = first, finish = last })
		if #pending == 4 then
			process_token()
		end
	end

	local function long_string(start)
		local equals = source:match("^%[(=*)%[", start)
		if equals == nil then
			return nil
		end
		local content_start = start + #equals + 2
		local close_start, close_end = source:find("]" .. equals .. "]", content_start, true)
		assert(close_start, "unterminated long string or comment")
		return close_end, source:sub(content_start, close_start - 1)
	end

	local scan_code
	local scan_template

	scan_template = function()
		local start = position
		emit("symbol", "`", start, start)
		position += 1
		while position <= length do
			local char = source:sub(position, position)
			if char == "\\" then
				position += 2
			elseif char == "`" then
				emit("symbol", "`", position, position)
				position += 1
				return
			elseif char == "{" then
				emit("symbol", "{", position, position)
				position += 1
				scan_code(true)
			else
				position += 1
			end
		end
		error("unterminated interpolated string")
	end

	scan_code = function(stop_at_brace)
		local depth = 0
		while position <= length do
			local start = position
			local char = source:sub(position, position)
			local next_char = source:sub(position + 1, position + 1)

			if char:match("%s") then
				position += 1
			elseif char == "-" and next_char == "-" then
				local last = long_string(position + 2)
				position = if last then last + 1 else (source:find("\n", position + 2, true) or length) + 1
			elseif char == '"' or char == "'" then
				position += 1
				while position <= length do
					local current = source:sub(position, position)
					if current == "\\" then
						position += 2
					elseif current == char then
						break
					else
						position += 1
					end
				end
				assert(position <= length, "unterminated string")
				emit("string", source:sub(start + 1, position - 1), start, position)
				position += 1
			elseif char == "[" then
				local last, value = long_string(position)
				if last then
					emit("string", value, start, last)
					position = last + 1
				else
					emit("symbol", char, start, start)
					position += 1
				end
			elseif char == "`" then
				scan_template()
			elseif char:match("[%a_]") then
				local last = position + 1
				while last <= length and source:sub(last, last):match("[%w_]") do
					last += 1
				end
				emit("name", source:sub(start, last - 1), start, last - 1)
				position = last
			elseif char:match("%d") then
				local last = position + 1
				while last <= length and source:sub(last, last):match("[%d_]") do
					last += 1
				end
				emit("number", "number", start, last - 1)
				position = last
			else
				emit("symbol", char, start, start)
				position += 1
				if stop_at_brace and char == "{" then
					depth += 1
				elseif stop_at_brace and char == "}" then
					if depth == 0 then
						return
					end
					depth -= 1
				end
			end
		end
		assert(not stop_at_brace, "unterminated interpolated expression")
	end

	scan_code(false)
	while #pending > 0 do
		process_token()
	end
	return imports
end

local function resolve_path(alias)
	local path = alias:sub(4)
	assert(path ~= "" and path:match("^[%w_./-]+$"), "invalid project import: " .. alias)
	assert(
		path:sub(1, 1) ~= "/" and not path:find("//", 1, true) and path:sub(-1) ~= "/",
		"invalid project import: " .. alias
	)
	for segment in path:gmatch("[^/]+") do
		assert(segment ~= "." and segment ~= "..", "invalid project import: " .. alias)
	end

	local base = source_root .. path
	local candidates = if path:match("%.lua[u]?$")
		then { base }
		else { base .. ".luau", base .. ".lua", base .. "/init.luau", base .. "/init.lua" }
	for _, candidate in ipairs(candidates) do
		if fs.isFile(candidate) then
			return candidate
		end
	end
	error("project module not found: " .. alias)
end

local modules = {}
local module_paths = {}
local module_ids = {}
local loading = {}

local function transform(source, name)
	assert(not source:find("__ratlas_require", 1, true), "reserved name in " .. name)
	assert(not source:find("__ratlas_modules", 1, true), "reserved name in " .. name)
	assert(not source:find("__ratlas_cache", 1, true), "reserved name in " .. name)

	local chunks = {}
	local cursor = 1
	for _, import in ipairs(find_imports(source)) do
		local path = resolve_path(import.path)
		assert(not loading[path], "circular project import: " .. import.path)
		local id = module_ids[path]
		if not id then
			id = #modules + 1
			module_ids[path] = id
			module_paths[id] = "src/" .. path:sub(#source_root + 1)
			modules[id] = false
			loading[path] = true
			modules[id] = transform(fs.readFile(path), path)
			loading[path] = nil
		end
		table.insert(chunks, source:sub(cursor, import.start - 1))
		local _, newlines = source:sub(import.start, import.finish):gsub("\n", "")
		table.insert(chunks, "__ratlas_require(" .. id .. ")" .. string.rep("\n", newlines))
		cursor = import.finish + 1
	end
	table.insert(chunks, source:sub(cursor))
	return table.concat(chunks)
end

local entry = source_root .. "main.luau"
local code = transform(fs.readFile(entry), entry)
local output = code
local source_map = {}
if #modules > 0 then
	local chunks = {}
	local line = 1
	local function append(text)
		table.insert(chunks, text)
		local _, count = text:gsub("\n", "")
		line += count
	end
	append("local __ratlas_modules = {}\nlocal __ratlas_cache = {}\n")
	append("local function __ratlas_require(id)\n")
	append("\tlocal cached = __ratlas_cache[id]\n")
	append("\tif not cached then\n")
	append("\t\tcached = { __ratlas_modules[id]() }\n")
	append("\t\t__ratlas_cache[id] = cached\n")
	append("\tend\n")
	append("\treturn cached[1]\nend\n")
	for id, module in ipairs(modules) do
		append("__ratlas_modules[" .. id .. "] = function()\n")
		local first = line
		append(module)
		table.insert(
			source_map,
			{ file = module_paths[id], first = first, last = line - (module:sub(-1) == "\n" and 1 or 0) }
		)
		append("\nend\n")
	end
	local first = line
	append(code)
	table.insert(source_map, { file = "src/main.luau", first = first, last = line - (code:sub(-1) == "\n" and 1 or 0) })
	output = table.concat(chunks)
else
	local _, lines = code:gsub("\n", "")
	table.insert(source_map, { file = "src/main.luau", first = 1, last = lines + (code:sub(-1) == "\n" and 0 or 1) })
end

luau.compile(output)
local temporary = destination .. ".tmp." .. tostring(math.floor(os.clock() * 1000000))
fs.writeFile(temporary, output)
fs.move(temporary, destination, true)
fs.writeFile(destination .. ".map.json", serde.encode("json", source_map, true))
print("Built " .. destination .. " (" .. #modules .. " modules)")
