-- Extend the Blender campus after import, using the same styles as the shop.
return function(map, C, A, rb)
	local V, F, R = rb.Vector3.new, rb.CFrame.new, rb.CFrame.Angles
	-- Keep Sky harbour rear planter cylinders strictly behind the Honor Roll leaderboards (Z = 49.92..52).
	local skyAcademy = map:FindFirstChild("Sky Academy")
	local harbour = if skyAcademy then skyAcademy:FindFirstChild("Sky harbour") else nil
	if harbour then
		for _, p in harbour:GetDescendants() do
			if p:IsA("BasePart") and p.Name == "Band" and p.Shape == rb.Enum.PartType.Cylinder then
				local pos = p.CFrame.Position
				if pos.Z >= 58 and pos.Z <= 66 and p.Size.Z >= 20 then
					local dia = if p.Size.X < 2 then 12.25 else 12
					p.Size = V(p.Size.X, dia, dia)
				elseif pos.Z >= 44 and pos.Z <= 52 and math.abs(pos.X) >= 100 and p.Size.Z >= 20 then
					local dia = if p.Size.X < 2 then 16.25 else 16
					p.Size = V(p.Size.X, dia, dia)
				end
			end
		end
	end
	if map:FindFirstChild("VIPCash1") then return end
	local function label(...)
		local l = A.text(...)
		l.FontFace = rb.Font.new("rbxasset://fonts/families/FredokaOne.json")
		return l
	end
	local neon = rb.Enum.Material.Neon
	local function disc(group, name, x, y, z, width, height, color, lit, solid)
		return A.part(group, name, V(height, width, width), F(x,y,z) * R(0,0,math.pi/2),
			color, if lit then neon else nil, solid, rb.Enum.PartType.Cylinder)
	end
	local function anchor(name, x, y, z, caption, height)
		local part = A.part(map, name, V(1,1,1), F(x,y,z), "FFFFFF")
		part.Transparency = 1
		part.CastShadow = false
		label(part, caption, 152, 38, height).Parent.MaxDistance = 26
	end
	-- Position the eight study bays in two rows.
	for i,v in C.zones do
		local pad = map["Zone"..i]
		local old = pad.CFrame.Position
		local dx = V(v[4]-old.X,0,0)
		for _,p in map:GetChildren() do
			if p.Name == "Mat" and (p.CFrame.Position-old).Magnitude < 0.2 then
				p.CFrame += dx
				p.Size = V(0.25,11,11)
			end
		end
		pad.CFrame += dx
		pad.Size = V(0.24,12,12)
		for _,p in map["Target"..i]:GetChildren() do
			if p:IsA("BasePart") then p.CFrame += dx end
		end
		local bay = map["Study courts"][string.format("Bay %02d", i)]
		for _,p in bay:GetChildren() do
			local x = p.CFrame.Position.X
			p.CFrame += V(v[4] + (x-old.X)*0.75 - x,0,0)
			if p.Size.X > 10 then p.Size *= V(0.75,1,1) end
		end
	end
	local gallery = map["Honor stands"]
	A.part(gallery, "Terrace", V(17,6.9,59), F(80,3.45,4), "A3B8EB", nil, true)
	for _, side in { -1, 1 } do
		for j = 0, 5 do
			local top = 3.7 + (j + 1) * 3.2 / 6
			A.part(gallery, "Steps", V(1.51,top,6), F(63.25+j*1.5,top/2,4+side*26), "EBF4FF", nil, true)
		end
	end
	for i = 11, 15 do
		local z = -16 + (i - 11) * 10
		local m = A.copy("Look" .. i, gallery)
		local base = F(80,10.15,z) * R(0,math.pi/2,0)
		for _, p in m:GetChildren() do
			p.CFrame = base * p.CFrame
			p.Anchored = true
			p.CanCollide = false
		end
		disc(gallery, "Pedestal",80,7.03,z,7,0.25,m.Torso.Color:ToHex(),false,true)
		disc(gallery, "Rim",80,7.16,z,6.6,0.05,m.Tie.Color:ToHex(),true,false)
		anchor("Look" .. i,78,9.9,z,C.skins[i][1] .. "  ×" .. C.skins[i][3],5)
	end
	for i in C.boards do
		local x,z = C.vipPad(i)
		local pad = map["Cash" .. i]:Clone()
		pad.Name = "VIPCash" .. i
		pad.CFrame = F(x,0.26,z)
		pad.Color = rb.Color3.fromHex("8D46E8")
		pad.SurfaceGui.TextLabel.Text = "VIP"
		pad.Parent = map
		label(pad, "VIP WINS", 154, 38, 3.2).Parent.MaxDistance = 45
		A.part(map, "VIP trim", V(11.7,0.18,9.7), F(x,0.16,z), "E6BCFF", neon)
	end
	for _,egg in C.passEggs do
		local x = egg.x
		local group = map.Hatchery[egg.name]
		disc(group,"Plinth",x,0.5,42,12,1,"28365D",false,true)
		disc(group,"Halo",x,1.1,42,10,0.25,egg.color,true,false)
		disc(group,"Foot",x,1.65,42,7,1,"42689F",false,true)
		anchor(egg.key,x,3,37,egg.name .. " Egg • " .. (if egg.price then egg.price .. " R$" else "Robux") .. "\n" .. C.pets[egg.kind],9)
	end
end
