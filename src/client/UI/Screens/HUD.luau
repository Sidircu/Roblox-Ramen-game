--!nonstrict
-- Always-visible HUD: few fixed buttons, big and colourful; everything else opens from them.
--   top-centre    yen and sakura in big numbers (they pulse when they go up, 12.3K / 4.5M), the
--                 level badge with its XP bar, and under them the clock, the day and the rating,
--                 and, left of the clock, the boosts of the restaurant with their time left (tap:
--                 the 💎 window)
--   left column   the big coloured buttons: ingredients (green), shop (gold), recipes (orange),
--                 staff (blue), decorate (pink), rebirth (purple), each with a red dot counting
--                 what waits there (and a little hop every few seconds while it does)
--   top-right     gifts (with the timer of the next one), daily gift, Robux shop, friends,
--                 settings (small); under them the dishes to wash and the orders, oldest first
--   bottom-centre the current goal with its progress and its reward (tap: claim it, or see all
--                 the goals); above it what you hold, with a put-down button
-- On phones everything is smaller and the bottom bar sits right of the thumbstick, clear of the
-- jump button; fewer orders are listed. The frame named "Dock" holds the left column (the
-- tutorial and the tips point at its buttons by name).
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Formulas = require(Shared.Logic.Formulas)
local ShopLogic = require(Shared.Logic.Shop)
local Recipes = require(Shared.Config.Recipes)
local Ingredients = require(Shared.Config.Ingredients)
local Upgrades = require(Shared.Config.Upgrades)
local Licenses = require(Shared.Config.Licenses)
local Expansions = require(Shared.Config.Expansions)
local StaffCfg = require(Shared.Config.Staff)
local Quests = require(Shared.Config.Quests)
local Missions = require(Shared.Config.Missions)
local MissionLogic = require(Shared.Logic.Missions)
local Ads = require(Shared.Config.Ads)
local GameConfig = require(Shared.Config.GameConfig)
local Items = require(Shared.Config.Items)
local UiTheme = require(Shared.Config.UiTheme)
local Ambience = require(Shared.Logic.Ambience)
local Kit = require(script.Parent.Parent.Kit)
local Core = require(script.Parent.Parent.Parent.Core)

local HUD = { modal = false }
local T = Kit.Theme
local t = Locale.t
local refs = {}
local player = Players.LocalPlayer
local SHOP_CFG = { Upgrades = Upgrades, Ads = Ads, Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg, MaxStaff = GameConfig.MaxStaff, Items = Items, CounterSeats = GameConfig.CounterSeats }

-- the left column, top to bottom (keyboard shortcuts in Controllers/FirstPerson)
local SIDE = {
	{ id = "Supplier", icon = "📦", key = "ui.hud_supplier", color = "green", hotkey = "O", build = true },
	{ id = "Shop", icon = "🛒", key = "ui.shop", color = "gold", hotkey = "U", build = true },
	{ id = "Recipes", icon = "🍜", key = "ui.recipes", color = "orange", hotkey = "M", screen = "Menu" },
	{ id = "Staff", icon = "👥", key = "ui.staff", color = "blue", hotkey = "K", build = true },
	{ id = "Build", icon = "🎨", key = "ui.decorate", color = "pink", hotkey = "B", build = true },
	{ id = "Franchise", icon = "🌟", key = "ui.rebirth", color = "purple" },
}
-- the round buttons at the top-right
local CORNER_BUTTONS = {
	{ id = "Gifts", icon = "🎁", key = "ui.gifts", color = "pink", hotkey = "R" },
	{ id = "Daily", icon = "📅", key = "ui.hud_daily", color = "gold" },
	{ id = "Premium", icon = "💎", key = "ui.premium", color = "purple" },
	{ id = "Invite", icon = "👋", key = "ui.hud_friends", color = "blue" },
	{ id = "Settings", icon = "⚙️", key = "ui.hud_settings", color = "navy", small = true },
}

-- the boosts bought with Robux (Config/Monetization) shown left of the clock while they last
local BOOST_CHIPS = {
	{ id = "x2", icon = "⚡ ×2", color = "gold" },
	{ id = "rush", icon = "🔔", color = "orange" },
	{ id = "golden", icon = "🌟", color = "gold" },
	{ id = "rare", icon = "✨", color = "purple" },
}

-- sizes per kind of screen (units, see Controllers/UI); goalX: centre of the bottom bar as a
-- fraction of the width (on touch screens right of the middle, past the thumbstick)
local LAYOUT = {
	phone = { side = 54, sideGap = 5, sideLabel = 11, corner = 44, cornerSmall = 36, cornerLabels = false, money = 40, moneyText = 25, info = 26, goalW = 400, goalH = 44, goalX = 0.57, tickets = 3, ticketW = 214, ticketH = 58 },
	tablet = { side = 68, sideGap = 7, sideLabel = 13, corner = 52, cornerSmall = 42, cornerLabels = true, money = 46, moneyText = 29, info = 30, goalW = 470, goalH = 50, goalX = 0.55, tickets = 4, ticketW = 236, ticketH = 62 },
	desktop = { side = 76, sideGap = 8, sideLabel = 14, corner = 56, cornerSmall = 44, cornerLabels = true, money = 50, moneyText = 32, info = 32, goalW = 520, goalH = 52, goalX = 0.5, tickets = 5, ticketW = 236, ticketH = 62 },
}

local function L()
	return LAYOUT[Kit.profile] or LAYOUT.desktop
end

local function lang()
	return Locale.get()
end

local function keyboard()
	return UserInputService.KeyboardEnabled
end

local function sound(name)
	if Core.C.Audio then
		Core.C.Audio.play(name)
	end
end

local function open(id, arg)
	if id == "Build" then
		Core.C.Build.toggle()
		return
	end
	local screen = id
	for _, b in ipairs(SIDE) do
		if b.id == id and b.screen then
			screen = b.screen
		end
	end
	Core.C.UI.toggle(screen, arg)
end

-- white words outlined in navy, in the round font
local function words(parent, text, size, props)
	local base = { Parent = parent, Text = text or "", TextSize = size, FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = false }
	local outline = UiTheme.Stroke.Text
	for k, v in pairs(props or {}) do
		if k == "outline" then
			outline = v
		else
			base[k] = v
		end
	end
	local l = Kit.label("", base)
	if outline > 0 then
		Kit.outline(l, outline)
	end
	return l
end

-- a label that shrinks a little for long texts instead of being cut
local function fitting(l, max, min)
	l.TextScaled = true
	Kit.new("UITextSizeConstraint", { MaxTextSize = max, MinTextSize = min or 9, Parent = l })
	return l
end

