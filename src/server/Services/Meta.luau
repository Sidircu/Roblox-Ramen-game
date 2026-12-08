--!nonstrict
-- Daily quests, achievements, login streak, offline earnings and tutorial progress.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Quests = require(Shared.Config.Quests)
local Missions = require(Shared.Config.Missions)
local MissionLogic = require(Shared.Logic.Missions)
local FranchiseCfg = require(Shared.Config.Franchise)
local Items = require(Shared.Config.Items)
local TutorialCfg = require(Shared.Config.Tutorial)
local Achievements = require(Shared.Config.Achievements)
local DailyRewards = require(Shared.Config.DailyRewards)
local Upgrades = require(Shared.Config.Upgrades)
local Expansions = require(Shared.Config.Expansions)
local GameConfig = require(Shared.Config.GameConfig)
local Formulas = require(Shared.Logic.Formulas)
local TableUtil = require(Shared.Util.TableUtil)
local Core = require(script.Parent.Parent.Core)

local Meta = {}

local function dayIndex()
	return math.floor(os.time() / 86400)
end

local function ensureQuests(player, d)
	local today = dayIndex()
	if d.meta.questDay == today and #d.meta.quests > 0 then
		return
	end
	local rng = Random.new(today * 7919 + player.UserId % 1000)
	local pool = table.clone(Quests.list)
	TableUtil.shuffle(pool, rng)
	d.meta.quests = {}
	for i = 1, Quests.PerDay do
		local q = pool[i]
		table.insert(d.meta.quests, { id = q.id, target = Formulas.questTarget(q.base, q.perLevel, d.level), progress = 0, claimed = false })
	end
	d.meta.questDay = today
	d.meta.questBonus = false
end

local function statValue(d, stat)
	if stat == "staff" then
		return #d.staff
	elseif stat == "level" then
		return d.level
	elseif stat == "licenses" then
		return TableUtil.count(d.licenses)
	elseif stat == "zones" then
		local n = 0
		for id in pairs(d.zones) do
			if string.sub(id, 1, 5) == "zone_" then
				n += 1
			end
		end
		return n
	elseif stat == "renos" then
		local n = 0
		for id in pairs(d.zones) do
			local e = Expansions.byId[id]
			if e and e.reno then
				n += 1
			end
		end
		return n
	elseif stat == "franchise" then
		return d.franchise.stars or 0
	end
	return d.stats[stat] or 0
end

local function checkAchievements(player, d)
	local changed = false
	for _, a in ipairs(Achievements.list) do
		if not d.meta.achievements[a.id] and statValue(d, a.stat) >= a.target then
			d.meta.achievements[a.id] = "done"
			changed = true
			Core.S.Net.notify(player, "msg.achievement", { name = "ach." .. a.stat, n = a.target }, "level")
		end
	end
	return changed
end

------------------------------------------------------------------ mission chain
-- One mission at a time at the bottom of the screen (Config/Missions, Logic/Missions), saved as
-- meta.chain = { id, i, n (events counted since it started), p / t (progress and target shown
-- by the HUD), done (the player was told) }.

