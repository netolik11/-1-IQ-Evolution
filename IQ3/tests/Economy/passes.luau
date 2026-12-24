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
preview.start(player, session)
preview.preview(player, session, "EggSolar")
preview.preview(player, session, "EggLunar")
assert(C.has(session.d, "EggSolar") and C.has(session.d, "EggLunar"))
assert(not C.has(session.d, "EggAurora") and not C.has(session.d, "EggEclipse"))

session.d.university = true
local solar = C.passPet(session.d, C.school.passEggs[1])
local aurora = C.passPet(session.d, C.university.passEggs[1])
assert(C.petName(solar) == "Solar Owl" and C.petBonus(solar) == 1800)
assert(C.petName(aurora) == "Aurora Owl" and C.petBonus(aurora) == 3600)
assert(not C.has(session.d, C.university.passEggs[1].key) and not C.has(session.d, C.university.passEggs[2].key))
assert(C.gain(session.d) == 0.25 * 2 * 49)

preview.preview(player, session, "EggAurora")
preview.preview(player, session, "EggEclipse")
assert(C.has(session.d, "EggAurora") and C.has(session.d, "EggEclipse"))
assert(C.gain(session.d) == 0.25 * 2 * 145)

session.d.university = false
assert(C.gain(session.d) == 0.25 * 145)
preview.preview(player, session, "EggLunar")
assert(not C.has(session.d, "EggLunar") and C.gain(session.d) == 0.25 * 115)

local legacy = table.clone(session.d)
legacy.petOrigins = { EggSolar = false, EggLunar = true }
local reloaded = P.read(legacy)
assert(not C.has(reloaded, "EggSolar") and not C.has(reloaded, "EggAurora"))
print("Separate School and University companion passes verified")
