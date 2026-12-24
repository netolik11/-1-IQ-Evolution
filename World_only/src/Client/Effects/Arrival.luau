-- Local admission sequence. The live avatar and the server's IQ remain untouched.
local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Shared.Config)
local A=require(RS.Shared.Assets.Art)
local U=require(script.Parent.Parent.UI.UI)
local Acting=require(script.Parent.Acting)
local Cast=require(script.Parent.GraduationCast)
local Flight=require(script.Parent.Flight)
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local origin=V(C.universityX,.225,-14)
local function ease(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end
local function window(t,a,b,c,d)
	return ease((t-a)/(b-a))*(1-ease((t-c)/(d-c)))
end

local function protagonist(actor,joints,height,t,flinch)
	local enter=math.clamp(t/3.9,0,1)
	local progress=enter-.72*math.sin(2*pi*enter)/(2*pi)
	local step=progress*6*pi
	local walk=window(t,0,.5,3.25,3.9)
	local stride=walk*math.sin(step)
	local turn=window(t,3.76,5.16,10.68,12.17)
	local brace=window(t,10.32,11.3,11.74,12.38)
	local drop=ease((t-11.39)/.84)
	local bounce=window(t,12.23,12.36,12.36,12.62)
	local down=drop*(1-ease((t-28.08)/1.92))
	local tired=window(t,22.9,25.2,27.7,28.4)
	local prop=window(t,27.54,28.98,29.12,30.18)
	local kneel=window(t,28.62,29.95,30.08,31.06)
	local vow=window(t,20.1,21.04,23.85,24.73)
	local dust=window(t,30.63,30.92,31.29,31.62)
	local y=height+walk*.11*math.sin(step)^2+.025*math.sin(t*3.8)
	y+=(.65-y)*down+.12*bounce+.09*flinch-.52*brace-.99*kneel
	local yaw=2.55*turn+(1-turn)*down*pi*.5
	local pitch=down*(pi*.5-.11*bounce-.095*flinch)-.31*kneel-.11*walk
	local root=F(origin+V(0,y,8*(1-progress)))*R(0,yaw,0)*R(pitch,0,.04*stride+.12*brace-.07*flinch)
	actor:PivotTo(root)
	for motor,rest in joints do
		local n=motor.Name
		local s=if n:find("Left") then -1 else 1
		local arm=if s>0 then 1 else 0
		local rot=CFrame.identity
		if n:find("Hip") then
			rot=R(.48*s*stride+.49*brace+.22*flinch+(if s<0 then 1.22 else .14)*kneel+.47*prop,0,s*.17*down)
		elseif n:find("Knee") then
			rot=R(-.43*walk*math.max(0,-s*math.cos(step))-.88*brace-1.23*kneel-.48*prop,0,0)
		elseif n:find("Shoulder") then
			rot=R(-.39*s*stride+1.04*brace+.39*flinch+.96*arm*vow-.31*prop+dust*arm,
				-.88*dust*arm,s*(.084+.46*down+.81*brace+.19*flinch+.36*kneel))
		elseif n:find("Elbow") then
			rot=R(.31*walk+.92*brace+.96*arm*vow+.76*prop+.65*dust,0,0)
		elseif n=="Waist" then
			rot=R(-.1*walk-.49*prop-.14*vow-.12*flinch,.12*stride+.13*turn,0)
		elseif n=="Neck" then
			rot=R(.29*turn-.24*brace-.24*vow-.39*prop-.12*flinch+.16*ease((t-31)/1.9),
				.39*turn-.28*down-.48*tired+.16*math.sin(t*3)*vow,.17*tired)
		end
		Flight.setJoint(motor,rest,rot)
	end
	return root,step
end

local function ranking(room,n,color,hero)
	local anchor=A.part(room,"Rank",V(.1,.1,.1),F(origin),color)
	anchor.Transparency=1
	local label=A.text(anchor,C.f(n).." IQ",120,29,0)
	label.TextColor3=Color3.fromHex(color)
	label.Parent.AlwaysOnTop=true
	return function(at,t)
		local k=ease(t/.42)
		anchor.CFrame=F(at+V(0,(if hero then 2.41 else 1.14)+.58*k,0))
		label.Parent.Enabled=k>0
		local viewport=workspace.CurrentCamera.ViewportSize
		local width=math.clamp(math.min(viewport.Y*.17,viewport.X*.2),49,124)
		label.Parent.Size=UDim2.fromOffset(width*k,width*.255*k)
	end
end

local function cohort(room,id,x,cross,color,n)
	local pose,head=Cast.undergrad(room,id,color)
	local badge=ranking(room,n,color)
	local sparks={}
	for j=1,10 do
		local p=A.part(room,"Prism",V(.12,.57,.12),F(origin),color,Enum.Material.Neon)
		p.CastShadow=false
		sparks[j]=p
	end
	local rim=Instance.new("PointLight")
	rim.Range=8
	rim.Color=Color3.fromHex(color)
	rim.Parent=head
	return function(t,jaw,showRank,reduced)
		local resume=cross-1.9
		local approach=math.max(0,6.65-t)
		local travel=math.max(0,t-resume)
		local z=6.65+2.6*approach-3.5*travel
		local walk=1-ease((t-6.06)/.59)+ease((t-resume+.2)/.36)
		local passing=window(t,cross-.86,cross-.3,cross+.31,cross+.84)
		local lane=x*(1-(if x<0 then .48 else .17)*passing)
		local step=(travel-1.9)*pi*2.5-approach*6
		local pos=origin+V(lane,.034*math.sin(3*t+id),z)
		local turn=(window(t,6.2,7.7,11.7,12.8)*.37+window(t,13.42,14.01,18.54,19.35)*.53)*(if id==1 then -1 else 1)
		pose(F(pos),step,walk,jaw,turn,passing)
		badge(head.CFrame.Position,if showRank then t-4.37-.34*id else 0)
		local strength=window(t,5.14,6.78,11.48,13.45)
		rim.Brightness=1.36*strength
		for j,p in sparks do
			local u=(j*.37+t*(if reduced then .32 else .86))%1
			local orbit=j*2.4+.4*t
			p.CFrame=F(pos+V(1.88*math.cos(orbit),.23+u*6,1.45*math.sin(orbit)))*R(0,orbit,.12)
			p.Transparency=1-.83*strength*math.sin(pi*u)
		end
	end
end

return function(iq,university)
	return function(room,actor,joints,cinema,caption,animate,carry,reduced,_,disabled)
		local cam=workspace.CurrentCamera
		local height=actor.Humanoid.HipHeight+actor.HumanoidRootPart.Size.Y*.5
		if actor.Humanoid.RigType==Enum.HumanoidRigType.R6 then height+=actor["Left Leg"].Size.Y end
		for _,obj in university:GetDescendants() do
			if obj:IsA("BillboardGui") or obj:IsA("ProximityPrompt") then
				disabled[obj]=obj.Enabled
				obj.Enabled=false
			end
		end
		local group=A.model(room,"Upperclassmen")
		local own=ranking(room,iq,"FFC56E",true)
		local scale=math.max(iq,25000)
		local crossings={14.35,15.75,17.15}
		local students={
			cohort(group,1,-3.7,crossings[1],"88FFDB",scale*4),
			cohort(group,3,0,crossings[2],"AFBCFF",scale*13),
			cohort(group,4,3.7,crossings[3],"FFACDB",scale*8),
		}
		local rings={}
		for i=1,28 do
			local piece=A.part(room,"Pressure",V(1,.095,.18),F(origin),"A6EDFF",Enum.Material.Neon)
			piece.CastShadow=false
			rings[i]=piece
		end
		-- A fifteen-mark path lights from the player's shoes to the arch.
		local path={}
		for i=1,#C.boards do
			local hue=({"FFCD79","73E7CF","ACBFFF"})[math.ceil(i/5)]
			local tile=A.part(room,"Milestone",V(1.54,.033,.65),F(origin+V(0,.108,-1.96*i)),hue,Enum.Material.Neon)
			tile.CastShadow=false
			tile.Transparency=1
			path[i]=tile
		end
		local mask=U.frame(cinema,0,0,0,0,"050B1C",0)
		mask.Size=UDim2.fromScale(1,1)
		mask.ZIndex=20
		local function play(key,fallback)
			local result=U.schoolAudio(key,cinema)
			if not result and fallback then U.cue(fallback,cinema) end
			return result
		end
		local bed=play("hall")
		local function ambient(level)
			if typeof(bed)=="Instance" then
				bed.Volume=U.settings.Sound*.021*level
				carry[bed]=true
			end
		end
		ambient(1)
		local elapsed,shot,lastStep=0,0,0
		local hits={}
		local function cue(t,at,key,fallback)
			if t>=at and not hits[at] then
				hits[at]=true
				play(key,fallback)
			end
		end
		local function beat(duration,text,key,fallback)
			shot+=1
			caption.Text=text
			local line=if key then play(key,fallback) else nil
			local ok=animate(duration,function(u)
				local t=elapsed+u*duration
				local aspect=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
				local jaw=Acting.mouth(key,if typeof(line)=="Instance" then line.TimePosition else u*duration)
				U.cinemaMouth=if key=="promise" or key=="awake" or key=="theirIQ" then jaw else 0
				local flinch=0
				if shot>=7 and group.Parent then group:Destroy() end
				for i,cross in crossings do
					if shot>=7 then break end
					local delta=t-cross
					flinch+=window(delta,-.08,.1,.1,.54)
					cue(t,cross,"scuff","flick")
					students[i](t,if i==1 and key=="quantum" or i==2 and key=="bus" then jaw else 0,shot==2,reduced)
				end
				local root,step=protagonist(actor,joints,height,t,flinch)
				local foot=math.floor(step/pi+.12)
				if foot>lastStep then play("floorStep") lastStep=foot end
				own(root.Position+V(0,1.5,0),if shot==2 then t-4.26 else 0)
				cue(t,4.41,"tick")
				cue(t,5.41,"tick")
				cue(t,5.75,"tick")
				cue(t,9.29,"pulse")
				cue(t,13.81,"floorStep")
				cue(t,15.12,"floorStep")
				cue(t,16.59,"floorStep")
				cue(t,18.12,"floorStep")
				cue(t,23.78,"pulse")
				cue(t,26.27,"pulse")
				cue(t,28.53,"scuff")
				cue(t,29.91,"floorStep")
				cue(t,30.95,"scuff")
				cue(t,32.16,"honor","open")
				local shock=math.clamp((t-10.46)/1.47,0,1)
				if t<12.1 then
					for i,p in rings do
						local a=i*2*pi/#rings
						local radius=1+shock*11
						p.Size=V(radius*.23,.1,.19)
						p.CFrame=F(origin+V(0,.12,6.65))*R(0,a,0)*F(0,0,radius)
						p.Transparency=1-(if reduced then .3 else .77)*math.sin(pi*shock)
					end
				else
					for _,p in rings do p:Destroy() end
					table.clear(rings)
				end
				local blackout=window(t,24.31,25.1,27.67,28.91)
				ambient((1-blackout)*(if shot==7 then .42 else 1))
				mask.BackgroundTransparency=ease(t/.49)*(1-blackout)*(1-.65*window(t,28.97,29.09,29.09,29.31))
				local move=if reduced then .5 else ease(u)
				local function lens(eye,focus,angle)
					local retreat=math.clamp(1/aspect,1,1.68)
					local at=origin+focus
					cam.CFrame=CFrame.lookAt(at+(eye-focus)*retreat,at)
					cam.FieldOfView=math.min(105,math.deg(2*math.atan(math.tan(math.rad(angle*.5))/math.min(1,aspect*retreat))))
				end
				local face=root*V(0,1.45,0)-origin
				if shot==1 then
					lens(V(-6+9*move,9-3*move,20-10*move),V(0,11-5*move,-14),65)
				elseif shot==2 then
					lens(V(-2.65+.52*move,6.31,-9),V(0,3.8,4),52)
				elseif shot==3 then
					lens(face+V(-3.25+.55*move,.13,3.9),face,43)
				elseif shot==4 then
					local crash=if reduced then 0 else window(t,12.19,12.24,12.24,12.58)
					lens(V(6.31,4.2-2.8*move+.18*crash,-7),V(0,3.5-1.98*move,1),56)
				elseif shot==5 then
					lens(V(-5.1+move,2.3,-10-3.2*move),V(-1,2.65,1.2-3.3*move),52)
				elseif shot==6 then
					lens(V(5.87,1.75+.64*move,-8.6),V(.45,2.54,-1.16),56)
				elseif shot==7 or shot==8 then
					local drift=if shot==7 then move else 1
					lens(face+V(1.02,5.6-1.61*drift,-2.74+.79*drift),face,43)
				elseif shot==9 then
					lens(V(5.95,1.64+2.11*move,-6.5),face+V(0,-.61,0),52)
				else
					for i,tile in path do
						local f=if reduced then 0 else .079*i
						tile.Transparency=1-.8*window(t,31.76+f,32.05+f,34.53,35.2)
					end
					lens(V(-2.34*(1-move),5.31+3.55*move,8.43+2.7*move),V(0,6.5,-19),61)
				end
			end)
			elapsed+=duration
			return ok
		end
		if not beat(4,"MERIDIAN UNIVERSITY   /   FIRST DAY","arrival","open") then return end
		if not beat(3.4,"") then return end
		if not beat(2.6,"That's their IQ?","theirIQ") then return end
		if not beat(3.6,"","overload","launch") then return end
		if not beat(2.6,"I got stuck on the last equation.","quantum") then return end
		if not beat(3.2,"Yeah, I solved it on the bus. Come on!","bus") then return end
		if not beat(5.7,"Just wait. I'll prove I'm the smartest one here.","promise") then return end
		if not beat(2.4,"","pulse") then return end
		if not beat(4.2,"") then return end
		beat(3.5,"Fifteen gates. Let's go.","awake")
	end
end
