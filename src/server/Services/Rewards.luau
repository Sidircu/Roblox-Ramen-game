--!nonstrict
-- Roblox-style rewards: free gifts for the minutes played in this session, redeemable codes, the
-- gift and bonus of the game's Roblox group (Config/Rewards.Group: attribute InGroup, used by
-- Services/Economy) and the leaderstats shown in the player list (yen and level).
local Players = game:GetService("Players")
local GroupService = game:GetService("GroupService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local RewardsCfg = require(Shared.Config.Rewards)
local Ingredients = require(Shared.Config.Ingredients)
local Uid = require(Shared.Util.Uid)
local Core = require(script.Parent.Parent.Core)

local Rewards = {}
local claimed = {} -- [player] = { [index] = true }

local function publishClaimed(player)
	local list = {}
	for i in pairs(claimed[player] or {}) do
		table.insert(list, tostring(i))
	end
	table.sort(list)
	player:SetAttribute("GiftsClaimed", table.concat(list, ","))
end

-- Gives a reward table { yen, sakura, boxes } to a player; returns false without data
local function grant(player, reward)
	local d = Core.S.Data.get(player)
	if not d then
		return false
	end
	if reward.yen then
		local yen = math.floor(reward.yen * (1 + (d.level or 1) * (RewardsCfg.GiftYenPerLevel or 0)) + 0.5)
		Core.S.Economy.add(player, yen, "gift")
	end
	if reward.sakura then
		Core.S.Economy.addSakura(player, reward.sakura)
	end
	if reward.boxes then
		local plot = Core.S.Plots.ofPlayer(player)
		if plot then
			for g, n in pairs(reward.boxes) do
				local ing = Ingredients.byId[g]
				if ing then
					for _ = 1, n do
						table.insert(d.storage, { u = Uid.new("b"), g = g, n = ing.units })
					end
				end
			end
			Core.S.Supply.layout(plot)
			Core.S.Data.changed(player, "storage")
		else
			Core.S.Economy.add(player, RewardsCfg.GiftBoxYen or 400, "gift")
		end
	end
	return true
end

local function claimGift(player, index)
	if type(index) ~= "number" or index % 1 ~= 0 then
		return
	end
	local gift = RewardsCfg.Gifts[index]
	if not gift then
		return
	end
	claimed[player] = claimed[player] or {}
	if claimed[player][index] then
		return
	end
	local joinedAt = player:GetAttribute("JoinedAt") or workspace:GetServerTimeNow()
	if workspace:GetServerTimeNow() - joinedAt < gift.min * 60 - 1 then
		return Core.S.Net.notify(player, "msg.gift_wait", nil, "info")
	end
	if grant(player, gift) then
		claimed[player][index] = true
		publishClaimed(player)
		Core.S.Net.fxTo(player, "sfx", { name = "gift" })
		Core.S.Net.fxTo(player, "sparkle", {})
		Core.S.Net.notify(player, "msg.gift_claimed", nil, "success")
	end
end

local function redeemCode(player, code)
	if type(code) ~= "string" or #code > 40 then
		return
	end
	code = string.upper((string.gsub(code, "%s", "")))
	local reward = RewardsCfg.Codes[code]
	if not reward then
		return Core.S.Net.notify(player, "msg.code_invalid", nil, "error")
	end
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	d.meta.codes = d.meta.codes or {}
	if d.meta.codes[code] then
		return Core.S.Net.notify(player, "msg.code_used", nil, "error")
	end
	if grant(player, reward) then
		d.meta.codes[code] = true
		Core.S.Data.changed(player, "meta")
		Core.S.Net.fxTo(player, "sfx", { name = "gift" })
		Core.S.Net.notify(player, "msg.code_ok", { code = code }, "success")
	end
end

-- true when the player is in the game's group, false when not, nil when Roblox does not answer.
-- fresh: they may have joined a moment ago (IsInGroupAsync can remember the old answer for the
-- session), so their list of groups is asked as well.
local function inGroup(player, fresh)
	local id = RewardsCfg.Group.Id
	if id == 0 then
		return false
	end
	local ok, member = pcall(function()
		return player:IsInGroupAsync(id)
	end)
	if ok and member then
		return true
	end
	if fresh then
		local ok2, groups = pcall(function()
			return GroupService:GetGroupsAsync(player.UserId)
		end)
		if ok2 and type(groups) == "table" then
			for _, g in ipairs(groups) do
				if g.Id == id then
					return true
				end
			end
			return false
		end
	end
	if not ok then
		return nil
	end
	return false
end

local function checkGroup(player)
	local member = inGroup(player, false)
	if member ~= nil and player.Parent then
		player:SetAttribute("InGroup", member)
	end
end

-- the group's gift, once per player, after they joined (the 🎁 Free tab of the 💎 window)
local function claimGroup(player)
	local cfg = RewardsCfg.Group
	local d = Core.S.Data.get(player)
	if cfg.Id == 0 or not d then
		return
	end
	if d.meta.groupGift then
		return Core.S.Net.notify(player, "msg.group_done", nil, "info")
	end
	local member = inGroup(player, true)
	if not member then
		return Core.S.Net.notify(player, "msg.group_join_first", nil, "error")
	end
	if not player.Parent then
		return
	end
	player:SetAttribute("InGroup", true)
	-- (asked again after waiting for Roblox: a second tap may have got it meanwhile)
	if d.meta.groupGift or not Core.S.Data.isOpen(player) then
		return
	end
	if grant(player, { yen = cfg.Yen, sakura = cfg.Sakura }) then
		d.meta.groupGift = true
		Core.S.Data.changed(player, "meta")
		-- (the card on screen thanks them and says the bonus: Controllers/Effects)
		Core.S.Net.fxTo(player, "purchase", { id = "group", kind = "gift" })
	end
end

local function leaderstats(player)
	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	local yen = Instance.new("IntValue")
	yen.Name = "¥"
	yen.Parent = folder
	local level = Instance.new("IntValue")
	level.Name = "⭐"
	level.Parent = folder
	folder.Parent = player
end

local function onPlayer(player)
	player:SetAttribute("JoinedAt", workspace:GetServerTimeNow())
	claimed[player] = {}
	publishClaimed(player)
	leaderstats(player)
	task.spawn(checkGroup, player)
end

-- ❤️ a visitor likes the restaurant they are in: once a day per restaurant, counts for the
-- owner's likes (shown on the restaurant and on the leaderboard)
local function like(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local plot = root and Core.S.Plots.at(root.Position) or nil
	local owner = plot and plot.owner
	if not owner or owner == player then
		return
	end
	local od, pd = Core.S.Data.get(owner), Core.S.Data.get(player)
	if not od or not pd then
		return
	end
	pd.meta.liked = pd.meta.liked or {}
	local key = tostring(owner.UserId)
	local today = math.floor(os.time() / 86400)
	if pd.meta.liked[key] == today then
		return Core.S.Net.notify(player, "msg.like_done", nil, "info")
	end
	pd.meta.liked[key] = today
	od.stats.likes = (od.stats.likes or 0) + 1
	plot.folder:SetAttribute("Likes", od.stats.likes)
	Core.S.Data.changed(owner, "stats")
	Core.S.Data.changed(player, "meta")
	Core.S.Net.notify(owner, "msg.liked", { name = player.DisplayName }, "success")
	Core.S.Net.notify(player, "msg.like_sent", nil, "success")
	Core.S.Net.fx("sparkle", {})
end

function Rewards.Init()
	local Net = Core.S.Net
	Net.on("ClaimGift", claimGift, 4)
	Net.on("RedeemCode", redeemCode, 2)
	Net.on("ClaimGroup", claimGroup, 1)
	Net.on("Like", like, 2)
end

function Rewards.Start()
	for _, p in ipairs(Players:GetPlayers()) do
		onPlayer(p)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Core.S.Plots.Claimed:Connect(function(plot, _, d)
		plot.folder:SetAttribute("Likes", d and d.stats.likes or 0)
	end)
	Players.PlayerRemoving:Connect(function(p)
		claimed[p] = nil
	end)
	-- keep the player list numbers current
	while true do
		task.wait(2)
		for _, p in ipairs(Players:GetPlayers()) do
			local d = Core.S.Data.get(p)
			local ls = p:FindFirstChild("leaderstats")
			if d and ls then
				ls["¥"].Value = math.floor(d.yen or 0)
				ls["⭐"].Value = d.level or 1
			end
		end
	end
end

return Rewards
