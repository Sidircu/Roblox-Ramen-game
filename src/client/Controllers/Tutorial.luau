--!nonstrict
-- The first two minutes, taught by an old chef (Services/Mentor: he waits by the door, leads the
-- way to the kitchen and watches you work). A customer orders by themselves, the ramen station
-- makes it in three presses (noodles, broth, toppings), you serve it and get paid; his gift of yen
-- lights the red dot on the shop and you buy your first counter stool; you clear and wash the
-- bowl, he gives you a few sakura and hands you the first mission of the chain, then vanishes.
-- His card at the bottom (his face, his name, his words, a dot per step, ▶ and Skip) says what
-- to do; a short line in a speech bubble over his head reacts; a glowing beam, an arrow and an
-- outline on the thing show where. When the step is a button, the rest of the screen dims around
-- it; while you work in the world the buttons of the HUD dim, so one thing at a time stands out.
-- Steps that ask for an action move on by themselves. It runs once for the owner of a new
-- restaurant (meta.tutorial: number of the step, -1 when finished or skipped; the order is
-- Config/Tutorial.Steps) and can be started again from More -> How to play; the gifts are given
-- by the server, once, and only after a dish was really served / washed (Services/Meta).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local TutorialCfg = require(Shared.Config.Tutorial)
local DailyRewards = require(Shared.Config.DailyRewards)
local GameConfig = require(Shared.Config.GameConfig)
local Items = require(Shared.Config.Items)
local CounterSeats = require(Shared.Logic.CounterSeats)
local Kit = require(script.Parent.Parent.UI.Kit)
local Pointer = require(script.Parent.Parent.UI.Pointer)
local Core = require(script.Parent.Parent.Core)

local Tutorial = {}
local player = Players.LocalPlayer
local t = Locale.t
local T = Kit.Theme
local MENTOR = TutorialCfg.Mentor

------------------------------------------------------------------ what the steps look at
-- the station that has the order: cooking it, ready with it, or about to start it
local function orderStation()
	local best = nil
	for _, m in ipairs(CollectionService:GetTagged("Interactable")) do
		if m:GetAttribute("Kind") == "station" and m:IsDescendantOf(workspace) and Core.C.Data.isMine(m) then
			if (m:GetAttribute("Ready") or "") ~= "" or (m:GetAttribute("Recipe") or "") ~= "" then
				return m
			end
			if (m:GetAttribute("Next") or "") ~= "" then
				best = best or m
			end
		end
	end
	return best
end

-- presses done on the order's station (99 = ready)
local function stationStep()
	local m = orderStation()
	if not m then
		return 0, false
	end
	if (m:GetAttribute("Ready") or "") ~= "" then
		return 99, true
	end
	if (m:GetAttribute("Recipe") or "") == "" then
		return 0, false
	end
	return m:GetAttribute("Step") or 0, false
end

local function holdingDish()
	return player:GetAttribute("HandsKind") == "dish"
end

local function anyTicket()
	return #(Core.C.Data.tickets or {}) > 0
end

local function stat(name)
	local s = Core.C.Data.w("stats")
	return s and s[name] or 0
end

-- everything bought so far (upgrade levels, recipes, rooms, staff)
local function purchases()
	local w = Core.C.Data.restaurant()
	local n = #(w.staff or {})
	for _, lvl in pairs(w.upgrades or {}) do
		n += lvl
	end
	for _ in pairs(w.licenses or {}) do
		n += 1
	end
	for _ in pairs(w.zones or {}) do
		n += 1
	end
	return n
end

-- stools at the counter, places for one in all (Logic/CounterSeats)
local function counterSeats()
	local w = Core.C.Data.restaurant()
	return CounterSeats.count(CounterSeats.places(w.placed or {}, Items.byId, GameConfig.CounterSeats))
end

