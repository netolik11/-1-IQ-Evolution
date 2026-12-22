local fs = require("@lune/fs")
local rb = require("@lune/roblox")
local lua = require("@lune/luau")
local data = rb.deserializePlace(fs.readFile("base.rbxlx"))
local env = { game = data, workspace = data:GetService("Workspace") }
local lighting = data:GetService("Lighting")
lighting.Technology = rb.Enum.Technology.Future
lighting.LightingStyle = rb.Enum.LightingStyle.Realistic
lighting.GlobalShadows = true
lighting.Brightness = 2.52
lighting.ShadowSoftness = .53
lighting.TimeOfDay = "15:00:00"
lighting.ExposureCompensation = -.09
for k, v in rb do
	env[k] = v
end
local function module(path)
	return lua.load(fs.readFile("src/" .. path .. ".luau"), { environment = env, injectGlobals = true })()
end
local C = module("Shared/Config")
local map = env.workspace.Map
local lib = data:GetService("ReplicatedStorage").Library
rb.implementMethod("Instance", "WaitForChild", function(obj, key)
	return assert(obj:FindFirstChild(key), key)
end)
local art = module("Shared/Assets/Art")
require("./blender/expansion")(map, C, art, rb)
require("./blender/collection")(map, lib, art, rb)
require("./blender/studs")(map, C, art, rb)
for i in C.zones do
	local pad = map["Zone"..i]
	for _, part in map:GetChildren() do
		if part.Name == "Mat" and (part.CFrame.Position - pad.CFrame.Position).Magnitude < 0.2 then
			part.Name = "TrainingMat"..i
		end
	end
	assert(map["TrainingMat"..i])
end
if table.find(require("@lune/process").args, "export-map") then
	fs.writeFile("assets/Map.rbxm", rb.serializeModel({map}))
	fs.writeFile("assets/Library.rbxm", rb.serializeModel({lib}))
end
for i = 1, 7 do
	assert(lib["Expression"..i].PrimaryPart.Name=="Head")
end
assert(lib.Expression1.Drip and lib.Expression6.Bridge and lib.Expression7.Teeth)
for i,skin in C.skins do
	assert(map["Look"..i].BillboardGui.TextLabel.Text:find(skin[1],1,true),skin[1])
end
assert(lib.StudyBook.PrimaryPart.Name == "Spine")
assert(lib.MsGreen.PrimaryPart.Name == "Jacket")
for i = 1, 17 do
	assert(lib["Pet" .. i].PrimaryPart)
end
for i = 1, 15 do
	assert(lib["Look" .. i].Torso and map["Look" .. i])
end
for i = 1, 3 do
	assert(lib["Egg" .. i].Shell and map["Egg" .. i])
end
assert(lib.Classroom.Faculty1.Arm and lib.Atlas.Pages)
for i = 2, 15 do
	assert(lib["Uniform" .. i].Jacket)
end
for _, station in { "Skins", "Pets", "Rebirth", "Mail", "Rewards", "peak", "lifetime", "r", "correct", "best" } do
	assert(map[station])
end
for _, part in lib.StudyBook:GetChildren() do
	assert(not part.CanCollide)
