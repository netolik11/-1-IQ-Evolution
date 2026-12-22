-- Bake everything into the place; no client part generation or texture requests.
return function(map,C,A,rb)
	if map:FindFirstChild("Campus workshops") then return end
	local root=A.model(map,"Campus workshops")
	local M,N=rb.Enum.Material,rb.Enum.NormalId
	local V,F,R=rb.Vector3.new,rb.CFrame.new,rb.CFrame.Angles
	local rgb=rb.Color3.fromHex
	local navy,ivory,amber,mint="162B52","FFF4D9","FFAE24","44EBD7"
	local group=root
	local function block(name,x,y,z,w,h,d,color,mat,turn)
		local p=A.part(group,name,V(w,h,d),F(x,y,z)*(turn or F()),color,mat or M.Plastic)
		p.CanQuery=false
		p.CastShadow=h>.36 and mat~=M.Neon
		return p
	end
	local function plate(x,y,z,w,h,d,c)
		local p=block("Baseplate",x,y,z,w,h,d,c)
		p.TopSurface=rb.Enum.SurfaceType.Studs
		return p
	end
	-- Larger connectors keep their relief even with surface textures disabled.
	local function peg(x,y,z,c)
		local p=block("Stud",x,y,z,.19,.69,.69,c,M.Plastic,R(0,0,math.pi/2))
		p.Shape=rb.Enum.PartType.Cylinder
	end
	local function light(p,c,range)
		local lamp=rb.Instance.new("PointLight")
		lamp.Color=rgb(c)
		lamp.Range=range
		lamp.Brightness=1.16
		lamp.Shadows=false
		lamp.Parent=p
	end
	local function sign(p,text,face)
		local label=A.text(p,text,600,120,0,face)
		label.Parent.LightInfluence=.12
		label.Parent.MaxDistance=89
		label.FontFace=rb.Font.new("rbxasset://fonts/families/GothamSSm.json",rb.Enum.FontWeight.Bold)
	end
	group=A.model(root,"Maker court")
	for _,p in map:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		if p.Name=="Lawn" then
			p.Color=rgb("79CB58")
		elseif p.Name=="Lane" or p.Name=="Knee" or p.Name=="Gate trim" or p.Name=="Verge" then
			local k=math.clamp(1+math.floor((-p.CFrame.Position.Z-56)/96),1,5)
			p.Color=rgb((if p.Name=="Verge" then {"DCB68A","D0B8A3","91C3C6","769BBB","625985"} else {"EF9442","F4C765","43D6D1","67BFE9","D6B1FF"})[k])
			if p.Name=="Lane" then p.Material=M.Plastic end
		elseif p.Name=="Paver" then
			p.Material=M.Plastic
			p.TopSurface=rb.Enum.SurfaceType.Studs
			p.Color=rgb(if math.floor((p.CFrame.Position.X+p.CFrame.Position.Z)/8)%2==0 then "B2CEC9" else "E7E4D8")
		elseif p.Name=="Steps" or p.Name=="Terrace" or p.Name=="Apron" then
			p.Material=M.Plastic
			p.TopSurface=rb.Enum.SurfaceType.Studs
			if p.Name=="Terrace" then p.Color=rgb("7997C9") end
		elseif p.Name=="Garden wall" then
			p.Color=rgb("307B68")
		end
	end
	-- Each workbench stands behind the training target, opposite its entrance.
	for i,v in C.zones do
		local x,z=v[4],v[5]
		local s=if z>4 then 1 else -1
		local c=({"FF8352","FFBA30","FFB228","24B6EE","24D4B6","428BFF","D27DFF","8559FF"})[i]
		local back=z+s*8.42
		for _,t in {-1,1} do
			block("Post",x+t*5.22,3.54,back,.63,7.22,.91,navy)
			plate(x+t*5.22,7.19,back,1.1,.5,1.34,c)
			peg(x+t*5.22,7.51,back,ivory)
			block("Beacon",x+t*5.22,4,back-s*.49,.29,3,.1,c,M.Neon)
			plate(x+t*4.89,.145,z,1.34,.09,13.66,c)
		end
		block("Number frame",x,6.38,back,10.12,1.99,.83,c)
		sign(block("Station",x,6.38,back-s*.45,9.61,1.53,.19,navy),
			string.format("%02d   /   %s",i,string.upper(v[1])),if s>0 then N.Front else N.Back)
		light(block("Strip",x,5.29,back-s*.31,7,.13,.62,ivory,M.Neon),ivory,13)
		block("Tool chest",x,1.04,back,8,2.2,1.45,navy)
		plate(x,2.26,back,8.46,.28,1.7,ivory)
		for t=-1,1 do
			block("Drawer",x+t*2.55,1.08,back-s*.77,2.31,1.7,.16,c)
			block("Pull",x+t*2.55,1.45,back-s*.9,1.12,.13,.16,ivory)
			local h=1.25+t*.4
			if i<4 then
				block("Binder",x+t*.87,2.42+h/2,back,.74,h,1,c,nil,R(0,0,t*.088))
			elseif i==5 then
				block("Reagent",x+t*1.38,2.9,back,.85,.94,.85,if t==0 then amber else mint,M.Neon)
				block("Neck",x+t*1.38,3.62,back,.37,.57,.41,ivory)
			else
				block("Module",x+t*2,3.23,back,1.8,1.65,.86,navy)
				block("Readout",x+t*2,3.32,back-s*.45,1.47,1.04,.09,c,M.Neon)
			end
		end
	end
	group=A.model(root,"Merit gallery")
	for i=1,15 do
		local stand=map["Look"..i].CFrame.Position
		local x,y,z=stand.X+2,stand.Y-3,stand.Z
		local c=if i==1 then mint else (map["Honor stands"]:FindFirstChild(string.format("Look %02d",i)) or map["Honor stands"]["Look"..i]).Tie.Color:ToHex()
		plate(x,y+.045,z,8.7,.13,8.82,navy)
		for _,s in {-1,1} do
			block("Guide",x,y+.15,z+s*4,8.7,.09,.18,c,M.Neon)
			peg(x-3.89,y+.21,z+s*3.52,c)
		end
		-- Line the risers, with an open view of the next tier.
		if i>5 then
			local rise=x-8.53
			block("Riser",rise,y-1.56,z,.22,2.92,9.85,navy)
			block("Trim",rise-.14,y-.34,z,.09,.24,9.83,c,M.Neon)
			sign(block("Index",rise-.14,y-1.67,z,.11,1.67,6.42,"294B7A"),string.format("FELLOW   %02d",i),N.Left)
		end
		if i%5==3 then light(block("Footlight",x-4,y+.17,z,.33,.12,3,ivory,M.Neon),ivory,12) end
	end
	group=A.model(root,"Compass walk")
	for _,s in {-1,1} do
		for j=0,3 do
			local z=-17.8-j*7.87
			plate(s*6.82,.145,z,1.83,.088,7.65,navy)
			block("Lane",s*5.82,.16,z,.23,.1,7.66,amber)
			for _,k in {-1,1} do peg(s*6.82,.23,z+k*2.4,"376094") end
		end
		local x=s*12.68
		block("Banner post",x,7,-17,.72,14,.72,navy)
		plate(x,14.13,-17,1.36,.47,1.3,amber)
		block("Finial",x,14.7,-17,.81,.81,.81,ivory,M.Neon,R(0,0,.785))
		block("Yardarm",x+s*2.24,13.26,-17,5.61,.31,.48,amber)
		local flag=if s<0 then "EF5935" else "007FA5"
		block("Pennant",x+s*2.61,9.93,-17,4.1,6.5,.22,flag)
		for t=-1,1,2 do
			block("Chevron",x+s*2.61+t*.96,7.57,-16.83,2.28,.49,.15,ivory,nil,R(0,0,t*.46))
		end
		sign(block("Direction",x+s*2.61,10.48,-16.84,3.99,2.25,.12,flag),if s<0 then "STUDY" else "PETS",N.Back)
		light(block("Bollard",x,2.6,-17,1.18,.82,1.18,ivory,M.Neon),"FFE7BA",12)
	end
	-- A deck outside the playable garden hides the finite baseplate on wide lenses.
	group=A.model(root,"Green belt")
	block("Meadow",0,-3.15,-263,850,1.8,1240,"59A978",M.Grass)
	for s=-1,1,2 do
		for j=0,9 do
			local z=67-j*69
			local h=17+(j*17)%27
			local x=s*(if j<2 then 140 else 117)
			block("Cliff",x,h/2-6,z,39,h,72,"427E99",M.Slate)
			plate(x,h-5,z,40,2.18,72,"68B46C")
		end
		for j=0,4 do
			local x=s*(11+23*j)
			local h=12+(j*7)%13
			block("Library wing",x,h/2-2,76,23,h,15,"3E6990",M.Brick)
			plate(x,h-1.8,76,23.4,1,16,ivory)
			for b=-1,1 do block("Window",x+b*6.7,h-6,68.38,4.6,4,.31,"88D4E3",M.Glass) end
		end
	end
	local accents={"ED913C","EAB04B","39D8B6","5FB7FF","DEA2FF"}
	for i=1,15 do
		local zone=math.ceil(i/3)
		local z=C.boardZ(i)-19.9
		local c=accents[zone]
		if i%3==1 then group=A.model(root,({"Varsity","Library walk","Reactor","Sky bridge","Orbital dock"})[zone]) end
		for _,s in {-1,1} do
			plate(s*8,.149,z+3,2.75,.083,30.8,({"AC553C","70413E","175778","2A5595","453880"})[zone])
			block("Race stripe",s*6.42,.17,z+3,.26,.087,30.8,c,M.Neon)
			plate(s*23.7,.15,z+3,3.45,.096,31.72,navy)
			local x=s*25.28
			block("Service pier",x,5,z,1.16,10,3.25,navy)
			plate(x,10.02,z,1.42,.66,3.62,c)
			sign(block("Marker",x-s*.63,7.49,z,.16,2.59,3.02,navy),string.format("%02d",i),if s>0 then N.Left else N.Right)
			if zone<=2 then
				for t=-1,1 do block("Bleacher",s*(28.56+t*1.28),2.6+t*.83,z,1.65,.66,13,if t==0 then ivory else c) end
				for t=-1,1,2 do block("Varsity",x-s*.62,4,z+t*.59,.18,2.1,.42,c,nil,R(t*.57,0,0)) end
			elseif zone<=4 then
				for t=0,1 do
					block("Conduit",s*25.54,2.94+1.43*t,z+3,.71,.74,32,if t==0 then amber else mint,M.Metal)
					block("Collar",s*25.54,2.94+1.43*t,z+7,.92,.96,.78,navy)
				end
				for j=0,2 do block("Vent",x-s*.69,5.21-j*.49,z,.22,.21,2.36,mint,M.Neon) end
			else
				block("Fin",x,11,z,1,6,1,ivory,nil,R(-.34,0,0))
				block("Star",x,14.18,z-1.09,1.26,1.78,1.78,amber,M.Neon,R(.785,0,0))
				block("Spine",x-s*.62,3.53,z,.16,4,.51,c,M.Neon)
			end
			if i%3==1 or i==15 then
				light(block("Guide lamp",x-s*.68,9.26,z,.21,.41,3,ivory,M.Neon),c,16)
			end
		end
	end
	for _,s in {-1,1} do
		for j=1,3 do
			plate(s*7.1,.24,C.schoolZ+4+j*2,3.3,.15,1.81,amber)
			peg(s*7.1,.39,C.schoolZ+4+j*2,ivory)
		end
	end
end
