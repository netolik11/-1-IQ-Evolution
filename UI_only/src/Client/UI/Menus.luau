local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local U = require(script.Parent.UI)
local A = require(ReplicatedStorage.Shared.Assets.Art)
local C = require(ReplicatedStorage.Shared.Config)

local col = Color3.fromHex
local L, B = U.label, U.button
local D = UDim2.fromOffset
local colors = U.rarity
local TIER_GLOW = { "FFFFFF", "22C55E", "0EA5E9", "A855F7", "FACC15", "F43F5E" }
local TIER_CORE = { "F8FAFC", "86EFAC", "7DD3FC", "E9D5FF", "FEF08A", "FDA4AF" }

local M = {}
local page = 1
local petsView = "Inventory"
local indexWorldFilter = "All"
local autoHatchToken = 0
local autoHatchEgg = nil
local autoBtnRef = nil
local mythConfirmUntil = 0
local mythConfirmEgg = nil
local latestD = nil

function M.isAutoHatching()
	return autoHatchEgg ~= nil
end

function M.stopAutoHatch(silent)
	if autoHatchEgg ~= nil then
		autoHatchToken += 1
		autoHatchEgg = nil
		if not silent and autoBtnRef and autoBtnRef.Parent then
			U.setCaption(autoBtnRef, "Auto-Hatch")
			U.setButtonColor(autoBtnRef, U.blue)
		end
	end
end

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
	local function setAngle(a, zoom, liftY)
		local z = zoom or 1
		local ly = liftY or 0
		local target = center - Vector3.new(0, ly, 0)
		local look = CFrame.lookAt(
			center + Vector3.new(math.sin(a) * horizDist * z, vertOffset * z + ly * 0.4, math.cos(a) * horizDist * z),
			target
		)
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

local refreshRebirth
function M.refreshRebirth(d)
	if refreshRebirth then refreshRebirth(d) end
end

