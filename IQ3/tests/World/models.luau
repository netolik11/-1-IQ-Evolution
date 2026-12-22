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
		assert(avatar.Uniform.Jacket and avatar.StudyBook == book)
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
	assert(book.Spine.Transparency == 0 and not book:FindFirstChild("Core"))
	book:Destroy()
	A.outfit(avatar, 15)
	A.equipBook(avatar)
	assert(avatar.StudyBook.Core and avatar.StudyBook.Spine.ReadGrip.Part0 == hand)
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