-- a rounded pill (a frame, or a button when onClick is given)
local function pill(props, onClick, color)
	local f = Kit.new(onClick and "TextButton" or "Frame", props, { Kit.corner(22), Kit.stroke(T.navy, 3), Kit.sheen(0.86) })
	f.BackgroundColor3 = color or props.BackgroundColor3 or T.card
	if onClick then
		f.Text = ""
		f.AutoButtonColor = true
		Kit.press(f)
		f.MouseButton1Click:Connect(function()
			sound("ui")
			onClick()
		end)
	end
	return f
end

------------------------------------------------------------------ building the HUD
local function moneyPill(parent, name, color, glyph, order, onPlus)
	local box = Kit.new("Frame", { Name = name, BackgroundTransparency = 1, Size = UDim2.fromOffset(190, 50), LayoutOrder = order, Parent = parent })
	local body = pill({ Name = "Body", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.new(1, -18, 1, -6), Parent = box }, nil, color)
	-- the round coin (or flower) half outside the pill, like the simulators
	local coin = Kit.new("Frame", { Name = "Coin", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = T.white, Parent = box }, { Kit.corner(25), Kit.stroke(T.navy, 3), Kit.sheen(0.9) })
	local g = Kit.label(glyph, { Name = "Glyph", Parent = coin, Position = UDim2.fromOffset(7, 7), Size = UDim2.new(1, -14, 1, -14), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	local amount = words(body, "0", 30, { Name = "Amount", Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -66, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, outline = 2.5 })
	fitting(amount, 30, 12)
	-- a small green "+" for more (the Robux shop)
	local plus = Kit.new("TextButton", { Name = "Plus", Text = "+", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = T.green, FontFace = T.title, TextSize = 22, TextColor3 = T.white, Parent = body }, { Kit.corner(14), Kit.stroke(T.navy, 2.5), Kit.sheen(0.85) })
	Kit.outline(plus, 2)
	Kit.press(plus)
	plus.MouseButton1Click:Connect(function()
		sound("ui")
		onPlus()
	end)
	return { box = box, body = body, coin = coin, glyph = g, amount = amount, plus = plus }
end

local function sideButton(parent, def, order)
	local color = Kit.accent(def.color)
	local btn = Kit.new("TextButton", { Name = def.id, Text = "", Size = UDim2.fromOffset(76, 76), BackgroundColor3 = color, LayoutOrder = order, AutoButtonColor = true, Parent = parent }, {
		Kit.corner(18), Kit.stroke(T.navy, 3.5), Kit.sheen(0.8),
	})
	-- a glossy band on the top half
	Kit.new("Frame", { Name = "Gloss", BackgroundColor3 = T.white, BackgroundTransparency = 0.8, Position = UDim2.new(0, 5, 0, 4), Size = UDim2.new(1, -10, 0.36, 0), Parent = btn }, { Kit.corner(12) })
	local icon = Kit.label(def.icon, { Name = "Icon", Parent = btn, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.08, 0), Size = UDim2.new(0.62, 0, 0.52, 0), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	local label = words(btn, "", 14, { Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -6, 0.3, 0) })
	fitting(label, 14, 8)
	if def.hotkey and keyboard() then
		local key = Kit.new("Frame", { Name = "Key", Position = UDim2.fromOffset(-6, -6), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = T.navy, Parent = btn }, { Kit.corner(7), Kit.stroke(T.white, 1.5, 0.2) })
		words(key, def.hotkey, 13, { Size = UDim2.fromScale(1, 1), outline = 0 })
	end
	Kit.press(btn)
	btn.MouseButton1Click:Connect(function()
		sound("ui")
		open(def.id)
	end)
	return { button = btn, label = label, icon = icon, def = def, badge = Kit.badge(btn, 24, true) }
end

local function cornerButton(parent, def, order)
	local color = Kit.accent(def.color)
	local cell = Kit.new("Frame", { Name = def.id, BackgroundTransparency = 1, Size = UDim2.fromOffset(56, 76), LayoutOrder = order, Parent = parent })
	local btn = Kit.new("TextButton", { Name = "Button", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(56, 56), BackgroundColor3 = color, AutoButtonColor = true, Parent = cell }, {
		Kit.corner(28), Kit.stroke(T.navy, 3), Kit.sheen(0.8),
	})
	Kit.label(def.icon, { Name = "Icon", Parent = btn, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.58, 0.58), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	local label = words(cell, "", 13, { Name = "Label", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, 10, 0, 18) })
	fitting(label, 13, 8)
	if def.hotkey and keyboard() then
		local key = Kit.new("Frame", { Name = "Key", Position = UDim2.fromOffset(-5, -5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = T.navy, Parent = btn }, { Kit.corner(6), Kit.stroke(T.white, 1.5, 0.2) })
		words(key, def.hotkey, 12, { Size = UDim2.fromScale(1, 1), outline = 0 })
	end
	Kit.press(btn)
	btn.MouseButton1Click:Connect(function()
		sound("ui")
		Core.C.UI.toggle(def.id)
	end)
	return { cell = cell, button = btn, label = label, def = def, badge = Kit.badge(btn, 22, true) }
end

function HUD.create(root)
	local top = Kit.new("Frame", { Name = "HUD", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = root })
	HUD.frame = top

	-- top-centre: level, yen, sakura
	local money = Kit.new("Frame", { Name = "Money", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(520, 56), Parent = top }, {
		Kit.list(Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	refs.money = money
	local level = Kit.new("Frame", { Name = "Level", BackgroundTransparency = 1, Size = UDim2.fromOffset(92, 56), LayoutOrder = 1, Parent = money })
	local star = Kit.new("Frame", { Name = "Badge", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = T.purple, Parent = level }, { Kit.corner(23), Kit.stroke(T.navy, 3), Kit.sheen(0.8) })
	refs.levelBadge = star
	refs.level = words(star, "1", 22, { Size = UDim2.fromScale(1, 1), outline = 2.5 })
	fitting(refs.level, 22, 10)
	local xpBar, xpFill = Kit.bar(0, T.purple, { Name = "Xp", Parent = level, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 40, 0.5, 0), Size = UDim2.new(1, -40, 0, 16) })
	Kit.stroke(T.navy, 2.5).Parent = xpBar
	xpBar.BackgroundColor3 = T.white
	refs.xpBar, refs.xpFill = xpBar, xpFill
	refs.xpText = words(xpBar, "", 11, { Size = UDim2.fromScale(1, 1), ZIndex = 2, outline = 1.5 })
	refs.yenPill = moneyPill(money, "Wallet", T.gold, "¥", 2, function()
		Core.C.UI.open("Premium")
	end)
	refs.yen = refs.yenPill.amount
	refs.yenPill.glyph.FontFace = T.title
	refs.yenPill.glyph.TextColor3 = Kit.accent("gold"):Lerp(T.navy, 0.35)
	refs.sakuraPill = moneyPill(money, "Sakura", T.pink, "🌸", 3, function()
		Core.C.UI.open("Premium")
	end)
	refs.sakura = refs.sakuraPill.amount

	-- under the money: clock, day, rating (tap: the summary of the last day)
	refs.day = pill({ Name = "Clock", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), Size = UDim2.fromOffset(330, 32), Parent = top }, function()
		local report = Core.C.Data.day and Core.C.Data.day.report
		if report then
			Core.C.UI.open("DayReport", report)
		end
	end, T.navy)
	refs.day:FindFirstChildOfClass("UIStroke").Color = T.white
	refs.day:FindFirstChildOfClass("UIStroke").Transparency = 0.4
	refs.day.BackgroundTransparency = 0.25
	refs.clock = words(refs.day, "", 16, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0) })
	fitting(refs.clock, 16, 9)
	-- someone else's restaurant: like it, or go home
	refs.visit = Kit.new("Frame", { Name = "Visit", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(300, 40), Visible = false, Parent = top }, { Kit.list(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Center) })
	refs.like = Kit.button("❤️ " .. t("ui.like"), { parent = refs.visit, size = UDim2.fromOffset(150, 38), style = "pink", textSize = 16, order = 1, onClick = function()
		NetDef.event("Like"):FireServer()
	end })
	refs.home = Kit.button("🏠 " .. t("ui.home"), { parent = refs.visit, size = UDim2.fromOffset(130, 38), style = "plain", textSize = 16, order = 2, onClick = function()
		NetDef.event("GoHome"):FireServer()
	end })

	-- left of the clock, on its row: the boosts that run now, with the time left (the toasts and
	-- the cards of purchases show under the clock, so they never hide them)
	refs.boosts = Kit.new("Frame", { Name = "Boosts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.5, -150, 0, 60), Size = UDim2.fromOffset(320, 30), Visible = false, Parent = top }, {
		Kit.list(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center),
	})
	refs.boostChips = {}
	for i, b in ipairs(BOOST_CHIPS) do
		local chip = pill({ Name = "Boost_" .. b.id, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Visible = false, Parent = refs.boosts }, function()
			Core.C.UI.open("Premium", "boost")
		end, Kit.accent(b.color))
		Kit.padding(12, 0).Parent = chip
		refs.boostChips[b.id] = { chip = chip, def = b, label = words(chip, "", 15, { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, outline = 2 }) }
	end

	-- left column
	refs.dock = Kit.new("Frame", { Name = "Dock", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(80, 520), Parent = top }, {
		Kit.list(Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	refs.buttons = {}
	for i, def in ipairs(SIDE) do
		refs.buttons[def.id] = sideButton(refs.dock, def, i)
	end

	-- top-right row
	refs.corner = Kit.new("Frame", { Name = "Corner", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(330, 76), Parent = top }, {
		Kit.list(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Top),
	})
	refs.cornerButtons = {}
	for i, def in ipairs(CORNER_BUTTONS) do
		refs.cornerButtons[def.id] = cornerButton(refs.corner, def, i)
	end

	-- dishes: shown when some are dirty
	refs.dishes = pill({ Name = "Dishes", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 88), Size = UDim2.fromOffset(150, 32), Visible = false, Parent = top })
	refs.dishesLabel = Kit.label("", { Parent = refs.dishes, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), TextSize = 16, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	fitting(refs.dishesLabel, 16, 9)

	-- the orders, oldest first (tap one for the step-by-step guide)
	refs.tickets = Kit.new("Frame", { Name = "Tickets", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 88), Size = UDim2.fromOffset(236, 420), Parent = top }, { Kit.list(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Right) })

	-- bottom: the goal, and what you hold above it
	refs.goal = Kit.new("TextButton", { Name = "Goal", Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(520, 52), BackgroundColor3 = T.white, AutoButtonColor = true, Visible = false, Parent = top }, {
		Kit.corner(26), Kit.stroke(T.navy, 3), Kit.sheen(0.92),
	})
	Kit.press(refs.goal)
	refs.goal.MouseButton1Click:Connect(function()
		sound("ui")
		local g = HUD.currentGoal()
		if g and g.done and g.claim then
			g.claim()
		elseif g and g.help == "build" and Core.C.Build and not Core.C.Build.active then
			-- missions about decorating go straight to the decorating mode
			Core.C.Build.toggle()
		elseif g and type(g.help) == "table" and not g.locked then
			Core.C.UI.open(g.help[1], g.help[2])
		else
			Core.C.UI.open("Goals", g and g.chain and "missions" or "quests")
		end
	end)
	local target = Kit.new("Frame", { Name = "Icon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = T.green, Parent = refs.goal }, { Kit.corner(29), Kit.stroke(T.navy, 3), Kit.sheen(0.82) })
	refs.goalIcon = Kit.label("🎯", { Parent = target, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	refs.goalText = Kit.label("", { Name = "Text", Parent = refs.goal, Position = UDim2.new(0, 60, 0, 4), Size = UDim2.new(1, -200, 0.5, -2), FontFace = T.title, TextColor3 = T.navy, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	fitting(refs.goalText, 18, 10)
	local gbar, gfill = Kit.bar(0, T.green, { Name = "Bar", Parent = refs.goal, Position = UDim2.new(0, 60, 0.5, 3), Size = UDim2.new(1, -200, 0.5, -10) })
	Kit.stroke(T.navy, 2).Parent = gbar
	refs.goalBar, refs.goalFill = gbar, gfill
	refs.goalCount = words(gbar, "", 13, { Size = UDim2.fromScale(1, 1), ZIndex = 2, outline = 1.5 })
	fitting(refs.goalCount, 13, 8)
	-- a small tag on the top edge: which mission of the chain this is, or "daily"
	refs.goalTag = Kit.new("Frame", { Name = "Tag", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(62, 0), Size = UDim2.fromOffset(110, 17), BackgroundColor3 = T.navy, ZIndex = 3, Parent = refs.goal }, { Kit.corner(8) })
	refs.goalTagText = Kit.label("", { Parent = refs.goalTag, Size = UDim2.fromScale(1, 1), TextSize = 12, FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, ZIndex = 4 })
	fitting(refs.goalTagText, 12, 8)
	local reward = Kit.new("Frame", { Name = "Reward", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(126, 36), BackgroundColor3 = T.gold, Parent = refs.goal }, { Kit.corner(18), Kit.stroke(T.navy, 2.5), Kit.sheen(0.85) })
	refs.goalReward = reward
	refs.goalRewardText = words(reward, "", 16, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0) })
	fitting(refs.goalRewardText, 16, 8)

	refs.hands = pill({ Name = "Hands", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -72), Size = UDim2.fromOffset(400, 42), Visible = false, Parent = top }, nil, T.navy)
	refs.hands.BackgroundTransparency = 0.2
	refs.hands:FindFirstChildOfClass("UIStroke").Color = T.white
	refs.handsLabel = words(refs.hands, "", 17, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -150, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
	refs.drop = Kit.button("⬇ " .. t("ui.drop") .. (keyboard() and " [G]" or ""), {
		parent = refs.hands, size = UDim2.fromOffset(124, 32), position = UDim2.new(1, -129, 0, 5), style = "plain", textSize = 15, radius = 16,
		onClick = function()
			NetDef.event("DropHands"):FireServer()
		end,
	})

	player:GetAttributeChangedSignal("Hands"):Connect(HUD.refreshHands)
	player:GetAttributeChangedSignal("HandsKind"):Connect(HUD.refreshHands)
	-- G puts down what you hold (keyboard)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.G and refs.hands.Visible then
			NetDef.event("DropHands"):FireServer()
		end
	end)
	HUD.layout()
	Core.C.UI.ProfileChanged:Connect(function()
		HUD.layout()
		HUD.refreshTickets()
		HUD.refresh()
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			HUD.refreshTickets()
			HUD.refreshInfo()
			HUD.refreshBoosts()
			HUD.day()
			HUD.refreshGift()
			HUD.refreshGoal()
			HUD.refreshBadges()
		end
	end)
	Core.C.Data.TicketsChanged:Connect(HUD.refreshTickets)
end

------------------------------------------------------------------ layout per screen
function HUD.layout()
	local l = L()
	local phone = Kit.profile == "phone"
	-- left column
	local n = #SIDE
	refs.dock.Size = UDim2.fromOffset(l.side + 4, n * l.side + (n - 1) * l.sideGap)
	refs.dock:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, l.sideGap)
	refs.dock.Position = phone and UDim2.new(0, 8, 0, 6) or UDim2.new(0, 12, 0.5, 0)
	refs.dock.AnchorPoint = phone and Vector2.new(0, 0) or Vector2.new(0, 0.5)
	for _, b in pairs(refs.buttons) do
		b.button.Size = UDim2.fromOffset(l.side, l.side)
		local c = b.label:FindFirstChildOfClass("UITextSizeConstraint")
		if c then
			c.MaxTextSize = l.sideLabel
		end
	end
	-- money row
	local h = l.money
	refs.money.Size = UDim2.fromOffset(560, h + 6)
	refs.money.Position = UDim2.new(0.5, 0, 0, phone and 4 or 6)
	for _, p in ipairs({ refs.yenPill, refs.sakuraPill }) do
		p.box.Size = UDim2.fromOffset(p == refs.yenPill and (phone and 168 or 200) or (phone and 120 or 140), h)
		p.coin.Size = UDim2.fromOffset(h, h)
		p.coin:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, h / 2)
		p.body.Position = UDim2.new(0, h * 0.4, 0.5, 0)
		p.body.Size = UDim2.new(1, -h * 0.4, 1, -6)
		p.amount.Position = UDim2.fromOffset(h * 0.66, 0)
		p.amount.Size = UDim2.new(1, -h * 0.66 - 34, 1, 0)
		p.amount:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = l.moneyText
	end
	local levelW = phone and 82 or 104
	refs.money.Level.Size = UDim2.fromOffset(levelW, h)
	refs.levelBadge.Size = UDim2.fromOffset(h - 4, h - 4)
	refs.levelBadge:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, (h - 4) / 2)
	refs.xpBar.Position = UDim2.new(0, h - 10, 0.5, 0)
	refs.xpBar.Size = UDim2.new(1, -(h - 10), 0, phone and 14 or 17)
	refs.xpText.Visible = not phone
	-- clock under the money
	refs.day.Position = UDim2.new(0.5, 0, 0, h + (phone and 10 or 14))
	refs.day.Size = UDim2.fromOffset(phone and 280 or 340, l.info)
	local dayW = phone and 280 or 340
	refs.boosts.Position = UDim2.new(0.5, -(dayW / 2 + 8), 0, h + (phone and 10 or 14))
	refs.boosts.Size = UDim2.fromOffset(phone and 210 or 320, l.info)
	for _, c in pairs(refs.boostChips) do
		c.chip.Size = UDim2.fromOffset(0, l.info)
		c.label.Size = UDim2.fromOffset(0, l.info)
	end
	refs.visit.Position = UDim2.new(0.5, 0, 0, h + l.info + (phone and 16 or 22))
	-- corner buttons
	local cw = l.corner
	local labelH = l.cornerLabels and 18 or 0
	local cornerGap = l.cornerLabels and 12 or 6
	refs.corner.Size = UDim2.fromOffset(#CORNER_BUTTONS * (cw + cornerGap), cw + labelH + 4)
	refs.corner:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, cornerGap)
	for _, b in pairs(refs.cornerButtons) do
		local size = b.def.small and l.cornerSmall or cw
		b.cell.Size = UDim2.fromOffset(cw, cw + labelH + (b.def.id == "Gifts" and not l.cornerLabels and 16 or 0))
		b.button.Size = UDim2.fromOffset(size, size)
		b.button.Position = UDim2.new(0.5, 0, 0, (cw - size) / 2)
		b.button:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, size / 2)
		-- on phones only the gift keeps a word under it: its timer
		b.label.Visible = l.cornerLabels or b.def.id == "Gifts"
	end
	local below = cw + labelH + (l.cornerLabels and 12 or 24)
	refs.dishes.Position = UDim2.new(1, -10, 0, below)
	refs.tickets.Size = UDim2.fromOffset(l.ticketW, (l.ticketH + 6) * (l.tickets + 1))
	refs.belowCorner = below
	-- bottom bar
	refs.goal.Size = UDim2.fromOffset(l.goalW, l.goalH)
	refs.goal.Position = UDim2.new(l.goalX, 0, 1, -10)
	refs.goal.Icon.Size = UDim2.fromOffset(l.goalH + 6, l.goalH + 6)
	refs.goal.Icon:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, (l.goalH + 6) / 2)
	refs.goalText.Position = UDim2.new(0, l.goalH + 6, 0, 4)
	refs.goalText.Size = UDim2.new(1, -(l.goalH + 6) - 140, 0.5, -2)
	refs.goalBar.Position = UDim2.new(0, l.goalH + 6, 0.5, 3)
	refs.goalBar.Size = UDim2.new(1, -(l.goalH + 6) - 140, 0.5, -10)
	refs.goalTag.Position = UDim2.fromOffset(l.goalH + 10, 0)
	refs.goalReward.Size = UDim2.fromOffset(phone and 118 or 126, l.goalH - 14)
	HUD.placeHands()
	refs.hands.Size = UDim2.fromOffset(phone and 380 or 420, phone and 38 or 42)
	refs.drop.Size = UDim2.fromOffset(124, phone and 28 or 32)
	refs.drop.Position = UDim2.new(1, -129, 0.5, 0)
	refs.drop.AnchorPoint = Vector2.new(0, 0.5)
end

------------------------------------------------------------------ money
-- where flying coins land (screen pixels, without the top bar inset)
function HUD.walletPoint()
	local c = refs.yenPill and refs.yenPill.coin
	if not c then
		return nil
	end
	return c.AbsolutePosition + c.AbsoluteSize / 2
end

-- the wallet pops a little when a coin lands
local bumping = false
function HUD.bumpWallet()
	if not refs.yenPill or bumping then
		return
	end
	bumping = true
	Kit.bump(refs.yenPill.box, 1.12)
	Kit.bump(refs.yenPill.coin, 1.25)
	task.delay(0.3, function()
		bumping = false
	end)
end

-- the yen counter runs up to the new amount instead of jumping, and pulses when it goes up
local shownYen = nil
local yenTween = nil
local function yenText(v)
	return Format.yenShort(v, lang(), UiTheme.ShortFrom)
end
-- spending: the number flashes red and what was spent floats down from the wallet
local function spentFx(spent)
	refs.yen.TextColor3 = Kit.accent("red")
	TweenService:Create(refs.yen, TweenInfo.new(0.6), { TextColor3 = T.white }):Play()
	local minus = words(refs.yenPill.box, "-" .. yenText(spent), 18, { Name = "Spent", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.6, 0, 1, 0), Size = UDim2.fromOffset(150, 24), ZIndex = 4 })
	minus.TextColor3 = Kit.accent("red")
	TweenService:Create(minus, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Position = UDim2.new(0.6, 0, 1, 26), TextTransparency = 1 }):Play()
	local stroke = minus:FindFirstChildOfClass("UIStroke")
	if stroke then
		TweenService:Create(stroke, TweenInfo.new(0.9), { Transparency = 1 }):Play()
	end
	task.delay(1, function()
		minus:Destroy()
	end)
