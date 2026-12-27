local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")

local Navigator = {}

-- Gallery bounds include the whole terrace. Highlight only the desired figure.
function Navigator.standPortrait(map, index)
	local gallery = map:FindFirstChild("Honor stands")
	if not gallery then return nil end
	local display = gallery:FindFirstChild(string.format("Look %02d", index)) or gallery:FindFirstChild("Look" .. index)
	return display and display:FindFirstChild("Portrait" .. index)
end

local MAX_POINTS = 28
local SEGMENT_COUNT = MAX_POINTS - 1
local COMPUTE_INTERVAL = 0.25
local MOVE_THRESHOLD = 2.2
local RIBBON_Y = 0.16
local RIBBON_WIDTH = 0.52
local HIGHLIGHT_POOL = 6
local UP = Vector3.yAxis

local col = Color3.fromHex

local function flatUnit(v, fallback)
	local f = Vector3.new(v.X, 0, v.Z)
	local m = f.Magnitude
	if m > 1e-4 then
		return f / m
	end
	return fallback or Vector3.zAxis
end

local function itemBounds(inst)
	if inst:IsA("Model") then
		local ok, cf, sz = pcall(inst.GetBoundingBox, inst)
		if ok and cf and sz then
			return cf.Position, sz
		end
		local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
		if p then
			return p.Position, p.Size
		end
	elseif inst:IsA("BasePart") then
		return inst.Position, inst.Size
	end
	return nil, nil
end

local function hasVisibleGeometry(inst)
	if inst:IsA("BasePart") then
		return inst.Transparency < 0.95 and inst.LocalTransparencyModifier < 0.95
	end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 and d.LocalTransparencyModifier < 0.95 then
			return true
		end
	end
	return false
end

local function isDynamicTrackBarrier(part, campus)
	local cur = part
	while cur and cur ~= campus do
		local n = cur.Name
		if n:match("^Board%d+$") or n:match("^Gate%d+$") or n == "Milestones" or n == "NavHost" then
			return true
		end
		cur = cur.Parent
	end
	return false
end

