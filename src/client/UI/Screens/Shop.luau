--!nonstrict
-- The shop (gold, 🛒 in the HUD): what makes the restaurant bigger and better, in three tabs of
-- big cards (UI/Cards): upgrades and adverts, new rooms, renovations. Recipes and staff have
-- windows of their own (Screens/Menu, Screens/Staff): opening the shop on those tabs opens them.
-- The tabs count what can be bought right now, like the button in the HUD (Logic/Shop).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local ShopLogic = require(Shared.Logic.Shop)
local Upgrades = require(Shared.Config.Upgrades)
local Ads = require(Shared.Config.Ads)
local Licenses = require(Shared.Config.Licenses)
local Expansions = require(Shared.Config.Expansions)
local StaffCfg = require(Shared.Config.Staff)
local GameConfig = require(Shared.Config.GameConfig)
local Items = require(Shared.Config.Items)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Cards = require(script.Parent.Parent.Cards)
local Icons = require(script.Parent.Parent.Icons)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme
local CFG = { Upgrades = Upgrades, Ads = Ads, Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg, MaxStaff = GameConfig.MaxStaff, Items = Items, CounterSeats = GameConfig.CounterSeats }
local ACCENT = "gold"

local TABS = {
	{ id = "upgrades", icon = "⬆️", key = "ui.upgrades" },
	{ id = "rooms", icon = "🏗️", key = "ui.tab_rooms" },
	{ id = "reno", icon = "🪚", key = "ui.tab_renos" },
}
-- tabs that live in other windows now
local ELSEWHERE = { recipes = { "Menu", "unlock" }, staff = { "Staff" } }
local RENO_GROUPS = {
	{ id = "exterior", key = "ui.reno_exterior" },
	{ id = "interior", key = "ui.reno_interior" },
	{ id = "furniture", key = "ui.reno_furniture" },
}

local tab = "upgrades"

------------------------------------------------------------------ the tabs
local BUILD = {}

function BUILD.upgrades(scroll, w)
	-- first: one more stool at the counter (GameConfig.CounterSeats), while there is a free place
	local seat = ShopLogic.counterSeat(w, Items, GameConfig.CounterSeats)
	if seat.total > 0 then
		Cards.fill(Cards.section(scroll, 5, "🪑 " .. t("ui.seats_section", { n = seat.taken, total = seat.total })), {
			{
				key = "seat", name = "CounterSeat", progress = seat.taken, icon = "🪑", tint = "#FFE9D6", title = t("shop.counter_seat"),
				sub = t("shopdesc.counter_seat"), st = seat,
				onBuy = function()
					NetDef.event("BuyCounterSeat"):FireServer()
				end,
			},
		}, ACCENT)
	end
	local entries = {}
	for _, u in ipairs(Upgrades.list) do
		local st = ShopLogic.upgrade(w, u)
		local lvl = st.level
		local now = Cards.effectText(u, u.values[lvl + 1], lvl)
		local sub = t("upgdesc." .. u.effect) .. "\n" .. now
		if lvl < u.max then
			sub ..= " → " .. Cards.effectText(u, u.values[lvl + 2], lvl + 1)
		end
		table.insert(entries, {
			key = "u:" .. u.id, progress = lvl, icon = u.icon, title = t("upg." .. u.id), sub = sub, corner = Cards.pips(lvl, u.max), st = st, order = u.order,
			onBuy = function()
				NetDef.event("BuyUpgrade"):FireServer(u.id)
			end,
		})
	end
	Cards.fill(Cards.section(scroll, 10, nil), entries, ACCENT)
	local ads = {}
	for _, ad in ipairs(Ads.list) do
		table.insert(ads, {
			key = "a:" .. ad.id, progress = "", icon = ad.icon, tint = "#D9EEFF", title = t("ad." .. ad.id), sub = t("ui.ad_desc", { pop = ad.popularity }), st = ShopLogic.ad(w, ad), order = ad.order,
			onBuy = function()
				NetDef.event("BuyAd"):FireServer(ad.id)
			end,
		})
	end
	Cards.fill(Cards.section(scroll, 20, "📣 " .. t("ui.ads")), ads, ACCENT)
end

local function expansionEntry(w, e)
	local sub = t("zonedesc." .. e.id)
	if e.ambience then
		sub ..= "\n" .. t("ui.reno_amb", { n = e.ambience })
	end
	return {
		key = "e:" .. e.id, icon = Icons.zone[e.id] or "🏗️", tint = e.reno and "#EFE6FF" or "#DDF7E8", title = t("zone." .. e.id), sub = sub,
		st = ShopLogic.expansion(w, e), order = e.order,
		onBuy = function()
			NetDef.event("BuyExpansion"):FireServer(e.id)
		end,
	}
end

function BUILD.rooms(scroll, w)
	local entries = {}
	for _, e in ipairs(Expansions.list) do
		if e.id ~= "zone_base" and not e.reno then
			table.insert(entries, expansionEntry(w, e))
		end
	end
	Cards.fill(Cards.section(scroll, 10, nil), entries, ACCENT)
end

function BUILD.reno(scroll, w)
	Kit.label(t("ui.reno_hint"), { Parent = scroll, Size = UDim2.new(1, -8, 0, 40), TextSize = 15, TextColor3 = T.muted, FontFace = T.bold, LayoutOrder = 1 })
	for gi, g in ipairs(RENO_GROUPS) do
		local entries, done, total = {}, 0, 0
		for _, e in ipairs(Expansions.list) do
			if e.reno == g.id then
				table.insert(entries, expansionEntry(w, e))
				total += 1
				if w.zones and w.zones[e.id] then
					done += 1
				end
			end
		end
		Cards.fill(Cards.section(scroll, gi * 10, t(g.key) .. "  " .. done .. "/" .. total), entries, ACCENT)
	end
end

------------------------------------------------------------------ the screen
local screen
screen = Base.make("Shop", "ui.shop", UDim2.fromScale(0.8, 0.84), function(content, s)
	if s.arg and BUILD[s.arg] then
		tab = s.arg
		s.arg = nil
	end
	local Data = Core.C.Data
	local w = Data.restaurant()
	local rating = Data.plotAttr("Rating") or 3
	local _, counts = ShopLogic.buyable(w, CFG, rating)
	local top = Cards.tabs(content, TABS, tab, function(id)
		tab = id
		screen.refresh()
	end, ACCENT, counts)
	Cards.money(s.win)
	local scroll = Kit.scroll({ Name = "Cards_" .. tab, Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top), Parent = content })
	BUILD[tab](scroll, w, rating)
end, { accent = ACCENT, icon = "🛒" })

-- the recipes and the staff have their own windows
local baseOpen = screen.open
function screen.open(arg)
	local other = arg and ELSEWHERE[arg]
	if other then
		task.defer(function()
			Core.C.UI.open(other[1], other[2])
		end)
		return
	end
	baseOpen(arg)
end

return screen
