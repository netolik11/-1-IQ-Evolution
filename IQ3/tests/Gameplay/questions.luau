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
	if has("Double") then return a * 2 end
	if has("Perimeter") then return a * 4 end
	if has("Mean") then return (a + b) / 2 end
	if has("Cube") then return a * a * a end
	if has("Area") then return a * b / 2 end
	if has("x +") and c and not has("(") then return (c - b) / a end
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

for board, name in { [2]="Geography", [3]="Science", [4]="English", [5]="History",
	[7]="Biology", [8]="Space", [9]="Geography", [10]="Chemistry", [11]="English",
	[12]="Physics", [13]="History" } do
	local history = {}
	for cycle = 1, 5 do
		local seen = {}
		for i = 1, 21 do
			local old = table.clone(history)
			local q, options, key, answer, topic = gen(math.random(7), history, board)
			assert(topic == name and not seen[q] and not table.find(old, q), q)
			assert(#options == 4 and options[key] == answer)
			for j, v in options do assert(table.find(options, v) == j, q) end
			seen[q] = true
		end
	end
end
local history = {}
for cycle = 1, 30 do
	local seen = {}
	for i = 1, 8 do
		local _, _, _, _, name = gen(5, history, 15)
		assert(name and not seen[name])
		seen[name] = true
	end
end
print("Subject decks and final rotations passed")

for _,university in {true,false} do
	local recent,shape = {},nil
	for i=1,1000 do
		local text,options,key=gen(1,recent,1,university)
		local nextShape=text:gsub("%d+","#")
		assert(shape~=nextShape)
		shape=nextShape
		local x,y=text:match("(%d+)%D+(%d+)")
		local a,b=tonumber(x),tonumber(y)
		assert(a>0 and b>0)
		local k=recent.lastFormat
		local expected=if k==5 then b-a elseif k%2==1 then a+b else a-b
		assert(options[key]==expected,text)
	end
end
for board=1,15 do
	local history={}
	for i=1,180 do
		local old=table.clone(history)
		local q,choices,key,answer=gen(math.random(7),history,board,true)
		assert(not table.find(old,q) and choices[key]==answer and #choices==4,q)
		for j,v in choices do assert(table.find(choices,v)==j,q) end
	end
end
print("2000 story problems and 2700 university questions passed")
