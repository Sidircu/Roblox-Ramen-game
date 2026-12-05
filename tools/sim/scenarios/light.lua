-- The light of the day (Phase 1): the server moves the sun along the stretched afternoon
-- (Config/Lighting.SunClock), the client blends the looks of Config/Lighting and lights the
-- lanterns from the golden hour to the morning; the Dev panel jumps the clock to each moment.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local LightCfg = Sim.shared("Config.Lighting")
local DayLight = Sim.shared("Logic.DayLight")
local Lighting = game:GetService("Lighting")

local p = Sim.addPlayer({ userId = 7201, name = "Luce" })
Sim.startClient(p)
Sim.waitFor(function()
	local core = Sim.clientRequire(p.PlayerScripts.Client.Core)
	return core.C.Data and core.C.Data.ready and S.Plots.ofPlayer(p)
end, 30)
task.wait(2)

local function lamps()
	local on, off = 0, 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("Light") and d:GetAttribute("NightLight") then
			if d.Enabled then
				on += 1
			else
				off += 1
			end
		end
	end
	return on, off
end
local function near(a, b)
	return math.abs(a - b) < 0.02
end
local function grading()
	return Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
end

Sim.check("the screen effects come from the config", grading() and near(grading().Saturation, LightCfg.Grading.Saturation)
	and Lighting:FindFirstChildOfClass("BloomEffect") and near(Lighting:FindFirstChildOfClass("BloomEffect").Intensity, LightCfg.Bloom.Intensity))
Sim.check("the sun over a Japanese town", Lighting.GeographicLatitude == LightCfg.Latitude)

local moments = {
	{ 10, "day", false, "10:00, a bright day with the lanterns off" },
	{ 17.5, "golden", true, "17:30, the golden hour with the lanterns lit" },
	{ 20.25, "sunset", true, "20:15, the sunset" },
	{ 22.6, "night", true, "22:36, the night" },
}
for _, m in ipairs(moments) do
	Sim.fire(p, "Dev", "clock", m[1])
	task.wait(1.5)
	local sun = DayLight.sunClock(LightCfg, S.Day.clock)
	local look = LightCfg.Looks[m[2]]
	local on, off = lamps()
	local lit = m[3] and on > 0 and off == 0 or (not m[3] and on == 0 and off > 0)
	Sim.check(m[4], near(Lighting.ClockTime, sun) and near(Lighting.Brightness, look.bright) and lit,
		string.format("clock %.2f sun %.2f brightness %.2f lamps %d on %d off", S.Day.clock, Lighting.ClockTime, Lighting.Brightness, on, off))
end
