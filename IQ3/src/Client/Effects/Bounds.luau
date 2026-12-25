-- Clip the entire boom, including at the two concave corners of the plaza.
-- Volumes are ordered north to south. Interior seams overlap for wide lenses.
local Bounds = {}
local V = Vector3.new
function Bounds.volumes(C)
	local boxes={{V(-98,0,-44),V(98,36,54)}}
	for i=1,5 do
		local hi=if i==1 then 0 else C.boardZ(3*i-2)+22
		local lo=if i==5 then C.schoolZ+4.6 else C.boardZ(i*3+1)+10
		table.insert(boxes,{V(-26,0,lo),V(26,16.95,hi)})
	end
	table.insert(boxes,{V(-4.75,0,C.schoolZ+.5),V(4.75,11.5,C.schoolZ+15)})
	table.insert(boxes,{V(1970,0,-58),V(2030,38,44)})
	return boxes
end
local function slab(near,far,o,d,lo,hi)
	if math.abs(d)<1e-6 then
		if o<lo or o>hi then return 1,0 end
		return near,far
	end
	local a,b=(lo-o)/d,(hi-o)/d
	return math.max(near,math.min(a,b)),math.min(far,math.max(a,b))
end
function Bounds.clip(volumes,origin,goal,pad)
	-- Project a subject touching the boundary onto the nearest safe pivot.
	local pivot,best=origin,math.huge
	local inset=V(pad,pad,pad)
	for _,box in volumes do
		local lo,hi=box[1]+inset,box[2]-inset
		local q=V(math.clamp(origin.X,lo.X,hi.X),math.clamp(origin.Y,lo.Y,hi.Y),math.clamp(origin.Z,lo.Z,hi.Z))
		local distance=(q-origin).Magnitude
		if distance<best then pivot,best=q,distance end
		if best==0 then break end
	end
	local d=goal-pivot
	local reach=0
	local forward=d.Z<=0
	for j=1,#volumes do
		local box=volumes[if forward then j else #volumes+1-j]
		local lo,hi=box[1]+inset,box[2]-inset
		local a,b=slab(0,1,pivot.X,d.X,lo.X,hi.X)
		a,b=slab(a,b,pivot.Y,d.Y,lo.Y,hi.Y)
		a,b=slab(a,b,pivot.Z,d.Z,lo.Z,hi.Z)
		if a<=b and a<=reach+1e-6 then reach=math.max(reach,b) end
	end
	return pivot,reach*d.Magnitude
end
function Bounds.bind(player,map,C,U)
	local run=game:GetService("RunService")
	local zones=Bounds.volumes(C)
	local offset = V(C.universityX,0,0)
	for i=1,#zones-1 do table.insert(zones,{zones[i][1]+offset,zones[i][2]+offset}) end
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances={map,workspace:WaitForChild("University")}
	params.RespectCanCollide=true
	local lastRoot,lastPosition,previous
	local faded={}
	local function restore()
		for part,value in faded do
			if part.Parent and part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=value end
		end
		table.clear(faded)
	end
	run:BindToRenderStep("CampusRestore",Enum.RenderPriority.Camera.Value-1,restore)
	run:BindToRenderStep("CampusBounds",Enum.RenderPriority.Camera.Value+2,function(dt)
		local cam=workspace.CurrentCamera
		local char=player.Character
		local root=char and char:FindFirstChild("HumanoidRootPart")
		local head=char and char:FindFirstChild("Head")
		-- The classroom and the aerial shot own a separate scripted camera.
		if not cam or not root or not head or U.inCinema or cam.CameraType==Enum.CameraType.Scriptable then
			previous=nil
			return
		end
		local desired=cam.CFrame
		local padding=math.clamp(math.abs(cam.NearPlaneZ)/math.cos(math.rad(math.min(155,cam.DiagonalFieldOfView))*.5)+.09,.58,2.65)
		local request=desired.Position-head.Position
		local band=math.min(2.4,request.Magnitude*.18)
		local probe=if band>.001 then desired.Position+request.Unit*band else desired.Position
		local pivot,limit=Bounds.clip(zones,head.Position,probe,padding)
		local boom=desired.Position-pivot
		local distance=boom.Magnitude
		if distance<.001 then previous=nil return end
		local direction=boom/distance
		-- When the pivot moves off a wall, re-clip along the exact corrected direction.
		if (pivot-head.Position).Magnitude>.001 then
			local _,corrected=Bounds.clip(zones,pivot,desired.Position+direction*band,padding)
			limit=corrected
		end
		params.CollisionGroup=root.CollisionGroup
		if limit>.001 then
			local hit=workspace:Spherecast(pivot,padding,direction*limit,params)
			if hit then limit=math.min(limit,math.max(0,hit.Distance-.055)) end
			-- Spherecasts ignore a wall already intersecting the start sphere.
			if limit>.001 then
				local ray=workspace:Raycast(pivot,direction*limit,params)
				if ray then limit=math.max(0,ray.Distance-padding) end
			end
		end
		-- A quadratic shoulder starts easing in before reaching a wall.
		local overlap=math.max(0,band-math.abs(distance-limit))
		limit=math.max(0,math.min(distance,limit)-overlap^2/(4*math.max(.001,band)))
		if lastRoot~=root or not lastPosition or (root.Position-lastPosition).Magnitude>16 then previous=nil end
		lastRoot,lastPosition=root,root.Position
		-- Always honor the hard cap. Ease the return so a corner never kicks the camera out.
		if previous and limit>previous and previous<distance then
			limit=previous+(limit-previous)*(1-math.exp(-16*dt))
		end
		previous=if limit<distance-.01 then limit else nil
		if limit<distance-.001 then
			cam.CFrame=CFrame.new(pivot+direction*limit)*desired.Rotation
			if (cam.CFrame.Position-head.Position).Magnitude<1.34 then
				for _,p in char:GetDescendants() do
					if p:IsA("BasePart") then
						faded[p]=p.LocalTransparencyModifier
						p.LocalTransparencyModifier=1
					end
				end
			end
		end
	end)
end

function Bounds.box(target: Instance): (Vector3, Vector3)
	if target:IsA("Model") then
		local cf, size = target:GetBoundingBox()
		return cf.Position, size
	elseif target:IsA("BasePart") then
		return target.Position, target.Size
	end
	return Vector3.zero, Vector3.new(2, 2, 2)
end

function Bounds.frameDistance(size: Vector3, fovDeg: number, aspect: number, fill: number?): number
	local eta = math.clamp(fill or 0.65, 0.35, 0.9)
	local tanV = math.tan(math.rad(fovDeg) * 0.5)
	local tanH = math.max(0.3, aspect) * tanV
	local rV = size.Y * 0.5
	local rH = math.sqrt(size.X * size.X + size.Z * size.Z) * 0.5
	return math.max(rV / (eta * tanV), rH / (eta * tanH)) + size.Z * 0.5
end

return Bounds
