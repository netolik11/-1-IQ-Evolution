local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local P = game.Players.LocalPlayer
local shared = RS:WaitForChild("Shared")
shared:WaitForChild("Config")
shared:WaitForChild("Assets"):WaitForChild("Art")
RS:WaitForChild("Action")
RS:WaitForChild("Feed")
local U = require(script.Parent.UI.UI)
local C = require(RS.Shared.Config)
local Art = require(RS.Shared.Assets.Art)
local X = require(script.Parent.Effects.Effects)
local M = require(script.Parent.UI.Menus)
local Intro = require(script.Parent.Effects.Intro)
local map = workspace:WaitForChild("Map")
local L, B, F = U.label, U.button, U.frame
local f = C.f
local d, b, zone, near, stop, first
local starting = true
local function send(a, x, y)
	RS.Action:FireServer(a, x or 0, y or 0)
end
local hud = F(U.gui, 0, 0, 1, 1)
hud.BackgroundTransparency = 1
hud.Size = UDim2.fromScale(1, 1)
hud.Visible = false
local function anchor(x, y, ax, ay, w, h)
	local o = F(hud, 0, 0, w, h)
	o.Position = UDim2.fromScale(x, y)
	o.AnchorPoint = Vector2.new(ax, ay)
	Instance.new("UIScale", o)
	return o
end
local score = anchor(0.5, 0.01, 0.5, 0, 220, 73)
local iq = L(score, "", 4, 2, 212, 40, 32, "6CE9FF")
local gain = L(score, "", 5, 43, 210, 24, 18)
local balance = anchor(0.99, 0.01, 1, 0, 154, 73)
local wins = L(balance, "", 2, 3, 150, 34, 23, "FFCF5C")
local reb = L(balance, "", 2, 39, 150, 26, 18, "D1A6FF")
local rail = anchor(0.012, 0.43, 0, 0.5, 123, 339)
rail.BackgroundTransparency = 1
local footer = anchor(0.5, 0.98, 0.5, 1, 362, 112)
footer.BackgroundTransparency = 1
local info = F(footer, 0, 0, 362, 48)
local goal = L(info, "", 4, 0, 354, 41, 17)
local progress = F(info, 5, 41, 1, 5, "69FFD7")
local function resize()
	local v = U.gui.AbsoluteSize
	local scale = math.min(1, v.X / 560, v.Y / 450)
	score.UIScale.Scale = scale
	balance.UIScale.Scale = scale
	rail.UIScale.Scale = math.min(1, v.X / 490, v.Y / 575)
	rail.Position = UDim2.fromScale(0.012, if UIS.TouchEnabled then 0.34 else 0.43)
	footer.UIScale.Scale = math.min(1, v.Y / 388, v.X / 598)
end
U.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function replay()
	U.close()
	hud.Visible = false
	stop = Intro(function()
		stop = nil
		starting = false
		send("Intro")
		hud.Visible = true
	end)
end
local function menu(name, selection)
	if d and not starting and not stop and not b then
		M.show(name, d, send, replay, false, selection)
	end
end
local buttons = {}
for i, name in { "Skins", "Pets", "Eggs", "Rebirth", "Rewards", "Settings" } do
	buttons[i] = B(
		rail,
		name,
		0,
		(i - 1) * 56,
		123,
		49,
		({ U.pink, U.gold, U.blue, U.purple, U.green, "4C6088" })[i],
		function()
			menu(name)
		end
	)
end
local function ready()
	local i = d.index
	local v = C.board(d)
	local p = U.open("Prepare", "Board " .. i .. "   •   " .. (C.subjects[i] or "Math"))
	L(
		p,
		if d.iq == 0
			then "Study first to gain IQ!"
			elseif d.iq < v[1] / 4 then "Low IQ  •  Harder questions!  Aim for " .. f(v[1] / 4) .. " IQ."
			else "Each correct answer deals your IQ in damage.",
		18,
		74,
		564,
		51,
		24
	)
	L(p, f(d.iq) .. " IQ     /     " .. f(v[1]) .. " HP     /     +" .. v[2] .. " Wins", 16, 134, 568, 58, 29, "77F4E5")
	L(
		p,
		"Correct answers needed   " .. C.hits(v[1], d.iq) .. "    •    " .. C.duration .. "s total",
		16,
		198,
		568,
		43,
		22
	)
	if d.index == 1 and d.best == #C.boards then
		B(
			p,
			if d.scale == 1 then "Try Honors" else "Honors ×" .. f(d.scale) .. " HP  /  Switch to normal",
			96,
			232,
			408,
			40,
			U.purple,
			function()
				send("Honors")
			end
		)
	end
	U.focus(B(p, "Start exam", 46, 277, 245, 73, U.green, function()
		U.close()
		send("Start", i)
	end))
	B(p, "Close", 309, 277, 245, 73, U.blue, U.close)
