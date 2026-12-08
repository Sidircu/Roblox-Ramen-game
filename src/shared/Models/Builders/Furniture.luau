--!nonstrict
-- Seating, counters, tables, benches and storage racks.
local Kit = require(script.Parent.Parent.Kit)
local P = require(script.Parent.Parent.Palette)
local M = P.M
local JP_FONT = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)

local function size(item)
	return Vector3.new(item.size[1], item.size[2], item.size[3])
end

-- Attachment on Root at local bottom-relative position (x, y, z) facing `look` (+Z/-Z/...)
local function point(root, name, x, y, z, yaw)
	local h = root.Size.Y
	return Kit.attach(root, name, CFrame.new(x, y - h / 2, z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end

local function nc()
	return { collide = false, shadow = false }
end

-- Condiment set: soy dispenser, shichimi tin, chopstick box and toothpick holder
local function condiments(m, x, y, z, rotY)
	local base = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)
	local function at(dx, dz)
		local p = base * CFrame.new(dx, 0, dz)
		return p.X, p.Z
	end
	local sx, sz = at(-0.45, 0)
	Kit.cyl(m, 0.24, 0.42, sx, y + 0.21, sz, P.glass, M.glass, { collide = false, shadow = false, transparency = 0.25 })
	Kit.cyl(m, 0.2, 0.26, sx, y + 0.14, sz, P.wood_black, M.smooth, nc())
	Kit.cyl(m, 0.26, 0.1, sx, y + 0.47, sz, P.lacquer, M.smooth, nc())
	local tx, tz = at(-0.12, 0.05)
	Kit.cyl(m, 0.2, 0.3, tx, y + 0.15, tz, P.vermilion, M.metal, nc())
	Kit.cyl(m, 0.21, 0.05, tx, y + 0.32, tz, P.gold, M.metal, nc())
	local bx, bz = at(0.35, 0)
	Kit.box(m, 0.6, 0.28, 0.3, bx, y + 0.14, bz, P.wood_black, M.wood, { collide = false, shadow = false, rot = CFrame.Angles(0, math.rad(rotY or 0), 0) })
	Kit.box(m, 0.56, 0.04, 0.26, bx, y + 0.29, bz, P.lacquer_dark, M.smooth, { collide = false, shadow = false, rot = CFrame.Angles(0, math.rad(rotY or 0), 0) })
	local px, pz = at(0.8, 0.02)
	Kit.cyl(m, 0.16, 0.24, px, y + 0.12, pz, P.bamboo, M.wood, nc())
	Kit.cyl(m, 0.1, 0.12, px, y + 0.3, pz, P.hinoki, M.wood, nc())
end

local function stool(m, item, seatColor, seatMat, legColor, swivel)
	local root = Kit.finish(m, size(item))
	local h = item.size[2]
	if swivel then
		Kit.cyl(m, 1.5, 0.12, 0, 0.06, 0, P.steel_dark, M.metal)
		Kit.cyl(m, 0.28, h - 0.5, 0, (h - 0.5) / 2 + 0.1, 0, P.metal, M.metal, { reflectance = 0.2 })
		Kit.cyl(m, 1.2, 0.08, 0, 0.9, 0, P.metal, M.metal, { collide = false })
		Kit.cyl(m, 1.6, 0.35, 0, h - 0.2, 0, seatColor, seatMat)
		Kit.cyl(Kit.detail(m, "furnish"), 1.66, 0.06, 0, h - 0.38, 0, P.gold, M.metal, { collide = false })
	else
		for _, c in ipairs({ { -0.5, -0.5 }, { 0.5, -0.5 }, { 0.5, 0.5 }, { -0.5, 0.5 } }) do
			Kit.box(m, 0.18, h - 0.3, 0.18, c[1], (h - 0.3) / 2, c[2], legColor, M.wood, { rot = CFrame.Angles(c[2] * 0.08, 0, -c[1] * 0.08) })
		end
		for _, r in ipairs({ { 0, -0.48, 1, 0.1 }, { 0, 0.48, 1, 0.1 }, { -0.48, 0, 0.1, 1 }, { 0.48, 0, 0.1, 1 } }) do
			Kit.box(m, r[3], 0.1, r[4], r[1], 0.8, r[2], legColor, M.wood, { collide = false })
		end
		Kit.cyl(m, 1.55, 0.28, 0, h - 0.16, 0, P.wood_light, M.wood)
		local df = Kit.detail(m, "furnish")
		Kit.cyl(df, 1.6, 0.06, 0, h - 0.29, 0, P.wood_dark, M.wood, nc())
		if seatMat == M.fabric then
			Kit.cyl(m, 1.45, 0.2, 0, h + 0.02, 0, seatColor, M.fabric, { collide = false })
			Kit.cyl(df, 1.47, 0.04, 0, h - 0.07, 0, P.gold, M.fabric, nc())
			Kit.ball(df, 0.14, 0, h + 0.13, 0, P.gold, M.fabric, nc())
		else
			-- wood grain rings on the bare seat
			Kit.cyl(df, 1.0, 0.02, 0, h, 0, P.wood, M.wood, nc())
			Kit.cyl(df, 0.5, 0.025, 0, h + 0.005, 0, P.wood_light, M.wood, nc())
		end
	end
	point(root, "SitPoint", 0, h, 0, 0)
end

-- Plain counter: cabinet, wooden top, chef ledge, kick plate and foot rail.
-- Detail_counter (renovation "hinoki counter"): slats, brass hooks and brackets, light strip,
-- hinoki top and edge band, plate niche. Detail_tableware: condiments on the ledge.
-- One place setting at the front of a counter module, around the spot where the dish goes:
-- chopsticks in a paper sleeve on a rest, a folded napkin and a small menu flyer
local function placeSetting(m, x, y, zFront)
	local z = zFront + 0.75
	Kit.box(m, 0.16, 0.04, 0.85, x + 0.78, y + 0.02, z, P.paper, M.smooth, nc())
	Kit.box(m, 0.05, 0.04, 0.6, x + 0.75, y + 0.06, z - 0.05, P.wood_light, M.wood, nc())
	Kit.box(m, 0.05, 0.04, 0.6, x + 0.81, y + 0.06, z - 0.05, P.wood_light, M.wood, nc())
	Kit.box(m, 0.22, 0.06, 0.1, x + 0.78, y + 0.03, z - 0.42, P.lacquer, M.smooth, nc())
	Kit.box(m, 0.4, 0.03, 0.4, x - 0.8, y + 0.015, z + 0.05, P.white, M.fabric, nc())
	local flyer = Kit.box(m, 0.48, 0.02, 0.62, x - 0.8, y + 0.04, z + 0.05, P.cream, M.smooth, { collide = false, shadow = false, rot = CFrame.Angles(0, math.rad(-8), 0) })
	Kit.text(flyer, Enum.NormalId.Top, "🍜 MENU", { color = "#B3262E", pps = 60 })
end

-- On the raised ledge: a menu stand (お品書き), a cup of chopsticks, soy sauce and chili
local function ledgeProps(m, x, y, z)
	local card = Kit.box(m, 0.7, 0.55, 0.04, x, y + 0.3, z - 0.05, P.cream, M.smooth, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(-12), 0, 0) })
	Kit.text(card, Enum.NormalId.Front, "お品書き", { color = "#2B2320", font = JP_FONT, pps = 50 })
	Kit.box(m, 0.72, 0.05, 0.2, x, y + 0.03, z + 0.05, P.wood_dark, M.wood, nc())
	Kit.cyl(m, 0.3, 0.42, x - 0.8, y + 0.21, z, P.wood_black, M.smooth, nc())
	for k = 0, 4 do
		Kit.box(m, 0.04, 0.6, 0.04, x - 0.86 + (k % 3) * 0.06, y + 0.5, z - 0.04 + math.floor(k / 3) * 0.07, P.wood_light, M.wood, nc())
	end
	Kit.cyl(m, 0.18, 0.4, x + 0.62, y + 0.2, z, P.glass, M.glass, { collide = false, shadow = false, transparency = 0.25 })
	Kit.cyl(m, 0.14, 0.26, x + 0.62, y + 0.13, z, P.wood_black, M.smooth, nc())
	Kit.cyl(m, 0.19, 0.08, x + 0.62, y + 0.44, z, P.lacquer, M.smooth, nc())
	Kit.cyl(m, 0.18, 0.26, x + 0.88, y + 0.13, z, P.vermilion, M.metal, nc())
