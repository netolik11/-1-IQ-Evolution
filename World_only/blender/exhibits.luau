-- Finalize the same Blender accessories for the stands, shop and player.
return function(map,lib,C,A,rb)
	local F,V,R=rb.CFrame.new,rb.Vector3.new,rb.CFrame.Angles
	require("./portraits")(map,lib,C,A,rb)
	require("./studios")(map,C,A,rb)
	map.Skins.BillboardGui.TextLabel.Text="SCIENTISTS"
	for i,name in {"School","Smart","Genius","Solar","Lunar"} do
		local group=map.Hatchery[name]
		local frame=group.Shell.CFrame
		for _,p in group:GetChildren() do
			if not table.find({"Plinth","Foot","Halo"},p.Name) then p:Destroy() end
		end
		local model=lib["Capsule"..i]:Clone()
		model.Name="Egg"..i
		lib[model.Name]:Destroy()
		model.Parent=lib
		for _,p in model:GetChildren() do
			local q=p:Clone()
			q.CFrame=frame*p.CFrame
			q.Parent=group
		end
		group.PrimaryPart=group.Shell
	end
	for _,p in map["Student services"]:GetChildren() do
		if p:IsA("BasePart") and p.CFrame.X>0 and not table.find({"Dais","Rim","Path"},p.Name) then p:Destroy() end
	end
	map.Pets.BillboardGui.Enabled=false
	for _,part in map.PetWorks:GetChildren() do
		if part.Name=="Sample" then
			part.Transparency=.77
			part.CastShadow=false
			local name=if part.CFrame.X<39 then "Pet16" else "Pet17"
			if map.PetWorks:FindFirstChild(name) then continue end
			local pet=lib[name]:Clone()
			local frame=part.CFrame*R(0,math.pi,0)
			for _,p in pet:GetChildren() do
				if p:IsA("BasePart") then
					p.CFrame=frame*F(p.CFrame.Position*.81)*p.CFrame.Rotation
					p.Size*=.81
					p.CanQuery,p.CanTouch,p.CanCollide=false,false,false
					p.Anchored=true
				end
			end
			pet.Parent=map.PetWorks
		end
	end
	for _,p in map.CampusEnclosure:GetChildren() do
		if p.Name=="Wall" then
			p.CanQuery=true
			p.CanCollide=true
		elseif p.Name=="Ceiling" and not p:FindFirstChildOfClass("PointLight") then
			local lamp=rb.Instance.new("PointLight")
			lamp.Range=14
			lamp.Brightness=.95
			lamp.Parent=p
		end
	end
end
