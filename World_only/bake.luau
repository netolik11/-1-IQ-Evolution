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

for _, fxName in { "_AcademyAtmosphere", "_AcademyBloom", "_AcademyColor", "_AcademySunRays" } do
	local oldFx = lighting:FindFirstChild(fxName)
	if oldFx then
		oldFx:Destroy()
	end
end
local atmo = rb.Instance.new("Atmosphere")
atmo.Name = "_AcademyAtmosphere"
atmo.Density = 0.22
atmo.Offset = 0.15
atmo.Color = rb.Color3.fromHex("B9DCFF")
atmo.Decay = rb.Color3.fromHex("8AB8F0")
atmo.Glare = 0.12
atmo.Haze = 1.25
atmo.Parent = lighting

local bloom = rb.Instance.new("BloomEffect")
bloom.Name = "_AcademyBloom"
bloom.Intensity = 0.42
bloom.Size = 20
bloom.Threshold = 1.15
bloom.Parent = lighting

local cc = rb.Instance.new("ColorCorrectionEffect")
cc.Name = "_AcademyColor"
cc.Brightness = 0.02
cc.Contrast = 0.08
cc.Saturation = 0.14
cc.Parent = lighting

local sunRays = rb.Instance.new("SunRaysEffect")
sunRays.Name = "_AcademySunRays"
sunRays.Intensity = 0.08
sunRays.Spread = 0.55
sunRays.Parent = lighting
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
if map.Hatchery:FindFirstChild("Genius") then map.Hatchery.Genius:Destroy() end
if map:FindFirstChild("Egg3") then map.Egg3:Destroy() end
require("./blender/studySources")(map,lib,C,art,rb)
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
for i = 1, #C.eggs do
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
		if cn == "MapBounds" or cn=="Discovery" or cn=="ExhibitBays" or cn=="Campus workshops" or cn=="CampusEnclosure" or cn == "ShowcasePet" or part.Name:match("^Final_") or part.Name=="Frame" then
			return true
		end
		if cn:match("^Board%d+$") or cn:match("^Target%d+$") or cn:match("^TrainingMat%d+$") or cn:match("^Zone%d+$") or cn:match("^Symbol%d+$") or cn:match("^Gate%d+$") or cn:match("^Cash%d+$") or cn:match("^VIPCash%d+$") or cn:match("^SideWall") or cn == "VIP trim" then
			return true
		end
		if cn == "Seal" or cn == "Rose" then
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

