--!nonstrict
-- General tuning constants. Balance tables live in the sibling Config modules.
return {
	PlaceName = "Sakura Ramen & Sushi Tycoon",

	-- seconds after joining before a one-time notice (e.g. what a save update changed) shows
	NoticeDelay = 8,

	-- the ingredients button of the HUD shows a red dot for every ingredient of the menu with this
	-- many portions or fewer left on the shelves
	LowStock = 2,
	-- rare bowls (Logic/Rarity): a finished dish may come out rainbow or golden, rarest first;
	-- pay multiplies the price (the tip follows it), xp the experience of the dish
	RareBowls = {
		{ id = "rainbow", chance = 0.01, pay = 3, xp = 3 },
		{ id = "gold", chance = 0.05, pay = 1.5, xp = 2 },
	},

	-- Interaction
	InteractRange = 11, -- studs between character and object
	IngredientHandCapacity = 6,

	-- Look sensitivity (Settings → Sensitivity): how much faster than Roblox's own mouse
	-- sensitivity the view turns in first person; the third-person camera uses the same choice
	-- relative to Medium (Medium keeps its calm speed on phones)
	Sensitivity = { High = 2.4, Medium = 1.6, Low = 1.0 },

	-- Cameras (Controllers/Camera). Fields of view are Roblox's vertical ones, in degrees.
	Camera = {
		FirstPersonFov = 78, -- a little wider than Roblox's 70: more of the room in view
		ThirdPersonFov = 70,
		-- the "game" orbit camera (phones and tablets by default): distance from the player in
		-- studs (the wheel or a pinch zooms between OrbitMin and OrbitMax) and tilt in degrees;
		-- it starts far enough back to show most of the restaurant
		OrbitDistance = 26,
		OrbitMin = 8,
		OrbitMax = 60,
		OrbitPitch = 38,
		OrbitPitchRange = { 12, 78 },
		OrbitFocusHeight = 2.2, -- the camera looks at this point above the player's root
		-- the standard Roblox camera (Settings → Camera → Roblox): zoom limits and the distance it
		-- starts from (Roblox's own start, 12.5 studs, is very close inside a restaurant)
		ZoomMin = 6,
		ZoomMax = 70,
		ZoomStart = 18,
		-- the view from above while building: height above the player and its zoom range
		TopHeight = 48,
		TopRange = { 18, 95 },
		BaseSensitivity = 0.16, -- degrees per pixel at speed 1 (the Roblox default is much faster)
	},

	-- Building
	FloorHeight = 15, -- floor-to-floor distance
	WallHeight = 14,
	WallThickness = 0.8,
	-- height of the middle of a wall decoration above the floor when you aim at the top of a wall
	-- (the build view looks down on the walls); the server uses it too when no height is sent
	WallItemY = 6,
	CellSize = 2, -- wall generation grid
	PathCell = 1, -- walkability grid for placement validation
	PathClearance = 0.9, -- obstacles are inflated by this (corridors >= 2 studs)
	GridSizes = { 1, 5, 10 },
	RotationSteps = { 90, 45, 15 },
	SellRefund = 0.75,
	FullRefundSeconds = 30,

	-- Time of day: the restaurant is always open and the clock never stops. A game hour lasts
	-- SecondsPerHour real seconds (NightSecondsPerHour between NightFrom and NightTo, so the quiet
	-- night passes quickly); a full day is about 14 minutes. Every day at DayStartHour the day's
	-- accounts are closed (salaries, stats, daily quests, a short summary).
	Day = {
		StartClock = 10,
		DayStartHour = 6,
		SecondsPerHour = 45,
		NightSecondsPerHour = 15,
		NightFrom = 23,
		NightTo = 6,
		NightFactor = 1.6, -- customers come this much less often at night
		Peaks = { { 12, 14 }, { 19, 21 } },
		PeakFactor = 0.6,
		EarlyPeakFactor = 0.85, -- peaks are lighter for the first EarlyDays days
		EarlyDays = 2,
	},

	-- Working together: every other player working in a restaurant (a helper or co-owner who is
	-- there) adds this much to what it earns (sales and tips), up to MaxBonus. The team hears when
	-- the bonus grows, at most once every NotifyEvery seconds for the same bonus
	Coop = { BonusPerHelper = 0.10, MaxBonus = 0.30, NotifyEvery = 60 },

	-- how often the missions about the restaurant (Config/Missions stat ones) are checked, seconds
	MissionCheckEvery = 1.5,

	-- the food truck (Config/Expansions zone_foodtruck): while the restaurant is open and its owner
	-- is in the game, it sells one dish of the menu (at random) every Every seconds for PriceMult
	-- of the dish's price; the money is a sale (the income multipliers apply)
	FoodTruck = { Every = 15, PriceMult = 0.5 },

	-- Timed events of a restaurant (Services/TimedEvents), each on its own random timer (Every =
	-- seconds between two, from..to) while the restaurant is open, its owner is in the game and
	-- has reached MinLevel:
	--   Urgent: the newest order on the bar turns urgent; served within Seconds it pays Pay times
	--           its price (the tip follows), after that it is a normal order again
	--   Vip:    a VIP guest (Config/Customers cust_guest, a crown on their head) walks in; every
	--           dish they eat pays Pay times its price
	-- When nothing can happen (no order waiting, no seat or queue place) it tries again Retry
	-- seconds later.
	TimedEvents = {
		Urgent = { MinLevel = 3, Every = { 150, 270 }, Seconds = 60, Pay = 2 },
		Vip = { MinLevel = 5, Every = { 240, 420 }, Pay = 2, Type = "cust_guest" },
		Retry = 20,
	},

	-- Global leaderboards (Services/Leaderboard, the ranking boards in the street and Goals):
	-- the server reads them at most every CacheSeconds and writes the players' numbers every
	-- SubmitEvery seconds and when they leave
	Leaderboard = { CacheSeconds = 120, SubmitEvery = 300, Rows = 10 },

	-- Customers
	Customers = {
		-- easy mode: every customer type waits this many times its base patience, and the timer
		-- starts again from full when you take the order (full time to cook it)
		PatienceMult = 1.8,
		MaxNpcs = 60, -- customers and staff of the whole street
		MaxPerRestaurant = 14, -- customers of one restaurant at the same time
		BaseInterval = 18,
		MinInterval = 2.5,
		-- with this many orders waiting (+ BusyTicketsPerCook for every cook on the staff) new
		-- customers come BusyFactor times less often
		BusyTickets = 3,
		BusyTicketsPerCook = 3,
		BusyFactor = 2.5,
		MenuReadTime = { 1.5, 3 },
		FirstCustomerDelay = 2, -- the first customer walks in this soon after the restaurant opens
		StreetSpawn = { 70, 95 }, -- customers appear this far along the street (studs from the door)
		EatTime = { sushi = 12, ramen = 18, side = 8, drink = 6, dessert = 8 },
		ExtraOrderChance = 0.4,
		SecondOrderChance = 0.15,
		QueuePerBench = 3,
		BaseQueue = 2,
		StuckTeleportSeconds = 8,
		SeatHeightOffset = 1.05,
		WalkSpeed = 11,
		DefaultRating = 3.0,
		RecentReviews = 50,
	},

	-- Cooking step durations (seconds) and which upgrade speeds them up
	Steps = {
		combine = { time = 0.9, tool = "up_knife" },
		cut = { time = 1.0, tool = "up_knife" },
		roll = { time = 1.1, tool = "up_mat" },
		mold = { time = 1.0, tool = "up_mat" },
		boil = { time = 1.8, tool = "up_strainer" },
		pour = { time = 0.9, tool = "up_strainer" },
		top = { time = 0.9, tool = "up_strainer" },
		batter = { time = 0.8, tool = "up_strainer" },
		fry = { time = 1.4, tool = "up_strainer" },
		flip = { time = 1.1, tool = "up_strainer" },
	},

	-- Supply
	DeliveryOverflowBoxes = 30,
	TruckDrive = 4.5, -- seconds the delivery truck drives in (about 6 s from order to boxes)
	-- optional noodle timing: stop the needle inside the green part of the bar while the noodles
	-- boil (From..To of the step) for a perfect bowl and a bigger tip
	NoodleTiming = { From = 0.5, To = 0.8, TipBonus = 0.2 },
	DishInset = 0.85, -- studs from the edge of a counter / table to where a customer's dish goes
	TipJarFull = 600, -- yen that fill the tip jar to the top (only the look: it never overflows)
	-- the cashier (Config/Staff) walks to the jar when it holds MinTips yen, or anything after
	-- MaxWait seconds
	Cashier = { MinTips = 100, MaxWait = 60 },

	-- places for stools at the counter (Logic/CounterSeats): one in front of every module listed in
	-- Modules, Offset studs from its front edge to the stool's middle; a seat within Taken studs of
	-- a place fills it. The shop's "Counter stool" card buys Item (at its catalogue price) and puts
	-- it on the first free place (Services/Placement.buyCounterSeat). A new restaurant has six of
	-- its twelve places filled (Config/StarterLayout).
	CounterSeats = { Item = "stool_wood", Modules = { counter_straight = true }, Offset = 0.85, Taken = 1.0 },
	RescueCooldown = 600, -- free kit when broke and out of ingredients, at most every 10 minutes
	BigBoxMultiplier = 3,
	-- A box fills at most this many shelf slots: a base slot holds 1/BoxShelfSlots of a box
	-- (bigger shelves and the shelf upgrade make slots roomier); big boxes fill this many per use
	BoxShelfSlots = 2,
	ShelfItemScale = 1.3, -- largest size of the products shown in the shelf grids
	StockFlyStep = 0.06, -- seconds between two products flying from the box to the shelf

	-- Sink: hold to wash one plate every Time seconds; at most MaxPile dirty plates are drawn in the
	-- soaking basin; staff wash up to StaffBatch plates per trip
	Washing = { Time = 1.6, MaxPile = 12, StaffBatch = 8 },

	-- Dishes (plates and bowls)
	StartDishes = 20,
	DishSetSize = 6,
	DishSetPrice = 300,

	-- Freshness bonus (neta case fish or professional fridge nearby)
	FreshTipBonus = 0.10,
	FreshReviewBonus = 0.3,

	-- Economy
	StartYen = 500,
	HelperRewardShare = 0.2,

	-- Player
	WalkSpeed = 16,
	-- Avatars stay close to the standard Roblox size (about 5.2 studs from the soles to the top of
	-- the head), the size the restaurant is built for: the 9-stud doors are 1.7 avatars, the 3-stud
	-- counter is at hip height, the aisles are 3 avatars wide. A taller avatar (Rthro bodies, the
	-- tallest body scales, very big heads) is scaled down to MaxHeight when it spawns, keeping its
	-- look and proportions; all the others are left exactly as the player made them.
	Avatar = {
		MaxHeight = 5.6,
		Slack = 0.15, -- avatars up to MaxHeight + Slack are left alone
		LateCheck = 6, -- seconds after spawning it is checked once more, in case the appearance loaded unseen
	},

	-- Saving
	AutosaveSeconds = 120,
	SessionLockSeconds = 600, -- a lock older than this belongs to a crashed server
	LockWaitSeconds = 40, -- a joining server waits this long for the old one to release a profile

	DataStoreName = "Profiles_v1",

	-- Staff
	StaffWalkSpeed = 13,
	StaffSpeedPerLevel = 0.15,
	ManagerSpeedBonus = 0.10,
	MaxStaff = 12,
	AutoRestockCheck = 30,
}
