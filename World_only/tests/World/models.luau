-- Verify the baked rig and dynamic model library using Lune's instance API.
local rb = require("@lune/roblox")
local fs = require("@lune/fs")
local lua = require("@lune/luau")
local data = rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs = data:GetService("ReplicatedStorage")
local env = { game = data }
for k, v in rb do
	env[k] = v
end
rb.implementMethod("Instance", "WaitForChild", function(obj, k)
	return assert(obj:FindFirstChild(k), k)
end)
rb.implementMethod("Model", "PivotTo", function(m, cf)
	local delta = cf * m.PrimaryPart.CFrame:Inverse()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = delta * p.CFrame
		end
	end
end)
local A = lua.load(rs.Shared.Assets.Art.Source, { environment = env, injectGlobals = true })()
for _, rig in { "R6", "R15" } do
	local avatar = A.model(nil, rig)
	local hand = A.part(
		avatar,
		if rig == "R6" then "Left Arm" else "LeftHand",
		rb.Vector3.new(1, if rig == "R6" then 2 else 0.5, 1),
		rb.CFrame.new(4, 3, 0),
		"FFFFDD"
	)
	A.part(avatar, "Head", rb.Vector3.new(2, 1, 1), rb.CFrame.new(4, 5, 0), "FFFFDD")
	A.part(
		avatar,
		if rig == "R6" then "Torso" else "UpperTorso",
		rb.Vector3.new(2, 2, 1),
		rb.CFrame.new(4, 3, 0),
		"FFFFDD"
	)
	local arm = A.part(avatar,if rig=="R15" then "RightLowerArm" else "Right Arm",
		rb.Vector3.new(1,1,1),rb.CFrame.new(),"715345")
	local torso=avatar:FindFirstChild("UpperTorso") or avatar:FindFirstChild("Torso")
	local hat=rb.Instance.new("Accessory")
	hat.Parent=avatar
	local shirt=rb.Instance.new("Shirt")
	shirt.Parent=avatar
	local identity={"Mirror","Apple","Telescope","Finch","Flask","Coil","Computer","Pot","Element","Magnet","Spindle","Ellipse","Glider","Core","Slate"}
	local decal=rb.Instance.new("Decal")
	decal.Parent=avatar.Head
	local original=avatar.Head.Size
	for skin=1,15 do
		A.outfit(avatar,skin)
		assert(not avatar:FindFirstChild("StudyBook"))
		assert(A.copy("Relic"..skin):FindFirstChild(identity[skin]))
		local item=avatar:FindFirstChild("ScholarAccessory")
		assert((item~=nil)==(skin>1))
		if item then
			assert(item:FindFirstChild(identity[skin]))
			for _,piece in item:GetChildren() do
				assert(piece.Massless and not piece.Anchored and not piece.CanCollide and not piece.CanTouch and not piece.CanQuery)
				assert(piece.WeldConstraint.Part0==torso and piece.WeldConstraint.Part1==piece)
			end
		end
		A.equipBook(avatar)
		local book=avatar.StudyBook
		local grip=book.Spine.ReadGrip
		for level,threshold in A.thresholds do
			A.expression(avatar,threshold)
			assert(A.evolution(threshold)==level and avatar:GetAttribute("IQLevel")==level)
			if level>1 then assert(A.evolution(threshold-.01)==level-1) end
			assert(avatar:GetAttribute("Scholar")==skin and avatar:FindFirstChild("ScholarAccessory")==item)
			assert(avatar.Head.Size==original and avatar.Head.Transparency==0 and torso.Transparency==0 and arm.Transparency==0)
			local face=A.makeFace(avatar.Head,avatar:GetAttribute("IQStage"))
			assert(face:GetAttribute("Stage")==A.faceStage(threshold) and not face:FindFirstChild("Head") and face.Skin.Color==avatar.Head.Color and face.FaceCore.Color==avatar.Head.Color)
			for _,p in face:GetChildren() do assert(p.Anchored and p.Transparency==0 and not p.CanCollide and p.Massless) end
			if level==1 then assert(face.Drip and face.Tongue) end
			assert(shirt.Parent==avatar and hat.Parent==avatar and decal.Transparency==0)
			for _,n in {"Uniform","Evolution","StarterColors"} do assert(not avatar:FindFirstChild(n)) end
			assert(book.Spine.ReadGrip==grip and grip.Part0==hand)
			assert(book:GetAttribute("Instrument")==(if level>=11 then "Cosmos" elseif level>=6 then "Calculator" else "Notebook"))
		end
		book:Destroy()
		A.expression(avatar,0)
	end
	A.outfit(avatar,1)
	assert(not avatar:FindFirstChild("ScholarAccessory"))
	for _,n in {0,5,25,100,500,2500,10000,0} do
		A.expression(avatar,n)
		local face=A.makeFace(avatar.Head,avatar:GetAttribute("IQStage"))
		assert(face:GetAttribute("Stage")==A.faceStage(n))
		A.expression(avatar,n)
		assert(not avatar:FindFirstChild("IQFace") and avatar.Head.Size==original)
	end
	print(rig,"225 level and outfit combinations passed")
