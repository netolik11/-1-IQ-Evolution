local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local P = Players.LocalPlayer
local playerGui = P:WaitForChild("PlayerGui")
local col = Color3.fromHex
local D = UDim2.fromOffset

pcall(function()
	GuiService.AutoSelectGuiEnabled = false
end)

local U = {
	-- Sunny Sky Academy palette: Porcelain paper + Deep Varsity Ink + Jewel Accents
	navy = "F8FAFF", -- bright porcelain surface for panels & HUD pills
	panelTop = "EFF4FF",
	cardBg = "FFFFFF", -- clean elevated card on light porcelain sheet
	cardAlt = "EAF1FF", -- soft sky tint container
	track = "DDE6F7", -- calm light track
	ink = "162342", -- crisp varsity ink for text & strokes
	blue = "2575FC",
	green = "14CB7C",
	red = "F43F5E",
	pink = "EC4899",
	purple = "8B5CF6",
	gold = "FFC72C",
	cyan = "0EA5E9",
	teal = "0EA5A4",
	slate = "CBD5E1", -- clean light cool slate for inactive controls
	borderPrimary = "2575FC",
	borderGold = "F59E0B",
	borderSubtle = "CBD8EE",
	borderDark = "162342",
	textPrimary = "FFFFFF",
	textSecondary = "475569",
	textMuted = "64748B",
	rarity = { "64748B", "10B981", "0EA5E9", "8B5CF6", "F59E0B", "F43F5E" },
	settings = { Sound = 3, Music = 2, Shake = true },
	fonts = {
		display = Enum.Font.GothamBlack,
		body = Enum.Font.GothamBold,
		chalk = Enum.Font.Kalam,
	},
	glyphs = {
		brain = "🧠",
		book = "📖",
		trophy = "🏆",
		grad = "🎓",
		shirt = "👕",
		paw = "🐾",
		egg = "🥚",
		sparkles = "⚡",
		gift = "🎁",
		gear = "⚙",
		clock = "⏱",
		check = "✓",
		alert = "!",
		star = "★",
		vip = "👑",
		training = "⚡",
	},
	-- Sprite sheets & atlases (<= 1024px) loaded from assets/icons and assets/ui
	iconSheet = "rbxassetid://99905115027519",
	atlases = {
		icons = "rbxassetid://99905115027519",
		iconsExtra = "rbxassetid://73897705914228",
		buttonsSquare = "rbxassetid://140733593736109",
		buttonsWide = "rbxassetid://92284554596960",
		buttonsAnswers = "rbxassetid://95160153175421",
		windows1 = "rbxassetid://82964993670547",
		windows2 = "rbxassetid://83573929216342",
		windows3 = "rbxassetid://124704918545806",
		windowsEggs = "rbxassetid://131517943091712",
		hudExtra = "rbxassetid://103197646683599",
		cardPanel = "rbxassetid://90707604893272",
		studUI = "rbxassetid://117370776208417",
		levelBanner = "rbxassetid://79951524681138",
	},
	iconAssets = {
		brain = "",
		trophy = "",
		book = "",
		shirt = "",
		paw = "",
		egg = "",
		sparkles = "",
		gift = "",
		gear = "",
		vip = "",
		training = "",
	},
}

local SPRITE_CELLS = {
	-- Tight trimmed pixel bounds per cell on 960x960 AcademyIconsSheet & 512x256 AcademyIconsExtra
	brain = { "icons", 18, 31, 284, 258 },
	trophy = { "icons", 340, 18, 280, 284 },
	book = { "icons", 658, 28, 284, 263 },
	shirt = { "icons", 18, 342, 284, 275 },
	paw = { "icons", 338, 342, 284, 276 },
	egg = { "icons", 684, 338, 232, 284 },
	sparkles = { "icons", 34, 658, 251, 284 },
	gift = { "icons", 343, 658, 273, 284 },
	gear = { "icons", 659, 658, 281, 284 },
	vip = { "iconsExtra", 12, 29, 232, 197 },
	training = { "iconsExtra", 268, 15, 232, 226 },
}
local ICON_ALIASES = {
	pets = "paw",
	eggs = "egg",
	rebirth = "sparkles",
	rewards = "gift",
	settings = "gear",
}

local BUTTON_RECTS = {
	-- Crop built-in JPEG outer rims so Face's UICorner + UIStroke render crisp edges
	skins = { "buttonsSquare", 16, 16, 476, 476, false },
	pets = { "buttonsSquare", 534, 18, 472, 472, false },
	eggs = { "buttonsSquare", 20, 536, 468, 468, false },
	settings = { "buttonsSquare", 604, 604, 332, 332, false },
	study = { "buttonsWide", 4, 4, 1016, 186, true },
	pass_buy = { "buttonsWide", 64, 236, 895, 252, true },
	rebirth = { "buttonsWide", 150, 516, 724, 220, false },
	rewards = { "buttonsWide", 156, 786, 712, 208, false },
	answer1 = { "buttonsAnswers", 4, 15, 1016, 221, true },
	answer2 = { "buttonsAnswers", 4, 271, 1015, 221, true },
	answer3 = { "buttonsAnswers", 4, 527, 1015, 221, true },
	answer4 = { "buttonsAnswers", 4, 783, 1016, 221, true },
	-- Borderless rectangular gloss fills extracted from atlases for modal buttons of any size
	study_fill = { "buttonsWide", 110, 20, 804, 150, false },
	gold_fill = { "buttonsWide", 170, 258, 684, 204, false },
	blue_fill = { "buttonsAnswers", 120, 32, 784, 180, false },
	purple_fill = { "buttonsAnswers", 120, 288, 784, 180, false },
	teal_fill = { "buttonsAnswers", 120, 544, 784, 180, false },
	pink_fill = { "buttonsAnswers", 120, 800, 784, 180, false },
	tab_inactive = { "hudExtra", 242, 784, 540, 154, true },
	tab_inactive_fill = { "hudExtra", 328, 806, 367, 110, false },
	egg_header = { "hudExtra", 20, 486, 984, 137, true },
}

local function autoButtonSkin(colorHex, w, h)
	if colorHex == "FFFFFF" then
		return nil, nil
	end
	if colorHex == U.slate or colorHex == U.cardAlt then
		return "tab_inactive_fill", nil
	end
	local wide = (w or 100) / math.max(1, h or 40) >= 2.2
	if colorHex == U.green then
		return if wide then "study_fill" else "rewards", nil
	elseif colorHex == U.blue then
		return if wide then "blue_fill" else "eggs", nil
	elseif colorHex == U.purple then
		return if wide then "purple_fill" else "rebirth", nil
	elseif colorHex == U.pink then
		return if wide then "pink_fill" else "skins", nil
	elseif colorHex == U.gold or colorHex == "F59E0B" then
		return if wide then "gold_fill" else "pets", nil
	elseif colorHex == U.teal then
		return "teal_fill", nil
	elseif colorHex == U.red then
		return if wide then "pink_fill" else "skins", "FF8A80"
	elseif colorHex == "5B6B88" then
		return "blue_fill", "9FB6DC"
	end
	return nil, nil
end

local WINDOW_RECTS = {
	pets = { "windows1", 516, 0, 508, 380 },
	eggs = { "windows1", 0, 388, 508, 380 },
	rebirth = { "windows1", 516, 388, 508, 380 },
	rewards = { "windows2", 0, 0, 508, 380 },
	honors = { "windows2", 0, 0, 508, 380 },
	settings = { "windows2", 516, 0, 508, 380 },
	vip = { "windows2", 0, 388, 508, 380 },
	training = { "windows2", 516, 388, 508, 380 },
	exam = { "windows3", 0, 0, 508, 380 },
	prepare = { "windows3", 0, 0, 508, 380 },
	diploma = { "windows3", 516, 0, 508, 380 },
	result = { "windows3", 0, 388, 508, 380 },
	solar_egg = { "windowsEggs", 0, 2, 508, 508 },
	lunar_egg = { "windowsEggs", 516, 2, 508, 508 },
	card_panel = { "cardPanel", 0, 0, 1024, 768 },
	iq_hud = { "hudExtra", 33, 8, 958, 154 },
	wins_hud = { "hudExtra", 20, 172, 984, 154 },
	stage_hud = { "hudExtra", 20, 336, 984, 140 },
	egg_header = { "hudExtra", 20, 486, 984, 137 },
	reb_hud = { "hudExtra", 202, 633, 620, 141 },
	tab_inactive = { "hudExtra", 242, 784, 540, 154 },
	level_banner = { "levelBanner", 0, 0, 1024, 256 },
}

local function formatAssetId(raw)
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	if raw:match("^%d+$") then
		return "rbxassetid://" .. raw
	end
	return raw
end

local function resolveAtlasId(atlasKey)
	if atlasKey == "icons" then
		return formatAssetId(ReplicatedStorage:GetAttribute("IconSheetId"))
			or formatAssetId(U.atlases.icons)
			or formatAssetId(U.iconSheet)
	end
	return formatAssetId(U.atlases[atlasKey])
end

local MODAL_W = 632
local MODAL_H = 432

local function isReduced()
	return U.settings.Reduced == true or GuiService.ReducedMotionEnabled
end
U.isReduced = isReduced

function U.usesGamepad()
	local p = UserInputService.PreferredInput
	return p == Enum.PreferredInput.Gamepad or p == Enum.PreferredInput.MicroGamepad
end

function U.usesTouch()
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
		or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
end

local function makeGui(name, order, enabled)
	local sg = Instance.new("ScreenGui")
	sg.Name = name
	sg.ResetOnSpawn = false
	sg.DisplayOrder = order
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	sg.Enabled = enabled
	sg.Parent = playerGui
	return sg
end

