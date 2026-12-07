--!nonstrict
local Format = {}

local function group(n, sep)
	local s = tostring(math.floor(math.abs(n) + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1" .. sep):reverse()
	if out:sub(1, 1) == sep then
		out = out:sub(2)
	end
	return out
end

-- Formats an integer with thousands separators for the given language.
function Format.number(n, lang)
	n = tonumber(n) or 0
	local sign = n < 0 and "-" or ""
	local sep = lang == "it" and "." or ","
	local abs = math.abs(n)
	if abs >= 1e9 then
		local v = string.format("%.2f", abs / 1e9)
		if lang == "it" then
			v = v:gsub("%.", ",")
		end
		return sign .. v .. (lang == "it" and " Mld" or "B")
	elseif abs >= 1e7 then
		local v = string.format("%.1f", abs / 1e6)
		if lang == "it" then
			v = v:gsub("%.", ",")
		end
		return sign .. v .. (lang == "it" and " Mln" or "M")
	end
	return sign .. group(abs, sep)
end

function Format.yen(n, lang)
	return "¥" .. Format.number(n, lang)
end

-- Short numbers for the HUD: 9.850, 12.3K, 4.56M, 7.8B, 1.2T (12,3K in Italian). Numbers under
-- `from` (default 1000) keep every digit; the rest are cut down, never rounded up, so a counter
-- never shows more than there is.
local UNITS = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
function Format.short(n, lang, from)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs < (from or 1000) then
		return Format.number(n, lang)
	end
	local sign = n < 0 and "-" or ""
	for _, u in ipairs(UNITS) do
		if abs >= u[1] then
			-- (a hair added before cutting, so 4.56 stored as 4.5599999 still reads 4.56)
			local v = abs / u[1] + 1e-9
			local s
			if v >= 100 then
				s = tostring(math.floor(v))
			elseif v >= 10 then
				s = string.format("%.1f", math.floor(v * 10) / 10)
			else
				s = string.format("%.2f", math.floor(v * 100) / 100)
			end
			if string.find(s, ".", 1, true) then
				s = string.gsub(s, "0+$", "")
				s = string.gsub(s, "%.$", "")
			end
			if lang == "it" then
				s = string.gsub(s, "%.", ",")
			end
			return sign .. s .. u[2]
		end
	end
	return Format.number(n, lang)
end

function Format.yenShort(n, lang, from)
	return "¥" .. Format.short(n, lang, from)
end

function Format.sakura(n, lang)
	return "🌸" .. Format.number(n, lang)
end

function Format.decimal(n, digits, lang)
	local s = string.format("%." .. (digits or 1) .. "f", n)
	if lang == "it" then
		s = s:gsub("%.", ",")
	end
	return s
end

function Format.clock(hours)
	local h = math.floor(hours) % 24
	local m = math.floor((hours - math.floor(hours)) * 60)
	return string.format("%02d:%02d", h, m)
end

function Format.duration(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	if h > 0 then
		return string.format("%dh %02dm", h, m)
	elseif m > 0 then
		return string.format("%dm %02ds", m, s)
	end
	return string.format("%ds", s)
end

return Format
