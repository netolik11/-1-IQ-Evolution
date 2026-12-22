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

local col = Color3.fromHex
local L, B, F = U.label, U.button, U.frame
local D = UDim2.fromOffset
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

local function anchor(x, y, ax, ay, w, h, bg)
	local o = F(hud, 0, 0, w, h, bg or U.navy)
	o.Position = UDim2.fromScale(x, y)
	o.AnchorPoint = Vector2.new(ax, ay)
	Instance.new("UIScale", o)
	return o
end

-- Top-Center: Clean compact Grade bar with 1 smooth progress bar (replaces 15 cramped boxes)
local stageWrap = anchor(0.5, 0.012, 0.5, 0, 300, 42, U.navy)
stageWrap.BackgroundTransparency = 0.08
U.round(stageWrap, 14)
U.stroke(stageWrap, U.borderDark, 2.5, 0)
local grade = L(stageWrap, "", 12, 4, 144, 20, 15, U.textPrimary, Enum.TextXAlignment.Left)
grade.Font = Enum.Font.FredokaOne
local stageSub = L(stageWrap, "", 156, 5, 132, 18, 14, U.cyan, Enum.TextXAlignment.Right)
stageSub.Font = Enum.Font.BuilderSansBold
local _, stageFill = U.progress(stageWrap, 12, 27, 276, 8, U.green, 0)

-- Top-Right: Crisp Rebirth badge pill
local rebBadge = anchor(0.986, 0.012, 1, 0, 148, 38, U.navy)
rebBadge.BackgroundTransparency = 0.08
U.round(rebBadge, 12)
U.stroke(rebBadge, U.borderDark, 2.5, 0)
L(rebBadge, "⚡", 6, 3, 28, 30, 22, U.purple).Font = Enum.Font.FredokaOne
local reb = L(rebBadge, "", 34, 4, 104, 28, 16, U.textPrimary, Enum.TextXAlignment.Right)
reb.Font = Enum.Font.FredokaOne

-- Bottom-Left (desktop) / Top-Left (touch): Crisp high-contrast IQ & Wins pills
local wallet = anchor(0.014, 0.982, 0, 1, 248, 74)
wallet.BackgroundTransparency = 1

local iqCard = U.card(wallet, 0, 0, 248, 34, { bg = U.navy, stroke = U.borderDark, strokeWidth = 2.5, radius = 11 })
iqCard.BackgroundTransparency = 0.08
L(iqCard, "🧠", 6, 2, 28, 28, 21, U.pink).Font = Enum.Font.FredokaOne
local iq = L(iqCard, "", 36, 2, 130, 28, 20, U.cyan, Enum.TextXAlignment.Left)
iq.Font = Enum.Font.FredokaOne
local gain = L(iqCard, "", 166, 6, 74, 20, 13, U.textSecondary, Enum.TextXAlignment.Right)
gain.Font = Enum.Font.BuilderSansBold

local winCard = U.card(wallet, 0, 40, 248, 34, { bg = U.navy, stroke = U.borderDark, strokeWidth = 2.5, radius = 11 })
winCard.BackgroundTransparency = 0.08
L(winCard, "🏆", 6, 2, 28, 28, 21, U.gold).Font = Enum.Font.FredokaOne
local wins = L(winCard, "", 36, 2, 202, 28, 20, U.green, Enum.TextXAlignment.Left)
wins.Font = Enum.Font.FredokaOne

local bank = anchor(0.014, 0.982, 0, 1, 208, 34, U.gold)
U.round(bank, 999)
U.stroke(bank, U.borderDark, 2.5, 0)
U.depth(bank, 34)
local held = L(bank, "", 10, 2, 188, 26, 15, U.track)
held.Font = Enum.Font.FredokaOne
held.ZIndex = 3

-- Left edge: 3 clear square labeled tiles (Skins / Pets / Eggs)
local leftRail = anchor(0.014, 0.48, 0, 0.5, 70, 224)
leftRail.BackgroundTransparency = 1
local leftList = Instance.new("UIListLayout")
leftList.Padding = UDim.new(0, 12)
leftList.SortOrder = Enum.SortOrder.LayoutOrder
leftList.Parent = leftRail

