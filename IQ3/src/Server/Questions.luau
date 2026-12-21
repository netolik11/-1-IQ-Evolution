local R = math.random
-- From recognition to concepts. Each tier shares a pool of plausible distractors.
local courses = {
	Geography = {
		{ "Capital of France?", "Paris", "London", "Rome", "Berlin" },
		{ "Egypt is mostly on which continent?", "Africa", "Asia", "Europe", "Australia" },
		{ "Capital of Japan?", "Tokyo", "Seoul", "Beijing", "Osaka" },
		{ "Largest ocean?", "Pacific", "Atlantic", "Indian", "Arctic" },
		{ "Which river flows through London?", "Thames", "Seine", "Nile", "Danube" },
		{ "Which strait divides Spain and Morocco?", "Gibraltar", "Bering", "Malacca", "Hormuz" },
		{ "Which country borders both the Caspian and Persian Gulf?", "Iran", "Iraq", "Oman", "Turkey" },
	},
	Science = {
		{ "Which is a star?", "Sun", "Earth", "Moon", "Mars" },
		{ "Water becomes what when frozen?", "Ice", "Steam", "Salt", "Sand" },
		{ "What pulls objects toward Earth?", "Gravity", "Light", "Sound", "Heat" },
		{ "Which gas do plants absorb for photosynthesis?", "CO₂", "Oxygen", "Helium", "Neon" },
		{ "Which organ pumps blood?", "Heart", "Lung", "Kidney", "Liver" },
		{ "Which cell part contains most human DNA?", "Nucleus", "Ribosome", "Membrane", "Cytosol" },
		{ "Which particle carries negative charge?", "Electron", "Proton", "Neutron", "Photon" },
	},
	English = {
		{ "Opposite of hot?", "Cold", "Red", "Soft", "Tall" },
		{ "Plural of child?", "Children", "Childs", "Childes", "Childrens" },
		{ "Past tense of go?", "Went", "Gone", "Going", "Goes" },
		{ "Which word means fast?", "Rapid", "Late", "Still", "Slow" },
		{ "Which word is an adverb?", "Quickly", "Easy", "Happy", "Tree" },
		{ "Which is a conjunction?", "Although", "Silently", "Friendly", "House" },
		{ "Which word is a palindrome?", "Level", "Letter", "Lemon", "Lever" },
	},
	History = {
		{ "Who built the Giza pyramids?", "Egyptians", "Romans", "Incas", "Vikings" },
		{ "Gladiators fought in the Colosseum in…", "Rome", "Paris", "Kyoto", "Lima" },
		{ "The ancient Olympics began in…", "Greece", "India", "China", "Italy" },
		{ "First human Moon landing?", "1969", "1957", "1972", "1981" },
		{ "Which civilization built Machu Picchu?", "Inca", "Maya", "Aztec", "Roman" },
		{ "Year the Berlin Wall fell?", "1989", "1979", "1991", "1961" },
		{ "Magna Carta was first issued in…", "1215", "1066", "1453", "1492" },
	},
	Biology = {
		{ "Which animal lays eggs?", "Hen", "Cat", "Dog", "Horse" },
		{ "Which is a mammal?", "Dolphin", "Shark", "Tuna", "Trout" },
		{ "Which organs filter blood to make urine?", "Kidneys", "Lungs", "Eyes", "Ears" },
		{ "Green pigment in leaves?", "Chlorophyll", "Hemoglobin", "Melanin", "Keratin" },
		{ "Which cells transport oxygen?", "Red blood cells", "Platelets", "Neurons", "Skin cells" },
		{ "Which organelle makes most aerobic ATP?", "Mitochondrion", "Nucleus", "Ribosome", "Lysosome" },
		{ "Which DNA base pairs with cytosine?", "Guanine", "Thymine", "Adenine", "Uracil" },
	},
	Space = {
		{ "Our home planet?", "Earth", "Mars", "Venus", "Mercury" },
		{ "The red planet?", "Mars", "Venus", "Jupiter", "Mercury" },
		{ "Largest planet in our solar system?", "Jupiter", "Saturn", "Neptune", "Earth" },
		{ "Hottest planet in our solar system?", "Venus", "Mercury", "Mars", "Saturn" },
		{ "Our galaxy?", "Milky Way", "Andromeda", "Whirlpool", "Sombrero" },
		{ "A light-year measures…", "Distance", "Time", "Energy", "Speed" },
		{ "Which moon orbits Saturn?", "Titan", "Europa", "Io", "Triton" },
	},
	Chemistry = {
		{ "What is H₂O?", "Water", "Salt", "Iron", "Sugar" },
		{ "Which is a metal?", "Gold", "Oxygen", "Sulfur", "Helium" },
		{ "Symbol for oxygen?", "O", "H", "C", "N" },
		{ "Symbol for gold?", "Au", "Ag", "Fe", "Cu" },
		{ "Which element has atomic number 6?", "Carbon", "Boron", "Oxygen", "Nitrogen" },
		{ "Which has a pH below 7 at 25 °C?", "Lemon juice", "Pure water", "Soap solution", "Bleach" },
		{ "Which is a noble gas?", "Argon", "Oxygen", "Hydrogen", "Chlorine" },
	},
	Physics = {
		{ "What do ears detect?", "Sound", "Light", "Mass", "Color" },
		{ "Which unit measures time?", "Second", "Meter", "Watt", "Volt" },
		{ "Unit of force?", "Newton", "Pascal", "Watt", "Ohm" },
		{ "Speed equals distance divided by…", "Time", "Force", "Mass", "Power" },
		{ "Unit of electric current?", "Ampere", "Volt", "Watt", "Joule" },
		{ "Momentum equals mass times…", "Velocity", "Acceleration", "Force", "Time" },
		{ "Which quantity is a scalar?", "Energy", "Velocity", "Force", "Momentum" },
	},
}
local topics = {
	"Math",
	"Geography",
	"Science",
	"English",
	"History",
	"Math",
	"Biology",
	"Space",
	"Geography",
	"Chemistry",
	"English",
	"Physics",
	"History",
	"Math",
	"Final",
}
local function subjectQuestion(level, recent, board)
	local name = topics[board]
	if name == "Final" then
		name = topics[({ 2, 3, 4, 5, 7, 8, 10, 12 })[R(8)]]
	end
	local rows = courses[name]
	if not rows then
		return
	end
	local available = {}
	for j = level, #rows do
		if not table.find(recent, rows[j][1]) then
			table.insert(available, rows[j])
		end
	end
	if #available == 0 then
		return
	end
	local row = available[R(math.min(2, #available))]
	local choices = { row[2], row[3], row[4], row[5] }
	for i = 4, 2, -1 do
		local j = R(i)
		choices[i], choices[j] = choices[j], choices[i]
	end
	table.insert(recent, row[1])
	if #recent > 12 then
		table.remove(recent, 1)
	end
	return row[1], choices, table.find(choices, row[2]), row[2], name
end

local bank = {
	{ "How many sides has a hexagon?", 6 },
	{ "Right angle in degrees?", 90 },
	{ "How many planets orbit our Sun?", 8 },
	{ "How many continents in the seven-continent model?", 7 },
	{ "How many letters in the English alphabet?", 26 },
	{ "Triangle angles total (degrees, flat plane)?", 180 },
	{ "Water freezes at how many °C at 1 atm?", 0 },
	{ "How many years in a century?", 100 },
}
local function make(l)
	local a, b, c = R(2, 10), R(1, 9), R(1, 6)
	if l >= 6 then
		local m = R(2, 9)
		if l == 6 then
			return a .. "² − " .. b .. " × " .. m, a * a - b * m, a * a - b + m
		end
		return m .. "(x + " .. b .. ") − " .. c .. " = " .. m * (a + b) - c, a, a + b
	end
	if l == 3 and R(10) == 1 then
		return table.unpack(bank[R(#bank)])
	end
	if l == 1 or (l == 2 and R(2) == 1) then
		local m = if l == 1 then 10 else 100
		a, b = R(0, m), R(0, m)
		if R(2) == 1 then
			return a .. " + " .. b, a + b, math.abs(a - b)
		end
		return math.max(a, b) .. " − " .. math.min(a, b), math.abs(a - b), a + b
	elseif l <= 3 then
		if l == 3 and R(2) == 1 then
			return a .. " + " .. b .. " × " .. c, a + b * c, (a + b) * c
		end
		if R(2) == 1 then
			return a * b .. " ÷ " .. a, b, a
		end
		return a .. " × " .. b, a * b, a + b
	elseif l == 4 then
		local k = R(4)
		if k == 1 then
			return "1/" .. a .. " of " .. a * b, b, a
		end
		if k == 2 then
			return 10 * c .. "% of " .. 10 * b, c * b, b
		end
		if k == 3 then
			return "-" .. a .. " − " .. b, -a - b, b - a
		end
		return "x + " .. b .. " = " .. a + b, a, a + 2 * b
	end
	local k = R(5)
	if k == 1 then
		return "√" .. a * a, a, 2 * a
	end
	if k == 2 then
		return a .. "² + " .. b, a * a + b, 2 * a + b
	end
	if k == 3 then
		return "Next (+ constant): " .. a .. ", " .. a + b .. ", " .. a + 2 * b .. ", ?", a + 3 * b, a + 4 * b
	end
	if k == 4 then
		return "(" .. a .. " + " .. b .. ") × " .. c, (a + b) * c, a + b * c
	end
	return c .. "x − " .. b .. " = " .. c * a - b, a, a + b
end
return function(level, recent, board)
	if board then
		local s, choices, key, answer, topic = subjectQuestion(level, recent, board)
		if s then
			return s, choices, key, answer, topic
		end
	end
	local s, n, trap
	repeat
		s, n, trap = make(level)
	until not table.find(recent, s)
	table.insert(recent, s)
	if #recent > 12 then
		table.remove(recent, 1)
	end
	local options = { n }
	for _, v in ipairs({ trap or n, n + 1, n - 1, n + 2, n - 2 }) do
		if not table.find(options, v) then
			table.insert(options, v)
		end
		if #options == 4 then
			break
		end
	end
	for i = 4, 2, -1 do
		local j = R(i)
		options[i], options[j] = options[j], options[i]
	end
	return s, options, table.find(options, n), n
end