end

local function showYen(amount)
	if shownYen and amount < shownYen then
		local spent = shownYen - amount
		shownYen = amount
		if yenTween then
			yenTween:Cancel()
		end
		refs.yen.Text = yenText(amount)
		spentFx(spent)
		return
	end
	if not shownYen or amount - shownYen > 1e7 then
		shownYen = amount
		refs.yen.Text = yenText(amount)
		return
	end
	if amount == shownYen then
		return
	end
	local value = Instance.new("NumberValue")
	value.Value = shownYen
	value.Changed:Connect(function(v)
		refs.yen.Text = yenText(math.floor(v + 0.5))
	end)
	if yenTween then
		yenTween:Cancel()
	end
	yenTween = TweenService:Create(value, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Value = amount })
	yenTween:Play()
	Kit.bump(refs.yenPill.box, 1.1)
	shownYen = amount
end

local shownSakura = nil
local function showSakura(n)
	refs.sakura.Text = Format.short(n, lang(), UiTheme.ShortFrom)
	if shownSakura and n > shownSakura then
		Kit.bump(refs.sakuraPill.box, 1.12)
	end
	shownSakura = n
end

------------------------------------------------------------------ the goal at the bottom
-- The goal shown at the bottom: the mission of the chain (Config/Missions, Services/Meta) or a
-- daily quest. A reward that is ready comes first (the mission's, then a quest's), then the
-- mission in progress, then the first quest not claimed. Returns { id, text, progress, target,
-- done, reward, claim, chain, index, total, locked, help } or nil.
local MISSION_CFGS = { Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg }

