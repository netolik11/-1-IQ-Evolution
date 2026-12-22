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
		{ "Which country has the Eiffel Tower?", "France", "Spain", "Germany", "Portugal" },
		{ "Which is a continent?", "Africa", "Brazil", "Japan", "Canada" },
		{ "Which ocean lies east of the USA?", "Atlantic", "Indian", "Pacific", "Southern" },
		{ "Which country is shaped like a boot?", "Italy", "Greece", "Poland", "Sweden" },
		{ "Which river runs through Cairo?", "Nile", "Amazon", "Rhine", "Volga" },
		{ "Mount Fuji is in which country?", "Japan", "China", "India", "Nepal" },
		{ "Which line divides Earth's N and S hemispheres?", "Equator", "Prime meridian", "Arctic Circle", "Tropic of Cancer" },
		{ "Which desert spans North Africa?", "Sahara", "Gobi", "Atacama", "Kalahari" },
		{ "Which range includes Everest?", "Himalayas", "Alps", "Andes", "Rockies" },
		{ "Which sea lies between Europe and Africa?", "Mediterranean", "Baltic", "Red", "Arabian" },
		{ "Which city is on two continents?", "Istanbul", "Lisbon", "Athens", "Vienna" },
		{ "Which country surrounds Lesotho?", "South Africa", "Kenya", "Botswana", "Zimbabwe" },
		{ "Which lake is the deepest on Earth?", "Baikal", "Victoria", "Superior", "Titicaca" },
		{ "Which river reaches the Black Sea?", "Danube", "Rhine", "Seine", "Elbe" },
	},
	Science = {
		{ "Which is a star?", "Sun", "Earth", "Moon", "Mars" },
		{ "Water becomes what when frozen?", "Ice", "Steam", "Salt", "Sand" },
		{ "What pulls objects toward Earth?", "Gravity", "Light", "Sound", "Heat" },
		{ "Which gas do plants absorb for photosynthesis?", "CO₂", "Oxygen", "Helium", "Neon" },
		{ "Which organ pumps blood?", "Heart", "Lung", "Kidney", "Liver" },
		{ "Which cell part contains most human DNA?", "Nucleus", "Ribosome", "Membrane", "Cytosol" },
		{ "Which particle carries negative charge?", "Electron", "Proton", "Neutron", "Photon" },
		{ "Which object gives off its own light?", "Sun", "Moon", "Mirror", "Planet" },
		{ "Which sense uses the nose?", "Smell", "Sight", "Hearing", "Touch" },
		{ "Which is a liquid at room temperature?", "Milk", "Salt", "Wood", "Air" },
		{ "What forms when water vapor cools into drops?", "Condensation", "Melting", "Freezing", "Evaporation" },
		{ "Which tool measures temperature?", "Thermometer", "Compass", "Ruler", "Scale" },
		{ "What turns a wind turbine?", "Moving air", "Sunlight", "Rainfall", "Magnetism" },
		{ "What rock forms from cooled lava?", "Igneous", "Sedimentary", "Metamorphic", "Chalk" },
		{ "Which gas makes up most of Earth's air?", "Nitrogen", "Oxygen", "Argon", "Hydrogen" },
		{ "Which instrument detects earthquakes?", "Seismometer", "Barometer", "Altimeter", "Telescope" },
		{ "What breaks white light into a spectrum?", "Prism", "Flat mirror", "Opaque screen", "Black cloth" },
		{ "What causes most ocean tides?", "Moon's gravity", "Rain", "Wind", "Earthquakes" },
		{ "Which layer lies below Earth's crust?", "Mantle", "Inner core", "Outer core", "Stratosphere" },
		{ "Where is most atmospheric ozone?", "Stratosphere", "Troposphere", "Mesosphere", "Exosphere" },
		{ "Which scale ranks mineral hardness?", "Mohs", "Kelvin", "Beaufort", "Richter" },
	},
	English = {
		{ "Opposite of hot?", "Cold", "Red", "Soft", "Tall" },
		{ "Plural of child?", "Children", "Childs", "Childes", "Childrens" },
		{ "Past tense of go?", "Went", "Gone", "Going", "Goes" },
		{ "Which word means fast?", "Rapid", "Late", "Still", "Slow" },
		{ "Which word is an adverb?", "Quickly", "Easy", "Happy", "Tree" },
		{ "Which is a conjunction?", "Although", "Silently", "Friendly", "House" },
		{ "Which word is a palindrome?", "Level", "Letter", "Lemon", "Lever" },
		{ "Which word rhymes with cat?", "Hat", "Cut", "Car", "Cap" },
		{ "Complete: I ___ happy.", "am", "is", "are", "be" },
		{ "Which word names a color?", "Blue", "Walk", "Sleep", "Jump" },
		{ "Complete: ___ apple.", "An", "A", "These", "Those" },
		{ "Which word means tiny?", "Small", "Loud", "Wide", "Heavy" },
		{ "Which is spelled correctly?", "Friend", "Freind", "Frend", "Freiend" },
		{ "Which word sounds like sea?", "See", "Say", "So", "Sew" },
		{ "Complete: She has ___ lunch.", "eaten", "ate", "eat", "eating" },
		{ "Which is a comparative adjective?", "Taller", "Tallest", "Tall", "Tallness" },
		{ "Which word shows possession?", "Their", "There", "They're", "Then" },
		{ "Which prefix means three?", "tri-", "bi-", "mono-", "quad-" },
		{ "Which word is a contraction?", "Can't", "Cannot", "Never", "Always" },
		{ "Which sentence uses a simile?", "Cold as ice.", "Ice melts.", "It is cold.", "Snow fell." },
		{ "Which is an abstract noun?", "Courage", "Pencil", "Mountain", "Bottle" },
	},
	History = {
		{ "Who built the Giza pyramids?", "Egyptians", "Romans", "Incas", "Vikings" },
		{ "Gladiators fought in the Colosseum in…", "Rome", "Paris", "Kyoto", "Lima" },
		{ "The ancient Olympics began in…", "Greece", "India", "China", "Italy" },
		{ "First human Moon landing?", "1969", "1957", "1972", "1981" },
		{ "Which civilization built Machu Picchu?", "Inca", "Maya", "Aztec", "Roman" },
		{ "Year the Berlin Wall fell?", "1989", "1979", "1991", "1961" },
		{ "Magna Carta was first issued in…", "1215", "1066", "1453", "1492" },
		{ "Which people sailed in longships?", "Vikings", "Incas", "Aztecs", "Spartans" },
		{ "Which country built the Great Wall?", "China", "Spain", "Mexico", "India" },
		{ "Who lived in medieval castles?", "Nobles", "Astronauts", "Pilots", "Pharaohs" },
		{ "Which came first?", "Stone Age", "Bronze Age", "Iron Age", "Space Age" },
		{ "Which country was home to samurai?", "Japan", "Egypt", "Peru", "France" },
		{ "Which city was buried by Vesuvius in 79 CE?", "Pompeii", "Sparta", "Carthage", "Venice" },
		{ "Where did the Renaissance begin?", "Italy", "Norway", "England", "Portugal" },
		{ "Who painted the Mona Lisa?", "Leonardo", "Van Gogh", "Monet", "Picasso" },
		{ "Which ship sank in 1912?", "Titanic", "Mayflower", "Santa Maria", "Endeavour" },
		{ "Which empire used Latin in ancient Rome?", "Roman", "Ottoman", "Mongol", "Persian" },
		{ "Which year did World War I begin?", "1914", "1918", "1939", "1945" },
		{ "Who first orbited Earth?", "Yuri Gagarin", "Neil Armstrong", "John Glenn", "Buzz Aldrin" },
		{ "Where was cuneiform first developed?", "Mesopotamia", "Scandinavia", "Andes", "Britain" },
		{ "Which city fell to the Ottomans in 1453?", "Constantinople", "Vienna", "Rome", "Madrid" },
	},
	Biology = {
		{ "Which animal lays eggs?", "Hen", "Cat", "Dog", "Horse" },
		{ "Which is a mammal?", "Dolphin", "Shark", "Tuna", "Trout" },
		{ "Which organs filter blood to make urine?", "Kidneys", "Lungs", "Eyes", "Ears" },
		{ "Green pigment in leaves?", "Chlorophyll", "Hemoglobin", "Melanin", "Keratin" },
		{ "Which cells transport oxygen?", "Red blood cells", "Platelets", "Neurons", "Skin cells" },
		{ "Which organelle makes most aerobic ATP?", "Mitochondrion", "Nucleus", "Ribosome", "Lysosome" },
		{ "Which DNA base pairs with cytosine?", "Guanine", "Thymine", "Adenine", "Uracil" },
		{ "What do fish use to breathe underwater?", "Gills", "Fins", "Scales", "Tails" },
		{ "Which animal grows from a tadpole?", "Frog", "Turtle", "Snake", "Duck" },
		{ "Which plant part takes water from soil?", "Roots", "Flowers", "Fruit", "Seeds" },
		{ "Which is an insect?", "Bee", "Spider", "Worm", "Snail" },
		{ "What protects the human brain?", "Skull", "Ribs", "Pelvis", "Spine" },
		{ "What do herbivores eat?", "Plants", "Only meat", "Only fish", "Rocks" },
		{ "Which animal is a reptile?", "Lizard", "Salamander", "Bat", "Penguin" },
		{ "Which tissue connects muscle to bone?", "Tendon", "Ligament", "Enamel", "Skin" },
		{ "Which organ produces insulin?", "Pancreas", "Lung", "Heart", "Bladder" },
		{ "Which blood components help clotting?", "Platelets", "Neurons", "Muscle cells", "Fat cells" },
		{ "What carries water up a plant stem?", "Xylem", "Phloem", "Pollen", "Stomata" },
		{ "Which structures build proteins?", "Ribosomes", "Vacuoles", "Lysosomes", "Centrioles" },
		{ "Which process makes gametes in humans?", "Meiosis", "Mitosis", "Osmosis", "Diffusion" },
		{ "Which enzyme breaks down starch?", "Amylase", "Lipase", "Pepsin", "Lactase" },
	},
	Space = {
		{ "Our home planet?", "Earth", "Mars", "Venus", "Mercury" },
		{ "The red planet?", "Mars", "Venus", "Jupiter", "Mercury" },
		{ "Largest planet in our solar system?", "Jupiter", "Saturn", "Neptune", "Earth" },
		{ "Hottest planet in our solar system?", "Venus", "Mercury", "Mars", "Saturn" },
		{ "Our galaxy?", "Milky Way", "Andromeda", "Whirlpool", "Sombrero" },
		{ "A light-year measures…", "Distance", "Time", "Energy", "Speed" },
		{ "Which moon orbits Saturn?", "Titan", "Europa", "Io", "Triton" },
		{ "What orbits Earth every month?", "Moon", "Sun", "Mars", "Venus" },
		{ "Which planet has the most visible rings?", "Saturn", "Earth", "Mars", "Mercury" },
		{ "Which planet is nearest the Sun?", "Mercury", "Venus", "Mars", "Earth" },
		{ "What causes day and night on Earth?", "Rotation", "Moon phases", "Tides", "Solar flares" },
		{ "Which tool helps us see distant stars?", "Telescope", "Microscope", "Compass", "Barometer" },
		{ "Who travels in a spacecraft?", "Astronaut", "Diver", "Geologist", "Sailor" },
		{ "Which body can grow a tail near the Sun?", "Comet", "Planet", "Moon", "Star" },
		{ "Which is a dwarf planet?", "Pluto", "Mars", "Venus", "Neptune" },
		{ "What blocks sunlight in a solar eclipse on Earth?", "Moon", "Mars", "Earth", "Jupiter" },
		{ "What lies between Mars and Jupiter?", "Asteroid belt", "Kuiper belt", "Oort cloud", "Saturn's rings" },
		{ "Which planet rotates on its side?", "Uranus", "Earth", "Jupiter", "Mars" },
		{ "Which star is closest to the Sun?", "Proxima Centauri", "Sirius", "Polaris", "Vega" },
		{ "Which process powers the Sun?", "Nuclear fusion", "Nuclear fission", "Combustion", "Friction" },
		{ "Which is Jupiter's largest moon?", "Ganymede", "Io", "Europa", "Callisto" },
	},
	Chemistry = {
		{ "What is H₂O?", "Water", "Salt", "Iron", "Sugar" },
		{ "Which is a metal?", "Gold", "Oxygen", "Sulfur", "Helium" },
		{ "Symbol for oxygen?", "O", "H", "C", "N" },
		{ "Symbol for gold?", "Au", "Ag", "Fe", "Cu" },
		{ "Which element has atomic number 6?", "Carbon", "Boron", "Oxygen", "Nitrogen" },
		{ "Which has a pH below 7 at 25 °C?", "Lemon juice", "Pure water", "Soap solution", "Bleach" },
		{ "Which is a noble gas?", "Argon", "Oxygen", "Hydrogen", "Chlorine" },
		{ "Which gas do we need to breathe?", "Oxygen", "Helium", "Neon", "Argon" },
		{ "Which substance sweetens tea?", "Sugar", "Salt", "Sand", "Chalk" },
		{ "Which metal rusts in moist air?", "Iron", "Gold", "Platinum", "Silver" },
		{ "What dissolves easily in water?", "Table salt", "Sand", "Glass", "Wax" },
		{ "What is the symbol for hydrogen?", "H", "He", "Hy", "Hg" },
		{ "Which is a chemical change?", "Burning wood", "Melting ice", "Cutting paper", "Breaking glass" },
		{ "What is NaCl commonly called?", "Table salt", "Sugar", "Baking soda", "Vinegar" },
		{ "How many atoms are in one CO₂ molecule?", "3", "1", "2", "4" },
		{ "Atomic number counts which particles?", "Proton", "Neutron", "Electron", "Photon" },
		{ "Which element has the symbol K?", "Potassium", "Krypton", "Calcium", "Carbon" },
		{ "What is the charge of a neutron?", "Zero", "Positive", "Negative", "Variable" },
		{ "Which bond shares electron pairs?", "Covalent", "Ionic", "Hydrogen", "Metallic" },
		{ "Isotopes of an element differ in number of:", "Neutrons", "Protons", "Quarks per proton", "Nuclei per atom" },
		{ "Which element is a halogen?", "Chlorine", "Neon", "Sodium", "Magnesium" },
	},
	Physics = {
		{ "What do ears detect?", "Sound", "Light", "Mass", "Color" },
		{ "Which unit measures time?", "Second", "Meter", "Watt", "Volt" },
		{ "Unit of force?", "Newton", "Pascal", "Watt", "Ohm" },
		{ "Speed equals distance divided by…", "Time", "Force", "Mass", "Power" },
		{ "Unit of electric current?", "Ampere", "Volt", "Watt", "Joule" },
		{ "Momentum equals mass times…", "Velocity", "Acceleration", "Force", "Time" },
		{ "Which quantity is a scalar?", "Energy", "Velocity", "Force", "Momentum" },
		{ "Which object attracts iron?", "Magnet", "Rubber band", "Glass cup", "Wooden spoon" },
		{ "What lets us see objects?", "Light", "Sound", "Gravity", "Heat" },
		{ "Which surface usually has least friction?", "Smooth ice", "Rough stone", "Sandpaper", "Dry grass" },
		{ "What is a reflected sound called?", "Echo", "Shadow", "Flash", "Spark" },
		{ "Which device reflects light to show your face?", "Mirror", "Battery", "Motor", "Spring" },
		{ "Which material conducts electricity well?", "Copper", "Rubber", "Glass", "Dry wood" },
		{ "What is the SI unit of energy?", "Joule", "Watt", "Volt", "Newton" },
		{ "Which wave cannot travel through a vacuum?", "Sound", "Light", "Radio", "X-rays" },
		{ "What energy does a moving ball have due to motion?", "Kinetic", "Chemical", "Nuclear", "Elastic" },
		{ "What does a voltmeter measure?", "Voltage", "Current", "Resistance", "Power" },
		{ "What is the unit of frequency?", "Hertz", "Tesla", "Kelvin", "Pascal" },
		{ "Density is mass divided by what?", "Volume", "Area", "Speed", "Time" },
		{ "Which law relates voltage, current and resistance?", "Ohm's law", "Hooke's law", "Boyle's law", "Snell's law" },
		{ "Which quantity is measured in teslas?", "Magnetic flux density", "Electric charge", "Pressure", "Power" },
	},
}
-- Original seven questions followed by two additional sets per tier.
for _, rows in courses do
	for i, row in rows do
		row[6] = if i <= 7 then i else math.ceil((i - 7) / 2)
	end
