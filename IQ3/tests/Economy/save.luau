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

for _, badCode in { "X99", "S18", "S0", "U18" } do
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

-- Old three-egg saves. Check identity in both worlds, not just inventory size.
local function same(a,b)
	if type(a)~="table" then assert(a==b) return end
	for k,v in a do same(v,b[k]) end
	for k in b do assert(a[k]~=nil) end
end
local function copyData(v)
	return serde.decode("json",serde.encode("json",v))
end
local oldPets={
	{"Pencil Pet","Eraser Pet","Notebook Pet","Calculator Pet","Golden Book","Smart Owl","Mini Teacher","Science Frog","Robot Assistant","Diamond Brain","Genius Cat","Professor Dog","Atom Pet","Quantum Robot","Galaxy Brain Pet"},
	{"Quill Scout","Chalk Puff","Thesis Tome","Graph Bot","Laurel Codex","Library Owl","Tiny Dean","Pond Scholar","Lab Droid","Sapphire Mind","Campus Lynx","Alumni Hound","Ion Sprite","Photon Bot","Cosmic Mind"},
}
local P=profile(C)
local d=P.new()
d.petCatalog,d.discovered,d.autoDelete=nil,nil,nil
d.iq,d.peak,d.wins,d.r,d.pending,d.index,d.best=512.75,999,543,3,12,4,15
d.skin,d.owned,d.serial,d.settings.Reduced=2,{true,true},30,true
d.otherCampus={skin=1,owned={true},best=3,index=1,scale=1}
for id=1,30 do
	d.pets[id]={kind=(id-1)%15+1,id=id,on=id%10==0,lock=id%2==0,university=id>15}
end
local fixed=P.read(copyData(d))
for k,v in d do if k~="pets" then same(v,fixed[k]) end end
for i,pet in fixed.pets do
	local original=d.pets[i]
	assert(C.petName(pet)==oldPets[if i>15 then 2 else 1][original.kind])
	assert(pet.on==original.on and pet.lock==original.lock and pet.id==i and pet.university==original.university)
	assert(fixed.discovered[C.petCode(pet)] and C.petBonus(pet)>0)
end
assert(#fixed.pets==30 and fixed.petCatalog==2)
same(fixed,P.read(copyData(fixed)))
local _,_,found,total=C.indexCounts(fixed)
assert(found==30 and total==34)
-- Current saves from the Index release have no petCatalog yet.
local indexed=P.new()
indexed.petCatalog=nil
indexed.serial=12
for k=1,12 do
	indexed.pets[k]={kind=k,id=k,university=true,on=false,lock=true}
	indexed.discovered["U"..k]=true
end
local current=P.read(copyData(indexed))
same(indexed.pets,current.pets)
same(indexed.discovered,current.discovered)
local split=P.new()
split.petCatalog,split.discovered,split.autoDelete=nil,nil,nil
split.otherCampus={skin=1,owned={true},best=0,index=1,scale=1,serial=1,pets={{id=1,kind=15,on=true,lock=true}}}
local merged=P.read(split)
assert(C.petName(merged.pets[1])=="Cosmic Mind" and merged.pets[1].on)
print("30 pre-rebalance pets, current IDs, split bags, repeat loads and unrelated progress preserved")
