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
require("./blender/clear")(map,lib,art,rb)
require("./blender/exhibits")(map,lib,C,art,rb)
for _, l in map:GetDescendants() do
	if l:IsA("TextLabel") then
		l.FontFace = rb.Font.new("rbxasset://fonts/families/FredokaOne.json")
	end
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
for _, station in { "Skins", "Pets", "Mail", "Rewards", "peak", "lifetime", "r", "correct", "best" } do
	assert(map[station])
end
for _, part in lib.StudyBook:GetChildren() do
	assert(not part.CanCollide)
end
assert(map.SpawnLocation.CFrame.LookVector.Z < -0.99)
assert(map["Honor stands"] and map.Hatchery and map.Dimension)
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
	local bounds = assert(world:FindFirstChild("MapBounds"), "MapBounds missing")
	local wallCount = 0
	for _, wall in bounds:GetChildren() do
		assert(wall:IsA("BasePart") and wall.Anchored and wall.CanCollide and not wall.CanQuery and wall.Transparency >= 0.99, wall.Name)
		wallCount += 1
	end
	assert(wallCount == 10, "Unexpected MapBounds wall count: " .. wallCount)
	print("Campus descendants", #world:GetDescendants())
end
local oldBounds = map:FindFirstChild("MapBounds")
if oldBounds then oldBounds:Destroy() end
local boundsFolder = rb.Instance.new("Folder")
boundsFolder.Name = "MapBounds"
boundsFolder.Parent = map
local boundBoxes = {
	{ "PlazaWest", -102, -98, -20, 140, -48, 58 },
	{ "PlazaEast", 98, 102, -20, 140, -48, 58 },
	{ "PlazaSouth", -102, 102, -20, 140, 54, 58 },
	{ "PlazaNorthW", -102, -26, -20, 140, -48, -44 },
	{ "PlazaNorthE", 26, 102, -20, 140, -48, -44 },
	{ "RunwayWest", -30, -26, -20, 140, C.schoolZ - 6, -44 },
	{ "RunwayEast", 26, 30, -20, 140, C.schoolZ - 6, -44 },
	{ "SchoolNorth", -30, 30, -20, 140, C.schoolZ - 6, C.schoolZ + 0.5 },
	{ "PlazaRoof", -102, 102, 56, 62, -48, 58 },
	{ "RunwayRoof", -30, 30, 56, 62, C.schoolZ - 6, -44 },
}
for _, box in boundBoxes do
	local name, x1, x2, y1, y2, z1, z2 = unpack(box)
	local p = rb.Instance.new("Part")
	p.Name = name
	p.Size = rb.Vector3.new(x2 - x1, y2 - y1, z2 - z1)
	p.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (y1 + y2) * 0.5, (z1 + z2) * 0.5)
	p.Anchored = true
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.TopSurface = rb.Enum.SurfaceType.Smooth
	p.BottomSurface = rb.Enum.SurfaceType.Smooth
	p.Parent = boundsFolder
end
check(map)
local district = map["Sky Academy"]
assert(district["Meridian gate"] and district.Observatory and map.Nexus.Finish)
assert(district.Schoolyard.Locker and district.Schoolyard.Rim and district.Schoolyard.Slat)
assert(district["Science Hall"].Flask and district["Science Hall"].Hologram and district["Science Hall"].Telescope)
assert(district["Space Academy"]["Gold stage"] and district["Space Academy"]["Flying arch"])
assert(lib.Calculator.Digit and lib.Cosmos.Core)
for _, egg in C.passEggs do
	local center = map.Hatchery[egg.name].Foot.CFrame.Position
	for _,name in {"peak","r","best","lifetime","correct"} do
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
local function isFoliagePart(part)
	local nl = part.Name:lower()
	if nl == "lawn" or nl:sub(1, 2) == "h_" then
		return false
	end
	if nl == "hedge" or nl == "topiary" or nl == "flowers" or nl == "flower" or nl == "blossom" or nl == "stem" or nl == "vine" or nl == "fern" or nl == "moss" or nl == "ivy" or nl == "meadow" or nl == "turf" or nl == "foliage" or nl == "needles" then
		return true
	end
	if nl:find("grass", 1, true) or nl:find("bush", 1, true) or nl:find("shrub", 1, true) or nl:find("leaf", 1, true) or nl:find("leaves", 1, true) then
		return true
	end
	return part.Parent ~= nil and part.Parent.Name == "Gardens"
