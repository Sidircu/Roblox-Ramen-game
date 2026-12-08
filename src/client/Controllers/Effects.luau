--!nonstrict
-- Visual feedback for server events: money popups and coins flying to the wallet, review stars,
-- the level up screen (UI/Celebrate), the cooking steps (ingredients dropping into the bowl, steam,
-- broth, flames), the served bowl flying to the customer with hearts and a ding, dish ready
-- sparkles, construction dust, sounds.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Color = require(Shared.Util.Color)
local Kit = require(Shared.Models.Kit)
local Registry = require(Shared.Models.Registry)
local Recipes = require(Shared.Config.Recipes)
local Ingredients = require(Shared.Config.Ingredients)
local UiTheme = require(Shared.Config.UiTheme)
local Monetization = require(Shared.Config.Monetization)
local Cosmetics = require(Shared.Config.Cosmetics)
local RewardsCfg = require(Shared.Config.Rewards)
local Core = require(script.Parent.Parent.Core)
local Celebrate = require(script.Parent.Parent.UI.Celebrate)
local RunService = game:GetService("RunService")

local Effects = {}
local player = Players.LocalPlayer

local function popup(pos, text, color, rise)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Position = pos
	p.Parent = workspace.CurrentCamera
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(200, 50)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Adornee = p
	gui.Parent = player.PlayerGui
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color or Color.hex("#FFD23B")
	l.TextStrokeTransparency = 0.3
	l.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	l.AutoLocalize = false
	l.Parent = gui
	TweenService:Create(p, TweenInfo.new(1.6, Enum.EasingStyle.Quad), { Position = pos + Vector3.new(0, rise or 3, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.7, function()
		gui:Destroy()
		p:Destroy()
	end)
end

-- coins flying from a point of the screen (GUI pixels, below the top bar) into the wallet at the
-- top, which then bounces
local function flyCoins(from, amount, most)
	local root = Core.C.UI and Core.C.UI.root()
	local hud = Core.C.UI and Core.C.UI.screens.HUD
	if not root or not hud or not hud.walletPoint then
		return
	end
	local target = hud.walletPoint()
	if not target then
		return
	end
	local scale = root:FindFirstChildOfClass("UIScale")
	local k = scale and scale.Scale or 1
	local n = math.clamp(math.floor((amount or 0) / 15) + 3, 3, most or 8)
	for i = 1, n do
		task.delay((i - 1) * 0.05, function()
			local coin = Instance.new("TextLabel")
			coin.BackgroundTransparency = 1
			coin.Text = "🪙"
			coin.TextScaled = true
			coin.AutoLocalize = false
			coin.AnchorPoint = Vector2.new(0.5, 0.5)
			coin.Size = UDim2.fromOffset(30, 30)
			local jitter = Vector2.new(math.random(-24, 24), math.random(-16, 16))
			coin.Position = UDim2.fromOffset((from.X + jitter.X) / k, (from.Y + jitter.Y) / k)
			coin.ZIndex = 50
			coin.Parent = root
			local tw = TweenService:Create(coin, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(target.X / k, target.Y / k), Size = UDim2.fromOffset(18, 18) })
			tw:Play()
			tw.Completed:Connect(function()
				coin:Destroy()
				if hud.bumpWallet then
					hud.bumpWallet()
				end
				-- the first and the last coin clink into the wallet
				if (i == 1 or i == n) and Core.C.Audio then
					Core.C.Audio.play("tip", nil, { volume = 0.55, pitch = i == 1 and 1.25 or 1.4 })
				end
			end)
		end)
	end
end

-- coins fly from a point in the world to the wallet
local function coinsToWallet(pos, amount)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local screen, onScreen = cam:WorldToViewportPoint(pos)
	if not onScreen then
		return
	end
	local inset = game:GetService("GuiService"):GetGuiInset()
	flyCoins(Vector2.new(screen.X, screen.Y - inset.Y), amount)
end

-- a shower of coins from a button or a window into the wallet (claiming money in a window)
function Effects.coinsFrom(gui, amount)
	if not gui or not gui.Parent then
		return
	end
	flyCoins(gui.AbsolutePosition + gui.AbsoluteSize / 2, amount, 14)
end

local function burst(pos, preset, count, color)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.Position = pos
	p.Parent = workspace.CurrentCamera
	local e = Kit.particles(p, preset, { rate = 0, color = color, glow = 0.6 })
	e:Emit(count or 20)
	task.delay(3, function()
		p:Destroy()
	end)
end

local function confetti()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	for _, c in ipairs({ "#FF3B4A", "#FFD23B", "#3BC8FF", "#6DDC5A", "#F7B7C9" }) do
		burst(root.Position + Vector3.new(0, 4, 0), "sparkle", 18, c)
	end
end

------------------------------------------------------------------ flying products

-- a product model like the ones SupplyService puts on shelves (same size and resting rule)
local function product(item)
	Registry.load()
	local m = Registry.food("ingredient", item.g)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CastShadow = false
		end
	end
	pcall(function()
		m:ScaleTo(item.s or 1)
	end)
	local target = item.cf * (item.rot and CFrame.Angles(0, math.rad(90), 0) or CFrame.new())
	m:PivotTo(target)
	local box, size = m:GetBoundingBox()
	local landing = target + Vector3.new(0, target.Position.Y - (box.Position.Y - size.Y / 2), 0)
	return m, landing
end

-- moves a model along a small arc, then calls done
local function arc(m, fromCf, toCf, dur, height, done)
	task.spawn(function()
		local t0 = os.clock()
		while m.Parent do
			local k = math.min(1, (os.clock() - t0) / dur)
			local e = k * k * (3 - 2 * k)
			m:PivotTo(fromCf:Lerp(toCf, e) + Vector3.new(0, math.sin(k * math.pi) * height, 0))
			if k >= 1 then
				break
			end
			RunService.RenderStepped:Wait()
		end
		if done then
			done()
		end
	end)
end

-- products leave the box one after the other and land on their spot (shelf grid, board...)
local function stock(data)
	local items = data.items or {}
	local step = data.step or 0.06
	local total = #items * step + 0.3
	for i, item in ipairs(items) do
		task.delay((i - 1) * step, function()
			local m, landing = product(item)
			local src = item.from or data.from
			local from = src and (CFrame.new(src) * landing.Rotation) or (landing + Vector3.new(0, 2, 0))
			m:PivotTo(from)
			m.Parent = workspace.CurrentCamera
			arc(m, from, landing, 0.28, 1, function()
				local Audio = Core.C.Audio
				if Audio then
					Audio.play("pop", landing.Position, { pitch = 1 + math.min(i, 20) * 0.015 })
				end
				-- stay until the real product appears in the same place
				task.delay(math.max(0.1, total - ((i - 1) * step + 0.28)) + 0.35, function()
					m:Destroy()
				end)
			end)
		end)
	end
end

-- a product taken from a shelf flies into your hands
local function take(data)
	if not data.item or not data.to then
		return
	end
	local m, landing = product(data.item)
	m:PivotTo(landing)
	m.Parent = workspace.CurrentCamera
	arc(m, landing, CFrame.new(data.to) * landing.Rotation, 0.25, 0.6, function()
		m:Destroy()
	end)
end

-- Big "COMBO x3" banner in the middle of the screen
local comboLabel = nil
local function comboBanner(n, bonus)
	local root = Core.C.UI and Core.C.UI.root()
	if not root then
		return
	end
	if comboLabel then
		comboLabel:Destroy()
	end
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.3)
	-- (smaller on a phone)
	l.Size = (Core.C.UI and Core.C.UI.profile == "phone") and UDim2.fromOffset(300, 50) or UDim2.fromOffset(420, 70)
	l.BackgroundTransparency = 1
	l.Text = Locale.t("ui.combo", { n = n, pct = math.floor((bonus or 0) * 100 + 0.5) })
	l.TextScaled = true
	l.TextColor3 = Color.hex(n >= 6 and "#FF5A3B" or "#FFD23B")
	l.TextStrokeTransparency = 0
	l.TextStrokeColor3 = Color.hex("#5B3A24")
	l.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	l.AutoLocalize = false
	l.Rotation = -4
	l.Parent = root
	comboLabel = l
	local scale = Instance.new("UIScale")
	scale.Scale = 0.4
	scale.Parent = l
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	task.delay(1.3, function()
		if l.Parent then
			TweenService:Create(l, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			task.wait(0.45)
			l:Destroy()
		end
	end)
end

-- little stars burst out of a GUI object (a card just bought, a reward claimed)
------------------------------------------------------------------ cooking and serving
local FEEL = UiTheme.Feel

-- effects far from the camera are not worth drawing
local function near(pos, range)
	local cam = workspace.CurrentCamera
	return cam ~= nil and (cam.CFrame.Position - pos).Magnitude <= (range or FEEL.CookFxRange)
end

local function ingredientColors(recipeId)
	local r = Recipes.byId[recipeId or ""]
	local list = {}
	for _, id in ipairs(r and r.ing or {}) do
		local ing = Ingredients.byId[id]
		if ing and ing.color then
			table.insert(list, ing.color)
		end
	end
	if #list == 0 then
		list = { "#F2D27A", "#4E8A3A", "#F7F5F0" }
	end
	return list
end

-- little pieces drop from above into the bowl (or the board) and melt away
local function bits(pos, colors, n, height)
	for i = 1, n do
		task.delay((i - 1) * 0.07, function()
			local b = Instance.new("Part")
			b.Anchored = true
			b.CanCollide = false
			b.CanQuery = false
			b.CanTouch = false
			b.CastShadow = false
			b.Material = Enum.Material.SmoothPlastic
			b.Shape = (i % 3 == 0) and Enum.PartType.Ball or Enum.PartType.Block
			local size = 0.12 + math.random() * 0.1
			b.Size = Vector3.new(size * 1.6, size, size * 1.2)
			b.Color = Color.hex(colors[(i - 1) % #colors + 1])
			local spin = CFrame.Angles(math.random() * 6, math.random() * 6, 0)
			b.CFrame = CFrame.new(pos + Vector3.new((math.random() - 0.5) * 0.6, height, (math.random() - 0.5) * 0.6)) * spin
			b.Parent = workspace.CurrentCamera
			local land = CFrame.new(pos + Vector3.new((math.random() - 0.5) * 0.35, 0.12, (math.random() - 0.5) * 0.35)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
			local fall = TweenService:Create(b, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = land })
			fall:Play()
			fall.Completed:Connect(function()
				TweenService:Create(b, TweenInfo.new(0.45), { Transparency = 1, Size = b.Size * 0.4 }):Play()
				task.delay(0.5, function()
					b:Destroy()
				end)
			end)
		end)
	end
end

-- a short warm flash under the pan
local function flash(pos, color, dur)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Position = pos
	p.Parent = workspace.CurrentCamera
	local light = Instance.new("PointLight")
	light.Color = Color.hex(color)
	light.Range = 7
	light.Brightness = 2.2
	light.Parent = p
	TweenService:Create(light, TweenInfo.new(dur or 0.6), { Brightness = 0 }):Play()
	task.delay((dur or 0.6) + 0.1, function()
		p:Destroy()
	end)
end

-- what each cooking step shows, spread over its duration
local STEP_LOOK = { top = "drop", combine = "drop", mold = "drop", roll = "drop", batter = "drop", pour = "pour", boil = "boil", fry = "flame", flip = "flame", cut = "chips" }

local function stepFx(data)
	local look = STEP_LOOK[data.name or ""]
	if not look or not data.pos or not near(data.pos) then
		return
	end
	local pos = data.pos
	local dur = math.clamp(data.dur or 1, 0.3, 4)
	local colors = ingredientColors(data.recipe)
	if look == "drop" then
		-- the toppings land one after the other, with a soft pop
		bits(pos, colors, math.min(#colors * 2, 8), 1.6)
		if Core.C.Audio then
			task.delay(0.35, function()
				Core.C.Audio.play("pop", pos)
			end)
		end
	elseif look == "pour" then
		bits(pos, { "#C8893A", "#B5762E", "#E0A458" }, 7, 1.3)
		burst(pos + Vector3.new(0, 0.4, 0), "steam", 6)
	elseif look == "boil" then
		local puffs = math.max(2, math.floor(dur / 0.5))
		for i = 0, puffs - 1 do
			task.delay(i * dur / puffs, function()
				burst(pos + Vector3.new(0, 0.6, 0), "steam", 5)
				burst(pos + Vector3.new(0, 0.3, 0), "bubbles", 6)
			end)
		end
	elseif look == "flame" then
		local licks = math.max(2, math.floor(dur / 0.45))
		for i = 0, licks - 1 do
			task.delay(i * dur / licks, function()
				burst(pos + Vector3.new(0, -0.1, 0), "flame", 10, "#FF9F1C")
				burst(pos + Vector3.new(0, -0.1, 0), "flame", 5, "#FFD23F")
				flash(pos, "#FF9F1C", 0.5)
			end)
		end
		task.delay(dur * 0.5, function()
			burst(pos + Vector3.new(0, 0.5, 0), "smoke", 4)
		end)
	elseif look == "chips" then
		local chops = 4
		for i = 0, chops - 1 do
			task.delay(i * dur / chops, function()
				bits(pos + Vector3.new(0, 0.05, 0), colors, 2, 0.5)
			end)
		end
	end
end

-- the real bowl the server put on the table (hidden while the copy flies)
local function realDish(plotId, at)
	local f = Core.C.Data.plotFolder(plotId)
	local dyn = f and f:FindFirstChild("Dynamic")
	if not dyn then
		return nil
	end
	local best, bestD = nil, 1.6
	for _, m in ipairs(dyn:GetChildren()) do
		if m:IsA("Model") then
			local d = (m:GetPivot().Position - at).Magnitude
			if d < bestD then
				best, bestD = m, d
			end
		end
	end
	return best
end

local function hideModel(m, on)
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = on and 1 or 0
		end
	end
end

-- a light copy of the dish (no lights, labels or sounds), built once per recipe
local bowlCache = {}
local function bowlCopy(recipeId, rarity)
	local key = recipeId .. "|" .. (rarity or "")
	local m = bowlCache[key]
	if m == nil then
		local ok, built = pcall(Registry.food, "dish", recipeId, rarity or false)
		if ok and built then
			for _, d in ipairs(built:GetDescendants()) do
				if d:IsA("Light") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Sound") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
					d.CanQuery = false
					d.CanTouch = false
					d.CastShadow = false
				end
			end
			m = built
		else
			m = false
		end
		bowlCache[key] = m
	end
	return m and m:Clone() or nil
end

local function hearts(pos)
	for i = 1, FEEL.Hearts do
		task.delay((i - 1) * 0.12, function()
			popup(pos + Vector3.new((i - (FEEL.Hearts + 1) / 2) * 0.8, 0, 0), "❤️", Color.hex("#FF5DA2"), 2.2 + i * 0.35)
		end)
	end
end

-- the customer gets the bowl: it flies from the server's hands to the table, then hearts, a smile
-- and a bright ding
local function served(data)
	local function delight()
		popup(data.pos, "😋", nil, 2)
		hearts(data.pos + Vector3.new(0, 0.6, 0))
		burst(data.pos, "sparkle", 10, "#FF5DA2")
		if Core.C.Audio then
			Core.C.Audio.play("ding")
		end
		-- an urgent order in time or a VIP guest (timed events): the bonus in big gold letters
		if data.event and data.pay then
			popup(data.pos + Vector3.new(0, 1.6, 0), (data.event == "urgent" and "⚡" or "👑") .. "×" .. tostring(data.pay), Color.hex("#FFD23B"), 3)
			burst(data.pos, "sparkle", 18, "#FFD23B")
			if Core.C.Audio then
				Core.C.Audio.play("combo", nil, { pitch = 1.25 })
			end
		end
	end
	local to = data.to and (data.to + Vector3.new(0, 0.5, 0)) or nil
	if not (data.from and to and data.recipe and near(to, 90)) then
		delight()
		return
	end
	local copy = bowlCopy(data.recipe, data.rarity)
	if not copy then
		delight()
		return
	end
	local real = realDish(data.plot, to)
	if real then
		hideModel(real, true)
	end
	copy.Parent = workspace.CurrentCamera
	arc(copy, CFrame.new(data.from), CFrame.new(to), FEEL.BowlFlight, FEEL.BowlArc, function()
		copy:Destroy()
		real = real or realDish(data.plot, to)
		if real and real.Parent then
			hideModel(real, false)
		end
		burst(to, "sparkle", 8, "#FFD23F")
		delight()
	end)
end

function Effects.sparkleGui(obj, count)
	local root = Core.C.UI and Core.C.UI.root()
	if not root or not obj or not obj.Parent then
		return
	end
	local scale = root:FindFirstChildOfClass("UIScale")
	local k = scale and scale.Scale or 1
	local centre = (obj.AbsolutePosition + obj.AbsoluteSize / 2) / k
	local n = count or 10
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + math.random() * 0.5
		local star = Instance.new("TextLabel")
		star.BackgroundTransparency = 1
		star.Text = (i % 3 == 0) and "⭐" or "✨"
		star.TextScaled = true
		star.AutoLocalize = false
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Size = UDim2.fromOffset(22, 22)
		star.Position = UDim2.fromOffset(centre.X, centre.Y)
		star.ZIndex = 60
		star.Parent = root
		local goal = centre + Vector2.new(math.cos(a), math.sin(a)) * (60 + math.random() * 50)
		TweenService:Create(star, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(goal.X, goal.Y), Rotation = math.random(-90, 90), TextTransparency = 1 }):Play()
		task.delay(0.6, function()
			star:Destroy()
		end)
	end
end

-- the icon and the name of what was bought (a pass, a product, a cosmetic, the group's gift)
local function purchaseInfo(id)
	for _, gp in ipairs(Monetization.GamePasses) do
		if gp.id == id then
			return gp.icon, Locale.t("gp." .. id)
		end
	end
	for _, p in ipairs(Monetization.Products) do
		if p.id == id then
			return p.icon, Locale.t("dp." .. id)
		end
	end
	local c = Cosmetics.ById[id]
	if c then
		return c.icon, Locale.t("cos." .. id)
	end
	if id == "group" then
		return "👥", Locale.t("ui.group")
	end
	return "🎉", Locale.t("msg.purchase_thanks")
end

function Effects.Init()
	NetDef.event("Fx").OnClientEvent:Connect(function(kind, data)
		data = data or {}
		local Audio = Core.C.Audio
		if kind == "money" and data.pos then
			popup(data.pos, "+" .. Format.yen(data.amount or 0, Locale.get()), Color.hex("#FFD23B"))
			-- the coins fly only into the wallet of the restaurant that earned them
			if data.plot == nil or data.plot == Core.C.Data.plotId() then
				coinsToWallet(data.pos, data.amount)
			end
			burst(data.pos, "sparkle", 12, "#FFD23B")
		elseif kind == "served" and data.pos then
			served(data)
		elseif kind == "review" and data.pos then
			local stars = data.stars or 3
			popup(data.pos + Vector3.new(0, 1.2, 0), string.rep("★", math.floor(stars)) .. (stars % 1 >= 0.5 and "½" or ""), stars >= 4 and Color.hex("#FFD23B") or Color.hex("#FF8A5A"), 2)
		elseif kind == "levelup" then
			if data.userId == player.UserId then
				-- your level: the big screen, and confetti around you
				confetti()
				Celebrate.levelUp(data.level or (Core.C.Data.w("level") or 1))
			else
				-- someone else on the street: a burst of sparkles over their head
				local other = Players:GetPlayerByUserId(data.userId or 0)
				local root = other and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
				if root and near(root.Position, 80) then
					burst(root.Position + Vector3.new(0, 4, 0), "sparkle", 24, "#FFD23F")
				end
			end
		elseif kind == "dishReady" and data.pos then
			burst(data.pos, "sparkle", 14)
			if Audio then
				Audio.play("bell", data.pos)
			end
			-- a rare bowl: a shower of gold (or of every colour) and a chime
			if data.rarity and near(data.pos, 120) then
				local colors = data.rarity == "rainbow" and { "#FF4D4D", "#FF9F1C", "#FFD23F", "#3DDC84", "#3AB0FF", "#9B5DE5" } or { "#FFD23F", "#FFF4C2", "#FFB800" }
				for _, col in ipairs(colors) do
					burst(data.pos, "sparkle", 12, col)
				end
				popup(data.pos + Vector3.new(0, 1, 0), data.rarity == "rainbow" and "🌈" or "✨", nil, 3)
				if Audio then
					Audio.play("sparkle")
					task.delay(0.2, function()
						Audio.play("combo", nil, { pitch = data.rarity == "rainbow" and 1.5 or 1.3 })
					end)
				end
			end
		elseif kind == "ready" and data.pos then
			popup(data.pos + Vector3.new(0, 3, 0), "✅", Color.hex("#6DDC5A"), 1.5)
			if Audio then
				Audio.play("beep", data.pos)
			end
		elseif kind == "timing" and Core.C.Timing then
			Core.C.Timing.start(data)
		elseif kind == "timingResult" and Core.C.Timing then
			Core.C.Timing.result(data)
			if data.ok and data.pos then
				burst(data.pos + Vector3.new(0, 3, 0), "sparkle", 18, "#FFD23B")
			end
		elseif kind == "coins" then
			-- the tip jar is emptied: a shower of coins and the amount
			if data.pos then
				for _, c in ipairs({ "#FFD23B", "#F4C430", "#FFE08A" }) do
					burst(data.pos + Vector3.new(0, 1, 0), "sparkle", 16, c)
				end
				popup(data.pos + Vector3.new(0, 2, 0), "+" .. Format.yen(data.amount or 0, Locale.get()), Color.hex("#FFD23B"), 4)
			end
			if Audio then
				Audio.play("tip", data.pos)
				task.delay(0.25, function()
					Audio.play("tip", data.pos)
				end)
			end
		elseif kind == "stock" then
			stock(data)
		elseif kind == "take" then
			take(data)
		elseif kind == "washed" and data.uid then
			if Core.C.Sink then
				Core.C.Sink.washed(data.uid)
			end
		elseif kind == "step" then
			if Audio then
				Audio.step(data.name, data.dur, data.pos)
			end
			stepFx(data)
		elseif kind == "combo" then
			comboBanner(data.n or 2, data.bonus)
			if data.pos then
				burst(data.pos, "sparkle", 10, "#FFD23B")
			end
			if Audio then
				Audio.play("combo", nil, { pitch = 1 + math.min(data.n or 2, 10) * 0.05 })
			end
		elseif kind == "newSeat" and data.pos then
			-- a new stool at the counter (the shop's "Counter stool" card): it pops in with sparkles
			burst(data.pos, "sparkle", 18, "#FFD23B")
			popup(data.pos + Vector3.new(0, 1.5, 0), "+1 🪑", Color3.fromRGB(255, 210, 59), 3)
			if Audio then
				Audio.play("chime", data.pos, { pitch = 1.2 })
			end
		elseif kind == "poof" and data.pos then
			-- the old chef of the tutorial appears or vanishes (Services/Mentor): a puff of white
			-- smoke with a few gold sparkles and petals
			burst(data.pos, "puff", 26, "#FFFFFF")
			burst(data.pos + Vector3.new(0, 1, 0), "sparkle", 16, "#FFD23B")
			burst(data.pos + Vector3.new(0, 2, 0), "sparkle", 10, "#F7B7C9")
			if Audio then
				Audio.play("sparkle", data.pos)
			end
		elseif kind == "sparkle" then
			confetti()
		elseif kind == "purchase" then
			-- bought with Robux or sakura tokens, or the group's gift: confetti over the screen,
			-- sparkles round you, a fanfare and a card with what it is
			local root = Core.C.UI and Core.C.UI.root()
			if root then
				Celebrate.confetti(root, Kit.profile == "phone" and 30 or 50)
			end
			confetti()
			local icon, name = purchaseInfo(data.id)
			local sub = Locale.t("msg.purchase_thanks")
			if data.kind == "sakura" then
				sub = Locale.t("ui.purchase_on")
			elseif data.kind == "gift" then
				sub = Locale.t("msg.group_thanks", { pct = math.floor(RewardsCfg.Group.Bonus * 100 + 0.5) })
			end
			Core.C.UI.popup(icon, name, sub, { sound = "level", color = "purple", seconds = 4.5 })
			if Audio then
				Audio.play("coin")
			end
		elseif kind == "construction" then
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				burst(root.Position + Vector3.new(0, 6, 8), "smoke", 30, "#D8C8B0")
			end
			Core.C.UI.toast("🏗️ " .. Locale.t("msg.construction"), "info")
		elseif kind == "delivery" then
			-- the truck parks (it honks), then the boxes are down outside the storage door (a bell)
			local n = data.n or 0
			if data.stage == "arriving" then
				Core.C.UI.popup("🚚", Locale.t("ui.delivery_here"), Locale.t(n == 1 and "ui.delivery_unloading_one" or "ui.delivery_unloading", { n = n }), { sound = "truck", seconds = 3.5 })
			else
				Core.C.UI.popup("📦", Locale.t(n == 1 and "ui.delivery_done_one" or "ui.delivery_done", { n = n }), Locale.t("ui.delivery_where"), { sound = "bell", color = Color3.fromRGB(94, 143, 58) })
			end
		elseif kind == "sfx" and Audio then
			Audio.play(data.name, data.pos)
		elseif kind == "action" then
			if Core.C.Tutorial then
				Core.C.Tutorial.onAction(data.kind, data.hands)
			end
		end
	end)
end

return Effects
