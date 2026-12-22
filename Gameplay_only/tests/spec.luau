local C = require("../src/Shared/Config")
local P = require("../src/Server/Economy/Profile")(C)
local Q = require("../src/Server/Gameplay/Questions")
local E = require("../src/Server/Engine")(C, Q)
local function new()
	return { d = P.new(), eggs = true }
end
local s = new()
local d = s.d
local t = 0
local function run(a, x, y, z)
	t += 0.4
	return E.run(s, a, x or 0, y or 0, t, 99, z, true)
end
assert(d.iq == 0)

for i = 1, 20 do
	run("Study")
end
assert(d.iq == 5)
run("Start", 1)
local first = s.b.text
local id = s.b.id
run("Answer", id, s.key % 4 + 1)
assert(s.b.hp == 20 and s.b.text == first and s.b.id ~= id)
t += 1
run("Answer", id, s.key)
assert(s.b.hp == 20)
local function solve(count)
	for i = 1, count do
		assert(s.b)
		run("Answer", s.b.id, s.key)
	end
	assert(not s.b)
end
solve(4)
assert(d.pending == 1)
local function bank(n)
	local d = s.d
	local old = d.wins
	local x, z = C.pad(s.d.index - 1)
	assert(not run("Collect") and not run("Next", s.d.index))
	assert(not E.step(s, x, 3, z, false))
	assert(not E.step(s, 0, 3, 4, true))
	assert(s.d.wins == old)
	for i = 1, 10 do
		E.step(s, x, 3, z, true)
	end
	assert(d.wins == old + n)
end
bank(1)
run("Study")
assert(d.iq == 5.25)
print("0 → 5 IQ → 4 hits → 1 Win → study passed")
for i = 1, 3 do
	run("Start", i)
	solve(C.hits(C.boards[i][1], d.iq))
