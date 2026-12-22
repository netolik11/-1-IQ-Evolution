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
-- Model the Roblox scheduler and record the requested sounds and fade levels.
local samples = {}
local env = {
	Instance = {new = function(class)
		if class == "Sound" then
			local sound = {}
			function sound:Play() table.insert(samples,self) end
			return sound
		end
		return {}
	end},
	task = {delay = function(_,fn) fn() end},
	game = {Debris = {AddItem = function() end}},
}
local U = {
	gui={Parent=true}, settings={Music=4,Sound=4},
	tween=function(obj,_,props)
		obj.peak=math.max(obj.peak or 0,props.Volume)
		obj.Volume=props.Volume
	end,
}
lua.load(client.Audio.Source, {environment=env, injectGlobals=true})()(U)
for _,name in {"study","correct","mistake","open","stamp","land","launch","cash","tap","hover","graduation","start","fail"} do
	local before = #samples
	U.cue(name)
	assert(#samples>before, name)
end
U.sound(1,true)
for _,sound in samples do
	assert(sound.peak <= .17 and sound.Volume == 0)
	assert(sound.PlaybackSpeed <= 2.2 and not sound.SoundId:find("explosion"))
end
local before = #samples
U.settings.Sound,U.settings.Music=0,0
U.sound(1)
U.sound(1,true)
assert(#samples==before)
print("15 strips, gate direction, VIP boundaries, animation anchors, teacher stride, audio cues and mute passed")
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
