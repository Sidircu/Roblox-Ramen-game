--!nonstrict
-- Remote definitions shared by server and client.
-- The server creates the instances; the client waits for them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}

Net.Events = {
	-- client -> server
	"Interact", -- (uid, extra)
	"DropHands",
	"OrderSupplies", -- (cart {[ingredientId] = {small = n, big = n}})
	"BuyDishes",
	"PlaceItem", -- (request)
	"MoveItem", -- (uid, request)
	"RemoveItem", -- (uid, mode "sell"|"store")
	"PaintSurface", -- (zoneId, kind "floor"|"wall", styleId)
	"BuyLicense",
	"BuyUpgrade",
	"BuyExpansion",
	"BuyCounterSeat", -- the shop's "Counter stool" card: a stool on the first free place at the counter
	"BuyAd",
	"HireStaff",
	"TrainStaff",
	"FireStaff",
	"SetMenu", -- (recipeId, on, priceMult)
	"ClaimQuest",
	"ClaimMission", -- the mission of the chain at the bottom of the screen (Config/Missions)
	"ClaimAchievement",
	"ClaimDaily",
	"ClaimOffline",
	"Wash", -- (sinkUid, holding) hold to wash dishes at the sink
	"TimingHit", -- (stationUid, k) noodle timing bar stopped at k (0..1)
	"Like", -- like the restaurant you are visiting
	"ClaimGift", -- (index) free gift for minutes played
	"RedeemCode", -- (code)
	"ClaimGroup", -- the gift for joining the game's Roblox group (checked by the server)
	"SetSetting", -- (key, value)
	"SetPermission", -- (userId, level "helper"|"comanager"|"none") in your restaurant
	"GoHome", -- back to the door of your restaurant
	"ToggleOpen", -- the OPEN / CLOSED sign by the door of the restaurant you work in
	"SetSign", -- ({ name, style, board, text }) the restaurant's sign over the door
	"Franchise", -- (cityId)
	"BuyWithRobux", -- (kind "gamepass"|"product", id)
	"BuyCosmetic", -- (id) a bowl, sign look or theme of Config/Cosmetics, with sakura tokens (and put on)
	"UseCosmetic", -- (id) an owned one
	"TutorialStep", -- (step)
	"TutorialReward", -- (kind "serve"|"done") the tutorial's gifts, checked by the server
	"HintSeen", -- (id) a one-time tip was shown
	"Dev", -- (command, arg)
	-- server -> client
	"DataChanged", -- (scope "me"|"world", key, value)
	"WorldSnapshot", -- (world) the restaurant you now work in (nil = your own)
	"Notify", -- (key, params, kind)
	"Tickets", -- (list)
	"Fx", -- (kind, data)
	"DayState", -- (state table)
	"Session", -- (info)
}

Net.Functions = {
	"GetSnapshot",
	"GetLeaderboard",
}

local folder

local function getFolder()
	if folder then
		return folder
	end
	if RunService:IsServer() then
		folder = ReplicatedStorage:FindFirstChild("Remotes")
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "Remotes"
			for _, name in ipairs(Net.Events) do
				local ev = Instance.new("RemoteEvent")
				ev.Name = name
				ev.Parent = folder
			end
			for _, name in ipairs(Net.Functions) do
				local fn = Instance.new("RemoteFunction")
				fn.Name = name
				fn.Parent = folder
			end
			folder.Parent = ReplicatedStorage
		end
	else
		folder = ReplicatedStorage:WaitForChild("Remotes")
	end
	return folder
end

function Net.event(name)
	local f = getFolder()
	if RunService:IsServer() then
		return f[name]
	end
	return f:WaitForChild(name)
end

function Net.func(name)
	return Net.event(name)
end

return Net
