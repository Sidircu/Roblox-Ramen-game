-- Rare bowls: with the golden chance forced to 1, the first dish cooked comes out golden. The cook
-- is told, the golden bowl travels in hand and onto the table, the sale pays the price x1.5 and the
-- experience is doubled.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local Recipes = Sim.shared("Config.Recipes")
local GameConfig = Sim.shared("Config.GameConfig")
local Rarity = Sim.shared("Logic.Rarity")
local gold = Rarity.of(GameConfig.RareBowls, "gold")
Sim.check("the golden bowl is configured", gold ~= nil and gold.pay > 1 and gold.xp > 1)
for _, e in ipairs(GameConfig.RareBowls) do
	e.chance = (e.id == "gold") and 1 or 0
end
local p = Sim.addPlayer({ name = "Lucky" })
local d = Sim.waitFor(function()
	return S.Data.get(p)
end, 30)
task.wait(0.6)
local plot = S.Plots.ofPlayer(p)

local function goTo(model)
	local pos = model:GetPivot().Position
	p.Character:PivotTo(CFrame.new(pos + Vector3.new(0, 0, -3)))
	task.wait(0.4)
end

local ticket = Sim.waitFor(function()
	return S.Cooking.ticketsOf(plot)[1]
end, 60)
Sim.check("an order comes in", ticket ~= nil)
if not ticket then
	return
end
local recipe = Recipes.byId[ticket.recipe]
local station
for _, e in ipairs(S.Entities.ofKind("station", plot)) do
	if e.item.fn.station == recipe.station then
		station = e
		break
	end
end
goTo(station.model)
local notesBefore = #Sim.notices
local presses = 0
while (station.model:GetAttribute("Ready") or "") == "" and presses < 8 do
	Sim.fire(p, "Interact", station.uid, {})
	presses += 1
	task.wait(0.2)
	Sim.waitFor(function()
		return not station.model:GetAttribute("Busy")
	end, 10)
end
local told = false
for i = notesBefore + 1, #Sim.notices do
	local n = Sim.notices[i]
	if n.player == p and n.key == "msg.rare_gold" then
		told = true
		Sim.check("the toast names the bonus", n.params and n.params.n == 50, tostring(n.params and n.params.n))
	end
end
Sim.check("the cook is told the bowl is golden", told)
Sim.fire(p, "Interact", station.uid, {})
task.wait(0.3)
Sim.check("the golden dish is in hand", p:GetAttribute("HandsKind") == "dish")
local heldModel = nil
for _, m in ipairs(p.Character and p.Character:GetChildren() or {}) do
	if m:GetAttribute("Held") then
		heldModel = m
	end
end
Sim.check("the bowl in hand looks golden", heldModel ~= nil and heldModel:GetAttribute("Rarity") == "gold", heldModel and tostring(heldModel:GetAttribute("Rarity")) or "nothing held")

local cust = S.Entities.get(ticket.customer)
Sim.check("the customer is still waiting", cust ~= nil)
goTo(cust.model)
local L = S.Economy.ledgerOf(plot)
local sales = L.sales
local xpBefore = d.level * 100000 + d.xp
local expectedPrice = math.floor(S.Progression.priceOf(d, recipe) * gold.pay + 0.5)
local expected = math.floor(expectedPrice * S.Economy.multiplier(p) + 0.5)
Sim.fire(p, "Interact", cust.uid, {})
task.wait(0.5)
Sim.check("the sale pays the golden price", L.sales - sales == expected, string.format("sale %d, expected %d (dish %d)", L.sales - sales, expected, S.Progression.priceOf(d, recipe)))
Sim.check("more experience for a golden bowl", d.level * 100000 + d.xp - xpBefore >= recipe.xp * gold.xp, string.format("+%d xp for a %d-xp dish", d.level * 100000 + d.xp - xpBefore, recipe.xp))
local onTable = nil
for _, m in ipairs(workspace:GetDescendants()) do
	if m:IsA("Model") and m:GetAttribute("Rarity") == "gold" and m ~= heldModel then
		onTable = m
		break
	end
end
Sim.check("a golden bowl sits on the table", onTable ~= nil)
Sim.say(string.format("golden bowl: %s sold for %d instead of %d", recipe.id, L.sales - sales, S.Progression.priceOf(d, recipe)))
