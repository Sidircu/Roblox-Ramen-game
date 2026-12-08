--!nonstrict
-- Stations: ingredients go on the board, each press runs the next step (cut, combine, roll,
-- boil, pour, top, fry...), then the dish waits on the plate. Also the order tickets of every
-- restaurant (plot.tickets).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Rarity = require(Shared.Logic.Rarity)
local Recipes = require(Shared.Config.Recipes)
local Ingredients = require(Shared.Config.Ingredients)
local Upgrades = require(Shared.Config.Upgrades)
local MonetizationCfg = require(Shared.Config.Monetization)
local Formulas = require(Shared.Logic.Formulas)
local Registry = require(Shared.Models.Registry)
local Uid = require(Shared.Util.Uid)
local Core = require(script.Parent.Parent.Core)

local Cooking = {}

local TOOL_FOR_STEP = {
	cut = "knife", combine = "knife", roll = "mat", mold = "mat", boil = "strainer", pour = "ladle",
	top = "ladle", batter = "ladle", fry = "strainer", flip = "spatula",
}

-- the owner's data of the restaurant an entity belongs to
local function dataOf(e)
	return Core.S.Plots.data(e and e.plot)
end

-- the order tickets of a restaurant
function Cooking.ticketsOf(plot)
	if not plot then
		return {}
	end
	plot.tickets = plot.tickets or {}
	return plot.tickets
end

local function station(e)
	if not e.station then
		e.station = { board = {}, step = 0, busy = false, ready = nil, boardModels = {}, dish = nil }
	end
	return e.station
end

local function stationType(e)
	return e.item.fn.station
end

local function unlockedRecipes(e)
	local d = dataOf(e)
	local out = {}
	if not d then
		return out
	end
	for _, r in ipairs(Recipes.byStation[stationType(e)] or {}) do
		if Core.S.Progression.isRecipeUnlocked(d, r) then
			table.insert(out, r)
		end
	end
	return out
end

local function boardKey(board)
	local ids = {}
	for _, b in ipairs(board) do
		table.insert(ids, b.g)
	end
	table.sort(ids)
	return table.concat(ids, "+")
end

-- true if `ids` (multiset) is contained in some unlocked recipe of this station
local function fits(e, ids)
	for _, r in ipairs(unlockedRecipes(e)) do
		local need = {}
		for _, g in ipairs(r.ing) do
			need[g] = (need[g] or 0) + 1
		end
		local ok = true
		for _, g in ipairs(ids) do
			if not need[g] or need[g] == 0 then
				ok = false
				break
			end
			need[g] -= 1
		end
		if ok then
			return true
		end
	end
	return false
end

function Cooking.match(e)
	local key = boardKey(station(e).board)
	for _, r in ipairs(unlockedRecipes(e)) do
		if r.key == key then
			return r
		end
	end
	return nil
end

local function attachment(e, name)
	local root = e.model and e.model.PrimaryPart
	return root and root:FindFirstChild(name)
end

local function publish(e)
	local st = station(e)
	local m = e.model
	if not m then
		return
	end
	local ids = {}
	for _, b in ipairs(st.board) do
		table.insert(ids, b.g)
	end
	local recipe = Cooking.match(e)
	m:SetAttribute("Board", table.concat(ids, ","))
	m:SetAttribute("Recipe", recipe and recipe.id or "")
	m:SetAttribute("Step", st.step)
	m:SetAttribute("Steps", recipe and table.concat(recipe.steps, ",") or "")
	m:SetAttribute("Busy", st.busy)
	m:SetAttribute("Ready", st.ready and st.ready.recipe or "")
	-- what the next press does: start the oldest order for this station, or tell what is missing
	local nextId, missing = "", ""
	if not st.busy and #st.board == 0 and not st.ready then
		local _, r = Cooking.nextOrder(e)
		if r then
			nextId = r.id
			missing = table.concat(Cooking.missing(e.plot, r), ",")
		end
	end
	if m:GetAttribute("Next") ~= nextId then
		m:SetAttribute("Next", nextId)
	end
	if m:GetAttribute("Missing") ~= missing then
		m:SetAttribute("Missing", missing)
	end
