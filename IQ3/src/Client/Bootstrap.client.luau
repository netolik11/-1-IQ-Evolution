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

local function anchorCard(x, y, ax, ay, w, h, bg, radius, strokeW)
	local wrap = anchor(x, y, ax, ay, w, h, bg)
	wrap.BackgroundTransparency = 1
	U.shadow(wrap, radius or 12, 4, 4, 0.78, 1)
	local body = F(wrap, 0, 0, w, h, bg or U.navy, radius or 12)
	body.Name = "Body"
	body.ZIndex = 2
	U.stroke(body, U.ink, strokeW or 2.2, 0)
	U.gradient(body, "FFFFFF", "EFF4FF", 90)
	return wrap, body
end

-- Top-Center: Crisp Porcelain Stage Pill
local stageWrap, stageBody = anchorCard(0.5, 0.012, 0.5, 0, 316, 48, U.navy, 999, 2.2)
U.applyPillArt(stageBody, "stage_hud")
local gradeBadge = U.frame(stageBody, 14, 6, 114, 23, U.blue, 8)
gradeBadge.ZIndex = 2
local grade = L(gradeBadge, "", 4, 1, 106, 21, 12, "FFFFFF")
grade.Font = U.fonts.display
local stageSub = L(stageBody, "", 132, 6, 170, 23, 14, U.ink, Enum.TextXAlignment.Right)
stageSub.Font = U.fonts.body
stageSub.ZIndex = 2
local stageTrack, stageFill = U.progress(stageBody, 18, 34, 280, 7, U.green, 0)
stageTrack.ZIndex = 2

local function attachHudTap(target, fn)
	local hit = Instance.new("TextButton")
	hit.Name = "TapShortcut"
	hit.Size = UDim2.fromScale(1, 1)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.ZIndex = 6
	hit.Parent = target
	hit.Activated:Connect(function()
		U.cue("tap")
		fn()
	end)
end

-- Top-Right: Crisp Rebirth badge pill (tap opens Rebirth)
local rebBadge, rebBody = anchorCard(0.986, 0.012, 1, 0, 172, 44, U.navy, 999, 2.2)
U.applyPillArt(rebBody, "reb_hud")
local rebPop = Instance.new("UIScale", rebBody)
local rebIcon = U.icon(rebBody, "sparkles", 11, 8, 28, 28, 20, U.purple)
rebIcon.ZIndex = 3
local reb = L(rebBody, "", 42, 6, 118, 32, 15, U.ink, Enum.TextXAlignment.Right)
reb.Font = U.fonts.display
reb.ZIndex = 2

local wallet = anchor(0.014, 0.982, 0, 1, 268, 90)
wallet.BackgroundTransparency = 1

