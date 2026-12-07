-- The open restaurant (Phase 1): the street wall of the dining room has real glass windows in
-- openings of the wall (solid, see-through, letting the sun in), solid wall beside the entrance,
-- a light ceiling, and floors that tell the areas apart (wood, kitchen tiles, concrete). An old
-- save with a wall decoration where a window now is gets it back in the inventory and is told
-- once; decorations cannot go over the glass but can go between and above the windows; the
-- "Lattice windows" renovation dresses the same windows up.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local GameConfig = Sim.shared("Config.GameConfig")
local Building = Sim.shared("Config.Building")
local Expansions = Sim.shared("Config.Expansions")
local Geometry = Sim.shared("Logic.Geometry")
local CS = game:GetService("CollectionService")
local W = Building.Windows

local wins = Geometry.compute(Expansions.list, { zone_base = true }, Expansions, Building).windows[0]
local w4, w5 = wins[4], wins[5]
local mid4 = (w4.a + w4.b) / 2
local pier = (w4.b + w5.a) / 2

-- a save from before the windows (v12): a noren over what is now glass, a scroll on what is now
-- a pier, a fan above a window and a noren on the side wall
local profile = S.Data.newProfile()
profile.v = 12
profile.meta.tutorial = -1
profile.level = 12
for _, e in ipairs({
	{ u = "p_w1", i = "noren_red", x = mid4, y = 6, z = 0.55, r = 180 },
	{ u = "p_w2", i = "kakejiku", x = pier, y = 6, z = 0.55, r = 180 },
	{ u = "p_w3", i = "fan_wall", x = (w5.a + w5.b) / 2, y = 12, z = 0.55, r = 180 },
	{ u = "p_w4", i = "noren_indigo", x = -35.45, y = 6, z = 16, r = 270 },
}) do
	e.f, e.s, e.t = 0, "w", 0
	table.insert(profile.placed, e)
end
Sim.store("ds", "Profiles_v1").__data["u_7001"] = { data = profile }

local p = Sim.addPlayer({ userId = 7001, name = "Mado" })
local d = Sim.waitFor(function()
	return S.Data.get(p) and S.Plots.ofPlayer(p) and S.Data.get(p)
end, 30)
Sim.check("the old save loads", d ~= nil and d.v >= 13, d and d.v)
local plot = S.Plots.ofPlayer(p)
local O = plot.origin

local function placed(uid)
	for _, e in ipairs(d.placed) do
		if e.u == uid then
			return e
		end
	end
	return nil
end
Sim.check("the decoration over the glass went to the inventory", placed("p_w1") == nil and (d.inventory.noren_red or 0) == 1, d.inventory.noren_red)
Sim.check("the ones between, above and beside the windows stay", placed("p_w2") and placed("p_w3") and placed("p_w4"))
local told = Sim.waitFor(function()
	for _, k in ipairs(Sim.noticesFor(p)) do
		if k == "msg.items_moved_windows" then
			return true
		end
	end
	return nil
end, GameConfig.NoticeDelay + 5)
Sim.check("the player is told, once", told == true and d.meta.windowsMoved == nil)

-- the shell: six glass panes in openings of the street wall
local glass, walls = {}, {}
for _, part in ipairs(CS:GetTagged("Wall")) do
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
		local pos = part.Position - O
		if math.abs(pos.X) < 120 and pos.Z > -30 and pos.Z < 110 then
			if part.Name == "WindowGlass" then
				table.insert(glass, part)
			elseif part.CanCollide then
				table.insert(walls, part)
			end
		end
	end