end

local function counter(m, item, kind)
	local root = Kit.finish(m, size(item))
	local w, h, d = item.size[1], item.size[2], item.size[3]
	local dc = Kit.detail(m, "counter")
	-- cabinet (customer side faces -Z)
	Kit.box(m, w, h - 0.25, d - 0.6, 0, (h - 0.25) / 2, 0.3, P.wood_dark, M.wood)
	-- kick plate and foot rail
	Kit.box(m, w, 0.35, 0.1, 0, 0.175, -d / 2 + 0.62, P.black, M.smooth, nc())
	Kit.cylH(m, 0.12, w, 0, 0.7, -d / 2 + 0.25, P.steel, M.metal, { collide = false, reflectance = 0.1 })
	-- top with front overhang and the raised chef ledge (tsukedai) on the kitchen side
	Kit.box(m, w, 0.22, d, 0, h - 0.11, 0, P.wood_light, M.wood)
	Kit.box(m, w, 0.35, 0.5, 0, h + 0.15, d / 2 - 0.25, P.wood, M.wood, nc())
	if kind == "corner" then
		Kit.box(m, 0.5, 0.35, d - 0.5, w / 2 - 0.25, h + 0.15, -0.25, P.wood, M.wood, nc())
	elseif kind == "end" then
		Kit.box(m, 0.15, h - 0.4, d - 0.4, w / 2 - 0.075, (h - 0.4) / 2 + 0.1, 0, P.wood_black, M.wood, nc())
	end

	-- renovated look: vertical slats on the customer side with dark rails above and below
	local n = math.max(2, math.floor(w / 0.5))
	for i = 0, n - 1 do
		local x = -w / 2 + 0.25 + (w - 0.5) * i / math.max(1, n - 1)
		Kit.box(dc, 0.12, h - 0.75, 0.08, x, (h - 0.25) / 2 + 0.1, -d / 2 + 0.58, P.wood, M.wood, nc())
	end
	Kit.box(dc, w, 0.12, 0.12, 0, h - 0.5, -d / 2 + 0.56, P.wood_black, M.wood, nc())
	Kit.box(dc, w, 0.12, 0.12, 0, 0.42, -d / 2 + 0.56, P.wood_black, M.wood, nc())
	-- brass bag hooks under the overhang, brass foot rail sleeve and brackets
	for x = -w / 2 + 0.7, w / 2 - 0.4, 1.4 do
		Kit.box(dc, 0.08, 0.2, 0.08, x, h - 0.7, -d / 2 + 0.5, P.brass, M.metal, nc())
		Kit.box(dc, 0.08, 0.06, 0.2, x, h - 0.82, -d / 2 + 0.42, P.brass, M.metal, nc())
	end
	Kit.cylH(dc, 0.13, w, 0, 0.7, -d / 2 + 0.25, P.brass, M.metal, { collide = false, shadow = false, reflectance = 0.15 })
	for x = -w / 2 + 0.5, w / 2 - 0.3, 2 do
		Kit.box(dc, 0.08, 0.08, 0.36, x, 0.7, -d / 2 + 0.43, P.brass, M.metal, nc())
	end
	-- warm light strip hidden under the overhang (every counter has it: a cosy glow from the start)
	Kit.box(m, w - 0.1, 0.05, 0.08, 0, h - 0.27, -d / 2 + 0.66, P.lamp_warm, M.neon, nc())
	-- hinoki top with a dark edge band, hinoki cap on the ledge
	Kit.box(dc, w, 0.04, d, 0, h + 0.005, 0, P.hinoki, M.wood, nc())
	Kit.box(dc, w, 0.1, 0.06, 0, h - 0.17, -d / 2 - 0.02, P.wood_dark, M.wood, nc())
	Kit.box(dc, w, 0.06, 0.56, 0, h + 0.35, d / 2 - 0.25, P.hinoki, M.wood, nc())
	-- kitchen side: open niche with stacked plates and bowls
	Kit.box(dc, w - 0.4, 1.2, 0.08, 0, h - 1.05, d / 2 + 0.01, P.wood_black, M.wood, nc())
	Kit.box(dc, w - 0.4, 0.06, 0.4, 0, h - 1.05, d / 2 - 0.2, P.wood, M.wood, nc())
	for x = -w / 2 + 0.6, w / 2 - 0.5, 1 do
		for k = 0, 2 do
			Kit.cyl(dc, 0.6, 0.07, x, h - 0.98 + k * 0.08, d / 2 - 0.2, k == 2 and P.indigo or P.porcelain, M.smooth, nc())
		end
	end
	if kind == "corner" then
		Kit.box(dc, 0.56, 0.06, d - 0.5, w / 2 - 0.25, h + 0.35, -0.25, P.hinoki, M.wood, nc())
	elseif kind == "end" then
		Kit.box(dc, 0.2, 0.12, d, w / 2 - 0.1, h - 0.06, 0, P.wood_black, M.wood, nc())
	end
	-- every straight module seats one customer: a place setting in front, props on the ledge
	if kind == "straight" then
		placeSetting(m, 0, h, -d / 2)
		ledgeProps(m, 0, h + 0.33, d / 2 - 0.25)
	end
	-- renovated tableware: the lacquered condiment tray on the ledge of corner modules
	if kind == "corner" then
		condiments(Kit.detail(m, "tableware"), -0.3, h + 0.38, d / 2 - 0.25, 0)
	end
	root:SetAttribute("TopY", h)
