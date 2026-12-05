--!nonstrict
-- Where the glass windows of the restaurant go (pure). Shared by the shell builder (Models/Scene),
-- the placement rules (wall decorations never cover a window) and the save migration.
--
-- Every wall segment of a storey (Logic/Walls) is walked in 1-stud steps. A stretch is a window
-- run when the room on one side is listed in cfg.Areas and the other side is open air (outside or
-- an outdoor zone) in a direction listed in cfg.Facing ("-z" = the street side). A run belongs to
-- one zone, so buying the zone next door never moves the windows already there. Runs keep solid
-- wall at their ends (corners, where the zone ends), beside doors and behind stairs, and are then
-- split into equal windows as close as possible to cfg.Width, cfg.Pier apart.
--
-- Window = { floor, axis, line, a, b, sill, head, frame, side, zone }: the glass on the wall
-- segment { axis, line } from a to b (studs along it), from sill to head above the storey's floor,
-- with a wooden frame `frame` wide around it; side is the direction (+1 / -1 across the wall) of
-- the room inside.
local Windows = {}

local STEP = 1

-- strictly inside (the sample points are never on a zone edge)
local function zoneAt(zones, x, z, floor)
	for _, zone in ipairs(zones) do
		local r = zone.rect
		if zone.floor == floor and x > r[1] and x < r[3] and z > r[2] and z < r[4] then
			return zone
		end
	end
	return nil
end

local function point(seg, along, across)
	if seg.axis == "z" then
		return along, seg.line + across
	end
	return seg.line + across, along
end

-- the room side of one step of a wall (+1 / -1) and its zone, or nil when this step gets no glass
local function roomSide(geo, cfg, seg, along)
	local facing = cfg.Facing or { ["-z"] = true }
	for _, side in ipairs({ 1, -1 }) do
		local ix, iz = point(seg, along, side * 0.6)
		local ox, oz = point(seg, along, -side * 0.6)
		local inside = zoneAt(geo.zones, ix, iz, seg.floor)
		local outside = zoneAt(geo.zones, ox, oz, seg.floor)
		local dir = (side > 0 and "-" or "+") .. seg.axis
		if inside and not inside.outdoor and cfg.Areas[inside.area] and (not outside or outside.outdoor) and facing[dir] then
			return side, inside
		end
	end
	return nil, nil
end

-- intervals of `runs` ({a, b, ...}) minus the interval [a, b]
local function subtract(runs, a, b)
	local out = {}
	for _, r in ipairs(runs) do
		if b <= r.a or a >= r.b then
			table.insert(out, r)
		else
			if a > r.a then
				table.insert(out, { a = r.a, b = a, side = r.side, zone = r.zone })
			end
			if b < r.b then
				table.insert(out, { a = b, b = r.b, side = r.side, zone = r.zone })
			end
		end
	end
	return out
end

-- along-range of a rect on this wall's axis and its distance from the wall line
local function rectOnWall(seg, r)
	local a0, a1, c0, c1
	if seg.axis == "z" then
		a0, a1, c0, c1 = r[1], r[3], r[2], r[4]
	else
		a0, a1, c0, c1 = r[2], r[4], r[1], r[3]
	end
	local dist = 0
	if seg.line < c0 then
		dist = c0 - seg.line
	elseif seg.line > c1 then
		dist = seg.line - c1
	end
	return a0, a1, dist
end

-- equal windows close to cfg.Width filling [a, b] with cfg.Pier between them
local function split(a, b, cfg)
	local len = b - a
	if len < cfg.MinWidth then
		return {}
	end
	local pier = cfg.Pier
	local n = math.max(1, math.floor((len + pier) / (cfg.Width + pier) + 0.5))
	local function width(k)
		return (len - (k - 1) * pier) / k
	end
	while width(n) > cfg.MaxWidth do
		n = n + 1
	end
	while n > 1 and width(n) < cfg.MinWidth do
		n = n - 1
	end
	local w = width(n)
	if w < cfg.MinWidth then
		return {}
	end
	local out = {}
	for i = 0, n - 1 do
		local wa = a + i * (w + pier)
		table.insert(out, { a = wa, b = wa + w })
	end
	return out
end

