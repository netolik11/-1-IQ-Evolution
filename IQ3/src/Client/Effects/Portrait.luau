-- Use the same geometry as the in-world expression in the existing IQ counter.
return function(card, Art, U)
	local view = Instance.new("ViewportFrame")
	view.Name = "IQPortrait"
	view.Size = UDim2.fromOffset(38,38)
	view.Position = UDim2.fromOffset(4,2)
	view.BackgroundTransparency = 1
	view.ZIndex = 4
	view.Ambient = Color3.fromRGB(213,204,193)
	view.LightColor = Color3.fromRGB(255,250,240)
	view.LightDirection = Vector3.new(1,-1,1)
	view.Parent = card
	local camera = Instance.new("Camera")
	camera.FieldOfView = 29
	camera.CFrame = CFrame.lookAt(Vector3.new(0,.05,-4),Vector3.zero)
	camera.Parent = view
	view.CurrentCamera = camera
	local active,model
	return function(iq)
		local level = Art.faceStage(iq)
		if level == active then return end
		if model then model:Destroy() end
		model = Art.copy("Expression"..level,view)
		if active and not U.isReduced() then
			view.Rotation = -13
			U.tween(view,.31,{Rotation=0},Enum.EasingStyle.Back)
		end
		active = level
	end
end
