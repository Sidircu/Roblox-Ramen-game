-- Avatars at the standard Roblox size (Phase 1): a very tall avatar (an Rthro body, 7 studs) is
-- scaled down to GameConfig.Avatar.MaxHeight once its appearance has loaded, keeping its look
-- (body type and proportions); a standard avatar is left exactly as it is; it holds after a
-- respawn and the later check does not shrink anybody twice. Doors and ceilings keep the
-- proportions of the plan: doors about 1.5 avatars or more.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local GameConfig = Sim.shared("Config.GameConfig")
local Building = Sim.shared("Config.Building")
local A = GameConfig.Avatar
local STANDARD = 5.2 -- the simulator's rig, like a standard R15 avatar

local tall = Sim.addPlayer({
	userId = 7101, name = "Tall",
	avatar = { grow = 1.35, HeightScale = 1.05, WidthScale = 0.9, DepthScale = 1, HeadScale = 1, BodyTypeScale = 1, ProportionScale = 0.5 },
})
local plain = Sim.addPlayer({ userId = 7102, name = "Plain" })

local function heightOf(p)
	return p.Character and S.Avatar.heightOf(p.Character)
end
local function applied(p)
	return p.Character:FindFirstChildOfClass("Humanoid"):GetAppliedDescription()
end

Sim.waitFor(function()
	return tall.Character and plain.Character
end, 10)
local before = heightOf(tall)
Sim.check("a tall avatar spawns tall", before and before > 6.8, before)
Sim.waitFor(function()
	local h = heightOf(tall)
	return h and h < before - 0.5
end, 5)
local after = heightOf(tall)
Sim.check("it is scaled down to the standard size once its appearance has loaded", after and math.abs(after - A.MaxHeight) < 0.05, after)
local desc = applied(tall)
local f = after / before
Sim.check("keeping its look: same body type and proportions, every size scaled alike",
	desc.BodyTypeScale == 1 and desc.ProportionScale == 0.5 and math.abs(desc.HeightScale - 1.05 * f) < 1e-3
		and math.abs(desc.WidthScale - 0.9 * f) < 1e-3 and math.abs(desc.DepthScale - f) < 1e-3 and math.abs(desc.HeadScale - f) < 1e-3,
	desc.HeightScale)
local std = heightOf(plain)
Sim.check("a standard avatar is left as it is", std and math.abs(std - STANDARD) < 0.01 and applied(plain).HeightScale == 1, std)

-- a new body after respawning is checked again
tall:LoadCharacter()
Sim.waitFor(function()
	local h = heightOf(tall)
	return h and h < A.MaxHeight + 0.1
end, 5)
local again = heightOf(tall)
Sim.check("after respawning too", again and math.abs(again - A.MaxHeight) < 0.05, again)
task.wait(A.LateCheck + 1)
Sim.check("the later check leaves it alone", math.abs(heightOf(tall) - again) < 1e-6 and math.abs(heightOf(plain) - STANDARD) < 1e-6, heightOf(tall))

-- the restaurant's proportions for a standard avatar
Sim.check("doors are about 1.5 avatars or more", Building.Doors.Height / STANDARD >= 1.5, Building.Doors.Height / STANDARD)
Sim.check("ceilings are more than 2.5 avatars", GameConfig.WallHeight / STANDARD > 2.5, GameConfig.WallHeight / STANDARD)
