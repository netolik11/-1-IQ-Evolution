local fs = require("@lune/fs")
local serde = require("@lune/serde")
local rb = require("@lune/roblox")
local lua = require("@lune/luau")
local data = rb.deserializePlace(fs.readFile("base.rbxlx"))
local env = { game = data, workspace = data:GetService("Workspace") }
for k, v in rb do
	env[k] = v
end
local function module(path)
	return lua.load(fs.readFile(path .. ".luau"), { environment = env, injectGlobals = true })()
end
local C = module("src/Shared/Config")
local A = module("blender/art")
env.require = function(item)
	return if item.Name == "Art" then A else C
end
local map = module("blender/road")()
local lib = A.model(nil, "Library")
local F, V, R = rb.CFrame.new, rb.Vector3.new, rb.CFrame.Angles
for i = 1, 15 do
	A.pet(lib, i).Name = "Pet" .. i
end
A.teacher(lib, F())
local room = A.model(lib, "Classroom")
module("blender/classroom")(room, A, V, F, R)
local items = {}
local function walk(m, path)
	for _, p in m:GetChildren() do
		if p:IsA("Model") then
			walk(p, path .. "/" .. p.Name)
		elseif p:IsA("BasePart") then
			local v = p.Size
			local r = {
				path = path,
				name = p.Name,
				shape = p.Shape.Name,
				size = { v.X, v.Y, v.Z },
				cf = { p.CFrame:GetComponents() },
				color = p.Color:ToHex(),
				solid = p.CanCollide,
				material = p.Material.Name,
				alpha = p.Transparency,
				primary = m.PrimaryPart == p,
				labels = {},
			}
			for _, g in p:GetChildren() do
				local l = g:FindFirstChild("TextLabel")
				if l then
					local a = { text = l.Text, color = l.TextColor3:ToHex() }
					if g:IsA("SurfaceGui") then
						a.face = g.Face.Name
						a.w = g.CanvasSize.X
						a.h = g.CanvasSize.Y
					else
						a.w = g.Size.X.Offset
						a.h = g.Size.Y.Offset
						a.y = g.StudsOffsetWorldSpace.Y
					end
					table.insert(r.labels, a)
				end
			end
			table.insert(items, r)
		end
	end
end
walk(map, "Map")
walk(lib, "Library")
fs.writeFile(
	"blender/seed.json",
	serde.encode("json", { items = items, skins = { table.unpack(C.skins, 1, 10) }, eggs = C.eggs, zones = C.zones })
)
print(#items)
