--!nonstrict
-- The mission chain (Config/Missions): progress, target, reward, where to start an old save,
-- what blocks a mission and which window helps with it. Pure: the server (Services/Meta) and the
-- HUD pass what they know about the restaurant as `w`:
--   w.level, w.licenses (set), w.zones (set), w.roles ({ [role] = count }), w.renos (count),
--   w.upgrades (levels bought, all together), w.ambience (points), w.items ({ [fn type] = count }),
--   w.ready ({ have, need }: requirements of the next franchise met / all of them)
local Missions = {}

-- the target of a mission
function Missions.target(m, w)
	if m.n then
		return m.n
	end
	if m.stat == "franchise_ready" then
		return (w and w.ready and w.ready.need) or 1
	end
	return 1
end

-- how far a mission is: `counter` is what its events added up since it started
function Missions.value(m, w, counter)
	if m.kind then
		return counter or 0
	end
	w = w or {}
	local s = m.stat
	if s == "level" then
		return w.level or 1
	elseif s == "license" then
		return (w.licenses and w.licenses[m.of]) and 1 or 0
	elseif s == "zone" then
		return (w.zones and w.zones[m.of]) and 1 or 0
	elseif s == "hire" then
		return ((w.roles and w.roles[m.of]) or 0) > 0 and 1 or 0
	elseif s == "renos" then
		return w.renos or 0
	elseif s == "upgrades" then
		return w.upgrades or 0
	elseif s == "ambience" then
		return math.floor(w.ambience or 0)
	elseif s == "items" then
		return (w.items and w.items[m.of]) or 0
	elseif s == "franchise_ready" then
		return (w.ready and w.ready.have) or 0
	end
	return 0
end

-- progress capped at the target, and whether it is done
function Missions.progress(m, w, counter)
	local target = Missions.target(m, w)
	local v = math.min(Missions.value(m, w, counter), target)
	return v, target, v >= target
end

local function tidy(v)
	if v < 1000 then
		return math.floor(v / 10 + 0.5) * 10
	elseif v < 10000 then
		return math.floor(v / 50 + 0.5) * 50
	end
	return math.floor(v / 100 + 0.5) * 100
end

-- yen and Sakura tokens for the mission at `index`
function Missions.reward(m, index, cfg)
	local yen = tidy(cfg.RewardBase * (m.lv or 1) ^ cfg.RewardPow)
	local sakura = 0
	if cfg.SakuraEvery and cfg.SakuraEvery > 0 and index % cfg.SakuraEvery == 0 then
		sakura = cfg.Sakura or 0
	end
	return yen, sakura
end

-- where a save from before the chain starts: the first mission meant for its level or later
function Missions.startIndex(list, level)
	for i, m in ipairs(list) do
		if (m.lv or 1) >= (level or 1) then
			return i
		end
	end
	return #list + 1
end

-- the index of the saved mission: by id (the list may have changed), else the saved index
function Missions.find(list, chain)
	if not chain then
		return 1
	end
	if chain.id then
		for i, m in ipairs(list) do
			if m.id == chain.id then
				return i
			end
		end
	end
	return math.max(1, math.min(chain.i or 1, #list + 1))
end

-- the level a licence, room or staff role needs (nil when the mission has no such lock)
function Missions.needLevel(m, cfgs)
	if m.stat == "license" and cfgs.Licenses then
		local l = cfgs.Licenses.byId[m.of]
		return l and l.level or nil
	elseif m.stat == "zone" and cfgs.Expansions then
		local e = cfgs.Expansions.byId[m.of]
		return e and e.lv or nil
	elseif m.stat == "hire" and cfgs.Staff then
		local s = cfgs.Staff.byId[m.of]
		return s and s.lv or nil
	end
	return nil
end

-- the window that helps with a mission: { screen, tab } or "build" (decorating); nil = none
function Missions.help(m)
	local s = m.stat
	if s == "license" then
		return { "Menu", "unlock" }
	elseif s == "zone" then
		return { "Shop", "rooms" }
	elseif s == "renos" then
		return { "Shop", "reno" }
	elseif s == "upgrades" then
		return { "Shop", "upgrades" }
	elseif s == "hire" then
		return { "Staff" }
	elseif s == "franchise_ready" then
		return { "Franchise" }
	elseif s == "items" or s == "ambience" or m.kind == "place" then
		return "build"
	end
	return nil
end

-- counted missions read differently for one thing: mission.<kind>_one ("Serve a VIP guest")
local ONE = { renos = true, upgrades = true, items = true }

-- the text key of a mission and its parameters (Locale: mission.<kind|stat>[_<of>][_one])
function Missions.text(m, w)
	local key = "mission." .. (m.kind or m.stat)
	local params = { n = Missions.target(m, w) }
	if m.stat == "license" then
		params.name = "lic." .. m.of
	elseif m.stat == "zone" then
		params.name = "zone." .. m.of
	elseif m.stat == "hire" then
		params.name = "staff." .. m.of
	elseif m.stat == "items" then
		key = key .. "_" .. m.of
	end
	if params.n == 1 and (m.kind or ONE[m.stat]) then
		key = key .. "_one"
	end
	return key, params
end

return Missions
