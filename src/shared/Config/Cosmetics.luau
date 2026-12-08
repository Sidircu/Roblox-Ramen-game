--!nonstrict
-- Cosmetics: how the restaurant looks, nothing else (no bonus, nothing needed to play). Each is
-- bought once with sakura tokens 🌸 (earned by playing, or bought with Robux: Config/Monetization)
-- and chosen in the 💎 window, "Style" tab (Services/Cosmetics). The first of each list is the
-- free default. See docs/03-BILANCIAMENTO.md §11.
--   Bowls: the bowls and plates of every dish your restaurant cooks (Models/Builders/Food): outer
--     glaze, inner glaze, band at the rim, plates and their rim. Golden and rainbow bowls stay
--     golden and rainbow.
--   Signs: more looks for the sign over the door, next to the five free ones (Config/Signs,
--     Screens/Sign, Models/Builders/Building).
--   Themes: the outside of the restaurant for a season or a mood (Models/Builders/Building
--     B.theme): along the street front of the dining rooms, never in anybody's way.
local Bowls = {
	{ id = "bowl_classic", icon = "🍜", sakura = 0 },
	{ id = "bowl_sakura", icon = "🌸", sakura = 40, outer = "#F7B7C9", inner = "#FFF4F7", band = "#FFFFFF", plate = "#FCE6ED", rim = "#E88AA8", dots = "#FFFFFF" },
	{ id = "bowl_indigo", icon = "💙", sakura = 40, outer = "#F7F5F0", inner = "#F2EFE8", band = "#2E4A8C", plate = "#F7F5F0", rim = "#2E4A8C", dots = "#2E4A8C" },
	{ id = "bowl_jade", icon = "🍵", sakura = 60, outer = "#9CC5A8", inner = "#E6F2E8", band = "#5E8F6A", plate = "#CFE6D6", rim = "#5E8F6A" },
	{ id = "bowl_festival", icon = "🎏", sakura = 60, outer = "#D9363E", inner = "#FFF4E0", band = "#FFFFFF", plate = "#FFF4E0", rim = "#D9363E", dots = "#FFFFFF" },
	{ id = "bowl_kintsugi", icon = "✨", sakura = 90, outer = "#26262C", inner = "#3A3A42", band = "#D4A23C", plate = "#26262C", rim = "#D4A23C", veins = "#E8B84A" },
}

-- sign styles sold here (the free ones are Config/Signs.Styles without a price)
local Signs = {
	{ id = "gold", icon = "🥇", sakura = 80 },
	{ id = "sakura", icon = "🌸", sakura = 80 },
	{ id = "rainbow", icon = "🌈", sakura = 120 },
}

local Themes = {
	{ id = "theme_none", icon = "🏮", sakura = 0 },
	{ id = "theme_winter", icon = "❄️", sakura = 120 },
	{ id = "theme_festival", icon = "🎆", sakura = 120 },
	{ id = "theme_night", icon = "🌃", sakura = 150 },
}

local byId = {}
local function index(list, kind)
	for i, c in ipairs(list) do
		c.order = i
		c.kind = kind
		byId[c.id] = c
	end
end
index(Bowls, "bowl")
index(Signs, "sign")
index(Themes, "theme")

return {
	Bowls = Bowls,
	Signs = Signs,
	Themes = Themes,
	ById = byId,
	DefaultBowl = "bowl_classic",
	DefaultTheme = "theme_none",
}
