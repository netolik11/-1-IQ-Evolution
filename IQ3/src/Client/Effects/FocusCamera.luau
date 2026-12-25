local Players = game:GetService("Players")

local FocusCamera = {}

local BASE_FOV = 70
local ASSIST_FOV = 66
local PREPARE_FOV = 64

local function nearestStand(map, rootPos, maxDist, C)
	local bestPart, bestD = nil, maxDist
	local function check(obj)
		if not obj then
			return
		end
		local part = if obj:IsA("BasePart")
			then obj
			elseif obj:IsA("Model") then (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))
			else nil
		if part then
			local d = (part.Position - rootPos).Magnitude
			if d <= bestD then
				bestD = d
				bestPart = part
			end
		end
	end
	for i in C.skins do
		check(map:FindFirstChild("Look" .. i))
	end
	for i in C.eggs do
		check(map:FindFirstChild("Egg" .. i))
	end
	for _, egg in C.passEggs do
		check(map:FindFirstChild(egg.key) or (egg.anchor and map:FindFirstChild(egg.anchor)))
	end
	check(map:FindFirstChild("Portal", true))
	return bestPart
end

function FocusCamera.new(U, C, Bounds, navHost)
	local self = {}
	local ownsScriptable = false
	local touchedOffset = false
	local touchedFov = false
	local hatchTarget = nil
	local currentOffset = Vector3.zero

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true
	rayParams.IgnoreWater = true

	local function resolveSafeCameraCFrame(lookAt, desiredPos, target, char)
		local ignore = {}
		if char then
			table.insert(ignore, char)
		end
		if target then
			table.insert(ignore, target)
		end
		if navHost then
			table.insert(ignore, navHost)
		end
		rayParams.FilterDescendantsInstances = ignore
		local delta = desiredPos - lookAt
		local len = delta.Magnitude
		if len < 0.05 then
			return CFrame.lookAt(desiredPos, lookAt)
		end
		local dir = delta / len
		local hit = workspace:Raycast(lookAt, delta, rayParams)
		if hit and hit.Distance < len then
			local clamped = math.max(2.2, hit.Distance - 0.45)
			local safePos = lookAt + dir * clamped + hit.Normal * 0.2
			return CFrame.lookAt(safePos, lookAt)
		end
		return CFrame.lookAt(desiredPos, lookAt)
	end

	local function restoreCustom(cam, hum)
		if ownsScriptable then
			ownsScriptable = false
			if cam and cam.CameraType == Enum.CameraType.Scriptable then
				cam.CameraType = Enum.CameraType.Custom
			end
		end
		if touchedOffset and hum then
			hum.CameraOffset = Vector3.zero
			currentOffset = Vector3.zero
			touchedOffset = false
		end
		if touchedFov and cam then
			cam.FieldOfView = BASE_FOV
			touchedFov = false
		end
	end

	function self.setHatchTarget(target)
		hatchTarget = target
	end

	function self.release()
		local cam = workspace.CurrentCamera
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		restoreCustom(cam, hum)
	end

	function self.step(dt, ctx)
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")

		local inCutscene = ctx.starting
			or ctx.stop ~= nil
			or U.inCinema
			or (cam.CameraType == Enum.CameraType.Scriptable and not ownsScriptable)
		if inCutscene then
			ownsScriptable = false
			if touchedOffset and hum then
				hum.CameraOffset = Vector3.zero
				currentOffset = Vector3.zero
				touchedOffset = false
			end
			if touchedFov and not U.inCinema and not ctx.starting and ctx.stop == nil then
				touchedFov = false
			end
			return
		end

		local d = ctx.d
		local map = ctx.map
		if not d or not map or not root then
			restoreCustom(cam, hum)
			return
		end

		local reduced = U.isReduced()
		local alpha = if reduced then 1 else 1 - math.exp(-10 * math.min(dt, 0.1))

		-- Framing mode for Prepare (and optional world Reveal when no _HatchStage3D owns camera)
		local focusTarget = nil
		if U.mode == "Prepare" and d.index <= #C.boards then
			focusTarget = map:FindFirstChild("Board" .. d.index)
		elseif U.mode == "Reveal" and hatchTarget and not workspace:FindFirstChild("_HatchStage3D") then
			focusTarget = hatchTarget
		end

		if focusTarget then
			ownsScriptable = true
			if cam.CameraType ~= Enum.CameraType.Scriptable then
				cam.CameraType = Enum.CameraType.Scriptable
			end
			if touchedOffset and hum then
				hum.CameraOffset = Vector3.zero
				currentOffset = Vector3.zero
				touchedOffset = false
			end
			local vp = cam.ViewportSize
			local aspect = vp.X / math.max(1, vp.Y)
			local center, size = Bounds.box(focusTarget)
			local dist = Bounds.frameDistance(size, PREPARE_FOV, aspect, 0.62)
			local lookAt = center + Vector3.new(0, size.Y * 0.05, 0)
			local viewDir = if focusTarget.Name:match("^Board%d+$")
				then Vector3.new(0.22, 0.18, 1).Unit
				else Vector3.new(0, 0.25, -1).Unit
			local safeCF = resolveSafeCameraCFrame(lookAt, lookAt + viewDir * dist, focusTarget, char)
			if alpha >= 1 then
				cam.CFrame = safeCF
			else
				cam.CFrame = cam.CFrame:Lerp(safeCF, alpha)
			end
			if not reduced then
				cam.FieldOfView += (PREPARE_FOV - cam.FieldOfView) * alpha
				touchedFov = true
			end
			return
		end

		if ownsScriptable then
			ownsScriptable = false
			cam.CameraType = Enum.CameraType.Custom
		end

		if U.mode == nil and hum then
			local relPos = root.Position - Vector3.new(C.offset(d), 0, 0)
			local nearBoard = C.near(d.index, relPos.X, relPos.Y, relPos.Z)
			local approachDelta = if nearBoard then relPos.Z - C.boardZ(d.index) else 99
			local desiredOff = Vector3.zero
			local desiredFov = BASE_FOV

			if nearBoard and approachDelta <= 7 and math.abs(relPos.X) <= 12 then
				desiredOff = Vector3.new(0, 1.1, -0.45)
				desiredFov = ASSIST_FOV
			else
				local stand = nearestStand(map, root.Position, C.standRange + 1.5, C)
				if stand then
					local toStand = stand.Position - root.Position
					local flat = Vector3.new(toStand.X, 0, toStand.Z)
					local dir = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zero
					desiredOff = Vector3.new(dir.X * 0.55, 1.1, dir.Z * 0.55)
					desiredFov = ASSIST_FOV
				end
			end

			if desiredOff.Magnitude > 0.01 or currentOffset.Magnitude > 0.01 then
				currentOffset = currentOffset:Lerp(desiredOff, alpha)
				hum.CameraOffset = currentOffset
				touchedOffset = currentOffset.Magnitude > 0.005
				if not touchedOffset then
					hum.CameraOffset = Vector3.zero
				end
			end
			if not reduced and (desiredFov ~= BASE_FOV or touchedFov) then
				cam.FieldOfView += (desiredFov - cam.FieldOfView) * alpha
				touchedFov = math.abs(cam.FieldOfView - BASE_FOV) > 0.05
				if not touchedFov then
					cam.FieldOfView = BASE_FOV
				end
			end
		elseif touchedOffset or touchedFov then
			restoreCustom(cam, hum)
		end
	end

	return self
end

return FocusCamera
