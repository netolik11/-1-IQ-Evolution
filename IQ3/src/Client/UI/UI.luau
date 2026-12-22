local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local P = Players.LocalPlayer
local playerGui = P:WaitForChild("PlayerGui")
local col = Color3.fromHex
local D = UDim2.fromOffset

local U = {
	navy = "111C3A",
	panelTop = "182852",
	cardBg = "18264C",
	cardAlt = "223466",
	track = "0A1124",
	blue = "2563EB",
	green = "16C468",
	red = "EF4444",
	pink = "EC4899",
	purple = "8B5CF6",
	gold = "F59E0B",
	cyan = "38BDF8",
	teal = "0D9488",
	slate = "475569",
	borderPrimary = "38BDF8",
	borderGold = "FBBF24",
	borderSubtle = "334155",
	borderDark = "080E1E",
	textPrimary = "FFFFFF",
	textSecondary = "CBD5E1",
	textMuted = "94A3B8",
	rarity = { "94A3B8", "34D399", "38BDF8", "C084FC", "FBBF24" },
	settings = { Sound = 3, Music = 2, Shake = true },
	glyphs = {
		brain = "🧠",
		book = "📖",
		trophy = "🏆",
		grad = "🎓",
		shirt = "👕",
		paw = "🐾",
		egg = "🥚",
		sparkles = "⚡",
		gift = "🎁",
		gear = "⚙",
		clock = "⏱",
		check = "✓",
		alert = "!",
		star = "★",
	},
}

local MODAL_W = 620
local MODAL_H = 420

-- Dedicated ScreenGuis per layer (per roblox-user-interfaces)
local function makeGui(name, order, enabled)
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.ResetOnSpawn = false
	sg.DisplayOrder = order
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	sg.Enabled = enabled
	sg.Parent = playerGui
	return sg
end

local hudGui = makeGui("CampusHUD", 5, true)
local modalGui = makeGui("CampusModal", 12, false)
local overlayGui = makeGui("CampusOverlay", 20, true)
U.gui = hudGui
U.modalGui = modalGui
U.overlayGui = overlayGui