-- Right edge: 2 clean labeled banners (Rebirth / Rewards) + clean Settings gear square
local rightRail = anchor(0.986, 0.5, 1, 0.5, 136, 166)
rightRail.BackgroundTransparency = 1
local rightList = Instance.new("UIListLayout")
rightList.Padding = UDim.new(0, 10)
rightList.HorizontalAlignment = Enum.HorizontalAlignment.Right
rightList.SortOrder = Enum.SortOrder.LayoutOrder
rightList.Parent = rightRail

-- Bottom-Center: Clean goal banner + prominent STUDY button
local footer = anchor(0.5, 0.982, 0.5, 1, 310, 96)
footer.BackgroundTransparency = 1
local goalPill = U.card(footer, 15, 0, 280, 34, { bg = U.navy, stroke = U.borderDark, strokeWidth = 2, radius = 10 })
goalPill.BackgroundTransparency = 0.14
local goal = L(goalPill, "", 10, 2, 260, 20, 13, U.textPrimary)
goal.Font = Enum.Font.BuilderSansBold
local _, progress = U.progress(goalPill, 14, 24, 252, 6, U.green, 0)

local function resize()
	local v = U.gui.AbsoluteSize
	local hudScale = math.min(1, v.X / 760, v.Y / 450)
	stageWrap.UIScale.Scale = hudScale
	rebBadge.UIScale.Scale = hudScale
	wallet.UIScale.Scale = hudScale
	bank.UIScale.Scale = hudScale
	leftRail.UIScale.Scale = math.min(1, v.X / 540, v.Y / 500)
	rightRail.UIScale.Scale = math.min(1, v.X / 540, v.Y / 500)
	footer.UIScale.Scale = math.min(1, v.Y / 410, v.X / 540)

	if UIS.TouchEnabled then
		wallet.AnchorPoint = Vector2.new(0, 0)
		wallet.Position = UDim2.fromScale(0.014, 0.012)
		leftRail.Position = UDim2.fromScale(0.014, 0.44)
		rightRail.Position = UDim2.fromScale(0.986, 0.36)
	else
		wallet.AnchorPoint = Vector2.new(0, 1)
		wallet.Position = UDim2.fromScale(0.014, 0.982)
		leftRail.Position = UDim2.fromScale(0.014, 0.48)
		rightRail.Position = UDim2.fromScale(0.986, 0.5)
	end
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
local leftSpecs = {
	{ "Skins", "shirt", U.pink },
	{ "Pets", "paw", U.gold },
	{ "Eggs", "egg", U.blue },
}
for i, spec in leftSpecs do
	local btn = U.squareTile(leftRail, spec[1], spec[2], spec[3], function()
		menu(spec[1])
	end, 66)
	btn.LayoutOrder = i
	table.insert(buttons, btn)
end

local rebirthBtn = U.bannerButton(rightRail, "Rebirth", "sparkles", U.purple, function()
	menu("Rebirth")
end, 134, 44)
rebirthBtn.LayoutOrder = 1
table.insert(buttons, rebirthBtn)

local rewardsBtn = U.bannerButton(rightRail, "Rewards", "gift", U.green, function()
	menu("Rewards")
end, 134, 44)
rewardsBtn.LayoutOrder = 2
table.insert(buttons, rewardsBtn)

local settingsBtn = U.squareTile(rightRail, "", "gear", U.slate, function()
	menu("Settings")
end, 50)
settingsBtn.Name = "Settings"
settingsBtn.LayoutOrder = 3
table.insert(buttons, settingsBtn)

