-- Each player sees their own purchase and equipment state.
local equipped = Color3.fromHex("29D969")
local available = Color3.fromHex("FFDD32")
local locked = Color3.fromHex("F03845")

return function(map, C)
	local floors = {}
	for i in C.skins do
		floors[i] = { anchor = map:WaitForChild("Look"..i).CFrame.Position, pieces = {} }
	end
	-- The upper gallery keeps its disks outside the individual portrait models.
	for _,piece in map:WaitForChild("Honor stands"):GetDescendants() do
		if (piece.Name == "Pedestal" or piece.Name == "Rim") and piece:IsA("BasePart") then
			local nearest, distance = nil, math.huge
			for _,floor in floors do
				local delta = (piece.CFrame.Position - floor.anchor).Magnitude
				if delta < distance then nearest, distance = floor, delta end
			end
			nearest.pieces[piece] = piece.Color
		end
	end
	return function(d)
		local nextSkin = C.nextSkin(d)
		local catalog = C.catalog(d)
		for i,floor in floors do
			local color = if d.skin == i then equipped
				elseif d.owned[i] then nil
				elseif i == nextSkin and d.wins >= catalog.skins[i][2] then available
				else locked
			for piece,original in floor.pieces do
				piece.Color = color or original
			end
		end
	end
end
