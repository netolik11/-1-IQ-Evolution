local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local U = require(script.Parent.UI)
local A = require(ReplicatedStorage.Shared.Assets.Art)
local C = require(ReplicatedStorage.Shared.Config)

local col = Color3.fromHex
local L, B = U.label, U.button
local D = UDim2.fromOffset
local colors = U.rarity
local TIER_GLOW = { "FFFFFF", "22C55E", "0EA5E9", "A855F7", "FACC15" }
local TIER_CORE = { "F8FAFC", "86EFAC", "7DD3FC", "E9D5FF", "FEF08A" }

local M = {}
local page = 1

local function resolvePassState(d, key)
	local id = C.passes[key]
	local test = id == 0 and RunService:IsStudio() and C.studioMemory
	local owned = C.has(d, key)
	local caption = if test
		then (if owned then "Studio: turn off" else "Studio: test free")
		elseif owned then "Active"
		elseif id == 0 then "Coming soon"
		else "Checking price..."
	local btnHex = if owned and not test then "22C55E" elseif id == 0 and not test then "64748B" else U.gold
	return id, test, owned, caption, btnHex
end

local function wirePassButton(button, d, key, previewId, send, readyColor, formatPrice)
	local id, test, owned = resolvePassState(d, key)
	local ready = false
	local function triggerPass()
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
	end
	button.Activated:Connect(triggerPass)
	if id <= 0 or owned then
		return triggerPass
	end
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.GamePass)
		end)
		if not button.Parent then
			return
		end
		ready = ok and info and info.IsForSale and type(info.PriceInRobux) == "number"
		local text = if ready
			then (if formatPrice then formatPrice(info.PriceInRobux) else "Buy  ·  " .. info.PriceInRobux .. " Robux")
			else "Unavailable"
		U.setCaption(button, text)
		U.setButtonColor(button, if ready then (readyColor or U.gold) else "64748B")
	end)
	return triggerPass
end

local function passButton(card, d, key, previewId, send)
	local id, test, owned, caption = resolvePassState(d, key)
	local btnHex = if owned and not test then U.green elseif id == 0 and not test then U.slate else U.gold
	local button = B(card, caption, 16, 232, 318, 56, btnHex, nil, {
		font = U.fonts.display,
		textSize = 19,
		quiet = (owned and not test) or (id == 0 and not test),
		skinKey = if (owned and not test) or (id == 0 and not test) then nil else "pass_buy",
		pillShape = true,
	})
	wirePassButton(button, d, key, previewId, send, U.gold)
	U.focus(button)
end

local function makeStaticViewport(parent, model, x, y, w, h, zIndex, opts)
	local o = opts or {}
	local shadowCams = {}
	if o.shadow then
		local sx, sy = o.shadowX or 4, o.shadowY or 5
		local passes = o.passes or {
			{ dx = sx - 3, dy = sy - 1, grow = 8, alpha = 0.90 },
			{ dx = sx - 1, dy = sy, grow = 4, alpha = 0.85 },
			{ dx = sx, dy = sy + 1, grow = 0, alpha = 0.80 },
		}
		local baseZ = math.max(1, (zIndex or 3) - 1)
		for _, pass in passes do
			local shadowVp = Instance.new("ViewportFrame")
			shadowVp.Name = "PetShadow"
			shadowVp.Position = D(x + pass.dx, y + pass.dy)
			shadowVp.Size = D(w + pass.grow, h + pass.grow)
			shadowVp.BackgroundTransparency = 1
			shadowVp.Ambient = Color3.new(0, 0, 0)
			shadowVp.LightColor = Color3.new(0, 0, 0)
			shadowVp.ImageColor3 = col("090E1A")
			shadowVp.ImageTransparency = pass.alpha
			shadowVp.ZIndex = baseZ
			shadowVp.Parent = parent

			local sCam = Instance.new("Camera", shadowVp)
			shadowVp.CurrentCamera = sCam
			local shadowModel = model:Clone()
			shadowModel.Parent = shadowVp
			table.insert(shadowCams, sCam)
		end
	end

	local vp = Instance.new("ViewportFrame")
	vp.Position = D(x, y)
	vp.Size = D(w, h)
	vp.BackgroundTransparency = 1
	vp.Ambient = col("DCE6F4")
	vp.LightColor = col("FFFFFF")
	vp.LightDirection = Vector3.new(-1, -1.2, -1)
	vp.ZIndex = zIndex or 3
	vp.Parent = parent

	local cam = Instance.new("Camera", vp)
	vp.CurrentCamera = cam
	model.Parent = vp
	local cf, size = model:GetBoundingBox()
	local dist = math.max(size.X * h / math.max(1, w), size.Y, size.Z) * 1.24
	local center = cf.Position
	local baseAngle = math.atan2(-0.42, -1)
	local horizDist = math.sqrt(0.42 * 0.42 + 1) * dist
	local vertOffset = 0.22 * dist
	local function setAngle(a)
		local look = CFrame.lookAt(center + Vector3.new(math.sin(a) * horizDist, vertOffset, math.cos(a) * horizDist), center)
		cam.CFrame = look
		for _, sCam in shadowCams do
			sCam.CFrame = look
		end
	end
	setAngle(baseAngle)
	return vp, setAngle, baseAngle
end

local function softGroundShadow(parent, cx, cy, wScale, hScale, zIndex)
	local rings = {
		{ 1.44, 1.48, 0.93 },
		{ 1.20, 1.24, 0.89 },
		{ 0.96, 1.00, 0.85 },
		{ 0.72, 0.74, 0.81 },
	}
	for _, r in rings do
		local o = U.frame(parent, 0, 0, 0, 0, "090E1A", 999)
		o.AnchorPoint = Vector2.new(0.5, 0.5)
		o.Position = UDim2.fromScale(cx, cy)
		o.Size = UDim2.fromScale(wScale * r[1], hScale * r[2])
		o.BackgroundTransparency = r[3]
		o.ZIndex = zIndex or 4
	end
end

