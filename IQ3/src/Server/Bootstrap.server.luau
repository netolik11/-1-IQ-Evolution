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
local university
local function relative(r,d)
	return r.Position - Vector3.new(C.offset(d),0,0)
end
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
		A.expression(p.Character, s.d.iq, true)
		A.outfit(p.Character, s.d.skin, s.d.university)
	end
end
local function updateAvatar(p, d)
	local kinds = {}
	for _, v in d.pets do
		if v.on then
			table.insert(kinds, C.petCode(v))
		end
	end
	for _, egg in C.allPassEggs do
		if C.has(d, egg.key) then table.insert(kinds, C.petCode(egg)) end
	end
	p:SetAttribute("Buddies", table.concat(kinds, ","))
	local count = 1
	for _ in d.badges do
		count += 1
	end
	p:SetAttribute("Rank", (if C.has(d, "VIP") then "VIP • " else "") .. C.titles[count])
end
local function send(p, s, event, value, clickId, zone)
	if not event then
		return
	end
	local d = s.d
	if p.Character then A.expression(p.Character, d.iq) end
	syncDoors(p, s)
	if event == "Return" or event == "Collected" or event == "Final" or event == "Born" then
		local c = p.Character
		if c and root(p) then
			c:PivotTo(CFrame.new(C.offset(d), 4, 4))
		end
	end
	if event == "Ceremony" then
		local r=root(p)
		r.AssemblyLinearVelocity=Vector3.zero
		local door=map.Dimension.Portal.Position
		p.Character:PivotTo(CFrame.new(door.X,4,door.Z+3.4))
	end
	if event == "Outfit" then
		dress(p, s)
	end
	if event == "Study" then
		RS.Feed:FireClient(p, event, value, d.iq, d.step, clickId, zone)
		return
	end
	updateAvatar(p, d)
	RS.Feed:FireClient(p, event, value, d, s.b)
	if event == "Victory" or event == "Start" or event == "Born" or event == "Final" then
		RS.Feed:FireAllClients("Spark", p, event)
	end