local hudGui = makeGui("CampusHUD", 5, true)
local modalGui = makeGui("CampusModal", 12, false)
local overlayGui = makeGui("CampusOverlay", 20, true)
U.gui = hudGui
U.modalGui = modalGui
U.overlayGui = overlayGui

function U.isCompactTouch()
	if U.usesTouch() then
		return true
	end
	if UserInputService.TouchEnabled then
		local v = hudGui.AbsoluteSize
		if v.X > 0 and v.Y > 0 and v.Y < 540 then
			return true
		end
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize.Y > 0 and cam.ViewportSize.Y < 540 then
			return true
		end
	end
	return false
end

function U.safeRect(gui)
	local g = gui or hudGui
	local v = g.AbsoluteSize
	if v.X <= 0 or v.Y <= 0 then
		local cam = workspace.CurrentCamera
		v = if cam and cam.ViewportSize.X > 0 then cam.ViewportSize else Vector2.new(1280, 720)
	end
	local w, h = math.max(1, v.X), math.max(1, v.Y)
	local topMaxY = 0
	pcall(function()
		local topbar = GuiService.TopbarInset
		if topbar and typeof(topbar) == "Rect" then
			topMaxY = math.max(topMaxY, topbar.Max.Y)
		end
	end)
	if topMaxY <= 0 then
		pcall(function()
			local insetTL = GuiService:GetGuiInset()
			if insetTL and typeof(insetTL) == "Vector2" then
				topMaxY = math.max(topMaxY, insetTL.Y)
			end
		end)
	end
	local absPosY = 0
	pcall(function()
		absPosY = g.AbsolutePosition.Y
	end)
	local remTop = math.max(0, topMaxY - math.max(0, absPosY))
	local safeTop = math.max(remTop + 6, math.round(h * 0.018), 10)
	local safeSide = math.max(8, math.round(w * 0.014))
	local safeBot = math.max(10, math.round(h * 0.02))
	return {
		w = w,
		h = h,
		safeTop = safeTop,
		safeSide = safeSide,
		safeBot = safeBot,
		availW = math.max(1, w - 2 * safeSide),
		availH = math.max(1, h - safeTop - safeBot),
	}
end

function U.computeLayout(gui)
	local rect = U.safeRect(gui)
	local w, h = rect.w, rect.h
	local touch = U.usesTouch()
	if not touch and UserInputService.TouchEnabled and h > 0 and h < 540 then
		touch = true
	end
	local portrait = touch and h > w * 1.05
	local landscapeTouch = touch and not portrait
	local mode = if portrait then "PortraitTouch" elseif landscapeTouch then "LandscapeTouch" else "Desktop"
	local modalScale = math.clamp(math.min(rect.availW / 648, rect.availH / 464), 0.46, 1.45)
	local billboardScale = math.clamp(math.min(w, h) / 720, 0.65, 1.15)
	return {
		mode = mode,
		touch = touch,
		portrait = portrait,
		landscapeTouch = landscapeTouch,
		desktop = not touch,
		w = w,
		h = h,
		safeTop = rect.safeTop,
		safeSide = rect.safeSide,
		safeBot = rect.safeBot,
		availW = rect.availW,
		availH = rect.availH,
		modalScale = modalScale,
		billboardScale = billboardScale,
	}
end

function U.screenScale(gui, minS, maxS)
	local g = gui or hudGui
	local v = g.AbsoluteSize
	if v.X <= 0 or v.Y <= 0 then
		local cam = workspace.CurrentCamera
		v = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	end
	local s = math.min(v.X / 1280, v.Y / 720)
	return math.clamp(s, minS or 0.35, maxS or 2.4)
end

