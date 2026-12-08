-- Tests for the pure logic and configuration modules (run with tools/run_logic_tests.py)
local Formulas = require(Shared.Logic.Formulas)
local Grid = require(Shared.Logic.Grid)
local Footprint = require(Shared.Logic.Footprint)
local Geometry = require(Shared.Logic.Geometry)
local Placement = require(Shared.Logic.Placement)
local Ambience = require(Shared.Logic.Ambience)
local Items = require(Shared.Config.Items)
local Expansions = require(Shared.Config.Expansions)
local Building = require(Shared.Config.Building)
local StarterLayout = require(Shared.Config.StarterLayout)
local GameConfig = require(Shared.Config.GameConfig)
local Recipes = require(Shared.Config.Recipes)
local Ingredients = require(Shared.Config.Ingredients)
local Licenses = require(Shared.Config.Licenses)
local Surfaces = require(Shared.Config.Surfaces)
local Sets = require(Shared.Config.Sets)
local ShelfGrid = require(Shared.Logic.ShelfGrid)
local Locks = require(Shared.Logic.Locks)
local Shop = require(Shared.Logic.Shop)
local TutorialCfg = require(Shared.Config.Tutorial)
local FranchiseCfg = require(Shared.Config.Franchise)
local Upgrades = require(Shared.Config.Upgrades)
local Ads = require(Shared.Config.Ads)
local StaffCfg = require(Shared.Config.Staff)

local function starterPlaced()
  local placed, uids = {}, {}
  for i, s in ipairs(StarterLayout.items) do
    local e = { u = "p" .. i, i = s.i, x = s.x, z = s.z, r = s.r or 0, f = 0, s = s.s, y = s.y }
    uids[i] = e.u
    table.insert(placed, e)
  end
  for i, s in ipairs(StarterLayout.items) do
    if s.p then
      placed[i].p = uids[s.p]
      placed[i].y = Items.byId[StarterLayout.items[s.p].i].size[2]
    end
  end
  return placed
end

local function ctxFor(zones, placed)
  local geo = Geometry.compute(Expansions.list, zones, Expansions, Building)
  return Geometry.ctx(geo, Items.byId, placed, GameConfig), geo
end

local function allZones()
  local z = {}
  for _, e in ipairs(Expansions.list) do z[e.id] = true end
  return z
end

test("xp curve", function()
  expect(Formulas.xpForLevel(1) == 50, "level 1 needs 50 xp")
  expect(Formulas.xpForLevel(10) == 1991, "level 10 xp " .. Formulas.xpForLevel(10))
  local lvl, xp, gained = Formulas.addXp(1, 0, 250)
  expect(lvl == 3 and gained == 2, "two levels gained")
  expect(xp == 48, "remaining xp " .. xp)
end)

test("mastery and prices", function()
  expect(Formulas.masteryLevel(0) == 0 and Formulas.masteryLevel(100) == 2 and Formulas.masteryLevel(10000) == 5)
  expect(Formulas.dishPrice(40, 0, 1) == 40)
  expect(Formulas.dishPrice(100, 500, 1.3) == 150, "price " .. Formulas.dishPrice(100, 500, 1.3))
  expect(Formulas.demandFactor(1.3) < Formulas.demandFactor(1) and Formulas.demandFactor(0.7) > 1)
end)

test("review and tip ranges", function()
  for _, p in ipairs({ 0, 0.3, 0.6, 1 }) do
    local s = Formulas.review({ patienceLeft = p, ambienceTier = 4, comfort = 5, fresh = true })
    expect(s >= 1 and s <= 5, "stars in range")
  end
  expect(Formulas.review({ left = true }) == 1)
  expect(Formulas.review({ patienceLeft = 1, ambienceTier = 4, comfort = 5, fresh = true }) == 5, "best case gives 5 stars")
  expect(Formulas.tip(100, { patienceLeft = 1, customerTip = 1 }) == 15)
end)

test("grid snapping 1 / 5 / 10", function()
  local x, z = Grid.snapFloor(1.3, 2.7, 1.6, 1.6, 0, 1)
  expect(near(x, 1.8) and near(z, 2.8), "1-stud snap " .. x .. "," .. z)
  x, z = Grid.snapFloor(7, 7, 2, 2, 0, 5)
  expect(near(x, 6) and near(z, 6), "5-stud snap " .. x .. "," .. z)
  x, z = Grid.snapFloor(13, -4, 4, 3, 90, 10)
  local ew, ed = Grid.aabb(4, 3, 90)
  expect(near(ew, 3) and near(ed, 4), "rotated aabb")
  expect(near((x - ew / 2) % 10, 0) and near((z - ed / 2) % 10, 0), "10-stud corner on grid")
end)

test("footprint overlap", function()
  local a = Footprint.new(0, 0, 2, 2, 0)
  expect(Footprint.overlaps(a, Footprint.new(1.5, 0, 2, 2, 0)))
  expect(not Footprint.overlaps(a, Footprint.new(2, 0, 2, 2, 0)), "touching is allowed")
  expect(Footprint.overlaps(a, Footprint.new(2.2, 0, 2, 2, 45)), "rotated overlap")
end)

