-- Animate the local classroom clone only. Every transform is relative to the
-- seated pose so repeated viewings cannot accumulate rotations.
local ClassReaction = {}
local F,R,V=CFrame.new,CFrame.Angles,Vector3.new
local function ease(x)
	x=math.clamp(x,0,1)
	return x*x*(3-2*x)
end

local roles={
	{1,0,3.28,"HAHAHA!","FFCA51",-.12},
	{3,.19,3.83,"XDDD","74FFE3",.13},
	{4,.43,2.86,"HA HA!","FFABDF",.09},
	{5,.32,3.56,"LOL!","FFE69F",-.13},
}
local function around(point,rotation)
	return F(point)*rotation*F(-point)
end

local function setup(actor,spec,A)
	local head=actor.Head
	local origin=head.CFrame.Position
	local side=math.sign(origin.X)
	local hip=actor.Blazer.CFrame.Position-V(0,.69,0)
	local neck=origin-V(0,.64,0)
	local elbow=actor.Elbow.CFrame.Position+V(-.14,.09,.69)
	local parts={}
	local function record(p,group)
		table.insert(parts,{p=p,rest=p.CFrame,size=p.Size,group=group})
	end
	for _,p in actor:GetChildren() do
		if not p:IsA("BasePart") then continue end
		local n=p.Name
		if n=="Elbow" or n=="Hand" then
			record(p,"free")
		elseif n=="Eraser" or n=="Writing" or n=="Pencil" or n=="Arm" then
			-- The writing arm stays planted on the desktop.
		elseif p.CFrame.Position.Y>3.78 or n=="Studio_Braid" or n=="Class_Plait" or n=="Class_Ribbon" then
			record(p,"head")
		elseif p.CFrame.Position.Y>2.32 then
			record(p,"body")
		end
	end
	local mouth=A.part(actor,"Laugh",V(.5,.21,.046),F(origin+V(0,-.22,-.782)),"411F37")
	local tooth=A.part(actor,"Teeth",V(.38,.066,.03),mouth.CFrame*F(0,.083,-.033),"FFF1D4")
	local tongue=A.part(actor,"Tongue",V(.26,.063,.025),mouth.CFrame*F(0,-.068,-.035),"F88179")
	for _,p in {mouth,tooth,tongue} do record(p,"laugh") p.Transparency=1 end
	local label=A.text(head,spec[4],180,58,0)
	local gui=label.Parent
	gui.Name="ClassLaugh"
	gui.AlwaysOnTop=true
	gui.Enabled=false
	gui.LightInfluence=0
	gui.MaxDistance=55
	label.TextColor3=Color3.fromHex(spec[5])
	label.TextStrokeTransparency=0
	label.Rotation=math.deg(spec[6])
	local id=spec[1]
	return function(seconds,reduced)
		local t=seconds-spec[2]
		local amp=ease(t/.42)*ease((3.42-seconds)/.71)
		local phase=t*spec[3]*1.53*math.pi+.32*id+.35*math.sin(3.3*t)
		local breath=.54+.46*math.sin(t*4.1+id)^2
		local rhythm=math.sin(phase)*breath
		local wave=math.sin(t*4.3+.74*id)
		local scale=amp*(if reduced then .26 else 1)
		local body=around(hip,R((.029*rhythm-.058*wave)*scale,0,(spec[6]*.56+.032*wave)*scale))
		local turn=if id==1 then -.85 elseif id==3 then .63 elseif id==4 then -.48 else .51
		local headMove=body*around(neck,R((.14+.062*math.sin(phase-.64)*breath+.09*wave)*scale,turn*amp,spec[6]*scale))
		-- The cap student taps the desk. The headphones student covers a grin.
		-- The back row gesture with a bent elbow at different phases.
		local lift=if id==1 then .22+.14*math.sin(phase-.88) elseif id==3 then .97+.077*wave
			elseif id==4 then .43+.1*wave else .68+.19*rhythm
		local free=body*around(elbow,R(lift*scale,-.15*scale,-.09*scale))
		for _,item in parts do
			local p,g=item.p,item.group
			if g=="laugh" then
				p.Transparency=if amp>.14 then 0 else 1
				local openness=amp*(.19+.09*rhythm)
				p.CFrame=headMove*item.rest*F(0,if p==tongue then .09-openness else 0,0)
				if p==mouth then
					p.Size=V(.5,.087+openness,.046)
					p.CFrame*=F(0,.046-openness*.5,0)
				end
			else
				p.CFrame=(if g=="head" then headMove elseif g=="free" then free else body)*item.rest
				if p.Name=="Smirk" or p.Name=="Grin" then p.Transparency=if amp>.14 then 1 else 0 end
				if p.Name=="Eye" or p.Name=="Gleam" then
					local squint=amp*(.67+.21*rhythm)
					p.Size=V(item.size.X,math.max(.024,item.size.Y*(1-squint)),item.size.Z)
					if p.Name=="Gleam" then p.Transparency=if amp>.33 then 1 else 0 end
				end
			end
		end
		local size=ease(t/.21)*ease((3.18-seconds)/.41)
		gui.Enabled=size>.03
		local pulse=if reduced then size else size*(1+.025*wave)
		gui.Size=UDim2.fromScale(3.95*pulse,1.32*pulse)
		gui.StudsOffsetWorldSpace=V(-side*(if id<4 then .17 else 1.36),2.06+.51*size+.046*scale*wave,0)
	end, function()
		gui:Destroy()
		for _,item in parts do
			if item.group=="laugh" then item.p:Destroy()
			else
				item.p.CFrame,item.p.Size=item.rest,item.size
			end
		end
	end
end
function ClassReaction.play(classroom,A,U,cinema,animate,shotAt,pos,aspect,reduced)
	local poses,clean={},{}
	for i,spec in roles do
		poses[i],clean[i]=setup(classroom["Faculty"..spec[1]],spec,A)
	end
	U.schoolAudio("classLaugh",cinema)
	local ok=animate(3.45,function(u)
		local t=if reduced then .6 else ease(u)
		local angle=math.clamp(math.deg(2*math.atan(10.8/(11.6*math.max(.4,aspect)))),60,112)
		shotAt(pos(0,9.85+.54*t,-10.48),pos(0,4.67,2.08),angle+2*t)
		for _,pose in poses do pose(u*3.45,reduced) end
	end)
	if ok then for _,finish in clean do finish() end end
	return ok
end
return ClassReaction
