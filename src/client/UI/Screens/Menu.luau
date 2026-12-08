--!nonstrict
-- Recipes (orange, 🍜 in the HUD): three tabs
--   unlock  new recipes to buy, as big cards (UI/Cards): every new dish earns more than the last
--   menu    which dishes are on the menu and their price (-30%..+30%)
--   book    the recipe book: what goes into each dish and its mastery stars
-- Opened by the HUD button, the menu board in the restaurant and Shop tabs that moved here.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local ShopLogic = require(Shared.Logic.Shop)
local Recipes = require(Shared.Config.Recipes)
local Licenses = require(Shared.Config.Licenses)
local Upgrades = require(Shared.Config.Upgrades)
local Ads = require(Shared.Config.Ads)
local Expansions = require(Shared.Config.Expansions)
local StaffCfg = require(Shared.Config.Staff)
local GameConfig = require(Shared.Config.GameConfig)
local Items = require(Shared.Config.Items)
local Franchise = require(Shared.Config.Franchise)
local Formulas = require(Shared.Logic.Formulas)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Cards = require(script.Parent.Parent.Cards)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme
local ACCENT = "orange"
local CFG = { Upgrades = Upgrades, Ads = Ads, Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg, MaxStaff = GameConfig.MaxStaff, Items = Items, CounterSeats = GameConfig.CounterSeats }
local TABS = {
	{ id = "unlock", icon = "🔓", key = "ui.tab_unlock" },
	{ id = "menu", icon = "📜", key = "ui.tab_menu" },
	{ id = "book", icon = "📖", key = "ui.tab_book" },
}
local BRANCH_ICON = { base = "🏠", sushi = "🍣", ramen = "🍜", extra = "🥟", master = "🎌" }
local BRANCH_TINT = { base = "#FFE7C2", sushi = "#FFD9D0", ramen = "#FFE3B0", extra = "#E8F5C8", master = "#FFE680" }
local tab = "menu"

local function isUnlocked(w, r)
	if r.city then
		return w.franchise and w.franchise.city == r.city and (w.level or 1) >= Franchise.RegionalLevel
	end
	return w.licenses and w.licenses[r.license] == true
end

local function licenseOf(recipeId)
	for _, l in ipairs(Licenses.list) do
		if table.find(l.recipes, recipeId) then
			return l
		end
	end
	return nil
end

------------------------------------------------------------------ the tabs
local BUILD = {}

function BUILD.unlock(scroll, w, rating)
	local entries = {}
	for _, lic in ipairs(Licenses.list) do
		local dishes = {}
		for _, rid in ipairs(lic.recipes) do
			local r = Recipes.byId[rid]
			table.insert(dishes, (r and r.icon or "") .. " " .. t("rec." .. rid))
		end
		table.insert(entries, {
			key = "l:" .. lic.id, icon = BRANCH_ICON[lic.branch] or "🎫", thumb = { "dish", lic.recipes[1] }, tint = BRANCH_TINT[lic.branch], title = t("lic." .. lic.id), sub = table.concat(dishes, "\n"),
			st = ShopLogic.license(w, lic, rating), order = lic.order,
			onBuy = function()
				NetDef.event("BuyLicense"):FireServer(lic.id)
			end,
		})
	end
	Cards.fill(Cards.section(scroll, 10, nil), entries, ACCENT)
end

function BUILD.menu(scroll, w)
	local L = Locale.get()
	local canEdit = Core.C.Data.canBuild()
	for _, r in ipairs(Recipes.list) do
		if isUnlocked(w, r) then
			local served = (w.mastery and w.mastery[r.id]) or 0
			local mastery = Formulas.masteryLevel(served)
			local m = (w.menu and w.menu[r.id]) or { on = true, price = 1 }
			local price = Formulas.dishPrice(r.price, served, m.price)
			local stars = string.rep("★", mastery) .. string.rep("☆", 5 - mastery)
			local card, right = Kit.row(r.icon, t("rec." .. r.id), Format.yen(price, L) .. "  ·  " .. t("station." .. r.station) .. "  ·  " .. stars, 74, ACCENT)
			card.Parent = scroll
			card.LayoutOrder = r.order
			local controls = Kit.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(176, 34), Parent = right }, { Kit.list(Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
			Kit.button("−", { parent = controls, size = UDim2.fromOffset(32, 32), style = "plain", order = 1, textSize = 20, disabled = not canEdit, onClick = function()
				NetDef.event("SetMenu"):FireServer(r.id, nil, m.price - 0.1)
			end })
			Kit.label(math.floor(m.price * 100 + 0.5) .. "%", { Parent = controls, Size = UDim2.fromOffset(50, 32), TextXAlignment = Enum.TextXAlignment.Center, FontFace = T.title, LayoutOrder = 2 })
			Kit.button("+", { parent = controls, size = UDim2.fromOffset(32, 32), style = "plain", order = 3, textSize = 20, disabled = not canEdit, onClick = function()
				NetDef.event("SetMenu"):FireServer(r.id, nil, m.price + 0.1)
			end })
			Kit.button(m.on and t("ui.on") or t("ui.off"), { parent = controls, size = UDim2.fromOffset(54, 32), style = m.on and "green" or "plain", order = 4, textSize = 16, disabled = not canEdit, onClick = function()
				NetDef.event("SetMenu"):FireServer(r.id, not m.on, nil)
			end })
		end
	end
end

function BUILD.book(scroll, w)
	for _, r in ipairs(Recipes.list) do
		local unlocked = isUnlocked(w, r)
		local served = (w.mastery and w.mastery[r.id]) or 0
		local mastery = Formulas.masteryLevel(served)
		local sub
		if unlocked then
			local nextT = Formulas.MasteryThresholds[mastery + 1]
			sub = t("ui.mastery", { level = mastery }) .. "  ·  " .. served .. (nextT and ("/" .. nextT) or "") .. "  ·  " .. t("ui.ingredients") .. ": "
			local names = {}
			for _, g in ipairs(r.ing) do
				table.insert(names, t("ing." .. g))
			end
			sub ..= table.concat(names, ", ")
		elseif r.city then
			sub = "🔒 " .. t("ui.regional", { city = "city." .. r.city })
		else
			local l = licenseOf(r.id)
			sub = "🔒 " .. (l and t("lic." .. l.id) or "")
		end
		local card = Kit.row(unlocked and r.icon or "🔒", t("rec." .. r.id), sub, 74, ACCENT)
		card.Parent = scroll
		card.LayoutOrder = r.order
		if mastery >= 5 then
			card.BackgroundColor3 = Kit.tint("gold", 0.6)
		end
	end
end

------------------------------------------------------------------ the screen
local screen
screen = Base.make("Menu", "ui.recipes", UDim2.fromScale(0.78, 0.82), function(content, s)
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
	end, ACCENT, { unlock = counts.recipes })
	Cards.money(s.win)
	local scroll = Kit.scroll({ Name = "Recipes_" .. tab, Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top), Parent = content })
	if tab == "unlock" then
		BUILD.unlock(scroll, w, rating)
	else
		BUILD[tab](scroll, w)
	end
end, { accent = ACCENT, icon = "🍜" })

return screen
