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
for i in C.courts do assert(map["Target"..i].Heart) end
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