local function chainGoal()
	local Data = Core.C.Data
	local meta = Data.m("meta") or {}
	local c = meta.chain
	if type(c) ~= "table" then
		return nil
	end
	local i = MissionLogic.find(Missions.list, c)
	local m = Missions.list[i]
	if not m then
		return nil
	end
	local target = c.t or MissionLogic.target(m, nil)
	local progress = math.min(c.p or 0, target)
	local key, params = MissionLogic.text(m, nil)
	params.n = target
	local yen, sakura = MissionLogic.reward(m, i, Missions)
	local need = MissionLogic.needLevel(m, MISSION_CFGS)
	local level = Data.w("level") or 1
	return {
		id = m.id,
		chain = true,
		index = i,
		total = #Missions.list,
		text = t(key, params),
		progress = progress,
		target = target,
		done = progress >= target,
		locked = (need and level < need) and need or nil,
		help = MissionLogic.help(m),
		reward = "¥" .. Format.short(yen, lang()) .. (sakura > 0 and (" 🌸" .. sakura) or ""),
		claim = function()
			NetDef.event("ClaimMission"):FireServer()
		end,
	}
end

local function questGoal(q)
	local level = Core.C.Data.w("level") or 1
	return {
		id = q.id,
		text = t("quest." .. q.id, { n = q.target }),
		progress = math.min(q.progress, q.target),
		target = q.target,
		done = q.progress >= q.target,
		reward = "¥" .. Format.short(Quests.RewardYenPerLevel * level, lang()) .. " 🌸" .. Quests.RewardSakura,
		claim = function()
			NetDef.event("ClaimQuest"):FireServer(q.id)
		end,
	}