-- the nearest thing of a kind in your restaurant (customers: only the ones waiting for food)
local function nearestOf(kind)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local best, bestD = nil, math.huge
	for _, m in ipairs(CollectionService:GetTagged("Interactable")) do
		if m:GetAttribute("Kind") == kind and m:IsDescendantOf(workspace) and Core.C.Data.isMine(m) then
			local ok = true
			if kind == "customer" then
				ok = m:GetAttribute("State") == "order" or m:GetAttribute("State") == "waiting"
			end
			if ok then
				local d = root and (m:GetPivot().Position - root.Position).Magnitude or 0
				if d < bestD then
					best, bestD = m, d
				end
			end
		end
	end
	return best
end

-- the old chef of your restaurant (Services/Mentor), when he is there
local function mentorModel()
	for _, m in ipairs(CollectionService:GetTagged("Mentor")) do
		if m:IsDescendantOf(workspace) and Core.C.Data.isMine(m) then
			return m
		end
	end
	return nil
end

-- buttons of the interface the steps point at
local function hudChild(name)
	local hud = Core.C.UI.root():FindFirstChild("HUD")
	return hud and hud:FindFirstChild(name) or nil
end

local function dockButton(id)
	local dock = hudChild("Dock")
	return dock and dock:FindFirstChild(id) or nil
end

local function shopContent()
	local shop = Core.C.UI.screens.Shop
	if Core.C.UI.current ~= "Shop" or not (shop and shop.win and shop.win.frame.Visible) then
		return nil
	end
	return shop.win.content
end

local function greenCard()
	local content = shopContent()
	for _, d in ipairs(content and content:GetDescendants() or {}) do
		if d.Name == "Buy" and d:IsA("TextButton") and d.BackgroundColor3 == T.green then
			return d
		end
	end
	return nil
end