local function softLabel(parent, text, x, y, w, h, size, colorHex, alignX, zIndex)
	local z = zIndex or 6
	local blurPasses = {
		{ dx = 1, dy = 3, alpha = 0.86, stroke = 2.8, strokeAlpha = 0.88 },
		{ dx = 1, dy = 2, alpha = 0.79, stroke = 1.6, strokeAlpha = 0.84 },
		{ dx = 0, dy = 1, alpha = 0.72, stroke = 0, strokeAlpha = 1 },
	}
	for _, sp in blurPasses do
		local sl = L(parent, text, x + sp.dx, y + sp.dy, w, h, size, "090E1A", alignX)
		sl.Font = U.fonts.display
		sl.TextTransparency = sp.alpha
		sl.ZIndex = math.max(1, z - 1)
		if sp.stroke > 0 then
			local st = U.outline(sl, sp.stroke, "090E1A")
			st.Transparency = sp.strokeAlpha
		end
	end
	local main = L(parent, text, x, y, w, h, size, colorHex, alignX)
	main.Font = U.fonts.display
	main.ZIndex = z
	local rim = U.outline(main, 1.2, "090E1A")
	rim.Transparency = 0.62
	return main
end

local function raritySplatter(parent, glowHex, coreHex, zIndex, withShadow)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = zIndex or 1
	holder.Parent = parent

	local blobs = {
		{ 0.50, 0.56, 0.56, 0.62, glowHex, 0.06 },
		{ 0.34, 0.42, 0.33, 0.36, glowHex, 0.08 },
		{ 0.66, 0.42, 0.31, 0.34, glowHex, 0.08 },
		{ 0.34, 0.69, 0.33, 0.34, glowHex, 0.08 },
		{ 0.66, 0.68, 0.35, 0.36, glowHex, 0.08 },
		{ 0.50, 0.56, 0.36, 0.42, coreHex, 0.45 },
	}
	if withShadow then
		local blurRings = {
			{ 1.16, 0.025, 0.040, 0.93 },
			{ 1.09, 0.020, 0.032, 0.90 },
			{ 1.03, 0.015, 0.024, 0.87 },
		}
		for _, ring in blurRings do
			for i = 1, 5 do
				local spec = blobs[i]
				local sh = U.frame(holder, 0, 0, 0, 0, "090E1A", 999)
				sh.AnchorPoint = Vector2.new(0.5, 0.5)
				sh.Position = UDim2.fromScale(spec[1] + ring[2], spec[2] + ring[3])
				sh.Size = UDim2.fromScale(spec[3] * ring[1], spec[4] * ring[1])
				sh.BackgroundTransparency = ring[4]
				sh.ZIndex = math.max(1, (zIndex or 2) - 1)
			end
		end
	end
	for _, spec in blobs do
		local b = U.frame(holder, 0, 0, 0, 0, spec[5], 999)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(spec[1], spec[2])
		b.Size = UDim2.fromScale(spec[3], spec[4])
		b.BackgroundTransparency = spec[6]
		b.ZIndex = zIndex or 1
	end
	return holder
end

local function arcadeKeyButton(parent, x, y, w, h, fillHex, keyText, captionText, fn, opts)
	local o = opts or {}
	local showKey = keyText ~= nil and not U.isCompactTouch()
	local btn = B(parent, captionText, x, y, w, h, fillHex, fn, {
		radius = 12,
		lip = 6,
		font = U.fonts.display,
		textSize = o.textSize or 16,
		quiet = o.quiet,
	})
	btn:SetAttribute("OrigColor", fillHex)
	local face = btn:FindFirstChild("Face")
	if face then
		U.studGrid(face, 6, 3, 0.90, 0.86)
		local cap = face:FindFirstChild("Caption")
		if cap and cap:IsA("TextLabel") then
			cap.ZIndex = 4
			cap.TextColor3 = col("FFFFFF")
			U.outline(cap, 2.2, "090E1A")
			if showKey then
				cap.Position = D(8, 30)
				cap.Size = UDim2.new(1, -16, 1, -32)
			else
				cap.Position = D(8, 0)
				cap.Size = UDim2.new(1, -16, 1, 0)
			end
		end
		if showKey then
			local capBox = U.frame(face, 0, 4, 30, 26, "FFFFFF", 7)
			capBox.AnchorPoint = Vector2.new(0.5, 0)
			capBox.Position = UDim2.new(0.5, 0, 0, 5)
			capBox.ZIndex = 4
			U.stroke(capBox, "090E1A", 2.2, 0)
			local kl = L(capBox, keyText, 0, 0, 30, 26, 16, "090E1A")
			kl.Font = U.fonts.display
			kl.ZIndex = 5
		end
	end
	return btn
end

local function rarityPill(parent, x, y, text, hex, width)
	local w = width or 224
	local tint = Color3.new(1, 1, 1):Lerp(col(hex), 0.16):ToHex()
	local p = U.pill(parent, x, y, w, 28, tint, hex)
	p.ZIndex = 5
	local darkAmber = hex == U.gold or hex == "FACC15" or hex == "F59E0B" or hex == "FDE047"
	local lbl = L(p, text, 8, 2, w - 16, 24, 13, if darkAmber then "92400E" else hex)
	lbl.Font = U.fonts.display
	lbl.ZIndex = 6
	return p
end

