return function(map,lib,A,rb)
	local V,F,E=rb.Vector3.new,rb.CFrame.new,rb.Enum
	local function drop(parent,n)
		local p=parent:FindFirstChild(n)
		if p then p:Destroy() end
	end
	local sky,work=map["Sky Academy"],map["Campus workshops"]
	for _,n in {"Courtyard","Promenade","Library walk","Hall of scholars"} do drop(sky,n) end
	for _,n in {"Gardens","Graduation arch","Rebirth","Dimension","Nexus","Wayfinding"} do drop(map,n) end
	for _,n in {"Laureate","Commons"} do drop(map.Discovery,n) end
	if map.Discovery:FindFirstChild("Coach") then
		drop(lib,"Coach")
		map.Discovery.Coach.Parent=lib
	end
	for _,p in work:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide=false
			if p.Parent.Name=="Compass walk" and not table.find({"Lane","Baseplate"},p.Name)
				or p.Parent.Name=="Maker court" and not table.find({"Post","Baseplate","Strip","Beacon","Number frame","Station"},p.Name)
				or p.Parent.Name=="Merit gallery" and table.find({"Index","Stud","Riser","Trim"},p.Name) then p:Destroy() end
		end
	end
	for _,g in {sky,map.Discovery,map["Study courts"],map.Hatchery,map["Honor stands"],map["Compass court"],map["Student services"]} do
		for _,p in g:GetDescendants() do
			if p:IsA("BasePart") then
				p.CanCollide=table.find({"Terrace","Lawn","Pedestal","Plinth"},p.Name)~=nil
				if not p.CanCollide then p.CanQuery=false end
			end
		end
	end
	for _,p in map:GetChildren() do
		local tag=p:FindFirstChildOfClass("BillboardGui")
		if tag then
			if p.Name:match("^Look") or p.Name:match("^Zone") or p.Name:match("^Egg") then tag.MaxDistance=19 end
			if p.Name:match("^Symbol") then tag.MaxDistance=8 end
		end
	end
	-- Remove coincident shell facets in both the plaza and viewport templates.
	local function cleanEgg(group)
		local seen={}
		for _,p in group:GetChildren() do
			if p.Name~="Crown" and p.Name~="Base" then continue end
			local key=p.Name..tostring(p.CFrame)..tostring(p.Size)
			local other=seen[key]
			if other and other.CFrame==p.CFrame and other.Size==p.Size then
				p:Destroy()
			else seen[key]=p end
		end
	end
	for _,g in map.Hatchery:GetChildren() do cleanEgg(g) end
	for i=1,5 do cleanEgg(lib["Egg"..i]) end
	for _,p in map["Student services"]:GetChildren() do
		if p.Name=="Path" and p.CFrame.X>0 and p.CFrame.Z> -26.6 then p:Destroy() end
	end
	-- Keep the plaza walkways matte, with shallow joints and a muted edge.
	for _,p in map["Compass court"]:GetChildren() do
		if p.Name=="Paver" or p.Name=="Sandstone" or p.Name=="Next" then
			p.Material=E.Material.SmoothPlastic
			p.TopSurface=E.SurfaceType.Smooth
			p.Color=rb.Color3.fromHex(({Paver="ADB9B9",Sandstone="87999E",Next="628294"})[p.Name])
		end
	end
	for _,p in work["Compass walk"]:GetChildren() do
		p.TopSurface=E.SurfaceType.Smooth
		p.Material=E.Material.SmoothPlastic
		p.Color=rb.Color3.fromHex(if p.Name=="Lane" then "A4AEAC" else "80969B")
	end
	local function gate(parent,name,x,z,title)
		local g=A.model(parent,name)
		local facade=lib.CollegeGate:Clone()
		for _,piece in facade:GetChildren() do
			piece.CFrame+=V(x,0,z)
			if piece.Name=="Stone" or piece.Name=="Plinth" or piece.Name=="Lintel" then
				piece.CanQuery=true
				piece.CanCollide=true
			end
			for _,gui in piece:GetChildren() do
				if gui:IsA("SurfaceGui") then gui.TextLabel.Text=title end
			end
			piece.Parent=g
		end
		facade:Destroy()
		local door=A.part(g,"Portal",V(10,10,.32),F(x,5,z),"30BBBD",E.Material.Neon)
		door.Transparency=.42
		local prompt=rb.Instance.new("ProximityPrompt")
		prompt.ActionText="Travel"
		prompt.ObjectText=title
		prompt.MaxActivationDistance=8
		prompt.RequiresLineOfSight=false
		prompt.Parent=door
	end
	gate(map,"Dimension",21,-26,"UNIVERSITY")
	local world=A.model(map,"Nexus")
	gate(world,"Return",2000,39,"CAMPUS")
	gate(world,"Finish",2000,-51,"CAMPUS")
	local function slab(name,x,y,z,w,h,d,c)
		return A.part(world,name,V(w,h,d),F(2000+x,y,z),c,nil,true)
	end
	slab("Floor",0,-1,-7,60,2,102,"202346")
	for _,s in {-1,1} do
		slab("Wall",31*s,19,-7,2,38,106,"302759")
		slab("Wall",0,19,-7+52*s,60,38,2,"302759")
		for i=-2,2 do
			local x,z=2000+25*s,i*19-7
			local h=14+7*math.cos(i*4+s)
			A.part(world,"Prism",V(4,h,4),F(x,h/2,z)*rb.CFrame.Angles(0,.78,0),"5943AA",E.Material.Glass,true)
			A.part(world,"Beacon",V(3,.4,3),F(x,h+.75,z),"70FAF2",E.Material.Neon)
		end
	end
	slab("Roof",0,39,-7,60,2,102,"141837")
	for i=0,8 do
		local h=1.5+math.min(i,8-i)*1.5
		local x,z=6*math.sin(i*math.pi/4),24-i*8
		local step=slab("Step"..i,x,h/2,z,10,h,6,"52488C")
		step.TopSurface=E.SurfaceType.Studs
		A.part(world,"Edge",V(10,.23,.08),F(2000+x,h-.2,z+3.05),"50F7E0",E.Material.Neon)
		A.text(step,tostring(i+1),250,150,0,E.NormalId.Top)
	end
	for i=1,4 do
		local lamp=A.part(world,"Lamp",V(14,.4,2),F(2000,35,50-i*23),"A7C8FF",E.Material.Neon)
		local l=rb.Instance.new("PointLight")
		l.Range=52
		l.Brightness=2
		l.Parent=lamp
	end
end