end

local function tableTop(m, item, topColor, legColor, low)
	local root = Kit.finish(m, size(item))
	local w, h, d = item.size[1], item.size[2], item.size[3]
	if low then
		-- round chabudai with an inlaid rim and four folding legs
		local r = math.min(w, d) - 0.2
		Kit.cyl(m, r, 0.2, 0, h - 0.1, 0, topColor, M.wood)
		local df = Kit.detail(m, "furnish")
		Kit.cyl(df, r - 0.3, 0.04, 0, h + 0.005, 0, Color3.new(1, 1, 1):Lerp(topColor, 0.85), M.wood, nc())
		Kit.cyl(df, r + 0.04, 0.06, 0, h - 0.18, 0, P.wood_black, M.wood, nc())
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
			Kit.box(m, 0.3, h - 0.2, 0.3, c[1] * r * 0.3, (h - 0.2) / 2, c[2] * r * 0.3, legColor, M.wood)
		end
		Kit.box(m, r * 0.7, 0.1, 0.2, 0, h - 0.27, 0, legColor, M.wood, nc())
		Kit.box(m, 0.2, 0.1, r * 0.7, 0, h - 0.27, 0, legColor, M.wood, nc())
		-- tea set: kyusu teapot and cups on a small tray
		local dt = Kit.detail(m, "tableware")
		Kit.cyl(dt, 1.1, 0.05, 0.6, h + 0.03, -0.5, P.bamboo, M.wood, nc())
		Kit.blob(dt, 0.45, 0.4, 0.45, 0.45, h + 0.25, -0.5, P.matcha, M.smooth, nc())
		Kit.cylH(dt, 0.08, 0.3, 0.75, h + 0.3, -0.5, P.matcha, M.smooth, nc())
		Kit.cyl(dt, 0.12, 0.06, 0.45, h + 0.47, -0.5, P.wood_dark, M.smooth, nc())
		for _, cx in ipairs({ 0.85, 1.0 }) do
			Kit.cyl(dt, 0.2, 0.2, cx, h + 0.15, -0.25, P.porcelain, M.smooth, nc())
		end
	else
		Kit.box(m, w, 0.2, d, 0, h - 0.1, 0, topColor, M.wood)
		local df = Kit.detail(m, "furnish")
		Kit.box(df, w - 0.1, 0.06, d - 0.1, 0, h + 0.005, 0, Color3.new(1, 1, 1):Lerp(topColor, 0.85), M.wood, nc())
		Kit.box(df, w + 0.04, 0.08, d + 0.04, 0, h - 0.18, 0, legColor, M.wood, nc())
		Kit.box(m, 0.4, h - 0.5, 0.4, 0, (h - 0.5) / 2 + 0.2, 0, legColor, M.wood)
		Kit.box(m, math.min(w, 2.2), 0.2, 0.4, 0, 0.1, 0, legColor, M.wood)
		Kit.box(m, 0.4, 0.2, math.min(d, 2.2), 0, 0.1, 0, legColor, M.wood)
		Kit.box(m, w - 0.6, 0.15, 0.3, 0, h - 0.28, 0, legColor, M.wood, nc())
		-- brass caps on the cross feet
		for _, c in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
			Kit.box(df, 0.44, 0.22, 0.44, c[1] * (math.min(w, 2.2) / 2 - 0.2), 0.11, c[2] * (math.min(d, 2.2) / 2 - 0.2), P.brass, M.metal, nc())
		end
		-- condiments along the back edge and a folded menu card
		local dt = Kit.detail(m, "tableware")
		condiments(dt, 0, h, d / 2 - 0.3, 0)
		Kit.wedge(dt, 0.5, 0.4, 0.3, CFrame.new(-w / 2 + 0.45, h + 0.2, d / 2 - 0.3), P.paper_warm, M.smooth, nc())
		Kit.box(dt, 0.42, 0.12, 0.02, -w / 2 + 0.45, h + 0.21, d / 2 - 0.32, P.lacquer, M.smooth, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(37), 0, 0) })
	end
	root:SetAttribute("TopY", h)
