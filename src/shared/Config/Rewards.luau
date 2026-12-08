--!nonstrict
-- Roblox-style rewards: free gifts for the minutes played in a session, redeemable codes, the
-- serving combo and running. See docs/03-BILANCIAMENTO.md §11.
return {
	-- free gifts unlocked by minutes played in this session (they start again when you rejoin)
	-- yen grow with the level: yen * (1 + level * GiftYenPerLevel); boxes go to the storage room
	Gifts = {
		{ min = 2, yen = 250 },
		{ min = 5, sakura = 2 },
		{ min = 9, boxes = { salmon = 1, noodles = 1 } },
		{ min = 14, yen = 900 },
		{ min = 20, sakura = 5 },
		{ min = 28, yen = 2200 },
		{ min = 38, boxes = { broth_shoyu = 2, rice = 1 } },
		{ min = 50, sakura = 10 },
		{ min = 65, yen = 6000 },
	},
	GiftYenPerLevel = 0.12,
	-- yen given instead of boxes to a helper (boxes belong to the owner's storage room)
	GiftBoxYen = 400,
	-- codes (case does not matter), each works once per player. The launch codes (shared on the
	-- game page and in the group) give sakura tokens too, for a first bowl or theme.
	Codes = {
		RAMEN = { yen = 500 },
		SAKURA = { sakura = 5 },
		ITADAKIMASU = { yen = 1500 },
		OISHII = { sakura = 10 },
		NEWSHOP = { yen = 3000 },
		LAUNCH = { yen = 2500, sakura = 20 },
		KAMPAI = { sakura = 15 },
		GOCHISOSAMA = { yen = 5000 },
	},
	-- the game's Roblox group: whoever joins gets a gift once (Yen grows with the level like the
	-- session gifts) and earns Bonus more yen while a member. Id = the group's number (its page:
	-- roblox.com/communities/<Id>/...); 0 = no group yet: the card is hidden in the live game and
	-- says "soon" in Studio (Services/Rewards, Screens/Premium → Free).
	Group = { Id = 0, Yen = 2000, Sakura = 15, Bonus = 0.05 },
	-- serving combo: each dish served within Window seconds of the previous one raises the tip
	-- of that customer by Step, up to Max steps
	Combo = { Window = 30, Step = 0.05, Max = 10 },
	-- running: hold Shift (the 🏃 button on phones and tablets)
	RunMultiplier = 1.45,
}