-- a button inside a scrolling list scrolls fully into view (a phone's short window); a little
-- each time, until it is there
local function scrollInto(g)
	local sc = g:FindFirstAncestorWhichIsA("ScrollingFrame")
	if not sc then
		return
	end
	local scale = math.max(Core.C.UI.scale or 1, 0.01)
	local over = (g.AbsolutePosition.Y + g.AbsoluteSize.Y) - (sc.AbsolutePosition.Y + sc.AbsoluteSize.Y - 8)
	local under = (sc.AbsolutePosition.Y + 8) - g.AbsolutePosition.Y
	if over > 1 then
		sc.CanvasPosition = sc.CanvasPosition + Vector2.new(0, over / scale)
	elseif under > 1 then
		sc.CanvasPosition = Vector2.new(sc.CanvasPosition.X, math.max(0, sc.CanvasPosition.Y - under / scale))
	end
end

-- the buy step: the shop button, then the upgrades tab, then the price on the "Counter stool"
-- card (Screens/Shop); with a full counter, any green price
local function seatTarget(st)
	local content = shopContent()
	if not content then
		return dockButton("Shop")
	end
	if st.full then
		return greenCard()
	end
	for _, d in ipairs(content:GetDescendants()) do
		if d.Name == "CounterSeat" then
			local buy = d:FindFirstChild("Buy", true)
			if buy and buy:IsA("GuiButton") then
				scrollInto(buy)
				return buy
			end
		end
	end
	return content:FindFirstChild("Tab_upgrades", true)
end

-- the text of the mission at the bottom (Screens/HUD)
local function goalText()
	local hud = Core.C.UI.screens and Core.C.UI.screens.HUD
	local g = hud and hud.currentGoal and hud.currentGoal()
	return g and g.text or ""
end

------------------------------------------------------------------ the steps
-- id (Config/Tutorial.Steps) -> icon: emoji on his card; key: his words; world: what the beam
-- points at; gui(state): the button the hand points at; spotlight: the rest of the screen dims
-- around that button; veil: the HUD buttons dim (work in the world); check(state): true when
-- done (state = the counters when the step started); action: done when the server reports this
-- action; timer: seconds on screen; reward: gift asked to the server when the step starts;
-- progress: text added to the card; skippable: shows the ▶ button; closeShop: the shop closes
-- when the step is done (you see what you bought)
local DEFS = {
	welcome = { icon = "🏮", key = "tut.welcome", timer = TutorialCfg.WelcomeSeconds, veil = true },
	order = { icon = "🧑", key = "tut.order", veil = true, world = function()
		return nearestOf("customer")
	end, check = anyTicket },
	cook = { icon = "🍜", key = "tut.cook", veil = true, world = orderStation, check = function()
		local _, ready = stationStep()
		return ready or holdingDish()
	end, progress = function()
		local step = stationStep()
		return math.min(step, 3) .. "/3"
	end },
	take = { icon = "🥢", key = "tut.take_dish", veil = true, world = orderStation, check = holdingDish },
	serve = { icon = "💴", key = "tut.serve", veil = true, world = function()
		return nearestOf("customer")
	end, check = function(st)
		return stat("dishes") > (st.dishes or 0)
	end },
	reward = { icon = "🎁", key = "tut.reward", reward = "serve", spotlight = true, gui = function()
		return dockButton("Shop")
	end, check = function()
		return Core.C.UI.current == "Shop"
	end },
	buy = { icon = "🪑", key = "tut.buy", spotlight = true, closeShop = true, gui = seatTarget, check = function(st)
		return st.full or counterSeats() > (st.seats or 0) or purchases() > (st.purchases or 0)
	end, skippable = true },
	collect = { icon = "🥣", key = "tut.collect", veil = true, world = function()
		return nearestOf("dirty")
	end, action = "collect", check = function()
		return player:GetAttribute("HandsKind") == "dirty"
	end },
	wash = { icon = "🧽", key = "tut.wash", veil = true, world = function()
		return nearestOf("sink")
	end, action = "wash", check = function(st)
		return stat("washed") > (st.washed or 0)
	end },
	done = { icon = "🎉", key = "tut.done", reward = "done", timer = TutorialCfg.DoneSeconds },
	goal = { icon = "📜", key = "tut.goal", spotlight = true, timer = TutorialCfg.GoalSeconds, gui = function()
		local g = hudChild("Goal")
		return (g and g.Visible) and g or nil
	end },
}
local STEPS = {}
for _, id in ipairs(TutorialCfg.Steps) do
	local def = DEFS[id]
	def.id = id
	table.insert(STEPS, def)
end
Tutorial.STEPS = STEPS

local panel, iconLabel, text, dots, skipButton, nextButton, tile, buttons, nameTag, nameLabel
local face, faceEmoji
local bubble, bubbleText, bubbleScale
local dimFrames = {}
local pointer
local index = 0
local stepState = {}
-- what the counters were when the step on screen was done (it may still stay a few seconds): the
-- next step counts from there, so doing the next thing quickly (serving while "pick up the bowl" is
-- still shown) is not lost
local doneState = nil
local stepStarted = 0

local function save()
	NetDef.event("TutorialStep"):FireServer(index)
end

local function snapshot()
	local seats, total = counterSeats()
	return { dishes = stat("dishes"), washed = stat("washed"), purchases = purchases(), seats = seats, full = seats >= total }
end

-- id of the step on screen (nil when the tutorial is not running)
function Tutorial.currentId()
	local st = STEPS[index]
	return (st and panel and panel.Visible) and st.id or nil
end

function Tutorial.currentKey()
	local st = STEPS[index]
	return st and st.key or nil
end

-- true while a step is on screen or the first one is about to show (the HUD hides the mission
-- bar and dims its buttons, the tips wait)
local starting = false
function Tutorial.active()
	return starting or (panel ~= nil and panel.Visible)
end

-- the last step shows the mission bar at the bottom (Screens/HUD keeps it visible)
function Tutorial.showsGoal()
	return Tutorial.currentId() == "goal"
end

-- the text for the device you play with: tut.cook_pc / tut.cook_touch / tut.cook_pad when it
-- exists, otherwise tut.cook
local function deviceKey(key)
	local k = key .. "_" .. Core.C.UI.inputMode()
	return Locale.has(k) and k or key
end

local function stepText(st)
	local params = { yen = Format.yen(TutorialCfg.ServeYen, Locale.get()), n = TutorialCfg.DoneSakura, goal = goalText() }
	local s = t(deviceKey(st.key), params)
	if st.progress then
		s ..= "  (" .. st.progress() .. ")"
	end
	return s
end

local function paintDots()
	local parts = {}
	for i = 1, #STEPS do
		table.insert(parts, i < index and "●" or (i == index and "◉" or "○"))
	end
	dots.Text = table.concat(parts, " ")
end

local function hud()
	return Core.C.UI.screens and Core.C.UI.screens.HUD
end

-- the HUD keeps what you hold above the card (Screens/HUD.placeHands)
local function hudHands()
	local h = hud()
	if h and h.placeHands then
		h.placeHands()
	end
end

-- the buttons of the HUD dim while you work in the world (Screens/HUD.veil)
local function veil(on)
	local h = hud()
	if h and h.veil then
		h.veil(on)
	end
end

------------------------------------------------------------------ his face on the card
-- a portrait of the old chef: his own model, seen from the front, in a small 3D view (an emoji
-- until he is there)
local portraitOf = nil
local function clearPortrait()
	portraitOf = nil
	face:ClearAllChildren()
	faceEmoji.Visible = true
end

local function paintPortrait()
	local m = mentorModel()
	if not m or m == portraitOf then
		return
	end
	local head = m:FindFirstChild("Head")
	if not head then
		return
	end
	local ok, clone = pcall(function()
		m.Archivable = true
		return m:Clone()
	end)
	if not ok or not clone then
		return
	end
	clearPortrait()
	local h = clone:FindFirstChild("Head")
	if not h then
		clone:Destroy()
		return
	end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BillboardGui") or d:IsA("Constraint") or d:IsA("ParticleEmitter") then
			d:Destroy()
		end
	end
	clone.Parent = face
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	local cf = h.CFrame
	local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
	local at = cf.Position + Vector3.new(0, 0.35, 0)
	cam.CFrame = CFrame.lookAt(at + look * 4.2 + Vector3.new(0, 0.25, 0), at)
	cam.Parent = face
	face.CurrentCamera = cam
	face.LightDirection = (-look + Vector3.new(0, -0.7, 0)).Unit
	faceEmoji.Visible = false
	portraitOf = m
end

------------------------------------------------------------------ his speech bubble
local sayLine = nil -- the step whose line is waiting for him to be there
local sayAsked = 0
local sayUntil = 0
local function say(id)
	sayLine = id
	sayAsked = os.clock()
end

local function updateBubble()
	local m = mentorModel()
	local head = m and m:FindFirstChild("Head")
	-- (a line he could not say within a few seconds is dropped)
	if sayLine and os.clock() - sayAsked > 4 then
		sayLine = nil
	end
	if sayLine and head then
		local key = "tut.say." .. sayLine
		sayLine = nil
		if Locale.has(key) then
			bubbleText.Text = t(key)
			bubble.Adornee = head
			bubble.Enabled = true
			sayUntil = os.clock() + MENTOR.BubbleSeconds
			bubbleScale.Scale = 0.2
			TweenService:Create(bubbleScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
	end
	if bubble.Enabled and (not head or os.clock() > sayUntil) then
		bubble.Enabled = false
	end
end

------------------------------------------------------------------ the spotlight
-- four dark panes around one button: the rest of the screen dims (and does not take clicks), the
-- button stays bright and works; they follow the button every frame (a window popping open)
local spot = nil
local dimOn = false
local cardTop = false -- the card is at the top of the screen (see wantTop)
local function placeDim()
	local UI = Core.C.UI
	local g = spot
	if not (g and g.Parent and UI.gui and g.AbsoluteSize.X > 0) then
		if dimOn then
			dimOn = false
			for _, f in ipairs(dimFrames) do
				f.Visible = false
				f.BackgroundTransparency = 1
			end
		end
		return
	end
	local scale = math.max(UI.scale or 1, 0.01)
	local W = UI.gui.AbsoluteSize.X / scale
	local H = UI.gui.AbsoluteSize.Y / scale
	local pos = (g.AbsolutePosition - UI.gui.AbsolutePosition) / scale
	local size = g.AbsoluteSize / scale
	local pad = 10
	local x0, y0 = math.floor(pos.X - pad), math.floor(pos.Y - pad)
	local x1, y1 = math.ceil(pos.X + size.X + pad), math.ceil(pos.Y + size.Y + pad)
	local rects = {
		{ -60, -60, W + 120, y0 + 60 }, -- above
		{ -60, y1, W + 120, H - y1 + 60 }, -- below
		{ -60, y0, x0 + 60, y1 - y0 }, -- left
		{ x1, y0, W - x1 + 60, y1 - y0 }, -- right
	}
	for i, f in ipairs(dimFrames) do
		local r = rects[i]
		f.Position = UDim2.fromOffset(r[1], r[2])
		f.Size = UDim2.fromOffset(math.max(0, r[3]), math.max(0, r[4]))
		f.Visible = true
	end
	if not dimOn then
		dimOn = true
		for _, f in ipairs(dimFrames) do
			TweenService:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 0.45 }):Play()
		end
	end
