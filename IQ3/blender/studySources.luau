-- All models use local coordinates with the reader on the +Z side.
return function(map, library, C, A, rb)
	local V,F,R = rb.Vector3.new,rb.CFrame.new,rb.CFrame.Angles
	local colors = {"FF645D","3985EE","139E85","7651DA","BD4C31","13BED6","374992","8027E7"}
	local stamps = {"ABC","2 + 3 = 5","ATLAS","ORBIT","A – Z","LIBRARY","E = mc²","SEARCH"}
	local navy, ivory, gold = "122441","FFF5DA","FFCC4A"
	for i,v in C.zones do
		local key = "Source"..i
		local old = library:FindFirstChild(key)
		if old then old:Destroy() end
		local m = A.model(library,key)
		local color = colors[i]
		local function part(name,x,y,z,w,h,d,c,angle)
			local p = A.part(m,name,V(w,h,d),F(x,y,z)*R(0,angle or 0,0),c)
			p.CastShadow=false
			return p
		end
		local function printOn(part, title, hex, side)
			local label = A.text(part,title,480,150,0,side or rb.Enum.NormalId.Top)
			label.TextStrokeTransparency=1
			label.TextColor3=rb.Color3.fromHex(hex)
			label.FontFace=rb.Font.new("rbxasset://fonts/families/FredokaOne.json")
			label.Parent.LightInfluence=0
		end
		if i == 8 then
			m.PrimaryPart=part("Chassis",0,.09,0,4.8,.18,2.9,navy)
			part("Hinge",0,.25,-1.25,4.7,.26,.22,color)
			part("Monitor",0,1.6,-1.28,4.84,2.92,.18,navy)
			part("Screen",0,1.6,-1.17,4.55,2.65,.05,"243867")
			printOn(part("Search",0,2.42,-1.12,3.95,.52,.06,"CCFAFF"),"SEARCH",navy,rb.Enum.NormalId.Back)
			for j=1,4 do
				part("Result",-0.25,2-j*.35,-1.12,3.3-j*.32,.115,.05,if j%2==0 then "B4C8FC" else "45F8DF")
			end
			for row=1,3 do
				for col=1,10 do
					part("Key",(col-5.5)*.421,.226,-1+row*.413,.37,.095,.34,if col==1 or col==10 then color else "7196DD")
				end
			end
			part("Space",0,.23,.69,2.68,.1,.33,"35E0F3")
			part("Cursor",1.7,2.42,-1.065,.065,.38,.04,color)
		elseif i == 6 then
			m.PrimaryPart=part("Tablet",0,.12,0,4,.24,3.4,navy)
			part("Glass",0,.249,0,3.75,.04,3.14,"153665")
			printOn(part("Title",0,.28,-1.16,3.25,.04,.52,color),stamps[i],navy)
			for j=1,3 do
				for k=1,2 do
					part("Cover",(j-2)*1.12,.3,k*1.15-1.44,.87,.065,.97,colors[j+3*k-3])
				end
			end
			part("Selector",0,.35,.34,.84,.045,.12,ivory)
		else
			local thick = if i==1 then .09 elseif i==5 then .65 else .31
			local top=thick+.15
			m.PrimaryPart=part("Spine",0,top/2,0,.29,top,3.5,color)
			for _,side in {-1,1} do
				local center=side*1.19
				part("Cover",center,.065,0,2.36,.13,3.52,color)
				part("Paper",center,.14+thick/2,0,2.16,thick,3.28,ivory)
				part("Ribbon",center,top+.014,-1.42,1.97,.04,.16,color)
				for j=1,4 do
					part("Ink",center,top+.01,.32+j*.255,1.84-.15*(j%3),.025,.076,"5C7697")
				end
			end
			printOn(part("Title",1.19,top+.026,-.52,1.98,.04,1.1,color),stamps[i],ivory)
			if i==1 then
				part("Sky",-1.18,top+.028,-.46,1.88,.04,1.4,"6CD7FA")
				part("Grass",-1.18,top+.06,.066,1.88,.04,.36,"52CD74")
				part("House",-1.34,top+.09,-.29,.67,.04,.66,"FFF2BA")
				part("Roof",-1.34,top+.12,-.65,.91,.04,.29,"FF5555")
				part("Sun",-.56,top+.09,-.87,.41,.05,.41,gold)
			elseif i==3 or i==4 then
				part("Ocean",-1.19,top+.032,-.48,1.9,.048,1.48,if i==3 then "409DF6" else "1D1D50")
				for j=1,5 do
					local a=j*1.25
					part("Island",-1.19+math.cos(a)*.58,top+.07,-.48+math.sin(a)*.39,.38,.036,.29,if i==3 then "9DE675" else colors[j],a)
				end
			else
				for j=1,5 do
					part("Bar",-2.1+j*.306,top+.05,.22-j*.113,.193,.065,j*.22,colors[j])
				end
			end
			part("Bookmark",1.97,top+.036,1.56,.16,.055,.69,gold)
			part("Leaf",1.13,top+.2,0,2.2,.024,3.24,"FFF9ED")
		end
		local target=map["Target"..i]
		target.PrimaryPart=nil
		for _,oldPiece in target:GetChildren() do oldPiece:Destroy() end
		local bay=map["Study courts"][string.format("Bay %02d",i)]
		local counter=bay.Counter
		local origin=F(counter.CFrame.Position+V(0,counter.Size.Y/2,0))*R(0,if v[5]>4 then math.pi else 0,0)
		for _,piece in m:GetChildren() do
			if piece.Name~="Leaf" then
				local copy=piece:Clone()
				copy.CFrame=origin*piece.CFrame
				copy.Parent=target
				if piece==m.PrimaryPart then target.PrimaryPart=copy end
			end
		end
		bay.Station.SurfaceGui.TextLabel.Text=v[1].."  ×"..v[3]
		map["Zone"..i].BillboardGui.TextLabel.Text=""
	end
end
