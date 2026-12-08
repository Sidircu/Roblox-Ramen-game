--!nonstrict
-- Restaurant zones. Rects are { x0, z0, x1, z1 } relative to the plot origin (street side is -Z).
-- area: dining | kitchen | storage | outdoor | garden | tatami
-- room: walls are generated between different rooms and around the building.
-- floorStyle / wallStyle: the surfaces (Config/Surfaces) a zone starts with; kitchens start tiled
-- and storage rooms in concrete, so the areas read apart by their floors, not by walls.
-- openings: doors in walls ({ floor, axis = "z" (wall along X at z = at) | "x" (wall along Z at x = at), from, to }).
-- stairs: corner (L-shaped) staircases. flights = { {rect, dir, from, to} } rising in `dir`
-- ("+z", "+x", "-x") from height `from` to `to` (0..1 of the floor height); landing = flat rect;
-- rects = everything the stairs occupy on the lower floor; hole = opening in the floor above
-- (railings on every side but `exitSide`); entry/exit = where you step on / off.
-- The restaurant is laid out at real scale for the avatars: the base is 72 x 56 studs.
local function cornerStairs(floor, side)
	-- side = -1: along the west wall (1.6 studs from it) turning towards +X; side = 1: mirrored on
	-- the east wall. Flights 8 studs wide and 12.5 long (13 low steps each, about 31 degrees) and an
	-- 8 x 8 landing on a chest of drawers; railings on both sides of both flights, because the wall
	-- beside the stairs goes away when the room beyond it is built
	local s = side
	local zA, zB, zC = 3, 15.5, 23.5
	local x0, x1 = s < 0 and -34 or 26, s < 0 and -26 or 34 -- first flight and landing
	local bx0, bx1 = s < 0 and -26 or 13, s < 0 and -13 or 26 -- second flight
	local outerX = s < 0 and x0 + 0.2 or x1 - 0.2
	return {
		floor = floor,
		flights = {
			{ rect = { x0, zA, x1, zB }, dir = "+z", from = 0, to = 0.5 },
			{ rect = { bx0, zB, bx1, zC }, dir = s < 0 and "+x" or "-x", from = 0.5, to = 1 },
		},
		landing = { x0, zB, x1, zC },
		rects = { { x0, zA, x1, zB }, { x0, zB, x1, zC }, { bx0, zB, bx1, zC } },
		hole = { math.min(x0, bx0), zB, math.max(x1, bx1), zC },
		rect = { math.min(x0, bx0), zA, math.max(x1, bx1), zC },
		entry = { x = (x0 + x1) / 2, z = zA - 1 },
		exit = { x = s < 0 and bx1 + 1.5 or bx0 - 1.5, z = (zB + zC) / 2 },
		exitSide = s < 0 and "x+" or "x-",
		railSides = { { -1, 1 }, { -1, 1 } },
		-- the landing's two outer sides (the wall side and the back)
		landingRails = { { outerX, zB + 0.2, outerX, zC - 0.2 }, { x0 + 0.2, zC - 0.2, x1 - 0.2, zC - 0.2 } },
		landingBase = true,
		-- drawers in the first flight's side that faces the room (+1 / -1 across the flight)
		drawerSide = s < 0 and 1 or -1,
		-- kept clear so the stairs can be reached (lower floor) and left (upper floor)
		entryRect = { x0, 0.6, x1, zA },
		exitRect = s < 0 and { bx1, zB, bx1 + 3, zC } or { bx0 - 3, zB, bx0, zC },
	}
end

