-- Only the server's existing Grade collision group can activate a runway.
-- Leaving the light strip, turning back or changing stage releases the boost.
local Runway = {}
function Runway.active(C, group, position, velocity)
	local grade = tonumber(group:match("^Grade(%d+)$"))
	if not grade or grade < 2 or grade > #C.boards + 1 then return false end
	local distance = C.boardZ(grade - 1) - position.Z
	return distance > 0 and distance < 23 and math.abs(position.X) <= 5.5
		and position.Y > 0 and position.Y < 9 and velocity.Z < -2
end

function Runway.start(C)
	local boosted = {}
	local function release(player)
		local row = boosted[player]
		if row and row.body.Parent and row.body.WalkSpeed == row.speed then
			row.body.WalkSpeed = row.base
		end
		boosted[player] = nil
	end
	game.Players.PlayerRemoving:Connect(release)
	task.spawn(function()
		while task.wait(.085) do
			for _, player in game.Players:GetPlayers() do
				local char = player.Character
				local body = char and char:FindFirstChildOfClass("Humanoid")
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local row = boosted[player]
				if not root or not body or body.Health <= 0 or (row and row.body ~= body)
					or not Runway.active(C, root.CollisionGroup, root.Position - Vector3.new(if player:GetAttribute("University") then C.universityX else 0,0,0), root.AssemblyLinearVelocity) then
					release(player)
				elseif not row and body.WalkSpeed == 22 then
					boosted[player] = {body = body, base = body.WalkSpeed, speed = 30}
					body.WalkSpeed = 30
				end
			end
		end
	end)
end
return Runway
