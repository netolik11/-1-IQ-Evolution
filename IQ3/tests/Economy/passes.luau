local C = require("../../src/Shared/Config")
local create = require("../../src/Server/Economy/Passes")
local P = require("../../src/Server/Economy/Profile")(C)
local player = {UserId = 41}
local session = {d = P.new()}
local sessions = {[player] = session}
local finish
local owned = false
local market = {
	PromptGamePassPurchaseFinished = {Connect = function(_, f) finish = f end},
	UserOwnsGamePassAsync = function(_, user, id)
		assert(user == 41 and id == 123)
		return owned
	end,
}
local notices = 0
local function notify(_, _, event, key)
	assert(event == "Access" and key == "VIP")
	notices += 1
end
local live = create(C, market, false, sessions, notify)
live.start(player, session)
live.preview(player, session, "VIP")
assert(not C.has(session.d,"VIP"))
local test = create(C, market, true, sessions, notify)
test.start(player, session)
test.preview(player, session, "VIP")
assert(C.has(session.d,"VIP"))
test.preview(player, session, "VIP")
assert(not C.has(session.d,"VIP"))
C.passes.VIP = 123
create(C, market, false, sessions, notify)
finish(player,123,true)
assert(not C.has(session.d,"VIP"))
owned = true
finish(player,123,false)
finish(player,999,true)
assert(not C.has(session.d,"VIP"))
finish(player,123,true)
finish(player,123,true)
assert(C.has(session.d,"VIP") and notices == 3)
assert(not C.has(P.read(table.clone(session.d)), "VIP"))
owned = false
finish(player,123,true)
assert(not C.has(session.d,"VIP"))
C.passes.VIP = 0
print("Pass verification, replay, Studio isolation and profile reset passed")

local preview = create(C, market, true, sessions, function() end)
preview.start(player,session)
preview.preview(player,session,"EggSolar")
session.d.university=true
local pet=C.passPet(session.d,C.school.passEggs[1])
assert(C.petName(pet)=="Solar Owl" and C.petBonus(pet)==1800 and C.has(session.d,"EggSolar"))
preview.preview(player,session,"EggLunar")
session.d.university=false
local second=C.passPet(session.d,C.school.passEggs[2])
assert(C.petName(second)=="Eclipse Lynx" and C.petBonus(second)==6000)
assert(C.gain(session.d)==.25*79)
assert(not C.has(P.read(table.clone(session.d)),"EggSolar"))
print("Pass companion variants stay fixed without persisting ownership")
