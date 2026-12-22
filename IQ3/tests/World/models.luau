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
	for _,expected in {{0,1},{.25,1},{4.99,1},{5,2},{25,3},{100,4},{500,5},{2500,6},{10000,7},{8e10,7},{0,1}} do
		A.expression(avatar,expected[1])
		local mask=avatar.IQFace
		assert(mask:GetAttribute("Stage")==expected[2] and avatar.Head.Transparency==1)
		for _,piece in mask:GetChildren() do
			assert(piece.WeldConstraint.Part0==avatar.Head and piece.WeldConstraint.Part1==piece)
			assert(not piece.Anchored and not piece.CanCollide and piece.Massless)
		end
		A.expression(avatar,expected[1])
		assert(avatar.IQFace==mask)
	end
	assert(avatar.IQFace.Drip and avatar.StarterColors.Panel)
	A.equipBook(avatar)
	A.equipBook(avatar)
	local book = avatar.StudyBook
	assert(book.PrimaryPart.ReadGrip.Part0 == hand and book.PrimaryPart.ReadGrip.Part1 == book.Spine)
	for _, part in book:GetChildren() do
		assert(not part.Anchored and part.Massless and not part.CanCollide)
		if part ~= book.PrimaryPart then
			assert(part.WeldConstraint.Part0 == book.PrimaryPart)
		end
	end
	for i = 2, 15 do
		A.outfit(avatar, i)
		assert(avatar.Uniform.Jacket and avatar.StudyBook == book and avatar.IQFace.Drip)
		assert(not avatar:FindFirstChild("StarterColors"))
		local identity = {"Apple","Spyglass","Finch","Sample","Copper","Card","Pea pod","Element","Magnet","H_Diadem","Sun","DNA","Singularity","Chalkboard"}
		assert(avatar.Uniform:FindFirstChild(identity[i-1]), "Wearable "..i)
		local matched=false
		for _,part in avatar.Uniform:GetChildren() do
			if part.Name=="Cuff" and part.WeldConstraint.Part0==arm then matched=true end
		end
		assert(matched, rig.." sleeve")
		assert(book.PrimaryPart.ReadGrip.Part0 == hand)
		if i >= 10 then
			assert(book.Core and not book:FindFirstChild("Digit"))
		elseif i >= 6 then
			assert(book.Digit and book.Spine.Transparency == 1)
		else
			assert(book.Spine.Transparency == 0)
		end
	end
	A.outfit(avatar, 1)
	assert(avatar.StarterColors.Panel)
	A.expression(avatar,5)
	assert(not avatar:FindFirstChild("StarterColors"))
	assert(book.Spine.Transparency == 0 and not book:FindFirstChild("Core"))
	book:Destroy()
	A.outfit(avatar, 15)
	A.equipBook(avatar)
	assert(avatar.StudyBook.Core and avatar.StudyBook.Spine.ReadGrip.Part0 == hand)
	local restored=avatar.StudyBook
	local motor=restored.Spine.ReadGrip
	for skin=1,15 do
		A.outfit(avatar,skin)
		for level,threshold in A.thresholds do
			A.expression(avatar,threshold)
			local suit=avatar.Evolution
			assert(A.evolution(threshold)==level and suit:GetAttribute("Level")==level)
			if level>1 then assert(A.evolution(threshold-.01)==level-1) end
			assert(avatar:GetAttribute("Scholar")==skin)
			assert(restored.Spine.ReadGrip==motor and motor.Part0==hand)
			assert(restored.Dogear.Transparency==(if level==1 and skin<6 then 0 else 1))
			if skin>1 then
				assert(avatar.Uniform:GetAttribute("Pattern")==skin)
				assert(not suit:FindFirstChild("Blazer") and not suit:FindFirstChild("Part"))
			end
			for _,p in suit:GetChildren() do
				assert(p.Massless and not p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
				assert(p.WeldConstraint.Part0.Parent==avatar and p.WeldConstraint.Part1==p)
			end
			A.expression(avatar,threshold)
			assert(avatar.Evolution==suit,"Duplicate evolution")
		end
		A.expression(avatar,0)
		assert(avatar:GetAttribute("IQLevel")==1 and avatar.IQFace.Drip)
	end
	print(rig,"225 level and outfit combinations passed")
end
for i = 1, 17 do
	assert(A.pet(nil, i).PrimaryPart)
end
for i = 1, 15 do
	assert(A.copy("Look" .. i).Head)
end
for i = 1, 3 do
	assert(A.copy("Egg" .. i).Shell)
end
assert(A.teacher(nil, rb.CFrame.new()).Head)
print("Rig assembly (mock pivots), outfits, pets, eggs, teacher and wardrobe passed")
