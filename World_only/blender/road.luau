local A = require(game.ReplicatedStorage.Shared.Art)
local C = require(game.ReplicatedStorage.Shared.Config)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local N = Enum.Material.Neon
local function build()
	local map = A.model(workspace, "Map")
	local function box(x, y, z, w, h, d, c, solid)
		return A.part(map, "Campus", V(w, h, d), F(x, y, z), c, nil, solid)
	end
	local function sign(p, t, front)
		return A.text(p, t, 620, 135, 0, if front then Enum.NormalId.Front else Enum.NormalId.Back)
	end
	local school = C.schoolZ
	box(0, -2, -260, 228, 3.8, 684, "71D987", true)

	box(0, 0.025, (school - 46) / 2, 52, 0.13, -46 - school, "EBF4FF", true)
	local function trim(x, y, z, w, h, d, c)
		return A.part(map, "Light", V(w, h, d), F(x, y, z), c, N)
	end
	for _, s in { -1, 1 } do
		-- A tall continuous boundary on both sides of the course.
		local wall = box(s * 27, 12, (school - 46) / 2, 2, 25, -school - 46, "7CD6F7", true)
		wall.Name = "SideWall" .. s
		wall.Transparency = 0.63
		box(s * 27, 1, (school - 46) / 2, 2.3, 2, -school - 46, "33497C")
		trim(s * 27, 24.5, (school - 46) / 2, 2.3, 0.46, -school - 46, "95FFFF")
		for j = 4, 25 do
			local z = 34 - j * 23
			local x = s * (if z > -48 then 96 else 46 + math.sin(j) * 8)
			box(x, 4, z, 2.6, 8, 2.6, "9C6344")
			A.ball(map, F(x, 10, z), V(13, 13, 13), if j % 3 == 0 then "FFB2C2" else "27BF8B")
			A.ball(map, F(x - 4, 8, z + 2), V(9, 9, 9), if j % 3 == 0 then "FFDAE1" else "83DB66")
			A.ball(map, F(x + 3, 2, z + 1), V(7, 5, 7), "3BBD7D")
			if z < -55 then
				local peak = box(83 * s, 6, z, 32, 38 + 12 * math.sin(j), 33, "69BBD8")
				box(83 * s, 6 + peak.Size.Y / 2, z, 32.2, 3, 33.2, "7DDE9F")
			end
		end
		-- Brick wings, cream stone cornice, inset windows and open double doors
		for k = 0, 1 do
			local x = s * (22 + 33 * k)
			local z = school - 10 + 4 * k
			local height = if k == 0 then 36 else 29
			local wing = box(x, height / 2, z, 33, height, 20, "D27654", true)
			wing.Material = Enum.Material.Brick
			box(x, height, z, 34, 1.7, 21, "FFE7C6")
			box(x, height + 1, z, 34, 0.65, 21, "323B6D")
			for j = 0, 2 do
				for floor = 0, 2 do
					local y = 5 + floor * 9
					local xx = x + (j - 1) * 10
					box(xx, y, z + 10, 7.8, 6.8, 0.65, "FFE8CA")
					box(xx, y, z + 10.45, 7, 6, 0.36, "4D96BB")
					box(xx, y, z + 10.69, 0.29, 6, 0.2, "F9F2DF")
					box(xx, y + 1, z + 10.69, 7, 0.23, 0.2, "F9F2DF")
					box(xx, y - 3.4, z + 10.5, 8.3, 0.48, 1.4, "F9F2DF")
				end
			end
		end
		box(s * 5.5, 6, school, 1, 12, 1, "FFF4D6", true)
		box(s * 5, 5, school + 2.3, 0.48, 10, 4.5, "5C7187", true)
		box(s * 5, 5.5, school + 2.3, 0.55, 8, 3.8, "A5DCF4").Transparency = 0.38
		for j = 1, 4 do
			box(s * 11, 1.5, school + 3 * j, 1.6, 3, 3.2, "FAE3BB")
		end
	end
	box(0, 24, school - 9, 12, 24, 18, "CC684B", true).Material = Enum.Material.Brick
	box(0, 36, school - 9, 13, 2, 19, "FFEACE")
	box(0, 10, school - 12, 12, 20, 1, "34477A", true)
	box(0, 17, school, 35, 8, 2.3, "4D3043")
	sign(box(0, 17, school + 1.25, 34, 7, 0.4, "FFE9BD"), "ELEMENTARY SCHOOL").TextColor3 = Color3.fromHex("27304C")
	A.part(
		map,
		"Clock",
		V(0.65, 9, 9),
		F(0, 29, school + 0.4) * R(0, math.pi / 2, 0),
		"FFF5D5",
		nil,
		false,
		Enum.PartType.Cylinder
	)
	box(0, 30, school + 1, 0.32, 2.8, 0.3, "213353")
	box(1, 29, school + 1, 2.2, 0.33, 0.3, "213353")
	sign(box(0, 42, school - 5, 48, 9, 3, "273970"), "★   FINAL EXAM   ★").TextColor3 = Color3.fromHex("FFDC57")
	for j = 1, 5 do
		local z = C.boardZ(3 * j - 2) - 16
		for _, s in { -1, 1 } do
			local color = ({ "FF8054", "FF79B0", "37DFCD", "627BFF", "FFD23D" })[j]
			box(s * 31, 13, z, 1, 26, 1, "2A4169")
			local flag = box(s * 31, 21, z, 7.5, 10, 0.35, color)
			A.text(flag, string.format("★%02d", j), 270, 310, 0, Enum.NormalId.Back)
		end
	end
	local teacher = A.teacher(map, F(-6, 0, school + 8))
	A.text(teacher.Head, "Show me what you learned!", 208, 42, 3)
	for j = 1, 3 do
		box(0, 0.17 * j, school + 7 - j * 2, 9, 0.34 * j, 2.1, "D6DFE7", true)
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = V(6, 0.22, 6)
	spawn.Anchored = true
	spawn.Transparency = 1
	spawn.Duration = 0
	spawn.CFrame = F(0, 0.18, 4)
	spawn.Parent = map
	for i, v in C.zones do
		local x, z = v[4], v[5]
		local color = A.colors[i]
		local pad = A.part(
			map,
			"Zone" .. i,
			V(0.24, 14, 14),
			F(x, 0.13, z) * R(0, 0, math.pi / 2),
			color,
			N,
			false,
			Enum.PartType.Cylinder
		)
		A.part(
			map,
			"Mat",
			V(0.25, 13, 13),
			F(x, 0.15, z) * R(0, 0, math.pi / 2),
			"405083",
			nil,
			false,
			Enum.PartType.Cylinder
		)
		A.text(
			pad,
			v[1] .. "  ×" .. v[3] .. "\n" .. (if i == 1 then "Study here!" else v[2] .. " Rebirths"),
			138,
			40,
			7
		)
		local m = A.model(map, "Target" .. i)
		local f = F(x, 3, z - 2)
		if i <= 2 then
			A.book(m, f, color)
			if i == 2 then
				A.book(m, f * F(0, -0.8, 0), "ED668C")
			end
		elseif i == 3 then
			A.part(m, "Calc", V(4, 5, 0.6), f, "FFBF31")
			A.part(m, "Screen", V(3, 1, 0.25), f * F(0, 1.6, 0.4), "243352")
			for j = -1, 1 do
				for k = -1, 1 do
					A.part(m, "Key", V(0.71, 0.68, 0.22), f * F(j, k - 0.6, 0.44), "FFFFFF")
				end
			end
		elseif i == 4 or i == 6 then
			for j = 1, if i == 4 then 1 else 3 do
				local cf = f * F((j - 1) * 1.1, (j - 1) * 0.66, -j)
				A.part(m, "Monitor", V(5, 3.5, 0.55), cf, "333A65")
				sign(A.part(m, "LED", V(4.5, 3, 0.18), cf * F(0, 0, 0.31), color, N), "  " .. (2 ^ i) .. " GB  ")
			end
			A.part(m, "Keys", V(5, 0.3, 2), f * F(0, -2, 1), "4E5675")
		elseif i == 5 then
			for j = -1, 1 do
				A.ball(m, f * F(j * 2, 0, 0), V(2, 2, 2), A.colors[3 + j])
				A.part(m, "Tube", V(0.7, 2, 0.7), f * F(j * 2, 1, 0), "F4FFFF", N)
			end
		else
			for j = 1, 10 do
				A.ball(m, f * F(math.sin(j) * 1.4, math.cos(j) * 1.2, math.sin(j * 3)), V(2, 2, 2), color)
			end
			if i == 8 then
				A.part(m, "Orbit", V(0.15, 7, 7), f * R(0, 0, 1.2), "FFE08C", N, false, Enum.PartType.Cylinder)
			end
		end
	end
	for i, b in C.boards do
		local z = C.boardZ(i)
		local tier = math.min(5, math.ceil(i / 3))
		local big = i % 5 == 0
		local col = ({ "AE6742", "FB759B", "3CD6BC", "568AFF", "FFCE39" })[tier]
		local m = A.model(map, "Board" .. i)
		local w = if big then 26 else 21
		for _, side in { -1, 1 } do
			A.part(m, "Post", V(0.8, 8, 0.7), F(side * (w / 2 - 1), 4, z), col)
			local pole = box(22 * side, 4, z, 1.6, 8 + i * 0.2, 1.6, "FFBC38")
			box(22 * side, pole.Size.Y / 2 + 4, z, 1.66, 1.5, 1.66, "FF8793")
			if big then
				A.ball(m, F(side * w / 2, 10, z), V(2, 2, 2), "FFD447")
			end
		end
		local gate = box(0, 12, z, 52, 25, 1.3, col, true)
		gate.Name = "Gate" .. i
		gate.Transparency = 0.75
		gate.CastShadow = false
		local px, pz = C.pad(i)
		local pad = box(px, 0.26, pz, 11, 0.4, 9, "FFBF23", true)
		pad.Name = "Cash" .. i
		trim(px, 0.16, pz, 11.7, 0.18, 9.7, "FFEF75")
		A.text(pad, "+ WINS", 460, 264, 0, Enum.NormalId.Top)
		box(0, 18.2, z, 52, 1.3, 2.4, "233965")
		trim(0, 17.5, z, 52, 0.22, 2.44, col)
		for _, side in { -1, 1 } do
			local x = side * 24.7
			box(x, 9, z, 2.6, 18, 2.7, "293D70")
			trim(x, 9, z + 1.4, 0.44, 16, 0.13, col)
			box(side * 25, 0.14, z - 16, 1.3, 0.15, 32, col)
			box(side * 10, 0.13, z - 16, 0.28, 0.09, 32, "AED3F5")
			for j = 1, 2 do
				local arrow = box(side * 1.35, 0.15, z - 9 - j * 5, 3.5, 0.08, 0.86, col)
				arrow.CFrame *= R(0, -side * 0.55, 0)
			end
			for j = 1, 3 do
				A.part(m, "Wing", V(9, 0.48, 0.3), F(side * 17, 3 + j * 2.3, z + 0.75) * R(0, 0, side * 0.18), col, N)
			end
		end
		A.part(m, "Frame", V(w, 11, 1), F(0, 7, z), col, if tier >= 4 then N else Enum.Material.SmoothPlastic)
		local p = A.part(
			m,
			"Face",
			V(w - 0.8, 10.2, 0.22),
			F(0, 7, z + 0.84),
			({ "22504D", "D4ECFF", "203961", "2B235A", "58357C" })[tier]
		)
		A.text(
			p,
			string.format(
				"%02d   %s\n%s   •   %s HP\n%s IQ    /    +%d Wins",
				i,
				C.subjects[i] or "Math",
				C.levels[b[3]],
				C.f(b[1]),
				C.f(b[1] / 4),
				b[2]
			),
			690,
			330,
			0,
			Enum.NormalId.Back
		)
		if big then
			A.text(p, if i == 15 then "★  FINAL EXAM  ★" else "★  MILESTONE  ★", 172, 30, 7)
		end
	end
	for i = 1, 6 do
		local p = box(-9 + i * 2.6, 1.1, -13, 0.95, 0.1, 1, "FFFFFF")
		p.Transparency = 1
		A.text(p, ({ "×", "÷", "π", "+", "√", "=" })[i], 28, 28, 9)
		p.Name = "Symbol" .. i
	end
	return map
end
return build