function U.tween(o, t, props, style, dir)
	local tw = TweenService:Create(
		o,
		TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

function U.round(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = o
	return c
end

function U.stroke(o, colorHex, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = col(colorHex or U.borderDark)
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0
	s.Parent = o
	return s
end

function U.outline(o, thickness, colorHex)
	local s = o:FindFirstChild("TextOutline")
	if not s then
		s = Instance.new("UIStroke")
		s.Name = "TextOutline"
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = o
	end
	s.Color = col(colorHex or U.borderDark)
	s.Thickness = thickness or 1.8
	s.Transparency = 0.15
	return s
end

function U.gradient(o, topHex, bottomHex, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(col(topHex), col(bottomHex))
	g.Rotation = rotation or 90
	g.Parent = o
	return g
end

function U.darken(hex, k)
	return col(hex):Lerp(Color3.new(0, 0, 0), 1 - k):ToHex()
end

-- Subtle clean bottom lip + soft top lighting without cluttering inner rims
function U.depth(o, h)
	local lip = math.clamp(math.floor((h or 44) * 0.12), 3, 6)
	local edge = 1 - lip / math.max(1, h or 44)
	local g = Instance.new("UIGradient")
	g.Name = "Depth"
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(edge - 0.01, Color3.fromRGB(232, 238, 250)),
		ColorSequenceKeypoint.new(edge, Color3.fromRGB(168, 178, 206)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(145, 156, 186)),
	})
	g.Parent = o
	return lip
end

function U.frame(parent, x, y, w, h, c, r)
	local o = Instance.new("Frame")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundColor3 = col(if type(c) == "string" then c else U.navy)
	o.BorderSizePixel = 0
	if r ~= nil then
		U.round(o, r)
	else
		U.round(o, 12)
	end
	if parent then
		o.Parent = parent
	end
	return o
end

function U.label(parent, t, x, y, w, h, size, c, alignX)
	local o = Instance.new("TextLabel")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundTransparency = 1
	o.TextColor3 = col(c or U.textPrimary)
	o.Text = t or ""
	o.Font = Enum.Font.BuilderSansBold
	o.TextScaled = true
	o.TextWrapped = true
	if alignX then
		o.TextXAlignment = alignX
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size or 20
	cap.MinTextSize = 8
	cap.Parent = o
	if (size or 20) >= 22 then
		U.outline(o, 1.8)
	end
	o.Parent = parent
	return o
end

function U.chalkLabel(parent, t, x, y, w, h, size, c, alignX, font)
	local o = Instance.new("TextLabel")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundTransparency = 1
	o.TextColor3 = col(c or "F4FAF5")
	o.TextTransparency = 0.04
	o.Text = t or ""
	o.Font = font or Enum.Font.Kalam
	o.TextScaled = true
	o.TextWrapped = true
	if alignX then
		o.TextXAlignment = alignX
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size or 28
	cap.MinTextSize = 10
	cap.Parent = o
	o.Parent = parent
	return o
end

function U.chalkboard(parent, x, y, w, h, formula)
	local board = U.card(parent, x, y, w, h, {
		bg = "134834",
		stroke = "B8722C",
		strokeWidth = 3,
		radius = 14,
		gradTop = "FFFFFF",
		gradBot = "CBE5DA",
	})
	board.ClipsDescendants = true
	if formula then
		local wm = U.chalkLabel(board, formula, w - 140, 6, 124, 20, 14, "DFF7EE", Enum.TextXAlignment.Right, Enum.Font.IndieFlower)
		wm.TextTransparency = 0.8
	end
	local shelf = U.frame(board, 0, h - 6, w, 6, "B8722C", 0)
	shelf.ZIndex = 2
	return board
end

function U.card(parent, x, y, w, h, opts)
	local o = opts or {}
	local f = U.frame(parent, x, y, w, h, o.bg or U.cardBg, o.radius or 14)
	if o.stroke then
		U.stroke(f, o.stroke, o.strokeWidth or 2, o.strokeAlpha or 0)
	end
	if o.gradTop and o.gradBot then
		U.gradient(f, o.gradTop, o.gradBot, 90)
	end
	return f
end

function U.pill(parent, x, y, w, h, bgHex, strokeHex)
	local f = U.frame(parent, x, y, w, h, bgHex or U.cardBg, 999)
	if strokeHex then
		U.stroke(f, strokeHex, 2, 0)
	end
	return f
end

function U.progress(parent, x, y, w, h, fillHex, ratio)
	local track = U.frame(parent, x, y, w, h, U.track, 999)
	U.stroke(track, U.borderDark, 1.8, 0)
	track.ClipsDescendants = true
	local fill = U.frame(track, 0, 0, 0, h, fillHex or U.green, 999)
	fill.Size = UDim2.fromScale(math.clamp(ratio or 0, 0, 1), 1)
	U.gradient(fill, "FFFFFF", "D2E0FA", 90)
	return track, fill
end

function U.iconChip(parent, kind, bgHex, size, glyphColor)
	local sz = size or 32
	local r = math.max(8, math.floor(sz * 0.28))
	local chip = U.frame(parent, 0, 0, sz, sz, bgHex or U.cyan, r)
	U.stroke(chip, U.borderDark, 2, 0)
	local lbl = U.label(chip, U.glyphs[kind] or kind, 2, 1, sz - 4, sz - 4, math.floor(sz * 0.6), glyphColor or U.textPrimary)
	lbl.Font = Enum.Font.FredokaOne
	return chip
end

function U.statCard(parent, x, y, w, h, labelText, valueText, valueHex)
	local card = U.card(parent, x, y, w, h, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
	U.frame(card, 14, 0, w - 28, 3, valueHex or U.cyan, 2)
	local cap = U.label(card, labelText, 8, 8, w - 16, 18, 12, U.textMuted)
	cap.Font = Enum.Font.BuilderSansBold
	local val = U.label(card, valueText, 8, 28, w - 16, h - 36, 22, valueHex or U.cyan)
	val.Font = Enum.Font.FredokaOne
	return card, val
end

-- Audio & Feedback
local function play(file, speed, level, length, music)
	local volume = if music then U.settings.Music else U.settings.Sound
	if volume == 0 then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/" .. file
	s.PlaybackSpeed = speed
	s.Volume = level * volume / 4
	s.Parent = hudGui
	s:Play()
	task.delay(length, function()
		if s.Parent then
			U.tween(s, 0.12, { Volume = 0 })
		end
	end)
	Debris:AddItem(s, length + 0.18)
end

function U.sound(pitch, music)
	play("volume_slider.ogg", pitch, if music then 0.065 else 0.24, if music then 0.56 else 0.17, music)
end

local cues = {
	correct = { 0, 7, 12 },
	mistake = { -2, -7 },
	open = { 0, 4, 7, 12 },
	cash = { 7, 12, 16, 19, 24 },
	graduation = { 0, 4, 7, 12, 11, 14, 19, 24 },
	fail = { -1, -4, -7, -12 },
	start = { -5, 2, 7 },
}

function U.cue(name)
	if name == "launch" then
		play("impact_explosion_03.mp3", 1.4, 0.36, 1)
		play("action_falling.ogg", 1.35, 0.27, 5.4)
	elseif name == "land" then
		play("action_jump_land.mp3", 0.78, 0.62, 0.45)
	elseif name == "study" then
		play("action_jump.mp3", 1.65, 0.15, 0.1)
		U.sound(2 ^ (math.random(5, 9) / 12))
	elseif name == "tap" then
		play("action_jump_land.mp3", 1.92, 0.22, 0.1)
	else
		for j, n in cues[name] do
			task.delay((j - 1) * (if name == "correct" then 0.055 else 0.11), function()
				play("volume_slider.ogg", 2 ^ (n / 12), 0.32, 0.32)
			end)
		end
	end
end

task.spawn(function()
	local bars = { { -12, 4, 7, 12, 7 }, { -17, 2, 7, 11, 7 }, { -15, 0, 4, 9, 4 }, { -19, 0, 5, 9, 7 } }
	while hudGui.Parent do
		for _, bar in bars do
			for step = 1, 8 do
				if step == 1 or step == 5 then
					U.sound(2 ^ (bar[1] / 12), true)
				end
				if step % 2 == 1 then
					U.sound(2 ^ (bar[2 + (step - 1) / 2] / 12), true)
				end
				task.wait(0.29)
			end
		end
	end
end)

local function bindButtonMotion(b, stroke, baseThick, hoverScale, fn, icon)
	local scale = Instance.new("UIScale", b)
	b.SelectionGained:Connect(function()
		stroke.Color = col("FFFFFF")
		stroke.Thickness = baseThick + 1
	end)
	b.SelectionLost:Connect(function()
		stroke.Color = col(U.borderDark)
		stroke.Thickness = baseThick
	end)
	b.MouseEnter:Connect(function()
		U.tween(scale, 0.11, { Scale = hoverScale })
		if icon then
			U.tween(icon, 0.12, { Rotation = -8 })
		end
	end)
	b.MouseLeave:Connect(function()
		U.tween(scale, 0.11, { Scale = 1 })
		if icon then
			U.tween(icon, 0.12, { Rotation = 0 })
		end
	end)
	b.MouseButton1Down:Connect(function()
		U.tween(scale, 0.06, { Scale = 0.94 })
	end)
	b.Activated:Connect(function()
		scale.Scale = 0.92
		U.tween(scale, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
		U.cue("tap")
		if fn then
			fn()
		end
	end)
end

-- Crisp clean Roblox button (clear silhouette + depth gradient + readable text, no noisy inner frames)
function U.button(parent, t, x, y, w, h, c, fn, opts)
	local o = opts or {}
	local colorHex = c or U.blue
	local b = Instance.new("TextButton")
	b.Position = D(x or 0, y or 0)
	b.Size = D(w or 0, h or 0)
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = col(colorHex)
	b.BorderSizePixel = 0
	b.ClipsDescendants = true
	U.round(b, o.radius or 12)

	local strokeThick = if h >= 44 then 2.5 else 2
	local stroke = U.stroke(b, o.stroke or U.borderDark, strokeThick, 0)
	local lip = U.depth(b, h)

	local leftPad = 12
	if o.badge then
		local box = U.frame(b, 10, math.floor((h - lip - 28) / 2), 28, 28, U.track, 8)
		box.BackgroundTransparency = 0.35
		box.ZIndex = 2
		local bl = U.label(box, o.badge, 0, 0, 28, 28, 15, U.textPrimary)
		bl.Font = Enum.Font.FredokaOne
		bl.ZIndex = 3
		leftPad = 46
	end

	local isLight = colorHex == U.gold
	local textColor = o.textColor or (if isLight then U.track else U.textPrimary)
	local l = U.label(
		b,
		t,
		leftPad,
		1,
		w - leftPad - 12,
		h - lip - 2,
		o.textSize or 19,
		textColor,
		o.xAlign
	)
	l.Name = "Caption"
	l.Font = o.font or Enum.Font.BuilderSansBold
	l.ZIndex = 3
	if not isLight then
		U.outline(l, 1.5)
	end

	bindButtonMotion(b, stroke, strokeThick, 1.04, fn)
	if o.layoutOrder then
		b.LayoutOrder = o.layoutOrder
	end
	b.Parent = parent
	return b
end

-- Crisp visible square icon+label tile (clean inside-bounds label, no overflow clutter)
function U.squareTile(parent, name, kind, tileHex, fn, size)
	local sz = size or 66
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = D(sz, sz)
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = col(tileHex or U.blue)
	b.BorderSizePixel = 0
	U.round(b, 15)

	local stroke = U.stroke(b, U.borderDark, 2.5, 0)
	U.depth(b, sz)

	local hasLabel = name ~= ""
	local icon = U.label(
		b,
		U.glyphs[kind] or kind,
		6,
		if hasLabel then 5 else math.floor(sz * 0.16),
		sz - 12,
		if hasLabel then math.floor(sz * 0.56) else math.floor(sz * 0.68),
		math.floor(sz * 0.48),
		U.textPrimary
	)
	icon.Font = Enum.Font.FredokaOne
	icon.ZIndex = 2

	if hasLabel then
		local lbl = U.label(b, name, 4, sz - 23, sz - 8, 17, 13, U.textPrimary)
		lbl.Name = "Caption"
		lbl.Font = Enum.Font.BuilderSansBold
		lbl.ZIndex = 3
		U.outline(lbl, 1.6)
	end

	local badge = U.frame(b, sz - 12, -4, 16, 16, U.red, 999)
	badge.Name = "Badge"
	badge.ZIndex = 4
	badge.Visible = false
	U.stroke(badge, "FFFFFF", 1.5, 0)

	bindButtonMotion(b, stroke, 2.5, 1.06, fn, icon)
	b.Parent = parent
	return b
end

-- Crisp visible side action pill (Rebirth / Rewards)
function U.bannerButton(parent, name, kind, bannerHex, fn, w, h)
	local bw, bh = w or 132, h or 44
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = D(bw, bh)
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = col(bannerHex or U.purple)
	b.BorderSizePixel = 0
	U.round(b, 13)

	local stroke = U.stroke(b, U.borderDark, 2.5, 0)
	local lip = U.depth(b, bh)

	local icon = U.label(b, U.glyphs[kind] or kind, 8, 2, 28, bh - lip - 2, 20, U.textPrimary)
	icon.Font = Enum.Font.FredokaOne
	icon.ZIndex = 2

	local lbl = U.label(b, name, 38, 1, bw - 46, bh - lip - 2, 16, U.textPrimary, Enum.TextXAlignment.Left)
	lbl.Name = "Caption"
	lbl.Font = Enum.Font.BuilderSansBold
	lbl.ZIndex = 3
	U.outline(lbl, 1.6)

	local badge = U.frame(b, bw - 12, -4, 16, 16, U.red, 999)
	badge.Name = "Badge"
	badge.ZIndex = 4
	badge.Visible = false
	U.stroke(badge, "FFFFFF", 1.5, 0)

	bindButtonMotion(b, stroke, 2.5, 1.05, fn, icon)
	b.Parent = parent
	return b
end

U.railButton = U.squareTile

function U.focus(b)
	if UserInputService.GamepadEnabled then
		GuiService.SelectedObject = b
	end
end

-- Responsive scaled modal container inside CampusModal ScreenGui
local backdrop = Instance.new("TextButton")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.Text = ""
backdrop.AutoButtonColor = false
backdrop.BackgroundColor3 = col("050914")
backdrop.BackgroundTransparency = 0.42
backdrop.BorderSizePixel = 0
backdrop.Parent = modalGui

local panel = U.frame(modalGui, 0, 0, MODAL_W, MODAL_H, U.navy, 18)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
U.stroke(panel, U.borderDark, 3, 0)
U.gradient(panel, "FFFFFF", "D4DCF2", 90)
local panelScale = Instance.new("UIScale", panel)

local ACCENT = {
	Skins = U.pink,
	Pets = "D97706",
	Eggs = U.blue,
	Rebirth = U.purple,
	Rewards = U.green,
	Honors = U.purple,
	Settings = U.slate,
	Prepare = U.blue,
	Exam = U.blue,
	Result = U.red,
	Diploma = U.gold,
	Delete = U.red,
	Reveal = U.purple,
}

function U.fit()
	local v = modalGui.AbsoluteSize
	local target = math.min(1.18, math.max(0.5, (v.X - 28) / MODAL_W), math.max(0.5, (v.Y - 28) / MODAL_H))
	panelScale.Scale = target
	return target
end

modalGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(U.fit)
U.fit()

function U.close()
	modalGui.Enabled = false
	U.mode = nil
	for _, o in panel:GetChildren() do
		if o:IsA("GuiObject") then
			o:Destroy()
		end
	end
	GuiService.SelectedObject = nil
end

backdrop.Activated:Connect(function()
	if U.mode and U.mode ~= "Exam" and U.mode ~= "Reveal" then
		U.close()
	end
end)

function U.open(name, title, exit, opts)
	U.close()
	U.mode = name
	modalGui.Enabled = true
	local targetScale = U.fit()
	local o = opts or {}

	local ribbon = U.frame(panel, 12, 10, MODAL_W - 24, 44, o.accent or ACCENT[name] or U.blue, 12)
	ribbon.Name = "Header"
	U.stroke(ribbon, U.borderDark, 2, 0)
	U.depth(ribbon, 44)

	local hasBadge = o.badge ~= nil
	local titleLabel = U.label(panel, title or name, 24, 13, if hasBadge then 360 else 510, 36, 22, U.textPrimary, Enum.TextXAlignment.Left)
	titleLabel.Name = "Title"
	titleLabel.Font = Enum.Font.FredokaOne
	titleLabel.ZIndex = 3
	U.outline(titleLabel, 1.8)

	if hasBadge then
		local chip = U.pill(panel, 410, 16, 146, 30, U.navy, U.borderDark)
		chip.ZIndex = 3
		local bl = U.label(chip, "🏆 " .. o.badge, 8, 2, 130, 26, 15, U.gold)
		bl.Font = Enum.Font.FredokaOne
		bl.ZIndex = 4
	end

	local closeBtn = U.button(panel, "X", MODAL_W - 52, 14, 34, 34, U.red, exit or U.close, {
		radius = 10,
		textSize = 18,
		font = Enum.Font.FredokaOne,
	})
	closeBtn.ZIndex = 4
	U.focus(closeBtn)

	-- Optional hub quick-switch tabs right below the clean header
	if o.tabs and o.onTab then
		local tabRow = Instance.new("Frame")
		tabRow.Name = "Tabs"
		tabRow.BackgroundTransparency = 1
		tabRow.Position = D(16, 60)
		tabRow.Size = D(MODAL_W - 32, 30)
		tabRow.Parent = panel
		local tl = Instance.new("UIListLayout")
		tl.FillDirection = Enum.FillDirection.Horizontal
		tl.HorizontalFlex = Enum.UIFlexAlignment.Fill
		tl.Padding = UDim.new(0, 6)
		tl.SortOrder = Enum.SortOrder.LayoutOrder
		tl.Parent = tabRow

		for idx, tabName in o.tabs do
			local active = tabName == o.activeTab
			local tb = U.button(
				tabRow,
				tabName,
				0,
				0,
				90,
				28,
				if active then (ACCENT[tabName] or U.blue) else U.cardAlt,
				function()
					o.onTab(tabName)
				end,
				{ textSize = 13, radius = 8, layoutOrder = idx }
			)
			if o.alerts and o.alerts[tabName] then
				local dot = U.frame(tb, 0, 0, 7, 7, U.gold, 999)
				dot.AnchorPoint = Vector2.new(1, 0)
				dot.Position = UDim2.new(1, -4, 0, 4)
				dot.ZIndex = 5
			end
		end
	end

	if not U.settings.Reduced then
		panel.Position = UDim2.fromScale(0.5, 0.525)
		panelScale.Scale = targetScale * 0.95
		U.tween(panel, 0.16, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
		U.tween(panelScale, 0.16, { Scale = targetScale }, Enum.EasingStyle.Back)
	end
	return panel
end

function U.toast(t, c)
	local accent = c or U.blue
	local f = U.pill(overlayGui, 0, 0, 360, 44, U.navy, U.borderDark)
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.fromScale(0.5, 0.12)
	f.ZIndex = 30
	if U.last and U.last.Parent then
		U.last:Destroy()
	end
	U.last = f
	local dot = U.frame(f, 14, 15, 14, 14, accent, 999)
	dot.ZIndex = 31
	local lbl = U.label(f, t, 36, 4, 310, 36, 17, U.textPrimary, Enum.TextXAlignment.Left)
	lbl.Font = Enum.Font.FredokaOne
	lbl.ZIndex = 31
	local s = Instance.new("UIScale", f)
	s.Scale = 0.78
	U.tween(s, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	U.tween(f, 0.2, { Position = UDim2.fromScale(0.5, 0.085) }, Enum.EasingStyle.Back)
	Debris:AddItem(f, 2.35)
end

local pool = {}
function U.float(t, c)
	local l = table.remove(pool) or U.label(overlayGui, "", 0, 0, 190, 38, 30)
	l.Font = Enum.Font.FredokaOne
	l.ZIndex = 25
	U.outline(l, 2)
	l.Text = t
	l.TextColor3 = col(c)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	local x = math.random(38, 62) / 100
	l.Position = UDim2.fromScale(x, 0.57)
	l.Visible = true
	U.tween(l, 0.62, { Position = UDim2.fromScale(x, 0.34) })
	task.delay(0.65, function()
		l.Visible = false
		table.insert(pool, l)
	end)
end

function U.burst(n)
	if U.settings.Reduced then
		return
	end
	local palette = { "FBBF24", "34D399", "38BDF8", "C084FC" }
	for i = 1, math.min(n, 24) do
		local o = U.frame(overlayGui, 0, 0, 8, 12, palette[i % 4 + 1], 4)
		o.ZIndex = 24
		o.Position = UDim2.fromScale(0.5, 0.45)
		U.tween(
			o,
			0.8,
			{ Position = UDim2.fromScale(math.random(), math.random()), Rotation = 280, BackgroundTransparency = 1 }
		)
		Debris:AddItem(o, 0.9)
	end
end

function U.rays()
	return nil
end

function U.viewport(parent, m, x, y, w, h, accentHex)
	local stage = U.card(parent, x, y, w, h, {
		bg = if accentHex then U.darken(accentHex, 0.4) else U.cardAlt,
		stroke = accentHex or U.borderDark,
		strokeWidth = 2,
		radius = 16,
		gradTop = "FFFFFF",
		gradBot = "A8B8DC",
	})
	local v = Instance.new("ViewportFrame")
	v.Size = UDim2.fromScale(1, 1)
	v.BackgroundTransparency = 1
	v.Ambient = col("C9D6F8")
	v.LightColor = col("FFFFFF")
	v.LightDirection = Vector3.new(-1, -1.2, -1)
	v.Parent = stage
	local cam = Instance.new("Camera", v)
	v.CurrentCamera = cam
	m.Parent = v
	local f, size = m:GetBoundingBox()
	local dist = math.max(size.X * h / w, size.Y, size.Z) * 1.25
	cam.CFrame = CFrame.lookAt(f.Position + Vector3.new(-0.42, 0.22, -1) * dist, f.Position)
	return stage
end

return U
