local RS = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local physics = game:GetService("PhysicsService")
local C = require(RS.Shared.Config)
local A = require(RS.Shared.Assets.Art)
local E = require(script.Parent.Engine)(C, require(script.Parent.Gameplay.Questions))
local store = require(script.Parent.Economy.Store)
local map = require(script.Parent.World.World)()
local sessions, loading = {}, {}
local shutting = false
-- One collision group per wall and per stage. Players at different stages
-- can share the same space without opening the road for each other.
local function stage(i)
	return "Grade" .. i
end
local function gate(i)
	return "ExamGate" .. i
end
local function register(name)
	if not physics:IsCollisionGroupRegistered(name) then
		physics:RegisterCollisionGroup(name)
	end
end
for i in C.boards do
	register(gate(i))
	map["Gate" .. i].CollisionGroup = gate(i)
end
for i = 1, #C.boards + 1 do
	register(stage(i))
	for j = 1, i do
		physics:CollisionGroupSetCollidable(stage(i), stage(j), false)
	end
	for j in C.boards do
		physics:CollisionGroupSetCollidable(stage(i), gate(j), j >= i)
	end
end
local function syncDoors(p, s)
	local c = p.Character
	if not c or s.lastGrade == s.d.index and s.lastCharacter == c then
		return
	end
	s.lastGrade = s.d.index
	s.lastCharacter = c
	for _, v in c:GetDescendants() do
		if v:IsA("BasePart") then
			v.CollisionGroup = stage(s.d.index)
		end
	end
end
local function now()
	return workspace:GetServerTimeNow()
end
local function day()
	return math.floor(os.time() / 86400)
end
local function root(p)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart")
end
local function dress(p, s)
	if p.Character then
		A.outfit(p.Character, s.d.skin)
		A.equipBook(p.Character)
	end
end
local function updateAvatar(p, d)
	local kinds = {}
	for _, v in d.pets do
		if v.on then
			table.insert(kinds, tostring(v.kind))
		end
	end
	p:SetAttribute("Buddies", table.concat(kinds, ","))
	local count = 1
	for _ in d.badges do
		count += 1
	end
	p:SetAttribute("Rank", C.titles[count])
end
local function send(p, s, event, value)
	if not event then
		return
	end
	local d = s.d
	syncDoors(p, s)
	if event == "Return" or event == "Collected" or event == "Final" or event == "Born" then
		local c = p.Character
		if c and root(p) then
			c:PivotTo(CFrame.new(0, 4, 4))
		end
	end
	if event == "Outfit" then
		dress(p, s)
	end
	if event == "Study" then
		RS.Feed:FireClient(p, event, value, d.iq, d.step)
		return
	end
	updateAvatar(p, d)
	RS.Feed:FireClient(p, event, value, d, s.b)
	if event == "Victory" or event == "Start" or event == "Born" or event == "Final" then
		RS.Feed:FireAllClients("Spark", p, event)
	end
end
local function character(p, c)
	local function assign(v)
		if v:IsA("BasePart") then
			v.CollisionGroup = stage(if sessions[p] then sessions[p].d.index else 1)
		end
	end
	c.DescendantAdded:Connect(assign)
	for _, v in c:GetDescendants() do
		assign(v)
	end
	local h = c:WaitForChild("Humanoid", 10)
	if h then
		h.WalkSpeed = 22
		h.Died:Connect(function()
			local s = sessions[p]
			if s then
				s.b = nil
				send(p, s, "Update")
			end
		end)
	end
	if sessions[p] then
		dress(p, sessions[p])
	end