end

function HUD.currentGoal()
	local meta = Core.C.Data.m("meta") or {}
	local chain = chainGoal()
	if chain and chain.done then
		return chain
	end
	local first = nil
	for _, q in ipairs(meta.quests or {}) do
		if not q.claimed then
			if q.progress >= q.target then
				return questGoal(q)
			end
			first = first or q
		end
	end
	if chain then
		return chain
	end
	return first and questGoal(first) or nil
end

local goalDone = false
local lastGoalId = nil
function HUD.refreshGoal()
	local g = HUD.currentGoal()
	-- the tutorial uses the screen while it runs (Controllers/Tutorial), until its last step shows
	-- you the first mission here; building hides it too
	local tut = Core.C.Tutorial
	local tutorial = tut and tut.active and tut.active() and not (tut.showsGoal and tut.showsGoal())
	if not g or tutorial or (Core.C.Build and Core.C.Build.active) then
		refs.goal.Visible = false
		Kit.attention(refs.goal, false)
		return
	end
	refs.goal.Visible = true
	refs.goalFill.Size = UDim2.fromScale(math.clamp(g.progress / math.max(1, g.target), 0, 1), 1)
	if g.chain then
		refs.goalTagText.Text = "📜 " .. t("ui.mission_n", { n = g.index, total = g.total })
		refs.goalTag.BackgroundColor3 = T.navy
	else
		refs.goalTagText.Text = "📅 " .. t("ui.daily_quest")
		refs.goalTag.BackgroundColor3 = T.blue
	end
	if g.id ~= lastGoalId then
		-- a new mission pops in
		if lastGoalId ~= nil then
			Kit.bump(refs.goal, 1.08)
		end
		lastGoalId = g.id
	end
	if g.done then
		refs.goalText.Text = "🎁 " .. t("ui.objective_claim")
		refs.goalCount.Text = g.text
		refs.goal.BackgroundColor3 = Kit.tint("gold", 0.55)
		refs.goalIcon.Text = "🎁"
		refs.goal.Icon.BackgroundColor3 = T.gold
		if not goalDone then
			goalDone = true
			Kit.bump(refs.goal, 1.1)
			sound("gift")
		end
	else
		refs.goalText.Text = g.text
		if g.locked then
			-- the licence, room or helper of the mission needs a higher level first
			refs.goalCount.Text = "🔒 " .. t("ui.level_n", { n = g.locked })
		elseif g.target == 1 and g.help then
			refs.goalCount.Text = "👉 " .. t("ui.mission_go")
		else
			refs.goalCount.Text = Format.number(g.progress, lang()) .. " / " .. Format.number(g.target, lang())
		end
		refs.goal.BackgroundColor3 = T.white
		refs.goalIcon.Text = "🎯"
		refs.goal.Icon.BackgroundColor3 = T.green
		goalDone = false
	end
	Kit.attention(refs.goal, g.done)
	refs.goalRewardText.Text = g.reward