-- how many requirements of the next franchise are met (Services/Franchise.check asks the same)
local function readiness(d, plot)
	local step = FranchiseCfg.nextStep(d.franchise.stars or 0)
	if not step then
		return { have = 1, need = 1 }
	end
	local have = 0
	if d.level >= step.level then
		have += 1
	end
	if plot and Core.S.Progression.rating(plot) >= step.rating then
		have += 1
	end
	for _, z in ipairs(step.zones) do
		if d.zones[z] then
			have += 1
		end
	end
	return { have = have, need = 2 + #step.zones }
end

-- what Logic/Missions needs to know about a player's restaurant
local function missionWorld(player, d)
	local plot = Core.S.Plots.ofPlayer(player)
	local roles, renos, upgrades, items = {}, 0, 0, {}
	for _, s in ipairs(d.staff) do
		roles[s.role] = (roles[s.role] or 0) + 1
	end
	for id in pairs(d.zones) do
		local e = Expansions.byId[id]
		if e and e.reno then
			renos += 1
		end
	end
	for _, lvl in pairs(d.upgrades) do
		if type(lvl) == "number" then
			upgrades += lvl
		end
	end
	for _, e in ipairs(d.placed) do
		local item = Items.byId[e.i]
		local fnType = item and item.fn and item.fn.type
		if fnType then
			items[fnType] = (items[fnType] or 0) + 1
		end
	end
	return {
		level = d.level, licenses = d.licenses, zones = d.zones, roles = roles, renos = renos,
		upgrades = upgrades, items = items, ready = readiness(d, plot),
		ambience = plot and Core.S.Placement.ambienceOf(plot).points or 0,
	}
end

local function chainOf(d)
	local c = d.meta.chain
	if type(c) ~= "table" then
		c = { i = 1, n = 0, p = 0 }
		d.meta.chain = c
	end
	c.i = MissionLogic.find(Missions.list, c)
	local m = Missions.list[c.i]
	c.id = m and m.id or nil
	return c, m
end

-- recomputes the current mission's progress for the HUD; tells the player once when it is done
local function refreshChain(player, d)
	local c, m = chainOf(d)
	if not m then
		return
	end
	local p, target, done = MissionLogic.progress(m, missionWorld(player, d), c.n)
	local changed = p ~= c.p or target ~= c.t
	c.p, c.t = p, target
	if done and not c.done then
		c.done = true
		changed = true
		Core.S.Net.notify(player, "msg.mission_done", nil, "success")
		Core.S.Net.fxTo(player, "sfx", { name = "gift" })
	elseif not done and c.done then
		-- a state mission can go back (an object sold, a helper fired)
		c.done = nil
		changed = true
	end
	if changed then
		Core.S.Data.changed(player, "meta")
	end
end

local function claimMission(player)
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	local c, m = chainOf(d)
	if not m then
		return
	end
	local _, _, done = MissionLogic.progress(m, missionWorld(player, d), c.n)
	if not done then
		return
	end
	local yen, sakura = MissionLogic.reward(m, c.i, Missions)
	local nextMission = Missions.list[c.i + 1]
	d.meta.chain = { i = c.i + 1, id = nextMission and nextMission.id or nil, n = 0, p = 0 }
	Core.S.Economy.add(player, yen, "mission")
	if sakura > 0 then
		Core.S.Economy.addSakura(player, sakura)
	end
	Core.S.Net.notify(player, "msg.mission_claimed", { yen = yen }, "success")
	Core.S.Net.fxTo(player, "sfx", { name = "gift" })
	refreshChain(player, d)
	Core.S.Data.changed(player, "meta")
end

-- a franchise starts the chain again in the new city (Services/Franchise)
function Meta.restartChain(player)
	local d = Core.S.Data.get(player)
	if d then
		d.meta.chain = { i = 1, id = Missions.list[1].id, n = 0, p = 0 }
		refreshChain(player, d)
	end
end

-- Generic progress hook. kind matches Quests[].kind and stats.
function Meta.event(player, kind, amount, info)
	if not player then
		return
	end
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	ensureQuests(player, d)
	local questChanged = false
	for _, q in ipairs(d.meta.quests) do
		local cfg = Quests.byId[q.id]
		if cfg and cfg.kind == kind and q.progress < q.target then
			q.progress = math.min(q.target, q.progress + (amount or 1))
			questChanged = true
			if q.progress >= q.target then
				Core.S.Net.notify(player, "msg.quest_done", { name = "quest." .. q.id, n = q.target }, "success")
			end
		end
	end
	local achChanged = checkAchievements(player, d)
	if questChanged or achChanged then
		Core.S.Data.changed(player, "meta")
	end
	-- the mission chain counts its own events from the moment the mission started
	local c, m = chainOf(d)
	if m and m.kind == kind and not c.done then
		c.n = (c.n or 0) + (amount or 1)
		refreshChain(player, d)
	end
	local _ = info
end

function Meta.dayEnded(player)
	Meta.event(player, "day_end", 1)
end

local function claimQuest(player, id)
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	ensureQuests(player, d)
	for _, q in ipairs(d.meta.quests) do
		if q.id == id and q.progress >= q.target and not q.claimed then
			q.claimed = true
			Core.S.Economy.add(player, Quests.RewardYenPerLevel * d.level, "quest")
			Core.S.Economy.addSakura(player, Quests.RewardSakura)
			local all = true
			for _, other in ipairs(d.meta.quests) do
				if not other.claimed then
					all = false
				end
			end
			if all and not d.meta.questBonus then
				d.meta.questBonus = true
				Core.S.Economy.addSakura(player, Quests.BonusSakura)
				Core.S.Net.notify(player, "msg.quest_bonus", { n = Quests.BonusSakura }, "success")
			end
			Core.S.Data.changed(player, "meta")
			return
		end
	end
end

local function claimAchievement(player, id)
	local d = Core.S.Data.get(player)
	local a = Achievements.byId[id]
	if not d or not a or d.meta.achievements[id] ~= "done" then
		return
	end
	d.meta.achievements[id] = "claimed"
	Core.S.Economy.addSakura(player, a.sakura)
	Core.S.Data.changed(player, "meta")
end

local function claimDaily(player)
	local d = Core.S.Data.get(player)
	if not d then
		return
	end
	local today = dayIndex()
	local daily = d.meta.daily
	if daily.last == today then
		return Core.S.Net.notify(player, "msg.daily_done", nil, "info")
	end
	-- whole weeks claimed in a row make the gifts bigger (Config/DailyRewards)
	daily.streak, daily.weeks = Formulas.nextStreak(daily, today, #DailyRewards.days)
	daily.last = today
	local mult = Formulas.streakMult(daily.weeks, DailyRewards.WeekBonus, DailyRewards.MaxWeeks)
	local reward = DailyRewards.days[daily.streak]
	if reward.yen then
		Core.S.Economy.add(player, math.floor(reward.yen * (1 + d.level / 10) * mult), "daily")
	end
	if reward.sakura then
		Core.S.Economy.addSakura(player, math.floor(reward.sakura * mult + 0.5))
	end
	if reward.item then
		d.inventory[reward.item] = (d.inventory[reward.item] or 0) + 1
		Core.S.Data.changed(player, "inventory")
	end
	Core.S.Data.changed(player, "meta")
	Core.S.Net.notify(player, "msg.daily_claimed", { day = daily.streak }, "success")
end

-- real seconds in one service day (Config/GameConfig.Day: night hours pass faster)
local function daySeconds()
	local D = GameConfig.Day
	local night = (24 - D.NightFrom) + D.NightTo
	return (24 - night) * D.SecondsPerHour + night * D.NightSecondsPerHour
end

-- earnings while away: everybody gets the first hour at 5%; the safe (up_safe) makes it longer
local function computeOffline(player, d)
	local lvl = d.upgrades.up_safe or 0
	if (d.meta.lastSeen or 0) <= 0 then
		return
	end
	local up = Upgrades.byId.up_safe
	local maxHours = up.values[lvl + 1]
	local pct = up.pct[lvl + 1]
	local hours = math.min(maxHours, (os.time() - d.meta.lastSeen) / 3600)
	if hours < 0.05 then
		return
	end
	local history = d.stats.dayHistory or {}
	if #history == 0 then
		return
	end
	local sum = 0
	for _, v in ipairs(history) do
		sum += v
	end
	local perDay = sum / #history
	local hourly = perDay * 3600 / daySeconds()
	local amount = Formulas.offlineEarnings(hourly, pct, hours)
	if amount > 0 then
		d.meta.offlinePending = (d.meta.offlinePending or 0) + amount
		d.meta.offlineHours = hours
		Core.S.Data.changed(player, "meta")
	end
end

local function claimOffline(player)
	local d = Core.S.Data.get(player)
	if not d or (d.meta.offlinePending or 0) <= 0 then
		return
	end
	local amount = d.meta.offlinePending
	d.meta.offlinePending = 0
	Core.S.Economy.add(player, amount, "offline")
	Core.S.Data.changed(player, "meta")
end

function Meta.Init()
	local Net = Core.S.Net
	Net.on("ClaimQuest", function(player, id)
		if type(id) == "string" then
			claimQuest(player, id)
		end
	end, 4)
	Net.on("ClaimAchievement", function(player, id)
		if type(id) == "string" then
			claimAchievement(player, id)
		end
	end, 6)
	Net.on("ClaimMission", claimMission, 3)
	Net.on("ClaimDaily", claimDaily, 2)
	Net.on("ClaimOffline", claimOffline, 2)
	local SETTINGS = {
		lang = function(v)
			return v == "auto" or v == "en" or v == "it"
		end,
		grid = function(v)
			return v == 1 or v == 5 or v == 10
		end,
		rot = function(v)
			return v == 90 or v == 45 or v == 15
		end,
		music = function(v)
			return type(v) == "number" and v >= 0 and v <= 1
		end,
		sfx = function(v)
			return type(v) == "number" and v >= 0 and v <= 1
		end,
		lowGfx = function(v)
			return type(v) == "boolean"
		end,
		cam = function(v)
			return v == "auto" or v == "first" or v == "game" or v == "roblox"
		end,
		camSpeed = function(v)
			local S = GameConfig.Sensitivity
			return v == S.High or v == S.Medium or v == S.Low
		end,
		-- the other restaurants of the street: complete, or only their outside (Controllers/Neighbours)
		others = function(v)
			return v == "show" or v == "hide"
		end,
		-- who may help in your restaurant: "friends" or "everyone"
		coop = function(v)
			return v == "friends" or v == "everyone"
		end,
	}
	Net.on("SetSetting", function(player, key, value)
		local d = Core.S.Data.get(player)
		local check = SETTINGS[key]
		if d and check and check(value) then
			d.settings[key] = value
			Core.S.Data.changed(player, "settings")
		end
	end, 6)
	Net.on("TutorialStep", function(player, step)
		local d = Core.S.Data.get(player)
		if d and type(step) == "number" and step == step and step >= -1 and step <= 50 then
			d.meta.tutorial = math.floor(step)
			Core.S.Data.changed(player, "meta")
			-- the old chef goes where the step needs him (or says goodbye)
			if Core.S.Mentor then
				task.spawn(Core.S.Mentor.step, player, d.meta.tutorial)
			end
			-- the auto cook pass chef starts working once the tutorial is over
			if d.meta.tutorial < 0 then
				Core.S.Staff.refreshPass(Core.S.Plots.ofPlayer(player))
			end
		end
	end, 4)
	-- the tutorial's two gifts, each once, and only for what really happened: "serve" after the
	-- first dish served, "done" after the first dish washed too (Config/Tutorial)
	Net.on("TutorialReward", function(player, kind)
		local d = Core.S.Data.get(player)
		if not d or (kind ~= "serve" and kind ~= "done") then
			return
		end
		local gifts = d.meta.tutorialGifts
		if gifts[kind] then
			return
		end
		if kind == "serve" then
			if (d.stats.dishes or 0) < 1 then
				return
			end
			gifts.serve = true
			Core.S.Economy.add(player, TutorialCfg.ServeYen, "tutorial")
			Net.notify(player, "msg.tutorial_gift", { yen = TutorialCfg.ServeYen }, "success")
		else
			if not gifts.serve or (d.stats.washed or 0) < 1 then
				return
			end
			gifts.done = true
			Core.S.Economy.addSakura(player, TutorialCfg.DoneSakura)
			Net.notify(player, "msg.tutorial_done", { n = TutorialCfg.DoneSakura }, "level")
			Net.fx("sparkle", { userId = player.UserId })
			if Core.S.Analytics then
				Core.S.Analytics.step(player, "tutorial_done")
			end
		end
		Core.S.Data.changed(player, "meta")
	end, 2)
	Net.on("HintSeen", function(player, id)
		local d = Core.S.Data.get(player)
		if d and type(id) == "string" and TutorialCfg.Hints[id] then
			d.meta.hints[id] = true
			Core.S.Data.changed(player, "meta")
		end
	end, 4)
end

function Meta.Start()
	-- missions about the restaurant (level, licences, rooms, staff, ambience...) are checked live
	task.spawn(function()
		while true do
			task.wait(GameConfig.MissionCheckEvery or 1.5)
			for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
				local d = Core.S.Data.get(player)
				if d then
					local ok, err = pcall(refreshChain, player, d)
					if not ok then
						warn("[Meta] mission check: " .. tostring(err))
					end
				end
			end
		end
	end)
	Core.S.Data.Loaded:Connect(function(player, d)
		ensureQuests(player, d)
		computeOffline(player, d)
		checkAchievements(player, d)
		pcall(refreshChain, player, d)
		d.meta.lastSeen = os.time()
		Core.S.Data.changed(player, "meta")
		-- wall decorations the v13 save update moved off the new windows (Services/Data): said
		-- once, when the player has had time to look around
		if (d.meta.windowsMoved or 0) > 0 then
			task.delay(GameConfig.NoticeDelay, function()
				local n = d.meta.windowsMoved
				if player.Parent and n and n > 0 then
					d.meta.windowsMoved = nil
					Core.S.Net.notify(player, "msg.items_moved_windows", { n = n })
				end
			end)
		end
	end)
end

return Meta
