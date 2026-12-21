local U = require(script.Parent.Parent.UI.UI)
local C = require(game.ReplicatedStorage.Shared.Config)
local A = require(game.ReplicatedStorage.Shared.Assets.Art)
local P = game.Players.LocalPlayer
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
return function(done)
	local char = P.Character
	local cam = workspace.CurrentCamera
	if not char or not char:FindFirstChild("HumanoidRootPart") then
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
	local layer = U.frame(U.gui, 0, 0, 0, 0)
	layer.BackgroundTransparency = 1
	layer.ZIndex = 22
	layer.Size = UDim2.fromScale(1, 1)
	local live = true
	local hide = {}
	local old = cam.FieldOfView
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
		room:Destroy()
		layer:Destroy()
		cam.FieldOfView = old
		cam.CameraType = Enum.CameraType.Custom
		if P.Character then
			cam.CameraSubject = P.Character:FindFirstChildOfClass("Humanoid")
		end
		controls:Enable()
		done()
	end
	removed = P.CharacterRemoving:Connect(stop)
	died = char.Humanoid.Died:Connect(stop)
	local skip = U.button(layer, "Skip  ›", 0, 0, 104, 45, U.blue, stop)
	skip.Position = UDim2.new(1, -115, 0, 7)
	U.focus(skip)
	local caption = U.label(layer, "FINAL EXAM   •   9:00 AM", 0, 0, 100, 60, 31)
	caption.Size = UDim2.fromScale(0.92, 0.16)
	caption.Position = UDim2.fromScale(0.04, 0.81)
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
		local actor = char:Clone()
		char.Archivable = arch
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
		A.text(actor.Head, "?!", 80, 50, 1.7)
		local paper = box(room, 0, 2.8, -2, 2.5, 0.05, 2.25, "FFFBEB")
		local exam = A.text(paper, "2 + 2 = 22\n5 − 3 = 53\n10 ÷ 2 = 102", 380, 320, 0, Enum.NormalId.Top)
		exam.TextColor3 = Color3.fromHex("182449")
		exam.TextStrokeTransparency = 1
		local function move(f, t)
			if shot then
				shot:Cancel()
			end
			shot = U.tween(cam, t, { CFrame = f })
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
		cam.FieldOfView = 60
		cam.CFrame = CFrame.lookAt(pos(4.3, 7, 9.3), pos(0, 3.7, -3.8))
		move(CFrame.lookAt(pos(5, 5.7, 5), pos(-0.8, 3.9, -5)), 2.7)
		if not waitFor(2.8) then
			return
		end
		caption.Text = "Wait… 2 + 2 is 22, right?"
		cam.CFrame = CFrame.lookAt(pos(1.3, 5.9, -4.95), pos(0, 4, 0))
		U.sound(1.56)
		if not waitFor(2.2) then
			return
		end
		move(CFrame.lookAt(pos(0, 5.5, -1.7), paper.Position), 0.48)
		if not waitFor(1.6) then
			return
		end
		caption.Text = ""
		local start = teacher:GetPivot()
		cam.CFrame = CFrame.lookAt(pos(5.2, 5, 1.2), pos(-0.6, 3.75, -2.6))
		if
			not animate(1.6, function(u)
				teacher:PivotTo(start * F(0, 0.11 * math.abs(math.sin(u * 12)), 3.44 * u))
			end)
		then
			return
		end
		U.tween(teacher.Arm, 0.36, { CFrame = teacher.Arm.CFrame * F(0.17, 0.46, 0.66) * R(-1.93, 0, 0) })
		U.tween(teacher.Hand, 0.36, { CFrame = F(pos(-0.35, 5, -1.57)) })
		U.tween(paper, 0.36, { CFrame = F(pos(-0.35, 3.95, -1.57)) * R(math.pi / 2, 0, 0.1) })
		caption.Text = "What… is THIS?!"
		move(CFrame.lookAt(pos(1.4, 5.3, 2), pos(-1.35, 4.57, -2)), 0.65)
		if not waitFor(1.6) then
			return
		end
		local stamp = U.label(layer, "F   0/100", 0, 0, 1, 1, 155, "F52946")
		stamp.AnchorPoint = Vector2.new(0.5, 0.5)
		stamp.Position = UDim2.fromScale(0.5, 0.49)
		stamp.Size = UDim2.fromScale(1, 1)
		stamp.Rotation = -14
		stamp.TextStrokeTransparency = 0.04
		U.tween(stamp, 0.18, { Size = UDim2.fromScale(0.51, 0.36) })
		U.cue("fail")
		U.cue("land")
		exam.Text = "F\n0 / 100"
		exam.TextColor3 = Color3.fromHex("EA213C")
		if U.settings.Shake then
			cam.CFrame *= R(0, 0, 0.07)
		end
		if not waitFor(1.45) then
			return
		end
		stamp:Destroy()
		caption.Text = ""
		cam.CFrame = CFrame.lookAt(pos(-2, 5.63, 1), pos(-1.47, 5.45, -2.5))
		U.tween(teacher.Head, 0.38, { Color = Color3.fromHex("FF8564") })
		U.tween(teacher.Mouth, 0.24, { Size = V(0.7, 0.36, 0.07) })
		local speech = bubble("HOW CAN YOU BE SO SILLY?!")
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
		if not waitFor(1.85) then
			return
		end
		speech:Destroy()
		paper:Destroy()
		caption.Text = "OUT OF MY CLASSROOM!"
		cam.CFrame = CFrame.lookAt(pos(7, 4.6, 1.6), pos(-0.7, 3.5, -1))
		U.tween(teacher.Leg, 0.23, { CFrame = F(pos(-1.44, 2.1, -1.55)) * R(-1.4, 0, 0) })
		U.tween(teacher.Shoe, 0.23, { CFrame = F(pos(-1.44, 2.08, -0.45)) * R(-1.4, 0, 0) })
		if not waitFor(0.28) then
			return
		end
		local boom = U.label(layer, "BOOM!", 0, 0, 0, 0, 140, "FFD431")
		boom.Size = UDim2.fromScale(0.72, 0.38)
		boom.Position = UDim2.fromScale(0.14, 0.08)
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
		U.cue("launch")
		if
			not animate(0.45, function(u)
				actor:PivotTo(F(pos(0, 3.3 + u * 2.25, 6 * u)) * R(-u * 1.6, 0, 0))
			end)
		then
			return
		end
		boom:Destroy()
		caption.Text = "Back to school? Only one way in…"
		local root = char.HumanoidRootPart
		local goal = if (root.Position - Vector3.new(0, 3, 4)).Magnitude < 9
			then root.Position
			else Vector3.new(0, 3.4, 4)
		local launch = V(0, 4.2, C.schoolZ + 1)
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
		cam.FieldOfView = 72
		if
			not animate(6.4, function(u)
				local line = launch:Lerp(goal, u)
				local here = V(line.X, C.flightHeight(u, goal.Y), line.Z)
				actor:PivotTo(F(here) * R(-math.pi * 2 * 4 * u, 0, 0))
				local eye, aim
				if u < 0.115 then
					eye = here + V(8, 4, 16)
					aim = here + V(0, -1, 0)
				elseif u < 0.8 then
					eye = here + V(14, 13, -21)
					aim = here + V(0, -12, 13)
				else
					eye = here + V(5, 8, 15)
					aim = here + V(0, -3, -6)
				end
				cam.CFrame = CFrame.lookAt(eye, aim)
			end)
		then
			return
		end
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
		U.burst(24)
		U.cue("land")
		caption.Text = "15 gates. One last chance to prove it!"
		move(CFrame.lookAt(root.Position + V(0, 9, 14), root.Position + V(0, 2, -6)), 1.55)
		if not waitFor(1.9) then
			return
		end
		caption.Text = "Time to become a GENIUS!"
		U.cue("start")
		waitFor(1.6)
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
