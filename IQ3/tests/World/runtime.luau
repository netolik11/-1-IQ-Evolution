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
for _, hatch in map.Hatchery:GetChildren() do
	assert(hatch.Band and hatch.Foot)
end
for i = 9,14 do assert(not map:FindFirstChild("Zone"..i) and not map:FindFirstChild("Target"..i)) end
assert(not map:FindFirstChild("Core"))
for i in C.boards do assert(map["VIPCash"..i].SurfaceGui.TextLabel.Text == "VIP") end
for i = 1, 8 do assert(map["Target"..i]) end
for i = 1, 6 do assert(map["Symbol"..i].BillboardGui) end
assert(map["Graduation arch"].Portal)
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
root.Position=v(0,3,-398)
for i=1,45 do assert(coroutine.resume(clock)) end
assert(decks["Institute score 3"].Volume>.35 and not decks["Institute score 2"].IsPlaying)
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
for _,level in {0,1,2,3,5,7,10,15,0} do
	update(level)
	for i,v in C.zones do
		local mat,pad = map["TrainingMat"..i],map["Zone"..i]
		local locked = level < v[2]
		assert(map["Target"..i].Highlight.Enabled == locked)
		assert((pad.BillboardGui.TextLabel.Text:find("LOCKED") ~= nil) == locked)
		if locked then
			assert(mat.Color.R < 0.04 and pad.Color.R == 1 and pad.Size.Y - mat.Size.Y < 0.25)
		else
			assert(mat.Color == original[i][1] and mat.Size == original[i][2] and pad.Color == original[i][3])
		end
	end
end
print("Training lock, outline and original colors passed")
