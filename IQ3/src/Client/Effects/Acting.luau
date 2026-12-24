-- Mouth opening sampled from the classroom recordings at 20 Hz.
local envelopes={
	four={4,3,1,14,29,31,100,100,98,98,37,3,15,36,82,81,45,25,24,13,8,26,75,77,63,59,52,51,53,42,25,19,6,4,9,85,100,100,100,100,100,100,100,67,32,45,65,57,37,17,22,21,15,17,26,34,41,43,41,36,41,47,50,53,50,23,22,41,30,6,2,4,2},
	bonusLine={1,2,4,48,65,63,74,50,46,84,100,67,18,23,20,49,83,88,79,40,19,24,7,28,79,55,46,27,100,100,100,32,20,29,15,13,41,62,37,15,23,51,100,100,100,95,66,64,78,79,84,100,69,11,2,4,2,2,2,1,1},
	theirIQ={0,0,0,0,8,32,81,97,100,58,8,11,9,20,89,100,100,100,88,97,100,100,86,57,13,7,10,20,55,62,73,75,71,63,49,16,1,2,1,1,1,1},
	promise={3,4,4,20,70,100,100,85,58,61,15,37,28,24,3,4,3,4,5,3,2,3,2,1,2,4,3,3,2,5,5,4,4,5,3,2,11,34,69,100,78,75,35,11,4,25,19,9,4,1,2,2,2,2,1,2,12,100,100,100,16,39,59,100,100,66,77,100,79,68,50,29,37,57,100,100,96,48,34,35,9,43,64,56,43,23,32,45,40,33,15,6,4,3,2,1,0,0,0,0,0},
	awake={0,0,0,0,0,1,5,7,100,100,20,16,78,92,91,79,34,95,100,91,58,13,17,37,31,14,4,2,2,3,2,1,1,2,3,3,4,100,100,14,35,23,100,83,76,20,8,2,1,0,0,0},
	amazed={4,3,4,6,100,100,100,65,20,10,6,4,5,7,3,3,3,3,3,2,2,2,3,14,74,100,84,100,40,47,73,81,26,27,79,100,90,33,90,82,84,55,39,4,7,4,2,4,5,3,2,1},
	admit={3,3,5,3,46,89,100,100,100,100,73,59,100,100,39,66,86,58,6,30,53,83,93,70,28,28,20,12,7,2,2,3,3,3,2,3,3,2,2,2,2,2,2,3,2,31,100,100,37,16,59,53,25,25,45,49,58,40,41,33,56,43,21,26,29,39,38,26,13,3,2,2,2,2,0},
	quantum={3,3,3,3,2,3,13,62,93,24,100,25,56,49,32,100,90,31,85,100,96,100,100,100,76,27,67,18,37,79,79,43,40,41,39,32,10,4,4,2,3,3,2},
	bus={1,1,1,4,62,99,100,89,66,66,51,100,100,89,72,90,86,81,86,43,18,93,100,100,69,30,29,19,7,2,2,1,2,1,1,2,2,19,100,80,91,76,49,30,10,3,3,3,2,2,1,1,1,2,1},
	proof={0,0,0,2,25,41,77,64,35,26,17,14,9,8,44,82,36,9,6,48,41,86,100,100,100,27,20,40,26,32,45,42,14,6,40,43,40,27,12,10,7,4,2,1,1,1,1,1,1,1,1,1,1,1,1,1,40,60,66,100,100,100,100,100,60,91,38,54,100,81,76,74,55,38,30,26,23,12,6,3,1,0},
	sum={1,40,99,100,50,14,100,91,39,25,38,78,67,74,76,46,22,2,32,8},
	credit={50,100,45,41,24,75,24,26,96,100,64,67,11,18,3,1,0,0,0},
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
