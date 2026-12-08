--!nonstrict
-- The big cards of the windows where the restaurant spends yen (Screens/Shop, Screens/Menu for
-- the recipes, Screens/Staff): what a thing is, what it does and one clear button:
--   green with the price      tap to buy
--   price in red              not enough yen yet (the card says how much is missing)
--   grey with a lock          something comes first (a level, a recipe, a room...)
--   a tick / MAX              already yours
-- Things to buy now come first, cheapest first (Logic/Shop). Purchases go to the server, which
-- checks everything again (Services/Progression, Services/Staff).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Color = require(Shared.Util.Color)
local ShopLogic = require(Shared.Logic.Shop)
local Kit = require(script.Parent.Kit)
local Thumbs = require(script.Parent.Thumbs)
local Core = require(script.Parent.Parent.Core)

local Cards = {}
local t = Locale.t
local T = Kit.Theme

-- the card of the last purchase sent: it springs when the purchase lands
local lastBought = nil

function Cards.size()
	if Kit.profile == "phone" then
		return 172, 226
	end
	return 192, 240
end

-- what an upgrade does now and at the next level, as a change you can read at a glance:
-- "+8%" more speed or customers, "-10%" time or price, "2 h at 10%" while away...
local function pct(x)
	return math.floor(x * 100 + 0.5)
end

function Cards.effectText(u, value, lvl)
	if value == nil then
		return ""
	end
	if u.effect == "walk" or u.effect == "shelf" then
		return "+" .. pct(value - 1) .. "%"
	elseif u.effect == "step" then
		local p = pct(1 - value)
		return p == 0 and "0%" or ("-" .. p .. "%")
	elseif u.effect == "popularity" then
		return "+" .. pct(value) .. "%"
	elseif u.effect == "discount" then
		local p = pct(value)
		return p == 0 and "0%" or ("-" .. p .. "%")
	elseif u.effect == "cart" then
		return value .. " 📦"
	elseif u.effect == "tray" then
		return value .. " 🍜"
	elseif u.effect == "ambience" then
		return "+" .. value .. " ✨"
	elseif u.effect == "delivery" then
		return value .. "s"
	elseif u.effect == "offline" then
		return t("ui.offline_rule", { h = value, pct = pct(u.pct[lvl + 1] or 0) })
	elseif u.effect == "autorestock" then
		return value > 0 and "✓" or "—"
	end
	return tostring(value)
end

function Cards.needText(need)
	if not need then
		return ""
	end
	if need.kind == "level" then
		return t("ui.req_level", { level = need.level })
	elseif need.kind == "license" then
		return t("lic." .. need.id)
	elseif need.kind == "zone" then
		return t("zone." .. need.id)
	elseif need.kind == "staff" then
		return t("staff." .. need.id)
	elseif need.kind == "rating" then
		return "★ " .. need.rating
	elseif need.kind == "slots" then
		return t("ui.need_slots")
	elseif need.kind == "manager" then
		return t("ui.need_manager")
	end
	return ""
end

-- "Lv. 2/5" in the corner of an upgrade card
function Cards.pips(level, max)
	return t("ui.level_short", { level = level, max = max })
end

function Cards.wiggle(frame)
	Kit.tween(frame, 0.05, { Rotation = 3 })
	task.delay(0.05, function()
		Kit.tween(frame, 0.08, { Rotation = -3 })
		task.delay(0.08, function()
			Kit.tween(frame, 0.08, { Rotation = 0 })
		end)
	end)
end

local function refuse(c, text)
	Core.C.UI.toast(text, "warning")
	Cards.wiggle(c)
	if Core.C.Audio then
		Core.C.Audio.play("error")
	end
end

