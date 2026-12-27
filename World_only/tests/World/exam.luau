-- Run against the shipped binary. Exercise the actual shot interpolation with
-- desktop / narrow viewports and the reduced-motion preference in a mock clock.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local map=data:GetService("Workspace").Map
local rs=data:GetService("ReplicatedStorage")
local room=rs.Library.Classroom
local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local src=effects.Intro.Source
local C=lua.load(rs.Shared.Config.Source)()
local V,F,R=rb.Vector3.new,rb.CFrame.new,rb.CFrame.Angles
local base=C.schoolZ-48
local function pos(x,y,z) return V(x,y,z+base) end

for _,p in map["Campus workshops"]["Compass walk"]:GetChildren() do
	if p:IsA("BasePart") then assert(p.CFrame.Y<1,p.Name.." above the walk") end
end
assert(not map:FindFirstChild("Collegiate"))
assert(not map.Discovery.Elementary:FindFirstChild("Coach"))
for _,p in map:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	local cf=p.CFrame
	if cf.Z< -46 and cf.Z> -539 and math.abs(cf.X)>48.6 and math.abs(cf.X)<200 and cf.Y<43 then
		assert(p.Parent.Name=="Sky harbour",p:GetFullName())
	end
	if p.Name:match("^Final_") then assert(p.Anchored and not p.CanCollide and not p.CanTouch,p.Name) end
end
for _,bay in map.ExhibitBays:GetChildren() do
	assert(bay.Final_Shade and bay.Final_Tab and bay.Wash.PointLight)
end
assert(room.Final_Bezel and room.Final_Sweep and room.Final_Balance and room.Final_Rule)
assert(effects.Audio.Source:find('tick="wav"',1,true))
assert(src:find('U.blue, stop,',1,true))

local exterior,interior={},{}
local function add(items,part,offset)
	local cf=part.CFrame+offset
	table.insert(items,{part.Name,cf:Inverse(),part.Size*.5})
end
for _,p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency<.9 and p.CFrame.Z< -445 and p.CFrame.Y>10 and math.abs(p.CFrame.X)<36 then
		add(exterior,p,V())
	end
end
for _,group in {room,rs.Library.Launcher} do
	for _,p in group:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency<.9 then add(interior,p,V(0,0,base)) end
	end
end
local function clear(items,eye,target,limit)
	for _,item in items do
		local name,inv,r=item[1],item[2],item[3]
		local a=inv*eye
		local b=inv*target
		local first,last=0,limit
		local function clip(x,y,h)
			if (x>h and y>h) or (x< -h and y< -h) then return false end
			if math.abs(y-x)<1e-6 then return true end
			local m,n=(-h-x)/(y-x),(h-x)/(y-x)
			first=math.max(first,math.min(m,n))
			last=math.min(last,math.max(m,n))
			return first<=last
		end
		if clip(a.X,b.X,r.X) and clip(a.Y,b.Y,r.Y) and clip(a.Z,b.Z,r.Z) then
			error(name.." obstructs "..tostring(eye).." -> "..tostring(target))
		end
	end
end
local start=assert(src:find("local bell = V",1,true))
local finish=assert(src:find('caption.Text = "Wait',start,true))
local sequence=src:sub(start,finish-1)
local checks=0
for _,width in {540,1920} do
	for _,reduced in {true,false} do
		local shot,u,ticks=0,0,0
		local function animate(duration,fn)
			shot+=1
			for k=0,60 do u=k/60 fn(u) end
			return true
		end
		local function shotAt(eye,target,fov)
			assert(fov>10 and fov<=110)
			if shot==1 then
				clear(exterior,eye,target,.94)
			elseif shot==2 then
				clear(interior,eye,target,.90)
			else
				clear(interior,eye,target,.12)
			end
			checks+=1
		end
		local U={cue=function() end}
		function U.schoolAudio(key)
			if key=="tick" then ticks+=1 end
			return key~="clockApproach" or width==1920
		end
		local env={C=C,F=F,V=V,R=R,actor={Head={Position=pos(0,4.8,0)}},caption={},reduced=reduced,
			pos=pos,carry={},cam={ViewportSize=rb.Vector2.new(width,1080)},U=U,animate=animate,shotAt=shotAt,
			ease=function(t) return t*t*(3-2*t) end,look=function() end,classroom=room}
		lua.load(sequence,{environment=env,injectGlobals=true})()
		assert(ticks==(if width==1920 then 3 else 6) and shot==4)
	end