end
local function chair(m, item, color, mat)
	local root = Kit.finish(m, size(item))
	local seatH = item.fn.height
	for _, c in ipairs({ { -0.6, -0.6 }, { 0.6, -0.6 }, { 0.6, 0.6 }, { -0.6, 0.6 } }) do
		Kit.box(m, 0.18, seatH - 0.12, 0.18, c[1], (seatH - 0.12) / 2, c[2], color, mat)
	end
	Kit.box(m, 1.5, 0.15, 1.5, 0, seatH - 0.06, 0, color, mat)
	Kit.box(Kit.detail(m, "furnish"), 1.4, 0.08, 1.4, 0, seatH + 0.02, 0, P.paper_warm, M.fabric, { collide = false })
	-- backrest on +Z (the sitter faces -Z)
	Kit.box(m, 0.16, 1.6, 0.16, -0.6, seatH + 0.8, 0.66, color, mat)
	Kit.box(m, 0.16, 1.6, 0.16, 0.6, seatH + 0.8, 0.66, color, mat)
	Kit.box(m, 1.36, 0.3, 0.1, 0, seatH + 1.45, 0.66, color, mat)
	Kit.box(m, 1.2, 0.12, 0.08, 0, seatH + 0.9, 0.66, color, mat)
	point(root, "SitPoint", 0, seatH, 0, 0)
