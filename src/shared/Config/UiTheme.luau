--!nonstrict
-- The look of the interface (UI/Kit): bright cartoon colours with thick navy outlines, round
-- Fredoka One letters and white words outlined in navy on every colour. One colour per kind of
-- thing, so a button says what it does before you read it:
--   green   main action, buy        gold    shop, money, rewards     orange  recipes, kitchen
--   blue    staff                   pink    decorate                 purple  rebirth, premium
--   red     danger, close           navy    outlines and dark words
return {
	Colors = {
		green = "#3DDC84",
		gold = "#FFD23F",
		orange = "#FF9F1C",
		blue = "#3AB0FF",
		pink = "#FF5DA2",
		purple = "#9B5DE5",
		red = "#FF4D4D",
		redDark = "#D93636",
		navy = "#2B2D42",
		navySoft = "#4A4E69",
		white = "#FFFFFF",
		panel = "#FFF8EC", -- body of windows and HUD pills (warm white)
		card = "#FFFFFF",
		soft = "#ECE6DA", -- tracks of bars, quiet buttons
		muted = "#6E7191", -- secondary words
		locked = "#C9CCD8", -- things you cannot use yet
	},
	-- how far each window's body is washed towards white (0 = the full colour, 1 = white)
	Tint = 0.88,
	Corner = { Button = 12, Window = 18, Panel = 14, Card = 12 },
	Stroke = { Button = 3, Window = 4, Panel = 3, Text = 2, Title = 2.5 },
	-- buttons grow under the mouse, squash when pressed and bounce back past their size
	Press = { Hover = 1.06, Down = 0.9, Overshoot = 1.05 },
	-- buttons with something waiting (a red dot) give a little hop every few seconds
	Attention = { Every = 4, Hop = 1.12, Tilt = 6 },
	-- numbers in the HUD are short past this (12.3K, 4.5M, 6.7B)
	ShortFrom = 10000,
	-- the level up screen closes by itself after this many seconds (UI/Celebrate)
	LevelUpSeconds = 5,
	-- game feel (Controllers/Effects): how far away cooking and serving effects are still drawn,
	-- how long the served bowl flies, how many hearts the customer sends
	Feel = { CookFxRange = 70, BowlFlight = 0.42, BowlArc = 2.2, Hearts = 3 },
}
