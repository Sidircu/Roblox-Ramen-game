-- A brand-new player on a phone plays the whole tutorial through the real client, doing only what
-- the old chef's card says: he waits by the door and leads the way to the kitchen, the order
-- comes, three presses cook it, the bowl is served, his gift lights the shop (the rest of the
-- screen dims around its button) and the first card buys a counter stool, the dirty bowl is
-- collected and washed, a gift of sakura, the first mission shown at the bottom, and he vanishes
-- in a puff of smoke. Checks the gifts, the chef, the analytics step and the two-minute goal;
-- then a one-time tip shows up after the tutorial and is not shown again.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local TutorialCfg = Sim.shared("Config.Tutorial")
local p = Sim.addPlayer({ name = "Newbie" })
Sim.startClient(p, "phone")
local t0 = Sim.now
local d = Sim.waitFor(function()
	return S.Data.get(p)
end, 30)
local C = Sim.waitFor(function()
	local core = Sim.clientRequire(p.PlayerScripts.Client.Core)
	return core.C.Data and core.C.Data.ready and core.C
end, 30)
Sim.check("the client is ready", C ~= nil)
local Tut = C.Tutorial
local plot = S.Plots.ofPlayer(p)
local function step()
	return Tut.currentId()
end
local function waitStep(id, timeout)
	return Sim.waitFor(function()
		return step() == id
	end, timeout or 30) ~= nil
end
local function use(model, hold)
	local pos = model:GetPivot().Position
	local from = pos + Vector3.new(0, 0, -3)
	p.Character:PivotTo(CFrame.lookAt(from, Vector3.new(pos.X, from.Y, pos.Z)))
	task.wait(0.6)
	return Sim.trigger(model, hold)
end
local banner = p.PlayerGui.RamenUI:FindFirstChild("Tutorial")
-- the first card waits for the loading screen, then stays long enough to be read
Sim.check("no tip before the tutorial", not (p.PlayerGui.RamenUI:FindFirstChild("Hint") and p.PlayerGui.RamenUI.Hint.Visible))
Sim.check("the tutorial starts after the loading screen", waitStep("welcome", 30) and banner ~= nil and banner.Visible and p.PlayerGui:FindFirstChild("Loading") == nil, tostring(step()))
local Locale = Sim.clientRequire(game:GetService("ReplicatedStorage").Shared.Locale)
local function bannerSays(key)
	local want = Locale.t(key)
	for _, d in ipairs(banner:GetDescendants()) do
		if d:IsA("TextLabel") and string.find(d.Text, want, 1, true) then
			return true
		end
	end
	return false
