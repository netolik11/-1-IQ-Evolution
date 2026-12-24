-- Local actors for the school steps. Reuse the classroom faces and uniforms.
local A=require(game.ReplicatedStorage.Shared.Assets.Art)
local Cast={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local function around(p,r)
	return F(p)*r*F(-p)
end
local function smooth(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end
local function pupil(parent,id,origin,yaw,color,college)
	local model=game.ReplicatedStorage.Library.Classroom["Faculty"..id]:Clone()
	local center=model.Blazer.CFrame.Position
	local base=V(center.X,0,center.Z)
	local body,head,left,right,legs={},{},{},{},{}
	local groups={body,head,left,right,legs}
	local remove={Knee=true,Shin=true,Arm=true,Sleeve=true,Elbow=true,Hand=true,Writing=true,
		Pencil=true,Eraser=true,Studio_Stripe=true,Class_ArmStripe=true}
	local function piece(group,name,size,at,tint)
		local p=A.part(model,name,size,at,tint)
		group[p]=at
		return p
	end
	local cloth=model.Blazer.Color:ToHex()
	local skin=model.Skin.Color:ToHex()
	for _,p in model:GetChildren() do
		if not p:IsA("BasePart") then continue end
		local n=p.Name
		local cf=p.CFrame-base
		if remove[n] then
			p:Destroy()
		elseif cf.Y<1 then
			legs[p]=cf+V(0,0,1.36)
		elseif cf.Y>3.78 or n=="Class_Plait" or n=="Class_Ribbon" or n=="Studio_Braid" then
			head[p]=cf
		else
			body[p]=cf
		end
	end
	for _,side in {-1,1} do
		local arm=if side<0 then left else right
		piece(legs,"Trousers",V(.83,1.88,.86),F(side*.48,1.22,0),"24314C")
		piece(arm,"Blazer",V(.62,1.46,.81),F(side*1.22,2.88,0),cloth)
		piece(arm,"Stripe",V(.65,.11,.84),F(side*1.22,2.36,0),color)
		piece(arm,"Cuff",V(.61,.2,.74),F(side*1.22,2.1,0),"F6F1DB")
		piece(arm,"Palm",V(.55,.52,.63),F(side*1.22,1.78,0),skin)
		piece(body,"Strap",V(.14,1.42,.12),F(side*.7,2.97,-.54),color)
	end
	piece(body,"Satchel",V(1.78,1.65,.52),F(0,2.82,.71),color)
	piece(body,"Flap",V(1.66,.59,.08),F(0,3.24,1),"24314C")
	piece(body,"Clasp",V(.24,.24,.08),F(0,2.96,1.08),"FFC957")
	local mouth=piece(head,"Laugh",V(.46,.18,.045),F(0,4.21,-.85),"41172A")
	local teeth=piece(head,"Teeth",V(.36,.067,.024),F(0,4.29,-.879),"FFF4D9")
	if college then
		-- Graduate stole, enamel pin and a transcript tucked under one arm.
		for _,s in {-1,1} do
			piece(body,"Stole",V(.3,1.7,.12),F(.51*s,2.91,-.64)*R(0,0,-s*.09),color)
		end
		piece(body,"Pin",V(.22,.22,.08),F(.55,3.18,-.74)*R(0,0,.785), "FADB82")
		piece(left,"Transcript",V(.28,1.37,.91),F(-1.51,2.02,-.42),"FCEDCC")
		piece(left,"Binding",V(.32,1.4,.13),F(-1.51,2.02,-.84),color)
		model.Parent=parent
		return function(base,step,walk,jaw,turn,over)
			local swing=math.sin(step)*walk
			local root=base*F(0,.105*math.abs(swing),0)
			local torso=root*around(V(0,2,0),R(-.07*walk,.093*swing,.04*swing))
			local neck=torso*around(V(0,3.8,0),R(.055*jaw,turn,.045*turn))
			local frames={torso,neck}
			for k,s in {-1,1} do
				frames[k+2]=torso*around(V(s*1.22,3.48,0),R(-.41*s*swing+.36*jaw,0,s*(.09+.17*jaw)))
			end
			for k=1,4 do
				for p,cf in groups[k] do p.CFrame=frames[k]*cf end
			end
			for p,cf in legs do
				local s=if cf.X<0 then -1 else 1
				local lift=math.max(0,s*math.cos(step))*walk
				p.CFrame=root*F(0,lift*(.2+over*1.27),0)*around(V(s*.48,2.1,0),R(.47*s*swing,0,0))*cf
			end
			mouth.Size=V(.4,.075+jaw*.24,.045)
			mouth.Transparency=if jaw>.08 then 0 else 1
			teeth.Transparency=if jaw>.4 then 0 else 1
		end,model.Head
	end
	local function pose(time,laugh,flight,reduced)
		local side=math.sign(origin.X)
		local t=math.clamp(flight,0,1)
		local arc=4*t*(1-t)
		local stunned=smooth(flight*4)*(1-smooth((flight-2.1)/.65))
		local wave=math.sin(time*16+id)*laugh
		local beat=if reduced then .34 else 1
		local recoil=smooth(t*4)*(1-smooth((t-.62)/.38))
		local shift=1-(1-t)^2
		local height=arc*(if reduced then 2.8 else 5.4+.45*(id%3)) + (.16-origin.Y)*shift
		local landing=math.sin(math.pi*math.clamp((flight-1)*4,0,1))
		height-=.08*landing
		local offset=V(side*(if id==3 then 6.1 else 3.6+.44*id)*shift,height,(if id==3 then 7.7 else 6.3)*shift)
		local root=F(origin+offset)*R(0,math.pi+yaw+side*.55*recoil,0)
			*around(V(0,2.4,0),R(.86*recoil*beat,0,side*.59*arc*beat))
		local torso=root*around(V(0,2.12,0),R(-(.21*laugh+.09*wave+.48*landing+.12*stunned)*beat,0,.075*wave*beat))
		local neck=torso*around(V(0,3.77,0),R((.36*laugh+.13*wave+.17*stunned)*beat,0,-.13*wave*beat))
		local frames={torso,neck,root,root,root}
		for index,sign in {-1,1} do
			local lift=(if sign*side>0 then 1.27 else .64)*laugh+.1*wave
			frames[index+2]=torso*around(V(1.22*sign,3.49,0),
				R(lift+.4*arc,0,sign*(.09+.2*laugh+1.91*arc*beat)))
		end
		for index,group in groups do
			for part,cf in group do part.CFrame=frames[index]*cf end
		end
		mouth.Size=V(.46,.11+.19*laugh+.07*wave+.12*stunned,.045)
		mouth.Transparency=if laugh>.1 or stunned>.1 then 0 else 1
		teeth.Transparency=if laugh>.25 then 0 else 1
	end
	pose(0,0,0,false)
	model.Parent=parent
	return pose
end

function Cast.undergrad(parent,id,color)
	return pupil(parent,id,nil,nil,color,true)
end

function Cast.students(parent,origin)
	local rows={
		pupil(parent,1,origin+V(4,.46,-2.7),-.55,"E85648"),
		pupil(parent,3,origin+V(7.6,.23,-1.9),-.83,"26ADB2"),
		pupil(parent,4,origin+V(13.4,.15,1.55),-1.07,"E29A39"),
		pupil(parent,5,origin+V(-13.45,.46,-.6),1.13,"9376DF"),
	}
	-- The original pupils face -Z. Turn them toward the approaching player.
	return function(time,reduced)
		for i,pose in rows do
			local laugh=smooth((time-.17*i)/.43)*(1-smooth((time-3.05)/.98))
			pose(time,laugh,(time-18.9-.105*i)/1.64,reduced)
		end
	end
end

function Cast.teacher(room,at)
	local teacher=A.teacher(room,F(at))
	local parts={}
	for _,p in teacher:GetChildren() do
		if p:IsA("BasePart") then parts[p]=p.CFrame-at end
	end
	return function(t,jaw)
		local ask=smooth((t-4.4)/.78)*(1-smooth((t-7.65)/.92))
		local shock=smooth((t-19)/.48)*(1-smooth((t-25.5)/1.52))
		local nod=math.sin((t-26)*4)*smooth(t-26)*(1-smooth(t-28))
		local frame=F(at+V(0,0,-.63*shock))*R(0,.77-.34*shock,0)
		local torso=frame*around(V(0,2,0),R(-.14*shock+.032*ask,0,0))
		local head=torso*around(V(0,4.21,0),R(.1*ask-.12*shock+.095*nod+.019*math.sin(3*t),.06*math.sin(t*2),.08*shock))
		local arms={}
		for _,s in {-1,1} do
			local point=if s==1 then ask else 0
			arms[s]=torso*around(V(s*1.26,4.02,0),R(-1.28*point-1.36*shock,0,s*(.23*point+.38*shock)))
		end
		for p,cf in parts do
			local framePart=if cf.Y>4.32 or p.Name=="Skin" then head elseif cf.Y<1.65 then frame else torso
			if p.Name:match("^[LR]Sleeve") or p.Name:match("^[LR]Forearm") or p.Name:match("^[LR]Palm") or p.Name:match("^[LR]Cuff") then
				framePart=arms[math.sign(cf.X)]
			end
			p.CFrame=framePart*cf
			if p.Name=="Brow" then p.CFrame+=V(0,.11*shock,0) end
		end
		teacher.Mouth.Size=V(.34-.084*shock,.074+.19*jaw+.15*shock,.054)
	end
end
return Cast