end
local passes = require(script.Parent.Economy.Passes)(
	C, game:GetService("MarketplaceService"), game:GetService("RunService"):IsStudio(), sessions, send
)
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
		if sessions[p].d.university then c:PivotTo(CFrame.new(C.universityX,4,4)) end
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
	p:SetAttribute("University",s.d.university==true)
	if s.d.university and root(p) then p.Character:PivotTo(CFrame.new(C.universityX,4,4)) end
	passes.start(p, s)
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
	if a == "Preview" then
		local passEggs = C.catalog(s.d).passEggs
		local key = if x == 1 then "VIP"
			elseif passEggs[x - 1] then passEggs[x - 1].key
			elseif C.zones[x] then C.zones[x][6]
			else nil
		if not key then return end
		passes.preview(p, s, key)
		return
	end
	local r = root(p)
	local pos = if r then relative(r,s.d) else Vector3.new(0, -100, 0)
	if a == "Report" then
		local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if not r or not h or h.Health<=0 then return end
		local distance=(r.Position-map.MsGreen.Jacket.Position).Magnitude
		local event,amount=E.report(s,pos,distance,h.FloorMaterial~=Enum.Material.Air,x==1)
		if event then
			send(p,s,event,amount)
		elseif C.canGraduate(s.d) then
			send(p,s,"Notice","Stand beside Ms. Green or on your VIP pad and try again.")
		end
		return
	end
	if a == "Skin" then
		local campus = if s.d.university then university else map
		local stand = campus and C.skins[x] and campus:FindFirstChild("Look" .. x)
		if not r or not stand or not C.atStand((r.Position - stand.Position).Magnitude) then
			send(p, s, "Notice", "Move closer to this scientist stand.")
			return
		end
	end
	local z = C.zone(pos.X, pos.Y, pos.Z)
	local near = C.near(s.d.index, pos.X, pos.Y, pos.Z)
	if a == "Answer" and not near then
		return
	end
	if a == "Study" and (not r or not C.allowed(s.d.index, pos.X, pos.Y, pos.Z)) then
		return
	end
	local event, value = E.run(s, a, x, y, t, day(), z, near)
	send(p, s, event, value, x, z)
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
					local pos = relative(r,s.d)
					if not C.allowed(s.d.index, pos.X, pos.Y, pos.Z) then
						local i = math.min(s.d.index, #C.boards)
						r.AssemblyLinearVelocity = Vector3.zero
						p.Character:PivotTo(
							CFrame.new(C.offset(s.d), 4, if s.d.index > #C.boards then C.boardZ(i) - 6 else C.boardZ(i) + 8)
						)
					elseif s.d.pending > 0 and not s.b and not C.canGraduate(s.d) then
						local h = p.Character:FindFirstChildOfClass("Humanoid")
						local paid, n = E.step(s, pos.X, pos.Y, pos.Z, h and h.FloorMaterial ~= Enum.Material.Air)
						if paid then
							send(p, s, paid, n)
						end
					end
				end
				local event, value = E.tick(s, now(), day())
				send(p, s, event, value)
				local zone
				if r and s.d.intro then
					local pos = relative(r,s.d)
					zone = C.zone(pos.X, pos.Y, pos.Z)
				end
				local tickEvent, amount = E.train(s, zone, now())
				if p:GetAttribute("StudyZone") ~= s.training then p:SetAttribute("StudyZone", s.training) end
				if tickEvent then send(p, s, tickEvent, amount, nil, zone) end
			end
		end
	end
end)
local function hex(c)
	return Color3.fromHex(c)
end

local function makeStroke(parent, colorHex, thickness, mode)
	local s = Instance.new("UIStroke")
	s.Color = hex(colorHex)
	s.Thickness = thickness
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local function makeBoardLabel(parent, x, y, w, h, size, colorHex, alignX, font)
	local l = Instance.new("TextLabel")
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.BackgroundTransparency = 1
	l.TextColor3 = hex(colorHex)
	l.Font = font or Enum.Font.GothamBold
	l.TextScaled = true
	l.TextTruncate = Enum.TextTruncate.AtEnd
	if alignX then
		l.TextXAlignment = alignX
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size
	cap.MinTextSize = 8
	cap.Parent = l
	makeStroke(l, "070D1F", 2.2, Enum.ApplyStrokeMode.Contextual)
	l.Parent = parent
	return l
end

local BOARD_META = {
	best = { title = "⭐  TOP BOARD", accent = "9A4DFF" },
	correct = { title = "✔  CORRECT", accent = "10B2C4" },
	r = { title = "⚡  REBIRTHS", accent = "2E8BFF" },
	lifetime = { title = "🏆  TOTAL WINS", accent = "FFCC29" },
	peak = { title = "🧠  PEAK IQ", accent = "FF428E" },
}

local MEDAL_STYLE = {
	{ bg = "28244E", stroke = "FFCC29", pill = "FFCC29", pillText = "070D1F", val = "FFCC29" },
	{ bg = "1F3266", stroke = "A8CEFF", pill = "A8CEFF", pillText = "070D1F", val = "7CE8FF" },
	{ bg = "242958", stroke = "FF9452", pill = "FF9452", pillText = "070D1F", val = "FFB078" },
}

local boardRows = {}
for k, meta in BOARD_META do
	local sg = map[k].SurfaceGui
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(500, 600)
	sg.LightInfluence = 0.12
	local legacy = sg:FindFirstChild("TextLabel")
	if legacy then
		legacy.Visible = false
	end

	local root = Instance.new("Frame")
	root.Name = "BoardRoot"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = hex("101B3B")
	root.BorderSizePixel = 0
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(182, 196, 230))
	bgGrad.Rotation = 90
	bgGrad.Parent = root
	root.Parent = sg

	local header = Instance.new("Frame")
	header.Position = UDim2.fromOffset(18, 16)
	header.Size = UDim2.fromOffset(464, 82)
	header.BackgroundColor3 = hex(meta.accent)
	header.BorderSizePixel = 0
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)
	makeStroke(header, "070D1F", 4)
	local hGrad = Instance.new("UIGradient")
	hGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(175, 188, 220))
	hGrad.Rotation = 90
	hGrad.Parent = header
	local gloss = Instance.new("Frame")
	gloss.Position = UDim2.fromOffset(6, 4)
	gloss.Size = UDim2.new(1, -12, 0, 26)
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.78
	gloss.BorderSizePixel = 0
	Instance.new("UICorner", gloss).CornerRadius = UDim.new(0, 12)
	gloss.Parent = header
	header.Parent = root

	local hTitle = makeBoardLabel(header, 16, 8, 432, 46, 36, "FFFFFF", Enum.TextXAlignment.Center, Enum.Font.FredokaOne)
	hTitle.Text = meta.title
	hTitle.ZIndex = 2
	local hSub = makeBoardLabel(header, 16, 54, 432, 22, 15, "E8F2FF", Enum.TextXAlignment.Center, Enum.Font.GothamBlack)
	hSub.Text = "🏫  SCHOOL HONOR ROLL  •  TOP 10"
	hSub.ZIndex = 2

	local rows = {}
	for i = 1, 10 do
		local medal = MEDAL_STYLE[i]
		local row = Instance.new("Frame")
		row.Position = UDim2.fromOffset(18, 110 + (i - 1) * 47)
		row.Size = UDim2.fromOffset(464, 42)
		row.BackgroundColor3 = hex(if medal then medal.bg elseif i % 2 == 0 then "15234E" else "1A2B5E")
		row.BorderSizePixel = 0
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 11)
		makeStroke(row, if medal then medal.stroke else "2F4888", if medal then 2.5 else 1.5)
		row.Name = "Rank"..i
		row.Parent = root

		local rankPill = Instance.new("Frame")
		rankPill.Position = UDim2.fromOffset(8, 6)
		rankPill.Size = UDim2.fromOffset(44, 30)
		rankPill.BackgroundColor3 = hex(if medal then medal.pill else "253B7A")
		rankPill.BorderSizePixel = 0
		Instance.new("UICorner", rankPill).CornerRadius = UDim.new(0, 8)
		rankPill.Parent = row
		local rankLbl = makeBoardLabel(
			rankPill,
			0,
			2,
			44,
			26,
			18,
			if medal then medal.pillText else "CEE0FF",
			Enum.TextXAlignment.Center,
			Enum.Font.FredokaOne
		)
		rankLbl.Text = "#" .. i
		if medal then
			rankLbl.TextStrokeTransparency = 1
			local st = rankLbl:FindFirstChildOfClass("UIStroke")
			if st then
				st:Destroy()
			end
		end

		local nameLbl = makeBoardLabel(row, 60, 4, 266, 34, 21, "FFFFFF", Enum.TextXAlignment.Left, Enum.Font.GothamBold)
		local valLbl = makeBoardLabel(
			row,
			330,
			4,
			122,
			34,
			23,
			if medal then medal.val else "FFFFFF",
			Enum.TextXAlignment.Right,
			Enum.Font.FredokaOne
		)
		nameLbl.Name, valLbl.Name = "PlayerName", "Score"
		rows[i] = {
			frame = row,
			name = nameLbl,
			val = valLbl,
			nameStroke = nameLbl:FindFirstChildOfClass("UIStroke"),
			valStroke = valLbl:FindFirstChildOfClass("UIStroke"),
		}
	end
	boardRows[k] = rows
