-- Presentation-only pass. Runs on the final place, after the pavement height pass.
return function(map,A,rb)
	local F,R,V=rb.CFrame.new,rb.CFrame.Angles,rb.Vector3.new
	local M,rgb=rb.Enum.Material,rb.Color3.fromHex
	local function trim(parent,n,size,cf,c,mat)
		local p=A.part(parent,"Final_"..n,size,cf,c,mat)
		p.CastShadow=false
		return p
	end
	-- Broad coloured panels read in peripheral vision from the racing lane.
	local palettes={
		{"485669","BA6246","FFBF76","907157"},
		{"36435D","9A613C","FFD893","836048"},
		{"204655","237E82","76E5D8","476F7C"},
		{"203356","2A659F","82CDFF","405878"},
		{"352957","72519C","D1ABFF","544672"},
	}
	for _,bay in map.ExhibitBays:GetChildren() do
		local i=tonumber(bay.Name:match("%d+"))
		local zone=math.ceil(i/3)
		local scheme=palettes[zone]
		local wall=bay.Backdrop
		local side=math.sign(wall.CFrame.X)
		local z=wall.CFrame.Z
		wall.Color=rgb(scheme[1])
		bay.Floor.Color=rgb(scheme[4])
		bay.Floor.Material=if zone<=2 then M.WoodPlanks else M.SmoothPlastic
		bay.Canopy.Color=rgb(scheme[1])
		for _,part in bay:GetChildren() do
			if part.Name=="Rim" or part.Name=="Trim" then
				part.Color=rgb(scheme[3])
				part.CastShadow=false
				if part.Name=="Trim" then part.Material=M.Metal end
			end
		end
		-- The reveal is flush against the back, beyond the moving silhouettes.
		for _,s in {-1,1} do
			local edge=z+s*(wall.Size.Z/2-2.45)
			trim(bay,"Panel",V(.1,17,3.45),F(side*47.45,8.62,edge),scheme[2])
			trim(bay,"Tab",V(.12,1.1,3.45),F(side*47.44,17.67,edge),scheme[3])
		end
		local bar=bay.Wash
		bar.Color=rgb(scheme[3])
		bar.PointLight.Color=rgb(scheme[3]):Lerp(rgb("FFF7EE"),.56)
		bar.PointLight.Brightness=1.17
		trim(bay,"Shade",V(2.1,.22,11.54),bar.CFrame*F(0,.26,0),"182B47",M.Metal)
	end
	-- Matte masonry and alternating cool and warm window panes.
	for _,p in map.CampusEnclosure:GetChildren() do
		if p.Name=="Wall" then
			p.Color=rgb("466582")
			p.Material=M.Concrete
		elseif p.Name=="Window" then
			local cf=p.CFrame
			local warm=math.floor((cf.X+cf.Z+cf.Y)/8)%5==0
			p.Color=rgb(if warm then "E4C18A" else "82B7C9")
			p.Material=M.SmoothPlastic
		elseif p.Name=="Buttress" then
			p.Color=rgb("62839B")
		end
	end
	for _,p in map.StreetDecor:GetDescendants() do
		if p.Name=="Frame" then p.CanCollide=false p.CastShadow=false end
	end
	for _,p in map.PetWorks:GetChildren() do
		if p.Name=="Lid" then
			local lamp=rb.Instance.new("PointLight")
			lamp.Color=rgb("B8FAF2")
			lamp.Range=5
			lamp.Brightness=.69
			lamp.Parent=p
		end
	end
	-- Seat the beacon caps on the prisms. Keep the jumping path clear.
	for _,p in map.Nexus:GetChildren() do
		if p.Name=="Beacon" then
			p.CFrame=p.CFrame*F(0,-.55,0)*R(0,.78,0)
			p.Size=V(4,.4,4)
			trim(map.Nexus,"Crown",V(4.12,.32,4.12),p.CFrame*F(0,.36,0),"B1A0E3",M.Metal)
		elseif p.Name=="Prism" then
			p.Color=rgb("564D94")
			p.Size-=V(0,.72,0)
			p.CFrame+=V(0,.36,0)
			trim(map.Nexus,"Socket",V(4.48,.72,4.48),p.CFrame*F(0,-.36-p.Size.Y/2,0),"9583C9",M.Metal)
		end
	end
end