local list = {
	{
		id = "zone_base", lv = 1, cost = 0, requires = {},
		zones = {
			{ id = "base_dining", rect = { -36, 0, 36, 32 }, floor = 0, area = "dining", room = "main" },
			-- 14 deep: stations behind the counter, a 9-stud aisle, the kitchen line on the back wall
			{ id = "base_kitchen", rect = { -36, 32, 36, 46 }, floor = 0, area = "kitchen", room = "main", floorStyle = "floor_tiles" },
			{ id = "base_storage", rect = { 36, 24, 60, 56 }, floor = 0, area = "storage", room = "storage", floorStyle = "floor_concrete" },
		},
		openings = {
			{ floor = 0, axis = "z", at = 0, from = -4, to = 4, kind = "entrance" },
			{ floor = 0, axis = "x", at = 36, from = 38, to = 45, kind = "door" },
			{ floor = 0, axis = "z", at = 24, from = 45, to = 55, kind = "loading" },
		},
	},
	{ id = "zone_east", lv = 3, cost = 3000, requires = { "zone_base" }, zones = { { id = "east_dining", rect = { -68, 0, -36, 32 }, floor = 0, area = "dining", room = "main" } } },
	{ id = "zone_storage2", lv = 5, cost = 6000, requires = { "zone_base" }, zones = { { id = "storage2", rect = { 60, 24, 84, 56 }, floor = 0, area = "storage", room = "storage", floorStyle = "floor_concrete" } } },
	{ id = "zone_west", lv = 8, cost = 12000, requires = { "zone_east" }, zones = { { id = "west_dining", rect = { -100, 0, -68, 56 }, floor = 0, area = "dining", room = "main" } } },
	{ id = "zone_terrace", lv = 12, cost = 50000, requires = { "zone_base" }, zones = { { id = "terrace", rect = { -36, -10, 36, 0 }, floor = 0, area = "outdoor", outdoor = true, gaps = { { axis = "z", at = -10, from = -4, to = 4 } } } } },
	-- a kitchen car parked on the sidewalk in front of the west hall (spot = the middle of the
	-- truck, its serving hatch towards the street): it sells dishes of the menu by itself while the
	-- restaurant is open (Services/FoodTruck, GameConfig.FoodTruck). Until it is bought a "for sale"
	-- sign stands on the spot. The customers' paths from the street to the door pass well clear of it.
	{ id = "zone_foodtruck", lv = 14, cost = 60000, requires = { "zone_west" }, cosmetic = true, popularity = 0.05, spot = { x = -84, z = -4.2 } },
	{
		id = "zone_garden", lv = 15, cost = 75000, requires = { "zone_base" },
		zones = { { id = "garden", rect = { -36, 46, 12, 82 }, floor = 0, area = "garden", outdoor = true } },
		openings = { { floor = 0, axis = "z", at = 46, from = -17, to = -10, kind = "door" } },
	},
	{
		id = "zone_tatami", lv = 18, cost = 110000, requires = { "zone_west" },
		zones = { { id = "tatami", rect = { -100, 56, -68, 88 }, floor = 0, area = "tatami", room = "tatami", floorStyle = "floor_tatami", wallStyle = "wall_shoji" } },
		openings = { { floor = 0, axis = "z", at = 56, from = -88, to = -81, kind = "door" } },
	},
	{ id = "zone_kitchen_pro", lv = 20, cost = 140000, requires = { "zone_east" }, zones = { { id = "kitchen_pro", rect = { -68, 32, -36, 46 }, floor = 0, area = "kitchen", room = "main", floorStyle = "floor_tiles" } } },
	{
		id = "zone_floor2", lv = 25, cost = 220000, requires = { "zone_base" },
		zones = { { id = "floor2", rect = { -36, 0, 36, 46 }, floor = 1, area = "dining", room = "f2" } },
		stairs = { cornerStairs(0, -1) },
	},
	{ id = "sign_rooftop", lv = 28, cost = 180000, requires = { "zone_base" }, popularity = 0.3, cosmetic = true, reno = "exterior" },
	{ id = "facade_deluxe", lv = 30, cost = 250000, requires = { "zone_base" }, ambience = 60, cosmetic = true, reno = "exterior" },
	{
		id = "zone_rooftop", lv = 35, cost = 360000, requires = { "zone_floor2" },
		zones = { { id = "rooftop", rect = { -36, 0, 36, 46 }, floor = 2, area = "outdoor", outdoor = true } },
		stairs = { cornerStairs(1, 1) },
	},
	-- Renovations: the starting restaurant is plain; these add the detailed look piece by piece.
	-- reno = tab group; the shell builder reads the owned ids, `style` keeps the matching
	-- Detail_<style> group inside placeable models (see Registry.build).
	{ id = "reno_storage", lv = 2, cost = 800, requires = { "zone_base" }, cosmetic = true, reno = "interior", ambience = 2 },
	{ id = "reno_wainscot", lv = 3, cost = 2500, requires = { "zone_base" }, cosmetic = true, reno = "interior", ambience = 5 },
	{ id = "reno_kitchen_tiles", lv = 4, cost = 3000, requires = { "zone_base" }, cosmetic = true, reno = "interior", ambience = 3 },
	{ id = "reno_facade", lv = 4, cost = 4500, requires = { "zone_base" }, cosmetic = true, reno = "exterior", ambience = 6, popularity = 0.03 },
	{ id = "reno_entrance", lv = 5, cost = 8000, requires = { "zone_base" }, cosmetic = true, reno = "exterior", ambience = 8, popularity = 0.04 },
	{ id = "reno_counter", lv = 6, cost = 10000, requires = { "zone_base" }, cosmetic = true, reno = "furniture", style = "counter", ambience = 10 },
	{ id = "reno_eaves", lv = 7, cost = 14000, requires = { "zone_base" }, cosmetic = true, reno = "exterior", ambience = 10, popularity = 0.04 },
	{ id = "reno_kitchen_gear", lv = 8, cost = 16000, requires = { "zone_base" }, cosmetic = true, reno = "furniture", style = "kitchen", ambience = 6 },
	{ id = "reno_windows", lv = 9, cost = 18000, requires = { "zone_base" }, cosmetic = true, reno = "exterior", ambience = 10 },
	{ id = "reno_beams", lv = 10, cost = 22000, requires = { "reno_wainscot" }, cosmetic = true, reno = "interior", ambience = 14 },
	{ id = "reno_tableware", lv = 11, cost = 28000, requires = { "zone_base" }, cosmetic = true, reno = "furniture", style = "tableware", ambience = 16 },
	{ id = "reno_bamboo", lv = 13, cost = 40000, requires = { "reno_facade" }, cosmetic = true, reno = "exterior", ambience = 18 },
	{ id = "reno_furnish", lv = 15, cost = 60000, requires = { "zone_base" }, cosmetic = true, reno = "furniture", style = "furnish", ambience = 24 },
}

