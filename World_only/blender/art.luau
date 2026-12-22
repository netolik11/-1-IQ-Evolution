local A = {}
local V, F = Vector3.new, CFrame.new
local rgb = Color3.fromHex
A.colors = { "57CEF5", "62EDAC", "57ABFF", "BF8AFF", "FFCE47", "FF799B", "35D7CF", "FE904C", "7983FF", "D888FF" }
function A.part(parent, name, size, cf, color, material, solid, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = rgb(color)
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end
local part = A.part
function A.ball(parent, cf, size, color)
	return part(parent, "Orb", size, cf, color, nil, false, Enum.PartType.Ball)
end
function A.model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
function A.text(p, str, w, h, offset, face)
	local g = Instance.new(if face then "SurfaceGui" else "BillboardGui")
	if face then
		g.Face = face
		g.CanvasSize = Vector2.new(w, h)
	else
		g.Size = UDim2.fromOffset(w, h)
		g.StudsOffsetWorldSpace = V(0, offset, 0)
		g.MaxDistance = 45
	end
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = rgb("FFFFFF")
	l.TextStrokeColor3 = rgb("182348")
	l.TextStrokeTransparency = 0.12
	l.TextScaled = true
	l.Text = str
	l.Parent = g
	g.Parent = p
	return l
end
function A.book(parent, cf, col)
	for _, i in { -1, 1 } do
		local f = cf * CFrame.Angles(0, 0, i * 0.27) * F(i * 1.55, 0, 0)
		part(parent, "Cover", V(3.2, 0.24, 4.6), f * F(0, -0.25, 0), col)
		part(parent, "Pages", V(3, 0.45, 4.35), f, "FFF9D8")
		for j = -2, 2 do
			part(parent, "Ink", V(2, 0.03, 0.105), f * F(0, 0.24, j * 0.62), "84A6D6")
		end
	end
end
function A.pet(parent, id)
	local m = A.model(parent, "Buddy")
	local color = A.colors[(id - 1) % 10 + 1]
	local function block(size, x, y, z, c)
		return part(m, "Detail", size, F(x, y, z), c)
	end
	local body = block(if id == 1 then V(0.94, 1.8, 0.94) else V(1.55, 1.38, 1.24), 0, 0, 0, color)
	m.PrimaryPart = body
	for _, i in { -1, 1 } do
		A.ball(m, F(i * 0.28, 0.04, -body.Size.Z / 2), V(0.21, 0.33, 0.15), "152046")
		A.ball(m, F(i * 0.28, 0.11, -body.Size.Z / 2 - 0.07), V(0.08, 0.09, 0.07), "FFFFFF")
		if id == 6 or id == 8 or id == 11 or id == 12 then
			A.ball(m, F(i * 0.56, 0.67, 0), V(0.49, if id == 12 then 1.1 else 0.52, 0.48), color)
		end
		if id == 6 or id == 7 then
			block(V(0.53, 0.51, 0.05), i * 0.28, 0.06, -0.59, "FFF2A9")
		end
	end
	block(V(0.24, 0.07, 0.1), 0, -0.21, -body.Size.Z / 2, "482545")
	if id <= 2 then
		block(V(body.Size.X + 0.05, 0.38, body.Size.Z + 0.05), 0, 0.68, 0, "FF8799")
	elseif id == 3 or id == 5 then
		block(V(1.35, 0.19, 1.17), 0, 0.72, 0, "FFF7DA")
		block(V(0.25, 1.4, 1.3), -0.69, 0, 0, "914669")
	elseif id == 4 or id == 9 or id == 14 then
		for j = -1, 1 do
			block(V(0.24, 0.19, 0.14), j * 0.37, -0.48, -0.61, "FFFFFF")
		end
		A.ball(m, F(0, 0.83, 0), V(0.36, 0.36, 0.36), "FEC253")
	elseif id == 10 or id >= 13 then
		for i = 1, 5 do
			A.ball(m, F(math.sin(i * 1.26) * 0.65, 0.73, math.cos(i * 1.26) * 0.48), V(0.64, 0.62, 0.62), "FF98DC")
		end
	else
		block(V(1.37, 0.13, 1.37), 0, 0.89, 0, "283259")
		block(V(0.84, 0.26, 0.84), 0, 0.73, 0, "283259")
	end
	return m
end
function A.outfit(char, id, preview)
	local old = char:FindFirstChild("Uniform")
	if old then
		old:Destroy()
	end
	if id == 1 then
		return
	end
	local head = char:FindFirstChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not head or not torso then
		return
	end
	local m = A.model(char, "Uniform")
	local col = A.colors[id]
	local function add(base, f, size, c)
		local p = part(m, "UniformPart", size, base.CFrame * f, c)
		if not preview then
			p.Massless = true
			p.Anchored = false
			p.CanQuery = false
			local w = Instance.new("WeldConstraint")
			w.Part0 = base
			w.Part1 = p
			w.Parent = p
		end
	end
	add(torso, F(), torso.Size + V(0.13, 0.08, 0.14), col)
	add(torso, F(0, 0, -torso.Size.Z / 2 - 0.11), V(0.29, torso.Size.Y, 0.1), "FFF4CC")
	add(torso, F(0, 0, torso.Size.Z / 2 + 0.4), V(1.58, 1.75, 0.82), "343863")
	add(head, F(0, 0.68, 0), V(2.38, 0.14, 2.25), col)
	add(head, F(0, 0.85, 0), V(1.56, 0.4, 1.56), "23274E")
	for j = 1, math.ceil(id / 2) do
		add(head, F((j - (math.ceil(id / 2) + 1) / 2) * 0.3, 1.14, 0), V(0.21, 0.22, 0.21), "FFC34F")
	end
end
-- Shared model for the private classroom and the finish line.
function A.teacher(parent, cf)
	local m = A.model(parent, "MsGreen")
	local function piece(n, x, y, z, w, h, d, c, angle)
		return part(m, n, V(w, h, d), cf * F(x, y, z) * CFrame.Angles(0, 0, angle or 0), c)
	end
	local skin, hair, green = "FFCA9B", "512F28", "318268"
	local torso = piece("Jacket", 0, 3.22, 0, 2.17, 2.28, 1.18, green)
	m.PrimaryPart = torso
	piece("Blouse", 0, 3.99, 0.605, 0.68, 0.7, 0.05, "FFF5DF")
	piece("Head", 0, 5.31, 0, 1.93, 1.8, 1.55, skin)
	A.ball(m, cf * F(0, 6.18, -0.12), V(2.24, 0.95, 1.99), hair)
	A.ball(m, cf * F(0.14, 6.74, -0.53), V(1.35, 1.38, 1.35), hair)
	piece("Bridge", 0, 5.37, 0.865, 0.3, 0.085, 0.12, "221D29")
	piece("Mouth", 0, 4.89, 0.8, 0.46, 0.09, 0.05, "903841")
	for i = 1, 3 do
		piece("Button", 0, 3.68 - i * 0.41, 0.61, 0.12, 0.12, 0.07, "F8D083")
	end
	for _, s in { -1, 1 } do
		piece("Lapel", s * 0.42, 3.85, 0.65, 0.25, 1.17, 0.1, "1F604D", -s * 0.54)
		piece("Hair", s * 0.91, 5.74, -0.2, 0.25, 0.92, 1.5, hair)
		piece("Eye", s * 0.43, 5.35, 0.81, 0.14, 0.23, 0.07, "17172C")
		piece("Brow", s * 0.43, 5.77, 0.83, 0.49, 0.08, 0.07, hair, s * 0.16)
		for _, t in { -1, 1 } do
			piece("Frame", s * 0.43, 5.36 + t * 0.25, 0.9, 0.74, 0.07, 0.09, "201D2B")
			piece("Frame", s * 0.43 + t * 0.34, 5.36, 0.9, 0.07, 0.52, 0.09, "201D2B")
		end
		piece(if s == 1 then "Arm" else "Sleeve", s * 1.42, 3.28, 0, 0.65, 2.08, 0.89, green, s * 0.19)
		piece(if s == 1 then "Hand" else "Fist", s * 1.62, 2.08, 0, 0.61, 0.55, 0.72, skin)
		piece(if s == 1 then "Leg" else "Pants", s * 0.56, 1.3, 0, 0.94, 2.02, 1, green)
		piece(if s == 1 then "Shoe" else "Heel", s * 0.56, 0.25, 0.11, 0.94, 0.45, 1.33, "26243A")
	end
	return m
end
return A
