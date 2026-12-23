-- Client only. A single clock drives scenery, transitions and costume props.
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local tau=math.pi*2
local rgb=Color3.fromHex
local tint={"FFA041","F7C957","52DAAF","61BFFF","CF91FF"}
local mathText={"+","π","×","√","Σ","÷","∞"}
return function(map,A,U,campus)
	local fx=A.model(workspace,"Campus life")
	local pool,active={},{}
	local env={}
	local function take(cf,size,color,caption)
		local p=table.remove(pool)
		if not p then
			p=A.part(nil,"Glyph",size,cf,color)
			p.CastShadow=false
			local label=A.text(p,"",35,19,.36)
			label.Parent.MaxDistance=43
		end
		p.CFrame,p.Size,p.Color=cf,size,rgb(color)
		p.Transparency=0
		p.Material=Enum.Material.SmoothPlastic
		p.Shape=Enum.PartType.Block
		p.BillboardGui.Size=UDim2.fromOffset(35,19)
		p.BillboardGui.TextLabel.TextColor3=rgb("FFFFFF")
		p.BillboardGui.Enabled=caption~=nil
		p.BillboardGui.TextLabel.Text=caption or ""
		p.BillboardGui.TextLabel.TextTransparency=0
		p.BillboardGui.TextLabel.TextStrokeTransparency=.16
		p.Parent=fx
		return p
	end
	local function release(p)
		p.Parent=nil
		if #pool<66 then table.insert(pool,p) else p:Destroy() end
	end
	local function pulse(cf,c,n)
		if #active>50 or campus.reduced() then return end
		for i=0,n do
			local p=take(cf,if i==0 then V(.08,.3,.3) else V(.24,.24,.24),c,if i~=0 then mathText[i%7+1] else nil)
			if i==0 then p.Shape=Enum.PartType.Cylinder end
			table.insert(active,{part=p,frame=cf,start=os.clock(),i=i,angle=tau*i/n})
		end
	end
	function env.impact(face,index,broken)
		local z=face.Size.Z*.5+.09
		pulse(F(face.Position+V(0,0,1.2)),if broken then tint[math.ceil(index/3)] else "57DA8B",if broken then 7 else 3)
		for j=-1,1,2 do
			for k=0,2 do
				local cf=face.CFrame*F(j*(2+k*.63),1.3-k*.87,z)*R(0,0,j*(if k%2==0 then .96 else .16))
				local p=take(cf,V(.085,1.31,.08),"DEFFEA")
				table.insert(active,{part=p,frame=cf,start=os.clock(),i=-1})
			end
		end
	end
	local function observe(row,obj,fn)
		table.insert(row,{obj,obj:GetPivot(),fn})
	end
	local animated={}
	local district=map:WaitForChild("Discovery")
	local function bob(cf,t) return cf*F(0,.63*math.sin(t),0)*R(0,t*.65,0) end
	local function step(cf,t) return cf*F(0,0,2*math.sin(t*.5)) end
	for _,p in district:GetDescendants() do
		if p.Name=="Rotor" then observe(animated,p,function(cf,t) return cf*R(0,0,t*1.67) end)
		elseif p.Name=="Bubble" then observe(animated,p,function(cf,t) return cf*F(0,2.7*math.sin(t*1.61),0) end)
		elseif p.Name=="Hologram" or p.Name=="Planet" then observe(animated,p,bob)
		elseif p.Name=="Servo" then observe(animated,p,function(cf,t) return cf*R(.14*math.sin(t),0,0) end)
		elseif p.Name=="Coach" then observe(animated,p,step)
		elseif p.Name:match("^Drift") then observe(animated,p,function(cf,t) return cf*F(8*math.sin(.12*t),0,0) end) end
	end
	for _,p in map:WaitForChild("PetWorks"):GetChildren() do
		if p.Name=="Scanner" then
			observe(animated,p,function(cf,t) return cf*F(0,1.31*math.sin(t*1.5),0) end)
		elseif p:IsA("Model") and p.Name:match("^Pet") then
			observe(animated,p,function(cf,t) return cf*F(0,.12*math.sin(t*2),0)*R(0,.21*math.sin(t),0) end)
		end
	end
	local rows={}
	local function clear(char)
		local row=rows[char]
		if not row then return end
		for _,p in row.parts do release(p) end
		rows[char]=nil
	end
	game:GetService("RunService").RenderStepped:Connect(function()
		local t=os.clock()
		local quiet=campus.reduced() or U.inCinema
		local cam=workspace.CurrentCamera
		if not cam then return end
		local eye=cam.CFrame.Position
		for i=#active,1,-1 do
			local q=active[i]
			local p=q.part
			local a=(t-q.start)/1.12
			if a>=1 or quiet then
				release(p)
				table.remove(active,i)
			else
				if q.i==0 then
					p.Size=V(.06,.31+9*a,.31+9*a)
					p.CFrame=q.frame*R(0,0,math.pi/2)
				elseif q.i==-2 and q.root.Parent then
					p.CFrame=q.root.CFrame*F(0,4.95+a,0)
				elseif q.i>0 then
					p.CFrame=q.frame*R(0,q.angle+a,0)*F(2.5*a,4*a,0)*R(0,0,4*a)
				end
				p.Transparency=if q.i==0 then .64+.36*a else a
				local l=p.BillboardGui.TextLabel
				l.TextTransparency=if q.i==-2 then math.clamp((a-.7)/.3,0,1) else a
				l.TextStrokeTransparency=.16+.84*a
			end
		end
		for _,r in animated do
			local near=not quiet and (r[2].Position-eye).Magnitude<125
			if near then r[1]:PivotTo(r[3](r[2],t))
			elseif r[4] then r[1]:PivotTo(r[2]) end
			r[4]=near
		end
		for char,row in rows do
			if not char.Parent or row.player.Character~=char then clear(char) end
		end
		for _,player in game.Players:GetPlayers() do
			local char=player.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local level=char and char:GetAttribute("IQLevel")
			if not root or not level then continue end
			local dist=(root.Position-eye).Magnitude
			local id=char:GetAttribute("Scholar") or 1
			local row=rows[char]
			local show=not quiet and dist<54 and dist>2.4 and (player==game.Players.LocalPlayer or not U.settings.Hide)
			if not row or row.id~=id or row.level~=level or row.show~=show then
				if row and row.id~=id and player==game.Players.LocalPlayer then U.cue("suit") end
				if row and show and row.level~=level then
					pulse(root.CFrame,"FFD460",7)
					if player==game.Players.LocalPlayer and level>row.level then
						U.cue("evolve")
						local title=take(root.CFrame,V(.05,.05,.05),"FFF7E3",A.levels[level])
						title.BillboardGui.Size=UDim2.fromOffset(182,26)
						title.BillboardGui.TextLabel.TextColor3=rgb("FFDA70")
						table.insert(active,{part=title,frame=root.CFrame,start=t,i=-2,root=root})
					end
				end
				clear(char)
				row={id=id,level=level,show=show,parts={},player=player}
				rows[char]=row
			end
		end
	end)
	return env
end
