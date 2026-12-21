local U = require(script.Parent.UI)
local A = require(game.ReplicatedStorage.Shared.Assets.Art)
local C = require(game.ReplicatedStorage.Shared.Config)
local L, B = U.label, U.button
local colors = { "7183A8", "28C988", "47CFFF", "CA89FF", "FFD65A" }
local function preview(parent, id)
	local m = A.copy("Look" .. id)
	U.viewport(parent, m, 24, 68, 235, 224)
end
local M = {}
local page = 1
function M.show(name, d, send, replay, keep, selection)
	if not keep then
		page = selection or 1
	end
	local p = U.open(name, name .. "    /    " .. C.f(d.wins) .. " Wins")
	local function redraw()
		M.show(name, d, send, replay, true)
	end
	local function pager(n)
		page = math.clamp(page, 1, n)
		B(p, "‹", 24, 308, 64, 54, U.blue, function()
			page = (page - 2) % n + 1
			redraw()
		end)
		L(p, page .. " / " .. n, 90, 310, 95, 48)
		B(p, "›", 190, 308, 64, 54, U.blue, function()
			page = page % n + 1
			redraw()
		end)
	end
	if name == "Skins" then
		pager(#C.skins)
		local v = C.skins[page]
		preview(p, page)
		L(p, v[1], 275, 80, 300, 54, 32)
		L(
			p,
			C.rarity[math.ceil(page / 2)] .. "   •   ×" .. v[3] .. " IQ",
			270,
			150,
			310,
			55,
			25,
			colors[math.ceil(page / 2)]
		)
		L(p, "Permanent uniform", 280, 213, 290, 39, 18)
		U.focus(
			B(
				p,
				if d.skin == page
					then "Equipped"
					elseif d.owned[page] then "Equip"
					else "Buy + equip   •   " .. C.f(v[2]) .. " Wins",
				272,
				296,
				305,
				66,
				U.pink,
				function()
					send("Skin", page)
				end
			)
		)
	elseif name == "Eggs" then
		pager(3)
		local v = C.eggs[page]
		L(p, v[1] .. " Egg", 24, 68, 230, 46, 30)
		local m = A.copy("Egg" .. page)
		U.viewport(p, m, 24, 126, 230, 155)
		for i, w in C.odds do
			local id = (page - 1) * 5 + i
			L(
				p,
				C.pets[id] .. "  +" .. C.bonus[id] .. "%   •   " .. w .. "%",
				262,
				35 + i * 42,
				328,
				36,
				19,
				colors[i]
			)
		end
		U.focus(B(p, "Hatch   •   " .. C.f(v[2]) .. " Wins", 273, 300, 302, 62, U.gold, function()
			send("Hatch", page)
		end))
	elseif name == "Pets" then
		pager(math.max(1, #d.pets))
		local v = d.pets[page]
		if not v then
			L(p, "Hatch your first friend at Eggs!", 40, 120, 520, 90)
			return
		end
		U.viewport(p, A.pet(nil, v.kind), 24, 69, 232, 224)
		local tier = (v.kind - 1) % 5 + 1
		L(p, C.pets[v.kind] .. "   #" .. v.id, 263, 61, 325, 42, 26)
		L(p, C.rarity[tier] .. "  +" .. C.bonus[v.kind] .. "% IQ", 270, 106, 310, 33, 21, colors[tier])
		U.focus(B(p, if v.on then "Unequip" else "Equip", 274, 149, 146, 58, U.green, function()
			send("Toggle", v.id)
		end))
		B(p, if v.lock then "Unlock" else "Lock", 430, 149, 143, 58, U.blue, function()
			send("Lock", v.id)
		end)
		B(p, "Equip best 3", 274, 219, 299, 57, U.purple, function()
			send("Best")
		end)
		B(p, "Delete", 274, 304, 299, 54, U.red, function()
			if v.lock then
				U.toast("Unlock this pet first")
				return
			end
			local f = U.open("Delete", "Delete permanently?")
			L(f, C.pets[v.kind] .. "  #" .. v.id, 20, 120, 560, 50)
			B(f, "Keep", 30, 250, 250, 72, U.green, redraw)
			B(f, "Delete", 320, 250, 250, 72, U.red, function()
				send("Delete", v.id)
			end)
		end)
	elseif name == "Rebirth" then
		local n = C.needs[d.r + 1]
		if not n then
			L(p, "All training targets unlocked!", 40, 150, 520, 55)
			return
		end
		local unlock = "No new zone this time"
		for _, v in C.zones do
			if v[2] == d.r + 1 then
				unlock = "Unlock " .. v[1] .. " ×" .. v[3]
			end
		end
		L(
			p,
			C.f(d.iq) .. " / " .. C.f(n) .. " IQ    •    ×" .. d.r + 1 .. " → ×" .. d.r + 2,
			20,
			65,
			560,
			58,
			30,
			"7AE9FF"
		)
		L(p, unlock, 25, 125, 550, 40, 22, "FFDA69")
		L(
			p,
			"Reset IQ and road. Collect on the gold pad first.\nKeep Wins, skins, pets, equipment, badges,\nzones and permanent progress.",
			20,
			173,
			560,
			94,
			21
		)
		U.focus(
			B(
				p,
				if d.iq >= n then "Confirm Rebirth" else "Study " .. C.f(n - d.iq) .. " more IQ",
				76,
				289,
				448,
				67,
				U.purple,
				function()
					if d.iq >= n then
						send("Rebirth")
					end
				end
			)
		)
	elseif name == "Settings" then
		for i, k in { "Music", "Sound", "Reduced", "Shake", "Hide" } do
			local v = d.settings[k]
			B(
				p,
				({ "Music", "Sound FX", "Reduced FX", "Screen shake", "Hide others' pets" })[i]
					.. "   "
					.. (if type(v) == "number" then v * 25 .. "%" elseif v then "ON" else "OFF"),
				25 + (i - 1) % 2 * 280,
				70 + math.floor((i - 1) / 2) * 80,
				267,
				65,
				U.blue,
				function()
					send("Setting", i)
				end
			)
		end
		B(p, "Replay intro", 305, 230, 267, 65, U.purple, replay)
		L(p, "IQ is a game currency. It doesn't measure intelligence.", 18, 308, 564, 49, 17, "87ECFF")
	elseif name == "Rewards" then
		for i, n in C.days do
			L(
				p,
				"Day " .. i .. "\n+" .. n,
				12 + (i - 1) * 61,
				58,
				59,
				55,
				17,
				if i == d.streak % 7 + 1 then "FFD169" else "FFFFFF"
			)
		end
		B(p, if d.day == d.date then "Claimed" else "Claim", 449, 63, 130, 47, U.gold, function()
			send("Daily")
		end)
		for i, v in C.quests do
			local y = 118 + (i - 1) * 42
			L(p, v[1] .. "    " .. C.f(math.min(d.progress[i], v[2])) .. " / " .. v[2], 18, y, 388, 38, 19)
			B(
				p,
				if d.claimed[tostring(i)] then "Done" else "+" .. v[3] .. " Wins",
				414,
				y,
				160,
				37,
				if d.progress[i] >= v[2] then U.green else U.blue,
				function()
					send("Quest", i)
				end
			)
		end
		B(p, "Achievements & title", 90, 332, 420, 40, U.purple, function()
			M.show("Honors", d, send, replay)
		end)
	elseif name == "Honors" then
		for i, v in C.badges do
			L(
				p,
				(if d.badges[tostring(i)] then "★   " else "○   ") .. v,
				20,
				19 + i * 39,
				560,
				38,
				22,
				if d.badges[tostring(i)] then "FFCC56" else "BCCCE8"
			)
		end
		L(p, game.Players.LocalPlayer:GetAttribute("Rank") or "", 20, 334, 560, 40, 23, "78F5DC")
	end
end
function M.hatch(id)
	local p = U.open("Reveal", "Pop quiz…")
	local m = A.copy("Egg" .. math.ceil(id / 5))
	local v = U.viewport(p, m, 176, 69, 248, 215)
	task.spawn(function()
		for i = 1, 8 do
			if not v.Parent then
				return
			end
			if not U.settings.Reduced then
				v.Rotation = if i % 2 == 0 then 9 else -9
			end
			if i == 5 then
				U.label(v, "ϟ", 65, 20, 110, 150, 92, U.navy)
			end
			U.sound(0.65 + i * 0.06)
			task.wait(0.115)
		end
		if not v.Parent then
			return
		end
		v:Destroy()
		local tier = (id - 1) % 5 + 1
		p = U.open("Reveal", C.rarity[tier] .. "   •   " .. C.pets[id])
		U.viewport(p, A.pet(nil, id), 176, 65, 248, 210)
		L(p, "+" .. C.bonus[id] .. "% IQ   •   Equip in Pets", 20, 290, 560, 58, 26, colors[tier])
		U.burst(10 + tier * 6)
		U.sound(1.9)
	end)
end
return M