end

------------------------------------------------------------------ gifts, badges
local giftToasted = {}
function HUD.refreshGift()
	local b = refs.cornerButtons and refs.cornerButtons.Gifts
	if not b then
		return
	end
	local screen = Core.C.UI and Core.C.UI.screens.Gifts
	local idx, left = nil, nil
	if screen and screen.nextGift then
		idx, left = screen.nextGift()
	end
	if not idx then
		b.label.Text = t("ui.gifts")
		b.badge(0)
		return
	end
	if left <= 0 then
		b.label.Text = t("ui.gift_ready")
		b.badge(1)
		if not giftToasted[idx] then
			giftToasted[idx] = true
			Core.C.UI.toast("🎁 " .. t("msg.gift_ready"), "success")
			sound("gift")
		end
	else
		b.label.Text = Format.duration(left)
		b.badge(0)
	end
end

-- ingredients the dishes on the menu use that are running out (the dot on the ingredients button)
local function lowIngredients(w)
	local stock = {}
	for _, slots in pairs(w.shelves or {}) do
		for _, s in pairs(slots) do
			if s.g then
				stock[s.g] = (stock[s.g] or 0) + (s.n or 0)
			end
		end
	end
	local low, seen = 0, {}
	for id, m in pairs(w.menu or {}) do
		local r = Recipes.byId[id]
		if r and m.on and w.licenses and w.licenses[r.license] then
			for _, g in ipairs(r.ing) do
				if not seen[g] then
					seen[g] = true
					if (stock[g] or 0) <= GameConfig.LowStock then
						low += 1
					end
				end
			end
		end
	end
	return low
end

-- the red dots: what can be bought now, gifts waiting, a rebirth that is ready
local lastShop = 0
function HUD.refreshBadges()
	local Data = Core.C.Data
	if not refs.buttons or not Data.ready then
		return
	end
	local can = Data.canBuild() and (Data.world or Data.me)
	if can then
		local rating = Data.plotAttr("Rating") or 3
		local w = Data.restaurant()
		local _, tabs = ShopLogic.buyable(w, SHOP_CFG, rating)
		local shop = tabs.upgrades + tabs.rooms + tabs.reno
		if shop > lastShop then
			Kit.bump(refs.buttons.Shop.button, 1.12)
		end
		lastShop = shop
		refs.buttons.Shop.badge(shop)
		refs.buttons.Recipes.badge(tabs.recipes)
		refs.buttons.Staff.badge(tabs.staff)
		refs.buttons.Supplier.badge(lowIngredients(w))
	else
		for _, id in ipairs({ "Shop", "Recipes", "Staff", "Supplier" }) do
			refs.buttons[id].badge(0)
		end
	end
	local franchise = Core.C.UI.screens.Franchise
	refs.buttons.Franchise.badge((franchise and franchise.ready and franchise.ready()) and 1 or 0)
	local daily = Core.C.UI.screens.Daily
	refs.cornerButtons.Daily.badge((daily and daily.claimable and daily.claimable()) and 1 or 0)
	local premium = Core.C.UI.screens.Premium
	refs.cornerButtons.Premium.badge((premium and premium.giftReady and premium.giftReady()) and 1 or 0)
end

-- the tutorial dims the buttons while you work in the world (Controllers/Tutorial), so the thing
-- to do stands out: a dark veil over each button (they still work), the red dots stay bright
local veiled = false
local function veilButton(btn, on)
	local v = btn:FindFirstChild("Veil")
	if not v then
		if not on then
			return
		end
		local corner = btn:FindFirstChildOfClass("UICorner")
		v = Kit.new("Frame", { Name = "Veil", BackgroundColor3 = T.navy, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = btn }, {
			Kit.new("UICorner", { CornerRadius = corner and corner.CornerRadius or UDim.new(0, 18) }),
		})
	end
	local corner = btn:FindFirstChildOfClass("UICorner")
	local vc = v:FindFirstChildOfClass("UICorner")
	if corner and vc then
		vc.CornerRadius = corner.CornerRadius
	end
	TweenService:Create(v, TweenInfo.new(0.25), { BackgroundTransparency = on and 0.5 or 1 }):Play()
end

function HUD.veil(on)
	on = on == true
	if on == veiled or not refs.buttons then
		return
	end
	veiled = on
	for _, b in pairs(refs.buttons) do
		veilButton(b.button, on)
	end
	for _, b in pairs(refs.cornerButtons or {}) do
		veilButton(b.button, on)
	end
end

------------------------------------------------------------------ hands, clock, restaurant
-- where the left column ends and the space under the clock begins (the recipe guide opens there)
function HUD.contentTopLeft()
	local l = L()
	local phone = Kit.profile == "phone"
	local x = (phone and 8 or 12) + l.side + 10
	local y = (phone and 4 or 6) + l.money + (phone and 10 or 14) + l.info + 8
	return x, y