function M.show(name, d, send, replay, keep, selection)
	refreshRebirth = nil
	latestD = d
	if not keep then
		petsView = if name == "Index" then "Index" else "Inventory"
		indexWorldFilter = "All"
		if selection ~= nil then
			page = selection
		else
			page = 1
		end
	end
	if name == "Index" then
		name = "Pets"
	end
	if name ~= "Eggs" or (not keep and autoHatchEgg ~= nil and selection ~= nil and autoHatchEgg ~= selection) then
		M.stopAutoHatch(true)
	end

	local prevSelKey = nil
	if keep then
		pcall(function()
			local sel = GuiService and GuiService.SelectedObject
			if sel and U.modalGui and U.modalGui:IsAncestorOf(sel) then
				prevSelKey = sel:GetAttribute("FocusKey") or sel.Name
			end
		end)
	end

	local showWins = name == "Eggs" or name == "Pets" or name == "Shop"
	local sheetTitle = if name == "Honors" then "Stats & Badges" else name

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

	local function renderContent()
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
	elseif name == "Training" then
		local zone = C.zones[page]
		local card = U.card(p, 16, yTop, 588, 300, { bg = U.cardBg, stroke = U.purple, radius = 16 })
		L(card, zone[1], 20, 20, 548, 46, 28, U.purple).Font = U.fonts.display
		L(card, "×" .. zone[3] .. " IQ", 20, 73, 548, 60, 42, U.ink).Font = U.fonts.display
		L(card, "Automatic study once per second. Tap for extra IQ and level progress. This pass unlocks this zone only.", 50, 142, 488, 72, 17, U.textSecondary)
		local footer = U.frame(card, 119, 0, 350, 296, U.cardBg, 0)
		footer.BackgroundTransparency = 1
		passButton(footer, d, zone[6], page, send)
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
		if egg then egg = C.passPet(d,egg) end
		local stdEgg = if not egg then C.eggs[page] else nil
		local isPass = egg ~= nil
		local eggTitleText = if isPass then egg.name .. " Egg" else stdEgg[1] .. " Egg"
		local costText = if isPass
			then (if C.has(d, egg.key) then "OWNED" elseif C.passPrices and C.passPrices[egg.key] then C.passPrices[egg.key] .. " R$" else "PASS")
			else C.f(stdEgg[2])
		local canAfford = if isPass then C.has(d, egg.key) else d.wins >= stdEgg[2]

		-- Showcase Title & Trophy Cost Header above Dark Stud Grid on white modal background
		local titleLbl = L(root, eggTitleText, 18, 62, 238, 30, 22, U.ink, Enum.TextXAlignment.Left)
		titleLbl.Font = U.fonts.display
		titleLbl.ZIndex = 4

		local inspectHint = L(root, if isPass then "Guaranteed bonus pet!" else "Tap pet for +IQ stats", 260, 67, 160, 20, 12, U.textMuted, Enum.TextXAlignment.Center)
		inspectHint.Font = U.fonts.body
		inspectHint.ZIndex = 4

		local costRow = Instance.new("Frame")
		costRow.BackgroundTransparency = 1
		costRow.Position = D(422, 62)
		costRow.Size = D(192, 30)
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

		-- Light-Gray Stud-Grid Showcase Inside Crisp White Academy Modal (locked to this stand's egg)
		local gridBox = U.frame(root, 18, 88, 596, 224, "E2E8F0", 14)
		gridBox.BackgroundTransparency = 0
		gridBox.ClipsDescendants = true
		gridBox.ZIndex = 2
		U.stroke(gridBox, "94A3B8", 2.2, 0)
		local innerRim = U.frame(gridBox, 2, 2, 592, 220, "FFFFFF", 12)
		innerRim.BackgroundTransparency = 1
		innerRim.ZIndex = 3
		U.stroke(innerRim, "FFFFFF", 1.2, 0.35)
		U.studGrid(gridBox, 8, 4, 0.44, 0.84)

		-- Interactive Hover / Tap Pet Inspection Card (placed beside tile, non-blocking, smooth pop)
		local tip = U.card(root, 0, 0, 164, 114, { bg = "FFFFFF", stroke = "0F172A", strokeWidth = 2.4, radius = 14 })
		tip.Visible = false
		tip.Active = false
		tip.ZIndex = 20
		local tipScale = Instance.new("UIScale", tip)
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

		local hoveredIdx, pinnedPet = nil, nil
		local hoverStates = {}
		local passSpinner = nil

		local function showPetTip(cardX, cardY, petId, rarityName, glowHex, chanceText)
			local ownedCount = 0
			for _, pItem in d.pets do
				if pItem.kind == petId and pItem.university == (d.university == true) then
					ownedCount += 1
				end
			end
			tipName.Text = C.pets[petId] or "Pet"
			tipTier.Text = rarityName
			tipTier.TextColor3 = col(glowHex)
			tipPower.Text = "+" .. (C.bonus[petId] or 0) .. "% IQ"
			tipMeta.Text = if ownedCount > 0 then ("In Pets: " .. ownedCount .. "  ·  " .. chanceText) else (chanceText .. "  ·  " .. eggTitleText)

			local tx = cardX + 180
			if tx + 164 > 616 then
				tx = cardX - 170
			end
			local ty = math.clamp(cardY + 4, 88, 312 - 116)
			local wasVisible = tip.Visible
			tip.Position = D(tx, ty)
			tip.Visible = true
			if not wasVisible and not U.isReduced() then
				tipScale.Scale = 0.88
				U.tween(tipScale, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
			else
				tipScale.Scale = 1
			end
		end

		local spinConn = RunService.RenderStepped:Connect(function(rawDt)
			if U.isReduced() then
				return
			end
			local dt = math.min(rawDt, 0.05)
			if passSpinner then
				passSpinner.spin += dt * 1.35
				passSpinner.setAng(passSpinner.baseAng + passSpinner.spin, 1, 0.03 * math.sin(passSpinner.spin * 2))
				return
			end
			local kIn = 1 - math.exp(-14 * dt)
			local kBack = math.exp(-10 * dt)
			local activeIdx = hoveredIdx or pinnedPet
			for _, st in hoverStates do
				local targetW = if activeIdx == st.idx then 1 else 0
				if targetW == 1 or st.w > 0.002 or math.abs(st.spin) > 0.002 or st.dirty then
					st.w += (targetW - st.w) * kIn
					if targetW == 1 then
						st.spin = (st.spin + dt * 1.85 * st.w) % (math.pi * 2)
					else
						local wrapped = ((st.spin + math.pi) % (math.pi * 2)) - math.pi
						st.spin = wrapped * kBack
					end
					if targetW == 0 and st.w <= 0.002 and math.abs(st.spin) <= 0.002 then
						st.w = 0
						st.spin = 0
						st.dirty = false
						st.bgScale.Scale = 1
						st.setAng(st.baseAng, 1, 0)
					else
						st.dirty = true
						st.bgScale.Scale = 1 + 0.12 * st.w
						local bob = 0.05 * math.sin(st.spin * 2) * st.w
						st.setAng(st.baseAng + st.spin, 1 - 0.12 * st.w, bob)
					end
				end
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
			tile.Position = D(22, 8)
			tile.Size = D(232, 208)
			tile.ZIndex = 4
			tile.Parent = gridBox

			raritySplatter(tile, egg.color, "FFFFFF", 3, true)
			softLabel(tile, "EXCLUSIVE PASS", 6, 4, 210, 20, 14, egg.color, Enum.TextXAlignment.Left, 6)

			softGroundShadow(tile, 0.50, 0.78, 0.46, 0.12, 4)
			local _, setAng, baseAng = makeStaticViewport(tile, A.pet(nil, egg.kind, egg.university), 24, 18, 174, 160, 5, { shadow = false })
			passSpinner = { setAng = setAng, baseAng = baseAng, spin = 0 }

			softLabel(tile, "100%", 118, 176, 102, 28, 22, "FFFFFF", Enum.TextXAlignment.Right, 6)

			local infoBox = U.card(gridBox, 274, 12, 300, 200, { bg = "FFFFFF", stroke = egg.color, strokeWidth = 2.2, radius = 14 })
			infoBox.BackgroundTransparency = 0.04
			infoBox.ZIndex = 4
			rarityPill(infoBox, 16, 12, "PASS BONUS SLOT", egg.color, 268)
			local pName = L(infoBox, C.petName(egg), 16, 48, 268, 34, 22, U.ink, Enum.TextXAlignment.Left)
			pName.Font = U.fonts.display
			pName.ZIndex = 5
			local pMult = L(infoBox, "+" .. C.petBonus(egg) .. "% IQ  ·  Always On", 16, 86, 268, 24, 15, "D97706", Enum.TextXAlignment.Left)
			pMult.Font = U.fonts.display
			pMult.ZIndex = 5
			local pDesc = L(
				infoBox,
				"Guaranteed companion. Equipped permanently in its own bonus slot while you own this pass.",
				16,
				116,
				268,
				74,
				13,
				U.textSecondary,
				Enum.TextXAlignment.Left
			)
			pDesc.ZIndex = 5
		else
			-- 3 x 2 Grid of Pet Tiles with Paint-Splatter Aura & Drop Chances
			local coords = {
				{ 18, 6 },
				{ 211, 6 },
				{ 404, 6 },
				{ 18, 114 },
				{ 211, 114 },
				{ 404, 114 },
			}
			for i, w in C.odds do
				local id = (page - 1) * #C.odds + i
				local xy = coords[i]
				local tile = Instance.new("Frame")
				tile.Name = "PetTile" .. i
				tile.BackgroundTransparency = 1
				tile.Position = D(xy[1], xy[2])
				tile.Size = D(174, 102)
				tile.ZIndex = 4
				tile.Parent = gridBox

				local bgLayer = Instance.new("Frame")
				bgLayer.BackgroundTransparency = 1
				bgLayer.Size = UDim2.fromScale(1, 1)
				bgLayer.ZIndex = 3
				bgLayer.Parent = tile
				local tScale = Instance.new("UIScale", bgLayer)

				raritySplatter(bgLayer, TIER_GLOW[i], TIER_CORE[i], 3, true)
				softGroundShadow(bgLayer, 0.50, 0.78, 0.44, 0.13, 4)

				-- Fixed-size ViewportFrame avoids GPU buffer reallocation on 60 FPS hover!
				local _, setAng, baseAng = makeStaticViewport(tile, A.pet(nil, id), 32, 8, 110, 82, 5, { shadow = false })

				softLabel(tile, C.rarity[i], 6, 0, 140, 20, 13, TIER_GLOW[i], Enum.TextXAlignment.Left, 6)
				softLabel(tile, w .. "%", 76, 74, 92, 26, 20, "FFFFFF", Enum.TextXAlignment.Right, 6)

				table.insert(hoverStates, {
					idx = i,
					bgScale = tScale,
					setAng = setAng,
					baseAng = baseAng,
					w = 0,
					spin = 0,
					dirty = false,
				})

				local hit = Instance.new("TextButton")
				hit.Size = UDim2.fromScale(1, 1)
				hit.BackgroundTransparency = 1
				hit.Text = ""
				hit.ZIndex = 9
				hit.Parent = tile

				local absX, absY = 18 + xy[1], 88 + xy[2]
				hit.MouseEnter:Connect(function()
					hoveredIdx = i
					showPetTip(absX, absY, id, C.rarity[i], TIER_GLOW[i], w .. "%")
				end)
				hit.MouseLeave:Connect(function()
					if hoveredIdx == i then
						hoveredIdx = nil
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

		-- Bottom Arcade Stud Keycap Action Bar + Auto-Delete Rarity Filter
		local isPad = U.usesGamepad()
		local primaryBtn, triggerPrimary
		if isPass then
			local _, _, owned, pCap, pHex = resolvePassState(d, egg.key)
			primaryBtn = arcadeKeyButton(
				root,
				156,
				358,
				320,
				58,
				pHex,
				if isPad then "X" else "E",
				pCap,
				nil,
				{ textSize = 17, quiet = pHex == "64748B" }
			)
			primaryBtn:SetAttribute("FocusKey", "HatchPrimary")
			triggerPrimary = wirePassButton(primaryBtn, d, egg.key, page - #C.eggs + 1, send, U.gold, function(robux)
				return "Buy · " .. robux .. " R$"
			end)
			if owned then
				U.setPulse(primaryBtn, false)
			end
			U.focus(primaryBtn)
		else
			local delLbl = L(root, "Auto-Del:", 18, 322, 72, 24, 13, U.textSecondary, Enum.TextXAlignment.Left)
			delLbl.Font = U.fonts.display
			delLbl.ZIndex = 4
			local shortRarity = { "Com", "Unc", "Rare", "Epic", "Leg", "Mythic" }
			for rIdx = 1, #C.rarity do
				local activeDel = d.autoDelete ~= nil and d.autoDelete[tostring(rIdx)] == true
				local isConfirm = rIdx == 6 and not activeDel and mythConfirmEgg == page and os.clock() < mythConfirmUntil
				local cap = if isConfirm then "Confirm?" elseif activeDel then ("✕ " .. shortRarity[rIdx]) else shortRarity[rIdx]
				local pillColor = if isConfirm then U.red elseif activeDel then (colors[rIdx] or U.red) else U.cardAlt
				local fBtn = B(root, cap, 94 + (rIdx - 1) * 87, 318, 83, 30, pillColor, function()
					if rIdx == 6 and not activeDel and not (mythConfirmEgg == page and os.clock() < mythConfirmUntil) then
						mythConfirmEgg = page
						mythConfirmUntil = os.clock() + 3.5
						U.toast("Tap Mythic again to confirm Auto-Delete", U.red)
						redraw()
						return
					end
					mythConfirmEgg = nil
					mythConfirmUntil = 0
					send("AutoDelete", rIdx)
				end, {
					font = U.fonts.display,
					textSize = 11,
					radius = 9,
					lip = 3,
					quiet = not activeDel and not isConfirm,
				})
				fBtn.Name = "AutoDelete_" .. rIdx
				fBtn:SetAttribute("FocusKey", "AutoDelete_" .. rIdx)
				fBtn.ZIndex = 4
			end

			local readyCount = math.floor(d.wins / math.max(1, stdEgg[2]))
			local hatchHex = if readyCount > 0 then "22C55E" else "64748B"
			local hatchText = if readyCount > 0 then "Hatch  ·  " .. C.f(stdEgg[2]) else "Need " .. C.f(stdEgg[2]) .. " Wins"
			triggerPrimary = function()
				send("Hatch", page)
			end
			primaryBtn = arcadeKeyButton(root, 18, 358, 320, 58, hatchHex, if isPad then "X" else "E", hatchText, triggerPrimary, {
				textSize = 17,
				quiet = readyCount == 0,
			})
			primaryBtn:SetAttribute("FocusKey", "HatchPrimary")
			if readyCount > 0 and autoHatchEgg ~= page then
				U.setPulse(primaryBtn, true)
			end

			local isAuto = autoHatchEgg == page
			local autoBtn = B(
				root,
				if isAuto then "Stop Auto" else "Auto-Hatch",
				350,
				358,
				264,
				58,
				if isAuto then U.red else U.blue,
				function()
					if autoHatchEgg == page then
						M.stopAutoHatch()
						return
					end
					if #(d.pets or {}) >= C.capacity then
						U.toast("Pet inventory full", U.red)
						return
					end
					if (d.wins or 0) < stdEgg[2] then
						U.toast("Need " .. C.f(stdEgg[2]) .. " Wins", U.red)
						return
					end
					autoHatchToken += 1
					local token = autoHatchToken
					local targetEgg = page
					autoHatchEgg = targetEgg
					U.setCaption(autoBtnRef, "Stop Auto")
					U.setButtonColor(autoBtnRef, U.red)
					task.spawn(function()
						while autoHatchToken == token and autoHatchEgg == targetEgg do
							local curD = latestD
							local curSpec = curD and C.eggs[targetEgg]
							if not curD or not curSpec or curD.wins < curSpec[2] or #(curD.pets or {}) >= C.capacity or U.mode ~= "Eggs" then
								M.stopAutoHatch()
								break
							end
							send("Hatch", targetEgg)
							task.wait(C.hatchCooldown + 0.08)
						end
					end)
				end,
				{
					font = U.fonts.display,
					textSize = 17,
					radius = 12,
					lip = 6,
				}
			)
			autoBtn.Name = "AutoHatchBtn"
			autoBtn:SetAttribute("FocusKey", "AutoHatchBtn")
			autoBtn.ZIndex = 4
			autoBtnRef = autoBtn
			primaryBtn.NextSelectionRight = autoBtn
			autoBtn.NextSelectionLeft = primaryBtn
			U.focus(if isAuto then autoBtn else primaryBtn)
		end

		local keyConn = UserInputService.InputBegan:Connect(function(input, processed)
			if processed or U.mode ~= "Eggs" then
				return
			end
			local k = input.KeyCode
			if k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonX then
				U.cue("tap")
				triggerPrimary()
			end
		end)
		root.Destroying:Once(function()
			keyConn:Disconnect()
			spinConn:Disconnect()
		end)
	elseif name == "Pets" then
		local sDisc, uDisc, totalDisc, maxDisc, schoolMax, uniMax = C.indexCounts(d)
		local invBtn = B(
			p,
			"Inventory (" .. #(d.pets or {}) .. " / " .. C.capacity .. ")",
			16,
			64,
			296,
			30,
			if petsView == "Inventory" then U.blue else (U.cardAlt or "EAF1FF"),
			function()
				if petsView ~= "Inventory" then
					petsView = "Inventory"
					redraw()
				end
			end,
			{ font = U.fonts.display, textSize = 13, quiet = petsView ~= "Inventory", lip = 3, radius = 9 }
		)
		invBtn:SetAttribute("FocusKey", "PetsTab_Inventory")
		local idxBtn = B(
			p,
			"Index (" .. totalDisc .. " / " .. maxDisc .. ")",
			320,
			64,
			296,
			30,
			if petsView == "Index" then U.purple else (U.cardAlt or "EAF1FF"),
			function()
				if petsView ~= "Index" then
					petsView = "Index"
					redraw()
				end
			end,
			{ font = U.fonts.display, textSize = 13, quiet = petsView ~= "Index", lip = 3, radius = 9 }
		)
		idxBtn:SetAttribute("FocusKey", "PetsTab_Index")

		if petsView == "Index" then
			local filters = {
				{ id = "All", text = "All (" .. totalDisc .. "/" .. maxDisc .. ")", x = 16, w = 188, colHex = U.blue },
				{ id = "School", text = "School (" .. sDisc .. "/" .. schoolMax .. ")", x = 212, w = 196, colHex = U.green },
				{ id = "University", text = "University (" .. uDisc .. "/" .. uniMax .. ")", x = 416, w = 200, colHex = U.purple },
			}
			for _, fSpec in filters do
				local selF = indexWorldFilter == fSpec.id
				local fb = B(
					p,
					fSpec.text,
					fSpec.x,
					100,
					fSpec.w,
					26,
					if selF then fSpec.colHex else (U.cardAlt or "EAF1FF"),
					function()
						if indexWorldFilter ~= fSpec.id then
							indexWorldFilter = fSpec.id
							redraw()
						end
					end,
					{ font = U.fonts.display, textSize = 12, quiet = not selF, lip = 3, radius = 8 }
				)
				fb:SetAttribute("FocusKey", "IndexWorld_" .. fSpec.id)
			end

			local scroll = Instance.new("ScrollingFrame")
			scroll.Name = "IndexGrid"
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.Position = D(16, 132)
			scroll.Size = D(600, 290)
			scroll.CanvasSize = D(0, 0)
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.ScrollingDirection = Enum.ScrollingDirection.Y
			scroll.ScrollBarThickness = 6
			scroll.ZIndex = 2
			scroll.Parent = p

			local grid = Instance.new("UIGridLayout")
			grid.CellSize = D(143, 132)
			grid.CellPadding = D(8, 8)
			grid.SortOrder = Enum.SortOrder.LayoutOrder
			grid.Parent = scroll

			local worlds = {}
			if indexWorldFilter ~= "University" then
				table.insert(worlds, { uni = false, tag = "S", prefix = "S", catalog = C.school, tagHex = U.blue })
			end
			if indexWorldFilter ~= "School" then
				table.insert(worlds, { uni = true, tag = "U", prefix = "U", catalog = C.university, tagHex = U.purple })
			end

			local order = 0
			for _, ws in worlds do
				for k = 1, #ws.catalog.pets do
					order += 1
					local code = ws.prefix .. k
					local passEntry = if k > 12 then ws.catalog.passEggs[k - 12] else nil
					local disc = (d.discovered ~= nil and d.discovered[code] == true)
						or (passEntry ~= nil and C.has(d, passEntry.key))
					if k > 14 and not disc then continue end
					local rIdx = C.petRarity(k)
					local rarColor = colors[rIdx] or "64748B"
					local eggIdx = C.petEggIndex(k)
					local srcLabel = if k > 14 then "Legacy" elseif passEntry then "Pass" else ("Egg " .. (eggIdx or 1))
					local card = U.card(scroll, 0, 0, 143, 132, {
						bg = if disc then (U.cardBg or "FFFFFF") else (U.cardAlt or "EAF1FF"),
						stroke = if disc then rarColor else (U.borderSubtle or "CBD8EE"),
						strokeWidth = if disc then 2 else 1.4,
						radius = 12,
					})
					card.LayoutOrder = order
					local rPill = U.pill(card, 6, 6, 84, 20, if disc then rarColor else "94A3B8")
					L(rPill, C.rarity[rIdx] or "Pet", 4, 1, 76, 18, 10, "FFFFFF").Font = U.fonts.display
					local wPill = U.pill(card, 108, 6, 28, 20, ws.tagHex)
					L(wPill, ws.tag, 2, 1, 24, 18, 10, "FFFFFF").Font = U.fonts.display

					if disc then
						makeStaticViewport(card, A.pet(nil, k, ws.uni), 35, 24, 72, 62, 4, { shadow = false })
					else
						local sil = U.card(card, 35, 27, 72, 56, {
							bg = "0F172A",
							stroke = "334155",
							strokeWidth = 1.4,
							radius = 10,
						})
						L(sil, "???", 4, 8, 64, 40, 22, "94A3B8").Font = U.fonts.display
					end

					local petNameTxt = if disc then ws.catalog.pets[k] else "???"
					local pBonusTxt = if disc then ("+" .. C.f(ws.catalog.bonus[k] or 0) .. "%") else "???"
					L(card, petNameTxt, 6, 88, 131, 20, 12, if disc then U.ink else "64748B").Font = U.fonts.display
					L(card, srcLabel .. " · " .. pBonusTxt, 6, 108, 131, 18, 11, if disc then rarColor else "64748B").Font = U.fonts.body
				end
			end
			return
		end

		local yInv = 102
		local companions = {}
		for _, egg in C.allPassEggs do
			if C.has(d, egg.key) then
				table.insert(companions, C.passPet(d,egg))
			end
		end
		if #d.pets + #companions == 0 then
			local empty = U.card(p, 16, yInv + 6, 600, 260, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 16, cardArt = true })
			U.iconChip(empty, "egg", U.blue, 58).Position = D(271, 24)
			L(empty, "No pets yet!", 30, 96, 540, 36, 24, U.ink).Font = U.fonts.display
			L(empty, "Win a Race for Wins 🏆, then hatch an Egg in the Yard!", 40, 138, 520, 44, 15, U.textSecondary)
			B(empty, "Got it!", 210, 196, 180, 48, U.green, U.close, { font = U.fonts.display, textSize = 18 })
			return
		end
		pager(#d.pets + #companions)
		local equippedCount = 0
		local equippedBonus = 0
		local allBonuses = {}
		for _, pet in d.pets do
			local bVal = C.petBonus(pet)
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
			equippedBonus += C.petBonus(egg) or 0
		end

		local companion = companions[page - #d.pets]
		if companion then
			local cStage = U.viewport(p, A.pet(nil, companion.kind, companion.university), 16, yInv, 236, 244, companion.color)
			local cOrigin = U.pill(cStage, 10, 208, 120, 26, if companion.university then "EDE9FE" else "DBEAFE", U.borderSubtle)
			cOrigin.ZIndex = 3
			L(cOrigin, if companion.university then "UNIVERSITY" else "SCHOOL", 4, 1, 112, 24, 13, U.ink).Font = U.fonts.display
			local cBadge = U.pill(cStage, 10, 10, 96, 24, "D1FAE5", "047857")
			cBadge.ZIndex = 3
			L(cBadge, "BONUS ON", 6, 1, 84, 22, 11, "047857").Font = U.fonts.display
			local card = U.card(p, 266, yInv, 350, 304, {
				bg = U.cardBg,
				stroke = companion.color,
				strokeWidth = 2,
				radius = 14,
				cardArt = true,
			})
			rarityPill(card, 18, 16, "PASS  ·  +" .. C.petBonus(companion) .. "% IQ", companion.color, 212)
			local eqPill = U.pill(card, 224, 16, 110, 28, U.cardAlt, U.borderSubtle)
			L(eqPill, equippedCount .. "/" .. C.slots .. " Pets · +" .. equippedBonus .. "%", 4, 2, 102, 24, 11, U.ink).Font = U.fonts.display
			L(card, C.petName(companion), 18, 54, 314, 40, 25, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display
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
		local tier = C.petRarity(v.kind)
		local tierHex = colors[tier] or colors[1]
		local petStage = U.viewport(p, A.pet(nil, v.kind, v.university), 16, yInv, 236, 244, tierHex)
		local origin = U.pill(petStage, 10, 208, 120, 26, if v.university then "EDE9FE" else "DBEAFE", U.borderSubtle)
		origin.ZIndex = 3
		L(origin, if v.university then "UNIVERSITY" else "SCHOOL", 4, 1, 112, 24, 13, U.ink).Font = U.fonts.display
		if v.on then
			local eChip = U.pill(petStage, 10, 10, 90, 24, "D1FAE5", "047857")
			eChip.ZIndex = 3
			L(eChip, "EQUIPPED", 6, 1, 78, 22, 11, "047857").Font = U.fonts.display
		else
			local minEq = math.huge
			if equippedCount < C.slots then
				minEq = 0
			else
				for _, pet in d.pets do
					if pet.on then
						minEq = math.min(minEq, C.petBonus(pet))
					end
				end
			end
			if (C.petBonus(v) or 0) > minEq then
				local sChip = U.pill(petStage, 10, 10, 108, 24, "D1FAE5", "047857")
				sChip.ZIndex = 3
				L(sChip, "▲ STRONGER!", 4, 1, 100, 22, 11, "047857").Font = U.fonts.display
			end
		end
		if v.lock then
			local lChip = U.pill(petStage, 150, 10, 76, 24, "FEF3C7", "B45309")
			lChip.ZIndex = 3
			L(lChip, "LOCKED", 6, 1, 64, 22, 11, "B45309").Font = U.fonts.display
		end

		local card = U.card(p, 266, yInv, 350, 304, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14, cardArt = true })
		rarityPill(card, 18, 14, string.upper(C.rarity[tier]) .. "  ·  +" .. C.petBonus(v) .. "% IQ", tierHex, 212)
		local eqPill = U.pill(card, 224, 14, 110, 28, U.cardAlt, U.borderSubtle)
		L(eqPill, equippedCount .. "/" .. C.slots .. " Pets · +" .. equippedBonus .. "%", 4, 2, 102, 24, 11, U.ink).Font = U.fonts.display
		L(card, C.petName(v) .. "  #" .. v.id, 18, 50, 314, 34, 21, U.ink, Enum.TextXAlignment.Left).Font = U.fonts.display

		local eqBtn = B(card, if v.on then "Unequip" else "Equip", 18, 98, 152, 50, if v.on then U.slate else U.green, function()
			send("Toggle", v.id)
		end, { quiet = v.on })
		eqBtn:SetAttribute("FocusKey", "PetToggle")
		U.focus(eqBtn)
		local lkBtn = B(card, if v.lock then "Unlock" else "Lock", 180, 98, 152, 50, if v.lock then U.gold else U.slate, function()
			send("Lock", v.id)
		end, { quiet = not v.lock })
		lkBtn:SetAttribute("FocusKey", "PetLock")
		local bestBtn = B(card, if hasBetterPet then "⚡ Equip Best!" else "Equip Best Pets", 18, 162, 314, 54, U.purple, function()
			send("Best")
		end, { font = U.fonts.display, textSize = 18 })
		bestBtn:SetAttribute("FocusKey", "PetBest")
		if hasBetterPet then
			U.setPulse(bestBtn, true)
		end
		local delPetBtn = B(card, "Remove Pet", 96, 232, 158, 42, U.red, function()
			if v.lock then
				U.toast("Unlock this pet first", U.red)
				return
			end
			local f = U.open("Delete", "Delete permanently?")
			local warnCard = U.card(f, 36, 92, 560, 120, { bg = U.cardBg, stroke = U.red, strokeWidth = 2, radius = 14 })
			L(warnCard, C.petName(v) .. "  #" .. v.id, 20, 18, 520, 42, 26, tierHex).Font = U.fonts.display
			L(warnCard, "This companion will be removed forever.", 20, 68, 520, 30, 16, U.textSecondary)
			B(f, "Keep", 36, 250, 270, 60, U.green, redraw, { font = U.fonts.display, textSize = 20 })
			B(f, "Delete", 326, 250, 270, 60, U.red, function()
				send("Delete", v.id)
			end, { font = U.fonts.display, textSize = 20 })
		end, { quiet = true })
		delPetBtn:SetAttribute("FocusKey", "PetDelete")
	elseif name == "Rebirth" then
		local n = C.rebirthLevel(d.r)
		if not n then
			local doneCard = U.card(p, 16, yTop + 12, 600, 224, { bg = U.cardBg, stroke = U.gold, strokeWidth = 2, radius = 16, cardArt = true })
			U.iconChip(doneCard, "trophy", U.gold, 58).Position = D(271, 28)
			L(doneCard, "All " .. C.maxRebirths .. " rebirths complete!", 30, 108, 540, 48, 26, "B45309").Font = U.fonts.display
			return
		end

		local unlock = "Next cycle"
		for _, v in C.zones do
			if not v[6] and v[2] == d.r + 1 then
				unlock = v[1] .. " (×" .. v[3] .. ")"
			end
		end

		local hero = U.card(p, 16, yTop, 600, 114, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.6, radius = 14 })
		L(hero, "PROGRESS TO REBIRTH " .. (d.r + 1), 16, 10, 320, 20, 12, U.textMuted, Enum.TextXAlignment.Left).Font = U.fonts.body
		local multPill = U.pill(hero, 446, 8, 138, 26, U.purple)
		L(multPill, "×" .. (d.r + 1) .. " → ×" .. (d.r + 2) .. " IQ", 6, 2, 126, 22, 13, "FFFFFF").Font = U.fonts.display
		local status = L(hero, "", 16, 36, 286, 38, 26, U.blue, Enum.TextXAlignment.Left)
		status.Font = U.fonts.display
		local detail = L(hero, "", 304, 40, 278, 30, 16, U.textSecondary, Enum.TextXAlignment.Right)
		local _, progress = U.progress(hero, 16, 84, 568, 14, U.blue, 0)

		local unlockCard = U.card(p, 16, yTop + 124, 600, 48, { bg = "FEF3C7", stroke = "F59E0B", strokeWidth = 1.5, radius = 12 })
		U.icon(unlockCard, "sparkles", 10, 9, 30, 30, 20, U.purple)
		L(unlockCard, unlock .. "   •   Level costs ×" .. C.levelCostScale(d.r + 1), 48, 9, 536, 30, 16, "92400E", Enum.TextXAlignment.Left).Font = U.fonts.display

		local keepsCard = U.card(p, 16, yTop + 182, 294, 56, { bg = "D1FAE5", stroke = "10B981", strokeWidth = 1.4, radius = 12 })
		L(keepsCard, "KEEPS ALL", 12, 5, 270, 16, 11, "047857", Enum.TextXAlignment.Left).Font = U.fonts.display
		L(keepsCard, "Wins 🏆 · Pets · Outfits · Badges", 12, 24, 270, 24, 13, "065F46", Enum.TextXAlignment.Left).Font = U.fonts.body

		local resetCard = U.card(p, 322, yTop + 182, 294, 56, { bg = "FEF3C7", stroke = "F59E0B", strokeWidth = 1.4, radius = 12 })
		L(resetCard, if (d.pending or 0) > 0 then ("COLLECT +" .. C.f(d.pending) .. " WINS FIRST!") else "RESETS FOR ×" .. (d.r + 2) .. " IQ", 12, 5, 270, 16, 11, if (d.pending or 0) > 0 then "B45309" else "92400E", Enum.TextXAlignment.Left).Font = U.fonts.display
		L(resetCard, "Resets IQ, level and board", 12, 24, 270, 24, 13, "78350F", Enum.TextXAlignment.Left).Font = U.fonts.body

		local cta = B(p, "", 76, yTop + 250, 480, 56, U.purple, function()
			if C.canRebirth(d) and d.pending == 0 then send("Rebirth") end
		end, { font = U.fonts.display, textSize = 20 })
		local lastReady
		refreshRebirth = function(current)
			if not hero.Parent or current.r ~= d.r then return end
			d = current
			local level, target, ratio, met = C.rebirthProgress(d)
			local ready = met and d.pending == 0
			status.Text = "Level " .. level .. " / " .. target
			detail.Text = if met then "Level goal reached!" else C.f(C.iqForLevel(target,d.r) - d.iq) .. " IQ to goal"
			progress.Size = UDim2.fromScale(ratio, 1)
			local label = if ready then "Rebirth now!  ×" .. (d.r + 2) .. " IQ"
				elseif met then "Collect your Wins first"
				else "Reach level " .. target .. " to rebirth"
			U.setCaption(cta, label)
			if ready ~= lastReady then
				lastReady = ready
				U.setButtonColor(cta, if ready then U.purple else "475B80")
				U.setPulse(cta, ready)
			end
		end
		refreshRebirth(d)
		U.focus(cta)
	elseif name == "Settings" then
		local keys = { "Music", "Sound", "Reduced", "Shake", "Hide" }
		local labels = { "Music", "Sound FX", "Simple FX", "Screen shake", "Hide others' pets" }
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
	elseif name == "Shop" then
		local showcase = Instance.new("Frame")
		showcase.Name = "ShopShowcase"
		showcase.BackgroundTransparency = 1
		showcase.Size = UDim2.fromScale(1, 1)
		showcase.ZIndex = 2
		showcase.Parent = p

		local shopPasses = {
			{
				key = "VIP",
				previewId = 1,
				title = "VIP Pass",
				tag = "GAMEPASS",
				stat = "×3 Pending Wins",
				desc = "Get ×3 Wins 🏆 from every purple VIP pad!",
				color = U.purple,
				icon = "vip",
			},
		}
		for i,offer in C.passEggs do
			local pet = C.passPet(d,offer)
			table.insert(shopPasses, {
				key = pet.key,
				previewId = i + 1,
				title = C.petName(pet),
				tag = string.upper(pet.name) .. " EGG PASS",
				stat = "+" .. C.f(C.petBonus(pet)) .. "% IQ · Bonus",
				desc = "Permanent companion with its own slot",
				color = pet.color,
				pet = pet,
			})
		end

		local ownedCount = 0
		local passBonusIq = 0
		local firstBtn
		for idx, item in shopPasses do
			local x = 18 + (idx - 1) * 202
			local cardBg = col("FFFFFF"):Lerp(col(item.color), 0.08):ToHex()
			local card = U.card(showcase, x, 66, 192, 308, {
				bg = cardBg,
				stroke = item.color,
				strokeWidth = 2.2,
				radius = 15,
			})
			card.Name = "ShopItem_" .. item.key

			local owned = C.has(d, item.key)
			if owned then
				ownedCount += 1
				if item.pet then
					passBonusIq += C.petBonus(item.pet)
				end
			end

			local topTag = U.pill(card, 14, 10, 164, 22, if owned then "D1FAE5" else item.color, if owned then "10B981" else nil)
			L(topTag, if owned then "OWNED ✓" else item.tag, 6, 1, 152, 20, 11, if owned then "047857" else "FFFFFF").Font = U.fonts.display

			if item.pet then
				U.viewport(card, A.pet(nil, item.pet.kind, item.pet.university), 14, 38, 164, 128, item.color)
			else
				local stageHex = col("FFFFFF"):Lerp(col(item.color), 0.22):ToHex()
				local stageBox = U.card(card, 14, 38, 164, 128, {
					bg = stageHex,
					stroke = item.color,
					strokeWidth = 1.8,
					radius = 12,
				})
				U.icon(stageBox, item.icon or "vip", 38, 22, 88, 88, 66, item.color)
				local vipPill = U.pill(stageBox, 92, 8, 64, 20, "FEF3C7", "D97706")
				vipPill.ZIndex = 4
				L(vipPill, "×3 WINS", 4, 1, 56, 18, 10, "B45309").Font = U.fonts.display
			end

			L(card, item.title, 12, 172, 168, 26, 18, U.ink).Font = U.fonts.display
			L(card, item.stat, 12, 198, 168, 20, 13, item.color).Font = U.fonts.display
			L(card, item.desc, 12, 220, 168, 36, 11, U.textSecondary)

			local id, test, isOwned, caption = resolvePassState(d, item.key)
			local btnHex = if isOwned and not test then U.green elseif id == 0 and not test then U.slate else U.gold
			local buyBtn = B(card, caption, 14, 260, 164, 38, btnHex, nil, {
				font = U.fonts.display,
				textSize = 14,
				radius = 11,
				lip = 4,
				quiet = (isOwned and not test) or (id == 0 and not test),
				skinKey = if (isOwned and not test) or (id == 0 and not test) then nil else "pass_buy",
			})
			wirePassButton(buyBtn, d, item.key, item.previewId, send, U.gold, function(robux)
				return "Buy · " .. robux .. " R$"
			end)
			if not firstBtn then
				firstBtn = buyBtn
			end
		end

		if firstBtn then
			U.focus(firstBtn)
		end

		local footer = U.card(showcase, 18, 384, 596, 36, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.4, radius = 10 })
		local vipState = if C.has(d, "VIP") then "VIP Active (×3 Wins)" else "VIP Bonus: ×3 Wins"
		L(footer, "Owned Passes: " .. ownedCount .. " / 3  ·  +" .. C.f(passBonusIq) .. "% IQ", 14, 6, 310, 24, 13, U.blue, Enum.TextXAlignment.Left).Font = U.fonts.display
		L(footer, vipState, 330, 6, 252, 24, 13, if C.has(d, "VIP") then "059669" else U.textMuted, Enum.TextXAlignment.Right).Font = U.fonts.display
	end
	end
	renderContent()
	if keep and prevSelKey and U.usesGamepad() then
		pcall(function()
			for _, desc in p:GetDescendants() do
				if desc:IsA("GuiButton") and (desc:GetAttribute("FocusKey") == prevSelKey or desc.Name == prevSelKey) then
					U.focus(desc)
					return
				end
			end
		end)
	end
end

local activeHatchClose
local hatchCameraHook

function M.setHatchCameraHook(fn)
	hatchCameraHook = fn
end

local function closeHatchOverlay()
	if hatchCameraHook then
		hatchCameraHook(nil)
	end
	if activeHatchClose then
		local fn = activeHatchClose
		activeHatchClose = nil
		fn()
	end
end

local SPARKLE_TEX = "rbxasset://textures/particles/sparkles_main.dds"
local GLOW_TEX = "rbxasset://textures/particles/smoke_main.dds"

local function makeStagePart(parent, name, isCylinder, size, colorHex, material, transparency, cf, reflectance)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if isCylinder then
		pcall(function()
			p.Shape = Enum.PartType.Cylinder
		end)
	end
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = col(colorHex)
	p.Transparency = transparency or 0
	if reflectance then
		p.Reflectance = reflectance
	end
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end

local function makeEmitter(parent, props)
	local ok, em = pcall(function()
		local e = Instance.new("ParticleEmitter")
		e.LightEmission = props.lightEmission or 1
		e.LightInfluence = props.lightInfluence or 0
		e.Texture = props.texture or SPARKLE_TEX
		e.Color = props.color
		e.Size = props.size
		e.Transparency = props.transparency
		e.Lifetime = props.lifetime
		e.Speed = props.speed
		e.SpreadAngle = props.spread or Vector2.new(180, 180)
		e.Drag = props.drag or 0
		e.Rate = props.rate or 0
		if props.accel then
			e.Acceleration = props.accel
		end
		if props.rotSpeed then
			e.RotSpeed = props.rotSpeed
			e.Rotation = NumberRange.new(0, 360)
		end
		if props.lockedToPart ~= nil then
			e.LockedToPart = props.lockedToPart
		end
		e.Parent = parent
		return e
	end)
	return if ok then em else nil
end

local function resolveClearStageCF(camCF, baseDist, span, ignoreInst)
	local originCF = camCF or CFrame.new(0, 12, 0)
	local rawLook = originCF.LookVector
	local flat = Vector3.new(rawLook.X, 0, rawLook.Z)
	local baseDir = if flat.Magnitude > 0.001 then flat.Unit else Vector3.new(0, 0, -1)

	local maxCamDist = math.max(baseDist * 1.55, 13.5)
	local backClear = math.max(span * 1.9, 5.5)
	local midZ = (-maxCamDist - 1.5 + backClear) * 0.5
	local lenZ = maxCamDist + 1.5 + backClear
	local boxOffset = CFrame.new(0, 1.2, midZ)
	local boxSize = Vector3.new(9.6, 10.8, lenZ)

	local hasPhysics, overlapParams, rayParams = pcall(function()
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = if ignoreInst then { ignoreInst } else {}
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = if ignoreInst then { ignoreInst } else {}
		rp.IgnoreWater = true
		return op, rp
	end)

	if not hasPhysics then
		local pos = originCF.Position + Vector3.new(0, 16, 0) + baseDir * (baseDist * 0.85)
		return CFrame.lookAt(pos, pos - baseDir)
	end

	local heights = { 16, 28, 44, 64 }
	local yaws = { 0, 0.78, -0.78, 1.57, -1.57, math.pi }
	for _, dh in heights do
		for _, yaw in yaws do
			local c, s = math.cos(yaw), math.sin(yaw)
			local dir = Vector3.new(baseDir.X * c - baseDir.Z * s, 0, baseDir.X * s + baseDir.Z * c)
			local stagePos = originCF.Position + Vector3.new(0, dh, 0) + dir * (baseDist * 0.85)
			local candCF = CFrame.lookAt(stagePos, stagePos - dir)
			local ok, isClear = pcall(function()
				local parts = workspace:GetPartBoundsInBox(candCF * boxOffset, boxSize, overlapParams)
				if #parts > 0 then
					return false
				end
				local camEnd = candCF:PointToWorldSpace(Vector3.new(0, 0.8, -maxCamDist))
				local stageEnd = candCF:PointToWorldSpace(Vector3.new(0, 0.8, backClear * 0.6))
				local hit = workspace:Raycast(camEnd, stageEnd - camEnd, rayParams)
				return hit == nil
			end)
			if not ok or isClear then
				return candCF
			end
		end
	end

	local fallbackPos = originCF.Position + Vector3.new(0, 84, 0) + baseDir * (baseDist * 0.85)
	return CFrame.lookAt(fallbackPos, fallbackPos - baseDir)
end

function M.hatch(id, d, send, replay)
	closeHatchOverlay()
	local staleStage = workspace:FindFirstChild("_HatchStage3D")
	if staleStage then
		staleStage:Destroy()
	end
	local okLighting, Lighting = pcall(function()
		return game:GetService("Lighting")
	end)
	if okLighting and Lighting then
		local staleDof = Lighting:FindFirstChild("_HatchDOF")
		if staleDof then
			staleDof:Destroy()
		end
	end

	U.close()

	local worldCam = workspace.CurrentCamera
	local origCamType = worldCam and worldCam.CameraType
	local origCamCF = worldCam and worldCam.CFrame
	local origCamFov = worldCam and worldCam.FieldOfView
	local origCamSubject = worldCam and worldCam.CameraSubject

	local hudFrame = U.gui and U.gui:FindFirstChild("HUD")
	local wasHudVisible = hudFrame ~= nil and hudFrame.Visible
	if hudFrame then
		hudFrame.Visible = false
	end

	local okPrompts, PromptService = pcall(function()
		return game:GetService("ProximityPromptService")
	end)
	local origPromptsEnabled = if okPrompts and PromptService then PromptService.Enabled else nil
	if okPrompts and PromptService then
		pcall(function()
			PromptService.Enabled = false
		end)
	end

	U.mode = "Reveal"

	local eggIdx = math.clamp(math.ceil(id / #C.odds), 1, #C.eggs)
	local tier = (id - 1) % #C.odds + 1
	local tierHex = colors[tier] or colors[1]
	local glowHex = TIER_GLOW[tier] or U.gold
	local coreHex = TIER_CORE[tier] or "FFFFFF"
	local Motion = require(script.Parent.Parent.Effects.Motion)
	local BoundsMod = require(script.Parent.Parent.Effects.Bounds)
	local reduced = U.isReduced()
	local allowShake = not reduced and (not d or not d.settings or d.settings.Shake ~= false)

	local autoDeleted = d ~= nil and d.serial ~= nil and d.serial > 0 and (#d.pets == 0 or d.pets[#d.pets].id ~= d.serial)
	local targetPet
	local myBonus = C.bonus[id] or 0
	local otherEqCount, minOtherBonus = 0, math.huge
	if not autoDeleted and d and d.pets then
		for _, pet in d.pets do
			if pet.kind == id and pet.university == (d.university == true) and (not targetPet or pet.id > targetPet.id) then
				targetPet = pet
			end
		end
		for _, pet in d.pets do
			if pet.on and (not targetPet or pet.id ~= targetPet.id) then
				otherEqCount += 1
				minOtherBonus = math.min(minOtherBonus, C.petBonus(pet))
			end
		end
	end
	local isNewBest = not autoDeleted and targetPet ~= nil and (otherEqCount < C.slots or myBonus > minOtherBonus)

	local stageFolder = Instance.new("Folder")
	stageFolder.Name = "_HatchStage3D"
	stageFolder.Parent = workspace

	local eggModel = A.copy("Egg" .. eggIdx)
	local petModel = A.pet(nil, id)
	for _, m in { eggModel, petModel } do
		for _, part in m:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
			end
		end
	end

	eggModel:PivotTo(CFrame.new())
	petModel:PivotTo(CFrame.new())
	local _, eggSize = eggModel:GetBoundingBox()
	local _, petSize = petModel:GetBoundingBox()
	local span = math.max(eggSize.X, eggSize.Y, eggSize.Z, petSize.X, petSize.Y, petSize.Z)
	local baseCamDist = math.max(span * 2.85, 7.4)

	local function getViewportSize()
		local vs = U.overlayGui and U.overlayGui.AbsoluteSize or Vector2.zero
		if vs.X <= 0 or vs.Y <= 0 then
			local c = workspace.CurrentCamera
			vs = if c and c.ViewportSize.X > 0 then c.ViewportSize else Vector2.new(1280, 720)
		end
		return vs
	end

	local function getCameraDist()
		local vs = getViewportSize()
		local aspect = if vs.X > 0 and vs.Y > 0 then vs.X / vs.Y else 1.77
		local fov = if worldCam and worldCam.FieldOfView > 1 then worldCam.FieldOfView else 70
		local fitSize = Vector3.new(
			math.max(eggSize.X, petSize.X),
			math.max(eggSize.Y, petSize.Y),
			math.max(eggSize.Z, petSize.Z)
		)
		return math.max(baseCamDist, BoundsMod.frameDistance(fitSize, fov, aspect, 0.56))
	end

	if hatchCameraHook then
		local campusRoot = if d and d.university then workspace:FindFirstChild("University") else workspace:FindFirstChild("Map")
		local hatchList = if d and d.university then C.university.eggs else C.school.eggs
		local standName = hatchList[eggIdx] and hatchList[eggIdx][1]
		local hatchery = campusRoot and campusRoot:FindFirstChild("Hatchery")
		hatchCameraHook(if hatchery and standName then hatchery:FindFirstChild(standName) else nil)
	end

	local stageCF = resolveClearStageCF(origCamCF, baseCamDist, span, stageFolder)

	Motion.egg(eggModel)
	local petCtrl = Motion.bind(petModel)
	local crownParts, baseParts, seamLights, eggPieces = {}, {}, {}, {}
	local minBaseY = 0
	local crownIdx, baseIdx = 0, 0
	for _, p in eggModel:GetChildren() do
		if p:IsA("BasePart") then
			local rel = p.CFrame
			minBaseY = math.min(minBaseY, rel.Position.Y - p.Size.Y * 0.5)
			local isSeam = p.Name == "Seam light"
			table.insert(eggPieces, { part = p, cf = rel, size = p.Size, color = p.Color, isSeam = isSeam })
			if p.Name == "Crown" then
				crownIdx += 1
				local side = if math.abs(rel.Position.X) > 0.05 then math.sign(rel.Position.X) elseif crownIdx % 2 == 1 then -1 else 1
				table.insert(crownParts, {
					part = p,
					cf = rel,
					size = p.Size,
					color = p.Color,
					vx = side * (0.85 + math.random() * 0.95),
					vz = -0.55 - math.random() * 0.85,
					spin = side * (3.2 + math.random() * 3.0),
				})
			elseif isSeam then
				table.insert(seamLights, { part = p, cf = rel, size = p.Size })
			else
				baseIdx += 1
				local side = if math.abs(rel.Position.X) > 0.05 then math.sign(rel.Position.X) elseif baseIdx % 2 == 1 then 1 else -1
				table.insert(baseParts, {
					part = p,
					cf = rel,
					size = p.Size,
					color = p.Color,
					vx = side * (0.95 + math.random() * 0.85),
					vz = (math.random() - 0.5) * 1.3,
				})
			end
		end
	end

	local minPetY = 0
	for _, p in petModel:GetDescendants() do
		if p:IsA("BasePart") then
			minPetY = math.min(minPetY, p.Position.Y - p.Size.Y * 0.5)
		end
	end

	local stageFloorY = minBaseY
	local petRestY = stageFloorY - minPetY + 0.18
	local cylTilt = CFrame.Angles(0, 0, math.pi * 0.5)
	local pedDiam = math.max(span * 1.52, 4.2)

	makeStagePart(
		stageFolder,
		"PedestalBody",
		true,
		Vector3.new(0.38, pedDiam, pedDiam),
		"1E293B",
		Enum.Material.SmoothPlastic,
		0,
		stageCF * CFrame.new(0, stageFloorY - 0.23, 0) * cylTilt
	)
	local pedestalRim = makeStagePart(
		stageFolder,
		"PedestalRim",
		true,
		Vector3.new(0.10, pedDiam + 0.22, pedDiam + 0.22),
		if reduced then glowHex else "FACC15",
		Enum.Material.Neon,
		0.22,
		stageCF * CFrame.new(0, stageFloorY - 0.08, 0) * cylTilt
	)
	makeStagePart(
		stageFolder,
		"PedestalTop",
		true,
		Vector3.new(0.10, pedDiam - 0.24, pedDiam - 0.24),
		"334155",
		Enum.Material.SmoothPlastic,
		0,
		stageCF * CFrame.new(0, stageFloorY - 0.05, 0) * cylTilt,
		0.08
	)
	local pedestalInnerRing = makeStagePart(
		stageFolder,
		"PedestalInnerRing",
		true,
		Vector3.new(0.104, pedDiam * 0.72, pedDiam * 0.72),
		if reduced then coreHex else "FEF08A",
		Enum.Material.Neon,
		0.35,
		stageCF * CFrame.new(0, stageFloorY - 0.05, 0) * cylTilt
	)
	local baseShadowDiam = math.max(span * 0.88, 2.2)
	local shadowDisc = makeStagePart(
		stageFolder,
		"ContactShadow",
		true,
		Vector3.new(0.02, baseShadowDiam, baseShadowDiam),
		"040812",
		Enum.Material.SmoothPlastic,
		0.46,
		stageCF * CFrame.new(0, stageFloorY + 0.008, 0) * cylTilt
	)
	local shockRing3D = makeStagePart(
		stageFolder,
		"Shockwave3D",
		true,
		Vector3.new(0.04, span * 0.5, span * 0.5),
		glowHex,
		Enum.Material.Neon,
		1,
		stageCF * CFrame.new(0, stageFloorY + 0.06, 0) * cylTilt
	)

	local fxAnchor = makeStagePart(
		stageFolder,
		"FXCore",
		false,
		Vector3.new(0.2, 0.2, 0.2),
		"FFFFFF",
		Enum.Material.SmoothPlastic,
		1,
		stageCF * CFrame.new(0, stageFloorY + span * 0.46, -0.22)
	)
	local keyAnchor = makeStagePart(
		stageFolder,
		"KeyLightAnchor",
		false,
		Vector3.new(0.2, 0.2, 0.2),
		"FFFFFF",
		Enum.Material.SmoothPlastic,
		1,
		stageCF * CFrame.new(-1.8, stageFloorY + span * 0.95 + 1.4, -4.4)
	)
	local rimAnchor = makeStagePart(
		stageFolder,
		"RimLightAnchor",
		false,
		Vector3.new(0.2, 0.2, 0.2),
		"FFFFFF",
		Enum.Material.SmoothPlastic,
		1,
		stageCF * CFrame.new(1.6, stageFloorY + span * 1.25 + 1.6, 2.6)
	)
	local auraAnchor = makeStagePart(
		stageFolder,
		"AuraAnchor",
		false,
		Vector3.new(pedDiam * 0.58, 0.3, pedDiam * 0.58),
		"FFFFFF",
		Enum.Material.SmoothPlastic,
		1,
		stageCF * CFrame.new(0, stageFloorY + span * 0.32, 0)
	)

	local coreLight, rimLight
	pcall(function()
		local kl = Instance.new("PointLight")
		kl.Color = col("FFFDF7")
		kl.Brightness = 1.18
		kl.Range = 18
		kl.Shadows = false
		kl.Parent = keyAnchor

		rimLight = Instance.new("PointLight")
		rimLight.Color = col(glowHex)
		rimLight.Brightness = 1.35
		rimLight.Range = 14
		rimLight.Shadows = false
		rimLight.Parent = rimAnchor

		coreLight = Instance.new("PointLight")
		coreLight.Color = col(if reduced then glowHex else "FACC15")
		coreLight.Brightness = if reduced then 1.65 else 0.75
		coreLight.Range = if reduced then 12 else 7.5
		coreLight.Shadows = true
		coreLight.Parent = fxAnchor
	end)

	local dof
	if not reduced and okLighting and Lighting then
		pcall(function()
			local effect = Instance.new("DepthOfFieldEffect")
			effect.Name = "_HatchDOF"
			effect.FocusDistance = getCameraDist()
			effect.InFocusRadius = math.max(10, span * 3.2)
			effect.FarIntensity = 0.42
			effect.NearIntensity = 0
			effect.Parent = Lighting
			dof = effect
		end)
	end

	local chargeEmitter, burstSparks, burstFlashGlow, auraEmitter
	if not reduced then
		chargeEmitter = makeEmitter(fxAnchor, {
			texture = SPARKLE_TEX,
			color = ColorSequence.new(col("FFFFFF"), col(glowHex)),
			size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.14),
				NumberSequenceKeypoint.new(0.35, 0.40),
				NumberSequenceKeypoint.new(1, 0),
			}),
			transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.05),
				NumberSequenceKeypoint.new(0.7, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			}),
			lifetime = NumberRange.new(0.24, 0.44),
			speed = NumberRange.new(2.8, 7.2),
			drag = 3.6,
			rate = 0,
			rotSpeed = NumberRange.new(-180, 180),
		})
		burstSparks = makeEmitter(fxAnchor, {
			texture = SPARKLE_TEX,
			color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, col("FFFFFF")),
				ColorSequenceKeypoint.new(0.35, col(coreHex)),
				ColorSequenceKeypoint.new(1, col(glowHex)),
			}),
			size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.62),
				NumberSequenceKeypoint.new(0.25, if tier >= 4 then 1.05 else 0.82),
				NumberSequenceKeypoint.new(1, 0),
			}),
			transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.68, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			}),
			lifetime = NumberRange.new(0.45, 0.88),
			speed = NumberRange.new(10, if tier >= 4 then 24 else 18),
			drag = 4.0,
			accel = Vector3.new(0, -10, 0),
			rate = 0,
			rotSpeed = NumberRange.new(-260, 260),
		})
		burstFlashGlow = makeEmitter(fxAnchor, {
			texture = GLOW_TEX,
			color = ColorSequence.new(col("FFFFFF"), col(glowHex)),
			size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.8),
				NumberSequenceKeypoint.new(0.3, span * 1.35),
				NumberSequenceKeypoint.new(1, span * 2.0),
			}),
			transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.28),
				NumberSequenceKeypoint.new(0.45, 0.68),
				NumberSequenceKeypoint.new(1, 1),
			}),
			lifetime = NumberRange.new(0.24, 0.36),
			speed = NumberRange.new(0.6, 2.4),
			drag = 2.0,
			rate = 0,
		})
		auraEmitter = makeEmitter(auraAnchor, {
			texture = SPARKLE_TEX,
			color = ColorSequence.new(col(coreHex), col(glowHex)),
			size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.3, if tier >= 4 then 0.48 else 0.36),
				NumberSequenceKeypoint.new(1, 0),
			}),
			transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.7, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
			lifetime = NumberRange.new(0.7, 1.25),
			speed = NumberRange.new(1.0, 3.0),
			accel = Vector3.new(0, 2.2, 0),
			drag = 1.5,
			rate = 0,
			rotSpeed = NumberRange.new(-120, 120),
		})
	end

	local function emitParticles(em, count)
		if em and not reduced then
			pcall(function()
				em:Emit(count)
			end)
		end
	end

	local heatTargetColor = col(glowHex):Lerp(col("FFFFFF"), 0.55)
	local seamHotColor = col(glowHex):Lerp(col("FFFFFF"), 0.65)
	local function applyEggTransform(posY, rx, ry, rz, sy, heatAlpha, seamAlpha)
		local sY = math.clamp(sy or 1, 0.68, 1.32)
		local sXZ = 1 / math.sqrt(sY)
		local anchorY = stageFloorY
		local rotCf = stageCF * CFrame.new(0, posY + anchorY, 0) * CFrame.Angles(rx, ry, rz)
		local ha = math.clamp(heatAlpha or 0, 0, 1)
		local sa = math.clamp(seamAlpha or 0, 0, 1)
		for _, item in eggPieces do
			local cf = item.cf
			local relPos = cf.Position - Vector3.new(0, anchorY, 0)
			local scaledPos = Vector3.new(relPos.X * sXZ, relPos.Y * sY, relPos.Z * sXZ)
			local relRot = cf - cf.Position
			item.part.CFrame = rotCf * CFrame.new(scaledPos) * relRot
			if item.isSeam then
				item.part.Size = Vector3.new(
					item.size.X * sXZ * (1 + sa * 1.6),
					item.size.Y * sY * (1 + sa * 0.28),
					item.size.Z * sXZ * (1 + sa * 0.5)
				)
				item.part.Color = seamHotColor
				item.part.Transparency = math.clamp(1 - sa, 0, 1)
			else
				item.part.Size = Vector3.new(item.size.X * sXZ, item.size.Y * sY, item.size.Z * sXZ)
				item.part.Color = item.color:Lerp(heatTargetColor, ha)
			end
		end
	end

	local function resetEggShards()
		for _, item in eggPieces do
			item.part.Size = item.size
			item.part.Color = item.color
		end
	end

	local function setShadowScale(mult, alpha)
		local dSz = math.max(0.4, baseShadowDiam * mult)
		shadowDisc.Size = Vector3.new(0.02, dSz, dSz)
		if alpha then
			shadowDisc.Transparency = alpha
		end
	end

	local function setWorldCamera(camYOffset, distMult, fov, shakeVec)
		local curCam = workspace.CurrentCamera or worldCam
		if not curCam then
			return
		end
		if curCam.CameraType ~= Enum.CameraType.Scriptable then
			curCam.CameraType = Enum.CameraType.Scriptable
		end
		local camDist = getCameraDist() * (distMult or 1)
		local sv = shakeVec or Vector3.zero
		local eyeLocal = Vector3.new(sv.X, stageFloorY + span * 0.50 + camYOffset + sv.Y, -camDist)
		local aimLocal = Vector3.new(0, stageFloorY + span * 0.22, 0)
		curCam.FieldOfView = fov
		curCam.CFrame = CFrame.lookAt(
			stageCF:PointToWorldSpace(eyeLocal),
			stageCF:PointToWorldSpace(aimLocal),
			stageCF.UpVector
		)
		if dof then
			dof.FocusDistance = camDist
		end
	end

	local root = Instance.new("Frame")
	root.Name = "HatchStage"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.ZIndex = 12
	root.Parent = U.overlayGui

	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.BorderSizePixel = 0
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.BackgroundColor3 = col("090E1A")
	scrim.BackgroundTransparency = 1
	scrim.ZIndex = 12
	scrim.Parent = root

	local bottomVignette = Instance.new("Frame")
	bottomVignette.Name = "BottomVignette"
	bottomVignette.AnchorPoint = Vector2.new(0.5, 1)
	bottomVignette.Position = UDim2.fromScale(0.5, 1)
	bottomVignette.Size = UDim2.fromScale(1, 0.40)
	bottomVignette.BackgroundColor3 = col("060B16")
	bottomVignette.BackgroundTransparency = 0.26
	bottomVignette.BorderSizePixel = 0
	bottomVignette.ZIndex = 13
	bottomVignette.Parent = root
	local vigGrad = Instance.new("UIGradient")
	vigGrad.Rotation = 90
	vigGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.32, 0.72),
		NumberSequenceKeypoint.new(1, 0),
	})
	vigGrad.Parent = bottomVignette

	local flashVeil = Instance.new("Frame")
	flashVeil.Name = "CrackFlash"
	flashVeil.Size = UDim2.fromScale(1, 1)
	flashVeil.BackgroundColor3 = col("FFFFFF"):Lerp(col(glowHex), 0.22)
	flashVeil.BackgroundTransparency = 1
	flashVeil.BorderSizePixel = 0
	flashVeil.ZIndex = 15
	flashVeil.Parent = root

	local skipHint = U.label(root, "Tap or press Space to skip", 0, 0, 320, 30, 15, "E2E8F0")
	skipHint.AnchorPoint = Vector2.new(0.5, 1)
	skipHint.Position = UDim2.fromScale(0.5, 0.94)
	skipHint.Font = U.fonts.display
	skipHint.ZIndex = 16
	U.outline(skipHint, 1.8)
	local hintScale = Instance.new("UIScale", skipHint)

	local infoWrap = Instance.new("Frame")
	infoWrap.Name = "RevealControls"
	infoWrap.BackgroundTransparency = 1
	infoWrap.AnchorPoint = Vector2.new(0.5, 1)
	infoWrap.Position = UDim2.fromScale(0.5, 0.965)
	infoWrap.Size = D(580, 184)
	infoWrap.Visible = false
	infoWrap.ZIndex = 16
	infoWrap.Parent = root
	local infoScale = Instance.new("UIScale", infoWrap)

	local function fitHud()
		local v = getViewportSize()
		infoScale.Scale = math.clamp(math.min((v.X * 0.92) / 580, (v.Y * 0.36) / 184), 0.34, 1.45)
		hintScale.Scale = math.clamp(math.min((v.X * 0.88) / 320, (v.Y * 0.08) / 30), 0.55, 1.25)
	end
	fitHud()
	local sizeConn = U.overlayGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHud)

	local badgeY = 0
	if autoDeleted then
		local delChip = U.pill(infoWrap, 200, 0, 180, 28, "FEE2E2", "EF4444")
		delChip.ZIndex = 17
		L(delChip, "AUTO-DELETED", 6, 2, 168, 24, 13, "B91C1C").Font = U.fonts.display
		badgeY = 32
	elseif isNewBest then
		local bestChip = U.pill(infoWrap, 212, 0, 156, 28, "FEF3C7", "F59E0B")
		bestChip.ZIndex = 17
		L(bestChip, "★ NEW BEST!", 6, 2, 144, 24, 13, "B45309").Font = U.fonts.display
		badgeY = 32
	end

	local tierPill = U.pill(infoWrap, 178, badgeY, 224, 30, tierHex, "FFFFFF")
	tierPill.ZIndex = 17
	local tierLbl = L(tierPill, string.upper(C.rarity[tier]) .. "  ·  +" .. C.bonus[id] .. "% IQ", 8, 2, 208, 26, 13, "FFFFFF")
	tierLbl.Font = U.fonts.display
	U.outline(tierLbl, 1.4)

	local nameShadow = L(infoWrap, C.pets[id], 12, badgeY + 37, 560, 44, 34, "090E1A")
	nameShadow.Font = U.fonts.display
	nameShadow.TextTransparency = 0.65
	nameShadow.ZIndex = 16
	local nameLbl = L(infoWrap, C.pets[id], 10, badgeY + 34, 560, 44, 34, "FFFFFF")
	nameLbl.Font = U.fonts.display
	nameLbl.ZIndex = 17
	U.outline(nameLbl, 2.5)

	local subLbl = L(infoWrap, if autoDeleted then "Filtered out by Auto-Delete" else "Added to your Pets!", 10, badgeY + 78, 560, 24, 15, if autoDeleted then "FCA5A5" else "CBD5E1")
	subLbl.Font = U.fonts.display
	subLbl.ZIndex = 17
	U.outline(subLbl, 1.4)

	local doneReadyAt = math.huge
	local canCloseByClick = false
	local actionBarY = badgeY + 114
	local focusBtn

	if d and send then
		local eggSpec = C.eggs[eggIdx]
		local canAgain = eggSpec ~= nil and d.wins >= eggSpec[2]
		local againBtn = B(
			infoWrap,
			"Hatch Again  ·  " .. C.f(eggSpec[2]) .. " Wins",
			10,
			actionBarY,
			270,
			54,
			if canAgain then U.gold else U.slate,
			function()
				if os.clock() < doneReadyAt then return end
				if canAgain then
					closeHatchOverlay()
					send("Hatch", eggIdx)
				else
					U.toast("Need " .. C.f(eggSpec[2]) .. " Wins", U.red)
				end
			end,
			{ font = U.fonts.display, textSize = 16, quiet = not canAgain, pillShape = true }
		)
		againBtn.ZIndex = 17
		if canAgain then
			U.setPulse(againBtn, true)
		end

		local canEquip = targetPet ~= nil and not targetPet.on
		local eqBtn = B(
			infoWrap,
			if canEquip then "Equip Pet" else "Collect",
			300,
			actionBarY,
			270,
			54,
			if canEquip then U.green else U.blue,
			function()
				if os.clock() < doneReadyAt then return end
				closeHatchOverlay()
				if canEquip then
					send("Toggle", targetPet.id)
				else
					U.mode = nil
				end
			end,
			{ font = U.fonts.display, textSize = 18, pillShape = true }
		)
		eqBtn.ZIndex = 17
		focusBtn = eqBtn
		if canEquip then
			U.setPulse(eqBtn, true)
		end
	else
		local okBtn = B(infoWrap, "Collect", 160, actionBarY, 260, 54, U.green, function()
			if os.clock() < doneReadyAt then return end
			closeHatchOverlay()
			U.mode = nil
		end, { font = U.fonts.display, textSize = 18, pillShape = true })
		okBtn.ZIndex = 17
		focusBtn = okBtn
	end

	local stage = if reduced then "revealed" else "drop"
	local elapsed = 0
	local chargeStart = 1.04
	local crackStart = 1.18
	local shakeStep = 0
	local burstFired = false
	local shardsReset = false
	local trauma = 0
	local fovCur = 42
	local cleanedUp = false
	local renderConn, inputConn

	local function cleanup()
		if cleanedUp then
			return
		end
		cleanedUp = true
		if activeHatchClose == cleanup then
			activeHatchClose = nil
		end
		if U.onClose == cleanup then
			U.onClose = nil
		end
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		if inputConn then
			inputConn:Disconnect()
			inputConn = nil
		end
		if sizeConn then
			sizeConn:Disconnect()
			sizeConn = nil
		end
		if U.mode == "Reveal" then
			U.mode = nil
		end
		if hudFrame and wasHudVisible then
			hudFrame.Visible = true
		end
		if okPrompts and PromptService and origPromptsEnabled ~= nil then
			pcall(function()
				PromptService.Enabled = origPromptsEnabled
			end)
		end
		if dof and dof.Parent then
			dof:Destroy()
		end
		if stageFolder and stageFolder.Parent then
			stageFolder:Destroy()
		end
		local curCam = workspace.CurrentCamera or worldCam
		if curCam then
			if origCamSubject ~= nil then
				pcall(function()
					curCam.CameraSubject = origCamSubject
				end)
			end
			if origCamType ~= nil then
				curCam.CameraType = origCamType
			end
			if origCamFov ~= nil then
				curCam.FieldOfView = origCamFov
			end
			if origCamCF ~= nil then
				curCam.CFrame = origCamCF
			end
		end
		if GuiService and GuiService.SelectedObject and root:IsAncestorOf(GuiService.SelectedObject) then
			GuiService.SelectedObject = nil
		end
		if root.Parent then
			root:Destroy()
		end
	end
	activeHatchClose = cleanup
	U.onClose = cleanup
	root.Destroying:Once(cleanup)

	local function triggerCrackFX()
		U.cue("launch")
		trauma = math.min(1, trauma + if tier >= 4 then 0.95 else 0.74)
		fovCur = if tier >= 4 then 54 else 50
		if chargeEmitter then
			chargeEmitter.Rate = 0
		end
		emitParticles(burstSparks, 30 + tier * 10)
		emitParticles(burstFlashGlow, 6)
		if auraEmitter and not reduced then
			auraEmitter.Rate = 10 + tier * 5
		end
		pedestalRim.Color = col(glowHex)
		pedestalRim.Transparency = 0.08
		pedestalInnerRing.Color = col(coreHex)
		pedestalInnerRing.Transparency = 0.15
		if coreLight then
			coreLight.Color = col("FFFFFF"):Lerp(col(glowHex), 0.32)
			coreLight.Brightness = if tier >= 4 then 13.5 else 10.5
			coreLight.Range = if tier >= 4 then 22 else 18
		end
		if not reduced then
			flashVeil.BackgroundTransparency = if tier >= 4 then 0.44 else 0.60
			U.tween(flashVeil, 0.22, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			shockRing3D.Transparency = 0.05
			shockRing3D.Size = Vector3.new(0.04, span * 0.55, span * 0.55)
		end
		if not shardsReset then
			shardsReset = true
			resetEggShards()
		end
	end

	local function showRevealUI()
		if burstFired then return end
		burstFired = true
		skipHint.Visible = false
		infoWrap.Visible = true
		if focusBtn then U.focus(focusBtn) end
		doneReadyAt = os.clock() + 0.12
		canCloseByClick = true
		U.cue("hatch")
		U.sound(if tier >= 4 then 2.15 else 1.9)
		U.burst(14 + tier * 6)
		if not reduced then
			local baseSc = infoScale.Scale
			infoScale.Scale = baseSc * 0.75
			U.tween(infoScale, 0.24, { Scale = baseSc }, Enum.EasingStyle.Back)
		end
	end

	if reduced then
		eggModel:Destroy()
		petModel.Parent = stageFolder
		petModel:PivotTo(stageCF * CFrame.new(0, petRestY, 0) * CFrame.Angles(0, 0.38, 0))
		if petCtrl then
			petCtrl(0, 0, true)
		end
		setWorldCamera(0.58, 0.92, 42, Vector3.zero)
		showRevealUI()
	else
		eggModel.Parent = stageFolder
		applyEggTransform(5.2, 0.08, -0.35, 0.14, 1, 0, 0)
		setWorldCamera(0.60, 1.06, 42, Vector3.zero)
	end

	local function skipToCrack()
		if stage == "drop" or stage == "shake" or stage == "charge" then
			stage = "crack"
			elapsed = crackStart
			triggerCrackFX()
			petModel.Parent = stageFolder
		elseif canCloseByClick and os.clock() >= doneReadyAt then
			closeHatchOverlay()
		end
	end

	scrim.Activated:Connect(skipToCrack)
	inputConn = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		local k = input.KeyCode
		if k == Enum.KeyCode.Space or k == Enum.KeyCode.Return or k == Enum.KeyCode.ButtonA or k == Enum.KeyCode.E then
			skipToCrack()
		elseif k == Enum.KeyCode.Escape or k == Enum.KeyCode.ButtonB then
			closeHatchOverlay()
		end
	end)

	local startY = petRestY - 0.28
	local peakY = petRestY + span * 0.88 + 0.45

	renderConn = RunService.RenderStepped:Connect(function(dt)
		if not root.Parent or not stageFolder.Parent or U.mode ~= "Reveal" then
			closeHatchOverlay()
			return
		end
		if reduced then
			return
		end
		local stepDt = math.min(dt, 0.05)
		elapsed += stepDt
		trauma = math.max(0, trauma - stepDt * 1.9)
		local shakePow = if allowShake then trauma * trauma else 0
		local shakeCam = Vector3.new(
			math.sin(elapsed * 53) * 0.24 * shakePow,
			math.cos(elapsed * 67) * 0.20 * shakePow,
			0
		)

		if stage == "drop" then
			local u = math.clamp(elapsed / 0.24, 0, 1)
			local y, sy
			if u < 0.62 then
				local f = u / 0.62
				y = 5.2 * (1 - f * f)
				sy = 1 + 0.24 * f
			else
				local b = (u - 0.62) / 0.38
				y = math.sin(b * math.pi) * 0.42
				sy = 1 - 0.28 * math.sin((1 - b) * math.pi * 0.5)
			end
			if u >= 0.62 and shakeStep == 0 then
				shakeStep = 1
				trauma = math.min(1, trauma + 0.32)
				U.cue("tap")
				emitParticles(chargeEmitter, 10)
				if coreLight then
					coreLight.Brightness = 1.9
				end
			end
			if coreLight and shakeStep == 1 then
				coreLight.Brightness += (0.95 - coreLight.Brightness) * math.min(1, stepDt * 10)
			end
			applyEggTransform(y, (1 - u) * 0.08, -0.35 + u * 0.35, (1 - u) * 0.14, sy, 0, 0)
			local dropFactor = math.clamp(1 - y * 0.10, 0.45, 1)
			setShadowScale((1 / math.sqrt(sy)) * dropFactor, 0.46 + (1 - dropFactor) * 0.36)
			setWorldCamera(0.60, 1.06, 42, shakeCam)
			if elapsed >= 0.24 then
				stage = "shake"
			end
		elseif stage == "shake" then
			local st = elapsed - 0.24
			local hop, sy, tiltZ, tiltY, tiltX, heat, seam = 0, 1, 0, 0, 0, 0, 0
			if st < 0.26 then
				local w = st / 0.26
				local arc = math.sin(w * math.pi)
				hop = arc * 0.42
				sy = if w < 0.18 then (1 - 0.16 * (w / 0.18)) else (1 + 0.14 * arc - 0.14 * math.max(0, w - 0.85) / 0.15)
				tiltZ = math.sin(w * math.pi * 2) * 0.28
				heat, seam = 0.08 + w * 0.12, 0.25 + w * 0.25
				if shakeStep < 2 then
					shakeStep = 2
					trauma = math.min(1, trauma + 0.22)
					U.sound(0.95)
					emitParticles(chargeEmitter, 8)
					if chargeEmitter then
						chargeEmitter.Rate = 10
					end
				end
				if coreLight then
					coreLight.Brightness = 1.2 + 1.3 * arc
					coreLight.Range = 8.5 + 1.5 * arc
				end
			elseif st < 0.52 then
				local w = (st - 0.26) / 0.26
				local arc = math.sin(w * math.pi)
				hop = arc * 0.66
				sy = if w < 0.16 then (1 - 0.18 * (w / 0.16)) else (1 + 0.18 * arc - 0.16 * math.max(0, w - 0.86) / 0.14)
				tiltZ = -math.sin(w * math.pi * 2.5) * 0.38
				tiltY = math.sin(w * math.pi) * 0.26
				heat, seam = 0.20 + w * 0.18, 0.50 + w * 0.25
				if shakeStep < 3 then
					shakeStep = 3
					trauma = math.min(1, trauma + 0.32)
					U.sound(1.14)
					emitParticles(chargeEmitter, 14)
					if chargeEmitter then
						chargeEmitter.Rate = 22
					end
				end
				if coreLight then
					coreLight.Color = col("FACC15"):Lerp(col(glowHex), 0.5)
					coreLight.Brightness = 2.0 + 2.0 * arc
					coreLight.Range = 10 + 2.0 * arc
				end
			else
				local w = math.clamp((st - 0.52) / 0.28, 0, 1)
				local arc = math.sin(w * math.pi)
				hop = arc * 0.96
				sy = 1 + 0.22 * arc
				tiltZ = math.sin(w * math.pi * 4) * 0.46
				tiltX = math.cos(w * math.pi * 3) * 0.14
				heat, seam = 0.38 + w * 0.20, 0.75 + w * 0.20
				if shakeStep < 4 then
					shakeStep = 4
					trauma = math.min(1, trauma + 0.42)
					U.sound(1.38)
					emitParticles(chargeEmitter, 22)
					if chargeEmitter then
						chargeEmitter.Rate = 36
					end
					pedestalRim.Color = col("FACC15"):Lerp(col(glowHex), 0.65)
				end
				if coreLight then
					coreLight.Color = col(glowHex)
					coreLight.Brightness = 3.2 + 2.4 * arc
					coreLight.Range = 11.5 + 2.5 * arc
				end
			end
			applyEggTransform(hop, tiltX, tiltY, tiltZ, sy, heat, seam)
			setShadowScale(math.max(0.72, 1 - hop * 0.22) * (1 / math.sqrt(sy)), 0.46 + hop * 0.18)
			fovCur = 42 - 2.5 * math.clamp(st / 0.80, 0, 1)
			setWorldCamera(0.65, 1.0, fovCur, shakeCam)
			if elapsed >= chargeStart then
				stage = "charge"
				if chargeEmitter then
					chargeEmitter.Rate = 58
				end
			end
		elseif stage == "charge" then
			local cu = math.clamp((elapsed - chargeStart) / (crackStart - chargeStart), 0, 1)
			local coil = math.sin(cu * math.pi * 0.5)
			local sy = 1 - 0.30 * coil
			local jit = Vector3.new(math.sin(elapsed * 95) * 0.08 * cu, 0, math.cos(elapsed * 89) * 0.08 * cu)
			applyEggTransform(-0.06 * coil, jit.X, 0, jit.Z + math.sin(elapsed * 75) * 0.18 * coil, sy, 0.58 + 0.36 * cu, 1)
			setShadowScale(1 / math.sqrt(sy), 0.40)
			if coreLight then
				coreLight.Color = col(glowHex):Lerp(col(coreHex), coil)
				coreLight.Brightness = 5.4 + 3.2 * coil + math.sin(elapsed * 80) * 0.6
				coreLight.Range = 14 + 3 * coil
			end
			pedestalRim.Transparency = 0.22 - 0.16 * coil
			fovCur = 39.5 - 4.5 * coil
			setWorldCamera(0.62, 1 - 0.06 * coil, fovCur, shakeCam)
			if elapsed >= crackStart then
				stage = "crack"
				triggerCrackFX()
				petModel.Parent = stageFolder
			end
		elseif stage == "crack" then
			local ct = elapsed - crackStart
			fovCur += (42 - fovCur) * (1 - math.exp(-12 * stepDt))

			if shockRing3D.Transparency < 1 then
				local ru = math.clamp(ct / 0.38, 0, 1)
				local rEase = 1 - (1 - ru) * (1 - ru)
				local rDiam = span * (0.55 + 3.35 * rEase)
				shockRing3D.Size = Vector3.new(0.04 * (1 - ru * 0.6), rDiam, rDiam)
				shockRing3D.Transparency = math.clamp(0.05 + ru * 0.95, 0, 1)
			end

			if coreLight then
				coreLight.Brightness += (2.1 - coreLight.Brightness) * (1 - math.exp(-8 * stepDt))
				coreLight.Range += (13 - coreLight.Range) * (1 - math.exp(-8 * stepDt))
				coreLight.Color = coreLight.Color:Lerp(col(glowHex), 1 - math.exp(-7 * stepDt))
			end

			if eggModel.Parent then
				local eu = math.clamp(ct / 0.44, 0, 1)
				local ease = 1 - (1 - eu) * (1 - eu)
				for _, item in crownParts do
					item.part.CFrame = stageCF
						* CFrame.new(item.vx * ease * 1.9, ease * 4.9, item.vz * ease * 1.3)
						* CFrame.Angles(ease * 1.05, ease * 2.4, ease * item.spin * 0.4)
						* item.cf
					item.part.Transparency = math.clamp(eu * 1.28, 0, 1)
				end
				for _, item in baseParts do
					item.part.CFrame = stageCF
						* CFrame.new(item.vx * ease * 1.6, -ease * 2.6, item.vz * ease * 1.2)
						* CFrame.Angles(-ease * 0.35, -ease * 0.65, ease * item.vx * 0.35)
						* item.cf
					item.part.Transparency = math.clamp(eu * 1.35, 0, 1)
				end
				for _, sItem in seamLights do
					sItem.part.Transparency = 1
				end
				if eu >= 1 then
					eggModel:Destroy()
				end
			end

			local pu = math.clamp(ct / 0.56, 0, 1)
			local py, pSpin, pPitch
			if pu < 0.46 then
				local f = pu / 0.46
				local rise = math.sin(f * math.pi * 0.5)
				py = startY + (peakY - startY) * rise
				pSpin = (1 - f) * math.pi * 2 + 0.38
				pPitch = 0.22 * math.sin(f * math.pi)
			else
				local f = (pu - 0.46) / 0.54
				if f < 0.58 then
					local dwn = f / 0.58
					py = petRestY + (peakY - petRestY) * (1 - dwn * dwn)
				else
					local b = (f - 0.58) / 0.42
					py = petRestY + math.sin(b * math.pi) * (span * 0.22)
				end
				pSpin = 0.38 + math.sin(f * math.pi) * 0.08
				pPitch = -0.09 * math.sin(f * math.pi * 2)
			end
			petModel:PivotTo(stageCF * CFrame.new(0, py, 0) * CFrame.Angles(pPitch, pSpin, 0))
			if petCtrl then
				petCtrl(ct, 0.85, false)
			end
			local liftNorm = math.clamp((py - petRestY) / math.max(0.5, span), 0, 1)
			setShadowScale(1 - 0.32 * liftNorm, 0.44 + 0.26 * liftNorm)

			local pull = math.sin(math.min(1, ct / 0.35) * math.pi * 0.5)
			setWorldCamera(0.50 + 0.14 * pull, 1 - 0.08 * pull, fovCur, shakeCam)

			if pu >= 0.58 and not burstFired then
				showRevealUI()
			end
			if pu >= 1 then
				stage = "revealed"
				shockRing3D.Transparency = 1
			end
		elseif stage == "revealed" then
			local rt = elapsed - (crackStart + 0.56)
			fovCur += (42 - fovCur) * (1 - math.exp(-10 * stepDt))
			local yaw = 0.38 + math.sin(rt * 1.45) * 0.48 + rt * 0.42
			local bob = math.sin(rt * 2.8) * 0.09
			petModel:PivotTo(stageCF * CFrame.new(0, petRestY + bob, 0) * CFrame.Angles(0, yaw, 0))
			if petCtrl then
				petCtrl(rt + 0.56, 0.35, false)
			end
			local ovalScale = 1 - bob * 0.45
			setShadowScale(ovalScale, 0.46 + bob * 0.35)
			if coreLight then
				coreLight.Brightness = 1.85 + 0.35 * math.sin(rt * 2.6)
				coreLight.Range = 13 + 0.8 * math.sin(rt * 2.6)
			end
			pedestalRim.Transparency = 0.10 + 0.08 * math.sin(rt * 2.4)
			setWorldCamera(0.58, 0.92, fovCur, shakeCam)
		end
	end)
