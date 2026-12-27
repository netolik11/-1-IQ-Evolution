local Faces = {}

-- This model lives outside the humanoid assembly. No neck joints or server
-- transparency changes are needed, including for animated mesh heads.
function Faces.controller(A, world)
	local rows = {}
	local function release(char)
		local row = rows[char]
		if not row then return end
		rows[char] = nil
		if row.connection then row.connection:Disconnect() end
		for part, value in row.hidden do
			if part.Parent then part.Transparency = value end
		end
		row.model:Destroy()
	end

	local function draw(char, stage, speech)
		local head = char:FindFirstChild("Head")
		local row = rows[char]
		if not head or not stage then return release(char) end
		if row and (row.head ~= head or row.size ~= head.Size or row.color ~= head.Color
			or row.stage ~= stage or row.model.Parent ~= world or not row.model.PrimaryPart
			or not row.model:FindFirstChild("Skin")) then
			release(char)
			row = nil
		end
		if not row then
			local model = A.makeFace(head, stage)
			if not model then return end
			row = {model=model, head=head, size=head.Size, color=head.Color, stage=stage, hidden={}}
			rows[char] = row
			model:PivotTo(head.CFrame)
			model.Parent = world
			-- Only mask the original after the complete replacement is in the scene.
			local function mask(part)
				if part ~= head and not part:IsA("Decal") and not part:IsA("BasePart") then return end
				if part ~= head and part.Parent ~= head then
					local acc = part:FindFirstAncestorOfClass("Accessory")
					local kind = acc and acc.AccessoryType.Name
					if kind ~= "Face" and kind ~= "Eyebrow" and kind ~= "Eyelash" then return end
				end
				if row.hidden[part] == nil then row.hidden[part] = part.Transparency end
				part.Transparency = 1
			end
			for _, part in char:GetDescendants() do mask(part) end
			row.connection = char.DescendantAdded:Connect(mask)
		else
			row.model:PivotTo(head.CFrame)
		end
		if speech then
			local mouth=row.model:FindFirstChild("Mouth")
			if mouth then
				row.mouthSize=row.mouthSize or mouth.Size
				local size=row.mouthSize
				mouth.Size=Vector3.new(size.X*(1-.065*speech),size.Y*(1+.46*speech),size.Z)
			end
		end
		row.active = true
	end

	local function sweep()
		for char, row in rows do
			if not row.active then release(char) else row.active = false end
		end
	end
	return draw, release, sweep
end

function Faces.bind(players, A, U)
	local draw, release, sweep = Faces.controller(A, workspace)
	U.releaseFace = release
	local function render(char, cinema)
		if not char or not char:IsDescendantOf(workspace) then return end
		local head = char:FindFirstChild("Head")
		local cam = workspace.CurrentCamera
		if not head or not cam then return end
		if not cinema and char == players.LocalPlayer.Character
			and (cam.CFrame.Position-head.Position).Magnitude < 1.34 then return end
		local ok, err = pcall(draw, char, char:GetAttribute("IQStage") or (if cinema then 1 else nil),if cinema then U.cinemaMouth else nil)
		if not ok then
			release(char)
			warn("IQ face restored to avatar", err)
		end
	end
	U.syncCinemaFace = function()
		if U.inCinema and not U.cinemaPOV then render(U.cinemaActor, true) end
	end
	game:GetService("RunService"):BindToRenderStep("IQExpressions", Enum.RenderPriority.Last.Value-1, function()
		for _, player in players:GetPlayers() do
			if player ~= players.LocalPlayer or not U.inCinema then render(player.Character, false) end
		end
		U.syncCinemaFace()
		sweep()
	end)
end

return Faces