end
-- A mesh with baked facial features has no front decal to hide.
local dynamic=A.model(nil,"Dynamic")
local head=rb.Instance.new("MeshPart")
head.Name="Head"
head.Size=rb.Vector3.new(1.2,1,1.1)
head.Parent=dynamic
local handles={}
for _,kind in {"Hair","Face","Eyebrow","Eyelash"} do
	local obj=rb.Instance.new("Accessory")
	obj.AccessoryType=rb.Enum.AccessoryType[kind]
	obj.Parent=dynamic
	handles[kind]=A.part(obj,"Handle",rb.Vector3.new(1,1,1),rb.CFrame.new(),"FFFFFF")
end
rb.implementProperty("Instance","DescendantAdded",function()
	return {Connect=function() return {Disconnect=function() end} end}
end)
local Faces=lua.load(fs.readFile("src/Client/Effects/Faces.luau"),{environment=env,injectGlobals=true})()
local world=A.model(nil,"Test")
local draw,release,sweep=Faces.controller(A,world)
for _,iq in {0,5,25,100,500,2500,10000,0} do
	A.expression(dynamic,iq,true)
	assert(head.Transparency==0)
	local stage=dynamic:GetAttribute("IQStage")
	draw(dynamic,stage)
	assert(head.Transparency==1 and world.IQFace.Skin.Transparency==0)
	assert(handles.Hair.Transparency==0 and handles.Face.Transparency==1)
	assert(handles.Eyebrow.Transparency==1 and handles.Eyelash.Transparency==1)
	head.CFrame=rb.CFrame.new(iq,5,10)*rb.CFrame.Angles(.2,.8,0)
	draw(dynamic,stage)
	assert(#world:GetChildren()==1 and (world.IQFace.PrimaryPart.CFrame.Position-head.CFrame.Position).Magnitude<.01)
	sweep()
	sweep()
	assert(head.Transparency==0 and handles.Face.Transparency==0 and #world:GetChildren()==0)
end
draw(dynamic,1)
draw(dynamic,999)
assert(head.Transparency==0 and #world:GetChildren()==0)
print("Dynamic head, camera cleanup and missing expression fallback passed")
for i = 1, 17 do
	local pet = A.pet(nil,i)
	local modelIds = {1,2,3,4,5,10,6,7,8,9,14,15,16,17,11,12,13}
	assert(pet.PrimaryPart and pet.Name=="Pet"..modelIds[i])
end
for i = 1, 15 do
	assert(A.copy("Look" .. i).Head)
end
for i = 1, 3 do
	assert(A.copy("Egg" .. i).Shell)
end
assert(A.teacher(nil, rb.CFrame.new()).Head)
print("Rig assembly (mock pivots), outfits, pets, eggs, teacher and wardrobe passed")
