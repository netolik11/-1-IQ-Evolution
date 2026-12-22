local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local U = require(script.Parent.UI)
local A = require(ReplicatedStorage.Shared.Assets.Art)
local C = require(ReplicatedStorage.Shared.Config)

local col = Color3.fromHex
local L, B = U.label, U.button
local D = UDim2.fromOffset
local colors = U.rarity

local M = {}
local page = 1

local HUB_TABS = { "Skins", "Pets", "Eggs", "Rebirth", "Rewards", "Settings" }

local function passButton(card, d, key, previewId, send)
	local id = C.passes[key]
	local test = id == 0 and RunService:IsStudio() and C.studioMemory
	local owned = C.has(d, key)
	local ready = false
	local caption = if test
		then (if owned then "Studio: turn off" else "Studio: test free")
		elseif owned then "Active"
		elseif id == 0 then "Coming soon"
		else "Checking price..."
	local btnHex = if owned and not test then U.green elseif id == 0 and not test then U.slate else U.gold
	local button = B(card, caption, 16, 232, 318, 56, btnHex, function()
		if test then
			send("Preview", previewId)
		elseif ready and not C.has(d, key) then
			local ok = pcall(function()
				MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, id)
			end)
			if not ok then
				U.toast("Store unavailable", U.red)
			end
		end
	end, {
		font = U.fonts.display,
		textSize = 19,
		quiet = (owned and not test) or (id == 0 and not test),
		skinKey = if (owned and not test) or (id == 0 and not test) then nil else "pass_buy",
		pillShape = true,
	})
	U.focus(button)
	if id <= 0 or owned then
		return
	end
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.GamePass)
		end)
		if not button.Parent then
			return
		end
		ready = ok and info and info.IsForSale and type(info.PriceInRobux) == "number"
		U.setCaption(button, if ready then "Buy  ·  " .. info.PriceInRobux .. " Robux" else "Unavailable")
		U.setButtonColor(button, if ready then U.gold else U.slate)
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
	local tint = Color3.new(1, 1, 1):Lerp(col(hex), 0.16):ToHex()
	local p = U.pill(parent, x, y, 224, 28, tint, hex)
	local lbl = L(p, text, 10, 2, 204, 24, 13, if hex == U.gold then "B45309" else hex)
	lbl.Font = U.fonts.display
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

	local yTop = if isHub then 108 else 72

	local function redraw()
		M.show(name, d, send, replay, true)
	end

	local function pager(n)
		page = math.clamp(page, 1, n)
		B(p, "‹", 16, 364, 58, 48, U.blue, function()
			page = (page - 2) % n + 1
			redraw()
		end, { textSize = 24, font = U.fonts.display, quiet = true })
		local countCard = U.card(p, 82, 366, 104, 42, { bg = U.cardAlt, stroke = U.borderSubtle, strokeWidth = 1.5, radius = 999 })
		U.applyPillArt(countCard, "tab_inactive")
		local countLbl = L(countCard, page .. " / " .. n, 4, 4, 96, 34, 16, U.ink)
		countLbl.Font = U.fonts.display
		countLbl.ZIndex = 2
		B(p, "›", 194, 364, 58, 48, U.blue, function()
			page = page % n + 1
			redraw()
		end, { textSize = 24, font = U.fonts.display, quiet = true })
	end

	if name == "VIP" or name == "Training" then
		local v = C.courts[page]
		local vip = name == "VIP"
		local key = if vip then "VIP" else "Zone" .. page
		local accent = if vip then U.purple else (v and v[6]) or U.blue

		local showcase = U.card(p, 16, yTop, 236, 304, {
			bg = if vip then "F5F3FF" else "EFF6FF",
			stroke = accent,
			strokeWidth = 2,
			radius = 16,
			gradTop = "FFFFFF",
			gradBot = if vip then "EDE9FE" else "DBEAFE",
		})
		U.icon(showcase, if vip then "vip" else "training", 86, 20, 64, 64, 44, if vip then U.purple else U.cyan)
		L(showcase, if vip then "×3" else "×" .. v[3], 16, 98, 204, 110, 62, if vip then U.purple else U.blue).Font = U.fonts.display
		local tag = U.pill(showcase, 28, 224, 180, 38, U.ink)
		L(tag, if vip then "TRIPLE WINS" else "STUDY IQ", 8, 4, 164, 30, 15, U.gold).Font = U.fonts.display

		local card = U.card(p, 266, yTop, 350, 304, {
			bg = U.cardBg,
			stroke = U.borderSubtle,
			strokeWidth = 1.6,
			radius = 14,
			cardArt = true,
		})
		rarityPill(card, 18, 16, if vip then "VIP GAME PASS" else "TRAINING COURT", accent)
		local headline = if vip then "VIP  ×3 Wins" else v[1] .. "  ·  ×" .. v[3] .. " IQ"
		L(card, headline, 18, 54, 314, 38, 24, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display
		local details = if vip
			then "Collect triple pending Wins on the purple LEFT pad after each board. Gold pads still pay normal Wins."
			elseif v[2] == 0 then "Exclusive training court. Study here for the highest IQ multiplier across campus."
			else "Free with skin #" .. v[2] .. " (" .. C.skins[v[2]][1] .. "). This pass unlocks only this court early."
		L(card, details, 18, 102, 314, 116, 15, U.textSecondary, Enum.TextXAlignment.Left)
		if not vip and v[2] > 0 and C.nextSkin(d) > v[2] then
			local donePill = U.card(card, 16, 232, 318, 56, {
				bg = "D1FAE5",
				stroke = "10B981",
				strokeWidth = 1.8,
				radius = 12,
			})
			L(donePill, "Unlocked by skins", 12, 8, 294, 40, 19, "047857").Font = U.fonts.display
		else
			passButton(card, d, key, if vip then 1 else page, send)
		end
	elseif name == "Skins" then
		pager(#C.skins)
		local v = C.skins[page]
		local tier = math.min(#C.rarity, math.ceil(page / 2))
		local tierHex = colors[tier]
		U.viewport(p, A.copy("Look" .. page), 16, yTop, 236, 246, tierHex)

		local card = U.card(p, 266, yTop, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		rarityPill(card, 18, 16, string.upper(C.rarity[tier]) .. "  ·  ×" .. v[3] .. " IQ", tierHex)
		L(card, v[1], 18, 54, 314, 38, 25, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display
		L(
			card,
			"Permanent uniform multiplier. Boosts study IQ across all campus zones and rebirths.",
			18,
			102,
			314,
			72,
			15,
			U.textSecondary,
			Enum.TextXAlignment.Left
		)

		local nextSkin = C.nextSkin(d)
		local locked = not d.owned[page] and page ~= nextSkin
		local ctaText = if locked
			then "First: " .. C.skins[nextSkin][1]
			elseif d.skin == page then "Equipped"
			elseif d.owned[page] then "Equip Uniform"
			else "Buy + Equip  ·  " .. C.f(v[2]) .. " Wins"
		local ctaColor = if locked or d.skin == page then U.slate elseif d.owned[page] then U.blue else U.pink
		U.focus(B(card, ctaText, 18, 230, 314, 56, ctaColor, function()
			if locked then
				page = nextSkin
				redraw()
			else
				send("Skin", page)
			end
		end, {
			font = U.fonts.display,
			textSize = 19,
			quiet = locked or d.skin == page,
		}))
	elseif name == "Eggs" then
		pager(#C.eggs + #C.passEggs)
		local egg = C.passEggs[page - #C.eggs]
		if egg then
			local eggHead = U.card(p, 16, yTop, 236, 34, { bg = egg.color, stroke = U.ink, strokeWidth = 2, radius = 10 })
			if egg.color == U.gold then
				U.applyPillArt(eggHead, "egg_header")
			end
			local eggTitle = L(eggHead, egg.name .. " Egg", 8, 3, 220, 28, 19, U.ink)
			eggTitle.Font = U.fonts.display
			eggTitle.ZIndex = 2
			U.viewport(p, A.pet(nil, egg.kind), 16, yTop + 42, 236, 204, egg.color)

			local card = U.card(p, 266, yTop, 350, 304, {
				bg = U.cardBg,
				stroke = egg.color,
				strokeWidth = 2,
				radius = 14,
			})
			card.ClipsDescendants = true
			U.applyWindowArt(card, if egg.key == "EggSolar" then "solar_egg" else "lunar_egg", 0, 0, 350, 304, 0, Enum.ScaleType.Crop)
			rarityPill(card, 18, 16, "EXCLUSIVE PASS EGG", egg.color)
			L(card, C.pets[egg.kind], 18, 54, 314, 36, 24, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display
			L(card, "+" .. C.bonus[egg.kind] .. "% IQ  ·  Bonus Pet Slot", 18, 92, 314, 26, 16, "B45309", Enum.TextXAlignment.Left).Font = U.fonts.display
			L(
				card,
				"Guaranteed companion. Always equipped in its own slot while you own the pass. One per player.",
				18,
				124,
				314,
				96,
				15,
				U.textSecondary,
				Enum.TextXAlignment.Left
			)
			passButton(card, d, egg.key, page - #C.eggs + 1, send)
			return
		end
		local v = C.eggs[page]
		local eggHead = U.card(p, 16, yTop, 236, 34, { bg = U.gold, stroke = U.ink, strokeWidth = 2, radius = 10 })
		U.applyPillArt(eggHead, "egg_header")
		local eggTitle = L(eggHead, v[1] .. " Egg", 8, 3, 220, 28, 19, U.ink)
		eggTitle.Font = U.fonts.display
		eggTitle.ZIndex = 2
		U.viewport(p, A.copy("Egg" .. page), 16, yTop + 42, 236, 204, U.blue)

		local card = U.card(p, 266, yTop, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		L(card, "DROP RATES", 18, 12, 314, 18, 12, U.textMuted, Enum.TextXAlignment.Left).Font = U.fonts.body
		for i, w in C.odds do
			local id = (page - 1) * 5 + i
			local ry = 34 + (i - 1) * 37
			local row = U.card(card, 14, ry, 322, 32, { bg = U.cardAlt, radius = 9 })
			U.frame(row, 10, 11, 10, 10, colors[i], 999)
			L(row, C.pets[id], 28, 3, 158, 26, 14, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.body
			L(row, "+" .. C.bonus[id] .. "%", 188, 3, 62, 26, 14, colors[i], Enum.TextXAlignment.Right).Font = U.fonts.display
			L(row, w .. "%", 254, 3, 54, 26, 14, U.textSecondary, Enum.TextXAlignment.Right).Font = U.fonts.display
		end

		U.focus(B(card, "Hatch  ·  " .. C.f(v[2]) .. " Wins", 18, 232, 314, 56, U.gold, function()
			send("Hatch", page)
		end, { font = U.fonts.display, textSize = 20 }))
	elseif name == "Pets" then
		local companions = {}
		for _, egg in C.passEggs do
			if C.has(d, egg.key) then
				table.insert(companions, egg)
			end
		end
		if #d.pets + #companions == 0 then
			local empty = U.card(p, 16, yTop + 10, 600, 260, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 16, cardArt = true })
			U.iconChip(empty, "egg", U.blue, 58).Position = D(271, 24)
			L(empty, "No pets hatched yet", 30, 96, 540, 36, 24, U.ink).Font = U.fonts.display
			L(empty, "Open the Eggs tab or walk to an Egg stand to hatch your first companion.", 40, 138, 520, 44, 15, U.textSecondary)
			B(empty, "Browse Eggs", 210, 196, 180, 48, U.blue, function()
				M.show("Eggs", d, send, replay, false)
			end, { font = U.fonts.display, textSize = 18 })
			return
		end
		pager(#d.pets + #companions)
		local companion = companions[page - #d.pets]
		if companion then
			U.viewport(p, A.pet(nil, companion.kind), 16, yTop, 236, 246, companion.color)
			local card = U.card(p, 266, yTop, 350, 304, {
				bg = U.cardBg,
				stroke = companion.color,
				strokeWidth = 2,
				radius = 14,
				cardArt = true,
			})
			rarityPill(card, 18, 16, "PASS COMPANION  ·  +" .. C.bonus[companion.kind] .. "% IQ", companion.color)
			L(card, C.pets[companion.kind], 18, 54, 314, 40, 25, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display
			L(
				card,
				"Always equipped in its own bonus slot while you own the pass. Stacks with regular pets.",
				18,
				104,
				314,
				96,
				15,
				U.textSecondary,
				Enum.TextXAlignment.Left
			)
			local statusCard = U.card(card, 18, 230, 314, 54, {
				bg = "D1FAE5",
				stroke = "10B981",
				strokeWidth = 1.8,
				radius = 12,
			})
			L(statusCard, "Equipped  ·  Bonus Slot", 12, 7, 290, 40, 18, "047857").Font = U.fonts.display
			return
		end
		local v = d.pets[page]
		local tier = (v.kind - 1) % 5 + 1
		local tierHex = colors[tier]
		U.viewport(p, A.pet(nil, v.kind), 16, yTop, 236, 246, tierHex)

		local card = U.card(p, 266, yTop, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		rarityPill(card, 18, 14, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[v.kind] .. "% IQ", tierHex)
		L(card, C.pets[v.kind] .. "  #" .. v.id, 18, 50, 314, 34, 21, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display

		U.focus(B(card, if v.on then "Unequip" else "Equip", 18, 98, 152, 50, if v.on then U.slate else U.green, function()
			send("Toggle", v.id)
		end, { quiet = v.on }))
		B(card, if v.lock then "Unlock" else "Lock", 180, 98, 152, 50, if v.lock then U.gold else U.slate, function()
			send("Lock", v.id)
		end, { quiet = not v.lock })
		B(card, "Equip Best 3", 18, 162, 314, 54, U.purple, function()
			send("Best")
		end, { font = U.fonts.display, textSize = 18 })
		B(card, "Delete Pet", 18, 230, 314, 48, U.red, function()
			if v.lock then
				U.toast("Unlock this pet first", U.red)
				return
			end
			local f = U.open("Delete", "Delete permanently?")
			local warnCard = U.card(f, 36, 92, 560, 120, { bg = U.cardBg, stroke = U.red, strokeWidth = 2, radius = 14 })
			L(warnCard, C.pets[v.kind] .. "  #" .. v.id, 20, 18, 520, 42, 26, tierHex).Font = U.fonts.display
			L(warnCard, "This companion will be removed forever.", 20, 68, 520, 30, 16, U.textSecondary)
			B(f, "Keep", 36, 250, 270, 60, U.green, redraw, { font = U.fonts.display, textSize = 20 })
			B(f, "Delete", 326, 250, 270, 60, U.red, function()
				send("Delete", v.id)
			end, { font = U.fonts.display, textSize = 20 })
		end, { quiet = true })
	elseif name == "Rebirth" then
		local n = C.needs[d.r + 1]
		if not n then
			local doneCard = U.card(p, 16, yTop + 12, 600, 224, { bg = U.cardBg, stroke = U.gold, strokeWidth = 2, radius = 16, cardArt = true })
			U.iconChip(doneCard, "trophy", U.gold, 58).Position = D(271, 28)
			L(doneCard, "All training targets unlocked!", 30, 108, 540, 48, 26, "B45309").Font = U.fonts.display
			return
		end

		local unlock = "No new zone on this tier"
		for _, v in C.zones do
			if v[2] == d.r + 1 then
				unlock = "Next unlock: " .. v[1] .. " (×" .. v[3] .. ")"
			end
		end

		local hero = U.card(p, 16, yTop, 600, 114, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14 })
		L(hero, "PROGRESS TO REBIRTH " .. (d.r + 1), 16, 10, 320, 20, 12, U.textMuted, Enum.TextXAlignment.Left).Font = U.fonts.body
		local multPill = U.pill(hero, 446, 8, 138, 26, U.purple)
		L(multPill, "×" .. (d.r + 1) .. " → ×" .. (d.r + 2) .. " IQ", 6, 2, 126, 22, 13, "FFFFFF").Font = U.fonts.display
		L(hero, C.f(d.iq) .. " / " .. C.f(n) .. " IQ", 16, 36, 568, 38, 28, U.blue, Enum.TextXAlignment.Left).Font = U.fonts.display
		U.progress(hero, 16, 84, 568, 14, if d.iq >= n then U.green else U.blue, math.min(1, d.iq / n))

		local unlockCard = U.card(p, 16, yTop + 124, 600, 48, { bg = "FEF3C7", stroke = "F59E0B", strokeWidth = 1.5, radius = 12 })
		U.icon(unlockCard, "sparkles", 10, 9, 30, 30, 20, U.purple)
		L(unlockCard, unlock, 48, 9, 536, 30, 16, "92400E", Enum.TextXAlignment.Left).Font = U.fonts.display

		local infoCard = U.card(p, 16, yTop + 182, 600, 56, { bg = U.cardAlt, stroke = U.borderSubtle, strokeWidth = 1.2, radius = 12 })
		L(
			infoCard,
			"Reset IQ and road. Bank Wins on a gold pad first.\nKeeps Wins, skins, pets, badges & unlocked zones.",
			14,
			7,
			572,
			42,
			14,
			U.textSecondary
		)

		local readyRebirth = d.iq >= n
		U.focus(B(
			p,
			if readyRebirth then "Confirm Rebirth" else "Study " .. C.f(n - d.iq) .. " more IQ",
			76,
			yTop + 250,
			480,
			56,
			if readyRebirth then U.purple else U.slate,
			function()
				if readyRebirth then
					send("Rebirth")
				end
			end,
			{ font = U.fonts.display, textSize = 20, quiet = not readyRebirth }
		))
	elseif name == "Settings" then
		local keys = { "Music", "Sound", "Reduced", "Shake", "Hide" }
		local labels = { "Music", "Sound FX", "Reduced FX", "Screen shake", "Hide others' pets" }
		for i, k in keys do
			local v = d.settings[k]
			local colIdx = (i - 1) % 2
			local rowIdx = math.floor((i - 1) / 2)
			local x = 16 + colIdx * 304
			local y = yTop + rowIdx * 70
			local status = if type(v) == "number" then v * 25 .. "%" elseif v then "ON" else "OFF"
			local isOn = if type(v) == "number" then v > 0 else v
			local btnColor = if type(v) == "number" then (if isOn then U.blue else U.slate) elseif isOn then U.green else U.slate
			B(p, labels[i] .. "  ·  " .. status, x, y, 296, 56, btnColor, function()
				send("Setting", i)
			end, { textSize = 16, quiet = not isOn })
		end
		B(p, "Replay Intro", 320, yTop + 140, 296, 56, U.purple, replay, {
			font = U.fonts.display,
			textSize = 18,
		})
		local note = U.card(p, 16, yTop + 226, 600, 52, { bg = U.cardAlt, stroke = U.borderSubtle, strokeWidth = 1.5, radius = 12 })
		L(note, "IQ is a game currency. It doesn't measure intelligence.", 14, 10, 572, 32, 15, U.ink)
	elseif name == "Rewards" then
		local streakCard = U.card(p, 16, yTop, 600, 62, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.5, radius = 12 })
		local claimedDay = d.day == d.date and d.streak > 0
		local cycleDay = if claimedDay then (d.streak - 1) % 7 + 1 else d.streak % 7 + 1
		for i, n in C.days do
			local today = not claimedDay and i == cycleDay
			local past = if claimedDay then i <= cycleDay else i < cycleDay
			local chip = U.card(streakCard, 8 + (i - 1) * 58, 7, 53, 48, {
				bg = if today then U.gold elseif past then "D1FAE5" else U.cardAlt,
				stroke = if today then U.ink elseif past then "10B981" else U.borderSubtle,
				strokeWidth = if today then 2 else 1.2,
				radius = 9,
			})
			L(chip, "D" .. i, 2, 3, 49, 16, 11, if today then U.ink elseif past then "047857" else U.textMuted).Font = U.fonts.body
			L(chip, if past then "✓" else "+" .. n, 2, 20, 49, 24, 17, if today then U.ink elseif past then "059669" else U.ink).Font = U.fonts.display
		end
		local alreadyClaimed = d.day == d.date
		B(streakCard, if alreadyClaimed then "Claimed" else "Claim!", 422, 8, 168, 46, if alreadyClaimed then U.slate else U.gold, function()
			send("Daily")
		end, { font = U.fonts.display, textSize = 18, quiet = alreadyClaimed })

		for i, v in C.quests do
			local y = yTop + 70 + (i - 1) * 39
			local row = U.card(p, 16, y, 600, 35, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.2, radius = 10 })
			local prog = math.min(d.progress[i], v[2])
			L(row, v[1] .. "  (" .. C.f(prog) .. "/" .. v[2] .. ")", 12, 2, 414, 18, 13, U.ink, Enum.TextXAlignment.Left)
			U.progress(row, 12, 22, 414, 7, if prog >= v[2] then U.green else U.blue, math.min(1, prog / math.max(1, v[2])))

			local done = d.claimed[tostring(i)]
			local ready = prog >= v[2]
			local qColor = if done then U.slate elseif ready then U.green else U.cardAlt
			B(row, if done then "Done" else "+" .. v[3] .. " Wins", 438, 2, 154, 31, qColor, function()
				send("Quest", i)
			end, { radius = 8, textSize = 13, quiet = done or not ready, lip = if ready then 4 else 2 })
		end

		B(p, "Report Card & Honors", 16, yTop + 266, 600, 40, U.purple, function()
			M.show("Honors", d, send, replay)
		end, { font = U.fonts.display, textSize = 17 })
	elseif name == "Honors" then
		for i, v in C.badges do
			local unlocked = d.badges[tostring(i)]
			local row = U.card(p, 16, yTop + (i - 1) * 36, 600, 32, {
				bg = if unlocked then "FEF3C7" else U.cardBg,
				stroke = if unlocked then "F59E0B" else U.borderSubtle,
				strokeWidth = if unlocked then 1.6 else 1.2,
				radius = 9,
			})
			U.icon(row, if unlocked then "trophy" else "sparkles", 8, 4, 24, 24, 15, if unlocked then U.gold else U.textMuted)
			L(row, v, 36, 3, 466, 26, 15, if unlocked then "92400E" else U.textSecondary, Enum.TextXAlignment.Left)
			L(row, if unlocked then "UNLOCKED" else "LOCKED", 508, 4, 82, 24, 11, if unlocked then "059669" else U.textMuted, Enum.TextXAlignment.Right)
		end
		local rankCard = U.card(p, 16, yTop + 262, 600, 40, { bg = U.cardAlt, stroke = U.blue, strokeWidth = 1.6, radius = 11 })
		L(rankCard, "🎓 Honor Roll Rank: " .. (Players.LocalPlayer:GetAttribute("Rank") or "Student"), 14, 6, 572, 28, 18, U.blue).Font = U.fonts.display
	end
end

function M.hatch(id)
	local p = U.open("Reveal", "Hatching Egg")
	local v = U.viewport(p, A.copy("Egg" .. math.ceil(id / 5)), 192, 80, 248, 224)
	L(p, "Opening your new companion…", 44, 326, 544, 38, 19, U.textSecondary)

	task.spawn(function()
		for i = 1, 8 do
			if not v.Parent then
				return
			end
			if not U.isReduced() then
				v.Rotation = if i % 2 == 0 then 8 else -8
			end
			if i == 5 then
				L(v, "⚡", 64, 24, 120, 150, 88, U.gold).Font = U.fonts.display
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
		local petStage = U.viewport(revealPanel, A.pet(nil, id), 192, 76, 248, 210, colors[tier])
		if not U.isReduced() then
			local pop = Instance.new("UIScale", petStage)
			pop.Scale = 0.5
			U.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		rarityPill(revealPanel, 204, 300, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[id] .. "% IQ", colors[tier])
		L(revealPanel, "Added to your Pets inventory!", 44, 346, 544, 36, 18, U.textSecondary)
		U.burst(10 + tier * 5)
		U.sound(1.9)
	end)
end

return M