function U.tween(o, t, props, style, dir)
	local tw = TweenService:Create(
		o,
		TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

function U.round(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = o
	return c
end

function U.stroke(o, colorHex, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = col(colorHex or U.borderDark)
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0
	s.Parent = o
	return s
end

function U.outline(o, thickness, colorHex)
	local s = o:FindFirstChild("TextOutline")
	if not s then
		s = Instance.new("UIStroke")
		s.Name = "TextOutline"
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		s.LineJoinMode = Enum.LineJoinMode.Round
		s.Parent = o
	end
	s.Color = col(colorHex or "0D1730")
	s.Thickness = thickness or 1.8
	s.Transparency = 0.1
	return s
end

function U.shadow(parent, radius, offsetY, spread, alpha, zIndex)
	local sp = spread or 4
	local sh = Instance.new("Frame")
	sh.Name = "DropShadow"
	sh.BackgroundColor3 = col("081126")
	sh.BackgroundTransparency = alpha or 0.78
	sh.BorderSizePixel = 0
	sh.Position = D(-math.floor(sp / 2), offsetY or 4)
	sh.Size = UDim2.new(1, sp, 1, 0)
	sh.ZIndex = zIndex or 1
	U.round(sh, (radius or 12) + 2)
	sh.Parent = parent
	return sh
end

function U.dropShadow(container, target, radius, offsetY, spread, alpha)
	local sp = spread or 4
	local sh = Instance.new("Frame")
	sh.Name = target.Name .. "Shadow"
	sh.AnchorPoint = target.AnchorPoint
	sh.BackgroundColor3 = col("081126")
	sh.BackgroundTransparency = alpha or 0.78
	sh.BorderSizePixel = 0
	sh.Position = target.Position + D(0, offsetY or 4)
	sh.Size = target.Size + D(sp, 0)
	sh.ZIndex = math.max(0, target.ZIndex - 1)
	U.round(sh, (radius or 12) + 2)
	sh.Parent = container
	return sh
end

function U.gradient(o, topHex, bottomHex, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(col(topHex), col(bottomHex))
	g.Rotation = rotation or 90
	g.Parent = o
	return g
end

local function isLightBg(hex)
	return hex == U.gold or hex == U.slate or hex == U.navy or hex == U.cardBg or hex == U.cardAlt
end

function U.darken(hex, k)
	return col(hex):Lerp(col(U.ink), 1 - k):ToHex()
end

function U.frame(parent, x, y, w, h, c, r)
	local o = Instance.new("Frame")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundColor3 = col(if type(c) == "string" then c else U.navy)
	o.BorderSizePixel = 0
	U.round(o, if r ~= nil then r else 12)
	if parent then
		o.Parent = parent
	end
	return o
end

function U.studOverlay(parent, opts)
	local id = resolveAtlasId("studUI")
	if not id then
		return nil
	end
	local o = opts or {}
	local name = o.name or "StudPattern"
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local tileSz = o.tileSize or 20
	local img = Instance.new("ImageLabel")
	img.Name = name
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Size = UDim2.fromScale(1, 1)
	img.Image = id
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = D(tileSz, tileSz)
	img.ImageTransparency = if o.alpha ~= nil then o.alpha else 0.78
	img.ImageColor3 = col(o.tint or "FFFFFF")
	img.ZIndex = o.zIndex or 0
	if o.radius and o.radius > 0 then
		U.round(img, o.radius)
	end
	img.Parent = parent
	return img
end

function U.studGrid(parent, cols, rows, alpha, strokeAlpha)
	local wrap = Instance.new("Frame")
	wrap.Name = "StudGrid"
	wrap.BackgroundTransparency = 1
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.ClipsDescendants = true
	wrap.ZIndex = 1
	wrap.Parent = parent

	if U.studOverlay(wrap, {
		tileSize = math.max(16, math.round(22 * (8 / math.max(4, cols or 6)))),
		alpha = math.clamp((alpha or 0.72) * 0.95, 0.72, 0.88),
		tint = "8BA0C4",
		zIndex = 1,
		radius = 12,
	}) then
		return wrap
	end

	local grid = Instance.new("UIGridLayout")
	grid.FillDirection = Enum.FillDirection.Horizontal
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.CellSize = UDim2.fromScale(1 / cols, 1 / rows)
	grid.CellPadding = UDim2.fromOffset(0, 0)
	grid.Parent = wrap

	local fillA = alpha or 0.91
	local lineA = strokeAlpha or 0.88
	for i = 1, cols * rows do
		local cell = Instance.new("Frame")
		cell.LayoutOrder = i
		cell.BackgroundTransparency = 1
		cell.BorderSizePixel = 0
		cell.Parent = wrap

		local stud = Instance.new("Frame")
		stud.AnchorPoint = Vector2.new(0.5, 0.5)
		stud.Position = UDim2.fromScale(0.5, 0.5)
		stud.Size = UDim2.fromScale(0.68, 0.68)
		stud.BackgroundColor3 = col("FFFFFF")
		stud.BackgroundTransparency = fillA
		stud.BorderSizePixel = 0
		stud.Parent = cell
		U.round(stud, 6)
		U.stroke(stud, "000000", 1.2, lineA)
	end
	return wrap
end

function U.label(parent, t, x, y, w, h, size, c, alignX)
	local o = Instance.new("TextLabel")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundTransparency = 1
	o.TextColor3 = col(c or U.textPrimary)
	o.Text = t or ""
	o.Font = U.fonts.body
	o.TextSize = size or 20
	o.TextScaled = true
	o.TextWrapped = true
	if alignX then
		o.TextXAlignment = alignX
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size or 20
	cap.MinTextSize = 8
	cap.Parent = o
	o.Parent = parent
	return o
end

function U.chalkLabel(parent, t, x, y, w, h, size, c, alignX, font)
	local o = Instance.new("TextLabel")
	o.Position = D(x or 0, y or 0)
	o.Size = D(w or 0, h or 0)
	o.BackgroundTransparency = 1
	o.TextColor3 = col(c or "F8FAFC")
	o.TextTransparency = 0.03
	o.Text = t or ""
	o.Font = font or U.fonts.chalk
	o.TextScaled = true
	o.TextWrapped = true
	if alignX then
		o.TextXAlignment = alignX
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size or 28
	cap.MinTextSize = 10
	cap.Parent = o
	o.Parent = parent
	return o
end

function U.chalkboard(parent, x, y, w, h, formula)
	local board = U.card(parent, x, y, w, h, {
		bg = "144A36",
		stroke = "B8722C",
		strokeWidth = 3,
		radius = 14,
		gradTop = "FFFFFF",
		gradBot = "D0EAE0",
	})
	board.ClipsDescendants = true
	if formula then
		local wm = U.chalkLabel(board, formula, w - 150, 6, 134, 20, 14, "DFF7EE", Enum.TextXAlignment.Right, Enum.Font.IndieFlower)
		wm.TextTransparency = 0.78
	end
	local shelf = U.frame(board, 0, h - 6, w, 6, "B8722C", 0)
	shelf.ZIndex = 2
	local chalk = U.frame(board, w - 42, h - 9, 14, 3, "FFFFFF", 2)
	chalk.ZIndex = 3
	return board
end

function U.card(parent, x, y, w, h, opts)
	local o = opts or {}
	local radius = o.radius or 14
	local f = U.frame(parent, x, y, w, h, o.bg or U.cardBg, radius)
	if o.stroke then
		U.stroke(f, o.stroke, o.strokeWidth or 1.8, o.strokeAlpha or 0)
	end
	if o.gradTop and o.gradBot then
		U.gradient(f, o.gradTop, o.gradBot, 90)
	end
	if o.cardArt then
		local art = U.applyWindowArt(f, "card_panel", 1, 1, nil, nil, 0, o.cardScale or Enum.ScaleType.Stretch)
		if art then
			art.Size = UDim2.new(1, -2, 1, -2)
			U.round(art, math.max(4, radius - 1))
		end
	end
	if not o.noStuds then
		local bgHex = o.bg or U.cardBg
		local lightCard = isLightBg(bgHex)
			or bgHex == "FFFFFF"
			or bgHex == "E7EFFD"
			or bgHex == "E2E8F0"
			or bgHex == "FEF3C7"
			or bgHex == "D1FAE5"
		U.studOverlay(f, {
			tileSize = o.studTile or 20,
			alpha = o.studAlpha or (if lightCard then 0.84 else 0.54),
			tint = o.studTint or (if lightCard then "8BA0C4" else "FFFFFF"),
			zIndex = o.studZ or 0,
			radius = radius,
		})
	end
	return f
end

function U.pill(parent, x, y, w, h, bgHex, strokeHex)
	local f = U.frame(parent, x, y, w, h, bgHex or U.cardAlt, 999)
	if strokeHex then
		U.stroke(f, strokeHex, 2, 0)
	end
	return f
end

function U.progress(parent, x, y, w, h, fillHex, ratio)
	local track = U.frame(parent, x, y, w, h, U.track, 999)
	U.stroke(track, U.borderSubtle, 1.5, 0)
	track.ClipsDescendants = true
	local baseHex = fillHex or U.green
	local fill = U.frame(track, 0, 0, 0, h, baseHex, 999)
	fill.Size = UDim2.fromScale(math.clamp(ratio or 0, 0, 1), 1)
	local lightHex = col(baseHex):Lerp(Color3.new(1, 1, 1), 0.45):ToHex()
	local grad = Instance.new("UIGradient", fill)
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, col(baseHex)),
		ColorSequenceKeypoint.new(0.42, col(baseHex)),
		ColorSequenceKeypoint.new(0.5, col(lightHex)),
		ColorSequenceKeypoint.new(0.58, col(baseHex)),
		ColorSequenceKeypoint.new(1, col(baseHex)),
	})
	grad.Rotation = 15
	grad.Offset = Vector2.new(-1, 0)
	task.spawn(function()
		while fill.Parent do
			if not isReduced() and fill.Size.X.Scale > 0.02 then
				grad.Offset = Vector2.new(-1, 0)
				local tw = TweenService:Create(
					grad,
					TweenInfo.new(1.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Offset = Vector2.new(1, 0) }
				)
				tw:Play()
				task.wait(2.4)
			else
				task.wait(0.8)
			end
		end
	end)
	return track, fill
end

function U.hasWindowArt(name)
	local key = string.lower(name or "")
	local spec = WINDOW_RECTS[key]
	return spec ~= nil and resolveAtlasId(spec[1]) ~= nil
end

function U.applyWindowArt(parent, key, x, y, w, h, zIndex, scaleType)
	local spec = WINDOW_RECTS[string.lower(key or "")]
	local id = if spec then resolveAtlasId(spec[1]) else nil
	if not id then
		return nil
	end
	local img = Instance.new("ImageLabel")
	img.Name = "WindowBg"
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Position = D(x or 0, y or 0)
	img.Size = if w and h then D(w, h) else UDim2.fromScale(1, 1)
	img.Image = id
	img.ImageRectOffset = Vector2.new(spec[2], spec[3])
	img.ImageRectSize = Vector2.new(spec[4], spec[5])
	img.ScaleType = scaleType or Enum.ScaleType.Stretch
	img.ZIndex = zIndex or 0
	img.Parent = parent
	return img
end

function U.applyPillArt(target, key, scaleType, hideDecor)
	local art = U.applyWindowArt(target, key, 0, 0, nil, nil, 0, scaleType or Enum.ScaleType.Stretch)
	if not art then
		return nil
	end
	art.Name = "PillBg"
	if hideDecor ~= false then
		target.BackgroundTransparency = 1
		for _, child in target:GetChildren() do
			if child:IsA("UIStroke") then
				child.Transparency = 1
			elseif child:IsA("UIGradient") then
				child:Destroy()
			end
		end
	end
	local sp = target:FindFirstChild("StudPattern")
	if sp then
		sp.Parent = nil
		sp.Parent = target
	end
	return art
end

local function attachButtonSkin(b, face, base, faceStroke, rim, shadow, skinKey, colorHex, radius, tintHex)
	local spec = if skinKey then BUTTON_RECTS[skinKey] else nil
	local id = if spec then resolveAtlasId(spec[1]) else nil
	if not id then
		return nil
	end
	b:SetAttribute("OrigColor", colorHex)
	b:SetAttribute("BgCutout", spec[6] == true)
	local bg = Instance.new("ImageLabel")
	bg.Name = "BgArt"
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.Image = id
	bg.ImageRectOffset = Vector2.new(spec[2], spec[3])
	bg.ImageRectSize = Vector2.new(spec[4], spec[5])
	if tintHex then
		bg.ImageColor3 = col(tintHex)
	end
	bg.ScaleType = if spec[6] then Enum.ScaleType.Fit else Enum.ScaleType.Stretch
	bg.ZIndex = 2
	if rim then
		rim.Visible = false
	end
	if spec[6] then
		bg.Size = UDim2.fromScale(1, 1)
		bg.Position = D(0, 0)
		face.BackgroundTransparency = 1
		if faceStroke then
			faceStroke.Transparency = 1
		end
		if base then
			base.Visible = false
		end
		local gloss = face:FindFirstChild("Gloss")
		if gloss and gloss:IsA("GuiObject") then
			gloss.Visible = false
		end
		if shadow then
			shadow.BackgroundTransparency = 0.84
			shadow:SetAttribute("RestAlpha", 0.84)
		end
	else
		-- Fit art flush inside Face (ClipsDescendants + UIStroke) without side seams
		bg.Position = D(0, 0)
		bg.Size = UDim2.fromScale(1, 1)
		U.round(bg, math.max(4, radius or 12))
	end
	bg.Parent = face
	return bg
end

function U.icon(parent, kind, x, y, w, h, fallbackSize, fallbackColor)
	local key = ICON_ALIASES[kind] or kind
	local singleId = formatAssetId(U.iconAssets[key])
	local cell = SPRITE_CELLS[key]
	local sheetId = if singleId == nil and cell then resolveAtlasId(cell[1]) else nil

	if singleId or (sheetId and cell) then
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.Position = D(x or 0, y or 0)
		img.Size = D(w or 24, h or 24)
		img.ScaleType = Enum.ScaleType.Fit
		if singleId then
			img.Image = singleId
		else
			img.Image = sheetId :: string
			img.ImageRectOffset = Vector2.new(cell[2], cell[3])
			img.ImageRectSize = Vector2.new(cell[4], cell[5])
		end
		img.Parent = parent
		return img
	end

	local lbl = U.label(
		parent,
		U.glyphs[key] or U.glyphs[kind] or kind,
		x or 0,
		y or 0,
		w or 24,
		h or 24,
		fallbackSize or math.floor((h or 24) * 0.78),
		fallbackColor or "FFFFFF"
	)
	lbl.Font = U.fonts.display
	return lbl
end

function U.iconChip(parent, kind, bgHex, size, glyphColor)
	local sz = size or 34
	local r = math.max(8, math.floor(sz * 0.28))
	local chip = U.frame(parent, 0, 0, sz, sz, bgHex or U.cyan, r)
	U.stroke(chip, U.ink, 1.8, 0.22)
	local pad = math.max(4, math.floor(sz * 0.14))
	local ic = U.icon(chip, kind, pad, pad, sz - pad * 2, sz - pad * 2, math.floor(sz * 0.6), glyphColor or "FFFFFF")
	return chip, ic
end

function U.statCard(parent, x, y, w, h, labelText, valueText, valueHex)
	local card = U.card(parent, x, y, w, h, { bg = U.cardBg, stroke = U.borderSubtle, strokeWidth = 1.8, radius = 14, cardArt = true })
	local stripe = U.frame(card, 18, 0, w - 36, 4, valueHex or U.cyan, 2)
	stripe.ZIndex = 2
	local cap = U.label(card, labelText, 8, 10, w - 16, 18, 12, U.textMuted)
	cap.Font = U.fonts.body
	cap.ZIndex = 2
	local val = U.label(card, valueText, 8, 30, w - 16, h - 38, 23, valueHex or U.cyan)
	val.Font = U.fonts.display
	val.ZIndex = 2
	return card, val
end

-- The World mixer owns both the soundtrack and one-shot cues.
require(script.Parent.Parent.Effects.Audio)(U)

local function sweepGleam(face)
	if isReduced() then
		return
	end
	local old = face:FindFirstChild("ClickGleam")
	if old then
		old:Destroy()
	end
	local gleam = Instance.new("Frame")
	gleam.Name = "ClickGleam"
	gleam.Size = UDim2.new(0, 44, 1, 0)
	gleam.Position = UDim2.new(-0.3, 0, 0, 0)
	gleam.BackgroundColor3 = Color3.new(1, 1, 1)
	gleam.BorderSizePixel = 0
	gleam.ZIndex = 4
	local g = Instance.new("UIGradient")
	g.Rotation = 20
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = gleam
	gleam.Parent = face
	local tw = U.tween(gleam, 0.32, { Position = UDim2.new(1.2, 0, 0, 0) })
	tw.Completed:Once(function()
		if gleam.Parent then
			gleam:Destroy()
		end
	end)
end

-- Straight, exact 3D tactile press mechanics (never tilts or breaks layout lines)
local function wireKeycap(b, face, stroke, lip, hoverScale, fn, icon, shadow)
	local scale = Instance.new("UIScale", b)
	local activeMove, activeScale, activeShadow
	local hovered = false
	local restShadowAlpha = if shadow then (shadow:GetAttribute("RestAlpha") or 0.8) else 0.8

	local function stopTweens()
		if activeMove then
			activeMove:Cancel()
		end
		if activeScale then
			activeScale:Cancel()
		end
		if activeShadow then
			activeShadow:Cancel()
		end
	end

	local function setPose(y, sc, dur, style)
		if isReduced() then
			face.Position = D(0, y)
			scale.Scale = 1
			if shadow then
				shadow.BackgroundTransparency = restShadowAlpha
			end
			return
		end
		stopTweens()
		activeMove = U.tween(face, dur, { Position = D(0, y) }, style)
		activeScale = U.tween(scale, dur, { Scale = sc }, style)
		if shadow then
			local targetAlpha = if y > 0 then math.min(0.94, restShadowAlpha + 0.08) elseif y < 0 then math.max(0.68, restShadowAlpha - 0.06) else restShadowAlpha
			activeShadow = U.tween(shadow, dur, { BackgroundTransparency = targetAlpha }, style)
		end
	end

	b.SelectionGained:Connect(function()
		stroke.Color = col("FFFFFF")
		stroke.Thickness = 3
		if not hovered then
			setPose(0, hoverScale, 0.12)
		end
	end)
	b.SelectionLost:Connect(function()
		stroke.Color = col(U.ink)
		stroke.Thickness = 2
		if not hovered then
			setPose(0, 1, 0.12)
		end
	end)
	b.MouseEnter:Connect(function()
		hovered = true
		U.cue("hover")
		setPose(0, hoverScale, 0.11)
	end)
	b.MouseLeave:Connect(function()
		hovered = false
		setPose(0, 1, 0.12)
	end)
	b.MouseButton1Down:Connect(function()
		setPose(math.max(1, lip - 1), 0.96, 0.05)
	end)
	b.Activated:Connect(function()
		if not isReduced() then
			stopTweens()
			face.Position = D(0, lip)
			scale.Scale = 0.94
			activeMove = U.tween(face, 0.2, { Position = D(0, if hovered then -2 else 0) }, Enum.EasingStyle.Back)
			activeScale = U.tween(scale, 0.22, { Scale = if hovered then hoverScale else 1 }, Enum.EasingStyle.Back)
			sweepGleam(face)
		end
		U.cue("tap")
		if fn then
			fn()
		end
	end)
end

function U.setPulse(b, active)
	if not b or not b.Parent then
		return
	end
	local on = active == true and not isReduced()
	local was = b:GetAttribute("PulseActive") == true
	if was == on then
		return
	end
	b:SetAttribute("PulseActive", on)
	local token = (b:GetAttribute("PulseToken") or 0) + 1
	b:SetAttribute("PulseToken", token)
	local face = b:FindFirstChild("Face") or b
	local pScale = face:FindFirstChild("PulseScale")
	if not on then
		if pScale and pScale:IsA("UIScale") then
			pScale.Scale = 1
		end
		return
	end
	if not pScale then
		pScale = Instance.new("UIScale")
		pScale.Name = "PulseScale"
		pScale.Parent = face
	end
	task.spawn(function()
		local nextGleam = os.clock() + 0.9
		while b.Parent and b:GetAttribute("PulseActive") == true and b:GetAttribute("PulseToken") == token and not isReduced() do
			pScale.Scale = 1
			local tw = TweenService:Create(
				pScale,
				TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
				{ Scale = 1.032 }
			)
			tw:Play()
			if face ~= b and face:IsA("GuiObject") and os.clock() >= nextGleam then
				sweepGleam(face)
				nextGleam = os.clock() + 3.2
			end
			tw.Completed:Wait()
		end
		if pScale.Parent then
			pScale.Scale = 1
		end
	end)
end

function U.setButtonColor(b, colorHex)
	local face = b:FindFirstChild("Face")
	local base = b:FindFirstChild("Base")
	local hex = colorHex or U.blue
	b:SetAttribute("ButtonColor", hex)
	if face then
		face.BackgroundColor3 = col(hex)
	end
	if base then
		base.BackgroundColor3 = col(U.darken(hex, 0.56))
	end
	local bgArt = if face then face:FindFirstChild("BgArt") else nil
	if bgArt and bgArt:IsA("ImageLabel") then
		if b:GetAttribute("BgCutout") then
			local isOrig = hex == b:GetAttribute("OrigColor")
			local faceStroke = face:FindFirstChildOfClass("UIStroke")
			if isOrig then
				bgArt.ImageTransparency = 0
				face.BackgroundTransparency = 1
				if faceStroke then
					faceStroke.Transparency = 1
				end
				if base then
					base.Visible = false
				end
			else
				bgArt.ImageTransparency = 0.72
				face.BackgroundTransparency = 0
				if faceStroke then
					faceStroke.Transparency = 0
				end
				if base then
					base.Visible = true
				end
			end
		elseif hex ~= b:GetAttribute("OrigColor") then
			bgArt.ImageTransparency = if hex == U.slate or hex == U.cardAlt then 1 else 0.68
		else
			bgArt.ImageTransparency = 0
		end
	end
	local cap = if face then face:FindFirstChild("Caption") else nil
	if cap and cap:IsA("TextLabel") then
		cap.TextColor3 = col(if isLightBg(hex) then U.ink else "FFFFFF")
		local st = cap:FindFirstChild("TextOutline")
		if st and st:IsA("UIStroke") then
			st.Transparency = if isLightBg(hex) then 1 else 0.1
		end
	end
	local sp = if face then face:FindFirstChild("StudPattern") else nil
	if sp and sp:IsA("ImageLabel") then
		local muted = hex == U.slate or hex == U.cardAlt or hex == "FFFFFF"
		sp.ImageTransparency = if muted then 0.78 else 0.38
		sp.ImageColor3 = col(if muted then "7B8EB0" else "FFFFFF")
	end
end

function U.getButtonColor(b)
	return b:GetAttribute("ButtonColor")
end

function U.setCaption(b, text)
	local face = b:FindFirstChild("Face")
	local cap = if face then face:FindFirstChild("Caption") else nil
	if cap and cap:IsA("TextLabel") then
		cap.Text = text
	end
end

function U.setKeyHintVisible(b, visible, text)
	local face = b:FindFirstChild("Face")
	local kh = if face then face:FindFirstChild("KeyHint") else nil
	if kh then
		kh.Visible = visible
		if text then
			local kl = kh:FindFirstChild("Text")
			if kl and kl:IsA("TextLabel") then
				kl.Text = text
			end
		end
		local cap = face:FindFirstChild("Caption")
		local leftObj = face:FindFirstChild("GlyphBadge")
		if cap and cap:IsA("TextLabel") then
			local lp = if leftObj then leftObj.Position.X.Offset + leftObj.Size.X.Offset + 10 else 14
			local rp = if visible then (kh.Size.X.Offset + 24) else 14
			cap.Position = D(lp, 0)
			cap.Size = UDim2.new(1, -lp - rp, 1, 0)
		end
	end
end

-- Straight, aligned 3D push-button (no crooked offsets or ugly double strokes)
function U.button(parent, t, x, y, w, h, c, fn, opts)
	local o = opts or {}
	local colorHex = c or U.blue
	local radius = if o.pillShape then 999 else (o.radius or 12)
	local quiet = o.quiet == true
	local lip = o.lip or if quiet then 2 else math.clamp(math.floor(h * 0.11), 4, 5)
	local faceH = math.max(16, h - lip)

	local b = Instance.new("TextButton")
	b.Position = D(x or 0, y or 0)
	b.Size = D(w or 0, h or 0)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b:SetAttribute("ButtonColor", colorHex)

	local shadow = U.frame(b, -1, lip + 2, w + 2, faceH + 1, "081126", radius + 2)
	shadow.Name = "DropShadow"
	shadow.Size = UDim2.new(1, 2, 1, -lip + 1)
	shadow.BackgroundTransparency = if quiet then 0.9 else 0.78
	shadow.ZIndex = 0
	shadow:SetAttribute("RestAlpha", shadow.BackgroundTransparency)

	local base = U.frame(b, 0, 2, w, h - 2, U.darken(colorHex, if quiet then 0.68 else 0.56), radius)
	base.Name = "Base"
	base.Size = UDim2.new(1, 0, 1, -2)
	base.ZIndex = 1
	U.stroke(base, U.ink, if quiet then 1.2 else 1.8, if quiet then 0.5 else 0)

	local face = U.frame(b, 0, 0, w, faceH, colorHex, radius)
	face.Name = "Face"
	face.Size = UDim2.new(1, 0, 1, -lip)
	face.ClipsDescendants = true
	face.ZIndex = 2
	local faceStroke = U.stroke(face, U.ink, if quiet then 1.4 else 2, if quiet then 0.4 else 0)
	U.gradient(face, "FFFFFF", "DFE9FF", 90)

	local rim = U.frame(face, 8, 2, 0, 2, "FFFFFF", 99)
	rim.Size = UDim2.new(1, -16, 0, 2)
	rim.BackgroundTransparency = if quiet then 0.85 else 0.52
	rim.ZIndex = 4

	local gloss = U.frame(face, 2, 2, 0, 0, "FFFFFF", math.max(4, radius - 1))
	gloss.Name = "Gloss"
	gloss.Size = UDim2.new(1, -4, 0.44, 0)
	gloss.BackgroundTransparency = if quiet then 0.62 else 0.75
	gloss.ZIndex = 2
	local gg = Instance.new("UIGradient", gloss)
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})

	local leftPad = 12
	local rightPad = 12

	local btnIcon = nil
	local badgeX = if o.pillShape then 18 else 12
	if o.badge then
		local box = U.frame(face, badgeX, math.floor((faceH - 28) / 2), 28, 28, U.ink, 8)
		box.Name = "GlyphBadge"
		box.BackgroundTransparency = 0.25
		box.ZIndex = 4
		local bl = U.label(box, o.badge, 0, 0, 28, 28, 15, "FFFFFF")
		bl.Font = U.fonts.display
		bl.ZIndex = 5
		leftPad = badgeX + 36
	elseif o.icon then
		-- Render transparent 2.5D icon directly without a white square backing
		local iconSz = o.iconSize or math.clamp(faceH - 12, 30, 46)
		local ic = U.icon(face, o.icon, badgeX, math.floor((faceH - iconSz) / 2), iconSz, iconSz, 22, "FFFFFF")
		ic.Name = "GlyphBadge"
		ic.ZIndex = 4
		btnIcon = ic
		leftPad = badgeX + iconSz + 10
	elseif o.glyph then
		local gLbl = U.label(face, o.glyph, badgeX, 2, 28, faceH - 4, 20, "FFFFFF")
		gLbl.Name = "GlyphBadge"
		gLbl.Font = U.fonts.display
		gLbl.ZIndex = 4
		leftPad = badgeX + 34
	end

	if o.keyHint then
		local khW = if faceH >= 60 then 34 else 28
		local khH = if faceH >= 60 then 32 else 26
		local khMargin = if o.pillShape then 18 else 12
		local kh = U.frame(face, 0, 0, khW, khH, U.ink, 9)
		kh.Name = "KeyHint"
		kh.AnchorPoint = Vector2.new(1, 0.5)
		kh.Position = UDim2.new(1, -khMargin, 0.5, 0)
		kh.BackgroundTransparency = 0.24
		kh.ZIndex = 4
		local kl = U.label(kh, o.keyHint, 0, 0, khW, khH, if faceH >= 60 then 16 else 13, "FFFFFF")
		kl.Name = "Text"
		kl.Font = U.fonts.display
		kl.ZIndex = 5
		rightPad = khW + khMargin + 8
	end

	local light = isLightBg(colorHex)
	local textColor = o.textColor or (if light then U.ink else "FFFFFF")
	local l = U.label(
		face,
		t,
		leftPad,
		0,
		math.max(20, w - leftPad - rightPad),
		faceH,
		o.textSize or 17,
		textColor,
		o.xAlign
	)
	l.Size = UDim2.new(1, -leftPad - rightPad, 1, 0)
	l.Name = "Caption"
	l.Font = o.font or U.fonts.display
	l.ZIndex = 5
	if not light and not quiet then
		U.outline(l, 1.7)
	end

	local resolvedSkin, resolvedTint = o.skinKey, o.skinTint
	if not resolvedSkin then
		resolvedSkin, resolvedTint = autoButtonSkin(colorHex, w, h)
	end
	attachButtonSkin(b, face, base, faceStroke, rim, shadow, resolvedSkin, colorHex, radius, resolvedTint)
	if not o.noStuds and (not parent or parent.Name ~= "SkipPin") then
		U.studOverlay(face, {
			tileSize = if faceH >= 48 then 18 else 16,
			alpha = if quiet or light then 0.78 else 0.38,
			tint = if quiet or light then "7B8EB0" else "FFFFFF",
			zIndex = 3,
			radius = radius,
		})
	end
	wireKeycap(b, face, faceStroke, lip, if quiet then 1.02 else 1.04, fn, btnIcon, shadow)
	if o.layoutOrder then
		b.LayoutOrder = o.layoutOrder
	end
	b.Parent = parent
	return b
