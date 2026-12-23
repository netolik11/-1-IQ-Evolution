local U = require(script.Parent.Parent.UI.UI)
local C = require(game.ReplicatedStorage.Shared.Config)
local A = require(game.ReplicatedStorage.Shared.Assets.Art)
local P = game.Players.LocalPlayer
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
return function(done)
	local char = P.Character
	local cam = workspace.CurrentCamera
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not cam or not humanoid or humanoid.Health <= 0 or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChild("Head") then
		done()
		return
	end
	local controls = {}
	local actions = game:GetService("ContextActionService")
	function controls:Disable()
		actions:BindActionAtPriority("ExamMovement", function()
			return Enum.ContextActionResult.Sink
		end, false, 3000, unpack(Enum.PlayerActions:GetEnumItems()))
		char.Humanoid:Move(Vector3.zero)
	end
	function controls:Enable()
		actions:UnbindAction("ExamMovement")
	end
	local room = A.model(workspace, "MyClass")
	U.inCinema = true
	if U.releaseFace then U.releaseFace(char) end
	U.silenceScore()
	local barsGui = Instance.new("ScreenGui")
	barsGui.Name = "SkyAcademyBars"
	barsGui.DisplayOrder = 29
	barsGui.ResetOnSpawn = false
	barsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	barsGui.ScreenInsets = Enum.ScreenInsets.None
	barsGui.Parent = U.gui.Parent
	for _, y in { 0, 0.935 } do
		local bar = U.frame(barsGui, 0, 0, 0, 0, "081427", 0)
		bar.Size = UDim2.fromScale(1, 0.065)
		bar.Position = UDim2.fromScale(0, y)
	end

	local cinema = Instance.new("ScreenGui")
	cinema.Name = "SkyAcademyCinema"
	cinema.DisplayOrder = 30
	cinema.ResetOnSpawn = false
	cinema.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	cinema.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	cinema.Parent = U.gui.Parent
	local layer = U.frame(cinema, 0, 0, 0, 0)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 22
	layer.Size = UDim2.fromScale(1, 1)
	local reduced = U.settings.Reduced or game:GetService("GuiService").ReducedMotionEnabled
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "AcademyFilm"
	grade.TintColor = Color3.fromHex("FFECD6")
	grade.Contrast = 0.055
	grade.Parent = cam
	local focus = Instance.new("DepthOfFieldEffect")
	focus.Enabled = not reduced
	focus.InFocusRadius = 6
	focus.FarIntensity = 0.22
	focus.NearIntensity = 0.13
	focus.FocusDistance = 13
	focus.Parent = cam
	local live = true
	local hide = {}
	local old, oldType, oldSubject = cam.FieldOfView, cam.CameraType, cam.CameraSubject
	local died, removed, shot
	local function stop()
		if not live then
			return
		end
		live = false
		if shot then
			shot:Cancel()
		end
		if died then
			died:Disconnect()
		end
		if removed then
			removed:Disconnect()
		end
		for part, v in hide do
			if part.Parent then
				part.LocalTransparencyModifier = v
			end
		end

		U.cinemaActor=nil
		U.cinemaPOV=false
		U.inCinema = false
		focus:Destroy()
		grade:Destroy()
		room:Destroy()
		barsGui:Destroy()
		cinema:Destroy()
		cam.FieldOfView = old
		cam.CameraType = oldType
		if oldSubject and oldSubject.Parent then
			cam.CameraSubject = oldSubject
		elseif P.Character then
			cam.CameraSubject = P.Character:FindFirstChildOfClass("Humanoid")
		end
		controls:Enable()
		done()
	end
	removed = P.CharacterRemoving:Connect(stop)
	died = char.Humanoid.Died:Connect(stop)
	local skipPin = Instance.new("Frame")
	skipPin.Name = "SkipPin"
	skipPin.BackgroundTransparency = 1
	skipPin.Size = UDim2.fromOffset(0, 0)
	skipPin.Position = UDim2.fromScale(0.985, 0.022)
	skipPin.ZIndex = 26
	skipPin.Parent = layer
	local skip = U.button(skipPin, "Skip  ›", 0, 0, 128, 58, U.blue, stop, {
		font = U.fonts.display,
		textSize = 22,
		radius = 14,
	})
	skip.AnchorPoint = Vector2.new(1, 0)
	skip.Position = UDim2.fromOffset(0, 0)
	skip.ZIndex = 26
	local skipScale = Instance.new("UIScale", skip)
	U.focus(skip)
	local function layoutSkip()
		local s = U.screenScale(cinema, 0.30, 2.4)
		if U.isCompactTouch() then
			s = math.max(s, 42 / 58)
		end
		skipScale.Scale = s
	end
	cinema:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutSkip)
	layoutSkip()
	task.defer(layoutSkip)
	local subtitle = U.frame(layer, 0, 0, 0, 0, "081427", 12)
	subtitle.BackgroundTransparency = 0.16
	subtitle.Size = UDim2.fromScale(0.68, 0.085)
	subtitle.Position = UDim2.fromScale(0.16, 0.825)
	local caption = U.label(subtitle, "SKY ACADEMY    /    FINAL EXAM    /    15:00", 0, 0, 100, 60, 48)
	caption:GetPropertyChangedSignal("Text"):Connect(function()
		subtitle.Visible = caption.Text ~= ""
	end)
	caption.Size = UDim2.fromScale(0.94, 0.86)
	caption.Position = UDim2.fromScale(0.03, 0.07)
	caption.TextStrokeTransparency = 0
	local function sequence()
		if not live then
			return
		end
		controls:Disable()
		cam.CameraType = Enum.CameraType.Scriptable
		local base = C.schoolZ - 48
		local function pos(x, y, z)
			return V(x, y, base + z)
		end
		local function box(parent, x, y, z, w, h, d, c)
			return A.part(parent, "Prop", V(w, h, d), F(pos(x, y, z)), c)
		end
		local fill = box(room, 1, 8.6, -3, 0.1, 0.1, 0.1, "FFFFFF")
		fill.Transparency = 1
		local light = Instance.new("PointLight", fill)
		light.Color = Color3.fromHex("FFE2B6")
		light.Range = 19
		light.Brightness = 0.64
		local classroom = A.copy("Classroom", room)
		for _, o in classroom:GetDescendants() do
			if o:IsA("BasePart") then
				o.CFrame = F(0, 0, base) * o.CFrame
				if o.Name == "Arm" or o.Name == "Writing" or o.Name == "Pencil" or o.Name == "Eraser" then
					game:GetService("TweenService")
						:Create(
							o,
							TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
							{ CFrame = o.CFrame + V(.126, 0, -.11) }
						)
						:Play()
				end
			end
		end
		local teacher = A.teacher(room, F(pos(-.72, 0, -9.45)))
		-- The avatar clone remains local to this camera.
		local arch = char.Archivable
		char.Archivable = true
		local cloned, actor = pcall(char.Clone, char)
		char.Archivable = arch
		if not cloned or not actor then return end
		local relic=actor:FindFirstChild("ScholarAccessory")
		if relic then relic:Destroy() end
		if actor:FindFirstChild("StudyBook") then
			actor.StudyBook:Destroy()
		end
		for _, o in actor:GetDescendants() do
			if o:IsA("LuaSourceContainer") or o:IsA("BillboardGui") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				o.CanCollide = false
				o.Massless = true
				o.Anchored = o.Name == "HumanoidRootPart"
			elseif o:IsA("Motor6D") then
				if o.Name:find("Hip") then
					o.C0 *= R(1.4, 0, 0)
				elseif o.Name:find("Right") and o.Name:find("Shoulder") then
					game:GetService("TweenService")
						:Create(
							o,
							TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 6, true),
							{ C0 = o.C0 * R(2.55, 0, 0.6) }
						)
						:Play()
				elseif o.Name == "Neck" then
					game:GetService("TweenService")
						:Create(
							o,
							TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true),
							{ C0 = o.C0 * R(0.2, 0.45, 0) }
						)
						:Play()
				end
			end
		end
		actor.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		actor.Humanoid.PlatformStand = true
		actor.Parent = room
		for _, part in char:GetDescendants() do
			if part:IsA("BasePart") then
				hide[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
		actor:PivotTo(F(pos(0, 3.3, 0)))
		-- During a first-person insert, keep hats and hair out of the camera.
		U.cinemaActor=actor
		local function firstPerson(active)
			U.cinemaPOV=active
			if active and U.releaseFace then U.releaseFace(actor) end
			for _, part in actor:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = if active then 1 else 0
				end
			end
		end
		local paper = box(room, 1.07, 2.835, -2, 2.5, 0.05, 2.25, "FFFBEB")
		paper.CFrame *= R(-math.pi / 2, 0, 0)
		paper.Size = V(2.48, 2.24, 0.05)
		local exam = A.text(paper, "2 + 2 = 22\n5 − 3 = 53\n10 ÷ 2 = 102", 380, 320, 0, Enum.NormalId.Back)
		exam.TextColor3 = Color3.fromHex("182449")
		exam.TextStrokeTransparency = 1
		local function move(f, t)
			if shot then
				shot:Cancel()
			end
			shot = U.tween(cam, t, { CFrame = f })
		end
		local function flash()
			if reduced then return end
			local wash = U.frame(layer, 0, 0, 0, 0, "FFF0BD", 0)
			wash.Size = UDim2.fromScale(1, 1)
			wash.BackgroundTransparency = 0.52
			U.tween(wash, 0.32, { BackgroundTransparency = 1 })
		end
		local function waitFor(n)
			task.wait(n)
			return live
		end
		local animateMouth
		local function animate(seconds, fn)
			local t = os.clock()
			while live do
				local u = math.min(1, (os.clock() - t) / seconds)
				fn(u)
				if animateMouth then animateMouth() end
				if u >= 1 then
					break
				end
				game:GetService("RunService").RenderStepped:Wait()
			end
			return live
		end
		-- The front of the desk is at -3.30. Her nearest foot stays behind -4.
		local function ease(u)
			return u * u * (3 - 2 * u)
		end
		local function shotAt(eye, target, angle)
			cam.FieldOfView = angle
			cam.CFrame = CFrame.lookAt(eye, target)
			focus.FocusDistance = (target - eye).Magnitude
		end
		local headParts, feet = {}, {}
		local start = teacher:GetPivot()
		local talkingUntil=0
		local function speak(key,length)
			talkingUntil=os.clock()+length
			U.schoolAudio(key,cinema)
		end
		animateMouth=function()
			local t=os.clock()
			local opening=if t<talkingUntil then .045+.115*math.abs(math.sin(16*t)*math.cos(6*t)) else 0
			teacher.Mouth.Size=V(.34,.065+opening,.05)
		end
		local headHeight = teacher.Head.Position.Y - teacher.Jacket.Position.Y
		for _, p in teacher:GetChildren() do
			if p:IsA("BasePart") then
				if p.Position.Y > 4.32 or p.Name=="Skin" then
					headParts[p] = teacher.Head.CFrame:ToObjectSpace(p.CFrame)
				elseif p.Position.Y < 1.5 then
					feet[p] = start:ToObjectSpace(p.CFrame)
				end
			end
		end
		local function look(pitch, yaw, tilt)
			local frame = F(teacher.Jacket.Position + V(0, headHeight, 0)) * R(pitch, yaw, tilt) * R(0, math.pi, 0)
			for p, delta in headParts do p.CFrame = frame * delta end
		end
		local function segment(p, a, b)
			p.Size = V(p.Size.X, (b-a).Magnitude + 0.26, p.Size.Z)
			p.CFrame = CFrame.lookAt((a+b)/2, b) * R(math.pi/2, 0, 0)
		end
		local function reach(side, wrist)
			local sign = if side == "R" then 1 else -1
			local shoulder = teacher.Jacket.Position + V(sign*1.264, 0.55, 0)
			local elbow = shoulder:Lerp(wrist, 0.51) + V(sign*0.22, -0.29, 0)
			if wrist.Z > base - 3.7 then
				elbow = V(elbow.X, math.max(3.24, elbow.Y), elbow.Z)
			end
			segment(teacher[side.."Sleeve"], shoulder, elbow)
			segment(teacher[side.."Forearm"], elbow, wrist)
			teacher[side.."Cuff"].CFrame = CFrame.lookAt(wrist:Lerp(elbow, 0.24), wrist) * R(math.pi/2, 0, 0)
			teacher[side.."Palm"].CFrame = F(wrist)
		end
		local function blink()
			for p in headParts do
				if p.Name == "Eye" or p.Name == "Iris" or p.Name == "Gleam" then
					local size = p.Size
					U.tween(p, 0.065, {Size = V(size.X, 0.04, size.Z)})
					task.delay(0.09, function()
						if live and p.Parent then U.tween(p, 0.1, {Size = size}) end
					end)
				end
			end
		end
		local function holdSheet(frame)
			paper.CFrame = frame
			local flat = math.abs(frame.LookVector.Y)
			reach("R", frame:PointToWorldSpace(V(-1.23, .08, -.14 + .47*flat)))
		end
		local launcher=A.copy("Launcher",room)
		for _,p in launcher:GetChildren() do p.CFrame+=V(0,0,base) end
		local sheetStart = paper.CFrame
		local raised = F(pos(1.75, 4.82, -3.81)) * R(0.09, -0.18, -0.08)
		-- The hero's point of view starts with the clock on the school's facade.
		local bell = V(0, 27, C.schoolZ + 1)
		if not U.schoolAudio("school",cinema) then U.cue("start",cinema) end
		if not animate(.75, function(u)
			local t = ease(u)
			shotAt(bell + V(-21*(1-t), 12*(1-t), 77-61*t), bell, 48)
		end) then return end
		local chatter=U.schoolAudio("hall",cinema)
		U.schoolAudio("study",cinema)
		local clock = pos(0, 10.63, -11.17)
		shotAt(clock + V(0,0,3.4), clock, 48)
		if not waitFor(.28) then return end
		if not animate(1.42, function(u)
			local t = ease(u)
			shotAt(pos(5.5-2*t, 7.4-1.7*t, 10-5*t), pos(0,4,-3), 60-6*t)
		end) then return end
		caption.Text = "Wait… 2 + 2 is 22, right?"
		U.schoolAudio("math",cinema)
		local puzzle = A.text(actor.Head, "?!", 68, 42, 1.55)
		if not animate(2.35, function(u)
			local center = actor.Head.Position
			shotAt(center + V(1.62-1.35*ease(u),.41,-4.91+.95*ease(u)),center,49-11*ease(u))
		end) then return end
		puzzle.Parent:Destroy()
		caption.Text = ""
		local function closeUp(height)
			cam.FieldOfView = 47
			focus.FocusDistance = height
			cam.CFrame = CFrame.lookAt(sheetStart.Position+V(0,height,0), sheetStart.Position, V(0,0,-1))
		end
		if not animate(.48, function(u) closeUp(4.35-.72*ease(u)) end) then return end
		-- Independently lift the shoes. No sliding the torso into the desk.
		if not animate(1.77, function(u)
			local t = ease(u)
			local step = math.sin(6*math.pi*u)
			local at = F(pos(-0.72, 3.22, -9.45+4.24*t))
			teacher:PivotTo(at)
			for p, localFrame in feet do
				local side = if localFrame.X > 0 then 1 else -1
				p.CFrame = at * F(0, math.max(0,side*step)*.18, step*side*.24) * localFrame
			end
			look(.18*t,.14*t,.04*step)
			shotAt(pos(4.8-1.6*t, 4.16+t, -1.1+t), teacher.Jacket.Position+V(0,.68,0), 54)
		end) then return end
		firstPerson(true)
		local rest = teacher.RPalm.Position
		if not animate(.55, function(u)
			local t = ease(u)
			look(.18+.24*t,.14,.04)
			local wrist = sheetStart:PointToWorldSpace(V(-1.23, .08, .33))
			reach("R", rest:Lerp(wrist, t) + V(0, .83*math.sin(math.pi*t), 0))
			shotAt(pos(.22,5.6,2.13),pos(.12,3.95,-3.47),51)
		end) then return end
		U.cue("flick",cinema)
		if not animate(1.14, function(u)
			local t = ease(u)
			-- Raise the lower edge before rotating the page upright.
			holdSheet(sheetStart:Lerp(raised,t)+V(0,.78*math.sin(t*math.pi),0))
			look(.42-.25*t,.14+.19*t,-.09*t)
		end) then return end
		blink()
		shotAt(pos(.1,5.61,1.49),pos(.25,5.08,-4.5),48)
		if not waitFor(.48) then return end
		firstPerson(false)
		caption.Text="Can I eat the pencil for extra credit?"
		U.schoolAudio("pencil",cinema)
		-- Keep the raised exam and the grading hand behind the reverse shot.
		local pencil=A.copy("ExamPencil",room)
		local hidden={}
		for _,group in {teacher,launcher,paper} do
			for _,p in group:GetDescendants() do
				if p:IsA("BasePart") then
					hidden[p]=p.LocalTransparencyModifier
					p.LocalTransparencyModifier=1
				end
			end
		end
		paper.LocalTransparencyModifier=1
		exam.Parent.Enabled=false
		if not animate(2.22,function(u)
			local head=actor.Head.CFrame
			local center=head.Position
			local bite=math.sin(u*math.pi*4)
			local lift=ease(math.min(1,u*3))
			pencil:PivotTo(head*F(.42,-.31-.62*(1-lift)+.05*bite,-1.17)*R(0,-.14,.19+.08*bite))
			local narrow=cam.ViewportSize.X<cam.ViewportSize.Y
			shotAt(center+V(.72-.3*u,.24,-3.18),center+V(.12,-.19,-.32),if narrow then math.clamp(math.deg(2*math.atan(1.72*cam.ViewportSize.Y/(2.6*math.max(1,cam.ViewportSize.X)))),60,99) else 53)
		end) then return end
		pencil:Destroy()
		for p,value in hidden do p.LocalTransparencyModifier=value end
		paper.LocalTransparencyModifier=0
		exam.Parent.Enabled=true
		firstPerson(true)
		caption.Text = "What… is THIS?!"
		speak("what",1.24)
		if not animate(1.52,function(u)
			local t = ease(u)
			look(.17*(1-t),.33*(1-t),-.09+.21*t)
			shotAt(pos(.1,5.61,1.49),pos(.25-t,5.08+.29*t,-4.5),48-17*t)
		end) then return end
		caption.Text = "How did you get EVERY answer wrong?!"
		speak("wrong",1.88)
		if not animate(2.05,function(u)
			local t = math.sin(u*math.pi)
			look(-.1*t,.17*math.sin(2*math.pi*u),.12*(1-u))
			holdSheet(raised+V(0,.16*t,0))
			shotAt(pos(.08,5.37,1.73),pos(.31,5.06,-4.53),45)
		end) then return end
		local rival=classroom.Faculty1
		local anchor=rival.Head.Position
		local face={}
		for _,p in rival:GetChildren() do
			if p:IsA("BasePart") and p.Position.Y>3.78 and p.Name~="Eraser" then
				face[p]=F(-anchor)*p.CFrame
			end
		end
		caption.Text="Ha! You'll never amount to anything!"
		U.schoolAudio("mock",cinema)
		if not animate(2.85,function(u)
			local turn=ease(math.min(1,u*6))*ease(math.min(1,(1-u)*6))
			local laugh=math.sin(29*u)*math.max(0,1-2*u)
			local frame=F(anchor+V(0,.09*laugh,0))*R(.18*laugh,-1.08*turn,-.1*turn)
			for p,cf in face do p.CFrame=frame*cf end
			rival.Smirk.Size=V(.42,.062+turn*(.06+.09*math.abs(math.sin(39*u))),.06)
			shotAt(anchor+V(3.45-.38*u,.43,-2.6),anchor+V(.16,-.17,0),46)
		end) then return end
		caption.Text = ""
		if not animate(.81,function(u)
			local t = ease(u)
			holdSheet(raised:Lerp(sheetStart,t)+V(0,.78*math.sin(t*math.pi),0))
			look(.33*t,.15*t,0)
		end) then return end
		local seal = A.copy("Stamp",room)
		local spot = sheetStart.Position + V(0,(paper.Size.Z+seal.Rubber.Size.Y)/2,0)
		local release = teacher.RPalm.Position
		local pickup = spot + V(-1.89, .02, -.54)
		if not animate(.42, function(u)
			local t = ease(u)
			local p = pickup:Lerp(spot + V(-.26,1.93,0), t*t)
			seal:PivotTo(F(p)*R(0,-.18,0))
			reach("R", release:Lerp(p+V(0,.91,0), math.min(1,t*2.4)))
			shotAt(pos(.4,5.74,1.68),pos(.52,3.88,-3.46),48)
		end) then return end
		closeUp(4.52)
		if not animate(.34,function(u)
			local p = spot+V(-.26*(1-u),1.93*(1-u*u),0)
			seal:PivotTo(F(p)*R(0,-.18,0))
			reach("R",p+V(0,.91,0))
		end) then return end
		-- This is the first frame with the rubber flush against the paper.
		local imprint=exam:Clone()
		imprint.Name="Grade"
		imprint.Text="F−   0 / 100"
		imprint.AnchorPoint=Vector2.new(.5,.5)
		imprint.Position=UDim2.fromScale(.5,.5)
		imprint.Size=UDim2.fromScale(.75,.29)
		imprint.Rotation=-10
		imprint.TextColor3=Color3.fromHex("B42735")
		imprint.BackgroundColor3=paper.Color
		imprint.BackgroundTransparency=.08
		imprint.BorderSizePixel=0
		imprint.ZIndex=exam.ZIndex+1
		local border=Instance.new("UIStroke")
		border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		border.Thickness=5
		border.Color=imprint.TextColor3
		border.Parent=imprint
		imprint.Parent=exam.Parent
		U.cue("stamp", cinema)
		flash()
		if not animate(.43,function(u)
			local p = spot+V(-2.9*ease(u),1.6*ease(u),0)
			seal:PivotTo(F(p)*R(0,-.18,0))
			reach("R",p+V(0,.91,0))
			closeUp(4.52-.61*ease(u))
			if U.settings.Shake and not reduced then cam.CFrame *= R(0,0,.065*(1-u)*math.sin(22*u)) end
		end) then return end
		seal:Destroy()
		reach("R",rest)
		if not waitFor(.47) then return end
		caption.Text="Time for a crash course."
		speak("crash",1.38)
		local button=launcher.Button
		local up=button.CFrame
		local idle=teacher.LPalm.Position
		if not animate(2.56,function(u)
			local press=ease(math.clamp((u-.63)*6,0,1))
			button.CFrame=up-V(0,.23*press,0)
			reach("L",idle:Lerp(button.Position+V(0,.4,0),ease(math.min(1,u*1.56)))+V(0,.51*math.sin(math.pi*math.min(1,u*1.56)),0))
			look(-.28*u,-.21*u,0)
			shotAt(pos(-5.4,5.37,-.75),button.Position:Lerp(teacher.Head.Position,.64*(1-u)),56-15*u)
		end) then return end
		U.cue("stamp",cinema)
		firstPerson(false)
		caption.Text="Pass all 15 gates to come back!"
		speak("gates",1.95)
		local hinge=launcher.Pivot.Position
		local moving={}
		for _,p in launcher:GetChildren() do
			if p.Name=="Seat" or p.Name=="Arm" then moving[p]=p.CFrame end
		end
		if not animate(2.14,function(u)
			local t=ease(u)
			local a=.13*t
			for p,cf in moving do p.CFrame=F(hinge)*R(a,0,0)*F(-hinge)*cf end
			actor:PivotTo(F(pos(0,3.3-.22*t,0))*R(a,0,0))
			shotAt(pos(5.8-u,3.57+t,2.9),pos(0,2.46,-.77),61)
		end) then return end
		local boom = U.label(layer, "BOOM!", 0, 0, 0, 0, 140, "FFD431")
		boom.Size = UDim2.fromScale(0.72, 0.38)
		boom.Position = UDim2.fromScale(0.14, 0.45)
		boom.Rotation = -12
		boom.Font = Enum.Font.FredokaOne
		local stroke = Instance.new("UIStroke", boom)
		stroke.Thickness = 5
		stroke.Color = Color3.fromHex("5C1934")
		for _, joint in actor:GetDescendants() do
			if joint:IsA("Motor6D") and joint.Name:find("Hip") then
				U.tween(joint, 0.24, { C0 = joint.C0 * R(-1.2, 0, 0) })
			end
		end
		focus.Enabled = false
		flash()
		U.tween(grade, 0.6, { TintColor = Color3.fromHex("EBF8FF"), Contrast = 0.02 })
		if typeof(chatter)=="Instance" then U.tween(chatter,.28,{Volume=0}) end
		if not U.schoolAudio("eject",cinema) then U.cue("launch",cinema) end
		task.delay(.17,function()
			if live then U.schoolAudio("yell",cinema) end
		end)
		if
			not animate(1.03, function(u)
				-- Lift above the chair back before sweeping down the aisle.
				local z = 16*(math.max(0, (u-.18)/.82))^2
				local lift = ease(math.min(1, u/.24))
				for p,cf in moving do p.CFrame=F(hinge)*R(.13-1.23*lift,0,0)*F(-hinge)*cf end
				actor:PivotTo(F(pos(0, 3.08 + 3.74*lift - 1.06*u*u, z)) * R(-u * 1.6, 0, 0))
				shotAt(pos(2.63*(1-u),6.15,z-5.3),pos(0,5.21,z),63)
				boom.Visible = u < .48
			end)
		then
			return
		end
		boom:Destroy()
		caption.Text = ""
		local root = char.HumanoidRootPart
		local goal = if (root.Position - Vector3.new(0, 3, 4)).Magnitude < 9
			then root.Position
			else Vector3.new(0, 3.4, 4)
		local launch = V(0, 4.2, C.schoolZ + 1)
		local joints = {}
		for _, motor in actor:GetDescendants() do
			if motor:IsA("Motor6D") and (motor.Name:find("Shoulder") or motor.Name:find("Hip")) then
				joints[motor] = motor.C0
			end
		end
		if not reduced then
			local trail = Instance.new("Trail")
			for i = 0, 1 do
				local pt = Instance.new("Attachment", actor.HumanoidRootPart)
				pt.Position = V(i * 1.4 - 0.7, 0, 0)
				trail["Attachment" .. i] = pt
			end
			trail.Lifetime = 0.33
			trail.Color = ColorSequence.new(Color3.fromHex("FFE866"), Color3.fromHex("77F9FF"))
			trail.Transparency = NumberSequence.new(0.08, 1)
			trail.Parent = actor.HumanoidRootPart
		end
		-- Four somersaults with a tucked middle and a feet-first landing.
		local function fly(u)
			local line = launch:Lerp(goal, u)
			local here = V(line.X, C.flightHeight(u, goal.Y), line.Z)
			local t = math.clamp(u / 0.94, 0, 1)
			local tuck = math.sin(math.pi * t)
			for joint, rest in joints do
				local side = if joint.Name:find("Left") then -1 else 1
				local pose = if joint.Name:find("Hip") then R(1.05 * tuck, 0, 0)
					else R(0.35 + tuck, 0, side * (1.2 - tuck))
				joint.C0 = rest * pose
			end
			local turn = 4 * t - math.sin(2 * math.pi * t) * 0.28
			actor:PivotTo(F(here) * R(-2 * math.pi * turn, 0, 0))
			local eye, aim
			if u > 0.805 then
				-- Dip below the atlas as it passes between the subject and the lens.
				local dip = math.exp(-(((u - 0.89) / 0.046) ^ 2))
				eye = here + V(-4 * (1 - u) / 0.195, 5 - 17 * dip, 13)
				aim = here + V(0, -1.3, -1)
			elseif reduced then
				eye, aim = here + V(10, 8, 18), here + V(0, -3, -4)
			elseif u < 0.2 then
				-- From the school doorway into open sky.
				eye, aim = here + V(6 + u * 24, 3 + u * 24, 15), here + V(0, -u * 27, 0)
			elseif u < 0.67 then
				-- Chase over all five campuses. Keep the camera above all gate roofs.
				local arc = (u - 0.2) / 0.47
				eye = here + V(18 * math.cos(arc * math.pi), 12 + 8 * math.sin(arc * math.pi), -24)
				aim = here + V(0, -14, 12)
			else
				local approach = (u - 0.67) / 0.33
				eye = here + V(-12 * (1 - approach), 5 + 5 * (1 - approach), 19 - 6 * approach)
				aim = here + V(0, -4, -6)
			end
			cam.FieldOfView = if reduced then 64 else 57 + 19 * tuck
			cam.CFrame = CFrame.lookAt(eye, aim)
		end
		local rush=U.schoolAudio("rush",cinema)
		if not rush then U.cue("lift",cinema) end
		if not animate(5.82, fly) then return end
		if typeof(rush)=="Instance" then rush:Destroy() end
		actor:Destroy()
		for part, v in hide do
			if part.Parent then
				part.LocalTransparencyModifier = v
			end
		end
		table.clear(hide)
		if not reduced then
			for i = 1, 12 do
				local dust = A.part(room,"Paper",V(.36,.06,.62),F(0,1,4),"FFE3A8")
				U.tween(
					dust,
					0.65,
					{
						Position = dust.Position + V(math.random(-5, 5), math.random(1, 4), math.random(-3, 3)),
						Transparency = 1,
					}
				)
			end
		end
		if not reduced then
			U.burst(24)
			local wave = A.part(room, "Landing", V(0.09, 1, 1), F(goal.X, 0.38, goal.Z) * R(0, math.pi / 4, math.pi / 2),
				"FFDE82", Enum.Material.Neon, false, Enum.PartType.Block)
			U.tween(wave, 0.52, { Size = V(0.09, 19, 19), Transparency = 1 })
		end
		U.cue("stamp", cinema)
		caption.Text = "STARTING IQ: 0   /   15 GATES"
		move(CFrame.lookAt(root.Position + V(0, 9, 14), root.Position + V(0, 2, -6)), 1.55)
		if not waitFor(1.62) then
			return
		end
		caption.Text = "MISSION   /   REACH GENIUS RANK"
		waitFor(1.38)
	end
	task.defer(function()
		local ok, err = pcall(sequence)
		if not ok then
			warn(err)
		end
		stop()
	end)
	return stop
end
