--!nonstrict
-- Global leaderboards (yen earned, franchise stars, dishes served, likes from visitors) with a
-- small cache. OrderedDataStores keyed by UserId; every player's score is submitted now and then
-- and when they leave.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Core = require(script.Parent.Parent.Core)

local CFG = GameConfig.Leaderboard

local Leaderboard = {}
local stores = {}
local cache = { t = 0, data = nil }
local names = {}

local BOARDS = { dishes = "LB_Dishes_v1", earned = "LB_Earned_v1", likes = "LB_Likes_v1", franchise = "LB_Franchise_v1" }

-- the score of a player on a board
local function valueOf(d, stat)
	if stat == "franchise" then
		return math.floor(d.franchise and d.franchise.stars or 0)
	end
	return math.floor(d.stats[stat] or 0)
end
Leaderboard.valueOf = valueOf

local function nameOf(userId)
	if names[userId] then
		return names[userId]
	end
	local ok, n = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	names[userId] = ok and n or ("#" .. userId)
	return names[userId]
end

local function submit(player)
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	for stat, store in pairs(stores) do
		local value = valueOf(d, stat)
		-- (scores only grow: a zero would just fill the bottom of the board)
		if value > 0 then
			pcall(function()
				store:SetAsync(tostring(player.UserId), value)
			end)
		end
	end
end

local function fetch()
	if cache.data and os.clock() - cache.t < CFG.CacheSeconds then
		return cache.data
	end
	local out = {}
	for stat, store in pairs(stores) do
		out[stat] = {}
		local ok, pages = pcall(function()
			return store:GetSortedAsync(false, CFG.Rows)
		end)
		if ok and pages then
			for rank, entry in ipairs(pages:GetCurrentPage()) do
				table.insert(out[stat], { rank = rank, name = nameOf(tonumber(entry.key)), value = entry.value })
			end
		end
	end
	cache = { t = os.clock(), data = out }
	return out
end

function Leaderboard.Init()
	for stat, name in pairs(BOARDS) do
		local ok, s = pcall(function()
			return DataStoreService:GetOrderedDataStore(name)
		end)
		if ok then
			stores[stat] = s
		end
	end
	Core.S.Net.invoke("GetLeaderboard", function()
		return fetch()
	end)
end

function Leaderboard.Start()
	Players.PlayerRemoving:Connect(submit)
	task.spawn(function()
		while true do
			task.wait(CFG.SubmitEvery)
			for _, p in ipairs(Players:GetPlayers()) do
				submit(p)
			end
		end
	end)
end

return Leaderboard
