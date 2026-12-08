-- The 💎 window (Phase 7) tab by tab, with real IDs for the passes and products so the Robux
-- buttons show: passes (one owned), boosts (the ×2 boost running, a crate in use), yen and sakura
-- packs, styles (bowls, sign looks, themes; some owned, one in use), free rewards (daily gift,
-- the group, codes, session gifts). Then the HUD with the boost chips, the card of a purchase, the
-- sign editor with a premium look and the daily calendar in its second week. First, once, the
-- passes as they look in Studio before the IDs are set (free "try" buttons).
local Mon = Sim.shared("Config.Monetization")
local RewardsCfg = Sim.shared("Config.Rewards")
for i, pr in ipairs(Mon.Products) do
	pr.productId = 900000 + i
end
for i, gp in ipairs(Mon.GamePasses) do
	gp.assetId = 700000 + i
end
RewardsCfg.Group.Id = 4242
Sim.passes = { ["2101:" .. Mon.GamePasses[4].assetId] = true }

Sim.startServer()
task.wait(1)
local S = Sim.core().S
local today = math.floor(os.time() / 86400)
local profile = S.Data.newProfile()
profile.level = 8
profile.yen = 48250
profile.sakura = 135
profile.meta.tutorial = -1
profile.meta.daily = { streak = 7, last = today - 1, weeks = 1 }
profile.boosts = { x2 = os.time() + 754 }
profile.rareLeft = 18
profile.cosmetics = { owned = { bowl_sakura = true, theme_winter = true }, bowl = "bowl_sakura", theme = "theme_winter" }
profile.settings.lang = Sim.previewLang or "it"
Sim.store("ds", "Profiles_v1").__data["u_2101"] = { data = profile }
local p = Sim.addPlayer({ userId = 2101, name = "Aiko" })
Sim.startClient(p, Sim.previewDevice or "phone")
local C = Sim.waitFor(function()
	local core = Sim.clientRequire(p.PlayerScripts.Client.Core)
	return core.C.Data and core.C.Data.ready and core.C
end, 30)
-- (the daily calendar opens by itself: it is shown last)
Sim.waitFor(function()
	return C.UI.current == "Daily"
end, 6)
task.wait(0.5)
C.UI.close("Daily")
task.wait(1)
Sim.snapshot("hud_boosts")
-- in Studio, with no IDs in Config/Monetization yet, every card has a free "try" button
C.UI.open("Premium", "pass")
task.wait(0.8)
Sim.snapshot("premium_studio")
C.UI.close("Premium")
task.wait(0.3)
-- the client has its own copy of the config: give it the same IDs as the server
local node = game:GetService("ReplicatedStorage").Shared.Config.Monetization
local ClientMon = Sim.clientRequire(node)
for i, pr in ipairs(ClientMon.Products) do
	pr.productId = 900000 + i
end
for i, gp in ipairs(ClientMon.GamePasses) do
	gp.assetId = 700000 + i
end
Sim.clientRequire(game:GetService("ReplicatedStorage").Shared.Config.Rewards).Group.Id = 4242
for _, tab in ipairs({ "pass", "boost", "coins", "style", "free" }) do
	C.UI.open("Premium", tab)
	task.wait(0.8)
	Sim.snapshot("premium_" .. tab)
	C.UI.close("Premium")
	task.wait(0.3)
end
-- the card of a purchase (as after buying the VIP pass)
S.Monetization.devGrant(p, "gp_vip")
task.wait(0.6)
Sim.snapshot("purchase_card")
task.wait(5)
-- the sign editor with a premium look chosen, not bought yet
local d = S.Data.get(p)
d.sign = { name = "Sakura Ramen", shown = "Sakura Ramen", style = "wood", board = "indigo", text = "gold" }
S.Data.changed(p, "sign")
task.wait(0.5)
C.UI.open("Sign")
task.wait(0.5)
local frame = C.UI.screens.Sign.win.frame
for _, b in ipairs(frame:GetDescendants()) do
	if b:IsA("TextButton") and b.Text:find("🥇", 1, true) then
		Sim.click(b)
	end
end
task.wait(0.5)
Sim.snapshot("sign_premium")
C.UI.close("Sign")
task.wait(0.3)
d.meta.daily.last = today - 1
S.Data.changed(p, "meta")
task.wait(0.3)
C.UI.open("Daily")
task.wait(0.8)
Sim.snapshot("daily_week2")
