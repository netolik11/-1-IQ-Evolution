return function(C)
	local P = {}
	function P.new()
		return {
			version = 2,
			iq = 0,
			peak = 0,
			wins = 0,
			lifetime = 0,
			r = 0,
			skin = 1,
			owned = { true },
			pets = {},
			petCatalog = 2,
			discovered = {},
			autoDelete = {},
			serial = 0,
			best = 0,
			correct = 0,
			step = 1,
			intro = false,
			settings = { Music = 2, Sound = 3, Reduced = false, Shake = true, Hide = false },
			badges = {},
			day = -1,
			streak = 0,
			date = -1,
			progress = { 0, 0, 0, 0, 0 },
			claimed = {},
			pending = 0,
			index = 1,
			scale = 1,
		}
	end
	local function integer(n, max)
		assert(type(n) == "number" and n >= 0 and n <= max and n % 1 == 0, "Invalid number")
	end
	local function flags(t, max)
		for k, v in t do
			integer(tonumber(k), max)
			assert(v == true)
		end
	end
	-- Old three-egg IDs map to the same species, not the same slot in today's eggs.
	-- 13/14 in the new catalog are pass-only and never stored in the regular bag.
	local oldKinds = {1,2,3,4,5,7,8,9,10,6,15,16,17,11,12}
	local function migratePets(d)
		if d.petCatalog == 2 then return end
		assert(d.petCatalog == nil or d.petCatalog == 1)
		local old = d.petCatalog == 1 or (d.discovered == nil and d.autoDelete == nil)
		for _,pet in d.pets do
			local kind = pet.kind
			if old or kind == 13 or kind == 14 or kind == 15 then
				pet.kind = assert(oldKinds[kind], "Invalid legacy pet")
				if d.discovered and (kind == 13 or kind == 14) then
					d.discovered[C.petCode(pet):sub(1,1)..kind] = nil
				end
			end
		end
		d.petCatalog = 2
	end
	function P.read(d)
		if d == nil then
			return P.new()
		end
		assert(type(d) == "table")
		d.access = nil
		if d.version == 1 then
			-- v1 used the same economy with no daily quests
			d.scale = 1
			d.date = -1
			d.progress = { 0, 0, 0, 0, 0 }
			d.claimed = {}
			d.version = 2
		end
		assert(d.version == 2)
		assert(d.university == nil or type(d.university) == "boolean")
		if d.petOrigins ~= nil then
			assert(type(d.petOrigins) == "table")
			for key, value in d.petOrigins do
				assert(C.passEggByKey[key] ~= nil and type(value) == "boolean")
			end
		end
		migratePets(d)
		local inactive = d.otherCampus
		if inactive then
			local other = P.new()
			for _,key in {"skin","owned","best","index","scale"} do other[key] = inactive[key] end
			other.university = not d.university
			if inactive.pets ~= nil or inactive.serial ~= nil then
				other.pets,other.serial = inactive.pets,inactive.serial
				other.petCatalog = 1
			end
			P.read(other)
		end
		if d.discovered == nil then d.discovered = {} end
		assert(type(d.discovered) == "table")
		local cleanDisc = {}
		for code, val in d.discovered do
			assert(C.validPetCode(code) and type(val) == "boolean")
			if val then cleanDisc[code] = true end
		end
		d.discovered = cleanDisc
		if d.autoDelete == nil then d.autoDelete = {} end
		assert(type(d.autoDelete) == "table")
		local cleanFilter = {}
		for k, val in d.autoDelete do
			local rIdx = tonumber(k)
			assert(type(k) == "string" and rIdx ~= nil and C.rarity[rIdx] ~= nil and tostring(rIdx) == k and type(val) == "boolean")
			if val then cleanFilter[k] = true end
		end
		d.autoDelete = cleanFilter
		for k, v in P.new() do
			assert(type(d[k]) == type(v), k)
		end
		for _, k in { "wins", "lifetime", "serial", "correct", "pending", "streak" } do
			integer(d[k], 9e15)
		end
		for _, k in { "iq", "peak" } do
			assert(d[k] >= 0 and d[k] <= C.maxIQ)
		end
		integer(d.scale, 8000000)
		assert(d.scale >= 1)
		integer(d.index, #C.boards + 1)
		assert(d.index > 0)
		integer(d.best, #C.boards)
		integer(d.r, C.maxRebirths)
		integer(d.step, 7)
		integer(d.skin, #C.skins)
		assert(d.owned[d.skin] and d.owned[1])
		for k, v in d.owned do
			integer(k, #C.skins)
			assert(type(v) == "boolean")
		end
		flags(d.badges, #C.badges)
		flags(d.claimed, #C.quests)
		integer(d.day + 1, 9e15)
		integer(d.date + 1, 9e15)
		for i = 1, #C.quests do
			assert(d.progress[i] >= 0 and d.progress[i] < 1e16)
		end
		local seen, on = {}, 0
		assert(#d.pets <= C.capacity)
		for _, p in d.pets do
			if p.university == nil then p.university = d.university == true end
			assert(type(p.university)=="boolean")
			integer(p.id, d.serial)
			integer(p.kind, #C.pets)
			assert(p.kind ~= 13 and p.kind ~= 14, "Pass pet in regular inventory")
			assert(p.kind > 0 and p.id > 0 and not seen[p.id] and type(p.on) == "boolean" and type(p.lock) == "boolean")
			seen[p.id] = true
			if p.on then
				on += 1
			end
		end
		assert(on <= C.slots)
		-- Pre-shared saves had two ID sequences. Preserve active IDs and equipment.
		if inactive and inactive.pets then
			assert(#d.pets + #inactive.pets <= C.capacity)
			d.serial = math.max(d.serial,inactive.serial)
			for _,pet in inactive.pets do
				if seen[pet.id] then
					d.serial += 1
					pet.id = d.serial
				end
				if pet.on then
					pet.on = on < C.slots
					if pet.on then on += 1 end
				end
				table.insert(d.pets,pet)
			end
			inactive.pets,inactive.serial = nil,nil
		end
		for _, pet in d.pets do
			d.discovered[C.petCode(pet)] = true
		end
		for k, v in P.new().settings do
			assert(type(d.settings[k]) == type(v))
			if type(v) == "number" then
				integer(d.settings[k], 4)
			end
		end
		return d
	end
	return P
end
