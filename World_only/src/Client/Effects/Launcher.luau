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

-- The lens travels ahead of the student through the open double doors.
-- The last camera offset and body pose match the first outdoor frame.
function Launcher.path(u,reduced)
	local arc=math.sin(math.pi*u)
	local travel=u*u*(1.34-.34*u)
	local here=V(0,3.08+1.12*smooth(u)+1.54*arc*(1-u),13.55*travel)
	local t=smooth(u)
	local eye=here+V(3.28*(1-t),1.15-4.2*t,7.65+6.55*t)
	local pitch=.13-.01*t+(if reduced then .065 else .2)*arc^2
	local roll=if reduced then 0 else -.06*arc^2
	return here,eye,R(pitch,0,roll),56-19*t
end

function Launcher.burst(room,A,pos,reduced)
	local origin=pos(0,1.56,0)
	local pieces={}
	local count=if reduced then 0 else 9
	for i=1,count do
		local p=A.part(room,"Jet",V(.086,.086,.5),F(origin),"FFD780",Enum.Material.Neon)
		p.CastShadow=false
		local angle=i*math.pi*2/count
		local dir=V(1.45*math.cos(angle),.26+.7*(i%3),.78*math.sin(angle)).Unit
		pieces[i]={p,dir}
	end
	return function(t)
		for i,pair in pieces do
			local p,dir=pair[1],pair[2]
			local u=math.min(1,t/(.31+.038*(i%5)))
			local point=origin+dir*(1.2+(3+i%3)*u)-V(0,1.1*u*u,0)
			p.CFrame=CFrame.lookAt(point,point+dir)
			p.Size=V(.085,.085,.18+1.06*math.sin(u*math.pi))
			p.Transparency=u*u
			if u>=1 then p:Destroy() pieces[i]=nil end
		end
	end
end
return Launcher
