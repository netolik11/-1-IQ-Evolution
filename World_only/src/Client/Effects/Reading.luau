-- Render the server's current activity locally for nearby characters.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local V,F,R = Vector3.new,CFrame.new,CFrame.Angles
local pi = math.pi
local rate = require(RS.Shared.Config).autoStudyRate
local Reading = {}
local states = {}
local pulse = 0

local function release(state)
	state.model:Destroy()
	for _,joint in state.joints do
		if joint.Parent then joint.Transform = F() end
	end
end

local function mount(char,index,world,university)
	local source = RS.Library:FindFirstChild("Source"..index)
	if not source then return end
	local model=source:Clone()
	local scale=if index==8 then .49 elseif index==6 then .41 else .39
	local offsets, keys, joints = {}, {}, {}
	for _,part in model:GetChildren() do
		if university then part.Color=part.Color:Lerp(Color3.fromHex(if index%2==0 then "EDBB56" else "21ADAD"),.26) end
		part.Size *= scale
		part.CanQuery=false
		part.CanCollide=false
		part.Anchored=true
		offsets[part]=F(part.CFrame.Position*scale)*part.CFrame.Rotation
		if part.Name=="Key" then table.insert(keys,part) end
	end
	for _,joint in char:GetDescendants() do
		if joint:IsA("Motor6D") or joint:IsA("AnimationConstraint") then
			local name=joint.Name:gsub(" ","")
			if name:find("Shoulder") or name:find("Elbow") or name=="Neck" then
				joints[name]=joint
			end
		end
	end
	model.Parent=world
	return {index=index,model=model,offsets=offsets,keys=keys,joints=joints,char=char}
end

-- Rotate relative to each joint's rest axes (R6, R15 or constraint rigs).
local function pose(state,name,rotation)
	local joint=state.joints[name]
	if joint and joint.Parent then
		local rest = if joint:IsA("Motor6D") then joint.C0 else joint.Attachment0 and joint.Attachment0.CFrame
		if rest then joint.Transform=rest.Rotation:Inverse()*rotation*rest.Rotation end
	end
end

local function animate(state, root, t, quiet, extra)
	local index=state.index
	local typing=index==8
	local tablet=index==6
	local moving=not quiet
	local phase=if moving then t%1 else 0
	local turn=math.clamp((phase-.25)/.64,0,1)
	turn=turn*turn*(3-2*turn)
	local reach=math.sin(turn*pi)
	local stroke=if moving then math.sin(t*19)*.11+extra*.1 else 0
	local origin=root.CFrame * F(0,if typing then -.28 else .04,if typing then -1.97 else -1.68)
		* R(if typing then .04 else .43,0,0)
	local page=state.model:FindFirstChild("Leaf")
	local selected=if #state.keys>0 then state.keys[math.floor(t*6)%#state.keys+1] else nil
	for part,offset in state.offsets do
		local localCF=offset
		if part==page then
			part.Transparency=if phase<=.25 or phase>=.89 then 1 else 0
			localCF=F(0,offset.Y,0)*R(0,0,turn*pi)*F(offset.X,0,0)
		elseif part==selected and moving then
			localCF=offset*F(0,-.035,0)
		elseif part.Name=="Cursor" then
			part.Transparency=if phase>.5 then 1 else 0
		elseif part.Name=="Selector" then
			localCF=offset*F((turn-.5)*.84,0,0)
		end
		part.CFrame=origin*localCF
	end
	pose(state,"Neck",R(-.34,0,0))
	for _,side in {-1,1} do
		local prefix=if side<0 then "Left" else "Right"
		local bend=if state.joints[prefix.."Elbow"] then .55 else 0
		local sweep=if not typing and side==1 then reach else 0
		local lift=if typing then stroke*side else sweep*.21
		local inward=if typing then .37 else .28+sweep*(if tablet then .38 else .73)
		pose(state,prefix.."Shoulder",R(0,side*inward,0)*R(1.18+lift-bend*.48,0,0))
		pose(state,prefix.."Elbow",R(bend+lift*.4,0,0))
	end
end

function Reading.tap()
	pulse=os.clock()
end
function Reading.bind(U,world,view)
	world=world or workspace
	Run.PreSimulation:Connect(function(dt)
		local t=os.clock()
		local camera=view or world.CurrentCamera
		for _,p in Players:GetPlayers() do
			local char=p.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local active=root and p:GetAttribute("StudyZone")
			if U.inCinema or not camera or (active and (camera.CFrame.Position-root.CFrame.Position).Magnitude>70) then active=nil end
			local state=states[p]
			if state and (state.index~=active or state.char~=char) then
				release(state)
				states[p]=nil
				state=nil
			end
			if active and not state then
				state=mount(char,active,world,p:GetAttribute("University")==true)
				states[p]=state
			end
			if state then
				local extra=if p==Players.LocalPlayer then math.max(0,1-(t-pulse)*6) else 0
				state.cycles = (state.cycles or 0) + dt * rate
				animate(state,root,state.cycles,U.isReduced(),extra)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		if states[p] then release(states[p]); states[p]=nil end
	end)
end
return Reading