test("walls of the base restaurant", function()
  local _, geo = ctxFor({ zone_base = true }, {})
  local walls = geo.walls[0].walls
  expect(#walls > 6, "walls generated")
  for _, w in ipairs(walls) do
    if w.axis == "z" and w.line == 0 then
      expect(not (w.a < 0 and w.b > 0), "entrance is open")
    end
  end
  local kitchenDining = false
  for _, w in ipairs(walls) do
    if w.axis == "z" and w.line == 32 and w.a < 10 and w.b > -10 then kitchenDining = true end
  end
  expect(not kitchenDining, "no wall between dining and kitchen")
end)

test("starter layout is valid", function()
  local placed = starterPlaced()
  local ctx = ctxFor({ zone_base = true }, placed)
  for i, e in ipairs(placed) do
    local others = {}
    for j, o in ipairs(placed) do if j ~= i then table.insert(others, o) end end
    ctx.placed = others
    local req = table.clone(e)
    local ok, reason = Placement.validate(ctx, req, true)
    expect(ok, "starter item " .. e.i .. " invalid: " .. tostring(reason))
  end
  ctx.placed = placed
  local ok, reason = Placement.pathOk(ctx, placed)
  expect(ok, "starter layout path: " .. tostring(reason))
end)

test("placing new objects", function()
  local placed = starterPlaced()
  local ctx = ctxFor({ zone_base = true }, placed)
  local ok, reason = Placement.validate(ctx, { i = "bamboo_pot", x = 12, z = 4, r = 0, f = 0, s = "f" })
  expect(ok, "decor in the dining room: " .. tostring(reason))
  ok = Placement.validate(ctx, { i = "stool_wood", x = 0, z = 40, r = 0, f = 0, s = "f" })
  expect(not ok, "stools are not allowed in the kitchen")
  ok = Placement.validate(ctx, { i = "bamboo_pot", x = 0, z = 1, r = 0, f = 0, s = "f" })
  expect(not ok, "the entrance must stay free")
  ok = Placement.validate(ctx, { i = "bamboo_pot", x = -9, z = 27.8, r = 0, f = 0, s = "f" })
  expect(not ok, "overlap with a stool")
  ok, reason = Placement.validate(ctx, { i = "kakejiku", x = -35.4, y = 6, z = 6, r = 0, f = 0, s = "w" })
  expect(ok, "scroll on the west wall: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "chochin_red", x = 10, z = 8, r = 0, f = 0, s = "c" })
  expect(ok, "ceiling lantern: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "daruma", x = -17.5, z = 30.05, r = 0, f = 0, s = "t", p = "p3" })
  expect(ok, "daruma on the counter: " .. tostring(reason))
  -- wall of counters closing the dining room off from the kitchen must be refused
  local blockers = table.clone(placed)
  local _ = blockers
  ok = Placement.validate(ctx, { i = "counter_straight", x = 17.5, z = 30.05, r = 0, f = 0, s = "f" })
  expect(ok, "a counter next to the others is fine")
end)

test("full restaurant geometry", function()
  local placed = starterPlaced()
  local ctx, geo = ctxFor(allZones(), placed)
  expect(geo.walls[1] ~= nil and geo.walls[2] ~= nil, "upper floors")
  local ok, reason = Placement.pathOk(ctx, placed)
  expect(ok, "path with every zone: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "table_4", x = 0, z = 8, r = 0, f = 1, s = "f" })
  expect(ok, "table on the second floor: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "sakura_tree", x = -12, z = 74, r = 0, f = 0, s = "f" })
  expect(ok, "tree in the garden: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "zashiki_table", x = -84, z = 72, r = 0, f = 0, s = "f" })
  expect(ok, "VIP table in the tatami room: " .. tostring(reason))
end)

test("ambience", function()
  local placed = starterPlaced()
  local a = Ambience.compute(placed, Items.byId, Surfaces.byId, {}, 0, Sets.list)
  expect(a.points > 0 and a.tier == 0, "starter ambience " .. a.points)
  local many = {}
  for k = 1, 10 do table.insert(many, { i = "bonsai_pine" }) end
  local b = Ambience.compute(many, Items.byId, Surfaces.byId, {}, 0, Sets.list)
  expect(b.points < 70, "diminishing returns")
end)

test("config integrity", function()
  for _, r in ipairs(Recipes.list) do
    for _, g in ipairs(r.ing) do expect(Ingredients.byId[g], r.id .. " uses unknown " .. g) end
    if r.broth then expect(Ingredients.byId[r.broth].storage == "broth", r.id .. " broth") end
    for _, s in ipairs(r.steps) do expect(GameConfig.Steps[s], r.id .. " unknown step " .. s) end
    expect(r.license or r.city, r.id .. " has no unlock")
    if r.license then expect(Licenses.byId[r.license], r.id .. " license") end
  end
  for _, l in ipairs(Licenses.list) do
    for _, rid in ipairs(l.recipes) do expect(Recipes.byId[rid] and Recipes.byId[rid].license == l.id, l.id .. " -> " .. rid) end
  end
  for _, ing in ipairs(Ingredients.list) do expect(Licenses.byId[ing.license], ing.id .. " license") end
  for _, it in ipairs(Items.list) do
    expect(it.size and #it.size == 3, it.id .. " size")
    expect(Placement.PlaceCode[it.place], it.id .. " place")
    if it.license then expect(Licenses.byId[it.license], it.id .. " license") end
  end
  for _, s in ipairs(StarterLayout.items) do expect(Items.byId[s.i], "starter " .. s.i) end
end)

test("blocking the way to the kitchen is refused", function()
  local placed = starterPlaced()
  local ctx = ctxFor({ zone_base = true }, placed)
  local layout = table.clone(placed)
  -- close both gaps beside the counter (x -36..-24 and 16..36) with 3-stud modules
  local function add(i, x)
    table.insert(layout, { u = "blk" .. #layout, i = i, x = x, z = 30.05, r = 0, f = 0, s = "f" })
  end
  for x = -34.5, -25.5, 3 do add("counter_straight", x) end
  for x = 17.5, 29.5, 3 do add("counter_straight", x) end
  add("counter_straight", 32.5)
  add("counter_end", 35)
  local ok = Placement.pathOk(ctx, layout)
  expect(not ok, "a closed counter must block the kitchen")
  -- a 1.6 stud gap is too narrow, a wide opening keeps the kitchen reachable
  table.remove(layout)
  expect(not Placement.pathOk(ctx, layout), "1.6 studs is too narrow")
  table.remove(layout)
  ok = Placement.pathOk(ctx, layout)
  expect(ok, "an opening keeps the kitchen reachable")
end)

test("wall objects need an inside wall", function()
  local ctx = ctxFor({ zone_base = true }, starterPlaced())
  local ok = Placement.validate(ctx, { i = "kakejiku", x = -36.6, y = 6, z = 6, r = 0, f = 0, s = "w" })
  expect(not ok, "the outside of the building is not a valid wall")
  ok = Placement.validate(ctx, { i = "kakejiku", x = 0, y = 6, z = 0.55, r = 0, f = 0, s = "w" })
  expect(not ok, "not over the entrance")
end)

test("renovations are cosmetic and map to detail styles", function()
  local count = 0
  for _, e in ipairs(Expansions.list) do
    if e.reno then
      count = count + 1
      expect(e.cosmetic, e.id .. " must be cosmetic")
      expect(not e.zones and not e.openings and not e.stairs, e.id .. " must not change the building")
      expect(e.reno == "exterior" or e.reno == "interior" or e.reno == "furniture", e.id .. " group")
      for _, r in ipairs(e.requires) do expect(Expansions.byId[r], e.id .. " requires " .. r) end
    end
  end
  expect(count >= 13, "renovation list")
  local none = Expansions.styles({ zone_base = true })
  expect(next(none) == nil, "the starting restaurant has no detail styles")
  local some = Expansions.styles({ zone_base = true, reno_counter = true, reno_tableware = true })
  expect(some.counter and some.tableware and not some.kitchen, "owned styles only")
  local all = Expansions.allStyles()
  for _, k in ipairs({ "counter", "kitchen", "tableware", "furnish" }) do expect(all[k], "style " .. k) end
  -- geometry is identical with or without renovations
  local plain = Geometry.compute(Expansions.list, { zone_base = true }, Expansions, Building)
  local reno = Geometry.compute(Expansions.list, { zone_base = true, reno_facade = true, reno_beams = true }, Expansions, Building)
  expect(#plain.zones == #reno.zones and #plain.openings == #reno.openings, "renovations do not add rooms")
end)

test("shelf slots are product grids, a box fills two slots", function()
  local function dims(n)
    local c, r = ShelfGrid.dims(n)
    return c .. "x" .. r
  end
  expect(dims(10) == "5x2" and dims(15) == "5x3" and dims(6) == "3x2" and dims(4) == "2x2", "grid shapes")
  expect(dims(20) == "5x4" and dims(12) == "4x3" and dims(8) == "4x2" and dims(5) == "5x1", "more grid shapes")
  local c, r = ShelfGrid.dims(7)
  expect(c * r >= 7 and c <= 5, "uneven counts still fit")
  -- every shelf ingredient: a full grid holds exactly half a box (no rounding surprises)
  for _, ing in ipairs(Ingredients.list) do
    if ing.storage == "shelf" or ing.storage == "fish" then
      local cols, rows = ShelfGrid.forIngredient(ing.units, GameConfig.BoxShelfSlots, 1)
      expect(cols * rows * GameConfig.BoxShelfSlots == ing.units, ing.id .. " box does not split into two full grids")
    end
  end
  -- the shelf upgrade adds rows
  local c1, r1 = ShelfGrid.forIngredient(20, 2, 1)
  local c2, r2 = ShelfGrid.forIngredient(20, 2, 1.75)
  expect(c1 == c2 and r2 > r1, "upgrade adds rows")
  -- the front row fills first, starting on the left of a player facing the shelf (+x)
  local x1, z1 = ShelfGrid.cell(1, 5, 2, 5, 2)
  local x2, z2 = ShelfGrid.cell(2, 5, 2, 5, 2)
  local x6, z6 = ShelfGrid.cell(6, 5, 2, 5, 2)
  expect(x1 > x2 and z1 == z2 and z6 > z1, "fill order")
end)

test("the first day is ramen only, locks name the license to buy", function()
  local owned = { lic_base = true }
  expect(Locks.station("ramen", owned, Recipes, Licenses) == nil, "ramen is open from the start")
  local sushi = Locks.station("sushi", owned, Recipes, Licenses)
  expect(sushi and sushi.level <= 3, "the sushi station names an early license")
  local rice = Locks.rice(owned, Recipes, Licenses)
  expect(rice ~= nil, "the rice cooker is locked at the start")
  owned[sushi.id] = true
  expect(Locks.station("sushi", owned, Recipes, Licenses) == nil, "buying it unlocks the station")
  -- only the ramen ingredients can be bought at the start
  for _, ing in ipairs(Ingredients.list) do
    if ing.license == "lic_base" then
      expect(ing.id == "noodles" or ing.id == "scallion" or ing.id == "naruto" or ing.id == "broth_shoyu", ing.id .. " on sale at the start")
    end
  end
end)

test("the shop says what can be bought, what is missing and what comes first", function()
  local w = { level = 1, yen = 1200, upgrades = {}, licenses = { lic_base = true }, zones = { zone_base = true }, staff = {}, ads = {}, stats = { days = 0 } }
  local shoes = Upgrades.byId.up_shoes
  local st = Shop.upgrade(w, shoes)
  expect(st.state == "buy" and st.price == shoes.costs[1], "shoes can be bought at level 1")
  w.yen = 400
  st = Shop.upgrade(w, shoes)
  expect(st.state == "poor" and st.missing == shoes.costs[1] - 400, "too expensive says how much is missing")
  st = Shop.upgrade(w, Upgrades.byId.up_knife)
  expect(st.state == "locked" and st.need.kind == "level" and st.need.level == Upgrades.byId.up_knife.levels[1], "the knife waits for a level")
  w.upgrades.up_cart = Upgrades.byId.up_cart.max
  expect(Shop.upgrade(w, Upgrades.byId.up_cart).state == "max", "an upgrade at its last level is max")
  -- an upgrade that needs a member of staff
  w.level = 50
  w.yen = 1e9
  st = Shop.upgrade(w, Upgrades.byId.up_autorestock)
  expect(st.state == "locked" and st.need.kind == "staff", "auto-restock needs a stocker")
  -- licenses: level, the license before, the rating
  for _, lic in ipairs(Licenses.list) do
    if #lic.requires > 0 and lic.requires[1] ~= "lic_base" then
      local s2 = Shop.license(w, lic, 5)
      expect(s2.state == "locked" and s2.need.kind == "license", lic.id .. " waits for " .. lic.requires[1])
      break
    end
  end
  for _, lic in ipairs(Licenses.list) do
    if (lic.rating or 0) > 0 then
      local deps = true
      for _, r in ipairs(lic.requires) do
        w.licenses[r] = true
      end
      local s3 = Shop.license(w, lic, lic.rating - 0.5)
      expect(deps and s3.state == "locked" and s3.need.kind == "rating", lic.id .. " waits for the rating")
      expect(Shop.license(w, lic, lic.rating).state == "buy", lic.id .. " with the rating")
      break
    end
  end
  expect(Shop.license(w, Licenses.byId.lic_base, 5).state == "owned", "the first license is owned")
  -- rooms need the rooms before them
  for _, e in ipairs(Expansions.list) do
    if #e.requires > 0 and e.requires[1] ~= "zone_base" then
      local s4 = Shop.expansion(w, e)
      expect(s4.state == "locked" and s4.need.kind == "zone", e.id .. " waits for " .. e.requires[1])
      break
    end
  end
  -- staff: free places and a single manager
  local slots = Shop.staffSlots(w, StaffCfg, GameConfig.MaxStaff)
  expect(slots == StaffCfg.BaseSlots, "base staff slots " .. slots)
  local first = StaffCfg.list[1]
  expect(Shop.hire(w, first, slots).state == "buy", "a free place to hire")
  for i = 1, slots do
    table.insert(w.staff, { role = first.id, lvl = 1 })
  end
  st = Shop.hire(w, first, slots)
  expect(st.state == "locked" and st.need.kind == "slots", "a full team cannot hire")
  -- adverts run for one day
  w.ads.ad_flyers = 1
  expect(Shop.ad(w, Ads.byId.ad_flyers).state == "active", "today's advert is active")
  -- the count per tab, and the order of the cards
  local total, tabs = Shop.buyable(w, { Upgrades = Upgrades, Ads = Ads, Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg, MaxStaff = GameConfig.MaxStaff }, 5)
  expect(total > 0 and total == tabs.upgrades + tabs.recipes + tabs.staff + tabs.rooms + tabs.reno, "buyable count adds up")
  local list = {
    { st = { state = "owned" }, order = 1 }, { st = { state = "locked", price = 5 }, order = 2 },
    { st = { state = "poor", price = 900 }, order = 3 }, { st = { state = "buy", price = 800 }, order = 4 }, { st = { state = "buy", price = 100 }, order = 5 },
  }
  Shop.sort(list)
  expect(list[1].order == 5 and list[2].order == 4 and list[3].order == 3 and list[4].order == 2 and list[5].order == 1, "buy first (cheapest first), then poor, locked, owned")
end)

test("the tutorial gift buys the first upgrade at once", function()
  -- the "buy" step of the tutorial needs a green price right after the first dish
  local w = { level = 1, yen = GameConfig.StartYen + TutorialCfg.ServeYen, upgrades = {}, licenses = { lic_base = true }, zones = { zone_base = true }, staff = {}, ads = {}, stats = { days = 0 } }
  local any = false
  for _, u in ipairs(Upgrades.list) do
    if Shop.upgrade(w, u).state == "buy" then
      any = true
    end
  end
  expect(any, "an upgrade is affordable with the start money and the gift")
  expect(TutorialCfg.DoneSakura > 0, "a last gift")
  for _, id in ipairs({ "restock", "dishes", "shop", "staff" }) do
    expect(TutorialCfg.Hints[id] ~= nil, "tip " .. id .. " configured")
  end
end)

test("each franchise asks for more than the one before", function()
  local prev = nil
  for i, st in ipairs(FranchiseCfg.Steps) do
    expect(FranchiseCfg.nextStep(i - 1) == st, "step " .. i)
    for _, z in ipairs(st.zones) do
      expect(Expansions.byId[z] ~= nil, "zone " .. z .. " exists")
      expect(Expansions.byId[z].lv <= st.level, z .. " is open by level " .. st.level)
    end
    if prev then
      expect(st.level > prev.level and st.rating >= prev.rating and #st.zones >= #prev.zones, "step " .. i .. " asks for more")
    end
    prev = st
  end
  expect(FranchiseCfg.nextStep(#FranchiseCfg.Steps) == nil, "no step after the last city")
  expect(#FranchiseCfg.Steps == #FranchiseCfg.list - 1, "one step for every city after Tokyo")
  -- the first helper comes early: a member of staff by level 5
  local first = math.huge
  for _, s in ipairs(StaffCfg.list) do
    first = math.min(first, s.lv)
  end
  expect(first <= 5, "first staff at level " .. first)
end)

test("retention and fair passes", function()
  local Monetization = require(Shared.Config.Monetization)
  local DailyRewards = require(Shared.Config.DailyRewards)
  -- the extra staff pass adds its slots on top of the rooms' slots, also at the cap
  local w = { level = 1, zones = { zone_base = true }, staff = {}, passes = {} }
  local base = Shop.staffSlots(w, StaffCfg, GameConfig.MaxStaff)
  w.passes.gp_extra_staff = true
  expect(Shop.staffSlots(w, StaffCfg, GameConfig.MaxStaff) == base + StaffCfg.PassSlots, "the pass adds " .. StaffCfg.PassSlots .. " slots")
  local all = { staff = {}, passes = {}, zones = {} }
  for _, e in ipairs(Expansions.list) do
    all.zones[e.id] = true
  end
  local full = Shop.staffSlots(all, StaffCfg, GameConfig.MaxStaff)
  expect(full == GameConfig.MaxStaff, "every room: the full team (" .. full .. ")")
  all.passes.gp_extra_staff = true
  expect(Shop.staffSlots(all, StaffCfg, GameConfig.MaxStaff) == GameConfig.MaxStaff + StaffCfg.PassSlots, "the pass still helps with every room")
  local gp = nil
  for _, p in ipairs(Monetization.GamePasses) do
    if p.id == "gp_extra_staff" then
      gp = p
    end
  end
  expect(gp ~= nil and gp.effect.staffSlots == StaffCfg.PassSlots, "the pass says what it gives")
  -- everybody earns while away (the safe makes it longer), and the team bonus has a cap
  local safe = Upgrades.byId.up_safe
  expect(safe.values[1] >= 1 and safe.pct[1] > 0, "offline earnings without the safe")
  for i = 2, #safe.values do
    expect(safe.values[i] > safe.values[i - 1] and safe.pct[i] > safe.pct[i - 1], "every safe level gives more")
  end
  expect(#safe.values == safe.max + 1 and #safe.pct == safe.max + 1, "a value for every safe level")
  expect(GameConfig.Coop.BonusPerHelper > 0 and GameConfig.Coop.MaxBonus >= GameConfig.Coop.BonusPerHelper, "a team bonus with a cap")
  -- the daily calendar: seven days, the last one the best
  expect(#DailyRewards.days == 7 and DailyRewards.days[7].item ~= nil, "a week of gifts with a present on day 7")
  expect(DailyRewards.PopupAfterTutorial > 0 and DailyRewards.PopupWait > 0, "the calendar opens by itself")
end)

test("wall decorations hang where the pointer is", function()
  local ctx = ctxFor({ zone_base = true }, starterPlaced())
  local walls = ctx.walls[0]
  local item = Items.byId.kakejiku
  local inside = { x = -20, z = 10 }
  -- the pointer on the inside face of the west wall
  local x, z, y = Placement.wallSpot(ctx, walls, { x = -35.6, y = 7, z = 6 }, { x = 1, y = 0, z = 0 }, inside, item.size, 1, 0)
  expect(x ~= nil, "a spot on the face")
  local ok, reason = Placement.validate(ctx, { i = "kakejiku", x = x, z = z, y = y, r = 0, f = 0, s = "w" })
  expect(ok, "hung on the face: " .. tostring(reason) .. " at " .. tostring(x) .. "," .. tostring(z) .. "," .. tostring(y))
  -- the pointer on the top of the wall (the build view looks down): the side you stand on
  x, z, y = Placement.wallSpot(ctx, walls, { x = -36.1, y = 14, z = 6.3 }, { x = 0, y = 1, z = 0 }, inside, item.size, 1, 0)
  ok, reason = Placement.validate(ctx, { i = "kakejiku", x = x, z = z, y = y, r = 0, f = 0, s = "w" })
  expect(ok, "hung from the top view: " .. tostring(reason))
  expect(math.abs(y - GameConfig.WallItemY) <= 1, "at the usual height: " .. tostring(y))
  -- standing outside, the outside of the building is not a wall for decorations
  x, z, y = Placement.wallSpot(ctx, walls, { x = -36.1, y = 14, z = 6.3 }, { x = 0, y = 1, z = 0 }, { x = -50, z = 6 }, item.size, 1, 0)
  ok = Placement.validate(ctx, { i = "kakejiku", x = x, z = z, y = y, r = 0, f = 0, s = "w" })
  expect(not ok, "not on the outside")
  -- the 5-stud grid keeps it on the wall too
  x, z, y = Placement.wallSpot(ctx, walls, { x = -35.6, y = 9, z = 13 }, { x = 1, y = 0, z = 0 }, inside, Items.byId.noren_red.size, 5, 0)
  ok, reason = Placement.validate(ctx, { i = "noren_red", x = x, z = z, y = y, r = 0, f = 0, s = "w" })
  expect(ok, "noren on the 5-stud grid: " .. tostring(reason))
  expect(Placement.wallSpot(ctx, walls, { x = 0, y = 1, z = 20 }, { x = 0, y = 1, z = 0 }, inside, item.size, 1, 0) == nil, "no wall near the middle of the room")
end)

test("upgrade tables are complete and prices stay within reach", function()
  for _, u in ipairs(Upgrades.list) do
    expect(#u.costs == u.max and #u.levels == u.max and #u.values == u.max + 1, u.id .. ": costs, levels and values match max")
    for i = 2, u.max do
      expect(u.levels[i] >= u.levels[i - 1] and u.costs[i] > u.costs[i - 1], u.id .. ": level " .. i .. " comes later and costs more")
    end
    if u.pct then
      expect(#u.pct == u.max + 1, u.id .. ": one percentage per level")
    end
  end
  -- what is new at every level: shop things (upgrade steps, licences, rooms, renovations, staff)
  -- and catalog items
  local dearest, any = {}, {}
  local function add(level, cost)
    dearest[level] = math.max(dearest[level] or 0, cost)
    any[level] = true
  end
  for _, u in ipairs(Upgrades.list) do
    for i = 1, u.max do
      add(u.levels[i], u.costs[i])
    end
  end
  for _, l in ipairs(Licenses.list) do
    add(l.level, l.cost)
  end
  for _, e in ipairs(Expansions.list) do
    if e.cost > 0 then
      add(e.lv, e.cost)
    end
  end
  for _, s in ipairs(StaffCfg.list) do
    add(s.lv, s.hire)
  end
  for _, it in ipairs(Items.list) do
    any[it.lv or 1] = true
  end
  for level = 2, 45 do
    expect(any[level], "something new at level " .. level)
  end
  -- the yen earned while climbing one level are about 8 per XP point (docs/03, section 6): from
  -- level 12 on, the dearest new thing of a level costs at most 3.5 levels of earnings
  for level = 12, 50 do
    local earn = 8 * Formulas.xpForLevel(level)
    if dearest[level] then
      expect(dearest[level] <= 3.5 * earn, "level " .. level .. ": ¥" .. dearest[level] .. " is more than 3.5 levels of earnings (¥" .. earn .. " each)")
    end
  end
end)

test("street windows: where they go and what they keep free", function()
  local W = Building.Windows
  local ctx, geo = ctxFor({ zone_base = true }, starterPlaced())
  local list = geo.windows[0]
  expect(#list == 6, "six windows in the street wall of the starting restaurant: " .. #list)
  local prev = nil
  for _, w in ipairs(list) do
    expect(w.axis == "z" and w.line == 0 and w.side == 1 and w.zone == "base_dining", "on the street wall, the room inside")
    expect(w.b - w.a >= W.MinWidth - 1e-6 and w.b - w.a <= W.MaxWidth + 1e-6, "width " .. (w.b - w.a))
    expect(w.a >= -36 + W.CornerMargin - 1e-6 and w.b <= 36 - W.CornerMargin + 1e-6, "wall kept at the corners")
    expect(w.b <= -4 - W.EntranceMargin + 1e-6 or w.a >= 4 + W.EntranceMargin - 1e-6, "wall kept beside the entrance")
    expect(w.sill == W.Sill and w.head == W.Head, "sill and head from the config")
    if prev and prev.b < w.a then
      expect(w.a - prev.b >= W.Pier - 1e-6 or w.a - prev.b > 6, "piers between windows")
    end
    prev = w
  end
  -- symmetric around the door
  expect(near(list[1].a, -list[6].b, 1e-6) and near(list[3].b, -list[4].a, 1e-6), "symmetric facade")
  -- kitchen and storage walls stay solid, so do the side walls
  for _, w in ipairs(list) do
    expect(w.zone ~= "base_kitchen" and w.zone ~= "base_storage", "no glass in work rooms")
  end
  -- buying the room next door never moves the windows that are already there
  local _, geo2 = ctxFor({ zone_base = true, zone_east = true }, starterPlaced())
  local base, east = 0, 0
  for _, w in ipairs(geo2.windows[0]) do
    if w.zone == "base_dining" then
      base = base + 1
      local same = false
      for _, o in ipairs(list) do
        if near(o.a, w.a, 1e-6) and near(o.b, w.b, 1e-6) then same = true end
      end
      expect(same, "base window kept at " .. w.a)
    elseif w.zone == "east_dining" then
      east = east + 1
    end
  end
  expect(base == 6 and east == 3, "east dining adds its own windows: " .. base .. " + " .. east)
  -- the second floor has a street front of its own (no entrance up there)
  local _, geo3 = ctxFor({ zone_base = true, zone_floor2 = true }, starterPlaced())
  expect(#(geo3.windows[1] or {}) >= 6, "windows upstairs")
  -- wall decorations: never over the glass, fine between and above the windows
  local w = list[4]
  local mid = (w.a + w.b) / 2
  local ok, reason = Placement.validate(ctx, { i = "noren_red", x = mid, y = 6, z = 0.55, r = 180, f = 0, s = "w" })
  expect(not ok and reason == "msg.place_window", "not over a window: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "fan_wall", x = mid, y = 12, z = 0.55, r = 180, f = 0, s = "w" })
  expect(ok, "above a window: " .. tostring(reason))
  local pier = (list[4].b + list[5].a) / 2
  ok, reason = Placement.validate(ctx, { i = "kakejiku", x = pier, y = 6, z = 0.55, r = 180, f = 0, s = "w" })
  expect(ok, "a scroll between two windows: " .. tostring(reason))
  ok, reason = Placement.validate(ctx, { i = "noren_red", x = -35.45, y = 6, z = 16, r = 270, f = 0, s = "w" })
  expect(ok, "the side walls are solid: " .. tostring(reason))
  -- every zone starts with the floor of its kind
  local byId = {}
  for _, z in ipairs(geo.zones) do byId[z.id] = z end
  expect(byId.base_kitchen.floorStyle == "floor_tiles" and byId.base_storage.floorStyle == "floor_concrete" and byId.base_dining.floorStyle == nil, "floors by area")
  expect(Surfaces.byId.floor_tiles and Surfaces.byId.floor_concrete and Surfaces.byId.floor_tiles.price == 0, "the area floors are free surfaces")
end)

test("time of day: a long golden afternoon, the lanterns lit for the evening", function()
  local L = require(Shared.Config.Lighting)
  local DayLight = require(Shared.Logic.DayLight)
  -- the sun follows the game clock and never goes back during the day
  local prev = -1
  for i = 0, 239 do
    local s = DayLight.sunClock(L, i / 10)
    expect(s >= prev - 1e-9, "the sun never goes back, at " .. i / 10)
    prev = s
  end
  expect(math.abs(DayLight.sunClock(L, 10) - 10) < 1e-9, "the morning is not stretched")
  expect(math.abs(DayLight.sunClock(L, 0)) < 1e-9 and math.abs(DayLight.sunClock(L, 24)) < 1e-9, "midnight is midnight")
  expect(DayLight.sunClock(L, 20) < 18 and DayLight.sunClock(L, 21.5) > 18.3, "the sun sets around 20:30 of the game clock")
  -- real seconds spent in each look over one day (the clock speeds of GameConfig.Day)
  local D = GameConfig.Day
  local secs, total = {}, 0
  local h, dt = 0, 1 / 60
  while h < 24 do
    local night = h >= D.NightFrom or h < D.NightTo
    local real = dt * (night and D.NightSecondsPerHour or D.SecondsPerHour)
    local a, b, k = DayLight.keys(L, DayLight.sunClock(L, h))
    local name = k < 0.5 and a or b
    secs[name] = (secs[name] or 0) + real
    total = total + real
    h = h + dt
  end
  local warm = (secs.golden or 0) + (secs.sunset or 0)
  expect(warm >= 200, "golden hour and sunset last at least 200 s, " .. warm)
  expect((secs.day or 0) >= 250, "a long bright day, " .. tostring(secs.day))
  expect((secs.night or 0) <= 0.2 * total, "a short night, " .. tostring(secs.night))
  -- lanterns lit in the evening and at night, off in the day
  expect(DayLight.lightsOn(L, DayLight.sunClock(L, 18)) and DayLight.lightsOn(L, DayLight.sunClock(L, 2)), "lights on in the evening and at night")
  expect(not DayLight.lightsOn(L, DayLight.sunClock(L, 12)) and not DayLight.lightsOn(L, DayLight.sunClock(L, 9)), "lights off in the day")
  -- the looks: the day at noon, the night at 2, blends in between, every look complete
  expect(math.abs(DayLight.look(L, 12).bright - L.Looks.day.bright) < 1e-9, "noon is the day look")
  expect(math.abs(DayLight.look(L, 2).bright - L.Looks.night.bright) < 1e-9, "2 am is the night look")
  local mid = DayLight.look(L, (L.Schedule[4][1] + L.Schedule[5][1]) / 2)
  expect(mid.bright < L.Looks.day.bright and mid.bright > L.Looks.golden.bright, "day and golden hour blend")
  local c = DayLight.look(L, 12).sun
  expect(#c == 3 and c[1] >= 0 and c[1] <= 1 and c[3] >= 0 and c[3] <= 1, "colours come out as r, g, b from 0 to 1")
  for name, look in pairs(L.Looks) do
    for _, key in ipairs({ "ambient", "outdoor", "sun", "bright", "sky", "horizon", "tint" }) do
      expect(look[key] ~= nil, name .. " has " .. key)
    end
  end
  for i, kf in ipairs(L.Schedule) do
    expect(L.Looks[kf[2]] ~= nil, "schedule look " .. kf[2] .. " exists")
    expect(i == 1 or kf[1] > L.Schedule[i - 1][1], "the schedule is in order")
  end
  expect(L.Grading.Saturation > 0.12, "livelier colours than before")
end)

test("short numbers for the HUD", function()
  local Format = require(Shared.Util.Format)
  expect(Format.short(999, "en") == "999", "small numbers keep every digit")
  expect(Format.short(9850, "en", 10000) == "9,850", "under the threshold: grouped digits, " .. Format.short(9850, "en", 10000))
  expect(Format.short(1200, "en") == "1.2K", "1.2K, " .. Format.short(1200, "en"))
  expect(Format.short(1000, "en") == "1K", "no trailing zeros, " .. Format.short(1000, "en"))
  expect(Format.short(3400000, "en") == "3.4M", "3.4M, " .. Format.short(3400000, "en"))
  expect(Format.short(5600000000, "en") == "5.6B", "5.6B, " .. Format.short(5600000000, "en"))
  expect(Format.short(12345, "it") == "12,3K", "Italian comma, " .. Format.short(12345, "it"))
  expect(Format.short(19999, "en") == "19.9K", "never rounded up, " .. Format.short(19999, "en"))
  expect(Format.short(999999, "en") == "999K", "999K, " .. Format.short(999999, "en"))
  expect(Format.short(-2500, "en") == "-2.5K", "negative, " .. Format.short(-2500, "en"))
  expect(Format.yenShort(4560000, "en") == "¥4.56M", "yen, " .. Format.yenShort(4560000, "en"))
end)

test("rare bowls roll rarest first and pay more", function()
  local Rarity = require(Shared.Logic.Rarity)
  local list = GameConfig.RareBowls
  expect(#list >= 2 and list[1].chance < list[2].chance, "the rarest comes first")
  expect(Rarity.roll(list, 0) == list[1].id, "a very low roll is the rarest")
  expect(Rarity.roll(list, list[1].chance + 0.0001) == list[2].id, "then the next one")
  expect(Rarity.roll(list, 0.999) == nil, "most bowls are normal")
  local total = 0
  for _, e in ipairs(list) do
    total = total + e.chance
    expect(e.pay > 1 and e.xp >= 1, e.id .. " pays more")
  end
  expect(total < 0.15, "rare bowls stay rare, " .. total)
  expect(Rarity.of(list, "gold") ~= nil and Rarity.of(list, nil) == nil and Rarity.of(list, "nope") == nil, "lookup by id")
end)

test("a crate of rare ingredients: a fixed order, the same rainbow bowls in every crate", function()
  local Rarity = require(Shared.Logic.Rarity)
  local Monetization = require(Shared.Config.Monetization)
  local crate = Monetization.RareCrate
  local size = nil
  for _, p in ipairs(Monetization.Products) do
    if p.id == "dp_rare" then
      size = p.effect.rare
    end
  end
  expect(size ~= nil and size % crate.Every == 0, "the crate holds whole runs of " .. crate.Every)
  expect(GameConfig.RareBowls[1].id == crate.Special or GameConfig.RareBowls[2].id == crate.Special, "the special bowl is a rare bowl")
  local function cook(left, n)
    local seen = {}
    for _ = 1, n do
      local r = Rarity.crate(left, crate)
      seen[r] = (seen[r] or 0) + 1
      left = left - 1
    end
    return seen, left
  end
  -- one crate: the first dish is the special one, then one every Every
  expect(Rarity.crate(size, crate) == crate.Special, "the first dish of a crate is special")
  expect(Rarity.crate(size - 1, crate) == crate.Base, "the second is the base rarity")
  local seen, left = cook(size, size)
  expect(left == 0 and seen[crate.Special] == size / crate.Every and seen[crate.Base] == size - size / crate.Every, "one crate: " .. tostring(seen[crate.Special]) .. " special")
  expect(Rarity.crate(0, crate) == nil and Rarity.crate(nil, crate) == nil, "an empty crate: normal bowls")
  -- a second crate bought while one lasts: still the same number of special bowls in all
  for used = 0, size - 1 do
    local a, rest = cook(size, used)
    local b = cook(rest + size, rest + size)
    local special = (a[crate.Special] or 0) + (b[crate.Special] or 0)
    expect(special == 2 * size / crate.Every, "two crates after " .. used .. " dishes: " .. special .. " special")
  end
end)

test("daily streak: every whole week makes the gifts bigger, a missed day starts again", function()
  local DailyRewards = require(Shared.Config.DailyRewards)
  local n = #DailyRewards.days
  local today = 20000
  local day, weeks = Formulas.nextStreak({ streak = 0, last = 0, weeks = 0 }, today, n)
  expect(day == 1 and weeks == 0, "a first claim: day 1")
  day, weeks = Formulas.nextStreak({ streak = 3, last = today - 1, weeks = 0 }, today, n)
  expect(day == 4 and weeks == 0, "the next day: day 4")
  day, weeks = Formulas.nextStreak({ streak = n, last = today - 1, weeks = 0 }, today, n)
  expect(day == 1 and weeks == 1, "after day " .. n .. ": day 1 of the second week")
  day, weeks = Formulas.nextStreak({ streak = n, last = today - 1, weeks = 2 }, today, n)
  expect(day == 1 and weeks == 3, "a fourth week")
  day, weeks = Formulas.nextStreak({ streak = 5, last = today - 2, weeks = 3 }, today, n)
  expect(day == 1 and weeks == 0, "a missed day: day 1, week 0")
  day, weeks = Formulas.nextStreak({ streak = 2, last = today - 1 }, today, n)
  expect(day == 3 and weeks == 0, "an old save without weeks")
  local bonus, maxWeeks = DailyRewards.WeekBonus, DailyRewards.MaxWeeks
  expect(Formulas.streakMult(0, bonus, maxWeeks) == 1, "the first week: plain gifts")
  expect(math.abs(Formulas.streakMult(1, bonus, maxWeeks) - (1 + bonus)) < 1e-9, "the second week: +" .. bonus * 100 .. "%")
  expect(math.abs(Formulas.streakMult(maxWeeks + 5, bonus, maxWeeks) - (1 + maxWeeks * bonus)) < 1e-9, "a cap")
  expect(Formulas.streakMult(nil, bonus, maxWeeks) == 1, "no weeks saved")
  expect(1 + maxWeeks * bonus <= 2, "at most double gifts")
end)

test("the group bonus and the passes multiply the income", function()
  local Rewards = require(Shared.Config.Rewards)
  local g = Rewards.Group
  expect(g.Bonus > 0 and g.Bonus <= 0.1 and g.Yen > 0 and g.Sakura > 0, "a small bonus and a gift")
  expect(Formulas.incomeMultiplier({}) == 1, "nothing: x1")
  expect(math.abs(Formulas.incomeMultiplier({ groupBonus = g.Bonus }) - (1 + g.Bonus)) < 1e-9, "the group bonus")
  local m = Formulas.incomeMultiplier({ franchiseStars = 2, yenPerStar = 0.25, passMult = 2, groupBonus = 0.05 })
  expect(math.abs(m - 1.5 * 2 * 1.05) < 1e-9, "stars, passes and group together: " .. m)
  -- launch codes are upper case words and give something
  for code, r in pairs(Rewards.Codes) do
    expect(code == code:upper() and ((r.yen or 0) > 0 or (r.sakura or 0) > 0), "code " .. code)
  end
end)

test("rush hour brings customers more often, the golden sign makes tips bigger", function()
  local Monetization = require(Shared.Config.Monetization)
  local k = Monetization.RushCustomers
  expect(k > 1 and Monetization.GoldenTips > 1, "both boosts help")
  local plain = Formulas.customerInterval(12, 2, 0.5, false, 0.6, false)
  local rush = Formulas.customerInterval(12, 2, 0.5, false, 0.6, k)
  expect(math.abs(plain / rush - k) < 1e-9, "customers come " .. k .. " times as often: " .. plain .. " / " .. rush)
  expect(Formulas.customerInterval(12, 2, 0.5, false, 0.6, true) == Formulas.customerInterval(12, 2, 0.5, false, 0.6, 2), "true means twice as often")
  expect(Formulas.customerInterval(1, 2, 3, true, 0.6, k) >= 1, "never faster than half the shortest interval")
end)

test("the Robux and sakura catalogue: unique ids, an icon and a text for each", function()
  local Monetization = require(Shared.Config.Monetization)
  local Cosmetics = require(Shared.Config.Cosmetics)
  local Signs = require(Shared.Config.Signs)
  local en = require(Shared.Locale.en)
  local it = require(Shared.Locale.it)
  local seen = {}
  local function entry(e, prefix, descPrefix)
    expect(not seen[e.id], "duplicate id " .. e.id)
    seen[e.id] = true
    expect(type(e.icon) == "string" and #e.icon > 0, e.id .. " has no icon")
    for _, key in ipairs({ prefix .. e.id, descPrefix .. e.id }) do
      expect(en[key] ~= nil and it[key] ~= nil, "missing text " .. key)
    end
  end
  for _, gp in ipairs(Monetization.GamePasses) do
    entry(gp, "gp.", "gpdesc.")
    expect(type(gp.assetId) == "number" and type(gp.effect) == "table", gp.id .. " needs assetId and effect")
    for id in pairs(gp.effect.items or {}) do
      expect(Items.byId[id] ~= nil, gp.id .. " gives an unknown item " .. id)
    end
  end
  for _, p in ipairs(Monetization.Products) do
    entry(p, "dp.", "dpdesc.")
    expect(type(p.productId) == "number" and (p.group == "boost" or p.group == "yen" or p.group == "sakura"), p.id .. " needs productId and a tab")
  end
  -- what a pass gives is a speed-up or a look, never something only payers can do
  local relaunch = { "gp_double_yen", "gp_auto_cook", "gp_vip", "gp_fast_kitchen" }
  for i, id in ipairs(relaunch) do
    expect(Monetization.GamePasses[i].id == id, "the four passes of the plan come first: " .. id)
  end
  expect(Monetization.BoostX2 == 2, "the boost doubles the income")
  for _, list in ipairs({ Cosmetics.Bowls, Cosmetics.Signs, Cosmetics.Themes }) do
    for _, c in ipairs(list) do
      entry(c, "cos.", "cosdesc.")
      expect(Cosmetics.ById[c.id] == c and type(c.sakura) == "number", c.id .. " is indexed with a price")
    end
  end
  expect(Cosmetics.Bowls[1].id == Cosmetics.DefaultBowl and Cosmetics.Bowls[1].sakura == 0, "the classic bowls are free")
  expect(Cosmetics.Themes[1].id == Cosmetics.DefaultTheme and Cosmetics.Themes[1].sakura == 0, "no theme is free")
  -- every premium sign look is sold, and only those
  for _, st in ipairs(Signs.Styles) do
    local sold = Cosmetics.ById[st.id] ~= nil
    expect(sold == (st.premium == true), "sign look " .. st.id .. (st.premium and " is not sold" or " should be free"))
    expect(en["sign.style_" .. st.id] ~= nil and it["sign.style_" .. st.id] ~= nil, "missing text sign.style_" .. st.id)
  end
end)

test("signs are always readable: letters too close to their board take a readable colour", function()
  local Signs = require(Shared.Config.Signs)
  local SignColors = require(Shared.Logic.SignColors)
  local rgb = SignColors.rgb
  expect(math.abs(SignColors.contrast(rgb("#000000"), rgb("#FFFFFF")) - 21) < 0.01, "black on white is 21")
  expect(math.abs(SignColors.contrast(rgb("#D4A23C"), rgb("#D4A23C")) - 1) < 1e-9, "a colour on itself is 1")
  -- gold letters on the gilded board, dark ones on the rainbow neon: replaced
  expect(not SignColors.readable(Signs, "gold", "hinoki", "gold"), "gold on gold cannot be read")
  expect(SignColors.text(Signs, "gold", "hinoki", "gold") == "ink", "gold on gold becomes ink")
  expect(SignColors.text(Signs, "rainbow", "hinoki", "black") == "cream", "black on the rainbow board becomes cream")
  expect(SignColors.text(Signs, "rainbow", "hinoki", "sakura") == "sakura", "pink glows on the rainbow board")
  -- the classic sign stays as it is, and so does a good choice
  expect(SignColors.text(Signs, Signs.Default.style, Signs.Default.board, Signs.Default.text) == Signs.Default.text, "the classic sign")
  expect(SignColors.text(Signs, "wood", "red", "gold") == "gold", "gold on red")
  expect(SignColors.text(Signs, "wood", "red", "wood") ~= "wood", "brown on red is replaced")
  -- neon darkens its board: white letters on a white neon board still show
  expect(SignColors.readable(Signs, "neon", "white", "white"), "white neon on its dark board")
  -- for every look and board: some colours can be picked, and the replacement can always be read
  for _, st in ipairs(Signs.Styles) do
    for _, b in ipairs(Signs.Colors) do
      local n = 0
      for _, c in ipairs(Signs.Colors) do
        if SignColors.readable(Signs, st.id, b.id, c.id) then
          n = n + 1
        end
        local shown = SignColors.text(Signs, st.id, b.id, c.id)
        expect(SignColors.readable(Signs, st.id, b.id, shown), st.id .. "/" .. b.id .. ": " .. shown .. " cannot be read")
      end
      expect(n >= 5, st.id .. " on " .. b.id .. ": only " .. n .. " colours")
    end
  end
  -- the giant sign on the roof: a black board
  expect(SignColors.pick(Signs, rgb(Signs.RoofFace), "ink") == "cream", "dark letters on the roof sign glow cream")
  expect(SignColors.pick(Signs, rgb(Signs.RoofFace), "red") == "red", "red glows on the roof sign")
end)

test("mission chain: valid, in level order, feasible and fully translated", function()
  local Missions = require(Shared.Config.Missions)
  local MissionLogic = require(Shared.Logic.Missions)
  local en = require(Shared.Locale.en)
  local it = require(Shared.Locale.it)
  local cfgs = { Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg }
  local seen, lastLv = {}, 0
  local slots, hires = StaffCfg.BaseSlots, 0
  for i, m in ipairs(Missions.list) do
    expect(not seen[m.id], "duplicate mission " .. m.id)
    seen[m.id] = true
    expect(m.lv >= lastLv, m.id .. " is out of level order")
    lastLv = m.lv
    expect((m.kind ~= nil) ~= (m.stat ~= nil), m.id .. " needs a kind or a stat")
    if m.stat == "license" then expect(Licenses.byId[m.of], m.id .. ": unknown licence") end
    if m.stat == "zone" then
      expect(Expansions.byId[m.of], m.id .. ": unknown room")
      slots = slots + (StaffCfg.SlotsByZone[m.of] or 0)
    end
    if m.stat == "hire" then
      expect(StaffCfg.byId[m.of], m.id .. ": unknown staff role")
      hires = hires + 1
      -- the rooms of the earlier missions give the free place this helper needs
      expect(hires <= slots, m.id .. ": no free staff place (" .. hires .. " helpers, " .. slots .. " places)")
    end
    local need = MissionLogic.needLevel(m, cfgs)
    expect(need == nil or need <= m.lv, m.id .. " is meant for level " .. m.lv .. " but needs " .. tostring(need))
    local key = MissionLogic.text(m, nil)
    expect(en[key] and it[key], "missing text " .. key)
    local yen = MissionLogic.reward(m, i, Missions)
    expect(yen > 0, m.id .. " gives nothing")
  end
  -- rewards grow with the level, every fifth mission gives Sakura tokens
  local y1 = MissionLogic.reward({ lv = 1 }, 1, Missions)
  local y10, s10 = MissionLogic.reward({ lv = 10 }, 10, Missions)
  expect(y1 == 40 and y10 > y1 * 20 and s10 == Missions.Sakura, "rewards " .. y1 .. " / " .. y10)
  -- old saves start at the first mission of their level; saved ids survive a reordered list
  expect(MissionLogic.startIndex(Missions.list, 1) == 1, "level 1 starts at the first mission")
  local i11 = MissionLogic.startIndex(Missions.list, 11)
  expect(Missions.list[i11].lv >= 11 and Missions.list[i11 - 1].lv < 11, "level 11 start")
  expect(MissionLogic.startIndex(Missions.list, 99) == #Missions.list + 1, "past the end")
  expect(MissionLogic.find(Missions.list, { id = Missions.list[5].id, i = 2 }) == 5, "found by id")
  expect(MissionLogic.find(Missions.list, { id = "gone", i = 3 }) == 3, "falls back to the index")
  -- progress: counted events, live state, franchise requirements
  local serve = Missions.byId.m_serve_5
  local p, target, done = MissionLogic.progress(serve, {}, 7)
  expect(p == 5 and target == 5 and done, "counted mission caps at its target")
  local w = { level = 4, licenses = { lic_base = true }, zones = { zone_base = true, zone_east = true }, roles = { staff_waiter = 1 }, items = { table = 1 }, ready = { have = 3, need = 5 } }
  expect(select(3, MissionLogic.progress(Missions.byId.m_zone_east, w)), "room owned")
  expect(not select(3, MissionLogic.progress(Missions.byId.m_lic_sashimi, w)), "licence missing")
  expect(select(3, MissionLogic.progress(Missions.byId.m_hire_waiter, w)), "waiter hired")
  expect(MissionLogic.value(Missions.byId.m_tables_2, w) == 1, "one table")
  local fp, ft = MissionLogic.progress(Missions.byId.m_franchise_ready, w)
  expect(fp == 3 and ft == 5, "franchise requirements 3/5")
  expect(MissionLogic.text(Missions.byId.m_vip_1, nil) == "mission.vip_one", "one VIP reads in the singular")
end)

test("counter seats: places in front of the counter, the starter layout, the shop card", function()
  local CounterSeats = require(Shared.Logic.CounterSeats)
  local cfg = GameConfig.CounterSeats
  local placed = starterPlaced()
  local places = CounterSeats.places(placed, Items.byId, cfg)
  local taken, total = CounterSeats.count(places)
  -- twelve straight modules, six stools to start (the ones by the stations)
  expect(total == 12 and taken == 6, "places " .. taken .. "/" .. total)
  -- every place is 2.75 studs in front of its module (the starter stools sit exactly there)
  for _, p in ipairs(places) do
    expect(near(p.z, 27.3, 1e-6), "place z " .. p.z)
  end
  local free = CounterSeats.free(places)
  expect(#free == 6, "six free places")
  -- the first free place is the one nearest a station (the sushi station at x -11)
  expect(near(free[1].x, -14.5, 1e-6), "first free place at x " .. free[1].x)
  -- a stool there fills it
  table.insert(placed, { u = "new", i = cfg.Item, x = free[1].x, z = free[1].z, r = 0, f = 0, s = "f" })
  local t2 = CounterSeats.count(CounterSeats.places(placed, Items.byId, cfg))
  expect(t2 == 7, "seven taken after a stool")
  -- the starter stools are valid seats of the same kind the card buys
  expect(Items.byId[cfg.Item].fn.type == "seat", "the card buys a seat")
  -- a turned counter: the place is on its -Z side, turned with it
  local turned = CounterSeats.places({ { u = "c", i = "counter_straight", x = 10, z = 10, r = 90, f = 0, s = "f" } }, Items.byId, cfg)
  expect(#turned == 1 and near(turned[1].x, 10 - 2.75, 1e-6) and near(turned[1].z, 10, 1e-6), "turned place " .. turned[1].x .. "," .. turned[1].z)
  -- a counter on the upper floor does not take a seat of the ground floor
  local upper = CounterSeats.places({
    { u = "c", i = "counter_straight", x = 0, z = 0, r = 0, f = 1, s = "f" },
    { u = "s", i = cfg.Item, x = 0, z = -2.75, r = 0, f = 0, s = "f" },
  }, Items.byId, cfg)
  expect(not upper[1].taken, "other floor")
  -- the shop card: the stool's price while a place is free, "max" when the counter is full
  local w = { yen = 1000, level = 1, placed = starterPlaced() }
  local st = Shop.counterSeat(w, Items, cfg)
  expect(st.state == "buy" and st.price == Items.byId[cfg.Item].price and st.taken == 6 and st.total == 12, "card " .. st.state)
  local SHOP = { Upgrades = Upgrades, Ads = Ads, Licenses = Licenses, Expansions = Expansions, Staff = StaffCfg, MaxStaff = GameConfig.MaxStaff, Items = Items, CounterSeats = cfg }
  local n1 = select(2, Shop.buyable(w, SHOP, 3)).upgrades
  for _, p in ipairs(CounterSeats.free(CounterSeats.places(w.placed, Items.byId, cfg))) do
    table.insert(w.placed, { u = "s" .. p.x, i = cfg.Item, x = p.x, z = p.z, r = 0, f = 0, s = "f" })
  end
  expect(Shop.counterSeat(w, Items, cfg).state == "max", "full counter")
  local n2 = select(2, Shop.buyable(w, SHOP, 3)).upgrades
  expect(n1 == n2 + 1, "the card counts on the shop's red dot while it can be bought")
  expect(Shop.counterSeat({ yen = 10, placed = starterPlaced() }, Items, cfg).state == "poor", "not enough yen")
end)
