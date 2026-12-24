local C = require("../../src/Shared/Config")
math.randomseed(806)
local firstGoal = C.iqForLevel(C.rebirthLevel(0), 0)
local function simulate(cps, seconds, accuracy, pause)
	local d = { skin = 1, pets = {}, r = 0, iq = 0 }
	local t, wins = 0, 0
	local result = {}
	for cycle = 1, 80 do
		local target = if cycle == 1 then 5 elseif not result[3] then d.iq + 10 else firstGoal
		local clicks = math.ceil((target - d.iq) / C.gain(d))
		t += clicks / cps
		d.iq += clicks * C.gain(d)
		if d.iq >= firstGoal then
			result[4] = t
			break
		end
		t += pause
		local pending = 0
		for i, b in C.boards do
			local need = C.hits(b[1], d.iq)
			if i > 1 and need * seconds > 13 then
				break
			end
			local elapsed = 0
			repeat
				elapsed += seconds * (0.8 + math.random() * 0.4)
				if math.random() < accuracy then
					need -= 1
				else
					elapsed += 0.86
				end
			until need == 0 or elapsed >= 15
			t += math.min(15, elapsed)
			if elapsed > 15 then
				break
			end
			result[1] = result[1] or t
			pending += b[2]
			t += pause * 0.22
			if wins + pending >= (if result[2] then C.eggs[1][2] else C.skins[2][2]) then
				break
			end
		end
		wins += pending
		t += pause * 0.45
		if not result[2] and wins >= C.skins[2][2] then
			wins -= C.skins[2][2]
			result[2] = t
			d.skin = 2
		elseif result[2] and wins >= C.eggs[1][2] then
			result[3] = t
			local roll = math.random(1000) / 10
			for k, v in C.odds do
				roll -= v
				if roll <= 1e-6 then
					d.pets = { { kind = k, on = true } }
					break
				end
			end
		end
	end
	return result
end
for _, v in { { "Casual", 1.3, 2.65, 0.85, 20 }, { "Average", 2.5, 2, 0.92, 16 }, { "Active", 5, 1.35, 0.97, 10 } } do
	local values = { {}, {}, {}, {} }
	for i = 1, 1000 do
		local r = simulate(table.unpack(v, 2))
		for j, x in r do
			table.insert(values[j], x)
		end
	end
	local line = v[1]
	for _, samples in values do
		table.sort(samples)
		line ..= "   " .. math.round(samples[500]) .. "s"
	end
	print(line)
end
print("Max rate", C.gain({ access = {Computer=true, EggSolar=true, EggLunar=true}, skin = #C.skins, r = 15, pets = table.create(3, { on = true, kind = #C.eggs * #C.odds }) }, 8))
