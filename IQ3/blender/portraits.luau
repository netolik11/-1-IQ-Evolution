-- Museum portraits use full figures. Equipping one still mounts only the small Relic.
return function(map,lib,C,A,rb)
	local V,F,R=rb.Vector3.new,rb.CFrame.new,rb.CFrame.Angles
	local gallery=map["Honor stands"]
	local colors={"43BFD7","DC4949","4086D3","90B950","46BFAF","40C5FF","5297BA","9AC94D","ED884B","E96360","EAA13D","956CE4","D8924B","7676DD","F3BF42"}
	for i,skin in C.skins do
		local stand=gallery:FindFirstChild(string.format("Look %02d",i)) or gallery["Look"..i]
		local anchor=map["Look"..i]
		anchor.BillboardGui.TextLabel.Text=skin[1].."  ×"..skin[3]
		anchor.BillboardGui.MaxDistance=26
		anchor.BillboardGui.StudsOffsetWorldSpace=V(0,4.3,0)
		local old=lib:FindFirstChild("Portrait"..i)
		if old then old:Destroy() end
		local portrait=lib["Look"..i]:Clone()
		portrait.Name="Portrait"..i
		portrait.Parent=lib
		local function detail(n,x,y,z,w,h,d,c,a)
			return A.part(portrait,n,V(w,h,d),F(x,y,z)*R(0,0,a or 0),c)
		end
		if i==5 or i==7 or i==13 then
			local hair=if i==5 then "A89987" elseif i==7 then "50322A" else "C5B59A"
			for _,p in portrait:GetChildren() do
				if p.Name:sub(1,2)=="H_" or table.find({"Locks","Tied hair","Ribbon","Earring","Sweep","Hair","Fringe","DNA","Film edge","Film cassette","Pair","Diffraction","Cape","Ruff","Punch","Mantle","Card","Tape","Binding"},p.Name) then p:Destroy() end
			end
			for _,s in {-1,1} do
				detail("Brow",s*.29,1.94,-.753,.31,.062,.06,hair,s*.17)
				detail("Temple",s*.72,1.98,0,.17,.63,1.11,hair)
			end
			detail("Parting",0,2.34,0,1.55,.31,1.41,hair)
			if i==7 then
				detail("Quiff",-.25,2.47,-.51,1.25,.32,.52,hair,.15)
				detail("Tie pin",0,.32,-.78,.38,.07,.08,"FAC263")
				for _,p in portrait:GetChildren() do
					if table.find({"Torso","Sleeve","Leg","Seam","Bevel","Lapel"},p.Name) then p.Color=rb.Color3.fromHex("294663") end
				end
			else
				local leonardo=i==13
				for _,s in {-1,1} do
					detail("Moustache",s*.17,1.49,-.794,.41,.12,.13,hair,-s*.23)
					detail("Whisker",s*.45,1.29,-.58,.23,.53,.33,hair,s*.39)
					if leonardo then detail("Locks",s*.77,1.62,.32,.37,1.74,1,hair,s*.13) end
				end
				for j=0,(if leonardo then 4 else 1) do
					detail("Beard",0,1.18-j*.173,-.685-j*.052,.94-j*.148,.22,.37,hair)
				end
				if leonardo then
					detail("Beret",0,2.54,.02,2,.42,1.84,"6B332B",.12)
					detail("Brim",0,2.34,-.08,1.91,.14,1.87,"442B2C")
					for _,p in portrait:GetChildren() do
						if table.find({"Torso","Sleeve","Lab coat","Lapel","Seam","Bevel","Apron","Bib"},p.Name) then p.Color=rb.Color3.fromHex("814631") end
					end
				end
			end
		end
		-- A small emblem beside the portrait previews the precise reward.
		if i>1 then
			local icon=lib["Relic"..i]:Clone()
			for _,p in icon:GetChildren() do
				p:SetAttribute("RewardPreview",true)
				p.CFrame=F(1.88,1.51,-.32)*p.CFrame
				p.Parent=portrait
			end
			icon:Destroy()
		end
		for _,p in stand:GetChildren() do
			if p.Name~="Pedestal" and p.Name~="Rim" then p:Destroy() end
		end
		local display=portrait:Clone()
		local rise=.25
		local origin=F(anchor.CFrame.Position+V(2,rise,0))*R(0,math.pi/2,0)
		for _,p in display:GetChildren() do
			p.CFrame=origin*p.CFrame
			p.CanCollide,p.CanTouch,p.CanQuery=false,false,false
		end
		display.Parent=stand
		local plate=A.part(stand,"Label",V(5.68,.95,.18),origin*F(0,-2.35,-2.62),"223653")
		local l=A.text(plate,skin[1],650,109,0,rb.Enum.NormalId.Front)
		l.TextColor3=rb.Color3.fromHex("FFF5DC")
		l.Parent.MaxDistance=60
		A.part(stand,"Accent",V(5.68,.12,.21),plate.CFrame*F(0,-.52,0),colors[i])
		A.part(stand,"Base",V(5.68,.18,.47),plate.CFrame*F(0,-.61,0),"223653")
		stand:SetAttribute("Pattern",i)
	end
end