local function ready()
	local i = d.index
	local v = C.board(d)
	local p = U.open("Prepare", "Board " .. i .. "  ·  " .. (C.subjects[i] or "Math"))

	local tipText = if d.iq == 0
		then "Study first to gain IQ!"
		elseif d.iq < v[1] / 4 then "Low IQ  ·  Harder questions!  Aim for " .. f(v[1] / 4) .. " IQ."
		else "Each right answer deals your IQ in damage."
	local tipBanner = U.chalkboard(p, 16, 66, 588, 44)
	U.chalkLabel(tipBanner, tipText, 12, 4, 564, 32, 17, if d.iq < v[1] / 4 then "FDE68A" else "F8FAFC", Enum.TextXAlignment.Left)

	U.statCard(p, 16, 122, 188, 82, "YOUR IQ", f(d.iq) .. " IQ", U.cyan)
	U.statCard(p, 216, 122, 188, 82, "BOARD HP", f(v[1]) .. " HP", U.pink)
	U.statCard(p, 416, 122, 188, 82, "REWARD", "+" .. v[2] .. " Wins", U.gold)

	L(
		p,
		"Correct answers needed: " .. C.hits(v[1], d.iq) .. "   ·   " .. C.duration .. "s total",
		16,
		214,
		588,
		28,
		16,
		U.textSecondary
	)

	if d.index == 1 and d.best == #C.boards then
		B(
			p,
			if d.scale == 1 then "Try Honors" else "Honors ×" .. f(d.scale) .. " HP  /  Switch to Normal",
			90,
			254,
			440,
			42,
			U.purple,
			function()
				send("Honors")
			end,
			{ textSize = 16 }
		)
	end

	U.focus(B(p, "Start Exam", 16, 338, 286, 60, U.green, function()
		U.close()
		send("Start", i)
	end, { font = Enum.Font.FredokaOne, textSize = 23 }))
	B(p, "Close", 318, 338, 286, 60, U.blue, U.close, { font = Enum.Font.FredokaOne, textSize = 22 })
end

local lastRoute = ""
local function route()
	local key = d.index .. "/" .. d.pending .. "/" .. tostring(C.has(d, "VIP"))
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
		local vip = map:WaitForChild("VIPCash" .. i)
		vip.Color = col(if active then "8D46E8" else "665E85")
		vip.SurfaceGui.Enabled = active
		vip.SurfaceGui.TextLabel.Text = "VIP ×3  +" .. d.pending * 3
		vip.BillboardGui.Enabled = active
		vip.BillboardGui.TextLabel.Text = if C.has(d, "VIP") then "VIP  +" .. d.pending * 3 .. " WINS" else "VIP ×3  •  Robux"
		local prompt = vip:FindFirstChildOfClass("ProximityPrompt")
		if prompt then prompt.Enabled = active and not C.has(d, "VIP") end
		pad.Color = col(if active then "FFBA1D" else "98B4C8")
		pad.SurfaceGui.Enabled = active
		pad.SurfaceGui.TextLabel.Text = "+" .. d.pending .. " WINS"
		local badge = pad:FindFirstChild("BillboardGui")
		if active and not badge then
			badge = Art.text(pad, "+" .. d.pending .. " WINS", 156, 46, 3.2).Parent
			badge.MaxDistance = 56
			badge.TextLabel.TextColor3 = col("FFDA54")
		elseif not active and badge then
			badge:Destroy()
		end
	end
end

local function timeout(hp)
	local p = U.open("Result", "TIME'S UP  ·  " .. f(hp) .. " HP left")
	local msgCard = U.card(p, 16, 74, 588, 110, { bg = U.cardBg, stroke = U.red, strokeWidth = 2.5, radius = 14 })
	L(msgCard, "Retry the same question or train for more IQ damage.", 16, 16, 556, 40, 19, U.textPrimary)
	L(
		msgCard,
		if d.pending > 0 then "Your +" .. d.pending .. " Wins platform is still active!" else "Your progress is safe.",
		16,
		62,
		556,
		30,
		16,
		U.gold
	)
	U.focus(B(p, "Retry", 16, 320, 286, 68, U.blue, function()
		U.close()
		if near then
			ready()
		else
			U.toast("Walk up to the gate", U.blue)
		end
	end, { font = Enum.Font.FredokaOne, textSize = 22 }))
	B(p, if d.pending > 0 then "Find Platform" else "Back to Study", 318, 320, 286, 68, U.green, function()
		U.close()
		if d.pending == 0 then
			send("Exit")
		end
	end, { font = Enum.Font.FredokaOne, textSize = 22 })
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

local main = B(footer, "Study", 24, 40, 262, 52, U.green, context, {
	font = Enum.Font.FredokaOne,
	textSize = 22,
	radius = 14,
})

local tipPill = U.pill(hud, 0, 0, 102, 26, U.navy, U.borderDark)
tipPill.Position = UDim2.fromScale(0.015, 0.12)
tipPill.Visible = UIS.GamepadEnabled
L(tipPill, "Y  ·  Menu", 8, 2, 86, 22, 13, U.textSecondary)

