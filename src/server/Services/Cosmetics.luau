--!nonstrict
-- Cosmetics (Config/Cosmetics): bowls, sign looks and themes for your own restaurant, bought once
-- with your own sakura tokens and chosen in the 💎 window, "Style" tab (remotes BuyCosmetic and
-- UseCosmetic; buying also puts it on). Kept in the profile:
--   cosmetics = { owned = { [id] = true }, bowl = id, theme = id }
-- (the sign's look is sign.style: the sign editor sells the premium looks too, Services/Signs).
-- They change only how things look.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CosmeticsCfg = require(Shared.Config.Cosmetics)
local Core = require(script.Parent.Parent.Core)

local Cosmetics = {}

local function state(d)
	d.cosmetics = d.cosmetics or {}
	d.cosmetics.owned = d.cosmetics.owned or {}
	return d.cosmetics
end

-- true when the restaurant (profile d) may use cosmetic `id` (the free ones always)
function Cosmetics.owns(d, id)
	local c = CosmeticsCfg.ById[id]
	if not c or not d then
		return false
	end
	return (c.sakura or 0) <= 0 or state(d).owned[id] == true
end

-- the bowls of a restaurant's dishes: an id of Config/Cosmetics.Bowls, nil for the classic ones
function Cosmetics.bowlOf(plot)
	local d = plot and Core.S.Plots.data(plot)
	local id = d and d.cosmetics and d.cosmetics.bowl
	if id and id ~= CosmeticsCfg.DefaultBowl and CosmeticsCfg.ById[id] and Cosmetics.owns(d, id) then
		return id
	end
	return nil
end

-- the theme of a restaurant's outside: an id of Config/Cosmetics.Themes, nil for none
function Cosmetics.themeOf(d)
	local id = d and d.cosmetics and d.cosmetics.theme
	if id and id ~= CosmeticsCfg.DefaultTheme and CosmeticsCfg.ById[id] and Cosmetics.owns(d, id) then
		return id
	end
	return nil
end

-- buys cosmetic `id` with the player's own sakura tokens, for their own restaurant; true when it
-- is theirs now
function Cosmetics.buy(player, id)
	local c = CosmeticsCfg.ById[id]
	local d = Core.S.Data.get(player)
	if not c or not d then
		return false
	end
	if Cosmetics.owns(d, id) then
		return true
	end
	if not Core.S.Economy.spendSakura(player, c.sakura, "cosmetic:" .. id) then
		Core.S.Net.notify(player, "msg.not_enough_sakura", { n = c.sakura }, "error")
		return false
	end
	state(d).owned[id] = true
	Core.S.Data.changed(player, "cosmetics")
	Core.S.Net.fxTo(player, "purchase", { id = id, kind = "sakura" })
	return true
end

-- puts an owned cosmetic on in the player's own restaurant: the bowls of the next dishes, the
-- theme outside, the sign's look (quiet: no message, the purchase card has just said it)
function Cosmetics.use(player, id, quiet)
	local c = CosmeticsCfg.ById[id]
	local d = Core.S.Data.get(player)
	if not c or not d then
		return
	end
	if not Cosmetics.owns(d, id) then
		return Core.S.Net.notify(player, "msg.cosmetic_locked", nil, "error")
	end
	local st = state(d)
	local plot = Core.S.Plots.ofPlayer(player)
	if c.kind == "bowl" then
		st.bowl = id
	elseif c.kind == "theme" then
		st.theme = id
		if plot then
			Core.S.World.paintTheme(plot)
		end
	elseif c.kind == "sign" then
		d.sign.style = id
		Core.S.Data.changed(player, "sign")
		if plot then
			Core.S.World.paintSign(plot)
		end
	end
	Core.S.Data.changed(player, "cosmetics")
	if not quiet then
		Core.S.Net.notify(player, "msg.cosmetic_used", { name = "cos." .. id }, "success")
	end
end

function Cosmetics.Init()
	local Net = Core.S.Net
	Net.on("BuyCosmetic", function(player, id)
		if type(id) == "string" and Cosmetics.buy(player, id) then
			Cosmetics.use(player, id, true)
		end
	end, 2)
	Net.on("UseCosmetic", function(player, id)
		if type(id) == "string" then
			Cosmetics.use(player, id)
		end
	end, 3)
end

return Cosmetics
