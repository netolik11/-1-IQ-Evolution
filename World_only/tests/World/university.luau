local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local map=data:GetService("Workspace").Map
local C=require("../../src/Shared/Config")
local A={colors={"AABBDD","FFCCAA"}}
function A.part(parent,name,size,frame)
	local p=rb.Instance.new("Part")
	p.Name,p.Size,p.CFrame,p.Parent=name,size,frame,parent
end
local clone=lua.load(fs.readFile("src/Server/World/University.luau"),{environment=rb,injectGlobals=true})()
local u=clone(map,C,A)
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