end
local lastRoute = ""
local function route()
	local key = d.index .. "/" .. d.pending
	if key == lastRoute then
		return
	end
	lastRoute = key
	for i in C.boards do
		local passed = i < d.index
		local board = map:WaitForChild("Board" .. i)
		local gate = map:WaitForChild("Gate" .. i)
		gate.LocalTransparencyModifier = if passed then 1 else 0
		for _, v in board:GetDescendants() do
			if v:IsA("BasePart") then
				v.LocalTransparencyModifier = if passed then 1 else 0
			elseif v:IsA("LayerCollector") then
				v.Enabled = not passed
			end
		end
		local pad = map:WaitForChild("Cash" .. i)
		local active = i == d.index - 1 and d.pending > 0
		pad.Color = Color3.fromHex(if active then "FFBA1D" else "98B4C8")
		pad.SurfaceGui.Enabled = active
		pad.SurfaceGui.TextLabel.Text = "+" .. d.pending .. " WINS"
		local badge = pad:FindFirstChild("BillboardGui")
		if active and not badge then
			badge = Art.text(pad, "+" .. d.pending .. " WINS", 156, 46, 3.2).Parent
			badge.MaxDistance = 56
			badge.TextLabel.TextColor3 = Color3.fromHex("FFDA54")
		elseif not active and badge then
			badge:Destroy()
		end
	end
end
local function timeout(hp)
	local p = U.open("Result", "TIME'S UP    •    " .. f(hp) .. " HP left")
	L(p, "Retry the same question or train for more damage.", 20, 82, 560, 66, 24)
	L(
		p,
		if d.pending > 0 then "Your +" .. d.pending .. " Wins platform is still open." else "Your progress is safe.",
		24,
		160,
		552,
		58,
		22,
		"FFDB69"
	)
	U.focus(B(p, "Retry", 21, 265, 266, 81, U.blue, function()
		U.close()
		if near then
			ready()
		else
			U.toast("Walk up to the gate")
		end
	end))
	B(p, if d.pending > 0 then "Find platform" else "Back to study", 305, 265, 274, 81, U.green, function()
		U.close()
		if d.pending == 0 then
			send("Exit")
		end
	end)
end
local function context()
	if starting or not d or U.mode or stop then
		return
	end
	if near then
		ready()
	else
		send("Study")
	end
end
local function study()
	if d and not starting and not stop and not U.mode then
		send("Study")
	end
end
local main = B(footer, "Study", 28, 55, 306, 55, U.green, context)
local tip = L(hud, "Y   •   Menu", 10, 0, 105, 26, 15)
tip.Position = UDim2.fromScale(0.015, 0.02)
tip.Visible = UIS.GamepadEnabled
tip.TextStrokeTransparency = 0.2
local bank = anchor(0.99, 0.01, 1, 0, 154, 41)
local held = L(bank, "", 4, 2, 146, 37, 19, "FFDD63")
local path = anchor(0.015, 0.012, 0, 0, 175, 60)
local grade = L(path, "", 5, 3, 165, 31, 19)
local ticks = {}
for i = 1, #C.boards do
	ticks[i] = F(path, 6 + (i - 1) * 11, 40, 8, 10, "50658A")
end
for _, frame in { path, score, balance, info, bank } do
	U.edge(frame, if frame == balance or frame == bank then "FFCE50" else "58D9FF")
