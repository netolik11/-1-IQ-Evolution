-- Local film prop. The seat, backrest and piston rods track the same hinge.
local Launcher={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local function smooth(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end

function Launcher.build(machine,classroom,A)
	local console=machine.Console
	local pivot=machine.Pivot.CFrame.Position
	local plate,rods={},{}
	local pad,back
	local function trim(name,offset,size,color)
		return A.part(machine,name,size,console.CFrame*F(offset),color,Enum.Material.Metal)
	end
	for _,p in machine:GetChildren() do
		if p.Name=="Seat" or p.Name=="Arm" then plate[p]=p.CFrame end
		if p.Name=="Piston" then rods[p]=p.CFrame.Position end
	end
	for _,p in classroom:GetChildren() do
		if p:IsA("BasePart") and p.Name=="Decor" and math.abs(p.Size.X-2.65)<.01 and math.abs(p.CFrame.Position.X)<.1 then
			if p.Size.Y<.3 then pad=p else back=p end
		end
	end
	local backCF=back.CFrame
	local joint=backCF.Position-V(0,back.Size.Y/2,0)
	plate[pad]=pad.CFrame
	console.Color=Color3.fromHex("293647")
	local bars={}
	for _,side in {-1,1} do
		trim("Guard",V(.624*side,.424,0),V(.074,.11,1.18),"EBA536")
		trim("Guard",V(.624*side,0,.633),V(.074,.73,.061),"EBA536")
		for _,z in {-.49,.49} do
			trim("Bolt",V(.624*side,.49,z),V(.058,.035,.072),"697888")
		end
	end
	for i=1,5 do
		bars[i]=trim("Indicator",V((i-3)*.21,.11,.645),V(.16,.154,.055),"4C535C")
	end
	trim("Slot",V(0,-.13,.63),V(.99,.092,.035),"0D1421")
	local warning=Instance.new("PointLight")
	warning.Color=Color3.fromHex("FF6939")
	warning.Brightness=0
	warning.Range=6
	warning.Parent=machine.Button
	local armed=0
	local function charge(progress)
		local current=math.clamp(math.floor(5*progress),0,5)
		if current==armed then return end
		for i=armed+1,current do
			bars[i].Color=Color3.fromHex(if i>3 then "FF482C" else "FFBB38")
			bars[i].Material=Enum.Material.Neon
		end
		armed=current
		warning.Brightness=.42+.24*current
		machine.Button.Material=Enum.Material.Neon
	end
	local function tilt(angle,fold)
		local delta=F(pivot)*R(angle,0,0)*F(-pivot)
		for p,cf in plate do p.CFrame=delta*cf end
		back.CFrame=delta*F(joint)*R(fold*1.51,0,0)*F(-joint)*backCF
		for p,point in rods do
			local start=V(point.X,.07,point.Z)
			local finish=delta*V(point.X,1.1,point.Z)
			p.Size=V(.39,(finish-start).Magnitude,.39)
			p.CFrame=CFrame.lookAt((start+finish)/2,finish)*R(math.pi/2,0,0)
		end
	end
	return charge,tilt
end

Launcher.duration = 0.72

-- Spring impulse accelerates the student off the seat and cleanly past the
-- classroom double doors (z = 14 -> 16.8), matching the first outdoor frame.
function Launcher.path(u, reduced, exitY)
	local targetY = exitY or 4.95
	local w = 0.20
	local norm = 1 - w * (1 - 2 / math.pi)
	local s = if u < w
		then (2 * w / math.pi) * (1 - math.cos(math.pi * u / (2 * w)))
		else u - w * (1 - 2 / math.pi)
	local travel = s / norm
	local here = V(
		0,
		3.08 + (targetY - 3.08) * travel + 0.28 * math.sin(math.pi * u) * (1 - 0.5 * u),
		16.8 * travel
	)
	local t = smooth(u)
	local tX = smooth(math.min(1, u / 0.72))
	local lagZ = if reduced then 0 else -1.15 * math.sin(math.pi * u) * (1 - u) ^ 1.5
	local eye = here + V(3.28 * (1 - tX), 1.15 - 4.20 * t, 7.65 + 6.55 * t + lagZ)
	local scale = if reduced then 0.35 else 1
	local endPitch = math.rad(34 * scale)
	local endYaw = math.rad(-12 * scale)
	local endRoll = math.rad(6 * scale)
	local kickEase = smooth(math.min(1, u / 0.34))
	local whip = math.sin(math.pi * math.min(1, u / 0.72)) ^ 2 * (1 - u)
	local pitch = 0.13 + (endPitch - 0.13) * kickEase + (if reduced then 0.04 else 0.20) * whip
	local yaw = endYaw * t
	local roll = endRoll * t + (if reduced then 0 else 0.05) * whip
	local fov = 56 - 19 * t + (if reduced then 0 else 5.2 * math.sin(math.pi * u) * (1 - u) ^ 2)
	return here, eye, R(0, yaw, 0) * R(pitch, 0, roll), fov
end

function Launcher.burst(room, A, pos, reduced)
	local origin = pos(0, 1.56, 0)
	local pieces = {}
	local count = if reduced then 0 else 12
	for i = 1, count do
		local p = A.part(room, "Jet", V(0.086, 0.086, 0.55), F(origin), "FFD780", Enum.Material.Neon)
		p.CastShadow = false
		local angle = i * math.pi * 2 / count
		local dir = V(1.3 * math.cos(angle), 0.55 + 0.75 * (i % 3), 0.95 + 0.75 * math.sin(angle)).Unit
		pieces[i] = { p, dir }
	end
	return function(t)
		for i, pair in pieces do
			local p, dir = pair[1], pair[2]
			local u = math.min(1, t / (0.26 + 0.032 * (i % 5)))
			local point = origin + dir * (1.1 + (4.2 + i % 3) * u) - V(0, 1.4 * u * u, 0)
			p.CFrame = CFrame.lookAt(point, point + dir)
			p.Size = V(0.085, 0.085, 0.22 + 1.25 * math.sin(u * math.pi))
			p.Transparency = u * u
			if u >= 1 then
				p:Destroy()
				pieces[i] = nil
			end
		end
	end
end
return Launcher
