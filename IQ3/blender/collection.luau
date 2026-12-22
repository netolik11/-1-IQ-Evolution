-- One local-space pattern for the shop, the library preview and the wearable.
return function(map, library, A, rb)
	local V,F,R = rb.Vector3.new, rb.CFrame.new, rb.CFrame.Angles
	local M, rgb = rb.Enum.Material, rb.Color3.fromHex
	local brass,linen,ink = "FFBE43","FFF1CD","182644"
	local colors = {
		false, {"9C2848","FFD466"}, {"163A79","58D4ED"}, {"536332","EF9D38"},
		{"EAF8F6","13C8AD"}, {"133063","51E5FF"}, {"922566","FFA7AB"},
		{"175449","AAE861"}, {"FFDBA3","D34433"}, {"412761","FA7454"},
		{"B05B2F","FFD252"}, {"362083","9AC8FF"}, {"BDDCEC","F23A74"},
		{"12657B","5AFBF3"}, {"414359","FFD862"},
	}
	local function tailor(m,i,wearable)
		if m:GetAttribute("Pattern")==i then return end
		local coat,trim=unpack(colors[i])
		local torso=if wearable then F() else m.Torso.CFrame
		local source=if wearable then m.Jacket.Color else m.Torso.Color
		for _,p in m:GetChildren() do
			if p.Color==source or p.Name=="Lab coat" then
				p.Color=rgb(coat)
				p.Material=M.Fabric
			elseif p.Name=="Cuff" or p.Name=="Tie" or p.Name=="Patch" then
				p.Color=rgb(trim)
			elseif p.Name=="Field pack" then
				p.Color=rgb(ink):Lerp(rgb(coat),.46)
			end
		end
		local function add(name,x,y,z,w,h,d,c,angle,mat)
			local head=name:sub(1,2)=="H_"
			local pivot=if head and not wearable then torso*F(0,1.66,0) else torso
			local p=A.part(m,name,V(w,h,d),pivot*F(x,y,z)*R(0,0,angle or 0),c,mat)
			p.CanQuery,p.CastShadow=false,false
			return p
		end
		local function apron(color)
			add("Apron",0,-.18,-.78,1.47,1.48,.088,color)
			add("Bib",0,.37,-.84,1.12,.31,.06,trim)
			add("Pocket seam",0,-.43,-.85,1.1,.28,.06,coat)
			for s=-1,1,2 do add("Strap",s*.55,.69,-.78,.15,.66,.08,color,-s*.23) end
		end
		local function hood(c)
			for s=-1,1,2 do
				add("Mantle",s*.49,.68,-.77,1.18,.46,.16,c,s*.34)
				add("Binding",s*.49,.45,-.85,1.12,.085,.07,trim,s*.34)
			end
		end
		local function cap(c,w)
			add("H_Brim",0,.62,0,w,.16,1.84,c)
			add("H_Cap",0,.88,0,1.54,.45,1.49,c)
			add("H_Braid",0,.8,0,1.58,.13,1.53,trim)
		end
		local function goggles()
			for s=-1,1,2 do
				add("H_Rim",s*.36,.04,-.84,.66,.45,.12,ink)
				add("H_Glass",s*.36,.04,-.91,.51,.32,.04,trim).Transparency=.61
			end
			add("H_Bridge",0,.07,-.84,.18,.09,.1,brass)
		end
		if i==2 then -- Newton: court wig and waterfall cravat
			for s=-1,1,2 do
				for j=0,3 do add("H_Ringlet",s*(.81+j*.044),.43-j*.27,.05,.37,.31,1.04,linen,s*.12) end
				add("Tails",s*.49,-.91,.54,.91,.88,.16,coat,s*.09)
			end
			for j=1,3 do add("Cravat",0,1-j*.246,-.86,.91-j*.12,.28,.1,linen) end
		elseif i==3 then -- Galileo: scholarly cap and telescope
			hood("245EB2")
			cap(ink,2.09)
			add("H_Tassel",.96,.28,-.58,.16,.68,.19,brass)
			for j=0,2 do add("Lens tube",-1.03,.23+j*.61,1.15,.49,.62,.49,if j==1 then ink else brass,.05) end
			add("Objective",-1.12,1.8,1.15,.62,.14,.62,trim,0,M.Neon)
		elseif i==4 then -- Darwin: field pack, blanket roll and map pockets
			for s=-1,1,2 do
				add("Bellows",s*.56,-.28,-.83,.68,.8,.27,"A77138")
				add("Flap",s*.56,-.08,-.98,.73,.25,.08,trim)
				add("Roll strap",s*.67,1.14,1.02,.21,.72,.77,"713C29")
			end
			add("Bedroll",0,1.14,1.02,2.54,.68,.73,"E0B963")
			add("H_Sunshade",0,.62,0,2.44,.13,2.18,"C89446")
		elseif i==5 then -- Curie: lead apron, sample caddy
			apron("146477")
			add("H_Coif",0,.59,.32,1.62,.42,1.23,ink)
			add("H_Bun",0,.89,.77,.86,.72,.79,ink,.18)
			for s=-1,1,2 do
				add("Canister",s*.87,.37,1.12,.4,1.74,.52,trim)
				add("Seal",s*.87,1.22,1.12,.46,.23,.57,linen)
			end
		elseif i==6 then -- Tesla: isolated twin coil towers
			for s=-1,1,2 do
				add("Insulator",s*1.04,1.07,.93,.23,2.2,.32,ink)
				for j=0,3 do add("Coil",s*1.04,1.13+j*.22,.93,.48,.13,.5,"EF813E",0,M.Metal) end
				add("Terminal",s*1.04,2.12,.93,.6,.23,.62,trim,0,M.Neon)
			end
			add("H_Lamp",0,.44,-.82,.58,.31,.18,brass)
			add("H_Bulb",0,.44,-.93,.32,.19,.08,trim,0,M.Neon)
		elseif i==7 then -- Lovelace: fan collar and punched tape
			hood("531A56")
			for j=-3,3 do
				add("Ruff",j*.36,1.14+.23*math.abs(j),.73,.44,1,.23,if j%2==0 then trim else linen,-j*.22)
				add("Punch",j*.22,-.56,-.87,.11,.14,.05,ink)
			end
			add("Tape",0,-.56,-.8,1.8,.32,.09,linen)
			add("H_Ribbon",.82,.81,.04,.47,.91,.28,trim,-.52)
		elseif i==8 then -- Mendel: botanical stole and climbing leaves
			for s=-1,1,2 do
				add("Stole",s*.57,0,-.8,.34,2.12,.1,linen)
				add("Vine",s*.83,.69,1.03,.11,2.43,.13,"498430",-s*.14)
				for k=0,2 do add("Leaf",s*(1.19-.24*(k%2)),1.36+k*.29,1.04,.62,.3,.23,if k==1 then "3DBB68" else trim,s*.7) end
			end
		elseif i==9 then -- Mendeleev: chemical rack and element tile
			apron("823C34")
			for j=-2,2 do
				add("Reagent",j*.45,.86,1.12,.36,1.17+.21*(j%2),.4,({"D94840","FFAB23","2B9AAC","56CD7B","914CAF"})[j+3])
				add("Stopper",j*.45,1.54+.105*(j%2),1.12,.3,.21,.31,brass)
			end
			for s=-1,1,2 do add("H_Locks",s*.79,.01,.27,.32,1.55,1.06,"D9D0BF",s*.1) end
		elseif i==10 then -- Faraday: horseshoe magnet
			goggles()
			for s=-1,1,2 do
				add("Pole",s*1.03,1.2,1.08,.44,1.57,.45,trim)
				add("End cap",s*1.03,2.03,1.08,.48,.45,.48,linen)
			end
			add("Yoke",0,.46,1.08,2.48,.45,.45,trim)
			add("Harness",0,.06,-.83,2.22,.34,.1,trim,.67)
		elseif i==11 then
			add("Toga",0,0,-.82,2.4,.82,.13,linen,.73)
			add("Toga hem",.17,-.25,-.9,2.35,.13,.06,trim,.73)
			for s=-1,1,2 do for j=0,2 do add("H_Laurel",s*(.65+j*.14),.47+j*.2,-.29,.19,.48,.25,trim,-s*.71) end end
		elseif i==12 then
			hood("5628A1")
			cap(coat,1.96)
			for j=0,7 do
				local a=j*math.pi/4
				add("Orrery",math.cos(a)*1.41,.65+math.sin(a)*1.41,1.49,.13,1.21,.13,brass,a,M.Metal)
			end
			add("Moon",1.05,1.64,1.5,.46,.46,.46,trim,.5,M.Neon)
		elseif i==13 then
			apron("392357")
			add("H_Band",0,.48,0,1.76,.21,1.72,trim)
			for j=0,5 do
				add("Diffraction",0,-.73+j*.35,1.47,1.85,.15,.13,if j%2==0 then trim else "72FDEA",.55*math.sin(j*1.17))
			end
			add("Film cassette",-.99,.91,1.02,.45,1.94,.56,ink)
			add("Film edge",-.99,1.69,1.02,.49,.23,.61,trim)
		elseif i==14 then
			goggles()
			add("Speech arm",1.01,.6,-.66,.14,1.38,.18,ink)
			add("Speech display",.79,1.16,-1,.96,.55,.14,ink)
			for j=0,4 do add("Spectrum",.46+.16*j,1.15,-1.09,.08,.11+.23*math.abs(math.sin(j)),.04,trim,0,M.Neon) end
			add("Shawl",0,.76,-.78,1.84,.29,.15,"AC3742")
		elseif i==15 then
			for s=-1,1,2 do
				for j=0,3 do add("H_Tuft",s*(1.12-.15*j),.31+j*.18,.07,1.02,.3,.93,linen,s*(.24+j*.17)) end
				add("H_Whisker",s*.21,-.25,-.83,.47,.16,.13,linen,-s*.18)
			end
			add("Pullover",0,-.51,-.8,1.97,.97,.13,"9D4933")
			add("Cable knit",0,-.86,-.88,2,.16,.09,trim)
		end
		m:SetAttribute("Pattern",i)
	end
	for i=2,15 do
		local stands=map["Honor stands"]
		local suit,preview=library["Uniform"..i],library["Look"..i]
		tailor(suit,i,true)
		-- Share the mannequin's coiffure without covering the evolving IQ face.
		if not suit:GetAttribute("Coiffure") then
			suit:SetAttribute("Coiffure",true)
			local hair={Hair=true,Locks=true,Sweep=true,Fringe=true,["Tied hair"]=true,Comb=true,Temple=true,Curl=true,Flyaway=true}
			for _,part in suit:GetChildren() do
				if part.Name:sub(1,2)=="H_" and hair[part.Name:sub(3)] then part:Destroy() end
			end
			for _,part in preview:GetChildren() do
				if not hair[part.Name] then continue end
				local tuft=part:Clone()
				tuft.Name="H_"..part.Name
				tuft.CFrame=(preview.Torso.CFrame*F(0,1.66,0)):Inverse()*part.CFrame
				tuft.CanQuery,tuft.CanCollide,tuft.CanTouch=false,false,false
				tuft.Parent=suit
			end
		end
		tailor(library["Look"..i],i,false)
		tailor(stands:FindFirstChild(string.format("Look %02d",i)) or stands["Look"..i],i,false)
	end
end
