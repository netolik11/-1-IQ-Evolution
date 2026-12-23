return function()
	local lighting = game.Lighting
	lighting.ClockTime = 15
	lighting.GeographicLatitude = 28
	lighting.EnvironmentDiffuseScale = 0.39
	lighting.EnvironmentSpecularScale = 0.32
	lighting.ExposureCompensation = -.09
	local sky = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	sky.Density = 0.215
	sky.Offset = 0.16
	sky.Color = Color3.fromHex("D7EAFF")
	sky.Decay = Color3.fromHex("94ACDC")
	sky.Glare = 0.09
	sky.Haze = 0.75
	sky.Parent = lighting
	lighting.GlobalShadows = true
	lighting.ShadowSoftness = .53
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "CampusTone"
	tone.Saturation = .053
	tone.Contrast = .062
	tone.TintColor = Color3.fromHex("FFFCF6")
	tone.Parent = lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = .032
	rays.Spread = 0.24
	rays.Parent = lighting
	lighting.Brightness = 2.52
	lighting.Ambient = Color3.fromHex("8586A0")
	lighting.OutdoorAmbient = Color3.fromHex("A4C4E2")
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = .11
	bloom.Size = 22
	bloom.Threshold = 1.16
	bloom.Parent = lighting
	require(script.Parent.Runway).start(require(game.ReplicatedStorage.Shared.Config))
	local map=workspace:WaitForChild("Map")
	local function connect(gate,destination)
		local door=gate.Portal
		door.ProximityPrompt.Triggered:Connect(function(player)
			local char=player.Character
			local root=char and char:FindFirstChild("HumanoidRootPart")
			local human=char and char:FindFirstChildOfClass("Humanoid")
			if not root or not human or human.Health<=0 or (root.Position-door.Position).Magnitude>10 then return end
			root.AssemblyLinearVelocity=Vector3.zero
			char:PivotTo(destination)
		end)
	end
	connect(map.Dimension,CFrame.new(2000,4,30))
	for _,g in {map.Nexus.Return,map.Nexus.Finish} do
		connect(g,CFrame.lookAt(Vector3.new(21,4,-18),Vector3.new(0,4,4)))
	end
	-- Local Studio server only. No client remote or persisted test controls.
	if game:GetService("RunService"):IsStudio() then
		local preview=Instance.new("BindableEvent")
		preview.Name="PreviewShow"
		preview.Event:Connect(function(name)
			map:SetAttribute("WorldShow",if type(name)=="string" then name.."|"..workspace:GetServerTimeNow().."|8|42" else nil)
		end)
		preview.Parent=script
	end
	return map
end