end
for j=0,40 do
	local t=j/40
	local head=pos(0,4.8,0)
	clear(interior,head+V(-1.3+.8*t,.12,-3.86+.41*t),head,1)
	local page=pos(1.07,2.835,-2)
	clear(interior,page+V(0,3.58+.92*t,0),page,.99)
	checks+=2
end
print(checks,"exam camera samples, tick timing, dioramas and plaza clearance passed")
-- Sweep the new chase camera against the opaque geometry along the route.
local runway={}
for _,p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency<.91 and math.abs(p.CFrame.X)<31 and p.CFrame.Y>3 then
		add(runway,p,V())
	end
end
local Flight=lua.load(effects.Flight.Source,{environment=rb,injectGlobals=true})()
for _,reduced in {true,false} do
	local last
	for frame=0,350 do
		local u=Flight.progress(frame/350)
		local here=V(0,Flight.height(C,u,3.4),C.schoolZ+1+u*(3-C.schoolZ))
		local eye,aim,fov=Flight.camera(here,u,reduced)
		local f=rb.CFrame.lookAt(eye,aim)
		if here.Y>=10 then
			for _,aspect in {.56,1.78,2.4} do
				local h=math.tan(math.rad(fov/2))
				for _,side in {-1,1} do
					local ray=f.LookVector-f.UpVector*h+f.RightVector*(side*h*aspect)
					-- The lens eases into its full offset at Y=4.95+14.
					assert(eye.Y+50*ray.Y>0,"ground in near view at "..u)
					if here.Y>=18.95 and u<=.86 then assert(ray.Y>0,"ground exposed at "..u) end
				end
			end
		end
		assert(not last or (eye-here-last).Magnitude<1.2,"camera jump")
		last=eye-here
		if here.Y<57 then clear(runway,eye,here,1) end
	end
end
print("702 flight samples passed")

local Launcher=lua.load(effects.Launcher.Source,{environment=rb,injectGlobals=true})()
local set=room:Clone()
local machine=rs.Library.Launcher:Clone()
local A={part=function(m,n,size,cf,color,material)
	local p=rb.Instance.new("Part")
	p.Name,p.Size,p.CFrame,p.Parent=n,size,cf,m
	return p
end}
local charge,tilt=Launcher.build(machine,set,A)
for i=1,5 do charge(i/5) end
assert(machine.Button.Material==rb.Enum.Material.Neon)
local walls={}
for _,p in set:GetDescendants() do
	if p:IsA("BasePart") and p.CFrame.Z<=14 and p.CFrame.Y>2.9 then add(walls,p,V()) end
end
for _,reduced in {false,true} do
	local here,eye,orientation,fov
	for i=0,100 do
		local t=i/100
		tilt(.13-.62*math.min(1,t/.16),1)
		here,eye,orientation,fov=Launcher.path(t,reduced)
		clear(walls,eye,here,1)
		assert(here.Y+2.5<8.68)
	end
	local first,_,lens=Flight.camera(here,0,reduced)
	assert((first-eye).Magnitude<.001 and fov==lens)
	assert((Flight.glide(0,reduced).UpVector-orientation.UpVector).Magnitude<.001)
	assert((Flight.glide(1,reduced).UpVector-V(0,1,0)).Magnitude<.001)
end
print("202 door clearance checks, seat linkage, launch panel and camera match passed")