local guided = Instance.new("Highlight")
guided.FillTransparency = 0.66
guided.FillColor = col("FFF484")
guided.OutlineColor = col("FFFFFF")
guided.Parent = workspace

local arrow = Instance.new("BillboardGui")
arrow.Size = D(60, 55)
arrow.AlwaysOnTop = true
arrow.Parent = U.gui
L(arrow, "▼", 0, 0, 60, 55, 48, "FFD044").TextStrokeTransparency = 0.05

local beam = Instance.new("Beam")
beam.FaceCamera = true
beam.Width0 = 0.24
beam.Width1 = 0.58
beam.Color = ColorSequence.new(col("FFFF76"))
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
	local v = zone and (C.zones[zone] or C.courts[zone])
	local locked = v and C.multiplier(d, zone) == 1
	near = C.near(d.index, pos.X, pos.Y, pos.Z)
	local target
	local text = "Reach " .. (if C.needs[d.r + 1] then f(C.needs[d.r + 1]) .. " IQ for Rebirth" else "the final board")
	if d.pending > 0 then
		local vip = C.has(d, "VIP")
		target = map:FindFirstChild((if vip then "VIPCash" else "Cash") .. (d.index - 1))
		text = if vip then "Left VIP pad  •  +" .. d.pending * 3 .. " Wins"
			elseif d.index > #C.boards
			then "Meet teacher at school!  +" .. d.pending
			else "Gold pad ahead  ·  +" .. d.pending .. " Wins"
	elseif d.step <= 2 and d.iq < 5 then
		text = "Tap Study  ·  " .. f(d.iq) .. " / 5 IQ  ·  Book ×2"
		target = map:FindFirstChild("Zone1")
	elseif d.step < 5 then
		text = "Let's test your brain!  ·  Board 1"
		target = map:FindFirstChild("Board1")
	elseif d.step == 6 then
		text = if d.wins >= 5
			then "Open Skins for your first upgrade!"
			else "Earn 5 Wins for Skins  ·  " .. C.eggs[1][2] .. " for Eggs"
		target = map:FindFirstChild("Skins")
	end
	goal.Text = text
	local ratio = math.clamp(
		if d.step <= 2 then d.iq / 5 elseif d.step == 6 then d.wins / 5 else d.iq / (C.needs[d.r + 1] or 1),
		0,
		1
	)
	progress.Size = UDim2.fromScale(ratio, 1)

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
	gain.Text = "+" .. f(C.gain(d, zone)) .. "/tap"
	wins.Text = f(d.wins) .. " Wins"
	reb.Text = d.r .. " Reb (×" .. (d.r + 1) .. ")"

	main.Visible = true
	main.Caption.Text = if near
		then "🏫 Board " .. d.index .. "  [E]"
		else "📝 STUDY ×" .. C.multiplier(d, zone) .. "  [E]"
	main.BackgroundColor3 = col(if near then U.blue else U.green)

	if locked then
		goal.Text = if C.courts[zone] then (if v[2] == 0 then "Robux only" else "Skin #" .. v[2] .. " or early pass")
			else "Bonus unlocks at " .. v[2] .. " Rebirths"
	end
	bank.Visible = d.pending > 0
	held.Text = "💵 +" .. d.pending .. " Wins waiting"
	if UIS.TouchEnabled then
		bank.AnchorPoint = Vector2.new(0, 0)
		bank.Position = UDim2.new(0.014, 0, 0.012, 82 * wallet.UIScale.Scale)
	else
		bank.AnchorPoint = Vector2.new(0, 1)
		bank.Position = UDim2.new(0.014, 0, 0.982, -82 * wallet.UIScale.Scale)
	end

	local alerts = {}
	for i, sk in C.skins do
		if i == C.nextSkin(d) and d.wins >= sk[2] then
			alerts.Skins = true
			break
		end
	end
	alerts.Eggs = C.eggs[1] ~= nil and d.wins >= C.eggs[1][2]
	alerts.Rebirth = C.needs[d.r + 1] ~= nil and d.iq >= C.needs[d.r + 1]
	alerts.Rewards = d.day ~= d.date
	if not alerts.Rewards then
		for qi, q in C.quests do
			if (d.progress[qi] or 0) >= q[2] and not d.claimed[tostring(qi)] then
				alerts.Rewards = true
				break
			end
		end
	end
	for _, btn in buttons do
		local badgeFrame = btn:FindFirstChild("Badge")
		if badgeFrame then
			badgeFrame.Visible = alerts[btn.Name] == true
		end
	end

	grade.Text = if d.index > #C.boards then "🎓 GRADUATE" else "📚 GRADE " .. d.index .. "/" .. #C.boards
	stageSub.Text = if d.index <= #C.boards then (C.subjects[d.index] or "Math") else "Complete"
	stageFill.Size = UDim2.fromScale(math.clamp((d.index - 1) / #C.boards, 0, 1), 1)
end

local modalTitle, clockLabel, timerPill, bar, hpLabel, problem, choices, busy
local tileColors = { U.blue, U.purple, U.teal, U.pink }

local function answer(i)
	if not b or busy or U.mode ~= "Exam" then
		return
	end
	busy = true
	send("Answer", b.id, i)
	choices[i].BackgroundColor3 = col("F59E0B")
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
	modalTitle.Text = string.format("%02d / %s  ·  Lv.%d", b.index, b.subject, b.level)
	problem.Text = b.text .. (if b.text:find("?", 1, true) then "" else " ?")
	for i, v in b.options do
		choices[i].Caption.Text = tostring(v)
		choices[i].BackgroundColor3 = col(tileColors[i])
	end
	U.focus(choices[1])
end

local function health()
	local max = C.board(d)[1]
	local ratio = math.clamp(b.hp / max, 0, 1)
	hpLabel.Text = f(b.hp) .. " / " .. f(max) .. " HP"
	bar.BackgroundColor3 = col(if ratio > 0.5 then U.green elseif ratio > 0.22 then U.gold else U.red)
	U.tween(bar, 0.14, { Size = UDim2.fromScale(ratio, 1) })
end

local function exam()
	local p = U.open("Exam", "Board " .. b.index .. "  ·  " .. (C.subjects[b.index] or "Math"), function()
		send("Exit")
		U.close()
	end)
	modalTitle = p.Title

	L(p, "BOARD HP", 16, 66, 140, 18, 12, U.textMuted, Enum.TextXAlignment.Left).Font = Enum.Font.BuilderSansBold
	hpLabel = L(p, "", 380, 62, 224, 22, 18, U.green, Enum.TextXAlignment.Right)
	hpLabel.Font = Enum.Font.FredokaOne
	_, bar = U.progress(p, 16, 86, 588, 16, U.green, 1)

	local qStage = U.chalkboard(p, 16, 110, 588, 92, "y = k/x")
	problem = U.chalkLabel(qStage, "", 24, 10, 540, 66, 36, "F8FAFC")

	choices = {}
	for i = 1, 4 do
		local colIdx = (i - 1) % 2
		local rowIdx = math.floor((i - 1) / 2)
		choices[i] = B(p, "", 16 + colIdx * 298, 216 + rowIdx * 76, 290, 66, tileColors[i], function()
			answer(i)
		end, {
			badge = tostring(i),
			xAlign = Enum.TextXAlignment.Left,
			textSize = 24,
			radius = 12,
		})
	end

	timerPill = U.pill(p, 16, 372, 132, 36, U.track, U.borderDark)
	local clockIcon = U.iconChip(timerPill, "clock", U.cyan, 28, U.track)
	clockIcon.Position = D(4, 4)
	clockLabel = L(timerPill, "", 34, 4, 90, 28, 22, U.cyan)
	clockLabel.Font = Enum.Font.FredokaOne

	L(
		p,
		f(d.iq) .. " IQ damage  ·  +" .. d.pending .. " pending Wins",
		160,
		376,
		444,
		28,
		15,
		U.textSecondary,
		Enum.TextXAlignment.Right
	)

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
			pad.Color = col(if v[2] > d.r then "45496B" else Art.colors[i])
		end
	end
	for i, v in C.courts do
		local pad = map:FindFirstChild("Zone" .. i)
		if pad then
			local open = C.courtOpen(d, i)
			pad.Color = col(if open then v[6] else "555274")
			pad.BillboardGui.TextLabel.Text = v[1] .. " ×" .. v[3] .. "\n" .. (if open then "OPEN" elseif v[2] == 0 then "Robux only" else "Skin #" .. v[2] .. " / Robux")
			local prompt = pad:FindFirstChildOfClass("ProximityPrompt")
			if prompt then prompt.Enabled = not open end
		end
	end
	refresh()
	if event == "Access" then
		if U.mode == "Eggs" or U.mode == "VIP" or U.mode == "Training" or U.mode == "Pets" then
			M.show(U.mode, d, send, replay, true)
		end
		if C.has(d, value) then U.toast("Unlocked: " .. value, U.gold) end
	elseif event == "Difficulty" then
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
			problem.Text = "Correct:  " .. value
		end
		U.cue(if hit then "correct" else "mistake")
		for _, o in choices do
			if o.BackgroundColor3 == col("F59E0B") then
				o.BackgroundColor3 = col(if hit then U.green else U.red)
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
		U.burst(if value % 5 == 0 then 32 else 18)
		U.toast(
			if d.index > #C.boards
				then "A+  ·  Return to your teacher!"
				else "Gate open!  ·  +" .. d.pending .. " Wins waiting",
			U.green
		)
	elseif event == "Timeout" then
		U.cue("fail")
		timeout(value)
	elseif event == "Hatched" then
		M.hatch(value)
	elseif event == "Collected" or event == "Final" or event == "Born" then
		U.close()
		U.burst(28)
		U.cue(if event == "Final" then "graduation" else "cash")
		if event == "Final" then
			local panel = U.open("Diploma", "★ ELEMENTARY SCHOOL ★")
			local teacher = Art.teacher(nil, CFrame.Angles(0, math.pi, 0))
			U.viewport(panel, teacher, 16, 72, 188, 238, U.gold)
			local hero = U.card(panel, 218, 72, 386, 238, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
			L(hero, "A+", 16, 8, 354, 84, 72, U.green).Font = Enum.Font.FredokaOne
			L(hero, "Ms. Green: You passed every exam.", 16, 102, 354, 56, 19, U.textPrimary)
			local bonusPill = U.pill(hero, 20, 174, 346, 36, U.cardAlt, U.borderGold)
			L(bonusPill, "+" .. value .. " Wins  ·  Honors unlocked", 10, 4, 326, 28, 15, U.gold)
			U.focus(B(panel, "Back to Campus", 130, 336, 360, 58, U.green, U.close, {
				font = Enum.Font.FredokaOne,
				textSize = 22,
			}))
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
				then "Rebirth " .. value .. "  ·  ×" .. value + 1 .. " IQ"
				else "+" .. value .. " Wins banked!",
			U.green
		)
	elseif event == "Notice" then
		U.toast(value, U.red)
	elseif event == "Settings" or event == "Outfit" or event == "Pets" or event == "Award" then
		if event == "Outfit" or event == "Award" then
			U.burst(14)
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

local function station(anchorName, name, selection, title, range)
	task.spawn(function()
		local part = map:WaitForChild(anchorName)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = title or name
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = range or 9
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonL1
		if name == "VIP" then
			prompt.Enabled = d ~= nil and d.index == selection + 1 and d.pending > 0 and not C.has(d, "VIP")
		elseif name == "Training" then
			prompt.Enabled = d == nil or not C.courtOpen(d, selection)
		end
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
for i in C.boards do station("VIPCash" .. i, "VIP", i, "Get VIP ×3", 7) end
for i, v in C.courts do station("Zone" .. i, "Training", i, v[1] .. " ×" .. v[3], 6) end
for i, egg in C.passEggs do station(egg.key, "Eggs", #C.eggs + i, egg.name .. " Egg • Robux", 8) end
station("Mail", "Rewards", nil, "Quests")
for i, egg in C.eggs do
	station("Egg" .. i, "Eggs", i, egg[1] .. " Egg")
end
for i, skin in C.skins do
	if map:FindFirstChild("Look" .. i) then
		station("Look" .. i, "Skins", i, skin[1], 6)
	end
end

task.spawn(function()
	repeat
		send("Sync")
		task.wait(2)
	until d
end)

while task.wait(0.08) do
	refresh()
	if b and U.mode == "Exam" and clockLabel then
		local left = math.max(0, b.finish - workspace:GetServerTimeNow())
		clockLabel.Text = string.format("%.1fs", left)
		clockLabel.TextColor3 = col(if left < 5 then U.red else U.cyan)
	end
end
