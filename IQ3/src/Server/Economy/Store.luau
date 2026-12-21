local DSS = game:GetService("DataStoreService")
local studio = game:GetService("RunService"):IsStudio()
local C = require(game.ReplicatedStorage.Shared.Config)
local P = require(script.Parent.Profile)(C)
local mem = studio and C.studioMemory
local db = if not mem then DSS:GetDataStore(if studio then "IQ_sandbox" else "IQ_campus") else nil
local function transact(key, transform)
	for attempt = 1, 4 do
		local untilTime = os.clock() + 3
		while
			DSS:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.UpdateAsync) < 1 and os.clock() < untilTime
		do
			task.wait(0.3)
		end
		local ok, result = pcall(function()
			return db:UpdateAsync(key, transform)
		end)
		if ok and result then
			return result
		end
		if not ok then
			warn("Profile transaction failed", result)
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
	local row = if mem
		then { data = P.new() }
		else transact(key, function(old)
			if old and old.owner and old.owner ~= id and old.expires > os.time() then
				return nil
			end
			if old then
				assert(old.data)
			end
			return {
				owner = id,
				expires = os.time() + 180,
				data = P.read(old and old.data),
				challenge = old and old.challenge,
			}
		end)
	if row then
		return { key = key, id = id, d = row.data, challenge = row.challenge, expires = row.expires or math.huge }
	end
	return nil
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
function S.save(s, release)
	if mem then
		return true
	end
	while s.busy do
		task.wait(0.1)
	end
	if s.closed then
		return true
	end
	s.busy = true
	local data = copy(s.d)
	local challenge = copy(s.challenge)
	local result = transact(s.key, function(old)
		if not old or old.owner ~= s.id then
			return nil
		end
		return {
			owner = if not release then s.id else nil,
			expires = os.time() + 180,
			data = P.read(data),
			challenge = challenge,
		}
	end)
	s.busy = false
	if result then
		s.expires = result.expires
		s.closed = release
	end
	return result ~= nil
end
return S