end

-- what you hold sits above the bar at the bottom: the goal, or the tutorial card while it runs
function HUD.placeHands()
	local l = L()
	local tut = Core.C.Tutorial
	local bottom = l.goalH
	if tut and tut.active and tut.active() and tut.height then
		bottom = math.max(bottom, tut.height())
	end
	refs.hands.Position = UDim2.new(l.goalX, 0, 1, -(bottom + 22))
end

function HUD.refreshHands()
	local kind = player:GetAttribute("HandsKind") or ""
	local raw = player:GetAttribute("Hands") or "[]"
	local ok, list = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or kind == "" or #list == 0 then
		refs.hands.Visible = false
		return
	end
	local parts = {}
	for _, id in ipairs(list) do
		if kind == "dish" then
			table.insert(parts, (Recipes.byId[id] and Recipes.byId[id].icon or "🍽️") .. " " .. t("rec." .. id))
		elseif kind == "dirty" then
			table.insert(parts, "🧽")
		else
			local ing = Ingredients.byId[id]
			table.insert(parts, (ing and ing.icon or "📦") .. (kind == "box" and (" " .. t("ui.box_of", { name = "ing." .. id })) or ""))
		end
	end
	refs.handsLabel.Text = t("ui.holding") .. " " .. table.concat(parts, "  ")
	HUD.placeHands()
	refs.hands.Visible = not (Core.C.Build and Core.C.Build.active)
end

local lastDay = nil
local building = false

-- ✨ points / next tier · tier name · tips and patience it gives (decorations raise it)
local function ambienceText()
	local points = math.floor(Core.C.Data.plotAttr("Ambience") or 0)
	local idx, tier = Ambience.tier(points)
	local nextTier = Ambience.Tiers[idx + 2]
	local text = "✨ " .. t("ui.ambience") .. " " .. points .. (nextTier and (" / " .. nextTier.min) or "") .. "  ·  " .. t("amb.tier" .. idx)
	if tier and tier.tip > 0 then
		text ..= "  ·  💰+" .. math.floor(tier.tip * 100 + 0.5) .. "%  ⏳+" .. math.floor(tier.patience * 100 + 0.5) .. "%"
	end
	return text
end

local function clockText(state, hours)
	if building then
		return ambienceText()
	end
	local closed = Core.C.Data.plotAttr("Open") == false
	local text = (state.night and "🌙 " or "🕒 ") .. Format.clock(hours) .. "  ·  " .. t("ui.day_n", { n = state.day or 1 })
	if refs.placeText and refs.placeText ~= "" then
		text ..= "  ·  " .. refs.placeText
	end
	if closed then
		text ..= "  ·  🔴 " .. t("ui.closed")
	end
	return text
end

function HUD.day(state)
	lastDay = state or lastDay or {}
	state = lastDay
	refs.clock.Text = clockText(state, game:GetService("Lighting").ClockTime)
end

-- the restaurant the player stands in: own (rating and likes) or someone else's (like, go home)
local function placeHere()
	local rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return rootPart and Core.C.Data.plotAt(rootPart.Position) or nil
end

function HUD.refreshInfo()
	local Data = Core.C.Data
	local here = placeHere()
	local folder = here and Data.plotFolder(here.id)
	local likes = folder and folder:GetAttribute("Likes") or 0
	local rating = (folder and folder:GetAttribute("Rating")) or Data.plotAttr("Rating") or 3
	local visiting = here ~= nil and here.ownerId ~= 0 and here.ownerId ~= player.UserId
	local text = "★ " .. Format.decimal(rating, 1, lang()) .. "  ❤️ " .. likes
	if visiting then
		text = "🏮 " .. (here.ownerName or "") .. "  ★ " .. Format.decimal(rating, 1, lang())
	end
	-- friends working together: the restaurant earns more (Plots, GameConfig.Coop)
	local coop = folder and folder:GetAttribute("CoopBonus") or 0
	if coop > 0 then
		text ..= "  🤝 +" .. math.floor(coop * 100 + 0.5) .. "%"
	end
	refs.placeText = text
	refs.visit.Visible = visiting
	refs.like.Text = "❤️ " .. t("ui.like") .. "  " .. likes
	-- dishes: only when there is washing to do (or few clean ones are left)
	local d = Data.w("dishes")
	local pile = Data.plotAttr("SinkPile") or 0
	local showDishes = not visiting and d ~= nil and (pile > 0 or d.clean < d.total)
	refs.dishes.Visible = showDishes and not (Core.C.Build and Core.C.Build.active)
	local below = refs.belowCorner or 88
	if showDishes then
		refs.dishesLabel.Text = "🍽️ " .. d.clean .. "/" .. d.total .. (pile > 0 and ("   🧽 " .. pile) or "")
		refs.dishes.BackgroundColor3 = (d.clean <= math.max(2, d.total * 0.2)) and T.gold or T.card
		below += 40
	end
	refs.tickets.Position = UDim2.new(1, -10, 0, below)
	HUD.day()
end

------------------------------------------------------------------ boosts
-- the chips of the boosts that run in the restaurant you work in
function HUD.refreshBoosts()
	local Data = Core.C.Data
	if not refs.boosts or not Data.ready then
		return
	end
	local boosts = Data.w("boosts") or {}
	local now = workspace:GetServerTimeNow()
	local any = false
	for id, c in pairs(refs.boostChips) do
		local text = nil
		if id == "rare" then
			local n = Data.w("rareLeft") or 0
			if n > 0 then
				text = c.def.icon .. " " .. n
			end
		else
			local left = (boosts[id] or 0) - now
			if left > 0 then
				text = c.def.icon .. "  " .. Format.duration(left)
			end
		end
		c.chip.Visible = text ~= nil
		if text then
			c.label.Text = text
			any = true
		end
	end
	refs.boosts.Visible = any and not (Core.C.Build and Core.C.Build.active)
end

------------------------------------------------------------------ orders
-- patience (0..1) of the customer who ordered, read from their model
local function patienceOf(customerUid)
	for _, m in ipairs(CollectionService:GetTagged("Interactable")) do
		if m:GetAttribute("Uid") == customerUid then
			return m:GetAttribute("Patience") or 1
		end
	end
	return nil
end

