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

-- Joint angles in the parent's space keep R6 and R15 shoulder axes consistent.
function Flight.pose(joints,spread,tuck,reach,phase,weight)
	local energy=weight or 1
	for motor,base in joints do
		local side=if motor.Name:find("Left") then -1 else 1
		local swing=energy*math.sin(phase+.86*side)*spread
		local bend=math.sin(phase*.57+side)*energy*spread
		local name=motor.Name
		local rotation
		if name:find("Hip") then
			rotation=R(1.37*tuck-.19*reach+side*.17*spread+.105*swing,0,.105*side*spread)
		elseif name:find("Shoulder") then
			rotation=R(.46*reach+.12*swing,side*.075*spread,side*(1.04*spread+.17*reach+.13*bend))
		elseif name:find("Knee") then
			rotation=R(-.46*math.min(tuck,spread)-.22*reach-.08*bend,0,0)
		elseif name:find("Ankle") then
			rotation=R(-.14*reach,0,0)
		elseif name:find("Elbow") then
			rotation=R(.35*reach+.32*spread+.13*swing,0,0)
		elseif name=="Waist" then
			rotation=R(.09*reach-.12*math.min(tuck,spread),.065*bend,0)
		else
			rotation=R(-.115*reach+.08*bend,.21*spread+.07*swing,-.054*bend)
		end
		motor.C0=F(base.Position)*rotation*base.Rotation
	end
end

-- The torso turns into a three-quarter profile, with the legs and arms
-- trailing at different rates. No somersaults or changes of camera roll.
function Flight.glide(u,reduced)
	local energy=if reduced then .28 else 1
	local profile=ease(u/.43)*(1-ease((u-.56)/.42))
	local spread=(.82+.18*ease(u/.26))*(1-ease((u-.68)/.31))
	local tuck=.24*(1-ease(u/.21))+.11*math.sin(pi*u)^2
	local reach=(.74-.4*ease(u/.42))*(1-ease((u-.74)/.25))
	local pitch=.12*(1-ease(u/.17))-.19*profile+.09*math.sin(pi*ease((u-.74)/.26))
	return R(0,-1.28*profile*energy,0)*R(pitch,0,-.115*profile*energy),spread,tuck,reach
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
		motor.C0=F(base.Position)*rotation*base.Rotation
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