end

-- Exact square / exact circle Academy tile (never oval!)
function U.squareTile(parent, name, kind, tileHex, fn, size, opts)
	local o = opts or {}
	local sz = size or 96
	local lip = o.lip or if sz >= 88 then 6 else 5
	local circle = o.circle == true
	local radius = if circle then 999 else 18
	local colorHex = tileHex or U.blue

	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = D(sz, sz + lip)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b:SetAttribute("ButtonColor", colorHex)

	local shadow = U.frame(b, -2, lip + 2, sz + 4, sz, "081126", if circle then 999 else radius + 2)
	shadow.Name = "DropShadow"
	shadow.BackgroundTransparency = 0.78
	shadow.ZIndex = 0
	shadow:SetAttribute("RestAlpha", 0.78)

	-- Keep circular buttons 100% round; keep square tiles seam-free under bottom bar
	local hasLabel = name ~= ""
	local baseColor = if hasLabel then U.darken(U.ink, 0.72) else U.darken(colorHex, 0.56)
	local base = U.frame(
		b,
		0,
		if circle then lip else 4,
		sz,
		if circle then sz else sz + lip - 4,
		baseColor,
		radius
	)
	base.Name = "Base"
	base.ZIndex = 1
	U.stroke(base, U.ink, 1.8, 0)

	local face = U.frame(b, 0, 0, sz, sz, colorHex, radius)
	face.Name = "Face"
	face.ClipsDescendants = true
	face.ZIndex = 2
	local stroke = U.stroke(face, U.ink, 2, 0)
	U.gradient(face, "FFFFFF", "DFE9FF", 90)

	local rim
	if not circle then
		rim = U.frame(face, 12, 2, 0, 2, "FFFFFF", 99)
		rim.Size = UDim2.new(1, -24, 0, 2)
		rim.BackgroundTransparency = 0.5
		rim.ZIndex = 4
	end

	local barH = if sz >= 88 then 24 else 18
	-- Keep generous margin inside Face so icons never touch edges even during tilt animation
	local iconSz = o.iconSize or (if hasLabel then math.min(44, sz - barH - 18) else math.min(38, sz - 18))
	local iconX = math.floor((sz - iconSz) / 2)
	local iconY = if hasLabel then math.floor((sz - barH - iconSz) / 2) else math.floor((sz - iconSz) / 2)
	local icon = U.icon(
		face,
		kind,
		iconX,
		iconY,
		iconSz,
		iconSz,
		math.floor(iconSz * 0.76),
		if isLightBg(colorHex) then U.ink else "FFFFFF"
	)
	icon.ZIndex = 4

	if hasLabel then
		local barClip = Instance.new("Frame")
		barClip.BackgroundTransparency = 1
		barClip.Position = D(1, sz - barH)
		barClip.Size = D(sz - 2, barH - 1)
		barClip.ClipsDescendants = true
		barClip.ZIndex = 4
		barClip.Parent = face
		local bar = U.frame(barClip, 0, -radius, sz - 2, barH + radius - 1, U.ink, math.max(4, radius - 1))
		bar.ZIndex = 4
		local lbl = U.label(barClip, name, 4, 0, sz - 10, barH - 2, if barH >= 22 then 15 else 12, "FFFFFF")
		lbl.Name = "Caption"
		lbl.Font = U.fonts.display
		lbl.ZIndex = 5
	end

	attachButtonSkin(b, face, base, stroke, rim, shadow, o.skinKey, colorHex, radius, o.skinTint)
	U.studOverlay(face, {
		tileSize = 16,
		alpha = 0.22,
		tint = "FFFFFF",
		zIndex = 3,
		radius = radius,
	})
	if o.skinKey == "settings" then
		for gi = 1, 5 do
			local frac = gi / 6
			local vLine = U.frame(face, 0, 0, 1, sz, "FFFFFF", 0)
			vLine.Position = UDim2.fromScale(frac, 0)
			vLine.Size = UDim2.new(0, 1, 1, 0)
			vLine.BackgroundTransparency = 0.89
			vLine.ZIndex = 3
			local hLine = U.frame(face, 0, 0, sz, 1, "FFFFFF", 0)
			hLine.Position = UDim2.fromScale(0, frac)
			hLine.Size = UDim2.new(1, 0, 0, 1)
			hLine.BackgroundTransparency = 0.89
			hLine.ZIndex = 3
		end
	end

	local badge = U.frame(b, sz - 13, -3, 15, 15, U.red, 999)
	badge.Name = "Badge"
	badge.ZIndex = 6
	badge.Visible = false
	U.stroke(badge, "FFFFFF", 1.5, 0)

	wireKeycap(b, face, stroke, lip, 1.06, fn, icon, shadow)
	b.Parent = parent
	return b
