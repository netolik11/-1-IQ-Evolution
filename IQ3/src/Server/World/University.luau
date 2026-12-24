-- Clone once after the server has drawn the boards and assigned collision groups.
return function(map, C, A)
	local V, F = Vector3.new, CFrame.new
	local shift = V(C.universityX,0,0)
	local uni = map:Clone()
	uni.Name = "University"
	uni.Nexus:Destroy()
	uni.SpawnLocation:Destroy()
	local academy = uni["Sky Academy"]
	local catalog = C.university
	local teal, gold, ink = Color3.fromHex("16777A"), Color3.fromHex("FFC75A"), Color3.fromHex("233565")
	local titles = {["Warm-up"]="Orientation",["Number Lab"]="Quantitative Lab",["Final Exam"]="Degree Exam"}
	local function tint(model, color, amount)
		for _,part in model:GetDescendants() do
			if part:IsA("BasePart") then part.Color = part.Color:Lerp(color,amount) end
		end
	end
	for _,obj in uni:GetDescendants() do
		if obj:IsA("BasePart") then
			obj.CFrame += shift
			if obj.Name=="Campus" then obj.Color = obj.Color:Lerp(teal,.24) end
		elseif obj:IsA("TextLabel") then
			if titles[obj.Text] then obj.Text=titles[obj.Text]
			elseif obj.Text == "SKY SCHOOL" then obj.Text = "UNIVERSITY"
			elseif obj.Text == "SCHOOLYARD" then obj.Text = "QUAD"
			elseif obj.Text == "FINAL EXAM" then obj.Text = "GRADUATION"
			elseif obj:IsDescendantOf(uni.Dimension) then obj.Text = "SCHOOL"
			end
		elseif obj:IsA("Frame") and obj.Name=="ChalkboardRoot" then
			obj.BackgroundColor3 = ink
		end
	end
	for i,row in catalog.skins do
		local stand = uni["Honor stands"]:FindFirstChild(string.format("Look %02d",i)) or uni["Honor stands"]["Look"..i]
		stand.Label.SurfaceGui.TextLabel.Text = row[1]
		uni["Look"..i].BillboardGui.TextLabel.Text = row[1].."  ×"..row[3]
		local portrait = stand["Portrait"..i]
		local color = Color3.fromHex(A.colors[(i-1)%#A.colors+1])
		tint(portrait, color, .32)
		portrait.Torso.Color = ink:Lerp(color,.45)
		local top = portrait.Head.CFrame * F(0,portrait.Head.Size.Y*.5+.34,0)
		A.part(stand,"Mortarboard",V(2,.15,2),top,"172343")
		A.part(stand,"Tassel",V(.1,.9,.1),top*F(.92,-.36,.65),"FFC75A")
	end
	for i,row in catalog.zones do
		local bay = uni["Study courts"][string.format("Bay %02d",i)]
		bay.Station.SurfaceGui.TextLabel.Text = row[1].."  ×"..row[3]
		tint(bay, if row[6] then gold else teal,.35)
		tint(uni["Target"..i],if row[6] then gold else teal,.37)
	end
	for i,row in catalog.eggs do
		local egg = uni.Hatchery[C.eggs[i][1]]
		egg.Name = row[1]
		tint(egg,({teal,ink,gold})[i],.55)
		uni["Egg"..i].BillboardGui.TextLabel.Text = row[1].." Egg  •  "..row[2]
	end
	for i,row in catalog.passEggs do
		local egg = uni.Hatchery[C.passEggs[i].name]
		egg.Name = row.name
		tint(egg,if i==1 then teal else ink,.55)
		local pad = uni:FindFirstChild(row.key) or uni:FindFirstChild(row.anchor)
		if pad then
			pad.BillboardGui.TextLabel.Text = row.name.." Egg • Robux\n"..catalog.pets[row.kind]
		end
	end
	tint(uni.PetWorks,teal,.35)
	tint(academy.Observatory,ink,.48)
	local sign = academy.Observatory.University
	sign.Color = ink
	sign.SurfaceGui.TextLabel.TextColor3 = gold
	-- Limestone portico and gold cornice leave the existing centre passage clear.
	local function detail(name,x,y,w,h,depth,color)
		A.part(academy,name,V(w,h,depth),F(C.universityX+x,y,sign.CFrame.Z+3),color,Enum.Material.Marble)
	end
	for _,x in {-15,-10,-6,6,10,15} do
		detail("Column",x,7,1.25,13,1.25,"F8EBD2")
		for _,y in {.9,13} do detail("Capital",x,y,2,.8,2,"FFC75A") end
	end
	detail("Entablature",0,13.6,34,.65,2,"FFCB66")
	detail("Cornice",0,18.6,35,.8,2,"FFCB66")
	uni.Dimension.Portal.ProximityPrompt.ObjectText = "School"
	uni.Dimension.Portal.ProximityPrompt.ActionText = "Return"
	map.Dimension.Portal.ProximityPrompt.ObjectText = "University"
	map.Dimension.Portal.ProximityPrompt.ActionText = "Enter"
	uni.Parent = map.Parent
	return uni
end