end

-- the golden VIP table (VIP pass): black lacquer top with a gold inlay and rim, gold pedestal and
-- feet, a small gold plaque with a crown and a vase with a sakura sprig
local function goldTable(m, item)
	local root = Kit.finish(m, size(item))
	local w, h, d = item.size[1], item.size[2], item.size[3]
	local gold = { reflectance = 0.25 }
	Kit.box(m, w, 0.2, d, 0, h - 0.1, 0, P.black, M.smooth, { reflectance = 0.12 })
	local df = Kit.detail(m, "furnish")
	Kit.box(df, w + 0.06, 0.08, d + 0.06, 0, h - 0.17, 0, P.gold, M.foil, nc())
	Kit.box(df, w - 0.5, 0.02, d - 0.5, 0, h + 0.005, 0, P.gold, M.foil, { collide = false, shadow = false })
	Kit.box(df, w - 0.62, 0.025, d - 0.62, 0, h + 0.008, 0, P.black, M.smooth, { collide = false, shadow = false, reflectance = 0.12 })
	Kit.box(m, 0.45, h - 0.5, 0.45, 0, (h - 0.5) / 2 + 0.2, 0, P.gold, M.foil, gold)
	Kit.box(m, math.min(w, 2.4), 0.2, 0.45, 0, 0.1, 0, P.gold, M.foil, gold)
	Kit.box(m, 0.45, 0.2, math.min(d, 2.4), 0, 0.1, 0, P.gold, M.foil, gold)
	for _, c in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
		Kit.ball(df, 0.34, c[1] * (math.min(w, 2.4) / 2), 0.2, c[2] * (math.min(d, 2.4) / 2), P.gold, M.foil, nc())
	end
	-- the plaque with a crown on the back edge, and a small vase with a sakura sprig
	local dt = Kit.detail(m, "tableware")
	Kit.box(dt, 0.9, 0.36, 0.06, 0, h + 0.2, d / 2 - 0.35, P.gold, M.foil, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(-12), 0, 0) })
	Kit.text(Kit.box(dt, 0.8, 0.28, 0.01, 0, h + 0.2, d / 2 - 0.39, P.gold, M.foil, { collide = false, shadow = false, transparency = 1, rot = CFrame.Angles(math.rad(-12), 0, 0) }), Enum.NormalId.Front, "👑 VIP", { color = "#5A3A10" })
	Kit.cyl(dt, 0.3, 0.45, w / 2 - 0.5, h + 0.22, 0, P.porcelain, M.smooth, nc())
	Kit.cyl(dt, 0.04, 0.7, w / 2 - 0.5, h + 0.75, 0, P.wood_dark, M.wood, nc())
	for k = 0, 4 do
		local a = k * 1.3
		Kit.ball(dt, 0.16, w / 2 - 0.5 + math.cos(a) * 0.14, h + 0.95 + (k % 2) * 0.12, math.sin(a) * 0.14, P.sakura, M.fabric, nc())
	end
	condiments(dt, -0.7, h, d / 2 - 0.3, 0)
	root:SetAttribute("TopY", h)