end

-- Chunky 3D square HUD tile supporting custom texture artwork or Lego-stud gradients
function U.studTile(parent, name, kind, tileHex, fn, size, opts)
	local o = opts or {}
	local sz = size or 94
	local w = o.width or sz
	local h = o.height or sz
	local lip = o.lip or 6
	local radius = o.radius or 16
	local colorHex = tileHex or U.blue
	local labelText = tostring(o.label or name)
	local multiLine = o.multiLine == true
	local horizontal = o.horizontal == true

	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = D(w, h + lip)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.ClipsDescendants = false
	b:SetAttribute("ButtonColor", colorHex)

	local shadow = U.frame(b, -2, lip + 2, w + 4, h, "081126", radius + 2)
	shadow.Name = "DropShadow"
	shadow.BackgroundTransparency = 0.78
	shadow.ZIndex = 0
	shadow:SetAttribute("RestAlpha", 0.78)

	local base = U.frame(b, 0, 4, w, h + lip - 4, U.darken(colorHex, 0.50), radius)
	base.Name = "Base"
	base.ZIndex = 1
	U.stroke(base, "090E1A", 2.2, 0)

	local face = U.frame(b, 0, 0, w, h, colorHex, radius)
	face.Name = "Face"
	face.ClipsDescendants = true
	face.ZIndex = 2
	local stroke = U.stroke(face, "090E1A", 2.4, 0)
	local topTint = Color3.new(1, 1, 1):Lerp(col(colorHex), 0.74):ToHex()
	local botTint = U.darken(colorHex, 0.84)
	U.gradient(face, topTint, botTint, 90)

	local rim = U.frame(face, 10, 2, 0, 2, "FFFFFF", 99)
	rim.Size = UDim2.new(1, -20, 0, 2)
	rim.BackgroundTransparency = 0.52
	rim.ZIndex = 4

	local gloss = U.frame(face, 3, 2, w - 6, math.floor(h * 0.34), "FFFFFF", math.max(6, radius - 2))
	gloss.Name = "Gloss"
	gloss.BackgroundTransparency = 0.76
	gloss.ZIndex = 2
	local gg = Instance.new("UIGradient", gloss)
	gg.Rotation = 90
	gg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(1, 1),
	})

	attachButtonSkin(b, face, base, stroke, rim, shadow, o.skinKey, colorHex, radius, o.skinTint)
	if not U.studOverlay(face, { tileSize = 18, alpha = 0.22, tint = "FFFFFF", zIndex = 3, radius = radius }) and not o.skinKey then
		U.studGrid(face, if w > h * 1.4 then 8 else 4, 4, 0.85, 0.80)
	end
	if o.skinKey == "settings" then
		for gi = 1, 5 do
			local frac = gi / 6
			local vLine = U.frame(face, 0, 0, 1, h, "FFFFFF", 0)
			vLine.Position = UDim2.fromScale(frac, 0)
			vLine.Size = UDim2.new(0, 1, 1, 0)
			vLine.BackgroundTransparency = 0.89
			vLine.ZIndex = 3
			local hLine = U.frame(face, 0, 0, w, 1, "FFFFFF", 0)
			hLine.Position = UDim2.fromScale(0, frac)
			hLine.Size = UDim2.new(1, 0, 0, 1)
			hLine.BackgroundTransparency = 0.89
			hLine.ZIndex = 3
		end
	end

	local iconSz = o.iconSize or math.floor(h * 0.72)
	local iconX = o.iconX or (if horizontal then 16 else math.floor((w - iconSz) / 2))
	local iconY = o.iconY or (if horizontal then math.floor((h - iconSz) / 2) else math.floor((h - iconSz) * 0.14))
	local icon
	if kind == "sparkles" then
		-- Offset optical center of asymmetric bolt so it sits cleanly between status readout and caption
		local sparkSz = math.max(36, iconSz - 20)
		icon = U.icon(face, kind, math.floor(w * 0.47), math.floor(h * 0.49), sparkSz, sparkSz, math.floor(sparkSz * 0.76), "FFFFFF")
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Rotation = -4
	else
		icon = U.icon(face, kind, iconX, iconY, iconSz, iconSz, math.floor(iconSz * 0.76), "FFFFFF")
	end
	icon.ZIndex = 4

	-- Crisp large outlined title
	if horizontal then
		local lbl = U.label(face, labelText, iconX + iconSz + 2, 2, w - iconX - iconSz - 8, h - 4, o.textSize or 42, "FFFFFF", Enum.TextXAlignment.Center)
		lbl.Name = "Caption"
		lbl.TextSize = o.textSize or 42
		lbl.TextScaled = true
		lbl.TextWrapped = true
		local minCap = lbl:FindFirstChildOfClass("UITextSizeConstraint")
		if minCap then
			minCap.MinTextSize = 10
		end
		lbl.Font = U.fonts.display
		lbl.ZIndex = 7
		local capOutline = U.outline(lbl, 3, "090E1A")
		capOutline.Transparency = 0
	elseif multiLine then
		local split = string.split(labelText, "\n")
		local line1 = U.label(b, split[1] or "", -6, h - 40, w + 12, 18, o.textSize or 14, "FFFFFF")
		line1.Name = "Caption"
		line1.TextSize = o.textSize or 14
		line1.TextScaled = true
		line1.TextWrapped = true
		local c1 = line1:FindFirstChildOfClass("UITextSizeConstraint")
		if c1 then c1.MinTextSize = 6 end
		line1.Font = U.fonts.display
		line1.ZIndex = 7
		U.outline(line1, 2.5, "090E1A").Transparency = 0

		local line2 = U.label(b, split[2] or "", -6, h - 24, w + 12, 22, (o.textSize or 14) + 2, "FFFFFF")
		line2.Name = "Caption2"
		line2.TextSize = (o.textSize or 14) + 2
		line2.TextScaled = true
		line2.TextWrapped = true
		local c2 = line2:FindFirstChildOfClass("UITextSizeConstraint")
		if c2 then c2.MinTextSize = 6 end
		line2.Font = U.fonts.display
		line2.ZIndex = 7
		U.outline(line2, 2.5, "090E1A").Transparency = 0
	else
		local lbl = U.label(b, labelText, -2, h - 27, w + 4, 29, o.textSize or 23, "FFFFFF")
		lbl.Name = "Caption"
		lbl.TextSize = o.textSize or 23
		lbl.TextScaled = true
		lbl.TextWrapped = true
		local minCap = lbl:FindFirstChildOfClass("UITextSizeConstraint")
		if minCap then
			minCap.MinTextSize = o.minTextSize or 8
		end
		lbl.Font = U.fonts.display
		lbl.ZIndex = 7
		local capOutline = U.outline(lbl, 2.8, "090E1A")
		capOutline.Transparency = 0
	end

	-- Punchy red "!" notification badge at top-right corner
	local badge = U.frame(b, w - 16, -6, 24, 24, "F43F5E", 999)
	badge.Name = "Badge"
	badge.ZIndex = 8
	badge.Visible = false
	U.stroke(badge, "090E1A", 2.2, 0)
	local ex = U.label(badge, "!", 0, -1, 24, 24, 17, "FFFFFF")
	ex.Font = U.fonts.display
	ex.ZIndex = 9
	local exOut = U.outline(ex, 1.8, "090E1A")
	exOut.Transparency = 0

	-- Optional top status / percent readout (e.g. "100%" on Rebirth)
	local stLbl = U.label(b, "", 6, 4, w - 12, 15, 14, "4ADE80")
	stLbl.Name = "Status"
	stLbl.TextSize = 14
	stLbl.TextScaled = true
	stLbl.TextWrapped = true
	local stMin = stLbl:FindFirstChildOfClass("UITextSizeConstraint")
	if stMin then
		stMin.MinTextSize = 8
	end
	stLbl.Font = U.fonts.display
	stLbl.ZIndex = 8
	stLbl.Visible = false
	local stOut = U.outline(stLbl, 2.6, "090E1A")
	stOut.Transparency = 0

	wireKeycap(b, face, stroke, lip, 1.07, fn, icon, shadow)
	b.Parent = parent
	return b