end
iq.Font = Enum.Font.FredokaOne
tip.Position = UDim2.fromScale(0.016, 0.12)
local guided = Instance.new("Highlight")
guided.FillTransparency = 0.66
guided.FillColor = Color3.fromHex("FFF484")
guided.OutlineColor = Color3.fromHex("FFFFFF")
guided.Parent = workspace
local arrow = Instance.new("BillboardGui")
arrow.Size = UDim2.fromOffset(60, 55)
arrow.AlwaysOnTop = true
arrow.Parent = U.gui
L(arrow, "▼", 0, 0, 60, 55, 48, "FFD044").TextStrokeTransparency = 0.05
local beam = Instance.new("Beam")
beam.FaceCamera = true
beam.Width0 = 0.24
beam.Width1 = 0.58
beam.Color = ColorSequence.new(Color3.fromHex("FFFF76"))
beam.Parent = workspace
local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
beam.Attachment0 = a0
beam.Attachment1 = a1
local portalInside = false
local function refresh()
	if not d then
		return
	end
	local c = P.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	local pos = r.Position
	local portal = map:FindFirstChild("Rebirth")
	if portal and not starting and not stop then
		local inside = (pos - portal.Position).Magnitude <= 4.5
		if inside and not portalInside and not U.mode and not b then
			menu("Rebirth")
		end
		portalInside = inside
	end
	zone = C.zone(pos.X, pos.Y, pos.Z)
	local v = zone and C.zones[zone]
	local locked = v and d.r < v[2]
	near = C.near(d.index, pos.X, pos.Y, pos.Z)
	local target
	local text = "Reach " .. (if C.needs[d.r + 1] then f(C.needs[d.r + 1]) .. " IQ for Rebirth" else "the final board")
	if d.pending > 0 then
		target = map:FindFirstChild("Cash" .. (d.index - 1))
		text = if d.index > #C.boards
			then "Meet your teacher at school!  ★  +" .. d.pending
			else "Straight ahead  •  Gold pad to claim +" .. d.pending
	elseif d.step <= 2 and d.iq < 5 then
		text = "Tap anywhere   •   " .. f(d.iq) .. " / 5 IQ   •   Book zone ×2"
		target = map:FindFirstChild("Zone1")
	elseif d.step < 5 then
		text = "Let's test your brain!   •   Board 1"
		target = map:FindFirstChild("Board1")
	elseif d.step == 6 then
		text = if d.wins >= 5
			then "Open Skins for your first upgrade!"
			else "Earn 5 Wins for Skins   •   " .. C.eggs[1][2] .. " for Eggs"
		target = map:FindFirstChild("Skins")
	end
	goal.Text = text
	progress.Size = UDim2.fromOffset(
		352
			* math.min(
				1,
				if d.step <= 2 then d.iq / 5 elseif d.step == 6 then d.wins / 5 else d.iq / (C.needs[d.r + 1] or 1)
			),
		5
	)
	if starting or stop or U.mode then
		target = nil
	end
	guided.Adornee = target
	guided.Enabled = target ~= nil
	local part = target and (if target:IsA("Model") then target:FindFirstChild("Face") else target)
	arrow.Enabled = part ~= nil
	beam.Enabled = part ~= nil
	if part then
		arrow.Adornee = part
		arrow.StudsOffsetWorldSpace = Vector3.new(0, 8 + math.sin(os.clock() * 4) * 0.55, 0)
		if a0.Parent ~= r then
			a0 = Instance.new("Attachment", r)
			beam.Attachment0 = a0
		end
		a1.Parent = part
	end
	iq.Text = f(d.iq) .. " IQ"
	gain.Text = "+" .. f(C.gain(d, zone)) .. " IQ / click"
	wins.Text = f(d.wins) .. " Wins"
	reb.Text = d.r .. " Rebirths"
	main.Visible = true
	main.Caption.Text = if near
		then "Board " .. d.index .. "   [E / X]"
		else "STUDY   ×" .. C.multiplier(d, zone) .. "   [E / X]"
	main.BackgroundColor3 = Color3.fromHex(if near then U.blue else U.green)
	if locked then
		goal.Text = "Base gain   •   Bonus unlocks at " .. v[2] .. " Rebirths"
	end
	bank.Visible = d.pending > 0
	held.Text = "+" .. d.pending .. " unclaimed"
	path.UIScale.Scale = balance.UIScale.Scale
	grade.Text = if d.index > #C.boards then "★  GRADUATE" else "EXAM   " .. d.index .. " / " .. #C.boards
	for i, tickBar in ticks do
		tickBar.BackgroundColor3 =
			Color3.fromHex(if i < d.index then "53F4B6" elseif i == d.index then "FFD456" else "50658A")
	end
	bank.UIScale.Scale = balance.UIScale.Scale
	bank.Position = UDim2.new(0.99, 0, 0.01, 76 * balance.UIScale.Scale)