end

-- Authentic handwritten classroom chalkboards on Board1..Board15 (preserving legacy TextLabel)
local DIFF_CHALK = { "9FFFD2", "9EE8FF", "FFE885", "DFB8FF", "FF9EC0" }

local function chalkStroke(parent, x, y, w, thickness, colorHex, rot, alpha)
	local line = Instance.new("Frame")
	line.Position = UDim2.fromOffset(x, y)
	line.Size = UDim2.fromOffset(w, thickness or 2.5)
	line.Rotation = rot or 0
	line.BackgroundColor3 = hex(colorHex or "F2FAF4")
	line.BackgroundTransparency = alpha or 0.25
	line.BorderSizePixel = 0
	Instance.new("UICorner", line).CornerRadius = UDim.new(0, 99)
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.72),
		NumberSequenceKeypoint.new(0.15, 0),
		NumberSequenceKeypoint.new(0.85, 0.06),
		NumberSequenceKeypoint.new(1, 0.75),
	})
	g.Parent = line
	line.Parent = parent
	return line
end

local function chalkLine(parent, x, y, w, h, size, colorHex, alignX, text, font, alpha)
	local f = font or Enum.Font.Kalam
	local a = alpha or 0.06
	-- Soft chalk dust ghost shadow when foreground text is bright
	if a < 0.35 then
		local ghost = Instance.new("TextLabel")
		ghost.Position = UDim2.fromOffset(x + 2, y + 1)
		ghost.Size = UDim2.fromOffset(w, h)
		ghost.BackgroundTransparency = 1
		ghost.TextColor3 = hex(colorHex or "F4FAF5")
		ghost.TextTransparency = 0.78
		ghost.Font = f
		ghost.TextScaled = true
		ghost.Text = text
		if alignX then
			ghost.TextXAlignment = alignX
		end
		local gCap = Instance.new("UITextSizeConstraint")
		gCap.MaxTextSize = size
		gCap.MinTextSize = 8
		gCap.Parent = ghost
		ghost.Parent = parent
	end

	local main = Instance.new("TextLabel")
	main.Position = UDim2.fromOffset(x, y)
	main.Size = UDim2.fromOffset(w, h)
	main.BackgroundTransparency = 1
	main.TextColor3 = hex(colorHex or "F4FAF5")
	main.TextTransparency = a
	main.TextStrokeColor3 = hex("DFF5EC")
	main.TextStrokeTransparency = if a < 0.35 then 0.9 else 1
	main.Font = f
	main.TextScaled = true
	main.Text = text
	if alignX then
		main.TextXAlignment = alignX
	end
	local mCap = Instance.new("UITextSizeConstraint")
	mCap.MaxTextSize = size
	mCap.MinTextSize = 8
	mCap.Parent = main
	main.Parent = parent
	return main
