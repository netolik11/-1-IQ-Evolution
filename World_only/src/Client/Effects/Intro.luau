local U = require(script.Parent.Parent.UI.UI)
local C = require(game.ReplicatedStorage.Shared.Config)
local A = require(game.ReplicatedStorage.Shared.Assets.Art)
local P = game.Players.LocalPlayer
local Acting = require(script.Parent.Acting)
local Flight = require(script.Parent.Flight)
local Launcher = require(script.Parent.Launcher)
local ClassReaction = require(script.Parent.ClassReaction)
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
return function(done,finale)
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
	local disabled={}
	local died, removed
	local function stop()
		if not live then
			return
		end
		live = false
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

		for object,enabled in disabled do
			if object.Parent then object.Enabled=enabled end
		end
		if U.releaseFace and U.cinemaActor and U.cinemaActor.Parent then
			U.releaseFace(U.cinemaActor)
		end
		U.cinemaActor=nil
		U.cinemaMouth=nil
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
	local caption = U.label(subtitle, "SKY SCHOOL    /    FINAL EXAM    /    15:00", 0, 0, 100, 60, 48)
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
		-- The avatar clone remains local to this camera.
		local arch = char.Archivable
		char.Archivable = true
		local cloned, actor = pcall(char.Clone, char)
		char.Archivable = arch
		if not cloned or not actor then return end
		local relic=actor:FindFirstChild("ScholarAccessory")
		if relic and not finale then relic:Destroy() end
		if actor:FindFirstChild("StudyBook") then
			actor.StudyBook:Destroy()
		end
		local joints={}
		local neck, neutralNeck
		for _, o in actor:GetDescendants() do
			if o:IsA("LuaSourceContainer") or o:IsA("BillboardGui") or o:IsA("Animator") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				o.CanCollide = false
				o.Massless = true
				o.Anchored = o.Name == "HumanoidRootPart"
			elseif o:IsA("Motor6D") or o:IsA("AnimationConstraint") then
				local baseFrame
				if o:IsA("AnimationConstraint") then
					if not o.Attachment0 then continue end
					o.IsKinematic=true
					baseFrame=o.Attachment0.CFrame
				else
					baseFrame=o.C0
				end
				o.Transform=CFrame.identity
				if o.Name:find("Hip") or o.Name:find("Shoulder") or o.Name:find("Knee")
					or o.Name:find("Ankle") or o.Name:find("Elbow") or o.Name=="Neck" or o.Name=="Waist" then
					joints[o]=baseFrame
				end
				if o.Name:find("Hip") and not finale then
					Flight.setJoint(o,baseFrame,R(1.37,0,0))
				elseif o.Name == "Neck" then
					neck, neutralNeck = o, baseFrame
				end
			end
		end
		actor.PrimaryPart=actor.HumanoidRootPart
		actor.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		actor.Humanoid.PlatformStand = true
		actor.Parent = room
		for _, part in char:GetDescendants() do
			if part:IsA("BasePart") then
				hide[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
		if not finale then actor:PivotTo(F(pos(0, 3.3, 0))) end
		-- During a first-person insert, keep hats and hair out of the camera.
		U.cinemaActor=actor
		if U.syncCinemaFace then U.syncCinemaFace() end
		-- Only the classroom bed and the continuous flight wind span cuts.
		local carry={}
		local animateMouth
		local function animate(seconds, fn)
			local t = os.clock()
			while live do
				local u = math.min(1, (os.clock() - t) / seconds)
				fn(u)
				U.mixShot(cinema,seconds*(1-u),carry)
				if animateMouth then animateMouth() end
				if U.syncCinemaFace then U.syncCinemaFace() end
				if u >= 1 then
					break
				end
				game:GetService("RunService").RenderStepped:Wait()
			end
			return live
		end
		if finale then
			focus.Enabled=false
			finale(room,actor,joints,cinema,caption,animate,carry,reduced,hide,disabled)
			return
		end
		local fill = box(room, 1, 8.6, -3, 0.1, 0.1, 0.1, "FFFFFF")
		fill.Transparency = 1
		local light = Instance.new("PointLight", fill)
		light.Color = Color3.fromHex("FFE2B6")
		light.Range = 19
		light.Brightness = 0.64
		local classroom = A.copy("Classroom", room)
		local writers={}
		for _, o in classroom:GetDescendants() do
			if o:IsA("BasePart") then
				o.CFrame = F(0, 0, base) * o.CFrame
				if o.Parent.Name:match("^Faculty%d+$") and (o.Name == "Arm" or o.Name == "Writing" or o.Name == "Pencil" or o.Name == "Eraser") then
					writers[o]={tonumber(o.Parent.Name:sub(-1)),o.CFrame}
				end
			end
		end
		local teacher = A.teacher(room, F(pos(-.72, 0, -9.45)))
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
		local exam = A.text(paper, "FINAL EXAM                                  01", 620, 560, 0, Enum.NormalId.Back)
		exam.TextColor3 = Color3.fromHex("1B5966")
		exam.TextStrokeTransparency = 1
		exam.Position=UDim2.fromScale(.075,.045)
		exam.Size=UDim2.fromScale(.85,.12)
		local function printOnPage(str,x,y,w,h,color)
			local label=exam:Clone()
			label.Position=UDim2.fromScale(x,y)
			label.Size=UDim2.fromScale(w,h)
			label.TextColor3=Color3.fromHex(color)
			label.Text=str
			label.Parent=exam.Parent
			return label
		end
		local answers={}
		for i,question in {"2 + 2 =", "5 − 3 =", "10 ÷ 2 ="} do
			local y=.22+(i-1)*.249
			printOnPage(question,.06,y,.49,.147,"273B53")
			local line=printOnPage("",.06,y+.172,.87,.005,"A1BCC7")
			line.BackgroundTransparency=0
			line.BorderSizePixel=0
			line.BackgroundColor3=line.TextColor3
			local ink=printOnPage(if i==1 then "" elseif i==2 then "53" else "102",.575,y,.31,.146,"2656A0")
			ink.Rotation=-6+i
			ink.Font=Enum.Font.Cartoon
			answers[i]=ink
		end
		local function flash()
			if reduced then return end
			local wash = U.frame(layer, 0, 0, 0, 0, "FFF0BD", 0)
			wash.Size = UDim2.fromScale(1, 1)
			wash.BackgroundTransparency = 0.81
			U.tween(wash, 0.32, { BackgroundTransparency = 1 })
		end
		local function waitFor(n)
			task.wait(n)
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
		local line,started=nil,0
		local function speak(key)
			line,started=key,os.clock()
			U.schoolAudio(key,cinema)
		end
		local heroLine,heroStart=nil,0
		local mouthOverride=nil
		local function respond(key)
			heroLine,heroStart=key,os.clock()-(if key=="launchCry" then U.cryOffset else 0)
			return U.schoolAudio(key,cinema)
		end
		animateMouth=function()
			local t=os.clock()
			local jaw=Acting.mouth(line,t-started)
			teacher.Mouth.Size=V(.34+.038*jaw,.065+.168*jaw,.05)
			U.cinemaMouth=if mouthOverride~=nil then mouthOverride else Acting.mouth(heroLine,t-heroStart)
			for p,entry in writers do p.CFrame=entry[2]+Acting.pen(t,entry[1]) end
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
			local delta=wrist-shoulder
			local pole=V(sign*.55,-1,-.38)
			local axis=if delta.Magnitude>.001 then delta.Unit else V(0,-1,0)
			local plane=pole-axis*axis:Dot(pole)
			if plane.Magnitude<.001 then plane=axis:Cross(V(0,0,1)) end
			local flex=math.sqrt(math.max(.018,1.14^2-.25*delta:Dot(delta)))
			local elbow=shoulder+delta*.5+plane.Unit*flex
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
		local charge,tilt=Launcher.build(launcher,classroom,A)
		local sheetStart = paper.CFrame
		local raised = F(pos(1.75, 4.82, -3.81)) * R(0.09, -0.18, -0.08)
		-- Match the apparent width of the two dials across the exterior/interior cut.
		local bell = V(0,27,C.schoolZ+.79)
		local clock = pos(0,10.63,-11.06)
		local sweep,counter=classroom.Final_Sweep,classroom.Final_Balance
		local function second(seconds)
			local frame=F(clock)*R(0,0,-seconds*math.pi/30)
			sweep.CFrame=frame*F(0,.365,0)
			counter.CFrame=frame*F(0,-.17,0)
		end
		second(-3)
		local function tick()
			if not U.schoolAudio("tick",cinema) then U.cue("tick",cinema) end
		end
		local function framing(angle)
			local size=cam.ViewportSize
			local ratio=math.max(.42,size.X/math.max(size.Y,1))
			return math.min(95,math.deg(2*math.atan(math.tan(math.rad(angle/2))/math.min(1,ratio))))
		end
		local glass=framing(48)
		local endDistance=18.2
		local innerDistance=endDistance*2.52/11.7
		local approach=U.schoolAudio("clockApproach",cinema)
		local outdoorTicks=0
		if not approach then
			U.cue("lift",cinema)
			U.cue("start",cinema)
		end
		if not animate(3.45,function(u)
			local beats=math.floor(u*3.45+.32)
			if not approach and beats>outdoorTicks then
				outdoorTicks=beats
				tick()
			end
			local wide=1-ease(u)
			local offset=if reduced then V(0,1.8,13) else V(-13,10,55)
			shotAt(bell+V(0,0,endDistance)+offset*wide,bell,glass+5*wide)
			if u>.78 then caption.Text="" end
		end) then return end
		local chatter=U.schoolAudio("roomTone",cinema) or U.schoolAudio("hall",cinema)
		if typeof(chatter)=="Instance" then
			carry[chatter]=true
			local full=chatter.Volume
			caption:GetPropertyChangedSignal("Text"):Connect(function()
				if chatter.Parent and chatter.IsPlaying then
					U.tween(chatter,.19,{Volume=if caption.Text=="" then full else full*.42})
				end
			end)
		end
		-- One tick per second, even on a slow device. Don't queue missed sounds.
		local previous=0
		if not animate(2.72,function(u)
			local elapsed=u*2.72
			local step=math.clamp(math.floor(elapsed+.77),0,3)
			if step>previous then
				tick()
				previous=step
			end
			local progress=ease(math.clamp((elapsed+.77-step)/.105,0,1))
			second(-3+step-(if step>0 then 1-progress else 0))
			shotAt(clock+V(0,0,innerDistance-.21*ease(u)),clock,glass)
		end) then return end
		if not U.schoolAudio("school",cinema) then U.cue("start",cinema) end
		local endEye=pos(4.25,7.6,9.25)
		local endTarget=pos(0,4.25,-3.2)
		if not animate(2.85,function(u)
			local t=ease(u)
			local eye=(clock+V(0,0,innerDistance-.21)):Lerp(endEye,t)
			local target=clock:Lerp(endTarget,ease(math.clamp((u-.12)/.88,0,1)))
			shotAt(eye,target,glass+(framing(56)-glass)*t)
			second(2.85*u)
			look(.04+.12*t,.17*(1-t),0)
		end) then return end
		if not animate(1.25,function(u)
			local t=ease(u)
			local hero=actor.Head.Position
			shotAt(endEye:Lerp(pos(2.9,6.12,6.62),t),endTarget:Lerp(hero,t),framing(56-8*t))
			if neck then Flight.setJoint(neck,neutralNeck,R(.09*t,-.19*t,.09*t)) end
		end) then return end
		caption.Text = "Wait… 2 + 2 is 22, right?"
		respond("math")
		local puzzle = A.text(actor.Head, "?!", 68, 42, 1.55)
		if not animate(2.35, function(u)
			if neck then Flight.setJoint(neck,neutralNeck,R(.09,-.19+.31*ease(u),.09+.16*math.sin(math.pi*u))) end
			local center = actor.Head.Position
			shotAt(center + V(1.62-1.35*ease(u),.41,-4.91+.95*ease(u)),center,framing(49-11*ease(u)))
		end) then return end
		puzzle.Parent:Destroy()
		caption.Text = ""
		-- The student writes two twos. Cut to the macro view only after the
		-- previous actor's reaction so the pencil never obscures the face.
		local function closeUp(height)
			cam.FieldOfView = framing(47)
			focus.FocusDistance = height
			cam.CFrame = CFrame.lookAt(sheetStart.Position+V(0,height,0), sheetStart.Position, V(0,0,-1))
		end
		firstPerson(true)
		local nib=A.copy("ExamPencil",room)
		local tip=nib.Barrel.CFrame:ToObjectSpace(nib.Lead.CFrame).Position-V(.05,0,0)
		local written=0
		if not U.schoolAudio("scribble",cinema) then U.schoolAudio("study",cinema) end
		if not animate(2.17,function(u)
			local t=ease(math.clamp((u-.08)/.66,0,1))
			local count=if t>.965 then 2 elseif t>.46 then 1 else 0
			if count~=written then
				written=count
				answers[1].Text=if count==1 then "2 " else "22"
			end
			local pull=ease(math.clamp((u-.74)/.25,0,1))
			local x=.305+.53*t+.063*math.sin(t*math.pi*6)
			local stroke=if t<.5 then 2*t else 2*t-1
			local z=-.57+.225*stroke+.064*math.sin(t*math.pi*4)
			local hop=math.max(0,1-math.abs(t-.5)*12)
			z+=.225*hop*(if t<.5 then -.5 else .5)
			local point=sheetStart.Position+V(x+1.88*pull,.065+.115*hop+.15*(1-math.min(1,u*12))+.49*pull,z+.29*pull)
			nib:PivotTo(F(point)*R(0,-.48,.55+.055*math.sin(7*t))*F(-tip))
			closeUp(3.58+.92*ease(u))
		end) then return end
		nib:Destroy()
		firstPerson(false)
		if neck then Flight.setJoint(neck,neutralNeck,CFrame.identity) end
		-- Independently lift the shoes. No sliding the torso into the desk.
		local footfall=0
		if not animate(1.77, function(u)
			local stride=math.min(6,math.floor(u*6+.39))
			if stride>footfall then
				footfall=stride
				local tap=U.schoolAudio("floorStep",cinema)
				if typeof(tap)=="Instance" then tap.PlaybackSpeed=.95+.09*(stride%2) end
			end
			local t,step=Acting.walk(teacher,feet,F(pos(-.72,3.22,-9.45)),u)
			for _,side in {"L","R"} do
				local sign=if side=="L" then -1 else 1
				local joint=teacher.Jacket.Position+V(sign*1.36,-1.16,.22)
				reach(side,joint+V(0,.06*math.abs(step),sign*.31*step))
			end
			look(.18*t,.14*t,.019*step)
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
		respond("pencil")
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
			local bite=math.sin(u*math.pi*3)*math.sin(u*math.pi)
			local lift=ease(math.min(1,u*2.6))*ease(math.min(1,(1-u)*5))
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
		speak("what")
		if not animate(1.52,function(u)
			local t = ease(u)
			look(.17*(1-t),.33*(1-t),-.09+.19*t)
			shotAt(pos(.1,5.61,1.49),pos(.25-t,5.08+.29*t,-4.5),48-7*t)
		end) then return end
		caption.Text = "How did you get EVERY answer wrong?!"
		speak("wrong")
		if not animate(2.05,function(u)
			local t = math.sin(u*math.pi)
			look(-.1*t,.17*math.sin(2*math.pi*u),.12*(1-u))
			holdSheet(raised+V(0,.16*t,0))
			shotAt(pos(.1,5.61,1.49),pos(-.75+.45*ease(u),5.37-.28*ease(u),-4.5),41+3*ease(u))
		end) then return end
		for part,entry in writers do
			writers[part]=nil
			part.CFrame=entry[2]
		end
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
			local turn=ease(math.min(1,u*4.1))*ease(math.min(1,(1-u)*4.6))
			local laugh=math.sin(21*u)*math.sin(math.pi*math.min(1,u*2))
			local frame=F(anchor+V(0,.09*laugh,0))*R(.18*laugh,-1.08*turn,-.1*turn)
			for p,cf in face do p.CFrame=frame*cf end
			rival.Smirk.Size=V(.42,.062+Acting.mouth("mock",u*2.85)*.16,.06)
			shotAt(anchor+V(3.45-.38*u,.43,-2.6),anchor+V(.16,-.17,0),46)
		end) then return end
		caption.Text = ""
		firstPerson(false)
		local viewport=cam.ViewportSize
		if not ClassReaction.play(classroom,A,U,cinema,animate,shotAt,pos,viewport.X/math.max(1,viewport.Y),reduced) then return end
		-- Hold the hero's reaction after the laughter dies down.
		if not animate(1.66,function(u)
			local t=ease(u)
			local turn=math.sin(math.pi*t)
			if neck then Flight.setJoint(neck,neutralNeck,R(.16*turn,.49*turn,-.09*turn)) end
			local center=actor.Head.Position
			shotAt(center+V(-1.3+.8*t,.12,-3.86+.41*t),center,framing(41))
		end) then return end
		firstPerson(true)
		if neck then Flight.setJoint(neck,neutralNeck,CFrame.identity) end
		shotAt(pos(.1,5.61,1.49),pos(.25,5.08,-4.5),48)
		U.cue("flick",cinema)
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
			if U.settings.Shake and not reduced then cam.CFrame *= R(0,0,.009*(1-u)*math.sin(9*u)) end
		end) then return end
		seal:Destroy()
		reach("R",rest)
		if not waitFor(.47) then return end
		caption.Text="Time for a crash course."
		speak("crash")
		local button=launcher.Button
		local up=button.CFrame
		local idle=teacher.LPalm.Position
		local armed=false
		if not animate(2.66,function(u)
			local press=ease(math.clamp((u-.55)*8,0,1))
			button.CFrame=up-V(0,.17*press,0)
			if not armed and press>=.94 then
				armed=true
				charge(.2)
				if not U.schoolAudio("armConsole",cinema) then U.cue("tap",cinema) end
			end
			local reachT=ease(math.min(1,u/.55))
			local release=ease(math.clamp((u-.72)/.28,0,1))
			local palm=idle:Lerp(button.Position+V(0,.39,0),reachT)
			reach("L",palm+V(0,.51*math.sin(math.pi*reachT),0)+V(.31,.65,-.67)*release)
			look(-.28*u,-.21*u,0)
			local close=ease(math.clamp(u/.62,0,1))
			shotAt(pos(-5.4+.94*close,5.37-.97*close,-.75-.68*close),
				button.Position:Lerp(teacher.Head.Position,.64*(1-close)),framing(56-16*close))
		end) then return end
		firstPerson(false)
		caption.Text="Pass all 15 gates to come back!"
		speak("gates")
		if typeof(chatter)=="Instance" then carry[chatter]=nil end
		if not animate(2.14,function(u)
			local tension=ease(u)
			charge(.2+.8*math.min(1,u/.91))
			tilt(.13*tension,ease(math.clamp((u-.34)/.65,0,1)))
			actor:PivotTo(F(pos(0,3.3-.22*tension,0))*R(.13*tension,0,0))
			local t=ease(u)
			shotAt(pos(4.65-1.37*t,3.74+.49*t,4.63+3.02*t),pos(0,3.36-.28*t,0),framing(56))
		end) then return end
		caption.Text=""
		focus.Enabled=false
		-- Hide the painted view beyond the exit before the lens passes through it.
		for _,p in classroom:GetChildren() do
			if p:IsA("BasePart") and p.Position.Z>base+14 then p.LocalTransparencyModifier=1 end
		end
		A.part(room,"Exit landing",V(42,.22,18),F(pos(0,-.11,23)),"9A7759",Enum.Material.WoodPlanks)
		-- A single release cue drives all three events, including at low frame rates.
		local root = char.HumanoidRootPart
		local goal = if (root.Position - Vector3.new(0, 3, 4)).Magnitude < 9
			then root.Position
			else Vector3.new(0, 3.4, 4)
		local slideDist = if reduced then 0 else Flight.crashSlide
		local impact = goal - V(0, 0, slideDist)
		local launchY = Flight.height(C, 0, impact.Y)
		local launch = V(0, launchY, C.schoolZ + 1)
		local launchDur = Launcher.duration
		local sparks = Launcher.burst(room, A, pos, reduced)
		local rush, cry
		local released, cried = false, false
		if not animate(launchDur, function(u)
			if not released then
				released = true
				if not U.schoolAudio("buttonBlast", cinema) then U.cue("launch", cinema) end
				rush = U.schoolAudio("skyRush", cinema)
				if typeof(rush) == "Instance" then carry[rush] = true end
				flash()
				U.tween(grade, 0.54, { TintColor = Color3.fromHex("EBF8FF"), Contrast = 0.02 })
			end
			if not cried and u >= 0.13 then
				cried = true
				cry = respond("launchCry") or U.schoolAudio("yell", cinema)
				if typeof(cry) == "Instance" then carry[cry] = true end
			end
			local here, eye, rotation, fov = Launcher.path(u, reduced, launchY)
			local spring = ease(math.min(1, u / 0.22))
			local rebound = ease(math.clamp((u - 0.24) / 0.56, 0, 1))
			tilt(0.13 - 0.69 * spring + 0.50 * rebound, 1)
			sparks(u * launchDur)
			Flight.pose(joints, launchDur * (u - 1), reduced)
			actor:PivotTo(F(pos(here.X, here.Y, here.Z)) * rotation)
			shotAt(pos(eye.X, eye.Y, eye.Z), pos(here.X, here.Y, here.Z), fov + (framing(fov) - fov) * (1 - ease(u)))
			if U.settings.Shake and not reduced and u < 0.36 then
				local jolt = math.sin(u * 26) * (1 - u / 0.36) ^ 2
				cam.CFrame *= R(0.012 * jolt, 0, 0.018 * jolt)
			end
			if not reduced then
				grade.Brightness = if u > 0.78 then 0.22 * ease((u - 0.78) / 0.22) else 0
			end
		end) then return end
		if not reduced then
			local trail = Instance.new("Trail")
			for i = 0, 1 do
				local pt = Instance.new("Attachment", actor.HumanoidRootPart)
				pt.Position = V(i * 1.4 - 0.7, 0, 0)
				trail["Attachment" .. i] = pt
			end
			trail.Lifetime = 0.145
			trail.Color = ColorSequence.new(Color3.fromHex("FFE866"), Color3.fromHex("77F9FF"))
			trail.Transparency = NumberSequence.new(0.56, 1)
			trail.Parent = actor.HumanoidRootPart
		end
		local movePapers, flightSet = Flight.scenery(room, A, C, launch, impact, reduced)
		-- Climb along launch vector, crest the apex, stabilize in descent, then hit the tiles at full speed.
		local function fly(time)
			local u = Flight.progress(time)
			local line = launch:Lerp(impact, u)
			local here = V(line.X, Flight.height(C, u, impact.Y), line.Z)
			Flight.pose(joints, time * Flight.duration, reduced)
			actor:PivotTo(F(here) * Flight.glide(time, reduced))
			local eye, aim, fov = Flight.camera(here, u, reduced)
			movePapers(here, u)
			if not reduced then
				grade.Brightness = if time < 0.08 then 0.22 * (1 - ease(time / 0.08)) else 0
			end
			cam.FieldOfView = fov
			focus.FocusDistance = (eye - aim).Magnitude
			cam.CFrame = CFrame.lookAt(eye, aim)
		end
		if typeof(rush) == "Instance" then carry[rush] = nil end
		if typeof(cry) == "Instance" then carry[cry] = nil end
		if not rush then rush = U.schoolAudio("rush", cinema) end
		if not rush then U.cue("lift", cinema) end
		if not animate(Flight.duration, fly) then return end
		flightSet:Destroy()
		if not reduced then
			for i = 1, 12 do
				local dust = A.part(room, "Paper", V(.36, .06, .62), F(impact.X, 1, impact.Z), "FFE3A8")
				U.tween(
					dust,
					0.65,
					{
						Position = dust.Position + V(math.random(-5, 5), math.random(1, 4), math.random(-3, 3)),
						Transparency = 1,
					}
				)
			end
			U.burst(24)
			local wave = A.part(room, "Landing", V(0.09, 1, 1), F(impact.X, 0.38, impact.Z) * R(0, math.pi / 4, math.pi / 2),
				"FFDE82", Enum.Material.Neon, false, Enum.PartType.Block)
			U.tween(wave, 0.52, { Size = V(0.09, 19, 19), Transparency = 1 })
		end
		U.cue("stamp", cinema)
		caption.Text = "STARTING IQ: 0   /   15 GATES"

		local function puff(origin, count, spread)
			if reduced then return end
			for i = 1, count do
				local angle = i * math.pi * 2 / count + math.random() * 0.6
				local mote = A.part(room, "Dust", V(0.16, 0.16, 0.16), F(origin), "F5EAD6", Enum.Material.SmoothPlastic, false, Enum.PartType.Ball)
				mote.CastShadow = false
				mote.Transparency = 0.32
				U.tween(mote, 0.40, {
					Position = origin + V(math.cos(angle) * spread, 0.25 + math.random() * 0.45, math.sin(angle) * spread),
					Size = V(0.38, 0.38, 0.38),
					Transparency = 1,
				})
			end
		end

		local hum = actor:FindFirstChildOfClass("Humanoid")
		local rigHeight = if hum then hum.HipHeight + actor.HumanoidRootPart.Size.Y * 0.5 else 3
		if hum and hum.RigType == Enum.HumanoidRigType.R6 and actor:FindFirstChild("Left Leg") then
			rigHeight += actor["Left Leg"].Size.Y
		end
		local landingFrame = cam.CFrame
		local landingLens = cam.FieldOfView
		local startDelta = landingFrame.Position - impact
		local startAz = math.atan2(startDelta.X, startDelta.Z)
		local startR = math.sqrt(startDelta.X * startDelta.X + startDelta.Z * startDelta.Z)
		local startY = landingFrame.Position.Y

		local crashDur = Flight.crashDuration
		local dustDur = Flight.dustDuration
		local holdDur = 0.62
		local totalDur = crashDur + dustDur + holdDur
		local settled = false
		local rollCued, catchCued, stepCued = false, false, false
		local bL1, bL2, bR1, bR2, bLegR, bLegL = false, false, false, false, false, false
		if not reduced then
			focus.InFocusRadius = 8
			focus.FarIntensity = 0
			focus.NearIntensity = 0
			focus.Enabled = true
		end

		if not animate(totalDur, function(u)
			local el = u * totalDur
			local actorY = goal.Y
			local legDip = 0
			if not settled then
				if el < crashDur then
					local crashT = el / crashDur
					local crashCF, slide = Flight.crash(joints, crashT, reduced, rigHeight)
					local basePos = impact:Lerp(goal, slide)
					local finalCF = F(basePos) * crashCF
					actor:PivotTo(finalCF)
					actorY = finalCF.Position.Y
					if not rollCued and crashT >= 0.14 then
						rollCued = true
						local snd = U.schoolAudio("scuff", cinema)
						if typeof(snd) == "Instance" then snd.PlaybackSpeed = 0.94 elseif not snd then U.cue("land", cinema) end
						puff(V(basePos.X, math.max(0.45, goal.Y - rigHeight + 0.35), basePos.Z), 3, 0.95)
					end
					if not catchCued and crashT >= 0.42 then
						catchCued = true
						local snd = U.schoolAudio("scuff", cinema)
						if typeof(snd) == "Instance" then snd.PlaybackSpeed = 1.08 elseif not snd then U.cue("land", cinema) end
						puff(V(goal.X, math.max(0.45, goal.Y - rigHeight + 0.3), goal.Z - 0.55), 3, 0.85)
					end
					if not stepCued and crashT >= 0.64 then
						stepCued = true
						local tap = U.schoolAudio("floorStep", cinema)
						if typeof(tap) == "Instance" then tap.PlaybackSpeed = 0.94 end
					end
					if crashT < 0.16 then
						mouthOverride = 0.52 * math.sin(math.pi * crashT / 0.16)
					elseif crashT > 0.42 and crashT < 0.56 then
						mouthOverride = 0.24 * math.sin(math.pi * (crashT - 0.42) / 0.14)
					else
						mouthOverride = 0
					end
				else
					local dustT = math.min(1, (el - crashDur) / dustDur)
					local dustCF = Flight.dustOff(joints, dustT, reduced)
					local handoff = ease(math.clamp((dustT - 0.78) / 0.22, 0, 1))
					local livePos = if root.Parent and (root.Position - goal).Magnitude < 1.5 then root.Position else goal
					local flatLook = if root.Parent then V(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) else V(0, 0, -1)
					local targetYaw = if flatLook.Magnitude > 0.01 then math.atan2(-flatLook.X, -flatLook.Z) else 0
					local finalCF = F(goal:Lerp(livePos, handoff)) * R(0, targetYaw * handoff, 0) * dustCF
					actor:PivotTo(finalCF)
					actorY = finalCF.Position.Y
					local legU = math.clamp((dustT - 0.58) / 0.28, 0, 1)
					legDip = math.sin(math.pi * legU) ^ 2

					if not bL1 and dustT >= 0.25 then
						bL1 = true
						puff(finalCF.Position + V(-0.95, 0.65, -0.25), 2, 0.55)
					end
					if not bL2 and dustT >= 0.34 then
						bL2 = true
						puff(finalCF.Position + V(-0.9, 0.45, -0.35), 2, 0.45)
					end
					if not bR1 and dustT >= 0.47 then
						bR1 = true
						puff(finalCF.Position + V(0.95, 0.6, -0.25), 2, 0.55)
					end
					if not bR2 and dustT >= 0.55 then
						bR2 = true
						puff(finalCF.Position + V(0.85, 0.4, -0.35), 2, 0.45)
					end
					if not bLegR and dustT >= 0.69 then
						bLegR = true
						puff(finalCF.Position + V(0.45, -0.75, -0.45), 2, 0.55)
					end
					if not bLegL and dustT >= 0.76 then
						bLegL = true
						puff(finalCF.Position + V(-0.45, -0.75, -0.45), 2, 0.55)
					end
					if dustT > 0.04 and dustT < 0.20 then
						mouthOverride = 0.22 * math.sin(math.pi * (dustT - 0.04) / 0.16)
					elseif dustT > 0.82 and dustT < 0.95 then
						mouthOverride = 0.14 * math.sin(math.pi * (dustT - 0.82) / 0.13)
					else
						mouthOverride = 0
					end

					if dustT >= 1 then
						settled = true
						mouthOverride = nil
						U.cinemaMouth = 0
						for part, v in hide do
							if part.Parent then
								part.LocalTransparencyModifier = v
							end
						end
						table.clear(hide)
						if U.releaseFace then U.releaseFace(actor) end
						U.cinemaActor = char
						if U.syncCinemaFace then U.syncCinemaFace() end
						actor:Destroy()
						caption.Text = "MISSION   /   REACH GENIUS RANK"
					end
				end
			end

			local liveRootPos = if root.Parent then root.Position else goal
			local endEye = liveRootPos + V(0, 4.7, 13.4)
			local endAim = liveRootPos + V(0, 0.85, -3)
			local inT = ease(math.clamp(el / (crashDur + 0.15), 0, 1))
			local outT = ease(math.clamp((el - (crashDur + dustDur * 0.68)) / (dustDur * 0.32 + holdDur), 0, 1))
			local drift = ease(math.clamp((el - crashDur) / (dustDur * 0.68), 0, 1))
			local heroAz = if reduced then 0.48 else 2.05 - 0.18 * drift
			local heroR = if reduced then 9.4 else 6.6 - 0.25 * math.sin(math.pi * drift) + 0.30 * drift
			local heroY = (if reduced then goal.Y + 2.2 else goal.Y + 0.95 - 0.28 * legDip)
			local heroFov = if reduced then landingLens + (old - landingLens) * 0.5 else 44

			local az = startAz + (heroAz - startAz) * inT + (0 - heroAz) * outT
			local r = startR + (heroR - startR) * inT + (13.4 - heroR) * outT
			local eyeY = startY + (heroY - startY) * inT + (endEye.Y - heroY) * outT
			local pivT = ease(math.clamp(el / (crashDur * 0.56), 0, 1))
			local piv = impact:Lerp(goal, pivT):Lerp(liveRootPos, outT)
			local eye = V(piv.X + r * math.sin(az), eyeY, piv.Z + r * math.cos(az))
			local heroAim = goal + V(0, 0.36 - 0.34 * legDip + (actorY - goal.Y) * 0.45, 0)
			local aim = impact:Lerp(heroAim, inT):Lerp(endAim, outT)
			local fov = landingLens + (heroFov - landingLens) * inT + (old - heroFov) * outT

			cam.FieldOfView = fov
			cam.CFrame = CFrame.lookAt(eye, aim)
			if U.settings.Shake and not reduced then
				if el < crashDur * 0.22 then
					local k = 1 - el / (crashDur * 0.22)
					local jolt = math.sin(el * 52) * k * k
					cam.CFrame *= R(0.018 * jolt, 0, 0.024 * jolt)
				elseif el > crashDur * 0.40 and el < crashDur * 0.52 then
					local k = math.sin(math.pi * (el - crashDur * 0.40) / (crashDur * 0.12))
					cam.CFrame *= R(-0.008 * k, 0, 0.009 * k)
				end
			end
			if not reduced then
				local dofIn = ease(math.clamp((el - crashDur * 0.65) / (crashDur * 0.40), 0, 1))
				local dofOut = 1 - ease(math.clamp((el - (crashDur + dustDur * 0.66)) / (dustDur * 0.30), 0, 1))
				local dof = dofIn * dofOut
				focus.FarIntensity = 0.16 * dof
				focus.NearIntensity = 0.08 * dof
				focus.FocusDistance = (eye - aim).Magnitude
			end
		end) then return end
		focus.Enabled = false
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
