--!nonstrict
-- Franchise (prestige): open a restaurant in the next city with permanent bonuses.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Franchise = require(Shared.Config.Franchise)
local Core = require(script.Parent.Parent.Core)

local Service = {}

function Service.check(d, plot)
	local step = Franchise.nextStep(d.franchise.stars or 0)
	if not step then
		return false, "msg.franchise_done"
	end
	if d.level < step.level then
		return false, "msg.need_level", { level = step.level }
	end
	if Core.S.Progression.rating(plot) < step.rating then
		return false, "msg.need_rating", { rating = step.rating }
	end
	for _, z in ipairs(step.zones) do
		if not d.zones[z] then
			return false, "msg.need_zone", { name = "zone." .. z }
		end
	end
	local nextCity = nil
	for _, c in ipairs(Franchise.list) do
		if c.star == (d.franchise.stars or 0) + 1 then
			nextCity = c
		end
	end
	if not nextCity then
		return false, "msg.franchise_done"
	end
	return true, nil, nil, nextCity
end

local KEEP = { sakura = true, mastery = true, stats = true, meta = true, settings = true, passes = true, receipts = true, created = true, inventory = true, perms = true, sign = true }

local function open(player)
	local Plots, Net = Core.S.Plots, Core.S.Net
	local plot = Plots.ofPlayer(player)
	local d = Plots.data(plot)
	if not plot or not d then
		return
	end
	local ok, reason, params, city = Service.check(d, plot)
	if not ok then
		return Net.notify(player, reason, params, "error")
	end
	-- every placed object goes to the inventory
	for _, e in ipairs(d.placed) do
		d.inventory[e.i] = (d.inventory[e.i] or 0) + 1
	end
	local fresh = Core.S.Data.newProfile()
	for k, v in pairs(fresh) do
		if not KEEP[k] then
			d[k] = v
		end
	end
	d.yen = Franchise.StartYen
	-- the earnings while away come from the days played in this city (Meta), not the last one's
	d.stats.dayHistory = {}
	d.stats.lastDayEarned = 0
	d.franchise = { stars = city.star, city = city.id, cities = {} }
	for _, c in ipairs(Franchise.list) do
		if c.star <= city.star then
			d.franchise.cities[c.id] = true
		end
	end
	-- the starter layout is already placed: remove those copies from the inventory
	for _, e in ipairs(d.placed) do
		if d.inventory[e.i] and d.inventory[e.i] > 0 then
			d.inventory[e.i] -= 1
			if d.inventory[e.i] == 0 then
				d.inventory[e.i] = nil
			end
		end
	end
	Net.fx("construction", { zone = "franchise", plotX = plot.origin.X })
	Net.notifyAll("msg.franchise_opened", { city = "city." .. city.id }, "level")
	-- the restaurant starts again in the new city: same plot, rebuilt from scratch
	Plots.rebuild(plot)
	for _, k in ipairs(Core.S.Data.WorldKeys) do
		Core.S.Data.changed(player, k)
	end
	Core.S.Data.changed(player, "meta")
	Core.S.Meta.event(player, "franchise", 1)
	-- the mission chain starts again with the new city
	Core.S.Meta.restartChain(player)
end

function Service.Init()
	Core.S.Net.on("Franchise", function(player)
		open(player)
	end, 1)
end

return Service
