--!nonstrict
-- Rebirth (purple, 🌟 in the HUD): the franchise. A big banner with the permanent bonus earned so
-- far, what the next city asks for (ticked off one by one), the rebirth button and the cities.
-- Rebirth starts the restaurant again in a new city (Services/Franchise decides everything), so
-- the button asks twice: the first tap turns it into "sure?" for a few seconds.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Franchise = require(Shared.Config.Franchise)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme
local ACCENT = "purple"
local armedUntil = 0

local function nextCityOf(stars)
	for _, c in ipairs(Franchise.list) do
		if c.star == stars + 1 then
			return c
		end
	end
	return nil
end

-- what the next city asks for: { ok, text } rows and whether all of them are done
local function requirements(w, step, L)
	local rating = Core.C.Data.plotAttr("Rating") or 3
	local level = w.level or 1
	local rows, all = {}, true
	local function need(ok, text)
		all = all and ok
		table.insert(rows, { ok = ok, text = text })
	end
	need(level >= step.level, t("ui.req_level", { level = step.level }) .. "  (" .. level .. ")")
	need(rating >= step.rating, "★ " .. Format.decimal(step.rating, 1, L) .. "  (" .. Format.decimal(rating, 1, L) .. ")")
	for _, z in ipairs(step.zones) do
		need(w.zones and w.zones[z] == true, t("zone." .. z))
	end
	return rows, all
end

local screen
screen = Base.make("Franchise", "ui.rebirth", UDim2.fromScale(0.66, 0.82), function(content)
	local L = Locale.get()
	local w = Core.C.Data.restaurant()
	local stars = w.franchise and w.franchise.stars or 0
	local scroll = Kit.scroll({ Name = "Rebirth", Parent = content })
	-- the banner: the bonus earned so far
	local banner = Kit.new("Frame", { Name = "Banner", BackgroundColor3 = T.purple, Size = UDim2.new(1, -8, 0, 96), LayoutOrder = 1, Parent = scroll }, { Kit.corner(16), Kit.stroke(T.navy, 3), Kit.sheen(0.8) })
	Kit.label(string.rep("⭐", stars) .. string.rep("☆", #Franchise.list - 1 - stars), { Parent = banner, Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -32, 0, 30), TextSize = 26, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.gold, FontFace = T.title, TextWrapped = false })
	local bonus = Kit.label(t("ui.rebirth_bonus", { mult = Format.decimal(1 + stars * Franchise.YenPerStar, 2, L), xp = math.floor(stars * Franchise.XpPerStar * 100 + 0.5) }), {
		Parent = banner, Position = UDim2.fromOffset(16, 42), Size = UDim2.new(1, -32, 0, 44), TextSize = 22, TextScaled = true, FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center,
	})
	Kit.new("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 12, Parent = bonus })
	Kit.outline(bonus, 2.5)
	-- the next city: what it asks for, then the button
	local city = nextCityOf(stars)
	local step = Franchise.nextStep(stars)
	if city and step then
		Kit.title(t("ui.franchise_next", { city = "city." .. city.id }), { Parent = scroll, Size = UDim2.new(1, -8, 0, 32), TextSize = 22, LayoutOrder = 10 })
		local rows, all = requirements(w, step, L)
		for i, r in ipairs(rows) do
			local line = Kit.card({ Size = UDim2.new(1, -8, 0, 34), LayoutOrder = 10 + i, Parent = scroll, BackgroundColor3 = r.ok and Kit.tint("green", 0.82) or T.card })
			Kit.label((r.ok and "✅  " or "🔒  ") .. r.text, { Parent = line, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), TextSize = 16, FontFace = T.title, TextColor3 = r.ok and T.navy or T.muted, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		end
		Kit.label(t("ui.rebirth_keep", { yen = Format.yen(Franchise.StartYen, L) }), { Parent = scroll, Size = UDim2.new(1, -8, 0, 42), TextSize = 14, FontFace = T.bold, TextColor3 = T.muted, LayoutOrder = 40 })
		local owner = Core.C.Data.role() == "owner"
		local armed = os.clock() < armedUntil
		local text = armed and ("⚠️ " .. t("ui.rebirth_sure")) or ("🌟 " .. t("ui.rebirth_go", { city = "city." .. city.id }))
		local b = Kit.button(text, { parent = scroll, size = UDim2.new(1, -8, 0, 56), style = armed and "red" or "purple", textSize = 22, disabled = not owner or not all, onClick = function()
			if os.clock() < armedUntil then
				armedUntil = 0
				NetDef.event("Franchise"):FireServer(city.id)
				return
			end
			armedUntil = os.clock() + 4
			screen.refresh()
			task.delay(4.1, function()
				if screen.visible() then
					screen.refresh()
				end
			end)
		end })
		b.Name = "Rebirth"
		b.LayoutOrder = 50
	else
		Kit.title("🎌 " .. t("msg.franchise_done"), { Parent = scroll, Size = UDim2.new(1, -8, 0, 36), TextSize = 22, LayoutOrder = 10 })
	end
	-- the cities
	Kit.title("🗾 " .. t("ui.cities"), { Parent = scroll, Size = UDim2.new(1, -8, 0, 32), TextSize = 22, LayoutOrder = 90 })
	for i, c in ipairs(Franchise.list) do
		local here = w.franchise and w.franchise.city == c.id
		local mark = here and "📍" or ((c.star <= stars) and "✅" or "🔒")
		local card = Kit.row(mark, t("city." .. c.id) .. (c.star > 0 and ("  " .. string.rep("⭐", c.star)) or ""), t("citydesc." .. c.id), 62, ACCENT)
		card.LayoutOrder = 100 + i
		card.Parent = scroll
		if here then
			card.BackgroundColor3 = Kit.tint(ACCENT, 0.8)
		end
	end
end, { accent = ACCENT, icon = "🌟" })

-- can the restaurant be reborn right now? (the red dot on the HUD button)
function screen.ready()
	local Data = Core.C.Data
	if not Data.ready or Data.role() ~= "owner" then
		return false
	end
	local w = Data.restaurant()
	local stars = w.franchise and w.franchise.stars or 0
	local step = Franchise.nextStep(stars)
	if not (step and nextCityOf(stars)) then
		return false
	end
	local _, all = requirements(w, step, Locale.get())
	return all
end

return screen