end

local function isGameplayNonSolid(part, rootMap)
	if part.Transparency >= 0.95 or part.Name == "Portal" then
		return true
	end
	local cur = part
	while cur and cur ~= rootMap do
		local cn = cur.Name
		if cn == "MapBounds" then
			return true
		end
		if cn:match("^Board%d+$") or cn:match("^Target%d+$") or cn:match("^TrainingMat%d+$") or cn:match("^Zone%d+$") or cn:match("^Symbol%d+$") or cn:match("^Gate%d+$") or cn:match("^Cash%d+$") or cn:match("^VIPCash%d+$") or cn:match("^SideWall") or cn == "VIP trim" then
			return true
		end
		if cn == "Seal" or cn == "Rose" or cn == "Paver" then
			return true
		end
		if cn == "Space Academy" then
			local pos = part.CFrame.Position
			if math.abs(pos.X) < 5 and pos.Y > 1 then
				return true
			end
		end
		cur = cur.Parent
	end
	return part.Parent == rootMap and part.Name == "SpawnLocation"
end

for _, part in map:GetDescendants() do
	if part:IsA("BasePart") then
		if isFoliagePart(part) then
			part.CanCollide = false
		elseif not isGameplayNonSolid(part, map) then
			part.CanCollide = true
		end
	end
end

for _, part in map:GetDescendants() do
	if part:IsA("BasePart") and isFoliagePart(part) then
		assert(not part.CanCollide, "Foliage should stay non-collidable: " .. part:GetFullName())
	end
end

