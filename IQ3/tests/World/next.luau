-- Run on the exact place that ships. All test fixtures stay outside StarterPlayer.
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local rb=require("@lune/roblox")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local scene=data:GetService("Workspace")
local map=scene.Map
local lib=data:GetService("ReplicatedStorage").Library
local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local discovery=map.Discovery
assert(discovery.Coach.PrimaryPart.Name=="Chassis" and discovery.Laureate.Pool)
assert(lib.Launcher.PrimaryPart.Name=="Pivot" and lib.Launcher.Button and lib.Launcher.Seat)
local counts=0
for i,name in {"Elementary","University","Laboratory","Future","Cosmic"} do
	local district=discovery[name]
	assert(district[({"Court","Clock","Rotor","Hologram","Planet"})[i]])
	for _,p in district:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		assert(not p.CanCollide and not p.CanTouch and not p.CanQuery and p.Anchored)
		local z=p.CFrame.Position.Z
		assert(z<=-40-96*(i-1) and z>=-40-96*i-10,name.." "..p.Name)
		counts+=1
	end
end
for _,s in data:GetDescendants() do
	if s:IsA("LuaSourceContainer") then
		assert(not s.Source:find("IQQA",1,true) and s.Name~="StudioQA")
		lua.load(s.Source)
	end
end
local now,thread,muted=500,nil,false
local env={game=data,workspace=scene}
for k,v in rb do env[k]=v end
local V,F=rb.Vector3.new,rb.CFrame.new
rb.implementMethod("Instance","WaitForChild",function(self,key) return assert(self:FindFirstChild(key),key) end)
rb.implementMethod("Workspace","GetServerTimeNow",function() return now end)
rb.implementMethod("Model","PivotTo",function(model,cf)
	local origin=model.PrimaryPart or model:GetChildren()[1]
	local d=cf*origin.CFrame:Inverse()
	for _,p in model:GetChildren() do if p:IsA("BasePart") then p.CFrame=d*p.CFrame end end
end)
env.Random={new=function() return {NextNumber=function(_,lo,hi) return ((lo or 0)+(hi or 1))*.5 end} end}
env.task={spawn=function(f) thread=coroutine.create(f) end,wait=coroutine.yield}
local cam=rb.Instance.new("Camera")
cam.Parent=scene
cam.CFrame=F(0,8,14)
scene.CurrentCamera=cam
local A=lua.load(data:GetService("ReplicatedStorage").Shared.Assets.Art.Source,{environment=env,injectGlobals=true})()
local events=lua.load(effects.WorldEvents.Source,{environment=env,injectGlobals=true})()
assert(#events.names==8)
for _,bad in {"bad","Apple Rain|0|450|2","Unknown|1|2|3","Tesla Storm|1|1|-1","School Bus|a|30|1"} do
	assert(not events.decode(bad))
end
local played=0
events.bind(map,{cue=function() played+=1 end},A,{reduced=function() return muted end})
local function advance(t)
	now=t
	local ok,err=coroutine.resume(thread)
	assert(ok,tostring(err))
end
advance(500)
for i,name in events.names do
	local token=name.."|501.25|8|42"
	assert(events.decode(token)==i)
	map:SetAttribute("WorldShow",token)
	advance(500)
	assert(not scene:FindFirstChild(name))
	advance(502)
	assert(#scene[name]:GetChildren()>0)
	advance(507)
	for _,p in scene[name]:GetDescendants() do
		if p:IsA("BasePart") then assert(not p.CanCollide and not p.CanQuery and not p.CanTouch and p.Anchored) end
	end
	advance(510)
	assert(not scene:FindFirstChild(name))
end
assert(played==8)
muted=true
advance(504)
assert(not scene:FindFirstChild("Lab Explosion"))
print(counts,"district parts, five worlds, eight timed shows, cleanup and reduced motion passed")
