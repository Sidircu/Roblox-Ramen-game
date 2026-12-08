--!nonstrict
-- Timed events of a restaurant (GameConfig.TimedEvents): now and then the newest order on the bar
-- turns urgent (served within Seconds it pays double, then it is a normal order again) or a VIP
-- guest walks in (a crown on their head, every dish pays double). Every restaurant has its own
-- random timers, which run only while it is open, its owner is in the game and has reached the
-- event's MinLevel. The customers' side (the marks, the pay, the missions) is in Services/Customers.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Core = require(script.Parent.Parent.Core)

local Service = {}
local CFG = GameConfig.TimedEvents
local rng = Random.new()
local timers = {} -- [plot] = { urgent = os.clock() when due, vip = ... }

local function roll(range)
	return range[1] + rng:NextNumber() * (range[2] - range[1])
end

-- whether a restaurant can have an event of this kind now
local function ready(plot, cfg)
	local d = Core.S.Plots.data(plot)
	local owner = plot.owner
	return d ~= nil and owner ~= nil and owner.Parent ~= nil and not plot.closed and (d.level or 1) >= cfg.MinLevel
end

-- the newest order waiting on the bar that is not special already
local function newestOrder(plot)
	local best = nil
	for _, c in pairs(Core.S.Customers.active) do
		if c.plot == plot and c.state == "waiting" and c.ticket and not c.event and not c.gone then
			if not best or (c.ticket.created or 0) > (best.ticket.created or 0) then
				best = c
			end
		end
	end
	return best
end

-- an urgent order: true when one was marked
function Service.urgent(plot)
	local c = newestOrder(plot)
	if not c then
		return false
	end
	local cfg = CFG.Urgent
	Core.S.Customers.setEvent(c, "urgent", workspace:GetServerTimeNow() + cfg.Seconds)
	Core.S.Plots.notify(plot, "msg.urgent_order", { dish = "rec." .. c.order, n = cfg.Seconds, x = cfg.Pay }, "warning")
	Core.S.Plots.fire(plot, "Fx", "sfx", { name = "beep" })
	return true
end

-- a VIP guest walks in: true when they came (a seat or a place in the queue)
function Service.vip(plot)
	if not Core.S.Customers.trySpawn(plot, CFG.Vip.Type) then
		return false
	end
	Core.S.Plots.notify(plot, "msg.vip_coming", { x = CFG.Vip.Pay }, "success")
	Core.S.Plots.fire(plot, "Fx", "sfx", { name = "chime" })
	return true
end

-- urgent orders whose time is up become normal orders again
local function expire()
	local now = workspace:GetServerTimeNow()
	for _, c in pairs(Core.S.Customers.active) do
		if c.event == "urgent" and now > (c.eventEnd or 0) then
			Core.S.Customers.setEvent(c, nil)
			Core.S.Plots.notify(c.plot, "msg.urgent_missed", nil, "info")
		end
	end
end

local function tick(plot)
	local now = os.clock()
	local t = timers[plot]
	if not t then
		t = { urgent = now + roll(CFG.Urgent.Every), vip = now + roll(CFG.Vip.Every) }
		timers[plot] = t
	end
	for _, kind in ipairs({ "urgent", "vip" }) do
		local cfg = kind == "urgent" and CFG.Urgent or CFG.Vip
		if now >= t[kind] then
			if not ready(plot, cfg) then
				-- (closed, no owner or too low a level: the clock starts again from full)
				t[kind] = now + roll(cfg.Every)
			elseif Service[kind](plot) then
				t[kind] = now + roll(cfg.Every)
			else
				t[kind] = now + CFG.Retry
			end
		end
	end
end

function Service.Start()
	while true do
		task.wait(1)
		local ok, err = pcall(expire)
		if not ok then
			warn("[TimedEvents] " .. tostring(err))
		end
		for _, plot in ipairs(Core.S.Plots.list) do
			local ok2, err2 = pcall(tick, plot)
			if not ok2 then
				warn("[TimedEvents] " .. tostring(err2))
			end
		end
	end
end

return Service