local function applyMapStuds(placeData, rootMap, library)
	local STUD_MAPS = {
		color = "rbxassetid://88858428747955",
		normal = "rbxassetid://135182041232716",
		roughness = "rbxassetid://127889718345353",
	}
	local FLOOR_MAPS = {
		color = "rbxassetid://136831500579903",
		normal = "rbxassetid://85228158944170",
		roughness = "rbxassetid://85702299353211",
	}

	local materialService = placeData:GetService("MaterialService")
	local function makeVariants(prefix, maps, tilesByMat)
		local out = {}
		for _, spec in tilesByMat do
			local suffix, baseMat, tile = spec[1], spec[2], spec[3]
			local vName = prefix .. suffix
			local old = materialService:FindFirstChild(vName)
			if old then
				old:Destroy()
			end
			local mv = rb.Instance.new("MaterialVariant")
			mv.Name = vName
			mv.BaseMaterial = baseMat
			mv.StudsPerTile = tile
			mv.MaterialPattern = rb.Enum.MaterialPattern.Regular
			mv.ColorMap = maps.color
			mv.NormalMap = maps.normal
			mv.RoughnessMap = maps.roughness
			mv.Parent = materialService
			out[baseMat] = vName
		end
		return out
	end

	local worldVariants = makeVariants("AcademyStud", STUD_MAPS, {
		{ "Smooth", rb.Enum.Material.SmoothPlastic, 1.5 },
		{ "Plastic", rb.Enum.Material.Plastic, 1.2 },
		{ "Grass", rb.Enum.Material.Grass, 2.4 },
		{ "Slate", rb.Enum.Material.Slate, 2.4 },
		{ "Wood", rb.Enum.Material.Wood, 1.5 },
		{ "WoodPlanks", rb.Enum.Material.WoodPlanks, 1.5 },
		{ "Marble", rb.Enum.Material.Marble, 1.5 },
		{ "Concrete", rb.Enum.Material.Concrete, 1.8 },
		{ "Pavement", rb.Enum.Material.Pavement, 1.5 },
		{ "Brick", rb.Enum.Material.Brick, 1.8 },
		{ "Fabric", rb.Enum.Material.Fabric, 1.2 },
		{ "Metal", rb.Enum.Material.Metal, 1.5 },
	})

	local floorVariants = makeVariants("AcademyFloor", FLOOR_MAPS, {
		{ "Grass", rb.Enum.Material.Grass, 7.2 },
		{ "Smooth", rb.Enum.Material.SmoothPlastic, 6.0 },
		{ "Plastic", rb.Enum.Material.Plastic, 6.0 },
		{ "Pavement", rb.Enum.Material.Pavement, 6.0 },
		{ "Marble", rb.Enum.Material.Marble, 6.0 },
		{ "WoodPlanks", rb.Enum.Material.WoodPlanks, 6.0 },
		{ "Metal", rb.Enum.Material.Metal, 6.0 },
	})

	local smallVariants = makeVariants("AcademyStudSmall", STUD_MAPS, {
		{ "Smooth", rb.Enum.Material.SmoothPlastic, 0.7 },
		{ "Plastic", rb.Enum.Material.Plastic, 0.6 },
		{ "Wood", rb.Enum.Material.Wood, 0.7 },
		{ "WoodPlanks", rb.Enum.Material.WoodPlanks, 0.7 },
		{ "Marble", rb.Enum.Material.Marble, 0.7 },
		{ "Concrete", rb.Enum.Material.Concrete, 0.8 },
		{ "Pavement", rb.Enum.Material.Pavement, 0.7 },
		{ "Brick", rb.Enum.Material.Brick, 0.8 },
		{ "Fabric", rb.Enum.Material.Fabric, 0.6 },
		{ "Metal", rb.Enum.Material.Metal, 0.7 },
	})

	local floorPartNames = {
		Lawn = true,
		Meadow = true,
		Campus = true,
		Floor = true,
		Paver = true,
		Sandstone = true,
		Terrace = true,
		Apron = true,
		Baseplate = true,
		Verge = true,
		Court = true,
		["Gold stage"] = true,
		Housing = true,
	}

	local function isFloorPart(part)
		if part.Material == rb.Enum.Material.Grass then
			return true
		end
		if floorPartNames[part.Name] and part.CFrame.Position.Y <= 2.5 and math.min(part.Size.X, part.Size.Z) >= 3 then
			return true
		end
		return false
	end

	local facialParts = {
		Eye = true,
		Iris = true,
		Pupil = true,
		Mouth = true,
		Tongue = true,
		Teeth = true,
		Drip = true,
		Blush = true,
		Cheek = true,
		Smirk = true,
		Nose = true,
		Eyebrow = true,
		Eyelash = true,
		Outline = true,
	}

	local function isAvatarContainer(name)
		return name == "Honor stands"
			or name:match("^Expression%d+$") ~= nil
			or name:match("^Look%d+$") ~= nil
			or name:match("^Uniform%d+$") ~= nil
			or name:match("^Portrait%d+$") ~= nil
			or name == "MsGreen"
			or name:match("^Faculty%d+$") ~= nil
	end

	local function isSmallModelName(name)
		return name:match("^Pet%d+$") ~= nil
			or name:match("^Egg%d+$") ~= nil
			or name:match("^Capsule%d+$") ~= nil
			or name:match("^Relic%d+$") ~= nil
			or name == "StudyBook"
			or name == "Atlas"
			or name == "Calculator"
			or name == "Cosmos"
			or name == "Stamp"
			or name == "ExamPencil"
	end

	local function applyTree(container, containerKind)
		local count = 0
		for _, part in container:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end
			if part.Transparency >= 0.95 or not worldVariants[part.Material] then
				part.MaterialVariant = ""
				continue
			end
			if facialParts[part.Name] then
				part.MaterialVariant = ""
				continue
			end

			local skip = false
			local useSmall = false
			local cur = part
			while cur and cur ~= container do
				local cn = cur.Name
				if cn == "MapBounds" or cn == "EggBoardAnchors" or isAvatarContainer(cn) then
					skip = true
					break
				end
				if isSmallModelName(cn) or (containerKind == "map" and cur.Parent and cur.Parent.Name == "Hatchery" and (part.Name == "Shell" or part.Name == "Crown" or part.Name == "Base" or part.Name == "Band")) then
					useSmall = true
				end
				cur = cur.Parent
			end

			if skip then
				part.MaterialVariant = ""
			else
				local useFloor = containerKind == "map" and not useSmall and isFloorPart(part)
				local mapTable = if useFloor and floorVariants[part.Material]
					then floorVariants
					elseif useSmall and smallVariants[part.Material] then smallVariants
					else worldVariants
				part.MaterialVariant = mapTable[part.Material]
				count += 1
			end
		end
		return count
	end

	local mapCount = applyTree(rootMap, "map")
	local libCount = applyTree(library, "library")
	print("Applied Stylized Studs V2:", mapCount, "map parts +", libCount, "library parts")
end

applyMapStuds(data, map, lib)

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
