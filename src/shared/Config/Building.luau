--!nonstrict
-- Proportions and look of the restaurant shell (Models/Scene, Models/Builders/Building) in one
-- place. Heights are studs above the storey's floor; GameConfig keeps FloorHeight / WallHeight.
-- Scale: a standard Roblox avatar is about 5 studs tall (GameConfig.Avatar keeps everybody close
-- to it), so the 9-stud doors are about 1.7 avatars, the 14-stud ceiling almost 3 and the aisles
-- of the starting restaurant 3 avatars wide or more.
return {
	-- Real glass windows in the street front of the dining rooms, so the restaurant feels open and
	-- the street is in view. Only walls that face the street (their outside towards -Z: the street,
	-- or the terrace in front of it) get them: the side and back walls stay solid for the wall
	-- decorations. Logic/Windows lays them out from this table; Placement keeps wall decorations
	-- off them.
	Windows = {
		Areas = { dining = true },
		Sill = 3, -- above the wainscot (2.85) and the table tops, so tables never hide the glass
		Head = 10, -- the top of the frame meets the beam of the "Exposed beams" renovation
		Width = 8, -- wanted width of one window: every stretch of wall gets equal windows close to it
		MinWidth = 4.5,
		MaxWidth = 10,
		Pier = 3, -- solid wall between two windows: room for a narrow picture or scroll
		CornerMargin = 1.5, -- solid wall at corners and where the room behind the wall changes
		DoorMargin = 1.2, -- beside doors
		EntranceMargin = 3, -- beside the main entrance (lanterns, parked sliding doors, pines)
		StairsGap = 2.5, -- stairs closer than this to a wall hide the windows behind them...
		StairsMargin = 0.8, -- ...with this much wall beyond their ends
		Frame = 0.3, -- width of the wooden frame around the glass
		MullionEvery = 4.5, -- one wooden upright every this many studs of glass
		Glass = { color = "#D9EEF6", transparency = 0.72, reflectance = 0.12 },
	},
	Doors = { Height = 9, LoadingHeight = 10 },
	-- Ceilings: a warm sand tone, darker than the walls so the room feels cosy, still light enough
	-- that it does not feel low (the old dark wood did). Dining rooms get thin wooden slats (every
	-- SlatStep studs) and paper lanterns every LanternStep studs; kitchens and storage rooms get
	-- bright work lights.
	Ceiling = {
		Color = "#D4BD9A",
		Material = "Plaster",
		Slat = "#A87C52",
		SlatStep = 3,
		LanternStep = 14,
		LanternDrop = 2.9, -- the lantern hangs this far below the ceiling
		LanternLight = { color = "#FFB866", range = 22, brightness = 0.8 },
		WorkLight = { color = "#FFE3B8", range = 22, brightness = 0.55 },
	},
}
