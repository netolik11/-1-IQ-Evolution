local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs=data:GetService("ReplicatedStorage")
local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local map=data:GetService("Workspace").Map
local V,F=rb.Vector3.new,rb.CFrame.new
local C=require("../../src/Shared/Config")
local E=require("../../src/Server/Engine")(C)
local gradNeed = C.boards[#C.boards][1] / 8
local d={index=16,scale=1,pending=700,best=15,iq=gradNeed - 1,progress={0,0,0,0,0},wins=0,lifetime=0,step=5}
local s={d=d}
local function report(vip,dist)
	return E.report(s,V(-17,3,-535),dist or 5,true,vip)
end
assert(not report())
d.iq=gradNeed
d.university=true
assert(not report())
d.university=false
d.index=15
assert(not report())
d.index=16
assert(not report(false,30) and not report(true))
local event,amount=report()
assert(event=="Ceremony" and amount==700 and not report())
d.access={VIP=true}
d.pending,d.index=700,16
assert(select(2,report(true,12))==2100 and d.wins==2800 and not report(true))
assert(E.travel(s) and d.university)

for _,p in map.MsGreen:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier=0 end end
local function add(items,part,offset)
	local cf=part.CFrame+offset
	table.insert(items,{part.Name,cf:Inverse(),part.Size*.5})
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

local set={}
for _,p in map:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency<.86 and not p:IsDescendantOf(map.MsGreen)
		and (p.CFrame.Z< -490 or (p.CFrame.Z> -40 and math.abs(p.CFrame.X-21)<20)) then
		add(set,p,V())
	end
end
local camera={}
local env={game=data,workspace={CurrentCamera=camera},script=effects.Graduation}
for k,v in rb do env[k]=v end
rb.implementMethod("Instance","WaitForChild",function(parent,name) return assert(parent:FindFirstChild(name)) end)
rb.implementMethod("Model","PivotTo",function(m,cf)
	local shift=cf*m.PrimaryPart.CFrame:Inverse()
	for _,p in m:GetChildren() do if p:IsA("BasePart") then p.CFrame=shift*p.CFrame end end
end)
local U={frame=function() return {} end,cue=function() end,schoolAudio=function(name)
	assert(fs.isFile("audio/"..name..".wav") or fs.isFile("audio/"..name..".mp3"),name)
	return true
end}
local modules={Config=C,UI=U}
function env.require(m)
	if not modules[m.Name] then modules[m.Name]=lua.load(m.Source,{environment=env,injectGlobals=true})() end
	return modules[m.Name]
end
local G=env.require(effects.Graduation)
for _,aspect in {16/9,9/16,1,9/20} do
	local room=rb.Instance.new("Model")
	local actor={Humanoid={HipHeight=2},HumanoidRootPart={Size=V(2,2,1)}}
	function actor:PivotTo(cf) self.cf=cf end
	camera.ViewportSize=rb.Vector2.new(aspect*1080,1080)
	local seconds,shot=0,0
	local function visible(point)
		clear(set,camera.CFrame.Position,point,.96)
		local p=camera.CFrame:PointToObjectSpace(point)
		local half=-p.Z*math.tan(math.rad(camera.FieldOfView*.5))
		assert(math.abs(p.X)<half*aspect and math.abs(p.Y)<half,tostring(shot).." "..tostring(p))
	end
	local function animate(duration,fn)
		shot+=1
		for i=0,30 do
			fn(i/30)
			if shot==1 then visible(room.Faculty3.Head.CFrame.Position) end
			if shot==2 or shot==7 then visible(room.MsGreen.Head.CFrame.Position) end
			if shot==3 or shot==4 or shot==5 or shot==9 then visible(actor.cf.Position+V(0,1.5,0)) end
			if shot==8 and i>9 then visible(room["Returned exam"].Sheet.CFrame.Position) end
			if shot==6 and i==8 then
				for _,id in {1,3,4,5} do
					local p=room["Faculty"..id].Head.CFrame.Position
					assert(p.Y>6)
					visible(p)
				end
			end
		end
		seconds+=duration
		return true
	end
	G.scene(map,700)(room,actor,{},nil,{},animate,{},aspect<1,{}, {})
	assert(math.abs(seconds-36.2)<.01 and shot==9)
	assert((actor.cf.Position-map.Dimension.Portal.CFrame.Position).Magnitude<8)
	room:Destroy()
end
print("School ceremony: IQ, 15 gates, one reward, VIP, 36.2s, portrait/landscape and portal passed")