-- geo = { zones, openings, stairs, walls = Walls.compute(...) }; cfg = Config/Building.Windows.
-- Returns { [floor] = { window, ... } } (an empty list for storeys without windows).
function Windows.compute(geo, cfg)
	local result = {}
	if not cfg then
		return result
	end
	for floor, fw in pairs(geo.walls or {}) do
		local list = {}
		for _, seg in ipairs(fw.walls or {}) do
			-- 1. runs of steps with a room inside and open air outside
			local runs = {}
			local cur = nil
			local t = seg.a
			while t < seg.b - 1e-6 do
				local t1 = math.min(seg.b, t + STEP)
				local side, zone = roomSide(geo, cfg, seg, (t + t1) / 2)
				if side and cur and cur.side == side and cur.zone == zone.id and math.abs(cur.b - t) < 1e-6 then
					cur.b = t1
				elseif side then
					cur = { a = t, b = t1, side = side, zone = zone.id }
					table.insert(runs, cur)
				else
					cur = nil
				end
				t = t1
			end
			-- 2. solid wall at the ends of every run, beside doors and behind stairs
			local kept = {}
			for _, r in ipairs(runs) do
				if r.b - r.a > 2 * cfg.CornerMargin then
					table.insert(kept, { a = r.a + cfg.CornerMargin, b = r.b - cfg.CornerMargin, side = r.side, zone = r.zone })
				end
			end
			for _, o in ipairs(geo.openings or {}) do
				if o.floor == floor and o.axis == seg.axis and math.abs(o.at - seg.line) < 1e-6 then
					local m = o.kind == "entrance" and cfg.EntranceMargin or cfg.DoorMargin
					kept = subtract(kept, o.from - m, o.to + m)
				end
			end
			for _, s in ipairs(geo.stairs or {}) do
				if s.floor == floor then
					for _, r in ipairs(s.rects or { s.rect }) do
						local a0, a1, dist = rectOnWall(seg, r)
						if dist <= cfg.StairsGap then
							kept = subtract(kept, a0 - cfg.StairsMargin, a1 + cfg.StairsMargin)
						end
					end
				end
			end
			-- 3. equal windows in what is left
			table.sort(kept, function(p, q)
				return p.a < q.a
			end)
			for _, r in ipairs(kept) do
				for _, w in ipairs(split(r.a, r.b, cfg)) do
					table.insert(list, {
						floor = floor, axis = seg.axis, line = seg.line, a = w.a, b = w.b,
						sill = cfg.Sill, head = cfg.Head, frame = cfg.Frame or 0, side = r.side, zone = r.zone,
					})
				end
			end
		end
		result[floor] = list
	end
	return result
end

-- The windows of one wall segment (seg from Logic/Walls), in order along it
function Windows.onSegment(windows, seg)
	local out = {}
	for _, w in ipairs((windows and windows[seg.floor]) or {}) do
		if w.axis == seg.axis and math.abs(w.line - seg.line) < 1e-6 and w.a >= seg.a - 1e-6 and w.b <= seg.b + 1e-6 then
			table.insert(out, w)
		end
	end
	table.sort(out, function(p, q)
		return p.a < q.a
	end)
	return out
end

-- World box { x0, y0, z0, x1, y1, z1 } kept free around a window: the glass with its frame, and
-- `reach` studs out from both faces of the wall (what hangs on the wall there would cover it)
function Windows.box(w, floorY, thickness, reach)
	local half = thickness / 2 + reach
	local frame = w.frame or 0
	local a0, a1 = w.a - frame, w.b + frame
	local y0, y1 = floorY + w.sill - frame, floorY + w.head + frame
	if w.axis == "z" then
		return { a0, y0, w.line - half, a1, y1, w.line + half }
	end
	return { w.line - half, y0, a0, w.line + half, y1, a1 }
end

-- True when the box { x0, y0, z0, x1, y1, z1 } overlaps a window of storey `floor`
function Windows.covers(windows, floor, floorY, box, thickness)
	for _, w in ipairs((windows and windows[floor]) or {}) do
		local k = Windows.box(w, floorY, thickness, 2)
		local eps = 0.05
		if box[1] < k[4] - eps and k[1] < box[4] - eps and box[2] < k[5] - eps and k[2] < box[5] - eps and box[3] < k[6] - eps and k[3] < box[6] - eps then
			return true
		end
	end
	return false
end

return Windows
