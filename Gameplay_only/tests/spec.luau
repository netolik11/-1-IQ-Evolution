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

for i = 1, 10 do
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
assert(d.iq == 5.5)
print("0 → 5 IQ → 4 hits → 1 Win → study passed")
s.d.iq = 80
for i = 1, 3 do
	run("Start", i)
	solve(C.hits(C.boards[i][1], d.iq))
end
assert(d.pending == 8)
run("Start", 4)
local deadline = s.b.finish
run("Answer", s.b.id, s.key)
assert(s.b.finish == deadline)
assert(E.tick(s, deadline, 99) == "Timeout" and d.pending == 8)
bank(8)
run("Skin", 2)
assert(C.gain(d) == 0.75 and d.wins == 8)
d.wins = 100
run("Hatch", 1)
run("Toggle", 1)
assert(C.gain(d) > 0.75)
run("Toggle", 1)
assert(C.gain(d) == 0.75)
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
	s.d.iq = C.boards[#C.boards][1]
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
s.d.peak = 20 * (C.boards[#C.boards][1] / 4)
s.d.iq = 5
run("Honors")
run("Start", 1)
assert(s.b.hp == 20 * 20)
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
assert(s.b.hp == 55 and s.d.pending == 1)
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
assert(s.d.iq == 0.5)
run("Study", 0, 0, 1)
assert(s.d.iq == 1)
run("Study", 0, 0, 2)
assert(s.d.iq == 1.5)
for i, row in C.zones do
	assert(C.zone(row[4], 3, row[5]) == i)
	assert(not C.zone(row[4], 3, row[5] + 7.1))
	s.d.r = row[2]
	s.d.access = {}
	if row[6] then
		s.d.r = 15
		assert(C.multiplier(s.d, i) == 1)
		s.d.access[row[6]] = true
	end
	assert(C.gain(s.d, i) == C.gain(s.d) * row[3] and row[3] >= 1)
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
assert(s.d.iq == 5.5 and s.d.pending == 1)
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
	assert(C.gain(s.d) == C.skins[i][3] / 2)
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
assert(C.gain(s.d) == 0.5 * 76)
assert(not run("Hatch",3) and #s.d.pets == 0)
print("Board approach, stands, guaranteed companions and 15 VIP pads passed")

-- IQ thresholds, overflow, migration and server-side rebirth checks.
for _,row in {{0,0,0,1},{0.5,0,0.5,1},{1,1,0,20},{21,2,0,20},{41,3,0,40},{81,4,0,60},{90,4,9,60}} do
	local level,count,goal=C.iqLevel({iq=row[1],r=0})
	assert(level==row[2] and count==row[3] and goal==row[4])
end
local legacy=P.new()
legacy.clicks=90000
legacy.iq=21
assert(C.iqLevel(P.read(legacy))==2)
assert(C.iqForLevel(1,1)==0.625 and C.iqForLevel(2,1)==13.125 and C.iqForLevel(1,2)==1 and C.iqForLevel(4,0)==81)
assert(C.rebirthLevel(5) == 29 and C.rebirthLevel(6) == 39 and C.rebirthLevel(7) == 49 and C.rebirthLevel(14) == 119)
for r=0,14 do
	s=new()
	s.d.r=r
	local target = if r <= 5 then 4 + 5 * r else 29 + 10 * (r - 5)
	local goal=C.iqForLevel(target,r)
	assert(C.rebirthLevel(r)==target and goal<=C.maxIQ)
	s.d.iq=goal-.125
	assert(not run("Rebirth") and s.d.r==r)
	s.d.iq=goal
	local level,needed,ratio,ready=C.rebirthProgress(s.d)
	assert(level==target and needed==target and ratio==1 and ready)
	assert(run("Rebirth")=="Born" and s.d.r==r+1 and s.d.iq==0 and C.iqLevel(s.d)==0)
end
s.d.iq=C.maxIQ
local _,_,maxCost=C.iqLevel(s.d)
assert(maxCost==0 and not run("Rebirth") and not C.rebirthLevel(s.d.r))
s=new()
s.d.iq=0.5
run("Study")
assert(C.iqLevel(s.d)==1)
s.d.iq=20.75
E.train(s,1,0)
E.train(s,1,1/3)
local level,extra=C.iqLevel(s.d)
assert(level==2 and extra==.25)
s=new()
assert(not E.train(s,1,0))
assert(not E.train(s,1,.32))
assert(E.train(s,1,1/3)=="Study" and s.d.iq==.5)
run("Study",0,0,1)
assert(s.d.iq==1)
assert(not E.train(s,2,3) and not E.train(s,4,4))
assert(not E.train(s,1,5) and not E.train(s,nil,6))
assert(not E.train(s,1,7))
s.b={}
assert(not E.train(s,1,8))
s.b=nil
assert(not E.train(s,1,9))
assert(not run("AutoStudy"))
local freeMax,paid,count=0,0,0
for _,row in C.zones do if not row[6] then freeMax=math.max(freeMax,row[3]) end end
for i,row in C.zones do
	if row[6] then
		count+=1
		assert(row[3]>freeMax and row[3]>paid and C.passes[row[6]]~=nil)
		paid=row[3]
		s.d.access={[row[6]]=true}
		assert(not E.train(s,i,i*10))
		local event,amount=E.train(s,i,i*10+1)
		assert(event=="Study" and amount==row[3]*.5)
	end
end
assert(count==3)
print("IQ progression, migration, rebirth, auto study, bonus clicks and pass order passed")

-- Same per-tick IQ for manual and auto, three automatic rewards per second.
for _,campus in {false,true} do
	for i=1,#C.zones do
		s=new()
		s.d.university,s.d.r=campus,15
		s.d.access={Archive=true,Library=true,Computer=true}
		local gain=C.gain(s.d,i)
		local count=0
		for frame=0,100 do
			local event,amount=E.train(s,i,frame/10)
			if event then
				assert(event=="Study" and amount==gain)
				count+=1
			end
		end
		assert(count==30 and s.d.iq==30*gain)
		run("Study",0,0,i)
		assert(s.d.iq==31*gain)
		assert(not E.train(s,nil,10.1) and not E.train(s,i,11))
		assert(not E.train(s,i,11.3))
	end
end
print("3 auto ticks/s and unchanged manual gain in 16 zones passed")

-- One player can travel without changing anyone else's economy.
s=new()
local other=new()
s.d.wins=500
run("Skin",2)
local initialGain=C.gain(s.d)
local okLock, reasonLock = E.travel(s)
assert(not okLock and reasonLock and reasonLock:find("0 / 15", 1, true))
s.d.best = #C.boards - 1
assert(not E.travel(s))
s.d.best = #C.boards
assert(E.travel(s) and s.d.university and s.d.skin==1 and not s.d.owned[2] and s.d.best==0)
assert(C.gain(other.d)==.5 and C.gain(s.d,1)==2)
assert(run("Skin",3)=="Notice")
assert(run("Skin",2)=="Outfit" and s.d.wins==497)
assert(run("Hatch",1)=="Hatched" and s.d.wins==477)
local uniPet=s.d.pets[1].kind
assert(E.travel(s) and not s.d.university and #s.d.pets==1 and s.d.skin==2)
assert(C.gain(s.d)==initialGain)
s.d=P.read(s.d)
assert(E.travel(s) and s.d.pets[1].kind==uniPet)
s.d.iq=C.boards[#C.boards][1]
for i=1,15 do
	assert(run("Start",i)=="Start" and not E.travel(s))
	assert(run("Answer",s.b.id,s.key)=="Victory")
	assert(not E.travel(s))
end
local px,pz=C.pad(15)
assert(E.step(s,px,3,pz,true)=="Final")
assert(s.d.best==15 and E.travel(s) and s.d.best==15 and #s.d.pets==1)
assert(E.travel(s) and s.d.best==15)
print("Shared pets, separate courses, 15 university victories and return passed")

-- A school and university pet can share the same kind without sharing identity.
s=new()
s.d.wins=500
assert(run("Hatch",1)=="Hatched")
local pet=s.d.pets[1]
local schoolName,schoolBonus=C.petName(pet),C.petBonus(pet)
assert(run("Toggle",pet.id)=="Pets" and pet.on)
run("Lock",pet.id)
assert(not E.travel(s))
s.d.best=#C.boards
assert(E.travel(s) and #s.d.pets==1 and pet.on and pet.lock)
C.displayCampus(s.d)
assert(C.petName(pet)==schoolName and C.petBonus(pet)==schoolBonus)
assert(C.petCode(pet)=="S"..pet.kind)
t+=3
assert(run("Hatch",1)=="Hatched")
local uni=s.d.pets[2]
uni.kind=pet.kind
assert(uni.university and C.petName(uni)~=schoolName and C.petBonus(uni)==2*schoolBonus)
assert(run("Toggle",uni.id)=="Pets")
for i=1,6 do
	assert(E.travel(s))
	C.displayCampus(s.d)
	assert(#s.d.pets==2 and pet.on and uni.on and pet.lock)
	assert(C.petCode(uni)=="U"..pet.kind and C.petCode(pet)=="S"..pet.kind)
	assert(C.gain(s.d)==.5*C.catalog(s.d).skins[1][3]*(100+3*schoolBonus)/100)
end
run("Best")
assert(s.d.pets[1]==uni)
run("Toggle",uni.id)
assert(not uni.on and pet.on)
run("Delete",pet.id)
assert(#s.d.pets==2)
C.displayCampus({})
print("Mixed pet origin, appearance codes, bonuses, equipment, ranking and lock passed")

-- Verify 6-rarity odds (60/25/10/3.5/1.2/0.3), Egg 1 & Egg 2 bonuses, and R0-R3 step tables (-75%).
local oddsSum = 0
for _, w in C.odds do oddsSum += w end
assert(math.abs(oddsSum - 100) < 1e-6 and #C.odds == 6 and #C.rarity == 6 and #C.eggs == 2)
local expectedBonuses = {200,300,400,600,800,1200, 500,700,1000,1400,2000,3000, 5000,2500}
for idx, val in expectedBonuses do assert(C.school.bonus[idx] == val, tostring(idx)) end
local expectedBase19 = {5,100,100,200,300,400,500,600,750,1000,1500,2000,3000,4000,5000,7500,10000,15000,20000}
local accR3 = 0
for lvl, raw in expectedBase19 do
	accR3 = math.round((accR3 + raw * 1.05 * 0.25) * 1e5) / 1e5
	assert(C.iqForLevel(lvl, 3) == accR3, "R3 level " .. lvl)
end

-- Phase 5: AutoDelete, hatch cooldown spam guard, discovered tracking and 240 capacity ceiling.
s = new()
s.d.wins = 1000
assert(run("AutoDelete", 1) == "Filter" and s.d.autoDelete["1"] == true)
for rar = 2, #C.rarity do
	assert(run("AutoDelete", rar) == "Filter" and s.d.autoDelete[tostring(rar)] == true)
end
assert(run("Hatch", 1) == "Hatched")
assert(s.d.wins == 1000 - C.eggs[1][2] and s.d.serial == 1 and #s.d.pets == 0)
local sCnt, uCnt, totCnt, maxCnt = C.indexCounts(s.d)
assert(sCnt == 1 and uCnt == 0 and totCnt == 1 and maxCnt == 28)
assert(run("Hatch", 1) == nil and s.d.serial == 1) -- Cooldown block (t < s.hatch)
t += C.hatchCooldown
assert(run("AutoDelete", 1) == "Filter" and s.d.autoDelete["1"] == nil)
for rar = 2, #C.rarity do
	run("AutoDelete", rar)
end
for k = 1, C.capacity do
	table.insert(s.d.pets, { kind = 1, university = false, id = k + 10, on = false, lock = false })
end
s.d.serial = C.capacity + 10
assert(run("AutoDelete", 1) == "Filter" and s.d.autoDelete["1"] == true)
local beforeWins = s.d.wins
local ev, msg = E.run(s, "Hatch", 1, 0, t, 0)
assert(ev == "Notice" and msg == "Pet inventory full" and #s.d.pets == C.capacity and s.d.wins == beforeWins)

-- Archive outranks even the closest free station on both campuses.
s = new()
s.d.iq = 0.5
assert(C.bestZone(s.d) == 1 and C.bestZone(s.d, 0, 0) == 1)
s.d.r = 7
s.d.access = { Archive = true }
assert(C.bestZone(s.d) == 4)
for _,university in {false,true} do
	s.d.university=university
	local zones=C.catalog(s.d).zones
	assert(C.bestZone(s.d, -90, 20)==4 and C.bestZone(s.d, -42, -12)==4)
	assert(zones[4][3]==(if university then 100 else 50))
	assert(zones[7][3]<zones[4][3] and zones[4][3]<zones[6][3] and zones[6][3]<zones[8][3])
end

print("6-rarity odds, Egg 1/2 multipliers, eased R0-R5 tables and Phase 5 AutoDelete/capacity verified")

-- Hints follow full board HP, including balance edits and Honors scaling.
local function checkHints(index, scale, university)
	for _,delta in {-0.01,0,0.01} do
		s=new()
		s.d.index,s.d.scale,s.d.university=index,scale,university
		local hp=C.board(s.d)[1]
		s.d.iq=hp*1.5+delta
		assert(run("Start",index)=="Start")
		assert(s.b.maxHP==hp and s.b.key==nil)
		local pair=s.b.redChoices
		if delta<0 then
			assert(pair==nil)
		else
			assert(#pair==2 and pair[1]<pair[2] and pair[1]>=1 and pair[2]<=4)
			assert(not table.find(pair,s.key))
			local event, leakedAnswer = run("Answer",s.b.id,pair[1])
			assert(event=="Miss" and leakedAnswer==nil and s.b.redChoices==pair)
			t+=1
			assert(run("Answer",s.b.id,pair[2])=="Miss" and s.b.redChoices==pair)
			t+=1
			local other=10-s.key-pair[1]-pair[2]
			assert(run("Answer",s.b.id,other)=="Miss" and s.b.redChoices==pair)
			assert(run("Exit")=="Return")
			assert(run("Start",index)=="Start" and s.b.redChoices==pair)
			assert(run("Answer",s.b.id,s.key)=="Victory")
		end
	end
end
for i in C.boards do
	checkHints(i,1,false)
	checkHints(i,2,true)
end
local originalHP=C.boards[1][1]
C.boards[1][1]=137
checkHints(1,3,false)
C.boards[1][1]=originalHP
s=new()
s.d.iq=originalHP*.75
assert(run("Start",1)=="Start" and not s.b.redChoices)
assert(run("Answer",s.b.id,s.key)=="Hit" and s.b.hp==originalHP*.25 and not s.b.redChoices)
print("Two incorrect hints at 1.5x full HP: all boards, retries, damage, Honors and altered HP passed")
