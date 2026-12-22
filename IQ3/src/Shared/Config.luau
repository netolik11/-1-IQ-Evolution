local C = {
	studioMemory = true,
	clickRate = 8,
	duration = 15,
	keepPending = true,
	slots = 3,
	capacity = 120,
	levels = { "Beginner", "Elementary", "Intermediate", "Advanced", "Expert" },
	subjects = {
		"Warm-up",
		"Geography",
		"Science",
		"English",
		"World History",
		"Number Lab",
		"Biology",
		"Space",
		"Geography",
		"Chemistry",
		"English",
		"Physics",
		"History",
		"Algebra",
		"Final Exam",
	},
	boards = {
		{ 20, 1, 1 },
		{ 40, 2, 1 },
		{ 75, 3, 1 },
		{ 125, 5, 2 },
		{ 200, 8, 2 },
		{ 350, 12, 2 },
		{ 600, 18, 3 },
		{ 1000, 25, 3 },
		{ 1750, 40, 3 },
		{ 3000, 60, 4 },
		{ 5000, 90, 4 },
		{ 8500, 135, 4 },
		{ 14000, 200, 4 },
		{ 23000, 300, 5 },
		{ 40000, 500, 5 },
	},
	skins = {
		{ "Default Student", 0, 1 },
		{ "School Nerd", 5, 1.5 },
		{ "Smart Student", 15, 2 },
		{ "Top Student", 40, 3 },
		{ "Bookworm", 100, 4.5 },
		{ "Math Genius", 250, 7 },
		{ "Young Scientist", 600, 10 },
		{ "Professor", 1500, 15 },
		{ "Super Genius", 4000, 25 },
		{ "Galaxy Brain", 10000, 40 },
		{ "Aurora Scholar", 14000, 44 },
		{ "Solar Knight", 19000, 48 },
		{ "Prism Sage", 25000, 52 },
		{ "Nova Pilot", 32000, 56 },
		{ "Cosmic Crown", 40000, 60 },
	},
	eggs = { { "School", 16 }, { "Smart", 100 }, { "Genius", 1000 } },
	odds = { 40, 30, 20, 8, 2 },
	rarity = { "Common", "Uncommon", "Rare", "Epic", "Legendary" },
	pets = {
		"Pencil Pet",
		"Eraser Pet",
		"Notebook Pet",
		"Calculator Pet",
		"Golden Book",
		"Smart Owl",
		"Mini Teacher",
		"Science Frog",
		"Robot Assistant",
		"Diamond Brain",
		"Genius Cat",
		"Professor Dog",
		"Atom Pet",
		"Quantum Robot",
		"Galaxy Brain Pet",
	},
	bonus = { 25, 40, 65, 100, 200, 100, 150, 225, 350, 600, 400, 600, 900, 1400, 2500 },
	needs = { 1000, 5000, 25000, 100000, 500000, 2000000, 1e7, 5e7, 25e7, 1e9, 2e9, 4e9, 8e9, 16e9, 32e9 },
	zones = {
		{ "Basic Book", 0, 2, -24, 20 },
		{ "Large Textbook", 1, 3, -24, -12 },
		{ "Golden Calculator", 2, 4, -43, 20 },
		{ "School Computer", 3, 8, -43, -12 },
		{ "Science Lab", 5, 15, -62, 20 },
		{ "Supercomputer", 7, 30, -62, -12 },
		{ "Quantum Brain", 10, 60, -81, 20 },
		{ "Cosmic Knowledge", 15, 120, -81, -12 },
	},
	days = { 1, 2, 3, 5, 8, 10, 20 },
	quests = {
		{ "Study IQ", 500, 10 },
		{ "Solve questions", 25, 5 },
		{ "Break boards", 5, 3 },
		{ "Hatch pets", 2, 5 },
		{ "Earn Wins", 50, 10 },
	},
	badges = {
		"First correct answer",
		"Board breaker",
		"Pet parent",
		"Born again",
		"100 correct",
		"1,000 correct",
		"Million IQ",
	},
	titles = {
		"Confused Student",
		"Beginner",
		"Bookworm",
		"Smart Student",
		"Math Genius",
		"Professor",
		"Mastermind",
		"Galaxy Brain",
	},
}
function C.board(d)
	local base = C.boards[math.clamp(d.index, 1, #C.boards)]
	return { base[1] * d.scale, base[2] * math.min(8, math.ceil(math.sqrt(d.scale))), base[3] }
end
function C.boardZ(i)
	return -56 - 32 * (i - 1)
end
C.schoolZ = C.boardZ(#C.boards) - 42
function C.flightHeight(t, landingY)
	return 4.2 + (landingY - 4.2) * t + 360 * t * (1 - t)
end
function C.pad(i)
	return if i == #C.boards then 0 else 17, C.boardZ(i) - (if i == #C.boards then 31 else 12)
end
function C.onPad(d, x, y, z, grounded)
	if d.pending <= 0 or d.index <= 1 or not grounded then
		return false
	end
	local px, pz = C.pad(d.index - 1)
	return math.abs(x - px) <= 5.5 and math.abs(z - pz) <= 4.5 and y >= 1 and y <= 7
end
function C.allowed(index, x, y, z)
	if z > -46 then
		return true
	end
	if math.abs(x) > 26 or y > 22 or y < -3 or z < C.schoolZ - 1 then
		return false
	end
	return index > #C.boards or z >= C.boardZ(index) - 0.25
end
function C.near(index, x, y, z)
	local delta = z - C.boardZ(index)
	return index <= #C.boards and math.abs(x) < 22 and y > 0 and y < 12 and delta >= 0 and delta <= 12
end
function C.level(d)
	local row = C.board(d)
	local deficit = if d.iq < row[1] / 8 then 2 elseif d.iq < row[1] / 4 then 1 else 0
	return math.min(7, row[3] + deficit), deficit
end
function C.zone(x, y, z)
	if y < 0 or y > 9 then
		return
	end
	for i, v in C.zones do
		if (x - v[4]) ^ 2 + (z - v[5]) ^ 2 <= 49 then
			return i
		end
	end
	return nil
end
function C.multiplier(d, i)
	local target = i and C.zones[i]
	return if target and d.r >= target[2] then target[3] else 1
end
function C.gain(d, i)
	local bonus = 100
	for _, p in d.pets do
		if p.on then
			bonus += C.bonus[p.kind] or 0
		end
	end
	local skin = C.skins[d.skin] or C.skins[1]
	return 0.25 * skin[3] * bonus / 100 * (1 + d.r) * C.multiplier(d, i)
end
function C.f(n: number): string
	for i = 4, 1, -1 do
		if n >= 1000 ^ i then
			return string.format("%.2f", n / 1000 ^ i):gsub("%.?0+$", "") .. ({ "K", "M", "B", "T" })[i]
		end
	end
	return (string.format("%.5f", n):gsub("%.?0+$", ""))
end
function C.hits(h, q)
	return if q > 0 then math.ceil(h / q) else "Study first"
end
return C
