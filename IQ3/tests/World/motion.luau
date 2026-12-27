local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local V,F,R=rb.Vector3.new,rb.CFrame.new,rb.CFrame.Angles
local function check(file,strict)
	local data=rb.deserializePlace(fs.readFile(file))
	local rs=data:GetService("ReplicatedStorage")
	local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
	local C=lua.load(rs.Shared.Config.Source)()
	local function module(name)
		return lua.load(effects[name].Source,{environment=rb,injectGlobals=true})()
	end
	local Flight=module("Flight")
	local Launcher=module("Launcher")
	local fps=120
	local previous,prevBody
	local peak,peakBody,angle,arc,low,high=0,0,0,0,999,0
	local function change(a,b)
		local dot=a.LookVector:Dot(b.LookVector)
		return math.deg(math.atan2(a.LookVector:Cross(b.LookVector).Magnitude,dot))
	end
	local last=0
	for i=0,math.floor(fps*5.82) do
		local time=i/(fps*5.82)
		local u=Flight.progress(time)
		local here=V(0,Flight.height(C,u,3.4),C.schoolZ+1+u*(3-C.schoolZ))
		local eye,target,lens=Flight.camera(here,u,false)
		local f=rb.CFrame.lookAt(eye,target)
		local turn=Flight.glide(if strict then time else u,false)
		local view=(eye-here).Magnitude*math.tan(math.rad(lens*.5))
		low,high=math.min(low,view),math.max(high,view)
		if previous then
			local delta=change(f,previous)
			local bodyDelta=change(turn,prevBody)
			angle+=delta
			arc+=bodyDelta
			peak=math.max(peak,delta*fps)
			peakBody=math.max(peakBody,bodyDelta*fps)
		end
		assert(u>=last and u<=1)
		previous,prevBody,last=f,turn,u
	end
	print(string.format("Flight: camera %.1f deg/s peak, %.1f deg total; avatar %.1f deg/s peak, %.1f deg total; framing variation %.1f%%",peak,angle,peakBody,arc,100*(high/low-1)))
	if not strict then return end
	assert(peakBody<95 and peak<85 and high/low<1.075)
	-- Measure motion of the arm and leg relative to the torso, even if
	-- the camera or root itself moves. Verify both joint representations.
	for _,suffix in {"Shoulder","Hip"} do
		for _,side in {"Right","Left"} do
			local old={Name=side.." "..suffix,ClassName="Motor6D"}
			local constraint={Name=side..suffix,ClassName="AnimationConstraint"}
			local rest=F(.8,.35,.2)*R(0,1.57,0)
			local rig={[old]=rest,[constraint]=rest}
			local travel=0
			local prev
			for frame=0,360 do
				local seconds=Flight.duration*frame/360
				Flight.pose(rig,seconds,false)
				local offset=old.C0.UpVector
				assert(((rest*constraint.Transform).UpVector-offset).Magnitude<.001)
				if prev and seconds>1 and seconds<4.8 then
					travel+=(offset-prev).Magnitude
				end
				prev=offset
			end
			assert(travel>5,old.Name.." appears frozen")
			assert((constraint.Transform.UpVector-V(0,1,0)).Magnitude<.001)
		end
	end
	local Acting=module("Acting")
	local s=rs.Library.MsGreen:Clone()
	local feet={}
	for _,p in s:GetChildren() do
		if p:IsA("BasePart") and p.CFrame.Y<1.5 then feet[p]=s.Jacket.CFrame:ToObjectSpace(p.CFrame) end
	end
	rb.implementMethod("Model","PivotTo",function(model,cf)
		local delta=cf*model.PrimaryPart.CFrame:Inverse()
		for _,p in model:GetChildren() do
			if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end
		end
	end)
	for frame=0,120 do
		local t=frame/120
		Acting.walk(s,feet,F(0,3.22,-9.45),t)
		local planted=0
		for part,rest in feet do
			local side=if rest.X>0 then 1 else -1
			local z,lift=Acting.foot(t,side)
			if part.Name=="Leg" then
				local ankle=part.CFrame*V(0,-part.Size.Y/2,0)
				assert((ankle-V(rest.X,.33+lift,z-9.45)).Magnitude<.002,"leg detached from shoe")
			elseif part.Name=="Shoe" then
				local sole=part.CFrame.Y-part.Size.Y/2
				assert(sole>=0 and sole<=.164)
				if sole<.006 then planted+=1 end
			end
		end
		assert(planted>=1,"no support foot")
		local _,a=Acting.foot(t,1)
		local _,b=Acting.foot(t,-1)
		assert(math.min(a,b)<.001 and math.max(a,b)<=.156)
	end
	assert(math.abs(s.Shoe.CFrame.Z+5.21-.081)<.01)
	for _,v in {"wrong","math","pencil","gates","mock","launchCry"} do
		local max=0
		for i=0,80 do max=math.max(max,Acting.mouth(v,i/20)) end
		assert(max>.25 and Acting.mouth(v,4)==0)
	end
	local joints={}
	for _,name in {"LeftHip","RightShoulder","Waist","Neck","RightElbow","LeftKnee","LeftAnkle","Left Hip","Right Shoulder"} do
		joints[{Name=name}]=F(.9,.4,.1)*R(0,1.57,0)
	end
	for i=0,120 do
		Flight.pose(joints,i/120*Flight.duration,false)
	end
	for joint,rest in joints do
		assert(change(joint.C0,rest)<.001 and (joint.C0.Position-rest.Position).Magnitude<.001)
	end
	for _,reduced in {false,true} do
		for i=0,60 do
			local root=Flight.land(joints,i/60,reduced)
			assert(root.Y>=-.23 and root.Y<=0)
			if i==18 then assert(root.Y<-.025) end
			if i==0 or i==60 then
				assert(root.Position.Magnitude<.001)
				for joint,rest in joints do assert(change(joint.C0,rest)<.001) end
			end
		end
	end
	local classic={}
	for _,name in {"Left Hip","Right Hip","Left Shoulder","Right Shoulder","Neck"} do
		classic[{Name=name}]=F(.6,.8,0)*R(0,-1.57,0)
	end
	for i=0,60 do
		local root=Flight.land(classic,i/60,false)
		assert(root.Y>-.025 and root.Y<=0)
		if i==18 then assert(root.Y<-.02) end
		if i==60 then
			assert(change(root,F())<.001)
			for joint,rest in classic do assert(change(joint.C0,rest)<.001) end
		end
	end
	for _,rig in {joints,classic} do
		for i=0,60 do
			local root=Flight.crash(rig,i/60,false,3)
			assert(root.Y>=-2.2 and root.Y<=.4)
			if i==0 or i==60 then
				assert(root.Position.Magnitude<.001 and change(root,F())<.001)
				for joint,rest in rig do assert(change(joint.C0,rest)<.001) end
			end
		end
		for i=0,60 do
			local root=Flight.dustOff(rig,i/60,false)
			assert(root.Y>=-.25 and root.Y<=0)
			if i==0 or i==60 then
				assert(root.Position.Magnitude<.001 and change(root,F())<.001)
				for joint,rest in rig do assert(change(joint.C0,rest)<.001) end
			end
		end
	end
	print("Gait contacts, dialogue timing and limb recovery passed")
end
local prior=require("@lune/process").args[1]
if prior then check(prior,false) end
check("../IQ-Escape-Campus.rbxl",true)
