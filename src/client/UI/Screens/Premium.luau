--!nonstrict
-- The 💎 window (💎 in the HUD, a tap on the yen or sakura counters, the boost chips): what Robux
-- buy (Config/Monetization) and what is free, in five tabs of big cards like the shop's:
--   🎟️ Passes  game passes, bought once and kept forever (the ones you have say so)
--   ⚡ Boosts  ×2 yen for 15 minutes, a crate of rare ingredients, rush hour and the golden sign,
--             with the time still left
--   💰 Coins   packs of yen (bigger at higher levels) and of sakura tokens
--   🎨 Style   bowls, sign looks and themes for your own restaurant, bought with sakura tokens
--              (Config/Cosmetics)
--   🎁 Free    the daily calendar, the game's Roblox group, codes and the gifts for playing
-- Nothing here is needed to play: whoever does not pay can do everything, whoever pays goes faster
-- or looks better. Robux prices come from Roblox (GetProductInfoAsync), once per session. A pass or
-- product with id 0 is not on sale yet: hidden in the live game; in Studio its button tries it for
-- free (the Dev window's command, which the server allows only in Studio). The server checks
-- everything (Services/Monetization, Services/Cosmetics, Services/Rewards).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local GroupService = game:GetService("GroupService")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Color = require(Shared.Util.Color)
local Formulas = require(Shared.Logic.Formulas)
local Monetization = require(Shared.Config.Monetization)
local Cosmetics = require(Shared.Config.Cosmetics)
local RewardsCfg = require(Shared.Config.Rewards)
local DailyRewards = require(Shared.Config.DailyRewards)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Cards = require(script.Parent.Parent.Cards)
local Thumbs = require(script.Parent.Parent.Thumbs)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme
local player = Players.LocalPlayer
local ACCENT = "purple"
local STUDIO = RunService:IsStudio()

local TABS = {
	{ id = "pass", icon = "🎟️", key = "ui.prem_tab_pass" },
	{ id = "boost", icon = "⚡", key = "ui.prem_tab_boost" },
	{ id = "coins", icon = "💰", key = "ui.prem_tab_coins" },
	{ id = "style", icon = "🎨", key = "ui.prem_tab_style" },
	{ id = "free", icon = "🎁", key = "ui.prem_tab_free" },
}
-- the round tile behind an icon, and the real model for the ones that have one (UI/Thumbs)
local TINT = {
	gp_double_yen = "#FFF1C9", gp_auto_cook = "#DDEBFF", gp_vip = "#FFE7A8", gp_fast_kitchen = "#FFF0D6",
	gp_big_tray = "#FFE3D6", gp_express = "#DFF5E6", gp_extra_staff = "#DDEBFF", gp_starter = "#FFE0EC",
	dp_boost_x2 = "#FFF1C9", dp_rare = "#F1E4FF", dp_rush_hour = "#FFE3D6", dp_golden_sign = "#FFF1C9",
	theme_none = "#F4EBDD", theme_winter = "#DDF1FF", theme_festival = "#FFE3D6", theme_night = "#E6DEFF",
	gold = "#FFF1C9", sakura = "#FFE0EC", rainbow = "#E9F6FF",
}
local THUMB = { gp_vip = { "item", "maneki_gold" }, gp_starter = { "item", "maneki_neko" }, dp_rare = { "rare", "rainbow" } }

local tab = "pass"
local screen
local timers = {} -- { label, ends } of the boosts shown with their time left

------------------------------------------------------------------ helpers
-- Robux price of a pass or product from Roblox: a number, nil while it is asked, -1 when Roblox
-- does not answer (an unpublished place in Studio)
local prices = {}
local function robux(kind, assetId)
	local key = kind .. ":" .. assetId
	if prices[key] == nil then
		prices[key] = false
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(assetId, kind == "gamepass" and Enum.InfoType.GamePass or Enum.InfoType.Product)
			end)
			prices[key] = (ok and type(info) == "table" and type(info.PriceInRobux) == "number") and info.PriceInRobux or -1
			if screen and screen.visible() then
				screen.refresh()
			end
		end)
	end
	return prices[key] or nil
end

local function robuxText(price)
	if price == nil then
		return "R$ …"
	elseif price < 0 then
		return "R$"
	end
	return "R$ " .. Format.number(price, Locale.get())
end

local function ownsPass(id)
	for p in string.gmatch(player:GetAttribute("Passes") or "", "[^,]+") do
		if p == id then
			return true
		end
	end
	return false
end

local function sound(name)
	if Core.C.Audio then
		Core.C.Audio.play(name)
	end
end

