-- Robux, cosmetics and free rewards (Phase 7). Developer products follow Roblox's rules for
-- ProcessReceipt: a purchase is given exactly once and is never lost. Roblox hears "granted" only
-- once the profile is saved; the same PurchaseId again is granted without giving twice (also in a
-- later session); an unknown product, a player who is not here, the same purchase twice at once
-- and a failed save are asked again later. Then: a pass found on joining (faster kitchen), the
-- VIP gold set given once, the auto cook chef, the ×2 boost, the crate of rare ingredients (its
-- first dish is a rainbow bowl), cosmetics bought with sakura (a theme outside, bowls, a premium
-- sign look), the group's gift once and its bonus, a launch code, and the weekly bonus of the
-- daily streak. In the next session nothing is given twice, and a timed boost has waited for its
-- owner: two hours away cost it nothing.
local Mon = Sim.shared("Config.Monetization")
local RewardsCfg = Sim.shared("Config.Rewards")
local CosmeticsCfg = Sim.shared("Config.Cosmetics")
local DailyRewards = Sim.shared("Config.DailyRewards")
local Formulas = Sim.shared("Logic.Formulas")
local Recipes = Sim.shared("Config.Recipes")

-- the IDs of the Creator Dashboard (0 in the config until they exist)
local PRODUCT, PASS = {}, {}
for i, pr in ipairs(Mon.Products) do
	pr.productId = 900000 + i
	PRODUCT[pr.id] = pr.productId
end
for i, gp in ipairs(Mon.GamePasses) do
	gp.assetId = 700000 + i
	PASS[gp.id] = gp.assetId
end
local GROUP = 4242
RewardsCfg.Group.Id = GROUP
-- Mika bought the faster kitchen pass on the website
Sim.passes = { ["3001:" .. PASS.gp_fast_kitchen] = true }

Sim.startServer()
task.wait(1)
local S = Sim.core().S
local store = Sim.store("ds", "Profiles_v1")
local today = math.floor(os.time() / 86400)

-- a saved restaurant: tutorial done, a whole week of the daily streak claimed up to yesterday
local profile = S.Data.newProfile()
profile.level = 5
profile.yen = 20000
profile.sakura = 10
profile.meta.tutorial = -1
profile.meta.daily = { streak = #DailyRewards.days, last = today - 1, weeks = 0 }
store.__data["u_3001"] = { data = profile }

local p = Sim.addPlayer({ userId = 3001, name = "Mika" })
local d = Sim.waitFor(function()
	return S.Data.get(p)
end, 30)
Sim.check("profile loaded", d ~= nil)
if not d then
	return
end
local plot = Sim.waitFor(function()
	return S.Plots.ofPlayer(p)
end, 30)
Sim.check("a restaurant of her own", plot ~= nil)
task.wait(3)

local function has(list, x)
	for _, v in ipairs(list or {}) do
		if v == x then
			return true
		end
	end
	return false
end
local function lastNotice(player)
	local list = Sim.noticesFor(player)
	return list[#list]
end
local function celebrated(player, id)
	for _, a in ipairs(Sim.eventsFor(player, "Fx")) do
		if a[1] == "purchase" and type(a[2]) == "table" and a[2].id == id then
			return true
		end
	end
	return false
end

------------------------------------------------------------------ a pass bought on the website
Sim.check("a pass bought earlier is found on joining", Sim.waitFor(function()
	return S.Monetization.has(p, "gp_fast_kitchen")
end, 10))
Sim.check("the screens know the passes", (p:GetAttribute("Passes") or ""):find("gp_fast_kitchen", 1, true) ~= nil, tostring(p:GetAttribute("Passes")))
Sim.check("faster kitchen: every step takes 30% less", math.abs(S.Monetization.stepMultiplier(p) - 0.7) < 1e-9, S.Monetization.stepMultiplier(p))
Sim.check("no other pass", not S.Monetization.has(p, "gp_vip") and S.Monetization.yenMultiplier(p) == 1)

------------------------------------------------------------------ ProcessReceipt
local MPS = game:GetService("MarketplaceService")
local Granted = Enum.ProductPurchaseDecision.PurchaseGranted
local NotYet = Enum.ProductPurchaseDecision.NotProcessedYet
Sim.check("the receipt callback is set", type(MPS.ProcessReceipt) == "function")
local function receipt(userId, productId, purchaseId)
	return MPS.ProcessReceipt({ PlayerId = userId, ProductId = productId, PurchaseId = purchaseId, CurrencySpent = 10, PlaceIdWherePurchased = 1 })
end
local function saved()
	local e = store.__data["u_3001"]
	return e and e.data
end

-- 1) a pack of sakura: given once, saved before Roblox hears "granted"
local s0 = d.sakura
local r = receipt(3001, PRODUCT.dp_sakura_s, "R-1")
Sim.check("a pack of sakura: granted", r == Granted, tostring(r))
Sim.check("... 20 sakura given", d.sakura == s0 + 20, s0 .. " -> " .. d.sakura)
local sv = saved()
Sim.check("... already in the store when granted", sv ~= nil and has(sv.receipts, "R-1") and sv.sakura == s0 + 20)
Sim.check("... with confetti and a thank-you card", celebrated(p, "dp_sakura_s"))

-- 2) Roblox asks again about the same purchase
r = receipt(3001, PRODUCT.dp_sakura_s, "R-1")
Sim.check("the same purchase again: granted, nothing given twice", r == Granted and d.sakura == s0 + 20, tostring(r) .. ", sakura " .. d.sakura)

