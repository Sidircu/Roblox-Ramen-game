--!nonstrict
-- "Welcome back!": what the restaurant earned while you were away (Services/Meta computeOffline,
-- the up_safe upgrade sets how many hours and what share of a normal day). Opens when you join
-- with money waiting (Controllers/Tutorial); one big button claims it and the coins fly from the
-- button into the wallet.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Kit = require(script.Parent.Parent.Kit)
local Base = require(script.Parent.Parent.Base)
local Core = require(script.Parent.Parent.Parent.Core)

local t = Locale.t
local T = Kit.Theme

local screen
screen = Base.make("Offline", "ui.offline", UDim2.fromScale(0.36, 0.42), function(content)
	local meta = Core.C.Data.m("meta") or {}
	local amount = meta.offlinePending or 0
	local L = Locale.get()
	-- the moon, the words and the amount in a column, in the middle of the space above the button
	local column = Kit.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -56) }, {
		Kit.list(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center),
	})
	column.Parent = content
	Kit.label("🌙💰", { Parent = column, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 50), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.label(t("ui.offline_text", { time = Format.duration((meta.offlineHours or 0) * 3600) }), {
		Parent = column, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 44), TextSize = 18, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center,
	})
	local big = Kit.label(Format.yen(amount, L), {
		Parent = column, LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 52), TextScaled = true, FontFace = T.title, TextColor3 = T.gold, TextXAlignment = Enum.TextXAlignment.Center,
	})
	Kit.outline(big, 3, T.navy)
	Kit.popIn(big, 0.85)
	local claimed = false
	local button
	button = Kit.button(t("ui.claim") .. " " .. Format.yen(amount, L), { parent = content, size = UDim2.new(1, 0, 0, 48), position = UDim2.new(0, 0, 1, -50), style = "reward", onClick = function()
		if claimed then
			return
		end
		claimed = true
		NetDef.event("ClaimOffline"):FireServer()
		if Core.C.Effects and Core.C.Effects.coinsFrom then
			Core.C.Effects.coinsFrom(button, amount)
		end
		if Core.C.Audio then
			Core.C.Audio.play("coin")
		end
		task.delay(0.25, function()
			if screen.visible() then
				Core.C.UI.close("Offline")
			end
		end)
	end })
end, { accent = "gold", icon = "🌙" })

return screen
