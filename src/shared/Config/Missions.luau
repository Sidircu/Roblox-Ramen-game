--!nonstrict
-- The mission chain shown at the bottom of the screen (Services/Meta, Logic/Missions): one
-- mission at a time, in order; claiming one pays its reward and the next one starts.
--   kind = an event counted from the moment the mission starts (the kinds of Services/Meta.event)
--   stat = something about the restaurant, checked live (Logic/Missions.value)
--   of   = the licence, room, staff role or kind of object the mission is about
--   n    = the target (licences, rooms and staff: 1; franchise_ready: the requirements met)
--   lv   = the level the mission is meant for: the reward grows with it, and saves from before
--          the chain start at the first mission of their level
-- Hiring missions come after the room that gives the free staff place they need
-- (Config/Staff.SlotsByZone). A franchise starts the chain again in the new city.
local list = {
	-- the first minutes: the loop, the first licence, the first room
	{ id = "m_serve_5", lv = 1, kind = "serve", n = 5 },
	{ id = "m_wash_5", lv = 1, kind = "wash", n = 5 },
	{ id = "m_lic_sashimi", lv = 2, stat = "license", of = "lic_sashimi" },
	{ id = "m_sushi_3", lv = 2, kind = "serve_sushi", n = 3 },
	{ id = "m_place_1", lv = 2, kind = "place", n = 1 },
	{ id = "m_level_3", lv = 3, stat = "level", n = 3 },
	{ id = "m_zone_east", lv = 3, stat = "zone", of = "zone_east" },
	{ id = "m_tables_2", lv = 3, stat = "items", of = "table", n = 2 },
	{ id = "m_serve_25", lv = 3, kind = "serve", n = 25 },
	-- the first helpers and the second ramen
	{ id = "m_reno_1", lv = 4, stat = "renos", n = 1 },
	{ id = "m_hire_dishwasher", lv = 4, stat = "hire", of = "staff_dishwasher" },
	{ id = "m_lic_ramen1", lv = 4, stat = "license", of = "lic_ramen1" },
	{ id = "m_tips_300", lv = 4, kind = "tips", n = 300 },
	{ id = "m_hire_waiter", lv = 5, stat = "hire", of = "staff_waiter" },
	{ id = "m_lic_sides", lv = 5, stat = "license", of = "lic_sides" },
	{ id = "m_zone_storage2", lv = 5, stat = "zone", of = "zone_storage2" },
	{ id = "m_rare_1", lv = 5, kind = "rare", n = 1 },
	{ id = "m_hire_cashier", lv = 6, stat = "hire", of = "staff_cashier" },
	{ id = "m_ambience_30", lv = 6, stat = "ambience", n = 30 },
	{ id = "m_urgent_2", lv = 6, kind = "urgent", n = 2 },
	{ id = "m_happy_15", lv = 6, kind = "happy", n = 15 },
	-- a bigger restaurant, miso ramen, the first franchise
	{ id = "m_level_7", lv = 7, stat = "level", n = 7 },
	{ id = "m_upgrades_2", lv = 7, stat = "upgrades", n = 2 },
	{ id = "m_zone_west", lv = 8, stat = "zone", of = "zone_west" },
	{ id = "m_hire_stocker", lv = 8, stat = "hire", of = "staff_stocker" },
	{ id = "m_lic_sushi2", lv = 8, stat = "license", of = "lic_sushi2" },
	{ id = "m_vip_1", lv = 8, kind = "vip", n = 1 },
	{ id = "m_lic_ramen2", lv = 9, stat = "license", of = "lic_ramen2" },
	{ id = "m_ramen_40", lv = 9, kind = "serve_ramen", n = 40 },
	{ id = "m_five_stars_5", lv = 9, kind = "five_stars", n = 5 },
	{ id = "m_earn_20k", lv = 10, kind = "earn", n = 20000 },
	{ id = "m_franchise_ready", lv = 11, stat = "franchise_ready" },
	-- for those who stay: terrace, food truck, tonkotsu, the big rooms
	{ id = "m_zone_terrace", lv = 12, stat = "zone", of = "zone_terrace" },
	{ id = "m_hire_ramen_chef", lv = 12, stat = "hire", of = "staff_ramen_chef" },
	{ id = "m_lic_griddle", lv = 12, stat = "license", of = "lic_griddle" },
	{ id = "m_zone_foodtruck", lv = 14, stat = "zone", of = "zone_foodtruck" },
	{ id = "m_lic_sushi3", lv = 14, stat = "license", of = "lic_sushi3" },
	{ id = "m_ambience_100", lv = 15, stat = "ambience", n = 100 },
	{ id = "m_zone_garden", lv = 15, stat = "zone", of = "zone_garden" },
	{ id = "m_lic_ramen3", lv = 16, stat = "license", of = "lic_ramen3" },
	{ id = "m_serve_400", lv = 17, kind = "serve", n = 400 },
	{ id = "m_zone_tatami", lv = 18, stat = "zone", of = "zone_tatami" },
	{ id = "m_hire_line_cook", lv = 18, stat = "hire", of = "staff_line_cook" },
	{ id = "m_zone_kitchen_pro", lv = 20, stat = "zone", of = "zone_kitchen_pro" },
	{ id = "m_hire_manager", lv = 20, stat = "hire", of = "staff_manager" },
	{ id = "m_lic_sushi4", lv = 22, stat = "license", of = "lic_sushi4" },
	{ id = "m_ambience_250", lv = 23, stat = "ambience", n = 250 },
	{ id = "m_zone_floor2", lv = 25, stat = "zone", of = "zone_floor2" },
	{ id = "m_lic_ramen4", lv = 25, stat = "license", of = "lic_ramen4" },
	{ id = "m_lic_dessert", lv = 28, stat = "license", of = "lic_dessert" },
	{ id = "m_level_30", lv = 30, stat = "level", n = 30 },
	{ id = "m_zone_rooftop", lv = 35, stat = "zone", of = "zone_rooftop" },
	{ id = "m_lic_sushi_master", lv = 35, stat = "license", of = "lic_sushi_master" },
	{ id = "m_lic_ramen_master", lv = 38, stat = "license", of = "lic_ramen_master" },
	{ id = "m_lic_grandmaster", lv = 45, stat = "license", of = "lic_grandmaster" },
}

local byId = {}
for i, m in ipairs(list) do
	m.order = i
	byId[m.id] = m
end

return {
	list = list,
	byId = byId,
	-- reward: yen = RewardBase x lv^RewardPow (rounded to a tidy number); every SakuraEvery-th
	-- mission also gives Sakura tokens
	RewardBase = 40,
	RewardPow = 1.6,
	SakuraEvery = 5,
	Sakura = 2,
	-- how many of the next missions the Goals window shows after the current one
	Preview = 4,
}
