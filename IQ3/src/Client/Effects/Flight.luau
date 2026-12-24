-- A single, horizon-stable tracking shot. Progress is integrated velocity:
-- a short ramp out of the doors, constant cruise and a soft handoff to play.
local Flight={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function ease(z)
	local t=math.clamp(z,0,1)
	return t*t*t*(10+t*(6*t-15))
end
local function ramp(t,width)
	if t>=width then return t-width*.5 end
	local a=t/width
	return width*a^3*(1-.5*a)
end
function Flight.progress(t)
	local inTime,outTime=.23,.25
	local initial=.18
	local distance=1-.5*(inTime*(1-initial)+outTime)
	return (initial*t+(1-initial)*ramp(t,inTime)-ramp(math.max(0,t-1+outTime),outTime))/distance
end
function Flight.height(C,u,landing)
	-- Single arc instead of bouncing over the first arch.
	return C.flightHeight(u,landing)+152*u*(1-u)^4
end

function Flight.camera(here,u,reduced)
	local profile=if reduced then 0 else .52*math.sin(pi*u)^2
	local reach=14.2
	-- Keep the lower edge of the lens above the horizon at altitude.
	local drop=3.05+2.12*ease((here.Y-4.2)/8.2)
	local eye=here+V(reach*math.sin(profile),-math.min(here.Y-.78,drop),reach*math.cos(profile))
	return eye,here,37
end

-- Time is measured from the doorway. Anticipation and recovery are timed
-- independently of distance, especially during the slow final approach.
local degrees=math.pi/180
local function sample(keys,seconds)
	if seconds<=keys[1][1] then return keys[1][2] end
	for i=2,#keys do
		local right=keys[i]
		if seconds>right[1] then continue end
		local left=keys[i-1]
		local duration=right[1]-left[1]
		local t=(seconds-left[1])/duration
		local before=keys[i-2]
		local after=keys[i+1]
		local incoming=if before then (right[2]-before[2])/(right[1]-before[1]) else Vector3.zero
		local outgoing=if after then (after[2]-left[2])/(after[1]-left[1]) else Vector3.zero
		return left[2]:Lerp(right[2],t*t*(3-2*t))
			+ duration*t*(1-t)*((1-t)*incoming-t*outgoing)
	end
	return keys[#keys][2]
end

-- Shoulder flexion, lateral lift, elbow bend. A failed grab for balance,
-- two opposing sweeps, a reach at the apex, then both arms brake the fall.
local leftArm={
	{-1.28,V(0,0,0)}, {-1.04,V(-28,22,19)}, {-.61,V(37,65,43)}, {-.21,V(12,107,18)},
	{.25,V(-26,83,12)}, {.68,V(43,38,65)}, {1.15,V(11,116,31)}, {1.59,V(-33,67,16)},
	{2.07,V(39,26,74)}, {2.52,V(55,70,36)}, {2.99,V(5,131,17)}, {3.46,V(-16,90,11)},
	{3.94,V(48,44,53)}, {4.42,V(13,113,25)}, {4.97,V(-29,63,12)}, {5.41,V(40,39,29)},
	{5.82,V(0,0,0)},
}
local rightArm={
	{-1.28,V(0,0,0)}, {-1.01,V(-17,35,11)}, {-.48,V(21,103,30)}, {-.03,V(42,47,54)},
	{.46,V(7,123,20)}, {.97,V(-31,75,13)}, {1.4,V(46,32,61)}, {1.88,V(5,108,30)},
	{2.37,V(-18,55,20)}, {2.83,V(55,24,55)}, {3.24,V(23,97,16)}, {3.74,V(-8,27,22)},
	{4.19,V(42,22,53)}, {4.65,V(8,103,16)}, {5.15,V(-8,72,10)}, {5.48,V(34,41,29)},
	{5.82,V(0,0,0)},
}
-- Hip flexion, knee bend, outward swing. Delay the kick behind each reach.
local leftLeg={
	{-1.28,V(78.5,0,0)}, {-.94,V(54,28,8)}, {-.45,V(-19,50,12)}, {.05,V(29,63,15)},
	{.52,V(62,70,9)}, {1.03,V(-24,27,14)}, {1.51,V(57,64,9)}, {1.98,V(-18,42,13)},
	{2.57,V(26,55,9)}, {2.99,V(67,83,16)}, {3.56,V(-26,38,11)}, {4.07,V(53,61,13)},
	{4.62,V(-15,23,8)}, {5.13,V(28,36,13)}, {5.55,V(6,10,6)}, {5.82,V(0,0,0)},
}
local rightLeg={
	{-1.28,V(78.5,0,0)}, {-1.04,V(75,22,4)}, {-.56,V(9,39,10)}, {-.1,V(-17,27,12)},
	{.34,V(-8,51,9)}, {.85,V(57,79,16)}, {1.37,V(-21,31,10)}, {1.88,V(49,62,16)},
	{2.38,V(8,19,12)}, {2.88,V(42,65,7)}, {3.41,V(70,80,11)}, {3.97,V(-24,46,13)},
	{4.49,V(38,42,9)}, {5.03,V(-13,27,12)}, {5.45,V(18,21,6)}, {5.82,V(0,0,0)},
}
-- Pitch, yaw, bank. The camera remains level while the torso turns.
local body={
	{0,V(math.deg(.12),0,0)}, {.63,V(24,-22,13)}, {1.34,V(5,-65,-10)},
	{2.16,V(-18,-104,6)}, {2.87,V(-4,-113,17)}, {3.54,V(-31,-98,-14)},
	{4.26,V(-15,-61,10)}, {5.02,V(14,-21,-8)}, {5.52,V(-6,-5,3)}, {5.82,V(0,0,0)},
}
local gaze={
	{-1.28,V(0,0,0)}, {-.83,V(-12,7,4)}, {-.29,V(14,-12,-7)}, {.45,V(7,-32,-4)},
	{1.41,V(-11,-21,9)}, {2.32,V(-6,11,-7)}, {3.02,V(-34,-12,3)},
	{3.68,V(-16,27,5)}, {4.45,V(-32,-8,-6)}, {5.25,V(-17,8,3)}, {5.82,V(0,0,0)},
}

-- Apply parent-space rotations to the local stunt double only.
function Flight.setJoint(joint,base,rotation)
	if joint.ClassName=="AnimationConstraint" then
		joint.Transform=base.Rotation:Inverse()*rotation*base.Rotation
	else
		joint.C0=F(base.Position)*rotation*base.Rotation
	end
end

function Flight.pose(joints,seconds,reduced)
	local strength=if reduced then .52 else 1
	local arms={sample(leftArm,seconds)*degrees,sample(rightArm,seconds)*degrees}
	local legs={sample(leftLeg,seconds)*degrees,sample(rightLeg,seconds)*degrees}
	local head=sample(gaze,seconds)*(degrees*strength)
	local hipScale=1-(1-strength)*ease((seconds+1.28)/.95)
	for joint,base in joints do
		local name=joint.Name
		local left=name:find("Left")
		local side=if left then -1 else 1
		local index=if left then 1 else 2
		local arm=arms[index]*strength
		local leg=legs[index]*hipScale
		local rotation
		if name:find("Shoulder") then
			rotation=R(0,0,side*arm.Y)*R(arm.X,0,0)
		elseif name:find("Elbow") then
			rotation=R(arm.Z,0,0)
		elseif name:find("Hip") then
			rotation=R(leg.X,0,side*leg.Z)
		elseif name:find("Knee") then
			rotation=R(-leg.Y,0,0)
		elseif name:find("Ankle") then
			rotation=R(.21*leg.Y-.14*leg.X*ease((seconds+1.28)/.65),0,0)
		elseif name=="Waist" then
			rotation=R(-.12*(legs[1].Y+legs[2].Y)*strength,.21*(arms[2].X-arms[1].X)*strength,-.38*head.Z)
		else
			rotation=R(head.X,head.Y,head.Z)
		end
		Flight.setJoint(joint,base,rotation)
	end
end

Flight.duration=5.82
function Flight.glide(time,reduced)
	local turn=sample(body,time*Flight.duration)*degrees
	if reduced then
		local start=.12*(1-ease(time/.22))
		turn=turn*.33+V(.67*start,0,0)
	end
	return R(0,turn.Y,0)*R(turn.X,0,turn.Z)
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