end
Sim.check("the welcome card speaks of the phone (the stick on the left)", bannerSays("tut.welcome_touch"))
local shownAt = Sim.now
-- the old chef: by the door, facing the street, his name and face on the card, his line in a bubble
local MentorCfg = TutorialCfg.Mentor
local mentor = S.Mentor.of(plot)
local doorPos = S.Plots.toWorld(plot, MentorCfg.Door.x, 0, MentorCfg.Door.z)
local function flat(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
Sim.check("the old chef waits by the door", mentor ~= nil and flat(mentor:GetPivot().Position, doorPos) < 3, mentor and tostring(mentor:GetPivot().Position) or "none")
Sim.check("he is tagged for the clients", mentor ~= nil and game:GetService("CollectionService"):HasTag(mentor, "Mentor") and mentor:GetAttribute("PlotId") == plot.id)
Sim.check("his name is on the card", bannerSays("tut.mentor_name"))
local view = banner:FindFirstChild("View", true)
Sim.waitFor(function()
	return view and #view:GetChildren() > 0
end, 3)
Sim.check("his face is on the card", view ~= nil and view:FindFirstChildOfClass("Model") ~= nil and view.CurrentCamera ~= nil)
local bubble = p.PlayerGui:FindFirstChild("MentorBubble")
Sim.check("he says hello in a bubble", Sim.waitFor(function()
	return bubble and bubble.Enabled and bubble.Adornee ~= nil and bubble.Adornee:IsDescendantOf(mentor)
end, 3) ~= nil)
local function veiled()
	local v = p.PlayerGui.RamenUI.HUD.Dock.Shop:FindFirstChild("Veil")
	return v ~= nil and v.BackgroundTransparency < 0.9
end
Sim.check("the HUD buttons dim while he talks", Sim.waitFor(veiled, 2) ~= nil)

-- 1-2: welcome, then the first order; every card stays a few seconds, even when already done
Sim.check("welcome moves on by itself", waitStep("order", 12))
Sim.check("the welcome card stayed to be read", Sim.now - shownAt >= TutorialCfg.WelcomeSeconds - 0.5, string.format("%.1f s", Sim.now - shownAt))
local orderAt = Sim.now
Sim.check("the order step ends when the customer orders", waitStep("cook", 60), tostring(step()))
Sim.check("the order card stayed on screen", Sim.now - orderAt >= TutorialCfg.MinStepSeconds - 0.3, string.format("%.1f s", Sim.now - orderAt))
Sim.check("the cook card speaks of the phone (tap the button)", bannerSays("tut.cook_touch"))
-- he walked to the kitchen: beside the ramen station, on the cook's side
Sim.check("the old chef goes to the kitchen", Sim.waitFor(function()
	local pos = mentor.Parent and mentor:GetPivot().Position
	return pos and S.Plots.toLocal(plot, pos).Z > 34
end, 15) ~= nil, tostring(mentor:GetPivot().Position))
local ticket = S.Cooking.ticketsOf(plot)[1]
local station
for _, e in ipairs(S.Entities.ofKind("station", plot)) do
	if e.item.fn.station == "ramen" then
		station = e
	end
end
-- 3-4: three presses, then pick it up
local presses = 0
while step() == "cook" and presses < 6 do
	use(station.model)
	presses += 1
	Sim.waitFor(function()
		return not station.model:GetAttribute("Busy")
	end, 10)
	task.wait(0.3)
end
Sim.check("three presses cook the ramen", step() == "take" and presses == 3, presses .. " presses, step " .. tostring(step()))
use(station.model)
-- a quick player serves at once, while "pick up the bowl" is still on screen (every card stays a
-- few seconds): the serving step must count it
Sim.check("the bowl is picked up", p:GetAttribute("HandsKind") == "dish" and step() == "take", tostring(step()))
-- 5: serve, then the gift and the shop
local yen = d.yen
local cust = S.Entities.get(ticket.customer)
use(cust.model)
Sim.check("served before its card showed", d.stats.dishes >= 1 and step() ~= "reward", tostring(step()))
Sim.check("serving at once still moves on to the gift", waitStep("reward", 12), tostring(step()))
Sim.waitFor(function()
	return d.meta.tutorialGifts.serve
end, 3)
Sim.check("the gift of yen arrives", d.meta.tutorialGifts.serve == true and d.yen >= yen + TutorialCfg.ServeYen, yen .. " -> " .. d.yen)
task.wait(0.5)
local hand = p.PlayerGui.RamenUI:FindFirstChild("PointerHand")
Sim.check("a hand points at the shop button", hand ~= nil and hand.Visible)
Sim.check("the shop's red dot is lit", p.PlayerGui.RamenUI.HUD.Dock.Shop:FindFirstChild("Badge", true) ~= nil and Sim.Gui.shown(p.PlayerGui.RamenUI.HUD.Dock.Shop:FindFirstChild("Badge", true)))
local function dimmed()
	local n = 0
	for _, f in ipairs(p.PlayerGui.RamenUI:GetChildren()) do
		if f.Name == "TutorialDim" and f.Visible then
			n += 1
		end
	end
	return n == 4
end
Sim.check("the rest of the screen dims around the shop button", dimmed())
Sim.check("the HUD buttons are not veiled on a button step", not veiled())
Sim.click(p.PlayerGui.RamenUI.HUD.Dock.Shop)
Sim.check("opening the shop moves on", waitStep("buy", 5), tostring(step()))
task.wait(0.6)
-- the hand points at the price of the "Counter stool" card
local seatCard
for _, b in ipairs(p.PlayerGui.RamenUI:GetDescendants()) do
	if b.Name == "CounterSeat" and Sim.Gui.shown(b) then
		seatCard = b
	end
end
local seatBuy = seatCard and seatCard:FindFirstChild("Buy", true)
local ring = p.PlayerGui.RamenUI:FindFirstChild("PointerRing")
Sim.check("the counter stool card is in the shop", seatBuy ~= nil)
Sim.check("the ring is around its price", seatBuy ~= nil and ring ~= nil and ring.Visible and math.abs(ring.AbsolutePosition.X - (seatBuy.AbsolutePosition.X - 6)) < 4, ring and tostring(ring.AbsolutePosition) or "none")
Sim.check("the screen dims around it", dimmed())
local CounterSeats = Sim.shared("Logic.CounterSeats")
local Items = Sim.shared("Config.Items")
local GameConfig = Sim.shared("Config.GameConfig")
local function seats()
	return (CounterSeats.count(CounterSeats.places(d.placed, Items.byId, GameConfig.CounterSeats)))
end
local before = seats()
Sim.click(seatBuy)
Sim.check("buying moves on", waitStep("collect", 5), tostring(step()))
Sim.check("a stool was added at the counter", seats() == before + 1, before .. " -> " .. seats())
Sim.check("the shop closes to show the new stool", C.UI.current ~= "Shop", tostring(C.UI.current))
Sim.check("no dim on a step in the world", not dimmed())
-- 6-7: the dirty bowl, the sink
local dirty = Sim.waitFor(function()
	return S.Entities.ofKind("dirty", plot)[1]
end, 40)
Sim.check("the customer leaves a dirty bowl", dirty ~= nil)
use(dirty.model)
Sim.check("collecting moves on", waitStep("wash", 5), tostring(step()))
local sink = S.Entities.ofKind("sink", plot)[1]
use(sink.model)
Sim.waitFor(function()
	return (plot.folder:GetAttribute("SinkPile") or 0) >= 1
end, 3)
use(sink.model) -- a tap on the phone starts the tap running
Sim.check("washing moves on", waitStep("done", 15), tostring(step()) .. ", washed " .. tostring(d.stats.washed))
Sim.waitFor(function()
	return d.meta.tutorialGifts.done
end, 3)
Sim.check("the last gift arrives", d.meta.tutorialGifts.done == true and (d.sakura or 0) >= TutorialCfg.DoneSakura, "sakura " .. tostring(d.sakura))
local logged = false
for _, a in ipairs(Sim.analytics) do
	if a.kind == "onboarding" and a.args[1] == p and a.args[3] == "tutorial_done" then
		logged = true
	end
end
Sim.check("analytics: onboarding step tutorial_done", logged)
-- the last step: the first mission of the chain at the bottom, in the spotlight
Sim.check("he hands over the first mission", waitStep("goal", 10), tostring(step()))
local goalBar = p.PlayerGui.RamenUI.HUD.Goal
Sim.check("the mission bar shows during the last step", Sim.waitFor(function()
	return goalBar.Visible
end, 3) ~= nil)
local function bannerHas(str)
	for _, x in ipairs(banner:GetDescendants()) do
		if x:IsA("TextLabel") and string.find(x.Text, str, 1, true) then
			return true
		end
	end
	return false
end
Sim.check("the card names the mission", Sim.waitFor(function()
	local g = C.UI.screens.HUD.currentGoal()
	return g and bannerHas(g.text)
end, 3) ~= nil)
Sim.check("the card sits above the mission bar", banner.AbsolutePosition.Y + banner.AbsoluteSize.Y <= goalBar.AbsolutePosition.Y + 1, banner.AbsolutePosition.Y + banner.AbsoluteSize.Y .. " / " .. goalBar.AbsolutePosition.Y)
Sim.check("the mission bar is in the spotlight", Sim.waitFor(dimmed, 2) ~= nil)
Sim.click(banner:FindFirstChild("Next", true))
Sim.waitFor(function()
	return step() == nil
end, 5)
local took = Sim.now - t0
Sim.check("the tutorial ends", step() == nil and d.meta.tutorial == -1, tostring(d.meta.tutorial))
Sim.check("the HUD buttons are bright again", not veiled() and not dimmed())
-- he waves goodbye and vanishes in a puff of smoke
Sim.check("the old chef says goodbye", bubble.Enabled)
Sim.check("then he vanishes", Sim.waitFor(function()
	return mentor.Parent == nil and S.Mentor.of(plot) == nil
end, MentorCfg.ByeSeconds + 2) ~= nil)
Sim.check("the whole tutorial takes about two minutes", took <= 130, string.format("%.0f s", took))
Sim.say(string.format("tutorial done in %.0f s (%d presses)", took, presses))

-- the gifts cannot be asked for again
local before = d.yen
Sim.fire(p, "TutorialReward", "serve")
task.wait(0.3)
Sim.check("no second gift", d.yen == before)

-- a one-time tip after the tutorial: something new in the shop
d.yen += 20000
d.level = math.max(d.level, 4)
S.Data.changed(p, "yen")
S.Data.changed(p, "level")
local card = p.PlayerGui.RamenUI:FindFirstChild("Hint")
Sim.check("a tip shows up", Sim.waitFor(function()
	return card and card.Visible
end, 40) ~= nil)
Sim.click(p.PlayerGui.RamenUI.HUD.Dock.Shop)
task.wait(1)
Sim.check("the tip is gone and remembered", not card.Visible and next(d.meta.hints) ~= nil)
Sim.check("server closes cleanly", Sim.close())
