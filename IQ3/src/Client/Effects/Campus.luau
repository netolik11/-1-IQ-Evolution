-- Camera-local effects. None of the debris is collidable, replicated or queryable.
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local lighting = game.Lighting
local rgb = Color3.fromHex
local tints={"FFAC53","FFCF64","56D7BC","72CAFF","D7A2FF"}
local facultyColors={"FFCD79","73E7CF","ACBFFF"}
local neon = Enum.Material.Neon
local function clamp(n)
	n = math.clamp(n, 0, 1)
	return n*n*(3-2*n)
end
return function(U, A, C)
	local map = workspace:WaitForChild("Map")
	local X = {}
	local function reduced()
		return U.settings.Reduced or game:GetService("GuiService").ReducedMotionEnabled
	end
	X.reduced = reduced
	local function piece(parent, name, cf, size, color, mat)
		local p = A.part(parent, name, size, cf, color, mat)
		p.CanQuery = false
		p.CastShadow = false
		return p
	end
	function X.trail(body)
		local trail = Instance.new("Trail")
		trail.Name = "Wake"
		for i = 0,1 do
			local a = Instance.new("Attachment")
			a.Position = V((i-.5)*.61, -.23, .41)
			a.Parent = body
			trail["Attachment"..i] = a
		end
		trail.Lifetime = .3
		trail.MinLength = .13
		trail.WidthScale = NumberSequence.new(1,0)
		trail.Transparency = NumberSequence.new(.33,1)
		trail.Color = ColorSequence.new(body.Color, rgb("F9F6FF"))
		trail.LightEmission = .82
		trail.FaceCamera = true
		trail.Enabled = false
		trail.Parent = body
	end

	local function dust(p, tint, portal)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Enabled = false
		emitter.Rate = if portal then 9 else 4
		emitter.Lifetime = NumberRange.new(1.2, 2.1)
		emitter.Speed = NumberRange.new(1.4, 3.6)
		emitter.SpreadAngle = Vector2.new(12, 12)
		emitter.RotSpeed = NumberRange.new(-55,55)
		emitter.Size = NumberSequence.new(.55,0)
		emitter.LightEmission = .96
		emitter.Color = ColorSequence.new(rgb(tint), rgb("FFF8DD"))
		emitter.Parent = p
		return emitter
	end

	-- Play the same animation from the original face even after the HUD hides it.
	function X.breakGate(face, index)
		if reduced() then return end
		local burst = A.model(workspace, "Gate release")
		game.Debris:AddItem(burst, 1.4)
		local z = C.boardZ(index)
		local zone=math.ceil(index/3)
		local campusX=if face.CFrame.X>1900 then C.universityX else 0
		local tint=if campusX==0 then tints[zone] else facultyColors[math.ceil(index/5)]
		local fragments = {}
		for x = -2, 2 do
			for y = -1, 1 do
				local side = if x == 0 then (if y==0 then 1 else -1) else math.sign(x)
				local cf = face.CFrame * F(x*face.Size.X/5,y*face.Size.Y/3,0)
				local p = piece(burst,"Panel",cf,V(face.Size.X/5-.06,face.Size.Y/3-.05,.32),if zone<=2 then face.Color:ToHex() else tint,({Enum.Material.Wood,Enum.Material.WoodPlanks,Enum.Material.Glass,Enum.Material.Metal,Enum.Material.Marble})[zone])
				table.insert(fragments, {p,cf,V(side*(10+zone*2+math.random()*8),8+zone+6*y,-5-math.random()*11),side})
			end
		end
		for _, side in {-1,1} do
			for j = 1,2 do
				local cf = if j==1 then F(side*24.7,9,z+1.55) else F(side*13,17.53,z+1.33)
				cf+=V(campusX,0,0)
				local bar = piece(burst,"Pulse",cf,if j==1 then V(1,17,.27) else V(26,1,.27),tint,neon)
				U.tween(bar,.57,{Transparency=1, CFrame=cf+V(0,1.6,0)})
			end
		end
		local flash = Instance.new("PointLight")
		flash.Range, flash.Brightness, flash.Color = 22, 3.5, rgb(tint)
		flash.Parent = fragments[8][1]
		U.tween(flash,.42,{Brightness=0})
		task.spawn(function()
			local time = 0
			while time < .85 and burst.Parent do
				time += game:GetService("RunService").Heartbeat:Wait()
				for _, f in fragments do
					f[1].CFrame = (f[2] + f[3]*time + V(0,(-43+4*zone)*time*time,0)) * R(time*5,f[4]*time*4,-time*3)
					f[1].Transparency = clamp((time-.23)/.55)
				end
			end
		end)
	end

	local function buildMilestones(campus, offsetX, arches)
		local existing = campus:FindFirstChild("Milestones")
		if existing then
			existing:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = "Milestones"
		folder.Parent = campus

		for i, spec in arches do
			local title, accent, lz = spec[1], spec[2], spec[3]
			local arch = Instance.new("Model")
			arch.Name = "Arch" .. i
			arch.Parent = folder
			for _, side in { -1, 1 } do
				local colBase = piece(arch, "Base", F(offsetX + side * 23.5, 0.7, lz), V(3.0, 1.4, 2.8), "D6E2F5", Enum.Material.Marble)
				colBase.CanCollide, colBase.CanQuery, colBase.CanTouch, colBase.CastShadow = false, false, false, false
				local pillar = piece(arch, "Column", F(offsetX + side * 23.5, 9.5, lz), V(2.4, 17.0, 2.2), "EFF5FF", Enum.Material.SmoothPlastic)
				pillar.CanCollide, pillar.CanQuery, pillar.CanTouch, pillar.CastShadow = false, false, false, false
				local cap = piece(arch, "Capital", F(offsetX + side * 23.5, 18.3, lz), V(3.0, 0.8, 2.8), "D6E2F5", Enum.Material.Marble)
				cap.CanCollide, cap.CanQuery, cap.CanTouch, cap.CastShadow = false, false, false, false
				local finial = piece(arch, "Finial", F(offsetX + side * 23.5, 21.4, lz), V(1.6, 1.6, 1.6), accent, neon)
				finial.CanCollide, finial.CanQuery, finial.CanTouch, finial.CastShadow = false, false, false, false
			end
			local lintel = piece(arch, "Lintel", F(offsetX, 19.8, lz), V(50.0, 1.6, 2.4), "1E2E52", Enum.Material.SmoothPlastic)
			lintel.CanCollide, lintel.CanQuery, lintel.CanTouch, lintel.CastShadow = false, false, false, false
			local trim = piece(arch, "Trim", F(offsetX, 20.8, lz), V(46.0, 0.4, 2.6), accent, neon)
			trim.CanCollide, trim.CanQuery, trim.CanTouch, trim.CastShadow = false, false, false, false
			local sign = piece(arch, "Sign", F(offsetX, 22.3, lz), V(22.0, 2.6, 1.4), "1E2E52", Enum.Material.SmoothPlastic)
			sign.CanCollide, sign.CanQuery, sign.CanTouch, sign.CastShadow = false, false, false, false
			A.text(sign, string.upper(title), 480, 90, nil, Enum.NormalId.Front).TextColor3 = rgb(accent)
			A.text(sign, string.upper(title), 480, 90, nil, Enum.NormalId.Back).TextColor3 = rgb(accent)
		end
	end

	-- Slots follow a single player. A late arrival can still see the active speed strip.
	task.spawn(function()
		local lane = A.model(workspace,"Runway")
		local arrows = {}
		for i=1,5 do
			for _, s in {-1,1} do
				local p = piece(lane,"Chevron",F(0,-10,0),V(4.75,.057,.73),"B9FFFF",neon)
				arrows[#arrows+1] = {p, F(2.13*s,.235,-4.1*i)*R(0,-s*.48,0),i}
			end
		end
		local eggs, emitters = {}, {}
		local function addEgg(group)
			local center = group:WaitForChild("Band").CFrame.Position
			local pieces = {}
			local showcase = group:FindFirstChild("ShowcasePet")
			if showcase then
				for _, p in showcase:GetDescendants() do
					if p:IsA("BasePart") then
						p.CastShadow = false
						pieces[p] = F(-center) * p.CFrame
					end
				end
			else
				for _, p in group:GetChildren() do
					if p:IsA("BasePart") and (p.Name=="Crown" or p.Name=="Base" or p.Name=="Shell" or p.Name=="Band") then
						p.CastShadow = false
						pieces[p] = F(-center) * p.CFrame
					end
				end
			end
			for _, desc in group:GetDescendants() do
				if desc:IsA("ParticleEmitter") then
					desc:SetAttribute("OrigRate", desc:GetAttribute("OrigRate") or desc.Rate)
				elseif desc:IsA("PointLight") or desc:IsA("SpotLight") or desc:IsA("SurfaceLight") then
					desc:SetAttribute("OrigRange", desc:GetAttribute("OrigRange") or desc.Range)
				elseif desc:IsA("BillboardGui") then
					desc.MaxDistance = math.max(desc.MaxDistance, 85)
				end
			end
			table.insert(eggs,{center,pieces,showcase~=nil})
		end
		local hatchery = map:WaitForChild("Hatchery")
		for _,v in C.school.eggs do addEgg(hatchery:WaitForChild(v[1])) end
		for _,v in C.school.passEggs do addEgg(hatchery:WaitForChild(v.name)) end
		local uni = workspace:WaitForChild("University")
		local hall = uni:WaitForChild("Hatchery")
		for _,v in C.university.eggs do addEgg(hall:WaitForChild(v[1])) end
		for _,v in C.university.passEggs do addEgg(hall:WaitForChild(v.name)) end
		buildMilestones(map, 0, {
			{ "Yard", "2575FC", -43 },
			{ "Class", "D97706", C.boardZ(4) + 13 },
			{ "Lab", "0EA5A4", C.boardZ(7) + 13 },
			{ "Tower", "0EA5E9", C.boardZ(10) + 13 },
			{ "Academy", "8B5CF6", C.boardZ(13) + 13 },
			{ "Graduation", "F59E0B", C.boardZ(15) - 14 },
		})
		buildMilestones(uni, C.universityX, {
			{ "Archives", "CC8941", -43 },
			{ "Engineering", "197973", C.boardZ(6) + 13 },
			{ "Astronomy", "7469BE", C.boardZ(11) + 13 },
			{ "Honors Hall", "F59E0B", C.boardZ(15) - 14 },
		})
		local exit = uni:WaitForChild("Dimension"):WaitForChild("Portal")
		emitters[exit] = dust(exit,"59FFE1",true)
		local portal = map:WaitForChild("Dimension"):WaitForChild("Portal")
		emitters[portal] = dust(portal,"DE89FF",true)
		for i in C.boards do
			local vip = map:WaitForChild("VIPCash"..i)
			emitters[vip] = dust(vip,"CE8CFF",false)
		end
		local tone = lighting:WaitForChild("CampusTone")
		local sky = lighting:FindFirstChildOfClass("Atmosphere")
		local inNexus=false
		local oldIndex, phase, emitAcc = nil, 0, 0
		game:GetService("RunService").RenderStepped:Connect(function(dt)
			local camera = workspace.CurrentCamera
			if not camera then return end
			local pos = camera.CFrame.Position
			local char = game.Players.LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local quiet = reduced() or U.inCinema
			local t = os.clock()
			if root and (root.Position.X>1900)~=inNexus then
				inNexus=root.Position.X>1900
				oldIndex=nil
				if not U.inCinema and not U.schoolAudio("rift") then U.cue("lift") end
			end
			local travel = if U.inCinema or not root then 0 else -root.Position.Z
			local goal=0
			if inNexus then
				goal=2*clamp((travel-190)/37)+2*clamp((travel-350)/37)
			else
				for j=1,4 do goal+=clamp((travel-96*j-20)/40) end
			end
			phase+=(goal-phase)*(1-math.exp(-3*math.min(dt,.1)))
			local k=math.min(4,1+math.floor(phase))
			local a=phase-k+1
			local function grade(list) return rgb(list[k]):Lerp(rgb(list[k+1]),a) end
			tone.TintColor=grade(if inNexus then {"FFF3DD","FFF7EB","E9FFFA","E7F1FF","EBE6FF"} else {"FFFCF6","FFEFD8","E1FAFB","E4F0FF","F7E9FF"})
			local times=if inNexus then {15.6,15.1,14.3,16.6,17.7} else {14.5,16.15,13.15,16.4,17.85}
			lighting.ClockTime=times[k]+a*(times[k+1]-times[k])
			lighting.OutdoorAmbient=grade({"A4C4E2","C6B7A4","91BFCB","99B6D8","A399D6"})
			if sky then
				sky.Color=grade({"B9E4FF","FFDBB2","BCF5F4","A9DBFF","CFB8FA"})
				sky.Haze=.65+phase*.09
			end
			emitAcc += dt
			if emitAcc >= .1 then
				emitAcc = 0
				for part, emitter in emitters do
					emitter.Enabled = not quiet and (pos-part.Position).Magnitude<65
				end
			end
			for i, row in eggs do
				if (pos-row[1]).Magnitude>86 then continue end
				local speed = if row[3] then 1.05 else .57
				local bob = if row[3] then .18*math.sin(1.9*t+i) else .15*math.sin(1.75*t+i)
				local spin = if quiet then F() else F(0,bob,0)*R(0,t*speed+i,0)
				for p,cf in row[2] do p.CFrame = F(row[1])*spin*cf end
			end
			local grade = root and tonumber(root.CollisionGroup:match("^Grade(%d+)$"))
			local index = if grade then grade-1 else 0
			local on = not U.inCinema and index>0 and index<=#C.boards and math.abs(travel+C.boardZ(index))<52
			if on and oldIndex~=index then
				for _, item in arrows do
					item[1].CFrame = F(if inNexus then C.universityX else 0,0,C.boardZ(index))*item[2]
					item[1].Color = rgb(if inNexus then facultyColors[math.ceil(index/5)] else tints[math.ceil(index/3)])
				end
				oldIndex=index
			end
			for _, item in arrows do
				item[1].Transparency = if not on then 1 elseif quiet then .33 else .41+.34*math.cos(t*7-item[3]*1.2)
			end
		end)
	end)
	return X
end
