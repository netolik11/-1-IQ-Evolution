local RS = game.ReplicatedStorage
local C = require(RS.Shared.Config)
local A = require(RS.Shared.Assets.Art)
local U = require(script.Parent.Parent.UI.UI)
local campus = require(script.Parent.Campus)(U, A, C)
local players = game.Players
local me = players.LocalPlayer
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local Motion = require(script.Parent.Motion)
local cache = {}
local map = workspace:WaitForChild("Map")
require(script.Parent.Bounds).bind(me,map,C,U)
local life=require(script.Parent.Life)(map,A,U,campus)
require(script.Parent.WorldEvents).bind(map,U,A,campus)
local function clear(p)
	local row = cache[p]
	if row then
		for _, m in row.models do
			m:Destroy()
		end
		if row.label and row.label.Parent then
			row.label.Parent:Destroy()
		end
		cache[p] = nil
	end
end
players.PlayerRemoving:Connect(clear)
local function refresh(p, c)
	local str = p:GetAttribute("Buddies") or ""
	if p ~= me and U.settings.Hide then
		str = ""
	end
	local row = cache[p]
	if not row or row.str ~= str or row.c ~= c then
		clear(p)
		row = { str = str, c = c, models = {}, animate = {} }
		cache[p] = row
		for n in str:gmatch("%d+") do
			local m = A.pet(workspace, tonumber(n))
			A.text(m.PrimaryPart, C.pets[tonumber(n)], 90, 17, 1.4)
			m:PivotTo(c:GetPivot())
			campus.trail(m.PrimaryPart)
			table.insert(row.models, m)
			row.animate[m] = Motion.bind(m)
		end
	end
	if not row.label and c:FindFirstChild("Head") then
		row.label = A.text(c.Head, "", 125, 22, 2.75)
	end
	if row.label and row.label.Parent then
		row.label.Text = p:GetAttribute("Rank") or ""
	end
	return row
