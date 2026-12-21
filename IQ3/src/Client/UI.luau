local P = game.Players.LocalPlayer
local T = game:GetService("TweenService")
local input = game:GetService("UserInputService")
local gui = Instance.new("ScreenGui")
gui.Name = "HonorRoll"
gui.ResetOnSpawn = false
gui.DisplayOrder = 6
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = P:WaitForChild("PlayerGui")
local U = {
	gui = gui,
	navy = "1D3056",
	blue = "296FDD",
	green = "09895B",
	red = "DC3753",
	pink = "C54384",
	purple = "774ECB",
	gold = "BE6911",
	settings = { Sound = 3, Music = 2, Shake = true },
}
local col = Color3.fromHex
local D = UDim2.fromOffset
function U.tween(o, t, props)
	local tw = T:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
function U.round(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = o
end
function U.frame(parent, x, y, w, h, c)
	local o = Instance.new("Frame")
	o.Position = D(x, y)
	o.Size = D(w, h)
	o.BackgroundColor3 = col(c or U.navy)
	o.BorderSizePixel = 0
	U.round(o)
	o.Parent = parent
	return o
end
function U.label(parent, t, x, y, w, h, size, c)
	local o = Instance.new("TextLabel")
	o.Position = D(x, y)
	o.Size = D(w, h)
	o.BackgroundTransparency = 1
	o.TextColor3 = col(c or "FFFFFF")
	o.Text = t
	o.Font = Enum.Font.GothamBold
	o.TextScaled = true
	o.TextWrapped = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size or 23
	cap.MinTextSize = 6
	cap.Parent = o
	o.Parent = parent
	return o
end
-- The shipped volume chime has a G4 fundamental. Transpose it in semitones.
local function play(file, speed, level, length, music)
	local volume = if music then U.settings.Music else U.settings.Sound
	if volume == 0 then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/" .. file
	s.PlaybackSpeed = speed
	s.Volume = level * volume / 4
	s.Parent = gui
	s:Play()
	task.delay(length, function()
		if s.Parent then
			U.tween(s, 0.12, { Volume = 0 })
		end
	end)
	game.Debris:AddItem(s, length + 0.18)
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
		play("action_jump_land.mp3", 1.92, 0.23, 0.1)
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
	while gui.Parent do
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
function U.edge(frame, color)
	local outline = Instance.new("UIStroke", frame)
	outline.Thickness = 2
	outline.Color = col(color)
	outline.Transparency = 0.19
	local shine = Instance.new("UIGradient", frame)
	shine.Color = ColorSequence.new(col("FFFFFF"), col("98ACD8"))
	shine.Rotation = 76
end
function U.button(parent, t, x, y, w, h, c, fn)
	local b = Instance.new("TextButton")
	b.Position = D(x, y)
	b.Size = D(w, h)
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = col(c)
	U.round(b, 11)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = col("0D1835")
	stroke.Thickness = 2
	stroke.Parent = b
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(col("FFFFFF"), col("D4DEF8"))
	g.Rotation = 90
	g.Parent = b
	local l = U.label(b, t, 5, 3, w - 10, h - 6, 22)
	l.Name = "Caption"
	local scale = Instance.new("UIScale", b)
	b.SelectionGained:Connect(function()
		stroke.Color = col("FFDC61")
		stroke.Thickness = 4
	end)
	b.SelectionLost:Connect(function()
		stroke.Color = col("0D1835")
		stroke.Thickness = 2
	end)
	b.MouseEnter:Connect(function()
		U.tween(scale, 0.12, { Scale = 1.035 })
	end)
	b.MouseLeave:Connect(function()
		U.tween(scale, 0.12, { Scale = 1 })
	end)
	b.Activated:Connect(function()
		scale.Scale = 0.94
		U.tween(scale, 0.13, { Scale = 1 })
		U.cue("tap")
		fn()
	end)
	b.Parent = parent
	return b
end
function U.focus(b)
	if input.GamepadEnabled then
		game:GetService("GuiService").SelectedObject = b
	end
end
local shade = U.frame(gui, 0, 0, 1, 1, "09132B")
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundTransparency = 0.29
shade.ZIndex = 5
shade.Visible = false
shade.Active = true
local panel = U.frame(shade, 0, 0, 600, 380)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
U.edge(panel, "78D4FF")
local scale = Instance.new("UIScale", panel)
function U.fit()
	local v = gui.AbsoluteSize
	scale.Scale = math.min(1.25, (v.X - 14) / 600, (v.Y - 10) / 380)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(U.fit)
U.fit()
function U.close()
	shade.Visible = false
	U.mode = nil
	for _, o in panel:GetChildren() do
		if o:IsA("GuiObject") then
			o:Destroy()
		end
	end
	game:GetService("GuiService").SelectedObject = nil
end
function U.open(name, title, exit)
	U.close()
	U.mode = name
	shade.Visible = true
	U.fit()
	local titleLabel = U.label(panel, title, 25, 10, 495, 44, 30, "FFDD73")
	titleLabel.Name = "Title"
	titleLabel.Font = Enum.Font.FredokaOne
	local b = U.button(panel, "×", 542, 9, 46, 44, U.red, exit or U.close)
	U.focus(b)
	if not U.settings.Reduced then
		panel.Position = UDim2.fromScale(0.5, 0.54)
		U.tween(panel, 0.18, { Position = UDim2.fromScale(0.5, 0.5) })
	end
	return panel
end
function U.toast(t, c)
	local f = U.frame(gui, 0, 0, 300, 47, c or U.blue)
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.fromScale(0.5, 0.18)
	f.ZIndex = 30
	if U.last then
		U.last:Destroy()
	end
	U.last = f
	U.label(f, t, 6, 4, 288, 39, 19)
	U.tween(f, 0.18, { Position = UDim2.fromScale(0.5, 0.13) })
	game.Debris:AddItem(f, 2.15)
end
local pool = {}
function U.float(t, c)
	local l = table.remove(pool) or U.label(gui, "", 0, 0, 168, 36, 26)
	l.ZIndex = 25
	l.TextStrokeTransparency = 0.05
	l.Text = t
	l.TextColor3 = col(c)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	local x = math.random(36, 64) / 100
	l.Position = UDim2.fromScale(x, 0.59)
	l.Visible = true
	U.tween(l, 0.66, { Position = UDim2.fromScale(x, 0.32) })
	task.delay(0.68, function()
		l.Visible = false
		table.insert(pool, l)
	end)
end
function U.burst(n)
	if U.settings.Reduced then
		return
	end
	for i = 1, n do
		local o = U.frame(gui, 0, 0, 8, 15, ({ "FFDA63", "6FFFD8", "E294FF", "FF8599" })[i % 4 + 1])
		o.ZIndex = 24
		o.Position = UDim2.fromScale(0.5, 0.45)
		U.tween(
			o,
			0.85,
			{ Position = UDim2.fromScale(math.random(), math.random()), Rotation = 330, BackgroundTransparency = 1 }
		)
		game.Debris:AddItem(o, 1)
	end
end
function U.viewport(parent, m, x, y, w, h)
	local v = Instance.new("ViewportFrame")
	v.Position = D(x, y)
	v.Size = D(w, h)
	v.BackgroundColor3 = col("35487A")
	U.round(v)
	v.Parent = parent
	local cam = Instance.new("Camera", v)
	v.CurrentCamera = cam
	m.Parent = v
	local f, size = m:GetBoundingBox()
	local dist = math.max(size.X * h / w, size.Y, size.Z) * 1.25
	cam.CFrame = CFrame.lookAt(f.Position + Vector3.new(-0.42, 0.22, -1) * dist, f.Position)
	return v
end
return U
