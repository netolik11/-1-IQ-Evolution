-- Creator Store IDs. Local mix follows the player's existing sliders.
local tracks = {9043887091, 9042666728, 9048510043} -- Lo-fi Chill A / Chillin at Home / Neon Sky
local click, glass, page, bell = 113397864512278, 82845990304289, 9117229644, 9119802009
local deny, coins, wind, folder = 122104756433042, 1169806635, 18264807747, 9125557143
-- sample, rate, gain, sustain
local cues = {
	tick = {click,.73,.12,.14},
	evolve={bell,1.12,.19,.43}, electric={glass,.68,.094,.35}, lift={wind,1.21,.09,.94},
	rebirth={coins,.84,.19,.93}, breakBoard={folder,.69,.21,.48}, suit={page,.93,.13,.41},
	border={bell,.86,.12,.77},
	hover = {click,1.14,.046,.11}, tap = {glass,1,.19,.24}, study = {page,1.28,.185,.24},
	correct = {bell,1.36,.21,.41}, mistake = {deny,1,.135,.51}, fail = {deny,.76,.15,.64},
	open = {wind,.84,.19,.76}, cash = {coins,1,.23,.77}, graduation = {1835270782,1,.21,3.8},
	stamp = {folder,1.24,.31,.31}, launch = {wind,.71,.25,1.15}, land = {folder,.79,.22,.45},
	start = {bell,1.05,.19,.7}, flick = {page,.96,.19,.29}, hatch = {coins,1.17,.21,.68},
}
return function(U)
	local service = game:GetService("SoundService")
	local content = game:GetService("ContentProvider")
	local samples, last = {}, {}
	local function sound(id, name)
		local s = Instance.new("Sound")
		s.Name = name
		s.SoundId = "rbxassetid://"..id
		s.Volume = 0
		s.Parent = service
		return s
	end
	local warm = {}
	for name, spec in cues do
		if not samples[spec[1]] then
			local sample = sound(spec[1], "Foley "..name)
			samples[spec[1]] = sample
			table.insert(warm, sample)
		end
	end
	task.spawn(function() pcall(function() content:PreloadAsync(warm) end) end)

	-- Published builds use approved audio IDs set on this module.
	local custom={}
	local studio=game:GetService("RunService")
	for key,ext in {
		four="wav",bonusLine="wav",amazed="wav",admit="wav",theirIQ="wav",quantum="wav",bus="wav",promise="wav",awake="wav",overload="wav",scuff="wav",pulse="wav",honor="wav",sealRush="wav",arrival="wav",
		proof="wav",sum="wav",credit="wav",chargeIQ="wav",auraWave="wav",portalHum="wav",clockApproach="wav",armConsole="wav",roomTone="wav",floorStep="wav",scribble="wav",skyRush="wav",classLaugh="wav",buttonBlast="wav",launchCry="wav",tick="wav",what="mp3",crash="mp3",mock="mp3",eject="mp3",yell="mp3",rush="mp3",hall="mp3",school="wav",study="wav",rift="wav",math="mp3",pencil="mp3",wrong="mp3",gates="mp3"} do
		local id=script and tonumber(script:GetAttribute(key))
		if id or (studio.IsStudio and studio:IsStudio()) then
			local clip=Instance.new("Sound")
			clip.SoundId=if id then "rbxassetid://"..id else "rbxasset://sounds/IQCampus02/"..key.."."..ext
			clip.Name="Campus "..key
			clip.Volume=0
			clip.Parent=service
			custom[key]=clip
		end
	end
	local gains={overload=.43,scuff=.33,pulse=.34,honor=.34,sealRush=.39,arrival=.38,proof=.78,sum=.68,credit=.66,chargeIQ=.35,auraWave=.52,portalHum=.25,clockApproach=.42,armConsole=.47,roomTone=.145,floorStep=.18,scribble=.12,skyRush=.31,classLaugh=.45,buttonBlast=.58,launchCry=.45,tick=.26,study=.18,school=.31,rift=.31,mock=.9,hall=.115,eject=.39,yell=.41,rush=.45}
	-- Grace periods for delayed loading. Shot boundaries always take priority.
	local lifetime={four=5,bonusLine=4,admit=5,promise=6,overload=5,sealRush=4,arrival=5,proof=4.5,portalHum=6,chargeIQ=3.6,clockApproach=3.7,skyRush=7.65,classLaugh=3.6,rush=6.15}
	local function level(key)
		return (gains[key] or .63)*U.settings.Sound/4
	end
	U.cryOffset=.55
	-- Debris is only a safety net. Fade the actual sounds attached to this
	-- shot, including fallbacks and pending downloads, on the visual clock.
	function U.mixShot(screen,remaining,carry)
		if remaining>.12 then return end
		for _,voice in screen:GetChildren() do
			if not voice:IsA("Sound") or carry[voice] then continue end
			if remaining<=0 then
				voice:Stop()
				voice:Destroy()
			else
				local gain=voice:GetAttribute("ShotVolume")
				if gain==nil then
					gain=voice.Volume
					voice:SetAttribute("ShotVolume",gain)
				end
				voice.Volume=math.min(voice.Volume,gain*remaining/.12)
			end
		end
	end
	function U.schoolAudio(key,parent)
		local clip=custom[key]
		if not clip or (key=="tick" and not clip.IsLoaded) then return false end
		if U.settings.Sound<=0 then return true end
		local voice=clip:Clone()
		voice.Volume=level(key)
		voice.Looped=key=="hall" or key=="roomTone"
		voice.Parent=parent or U.gui
		-- Play queues pending content. Discard late lines before the next speaker.
		if key=="launchCry" then
			-- Start on the shout after the intake of breath.
			voice.TimePosition=U.cryOffset
		end
		voice:Play()
		if not voice.Looped then
			game.Debris:AddItem(voice,lifetime[key] or 3.2)
		end
		return voice
	end
	local preload={}
	for _,s in custom do table.insert(preload,s) end
	if #preload>0 then task.spawn(function() pcall(function() content:PreloadAsync(preload) end) end) end
	local voices=0
	local function play(id, pitch, gain, length, parent)
		local volume = U.settings.Sound / 4
		if voices>=8 or volume <= 0 or (parent and not parent.Parent) then return end
		local sample = samples[id]
		if not sample.IsLoaded and samples[click].IsLoaded then sample = samples[click] end
		local voice = sample:Clone()
		voice.PlaybackSpeed = math.clamp(pitch,.58,1.8)
		voice.Volume = volume * gain
		voice.Parent = parent or U.gui
		voices+=1
		voice:Play()
		task.delay(length,function()
			voices-=1
			if voice.Parent then U.tween(voice,.13,{Volume=0}) end
		end)
		game.Debris:AddItem(voice,length+.18)
	end
	local step = 0
	function U.cue(name,parent)
		if U.inCinema and (not parent or parent.Name~="SkyAcademyCinema") then return end
		local spec = cues[name]
		if not spec then return end
		local t = os.clock()
		local gap = if name=="study" then .145 elseif name=="hover" then .18 else .055
		if t-(last[name] or -1)<gap then return end
		last[name] = t
		if name=="study" and U.schoolAudio("study",parent) then return end
		local rate = spec[2]
		if name=="study" then
			step = step%4+1
			rate *= ({.93,1.05,.99,1.11})[step]
		end
		play(spec[1],rate,spec[3],spec[4],parent)
		if name=="evolve" or name=="rebirth" then
			task.delay(.13,function() play(bell,1.32,.13,.43,parent) end)
			task.delay(.28,function() play(bell,1.64,.13,.51,parent) end)
		elseif name=="open" or name=="start" then
			task.delay(.17,function() play(bell,1.46,.12,.48,parent) end)
		end
	end
	function U.sound(pitch, _, parent)
		play(if pitch>1.7 then coins else glass,pitch,.14,.26,parent)
	end

	-- Separate decks allow a continuous transition. Keep the current track if another is unavailable.
	local decks = {}
	for i,id in tracks do
		local s = sound(id,"Institute score "..i)
		s.Looped = true
		decks[i] = s
		task.spawn(function() pcall(function() content:PreloadAsync({s}) end) end)
	end
	function U.silenceScore()
		for _,s in decks do
			s.Volume=0
			if s.IsPlaying then s:Pause() end
		end
	end
	local player = game.Players.LocalPlayer
	task.spawn(function()
		local current,lastZone
		while U.gui.Parent do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local distance = if root then -root.Position.Z else 0
			local area=math.clamp(1+math.floor((distance-40)/96),1,5)
			if lastZone and area~=lastZone and not U.inCinema then U.cue("border") end
			lastZone=area
			local zone=({1,2,1,3,2})[area]
			decks[zone].PlaybackSpeed=({1,.965,1.085,1.035,.91})[area]
			if decks[zone].IsLoaded then current = decks[zone] end
			if not current then
				for _,s in decks do if s.IsLoaded then current=s break end end
			end
			local gain = U.settings.Music/4 * (if U.inCinema then 0 else .37)
			for _,s in decks do
				local target = if current==s then gain else 0
				if target>0 and not s.IsPlaying then
					if s.TimePosition>0 then s:Resume() else s:Play() end
				end
				s.Volume = if gain==0 then 0 else s.Volume + (target-s.Volume)*.16
				if target==0 and s.Volume<.002 and s.IsPlaying then s:Pause() end
			end
			task.wait(.09)
		end
		for _,s in decks do s:Destroy() end
		for _,s in samples do s:Destroy() end
	end)
end