end

-- the card goes over the dimmed screen while a button is in the spotlight (and back under the
-- windows otherwise)
local function raise(on)
	if panel then
		panel.ZIndex = on and 33 or 7
	end
end

------------------------------------------------------------------ the card
local function hide()
	if panel then
		panel.Visible = false
	end
	if pointer then
		pointer:hide()
	end
	spot = nil
	cardTop = false
	placeDim()
	raise(false)
	veil(false)
	hudHands()
end

local function show()
	local st = STEPS[index]
	if not st then
		hide()
		return
	end
	panel.Visible = true
	Tutorial.layout()
	hudHands()
	iconLabel.Text = st.icon
	text.Text = stepText(st)
	nextButton.Visible = st.skippable == true or st.timer ~= nil
	paintDots()
	paintPortrait()
	stepStarted = os.clock()
	stepState = doneState or snapshot()
	doneState = nil
	if st.reward then
		NetDef.event("TutorialReward"):FireServer(st.reward)
	end
	say(st.id)
	Kit.popIn(panel, 0.9)
	if Core.C.Audio then
		Core.C.Audio.play("pop")
	end
end

-- the daily gift calendar (Screens/Daily) opens by itself once per session, when today's gift is
-- still there, the tutorial is not on screen and no other window is open
local dailyOffered = false
local function offerDaily(delay)
	if dailyOffered then
		return
	end
	dailyOffered = true
	task.spawn(function()
		task.wait(delay or 0)
		local UI = Core.C.UI
		local waited = 0
		while waited < DailyRewards.PopupWait do
			local screen = UI.screens.Daily
			if not screen or not screen.ready() then
				return
			end
			if UI.current == nil and index == -1 then
				UI.open("Daily")
				return
			end
			task.wait(0.5)
			waited = waited + 0.5
		end
	end)