end
local function join(p)
	if loading[p] or sessions[p] or shutting then
		return
	end
	loading[p] = true
	p.CharacterAdded:Connect(function(c)
		character(p, c)
	end)
	p.CharacterAppearanceLoaded:Connect(function()
		if sessions[p] then
			dress(p, sessions[p])
		end
	end)
	if p.Character then
		task.spawn(character, p, p.Character)
	end
	local s = store.load(p)
	if not s then
		loading[p] = nil
		p:Kick("Could not safely open your school record. Please rejoin shortly.")
		return
	end
	if p.Parent ~= players or shutting then
		store.save(s, true)
		loading[p] = nil
		return
	end
	sessions[p] = s
	loading[p] = nil
	E.tick(s, now(), day())
	dress(p, s)
	send(p, s, "Update")
	task.spawn(function()
		local ok, policy = pcall(function()
			return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(p)
		end)
		s.eggs = (ok and policy.ArePaidRandomItemsRestricted == false)
			or (game:GetService("RunService"):IsStudio() and C.studioMemory)
	end)
	while sessions[p] == s do
		task.wait(48 + math.random(10))
		if sessions[p] == s and not s.leaving then
			if not store.save(s, false) then
				warn("Autosave failed", p.UserId)
			end
		end
	end
end
local function leave(p)
	local s = sessions[p]
	if not s or s.leaving then
		return
	end
	s.leaving = true
	if not store.save(s, true) then
		warn("Final save failed", p.UserId)
	end
	sessions[p] = nil
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(leave)
for _, p in players:GetPlayers() do
	task.spawn(join, p)
end
game:BindToClose(function()
	shutting = true
	for p in sessions do
		task.spawn(leave, p)
	end
	while next(sessions) or next(loading) do
		task.wait(0.1)
	end
end)
local function valid(x)
	return type(x) == "number" and x >= 0 and x < 1e12 and x % 1 == 0
end
RS.Action.OnServerEvent:Connect(function(p, a, x, y)
	local s = sessions[p]
	local t = now()
	if not s or s.leaving or t > s.expires - 10 then
		return
	end
	s.credit = math.min(24, (s.credit or 24) + (t - (s.at or t)) * 16)
	s.at = t
	if s.credit < 1 then
		return
	end
	s.credit -= 1
	if type(a) ~= "string" or #a > 16 or not valid(x) or not valid(y) then
		return
	end
	local r = root(p)
	local pos = if r then r.Position else Vector3.new(0, -100, 0)
	local z = C.zone(pos.X, pos.Y, pos.Z)
	local near = C.near(s.d.index, pos.X, pos.Y, pos.Z)
	if a == "Answer" and not near then
		return
	end
	if a == "Study" and (not r or not C.allowed(s.d.index, pos.X, pos.Y, pos.Z)) then
		return
	end
	local event, value = E.run(s, a, x, y, t, day(), z, near)
	send(p, s, event, value)
end)
task.spawn(function()
	while task.wait(0.1) do
		for p, s in sessions do
			if not s.leaving then
				if now() > s.expires - 10 then
					p:Kick("Save connection lost. Please rejoin.")
					continue
				end
				local r = root(p)
				if r then
					local pos = r.Position
					if not C.allowed(s.d.index, pos.X, pos.Y, pos.Z) then
						local i = math.min(s.d.index, #C.boards)
						r.AssemblyLinearVelocity = Vector3.zero
						p.Character:PivotTo(
							CFrame.new(0, 4, if s.d.index > #C.boards then C.boardZ(i) - 6 else C.boardZ(i) + 8)
						)
					elseif s.d.pending > 0 and not s.b then
						local h = p.Character:FindFirstChildOfClass("Humanoid")
						local paid, n = E.step(s, pos.X, pos.Y, pos.Z, h and h.FloorMaterial ~= Enum.Material.Air)
						if paid then
							send(p, s, paid, n)
						end
					end
				end
				local event, value = E.tick(s, now(), day())
				send(p, s, event, value)
			end
		end
	end
end)
task.spawn(function()
	local labels =
		{ peak = "PEAK IQ", lifetime = "TOTAL WINS", r = "REBIRTHS", correct = "CORRECT", best = "TOP BOARD" }
	while task.wait(4) do
		local list = {}
		for p, s in sessions do
			table.insert(list, { p.DisplayName, s.d })
			updateAvatar(p, s.d)
		end
		for k, title in labels do
			table.sort(list, function(a, b)
				return a[2][k] > b[2][k]
			end)
			local lines = { title, " " }
			for i, v in list do
				if i <= 10 then
					table.insert(lines, i .. "  " .. v[1] .. "   " .. C.f(v[2][k]))
				end
			end
			map[k].SurfaceGui.TextLabel.Text = table.concat(lines, "\n")
		end
	end
end)