-- A card: o = { key, progress, icon, thumb, tint, title, sub, corner (level pips...), st, onBuy };
-- accent: the window's colour (the round tile behind the icon is a pale wash of it)
function Cards.card(parent, order, o, accent)
	local cw, ch = Cards.size()
	local st = o.st
	if o.progress == nil then
		o.progress = st.state
	end
	local done = st.state == "owned" or st.state == "max" or st.state == "active"
	local locked = st.state == "locked"
	local c = Kit.card({ Name = o.name or "Card", Size = UDim2.fromOffset(cw, ch), LayoutOrder = order, Parent = parent, BackgroundColor3 = done and Color.hex("#F4F2EE") or T.card })
	local stroke = c:FindFirstChildOfClass("UIStroke")
	if stroke and st.state == "buy" then
		-- something you can buy now: a thick green edge
		stroke.Color = T.green
		stroke.Thickness = 3
		stroke.Transparency = 0
	end
	-- big icon on a round tile
	local tileColour = o.tint and Color.hex(o.tint) or Kit.tint(accent or "gold", 0.7)
	local tile = Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = tileColour, Parent = c }, { Kit.corner(33), Kit.stroke(T.navy, 2, 0.6) })
	local emoji = Kit.label(o.icon or "🎁", { Parent = tile, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = locked and 0.45 or 0 })
	if o.thumb then
		-- the real dish (or object) in 3D on the round tile
		Thumbs.later(tile, o.thumb[1], o.thumb[2], { Size = UDim2.new(1, 6, 1, 6), Position = UDim2.fromOffset(-3, -3), transparency = locked and 0.45 or 0, zoom = 0.85 }, emoji)
	end
	if locked then
		Kit.label("🔒", { Parent = tile, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 6, 1, 4), Size = UDim2.fromOffset(28, 28), TextScaled = true })
	end
	if o.corner and o.corner ~= "" then
		local tag = Kit.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.navy, Parent = c }, { Kit.corner(11), Kit.padding(8, 0) })
		Kit.label(o.corner, { Parent = tag, Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, TextSize = 13, FontFace = T.title, TextColor3 = T.white, TextWrapped = false })
	end
	-- the name in the round font, a little smaller when it is long so it stays on one line
	local name = Kit.label(o.title or "", { Parent = c, Position = UDim2.fromOffset(6, 78), Size = UDim2.new(1, -12, 0, 22), TextScaled = true, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	Kit.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 11, Parent = name })
	Kit.label(o.sub or "", { Parent = c, Position = UDim2.fromOffset(8, 102), Size = UDim2.new(1, -16, 0, ch - 102 - 74), TextSize = 14, TextColor3 = T.muted, FontFace = T.bold, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd })
	-- one clear action at the bottom
	local L = Locale.get()
	local note = Kit.label("", { Parent = c, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -54), Size = UDim2.new(1, -12, 0, 18), TextSize = 14, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	local canBuy = Core.C.Data.canBuild()
	local text, style = "", "green"
	if st.state == "owned" then
		text, style = "✅ " .. t("ui.owned"), "plain"
	elseif st.state == "max" then
		text, style = "✅ MAX", "plain"
	elseif st.state == "active" then
		text, style = "📣 " .. t("ui.active"), "plain"
	elseif locked then
		text, style = "🔒 " .. Cards.needText(st.need), "secondary"
	elseif st.state == "poor" then
		text, style = Format.yen(st.price, L), "plain"
		note.Text = t("ui.missing", { yen = Format.yen(st.missing, L) })
		note.TextColor3 = T.red
	else
		text, style = Format.yen(st.price, L), canBuy and "green" or "plain"
	end
	local btn = Kit.button(text, {
		parent = c, size = UDim2.new(1, -16, 0, 44), position = UDim2.new(0, 8, 1, -50), style = style, textSize = 19, radius = 12,
		onClick = function()
			if done then
				return
			end
			if not canBuy then
				Core.C.UI.toast(t("ui.only_owner"), "warning")
				Cards.wiggle(c)
				return
			end
			if locked then
				return refuse(c, "🔒 " .. Cards.needText(st.need))
			end
			if st.state == "poor" then
				return refuse(c, t("ui.missing", { yen = Format.yen(st.missing, L) }))
			end
			lastBought = { key = o.key, progress = o.progress }
			Kit.bump(c, 1.06)
			if Core.C.Audio then
				Core.C.Audio.play("coin")
			end
			o.onBuy()
		end,
	})
	btn.Name = "Buy"
	if locked then
		btn.TextColor3 = T.muted
	end
	if st.state == "poor" then
		btn.TextColor3 = T.red
	elseif done then
		btn.TextColor3 = Color.hex("#1FA463")
		btn.AutoButtonColor = false
	end
	if lastBought and lastBought.key == o.key and lastBought.progress ~= o.progress then
		-- the purchase landed: the card springs once, with sparkles
		lastBought = nil
		Kit.popIn(c, 0.8)
		if Core.C.Effects and Core.C.Effects.sparkleGui then
			Core.C.Effects.sparkleGui(c)
		end
		if Core.C.Audio then
			Core.C.Audio.play("sparkle")
		end
	end
	return c
end

-- a titled block of cards (a section of a tab)
function Cards.section(scroll, order, title)
	local cw, ch = Cards.size()
	if title then
		Kit.title(title, { Parent = scroll, Size = UDim2.new(1, -8, 0, 30), TextSize = 21, LayoutOrder = order })
	end
	local layout = Kit.grid(cw, ch, 10)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local grid = Kit.new("Frame", { Name = "Cards", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order + 1, Parent = scroll }, { layout })
	return grid
end

function Cards.fill(grid, entries, accent)
	ShopLogic.sort(entries)
	for i, e in ipairs(entries) do
		Cards.card(grid, i, e, accent)
	end
end

-- the yen to spend, in the title bar of a window (on phones the window covers the wallet)
function Cards.money(win)
	local header = win.header
	local money = header:FindFirstChild("Money")
	if not money then
		money = Kit.new("Frame", { Name = "Money", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.white, Parent = header }, { Kit.corner(19), Kit.padding(14, 0), Kit.stroke(T.navy, 3) })
		Kit.label("", { Name = "Amount", Parent = money, Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, TextSize = 22, FontFace = T.title, TextColor3 = T.navy, TextWrapped = false })
	end
	money:FindFirstChild("Amount").Text = "🪙 " .. Format.yen(Core.C.Data.wallet(), Locale.get())
	-- clear of the close button (inside the bar on a phone, half out of it elsewhere)
	money.Position = UDim2.new(1, Kit.profile == "phone" and -62 or -44, 0.5, 0)
	return money
end

-- the tab row of a window, with red dots counting what can be bought in each tab
-- (counts: Logic/Shop.buyable); returns the y where the content goes
function Cards.tabs(content, tabs, current, onSelect, accent, counts)
	local phone = Kit.profile == "phone"
	local list = {}
	for _, tb in ipairs(tabs) do
		table.insert(list, { id = tb.id, label = tb.icon .. " " .. t(tb.key), width = tb.width or (phone and 180 or 200), textSize = phone and 16 or 17 })
	end
	local _, _, badges = Kit.tabs(content, list, onSelect, current, 46, accent)
	if counts and Core.C.Data.canBuild() then
		for id, set in pairs(badges) do
			set(counts[id] or 0)
		end
	end
	local top = 54
	if not Core.C.Data.canBuild() then
		Kit.label("🔒 " .. t("ui.only_owner"), { Parent = content, Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 0, 24), TextSize = 15, FontFace = T.title, TextColor3 = T.red })
		top = 78
	end
	return top
end

return Cards
