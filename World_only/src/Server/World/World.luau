return function()
	local lighting = game.Lighting
	lighting.ClockTime = 15
	lighting.GeographicLatitude = 28
	lighting.EnvironmentDiffuseScale = 0.39
	lighting.EnvironmentSpecularScale = 0.32
	lighting.ExposureCompensation = -0.19
	local sky = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	sky.Density = 0.215
	sky.Offset = 0.16
	sky.Color = Color3.fromHex("D7EAFF")
	sky.Decay = Color3.fromHex("94ACDC")
	sky.Glare = 0.09
	sky.Haze = 0.75
	sky.Parent = lighting
	lighting.GlobalShadows = true
	lighting.ShadowSoftness = 0.32
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "CampusTone"
	tone.Saturation = 0.085
	tone.Contrast = 0.045
	tone.TintColor = Color3.fromHex("FFFCF6")
	tone.Parent = lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.065
	rays.Spread = 0.24
	rays.Parent = lighting
	lighting.Brightness = 2.27
	lighting.Ambient = Color3.fromHex("77779E")
	lighting.OutdoorAmbient = Color3.fromHex("A4C4E2")
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.154
	bloom.Size = 22
	bloom.Threshold = 1.16
	bloom.Parent = lighting
	require(script.Parent.Runway).start(require(game.ReplicatedStorage.Shared.Config))
	return workspace:WaitForChild("Map")
end
