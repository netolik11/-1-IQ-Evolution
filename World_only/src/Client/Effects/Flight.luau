-- A single, horizon-stable ballistic tracking shot. Progress carries launch
-- momentum through the doorway, decays with air drag and eases into landing.
local Flight = {}
local V, F, R = Vector3.new, CFrame.new, CFrame.Angles
local pi = math.pi
local LAUNCH_TIME = 0.72
local BASE_VIEW = math.sqrt(14.2 ^ 2 + 3.05 ^ 2) * math.tan(math.rad(37 * 0.5))

local function ease(z)
	local t = math.clamp(z, 0, 1)
	return t * t * t * (10 + t * (6 * t - 15))
end

local function ramp(t, width)
	if t >= width then
		return t - width * 0.5
	end
	local a = t / width
	return width * a ^ 3 * (1 - 0.5 * a)
end

function Flight.progress(t)
	local inTime = 0.16
	local initial = 0.26
	local distance = 1 - 0.5 * inTime * (1 - initial)
	return (initial * t + (1 - initial) * ramp(t, inTime)) / distance
end

function Flight.height(C, u, landing)
	-- Single ballistic arc starting flush with classroom doorway exit (4.95).
	return C.flightHeight(u, landing) + (0.75 + 154 * u) * (1 - u) ^ 4
end

function Flight.camera(here, u, reduced)
	local wave = math.sin(pi * u) ^ 2
	local profile = if reduced then 0 else 0.64 * wave * (1.18 - 0.36 * u)
	local rush = if reduced then 0 else wave * (1.25 - 0.5 * u)
	local fov = 37 + 6.0 * rush
	local dist = BASE_VIEW / math.tan(math.rad(fov * 0.5))
	-- Lower the lens smoothly near touchdown so ground clearance stays monotonic without a pitch snap.
	local drop = 3.05 + 1.85 * ease((here.Y - 4.95) / 14.0) - 0.50 * ease((u - 0.86) / 0.14)
	local dropEff = math.min(here.Y - 0.78, drop)
	local reach = math.sqrt(math.max(4, dist * dist - dropEff * dropEff))
	local eye = here + V(reach * math.sin(profile), -dropEff, reach * math.cos(profile))
	local aimLead = if reduced then 0 else 0.32 * wave * (1 - 2 * u)
	return eye, here + V(0, aimLead, 0), fov
end