local function elevateSidewalks(rootMap)
	local function setSpanY(part, botY, topY)
		local cf = part.CFrame
		local rot = cf - cf.Position
		local pos = cf.Position
		part.Size = rb.Vector3.new(part.Size.X, topY - botY, part.Size.Z)
		part.CFrame = rb.CFrame.new(pos.X, (botY + topY) * 0.5, pos.Z) * rot
	end

	local PAVER_BOT, PAVER_TOP = -0.06, 0.22
	local CURB_BOT, CURB_TOP = -0.06, 0.40
	local CURB_W = 0.75
	local DELTA_N = PAVER_TOP - 0.096

	local court = rootMap:FindFirstChild("Compass court")
	if court then
		local northSand, southSand, crossSand
		for _, child in court:GetChildren() do
			if child:IsA("BasePart") then
				if child.Name == "Paver" then
					setSpanY(child, PAVER_BOT, PAVER_TOP)
				elseif child.Name == "Next" then
					child.CFrame += rb.Vector3.new(0, DELTA_N, 0)
				elseif child.Name == "Sandstone" then
					local pos = child.CFrame.Position
					if child.Size.X > 100 then
						crossSand = child
					elseif pos.Z < 0 and child.Size.Z > 30 then
						northSand = child
					elseif pos.Z > 10 and child.Size.Z > 30 then
						southSand = child
					end
				end
			end
		end

		local function addCurb(template, x1, x2, z1, z2)
			local c = template:Clone()
			c.Size = rb.Vector3.new(x2 - x1, CURB_TOP - CURB_BOT, z2 - z1)
			c.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (CURB_BOT + CURB_TOP) * 0.5, (z1 + z2) * 0.5)
			c.Parent = court
			return c
		end

		-- Keep base strips flat below the inner pavers so joints stay dark,
		-- and place raised curbs along the outer left/right edges of all 4 branches.
		if northSand then
			local sampleNS
			for _, child in court:GetChildren() do
				if child:IsA("BasePart") and child.Name == "Paver" and child.Size.Z <= 10 then
					sampleNS = child
					break
				end
			end
			northSand.Size = rb.Vector3.new(15.6, 0.09, 39.8)
			northSand.CFrame = rb.CFrame.new(0, 0.01, -28.0)
			-- Split north curbs at the west/east station walkway junctions
			addCurb(northSand, -8.50, -8.50 + CURB_W, -47.9, -26.40)
			addCurb(northSand, -8.50, -8.50 + CURB_W, -22.60, -8.1)
			addCurb(northSand, 8.50 - CURB_W, 8.50, -47.9, -23.60)
			addCurb(northSand, 8.50 - CURB_W, 8.50, -19.80, -8.1)

			if sampleNS then
				local function addWalk(x1, x2, z1, z2)
					local t = sampleNS:Clone()
					t.Name = "WalkTile"
					t.Size = rb.Vector3.new(x2 - x1, PAVER_TOP - PAVER_BOT, z2 - z1)
					t.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (PAVER_BOT + PAVER_TOP) * 0.5, (z1 + z2) * 0.5)
					t.Parent = court
				end
				local function addSeam(x1, x2, z1, z2)
					local s = northSand:Clone()
					s.Size = rb.Vector3.new(x2 - x1, 0.09, z2 - z1)
					s.CFrame = rb.CFrame.new((x1 + x2) * 0.5, 0.01, (z1 + z2) * 0.5)
					s.Parent = court
				end
				local function addAlleyCurb(x1, x2, z1, z2)
					local c = northSand:Clone()
					c.Size = rb.Vector3.new(x2 - x1, 0.36 - CURB_BOT, z2 - z1)
					c.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (CURB_BOT + 0.36) * 0.5, (z1 + z2) * 0.5)
					c.Parent = court
				end

				-- West connector alley (-53.0 to main sidewalk at -7.80, Z=-26.40..-22.60) + QuestKiosk & RewardChest spurs
				addSeam(-53.0, -7.80, -26.40, -22.60)
				addSeam(-52.90, -49.10, -30.60, -26.40)
				addSeam(-40.90, -37.10, -28.00, -26.40)
				for _, xr in { { -53.00, -45.60 }, { -45.42, -38.00 }, { -37.82, -30.40 }, { -30.22, -22.80 }, { -22.62, -15.20 }, { -15.02, -7.98 } } do
					addWalk(xr[1], xr[2], -26.40, -22.60)
				end
				addWalk(-52.90, -49.10, -30.60, -26.58)
				addWalk(-40.90, -37.10, -28.00, -26.58)
				addAlleyCurb(-53.55, -7.75, -22.60, -22.05)
				addAlleyCurb(-49.10, -40.90, -26.95, -26.40)
				addAlleyCurb(-37.10, -7.75, -26.95, -26.40)
				addAlleyCurb(-53.55, -53.00, -30.60, -22.60)
				addAlleyCurb(-49.10, -48.55, -30.60, -26.95)
				addAlleyCurb(-41.45, -40.90, -28.00, -26.95)
				addAlleyCurb(-37.10, -36.55, -28.00, -26.95)

				-- East connector alley (main sidewalk +7.80 to +36.40, Z=-23.60..-19.80) + Dimension & PetWorks spurs
				addSeam(7.80, 36.40, -23.60, -19.80)
				addSeam(19.10, 22.90, -25.90, -23.60)
				addSeam(32.60, 36.40, -28.00, -23.60)
				for _, xr in { { 7.98, 15.00 }, { 15.18, 22.20 }, { 22.38, 29.40 }, { 29.58, 36.40 } } do
					addWalk(xr[1], xr[2], -23.60, -19.80)
				end
				addWalk(19.10, 22.90, -25.90, -23.78)
				addWalk(32.60, 36.40, -28.00, -23.78)
				addAlleyCurb(7.75, 36.95, -19.80, -19.25)
				addAlleyCurb(7.75, 19.10, -24.15, -23.60)
				addAlleyCurb(22.90, 32.60, -24.15, -23.60)
				addAlleyCurb(18.55, 19.10, -25.90, -24.15)
				addAlleyCurb(22.90, 23.45, -25.90, -24.15)
				addAlleyCurb(32.05, 32.60, -28.00, -24.15)
				addAlleyCurb(36.40, 36.95, -28.00, -19.80)
			end
		end
		if southSand then
			local samplePaverNS
			for _, child in court:GetChildren() do
				if child:IsA("BasePart") and child.Name == "Paver" and child.Size.Z <= 10 then
					samplePaverNS = child
					break
				end
			end
			southSand.Size = rb.Vector3.new(15.6, 0.09, 16.0)
			southSand.CFrame = rb.CFrame.new(0, 0.01, 24.0)
			addCurb(southSand, -8.50, -8.50 + CURB_W, 16.1, 32.09)
			addCurb(southSand, 8.50 - CURB_W, 8.50, 16.1, 32.09)

			-- Tiled plaza platform under the 3 main Hatchery eggs (School / Smart / Genius)
			if samplePaverNS then
				local baseMat = samplePaverNS
				local function addTile(x1, x2, z1, z2)
					local t = baseMat:Clone()
					t.Name = "WalkTile"
					t.Size = rb.Vector3.new(x2 - x1, PAVER_TOP - PAVER_BOT, z2 - z1)
					t.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (PAVER_BOT + PAVER_TOP) * 0.5, (z1 + z2) * 0.5)
					t.Parent = court
				end
				-- Seam pad below tiles so 0.18 joints match the dark border
				local cPad = southSand:Clone()
				cPad.Size = rb.Vector3.new(47.6, 0.09, 16.01)
				cPad.CFrame = rb.CFrame.new(0, 0.01, 39.905)
				cPad.Parent = court

				-- Flanking tiles aligned with Paver rows Z=36 and Z=44
				for _, zr in { { 32.09, 39.91 }, { 40.09, 47.91 } } do
					for _, xr in { { 7.98, 15.80 }, { 15.98, 23.80 } } do
						addTile(xr[1], xr[2], zr[1], zr[2])
						addTile(-xr[2], -xr[1], zr[1], zr[2])
					end
				end

				-- Outer perimeter curbs (higher than inner tiles, matching main sidewalks)
				addCurb(southSand, -90.55, -7.75, 31.34, 32.09)
				addCurb(southSand, 7.75, 24.55, 31.34, 32.09)
				addCurb(southSand, -24.55, -23.80, 35.69, 48.66)
				addCurb(southSand, 23.80, 24.55, 31.34, 48.66)
				addCurb(southSand, -24.55, 24.55, 47.91, 48.66)

				-- Southwest promenade from 3-egg platform (-23.80) past Solar (-43) to School records (-90)
				local function addSWWalk(x1, x2, z1, z2)
					local t = baseMat:Clone()
					t.Name = "WalkTile"
					t.Size = rb.Vector3.new(x2 - x1, PAVER_TOP - PAVER_BOT, z2 - z1)
					t.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (PAVER_BOT + PAVER_TOP) * 0.5, (z1 + z2) * 0.5)
					t.Parent = court
				end
				local function addSWPad(x1, x2, z1, z2)
					local s = southSand:Clone()
					s.Size = rb.Vector3.new(x2 - x1, 0.09, z2 - z1)
					s.CFrame = rb.CFrame.new((x1 + x2) * 0.5, 0.01, (z1 + z2) * 0.5)
					s.Parent = court
				end
				local function addSWCurb(x1, x2, z1, z2)
					local c = southSand:Clone()
					c.Size = rb.Vector3.new(x2 - x1, 0.36 - CURB_BOT, z2 - z1)
					c.CFrame = rb.CFrame.new((x1 + x2) * 0.5, (CURB_BOT + 0.36) * 0.5, (z1 + z2) * 0.5)
					c.Parent = court
				end

				addSWPad(-90.00, -23.80, 32.09, 35.69)
				for _, xr in {
					{ -31.80, -23.98 },
					{ -39.80, -31.98 },
					{ -47.80, -39.98 },
					{ -55.80, -47.98 },
					{ -63.80, -55.98 },
					{ -71.80, -63.98 },
					{ -79.80, -71.98 },
					{ -90.00, -79.98 },
				} do
					addSWWalk(xr[1], xr[2], 32.09, 35.69)
				end
				-- Spurs south to Solar & School records (r, lifetime, peak)
				addSWPad(-45.20, -40.80, 35.69, 36.50)
				addSWWalk(-45.20, -40.80, 35.69, 36.50)
				for _, sx in { -60.4, -74.2, -87.9 } do
					addSWPad(sx - 2.1, sx + 2.1, 35.69, 49.00)
					addSWWalk(sx - 2.1, sx + 2.1, 35.69, 49.00)
					addSWCurb(sx - 2.65, sx - 2.1, 36.24, 49.00)
					addSWCurb(sx + 2.1, sx + 2.65, 36.24, 49.00)
				end
				addSWCurb(-40.80, -24.55, 35.69, 36.24)
				addSWCurb(-58.30, -45.20, 35.69, 36.24)
				addSWCurb(-72.10, -62.50, 35.69, 36.24)
				addSWCurb(-85.80, -76.30, 35.69, 36.24)
				addSWCurb(-90.55, -90.00, 32.09, 49.00)
			end
		end
		if crossSand then
			local samplePaver
			for _, child in court:GetChildren() do
				if child:IsA("BasePart") and child.Name == "Paver" and child.Size.Z > 10 then
					samplePaver = child
					break
				end
			end
			if samplePaver then
				for _, span in { { -91.91, -84.09 }, { -98.00, -92.09 } } do
					local t = samplePaver:Clone()
					t.Name = "WalkTile"
					t.Size = rb.Vector3.new(span[2] - span[1], PAVER_TOP - PAVER_BOT, samplePaver.Size.Z)
					t.CFrame = rb.CFrame.new((span[1] + span[2]) * 0.5, (PAVER_BOT + PAVER_TOP) * 0.5, 4.0)
					t.Parent = court
				end
			end
			crossSand.Size = rb.Vector3.new(182.0, 0.09, 14.6)
			crossSand.CFrame = rb.CFrame.new(-7.0, 0.01, 4.0)
			addCurb(crossSand, -98.0, -12.1, -4.00, -4.00 + CURB_W)
			addCurb(crossSand, -98.0, -12.1, 12.00 - CURB_W, 12.00)
			addCurb(crossSand, 12.1, 84.0, -4.00, -4.00 + CURB_W)
			addCurb(crossSand, 12.1, 84.0, 12.00 - CURB_W, 12.00)
		end
	end

	local workshops = rootMap:FindFirstChild("Campus workshops")
	if workshops then
		local compassWalk = workshops:FindFirstChild("Compass walk")
		if compassWalk then
			for _, p in compassWalk:GetChildren() do
				if p:IsA("BasePart") and (p.Name == "Baseplate" or p.Name == "Lane" or p.Name == "Peg") then
					p.CFrame += rb.Vector3.new(0, DELTA_N, 0)
				end
			end
		end
		for _, wName in { "Varsity", "Library walk", "Reactor", "Sky bridge", "Orbital dock" } do
			local w = workshops:FindFirstChild(wName)
			if w then
				for _, p in w:GetChildren() do
					if p:IsA("BasePart") then
						if p.Name == "Baseplate" and p.Size.Z > 20 then
							setSpanY(p, 0.04, 0.34)
						elseif p.Name == "Race stripe" then
							p.CFrame += rb.Vector3.new(0, 0.14, 0)
						end
					end
				end
			end
		end
	end

	local services = rootMap:FindFirstChild("Student services")
	if services then
		for _, p in services:GetChildren() do
			if p:IsA("BasePart") and p.Name == "Path" then
				p:Destroy()
			end
		end
	end
