local C = {
	studioMemory = true,
	clickRate = 8,
	autoStudyRate = 3,
	duration = 15,
	keepPending = true,
	slots = 3,
	capacity = 240,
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
		{ 75, 2, 1 },
		{ 300, 5, 1 },
		{ 1200, 11, 2 },
		{ 4500, 22, 2 },
		{ 15000, 45, 2 },
		{ 55000, 90, 3 },
		{ 160000, 175, 3 },
		{ 500000, 330, 3 },
		{ 1500000, 620, 4 },
		{ 4500000, 1150, 4 },
		{ 13000000, 2100, 4 },
		{ 40000000, 3800, 4 },
		{ 115000000, 6800, 5 },
		{ 320000000, 12000, 5 },
	},
	skins = {
		{ "Your Avatar", 0, 1 },
		{ "Isaac Newton", 1, 1.5 },
		{ "Galileo Galilei", 3, 2 },
		{ "Charles Darwin", 10, 3 },
		{ "Louis Pasteur", 30, 4.5 },
		{ "Nikola Tesla", 75, 7 },
		{ "Alan Turing", 225, 10 },
		{ "Gregor Mendel", 500, 15 },
		{ "Dmitri Mendeleev", 900, 25 },
		{ "Michael Faraday", 1700, 40 },
		{ "Archimedes", 3000, 44 },
		{ "Johannes Kepler", 5000, 48 },
		{ "Leonardo da Vinci", 9100, 52 },
		{ "Stephen Hawking", 17500, 56 },
		{ "Albert Einstein", 50000, 60 },
	},
	eggs = { { "School", 10 }, { "Smart", 250 } },
	odds = { 60, 25, 10, 3.5, 1.2, 0.3 },
	rarity = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" },
	pets = {
		"Pencil Pet",
		"Eraser Pet",
		"Notebook Pet",
		"Calculator Pet",
		"Golden Book",
		"Diamond Brain",
		"Smart Owl",
		"Mini Teacher",
		"Science Frog",
		"Robot Assistant",
		"Quantum Robot",
		"Galaxy Brain Pet",
	},
	bonus = { 200, 300, 400, 600, 800, 1200, 500, 700, 1000, 1400, 2000, 3000 },
	maxRebirths = 15,
	maxIQ = 8e10,
	zones = {
		-- Title, rebirths, IQ multiplier, X, Z, optional permanent pass.
		{ "Kids Magazine", 0, 1, -19, 20 },
		{ "Math Book", 1, 3, -19, -12 },
		{ "World Atlas", 3, 7, -43, 20 },
		{ "Science Archive", 0, 50, -43, -12, "Archive" },
		{ "Encyclopedia", 5, 14, -67, 20 },
		{ "Digital Library", 0, 100, -67, -12, "Library" },
		{ "Research Journal", 7, 25, -91, 20 },
		{ "Quantum Computer", 0, 250, -91, -12, "Computer" },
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
-- Game Pass IDs from this experience. Zero disables live checkout.
C.passes = {
	VIP = 0, EggSolar = 0, EggLunar = 0, EggAurora = 0, EggEclipse = 0,
	-- Configure prices in Creator Dashboard (Archive 99, Library 199, Computer 700, EggSolar 99, EggLunar 49 Robux).
	Archive = 0, Library = 0, Computer = 0,
}
C.passPrices = {
	EggSolar = 99, EggLunar = 49, EggAurora = 99, EggEclipse = 49,
	Archive = 99, Library = 199, Computer = 700,
}
C.passEggs = {
	{ key = "EggSolar", name = "Solar", kind = 13, color = "FF9238", x = -43, price = 99 },
	{ key = "EggLunar", name = "Lunar", kind = 14, color = "A496FF", x = 43, price = 49 },
}
C.pets[13], C.bonus[13] = "Solar Owl", 5000
C.pets[14], C.bonus[14] = "Lunar Cat", 2500
-- Retain the retired third egg's exclusive species outside the hatch and pass ranges.
C.pets[15], C.bonus[15] = "Genius Cat", 400
C.pets[16], C.bonus[16] = "Professor Dog", 600
C.pets[17], C.bonus[17] = "Atom Pet", 900
C.universityX = 4000
C.school = {}
for _, key in {"skins","zones","pets","bonus","eggs","passEggs","subjects"} do C.school[key] = C[key] end
local faculty = {
	"Freshman", "Campus Guide", "Lab Assistant", "Field Researcher", "Archivist",
	"Statistician", "Marine Biologist", "Geologist", "Data Scientist", "Astronomer",
	"Visiting Fellow", "Senior Lecturer", "Professor", "Dean", "Chancellor",
}
local tools = {"Course Reader","Calculus Notes","Geology Atlas","Rare Manuscripts",
	"Medical Handbook","Thesis Database","Peer Review","Research Cluster"}
local uni = {
	skins = {}, zones = {}, bonus = {}, passEggs = {},
	eggs = {{"Seminar",20},{"Faculty",500}},
	pets = {"Quill Scout","Chalk Puff","Thesis Tome","Graph Bot","Laurel Codex","Sapphire Mind",
		"Library Owl","Tiny Dean","Pond Scholar","Lab Droid","Photon Bot","Cosmic Mind","Aurora Owl","Eclipse Lynx",
		"Campus Lynx","Alumni Hound","Ion Sprite"},
}
for i,row in C.skins do uni.skins[i] = {faculty[i],row[2]*2, row[3]*2} end
for i,row in C.zones do
	uni.zones[i] = {tools[i],row[2],row[3]*2,row[4],row[5],row[6]}
end
for i,v in C.bonus do uni.bonus[i] = v*2 end
for i,v in C.passEggs do
	v.university = false
	v.anchor = v.key
	uni.passEggs[i] = table.clone(v)
	uni.passEggs[i].university = true
	uni.passEggs[i].key = if i==1 then "EggAurora" else "EggEclipse"
	uni.passEggs[i].name = if i==1 then "Aurora" else "Eclipse"
end
uni.subjects = table.clone(C.subjects)
uni.subjects[1],uni.subjects[6],uni.subjects[15] = "Orientation","Quantitative Lab","Degree Exam"
C.university = uni
C.allPassEggs = {}
C.passEggByKey = {}
for _, list in { C.school.passEggs, uni.passEggs } do
	for _, variant in list do
		table.insert(C.allPassEggs, variant)
		C.passEggByKey[variant.key] = variant
	end
end
function C.catalog(d)
	return if d.university then uni else C.school
end
-- kind is local to an egg catalog. Only the pet's origin chooses its stats.
function C.petBonus(pet)
	return C.catalog(pet).bonus[pet.kind] or 0
end
function C.petName(pet)
	return C.catalog(pet).pets[pet.kind]
end
function C.petCode(pet)
	return (if pet.university then "U" else "S") .. pet.kind
end
C.hatchCooldown = 2
function C.petRarity(kind)
	if kind >= 15 then return kind - 14 end
	if kind > #C.odds * 2 then
		return #C.rarity
	end
	return (kind - 1) % #C.odds + 1
end
function C.petEggIndex(kind)
	if kind >= 1 and kind <= #C.odds then return 1 end
	if kind > #C.odds and kind <= #C.odds * 2 then return 2 end
	return nil
end
function C.validPetCode(code)
	if type(code) ~= "string" then return false end
	local prefix, numStr = string.match(code, "^([SU])(%d+)$")
	local n = tonumber(numStr)
	return prefix ~= nil and n ~= nil and n >= 1 and n <= #C.school.pets and math.floor(n) == n
end
-- Retired pets only appear for players who discovered them. They never
-- block completion for players who joined after the egg rebalance.
function C.indexCounts(d)
	local disc = d.discovered or {}
	local function count(catalog,prefix)
		local found, total = 0, 0
		for k = 1, #catalog.pets do
			local pass = catalog.passEggs[k - 12]
			local owned = disc[prefix .. k] or (pass and C.has(d,pass.key))
			if owned then found += 1 end
			if k <= 14 or owned then total += 1 end
		end
		return found,total
	end
	local s,sm = count(C.school,"S")
	local u,um = count(C.university,"U")
	return s,u,s+u,sm+um,sm,um
end
function C.passPet(_, egg)
	local key = if type(egg) == "string" then egg else egg and egg.key
	return C.passEggByKey[key] or error("Unknown companion pass")
end
function C.offset(d)
	return if d.university then C.universityX else 0
end
-- Client only. Server calculations always resolve the player's own catalog.
function C.displayCampus(d)
	for key,rows in C.catalog(d) do C[key] = rows end
end
function C.nextSkin(d)
	for i = 2, #C.skins do
		if not d.owned[i] then return i end
	end
	return #C.skins + 1
end
function C.has(d, key)
	return d.access ~= nil and d.access[key] == true
end
function C.canEnterUniversity(d)
	return d.university == true or (d.best or 0) >= #C.boards
end
function C.portalProgress(d)
	local done = if d.university then #C.boards else math.clamp(d.best or 0, 0, #C.boards)
	return done, #C.boards
end
function C.board(d)
	local base = C.boards[math.clamp(d.index, 1, #C.boards)]
	return { base[1] * d.scale, base[2] * math.min(8, math.ceil(math.sqrt(d.scale))), base[3] }
end
function C.boardZ(i)
	return -56 - 32 * (i - 1)
end
C.schoolZ = C.boardZ(#C.boards) - 42
-- One eighth of the last exam HP is the first IQ breakpoint in C.level.
function C.canGraduate(d)
	return not d.university and d.index == #C.boards + 1 and d.best >= #C.boards
		and d.pending > 0 and d.iq >= C.board(d)[1] / 8
end
function C.flightHeight(t, landingY)
	return 4.2 + (landingY - 4.2) * t + 360 * t * (1 - t)
end
function C.pad(i)
	return if i == #C.boards then 0 else 17, C.boardZ(i) - (if i == #C.boards then 31 else 12)
end
function C.vipPad(i)
	local _, z = C.pad(i)
	return -17, z
end
function C.onPad(d, x, y, z, grounded, vip)
	if d.pending <= 0 or d.index <= 1 or not grounded then
		return false
	end
	local px, pz = (if vip then C.vipPad else C.pad)(d.index - 1)
	return math.abs(x - px) <= 5.5 and math.abs(z - pz) <= 4.5 and y >= 1 and y <= 7
end
function C.allowed(index, x, y, z)
	if math.abs(x-2000)<=31 and z>=-59 and z<=45 and y>=-3 and y<=40 then return true end
	if z > -44 then
		return math.abs(x) <= 98.5 and z <= 54.5 and y >= -3 and y <= 60
	end
	if math.abs(x) > 26 or y > 26 or y < -3 or z < C.schoolZ - 1 then
		return false
	end
	return index > #C.boards or z >= C.boardZ(index) - 0.25
end
function C.near(index, x, y, z)
	local delta = z - C.boardZ(index)
	return index <= #C.boards and math.abs(x) < 22 and y > 0 and y < 12 and delta >= 0 and delta <= 12
end
-- Enter once at the board face. Back up before triggering again.
function C.boardApproach(index, x, y, z, last)
	local delta = z - C.boardZ(index)
	if not C.near(index, x, y, z) or delta > 7 or math.abs(x) > 12 then
		return nil, false
	end
	if delta <= 4.5 and math.abs(x) <= 10 and last ~= index then
		return index, true
	end
	return last, false
end
C.standRange = 6
function C.atStand(distance)
	return distance <= C.standRange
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
		if (x - v[4]) ^ 2 + (z - v[5]) ^ 2 <= 36 then
			return i
		end
	end
	return nil
end
function C.canTrain(d, i)
	local v = C.zones[i]
	if not v then return false end
	if v[6] then return C.has(d, v[6]) end
	return d.r >= v[2]
end
function C.multiplier(d, i)
	return if i and C.canTrain(d, i) then C.catalog(d).zones[i][3] else 1
end
function C.recommendedIQ(d)
	if d.index <= 1 then return 5 end
	return C.board(d)[1] / 8
end
function C.bestZone(d, localX, localZ)
	local catalog = C.catalog(d)
	local bestIdx, bestMult, bestDist2 = 1, -1, math.huge
	for i = 1, #C.zones do
		if C.canTrain(d, i) then
			local mult = catalog.zones[i][3]
			local dist2 = if localX ~= nil and localZ ~= nil
				then (localX - C.zones[i][4]) ^ 2 + (localZ - C.zones[i][5]) ^ 2
				else i
			if mult > bestMult or (mult == bestMult and dist2 < bestDist2) then
				bestIdx, bestMult, bestDist2 = i, mult, dist2
			end
		end
	end
	return bestIdx
end
-- IQ is the single source of truth, including any overflow from a large study reward.
-- Eased progression, especially across the first 5 rebirths (r = 0..4).
local LEVEL_DISCOUNT = 0.25
local baseSteps = {
	5, 100, 100, 200, 300, 400, 500, 600, 750, 1000,
	1500, 2000, 3000, 4000, 5000, 7500, 10000, 15000, 20000,
}
local earlyScales = { [0] = 0.8, [1] = 0.5, [2] = 0.8, [3] = 1.05, [4] = 1.35, [5] = 1.7 }

function C.levelCostScale(r)
	if earlyScales[r] then
		return earlyScales[r]
	end
	return math.round((1.7 + 0.38 * (r - 5)) * 100) / 100
end

local totalsByRebirth = {}
local function getTotals(r)
	local idx = math.clamp(r or 0, 0, C.maxRebirths)
	if totalsByRebirth[idx] then
		return totalsByRebirth[idx]
	end
	local t = { [0] = 0 }
	local scale = C.levelCostScale(idx)
	while t[#t] < C.maxIQ do
		local i = #t + 1
		local raw = (baseSteps[i] or math.round(20000 * 1.12 ^ (i - 19))) * scale
		local step = raw * LEVEL_DISCOUNT
		t[i] = math.round((t[i - 1] + step) * 1e5) / 1e5
	end
	totalsByRebirth[idx] = t
	return t
end

function C.rebirthLevel(r)
	if r >= C.maxRebirths then return nil end
	return if r <= 5 then 4 + 5 * r else 29 + 10 * (r - 5)
end

function C.iqForLevel(level, r)
	local t = getTotals(r)
	return t[math.min(level, #t)]
end

function C.iqLevel(d)
	local t = getTotals(d.r)
	local lo, hi = 0, #t
	while lo < hi do
		local mid = math.ceil((lo + hi) / 2)
		if t[mid] <= d.iq then lo = mid else hi = mid - 1 end
	end
	if d.iq >= C.maxIQ then return lo, 0, 0 end
	local start = t[lo]
	return lo, math.round((d.iq - start) * 1e5) / 1e5, math.round((math.min(C.maxIQ, t[lo + 1]) - start) * 1e5) / 1e5
end

function C.rebirthProgress(d)
	local target = C.rebirthLevel(d.r)
	local level, earned, cost = C.iqLevel(d)
	if not target then return level, nil, 1, false end
	if level >= target then return level, target, 1, true end
	local progress = (level + (if cost > 0 then earned / cost else 0)) / target
	return level, target, progress, false
end

function C.canRebirth(d)
	local target = C.rebirthLevel(d.r)
	return target ~= nil and C.iqLevel(d) >= target
end
function C.gain(d, i)
	local catalog = C.catalog(d)
	local bonus = 100
	for _, egg in C.allPassEggs do
		if C.has(d, egg.key) then bonus += C.petBonus(egg) end
	end
	for _, p in d.pets do
		if p.on then
			bonus += C.petBonus(p)
		end
	end
	local skin = catalog.skins[d.skin] or catalog.skins[1]
	return 0.5 * skin[3] * bonus / 100 * (1 + d.r) * C.multiplier(d, i)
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