-- 3) a product that is not in the config
Sim.allow("is not in Config/Monetization")
r = receipt(3001, 123, "R-2")
Sim.check("an unknown product: asked again (and nothing written)", r == NotYet and not has(d.receipts, "R-2"), tostring(r))

-- 4) the buyer is not in this server
r = receipt(9999, PRODUCT.dp_sakura_s, "R-3")
Sim.check("a player who is not here: asked again", r == NotYet, tostring(r))

-- 5) the same purchase twice at once (a slow save): the second call waits for the first
Sim.dsLatency = 0.6
local first = nil
task.spawn(function()
	first = receipt(3001, PRODUCT.dp_sakura_s, "R-4")
end)
task.wait(0.1)
local second = receipt(3001, PRODUCT.dp_sakura_s, "R-4")
Sim.waitFor(function()
	return first ~= nil
end, 10)
Sim.dsLatency = 0.04
Sim.check("the same purchase twice at once: the second is asked again", first == Granted and second == NotYet, tostring(first) .. " / " .. tostring(second))
Sim.check("... and given once", d.sakura == s0 + 40, "sakura " .. d.sakura)

-- 6) the save fails: Roblox is told to ask again, and the retry does not give it twice
Sim.allow("[Data] save failed")
local y0 = d.yen
local pack = Formulas.yenPack(1000, d.level, Mon.YenLevelScale)
Sim.dsFail.UpdateAsync = 3
r = receipt(3001, PRODUCT.dp_yen_s, "R-5")
Sim.dsFail.UpdateAsync = nil
Sim.check("a failed save: asked again later", r == NotYet, tostring(r))
Sim.check("... the yen pack (it grows with the level) can be used already", d.yen == y0 + pack, y0 .. " -> " .. d.yen .. " (pack " .. pack .. ")")
r = receipt(3001, PRODUCT.dp_yen_s, "R-5")
Sim.check("asked again: saved now and granted", r == Granted, tostring(r))
Sim.check("... without giving it twice", d.yen == y0 + pack, "yen " .. d.yen)
sv = saved()
Sim.check("... and the store has it", sv ~= nil and has(sv.receipts, "R-5") and sv.yen == d.yen)

------------------------------------------------------------------ the ×2 boost
local m0 = S.Economy.multiplier(p)
r = receipt(3001, PRODUCT.dp_boost_x2, "R-6")
local left = (d.boosts.x2 or 0) - os.time()
Sim.check("the ×2 boost: granted for 15 minutes", r == Granted and left > 890 and left <= 900, tostring(r) .. ", " .. left .. " s")
Sim.check("... every yen earned counts double", math.abs(S.Economy.multiplier(p) - m0 * Mon.BoostX2) < 1e-9, m0 .. " -> " .. S.Economy.multiplier(p))
local yb = d.yen
S.Economy.add(p, 1000, "sale")
Sim.check("... a sale of 1000 pays " .. math.floor(1000 * m0 * 2 + 0.5), d.yen - yb == math.floor(1000 * m0 * 2 + 0.5), d.yen - yb)
r = receipt(3001, PRODUCT.dp_boost_x2, "R-7")
left = (d.boosts.x2 or 0) - os.time()
Sim.check("a second boost adds 15 more minutes", r == Granted and left > 1790 and left <= 1800, left .. " s")

