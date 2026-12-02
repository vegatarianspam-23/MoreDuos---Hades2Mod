---@meta _


local OVERRIDE_SUFFIX = '.tuning.lua'
local REFERENCE_SUFFIX = '.tuning.reference.lua'
local RARITY_ORDER = { Common = 1, Rare = 2, Epic = 3, Heroic = 4, Legendary = 5, Perfect = 6 }


local function override_path(suffix)
	local ok, folder = pcall(rom.paths.config)
	if not ok or type(folder) ~= 'string' then return nil end
	return rom.path.combine(folder, _PLUGIN.guid .. suffix)
end


local function override_read(path)
	local file = io.open(path, 'r')
	if not file then return nil end
	local text = file:read('*a')
	file:close()
	return text
end


local function override_write(path, text)
	local file = io.open(path, 'w')
	if not file then return false end
	file:write(text)
	file:close()
	return true
end


local function override_lookup(path)
	local value = mod.tuning
	for name in path:gmatch('[^.]+') do
		if type(value) ~= 'table' then return nil end
		value = value[name]
	end
	return value
end


local function override_sorted_keys(value)
	local keys = {}
	for key in pairs(value) do table.insert(keys, key) end
	table.sort(keys, function(a, b)
		local rankA, rankB = RARITY_ORDER[a], RARITY_ORDER[b]
		if rankA and rankB then return rankA < rankB end
		if rankA or rankB then return rankA ~= nil end
		return tostring(a) < tostring(b)
	end)
	return keys
end


local function override_literal(value)
	local kind = type(value)
	if kind == 'string' then return string.format('%q', value) end
	if kind == 'number' then
		if value == math.floor(value) and math.abs(value) < 1e15 then return string.format('%d', value) end
		return string.format('%.10g', value)
	end
	if kind ~= 'table' then return tostring(value) end

	local parts = {}
	if value[1] ~= nil then
		for _, item in ipairs(value) do table.insert(parts, override_literal(item)) end
	else
		for _, key in ipairs(override_sorted_keys(value)) do
			local name = type(key) == 'string' and key:match('^[%a_][%w_]*$') and key or ('[' .. override_literal(key) .. ']')
			table.insert(parts, name .. ' = ' .. override_literal(value[key]))
		end
	end
	if #parts == 0 then return '{}' end
	return '{ ' .. table.concat(parts, ', ') .. ' }'
end


local function override_template(header)
	local lines = {}
	for _, text in ipairs(header) do table.insert(lines, '-- ' .. text) end
	table.insert(lines, '')
	table.insert(lines, 'return {')

	local open = {}
	local function close_to(level)
		for depth = #open, level + 1, -1 do
			table.insert(lines, string.rep('\t', depth) .. '},')
			open[depth] = nil
		end
	end

	for _, entry in ipairs(tuning_override_keys or {}) do
		local path, description = entry[1], entry[2]
		local value = override_lookup(path)
		if value ~= nil then
			local names = {}
			for name in path:gmatch('[^.]+') do table.insert(names, name) end
			local depth = #names - 1

			local shared = 0
			while shared < depth and open[shared + 1] == names[shared + 1] do shared = shared + 1 end
			close_to(shared)

			for level = shared + 1, depth do
				if level == 1 and lines[#lines] ~= 'return {' then table.insert(lines, '') end
				table.insert(lines, string.rep('\t', level) .. names[level] .. ' = {')
				open[level] = names[level]
			end

			local line = '-- ' .. names[#names] .. ' = ' .. override_literal(value) .. ','
			if description then line = line .. '  -- ' .. description end
			table.insert(lines, string.rep('\t', depth + 1) .. line)
		end
	end

	close_to(0)
	table.insert(lines, '}')
	return table.concat(lines, '\n') .. '\n'
end


local function override_load(path, text, status)
	local chunk, message = load(text, '=' .. _PLUGIN.guid .. OVERRIDE_SUFFIX, 't', {})
	if not chunk then
		table.insert(status.Problems, message)
		return nil
	end

	local ok, result = pcall(chunk)
	if not ok then
		table.insert(status.Problems, tostring(result))
		return nil
	end
	if result == nil then return nil end
	if type(result) ~= 'table' then
		table.insert(status.Problems, 'The file must return a table, so it was skipped')
		return nil
	end
	return result
end


local function override_merge(target, source, prefix, status)
	for key, value in pairs(source) do
		local name = prefix .. tostring(key)
		local current = target[key]
		if current == nil then
			table.insert(status.Problems, name .. ' is not a tuning value, so it was skipped')
		elseif type(current) ~= type(value) then
			table.insert(status.Problems, name .. ' should be a ' .. type(current) .. ', so it was skipped')
		elseif type(value) == 'table' and current[1] == nil and value[1] == nil then
			override_merge(current, value, name .. '.', status)
		else
			target[key] = value
			table.insert(status.Applied, name)
		end
	end
end


local function override_apply()
	local status = { Applied = {}, Problems = {} }
	mod.TuningOverride = status

	local path = override_path(OVERRIDE_SUFFIX)
	local referencePath = override_path(REFERENCE_SUFFIX)
	if not path or not referencePath then
		table.insert(status.Problems, 'Could not find the config folder, so no overrides were loaded')
		return
	end
	status.Path = path

	local overrideName = _PLUGIN.guid .. OVERRIDE_SUFFIX
	local referenceName = _PLUGIN.guid .. REFERENCE_SUFFIX

	local reference = override_template({
		'Current ' .. _PLUGIN.guid .. ' tuning defaults. The mod rewrites this file every time the game starts.',
		'Do not edit this file. Copy a line into ' .. overrideName .. ' and change it there.',
	})
	if override_read(referencePath) ~= reference then override_write(referencePath, reference) end

	local text = override_read(path)
	if not text then
		local template = override_template({
			_PLUGIN.guid .. ' tuning overrides. Mod updates never change or replace this file.',
			'Remove the -- at the start of a line to use your own value, then restart the game.',
			'Values added by later updates are listed in ' .. referenceName .. '.',
		})
		status.Created = override_write(path, template)
		return
	end

	local values = override_load(path, text, status)
	if values then override_merge(mod.tuning, values, '', status) end

	for _, problem in ipairs(status.Problems) do
		print(_PLUGIN.guid .. ' tuning override: ' .. problem)
	end
end


function tuning_override_draw()
	local status = mod and mod.TuningOverride
	if not status then return end
	if not rom.ImGui.CollapsingHeader('Tuning Overrides##TuningOverrides') then return end

	if status.Path then
		rom.ImGui.TextWrapped('Your file: ' .. status.Path)
	end
	if status.Created then
		rom.ImGui.TextWrapped('Created your override file. Remove the -- at the start of a line to use your own value, then restart the game.')
	elseif status.Path then
		rom.ImGui.TextWrapped(#status.Applied .. ' value(s) overridden. Restart the game after editing the file.')
		for _, name in ipairs(status.Applied) do rom.ImGui.TextWrapped('  ' .. name) end
	end
	for _, problem in ipairs(status.Problems) do
		rom.ImGui.TextWrapped('Problem: ' .. problem)
	end
end


override_apply()
