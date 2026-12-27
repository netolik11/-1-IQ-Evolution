local WorldLOD = {}

local UPDATE_INTERVAL = 0.25
local NEAR_DIST = 48
local MID_DIST = 110

function WorldLOD.new()
	local self = {}
	local campuses = {}
	local lastRunAt = 0
	local lastActive = nil
	local lastReduced = nil

	local function anchorPos(inst)
		local cur = inst.Parent
		while cur do
			if cur:IsA("BasePart") then
				return cur.Position
			elseif cur:IsA("Attachment") then
				return cur.WorldPosition
			end
			cur = cur.Parent
		end
		return nil
	end

	function self.mountCampus(campus)
		if not campus or campuses[campus] then
			return
		end
		local entries = {}
		for _, desc in campus:GetDescendants() do
			local pName = if desc.Parent then desc.Parent.Name else ""
			-- Portal and VIPCash* emitters are driven dynamically by Campus.luau
			local dynamicManaged = pName == "Portal" or pName:match("^VIPCash%d+$") ~= nil
			if not dynamicManaged then
				if desc:IsA("ParticleEmitter") then
					local pos = anchorPos(desc)
					if pos then
						local origRate = desc:GetAttribute("OrigRate") or desc.Rate
						desc:SetAttribute("OrigRate", origRate)
						table.insert(entries, {
							kind = "emitter",
							inst = desc,
							pos = pos,
							origRate = origRate,
							origEnabled = desc.Enabled,
						})
					end
				elseif desc:IsA("PointLight") or desc:IsA("SpotLight") or desc:IsA("SurfaceLight") then
					local pos = anchorPos(desc)
					if pos then
						local origRange = desc:GetAttribute("OrigRange") or desc.Range
						desc:SetAttribute("OrigRange", origRange)
						table.insert(entries, {
							kind = "light",
							inst = desc,
							pos = pos,
							origRange = origRange,
							origEnabled = desc.Enabled,
						})
					end
				elseif desc:IsA("Beam") and desc.Name ~= "Wake" then
					local pos = anchorPos(desc)
					if pos then
						table.insert(entries, {
							kind = "beam",
							inst = desc,
							pos = pos,
							origEnabled = desc.Enabled,
						})
					end
				end
			end
		end
		campuses[campus] = entries
	end

	function self.update(activeCampus, playerPos, reduced, force)
		local tNow = os.clock()
		if not force and activeCampus == lastActive and reduced == lastReduced and tNow - lastRunAt < UPDATE_INTERVAL then
			return
		end
		lastRunAt = tNow
		lastActive = activeCampus
		lastReduced = reduced

		for campus, entries in campuses do
			local isActive = campus == activeCampus
			for _, item in entries do
				local inst = item.inst
				if inst.Parent then
					if not isActive or not playerPos then
						inst.Enabled = false
					else
						local dist = (playerPos - item.pos).Magnitude
						if dist <= NEAR_DIST then
							inst.Enabled = item.origEnabled
							if item.kind == "emitter" then
								inst.Rate = if reduced then math.max(1, math.ceil(item.origRate * 0.35)) else item.origRate
							elseif item.kind == "light" then
								inst.Range = item.origRange
							end
						elseif dist <= MID_DIST then
							if item.kind == "light" then
								inst.Enabled = false
							elseif item.kind == "beam" then
								inst.Enabled = (not reduced) and item.origEnabled
							else
								inst.Enabled = (not reduced) and item.origEnabled
								inst.Rate = math.max(1, math.floor(item.origRate * 0.35))
							end
						else
							inst.Enabled = false
						end
					end
				end
			end
		end
	end

	return self
end

return WorldLOD