end

-- the card moves to the top of the screen while the button in the spotlight is low enough to be
-- hidden under it (or under the hand pointing at it): a phone's short shop window
local function wantTop()
	local UI = Core.C.UI
	local g = spot
	if not (g and g.Parent and UI.gui and panel) then
		return false
	end
	local st = STEPS[index]
	if st and st.id == "goal" then
		return false
	end
	local scale = math.max(UI.scale or 1, 0.01)
	local H = UI.gui.AbsoluteSize.Y / scale
	local bottom = (g.AbsolutePosition.Y - UI.gui.AbsolutePosition.Y + g.AbsoluteSize.Y) / scale
	return bottom > H - (panel.Size.Y.Offset + 10) - 60
end

-- how far the card sits above the bottom: on the last step it makes room for the mission bar
local function lift()
	local st = STEPS[index]
	if st and st.id == "goal" then
		local g = hudChild("Goal")
		return (g and g.Size.Y.Offset or 52) + 14
	end
	return 0
end

-- the card's measures: on a phone a smaller card (smaller face and buttons), with the same room
-- for the words, so the game stays in view and the text keeps its size
function Tutorial.layout()
	if not panel then
		return
	end
	local phone = Kit.profile == "phone"
	-- on a phone the two buttons are big enough for a thumb
	local w, h = phone and 400 or 500, 84
	local faceSize, bw = phone and 58 or 66, phone and 84 or 76
	local textX = phone and 72 or 84
	panel.Size = UDim2.fromOffset(w, h)
	-- at the bottom, where the mission is shown after the tutorial (right of the middle on touch
	-- screens, past the thumbstick)
	local x = phone and 0.57 or (Kit.profile == "tablet" and 0.55 or 0.5)
	if cardTop then
		panel.AnchorPoint = Vector2.new(0.5, 0)
		panel.Position = UDim2.new(x, 0, 0, 12)
	else
		panel.AnchorPoint = Vector2.new(0.5, 1)
		panel.Position = UDim2.new(x, 0, 1, -10 - lift())
	end
	tile.Position = UDim2.fromOffset(phone and 7 or 9, (h - faceSize) / 2)
	tile.Size = UDim2.fromOffset(faceSize, faceSize)
	text.Position = UDim2.fromOffset(textX, 11)
	text.Size = UDim2.new(1, -(textX + bw + 14), 0, h - 32)
	dots.Position = UDim2.fromOffset(textX, h - 21)
	dots.Size = UDim2.new(1, -(textX + bw + 14), 0, 16)
	nameTag.Position = UDim2.fromOffset(textX - 6, 0)
	buttons.Position = UDim2.new(1, phone and -8 or -10, 0.5, 0)
	buttons.Size = UDim2.fromOffset(bw, h - 8)
	nextButton.Size = UDim2.fromOffset(bw, phone and 34 or 30)
	skipButton.Size = UDim2.fromOffset(bw, phone and 34 or 30)
	nextButton.TextSize = phone and 18 or 15
	skipButton.TextSize = phone and 16 or 14