local byId = {}
for i, e in ipairs(list) do
	e.order = i
	byId[e.id] = e
end

-- Set of detail styles owned with these zones/renovations ({ counter = true, ... })
local function styles(zones)
	local out = {}
	for _, e in ipairs(list) do
		if e.style and zones and zones[e.id] then
			out[e.style] = true
		end
	end
	return out
end

-- Every style (used by previews and thumbnails that show the finished look)
local function allStyles()
	local out = {}
	for _, e in ipairs(list) do
		if e.style then
			out[e.style] = true
		end
	end
	return out
end

return {
	list = list,
	byId = byId,
	styles = styles,
	allStyles = allStyles,
	-- Fixed points of the plot (relative to origin)
	Entrance = { x = 0, z = -1.5 },
	StreetWalkZ = -14,
	StreetEnds = { -150, 150 },
	-- The town around the restaurant, at the same scale: a 20-stud sidewalk in front of the
	-- restaurant (front wall at z = 0), a four-lane road (9 studs per lane), a wide far sidewalk
	-- and big neighbour buildings, a raised railway behind them.
	Street = {
		curb = -20,
		roadFar = -56,
		farFront = -72,
		lane = 9,
		truckLane = -24.5,
		railZ = -175,
		railY = 46,
		reach = 380,
	},
	LoadingBay = { x = 50, z = 12 },
	-- the van stops here (its middle) with the cargo door towards the storage room, a little before
	-- the loading door so the boxes have room
	TruckStop = { x = 50, z = 6 },
	-- the delivery driver leaves the boxes on the ground here: just outside the storage room's
	-- loading door (the door is x 45-55 at z = 24), on its left so the doorway stays free; a grid of
	-- spots, two boxes high
	DropZone = { x0 = 39, x1 = 47.5, z0 = 17, z1 = 23, layers = 2 },
	Supplier = { x = 35.7, y = 5, z = 35 },
	MenuBoard = { x = -12, z = -2.6 },
	-- the LED OPEN / CLOSED sign on a post on the sidewalk, just right of the door (y = the middle
	-- of the board, at eye level): using it opens or closes the restaurant
	OpenSign = { x = 7, y = 4.9, z = -2.6 },
	PlotBounds = { -110, -14, 96, 100 },
	-- strip in front of the street wall kept free for the facade details
	FacadeBand = { -110, -1.6, 96, 0 },
}
