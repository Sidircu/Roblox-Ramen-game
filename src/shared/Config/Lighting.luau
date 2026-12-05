--!nonstrict
-- The light of the time of day (Logic/DayLight; used by Services/Day and Controllers/Lighting).
-- Style: a cartoon Japanese street, warm and saturated (not pastel, not realistic): a bright
-- day, a long golden afternoon and a pink sunset with the lanterns already lit, a violet dusk,
-- then a blue night in which the lanterns glow amber.
return {
	Latitude = 35, -- Lighting.GeographicLatitude: the sun's path over a Japanese town

	-- Where the sun is (Lighting.ClockTime) at each hour of the game clock: { game hour, sun
	-- hour } pairs, straight lines in between. The sun rises at 6 and sets at 18 of its own clock;
	-- the afternoon is stretched so it goes down slowly: a long golden hour, and the sunset comes
	-- around 20:30 on the game clock, during the dinner rush.
	SunClock = { { 0, 0 }, { 14, 14 }, { 20.5, 18.3 }, { 22.5, 20 }, { 24, 24 } },

	-- One look per moment of the day (colours as hex):
	--   ambient / outdoor  the light in the shade, indoors and outdoors
	--   sun                tint of everything the sun shines on (ColorShift_Top)
	--   bright             strength of the sun (Lighting.Brightness)
	--   sky / horizon      the air's colour, near the sun and away from it (Atmosphere Color / Decay)
	--   tint               the colour grade of the whole picture (ColorCorrection)
	Looks = {
		dawn = { ambient = "#7C6E78", outdoor = "#8E8096", sun = "#FFC0A4", bright = 1.1, sky = "#E8B8B8", horizon = "#8A86B0", tint = "#FFEAE0" },
		day = { ambient = "#8E8476", outdoor = "#9E9486", sun = "#FFF0D6", bright = 2.5, sky = "#C2DAF0", horizon = "#86A8CC", tint = "#FFF4E4" },
		golden = { ambient = "#927460", outdoor = "#A8846E", sun = "#FFC680", bright = 2.1, sky = "#F4C79A", horizon = "#B58070", tint = "#FFE8CC" },
		sunset = { ambient = "#8A6460", outdoor = "#A0707A", sun = "#FF9C5E", bright = 1.5, sky = "#F4A484", horizon = "#9A6480", tint = "#FFDFC8" },
		dusk = { ambient = "#665A70", outdoor = "#4E5078", sun = "#A080B0", bright = 0.85, sky = "#6E6496", horizon = "#2E2E58", tint = "#FFE6D2" },
		-- blue outside, but a warm grade so lanterns and pendants glow amber
		night = { ambient = "#4A4050", outdoor = "#2E3450", sun = "#6A78B0", bright = 0.5, sky = "#2A3050", horizon = "#1A1E38", tint = "#FFE9D4" },
	},

	-- The look at each sun hour, blending from one to the next; the list goes round midnight
	Schedule = {
		{ 5.2, "night" }, { 6, "dawn" }, { 7.4, "day" }, { 14.6, "day" }, { 15.8, "golden" }, { 17.2, "golden" },
		{ 17.9, "sunset" }, { 18.35, "sunset" }, { 19.1, "dusk" }, { 20, "night" },
	},

	-- lanterns, street lights and neon signs (the lights marked NightLight) are lit between these
	-- sun hours: from the start of the golden hour to the morning
	LightsOn = 15.5,
	LightsOff = 7,

	-- screen effects (Lighting children); bloom and sun rays are off with Settings → Low graphics
	Atmosphere = { Density = 0.32, Offset = 0.2, Glare = 0.3, Haze = 1.2 },
	Bloom = { Intensity = 0.5, Size = 24, Threshold = 1.4 }, -- light: only lamps and neon glow
	Grading = { Saturation = 0.2, Contrast = 0.1, Brightness = 0.01 }, -- livelier colours
	SunRays = { Intensity = 0.06, Spread = 0.6 },
}