end

function M.mountEggBillboards(map, profile)
	local p = Players.LocalPlayer
	local pGui = p and (p:FindFirstChild("PlayerGui") or p:WaitForChild("PlayerGui"))
	if not pGui then
		return function() end
	end

	local prevFolder = pGui:FindFirstChild("EggOddsBillboards")
	if prevFolder then
		prevFolder:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "EggOddsBillboards"
	folder.Parent = pGui

	local prevAnchors = workspace:FindFirstChild("EggBoardAnchors")
	if prevAnchors then
		prevAnchors:Destroy()
	end
	local anchorFolder = Instance.new("Folder")
	anchorFolder.Name = "EggBoardAnchors"
	anchorFolder.Parent = workspace

	local boards = {}

	local function makeBox(parent, x, y, w, h, colorHex, cornerScale, z, strokeHex, strokeThick)
		local f = Instance.new("Frame")
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.BackgroundColor3 = col(colorHex)
		f.BorderSizePixel = 0
		f.ZIndex = z or 1
		f.Parent = parent
		if cornerScale and cornerScale > 0 then
			local rc = Instance.new("UICorner")
			rc.CornerRadius = UDim.new(cornerScale, 0)
			rc.Parent = f
		end
		if strokeHex then
			U.stroke(f, strokeHex, strokeThick or 2, 0)
		end
		return f
	end

	local function addBoardStuds(parent, parentW, parentH, tileStuds, cornerScale, z, alpha, tintHex)
		local id = U.atlases and U.atlases.studUI
		if not id or id == "" then
			return
		end
		local img = Instance.new("ImageLabel")
		img.Name = "StudPattern"
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.Size = UDim2.fromScale(1, 1)
		img.Image = id
		img.ScaleType = Enum.ScaleType.Tile
		img.TileSize = UDim2.fromScale(tileStuds / math.max(0.2, parentW), tileStuds / math.max(0.2, parentH))
		img.ImageTransparency = alpha or 0.42
		img.ImageColor3 = col(tintHex or "FFFFFF")
		img.ZIndex = z or 2
		if cornerScale and cornerScale > 0 then
			local rc = Instance.new("UICorner")
			rc.CornerRadius = UDim.new(cornerScale, 0)
			rc.Parent = img
		end
		img.Parent = parent
	end

	local function makeText(parent, txt, x, y, w, h, colorHex, alignX, z, outlineThick, maxSz)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.fromScale(x, y)
		lbl.Size = UDim2.fromScale(w, h)
		lbl.Text = txt
		lbl.TextScaled = true
		lbl.Font = U.fonts.display
		lbl.TextColor3 = col(colorHex)
		lbl.TextXAlignment = alignX or Enum.TextXAlignment.Center
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.ZIndex = z or 3
		lbl.Parent = parent
		local con = Instance.new("UITextSizeConstraint")
		con.MinTextSize = 6
		con.MaxTextSize = maxSz or 56
		con.Parent = lbl
		if outlineThick and outlineThick > 0 then
			U.outline(lbl, outlineThick, "090E1A")
		end
		return lbl
	end

	local function addScalePetViewport(parent, petId, x, y, w, h, aspect, z, university, list)
		local vp = Instance.new("ViewportFrame")
		vp.Position = UDim2.fromScale(x, y)
		vp.Size = UDim2.fromScale(w, h)
		vp.BackgroundTransparency = 1
		vp.Ambient = col("DCE6F4")
		vp.LightColor = col("FFFFFF")
		vp.LightDirection = Vector3.new(-1, -1.2, -1)
		vp.ZIndex = z or 4
		vp.Parent = parent

		local cam = Instance.new("Camera", vp)
		cam.FieldOfView = 42
		vp.CurrentCamera = cam

		local m = A.pet(nil, petId, university)
		m.Parent = vp
		local cf, size = m:GetBoundingBox()
		local fitY = math.max(size.Y, size.X / math.max(0.65, aspect or 1.4), size.Z)
		local dist = fitY * 1.28
		local a = math.atan2(-0.42, -1)
		local center = cf.Position
		cam.CFrame = CFrame.lookAt(
			center + Vector3.new(math.sin(a) * math.sqrt(1.1764) * dist, 0.22 * dist, math.cos(a) * math.sqrt(1.1764) * dist),
			center
		)
		if list then
			table.insert(list, { cam = cam, center = center, dist = dist, baseAng = a })
		end
		return vp
	end

	local function createBoard(idx, isPass)
		task.spawn(function()
			local hatchery = map:WaitForChild("Hatchery", 10)
			local anchorName, standName, eggTitle, accentHex, passSpec, stdSpec
			if isPass then
				passSpec = C.passEggs[idx]
				anchorName = passSpec.key
				standName = passSpec.name
				passSpec = C.passPet(profile,passSpec)
				eggTitle = passSpec.name .. " Egg"
				accentHex = passSpec.color
			else
				stdSpec = C.eggs[idx]
				anchorName = "Egg" .. idx
				standName = stdSpec[1]
				eggTitle = stdSpec[1] .. " Egg"
				accentHex = ({ U.blue, "0EA5E9", U.purple })[idx] or U.blue
			end

			local triggerAnchor = map:FindFirstChild(anchorName)
				or (passSpec and passSpec.anchor and map:FindFirstChild(passSpec.anchor))
			local oldBb = triggerAnchor and triggerAnchor:FindFirstChild("BillboardGui")

			local stand = hatchery and hatchery:WaitForChild(standName, 10)
			local bandPart = stand and stand:FindFirstChild("Band")
			local footPart = stand and stand:FindFirstChild("Foot")
			local baseCenter = if bandPart
				then bandPart.CFrame.Position
				elseif footPart then footPart.CFrame.Position
				elseif triggerAnchor then triggerAnchor.CFrame.Position
				else nil
			if not baseCenter or not folder.Parent then
				return
			end

			local topY = baseCenter.Y + 3.2
			if stand then
				for _, part in stand:GetDescendants() do
					if part:IsA("BasePart") then
						local cf = part.CFrame
						local halfY = (
							math.abs(cf.RightVector.Y) * part.Size.X
							+ math.abs(cf.UpVector.Y) * part.Size.Y
							+ math.abs(cf.LookVector.Y) * part.Size.Z
						) * 0.5
						topY = math.max(topY, cf.Position.Y + halfY)
					end
				end
			end

			local bbW, bbH = 8.4, 5.2
			local anchor = Instance.new("Part")
			anchor.Name = "EggAnchor_" .. standName
			anchor.Anchored = true
			anchor.CanCollide = false
			anchor.CanTouch = false
			anchor.CanQuery = false
			anchor.CastShadow = false
			anchor.Transparency = 1
			anchor.Size = Vector3.new(0.2, 0.2, 0.2)
			anchor.CFrame = CFrame.new(baseCenter.X, topY + 0.75 + bbH * 0.5, baseCenter.Z)
			anchor.Parent = anchorFolder

			local focusZ = if triggerAnchor then (baseCenter.Z + triggerAnchor.CFrame.Position.Z) * 0.5 else baseCenter.Z
			local focusPos = Vector3.new(baseCenter.X, 3, focusZ)

			local entryVps = {}
			local bb = Instance.new("BillboardGui")
			bb.Name = "EggOdds_" .. standName
			bb.Adornee = anchor
			bb.Size = UDim2.fromScale(bbW, bbH)
			bb.StudsOffset = Vector3.zero
			bb.StudsOffsetWorldSpace = Vector3.zero
			bb.MaxDistance = 95
			bb.LightInfluence = 0
			bb.AlwaysOnTop = false
			bb.Active = false
			bb.Enabled = false
			bb.ResetOnSpawn = false
			bb.Parent = folder

			local shadow = makeBox(bb, 0.035, 0.055, 0.94, 0.92, "090E1A", 0.08, 1)
			shadow.BackgroundTransparency = 0.72

			local card = makeBox(bb, 0.02, 0.02, 0.96, 0.92, "F8FAFF", 0.08, 2, U.ink, 2.4)
			card.ClipsDescendants = true

			local header = makeBox(card, 0, 0, 1, 0.19, "EFF4FF", 0.07, 3)
			addBoardStuds(header, bbW * 0.96, bbH * 0.92 * 0.19, 0.52, 0.07, 3, 0.78, "8BA0C4")
			makeBox(card, 0, 0.185, 1, 0.012, "CBD5E1", 0, 3)
			makeText(header, eggTitle, 0.04, 0.14, 0.52, 0.72, U.ink, Enum.TextXAlignment.Left, 4, 0, 40)

			local pricePill = makeBox(header, 0.58, 0.14, 0.38, 0.72, if isPass then accentHex else "475569", 0.5, 4, U.ink, 1.8)
			local priceLbl = makeText(
				pricePill,
				if isPass then (if C.passPrices and C.passPrices[passSpec.key] then C.passPrices[passSpec.key] .. " R$" else "ROBUX") else C.f(stdSpec[2]) .. " Wins",
				0.08,
				0.10,
				0.84,
				0.80,
				"FFFFFF",
				Enum.TextXAlignment.Center,
				5,
				1.6,
				32
			)

			local body = makeBox(card, 0.03, 0.215, 0.94, 0.635, "E2E8F0", 0.07, 3, "CBD5E1", 1.5)
			body.ClipsDescendants = true
			local bodyW, bodyH = bbW * 0.96 * 0.94, bbH * 0.92 * 0.635
			addBoardStuds(body, bodyW, bodyH, 0.62, 0.07, 3, 0.76, "7B8EB0")

			if isPass then
				local tileBg = col("FFFFFF"):Lerp(col(accentHex), 0.16):ToHex()
				local leftTile = makeBox(body, 0.03, 0.07, 0.42, 0.86, tileBg, 0.10, 4, accentHex, 2.2)
				addBoardStuds(leftTile, bodyW * 0.42, bodyH * 0.86, 0.52, 0.10, 4, 0.48, "FFFFFF")
				local oval = makeBox(leftTile, 0.22, 0.66, 0.56, 0.14, "090E1A", 0.5, 4)
				oval.BackgroundTransparency = 0.78
				addScalePetViewport(leftTile, passSpec.kind, 0.08, 0.05, 0.84, 0.68, 1.35, 5, passSpec.university, entryVps)
				local pctPill = makeBox(leftTile, 0.14, 0.74, 0.72, 0.21, accentHex, 0.5, 5, U.ink, 1.6)
				makeText(pctPill, "100%", 0.06, 0.06, 0.88, 0.88, "FFFFFF", Enum.TextXAlignment.Center, 6, 1.8, 34)

				local rightPanel = makeBox(body, 0.48, 0.07, 0.49, 0.86, "FFFFFF", 0.09, 4, "CBD5E1", 1.5)
				local tagPill = makeBox(rightPanel, 0.08, 0.10, 0.84, 0.22, accentHex, 0.5, 5)
				makeText(tagPill, "EXCLUSIVE PASS", 0.06, 0.08, 0.88, 0.84, "FFFFFF", Enum.TextXAlignment.Center, 6, 1.4, 24)
				makeText(rightPanel, C.petName(passSpec), 0.08, 0.36, 0.84, 0.24, U.ink, Enum.TextXAlignment.Left, 5, 0, 34)
				makeText(
					rightPanel,
					"+" .. C.f(C.petBonus(passSpec)) .. "% IQ",
					0.08,
					0.60,
					0.84,
					0.19,
					"D97706",
					Enum.TextXAlignment.Left,
					5,
					0,
					28
				)
				makeText(rightPanel, "Guaranteed Bonus Slot", 0.08, 0.80, 0.84, 0.14, "64748B", Enum.TextXAlignment.Left, 5, 0, 18)
			else
				local slots = {
					{ 0.025, 0.045 },
					{ 0.3475, 0.045 },
					{ 0.67, 0.045 },
					{ 0.025, 0.515 },
					{ 0.3475, 0.515 },
					{ 0.67, 0.515 },
				}
				for tier, pct in C.odds do
					local petId = (idx - 1) * #C.odds + tier
					local tierHex = TIER_GLOW[tier] or U.blue
					local frameHex = if tier == 1 then "64748B" else tierHex
					local tintHex = col("FFFFFF"):Lerp(col(frameHex), if tier == 1 then 0.10 else 0.18):ToHex()
					local xy = slots[tier]
					local slot = makeBox(body, xy[1], xy[2], 0.305, 0.44, tintHex, 0.12, 4, frameHex, 2.0)
					addBoardStuds(slot, bodyW * 0.305, bodyH * 0.44, 0.48, 0.12, 4, 0.48, "FFFFFF")

					local oval = makeBox(slot, 0.24, 0.58, 0.52, 0.12, "090E1A", 0.5, 4)
					oval.BackgroundTransparency = 0.78
					addScalePetViewport(slot, petId, 0.10, 0.04, 0.80, 0.65, 1.55, 5, nil, entryVps)

					local bonusBadge = makeBox(slot, 0.05, 0.05, 0.46, 0.20, "0F172A", 0.5, 5)
					bonusBadge.BackgroundTransparency = 0.22
					makeText(
						bonusBadge,
						"+" .. C.f(C.bonus[petId] or 0) .. "%",
						0.06,
						0.06,
						0.88,
						0.88,
						"FEF08A",
						Enum.TextXAlignment.Center,
						6,
						0,
						18
					)

					local chancePill = makeBox(slot, 0.10, 0.69, 0.80, 0.26, frameHex, 0.5, 5, "0F172A", 1.5)
					makeText(
						chancePill,
						pct .. "%",
						0.06,
						0.04,
						0.88,
						0.92,
						"FFFFFF",
						Enum.TextXAlignment.Center,
						6,
						1.8,
						32
					)
				end
			end

			local footPill = makeBox(card, 0.22, 0.87, 0.56, 0.105, "1E293B", 0.5, 4)
			local footLbl = makeText(
				footPill,
				if U.usesTouch() then "Tap Prompt to Open" else "Press [F] to Hatch",
				0.06,
				0.08,
				0.88,
				0.84,
				"FFFFFF",
				Enum.TextXAlignment.Center,
				5,
				1.2,
				22
			)

			table.insert(boards, {
				bb = bb,
				oldBb = if oldBb and oldBb:IsA("BillboardGui") then oldBb else nil,
				anchor = anchor,
				focusPos = focusPos,
				bbW = bbW,
				bbH = bbH,
				active = false,
				lod = "sleep",
				body = body,
				viewports = entryVps,
				isPass = isPass,
				spec = passSpec or stdSpec,
				accentHex = accentHex,
				pricePill = pricePill,
				priceLbl = priceLbl,
				footPill = footPill,
				footLbl = footLbl,
			})
		end)
	end

	for i = 1, #C.eggs do
		createBoard(i, false)
	end
	for i = 1, #C.passEggs do
		createBoard(i, true)
	end

	local activeSpinEntry = nil
	local spinAngle, lodAcc = 0, 0
	local lodConn = RunService.RenderStepped:Connect(function(dt)
		if not folder.Parent then
			return
		end
		if not activeSpinEntry or not activeSpinEntry.active or activeSpinEntry.lod ~= "near_spin" or U.isReduced() then
			return
		end
		lodAcc += dt
		if lodAcc < 0.055 then
			return
		end
		local stepDt = lodAcc
		lodAcc = 0
		spinAngle = (spinAngle + stepDt * 1.15) % (math.pi * 2)
		for _, vpInfo in activeSpinEntry.viewports do
			local a = vpInfo.baseAng + spinAngle
			vpInfo.cam.CFrame = CFrame.lookAt(
				vpInfo.center + Vector3.new(math.sin(a) * math.sqrt(1.1764) * vpInfo.dist, 0.22 * vpInfo.dist, math.cos(a) * math.sqrt(1.1764) * vpInfo.dist),
				vpInfo.center
			)
		end
	end)
	folder.Destroying:Once(function()
		lodConn:Disconnect()
	end)

	return function(d, playerPos, hidden)
		local bestEntry = nil
		local bestDist = 13.5
		if not hidden and playerPos then
			for _, entry in boards do
				local fp = entry.focusPos
				if math.abs(playerPos.Y - fp.Y) <= 14 then
					local dx = playerPos.X - fp.X
					local dz = playerPos.Z - fp.Z
					local dist = math.sqrt(dx * dx + dz * dz)
					if dist <= bestDist then
						bestDist = dist
						bestEntry = entry
					end
				end
			end
		end

		activeSpinEntry = nil
		local touch = U.usesTouch()
		local bbScale = if U.computeLayout then U.computeLayout(U.gui).billboardScale else 1
		for _, entry in boards do
			local dist = if playerPos then (playerPos - entry.focusPos).Magnitude else 999
			local lod = if hidden or not playerPos or dist > 95
				then "sleep"
				elseif dist > 42 then "mid"
				elseif dist <= 24 then "near_spin"
				else "near"
			entry.lod = lod
			if entry.body and entry.body.Parent then
				entry.body.Visible = lod ~= "mid"
			end

			local show = entry == bestEntry and lod ~= "sleep"
			if show and lod == "near_spin" then
				activeSpinEntry = entry
			end
			if entry.active ~= show or (show and entry.lastScale ~= bbScale) then
				local newlyShown = show and not entry.active
				entry.active = show
				entry.lastScale = bbScale
				if entry.bb and entry.bb.Parent then
					entry.bb.Enabled = show
					if show then
						local tw = entry.bbW * bbScale
						local th = entry.bbH * bbScale
						if newlyShown and not U.isReduced() then
							entry.bb.Size = UDim2.fromScale(tw * 0.86, th * 0.86)
							U.tween(entry.bb, 0.16, { Size = UDim2.fromScale(tw, th) }, Enum.EasingStyle.Back)
						else
							entry.bb.Size = UDim2.fromScale(tw, th)
						end
					end
				end
				if entry.oldBb and entry.oldBb.Parent then
					entry.oldBb.Enabled = not show and not hidden
				end
			end

			if show and d then
				if entry.isPass then
					local owned = C.has(d, entry.spec.key)
					entry.pricePill.BackgroundColor3 = col(if owned then U.green else entry.accentHex)
					entry.priceLbl.Text = if owned
						then "OWNED"
						elseif C.passPrices and C.passPrices[entry.spec.key] then C.passPrices[entry.spec.key] .. " R$"
						else "ROBUX"
					entry.footPill.BackgroundColor3 = col(if owned then U.green else "1E293B")
					entry.footLbl.Text = if owned
						then "Pass Owned · Bonus Active"
						elseif touch then "Tap Prompt to View"
						else "Press [F] to View"
				else
					local cost = entry.spec[2]
					local ready = d.wins >= cost
					entry.pricePill.BackgroundColor3 = col(if ready then U.green else "475569")
					entry.priceLbl.Text = C.f(cost) .. " Wins"
					entry.footPill.BackgroundColor3 = col(if ready then U.green else "1E293B")
					entry.footLbl.Text = if ready
						then (if touch then "Ready! Tap Prompt" else "Ready! Press [F]")
						elseif touch then "Tap Prompt to Open"
						else "Need " .. C.f(cost - d.wins) .. " more Wins"
				end
			end
		end
	end
end

return M
