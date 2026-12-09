--!nonstrict
-- Robux: game passes and developer products (Config/Monetization; an id of 0 is not on sale).
--
-- Developer products follow Roblox's rules for ProcessReceipt: a purchase is given exactly once
-- and is never lost. Its PurchaseId is written in the player's profile together with what it
-- gives, and Roblox hears "granted" only once that profile has been saved; until then it hears
-- "not processed yet" and asks again later (in this server, or in the next one the player joins):
--   * already in the profile and saved      -> granted, nothing given again
--   * already in the profile, not saved yet -> one more save; granted only if it works
--   * player not here, profile not loaded, or leaving (its last save may be done) -> asked again
--   * unknown product id                    -> asked again (and a warning: check the config)
-- Game passes are checked when a player joins and when a purchase prompt ends; their one-time
-- gifts (decorations, yen) are marked in the profile (passes) and given once.
-- The timed boosts (x2, rush hour, golden sign) run only while their owner plays: they stop when
-- the player leaves and go on with the time they had left when the player comes back.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config.Monetization)
local Formulas = require(Shared.Logic.Formulas)
local Signal = require(Shared.Util.Signal)
local Core = require(script.Parent.Parent.Core)

local Monetization = {}
-- (player, passId): a pass is now active for the player (bought, or found when they joined)
Monetization.PassGranted = Signal.new()

local owned = {} -- [player] = { [passId] = true }
local unsaved = {} -- [player] = { [purchaseId] = true }: given and in the profile, not saved yet
local inFlight = {} -- [purchaseId] = true while a receipt is being given
local passByAsset, passById, productById, productByKey = {}, {}, {}, {}
local timedBoosts = {} -- the boosts sold as products (effect.boost), each name once

for _, gp in ipairs(Config.GamePasses) do
	passById[gp.id] = gp
	if gp.assetId ~= 0 then
		passByAsset[gp.assetId] = gp
	end
end
for _, p in ipairs(Config.Products) do
	productByKey[p.id] = p
	if p.productId ~= 0 then
		productById[p.productId] = p
	end
	if p.effect.boost and not table.find(timedBoosts, p.effect.boost) then
		table.insert(timedBoosts, p.effect.boost)
	end
end

function Monetization.has(player, id)
	return owned[player] ~= nil and owned[player][id] == true
end

-- the effect `key` of every pass a player owns, multiplied together (1 without any)
local function passProduct(player, key)
	local m = 1
	for _, gp in ipairs(Config.GamePasses) do
		local v = gp.effect[key]
		if type(v) == "number" and Monetization.has(player, gp.id) then
			m = m * v
		end
	end
	return m
end

-- yen multiplier of a player's passes (applies to the income of their own restaurant)
function Monetization.yenMultiplier(player)
	return passProduct(player, "yenMult")
end

-- cooking steps in the player's restaurant take this many times as long (the fast kitchen pass)
function Monetization.stepMultiplier(player)
	return passProduct(player, "stepMult")
end

-- the passes a player owns, for their screens ("gp_vip,gp_auto_cook")
local function publish(player)
	local list = {}
	for _, gp in ipairs(Config.GamePasses) do
		if Monetization.has(player, gp.id) then
			table.insert(list, gp.id)
		end
	end
	player:SetAttribute("Passes", table.concat(list, ","))
end

-- one-time gifts of a pass (decorations, yen): given the first time it is found, ever
local function giveOnce(player, gp)
	local d = Core.S.Data.waitFor(player, 30)
	if not d or d.passes[gp.id] or not Core.S.Data.isOpen(player) then
		return
	end
	d.passes[gp.id] = true
	local e = gp.effect
	if e.yen then
		Core.S.Economy.add(player, e.yen, "product", { raw = true })
	end
	local gave = false
	if e.item then
		d.inventory[e.item] = (d.inventory[e.item] or 0) + 1
		gave = true
	end
	for id, n in pairs(e.items or {}) do
		d.inventory[id] = (d.inventory[id] or 0) + n
		gave = true
	end
	if gave then
		Core.S.Data.changed(player, "inventory")
	end
	Core.S.Data.changed(player, "passes")
end

local function grantPass(player, gp)
	owned[player] = owned[player] or {}
	if owned[player][gp.id] then
		return
	end
	owned[player][gp.id] = true
	if gp.effect.chatTag then
		player:SetAttribute("VIP", true)
	end
	publish(player)
	Monetization.PassGranted:Fire(player, gp.id)
	giveOnce(player, gp)
end

local function applyProduct(player, d, p)
	local e = p.effect
	if e.yen then
		local amount = Formulas.yenPack(e.yen, d.level, Config.YenLevelScale)
		Core.S.Economy.add(player, amount, "product", { raw = true })
	end
	if e.sakura then
		Core.S.Economy.addSakura(player, e.sakura)
	end
	if e.boost then
		-- a boost bought while one runs adds its time to it
		local now = os.time()
		d.boosts[e.boost] = math.max(now, d.boosts[e.boost] or 0) + e.seconds
		Core.S.Data.changed(player, "boosts")
	end
	if e.rare then
		d.rareLeft = (d.rareLeft or 0) + e.rare
		Core.S.Data.changed(player, "rareLeft")
	end