function M.show(name, d, send, replay, keep, selection)
	if not keep then
		if selection ~= nil then
			page = selection
		elseif name == "Skins" then
			local nextSk = C.nextSkin(d)
			page = if nextSk <= #C.skins then nextSk else (d.skin or 1)
		else
			page = 1
		end
	end

	local showWins = name == "Eggs" or name == "Pets" or name == "Rewards" or name == "Skins"
	local sheetTitle = if name == "Honors" then "Card & Honors" else name

	local p = U.open(name, sheetTitle, nil, {
		badge = if showWins then C.f(d.wins) .. " Wins" else nil,
	})

	local yTop = 72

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

	if name == "VIP" then
		local card = U.card(p, 16, yTop, 588, 300, { bg = U.cardBg, stroke = U.purple, radius = 16 })
		U.icon(card, "vip", 46, 50, 120, 120, 82, U.purple)
		L(card, "VIP", 24, 180, 168, 44, 28, U.purple).Font = U.fonts.display
		L(card, "Triple Wins", 212, 40, 350, 48, 26, U.purple).Font = U.fonts.display
		L(card, "Use the purple pad on the left to triple your pending Wins. Gold pads still pay the normal amount.",
			212, 94, 350, 110, 17, U.textSecondary)
		local footer = U.frame(card, 128, 0, 350, 296, U.cardBg, 0)
		footer.BackgroundTransparency = 1
		passButton(footer, d, "VIP", 1, send)
	elseif name == "Eggs" then
		local totalEggs = #C.eggs + #C.passEggs
		page = math.clamp(page, 1, totalEggs)

		local root = Instance.new("Frame")
		root.Name = "EggsShowcase"
		root.BackgroundTransparency = 1
		root.Size = UDim2.fromScale(1, 1)
		root.ZIndex = 2
		root.Parent = p

		local egg = C.passEggs[page - #C.eggs]
		local stdEgg = if not egg then C.eggs[page] else nil
		local isPass = egg ~= nil
		local eggTitleText = if isPass then egg.name .. " Egg" else stdEgg[1] .. " Egg"
		local costText = if isPass then (if C.has(d, egg.key) then "OWNED" else "PASS") else C.f(stdEgg[2])
		local canAfford = if isPass then C.has(d, egg.key) else d.wins >= stdEgg[2]

		-- Showcase Title & Trophy Cost Header above Dark Stud Grid on white modal background
		local titleLbl = L(root, eggTitleText, 90, 62, 330, 30, 22, U.ink, Enum.TextXAlignment.Left)
		titleLbl.Font = U.fonts.display
		titleLbl.ZIndex = 4

		local costRow = Instance.new("Frame")
		costRow.BackgroundTransparency = 1
		costRow.Position = D(426, 62)
		costRow.Size = D(194, 30)
		costRow.ZIndex = 4
		costRow.Parent = root
		local costLayout = Instance.new("UIListLayout")
		costLayout.FillDirection = Enum.FillDirection.Horizontal
		costLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		costLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		costLayout.Padding = UDim.new(0, 6)
		costLayout.SortOrder = Enum.SortOrder.LayoutOrder
		costLayout.Parent = costRow

		local costIcon = U.icon(costRow, if isPass then "vip" else "trophy", 0, 0, 24, 24, 18, U.gold)
		costIcon.LayoutOrder = 1
		costIcon.ZIndex = 4
		local costLbl = L(costRow, costText, 0, 0, 0, 28, 20, if canAfford then "059669" elseif isPass then egg.color else U.ink, Enum.TextXAlignment.Right)
		costLbl.TextScaled = false
		costLbl.TextWrapped = false
		costLbl.TextSize = 20
		costLbl.AutomaticSize = Enum.AutomaticSize.X
		costLbl.Font = U.fonts.display
		costLbl.LayoutOrder = 2
		costLbl.ZIndex = 4

		-- Left Circular Egg Switcher Rail (5 Eggs: School, Smart, Genius, Solar, Lunar)
		local rail = Instance.new("Frame")
		rail.Name = "EggRail"
		rail.BackgroundTransparency = 1
		rail.Position = D(12, 96)
		rail.Size = D(72, 252)
		rail.ZIndex = 3
		rail.Parent = root

		for idx = 1, totalEggs do
			local pEgg = C.passEggs[idx - #C.eggs]
			local sEgg = if not pEgg then C.eggs[idx] else nil
			local selected = idx == page
			local affordable = if pEgg then C.has(d, pEgg.key) else d.wins >= sEgg[2]
			local cy = (idx - 1) * 50 + 2

			local ringBtn = Instance.new("TextButton")
			ringBtn.Name = "EggBtn" .. idx
			ringBtn.Position = D(10, cy)
			ringBtn.Size = D(46, 46)
			ringBtn.BackgroundTransparency = 1
			ringBtn.Text = ""
			ringBtn.AutoButtonColor = false
			ringBtn.ZIndex = 4
			ringBtn.Parent = rail

			local circleBg = U.frame(ringBtn, 1, 1, 44, 44, if selected then "FFFFFF" else "E2E8F0", 999)
			circleBg.BackgroundTransparency = if selected then 0 else 0.08
			circleBg.ZIndex = 3
			local ringColor = if selected then "F59E0B" elseif affordable then "22C55E" else "94A3B8"
			U.stroke(circleBg, ringColor, if selected then 3 else 2, 0)

			local m = if pEgg then A.pet(nil, pEgg.kind) else A.copy("Egg" .. idx)
			makeStaticViewport(circleBg, m, 3, 3, 38, 38, 4, {
				shadow = true,
				passes = {
					{ dx = 0, dy = 1, grow = 3, alpha = 0.88 },
					{ dx = 1, dy = 2, grow = 0, alpha = 0.80 },
				},
			})

			local tagText = if pEgg then pEgg.name else C.f(sEgg[2])
			softLabel(ringBtn, tagText, -8, 32, 62, 16, 11, if selected then "FACC15" elseif affordable then "86EFAC" else "FFFFFF", nil, 6)

			local rScale = Instance.new("UIScale", ringBtn)
			rScale.Scale = if selected then 1.07 else 1
			ringBtn.Activated:Connect(function()
				U.cue("tap")
				if page ~= idx then
					page = idx
					redraw()
				end
			end)
		end

		-- Light-Gray Stud-Grid Showcase Inside Crisp White Academy Modal
		local gridBox = U.frame(root, 90, 96, 530, 252, "E2E8F0", 14)
		gridBox.BackgroundTransparency = 0
		gridBox.ClipsDescendants = true
		gridBox.ZIndex = 2
		U.stroke(gridBox, "94A3B8", 2.2, 0)
		local innerRim = U.frame(gridBox, 2, 2, 526, 248, "FFFFFF", 12)
		innerRim.BackgroundTransparency = 1
		innerRim.ZIndex = 3
		U.stroke(innerRim, "FFFFFF", 1.2, 0.35)
		U.studGrid(gridBox, 8, 4, 0.56, 0.88)

		-- Interactive Hover / Tap Pet Inspection Card (matches reference card)
		local tip = U.card(root, 0, 0, 164, 114, { bg = "FFFFFF", stroke = "0F172A", strokeWidth = 2.4, radius = 14 })
		tip.Visible = false
		tip.ZIndex = 20
		local tipName = L(tip, "", 10, 8, 144, 20, 14, U.textSecondary)
		tipName.Font = U.fonts.body
		tipName.ZIndex = 21
		local tipTier = L(tip, "", 10, 28, 144, 26, 19, "FFFFFF")
		tipTier.Font = U.fonts.display
		tipTier.ZIndex = 21
		U.outline(tipTier, 1.8, "0F172A")
		local tipPowIcon = U.icon(tip, "sparkles", 32, 57, 20, 20, 15, U.gold)
		tipPowIcon.ZIndex = 21
		local tipPower = L(tip, "", 54, 55, 86, 24, 18, "0F172A", Enum.TextXAlignment.Left)
		tipPower.Font = U.fonts.display
		tipPower.ZIndex = 21
		local tipDiv = U.frame(tip, 16, 84, 132, 1, "CBD5E1", 0)
		tipDiv.ZIndex = 21
		local tipMeta = L(tip, "", 10, 88, 144, 20, 12, U.textMuted)
		tipMeta.Font = U.fonts.body
		tipMeta.ZIndex = 21

		local hoveredSetAngle, hoveredBaseAngle, hoveredElapsed = nil, 0, 0
		local pinnedPet = nil

		local function showPetTip(cardX, cardY, petId, rarityName, glowHex, chanceText)
			local ownedCount = 0
			for _, pItem in d.pets do
				if pItem.kind == petId then
					ownedCount += 1
				end
			end
			tipName.Text = C.pets[petId] or "Pet"
			tipTier.Text = rarityName
			tipTier.TextColor3 = col(glowHex)
			tipPower.Text = "+" .. (C.bonus[petId] or 0) .. "% IQ"
			tipMeta.Text = if ownedCount > 0 then ("In Pets: " .. ownedCount .. "  ·  " .. chanceText) else (chanceText .. "  ·  " .. eggTitleText)

			local tx = cardX + 114
			if tx + 164 > 622 then
				tx = cardX - 120
			end
			local ty = math.clamp(cardY + 10, 90, 344 - 116)
			tip.Position = D(tx, ty)
			tip.Visible = true
		end

		local spinConn = RunService.RenderStepped:Connect(function(dt)
			if hoveredSetAngle and not U.isReduced() then
				hoveredElapsed += dt
				hoveredSetAngle(hoveredBaseAngle + hoveredElapsed * 1.45)
			end
		end)

		local dismissHit = Instance.new("TextButton")
		dismissHit.Size = UDim2.fromScale(1, 1)
		dismissHit.BackgroundTransparency = 1
		dismissHit.Text = ""
		dismissHit.ZIndex = 2
		dismissHit.Parent = gridBox
		dismissHit.Activated:Connect(function()
			pinnedPet = nil
			tip.Visible = false
		end)

		if isPass then
			local tile = Instance.new("Frame")
			tile.BackgroundTransparency = 1
			tile.Position = D(14, 12)
			tile.Size = D(220, 228)
			tile.ZIndex = 4
			tile.Parent = gridBox

			raritySplatter(tile, egg.color, "FFFFFF", 3, true)
			softLabel(tile, "EXCLUSIVE PASS", 6, 4, 200, 22, 15, egg.color, Enum.TextXAlignment.Left, 6)

			softGroundShadow(tile, 0.50, 0.78, 0.46, 0.12, 4)
			local _, setAng, baseAng = makeStaticViewport(tile, A.pet(nil, egg.kind), 18, 22, 184, 174, 5, { shadow = true, shadowX = 4, shadowY = 6 })
			hoveredSetAngle, hoveredBaseAngle, hoveredElapsed = setAng, baseAng, 0

			softLabel(tile, "100%", 110, 194, 102, 30, 24, "FFFFFF", Enum.TextXAlignment.Right, 6)

			local infoBox = U.card(gridBox, 246, 16, 268, 220, { bg = "FFFFFF", stroke = egg.color, strokeWidth = 2.2, radius = 14 })
			infoBox.BackgroundTransparency = 0.04
			infoBox.ZIndex = 4
			rarityPill(infoBox, 16, 16, "PASS BONUS SLOT", egg.color, 236)
			local pName = L(infoBox, C.pets[egg.kind], 16, 54, 236, 36, 24, U.ink, Enum.TextXAlignment.Left)
			pName.Font = U.fonts.display
			pName.ZIndex = 5
			local pMult = L(infoBox, "+" .. C.bonus[egg.kind] .. "% IQ  ·  Always On", 16, 94, 236, 26, 16, "D97706", Enum.TextXAlignment.Left)
			pMult.Font = U.fonts.display
			pMult.ZIndex = 5
			local pDesc = L(
				infoBox,
				"Guaranteed companion. Equipped permanently in its own bonus slot while you own this pass.",
				16,
				126,
				236,
				78,
				14,
				U.textSecondary,
				Enum.TextXAlignment.Left
			)
			pDesc.ZIndex = 5
		else
			-- Pyramid 3 + 2 Grid of Pet Tiles with Paint-Splatter Aura & Drop Chances
			local coords = {
				{ 14, 8 },
				{ 186, 8 },
				{ 358, 8 },
				{ 96, 128 },
				{ 276, 128 },
			}
			for i, w in C.odds do
				local id = (page - 1) * 5 + i
				local xy = coords[i]
				local tile = Instance.new("Frame")
				tile.Name = "PetTile" .. i
				tile.BackgroundTransparency = 1
				tile.Position = D(xy[1], xy[2])
				tile.Size = D(158, 114)
				tile.ZIndex = 4
				tile.Parent = gridBox

				local content = Instance.new("Frame")
				content.BackgroundTransparency = 1
				content.Size = UDim2.fromScale(1, 1)
				content.ZIndex = 4
				content.Parent = tile
				local tScale = Instance.new("UIScale", content)

				raritySplatter(content, TIER_GLOW[i], TIER_CORE[i], 3, true)

				softLabel(content, C.rarity[i], 4, 0, 128, 22, 14, TIER_GLOW[i], Enum.TextXAlignment.Left, 6)

				softGroundShadow(content, 0.50, 0.78, 0.44, 0.13, 4)
				local _, setAng, baseAng = makeStaticViewport(content, A.pet(nil, id), 24, 10, 110, 92, 5, { shadow = true, shadowX = 4, shadowY = 5 })

				softLabel(content, w .. "%", 64, 82, 90, 28, 22, "FFFFFF", Enum.TextXAlignment.Right, 6)

				local hit = Instance.new("TextButton")
				hit.Size = UDim2.fromScale(1, 1)
				hit.BackgroundTransparency = 1
				hit.Text = ""
				hit.ZIndex = 9
				hit.Parent = tile

				local absX, absY = 90 + xy[1], 96 + xy[2]
				hit.MouseEnter:Connect(function()
					if not U.isReduced() then
						U.tween(tScale, 0.16, { Scale = 1.09 }, Enum.EasingStyle.Back)
					end
					hoveredSetAngle, hoveredBaseAngle, hoveredElapsed = setAng, baseAng, 0
					showPetTip(absX, absY, id, C.rarity[i], TIER_GLOW[i], w .. "%")
				end)
				hit.MouseLeave:Connect(function()
					if not U.isReduced() then
						U.tween(tScale, 0.16, { Scale = 1 })
					end
					if hoveredSetAngle == setAng then
						hoveredSetAngle = nil
						setAng(baseAng)
					end
					if pinnedPet ~= i then
						tip.Visible = false
					end
				end)
				hit.Activated:Connect(function()
					U.cue("hover")
					if pinnedPet == i then
						pinnedPet = nil
						tip.Visible = false
					else
						pinnedPet = i
						showPetTip(absX, absY, id, C.rarity[i], TIER_GLOW[i], w .. "%")
					end
				end)
				hit.SelectionGained:Connect(function()
					pinnedPet = i
					showPetTip(absX, absY, id, C.rarity[i], TIER_GLOW[i], w .. "%")
				end)
			end
		end

		-- Bottom Arcade Stud Keycap Action Bar (Eggs-only: [Q] Prev, [E] Hatch/Buy, [R] Next)
		local isPad = U.usesGamepad()
		local function cycleEgg(delta)
			page = (page - 1 + delta) % totalEggs + 1
			redraw()
		end

		arcadeKeyButton(root, 90, 356, 136, 64, U.blue, if isPad then "LB" else "Q", "Prev Egg", function()
			cycleEgg(-1)
		end, { textSize = 15 })

		local primaryBtn, triggerPrimary
		if isPass then
			local _, _, owned, pCap, pHex = resolvePassState(d, egg.key)
			primaryBtn = arcadeKeyButton(
				root,
				234,
				356,
				242,
				64,
				pHex,
				if isPad then "X" else "E",
				pCap,
				nil,
				{ textSize = 15, quiet = pHex == "64748B" }
			)
			triggerPrimary = wirePassButton(primaryBtn, d, egg.key, page - #C.eggs + 1, send, U.gold, function(robux)
				return "Buy · " .. robux .. " R$"
			end)
			if owned then
				U.setPulse(primaryBtn, false)
			end
		else
			local readyCount = math.floor(d.wins / math.max(1, stdEgg[2]))
			local hatchHex = if readyCount > 0 then "22C55E" else "64748B"
			local hatchText = if readyCount > 0 then "Hatch  ·  " .. C.f(stdEgg[2]) else "Need " .. C.f(stdEgg[2]) .. " Wins"
			triggerPrimary = function()
				send("Hatch", page)
			end
			primaryBtn = arcadeKeyButton(root, 234, 356, 242, 64, hatchHex, if isPad then "X" else "E", hatchText, triggerPrimary, {
				textSize = 16,
				quiet = readyCount == 0,
			})
			if readyCount > 0 then
				U.setPulse(primaryBtn, true)
			end
		end
		U.focus(primaryBtn)

		arcadeKeyButton(root, 484, 356, 136, 64, "F59E0B", if isPad then "RB" else "R", "Next (" .. page .. "/" .. totalEggs .. ")", function()
			cycleEgg(1)
		end, { textSize = 15 })

		local keyConn = UserInputService.InputBegan:Connect(function(input, processed)
			if processed or U.mode ~= "Eggs" then
				return
			end
			local k = input.KeyCode
			if k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX then
				U.cue("tap")
				triggerPrimary()
			elseif k == Enum.KeyCode.R or k == Enum.KeyCode.ButtonR1 then
				U.cue("tap")
				cycleEgg(1)
			elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonL1 then
				U.cue("tap")
				cycleEgg(-1)
			end
		end)
		root.Destroying:Once(function()
			keyConn:Disconnect()
			spinConn:Disconnect()
		end)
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
			L(empty, "Walk to an Egg stand in the yard to hatch your first companion.", 40, 138, 520, 44, 15, U.textSecondary)
			B(empty, "OK", 210, 196, 180, 48, U.blue, U.close, { font = U.fonts.display, textSize = 18 })
			return
		end
		pager(#d.pets + #companions)
		local equippedCount = 0
		local equippedBonus = 0
		local allBonuses = {}
		for _, pet in d.pets do
			local bVal = C.bonus[pet.kind] or 0
			table.insert(allBonuses, bVal)
			if pet.on then
				equippedCount += 1
				equippedBonus += bVal
			end
		end
		table.sort(allBonuses, function(x, y)
			return x > y
		end)
		local bestSum = 0
		for i = 1, math.min(C.slots, #allBonuses) do
			bestSum += allBonuses[i]
		end
		local hasBetterPet = bestSum > equippedBonus
		for _, egg in companions do
			equippedBonus += C.bonus[egg.kind] or 0
		end

		local companion = companions[page - #d.pets]
		if companion then
			local cStage = U.viewport(p, A.pet(nil, companion.kind), 16, yTop, 236, 246, companion.color)
			local cBadge = U.pill(cStage, 10, 10, 96, 24, "D1FAE5", "047857")
			cBadge.ZIndex = 3
			L(cBadge, "BONUS ON", 6, 1, 84, 22, 11, "047857").Font = U.fonts.display
			local card = U.card(p, 266, yTop, 350, 304, {
				bg = U.cardBg,
				stroke = companion.color,
				strokeWidth = 2,
				radius = 14,
				cardArt = true,
			})
			rarityPill(card, 18, 16, "PASS  ·  +" .. C.bonus[companion.kind] .. "% IQ", companion.color, 212)
			local eqPill = U.pill(card, 236, 16, 98, 28, U.cardAlt, U.borderSubtle)
			L(eqPill, equippedCount .. "/" .. C.slots .. " · +" .. equippedBonus .. "%", 4, 2, 90, 24, 11, U.ink).Font = U.fonts.display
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
		local petStage = U.viewport(p, A.pet(nil, v.kind), 16, yTop, 236, 246, tierHex)
		if v.on then
			local eChip = U.pill(petStage, 10, 10, 90, 24, "D1FAE5", "047857")
			eChip.ZIndex = 3
			L(eChip, "EQUIPPED", 6, 1, 78, 22, 11, "047857").Font = U.fonts.display
		end
		if v.lock then
			local lChip = U.pill(petStage, 150, 10, 76, 24, "FEF3C7", "B45309")
			lChip.ZIndex = 3
			L(lChip, "LOCKED", 6, 1, 64, 22, 11, "B45309").Font = U.fonts.display
		end

		local card = U.card(p, 266, yTop, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		rarityPill(card, 18, 14, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[v.kind] .. "% IQ", tierHex, 212)
		local eqPill = U.pill(card, 236, 14, 98, 28, U.cardAlt, U.borderSubtle)
		L(eqPill, equippedCount .. "/" .. C.slots .. " · +" .. equippedBonus .. "%", 4, 2, 90, 24, 11, U.ink).Font = U.fonts.display
		L(card, C.pets[v.kind] .. "  #" .. v.id, 18, 50, 314, 34, 21, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display

		U.focus(B(card, if v.on then "Unequip" else "Equip", 18, 98, 152, 50, if v.on then U.slate else U.green, function()
			send("Toggle", v.id)
		end, { quiet = v.on }))
		B(card, if v.lock then "Unlock" else "Lock", 180, 98, 152, 50, if v.lock then U.gold else U.slate, function()
			send("Lock", v.id)
		end, { quiet = not v.lock })
		local bestBtn = B(card, if hasBetterPet then "⚡ Equip Best 3" else "Equip Best 3", 18, 162, 314, 54, U.purple, function()
			send("Best")
		end, { font = U.fonts.display, textSize = 18 })
		if hasBetterPet then
			U.setPulse(bestBtn, true)
		end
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
	elseif name == "Skins" then
		pager(#C.skins)
		local skin = C.skins[page]
		local owned = d.owned[page] == true or page == 1
		local equipped = d.skin == page
		local nextSk = C.nextSkin(d)
		local isNext = page == nextSk
		local tierIdx = math.clamp(math.ceil(page / 3), 1, #colors)
		local accentHex = if equipped then U.green elseif owned then U.blue else colors[tierIdx]

		local previewModel = A.copy("Portrait" .. page)
		for _,piece in previewModel:GetChildren() do
			if piece:GetAttribute("RewardPreview") then piece:Destroy() end
		end
		local stage = U.viewport(p, previewModel, 16, yTop, 236, 246, accentHex)
		if page>1 then
			local icon=U.viewport(stage,A.copy("Relic"..page),151,161,77,77,accentHex)
			icon.ZIndex=4
		end
		if equipped then
			local eChip = U.pill(stage, 10, 10, 92, 24, "D1FAE5", "047857")
			eChip.ZIndex = 3
			L(eChip, "EQUIPPED", 6, 1, 80, 22, 11, "047857").Font = U.fonts.display
		elseif owned then
			local oChip = U.pill(stage, 10, 10, 78, 24, "DBEAFE", "1D4ED8")
			oChip.ZIndex = 3
			L(oChip, "OWNED", 6, 1, 66, 22, 11, "1D4ED8").Font = U.fonts.display
		elseif isNext and d.wins >= skin[2] then
			local rChip = U.pill(stage, 10, 10, 82, 24, "FCE7F3", "BE185D")
			rChip.ZIndex = 3
			L(rChip, "READY!", 6, 1, 70, 22, 11, "BE185D").Font = U.fonts.display
		end

		local card = U.card(p, 266, yTop, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		rarityPill(card, 18, 14, "SCHOLAR #" .. page .. "  ·  ×" .. skin[3] .. " IQ", U.pink, 314)
		L(card, skin[1], 18, 50, 314, 36, 23, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display

		if owned then
			L(
				card,
				if equipped then (if page==1 then "Your original Roblox avatar." else "Accessory equipped on your avatar.") else "Unlocked in your wardrobe.",
				18,
				92,
				314,
				26,
				14,
				if equipped then "059669" else U.textSecondary,
				Enum.TextXAlignment.Left
			)
		elseif isNext then
			L(
				card,
				"Unlock: " .. C.f(d.wins) .. " / " .. C.f(skin[2]) .. " Wins",
				18,
				92,
				314,
				24,
				15,
				if d.wins >= skin[2] then "059669" else U.ink,
				Enum.TextXAlignment.Left
			).Font = U.fonts.display
			U.progress(card, 18, 122, 314, 10, if d.wins >= skin[2] then U.green else U.pink, math.clamp(d.wins / math.max(1, skin[2]), 0, 1))
		else
			L(
				card,
				"Locked (" .. C.f(skin[2]) .. " Wins)  ·  Unlock #" .. nextSk .. " first",
				18,
				92,
				314,
				38,
				14,
				"B45309",
				Enum.TextXAlignment.Left
			)
		end

		local map = workspace:FindFirstChild("Map")
		local stand = map and map:FindFirstChild("Look" .. page)
		local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local nearStand = stand ~= nil and hrp ~= nil and C.atStand((hrp.Position - stand.Position).Magnitude)

		L(
			card,
			if equipped
				then "Active bonus: ×" .. skin[3] .. " base IQ per tap."
				elseif nearStand then "Standing right by Stand #" .. page .. "!"
				else "Stand #" .. page .. " in the Campus Yard displays this accessory.",
			18,
			150,
			314,
			54,
			14,
			U.textSecondary,
			Enum.TextXAlignment.Left
		)

		local ctaText, ctaHex, ctaQuiet, ctaFn
		if equipped then
			ctaText, ctaHex, ctaQuiet = "Equipped ✓", U.slate, true
		elseif nearStand and (owned or (isNext and d.wins >= skin[2])) then
			ctaText = if owned then "Equip Accessory" else "Unlock  ·  " .. C.f(skin[2]) .. " Wins"
			ctaHex, ctaQuiet = U.green, false
			ctaFn = function()
				send("Skin", page)
			end
		elseif nearStand and isNext then
			ctaText, ctaHex, ctaQuiet = "Need " .. C.f(skin[2] - d.wins) .. " more Wins", U.slate, true
		elseif page > nextSk and not owned then
			ctaText, ctaHex, ctaQuiet = "Find Stand #" .. nextSk .. " First", U.blue, false
			ctaFn = function()
				Players.LocalPlayer:SetAttribute("GuideStand", nextSk)
				U.close()
				U.toast("Follow the arrow to Stand #" .. nextSk .. "!", U.pink)
			end
		else
			ctaText = if owned then "Guide to Stand #" .. page else "Walk to Stand #" .. page
			ctaHex, ctaQuiet = U.pink, false
			ctaFn = function()
				Players.LocalPlayer:SetAttribute("GuideStand", page)
				U.close()
				U.toast("Follow the arrow to Stand #" .. page .. "!", U.pink)
			end
		end
		local skinBtn = B(card, ctaText, 18, 224, 314, 58, ctaHex, ctaFn, {
			font = U.fonts.display,
			textSize = 18,
			quiet = ctaQuiet,
		})
		U.focus(skinBtn)
		if not ctaQuiet and ctaHex == U.green then
			U.setPulse(skinBtn, true)
		end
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
		local rebCta = B(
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
		)
		U.focus(rebCta)
		if readyRebirth then
			U.setPulse(rebCta, true)
		end
	elseif name == "Settings" then
		local keys = { "Music", "Sound", "Reduced", "Shake", "Hide" }
		local labels = { "Music", "Sound FX", "Reduced FX", "Screen shake", "Hide others' pets" }
		local setIcons = {
			Music = { glyph = "♪" },
			Sound = { glyph = "♫" },
			Reduced = { icon = "gear" },
			Shake = { icon = "sparkles" },
			Hide = { icon = "paw" },
		}
		for i, k in keys do
			local v = d.settings[k]
			local colIdx = (i - 1) % 2
			local rowIdx = math.floor((i - 1) / 2)
			local x = 16 + colIdx * 304
			local y = yTop + rowIdx * 70
			local status = if type(v) == "number" then v * 25 .. "%" elseif v then "ON" else "OFF"
			local isOn = if type(v) == "number" then v > 0 else v
			local btnColor = if type(v) == "number" then (if isOn then U.blue else U.slate) elseif isOn then U.green else U.slate
			local ico = setIcons[k] or {}
			B(p, labels[i] .. "  ·  " .. status, x, y, 296, 56, btnColor, function()
				send("Setting", i)
			end, {
				textSize = 16,
				quiet = not isOn,
				icon = ico.icon,
				glyph = ico.glyph,
				iconSize = 24,
			})
		end
		B(p, "Replay Intro", 320, yTop + 140, 296, 56, U.purple, replay, {
			font = U.fonts.display,
			textSize = 18,
			icon = "book",
			iconSize = 24,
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
		local claimBtn = B(streakCard, if alreadyClaimed then "Claimed" else "Claim!", 422, 8, 168, 46, if alreadyClaimed then U.slate else U.gold, function()
			send("Daily")
		end, { font = U.fonts.display, textSize = 18, quiet = alreadyClaimed })
		if not alreadyClaimed then
			U.setPulse(claimBtn, true)
		end

		local questIcons = { "brain", "book", "trophy", "egg", "gift" }
		for i, v in C.quests do
			local y = yTop + 76 + (i - 1) * 52
			local row = U.card(p, 16, y, 600, 44, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.2, radius = 11 })
			local prog = math.min(d.progress[i], v[2])
			U.icon(row, questIcons[i] or "gift", 10, 8, 28, 28, 18, U.blue)
			L(row, v[1] .. "  (" .. C.f(prog) .. "/" .. v[2] .. ")", 44, 4, 382, 20, 14, U.ink, Enum.TextXAlignment.Left)
			U.progress(row, 44, 28, 382, 8, if prog >= v[2] then U.green else U.blue, math.min(1, prog / math.max(1, v[2])))

			local done = d.claimed[tostring(i)]
			local ready = prog >= v[2]
			local qColor = if done then U.slate elseif ready then U.green else U.cardAlt
			local qBtn = B(row, if done then "Done" else "+" .. v[3] .. " Wins", 438, 4, 154, 36, qColor, function()
				send("Quest", i)
			end, { radius = 9, textSize = 14, quiet = done or not ready, lip = if ready then 4 else 2 })
			if ready and not done then
				U.setPulse(qBtn, true)
			end
		end
	elseif name == "Honors" then
		local unlockedCount = 0
		for i in C.badges do
			if d.badges[tostring(i)] then
				unlockedCount += 1
			end
		end
		local rankName = Players.LocalPlayer:GetAttribute("Rank") or "Student"
		local cardStrip = U.card(p, 16, 68, 600, 56, { bg = U.cardBg, stroke = U.blue, strokeWidth = 1.6, radius = 12, cardArt = true })
		L(cardStrip, "REPORT CARD", 16, 6, 160, 16, 11, U.textMuted, Enum.TextXAlignment.Left).Font = U.fonts.body
		L(cardStrip, rankName, 16, 23, 210, 26, 18, U.blue, Enum.TextXAlignment.Left).Font = U.fonts.display
		L(cardStrip, "BEST BOARD", 240, 6, 120, 16, 11, U.textMuted).Font = U.fonts.body
		L(cardStrip, (d.best or 0) .. " / " .. #C.boards, 240, 23, 120, 26, 18, U.ink).Font = U.fonts.display
		L(cardStrip, "CORRECT", 374, 6, 100, 16, 11, U.textMuted).Font = U.fonts.body
		L(cardStrip, C.f(d.correct or 0), 374, 23, 100, 26, 18, "059669").Font = U.fonts.display
		L(cardStrip, "BADGES", 488, 6, 98, 16, 11, U.textMuted).Font = U.fonts.body
		L(cardStrip, unlockedCount .. " / " .. #C.badges, 488, 23, 98, 26, 18, "B45309").Font = U.fonts.display

		for i, v in C.badges do
			local unlocked = d.badges[tostring(i)]
			local row = U.card(p, 16, 132 + (i - 1) * 34, 600, 30, {
				bg = if unlocked then "FEF3C7" else U.cardBg,
				stroke = if unlocked then "F59E0B" else U.borderSubtle,
				strokeWidth = if unlocked then 1.6 else 1.2,
				radius = 9,
			})
			U.icon(row, if unlocked then "trophy" else "sparkles", 8, 3, 24, 24, 15, if unlocked then U.gold else U.textMuted)
			L(row, v, 38, 2, 464, 26, 14, if unlocked then "92400E" else U.textSecondary, Enum.TextXAlignment.Left)
			L(row, if unlocked then "UNLOCKED" else "LOCKED", 508, 3, 82, 24, 11, if unlocked then "059669" else U.textMuted, Enum.TextXAlignment.Right)
		end
		local rankCard = U.card(p, 16, 374, 600, 42, { bg = U.cardAlt, stroke = U.blue, strokeWidth = 1.6, radius = 11 })
		L(rankCard, "🎓 Peak IQ: " .. C.f(d.peak or d.iq) .. "  ·  Rebirths: " .. d.r, 14, 7, 572, 28, 16, U.blue).Font = U.fonts.display
	end
end

function M.hatch(id, d, send, replay)
	local eggIdx = math.clamp(math.ceil(id / 5), 1, #C.eggs)
	local p = U.open("Reveal", "Hatching Egg")
	local v = U.viewport(p, A.copy("Egg" .. eggIdx), 192, 80, 248, 224, U.gold)
	local skip = U.isReduced()
	local skipBtn = B(p, "Skip  »", 232, 322, 168, 44, U.blue, function()
		skip = true
	end, { font = U.fonts.display, textSize = 17 })
	U.focus(skipBtn)

	task.spawn(function()
		for i = 1, 10 do
			if skip then
				break
			end
			if not v.Parent then
				return
			end
			if i == 1 then
				U.cue("tap")
			end
			if i == 5 then
				U.cue("launch")
			end
			task.wait(0.115)
		end
		if not v.Parent then
			return
		end
		v:Destroy()
		U.cue("hatch")

		local tier = (id - 1) % 5 + 1
		local revealPanel = U.open("Reveal", C.rarity[tier] .. "  ·  " .. C.pets[id], nil, { accent = colors[tier] })
		local petStage = U.viewport(revealPanel, A.pet(nil, id), 206, 70, 220, 198, colors[tier])
		if not U.isReduced() then
			local pop = petStage:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", petStage)
			pop.Scale = 0.5
			U.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end

		local targetPet, petPage
		local myBonus = C.bonus[id] or 0
		local otherEqCount, minOtherBonus = 0, math.huge
		if d and d.pets then
			for idx, pet in d.pets do
				if pet.kind == id and (not targetPet or pet.id > targetPet.id) then
					targetPet = pet
					petPage = idx
				end
			end
			for _, pet in d.pets do
				if pet.on and (not targetPet or pet.id ~= targetPet.id) then
					otherEqCount += 1
					minOtherBonus = math.min(minOtherBonus, C.bonus[pet.kind] or 0)
				end
			end
		end
		if targetPet ~= nil and (otherEqCount < C.slots or myBonus > minOtherBonus) then
			local bestChip = U.pill(petStage, 48, 8, 124, 24, "FEF3C7", "F59E0B")
			bestChip.ZIndex = 4
			L(bestChip, "★ NEW BEST!", 6, 1, 112, 22, 11, "B45309").Font = U.fonts.display
		end

		rarityPill(revealPanel, 204, 278, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[id] .. "% IQ", colors[tier])
		L(revealPanel, "Added to your Pets inventory!", 44, 314, 544, 30, 17, U.textSecondary)

		if d and send then
			local eggSpec = C.eggs[eggIdx]
			local canAgain = eggSpec ~= nil and d.wins >= eggSpec[2]
			local againBtn = B(
				revealPanel,
				"Hatch Again  ·  " .. C.f(eggSpec[2]) .. " Wins",
				46,
				354,
				260,
				52,
				if canAgain then U.gold else U.slate,
				function()
					if canAgain then
						send("Hatch", eggIdx)
					else
						U.toast("Need " .. C.f(eggSpec[2]) .. " Wins", U.red)
					end
				end,
				{ font = U.fonts.display, textSize = 16, quiet = not canAgain }
			)
			if canAgain then
				U.setPulse(againBtn, true)
			end

			local canEquip = targetPet ~= nil and not targetPet.on
			local eqBtn = B(
				revealPanel,
				if canEquip then "Equip Pet" else "Done",
				326,
				354,
				260,
				52,
				if canEquip then U.green else U.blue,
				function()
					if canEquip then
						send("Toggle", targetPet.id)
					else
						U.close()
					end
				end,
				{ font = U.fonts.display, textSize = 17 }
			)
			U.focus(eqBtn)
			if canEquip then
				U.setPulse(eqBtn, true)
			end
		end

		U.burst(10 + tier * 5)
		U.sound(1.9)
	end)
end

return M