end

-- Straight Varsity side pill button
function U.bannerButton(parent, name, kind, bannerHex, fn, w, h, opts)
	local o = opts or {}
	local bw, bh = w or 204, h or 66
	local lip = o.lip or 6
	local faceH = bh - lip
	local colorHex = bannerHex or U.purple

	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = D(bw, bh)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b:SetAttribute("ButtonColor", colorHex)

	local shadow = U.frame(b, -2, lip + 2, bw + 4, faceH + 1, "081126", 18)
	shadow.Name = "DropShadow"
	shadow.BackgroundTransparency = 0.78
	shadow.ZIndex = 0
	shadow:SetAttribute("RestAlpha", 0.78)

	local base = U.frame(b, 0, 4, bw, bh - 4, U.darken(colorHex, 0.56), 16)
	base.Name = "Base"
	base.ZIndex = 1
	U.stroke(base, U.ink, 1.8, 0)

	local face = U.frame(b, 0, 0, bw, faceH, colorHex, 16)
	face.Name = "Face"
	face.ClipsDescendants = true
	face.ZIndex = 2
	local stroke = U.stroke(face, U.ink, 2, 0)
	U.gradient(face, "FFFFFF", "DFE9FF", 90)

	local iconSz = o.iconSize or 34
	local icon = U.icon(face, kind, 14, math.floor((faceH - iconSz) / 2), iconSz, iconSz, 22, "FFFFFF")
	-- Straighten diagonal lightning tilt on Rebirth so both side banners sit visually level
	if kind == "sparkles" then
		icon.Rotation = -11
		icon.Position = D(15, math.floor((faceH - iconSz) / 2) + 1)
	end
	icon.ZIndex = 4

	local lbl = U.label(face, name, 14 + iconSz + 10, 0, bw - (14 + iconSz + 18), faceH, o.textSize or 20, "FFFFFF", Enum.TextXAlignment.Left)
	lbl.Name = "Caption"
	lbl.Font = U.fonts.display
	lbl.ZIndex = 4
	U.outline(lbl, 1.9)

	local badge = U.frame(b, bw - 13, -3, 15, 15, U.red, 999)
	badge.Name = "Badge"
	badge.ZIndex = 6
	badge.Visible = false
	U.stroke(badge, "FFFFFF", 1.5, 0)

	attachButtonSkin(b, face, base, stroke, nil, shadow, o.skinKey, colorHex, 16, o.skinTint)
	U.studOverlay(face, { tileSize = 18, alpha = 0.22, tint = "FFFFFF", zIndex = 3, radius = 16 })

	wireKeycap(b, face, stroke, lip, 1.045, fn, icon, shadow)
	b.Parent = parent
	return b
