-- Server-only, session-scoped entitlements. No purchase is fulfilled by a remote.
return function(C, market, studio, sessions, notify)
	local ids = {}
	for key, id in C.passes do
		if id > 0 then
			assert(not ids[id], "Duplicate pass ID: " .. key)
			ids[id] = key
		end
	end
	local function rememberOrigin(d,key,university)
		if key ~= "EggSolar" and key ~= "EggLunar" then return end
		d.petOrigins = d.petOrigins or {}
		if d.petOrigins[key] == nil then d.petOrigins[key] = university end
	end
	local function verify(p, s, id)
		local university = s.d.university == true
		local key = ids[id]
		s.checks[key] = (s.checks[key] or 0) + 1
		local seq = s.checks[key]
		local ok, owned = pcall(function()
			return market:UserOwnsGamePassAsync(p.UserId, id)
		end)
		if sessions[p] ~= s or s.leaving or seq ~= s.checks[key] then return end
		if not ok then
			warn("Could not verify pass", key)
			return
		end
		local active = owned == true
		if active then rememberOrigin(s.d,key,university) end
		if C.has(s.d, key) ~= active then
			s.d.access[key] = active or nil
			notify(p, s, "Access", key)
		end
	end
	market.PromptGamePassPurchaseFinished:Connect(function(p, id, purchased)
		local s = sessions[p]
		if purchased and ids[id] and s and s.checks then verify(p, s, id) end
	end)
	local api = {}
	function api.start(p, s)
		s.checks, s.d.access = {}, {}
		if not next(ids) then return end
		task.spawn(function()
			while sessions[p] == s and not s.leaving do
				for id in ids do
					if sessions[p] ~= s or s.leaving then return end
					verify(p, s, id)
				end
				task.wait(120)
			end
		end)
	end
	function api.preview(p, s, key)
		if studio and C.studioMemory and C.passes[key] == 0 and s.checks then
			s.d.access[key] = not s.d.access[key] or nil
			if s.d.access[key] then rememberOrigin(s.d,key,s.d.university == true)
			elseif s.d.petOrigins then s.d.petOrigins[key]=nil end
			notify(p, s, "Access", key)
		end
	end
	return api
end