end
assert(map.SpawnLocation.CFrame.LookVector.Z < -0.99)
assert(map["Honor stands"] and map.Hatchery and map["Graduation arch"])
local function check(world)
	assert(world.MsGreen.Head and world.MsGreen.Jacket and world.MsGreen.Bridge)
	for _, side in { -1, 1 } do
		local wall = world["SideWall" .. side]
		assert(wall.CanCollide and wall.Size.Y >= 24)
	end
	for i in C.boards do
		local gate = world["Gate" .. i]
		local pad = world["Cash" .. i]
		local x, z = C.pad(i)
		assert(gate.CanCollide and gate.Size.X >= 52 and gate.Size.Y >= 24)
		assert(pad.CanCollide and (pad.CFrame.Position - rb.Vector3.new(x, 0.26, z)).Magnitude < 0.01)
		assert(math.abs(gate.CFrame.Position.Z - C.boardZ(i)) < 0.01)
		for _, delta in { -2, 2 } do
			local t = (C.boardZ(i) + delta - C.schoolZ - 1) / (4 - C.schoolZ - 1)
			assert(C.flightHeight(t, 2) > gate.CFrame.Position.Y + gate.Size.Y / 2 + 3, "Flight clearance " .. i)
		end
		assert(world["Board" .. i].Face.SurfaceGui.TextLabel.Text ~= "")
	end
	for i in C.zones do
		local p = world["Zone" .. i].CFrame.Position
		assert(C.zone(p.X, 3, p.Z) == i and world["Target" .. i])
	end
	for i in C.boards do
		local x,z = C.vipPad(i)
		local p = world["VIPCash"..i]
		assert((p.CFrame.Position - rb.Vector3.new(x,0.26,z)).Magnitude < 0.01 and p.CanCollide)
	end
	for i = 9,14 do
		assert(not world:FindFirstChild("Zone"..i) and not world:FindFirstChild("Target"..i))
	end
	for i = 11,15 do assert(world["Look"..i] and world["Honor stands"]["Look"..i]) end
	for _,egg in C.passEggs do assert(world[egg.key] and world.Hatchery[egg.name]) end
	assert(world:FindFirstChildOfClass("SpawnLocation"))
	assert((world.SpawnLocation.CFrame.Position - rb.Vector3.new(0, 0.18, 4)).Magnitude < 0.01)
	local center = world.SpawnLocation.CFrame.Position
	assert(world["Compass court"].Seal)
	assert((world["Compass court"].Seal.CFrame.Position - center).Magnitude < 0.11)
	print("Campus descendants", #world:GetDescendants())
end
check(map)
local district = map["Sky Academy"]
assert(district["Meridian gate"] and district.Observatory and district["Hall of scholars"])
assert(district.Schoolyard.Locker and district.Schoolyard.Rim and district.Schoolyard.Slat)
assert(district["Science Hall"].Flask and district["Science Hall"].Hologram and district["Science Hall"].Telescope)
assert(district["Space Academy"]["Gold stage"] and district["Space Academy"]["Flying arch"])
assert(lib.Calculator.Digit and lib.Cosmos.Core)
for _, egg in C.passEggs do
	local center = map.Hatchery[egg.name].Foot.CFrame.Position
	for _,name in {"Rebirth","peak","r","best","lifetime","correct"} do
		local point = map[name].CFrame.Position
		assert(math.abs(center.Z-point.Z)>7 or math.abs(center.X-point.X)>12, name)
	end
end
for _,piece in district["Space Academy"]:GetChildren() do
	local p = piece.CFrame.Position
	if math.abs(p.X)<5 and p.Y>1 then
		local t = (p.Z-C.schoolZ-1)/(4-C.schoolZ-1)
		assert(C.flightHeight(t,2)>p.Y+piece.Size.Y/2+3, piece.Name)
	end
end
for _, part in district:GetDescendants() do
	if part:IsA("BasePart") then
		assert(not part.CanCollide or part.Name == "Garden wall", part.Name)
	end
end
for _, l in map:GetDescendants() do
	if l:IsA("TextLabel") then
		l.FontFace = rb.Font.new("rbxasset://fonts/families/FredokaOne.json")
	end
end
local out = rb.serializePlace(data)
check(rb.deserializePlace(out):GetService("Workspace").Map)
fs.writeFile("../IQ-Escape-Campus.rbxl", out)
local checkData = rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local client = checkData:GetService("StarterPlayer").StarterPlayerScripts.Campus
local server = checkData:GetService("ServerScriptService").Campus
local shared = checkData:GetService("ReplicatedStorage").Shared
assert(not client.Bootstrap.Disabled and not server.Bootstrap.Disabled)
local function verifySources(path, folder)
	for _, file in fs.readDir(path) do
		local fullPath = path .. "/" .. file
		if fs.isDir(fullPath) then
			verifySources(fullPath, assert(folder:FindFirstChild(file), fullPath))
		elseif file:match("%.luau$") then
			local obj = assert(folder:FindFirstChild(file:match("^[^.]+")), fullPath)
			assert(obj.Source == fs.readFile(fullPath), fullPath)
		end
	end
end
for path, folder in { Client = client, Server = server, Shared = shared } do
	verifySources("src/" .. path, folder)
end
print("Embedded sources verified")