-- seconds left of a boost of the restaurant you work in (0 when it is over)
local function boostLeft(name)
	local b = Core.C.Data.w("boosts") or {}
	return math.max(0, (b[name] or 0) - workspace:GetServerTimeNow())
end

-- the gift of the game's group: "soon" (no group yet), "join", "claim" or "done"
local function groupState()
	local me = Core.C.Data.me or {}
	if RewardsCfg.Group.Id == 0 then
		return "soon"
	end
	if me.meta and me.meta.groupGift then
		return "done"
	end
	return player:GetAttribute("InGroup") == true and "claim" or "join"
end

local function dailyReady()
	local daily = Core.C.UI and Core.C.UI.screens and Core.C.UI.screens.Daily
	return daily ~= nil and daily.claimable ~= nil and daily.claimable()
end

-- gifts waiting in the 🎁 Free tab (the red dots on the tab and on 💎 in the HUD)
local function freeCount()
	local n = 0
	if dailyReady() then
		n += 1
	end
	if groupState() == "claim" then
		n += 1
	end
	return n
end

-- A big card like the shop's (UI/Cards). o = { name, icon, thumb, tint, title, sub, corner,
-- cornerColor, note, noteColor, button, style, buttonColor, done, disabled, glow, onClick(card) }
local function card(parent, order, o)
	local cw, ch = Cards.size()
	local c = Kit.card({ Name = o.name or "Card", Size = UDim2.fromOffset(cw, ch), LayoutOrder = order, Parent = parent, BackgroundColor3 = o.done and Color.hex("#F4F2EE") or T.card })
	local stroke = c:FindFirstChildOfClass("UIStroke")
	if stroke and o.glow then
		stroke.Color = o.glow
		stroke.Thickness = 3
		stroke.Transparency = 0
	end
	local tile = Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = o.tint and Color.hex(o.tint) or Kit.tint(ACCENT, 0.7), Parent = c }, { Kit.corner(33), Kit.stroke(T.navy, 2, 0.6) })
	local emoji = Kit.label(o.icon or "💎", { Parent = tile, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	if o.thumb then
		Thumbs.later(tile, o.thumb[1], o.thumb[2], { Size = UDim2.new(1, 6, 1, 6), Position = UDim2.fromOffset(-3, -3), zoom = 0.85 }, emoji)
	end
	if o.corner then
		local tag = Kit.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = o.cornerColor or T.navy, Parent = c }, { Kit.corner(11), Kit.padding(8, 0) })
		Kit.label(o.corner, { Parent = tag, Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, TextSize = 13, FontFace = T.title, TextColor3 = T.white, TextWrapped = false })
	end
	local name = Kit.label(o.title or "", { Parent = c, Position = UDim2.fromOffset(6, 78), Size = UDim2.new(1, -12, 0, 22), TextScaled = true, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	Kit.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 11, Parent = name })
	Kit.label(o.sub or "", { Parent = c, Position = UDim2.fromOffset(8, 102), Size = UDim2.new(1, -16, 0, ch - 102 - 74), TextSize = 14, TextColor3 = T.muted, FontFace = T.bold, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd })
	local note = Kit.label(o.note or "", { Name = "Note", Parent = c, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -54), Size = UDim2.new(1, -12, 0, 18), TextSize = 14, FontFace = T.title, TextColor3 = o.noteColor or T.green, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	local btn = Kit.button(o.button or "", {
		parent = c, size = UDim2.new(1, -16, 0, 44), position = UDim2.new(0, 8, 1, -50), style = o.style or "green", textSize = 19, radius = 12, disabled = o.disabled,
		onClick = function()
			if o.done or not o.onClick then
				return
			end
			Kit.bump(c, 1.06)
			o.onClick(c)
		end,
	})
	btn.Name = "Buy"
	if o.done then
		btn.TextColor3 = Color.hex("#1FA463")
		btn.AutoButtonColor = false
	elseif o.buttonColor then
		btn.TextColor3 = o.buttonColor
	end
	return c, note
end

-- a line of explanation at the top of a tab
local function hint(scroll, order, text)
	Kit.label(text, { Parent = scroll, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, TextSize = 15, TextColor3 = T.muted, FontFace = T.bold, TextXAlignment = Enum.TextXAlignment.Center })
end

-- a Robux card's button: the price; without an id yet, nothing in the live game (false: no card)
-- and, in Studio, a free try (the Dev window's command, allowed by the server only there)
local function robuxButton(o, kind, id, assetId)
	if assetId == 0 then
		if not STUDIO then
			return false
		end
		o.button, o.style = t("ui.prem_try"), "dark"
		o.onClick = function()
			sound("ui")
			NetDef.event("Dev"):FireServer("buy", id)
		end
		return true
	end
	o.button, o.style = robuxText(robux(kind, assetId)), "gold"
	o.onClick = function()
		sound("ui")
		NetDef.event("BuyWithRobux"):FireServer(kind, id)
	end
	return true
end

-- the yen and sakura tokens to spend, in the title bar
local function wallet(win)
	local header = win.header
	local pill = header:FindFirstChild("Tokens")
	if not pill then
		pill = Kit.new("Frame", { Name = "Tokens", AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.white, Parent = header }, { Kit.corner(19), Kit.padding(14, 0), Kit.stroke(T.navy, 3) })
		Kit.label("", { Name = "Amount", Parent = pill, Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, TextSize = 22, FontFace = T.title, TextColor3 = T.navy, TextWrapped = false })
	end
	local L = Locale.get()
	pill:FindFirstChild("Amount").Text = "🪙 " .. Format.yen(Core.C.Data.wallet(), L) .. "   " .. Format.sakura(Core.C.Data.m("sakura") or 0, L)
	pill.Position = UDim2.new(1, Kit.profile == "phone" and -62 or -44, 0.5, 0)
end

------------------------------------------------------------------ the tabs
local BUILD = {}

function BUILD.pass(scroll)
	hint(scroll, 1, t("ui.prem_pass_hint"))
	local grid = Cards.section(scroll, 2, nil)
	for i, gp in ipairs(Monetization.GamePasses) do
		local e = gp.effect
		local o = { name = gp.id, icon = gp.icon, thumb = THUMB[gp.id], tint = TINT[gp.id], title = t("gp." .. gp.id), sub = t("gpdesc." .. gp.id) }
		if e.yenMult then
			o.corner = e.yenMult >= 2 and ("×" .. e.yenMult .. " 💴") or ("+" .. math.floor((e.yenMult - 1) * 100 + 0.5) .. "% 💴")
			o.cornerColor = T.gold
		elseif e.stepMult then
			o.corner = "-" .. math.floor((1 - e.stepMult) * 100 + 0.5) .. "% ⏱"
			o.cornerColor = T.orange
		end
		local show = true
		if ownsPass(gp.id) then
			o.done, o.button, o.style = true, "✅ " .. t("ui.owned"), "plain"
		else
			show = robuxButton(o, "gamepass", gp.id, gp.assetId)
		end
		if show then
			card(grid, i, o)
		end
	end
end

function BUILD.boost(scroll)
	hint(scroll, 1, t("ui.prem_boost_hint"))
	local grid = Cards.section(scroll, 2, nil)
	local rareLeft = Core.C.Data.w("rareLeft") or 0
	for i, p in ipairs(Monetization.Products) do
		if p.group == "boost" then
			local e = p.effect
			local o = { name = p.id, icon = p.icon, thumb = THUMB[p.id], tint = TINT[p.id], title = t("dp." .. p.id), sub = t("dpdesc." .. p.id) }
			local left = e.boost and boostLeft(e.boost) or 0
			if left > 0 then
				o.corner, o.cornerColor, o.glow = "⏱ " .. t("ui.prem_active"), T.green, T.green
			elseif e.rare and rareLeft > 0 then
				o.corner, o.cornerColor, o.glow = "✨ " .. rareLeft, T.purple, T.purple
				o.note, o.noteColor = t("ui.prem_rare_left", { n = rareLeft }), T.purple
			end
			if robuxButton(o, "product", p.id, p.productId) then
				local _, note = card(grid, i, o)
				if left > 0 then
					table.insert(timers, { label = note, ends = boostLeft(e.boost) + workspace:GetServerTimeNow() })
					note.Text = t("ui.prem_left", { time = Format.duration(left) })
				end
			end
		end
	end
end

function BUILD.coins(scroll)
	hint(scroll, 1, t("ui.prem_coins_hint"))
	local level = (Core.C.Data.me and Core.C.Data.me.level) or 1
	local L = Locale.get()
	local sections = { { group = "yen", key = "ui.prem_sec_yen", order = 10 }, { group = "sakura", key = "ui.prem_sec_sakura", order = 20 } }
	for _, sec in ipairs(sections) do
		local list = {}
		for _, p in ipairs(Monetization.Products) do
			if p.group == sec.group and (p.productId ~= 0 or STUDIO) then
				table.insert(list, p)
			end
		end
		if #list > 0 then
			local grid = Cards.section(scroll, sec.order, t(sec.key))
			for i, p in ipairs(list) do
				local e = p.effect
				local title = e.yen and ("+" .. Format.yen(Formulas.yenPack(e.yen, level, Monetization.YenLevelScale), L)) or ("+" .. Format.sakura(e.sakura, L))
				local o = { name = p.id, icon = p.icon, tint = e.yen and "#FFF1C9" or "#FFE0EC", title = title, sub = t("dpdesc." .. p.id) }
				if i == #list then
					o.corner, o.cornerColor = "⭐ " .. t("ui.prem_best"), T.red
				end
				robuxButton(o, "product", p.id, p.productId)
				card(grid, i, o)
			end
		end
	end
end

-- a cosmetic: in use, owned (put it on), or to buy with sakura tokens
local function cosmeticCard(grid, i, c, inUse)
	local me = Core.C.Data.me or {}
	local owned = (c.sakura or 0) <= 0 or (me.cosmetics and me.cosmetics.owned and me.cosmetics.owned[c.id]) == true
	local o = { name = c.id, icon = c.icon, tint = TINT[c.id], title = t("cos." .. c.id), sub = t("cosdesc." .. c.id) }
	if c.kind == "bowl" then
		o.thumb = c.id == Cosmetics.DefaultBowl and { "dish", "shoyu_ramen" } or { "bowl", c.id }
		o.tint = c.outer or "#F4EBDD"
	end
	if inUse then
		o.done, o.button, o.style = true, "✅ " .. t("ui.prem_in_use"), "plain"
	elseif owned then
		o.button, o.style = "🎨 " .. t("ui.prem_use"), "blue"
		o.onClick = function()
			sound("ui")
			NetDef.event("UseCosmetic"):FireServer(c.id)
		end
	else
		local have = me.sakura or 0
		o.button = "🌸 " .. c.sakura
		if have >= c.sakura then
			o.style, o.glow = "green", T.green
			o.onClick = function()
				sound("coin")
				NetDef.event("BuyCosmetic"):FireServer(c.id)
			end
		else
			o.style, o.buttonColor = "plain", T.red
			o.note, o.noteColor = t("ui.prem_missing_sakura", { n = c.sakura - have }), T.red
			o.onClick = function(cardFrame)
				Cards.wiggle(cardFrame)
				sound("error")
				Core.C.UI.toast(t("msg.not_enough_sakura_hint"), "warning")
			end
		end
	end
	card(grid, i, o)
end

function BUILD.style(scroll)
	hint(scroll, 1, t("ui.prem_style_hint"))
	local me = Core.C.Data.me or {}
	local cos = me.cosmetics or {}
	local bowls = Cards.section(scroll, 10, "🍜 " .. t("ui.prem_sec_bowls"))
	for i, c in ipairs(Cosmetics.Bowls) do
		cosmeticCard(bowls, i, c, (cos.bowl or Cosmetics.DefaultBowl) == c.id)
	end
	local signs = Cards.section(scroll, 20, "🏮 " .. t("ui.prem_sec_signs"))
	-- first the sign editor itself: name, letters and colours (Screens/Sign)
	card(signs, 0, {
		name = "SignEditor", icon = "✏️", tint = "#F4EBDD", title = t("ui.prem_sign_edit"), sub = t("ui.prem_sign_edit_desc"),
		button = "✏️ " .. t("ui.prem_edit"), style = "pink",
		onClick = function()
			sound("ui")
			Core.C.UI.open("Sign")
		end,
	})
	local style = me.sign and me.sign.style
	for i, c in ipairs(Cosmetics.Signs) do
		cosmeticCard(signs, i, c, style == c.id)
	end
	local themes = Cards.section(scroll, 30, "🌆 " .. t("ui.prem_sec_themes"))
	for i, c in ipairs(Cosmetics.Themes) do
		cosmeticCard(themes, i, c, (cos.theme or Cosmetics.DefaultTheme) == c.id)
	end
end

function BUILD.free(scroll)
	hint(scroll, 1, t("ui.prem_free_hint"))
	local grid = Cards.section(scroll, 2, nil)
	-- the daily calendar and its streak, as the calendar shows it (the gift to claim next)
	local calendar = Core.C.UI.screens.Daily
	local day, weeks = 1, 0
	if calendar and calendar.streak then
		local n, _, w = calendar.streak()
		day, weeks = n, w
	end
	local ready = dailyReady()
	local mult = Formulas.streakMult(weeks, DailyRewards.WeekBonus, DailyRewards.MaxWeeks)
	card(grid, 1, {
		name = "Daily", icon = "📅", tint = "#FFF1C9", title = t("ui.daily_gift"),
		sub = weeks > 0 and t("ui.daily_streak", { n = weeks, pct = math.floor((mult - 1) * 100 + 0.5) }) or t("ui.daily_streak_hint", { pct = math.floor(DailyRewards.WeekBonus * 100 + 0.5) }),
		corner = "🔥 " .. t("ui.day_n", { n = day }), cornerColor = T.orange,
		button = ready and ("🎁 " .. t("ui.claim")) or ("📅 " .. t("ui.prem_open")), style = ready and "gold" or "plain", glow = ready and T.gold or nil,
		onClick = function()
			sound("ui")
			Core.C.UI.open("Daily")
		end,
	})
	-- the game's Roblox group
	local g = groupState()
	if g ~= "soon" or STUDIO then
		local cfg = RewardsCfg.Group
		local L = Locale.get()
		local o = {
			name = "Group", icon = "👥", tint = "#DDEBFF", title = t("ui.group"),
			sub = t("ui.group_desc", { yen = Format.yen(cfg.Yen, L), sakura = cfg.Sakura, pct = math.floor(cfg.Bonus * 100 + 0.5) }),
		}
		if g == "soon" then
			o.button, o.style, o.disabled = "⏳ " .. t("ui.prem_soon"), "plain", true
		elseif g == "done" then
			o.done, o.button, o.style = true, "✅ " .. t("ui.group_bonus", { pct = math.floor(cfg.Bonus * 100 + 0.5) }), "plain"
		elseif g == "claim" then
			o.button, o.style, o.glow = "🎁 " .. t("ui.claim"), "gold", T.gold
			o.onClick = function()
				sound("gift")
				NetDef.event("ClaimGroup"):FireServer()
			end
		else
			o.button, o.style = "👥 " .. t("ui.group_join"), "blue"
			o.onClick = function()
				sound("ui")
				-- Roblox asks the player to join; once in, the server checks and gives the gift
				task.spawn(function()
					local ok, status = pcall(function()
						return GroupService:PromptJoinAsync(cfg.Id)
					end)
					if ok and (status == Enum.GroupMembershipStatus.Joined or status == Enum.GroupMembershipStatus.AlreadyMember) then
						NetDef.event("ClaimGroup"):FireServer()
					end
				end)
			end
		end
		card(grid, 2, o)
	end
	card(grid, 3, {
		name = "Codes", icon = "🎟️", tint = "#F1E4FF", title = t("ui.codes"), sub = t("ui.prem_codes_desc"),
		button = "🎟️ " .. t("ui.prem_open"), style = "purple",
		onClick = function()
			sound("ui")
			Core.C.UI.open("Codes")
		end,
	})
	card(grid, 4, {
		name = "Gifts", icon = "🎁", tint = "#FFE0EC", title = t("ui.gifts"), sub = t("ui.prem_gifts_desc"),
		button = "🎁 " .. t("ui.prem_open"), style = "pink",
		onClick = function()
			sound("ui")
			Core.C.UI.open("Gifts")
		end,
	})
end

------------------------------------------------------------------ the screen
screen = Base.make("Premium", "ui.premium", UDim2.fromScale(0.8, 0.84), function(content, s)
	if s.arg and BUILD[s.arg] then
		tab = s.arg
		s.arg = nil
	end
	timers = {}
	local phone = Kit.profile == "phone"
	local list = {}
	for _, tb in ipairs(TABS) do
		table.insert(list, { id = tb.id, label = tb.icon .. " " .. t(tb.key), width = phone and 124 or 160, textSize = phone and 15 or 17 })
	end
	local _, _, badges = Kit.tabs(content, list, function(id)
		tab = id
		screen.refresh()
	end, tab, 46, ACCENT)
	badges.free(freeCount())
	wallet(s.win)
	local scroll = Kit.scroll({ Name = "Premium_" .. tab, Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), Parent = content })
	BUILD[tab](scroll)
end, { accent = ACCENT, icon = "💎" })

-- the group's gift is waiting (the red dot on 💎 in the HUD; the daily gift has its own 📅)
function screen.giftReady()
	return groupState() == "claim"
end

-- a pass bought (or found), the group joined: the cards change at once
for _, attr in ipairs({ "Passes", "InGroup" }) do
	player:GetAttributeChangedSignal(attr):Connect(function()
		if screen.visible() then
			screen.refresh()
		end
	end)
end

-- the time left of the boosts runs down on their cards; when one ends the cards change
task.spawn(function()
	while true do
		task.wait(1)
		if screen.visible() and #timers > 0 then
			local now = workspace:GetServerTimeNow()
			for _, tm in ipairs(timers) do
				local left = tm.ends - now
				if left <= 0 then
					screen.refresh()
					break
				end
				tm.label.Text = t("ui.prem_left", { time = Format.duration(left) })
			end
		end
	end
end)

return screen
