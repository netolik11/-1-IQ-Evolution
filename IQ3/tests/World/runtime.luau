-- Test the same source that ships, without opening Studio or touching player data.
local rb = require("@lune/roblox")
local fs = require("@lune/fs")
local lua = require("@lune/luau")
local data = rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs = data:GetService("ReplicatedStorage")
local scene = data:GetService("Workspace")
local client = data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local server = data:GetService("ServerScriptService").Campus.World
local C = lua.load(rs.Shared.Config.Source)()
local runway = lua.load(server.Runway.Source)()
local v = rb.Vector3.new
for i = 1, 15 do
	local pos = v(0,3,C.boardZ(i)-9)
	local speed = v(0,0,-22)
	local group = "Grade"..(i+1)
	assert(runway.active(C, group, pos, speed))
	assert(not runway.active(C, "Grade"..i, pos, speed))
	assert(not runway.active(C, group, pos, -speed))
	assert(not runway.active(C, group, pos+v(0,0,-15), speed))
	assert(not runway.active(C, group, pos+v(17,0,0), speed))
	assert(not runway.active(C, group, pos-v(17,0,0), speed))
end
local map = scene.Map
local walls=0
for _,p in map.CampusEnclosure:GetChildren() do
	if p.Name=="Wall" then
		assert(p.CanCollide and p.CFrame.Y+p.Size.Y*.5>=39)
		walls+=1
	end
end
assert(walls==6 and map.CampusEnclosure.Back.Size.X>=10.6)
assert(map.PetWorks.Pet16.Body and map.PetWorks.Pet17.Body and map.PetWorks.Scanner)
for i,skin in C.skins do
	local gallery=map["Honor stands"]
	local stand=gallery:FindFirstChild(string.format("Look %02d",i)) or gallery["Look"..i]
	assert(stand["Portrait"..i].Torso and stand["Portrait"..i].Head and rs.Library["Portrait"..i].Head)
	assert(map["Look"..i].BillboardGui.TextLabel.Text:find(skin[1],1,true))
