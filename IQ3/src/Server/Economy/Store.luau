local DSS = game:GetService("DataStoreService")
local studio = game:GetService("RunService"):IsStudio()
local C = require(game.ReplicatedStorage.Shared.Config)
local P = require(script.Parent.Profile)(C)
local db
local function useMemory()
	return studio and C.studioMemory
end
local function getStore()
	if db then
		return db
	end
	local ok, store = pcall(function()
		return DSS:GetDataStore(if studio then "IQ_sandbox" else "IQ_campus")
	end)
	if not ok then
		warn("DataStore unavailable (publish place and enable Studio API Services, or set studioMemory = true):", store)
		return nil
	end
	db = store
	return db
end
if not useMemory() then
	getStore()
end
local function nonRetriableStudioError(err)
	if not studio or type(err) ~= "string" then
		return false
	end
	return err:find("Studio access", 1, true) ~= nil or err:find("Edit button", 1, true) ~= nil
end
local function copy(v)
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in v do
		t[k] = copy(x)
	end
	return t
end
local function transact(key, transform, shouldStop)
	local store = getStore()
	if not store then
		return nil
	end
	for attempt = 1, 4 do
		local untilTime = os.clock() + 3
		while
			DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync) < 1 and os.clock() < untilTime
		do
			task.wait(0.3)
		end
		local ok, result = pcall(function()
			return store:UpdateAsync(key, transform)
		end)
		if ok and result then
			return result
		end
		if ok and shouldStop and shouldStop() then
			return nil
		end
		if not ok then
			warn("Profile transaction failed", result)
			if (shouldStop and shouldStop()) or nonRetriableStudioError(result) then
				return nil
			end
		end
		if attempt < 4 then
			task.wait(2 ^ (attempt - 1))
		end
	end
	return nil
end
local S = {}
function S.load(player)
	local key = "student_" .. player.UserId
	local id = game:GetService("HttpService"):GenerateGUID(false)
	if useMemory() then
		return { key = key, id = id, d = P.new(), challenge = nil, expires = math.huge }
	end
	local corrupt = false
	local row = transact(key, function(old)
		corrupt = false
		if old ~= nil then
			if type(old) ~= "table" or not old.data then
				corrupt = true
				assert(false, "Corrupt profile row")
			end
			if old.owner and old.owner ~= id and type(old.expires) == "number" and old.expires > os.time() then
				return nil
			end
		end
		return {
			owner = id,
			expires = os.time() + 180,
			data = P.read(old and old.data),
			challenge = if old and type(old.challenge) == "table" then old.challenge else nil,
		}
	end, function()
		return corrupt
	end)
	if row then
		return {
			key = key,
			id = id,
			d = copy(row.data),
			challenge = copy(row.challenge),
			expires = row.expires or math.huge,
		}
	end
	return nil
end
function S.save(s, release)
	if useMemory() then
		if s.lost then
			return false
		end
		if release then
			s.closed = true
		end
		return true
	end
	if s.lost then
		return false
	end
	if s.closed then
		return true
	end
	if release then
		s.releasing = (s.releasing or 0) + 1
	end
	while s.busy or (not release and (s.releasing or 0) > 0) do
		task.wait(0.05)
		if s.lost then
			if release then
				s.releasing -= 1
			end
			return false
		end
		if s.closed then
			if release then
				s.releasing -= 1
			end
			return true
		end
	end
	s.busy = true
	local lost = false
	local ok, result = pcall(function()
		local data = copy(s.d)
		data.access = nil -- Never persist Marketplace or Studio entitlements.
		local challenge = copy(s.challenge)
		return transact(s.key, function(old)
			lost = false
			if type(old) ~= "table" or old.owner ~= s.id then
				lost = true
				return nil
			end
			return {
				owner = if not release then s.id else nil,
				expires = if not release then os.time() + 180 else 0,
				data = P.read(data),
				challenge = challenge,
			}
		end, function()
			return lost
		end)
	end)
	s.busy = false
	if release then
		s.releasing -= 1
	end
	if not ok then
		warn("Profile save unexpected error", result)
		return false
	end
	if lost then
		s.lost = true
		s.closed = true
		s.expires = 0
		return false
	end
	if result then
		s.expires = result.expires
		if release then
			s.closed = true
		end
	end
	return result ~= nil
end
return S
