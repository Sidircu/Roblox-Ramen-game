--!nonstrict
-- The light of the time of day from Config/Lighting (pure): where the sun is for a game hour,
-- the look (colours and sun strength) for a sun hour, and when the night lights are on.
-- Shared by the server's clock (Services/Day), the client (Controllers/Lighting) and the tests.
local DayLight = {}

-- straight lines between the points { { x, y }, ... } (sorted by x)
local function interp(points, x)
	local n = #points
	if x <= points[1][1] then
		return points[1][2]
	end
	for i = 2, n do
		local a, b = points[i - 1], points[i]
		if x <= b[1] then
			local span = b[1] - a[1]
			if span <= 0 then
				return b[2]
			end
			return a[2] + (b[2] - a[2]) * (x - a[1]) / span
		end
	end
	return points[n][2]
end

-- Lighting.ClockTime (where the sun is) at game hour `hour` (any number, taken modulo 24)
function DayLight.sunClock(cfg, hour)
	return interp(cfg.SunClock, hour % 24) % 24
end

local parsed = {}
-- "#RRGGBB" -> { r, g, b } from 0 to 1 (cached)
function DayLight.rgb(hex)
	local c = parsed[hex]
	if not c then
		local h = string.gsub(hex, "#", "")
		c = {
			tonumber(string.sub(h, 1, 2), 16) / 255,
			tonumber(string.sub(h, 3, 4), 16) / 255,
			tonumber(string.sub(h, 5, 6), 16) / 255,
		}
		parsed[hex] = c
	end
	return c
end

-- The two looks of cfg.Schedule around sun hour t and how far t is from the first to the second
-- (0..1); the schedule goes round midnight
function DayLight.keys(cfg, t)
	local sched = cfg.Schedule
	local n = #sched
	t = t % 24
	local ai = n
	for i = 1, n do
		if sched[i][1] <= t then
			ai = i
		end
	end
	local bi = ai % n + 1
	local span = (sched[bi][1] - sched[ai][1]) % 24
	local k = 0
	if span > 0 then
		k = ((t - sched[ai][1]) % 24) / span
	end
	return sched[ai][2], sched[bi][2], k
end

-- The look at sun hour t: every field of Config/Lighting.Looks blended between the two
-- keyframes around t, colours as { r, g, b } (0..1) and numbers as numbers
function DayLight.look(cfg, t)
	local a, b, k = DayLight.keys(cfg, t)
	local A, B = cfg.Looks[a], cfg.Looks[b]
	local out = {}
	for key, va in pairs(A) do
		local vb = B[key]
		if vb == nil then
			vb = va
		end
		if type(va) == "string" then
			local ca, cb = DayLight.rgb(va), DayLight.rgb(vb)
			out[key] = { ca[1] + (cb[1] - ca[1]) * k, ca[2] + (cb[2] - ca[2]) * k, ca[3] + (cb[3] - ca[3]) * k }
		else
			out[key] = va + (vb - va) * k
		end
	end
	return out
end

-- True while the night lights (lanterns, street lights, neon) are on at sun hour t
function DayLight.lightsOn(cfg, t)
	t = t % 24
	if cfg.LightsOn > cfg.LightsOff then
		return t >= cfg.LightsOn or t < cfg.LightsOff
	end
	return t >= cfg.LightsOn and t < cfg.LightsOff
end

return DayLight
