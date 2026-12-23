-- Local appearance only. The server computes the actual gain from the player's position.
return function(map, C)
	local zones = {}
	local black = Color3.fromRGB(6, 6, 9)
	local slate = Color3.fromRGB(33, 48, 78)
	local white = Color3.fromRGB(255, 255, 255)
	for i, v in C.zones do
		local pad = map:WaitForChild("Zone" .. i)
		local target = map:WaitForChild("Target" .. i)
		local bay = map:WaitForChild("Study courts"):WaitForChild(string.format("Bay %02d", i))
		local mat = map:WaitForChild("TrainingMat" .. i)
		local parts, labels = {}, {}
		for _, model in {target, bay} do
			for _, p in model:GetDescendants() do
				if p:IsA("BasePart") then
					parts[p] = {p.Color, p.Material}
				elseif p:IsA("LayerCollector") then
					labels[p] = p.Enabled
				end
			end
		end
		local outline = Instance.new("Highlight")
		outline.Adornee = target
		outline.FillTransparency = 1
		outline.OutlineColor = white
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Enabled = false
		outline.Parent = target
		local caption = pad:WaitForChild("BillboardGui"):WaitForChild("TextLabel")
		local sign = bay:WaitForChild("Station"):WaitForChild("SurfaceGui"):WaitForChild("TextLabel")
		local color, material, center, size = pad.Color, pad.Material, mat.Color, mat.Size
		local wasLocked
		zones[i] = function(rebirths)
			local locked = rebirths < v[2]
			if locked == wasLocked then return end
			wasLocked = locked
			pad.Color = if locked then white else color
			pad.Material = if locked then Enum.Material.SmoothPlastic else material
			mat.Color = if locked then black else center
			mat.Size = if locked then Vector3.new(size.X, pad.Size.Y - 0.24, pad.Size.Z - 0.24) else size
			outline.Enabled = locked
			for part, original in parts do
				part.Color = if locked then slate:Lerp(original[1], if part.Name=="Cap" then .64 else .29) else original[1]
				part.Material = if locked then Enum.Material.SmoothPlastic else original[2]
			end
			for gui, enabled in labels do gui.Enabled = enabled and not locked end
			local status = if locked then "LOCKED • " .. v[2] .. (if v[2] == 1 then " Rebirth" else " Rebirths") else "Study here!"
			caption.Text = v[1] .. "  ×" .. v[3] .. "\n" .. status
			sign.Text = caption.Text
			sign.Parent.Enabled=true
		end
	end
	return function(rebirths)
		for _, update in zones do update(rebirths) end
	end
end