end

local function upgradeServiceModels(rootMap)
	local services = rootMap:FindFirstChild("Student services")
	if not services then
		return
	end
	for _, p in services:GetChildren() do
		if p:IsA("BasePart") and p.CFrame.Position.X < -15 and p.Name ~= "Path" then
			p:Destroy()
		elseif p:IsA("Model") and (p.Name == "RewardChest" or p.Name == "QuestKiosk") then
			p:Destroy()
		end
	end

	local function makePart(parent, name, size, cf, hex, mat, shape)
		local part = rb.Instance.new("Part")
		part.Name = name
		part.Anchored = true
		part.CanCollide = true
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = true
		part.Shape = shape or rb.Enum.PartType.Block
		part.Material = mat or rb.Enum.Material.SmoothPlastic
		part.Color = rb.Color3.fromHex(hex)
		part.TopSurface = rb.Enum.SurfaceType.Smooth
		part.BottomSurface = rb.Enum.SurfaceType.Smooth
		part.Size = size
		part.CFrame = cf
		part.Parent = parent
		return part
	end

	local V, CF = rb.Vector3.new, rb.CFrame.new
	local R = rb.CFrame.Angles
	local CYL = rb.Enum.PartType.Cylinder
	local NEON = rb.Enum.Material.Neon
	local WOOD = rb.Enum.Material.WoodPlanks

	-- 1) RewardChest at (-39, 0, -35), facing +Z
	local chestM = rb.Instance.new("Model")
	chestM.Name = "RewardChest"
	chestM.Parent = services
	local cx, cz = -39, -35
	makePart(chestM, "Dais", V(0.32, 14.2, 14.2), CF(cx, 0.16, cz) * R(0, 0, math.rad(90)), "1E2E52", nil, CYL)
	makePart(chestM, "Rim", V(0.10, 13.3, 13.3), CF(cx, 0.34, cz) * R(0, 0, math.rad(90)), "FFBD38", NEON, CYL)
	makePart(chestM, "Mat", V(0.08, 12.2, 12.2), CF(cx, 0.36, cz) * R(0, 0, math.rad(90)), "294270", nil, CYL)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			makePart(chestM, "Foot", V(1.25, 0.72, 1.25), CF(cx + sx * 4.05, 0.72, cz + sz * 2.45), "FFBD38")
		end
	end
	makePart(chestM, "ChestLower", V(8.4, 1.0, 5.2), CF(cx, 1.35, cz), "9C2D30", WOOD)
	makePart(chestM, "Chest", V(9.0, 2.55, 5.8), CF(cx, 3.05, cz), "D64B49", WOOD)
	makePart(chestM, "Panel", V(7.8, 1.65, 5.94), CF(cx, 2.95, cz), "A82C32")
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			makePart(chestM, "CornerTrim", V(0.75, 2.75, 0.75), CF(cx + sx * 4.22, 3.02, cz + sz * 2.62), "FFCA3A")
		end
	end
	makePart(chestM, "Lip", V(9.5, 0.50, 6.25), CF(cx, 4.32, cz), "FFD043")
	makePart(chestM, "GlowSeam", V(8.8, 0.14, 5.98), CF(cx, 4.58, cz), "FFE066", NEON)
	makePart(chestM, "Lid", V(9.1, 5.7, 5.7), CF(cx, 4.35, cz), "E63946", nil, CYL)
	for _, sx in { -1, 1 } do
		makePart(chestM, "EndCap", V(0.32, 6.0, 6.0), CF(cx + sx * 4.46, 4.35, cz), "FFCA3A", nil, CYL)
	end
	for _, ox in { -2.85, 2.85 } do
		makePart(chestM, "StrapArch", V(0.95, 6.05, 6.05), CF(cx + ox, 4.35, cz), "FFCA3A", nil, CYL)
		makePart(chestM, "StrapBody", V(0.95, 3.25, 6.05), CF(cx + ox, 2.70, cz), "FFCA3A")
	end
	makePart(chestM, "LockPlate", V(2.1, 2.15, 0.45), CF(cx, 4.15, cz + 3.12), "FFD043")
	makePart(chestM, "LockInset", V(1.55, 1.60, 0.30), CF(cx, 4.15, cz + 3.28), "1E2E52")
	makePart(chestM, "LockGem", V(0.85, 1.00, 0.35), CF(cx, 4.18, cz + 3.38), "38BDF8", NEON)
	makePart(chestM, "CrownBase", V(1.75, 0.45, 1.75), CF(cx, 7.35, cz), "FFD043")
	makePart(chestM, "CrownGem", V(0.92, 0.92, 0.92), CF(cx, 7.95, cz) * R(math.rad(45), math.rad(45), 0), "38BDF8", NEON)

	-- 2) QuestKiosk at (-51, 0, -35), facing +Z
	local questM = rb.Instance.new("Model")
	questM.Name = "QuestKiosk"
	questM.Parent = services
	local qx, qz = -51, -35
	makePart(questM, "Dais", V(0.30, 8.8, 8.8), CF(qx, 0.15, qz) * R(0, 0, math.rad(90)), "1E2E52", nil, CYL)
	makePart(questM, "Rim", V(0.10, 8.1, 8.1), CF(qx, 0.32, qz) * R(0, 0, math.rad(90)), "43D6D1", NEON, CYL)
	makePart(questM, "Mat", V(0.08, 7.2, 7.2), CF(qx, 0.34, qz) * R(0, 0, math.rad(90)), "294270", nil, CYL)
	makePart(questM, "Pedestal", V(2.6, 0.65, 2.6), CF(qx, 0.62, qz), "294270")
	makePart(questM, "Collar", V(2.0, 0.32, 2.0), CF(qx, 1.05, qz), "FFBD38")
	makePart(questM, "Post", V(1.25, 2.65, 1.25), CF(qx, 2.35, qz), "9C6644", WOOD)
	makePart(questM, "Shelf", V(4.9, 0.48, 4.5), CF(qx, 3.62, qz), "243560")
	for _, sx in { -1, 1 } do
		makePart(questM, "Bracket", V(0.45, 1.10, 0.85), CF(qx + sx * 1.15, 3.10, qz) * R(0, 0, sx * math.rad(-28)), "FFBD38")
	end
	makePart(questM, "Mailbox", V(4.5, 2.0, 4.0), CF(qx, 4.75, qz), "FA7196")
	makePart(questM, "SideTrim", V(4.64, 1.20, 2.7), CF(qx, 4.72, qz), "FFF5F8")
	makePart(questM, "Roof", V(4.2, 4.5, 4.5), CF(qx, 5.75, qz) * R(0, math.rad(90), 0), "F43F7B", nil, CYL)
	makePart(questM, "ArchRim", V(0.32, 4.70, 4.70), CF(qx, 5.75, qz + 1.96) * R(0, math.rad(90), 0), "FFD043", nil, CYL)
	makePart(questM, "WhitePanel", V(4.1, 1.90, 0.24), CF(qx, 4.80, qz + 2.06), "FFF8FB")
	makePart(questM, "Slot", V(3.0, 0.34, 0.22), CF(qx, 5.42, qz + 2.20), "1E2E52")
	makePart(questM, "Envelope", V(2.2, 1.15, 0.16), CF(qx, 5.02, qz + 2.40) * R(math.rad(-18), 0, 0), "FFFDF9")
	makePart(questM, "Seal", V(0.55, 0.55, 0.22), CF(qx, 5.02, qz + 2.50) * R(math.rad(-18), 0, 0), "FFD043", NEON)
	makePart(questM, "FlagPivot", V(0.42, 0.42, 0.42), CF(qx + 2.45, 5.10, qz + 0.2), "FFD043")
	makePart(questM, "FlagPole", V(0.24, 2.55, 0.24), CF(qx + 2.55, 6.20, qz + 0.2), "FFD043")
	makePart(questM, "Flag", V(0.22, 1.05, 1.55), CF(qx + 2.55, 6.98, qz - 0.42), "38BDF8", NEON)

	for _, name in { "Rewards", "Mail" } do
		local marker = rootMap:FindFirstChild(name)
		local bg = if marker then marker:FindFirstChildOfClass("BillboardGui") else nil
		if bg then
			bg.StudsOffset = V(0, 5.8, -3.0)
		end
	end
