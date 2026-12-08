--!nonstrict
-- Street scenery: road, sidewalks, neighbour buildings, lamps, poles, trees, viaduct, truck, train.
local Kit = require(script.Parent.Parent.Kit)
local P = require(script.Parent.Parent.Palette)
local Color = require(script.Parent.Parent.Parent.Util.Color)
local M = P.M

local JP_FONT = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Bold)
local S = {}

local SIGNS = { "居酒屋", "本屋", "薬局", "喫茶", "花屋", "銭湯", "焼鳥", "古着", "時計", "果物", "団子", "書道" }

local function rng(seed)
	return Random.new(seed or 7)
end

local function NC()
	return { collide = false, shadow = false }
end

-- Outdoor AC unit with a round fan grille, mounted on the wall
local function acUnit(parent, x, y, face, facing)
	local z = face - facing * 0.4
	Kit.box(parent, 1.6, 1.1, 0.7, x, y, z, P.stone_light, M.smooth, NC())
	Kit.cylH(parent, 0.8, 0.04, x - 0.25, y, z - facing * 0.36, P.steel_dark, M.metal, NC(), "z")
	Kit.cylH(parent, 0.2, 0.05, x - 0.25, y, z - facing * 0.38, P.metal, M.metal, NC(), "z")
	Kit.box(parent, 1.4, 0.08, 0.6, x, y - 0.6, z + facing * 0.05, P.steel_dark, M.metal, NC())
	Kit.cyl(parent, 0.12, 1.2, x + 0.6, y + 0.9, face - facing * 0.15, P.white, M.smooth, NC())
end

-- Apartment balcony: slab, frosted panel railing and (sometimes) laundry on a pole
local function balcony(parent, x, y, face, facing, r)
	local z = face - facing * 0.7
	Kit.box(parent, 3.6, 0.2, 1.4, x, y - 1.55, z, P.stone_light, M.concrete, NC())
	local panel = Kit.box(parent, 3.6, 1.2, 0.08, x, y - 0.85, face - facing * 1.38, P.metal, M.glass, NC())
	panel.Transparency = 0.35
	Kit.box(parent, 3.7, 0.1, 0.14, x, y - 0.22, face - facing * 1.38, P.steel_dark, M.metal, NC())
	if r:NextNumber() < 0.6 then
		Kit.cylH(parent, 0.08, 3.2, x, y + 0.9, face - facing * 0.9, P.metal, M.metal, NC())
		local colors = { P.white, P.sakura, P.navy, P.leaf_light, P.neon_yellow, P.indigo }
		for k = 0, r:NextInteger(1, 3) do
			local c = colors[r:NextInteger(1, #colors)]
			local cw = 0.6 + r:NextNumber() * 0.5
			Kit.box(parent, cw, 0.8 + r:NextNumber() * 0.4, 0.05, x - 1.2 + k * 0.85, y + 0.45, face - facing * 0.9, c, M.fabric, NC())
		end
	end
end

-- Chalkboard A-frame sign on the sidewalk
local function aframe(parent, x, z, facing)
	Kit.box(parent, 1.1, 1.6, 0.08, x, 0.4, z - facing * 0.25, P.wood_dark, M.wood, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(12), 0, 0) })
	Kit.box(parent, 0.9, 1.2, 0.04, x, 0.45, z - facing * 0.32, P.charcoal, M.slate, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(12), 0, 0) })
	Kit.box(parent, 1.1, 1.6, 0.08, x, 0.4, z + facing * 0.25, P.wood_dark, M.wood, { collide = false, shadow = false, rot = CFrame.Angles(math.rad(-12), 0, 0) })
end

-- Part placed in the local frame of `base`
local function lp(parent, base, sx, sy, sz, lx, ly, lz, rot, color, mat, props)
	local cf = base * CFrame.new(lx, ly, lz)
	if rot then
		cf = cf * rot
	end
	return Kit.part(parent, Vector3.new(sx, sy, sz), cf, color, mat, props)
end

-- Japanese city bicycle (mamachari) with a front basket; yaw in degrees, ground at -0.4
function S.bicycle(parent, x, z, yaw, color)
	local base = CFrame.new(x, -0.4, z) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	local wheel = CFrame.Angles(0, math.rad(90), 0)
	for _, wx in ipairs({ -1.1, 1.1 }) do
		lp(parent, base, 0.12, 1.7, 1.7, wx, 0.85, 0, wheel, P.charcoal, M.smooth, { collide = false, shadow = false, shape = Enum.PartType.Cylinder })
		lp(parent, base, 0.13, 1.3, 1.3, wx, 0.85, 0, wheel, P.metal, M.metal, { collide = false, shadow = false, shape = Enum.PartType.Cylinder })
	end
	lp(parent, base, 1.4, 0.12, 0.12, -0.35, 1.25, 0, CFrame.Angles(0, 0, math.rad(-35)), color, M.metal, NC())
	lp(parent, base, 1.3, 0.12, 0.12, 0.3, 1.1, 0, CFrame.Angles(0, 0, math.rad(20)), color, M.metal, NC())
	lp(parent, base, 0.12, 1.2, 0.12, -0.45, 1.4, 0, CFrame.Angles(0, 0, math.rad(-15)), color, M.metal, NC())
	lp(parent, base, 0.7, 0.18, 0.35, -0.6, 2.05, 0, nil, P.charcoal, M.leather, NC())
	lp(parent, base, 0.12, 1.1, 0.12, 0.95, 1.5, 0, CFrame.Angles(0, 0, math.rad(15)), color, M.metal, NC())
	lp(parent, base, 0.1, 0.1, 1.2, 0.85, 2.05, 0, nil, P.metal, M.metal, NC())
	lp(parent, base, 0.7, 0.5, 0.8, 1.4, 1.75, 0, nil, P.metal, M.metal, { collide = false, shadow = false, transparency = 0.3 })
	lp(parent, base, 0.9, 0.06, 0.6, -1.1, 1.75, 0, nil, P.metal, M.metal, NC())
	lp(parent, base, 0.6, 0.6, 0.06, -0.9, 0.5, 0.2, nil, color, M.metal, NC())
