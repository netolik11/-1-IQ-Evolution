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
local PET_MODELS = { 1, 2, 3, 4, 5, 10, 6, 7, 8, 9, 14, 15, 16, 17, 11, 12, 13 }
function A.pet(parent, id, university)
	local modelId = PET_MODELS[id] or id
	local pet = A.copy("Pet" .. modelId, parent)
	if university == nil then university = A.university end
	if university then
		local tint = rgb(({"18C9BA","6C72EB","FFB336","0D96C4","B877FA","FF4D8D"})[(id-1)%6+1])
		for _,piece in pet:GetDescendants() do
			if piece:IsA("BasePart") then piece.Color = piece.Color:Lerp(tint,.42) end
		end
	end
	return pet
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
-- The HUD and the facial features share the same milestone table.
local milestones = {0, 5, 25, 100, 500, 2500, 10000}
function A.faceStage(iq)
	for i = #milestones, 2, -1 do
		if iq >= milestones[i] then return i end
	end
	return 1
end
-- Cosmetic levels are independent of owned skins and the seven face meshes.
A.thresholds={0,5,25,75,150,300,600,1250,2500,5000,10000,20000,40000,100000,250000}
A.levels={"Absolutely Stupid","Confused","School Kid","Average Student","Smart Student","Nerd","Genius","Professor","Mad Scientist","Super Genius","Megamind","Quantum Genius","Cosmic Brain","God of Knowledge","Infinite IQ"}
function A.evolution(iq)
	for i=#A.thresholds,2,-1 do if iq>=A.thresholds[i] then return i end end
	return 1
end
-- Study tools never change the avatar rig or clothing.
local function updateTool(char)
	local level=char:GetAttribute("IQLevel") or 1
	local tier=if level>=11 then "Cosmos" elseif level>=6 then "Calculator" else "Notebook"
	char:SetAttribute("Instrument",tier)
	local book=char:FindFirstChild("StudyBook")
	if book then
		instrument(book,tier)
		book.Dogear.Transparency=if level==1 and tier=="Notebook" then 0 else 1
	end
end
function A.expression(char,iq,refresh)
	local level=A.evolution(iq)
	if char:GetAttribute("IQLevel")~=level then
		char:SetAttribute("IQLevel",level)
		updateTool(char)
	end
	local stage=A.faceStage(iq)
	if char:GetAttribute("IQStage")~=stage then char:SetAttribute("IQStage",stage) end
end

-- Only the client creates the visual. The replicated rig always has a visible head.
function A.makeFace(head,stage)
	local template=library:FindFirstChild("Expression"..stage)
	if not template or not template.PrimaryPart or not template:FindFirstChild("Skin") then return end
	local face=template:Clone()
	face.Name="IQFace"
	face:SetAttribute("Stage",stage)
	local scale=math.clamp(math.min(head.Size.Y*.87,head.Size.X*.79,head.Size.Z*.87),.45,1.16)
	for _,p in face:GetChildren() do
		local skin=p.Name=="Skin" or p.Name=="Head"
		if skin then p.Color=head.Color end
		if p.Name=="Head" then p.Name="FaceCore" end
		local cf=p.CFrame
		p.Size*=scale
		p.CFrame=head.CFrame*F(cf.Position*scale)*cf.Rotation
		p.Massless,p.CastShadow,p.CanCollide,p.CanTouch,p.CanQuery=true,skin,false,false,false
		p.Anchored=true
		p.Transparency=0
	end
	return face
end
function A.outfit(char,id,university)
	local old=char:FindFirstChild("ScholarAccessory")
	if old then old:Destroy() end
	char:SetAttribute("Scholar",id)
	updateTool(char)
	if id==1 and not university then return end
	local body=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not body then return end
	local model=A.copy("Relic"..math.max(id,2))
	if university then
		for _,part in model:GetChildren() do part.Color = part.Color:Lerp(rgb("FFBF43"),.42) end
	end
	model.Name="ScholarAccessory"
	model:SetAttribute("Pattern",id)
	local head=char:FindFirstChild("Head")
	local scale=math.clamp(body.Size.X*.48,.58,1.36)
	local offset=math.max(.76*body.Size.X,if head then head.Size.X*.53+.74*scale else 0)
	local mount=body.CFrame*F(offset,body.Size.Y*.5+.66*scale,0)
	for _,piece in model:GetChildren() do
		piece.Size*=scale
		piece.CFrame=mount*F(piece.CFrame.Position*scale)*piece.CFrame.Rotation
		piece.Massless,piece.CanCollide,piece.CanTouch,piece.CanQuery=true,false,false,false
		local joint=Instance.new("WeldConstraint")
		joint.Part0,joint.Part1=body,piece
		joint.Parent=piece
		piece.Anchored=false
	end
	if university and head then
		local function cap(name,size,offset,color)
			local p = A.part(model,name,size,head.CFrame*offset,color)
			p.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0,weld.Part1,weld.Parent = head,p,p
			p.Anchored = false
		end
		local h = head.Size.Y*.5+.42
		cap("Mortarboard",V(2.1,.14,2.1),F(0,h,0),"172343")
		cap("Ribbon",V(1.6,.25,1.6),F(0,h-.18,0),A.colors[(id-1)%#A.colors+1])
		cap("Tassel",V(.11,.82,.11),F(.97,h-.35,-.81),"FFC75A")
	end
	model.Parent=char
end
return A