end

local function decoratePlaza(rootMap)
	local old = rootMap:FindFirstChild("StreetDecor")
	if old then
		old:Destroy()
	end
	local folder = rb.Instance.new("Model")
	folder.Name = "StreetDecor"
	folder.Parent = rootMap

	local V, CF = rb.Vector3.new, rb.CFrame.new
	local R = rb.CFrame.Angles
	local NEON = rb.Enum.Material.Neon
	local WOOD = rb.Enum.Material.WoodPlanks

	local function part(parent, name, size, cf, hex, mat, shape)
		local p = rb.Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = true
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = true
		p.Shape = shape or rb.Enum.PartType.Block
		p.Material = mat or rb.Enum.Material.SmoothPlastic
		p.Color = rb.Color3.fromHex(hex)
		p.TopSurface = rb.Enum.SurfaceType.Smooth
		p.BottomSurface = rb.Enum.SurfaceType.Smooth
		p.Size = size
		p.CFrame = cf
		p.Parent = parent
		return p
	end

	local function addLamp(x, z)
		local m = rb.Instance.new("Model")
		m.Name = "AcademyLamp"
		m.Parent = folder
		part(m, "Base", V(2.0, 0.65, 2.0), CF(x, 0.30, z), "1E2E52")
		part(m, "Ring", V(1.5, 0.35, 1.5), CF(x, 0.78, z), "FFBD38")
		part(m, "Pole", V(0.65, 7.6, 0.65), CF(x, 4.70, z), "243560")
		part(m, "Collar", V(1.15, 0.32, 1.15), CF(x, 8.55, z), "FFBD38")
		local bulb = part(m, "Lantern", V(1.45, 1.65, 1.45), CF(x, 9.45, z), "FFF3D0", NEON)
		part(m, "Cap", V(1.85, 0.42, 1.85), CF(x, 10.42, z), "1E2E52")
		part(m, "Finial", V(0.55, 0.55, 0.55), CF(x, 10.85, z), "FFBD38")
		for _, dx in {-.7,.7} do
			for _, dz in {-.7,.7} do
				part(m,"Frame",V(.108,1.51,.108),CF(x+dx,9.465,z+dz),"293953").CanCollide=false
			end
		end
		local pl = rb.Instance.new("PointLight")
		pl.Color = rb.Color3.fromHex("FFE8B5")
		pl.Brightness = 0.85
		pl.Range = 24
		pl.Shadows = false
		pl.Parent = bulb
	end

	local function addBench(x, z, yawDeg)
		local m = rb.Instance.new("Model")
		m.Name = "AcademyBench"
		m.Parent = folder
		local baseCF = CF(x, 0, z) * R(0, math.rad(yawDeg or 0), 0)
		for _, sx in { -1.9, 1.9 } do
			part(m, "Leg", V(0.55, 1.15, 1.9), baseCF * CF(sx, 0.55, 0), "1E2E52")
			part(m, "Arm", V(0.45, 0.80, 2.05), baseCF * CF(sx, 1.50, 0), "FFBD38")
		end
		part(m, "Seat", V(4.8, 0.32, 2.0), baseCF * CF(0, 1.22, 0.05), "C8824E", WOOD)
		part(m, "Back", V(4.8, 1.15, 0.30), baseCF * CF(0, 1.955, -0.82) * R(math.rad(-10), 0, 0), "C8824E", WOOD)
		part(m, "TopRail", V(5.0, 0.24, 0.38), baseCF * CF(0, 2.64, -0.92), "1E2E52")
	end

	local function addPlanter(x, z, flowerHex)
		local m = rb.Instance.new("Model")
		m.Name = "FlowerBed"
		m.Parent = folder
		part(m, "Box", V(4.4, 1.1, 3.0), CF(x, 0.52, z), "33497C")
		part(m, "Trim", V(4.7, 0.26, 3.3), CF(x, 1.05, z), "FFF3D0")
		part(m, "Soil", V(3.8, 0.30, 2.4), CF(x, 0.96, z), "6B442A", WOOD)
		part(m, "Hedge", V(3.5, 0.72, 2.1), CF(x, 1.38, z), "4CD964")
		for _, ox in { -1.1, 0, 1.1 } do
			part(m, "Blossom", V(0.75, 0.45, 0.75), CF(x + ox, 1.85, z), flowerHex or "FF70A6")
		end
	end

	local function addTree(x, z, scale, leafHex)
		local m = rb.Instance.new("Model")
		m.Name = "AcademyTree"
		m.Parent = folder
		local k = scale or 1
		part(m, "Roots", V(2.4 * k, 0.8 * k, 2.4 * k), CF(x, 0.36 * k, z), "6E4325", WOOD)
		part(m, "Trunk", V(1.45 * k, 6.0 * k, 1.45 * k), CF(x, 3.0 * k, z), "7C4D2B", WOOD)
		local c1 = leafHex or "4CD964"
		local c2 = if leafHex then "38B852" else "3FC95B"
		local c3 = if leafHex then "7EF290" else "6AE87A"
		part(m, "LeavesLower", V(6.6 * k, 2.2 * k, 6.6 * k), CF(x, 6.5 * k, z), c2)
		part(m, "LeavesMid", V(5.2 * k, 2.1 * k, 5.2 * k), CF(x, 8.3 * k, z), c1)
		part(m, "LeavesTop", V(3.4 * k, 1.6 * k, 3.4 * k), CF(x, 9.8 * k, z), c3)
	end

	local function addTrackPylon(x, z)
		local m = rb.Instance.new("Model")
		m.Name = "TrackPylon"
		m.Parent = folder
		part(m, "Plinth", V(3.2, 1.1, 3.2), CF(x, 0.52, z), "1E2E52")
		part(m, "Trim", V(2.7, 0.45, 2.7), CF(x, 1.25, z), "FFBD38")
		part(m, "Shaft", V(1.85, 8.2, 1.85), CF(x, 5.50, z), "243560")
		local band = part(m, "NeonBand", V(2.05, 0.65, 2.05), CF(x, 8.40, z), "38BDF8", NEON)
		part(m, "Cap", V(2.5, 0.65, 2.5), CF(x, 9.90, z), "FFBD38")
		part(m, "Crystal", V(1.15, 1.15, 1.15), CF(x, 11.15, z) * R(math.rad(45), math.rad(45), 0), "38BDF8", NEON)
		local pl = rb.Instance.new("PointLight")
		pl.Color = rb.Color3.fromHex("74D8FF")
		pl.Brightness = 0.85
		pl.Range = 22
		pl.Shadows = false
		pl.Parent = band
	end

	for _, pos in {
		{ -60.0, -35.0 },
		{ -28.0, -35.0 },
		{ 30.2, -39.2 },
		{ 52.0, -35.0 },
		{ -27.2, 29.8 },
		{ -54.0, 29.8 },
		{ -84.5, 29.8 },
		{ 27.2, 33.2 },
		{ 56.5, 37.5 },
	} do
		addLamp(pos[1], pos[2])
	end

	for _, b in {
		{ -68.0, -37.0, 0 },
		{ -82.0, -37.0, 0 },
		{ 65.0, -37.0, 0 },
		{ 81.0, -37.0, 0 },
		{ 64.0, 48.0, 180 },
		{ 83.0, 48.0, 180 },
	} do
		addBench(b[1], b[2], b[3])
	end

	for _, fl in {
		{ -75.0, -37.0, "FF70A6" },
		{ 73.0, -37.0, "60A5FA" },
		{ -30.5, 41.5, "FBBF24" },
		{ 30.5, 41.5, "A78BFA" },
		{ -53.4, 43.0, "FB7185" },
		{ 73.5, 48.0, "38BDF8" },
	} do
		addPlanter(fl[1], fl[2], fl[3])
	end

	for _, tr in {
		{ -93.0, -38.5, 1.12, "4CD964" },
		{ -92.5, -28.5, 0.94, "5CE675" },
		{ 93.0, -38.5, 1.12, "4CD964" },
		{ 93.0, -28.5, 0.94, "5CE675" },
		{ 93.5, -12.0, 1.00, "4CD964" },
		{ 93.5, 20.0, 1.05, "5CE675" },
		{ -93.8, 38.0, 1.05, "4CD964" },
		{ 56.0, 47.5, 0.95, "5CE675" },
		{ 78.0, 39.0, 1.06, "4CD964" },
		{ 92.5, 47.0, 1.14, "5CE675" },
	} do
		addTree(tr[1], tr[2], tr[3], tr[4])
	end

	addTrackPylon(-11.5, -43.5)
	addTrackPylon(11.5, -43.5)