------------------------------------------------------------------ passes from the Dev window
local inv0 = {}
for k, v in pairs(d.inventory) do
	inv0[k] = v
end
Sim.check("the Dev window grants a pass", S.Monetization.devGrant(p, "gp_vip") == true)
Sim.check("VIP: the golden table and four golden chairs", (d.inventory.table_gold or 0) == (inv0.table_gold or 0) + 1 and (d.inventory.chair_gold or 0) == (inv0.chair_gold or 0) + 4)
Sim.check("VIP: [VIP] in the chat, +25% yen", p:GetAttribute("VIP") == true and math.abs(S.Monetization.yenMultiplier(p) - 1.25) < 1e-9)
Sim.check("VIP: celebrated", celebrated(p, "gp_vip"))
S.Monetization.devGrant(p, "gp_vip")
Sim.check("a pass granted twice gives its gifts once", (d.inventory.table_gold or 0) == (inv0.table_gold or 0) + 1 and d.passes.gp_vip == true)

Sim.check("no pass chef without the pass", not S.Staff.hasPassChef(plot))
local team = #d.staff
S.Monetization.devGrant(p, "gp_auto_cook")
Sim.check("the auto cook pass: the chef comes to work", Sim.waitFor(function()
	return S.Staff.hasPassChef(plot)
end, 5))
Sim.check("... without a salary or a place in the team", #d.staff == team)

------------------------------------------------------------------ cosmetics with sakura
local theme = CosmeticsCfg.ById.theme_winter
d.sakura = theme.sakura - 1
Sim.fire(p, "BuyCosmetic", "theme_winter")
task.wait(0.5)
Sim.check("not enough sakura: nothing bought", not S.Cosmetics.owns(d, "theme_winter") and d.sakura == theme.sakura - 1)
Sim.check("... and the player is told", lastNotice(p) == "msg.not_enough_sakura", tostring(lastNotice(p)))
d.sakura = 500
Sim.fire(p, "BuyCosmetic", "theme_winter")
task.wait(0.5)
Sim.check("a theme bought with sakura (and put on)", S.Cosmetics.owns(d, "theme_winter") and d.sakura == 500 - theme.sakura and d.cosmetics.theme == "theme_winter", d.sakura)
local shell = plot.folder:FindFirstChild("Shell")
local themeModel = shell and shell:FindFirstChild("Theme")
Sim.check("... winter outside the restaurant", themeModel ~= nil and #themeModel:GetDescendants() > 20, themeModel and #themeModel:GetDescendants() or "no model")
Sim.check("... celebrated", celebrated(p, "theme_winter"))
task.wait(1)
Sim.fire(p, "UseCosmetic", "theme_none")
task.wait(0.5)
Sim.check("back to no theme", shell:FindFirstChild("Theme") == nil and d.cosmetics.theme == "theme_none")
task.wait(1)
Sim.fire(p, "UseCosmetic", "theme_night")
task.wait(0.5)
Sim.check("a theme not bought cannot be put on", d.cosmetics.theme == "theme_none" and lastNotice(p) == "msg.cosmetic_locked", tostring(lastNotice(p)))
task.wait(1)
Sim.fire(p, "BuyCosmetic", "bowl_sakura")
task.wait(0.5)
Sim.check("sakura bowls for the next dishes", d.cosmetics.bowl == "bowl_sakura" and S.Cosmetics.bowlOf(plot) == "bowl_sakura")

-- a premium sign look is bought when the sign is saved with it
local signCost = CosmeticsCfg.ById.gold.sakura
local sk = d.sakura
Sim.fire(p, "SetSign", { name = "", style = "gold", board = "hinoki", text = "ink" })
task.wait(0.5)
Sim.check("a golden sign: bought and saved", d.sign.style == "gold" and S.Cosmetics.owns(d, "gold") and d.sakura == sk - signCost, d.sign.style .. ", sakura " .. d.sakura)
task.wait(3.5)
Sim.fire(p, "SetSign", { name = "", style = "wood", board = "hinoki", text = "ink" })
task.wait(3.5)
Sim.fire(p, "SetSign", { name = "", style = "gold", board = "red", text = "cream" })
task.wait(0.5)
Sim.check("... and kept: no second payment", d.sign.style == "gold" and d.sign.board == "red" and d.sakura == sk - signCost, "sakura " .. d.sakura)

------------------------------------------------------------------ the group, a code, the streak
Sim.fire(p, "ClaimGroup")
task.wait(1.2)
Sim.check("not in the group yet: join it first", lastNotice(p) == "msg.group_join_first" and not d.meta.groupGift, tostring(lastNotice(p)))
Sim.groups["3001:" .. GROUP] = true
local y1, s1 = d.yen, d.sakura
local m1 = S.Economy.multiplier(p)
Sim.fire(p, "ClaimGroup")
task.wait(1.2)
local gift = math.floor(RewardsCfg.Group.Yen * (1 + d.level * RewardsCfg.GiftYenPerLevel) + 0.5)
Sim.check("the group's gift", d.meta.groupGift == true and d.yen == y1 + gift and d.sakura == s1 + RewardsCfg.Group.Sakura, (d.yen - y1) .. " yen, " .. (d.sakura - s1) .. " sakura")
Sim.check("... members earn " .. RewardsCfg.Group.Bonus * 100 .. "% more", p:GetAttribute("InGroup") == true and math.abs(S.Economy.multiplier(p) - m1 * (1 + RewardsCfg.Group.Bonus)) < 1e-9, S.Economy.multiplier(p) / m1)
Sim.check("... celebrated", celebrated(p, "group"))
Sim.fire(p, "ClaimGroup")
task.wait(1.2)
Sim.check("the group's gift is given once", d.yen == y1 + gift and lastNotice(p) == "msg.group_done", tostring(lastNotice(p)))

local code = RewardsCfg.Codes.LAUNCH
local y2, s2 = d.yen, d.sakura
Sim.fire(p, "RedeemCode", " launch ")
task.wait(0.5)
local codeYen = math.floor(code.yen * (1 + d.level * RewardsCfg.GiftYenPerLevel) + 0.5)
Sim.check("the launch code", d.yen == y2 + codeYen and d.sakura == s2 + code.sakura and lastNotice(p) == "msg.code_ok", (d.yen - y2) .. " yen, " .. tostring(lastNotice(p)))
Sim.fire(p, "RedeemCode", "LAUNCH")
task.wait(0.5)
Sim.check("... works once", d.yen == y2 + codeYen and lastNotice(p) == "msg.code_used", tostring(lastNotice(p)))

local y3 = d.yen
Sim.fire(p, "ClaimDaily")
task.wait(0.5)
local daily = d.meta.daily
Sim.check("a new week of the streak: day 1, one week done", daily.streak == 1 and daily.weeks == 1 and daily.last == today, daily.streak .. " / " .. tostring(daily.weeks))
local dailyYen = math.floor(DailyRewards.days[1].yen * (1 + d.level / 10) * (1 + DailyRewards.WeekBonus))
Sim.check("... its gifts are " .. DailyRewards.WeekBonus * 100 .. "% bigger", d.yen - y3 == dailyYen, (d.yen - y3) .. " vs " .. dailyYen)

------------------------------------------------------------------ the next session
-- the timed boosts wait while she is away: the ×2 boost still runs when she leaves, the rush hour
-- has just ended; the influencer's visit (a boost counted in service days) is not a timed boost
local rainbowBefore = d.sakura
d.boosts.rush = os.time() - 30
local influencer = (d.stats.days or 0) + 5
d.boosts.influencer = influencer
Sim.removePlayer(p)
task.wait(5)
local last = store.__data["u_3001"].data
local leftAtLeave = (last.boosts.x2 or 0) - last.meta.lastSeen
Sim.check("she leaves with the ×2 boost running", leftAtLeave > 60, leftAtLeave .. " s")
Sim.epoch = Sim.epoch + 2 * 3600 -- two hours away
local back = Sim.addPlayer({ userId = 3001, name = "Mika" })
local d2 = Sim.waitFor(function()
	return S.Data.get(back)
end, 60)
Sim.check("back in a new session", d2 ~= nil)
if d2 then
	local leftBack = (d2.boosts.x2 or 0) - os.time()
	Sim.check("two hours away: the ×2 boost waited for her, " .. leftAtLeave .. " s left as when she left", math.abs(leftBack - leftAtLeave) <= 3, leftBack .. " vs " .. leftAtLeave)
	Sim.check("... a boost that had ended stays over", (d2.boosts.rush or 0) <= os.time())
	Sim.check("... the influencer's visit is left alone", d2.boosts.influencer == influencer, tostring(d2.boosts.influencer))
	local before = d2.sakura
	r = receipt(3001, PRODUCT.dp_sakura_s, "R-1")
	Sim.check("a purchase of an earlier session is not given again", r == Granted and d2.sakura == before, tostring(r))
	Sim.check("everything bought is kept", S.Cosmetics.owns(d2, "theme_winter") and S.Cosmetics.owns(d2, "gold") and d2.meta.groupGift == true and d2.passes.gp_vip == true and d2.sakura == rainbowBefore)
	Sim.check("the gold set is not given again", (d2.inventory.table_gold or 0) == (inv0.table_gold or 0) + 1)
	Sim.check("the group bonus comes back", Sim.waitFor(function()
		return back:GetAttribute("InGroup") == true
	end, 10))
	local t0, left0 = os.time(), (d2.boosts.x2 or 0) - os.time()
	task.wait(10)
	local ran = left0 - ((d2.boosts.x2 or 0) - os.time())
	Sim.check("... and its time runs again while she plays", ran == os.time() - t0, ran .. " s in " .. (os.time() - t0) .. " s")
end

------------------------------------------------------------------ the crate of rare ingredients
-- a new player cooks the tutorial's first order with a crate bought: the first dish of a crate is
-- a rainbow bowl (Logic/Rarity.crate; the whole order is checked in tests/logic_spec.lua)
local c = Sim.addPlayer({ userId = 3002, name = "Kai" })
local dc = Sim.waitFor(function()
	return S.Data.get(c)
end, 30)
task.wait(0.6)
local cplot = S.Plots.ofPlayer(c)
Sim.check("a second restaurant", dc ~= nil and cplot ~= nil)
if not dc or not cplot then
	return
end
local size = nil
for _, pr in ipairs(Mon.Products) do
	if pr.id == "dp_rare" then
		size = pr.effect.rare
	end
end
r = receipt(3002, PRODUCT.dp_rare, "K-1")
Sim.check("a crate of rare ingredients: granted", r == Granted and dc.rareLeft == size, tostring(r) .. ", " .. tostring(dc.rareLeft))
local ticket = Sim.waitFor(function()
	return S.Cooking.ticketsOf(cplot)[1]
end, 60)
Sim.check("an order comes in", ticket ~= nil)
if not ticket then
	return
end
local recipe = Recipes.byId[ticket.recipe]
local station
for _, e in ipairs(S.Entities.ofKind("station", cplot)) do
	if e.item.fn.station == recipe.station then
		station = e
		break
	end
end
local pos = station.model:GetPivot().Position
c.Character:PivotTo(CFrame.new(pos + Vector3.new(0, 0, -3)))
task.wait(0.4)
local notesBefore = #Sim.notices
local presses = 0
while (station.model:GetAttribute("Ready") or "") == "" and presses < 8 do
	Sim.fire(c, "Interact", station.uid, {})
	presses = presses + 1
	task.wait(0.2)
	Sim.waitFor(function()
		return not station.model:GetAttribute("Busy")
	end, 10)
end
local rainbow = false
for i = notesBefore + 1, #Sim.notices do
	local n = Sim.notices[i]
	if n.player == c and n.key == "msg.rare_rainbow" then
		rainbow = true
	end
end
Sim.check("the first dish of the crate is a rainbow bowl", rainbow)
Sim.check("... and the crate has one dish less", dc.rareLeft == size - 1, tostring(dc.rareLeft))
Sim.say(string.format("receipts, passes, cosmetics, group, code and streak checked; crate: %d dishes left", dc.rareLeft))
