-- Physical supports and compartment walls. The walkable route and scoring volumes stay fixed.
return function(map,C,A,rb)
	local F,V,R=rb.CFrame.new,rb.Vector3.new,rb.CFrame.Angles
	local E=rb.Enum
	local function box(parent,name,x,y,z,w,h,d,c,mat)
		return A.part(parent,name,V(w,h,d),F(x,y,z),c,mat)
	end
	if map:FindFirstChild("ExhibitBays") then return end
	local work=map["Campus workshops"]["Maker court"]
	for _,p in work:GetChildren() do
		if p.Name=="Baseplate" and math.abs(p.CFrame.Y-2.26)<.1 then p:Destroy() end
	end
	for i,row in C.zones do
		local x,z=row[4],row[5]
		local dir=if z>4 then 1 else -1
		local rear=z+dir*8.42
		local bay=map["Study courts"][string.format("Bay %02d",i)]
		local pad=map["Zone"..i]
		local tag=pad.BillboardGui
		tag.Enabled=false
		local sign
		for _,p in work:GetChildren() do
			if p.Name=="Station" and math.abs(p.CFrame.X-x)<.2 and math.abs(p.CFrame.Z-rear)<.55 then
				p.Parent=bay
				sign=p
			end
		end
		assert(sign,"Missing station frame "..i)
		sign.SurfaceGui.CanvasSize=rb.Vector2.new(740,156)
		sign.SurfaceGui.MaxDistance=61
		sign.SurfaceGui.TextLabel.Text=tag.TextLabel.Text
		tag.Adornee=sign
		tag.StudsOffsetWorldSpace=V(0,2.5,0)
		tag.MaxDistance=31
		tag.Size=rb.UDim2.fromOffset(170,43)
		tag.AlwaysOnTop=true
		-- Move each collection once, using the actual rotated bounds of its parts.
		local group=map["Target"..i]
		local lo,hi=V(1e4,1e4,1e4),V(-1e4,-1e4,-1e4)
		for _,p in group:GetChildren() do
			local cf=p.CFrame
			for _,a in {-1,1} do for _,b in {-1,1} do for _,c in {-1,1} do
				local q=cf*V(a*p.Size.X/2,b*p.Size.Y/2,c*p.Size.Z/2)
				lo=V(math.min(lo.X,q.X),math.min(lo.Y,q.Y),math.min(lo.Z,q.Z))
				hi=V(math.max(hi.X,q.X),math.max(hi.Y,q.Y),math.max(hi.Z,q.Z))
			end end end
		end
		local extent=hi-lo
		local scale=math.min(6.4/extent.X,3.05/extent.Y,3.54/extent.Z,1)
		local origin=V((lo.X+hi.X)/2,lo.Y,(lo.Z+hi.Z)/2)
		local desk=z+dir*6.06
		local base=F(x,2,desk)*R(0,if dir>0 then math.pi else 0,0)
		for _,p in group:GetChildren() do
			p.Size*=scale
			p.CFrame=base*F((p.CFrame.Position-origin)*scale)*p.CFrame.Rotation
			p.CanCollide=false
		end
		box(bay,"Counter",x,1.85,desk,8.6,.3,4.04,"CB986B",E.Material.Wood)
		box(bay,"Cabinet",x,.92,desk,8.18,1.56,3.74,"263D55")
		for _,s in {-1,1} do
			box(bay,"Panel",x+s*2,.93,desk-dir*1.89,3.84,1.27,.075,"426580")
			box(bay,"Handle",x+s*2,1.23,desk-dir*1.97,1.14,.1,.1,"F4CB78")
		end
		if i==4 or i==6 then
			for _,p in group:GetChildren() do
				if p.Name=="Monitor" then
					local h=p.CFrame.Y-p.Size.Y/2-2
					if h>0 then box(bay,"Stand",p.CFrame.X,2+h/2,p.CFrame.Z,.47,h,.25,"263D55") end
				end
			end
		end
	end
	local root=A.model(map,"ExhibitBays")
	local colors={"F5AE62","FFD578","62EAC7","66C6FF","C6A1FF"}
	local back={"684933","504537","234D52","223D62","382957"}
	-- Keep the nearest school and lab props. Bring the future exhibits inside the windows.
	for _,district in {map.Discovery.Future,map.Discovery.Cosmic} do
		for _,p in district:GetDescendants() do
			if p:IsA("BasePart") and math.abs(p.CFrame.X)>29 and p.CFrame.Z< -374 then
				p.CFrame+=V(-math.sign(p.CFrame.X)*16,0,0)
			end
		end
	end
	for _,side in {-1,1} do
		for i=1,15 do
			local stage=math.ceil(i/3)
			local c=colors[stage]
			local high=if i==1 then -44 else C.boardZ(i)+2
			local low=if i==15 then -545 else C.boardZ(i+1)+2
			local z=(high+low)/2
			local length=high-low
			local g=A.model(root,"Bay"..i..(if side<0 then "L" else "R"))
			box(g,"Backdrop",side*48,17,z,1,34,length,back[stage])
			box(g,"Floor",side*37,0,z,21,.24,length,"516173")
			local roof=box(g,"Canopy",side*37,34,z,22,.6,length,"22354D")
			roof.CastShadow=false
			box(g,"Divider",side*37,17,high,22,34,.52,"2C4058")
			if i==15 then box(g,"End",side*37,17,low,22,34,.52,"2C4058") end
			for _,y in {2.4,18.7} do
				box(g,"Rim",side*27,y,z,.32,.19,length-.54,c,E.Material.Neon)
			end
			box(g,"Trim",side*26.25,10.5,high,.28,16.5,.61,c,E.Material.Neon)
			local bar=box(g,"Wash",side*32,19.5,z,1.6,.3,11,c,E.Material.Neon)
			for _,j in {-4,4} do
				box(g,"Drop cable",side*32,26.68,z+j,.1,14.07,.1,"35405B")
			end
			local lamp=rb.Instance.new("PointLight")
			lamp.Color=bar.Color
			lamp.Brightness=1.35
			lamp.Range=23
			lamp.Shadows=false
			lamp.Parent=bar
		end
	end
end
