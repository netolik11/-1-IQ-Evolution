-- Server contract: Map.WorldShow = "name|startServerTime|duration|seed".
-- Only the server writes replicated state. The client does not ask for rewards.
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local names={"Apple Rain","Tesla Storm","Meteor Shower","Brain Invasion","Homework Disaster","School Bus","Gravity Failure","Lab Explosion"}
local colors={"E74739","6BE6FF","FFD464","FF91BE","FFF2CB","FFBD3B","97A5FF","50EAC9"}
local sounds={"land","electric","open","hatch","flick","start","lift","launch"}
local events={names=names}
function events.decode(value)
	if type(value)~="string" then return end
	local name,start,length,seed=value:match("^([^|]+)|([%d.]+)|([%d.]+)|(%d+)$")
	local i=table.find(names,name)
	start,length,seed=tonumber(start),tonumber(length),tonumber(seed)
	if i and start and length and seed and length>=1 and length<=180 and seed<1e9 then return i,start,length,seed end
end
function events.bind(map,U,A,campus)
	local token,model,items,heard
	local function clear()
		if model then model:Destroy() end
		model,items,heard=nil,nil,nil
	end
	local function create(i,seed)
		local rng=Random.new(seed)
		model=A.model(workspace,names[i])
		items={}
		local function add(m,n,pos,size,color,mat,shape)
			local p=A.part(m,n,size,F(pos),color,mat,false,shape)
			p.CastShadow=false
			return p
		end
		for j=1,({19,6,12,7,16,1,9,14})[i] do
			local m=A.model(model,"Prop")
			local center=V(rng:NextNumber(-40,40),0,rng:NextNumber(-28,29))
			local color=colors[i]
			if i==6 then
				m:Destroy()
				m=A.copy("Coach")
				m.Parent=model
				for _,p in m:GetChildren() do
					if p:IsA("BasePart") then p.CanQuery,p.CanCollide,p.CanTouch=false,false,false end
				end
			elseif i==1 then
				add(m,"Apple",V(),V(1.2,1.13,1.21),color,nil,Enum.PartType.Ball)
				add(m,"Leaf",V(.2,.6,0),V(.62,.23,.26),"68C04A")
			elseif i==2 then
				for k=1,4 do
					local bolt=add(m,"Arc",V(if k%2==0 then .6 else -.6,k*2.6,0),V(.22,3.12,.26),color,Enum.Material.Neon)
					bolt.CFrame*=R(0,0,if k%2==0 then -.48 else .48)
				end
			elseif i==3 then
				add(m,"Core",V(),V(1,1,1),color,Enum.Material.Neon)
				add(m,"Tail",V(0,2.8,0),V(.24,5,.31),"FFF1D4",Enum.Material.Neon)
			elseif i==4 then
				for k=-1,1 do add(m,"Lobe",V(.6*k,if k==0 then .3 else 0,0),V(.92,1.45,1.35),color,nil,Enum.PartType.Ball) end
				for s=-1,1,2 do add(m,"Eye",V(s*.41,.08,-.69),V(.19,.34,.08),"212844") end
			elseif i==5 then
				add(m,"Page",V(),V(1.74,.06,2.17),color)
				for k=-1,1 do add(m,"Mark",V(0,.06,k*.42),V(1.26,.04,.11),"48679A") end
			elseif i==7 then A.book(m,F(),color)
			else
				add(m,"Vapour",V(),V(2.43,2.39,2.31),colors[j%8+1],nil,Enum.PartType.Ball).Transparency=.37
			end
			local alpha={}
			for _,p in m:GetChildren() do if p:IsA("BasePart") then alpha[p]=p.Transparency end end
			table.insert(items,{m,center,rng:NextNumber(),alpha})
		end
	end
	local rs=game:GetService("RunService")
	local hasRS,rsStep=pcall(function() return rs.RenderStepped end)
	task.spawn(function()
		while map.Parent do
			if hasRS and rsStep and model then rsStep:Wait() else task.wait(if model then .04 else .18) end
			local nextToken=map:GetAttribute("WorldShow")
			if nextToken~=token then clear() token=nextToken end
			local i,start,duration,seed=events.decode(token)
			if not i then continue end
			local age=workspace:GetServerTimeNow()-start
			local cam=workspace.CurrentCamera
			if not cam or age<0 or age>=duration or U.inCinema or campus.reduced() or cam.CFrame.X>1900 or cam.CFrame.Z< -88 then
				if model then clear() end
				continue
			end
			if not model then create(i,seed) end
			if not heard then U.cue(sounds[i]) heard=true end
			local fade=math.clamp(math.min(age,duration-age)*1.82,0,1)
			for j,row in items do
				local m,c,b=row[1],row[2],row[3]
				local u=(age*.28+b)%1
				local cf
				if i==1 then cf=F(c+V(0,24-23*u*u,0))*R(0,age,b)
				elseif i==2 then cf=F(c+V(0,21+3*math.sin(j+age),0))*R(0,j,.4*math.sin(age+j))
				elseif i==3 then cf=F(c+V(24-55*u,46-29*u,-16))*R(0,0,-1.09)
				elseif i==4 then cf=F(c+V(6*math.sin(age+b),2.5+math.abs(math.sin(age*3+j)),0))*R(0,age*.72,0)
				elseif i==5 then cf=F(19*math.cos(age+j),3+u*14,16*math.sin(age+j))*R(age,j,age*.68)
				elseif i==6 then cf=F(-63+126*age/duration,2.1,-37)*R(0,math.pi/2,0)
				elseif i==7 then cf=F(c+V(0,1+fade*(6+math.sin(age+j)*2),0))*R(.2,age+j,.32)
				else cf=F(-32+c.X*.35,3+u*14,-21+c.Z*.31)*R(age,0,j) end
				m:PivotTo(cf)
				for p,a in row[4] do p.Transparency=1-(1-a)*fade*math.min(1,if i==6 then 1 else 12*math.min(u,1-u)) end
			end
		end
		clear()
	end)
end
return events