local iqCard = U.card(wallet, 0, 0, 268, 42, { bg = U.navy, stroke = U.ink, strokeWidth = 2.2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
iqCard.ZIndex = 2
U.applyPillArt(iqCard, "iq_hud")
U.dropShadow(wallet, iqCard, 999, 4, 4, 0.82)
local iqPop = Instance.new("UIScale", iqCard)
local showIQFace = require(script.Parent.Effects.Portrait)(iqCard, Art, U)
local iq = L(iqCard, "", 44, 5, 138, 32, 18, U.blue, Enum.TextXAlignment.Left)
iq.Font = U.fonts.display
iq.ZIndex = 2
local gain = L(iqCard, "", 184, 11, 72, 20, 12, U.textSecondary, Enum.TextXAlignment.Right)
gain.Font = U.fonts.body
gain.ZIndex = 2

local winCard = U.card(wallet, 0, 48, 268, 42, { bg = U.navy, stroke = U.ink, strokeWidth = 2.2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
winCard.ZIndex = 2
U.applyPillArt(winCard, "wins_hud")
U.dropShadow(wallet, winCard, 999, 4, 4, 0.82)
local winPop = Instance.new("UIScale", winCard)
local winIcon = U.icon(winCard, "trophy", 10, 7, 28, 28, 21, U.gold)
winIcon.ZIndex = 3
local wins = L(winCard, "", 44, 5, 134, 32, 18, "059669", Enum.TextXAlignment.Left)
wins.Font = U.fonts.display
wins.ZIndex = 2
local totalMult = L(winCard, "", 178, 11, 78, 20, 12, U.blue, Enum.TextXAlignment.Right)
totalMult.Font = U.fonts.display
totalMult.ZIndex = 2

local bank, bankBody = anchorCard(0.014, 0.982, 0, 1, 224, 36, U.gold, 999, 2.2)
U.applyPillArt(bankBody, "egg_header")
local held = L(bankBody, "", 10, 4, 204, 28, 14, U.ink)
held.Font = U.fonts.display
held.ZIndex = 2

local leftRail = anchor(0.014, 0.48, 0, 0.5, 104, 204)
leftRail.BackgroundTransparency = 1
local leftList = Instance.new("UIListLayout")
leftList.Padding = UDim.new(0, 12)
leftList.SortOrder = Enum.SortOrder.LayoutOrder
leftList.Parent = leftRail

-- Right edge: 2 Varsity Banner Pills + exact circular Settings Dial
local rightRail = anchor(0.986, 0.5, 1, 0.5, 212, 238)
rightRail.BackgroundTransparency = 1
local rightList = Instance.new("UIListLayout")
rightList.Padding = UDim.new(0, 12)
rightList.HorizontalAlignment = Enum.HorizontalAlignment.Right
rightList.SortOrder = Enum.SortOrder.LayoutOrder
rightList.Parent = rightRail

-- Bottom-Center: Clean Porcelain Goal Pill + Hero Emerald Study Push-Button
local footer = anchor(0.5, 0.982, 0.5, 1, 380, 134)
footer.BackgroundTransparency = 1
local goalPill = U.card(footer, 18, 0, 344, 40, { bg = U.navy, stroke = U.ink, strokeWidth = 2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
goalPill.ZIndex = 2
U.applyPillArt(goalPill, "stage_hud")
U.dropShadow(footer, goalPill, 999, 3, 4, 0.82)
local goal = L(goalPill, "", 14, 3, 316, 22, 14, U.ink)
goal.Font = U.fonts.body
goal.ZIndex = 2
local goalTrack, progress = U.progress(goalPill, 18, 28, 308, 6, U.green, 0)
goalTrack.ZIndex = 2

local tipPill = U.pill(hud, 0, 0, 102, 26, U.navy, U.ink)
tipPill.Position = UDim2.fromScale(0.015, 0.12)
tipPill.Visible = U.usesGamepad()
L(tipPill, "Y  ·  Menu", 8, 2, 86, 22, 13, U.ink)

local main

local function updateInputMode()
	local isTouch = U.usesTouch()
	local isPad = U.usesGamepad()
	tipPill.Visible = isPad
	if main then
		U.setKeyHintVisible(main, not isTouch, if isPad then "X" else "E")
	end

	local v = U.gui.AbsoluteSize
	local hudScale = math.min(1, v.X / 760, v.Y / 450)
	stageWrap.UIScale.Scale = hudScale
	rebBadge.UIScale.Scale = hudScale
	wallet.UIScale.Scale = hudScale
	bank.UIScale.Scale = hudScale
	leftRail.UIScale.Scale = math.min(1, v.X / (if isTouch then 720 else 640), v.Y / (if isTouch then 580 else 560))
	rightRail.UIScale.Scale = math.min(1, v.X / (if isTouch then 720 else 640), v.Y / (if isTouch then 560 else 520))
	footer.UIScale.Scale = math.min(1, v.Y / 460, v.X / 600)

	if isTouch then
		-- Drop wallet cleanly below stageWrap so narrow phones never overlap at top edge
		wallet.AnchorPoint = Vector2.new(0, 0)
		wallet.Position = UDim2.new(0.014, 0, 0.012, math.round(52 * hudScale))
		leftRail.Position = UDim2.fromScale(0.014, 0.61)
		rightRail.Position = UDim2.fromScale(0.986, 0.36)
	else
		wallet.AnchorPoint = Vector2.new(0, 1)
		wallet.Position = UDim2.fromScale(0.014, 0.982)
		leftRail.Position = UDim2.fromScale(0.014, 0.48)
		rightRail.Position = UDim2.fromScale(0.986, 0.5)
	end
end

U.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateInputMode)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(updateInputMode)
updateInputMode()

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

attachHudTap(rebBody, function()
	if not U.mode then
		menu("Rebirth")
	end
end)
attachHudTap(winCard, function()
	if not U.mode then
		menu("Eggs")
	end
end)

local buttons = {}
local leftSpecs = {
	{ "Pets", "paw", U.gold },
	{ "Eggs", "egg", U.blue },
}
for i, spec in leftSpecs do
	local btn = U.squareTile(leftRail, spec[1], spec[2], spec[3], function()
		menu(spec[1])
	end, 96, { iconSize = 44, skinKey = string.lower(spec[1]) })
	btn.LayoutOrder = i
	table.insert(buttons, btn)
end

local rebirthBtn = U.bannerButton(rightRail, "Rebirth", "sparkles", U.purple, function()
	menu("Rebirth")
end, 204, 66, { iconSize = 34, textSize = 20, skinKey = "rebirth" })
rebirthBtn.LayoutOrder = 1
table.insert(buttons, rebirthBtn)

local rewardsBtn = U.bannerButton(rightRail, "Rewards", "gift", U.green, function()
	menu("Rewards")
end, 204, 66, { iconSize = 34, textSize = 20, skinKey = "rewards" })
rewardsBtn.LayoutOrder = 2
table.insert(buttons, rewardsBtn)

local settingsBtn = U.squareTile(rightRail, "", "gear", "5B6B88", function()
	menu("Settings")
end, 72, { circle = true, iconSize = 38, skinKey = "settings" })
settingsBtn.Name = "Settings"
settingsBtn.LayoutOrder = 3
table.insert(buttons, settingsBtn)

local lastBoard
local function ready()
	lastBoard = d.index
	local i = d.index
	local v = C.board(d)
	local p = U.open("Prepare", "Board " .. i .. "  ·  " .. (C.subjects[i] or "Math"))

	local tipText = if d.iq == 0
		then "Study first to gain IQ!"
		elseif d.iq < v[1] / 4 then "Low IQ  ·  Harder questions!  Aim for " .. f(v[1] / 4) .. " IQ."
		else "Each right answer deals your IQ in damage."
	local tipBanner = U.chalkboard(p, 16, 70, 600, 44)
	U.chalkLabel(tipBanner, tipText, 12, 4, 576, 32, 17, if d.iq < v[1] / 4 then "FDE68A" else "F8FAFC", Enum.TextXAlignment.Left)

	local iqStatHex = if d.iq == 0 then U.red elseif d.iq < v[1] / 4 then "D97706" else U.blue
	U.statCard(p, 16, 126, 192, 84, "YOUR IQ", f(d.iq) .. " IQ", iqStatHex)
	U.statCard(p, 220, 126, 192, 84, "BOARD HP", f(v[1]) .. " HP", U.pink)
	U.statCard(p, 424, 126, 192, 84, "REWARD", "+" .. v[2] .. " Wins", "D97706")

	local darkPrep = U.hasWindowArt("Prepare")
	local prepStr = if d.iq == 0
		then "0 IQ damage  ·  Tap Study outside first!"
		elseif d.iq < v[1] / 4 then "Hits needed: " .. C.hits(v[1], d.iq) .. "  ·  " .. C.duration .. "s (Tip: " .. f(v[1] / 4) .. " IQ for easier Qs)"
		else "Hits needed: " .. C.hits(v[1], d.iq) .. "  ·  " .. C.duration .. "s total  ·  Optimal IQ!"
	local prepColor = if d.iq == 0 then "FCA5A5" elseif darkPrep then "F1F5F9" else U.textSecondary
	local prepNote = L(p, prepStr, 16, 220, 600, 28, 16, prepColor)
	if darkPrep then
		U.outline(prepNote, 1.5)
	end

	if d.index == 1 and d.best == #C.boards then
		B(
			p,
			if d.scale == 1 then "Try Honors" else "Honors ×" .. f(d.scale) .. " HP  /  Switch Normal",
			96,
			260,
			440,
			44,
			U.purple,
			function()
				send("Honors")
			end,
			{ textSize = 15, quiet = d.scale == 1 }
		)
	end

	local startBtn = B(p, "Start Exam", 16, 348, 292, 62, if d.iq == 0 then U.slate else U.green, function()
		U.close()
		send("Start", i)
	end, { font = U.fonts.display, textSize = 23, quiet = d.iq == 0 })
	local closePrepBtn = B(p, if d.iq == 0 then "Study First" else "Close", 324, 348, 292, 62, if d.iq == 0 then U.green else U.slate, U.close, {
		font = U.fonts.display,
		textSize = 20,
		quiet = d.iq > 0,
	})
	if d.iq == 0 then
		U.focus(closePrepBtn)
		U.setPulse(closePrepBtn, true)
	else
		U.focus(startBtn)
		U.setPulse(startBtn, true)
	end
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
		vip.SurfaceGui.TextLabel.Text = "VIP  +" .. d.pending * 3
		vip.BillboardGui.Enabled = active
		vip.BillboardGui.TextLabel.Text = if C.has(d, "VIP") then "VIP  +" .. d.pending * 3 .. " WINS" else "VIP  ·  Robux"
		local prompt = vip:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Enabled = active and not C.has(d, "VIP")
		end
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
	local maxHp = math.max(1, C.board(d)[1])
	local leftRatio = math.clamp(hp / maxHp, 0, 1)
	local pctLeft = math.max(1, math.round(leftRatio * 100))
	local msgCard = U.card(p, 16, 76, 600, 128, { bg = U.cardBg, stroke = U.red, strokeWidth = 2, radius = 14 })
	L(msgCard, "Board had " .. pctLeft .. "% HP left  ·  Keep training IQ!", 16, 12, 568, 32, 19, U.ink).Font = U.fonts.display
	U.progress(msgCard, 24, 52, 552, 14, U.red, leftRatio)
	L(
		msgCard,
		if d.pending > 0 then "Your +" .. d.pending .. " Wins platform is still active!" else "Aim for " .. f(maxHp / 4) .. " IQ for easier questions.",
		16,
		80,
		568,
		32,
		15,
		"B45309"
	)
	U.focus(B(p, "Retry", 16, 332, 292, 68, U.blue, function()
		U.close()
		if near then
			ready()
		else
			U.toast("Walk up to the gate", U.blue)
		end
	end, { font = U.fonts.display, textSize = 22 }))
	B(p, if d.pending > 0 then "Find Platform" else "Back to Study", 324, 332, 292, 68, U.green, function()
		U.close()
		if d.pending == 0 then
			send("Exit")
		end
	end, { font = U.fonts.display, textSize = 21 })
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

main = B(footer, "STUDY", 12, 48, 356, 78, U.green, context, {
	font = U.fonts.display,
	textSize = 28,
	radius = 18,
	icon = "book",
	iconSize = 38,
	skinKey = "study",
	pillShape = true,
	keyHint = if U.usesGamepad() then "X" else "E",
	lip = 7,
})
updateInputMode()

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
local lastWins, lastReb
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
	local locked = v and C.multiplier(d, zone) == 1
	near = C.near(d.index, pos.X, pos.Y, pos.Z)
	if not starting and not stop and not b and not U.mode then
		local trigger
		lastBoard, trigger = C.boardApproach(d.index, pos.X, pos.Y, pos.Z, lastBoard)
		if trigger then ready() end
	end
	local target
	local text = "Reach " .. (if C.needs[d.r + 1] then f(C.needs[d.r + 1]) .. " IQ for Rebirth" else "the final board")
	if d.pending > 0 then
		local vip = C.has(d, "VIP")
		target = map:FindFirstChild((if vip then "VIPCash" else "Cash") .. (d.index - 1))
		text = if vip
			then "Left VIP pad  ·  +" .. d.pending * 3 .. " Wins"
			elseif d.index > #C.boards then "Meet teacher at school!  +" .. d.pending
			else "Gold pad ahead  ·  +" .. d.pending .. " Wins"
	elseif d.step <= 2 and d.iq < 5 then
		text = "Tap Study  ·  " .. f(d.iq) .. " / 5 IQ  ·  Book ×2"
		target = map:FindFirstChild("Zone1")
	elseif d.step < 5 then
		text = "Let's test your brain!  ·  Board 1"
		target = map:FindFirstChild("Board1")
	elseif d.step == 6 then
		text = if d.wins >= 5
			then "Go to the " .. C.skins[2][1] .. " stand!"
			else "Earn " .. C.skins[2][2] .. " Wins for " .. C.skins[2][1] .. "  ·  " .. C.eggs[1][2] .. " for Eggs"
		target = map:FindFirstChild("Look2")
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
	totalMult.Text = "×" .. f(C.gain(d, nil) / 0.25) .. " Total"
	reb.Text = d.r .. " Reb (×" .. (d.r + 1) .. ")"

	if not U.isReduced() then
		if lastWins ~= nil and d.wins > lastWins then
			winPop.Scale = 1.12
			U.tween(winPop, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		if lastReb ~= nil and d.r > lastReb then
			rebPop.Scale = 1.15
			U.tween(rebPop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	lastWins = d.wins
	lastReb = d.r

	main.Visible = true
	U.setCaption(main, if near then "Board " .. d.index else "STUDY  ×" .. C.multiplier(d, zone))
	U.setButtonColor(main, if near then U.blue else U.green)
	U.setPulse(main, near == true)

	if locked then
		goal.Text = "Locked  ·  Requires " .. v[2] .. " Rebirths"
	end
	bank.Visible = d.pending > 0
	held.Text = "💵 +" .. d.pending .. " Wins waiting"
	if U.usesTouch() then
		bank.AnchorPoint = Vector2.new(0, 0)
		bank.Position = UDim2.new(0.014, 0, 0.012, wallet.Position.Y.Offset + math.round(98 * wallet.UIScale.Scale))
	else
		bank.AnchorPoint = Vector2.new(0, 1)
		bank.Position = UDim2.new(0.014, 0, 0.982, -98 * wallet.UIScale.Scale)
	end

	local alerts = {}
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
		local showAlert = alerts[btn.Name] == true
		if badgeFrame then
			badgeFrame.Visible = showAlert
		end
		if btn.Name == "Rebirth" or btn.Name == "Rewards" then
			U.setPulse(btn, showAlert)
		end
	end

	grade.Text = if d.index > #C.boards then "🎓 GRADUATE" else "GRADE " .. d.index .. "/" .. #C.boards
	stageSub.Text = if d.index <= #C.boards then (C.subjects[d.index] or "Math") else "Complete"
	stageFill.Size = UDim2.fromScale(math.clamp((d.index - 1) / #C.boards, 0, 1), 1)
end

local modalTitle, clockLabel, timerPill, bar, hpLabel, problem, choices, busy, streakLbl, qStage, qPop
local examStreak = 0
local tileColors = { U.blue, U.purple, U.teal, U.pink }

local function answer(i)
	if not b or busy or U.mode ~= "Exam" then
		return
	end
	busy = true
	send("Answer", b.id, i)
	U.setButtonColor(choices[i], U.gold)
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
		U.setCaption(choices[i], tostring(v))
		U.setButtonColor(choices[i], tileColors[i])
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
	examStreak = 0
	local p = U.open("Exam", "Board " .. b.index .. "  ·  " .. (C.subjects[b.index] or "Math"), function()
		send("Exit")
		U.close()
	end)
	modalTitle = p.Title

	local darkExam = U.hasWindowArt("Exam")
	local hpCap = L(p, "BOARD HP", 16, 66, 140, 18, 12, if darkExam then "E2E8F0" else U.textMuted, Enum.TextXAlignment.Left)
	hpCap.Font = U.fonts.body
	streakLbl = L(p, "", 166, 62, 216, 22, 16, "FBBF24")
	streakLbl.Font = U.fonts.display
	streakLbl.Visible = false
	hpLabel = L(p, "", 392, 62, 224, 22, 18, if darkExam then "6EE7B7" else "059669", Enum.TextXAlignment.Right)
	hpLabel.Font = U.fonts.display
	if darkExam then
		U.outline(hpCap, 1.3)
		U.outline(streakLbl, 1.5)
		U.outline(hpLabel, 1.5)
	end
	_, bar = U.progress(p, 16, 86, 600, 16, U.green, 1)

	qStage = U.chalkboard(p, 16, 110, 600, 96, "y = k/x")
	qPop = Instance.new("UIScale", qStage)
	problem = U.chalkLabel(qStage, "", 24, 10, 552, 70, 36, "F8FAFC")

	choices = {}
	for i = 1, 4 do
		local colIdx = (i - 1) % 2
		local rowIdx = math.floor((i - 1) / 2)
		choices[i] = B(p, "", 16 + colIdx * 304, 220 + rowIdx * 76, 296, 66, tileColors[i], function()
			answer(i)
		end, {
			badge = tostring(i),
			xAlign = Enum.TextXAlignment.Left,
			textSize = 23,
			radius = 12,
			lip = 5,
			skinKey = "answer" .. i,
			pillShape = true,
		})
	end

	timerPill = U.pill(p, 16, 378, 138, 38, U.cardBg, U.borderSubtle)
	local clockFace = U.frame(timerPill, 7, 7, 24, 24, U.cyan, 999)
	U.stroke(clockFace, U.ink, 1.5, 0.25)
	U.frame(clockFace, 11, 5, 2, 7, "FFFFFF", 1)
	U.frame(clockFace, 11, 11, 6, 2, "FFFFFF", 1)
	clockLabel = L(timerPill, "", 36, 5, 94, 28, 21, U.blue)
	clockLabel.Font = U.fonts.display

	local dmgLbl = L(
		p,
		f(d.iq) .. " IQ damage  ·  +" .. d.pending .. " pending Wins",
		164,
		383,
		452,
		28,
		15,
		if darkExam then "F1F5F9" else U.textSecondary,
		Enum.TextXAlignment.Right
	)
	if darkExam then
		U.outline(dmgLbl, 1.4)
	end

	health()
	question()
end

local stands = {}
local function updateStands()
	local nextSkin = C.nextSkin(d)
	for i, prompt in stands do
		local owned = d.owned[i]
		prompt.Enabled = d.skin ~= i
		prompt.HoldDuration = if not owned and i == nextSkin then 0.45 else 0
		prompt.ActionText = if owned then "Equip"
			elseif i == nextSkin then "Buy • " .. f(C.skins[i][2]) .. " Wins"
			else "Locked • Get #" .. nextSkin .. " first"
	end
end
local updateTraining = require(script.Parent.Effects.Training)(map, C)
RS.Feed.OnClientEvent:Connect(function(event, value, data, fight)
	if event == "Spark" then
		X.spark(value, data)
		return
	end
	if event == "Study" then
		if d then
			d.iq = data
			showIQFace(d.iq)
			d.step = fight
			X.study(zone, value)
			iq.Text = f(data) .. " IQ"
			if not U.isReduced() then
				iqPop.Scale = 1.11
				U.tween(iqPop, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			if value and value > 0 then
				U.float("+" .. f(value) .. " IQ", U.blue)
			end
		end
		return
	end
	local prev = b
	d = data
	b = fight
	U.settings = d.settings
	showIQFace(d.iq)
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
	updateTraining(d.r)
	updateStands()
	refresh()
	if event == "Access" then
		if U.mode == "Eggs" or U.mode == "VIP" or U.mode == "Pets" then
			M.show(U.mode, d, send, replay, true)
		end
		if C.has(d, value) then
			U.toast("Unlocked: " .. value, U.gold)
		end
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
			examStreak += 1
			X.hit(b.index, false)
			U.float(if examStreak >= 3 then "🔥 −" .. f(value) .. " HP" else "−" .. f(value) .. " HP", if examStreak >= 3 then U.gold else U.green)
			if streakLbl then
				streakLbl.Visible = examStreak >= 2
				if examStreak >= 2 then
					streakLbl.Text = "🔥 ×" .. examStreak .. " STREAK!"
				end
			end
			if qPop and not U.isReduced() then
				qPop.Scale = 1.035
				U.tween(qPop, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			health()
		else
			examStreak = 0
			if streakLbl then
				streakLbl.Visible = false
			end
			U.float("MISS!", U.red)
			if qStage and not U.isReduced() then
				qStage.Position = D(22, 110)
				U.tween(qStage, 0.18, { Position = D(16, 110) }, Enum.EasingStyle.Back)
			end
			problem.Text = "Correct:  " .. value
		end
		U.cue(if hit then "correct" else "mistake")
		for _, o in choices do
			if U.getButtonColor(o) == U.gold then
				U.setButtonColor(o, if hit then U.green else U.red)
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
		U.float("−" .. f(d.iq) .. " HP", U.green)
		U.close()
		U.cue("open")
		U.burst(if value % 5 == 0 then 28 else 16)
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
		M.hatch(value, d, send, replay)
	elseif event == "Collected" or event == "Final" or event == "Born" then
		U.close()
		U.burst(24)
		U.cue(if event == "Final" then "graduation" else "cash")
		if event == "Final" then
			local panel = U.open("Diploma", "★ ELEMENTARY SCHOOL ★")
			local teacher = Art.teacher(nil, CFrame.Angles(0, math.pi, 0))
			U.viewport(panel, teacher, 16, 76, 190, 238, U.gold)
			local hero = U.card(panel, 220, 76, 396, 238, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
			L(hero, "A+", 16, 8, 364, 84, 72, "059669").Font = U.fonts.display
			L(hero, "Ms. Green: You passed every exam.", 16, 102, 364, 56, 19, U.ink)
			local bonusPill = U.pill(hero, 20, 174, 356, 36, "FEF3C7", U.borderGold)
			L(bonusPill, "+" .. value .. " Wins  ·  Honors unlocked", 10, 4, 336, 28, 15, "92400E")
			U.focus(B(panel, "Back to Campus", 136, 344, 360, 60, U.green, U.close, {
				font = U.fonts.display,
				textSize = 21,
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
	elseif event == "Outfit" then
		U.cue("cash")
		U.toast(C.skins[d.skin][1] .. " equipped  ·  ×" .. C.skins[d.skin][3] .. " IQ", U.green)
	elseif event == "Settings" or event == "Pets" or event == "Award" then
		if event == "Award" then U.burst(14) end
		local name = if event == "Settings" then "Settings"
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
		end
		prompt.Parent = part
		prompt.Triggered:Connect(function()
			if not U.mode then
				menu(name, selection)
			end
		end)
	end)
end

for _, name in { "Pets", "Rewards", "Rebirth" } do
	station(name, name)
end
for i in C.boards do
	station("VIPCash" .. i, "VIP", i, "Get VIP", 7)
end
for i, egg in C.passEggs do
	station(egg.key, "Eggs", #C.eggs + i, egg.name .. " Egg  ·  Robux", 8)
end
station("Mail", "Rewards", nil, "Quests")
for i, egg in C.eggs do
	station("Egg" .. i, "Eggs", i, egg[1] .. " Egg")
end
for i, skin in C.skins do
	local stand = map:WaitForChild("Look" .. i)
	local prompt = Instance.new("ProximityPrompt")
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = C.standRange
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonL1
	prompt.ObjectText = skin[1] .. "  ·  ×" .. skin[3] .. " IQ"
	prompt.Enabled = false
	prompt.Parent = stand
	stands[i] = prompt
	prompt.Triggered:Connect(function()
		if not d or starting or stop or U.mode or b then return end
		if d.skin == i then return end
		if not d.owned[i] and C.nextSkin(d) ~= i then
			U.toast("Unlock " .. C.skins[C.nextSkin(d)][1] .. " first", U.red)
			return
		end
		send("Skin", i)
	end)
end
if d then updateStands() end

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
		clockLabel.TextColor3 = col(if left < 5 then U.red else U.blue)
	end
end