end

local function finish(skipped)
	index = -1
	doneState = nil
	save()
	hide()
	-- he says goodbye while he waves (his bubble goes with him in the puff of smoke)
	say("bye")
	if skipped then
		Core.C.UI.toast(t("tut.skipped"), "info")
	end
	offerDaily(DailyRewards.PopupAfterTutorial)
end

local function advance()
	local st = STEPS[index]
	if st and st.closeShop and Core.C.UI.current == "Shop" then
		Core.C.UI.close("Shop")
	end
	index += 1
	if index > #STEPS then
		finish(false)
		return
	end
	save()
	show()
end

function Tutorial.onAction(kind)
	local st = STEPS[index]
	-- (too early: the step's check moves on once it has been on screen long enough)
	if st and st.action and st.action == kind and os.clock() - stepStarted >= TutorialCfg.MinStepSeconds then
		advance()
	end
end

function Tutorial.restart()
	index = 1
	save()
	show()
end

-- how tall the card is, with the room under it (units): the HUD keeps what you hold above it
function Tutorial.height()
	if not panel or cardTop then
		return 0
	end
	return panel.Size.Y.Offset + lift()
end

function Tutorial.Init()
	local gui = Core.C.UI.root()
	-- his card at the bottom in the middle, where the mission is shown after the tutorial
	panel = Kit.panel({ Name = "Tutorial", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(500, 84), BackgroundColor3 = T.white, Visible = false, ZIndex = 7, Parent = gui })
	local stroke = panel:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = T.navy
		stroke.Thickness = 4
	end
	panel:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 18)
	-- his face in a gold ring (the tall hat peeks out of it), with the step's emoji in a badge
	tile = Kit.new("Frame", { Name = "Face", Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = Kit.accent("gold"), Parent = panel }, { Kit.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), Kit.stroke(T.navy, 3), Kit.sheen(0.8) })
	Kit.new("Frame", { Name = "Inner", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -10, 1, -10), BackgroundColor3 = Color3.fromRGB(255, 238, 214), ZIndex = 1, Parent = tile }, { Kit.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	faceEmoji = Kit.label("👴", { Name = "Emoji", Parent = tile, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })
	face = Kit.new("ViewportFrame", { Name = "View", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1.1, 0, 1.3, 0), BackgroundTransparency = 1, Ambient = Color3.fromRGB(175, 165, 155), LightColor = Color3.fromRGB(255, 246, 232), ZIndex = 2, Parent = tile })
	local badge = Kit.new("Frame", { Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 1, -6), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.white, ZIndex = 3, Parent = tile }, { Kit.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }), Kit.stroke(T.navy, 2.5) })
	iconLabel = Kit.label("", { Parent = badge, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	-- his name on a tag over the top edge
	nameTag = Kit.new("Frame", { Name = "Name", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(78, 0), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = T.navy, ZIndex = 3, Parent = panel }, { Kit.new("UICorner", { CornerRadius = UDim.new(0, 11) }), Kit.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })
	nameLabel = Kit.label("", { Name = "Text", Parent = nameTag, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), TextSize = 14, FontFace = T.title, TextColor3 = T.white, TextWrapped = false, ZIndex = 4 })
	text = Kit.label("", { Parent = panel, Position = UDim2.fromOffset(84, 11), Size = UDim2.new(1, -174, 0, 52), TextSize = 17, TextScaled = true, FontFace = T.title, TextColor3 = T.navy, TextYAlignment = Enum.TextYAlignment.Center })
	-- 17 points, a little smaller when a longer text needs three lines
	Kit.new("UITextSizeConstraint", { MaxTextSize = 17, MinTextSize = 12, Parent = text })
	-- the card follows the screen (phone, tablet, computer)
	Core.C.UI.ProfileChanged:Connect(Tutorial.layout)
	-- a different device (touch after the mouse, a gamepad...) changes the words at once
	UserInputService.LastInputTypeChanged:Connect(function()
		local st = STEPS[index]
		if st and panel.Visible then
			text.Text = stepText(st)
		end
	end)
	dots = Kit.label("", { Parent = panel, Position = UDim2.fromOffset(84, 63), Size = UDim2.new(1, -174, 0, 16), TextSize = 11, TextColor3 = Kit.accent("orange"), FontFace = T.bold, TextWrapped = false })
	buttons = Kit.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(76, 76), Parent = panel }, { Kit.list(Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	nextButton = Kit.button("▶", { parent = buttons, size = UDim2.fromOffset(76, 30), style = "buy", textSize = 15, order = 1, onClick = function()
		local st = STEPS[index]
		if st and (st.timer or st.skippable) then
			advance()
		end
	end })
	nextButton.Name = "Next"
	skipButton = Kit.button(t("ui.skip"), { parent = buttons, size = UDim2.fromOffset(76, 30), style = "plain", textSize = 14, order = 2, onClick = function()
		finish(true)
	end })
	skipButton.Name = "Skip"
	-- the dim around a button in the spotlight (under the arrow and the card)
	for i = 1, 4 do
		dimFrames[i] = Kit.new("Frame", { Name = "TutorialDim", BackgroundColor3 = Color3.fromRGB(14, 16, 34), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, ZIndex = 28, Visible = false, Parent = gui })
	end
	RunService.RenderStepped:Connect(placeDim)
	-- his speech bubble: a short line over his head when a step starts (the tail sits behind the
	-- cloud, so only its point shows)
	bubble = Instance.new("BillboardGui")
	bubble.Name = "MentorBubble"
	bubble.Size = UDim2.fromOffset(250, 70)
	bubble.StudsOffsetWorldSpace = Vector3.new(0, 3.4, 0)
	bubble.AlwaysOnTop = true
	bubble.MaxDistance = 90
	bubble.Enabled = false
	bubble.ResetOnSpawn = false
	bubble.Parent = player:WaitForChild("PlayerGui")
	local holder = Kit.new("Frame", { Name = "Holder", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = bubble })
	bubbleScale = Kit.new("UIScale", { Parent = holder })
	Kit.new("Frame", { Name = "Tail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(16, 16), Rotation = 45, BackgroundColor3 = T.white, ZIndex = 1, Parent = holder }, { Kit.stroke(T.navy, 3) })
	local cloud = Kit.new("Frame", { Name = "Cloud", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, -10, 1, -16), BackgroundColor3 = T.white, ZIndex = 2, Parent = holder }, { Kit.new("UICorner", { CornerRadius = UDim.new(0, 18) }), Kit.stroke(T.navy, 3) })
	bubbleText = Kit.label("", { Name = "Text", Parent = cloud, Position = UDim2.fromOffset(12, 4), Size = UDim2.new(1, -24, 1, -8), TextScaled = true, FontFace = T.title, TextColor3 = T.navy, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
	Kit.new("UITextSizeConstraint", { MaxTextSize = 20, MinTextSize = 11, Parent = bubbleText })
	-- in first person the mouse is captured: Enter also moves on from a timed card
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and panel.Visible and (input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter) then
			local st = STEPS[index]
			if st and (st.timer or st.skippable) then
				advance()
			end
		end
	end)
	local function words()
		skipButton.Text = t("ui.skip")
		nameLabel.Text = t("tut.mentor_name")
	end
	words()
	Locale.Changed:Connect(function()
		words()
		local st = STEPS[index]
		if st and panel.Visible then
			text.Text = stepText(st)
		end
	end)
	pointer = Pointer.new("#FFD23B")
end

function Tutorial.Start()
	local Data = Core.C.Data
	if not Data.ready then
		Data.Ready:Wait()
	end
	local meta = Data.m("meta")
	index = meta and meta.tutorial or 0
	if index == 0 then
		index = 1
	end
	-- the first card and the welcome-back window wait until the loading screen is gone and your
	-- restaurant is built
	local function waitLoading()
		local pg = player:WaitForChild("PlayerGui")
		local waited = 0
		while waited < TutorialCfg.StartWait and (pg:FindFirstChild("Loading") or not Data.plotAttr("Ready")) do
			task.wait(0.25)
			waited += 0.25
		end
	end
	if index > 0 and index <= #STEPS and Data.role() == "owner" then
		starting = true
		waitLoading()
		starting = false
		-- (the server learns that the step is on screen: the old chef makes his gesture now)
		save()
		show()
	else
		index = -1
	end
	-- offline earnings popup, then today's gift (after the offline one is closed)
	if meta and (meta.offlinePending or 0) > 0 then
		if index == -1 then
			waitLoading()
		end
		Core.C.UI.open("Offline")
	end
	if index == -1 then
		offerDaily(1)
	end
	while true do
		task.wait(0.25)
		local st = STEPS[index]
		if st and panel.Visible then
			-- the order guide has its own arrow
			local guide = Core.C.UI.screens.Guide
			local busy = guide and guide.visible and guide.visible()
			-- a step already done (it stays a few seconds) points at nothing
			local w = (not busy and not doneState and st.world) and st.world() or nil
			local g = (not doneState and st.gui) and st.gui(stepState) or nil
			if g then
				-- (the card sits right above the mission bar: the ring only)
				pointer:gui(g, st.id == "goal")
			elseif w then
				pointer:world(w)
			else
				pointer:hide()
			end
			spot = st.spotlight and g or nil
			raise(spot ~= nil)
			local top = wantTop()
			if top ~= cardTop then
				cardTop = top
				Tutorial.layout()
				hudHands()
			end
			veil(st.veil == true and not doneState)
			if st.progress or st.id == "goal" then
				text.Text = stepText(st)
			end
			-- his face: as soon as he is there, and again if he was made anew
			if portraitOf and not portraitOf.Parent then
				clearPortrait()
			end
			paintPortrait()
			updateBubble()
			if st.check and (doneState or st.check(stepState)) then
				doneState = doneState or snapshot()
				if os.clock() - stepStarted >= TutorialCfg.MinStepSeconds then
					advance()
				end
			elseif st.timer and os.clock() - stepStarted > st.timer then
				advance()
			end
		elseif sayLine or bubble.Enabled then
			updateBubble()
		end
	end
end

return Tutorial
