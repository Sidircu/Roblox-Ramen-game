--!nonstrict
-- Readable signs: the letters of a sign must stand out from the board behind them. The board of
-- most looks is the colour chosen for it; a few looks have a board of their own (Config/Signs,
-- Styles.face: the gilded board, the dark board of the rainbow neon) and neon darkens the chosen
-- one (Styles.darken). Letters whose colour is too close to the board (a contrast under
-- Config/Signs.MinContrast) are not used: the sign shows the most readable colour of
-- Config/Signs.Fallback instead, and the editor does not offer them. Used by the sign editor
-- (Screens/Sign), the server (Services/Signs) and the 3D signs (Models/Builders/Building, Scene).
-- Pure functions, tested in tests/logic_spec.lua.
local SignColors = {}

local function linear(c)
	if c <= 0.04045 then
		return c / 12.92
	end
	return ((c + 0.055) / 1.055) ^ 2.4
end

-- { r, g, b } in 0..1 from "#RRGGBB"
function SignColors.rgb(hex)
	local h = string.gsub(hex, "#", "")
	return { tonumber(string.sub(h, 1, 2), 16) / 255, tonumber(string.sub(h, 3, 4), 16) / 255, tonumber(string.sub(h, 5, 6), 16) / 255 }
end

-- relative luminance (as WCAG measures it) of a colour { r, g, b }
function SignColors.luminance(c)
	return 0.2126 * linear(c[1]) + 0.7152 * linear(c[2]) + 0.0722 * linear(c[3])
end

-- contrast of two colours { r, g, b }: 1 for the same colour, 21 for black on white
function SignColors.contrast(a, b)
	local la, lb = SignColors.luminance(a), SignColors.luminance(b)
	if la < lb then
		la, lb = lb, la
	end
	return (la + 0.05) / (lb + 0.05)
end

-- the colour { r, g, b } behind the letters of a sign with this look and colour of board
function SignColors.face(cfg, styleId, boardId)
	local style = cfg.StyleById[styleId] or cfg.StyleById[cfg.Default.style]
	if style.face then
		return SignColors.rgb(style.face)
	end
	local board = cfg.ColorById[boardId] or cfg.ColorById[cfg.Default.board]
	local c = SignColors.rgb(board.hex)
	if style.darken then
		local k = 1 - style.darken
		c = { c[1] * k, c[2] * k, c[3] * k }
	end
	return c
end

-- true when letters of colour `textId` can be read on a board of colour `face` ({ r, g, b })
function SignColors.readableOn(cfg, face, textId)
	local text = cfg.ColorById[textId]
	return text ~= nil and SignColors.contrast(SignColors.rgb(text.hex), face) >= cfg.MinContrast
end

-- the colour id of the letters shown on a board of colour `face`: the one chosen when it can be
-- read, otherwise the most readable one of cfg.Fallback
function SignColors.pick(cfg, face, textId)
	if SignColors.readableOn(cfg, face, textId) then
		return textId
	end
	local best, bestContrast = nil, -1
	for _, id in ipairs(cfg.Fallback) do
		local k = SignColors.contrast(SignColors.rgb(cfg.ColorById[id].hex), face)
		if k > bestContrast then
			best, bestContrast = id, k
		end
	end
	return best
end

-- true when letters of colour `textId` can be read on a sign with this look and board
function SignColors.readable(cfg, styleId, boardId, textId)
	return SignColors.readableOn(cfg, SignColors.face(cfg, styleId, boardId), textId)
end

-- the colour id of the letters a sign with this look and board shows
function SignColors.text(cfg, styleId, boardId, textId)
	return SignColors.pick(cfg, SignColors.face(cfg, styleId, boardId), textId)
end

return SignColors