end

-- Round-topped red post box
function S.postBox(parent, x, z)
	Kit.box(parent, 0.5, 1.6, 0.5, x, 0.4, z, P.charcoal, M.metal)
	Kit.box(parent, 1.4, 2.0, 1.1, x, 2.2, z, P.red, M.metal)
	Kit.cylH(parent, 1.1, 1.4, x, 3.2, z, P.red, M.metal, NC(), "z")
	Kit.box(parent, 1.0, 0.12, 0.06, x, 2.8, z - 0.56, P.charcoal, M.metal, NC())
	local plate = Kit.box(parent, 0.6, 0.5, 0.04, x, 2.1, z - 0.57, P.white, M.smooth, NC())
	Kit.text(plate, Enum.NormalId.Front, "〒", { color = "#C0261E", font = JP_FONT })
end

-- Pair of recycling bins next to a vending machine
function S.bins(parent, x, z)
	for k, c in ipairs({ P.indigo, P.matcha }) do
		local bx = x + (k - 1.5) * 1.1
		Kit.box(parent, 1, 1.8, 1, bx, 0.5, z, c, M.plastic, NC())
		Kit.box(parent, 1.05, 0.15, 1.05, bx, 1.45, z, P.white, M.plastic, NC())
		Kit.cyl(parent, 0.4, 0.05, bx, 1.53, z, P.charcoal, M.smooth, NC())
	end
end

-- Round traffic sign on a pole (kind = "walk" blue, "stop" red triangle)
function S.trafficSign(parent, x, z, kind)
	Kit.cyl(parent, 0.18, 7, x, 3.1, z, P.metal, M.metal)
	if kind == "stop" then
		local tri = Kit.wedge(parent, 0.08, 1.6, 0.9, CFrame.new(x, 6.2, z - 0.45) * CFrame.Angles(0, math.rad(90), 0), P.red, M.smooth, NC())
		local _ = tri
		Kit.wedge(parent, 0.08, 1.6, 0.9, CFrame.new(x, 6.2, z + 0.45) * CFrame.Angles(0, math.rad(-90), 0), P.red, M.smooth, NC())
		local plate = Kit.box(parent, 1.4, 0.5, 0.06, x, 5.1, z, P.white, M.smooth, NC())
		Kit.text(plate, Enum.NormalId.Back, "止まれ", { color = "#C0261E", font = JP_FONT })
	else
		Kit.box(parent, 1.4, 1.4, 0.08, x, 6, z, P.navy, M.smooth, NC())
		Kit.wedge(parent, 0.04, 0.9, 0.5, CFrame.new(x - 0.25, 6, z - 0.06) * CFrame.Angles(0, math.rad(90), 0), P.white, M.smooth, NC())
		Kit.wedge(parent, 0.04, 0.9, 0.5, CFrame.new(x + 0.25, 6, z - 0.06) * CFrame.Angles(0, math.rad(-90), 0), P.white, M.smooth, NC())
	end
end

-- Manhole cover, optionally steaming
function S.manhole(parent, x, y, z, steam)
	local m = Kit.cyl(parent, 2, 0.06, x, y, z, P.stone_dark, M.metal, NC())
	Kit.cyl(parent, 1.6, 0.07, x, y, z, P.steel_dark, M.metal, NC())
	Kit.cyl(parent, 0.7, 0.08, x, y, z, P.stone_dark, M.metal, NC())
	if steam then
		Kit.particles(m, "steam", { rate = 3 })
	end
end

-- Zebra crossing across the road (road along X, centered on z), with stop lines
function S.crosswalk(parent, x, y, z, roadWidth, barLength)
	local bl = barLength or 4
	local n = math.floor(roadWidth / 1.6)
	for i = 0, n - 1 do
		Kit.box(parent, bl, 0.04, 0.8, x, y, z - roadWidth / 2 + 0.8 + i * 1.6, P.road_line, M.smooth, NC())
	end
	Kit.box(parent, 0.4, 0.04, roadWidth / 2 - 0.4, x - bl / 2 - 2, y, z + roadWidth / 4, P.road_line, M.smooth, NC())
	Kit.box(parent, 0.4, 0.04, roadWidth / 2 - 0.4, x + bl / 2 + 2, y, z - roadWidth / 4, P.road_line, M.smooth, NC())
	local word = Kit.box(parent, 3.2, 0.04, 1.6, x - bl / 2 - 4.5, y, z + roadWidth / 4, P.road, M.asphalt, NC())
	word.Transparency = 1
	Kit.text(word, Enum.NormalId.Top, "止まれ", { color = "#E8E4D8", font = JP_FONT, rotation = 90 })
end

