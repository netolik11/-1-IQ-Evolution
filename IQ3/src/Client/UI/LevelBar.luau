-- Draw the active IQ step and the longer rebirth goal independently.
return function(hud, U, C)
	local F, L, D = U.frame, U.label, UDim2.fromOffset
	local width = 460
	local root = F(hud, 0, 0, width, 88, "FFFFFF", 0)
	root.Name = "LevelBar"
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.BackgroundTransparency = 1
	local scale = Instance.new("UIScale", root)

	local function resize(s, touch, layout)
		if not layout then
			local view = U.gui.AbsoluteSize
			local portrait = view.Y > view.X
			local share = if touch then (if portrait then 0.87 else 0.57) else 0.52
			local preferred = if touch then math.max(0.72, s * 1.12) else math.max(0.65, s)
			scale.Scale = math.min(preferred, math.max(1, view.X) * share / width)
			root.AnchorPoint = Vector2.new(0.5, 1)
			root.Position = UDim2.new(0.5, 0, 1, -math.max(9, math.round(15 * scale.Scale)))
			return
		end
		root.AnchorPoint = Vector2.new(0.5, 1)
		local targetScale
		local offsetX = layout.levelOffsetX or 0
		if layout.portrait then
			targetScale = math.clamp(layout.availW / width, 0.58, 0.96)
		elseif layout.landscapeTouch then
			local corridor = math.max(160, layout.corridorW or layout.availW)
			targetScale = math.clamp(math.min(layout.h / 680, corridor / width), 0.36, 0.82)
		else
			local corridor = math.max(220, layout.corridorW or layout.availW)
			targetScale = math.clamp(math.min(s * 0.95, corridor / width), 0.58, 1.12)
		end
		scale.Scale = targetScale
		local bottomOffset = layout.safeBot or math.max(9, math.round(15 * targetScale))
		root.Position = UDim2.new(0.5, offsetX, 1, -bottomOffset)
	end

	local function title(parent, name, x, y, w, h, size, color, align, z)
		local t = L(parent, "", x, y, w, h, size, color, align)
		t.Name = name
		t.Font = U.fonts.display
		t.TextSize = size or 20
		t.TextScaled = true
		t.TextWrapped = true
		t.ZIndex = z or 5
		return t
	end

	local shade = F(root, 17, 13, 442, 74, "07122F", 24)
	shade.BackgroundTransparency = 0.32
	local body = F(root, 16, 7, 442, 73, "FFFFFF", 23)
	body.Name = "Panel"
	body.ClipsDescendants = true
	body.ZIndex = 2
	U.gradient(body, "243E88", "0D1942", 80)
	U.stroke(body, "091333", 3)
	local banner = if U.applyWindowArt
		then U.applyWindowArt(body, "level_banner", 0, 0, nil, nil, 1, Enum.ScaleType.Crop)
		else nil
	if banner then
		banner.ImageTransparency = 0.14
		if U.round then
			U.round(banner, 23)
		end
	end
	local sheen = F(body, 14, 2, 414, 14, "FFFFFF", 10)
	sheen.Name = "Sheen"
	sheen.BackgroundTransparency = 0.88
	sheen.ZIndex = 2
	if U.studOverlay then
		U.studOverlay(body, {
			name = "StudPattern",
			tileSize = 18,
			alpha = 0.72,
			tint = "B6D8FF",
			zIndex = 2,
			radius = 23,
		})
	end
	local rim = F(body, 2, 2, 438, 69, "FFFFFF", 21)
	rim.BackgroundTransparency = 1
	rim.ZIndex = 3
	U.stroke(rim, "82D9FF", 1.5, 0.21)
	local nextLevel = title(body, "Next", 83, 7, 166, 25, 17, "BAF8FF", Enum.TextXAlignment.Left, 5)
	U.outline(nextLevel, 1.5, "0C2356")
	local chip = F(body, 248, 8, 176, 23, "5948B7", 12)
	chip.Name = "Goal"
	chip.ClipsDescendants = true
	chip.ZIndex = 4
	local edge = U.stroke(chip, "BDACFF", 1.3)
	if U.studOverlay then
		U.studOverlay(chip, {
			name = "StudChip",
			tileSize = 14,
			alpha = 0.68,
			tint = "FFFFFF",
			zIndex = 2,
			radius = 12,
		})
	end
	local goal = title(chip, "State", 5, 1, 166, 21, 14, "FFFFFF", nil, 5)

	local track = F(body, 79, 36, 347, 26, "081739", 13)
	track.Name = "Track"
	track.ClipsDescendants = true
	track.ZIndex = 4
	U.stroke(track, "607EB6", 1.5)
	if U.studOverlay then
		U.studOverlay(track, {
			name = "StudTrack",
			tileSize = 14,
			alpha = 0.76,
			tint = "4769A6",
			zIndex = 1,
			radius = 13,
		})
	end
	local fill = F(track, 0, 0, 0, 26, "FFFFFF", 13)
	fill.Name = "Fill"
	fill.ClipsDescendants = true
	fill.ZIndex = 2
	U.gradient(fill, "19E3C2", "198BFF", 5)
	if U.studOverlay then
		U.studOverlay(fill, {
			name = "StudFill",
			tileSize = 14,
			alpha = 0.56,
			tint = "FFFFFF",
			zIndex = 2,
			radius = 13,
		})
	end
	local gloss = F(fill, 0, 2, 0, 8, "FFFFFF", 8)
	gloss.Size = UDim2.new(0.94, 0, 0, 8)
	gloss.Position = UDim2.new(0.03, 0, 0, 2)
	gloss.BackgroundTransparency = 0.75
	gloss.ZIndex = 3
	for i = 1, 9 do
		local tick = F(track, math.round(i * 34.7), 3, 2, 20, "081739", 1)
		tick.BackgroundTransparency = 0.61
		tick.ZIndex = 4
	end
	local meter = title(track, "IQ", 6, 0, 335, 26, 18, "FFFFFF", nil, 6)
	U.outline(meter, 2, "071B41")

	-- Nested rings stay centered while the level-up animation scales the medal.
	local medal = F(root, 45, 43, 84, 84, "FFFFFF", 42)
	medal.Name = "Medal"
	medal.AnchorPoint = Vector2.new(0.5, 0.5)
	medal.ZIndex = 5
	local pop = Instance.new("UIScale", medal)
	U.stroke(medal, "101934", 3)
	U.gradient(medal, "FFF7AD", "FF921E", 70)
	local center = F(medal, 6, 6, 72, 72, "FFFFFF", 36)
	center.Name = "Center"
	center.ClipsDescendants = true
	U.gradient(center, "6547CC", "201A58", 90)
	U.stroke(center, "875221", 1.5)
	if U.studOverlay then
		U.studOverlay(center, {
			name = "StudMedal",
			tileSize = 16,
			alpha = 0.68,
			tint = "DDD6FE",
			zIndex = 2,
			radius = 36,
		})
	end
	local caption = title(center, "Caption", 6, 5, 60, 15, 11, "FFE18A", nil, 5)
	caption.Text = "LEVEL"
	local rank = title(center, "Rank", 4, 18, 64, 48, 48, "FFFFFF", nil, 5)
	U.outline(rank, 2.4, "140D48")
	for i = -1, 1 do
		local size = if i == 0 then 10 else 6
		local gem = F(medal, 42 + i * 14, 80 - math.abs(i) * 3, size, size, "FFFFFF", 1)
		gem.AnchorPoint = Vector2.new(0.5, 0.5)
		gem.Rotation = 45
		gem.ZIndex = 6
		U.gradient(gem, "FFFEBD", "FFA01B", 45)
		U.stroke(gem, "9A5114", 1)
	end

	local previous, previousIQ, previousCycle, previousPending, slide
	local function show(d)
		if previousIQ == d.iq and previousCycle == d.r and previousPending == d.pending then return end
		local level, earned, cost = C.iqLevel(d)
		local target = C.rebirthLevel(d.r)
		local met = target and level >= target
		local ready = met and d.pending == 0
		local motion = not U.isReduced() and previousCycle == d.r
		rank.Text = tostring(level)
		nextLevel.Text = if cost == 0 then "MAX IQ" else "NEXT LV. " .. (level + 1)
		meter.Text = if cost == 0 then C.f(d.iq) .. " IQ" else C.f(earned) .. " / " .. C.f(cost) .. " IQ"
		goal.Text = if not target then "MAX REBIRTHS"
			elseif ready then "REBIRTH READY"
			elseif met then "COLLECT WINS"
			else "REBIRTH  •  LV. " .. target
		chip.BackgroundColor3 = Color3.fromHex(if ready then "057653" elseif met then "A14E0D" else "5948B7")
		edge.Color = Color3.fromHex(if ready then "81FFD1" elseif met then "FFDD81" else "BDACFF")

		local size = UDim2.fromScale(if cost == 0 then 1 else earned / cost, 1)
		if slide then slide:Cancel() end
		if motion and previous == level then
			slide = U.tween(fill, 0.11, { Size = size })
		else
			fill.Size = size
			if motion and level > previous then
				pop.Scale = 1.14
				U.tween(pop, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
			end
		end
		previous, previousIQ, previousCycle, previousPending = level, d.iq, d.r, d.pending
	end
	return show, resize
end