end
local ticked = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	ticked += dt
	if ticked < 1/40 then
		return
	end
	local blend = 1 - math.exp(-9*ticked)
	ticked = 0
	local quiet = campus.reduced()
	local t = os.clock()
	for _, p in players:GetPlayers() do
		local c = p.Character
		if not c or not c:FindFirstChild("HumanoidRootPart") then
			clear(p)
			continue
		end
		if U.inCinema then
			clear(p)
			continue
		end
		local row = refresh(p, c)
		local root = c.HumanoidRootPart
		local velocity = root.AssemblyLinearVelocity
		local speed = math.clamp(velocity.Magnitude/25,0,1)
		local far = workspace.CurrentCamera and (workspace.CurrentCamera.CFrame.Position-root.Position).Magnitude>92
		for i, m in row.models do
			local phase = t + i*.74 + (p.UserId%53)*.11
			local still = quiet or far or U.inCinema
			local distance = (m:GetPivot().Position-root.Position).Magnitude
			m.PrimaryPart.Wake.Enabled = not still and speed>.16 and distance<12
			local win=math.clamp(((row.cheer or 0)-t)/.88,0,1)
			local bob = if still then 0 else .168*math.sin(phase*3.45)+speed*.23+1.21*math.sin(win*math.pi)
			local side = (i-(#row.models+1)*.5)*2.56
			local roll = if still then 0 else -.095*math.sin(phase*2)+.11*speed
			local yaw = if still then 0 else math.sin(phase*1.82)*.138+math.clamp((i-(#row.models+1)*.5)*.43,-.63,.63)*(1-speed)
			local pitch = if still then 0 else -speed*.135+.059*math.cos(phase*3.45)
			local goal = root.CFrame*F(side,bob+.38,3.65+math.abs(side)*.23)*R(pitch,yaw,roll)
			m:PivotTo(if distance>30 then goal else m:GetPivot():Lerp(goal,blend))
			if not far or not row.far then row.animate[m](phase,speed,still) end
		end
		row.far = far
	end
end)
local X = {}
task.spawn(function()
	local props = {}
	for i = 1, 8 do
		local m = map:WaitForChild("Target" .. i)
		props[i] = { m, m:GetPivot() }
	end
	local symbols = {}
	for i = 1, 6 do
		symbols[i] = map:WaitForChild("Symbol" .. i):WaitForChild("BillboardGui")
	end
	while task.wait(0.07) do
		if campus.reduced() or U.inCinema or not workspace.CurrentCamera then
			continue
		end
		local t = os.clock()
		for i, v in props do
			if (workspace.CurrentCamera.CFrame.Position - v[2].Position).Magnitude < 56 then
				v[1]:PivotTo(v[2] * F(0, 0.24 * math.sin(2 * t + i), 0) * R(0, math.sin(t + i) * 0.19, 0))
			end
		end
		for i, g in symbols do
			g.StudsOffsetWorldSpace = V(0, 9 + math.sin(t * 1.7 + i), 0)
		end
	end
end)
function X.spark(p, event)
	if cache[p] and event=="Victory" then cache[p].cheer=os.clock()+.88 end
	if p==me and event=="Born" then U.cue("rebirth") end
	if campus.reduced() or not p.Character then
		return
	end
	local r = p.Character:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.42, 1)
	emitter.Color = ColorSequence.new(Color3.fromHex("FFF575"), Color3.fromHex("79FFFF"))
	emitter.Speed = NumberRange.new(3, 10)
	emitter.SpreadAngle = Vector2.new(70, 70)
	emitter.Parent = r
	emitter:Emit(if event == "Start" then 5 else 18)
	game.Debris:AddItem(emitter, 1.3)
	if event == "Born" then
		local o = A.part(workspace, "Pulse", V(2,.1,2), r.CFrame*CFrame.Angles(0,.785,0), "AC6BFF", Enum.Material.Neon)
		o.Transparency = 0.42
		U.tween(o, 1, { Size = V(23, .05, 23), Transparency = 1 })
		game.Debris:AddItem(o, 1)
		for i = 1, 4 do
			local m = A.model(workspace, "Pages")
			A.book(m, r.CFrame * R(0, i * 1.57, 0) * F(0, 1, 5))
			for _, v in m:GetChildren() do
				U.tween(v, 1, { Position = v.Position + V(0, 9, 0), Transparency = 1 })
			end
			game.Debris:AddItem(m, 1)
		end
	end
end
function X.study(zone, n)
	U.cue("study")
	if campus.reduced() then
		return
	end
	local avatar = me.Character
	local book = avatar and avatar:FindFirstChild("StudyBook")
	if not book or not book.PrimaryPart then
		return
	end
	local pos = book.PrimaryPart.Position
	local motor = book.PrimaryPart:FindFirstChild("ReadGrip")
	if motor and not motor:GetAttribute("Flip") then
		motor:SetAttribute("Flip", true)
		local grip = motor.C0
		U.tween(motor, 0.11, { C0 = grip * F(0, 0.15, -0.1) * R(0.27, 0, 0.08) })
		task.delay(0.13, function()
			if motor.Parent then
				U.tween(motor, 0.12, { C0 = grip })
				task.wait(0.13)
				motor:SetAttribute("Flip", false)
			end
		end)
	end
	zone = zone or 1
	local page = A.part(workspace, "Page", V(0.5, 0.035, 0.66), F(pos + V(0, 0.25, 0)), A.colors[zone])
	A.text(page, ({ "＋", "π", "×", "√", "%", "Σ", "∞", "÷" })[zone] or "★", 27, 27, 1)
	U.tween(page, 0.54, { CFrame = page.CFrame * F(math.random(-2, 2), 3, 0) * R(0, 0, 2.8), Transparency = 1 })
	game.Debris:AddItem(page, 0.55)
	local c = me.Character
	local joint = c and (c:FindFirstChild("LeftShoulder", true) or c:FindFirstChild("Left Shoulder", true))
	-- New avatar constraints expose a read-only C0. The book grip animates on both rigs.
	if joint and joint:IsA("Motor6D") and not joint:GetAttribute("Studying") then
		joint:SetAttribute("Studying", true)
		local cf = joint.C0
		U.tween(joint, 0.11, { C0 = cf * R(0.95 + zone * 0.08, 0, 0) })
		task.delay(0.13, function()
			if not joint.Parent then return end
			U.tween(joint, 0.1, { C0 = cf })
			task.wait(0.11)
			joint:SetAttribute("Studying", false)
		end)
	end
end
function X.hit(i, broken)
	local m = map:FindFirstChild("Board" .. i)
	if not m or campus.reduced() then
		return
	end
	local face = m.Face
	life.impact(face,i,broken)
	local pos = face.Position
	if broken then
		U.cue("breakBoard")
		campus.breakGate(face, i)
		X.spark(me, "Victory")
	else
		for _ = 1, 6 do
			local o = A.part(
				workspace,
				"Chalk",
				V(0.29, 0.55, 0.22),
				F(pos + V(math.random(-5, 5), 0, 1)),
				"FFFFFF"
			)
			U.tween(
				o,
				0.65,
				{ CFrame = o.CFrame * F(math.random(-4, 4), math.random(-5, 4), 3) * R(3, 1, 1), Transparency = 1 }
			)
			game.Debris:AddItem(o, 0.7)
		end
		face.Position += V(0.32, 0, 0)
		U.tween(face, 0.14, { Position = pos })
	end
	local h = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if h and U.settings.Shake then
		h.CameraOffset = V(0.3, 0.13, 0)
		U.tween(h, 0.15, { CameraOffset = V() })
	end
end
return X