end

local function cushion(m, root, x, z, color, h)
	Kit.box(m, 1.7, h, 1.7, x, h / 2, z, color, M.fabric)
	Kit.box(m, 1.5, 0.04, 1.5, x, h + 0.01, z, Color3.new(1, 1, 1):Lerp(color, 0.7), M.fabric, { collide = false })
	for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
		Kit.ball(Kit.detail(m, "furnish"), 0.16, x + c[1] * 0.85, h / 2, z + c[2] * 0.85, P.gold, M.fabric, { collide = false })
	end
end

return function(Registry)
	Registry.register("stool_wood", function(m, item)
		stool(m, item, P.wood_light, M.wood, P.wood)
	end)
	Registry.register("stool_cushion", function(m, item)
		stool(m, item, P.lacquer, M.fabric, P.wood_dark)
	end)
	Registry.register("stool_swivel", function(m, item)
		stool(m, item, P.lacquer, M.leather, P.steel, true)
	end)
	Registry.register("counter_straight", function(m, item)
		counter(m, item, "straight")
	end)
	Registry.register("counter_corner", function(m, item)
		counter(m, item, "corner")
	end)
	Registry.register("counter_end", function(m, item)
		counter(m, item, "end")
	end)
	Registry.register("table_2", function(m, item)
		tableTop(m, item, P.wood_light, P.wood_dark)
	end)
	Registry.register("table_4", function(m, item)
		tableTop(m, item, P.wood_light, P.wood_dark)
	end)
	Registry.register("chabudai", function(m, item)
		tableTop(m, item, P.wood_dark, P.wood_black, true)
	end)
	Registry.register("chair_wood", function(m, item)
		chair(m, item, P.wood, M.wood)
	end)
	Registry.register("chair_lacquer", function(m, item)
		chair(m, item, P.lacquer, M.smooth)
	end)
	Registry.register("table_gold", goldTable)
	Registry.register("chair_gold", function(m, item)
		chair(m, item, P.gold, M.foil)
		-- a red velvet cushion with gold tassels instead of the paper one
		local seatH = item.fn.height
		Kit.box(Kit.detail(m, "furnish"), 1.42, 0.14, 1.42, 0, seatH + 0.07, 0, P.lacquer, M.fabric, { collide = false })
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
			Kit.ball(Kit.detail(m, "furnish"), 0.14, c[1] * 0.7, seatH + 0.06, c[2] * 0.7, P.gold, M.fabric, { collide = false })
		end
	end)
	Registry.register("zabuton", function(m, item)
		local root = Kit.finish(m, size(item))
		cushion(m, root, 0, 0, P.indigo, 0.35)
		point(root, "SitPoint", 0, 0.4, 0, 0)
	end)
	Registry.register("booth", function(m, item)
		local root = Kit.finish(m, size(item))
		local w, h = item.size[1], item.size[2]
		-- two benches facing each other along Z
		for side = -1, 1, 2 do
			local z = side * 1.85
			Kit.box(m, w, 1.6, 1.3, 0, 0.8, z, P.wood_dark, M.wood)
			Kit.box(m, w - 0.2, 0.3, 1.2, 0, 1.75, z, P.lacquer_dark, M.leather)
			Kit.box(m, w, h - 1.6, 0.3, 0, 1.6 + (h - 1.6) / 2, z + side * 0.5, P.wood_dark, M.wood)
			Kit.box(m, w - 0.3, h - 2.2, 0.15, 0, 1.9 + (h - 2.2) / 2, z + side * 0.33, P.lacquer_dark, M.leather, { collide = false })
		end
		Kit.box(m, w - 1.2, 0.2, 2, 0, 2.6, 0, P.wood_light, M.wood)
		Kit.box(m, 0.4, 2.4, 0.4, 0, 1.3, 0, P.wood_black, M.wood)
		local df = Kit.detail(m, "furnish")
		Kit.box(df, w - 1.25, 0.08, 2.05, 0, 2.48, 0, P.wood_dark, M.wood, nc())
		Kit.box(df, 1.6, 0.15, 0.8, 0, 0.08, 0, P.wood_black, M.wood, nc())
		condiments(Kit.detail(m, "tableware"), 0, 2.7, 0, 90)
		-- kumiko lattice panels on top of both backrests and dark cap rails
		for side = -1, 1, 2 do
			local z = side * 1.85 + side * 0.5
			Kit.box(df, w, 0.12, 0.36, 0, h + 0.06, z, P.wood_black, M.wood, nc())
			Kit.box(df, w - 0.2, 0.7, 0.06, 0, h + 0.47, z, P.paper, M.smooth, { collide = false, shadow = false, transparency = 0.1 })
			for x = -w / 2 + 0.1, w / 2 - 0.05, 0.45 do
				Kit.box(df, 0.05, 0.7, 0.1, x, h + 0.47, z, P.wood_dark, M.wood, nc())
			end
			for _, y in ipairs({ h + 0.3, h + 0.6 }) do
				Kit.box(df, w - 0.2, 0.05, 0.1, 0, y, z, P.wood_dark, M.wood, nc())
			end
			Kit.box(df, w, 0.1, 0.2, 0, h + 0.86, z, P.wood_black, M.wood, nc())
		end
		local i = 0
		for side = -1, 1, 2 do
			for _, x in ipairs({ -1.2, 1.2 }) do
				i += 1
				point(root, "Seat" .. i, x, 1.9, side * 1.85, side < 0 and 180 or 0)
				point(root, "Dish" .. i, x, 2.7, side * 0.55, 0)
			end
		end
		root:SetAttribute("TopY", 2.7)
	end)
	Registry.register("zashiki_table", function(m, item)
		local root = Kit.finish(m, size(item))
		Kit.box(m, 4, 0.2, 2.4, 0, 1.2, 0, P.wood_black, M.wood)
		Kit.box(m, 3.9, 0.04, 2.3, 0, 1.31, 0, P.lacquer_dark, M.smooth, { collide = false })
		Kit.box(Kit.detail(m, "furnish"), 4.06, 0.08, 2.46, 0, 1.08, 0, P.gold, M.metal, nc())
		-- sake set: tokkuri flask and choko cups on a lacquer tray, plus a small ikebana
		local dt = Kit.detail(m, "tableware")
		Kit.box(dt, 0.9, 0.06, 0.5, 0, 1.36, 0, P.lacquer, M.smooth, nc())
		Kit.blob(dt, 0.28, 0.42, 0.28, -0.2, 1.58, 0, P.porcelain, M.smooth, nc())
		Kit.cyl(dt, 0.12, 0.16, -0.2, 1.85, 0, P.porcelain, M.smooth, nc())
		Kit.cyl(dt, 0.14, 0.1, 0.12, 1.44, -0.08, P.indigo, M.smooth, nc())
		Kit.cyl(dt, 0.14, 0.1, 0.3, 1.44, 0.08, P.indigo, M.smooth, nc())
		Kit.cyl(dt, 0.3, 0.3, 1.5, 1.48, 0, P.wood_black, M.smooth, nc())
		Kit.box(dt, 0.04, 0.6, 0.04, 1.5, 1.85, 0, P.leaf_dark, M.wood, nc())
		Kit.ball(dt, 0.2, 1.5, 2.15, 0, P.maple, M.smooth, nc())
		Kit.ball(dt, 0.14, 1.6, 1.98, 0.06, P.sakura, M.smooth, nc())
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
			Kit.box(m, 0.3, 1.1, 0.3, c[1] * 1.7, 0.55, c[2] * 0.95, P.wood_black, M.wood)
		end
		local i = 0
		for side = -1, 1, 2 do
			for _, x in ipairs({ -1.1, 1.1 }) do
				i += 1
				cushion(m, root, x, side * 2.2, P.lacquer, 0.3)
				point(root, "Seat" .. i, x, 0.35, side * 2.2, side < 0 and 180 or 0)
				point(root, "Dish" .. i, x, 1.32, side * 0.6, 0)
			end
		end
		root:SetAttribute("TopY", 1.32)
	end)
	Registry.register("waiting_bench", function(m, item)
		local root = Kit.finish(m, size(item))
		local w = item.size[1]
		Kit.box(m, w, 0.2, 1.2, 0, 1.5, 0, P.wood_light, M.wood)
		for _, x in ipairs({ -w / 2 + 0.4, w / 2 - 0.4 }) do
			Kit.box(m, 0.25, 1.4, 1, x, 0.7, 0, P.wood_dark, M.wood)
		end
		Kit.box(m, w, 0.5, 0.15, 0, 2.2 - 0.25, 0.6, P.wood_light, M.wood, { collide = false })
		for _, x in ipairs({ -w / 2 + 0.4, w / 2 - 0.4 }) do
			Kit.box(m, 0.15, 0.7, 0.15, x, 1.95, 0.6, P.wood_dark, M.wood, nc())
		end
		-- red felt runner (mosen) like a tea house bench
		local df = Kit.detail(m, "furnish")
		Kit.box(df, w - 0.6, 0.04, 1.1, 0, 1.62, 0, P.lacquer, M.fabric, nc())
		Kit.box(df, w - 0.6, 0.6, 0.04, 0, 1.33, -0.56, P.lacquer, M.fabric, nc())
		Kit.box(df, 0.6, 0.18, 0.5, w / 2 - 0.7, 1.73, 0.15, P.indigo, M.fabric, nc())
		for i, x in ipairs({ -1.6, 0, 1.6 }) do
			point(root, "Queue" .. i, x, 1.6, 0, 0)
		end
	end)
	-- storage racks: box slots BoxN on Root
	local function rack(m, item)
		local root = Kit.finish(m, size(item))
		local w, h, d = item.size[1], item.size[2], item.size[3]
		local rows, cols = item.fn.rows, item.fn.cols
		for _, x in ipairs({ -w / 2 + 0.1, w / 2 - 0.1 }) do
			for _, z in ipairs({ -d / 2 + 0.1, d / 2 - 0.1 }) do
				Kit.box(m, 0.15, h, 0.15, x, h / 2, z, P.steel_dark, M.metal)
			end
		end
		local slot = 0
		for r = 0, rows - 1 do
			local y = 0.15 + r * 2.0
			Kit.box(m, w - 0.1, 0.12, d - 0.1, 0, y, 0, P.wood, M.planks)
			for c = 0, cols - 1 do
				slot += 1
				local x = -w / 2 + w / cols * (c + 0.5)
				point(root, "Box" .. slot, x, y + 0.06, 0, 0)
			end
		end
		Kit.box(m, w - 0.1, 0.12, d - 0.1, 0, h - 0.06, 0, P.steel_dark, M.metal, { collide = false })
	end
	Registry.register("storage_rack", rack)
	Registry.register("storage_rack_large", rack)
end