end
Sim.check("six windows in the street wall", #glass == 6, #glass)
local clear = true
for _, g in ipairs(glass) do
	if not (g.CanCollide and g.Material == Enum.Material.Glass and math.abs(g.Transparency - W.Glass.transparency) < 1e-6 and g.CastShadow == false) then
		clear = false
	end
end
Sim.check("the glass is solid, see-through and lets the sun in", clear)
local function solidAt(x, y, z)
	for _, part in ipairs(walls) do
		local pos, size = part.Position - O, part.Size
		if math.abs(x - pos.X) < size.X / 2 and math.abs(y - pos.Y) < size.Y / 2 and math.abs(z - pos.Z) < size.Z / 2 then
			return true
		end
	end
	return false
end
local open = true
for _, w in ipairs(wins) do
	if solidAt((w.a + w.b) / 2, (W.Sill + W.Head) / 2, 0) then
		open = false
	end
end
Sim.check("the wall really has openings where the glass is", open)
Sim.check("solid wall under and over the windows and beside the door", solidAt(mid4, 1.5, 0) and solidAt(mid4, 12, 0) and solidAt(5.5, 6, 0) and solidAt(-5.5, 6, 0) and solidAt(pier, 6, 0))

-- the floors tell the areas apart; the ceiling is light
local floors = {}
for _, part in ipairs(CS:GetTagged("Floor")) do
	if part:IsDescendantOf(workspace) and part:GetAttribute("Zone") and math.abs(part.Position.X - O.X) < 120 then
		floors[part:GetAttribute("Zone")] = part.Material
	end
end
Sim.check("wood in the dining room, tiles in the kitchen, concrete in the storage room", floors.base_dining == Enum.Material.WoodPlanks and floors.base_kitchen == Enum.Material.CeramicTiles and floors.base_storage == Enum.Material.Concrete, tostring(floors.base_kitchen))
-- the ceilings take the warm sand tone of Config/Building: lighter than the old dark wood
local light = 0
local want = Sim.shared("Config.Building").Ceiling.Color
for _, part in ipairs(CS:GetTagged("Ceiling")) do
	if part:IsDescendantOf(workspace) and math.abs(part.Position.X - O.X) < 120 then
		local c = part.Color
		local avg = (c.R + c.G + c.B) / 3
		if c:ToHex():upper() == want:sub(2):upper() and avg > 0.6 then
			light += 1
		end
	end
end
Sim.check("warm sand ceilings", light >= 3, light)

-- placing decorations: never over the glass, fine above it
Sim.fire(p, "PlaceItem", { i = "noren_red", x = mid4, y = 6, z = 0.55, r = 180, f = 0, s = "w" }, true)
task.wait(0.5)
local notes = Sim.noticesFor(p)
Sim.check("over a window is refused, with the reason", notes[#notes] == "msg.place_window" and (d.inventory.noren_red or 0) == 1, notes[#notes])
Sim.fire(p, "PlaceItem", { i = "noren_red", x = mid4, y = 12, z = 0.55, r = 180, f = 0, s = "w" }, true)
task.wait(0.5)
Sim.check("above the window it hangs", (d.inventory.noren_red or 0) == 0, d.inventory.noren_red)

-- the renovation dresses the same windows up (more parts, same glass)
local Scene = Sim.shared("Models.Scene")
local function shellParts(zones)
	local f = Instance.new("Folder")
	local geo = Geometry.compute(Expansions.list, zones, Expansions, Building)
	Scene.shell(f, geo, { zones = zones, surfaces = {}, franchise = { city = "tokyo" } })
	local parts, panes = 0, 0
	for _, part in ipairs(f:GetDescendants()) do
		if part:IsA("BasePart") then
			parts += 1
			if part.Name == "WindowGlass" then
				panes += 1
			end
		end
	end
	f:Destroy()
	return parts, panes
end
local plainParts, plainPanes = shellParts({ zone_base = true })
local fancyParts, fancyPanes = shellParts({ zone_base = true, reno_windows = true })
Sim.check("Lattice windows: sills, lattice and flower boxes on the same windows", fancyPanes == plainPanes and fancyParts >= plainParts + 6 * 6, plainParts .. " -> " .. fancyParts)
