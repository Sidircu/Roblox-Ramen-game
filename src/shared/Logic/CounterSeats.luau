--!nonstrict
-- The places at the counter where a stool goes: one in front of every straight counter module
-- (GameConfig.CounterSeats.Modules), on the customers' side, which of them already have a seat and
-- the order they fill in (the place nearest a cooking station first, so a new customer sits close
-- to the cook). The shop's "Counter stool" card (Logic/Shop.counterSeat) and the server
-- (Services/Placement.buyCounterSeat) use it. Pure: the placed entries, the items and the
-- configuration come from the caller, so it runs in the logic tests too.
local CounterSeats = {}

local function dist2(ax, az, bx, bz)
	local dx, dz = ax - bx, az - bz
	return dx * dx + dz * dz
end

-- every place: { x, z, r, f, counter = uid of the module, taken = bool }, in the order they fill
-- (entries placed on the floor only: s == "f")
function CounterSeats.places(placed, itemsById, cfg)
	local modules, seats, stations = {}, {}, {}
	for _, e in ipairs(placed or {}) do
		local item = itemsById[e.i]
		if item and item.fn and e.s == "f" then
			if cfg.Modules[e.i] then
				table.insert(modules, { e = e, item = item })
			elseif item.fn.type == "seat" then
				table.insert(seats, e)
			elseif item.fn.type == "station" then
				table.insert(stations, e)
			end
		end
	end
	local out = {}
	local taken2 = cfg.Taken * cfg.Taken
	for _, m in ipairs(modules) do
		local e = m.e
		local a = math.rad(e.r or 0)
		-- the module's local Z axis is (sin a, cos a) in the world (Logic/Footprint.axes); the
		-- customers sit on the -Z side, Offset studs past the edge
		local d = m.item.size[3] / 2 + cfg.Offset
		local x = e.x - math.sin(a) * d
		local z = e.z - math.cos(a) * d
		local f = e.f or 0
		local taken = false
		for _, s in ipairs(seats) do
			if (s.f or 0) == f and dist2(s.x, s.z, x, z) <= taken2 then
				taken = true
				break
			end
		end
		-- the rank: how far the nearest station on the same floor is (no station: from the middle)
		local rank = nil
		for _, st in ipairs(stations) do
			if (st.f or 0) == f then
				local r2 = dist2(st.x, st.z, x, z)
				if not rank or r2 < rank then
					rank = r2
				end
			end
		end
		table.insert(out, { x = x, z = z, r = e.r or 0, f = f, counter = e.u, taken = taken, rank = rank or (x * x + z * z) })
	end
	table.sort(out, function(p, q)
		if p.rank ~= q.rank then
			return p.rank < q.rank
		end
		if p.x ~= q.x then
			return p.x < q.x
		end
		return p.z < q.z
	end)
	return out
end

-- seats at the counter and places in all
function CounterSeats.count(places)
	local taken = 0
	for _, p in ipairs(places) do
		if p.taken then
			taken = taken + 1
		end
	end
	return taken, #places
end

-- the free places, in the order they fill
function CounterSeats.free(places)
	local out = {}
	for _, p in ipairs(places) do
		if not p.taken then
			table.insert(out, p)
		end
	end
	return out
end

return CounterSeats
