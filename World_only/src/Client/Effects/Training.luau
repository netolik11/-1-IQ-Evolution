-- Camera-facing lock indicator. The two arrows are drawn without an external asset ID.
local function lockBadge(gui, paid, gain)
	gui.Size=UDim2.fromOffset(112,78)
	gui.StudsOffsetWorldSpace=Vector3.new(0,7.9,0)
	gui.MaxDistance=44
	gui.AlwaysOnTop=true
	local icon=Instance.new("Frame")
	icon.Name="AccessIcon"
	icon.Size=UDim2.fromOffset(44,44)
	icon.Position=UDim2.fromOffset(if paid then 34 else 9,1)
	icon.BackgroundTransparency=1
	icon.Parent=gui
	local function segment(x,y,w,h,angle,hex)
		local f=Instance.new("Frame")
		f.AnchorPoint=Vector2.new(.5,.5)
		f.Position=UDim2.fromOffset(x,y)
		f.Size=UDim2.fromOffset(w,h)
		f.Rotation=angle
		f.BackgroundColor3=Color3.fromHex(hex)
		f.BorderSizePixel=0
		f.Parent=icon
	end
	if paid then
		segment(22,22,34,34,15,"121B32")
		segment(22,22,29,29,15,"FCFDFE")
		segment(22,22,12,12,15,"121B32")
	else
		for _,border in {true,false} do
			for side=0,1 do
				local color=if border then "11182A" elseif side==0 then "C447FF" else "25CAFF"
				local w=if border then 11 else 7
				for j=0,12 do
					local angle=205+11*j+180*side
					local a=math.rad(angle)
					segment(22+14*math.cos(a),22+14*math.sin(a),w,if border then 6 else 4,angle,color)
				end
				local s=1-2*side
				for j=0,6 do
					segment(22+13*s,22+(j-8)*s,2*(8-j)+(if border then 4 else 0),if border then 5 else 2,0,color)
				end
			end
		end
	end
	local caption=gui.TextLabel
	caption.Position=UDim2.fromOffset(53,0)
	caption.Size=UDim2.fromOffset(50,44)
	caption.TextStrokeTransparency=0
	local multiplier=Instance.new("TextLabel")
	multiplier.Name="IQMultiplier"
	multiplier.Size=UDim2.fromOffset(108,28)
	multiplier.BackgroundColor3=Color3.fromHex("111B38")
	multiplier.BackgroundTransparency=.12
	multiplier.BorderSizePixel=0
	multiplier.Font=Enum.Font.GothamBlack
	multiplier.TextSize=19
	multiplier.TextColor3=Color3.fromHex("FFEA82")
	multiplier.Text="×"..gain.." IQ"
	multiplier.Parent=gui
	local corner=Instance.new("UICorner")
	corner.CornerRadius=UDim.new(0,12)
	corner.Parent=multiplier
	return function(locked)
		gui.Enabled=true
		icon.Visible=locked
		caption.Visible=locked and not paid
		multiplier.Position=UDim2.fromOffset(2,if locked then 48 else 24)
	end
end

return function(map,C)
	local zones={}
	local black=Color3.fromRGB(3,3,5)
	for i,v in C.zones do
		local pad=map:WaitForChild("Zone"..i)
		local target=map:WaitForChild("Target"..i)
		local bay=map:WaitForChild("Study courts"):WaitForChild(string.format("Bay %02d",i))
		local mat=map:WaitForChild("TrainingMat"..i)
		local parts,labels={},{}
		for _,model in {target,bay} do
			for _,p in model:GetDescendants() do
				if p:IsA("BasePart") then
					parts[p]={p.Color,p.Material,p.MaterialVariant}
				elseif p:IsA("LayerCollector") or p:IsA("Light") or p:IsA("ParticleEmitter") then
					labels[p]=p.Enabled
				end
			end
		end
		local outline=Instance.new("Highlight")
		outline.Adornee=target
		outline.FillTransparency=1
		outline.OutlineColor=Color3.fromRGB(255,255,255)
		outline.DepthMode=Enum.HighlightDepthMode.Occluded
		outline.Parent=target
		local badge=pad:WaitForChild("BillboardGui")
		badge:WaitForChild("TextLabel")
		local showBadge=lockBadge(badge,v[6]~=nil,v[3])
		badge.TextLabel.Text=if v[6] then "" else tostring(v[2])
		local sign=bay:WaitForChild("Station"):WaitForChild("SurfaceGui"):WaitForChild("TextLabel")
		sign.Text=v[1].."  ×"..v[3]
		local color,material,center,size=pad.Color,pad.Material,mat.Color,mat.Size
		local matVariant,padVariant,matMaterial=mat.MaterialVariant,pad.MaterialVariant,mat.Material
		local wasLocked
		zones[i]=function(d)
			local locked=not C.canTrain(d,i)
			local prompt=pad:FindFirstChild("Unlock")
			if prompt then prompt.Enabled=locked end
			if locked==wasLocked then return end
			wasLocked=locked
			pad.Color=if locked then Color3.fromRGB(255,255,255) else color
			pad.Material=if locked then Enum.Material.SmoothPlastic else material
			pad.MaterialVariant=if locked then "" else padVariant
			mat.Color=if locked then black else center
			mat.Material=if locked then Enum.Material.SmoothPlastic else matMaterial
			mat.MaterialVariant=if locked then "" else matVariant
			mat.Size=if locked then Vector3.new(size.X,pad.Size.Y-.24,pad.Size.Z-.24) else size
			outline.Enabled=locked
			for p,original in parts do
				p.Color=if locked then black else original[1]
				p.Material=if locked then Enum.Material.SmoothPlastic else original[2]
				p.MaterialVariant=if locked then "" else original[3]
			end
			for gui,enabled in labels do gui.Enabled=enabled and not locked end
			showBadge(locked)
			sign.Parent.Enabled=not locked
		end
	end
	return function(d)
		for _,update in zones do update(d) end
	end
end
