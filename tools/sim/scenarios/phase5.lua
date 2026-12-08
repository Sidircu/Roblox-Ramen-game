-- Phase 5 (progression): the mission chain at the bottom of the screen (nothing to claim before it
-- is done, the reward, the next mission from zero, missions about the restaurant checked on their
-- own, Sakura tokens every fifth), the timed events (an urgent order and a VIP guest with a crown
-- both pay double and count for their missions), the food truck (a "for sale" sign on its spot,
-- bought, parked clear of the customers' paths, selling by itself only while open, the
-- restaurant's name on its roof) and the cashier who empties the tip jar.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local GameConfig = Sim.shared("Config.GameConfig")
local Missions = Sim.shared("Config.Missions")
local MissionLogic = Sim.shared("Logic.Missions")
local Expansions = Sim.shared("Config.Expansions")
local Recipes = Sim.shared("Config.Recipes")
-- no golden bowls by chance: the prices below must be exact
for _, e in ipairs(GameConfig.RareBowls) do
	e.chance = 0
end

local function indexOf(id)
	for i, m in ipairs(Missions.list) do
		if m.id == id then
			return i
		end
	end
	return nil
end

local function noticeSince(player, from, key)
	for i = from + 1, #Sim.notices do
		local n = Sim.notices[i]
		if n.player == player and n.key == key then
			return n
		end
	end
	return nil
end

------------------------------------------------------------------ the mission chain
local p = Sim.addPlayer({ name = "Mika" })
local d = Sim.waitFor(function()
	return S.Data.get(p)
end, 30)
task.wait(0.6)
local plot = S.Plots.ofPlayer(p)
Sim.check("a new player starts the chain at the first mission", d.meta.chain.i == 1 and d.meta.chain.id == Missions.list[1].id, tostring(d.meta.chain.id))
local yen0 = d.yen
Sim.fire(p, "ClaimMission")
task.wait(0.3)
Sim.check("a mission that is not done cannot be claimed", d.yen == yen0 and d.meta.chain.i == 1)
local mark = #Sim.notices
S.Meta.event(p, "serve", Missions.list[1].n)
task.wait(0.3)
Sim.check("serving the dishes completes the first mission", d.meta.chain.done == true and d.meta.chain.p == Missions.list[1].n, tostring(d.meta.chain.p))
Sim.check("the player is told it is done", noticeSince(p, mark, "msg.mission_done") ~= nil)
local reward = MissionLogic.reward(Missions.list[1], 1, Missions)
yen0 = d.yen
Sim.fire(p, "ClaimMission")
task.wait(0.3)
Sim.check("claiming pays the reward", d.yen - yen0 == reward, (d.yen - yen0) .. " for " .. reward)
Sim.check("the next mission starts from zero", d.meta.chain.i == 2 and d.meta.chain.id == Missions.list[2].id and d.meta.chain.n == 0 and not d.meta.chain.done)
yen0 = d.yen
Sim.fire(p, "ClaimMission")
task.wait(0.3)
Sim.check("the next mission cannot be claimed before it is done", d.yen == yen0 and d.meta.chain.i == 2)
-- a mission about the restaurant (reach level 3) is checked by the server on its own
local i3 = indexOf("m_level_3")
d.meta.chain = { i = i3, id = "m_level_3", n = 0, p = 0 }
d.level = 3
Sim.check("a mission about the restaurant is checked on its own", Sim.waitFor(function()
	return d.meta.chain.done == true
end, 10) == true)
d.level = 1
Sim.check("a mission whose state goes back is not done any more", Sim.waitFor(function()
	return d.meta.chain.done == nil
end, 10) == true)
-- the fifth mission gives Sakura tokens too
d.meta.chain = { i = 5, id = Missions.list[5].id, n = 0, p = 0 }
S.Meta.event(p, Missions.list[5].kind, Missions.list[5].n or 1)
local sakura0 = d.sakura
Sim.fire(p, "ClaimMission")
task.wait(0.3)
Sim.check("every fifth mission gives Sakura tokens", d.sakura - sakura0 == Missions.Sakura and d.meta.chain.i == 6, tostring(d.sakura - sakura0))

------------------------------------------------------------------ timed events
local function goTo(model)
	local pos = model:GetPivot().Position
	p.Character:PivotTo(CFrame.new(pos + Vector3.new(0, 0, -3)))
	task.wait(0.4)
end

-- cooks the order of a ticket and serves it; returns the sale and the recipe
local function cookAndServe(ticket)
	local recipe = Recipes.byId[ticket.recipe]
	local station = nil
	for _, e in ipairs(S.Entities.ofKind("station", plot)) do
		if e.item.fn.station == recipe.station then
			station = e
			break
		end
	end
	goTo(station.model)
	local presses = 0
	while (station.model:GetAttribute("Ready") or "") == "" and presses < 8 do
		Sim.fire(p, "Interact", station.uid, {})
		presses += 1
		task.wait(0.2)
		Sim.waitFor(function()
			return not station.model:GetAttribute("Busy")
		end, 10)
	end
	Sim.fire(p, "Interact", station.uid, {})
	task.wait(0.3)
	local cust = S.Entities.get(ticket.customer)
	if not cust then
		return 0, recipe
	end
	goTo(cust.model)
	local L = S.Economy.ledgerOf(plot)
	local before = L.sales
	Sim.fire(p, "Interact", cust.uid, {})
	task.wait(0.5)
	return L.sales - before, recipe
end

local function ticketWith(event)
	for _, t in ipairs(S.Cooking.ticketsOf(plot)) do
		if not event or t.event == event then
			return t
		end
	end
	return nil
end

-- an urgent order: marked, first on the bar, double pay when served in time
local first = Sim.waitFor(function()
	return ticketWith(nil)
end, 60)
Sim.check("an order comes in", first ~= nil)
mark = #Sim.notices
Sim.check("the newest order turns urgent", S.TimedEvents.urgent(plot) == true)
local urgent = ticketWith("urgent")
Sim.check("the urgent order is first on the bar", urgent ~= nil and S.Cooking.ticketsOf(plot)[1] == urgent)
Sim.check("everybody working there is told", noticeSince(p, mark, "msg.urgent_order") ~= nil)
local uc = urgent and S.Customers.active[urgent.customer]
Sim.check("the customer shows the countdown", uc ~= nil and uc.npc.model:GetAttribute("Event") == "urgent" and (uc.npc.model:GetAttribute("EventEnd") or 0) > workspace:GetServerTimeNow())
local counter0 = d.meta.chain.n
d.meta.chain = { i = indexOf("m_urgent_2"), id = "m_urgent_2", n = 0, p = 0 }
local sale, recipe = cookAndServe(urgent)
local price = S.Progression.priceOf(d, recipe)
local expected = math.floor(math.floor(price * GameConfig.TimedEvents.Urgent.Pay + 0.5) * S.Economy.multiplier(p) + 0.5)
Sim.check("an urgent order served in time pays double", sale == expected, string.format("sale %d, expected %d (price %d)", sale, expected, price))
Sim.check("it counts for the urgent mission", d.meta.chain.n == 1, tostring(d.meta.chain.n))
Sim.check("the served customer is a normal customer again", uc.event == nil and uc.npc.model:GetAttribute("Event") == nil)
local _ = counter0

-- an urgent order whose time runs out becomes a normal order again
local second = Sim.waitFor(function()
	return ticketWith(nil)
end, 90)
if second and S.TimedEvents.urgent(plot) then
	local c2 = S.Customers.active[ticketWith("urgent").customer]
	c2.eventEnd = workspace:GetServerTimeNow() - 1
	mark = #Sim.notices
	Sim.check("a late urgent order goes back to normal", Sim.waitFor(function()
		return c2.event == nil and ticketWith("urgent") == nil
	end, 5) == true)
	Sim.check("the team hears the time ran out", noticeSince(p, mark, "msg.urgent_missed") ~= nil)
end

-- a VIP guest: comes in wearing a crown, pays double for every dish, counts once
d.meta.chain = { i = indexOf("m_vip_1"), id = "m_vip_1", n = 0, p = 0 }
mark = #Sim.notices
local vipCame = Sim.waitFor(function()
	return S.TimedEvents.vip(plot)
end, 60)
Sim.check("a VIP guest walks in", vipCame == true)
Sim.check("the team is told a VIP guest is coming", noticeSince(p, mark, "msg.vip_coming") ~= nil)
local guest = nil
for _, c in pairs(S.Customers.active) do
	if c.plot == plot and c.cfg.guest then
		guest = c
	end
end
Sim.check("the guest wears a crown", guest ~= nil and guest.npc.model:FindFirstChild("Crown") ~= nil and guest.npc.model:GetAttribute("Event") == "vip")
local vipTicket = Sim.waitFor(function()
	return ticketWith("vip")
end, 120)
Sim.check("the guest's order is marked on the bar", vipTicket ~= nil)
if vipTicket then
	sale, recipe = cookAndServe(vipTicket)
	price = S.Progression.priceOf(d, recipe)
	expected = math.floor(math.floor(price * GameConfig.TimedEvents.Vip.Pay + 0.5) * S.Economy.multiplier(p) + 0.5)
	Sim.check("a VIP guest pays double", sale == expected, string.format("sale %d, expected %d (price %d)", sale, expected, price))
	Sim.check("serving the guest completes the VIP mission", d.meta.chain.n == 1 and Sim.waitFor(function()
		return d.meta.chain.done == true
	end, 5) == true, tostring(d.meta.chain.n))
end
-- the crown comes off when the body goes back to the pool
if guest then
	local model = guest.npc.model
	S.Npc.release(guest.npc)
	guest.npc = nil
	Sim.check("the crown comes off with the guest", model:FindFirstChild("Crown") == nil and model:GetAttribute("Event") == nil)
end

------------------------------------------------------------------ the food truck
local profile = S.Data.newProfile()
profile.level = 14
profile.yen = 500000
profile.meta.tutorial = -1
profile.zones.zone_east = true
profile.zones.zone_west = true
Sim.store("ds", "Profiles_v1").__data["u_5501"] = { data = profile }
local p2 = Sim.addPlayer({ userId = 5501, name = "Taro" })
local d2 = Sim.waitFor(function()
	return S.Data.get(p2) and S.Plots.ofPlayer(p2) and S.Data.get(p2)
end, 30)
Sim.check("the second profile loaded", d2 ~= nil)
local plot2 = S.Plots.ofPlayer(p2)
local O = plot2.origin
local truckCfg = Expansions.byId.zone_foodtruck
local spot = Vector3.new(O.X + truckCfg.spot.x, 0, O.Z + truckCfg.spot.z)
local shell = S.World.folders(plot2).shell
Sim.waitFor(function()
	return plot2.folder:GetAttribute("Ready")
end, 20)
local sign = nil
for _, m in ipairs(shell:GetChildren()) do
	if m:GetAttribute("Expansion") == "zone_foodtruck" then
		sign = m
	end
end
Sim.check("a for sale sign stands on the truck's spot", sign ~= nil and (Vector3.new(sign:GetPivot().Position.X, 0, sign:GetPivot().Position.Z) - spot).Magnitude < 4)
d2.meta.chain = { i = indexOf("m_zone_foodtruck"), id = "m_zone_foodtruck", n = 0, p = 0 }
local cost = truckCfg.cost
local yenBefore = d2.yen
Sim.fire(p2, "BuyExpansion", "zone_foodtruck")
Sim.check("the food truck is bought", Sim.waitFor(function()
	return d2.zones.zone_foodtruck == true
end, 10) == true and yenBefore - d2.yen >= cost)
local truck = Sim.waitFor(function()
	return S.World.folders(plot2).shell:FindFirstChild("FoodTruck")
end, 10)
Sim.check("the truck is parked on its spot", truck ~= nil and (Vector3.new(truck:GetPivot().Position.X, 0, truck:GetPivot().Position.Z) - spot).Magnitude < 1)
local signLeft = false
for _, m in ipairs(S.World.folders(plot2).shell:GetChildren()) do
	if m:GetAttribute("Expansion") == "zone_foodtruck" then
		signLeft = true
	end
end
Sim.check("the for sale sign is gone", not signLeft)
Sim.check("buying it completes its mission", Sim.waitFor(function()
	return d2.meta.chain.done == true
end, 5) == true)
-- the customers walk from the street to the door in a straight line: none of them passes through
-- the truck (its solid parts), whichever end of the street they come from
if truck then
	local worst = math.huge
	for _, part in ipairs(truck:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			local half = part.Size / 2
			local c = part.Position
			for _, sx in ipairs({ -95, -82, -70, 70, 95 }) do
				local a = Vector3.new(O.X + sx, 0, Expansions.StreetWalkZ)
				local b = Vector3.new(O.X + Expansions.Entrance.x, 0, Expansions.Entrance.z - 1)
				for k = 0, 40 do
					local q = a:Lerp(b, k / 40)
					local dx = math.max(math.abs(q.X - c.X) - half.X, 0)
					local dz = math.max(math.abs(q.Z - c.Z) - half.Z, 0)
					worst = math.min(worst, math.sqrt(dx * dx + dz * dz))
				end
			end
		end
	end
	Sim.check("the customers' way to the door passes clear of the truck", worst > 2, string.format("%.1f studs", worst))
	Sim.check("the hatch is where the coins pop", truck:FindFirstChild("Hatch", true) ~= nil)
end
local L2 = S.Economy.ledgerOf(plot2)
local salesBefore = L2.sales
local got = S.FoodTruck.sell(plot2)
local dearest = 0
for _, r in ipairs(S.Progression.menuRecipes(d2)) do
	dearest = math.max(dearest, S.Progression.priceOf(d2, r))
end
Sim.check("the truck sells a dish by itself", got > 0 and got <= math.ceil(dearest * GameConfig.FoodTruck.PriceMult * S.Economy.multiplier(p2)) + 1, got .. " (dearest dish " .. dearest .. ")")
Sim.check("its sales count in the day's sales", L2.sales - salesBefore >= got)
plot2.closed = true
Sim.check("a closed restaurant's truck does not sell", S.FoodTruck.sell(plot2) == 0)
plot2.closed = false
d2.sign.shown = "Neko Ramen"
S.World.paintSign(plot2)
local roofText = nil
local roof = truck and truck:FindFirstChild("RoofSign", true)
for _, l in ipairs(roof and roof:GetDescendants() or {}) do
	if l:IsA("TextLabel") then
		roofText = l.Text
	end
end
Sim.check("the truck's roof sign shows the restaurant's name", roofText == "Neko Ramen", tostring(roofText))

------------------------------------------------------------------ the cashier
Sim.fire(p2, "HireStaff", "staff_cashier")
local hired = Sim.waitFor(function()
	for _, s in ipairs(d2.staff) do
		if s.role == "staff_cashier" then
			return true
		end
	end
	return nil
end, 10)
Sim.check("a cashier is hired", hired == true)
local tipsBefore = L2.tips
local amount = GameConfig.Cashier.MinTips + 50
Sim.check("tips go into the jar", S.Economy.tipToJar(plot2, amount) == true)
Sim.check("the cashier empties the jar into the wallet", Sim.waitFor(function()
	return (d2.tipJar or 0) == 0
end, 90) == true and L2.tips - tipsBefore >= amount, string.format("jar %d, tips %d", d2.tipJar or 0, L2.tips - tipsBefore))
Sim.say(string.format("missions ok, urgent and VIP pay double, the truck sold for %d, the cashier brought %d", got, L2.tips - tipsBefore))