end

U.railButton = U.squareTile

function U.focus(b)
	if U.usesGamepad() then
		GuiService.SelectedObject = b
	end
end

-- Crisp Light Academy Modal Sheet
local backdrop = Instance.new("TextButton")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.Text = ""
backdrop.AutoButtonColor = false
backdrop.BackgroundColor3 = col("091024")
backdrop.BackgroundTransparency = 0.45
backdrop.BorderSizePixel = 0
backdrop.ZIndex = 0
backdrop.Parent = modalGui

local modalRoot = Instance.new("Frame")
modalRoot.Name = "ModalRoot"
modalRoot.BackgroundTransparency = 1
modalRoot.Size = UDim2.fromScale(1, 1)
modalRoot.ZIndex = 1
modalRoot.Parent = modalGui

local modalWrap = Instance.new("Frame")
modalWrap.Name = "ModalWrap"
modalWrap.AnchorPoint = Vector2.new(0.5, 0.5)
modalWrap.Position = UDim2.fromScale(0.5, 0.5)
modalWrap.Size = D(MODAL_W, MODAL_H)
modalWrap.BackgroundTransparency = 1
modalWrap.ZIndex = 1
modalWrap.Parent = modalRoot
local modalScale = Instance.new("UIScale", modalWrap)

local panelShadow = Instance.new("Frame")
panelShadow.Name = "SheetShadow"
panelShadow.AnchorPoint = Vector2.new(0.5, 0.5)
panelShadow.Position = UDim2.new(0.5, 0, 0.5, 6)
panelShadow.Size = D(MODAL_W + 14, MODAL_H + 14)
panelShadow.BackgroundColor3 = col("060C1E")
panelShadow.BackgroundTransparency = 0.72
panelShadow.BorderSizePixel = 0
panelShadow.ZIndex = 1
panelShadow.Parent = modalWrap
U.round(panelShadow, 22)

local panel = Instance.new("Frame")
panel.Name = "AcademySheet"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = D(MODAL_W, MODAL_H)
panel.BackgroundColor3 = col(U.navy)
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.ZIndex = 2
panel.SelectionGroup = true
panel.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
panel.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
panel.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
panel.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
panel.Parent = modalWrap
U.round(panel, 18)
local panelPop = Instance.new("UIScale", panel)
local panelStroke = U.stroke(panel, U.ink, 2.5, 0)
local panelTween, scaleTween, shadowScaleTween, shadowFadeTween

local ACCENT = {
	Shop = "F59E0B",
	Pets = "F59E0B",
	Eggs = U.blue,
	Rebirth = U.purple,
	Rewards = U.green,
	Honors = U.blue,
	Settings = "5B6B88",
	VIP = U.purple,
	Training = U.blue,
	Prepare = "144A36",
	Exam = "144A36",
	Result = U.red,
	Diploma = U.gold,
	Delete = U.red,
	Reveal = U.purple,
}

local modalTweenSize = Vector2.zero
function U.fit()
	local lay = U.computeLayout(modalGui)
	modalTweenSize = Vector2.new(lay.w, lay.h)
	modalScale.Scale = lay.modalScale
	return lay.modalScale
end

modalGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(U.fit)
U.fit()

function U.close()
	if U.onClose then
		local fn = U.onClose
		U.onClose = nil
		fn()
	end
	if panelTween then
		panelTween:Cancel()
		panelTween = nil
	end
	if scaleTween then
		scaleTween:Cancel()
		scaleTween = nil
	end
	if shadowScaleTween then
		shadowScaleTween:Cancel()
		shadowScaleTween = nil
	end
	if shadowFadeTween then
		shadowFadeTween:Cancel()
		shadowFadeTween = nil
	end
	modalGui.Enabled = false
	backdrop.BackgroundTransparency = 0.45
	U.mode = nil
	for _, o in panel:GetChildren() do
		if o:IsA("GuiObject") then
			o:Destroy()
		end
	end
	GuiService.SelectedObject = nil
end

backdrop.Activated:Connect(function()
	if U.mode and U.mode ~= "Exam" and U.mode ~= "Reveal" then
		U.close()
	end
end)

