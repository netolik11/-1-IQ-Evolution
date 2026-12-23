local A = {}
local V, F = Vector3.new, CFrame.new
local rgb = Color3.fromHex
A.colors = { "57CEF5", "62EDAC", "57ABFF", "BF8AFF", "FFCE47", "FF799B", "35D7CF", "FE904C", "7983FF", "D888FF" }
function A.part(parent, name, size, cf, color, material, solid, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	if not solid then p.CanQuery=false end
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = rgb(color)
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end
local part = A.part
function A.model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
function A.text(p, str, w, h, offset, face)
	local g = Instance.new(if face then "SurfaceGui" else "BillboardGui")
	if face then
		g.Face = face
		g.CanvasSize = Vector2.new(w, h)
	else
		g.Size = UDim2.fromOffset(w, h)
		g.StudsOffsetWorldSpace = V(0, offset, 0)
		g.MaxDistance = 45
	end
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = rgb("FFFFFF")
	l.TextStrokeColor3 = rgb("182348")
	l.TextStrokeTransparency = 0.12
	l.TextScaled = true
	l.Text = str
	l.Parent = g
	g.Parent = p
	return l
end
-- Blender export library. Models are stored in local coordinates.
local library = game:GetService("ReplicatedStorage"):WaitForChild("Library")
function A.copy(name, parent)
	local m = library:WaitForChild(name):Clone()
	m.Parent = parent
	return m
end
function A.book(parent, cf, col)
	local m = A.copy("Atlas")
	for _, p in m:GetChildren() do
		p.CFrame = cf * p.CFrame
		if p.Name == "Cover" then
			p.Color = rgb(col)
		end
		p.Parent = parent
	end
	m:Destroy()
end
function A.pet(parent, id)
	return A.copy("Pet" .. id, parent)
end
function A.teacher(parent, cf)
	local m = A.copy("MsGreen")
	m:PivotTo(cf * F(0, 3.22, 0))
	m.Parent = parent
	return m
end
-- Keep the same Motor6D throughout an outfit change, even during a page flip.
local function instrument(book, tier)
	if book:GetAttribute("Instrument") == tier then return end
	local spine = book.PrimaryPart
	for _, piece in book:GetChildren() do
		if piece:GetAttribute("Overlay") then
			piece:Destroy()
		else
			piece.Transparency = if tier == "Notebook" then 0 else 1
		end
	end
	if tier ~= "Notebook" then
		local overlay = A.copy(tier)
		for _, piece in overlay:GetChildren() do
			piece:SetAttribute("Overlay", true)
			piece.CFrame = spine.CFrame * piece.CFrame
			piece.Massless = true
			piece.CastShadow = false
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = spine, piece
			w.Parent = piece
			piece.Anchored = false
			piece.Parent = book
		end
		overlay:Destroy()
	end
	book:SetAttribute("Instrument", tier)
end
function A.equipBook(char)
	if char:FindFirstChild("StudyBook") then
		return
	end
	local hand = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
	if not hand then
		return
	end
	local m = A.copy("StudyBook")
	local spine = m.PrimaryPart
	local dogear=part(m,"Dogear",V(.24,.05,.25),spine.CFrame*F(-.71,.31,.46)*CFrame.Angles(.11,.7,.19),"D1B489",nil,false,Enum.PartType.Wedge)
	local grip = F(-0.24, -hand.Size.Y / 2 + 0.19, -0.58) * CFrame.Angles(math.rad(23), 0, -0.12)
	m:PivotTo(hand.CFrame * grip)
	for _, part in m:GetChildren() do
		part.Massless = true
		part.CastShadow = false
		if part ~= spine then
			local w = Instance.new("WeldConstraint")
			w.Part0 = spine
			w.Part1 = part
			w.Parent = part
		end
		part.Anchored = false
	end
	local motor = Instance.new("Motor6D")
	motor.Name = "ReadGrip"
	motor.Part0 = hand
	motor.Part1 = spine
	motor.C0 = grip
	motor.Parent = spine
	instrument(m, char:GetAttribute("Instrument") or "Notebook")
	if (char:GetAttribute("IQLevel") or 1)>1 then dogear.Transparency=1 end
	m.Parent = char
end
-- IQ is the sole input. Resetting it on rebirth also restores the starting expression.
local milestones = {0, 5, 25, 100, 500, 2500, 10000}
function A.faceStage(iq)
	for i = #milestones, 2, -1 do
		if iq >= milestones[i] then return i end
	end
	return 1
end
-- Mount the beveled blocky Look limbs (Starter Noob or Uniform trousers/hands/boots) over R6/R15 bones.
local lookCache = {}
local function getLookClusters(id)
	local cached = lookCache[id]
	if cached then return cached end
	local src = library:WaitForChild("Look" .. id)
	local clusters = {
		Torso = {},
		LeftSleeve = {}, RightSleeve = {},
		LeftHand = {}, RightHand = {},
		LeftLeg = {}, RightLeg = {},
		LeftBoot = {}, RightBoot = {},
	}
	for _, p in src:GetChildren() do
		if p:IsA("BasePart") then
			local n, pos = p.Name, p.CFrame.Position
			local side = if pos.X < 0 then "Left" else "Right"
			if (n == "Torso" or n == "Seam" or n == "Bevel") and math.abs(pos.X) <= 1.05 and pos.Y >= -1.0 and pos.Y < 1.0 then
				table.insert(clusters.Torso, p)
			elseif (n == "Sleeve" or n == "Seam" or n == "Bevel") and math.abs(pos.X) > 1.0 and pos.Y >= -0.45 and pos.Y <= 1.05 then
				table.insert(clusters[side .. "Sleeve"], p)
			elseif (n == "Hand" or n == "Seam" or n == "Bevel") and math.abs(pos.X) > 1.0 and pos.Y >= -1.05 and pos.Y < -0.45 then
				table.insert(clusters[side .. "Hand"], p)
			elseif (n == "Leg" or n == "Seam" or n == "Bevel") and pos.Y < -0.95 and pos.Y >= -2.55 then
				table.insert(clusters[side .. "Leg"], p)
			elseif (n == "Boot" or n == "Seam" or n == "Bevel") and pos.Y < -2.55 then
				table.insert(clusters[side .. "Boot"], p)
			end
		end
	end
	lookCache[id] = clusters
	return clusters
end

local function scaleRotatedSize(rot, sz, s)
	local rx, ux, lx = rot.RightVector, rot.UpVector, rot.LookVector
	local function axisScale(v)
		return math.abs(v.X) * s.X + math.abs(v.Y) * s.Y + math.abs(v.Z) * s.Z
	end
	return V(sz.X * axisScale(rx), sz.Y * axisScale(ux), sz.Z * axisScale(lx))
end

local function weldCluster(model, cluster, targetBase, refPos, refSize, targetOffset, targetSize, panelName, overrideHex)
	if not targetBase or not cluster then return end
	local sx, sy, sz = targetSize.X / refSize.X, targetSize.Y / refSize.Y, targetSize.Z / refSize.Z
	local s = V(sx, sy, sz)
	local override = if overrideHex then rgb(overrideHex) else nil
	for _, srcPart in cluster do
		local q = srcPart:Clone()
		if panelName and srcPart.Name == "Torso" then
			q.Name = panelName
		end
		local cf = srcPart.CFrame
		q.Size = scaleRotatedSize(cf.Rotation, srcPart.Size, s)
		local rel = cf.Position - refPos
		q.CFrame = targetBase.CFrame * F(targetOffset + V(rel.X * sx, rel.Y * sy, rel.Z * sz)) * cf.Rotation
		if override then
			q.Color = override
		end
		q.CanCollide, q.CanTouch, q.CanQuery, q.CastShadow, q.Massless = false, false, false, false, true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = targetBase, q
		weld.Parent = q
		q.Anchored = false
		q.Parent = model
	end
end

local function mountLookLimbs(char, model, id, opts)
	local clusters = getLookClusters(id)
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torso then return end
	local lowerTorso = char:FindFirstChild("LowerTorso")
	local unitW = math.max(torso.Size.X * 0.5, 0.95)
	local unitD = math.max(torso.Size.Z, 0.95)
	if opts.torso then
		local h = torso.Size.Y + (if lowerTorso then lowerTorso.Size.Y * 0.92 else 0)
		local off = if lowerTorso then V(0, -lowerTorso.Size.Y * 0.46, 0) else V()
		weldCluster(model, clusters.Torso, torso, V(0, 0, 0), V(2, 2, 1), off, V(unitW * 2, h, unitD), opts.panelName)
	elseif lowerTorso then
		local legRef = clusters.LeftLeg[1]
		local hipHex = if legRef then legRef.Color:ToHex() else nil
		weldCluster(model, clusters.Torso, lowerTorso, V(0, 0, 0), V(2, 2, 1), V(), V(unitW * 2, lowerTorso.Size.Y + 0.08, unitD), nil, hipHex)
	end
	for _, side in { "Left", "Right" } do
		local sx = if side == "Left" then -1 else 1
		local fullArm = char:FindFirstChild(side .. " Arm")
		local upperArm = char:FindFirstChild(side .. "UpperArm")
		local lowerArm = char:FindFirstChild(side .. "LowerArm")
		local hand = char:FindFirstChild(side .. "Hand")
		if fullArm then
			if opts.sleeves then
				weldCluster(model, clusters[side .. "Sleeve"], fullArm, V(sx * 1.49, 0.25, 0), V(1, 1.49, 1),
					V(0, fullArm.Size.Y * 0.125, 0), V(unitW, fullArm.Size.Y * 0.75, unitD), nil, opts.sleeveColor)
			end
			if opts.hands then
				weldCluster(model, clusters[side .. "Hand"], fullArm, V(sx * 1.49, -0.74, 0), V(1, 0.49, 1),
					V(0, -fullArm.Size.Y * 0.375, 0), V(unitW, fullArm.Size.Y * 0.25, unitD))
			end
		else
			if opts.sleeves and upperArm then
				weldCluster(model, clusters[side .. "Sleeve"], upperArm, V(sx * 1.49, 0.25, 0), V(1, 1.49, 1),
					V(), V(unitW, upperArm.Size.Y, unitD), nil, opts.sleeveColor)
			end
			if opts.sleeves and lowerArm then
				weldCluster(model, clusters[side .. "Sleeve"], lowerArm, V(sx * 1.49, 0.25, 0), V(1, 1.49, 1),
					V(), V(unitW, lowerArm.Size.Y, unitD), nil, opts.sleeveColor)
			end
			if opts.hands and hand then
				weldCluster(model, clusters[side .. "Hand"], hand, V(sx * 1.49, -0.74, 0), V(1, 0.49, 1),
					V(), V(unitW, hand.Size.Y, unitD))
			end
		end
		if opts.legs then
			local fullLeg = char:FindFirstChild(side .. " Leg")
			local upperLeg = char:FindFirstChild(side .. "UpperLeg")
			local lowerLeg = char:FindFirstChild(side .. "LowerLeg")
			local foot = char:FindFirstChild(side .. "Foot")
			if fullLeg then
				weldCluster(model, clusters[side .. "Leg"], fullLeg, V(sx * 0.51, -1.92, 0), V(1, 1.93, 1),
					V(0, fullLeg.Size.Y * 0.09, 0), V(unitW, fullLeg.Size.Y * 0.82, unitD))
				weldCluster(model, clusters[side .. "Boot"], fullLeg, V(sx * 0.51, -2.79, -0.04), V(1, 0.35, 1.09),
					V(0, -fullLeg.Size.Y * 0.41, -0.04), V(unitW, fullLeg.Size.Y * 0.18, unitD * 1.09))
			else
				if upperLeg then
					weldCluster(model, clusters[side .. "Leg"], upperLeg, V(sx * 0.51, -1.92, 0), V(1, 1.93, 1),
						V(), V(unitW, upperLeg.Size.Y, unitD))
				end
				if lowerLeg then
					weldCluster(model, clusters[side .. "Leg"], lowerLeg, V(sx * 0.51, -1.92, 0), V(1, 1.93, 1),
						V(), V(unitW, lowerLeg.Size.Y, unitD))
				end
				if foot then
					weldCluster(model, clusters[side .. "Boot"], foot, V(sx * 0.51, -2.79, -0.04), V(1, 0.35, 1.09),
						V(0, 0, -0.04), V(unitW, foot.Size.Y, unitD * 1.09))
				end
			end
		end
	end
end

-- Use the full square beveled Look1 Noob body at level 1; remove it when evolution or uniform takes over.
local function starter(char, enabled)
	local old = char:FindFirstChild("StarterColors")
	if old then old:Destroy() end
	if not enabled then return end
	local m = A.model(nil, "StarterColors")
	mountLookLimbs(char, m, 1, { torso = true, sleeves = true, hands = true, legs = true, panelName = "Panel" })
	m.Parent = char
end
-- Completely replace Roblox avatar attire/accessories/meshes so game skins never layer on top.
local function hideBaseLimb(item)
	item.Transparency = 1
	for _, sub in item:GetChildren() do
		if sub:IsA("Decal") or sub:IsA("Texture") then
			sub.Transparency = 1
		elseif sub:IsA("SurfaceAppearance") then
			sub:Destroy()
		end
	end
	if item:IsA("MeshPart") then
		pcall(function() item.TextureID = "" end)
	end
end

local function stripClothingPart(item, char)
	if item:IsA("Accessory") then
		for _, desc in item:GetDescendants() do
			if desc:IsA("BasePart") then
				desc.Transparency = 1
				desc.CanCollide, desc.CanTouch, desc.CanQuery = false, false, false
			elseif desc:IsA("WrapLayer") then
				pcall(function() desc.Enabled = false end)
			end
		end
	elseif item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then
		item:Destroy()
	elseif item:IsA("BodyColors") then
		local yellow = rgb("FFD343")
		local starterSkin = char and (char:GetAttribute("Scholar") or 1) == 1 and (char:GetAttribute("IQLevel") or 1) == 1
		item.HeadColor3 = yellow
		item.LeftArmColor3 = yellow
		item.RightArmColor3 = yellow
		item.TorsoColor3 = if starterSkin then rgb("1F91EC") else rgb("1E293B")
		item.LeftLegColor3 = if starterSkin then rgb("91CF3D") else rgb("1E293B")
		item.RightLegColor3 = if starterSkin then rgb("91CF3D") else rgb("1E293B")
	end
end

local function wardrobe(char, dressed)
	if not dressed then
		return
	end
	local hasHumanoid = char:FindFirstChildOfClass("Humanoid") ~= nil
	if hasHumanoid and not char:GetAttribute("CampusAvatarReplaced") then
		char:SetAttribute("CampusAvatarReplaced", true)
		local ok, sig = pcall(function() return char.ChildAdded end)
		if ok and sig then
			sig:Connect(function(child)
				if child.Name ~= "IQFace" and child.Name ~= "StarterColors" and child.Name ~= "Evolution" and child.Name ~= "Uniform" and child.Name ~= "StudyBook" then
					task.defer(function()
						if child.Parent ~= char then return end
						stripClothingPart(child, char)
						if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
							hideBaseLimb(child)
							if not char:GetAttribute("CampusLimbSync") then
								char:SetAttribute("CampusLimbSync", true)
								A.outfit(char, char:GetAttribute("Scholar") or 1)
								char:SetAttribute("CampusLimbSync", nil)
							end
						end
					end)
				end
			end)
		end
	end
	for _, item in char:GetChildren() do
		if item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") or item:IsA("BodyColors") then
			stripClothingPart(item, char)
		elseif hasHumanoid and item:IsA("BasePart") and item.Name ~= "HumanoidRootPart" then
			hideBaseLimb(item)
		end
	end
end
-- Cosmetic levels are independent of owned skins and the seven face meshes.
A.thresholds={0,5,25,75,150,300,600,1250,2500,5000,10000,20000,40000,100000,250000}
A.levels={"Absolutely Stupid","Confused","School Kid","Average Student","Smart Student","Nerd","Genius","Professor","Mad Scientist","Super Genius","Megamind","Quantum Genius","Cosmic Brain","God of Knowledge","Infinite IQ"}
function A.evolution(iq)
	for i=#A.thresholds,2,-1 do if iq>=A.thresholds[i] then return i end end
	return 1
end
local coats={"1F91EC","2789C8","1A7296","1F4674","338767","832B46","E4F0EC","643849","A4CC68","233052","5A3897","184981","1B2452","7D4324","251D50"}
local accents={"FFCA43","EC6637","FB9125","FFC83D","FFF2D3","E67D36","24BAAB","FFBB43","9EF760","68E7FF","CB92FF","42DEFF","CA8DFF","FFCC43","FFF4AD"}
local function evolve(char,id)
	local level=char:GetAttribute("IQLevel") or 1
	local head=char:FindFirstChild("Head")
	local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not (head and torso) then return end
	local old=char:FindFirstChild("Evolution")
	if old then old:Destroy() end
	local m=A.model(nil,"Evolution")
	m:SetAttribute("Level",level)
	local coat,c=coats[level],accents[level]
	local R=CFrame.Angles
	local function mount(base,n,x,y,z,w,h,d,col,angle,material,shape)
		local scale=if base==head then V(1,1,1)*math.clamp(head.Size.Y,.9,1.35) else base.Size/V(2,2,1)
		local p=part(m,n,V(w,h,d)*scale,base.CFrame*F(V(x,y,z)*scale)*R(0,0,angle or 0),col,material,false,shape)
		p.Massless,p.Anchored,p.CanQuery,p.CastShadow=true,false,false,false
		local weld=Instance.new("WeldConstraint")
		weld.Part0,weld.Part1=base,p
		weld.Parent=p
		if n=="Lens" then p.Transparency=.7 elseif n=="Rim" then p.Transparency=.54 end
	end
	-- Keep scholar headgear and backpacks clear. Badges follow the right sleeve.
	local arm=char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm") or char:FindFirstChild("RightLowerArm")
	if arm and level>1 then
		for i=1,1+math.floor((level-1)/5) do
			mount(arm,"Chevron",1.13,.81-.26*i,0,.14,.13,.82,c,0,Enum.Material.Metal)
		end
	end
	if id==1 and level>1 then
		mount(torso,"Blazer",0,0,0,2.07,2.02,1.07,coat,0,Enum.Material.Fabric)
		mount(torso,"Placket",0,.23,-.56,.57,1.54,.09,"FFF3D6")
		mount(torso,"Tie",0,.3,-.64,.255,1.28,.08,c,if level==2 then .42 else 0)
		for s=-1,1,2 do
			mount(torso,"Collar",s*.37,.66,-.62,.21,.91,.13,c,s*.67)
			if level>=3 then mount(torso,"Strap",s*.76,.05,-.57,.2,1.87,.14,"223456") end
		end
		local hair=if level==9 then "F1F3FB" elseif level>=10 then coat else "4C3141"
		mount(head,"Part",0,.54,.04,1.66,.38,1.53,hair)
		for j=-1,1 do mount(head,"Fringe",.51*j,.51,-.66,.54,.36,.39,hair,.31*j+.17) end
		if level==2 then
			mount(head,"Pencil",.87,.24,0,.13,1.35,.14,"FFBB32",-.16)
		elseif level==3 then
			mount(head,"Cap",0,.77,0,1.77,.37,1.69,c)
			mount(head,"Peak",0,.57,-.81,1.62,.14,.92,c)
		elseif level>=5 and level<=8 then
			for s=-1,1,2 do
				mount(head,"Rim",.36*s,.04,-.83,.65,.44,.07,"152542")
				mount(head,"Lens",.36*s,.04,-.89,.51,.32,.06,"D1F4FF")
			end
			mount(head,"Bridge",0,.04,-.84,.23,.09,.09,c)
		end
		if level==6 then
			for j=1,4 do mount(torso,"Books",0,j*.4-.88,.89,1.78,.37,.84,if j%2==0 then coat else c,j*.043) end
		elseif level>=3 and level<=8 then
			mount(torso,"Pack",0,.09,.86,1.61,1.7,.68,coat)
			mount(torso,"Pocket",0,-.21,1.22,1.31,.71,.18,c)
		end
		if level==7 or level==9 then
			for s=-1,1,2 do mount(torso,"Lab seams",s*.78,-.52,if level==7 then -.71 else .94,.39,1.03,.3,c) end
		end
		if level==8 then
			mount(head,"Mortarboard",0,.84,0,2.06,.2,1.92,"1E2B48")
			mount(head,"Tassel",.96,.41,-.65,.13,.81,.17,c)
		elseif level==9 then
			for j=-2,2 do mount(head,"Static",j*.44,.87-.08*j*j,0,.39,.94,.84,hair,-j*.49,nil,Enum.PartType.Wedge) end
		elseif level>=10 then
			mount(head,"Band",0,.39,0,1.8,.19,1.71,c,0,Enum.Material.Metal)
			for s=-1,1,2 do
				mount(torso,"Fin",s*1.1,.36,.91,.39,2.23,.32,c,-s*.45,Enum.Material.Metal)
				if level>=11 then
					for j=-1,1 do mount(head,"Cortex",s*.47,.82+.21*(1-math.abs(j)),.48*j,.94,.79,.54,if level>=14 then "F9C54D" else c,s*.19) end
				end
			end
			if level==12 then
				for s=-1,1,2 do
					mount(head,"Receiver",s*.88,.44,0,.26,.82,.69,"184981")
					mount(head,"Aerial",s*1.08,1.03,.06,.14,1.12,.14,c,-s*.32,Enum.Material.Neon)
				end
			elseif level==13 or level==15 then
				for j=0,9 do
					local a=j*math.pi/5
					mount(torso,"Orbit",1.51*math.cos(a),1.32+1.46*math.sin(a),.76,.11,.99,.13,c,a,Enum.Material.Metal)
				end
			end
			if level>=14 then
				for j=-2,2 do mount(head,"Crown",j*.4,1.34,-.42,.26,.81+.16*(j%2),.24,c,-.22*j,Enum.Material.Metal,Enum.PartType.Wedge) end
			end
		end
		mountLookLimbs(char, m, 1, { torso = false, sleeves = true, hands = true, legs = true, sleeveColor = coat })
	end
	m.Parent=char
	local tier=if id>=10 or level>=11 then "Cosmos" elseif id>=6 or level>=6 then "Calculator" else "Notebook"
	char:SetAttribute("Instrument",tier)
	local book=char:FindFirstChild("StudyBook")
	if book then
		instrument(book,tier)
		local tip=book:FindFirstChild("Dogear")
		if tip then tip.Transparency=if level==1 and tier=="Notebook" then 0 else 1 end
	end
end
function A.expression(char, iq, refresh)
	local level=A.evolution(iq)
	if char:GetAttribute("IQLevel")~=level or not char:FindFirstChild("Evolution") then
		char:SetAttribute("IQLevel",level)
		if not refresh then
			local id=char:GetAttribute("Scholar") or 1
			evolve(char,id)
			wardrobe(char,true)
		end
	end
	local stage = A.faceStage(iq)
	local old = char:FindFirstChild("IQFace")
	if not refresh and old and old:GetAttribute("Stage")==stage then return end
	local head = char:FindFirstChild("Head")
	if not head then return end
	local m = A.copy("Expression"..stage)
	m.Name = "IQFace"
	m:SetAttribute("Stage",stage)
	-- Keep the original head and attachments as the animation and camera target.
	-- Only replace the visible geometry, leaving the avatar's joints intact.
	head.Transparency = 1
	for _, child in head:GetChildren() do
		if child:IsA("Decal") then child.Transparency = 1 end
	end
	for _, accessory in char:GetChildren() do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			if handle and (handle:FindFirstChild("FaceFrontAttachment") or handle:FindFirstChild("FaceCenterAttachment")) then
				handle.Transparency = 1
			end
		end
	end
	local scale = math.clamp(head.Size.Y, .9, 1.35)
	for _,p in m:GetChildren() do
		local offset = p.CFrame
		p.Size *= scale
		p.CFrame = head.CFrame * F(offset.Position*scale) * offset.Rotation
		p.Massless = true
		p.CanQuery = false
		p.CastShadow = p.Name=="Skin"
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = head
		weld.Part1 = p
		weld.Parent = p
		p.Anchored = false
	end
	if old then old:Destroy() end
	m.Parent = char
	if not refresh or (stage == 1 and not char:FindFirstChild("Uniform") and not char:FindFirstChild("StarterColors")) then
		starter(char, stage == 1 and not char:FindFirstChild("Uniform"))
	end
	wardrobe(char, true)
end
function A.outfit(char, id)
	char:SetAttribute("Scholar",id)
	evolve(char,id)
	local old = char:FindFirstChild("Uniform")
	if old then
		old:Destroy()
	end
	local face = char:FindFirstChild("IQFace")
	starter(char,id==1 and face and face:GetAttribute("Stage")==1)
	wardrobe(char, true)
	if id == 1 then
		return
	end
	local head = char:FindFirstChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not head or not torso then
		return
	end
	local m = A.copy("Uniform" .. id)
	m.Name = "Uniform"
	local function fasten(p, base)
		p.CanCollide,p.CanTouch=false,false
		p.Massless = true
		p.Anchored = false
		p.CanQuery = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = base
		weld.Part1 = p
		weld.Parent = p
	end
	for _, p in m:GetChildren() do
		-- H_ pieces are authored relative to the head, the rest in torso space.
		local hat = p.Name:sub(1, 2) == "H_"
		local base = if hat then head else torso
		local offset = p.CFrame
		local stretch = if hat then V(1, 1, 1) * math.clamp(head.Size.Y, 0.9, 1.35)
			else torso.Size / V(2, 2, 1)
		p.Size *= stretch
		offset = F(offset.Position * stretch) * offset.Rotation
		p.CFrame = base.CFrame * offset
		fasten(p, base)
	end
	-- Follow the elbow on R15. Leave the hand and its book motor clear.
	local unitW = math.max(torso.Size.X * 0.5, 0.95)
	local unitD = math.max(torso.Size.Z, 0.95)
	for _,side in {"Left","Right"} do
		for _,suffix in {"UpperArm","LowerArm"," Arm"} do
			local limb = char:FindFirstChild(side..suffix)
			if not limb then continue end
			local full = suffix==" Arm"
			local size = limb.Size
			local sx, sz = math.max(size.X, unitW), math.max(size.Z, unitD)
			local length = size.Y * (if full then .77 else .91)
			local center = limb.CFrame * F(0,if full then size.Y*.111 else 0,0)
			local sleeve = part(m,"Sleeve",V(sx+.048,length,sz+.048),center,m.Jacket.Color:ToHex(),Enum.Material.Fabric)
			fasten(sleeve,limb)
			if suffix~="UpperArm" then
				local cuff = part(m,"Cuff",V(sx+.069,.118,sz+.069),center*F(0,-length/2+.058,0),m.Tie.Color:ToHex())
				fasten(cuff,limb)
				if id==5 or id==6 or id==9 or id==13 then
					local palm=char:FindFirstChild(side.."Hand") or limb
					local px, pz = math.max(palm.Size.X, unitW), math.max(palm.Size.Z, unitD)
					local height=if full then size.Y*.215 else palm.Size.Y*.94
					local glove=part(m,"Gauntlet",V(px+.06,height,pz+.06),
						palm.CFrame*F(0,if full then (height-size.Y)/2 else 0,0),m.Tie.Color:ToHex())
					fasten(glove,palm)
				end
			end
		end
	end
	mountLookLimbs(char, m, id, { torso = false, sleeves = false, hands = true, legs = true })
	m.Parent = char
end
return A
