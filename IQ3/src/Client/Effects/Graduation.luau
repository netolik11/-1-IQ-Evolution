local RS=game:GetService("ReplicatedStorage")
local A=require(RS.Shared.Assets.Art)
local C=require(RS.Shared.Config)
local U=require(script.Parent.Parent.UI.UI)
local Flight=require(script.Parent.Flight)
local Acting=require(script.Parent.Acting)
local Cast=require(script.Parent.GraduationCast)
local Graduation={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local origin=V(0,0,C.schoolZ+11)
local function ease(t)
	t=math.clamp(t,0,1)
	return t*t*(3-2*t)
end

function Graduation.prompts(map,callback)
	local function meet(at,vip)
		local prompt=Instance.new("ProximityPrompt")
		prompt.Name="SchoolReport"
		prompt.Enabled=false
		prompt.RequiresLineOfSight=false
		prompt.MaxActivationDistance=if vip then 5.4 else 9.8
		prompt.ObjectText="Ms. Green"
		prompt.ActionText=if vip then "Talk · VIP ×3" else "Talk · Final Exam"
		prompt.Triggered:Connect(function() callback(vip) end)
		prompt.Parent=at
		return prompt
	end
	local normal=meet(map.MsGreen.Jacket,false)
	-- Keep the existing VIP store prompt independent from the conversation.
	local point=Instance.new("Attachment")
	point.Name="VIPReport"
	point.Position=V(0,2.8,0)
	point.Parent=map.VIPCash15
	local bonus=meet(point,true)
	local waiting
	return function(active,vip)
		normal.Enabled=active
		bonus.Enabled=active and vip
		if active and not waiting then
			waiting=A.model(workspace,"After school")
			Cast.students(waiting,origin)
		elseif not active and waiting then
			waiting:Destroy()
			waiting=nil
		end
	end
end

-- Draw the answer in three strokes, followed by one gold marker for each gate.
local function answer(room,center,reduced)
	local strokes,markers,pages={},{},{}
	local function neon(name,color)
		local p=A.part(room,name,V(.1,.1,.1),F(center),color,Enum.Material.Neon)
		p.CastShadow=false
		p.Transparency=1
		return p
	end
	-- Viewed from -Z, screen right points toward -X.
	local pivot=center+V(-2.35,1.3,-.6)
	local function line(a,b)
		table.insert(strokes,{neon("Chalk","FFDD73"),pivot+a,pivot+b})
	end
	line(V(.28,1.25,0),V(1,-.28,0))
	line(V(1,-.28,0),V(-.77,-.28,0))
	line(V(-.38,1.14,0),V(-.38,-1.13,0))
	for i=1,15 do
		local p=neon("Exam seal",if i%3==0 then "6EFFF1" else "FFE18A")
		p.Size=V(.29,.29,.12)
		markers[i]=p
		local sheet=A.part(room,"Exam page",V(.59,.035,.81),F(center),"FFF1C6")
		sheet.Transparency=1
		pages[i]=sheet
	end
	local light=Instance.new("PointLight")
	light.Color=Color3.fromHex("FFE788")
	light.Range=17
	light.Brightness=0
	light.Parent=strokes[2][1]
	local ring={}
	for i=1,24 do ring[i]=neon("Shockwave","72FFF1") end
	return function(t)
		local buildup=ease((t-15.7)/3.2)
		local burst=math.clamp((t-18.9)/1.35,0,1)
		light.Brightness=(if reduced then .62 else 2.2)*buildup*(1-burst)
		for i,row in strokes do
			local p,a,b=table.unpack(row)
			local u=ease((t-10.06-(i-1)*.33)/.37)
			p.Size=V(.17,.17,math.max(.01,(b-a).Magnitude*u))
			p.CFrame=CFrame.lookAt(a:Lerp(b,u*.5),b)
			p.Transparency=if u==0 then 1 else ease((t-15.55)/.55)
		end
		for i,p in markers do
			local theta=2*pi*i/15+buildup*1.6
			local radius=3.05+burst*8
			p.CFrame=F(center+V(radius*math.cos(theta),.6+radius*math.sin(theta),1))*R(0,0,theta+.78)
			p.Transparency=1-ease((t-15.6-i*.13)/.28)*(1-ease(burst*2))
			local u=math.clamp((t-18.89-.02*i)/2.32,0,1)
			local dir=2*pi*i/15
			local dist=2+u*(8+i%5)
			pages[i].CFrame=F(center+V(dist*math.cos(dir),u*(18+i%4)-23*u*u,dist*math.sin(dir)))*R(u*7,dir,u*4)
			pages[i].Transparency=if reduced then 1 else 1-ease(u*12)*(1-ease((u-.6)/.34))
		end
		local radius=1+19*(1-(1-burst)^2)
		for i,p in ring do
			p.Size=V(2*radius*math.tan(pi/#ring),.11,.24)
			p.CFrame=F(center)*R(0,2*pi*i/#ring,0)*F(0,-1.8,radius)
			p.Transparency=if burst<=0 then 1 else .22+.78*ease(burst)
		end
	end
end

local function perform(actor,joints,base,t,walk,step,height)
	local reach=ease((t-9.55)/.68)*(1-ease((t-11.1)/.72))
	local power=ease((t-15.12)/2.8)*(1-ease((t-20.1)/1.48))
	local push=ease((t-18.55)/.46)*(1-ease((t-19.1)/.9))
	local turn=ease((t-4)/.97)*(1-ease((t-8.62)/.88))
	local shrug=ease((t-12.77)/.52)*(1-ease((t-14.54)/.64))
	local look=ease((t-26)/.58)*(1-ease((t-29.24)/.5))
	local sway=math.sin(step)
	for motor,rest in joints do
		local side=if motor.Name:find("Left") then -1 else 1
		local right=if side==1 then 1 else 0
		local stride=side*sway*walk
		local name=motor.Name
		local angle=R(0,0,0)
		if name:find("Hip") then
			angle=R(.47*stride+.18*power,0,side*.11*power)
		elseif name:find("Knee") then
			angle=R(-.47*math.max(0,-side*math.cos(step))*walk-.31*power,0,0)
		elseif name:find("Shoulder") then
			local write=right*reach
			angle=R(-.39*stride+write*(1.4+.32*math.sin((t-10)*6))+.48*shrug+.69*look+power*.36,
				0,side*(.08+.52*shrug+.53*power+.92*push+.23*write))
		elseif name:find("Elbow") then
			angle=R(.28*walk+.49*reach*right+.8*shrug+.59*look+.55*(power-push),0,0)
		elseif name=="Neck" then
			angle=R(-.16*look+.09*shrug-.13*power,.31*turn-.29*reach,.12*shrug)
		elseif name=="Waist" then
			angle=R(-.11*walk+.09*power,-.11*sway*walk,0)
		end
		Flight.setJoint(motor,rest,angle)
	end
	local lift=.078*walk*sway*sway+.03*math.sin(t*3)+.56*power
	actor:PivotTo(F(base+V(0,height+lift,0))*R(0,.43*turn+.22*look,.04*walk*sway))
end

-- The original intro owns the camera, controls, skip action and cleanup.
function Graduation.scene(map,reward)
	return function(room,actor,joints,cinema,caption,animate,carry,reduced,hide,disabled)
		local cam=workspace.CurrentCamera
		local function disable(o)
			disabled[o]=o.Enabled
			o.Enabled=false
		end
		disable(map.Dimension.Portal.ProximityPrompt)
		for _,p in map.MsGreen:GetDescendants() do
			if p:IsA("BasePart") then
				hide[p]=p.LocalTransparencyModifier
				p.LocalTransparencyModifier=1
			elseif p:IsA("BillboardGui") then
				disable(p)
			end
		end
		local pupils=Cast.students(room,origin)
		local teacher=Cast.teacher(room,origin+V(-6,.19,-3))
		local hero=origin+V(0,.46,2.7)
		local height=actor.Humanoid.HipHeight+actor.HumanoidRootPart.Size.Y*.5
		if actor.Humanoid.RigType==Enum.HumanoidRigType.R6 then height+=actor["Left Leg"].Size.Y end
		local impact=answer(room,hero+V(0,height,0),reduced)
		local function shot(eye,target,angle,wide)
			local aspect=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
			local distance=math.max(1,math.min(1.58,1/aspect))
			if wide and aspect<1.55 then
				-- Lift the lens within the courtyard instead of backing through gate 15.
				eye=origin+V(0,math.max(27,44-14*aspect),27)
				target=origin+V(0,5,2)
				distance=1
				angle=math.max(angle,73)
			end
			cam.CFrame=CFrame.lookAt(target+(eye-target)*distance,target)
			cam.FieldOfView=math.min(110,math.deg(2*math.atan(math.tan(math.rad(angle*.5))/math.min(1,aspect*distance))))
		end
		local function sound(key,fallback)
			local result=U.schoolAudio(key,cinema)
			if not result and fallback then U.cue(fallback,cinema) end
			return result
		end
		local ambience=sound("hall")
		if typeof(ambience)=="Instance" then
			ambience.Volume*=.41
			carry[ambience]=true
		end
		local mask=U.frame(cinema,0,0,0,0,"10233D",0)
		mask.Size=UDim2.fromScale(1,1)
		mask.BackgroundTransparency=1
		mask.ZIndex=20
		local paper=A.model(room,"Returned exam")
		local sheet=A.part(paper,"Sheet",V(2.55,3.1,.07),F(0,-80,0),"FFF8DF")
		paper.PrimaryPart=sheet
		local function printLine(text,y,h,tint)
			local label=A.text(sheet,text,510,620,0,Enum.NormalId.Front)
			label.Size=UDim2.fromScale(.88,h)
			label.Position=UDim2.fromScale(.06,y)
			label.TextColor3=Color3.fromHex(tint)
			label.TextStrokeTransparency=1
			return label
		end
		printLine("SKY SCHOOL",.08,.1,"22415B")
		printLine("FINAL EXAM    /    15 OF 15",.19,.06,"347677")
		local mark=printLine("0 / 100",.3,.37,"C84249")
		printLine("Ms. Green",.77,.1,"214564")
		local portal=map.Dimension.Portal.CFrame.Position
		local finish=V(portal.X,.28,portal.Z+3.4)
		local elapsed,stage=0,0
		local lastFoot=0
		local function beat(duration,text,voice,fallback)
			stage+=1
			caption.Text=text
			local line=if voice then sound(voice,fallback) else nil
			local ok=animate(duration,function(u)
				local t=elapsed+u*duration
				local jaw=Acting.mouth(voice,if typeof(line)=="Instance" then line.TimePosition else u*duration)
				U.cinemaMouth=if voice=="four" or voice=="bonusLine" then jaw else 0
				local walk,step,base=0,0,hero
				if t<3.4 or stage==9 then
					local plaza=stage==9
					local progress=math.clamp(if plaza then (t-30)/5.3 else t/3.4,0,1)
					local travel=progress-.74*math.sin(2*pi*progress)/(2*pi)
					local count=if plaza then 10 else 6
					step=travel*pi*count
					walk=ease(progress*6)*ease((1-progress)*6)
					base=(if plaza then finish else hero)+V(0,0,(if plaza then 12 else 7)*(1-travel))
					local foot=math.floor(travel*count+.16)+(if plaza then 6 else 0)
					if foot>lastFoot then
						lastFoot=foot
						sound("floorStep")
					end
				end
				perform(actor,joints,base,t,walk,step,height)
				if stage<=8 then
					pupils(t,reduced)
					teacher(t,if voice=="proof" or voice=="amazed" or voice=="admit" then jaw else 0)
					impact(t)
				end
				local focus=hero+V(0,height+1.08,0)
				local move=if reduced then .5 else ease(u)
				if stage==1 then
					local start=origin+V(4,6.6,16)
					shot(start:Lerp(origin+V(2.4,5.22,7.6),move),origin+V(6.5,3.42,-1),51)
				elseif stage==2 then
					shot(origin+V(-.95-move,5.16,2.05-move),origin+V(-6,4.82,-3),44-6*move)
				elseif stage==3 then
					shot(focus+V(-.7,.14,-5.5-move),focus+V(-1.02,0,0),49)
				elseif stage==4 then
					shot(focus+V(-1.35+.9*move,.4,-4.6),focus,43)
				elseif stage==5 then
					shot(focus+V(1.38*(1-move),-1.65,-7.2-3*move),focus+V(0,-.67,0),48)
				elseif stage==6 then
					local zoom=if reduced then 1 else ease((t-18.9)/1.1)
					local eye=origin+V(2,8+5*zoom,21+6*zoom)
					shot(eye,origin+V(0,4.6,0),67,true)
				elseif stage==7 then
					shot(origin+V(-3.15,5.16,1.27-.73*move),origin+V(-6,5.05,-3.6),39)
				elseif stage==8 then
					local lift=ease((t-25.7)/.88)
					local card=focus+V(-.15,-3.5+2.95*lift,-1.7)
					paper:PivotTo(F(card)*R(0,.09,-.11+.07*lift))
					if t>=27.36 and mark.Text~="A+" then
						mark.Text="A+"
						mark.TextColor3=Color3.fromHex("00865C")
						sound("honor","stamp")
					end
					if t>=27.36 then
						local hit=1-ease((t-27.36)/.34)
						mark.Size=UDim2.fromScale(.88,.37+.26*hit)
						mark.Position=UDim2.fromScale(.06,.30-.13*hit)
						mark.Rotation=-6-6*hit
					end
					shot(focus+V(0,.06,-7+move),focus+V(0,-.46,-1.4),44)
					mask.BackgroundTransparency=1-ease((t-29.5)/.5)
				else
					mask.BackgroundTransparency=ease((t-30)/.5)
					local eye=base+V(4.55*(1-move),5.2+1.75*move,8.8)
					shot(eye,base+V(0,3.9,-3.4),56)
				end
			end)
			elapsed+=duration
			return ok
		end
		if not beat(4.2,"","classLaugh","flick") then return end
		if not beat(4.5,"All fifteen gates? Show me what you learned.","proof") then return end
		if not beat(3.9,"Two plus two is four, Miss Green!","four") then return end
		if not beat(3.1,"And this one's for extra credit!","bonusLine") then return end
		if not beat(3.2,"","sealRush","lift") then return end
		if not beat(3.6,"","auraWave","launch") then return end
		if not beat(3.2,"How did you do that?","amazed") then return end
		if typeof(ambience)=="Instance" then carry[ambience]=nil end
		U.cue("flick",cinema)
		if not beat(4.3,"You earned that A plus. Welcome to university!","admit") then return end
		paper:Destroy()
		elapsed=30
		local title=if reward then "A+   ·   +"..C.f(reward).." WINS   ·   UNIVERSITY" else "A+   ·   UNIVERSITY"
		beat(6.2,title,"portalHum","open")
	end
end
return Graduation
