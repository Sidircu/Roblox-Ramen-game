--!nonstrict
-- The first two minutes (Controllers/Tutorial), the old chef who teaches them (Services/Mentor)
-- and the one-time tips that come after it (Controllers/Hints). Rewards are given by the server
-- (Services/Meta) only when the player really did the thing: a dish served, a dish washed.
return {
	-- the steps in order: meta.tutorial is the number of the one on screen (0 = not started,
	-- -1 = finished or skipped). New steps only ever go at the end, so a save halfway through
	-- keeps its place.
	Steps = { "welcome", "order", "cook", "take", "serve", "reward", "buy", "collect", "wash", "done", "goal" },
	-- the old chef: he waits for you by the door, leads the way to the kitchen and watches you
	-- work from beside the ramen station, turned towards you; at the end he hands you your first
	-- mission, waves and vanishes in a puff of smoke
	Mentor = {
		WalkSpeed = 10, -- old, but quick on his feet
		-- outside, by the door, where a new owner arrives (restaurant-local studs)
		Door = { x = -3, z = -3.5 },
		-- the rest of the time beside the ramen station, on the cook's side, in the station's own
		-- frame (x along its front, z away from the counter): he follows a station you moved.
		-- Without the station: Kitchen
		Station = "ramen_station",
		NearStation = { x = -7, z = -5.2 },
		Kitchen = { x = 4, z = 38.5 },
		-- where he stands while a step is on screen ("door"; any other step: by the station)
		StepPost = { welcome = "door" },
		-- what he does when a step starts
		StepEmote = { welcome = "wave", reward = "cheer", done = "cheer", goal = "wave" },
		-- he turns towards you while you are this close (studs), this fast (degrees a second)
		WatchRange = 70,
		TurnSpeed = 240,
		-- after the last step he waves for this long, then vanishes in a puff of smoke
		ByeSeconds = 2.2,
		-- his line in the speech bubble above his head stays this long (Controllers/Tutorial)
		BubbleSeconds = 6,
	},
	-- after the first dish is served: yen to spend in the shop at once
	ServeYen = 1000,
	-- at the end of the tutorial
	DoneSakura = 10,
	-- every step stays on screen at least this long, even when it is already done (a customer
	-- may have ordered before the step shows)
	MinStepSeconds = 3,
	-- the welcome card (how to move and use things on your device)
	WelcomeSeconds = 7,
	-- the card of the last gift, then the one with your first mission (▶ moves on sooner)
	DoneSeconds = 6,
	GoalSeconds = 10,
	-- the first card waits for the loading screen and your restaurant, at most this long
	StartWait = 30,
	-- one-time tips: id -> when it shows (see Controllers/Hints)
	Hints = {
		restock = { shelfLeft = 3 }, -- an ingredient of the menu has this many portions or fewer on the shelves
		dishes = { pile = 3 }, -- this many dirty dishes in the sink
		shop = {}, -- something in the shop can be bought
		staff = { level = 6 }, -- the first member of staff can be hired
		opensign = { dishes = 3 }, -- after this many dishes: the OPEN / CLOSED sign by the door
	},
	HintSeconds = 12, -- a tip stays this long (or until it is done)
	HintGap = 20, -- seconds between two tips
}
