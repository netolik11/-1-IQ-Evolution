local fs = require("@lune/fs")
local rb = require("@lune/roblox")
local lua = require("@lune/luau")
local serde = require("@lune/serde")
local A = lua.load(fs.readFile("blender/art.luau"), { environment = rb, injectGlobals = true })()
local paths = {}
local function resolve(path)
	if paths[path] then
		return paths[path]
	end
	local parent, name = path:match("^(.*)/([^/]+)$")
	local m = if path == "Library" then rb.Instance.new("Folder") else rb.Instance.new("Model")
	m.Name = name or path
	if parent then
		m.Parent = resolve(parent)
	end
	paths[path] = m
	return m
end
local records = serde.decode("json", fs.readFile("blender/models.json"))
for _, v in records do
	local parent = resolve(v.path)
	local p = rb.Instance.new(if v.name == "SpawnLocation" then "SpawnLocation" else "Part")
	p.Name = v.name
	p.Anchored = true
	p.CanCollide = v.solid
	p.CanTouch = false
	if not v.solid then
		p.CanQuery = false
	end
	if v.name == "SpawnLocation" then
		p.Duration = 0
		p.Neutral = true
		p.CanTouch = true
	end
	p.TopSurface = rb.Enum.SurfaceType.Smooth
	p.BottomSurface = rb.Enum.SurfaceType.Smooth
	p.CFrame = rb.CFrame.new(unpack(v.cf))
	p.Size = rb.Vector3.new(unpack(v.size))
	p.Color = rb.Color3.fromHex(v.color)
	p.Material = rb.Enum.Material[v.material]
	p.Transparency = v.alpha
	-- Roblox Ball parts force all three axes to the smallest dimension.
	local oval = math.abs(v.size[1]-v.size[2]) > 0.001 or math.abs(v.size[2]-v.size[3]) > 0.001
	if v.shape == "Ball" and oval and not v.solid then
		p.Shape = rb.Enum.PartType.Block
		local mesh = rb.Instance.new("SpecialMesh")
		mesh.MeshType = rb.Enum.MeshType.Sphere
		mesh.Scale = rb.Vector3.new(1, 1, 1)
		mesh.Parent = p
	elseif not v.solid and v.shape == "Cylinder" and math.abs(v.size[2]-v.size[3]) > 0.01 then
		local mesh = rb.Instance.new("SpecialMesh")
		mesh.MeshType = rb.Enum.MeshType.Cylinder
		p.CFrame *= rb.CFrame.Angles(0, 0, -math.pi/2)
		p.Size = rb.Vector3.new(v.size[2], v.size[1], v.size[3])
		mesh.Parent = p
	else
		p.Shape = rb.Enum.PartType[v.shape]
	end
	if v.alpha > 0.45 then
		p.CastShadow = false
	end
	p.Parent = parent
	if v.primary then
		parent.PrimaryPart = p
	end
	for _, g in v.labels do
		local l = A.text(p, g.text, g.w, g.h, g.y, g.face and rb.Enum.NormalId[g.face])
		if g.dist then
			l.Parent.MaxDistance = g.dist
		end
		l.TextColor3 = rb.Color3.fromHex(g.color)
		l.FontFace = rb.Font.new("rbxasset://fonts/families/FredokaOne.json")
	end
end
for _, k in { "Map", "Library" } do
	fs.writeFile("assets/" .. k .. ".rbxm", rb.serializeModel({ paths[k] }))
end
print("Imported", #records, "Blender components")