end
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
-- Each player's history carries independent decks. Prefer nearby difficulty
-- tiers, then exhaust the remaining cards before starting a new cycle.
local subjects = { "Geography", "Science", "English", "History", "Biology", "Space", "Chemistry", "Physics" }
local function subjectQuestion(level, recent, board)
	local name = topics[board]
	if name == "Final" then
		if not recent.final or #recent.final == 0 then
			recent.final = table.clone(subjects)
		end
		local i = R(#recent.final)
		if recent.final[i] == recent.lastTopic and #recent.final > 1 then
			i = i % #recent.final + 1
		end
		name = table.remove(recent.final, i)
	end
	local rows = courses[name]
	if not rows then
		return
	end
	recent.lastTopic = name
	local deck = recent[name]
	if not deck or #deck == 0 then
		deck = table.clone(rows)
		recent[name] = deck
	end
	local candidates = {}
	local best = math.huge
	for i, card in deck do
		if not table.find(recent, card[1]) then
			local distance = math.max(0, math.abs(card[6] - level) - 2)
			if distance < best then
				table.clear(candidates)
				best = distance
			end
			if distance == best then
				table.insert(candidates, i)
			end
		end
	end
	local row = table.remove(deck, candidates[R(#candidates)])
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
	if R(3) == 1 then
		if l <= 2 then
			return "Double " .. a, 2 * a, a + 1
		elseif l == 3 then
			return "Perimeter of square, side " .. a, 4 * a, a * a
		elseif l == 4 then
			return "Mean of " .. a .. " and " .. a + 2 * b, a + b, a + 2 * b
		elseif l == 5 then
			return "Cube of " .. c, c ^ 3, c ^ 2
		elseif l == 6 then
			return "Area of triangle: base " .. 2 * a .. ", height " .. b, a * b, 2 * a * b
		end
		return a .. "x + " .. b .. " = " .. a * c + b, c, a
	end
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
