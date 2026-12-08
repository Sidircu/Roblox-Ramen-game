--!nonstrict
-- The food truck (Config/Expansions zone_foodtruck): a kitchen car parked on the sidewalk in front
-- of the restaurant that sells by itself. Every GameConfig.FoodTruck.Every seconds, while the
-- restaurant is open and its owner is in the game, it sells one dish of the menu (picked at random
-- among those on it) for PriceMult of the dish's price. The money goes to the owner as a "truck"
-- sale (an income: the multipliers apply, it counts in the day's sales and the offline earnings);
-- coins pop over the serving hatch with a little coin sound.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Core = require(script.Parent.Parent.Core)

local Service = {}
local CFG = GameConfig.FoodTruck
local rng = Random.new()

-- the serving hatch of a plot's truck in world coordinates (nil when the truck is not built)
local function hatchOf(plot)
	local shell = Core.S.World.folders(plot).shell
	local truck = shell and shell:FindFirstChild("FoodTruck")
	local hatch = truck and truck:FindFirstChild("Hatch", true)
	return hatch and hatch.WorldPosition or nil
end

-- one sale of a plot's truck; returns the yen earned (0 when it does not sell now)
function Service.sell(plot)
	local d = Core.S.Plots.data(plot)
	local owner = plot.owner
	if not d or not owner or not owner.Parent or not d.zones.zone_foodtruck or plot.closed then
		return 0
	end
	local menu = Core.S.Progression.menuRecipes(d)
	if #menu == 0 then
		return 0
	end
	local recipe = menu[rng:NextInteger(1, #menu)]
	local amount = math.floor(Core.S.Progression.priceOf(d, recipe) * CFG.PriceMult + 0.5)
	if amount <= 0 then
		return 0
	end
	local got = Core.S.Economy.add(owner, amount, "truck")
	local pos = hatchOf(plot)
	if pos and got > 0 then
		Core.S.Net.fx("money", { amount = got, tip = 0, pos = pos, plot = plot.id })
		Core.S.Net.fx("sfx", { name = "coin", pos = pos })
	end
	return got
end

function Service.Start()
	while true do
		task.wait(CFG.Every)
		for _, plot in ipairs(Core.S.Plots.list) do
			local ok, err = pcall(Service.sell, plot)
			if not ok then
				warn("[FoodTruck] " .. tostring(err))
			end
		end
	end
end

return Service
