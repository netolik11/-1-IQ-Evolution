local GuiService = game:GetService("GuiService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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
local Arrival = require(script.Parent.Effects.Arrival)
local Graduation = require(script.Parent.Effects.Graduation)
local Bounds = require(script.Parent.Effects.Bounds)
local Navigator = require(script.Parent.Effects.Navigator)
local FocusCamera = require(script.Parent.Effects.FocusCamera)
local WorldLOD = require(script.Parent.Effects.WorldLOD)
local school = workspace:WaitForChild("Map")
local university = workspace:WaitForChild("University")
local map = school

local col = Color3.fromHex
local L, B, F = U.label, U.button, U.frame
local D = UDim2.fromOffset
local f = C.f
local d, b, zone, near, stop, first, menu
local starting = true
local nav = Navigator.new(U, C)
local focusCam = FocusCamera.new(U, C, Bounds, nav.getNavHost())
local worldLod = WorldLOD.new()
worldLod.mountCampus(school)
worldLod.mountCampus(university)
M.setHatchCameraHook(focusCam.setHatchTarget)

local function send(a, x, y)
	RS.Action:FireServer(a, x or 0, y or 0)
end

local updateMeet = Graduation.prompts(school, function(vip)
	if d and C.canGraduate(d) and not stop and not starting and not b and not U.mode then
		send("Report", if vip then 1 else 0)
	end
end)

local hud = F(U.gui, 0, 0, 1, 1)
hud.Name = "HUD"
hud.BackgroundTransparency = 1
hud.Size = UDim2.fromScale(1, 1)
hud.Visible = false

local function anchor(x, y, ax, ay, w, h, bg)
	local pin = Instance.new("Frame")
	pin.BackgroundTransparency = 1
	pin.BorderSizePixel = 0
	pin.Size = D(0, 0)
	pin.Position = UDim2.fromScale(x, y)
	pin.Parent = hud
	local o = F(pin, 0, 0, w, h, bg or U.navy)
	o.Position = D(0, 0)
	o.AnchorPoint = Vector2.new(ax, ay)
	return o
end

local function pinOffset(o, px, py, ax, ay)
	local pin = o.Parent
	if pin then
		pin.Position = D(px, py)
	end
	o.AnchorPoint = Vector2.new(ax, ay)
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
	U.studOverlay(body, {
		tileSize = 16,
		alpha = 0.48,
		tint = "FFFFFF",
		zIndex = 0,
		radius = radius or 12,
	})
	return wrap, body
end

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

-- Left Wallet Stack: IQ + Wins + Rebirth (tap Rebirth to open Rebirth)
local wallet = anchor(0.015, 0.978, 0, 1, 268, 130)
wallet.BackgroundTransparency = 1

local iqCard = U.card(wallet, 0, 0, 268, 40, { bg = U.navy, stroke = U.ink, strokeWidth = 2.2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
iqCard.ZIndex = 2
U.applyPillArt(iqCard, "iq_hud")
U.dropShadow(wallet, iqCard, 999, 4, 4, 0.82)
local iqPop = Instance.new("UIScale", iqCard)
local showIQFace = require(script.Parent.Effects.Portrait)(iqCard, Art, U)
local iq = L(iqCard, "", 44, 4, 138, 32, 18, U.blue, Enum.TextXAlignment.Left)
iq.Font = U.fonts.display
iq.ZIndex = 2
local gain = L(iqCard, "", 184, 10, 72, 20, 13, U.textSecondary, Enum.TextXAlignment.Right)
gain.Font = U.fonts.body
gain.ZIndex = 2

local winCard = U.card(wallet, 0, 45, 268, 40, { bg = U.navy, stroke = U.ink, strokeWidth = 2.2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
winCard.ZIndex = 2
U.applyPillArt(winCard, "wins_hud")
U.dropShadow(wallet, winCard, 999, 4, 4, 0.82)
local winPop = Instance.new("UIScale", winCard)
local winIcon = U.icon(winCard, "trophy", 8, 4, 32, 32, 22, U.gold)
winIcon.ZIndex = 3
local wins = L(winCard, "", 44, 4, 134, 32, 18, "059669", Enum.TextXAlignment.Left)
wins.Font = U.fonts.display
wins.ZIndex = 2
local totalMult = L(winCard, "", 178, 10, 78, 20, 13, U.blue, Enum.TextXAlignment.Right)
totalMult.Font = U.fonts.display
totalMult.ZIndex = 2

local rebBody = U.card(wallet, 0, 90, 268, 40, { bg = U.navy, stroke = U.ink, strokeWidth = 2.2, radius = 999, gradTop = "FFFFFF", gradBot = "EFF4FF" })
rebBody.Name = "RebPill"
rebBody.ZIndex = 2
U.applyPillArt(rebBody, "reb_hud")
U.dropShadow(wallet, rebBody, 999, 4, 4, 0.82)
local rebPop = Instance.new("UIScale", rebBody)
local rebIcon = U.icon(rebBody, "sparkles", 8, 4, 32, 32, 22, U.purple)
rebIcon.ZIndex = 3
local reb = L(rebBody, "", 44, 4, 210, 32, 16, U.ink, Enum.TextXAlignment.Right)
reb.Font = U.fonts.display
reb.ZIndex = 2

local bank, bankBody = anchorCard(0.015, 0.785, 0, 1, 224, 36, U.gold, 999, 2.2)
U.applyPillArt(bankBody, "egg_header")
local held = L(bankBody, "", 10, 4, 204, 28, 14, U.ink)
held.Font = U.fonts.display
held.ZIndex = 2

local TILE_SZ = 92
local TILE_GAP = 8
local DOCK_W = TILE_SZ * 2 + TILE_GAP
local SHOP_H = 54
local SHOP_LIP = 4
local dockWrap = anchor(0.015, 0.41, 0, 0.5, DOCK_W, (SHOP_H + SHOP_LIP) + TILE_GAP + (TILE_SZ + 6) * 3 + TILE_GAP * 2, U.navy)
dockWrap.Name = "LeftDock"
dockWrap.BackgroundTransparency = 1
dockWrap.ClipsDescendants = false
local dockScale = Instance.new("UIScale", dockWrap)
local dockWrapLayout = Instance.new("UIListLayout")
dockWrapLayout.FillDirection = Enum.FillDirection.Vertical
dockWrapLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dockWrapLayout.Padding = UDim.new(0, TILE_GAP)
dockWrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
dockWrapLayout.Parent = dockWrap

local shopTile = U.studTile(dockWrap, "Shop", "vip", U.gold, function()
	if not U.mode then
		menu("Shop")
	elseif U.mode == "Shop" then
		U.close()
	end
end, TILE_SZ, {
	width = DOCK_W,
	height = SHOP_H,
	lip = SHOP_LIP,
	radius = 13,
	label = "SHOP",
	iconSize = 36,
	iconX = 12,
	textSize = 44,
	horizontal = true,
})
shopTile.Name = "ShopButton"
shopTile.LayoutOrder = 0
U.setPulse(shopTile, true)

local hudDock = Instance.new("Frame")
hudDock.Name = "ActionDock"
hudDock.BackgroundTransparency = 1
hudDock.ClipsDescendants = false
hudDock.Size = D(DOCK_W, (TILE_SZ + 6) * 3 + TILE_GAP * 2)
hudDock.LayoutOrder = 1
hudDock.Parent = dockWrap
local dockGrid = Instance.new("UIGridLayout")
dockGrid.CellSize = D(TILE_SZ, TILE_SZ + 6)
dockGrid.CellPadding = D(TILE_GAP, TILE_GAP)
dockGrid.FillDirection = Enum.FillDirection.Horizontal
dockGrid.SortOrder = Enum.SortOrder.LayoutOrder
dockGrid.Parent = hudDock

local tipWrap = anchor(0.015, 0.022, 0, 0, 102, 26, U.navy)
tipWrap.BackgroundTransparency = 1
local tipScale = Instance.new("UIScale", tipWrap)
local tipPill = U.pill(tipWrap, 0, 0, 102, 26, U.navy, U.ink)
tipPill.Visible = U.usesGamepad()
L(tipPill, "Y  ·  Menu", 8, 2, 86, 22, 13, U.ink)
local walletScale = Instance.new("UIScale", wallet)
local bankScale = Instance.new("UIScale", bank)
local showLevel, resizeLevel = require(script.Parent.UI.LevelBar)(hud, U, C)
local buttons = {}
local lastDockBtn = nil

local function wireHudFocus(cols)
	local rebTap = rebBody:FindFirstChild("TapShortcut")
	if #buttons == 0 then
		return
	end
	shopTile.NextSelectionDown = buttons[1]
	shopTile.NextSelectionLeft = rebTap
	shopTile.NextSelectionUp = rebTap
	for idx, btn in buttons do
		local row = math.floor((idx - 1) / cols)
		local colIdx = (idx - 1) % cols
		btn.NextSelectionLeft = if colIdx > 0 then buttons[idx - 1] else rebTap
		btn.NextSelectionRight = if colIdx < cols - 1 then buttons[idx + 1] else nil
		btn.NextSelectionUp = if row == 0 then shopTile else buttons[idx - cols]
		btn.NextSelectionDown = buttons[idx + cols] or rebTap
	end
	if rebTap then
		rebTap.NextSelectionRight = buttons[1]
		rebTap.NextSelectionUp = shopTile
		rebTap.NextSelectionDown = buttons[#buttons]
	end
end

local function updateInputMode()
	local lay = U.computeLayout(U.gui)
	local isPad = U.usesGamepad()
	tipPill.Visible = isPad and not lay.touch
	if nav then
		nav.setBillboardScale(lay.billboardScale)
	end

	local w, h = lay.w, lay.h
	local safeTop, safeSide, safeBot = lay.safeTop, lay.safeSide, lay.safeBot
	local availW, availH = lay.availW, lay.availH

	if lay.portrait then
		resizeLevel(1, true, lay)
		local y2 = safeTop
		local sWallet = math.clamp(availW / 540, 0.48, 0.85)
		local sDock = math.clamp((availW - 268 * sWallet - 10) / 292, 0.46, 0.82)
		walletScale.Scale = sWallet
		bankScale.Scale = sWallet
		dockScale.Scale = sDock
		tipScale.Scale = sWallet
		pinOffset(wallet, safeSide, y2, 0, 0)
		pinOffset(bank, safeSide, y2 + math.round(130 * sWallet) + 6, 0, 0)
		pinOffset(dockWrap, w - safeSide, y2, 1, 0)
		dockWrap.Size = D(TILE_SZ * 3 + TILE_GAP * 2, (SHOP_H + SHOP_LIP) + TILE_GAP + (TILE_SZ + 6) * 2 + TILE_GAP)
		hudDock.Size = D(TILE_SZ * 3 + TILE_GAP * 2, (TILE_SZ + 6) * 2 + TILE_GAP)
		wireHudFocus(3)
	elseif lay.landscapeTouch then
		local sWallet = math.clamp(math.min(availW / 980, (0.48 * h - 6) / 166), 0.38, 0.82)
		local sDock = math.clamp(math.min((0.54 * availH) / 262, availW / 1060), 0.38, 0.78)
		lay.corridorW = math.round(availW * 0.52)
		lay.levelOffsetX = 0
		resizeLevel(sWallet, true, lay)
		walletScale.Scale = sWallet
		bankScale.Scale = sWallet
		dockScale.Scale = sDock
		tipScale.Scale = sWallet
		pinOffset(wallet, safeSide, safeTop, 0, 0)
		pinOffset(bank, safeSide, safeTop + math.round(130 * sWallet) + 6, 0, 0)
		pinOffset(dockWrap, w - safeSide, safeTop, 1, 0)
		dockWrap.Size = D(TILE_SZ * 3 + TILE_GAP * 2, (SHOP_H + SHOP_LIP) + TILE_GAP + (TILE_SZ + 6) * 2 + TILE_GAP)
		hudDock.Size = D(TILE_SZ * 3 + TILE_GAP * 2, (TILE_SZ + 6) * 2 + TILE_GAP)
		wireHudFocus(3)
	else
		local s = math.clamp(math.min(w / 1366, h / 768), 0.62, 1.38)
		local sLeft = math.min(s, availH / 610)
		local tipH = if isPad then math.round(26 * sLeft) + 8 else 0
		local topLimit = safeTop + tipH
		local botLimit = h - safeBot - math.round(174 * sLeft)
		local freeH = math.max(120, botLimit - topLimit - 8)
		local sDock = math.min(sLeft, freeH / 376)
		local leftColW = math.max(268 * sLeft, DOCK_W * sDock)
		lay.corridorW = w - 2 * (safeSide + leftColW + 16)
		lay.levelOffsetX = 0
		resizeLevel(s, false, lay)
		walletScale.Scale = sLeft
		bankScale.Scale = sLeft
		tipScale.Scale = sLeft
		dockScale.Scale = sDock
		pinOffset(tipWrap, safeSide, safeTop, 0, 0)
		pinOffset(wallet, safeSide, h - safeBot, 0, 1)
		pinOffset(bank, safeSide, h - safeBot - math.round(130 * sLeft) - 8, 0, 1)
		pinOffset(dockWrap, safeSide, math.round((topLimit + botLimit) * 0.5), 0, 0.5)
		dockWrap.Size = D(DOCK_W, (SHOP_H + SHOP_LIP) + TILE_GAP + (TILE_SZ + 6) * 3 + TILE_GAP * 2)
		hudDock.Size = D(DOCK_W, (TILE_SZ + 6) * 3 + TILE_GAP * 2)
		wireHudFocus(2)
	end
end

U.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateInputMode)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(updateInputMode)
UIS:GetPropertyChangedSignal("TouchEnabled"):Connect(updateInputMode)
updateInputMode()
task.defer(updateInputMode)

local function replay()
	M.stopAutoHatch(true)
	U.close()
	hud.Visible = false
	stop = Intro(function()
		stop = nil
		starting = false
		send("Intro")
		hud.Visible = true
	end)
end

local function graduation(reward)
	M.stopAutoHatch(true)
	U.close()
	hud.Visible=false
	stop=Intro(function()
		stop=nil
		hud.Visible=true
		if reward then
			U.toast("A+   ·   +"..f(reward).." Wins   ·   Enter University when ready",U.gold)
		end
	end, Graduation.scene(school,reward))
end

local function arrival()
	M.stopAutoHatch(true)
	U.close()
	hud.Visible=false
	stop=Intro(function()
		stop=nil
		hud.Visible=true
	end, Arrival(d.iq,university))
end

menu = function(name, selection)
	if d and not starting and not stop and not b then
		M.show(name, d, send, replay, false, selection)
	end
end

attachHudTap(rebBody, function()
	if not U.mode then
		menu("Rebirth")
	end
end)
iqCard.Active = true
winCard.Active = true

local dockSpecs = {
	{ name = "Rewards", label = "Rewards", icon = "gift", color = U.green, skinKey = "rewards", textSize = 22 },
	{ name = "Rebirth", label = "Rebirth", icon = "sparkles", color = U.purple, skinKey = "rebirth", textSize = 22 },
	{ name = "Index", label = "Index", icon = "book", color = U.teal, iconSize = 48, iconY = 21, textSize = 24 },
	{ name = "Pets", label = "Pets", icon = "paw", color = U.gold, skinKey = "pets", textSize = 24 },
	{ name = "Settings", label = "Settings", icon = "gear", color = "5B6B88", skinKey = "settings", iconSize = 64, textSize = 21 },
	{ name = "Honors", label = "Badges", icon = "trophy", color = U.blue, skinKey = "eggs", textSize = 23 },
}
shopTile.SelectionGained:Connect(function()
	lastDockBtn = shopTile
end)
local rebTapBtn = rebBody:FindFirstChild("TapShortcut")
if rebTapBtn and rebTapBtn:IsA("GuiButton") then
	rebTapBtn.SelectionGained:Connect(function()
		lastDockBtn = rebTapBtn
	end)
end
for i, spec in dockSpecs do
	local btn = U.studTile(hudDock, spec.name, spec.icon, spec.color, function()
		menu(spec.name)
	end, TILE_SZ, {
		label = spec.label,
		skinKey = spec.skinKey,
		iconSize = spec.iconSize,
		iconY = spec.iconY,
		textSize = spec.textSize or 23,
	})
	btn.LayoutOrder = i
	btn.SelectionGained:Connect(function()
		lastDockBtn = btn
	end)
	table.insert(buttons, btn)
end
updateInputMode()

local lastBoard
local function ready()
	lastBoard = d.index
	local i = d.index
	local v = C.board(d)
	local p = U.open("Prepare", "Board " .. i .. "  ·  " .. (C.subjects[i] or "Math"))

	local tipText = if d.iq == 0
		then "Tap outside to gain IQ before racing!"
		elseif d.iq < v[1] / 4 then "Recommended: " .. f(v[1] / 4) .. " IQ for easier questions!"
		else "Each right answer deals -" .. f(d.iq) .. " HP!"
	local tipBanner = U.chalkboard(p, 16, 70, 600, 44)
	U.chalkLabel(tipBanner, tipText, 12, 4, 576, 32, 17, if d.iq < v[1] / 4 then "FDE68A" else "F8FAFC", Enum.TextXAlignment.Left)

	local iqStatHex = if d.iq == 0 then U.red elseif d.iq < v[1] / 4 then "D97706" else U.blue
	U.statCard(p, 16, 126, 192, 84, "YOUR POWER", f(d.iq) .. " IQ", iqStatHex)
	U.statCard(p, 220, 126, 192, 84, "GOAL HP", f(v[1]) .. " HP", U.pink)
	U.statCard(p, 424, 126, 192, 84, "WIN PRIZE", "+" .. v[2] .. " Wins", "D97706")

	local darkPrep = U.hasWindowArt("Prepare")
	local prepStr = if d.iq == 0
		then "0 Power right now — train IQ outside first!"
		elseif d.iq < v[1] / 4 then "Need " .. C.hits(v[1], d.iq) .. " right answers in " .. C.duration .. "s (Tip: " .. f(v[1] / 4) .. " IQ = easier)"
		else "Need " .. C.hits(v[1], d.iq) .. " right answers in " .. C.duration .. "s  ·  Ready!"
	local prepColor = if d.iq == 0 then "FCA5A5" elseif darkPrep then "F1F5F9" else U.textSecondary
	local prepNote = L(p, prepStr, 16, 220, 600, 28, 16, prepColor)
	if darkPrep then
		U.outline(prepNote, 1.5)
	end

	if d.index == 1 and d.best == #C.boards then
		B(
			p,
			if d.scale == 1 then "Try Honors" else "Honors ×" .. f(d.scale) .. " HP  /  Normal",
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

	local hintY = if (d.index == 1 and d.best == #C.boards) then 312 else 284
	local ctrlHint = L(
		p,
		if U.usesGamepad() then "Buttons / A to pick answer"
			elseif U.usesTouch() then "Tap answers fast to win!"
			else "Press keys 1–4 or click answers!",
		16,
		hintY,
		600,
		22,
		13,
		if darkPrep then "CBD8EE" else U.textMuted
	)
	if darkPrep then
		U.outline(ctrlHint, 1.2)
	end

	local startBtn = B(p, if d.iq == 0 then "Race (0 Power)" else "START RACE!", 16, 348, 292, 62, if d.iq == 0 then U.slate else U.green, function()
		U.close()
		send("Start", i)
	end, { font = U.fonts.display, textSize = if d.iq == 0 then 18 else 23, quiet = d.iq == 0 })
	local closePrepBtn = B(p, if d.iq == 0 then "Go Train IQ!" else "Later", 324, 348, 292, 62, if d.iq == 0 then U.green else U.slate, U.close, {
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
local portalAlertAt = 0
local function updatePortalVisual(campus)
	local door = campus and campus:FindFirstChild("Portal", true)
	if not door then
		return
	end
	local prompt = door:FindFirstChildOfClass("ProximityPrompt")
	local done, total = C.portalProgress(d)
	local unlocked = C.canEnterUniversity(d)
	if prompt then
		if d.university then
			prompt.ObjectText = "School"
			prompt.ActionText = if d.pending > 0 then "Collect Wins first" else "Return to School"
		elseif not unlocked then
			prompt.ObjectText = "University"
			prompt.ActionText = string.format("Locked (%d / %d)", done, total)
		elseif d.pending > 0 then
			prompt.ObjectText = "University"
			prompt.ActionText = "Collect Wins first"
		else
			prompt.ObjectText = "University"
			prompt.ActionText = "Enter University"
		end
		if not prompt:GetAttribute("PortalToastHooked") then
			prompt:SetAttribute("PortalToastHooked", true)
			prompt.Triggered:Connect(function()
				if d and not d.university and not C.canEnterUniversity(d) and os.clock() >= portalAlertAt then
					portalAlertAt = os.clock() + 1.5
					local pDone, pTotal = C.portalProgress(d)
					U.toast(string.format("Pass all %d exams first (%d / %d)!", pTotal, pDone, pTotal), U.red)
				end
			end)
		end
	end
	local lockBb = door:FindFirstChild("PortalLockBoard")
	if not lockBb then
		local lbl = Art.text(door, "", 250, 48, 6.2)
		lockBb = lbl.Parent
		lockBb.Name = "PortalLockBoard"
		lockBb.MaxDistance = 75
	end
	local textLbl = lockBb:FindFirstChildOfClass("TextLabel")
	if textLbl then
		if d.university then
			textLbl.Text = "🏫 RETURN TO SCHOOL"
			textLbl.TextColor3 = col("99F6E4")
		elseif not unlocked then
			textLbl.Text = string.format("🔒 UNIVERSITY  ·  %d / %d", done, total)
			textLbl.TextColor3 = col("FCA5A5")
		elseif d.pending > 0 then
			textLbl.Text = "💵 COLLECT +" .. f(d.pending) .. " WINS FIRST"
			textLbl.TextColor3 = col("FDE68A")
		else
			textLbl.Text = string.format("🎓 UNIVERSITY  ·  %d / %d", total, total)
			textLbl.TextColor3 = col("A7F3D0")
		end
	end
end

local function route()
	local key = d.index .. "/" .. d.pending .. "/" .. (d.best or 0) .. "/" .. tostring(d.university == true) .. "/" .. tostring(C.has(d, "VIP"))
	if key == lastRoute then
		return
	end
	lastRoute = key
	updatePortalVisual(map)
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
	U.focus(B(p, "Try Again!", 16, 332, 292, 68, U.blue, function()
		U.close()
		if near then
			ready()
		else
			U.toast("Walk up to the gate!", U.blue)
		end
	end, { font = U.fonts.display, textSize = 22 }))
	B(p, if d.pending > 0 then "Collect Wins" else "Train More IQ", 324, 332, 292, 68, U.green, function()
		U.close()
		if d.pending == 0 then
			send("Exit")
			U.toast("Tap anywhere to train IQ faster!", U.blue)
		end
	end, { font = U.fonts.display, textSize = 21 })
end

-- An accepted manual click echoes its serial. Discard stale positions if throttled.
local positions, serial = {}, 0
local function tap(position)
	serial = serial % 1000000 + 1
	positions[serial % 64] = if position then {serial, Vector2.new(position.X, position.Y)} else nil
	send("Study", serial)
end
local function context()
	if starting or not d or U.mode or stop then
		return
	end
	if near then
		ready()
	else
		tap()
	end
end

local function study(position)
	if d and not starting and not stop and not U.mode then
		tap(position)
	end
end


local lastWins, lastReb, lastDistrict, notifiedSkin
local FACULTIES = {{"Archives","CC8941"},{"Engineering","197973"},{"Astronomy","7469BE"}}
local DISTRICTS = {
	{ "Yard", "2575FC" },
	{ "Class", "D97706" },
	{ "Lab", "0EA5A4" },
	{ "Tower", "0EA5E9" },
	{ "Academy", "8B5CF6" },
}
local updateEggBoards
local function refresh()
	if not d then
		return
	end
	hud.Visible = not starting and not stop and U.mode ~= "Reveal"
	local c = P.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not r then
		nav.update(nil, map, nil, nil, true)
		worldLod.update(map, nil, U.isReduced(), true)
		if updateEggBoards then
			updateEggBoards(d, nil, true)
		end
		return
	end
	local pos = r.Position - Vector3.new(C.offset(d),0,0)
	zone = C.zone(pos.X, pos.Y, pos.Z)
	near = C.near(d.index, pos.X, pos.Y, pos.Z)
	if not starting and not stop and not b and not U.mode then
		local trigger
		lastBoard, trigger = C.boardApproach(d.index, pos.X, pos.Y, pos.Z, lastBoard)
		if trigger then ready() end
	end
	local nextSk = C.nextSkin(d)
	local skinReady = nextSk <= #C.skins and d.wins >= C.skins[nextSk][2]
	if skinReady and notifiedSkin ~= nextSk then
		if not starting and not stop and not U.mode and d.step > 6 then
			notifiedSkin = nextSk
			U.toast("Accessory ready at stand: " .. C.skins[nextSk][1] .. "!", U.pink)
		end
	elseif not skinReady then
		notifiedSkin = nil
	end

	updateMeet(C.canGraduate(d) and not starting and not stop and not U.mode and not b, C.has(d,"VIP"))
	nav.update(d, map, r, zone, starting or stop ~= nil or b ~= nil or U.inCinema or U.mode ~= nil)
	worldLod.update(map, r.Position, U.isReduced())

	iq.Text = f(d.iq) .. " IQ"
	gain.Text = "+" .. f(C.gain(d, zone)) .. (if zone and C.canTrain(d, zone) then " / tap + auto" else "/tap")
	wins.Text = f(d.wins) .. " Wins"
	totalMult.Text = "×" .. f(C.gain(d, zone) / 0.5) .. " Total"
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

	bank.Visible = d.pending > 0
	held.Text = "💵 +" .. d.pending .. " Wins waiting"

	local eqBonus, bestBonus, petBonuses = 0, 0, {}
	for _, pet in d.pets do
		local bVal = C.petBonus(pet)
		table.insert(petBonuses, bVal)
		if pet.on then
			eqBonus += bVal
		end
	end
	table.sort(petBonuses, function(x, y)
		return x > y
	end)
	for pi = 1, math.min(C.slots, #petBonuses) do
		bestBonus += petBonuses[pi]
	end

	local alerts = {}
	local _, rebNeed, ratio, eligible = C.rebirthProgress(d)
	alerts.Rebirth = eligible and d.pending == 0
	alerts.Pets = bestBonus > eqBonus
	alerts.Rewards = d.day ~= d.date
	if not alerts.Rewards then
		for qi, q in C.quests do
			if (d.progress[qi] or 0) >= q[2] and not d.claimed[tostring(qi)] then
				alerts.Rewards = true
				break
			end
		end
	end
	local rebPct = if rebNeed then math.floor(ratio * 100) else nil
	for _, btn in buttons do
		local badgeFrame = btn:FindFirstChild("Badge")
		local showAlert = alerts[btn.Name] == true
		if badgeFrame then
			badgeFrame.Visible = showAlert
		end
		if btn.Name == "Rebirth" then
			local stLbl = btn:FindFirstChild("Status")
			if stLbl and stLbl:IsA("TextLabel") then
				stLbl.Visible = true
				stLbl.Text = if rebPct ~= nil then (rebPct .. "%") else "MAX"
				stLbl.TextColor3 = col(if rebPct == nil or rebPct >= 100 then "4ADE80" elseif rebPct >= 50 then "FDE047" else "FFFFFF")
			end
		elseif btn.Name == "Index" then
			local stLbl = btn:FindFirstChild("Status")
			if stLbl and stLbl:IsA("TextLabel") then
				local _, _, totalDisc, maxDisc = C.indexCounts(d)
				stLbl.Visible = true
				stLbl.Text = totalDisc .. "/" .. maxDisc
				stLbl.TextColor3 = col(if totalDisc >= maxDisc then "4ADE80" else "CCFBF1")
			end
		end
		if btn.Name == "Rebirth" or btn.Name == "Rewards" or btn.Name == "Pets" then
			U.setPulse(btn, showAlert)
		end
	end

	local areas=if d.university then FACULTIES else DISTRICTS
	local districtIdx=math.clamp(math.ceil(d.index*#areas/#C.boards),1,#areas)
	local dist=areas[districtIdx]
	if lastDistrict ~= nil and districtIdx > lastDistrict and not starting and not stop and not U.mode then
		U.toast("Entered " .. dist[1] .. " District (" .. districtIdx .. "/" .. #areas .. ")!", dist[2])
	end
	lastDistrict = districtIdx
	if updateEggBoards then
		updateEggBoards(d, r.Position, starting or stop or U.inCinema or U.mode ~= nil)
	end
end

local modalTitle, clockLabel, timerPill, bar, hpLabel, problem, choices, busy, streakLbl, qStage, qPop
local examStreak = 0
local tileColors = { U.blue, U.purple, U.teal, "EBA31A" }

local function answer(i)
	if not b or busy or U.mode ~= "Exam" then
		return
	end
	busy = true
	send("Answer", b.id, i)
	if not b.redChoices or not table.find(b.redChoices, i) then
		U.setButtonColor(choices[i], U.gold)
	end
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
	modalTitle.Text = string.format("Board %02d  ·  %s", b.index, b.subject)
	problem.Text = b.text .. (if b.text:find("?", 1, true) then "" else " ?")
	for i, v in b.options do
		U.setCaption(choices[i], tostring(v))
		local marked = b.redChoices ~= nil and table.find(b.redChoices, i) ~= nil
		U.setButtonColor(choices[i], if marked then "DC2036" else tileColors[i])
	end
	U.focus(choices[1])
end

local function health()
	local max = b.maxHP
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
	local hpCap = L(p, "PROGRESS HP", 16, 66, 140, 18, 12, if darkExam then "E2E8F0" else U.textMuted, Enum.TextXAlignment.Left)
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
			skinKey = if i == 4 then nil else "answer" .. i,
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
		"Tap or keys 1–4  ·  Right = −" .. f(d.iq) .. " HP",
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
local bindFloors = require(script.Parent.Effects.StandFloors)
local updateFloors
local function updateStands()
	updateFloors(d)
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
local bindTraining = require(script.Parent.Effects.Training)
local bindings = {}
local updateTraining, mountCampus
local function station(anchorName, name, selection, title, range, fallback)
	local campus = map
	task.spawn(function()
		local part = campus:FindFirstChild(anchorName)
			or (fallback and campus:FindFirstChild(fallback))
			or campus:WaitForChild(fallback or anchorName)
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

mountCampus = function()
	updateEggBoards = M.mountEggBillboards(map,d)
	nav.mountCampus(map)
	if bindings[map] then
		stands, updateTraining, updateFloors = table.unpack(bindings[map])
		return
	end
	stands = {}
	updateTraining = bindTraining(map,C)
	updateFloors = bindFloors(map,C)
	bindings[map] = {stands,updateTraining,updateFloors}
	for i, v in C.zones do
		if v[6] then
			local pad = map:WaitForChild("Zone" .. i)
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "Unlock"
			prompt.ObjectText = v[1] .. "  ×" .. v[3]
			prompt.ActionText = "Unlock • " .. (if C.passPrices and C.passPrices[v[6]] then C.passPrices[v[6]] .. " R$" else "Robux")
			prompt.RequiresLineOfSight = false
			prompt.KeyboardKeyCode = Enum.KeyCode.F
			prompt.MaxActivationDistance = 8
			prompt.Enabled = d ~= nil and not C.canTrain(d, i)
			prompt.Parent = pad
			prompt.Triggered:Connect(function()
				if d and not U.mode and not C.canTrain(d, i) then menu("Training", i) end
			end)
		end
	end
	for _, name in { "Pets", "Rewards" } do
		station(name, name)
	end
	for i in C.boards do
		station("VIPCash" .. i, "VIP", i, "Get VIP", 7)
	end
	for i, egg in C.passEggs do
		local priceTag = if C.passPrices and C.passPrices[egg.key] then C.passPrices[egg.key] .. " R$" else "Robux"
		station(egg.key, "Eggs", #C.eggs + i, egg.name .. " Egg  ·  " .. priceTag, 8, egg.anchor)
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
end

RS.Feed.OnClientEvent:Connect(function(event, value, data, fight, clickId, earnedZone)
	if event == "Spark" then
		X.spark(value, data)
		return
	end
	if event == "Study" then
		if d then
			d.iq = data
			showIQFace(d.iq)
			d.step = fight
			showLevel(d)
			if U.mode == "Rebirth" then M.refreshRebirth(d) end
			local entry = clickId and positions[clickId % 64]
			local point = if entry and entry[1] == clickId then entry[2] else nil
			X.study(earnedZone, value, clickId)
			iq.Text = f(data) .. " IQ"
			if not U.isReduced() then
				iqPop.Scale = 1.11
				U.tween(iqPop, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
			end
			if value and value > 0 then
				local zoneHex = Art.colors[earnedZone] or U.blue
				U.float("+" .. f(value) .. " IQ", zoneHex, point)
			end
		end
		return
	end
	local prev = b
	d = data
	local destination = if d.university then university else school
	if destination ~= map or not updateTraining then
		map = destination
		C.displayCampus(d)
		Art.university = d.university
		lastRoute, lastBoard, notifiedSkin, lastDistrict = nil,nil,nil,nil
		if event == "Campus" then
			M.stopAutoHatch(true)
			U.close()
			if not d.university then U.toast("Welcome back to School!",U.gold) end
		end
		mountCampus()
	end
	b = fight
	U.settings = d.settings
	showLevel(d)
	if U.mode == "Rebirth" then M.refreshRebirth(d) end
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
	updateTraining(d)
	updateStands()
	refresh()
	if event=="Campus" and d.university and not stop then arrival() end
	if event == "Access" then
		if C.passEggByKey[value] then updateEggBoards = M.mountEggBillboards(map,d) end
		if U.mode == "Training" or U.mode == "Eggs" or U.mode == "VIP" or U.mode == "Pets" or U.mode == "Shop" then
			M.show(U.mode, d, send, replay, true)
		end
		if C.has(d, value) then
			U.toast("Unlocked: " .. value, U.gold)
		end
	elseif event == "Difficulty" then
		ready()
	elseif event == "Start" then
		M.stopAutoHatch(true)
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
		end
		U.cue(if hit then "correct" else "mistake")
		for i, o in choices do
			if U.getButtonColor(o) == U.gold then
				U.setButtonColor(o, if hit then U.green elseif b.redChoices then tileColors[i] else U.red)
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
				then (if C.canGraduate(d) then "15 / 15  ·  Talk to Ms. Green!" else "A+  ·  Return to your teacher!")
				else "Gate open!  ·  +" .. d.pending .. " Wins waiting",
			U.green
		)
	elseif event == "Timeout" then
		U.cue("fail")
		timeout(value)
	elseif event == "Hatched" then
		local autoDeleted = (#d.pets == 0 or d.pets[#d.pets].id ~= d.serial)
		if M.isAutoHatching() and U.mode == "Eggs" then
			local petName = C.pets[value] or "Pet"
			local rIdx = C.petRarity(value)
			local rName = C.rarity[rIdx] or "Common"
			if autoDeleted then
				U.cue("tap")
				U.toast("Auto-deleted (" .. rName .. "): " .. petName, U.slate)
			else
				U.cue("open")
				U.toast("Hatched " .. petName .. " (" .. rName .. ")!", U.rarity[rIdx] or U.green)
			end
			M.show("Eggs", d, send, replay, true)
			refresh()
		else
			M.stopAutoHatch(true)
			M.hatch(value, d, send, replay)
			refresh()
		end
	elseif event == "Ceremony" then
		graduation(value)
	elseif event == "Collected" or event == "Final" or event == "Born" then
		U.close()
		U.burst(24)
		U.cue(if event == "Final" then "graduation" else "cash")
		if event == "Final" then
			local panel = U.open("Diploma", if d.university then "★ UNIVERSITY ★" else "★ ELEMENTARY SCHOOL ★")
			local teacher = Art.teacher(nil, CFrame.Angles(0, math.pi, 0))
			U.viewport(panel, teacher, 16, 76, 190, 238, U.gold)
			local hero = U.card(panel, 220, 76, 396, 238, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
			L(hero, "A+", 16, 8, 364, 84, 72, "059669").Font = U.fonts.display
			L(hero, if d.university then "Degree awarded! You passed every course." else "Ms. Green: You passed every exam.", 16, 102, 364, 56, 19, U.ink)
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
		M.stopAutoHatch()
		U.toast(value, U.red)
	elseif event == "Outfit" then
		U.cue("cash")
		U.toast(C.skins[d.skin][1] .. " equipped  ·  ×" .. C.skins[d.skin][3] .. " IQ", U.green)
	elseif event == "Filter" then
		if U.mode == "Eggs" or U.mode == "Pets" then
			M.show(U.mode, d, send, replay, true)
		end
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
local touches = {}
UIS.InputBegan:Connect(function(input, processed)
	if stop and input.KeyCode == Enum.KeyCode.ButtonB then
		stop()
		return
	end
	if processed or starting or stop or not d then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch then
		touches[input] = {os.clock(), input.Position}
		return
	end
	local k = input.KeyCode
	if k==Enum.KeyCode.F7 and game:GetService("RunService"):IsStudio() and not b and not U.mode then
		graduation(nil)
	elseif k==Enum.KeyCode.F8 and game:GetService("RunService"):IsStudio() and not b and not U.mode then
		arrival()
	elseif table.find(numbers, k) then
		answer(table.find(numbers, k))
	elseif k == Enum.KeyCode.ButtonB and U.mode then
		M.stopAutoHatch()
		if b then
			send("Exit")
		end
		U.close()
	elseif k == Enum.KeyCode.ButtonB and not U.mode then
		if GuiService.SelectedObject and hud:IsAncestorOf(GuiService.SelectedObject) then
			GuiService.SelectedObject = nil
		end
	elseif k == Enum.KeyCode.ButtonY and not U.mode then
		if GuiService.SelectedObject and hud:IsAncestorOf(GuiService.SelectedObject) then
			GuiService.SelectedObject = nil
		else
			U.focus(lastDockBtn or shopTile)
		end
	elseif k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX then
		context()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 or k == Enum.KeyCode.ButtonR2 then
		study(if input.UserInputType == Enum.UserInputType.MouseButton1 then input.Position else nil)
	end
end)

UIS.InputEnded:Connect(function(input, processed)
	local entry = touches[input]
	touches[input] = nil
	if entry and not processed and os.clock() - entry[1] < 0.28 and (input.Position - entry[2]).Magnitude < 18 then
		study(input.Position)
	end
end)


RunService.RenderStepped:Connect(function(dt)
	nav.step()
	focusCam.step(dt, { d = d, map = map, starting = starting, stop = stop })
end)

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
