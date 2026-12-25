-- Run from project root with Lune. Mock the service boundary and round-trip through JSON.
local fs = require("@lune/fs")
local lua = require("@lune/luau")
local serde = require("@lune/serde")
local C = require("../../src/Shared/Config")
local profile = require("../../src/Server/Economy/Profile")
local db = {}
local records = {}
local counter = 0
function db:GetDataStore()
	return self
end
function db:GetRequestBudgetForRequestType()
	return 100
end
function db:IsStudio()
	return false
end
function db:GenerateGUID()
	counter += 1
	return "lease" .. counter
end
function db:UpdateAsync(k, transform)
	if self.offline then
		error("Offline")
	end
	local nextRow = transform(records[k] and serde.decode("json", records[k]))
	if nextRow then
		records[k] = serde.encode("json", nextRow)
	end
	return nextRow
end
local env = {
	game = {
		GetService = function()
			return db
		end,
		ReplicatedStorage = { Shared = { Config = C } },
	},
	script = { Parent = { Profile = profile } },
	require = function(v)
		return v
	end,
	task = {
		wait = function()
			error("unexpected yield")
		end,
	},
	Enum = { DataStoreRequestType = { UpdateAsync = "update" } },
}
env.task.wait = function(t)
	assert(t >= 1)
end
env.warn = function(msg)
	assert(msg == "Profile transaction failed")
end
local S = lua.load(fs.readFile("src/Server/Economy/Store.luau"), { environment = env, injectGlobals = true })()
local user = { UserId = 52 }
local a = S.load(user)
assert(a and not S.load(user))
a.d.iq = 5.25
a.d.intro = true
a.d.pending = 3
a.d.index = 3
a.challenge = {
	index = 3,
	text = "Which is a star?",
	options = { "Sun", "Mars", "Moon", "Earth" },
	key = 1,
	subject = "Science",
	level = 1,
}
a.d.badges["1"] = true
a.d.owned = { true, false, true }
a.d.skin = 3
a.d.clicks = 91 -- Legacy data must not determine the IQ level.
assert(S.save(a, false))
local before = records.student_52
db.offline = true
assert(not S.load(user))
assert(not S.save(a, false))
assert(records.student_52 == before)
db.offline = false
assert(S.save(a, true))
local b = S.load(user)
assert(C.iqLevel(b.d) == 1)
assert(b.challenge.key == 1 and b.challenge.options[1] == "Sun")
assert(b.d.iq == 5.25 and b.d.pending == 3 and b.d.index == 3 and b.d.skin == 3 and b.d.intro and b.d.badges["1"])
local row = serde.decode("json", records.student_52)
row.expires = 1
records.student_52 = serde.encode("json", row)
local c = S.load(user)
assert(c and not S.save(b, true))
assert(S.save(c, true))
row.data.version = 999
row.owner = nil
records.student_52 = serde.encode("json", row)
local corrupt = records.student_52
assert(not S.load(user) and records.student_52 == corrupt)
print("Mock store passed: JSON rejoin, lease exclusion, outage, expiry, stale write rejection and future schema")

-- Simulate two full legacy bags with duplicate local identifiers.
for _,university in {false,true} do
	local d=profile(C).new()
	d.university=university
	d.serial=120
	d.otherCampus={skin=1,owned={true},pets={},serial=120,best=0,index=1,scale=1}
	for i=1,120 do
		d.pets[i]={kind=1,id=i,on=i<=2,lock=true}
		d.otherCampus.pets[i]={kind=1,id=i,on=i<=3,lock=false}
	end
	local function roundTrip()
		d=profile(C).read(serde.decode("json",serde.encode("json",d)))
	end
	roundTrip()
	roundTrip()
	assert(#d.pets==240 and d.serial==240 and d.otherCampus.pets==nil)
	assert(d.pets[1].university==university and d.pets[121].university~=university)
	assert(d.pets[1].on and d.pets[2].on and d.pets[121].on and not d.pets[122].on)
	assert(d.pets[1].lock and not d.pets[121].lock and d.pets[1].id~=d.pets[121].id)
end

-- Verify Phase 5 v2 migration (auto-populating discovered from pets) and rejection of invalid discovered/autoDelete keys.
local legacyV2 = profile(C).new()
legacyV2.discovered, legacyV2.autoDelete = nil, nil
legacyV2.pets = { { kind = 2, university = false, id = 1, on = false, lock = false }, { kind = 5, university = true, id = 2, on = false, lock = false } }
legacyV2.serial = 2
local migrated = profile(C).read(legacyV2)
assert(migrated.version == 2 and migrated.discovered.S2 == true and migrated.discovered.U5 == true and type(migrated.autoDelete) == "table")
migrated.autoDelete["1"] = true
migrated.autoDelete["6"] = true
local roundDisc = profile(C).read(serde.decode("json", serde.encode("json", migrated)))
assert(roundDisc.discovered.S2 == true and roundDisc.discovered.U5 == true and roundDisc.autoDelete["1"] == true and roundDisc.autoDelete["6"] == true)

for _, badCode in { "X99", "S15", "S0", "U15" } do
	local bad = profile(C).new()
	bad.discovered[badCode] = true
	assert(not pcall(profile(C).read, bad), "Expected failure on code: " .. badCode)
end
local badVal = profile(C).new()
badVal.discovered.S1 = "yes"
assert(not pcall(profile(C).read, badVal))
local badFilt = profile(C).new()
badFilt.autoDelete["7"] = true
assert(not pcall(profile(C).read, badFilt))
local badFiltFloat = profile(C).new()
badFiltFloat.autoDelete["1.0"] = true
assert(not pcall(profile(C).read, badFiltFloat))

print("Both legacy inventory directions, ID collisions, 240 pets, Pet Index migration and repeat JSON rejoin passed")