end

-- what the player sees and hears when a purchase is given: confetti, a fanfare and a card with
-- its name and a thank you (Controllers/Effects)
local function celebrate(player, id)
	Core.S.Net.fxTo(player, "purchase", { id = id, kind = "robux" })
end

-- saves the profile now (no store, as in Studio without API access: nothing to wait for)
local function persist(player)
	local Data = Core.S.Data
	if not Data.storeAvailable() then
		return true
	end
	return Data.saveNow(player) == true
end

local function processReceipt(info)
	local Granted, NotYet = Enum.ProductPurchaseDecision.PurchaseGranted, Enum.ProductPurchaseDecision.NotProcessedYet
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		-- not in this server: Roblox asks again when they join one
		return NotYet
	end
	local p = productById[info.ProductId]
	if not p then
		warn("[Monetization] product " .. tostring(info.ProductId) .. " is not in Config/Monetization")
		return NotYet
	end
	local Data = Core.S.Data
	local d = Data.waitFor(player, 20)
	if not d or inFlight[info.PurchaseId] then
		return NotYet
	end
	local mine = unsaved[player] or {}
	unsaved[player] = mine
	if table.find(d.receipts, info.PurchaseId) then
		if not mine[info.PurchaseId] then
			return Granted
		end
		-- given earlier in this session, but that save did not work: try again
		inFlight[info.PurchaseId] = true
		local saved = Data.isOpen(player) and persist(player)
		inFlight[info.PurchaseId] = nil
		if saved then
			mine[info.PurchaseId] = nil
			return Granted
		end
		return NotYet
	end
	-- (from here to the insert nothing waits: the profile cannot be released in between)
	if not Data.isOpen(player) then
		return NotYet
	end
	inFlight[info.PurchaseId] = true
	local ok, err = pcall(applyProduct, player, d, p)
	if not ok then
		inFlight[info.PurchaseId] = nil
		warn("[Monetization] " .. p.id .. ": " .. tostring(err))
		return NotYet
	end
	table.insert(d.receipts, info.PurchaseId)
	while #d.receipts > (Config.ReceiptHistory or 50) do
		table.remove(d.receipts, 1)
	end
	mine[info.PurchaseId] = true
	local saved = persist(player)
	inFlight[info.PurchaseId] = nil
	-- the player sees it at once: it is theirs in this session in any case
	celebrate(player, p.id)
	if not saved then
		return NotYet
	end
	mine[info.PurchaseId] = nil
	return Granted
end

-- A boost still running at the end of the player's last session gets the time away added back,
-- so it goes on with the time it had left. Its end time and lastSeen are saved together, so a
-- session that ends without a save is simply counted from the save before it.
local function resumeBoosts(player, d)
	local seen, away = Core.S.Data.away(player)
	if away <= 0 then
		return
	end
	local moved = false
	for _, name in ipairs(timedBoosts) do
		local ends = d.boosts[name]
		if type(ends) == "number" and ends > seen then
			d.boosts[name] = ends + away
			moved = true
		end
	end
	if moved then
		Core.S.Data.changed(player, "boosts")
	end
end

local function checkPasses(player)
	owned[player] = owned[player] or {}
	publish(player)
	for _, gp in ipairs(Config.GamePasses) do
		if gp.assetId ~= 0 then
			local ok, has = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gp.assetId)
			end)
			if ok and has then
				task.spawn(grantPass, player, gp)
			end
		end
	end
end

-- Dev window (Studio, or the creator): a pass or a product as if it had been bought, to try it
-- without real IDs. Returns true when something was given.
function Monetization.devGrant(player, id)
	local gp = passById[id]
	if gp then
		grantPass(player, gp)
		celebrate(player, gp.id)
		return true
	end
	local p = productByKey[id]
	local d = Core.S.Data.get(player)
	if p and d then
		applyProduct(player, d, p)
		celebrate(player, p.id)
		return true
	end
	return false
end

function Monetization.Init()
	-- (connected before any profile can load: Services/Data starts loading in its Start)
	Core.S.Data.Loaded:Connect(resumeBoosts)
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, assetId, purchased)
		local gp = passByAsset[assetId]
		if purchased and gp then
			grantPass(player, gp)
			celebrate(player, gp.id)
		end
	end)
	Core.S.Net.on("BuyWithRobux", function(player, kind, id)
		if type(id) ~= "string" then
			return
		end
		if kind == "gamepass" then
			local gp = passById[id]
			if gp and gp.assetId ~= 0 and not Monetization.has(player, id) then
				MarketplaceService:PromptGamePassPurchase(player, gp.assetId)
			end
		elseif kind == "product" then
			local p = productByKey[id]
			if p and p.productId ~= 0 then
				MarketplaceService:PromptProductPurchase(player, p.productId)
			end
		end
	end, 2)
end

function Monetization.Start()
	Players.PlayerAdded:Connect(checkPasses)
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(checkPasses, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		owned[p] = nil
		unsaved[p] = nil
	end)
end

return Monetization
