local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local map=data:GetService("Workspace").Map
local C=require("../../src/Shared/Config")
local env={game=data}
for k,v in rb do env[k]=v end
rb.implementMethod("Instance","WaitForChild",function(parent,name) return assert(parent:FindFirstChild(name)) end)
local function loadModule(source)
	return lua.load(source,{environment=env,injectGlobals=true})()
end
local A=loadModule(data:GetService("ReplicatedStorage").Shared.Assets.Art.Source)
local world=data:GetService("ServerScriptService").Campus.World
local quad=loadModule(world.Quadrangle.Source)
env.script={Parent={Quadrangle=quad}}
env.require=function(m) return m end
local clone=loadModule(world.University.Source)
local u=clone(map,C,A)
-- Validate the actual disks in both galleries, including the detached upper rims.
local effectsFolder=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local nav=loadModule(effectsFolder.Navigator.Source)
for _,campus in {map,u} do
	local d={university=campus==u,skin=1,owned={true},wins=0,r=0}
	local catalog=C.catalog(d)
	local paint=loadModule(effectsFolder.StandFloors.Source)(campus,C)
	local original={}
	for _,part in campus["Honor stands"]:GetDescendants() do
		if part.Name=="Rim" or part.Name=="Pedestal" then original[part]=part.Color end
	end
	local function check(i,hex)
		local count=0
		for part,color in original do
			if (part.CFrame.Position-campus["Look"..i].CFrame.Position).Magnitude<4 then
				assert(part.Color==(if hex then rb.Color3.fromHex(hex) else color),campus.Name..i)
				count+=1
			end
		end
		assert(count==(if i>10 then 2 else 1),i)
	end
	paint(d)
	check(1,"29D969")
	for i=2,15 do
		local figure=assert(nav.standPortrait(campus,i))
		assert(figure.Name=="Portrait"..i and figure.Parent.Parent==campus["Honor stands"])
		check(i,"F03845")
		d.wins=catalog.skins[i][2]
		paint(d)
		check(i,"FFDD32")
		if i<15 then check(i+1,"F03845") end
		d.skin,d.owned[i],d.wins=i,true,0
		paint(d)
		check(i,"29D969")
		check(i-1,nil)
	end
	C.displayCampus(d)
	local show=loadModule(effectsFolder.Training.Source)(campus,C)
	for _,r in {0,7} do
		d.r=r
		d.access=if r==7 then {Archive=true,Library=true,Computer=true} else {}
		show(d)
		for i,row in catalog.zones do
			local gui=campus["Zone"..i].BillboardGui
			local locked=not C.canTrain(d,i)
			assert(gui.Enabled and gui.AccessIcon.Visible==locked)
			assert(gui.IQMultiplier.Text=="×"..row[3].." IQ")
			assert(gui.IQMultiplier.Position.Y.Offset==(if locked then 48 else 24))
		end
	end
end
C.displayCampus({})
print("30 stand colors, upper rims, unlocks and 16 multiplier labels passed")
assert(u.Dimension.Portal.ProximityPrompt.ObjectText=="School")
assert(u["Sky Academy"].Observatory.University.SurfaceGui.TextLabel.Text=="UNIVERSITY")
for i,v in C.skins do
	assert(u["Look"..i].BillboardGui.TextLabel.Text:find(C.university.skins[i][1],1,true))
	assert(C.university.skins[i][3]>v[3])
	for _,id in {"Cash","VIPCash","Gate","Look"} do
		assert(math.abs(u[id..i].CFrame.X-map[id..i].CFrame.X-C.universityX)<.01)
	end
	assert(u["Board"..i].Face)
end
for i,v in C.zones do
	assert(C.university.zones[i][3]>v[3])
	assert(u["Zone"..i] and u["TrainingMat"..i])
end
for i,v in C.bonus do assert(C.university.bonus[i]>v) end
print("University clone, 15 courses, two sets of pads, stands, pets, training and return portal passed")
for _,bay in u.ExhibitBays:GetChildren() do
	assert(bay.Exhibit.Course.SurfaceGui.TextLabel.Text~="")
	for _,part in bay.Exhibit:GetChildren() do
		assert(not part.CanCollide and math.abs(part.CFrame.X-C.universityX)>26)
	end
end
local count=0
for _,p in u["Founders Court"]:GetChildren() do
	if p.Name=="Department" then count+=1 end
	if p.CanCollide then assert(math.abs(p.CFrame.X-C.universityX)-p.Size.X*.5>9) end
end
assert(count==15 and not u["Sky Academy"]:FindFirstChild("Meridian gate"))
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