end

local function clearBoardModels(st)
	for _, mdl in ipairs(st.boardModels) do
		mdl:Destroy()
	end
	st.boardModels = {}
	for _, mdl in ipairs(st.ghostModels or {}) do
		mdl:Destroy()
	end
	st.ghostModels = {}
end

local BOARD_SCALE = 0.8
local BOARD_GAP = 0.6

-- multiset helpers
local function counts(list)
	local out = {}
	for _, g in ipairs(list) do
		out[g] = (out[g] or 0) + 1
	end
	return out
end

local function contains(recipe, ids)
	local need = counts(recipe.ing)
	for _, g in ipairs(ids) do
		if not need[g] or need[g] == 0 then
			return false
		end
		need[g] -= 1
	end
	return true
end

-- dishes already on their way, by recipe: cooking on a station, waiting on its plate, or in
-- someone's hands
local function coverage(plot)
	local cov = {}
	for _, e in ipairs(Core.S.Entities.ofKind("station", plot)) do
		local st = station(e)
		local r = st.recipe
		if not r and #st.board > 0 then
			local m = Cooking.match(e)
			r = m and m.id or nil
		end
		if r then
			cov[r] = (cov[r] or 0) + 1
		end
		if st.ready then
			cov[st.ready.recipe] = (cov[st.ready.recipe] or 0) + 1
		end
	end
	for id, n in pairs(Core.S.Hands.dishCounts(plot)) do
		cov[id] = (cov[id] or 0) + n
	end
	return cov
end

-- The oldest order this station can make that nobody is making yet: ticket, recipe
function Cooking.nextOrder(e)
	if not dataOf(e) then
		return nil
	end
	local unlocked = {}
	for _, r in ipairs(unlockedRecipes(e)) do
		unlocked[r.id] = r
	end
	local cov = coverage(e.plot)
	local seen = {}
	for _, t in ipairs(Cooking.ticketsOf(e.plot)) do
		seen[t.recipe] = (seen[t.recipe] or 0) + 1
		local r = unlocked[t.recipe]
		if r and seen[t.recipe] > (cov[t.recipe] or 0) then
			return t, r
		end
	end
	return nil
end

-- What is missing to start recipe r: ingredient ids not on the shelves (rice and broths included)
-- and "dishes" when every plate is dirty
function Cooking.missing(plot, r)
	local Supply, Appliance = Core.S.Supply, Core.S.Appliance
	local out = {}
	for g, n in pairs(counts(r.ing)) do
		if Supply.shelfStock(plot, g) < n then
			table.insert(out, g)
		end
	end
	table.sort(out)
	if r.rice and not Appliance.hasRice(plot) then
		table.insert(out, "rice")
	end
	if r.broth and not Appliance.hasBroth(plot, r.broth) then
		table.insert(out, r.broth)
	end
	local d = Core.S.Plots.data(plot)
	if d and d.dishes.clean <= 0 then
		table.insert(out, "dishes")
	end
	return out
end

-- The recipe the board is heading for: the board itself if complete, else the next order of this
-- station when it still fits what is on the board, else any recipe that fits it
local function targetRecipe(e)
	local st = station(e)
	local ids = {}
	for _, b in ipairs(st.board) do
		table.insert(ids, b.g)
	end
	local exact = Cooking.match(e)
	if exact then
		return exact
	end
	local _, nextRecipe = Cooking.nextOrder(e)
	if nextRecipe and contains(nextRecipe, ids) then
		return nextRecipe
	end
	if #ids > 0 then
		for _, r in ipairs(unlockedRecipes(e)) do
			if contains(r, ids) then
				return r
			end
		end
	end
	return nil
end

