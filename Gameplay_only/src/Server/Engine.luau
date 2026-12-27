-- Pure synchronous transitions. Only the adapter supplies position, time and policy.
return function(C, question)
	local E = {}
	local function grant(d, n)
		d.wins += n
		d.lifetime += n
		d.progress[5] += n
	end
	local function collect(d, factor)
		local n = d.pending * (factor or 1)
		grant(d, n)
		d.pending = 0
		d.index = 1
		d.scale = 1
		if n > 0 then
			d.step = math.max(6, d.step)
		end
		return n
	end
	local function ask(s)
		local b = s.b
		s.seq = (s.seq or 0) + 1
		b.id = s.seq
		s.history = s.history or {}
		local q = s.challenge
		if
			type(q) ~= "table"
			or (q.index ~= nil and q.index ~= s.d.index)
			or type(q.text) ~= "string"
			or type(q.options) ~= "table"
			or (q.key ~= 1 and q.key ~= 2 and q.key ~= 3 and q.key ~= 4)
			or q.options[q.key] == nil
		then
			local level = C.level(s.d)
			local prompt, answers, key, _, subject = question(level, s.history, s.d.index, s.d.university)
			q = {
				text = prompt,
				options = answers,
				key = key,
				subject = subject or "Math",
				level = level,
				index = s.d.index,
			}
			s.challenge = q
		end
		-- Use the full, difficulty-adjusted board HP, never its remaining health.
		b.redChoices = nil
		if s.d.iq >= b.maxHP * 1.5 then
			-- Keep the same pair when reopening an unanswered question. Only the two wrong indices go to the client.
			if s.hintQuestion ~= q then
				local wrong = {}
				for i = 1, 4 do
					if i ~= q.key then table.insert(wrong, i) end
				end
				table.remove(wrong, math.random(#wrong))
				s.hintQuestion, s.hintPair = q, wrong
			end
			b.redChoices = s.hintPair
		end
		b.text, b.options, s.key, b.subject, b.level = q.text, q.options, q.key, q.subject, q.level
	end
	function E.tick(s, t, day)
		local d = s.d
		local changed = false
		if day > d.date then
			d.date = day
			d.claimed = {}
			d.progress = { 0, 0, 0, 0, 0 }
			changed = true
		end
		if s.b and t >= s.b.finish then
			local hp = s.b.hp
			s.b = nil
			if not C.keepPending then
				s.challenge = nil
				d.pending = 0
				d.index = 1
				d.scale = 1
			end
			return "Timeout", hp
		end
		if changed then
			return "Update"
		end
		return nil
	end
	local function earn(d, zone)
		local gain = C.gain(d, zone)
		d.iq = math.min(C.maxIQ, math.round((d.iq + gain) * 1e5) / 1e5)
		d.peak = math.max(d.peak, d.iq)
		d.progress[1] += gain
		d.step = math.max(d.step, if d.iq >= 5 then 3 else 2)
		return "Study", gain
	end
	-- Called only by the server sampler. Never accept auto ticks from Action.
	local interval = 1 / C.autoStudyRate
	function E.train(s, zone, t)
		if s.b or not zone or not C.canTrain(s.d, zone) then
			s.training, s.nextStudy = nil, nil
		elseif s.training ~= zone then
			s.training, s.nextStudy = zone, t + interval
		elseif t + 1e-6 >= s.nextStudy then
			-- Keep the scheduled cadence across sampler jitter, without a backlog after stalls.
			s.nextStudy = math.max(s.nextStudy + interval, t + interval * 0.5)
			return earn(s.d, zone)
		end
	end
	local function act(s, a, x, y, t, zone, near)
		local d = s.d
		local catalog = C.catalog(d)
		if a == "Sync" then
			return "Update"
		end
		if a == "Intro" then
			d.intro = true
			return "Update"
		end
		if a == "Exit" then
			s.b = nil
			return "Return"
		end
		if a == "Answer" then
			local b = s.b
			if not b or b.id ~= x or t < b.ready or (y ~= 1 and y ~= 2 and y ~= 3 and y ~= 4) then
				return
			end
			local k = s.key
			if k ~= y then
				ask(s)
				b.ready = t + 0.82
				return "Miss"
			end
			s.challenge = nil
			b.hp = math.max(0, math.round((b.hp - d.iq) * 1e5) / 1e5)
			d.correct += 1
			d.progress[2] += 1
			if b.hp > 0 then
				ask(s)
				b.ready = t + 0.16
				return "Hit", d.iq
			end
			s.b = nil
			local i = d.index
			d.pending += C.board(d)[2]
			d.best = math.max(i, d.best)
			d.progress[3] += 1
			d.step = math.max(d.step, 5)
			d.index += 1
			return "Victory", i
		end
		if s.b then
			return
		end
		if a == "Study" then
			local elapsed = math.max(0, t - (s.last or t))
			s.last = t
			s.tokens = math.min(2, (s.tokens or 2) + elapsed * C.clickRate)
			if s.tokens < 1 then
				return
			end
			s.tokens -= 1
			return earn(d, zone)
		elseif a == "Honors" and d.best == #C.boards and d.index == 1 and d.pending == 0 then
			local honorsBase = math.max(1, C.boards[#C.boards][1] / 4)
			d.scale = if d.scale == 1 then math.clamp(math.floor(d.peak / honorsBase), 2, 8000000) else 1
			return "Difficulty"
		elseif a == "Start" and x == d.index and x <= #C.boards and near then
			if d.iq <= 0 then
				return "Notice", "Study first to gain IQ!"
			end
			local hp = C.board(d)[1]
			s.b = { finish = t + C.duration, ready = t, hp = hp, maxHP = hp, index = x }
			d.step = math.max(4, d.step)
			ask(s)
			return "Start"
		elseif a == "Skin" and catalog.skins[x] then
			local cost = catalog.skins[x][2]
			if not d.owned[x] then
				if x ~= C.nextSkin(d) then
					return "Notice", "Unlock " .. catalog.skins[C.nextSkin(d)][1] .. " first!"
				end
				if cost > d.wins then
					return "Notice", "Earn more Wins!"
				end
				d.wins -= cost
				for i = #d.owned + 1, x do
					d.owned[i] = false
				end
				d.owned[x] = true
			end
			d.skin = x
			if x > 1 then
				d.step = 7
			end
			return "Outfit", x
		elseif a == "Hatch" and catalog.eggs[x] then
			if not s.eggs then
				return "Notice", "Eggs unavailable for this profile"
			end
			if t < (s.hatch or 0) then
				return
			end
			if #d.pets >= C.capacity then
				return "Notice", "Pet inventory full"
			end
			local cost = catalog.eggs[x][2]
			if cost > d.wins then
				return "Notice", "Earn more Wins!"
			end
			local roll = math.random(1000) / 10
			for i, w in C.odds do
				roll -= w
				if roll <= 1e-6 then
					s.hatch = t + C.hatchCooldown
					d.serial += 1
					d.wins -= cost
					d.progress[4] += 1
					local kind = (x - 1) * #C.odds + i
					local petObj = { kind = kind, university = d.university == true, id = d.serial, on = false, lock = false }
					d.discovered = d.discovered or {}
					d.discovered[C.petCode(petObj)] = true
					local filtered = d.autoDelete ~= nil and d.autoDelete[tostring(i)] == true
					if not filtered then
						table.insert(d.pets, petObj)
					end
					return "Hatched", kind
				end
			end
		elseif a == "AutoDelete" and type(x) == "number" and math.floor(x) == x and C.rarity[x] then
			local key = tostring(x)
			d.autoDelete = d.autoDelete or {}
			d.autoDelete[key] = if d.autoDelete[key] then nil else true
			return "Filter", x
		elseif a == "Best" then
			table.sort(d.pets, function(p, q)
				return C.petBonus(p) > C.petBonus(q)
			end)
			for i, p in d.pets do
				p.on = i <= C.slots
			end
			return "Pets"
		elseif a == "Toggle" or a == "Lock" or a == "Delete" then
			local count = 0
			for _, p in d.pets do
				if p.on then
					count += 1
				end
			end
			for i, p in d.pets do
				if p.id == x then
					if a == "Toggle" then
						if p.on or count < C.slots then
							p.on = not p.on
						else
							return "Notice", "Unequip a pet first"
						end
					elseif a == "Lock" then
						p.lock = not p.lock
					elseif not p.lock then
						table.remove(d.pets, i)
					end
					return "Pets"
				end
			end
		elseif a == "Rebirth" and C.canRebirth(d) then
			if d.pending > 0 then
				return "Notice", "Step on the gold platform first!"
			end
			collect(d)
			d.r += 1
			d.iq = 0
			return "Born", d.r
		elseif a == "Daily" and d.day < d.date then
			d.day = d.date
			d.streak += 1
			local n = C.days[(d.streak - 1) % 7 + 1]
			grant(d, n)
			return "Award", n
		elseif a == "Quest" and C.quests[x] and d.progress[x] >= C.quests[x][2] and not d.claimed[tostring(x)] then
			d.claimed[tostring(x)] = true
			grant(d, C.quests[x][3])
			return "Award", C.quests[x][3]
		elseif a == "Setting" then
			local name = ({ "Music", "Sound", "Reduced", "Shake", "Hide" })[x]
			if name then
				local v = d.settings[name]
				if type(v) == "number" then
					d.settings[name] = (v + 1) % 5
				else
					d.settings[name] = not v
				end
				return "Settings"
			end
		end
		return nil
	end
	-- The adapter supplies the real position and distance to Ms Green.
	function E.report(s, position, distance, grounded, useVIP)
		local d=s.d
		if s.b or not grounded or not C.canGraduate(d) then return end
		local vip=C.has(d,"VIP") and C.onPad(d,position.X,position.Y,position.Z,true,true)
		if (useVIP and not vip) or (not vip and distance>10) then return end
		s.challenge=nil
		return "Ceremony",collect(d,if vip then 3 else 1)
	end
	-- Only called by the server position sampler. No public collect action.
	function E.step(s, x, y, z, grounded)
		local d = s.d
		local vip = C.has(d, "VIP") and C.onPad(d, x, y, z, grounded, true)
		if s.b or not (vip or C.onPad(d, x, y, z, grounded)) then
			return
		end
		local final = d.index > #C.boards
		s.challenge = nil
		return if final then "Final" else "Collected", collect(d, if vip then 3 else 1)
	end
	function E.run(s, a, x, y, t, day, z, near)
		local event, value = E.tick(s, t, day)
		if event == "Timeout" then
			return event, value
		end
		event, value = act(s, a, x, y, t, z, near)
		local d = s.d
		for i, ok in
			{ d.correct > 0, d.best > 0, d.serial > 0, d.r > 0, d.correct >= 100, d.correct >= 1000, d.peak >= 1e6 }
		do
			if ok then
				d.badges[tostring(i)] = true
			end
		end
		return event, value
	end
	-- Only outfits and course progress change at a portal.
	function E.travel(s)
		local d = s.d
		if s.b or d.pending > 0 then
			return false, if d.pending > 0 then "Step on the gold platform first!" else nil
		end
		if not C.canEnterUniversity(d) then
			return false, string.format("Beat all exams first (%d / %d)!", d.best or 0, #C.boards)
		end
		local nextCampus = d.otherCampus or {skin=1,owned={true},best=0,index=1,scale=1}
		local previous = {}
		for _,key in {"skin","owned","best","index","scale"} do
			previous[key],d[key] = d[key],nextCampus[key]
		end
		d.otherCampus = previous
		d.university = not d.university
		s.challenge,s.history,s.training,s.key = nil,nil,nil,nil
		return true
	end
	return E
end