-- Load the actual university and actors used by the built place.
local U={frame=function() return {} end,cue=function() end,settings={Sound=4}}
local calls={}
U.schoolAudio=function(key)
	assert(fs.isFile("audio/"..key..".wav") or fs.isFile("audio/"..key..".mp3"),key)
	calls[key]=(calls[key] or 0)+1
	return true
end
local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local camera={}
env.workspace={CurrentCamera=camera}
env.script=effects.Arrival
local modules={Config=C,UI=U,Art=A}
function env.require(m)
	if not modules[m.Name] then modules[m.Name]=loadModule(m.Source) end
	return modules[m.Name]
end
local arrival=env.require(effects.Arrival)
local V,F=rb.Vector3.new,rb.CFrame.new
local parts={}
for _,p in u:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency<.92 and math.abs(p.CFrame.X-C.universityX)<40 and math.abs(p.CFrame.Z+14)<35 then
		table.insert(parts,{p.Name,p.CFrame:Inverse(),p.Size*.5})
	end
end
for _,aspect in {16/9,1,9/16,9/20} do
	table.clear(calls)
	local room=rb.Instance.new("Model")
	local actor={Humanoid={HipHeight=2},HumanoidRootPart={Size=V(2,2,1)}}
	function actor:PivotTo(cf) self.cf=cf end
	local joints={}
	for _,name in {"Neck","Waist","LeftHip","Right Knee","RightShoulder","LeftElbow"} do
		joints[{Name=name}]=F()
	end
	camera.ViewportSize=rb.Vector2.new(1080*aspect,1080)
	local seconds,shot=0,0
	local function visible(point)
		clear(parts,camera.CFrame.Position,point,.97)
		local p=camera.CFrame:PointToObjectSpace(point)
		local half=-p.Z*math.tan(math.rad(camera.FieldOfView*.5))
		assert(math.abs(p.X)<half*aspect and math.abs(p.Y)<half,tostring(shot).." "..tostring(p))
	end
	local function animate(duration,fn)
		shot+=1
		for i=0,30 do
			fn(i/30)
			local face=actor.cf*V(0,1.45,0)
			if shot~=8 then visible(face) end
			if shot==2 and i>23 then
				for _,id in {1,3,4} do visible(room.Upperclassmen["Faculty"..id].Head.CFrame.Position) end
				local count=0
				local labels={}
				for _,p in room:GetDescendants() do
					if p.Name=="Rank" and p.BillboardGui.Enabled then
						visible(p.CFrame.Position)
						local q=camera.CFrame:PointToObjectSpace(p.CFrame.Position)
						local d=540/(-q.Z*math.tan(math.rad(camera.FieldOfView*.5)))
						local size=p.BillboardGui.Size
						for _,pos in labels do
							assert(math.abs(q.X*d-pos.X)>size.X.Offset or math.abs(q.Y*d-pos.Y)>size.Y.Offset,"overlapping IQ")
						end
						table.insert(labels,V(q.X*d,q.Y*d,0))
						count+=1
					end
				end
				assert(count==4)
			end
			if shot==4 and i==30 then assert(actor.cf.LookVector.Y>.96 and face.Y>0 and face.Y<1.3) end
			if shot==10 then visible(u["Founders Court"].University.CFrame.Position) end
		end
		seconds+=duration
		return true
	end
	arrival(5100,u)(room,actor,joints,nil,{},animate,{},aspect<1,{}, {})
	assert(math.abs(seconds-35.2)<.01 and shot==10)
	assert(actor.cf.LookVector.Z<-.98 and actor.cf.Y>3)
	for _,key in {"theirIQ","promise","awake","quantum","bus","overload","arrival","honor"} do assert(calls[key]==1,key) end
	assert(calls.scuff==5)
	room:Destroy()
end
print("Arrival: four viewports, IQ labels, fall, recovery, sound cues, 35.2s")

-- Skip during any beat must terminate this callback without starting another clip.
for skip=1,10 do
	local room=rb.Instance.new("Model")
	local actor={Humanoid={HipHeight=0,RigType=rb.Enum.HumanoidRigType.R6},HumanoidRootPart={Size=V(2,2,1)},["Left Leg"]={Size=V(1,2,1)}}
	function actor:PivotTo(cf) self.cf=cf end
	local shots=0
	local disabled={}
	arrival(120000,u)(room,actor,{},nil,{},function(_,fn)
		shots+=1
		fn(.44)
		return shots<skip
	end,{},false,{},disabled)
	assert(shots==skip)
	for obj,enabled in disabled do obj.Enabled=enabled end
	room:Destroy()
end
print("R6: all ten skip points terminated without a subsequent shot")
