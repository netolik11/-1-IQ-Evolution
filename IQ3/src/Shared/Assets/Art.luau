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
-- Blender export library. Models are stored in local coordinates.
local library = game:GetService("ReplicatedStorage"):WaitForChild("Library")
-- Advanced uniforms use the same head accessories in both rigs and previews.
local styles = {
	[11] = { "126B74", "6BFFCA", "Wings" },
	[12] = { "AC3B1F", "FFD052", "Sun" },
	[13] = { "613DB5", "F8A2FF", "Prism" },
	[14] = { "183F8E", "60DEFF", "Visor" },
	[15] = { "241A43", "FFCB56", "Crown" },
}
local function decorate(m, style, preview)
	local coat, glow, motif = table.unpack(style)
	for _, p in m:GetChildren() do
		if p.Name == "Pin" or p.Name == "Honor" then
			p:Destroy()
		elseif p.Name == "Torso" or p.Name == "Jacket" or p.Name == "Arm" or p.Name == "Cap" then
			p.Color = rgb(coat)
		elseif p.Name == "Tie" or p.Name == "Mortarboard" or p.Name == "Brim" then
			p.Color = rgb(glow)
			p.Material = Enum.Material.Neon
		end
	end
	local origin = if preview then m.Head.CFrame * F(0, 0.2, 0) else F()
	local function gem(x, y, z, w, h, angle)
		part(m, motif, V(w, h, 0.18), origin * F(x, y, z) * CFrame.Angles(0, 0, angle), glow, Enum.Material.Neon)
	end
	if motif == "Visor" then
		gem(0, 0, -0.81, 1.9, 0.26, 0)
	elseif motif == "Prism" then
		gem(0, 1.38, 0, 0.56, 0.56, math.pi / 4)
	elseif motif == "Crown" then
		for i = -2, 2 do
			gem(i * 0.34, 1.16, -0.58, 0.2, if i % 2 == 0 then 0.76 else 0.44, -i * 0.1)
		end
	elseif motif == "Sun" then
		for i = -3, 3 do
			local a = i * 0.44
			gem(math.sin(a) * 1.25, 0.5 + math.cos(a) * 0.9, 0, 0.14, 0.54, -a)
		end
	else
		for _, side in { -1, 1 } do
			for j = 0, 2 do
				gem(side * (1.12 - j * 0.12), 0.86 + j * 0.18, 0, 0.62, 0.12, side * 0.52)
			end
		end
	end
end
function A.copy(name, parent)
	local kind, index = name:match("^(%a+)(%d+)$")
	local style = (kind == "Uniform" or kind == "Look") and styles[tonumber(index)]
	local m = library:WaitForChild(if style then kind .. "10" else name):Clone()
	if style then
		m.Name = name
		decorate(m, style, kind == "Look")
	end
	m.Parent = parent
	return m
end
function A.book(parent, cf, col)
	local m = A.copy("Atlas")
	for _, p in m:GetChildren() do
		p.CFrame = cf * p.CFrame
		if p.Name == "Cover" then
			p.Color = rgb(col)
		end
		p.Parent = parent
	end
	m:Destroy()
end
function A.pet(parent, id)
	if id ~= 16 and id ~= 17 then return A.copy("Pet" .. id, parent) end
	local m = A.copy(if id == 16 then "Pet6" else "Pet11")
	local accent = if id == 16 then "FF9238" else "A496FF"
	m.Name = "Pet" .. id
	m.PrimaryPart.Color = rgb(accent)
	for i = 1, 7 do
		local angle = i * math.pi * 2 / 7
		local cf = m.PrimaryPart.CFrame * F(0.73 * math.cos(angle), 1.15, 0.73 * math.sin(angle))
		part(m, "Halo", V(0.18, 0.18, 0.18), cf, accent, Enum.Material.Neon, false, Enum.PartType.Ball)
	end
	m.Parent = parent
	return m
end
function A.teacher(parent, cf)
	local m = A.copy("MsGreen")
	m:PivotTo(cf * F(0, 3.22, 0))
	m.Parent = parent
	return m
end
function A.equipBook(char)
	if char:FindFirstChild("StudyBook") then
		return
	end
	local hand = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
	if not hand then
		return
	end
	local m = A.copy("StudyBook")
	local spine = m.PrimaryPart
	local grip = F(-0.24, -hand.Size.Y / 2 + 0.19, -0.58) * CFrame.Angles(math.rad(23), 0, -0.12)
	m:PivotTo(hand.CFrame * grip)
	for _, part in m:GetChildren() do
		part.Massless = true
		part.CastShadow = false
		if part ~= spine then
			local w = Instance.new("WeldConstraint")
			w.Part0 = spine
			w.Part1 = part
			w.Parent = part
		end
		part.Anchored = false
	end
	local motor = Instance.new("Motor6D")
	motor.Name = "ReadGrip"
	motor.Part0 = hand
	motor.Part1 = spine
	motor.C0 = grip
	motor.Parent = spine
	m.Parent = char
end
function A.outfit(char, id)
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
	local m = A.copy("Uniform" .. id)
	m.Name = "Uniform"
	for _, p in m:GetChildren() do
		local body = p.Name == "Jacket" or p.Name == "Tie" or p.Name == "Pack"
		local base = if body then torso else head
		local offset = p.CFrame
		if body then
			local stretch = torso.Size / V(2, 2, 1)
			p.Size *= stretch
			offset = F(offset.Position * stretch) * offset.Rotation
		end
		p.CFrame = base.CFrame * offset
		p.Massless = true
		p.Anchored = false
		p.CanQuery = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = base
		weld.Part1 = p
		weld.Parent = p
	end
	m.Parent = char
end
return A
