return function()
	local lighting = game.Lighting
	lighting.ClockTime = 14
	lighting.GlobalShadows = true
	lighting.ShadowSoftness = 0.32
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Saturation = 0.105
	tone.Contrast = 0.045
	tone.TintColor = Color3.fromHex("FFFCF6")
	tone.Parent = lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.044
	rays.Spread = 0.24
	rays.Parent = lighting
	lighting.Brightness = 2.4
	lighting.Ambient = Color3.fromHex("9D9AC2")
	lighting.OutdoorAmbient = Color3.fromHex("BBDDF5")
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.17
	bloom.Threshold = 1.2
	bloom.Parent = lighting
	return workspace:WaitForChild("Map")
end
