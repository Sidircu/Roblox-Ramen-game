--!nonstrict
-- Robux: game passes (bought once, kept forever) and developer products (bought again and
-- again). Put the real IDs from the Creator Dashboard here (your experience → Monetization →
-- Passes / Developer Products); 0 = not on sale yet: the card is hidden in the live game, and in
-- Studio it has a free "Try" button instead of the price. In Studio (or as the game's creator) the
-- Dev window 🛠️ gives every pass and product for free too. Nothing here is needed to play: whoever
-- does not pay can do everything, whoever pays goes faster or looks better.
-- See docs/03-BILANCIAMENTO.md §11.
return {
	GamePasses = {
		-- the four passes of the relaunch plan first, in the order the 💎 window shows them
		{ id = "gp_double_yen", assetId = 0, icon = "💴", effect = { yenMult = 2 } },
		-- a chef of your own (Config/Staff.Pass) who cooks every order at every station, free, with
		-- no salary and no place in the team; he starts working when the tutorial is over
		{ id = "gp_auto_cook", assetId = 0, icon = "🤖", effect = { autoCook = true } },
		-- +25% yen, [VIP] in the chat, and the gold set: the golden VIP table with four golden chairs
		-- (VIP seats, the most comfortable), a maneki-neko, two lanterns and a noren (Config/Items)
		{ id = "gp_vip", assetId = 0, icon = "👑", effect = { yenMult = 1.25, chatTag = true, items = { table_gold = 1, chair_gold = 4, maneki_gold = 1, chochin_gold = 2, noren_gold = 1 } } },
		-- every cooking step in your restaurant takes 30% less time (you and your cooks)
		{ id = "gp_fast_kitchen", assetId = 0, icon = "⚡", effect = { stepMult = 0.7 } },
		{ id = "gp_big_tray", assetId = 0, icon = "🍱", effect = { tray = 2 } },
		{ id = "gp_express", assetId = 0, icon = "🛒", effect = { cart = 1 } }, -- big cart: one more box at a time
		{ id = "gp_extra_staff", assetId = 0, icon = "👥", effect = { staffSlots = 2 } }, -- two more places in the team
		{ id = "gp_starter", assetId = 0, icon = "🎁", effect = { yen = 10000, items = { stool_cushion = 6, neon_ramen = 1, maneki_neko = 1, sakura_tree = 1 } } },
	},
	-- group: the tab of the 💎 window ("boost", "yen" or "sakura")
	-- boost: the time of a boost runs only while its owner plays; it stops when they leave and
	-- goes on with the time it had left when they come back (Services/Monetization)
	Products = {
		-- every yen your restaurant earns (sales, tips, food truck) ×BoostX2 for 15 minutes; buying
		-- it again adds 15 more minutes
		{ id = "dp_boost_x2", productId = 0, icon = "⚡", group = "boost", effect = { boost = "x2", seconds = 900 } },
		-- a crate of rare ingredients: the next 25 dishes cooked in your restaurant all come out
		-- rare, 20 golden and 5 rainbow (RareCrate), and pay what those bowls pay
		-- (GameConfig.RareBowls)
		{ id = "dp_rare", productId = 0, icon = "✨", group = "boost", effect = { rare = 25 } },
		{ id = "dp_rush_hour", productId = 0, icon = "🔔", group = "boost", effect = { boost = "rush", seconds = 1800 } },
		{ id = "dp_golden_sign", productId = 0, icon = "🌟", group = "boost", effect = { boost = "golden", seconds = 1800 } },
		{ id = "dp_yen_s", productId = 0, icon = "💴", group = "yen", effect = { yen = 1000 } },
		{ id = "dp_yen_m", productId = 0, icon = "💴", group = "yen", effect = { yen = 5000 } },
		{ id = "dp_yen_l", productId = 0, icon = "💰", group = "yen", effect = { yen = 15000 } },
		{ id = "dp_yen_xl", productId = 0, icon = "💰", group = "yen", effect = { yen = 50000 } },
		{ id = "dp_sakura_s", productId = 0, icon = "🌸", group = "sakura", effect = { sakura = 20 } },
		{ id = "dp_sakura_m", productId = 0, icon = "🌸", group = "sakura", effect = { sakura = 120 } },
		{ id = "dp_sakura_l", productId = 0, icon = "🌸", group = "sakura", effect = { sakura = 300 } },
	},
	-- yen packs scale with the restaurant level: yen * (1 + level * YenLevelScale)
	YenLevelScale = 0.2,
	-- the ×2 boost (dp_boost_x2) multiplies every yen income of the restaurant while it lasts
	BoostX2 = 2,
	-- rush hour (dp_rush_hour): customers come this many times as often; golden sign
	-- (dp_golden_sign): tips are this many times bigger
	RushCustomers = 2,
	GoldenTips = 1.5,
	-- the crate of rare ingredients (dp_rare): every dish of the crate is Base, and one every Every
	-- is Special instead, always in the same order (nothing bought with Robux is left to chance)
	RareCrate = { Base = "gold", Special = "rainbow", Every = 5 },
	-- the chef of the auto cook pass: training level (speed, Config/Staff) and name
	AutoChef = { Level = 3, Name = "Kuma" },
	-- purchases remembered per player, so that none is ever given twice (Services/Monetization)
	ReceiptHistory = 50,
}
