-- Camera-local effects. None of the debris is collidable, replicated or queryable.
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local lighting = game.Lighting
local rgb = Color3.fromHex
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
		local tint = if index<=5 then "FFBD65" elseif index<=10 then "61FFE5" else "E3B4FF"
		local fragments = {}
		for x = -2, 2 do
			for y = -1, 1 do
				local side = if x == 0 then (if y==0 then 1 else -1) else math.sign(x)
				local cf = face.CFrame * F(x*face.Size.X/5,y*face.Size.Y/3,0)
				local p = piece(burst,"Panel",cf,V(face.Size.X/5-.06,face.Size.Y/3-.05,.32),face.Color:ToHex(),Enum.Material.Wood)
				table.insert(fragments, {p,cf,V(side*(14+math.random()*10),10+6*y,-5-math.random()*11),side})
			end
		end
		for _, side in {-1,1} do
			for j = 1,2 do
				local cf = if j==1 then F(side*24.7,9,z+1.55) else F(side*13,17.53,z+1.33)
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
					f[1].CFrame = (f[2] + f[3]*time + V(0,-35*time*time,0)) * R(time*5,f[4]*time*4,-time*3)
					f[1].Transparency = clamp((time-.23)/.55)
				end
			end
		end)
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
		local eggs, emitters, holograms = {}, {}, {}
		local function addEgg(group)
			local center = group:WaitForChild("Band").CFrame.Position
			local pieces = {}
			for _, p in group:GetChildren() do
				if p:IsA("BasePart") and p.Position.Y>2.2 then
					pieces[p] = F(-center) * p.CFrame
				end
			end
			table.insert(eggs,{center,pieces})
		end
		local hatchery = map:WaitForChild("Hatchery")
		for _,v in C.eggs do addEgg(hatchery:WaitForChild(v[1])) end
		for _,v in C.passEggs do addEgg(hatchery:WaitForChild(v.name)) end
		local portal = map:WaitForChild("Graduation arch"):WaitForChild("Portal")
		emitters[portal] = dust(portal,"DE89FF",true)
		for i in C.boards do
			local vip = map:WaitForChild("VIPCash"..i)
			emitters[vip] = dust(vip,"CE8CFF",false)
		end
		for i in C.courts do
			local m = map:WaitForChild("Target"..i)
			local pivot = m:WaitForChild("Heart").Position
			-- Rotate only the raised crystal, leaving the ground runes level.
			local pieces = {}
			for _, p in m:GetChildren() do
				if p.Name~="Rune" then pieces[p] = F(-pivot)*p.CFrame end
			end
			table.insert(holograms,{pivot,pieces})
		end
		local tone = lighting:WaitForChild("CampusTone")
		local sky = lighting:FindFirstChildOfClass("Atmosphere")
		local oldIndex, phase = nil, 0
		while task.wait(.05) do
			local camera = workspace.CurrentCamera
			if not camera then continue end
			local pos = camera.CFrame.Position
			local char = game.Players.LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local quiet = reduced() or U.inCinema
			local t = os.clock()
			local travel = if U.inCinema or not root then 0 else -root.Position.Z
			local science = clamp((travel-174)/52)
			local space = clamp((travel-334)/52)
			phase += (science+space-phase)*.16
			local a,b = math.min(phase,1), math.max(phase-1,0)
			tone.TintColor = rgb("FFFCF6"):Lerp(rgb("E2FAFF"),a):Lerp(rgb("F6E5FF"),b)
			lighting.ClockTime = 15 - a*2.2 + b*5
			lighting.OutdoorAmbient = rgb("A4C4E2"):Lerp(rgb("94CBDB"),a):Lerp(rgb("AB96DB"),b)
			if sky then
				sky.Color = rgb("D7EAFF"):Lerp(rgb("B4F0FA"),a):Lerp(rgb("BFACFF"),b)
				sky.Haze = .75 + b*.38
			end
			for part, emitter in emitters do
				emitter.Enabled = not quiet and (pos-part.Position).Magnitude<65
			end
			for _, group in {eggs,holograms} do
				for i, row in group do
					if (pos-row[1]).Magnitude>86 then continue end
					local spin = if quiet then F() else F(0,.29*math.sin(1.75*t+i),0)*R(0,t*.78+i,0)
					for p,cf in row[2] do p.CFrame = F(row[1])*spin*cf end
				end
			end
			local grade = root and tonumber(root.CollisionGroup:match("^Grade(%d+)$"))
			local index = if grade then grade-1 else 0
			local on = index>0 and index<=#C.boards and math.abs(travel+C.boardZ(index))<52
			if on and oldIndex~=index then
				for _, item in arrows do
					item[1].CFrame = F(0,0,C.boardZ(index))*item[2]
					item[1].Color = rgb(if index<=5 then "FFBD65" elseif index<=10 then "32DACC" else "B482FF")
				end
				oldIndex=index
			end
			for _, item in arrows do
				item[1].Transparency = if not on then 1 elseif quiet then .33 else .41+.34*math.cos(t*7-item[3]*1.2)
			end
		end
	end)
	return X
end