-- Spots on the board: one per ingredient of the target recipe (or one per item without a target)
-- returns { { g, item?, cf } } where item is the board entry standing there (nil = still missing)
local function boardSpots(e)
	local st = station(e)
	local att = attachment(e, "Board")
	if not att then
		return {}
	end
	local recipe = targetRecipe(e)
	local spots = {}
	if recipe then
		local used = {}
		for _, g in ipairs(recipe.ing) do
			local found = nil
			for i, b in ipairs(st.board) do
				if not used[i] and b.g == g then
					used[i] = true
					found = b
					break
				end
			end
			table.insert(spots, { g = g, item = found })
		end
	else
		for _, b in ipairs(st.board) do
			table.insert(spots, { g = b.g, item = b })
		end
	end
	local n = #spots
	for i, sp in ipairs(spots) do
		sp.cf = att.WorldCFrame * CFrame.new((i - (n + 1) / 2) * BOARD_GAP, 0, 0)
	end
	return spots
end

-- Board: the ingredients put on it, and a see-through outline of each one still missing for the
-- order you are making, so you know what to bring and how many
local function layoutBoard(e)
	local st = station(e)
	clearBoardModels(st)
	if not e.model then
		return
	end
	local need = {}
	for _, sp in ipairs(boardSpots(e)) do
		if not sp.item then
			table.insert(need, sp.g)
		end
		local mdl = Core.S.Supply.standProduct(sp.g, sp.cf, BOARD_SCALE, true)
		if sp.item then
			mdl.Parent = e.model
			table.insert(st.boardModels, mdl)
		else
			for _, d in ipairs(mdl:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Material = Enum.Material.ForceField
					d.Transparency = math.max(d.Transparency, 0.35)
					d.CastShadow = false
				end
			end
			mdl.Name = "Ghost"
			mdl.Parent = e.model
			table.insert(st.ghostModels, mdl)
		end
	end
	-- the hint on the station lists what is still missing
	e.model:SetAttribute("Need", table.concat(need, ","))
end

-- new orders change what the idle boards ask for
local function relayoutIdleBoards(plot)
	for _, e in ipairs(Core.S.Entities.ofKind("station", plot)) do
		local st = station(e)
		if not st.busy and st.step == 0 and not st.ready then
			layoutBoard(e)
		end
	end
end

local function stepDuration(e, stepName, recipe, speed)
	local d = dataOf(e)
	local cfg = GameConfig.Steps[stepName] or { time = 1, tool = "up_knife" }
	local t = cfg.time * Upgrades.value(d.upgrades, cfg.tool)
	local mastery = Formulas.masteryLevel(d.mastery[recipe.id] or 0)
	t = t * (1 - 0.05 * mastery)
	-- the fast kitchen pass of the owner (Config/Monetization), for whoever cooks there
	local owner = e.plot and e.plot.owner
	if owner and Core.S.Monetization then
		t = t * Core.S.Monetization.stepMultiplier(owner)
	end
	return math.max(0.25, t / (speed or 1))
end

local function animateStep(e, stepName, duration, recipeId)
	local st = station(e)
	local toolAtt = attachment(e, "Tool")
	local boardAtt = attachment(e, "Board")
	if not toolAtt or not boardAtt then
		task.wait(duration)
		return
	end
	local tool = Registry.food("tool", TOOL_FOR_STEP[stepName] or "knife")
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanQuery = false
		end
	end
	tool.Parent = e.model
	local top = toolAtt.WorldCFrame
	local low = boardAtt.WorldCFrame * CFrame.new(0, 0.45, 0)
	local steps = math.max(8, math.floor(duration / 0.04))
	local pos = boardAtt.WorldPosition
	-- (the recipe lets the clients drop its ingredients into the bowl, Controllers/Effects)
	Core.S.Net.fx("step", { name = stepName, dur = duration, pos = pos, recipe = recipeId })
	local startScales = {}
	for i, mdl in ipairs(st.boardModels) do
		startScales[i] = mdl:GetPivot()
	end
	for k = 1, steps do
		local t = k / steps
		if stepName == "cut" then
			local chop = math.abs(math.sin(t * math.pi * 3))
			tool:PivotTo(low:Lerp(top, chop * 0.6) * CFrame.new(0.2 * math.sin(t * math.pi * 6), 0, 0))
		elseif stepName == "roll" or stepName == "mold" then
			tool:PivotTo(low * CFrame.Angles(t * math.pi * 2, 0, 0))
		elseif stepName == "combine" then
			tool:PivotTo(top:Lerp(low, math.sin(t * math.pi) * 0.8))
			for i, mdl in ipairs(st.boardModels) do
				local from = startScales[i]
				mdl:PivotTo(from:Lerp(boardAtt.WorldCFrame * CFrame.new(0, 0.3, 0), t))
			end
		else
			tool:PivotTo(top:Lerp(low, math.abs(math.sin(t * math.pi * 2)) * 0.8) * CFrame.Angles(0, 0, math.sin(t * math.pi * 4) * 0.3))
		end
		task.wait(duration / steps)
	end
	tool:Destroy()
end

local rareRng = Random.new()
local RARE_MSG = { gold = "msg.rare_gold", rainbow = "msg.rare_rainbow" }

-- rare: nil, "gold" or "rainbow" (a rare bowl, GameConfig.RareBowls)
local function showDish(e, recipeId, rare)
	local st = station(e)
	if st.dish then
		st.dish:Destroy()
	end
	local att = attachment(e, "Plate")
	if not att then
		return
	end
	local d = dataOf(e)
	local gold = d ~= nil and Formulas.masteryLevel(d.mastery[recipeId] or 0) >= #Formulas.MasteryThresholds
	-- in the restaurant's bowls (Config/Cosmetics, Services/Cosmetics)
	local mdl = Registry.food("dish", recipeId, rare or gold, st.ready and st.ready.skin or nil)
	mdl:PivotTo(att.WorldCFrame * CFrame.new(0, 0.5, 0))
	for _, d in ipairs(mdl:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanQuery = false
		end
	end
	mdl.Parent = e.model
	st.dish = mdl
end

local function isFresh(e, st)
	for _, b in ipairs(st.board) do
		if b.fresh then
			return true
		end
	end
	return Core.S.Appliance.fridgeNear(e.plot, e.model.PrimaryPart.Position)
end

-- Runs the next step. Returns ok, messageKey, params
function Cooking.step(e, speed, actor)
	local st = station(e)
	local recipe = Cooking.match(e)
	if not recipe then
		return false, "msg.no_recipe_fits"
	end
	local Appliance = Core.S.Appliance
	if #st.boardModels ~= #st.board then
		-- clicked before the last ingredients finished flying in: draw them now
		layoutBoard(e)
	end
	if st.step == 0 then
		local d = dataOf(e)
		if not d then
			return false
		end
		if recipe.rice and not Appliance.hasRice(e.plot) then
			return false, "msg.need_rice"
		end
		if recipe.broth and not Appliance.hasBroth(e.plot, recipe.broth) then
			return false, "msg.need_broth", { name = "ing." .. recipe.broth }
		end
		if d.dishes.clean <= 0 then
			return false, "msg.no_dishes"
		end
		if recipe.rice then
			Appliance.takeRice(e.plot)
		end
		if recipe.broth then
			Appliance.takeBroth(e.plot, recipe.broth)
		end
		Appliance.takeCleanDish(e.plot)
		st.recipe = recipe.id
		st.perfect = false
	end
	st.busy = true
	publish(e)
	local stepName = recipe.steps[st.step + 1]
	local duration = stepDuration(e, stepName, recipe, speed)
	-- noodles boiling: the player may stop a needle in the green part for a perfect bowl
	local NT = GameConfig.NoodleTiming
	if stepName == "boil" and NT and typeof(actor) == "Instance" then
		st.timing = { player = actor, start = os.clock(), dur = duration }
		Core.S.Net.fxTo(actor, "timing", { uid = e.uid, dur = duration, a = NT.From, b = NT.To })
	end
	animateStep(e, stepName, duration, recipe.id)
	st.timing = nil
	st.step += 1
	st.busy = false
	if st.step >= #recipe.steps then
		local fresh = isFresh(e, st)
		st.board = {}
		clearBoardModels(st)
		st.step = 0
		st.recipe = nil
		-- now and then the bowl comes out golden or rainbow: it pays more (Customers). While a crate
		-- of rare ingredients lasts (Config/Monetization, dp_rare) every dish is rare
		local rare = nil
		local od = dataOf(e)
		if od and (od.rareLeft or 0) > 0 then
			-- in a fixed order, nothing left to chance: one rainbow bowl every RareCrate.Every dishes
			rare = Rarity.crate(od.rareLeft, MonetizationCfg.RareCrate)
			od.rareLeft -= 1
			if e.plot.owner then
				Core.S.Data.changed(e.plot.owner, "rareLeft")
			end
		else
			rare = Rarity.roll(GameConfig.RareBowls, rareRng:NextNumber())
		end
		st.ready = { recipe = recipe.id, fresh = fresh, perfect = st.perfect == true, rarity = rare, skin = Core.S.Cosmetics.bowlOf(e.plot) }
		Core.S.Analytics.step(e.plot.owner, "first_cook")
		showDish(e, recipe.id, rare)
		Core.S.Net.fx("dishReady", { pos = e.model.PrimaryPart.Position + Vector3.new(0, 4, 0), recipe = recipe.id, rarity = rare, plot = e.plot.id })
		if rare then
			local cfg = Rarity.of(GameConfig.RareBowls, rare)
			Core.S.Plots.notify(e.plot, RARE_MSG[rare] or "msg.rare_gold", { dish = "rec." .. recipe.id, n = math.floor(((cfg and cfg.pay or 1) - 1) * 100 + 0.5) }, "level")
		end
	end
	publish(e)
	return true
end

-- Starts the next order of this station: its ingredients fly from the shelves onto the board and
-- the first step runs right away (so a ramen is three presses: noodles, broth, toppings)
local function start(e, speed, actor)
	local st = station(e)
	local t, r = Cooking.nextOrder(e)
	if not t then
		if #Cooking.ticketsOf(e.plot) == 0 then
			return false, "msg.no_orders"
		end
		return false, "msg.no_orders_here", { station = "station." .. stationType(e) }
	end
	local missing = Cooking.missing(e.plot, r)
	if #missing > 0 then
		local first = missing[1]
		if first == "dishes" then
			return false, "msg.no_dishes"
		elseif first == "rice" then
			return false, "msg.need_rice"
		elseif Ingredients.byId[first] and Ingredients.byId[first].storage == "broth" then
			return false, "msg.need_broth", { name = "ing." .. first }
		end
		return false, "msg.restock_needed", { name = "ing." .. first }
	end
	local Supply = Core.S.Supply
	local pos = e.model and e.model.PrimaryPart and e.model.PrimaryPart.Position
	local origins = {}
	st.board = {}
	for _, g in ipairs(r.ing) do
		local from, fresh = Supply.takeIngredient(e.plot, g, pos)
		table.insert(st.board, { g = g, fresh = fresh })
		table.insert(origins, from)
	end
	st.recipe = r.id
	st.busy = true
	publish(e)
	-- every ingredient flies from its shelf to its spot on the board
	local flights = {}
	for i, sp in ipairs(boardSpots(e)) do
		table.insert(flights, { g = sp.g, cf = sp.cf, s = BOARD_SCALE, rot = true, from = origins[i] })
	end
	local step = GameConfig.StockFlyStep or 0.06
	Core.S.Net.fx("stock", { items = flights, step = step })
	task.wait(#flights * step + 0.3)
	layoutBoard(e)
	st.busy = false
	return Cooking.step(e, speed, actor)
end

-- Click on a station (players and staff)
function Cooking.use(actor, e, speed)
	local Hands = Core.S.Hands
	local st = station(e)
	local hands = Hands.get(actor)
	if st.busy then
		return false, "msg.busy"
	end
	if hands.kind and hands.plot and hands.plot ~= e.plot then
		return false, "msg.other_restaurant"
	end
	if hands.kind == "ing" then
		local deposited = 0
		local remaining = {}
		local ids = {}
		for _, b in ipairs(st.board) do
			table.insert(ids, b.g)
		end
		for _, item in ipairs(hands.items) do
			local test = table.clone(ids)
			table.insert(test, item.g)
			if fits(e, test) then
				ids = test
				table.insert(st.board, item)
				deposited += 1
			else
				table.insert(remaining, item)
			end
		end
		if deposited == 0 then
			return false, (#st.board == 0) and "msg.no_recipe_fits" or "msg.not_for_this"
		end
		Hands.set(actor, "ing", remaining)
		publish(e)
		-- the ingredients fly from your hands onto their spots, then the board is redrawn
		local flights = {}
		local newItems = {}
		for i = #st.board - deposited + 1, #st.board do
			newItems[st.board[i]] = true
		end
		for _, sp in ipairs(boardSpots(e)) do
			if sp.item and newItems[sp.item] then
				table.insert(flights, { g = sp.g, cf = sp.cf, s = BOARD_SCALE, rot = true })
			end
		end
		local step = GameConfig.StockFlyStep or 0.06
		Core.S.Net.fx("stock", { from = Core.S.Supply.handPos(actor), items = flights, step = step * 2 })
		task.delay(#flights * step * 2 + 0.3, function()
			if not st.busy and st.step == 0 then
				layoutBoard(e)
			end
		end)
		return true
	elseif hands.kind == "dish" or hands.kind == nil then
		if st.ready then
			local ok, reason = Hands.add(actor, "dish", { recipe = st.ready.recipe, fresh = st.ready.fresh, perfect = st.ready.perfect, rarity = st.ready.rarity, skin = st.ready.skin }, e.plot)
			if not ok then
				return false, reason
			end
			st.ready = nil
			if st.dish then
				st.dish:Destroy()
				st.dish = nil
			end
			publish(e)
			return true
		end
		if hands.kind == "dish" then
			return false, "msg.hands_busy"
		end
		if #st.board > 0 then
			if Cooking.match(e) then
				return Cooking.step(e, speed, actor)
			end
			-- not a recipe (yet): put the ingredients back in hand
			if st.step == 0 then
				Hands.set(actor, "ing", st.board)
				st.board = {}
				layoutBoard(e)
				publish(e)
				return false, "msg.board_returned"
			end
		end
		-- an empty board: start the oldest order for this station
		return start(e, speed, actor)
	end
	return false, "msg.hands_busy"
end

------------------------------------------------------------------ tickets

function Cooking.maxTickets(plot)
	local d = Core.S.Plots.data(plot)
	return Upgrades.value(d and d.upgrades, "up_ticket")
end

local function ticketList(plot)
	local list = {}
	for _, t in ipairs(Cooking.ticketsOf(plot)) do
		table.insert(list, { id = t.id, recipe = t.recipe, created = t.created, customer = t.customer, claimed = t.claimed ~= nil, event = t.event, ends = t.ends })
	end
	return list
end

local function broadcast(plot)
	Core.S.Plots.fire(plot, "Tickets", ticketList(plot))
end

function Cooking.addTicket(plot, customerUid, recipeId)
	local tickets = Cooking.ticketsOf(plot)
	if #tickets >= Cooking.maxTickets(plot) then
		return nil
	end
	local t = { id = Uid.new("t"), recipe = recipeId, customer = customerUid, created = workspace:GetServerTimeNow() }
	table.insert(tickets, t)
	broadcast(plot)
	relayoutIdleBoards(plot)
	return t
end

function Cooking.removeTicket(plot, id)
	local tickets = Cooking.ticketsOf(plot)
	for i, t in ipairs(tickets) do
		if t.id == id then
			table.remove(tickets, i)
			broadcast(plot)
			relayoutIdleBoards(plot)
			return t
		end
	end
	return nil
end

-- a timed event on an order (Services/TimedEvents): "urgent" (until `ends`, server time), "vip" or
-- nil; an urgent order moves to the front of the bar, so it is the next one cooked
function Cooking.markTicket(plot, id, event, ends, toFront)
	local tickets = Cooking.ticketsOf(plot)
	for i, t in ipairs(tickets) do
		if t.id == id then
			t.event = event
			t.ends = event and ends or nil
			if toFront and i > 1 then
				table.remove(tickets, i)
				table.insert(tickets, 1, t)
			end
			broadcast(plot)
			return t
		end
	end
	return nil
end

function Cooking.ticketFor(plot, customerUid)
	for _, t in ipairs(Cooking.ticketsOf(plot)) do
		if t.customer == customerUid then
			return t
		end
	end
	return nil
end

function Cooking.clearTickets(plot)
	plot.tickets = {}
	broadcast(plot)
end

-- Dishes ready on the stations of a restaurant (for waiters)
function Cooking.readyDishes(plot)
	local out = {}
	for _, e in ipairs(Core.S.Entities.ofKind("station", plot)) do
		local st = station(e)
		if st.ready then
			table.insert(out, { entity = e, recipe = st.ready.recipe })
		end
	end
	return out
end

function Cooking.stationState(e)
	return station(e)
end

function Cooking.isRecipeInProgress(plot, recipeId)
	local n = 0
	for _, e in ipairs(Core.S.Entities.ofKind("station", plot)) do
		local st = station(e)
		if st.recipe == recipeId or (st.ready and st.ready.recipe == recipeId) then
			n += 1
		end
	end
	return n
end

-- the player stopped the needle: k = where (0..1 of the boil step) as the client saw it
local function timingHit(player, uid, k)
	if type(uid) ~= "string" or type(k) ~= "number" then
		return
	end
	local e = Core.S.Entities.get(uid)
	if not e or e.kind ~= "station" then
		return
	end
	local st = station(e)
	local tm = st.timing
	if not tm or tm.player ~= player or tm.hit then
		return
	end
	tm.hit = true
	local elapsed = (os.clock() - tm.start) / tm.dur
	local NT = GameConfig.NoodleTiming
	-- trust the client's needle (latency) as long as it is close to what the server saw
	local ok = k >= NT.From and k <= NT.To and math.abs(elapsed - k) < 0.35
	if ok then
		st.perfect = true
	end
	Core.S.Net.fxTo(player, "timingResult", { ok = ok, pos = e.model and e.model.PrimaryPart and e.model.PrimaryPart.Position })
end

function Cooking.Start()
	local Plots = Core.S.Plots
	-- a player who starts working in a restaurant gets its order tickets
	Plots.WorkChanged:Connect(function(player, plot)
		Core.S.Net.fire(player, "Tickets", ticketList(plot))
	end)
	Plots.Claimed:Connect(function(plot)
		plot.tickets = {}
	end)
	Plots.Released:Connect(function(plot)
		plot.tickets = {}
	end)
	-- stations always show what the next press does (orders, stock and dishes change all the time)
	while true do
		task.wait(0.5)
		for _, e in ipairs(Core.S.Entities.ofKind("station")) do
			local ok, err = pcall(publish, e)
			if not ok then
				warn("[Cooking] publish failed: " .. tostring(err))
			end
		end
	end
end

function Cooking.Init()
	Core.S.Net.on("TimingHit", timingHit, 6)
	local Placement = Core.S.Placement
	Placement.ItemAdded:Connect(function(e)
		if e.kind == "station" then
			publish(e)
		end
	end)
	Placement.ItemMoved:Connect(function(e)
		if e.kind == "station" then
			layoutBoard(e)
			if station(e).ready then
				showDish(e, station(e).ready.recipe)
			end
		end
	end)
	Placement.addVeto(function(e)
		if e.kind == "station" then
			local st = station(e)
			if st.busy or #st.board > 0 or st.ready then
				return false, "msg.empty_first"
			end
		end
		return true
	end)
	local _ = Ingredients
end

return Cooking
