-- Mouth opening sampled from the classroom recordings at 20 Hz.
local envelopes={
	what={0,46,95,67,0,0,0,0,0,0,85,61,39,37,94,100,88,53,40,39,28,0,0,0,0,0},
	wrong={6,52,100,88,76,57,42,75,36,85,95,69,100,45,60,79,75,78,81,76,34,49,68,54,46,92,94,84,86,87,76,56,25,0,0,0,0,0,0},
	crash={10,37,89,100,100,80,5,74,91,28,17,79,87,68,50,5,50,70,54,33,31,36,41,16,0,0,0,0},
	gates={0,31,83,95,55,35,88,100,96,18,38,94,17,6,43,74,78,81,35,87,71,44,7,36,26,25,55,83,78,62,79,63,44,17,0,4,0,0,0,0},
	mock={0,0,0,0,0,0,0,0,0,98,100,100,11,3,2,0,90,100,64,4,0,0,0,0,0,0,1,8,10,17,49,59,18,48,38,24,29,19,1,5,12,9,9,2,0,2,0,0,0,0,0,0,0,0,0,0,0,0,0},
	math={33,94,95,50,9,0,0,32,94,91,21,8,100,72,27,12,30,71,52,64,63,30,12,17,16,49,99,68,71,50,26,16,82,58,31,22,65,76,61,18,0,0,0,0,0},
	pencil={13,51,94,100,100,61,55,44,1,57,20,23,87,55,36,26,58,40,7,70,26,90,59,24,18,54,26,15,55,95,50,57,25,9,0,0,0,0,0,0},
	launchCry={0,3,67,100,99,50,11,0,0,0,0,0,13,19,43,92,86,76,67,4,6,23,95,76,72,88,66,75,83,74,59,31,4,0,0,0,0,0,0},
}

local Acting={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local function smooth(x)
	local t=math.clamp(x,0,1)
	return t*t*(3-2*t)
end

function Acting.mouth(key,time)
	local row=envelopes[key]
	if not row or time<0 then return 0 end
	local frame=time*20
	local i=math.floor(frame)
	local function sample(n)
		return ((row[n-1] or 0)+2*(row[n] or 0)+(row[n+1] or 0))*.0025
	end
	return sample(i)+(sample(i+1)-sample(i))*smooth(frame-i)
end

-- Six alternating steps with a stationary supporting shoe. Shorten the first
-- and last steps so both feet can start and finish at rest.
function Acting.foot(u,side)
	if u>=1 then return 4.24,0,0 end
	local phase=u*6
	local first=if side==1 then 0 else 1
	local interval=math.floor((phase-first)/2)
	if interval<0 then return 0,0,0 end
	local step=first+2*interval
	local a=if interval==0 then 0 else math.min(1,(step-.5)/6)
	local b=if step>=4 then 1 else (step+1.5)/6
	local t=math.clamp(phase-step,0,1)
	local swing=math.sin(math.pi*t)^2
	return 4.24*(a+(b-a)*smooth(t)),.155*swing,.14*swing*math.cos(math.pi*t)
end

function Acting.walk(teacher,feet,origin,u)
	-- The rig pivots at the jacket, 3.22 studs above the sole.
	local floor=origin*F(0,-3.22,0)
	local progress=u-.65*math.sin(2*math.pi*u)/(2*math.pi)
	local sway=math.sin(6*math.pi*u)
	local step=sway*math.sin(math.pi*u)
	local cf=origin*F(-.061*step,.039*sway*sway,4.24*progress)*R(0,.054*step,.021*step)
	teacher:PivotTo(cf)
	for p,delta in feet do
		local side=if delta.X>0 then 1 else -1
		local z,y,tilt=Acting.foot(u,side)
		if p.Name=="Leg" then
			local ankle=floor*V(delta.X,.33+y,z)
			local hip=cf*V(delta.X,1.74-3.22,0)
			local up=(hip-ankle).Unit
			local right=up:Cross(V(0,0,1)).Unit
			p.CFrame=CFrame.fromMatrix((ankle+hip)/2,right,up,right:Cross(up))
			p.Size=V(p.Size.X,(hip-ankle).Magnitude,p.Size.Z)
		else
			p.CFrame=floor*F(delta.X,.21+y,.08+z)*R(tilt,0,0)*F(-delta.X,3.22-.21,-.08)*delta
		end
	end
	return progress,step
end

-- A separate cadence and line break for each desk.
function Acting.pen(time,id)
	local elapsed=time*(.74+.057*id)+.34*id
	local t=elapsed%2.1
	local active=smooth(t/.22)*smooth((1.67-t)/.19)
	local x=.24*(smooth(t/1.55)-smooth((t-1.64)/.42))
	return V(x+.023*active*math.sin(25*t),.048*(1-active),.047*active*math.sin(19*t)+.042*math.sin(2.4*elapsed))
end

return Acting