end
local clockLabel, bar, hpLabel, problem, choices, busy
local function answer(i)
	if not b or busy or U.mode ~= "Exam" then
		return
	end
	busy = true
	send("Answer", b.id, i)
	choices[i].BackgroundColor3 = Color3.fromHex("FFB336")
	local id = b.id
	task.delay(0.9, function()
		if b and b.id == id then
			busy = false
		end
	end)
end
local function question()
	if not b then
		return
	end
	busy = false
	problem.Parent.Title.Text = string.format("%02d   /   %s   •   Level %d", b.index, b.subject, b.level)
	problem.Text = b.text .. (if b.text:find("?", 1, true) then "" else "  ?")
	for i, v in b.options do
		choices[i].Caption.Text = tostring(v)
		choices[i].BackgroundColor3 = Color3.fromHex(({ "266CCC", "7E4BD4", "107F91", "B34C7D" })[i])
		choices[i].Caption.UITextSizeConstraint.MaxTextSize = 34
	end
	U.focus(choices[1])
end
local function health()
	local max = C.board(d)[1]
	hpLabel.Text = f(b.hp) .. " / " .. f(max) .. " HP"
	U.tween(bar, 0.14, { Size = UDim2.fromOffset(548 * b.hp / max, 29) })
end
local function exam()
	local p = U.open("Exam", "Board " .. b.index .. "   •   " .. (C.subjects[b.index] or "Math"), function()
		send("Exit")
		U.close()
	end)
	local track = F(p, 26, 59, 548, 29, "344472")
	bar = F(track, 0, 0, 548, 29, U.green)
	hpLabel = L(track, "", 0, 0, 548, 29, 18)
	hpLabel.TextStrokeTransparency = 0.3
	problem = L(p, "", 16, 98, 568, 63, 39)
	choices = {}
	for i = 1, 4 do
		choices[i] = B(p, "", 24 + (i - 1) % 2 * 280, 171 + math.floor((i - 1) / 2) * 78, 270, 69, U.blue, function()
			answer(i)
		end)
	end
	clockLabel = L(p, "", 15, 326, 130, 44, 28)
	L(p, f(d.iq) .. " damage    •    " .. d.pending .. " pending Wins", 148, 326, 430, 44, 20)
	health()
	question()