end

local BG_FORMULAS = {
	"y = k / x",
	"H2O  •  CO2",
	"y' = -a x^-2",
	"a^2 + b^2 = c^2",
	"(1 + x)^2",
	"E = m c^2",
	"sin(x) + cos(x)",
	"CH3-CH(OH)",
}

local function addChalkTexture(root, seed)
	local rng = Random.new(seed * 131 + 17)
	-- Circular & wide wiped-eraser chalk swirls
	for _ = 1, 7 do
		local smudge = Instance.new("Frame")
		smudge.Position = UDim2.fromOffset(rng:NextInteger(16, 490), rng:NextInteger(14, 210))
		smudge.Size = UDim2.fromOffset(rng:NextInteger(110, 230), rng:NextInteger(34, 78))
		smudge.Rotation = rng:NextInteger(-18, 18)
		smudge.BackgroundColor3 = hex("D8F5E9")
		smudge.BackgroundTransparency = rng:NextNumber(0.915, 0.955)
		smudge.BorderSizePixel = 0
		Instance.new("UICorner", smudge).CornerRadius = UDim.new(0, 99)
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.88),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.9),
		})
		g.Parent = smudge
		smudge.Parent = root
	end
	-- Fine chalk dust grain
	for _ = 1, 26 do
		local speck = Instance.new("Frame")
		speck.Position = UDim2.fromOffset(rng:NextInteger(12, 675), rng:NextInteger(12, 296))
		speck.Size = UDim2.fromOffset(rng:NextInteger(2, 5), rng:NextInteger(2, 3))
		speck.Rotation = rng:NextInteger(-40, 40)
		speck.BackgroundColor3 = hex("E8FAF2")
		speck.BackgroundTransparency = rng:NextNumber(0.65, 0.87)
		speck.BorderSizePixel = 0
		Instance.new("UICorner", speck).CornerRadius = UDim.new(0, 2)
		speck.Parent = root
	end
	-- Faint background watermark formulas like a real lived-in blackboard
	for fIdx = 1, 3 do
		local formula = BG_FORMULAS[((seed + fIdx * 2) % #BG_FORMULAS) + 1]
		local fx = rng:NextInteger(30, 480)
		local fy = rng:NextInteger(68, 245)
		local fLbl = chalkLine(root, fx, fy, 170, 28, 18, "DFF7EE", Enum.TextXAlignment.Left, formula, Enum.Font.IndieFlower, 0.81)
		fLbl.Rotation = rng:NextInteger(-6, 6)
	end
end

local function addStickyNote(root, x, y, rot, pinHex, text)
	local note = Instance.new("Frame")
	note.Position = UDim2.fromOffset(x, y)
	note.Size = UDim2.fromOffset(66, 58)
	note.Rotation = rot
	note.BackgroundColor3 = hex("F8FAFC")
	note.BorderSizePixel = 0
	Instance.new("UICorner", note).CornerRadius = UDim.new(0, 4)
	makeStroke(note, "0A241E", 1.5).Transparency = 0.4
	note.Parent = root

	-- Subtle ruled lines on the pinned note
	for l = 1, 3 do
		local line = Instance.new("Frame")
		line.Position = UDim2.fromOffset(8, 16 + (l - 1) * 12)
		line.Size = UDim2.fromOffset(50, 1)
		line.BackgroundColor3 = hex("BFD4EA")
		line.BorderSizePixel = 0
		line.Parent = note
	end

	local pin = Instance.new("Frame")
	pin.Position = UDim2.fromOffset(28, -4)
	pin.Size = UDim2.fromOffset(10, 10)
	pin.BackgroundColor3 = hex(pinHex)
	pin.BorderSizePixel = 0
	Instance.new("UICorner", pin).CornerRadius = UDim.new(0, 99)
	makeStroke(pin, "070D1F", 1.2)
	pin.Parent = note

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(4, 14)
	lbl.Size = UDim2.fromOffset(58, 38)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = hex("1B2A4A")
	lbl.Font = Enum.Font.IndieFlower
	lbl.TextScaled = true
	lbl.Text = text
	lbl.Parent = note
end

local function drawDoodle(root, kind, x, y, colorHex)
	local box = Instance.new("Frame")
	box.Position = UDim2.fromOffset(x, y)
	box.Size = UDim2.fromOffset(96, 86)
	box.BackgroundTransparency = 1
	box.Parent = root

	if kind == 1 then
		-- Tic-Tac-Toe grid with X & O
		chalkStroke(box, 10, 26, 62, 2, colorHex, -1, 0.3)
		chalkStroke(box, 10, 48, 62, 2, colorHex, 1, 0.3)
		chalkStroke(box, 3, 36, 56, 2, colorHex, 89, 0.3)
		chalkStroke(box, 23, 36, 56, 2, colorHex, 91, 0.3)
		chalkLine(box, 11, 5, 20, 22, 18, "FF9EC0", Enum.TextXAlignment.Center, "X", Enum.Font.IndieFlower)
		chalkLine(box, 31, 26, 20, 22, 18, "9EE8FF", Enum.TextXAlignment.Center, "O", Enum.Font.IndieFlower)
		chalkLine(box, 51, 48, 20, 22, 18, "FF9EC0", Enum.TextXAlignment.Center, "X", Enum.Font.IndieFlower)
	elseif kind == 2 then
		-- Sunny yellow chalk Sun with dashed rays (from Image 2)
		local sun = Instance.new("Frame")
		sun.Position = UDim2.fromOffset(29, 23)
		sun.Size = UDim2.fromOffset(30, 30)
		sun.BackgroundColor3 = hex("FFE44D")
		sun.BackgroundTransparency = 0.12
		sun.BorderSizePixel = 0
		Instance.new("UICorner", sun).CornerRadius = UDim.new(0, 99)
		sun.Parent = box
		for r = 0, 7 do
			local ang = math.rad(r * 45)
			chalkStroke(box, 42 + math.cos(ang) * 23 - 5, 37 + math.sin(ang) * 23, 10, 2.5, "FFE44D", r * 45, 0.18)
		end
	elseif kind == 3 then
		-- Geometry triangle with A, B, C, D vertices & dashed altitude (from Image 3)
		chalkStroke(box, 14, 56, 60, 2, "F4FAF5", 0, 0.25)
		chalkStroke(box, 6, 36, 40, 2, "F4FAF5", 66, 0.25)
		chalkStroke(box, 32, 36, 44, 2, "F4FAF5", -54, 0.25)
		chalkStroke(box, 20, 36, 38, 1.5, "9EE8FF", 90, 0.45)
		chalkLine(box, 26, 2, 22, 18, 14, "FFE885", Enum.TextXAlignment.Center, "A", Enum.Font.IndieFlower)
		chalkLine(box, 2, 56, 20, 18, 14, "FFE885", Enum.TextXAlignment.Center, "B", Enum.Font.IndieFlower)
		chalkLine(box, 72, 56, 20, 18, 14, "FFE885", Enum.TextXAlignment.Center, "C", Enum.Font.IndieFlower)
	elseif kind == 4 then
		-- Coordinate graph y = k/x with curve (from Image 3)
		chalkStroke(box, 14, 62, 66, 2, "F4FAF5", 0, 0.28)
		chalkStroke(box, -8, 38, 52, 2, "F4FAF5", 90, 0.28)
		chalkStroke(box, 20, 28, 24, 2, "9FFFD2", 62, 0.25)
		chalkStroke(box, 38, 46, 28, 2, "9FFFD2", 24, 0.25)
		chalkLine(box, 38, 10, 44, 20, 14, "FFE885", Enum.TextXAlignment.Center, "(k>0)", Enum.Font.IndieFlower)
		chalkLine(box, 8, 6, 18, 18, 14, "F4FAF5", Enum.TextXAlignment.Center, "y", Enum.Font.IndieFlower)
	elseif kind == 5 then
		-- Chemistry ball-and-stick molecule (from Image 3)
		chalkStroke(box, 26, 38, 28, 2, "F4FAF5", -25, 0.3)
		chalkStroke(box, 44, 46, 28, 2, "F4FAF5", 25, 0.3)
		for _, pt in { { 20, 38 }, { 45, 24 }, { 68, 44 }, { 44, 56 } } do
			local atom = Instance.new("Frame")
			atom.Position = UDim2.fromOffset(pt[1], pt[2])
			atom.Size = UDim2.fromOffset(10, 10)
			atom.BackgroundTransparency = 1
			Instance.new("UICorner", atom).CornerRadius = UDim.new(0, 99)
			makeStroke(atom, "9EE8FF", 2).Transparency = 0.22
			atom.Parent = box
		end
		chalkLine(box, 12, 60, 70, 20, 14, "9FFFD2", Enum.TextXAlignment.Center, "H2O", Enum.Font.IndieFlower)
	elseif kind == 6 then
		-- Paper airplane + dashed flight trail
		chalkLine(box, 50, 12, 34, 32, 26, "FFF6D6", Enum.TextXAlignment.Center, "✈", Enum.Font.IndieFlower)
		for dIdx = 1, 4 do
			chalkStroke(box, 8 + (dIdx - 1) * 11, 42 - dIdx * 4, 7, 2, "FFF6D6", -20, 0.35)
		end
	else
		-- Chalk Star, Music notes & Pi
		chalkLine(box, 10, 12, 34, 34, 28, "FFE885", Enum.TextXAlignment.Center, "★", Enum.Font.IndieFlower)
		chalkLine(box, 44, 34, 38, 30, 22, "9EE8FF", Enum.TextXAlignment.Center, "♪ ♫", Enum.Font.IndieFlower)
		chalkLine(box, 12, 54, 56, 22, 16, "FF9EC0", Enum.TextXAlignment.Left, "π≈3.14", Enum.Font.IndieFlower)
	end
end

for i, row in C.boards do
	local board = map:FindFirstChild("Board" .. i)
	local face = board and board:FindFirstChild("Face")
	local sg = face and face:FindFirstChildOfClass("SurfaceGui")
	if sg then
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(690, 330)
		sg.LightInfluence = 0.14
		local legacy = sg:FindFirstChild("TextLabel")
		if legacy then
			legacy.Visible = false
		end

		local chalkRoot = Instance.new("Frame")
		chalkRoot.Name = "ChalkboardRoot"
		chalkRoot.Size = UDim2.fromScale(1, 1)
		chalkRoot.BackgroundColor3 = hex("134834")
		chalkRoot.BorderSizePixel = 0
		local cg = Instance.new("UIGradient")
		cg.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(192, 222, 210))
		cg.Rotation = 90
		cg.Parent = chalkRoot
		chalkRoot.Parent = sg

		-- Chalk dust smudges, flecks & faint background math watermark
		addChalkTexture(chalkRoot, i)

		-- Hand-drawn sketchy chalk edge highlight
		chalkStroke(chalkRoot, 14, 10, 662, 2, "CBEFE2", 0.15, 0.62)

		-- Pinned paper sticky note on top-right corner (from Image 3)
		local noteTexts = { "15s\nQuiz!", "Good\nluck!", "A+\nGoal!", "Show\nwork!" }
		addStickyNote(chalkRoot, 594, 16, if i % 2 == 0 then 6 else -5, if i % 2 == 0 then "FF4268" else "FFCC29", noteTexts[((i - 1) % #noteTexts) + 1])

		-- Random school doodles in left & right open margins
		drawDoodle(chalkRoot, ((i * 3) % 7) + 1, 18, 122, "DDF7EE")
		drawDoodle(chalkRoot, ((i * 5 + 2) % 7) + 1, 574, 128, "DDF7EE")

		-- Top header: chalk-circled stage number + handwritten subject + difficulty note
		local circle = Instance.new("Frame")
		circle.Position = UDim2.fromOffset(22, 20)
		circle.Size = UDim2.fromOffset(58, 44)
		circle.Rotation = -4
		circle.BackgroundTransparency = 1
		Instance.new("UICorner", circle).CornerRadius = UDim.new(0, 99)
		makeStroke(circle, "FFE885", 2.5).Transparency = 0.2
		circle.Parent = chalkRoot
		chalkLine(circle, 0, 2, 58, 40, 28, "FFE885", Enum.TextXAlignment.Center, string.format("%02d", i), Enum.Font.IndieFlower)

		local subject = C.subjects[i] or "Math"
		chalkLine(chalkRoot, 92, 14, 340, 50, 42, "F6FCF7", Enum.TextXAlignment.Left, subject, Enum.Font.Kalam)
		-- Sketchy colorful chalk underlines beneath subject
		chalkStroke(chalkRoot, 92, 66, 260, 3, if i == 1 then "FF9EC0" else "FFE885", -0.7, 0.22)
		chalkStroke(chalkRoot, 104, 71, 210, 2, "9EE8FF", 0.5, 0.45)

		local diffTier = row[3]
		local diffColor = DIFF_CHALK[diffTier] or "FFFFFF"
		chalkLine(
			chalkRoot,
			410,
			22,
			168,
			38,
			24,
			diffColor,
			Enum.TextXAlignment.Right,
			(C.levels[diffTier] or "Beginner"),
			Enum.Font.IndieFlower
		)

		-- Clean, uncluttered center chalk info (HP, IQ, Wins) in natural handwritten chalk
		chalkLine(chalkRoot, 132, 104, 426, 68, 58, "FF9EC0", Enum.TextXAlignment.Center, C.f(row[1]) .. " HP", Enum.Font.PatrickHand)
		chalkStroke(chalkRoot, 232, 173, 226, 2.5, "FF9EC0", 0.6, 0.35)

		chalkLine(
			chalkRoot,
			124,
			192,
			210,
			50,
			36,
			"9EE8FF",
			Enum.TextXAlignment.Right,
			C.f(math.ceil(row[1] / 4)) .. " IQ",
			Enum.Font.Kalam
		)
		chalkLine(chalkRoot, 336, 196, 32, 42, 30, "E4F7EE", Enum.TextXAlignment.Center, "/", Enum.Font.IndieFlower)
		chalkLine(
			chalkRoot,
			368,
			192,
			204,
			50,
			36,
			"FFE885",
			Enum.TextXAlignment.Left,
			"+" .. C.f(row[2]) .. " Wins",
			Enum.Font.Kalam
		)

		-- Chalk prompt cleanly above the wooden shelf
		chalkLine(chalkRoot, 190, 268, 310, 28, 20, "CBEFE2", Enum.TextXAlignment.Center, "Walk up to start", Enum.Font.IndieFlower)

		-- Warm wooden chalk shelf along bottom edge with white chalk stick & yellow sponge (from Image 3)
		local shelf = Instance.new("Frame")
		shelf.Position = UDim2.fromOffset(0, 306)
		shelf.Size = UDim2.new(1, 0, 0, 24)
		shelf.BackgroundColor3 = hex("C98C4E")
		shelf.BorderSizePixel = 0
		local sGrad = Instance.new("UIGradient")
		sGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(168, 114, 64))
		sGrad.Rotation = 90
		sGrad.Parent = shelf
		shelf.Parent = chalkRoot

		local shelfTop = Instance.new("Frame")
		shelfTop.Size = UDim2.new(1, 0, 0, 3)
		shelfTop.BackgroundColor3 = hex("E8B880")
		shelfTop.BorderSizePixel = 0
		shelfTop.Parent = shelf

		local chalkStick = Instance.new("Frame")
		chalkStick.Position = UDim2.fromOffset(536, 297)
		chalkStick.Size = UDim2.fromOffset(22, 8)
		chalkStick.Rotation = -10
		chalkStick.BackgroundColor3 = hex("F8FAF7")
		chalkStick.BorderSizePixel = 0
		Instance.new("UICorner", chalkStick).CornerRadius = UDim.new(0, 3)
		chalkStick.Parent = chalkRoot

		local sponge = Instance.new("Frame")
		sponge.Position = UDim2.fromOffset(572, 287)
		sponge.Size = UDim2.fromOffset(56, 20)
		sponge.BackgroundColor3 = hex("F6B73C")
		sponge.BorderSizePixel = 0
		Instance.new("UICorner", sponge).CornerRadius = UDim.new(0, 6)
		makeStroke(sponge, "9A5F12", 1.5)
		sponge.Parent = chalkRoot
	end
end

university = require(script.Parent.World.University)(map,C,A)
local function bindPortal(campus, returning)
	local door = campus.Dimension.Portal
	local function travel(player,walk)
		local s = sessions[player]
		local r = root(player)
		if not s or s.leaving or not r or (s.d.university==true) ~= returning then return end
		if now() < (s.portalTime or 0) or now() > s.expires-10 then return end
		local delta = door.CFrame:PointToObjectSpace(r.Position)
		if delta.Magnitude > 18 or (walk and (math.abs(delta.X)>5 or math.abs(delta.Z)>2.2)) then return end
		if not returning and not C.canEnterUniversity(s.d) then
			if now() >= (s.portalNoticeAt or 0) then
				s.portalNoticeAt = now() + 1.5
				send(player,s,"Notice",string.format("Beat all exams first (%d / %d)!", s.d.best or 0, #C.boards))
			end
			return
		end
		local ok, reason = E.travel(s)
		if not ok then
			if reason and now() >= (s.portalNoticeAt or 0) then
				s.portalNoticeAt = now() + 1.5
				send(player,s,"Notice",reason)
			end
			return
		end
		s.portalTime = now()+1.5
		player:SetAttribute("University",s.d.university)
		player:SetAttribute("StudyZone",nil)
		r.AssemblyLinearVelocity = Vector3.zero
		player.Character:PivotTo(if s.d.university then CFrame.new(C.universityX,4,-14) else CFrame.new(21,4,-16))
		dress(player,s)
		send(player,s,"Campus")
	end
	door.ProximityPrompt.Triggered:Connect(function(p) travel(p,false) end)
	-- The school exit always waits for the player's explicit Enter prompt.
	if not returning then
		door.CanTouch=false
		return
	end
	door.CanTouch = true
	door.CanCollide = false
	door.Touched:Connect(function(hit)
		local p = hit.Parent and players:GetPlayerFromCharacter(hit.Parent)
		if p then travel(p,true) end
	end)
end
bindPortal(map,false)
bindPortal(university,true)

local function refreshBoards()
	local list = {}
	for p, s in sessions do
		table.insert(list, { p.DisplayName, s.d })
		updateAvatar(p, s.d)
	end
	for k in BOARD_META do
		table.sort(list, function(a, b)
			return a[2][k] > b[2][k]
		end)
		for i, row in boardRows[k] do
			local entry = list[i]
			if entry then
				row.frame.BackgroundTransparency = 0
				row.name.TextTransparency = 0
				row.val.TextTransparency = 0
				if row.nameStroke then
					row.nameStroke.Transparency = 0
				end
				if row.valStroke then
					row.valStroke.Transparency = 0
				end
				row.name.Text = entry[1]
				row.val.Text = C.f(entry[2][k])
			else
				row.frame.BackgroundTransparency = 0.55
				row.name.TextTransparency = 0.65
				row.val.TextTransparency = 0.65
				if row.nameStroke then
					row.nameStroke.Transparency = 0.75
				end
				if row.valStroke then
					row.valStroke.Transparency = 0.75
				end
				row.name.Text = "—"
				row.val.Text = ""
			end
			local mirror = row.mirror or university[k].SurfaceGui:FindFirstChild(row.frame.Name,true)
			row.mirror = mirror
			if mirror then
				mirror.BackgroundTransparency = row.frame.BackgroundTransparency
				for _,label in {row.name,row.val} do
					local clone = mirror[label.Name]
					clone.Text,clone.TextTransparency = label.Text,label.TextTransparency
					local stroke = clone:FindFirstChildOfClass("UIStroke")
					if stroke then stroke.Transparency = if entry then 0 else .75 end
				end
			end
		end
	end
end

task.spawn(function()
	refreshBoards()
	while task.wait(3) do
		refreshBoards()
	end
end)
