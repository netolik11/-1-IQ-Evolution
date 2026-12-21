return function(room, A, V, F, R)
	local pos = V
	local function box(parent, x, y, z, w, h, d, c)
		return A.part(parent, "Prop", V(w, h, d), F(x, y, z), c)
	end
	local index = 0
	box(room, 0, -0.1, 0, 34, 0.2, 25, "9EB4C0")
	box(room, 0, 12, 0, 34, 0.3, 25, "EDE3CF")
	for _, s in { -1, 1 } do
		box(room, s * 17, 6, 0, 0.3, 12, 25, "F4DEB2")
		for j = -1, 1 do
			local x = s * 16.7
			box(room, x, 6.8, 6 * j, 0.26, 6, 5.2, "FCFAE5")
			box(room, x - s * 0.16, 6.8, 6 * j, 0.18, 5.55, 4.78, "ABDDF5")
			box(room, x - s * 0.3, 7.5, 6 * j, 0.14, 0.23, 5, "FFFFFF")
			A.part(room, "Light", V(6, 0.14, 2), F(pos(s * 7, 11.76, j * 7)), "FFFFF2", Enum.Material.Neon)
		end
	end
	for i = -4, 4 do
		box(room, i * 4, 0.012, 0, 0.028, 0.02, 25, "738897")
	end
	for j = -3, 3 do
		box(room, 0, 0.012, j * 4, 34, 0.02, 0.026, "738897")
	end
	box(room, 0, 6, -12, 34, 12, 0.4, "F9E5BF")
	box(room, 0, 6, 12, 34, 12, 0.4, "F9E5BF")
	box(room, 0, 5.7, -11.65, 18, 6.9, 0.44, "8C563A")
	local chalk = box(room, 0, 5.7, -11.34, 17.3, 6.3, 0.2, "2A6050")
	A.text(chalk, "FINAL   EXAM", 660, 200, 0, Enum.NormalId.Back)
	box(room, 12, 4.5, -11.6, 4.7, 9, 0.6, "AB7346")
	box(room, 12, 6, -11.22, 2.2, 3, 0.22, "ADE4FB")
	box(room, -12, 6, -11.5, 4.4, 6, 0.28, "FFFEDE")
	for j = 1, 4 do
		box(room, -12, 8 - j, -11.25, 3.3, 0.45, 0.23, A.colors[j])
	end
	A.part(
		room,
		"Clock",
		V(0.3, 2.5, 2.5),
		F(pos(0, 10.4, -11.3)) * R(0, math.pi / 2, 0),
		"FFFFFF",
		nil,
		false,
		Enum.PartType.Cylinder
	)
	box(room, 0, 10.87, -11, 0.09, 0.96, 0.12, "252340")
	box(room, 0.34, 10.5, -11, 0.72, 0.12, 0.12, "252340")
	box(room, -6, 1.42, -8, 8, 2.8, 3, "AD7145")
	box(room, -6, 2.9, -8, 8.5, 0.24, 3.3, "EDB077")
	for i = 1, 3 do
		box(room, -8, 3 + i * 0.23, -8, 2.4, 0.23, 1.4, A.colors[i])
	end
	local function person(x, z, c)
		local m = A.model(room, "Faculty" .. index)
		box(m, x, 3, z, 2, 2, 1, c)
		box(m, x, 4.8, z, 1.73, 1.6, 1.4, "FFBF89")
		for _, i in { -1, 1 } do
			box(m, x + i * 0.48, 1.15, z, 0.85, 2, 1, "262F59").Name = if i == 1 then "Shoe" else "Leg"
			box(m, x + i * 0.38, 4.9, z - 0.72, 0.22, 0.31, 0.09, "273056")
			box(m, x + i * 1.32, 3, z, 0.59, 1.85, 0.72, c).Name = if i == 1 then "Arm" else "Sleeve"
		end
		box(m, x, 5.63, z, 2, 0.38, 1.6, "60383C")
		box(m, x, 4.49, z - 0.72, 0.47, 0.1, 0.07, "542841")
		return m
	end

	for _, z in { 0, 6.6 } do
		for _, x in { -8, 0, 8 } do
			index += 1
			box(room, x, 2.65, z - 1.95, 5.6, 0.24, 2.7, "E7AD71")
			box(room, x, 1.72, z, 2.6, 0.26, 2.45, "BF854F")
			box(room, x, 2.51, z + 1.13, 2.6, 1.6, 0.26, "C98D5E")
			for _, s in { -1, 1 } do
				box(room, x + 2.37 * s, 1.26, z - 2, 0.21, 2.6, 0.83, "606E7C")
				box(room, x + 1.06 * s, 0.83, z, 0.19, 1.66, 0.72, "606E7C")
			end
			if x ~= 0 or z ~= 0 then
				local m = person(x, z, A.colors[index + 1])
				if index == 3 then
					for k = 1, 3 do
						box(m, x, 2.15 + k * 0.45, z - 0.52, 2, 0.16, 0.08, "2E2632")
					end
					A.ball(m, F(pos(x, 5.58, z)), V(2.25, 1.2, 1.8), "FFD044")
				end
				box(room, x, 2.81, z - 1.95, 2, 0.04, 2, "FFFFFF")
				box(room, x + 0.7, 3.4, z - 1.85, 0.13, 1.3, 0.14, "FFBB2B").CFrame *= R(0.3, 0, 0.47)
				local arm = m.Arm
				arm.CFrame *= F(0, 0, -0.65) * R(0.95, 0, 0)
			end
		end
	end
end
