local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local U = require(script.Parent.UI)
local A = require(ReplicatedStorage.Shared.Assets.Art)
local C = require(ReplicatedStorage.Shared.Config)

local L, B = U.label, U.button
local D = UDim2.fromOffset
local colors = U.rarity

local M = {}
local page = 1

local HUB_TABS = { "Skins", "Pets", "Eggs", "Rebirth", "Rewards", "Settings" }

local market = game:GetService("MarketplaceService")
local function passButton(card, d, key, previewId, send)
	local id = C.passes[key]
	local test = id == 0 and game:GetService("RunService"):IsStudio() and C.studioMemory
	local owned = C.has(d, key)
	local ready = false
	local caption = if test then (if owned then "Studio: turn off" else "Studio: test free")
		elseif owned then "Active" elseif id == 0 then "Coming soon" else "Checking price..."
	local button = B(card, caption, 16, 228, 306, 56, U.gold, function()
		if test then
			send("Preview", previewId)
		elseif ready and not C.has(d, key) then
			local ok = pcall(function() market:PromptGamePassPurchase(Players.LocalPlayer, id) end)
			if not ok then U.toast("Store unavailable", U.red) end
		end
	end)
	U.focus(button)
	if id <= 0 or owned then return end
	task.spawn(function()
		local ok, info = pcall(function() return market:GetProductInfoAsync(id, Enum.InfoType.GamePass) end)
		if not button.Parent then return end
		ready = ok and info and info.IsForSale and type(info.PriceInRobux) == "number"
		button.Caption.Text = if ready then "Buy • " .. info.PriceInRobux .. " Robux" else "Unavailable"
	end)
end

local function getAlerts(d)
	local a = {}
	for i, sk in C.skins do
		if i == C.nextSkin(d) and d.wins >= sk[2] then
			a.Skins = true
			break
		end
	end
	a.Eggs = C.eggs[1] ~= nil and d.wins >= C.eggs[1][2]
	a.Rebirth = C.needs[d.r + 1] ~= nil and d.iq >= C.needs[d.r + 1]
	a.Rewards = d.day ~= d.date
	if not a.Rewards then
		for qi, q in C.quests do
			if (d.progress[qi] or 0) >= q[2] and not d.claimed[tostring(qi)] then
				a.Rewards = true
				break
			end
		end
	end
	return a
end

local function rarityPill(parent, x, y, text, hex)
	local p = U.pill(parent, x, y, 224, 28, hex, U.borderDark)
	U.depth(p, 28)
	local lbl = L(p, text, 10, 2, 204, 24, 14, U.textPrimary)
	lbl.Font = Enum.Font.FredokaOne
	lbl.ZIndex = 3
	U.outline(lbl, 1.4)
	return p
end