-- Time is measured from the doorway (t = -0.72 at seat release, t = 5.82 at touchdown).
local degrees = math.pi / 180
local function sample(keys, seconds)
	if seconds <= keys[1][1] then
		return keys[1][2]
	end
	for i = 2, #keys do
		local right = keys[i]
		if seconds > right[1] then
			continue
		end
		local left = keys[i - 1]
		local duration = right[1] - left[1]
		local t = (seconds - left[1]) / duration
		local before = keys[i - 2]
		local after = keys[i + 1]
		local incoming = if before then (right[2] - before[2]) / (right[1] - before[1]) else Vector3.zero
		local outgoing = if after then (after[2] - left[2]) / (after[1] - left[1]) else Vector3.zero
		return left[2]:Lerp(right[2], t * t * (3 - 2 * t))
			+ duration * t * (1 - t) * ((1 - t) * incoming - t * outgoing)
	end
	return keys[#keys][2]
end

-- Shoulder flexion, lateral abduction, elbow bend:
-- launch recoil -> startled grab -> steep climb -> apex flare -> descent brake -> landing group.
local leftArm = {
	{ -0.72, V(0, 0, 0) }, { -0.56, V(-26, 42, 22) }, { -0.24, V(64, 54, 34) }, { 0.00, V(24, 108, 20) },
	{ 0.62, V(-32, 64, 18) }, { 1.32, V(48, 36, 52) }, { 2.08, V(14, 134, 16) }, { 2.94, V(-34, 72, 24) },
	{ 3.72, V(56, 118, 36) }, { 4.38, V(-16, 58, 22) }, { 4.94, V(50, 44, 42) }, { 5.46, V(18, 18, 16) },
	{ 5.82, V(0, 0, 0) },
}
local rightArm = {
	{ -0.72, V(0, 0, 0) }, { -0.54, V(-16, 50, 14) }, { -0.22, V(34, 88, 24) }, { 0.00, V(62, 74, 38) },
	{ 0.52, V(14, 124, 18) }, { 1.18, V(-34, 52, 20) }, { 1.88, V(54, 48, 48) }, { 2.68, V(10, 136, 16) },
	{ 3.44, V(-28, 60, 26) }, { 4.14, V(54, 114, 40) }, { 4.86, V(44, 48, 38) }, { 5.44, V(16, 16, 14) },
	{ 5.82, V(0, 0, 0) },
}
-- Hip flexion, knee bend, outward splay:
-- seat-kick tuck -> climb stagger -> apex arch -> descent scramble -> pre-landing tuck & extend.
local leftLeg = {
	{ -0.72, V(78.5, 0, 0) }, { -0.55, V(86, 54, 6) }, { -0.24, V(30, 58, 12) }, { 0.00, V(14, 38, 11) },
	{ 0.64, V(66, 74, 14) }, { 1.34, V(-28, 28, 10) }, { 2.14, V(58, 70, 16) }, { 2.96, V(-30, 22, 12) },
	{ 3.76, V(56, 72, 14) }, { 4.42, V(-18, 34, 10) }, { 4.96, V(48, 64, 8) }, { 5.46, V(16, 22, 3) },
	{ 5.82, V(0, 0, 0) },
}
local rightLeg = {
	{ -0.72, V(78.5, 0, 0) }, { -0.54, V(80, 44, 5) }, { -0.22, V(62, 68, 10) }, { 0.00, V(48, 64, 14) },
	{ 0.54, V(-22, 30, 10) }, { 1.22, V(62, 74, 15) }, { 1.98, V(-30, 24, 12) }, { 2.82, V(60, 74, 15) },
	{ 3.58, V(-28, 28, 11) }, { 4.28, V(52, 68, 13) }, { 4.90, V(44, 58, 8) }, { 5.44, V(14, 20, 3) },
	{ 5.82, V(0, 0, 0) },
}
-- Pitch follows the ballistic velocity tangent; yaw stays within a natural 3/4 turn.
local body = {
	{ 0.00, V(34, -12, 6) }, { 0.55, V(46, -24, 11) }, { 1.20, V(38, -36, 6) },
	{ 1.95, V(12, -38, -5) }, { 2.65, V(-14, -34, -10) }, { 3.35, V(-28, -26, 7) },
	{ 4.10, V(-24, -18, 9) }, { 4.75, V(-6, -9, -5) }, { 5.35, V(7, -2, 2) },
	{ 5.62, V(-3, 0, 0) }, { 5.82, V(0, 0, 0) },
}
local gaze = {
	{ -0.72, V(0, 0, 0) }, { -0.54, V(-16, 5, 3) }, { -0.20, V(14, -10, -6) }, { 0.00, V(10, -18, -5) },
	{ 0.68, V(-16, -32, 6) }, { 1.58, V(-8, -26, -7) }, { 2.52, V(-32, -16, 4) },
	{ 3.52, V(-36, 14, -5) }, { 4.32, V(-28, -8, 4) }, { 4.96, V(-22, 2, 0) },
	{ 5.52, V(-6, 0, 0) }, { 5.82, V(0, 0, 0) },
}

-- Apply parent-space rotations to the local stunt double only.
function Flight.setJoint(joint, base, rotation)
	if joint.ClassName == "AnimationConstraint" then
		joint.Transform = base.Rotation:Inverse() * rotation * base.Rotation
	else
		joint.C0 = F(base.Position) * rotation * base.Rotation
	end
end

function Flight.pose(joints, seconds, reduced)
	local strength = if reduced then 0.52 else 1
	local arms = { sample(leftArm, seconds) * degrees, sample(rightArm, seconds) * degrees }
	local legs = { sample(leftLeg, seconds) * degrees, sample(rightLeg, seconds) * degrees }
	local head = sample(gaze, seconds) * (degrees * strength)
	local hipScale = 1 - (1 - strength) * ease((seconds + LAUNCH_TIME) / 0.60)
	local ankleBlend = ease((seconds + LAUNCH_TIME) / 0.45)
	for joint, base in joints do
		local name = joint.Name
		local left = name:find("Left")
		local side = if left then -1 else 1
		local index = if left then 1 else 2
		local arm = arms[index] * strength
		local leg = legs[index] * hipScale
		local rotation
		if name:find("Shoulder") then
			rotation = R(0, 0, side * arm.Y) * R(arm.X, 0, 0)
		elseif name:find("Elbow") then
			rotation = R(arm.Z, 0, 0)
		elseif name:find("Hip") then
			rotation = R(leg.X, 0, side * leg.Z)
		elseif name:find("Knee") then
			rotation = R(-leg.Y, 0, 0)
		elseif name:find("Ankle") then
			rotation = R(0.21 * leg.Y - 0.14 * leg.X * ankleBlend, 0, 0)
		elseif name == "Waist" then
			rotation = R(
				(-0.14 * (legs[1].Y + legs[2].Y) + 0.06 * (arms[1].X + arms[2].X)) * strength,
				0.22 * (arms[2].X - arms[1].X) * strength,
				-0.35 * head.Z
			)
		else
			rotation = R(head.X, head.Y, head.Z)
		end
		Flight.setJoint(joint, base, rotation)
	end
end

Flight.duration = 5.82
function Flight.glide(time, reduced)
	local turn = sample(body, time * Flight.duration) * (degrees * (if reduced then 0.35 else 1))
	return R(0, turn.Y, 0) * R(turn.X, 0, turn.Z)
end

-- Shift weight onto the feet before handing control back to the real rig.
-- With two leg segments, opposite shin and thigh angles keep the foot level.
function Flight.land(joints,t,reduced)
	local load=ease(t/.30)*(1-ease((t-.30)/.70))*(if reduced then .45 else 1)
	local arms=ease(t/.41)*(1-ease((t-.41)/.59))*(if reduced then .45 else 1)
	local bend=.47*load
	local segmented=false
	for motor,base in joints do
		local name=motor.Name
		local side=if name:find("Left") then -1 else 1
		local rotation
		if name:find("Knee") then
			segmented=true
			rotation=R(-2*bend,0,0)
		elseif name:find("Ankle") then
			rotation=R(bend,0,0)
		elseif name:find("Hip") then
			rotation=if name:find(" ") then R(.13*load,0,.11*side*load) else R(bend,0,0)
		elseif name=="Waist" then
			rotation=R(-.25*load,0,0)
		elseif name:find("Shoulder") then
			rotation=R(.37*arms,0,side*.31*arms)
		elseif name:find("Elbow") then
			rotation=R(.24*arms,0,0)
		else
			rotation=R(.11*load,0,0)
		end
		Flight.setJoint(motor,base,rotation)
	end
	if segmented then return F(0,-2*(1-math.cos(bend)),0) end
	-- Classic rigs hinge at the hip only.
	return F(0,-.024*load,0)*R(-.13*load,0,0)
end

Flight.crashDuration = 2.05
Flight.dustDuration = 2.60
Flight.crashSlide = 4.8

local function window(t, a, b, c, d)
	return ease((t - a) / (b - a)) * (1 - ease((t - c) / (d - c)))
end

local function impactEase(z, power)
	local u = math.clamp(z, 0, 1)
	return 1 - (1 - u) ^ (power or 2.4)
end

local function pulse(t, a, b)
	local u = math.clamp((t - a) / (b - a), 0, 1)
	if u <= 0 or u >= 1 then
		return 0
	end
	local s = math.sin(pi * u)
	return s * s
end

-- Ground impact: immediate backward shoulder roll with friction deceleration,
-- hands-and-knees catch, half-kneeling push-off and clean recovery (R15 & R6).
function Flight.crash(joints, t, reduced, rigHeight)
	local height = rigHeight or 3
	local s = height / 3
	local t01 = math.clamp(t, 0, 1)
	local segmented = false
	for motor in joints do
		if motor.Name:find("Knee") then
			segmented = true
			break
		end
	end

	local spin = if reduced then 0 else impactEase(t01 / 0.45, 1.55)
	local slide = if reduced then 0 else impactEase(t01 / 0.48, 2.60)
	local tuck = if reduced then 0 else impactEase(t01 / 0.10, 2.0) * (1 - ease((t01 - 0.26) / 0.18))
	local brace = if reduced
		then impactEase(t01 / 0.18, 2.0) * (1 - ease((t01 - 0.50) / 0.26))
		else window(t01, 0.24, 0.42, 0.56, 0.76)
	local catchDip = if reduced then pulse(t01, 0.08, 0.32) * 0.45 else pulse(t01, 0.39, 0.55)
	local plant = window(t01, 0.54, 0.68, 0.78, 0.98)
	local pushOff = pulse(t01, 0.52, 0.70)
	local stepIn = pulse(t01, 0.72, 0.99)

	local wNorm = math.max(1, tuck + brace + plant)
	local wTuck, wBrace, wPlant = tuck / wNorm, brace / wNorm, plant / wNorm
	local bScale = if reduced then 0.65 else 1
	local rollArc = math.sin(pi * spin)
	local inv = rollArc * rollArc

	local lean = if segmented
		then (0.38 * wBrace + 0.18 * wPlant + 0.07 * catchDip) * bScale
		else (0.24 * wBrace + 0.14 * wPlant + 0.04 * catchDip) * bScale
	local pitch = 2 * pi * spin - lean
	local yaw = (if reduced then 0 else -0.32 * rollArc) + (-0.14 * wPlant + 0.05 * stepIn) * bScale
	local roll = (if reduced then 0 else 0.28 * rollArc) + (-0.08 * wPlant + 0.05 * stepIn) * bScale

	local rHip15 = 1.48 * wTuck + (0.90 * wBrace + 1.02 * wPlant) * bScale
	local lHip15 = 1.48 * wTuck + (0.62 * wBrace + 0.24 * wPlant) * bScale + 0.34 * stepIn * bScale
	local rKnee15 = -2.10 * wTuck + (-2.00 * wBrace - 1.12 * wPlant) * bScale
	local lKnee15 = -2.10 * wTuck + (-1.84 * wBrace - 1.10 * wPlant) * bScale - 0.46 * stepIn * bScale
	local rHip6 = 1.45 * wTuck + (1.36 * wBrace + 0.56 * wPlant) * bScale
	local lHip6 = 1.45 * wTuck + (1.28 * wBrace + 0.30 * wPlant) * bScale + 0.26 * stepIn * bScale

	local offsetY
	local groundBlend = if reduced then 1 else ease((t01 - 0.34) / 0.10)
	if segmented then
		local rollDrop = math.max(0, height - 1.32 * s) * tuck - 0.56 * s * inv * tuck
		local braceDrop = math.max(0, height - 1.66 * s) * brace * bScale
		local plantDrop = math.max(0, height - 2.24 * s) * plant * bScale
		local drop = (rollDrop + braceDrop + plantDrop) / wNorm + (0.06 * catchDip + 0.03 * stepIn) * s * bScale
		local hrpY = height - drop
		if groundBlend > 0 then
			local pEff = -lean
			local hipD = 0.45 * s * math.cos(pEff)
			local rTh, lTh = 0.98 * s * math.cos(pEff + rHip15), 0.98 * s * math.cos(pEff + lHip15)
			local rSh, lSh = 0.98 * s * math.cos(pEff + rHip15 + rKnee15), 0.98 * s * math.cos(pEff + lHip15 + lKnee15)
			local req = math.min(
				height,
				math.max(
					hipD + rTh + 0.20 * s,
					hipD + rTh + rSh + 0.14 * s,
					hipD + lTh + 0.20 * s,
					hipD + lTh + lSh + 0.14 * s
				)
			)
			hrpY += math.max(0, req - hrpY) * groundBlend
		end
		offsetY = hrpY - height
	else
		local rollDrop = math.max(0, height - 1.48 * s) * tuck - 0.62 * s * inv * tuck
		local braceDrop = math.max(0, height - 2.26 * s) * brace * bScale
		local plantDrop = math.max(0, height - 2.76 * s) * plant * bScale
		local drop = (rollDrop + braceDrop + plantDrop) / wNorm + (0.04 * catchDip + 0.03 * stepIn) * s * bScale
		local hrpY = height - drop
		if groundBlend > 0 then
			local pEff = -lean
			local hipD = s * math.cos(pEff)
			local rAng, lAng = pEff + rHip6, pEff + lHip6
			local req = math.min(
				height,
				math.max(
					hipD + 2 * s * math.cos(rAng) + 0.34 * s * math.abs(math.sin(rAng)),
					hipD + 2 * s * math.cos(lAng) + 0.34 * s * math.abs(math.sin(lAng))
				)
			)
			hrpY += math.max(0, req - hrpY) * groundBlend
		end
		offsetY = hrpY - height
	end

	local shiftX = (0.12 * wPlant - 0.05 * stepIn) * s * bScale
	local shiftZ = -0.16 * wPlant * s * bScale

	for motor, base in joints do
		local name = motor.Name
		local left = name:find("Left") ~= nil
		local side = if left then -1 else 1
		local isR6 = name:find(" ") ~= nil
		local rotation = CFrame.identity
		if name:find("Hip") then
			if isR6 then
				local hx = if left then lHip6 else rHip6
				local hz = side * (0.12 * wTuck + (0.22 * wBrace + 0.11 * wPlant) * bScale)
				rotation = R(hx, 0, hz)
			else
				local hx = if left then lHip15 else rHip15
				local hz = side * (0.08 * wTuck + ((if left then 0.12 else 0.16) * wBrace + 0.10 * wPlant) * bScale)
				rotation = R(hx, 0, hz)
			end
		elseif name:find("Knee") then
			rotation = R(if left then lKnee15 else rKnee15, 0, 0)
		elseif name:find("Ankle") then
			local ax = 0.42 * wTuck
				+ ((if left then 0.52 else 0.28) * wBrace + (if left then 0.18 else 0.24) * wPlant) * bScale
				- (if left then 0.14 * stepIn * bScale else 0)
			rotation = R(ax, 0, 0)
		elseif name == "Waist" then
			local wx = -0.62 * wTuck - (0.32 * wBrace + 0.22 * wPlant + 0.12 * catchDip + 0.04 * stepIn) * bScale
			local wy = (if reduced then 0 else -0.14 * rollArc) + (-0.06 * wBrace - 0.14 * wPlant) * bScale
			local wz = (if reduced then 0 else 0.10 * rollArc) - 0.06 * wPlant * bScale
			rotation = R(wx, wy, wz)
		elseif name:find("Shoulder") then
			if isR6 then
				local braceX = (0.96 * wBrace + 0.12 * catchDip - 0.22 * pushOff) * bScale
				local plantX = (if left then 0.26 else 0.62) * wPlant * bScale
				local sx = 1.25 * wTuck + braceX + plantX
				local sz = -side * 0.26 * wTuck
					+ (side * 0.24 * wBrace + (if left then -0.32 else -0.10) * wPlant) * bScale
				rotation = R(sx, 0, sz)
			else
				local braceX = (1.06 * wBrace + 0.14 * catchDip - 0.24 * pushOff) * bScale
				local plantX = ((if left then 0.28 - 0.18 * stepIn else 0.72) * wPlant) * bScale
				local sx = 1.18 * wTuck + braceX + plantX
				local sz = -side * 0.34 * wTuck
					+ (side * 0.22 * wBrace + (if left then -0.38 else -0.14) * wPlant) * bScale
				rotation = R(sx, 0, sz)
			end
		elseif name:find("Elbow") then
			local ex = 1.48 * wTuck
				+ (0.22 * wBrace + 0.34 * catchDip - 0.20 * pushOff + (if left then 0.34 else 0.56) * wPlant) * bScale
			rotation = R(math.max(0, ex), 0, 0)
		else
			local nx = -0.52 * wTuck
				+ (0.32 * wBrace - 0.28 * catchDip + 0.16 * wPlant + 0.04 * stepIn) * bScale
			local ny = (0.08 * wPlant - 0.06 * wBrace) * bScale
			rotation = R(nx, ny, 0)
		end
		Flight.setJoint(motor, base, rotation)
	end
	return F(shiftX, offsetY, shiftZ) * R(0, yaw, 0) * R(pitch, 0, roll), slide
end

-- Unhurried post-crash recovery: head shake, alternate sleeve/chest brushing,
-- bent-knee leg dust-off with weight transfer and confident upright settle.
function Flight.dustOff(joints, t, reduced)
	local t01 = math.clamp(t, 0, 1)
	local scale = if reduced then 0.48 else 1
	local segmented = false
	for motor in joints do
		if motor.Name:find("Knee") then
			segmented = true
			break
		end
	end

	local shakeEnv = window(t01, 0.01, 0.06, 0.14, 0.24)
	local shakePhase = (t01 - 0.01) * 44
	local shakeDamp = 1 - 0.35 * ease((t01 - 0.08) / 0.16)
	local shakeOsc = math.sin(shakePhase) * shakeDamp

	local brushL = window(t01, 0.18, 0.25, 0.37, 0.44)
	local flickL = pulse(t01, 0.23, 0.315) + 0.92 * pulse(t01, 0.315, 0.405)
	local brushR = window(t01, 0.39, 0.46, 0.58, 0.65)
	local flickR = pulse(t01, 0.445, 0.53) + 0.92 * pulse(t01, 0.53, 0.62)
	local brushLegs = window(t01, 0.60, 0.67, 0.80, 0.88)
	local slapR = pulse(t01, 0.65, 0.75) + 0.55 * pulse(t01, 0.77, 0.85)
	local slapL = pulse(t01, 0.72, 0.83)
	local ready = pulse(t01, 0.83, 0.99)

	local knee = (0.09 * shakeEnv + 0.05 * (brushL + brushR) + 0.34 * brushLegs) * scale
	local rootX = (-0.09 * brushL + 0.09 * brushR + 0.07 * (slapR - slapL)) * scale
	local rootPitch = (-(if segmented then 0.08 else 0.16) * brushLegs + 0.03 * ready) * scale
	local rootYaw = (-0.06 * brushL + 0.06 * brushR + 0.05 * (slapL - slapR)) * scale
	local rootRoll = (0.03 * brushL - 0.03 * brushR + 0.03 * (slapR - slapL)) * scale

	for motor, base in joints do
		local name = motor.Name
		local left = name:find("Left") ~= nil
		local side = if left then -1 else 1
		local isR6 = name:find(" ") ~= nil
		local rotation = CFrame.identity
		if name:find("Shoulder") then
			local active = if left then brushR else brushL
			local flick = if left then flickR else flickL
			local present = if left then brushL else brushR
			local slap = if left then slapL else slapR
			local reachX = if isR6 then 0.96 else 1.16
			local acrossZ = if isR6 then 0.44 else 0.57
			local sx = (
				-0.08 * shakeEnv
				+ side * 0.08 * shakeEnv * shakeOsc
				+ reachX * active
				- 0.34 * flick
				+ 0.22 * present
				+ 0.62 * brushLegs
				- 0.36 * slap
				- 0.10 * ready
			) * scale
			local sz = (
				side * (0.10 * shakeEnv + 0.15 * present + 0.12 * brushLegs + 0.18 * slap + 0.08 * ready)
				- side * (acrossZ * active - 0.24 * flick)
			) * scale
			rotation = R(sx, 0, sz)
		elseif name:find("Elbow") then
			local active = if left then brushR else brushL
			local flick = if left then flickR else flickL
			local present = if left then brushL else brushR
			local slap = if left then slapL else slapR
			local ex = (
				0.26 * shakeEnv
				+ 1.26 * active
				- 0.32 * flick
				+ 0.34 * present
				+ 0.52 * brushLegs
				- 0.26 * slap
				+ 0.12 * ready
			) * scale
			rotation = R(math.max(0, ex), 0, 0)
		elseif name == "Waist" then
			local wx = (-0.05 * shakeEnv - 0.08 * (brushL + brushR) - 0.34 * brushLegs + 0.06 * ready) * scale
			local wy = (-0.16 * brushL + 0.17 * brushR + 0.14 * (slapL - slapR)) * scale
			local wz = (-0.07 * shakeEnv * shakeOsc + 0.05 * brushL - 0.05 * brushR + 0.05 * (slapR - slapL)) * scale
			rotation = R(wx, wy, wz)
		elseif name:find("Hip") then
			local hx = if isR6 then 0.12 * knee else knee
			local hz = (side * (0.04 * brushLegs + 0.02 * (brushL + brushR)) + 0.04 * (slapL - slapR)) * scale
			rotation = R(hx, 0, hz)
		elseif name:find("Knee") then
			rotation = R(-2 * knee, 0, 0)
		elseif name:find("Ankle") then
			rotation = R(knee, 0, 0)
		else
			local nx = (-0.14 * shakeEnv - 0.30 * brushL - 0.32 * brushR - 0.40 * brushLegs + 0.08 * ready) * scale
			local ny = (0.44 * shakeEnv * shakeOsc + 0.34 * brushL - 0.32 * brushR + 0.20 * (slapL - slapR)) * scale
			local nz = (0.16 * shakeEnv * math.cos(shakePhase) - 0.10 * brushL + 0.10 * brushR) * scale
			rotation = R(nx, ny, nz)
		end
		Flight.setJoint(motor, base, rotation)
	end

	local rootY = if segmented then -1.6 * (1 - math.cos(knee)) else -0.024 * knee
	return F(rootX, rootY, 0) * R(0, rootYaw, 0) * R(rootPitch, 0, rootRoll)
end

function Flight.scenery(room,A,C,launch,goal,reduced)
	local group=A.model(room,"Flight set")
	-- Broad banks far from the lens keep detail in the sky without fast
	-- foreground flashes. Only the class's loose papers follow the launch.
	for i=1,12 do
		local u=i/13
		local line=launch:Lerp(goal,u)
		local side=if i%2==0 then -1 else 1
		local origin=V(side*(67+8*math.sin(i)),Flight.height(C,u,goal.Y)+22+9*math.sin(i),line.Z-36)
		for j,color in {"C9E2EF","DFEFF9","F4FBFF","FFFEF8"} do
			local cloud=A.part(group,"Bank",V((53+7*math.cos(i))*(1.24-.23*j),3.75,20-j),
				F(origin+V(side*math.sin(j+i)*4,(j-1)*3.69,0)),color)
			cloud.CastShadow=false
		end
	end
	local papers={}
	if not reduced then
		for i=1,4 do
			local sheet=A.part(group,"Loose page",V(.62,.035,.88),F(launch),"FFF6DE")
			sheet.CastShadow=false
			table.insert(papers,sheet)
		end
	end
	return function(here,u)
		for i,p in papers do
			local t=math.min(1,u/(.12+i*.034))
			local side=if i%2==0 then -1 else 1
			local angle=t*4.8+i
			p.CFrame=F(here+V(side*(2.8+i*.54+t*8),.75*math.sin(angle)-10*t*t,-1.8-24*t*t))*
				R(angle,angle*.53,.41*math.sin(angle))
			p.Transparency=1-ease(t/.12)*(1-ease((t-.42)/.55))
			if t>=1 then p:Destroy() papers[i]=nil end
		end
	end,group
end
return Flight
