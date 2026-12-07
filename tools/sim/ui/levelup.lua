-- The level up screen (UI/Celebrate): level 4 unlocks new recipes and a helper.
Sim.startServer()
task.wait(1)
local S = Sim.core().S
local p = Sim.addPlayer({ name = "Aiko" })
Sim.startClient(p, Sim.previewDevice or "phone")
local d = Sim.waitFor(function()
	return S.Data.get(p)
end, 30)
d.meta.tutorial = -1
S.Data.changed(p, "meta")
task.wait(3)
d.xp = 0
d.level = 3
S.Data.changed(p, "level")
S.Progression.addXp(p, Sim.shared("Logic.Formulas").xpForLevel(3))
task.wait(0.8)
Sim.snapshot("levelup")