function M.show(name, d, send, replay, keep, selection)
	if not keep then
		page = selection or 1
	end

	local isHub = table.find(HUB_TABS, name) ~= nil or name == "Honors"
	local activeTab = if name == "Honors" then "Rewards" else name
	local showWins = name == "Skins" or name == "Eggs" or name == "Pets" or name == "Rewards"

	local p = U.open(name, name, nil, {
		badge = if showWins then C.f(d.wins) .. " Wins" else nil,
		tabs = if isHub then HUB_TABS else nil,
		activeTab = activeTab,
		alerts = if isHub then getAlerts(d) else nil,
		onTab = function(nextTab)
			M.show(nextTab, d, send, replay, false)
		end,
	})

	local yTop = if isHub then 100 else 66

	local function redraw()
		M.show(name, d, send, replay, true)
	end

	local function pager(n)
		page = math.clamp(page, 1, n)
		B(p, "‹", 16, 354, 58, 46, U.blue, function()
			page = (page - 2) % n + 1
			redraw()
		end, { textSize = 24, font = Enum.Font.FredokaOne })
		local countCard = U.card(p, 82, 356, 104, 42, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2 })
		L(countCard, page .. " / " .. n, 4, 4, 96, 34, 17, U.textPrimary).Font = Enum.Font.FredokaOne
		B(p, "›", 194, 354, 58, 46, U.blue, function()
			page = page % n + 1
			redraw()
		end, { textSize = 24, font = Enum.Font.FredokaOne })
	end

	if name == "VIP" or name == "Training" then
		local v = C.courts[page]
		local vip = name == "VIP"
		local key = if vip then "VIP" else "Zone" .. page
		local card = U.card(p, 266, yTop, 338, 300, { bg = U.cardBg, radius = 14 })
		local headline = if vip then "VIP  ×3 Wins" else v[1] .. "  ×" .. v[3] .. " IQ"
		L(p, if vip then "×3" else "×" .. v[3], 16, yTop + 42, 230, 116, 64, U.gold).Font = Enum.Font.FredokaOne
		L(p, if vip then "WINS" else "STUDY IQ", 16, yTop + 160, 230, 40, 23, U.textPrimary)
		L(card, headline, 12, 20, 314, 42, 24, U.gold).Font = Enum.Font.FredokaOne
		local details = if vip then "Collect triple pending Wins on the purple LEFT pad after each board. Gold pads still pay normal Wins."
			elseif v[2] == 0 then "Exclusive training court. Study here for the highest IQ multiplier."
			else "Free with skin #" .. v[2] .. " (" .. C.skins[v[2]][1] .. "). This pass opens only this court early."
		L(card, details, 16, 72, 306, 122, 17, U.textPrimary)
		if not vip and v[2] > 0 and C.nextSkin(d) > v[2] then
			L(card, "Unlocked by skins", 16, 228, 306, 56, 18, U.green)
		else
			passButton(card, d, key, if vip then 1 else page, send)
		end
	elseif name == "Skins" then
		pager(#C.skins)
		local v = C.skins[page]
		local tier = math.min(#C.rarity, math.ceil(page / 2))
		local tierHex = colors[tier]
		U.viewport(p, A.copy("Look" .. page), 16, yTop, 236, 244, tierHex)

		local card = U.card(p, 266, yTop, 338, 300, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
		rarityPill(card, 16, 16, string.upper(C.rarity[tier]) .. "  ·  ×" .. v[3] .. " IQ", tierHex)
		local title = L(card, v[1], 16, 54, 306, 38, 25, U.textPrimary, Enum.TextXAlignment.Left)
		title.Font = Enum.Font.FredokaOne
		L(
			card,
			"Permanent uniform. Multiplies base study IQ across all campus zones and rebirths.",
			16,
			100,
			306,
			70,
			15,
			U.textSecondary,
			Enum.TextXAlignment.Left
		)

		local nextSkin = C.nextSkin(d)
		local locked = not d.owned[page] and page ~= nextSkin
		local ctaText = if locked then "First: " .. C.skins[nextSkin][1]
			elseif d.skin == page
			then "Equipped"
			elseif d.owned[page] then "Equip"
			else "Buy + Equip  ·  " .. C.f(v[2]) .. " Wins"
		local ctaColor = if locked or d.skin == page then U.slate elseif d.owned[page] then U.blue else U.pink
		U.focus(B(card, ctaText, 16, 228, 306, 56, ctaColor, function()
			if locked then page = nextSkin; redraw() else send("Skin", page) end
		end, { font = Enum.Font.FredokaOne, textSize = 20 }))
	elseif name == "Eggs" then
		pager(#C.eggs + #C.passEggs)
		local egg = C.passEggs[page - #C.eggs]
		if egg then
			local card = U.card(p, 266, yTop, 338, 300, { bg = U.cardBg, radius = 14 })
			U.viewport(p, A.pet(nil, egg.kind), 16, yTop, 236, 244, egg.color)
			L(card, egg.name .. " Egg", 16, 16, 306, 40, 26, egg.color).Font = Enum.Font.FredokaOne
			L(card, C.pets[egg.kind] .. "  •  +" .. C.bonus[egg.kind] .. "% IQ", 16, 64, 306, 42, 19, U.gold)
			L(card, "Guaranteed companion. Always equipped in its own slot while you own the pass. One per player.", 16, 112, 306, 100, 16, U.textPrimary)
			passButton(card, d, egg.key, page - #C.eggs + 1, send)
			return
		end
		local v = C.eggs[page]
		local eggHead = U.card(p, 16, yTop, 236, 36, { bg = U.gold, stroke = U.borderDark, strokeWidth = 2, radius = 11 })
		U.depth(eggHead, 36)
		L(eggHead, v[1] .. " Egg", 8, 4, 220, 26, 20, U.track).Font = Enum.Font.FredokaOne
		U.viewport(p, A.copy("Egg" .. page), 16, yTop + 44, 236, 200, U.blue)

		local card = U.card(p, 266, yTop, 338, 300, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
		L(card, "DROP RATES", 16, 10, 306, 18, 12, U.textMuted, Enum.TextXAlignment.Left).Font = Enum.Font.BuilderSansBold
		for i, w in C.odds do
			local id = (page - 1) * 5 + i
			local ry = 32 + (i - 1) * 36
			local row = U.card(card, 14, ry, 310, 32, { bg = U.cardAlt, radius = 9 })
			U.frame(row, 10, 10, 12, 12, colors[i], 999)
			L(row, C.pets[id], 28, 3, 148, 26, 14, U.textPrimary, Enum.TextXAlignment.Left).Font = Enum.Font.BuilderSansBold
			L(row, "+" .. C.bonus[id] .. "%", 180, 3, 62, 26, 14, colors[i], Enum.TextXAlignment.Right).Font = Enum.Font.FredokaOne
			L(row, w .. "%", 246, 3, 52, 26, 14, U.textSecondary, Enum.TextXAlignment.Right).Font = Enum.Font.FredokaOne
		end

		U.focus(B(card, "Hatch  ·  " .. C.f(v[2]) .. " Wins", 16, 230, 306, 54, U.gold, function()
			send("Hatch", page)
		end, { font = Enum.Font.FredokaOne, textSize = 21 }))
	elseif name == "Pets" then
		local companions = {}
		for _, egg in C.passEggs do
			if C.has(d, egg.key) then table.insert(companions, egg) end
		end
		if #d.pets + #companions == 0 then
			local empty = U.card(p, 16, yTop + 12, 588, 252, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 16 })
			U.iconChip(empty, "egg", U.blue, 52).Position = D(268, 28)
			L(empty, "No pets hatched yet", 30, 96, 528, 36, 24, U.textPrimary).Font = Enum.Font.FredokaOne
			L(empty, "Open the Eggs tab or walk to an Egg display to hatch your first companion.", 40, 138, 508, 44, 15, U.textSecondary)
			B(empty, "Browse Eggs", 204, 194, 180, 42, U.blue, function()
				M.show("Eggs", d, send, replay, false)
			end, { font = Enum.Font.FredokaOne, textSize = 18 })
			return
		end
		pager(#d.pets + #companions)
		local companion = companions[page - #d.pets]
		if companion then
			U.viewport(p, A.pet(nil, companion.kind), 16, yTop, 236, 244, companion.color)
			L(p, C.pets[companion.kind], 266, yTop + 36, 330, 52, 25, companion.color)
			L(p, "Pass companion • +" .. C.bonus[companion.kind] .. "% IQ", 266, yTop + 100, 330, 48, 18, U.gold)
			L(p, "Equipped • bonus slot", 266, yTop + 164, 330, 44, 16, U.green)
			return
		end
		local v = d.pets[page]
		local tier = (v.kind - 1) % 5 + 1
		local tierHex = colors[tier]
		U.viewport(p, A.pet(nil, v.kind), 16, yTop, 236, 244, tierHex)

		local card = U.card(p, 266, yTop, 338, 300, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
		rarityPill(card, 16, 14, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[v.kind] .. "% IQ", tierHex)
		L(card, C.pets[v.kind] .. "  #" .. v.id, 16, 50, 306, 34, 21, U.textPrimary, Enum.TextXAlignment.Left).Font = Enum.Font.FredokaOne

		U.focus(B(card, if v.on then "Unequip" else "Equip", 16, 98, 148, 48, if v.on then U.slate else U.green, function()
			send("Toggle", v.id)
		end))
		B(card, if v.lock then "Unlock" else "Lock", 174, 98, 148, 48, if v.lock then U.gold else U.blue, function()
			send("Lock", v.id)
		end)
		B(card, "Equip Best 3", 16, 160, 306, 50, U.purple, function()
			send("Best")
		end, { font = Enum.Font.FredokaOne, textSize = 18 })
		B(card, "Delete Pet", 16, 224, 306, 48, U.red, function()
			if v.lock then
				U.toast("Unlock this pet first", U.red)
				return
			end
			local f = U.open("Delete", "Delete permanently?")
			local warnCard = U.card(f, 36, 86, 548, 120, { bg = U.cardBg, stroke = U.red, strokeWidth = 2.5, radius = 14 })
			L(warnCard, C.pets[v.kind] .. "  #" .. v.id, 20, 18, 508, 42, 26, tierHex).Font = Enum.Font.FredokaOne
			L(warnCard, "This companion will be removed forever.", 20, 68, 508, 30, 16, U.textSecondary)
			B(f, "Keep", 36, 240, 264, 62, U.green, redraw, { font = Enum.Font.FredokaOne, textSize = 20 })
			B(f, "Delete", 320, 240, 264, 62, U.red, function()
				send("Delete", v.id)
			end, { font = Enum.Font.FredokaOne, textSize = 20 })
		end)
	elseif name == "Rebirth" then
		local n = C.needs[d.r + 1]
		if not n then
			local doneCard = U.card(p, 16, yTop + 12, 588, 220, { bg = U.cardBg, stroke = U.gold, strokeWidth = 2.5, radius = 16 })
			U.iconChip(doneCard, "trophy", U.gold, 52).Position = D(268, 34)
			L(doneCard, "All training targets unlocked!", 30, 108, 528, 48, 26, U.gold).Font = Enum.Font.FredokaOne
			return
		end

		local unlock = "No new zone on this tier"
		for _, v in C.zones do
			if v[2] == d.r + 1 then
				unlock = "Next unlock: " .. v[1] .. " (×" .. v[3] .. ")"
			end
		end

		local hero = U.card(p, 16, yTop, 588, 114, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 14 })
		L(hero, "PROGRESS TO REBIRTH " .. (d.r + 1), 16, 10, 320, 20, 12, U.textMuted, Enum.TextXAlignment.Left).Font = Enum.Font.BuilderSansBold
		local multPill = U.pill(hero, 434, 8, 138, 26, U.purple, U.borderDark)
		L(multPill, "×" .. (d.r + 1) .. " → ×" .. (d.r + 2) .. " IQ", 6, 2, 126, 22, 13, U.textPrimary).Font = Enum.Font.FredokaOne
		L(hero, C.f(d.iq) .. " / " .. C.f(n) .. " IQ", 16, 36, 556, 38, 28, U.cyan, Enum.TextXAlignment.Left).Font = Enum.Font.FredokaOne
		U.progress(hero, 16, 84, 556, 14, if d.iq >= n then U.green else U.cyan, math.min(1, d.iq / n))

		local unlockCard = U.card(p, 16, yTop + 124, 588, 46, { bg = U.cardAlt, stroke = U.borderGold, strokeWidth = 2, radius = 12 })
		U.iconChip(unlockCard, "sparkles", U.gold, 28).Position = D(10, 9)
		L(unlockCard, unlock, 46, 8, 526, 30, 16, U.gold, Enum.TextXAlignment.Left).Font = Enum.Font.FredokaOne

		local infoCard = U.card(p, 16, yTop + 178, 588, 60, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 12 })
		L(
			infoCard,
			"Reset IQ and road. Bank Wins on a gold pad first.\nKeeps Wins, skins, pets, badges & unlocked zones.",
			14,
			8,
			560,
			44,
			14,
			U.textSecondary
		)

		local readyRebirth = d.iq >= n
		U.focus(B(
			p,
			if readyRebirth then "Confirm Rebirth" else "Study " .. C.f(n - d.iq) .. " more IQ",
			70,
			yTop + 248,
			480,
			52,
			if readyRebirth then U.purple else U.slate,
			function()
				if readyRebirth then
					send("Rebirth")
				end
			end,
			{ font = Enum.Font.FredokaOne, textSize = 21 }
		))
	elseif name == "Settings" then
		local keys = { "Music", "Sound", "Reduced", "Shake", "Hide" }
		local labels = { "Music", "Sound FX", "Reduced FX", "Screen shake", "Hide others' pets" }
		for i, k in keys do
			local v = d.settings[k]
			local colIdx = (i - 1) % 2
			local rowIdx = math.floor((i - 1) / 2)
			local x = 16 + colIdx * 298
			local y = yTop + rowIdx * 72
			local status = if type(v) == "number" then v * 25 .. "%" elseif v then "ON" else "OFF"
			local btnColor = if type(v) == "number" then (if v > 0 then U.blue else U.slate) elseif v then U.green else U.slate
			B(p, labels[i] .. "  ·  " .. status, x, y, 288, 58, btnColor, function()
				send("Setting", i)
			end, { textSize = 17 })
		end
		B(p, "Replay Intro", 314, yTop + 144, 288, 58, U.purple, replay, {
			font = Enum.Font.FredokaOne,
			textSize = 18,
		})
		local note = U.card(p, 16, yTop + 226, 588, 46, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 12 })
		L(note, "IQ is a game currency. It doesn't measure intelligence.", 14, 8, 560, 30, 15, U.cyan)
	elseif name == "Rewards" then
		local streakCard = U.card(p, 16, yTop, 588, 60, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 2, radius = 12 })
		local claimedDay = d.day == d.date and d.streak > 0
		local cycleDay = if claimedDay then (d.streak - 1) % 7 + 1 else d.streak % 7 + 1
		for i, n in C.days do
			local today = not claimedDay and i == cycleDay
			local past = if claimedDay then i <= cycleDay else i < cycleDay
			local chip = U.card(streakCard, 8 + (i - 1) * 57, 6, 52, 48, {
				bg = if today then U.gold elseif past then "125C36" else U.navy,
				stroke = U.borderDark,
				strokeWidth = 2,
				radius = 9,
			})
			L(chip, "D" .. i, 2, 3, 48, 16, 11, if today then U.track else U.textMuted).Font = Enum.Font.BuilderSansBold
			L(chip, if past then "✓" else "+" .. n, 2, 20, 48, 24, 17, if today then U.track elseif past then "4ADE80" else U.textPrimary).Font = Enum.Font.FredokaOne
		end
		local alreadyClaimed = d.day == d.date
		B(streakCard, if alreadyClaimed then "Claimed" else "Claim!", 416, 8, 162, 44, if alreadyClaimed then U.slate else U.gold, function()
			send("Daily")
		end, { font = Enum.Font.FredokaOne, textSize = 19 })

		for i, v in C.quests do
			local y = yTop + 68 + (i - 1) * 39
			local row = U.card(p, 16, y, 588, 35, { bg = U.cardBg, stroke = U.borderDark, strokeWidth = 1.5, radius = 10 })
			local prog = math.min(d.progress[i], v[2])
			L(row, v[1] .. "  (" .. C.f(prog) .. "/" .. v[2] .. ")", 12, 2, 404, 18, 13, U.textPrimary, Enum.TextXAlignment.Left)
			U.progress(row, 12, 22, 404, 7, if prog >= v[2] then U.green else U.cyan, math.min(1, prog / math.max(1, v[2])))

			local done = d.claimed[tostring(i)]
			local ready = prog >= v[2]
			local qColor = if done then U.slate elseif ready then U.green else U.blue
			B(row, if done then "Done" else "+" .. v[3] .. " Wins", 428, 3, 152, 29, qColor, function()
				send("Quest", i)
			end, { radius = 8, textSize = 13 })
		end

		B(p, "Report Card & Honors", 16, yTop + 266, 588, 38, U.purple, function()
			M.show("Honors", d, send, replay)
		end, { font = Enum.Font.FredokaOne, textSize = 17 })
	elseif name == "Honors" then
		for i, v in C.badges do
			local unlocked = d.badges[tostring(i)]
			local row = U.card(p, 16, yTop + (i - 1) * 36, 588, 32, {
				bg = if unlocked then U.cardAlt else U.cardBg,
				stroke = if unlocked then U.borderGold else U.borderDark,
				strokeWidth = 1.5,
				radius = 9,
			})
			U.iconChip(row, if unlocked then "trophy" else "sparkles", if unlocked then U.gold else U.slate, 22).Position = D(6, 5)
			L(row, v, 36, 3, 456, 26, 15, if unlocked then U.gold else U.textSecondary, Enum.TextXAlignment.Left)
			L(row, if unlocked then "UNLOCKED" else "LOCKED", 498, 4, 82, 24, 11, if unlocked then U.green else U.textMuted, Enum.TextXAlignment.Right)
		end
		local rankCard = U.card(p, 16, yTop + 262, 588, 40, { bg = U.cardAlt, stroke = U.cyan, strokeWidth = 2, radius = 11 })
		L(rankCard, "🎓 Honor Roll Rank: " .. (Players.LocalPlayer:GetAttribute("Rank") or "Student"), 14, 6, 560, 28, 18, U.cyan).Font = Enum.Font.FredokaOne
	end
end

function M.hatch(id)
	local p = U.open("Reveal", "Hatching Egg")
	local v = U.viewport(p, A.copy("Egg" .. math.ceil(id / 5)), 186, 76, 248, 224)
	L(p, "Opening your new companion…", 40, 320, 540, 38, 19, U.textSecondary)

	task.spawn(function()
		for i = 1, 8 do
			if not v.Parent then
				return
			end
			if not U.settings.Reduced then
				v.Rotation = if i % 2 == 0 then 8 else -8
			end
			if i == 5 then
				L(v, "⚡", 64, 24, 120, 150, 88, U.gold).Font = Enum.Font.FredokaOne
			end
			U.sound(0.65 + i * 0.06)
			task.wait(0.115)
		end
		if not v.Parent then
			return
		end
		v:Destroy()

		local tier = (id - 1) % 5 + 1
		local revealPanel = U.open("Reveal", C.rarity[tier] .. "  ·  " .. C.pets[id])
		local petStage = U.viewport(revealPanel, A.pet(nil, id), 186, 72, 248, 210, colors[tier])
		local pop = Instance.new("UIScale", petStage)
		pop.Scale = 0.5
		U.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		rarityPill(revealPanel, 198, 296, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[id] .. "% IQ", colors[tier])
		L(revealPanel, "Added to your Pets inventory!", 40, 340, 540, 36, 18, U.textSecondary)
		U.burst(10 + tier * 5)
		U.sound(1.9)
	end)
end

return M
