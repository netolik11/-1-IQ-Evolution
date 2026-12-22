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
	local cinema = Instance.new("ScreenGui")
	cinema.Name = "SkyAcademyCinema"
	cinema.DisplayOrder = 30
	cinema.ResetOnSpawn = false
	cinema.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	cinema.ScreenInsets = Enum.ScreenInsets.None
	cinema.Parent = U.gui.Parent
	local layer = U.frame(cinema, 0, 0, 0, 0)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 22
	layer.Size = UDim2.fromScale(1, 1)
	local reduced = U.settings.Reduced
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
	for _, y in {0, 0.935} do
		local bar = U.frame(layer, 0, 0, 0, 0, "081427", 0)
		bar.Size = UDim2.fromScale(1, 0.065)
		bar.Position = UDim2.fromScale(0, y)
	end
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
		U.inCinema = false
		focus:Destroy()
		grade:Destroy()
		room:Destroy()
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
	local skip = U.button(layer, "Skip  ›", 0, 0, 104, 45, U.blue, stop)
	skip.ZIndex = 10
	skip.Position = UDim2.new(1, -130, 0, 16)
	U.focus(skip)
	local subtitle = U.frame(layer, 0, 0, 0, 0, "081427", 12)
	subtitle.BackgroundTransparency = 0.16
	subtitle.Size = UDim2.fromScale(0.68, 0.085)
	subtitle.Position = UDim2.fromScale(0.16, 0.825)
	local caption = U.label(subtitle, "SKY ACADEMY    /    FINAL EXAM    /    15:00", 0, 0, 100, 60, 25)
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
				if o.Name == "Arm" then
					game:GetService("TweenService")
						:Create(
							o,
							TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
							{ CFrame = o.CFrame * R(0.28, 0, 0) }
						)
						:Play()
				end
			end
		end
		local teacher = A.teacher(room, F(pos(-2, 0, -6)))
		-- The avatar clone remains local to this camera.
		local arch = char.Archivable
		char.Archivable = true
		local cloned, actor = pcall(char.Clone, char)
		char.Archivable = arch
		if not cloned or not actor then return end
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
		local function firstPerson(active)
			for _, part in actor:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = if active then 1 else 0
				end
			end
		end
		local paper = box(room, 0, 2.8, -2, 2.5, 0.05, 2.25, "FFFBEB")
		paper.CFrame *= R(-math.pi / 2, 0, 0)
		paper.Size = V(2.5, 2.25, 0.05)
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
		local function animate(seconds, fn)
			local t = os.clock()
			while live do
				local u = math.min(1, (os.clock() - t) / seconds)
				fn(u)
				if u >= 1 then
					break
				end
				game:GetService("RunService").RenderStepped:Wait()
			end
			return live
		end
		local function bubble(words)
			local field = U.frame(layer, 0, 0, 0, 0, "FFF8D8")
			field.Position = UDim2.fromScale(0.59, 0.14)
			field.Size = UDim2.fromScale(0.34, 0.22)
			field.Rotation = 4
			local l = U.label(field, words, 0, 0, 0, 0, 36, "202541")
			l.Size = UDim2.fromScale(0.9, 0.9)
			l.Position = UDim2.fromScale(0.05, 0.05)
			l.Font = Enum.Font.FredokaOne
			local line = Instance.new("UIStroke", field)
			line.Thickness = 4
			return field
		end
		-- Match cut from the academy clock to the clock above the blackboard.
		local bell = V(0, 29, C.schoolZ + 1)
		focus.FocusDistance = 27
		cam.FieldOfView = 48
		cam.CFrame = CFrame.lookAt(bell + V(-16, 13, 31), bell)
		U.sound(1)
		if not animate(1.65, function(u)
			local t = u * u * (3 - 2 * u)
			local eye = bell + V(-16 * (1 - t), 13 * (1 - t), 31 - 19 * t)
			focus.FocusDistance = (eye - bell).Magnitude
			cam.CFrame = CFrame.lookAt(eye, bell)
		end) then return end
		U.sound(1.5)
		local clock = pos(0, 10.4, -11)
		cam.CFrame = CFrame.lookAt(clock + V(0, 0, 3.4), clock)
		focus.FocusDistance = 3.4
		if not waitFor(0.45) then return end
		focus.FocusDistance = 10
		cam.FieldOfView = 60
		cam.CFrame = CFrame.lookAt(pos(4.3, 7, 9.3), pos(0, 3.7, -3.8))
		move(CFrame.lookAt(pos(5, 5.7, 5), pos(-0.8, 3.9, -5)), 1.65)
		if not waitFor(1.7) then
			return
		end
		caption.Text = "Wait… 2 + 2 is 22, right?"
		cam.CFrame = CFrame.lookAt(pos(1.3, 5.9, -4.95), pos(0, 4, 0))
		U.sound(1.56)
		if not waitFor(1.35) then
			return
		end
		focus.FocusDistance = 3
		move(CFrame.lookAt(pos(0, 6.4, -1.93), paper.Position, V(0, 0, -1)), 0.42)
		if not waitFor(1.22) then
			return
		end
		caption.Text = ""
		focus.FocusDistance = 6
		local start = teacher:GetPivot()
		cam.CFrame = CFrame.lookAt(pos(5.2, 5, 1.2), pos(-0.6, 3.75, -2.6))
		if
			not animate(1.15, function(u)
				teacher:PivotTo(start * F(0, 0.11 * math.abs(math.sin(u * 12)), 3.44 * u))
			end)
		then
			return
		end
		U.tween(teacher.Arm, 0.36, { CFrame = teacher.Arm.CFrame * F(0.17, 0.46, 0.66) * R(-1.93, 0, 0) })
		U.tween(teacher.Hand, 0.36, { CFrame = F(pos(-0.35, 5, -1.57)) })
		U.tween(paper, 0.36, { CFrame = F(pos(0.93, 4.65, -1.37)) * R(0, -0.15, 0.1) })
		caption.Text = "What… is THIS?!"
		firstPerson(true)
		cam.CFrame = CFrame.lookAt(pos(-0.6, 5.4, 3.5), pos(-0.35, 4.85, -2))
		move(CFrame.lookAt(pos(-0.5, 5.3, 2.85), pos(-0.35, 4.85, -2)), 0.65)
		if not waitFor(1.22) then
			return
		end
		local stamp = U.label(layer, "F   0/100", 0, 0, 1, 1, 155, "F52946")
		stamp.AnchorPoint = Vector2.new(0.5, 0.5)
		stamp.Position = UDim2.fromScale(0.5, 0.49)
		stamp.Size = UDim2.fromScale(1, 1)
		stamp.Rotation = -14
		stamp.TextStrokeTransparency = 0.04
		U.tween(stamp, 0.18, { Size = UDim2.fromScale(0.51, 0.36) })
		flash()
		U.cue("fail")
		U.cue("land")
		exam.Text = "F\n0 / 100"
		exam.TextColor3 = Color3.fromHex("EA213C")
		if U.settings.Shake and not reduced then
			cam.CFrame *= R(0, 0, 0.07)
		end
		if not waitFor(1.45) then
			return
		end
		stamp:Destroy()
		caption.Text = ""
		cam.CFrame = CFrame.lookAt(pos(-3.4, 5.63, 1.8), pos(-1.47, 5.1, -2.5))
		U.tween(teacher.Head, 0.38, { Color = Color3.fromHex("FF8564") })
		U.tween(teacher.Mouth, 0.24, { Size = V(0.7, 0.36, 0.07) })
		local speech = bubble("TWENTY-TWO?!")
		if not U.settings.Reduced then
			for _, s in { -1, 1 } do
				for j = 1, 4 do
					local puff = A.ball(room, F(teacher.Head.Position + V(s, 0, 0)), V(0.26, 0.26, 0.26), "FFFFFF")
					U.tween(
						puff,
						0.5 + j * 0.15,
						{
							Position = puff.Position + V(s * (1 + j * 0.25), j * 0.27, 0),
							Transparency = 1,
							Size = V(0.73, 0.73, 0.73),
						}
					)
				end
			end
		end
		if not waitFor(1.18) then
			return
		end
		speech:Destroy()
		paper:Destroy()
		firstPerson(false)
		caption.Text = "Pass all 15 gates to come back!"
		cam.CFrame = CFrame.lookAt(pos(7, 4.6, 1.6), pos(-0.7, 3.5, -1))
		U.tween(teacher.Leg, 0.23, { CFrame = F(pos(-1.44, 2.1, -1.55)) * R(-1.4, 0, 0) })
		U.tween(teacher.Shoe, 0.23, { CFrame = F(pos(-1.44, 2.08, -0.45)) * R(-1.4, 0, 0) })
		if not waitFor(0.28) then
			return
		end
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
		-- Parenting the long flight sound here also stops it when Skip destroys the cinema.
		for _, cue in {
			{ "impact_explosion_03.mp3", 1.4, 0.36, 1 },
			{ "action_falling.ogg", 1.35, 0.27, 5.4 },
		} do
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxasset://sounds/" .. cue[1]
			sound.PlaybackSpeed = cue[2]
			sound.Volume = cue[3] * U.settings.Sound / 4
			sound.Parent = cinema
			sound:Play()
			task.delay(cue[4], function()
				if sound.Parent then U.tween(sound, 0.12, { Volume = 0 }) end
			end)
		end
		if
			not animate(0.45, function(u)
				actor:PivotTo(F(pos(0, 3.3 + u * 2.25, 6 * u)) * R(-u * 1.6, 0, 0))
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
		if not U.settings.Reduced then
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
		local lastBeat = 0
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
			local beat = math.floor(turn)
			if beat > lastBeat then
				lastBeat = beat
				U.sound(2 ^ ((beat - 1) / 4))
			end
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
				-- Chase over the five districts. Keep the camera above all gate roofs.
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
		if not animate(6.4, fly) then return end
		actor:Destroy()
		for part, v in hide do
			if part.Parent then
				part.LocalTransparencyModifier = v
			end
		end
		table.clear(hide)
		if not U.settings.Reduced then
			for i = 1, 12 do
				local dust = A.ball(room, F(0, 1, 4), V(1, 1, 1), "FFE3A8")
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
			local wave = A.part(room, "Landing", V(0.09, 1, 1), F(goal.X, 0.38, goal.Z) * R(0, 0, math.pi / 2),
				"FFDE82", Enum.Material.Neon, false, Enum.PartType.Cylinder)
			U.tween(wave, 0.52, { Size = V(0.09, 19, 19), Transparency = 1 })
		end
		U.cue("land")
		caption.Text = "15 gates. One last chance to prove it!"
		move(CFrame.lookAt(root.Position + V(0, 9, 14), root.Position + V(0, 2, -6)), 1.55)
		if not waitFor(1.9) then
			return
		end
		caption.Text = "Open your book. Earn that A+!"
		U.cue("start")
		waitFor(1.22)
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
