local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs=data:GetService("ReplicatedStorage")
local room=rs.Library.Classroom:Clone()
local effects=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local env={game=data}
for k,v in rb do env[k]=v end
rb.implementMethod("Instance","WaitForChild",function(parent,name) return assert(parent:FindFirstChild(name)) end)
local A=lua.load(rs.Shared.Assets.Art.Source,{environment=env,injectGlobals=true})()
local react=lua.load(effects.ClassReaction.Source,{environment=env,injectGlobals=true})()
local src=effects.Intro.Source
assert(src:find('U.schoolAudio("mock"',1,true)<src:find('ClassReaction.play',1,true))
local button=assert(src:find('U.schoolAudio("armConsole"',1,true))
local line=assert(src:find('speak("gates"',1,true))
local duration=assert(src:find("local launchDur = Launcher.duration",line,true))
local release=assert(src:find("animate(launchDur,",duration,true))
local blast=assert(src:find('U.schoolAudio("buttonBlast"',1,true))
assert(button<line and line<release and release<blast)
assert(not src:find('U.schoolAudio("buttonBlast"',blast+1,true))
assert(src:find('respond("launchCry"',1,true))
for _,k in {"classLaugh","buttonBlast","launchCry","armConsole","skyRush","roomTone","floorStep","scribble"} do
	assert(effects.Audio.Source:find(k..'="wav"',1,true))
	assert(fs.readFile("audio/"..k..".wav"):sub(1,4)=="RIFF")
end
local initial={}
for _,p in room:GetDescendants() do
	if p:IsA("BasePart") then initial[p]=p.CFrame end
end
local count=#room:GetDescendants()
local actors={room.Faculty1,room.Faculty3,room.Faculty4,room.Faculty5}
for _,reduced in {false,true} do
	for _,aspect in {16/9,9/16} do
		local cam,fov
		local function shotAt(eye,aim,angle)
			cam=rb.CFrame.lookAt(eye,aim)
			fov=math.tan(math.rad(angle/2))
		end
		local function check(p)
			local point=cam:PointToObjectSpace(p)
			assert(point.Z<0 and math.abs(point.Y)<-point.Z*fov and math.abs(point.X)<-point.Z*fov*aspect,tostring(point))
		end
		local function animate(duration,fn)
			for j=0,100 do
				fn(j/100)
				for _,m in actors do
					local gui=m.Head.ClassLaugh
					check(m.Head.CFrame.Position)
					if gui.Enabled then check(m.Head.CFrame.Position+gui.StudsOffsetWorldSpace) end
					assert(initial[m.Knee]==m.Knee.CFrame and initial[m.Arm]==m.Arm.CFrame)
					if j==50 then
						assert(gui.Enabled and m.Laugh.Transparency==0 and m.Head.CFrame~=initial[m.Head])
					end
				end
			end
			return true
		end
		local sounds=0
		local U={schoolAudio=function(k) assert(k=="classLaugh") sounds+=1 end}
		assert(react.play(room,A,U,nil,animate,shotAt,rb.Vector3.new,aspect,reduced))
		assert(count==#room:GetDescendants() and sounds==1)
		for p,cf in initial do assert(p.CFrame==cf,p.Name) end
	end
end
print("Classroom: all 4 laughing poses, eye lines, captions, audio and reset passed")