end
assert(#map.ExhibitBays:GetChildren()==30)
for _,g in map.ExhibitBays:GetChildren() do
	assert(g.Backdrop.Size.Y>=30 and g.Divider.Size.Y>=30 and g.Canopy and g.Wash.PointLight)
end
for i,row in C.zones do
	local bay=map["Study courts"][string.format("Bay %02d",i)]
	local counter=bay.Counter
	assert(bay.Station.CFrame.Y>counter.CFrame.Y+4)
	local bottom=math.huge
	for _,piece in map["Target"..i]:GetChildren() do
		local cf=piece.CFrame
		local h=math.abs(cf.RightVector.Y)*piece.Size.X+math.abs(cf.UpVector.Y)*piece.Size.Y+math.abs(cf.LookVector.Y)*piece.Size.Z
		bottom=math.min(bottom,cf.Y-h/2)
		assert(math.abs(cf.Z-row[5])>3.8)
	end
	assert(math.abs(bottom-counter.CFrame.Y-counter.Size.Y/2)<.005)
end
print("Eight supported training stations, 30 lit side bays and 15 gallery displays passed")
local sky=map["Sky Academy"]
local facade=sky.Observatory
assert(facade.University.SurfaceGui.TextLabel.Text=="SKY SCHOOL")
assert(facade.Tower and facade.ClockFace and facade.Flag)
local clouds=0
for _,p in map:GetDescendants() do
	if p.Name=="Cloud" then
		assert(p.Shape==rb.Enum.PartType.Block and not p:FindFirstChildOfClass("SpecialMesh"))
		clouds+=1
	end
	assert(p.Name~="Bleacher")
end
assert(clouds>=200)
local function boxes(groups)
	local result={}
	for _,group in groups do
		for _,p in group:GetDescendants() do
			if not p:IsA("BasePart") then continue end
			local cf=p.CFrame
			if math.abs(cf.X)<23 or cf.Z> -45 then continue end
			local function extent(axis)
				return math.abs(axis.X)*p.Size.X+math.abs(axis.Y)*p.Size.Y+math.abs(axis.Z)*p.Size.Z
			end
			local inv=cf:Inverse()
			local half=v(extent(inv.RightVector),extent(inv.UpVector),extent(inv.LookVector))*.5
			table.insert(result,{cf.Position,half,p.Name})
		end
	end
	return result
end
local newer=boxes({map.Discovery})
local scenery=boxes({sky.Schoolyard,sky["Science Hall"],sky["Space Academy"],facade})
for _,a in newer do
	for _,b in scenery do
		local delta=a[1]-b[1]
		local h=a[2]+b[2]
		assert(math.abs(delta.X)>=h.X-.015 or math.abs(delta.Z)>=h.Z-.015 or math.abs(delta.Y)>=h.Y-.015,a[3].." clips "..b[3])
	end
end
print(clouds,"cloud segments and",#newer*#scenery,"cross-layer bounds checks passed")
assert(map.Dimension.Lintel.SurfaceGui.TextLabel.Text=="UNIVERSITY")
assert(not map:FindFirstChild('Collegiate') and rs.Library.ExamPencil.PrimaryPart.Name=="Barrel")
assert(rs.Library.Classroom.Faculty1.CampusDetailVisor and rs.Library.MsGreen.Studio_Nameplate)
assert(rs.Library.MsGreen.Studio_Signature.SurfaceGui.TextLabel.Text=="GREEN")
assert(not map:FindFirstChild("Wayfinding"))
local count=0
for _,tile in map["Compass court"]:GetChildren() do
	if tile.Name=="Paver" then
		assert(tile.TopSurface==rb.Enum.SurfaceType.Smooth and tile.Material==rb.Enum.Material.SmoothPlastic)
		count+=1
	end
end
assert(count==27)
local set=rs.Library.Classroom
assert(set.Studio_Board and set.Studio_Graph and set.Studio_Notebook)
assert(set.Faculty1.Smirk and set.Faculty3.Studio_EarPanel and set.Faculty4.Studio_Specs and set.Faculty5.Studio_Hood)
local intro=client.Intro.Source
local contact=assert(intro:find("1.93*(1-u*u)",1,true))
local grade=assert(intro:find("0 / 100",1,true))
assert(grade>contact and not intro:find("0 / 100",grade+1,true))
assert(intro:find("imprint.Parent=exam.Parent",grade,true))
print("Classroom props, four pupils, grade sequence and 27 matte pavers passed")
for _,p in map:GetDescendants() do
	assert(p.Name~="Pine" and p.Name~="Cedar" and p.Name~="Needles")
	assert(not (p.Name=="Band" and p.Parent.Name=="Sky harbour"))
end
for _, hatch in map.Hatchery:GetChildren() do
	assert(hatch.Band and hatch.Foot)
	local facets={}
	for _,p in hatch:GetChildren() do
		if p.Name=="Base" or p.Name=="Crown" then
			local k=p.Name..tostring(p.CFrame)..tostring(p.Size)
			assert(not facets[k],hatch.Name)
			facets[k]=true
		end
	end
end
for i = 9,14 do assert(not map:FindFirstChild("Zone"..i) and not map:FindFirstChild("Target"..i)) end
assert(not map:FindFirstChild("Core"))
for i in C.boards do assert(map["VIPCash"..i].SurfaceGui.TextLabel.Text == "VIP") end
for i = 1, 8 do assert(map["Target"..i]) end
for i = 1, 6 do assert(map["Symbol"..i].BillboardGui) end
assert(map.Dimension.Portal and not map:FindFirstChild("Rebirth"))
for _,gate in {map.Dimension,map.Nexus.Return,map.Nexus.Finish} do
	assert(not gate.Portal.CanCollide and gate.Portal.ProximityPrompt)
end
assert(C.allowed(1,2000,4,24) and not C.allowed(1,2040,4,24))
local room = rs.Library.Classroom
local teacher = rs.Library.MsGreen
for _,side in {"L","R"} do
	for _,part in {"Cuff","Palm","Forearm","Sleeve"} do assert(teacher[side..part]) end
end
-- During the walk, even the leading shoe at peak stride clears the desk.
for _,p in teacher:GetChildren() do
	local relative = p.CFrame.Position - teacher.Jacket.CFrame.Position
	local front = -5.21 + relative.Z + p.Size.Z/2 + .24
	if p.CFrame.Position.Y < 4 then assert(front < -3.3, p.Name) end
end
assert(room.Desktop and rs.Library.Stamp.Rubber)
-- Exercise all procedural poses and ensure they return to the rest frame exactly.
rb.implementMethod("Model","GetPivot", function(model) return model.PrimaryPart.CFrame end)
local motion = lua.load(client.Motion.Source,{environment=rb,injectGlobals=true})()
for i=1,17 do
	local m = rs.Library["Pet"..i]:Clone()
	local start = {}
	for _,p in m:GetChildren() do start[p]=p.CFrame end
	local pose = assert(motion.bind(m))
	pose(.25,1,false)
	local moved = 0
	for p,cf in start do
		if (p.CFrame.Position-cf.Position).Magnitude>.001 then moved+=1 end
	end
	assert(moved>0, m.Name)
	pose(.25,1,true)
	for p,cf in start do
		assert((p.CFrame.Position-cf.Position).Magnitude<.001,m.Name)
	end
end
for i=1,5 do
	local egg = rs.Library["Egg"..i]:Clone()
	local y = egg.Crown.CFrame.Position.Y
	motion.egg(egg)(.93,true)
	assert(egg.Crown.CFrame.Position.Y>y+.24,egg.Name)
end
-- Drive the mixer with a test scheduler. Simulate a failed first track and zone changes.
local samples,decks,services = {},{},{}
local root = {Position=v(0,3,0)}
local player = {Character={FindFirstChild=function() return root end}}
local clock
local function sound()
	local s={IsLoaded=true,TimePosition=0,IsPlaying=false}
	function s:Clone() return table.clone(self) end
	function s:Play()
		self.IsPlaying=true
		if self.Looped then decks[self.Name]=self
		else self.peak=self.Volume table.insert(samples,self) end
	end
	function s:Pause() self.IsPlaying=false end
	function s:Destroy() self.Parent=nil end
	return s
end
local env = {
	Instance={new=sound},
	game={GetService=function() return services end,Players={LocalPlayer=player},Debris={AddItem=function() end}},
	task={
		delay=function(_,f) f() end,
		wait=coroutine.yield,
		spawn=function(f)
			local co=coroutine.create(f)
			assert(coroutine.resume(co))
			if coroutine.status(co)=="suspended" then clock=co end
		end,
	},
}
function services:PreloadAsync(list)
	for _,s in list do if s.Name=="Institute score 1" then s.IsLoaded=false end end
end
local U={gui={Parent=true},settings={Sound=4,Music=4},tween=function(s,_,props) s.Volume=props.Volume end}
lua.load(client.Audio.Source,{environment=env,injectGlobals=true})()(U)
assert(decks["Institute score 2"].IsPlaying)
-- A delayed voice must be discarded at the cut even if it never loaded.
local function testCut()
	local line,late,wind=sound(),sound(),sound()
	local screen={GetChildren=function() return {line,late,wind} end}
	for _,voice in screen:GetChildren() do
		voice.Volume=.6
		voice.Parent=screen
		function voice:IsA(name) return name=="Sound" end
		function voice:GetAttribute(name) return self[name] end
		function voice:SetAttribute(name,value) self[name]=value end
		function voice:Stop() self.IsPlaying=false end
	end
	line.IsPlaying=true
	late.IsLoaded=false
	wind.IsPlaying=true
	local carry={[wind]=true}
	U.mixShot(screen,.06,carry)
	assert(math.abs(line.Volume-.3)<.001 and wind.Volume==.6)
	U.mixShot(screen,0,carry)
	assert(not line.IsPlaying and not line.Parent and not late.Parent)
	assert(wind.Parent==screen and wind.IsPlaying)
	U.mixShot(screen,0,{})
	assert(not wind.IsPlaying and not wind.Parent)
end
testCut()
root.Position=v(0,3,-398)
for i=1,45 do assert(coroutine.resume(clock)) end
assert(decks["Institute score 3"].Volume>.35 and not decks["Institute score 2"].IsPlaying)
U.inCinema=true
U.silenceScore()
for i=1,20 do
	assert(coroutine.resume(clock))
	for _,s in decks do assert(not s.IsPlaying and s.Volume==0) end
end
U.inCinema=false
for i=1,45 do assert(coroutine.resume(clock)) end
assert(decks["Institute score 3"].IsPlaying and decks["Institute score 3"].Volume>.35)
print("University, campus silhouettes, classmate, pencil, cinema mute and music restore passed")
for _,name in {"study","correct","mistake","open","stamp","land","launch","cash","tap","hover","graduation","start","fail","flick","hatch"} do
	local before=#samples
	U.cue(name)
	assert(#samples>before,name)
end
local unique = {}
for _,s in samples do
	assert(s.SoundId:match("^rbxassetid://%d+$") and s.peak<=.32 and s.Volume==0)
	unique[s.SoundId]=true
end
local count=0
for _ in unique do count+=1 end
assert(count>=8)
local before=#samples
U.settings.Sound,U.settings.Music=0,0
U.sound(1)
assert(coroutine.resume(clock))
assert(#samples==before and decks["Institute score 3"].Volume==0)
print("Route, clearance, 17 pet rigs, five opening shells, music fallback, crossfade, 15 cues and mute passed")
-- Exercise local zone appearance against the actual place.
rb.implementMethod("Instance","WaitForChild",function(self,name)
	return assert(self:FindFirstChild(name),name)
end)
local envTraining = {}
for key,value in rb do envTraining[key] = value end
local original = {}
for i,v in C.zones do
	local mat = map["TrainingMat"..i]
	original[i] = {mat.Color,mat.Size,map["Zone"..i].Color}
end
local update = lua.load(client.Training.Source,{environment=envTraining,injectGlobals=true})()(map,C)
for _,level in {0,1,3,5,7,16,0} do
	local d={r=level,access=if level==16 then {Computer=true,Library=true,Archive=true} else {}}
	update(d)
	for i,v in C.zones do
		local mat,pad = map["TrainingMat"..i],map["Zone"..i]
		local locked = not C.canTrain(d,i)
		assert(map["Target"..i].Highlight.Enabled == locked)
		local sign=map["Study courts"][string.format("Bay %02d",i)].Station.SurfaceGui
		assert(sign.Enabled~=locked and pad.BillboardGui.Enabled)
		assert(pad.BillboardGui.AccessIcon.Visible==locked)
		assert(pad.BillboardGui.IQMultiplier.Text=="×"..v[3].." IQ")
		assert(pad.BillboardGui.TextLabel.Text==(if v[6] then "" else tostring(v[2])))
		local source=rs.Library["Source"..i]
		assert(source.PrimaryPart and source:FindFirstChild(if i==8 then "Key" elseif i==6 then "Selector" else "Leaf"))
		if locked then
			assert(mat.Color.R < 0.04 and pad.Color.R == 1 and pad.Size.Y - mat.Size.Y < 0.25)
		else
			assert(mat.Color == original[i][1] and mat.Size == original[i][2] and pad.Color == original[i][3])
		end
	end
end
print("Training lock, outline and original colors passed")
