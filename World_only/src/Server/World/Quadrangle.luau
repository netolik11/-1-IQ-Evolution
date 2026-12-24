-- Built on the University clone. Coordinates below are in campus space.
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local ink,stone,gold,brick,glass="19263E","F0E2C3","E7B765","8E4942","30546A"
local departments={
	{"ARCHIVES","573946","B37847","FFCD79"},
	{"ENGINEERING","14384A","197973","73E7CF"},
	{"ASTRONOMY","202340","524488","ACBFFF"},
}
local courses={
	"Literature","History","Philosophy","Law","Economics",
	"Mechanics","Electronics","Robotics","Computation","Energy",
	"Optics","Astrophysics","Satellites","Orbital Lab","Cosmology",
}

return function(uni,C,A)
	local shift=V(C.universityX,0,0)
	local function box(parent,name,size,cf,color,material,solid)
		return A.part(parent,name,size,cf+shift,color,material or M.SmoothPlastic,solid)
	end
	local function sign(part,label,color,ratio)
		local text=A.text(part,label,1080,ratio or 124,0,Enum.NormalId.Back)
		text.TextColor3=Color3.fromHex(color)
		text.TextStrokeTransparency=1
		text.Parent.LightInfluence=0
	end
	local function beam(g,a,b,width,color)
		return box(g,"Brace",V(width,width,(a-b).Magnitude),CFrame.lookAt((a+b)/2,b),color,M.Metal)
	end
	local sky=uni["Sky Academy"]
	sky["Meridian gate"]:Destroy()
	for _,area in {"Schoolyard","Science Hall","Space Academy"} do
		for _,p in sky[area]:GetChildren() do
			if p.Name=="Lane" or p.Name=="Verge" then
				p.Material=M.Slate
				p.Color=Color3.fromHex(if p.Name=="Lane" then "B9C4C9" else "58776B")
			elseif p.Name=="Gold stage" or p.Name=="Carpet border" then
				p.Color=Color3.fromHex(gold)
			else
				p:Destroy()
			end
		end
	end
	for _,district in uni.Discovery:GetChildren() do
		if district.Name~="Sky" then district:Destroy() end
	end
	-- Keep the structural track. Match the inlays and the bays on both sides.
	for _,p in uni["Campus workshops"]:GetDescendants() do
		if p:IsA("BasePart") and p.CFrame.Z< -52 then
			local index=if p.CFrame.Z> -214 then 1 elseif p.CFrame.Z> -374 then 2 else 3
			local style=departments[index]
			local c=({Baseplate=style[2],Marker=style[3],["Guide lamp"]=style[4],["Race stripe"]=style[4]})[p.Name]
			if c then p.Color=Color3.fromHex(c) end
		end
	end
	local plaza=A.model(uni,"Founders Court")
	for _,p in uni.CampusEnclosure:GetChildren() do
		if p.Name=="Wall" then
			p.Material=M.Brick
			p.Color=Color3.fromHex(brick)
		elseif p.Name=="Buttress" or p.Name=="Course" or p.Name=="Final_Sill" then
			p.Color=Color3.fromHex(stone)
		elseif p.Name=="Window" then
			p.Color=Color3.fromHex(if p.CFrame.Y>20 then "E9B982" else glass)
		end
	end
	for _,p in uni["Compass court"]:GetChildren() do
		if p.Name=="Paver" or p.Name=="WalkTile" then
			p.Material=M.Limestone
			p.Color=Color3.fromHex("D6CDBB")
		elseif p.Name=="Rose" then
			p.Color=Color3.fromHex(if p.CFrame.X<C.universityX then ink else gold)
		elseif p.Name=="Sandstone" then
			p.Color=Color3.fromHex("825843")
		end
	end
	-- A college gatehouse with a clear pedestrian span and a glazed upper bridge.
	local function gatehouse(g,z,title,finish)
		local function block(name,x,y,d,w,h,l,c,mat,solid)
			return box(g,name,V(w,h,l),F(x,y,z+d),c,mat,solid)
		end
		for _,side in {-1,1} do
			local x=side*17
			block("Bell tower",x,16,0,8,32,6,brick,M.Brick,true)
			for _,edge in {-3.56,3.56} do
				block("Corner stone",x+edge,16,3.15,.88,32,.68,stone,M.Limestone)
			end
			for _,y in {1,12,24,32} do block("String course",x,y,0,9,.72,7,stone) end
			for _,y in {6.6,18,28} do
				block("Tall window",x,y,3.11,4.4,if y==28 then 5 else 7,.22,glass,M.Glass)
				block("Mullion",x,y,3.28,.23,if y==28 then 5 else 7,.18,stone)
				block("Transom",x,y+.62,3.29,4.4,.22,.17,stone)
			end
			for i=0,3 do block("Copper mansard",x,33+i*1.08,0,9.8-1.85*i,1.1,7.8-1.45*i,"256362",M.Metal) end
			block("Spire",x,39,0,.28,5,.28,gold,M.Metal)
			block("Flag",x+2.15,40.3,0,4.2,1.9,.13,"A52E47",M.Fabric)
			block("Pennant",x,17.8,3.65,3.4,9,.14,"19424B",M.Fabric)
			box(g,"Crest",V(1.55,1.55,.15),F(x,18,z+3.79)*R(0,0,math.pi/4),gold,M.Metal)
			for _,j in {1,2} do
				local cx=side*(8.5+j*1.6)
				block("Pier",cx,8,0,1.17,16,2.1,stone,M.Marble,true)
				for _,y in {.7,15.3} do block("Capital",cx,y,0,1.56,1.4,2.5,gold,M.Metal) end
			end
		end
		block("Bridge",0,21.6,0,26,11,5,ink)
		for i=-4,4 do block("Clerestory",i*2.75,24.17,2.6,2.32,4,.24,"77B6C8",M.Glass) end
		for _,y in {16,21.5,27} do block("Cornice",0,y,0,26,.46,6.56,gold,M.Metal) end
		sign(block("University",0,18.75,2.72,25.5,4.56,.28,ink),title,stone,180)
		for i=0,6 do block("Pediment",0,27.6+i*.78,0,26-3.76*i,.8,5.5,stone,M.Limestone) end
		box(g,"Shield",V(3.9,3.9,.34),F(0,29.6,z+2.93)*R(0,0,math.pi/4),ink)
		sign(block("Monogram",0,29.6,3.15,2.52,2.48,.15,ink),"U",gold,1000)
		if finish then
			block("Great hall",0,16,-9,80,32,8,brick,M.Brick,true)
			block("Entrance",0,8,-4.9,17.5,16,.4,glass)
			for i=-3,3 do block("Door stile",i*2.8,8,-4.6,.23,16,.18,gold) end
			for _,side in {-1,1} do
				for col=1,4 do
					local x=side*(19+4.5*col)
					for row=1,3 do
						block("Gallery",x,9*row-3,-4.85,3.25,6.4,.32,glass)
						block("Sill",x,9*row-6.4,-4.66,3.8,.36,.64,stone)
					end
				end
			end
			block("Hall parapet",0,32,-9,83,1.25,9.55,stone)
		end
	end
	gatehouse(plaza,-40,"MERIDIAN UNIVERSITY",false)
	local hall=sky.Observatory
	for _,child in hall:GetChildren() do child:Destroy() end
	gatehouse(hall,C.schoolZ-1,"UNIVERSITY",true)

	for _,side in {-1,1} do
		for j=0,6 do
			local x=side*(29+j*10.5)
			local cf=F(x,0,-42.3)
			box(plaza,"Faculty bay",V(10.4,17,1.15),cf*F(0,23,0),brick,M.Brick)
			box(plaza,"Window",V(7.8,10,.31),cf*F(0,22,.72),glass)
			box(plaza,"Center bar",V(.36,10,.15),cf*F(0,22,.97),stone)
			box(plaza,"Lintel",V(10.48,.68,1.69),cf*F(0,31.6,0),stone)
			box(plaza,"Pilaster",V(.92,17,.84),cf*F(side*4.81,23,.86),stone)
		end
		for j=0,3 do
			local x=side*(29+j*21)
			local frame=F(x,0,-41.12)
			box(plaza,"Gonfalon",V(4.15,13.25,.17),frame*F(0,21.15,0),if j%2==0 then "1F5E65" else "85364B",M.Fabric)
			box(plaza,"Rod",V(5.1,.22,.31),frame*F(0,27.83,.01),gold,M.Metal)
			box(plaza,"Shield",V(2.38,2.38,.14),frame*F(0,22.99,.12)*R(0,0,.785),gold,M.Metal)
			for _,s in {-1,1} do
				box(plaza,"Chevron",V(2.46,.47,.11),frame*F(s,17.82,.14)*R(0,0,.57*s),gold)
			end
		end
		local name=if side<0 then "RESEARCH LIBRARY" else "FACULTY CLUB"
		sign(box(plaza,"Faculty",V(31,4,.35),F(side*60,29.94,-40.9),ink),name,gold)
	end

	for _,bay in uni.ExhibitBays:GetChildren() do
		local i=tonumber(bay.Name:match("%d+"))
		local side=math.sign(bay.Backdrop.CFrame.X-C.universityX)
		local dept=departments[math.ceil(i/5)]
		local name,wall,accent,glow=table.unpack(dept)
		for _,p in bay:GetChildren() do
			if p.Name=="Rim" or p.Name=="Trim" or p.Name=="Wash" or p.Name=="Final_Tab" then
				p.Color=Color3.fromHex(glow)
			elseif p.Name=="Backdrop" or p.Name=="Canopy" or p.Name=="Divider" then
				p.Color=Color3.fromHex(wall)
			elseif p.Name=="Final_Panel" then
				p.Color=Color3.fromHex(accent)
			end
		end
		bay.Wash.PointLight.Color=Color3.fromHex(glow):Lerp(Color3.fromHex("FFFFEE"),.54)
		local g=A.model(bay,"Exhibit")
		local basis=F(side*37,0,bay.Backdrop.CFrame.Z)*R(0,-side*math.pi/2,0)
		local function piece(n,cf,w,h,l,c,mat)
			return box(g,n,V(w,h,l),basis*cf,c,mat)
		end
		local function rod(a,b,r,color)
			beam(g,basis*a,basis*b,r,color)
		end
		local function label(n,y,str)
			sign(piece(n,F(0,y,4.13),16,1.87,.24,ink),str,glow,128)
		end
		piece("Plinth",F(0,1.87,0),18,3.5,8,wall,M.Slate)
		piece("Inlay",F(0,3.75,0),18.5,.26,8.5,accent,M.Metal)
		label("Course",2.47,string.format("%02d    /    %s",i,string.upper(courses[i])))
		local flip=if (i+(side+1)/2)%2==0 then 1 else -1
		if i<=5 and flip==1 then
			for j=-3,3 do
				local h=5.7+((i+3*j)%5)*1.05
				local x=j*2.1
				piece("Volume",F(x,3.88+h/2,0),2,h,4,({brick,"217369",ink,accent})[(i+j)%4+1],M.Fabric)
				for _,y in {.61,h-1,h-1.5} do
					piece("Foil",F(x,3.88+y,2.03),1.96,.17,.09,gold,M.Metal)
				end
			end
		elseif i<=5 then
			piece("Balance",F(0,9,0),.73,10.24,.73,gold,M.Metal)
			local tilt=(i-3)*.42
			rod(V(-6,13-tilt,0),V(6,13+tilt,0),.48,stone)
			for _,s in {-1,1} do
				local y=13+s*tilt
				for _,dx in {-2,2} do rod(V(6*s,y,0),V(6*s+dx,y-4,0),.12,gold) end
				piece("Pan",F(6*s,y-4,0),4.8,.38,3,glow,M.Metal)
			end
		elseif i<=10 and flip==1 then
			local elbow=V(-5,11+i%3,0)
			local wrist=V(4,13-i%2,0)
			rod(V(-2,4,0),elbow,2,accent)
			rod(elbow,wrist,1.63,stone)
			for _,p in {elbow,wrist,V(-2,5,0)} do
				piece("Pivot",F(p),2.6,2.6,2.9,ink,M.Metal)
				piece("Axle",F(p)*F(0,0,1.5),1.55,1.55,.17,glow,M.Neon)
			end
			for _,s in {-1,1} do
				local knuckle=wrist+V(2*s,-2.8,0)
				rod(wrist,knuckle,.7,gold)
				rod(knuckle,knuckle+V(-.9*s,-1.65,0),.5,stone)
			end
		elseif i<=10 then
			piece("Logic board",F(0,9.63,0),15,11.5,.84,accent,M.Metal)
			piece("Processor",F(0,9.63,.77),6,6,.74,ink)
			sign(piece("Word",F(0,9.63,1.2),5,2,.15,ink),string.format("0x%02X",i*17),glow,400)
			for _,s in {-1,1} do
				for j=-2,2 do
					local l=1.4+((i+j)%3)
					piece("Trace",F(s*(3+l/2),9.63+j*1.1,.54),l,.17,.18,gold,M.Metal)
					piece("Diode",F(s*(3+l),9.63+j*1.1,.59),.42,.42,.19,glow,M.Neon)
				end
			end
		elseif flip==1 then
			for _,x in {-4,4} do rod(V(x,4,1),V(0,10,0),.61,gold) end
			rod(V(0,4,-3),V(0,10,0),.61,gold)
			local axis=F(0,11,0)*R(0,-.32,.34+i%3*.11)
			piece("Refractor",axis,13,2.7,2.7,stone,M.Metal)
			for _,x in {-5.9,3.4,6.2} do piece("Collar",axis*F(x,0,0),.77,3.24,3.24,ink) end
			piece("Objective",axis*F(6.64,0,0),.14,2.7,2.7,glow,M.Neon)
			piece("Ocular",axis*F(-7,0,0),1.2,1,1,gold)
		else
			local orbit=F(0,10.5,0)*R(.22,-.19,(i-13)*.15)
			piece("Bus",orbit,4,5,4,gold,M.Metal)
			piece("Radiator",orbit*F(0,0,2.13),3.4,3.4,.27,ink)
			piece("Sensor",orbit*F(0,0,2.33),1.74,1.74,.21,glow,M.Neon)
			piece("Spar",orbit,17,.47,.47,stone)
			for _,s in {-1,1} do
				for j=1,4 do
					piece("Cells",orbit*F(s*(2.72+j*1.63),0,0),1.54,4.7,.28,"3367A1",M.Glass)
				end
				piece("Busbar",orbit*F(s*6.8,0,.18),6.52,.14,.13,stone)
			end
		end
		if side<0 then
			local title=string.format("%s    /    %02d",name,i)
			local plate=box(plaza,"Department",V(23,2.38,.46),F(0,20,C.boardZ(i)+1.05),wall)
			sign(plate,title,glow,111)
			for _,s in {-1,1} do
				box(plaza,"Bracket",V(.44,1,.46),F(10*s,18.68,C.boardZ(i)+1.12),accent,M.Metal)
			end
		end
	end
end
