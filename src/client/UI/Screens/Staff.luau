--!nonstrict
-- Staff (blue, 👥 in the HUD): your team, to train or let go, and who you can hire, as big cards
-- (UI/Cards). Hiring and training go to the server (Services/Staff), which checks everything again.
-- The chef of the auto cook pass (Config/Staff.Pass) has a card of his own: at work, or the 💎
-- window to get him.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local ShopLogic = require(Shared.Logic.Shop)
local Formulas = require(Shared.Logic.Formulas)
local StaffCfg = require(Shared.Config.Staff)
local Monetization = require(Shared.Config.Monetization)
local GameConfig = require(Shared.Config.GameConfig)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Cards = require(script.Parent.Parent.Cards)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme
local ACCENT = "blue"

local function team(scroll, w, slots)
	local L = Locale.get()
	local staff = w.staff or {}
	local can = Core.C.Data.canBuild()
	if #staff == 0 then
		return
	end
	local cw, ch = Cards.size()
	local grid = Cards.section(scroll, 10, t("ui.staff_team", { n = #staff, max = slots }))
	for i, s in ipairs(staff) do
		local cfg = StaffCfg.byId[s.role]
		local c = Kit.card({ Name = "Card", Size = UDim2.fromOffset(cw, ch), LayoutOrder = i, Parent = grid })
		local tile = Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(72, 72), BackgroundColor3 = Kit.tint(ACCENT, 0.7), Parent = c }, { Kit.corner(36), Kit.stroke(T.navy, 2, 0.6) })
		Kit.label(cfg and cfg.icon or "🧑", { Parent = tile, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
		Kit.label(s.name, { Parent = c, Position = UDim2.fromOffset(8, 88), Size = UDim2.new(1, -16, 0, 22), TextSize = 18, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
		Kit.label(t("staff." .. s.role) .. "\n" .. Cards.pips(s.lvl, StaffCfg.MaxTrainLevel) .. "  ·  " .. t("ui.salary", { yen = cfg and cfg.salary or 0 }), { Parent = c, Position = UDim2.fromOffset(8, 112), Size = UDim2.new(1, -16, 0, 50), TextSize = 14, FontFace = T.bold, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top })
		local row = Kit.new("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -50), Size = UDim2.new(1, -16, 0, 44), Parent = c }, { Kit.list(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center) })
		if cfg and s.lvl < StaffCfg.MaxTrainLevel then
			local price = Formulas.staffTrainCost(cfg.hire, s.lvl + 1)
			local rich = (w.yen or 0) >= price
			local b = Kit.button("⬆️ " .. Format.yen(price, L), { parent = row, size = UDim2.new(1, -50, 1, 0), style = (can and rich) and "buy" or "secondary", textSize = 16, order = 1, onClick = function()
				if not can then
					return Core.C.UI.toast(t("ui.only_owner"), "warning")
				end
				if not rich then
					return Core.C.UI.toast(t("ui.missing", { yen = Format.yen(price - (w.yen or 0), L) }), "warning")
				end
				Kit.bump(c, 1.06)
				NetDef.event("TrainStaff"):FireServer(s.u)
			end })
			if not rich then
				b.TextColor3 = T.red
			end
		end
		Kit.button("✕", { parent = row, size = UDim2.fromOffset(44, 44), style = "close", order = 2, onClick = function()
			if can then
				NetDef.event("FireStaff"):FireServer(s.u)
			end
		end })
	end
end

-- the auto chef of the pass: only in your own restaurant, and only once the pass is on sale (in
-- Studio always, to try it from the Dev window)
local function passChef(scroll)
	if Core.C.Data.role() ~= "owner" then
		return
	end
	local pass = nil
	for _, gp in ipairs(Monetization.GamePasses) do
		if gp.id == StaffCfg.Pass.pass then
			pass = gp
		end
	end
	local owned = string.find("," .. (Players.LocalPlayer:GetAttribute("Passes") or "") .. ",", "," .. StaffCfg.Pass.pass .. ",", 1, true) ~= nil
	if not pass or (pass.assetId == 0 and not owned and not RunService:IsStudio()) then
		return
	end
	local cw, ch = Cards.size()
	local grid = Cards.section(scroll, 20, StaffCfg.Pass.icon .. " " .. t("staff." .. StaffCfg.Pass.id))
	local c = Kit.card({ Name = "PassChef", Size = UDim2.fromOffset(cw, ch), LayoutOrder = 1, Parent = grid })
	local stroke = c:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = T.gold
		stroke.Thickness = 3
		stroke.Transparency = 0
	end
	local tile = Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(72, 72), BackgroundColor3 = Kit.tint("gold", 0.7), Parent = c }, { Kit.corner(36), Kit.stroke(T.navy, 2, 0.6) })
	Kit.label(StaffCfg.Pass.icon, { Parent = tile, Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.label(Monetization.AutoChef.Name, { Parent = c, Position = UDim2.fromOffset(8, 88), Size = UDim2.new(1, -16, 0, 22), TextSize = 18, FontFace = T.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	Kit.label(t("staffdesc." .. StaffCfg.Pass.id), { Parent = c, Position = UDim2.fromOffset(8, 112), Size = UDim2.new(1, -16, 0, ch - 112 - 56), TextSize = 14, FontFace = T.bold, TextColor3 = T.muted, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd })
	if owned then
		local b = Kit.button("✅ " .. t("ui.staff_pass_working"), { parent = c, size = UDim2.new(1, -16, 0, 44), position = UDim2.new(0, 8, 1, -50), style = "plain", textSize = 17 })
		b.AutoButtonColor = false
	else
		Kit.button("💎 " .. t("ui.staff_pass_get"), { parent = c, size = UDim2.new(1, -16, 0, 44), position = UDim2.new(0, 8, 1, -50), style = "purple", textSize = 17, onClick = function()
			Core.C.UI.open("Premium", "pass")
		end })
	end
end

local screen
screen = Base.make("Staff", "ui.staff", UDim2.fromScale(0.78, 0.82), function(content, s)
	local Data = Core.C.Data
	local w = Data.restaurant()
	local staff = w.staff or {}
	local slots = ShopLogic.staffSlots(w, StaffCfg, GameConfig.MaxStaff)
	local top = 0
	if not Data.canBuild() then
		Kit.label("🔒 " .. t("ui.only_owner"), { Parent = content, Size = UDim2.new(1, 0, 0, 24), TextSize = 15, FontFace = T.title, TextColor3 = T.red })
		top = 28
	end
	Cards.money(s.win)
	local scroll = Kit.scroll({ Name = "Staff", Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top), Parent = content })
	team(scroll, w, slots)
	passChef(scroll)
	local entries = {}
	for _, cfg in ipairs(StaffCfg.list) do
		table.insert(entries, {
			key = "s:" .. cfg.id, progress = #staff, icon = cfg.icon, title = t("staff." .. cfg.id), sub = t("staffdesc." .. cfg.id) .. "\n" .. t("ui.salary", { yen = cfg.salary }),
			st = ShopLogic.hire(w, cfg, slots), order = cfg.order,
			onBuy = function()
				NetDef.event("HireStaff"):FireServer(cfg.id)
			end,
		})
	end
	Cards.fill(Cards.section(scroll, 30, "🤝 " .. t("ui.hire") .. "  (" .. #staff .. "/" .. slots .. ")"), entries, ACCENT)
end, { accent = ACCENT, icon = "👥" })

return screen
