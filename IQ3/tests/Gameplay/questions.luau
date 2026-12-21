-- Independent arithmetic and general knowledge oracle, limited to generated prompts.
local gen = require("../../src/Server/Gameplay/Questions")
local facts = {
	{ "hexagon", 6 },
	{ "Right angle", 90 },
	{ "planets", 8 },
	{ "continents", 7 },
	{ "alphabet", 26 },
	{ "Triangle", 180 },
	{ "freezes", 0 },
	{ "century", 100 },
}
local function solve(s)
	for _, v in facts do
		if string.find(s, v[1], 1, true) then
			return v[2]
		end
	end
	local values = {}
	for n in s:gmatch("-?%d+") do
		table.insert(values, tonumber(n))
	end
	local a, b, c = table.unpack(values)
	local function has(v)
		return string.find(s, v, 1, true)
	end
	if has("Next") then
		return c + b - a
	end
	if has("√") then
		return math.sqrt(a)
	end
	if has("(x +") then
		return (values[4] + c) / a - b
	end
	if has("² −") then
		return a * a - b * c
	end
	if has("²") then
		return a ^ 2 + b
	end
	if has("x +") then
		return b - a
	end
	if has("x −") then
		return (c + b) / a
	end
	if has("%") then
		return a * b / 100
	end
	if has("/") then
		return a * c / b
	end
	if has("÷") then
		return a / b
	end
	if has("−") then
		return a - b
	end
	if has("(") then
		return (a + b) * c
	end
	if has("×") then
		return if c then a + b * c else a * b
	end
	return a + b
end
for i = 1, 7 do
	local recent = {}
	for j = 1, 5000 do
		local text, options, key = gen(i, recent)
		local result = solve(text)
		local matches = 0
		for _, n in options do
			if n == result then
				matches += 1
			end
		end
		assert(matches == 1 and options[key] == result, text)
	end
end
print("35000 independently solved prompts passed")