function Navigator.new(U, C)
	local self = {}
	local campusData = {}
	local rebirthAnchors = {}

	local navHost = Instance.new("Part")
	navHost.Name = "NavHost"
	navHost.Anchored = true
	navHost.CanCollide = false
	navHost.CanQuery = false
	navHost.CanTouch = false
	navHost.CastShadow = false
	navHost.Transparency = 1
	navHost.Size = Vector3.new(0.2, 0.2, 0.2)
	navHost.Position = Vector3.new(0, -100, 0)
	navHost.Parent = workspace

	local attachments = table.create(MAX_POINTS)
	local beams = table.create(SEGMENT_COUNT)
	local ribbonColor = ColorSequence.new(col("FFE033"), col("38BDF8"))
	for i = 1, MAX_POINTS do
		local a = Instance.new("Attachment")
		a.Name = "NavPt" .. i
		a.Parent = navHost
		attachments[i] = a
	end
	for i = 1, SEGMENT_COUNT do
		local b = Instance.new("Beam")
		b.Name = "NavSeg" .. i
		b.FaceCamera = false
		b.Width0 = RIBBON_WIDTH
		b.Width1 = RIBBON_WIDTH
		b.Color = ribbonColor
		b.Transparency = NumberSequence.new(0.12)
		b.LightEmission = 0.5
		b.Segments = 2
		b.CurveSize0 = 0
		b.CurveSize1 = 0
		b.Enabled = false
		b.Attachment0 = attachments[i]
		b.Attachment1 = attachments[i + 1]
		b.Parent = navHost
		beams[i] = b
	end

	local highlights = table.create(HIGHLIGHT_POOL)
	for i = 1, HIGHLIGHT_POOL do
		local h = Instance.new("Highlight")
		h.Name = if i == 1 then "NavHighlight" else "NavHighlight" .. i
		h.FillColor = col("FFE033")
		h.FillTransparency = 0.3
		h.OutlineColor = col("FFF9C4")
		h.OutlineTransparency = 0.05
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Enabled = false
		h.Parent = navHost
		highlights[i] = h
	end

	local overflowProxy = Instance.new("Model")
	overflowProxy.Name = "NavHighlightOverflow"
	overflowProxy.Parent = navHost

	local zoneAreaPad = Instance.new("Part")
	zoneAreaPad.Name = "NavZoneAreaPad"
	zoneAreaPad.Shape = Enum.PartType.Cylinder
	zoneAreaPad.Anchored = true
	zoneAreaPad.CanCollide = false
	zoneAreaPad.CanQuery = false
	zoneAreaPad.CanTouch = false
	zoneAreaPad.CastShadow = false
	zoneAreaPad.Material = Enum.Material.SmoothPlastic
	zoneAreaPad.Color = col("FFE033")
	zoneAreaPad.Transparency = 0.35
	zoneAreaPad.Size = Vector3.new(0.12, 11.6, 11.6)

	local goalAnchor = Instance.new("Attachment")
	goalAnchor.Name = "NavGoalAnchor"
	goalAnchor.Parent = navHost

	local arrow = Instance.new("BillboardGui")
	arrow.Name = "NavArrow"
	arrow.Size = UDim2.fromOffset(58, 52)
	arrow.AlwaysOnTop = true
	arrow.Adornee = goalAnchor
	arrow.Enabled = false
	arrow.Parent = U.gui
	local arrowLbl = U.label(arrow, "▼", 0, 0, 58, 52, 46, "FFD044")
	arrowLbl.Size = UDim2.fromScale(1, 1)
	arrowLbl.TextScaled = true
	arrowLbl.TextStrokeTransparency = 0.05

	local okPath, path = pcall(function()
		return PathfindingService:CreatePath({
			AgentRadius = 2.5,
			AgentHeight = 5.0,
			AgentCanJump = false,
			WaypointSpacing = 3.0,
			Costs = { Grass = 50, LeafyGrass = 50, Ground = 10, PlanterCurb = 80 },
		})
	end)

	local walkableParams = RaycastParams.new()
	walkableParams.FilterType = Enum.RaycastFilterType.Include
	walkableParams.RespectCanCollide = false
	walkableParams.IgnoreWater = true

	local obstacleParams = RaycastParams.new()
	obstacleParams.FilterType = Enum.RaycastFilterType.Include
	obstacleParams.RespectCanCollide = true
	obstacleParams.IgnoreWater = true

	local fallbackRayParams = RaycastParams.new()
	fallbackRayParams.FilterType = Enum.RaycastFilterType.Exclude
	fallbackRayParams.RespectCanCollide = true
	fallbackRayParams.IgnoreWater = true

	local billboardScale = 1
	local lastComputeAt = 0
	local lastOrigin = nil
	local lastTargetKey = nil
	local lastHighlightKey = nil
	local reqId = 0

	local computedWaypoints = {}
	local headSeg = 1
	local activeRoot = nil
	local activeInfo = nil
	local activeArrowBase = nil

	local function projectFloor(info, x, z, fallbackY)
		local baseY = if info then info.baseFloorY else (fallbackY or 0)
		if info and #info.walkable > 0 then
			walkableParams.FilterDescendantsInstances = info.walkable
			local hit = workspace:Raycast(Vector3.new(x, baseY + 5.5, z), Vector3.new(0, -12, 0), walkableParams)
			if hit then
				return Vector3.new(x, math.min(hit.Position.Y, baseY + 0.55) + RIBBON_Y, z)
			end
		end
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		fallbackRayParams.FilterDescendantsInstances = if char then { char, navHost } else { navHost }
		local hit = workspace:Raycast(Vector3.new(x, baseY + 6.0, z), Vector3.new(0, -16, 0), fallbackRayParams)
		if hit then
			local maxY = if math.abs(x - 2000) <= 60 then hit.Position.Y else math.min(hit.Position.Y, baseY + 0.55)
			return Vector3.new(x, maxY + RIBBON_Y, z)
		end
		return Vector3.new(x, baseY + RIBBON_Y, z)
	end

	local function hasObstacleBetween(info, a, b)
		if not info or #info.obstacles == 0 then
			return false
		end
		local y = info.baseFloorY + 0.75
		local origin = Vector3.new(a.X, y, a.Z)
		local delta = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
		if delta.Magnitude < 0.15 then
			return false
		end
		obstacleParams.FilterDescendantsInstances = info.obstacles
		return workspace:Raycast(origin, delta, obstacleParams) ~= nil
	end

	local function pointBlocked(info, x, z)
		if not info or #info.obstacles == 0 then
			return false
		end
		obstacleParams.FilterDescendantsInstances = info.obstacles
		local baseY = info.baseFloorY
		if workspace:Raycast(Vector3.new(x, baseY + 5.2, z), Vector3.new(0, -4.6, 0), obstacleParams) then
			return true
		end
		for _, off in { Vector2.new(0.85, 0), Vector2.new(-0.85, 0), Vector2.new(0, 0.85), Vector2.new(0, -0.85) } do
			if workspace:Raycast(Vector3.new(x + off.X, baseY + 5.2, z + off.Y), Vector3.new(0, -4.6, 0), obstacleParams) then
				return true
			end
		end
		return false
	end

	local function findClearApproach(info, cx, cz, rootPos, minR, maxR, checkCenter)
		if checkCenter and not pointBlocked(info, cx, cz) then
			return projectFloor(info, cx, cz, info and info.baseFloorY)
		end
		local toPlayer = flatUnit(Vector3.new(rootPos.X - cx, 0, rootPos.Z - cz), Vector3.zAxis)
		local baseAngle = math.atan2(toPlayer.X, toPlayer.Z)
		local offsets = { 0, 0.62, -0.62, 1.25, -1.25, 1.95, -1.95, math.pi }
		for _, r in { minR, (minR + maxR) * 0.5, maxR } do
			for _, da in offsets do
				local ang = baseAngle + da
				local px = cx + math.sin(ang) * r
				local pz = cz + math.cos(ang) * r
				if not pointBlocked(info, px, pz) then
					return projectFloor(info, px, pz, info and info.baseFloorY)
				end
			end
		end
		return projectFloor(info, cx + toPlayer.X * minR, cz + toPlayer.Z * minR, info and info.baseFloorY)
	end

	local function bevelCorners(info, pts)
		if #pts < 3 then
			return pts
		end
		local out = { pts[1] }
		for i = 2, #pts - 1 do
			local prevPt, curPt, nextPt = pts[i - 1], pts[i], pts[i + 1]
			local vIn = Vector3.new(curPt.X - prevPt.X, 0, curPt.Z - prevPt.Z)
			local vOut = Vector3.new(nextPt.X - curPt.X, 0, nextPt.Z - curPt.Z)
			local lenIn, lenOut = vIn.Magnitude, vOut.Magnitude
			if lenIn >= 0.9 and lenOut >= 0.9 and (vIn / lenIn):Dot(vOut / lenOut) < 0.96 and #out <= MAX_POINTS - 3 then
				local r = math.min(1.0, lenIn * 0.3, lenOut * 0.3)
				local uIn, uOut = vIn / lenIn, vOut / lenOut
				local pIn = projectFloor(info, curPt.X - uIn.X * r, curPt.Z - uIn.Z * r, curPt.Y)
				local pOut = projectFloor(info, curPt.X + uOut.X * r, curPt.Z + uOut.Z * r, curPt.Y)
				if not hasObstacleBetween(info, pIn, pOut) then
					table.insert(out, pIn)
					table.insert(out, pOut)
				else
					table.insert(out, curPt)
				end
			else
				table.insert(out, curPt)
			end
			if #out >= MAX_POINTS - 1 then
				break
			end
		end
		table.insert(out, pts[#pts])
		return out
	end

	local function computeFallback(d, info, startPos, endPos)
		local off = C.offset(d)
		local floorY = if info then info.baseFloorY else startPos.Y
		if (startPos.Z < -48) ~= (endPos.Z < -48) then
			local throat = projectFloor(info, off, -44, floorY)
			if startPos.Z >= -48 and hasObstacleBetween(info, startPos, throat) then
				local aisle = projectFloor(info, startPos.X, 4, floorY)
				local centerHub = projectFloor(info, off, 4, floorY)
				return { startPos, aisle, centerHub, throat, endPos }
			end
			return { startPos, throat, endPos }
		end
		if startPos.Z >= -48 and hasObstacleBetween(info, startPos, endPos) then
			local p1 = projectFloor(info, startPos.X, 4, floorY)
			local p2 = projectFloor(info, endPos.X, 4, floorY)
			return bevelCorners(info, { startPos, p1, p2, endPos })
		end
		return { startPos, endPos }
	end

	local function clearHighlights()
		lastHighlightKey = nil
		zoneAreaPad.Parent = nil
		for _, child in overflowProxy:GetChildren() do
			child:Destroy()
		end
		for i = 1, HIGHLIGHT_POOL do
			highlights[i].Enabled = false
			highlights[i].Adornee = nil
		end
	end

	local function applyHighlights(spec, info)
		if lastHighlightKey == spec.key then
			return
		end
		clearHighlights()
		lastHighlightKey = spec.key

		local adornees = {}
		local overflowParts = {}
		local maxDirect = HIGHLIGHT_POOL - 1

		for _, inst in spec.adornees do
			if inst and inst.Parent and hasVisibleGeometry(inst) then
				if #adornees < maxDirect or inst:IsA("Model") then
					if #adornees < HIGHLIGHT_POOL and not (spec.needZonePad and #adornees >= maxDirect) then
						table.insert(adornees, inst)
					elseif inst:IsA("BasePart") then
						table.insert(overflowParts, inst)
					end
				elseif inst:IsA("BasePart") then
					table.insert(overflowParts, inst)
				end
			end
		end

		local useProxy = false
		if spec.needZonePad and spec.zoneCenter then
			local baseY = if info then info.baseFloorY else 0
			zoneAreaPad.CFrame = CFrame.new(spec.zoneCenter.X, baseY + 0.06, spec.zoneCenter.Z)
				* CFrame.Angles(0, 0, math.pi * 0.5)
			zoneAreaPad.Parent = overflowProxy
			useProxy = true
		end
		for _, part in overflowParts do
			local okClone, ghost = pcall(function()
				local c = Instance.new("Part")
				c.Size = part.Size
				c.CFrame = part.CFrame
				c.Shape = if part:IsA("Part") then part.Shape else Enum.PartType.Block
				c.Anchored = true
				c.CanCollide = false
				c.CanQuery = false
				c.CanTouch = false
				c.CastShadow = false
				c.Color = part.Color
				c.Material = part.Material
				c.Transparency = math.clamp(part.Transparency, 0.02, 0.85)
				c.Parent = overflowProxy
				return c
			end)
			if okClone and ghost then
				useProxy = true
			end
		end

		local slot = 0
		for _, inst in adornees do
			if slot >= (if useProxy then HIGHLIGHT_POOL - 1 else HIGHLIGHT_POOL) then
				break
			end
			slot += 1
			highlights[slot].Adornee = inst
			highlights[slot].Enabled = true
		end
		if useProxy then
			slot += 1
			highlights[slot].Adornee = overflowProxy
			highlights[slot].Enabled = true
		end
	end

	local function hidePath()
		clearHighlights()
		arrow.Enabled = false
		computedWaypoints = {}
		headSeg = 1
		activeRoot = nil
		activeArrowBase = nil
		for i = 1, SEGMENT_COUNT do
			beams[i].Enabled = false
		end
	end

	local function renderRibbonFromPlayer(rootPos)
		local total = #computedWaypoints
		if total < 2 then
			for i = 1, SEGMENT_COUNT do
				beams[i].Enabled = false
			end
			return
		end

		local floorY = if activeInfo then activeInfo.baseFloorY else (rootPos.Y - 3.0)
		local px, pz = rootPos.X, rootPos.Z

		local bestK = math.clamp(headSeg, 1, total - 1)
		local bestD2 = math.huge
		local searchEnd = math.min(total - 1, bestK + 6)
		for k = bestK, searchEnd do
			local a, b = computedWaypoints[k], computedWaypoints[k + 1]
			local abx, abz = b.X - a.X, b.Z - a.Z
			local ab2 = abx * abx + abz * abz
			local t = if ab2 > 1e-4 then math.clamp(((px - a.X) * abx + (pz - a.Z) * abz) / ab2, 0, 1) else 0
			local dx = px - (a.X + abx * t)
			local dz = pz - (a.Z + abz * t)
			local d2 = dx * dx + dz * dz
			if d2 <= bestD2 + 0.15 then
				bestD2 = d2
				bestK = k
			end
		end
		headSeg = bestK

		local firstAhead = bestK + 1
		while firstAhead < total do
			local wp = computedWaypoints[firstAhead]
			local dx, dz = wp.X - px, wp.Z - pz
			if dx * dx + dz * dz >= 2.25 then -- >= 1.5 studs ahead
				break
			end
			firstAhead += 1
		end
		headSeg = math.max(headSeg, firstAhead - 1)

		local nextWp = computedWaypoints[firstAhead]
		local toNext = Vector3.new(nextWp.X - px, 0, nextWp.Z - pz)
		local distNext = toNext.Magnitude
		local lead = if distNext > 1.0 then (toNext / distNext) * 0.45 else Vector3.zero
		local startPt = projectFloor(activeInfo, px + lead.X, pz + lead.Z, floorY)

		local renderPts = { startPt }
		for idx = firstAhead, total do
			table.insert(renderPts, computedWaypoints[idx])
			if #renderPts >= MAX_POINTS then
				break
			end
		end

		local count = #renderPts
		if count < 2 or distNext < 0.55 and firstAhead == total then
			for i = 1, SEGMENT_COUNT do
				beams[i].Enabled = false
			end
			return
		end

		for i = 1, count do
			local p = renderPts[i]
			local tPrev = if i > 1 then flatUnit(p - renderPts[i - 1]) else nil
			local tNext = if i < count then flatUnit(renderPts[i + 1] - p) else nil
			local tangent = if tPrev and tNext
				then flatUnit(tPrev + tNext, tNext)
				elseif tNext then tNext
				elseif tPrev then tPrev
				else Vector3.zAxis
			local widthAxis = tangent:Cross(UP)
			widthAxis = if widthAxis.Magnitude > 1e-4 then widthAxis.Unit else Vector3.xAxis
			attachments[i].WorldCFrame = CFrame.fromMatrix(p, tangent, widthAxis)
		end
		for i = 1, SEGMENT_COUNT do
			beams[i].Enabled = i < count
		end
	end

	local function ensureRebirthAnchor(campus, offsetX, baseFloorY)
		local found = campus:FindFirstChild("Rebirth") or campus:FindFirstChild("RebirthStand")
		if found then
			return found
		end
		if not rebirthAnchors[campus] or not rebirthAnchors[campus].Parent then
			local a = Instance.new("Part")
			a.Name = "NavRebirthAnchor"
			a.Anchored = true
			a.CanCollide = false
			a.CanQuery = false
			a.CanTouch = false
			a.Transparency = 1
			a.Size = Vector3.new(1, 1, 1)
			a.CFrame = CFrame.new(offsetX, (baseFloorY or 0) + 2.0, 4)
			a.Parent = navHost
			rebirthAnchors[campus] = a
		end
		return rebirthAnchors[campus]
	end

	local function collectNearbyTopItems(info, cx, cz, radius, extraList)
		local out = {}
		local seen = {}
		if extraList then
			for _, inst in extraList do
				if inst and not seen[inst] then
					seen[inst] = true
					table.insert(out, inst)
				end
			end
		end
		if info then
			local r2 = radius * radius
			for _, entry in info.topItems do
				if not seen[entry.inst] then
					local dx, dz = entry.pos.X - cx, entry.pos.Z - cz
					if dx * dx + dz * dz <= r2 then
						seen[entry.inst] = true
						table.insert(out, entry.inst)
					end
				end
			end
		end
		return out
	end

	local function resolveTargetSpec(d, map, info, rootPos, currentZone)
		local baseY = if info then info.baseFloorY else 0
		local off = C.offset(d)
		local localX = rootPos.X - off
		local localZ = rootPos.Z

		-- 0. Transit Dimension
		if math.abs(rootPos.X - 2000) <= 60 then
			local dim = workspace:FindFirstChild("Dimension")
			local door = (dim and dim:FindFirstChild("Portal", true)) or map:FindFirstChild("Portal", true)
			if not door then
				return nil
			end
			local container = if door.Parent and door.Parent:IsA("Model") and door.Parent ~= dim and door.Parent ~= map
				then door.Parent
				else door
			local cPos, cSize = itemBounds(container)
			if not cPos then
				return nil
			end
			local toRoot = flatUnit(rootPos - cPos, Vector3.zAxis)
			local goal = projectFloor(nil, cPos.X + toRoot.X * 2.8, cPos.Z + toRoot.Z * 2.8, rootPos.Y - 3.0)
			return {
				key = "DimPortal",
				target = door,
				goalFloor = goal,
				arrowPos = Vector3.new(cPos.X, cPos.Y + math.clamp((cSize and cSize.Y or 4) * 0.5 + 1.2, 3.2, 6.2), cPos.Z),
				adornees = { container },
			}
		end

		-- 1. Graduation
		if C.canGraduate(d) then
			local gradTarget = if C.has(d, "VIP")
				then (map:FindFirstChild("VIPCash" .. #C.boards) or map:FindFirstChild("MsGreen"))
				else map:FindFirstChild("MsGreen")
			if not gradTarget then
				return nil
			end
			local cPos, cSize = itemBounds(gradTarget)
			if not cPos then
				return nil
			end
			local halfR = if gradTarget.Name:match("^VIPCash") then 0 else math.max(2.6, math.max(cSize.X, cSize.Z) * 0.5 + 1.8)
			local goal = if halfR == 0
				then projectFloor(info, cPos.X, cPos.Z, baseY)
				else findClearApproach(info, cPos.X, cPos.Z, rootPos, halfR, halfR + 1.5, false)
			return {
				key = "Grad:" .. gradTarget.Name,
				target = gradTarget,
				goalFloor = goal,
				arrowPos = Vector3.new(cPos.X, math.clamp(cPos.Y + cSize.Y * 0.5 + 1.2, baseY + 3.2, baseY + 6.5), cPos.Z),
				adornees = collectNearbyTopItems(info, cPos.X, cPos.Z, 4.5, { gradTarget }),
			}
		end

		-- 2. Pending Wins pad
		if d.pending > 0 then
			local padIdx = math.clamp((d.index or 2) - 1, 1, #C.boards)
			local vip = C.has(d, "VIP")
			local padName = (if vip then "VIPCash" else "Cash") .. padIdx
			local pad = map:FindFirstChild(padName)
			if not pad then
				return nil
			end
			local px, pz = (if vip then C.vipPad else C.pad)(padIdx)
			local wx = off + px
			return {
				key = map.Name .. ":" .. padName,
				target = pad,
				goalFloor = projectFloor(info, wx, pz, baseY),
				arrowPos = Vector3.new(wx, baseY + 3.0, pz),
				adornees = { pad },
			}
		end

		-- 3. Rebirth
		if C.canRebirth(d) then
			local rebObj = ensureRebirthAnchor(map, off, baseY)
			local cPos, cSize = itemBounds(rebObj)
			if not cPos then
				return nil
			end
			if rebObj.Name == "NavRebirthAnchor" then
				local dx, dz = rootPos.X - cPos.X, rootPos.Z - cPos.Z
				if dx * dx + dz * dz <= 25 then
					return nil
				end
				return {
					key = map.Name .. ":RebirthHub",
					target = rebObj,
					goalFloor = findClearApproach(info, cPos.X, cPos.Z, rootPos, 2.0, 3.5, true),
					arrowPos = Vector3.new(cPos.X, baseY + 3.2, cPos.Z),
					adornees = {},
				}
			end
			local halfR = math.clamp(math.max(cSize.X, cSize.Z) * 0.5 + 2.0, 2.6, 4.6)
			return {
				key = map.Name .. ":RebirthStand",
				target = rebObj,
				goalFloor = findClearApproach(info, cPos.X, cPos.Z, rootPos, halfR, halfR + 1.2, false),
				arrowPos = Vector3.new(cPos.X, math.clamp(cPos.Y + cSize.Y * 0.5 + 1.2, baseY + 3.5, baseY + 6.5), cPos.Z),
				adornees = collectNearbyTopItems(info, cPos.X, cPos.Z, 4.5, { rebObj }),
			}
		end

		-- 4. University Portal
		if not d.university and (d.best or 0) >= #C.boards and (not d.otherCampus or (d.otherCampus.best or 0) == 0) then
			local door = map:FindFirstChild("Portal", true)
			if not door then
				return nil
			end
			local container = if door.Parent and door.Parent:IsA("Model") and door.Parent ~= map then door.Parent else door
			local cPos, cSize = itemBounds(container)
			if not cPos then
				return nil
			end
			local halfR = math.clamp(math.min(cSize.X, cSize.Z) * 0.5 + 2.6, 2.8, 5.2)
			return {
				key = map.Name .. ":Portal",
				target = door,
				goalFloor = findClearApproach(info, cPos.X, cPos.Z, rootPos, halfR, halfR + 1.6, false),
				arrowPos = Vector3.new(cPos.X, math.clamp(cPos.Y + cSize.Y * 0.5 + 1.0, baseY + 4.0, baseY + 6.8), cPos.Z),
				adornees = collectNearbyTopItems(info, cPos.X, cPos.Z, 8.5, { container }),
			}
		end

		-- 5. Next Skin Stand
		local nextSk = C.nextSkin(d)
		if nextSk <= #C.skins and d.wins >= C.skins[nextSk][2] and (d.step or 0) >= 6 then
			local stand = map:FindFirstChild("Look" .. nextSk) or map:FindFirstChild("Wardrobe")
			if stand then
				local cPos, cSize = itemBounds(stand)
				if cPos then
					local halfR = math.clamp(math.max(cSize.X, cSize.Z) * 0.5 + 1.8, 2.6, 4.5)
					return {
						key = map.Name .. ":Look" .. nextSk,
						target = stand,
						goalFloor = findClearApproach(info, cPos.X, cPos.Z, rootPos, halfR, 4.8, false),
						arrowPos = Vector3.new(cPos.X, math.clamp(cPos.Y + cSize.Y * 0.5 + 1.2, baseY + 3.6, baseY + 6.4), cPos.Z),
						adornees = { Navigator.standPortrait(map, nextSk) },
					}
				end
			end
		end

		-- 6. Exam Board
		if d.index <= #C.boards and d.iq >= C.recommendedIQ(d) then
			local board = map:FindFirstChild("Board" .. d.index)
			if board then
				local gate = map:FindFirstChild("Gate" .. d.index)
				local bz = C.boardZ(d.index)
				local goalX = off + math.clamp(localX, -6, 6)
				local goalZ = bz + 3.2
				local bPos, bSize = itemBounds(board)
				local topY = if bPos and bSize then bPos.Y + bSize.Y * 0.5 else baseY + 4.5
				local extras = if gate then { board, gate } else { board }
				return {
					key = map.Name .. ":Board" .. d.index,
					target = board,
					goalFloor = projectFloor(info, goalX, goalZ, baseY),
					arrowPos = Vector3.new(off, math.clamp(topY + 1.0, baseY + 4.2, baseY + 6.8), bz),
					adornees = extras,
				}
			end
		end

		-- 7. Best Training Zone (authoritative C.zones[zIdx] coordinates)
		local zIdx = C.bestZone(d, localX, localZ)
		local catalog = C.catalog(d)
		if currentZone and C.canTrain(d, currentZone) and catalog.zones[currentZone][3] >= catalog.zones[zIdx][3] then
			return nil
		end
		local zRow = C.zones[zIdx]
		if not zRow then
			return nil
		end
		local matX = off + zRow[4]
		local matZ = zRow[5]

		local extras = {}
		for _, candidate in { map:FindFirstChild("TrainingMat" .. zIdx), map:FindFirstChild("Zone" .. zIdx) } do
			if candidate then
				local p = itemBounds(candidate)
				if p and (p.X - matX) ^ 2 + (p.Z - matZ) ^ 2 <= 9.5 ^ 2 then
					table.insert(extras, candidate)
				end
			end
		end
		local stationItems = collectNearbyTopItems(info, matX, matZ, 7.5, extras)

		local hasFullMat = false
		for _, inst in stationItems do
			if hasVisibleGeometry(inst) then
				local _, sz = itemBounds(inst)
				if sz and math.min(sz.X, sz.Z) >= 7.5 then
					hasFullMat = true
					break
				end
			end
		end

		local primaryTarget = stationItems[1] or map:FindFirstChild("Zone" .. zIdx) or map:FindFirstChild("TrainingMat" .. zIdx) or map
		return {
			key = map.Name .. ":Zone" .. zIdx,
			target = primaryTarget,
			goalFloor = findClearApproach(info, matX, matZ, rootPos, 3.0, 4.0, true),
			arrowPos = Vector3.new(matX, baseY + 3.0, matZ),
			adornees = stationItems,
			needZonePad = not hasFullMat,
			zoneCenter = Vector3.new(matX, baseY, matZ),
		}
	end

	function self.mountCampus(campus)
		if not campus or campusData[campus] then
			return
		end
		local off = if campus.Name == "University" then C.universityX else 0
		local milestones = campus:FindFirstChild("Milestones")
		local gate1 = campus:FindFirstChild("Gate1")
		local board1 = campus:FindFirstChild("Board1")
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local excl = { navHost }
		if char then table.insert(excl, char) end
		if milestones then table.insert(excl, milestones) end
		if gate1 then table.insert(excl, gate1) end
		if board1 then table.insert(excl, board1) end
		fallbackRayParams.FilterDescendantsInstances = excl

		local baseFloorY = 0
		local probe = workspace:Raycast(Vector3.new(off, 25, -46), Vector3.new(0, -40, 0), fallbackRayParams)
		if probe then
			baseFloorY = probe.Position.Y
		else
			local cash1 = campus:FindFirstChild("Cash1")
			if cash1 and cash1:IsA("BasePart") then
				baseFloorY = cash1.Position.Y - cash1.Size.Y * 0.5
			end
		end

		local info = {
			offsetX = off,
			baseFloorY = baseFloorY,
			walkable = {},
			obstacles = {},
			topItems = {},
		}
		campusData[campus] = info

		for _, desc in campus:GetDescendants() do
			if desc:IsA("BasePart") and not isDynamicTrackBarrier(desc, campus) then
				local name = desc.Name
				local topY = desc.Position.Y + desc.Size.Y * 0.5
				local botY = desc.Position.Y - desc.Size.Y * 0.5
				local isExplicitPad = name:match("^TrainingMat%d+$") ~= nil
					or name:match("^Cash%d+$") ~= nil
					or name:match("^VIPCash%d+$") ~= nil
					or name == "SpawnLocation"
				local isGrass = desc.Material == Enum.Material.Grass or desc.Material == Enum.Material.LeafyGrass
				local isFlatFloor = desc.CanCollide
					and not isGrass
					and math.abs(topY - baseFloorY) <= 0.48
					and math.min(desc.Size.X, desc.Size.Z) >= 2.4

				if isExplicitPad or isFlatFloor then
					table.insert(info.walkable, desc)
				else
					if desc.CanCollide and topY > baseFloorY + 0.28 and botY < baseFloorY + 5.5 then
						table.insert(info.obstacles, desc)
					end
					if desc.Position.Z > -44 then
						local isObstacleCurb = (isGrass and topY >= baseFloorY - 0.1 and botY <= baseFloorY + 3.5)
							or (desc.CanCollide and topY > baseFloorY + 0.28 and botY < baseFloorY + 5.5)
						if isObstacleCurb and not desc:FindFirstChildOfClass("PathfindingModifier") then
							local mod = Instance.new("PathfindingModifier")
							mod.Name = "PlanterCurbMod"
							mod.Label = "PlanterCurb"
							mod.PassThrough = false
							mod.Parent = desc
						end
					end
				end
			end
		end

		for _, child in campus:GetChildren() do
			if child.Name ~= "Milestones" and (child:IsA("Model") or child:IsA("BasePart")) then
				local cPos, cSize = itemBounds(child)
				if cPos and cSize then
					local isGiantFloor = math.max(cSize.X, cSize.Z) > 20 and cSize.Y < 2.2
					if not isGiantFloor then
						table.insert(info.topItems, { inst = child, pos = cPos, size = cSize })
					end
				end
			end
		end
	end

	function self.getNavHost()
		return navHost
	end

	function self.setBillboardScale(scale)
		billboardScale = scale or 1
	end

	function self.step()
		if not activeRoot or not activeRoot.Parent or #computedWaypoints < 2 then
			return
		end
		local rootPos = activeRoot.Position
		renderRibbonFromPlayer(rootPos)
		if activeArrowBase and arrow.Enabled then
			local bob = math.sin(os.clock() * 4.5) * 0.38
			goalAnchor.WorldPosition = Vector3.new(activeArrowBase.X, activeArrowBase.Y + bob, activeArrowBase.Z)
			local dist = (rootPos - activeArrowBase).Magnitude
			local k = billboardScale * math.clamp(28 / math.max(12, dist), 0.6, 1.05)
			arrow.Size = UDim2.fromOffset(math.round(58 * k), math.round(52 * k))
		end
	end

	function self.update(d, map, rootPart, currentZone, suppressed)
		if suppressed or not d or not map or not rootPart then
			lastTargetKey = nil
			hidePath()
			return nil
		end
		if not campusData[map] then
			self.mountCampus(map)
		end
		local info = campusData[map]
		local rootPos = rootPart.Position
		local spec = resolveTargetSpec(d, map, info, rootPos, currentZone)
		if not spec then
			lastTargetKey = nil
			hidePath()
			return nil
		end

		activeRoot = rootPart
		activeInfo = info
		activeArrowBase = spec.arrowPos
		applyHighlights(spec, info)

		arrow.Enabled = true
		local bob = math.sin(os.clock() * 4.5) * 0.38
		goalAnchor.WorldPosition = Vector3.new(spec.arrowPos.X, spec.arrowPos.Y + bob, spec.arrowPos.Z)
		local dist = (rootPos - spec.arrowPos).Magnitude
		local k = billboardScale * math.clamp(28 / math.max(12, dist), 0.6, 1.05)
		arrow.Size = UDim2.fromOffset(math.round(58 * k), math.round(52 * k))

		local startFloor = projectFloor(info, rootPos.X, rootPos.Z, info and info.baseFloorY)
		local finishFloor = spec.goalFloor

		local tNow = os.clock()
		local moved = not lastOrigin or (rootPos - lastOrigin).Magnitude >= MOVE_THRESHOLD
		if spec.key ~= lastTargetKey or (moved and tNow - lastComputeAt >= COMPUTE_INTERVAL) then
			lastTargetKey = spec.key
			lastOrigin = rootPos
			lastComputeAt = tNow
			reqId += 1
			local myReq = reqId

			local sLocX = rootPos.X - C.offset(d)
			local straightRoad = rootPos.Z < -48 and finishFloor.Z < -48 and math.abs(sLocX) <= 21

			if straightRoad then
				local pts = { startFloor }
				local segVec = finishFloor - startFloor
				local steps = math.clamp(math.ceil(segVec.Magnitude / 6), 1, MAX_POINTS - 1)
				for s = 1, steps do
					local p = startFloor:Lerp(finishFloor, s / steps)
					table.insert(pts, projectFloor(info, p.X, p.Z, info and info.baseFloorY))
				end
				computedWaypoints = pts
				headSeg = 1
				renderRibbonFromPlayer(rootPos)
			else
				task.spawn(function()
					local ok = false
					if okPath and path then
						ok = pcall(function()
							path:ComputeAsync(startFloor, finishFloor)
						end)
					end
					if myReq ~= reqId or not rootPart.Parent then
						return
					end
					local pts
					if ok and path.Status == Enum.PathStatus.Success then
						local rawWps = path:GetWaypoints()
						pts = { startFloor }
						for i = 2, #rawWps do
							local wp = rawWps[i].Position
							table.insert(pts, projectFloor(info, wp.X, wp.Z, info and info.baseFloorY))
							if #pts >= MAX_POINTS then
								break
							end
						end
						if #pts < 2 then
							pts = computeFallback(d, info, startFloor, finishFloor)
						else
							pts = bevelCorners(info, pts)
						end
					else
						pts = computeFallback(d, info, startFloor, finishFloor)
					end
					computedWaypoints = pts
					headSeg = 1
					renderRibbonFromPlayer(rootPart.Position)
				end)
			end
		else
			renderRibbonFromPlayer(rootPos)
		end

		return spec.target
	end

	return self
end

return Navigator
