-- Exercise the shipped motion code with simulated player, camera and frame events.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local data=rb.deserializePlace(fs.readFile("../IQ-Escape-Campus.rbxl"))
local rs=data:GetService("ReplicatedStorage")
local folder=data:GetService("StarterPlayer").StarterPlayerScripts.Campus.Effects
local stage=rb.Instance.new("Folder")
local F=rb.CFrame.new
local driver,removed
local sim={PreSimulation={Connect=function(_,fn) driver=fn end}}
local char=rb.Instance.new("Model")
local root=rb.Instance.new("Part")
root.Name="HumanoidRootPart"
root.CFrame=F(0,3,0)
root.Parent=char
local index
local player={Character=char,GetAttribute=function() return index end}
local players={LocalPlayer=player,GetPlayers=function() return {player} end,PlayerRemoving={Connect=function(_,fn) removed=fn end}}
local services={Players=players,RunService=sim,ReplicatedStorage=rs}
local env={Vector3=rb.Vector3,CFrame=rb.CFrame}
env.require=function(module) return lua.load(module.Source)() end
env.game={GetService=function(_,n) return services[n] end}
local camera=rb.Instance.new("Camera")
camera.Name="CurrentCamera"
camera.CFrame=F()

local reading=lua.load(folder.Reading.Source,{environment=env,injectGlobals=true})()
local U={isReduced=function() return false end}
reading.bind(U,stage,camera)
for _,rig in {"R6","R15"} do
	local shoulder=rb.Instance.new("Motor6D")
	shoulder.Name=if rig=="R6" then "Right Shoulder" else "RightShoulder"
	shoulder.C0=F()
	shoulder.Parent=char
	local elbow=rb.Instance.new("Motor6D")
	if rig=="R15" then elbow.Name="RightElbow"; elbow.C0=F(); elbow.Parent=char end
	for i=1,8 do
		index=i
		local low,high=100,-100
		local cycles,wasHigh=0,false
		local minimum,maximum=100,-100
		for frame=1,60 do
			driver(1/60)
			local m=stage["Source"..i]
			local marker=if i==8 then m.Cursor elseif i==6 then m.Selector else m.Leaf
			local x=if i==8 then marker.Transparency else marker.CFrame.X
			local isHigh=if i==8 then x==1 elseif i==6 then x>0 else marker.Transparency==0
			if isHigh and not wasHigh then cycles+=1 end
			wasHigh=isHigh
			low,high=math.min(low,x),math.max(high,x)
			local y=shoulder.Transform.LookVector.Y
			minimum,maximum=math.min(minimum,y),math.max(maximum,y)
		end
		assert(cycles==3,rig..i.." cycles: "..cycles)
		assert(high-low>.3 and maximum-minimum>.01,rig..i)
		index=nil
		driver(0)
		assert(not stage:FindFirstChild("Source"..i))
		assert(shoulder.Transform==F())
	end
	shoulder:Destroy()
	elbow:Destroy()
end
removed(player)
print("16 station/rig combinations: page turns, swipes, typing, arm motion and cleanup passed")