end

elevateSidewalks(map)
upgradeServiceModels(map)
decoratePlaza(map)
require("./blender/finish")(map,art,rb)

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
		WalkTile = true,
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
		if part.Material == rb.Enum.Material.Grass or part.Name == "WalkTile" then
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
		Catchlight = true,
		Cheek = true,
		Smile = true,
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

	local function isCutsceneContainer(name)
		return name == "Classroom" or name == "Launcher" or name == "ExamPencil" or name == "Stamp"
	end

	local function isSmallModelName(name)
		return name:match("^Pet%d+$") ~= nil
			or name == "ShowcasePet"
			or name:match("^Egg%d+$") ~= nil
			or name:match("^Capsule%d+$") ~= nil
			or name:match("^Relic%d+$") ~= nil
			or name == "StudyBook"
			or name == "Atlas"
			or name == "Calculator"
			or name == "Cosmos"
			or name == "RewardChest"
			or name == "QuestKiosk"
			or name == "AcademyLamp"
			or name == "AcademyBench"
			or name == "FlowerBed"
			or name == "TrackPylon"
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
			-- Keep detail maps on walkable panels and props. Large, steep walls and
			-- thin metal trim read better without the high-frequency normal pattern.
			if facialParts[part.Name] or part.Name:match("^Final_") or part.Name=="Cloud"
				or part.Name=="Meadow" or part.Name=="Frame" or part.Name=="Lantern" or part.Name=="ClockFace" or part.Name=="Hour"
				or part.Name=="HourHand" or part.Name=="MinuteHand"
				or part.Parent.Name=="CampusEnclosure" or part.Parent.Name=="ExhibitBays"
				or part.Parent.Parent.Name=="ExhibitBays"
				or (part.Size.Y>16 and math.min(part.Size.X,part.Size.Z)<3)
			then
				part.MaterialVariant = ""
				continue
			end

			local skip = false
			local useSmall = false
			local cur = part
			while cur and cur ~= container do
				local cn = cur.Name
				if cn == "MapBounds" or cn == "EggBoardAnchors" or isAvatarContainer(cn) or isCutsceneContainer(cn) then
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
