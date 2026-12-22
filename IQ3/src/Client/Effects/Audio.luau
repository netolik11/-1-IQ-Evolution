-- The HUD owns the sound/music settings and clock. Supply its playback hooks here
-- so menus, the classroom, the exam and world events share the same dynamics.
return function(U)
	local ping = "volume_slider.ogg"
	local touch = "action_jump_land.mp3"
	local air = "action_falling.ogg"
	local last = {}
	local function play(parent, sample, rate, gain, length, music)
		local volume = if music then U.settings.Music else U.settings.Sound
		if volume <= 0 or not parent.Parent then return end
		local sound = Instance.new("Sound")
		sound.Name = if music then "Campus Music" else "Campus FX"
		sound.SoundId = "rbxasset://sounds/" .. sample
		sound.PlaybackSpeed = math.clamp(rate, .42, 2.2)
		sound.Volume = 0
		local eq = Instance.new("EqualizerSoundEffect")
		eq.HighGain = if music then -15 elseif sample == ping then -8 else -12
		eq.MidGain = if music then -4 else -1
		eq.LowGain = if sample == air then -9 else 0
		eq.Parent = sound
		sound.Parent = parent
		sound:Play()
		U.tween(sound, if music then .083 else .013, {Volume = gain * volume / 4})
		local release = if music then .46 elseif sample == air then .36 else .13
		task.delay(length, function()
			if sound.Parent then U.tween(sound, release, {Volume = 0}) end
		end)
		game.Debris:AddItem(sound, length + release + .04)
	end

	local phrases = {
		-- Time, semitone, level. Limit the upper register on repeated wins.
		correct = {{0, 2, .157}, {.083, 9, .124}},
		mistake = {{0, -2, .104}, {.126, -5, .078}},
		open = {{0, -5, .16}, {.084, 2, .15}, {.174, 7, .132}, {.29, 11, .086}},
		cash = {{0, 2, .15}, {.082, 6, .112}, {.157, 9, .13}, {.32, 14, .081}},
		graduation = {{0, -5, .14}, {.117, 2, .14}, {.24, 4, .124}, {.39, 7, .15},
			{.68, 2, .108}, {.79, 9, .132}, {1, 7, .118}, {1, 14, .076}},
		fail = {{0, 2, .103}, {.175, -3, .091}, {.374, -5, .078}},
		start = {{0, -3, .11}, {.134, 4, .133}, {.29, 9, .103}},
		stamp = {{.039, -2, .105}, {.23, -7, .093}},
		launch = {{0, -5, .14}, {.086, 2, .121}, {.18, 9, .088}},
	}
	local step = 0
	local scale = {0, 2, 4, 7, 9, 7, 4, 2}
	function U.sound(pitch, music, parent)
		if music and U.inCinema then return end
		local bass = pitch < .9
		play(parent or U.gui, ping, pitch * (if music then .89 else .93),
			if music then (if bass then .05 else .036) else .119, if music then .44 else .124, music)
	end
	function U.cue(name, parent)
		parent = parent or U.gui
		local now = os.clock()
		local gap = if name == "study" then .116 elseif name == "hover" then .14 else .061
		if now - (last[name] or -1) < gap then return end
		last[name] = now
		if name == "study" then
			step = step % #scale + 1
			play(parent, ping, .88 * 2^(scale[step]/12), .084, .071)
		elseif name == "tap" then
			play(parent, touch, 1.69, .088, .046)
			play(parent, ping, 1.14, .064, .041)
		elseif name == "hover" then
			play(parent, ping, 1.32, .033, .031)
		elseif name == "launch" then
			play(parent, "action_jump.mp3", 1.14, .118, .19)
			play(parent, air, 1.07, .081, 2.6)
		elseif name == "stamp" or name == "land" then
			play(parent, touch, if name == "stamp" then 1.29 else .94, .168, .21)
		elseif name == "open" then
			play(parent, air, 1.85, .088, .34)
		end
		for _, note in phrases[name] or {} do
			task.delay(note[1], function()
				play(parent, ping, .87 * 2^(note[2]/12), note[3], .164)
			end)
		end
	end
end