end
assert(d.pending == 6)
run("Start", 4)
local deadline = s.b.finish
run("Answer", s.b.id, s.key)
assert(s.b.finish == deadline)
assert(E.tick(s, deadline, 99) == "Timeout" and d.pending == 6)
bank(6)
run("Skin", 2)
assert(C.gain(d) == 0.375 and d.wins == 2)
d.wins = 100
run("Hatch", 1)
run("Toggle", 1)
assert(C.gain(d) > 0.375)
run("Toggle", 1)
assert(C.gain(d) == 0.375)
run("Lock", 1)
run("Delete", 1)
d.iq = 1000
run("Rebirth")
assert(d.r == 1 and d.iq == 0 and d.skin == 2 and #d.pets == 1 and d.wins == 100 - C.eggs[1][2])
run("Daily")
run("Daily")
assert(d.wins == 101 - C.eggs[1][2])
assert(P.read(d).r == 1)
assert(not pcall(P.read, { version = 3 }))
local group = {}
for i = 1, 10 do
	t = 0
	s = new()
	group[i] = s
	s.d.iq = 40000
	for j = 1, 3 do
		t += 3
		s.d.wins += C.eggs[1][2]
		run("Hatch", 1)
	end
	run("Best")
	run("Start", 1)
end
for i, v in group do
	t = 11
	s = v
	assert(s.b.hp == 20)
	solve(1)
	for j = 2, 15 do
		run("Start", j)
		solve(1)
	end
	local total = 0
	for _, b in C.boards do
		total += b[2]
	end
	assert(s.d.wins == 0 and s.d.pending == total and s.d.index == 16)
	P.read(s.d)
	bank(total)
	assert(s.d.wins == total and s.d.index == 1)
	P.read(s.d)
end
for level = 1, 5 do
	local recent = {}
	for i = 1, 5000 do
		local old = table.clone(recent)
		local text, answers, key, n = Q(level, recent)
		assert(not table.find(old, text) and #answers == 4 and answers[key] == n)
		for j, v in answers do
			assert(v % 1 == 0 and table.find(answers, v) == j)
		end
	end
end
print("Progression, deadline, ten isolated states, 25000 question invariants passed")
s = new()
s.d.best = 15
s.d.peak = 200000
s.d.iq = 5
run("Honors")
run("Start", 1)
assert(s.b.hp == 400)
run("Exit")
run("Honors")
assert(s.d.scale == 1)
assert(C.f(10) == "10" and C.f(0.25) == "0.25" and C.f(1000) == "1K")
assert(C.zone(-24, 3, 20) == 1 and not C.zone(0, 3, 4))
s = new()
s.d.iq = 100
for i = 1, 20 do
	E.run(s, "Study", 0, 0, 1, 1, 1, false)
end
assert(s.d.iq == 101)
print("Honors, rate limits, spatial checks and formatting passed")
s = new()
t = 0
s.d.iq = 20
run("Start", 1)
solve(1)
run("Start", 2)
run("Answer", s.b.id, s.key)
assert(s.b.hp == 20 and s.d.pending == 1)
run("Exit")
assert(not s.b and s.d.pending == 1)
s.d.iq = 1000
assert(run("Rebirth") == "Notice" and s.d.wins == 0)
bank(1)
run("Rebirth")
assert(s.d.wins == 1 and s.d.r == 1 and s.d.pending == 0)
s.d.progress[2] = 25
run("Quest", 2)
run("Quest", 2)
assert(s.d.wins == 6)
E.tick(s, t, 100)
assert(s.d.progress[2] == 0)
local old = P.new()
old.version = 1
old.scale = nil
assert(P.read(old).version == 2 and old.scale == 1)
print("Exit, pending Rebirth settlement, quest replay, day rollover and migration passed")
s = new()
s.d.iq = 1
assert(run("Start", 2) == nil)
assert(run("Start", 1) == "Start" and s.b.level == 3)
local pending = s.b.text
local previous = s.b.id
run("Exit")
run("Start", 1)
assert(s.b.id ~= previous and s.b.text == pending)
t = s.b.finish
assert(run("Answer", s.b.id, s.key) == "Timeout")
run("Start", 1)
assert(s.b.text == pending and s.b.hp == 20)
for i in C.boards do
	local z = C.boardZ(i)
	assert(C.near(i, 0, 4, z + 7) and not C.near(i, 0, 3, z - 1))
	assert(not C.allowed(i, 0, 3, z - 1) and C.allowed(i + 1, 0, 3, z - 1))
	assert(not C.allowed(i, 0, 30, z + 4) and not C.allowed(i, 30, 3, z + 4))
	local x, pz = C.pad(i)
	assert(C.allowed(i + 1, x, 3, pz) and not C.allowed(i, x, 3, pz))
	for l = 1, 7 do
		local recent = {}
		for j = 1, 40 do
			local q, options, k, solution, subject = Q(l, recent, i)
			if j == 1 and i ~= 1 and i ~= 6 and i ~= 14 then
				assert(subject)
			end
			assert(#options == 4 and options[k] == solution)
			for n, option in options do
				assert(table.find(options, option) == n)
			end
		end
	end
end
print("Retry, sequence, collision bounds, physical payout and 4200 mixed prompts passed")
s = new()
t = 0
assert(C.zone(0, 3, 4) == nil and C.zone(0, 3, C.boardZ(10) + 4) == nil)
run("Study")
assert(s.d.iq == 0.25)
run("Study", 0, 0, 1)
assert(s.d.iq == 0.75)
run("Study", 0, 0, 2)
assert(s.d.iq == 1)
for i, row in C.zones do
	assert(C.zone(row[4], 3, row[5]) == i)
	assert(not C.zone(row[4], 3, row[5] + 7.1))
	s.d.r = row[2]
	assert(C.gain(s.d, i) == C.gain(s.d) * row[3] and row[3] > 1)
	if row[2] > 0 then
		s.d.r = row[2] - 1
		assert(C.gain(s.d, i) == C.gain(s.d))
	end
end
s = new()
for _ = 1, 10 do
	run("Study", 0, 0, 1)
end
assert(s.d.iq == 5)
run("Start", 1)
run("Study")
assert(s.d.iq == 5)
solve(4)
run("Study")
assert(s.d.iq == 5.25 and s.d.pending == 1)
bank(1)
print("Worldwide study, eight bonuses, locked-zone fallback, test freeze and pending run passed")

s = new()
for i = 2, 15 do
	if i < 15 then
		s.d.wins = 100000
		assert(run("Skin", i + 1) == "Notice" and s.d.wins == 100000 and not s.d.owned[i + 1])
	end
	local price = C.skins[i][2]
	assert(price > C.skins[i - 1][2] and C.skins[i][3] > C.skins[i - 1][3])
	s.d.wins = price - 1
	assert(run("Skin", i) == "Notice" and not s.d.owned[i])
	s.d.wins = price
	assert(run("Skin", i) == "Outfit" and s.d.wins == 0 and s.d.owned[i])
	assert(C.gain(s.d) == C.skins[i][3] / 4)
	run("Skin", 1)
	assert(run("Skin", i) == "Outfit" and s.d.skin == i and s.d.wins == 0)
end
print("Sequential shop upgrades passed")
for _,x in {-31,-55,-79} do
	for _,z in {-12,20} do assert(C.zone(x,3,z) == nil) end
end
assert(C.atStand(6) and not C.atStand(6.01))
for i in C.boards do
	local z = C.boardZ(i)
	local index, open = C.boardApproach(i,0,3,z+9,nil)
	assert(not open)
	index, open = C.boardApproach(i,0,3,z+4,index)
	assert(open and index == i)
	index, open = C.boardApproach(i,0,3,z+3,index)
	assert(not open)
	index, open = C.boardApproach(i,0,3,z+8,index)
	assert(not index and not open)
	index, open = C.boardApproach(i,0,3,z+2,index)
	assert(open)
	assert(not C.boardApproach(i,17,3,z+3,nil))
end
for i in C.boards do
	s = new()
	s.d.index, s.d.pending = i + 1, 42
	local x,z = C.vipPad(i)
	assert(not E.step(s,x,3,z,true) and s.d.pending == 42)
	s.d.access = {VIP = true}
	assert(not E.step(s,x,3,z,false))
	local event, amount = E.step(s,x,3,z,true)
	assert(event and amount == 126 and s.d.wins == 126 and s.d.lifetime == 126 and s.d.progress[5] == 126)
	assert(not E.step(s,x,3,z,true))
	s.d.index, s.d.pending = i + 1, 42
	x,z = C.pad(i)
	local _, normal = E.step(s,x,3,z,true)
	assert(normal == 42 and s.d.wins == 168)
end
s = new()
s.d.access = {EggSolar=true, EggLunar=true}
assert(C.gain(s.d) == 0.25 * 49)
assert(not run("Hatch",4) and #s.d.pets == 0)
print("Board approach, stands, guaranteed companions and 15 VIP pads passed")