function U.open(name, title, exit, opts)
	U.close()
	U.mode = name
	modalGui.Enabled = true
	U.fit()
	local o = opts or {}

	backdrop.BackgroundTransparency = 0.45
	panel.BackgroundTransparency = 0
	panelStroke.Transparency = 0
	panelShadow.Visible = true

	local winBg = U.applyWindowArt(panel, o.windowBg or name, 0, 56, MODAL_W, MODAL_H - 56, 0, Enum.ScaleType.Stretch)
	if winBg then
		U.round(winBg, 16)
	end
	U.studOverlay(panel, {
		tileSize = 22,
		alpha = 0.84,
		tint = "8BA0C4",
		zIndex = 0,
		radius = 18,
	})

	local accent = o.accent or ACCENT[name] or U.blue
	local headerClip = U.frame(panel, 0, 0, MODAL_W, 56, accent, 0)
	headerClip.Name = "HeaderClip"
	headerClip.BackgroundTransparency = 1
	headerClip.ClipsDescendants = true
	headerClip.ZIndex = 2
	local headerBar = U.frame(headerClip, 0, 0, MODAL_W, 74, accent, 17)
	headerBar.Name = "Header"
	headerBar.ZIndex = 2
	U.gradient(headerBar, "FFFFFF", "D4E1FA", 90)
	U.studOverlay(headerBar, {
		tileSize = 18,
		alpha = 0.46,
		tint = "FFFFFF",
		zIndex = 3,
		radius = 17,
	})
	local headerGloss = U.frame(headerBar, 0, 0, MODAL_W, 25, "FFFFFF", 14)
	headerGloss.BackgroundTransparency = 0.82
	headerGloss.ZIndex = 2
	local headerEdge = U.frame(panel, 0, 56, MODAL_W, 2, U.ink, 0)
	headerEdge.BackgroundTransparency = 0.85
	headerEdge.ZIndex = 2

	local isGoldHeader = accent == U.gold
	local titleColor = if isGoldHeader then U.ink else "FFFFFF"
	local hasBadge = o.badge ~= nil
	local titleLabel = U.label(panel, title or name, 20, 10, if hasBadge then 368 else 530, 36, 22, titleColor, Enum.TextXAlignment.Left)
	titleLabel.Name = "Title"
	titleLabel.Font = U.fonts.display
	titleLabel.ZIndex = 3
	if not isGoldHeader then
		U.outline(titleLabel, 1.8)
	end

	if hasBadge then
		local chip = U.pill(panel, 412, 13, 152, 30, U.ink, "FFFFFF")
		chip.ZIndex = 3
		local tIcon = U.icon(chip, "trophy", 9, 4, 22, 22, 14, U.gold)
		tIcon.ZIndex = 4
		local bl = U.label(chip, o.badge, 35, 2, 109, 26, 14, U.gold, Enum.TextXAlignment.Left)
		bl.Font = U.fonts.display
		bl.ZIndex = 4
	end

	local closeBtn = U.button(panel, "×", MODAL_W - 48, 10, 34, 34, U.red, exit or U.close, {
		radius = 11,
		textSize = 20,
		lip = 3,
		font = U.fonts.display,
		skinKey = "pink_fill",
		skinTint = "FF7A85",
	})
	closeBtn.ZIndex = 4
	U.focus(closeBtn)

	-- Laser-straight segmented tabs (consistent height & baseline)
	if o.tabs and o.onTab then
		local tabRow = Instance.new("Frame")
		tabRow.Name = "Tabs"
		tabRow.BackgroundTransparency = 1
		tabRow.Position = D(16, 66)
		tabRow.Size = D(MODAL_W - 32, 32)
		tabRow.Parent = panel
		local tl = Instance.new("UIListLayout")
		tl.FillDirection = Enum.FillDirection.Horizontal
		tl.HorizontalFlex = Enum.UIFlexAlignment.Fill
		tl.Padding = UDim.new(0, 6)
		tl.SortOrder = Enum.SortOrder.LayoutOrder
		tl.Parent = tabRow

		for idx, tabName in o.tabs do
			local active = tabName == o.activeTab
			local tb = U.button(
				tabRow,
				tabName,
				0,
				0,
				92,
				32,
				if active then (ACCENT[tabName] or U.blue) else U.cardAlt,
				function()
					o.onTab(tabName)
				end,
				{
					textSize = 13,
					radius = 9,
					quiet = not active,
					skinKey = if not active then "tab_inactive" else nil,
					lip = 3,
					layoutOrder = idx,
				}
			)
			if active then
				local tabFace = tb:FindFirstChild("Face")
				if tabFace then
					local bar = U.frame(tabFace, 0, 0, 0, 3, "FFFFFF", 99)
					bar.Size = UDim2.new(0.45, 0, 0, 3)
					bar.AnchorPoint = Vector2.new(0.5, 1)
					bar.Position = UDim2.new(0.5, 0, 1, -2)
					bar.BackgroundTransparency = 0.25
					bar.ZIndex = 5
				end
			end
			if o.alerts and o.alerts[tabName] then
				local dot = U.frame(tb, 0, 0, 7, 7, U.red, 999)
				dot.AnchorPoint = Vector2.new(1, 0)
				dot.Position = UDim2.new(1, -4, 0, 4)
				dot.ZIndex = 6
			end
		end
	end

	if not isReduced() then
		panelPop.Scale = 0.94
		panel.Position = UDim2.new(0.5, 0, 0.5, 14)
		panelShadow.BackgroundTransparency = 1
		panelShadow.Position = UDim2.new(0.5, 0, 0.5, 20)
		panelTween = U.tween(panelPop, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
		scaleTween = U.tween(panel, 0.18, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
		shadowFadeTween = U.tween(panelShadow, 0.16, { BackgroundTransparency = 0.72 })
		shadowScaleTween = U.tween(panelShadow, 0.18, { Position = UDim2.new(0.5, 0, 0.5, 6) }, Enum.EasingStyle.Back)
		task.defer(function()
			if modalGui.Enabled and U.mode == name then
				local live = modalGui.AbsoluteSize
				if live.X > 0 and live.Y > 0 and live ~= modalTweenSize then
					U.fit()
				end
			end
		end)
	else
		panelPop.Scale = 1
		panel.Position = UDim2.fromScale(0.5, 0.5)
		panelShadow.BackgroundTransparency = 0.72
		panelShadow.Position = UDim2.new(0.5, 0, 0.5, 6)
	end
	return panel
end

local overlayRoot = Instance.new("Frame")
overlayRoot.Name = "OverlayRoot"
overlayRoot.BackgroundTransparency = 1
overlayRoot.Size = UDim2.fromScale(1, 1)
overlayRoot.ZIndex = 20
overlayRoot.Parent = overlayGui

local function overlayScaleFactor()
	return U.screenScale(overlayGui, 0.40, 2.2)
end

function U.toast(t, c)
	local accent = c or U.blue
	local pin = Instance.new("Frame")
	pin.BackgroundTransparency = 1
	pin.Size = D(0, 0)
	pin.Position = UDim2.fromScale(0.5, 0.11)
	pin.ZIndex = 30
	pin.Parent = overlayRoot
	local f = U.pill(pin, 0, 0, 360, 42, U.cardBg, accent)
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = D(0, 0)
	f.ZIndex = 30
	Instance.new("UIScale", f).Scale = overlayScaleFactor()
	if U.last and U.last.Parent then
		U.last:Destroy()
	end
	U.last = pin
	local sh = U.dropShadow(f, f, 999, 3, 2, 0.85)
	sh.AnchorPoint = Vector2.new(0, 0)
	sh.Position = D(-1, 3)
	sh.Size = UDim2.new(1, 2, 1, 0)
	sh.ZIndex = 29
	local dot = U.frame(f, 14, 15, 12, 12, accent, 999)
	dot.ZIndex = 31
	local lbl = U.label(f, t, 34, 4, 312, 34, 15, U.ink, Enum.TextXAlignment.Left)
	lbl.Font = U.fonts.display
	lbl.ZIndex = 31
	if not isReduced() then
		U.tween(pin, 0.2, { Position = UDim2.fromScale(0.5, 0.08) }, Enum.EasingStyle.Back)
	else
		pin.Position = UDim2.fromScale(0.5, 0.08)
	end
	Debris:AddItem(pin, 2.3)
end

local pool = {}
function U.float(t, c, point)
	if #pool > 24 then
		pool[1]:Destroy()
		table.remove(pool, 1)
	end
	local l = table.remove(pool)
	if not l then
		l = U.label(overlayRoot, "", 0, 0, 210, 40, 28)
		l.Font = U.fonts.display
		l.ZIndex = 25
		U.outline(l, 2.2)
		Instance.new("UIScale", l)
	end
	local ls = l:FindFirstChildOfClass("UIScale")
	if ls then
		ls.Scale = overlayScaleFactor()
	end
	l.Text = t
	l.TextColor3 = col(c)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	local x = math.random(39, 61) / 100
	local p = point and (point - overlayRoot.AbsolutePosition)
	l.Position = if p then D(p.X, p.Y) else UDim2.fromScale(x, 0.57)
	l.TextTransparency = 0
	l.Visible = true
	local dest = if p then D(p.X, p.Y + (if p.Y < 90 then 68 else -68)) else UDim2.fromScale(x + math.random(-5, 5)/100, 0.32)
	U.tween(l, 0.56, { Position = dest, TextTransparency = 0.1 })
	task.delay(0.6, function()
		if l.Parent then
			l.Visible = false
			table.insert(pool, l)
		end
	end)
end

function U.burst(n)
	if isReduced() then
		return
	end
	local s = overlayScaleFactor()
	local bw = math.max(4, math.round(8 * s))
	local bh = math.max(6, math.round(11 * s))
	local palette = { "FFC72C", "14CB7C", "2575FC", "EC4899" }
	for i = 1, math.min(n, 22) do
		local o = U.frame(overlayRoot, 0, 0, bw, bh, palette[i % 4 + 1], math.max(2, math.round(4 * s)))
		o.ZIndex = 24
		o.Position = UDim2.fromScale(0.5, 0.45)
		U.tween(
			o,
			0.75,
			{ Position = UDim2.fromScale(math.random(), math.random()), Rotation = 260, BackgroundTransparency = 1 }
		)
		Debris:AddItem(o, 0.82)
	end
end

function U.rays()
	return nil
end

local Motion = require(script.Parent.Parent.Effects.Motion)
function U.viewport(parent, m, x, y, w, h, accentHex)
	local accent = accentHex or U.borderSubtle
	local hasRarity = accentHex ~= nil and accentHex ~= U.borderSubtle
	local tintTop = if hasRarity then Color3.new(1, 1, 1):Lerp(col(accent), 0.11):ToHex() else "FFFFFF"
	local tintBot = if hasRarity then col("D6E3FA"):Lerp(col(accent), 0.28):ToHex() else "D6E3FA"
	local stage = U.card(parent, x, y, w, h, {
		bg = if hasRarity then tintBot else "E7EFFD",
		stroke = accent,
		strokeWidth = 2,
		radius = 16,
		gradTop = tintTop,
		gradBot = tintBot,
	})
	stage.ClipsDescendants = true

	if hasRarity then
		local halo = U.frame(stage, 0, 0, 0, 0, accent, 999)
		halo.Name = "RarityHalo"
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, 0.54)
		halo.Size = UDim2.fromScale(0.84, 0.84)
		halo.BackgroundTransparency = 0.72
		halo.ZIndex = 0
		local core = U.frame(stage, 0, 0, 0, 0, "FFFFFF", 999)
		core.Name = "RarityCore"
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.Position = UDim2.fromScale(0.5, 0.54)
		core.Size = UDim2.fromScale(0.52, 0.52)
		core.BackgroundTransparency = 0.62
		core.ZIndex = 0
		for _, gs in { { 0.62, 0.14, 0.93 }, { 0.50, 0.11, 0.87 }, { 0.36, 0.08, 0.81 } } do
			local floorSh = U.frame(stage, 0, 0, 0, 0, "090E1A", 999)
			floorSh.Name = "GroundShadow"
			floorSh.AnchorPoint = Vector2.new(0.5, 0.5)
			floorSh.Position = UDim2.fromScale(0.5, 0.81)
			floorSh.Size = UDim2.fromScale(gs[1], gs[2])
			floorSh.BackgroundTransparency = gs[3]
			floorSh.ZIndex = 1
		end
		if not isReduced() and (accent == U.purple or accent == U.gold or accent == "F59E0B" or accent == "FF9238" or accent == "A496FF") then
			local hScale = Instance.new("UIScale", halo)
			local tw = TweenService:Create(
				hScale,
				TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Scale = 1.09 }
			)
			tw:Play()
			stage.Destroying:Once(function()
				tw:Cancel()
			end)
		end
	end

	local v = Instance.new("ViewportFrame")
	v.Size = UDim2.fromScale(1, 1)
	v.BackgroundTransparency = 1
	v.Ambient = col("E2E8F0")
	v.LightColor = col("FFFFFF")
	v.LightDirection = Vector3.new(-1, -1.2, -1)
	v.Parent = stage
	local cam = Instance.new("Camera", v)
	v.CurrentCamera = cam
	m.Parent = v
	local f, size = m:GetBoundingBox()
	local dist = math.max(size.X * h / w, size.Y, size.Z) * 1.25
	local center = f.Position
	local angle = math.atan2(-0.42, -1)
	local horizDist = math.sqrt(0.42 * 0.42 + 1) * dist
	local vertOffset = 0.22 * dist
	local portrait=m.Name:match("^Portrait")~=nil
	if portrait then
		cam.FieldOfView=38
		center=m.Head.Position-Vector3.new(0,.68,0)
		horizDist=8.2
		vertOffset=.64
		angle=math.pi+.16
	end
	local function setCam(a)
		local camPos = center + Vector3.new(math.sin(a) * horizDist, vertOffset, math.cos(a) * horizDist)
		cam.CFrame = CFrame.lookAt(camPos, center)
	end
	setCam(angle)

	if not isReduced() then
		local pop = Instance.new("UIScale", stage)
		pop.Scale = 0.92
		U.tween(pop, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		local pose, shell = Motion.bind(m), Motion.egg(m)
		local elapsed = 0
		local conn = RunService.RenderStepped:Connect(function(dt)
			if portrait then
				angle=math.pi+.36*math.sin(elapsed*.81)
			else
				angle += dt * (if pose or shell then .38 else .66)
			end
			elapsed += dt
			if pose then pose(elapsed,.28,false) end
			if shell then shell(elapsed,U.mode=="Reveal") end
			setCam(angle)
		end)
		v.Destroying:Once(function()
			conn:Disconnect()
		end)
	end
	return stage
end

return U
