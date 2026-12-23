-- Execute the embedded solver, with an independent containment oracle.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs=data:GetService("ReplicatedStorage")
local client=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local solver=lua.load(client.Bounds.Source,{environment={Vector3=rb.Vector3},injectGlobals=true})()
local C=lua.load(rs.Shared.Config.Source)()
local zones=solver.volumes(C)
local map=data:GetService("Workspace").Map
local V=rb.Vector3.new
local function inside(q,r)
	local x,y,z=math.abs(q.X),q.Y,q.Z
	if y<r then return false end
	return (math.abs(q.X-2000)<=30-r and y<=38-r and z>=-58+r and z<=44-r)
		or (x<=98-r and y<=36-r and z>=-44+r and z<=54-r)
		or (x<=26-r and y<=16.95-r and z>=C.schoolZ+4.6+r and z<=-r)
		or (x<=4.75-r and y<=11.5-r and z>=C.schoolZ+.5+r and z<=C.schoolZ+15-r)
end
local origins={V(2000,4,30),V(1971,5,-57),V(2029,5,43),V(0,4,4),V(0,5,-541),V(0,8,-544),V(24,7,-45),V(-25,12,-44)}
for _,s in {-1,1} do
	for _,z in {-43,53} do table.insert(origins,V(s*97,5,z)) end
	for i=1,15 do table.insert(origins,V(24.9*s,10,C.boardZ(i)+3)) end
end
for _,row in C.zones do table.insert(origins,V(row[4],5,row[5])) end
for i=1,15 do table.insert(origins,map["Look"..i].CFrame.Position+V(0,2,0)) end
local checks=0
for _,o in origins do
	for _,r in {.58,1.12,2.65} do
		for angle=0,350,10 do
			for _,pitch in {-1.1,0,1.1} do
				local g=o+V(math.sin(math.rad(angle)),pitch,math.cos(math.rad(angle)))*128
				local p,cap=solver.clip(zones,o,g,r)
				assert(cap>=0 and cap<=(g-p).Magnitude+.001)
				for n=0,10 do
					local q=p+(g-p).Unit*(cap*n/10)
					assert(inside(q,r-.0002),tostring(q))
				end
				checks+=1
			end
		end
	end
end
local _,gap=solver.clip(zones,V(0,4,4),V(0,4,-540),1)
assert(gap>543.9,"phantom wall between zones")
local _,cut=solver.clip(zones,V(70,4,-30),V(0,4,-100),1)
assert(cut<19,"corner cut")
local studs,lights=0,0
for _,p in map["Campus workshops"]:GetDescendants() do
	if p:IsA("BasePart") then
		assert(p.Anchored and not p.CanTouch and not p.CanQuery,p.Name)
		if p.TopSurface==rb.Enum.SurfaceType.Studs then studs+=1 end
	elseif p:IsA("PointLight") then lights+=1 end
end
assert(studs>=100 and lights>=12)
for i=2,15 do
	local m=rs.Library["Uniform"..i]
	assert(m:GetAttribute("Coiffure") and m:GetAttribute("Pattern")==i)
	assert(rs.Library["Look"..i]:GetAttribute("Pattern")==i)
	local stands=map["Honor stands"]
	assert((stands:FindFirstChild(string.format("Look %02d",i)) or stands["Look"..i]):GetAttribute("Pattern")==i)
end
print(checks,"camera paths passed",studs,"studded panels",lights,"local lights")