end
RS.Feed.OnClientEvent:Connect(function(event, value, data, fight)
	if event == "Spark" then
		X.spark(value, data)
		return
	end
	if event == "Study" then
		if d then
			d.iq = data
			d.step = fight
			X.study(zone, value)
			if not U.settings.Reduced then
				iq.Rotation = -4
				U.tween(iq, 0.14, { Rotation = 0 })
			end
			iq.Text = f(data) .. " IQ"
		end
		return
	end
	local prev = b
	d = data
	b = fight
	U.settings = d.settings
	route()
	if not first then
		first = true
		if not d.intro then
			task.spawn(function()
				if not P.Character then
					P.CharacterAdded:Wait()
				end
				P.Character:WaitForChild("HumanoidRootPart", 8)
				local deadline = os.clock() + 3
				while not P:HasAppearanceLoaded() and os.clock() < deadline do
					task.wait(0.1)
				end
				task.wait(0.15)
				replay()
			end)
		else
			starting = false
			hud.Visible = true
		end
	end
	for i, v in C.zones do
		local pad = map:FindFirstChild("Zone" .. i)
		if pad then
			pad.Color = Color3.fromHex(if v[2] > d.r then "45496B" else Art.colors[i])
		end
	end
	refresh()
	if event == "Difficulty" then
		ready()
	elseif event == "Start" then
		U.cue("start")
		exam()
	elseif event == "Hit" or event == "Miss" then
		if not prev or U.mode ~= "Exam" then
			return
		end
		local hit = event == "Hit"
		if hit then
			X.hit(b.index, false)
			U.float("−" .. f(value) .. " HP", "72FFBD")
			health()
		else
			problem.Text = "Correct answer   " .. value
		end
		U.cue(if hit then "correct" else "mistake")
		for _, o in choices do
			if o.BackgroundColor3 == Color3.fromHex("FFB336") then
				o.BackgroundColor3 = Color3.fromHex(if hit then U.green else U.red)
			end
		end
		local id = b.id
		task.delay(if hit then 0.19 else 0.86, function()
			if b and b.id == id and U.mode == "Exam" then
				question()
			end
		end)
	elseif event == "Victory" then
		X.hit(value, true)
		U.float("−" .. f(d.iq) .. " HP", "72FFBD")
		U.close()
		U.cue("open")
		U.burst(if value % 5 == 0 then 45 else 20)
		U.toast(
			if d.index > #C.boards
				then "A+   •   Return to your teacher!"
				else "Gate open!   ↑ Next exam    → +" .. d.pending .. " Wins",
			U.green
		)
	elseif event == "Timeout" then
		U.cue("fail")
		timeout(value)
	elseif event == "Hatched" then
		M.hatch(value)
	elseif event == "Collected" or event == "Final" or event == "Born" then
		U.close()
		U.burst(36)
		U.cue(if event == "Final" then "graduation" else "cash")
		if event == "Final" then
			local panel = U.open("Diploma", "★   ELEMENTARY SCHOOL   ★")
			local teacher = Art.teacher(nil, CFrame.Angles(0, math.pi, 0))
			U.viewport(panel, teacher, 24, 67, 176, 210)
			L(panel, "A+", 205, 62, 372, 88, 82, "72FFD8")
			L(panel, "Ms. Green: You did it! You passed every exam.", 216, 149, 360, 68, 22)
			L(panel, "+" .. value .. " Wins    •    Honors unlocked", 209, 221, 368, 48, 20, "FFD977")
			U.focus(B(panel, "Back to campus", 145, 293, 310, 61, U.green, U.close))
		end
		local reward = if event == "Born" then 0 else value
		if reward > 0 then
			local total = d.wins
			task.spawn(function()
				for i = 1, 12 do
					if d.wins ~= total then
						break
					end
					wins.Text = f(total - reward + math.round(reward * i / 12)) .. " Wins"
					task.wait(0.03)
				end
			end)
		end
		if event == "Final" then
			return
		end
		U.toast(
			if event == "Born"
				then "Rebirth " .. value .. "  •  ×" .. value + 1 .. " IQ"
				else "+" .. value .. " Wins banked!",
			U.green
		)
	elseif event == "Notice" then
		U.toast(value, U.red)
	elseif event == "Settings" or event == "Outfit" or event == "Pets" or event == "Award" then
		if event == "Outfit" or event == "Award" then
			U.burst(15)
		end
		local name = if event == "Settings"
			then "Settings"
			elseif event == "Outfit" then "Skins"
			elseif event == "Pets" then "Pets"
			else "Rewards"
		M.show(name, d, send, replay, true)
	elseif not b and U.mode == "Exam" then
		U.close()
	elseif b and U.mode ~= "Exam" then
		exam()
	end
end)
local numbers = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
UIS.InputBegan:Connect(function(input, processed)
	if stop and input.KeyCode == Enum.KeyCode.ButtonB then
		stop()
		return
	end
	if processed or starting or stop or not d then
		return
	end
	local k = input.KeyCode
	if table.find(numbers, k) then
		answer(table.find(numbers, k))
	elseif k == Enum.KeyCode.ButtonB and U.mode then
		if b then
			send("Exit")
		end
		U.close()
	elseif k == Enum.KeyCode.ButtonY and not U.mode then
		U.focus(buttons[1])
	elseif k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX then
		context()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or k == Enum.KeyCode.ButtonR2 then
		study()
	end
end)
UIS.TouchTap:Connect(function(_, processed)
	if not processed then
		study()
	end
end)
local function station(anchor, name, selection, title, range)
	task.spawn(function()
		local part = map:WaitForChild(anchor)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = title or name
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = range or 9
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonL1
		prompt.Parent = part
		prompt.Triggered:Connect(function()
			if not U.mode then
				menu(name, selection)
			end
		end)
	end)
end
for _, name in { "Skins", "Pets", "Rewards", "Rebirth" } do
	station(name, name)
end
station("Mail", "Rewards", nil, "Quests")
for i, egg in C.eggs do
	station("Egg" .. i, "Eggs", i, egg[1] .. " Egg")
end
for i, skin in C.skins do
	station("Look" .. i, "Skins", i, skin[1], 6)
end
task.spawn(function()
	repeat
		send("Sync")
		task.wait(2)
	until d
end)
while task.wait(0.08) do
	refresh()
	if b and U.mode == "Exam" then
		local left = math.max(0, b.finish - workspace:GetServerTimeNow())
		clockLabel.Text = string.format("%.1fs", left)
		clockLabel.TextColor3 = Color3.fromHex(if left < 5 then "FF7081" else "82FFCF")
	end
end