-- Order tickets (right): big dish icon and name, what goes into it, and the customer's patience
-- as a coloured bar. The oldest order is the one to cook now (gold edge). Tap one for the guide.
function HUD.refreshTickets()
	local holder = refs.tickets
	if not holder then
		return
	end
	Kit.clear(holder)
	local l = L()
	local guide = Core.C.UI.screens.Guide
	local selected = guide and guide.recipe
	local tickets = Core.C.Data.tickets or {}
	for i, tk in ipairs(tickets) do
		if i > l.tickets then
			local more = pill({ Size = UDim2.fromOffset(84, 30), LayoutOrder = i, Parent = holder })
			Kit.label("+" .. (#tickets - l.tickets), { Parent = more, Size = UDim2.fromScale(1, 1), TextSize = 16, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center })
			break
		end
		local r = Recipes.byId[tk.recipe]
		local p = patienceOf(tk.customer) or 1
		local barColor = p > 0.5 and T.green or (p > 0.25 and T.gold or T.red)
		local first = i == 1
		local edge = selected == tk.recipe and T.orange or (first and T.gold or (p <= 0.25 and T.red or T.navy))
		-- a timed event on the order (Services/TimedEvents): a red badge with the seconds left for
		-- an urgent one (it is first on the bar), a gold one for a VIP guest
		local badge, badgeColor = nil, nil
		if tk.event == "urgent" then
			local left = math.max(0, math.ceil((tk.ends or 0) - workspace:GetServerTimeNow()))
			badge, badgeColor = t("ui.ticket_urgent", { x = GameConfig.TimedEvents.Urgent.Pay, n = left }), T.red
			edge = T.red
		elseif tk.event == "vip" then
			badge, badgeColor = t("ui.ticket_vip", { x = GameConfig.TimedEvents.Vip.Pay }), T.gold
			edge = selected == tk.recipe and T.orange or T.gold
		end
		local strong = first or selected == tk.recipe or badge ~= nil
		local card = Kit.new("TextButton", { Name = "Ticket", Text = "", Size = UDim2.fromOffset(l.ticketW, l.ticketH), BackgroundColor3 = T.card, LayoutOrder = i, AutoButtonColor = true, Parent = holder }, {
			Kit.corner(14), Kit.stroke(edge, strong and 3.5 or 2.5, (strong or p <= 0.25) and 0 or 0.3),
		})
		Kit.label((r and r.icon or "🍽️"), { Parent = card, Size = UDim2.fromOffset(l.ticketH - 18, l.ticketH - 18), Position = UDim2.fromOffset(8, 5), TextScaled = true })
		Kit.label(t("rec." .. tk.recipe), { Parent = card, Position = UDim2.fromOffset(l.ticketH - 4, 4), Size = UDim2.new(1, -(l.ticketH + (badge and 78 or 22)), 0, 22), TextSize = 17, FontFace = T.title, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		if badge then
			local pillBadge = Kit.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 5), Size = UDim2.fromOffset(70, 20), BackgroundColor3 = badgeColor, Parent = card }, { Kit.corner(10) })
			Kit.label(badge, { Parent = pillBadge, Size = UDim2.fromScale(1, 1), TextSize = 13, FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
		else
			Kit.label("#" .. i, { Parent = card, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5), Size = UDim2.fromOffset(26, 18), TextSize = 13, FontFace = T.title, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false })
		end
		-- what goes into it: ingredients, plus broth / rice
		local need = {}
		for _, g in ipairs(r and r.ing or {}) do
			local ing = Ingredients.byId[g]
			table.insert(need, ing and ing.icon or "?")
		end
		if r and r.broth then
			table.insert(need, "🥣")
		end
		if r and r.rice then
			table.insert(need, "🍚")
		end
		Kit.label(table.concat(need, " ") .. (tk.claimed and "   👨‍🍳" or ""), { Parent = card, Position = UDim2.fromOffset(l.ticketH - 4, 26), Size = UDim2.new(1, -(l.ticketH + 2), 0, 18), TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		local bar = Kit.new("Frame", { Position = UDim2.new(0, 10, 1, -12), Size = UDim2.new(1, -20, 0, 7), BackgroundColor3 = T.paperDark, Parent = card }, { Kit.corner(4) })
		Kit.new("Frame", { Size = UDim2.fromScale(math.clamp(p, 0, 1), 1), BackgroundColor3 = barColor, Parent = bar }, { Kit.corner(4) })
		Kit.press(card)
		card.MouseButton1Click:Connect(function()
			if Core.C.UI.screens.Guide then
				Core.C.UI.screens.Guide.show(tk.recipe)
			else
				Core.C.Interaction.highlightRecipe(tk.recipe)
			end
			HUD.refreshTickets()
		end)
	end
	holder.Visible = not (Core.C.Build and Core.C.Build.active)
end

------------------------------------------------------------------ refresh
function HUD.refresh()
	local Data = Core.C.Data
	if not Data.ready then
		return
	end
	showYen(Data.wallet())
	showSakura(Data.m("sakura") or 0)
	local level = Data.w("level") or 1
	local xp = Data.w("xp") or 0
	local need = Formulas.xpForLevel(level)
	refs.level.Text = tostring(level)
	refs.xpText.Text = Format.short(xp, lang()) .. " / " .. Format.short(need, lang()) .. " XP"
	refs.xpFill.Size = UDim2.fromScale(math.clamp(xp / need, 0, 1), 1)
	local can = Data.canBuild()
	for _, b in pairs(refs.buttons) do
		b.label.Text = t(b.def.key)
		-- helpers in someone else's restaurant cannot buy: the buttons are grey there
		b.button.BackgroundColor3 = (b.def.build and not can) and T.locked or Kit.accent(b.def.color)
	end
	for id, b in pairs(refs.cornerButtons) do
		if id ~= "Gifts" then
			b.label.Text = t(b.def.key)
		end
	end
	HUD.refreshBadges()
	-- texts made before the language was known
	refs.home.Text = "🏠 " .. t("ui.home")
	refs.drop.Text = "⬇ " .. t("ui.drop") .. (keyboard() and " [G]" or "")
	HUD.refreshHands()
	HUD.refreshInfo()
	HUD.refreshGift()
	HUD.refreshGoal()
end

-- While building, the side buttons, the orders and the bottom bar step aside for the catalog
function HUD.setBuilding(on)
	if not HUD.frame then
		return
	end
	refs.dock.Visible = not on
	refs.corner.Visible = not on
	refs.tickets.Visible = not on
	refs.dishes.Visible = false
	-- while decorating, the pill under the money shows the ambience and what it gives
	refs.day.Visible = true
	building = on
	HUD.day()
	if on then
		refs.hands.Visible = false
		refs.goal.Visible = false
	else
		HUD.refreshHands()
		HUD.refreshInfo()
		HUD.refreshGoal()
	end
end

function HUD.open() end
function HUD.close() end

return HUD