-- Facade block with windows and an optional shop front. k scales every detail (doors, windows,
-- floors) so big buildings keep human-sized openings; detail = balconies, AC units, signs (off
-- for buildings far from the restaurant to keep the part count low).
function S.building(parent, x0, x1, zFront, depth, height, facing, color, r, k, detail)
	k = k or 1
	if detail == nil then
		detail = true
	end
	local w = x1 - x0
	local cx = (x0 + x1) / 2
	local cz = zFront + facing * depth / 2
	local body = Kit.box(parent, w, height, depth, cx, -0.4 + height / 2, cz, color, M.plaster, { collide = true })
	body.CastShadow = true
	local face = zFront - facing * 0.05
	-- shop front at street level (one or two shops)
	local awning = ({ P.lacquer, P.indigo, P.matcha, P.wood_dark, P.navy })[r:NextInteger(1, 5)]
	local shops = w > 30 and 2 or 1
	for si = 0, shops - 1 do
		local sw = w / shops
		local scx = x0 + sw * (si + 0.5)
		Kit.box(parent, sw - 1, 4.2 * k, 0.2, scx, 2.1 * k - 0.4, face, P.wood_dark, M.wood, { collide = false })
		local glass = Kit.box(parent, sw - 2, 3.4 * k, 0.1, scx, 2.0 * k - 0.4, face - facing * 0.12, P.paper_warm, M.neon, { collide = false })
		glass.Transparency = 0.3
		local panes = math.max(2, math.floor((sw - 2) / (2.2 * k)))
		for i = 1, panes - 1 do
			Kit.box(parent, 0.12 * k, 3.4 * k, 0.14, scx - sw / 2 + 1 + (sw - 2) * i / panes, 1.6 * k, face - facing * 0.16, P.wood_dark, M.wood, NC())
		end
		Kit.box(parent, sw - 2, 0.12 * k, 0.14, scx, 2.4 * k, face - facing * 0.16, P.wood_dark, M.wood, NC())
		for kk = -1, 1 do
			Kit.box(parent, 0.95 * k, 1.3 * k, 0.05, scx + kk * k, 2.75 * k, face - facing * 0.3, awning, M.fabric, NC())
		end
		Kit.wedge(parent, sw - 0.5, 0.8 * k, 1.6 * k, CFrame.new(scx, 4.8 * k - 0.4, face - facing * 0.8 * k) * CFrame.Angles(0, math.rad(facing < 0 and 180 or 0), 0), awning, M.fabric, { collide = false })
		local shopSign = Kit.box(parent, math.min(sw - 2, 6 * k), 1.1 * k, 0.15, scx, 5.8 * k - 0.4, face - facing * 0.15, P.paper, M.smooth, { collide = false })
		Kit.text(shopSign, facing < 0 and Enum.NormalId.Back or Enum.NormalId.Front, SIGNS[r:NextInteger(1, #SIGNS)], { color = "#2B2320", font = JP_FONT })
		if detail then
			local extra = r:NextNumber()
			if extra < 0.3 then
				aframe(parent, scx + sw / 2 - 1.6, face - facing * 1.6, facing)
			elseif extra < 0.55 then
				Kit.cyl(parent, 1.2, 1.1, scx - sw / 2 + 1.4, 0.15, face - facing * 0.9, P.stone_dark, M.concrete, NC())
				Kit.ball(parent, 1.6, scx - sw / 2 + 1.4, 1.3, face - facing * 0.9, P.leaf, M.leafy, NC())
			elseif extra < 0.75 then
				S.bicycle(parent, scx - sw / 2 + 2.2, face - facing * 1.3, facing < 0 and 0 or 180, ({ P.white, P.navy, P.lacquer, P.matcha })[r:NextInteger(1, 4)])
			end
		end
	end
	-- upper floor windows (lit at night)
	local floorH = 5 * k
	local first = 9 * k
	local floors = math.floor((height - first + 1) / floorH)
	for f = 0, floors - 1 do
		local y = first + f * floorH - 0.4
		local n = math.max(1, math.floor(w / (5 * k)))
		for i = 0, n - 1 do
			local x = x0 + w / n * (i + 0.5)
			local lit = r:NextNumber() < 0.55
			Kit.box(parent, 2.7 * k, 2.9 * k, 0.08, x, y, face - facing * 0.03, P.charcoal, M.metal, NC())
			local win = Kit.box(parent, 2.4 * k, 2.6 * k, 0.1, x, y, face - facing * 0.06, lit and P.lamp or P.steel_dark, lit and M.neon or M.glass, { collide = false, shadow = false })
			if lit then
				win.Transparency = 0.25
			end
			if detail then
				Kit.box(parent, 0.08, 2.6 * k, 0.12, x, y, face - facing * 0.1, P.charcoal, M.metal, NC())
				Kit.box(parent, 2.8 * k, 0.25, 0.4, x, y - 1.45 * k, face - facing * 0.2, P.wood_dark, M.wood, { collide = false })
				local roll = r:NextNumber()
				if roll < 0.25 then
					balcony(parent, x, y, face, facing, r)
				elseif roll < 0.42 then
					acUnit(parent, x + 2 * k, y - 0.9 * k, face, facing)
				elseif roll < 0.52 then
					for kk = -1, 1 do
						Kit.box(parent, 0.4, 0.35, 0.3, x + kk * 0.7, y - 1.15 * k, face - facing * 0.25, P.vermilion, M.smooth, NC())
						Kit.ball(parent, 0.5, x + kk * 0.7, y - 1.15 * k + 0.3, face - facing * 0.25, kk == 0 and P.sakura or P.leaf, M.leafy, NC())
					end
				end
			end
		end
	end
	-- floor bands between storeys
	for f = 1, floors do
		Kit.box(parent, w + 0.1, 0.3, 0.3, cx, first + (f - 0.5) * floorH - 0.4 - 0.3, face - facing * 0.1, color:Lerp(P.black, 0.18), M.concrete, NC())
	end
	-- drain pipe and roof furniture
	Kit.cyl(parent, 0.3 * k, height - 0.5, x1 - 0.35 * k, height / 2 - 0.4, face - facing * 0.2, P.stone_dark, M.metal, NC())
	local roofY = height - 0.4 + 0.6
	local roof = r:NextNumber()
	if roof < 0.35 then
		local tx, tz = cx - w / 4, cz
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
			Kit.box(parent, 0.3, 2.2, 0.3, tx + c[1] * 1.3 * k, roofY + 1.1, tz + c[2] * 1.3 * k, P.steel_dark, M.metal, NC())
		end
		Kit.cyl(parent, 4 * k, 4 * k, tx, roofY + 2.2 + 2 * k, tz, P.stone_light, M.concrete, NC())
		Kit.cyl(parent, 4.1 * k, 0.3, tx, roofY + 2.2 + 4 * k, tz, P.steel, M.metal, NC())
	elseif roof < 0.6 then
		Kit.cyl(parent, 0.2, 7 * k, cx + w / 4, roofY + 3.5 * k, cz, P.metal, M.metal, NC())
		for kk = 0, 2 do
			Kit.cylH(parent, 0.12, (1.6 - kk * 0.4) * 2 * k, cx + w / 4, roofY + 4 * k + kk * k, cz, P.metal, M.metal, NC())
		end
		for kk = 0, 2 do
			Kit.box(parent, 2.6 * k, 1.8 * k, 1.2 * k, cx - w / 4 + kk * 3 * k, roofY + 0.9 * k, cz, P.stone_light, M.smooth, NC())
		end
	elseif roof < 0.8 then
		local bw = math.min(w - 2, 16 * k)
		local bb = Kit.box(parent, bw, 5 * k, 0.4, cx, roofY + 4.5 * k, zFront + facing * 4, P.white, M.smooth, NC())
		Kit.text(bb, facing < 0 and Enum.NormalId.Back or Enum.NormalId.Front, ({ "ラーメン", "寿司", "カメラ", "牛乳", "ビール", "茶", "本屋", "薬局" })[r:NextInteger(1, 8)], { color = ({ "#C0261E", "#1E2A44", "#2F5A2A" })[r:NextInteger(1, 3)], font = JP_FONT })
		for _, bx in ipairs({ -bw / 3, bw / 3 }) do
			Kit.box(parent, 0.4, 2 * k, 0.4, cx + bx, roofY + k, zFront + facing * 4, P.steel_dark, M.metal, NC())
		end
	end
	-- vertical neon sign
	if detail and r:NextNumber() < 0.6 then
		local vs = Kit.box(parent, 1.2 * k, 5 * k, 0.3, x0 + 1 * k, math.min(height * 0.5, 18 * k), face - facing * 0.9 * k, P.charcoal, M.smooth, { collide = false })
		local word = SIGNS[r:NextInteger(1, #SIGNS)]
		local vertical = ""
		for _, c in utf8.codes(word) do
			vertical ..= utf8.char(c) .. "\n"
		end
		Kit.text(vs, facing < 0 and Enum.NormalId.Back or Enum.NormalId.Front, vertical, { color = ({ "#FF3B4A", "#3BC8FF", "#FFD23B", "#FF5AC8" })[r:NextInteger(1, 4)], glow = true, font = JP_FONT })
	end
	-- roof edge
	Kit.box(parent, w + 0.4, 0.6 * k, depth + 0.4, cx, height - 0.4 + 0.3 * k, cz, P.charcoal, M.roof, { collide = false })
	return body
end

function S.lamp(parent, x, z, facing, k)
	k = k or 1
	Kit.cyl(parent, 0.35 * k, 9 * k, x, -0.4 + 4.5 * k, z, P.charcoal, M.metal)
	Kit.cylH(parent, 0.2 * k, 2.4 * k, x, 8.4 * k, z + facing * 1.2 * k, P.charcoal, M.metal, { collide = false }, "z")
	local head = Kit.box(parent, 0.9 * k, 0.4 * k, 1.2 * k, x, 8.2 * k, z + facing * 2.2 * k, P.lamp, M.neon, { collide = false })
	Kit.light(head, "Spot", P.lamp_warm, 26 * k, 2, { face = Enum.NormalId.Bottom, angle = 100 })
end

function S.pole(parent, x, z, k)
	k = k or 1
	Kit.cyl(parent, 0.6 * k, 16 * k, x, -0.4 + 8 * k, z, P.stone_light, M.concrete)
	-- yellow and black guard sleeve, step bolts and an address plate
	for k = 0, 3 do
		Kit.cyl(parent, 0.66, 0.45, x, 0.05 + k * 0.45, z, k % 2 == 0 and P.neon_yellow or P.black, M.smooth, NC())
	end
	for k = 0, 4 do
		Kit.cylH(parent, 0.08, 0.9, x, 6 + k * 1.2, z, P.steel_dark, M.metal, NC(), k % 2 == 0 and "z" or nil)
	end
	Kit.box(parent, 0.5, 1.6, 0.66, x, 4, z, P.navy, M.smooth, NC())
	Kit.cylH(parent, 0.25 * k, 3 * k, x, 14.5 * k, z, P.wood_dark, M.wood, { collide = false })
	Kit.cylH(parent, 0.25 * k, 2.4 * k, x, 13.2 * k, z, P.wood_dark, M.wood, { collide = false })
	Kit.cyl(parent, 0.8 * k, 1.2 * k, x + 0.6 * k, 12 * k, z + 0.5 * k, P.metal, M.metal, { collide = false })
end

function S.wire(parent, a, b, sag)
	local n = 6
	for i = 0, n - 1 do
		local t1, t2 = i / n, (i + 1) / n
		local p1 = a:Lerp(b, t1) - Vector3.new(0, sag * math.sin(math.pi * t1), 0)
		local p2 = a:Lerp(b, t2) - Vector3.new(0, sag * math.sin(math.pi * t2), 0)
		Kit.part(parent, Vector3.new(0.06, 0.06, (p2 - p1).Magnitude), CFrame.lookAt((p1 + p2) / 2, p2), P.black, M.smooth, { collide = false, shadow = false })
	end
end

function S.planterTree(parent, x, z, color, k)
	k = k or 1
	Kit.box(parent, 3 * k, 0.8, 3 * k, x, 0, z, P.stone, M.concrete)
	Kit.box(parent, 2.6 * k, 0.1, 2.6 * k, x, 0.4, z, P.wood_dark, M.sand, { collide = false })
	Kit.cyl(parent, 0.6 * k, 6 * k, x, 0.4 + 3 * k, z, P.wood_dark, M.wood)
	for _, b in ipairs({ { 0, 7.5, 0, 5 }, { -1.4, 6.6, 0.6, 3.4 }, { 1.4, 6.8, -0.5, 3.6 }, { 0.4, 8.6, 0.4, 3 } }) do
		Kit.blob(parent, b[4] * k, b[4] * 0.7 * k, b[4] * k, x + b[1] * k, b[2] * k, z + b[3] * k, color, M.leafy, { collide = false })
	end
	if color == P.sakura then
		-- a few petals drifting down from the cherry trees
		local src = Kit.box(parent, 4.5 * k, 0.2, 4.5 * k, x, 6.6 * k, z, P.white, M.smooth, { collide = false, transparency = 1, shadow = false })
		src.CanQuery = false
		src.CanTouch = false
		src.Name = "Petals"
		Kit.particles(src, "petals", { rate = 1.5 })
	end
end

function S.viaduct(parent, z, y, x0, x1)
	Kit.box(parent, x1 - x0, 1.6, 8, (x0 + x1) / 2, y, z, P.concrete, M.concrete)
	Kit.box(parent, x1 - x0, 1.2, 0.4, (x0 + x1) / 2, y + 1.4, z - 3.8, P.stone_light, M.concrete, { collide = false })
	Kit.box(parent, x1 - x0, 1.2, 0.4, (x0 + x1) / 2, y + 1.4, z + 3.8, P.stone_light, M.concrete, { collide = false })
	for x = x0 + 10, x1 - 10, 30 do
		Kit.box(parent, 3, y, 4, x, y / 2 - 0.4, z, P.concrete, M.concrete)
	end
	for _, dz in ipairs({ -1.5, 1.5 }) do
		Kit.box(parent, x1 - x0, 0.2, 0.25, (x0 + x1) / 2, y + 0.9, z + dz, P.steel, M.metal, { collide = false })
	end
end

-- Train (built at the origin, moved by the client)
function S.train(cars)
	local m = Kit.model("Train")
	for i = 0, (cars or 4) - 1 do
		local x = i * 13.2
		Kit.box(m, 13, 4, 4, x, 2.3, 0, P.white, M.smooth)
		Kit.box(m, 13, 0.6, 4.05, x, 1.0, 0, P.matcha, M.smooth)
		for k = 0, 4 do
			local win = Kit.box(m, 1.6, 1.2, 4.1, x - 5 + k * 2.5, 3, 0, P.lamp, M.neon, { collide = false, shadow = false })
			win.Transparency = 0.2
		end
		Kit.box(m, 12.6, 0.3, 3.6, x, 4.4, 0, P.stone_light, M.metal)
	end
	Kit.box(m, 0.3, 1, 1, -6.6, 3, 1.2, P.lamp, M.neon, { collide = false })
	Kit.box(m, 0.3, 1, 1, -6.6, 3, -1.2, P.lamp, M.neon, { collide = false })
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
		end
	end
	Kit.finish(m, Vector3.new(cars * 13.2, 5, 4))
	return m
end

-- Delivery kei truck (front faces -X)
function S.truck()
	local m = Kit.model("Truck")
	Kit.box(m, 3.2, 3.4, 4.2, -3.2, 2.3, 0, P.white, M.smooth)
	Kit.box(m, 0.1, 1.4, 3.6, -4.82, 3, 0, P.glass, M.glass, { transparency = 0.3 })
	Kit.box(m, 6.6, 0.5, 4.2, 1.6, 1.0, 0, P.steel_dark, M.metal)
	local cargo = Kit.box(m, 6.2, 3.6, 4.2, 1.8, 3.05, 0, P.paper, M.smooth, { name = "Cargo" })
	Kit.text(cargo, Enum.NormalId.Back, "🐟 魚市場 🍚", { color = "#2E3A5C" })
	Kit.text(cargo, Enum.NormalId.Front, "🐟 魚市場 🍚", { color = "#2E3A5C" })
	for _, x in ipairs({ -3.2, 3 }) do
		for _, z in ipairs({ -2, 2 }) do
			Kit.cylH(m, 1.5, 0.6, x, 0.75, z, P.charcoal, M.rubber or M.smooth, nil, "z")
		end
	end
	local light = Kit.box(m, 0.15, 0.4, 0.8, -4.85, 1.6, 1.4, P.lamp, M.neon, { collide = false })
	Kit.light(light, "Spot", P.lamp, 20, 1.5, { face = Enum.NormalId.Left, angle = 60 })
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	Kit.finish(m, Vector3.new(10, 5, 4.2))
	return m
end

-- The food truck of the expansion zone_foodtruck (Config/Expansions): a mint kei kitchen car with a
-- cream kitchen box. Its serving hatch on the -Z side (the street) is propped open under a striped
-- awning, with a noren, two swaying lanterns, a counter with bowls and a chalkboard beside it; a
-- steaming chimney and a roof sign with the restaurant's name (ラーメン without one). The Hatch
-- attachment is where the coins of its sales pop (Services/FoodTruck). x, y, z: the middle of the
-- truck on the ground; the cab is towards -X.
local TRUCK_NOREN = { "ラ", "ー", "メ", "ン" }
S.TruckSign = "ラーメン" -- the roof sign of a restaurant without a name (World.paintSign too)
function S.foodTruck(parent, x, y, z, yaw, name)
	local m = Kit.model("FoodTruck")
	local mint = Color.hex("#8FD6C4")
	local mintDark = Color.hex("#5FB8A4")
	-- wheels with silver hubs and the chassis
	for _, wx in ipairs({ -3.3, 3.3 }) do
		for _, wz in ipairs({ -1.9, 1.9 }) do
			Kit.cylH(m, 1.7, 0.62, wx, 0.85, wz, P.charcoal, M.smooth, NC(), "z")
			Kit.cylH(m, 0.8, 0.66, wx, 0.85, wz, P.metal, M.metal, NC(), "z")
		end
	end
	Kit.box(m, 10, 0.5, 4.1, 0, 1.45, 0, P.steel_dark, M.metal)
	-- the cab: roof, windscreen, side windows, doors, lights, mirrors, grille and bumper
	Kit.box(m, 3, 3.3, 4.3, -3.5, 3.35, 0, mint, M.smooth, { name = "Cab" })
	Kit.box(m, 2.7, 0.3, 4.1, -3.45, 5.15, 0, mint, M.smooth)
	Kit.box(m, 0.08, 1.5, 3.7, -5.03, 3.95, 0, P.glass, M.glass, { collide = false, transparency = 0.25 })
	for _, s in ipairs({ -1, 1 }) do
		Kit.box(m, 1.7, 1.3, 0.06, -3.75, 4.0, s * 2.17, P.glass, M.glass, { collide = false, transparency = 0.25 })
		Kit.box(m, 0.05, 2.6, 0.04, -2.55, 3.1, s * 2.17, mintDark, M.smooth, NC())
		Kit.box(m, 0.35, 0.1, 0.06, -2.9, 3.3, s * 2.19, P.metal, M.metal, NC())
		Kit.cylH(m, 0.55, 0.1, -5.06, 2.35, s * 1.45, P.lamp, M.neon, NC())
		Kit.box(m, 0.3, 0.45, 0.12, -4.75, 4.1, s * 2.4, P.charcoal, M.smooth, NC())
		Kit.box(m, 0.08, 0.5, 0.4, 5.04, 2.3, s * 1.75, P.neon_red, M.neon, NC())
	end
	Kit.box(m, 0.06, 0.6, 1.8, -5.04, 2.35, 0, P.steel_dark, M.metal, NC())
	Kit.box(m, 0.35, 0.45, 4.4, -5.15, 1.75, 0, P.white, M.smooth, NC())
	-- the kitchen box: cream, a red band low down and a mint band under the white roof
	Kit.box(m, 7, 4.8, 4.4, 1.5, 4.1, 0, P.paper, M.smooth, { name = "Kitchen" })
	Kit.box(m, 7.04, 0.45, 4.44, 1.5, 2.35, 0, P.lacquer, M.smooth, NC())
	Kit.box(m, 7.04, 0.3, 4.44, 1.5, 6.3, 0, mint, M.smooth, NC())
	Kit.box(m, 7.3, 0.25, 4.7, 1.5, 6.62, 0, P.white, M.smooth)
	-- the open hatch: a warm lit inside framed in white, a counter with two bowls of ramen, a stack
	-- of clean bowls and a napkin box, a noren of four panels
	local inside = Kit.box(m, 5.4, 2.2, 0.06, 1.5, 4.4, -2.22, Color.hex("#5A3E2B"), M.wood, NC())
	Kit.light(inside, "Surface", P.lamp_warm, 10, 1.2, { face = Enum.NormalId.Front, angle = 120 })
	Kit.attach(inside, "Hatch", CFrame.new(0, 0.4, -1.4))
	for _, fy in ipairs({ 3.3, 5.5 }) do
		Kit.box(m, 5.64, 0.12, 0.1, 1.5, fy, -2.24, P.white, M.smooth, NC())
	end
	for _, fx in ipairs({ -1.26, 4.26 }) do
		Kit.box(m, 0.12, 2.3, 0.1, fx, 4.4, -2.24, P.white, M.smooth, NC())
	end
	Kit.box(m, 5.6, 0.16, 0.95, 1.5, 3.25, -2.68, P.wood_light, M.wood)
	for _, bx in ipairs({ 0.3, 1.9 }) do
		Kit.cyl(m, 0.8, 0.36, bx, 3.51, -2.75, P.porcelain, M.smooth, NC())
		Kit.cyl(m, 0.66, 0.04, bx, 3.64, -2.75, Color.hex("#D9A55B"), M.smooth, NC())
		Kit.ball(m, 0.24, bx - 0.15, 3.67, -2.7, Color.hex("#F2C94C"), M.smooth, NC())
		Kit.box(m, 0.05, 0.05, 0.95, bx + 0.25, 3.74, -2.75, P.wood_dark, M.wood, { collide = false, shadow = false, rot = CFrame.Angles(0, math.rad(20), math.rad(6)) })
	end
	for k = 0, 2 do
		Kit.cyl(m, 0.7, 0.2, 3.55, 3.43 + k * 0.2, -2.55, P.white, M.smooth, NC())
	end
	Kit.box(m, 0.5, 0.35, 0.35, -0.9, 3.5, -2.55, P.lacquer, M.smooth, NC())
	Kit.cylH(m, 0.1, 5.6, 1.5, 5.47, -2.3, P.wood_dark, M.wood, NC())
	for i, ch in ipairs(TRUCK_NOREN) do
		local panel = Kit.box(m, 1.28, 0.8, 0.04, 1.5 + (i - 2.5) * 1.34, 5.05, -2.3, P.navy, M.fabric, NC())
		Kit.text(panel, Enum.NormalId.Front, ch, { color = "#F7F5F0", font = JP_FONT, pps = 40 })
	end
	-- the hatch propped open: red and white stripes sloping up towards the street, a valance, two
	-- struts and two lanterns hanging from its edge
	local tilt, depth = math.rad(20), 2.4
	local hingeY, hingeZ = 5.6, -2.22
	local edgeY, edgeZ = hingeY + math.sin(tilt) * depth, hingeZ - math.cos(tilt) * depth
	for i = 1, 6 do
		local color = (i % 2 == 0) and P.white or P.lacquer
		Kit.box(m, 0.95, 0.12, depth, 1.5 + (i - 3.5) * 0.95, (hingeY + edgeY) / 2, (hingeZ + edgeZ) / 2, color, M.fabric, { collide = false, rot = CFrame.Angles(tilt, 0, 0) })
	end
	for i = 1, 6 do
		local color = (i % 2 == 0) and P.white or P.lacquer
		Kit.box(m, 0.95, 0.45, 0.06, 1.5 + (i - 3.5) * 0.95, edgeY - 0.22, edgeZ, color, M.fabric, NC())
	end
	for _, sx in ipairs({ -1, 4 }) do
		local a = Vector3.new(sx, 4.0, -2.25)
		local b = Vector3.new(sx, edgeY - 0.05, edgeZ + 0.3)
		Kit.part(m, Vector3.new(0.08, 0.08, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), P.metal, M.metal, NC())
	end
	for _, lx in ipairs({ -0.9, 3.9 }) do
		local lz = edgeZ + 0.15
		Kit.cyl(m, 0.05, 0.5, lx, edgeY - 0.7, lz, P.black, M.smooth, NC())
		Kit.cyl(m, 0.5, 0.12, lx, edgeY - 0.9, lz, P.black, M.smooth, NC())
		Kit.cyl(m, 0.5, 0.12, lx, edgeY - 2.0, lz, P.black, M.smooth, NC())
		local lantern = Kit.blob(m, 0.8, 1.05, 0.8, lx, edgeY - 1.45, lz, P.lacquer, M.fabric, NC())
		Kit.light(lantern, "Point", P.lamp_warm, 12, 1.3)
		lantern:SetAttribute("Animate", "sway")
		lantern.CanQuery = false
	end
	-- the bowl logo on the back and on the side towards the restaurant
	local back = Kit.cylH(m, 2.3, 0.06, 5.03, 4.3, 0, mint, M.smooth, NC())
	Kit.text(back, Enum.NormalId.Right, "🍜", { pps = 30 })
	local side = Kit.cylH(m, 2.3, 0.06, 1.5, 4.3, 2.23, mint, M.smooth, NC(), "z")
	Kit.text(side, Enum.NormalId.Left, "🍜", { pps = 30 })
	-- on the roof: a chimney that steams while it cooks and the sign with the restaurant's name
	Kit.cyl(m, 0.45, 1.5, 4.2, 7.45, 1.3, P.steel, M.metal, NC())
	Kit.cyl(m, 0.75, 0.14, 4.2, 8.25, 1.3, P.steel_dark, M.metal, NC())
	local puff = Kit.box(m, 0.3, 0.3, 0.3, 4.2, 8.5, 1.3, P.white, M.smooth, { collide = false, shadow = false, transparency = 1, name = "Steam" })
	puff.CanQuery = false
	Kit.particles(puff, "steam", { rate = 5 })
	for _, px in ipairs({ -0.9, 3.1 }) do
		Kit.box(m, 0.18, 0.7, 0.18, px, 7.1, -0.4, P.steel_dark, M.metal, NC())
	end
	local board = Kit.box(m, 5.2, 1.4, 0.3, 1.1, 8.15, -0.4, P.paper, M.wood, { collide = false, name = "RoofSign" })
	for _, ty in ipairs({ 7.4, 8.9 }) do
		Kit.box(m, 5.4, 0.16, 0.42, 1.1, ty, -0.4, P.lacquer, M.smooth, NC())
	end
	local label = (type(name) == "string" and name ~= "") and name or S.TruckSign
	Kit.text(board, Enum.NormalId.Front, label, { color = "#B3262E", font = JP_FONT, pps = 30 })
	Kit.text(board, Enum.NormalId.Back, label, { color = "#B3262E", font = JP_FONT, pps = 30 })
	Kit.light(board, "Surface", P.lamp, 8, 0.8, { face = Enum.NormalId.Front })
	-- a chalkboard on the sidewalk by the back of the truck
	for _, s in ipairs({ -1, 1 }) do
		Kit.box(m, 1.3, 1.9, 0.08, 6.5, 0.92, -3.2 + s * 0.3, P.wood_dark, M.wood, { collide = false, rot = CFrame.Angles(math.rad(-12 * s), 0, 0) })
	end
	local slate = Kit.box(m, 1.05, 1.4, 0.04, 6.5, 0.94, -3.56, P.charcoal, M.slate, { collide = false, rot = CFrame.Angles(math.rad(12), 0, 0) })
	Kit.text(slate, Enum.NormalId.Front, "🍜 🍣\nメニュー", { color = "#F4EBDD", pps = 40 })
	Kit.finish(m, Vector3.new(14, 9, 7))
	m:PivotTo(CFrame.new(x, y + 4.5, z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
	m.Parent = parent
	return m
end

function S.menuBoard(parent, x, z)
	local m = Kit.model("MenuBoard")
	Kit.box(m, 0.15, 4.2, 0.15, -1, 2.1, 0.6, P.wood_dark, M.wood)
	Kit.box(m, 0.15, 4.2, 0.15, 1, 2.1, 0.6, P.wood_dark, M.wood)
	local board = Kit.box(m, 2.4, 3.2, 0.2, 0, 2.4, 0, P.charcoal, M.slate, { name = "Board" })
	Kit.box(m, 2.6, 0.2, 0.3, 0, 4.1, 0, P.wood_dark, M.wood, { collide = false })
	Kit.text(board, Enum.NormalId.Front, "お品書き\n🍣 🍜 🍵", { color = "#F4EBDD", pps = 40 })
	Kit.finish(m, Vector3.new(2.6, 4.3, 1.4))
	m:PivotTo(CFrame.new(x, -0.4 + 2.15, z))
	m.Parent = parent
	return m
end

function S.supplierTablet(parent, x, y, z, yaw)
	local m = Kit.model("SupplierTablet")
	local frame = Kit.box(m, 0.15, 1.6, 2.4, 0, 0, 0, P.charcoal, M.smooth, { name = "Body" })
	local screen = Kit.box(m, 0.05, 1.3, 2.1, -0.09, 0, 0, P.white, M.neon, { collide = false })
	Kit.text(screen, Enum.NormalId.Left, "📦 発注", { color = "#2E3A5C", glow = true })
	local _ = frame
	Kit.finish(m, Vector3.new(0.3, 1.6, 2.4))
	m:PivotTo(CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
	m.Parent = parent
	return m
end

-- Ranking board (番付) on the far sidewalk, facing the restaurants (+Z): a wooden frame under a
-- small roof with four paper panels (Panel_earned, Panel_franchise, Panel_dishes, Panel_likes); the
-- client writes the top ten of every leaderboard on them in its own language (Controllers/WorldUI)
S.RankingStats = { "earned", "franchise", "dishes", "likes" }
function S.rankingBoard(parent, x, z)
	local m = Kit.model("RankingBoard")
	local n = #S.RankingStats
	local step = 8.1
	local frameW = n * step + 0.9
	local half = frameW / 2
	for _, dx in ipairs({ -(half + 0.2), half + 0.2 }) do
		Kit.box(m, 0.8, 15, 0.8, x + dx, 7.1, z, P.wood_dark, M.wood)
	end
	Kit.box(m, frameW, 11.4, 0.4, x, 7.2, z - 0.3, P.wood_dark, M.wood)
	for i, stat in ipairs(S.RankingStats) do
		Kit.box(m, 7.6, 10.4, 0.2, x + (i - (n + 1) / 2) * step, 7.2, z, P.paper, M.fabric, { collide = false, name = "Panel_" .. stat })
	end
	local header = Kit.box(m, frameW + 1.4, 2, 0.5, x, 13.9, z, P.lacquer, M.wood, { collide = false })
	Kit.text(header, Enum.NormalId.Back, "番付", { color = "#F4EBDD", font = JP_FONT, pps = 30 })
	Kit.box(m, frameW + 3.4, 0.4, 2.8, x, 15.1, z - 0.1, P.wood_dark, M.wood, { collide = false })
	Kit.box(m, frameW + 3.6, 0.15, 0.3, x, 14.85, z + 1.3, P.gold, M.metal, NC())
	for _, dx in ipairs({ -(half + 0.9), half + 0.9 }) do
		Kit.cyl(m, 0.08, 0.8, x + dx, 14.5, z + 1, P.black, M.smooth, NC())
		Kit.ball(m, 1.1, x + dx, 13.6, z + 1, P.lacquer, M.fabric, NC())
	end
	Kit.light(header, "Point", P.lamp_warm, 16, 1)
	game:GetService("CollectionService"):AddTag(m, "RankingBoard")
	m.Parent = parent
	return m
end

function S.rng(seed)
	return rng(seed)
end

return function(Registry)
	Registry.Street = S
	local _ = Color
end
