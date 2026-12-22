-- All joint offsets are evaluated in the original model space, never from the
-- previous frame. One controller is reused by followers and shop viewports.
local F, R = CFrame.new, CFrame.Angles
local Motion = {}
-- Keep the original pieces and IDs. Every local transform is measured once.
local function around(p,rotation)
	return p*rotation*p:Inverse()
end

function Motion.bind(model)
	local id = tonumber(model.Name:match("^Pet(%d+)$"))
	if not id then return nil end
	local origin, moving = model:GetPivot(), {}
	for _,p in model:GetChildren() do
		if p==model.PrimaryPart then continue end
		local cf=origin:ToObjectSpace(p.CFrame)
		table.insert(moving,{part=p,rest=cf,side=if cf.X<0 then -1 else 1})
	end
	return function(t,speed,still)
		local root=model:GetPivot()
		local blink=math.max(0,math.cos(t*(1.35+id%5*.11)+id))^125
		local wave=math.sin(t*(3.1+speed*1.4))
		for _,joint in moving do
			local p,cf,s=joint.part,joint.rest,joint.side
			local n=p.Name
			local pose
			if still then
				pose=cf
			elseif n=="Eye" or n=="Pupil" or n=="Catchlight" then
				-- A little side glance and a quick blink, synchronized with the highlights.
				if not joint.size then joint.size=p.Size end
				local size=joint.size
				p.Size=Vector3.new(size.X,size.Y*(1-.87*blink),size.Z)
				pose=F(.021*math.sin(t*1.9),if n=="Catchlight" then -.065*blink else 0,0)*cf
			elseif n=="Wing" then
				local beat=math.sin(t*(6.4+3.7*speed))
				pose=around(F(.727*s,.36,0),R(.14*math.cos(t*6),0,s*(.23+.56*beat)))*cf
			elseif n=="Ear" then
				local flick=math.max(0,math.cos(t*2.58+s))^9
				pose=around(F(s*.51,.436,0),R(-.23*flick,0,s*(.254*flick+.063*wave)))*cf
			elseif n=="Paw" then
				pose=F(0,.055*wave,s*math.sin(t*9)*speed*.18)*cf
			elseif n=="Halo" then
				pose=F(0,.093*wave,0)*R(0,t*1.07,0)*cf
			elseif n=="Sensor" or n=="Feelers" then
				pose=around(F(s*.43,.49,0),R(.152*wave,0,.101*s*wave))*cf
			elseif n=="Lobe" then
				pose=F(0,.065*math.sin(t*4.55+cf.X*5),0)*cf
			elseif n=="Tassel" then
				pose=around(F(.87,.92,-.26),R(.42*wave,0,.26*wave))*cf
			elseif n=="Bookmark" then
				pose=around(F(.4,-.56,-.24),R(.59*wave,0,.25*wave))*cf
			elseif n=="Key" then
				pose=F(0,0,.067*math.max(0,math.cos(t*6+cf.X*7+cf.Y*14))^7)*cf
			elseif n=="Eraser" or n=="Rubber" then
				pose=F(0,.038*wave,0)*R(0,0,.041*wave)*cf
			end
			if still and joint.size then p.Size=joint.size end
			if pose then p.CFrame=root*pose end
		end
	end
end
function Motion.egg(model)
	if not model.Name:match("^Egg%d+$") then return nil end
	local center = model:GetPivot()
	local pieces = {}
	local cracks = {}
	local primary=model.PrimaryPart
	local span=math.max(primary.Size.X,primary.Size.Y,primary.Size.Z)
	-- The pivot is the inset latch, not the outer surface of the shell.
	local front=0
	for _,piece in model:GetChildren() do
		if piece.Name=="Crown" or piece.Name=="Base" then
			local cf=center:ToObjectSpace(piece.CFrame)
			local ext=piece.Size
			local dz=(math.abs(cf.RightVector.Z)*ext.X+math.abs(cf.UpVector.Z)*ext.Y+math.abs(cf.LookVector.Z)*ext.Z)*.5
			front=math.max(front,-cf.Z+dz)
		end
	end
	for j=-1,1 do
		local p=Instance.new("Part")
		p.Name="Seam light"
		p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
		p.Material=Enum.Material.Neon
		p.Color=Color3.fromHex("FFF4B2")
		p.Transparency=1
		p.Size=Vector3.new(.029*span,.345*span,.035*span)
		p.CFrame=center*F(-.04*span,j*.302*span,-front-.025+.045*math.abs(j))*R(0,0,if j==0 then -.46 else .46)
		p.Parent=model
		cracks[p]=true
	end
	for _, p in model:GetChildren() do
		pieces[p]=center:ToObjectSpace(p.CFrame)
	end
	return function(age, opening)
		local u = if opening then math.clamp((age-.43)/.45,0,1) else 0
		local lift = u*u*(3-2*u)
		local wobble = if opening then .086*math.sin(age*31)*(1-lift) else .022*math.sin(age*2.4)
		local frame = center*F(0,.22*math.sin(u*math.pi),0)*R(0,0,wobble)
		local crown = frame*F(0,lift*.92,0)*R(-.24*lift,lift*1.65,0)
		local base = frame*F(0,-lift*.38,0)*R(0,-lift*.61,0)
		for p,cf in pieces do
			if cracks[p] then
				p.Transparency=if opening then 1-math.clamp((age-.18)*5,0,1)*(1-lift) else 1
			end
			p.CFrame = (if p.Name=="Crown" then crown elseif p.Name=="Base" then base else frame)*cf
		end
	end
end
return Motion
